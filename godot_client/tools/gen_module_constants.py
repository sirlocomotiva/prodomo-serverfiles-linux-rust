"""Generate the constants of every Python module the Reference client's C++ exports.

Run from anywhere: `python3 godot_client/tools/gen_module_constants.py`. For each module that
`Py_InitModule` creates in the release build of the client (`client/source/`, frozen, ADR-0009)
it writes `godot_client/modules/constants/<module>_constants.gd` with one `const` per
`PyModule_Add{Int,String,Object}Constant` on a live line, and creates
`godot_client/modules/<module>.gd` (`extends <module>_constants`) when that file does not exist
yet. An existing module file is never touched: another port owns it.

Which lines are live comes from `docs/parity/tools/gen_client.py` (`switches()`, `live()`): the
MSVC x86 predefines of the Release|Win32 build plus `UserInterface/Locale_inc.h`. A constant
added twice on live lines keeps the last value, as `PyModule_AddIntConstant` overwrites the
module dict's entry.

Each value is resolved to a literal from the live lines of every header and source under
`client/source/`: integer and character literals, `#define` macros (object- and function-like),
enum members (explicit, auto-incremented, and expressions of other members), `static const`
members, C arithmetic, casts to fixed-width types and `sizeof` of a fundamental type. A name is
looked up as C++ would: the qualifier's class or namespace (and its base classes), then outward
to the global scope; where two files define one name with different values, the definition in
the module file's include closure wins, and if that does not decide it the constant is reported
as ambiguous. An `int` constant is converted to the 32-bit `long` that `PyModule_AddIntConstant`
takes (MSVC x86: `long` is 4 bytes).

A constant that cannot be resolved is never written as a guess: it is listed in the file's
`## Unresolved:` block, printed, and the run exits 1 unless the constant is in `ALLOWED_UNRESOLVED`
with the reason. The controls in `check_controls` run before anything is written.
"""
import functools
import os
import re
import subprocess
import sys
import tempfile

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.normpath(os.path.join(HERE, '../..'))
sys.path.insert(0, os.path.join(REPO, 'docs/parity/tools'))
import gen_client  # noqa: E402
from active import (DIRECTIVE, INCLUDE, PREPROCESSOR, join_continuations,  # noqa: E402
                    read)
from gen import function_body  # noqa: E402

SOURCE = gen_client.SOURCE
CLIENT = gen_client.CLIENT
GODOT = os.path.join(REPO, 'godot_client')
MODULES_DIR = os.path.join(GODOT, 'modules')
OUT = os.path.join(MODULES_DIR, 'constants')

# Module files other ports write: only the constants file is generated for them.
OWNED_ELSEWHERE = {'wndMgr', 'grp', 'grpImage', 'grpText'}

# Constants that may stay unresolved, each with the reason. Empty: every live constant resolves.
ALLOWED_UNRESOLVED = {
}

# Names the client takes from the Windows SDK, whose headers are not in `client/`. The DirectInput
# 8 key codes of `dinput.h` (`DIK_*`, keyboard scan codes) and the virtual-key codes of
# `WinUser.h` (`VK_*`) that `EterBase/vk.h` does not define. Only names a live constant uses are
# listed; `check_sdk` refuses a name that the client source defines itself or that no constant
# uses, so this table can neither shadow the source nor grow stale.
SDK = {
    # dinput.h
    'DIK_ESCAPE': 0x01, 'DIK_1': 0x02, 'DIK_2': 0x03, 'DIK_3': 0x04, 'DIK_4': 0x05,
    'DIK_5': 0x06, 'DIK_6': 0x07, 'DIK_7': 0x08, 'DIK_8': 0x09, 'DIK_9': 0x0A, 'DIK_0': 0x0B,
    'DIK_MINUS': 0x0C, 'DIK_EQUALS': 0x0D, 'DIK_BACK': 0x0E, 'DIK_TAB': 0x0F,
    'DIK_Q': 0x10, 'DIK_W': 0x11, 'DIK_E': 0x12, 'DIK_R': 0x13, 'DIK_T': 0x14, 'DIK_Y': 0x15,
    'DIK_U': 0x16, 'DIK_I': 0x17, 'DIK_O': 0x18, 'DIK_P': 0x19, 'DIK_LBRACKET': 0x1A,
    'DIK_RBRACKET': 0x1B, 'DIK_RETURN': 0x1C, 'DIK_LCONTROL': 0x1D, 'DIK_A': 0x1E,
    'DIK_S': 0x1F, 'DIK_D': 0x20, 'DIK_F': 0x21, 'DIK_G': 0x22, 'DIK_H': 0x23, 'DIK_J': 0x24,
    'DIK_K': 0x25, 'DIK_L': 0x26, 'DIK_SEMICOLON': 0x27, 'DIK_APOSTROPHE': 0x28,
    'DIK_GRAVE': 0x29, 'DIK_LSHIFT': 0x2A, 'DIK_BACKSLASH': 0x2B, 'DIK_Z': 0x2C, 'DIK_X': 0x2D,
    'DIK_C': 0x2E, 'DIK_V': 0x2F, 'DIK_B': 0x30, 'DIK_N': 0x31, 'DIK_M': 0x32,
    'DIK_COMMA': 0x33, 'DIK_PERIOD': 0x34, 'DIK_SLASH': 0x35, 'DIK_RSHIFT': 0x36,
    'DIK_MULTIPLY': 0x37, 'DIK_LMENU': 0x38, 'DIK_SPACE': 0x39, 'DIK_CAPITAL': 0x3A,
    'DIK_F1': 0x3B, 'DIK_F2': 0x3C, 'DIK_F3': 0x3D, 'DIK_F4': 0x3E, 'DIK_F5': 0x3F,
    'DIK_F6': 0x40, 'DIK_F7': 0x41, 'DIK_F8': 0x42, 'DIK_F9': 0x43, 'DIK_F10': 0x44,
    'DIK_NUMLOCK': 0x45, 'DIK_SCROLL': 0x46, 'DIK_NUMPAD7': 0x47, 'DIK_NUMPAD8': 0x48,
    'DIK_NUMPAD9': 0x49, 'DIK_SUBTRACT': 0x4A, 'DIK_NUMPAD4': 0x4B, 'DIK_NUMPAD5': 0x4C,
    'DIK_NUMPAD6': 0x4D, 'DIK_ADD': 0x4E, 'DIK_NUMPAD1': 0x4F, 'DIK_NUMPAD2': 0x50,
    'DIK_NUMPAD3': 0x51, 'DIK_NUMPAD0': 0x52, 'DIK_DECIMAL': 0x53, 'DIK_F11': 0x57,
    'DIK_F12': 0x58, 'DIK_NEXTTRACK': 0x99, 'DIK_NUMPADENTER': 0x9C, 'DIK_RCONTROL': 0x9D,
    'DIK_MUTE': 0xA0, 'DIK_CALCULATOR': 0xA1, 'DIK_PLAYPAUSE': 0xA2, 'DIK_MEDIASTOP': 0xA4,
    'DIK_VOLUMEDOWN': 0xAE, 'DIK_VOLUMEUP': 0xB0, 'DIK_WEBHOME': 0xB2,
    'DIK_NUMPADCOMMA': 0xB3, 'DIK_DIVIDE': 0xB5, 'DIK_SYSRQ': 0xB7, 'DIK_RMENU': 0xB8,
    'DIK_PAUSE': 0xC5, 'DIK_HOME': 0xC7, 'DIK_UP': 0xC8, 'DIK_PRIOR': 0xC9, 'DIK_LEFT': 0xCB,
    'DIK_RIGHT': 0xCD, 'DIK_END': 0xCF, 'DIK_DOWN': 0xD0, 'DIK_NEXT': 0xD1,
    'DIK_INSERT': 0xD2, 'DIK_DELETE': 0xD3, 'DIK_LWIN': 0xDB, 'DIK_RWIN': 0xDC,
    'DIK_APPS': 0xDD,
    # WinUser.h
    'VK_END': 0x23, 'VK_HOME': 0x24, 'VK_LEFT': 0x25, 'VK_UP': 0x26, 'VK_RIGHT': 0x27,
    'VK_DOWN': 0x28, 'VK_DELETE': 0x2E,
}

