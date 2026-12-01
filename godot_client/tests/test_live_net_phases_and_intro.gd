extends SceneTree
## Live Network Phases, Intro, Ping, Warp & Local `net.*` E2E Suite (ADR-0009, ADR-0010, ADR-0011):
## Boots real res://scenes/main.tscn against a real running Rust `prodomo` server on PostgreSQL 18
## over PM2V1 (and legacy HandShake for handshake-phase ping verification) and exercises all
## Wave-2A `net-recv.md`, `net-send.md`, and `mod.net.*` flows end-to-end without fabricating
## server packets.
##
## Env vars:
##   PRODOMO_LIVE_HOST          (required; skips cleanly when unset)
##   PRODOMO_LIVE_AUTH_PORT     (default 31101)
##   PRODOMO_LIVE_CHANNEL_PORT  (default 31103)
##   PRODOMO_LIVE_LOGIN         (default w2amain; GM implementor on PRODOMO_LIVE_CHAR)
##   PRODOMO_LIVE_PASSWORD      (default ProdomoLive1234; never logged)
##   PRODOMO_LIVE_CHAR          (default W2aHero)
##   PRODOMO_LIVE_RENAME_LOGIN  (optional second account pre-seeded with change_name=true,
##                               hp>max_hp, quickslot, item, and level-20 guild)
##   PRODOMO_LIVE_PING_CYCLE    (optional seconds, default 2)
##
## Run: Godot --headless --path godot_client --script res://tests/test_live_net_phases_and_intro.gd

## Read-only pass-through observer subclass of CPythonNetworkStream.
## Installed as CPythonNetworkStream.ms_singleton before scenes/main.tscn boots so every
## real wire packet dispatched in HandShake / Login / Select / Loading / Game is recorded
## alongside its live phase without altering production packet parsing or state transitions.
class _ObservingNetworkStream extends CPythonNetworkStream:
	var events: Dictionary = {} # "Phase:Method" -> int
	var game_dispatch_events: Dictionary = {} # "Method" -> int (invoked inside GamePhase())
	var total_events: Dictionary = {} # "Method" -> int
	var hold_in_handshake: bool = false
	var _in_game_dispatch: bool = false

	func _note(method_name: String) -> void:
		var k := "%s:%s" % [m_strPhase, method_name]
		events[k] = int(events.get(k, 0)) + 1
		total_events[method_name] = int(total_events.get(method_name, 0)) + 1
		if _in_game_dispatch:
			game_dispatch_events[method_name] = int(game_dispatch_events.get(method_name, 0)) + 1

	func count_phase(phase_name: String, method_name: String) -> int:
		return int(events.get("%s:%s" % [phase_name, method_name], 0))

	func count_game_dispatch(method_name: String) -> int:
		return int(game_dispatch_events.get(method_name, 0))

	func count_total(method_name: String) -> int:
		return int(total_events.get(method_name, 0))

	func HandShakePhase() -> void:
		if hold_in_handshake:
			return
		super.HandShakePhase()

	func GamePhase() -> void:
		var prev := _in_game_dispatch
		_in_game_dispatch = true
		super.GamePhase()
		_in_game_dispatch = prev

	func RecvPingPacket() -> bool:
		_note("RecvPingPacket")
		return super.RecvPingPacket()

	func RecvHandshakePacket() -> bool:
		_note("RecvHandshakePacket")
		return super.RecvHandshakePacket()

	func RecvHandshakeOKPacket() -> bool:
		_note("RecvHandshakeOKPacket")
		return super.RecvHandshakeOKPacket()

	func __RecvLoginFailurePacket() -> bool:
		_note("__RecvLoginFailurePacket")
		return super.__RecvLoginFailurePacket()

	func __RecvPlayerCreateFailurePacket() -> bool:
		_note("__RecvPlayerCreateFailurePacket")
		return super.__RecvPlayerCreateFailurePacket()

	func __RecvPlayerDestroyFailurePacket() -> bool:
		_note("__RecvPlayerDestroyFailurePacket")
		return super.__RecvPlayerDestroyFailurePacket()

	func __RecvChangeName() -> bool:
		_note("__RecvChangeName")
		return super.__RecvChangeName()

	func RecvMainCharacter2_EMPIRE() -> bool:
		_note("RecvMainCharacter2_EMPIRE")
		return super.RecvMainCharacter2_EMPIRE()

	func RecvCharacterUpdatePacket() -> bool:
		_note("RecvCharacterUpdatePacket")
		return super.RecvCharacterUpdatePacket()

	func RecvPointChange() -> bool:
		_note("RecvPointChange")
		return super.RecvPointChange()

	func RecvGoldChange() -> bool:
		_note("RecvGoldChange")
		return super.RecvGoldChange()

	func RecvItemSetPacket() -> bool:
		_note("RecvItemSetPacket")
		return super.RecvItemSetPacket()

	func RecvItemSetPacket2() -> bool:
		_note("RecvItemSetPacket2")
		return super.RecvItemSetPacket2()

	func RecvItemUpdatePacket() -> bool:
		_note("RecvItemUpdatePacket")
		return super.RecvItemUpdatePacket()

	func RecvQuickSlotAddPacket() -> bool:
		_note("RecvQuickSlotAddPacket")
		return super.RecvQuickSlotAddPacket()

	func __RecvPlayerGold() -> bool:
		_note("__RecvPlayerGold")
		return super.__RecvPlayerGold()

	func RecvWarpPacket() -> bool:
		_note("RecvWarpPacket")
		return super.RecvWarpPacket()

	func RecvTimePacket() -> bool:
		_note("RecvTimePacket")
		return super.RecvTimePacket()

	func RecvWalkModePacket() -> bool:
		_note("RecvWalkModePacket")
		return super.RecvWalkModePacket()

	func RecvSpecialEffect() -> bool:
		_note("RecvSpecialEffect")
		return super.RecvSpecialEffect()

	func RecvNPCList() -> bool:
		_note("RecvNPCList")
		return super.RecvNPCList()

	func RecvChannelPacket() -> bool:
		_note("RecvChannelPacket")
		return super.RecvChannelPacket()

	func RecvLandPacket() -> bool:
		_note("RecvLandPacket")
		return super.RecvLandPacket()

	func RecvRequestChangeLanguage() -> bool:
		_note("RecvRequestChangeLanguage")
		return super.RecvRequestChangeLanguage()


class _HoldLoadingHandler extends RefCounted:
	func HandleLoadingPhase() -> void:
		pass

	func HandleLoadingData(_player_x: Variant, _player_y: Variant) -> void:
		pass


const POINT_INVEN := 145
const POINT_SECURED_STATE_SRV := 208
const POINT_SECURED_PASSWORD_SRV := 209

var _failures := 0
var _secret := ""
var _obs: _ObservingNetworkStream = null
var _ping_cycle := 2
var _tmp_files: Array[String] = []


func _init() -> void:
	call_deferred("_run")


func _safe(msg: String) -> String:
	return msg if _secret.is_empty() else msg.replace(_secret, "<password>")


