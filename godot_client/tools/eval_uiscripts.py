#!/usr/bin/env python3
"""The independent witness for the layout evaluator (`godot_client/ui/pyscript/`).

Executes every original layout file (`client/root/uiscript/*.py`, `client/locale/common/ui/*.py`)
with CPython, as `ui.PythonScriptLoader.LoadScriptFile` (`client/root/ui.py:8406`) executes it
with Python 2, at two screen sizes, and writes `godot_client/tests/golden/uiscript_windows.json`.
`godot_client/tests/test_uiscript_eval.gd` compares the GDScript evaluator with it.

Python 3 differs from Python 2 on this subset in one operator and in text, and nothing else is
changed:
- `/` on two ints floors in Python 2. An AST transform replaces every `/` (and `/=`) with a call
  that floors when both operands are ints (`bool` included) and divides otherwise.
- A float is written as its `repr` and its eight little-endian bytes, which the test compares,
  since Godot's decimal parsers are not correctly rounded.
- A Python 2 string literal is the file's bytes. The file is read as Latin-1 (one character per
  byte), and an AST transform decodes every string constant from those bytes with code page
  1250, the code page the shipped client's `loca.cfg` selects, as the client's engine does when
  it draws the text. A byte the code page leaves undefined keeps its number, as
  `MultiByteToWideChar` does. The files hold no backslash escape whose meaning differs (`\\u`,
  `\\U`, `\\N`); the script checks that.

The modules a layout imports are stubs holding the same values the GDScript side reads:
`item`, `app`, `player` and `chr` constants parsed from `godot_client/modules/constants/
<module>_constants.gd`; `uiScriptLocale` and `localeInfo` built from the converted locale files
(`godot_client/assets/data/locale/locale_interface/<lang>.txt`, `.../locale_game/<lang>.txt`)
for the locale `godot_client/assets/data/client/loca.cfg` names, following
`client/root/uiscriptlocale.py` and `client/root/localeinfo.py` (EUROPE service, multi-language
build). Imports other than the sandbox's (`client/root/ui.py` `LoadScriptFile`) raise ImportError.

Run from the repository root: `python3 godot_client/tools/eval_uiscripts.py`.
"""
import ast
import glob
import json
import os
import re
import struct
import sys
import tokenize
import io
import types

REPO = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..'))
GODOT = os.path.join(REPO, 'godot_client')
ASSETS = os.path.join(GODOT, 'assets/data')
CONSTANTS = os.path.join(GODOT, 'modules/constants')
OUT = os.path.join(GODOT, 'tests/golden/uiscript_windows.json')
LAYOUT_GLOBS = ['client/root/uiscript/*.py', 'client/locale/common/ui/*.py']
SIZES = [(800, 600), (1920, 1080)]
SANDBOX_MODULES = ['uiScriptLocale', 'localeInfo', 'sys', 'item', 'app', 'player', 'utils']
CODEPAGE = 1250


def cp1250_char(code):
    try:
        return bytes([code]).decode('cp1250')
    except UnicodeDecodeError:
        return chr(code)


def decode_cp1250(text_latin1):
    return ''.join(cp1250_char(ord(c)) if ord(c) >= 0x80 else c for c in text_latin1)


def read_constants(module):
    """`const NAME = value` lines of a generated `<module>_constants.gd`."""
    path = os.path.join(CONSTANTS, module + '_constants.gd')
    values = {}
    with open(path, encoding='utf-8') as handle:
        for line in handle:
            match = re.match(r'const\s+([A-Za-z_][A-Za-z_0-9]*)\s*(?::\s*\w+\s*)?=\s*(.+?)\s*(#.*)?$', line)
            if not match:
                continue
            raw = match.group(2)
            if re.fullmatch(r'-?(0x[0-9A-Fa-f]+|\d+)', raw):
                values[match.group(1)] = int(raw, 0)
            elif re.fullmatch(r'-?\d+\.\d*(e[-+]?\d+)?', raw):
                values[match.group(1)] = float(raw)
            elif raw.startswith('"') and raw.endswith('"'):
                values[match.group(1)] = json.loads(raw)
            else:
                raise SystemExit('%s: unparsed constant %r' % (path, line))
    return values


def read_loca():
    """`LocaleService_LoadConfig` (`client/source/UserInterface/Locale.cpp:33`): loca.cfg is
    `"%d %s"`, the code page and the locale name; the path is `locale/<name>`."""
    with open(os.path.join(ASSETS, 'client/loca.cfg'), encoding='latin-1') as handle:
        code, name = handle.readline().split()[:2]
    return int(code), name


def readlines(path):
    """`client/root/system.py` `pack_file(path, 'r').readlines()` over the converted asset."""
    with open(os.path.join(ASSETS, path), 'rb') as handle:
        data = handle.read().decode('utf-8').replace('\r\n', '\n')
    lines = []
    while data:
        end = data.find('\n')
        stop = len(data) if end < 0 else end + 1
        lines.append(data[:stop])
        data = data[stop:]
    return lines