# Fundamental types a cast or `sizeof` may name: (bytes, signed). MSVC x86: `long` is 4 bytes.
TYPES = {
    'char': (1, True), 'signed char': (1, True), 'unsigned char': (1, False),
    'BYTE': (1, False), 'UCHAR': (1, False), 'uint8_t': (1, False), 'int8_t': (1, True),
    'bool': (1, False), 'BOOL': (4, True),
    'short': (2, True), 'unsigned short': (2, False), 'WORD': (2, False), 'SHORT': (2, True),
    'USHORT': (2, False), 'int16_t': (2, True), 'uint16_t': (2, False),
    'int': (4, True), 'signed': (4, True), 'unsigned': (4, False), 'unsigned int': (4, False),
    'long': (4, True), 'unsigned long': (4, False), 'DWORD': (4, False), 'UINT': (4, False),
    'INT': (4, True), 'LONG': (4, True), 'ULONG': (4, False), 'int32_t': (4, True),
    'uint32_t': (4, False), 'size_t': (4, False),
    'long long': (8, True), 'unsigned long long': (8, False), '__int64': (8, True),
    'unsigned __int64': (8, False), 'int64_t': (8, True), 'uint64_t': (8, False),
}

CONSTANT_CALL = re.compile(
    r'PyModule_Add(Int|String|Object)Constant\s*\(\s*(\w+)\s*,\s*"([^"]+)"\s*,(.*)\)\s*;\s*$',
    re.S)

# A GDScript keyword or a name @GlobalScope already gives meaning to: a constant with one of these
# names cannot be declared as written.
GDSCRIPT_RESERVED = {
    'if', 'elif', 'else', 'for', 'while', 'match', 'when', 'break', 'continue', 'pass', 'return',
    'class', 'class_name', 'extends', 'is', 'in', 'as', 'self', 'super', 'signal', 'func',
    'static', 'const', 'enum', 'var', 'breakpoint', 'preload', 'await', 'yield', 'assert',
    'void', 'PI', 'TAU', 'INF', 'NAN', 'true', 'false', 'null', 'not', 'and', 'or',
}


class Unresolved(Exception):
    pass


# --- live lines, comments and directives ---------------------------------------------------------

@functools.lru_cache(maxsize=None)
def live_directives(path):
    """The 1-based numbers of the live `#define`, `#undef` and `#include` lines of `path`.

    `active.active_lines_with` marks only ordinary lines; this runs the same preprocessor with the
    same switches and also puts a marker before each of these directives (the directive itself is
    kept, so a `#define` still decides the conditionals after it). Comments are blanked first, so
    a directive inside a comment (`GameLib/MapOutdoorUpdate.cpp:245` closes a commented-out
    block with `#endif*/`) is not read as one. For each module file the code lines it finds must
    equal `gen_client.live(path)`, which `check_live_agrees` asserts."""
    lines = strip_comments('\n'.join(read(path))).split('\n')
    marked = []
    for number, group in join_continuations(lines):
        first = group[0]
        if re.match(r'\s*#\s*(define|undef)\b', first):
            marked.append('@@D%d@@' % number)
            marked.extend(group)
        elif re.match(r'\s*#\s*include\b', first):
            marked.append('@@D%d@@' % number)
        elif DIRECTIVE.match(first):
            marked.extend(group)
        elif INCLUDE.match(first):
            pass
        else:
            for offset in range(len(group)):
                marked.append('@@L%d@@' % (number + offset))
    with tempfile.NamedTemporaryFile('w', suffix='.cpp', delete=False, encoding='latin-1') as tmp:
        tmp.write(gen_client.switches())
        tmp.write('\n'.join(marked))
        name = tmp.name
    try:
        out = subprocess.run(PREPROCESSOR + ['-undef', '-P', '-w', '-x', 'c++', name],
                             capture_output=True, text=True, encoding='latin-1',
                             check=True).stdout
    finally:
        os.unlink(name)
    code = frozenset(int(m) for m in re.findall(r'@@L(\d+)@@', out))
    directives = frozenset(int(m) for m in re.findall(r'@@D(\d+)@@', out))
    return code, directives


