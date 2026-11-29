extends RefCounted
## The body of tests/test_intro.gd, loaded at run time: a `--script` run compiles its own script
## before the autoloads exist, and the intro modules read the locale through the VFS autoload
## when they load.

const SCREEN_W := 1024
const SCREEN_H := 768


# --- doubles ------------------------------------------------------------------------------------


## The engine-port functions of "app" the intro calls, and Abort/Exit, which would quit the run.
class AppDouble extends "res://modules/app.gd":
	static var calls: Array = []

	static func SetCamera(fDistance: float, fPitch: float, fRotation: float, fUpDistance: float) -> void:
		calls.append(["SetCamera", fDistance, fPitch, fRotation, fUpDistance])

	static func SetGlobalCenterPosition(x: int, y: int) -> void:
		calls.append(["SetGlobalCenterPosition", x, y])

	static func Abort() -> void:
		calls.append(["Abort"])

	static func Exit() -> void:
		calls.append(["Exit"])


## chr's 3D functions (the engine port's).
class ChrDouble extends "res://modules/chr.gd":
	static var calls: Dictionary = {}

	static func _count(name: String) -> void:
		calls[name] = int(calls.get(name, 0)) + 1

	static func Refresh() -> void:
		_count("Refresh")

	static func Update() -> void:
		_count("Update")

	static func Deform() -> void:
		_count("Deform")

	static func Render() -> void:
		_count("Render")


## localeInfo for MainStream: LoadLocaleData reads app.LoadLocaleData, the game-data port's.
class LocaleDouble:
	static var loads := 0

	static func LoadLocaleData() -> bool:
		loads += 1
		return true


## background (the 3D engine port's).
class BackgroundDouble:
	const DISTANCE0 = 0
	static var calls: Array = []

	static func Destroy() -> void:
		calls.append(["Destroy"])

	static func SetViewDistanceSet(eIndex: int, fFarClip: float) -> void:
		calls.append(["SetViewDistanceSet", eIndex, fFarClip])

	static func SelectViewDistanceNum(eIndex: int) -> void:
		calls.append(["SelectViewDistanceNum", eIndex])


## loading (the 3D engine port's).
class LoadingDouble:
	static var calls: Array = []

	static func RegisterSkill(race: int, group: int, empire: int) -> void:
		calls.append(["RegisterSkill", race, group, empire])


## ServerStateChecker offline: the real one would query the live server of CONNECTION_DATA.
class StateCheckerDouble extends "res://modules/ServerStateChecker.gd":
	static var calls: Array = []

	static func Create(poWnd: Variant) -> void:
		calls.append("Create")

	static func Update() -> void:
		pass

	static func Request() -> void:
		calls.append("Request")

	static func AddChannel(nServerIndex: int, szAddr: String, nPort: int) -> void:
		calls.append(["AddChannel", nServerIndex, szAddr, nPort])

	static func Initialize(_poIgnored: Variant = null) -> void:
		calls.append("Initialize")


