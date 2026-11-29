class_name localeInfo
## Port of the parts of `client/root/localeinfo.py` that the layout files and
## `ui.PythonScriptLoader` use: the module-level statements up to the locale file's load
## (`localeinfo.py:1-290`), the locale predicates (`IsEUROPE`, `IsARABIC`, ...), the locale-file
## loader with its text functions (`SNA`, `SA`, `SAN`, `SAA`), and the money formatting of the
## branch the release takes (`NumberToMoneyString`, `localeinfo.py:1050`).
##
## Not ported yet: `LoadLocaleData`, the time and number helpers after line 290 other than the
## money ones, and the module-level tables after the locale file's load (`dictSingleWord`,
## `GUILDWAR_*_DESCLIST`, `MINIMAP_ZONE_NAME_DICT`, `JOBINFO_*`, the error dicts, ...). In the
## original a locale entry those tables name and the file lacks fails the import; here it does
## not until they are ported.
##
## The module's namespace is built at the first use, as `import localeInfo` builds it, and
## `localeInfo.getattr("NAME")` reads it, as Python's `getattr(localeInfo, "NAME")` would.
## `app` and `constInfo` are reached through `PyModules` by name.

const _TEXT_FUNCTIONS: Array[String] = ["SA", "SNA", "SAA", "SAN"]
## The functions `getattr` hands out as attributes.
const _FUNCTIONS: Array[String] = [
	"IsYMIR", "IsJAPAN", "IsENGLISH", "IsHONGKONG", "IsTAIWAN", "IsNEWCIBN", "IsCIBN10",
	"IsEUROPE", "IsCANADA", "IsBRAZIL", "IsVIETNAM", "IsSINGAPORE", "IsARABIC", "IsWE_KOREA",
	"IsCHEONMA", "SNA", "SA", "SAN", "SAA", "LoadLocaleFile", "NumberToMoneyString",
	"MoneyFormat", "NumberToString2", "NumberToString", "NumberToSecondaryCoinString",
]
## The branch of `localeinfo.py:730-1077` whose functions are ported.
const _EUROPE_BRANCH := "EUROPE"

# localeinfo.py:26, :35, :239, :244 hold Korean text, which the checked-in file already
# carries as U+FFFD replacement characters encoded in UTF-8 (EF BF BD), not as its original
# code page 949 bytes. The bytes are kept as the file has them and decoded like every literal.
const _GUILD_MARK_NOT_ENOUGH_LEVEL_BYTES: PackedByteArray = [
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xE5, 0xB7, 0xB9, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0x20, 0x33, 0xEF, 0xBF, 0xBD, 0xCC, 0xBB, 0xEF, 0xBF, 0xBD, 0x20, 0xEF, 0xBF, 0xBD, 0xEF,
	0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0x20, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xD5, 0xB4, 0xCF, 0xB4, 0xEF, 0xBF,
	0xBD, 0x2E,
]
const _VIRTUAL_KEY_SYMBOLS_BR_BYTES: PackedByteArray = [
	0x21, 0x40, 0x23, 0x24, 0x25, 0x5E, 0x26, 0x2A, 0x28, 0x29, 0x5F, 0x2B, 0x7C, 0x7B, 0x7D,
	0x3A, 0x22, 0x3C, 0x3E, 0x3F, 0x7E, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
]
const _APP_TITLE_NEWCIBN_BYTES: PackedByteArray = [
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0xEF, 0xBF, 0xBD, 0x32,
]
const _APP_TITLE_TAIWAN_BYTES: PackedByteArray = [
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0x49, 0x49, 0x49, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
]

## The module's globals.
static var _module: Dictionary = {}
static var _imported := false
static var _import_error := ""
static var _branch := ""


## `getattr(localeInfo, name)`: `[true, value]` or `[false, message]`.
static func getattr(name: String) -> Array:
	if not _import():
		return [false, "import localeInfo failed: %s" % _import_error]
	if _module.has(name):
		return [true, _module[name]]
	if name in _FUNCTIONS:
		if name.begins_with("Number") or name == "MoneyFormat":
			if _branch != _EUROPE_BRANCH:
				return [false, "localeInfo.%s of the %s branch is not ported" % [name, _branch]]
		return [true, Callable(localeInfo, name)]
	return [false, "'module' object has no attribute '%s'" % name]


