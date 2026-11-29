#!/usr/bin/env python3
"""Offline converter: client/root/uiscript/*.py & client/locale/common/ui/*.py -> pure GDScript.

Implements ADR-0011: converts every valid legacy Python UI layout script ahead of time into
compiled GDScript under `godot_client/ui/layouts/` and generates the `UILayouts` registry
(`godot_client/ui/layouts/ui_layouts.gd`). Zero `.py` files are read or executed at run time.

The three layouts broken in the Reference client (`client/locale/common/ui/inventorywindow.py`,
`client/root/uiscript/acce_absorbwindow.py`, `client/root/uiscript/acce_combinewindow.py`) are
deliberately omitted so loading them fails as in the Reference client.

Run from repository root:
    python3 godot_client/tools/convert_uiscripts.py
"""
import ast
import json
import os
import re
import shutil

REPO = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))
GODOT = os.path.join(REPO, "godot_client")
GOLDEN = os.path.join(GODOT, "tests/golden/uiscript_windows.json")
OUT_ROOT = os.path.join(GODOT, "ui/layouts")

PARAMS = (
    "SCREEN_WIDTH",
    "SCREEN_HEIGHT",
    "PLAYER_NAME_MAX_LEN",
    "DRAGON_SOUL_EQUIPMENT_SLOT_START",
    "LOCALE_PATH",
)

GDSCRIPT_RESERVED = {
    "and", "as", "assert", "await", "break", "breakpoint", "class", "class_name",
    "const", "continue", "elif", "else", "enum", "extends", "for", "func", "if",
    "in", "is", "match", "not", "or", "pass", "preload", "return", "self", "signal",
    "static", "super", "trait", "var", "void", "while", "yield", "PI", "TAU", "INF",
    "NAN", "true", "false", "null", "int", "float", "bool", "String", "Array",
    "Dictionary", "Object", "Node", "Variant", "print", "len", "str", "range", "type",
}


def cp1250_char(code: int) -> str:
    try:
        return bytes([code]).decode("cp1250")
    except UnicodeDecodeError:
        return chr(code)


def decode_cp1250(text_latin1: str) -> str:
    return "".join(cp1250_char(ord(c)) if ord(c) >= 0x80 else c for c in text_latin1)


def gd_string(s: str) -> str:
    out = ['"']
    for ch in s:
        o = ord(ch)
        if ch == "\\":
            out.append("\\\\")
        elif ch == '"':
            out.append('\\"')
        elif ch == "\n":
            out.append("\\n")
        elif ch == "\r":
            out.append("\\r")
        elif ch == "\t":
            out.append("\\t")
        elif o < 0x20:
            out.append("\\u%04x" % o)
        else:
            out.append(ch)
    out.append('"')
    return "".join(out)


def safe_ident(name: str) -> str:
    if name in GDSCRIPT_RESERVED:
        return "_v_" + name
    return name


