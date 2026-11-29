extends SceneTree
## Tests the port of `client/root/ui.py` (`ui/ui.gd`, `ui/ui/*.gd`), of `client/root/constinfo.py`
## (`ui/constInfo.gd`) and of the `ime`, `snd` and `dbg` module functions the `ui` port wrote.
## Run: Godot --headless --path godot_client --script res://tests/test_ui_module.gd
##
## The window part (constructing each widget, loading `uiscript/loginwindow.py` through
## `ui.ScriptWindow` and `ui.PythonScriptLoader`, and a click through CWindowManager) needs the
## `wndMgr` and `grp` modules and the engine classes behind them. While another port has not
## landed them, that part reports BLOCKED and only the compile checks run for it.
##
## The scripts are loaded at run time, not preloaded: a `--script` run compiles its own script
## before the autoloads exist, and the layout loader reads files through the VFS autoload.

var _failed := 0


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, what: String) -> void:
	if ok:
		print("ok   ", what)
	else:
		_failed += 1
		printerr("FAIL ", what)


func _run() -> void:
	_test_compiles()
	_test_py_helpers()
	_test_constinfo()
	_test_ime()
	_test_windows()
	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 else 1)


# Every class the module file names compiles; a broken source does not (control).
func _test_compiles() -> void:
	var broken := GDScript.new()
	broken.source_code = "extends RefCounted\nfunc f():\n\tvar x = \n"
	_check(broken.reload() != OK, "control: a broken script does not compile")
	var ui_script := load("res://ui/ui.gd") as GDScript
	_check(ui_script != null and ui_script.can_instantiate(), "ui.gd compiles")
	if ui_script == null:
		return
	var classes := 0
	for name: String in ui_script.get_script_constant_map():
		var value: Variant = ui_script.get_script_constant_map()[name]
		if name.begins_with("_") or not (value is GDScript):
			continue
		classes += 1
		_check((value as GDScript).can_instantiate(), "ui.%s compiles" % name)
	# ui.py defines 77 top-level classes (five of them twice; the later one is the live one).
	_check(classes == 77, "ui.gd names 77 classes (%d)" % classes)
	# The names Godot takes carry an underscore; the plain name is no constant.
	var constants := ui_script.get_script_constant_map()
	_check(constants.has("Button_") and not constants.has("Button"), "ui.Button_ stands for ui.Button")
	var ci := load("res://ui/constInfo.gd") as GDScript
	_check(ci != null and ci.can_instantiate(), "constInfo.gd compiles")


func _test_py_helpers() -> void:
	var py: Script = load("res://ui/ui/_py.gd")
	_check(py.div(-7, 2) == -4 and py.div(7, 2) == 3, "Python 2 int division floors")
	_check(is_equal_approx(py.div(7.0, 2), 3.5), "a float operand divides as floats")
	_check(py.mod(-7, 3) == 2, "Python int % takes the divisor's sign")
	_check(py.mod("%d-%s", [3, "a"]) == "3-a", "str % tuple formats")
	_check(py.slice("abcdef", 1, -1) == "bcde" and py.slice([1, 2, 3], null, 2) == [1, 2],
		"slices")


func _test_constinfo() -> void:
	var ci: Script = load("res://ui/constInfo.gd")
	_check(ci.NumberToStrRomanNumerals(1994) == "MCMXCIV", "NumberToStrRomanNumerals(1994)")
	_check(ci.NumberToStrRomanNumerals(0) == "", "NumberToStrRomanNumerals(0) is empty")
	_check(ci.IS_AUTO_POTION(72723) == 1 and ci.IS_AUTO_POTION(72730) == 1, "auto potions")
	_check(ci.IS_AUTO_POTION(72731) == 0, "control: 72731 is no auto potion")
	# constinfo.py:272: the jewel accessories map to their material first.
	_check(ci.GET_ACCESSORY_MATERIAL_VNUM(14421, item.ARMOR_WRIST) == 50634,
		"jewel bracelet material")
	# 14000 + 20 * 3 is the fourth material of the list.
	_check(ci.GET_ACCESSORY_MATERIAL_VNUM(14060, item.ARMOR_WRIST) == 50626, "bracelet material")
	_check(ci.GET_ITEM_QUESTION_DIALOG_STATUS() == 0, "module state starts as constinfo.py sets it")
	ci.SET_ITEM_QUESTION_DIALOG_STATUS(1)
	_check(ci.GET_ITEM_QUESTION_DIALOG_STATUS() == 1 and ci.isItemQuestionDialog == 1,
		"a SET_ function changes the module variable")
	ci.SET_ITEM_QUESTION_DIALOG_STATUS(0)
	_check(ci.EXTRA_UI_FEATURE == 1 and ci.AUTO_REFINE_DATA["NPC"] == [0, -1, -1, 0],
		"flag-guarded module variables are set")
	_check(ci.get_reg("ui_port_test_missing", "d") == "d", "get_reg default for a missing value")
	# Layouts and localeInfo read the module through PyModules.
	_check(PyModules.getattr("constInfo", "IN_GAME_SHOP_ENABLE") == [true, 0],
		"PyModules reads a constInfo variable")
	_check(not PyModules.getattr("constInfo", "NO_SUCH_SETTING")[0],
		"control: PyModules refuses a name constInfo lacks")
	var f: Array = PyModules.getattr("constInfo", "IS_AUTO_POTION")
	_check(f[0] and (f[1] as Callable).call(72723) == 1, "PyModules hands out a constInfo function")