## "net" offline: every call the intro makes to the server is recorded instead of sent; the
## character slots are the test's.
class NetDouble extends "res://modules/net.gd":
	static var calls: Array = []
	static var slots: Dictionary = {}
	static var empire := 0

	static func Count(name: String) -> int:
		var n := 0
		for c: Array in calls:
			if c[0] == name:
				n += 1
		return n

	static func Last(name: String) -> Array:
		for i in range(calls.size() - 1, -1, -1):
			if calls[i][0] == name:
				return calls[i]
		return []

	static func SetLoginInfo(szName: String, szPwd: String) -> void:
		calls.append(["SetLoginInfo", szName, szPwd])

	static func ConnectToAccountServer(addr: String, port: int, account_addr: String, account_port: int) -> void:
		calls.append(["ConnectToAccountServer", addr, port, account_addr, account_port])

	static func ConnectTCP(szAddr: String, port: int) -> void:
		calls.append(["ConnectTCP", szAddr, port])

	static func Disconnect() -> void:
		calls.append(["Disconnect"])

	static func SendSelectEmpirePacket(iEmpireIndex: int) -> void:
		calls.append(["SendSelectEmpirePacket", iEmpireIndex])
		empire = iEmpireIndex

	static func GetEmpireID() -> int:
		return empire

	static func SendCreateCharacterPacket(index: int, name: String, job: int, shape: int, stat1: int,
			stat2: int, stat3: int, stat4: int) -> Variant:
		calls.append(["SendCreateCharacterPacket", index, name, job, shape, stat1, stat2, stat3, stat4])
		return null

	static func DirectEnter(nChrSlot: int) -> void:
		calls.append(["DirectEnter", nChrSlot])

	static func SendSelectCharacterPacket(Index: int) -> void:
		calls.append(["SendSelectCharacterPacket", Index])

	static func SendDestroyCharacterPacket(index: int, szPrivateCode: String) -> Variant:
		calls.append(["SendDestroyCharacterPacket", index, szPrivateCode])
		return null

	static func GetAccountCharacterSlotDataInteger(nIndex: int, nType: int) -> int:
		return int((slots.get(nIndex, {}) as Dictionary).get(nType, 0))

	static func GetAccountCharacterSlotDataString(nIndex: int, nType: int) -> String:
		return str((slots.get(nIndex, {}) as Dictionary).get(nType, ""))

	static func GameAlreadyLoaded() -> int:
		return 0

	static func LoadFinishWarpingPlayer(iPlayerX: int, iPlayerY: int) -> void:
		calls.append(["LoadFinishWarpingPlayer", iPlayerX, iPlayerY])

	static func GetMainActorRace() -> int:
		return 1

	static func GetMainActorSkillGroup() -> int:
		return 0

	static func GetMainActorEmpire() -> int:
		return empire

	static func StartGame() -> void:
		calls.append(["StartGame"])

	static func SendEnterGamePacket() -> void:
		calls.append(["SendEnterGamePacket"])


## game.GameWindow (not ported): its Open sends the enter, as game.py:268 does.
class FakeGame extends RefCounted:
	static var net_module: Variant = null
	static var opened := 0
	var stream: Variant
	var interface: Variant = null

	func _init(stream_: Variant) -> void:
		stream = stream_

	func Open() -> void:
		opened += 1
		net_module.SendEnterGamePacket()

	func Close(_warping: Variant = false) -> void:
		pass


class ErrorLog extends Logger:
	var lines: PackedStringArray = []
	var mutex := Mutex.new()

	func _log_error(_function: String, _file: String, _line: int, code: String,
			rationale: String, _editor_notify: bool, error_type: int,
			_script_backtraces: Array[ScriptBacktrace]) -> void:
		mutex.lock()
		lines.append("%s%s %s" % ["SCRIPT " if error_type == ERROR_TYPE_SCRIPT else "", code, rationale])
		mutex.unlock()

	func _log_message(_message: String, _error: bool) -> void:
		pass

	func take() -> PackedStringArray:
		mutex.lock()
		var out := lines
		lines = []
		mutex.unlock()
		return out


var _failures := 0
var _log := ErrorLog.new()
var _canvas: UICanvas
var _chat_clears := 0
var _saved := {}
## Never printed: _check labels and failure texts leave it out.
var _secret := ""


func _check(cond: bool, label: String) -> void:
	if not _secret.is_empty():
		label = label.replace(_secret, "<password>")
	if cond:
		print("  [PASS] %s" % label)
	else:
		_failures += 1
		printerr("  [FAIL] %s" % label)


var tree: SceneTree


## Runs both parts; returns the number of failed checks.
func run(tree_: SceneTree) -> int:
	tree = tree_
	OS.add_logger(_log)
	_had_registry = FileAccess.file_exists(introLogin.REGISTRY_FILE)
	# ELTimer_GetMSec - m_dwLButtonDownTime < 300 with the time at 0: the first 300 ms of the
	# clock would turn the first click into a double click.
	while Time.get_ticks_msec() < UICanvas.c_DoubleClickTime + 100:
		await tree.create_timer(0.1).timeout
	_install_doubles()

	print("== offline: login, empire, select, create, loading, game")
	await _test_offline()
	_teardown_windows()

	print("== live run against the Rust server")
	await _test_live()
	_teardown_windows()

	_restore_doubles()
	_check(FileAccess.file_exists(introLogin.REGISTRY_FILE) == _had_registry,
		"the saved accounts were put back (user://registry.cfg as before)")
	OS.remove_logger(_log)
	return _failures


var _had_registry := false
var _stream: Variant = null


# --- setup -------------------------------------------------------------------------------------


