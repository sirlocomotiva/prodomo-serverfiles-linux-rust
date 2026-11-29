class_name uiScriptLocale
## Port of `client/root/uiscriptlocale.py`, the module every layout file imports.
##
## The module's namespace is built from its module-level statements and from the locale file
## they load, so its attributes are not GDScript members: `uiScriptLocale.getattr("NAME")`
## reads one, as Python's `getattr(uiScriptLocale, "NAME")` would. The module-level statements
## run once, at the first use, as `import uiScriptLocale` runs them.
##
## `app` is read through `PyModules` by name (`app.GetLocalePath`, `app.GetLocaleServiceName`,
## `app.GetLocaleName`, `app.GetDefaultCodePage`, `app.ENABLE_MULTI_LANGUAGE_SYSTEM`,
## `app.ENABLE_FISH_EVENT`, `app.ENABLE_MULTI_TEXTLINE`), so this file compiles before the `app`
## port exists.

## The module's globals.
static var _module: Dictionary = {}
static var _imported := false
static var _import_error := ""


## `getattr(uiScriptLocale, name)`: `[true, value]` or `[false, message]`.
static func getattr(name: String) -> Array:
	if not _import():
		return [false, "import uiScriptLocale failed: %s" % _import_error]
	if _module.has(name):
		return [true, _module[name]]
	if name == "LoadLocaleFile":
		return [true, Callable(uiScriptLocale, "LoadLocaleFile")]
	return [false, "'module' object has no attribute '%s'" % name]


## The value of `uiScriptLocale.<name>`, or `null` (with an error pushed) when it has none.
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


# uiscriptlocale.py:13 LoadLocaleFile
static func LoadLocaleFile(srcFileName: String, localeDict: Dictionary) -> bool:
	localeDict["CUBE_INFO_TITLE"] = "Recipe"
	localeDict["CUBE_REQUIRE_MATERIAL"] = "Requirements"
	localeDict["CUBE_REQUIRE_MATERIAL_OR"] = "or"

	var lines: Variant = readlines(srcFileName)
	if lines == null:
		# IOError: dbg.LogBox(...) and app.Abort(), then `lines` is unbound (NameError).
		_log_box("LoadUIScriptLocaleError(%s)" % srcFileName)
		app.Abort()
		return false

	var multi_textline := _app_flag("ENABLE_MULTI_TEXTLINE")
	var index := 0
	for line: String in lines:
		var tokens := _chop_newline(line).split("\t")
		if multi_textline:
			for k in range(1, tokens.size()):
				tokens[k] = tokens[k].replace("\\n", "\n")
		if tokens.size() >= 2:
			localeDict[tokens[0]] = tokens[1]
		else:
			# `print len(tokens), lines.index(line), line`
			print("%d %d %s" % [tokens.size(), (lines as Array).find(line), line])
		index += 1
	return true


## `line[:-1]`, the original's way of dropping the newline `readlines` keeps. On a last line
## with no newline it drops the line's last character instead (Defect, fixed: only a "\n" is
## dropped).
static func _chop_newline(line: String) -> String:
	return line.substr(0, line.length() - 1) if line.ends_with("\n") else line


## `open(fileName, "r").readlines()` through the client's pack files (`client/root/system.py`
## `pack_file`, mode 'r': "\r\n" becomes "\n"; `readline` returns up to and with the next
## "\n", or the rest). `null` when the pack has no such file (`IOError`). The converted assets
## hold each text already decoded with code page 1250, as UTF-8
## (`godot_client/native/tools/metin2_convert_all.cpp`).
static func readlines(fileName: String) -> Variant:
	# The VFS autoload by node: a `--script` run compiles its scripts before autoload names exist.
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	var vfs: Node = tree.root.get_node_or_null("VFS")
	if vfs == null or not vfs.file_exists(fileName):
		return null
	var data: String = vfs.read_bytes(fileName).get_string_from_utf8().replace("\r\n", "\n")
	var lines: Array[String] = []
	var pos := 0
	while pos < data.length():
		var end := data.find("\n", pos)
		var stop := data.length() if end < 0 else end + 1
		lines.append(data.substr(pos, stop - pos))
		pos = stop
	return lines