def chop_newline(line):
    # `line[:-1]` drops a last line's last character when the file ends without a newline;
    # the port fixes that Defect and drops only a "\n".
    return line[:-1] if line.endswith('\n') else line


def group3(n):
    s = str(n)
    return '.'.join([i - 3 < 0 and s[:i] or s[i - 3:i] for i in range(len(s) % 3, len(s) + 1, 3) if i])


def make_modules():
    codepage, locale_name = read_loca()
    assert codepage == CODEPAGE, codepage
    locale_path = 'locale/' + locale_name
    modules = {}
    for name in ('app', 'item', 'player', 'chr'):
        module = types.ModuleType(name)
        module.__dict__.update(read_constants(name))
        modules[name] = module
    app = modules['app']
    app.GetLocaleName = lambda: locale_name
    app.GetLocalePath = lambda: locale_path
    app.GetLocaleServiceName = lambda: 'EUROPE'
    app.GetDefaultCodePage = lambda: codepage
    assert app.ENABLE_MULTI_LANGUAGE_SYSTEM and app.ENABLE_FISH_EVENT and app.ENABLE_MULTI_TEXTLINE

    # uiscriptlocale.py, the non-ymir branch with ENABLE_MULTI_LANGUAGE_SYSTEM and FISH_EVENT.
    ui = types.ModuleType('uiScriptLocale')
    d = ui.__dict__
    d.update(AUTOBAN_QUIZ_ANSWER='ANSWER', AUTOBAN_QUIZ_REFRESH='REFRESH',
             AUTOBAN_QUIZ_REST_TIME='REST_TIME', OPTION_SHADOW='SHADOW', CODEPAGE=str(codepage))
    name = locale_path
    d.update(name=name, LOCALE_UISCRIPT_PATH='locale/common/ui/', LOGIN_PATH='locale/common/ui/login/',
             EMPIRE_PATH='%s/ui/empire/' % name, GUILD_PATH='locale/common/ui/guild/',
             SELECT_PATH='locale/common/ui/select/', WINDOWS_PATH='locale/common/ui/windows/',
             MAPNAME_PATH='locale/common/ui/mapname/')
    for key, folder in (('JOBDESC_WARRIOR_PATH', 'jobdesc_warrior'), ('JOBDESC_ASSASSIN_PATH', 'jobdesc_assassin'),
                        ('JOBDESC_SURA_PATH', 'jobdesc_sura'), ('JOBDESC_SHAMAN_PATH', 'jobdesc_shaman'),
                        ('EMPIREDESC_A', 'empiredesc_a'), ('EMPIREDESC_B', 'empiredesc_b'),
                        ('EMPIREDESC_C', 'empiredesc_c'), ('CARDS_DESC', 'minigame_okeycard'),
                        ('WORLD_BOSS_DESC_FILE', 'world_boss'), ('FISH_EVENT_DESC_FILE_NAME', 'fish_event'),
                        ('LOCALE_INTERFACE_FILE_NAME', 'locale_interface')):
        d[key] = 'locale/%s/%s.txt' % (folder, locale_name)
    d['tipList'] = '%s/loading_tips.txt' % name
    d.update(CUBE_INFO_TITLE='Recipe', CUBE_REQUIRE_MATERIAL='Requirements', CUBE_REQUIRE_MATERIAL_OR='or')
    for line in readlines(d['LOCALE_INTERFACE_FILE_NAME']):
        tokens = chop_newline(line).split('\t')
        tokens = tokens[:1] + [t.replace('\\n', '\n') for t in tokens[1:]]
        if len(tokens) >= 2:
            d[tokens[0]] = tokens[1]
    modules['uiScriptLocale'] = ui

    # localeinfo.py: the locale_game entries and the EUROPE branch's NumberToMoneyString.
    li = types.ModuleType('localeInfo')
    e = li.__dict__
    for index, line in enumerate(readlines('locale/locale_game/%s.txt' % locale_name), 1):
        tokens = chop_newline(line).split('\t')
        tokens = tokens[:1] + [t.replace('\\n', '\n') for t in tokens[1:]]
        if len(tokens) == 2 or (len(tokens) >= 3 and not tokens[2].strip()):
            e[tokens[0]] = tokens[1]
        elif len(tokens) >= 3:
            assert tokens[2].strip() in ('SA', 'SNA', 'SAA', 'SAN'), (index, line)
            e[tokens[0]] = ('function', tokens[2].strip(), tokens[1])
        else:
            raise SystemExit('locale_game line %d: Unknown TokenSize' % index)

    def NumberToMoneyString(n):
        if n <= 0:
            return '0 %s' % (e['MONETARY_UNIT0'])
        return '%s %s' % (group3(n), e['MONETARY_UNIT0'])
    e['NumberToMoneyString'] = NumberToMoneyString
    modules['localeInfo'] = li
    return modules, locale_path