## The value of `localeInfo.<name>`, or `null` (with an error pushed) when it has none.
static func Get(name: String) -> Variant:
	var found := getattr(name)
	if not found[0]:
		push_error(found[1])
		return null
	return found[1]


## Forgets the module, as a fresh process would; the next use imports it again.
static func reload() -> void:
	_module = {}
	_imported = false
	_import_error = ""
	_branch = ""


# localeinfo.py:1-290, the module-level statements up to the locale file's load.
static func _import() -> bool:
	if _imported:
		return _import_error.is_empty()
	_imported = true
	var m := _module
	var codepage: Variant = _app_call("GetDefaultCodePage")
	var locale_name: Variant = _app_call("GetLocaleName")
	var locale_path: Variant = _app_call("GetLocalePath")
	var service: Variant = _app_call("GetLocaleServiceName")
	if not _import_error.is_empty():
		return false

	m["MAP_TRENT02"] = "MAP_TRENT02"
	m["MAP_WL"] = "MAP_WL"
	m["MAP_NUSLUCK"] = "MAP_NUSLUCK"
	m["MAP_TREE2"] = "MAP_TREE2"

	m["BLEND_POTION_NO_TIME"] = "BLEND_POTION_NO_TIME"
	m["BLEND_POTION_NO_INFO"] = "BLEND_POTION_NO_INFO"

	m["APP_TITLE"] = "prodomo.to"

	m["GUILD_HEADQUARTER"] = "Main Building"
	m["GUILD_FACILITY"] = "Facility"
	m["GUILD_OBJECT"] = "Object"
	m["GUILD_MEMBER_COUNT_INFINITY"] = "INFINIty"

	m["LOGIN_FAILURE_WEB_BLOCK"] = "BLOCK_LOGIN(WEB)"
	m["LOGIN_FAILURE_BLOCK_LOGIN"] = "BLOCK_LOGIN"
	m["CHANNEL_NOTIFY_FULL"] = "CHANNEL_NOTIFY_FULL"

	m["GUILD_BUILDING_LIST_TXT"] = "locale/GuildBuildingList/%s.txt" % locale_name

	m["GUILD_MARK_MIN_LEVEL"] = "3"
	m["GUILD_MARK_NOT_ENOUGH_LEVEL"] = _text(_GUILD_MARK_NOT_ENOUGH_LEVEL_BYTES, codepage)

	m["ERROR_MARK_UPLOAD_NEED_RECONNECT"] = "UploadMark: Reconnect to game"
	m["ERROR_MARK_CHECK_NEED_RECONNECT"] = "CheckMark: Reconnect to game"

	m["VIRTUAL_KEY_ALPHABET_LOWERS"] = "[1234567890]/qwertyuiop\\=asdfghjkl;`'zxcvbnm.,"
	m["VIRTUAL_KEY_ALPHABET_UPPERS"] = "{1234567890}?QWERTYUIOP|+ASDFGHJKL:~\"ZXCVBNM<>"
	m["VIRTUAL_KEY_SYMBOLS"] = "!@#$%^&*()_+|{}:\"<>?~"
	# `"1234567890-=\[];',./`"`: `\[` is no escape, so the backslash stays.
	m["VIRTUAL_KEY_NUMBERS"] = "1234567890-=\\[];',./`"
	m["VIRTUAL_KEY_SYMBOLS_BR"] = _text(_VIRTUAL_KEY_SYMBOLS_BR_BYTES, codepage)

	m["__IS_ENGLISH"] = "ENGLISH" == service
	m["__IS_HONGKONG"] = "HONGKONG" == service
	m["__IS_NEWCIBN"] = "locale/newcibn" == locale_path
	m["__IS_EUROPE"] = "EUROPE" == service
	m["__IS_CANADA"] = "locale/ca" == locale_path
	m["__IS_BRAZIL"] = "locale/br" == locale_path
	m["__IS_SINGAPORE"] = "locale/sg" == locale_path
	m["__IS_VIETNAM"] = "locale/vn" == locale_path
	m["__IS_ARABIC"] = "locale/ae" == locale_path
	m["__IS_CIBN10"] = "locale/cibn10" == locale_path
	m["__IS_WE_KOREA"] = "locale/we_korea" == locale_path
	m["__IS_TAIWAN"] = "locale/taiwan" == locale_path
	m["__IS_JAPAN"] = "locale/japan" == locale_path
	m["LOGIN_FAILURE_WRONG_SOCIALID"] = "ASDF"
	m["LOGIN_FAILURE_SHUTDOWN_TIME"] = "ASDF"

	if m["__IS_CANADA"]:
		m["__IS_EUROPE"] = true

	# localeinfo.py:227
	m["all"] = ["locale", "error"]

	if IsEUROPE() and IsBRAZIL():
		m["FN_GM_MARK"] = "locale/common/effect/gm.mse"
		m["LOCALE_FILE_NAME"] = "locale/locale_game/%s.txt" % locale_name
		PyModules.setattr("constInfo", "IN_GAME_SHOP_ENABLE", 0)
	elif IsSINGAPORE():
		m["FN_GM_MARK"] = "locale/common/effect/gm.mse"
		m["LOCALE_FILE_NAME"] = "%s/locale_game.txt" % locale_path
		PyModules.setattr("constInfo", "IN_GAME_SHOP_ENABLE", 0)
	elif IsNEWCIBN():
		m["APP_TITLE"] = _text(_APP_TITLE_NEWCIBN_BYTES, codepage)
		m["FN_GM_MARK"] = "locale/common/effect/gm.mse"
		m["LOCALE_FILE_NAME"] = "%s/locale_game.txt" % locale_path
		PyModules.setattr("constInfo", "IN_GAME_SHOP_ENABLE", 1)
	elif IsTAIWAN():
		m["APP_TITLE"] = _text(_APP_TITLE_TAIWAN_BYTES, codepage)
		m["FN_GM_MARK"] = "locale/common/effect/gm.mse"
		m["LOCALE_FILE_NAME"] = "%s/locale_game.txt" % locale_path
		PyModules.setattr("constInfo", "IN_GAME_SHOP_ENABLE", 1)
	else:
		m["FN_GM_MARK"] = "locale/common/effect/gm.mse"
		m["LOCALE_FILE_NAME"] = "locale/locale_game/%s.txt" % locale_name

	if _app_flag("ENABLE_MULTI_LANGUAGE_SYSTEM"):
		m["lang_tab"] = ["hu", "pl", "cz", "de", "ro", "tr", "es", "en", "pt", "it"]
		m["lang_code_tab"] = {
			"pl": 1250, "en": 1250, "de": 1250, "ro": 1250, "tr": 1254, "cz": 1250, "hu": 1250,
			"es": 1250, "pt": 1250, "it": 1250, "gr": 1250, "fr": 1250,
		}
		m["lang_tooltip"] = {
			"pl": "PL", "en": "EN", "de": "DE", "ro": "RO", "tr": "TR", "cz": "CZ", "hu": "HU",
			"es": "ES", "pt": "PT", "it": "IT",
		}
		PyModules.setattr("constInfo", "IN_GAME_SHOP_ENABLE", 1)

	if not LoadLocaleFile(m["LOCALE_FILE_NAME"], m):
		_import_error = "loading %s failed" % m["LOCALE_FILE_NAME"]
		return false

	# localeinfo.py:730-1077: which branch defines NumberToMoneyString and its neighbours.
	if 949 == codepage:
		_branch = "949"
	elif 932 == codepage:
		_branch = "932"
	elif IsHONGKONG():
		_branch = "HONGKONG"
	elif IsNEWCIBN() or IsCIBN10():
		_branch = "NEWCIBN"
	elif IsEUROPE() and not IsWE_KOREA() and not IsYMIR():
		_branch = _EUROPE_BRANCH
	else:
		_branch = "none"
	return true