func _check(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		print("  [PASS] %s" % _safe(label))
	else:
		var msg := label if detail.is_empty() else ("%s -- %s" % [label, detail])
		printerr("  [FAIL] %s" % _safe(msg))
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


func _move_mouse(x: int, y: int) -> void:
	var win_pt: Vector2 = root.get_final_transform() * Vector2(x, y)
	var mm := InputEventMouseMotion.new()
	mm.position = win_pt
	mm.global_position = win_pt
	Input.parse_input_event(mm)
	await process_frame
	await process_frame


func _click_xy(x: int, y: int, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	await _move_mouse(x, y)
	var win_pt: Vector2 = root.get_final_transform() * Vector2(x, y)
	var dn := InputEventMouseButton.new()
	dn.button_index = button
	dn.position = win_pt
	dn.global_position = win_pt
	dn.pressed = true
	Input.parse_input_event(dn)
	await process_frame
	var up := InputEventMouseButton.new()
	up.button_index = button
	up.position = win_pt
	up.global_position = win_pt
	up.pressed = false
	Input.parse_input_event(up)
	await _pump(UICanvas.c_DoubleClickTime + 50)


func _click(win: Object, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var p: Array = win.GetGlobalPosition()
	var x: int = int(p[0]) + maxi(1, int(win.GetWidth()) / 3)
	var y: int = int(p[1]) + maxi(1, int(win.GetHeight()) / 3)
	await _click_xy(x, y, button)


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


func _send_chat_ui(line: String) -> void:
	await _send_key(KEY_ENTER, 0)
	await _type(line)
	await _send_key(KEY_ENTER, 0)
	await _send_key(KEY_ENTER, 0)


func _popup_text(stream: Object) -> String:
	var pop: Variant = stream.get("popupWindow")
	if pop == null or not pop.IsShow():
		return ""
	return str(pop.GetChild("message").GetText())


func _close_popup(stream: Object) -> void:
	var pop: Variant = stream.get("popupWindow")
	if pop != null and pop.IsShow():
		await _click(pop.GetChild("accept"))
		await _pump(100)


func _wait_phase(stream: Object, script_cls: Script, timeout_msec: int = 12000) -> bool:
	return await _pump_until(func() -> bool:
		var w: Variant = stream.get("curPhaseWindow")
		var curt: Variant = stream.get("curtain")
		var curtain_open: bool = curt == null or not curt.IsShow()
		return w is Object and (w as Object).get_script() == script_cls and curtain_open, timeout_msec)


func _login_on_window(stream: Object, login_id: String, password: String) -> bool:
	for _attempt in 10:
		var lw: Object = stream.get("curPhaseWindow")
		if lw == null or lw.get_script() != introLogin.LoginWindow:
			return false
		await _close_popup(stream)
		await _click(lw.GetChild("LoginEditline"))
		lw.GetChild("LoginEditline").SetText("")
		lw.GetChild("PasswordEditline").SetText("")
		await _type(login_id)
		await _send_key(KEY_TAB, 0)
		await _type(password)
		await _click(lw.GetChild("LoginButton"))
		var settled := await _pump_until(func() -> bool:
			var w: Variant = stream.get("curPhaseWindow")
			var past: bool = w is Object and (w as Object).get_script() != introLogin.LoginWindow
			var pop := _popup_text(stream)
			return past or pop == str(localeInfo.Get("LOGIN_FAILURE_ALREAY")) \
				or pop == str(localeInfo.Get("LOGIN_FAILURE_WRONG_PASSWORD")) \
				or pop == str(localeInfo.Get("LOGIN_CONNECT_FAILURE")) \
				or pop.begins_with(str(localeInfo.Get("LOGIN_FAILURE_UNKNOWN"))), 15000)
		if settled and _popup_text(stream) == str(localeInfo.Get("LOGIN_FAILURE_ALREAY")):
			await _close_popup(stream)
			await _pump(1000)
			continue
		var w_now: Variant = stream.get("curPhaseWindow")
		return settled and w_now is Object and (w_now as Object).get_script() != introLogin.LoginWindow
	return false


func _make_tmp_png(width: int, height: int, tag: String) -> String:
	var path := "/tmp/prodomo_w2a_%s_%d.png" % [tag, OS.get_process_id()]
	var img := Image.create(width, height, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.2, 0.6, 0.9, 1.0))
	var err := img.save_png(path)
	if err == OK:
		_tmp_files.append(path)
		return path
	return ""


func _cleanup_tmp_files() -> void:
	for p in _tmp_files:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)
	_tmp_files.clear()


func _run() -> void:
	await process_frame
	var host := OS.get_environment("PRODOMO_LIVE_HOST")
	if host.is_empty():
		print("  [SKIP] test_live_net_phases_and_intro: PRODOMO_LIVE_HOST not set")
		print("RESULT: 0 failed")
		quit(0)
		return

	var auth_s := OS.get_environment("PRODOMO_LIVE_AUTH_PORT")
	var auth_port := 31101 if auth_s.is_empty() else auth_s.to_int()
	var ch_s := OS.get_environment("PRODOMO_LIVE_CHANNEL_PORT")
	var channel_port := 31103 if ch_s.is_empty() else ch_s.to_int()
	var login_id := OS.get_environment("PRODOMO_LIVE_LOGIN")
	if login_id.is_empty():
		login_id = "w2amain"
	var password := OS.get_environment("PRODOMO_LIVE_PASSWORD")
	if password.is_empty():
		password = "ProdomoLive1234"
	var char_name := OS.get_environment("PRODOMO_LIVE_CHAR")
	if char_name.is_empty():
		char_name = "W2aHero"
	var rename_login := OS.get_environment("PRODOMO_LIVE_RENAME_LOGIN")
	var ping_s := OS.get_environment("PRODOMO_LIVE_PING_CYCLE")
	_ping_cycle = 5 if ping_s.is_empty() else maxi(1, ping_s.to_int())

	_secret = password

	# Install our pass-through observer singleton BEFORE scenes/main.tscn boots.
	_obs = _ObservingNetworkStream.new()
	_check(CPythonNetworkStream.Instance() == _obs,
		"bootstrap: _ObservingNetworkStream registered as CPythonNetworkStream singleton")

	var saved_conn: Dictionary = introLogin.CONNECTION_DATA.duplicate(true)
	introLogin.CONNECTION_DATA["ip"] = host
	introLogin.CONNECTION_DATA["auth"] = auth_port
	introLogin.CONNECTION_DATA["guildmark"] = channel_port
	introLogin.CONNECTION_DATA["channels"] = [channel_port, channel_port, channel_port, channel_port]
	CNetworkStream.s_bPM2V1Enabled = true

	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	_check(packed != null, "bootstrap: scenes/main.tscn loads as PackedScene")
	var scene_node := packed.instantiate()
	root.add_child(scene_node)
	await process_frame

	var rkApp := CPythonApplication.Instance()
	var stream: Object = prototype.mainStream
	_check(rkApp != null and stream != null, "bootstrap: main.tscn boots CPythonApplication and MainStream")

	if stream != null:
		var at_login := await _wait_phase(stream, introLogin.LoginWindow, 10000)
		_check(at_login, "bootstrap: LogoWindow progresses automatically to LoginWindow")
		if at_login:
			await _test_connect_tcp_handshake_and_login_phase(stream, host, channel_port)
			var entered_game := await _test_intro_select_errors_and_pings(stream, login_id, password, char_name)
			if entered_game:
				await _test_game_phase_packets_and_systems(stream, login_id, char_name)
				await _test_local_net_module_apis(stream, host, channel_port)
				await _test_warp_and_loading_phases(stream)
			if not rename_login.is_empty():
				await _test_rename_seeded_and_guild_marks(stream, rename_login, password)
			else:
				await _test_fallback_exit_application(stream, login_id, password)

	net.Disconnect()
	_cleanup_tmp_files()
	root.remove_child(scene_node)
	scene_node.free()
	CPythonNetworkStream.ms_singleton = null
	introLogin.CONNECTION_DATA = saved_conn
	_check(CPythonApplication.Instance() == null and prototype.mainStream == null,
		"teardown: main.tscn cleans up CPythonApplication and MainStream")

	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


# ------------------------------------------------------------------------------
# 1. Direct Channel ConnectTCP -> HandShake ping + LoginPhase failure & ping
#    Covers: mod.net.ConnectTCP, recv.handshake.ping, recv.login.login_failure,
#            recv.login.ping
# ------------------------------------------------------------------------------
func _test_connect_tcp_handshake_and_login_phase(stream: Object, host: String, channel_port: int) -> void:
	print("-- [1/6] ConnectTCP -> HandShake ping + LoginPhase failure & ping --")
	var ping_wait_ms := (_ping_cycle + 3) * 1000

	# 1a. Hold inside HandShakePhase (legacy plaintext handshake) past one ping cycle
	# so real Rust `prodomo` heartbeat sends HEADER_GC_PING in ClientPhase::Handshake.
	CNetworkStream.s_bPM2V1Enabled = false
	_obs.hold_in_handshake = true
	var hs_ping_before := _obs.count_phase("HandShake", "RecvPingPacket")
	net.ConnectTCP(host, channel_port)
	var hs_online := await _pump_until(func() -> bool:
		return _obs.IsOnline() and _obs.m_strPhase == "HandShake", 5000)
	_check(hs_online, "mod.net.ConnectTCP: connects directly to channel port into HandShake phase")
	if hs_online:
		# Let OS TCP buffer receive initial GC_PHASE+GC_HANDSHAKE and the ping-cycle GC_PING.
		await _pump((_ping_cycle * 1000) + 500)
		_obs.hold_in_handshake = false
		var got_hs_ping := await _pump_until(func() -> bool:
			return _obs.count_phase("HandShake", "RecvPingPacket") > hs_ping_before, 4000)
		_check(got_hs_ping and _obs.m_dwLastGamePingTime > 0,
			"recv.handshake.ping: real server HEADER_GC_PING handled in HandShakePhase",
			"count=%d lastPing=%d" % [_obs.count_phase("HandShake", "RecvPingPacket"), _obs.m_dwLastGamePingTime])
	_obs.hold_in_handshake = false
	net.Disconnect()
	CNetworkStream.s_bPM2V1Enabled = true
	await _pump(200)
	await _close_popup(stream)

	# 1b. Direct ConnectTCP over PM2V1 with an unregistered login key -> real server
	# `channel_login` replies HEADER_GC_LOGIN_FAILURE("NOID") and leaves socket open
	# in ClientPhase::Login; waiting one ping cycle then receives HEADER_GC_PING in LoginPhase.
	var fail_before := _obs.count_phase("Login", "__RecvLoginFailurePacket")
	var login_ping_before := _obs.count_phase("Login", "RecvPingPacket")
	net.SetLoginInfo("w2anoid", "NoSuchKey")
	_obs.m_dwLoginKey = 987654321
	net.ConnectTCP(host, channel_port)
	var got_login_fail := await _pump_until(func() -> bool:
		return _obs.count_phase("Login", "__RecvLoginFailurePacket") > fail_before, 6000)
	_check(got_login_fail and _obs.IsPM2V1(),
		"recv.login.login_failure: channel LoginPhase received HEADER_GC_LOGIN_FAILURE over PM2V1",
		"phase=%s popup='%s'" % [_obs.m_strPhase, _popup_text(stream)])
	# Wait for the heartbeat HEADER_GC_PING in LoginPhase and disconnect right away
	# before the trailing HEADER_GC_HANDSHAKE frame is processed on a subsequent tick.
	var got_login_ping := await _pump_until(func() -> bool:
		return _obs.count_phase("Login", "RecvPingPacket") > login_ping_before, ping_wait_ms)
	net.Disconnect()
	_check(got_login_ping,
		"recv.login.ping: real server HEADER_GC_PING handled in LoginPhase",
		"count=%d" % _obs.count_phase("Login", "RecvPingPacket"))
	await _pump(200)
	await _close_popup(stream)


# ------------------------------------------------------------------------------
# 2. Intro Login Failure, Select Ping/HandshakeOK, Create Failure, Wrong Delete Code
#    Covers: recv.select.ping, recv.select.handshake_ok,
#            recv.select.player_create_failure,
#            recv.select.player_delete_wrong_social_id
# ------------------------------------------------------------------------------
func _test_intro_select_errors_and_pings(stream: Object, login_id: String, password: String, char_name: String) -> bool:
	print("-- [2/6] Intro Login -> Select pings, duplicate create failure, wrong delete code --")
	var ping_wait_ms := (_ping_cycle + 4) * 1000

	# 2a. Wrong password through real LoginWindow -> CAccountConnector HEADER_GC_LOGIN_FAILURE
	var lw: Object = stream.get("curPhaseWindow")
	await _click(lw.GetChild("LoginEditline"))
	lw.GetChild("LoginEditline").SetText("")
	lw.GetChild("PasswordEditline").SetText("")
	await _type(login_id)
	await _send_key(KEY_TAB, 0)
	await _type("WrongPass999")
	await _click(lw.GetChild("LoginButton"))
	var expected_wrong_pwd := str(localeInfo.Get("LOGIN_FAILURE_WRONG_PASSWORD"))
	var got_wrong_pwd := await _pump_until(func() -> bool:
		return _popup_text(stream) == expected_wrong_pwd, 10000)
	_check(got_wrong_pwd,
		"intro LoginWindow: wrong password shows LOGIN_FAILURE_WRONG_PASSWORD popup",
		"popup='%s'" % _popup_text(stream))
	await _close_popup(stream)

	# 2b. Real login over PM2V1
	var ok_login := await _login_on_window(stream, login_id, password)
	_check(ok_login, "intro LoginWindow: valid login reaches Empire/Select over PM2V1",
		"popup='%s'" % _popup_text(stream))
	if not ok_login:
		return false

	if await _wait_phase(stream, introEmpire.SelectEmpireWindow, 2000):
		await _click(stream.get("curPhaseWindow").GetChild("SelectShinnso"))
		_check(net.GetEmpireID() == net.EMPIRE_A, "intro SelectEmpireWindow: chose Shinsoo (EMPIRE_A)")

	var at_select := await _wait_phase(stream, introSelect.SelectCharacterWindow, 10000)
	_check(at_select and _obs.m_strPhase == "Select" and _obs.IsPM2V1(),
		"intro SelectCharacterWindow: active on PM2V1 in Select phase")
	if not at_select:
		return false

	# 2c. Wait one ping cycle inside SelectPhase -> HEADER_GC_PING + HEADER_GC_HANDSHAKE + HEADER_GC_HANDSHAKE_OK
	var sel_ping_before := _obs.count_phase("Select", "RecvPingPacket")
	var sel_hsok_before := _obs.count_phase("Select", "RecvHandshakeOKPacket")
	var got_sel_hb := await _pump_until(func() -> bool:
		return _obs.count_phase("Select", "RecvPingPacket") > sel_ping_before \
			and _obs.count_phase("Select", "RecvHandshakeOKPacket") > sel_hsok_before, ping_wait_ms)
	_check(_obs.count_phase("Select", "RecvPingPacket") > sel_ping_before,
		"recv.select.ping: real server HEADER_GC_PING handled in SelectPhase")
	_check(got_sel_hb and _obs.count_phase("Select", "RecvHandshakeOKPacket") > sel_hsok_before,
		"recv.select.handshake_ok: real server HEADER_GC_HANDSHAKE_OK handled in SelectPhase")

	# 2d. Find existing char_name or create it on a free slot
	var char_slot := -1
	for i in 4:
		if net.GetAccountCharacterSlotDataString(i, net.ACCOUNT_CHARACTER_SLOT_NAME) == char_name:
			char_slot = i
			break
	if char_slot < 0:
		var free_slot := -1
		for i in 4:
			if net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_ID) == 0:
				free_slot = i
				break
		_check(free_slot >= 0, "intro Select: found free character slot %d" % free_slot)
		if free_slot < 0:
			return false
		await _click(stream.get("curPhaseWindow").btnCreates[free_slot])
		if await _wait_phase(stream, introEmpire.ReselectEmpireWindow, 1500):
			await _click(stream.get("curPhaseWindow").GetChild("SelectShinnso"))
		var at_create := await _wait_phase(stream, introCreate.CreateCharacterWindow, 5000)
		_check(at_create, "intro Create: opened CreateCharacterWindow")
		if not at_create:
			return false
		var cw: Object = stream.get("curPhaseWindow")
		await _click(cw.editCharacterName)
		await _type(char_name)
		await _click(cw.dlgBoard.GetChild("gender_button_01"))
		await _click(cw.dlgBoard.GetChild("WarriorButton"))
		await _click(cw.btnCreate)
		at_select = await _wait_phase(stream, introSelect.SelectCharacterWindow, 15000)
		_check(at_select and net.GetAccountCharacterSlotDataString(free_slot, net.ACCOUNT_CHARACTER_SLOT_NAME) == char_name,
			"intro Create: created character '%s' in slot %d" % [char_name, free_slot])
		if not at_select:
			return false
		char_slot = free_slot

	# 2e. Duplicate character name on CreateCharacterWindow -> HEADER_GC_PLAYER_CREATE_FAILURE
	var dup_slot := -1
	for i in 4:
		if net.GetAccountCharacterSlotDataInteger(i, net.ACCOUNT_CHARACTER_SLOT_ID) == 0:
			dup_slot = i
			break
	if dup_slot >= 0:
		var create_fail_before := _obs.count_phase("Select", "__RecvPlayerCreateFailurePacket")
		await _click(stream.get("curPhaseWindow").btnCreates[dup_slot])
		var at_create_dup := await _wait_phase(stream, introCreate.CreateCharacterWindow, 5000)
		if at_create_dup:
			var cw2: Object = stream.get("curPhaseWindow")
			await _click(cw2.editCharacterName)
			await _type(char_name)
			await _click(cw2.dlgBoard.GetChild("gender_button_01"))
			await _click(cw2.dlgBoard.GetChild("WarriorButton"))
			await _click(cw2.btnCreate)
			var pop_same := str(localeInfo.Get("CREATE_EXIST_SAME_NAME"))
			var pop_fail := str(localeInfo.Get("CREATE_FAILURE"))
			var got_dup_fail := await _pump_until(func() -> bool:
				var p := _popup_text(stream)
				return _obs.count_phase("Select", "__RecvPlayerCreateFailurePacket") > create_fail_before \
					and (p == pop_same or p == pop_fail), 10000)
			_check(got_dup_fail,
				"recv.select.player_create_failure: duplicate name triggers HEADER_GC_PLAYER_CREATE_FAILURE",
				"count=%d popup='%s'" % [_obs.count_phase("Select", "__RecvPlayerCreateFailurePacket"), _popup_text(stream)])
			await _close_popup(stream)
			await _click(cw2.btnCancel)
			await _wait_phase(stream, introSelect.SelectCharacterWindow, 5000)

	# 2f. Wrong delete code on SelectCharacterWindow -> HEADER_GC_PLAYER_DELETE_WRONG_SOCIAL_ID
	var sel_win: Object = stream.get("curPhaseWindow")
	var del_fail_before := _obs.count_phase("Select", "__RecvPlayerDestroyFailurePacket")
	await _click(sel_win.CharacterSlots[char_slot])
	await _click(sel_win.btnDeletes[char_slot])
	var has_del_dlg := await _pump_until(func() -> bool:
		return sel_win.get("privateInputBoard") != null and sel_win.privateInputBoard.IsShow(), 3000)
	_check(has_del_dlg, "intro Select: Delete button opens InputPrivateCode dialog")
	if has_del_dlg:
		var pib: Object = sel_win.privateInputBoard
		await _click(pib.inputValue)
		await _type("0000000")
		await _click(pib.acceptButton)
		var got_del_fail := await _pump_until(func() -> bool:
			return _obs.count_phase("Select", "__RecvPlayerDestroyFailurePacket") > del_fail_before \
				and _popup_text(stream) == str(localeInfo.Get("SELECT_CAN_NOT_DELETE")), 8000)
		_check(got_del_fail,
			"recv.select.player_delete_wrong_social_id: wrong delete code triggers HEADER_GC_PLAYER_DELETE_WRONG_SOCIAL_ID",
			"count=%d popup='%s'" % [_obs.count_phase("Select", "__RecvPlayerDestroyFailurePacket"), _popup_text(stream)])
		await _close_popup(stream)

	# 2g. Enter Game via Start button -> LoadingWindow -> GameWindow
	await _click(sel_win.CharacterSlots[char_slot])
	await _click(sel_win.btnStart)
	var at_game := await _wait_phase(stream, game.GameWindow, 25000)
	var in_game := await _pump_until(func() -> bool:
		return _obs.m_strPhase == "Game" and net.GetMainActorVID() != 0 \
			and int(player.GetStatus(player.MAX_HP)) > 0, 12000)
	_check(at_game and in_game,
		"intro -> GameWindow: entered live Game phase (VID=%d level=%d)" % [
			net.GetMainActorVID(), int(player.GetStatus(player.LEVEL))])
	return at_game and in_game


