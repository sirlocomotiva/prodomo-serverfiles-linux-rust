extends SceneTree
## The layout evaluator (`godot_client/ui/pyscript/`) against CPython: every original layout
## file, at 800x600 and 1920x1080, evaluated by `PyScript` and compared value by value (int and
## float told apart, strings exact, dict keys in order) with
## `godot_client/tests/golden/uiscript_windows.json`, which `godot_client/tools/eval_uiscripts.py`
## writes by running the same files with CPython. Then focused checks of the evaluator, the
## Python 2 `%` helper and `localeInfo`, each with its negative control.
## Run: Godot --headless --path godot_client --script res://tests/test_uiscript_eval.gd

const GOLDEN := "res://tests/golden/uiscript_windows.json"

var _failures := 0
var _passes := 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, label: String) -> void:
	if cond:
		_passes += 1
	else:
		_failures += 1
		printerr("  [FAIL] %s" % label)


func _run() -> void:
	_install_app()
	_layouts()
	_evaluator_checks()
	_percent_checks()
	_locale_checks()
	print("passed: %d" % _passes)
	print("RESULT: %d failed" % _failures)
	PyModules.override("app", null)
	quit(0 if _failures == 0 else 1)


## `app`'s locale functions (`LocaleService_*`, `UserInterface/Locale.cpp`) are not ported yet:
## while the `app` port lacks them, they are given the values `LocaleService_LoadConfig` reads
## from the shipped `loca.cfg` (`"%d %s"`: code page, locale name; path `locale/<name>`;
## service `EUROPE` under `LOCALE_SERVICE_EUROPE`), next to `app`'s ported constants.
func _install_app() -> void:
	if PyModules.getattr("app", "GetLocaleName")[0]:
		print("app: the ported module")
		return
	var cfg_path := ProjectSettings.globalize_path("res://assets/data/client/loca.cfg")
	var cfg := FileAccess.get_file_as_string(cfg_path).strip_edges().split(" ", false)
	_check(cfg.size() >= 2, "loca.cfg names a code page and a locale")
	var code := int(cfg[0])
	var name := cfg[1]
	var attrs := {}
	var s: Script = PyModules.find("app")
	while s != null:
		var constants := s.get_script_constant_map()
		for k: String in constants:
			if not attrs.has(k):
				attrs[k] = constants[k]
		s = s.get_base_script()
	attrs["GetLocaleName"] = func() -> String: return name
	attrs["GetLocalePath"] = func() -> String: return "locale/" + name
	attrs["GetLocaleServiceName"] = func() -> String: return "EUROPE"
	attrs["GetDefaultCodePage"] = func() -> int: return code
	PyModules.override("app", attrs)
	uiScriptLocale.reload()
	localeInfo.reload()
	print("app: constants of the port, locale functions from loca.cfg (%d %s)" % [code, name])