# localeinfo.py:56
static func IsYMIR() -> bool:
	return "locale/ymir" == _app_call("GetLocalePath")


# localeinfo.py:59
static func IsJAPAN() -> bool:
	return "locale/japan" == _app_call("GetLocalePath")


# localeinfo.py:62
static func IsENGLISH() -> bool:
	return _flag("__IS_ENGLISH")


# localeinfo.py:66
static func IsHONGKONG() -> bool:
	return _flag("__IS_HONGKONG")


# localeinfo.py:70
static func IsTAIWAN() -> bool:
	return "locale/taiwan" == _app_call("GetLocalePath")


# localeinfo.py:73
static func IsNEWCIBN() -> bool:
	return "locale/newcibn" == _app_call("GetLocalePath")


# localeinfo.py:76
static func IsCIBN10() -> bool:
	return _flag("__IS_CIBN10")


# localeinfo.py:80
static func IsEUROPE() -> bool:
	return _flag("__IS_EUROPE")


# localeinfo.py:84
static func IsCANADA() -> bool:
	return _flag("__IS_CANADA")


# localeinfo.py:88
static func IsBRAZIL() -> bool:
	return _flag("__IS_BRAZIL")


# localeinfo.py:92
static func IsVIETNAM() -> bool:
	return _flag("__IS_VIETNAM")