func _test_ime() -> void:
	ime.SetText("")
	ime.SetMax(5)
	ime.SetUserMax(5)
	ime.SetStringMode()
	ime.PasteString("abc")
	ime.MoveHome()
	ime.PasteString("X")
	_check(ime.GetText() == "Xabc", "PasteString inserts at the cursor")
	ime.PasteString("YZ")
	_check(ime.GetText() == "Xabc", "control: a paste past the maximum is refused")
	ime.MoveEnd()
	ime.PasteBackspace()
	_check(ime.GetText() == "Xabc", "control: backspace does nothing without captured input")
	ime.EnableCaptureInput()
	ime.PasteBackspace()
	_check(ime.GetText() == "Xab", "backspace deletes before the cursor")
	ime.SetNumberMode()
	ime.WMChar(0x61)
	ime.WMChar(0x37)
	_check(ime.GetText() == "Xab7", "number mode takes digits only")
	ime.SetStringMode()
	ime.SetText("|cFFFF0000red|r")
	ime.MoveEnd()
	ime.MoveLeft()
	_check(ime.ms_curpos == 0, "MoveLeft skips a whole colour tag")
	ime.DisableCaptureInput()
	ime.SetText("")
	ime.SetMax(0)
	ime.SetUserMax(0)


func _test_windows() -> void:
	var wnd: Variant = PyModules.find("wndMgr")
	var grp_module: Variant = PyModules.find("grp")
	var blocked: PackedStringArray = []
	if wnd == null or not (wnd as Script).can_instantiate():
		blocked.append("wndMgr does not compile")
	if grp_module == null or not (grp_module as Script).can_instantiate():
		blocked.append("the grp module is not ported")
	if not blocked.is_empty():
		print("BLOCKED window tests: %s" % ", ".join(blocked))
		return
	var ui_script: Script = load("res://ui/ui.gd")
	var wm: Object = load("res://engine/eterpythonlib/c_window_manager.gd").Instance()
	wnd.SetScreenSize(800, 600)
	# CPythonApplication::Create sets the window resolution the mouse is scaled by.
	wm.SetResolution(800, 600)

	# Each widget constructs (registers a window) without a script error.
	for name: String in ["Window_", "TextLine_", "EditLine", "ImageBox", "ExpandedImageBox",
			"AniImageBox", "Button_", "RadioButton", "ToggleButton", "DragButton", "NumberLine",
			"Box", "Bar", "Line", "SlotBar", "Bar3D", "Board", "ThinBoard", "ScrollBar_",
			"SliderBar", "ScriptWindow", "TitleBar", "HorizontalBar", "ListBox", "ComboBox"]:
		var w: Variant = ui_script.get_script_constant_map()[name].new()
		_check(w.hWnd != null, "ui.%s registers a window" % name)

	# loginwindow.py through ScriptWindow and PythonScriptLoader.
	var sw: Variant = ui_script.ScriptWindow.new()
	var loader: Variant = ui_script.PythonScriptLoader.new()
	loader.LoadScriptFile(sw, "uiscript/loginwindow.py")
	_check(sw.IsChild("LoginButton") and sw.IsChild("LoginEditline") and sw.IsChild("Background"),
		"loginwindow.py names its children")
	_check(not sw.IsChild("NoSuchChild"), "control: a name the layout lacks is no child")
	_check(is_instance_of(sw.GetChild("LoginButton"), ui_script.Button_),
		"LoginButton is a ui.Button")
	_check(is_instance_of(sw.GetChild("LoginEditline"), ui_script.EditLine),
		"LoginEditline is a ui.EditLine")
	_check(is_instance_of(sw.GetChild("Background"), ui_script.ExpandedImageBox),
		"Background is a ui.ExpandedImageBox")
	_check(is_instance_of(sw.GetChild("Channel1"), ui_script.RadioButton),
		"Channel1 is a ui.RadioButton")
	_check(not is_instance_of(sw.GetChild("ExitText"), ui_script.Button_),
		"control: ExitText is no ui.Button")

	# A click through CWindowManager calls the event once; a hidden button does not.
	var clicks := [0]
	var btn: Variant = ui_script.Button_.new()
	btn.SetPosition(100, 100)
	btn.SetSize(50, 20)
	btn.SetEvent(func() -> void: clicks[0] += 1)
	btn.Show()
	wm.RunMouseMove(110, 105)
	wm.RunMouseLeftButtonDown(110, 105)
	wm.RunMouseLeftButtonUp(110, 105)
	_check(clicks[0] == 1, "a click on a shown button calls its event once (%d)" % clicks[0])
	btn.Hide()
	wm.RunMouseMove(111, 106)
	wm.RunMouseLeftButtonDown(111, 106)
	wm.RunMouseLeftButtonUp(111, 106)
	_check(clicks[0] == 1, "control: a click on a hidden button calls nothing (%d)" % clicks[0])