# ------------------------------------------------------------------------------
# 3. Game Phase Enter-Burst, Pings/Handshake, Items, Effects, WalkMode, Gold,
#    Protected System, Emoticon, and (gated) ChangeLanguage / ExtendInven
#    Covers: recv.loading.character_update, recv.game.channel, recv.game.time,
#            recv.game.npc_position, recv.game.land_list, recv.game.ping,
#            recv.game.handshake, recv.game.handshake_ok, recv.game.item_set2,
#            recv.game.item_update, recv.game.sepcial_effect, recv.game.walk_mode,
#            recv.game.character_gold, send.SendActivateProtectedSystem,
#            send.SendChangeProtectedSystemPassword, mod.net.RegisterEmoticonString,
#            mod.net.SendEmoticon, mod.net.GetLoginID, mod.net.GetChannelNumber
#            (+ gated send.SendChangeLanguagePacket, mod.net.SendChangeLanguagePacket,
#               recv.game.request_change_language, mod.net.Envanter_genislet)
# ------------------------------------------------------------------------------
func _test_game_phase_packets_and_systems(stream: Object, login_id: String, char_name: String) -> void:
	print("-- [3/6] Game phase packets, items, walk mode, gold, protected system, emoticon --")
	var ping_wait_ms := (_ping_cycle + 4) * 1000
	var rkApp := CPythonApplication.Instance()
	var main_inst := CPythonCharacterManager.Instance().GetInstancePtr(net.GetMainActorVID())

	# 3a. Enter-game burst packets delivered on entry into Map 1 (metin2_map_a1).
	# Wait for the post-GC_PHASE(GAME) burst (land_list, time, channel) to finish draining.
	await _pump_until(func() -> bool:
		return _obs.count_phase("Game", "RecvChannelPacket") >= 1 \
			and _obs.count_phase("Game", "RecvTimePacket") >= 1 \
			and _obs.count_phase("Game", "RecvLandPacket") >= 1, 8000)
	_check(_obs.count_phase("Loading", "RecvCharacterUpdatePacket") >= 1,
		"recv.loading.character_update: enter_game_burst ReviveInvisible update received in Loading phase",
		"count=%d" % _obs.count_phase("Loading", "RecvCharacterUpdatePacket"))
	_check(_obs.count_phase("Game", "RecvChannelPacket") >= 1 and net.GetChannelNumber() == 1,
		"recv.game.channel & mod.net.GetChannelNumber: channel 1 received via HEADER_GC_CHANNEL",
		"count=%d ch=%d" % [_obs.count_phase("Game", "RecvChannelPacket"), net.GetChannelNumber()])
	_check(_obs.count_phase("Game", "RecvTimePacket") >= 1 and rkApp.m_tServerTime > 0,
		"recv.game.time: server timestamp received via HEADER_GC_TIME (t=%d)" % rkApp.m_tServerTime)
	_check(_obs.count_game_dispatch("RecvNPCList") >= 1,
		"recv.game.npc_position: Map 1 NPC list dispatched via GamePhase::RecvNPCList",
		"count=%d" % _obs.count_game_dispatch("RecvNPCList"))
	_check(_obs.count_phase("Game", "RecvLandPacket") >= 1 and CPythonMiniMap.Instance()._guild_areas.size() > 0,
		"recv.game.land_list: Map 1 guild lands registered via HEADER_GC_LAND_LIST (areas=%d)" % CPythonMiniMap.Instance()._guild_areas.size())
	_check(net.GetLoginID() == login_id,
		"mod.net.GetLoginID: matches active account '%s'" % login_id,
		"got='%s'" % net.GetLoginID())

	# 3b. Game-phase heartbeat: HEADER_GC_PING + HEADER_GC_HANDSHAKE + HEADER_GC_HANDSHAKE_OK
	var gp_before := _obs.count_phase("Game", "RecvPingPacket")
	var ghs_before := _obs.count_phase("Game", "RecvHandshakePacket")
	var ghsok_before := _obs.count_phase("Game", "RecvHandshakeOKPacket")
	var got_game_hb := await _pump_until(func() -> bool:
		return _obs.count_phase("Game", "RecvPingPacket") > gp_before \
			and _obs.count_phase("Game", "RecvHandshakePacket") > ghs_before \
			and _obs.count_phase("Game", "RecvHandshakeOKPacket") > ghsok_before, ping_wait_ms)
	_check(_obs.count_phase("Game", "RecvPingPacket") > gp_before,
		"recv.game.ping: real server HEADER_GC_PING handled in GamePhase")
	_check(_obs.count_phase("Game", "RecvHandshakePacket") > ghs_before,
		"recv.game.handshake: real server HEADER_GC_HANDSHAKE handled in GamePhase")
	_check(got_game_hb and _obs.count_phase("Game", "RecvHandshakeOKPacket") > ghsok_before,
		"recv.game.handshake_ok: real server HEADER_GC_HANDSHAKE_OK handled in GamePhase")

	# 3c. /item 27001 5 -> HEADER_GC_ITEM_SET2; /item 27001 1 -> stacks 5->6 via HEADER_GC_ITEM_UPDATE
	var item_set2_before := _obs.count_phase("Game", "RecvItemSetPacket2")
	await _send_chat_ui("/item 27001 5")
	var got_item := await _pump_until(func() -> bool:
		for s in 45:
			if int(player.GetItemIndex(s)) == 27001 and int(player.GetItemCount(s)) >= 5:
				return true
		return false, 8000)
	var pot_slot := -1
	for s in 45:
		if int(player.GetItemIndex(s)) == 27001 and int(player.GetItemCount(s)) >= 5:
			pot_slot = s
			break
	_check(got_item and pot_slot >= 0 and _obs.count_phase("Game", "RecvItemSetPacket2") > item_set2_before,
		"recv.game.item_set2: /item 27001 5 populates inventory slot %d via HEADER_GC_ITEM_SET2" % pot_slot)

	var item_upd_before := _obs.count_phase("Game", "RecvItemUpdatePacket")
	await _send_chat_ui("/item 27001 1")
	var got_second := await _pump_until(func() -> bool:
		for s in 45:
			if s != pot_slot and int(player.GetItemIndex(s)) == 27001 and int(player.GetItemCount(s)) >= 1:
				return true
		return false, 8000)
	var pot_slot2 := -1
	for s in 45:
		if s != pot_slot and int(player.GetItemIndex(s)) == 27001 and int(player.GetItemCount(s)) >= 1:
			pot_slot2 = s
			break
	if got_second and pot_slot >= 0 and pot_slot2 >= 0:
		net.SendItemMovePacket(pot_slot2, pot_slot, 1)
	var got_upd := await _pump_until(func() -> bool:
		return pot_slot >= 0 and int(player.GetItemCount(pot_slot)) >= 6 \
			and _obs.count_phase("Game", "RecvItemUpdatePacket") > item_upd_before, 8000)
	_check(got_upd,
		"recv.game.item_update: merging stack slot %d -> %d updates count to %d via HEADER_GC_ITEM_UPDATE" % [
			pot_slot2, pot_slot, int(player.GetItemCount(pot_slot)) if pot_slot >= 0 else -1])
	# 3d. /effect 1 -> HEADER_GC_SEPCIAL_EFFECT
	var sfx_before := _obs.count_phase("Game", "RecvSpecialEffect")
	await _send_chat_ui("/effect 1")
	var got_sfx := await _pump_until(func() -> bool:
		return _obs.count_phase("Game", "RecvSpecialEffect") > sfx_before, 8000)
	_check(got_sfx, "recv.game.sepcial_effect: /effect 1 triggers HEADER_GC_SEPCIAL_EFFECT")

	# 3e. /set_walk_mode -> mode 0 (m_isRunMode=false); /set_run_mode -> mode 1 (m_isRunMode=true)
	var wm_before := _obs.count_phase("Game", "RecvWalkModePacket")
	await _send_chat_ui("/set_walk_mode")
	var got_walk := await _pump_until(func() -> bool:
		return _obs.count_phase("Game", "RecvWalkModePacket") > wm_before and not main_inst.m_isRunMode, 8000)
	_check(got_walk, "recv.game.walk_mode: /set_walk_mode switches main actor to walk mode (m_isRunMode=false)")
	var wm_mid := _obs.count_phase("Game", "RecvWalkModePacket")
	await _send_chat_ui("/set_run_mode")
	var got_run := await _pump_until(func() -> bool:
		return _obs.count_phase("Game", "RecvWalkModePacket") > wm_mid and main_inst.m_isRunMode, 8000)
	_check(got_run, "recv.game.walk_mode: /set_run_mode switches main actor back to run mode (m_isRunMode=true)")

	# 3f. /advance <char_name> 40 -> server sends mid_game_points -> HEADER_GC_CHARACTER_GOLD in GamePhase
	var gold_before := _obs.count_phase("Game", "__RecvPlayerGold")
	await _send_chat_ui("/advance %s 40" % char_name)
	var got_gold := await _pump_until(func() -> bool:
		return _obs.count_phase("Game", "__RecvPlayerGold") > gold_before \
			and int(player.GetStatus(player.LEVEL)) == 40, 8000)
	_check(got_gold,
		"recv.game.character_gold: /advance %s 40 emits HEADER_GC_CHARACTER_GOLD in GamePhase (level=%d)" % [
			char_name, int(player.GetStatus(player.LEVEL))])

	# 3g. Protected Inventory System: SendActivateProtectedSystem + SendChangeProtectedSystemPassword
	_check(CPythonPlayer.POINT_SECURED_STATE == POINT_SECURED_STATE_SRV,
		"protected system: CPythonPlayer.POINT_SECURED_STATE == %d" % POINT_SECURED_STATE_SRV)
	_check(_obs.SendActivateProtectedSystem("999999", true),
		"send.SendActivateProtectedSystem: sends CG_INVENTORY_PROTECTED activate with default password")
	var got_locked := await _pump_until(func() -> bool:
		return int(player.GetStatus(POINT_SECURED_STATE_SRV)) == 1 and player.IsSecured(), 8000)
	_check(got_locked,
		"send.SendActivateProtectedSystem: server confirmed POINT_SECURED_STATE(208)=1 & player.IsSecured()",
		"status=%d" % int(player.GetStatus(POINT_SECURED_STATE_SRV)))

	_check(_obs.SendChangeProtectedSystemPassword("999999", "123456"),
		"send.SendChangeProtectedSystemPassword: sends CG_INVENTORY_PROTECTED password change")
	var got_pwd_chg := await _pump_until(func() -> bool:
		return int(player.GetStatus(POINT_SECURED_PASSWORD_SRV)) == 123456, 8000)
	_check(got_pwd_chg,
		"send.SendChangeProtectedSystemPassword: server confirmed POINT_SECURED_PASSWORD(209)=123456",
		"status=%d" % int(player.GetStatus(POINT_SECURED_PASSWORD_SRV)))

	# Unlock with the newly changed password to prove both password persistence and deactivation
	_obs.SendActivateProtectedSystem("123456", false)
	var got_unlocked := await _pump_until(func() -> bool:
		return int(player.GetStatus(POINT_SECURED_STATE_SRV)) == 0 and not player.IsSecured(), 8000)
	_check(got_unlocked,
		"send.SendActivateProtectedSystem: unlock with new password restores POINT_SECURED_STATE(208)=0 & not player.IsSecured()",
		"status=%d" % int(player.GetStatus(POINT_SECURED_STATE_SRV)))
	# 3h. Emoticon registration & live chat round-trip: RegisterEmoticonString + SendEmoticon
	var emo_idx: int = _obs.m_EmoticonStringVector.size()
	if emo_idx >= 120:
		emo_idx = 0
	else:
		net.RegisterEmoticonString("(emoticon_%d)" % emo_idx)
	_check(_obs.m_EmoticonStringVector.has("(emoticon_%d)" % emo_idx),
		"mod.net.RegisterEmoticonString: registered '(emoticon_%d)' at index %d" % [emo_idx, emo_idx])
	main_inst.m_dwLastEmoticon = -1
	main_inst.m_dwEmoticonTime = 0
	net.SendEmoticon(emo_idx)
	var got_emo := await _pump_until(func() -> bool:
		return main_inst.m_dwLastEmoticon == emo_idx, 8000)
	_check(got_emo,
		"mod.net.SendEmoticon: live server chat echo parsed back into main_inst.SetEmoticon(%d)" % emo_idx,
		"m_dwLastEmoticon=%d" % main_inst.m_dwLastEmoticon)

	# 3i. Change Language live round-trip: CG_CHANGE_LANGUAGE (245) -> GC_REQUEST_CHANGE_LANGUAGE (245)
	_check(Packet.HEADER_CG_CHANGE_LANGUAGE == 245,
		"send.SendChangeLanguagePacket: Packet.HEADER_CG_CHANGE_LANGUAGE == 245")
	var lang_before := _obs.count_phase("Game", "RecvRequestChangeLanguage")
	var target_lang := 2 if net.GetLanguage() != 2 else 3
	net.SendChangeLanguagePacket(target_lang)
	var got_lang := await _pump_until(func() -> bool:
		return _obs.count_phase("Game", "RecvRequestChangeLanguage") > lang_before \
			and net.GetLanguage() == target_lang, 8000)
	_check(got_lang,
		"send.SendChangeLanguagePacket & mod.net.SendChangeLanguagePacket & recv.game.request_change_language: language switched to %d" % target_lang,
		"recv_count=%d cur_lang=%d" % [_obs.count_phase("Game", "RecvRequestChangeLanguage"), net.GetLanguage()])

	# 3j. Inventory Expansion live round-trip: ENVANTER_BLACK (226)
	#     First knock with 0 keys (verifies ExInvenItemUseMsg -> OpenExInvenFallShortCountMsgDlg with 0 errors),
	#     then grant 5x key (72319) and knock again to unlock row 1 (POINT_INVEN 0 -> 1).
	_check(CPythonNetworkStream._ENVANTER_BLACK == Packet.ENVANTER_BLACK,
		"mod.net.Envanter_genislet: _ENVANTER_BLACK == Packet.ENVANTER_BLACK (226)")
	var gw_cur: Variant = stream.get("curPhaseWindow")
	var inv_wnd: Variant = gw_cur.interface.wndInventory if gw_cur != null and gw_cur.get("interface") != null else null
	net.Envanter_genislet()
	var got_shortfall := await _pump_until(func() -> bool:
		return inv_wnd != null and inv_wnd.get("popupDialog") != null and inv_wnd.popupDialog.IsShow(), 8000)
	_check(got_shortfall,
		"mod.net.Envanter_genislet: 0-key knock opens ExInvenItemUseMsg shortfall PopupDialog")
	if inv_wnd != null and inv_wnd.get("popupDialog") != null and inv_wnd.popupDialog.IsShow():
		await _click(inv_wnd.popupDialog.GetChild("accept"))
		await _pump_until(func() -> bool:
			return inv_wnd.get("popupDialog") == null or not inv_wnd.popupDialog.IsShow(), 3000)
	var count_vnum_all := func(vnum: int) -> int:
		var total := 0
		var inv_dict: Dictionary = CPythonPlayer.Instance()._GetWindowDict(GameType.INVENTORY)
		for cell_idx in inv_dict.keys():
			if int(inv_dict[cell_idx]["vnum"]) == vnum:
				total += int(inv_dict[cell_idx]["count"])
		return total
	await _send_chat_ui("/item 72319 5")
	var got_keys := await _pump_until(func() -> bool:
		return count_vnum_all.call(72319) >= 2, 8000)
	_check(got_keys,
		"mod.net.Envanter_genislet: /item 72319 5 granted Inventory Expansion Keys (count=%d)" % int(count_vnum_all.call(72319)))
	var inven_before := int(player.GetStatus(POINT_INVEN))
	net.Envanter_genislet()
	var got_inven := await _pump_until(func() -> bool:
		return int(player.GetStatus(POINT_INVEN)) > inven_before, 8000)
	_check(got_inven,
		"mod.net.Envanter_genislet: server unlocked inventory row (POINT_INVEN %d -> %d)" % [
			inven_before, int(player.GetStatus(POINT_INVEN))])

