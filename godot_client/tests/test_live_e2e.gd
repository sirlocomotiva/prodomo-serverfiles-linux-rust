extends SceneTree
## Live End-to-End Integration Gate (ADR-0009, ADR-0010, ADR-0011):
## Boots the real ported res://scenes/main.tscn (World3D + CPythonApplication + MainStream),
## drives Logo -> Login -> Empire -> Create -> Select -> Loading -> real game.GameWindow
## strictly through player clicks and keystrokes (zero direct net.Send* calls) against a
## running Rust prodomo server, verifies PM2V1 transport, main character sync, live chat
## round-trip through uiChat, real I/C window toggles through GameWindow, and clean teardown.
##
## Runs live only when PRODOMO_LIVE_HOST, PRODOMO_LIVE_AUTH_PORT, PRODOMO_LIVE_CHANNEL_PORT,
## PRODOMO_LIVE_LOGIN and PRODOMO_LIVE_PASSWORD are set; otherwise skips cleanly so offline
## tools/godot_gates.sh stays deterministic and fast.
##
## Run: Godot --headless --path godot_client --script res://tests/test_live_e2e.gd

var _failures := 0
var _secret := ""
var _canvas: Control = null


func _init() -> void:
	call_deferred("_run")


func _safe(msg: String) -> String:
	return msg if _secret.is_empty() else msg.replace(_secret, "<password>")


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  [PASS] %s" % _safe(label))
	else:
		printerr("  [FAIL] %s" % _safe(label))
		_failures += 1


func _pump_until(cond: Callable, timeout_msec: int) -> bool:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < timeout_msec:
		if cond.call():
			return true
		await process_frame
	return cond.call()


func _pump(msec: int) -> void:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < msec:
		await process_frame


func _click(win: Object) -> void:
	var p: Array = win.GetGlobalPosition()
	var x: int = int(p[0]) + maxi(1, int(win.GetWidth()) / 3)
	var y: int = int(p[1]) + maxi(1, int(win.GetHeight()) / 3)
	var win_pt: Vector2 = root.get_final_transform() * Vector2(x, y)
	var mm := InputEventMouseMotion.new()
	mm.position = win_pt
	mm.global_position = win_pt
	Input.parse_input_event(mm)
	# Two frames so CPythonApplication.Process() runs OnMouseMove(m_kCursorPos) cleanly.
	await process_frame
	await process_frame
	var dn := InputEventMouseButton.new()
	dn.button_index = MOUSE_BUTTON_LEFT
	dn.position = win_pt
	dn.global_position = win_pt
	dn.pressed = true
	Input.parse_input_event(dn)
	await process_frame
	var up := InputEventMouseButton.new()
	up.button_index = MOUSE_BUTTON_LEFT
	up.position = win_pt
	up.global_position = win_pt
	up.pressed = false
	Input.parse_input_event(up)
	await _pump(UICanvas.c_DoubleClickTime + 50)


func _send_key(keycode: Key, unicode: int = 0, shift: bool = false) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.unicode = unicode
	ev.shift_pressed = shift
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	var up := InputEventKey.new()
	up.keycode = keycode
	up.physical_keycode = keycode
	up.shift_pressed = shift
	up.pressed = false
	Input.parse_input_event(up)
	await process_frame


func _type(text: String) -> void:
	const SHIFT_SYMBOLS := {
		0x21: KEY_1, 0x40: KEY_2, 0x23: KEY_3, 0x24: KEY_4, 0x25: KEY_5,
		0x5E: KEY_6, 0x26: KEY_7, 0x2A: KEY_8, 0x28: KEY_9, 0x29: KEY_0,
		0x5F: KEY_MINUS, 0x2B: KEY_EQUAL,
	}
	for ch in text:
		var c := ch.unicode_at(0)
		if c >= 0x30 and c <= 0x39:
			await _send_key((KEY_0 + (c - 0x30)) as Key, c, false)
		elif c >= 0x61 and c <= 0x7A:
			await _send_key((KEY_A + (c - 0x61)) as Key, c, false)
		elif c >= 0x41 and c <= 0x5A:
			await _send_key((KEY_A + (c - 0x41)) as Key, c, true)
		elif c == 0x20:
			await _send_key(KEY_SPACE, c, false)
		elif c == 0x2F:
			await _send_key(KEY_SLASH, c, false)
		elif c == 0x2D:
			await _send_key(KEY_MINUS, c, false)
		elif SHIFT_SYMBOLS.has(c):
			await _send_key(SHIFT_SYMBOLS[c] as Key, c, true)
		else:
			await _send_key(KEY_UNKNOWN, c, false)