def strip_comments(text):
    """Blank comments, keeping newlines and string and character literals."""
    out = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if c == '/' and text.startswith('//', i):
            j = text.find('\n', i)
            j = n if j < 0 else j
            # A `\` at the end of a `//` line continues the comment, as in C.
            while j < n and text[j - 1] == '\\':
                k = text.find('\n', j + 1)
                out.append(' ' * (j - i) + '\n')
                i = j + 1
                j = n if k < 0 else k
            out.append(' ' * (j - i))
            i = j
        elif c == '/' and text.startswith('/*', i):
            j = text.find('*/', i + 2)
            j = n if j < 0 else j + 2
            out.append(re.sub(r'[^\n]', ' ', text[i:j]))
            i = j
        elif c in '"\'':
            j = i + 1
            while j < n and text[j] != c and text[j] != '\n':
                j += 2 if text[j] == '\\' else 1
            out.append(text[i:j + 1])
            i = j + 1
        else:
            out.append(c)
            i += 1
    return ''.join(out)


@functools.lru_cache(maxsize=None)
def source(path):
    """(comment-free physical lines, live code line numbers, live directive line numbers)."""
    lines = strip_comments('\n'.join(read(path))).split('\n')
    code, directives = live_directives(path)
    return lines, code, directives


def all_files():
    found = []
    for root, _, names in os.walk(SOURCE):
        for name in sorted(names):
            if name.lower().endswith(('.h', '.hpp', '.cpp', '.inl')):
                found.append(os.path.join(root, name))
    return sorted(found)


def rel(path):
    return os.path.relpath(path, CLIENT)


# --- include closure -----------------------------------------------------------------------------

@functools.lru_cache(maxsize=None)
def by_lower():
    index = {}
    for path in all_files():
        index.setdefault(os.path.normcase(path).lower(), path)
        index.setdefault(('base', os.path.basename(path).lower()), []).append(path)
    return index


def resolve_include(including, target):
    index = by_lower()
    for base in (os.path.dirname(including), SOURCE):
        candidate = os.path.normpath(os.path.join(base, target.replace('\\', '/'))).lower()
        if candidate in index:
            return index[candidate]
    same = index.get(('base', os.path.basename(target.replace('\\', '/')).lower()), [])
    return same[0] if len(same) == 1 else None


@functools.lru_cache(maxsize=None)
def closure(path):
    """Every file `path` includes, directly or not, through live `#include "..."` lines."""
    seen = []
    todo = [path]
    while todo:
        current = todo.pop()
        if current in seen:
            continue
        seen.append(current)
        raw = read(current)
        _, _, directives = source(current)
        for number in sorted(directives):
            match = re.match(r'\s*#\s*include\s*[<"]([^">]+)[">]', raw[number - 1])
            if match:
                target = resolve_include(current, match.group(1))
                if target:
                    todo.append(target)
    return frozenset(seen)


# --- tokens --------------------------------------------------------------------------------------

TOKEN = re.compile(r"""
    (?P<num>(?:0[xX][0-9A-Fa-f]+|\d+\.\d*(?:[eE][-+]?\d+)?[fFlL]?|\.\d+[fF]?|\d+)[uUlL]*)
  | (?P<chr>'(?:\\.|[^'\\])+')
  | (?P<str>"(?:\\.|[^"\\])*")
  | (?P<name>::?\s*[A-Za-z_]\w*(?:\s*::\s*[A-Za-z_]\w*)*|[A-Za-z_]\w*(?:\s*::\s*[A-Za-z_]\w*)*)
  | (?P<op><<|>>|<=|>=|==|!=|&&|\|\||[-+*/%&|^~!<>?:()\[\],;{}=.#])
  | (?P<ws>\s+)
  | (?P<bad>.)
""", re.X)


def tokens(text, line=0):
    """[(kind, text, line)]; a qualified name such as `UI::CWindow::X` is one token."""
    out = []
    for match in TOKEN.finditer(text):
        kind = match.lastgroup
        value = match.group()
        if kind == 'ws':
            line += value.count('\n')
            continue
        if kind == 'name':
            value = re.sub(r'\s+', '', value)
            if value.startswith(':') and not value.startswith('::'):
                out.append(('op', ':', line))
                value = value[1:]
        out.append((kind, value, line))
        line += value.count('\n')
    return out


# --- declarations --------------------------------------------------------------------------------

class Definition:
    """One name a value can come from: a macro, an enum member or a constant."""

    def __init__(self, kind, name, path, line, scope, expr=None, params=None, previous=None,
                 offset=0):
        self.kind = kind          # 'macro', 'enum', 'const', 'sdk'
        self.name = name
        self.path = path
        self.line = line
        self.scope = scope        # tuple of enclosing namespace and class names
        self.expr = expr          # list of tokens, or None for an auto-incremented member
        self.params = params      # a function-like macro's parameter names
        self.previous = previous  # the auto-incremented member's predecessor (Definition)
        self.offset = offset

    def where(self):
        return '%s:%d' % (rel(self.path), self.line)


class Table:
    def __init__(self):
        self.macros = {}     # name -> [Definition]
        self.names = {}      # (scope, name) -> [Definition]
        self.scopes = {}     # scope tuple -> set of base names (a class's bases)
        self.scope_files = {}
        self.blocks = {}     # path -> [(first line, last line)] of the outermost brace blocks

    def add(self, definition):
        self.names.setdefault((definition.scope, definition.name), []).append(definition)