class GdEmitter:
    def __init__(self, path: str, tree: ast.Module):
        self.path = path
        self.tree = tree
        self.locals_order: list[str] = []
        self.locals_set: set[str] = set()
        self._collect_locals(tree)

    def _collect_locals(self, node: ast.AST) -> None:
        for child in ast.walk(node):
            if isinstance(child, ast.Assign):
                for t in child.targets:
                    if isinstance(t, ast.Name) and t.id not in PARAMS and t.id not in self.locals_set:
                        self.locals_set.add(t.id)
                        self.locals_order.append(t.id)
            elif isinstance(child, ast.AugAssign):
                if isinstance(child.target, ast.Name) and child.target.id not in PARAMS and child.target.id not in self.locals_set:
                    self.locals_set.add(child.target.id)
                    self.locals_order.append(child.target.id)

    def emit_expr(self, node: ast.AST, indent: int = 0) -> str:
        if isinstance(node, ast.Constant):
            v = node.value
            if isinstance(v, bool):
                return "true" if v else "false"
            if v is None:
                return "null"
            if isinstance(v, int):
                return str(v)
            if isinstance(v, float):
                r = repr(v)
                if "." not in r and "e" not in r and "E" not in r:
                    r += ".0"
                return r
            if isinstance(v, str):
                return gd_string(decode_cp1250(v))
            raise ValueError(f"{self.path}: unsupported constant {v!r}")

        if isinstance(node, ast.Name):
            if node.id in PARAMS:
                return node.id
            if node.id in self.locals_set:
                return safe_ident(node.id)
            if node.id in ("app", "item", "player", "chr", "localeInfo", "uiScriptLocale"):
                return node.id
            raise ValueError(f"{self.path}:{node.lineno}: unknown name {node.id!r}")

        if isinstance(node, ast.Attribute):
            if isinstance(node.value, ast.Name):
                mod = node.value.id
                attr = node.attr
                if mod == "uiScriptLocale":
                    return f"uiScriptLocale.Get({gd_string(attr)})"
                if mod == "localeInfo":
                    return f"localeInfo.Get({gd_string(attr)})"
                if mod in ("app", "item", "player", "chr"):
                    if mod == "app" and attr == "ENABLE_ACCE_COSTUME_SYSTEM":
                        # Undefined in Reference client (PythonApplicationModule.cpp); evaluates false.
                        return "false"
                    return f"{mod}.{attr}"

        if isinstance(node, ast.Call):
            if isinstance(node.func, ast.Name) and node.func.id == "float" and len(node.args) == 1:
                return f"float({self.emit_expr(node.args[0], indent)})"
            if (
                isinstance(node.func, ast.Attribute)
                and isinstance(node.func.value, ast.Name)
                and node.func.value.id == "localeInfo"
                and node.func.attr == "NumberToMoneyString"
            ):
                args = ", ".join(self.emit_expr(a, indent) for a in node.args)
                return f"localeInfo.NumberToMoneyString({args})"
            if isinstance(node.func, ast.Attribute) and node.func.attr == "format" and len(node.args) == 1 and not node.keywords:
                base = self.emit_expr(node.func.value, indent)
                arg = self.emit_expr(node.args[0], indent)
                return f"str({base}).replace(\"{{}}\", str({arg}))"
            raise ValueError(f"{self.path}:{node.lineno}: unsupported call {ast.unparse(node)}")

        if isinstance(node, ast.UnaryOp):
            operand = self.emit_expr(node.operand, indent)
            if isinstance(node.op, ast.USub):
                return f"(-{operand})"
            if isinstance(node.op, ast.UAdd):
                return f"(+{operand})"
            if isinstance(node.op, ast.Not):
                return f"(not {operand})"
            raise ValueError(f"{self.path}:{node.lineno}: unsupported unary op {type(node.op)}")

        if isinstance(node, ast.BinOp):
            left = self.emit_expr(node.left, indent)
            right = self.emit_expr(node.right, indent)
            if isinstance(node.op, ast.Div):
                return f"UiUtil.div({left}, {right})"
            if isinstance(node.op, ast.Add):
                return f"({left} + {right})"
            if isinstance(node.op, ast.Sub):
                return f"({left} - {right})"
            if isinstance(node.op, ast.Mult):
                return f"({left} * {right})"
            if isinstance(node.op, ast.Mod):
                return f"UiUtil.mod({left}, {right})"
            raise ValueError(f"{self.path}:{node.lineno}: unsupported binop {type(node.op)}")

        if isinstance(node, ast.BoolOp):
            op = " and " if isinstance(node.op, ast.And) else " or "
            parts = [f"bool({self.emit_expr(v, indent)})" for v in node.values]
            return "(" + op.join(parts) + ")"

        if isinstance(node, ast.Compare):
            assert len(node.ops) == 1 and len(node.comparators) == 1
            op_map = {
                ast.Eq: "==", ast.NotEq: "!=", ast.Lt: "<",
                ast.LtE: "<=", ast.Gt: ">", ast.GtE: ">=",
            }
            op_s = op_map[type(node.ops[0])]
            return f"({self.emit_expr(node.left, indent)} {op_s} {self.emit_expr(node.comparators[0], indent)})"

        if isinstance(node, ast.Subscript):
            return f"{self.emit_expr(node.value, indent)}[{self.emit_expr(node.slice, indent)}]"

        if isinstance(node, (ast.List, ast.Tuple)):
            if not node.elts:
                return "[]"
            if all(isinstance(e, (ast.Constant, ast.Name, ast.Attribute, ast.UnaryOp, ast.BinOp)) for e in node.elts) and len(node.elts) <= 6:
                return "[" + ", ".join(self.emit_expr(e, indent) for e in node.elts) + "]"
            pad = "\t" * (indent + 1)
            close_pad = "\t" * indent
            items = [f"{pad}{self.emit_expr(e, indent + 1)}," for e in node.elts]
            return "[\n" + "\n".join(items) + f"\n{close_pad}]"

        if isinstance(node, ast.Dict):
            if not node.keys:
                return "{}"
            pad = "\t" * (indent + 1)
            close_pad = "\t" * indent
            # Python dict literals overwrite duplicate keys in place; GDScript forbids duplicate
            # keys, so keep the last value for any duplicate key (preserving first-seen order).
            entries: list[tuple[str, str]] = []
            seen_pos: dict[str, int] = {}
            for k, v in zip(node.keys, node.values):
                ks = self.emit_expr(k, indent + 1)
                vs = self.emit_expr(v, indent + 1)
                if ks in seen_pos:
                    entries[seen_pos[ks]] = (ks, vs)
                else:
                    seen_pos[ks] = len(entries)
                    entries.append((ks, vs))
            lines = [f"{pad}{ks}: {vs}," for ks, vs in entries]
            return "{\n" + "\n".join(lines) + f"\n{close_pad}}}"

        raise ValueError(f"{self.path}:{getattr(node, 'lineno', 0)}: unsupported expr {type(node).__name__}")

    def emit_stmts(self, stmts: list[ast.stmt], indent: int) -> list[str]:
        out: list[str] = []
        pad = "\t" * indent
        for st in stmts:
            if isinstance(st, (ast.Import, ast.ImportFrom)):
                continue
            elif isinstance(st, ast.Expr):
                if isinstance(st.value, ast.Constant) and isinstance(st.value.value, str):
                    continue
                out.append(f"{pad}{self.emit_expr(st.value, indent)}")
            elif isinstance(st, ast.Assign):
                assert len(st.targets) == 1
                target = self.emit_expr(st.targets[0], indent)
                val = self.emit_expr(st.value, indent)
                out.append(f"{pad}{target} = {val}")
            elif isinstance(st, ast.AugAssign):
                assert isinstance(st.op, ast.Add)
                target = self.emit_expr(st.target, indent)
                val = self.emit_expr(st.value, indent)
                out.append(f"{pad}{target} = {target} + {val}")
            elif isinstance(st, ast.If):
                cond = self.emit_expr(st.test, indent)
                out.append(f"{pad}if {cond}:")
                body_lines = self.emit_stmts(st.body, indent + 1)
                out.extend(body_lines if body_lines else [f"{pad}\tpass"])
                if st.orelse:
                    out.append(f"{pad}else:")
                    else_lines = self.emit_stmts(st.orelse, indent + 1)
                    out.extend(else_lines if else_lines else [f"{pad}\tpass"])
            else:
                raise ValueError(f"{self.path}:{st.lineno}: unsupported stmt {type(st).__name__}")
        return out

    def emit_file(self) -> str:
        lines = [
            f"# Converted from {self.path} to pure GDScript (ADR-0011).",
            "extends RefCounted",
            "",
            "@warning_ignore(\"unused_parameter\", \"shadowed_global_identifier\")",
            "static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:",
        ]
        for loc in self.locals_order:
            lines.append(f"\tvar {safe_ident(loc)}: Variant = null")
        lines.extend(self.emit_stmts(self.tree.body, 1))
        lines.append("\treturn window if window is Dictionary else {}")
        lines.append("")
        return "\n".join(lines)