func _layouts() -> void:
	var text := FileAccess.get_file_as_string(GOLDEN)
	var golden: Variant = JSON.parse_string(text)
	_check(typeof(golden) == TYPE_DICTIONARY, "golden JSON parses")
	if typeof(golden) != TYPE_DICTIONARY:
		return
	var files: Dictionary = golden["files"]
	var repo := ProjectSettings.globalize_path("res://").path_join("..").simplify_path()
	var codepage := int(golden["codepage"])
	_check(codepage == int(PyModules.call_function("app", "GetDefaultCodePage")[1]),
		"the golden file's code page is app.GetDefaultCodePage()")
	var compared := 0
	var errors := 0
	for path: String in files:
		var raw := FileAccess.get_file_as_bytes(repo.path_join(path))
		_check(not raw.is_empty(), "%s is readable" % path)
		var sizes: Dictionary = files[path]
		for size: String in sizes:
			var wh := size.split("x")
			var globals := {
				"SCREEN_WIDTH": int(wh[0]),
				"SCREEN_HEIGHT": int(wh[1]),
				"PLAYER_NAME_MAX_LEN": chr.PLAYER_NAME_MAX_LEN,
				"DRAGON_SOUL_EQUIPMENT_SLOT_START": player.DRAGON_SOUL_EQUIPMENT_SLOT_START,
				"LOCALE_PATH": golden["locale_path"],
			}
			var err := PyScript.execute_bytes(raw, path, globals, codepage)
			var expected: Dictionary = sizes[size]
			compared += 1
			if expected.has("error"):
				errors += 1
				var want := "%s:%d: %s" % [path, int(expected["line"]), String(expected["error"]).get_slice(":", 0)]
				_check(err.begins_with(want), "%s %s refused as CPython refuses it: want %s, got %s" % [path, size, want, err])
				if String(expected["error"]).begins_with("SyntaxError"):
					_check(err == "%s:%d: %s" % [path, int(expected["line"]), expected["error"]],
						"%s %s: the syntax error reads as CPython's" % [path, size])
				continue
			if not err.is_empty():
				_check(false, "%s %s: %s" % [path, size, err])
				continue
			var mismatch := _diff(expected["window"], globals.get("window"), "window")
			_check(mismatch.is_empty(), "%s %s: %s" % [path, size, mismatch])
	print("layouts: %d evaluations compared, %d of them refusals" % [compared, errors])
	# Controls: the comparison sees an int where a float belongs, a changed string, a reordered
	# dict and a changed float bit.
	_check(not _diff(3, 3.0, "c").is_empty(), "control: the float 3.0 is not the int 3")
	_check(not _diff({"float": "3.0", "bits": "0000000000000840"}, 3, "c").is_empty(), "control: the int 3 is not the float 3.0")
	_check(_diff({"float": "3.0", "bits": "0000000000000840"}, 3.0, "c").is_empty(), "control: the float 3.0 matches its bits")
	_check(not _diff({"float": "0.1", "bits": "9a9999999999b93f"}, 0.1 + 1e-17 * 2.0, "c").is_empty(), "control: one bit off is seen")
	_check(not _diff("ab", "aB", "c").is_empty(), "control: a changed string is seen")
	_check(not _diff({"a": 1, "b": 2}, {"b": 2, "a": 1}, "c").is_empty(), "control: a reordered dict is seen")
	_check(compared == 292, "146 files at two sizes compared (%d)" % compared)
	_check(files.has("client/locale/common/ui/inventorywindow.py"), "the broken inventorywindow.py is in the golden file")


## "" when `actual` is the value the golden JSON encodes, else where they first differ.
func _diff(expected: Variant, actual: Variant, at: String) -> String:
	match typeof(expected):
		TYPE_DICTIONARY:
			var e: Dictionary = expected
			if e.size() == 2 and e.has("float") and e.has("bits"):
				if typeof(actual) != TYPE_FLOAT:
					return "%s: want float %s, got %s %s" % [at, e["float"], type_string(typeof(actual)), actual]
				# Compared bit for bit: Godot's decimal parsers are not correctly rounded.
				var bits := PackedByteArray()
				bits.resize(8)
				bits.encode_double(0, actual)
				if bits.hex_encode() != e["bits"]:
					return "%s: want %s (%s), got %s (%s)" % [at, e["float"], e["bits"], var_to_str(actual), bits.hex_encode()]
				return ""
			if typeof(actual) != TYPE_DICTIONARY:
				return "%s: want dict, got %s" % [at, type_string(typeof(actual))]
			var a: Dictionary = actual
			if e.keys() != a.keys():
				return "%s: keys %s != %s" % [at, e.keys(), a.keys()]
			for k: String in e:
				var d := _diff(e[k], a[k], "%s[%s]" % [at, k])
				if not d.is_empty():
					return d
			return ""
		TYPE_ARRAY:
			if typeof(actual) != TYPE_ARRAY or (actual as Array).size() != (expected as Array).size():
				return "%s: want a sequence of %d" % [at, (expected as Array).size()]
			for i in (expected as Array).size():
				var d := _diff(expected[i], actual[i], "%s[%d]" % [at, i])
				if not d.is_empty():
					return d
			return ""
		TYPE_FLOAT, TYPE_INT:
			# A bare JSON number is a Python int (floats are written {"float": repr}).
			if typeof(actual) != TYPE_INT or int(actual) != int(expected) or float(int(expected)) != float(expected):
				return "%s: want int %d, got %s %s" % [at, int(expected), type_string(typeof(actual)), actual]
			return ""
		TYPE_BOOL:
			if typeof(actual) != TYPE_BOOL or actual != expected:
				return "%s: want bool %s, got %s" % [at, expected, actual]
			return ""
		TYPE_STRING:
			if typeof(actual) != TYPE_STRING or actual != expected:
				return "%s: want %s, got %s" % [at, JSON.stringify(expected), JSON.stringify(str(actual))]
			return ""
		TYPE_NIL:
			return "" if actual == null else "%s: want None, got %s" % [at, actual]
	return "%s: unexpected golden value" % at