def parse_macros(table, path):
    lines, _, directives = source(path)
    raw = read(path)
    for number in sorted(directives):
        group = [raw[number - 1]]
        index = number - 1
        while group[-1].endswith('\\') and index + 1 < len(raw):
            index += 1
            group.append(raw[index])
        text = strip_comments(' '.join(part.rstrip('\\') for part in group))
        match = re.match(r'\s*#\s*define\s+([A-Za-z_]\w*)(\(([^)]*)\))?\s*(.*)$', text)
        if not match:
            continue
        params = None
        if match.group(2) is not None:
            params = [p.strip() for p in match.group(3).split(',') if p.strip()]
        table.macros.setdefault(match.group(1), []).append(Definition(
            'macro', match.group(1), path, number, (), tokens(match.group(4).strip()),
            params=params))


def statement_until(toks, start, stops):
    """The index of the first token in `stops` at bracket depth 0 from `start`."""
    depth = 0
    for index in range(start, len(toks)):
        value = toks[index][1]
        if depth == 0 and value in stops and toks[index][0] == 'op':
            return index
        if value in '([{' and toks[index][0] == 'op':
            depth += 1
        elif value in ')]}' and toks[index][0] == 'op':
            if depth == 0:
                return index
            depth -= 1
        elif depth == 0 and value in stops and toks[index][0] == 'op':
            return index
    return len(toks)


def split_commas(toks):
    parts, depth, current = [], 0, []
    for token in toks:
        if token[0] == 'op' and token[1] in '([{':
            depth += 1
        elif token[0] == 'op' and token[1] in ')]}':
            depth -= 1
        if depth == 0 and token == ('op', ',', token[2]):
            parts.append(current)
            current = []
        else:
            current.append(token)
    if current:
        parts.append(current)
    return parts


def parse_enum(table, path, scope, toks, start):
    """Parse `enum [Name] [: type] { ... }` at `start` (the `enum` token); return the index after
    the closing brace."""
    index = start + 1
    name = None
    if toks[index][1] in ('class', 'struct'):
        index += 1
    if toks[index][0] == 'name':
        name = toks[index][1]
        index += 1
    if toks[index][1] == ':':
        while toks[index][1] != '{' and toks[index][1] != ';':
            index += 1
    if toks[index][1] != '{':
        return index  # a forward declaration or an enum-typed declaration
    end = statement_until(toks, index + 1, ())
    body = toks[index + 1:end]
    previous = None
    scopes = [scope]
    if name:
        scopes.append(scope + (name,))
        table.scopes.setdefault(scope + (name,), set())
    for part in split_commas(body):
        if not part or part[0][0] != 'name':
            continue
        member = part[0][1]
        if len(part) > 1 and part[1][1] == '=':
            definition = Definition('enum', member, path, part[0][2], scope, expr=part[2:])
        else:
            definition = Definition('enum', member, path, part[0][2], scope, previous=previous,
                                    offset=1 if previous else 0)
        for where in scopes:
            copy = Definition(definition.kind, member, path, definition.line, where,
                              definition.expr, previous=definition.previous,
                              offset=definition.offset)
            copy.scope_of_value = scope
            table.add(copy)
        definition.scope_of_value = scope
        previous = definition
    return end + 1


def parse_declarations(table, path):
    lines, code, _ = source(path)
    text = '\n'.join(line if number + 1 in code else '' for number, line in enumerate(lines))
    toks = tokens(text, 1)
    stack = []  # entries: (kind, name) with kind in 'scope', 'block', 'transparent'
    index = 0
    pending = []  # tokens of the current statement at a declaration scope

    def scope():
        return tuple(name for kind, name in stack if kind == 'scope')

    def in_block():
        return any(kind == 'block' for kind, _ in stack)

    outer = None  # the line of the `{` that opened the outermost block (a function body)
    while index < len(toks):
        kind, value, line = toks[index]
        if kind == 'name' and value == 'enum':
            # An enum local to a function (`PythonEffectModule.cpp:114` declares `FLY_NONE`, ...
            # inside `initeffect`) is visible only in that function: its scope names the block.
            where = local_scope(path, outer) if in_block() else scope()
            if in_block():
                table.scopes.setdefault(where, set())
            index = parse_enum(table, path, where, toks, index)
            pending = []
            continue
        if kind == 'name' and value == 'namespace':
            if index + 1 < len(toks) and toks[index + 1][1] == '{':
                stack.append(('transparent', ''))
                index += 2
                continue
            if index + 2 < len(toks) and toks[index + 2][1] == '{':
                stack.append(('scope', toks[index + 1][1]))
                table.scopes.setdefault(scope(), set())
                index += 3
                pending = []
                continue
        if kind == 'name' and value in ('class', 'struct', 'union') and not in_block():
            stop = statement_until(toks, index + 1, ('{', ';', '('))
            if stop < len(toks) and toks[stop][1] == '{':
                header = toks[index + 1:stop]
                names = [t[1] for t in header if t[0] == 'name'
                         and t[1] not in ('public', 'private', 'protected', 'virtual', 'final')]
                colon = next((i for i, t in enumerate(header) if t[1] == ':'), None)
                own = [t[1] for t in (header if colon is None else header[:colon])
                       if t[0] == 'name' and t[1] not in ('final',)
                       and not t[1].startswith('__declspec')]
                cls = own[-1] if own else ''
                bases = set()
                if colon is not None:
                    bases = {t[1].split('::')[-1] for t in header[colon + 1:] if t[0] == 'name'
                             and t[1] not in ('public', 'private', 'protected', 'virtual')}
                del names
                stack.append(('scope', cls) if cls else ('transparent', ''))
                if cls:
                    table.scopes.setdefault(scope(), set()).update(bases)
                    table.scope_files.setdefault(scope(), set()).add(path)
                index = stop + 1
                pending = []
                continue
        if kind == 'str' and value == '"C"' and pending and pending[-1][1] == 'extern' \
                and index + 1 < len(toks) and toks[index + 1][1] == '{':
            stack.append(('transparent', ''))
            index += 2
            pending = []
            continue
        if kind == 'op' and value == '{':
            if not in_block():
                outer = line
            stack.append(('block', ''))
            pending = []
            index += 1
            continue
        if kind == 'op' and value == '}':
            if stack:
                closed = stack.pop()
                if closed[0] == 'block' and not in_block():
                    table.blocks.setdefault(path, []).append((outer, line))
            pending = []
            index += 1
            continue
        if kind == 'op' and value == ';':
            if not in_block():
                record_constants(table, path, scope(), pending)
            pending = []
            index += 1
            continue
        pending.append(toks[index])
        index += 1