# localeinfo.py:96
static func IsSINGAPORE() -> bool:
	return _flag("__IS_SINGAPORE")


# localeinfo.py:100
static func IsARABIC() -> bool:
	return _flag("__IS_ARABIC")


# localeinfo.py:104
static func IsWE_KOREA() -> bool:
	return "locale/we_korea" == _app_call("GetLocalePath")


# localeinfo.py:123
static func IsCHEONMA() -> bool:
	return IsYMIR()


# localeinfo.py:130 SNA: a text function that ignores its argument.
static func SNA(text: String) -> Callable:
	return func(_x: Variant) -> Variant: return text


# localeinfo.py:135 SA: `text % x`.
static func SA(text: String) -> Callable:
	return func(x: Variant) -> Variant: return _format(text, x)


# localeinfo.py:141 SAN
static func SAN(text: String) -> Callable:
	return func(x: Variant) -> Variant: return _format(text, x)


# localeinfo.py:146 SAA
static func SAA(text: String) -> Callable:
	return func(x: Variant) -> Variant: return _format(text, x)


## `text % x`; a Python error is pushed and gives `null`.
static func _format(text: String, x: Variant) -> Variant:
	var result := py.percent(text, x)
	if not result[0]:
		push_error("localeInfo: %s in %s" % [result[1], JSON.stringify(text)])
		return null
	return result[1]


# localeinfo.py:189 LoadLocaleFile
static func LoadLocaleFile(srcFileName: String, localeDict: Dictionary) -> bool:
	var lineIndex := 1

	var lines: Variant = uiScriptLocale.readlines(srcFileName)
	if lines == null:
		# IOError: dbg.LogBox(...) and app.Abort(), then `lines` is unbound (NameError).
		_log_box("LoadLocaleError(%s)" % srcFileName)
		PyModules.call_function("app", "Abort")
		return false

	var multi_textline := _app_flag("ENABLE_MULTI_TEXTLINE")
	for line: String in lines:
		var tokens := uiScriptLocale._chop_newline(line).split("\t")
		if multi_textline:
			for k in range(1, tokens.size()):
				tokens[k] = tokens[k].replace("\\n", "\n")
		if tokens.size() == 2:
			localeDict[tokens[0]] = tokens[1]
		elif tokens.size() >= 3:
			var type := _strip(tokens[2])
			if not type.is_empty():
				if not (type in _TEXT_FUNCTIONS):
					# funcDict[type] raises KeyError; the loader logs it and re-raises.
					_log_box("%s: line(%d): %s" % [srcFileName, lineIndex, line])
					_import_error = "KeyError: '%s' at %s line %d" % [type, srcFileName, lineIndex]
					return false
				localeDict[tokens[0]] = Callable(localeInfo, type).call(tokens[1])
			else:
				localeDict[tokens[0]] = tokens[1]
		else:
			_log_box("%s: line(%d): %s" % [srcFileName, lineIndex, line])
			_import_error = "RuntimeError: Unknown TokenSize at %s line %d" % [srcFileName, lineIndex]
			return false
		lineIndex += 1
	return true


## Python 2 `str.strip()`: drops the ASCII whitespace " \t\n\r\v\f" at both ends.
static func _strip(s: String) -> String:
	var ws := " \t\n\r" + char(11) + char(12)
	var a := 0
	var b := s.length()
	while a < b and ws.contains(s[a]):
		a += 1
	while b > a and ws.contains(s[b - 1]):
		b -= 1
	return s.substr(a, b - a)