func _popup_text(stream: Object) -> String:
	var pop: Variant = stream.get("popupWindow")
	if pop == null or not pop.IsShow():
		return ""
	return str(pop.GetChild("message").GetText())


func _close_popup(stream: Object) -> void:
	var pop: Variant = stream.get("popupWindow")
	if pop != null and pop.IsShow():
		await _click(pop.GetChild("accept"))

func _wait_phase(stream: Object, script_cls: Script, timeout_msec: int = 10000) -> bool:
	return await _pump_until(func() -> bool:
		var w: Variant = stream.get("curPhaseWindow")
		var curt: Variant = stream.get("curtain")
		var curtain_open: bool = curt == null or not curt.IsShow()
		return w is Object and (w as Object).get_script() == script_cls and curtain_open, timeout_msec)


func _run() -> void:
	await process_frame
	var host := OS.get_environment("PRODOMO_LIVE_HOST")
	var auth_port := OS.get_environment("PRODOMO_LIVE_AUTH_PORT").to_int()
	var channel_port := OS.get_environment("PRODOMO_LIVE_CHANNEL_PORT").to_int()
	var login_id := OS.get_environment("PRODOMO_LIVE_LOGIN")
	var password := OS.get_environment("PRODOMO_LIVE_PASSWORD")
	if host.is_empty() or auth_port <= 0 or channel_port <= 0 or login_id.is_empty() or password.is_empty():
		print("  [NOT RUN] live E2E needs PRODOMO_LIVE_HOST, _AUTH_PORT, _CHANNEL_PORT, _LOGIN and _PASSWORD")
		print("RESULT: 0 failed")
		quit(0)
		return

	_secret = password
	var saved_conn: Dictionary = introLogin.CONNECTION_DATA.duplicate(true)
	introLogin.CONNECTION_DATA["ip"] = host
	introLogin.CONNECTION_DATA["auth"] = auth_port
	introLogin.CONNECTION_DATA["guildmark"] = channel_port
	introLogin.CONNECTION_DATA["channels"] = [channel_port, channel_port, channel_port, channel_port]
	CNetworkStream.s_bPM2V1Enabled = true

	var packed: PackedScene = load("res://scenes/main.tscn")
	_check(packed != null, "live E2E: scenes/main.tscn loads as PackedScene")
	var scene_node := packed.instantiate()
	root.add_child(scene_node)
	await process_frame

	var rkApp := CPythonApplication.Instance()
	var stream: Object = prototype.mainStream
	_check(rkApp != null and rkApp.m_hWnd != null, "live E2E: main.tscn boots CPythonApplication and _MSWindow")
	_check(scene_node.get_node_or_null("World3D/MapOutdoor") != null
		and scene_node.get_node_or_null("World3D/Metin2Camera") != null
		and CPythonCharacterManager.Instance().GetSceneRoot() != null,
		"live E2E: main.tscn mounts World3D and binds CPythonCharacterManager SceneRoot")
	_canvas = rkApp.m_hWnd if rkApp != null else null

	if stream != null:
		await _drive_live_session(stream, login_id, password)

	net.Disconnect()
	root.remove_child(scene_node)
	scene_node.free()
	introLogin.CONNECTION_DATA = saved_conn
	_check(CPythonApplication.Instance() == null and prototype.mainStream == null,
		"live E2E: main.tscn teardown cleans up CPythonApplication and MainStream")

	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _drive_live_session(stream: Object, login_id: String, password: String) -> void:
	var s := CPythonNetworkStream.Instance()

	# 1. LogoWindow -> LoginWindow automatic progression
	var at_login := await _wait_phase(stream, introLogin.LoginWindow, 10000)
	_check(at_login, "live E2E: LogoWindow progresses automatically to LoginWindow")
	if not at_login:
		return

	# 2. Type login & password and click LoginButton (retrying ALREADY if needed)
	var logged_in := false
	for _attempt in 10:
		var login: Object = stream.get("curPhaseWindow")
		await _click(login.GetChild("LoginEditline"))
		login.GetChild("LoginEditline").SetText("")
		login.GetChild("PasswordEditline").SetText("")
		await _type(login_id)
		await _send_key(KEY_TAB, 0)
		await _type(password)
		await _click(login.GetChild("LoginButton"))
		logged_in = await _pump_until(func() -> bool:
			var w: Variant = stream.get("curPhaseWindow")
			var past: bool = w is Object and (w as Object).get_script() != introLogin.LoginWindow
			var pop := _popup_text(stream)
			return past or pop == str(localeInfo.Get("LOGIN_FAILURE_ALREAY")) \
				or pop == str(localeInfo.Get("LOGIN_CONNECT_FAILURE")) \
				or pop.begins_with(str(localeInfo.Get("LOGIN_FAILURE_UNKNOWN"))), 15000)
		if logged_in and _popup_text(stream) == str(localeInfo.Get("LOGIN_FAILURE_ALREAY")):
			await _close_popup(stream)
			await _pump(1000)
			logged_in = false
			continue
		break
	var w_after: Variant = stream.get("curPhaseWindow")
	_check(logged_in and w_after is Object and (w_after as Object).get_script() != introLogin.LoginWindow,
		"live E2E: login reaches server next phase (popup='%s')" % _popup_text(stream))
	if not logged_in or not (w_after is Object) or (w_after as Object).get_script() == introLogin.LoginWindow:
		return

	# 3. Select empire if prompted
	if await _wait_phase(stream, introEmpire.SelectEmpireWindow, 2000):
		await _click(stream.get("curPhaseWindow").GetChild("SelectShinnso"))
		_check(net.GetEmpireID() == net.EMPIRE_A, "live E2E: SelectEmpireWindow chose Shinsoo")

	# 4. Character select & create
	var at_select := await _wait_phase(stream, introSelect.SelectCharacterWindow, 10000)
	_check(at_select and s.m_strPhase == "Select", "live E2E: reached SelectCharacterWindow (phase=%s)" % s.m_strPhase)
	if not at_select:
		return
	_check(s.IsPM2V1(), "live E2E: active transport is PM2V1 (ADR-0010)")

	var slot := -1
	for i in 4:
		if net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_ID) == 0:
			slot = i
			break
	_check(slot >= 0, "live E2E: found free character slot %d" % slot)
	if slot < 0:
		return

	var chr_name := "Gde2e" + str(randi() % 90000 + 10000)
	await _click(stream.get("curPhaseWindow").btnCreates[slot])
	if await _wait_phase(stream, introEmpire.ReselectEmpireWindow, 1500):
		await _click(stream.get("curPhaseWindow").GetChild("SelectShinnso"))
	var at_create := await _wait_phase(stream, introCreate.CreateCharacterWindow, 5000)
	_check(at_create, "live E2E: opened CreateCharacterWindow")
	if not at_create:
		return

	var create_win: Object = stream.get("curPhaseWindow")
	await _click(create_win.editCharacterName)
	await _type(chr_name)
	await _click(create_win.dlgBoard.GetChild("gender_button_01"))
	await _click(create_win.dlgBoard.GetChild("WarriorButton"))
	await _click(create_win.btnCreate)

	at_select = await _wait_phase(stream, introSelect.SelectCharacterWindow, 15000)
	_check(at_select, "live E2E: CreateCharacterWindow created '%s' and returned to Select" % chr_name)
	if not at_select:
		return
	_check(net.GetAccountCharacterSlotDataString(slot, net.ACCOUNT_CHARACTER_SLOT_NAME) == chr_name
		and net.GetAccountCharacterSlotDataInteger(slot, net.ACCOUNT_CHARACTER_SLOT_LEVEL) == 1,
		"live E2E: server listed created level-1 character '%s'" % chr_name)

	# 5. Select character -> LoadingWindow -> real game.GameWindow
	var sel_win: Object = stream.get("curPhaseWindow")
	await _click(sel_win.CharacterSlots[slot])
	await _click(sel_win.btnStart)
	var at_loading := await _wait_phase(stream, introLoading.LoadingWindow, 15000)
	_check(at_loading, "live E2E: Start entered LoadingWindow (phase=%s)" % s.m_strPhase)

	var at_game := await _wait_phase(stream, game.GameWindow, 20000)
	var in_game_phase := await _pump_until(func() -> bool: return s.m_strPhase == "Game", 10000)
	_check(at_game and in_game_phase, "live E2E: LoadingWindow entered real ported game.GameWindow (phase=%s)" % s.m_strPhase)
	if not at_game:
		return

	var gw: Object = stream.get("curPhaseWindow")
	var synced := await _pump_until(func() -> bool:
		return net.GetMainActorVID() != 0 and int(player.GetStatus(player.LEVEL)) >= 1 and int(player.GetStatus(player.MAX_HP)) > 0, 10000)
	_check(synced, "live E2E: server populated main character (VID=%d level=%d maxHP=%d)" % [
		net.GetMainActorVID(), int(player.GetStatus(player.LEVEL)), int(player.GetStatus(player.MAX_HP))])
	var main_inst := CPythonCharacterManager.Instance().GetInstancePtr(net.GetMainActorVID())
	_check(main_inst != null and main_inst.GetActorNode() != null,
		"live E2E: CPythonCharacterManager spawned live 3D ActorInstance under World3D (VID=%d)" % net.GetMainActorVID())
	_check(gw.get("interface") != null, "live E2E: game.GameWindow constructed live interfaceModule.Interface")
	_check(net.IsConnect() == 1 and s.IsPM2V1(), "live E2E: connected on PM2V1 inside Game phase")
	var chat_marker := "liveecho" + str(randi() % 90000 + 10000)
	var chat_mgr := CPythonChat.Instance()
	var before_lines: int = chat_mgr.m_ChatLineDeque.size()
	await _send_key(KEY_ENTER, 0)
	await _type(chat_marker)
	await _send_key(KEY_ENTER, 0)
	var got_echo := await _pump_until(func() -> bool:
		for idx in range(before_lines, chat_mgr.m_ChatLineDeque.size()):
			var entry: Variant = chat_mgr.m_ChatLineDeque[idx]
			if entry != null and str(entry.text).find(chat_marker) >= 0:
				return true
		return false, 10000)
	_check(got_echo, "live E2E: real Rust server echoed typed chat '%s' through uiChat into CPythonChat" % chat_marker)
	# Second Enter on an empty chat line closes chat input and returns focus to GameWindow (uichat.py:362).
	await _send_key(KEY_ENTER, 0)

	# 7. Real ported HUD windows toggled via I and C keys through GameWindow
	var iface: Object = gw.get("interface")
	if iface != null:
		await _send_key(KEY_I, 0)
		_check(iface.wndInventory != null and iface.wndInventory.IsShow(),
			"live E2E: pressing I opens ported InventoryWindow live")
		await _send_key(KEY_C, 0)
		_check(iface.wndCharacter != null and iface.wndCharacter.IsShow(),
			"live E2E: pressing C opens ported CharacterWindow live")
		await _send_key(KEY_I, 0)
		await _send_key(KEY_C, 0)