def layout_key_and_rel(repo_path: str) -> tuple[str, str]:
    """Map e.g. 'client/root/uiscript/loginwindow.py' -> ('uiscript/loginwindow', 'uiscript/loginwindow.gd')
    and 'client/locale/common/ui/loginwindow.py' -> ('locale/common/ui/loginwindow', 'locale_common_ui/loginwindow.gd')."""
    low = repo_path.replace("\\", "/").lower()
    if low.startswith("client/root/uiscript/"):
        stem = os.path.splitext(low[len("client/root/uiscript/"):])[0]
        return f"uiscript/{stem}", f"uiscript/{stem}.gd"
    if low.startswith("client/locale/common/ui/"):
        stem = os.path.splitext(low[len("client/locale/common/ui/"):])[0]
        return f"locale/common/ui/{stem}", f"locale_common_ui/{stem}.gd"
    if low.startswith("client/root/scripts/"):
        stem = os.path.splitext(low[len("client/root/scripts/"):])[0]
        return f"scripts/{stem}", f"scripts/{stem}.gd"
    raise ValueError(f"unexpected layout path: {repo_path}")


def main() -> None:
    golden = json.load(open(GOLDEN, encoding="utf-8"))
    if os.path.isdir(OUT_ROOT):
        shutil.rmtree(OUT_ROOT)
    os.makedirs(os.path.join(OUT_ROOT, "uiscript"), exist_ok=True)
    os.makedirs(os.path.join(OUT_ROOT, "locale_common_ui"), exist_ok=True)

    registry_entries: list[tuple[str, str]] = []
    extra_paths = ["client/root/scripts/prodomo_loading/prodomo_loading_ui.py"]
    skipped = []
    all_paths: list[str] = []
    for path, sizes in sorted(golden["files"].items()):
        if any("error" in v for v in sizes.values()):
            skipped.append(path)
            continue
        all_paths.append(path)
    for ep in extra_paths:
        if os.path.isfile(os.path.join(REPO, ep)) and ep not in all_paths:
            all_paths.append(ep)
    for path in all_paths:
        src = open(os.path.join(REPO, path), "rb").read().decode("latin-1")
        tree = ast.parse(src, filename=path)
        gd = GdEmitter(path, tree).emit_file()
        key, rel = layout_key_and_rel(path)
        out_path = os.path.join(OUT_ROOT, rel)
        os.makedirs(os.path.dirname(out_path), exist_ok=True)
        with open(out_path, "w", encoding="utf-8", newline="\n") as fh:
            fh.write(gd)
        registry_entries.append((key, f"res://ui/layouts/{rel}"))
    # Generate UILayouts registry class.
    reg_lines = [
        "class_name UILayouts",
        "extends RefCounted",
        "## Registry of all 143 compiled pure-GDScript UI layouts converted from",
        "## client/root/uiscript/*.py and client/locale/common/ui/*.py (ADR-0011).",
        "## Zero .py files are read or executed at run time.",
        "",
        "const LAYOUT_SCRIPTS: Dictionary = {",
    ]
    for key, res_path in registry_entries:
        reg_lines.append(f"\t{gd_string(key)}: {gd_string(res_path)},")
    reg_lines.extend([
        "}",
        "",
        "static var _loaded_cache: Dictionary = {}",
        "",
        "",
        "## Normalize a legacy layout path (e.g. 'UIScript/LoginWindow.py' or",
        "## 'locale/common/ui/loginwindow.py') to a registry key without '.py'.",
        "static func normalize_key(file_name: String) -> String:",
        "\tvar key := file_name.replace(\"\\\\\", \"/\").strip_edges().to_lower()",
        "\twhile key.begins_with(\"./\"):",
        "\t\tkey = key.substr(2)",
        "\tif key.begins_with(\"client/root/\"):",
        "\t\tkey = key.substr(12)",
        "\telif key.begins_with(\"client/\"):",
        "\t\tkey = key.substr(7)",
        "\tif key.ends_with(\".py\"):",
        "\t\tkey = key.substr(0, key.length() - 3)",
        "\treturn key",
        "",
        "",
        "static func has_layout(file_name: String) -> bool:",
        "\treturn LAYOUT_SCRIPTS.has(normalize_key(file_name))",
        "",
        "",
        "## Build a layout window Dictionary in pure GDScript; returns {} if not found.",
        "static func build(file_name: String, screen_width: int, screen_height: int,",
        "\t\tplayer_name_max_len: int, dragon_soul_equipment_slot_start: int,",
        "\t\tlocale_path: String) -> Dictionary:",
        "\tvar key := normalize_key(file_name)",
        "\tif not LAYOUT_SCRIPTS.has(key):",
        "\t\treturn {}",
        "\tvar script: Script = _loaded_cache.get(key, null)",
        "\tif script == null:",
        "\t\tscript = load(String(LAYOUT_SCRIPTS[key]))",
        "\t\tif script == null:",
        "\t\t\treturn {}",
        "\t\t_loaded_cache[key] = script",
        "\tvar result: Variant = script.call(\"build\", screen_width, screen_height,",
        "\t\tplayer_name_max_len, dragon_soul_equipment_slot_start, locale_path)",
        "\treturn result if result is Dictionary else {}",
        "",
    ])
    with open(os.path.join(OUT_ROOT, "ui_layouts.gd"), "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\n".join(reg_lines))

    print(f"Converted {len(registry_entries)} layouts to pure GDScript under {OUT_ROOT}; omitted {len(skipped)} broken Reference layouts: {skipped}")


if __name__ == "__main__":
    main()