func _install_doubles() -> void:
	_saved = {
		"win.app": ui.Window_.app, "win.chr": ui.Window_.chr,
		"ms.app": networkModule.MainStream.app, "ms.localeInfo": networkModule.MainStream.localeInfo,
		"ms.net": networkModule.MainStream.net,
		"exc.app": exception.app,
		"lw.ssc": introLogin.LoginWindow.ServerStateChecker,
		"ld.background": introLoading.LoadingWindow.background,
		"ld.loading": introLoading.LoadingWindow.loading,
	}
	ui.Window_.app = AppDouble
	ui.Window_.chr = ChrDouble
	networkModule.MainStream.app = AppDouble
	networkModule.MainStream.localeInfo = LocaleDouble
	exception.app = AppDouble
	introLoading.LoadingWindow.background = BackgroundDouble
	introLoading.LoadingWindow.loading = LoadingDouble
	networkModule.MainStream.game_window_factory = func(stream: Variant) -> Variant: return FakeGame.new(stream)
	chat._test_clear_hook = func() -> void: _chat_clears += 1
	_canvas = UICanvas.new()
	_canvas.size = Vector2(SCREEN_W, SCREEN_H)
	ime.ms_pEvent = CWindowManager.Instance()
	wndMgr.SetScreenSize(SCREEN_W, SCREEN_H)
	CWindowManager.Instance().SetResolution(SCREEN_W, SCREEN_H)


## The windows that read "net" through a variable of their own.
func _set_net(module: Variant) -> void:
	networkModule.MainStream.net = module
	introLogin.LoginWindow.net = module
	introEmpire.SelectEmpireWindow.net = module
	introSelect.SelectCharacterWindow.net = module
	introCreate.CreateCharacterWindow.net = module
	introLoading.LoadingWindow.net = module
	FakeGame.net_module = module


func _restore_doubles() -> void:
	ui.Window_.app = _saved["win.app"]
	ui.Window_.chr = _saved["win.chr"]
	networkModule.MainStream.app = _saved["ms.app"]
	networkModule.MainStream.localeInfo = _saved["ms.localeInfo"]
	_set_net(_saved["ms.net"])
	exception.app = _saved["exc.app"]
	introLogin.LoginWindow.ServerStateChecker = _saved["lw.ssc"]
	introLoading.LoadingWindow.background = _saved["ld.background"]
	introLoading.LoadingWindow.loading = _saved["ld.loading"]
	networkModule.MainStream.game_window_factory = Callable()
	chat._test_clear_hook = Callable()
	_canvas.free()


func _teardown_windows() -> void:
	if _stream != null:
		_stream.Destroy()
		_stream = null
	for w in [CPythonNetworkStream.PHASE_WINDOW_LOGIN, CPythonNetworkStream.PHASE_WINDOW_SELECT,
			CPythonNetworkStream.PHASE_WINDOW_CREATE, CPythonNetworkStream.PHASE_WINDOW_EMPIRE,
			CPythonNetworkStream.PHASE_WINDOW_LOAD]:
		net.SetPhaseWindow(w, 0)
	net.SetAccountConnectorHandler(0)
	if CPythonNetworkStream.ms_singleton != null:
		CPythonNetworkStream.ms_singleton.Disconnect()
		CPythonNetworkStream.ms_singleton.SetLoadingState(false)
	if CAccountConnector.ms_singleton != null:
		CAccountConnector.ms_singleton.Disconnect()
	net.SetHandler(0)
	_canvas.m_abPressed.clear()


# --- input -------------------------------------------------------------------------------------


## One application frame: the timer, DirectInput keys, the UI update, then the network.
func _frame() -> void:
	CTimer.Instance().Advance()
	CWindow.ms_dwTimerElapsedMilliecond = CTimer.Instance().GetElapsedMilliecond()
	_canvas.UpdateKeyboard()
	_canvas.OnUIUpdate()
	CAccountConnector.Instance().Process()
	CPythonNetworkStream.Instance().Process()
	await tree.process_frame


func _pump(msec: int) -> void:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < msec:
		await _frame()


func _pump_until(cond: Callable, msec: int) -> bool:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < msec:
		await _frame()
		if cond.call():
			return true
	return false


## The phase window is `script` and the curtain has faded in, so clicks reach it.
func _wait_phase(script: Script, msec: int = 5000) -> bool:
	return await _pump_until(func() -> bool:
		var w: Variant = _stream.curPhaseWindow
		return w is Object and (w as Object).get_script() == script and not _stream.curtain.IsShow(), msec)