def local_scope(path, line):
    return ('<function body at %s:%d>' % (rel(path), line),)


def record_constants(table, path, scope, statement):
    """`[static] const[expr] T NAME = expr [, NAME = expr];` at namespace or class scope."""
    words = [t[1] for t in statement if t[0] == 'name']
    if not ({'const', 'constexpr'} & set(words)) or 'typedef' in words:
        return
    first_eq = next((i for i, t in enumerate(statement) if t[1] == '='), None)
    if first_eq is None or any(t[1] in ('(', '[') for t in statement[:first_eq]):
        return
    for part in split_commas(statement):
        eq = next((i for i, t in enumerate(part) if t[1] == '='), None)
        if eq is None or eq == 0 or part[eq - 1][0] != 'name':
            continue
        name = part[eq - 1][1]
        definition = Definition('const', name, path, part[eq - 1][2], scope, expr=part[eq + 1:])
        definition.scope_of_value = scope
        table.add(definition)


@functools.lru_cache(maxsize=None)
def table():
    result = Table()
    for path in all_files():
        parse_macros(result, path)
        parse_declarations(result, path)
    for name, value in SDK.items():
        definition = Definition('sdk', name, None, 0, (), expr=[('num', str(value), 0)])
        definition.scope_of_value = ()
        result.macros.setdefault(name, []).append(definition)
    return result


# --- evaluation ----------------------------------------------------------------------------------

def choose(candidates, unit, what):
    """One definition among several: a single value, or the one in the module's include
    closure; otherwise the name is ambiguous."""
    if len(candidates) == 1:
        return candidates[0]
    inside = [d for d in candidates if d.path is None or d.path in closure(unit)]
    pool = inside or candidates
    if len(pool) == 1:
        return pool[0]
    values = set()
    for definition in pool:
        try:
            values.add(Evaluator(unit).definition(definition))
        except Unresolved:
            values.add(('unresolved', definition.where()))
    if len(values) == 1:
        return pool[-1]
    raise Unresolved('%s is ambiguous: %s' % (what, ', '.join(
        '%s (%s)' % (d.where(), 'in scope' if d in inside else 'not included') for d in pool)))


class Evaluator:
    def __init__(self, unit):
        self.unit = unit      # the module's .cpp: decides the include closure
        self.active = []      # definitions being evaluated, to catch a cycle
        self.used = []        # every definition the value came through

    # Name lookup.

    def bases(self, scope):
        out = []
        for base in sorted(table().scopes.get(scope, ())):
            out.extend(s for s in table().scopes if s and s[-1] == base)
        return out

    def in_scope(self, scope, name, seen=None):
        seen = set() if seen is None else seen
        if scope in seen:
            return []
        seen.add(scope)
        found = table().names.get((scope, name), [])
        if found:
            return found
        for base in self.bases(scope):
            found = self.in_scope(base, name, seen)
            if found:
                return found
        return []

    def lookup(self, qualified, scope):
        t = table()
        parts = qualified.split('::')
        if parts[0] == '':
            parts = parts[1:]
            scope = ()
        name = parts[-1]
        qualifier = tuple(parts[:-1])
        if qualifier:
            candidates = []
            # The qualifier names a scope seen from `scope` outward, or from the global scope.
            targets = [s for s in t.scopes if s[-len(qualifier):] == qualifier]
            targets.sort(key=len)
            for target in targets:
                candidates.extend(self.in_scope(target, name))
            if not candidates:
                raise Unresolved('%s is not defined in client/source' % qualified)
            return choose(candidates, self.unit, qualified)
        for depth in range(len(scope), -1, -1):
            found = self.in_scope(scope[:depth], name)
            if found:
                return choose(found, self.unit, qualified)
        raise Unresolved('%s is not defined in client/source' % qualified)

    # Values.

    def definition(self, definition):
        if definition in self.active:
            raise Unresolved('%s refers to itself (%s)' % (definition.name, definition.where()))
        self.active.append(definition)
        self.used.append(definition)
        try:
            if definition.expr is None:
                if definition.previous is None:
                    return 0
                return self.definition(definition.previous) + 1
            return self.expression(definition.expr, definition.scope_of_value)
        finally:
            self.active.pop()

    def expression(self, toks, scope):
        toks = self.expand(list(toks), set())
        parser = Parser(toks, self, scope)
        value = parser.ternary()
        if parser.index != len(toks):
            raise Unresolved('cannot parse %r' % ' '.join(t[1] for t in toks))
        return value

    def macro(self, name):
        found = table().macros.get(name)
        if not found:
            return None
        return choose(found, self.unit, name)

    def expand(self, toks, hidden):
        """Replace macros, as the preprocessor would, before the expression is parsed."""
        out = []
        index = 0
        while index < len(toks):
            kind, value, line = toks[index]
            if kind == 'name' and '::' not in value and value not in hidden:
                definition = self.macro(value)
                if definition is not None and definition.kind == 'sdk':
                    self.used.append(definition)
                    out.extend(definition.expr)
                    index += 1
                    continue
                if definition is not None and definition.params is None:
                    self.used.append(definition)
                    out.extend(self.expand(definition.expr, hidden | {value}))
                    index += 1
                    continue
                if definition is not None and index + 1 < len(toks) \
                        and toks[index + 1][1] == '(':
                    end = statement_until(toks, index + 2, ())
                    args = split_commas(toks[index + 2:end])
                    if len(args) != len(definition.params):
                        raise Unresolved('macro %s takes %d arguments' % (
                            value, len(definition.params)))
                    if any(t[1] in ('#', '##') for t in definition.expr):
                        raise Unresolved('macro %s pastes or stringizes' % value)
                    self.used.append(definition)
                    body = []
                    for token in definition.expr:
                        if token[0] == 'name' and token[1] in definition.params:
                            body.extend(self.expand(args[definition.params.index(token[1])],
                                                    hidden))
                        else:
                            body.append(token)
                    out.extend(self.expand(body, hidden | {value}))
                    index = end + 1
                    continue
            out.append(toks[index])
            index += 1
        return out

    def name(self, qualified, scope):
        if qualified in ('true', 'TRUE'):
            return 1
        if qualified in ('false', 'FALSE', 'NULL', 'nullptr'):
            return 0
        return self.definition(self.lookup(qualified, scope))