# ------------------------------------------------------------------------------
# 4. Local `net.*` Module APIs & All 49 Constants
#    Covers: mod.net.EnableChatInsultFilter, mod.net.IsInsultIn,
#            mod.net.IsChatInsultIn, mod.net.LoadInsultList,
#            mod.net.ToggleGameDebugInfo, mod.net.SetEmpireLanguageMode,
#            mod.net.SetSkillGroupFake, mod.net.SetMapIndex, mod.net.GetMapIndex,
#            mod.net.SetChannelNumber, mod.net.ConnectUDP, mod.net.constants
# ------------------------------------------------------------------------------
func _test_local_net_module_apis(stream: Object, host: String, channel_port: int) -> void:
	print("-- [4/6] Local mod.net.* APIs & 49 constants --")
	var gw: Object = stream.get("curPhaseWindow")

	# 4a. Insult list & filter
	var load_ret := net.LoadInsultList("locale/europe/insult.txt")
	_check(load_ret == 0 or load_ret == 1,
		"mod.net.LoadInsultList: returns valid int status (%d) cleanly" % load_ret)
	if _obs.m_kInsultChecker != null and _obs.m_kInsultChecker.has_method("AppendInsult"):
		_obs.m_kInsultChecker.call("Clear")
		_obs.m_kInsultChecker.call("AppendInsult", "badword")
	_check(net.IsInsultIn("hello badword world") == 1 and net.IsInsultIn("clean text") == 0,
		"mod.net.IsInsultIn: detects seeded insult and ignores clean text")
	# Reference inverted semantics (PythonNetworkStreamPhaseLoading.cpp:21):
	# EnableChatInsultFilter(1) => IsChatInsultIn returns 0; EnableChatInsultFilter(0) => returns IsInsultIn.
	net.EnableChatInsultFilter(0)
	var when_off := net.IsChatInsultIn("hello badword world")
	net.EnableChatInsultFilter(1)
	var when_on := net.IsChatInsultIn("hello badword world")
	_check(when_off == 1 and when_on == 0,
		"mod.net.EnableChatInsultFilter & mod.net.IsChatInsultIn: toggle matches reference inverted filter semantics",
		"off=%d on=%d" % [when_off, when_on])
	if _obs.m_kInsultChecker != null and _obs.m_kInsultChecker.has_method("Clear"):
		_obs.m_kInsultChecker.call("Clear")

	# 4b. ToggleGameDebugInfo
	var dbg_initial: bool = bool(gw.isShowDebugInfo)
	net.ToggleGameDebugInfo()
	var dbg_toggled: bool = bool(gw.isShowDebugInfo)
	net.ToggleGameDebugInfo()
	var dbg_restored: bool = bool(gw.isShowDebugInfo)
	_check(dbg_toggled != dbg_initial and dbg_restored == dbg_initial,
		"mod.net.ToggleGameDebugInfo: toggles GameWindow.isShowDebugInfo (%s -> %s -> %s)" % [
			str(dbg_initial), str(dbg_toggled), str(dbg_restored)])

	# 4c. SetEmpireLanguageMode
	var orig_emp_lang := CPythonNetworkStream.gs_bEmpireLanuageEnable
	net.SetEmpireLanguageMode(0)
	var emp_off := CPythonNetworkStream.gs_bEmpireLanuageEnable
	net.SetEmpireLanguageMode(1)
	var emp_on := CPythonNetworkStream.gs_bEmpireLanuageEnable
	CPythonNetworkStream.gs_bEmpireLanuageEnable = orig_emp_lang
	_check(not emp_off and emp_on,
		"mod.net.SetEmpireLanguageMode: toggles gs_bEmpireLanuageEnable false/true")

	# 4d. SetSkillGroupFake
	var orig_sg := net.GetMainActorSkillGroup()
	var test_sg := 2 if orig_sg != 2 else 1
	net.SetSkillGroupFake(test_sg)
	var after_sg := net.GetMainActorSkillGroup()
	net.SetSkillGroupFake(orig_sg)
	_check(after_sg == test_sg and net.GetMainActorSkillGroup() == orig_sg,
		"mod.net.SetSkillGroupFake: updates and restores main actor skill group (%d -> %d -> %d)" % [
			orig_sg, after_sg, net.GetMainActorSkillGroup()])

	# 4e. SetMapIndex / GetMapIndex
	var orig_map := net.GetMapIndex()
	net.SetMapIndex(41)
	var mid_map := net.GetMapIndex()
	net.SetMapIndex(orig_map)
	_check(mid_map == 41 and net.GetMapIndex() == orig_map,
		"mod.net.SetMapIndex & mod.net.GetMapIndex: round-trips map index (41 -> %d)" % orig_map)

	# 4f. SetChannelNumber / GetChannelNumber
	var orig_ch := net.GetChannelNumber()
	net.SetChannelNumber(4)
	var mid_ch := net.GetChannelNumber()
	net.SetChannelNumber(orig_ch)
	_check(mid_ch == 4 and net.GetChannelNumber() == orig_ch,
		"mod.net.SetChannelNumber & mod.net.GetChannelNumber: round-trips channel number (4 -> %d)" % orig_ch)

	# 4g. ConnectUDP
	net.ConnectUDP(host, channel_port)
	var dg := CPythonNetworkDatagram.Instance()
	_check(dg != null and dg._sender_connected,
		"mod.net.ConnectUDP: configures CPythonNetworkDatagram UDP sender to %s:%d" % [host, channel_port])
	dg.Destroy()

	# 4h. All 49 constants of `net` (net_constants.gd)
	var expected_consts: Array = [
		["ERROR_NONE", net.ERROR_NONE, 0],
		["ERROR_CONNECT_MARK_SERVER", net.ERROR_CONNECT_MARK_SERVER, 2],
		["ERROR_LOAD_MARK", net.ERROR_LOAD_MARK, 3],
		["ERROR_MARK_WIDTH", net.ERROR_MARK_WIDTH, 4],
		["ERROR_MARK_HEIGHT", net.ERROR_MARK_HEIGHT, 5],
		["ERROR_MARK_UPLOAD_NEED_RECONNECT", net.ERROR_MARK_UPLOAD_NEED_RECONNECT, 6],
		["ERROR_MARK_CHECK_NEED_RECONNECT", net.ERROR_MARK_CHECK_NEED_RECONNECT, 7],
		["PHASE_WINDOW_LOGO", net.PHASE_WINDOW_LOGO, 0],
		["PHASE_WINDOW_LOGIN", net.PHASE_WINDOW_LOGIN, 1],
		["PHASE_WINDOW_SELECT", net.PHASE_WINDOW_SELECT, 2],
		["PHASE_WINDOW_CREATE", net.PHASE_WINDOW_CREATE, 3],
		["PHASE_WINDOW_LOAD", net.PHASE_WINDOW_LOAD, 4],
		["PHASE_WINDOW_GAME", net.PHASE_WINDOW_GAME, 5],
		["PHASE_WINDOW_EMPIRE", net.PHASE_WINDOW_EMPIRE, 6],
		["ACCOUNT_CHARACTER_SLOT_ID", net.ACCOUNT_CHARACTER_SLOT_ID, 0],
		["ACCOUNT_CHARACTER_SLOT_NAME", net.ACCOUNT_CHARACTER_SLOT_NAME, 1],
		["ACCOUNT_CHARACTER_SLOT_RACE", net.ACCOUNT_CHARACTER_SLOT_RACE, 2],
		["ACCOUNT_CHARACTER_SLOT_LEVEL", net.ACCOUNT_CHARACTER_SLOT_LEVEL, 3],
		["ACCOUNT_CHARACTER_SLOT_STR", net.ACCOUNT_CHARACTER_SLOT_STR, 4],
		["ACCOUNT_CHARACTER_SLOT_DEX", net.ACCOUNT_CHARACTER_SLOT_DEX, 5],
		["ACCOUNT_CHARACTER_SLOT_HTH", net.ACCOUNT_CHARACTER_SLOT_HTH, 6],
		["ACCOUNT_CHARACTER_SLOT_INT", net.ACCOUNT_CHARACTER_SLOT_INT, 7],
		["ACCOUNT_CHARACTER_SLOT_PLAYTIME", net.ACCOUNT_CHARACTER_SLOT_PLAYTIME, 8],
		["ACCOUNT_CHARACTER_SLOT_FORM", net.ACCOUNT_CHARACTER_SLOT_FORM, 9],
		["ACCOUNT_CHARACTER_SLOT_ADDR", net.ACCOUNT_CHARACTER_SLOT_ADDR, 10],
		["ACCOUNT_CHARACTER_SLOT_PORT", net.ACCOUNT_CHARACTER_SLOT_PORT, 11],
		["ACCOUNT_CHARACTER_SLOT_GUILD_ID", net.ACCOUNT_CHARACTER_SLOT_GUILD_ID, 12],
		["ACCOUNT_CHARACTER_SLOT_GUILD_NAME", net.ACCOUNT_CHARACTER_SLOT_GUILD_NAME, 13],
		["ACCOUNT_CHARACTER_SLOT_CHANGE_NAME_FLAG", net.ACCOUNT_CHARACTER_SLOT_CHANGE_NAME_FLAG, 14],
		["ACCOUNT_CHARACTER_SLOT_HAIR", net.ACCOUNT_CHARACTER_SLOT_HAIR, 15],
		["ACCOUNT_CHARACTER_SLOT_SASH", net.ACCOUNT_CHARACTER_SLOT_SASH, 16],
		["ACCOUNT_CHARACTER_SLOT_CONQUEROR_LEVEL", net.ACCOUNT_CHARACTER_SLOT_CONQUEROR_LEVEL, 17],
		["ACCOUNT_CHARACTER_SLOT_SUNGMA_STR", net.ACCOUNT_CHARACTER_SLOT_SUNGMA_STR, 18],
		["ACCOUNT_CHARACTER_SLOT_SUNGMA_HP", net.ACCOUNT_CHARACTER_SLOT_SUNGMA_HP, 19],
		["ACCOUNT_CHARACTER_SLOT_SUNGMA_MOVE", net.ACCOUNT_CHARACTER_SLOT_SUNGMA_MOVE, 20],
		["ACCOUNT_CHARACTER_SLOT_SUNGMA_IMMUNE", net.ACCOUNT_CHARACTER_SLOT_SUNGMA_IMMUNE, 21],
		["SERVER_COMMAND_LOG_OUT", net.SERVER_COMMAND_LOG_OUT, 0],
		["SERVER_COMMAND_RETURN_TO_SELECT_CHARACTER", net.SERVER_COMMAND_RETURN_TO_SELECT_CHARACTER, 1],
		["SERVER_COMMAND_QUIT", net.SERVER_COMMAND_QUIT, 2],
		["EMPIRE_A", net.EMPIRE_A, 1],
		["EMPIRE_B", net.EMPIRE_B, 2],
		["EMPIRE_C", net.EMPIRE_C, 3],
		["DS_SUB_HEADER_REFINE_FAIL", net.DS_SUB_HEADER_REFINE_FAIL, 5],
		["DS_SUB_HEADER_REFINE_FAIL_MAX_REFINE", net.DS_SUB_HEADER_REFINE_FAIL_MAX_REFINE, 6],
		["DS_SUB_HEADER_REFINE_FAIL_INVALID_MATERIAL", net.DS_SUB_HEADER_REFINE_FAIL_INVALID_MATERIAL, 7],
		["DS_SUB_HEADER_REFINE_FAIL_NOT_ENOUGH_MONEY", net.DS_SUB_HEADER_REFINE_FAIL_NOT_ENOUGH_MONEY, 8],
		["DS_SUB_HEADER_REFINE_FAIL_NOT_ENOUGH_MATERIAL", net.DS_SUB_HEADER_REFINE_FAIL_NOT_ENOUGH_MATERIAL, 9],
		["DS_SUB_HEADER_REFINE_FAIL_TOO_MUCH_MATERIAL", net.DS_SUB_HEADER_REFINE_FAIL_TOO_MUCH_MATERIAL, 10],
		["DS_SUB_HEADER_REFINE_SUCCEED", net.DS_SUB_HEADER_REFINE_SUCCEED, 11],
	]
	var bad_consts: Array[String] = []
	for entry in expected_consts:
		if int(entry[1]) != int(entry[2]):
			bad_consts.append("%s=%s!=%s" % [str(entry[0]), str(entry[1]), str(entry[2])])
	_check(expected_consts.size() == 49 and bad_consts.is_empty(),
		"mod.net.constants: all 49 net constants match reference values",
		",".join(bad_consts))

