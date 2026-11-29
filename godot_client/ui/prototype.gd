## Port of `client/root/prototype.py` (godot_client/PORTING.md): configures global
## rendering flags, binds the mouse controller, creates the client window via `app.Create`,
## constructs `networkModule.MainStream`, enters the logo phase, and drives `app.Loop()`.
class_name prototype
extends RefCounted

## Strong references kept for the lifetime of the running application (CPythonApplication
## and CWindowManager hold WeakRefs to the mouse handler).
static var mouseController: Object = null
static var mainStream: Object = null
static var serverCommandParser: Variant = null
static var last_error: String = ""


## Fallback CMouseController (client/root/mousemodule.py) used until ui/mouseModule.gd lands.
class _FallbackMouseController:
	extends RefCounted
	var x: int = 0
	var y: int = 0
	var cursor_num: int = app.NORMAL
	var attached: bool = false
	var created: bool = false

	# mousemodule.py:130 CMouseController.Create
	func Create() -> bool:
		created = true
		app.SetCursor(app.NORMAL)
		return true

	# mousemodule.py:194 CMouseController.ChangeCursor
	func ChangeCursor(p_cursor_num: int) -> void:
		cursor_num = p_cursor_num

	# mousemodule.py:216 CMouseController.Update
	func Update(px: int, py: int) -> void:
		x = px
		y = py

	# mousemodule.py:242 CMouseController.Render
	func Render() -> void:
		pass

	# mousemodule.py:165 CMouseController.DeattachObject
	func DeattachObject() -> void:
		attached = false

	# mousemodule.py:155 CMouseController.isAttached
	func isAttached() -> bool:
		return attached


static func _ResolveMouseController() -> Object:
	if mouseModule.mouseController != null:
		return mouseModule.mouseController
	return _FallbackMouseController.new()


# prototype.py:15-52 StartApp: everything up to (but not entering) app.Loop(), so both
# Godot scenes (_process-driven) and headless tests can boot cleanly without blocking.
static func StartApp() -> Object:
	last_error = ""

	# prototype.py:15-17
	if bool(constInfo.ENABLE_PASTE_FEATURE):
		ui.EnablePaste(true)
	var def_font: Variant = localeInfo.Get("UI_DEF_FONT")
	if def_font is String and not (def_font as String).is_empty():
		app.SetDefaultFontName(def_font)

	# prototype.py:20
	musicInfo.LoadLastPlayFieldMusic()

	# prototype.py:22-24
	app.SetHairColorEnable(int(constInfo.HAIR_COLOR_ENABLE))
	app.SetArmorSpecularEnable(int(constInfo.ARMOR_SPECULAR_ENABLE))
	app.SetWeaponSpecularEnable(int(constInfo.WEAPON_SPECULAR_ENABLE))

	# prototype.py:26-28
	mouseController = _ResolveMouseController()
	app.SetMouseHandler(mouseController)
	wndMgr.SetMouseHandler(mouseController)
	serverCommandParser = load("res://ui/serverCommandParser.gd")
	wndMgr.SetScreenSize(systemSetting.GetWidth(), systemSetting.GetHeight())

	# prototype.py:30-38
	var title_val: Variant = localeInfo.Get("APP_TITLE")
	var app_title: String = String(title_val) if (title_val is String and not (title_val as String).is_empty()) else CPythonApplication.APP_TITLE
	var err := app.Create(app_title, systemSetting.GetWidth(), systemSetting.GetHeight(), 1)
	if not err.is_empty():
		last_error = err
		if err == "CREATE_DEVICE":
			dbg.LogBox("Sorry, Your system does not support 3D graphics,\r\nplease check your hardware and system configeration\r\nthen try again.")
		else:
			dbg.LogBox("Metin2.%s" % err)
		return null

	# prototype.py:40
	app.SetCamera(1500.0, 30.0, 0.0, 180.0)

	# prototype.py:45-46
	if not bool(mouseController.call("Create")):
		last_error = "CREATE_MOUSE_CONTROLLER"
		return null

	# prototype.py:48-52
	var main_stream_script := load("res://ui/networkModule/main_stream.gd") as GDScript
	mainStream = main_stream_script.new()
	mainStream.call("Create")
	mainStream.call("SetLogoPhase")
	return mainStream


# prototype.py:61 ShutdownApp: destroys the active MainStream cleanly.
static func ShutdownApp() -> void:
	if mainStream != null:
		mainStream.call("Destroy")
		mainStream = null
	mouseController = null


# prototype.py:19-62 RunApp: full Reference client entry point including coroutine app.Loop().
static func RunApp() -> void:
	var stream := StartApp()
	if stream == null:
		return
	await app.Loop()
	ShutdownApp()