def number(text):
    body = text.rstrip('uUlL')
    if re.search(r'[.eE]', body) and not body.lower().startswith('0x') or body.endswith(('f', 'F')) \
            and not body.lower().startswith('0x'):
        raise Unresolved('floating literal %s' % text)
    if body.lower().startswith('0x'):
        return int(body, 16)
    if len(body) > 1 and body.startswith('0'):
        return int(body, 8)
    return int(body)


ESCAPES = {'n': 10, 't': 9, 'r': 13, '0': 0, '\\': 92, "'": 39, '"': 34, 'a': 7, 'b': 8,
           'f': 12, 'v': 11}


def character(text):
    body = text[1:-1]
    if body.startswith('\\'):
        if body[1] == 'x':
            return int(body[2:], 16)
        if body[1:].isdigit():
            return int(body[1:], 8)
        return ESCAPES[body[1]]
    if len(body) != 1:
        raise Unresolved('multi-character literal %s' % text)
    value = ord(body)
    return value - 256 if value > 127 else value  # MSVC `char` is signed


def convert(value, kind):
    size, signed = TYPES[kind]
    bits = size * 8
    if kind == 'bool':
        return 1 if value else 0
    value &= (1 << bits) - 1
    if signed and value >= 1 << (bits - 1):
        value -= 1 << bits
    return value


def c_div(a, b, op):
    if b == 0:
        raise Unresolved('division by zero')
    quotient = abs(a) // abs(b) * (1 if (a < 0) == (b < 0) else -1)
    return quotient if op == '/' else a - quotient * b


class Parser:
    """C expression parser over expanded tokens: precedence climbing, values as Python ints."""

    BINARY = [('||',), ('&&',), ('|',), ('^',), ('&',), ('==', '!='), ('<', '>', '<=', '>='),
              ('<<', '>>'), ('+', '-'), ('*', '/', '%')]

    def __init__(self, toks, evaluator, scope):
        self.toks = toks
        self.index = 0
        self.evaluator = evaluator
        self.scope = scope

    def peek(self, offset=0):
        index = self.index + offset
        return self.toks[index] if index < len(self.toks) else (None, None, 0)

    def take(self, value=None):
        token = self.peek()
        if value is not None and token[1] != value:
            raise Unresolved('expected %s, found %s' % (value, token[1]))
        self.index += 1
        return token

    def ternary(self):
        condition = self.binary(0)
        if self.peek()[1] == '?':
            self.take()
            yes = self.ternary()
            self.take(':')
            no = self.ternary()
            return yes if condition else no
        return condition

    def binary(self, level):
        if level == len(self.BINARY):
            return self.unary()
        left = self.binary(level + 1)
        while self.peek()[0] == 'op' and self.peek()[1] in self.BINARY[level]:
            op = self.take()[1]
            right = self.binary(level + 1)
            left = self.apply(op, left, right)
        return left

    @staticmethod
    def apply(op, a, b):
        if op in ('/', '%'):
            return c_div(a, b, op)
        return {
            '||': lambda: int(bool(a) or bool(b)), '&&': lambda: int(bool(a) and bool(b)),
            '|': lambda: a | b, '^': lambda: a ^ b, '&': lambda: a & b,
            '==': lambda: int(a == b), '!=': lambda: int(a != b), '<': lambda: int(a < b),
            '>': lambda: int(a > b), '<=': lambda: int(a <= b), '>=': lambda: int(a >= b),
            '<<': lambda: a << b, '>>': lambda: a >> b, '+': lambda: a + b,
            '-': lambda: a - b, '*': lambda: a * b,
        }[op]()

    def cast_type(self):
        """The fundamental type spelled from the current token up to `)`, or None."""
        words = []
        offset = 0
        while self.peek(offset)[0] == 'name':
            words.append(self.peek(offset)[1])
            offset += 1
        if words and self.peek(offset)[1] == ')' and ' '.join(words) in TYPES:
            return ' '.join(words), offset
        return None, 0

    def unary(self):
        kind, value, _ = self.peek()
        if kind == 'op' and value in ('-', '+', '~', '!'):
            self.take()
            operand = self.unary()
            return {'-': -operand, '+': operand, '~': ~operand, '!': int(not operand)}[value]
        if kind == 'op' and value == '(':
            cast, width = (None, 0)
            if self.peek(1)[0] == 'name':
                self.index += 1
                cast, width = self.cast_type()
                self.index -= 1
            if cast:
                self.index += 1 + width + 1
                return convert(self.unary(), cast)
            self.take('(')
            inner = self.ternary()
            self.take(')')
            return inner
        if kind == 'name' and value in ('static_cast', 'reinterpret_cast'):
            self.take()
            self.take('<')
            words = []
            while self.peek()[1] != '>':
                words.append(self.take()[1])
            self.take('>')
            if ' '.join(words) not in TYPES:
                raise Unresolved('cast to %s' % ' '.join(words))
            self.take('(')
            inner = self.ternary()
            self.take(')')
            return convert(inner, ' '.join(words))
        if kind == 'name' and value == 'sizeof':
            self.take()
            self.take('(')
            cast, width = self.cast_type()
            if not cast:
                raise Unresolved('sizeof of a type that is not fundamental')
            self.index += width
            self.take(')')
            return TYPES[cast][0]
        if kind == 'num':
            self.take()
            return number(value)
        if kind == 'chr':
            self.take()
            return character(value)
        if kind == 'name':
            self.take()
            if self.peek()[1] == '(':
                raise Unresolved('call to %s' % value)
            return self.evaluator.name(value, self.scope)
        raise Unresolved('unexpected %r' % value)