# ------------------------------------------------------------------------------
# 5. Quickslot + Warp to No-BGM Map 4 + ExitGame (/phase_select) + Loading Ping
#    + LogOutGame (/logout)
#    Covers: recv.game.warp, mod.net.Warp, mod.net.StartingLoadingWarpingPhase,
#            mod.net.LoadFinishWarpingPlayer, recv.loading.main_character2_empire,
#            recv.loading.quickslot_add, mod.net.ExitGame, recv.loading.ping,
#            mod.net.LogOutGame
# ------------------------------------------------------------------------------
func _test_warp_and_loading_phases(stream: Object) -> void:
	print("-- [5/6] Warp to Map 4 (no BGM), quickslot reload, ExitGame, Loading ping, LogOutGame --")
	var ping_wait_ms := (_ping_cycle + 4) * 1000

	# 5a. Add quickslot 0 -> item in slot 0 so server persists & replays HEADER_GC_QUICKSLOT_ADD on reload
	var pot_slot := 0
	for s in 45:
		if int(player.GetItemIndex(s)) == 27001:
			pot_slot = s
			break
	player.RequestAddLocalQuickSlot(0, player.SLOT_TYPE_INVENTORY, pot_slot)
	await _pump(400)

	# 5b. /warp 1355 49 -> Map 4 (metin2_map_guild_01, CH1, no BGM in settings.lua)
	var warp_before := _obs.count_phase("Game", "RecvWarpPacket")
	var mc2_before := _obs.count_phase("Loading", "RecvMainCharacter2_EMPIRE")
	var qs_before := _obs.count_phase("Loading", "RecvQuickSlotAddPacket")
	await _send_chat_ui("/warp 1355 49")
	var got_warp := await _pump_until(func() -> bool:
		return _obs.count_phase("Game", "RecvWarpPacket") > warp_before, 10000)
	_check(got_warp, "recv.game.warp: /warp 1355 49 triggered HEADER_GC_WARP")

	var got_mc2 := await _pump_until(func() -> bool:
		return _obs.count_phase("Loading", "RecvMainCharacter2_EMPIRE") > mc2_before \
			and _obs.m_strPhase == "Game", 20000)
	_check(got_mc2,
		"recv.loading.main_character2_empire & mod.net.StartingLoadingWarpingPhase & mod.net.Warp: warp to no-BGM Map 4 received HEADER_GC_MAIN_CHARACTER2_EMPIRE and re-entered Game",
		"mc2=%d phase=%s" % [_obs.count_phase("Loading", "RecvMainCharacter2_EMPIRE"), _obs.m_strPhase])
	_check(_obs.count_phase("Loading", "RecvQuickSlotAddPacket") > qs_before,
		"recv.loading.quickslot_add: persisted quickslot replayed in LoadingPhase on reconnect",
		"qs=%d" % _obs.count_phase("Loading", "RecvQuickSlotAddPacket"))

	# 5c. net.ExitGame() -> /phase_select countdown (3s) -> server returns descriptor to SelectPhase
	net.ExitGame()
	var back_to_select := await _pump_until(func() -> bool:
		var w: Variant = stream.get("curPhaseWindow")
		return _obs.m_strPhase == "Select" and w is Object and (w as Object).get_script() == introSelect.SelectCharacterWindow, 12000)
	_check(back_to_select,
		"mod.net.ExitGame: /phase_select returned client cleanly to SelectCharacterWindow (phase=%s)" % _obs.m_strPhase)
	if not back_to_select:
		return

	# 5d. Stay in LoadingPhase past one ping cycle using net.StartingLoadingWarpingPhase
	# with PHASE_WINDOW_LOAD temporarily detached so SendEnterGame waits until after GC_PING.
	var load_ping_before := _obs.count_phase("Loading", "RecvPingPacket")
	var slot: int = int(stream.GetCharacterSlot())
	var race := net.GetAccountCharacterSlotDataInteger(slot, net.ACCOUNT_CHARACTER_SLOT_RACE)
	var emp := net.GetEmpireID()
	var hold_handler := _HoldLoadingHandler.new()
	net.SetHandler(hold_handler)
	net.StartingLoadingWarpingPhase(slot, race, 0, emp, 135500, 4900)
	var entered_loading := await _pump_until(func() -> bool:
		return _obs.m_strPhase == "Loading", 8000)
	_check(entered_loading, "mod.net.StartingLoadingWarpingPhase: entered LoadingPhase directly from Select")
	var got_load_ping := await _pump_until(func() -> bool:
		return _obs.count_phase("Loading", "RecvPingPacket") > load_ping_before, ping_wait_ms)
	_check(got_load_ping,
		"recv.loading.ping: real server HEADER_GC_PING handled in LoadingPhase",
		"count=%d" % _obs.count_phase("Loading", "RecvPingPacket"))

	# Finish loading via net.LoadFinishWarpingPlayer + net.StartGame -> GameWindow
	net.SetHandler(stream)
	net.LoadFinishWarpingPlayer(135500, 4900)
	net.StartGame()
	var back_in_game := await _pump_until(func() -> bool:
		var w: Variant = stream.get("curPhaseWindow")
		return _obs.m_strPhase == "Game" and w is Object and (w as Object).get_script() == game.GameWindow, 15000)
	_check(back_in_game,
		"mod.net.LoadFinishWarpingPlayer: finished loading and re-entered GamePhase")
	if not back_in_game:
		return

	# 5e. net.LogOutGame() -> /logout countdown (3s) -> server closes connection -> LoginWindow
	net.LogOutGame()
	var back_to_login := await _pump_until(func() -> bool:
		var w: Variant = stream.get("curPhaseWindow")
		return w is Object and (w as Object).get_script() == introLogin.LoginWindow and net.IsConnect() == 0, 12000)
	_check(back_to_login,
		"mod.net.LogOutGame: /logout timed exit closed connection and returned to LoginWindow")
	await _pump(200)
	await _close_popup(stream)