## `'.'.join([ i-3<0 and str(n)[:i] or str(n)[i-3:i] for i in range(len(str(n))%3,
## len(str(n))+1, 3) if i ])`: `str(n)` in groups of three digits joined by dots.
static func _group3(n: int) -> String:
	var s := str(n)
	var parts := PackedStringArray()
	for i in range(s.length() % 3, s.length() + 1, 3):
		if i == 0:
			continue
		parts.append(s.substr(0, i) if i - 3 < 0 else s.substr(i - 3, 3))
	return ".".join(parts)


# localeinfo.py:1050 NumberToMoneyString (the EUROPE branch)
static func NumberToMoneyString(n: int) -> String:
	if n <= 0:
		return "0 %s" % _module.get("MONETARY_UNIT0", "")
	return "%s %s" % [_group3(n), _module.get("MONETARY_UNIT0", "")]


# localeinfo.py:1057 MoneyFormat
static func MoneyFormat(n: int) -> String:
	return _group3(n)


# localeinfo.py:1061 NumberToString2
static func NumberToString2(n: int) -> String:
	return _group3(n)


# localeinfo.py:1065 NumberToString
static func NumberToString(n: int) -> String:
	if n <= 0:
		return "0"
	return _group3(n)


# localeinfo.py:1072 NumberToSecondaryCoinString
static func NumberToSecondaryCoinString(n: int) -> String:
	if n <= 0:
		return "0 %s" % _module.get("MONETARY_UNIT_JUN", "")
	return "%s %s" % [_group3(n), _module.get("MONETARY_UNIT_JUN", "")]


static func _flag(name: String) -> bool:
	_import()
	return bool(_module.get(name, false))


static func _text(raw: PackedByteArray, codepage: Variant) -> String:
	var text: Variant = PyScript.decode(raw, int(codepage))
	return text if text != null else raw.get_string_from_ascii()


static func _app_call(function: String) -> Variant:
	var result := PyModules.call_function("app", function)
	if not result[0]:
		if _import_error.is_empty():
			_import_error = "app.%s: %s" % [function, result[1]]
			push_error("localeInfo: " + _import_error)
		return null
	return result[1]


## The truth of `app.<name>`; a switch the `app` port does not have is false.
static func _app_flag(name: String) -> bool:
	var found := PyModules.getattr("app", name)
	return found[0] and PyScript.Eval.truth(found[1])


static func _log_box(message: String) -> void:
	if not PyModules.call_function("dbg", "LogBox", [message])[0]:
		push_error(message)


# --- The intro port (G3). -----------------------------------------------------------------------

# localeinfo.py:108 LoadLocaleData (SUPPORT_NEW_KOREA_SERVER). Only the else branch is ported:
# the IsYMIR() branch compares the server name with Korean text the checked-in file no longer
# has (see the note on localeinfo.py:26) and is dead in the europe Locale. `app.LoadLocaleData`
# loads the item, skill and effect tables (PythonApplication.cpp:921), the game-data port's
# work; while it is not ported the call fails where Python would raise AttributeError. Returns
# true when the original would have returned (its value is ignored, as Python ignored it), false
# with the error pushed when it would have raised.
static func LoadLocaleData() -> bool:
	if IsYMIR():
		push_error("localeInfo.LoadLocaleData: the YMIR branch is not ported")
		return false
	var result := PyModules.call_function("app", "LoadLocaleData", [_app_call("GetLocalePath")])
	if not result[0]:
		push_error("localeInfo.LoadLocaleData: app.LoadLocaleData: %s" % result[1])
		return false
	return true


# localeinfo.py:1227 SecondToDHMS, for the whole seconds its callers pass (introSelect: the play
# time in minutes times 60). Python 2's `/` and `%` on ints floor: py.div and py.mod.
static func SecondToDHMS(time: int) -> String:
	_import()
	var second := py.mod(time, 60)
	var minute := py.mod(py.div(time, 60), 60)
	var hour := py.mod(py.div(py.div(time, 60), 60), 24)
	var day := py.div(py.div(py.div(time, 60), 60), 24)

	var text := ""

	if day > 0:
		text += str(day) + str(_module.get("DAY"))
		text += " "

	if hour > 0:
		text += str(hour) + str(_module.get("HOUR"))
		text += " "

	if minute > 0:
		text += str(minute) + str(_module.get("MINUTE"))
		text += " "

	if second > 0:
		text += str(second) + str(_module.get("SECOND"))

	return text