func _mb(pressed: bool, x: int, y: int) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.position = Vector2(x, y)
	return e


## A left click inside `w`, then enough time that the next click is not a double one. Not the
## exact middle: a button's text line sits there with a size of 0, and CWindow::IsIn counts its
## edges in (PythonWindow.cpp), so that one pixel picks the text line, in the original as here.
func _click(w: Variant) -> void:
	var p: Array = w.GetGlobalPosition()
	var x: int = int(p[0]) + maxi(1, int(w.GetWidth()) / 3)
	var y: int = int(p[1]) + maxi(1, int(w.GetHeight()) / 3)
	_canvas.OnMouseMove(x, y)
	_canvas._MouseButton(_mb(true, x, y))
	await _frame()
	_canvas._MouseButton(_mb(false, x, y))
	await _pump(UICanvas.c_DoubleClickTime + 50)


func _press(keycode: Key, unicode: int = 0, shift: bool = false) -> void:
	var e := InputEventKey.new()
	e.keycode = keycode
	e.physical_keycode = keycode
	e.unicode = unicode
	e.shift_pressed = shift
	e.pressed = true
	_canvas._Key(e)
	await _frame()
	var up := e.duplicate() as InputEventKey
	up.pressed = false
	up.unicode = 0
	_canvas._Key(up)
	await _frame()


## Types ASCII letters and digits into the focused window.
func _type(text: String) -> void:
	for ch in text:
		var c := ch.unicode_at(0)
		if c >= 0x30 and c <= 0x39:
			await _press(KEY_0 + (c - 0x30) as Key, c)
		elif c >= 0x61 and c <= 0x7A:
			await _press(KEY_A + (c - 0x61) as Key, c)
		elif c >= 0x41 and c <= 0x5A:
			await _press(KEY_A + (c - 0x41) as Key, c, true)


func _popup_text() -> String:
	var popup: Variant = _stream.popupWindow
	if not popup.IsShow():
		return ""
	return str(popup.GetChild("message").GetText())


func _close_popup() -> void:
	await _click(_stream.popupWindow.GetChild("accept"))


func _no_script_errors(label: String) -> void:
	var errors := _log.take()
	var script_errors: PackedStringArray = []
	for line in errors:
		if not line.begins_with("SCRIPT "):
			continue
		script_errors.append(line)
	_check(script_errors.is_empty(), "%s: no script error %s" % [label, str(script_errors)])


## The first save button saves the typed login and never the password (the Defect
## `LoginWindow.__LoadAccount` fixes); pressed again, it fills the login, empties the password and
## puts the keys there, sending nothing. The player's own saved accounts are put back after.
func _test_saved_account(login: Variant) -> void:
	var path: String = introLogin.REGISTRY_FILE
	var saved: Variant = FileAccess.get_file_as_bytes(path) if FileAccess.file_exists(path) else null
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	var connects := NetDouble.Count("ConnectToAccountServer")

	await _click(login.GetChild("SaveButton1"))
	_check(_popup_text() == localeInfo.Get("INTRO_LOGIN_ACCOUNT_SAVED"), "the empty slot saves the account (%s)" % _popup_text())
	await _close_popup()
	var stored := FileAccess.get_file_as_string(path)
	_check(stored.contains("tester01"), "the saved account holds the login")
	_check(not stored.contains("Secret99") and not stored.contains("password"),
		"the saved account holds no password")

	await _click(login.GetChild("PasswordEditline"))
	await _type("x")
	# The click puts the caret where it lands, a third into the field, not at the end.
	var typed: String = login.GetChild("PasswordEditline").GetText()
	_check(typed.length() == 9 and typed.contains("x"), "control: the password field took the key (%s)" % typed)
	await _click(login.GetChild("SaveButton1"))
	_check(login.GetChild("LoginEditline").GetText() == "tester01", "the saved account fills the login")
	_check(login.GetChild("PasswordEditline").GetText() == "", "and empties the password")
	_check(NetDouble.Count("ConnectToAccountServer") == connects, "loading a saved account connects nothing")
	await _type("Secret99")
	_check(login.GetChild("PasswordEditline").GetText() == "Secret99", "the keys go to the password field")
	_no_script_errors("saved account")

	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	if saved != null:
		var f := FileAccess.open(path, FileAccess.WRITE)
		f.store_buffer(saved)
		f.close()