## A module lookup for the unit checks: `app.FLAG_ON` is 1, `app.FLAG_OFF` is 0,
## `localeInfo.TWICE(x)` doubles.
func _stub_getattr(module: String, attr: String) -> Array:
	var modules := {
		"app": {"FLAG_ON": 1, "FLAG_OFF": 0},
		"localeInfo": {"TWICE": func(x: int) -> int: return x * 2},
	}
	if not modules.has(module):
		return [false, "module '%s' is not ported" % module]
	if attr.is_empty():
		return [true, null]
	if (modules[module] as Dictionary).has(attr):
		return [true, modules[module][attr]]
	return [false, "'module' object has no attribute '%s'" % attr]


## Runs `source` as `t.py`; returns [error, globals].
func _exec(source: String) -> Array:
	var globals := {}
	var err := PyScript.execute(source, "t.py", globals, PyScript.CP_1250, _stub_getattr)
	return [err, globals]


func _value(source: String, name: String) -> Variant:
	var r := _exec(source)
	if not String(r[0]).is_empty():
		printerr("    %s" % r[0])
		return "<error>"
	return (r[1] as Dictionary).get(name, "<unbound>")


func _same(v: Variant, want: Variant) -> bool:
	return typeof(v) == typeof(want) and v == want


func _evaluator_checks() -> void:
	# Python 2 `/` floors on ints; a truncating division would give -3.
	_check(_same(_value("x = -7 / 2\n", "x"), -4), "-7 / 2 floors to -4")
	_check(not _same(_value("x = -7 / 2\n", "x"), -3), "control: -7 / 2 is not the truncated -3")
	_check(_same(_value("x = 7 / -2\n", "x"), -4), "7 / -2 floors to -4")
	_check(_same(_value("x = 7 / 2\n", "x"), 3), "7 / 2 is 3")
	_check(_same(_value("x = -7 / 2.0\n", "x"), -3.5), "-7 / 2.0 is the float -3.5")
	_check(_same(_value("x = 1 + 2.0\n", "x"), 3.0), "int + float is a float")
	_check(not _same(_value("x = 1 + 2.0\n", "x"), 3), "control: int + float is not an int")
	_check(_same(_value("x = True + 1\n", "x"), 2), "True + 1 is the int 2")
	_check(_exec("x = 1 / 0\n")[0] == "t.py:1: ZeroDivisionError: integer division or modulo by zero", "1 / 0 raises")
	# Precedence and associativity.
	_check(_same(_value("x = 1 + 2 * 3 - 4 / 2\n", "x"), 5), "* and / bind tighter than + and -")
	_check(_same(_value("x = (1 + 2) * 3\n", "x"), 9), "parentheses group")
	_check(_same(_value("x = 10 - 3 - 2\n", "x"), 5), "- is left-associative")
	_check(_same(_value("x = 100 / 10 / 5\n", "x"), 2), "/ is left-associative")
	_check(_same(_value("x = -2 * 3\n", "x"), -6), "unary minus")
	_check(_same(_value("x = - -3 + +2\n", "x"), 5), "nested unary operators")
	_check(_same(_value("x = float(3)\n", "x"), 3.0), "float(3) is 3.0")
	_check(_same(_value("x = 0.1 + 1e2 + 2.5E-1\n", "x"), 0.1 + 100.0 + 0.25), "float literals with exponents")
	_check(_same(_value("x = 0.478\n", "x"), 0.478), "a float literal is the double GDScript's own literal reads")
	_check(_exec("x = 0.47843137254901963\n")[0] == "t.py:1: unsupported float literal '0.47843137254901963' (more than 15 digits or an exponent beyond 22)",
		"control: a float literal beyond the proven range is refused")
	# Strings.
	_check(_same(_value("x = \"ab\" 'cd' + \"e\"\n", "x"), "abcde"), "adjacent literals concatenate, + joins")
	_check(_exec("x = \"a\" + 1\n")[0] == "t.py:1: TypeError: unsupported operand type(s) for +: 'str' and 'int'",
		"str + int raises TypeError")
	_check(_same(_value("x = \"\\xb3\\t\\q\"\n", "x"), "ł\t\\q"), "escapes: \\xb3 is cp1250 ł, unknown escapes keep the backslash")
	var g := {}
	var err := PyScript.execute_bytes(PackedByteArray([0x78, 0x3D, 0x22, 0xB3, 0x9A, 0x22, 0x0A]), "b.py", g, 1250, _stub_getattr)
	_check(err.is_empty() and g.get("x") == "łš", "literal bytes 0xB3 0x9A decode with cp1250")
	_check(PyScript.execute_bytes(PackedByteArray([0x78, 0x3D, 0x31]), "b.py", {}, 949).contains("unsupported code page 949"),
		"an unported code page is refused")
	# Tuples and lists, +=.
	var r := _exec("t = (1, 2)\nu = t\nt += (3,)\nl = [1]\nm = l\nl += (2,)\n")
	var tg: Dictionary = r[1]
	_check(String(r[0]).is_empty() and tg["t"] == [1, 2, 3] and tg["u"] == [1, 2],
		"tuple += builds a new tuple; the alias keeps the old one")
	_check(tg.get("m") == [1, 2], "list += extends in place; the alias sees it")
	_check(_exec("t = (1,)\nt += [2]\n")[0] == "t.py:2: TypeError: unsupported operand type(s) for +: 'tuple' and 'list'",
		"tuple += list raises TypeError")
	r = _exec("w = {'c': ({'k': 1},)}\nw['c'][0]['k'] = 5\nw['c'] += ({'k': 2},)\n")
	_check(String(r[0]).is_empty() and (r[1] as Dictionary)["w"] == {"c": [{"k": 5}, {"k": 2}]},
		"subscript targets for = and +=")
	_check(_exec("t = (1, 2)\nt[0] = 3\n")[0] == "t.py:2: TypeError: 'tuple' object does not support item assignment",
		"a tuple item cannot be assigned")
	_check(_exec("d = {'a': 1}\nx = d['b']\n")[0] == "t.py:2: KeyError: 'b'", "a missing key raises KeyError")
	_check(_same(_value("x = (1, 2, 3)[-1]\n", "x"), 3), "a negative index counts from the end")
	_check(_value("x = {'b': 1, 'a': 2, 'b': 3}\n", "x").keys() == ["b", "a"], "dict keys keep their first position")
	# if / elif / else on a module flag, and/or, comparisons.
	_check(_same(_value("import app\nif app.FLAG_ON:\n\tx = 1\nelse:\n\tx = 2\n", "x"), 1), "if on a true flag")
	_check(_same(_value("import app\nif app.FLAG_OFF:\n\tx = 1\nelse:\n\tx = 2\n", "x"), 2), "else on a false flag")
	_check(_same(_value("if 0: x = 1\nelif '': x = 2\nelif (0,): x = 3\nelse: x = 4\n", "x"), 3), "elif and truthiness")
	_check(_same(_value("x = 0 or 'x'\n", "x"), "x"), "or returns the deciding operand")
	_check(_same(_value("x = 1 and 0.0\n", "x"), 0.0), "and returns the deciding operand")
	_check(_same(_value("x = 1 < 2 < 3\n", "x"), true), "a comparison chain")
	_check(_same(_value("x = 1 < 3 < 2\n", "x"), false), "control: a chain is false when one link is")
	_check(_same(_value("W = 1036\nH = 600\nx = W >= 1036 and H >= 695\n", "x"), false), "webwindow.py's test")
	_check(_same(_value("import localeInfo\nx = localeInfo.TWICE(21)\n", "x"), 42), "a module function call")
	_check(_same(_value("\"\"\"doc\nstring\"\"\"\nx = (1 +\n  2)\ny = 3 + \\\n  4\n", "y"), 7),
		"docstring, bracket and backslash line joining")
	# Refusals name the file and the line.
	_check(_exec("x = 1\ndef f():\n\tpass\n")[0] == "t.py:2: unsupported 'def'", "def is refused at its line")
	_check(_exec("x = 1\n\nx = 2 ** 3\n")[0] == "t.py:3: unsupported '**'", "** is refused at its line")
	_check(_exec("x = [i for i in y]\n")[0] == "t.py:1: unsupported list comprehension", "a comprehension is refused")
	_check(_exec("x = 7 % 2\n")[0] == "t.py:1: unsupported '%'", "% is refused")
	_check(_exec("x = 1 if 1 else 2\n")[0] == "t.py:1: unsupported conditional expression", "a conditional expression is refused")
	_check(_exec("for i in x:\n\tpass\n")[0] == "t.py:1: unsupported 'for'", "for is refused")
	_check(_exec("x = len((1,))\n")[0] == "t.py:1: NameError: name 'len' is not defined", "a builtin outside the subset is refused")
	_check(_exec("import os\n")[0] == "t.py:1: ImportError: No module named os", "the sandbox refuses other modules")
	_check(_exec("import app\nx = app.NOPE\n")[0] == "t.py:2: AttributeError: 'module' object has no attribute 'NOPE'",
		"a missing module attribute raises AttributeError")
	_check(_exec("x = 1\ny = (\n2,\n")[0] == "t.py:2: SyntaxError: '(' was never closed", "an unclosed bracket names its line")
	_check(_exec("x = 0777\n")[0] == "t.py:1: unsupported octal integer literal '0777'", "an octal literal is refused")
	_check(_exec("x = 1\n  y = 2\n")[0] == "t.py:2: IndentationError: unexpected indent", "an unexpected indent")
	_check(String(_exec("x = 1\ny = x + 0xFFb0e0e0e\n")[0]).is_empty(), "control: a supported file runs")