def py2_div(a, b):
    if isinstance(a, int) and isinstance(b, int):
        return a // b
    return a / b


class Python2(ast.NodeTransformer):
    def visit_BinOp(self, node):
        self.generic_visit(node)
        if isinstance(node.op, ast.Div):
            return ast.copy_location(ast.Call(ast.Name('__py2_div', ast.Load()), [node.left, node.right], []), node)
        return node

    def visit_AugAssign(self, node):
        self.generic_visit(node)
        if isinstance(node.op, ast.Div):
            raise SystemExit('/= is not in the files; extend the transform first')
        return node

    def visit_Constant(self, node):
        if isinstance(node.value, str):
            return ast.copy_location(ast.Constant(decode_cp1250(node.value)), node)
        return node


def check_escapes(source, path):
    try:
        for token in tokenize.generate_tokens(io.StringIO(source).readline):
            if token.type == tokenize.STRING and re.search(r'\\[uUN]', token.string):
                raise SystemExit('%s:%d: a \\u, \\U or \\N escape differs in Python 3' % (path, token.start[0]))
    except (tokenize.TokenError, SyntaxError):
        pass


def encode(value, path):
    if isinstance(value, bool) or value is None or isinstance(value, str):
        return value
    if isinstance(value, int):
        return value
    if isinstance(value, float):
        return {'float': repr(value), 'bits': struct.pack('<d', value).hex()}
    if isinstance(value, (list, tuple)):
        return [encode(v, path) for v in value]
    if isinstance(value, dict):
        out = {}
        for k, v in value.items():
            if not isinstance(k, str):
                raise SystemExit('%s: a non-string dict key %r' % (path, k))
            out[k] = encode(v, path)
        return out
    raise SystemExit('%s: an unencodable value %r' % (path, value))


def run(path, modules, globals_):
    with open(os.path.join(REPO, path), 'rb') as handle:
        source = handle.read().decode('latin-1')
    check_escapes(source, path)
    try:
        tree = ast.parse(source, path)
    except SyntaxError as err:
        return {'error': 'SyntaxError: %s' % err.msg, 'line': err.lineno}
    tree = ast.fix_missing_locations(Python2().visit(tree))
    code = compile(tree, path, 'exec')

    def guarded_import(name, globals=None, locals=None, fromlist=(), level=0):
        if name not in SANDBOX_MODULES or name not in modules:
            raise ImportError('No module named %s' % name)
        return modules[name]
    builtins = dict(__builtins__.__dict__ if hasattr(__builtins__, '__dict__') else __builtins__)
    builtins['__import__'] = guarded_import
    globals_['__builtins__'] = builtins
    globals_['__py2_div'] = py2_div
    try:
        exec(code, globals_)
    except Exception as err:
        tb = err.__traceback__
        line = 0
        while tb is not None:
            if tb.tb_frame.f_code.co_filename == path:
                line = tb.tb_lineno
            tb = tb.tb_next
        return {'error': '%s: %s' % (type(err).__name__, err), 'line': line}
    return {'window': encode(globals_['window'], path)}


def main():
    modules, locale_path = make_modules()
    files = []
    for pattern in LAYOUT_GLOBS:
        files += sorted(os.path.relpath(p, REPO) for p in glob.glob(os.path.join(REPO, pattern)))
    result = {}
    for path in files:
        result[path] = {}
        for width, height in SIZES:
            # ui.py PythonScriptLoader.Clear and LoadScriptFile: the ScriptDictionary.
            globals_ = {
                'SCREEN_WIDTH': width, 'SCREEN_HEIGHT': height,
                'PLAYER_NAME_MAX_LEN': modules['chr'].PLAYER_NAME_MAX_LEN,
                'DRAGON_SOUL_EQUIPMENT_SLOT_START': modules['player'].DRAGON_SOUL_EQUIPMENT_SLOT_START,
                'LOCALE_PATH': locale_path,
            }
            result[path]['%dx%d' % (width, height)] = run(path, modules, globals_)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'w', encoding='utf-8') as handle:
        json.dump({'codepage': CODEPAGE, 'locale_path': locale_path, 'files': result}, handle,
                  ensure_ascii=False, indent=1)
        handle.write('\n')
    errors = [(p, s, r) for p, sizes in result.items() for s, r in sizes.items() if 'error' in r]
    print('%d files, %d sizes, %d errors' % (len(files), len(SIZES), len(errors)))
    for p, s, r in errors:
        print('  %s %s: line %s: %s' % (p, s, r['line'], r['error']))


if __name__ == '__main__':
    main()