# --- part 1 ------------------------------------------------------------------------------------


func _test_offline() -> void:
	_set_net(NetDouble)
	introLogin.LoginWindow.ServerStateChecker = StateCheckerDouble
	NetDouble.calls.clear()
	NetDouble.slots.clear()
	NetDouble.empire = 0
	var ip: String = introLogin.GetIP()
	var auth: int = introLogin.GetAuthPort()
	var ch1: int = introLogin.GetPortByChannel(0)

	# prototype.py:48-52 creates the MainStream, then SetLogoPhase. The logo window's videos never
	# run (app.OnLogoUpdate is always 0), so its updates pass to the login phase.
	_stream = networkModule.MainStream.new()
	_stream.Create()
	_stream.SetLogoPhase()
	var logo: Variant = _stream.curPhaseWindow
	_check(logo is Object and (logo as Object).get_script() == introLogo.LogoWindow,
		"the logo window is the first phase window")
	var at_login := await _wait_phase(introLogin.LoginWindow)
	_check(at_login, "the login window is the phase window")
	if not at_login:
		return
	var login: Variant = _stream.curPhaseWindow
	_check(login.IsShow() and login.IsChild("LoginEditline") and login.IsChild("PasswordEditline")
		and login.IsChild("LoginButton") and login.IsChild("Channel4"), "the login window loaded uiscript/LoginWindow.py")
	_check(StateCheckerDouble.calls.has(["AddChannel", 1, ip, ch1]) and StateCheckerDouble.calls.has("Request"),
		"the server state checker is asked about each channel")
	_no_script_errors("login window open")

	# Negative control: no ID.
	await _click(login.GetChild("LoginButton"))
	_check(_popup_text() == localeInfo.Get("LOGIN_INPUT_ID"), "an empty ID pops LOGIN_INPUT_ID (%s)" % _popup_text())
	_check(NetDouble.Count("SetLoginInfo") == 0 and NetDouble.Count("ConnectToAccountServer") == 0,
		"an empty ID connects nothing")
	await _close_popup()
	_check(not _stream.popupWindow.IsShow(), "the popup's button closes it")

	# Negative control: an ID and no password.
	await _click(login.GetChild("LoginEditline"))
	await _type("tester01")
	_check(login.GetChild("LoginEditline").GetText() == "tester01", "keys type the ID into the ID field")
	await _click(login.GetChild("LoginButton"))
	_check(_popup_text() == localeInfo.Get("LOGIN_INPUT_PASSWORD"), "an empty password pops LOGIN_INPUT_PASSWORD")
	_check(NetDouble.Count("ConnectToAccountServer") == 0, "an empty password connects nothing")
	await _close_popup()

	# Tab moves to the password (intrologin.py:302 SetTabEvent), then the click logs in.
	await _click(login.GetChild("LoginEditline"))
	await _press(KEY_TAB)
	await _type("Secret99")
	_check(login.GetChild("PasswordEditline").GetText() == "Secret99", "Tab moves the keys to the password field")
	await _test_saved_account(login)
	await _click(login.GetChild("LoginButton"))
	_check(NetDouble.Last("SetLoginInfo") == ["SetLoginInfo", "tester01", "Secret99"],
		"the login button calls net.SetLoginInfo with the typed ID and password")
	_check(NetDouble.Last("ConnectToAccountServer") == ["ConnectToAccountServer", ip, ch1, ip, auth],
		"then net.ConnectToAccountServer with channel 1 and the auth port")
	_check(_popup_text() == localeInfo.Get("LOGIN_CONNETING"), "the connecting popup shows")
	_no_script_errors("login")

	# The server asks for an empire (CPythonNetworkStream calls the handler).
	_stream.SetSelectEmpirePhase()
	var at_empire := await _wait_phase(introEmpire.SelectEmpireWindow)
	_check(at_empire, "the empire window is the phase window")
	if not at_empire:
		return
	var empire: Variant = _stream.curPhaseWindow
	_check(empire.IsChild("SelectShinnso") and empire.IsChild("SelectJinno"), "the empire window loaded UIScript/SelectEmpireWindow.py")
	# The popup's layout is an animated board: CWindow::Hide shrinks it for 140 ms first.
	var popup_closed := await _pump_until(func() -> bool: return not _stream.popupWindow.IsShow(), 1000)
	_check(popup_closed, "closing the login window closed its popup (%s)" % _popup_text())
	await _click(empire.GetChild("SelectShinnso"))
	_check(NetDouble.Last("SendSelectEmpirePacket") == ["SendSelectEmpirePacket", net.EMPIRE_A],
		"Shinsoo sends net.SendSelectEmpirePacket(EMPIRE_A)")

	var at_select := await _wait_phase(introSelect.SelectCharacterWindow)
	_check(at_select and LocaleDouble.loads >= 1, "then the select window, after LoadLocaleData")
	if not at_select:
		return
	var select: Variant = _stream.curPhaseWindow
	_check(select.dlgBoard.IsChild("start_button") and select.dlgBoard.IsChild("CreateButton01"),
		"the select window loaded its board")
	_no_script_errors("empire and select")

	# Every slot empty: the create button goes through the empire choice again (EMPIRE_MODE).
	await _click(select.btnCreates[0])
	var at_reselect := await _wait_phase(introEmpire.ReselectEmpireWindow)
	_check(at_reselect, "with every slot empty, create opens the empire choice again")
	if not at_reselect:
		return
	await _click(_stream.curPhaseWindow.GetChild("SelectJinno"))
	_check(NetDouble.Last("SendSelectEmpirePacket") == ["SendSelectEmpirePacket", net.EMPIRE_C],
		"Jinno sends net.SendSelectEmpirePacket(EMPIRE_C)")
	var at_create := await _wait_phase(introCreate.CreateCharacterWindow)
	_check(at_create, "then the create window")
	if not at_create:
		return
	var create: Variant = _stream.curPhaseWindow
	_check(create.dlgBoard.IsChild("create_button") and create.dlgBoard.IsChild("character_name_value"),
		"the create window loaded UIScript/createcharacterwindow.py")
	_check(_stream.GetCharacterSlot() == 0, "the first empty slot is the one created")

	# Negative control: no name.
	await _click(create.btnCreate)
	_check(_popup_text() == localeInfo.Get("CREATE_INPUT_NAME"), "an empty name pops CREATE_INPUT_NAME")
	await _pump(1700)
	_check(NetDouble.Count("SendCreateCharacterPacket") == 0, "an empty name sends no create")
	await _close_popup()

	await _click(create.editCharacterName)
	await _type("Godotwar")
	await _click(create.dlgBoard.GetChild("gender_button_01"))
	await _click(create.dlgBoard.GetChild("NinjaButton"))
	await _click(create.dlgBoard.GetChild("shape_button_02"))
	await _click(create.btnCreate)
	_check(NetDouble.Count("SendCreateCharacterPacket") == 0, "the create waits for the motion (introcreate.py:322)")
	var sent := await _pump_until(func() -> bool: return NetDouble.Count("SendCreateCharacterPacket") == 1, 3000)
	_check(sent and NetDouble.Last("SendCreateCharacterPacket") == ["SendCreateCharacterPacket", 0, "Godotwar",
		playerSettingModule.RACE_ASSASSIN_M, 1, 0, 0, 0, 0],
		"net.SendCreateCharacterPacket(0, typed name, assassin man, shape 1) %s" % str(NetDouble.Last("SendCreateCharacterPacket")))
	_no_script_errors("create")

	# The server answers the create (PythonNetworkStreamPhaseSelect.cpp: OnCreateSuccess).
	NetDouble.slots[0] = {
		net.ACCOUNT_CHARACTER_SLOT_ID: 1001, net.ACCOUNT_CHARACTER_SLOT_NAME: "Godotwar",
		net.ACCOUNT_CHARACTER_SLOT_RACE: playerSettingModule.RACE_ASSASSIN_M,
		net.ACCOUNT_CHARACTER_SLOT_LEVEL: 1, net.ACCOUNT_CHARACTER_SLOT_FORM: 0,
	}
	create.OnCreateSuccess()
	at_select = await _wait_phase(introSelect.SelectCharacterWindow)
	_check(at_select, "a created character goes back to the select window")
	if not at_select:
		return
	select = _stream.curPhaseWindow
	await _click(select.CharacterSlots[0])
	_check(str(select.NameText.GetText()) == "Godotwar", "the slot shows the created character's name")
	await _click(select.btnStart)
	_check(NetDouble.Count("DirectEnter") == 0, "the start waits for the motion (introselect.py:603)")
	var entered := await _pump_until(func() -> bool: return NetDouble.Count("DirectEnter") == 1, 4500)
	_check(entered and NetDouble.Last("DirectEnter") == ["DirectEnter", 0] and _chat_clears == 1,
		"start calls net.DirectEnter(slot) and chat.Clear")
	_no_script_errors("select")

	# The game server enters the loading phase.
	_stream.HandleLoadingPhase()
	var at_loading := await _wait_phase(introLoading.LoadingWindow)
	_check(at_loading and NetDouble.Last("SendSelectCharacterPacket") == ["SendSelectCharacterPacket", 0],
		"the loading window sends net.SendSelectCharacterPacket(slot)")
	if not at_loading:
		return
	_check(_stream.curPhaseWindow.IsChild("BackGround"), "the loading window loaded scripts/prodomo_loading/prodomo_loading_ui.py")
	_stream.HandleLoadingData(12800, 25600)
	_check(AppDouble.calls.has(["SetGlobalCenterPosition", 12800, 25600])
		and BackgroundDouble.calls.has(["SelectViewDistanceNum", 0])
		and NetDouble.Last("LoadFinishWarpingPlayer") == ["LoadFinishWarpingPlayer", 12800, 25600]
		and LoadingDouble.calls.has(["RegisterSkill", 1, 0, net.EMPIRE_C])
		and NetDouble.Count("StartGame") == 1, "the loading data starts the game")
	_stream.SetGamePhase()
	var in_game := await _pump_until(func() -> bool: return NetDouble.Count("SendEnterGamePacket") == 1, 3000)
	_check(in_game and FakeGame.opened == 1, "the game phase opens game.GameWindow, which sends the enter")
	_check(not AppDouble.calls.has(["Abort"]), "nothing aborted")
	_check(ChrDouble.calls.get("Refresh", 0) > 0 and ChrDouble.calls.get("Update", 0) > 0,
		"the select and create windows drive chr.Refresh and chr.Update")
	_no_script_errors("loading and game")