# ------------------------------------------------------------------------------
# 6. Pre-Seeded Rename Account + Loading PointChange + GuildID + UploadMark/Symbol
#    + ExitApplication (/quit)
#    Covers: recv.select.change_name, recv.loading.player_point_change,
#            mod.net.GetGuildID, mod.net.UploadMark, mod.net.UploadSymbol,
#            mod.net.ExitApplication
# ------------------------------------------------------------------------------
func _test_rename_seeded_and_guild_marks(stream: Object, rename_login: String, password: String) -> void:
	print("-- [6/6] Rename character, loading point clamp, GuildID, UploadMark/Symbol, ExitApplication --")
	if not await _wait_phase(stream, introLogin.LoginWindow, 6000):
		net.Disconnect()
		stream.SetLoginPhase()
		await _wait_phase(stream, introLogin.LoginWindow, 5000)

	var ok_login := await _login_on_window(stream, rename_login, password)
	_check(ok_login, "rename account: logged in to '%s' over PM2V1" % rename_login)
	if not ok_login:
		return
	var at_select := await _wait_phase(stream, introSelect.SelectCharacterWindow, 10000)
	_check(at_select, "rename account: reached SelectCharacterWindow")
	if not at_select:
		return

	# 6a. Rename flagged character -> HEADER_GC_CHANGE_NAME
	var flag := net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_CHANGE_NAME_FLAG)
	_check(flag == 1, "recv.select.change_name: seeded slot 0 has ACCOUNT_CHARACTER_SLOT_CHANGE_NAME_FLAG == 1", "flag=%d" % flag)
	var new_name := "RenamedW2a"
	var chg_before := _obs.count_phase("Select", "__RecvChangeName")
	net.SendChangeNamePacket(0, new_name)
	var got_rename := await _pump_until(func() -> bool:
		return _obs.count_phase("Select", "__RecvChangeName") > chg_before \
			and net.GetAccountCharacterSlotDataString(0, net.ACCOUNT_CHARACTER_SLOT_NAME) == new_name, 8000)
	_check(got_rename,
		"recv.select.change_name: HEADER_GC_CHANGE_NAME updated slot 0 name to '%s'" % new_name,
		"actual='%s'" % net.GetAccountCharacterSlotDataString(0, net.ACCOUNT_CHARACTER_SLOT_NAME))

	# 6b. Enter Game on seeded character with hp=999999 -> LoadingPhase receives HEADER_GC_PLAYER_POINT_CHANGE
	var lpc_before := _obs.count_phase("Loading", "RecvPointChange")
	var sel_win: Object = stream.get("curPhaseWindow")
	await _click(sel_win.CharacterSlots[0])
	await _click(sel_win.btnStart)
	var at_game := await _wait_phase(stream, game.GameWindow, 25000)
	var in_game := await _pump_until(func() -> bool:
		return _obs.m_strPhase == "Game" and net.GetMainActorVID() != 0, 12000)
	_check(at_game and in_game, "rename account: entered GameWindow after rename")
	if not (at_game and in_game):
		return

	_check(_obs.count_phase("Loading", "RecvPointChange") > lpc_before,
		"recv.loading.player_point_change: over-max HP clamped via HEADER_GC_PLAYER_POINT_CHANGE in LoadingPhase",
		"count=%d" % _obs.count_phase("Loading", "RecvPointChange"))

	# 6c. GetGuildID, UploadMark, UploadSymbol against real prodomo mark server
	var got_gid := await _pump_until(func() -> bool:
		return net.GetGuildID() > 0, 6000)
	_check(got_gid, "mod.net.GetGuildID: populated live guild ID (%d)" % net.GetGuildID())

	# Error-path checks first
	_check(net.UploadMark("/tmp/no_such_mark_w2a.png") == net.ERROR_LOAD_MARK,
		"mod.net.UploadMark: nonexistent file returns ERROR_LOAD_MARK")
	_check(net.UploadSymbol("/tmp/no_such_sym_w2a.png") == net.ERROR_LOAD_MARK,
		"mod.net.UploadSymbol: nonexistent file returns ERROR_LOAD_MARK")
	var bad_w_png := _make_tmp_png(32, 12, "badw")
	_check(net.UploadMark(bad_w_png) == net.ERROR_MARK_WIDTH,
		"mod.net.UploadMark: 32x12 image returns ERROR_MARK_WIDTH")

	# Valid 16x12 mark + 64x128 symbol upload to real Rust prodomo mark listener
	var mark_png := _make_tmp_png(16, 12, "mark16x12")
	var sym_png := _make_tmp_png(64, 128, "sym64x128")
	var mark_rc := net.UploadMark(mark_png)
	_check(mark_rc == net.ERROR_NONE or mark_rc == net.ERROR_MARK_CHECK_NEED_RECONNECT,
		"mod.net.UploadMark: valid 16x12 PNG connects to live mark server (rc=%d)" % mark_rc)
	var uploader := CGuildMarkUploader.Instance()
	var downloader := CGuildMarkDownloader.Instance()
	var t0 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t0 < 3000:
		uploader.Process()
		downloader.Process()
		await process_frame
		if uploader.IsCompleteUploading():
			break
	uploader.Disconnect()
	downloader.Disconnect()

	var sym_rc := net.UploadSymbol(sym_png)
	_check(sym_rc == net.ERROR_NONE,
		"mod.net.UploadSymbol: valid 64x128 PNG connects to live mark server (rc=%d)" % sym_rc)
	var t1 := Time.get_ticks_msec()
	while Time.get_ticks_msec() - t1 < 3000:
		uploader.Process()
		await process_frame
		if uploader.IsCompleteUploading():
			break
	uploader.Disconnect()

	# 6d. net.ExitApplication() -> /quit countdown (3s) -> server sends "quit" -> PostQuitMessage(0)
	await _verify_exit_application()