# uiscriptlocale.py:1-108, the module-level statements.
static func _import() -> bool:
	if _imported:
		return _import_error.is_empty()
	var _tree := Engine.get_main_loop() as SceneTree
	var _vfs: Node = _tree.root.get_node_or_null("VFS") if (_tree != null and _tree.root != null) else null
	if _vfs == null or not bool(_vfs.get("is_ready")):
		return false
	_imported = true
	var m := _module
	m["AUTOBAN_QUIZ_ANSWER"] = "ANSWER"
	m["AUTOBAN_QUIZ_REFRESH"] = "REFRESH"
	m["AUTOBAN_QUIZ_REST_TIME"] = "REST_TIME"

	m["OPTION_SHADOW"] = "SHADOW"

	var codepage: Variant = _app_call("GetDefaultCodePage")
	var locale_path: Variant = _app_call("GetLocalePath")
	if not _import_error.is_empty():
		return false
	m["CODEPAGE"] = str(codepage)

	if "locale/ymir" == locale_path:
		m["LOCALE_UISCRIPT_PATH"] = "locale/ymir_ui/"

		m["WINDOWS_PATH"] = "d:/ymir work/ui/game/949_windows/"
		m["SELECT_PATH"] = "d:/ymir work/ui/intro/949_select/"
		m["GUILD_PATH"] = "d:/ymir work/ui/game/949_guild/"
		m["EMPIRE_PATH"] = "d:/ymir work/ui/intro/949_empire/"
		m["MAPNAME_PATH"] = "locale/ymir_ui/mapname/"
		m["LOGIN_PATH"] = "d:/ymir work/ui/intro/949_login/"

		m["JOBDESC_WARRIOR_PATH"] = "locale/ymir/desc_warrior.txt"
		m["JOBDESC_ASSASSIN_PATH"] = "locale/ymir/desc_assassin.txt"
		m["JOBDESC_SURA_PATH"] = "locale/ymir/desc_sura.txt"
		m["JOBDESC_SHAMAN_PATH"] = "locale/ymir/desc_shaman.txt"

		m["EMPIREDESC_A"] = "locale/ymir/desc_empire_a.txt"
		m["EMPIREDESC_B"] = "locale/ymir/desc_empire_b.txt"
		m["EMPIREDESC_C"] = "locale/ymir/desc_empire_c.txt"

		m["LOCALE_INTERFACE_FILE_NAME"] = "locale/ymir/locale_interface.txt"
	else:
		var service: Variant = _app_call("GetLocaleServiceName")
		var locale_name: Variant = _app_call("GetLocaleName")
		if not _import_error.is_empty():
			return false
		var name: String
		if "HONGKONG" == service:
			name = "locale/hongkong"
		elif "JAPAN" == service:
			name = "locale/japan"
		elif "TAIWAN" == service:
			name = "locale/taiwan"
		elif "NEWCIBN" == service:
			name = "locale/newcibn"
		elif "EUROPE" == service:
			name = locale_path
		else:
			name = "locale/ymir"
		m["name"] = name

		var multi_language := _app_flag("ENABLE_MULTI_LANGUAGE_SYSTEM")
		if multi_language:
			m["LOCALE_UISCRIPT_PATH"] = "locale/common/ui/"
		else:
			m["LOCALE_UISCRIPT_PATH"] = "%s/ui/" % name
		if multi_language:
			m["LOGIN_PATH"] = "locale/common/ui/login/"
		else:
			m["LOGIN_PATH"] = "%s/ui/login/" % name
		m["EMPIRE_PATH"] = "%s/ui/empire/" % name
		if multi_language:
			m["GUILD_PATH"] = "locale/common/ui/guild/"
		else:
			m["GUILD_PATH"] = "%s/ui/guild/" % name
		m["SELECT_PATH"] = "locale/common/ui/select/"
		m["WINDOWS_PATH"] = "locale/common/ui/windows/"
		m["MAPNAME_PATH"] = "locale/common/ui/mapname/"

		m["JOBDESC_WARRIOR_PATH"] = "locale/jobdesc_warrior/%s.txt" % locale_name
		m["JOBDESC_ASSASSIN_PATH"] = "locale/jobdesc_assassin/%s.txt" % locale_name
		m["JOBDESC_SURA_PATH"] = "locale/jobdesc_sura/%s.txt" % locale_name
		m["JOBDESC_SHAMAN_PATH"] = "locale/jobdesc_shaman/%s.txt" % locale_name

		m["EMPIREDESC_A"] = "locale/empiredesc_a/%s.txt" % locale_name
		m["EMPIREDESC_B"] = "locale/empiredesc_b/%s.txt" % locale_name
		m["EMPIREDESC_C"] = "locale/empiredesc_c/%s.txt" % locale_name

		m["CARDS_DESC"] = "locale/minigame_okeycard/%s.txt" % locale_name

		m["WORLD_BOSS_DESC_FILE"] = "locale/world_boss/%s.txt" % locale_name

	if _app_flag("ENABLE_FISH_EVENT"):
		var locale_name: Variant = _app_call("GetLocaleName")
		if not _import_error.is_empty():
			return false
		m["FISH_EVENT_DESC_FILE_NAME"] = "locale/fish_event/%s.txt" % locale_name

		# Indented under ENABLE_FISH_EVENT in the original: without that switch the non-ymir
		# branch never binds the name and the module's last line raises NameError. The release
		# defines the switch (Locale_inc.h:31), so the statement stays where the original has it.
		m["LOCALE_INTERFACE_FILE_NAME"] = "locale/locale_interface/%s.txt" % locale_name

	# `tipList = "%s/loading_tips.txt" % (name)`: the ymir branch binds no `name` (NameError).
	if not m.has("name"):
		_import_error = "NameError: name 'name' is not defined"
		push_error("uiScriptLocale: " + _import_error)
		return false
	m["tipList"] = "%s/loading_tips.txt" % m["name"]

	if not m.has("LOCALE_INTERFACE_FILE_NAME"):
		_import_error = "NameError: name 'LOCALE_INTERFACE_FILE_NAME' is not defined"
		push_error("uiScriptLocale: " + _import_error)
		return false
	if not LoadLocaleFile(m["LOCALE_INTERFACE_FILE_NAME"], m):
		_import_error = "NameError: name 'lines' is not defined (%s could not be read)" % m["LOCALE_INTERFACE_FILE_NAME"]
		return false
	return true


static func _app_call(function: String) -> Variant:
	match function:
		"GetDefaultCodePage":
			return app.GetDefaultCodePage()
		"GetLocaleName":
			return app.GetLocaleName()
		"GetLocalePath":
			return app.GetLocalePath()
		"GetLocaleServiceName":
			return app.GetLocaleServiceName()
		_:
			if _import_error.is_empty():
				_import_error = "app.%s: unknown function" % function
				push_error("uiScriptLocale: " + _import_error)
			return null


## The truth of `app.<name>`; a switch the `app` port does not have is false.
static func _app_flag(name: String) -> bool:
	match name:
		"ENABLE_MULTI_LANGUAGE_SYSTEM":
			return bool(app.ENABLE_MULTI_LANGUAGE_SYSTEM)
		"ENABLE_MULTI_TEXTLINE":
			return bool(app.ENABLE_MULTI_TEXTLINE)
		"ENABLE_FISH_EVENT":
			return bool(app.ENABLE_FISH_EVENT)
		_:
			return false


static func _log_box(message: String) -> void:
	dbg.LogBox(message)