# --- modules -------------------------------------------------------------------------------------

def module_constants():
    """[(module, cpp path, init line, [(name, kind, expr text, line)])] of the release build, in
    source order; the module discovery is `gen_client.modules`'."""
    found = []
    for path in gen_client.cpp_files('UserInterface', 'EterPythonLib', 'ScriptLib'):
        raw = read(path)
        active = gen_client.live(path)
        for index, line in enumerate(raw):
            match = gen_client.INIT.search(gen_client.code(line))
            if not match or index + 1 not in active:
                continue
            module = match.group(1)
            calls = []
            number = index
            while number < len(raw) and not raw[number].startswith('}'):
                text = gen_client.code(raw[number])
                if 'PyModule_Add' in text and number + 1 in active:
                    statement = text
                    last = number
                    while ';' not in statement:
                        last += 1
                        statement += '\n' + gen_client.code(raw[last])
                    call = CONSTANT_CALL.search(strip_comments(statement))
                    if not call:
                        raise SystemExit('%s:%d: a constant this generator cannot read: %s' % (
                            rel(path), number + 1, statement.strip()))
                    calls.append((call.group(3), call.group(1), call.group(4).strip(),
                                  number + 1))
                    number = last
                number += 1
            found.append((module, path, index + 1, calls))
    return found


def resolve(module, path, kind, expression, line):
    """(literal for GDScript, the Python value) of one constant's argument."""
    if kind == 'String':
        parts = re.findall(r'"((?:\\.|[^"\\])*)"', expression)
        if not parts or re.sub(r'"(?:\\.|[^"\\])*"', '', expression).strip():
            raise Unresolved('a string constant that is not a literal')
        text = ''.join(parts)
        if any(ord(c) > 126 for c in text):
            raise Unresolved('a string constant with non-ASCII bytes')
        return '"%s"' % text, text
    if kind == 'Object':
        raise Unresolved('an object constant')
    evaluator = Evaluator(path)
    block = next(((first, last) for first, last in table().blocks.get(path, [])
                  if first <= line <= last), None)
    scope = local_scope(path, block[0]) if block else ()
    value = evaluator.expression(tokens(expression), scope)
    value = convert(value, 'long')  # PyModule_AddIntConstant(PyObject*, const char*, long)
    return str(value), value


def generate(use_switches=True):
    """{module: {'path', 'line', 'constants': [(name, literal, value, line, overridden)],
    'unresolved': [(name, line, expression, reason)]}}"""
    result = {}
    for module, path, init_line, calls in module_constants() if use_switches \
            else unfiltered_constants():
        entry = result.setdefault(module, {'path': path, 'line': init_line, 'order': [],
                                           'values': {}, 'unresolved': {}, 'lines': {}})
        for name, kind, expression, line in calls:
            if name in entry['values'] or name in entry['unresolved']:
                entry['order'].remove(name)
                entry['values'].pop(name, None)
                entry['unresolved'].pop(name, None)
            entry['lines'].setdefault(name, []).append(line)
            entry['order'].append(name)
            try:
                entry['values'][name] = resolve(module, path, kind, expression, line)
            except Unresolved as error:
                entry['unresolved'][name] = (expression, str(error))
    return result


def unfiltered_constants():
    """The mutant of `module_constants` for the controls: every line counts as live."""
    original = gen_client.live
    gen_client.live = lambda path: frozenset(range(1, len(read(path)) + 1))
    try:
        return module_constants()
    finally:
        gen_client.live = original


# --- controls ------------------------------------------------------------------------------------

# (module, constant, expected value, why). None means the constant must be absent.
CONTROLS = (
    # Positive: `ENABLE_SASH_SYSTEM` is defined in `UserInterface/Locale_inc.h:25`; the `#ifdef`
    # adds 1 and the `#else` adds 0, so a filter that ignores the switch keeps the 0.
    ('app', 'ENABLE_SASH_SYSTEM', 1, 'switch on, #ifdef branch'),
    # Negative: `ENABLE_PRIVATE_SHOP_REFINE_ELEMENT` is commented out in `Locale_inc.h:138`.
    ('app', 'ENABLE_PRIVATE_SHOP_REFINE_ELEMENT', 0, 'switch off, #else branch'),
    # `UI::CWindow` alignment enum (`EterPythonLib/PythonWindow.h`), counted by hand.
    # `UI::CWindow`'s alignment enums (`EterPythonLib/PythonWindow.h:19-28`, explicit values).
    ('wndMgr', 'HORIZONTAL_ALIGN_LEFT', 0, 'explicit enum value'),
    ('wndMgr', 'HORIZONTAL_ALIGN_CENTER', 1, 'explicit enum value'),
    ('wndMgr', 'HORIZONTAL_ALIGN_RIGHT', 2, 'explicit enum value'),
    ('wndMgr', 'VERTICAL_ALIGN_TOP', 0, 'explicit enum value'),
    ('wndMgr', 'VERTICAL_ALIGN_CENTER', 1, 'explicit enum value'),
    ('wndMgr', 'VERTICAL_ALIGN_BOTTOM', 2, 'explicit enum value'),
    # Absent: `PythonConfigModule.cpp:92-94` adds `SAVE_PET` only under `ENABLE_PET_SYSTEM`,
    # which no client file defines (`ENABLE_PET_SLOT`, `Locale_inc.h:88`, is another switch),
    # and has no `#else`.
    ('cfg', 'SAVE_PET', None, 'switch off, no #else'),
    # A DirectInput code from the SDK table.
    ('app', 'DIK_ESCAPE', 1, 'dinput.h'),
)