func _test_fallback_exit_application(stream: Object, login_id: String, password: String) -> void:
	print("-- [6/6] Fallback ExitApplication verification --")
	if not await _login_on_window(stream, login_id, password):
		return
	if not await _wait_phase(stream, introSelect.SelectCharacterWindow, 10000):
		return
	var sel_win: Object = stream.get("curPhaseWindow")
	await _click(sel_win.CharacterSlots[0])
	await _click(sel_win.btnStart)
	if not await _wait_phase(stream, game.GameWindow, 25000):
		return
	await _pump_until(func() -> bool: return _obs.m_strPhase == "Game", 10000)
	await _verify_exit_application()


func _verify_exit_application() -> void:
	var saved_quit_cb := CPythonNetworkStream.s_cbPostQuitMessage
	var quit_state := {"called": false, "code": -1}
	CPythonNetworkStream.s_cbPostQuitMessage = func(code: int) -> void:
		quit_state["called"] = true
		quit_state["code"] = code
	net.ExitApplication()
	var got_quit := await _pump_until(func() -> bool:
		return bool(quit_state["called"]), 12000)
	CPythonNetworkStream.s_cbPostQuitMessage = saved_quit_cb
	_check(got_quit and int(quit_state["code"]) == 0,
		"mod.net.ExitApplication: /quit timed exit emitted server 'quit' command -> PostQuitMessage(0)")