func _percent_checks() -> void:
	_check(py.percent("%d%%", 5) == [true, "5%"], "%d%%")
	_check(py.percent("%02d:%s", [7, "x"]) == [true, "07:x"], "%02d and a tuple of arguments")
	_check(py.percent("%.1f", 2.25) == [true, "2.2"] or py.percent("%.1f", 2.25) == [true, "2.3"], "%.1f")
	_check(py.percent("%5s|%-3d|", ["ab", 4]) == [true, "   ab|4  |"], "width and left justification")
	_check(not py.percent("50% a", 1)[0], "control: '% a' is an unsupported format character, as in Python")
	_check(not py.percent("%d %d", 1)[0], "control: too few arguments")
	_check(not py.percent("%d", [1, 2])[0], "control: too many arguments")


func _locale_checks() -> void:
	var money: Callable = localeInfo.Get("NumberToMoneyString")
	var unit: String = localeInfo.Get("MONETARY_UNIT0")
	_check(not unit.is_empty(), "MONETARY_UNIT0 comes from locale_game")
	_check(money.call(1234567) == "1.234.567 " + unit, "NumberToMoneyString groups by three")
	_check(money.call(100) == "100 " + unit, "NumberToMoneyString of three digits")
	_check(money.call(0) == "0 " + unit and money.call(-5) == "0 " + unit, "NumberToMoneyString of 0 and below")
	_check(localeInfo.IsEUROPE() and not localeInfo.IsARABIC(), "the release locale is EUROPE, not ARABIC")
	_check(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") == "locale/common/ui/", "multi-language layout path")
	_check(uiScriptLocale.Get("CODEPAGE") == "1250", "uiScriptLocale.CODEPAGE")
	# The last line of locale_game/ro.txt has no newline: `line[:-1]` would cut its full stop.
	var last: String = localeInfo.Get("SPECIAL_TOOLTIP_SELECT_JOB_0")
	_check(last.ends_with("permanenta."), "the file's last line keeps its last character (Defect fixed)")
	var sa: Variant = null
	for line: String in uiScriptLocale.readlines("locale/locale_game/ro.txt"):
		var tokens := line.split("\t")
		if tokens.size() >= 3 and tokens[2].strip_edges() == "SA" and tokens[1].count("%d") == 1 and tokens[1].count("%") == 1:
			sa = [tokens[0], tokens[1]]
			break
	_check(sa != null, "locale_game has an SA entry with one %d")
	if sa != null:
		var f: Variant = localeInfo.Get(sa[0])
		_check(typeof(f) == TYPE_CALLABLE and (f as Callable).call(7) == String(sa[1]).replace("%d", "7"),
			"an SA entry is a text function")
	_check(not localeInfo.getattr("NO_SUCH_ENTRY")[0], "control: an absent entry is an AttributeError")