# Counted by hand: `CItemData::EItemType` (`GameLib/ItemData.h:120-160`) has no explicit value
# and no conditional; `ITEM_TYPE_NONE` (line 122) is 0, one member per line, so
# `ITEM_TYPE_TALISMAN` (line 157, the one member without a `//n` comment) is 157 - 122 = 35.
HAND_COUNTED = ('item', 'ITEM_TYPE_TALISMAN', 35)


def check_controls(result):
    failures = []
    for module, name, expected, why in CONTROLS + (HAND_COUNTED + ('hand count',),):
        entry = result.get(module)
        if '"%s"' % name not in '\n'.join(read(entry['path'])):
            failures.append('control %s.%s: the name is not in %s, so absence proves nothing' % (
                module, name, rel(entry['path'])))
            continue
        got = None if entry is None else entry['values'].get(name, (None, None))[1]
        if got != expected:
            failures.append('control %s.%s (%s): expected %r, got %r' % (
                module, name, why, expected, got))
    return failures


def check_sdk():
    """Every `SDK` name is used by a live constant and defined nowhere in `client/source`."""
    problems = []
    t = table()
    for name in SDK:
        own = [d for d in t.macros.get(name, []) if d.kind != 'sdk']
        if own or any(key[1] == name for key in t.names):
            problems.append('SDK name %s is defined in client/source' % name)
    used = set()
    for _, path, _, calls in module_constants():
        for _, _, expression, _ in calls:
            used.update(re.findall(r'\b[A-Z]+_\w+\b', expression))
    problems.extend('SDK name %s is not used by any constant' % name
                    for name in SDK if name not in used)
    return problems


def check_live_agrees():
    """`live_directives` marks the same code lines as `gen_client.live`."""
    problems = []
    for _, path, _, _ in module_constants():
        # Only lines with code count: a `#endif` inside a comment (`PythonQuest.cpp:157`) moves
        # what `gen_client.live` calls live within the comment, where nothing is read.
        lines = source(path)[0]
        has_code = {n + 1 for n, line in enumerate(lines) if line.strip()}
        if live_directives(path)[0] & has_code != gen_client.live(path) & has_code:
            problems.append('live lines disagree for %s' % rel(path))
    return problems


# --- output --------------------------------------------------------------------------------------

def constants_file(module, entry):
    out = ['# Generated by godot_client/tools/gen_module_constants.py from the Reference client\'s',
           '# release build; do not edit. Regenerate after a change to the generator.',
           '## Constants of the "%s" module (%s:%d).' % (module, rel(entry['path']),
                                                         entry['line']),
           'class_name %s_constants' % module,
           'extends RefCounted',
           '']
    for name in entry['order']:
        if name in entry['unresolved']:
            expression, reason = entry['unresolved'][name]
            out.insert(3, '## Unresolved: %s (%s:%d): %s  [%s]' % (
                name, rel(entry['path']), entry['lines'][name][-1],
                ' '.join(expression.split()), reason))
    if entry['unresolved']:
        out.insert(3, '##')
    for name in entry['order']:
        if name not in entry['values']:
            continue
        literal = entry['values'][name][0]
        lines = entry['lines'][name]
        note = '' if len(lines) == 1 else ' (last of lines %s)' % ', '.join(map(str, lines))
        out.append('const %s = %s  # %s:%d%s' % (name, literal, rel(entry['path']), lines[-1],
                                                 note))
    return '\n'.join(out) + '\n'


def module_file(module, entry):
    return ('## Port of the "%s" module (%s). Functions are ported by the ports that need them.\n'
            'class_name %s\nextends %s_constants\n' % (module, rel(entry['path']), module,
                                                        module))


def main():
    result = generate()
    problems = check_controls(result) + check_sdk() + check_live_agrees()
    mutant = check_controls(generate(use_switches=False))
    if not mutant:
        problems.append('mutant: without the switch filtering every control still passes')
    for name in sorted(GDSCRIPT_RESERVED):
        for module, entry in result.items():
            if name in entry['order']:
                problems.append('%s.%s is reserved in GDScript' % (module, name))
    if problems:
        for problem in problems:
            print('error:', problem)
        return 1
    for line in mutant:
        print('mutant (switch filtering off) fails as it must:', line)

    os.makedirs(OUT, exist_ok=True)
    failed = False
    created = []
    total = 0
    for module in sorted(result, key=str.lower):
        entry = result[module]
        with open(os.path.join(OUT, '%s_constants.gd' % module), 'w', encoding='utf-8') as handle:
            handle.write(constants_file(module, entry))
        total += len(entry['values'])
        target = os.path.join(MODULES_DIR, '%s.gd' % module)
        if module not in OWNED_ELSEWHERE and not os.path.exists(target):
            with open(target, 'w', encoding='utf-8') as handle:
                handle.write(module_file(module, entry))
            created.append(module)
        for name, (expression, reason) in entry['unresolved'].items():
            allowed = ALLOWED_UNRESOLVED.get('%s.%s' % (module, name))
            print('unresolved %s.%s (%s:%d): %s [%s]%s' % (
                module, name, rel(entry['path']), entry['lines'][name][-1],
                ' '.join(expression.split()), reason,
                ' (allowed: %s)' % allowed if allowed else ''))
            failed = failed or not allowed
    print('%d modules, %d constants written; module files created: %s' % (
        len(result), total, ', '.join(created) or 'none'))
    return 1 if failed else 0


if __name__ == '__main__':
    sys.exit(main())