# --- part 2 ------------------------------------------------------------------------------------


func _test_live() -> void:
	var host := OS.get_environment("PRODOMO_INTRO_HOST")
	var auth_port := OS.get_environment("PRODOMO_INTRO_AUTH_PORT").to_int()
	var channel_port := OS.get_environment("PRODOMO_INTRO_CHANNEL_PORT").to_int()
	var login_id := OS.get_environment("PRODOMO_INTRO_LOGIN")
	var password := OS.get_environment("PRODOMO_INTRO_PASSWORD")
	if host.is_empty() or auth_port <= 0 or channel_port <= 0 or login_id.is_empty() or password.is_empty():
		print("  [NOT RUN] the live run needs PRODOMO_INTRO_HOST, _AUTH_PORT, _CHANNEL_PORT, _LOGIN and _PASSWORD")
		return
	_secret = password
	var real_net: Variant = _saved["ms.net"]
	_set_net(real_net)
	introLogin.LoginWindow.ServerStateChecker = _saved["lw.ssc"]
	var saved_data: Dictionary = introLogin.CONNECTION_DATA.duplicate(true)
	introLogin.CONNECTION_DATA["ip"] = host
	introLogin.CONNECTION_DATA["auth"] = auth_port
	introLogin.CONNECTION_DATA["guildmark"] = channel_port
	introLogin.CONNECTION_DATA["channels"] = [channel_port, channel_port, channel_port, channel_port]
	FakeGame.opened = 0
	var s := CPythonNetworkStream.Instance()

	_stream = networkModule.MainStream.new()
	_stream.Create()
	_stream.SetLoginPhase()
	if not await _wait_phase(introLogin.LoginWindow):
		_check(false, "live: the login window opens")
		introLogin.CONNECTION_DATA = saved_data
		return

	# A relogin answers ALREADY until the last session's save lands; the popup's button and a
	# new click retry it.
	var reached := false
	for attempt in 10:
		var login: Variant = _stream.curPhaseWindow
		await _click(login.GetChild("LoginEditline"))
		login.GetChild("LoginEditline").SetText("")
		login.GetChild("PasswordEditline").SetText("")
		await _type(login_id)
		await _press(KEY_TAB)
		await _type(password)
		await _click(login.GetChild("LoginButton"))
		reached = await _pump_until(func() -> bool:
			var w: Variant = _stream.curPhaseWindow
			var past_login: bool = w is Object and (w as Object).get_script() != introLogin.LoginWindow
			return past_login or _popup_text() == localeInfo.Get("LOGIN_FAILURE_ALREAY") \
				or _popup_text() == localeInfo.Get("LOGIN_CONNECT_FAILURE") \
				or _popup_text().begins_with(str(localeInfo.Get("LOGIN_FAILURE_UNKNOWN"))), 15000)
		if reached and _popup_text() == localeInfo.Get("LOGIN_FAILURE_ALREAY"):
			await _close_popup()
			await _pump(1000)
			reached = false
			continue
		break
	var w0: Variant = _stream.curPhaseWindow
	_check(reached and w0 is Object and (w0 as Object).get_script() != introLogin.LoginWindow,
		"live: login through the window reaches the server's next phase (popup: %s)" % _popup_text())
	if not reached or (w0 as Object).get_script() == introLogin.LoginWindow:
		introLogin.CONNECTION_DATA = saved_data
		return

	if await _wait_phase(introEmpire.SelectEmpireWindow, 1500):
		await _click(_stream.curPhaseWindow.GetChild("SelectShinnso"))
		_check(real_net.GetEmpireID() == net.EMPIRE_A, "live: the empire window chose Shinsoo")
	var at_select := await _wait_phase(introSelect.SelectCharacterWindow, 10000)
	_check(at_select, "live: the select window")
	if not at_select:
		introLogin.CONNECTION_DATA = saved_data
		return
	var listed := await _pump_until(func() -> bool: return s.m_strPhase == "Select", 5000)
	_check(listed, "live: the stream is in the select phase")

	var slot := -1
	for i in 4:
		if real_net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_ID) == 0:
			slot = i
			break
	_check(slot >= 0, "live: a free slot (%d)" % slot)
	if slot < 0:
		introLogin.CONNECTION_DATA = saved_data
		return
	var chr_name := "Gdui" + str(randi() % 900000 + 100000)
	await _click(_stream.curPhaseWindow.btnCreates[slot])
	if await _wait_phase(introEmpire.ReselectEmpireWindow, 1500):
		await _click(_stream.curPhaseWindow.GetChild("SelectShinnso"))
	var at_create := await _wait_phase(introCreate.CreateCharacterWindow, 5000)
	_check(at_create, "live: the create window")
	if not at_create:
		introLogin.CONNECTION_DATA = saved_data
		return
	var create: Variant = _stream.curPhaseWindow
	await _click(create.editCharacterName)
	await _type(chr_name)
	await _click(create.dlgBoard.GetChild("gender_button_01"))
	await _click(create.dlgBoard.GetChild("WarriorButton"))
	await _click(create.btnCreate)
	at_select = await _wait_phase(introSelect.SelectCharacterWindow, 15000)
	_check(at_select, "live: the create succeeds and returns to the select window (popup: %s)" % _popup_text())
	if not at_select:
		introLogin.CONNECTION_DATA = saved_data
		return
	_check(real_net.GetAccountCharacterSlotDataString(slot, net.ACCOUNT_CHARACTER_SLOT_NAME) == chr_name
		and real_net.GetAccountCharacterSlotDataInteger(slot, net.ACCOUNT_CHARACTER_SLOT_RACE) == playerSettingModule.RACE_WARRIOR_M
		and real_net.GetAccountCharacterSlotDataInteger(slot, net.ACCOUNT_CHARACTER_SLOT_LEVEL) == 1,
		"live: the server lists a level 1 warrior named as typed in slot %d" % slot)

	var select: Variant = _stream.curPhaseWindow
	await _click(select.CharacterSlots[slot])
	await _click(select.btnStart)
	var loading := await _wait_phase(introLoading.LoadingWindow, 15000)
	_check(loading, "live: start enters the loading window (stream phase %s)" % s.m_strPhase)
	var in_game := await _pump_until(func() -> bool: return s.m_strPhase == "Game" and FakeGame.opened == 1, 20000)
	_check(in_game, "live: the loading ends in the game phase (stream phase %s)" % s.m_strPhase)
	_check(real_net.GetMainActorRace() == playerSettingModule.RACE_WARRIOR_M and real_net.GetMainActorVID() != 0,
		"live: the main actor is the created warrior")
	_check(not AppDouble.calls.has(["Abort"]), "live: nothing aborted")
	_no_script_errors("live")
	introLogin.CONNECTION_DATA = saved_data
