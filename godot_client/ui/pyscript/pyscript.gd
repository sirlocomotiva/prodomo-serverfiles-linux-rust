class_name PyScript
## Runs an original layout file (`client/root/uiscript/*.py`, `client/locale/common/ui/*.py`)
## unchanged, as `ui.PythonScriptLoader.LoadScriptFile` (`client/root/ui.py:8406`) does through
## `utils.Sandbox.execfile` (`client/root/utils.py`): `compile(data, filename, 'exec')` and
## `exec code in dic`, where `dic` is the loader's `ScriptDictionary`. The result is in
## `globals["window"]`.
##
## The subset is what the 146 original layouts use, measured with Python's `ast` over every
## file: int, float and string constants (adjacent strings concatenated), names, `+ - * /`
## (`/` on two ints floors, Python 2), unary `- +`, dict, tuple and list displays, subscripts,
## attributes of an imported module, calls (`float(x)`, a module function such as
## `localeInfo.NumberToMoneyString`), `import X`, `=` and `+=` to a name or a subscript,
## `if`/`elif`/`else`, `and`/`or`/`not`, comparison chains, expression statements (a
## docstring), comments, and line joining inside brackets or by a backslash. Anything else is
## refused with `file:line: unsupported <construct>`; a Python error reads
## `file:line: <Exception>: <message>`, and a file that does not parse
## `file:line: SyntaxError: ...` at the line CPython names.
##
## Text: the original keeps every string literal as the file's bytes and its engine draws them
## with the locale's code page (`app.GetDefaultCodePage()`, `LocaleService_GetCodePage`,
## `UserInterface/Locale.cpp`: the `loca.cfg` code, 1250 in the shipped client). The port
## decodes the file once with that code page, byte for byte, and a byte an escape writes is
## decoded the same way, so each literal becomes the text the original would draw.

const Tokenizer = preload("res://ui/pyscript/py_tokenizer.gd")
const Parser = preload("res://ui/pyscript/py_parser.gd")
const Eval = preload("res://ui/pyscript/py_eval.gd")
## `autoload/vfs.gd` holds the code page 1250 table (`CP1250_HIGH`). It is loaded when first
## needed, not preloaded: a `--script` run compiles its script before the autoloads exist, and
## `vfs.gd` names one of them.
static var _cp1250_high: PackedInt32Array = []

## Windows code page 1250 (`CP_LATIN2` in the original's locale table). A byte the code page
## leaves undefined decodes to the code point of the same number, as `MultiByteToWideChar` does.
const CP_1250 := 1250


## Executes `raw`, a layout file's bytes, into `globals`; returns "" or the error.
static func execute_bytes(raw: PackedByteArray, filename: String, globals: Dictionary,
		codepage: int, module_getattr: Callable = Callable()) -> String:
	var text: Variant = decode(raw, codepage)
	if text == null:
		return "%s:0: unsupported code page %d" % [filename, codepage]
	return execute(text, filename, globals, codepage, module_getattr)


## Executes `source`, a layout file already decoded with `codepage` byte for byte (the
## converted assets under `godot_client/assets/data/` are that text as UTF-8), into `globals`;
## returns "" or the error. `module_getattr` defaults to `PyModules.getattr`.
static func execute(source: String, filename: String, globals: Dictionary, codepage: int,
		module_getattr: Callable = Callable()) -> String:
	if decode_byte(0x80, codepage).is_empty():
		return "%s:0: unsupported code page %d" % [filename, codepage]
	var tokenizer := Tokenizer.new(source, filename, decode_byte.bind(codepage))
	if not tokenizer.run():
		return tokenizer.error
	var parser := Parser.new(tokenizer.tokens, filename)
	var body: Variant = parser.parse_file()
	if body == null:
		return parser.error
	var lookup := module_getattr if module_getattr.is_valid() else PyModules.getattr
	var evaluator := Eval.new(filename, globals, lookup)
	if not evaluator.run(body):
		return evaluator.error
	return ""


## Decodes bytes with a single-byte code page, one character per byte; `null` for a code page
## that is not ported.
static func decode(raw: PackedByteArray, codepage: int) -> Variant:
	if codepage != CP_1250:
		return null
	var table := _table()
	var chars := PackedStringArray()
	chars.resize(raw.size())
	for i in raw.size():
		var b := raw[i]
		chars[i] = char(b) if b < 0x80 else char(table[b - 0x80])
	return "".join(chars)


## One byte (>= 0x80) with the code page; "" for a code page that is not ported.
static func decode_byte(b: int, codepage: int) -> String:
	if codepage != CP_1250:
		return ""
	return char(_table()[b - 0x80]) if b >= 0x80 else char(b)


static func _table() -> PackedInt32Array:
	if _cp1250_high.is_empty():
		_cp1250_high = load("res://autoload/vfs.gd").CP1250_HIGH
	return _cp1250_high
