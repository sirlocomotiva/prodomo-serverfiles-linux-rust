extends SceneTree
## Verifies all 143 compiled pure-GDScript UI layouts (`godot_client/ui/layouts/`, ADR-0011)
## at 800x600 and 1920x1080 value by value (int vs float, exact IEEE-754 float bits, strings,
## and dictionary key order) against the CPython witness `tests/golden/uiscript_windows.json`.
## Also verifies negative controls (the 3 broken original layouts are omitted), UiUtil math,
## formatting, CP1250 decoding, and localeInfo / uiScriptLocale loading.
## Run: Godot --headless --path godot_client --script res://tests/test_ui_layouts.gd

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
	_layouts()
	_util_checks()
	_percent_checks()
	_locale_checks()
	print("passed: %d" % _passes)
	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _layouts() -> void:
	var text := FileAccess.get_file_as_string(GOLDEN)
	var golden: Variant = JSON.parse_string(text)
	_check(typeof(golden) == TYPE_DICTIONARY, "golden JSON parses")
	if typeof(golden) != TYPE_DICTIONARY:
		return
	var files: Dictionary = golden["files"]
	var codepage := int(golden["codepage"])
	_check(codepage == app.GetDefaultCodePage(),
		"the golden file's code page is app.GetDefaultCodePage()")
	var locale_path := String(golden["locale_path"])
	var compared := 0
	var refused := 0
	for path: String in files:
		var vpath := path.trim_prefix("client/root/").trim_prefix("client/")
		var sizes: Dictionary = files[path]
		for size: String in sizes:
			var wh := size.split("x")
			var sw := int(wh[0])
			var sh := int(wh[1])
			var expected: Dictionary = sizes[size]
			compared += 1
			if expected.has("error"):
				refused += 1
				_check(not UILayouts.has_layout(vpath),
					"%s %s omitted from UILayouts (broken in Reference client)" % [vpath, size])
				continue
			_check(UILayouts.has_layout(vpath), "%s %s is registered in UILayouts" % [vpath, size])
			var built: Dictionary = UILayouts.build(
				vpath,
				sw,
				sh,
				chr.PLAYER_NAME_MAX_LEN,
				player.DRAGON_SOUL_EQUIPMENT_SLOT_START,
				locale_path
			)
			if built.is_empty():
				_check(false, "%s %s built empty dict" % [vpath, size])
				continue
			var mismatch := _diff(expected["window"], built, "window")
			_check(mismatch.is_empty(), "%s %s: %s" % [vpath, size, mismatch])
	print("layouts: %d evaluations compared, %d broken-in-reference refusals" % [compared, refused])
	# Controls: the comparison sees an int where a float belongs, a changed string, a reordered
	# dict and a changed float bit.
	_check(not _diff(3, 3.0, "c").is_empty(), "control: the float 3.0 is not the int 3")
	_check(not _diff({"float": "3.0", "bits": "0000000000000840"}, 3, "c").is_empty(), "control: the int 3 is not the float 3.0")
	_check(_diff({"float": "3.0", "bits": "0000000000000840"}, 3.0, "c").is_empty(), "control: the float 3.0 matches its bits")
	_check(not _diff({"float": "0.1", "bits": "9a9999999999b93f"}, 0.1 + 1e-17 * 2.0, "c").is_empty(), "control: one bit off is seen")
	_check(not _diff("ab", "aB", "c").is_empty(), "control: a changed string is seen")
	_check(not _diff({"a": 1, "b": 2}, {"b": 2, "a": 1}, "c").is_empty(), "control: a reordered dict is seen")
	_check(compared == 292, "146 files at two sizes compared (%d)" % compared)
	_check(refused == 6, "3 broken reference layouts refused at both sizes (%d)" % refused)
	_check(files.has("client/locale/common/ui/inventorywindow.py"), "the broken inventorywindow.py is in the golden file")


## "" when `actual` is the value the golden JSON encodes, else where they first differ.
func _diff(expected: Variant, actual: Variant, at: String) -> String:
	match typeof(expected):
		TYPE_DICTIONARY:
			var e: Dictionary = expected
			if e.size() == 2 and e.has("float") and e.has("bits"):
				if typeof(actual) != TYPE_FLOAT:
					return "%s: want float %s, got %s %s" % [at, e["float"], type_string(typeof(actual)), actual]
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


func _util_checks() -> void:
	_check(UiUtil.div(-7, 2) == -4 and UiUtil.div(7, -2) == -4 and UiUtil.div(7, 2) == 3, "UiUtil.div floors ints")
	_check(is_equal_approx(UiUtil.div(-7, 2.0), -3.5), "UiUtil.div float operand")
	_check(UiUtil.mod(-7, 3) == 2 and UiUtil.imod(-7, 3) == 2, "UiUtil.mod takes divisor sign")
	_check(UiUtil.decode_bytes(PackedByteArray([0xB3, 0x9A]), 1250) == "łš", "UiUtil.decode_bytes cp1250")
	_check(UiUtil.decode_bytes(PackedByteArray([0x31]), 949) == null, "UiUtil.decode_bytes refuses unsupported code page")
	_check(UiUtil.eq(1, true) and not UiUtil.eq("1", 1), "UiUtil.eq numeric/bool equality")
	_check(UiUtil.slice("abcdef", 1, -1) == "bcde" and UiUtil.slice([1, 2, 3], null, 2) == [1, 2], "UiUtil.slice")


func _percent_checks() -> void:
	_check(UiUtil.percent("%d%%", 5) == [true, "5%"], "%d%%")
	_check(UiUtil.percent("%02d:%s", [7, "x"]) == [true, "07:x"], "%02d and a tuple of arguments")
	_check(UiUtil.percent("%.1f", 2.25) == [true, "2.2"] or UiUtil.percent("%.1f", 2.25) == [true, "2.3"], "%.1f")
	_check(UiUtil.percent("%5s|%-3d|", ["ab", 4]) == [true, "   ab|4  |"], "width and left justification")
	_check(not UiUtil.percent("50% a", 1)[0], "control: '% a' is an unsupported format character")
	_check(not UiUtil.percent("%d %d", 1)[0], "control: too few arguments")
	_check(not UiUtil.percent("%d", [1, 2])[0], "control: too many arguments")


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
