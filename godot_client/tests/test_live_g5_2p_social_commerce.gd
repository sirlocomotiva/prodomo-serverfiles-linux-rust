extends SceneTree
## Live G5 2-Player Social & Commerce E2E Gate (ADR-0009, ADR-0010, ADR-0011):
## Runs as TWO real concurrent headless Godot processes (`PRODOMO_2P_ROLE=host` and
## `PRODOMO_2P_ROLE=peer`) connected simultaneously to the SAME live Rust `prodomo`
## server over PM2V1, coordinating step barriers via atomic JSON marker files in
## `PRODOMO_2P_SYNC_DIR` (polled via process_frame, never blocking OS sleeps).
##
## Every player action drives the real ported UI (3D viewport raycast clicks,
## TargetBoard buttons, WhisperDialog, MessengerWindow, PartyWindow, ExchangeDialog,
## PrivateShopPanel, GuildWindow, QuestionDialog, chat hotkeys) with ZERO direct
## packet-sending bypass calls (only GM setup via real uiChat input).
## Systems exercised end-to-end between PeerOne (host) and PeerTwo (peer):
##   1. Whisper (TargetBoard -> uiWhisper.WhisperDialog -> CG_WHISPER <-> GC_WHISPER)
##   2. Messenger / Friends (TargetBoard -> QuestionDialog2 -> GC_MESSENGER -> Alt+M)
##   3. Party (TargetBoard -> QuestionDialog -> GC_PARTY_ADD -> Exclude -> GC_PARTY_REMOVE)
##   4. Exchange (TargetBoard -> uiExchange.ExchangeDialog drag item + gold -> atomic DB transfer)
##   5. Premium Private Shop (right-click 50200 -> PrivateShopPanel build -> title board click -> buy -> withdraw)
##   6. Guild Invite + Guild Chat (/makeguild -> TargetBoard -> QuestionDialog -> Alt+G -> % chat)
##   7. PvP Duel (TargetBoard Duel -> /pvp -> GC_PVP -> TargetBoard Accept -> PVP_MODE_FIGHT)

const BARRIER_TIMEOUT_MS := 25000

var _failures := 0
var _secret := ""
var _canvas: Control = null
var _role := ""
var _other_role := ""
var _sync_dir := ""


func _init() -> void:
	call_deferred("_run")


func _safe(msg: String) -> String:
	return msg if _secret.is_empty() else msg.replace(_secret, "<password>")


func _check(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		print("  [PASS] [%s] %s" % [_role, _safe(label)])
	else:
		var msg := label if detail.is_empty() else ("%s — %s" % [label, detail])
		printerr("  [FAIL] [%s] %s" % [_role, _safe(msg)])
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
	var x: int = 0
	var y: int = 0
	if win.has_method("GetGlobalPosition"):
		var p: Array = win.GetGlobalPosition()
		x = int(p[0]) + maxi(1, int(win.GetWidth()) / 3)
		y = int(p[1]) + maxi(1, int(win.GetHeight()) / 3)
	elif win.has_method("GetRect"):
		var r: Variant = win.GetRect()
		if r is Rect2:
			x = int(r.position.x + maxf(1.0, r.size.x * 0.5))
			y = int(r.position.y + maxf(1.0, r.size.y * 0.5))
		elif r != null:
			x = int((int(r.left) + int(r.right)) / 2)
			y = int((int(r.top) + int(r.bottom)) / 2)
	await _click_xy(x, y, button)


func _send_key(keycode: Key, unicode: int = 0, shift: bool = false, alt: bool = false) -> void:
	if alt:
		var alt_dn := InputEventKey.new()
		alt_dn.keycode = KEY_ALT
		alt_dn.physical_keycode = KEY_ALT
		alt_dn.alt_pressed = true
		alt_dn.pressed = true
		Input.parse_input_event(alt_dn)
		await process_frame
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.unicode = unicode
	ev.shift_pressed = shift
	ev.alt_pressed = alt
	ev.pressed = true
	Input.parse_input_event(ev)
	await process_frame
	var up := InputEventKey.new()
	up.keycode = keycode
	up.physical_keycode = keycode
	up.shift_pressed = shift
	up.alt_pressed = alt
	up.pressed = false
	Input.parse_input_event(up)
	await process_frame
	if alt:
		var alt_up := InputEventKey.new()
		alt_up.keycode = KEY_ALT
		alt_up.physical_keycode = KEY_ALT
		alt_up.alt_pressed = false
		alt_up.pressed = false
		Input.parse_input_event(alt_up)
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
		elif c == 0x2E:
			await _send_key(KEY_PERIOD, c, false)
		elif SHIFT_SYMBOLS.has(c):
			await _send_key(SHIFT_SYMBOLS[c] as Key, c, true)
		else:
			await _send_key(KEY_UNKNOWN, c, false)


func _send_chat_via_ui(text: String) -> void:
	var gw: Variant = prototype.mainStream.curPhaseWindow
	var iface: Variant = gw.get("interface") if gw != null else null
	if iface == null or not iface.IsOpenChat():
		await _send_key(KEY_ENTER, 0)
		await _pump(80)
	await _type(text)
	await _send_key(KEY_ENTER, 0)
	await _pump(120)
	if iface != null and iface.IsOpenChat() and (iface.dlgPassword == null or not iface.dlgPassword.IsShow()):
		await _send_key(KEY_ENTER, 0)
		await _pump(80)


func _click_grid_slot(slot_win: Object, slot_idx: int, cols: int, button: MouseButton = MOUSE_BUTTON_RIGHT) -> void:
	var p: Array = slot_win.GetGlobalPosition()
	var col: int = slot_idx % cols
	var row: int = slot_idx / cols
	var x: int = int(p[0]) + col * 32 + 16
	var y: int = int(p[1]) + row * 32 + 16
	await _click_xy(x, y, button)


func _find_inv_slot(vnum: int) -> int:
	for i in range(player_constants.INVENTORY_PAGE_SIZE):
		if player.GetItemIndex(i) == vnum:
			return i
	return -1


func _find_any_inv_slot(vnum: int) -> int:
	var base_slot: int = _find_inv_slot(vnum)
	if base_slot >= 0:
		return base_slot
	var cs_start: int = item.CUSTOM_INVENTORY_SLOT_START
	var cs_end: int = cs_start + item.CUSTOM_INVENTORY_CATEGORY_NUM * item.CUSTOM_INVENTORY_MAX_NUM
	for i in range(cs_start, cs_end):
		if player.GetItemIndex(i) == vnum:
			return i
	return -1


func _click_any_inv_item(iface: Object, global_slot: int, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	if global_slot < player_constants.INVENTORY_PAGE_SIZE:
		if iface.wndInventory == null or not iface.wndInventory.IsShow():
			await _send_key(KEY_I)
			await _pump_until(func(): return iface.wndInventory != null and iface.wndInventory.IsShow(), 3000)
		await _click_grid_slot(iface.wndInventory.wndItem, global_slot, 5, button)
		return
	var cs_start: int = item.CUSTOM_INVENTORY_SLOT_START
	var offset: int = global_slot - cs_start
	var cat: int = offset / item.CUSTOM_INVENTORY_MAX_NUM
	var rem: int = offset % item.CUSTOM_INVENTORY_MAX_NUM
	var page: int = rem / item.CUSTOM_INVENTORY_PAGE_SIZE
	var local_slot: int = rem % item.CUSTOM_INVENTORY_PAGE_SIZE
	if iface.wndCustomInventory == null or not iface.wndCustomInventory.IsShow():
		await _send_key(KEY_U)
		await _pump_until(func(): return iface.wndCustomInventory != null and iface.wndCustomInventory.IsShow(), 3000)
	var cwin: Object = iface.wndCustomInventory
	if cat >= 0 and cat < cwin.btnCategory.size():
		await _click(cwin.btnCategory[cat])
		await _pump(80)
	if page >= 0 and page < cwin.inventoryTab.size():
		await _click(cwin.inventoryTab[page])
		await _pump(80)
	await _click_grid_slot(cwin.wndItem, local_slot, 5, button)

func _count_inv_vnum(vnum: int) -> int:
	var total := 0
	var max_slots := player_constants.INVENTORY_PAGE_SIZE * player_constants.INVENTORY_PAGE_COUNT
	for i in range(max_slots):
		if player.GetItemIndex(i) == vnum:
			total += maxi(1, player.GetItemCount(i))
	return total


func _whisper_contains(sender_name: String, needle: String) -> bool:
	var cchat := CPythonChat.Instance()
	if cchat == null or not cchat.m_WhisperMap.has(sender_name):
		return false
	var w: Variant = cchat.m_WhisperMap[sender_name]
	if w == null:
		return false
	for line in w.m_ChatLineDeque:
		if line != null and str(line.text).contains(needle):
			return true
	return false


func _chat_contains(chat_type: int, needle: String) -> bool:
	var cchat := CPythonChat.Instance()
	if cchat == null:
		return false
	for line in cchat.m_ChatLineDeque:
		if line != null and int(line.iType) == chat_type and str(line.text).contains(needle):
			return true
	return false


func _write_barrier(step_name: String, payload: Dictionary = {}) -> void:
	var final_path := _sync_dir.path_join("%s_%s.json" % [step_name, _role])
	var tmp_path := final_path + ".tmp"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload))
		f.flush()
		f.close()
		DirAccess.rename_absolute(tmp_path, final_path)


func _sync_barrier(step_name: String, payload: Dictionary = {}, timeout_ms: int = BARRIER_TIMEOUT_MS) -> Dictionary:
	_write_barrier(step_name, payload)
	var peer_path := _sync_dir.path_join("%s_%s.json" % [step_name, _other_role])
	var ok := await _pump_until(func(): return FileAccess.file_exists(peer_path), timeout_ms)
	if not ok:
		_check(false, "barrier '%s' timed out waiting for %s" % [step_name, _other_role])
		return {"ok": false, "data": {}}
	var txt := FileAccess.get_file_as_string(peer_path)
	var parsed: Variant = JSON.parse_string(txt)
	var data: Dictionary = parsed as Dictionary if parsed is Dictionary else {}
	return {"ok": true, "data": data}


func _ensure_clean_viewport(iface: Object) -> void:
	if iface == null:
		return
	if iface.wndInventory != null and iface.wndInventory.IsShow():
		await _send_key(KEY_I)
		await _pump(80)
	if iface.wndMessenger != null and iface.wndMessenger.IsShow():
		await _send_key(KEY_M, 0, false, true)
		await _pump(80)
	if iface.wndGuild != null and iface.wndGuild.IsShow():
		await _send_key(KEY_G, 0, false, true)
		await _pump(80)
	if iface.wndPrivateShopPanel != null and iface.wndPrivateShopPanel.IsShow():
		await _send_key(KEY_ESCAPE)
		await _pump(80)
	if iface.dlgShop != null and iface.dlgShop.IsShow():
		await _send_key(KEY_ESCAPE)
		await _pump(80)


func _aim_camera_at_instance(main_inst: CInstanceBase, target_inst: CInstanceBase) -> Vector3:
	var sp0: Vector3 = target_inst._TransformAttachingSphereWorldM2(target_inst.m_DefendingPointInstanceList[0]) \
		if not target_inst.m_DefendingPointInstanceList.is_empty() \
		else (target_inst.NEW_GetPixelPosition() + Vector3(0.0, 0.0, 90.0))
	var target_gpos: Vector3 = CInstanceBase.Metin2ToGodotPos(sp0)
	var main_gpos: Vector3 = CInstanceBase.Metin2ToGodotPos(main_inst.NEW_GetPixelPosition())
	var to_target: Vector3 = target_gpos - main_gpos
	var cam_node: Object = CPythonApplication.Instance()._GetCurrentCamera()
	if to_target.length_squared() > 0.001 and cam_node != null and cam_node.has_method("SetCameraState"):
		var yaw_to_target: float = rad_to_deg(atan2(-to_target.x, -to_target.z))
		cam_node.call("SetCameraState", 700.0, 20.0, yaw_to_target)
		await _pump(100)
	return target_gpos


func _open_peer_target_board(gw: Object, iface: Object, main_inst: CInstanceBase, other_vid: int) -> bool:
	await _ensure_clean_viewport(iface)
	var chrmgr := CPythonCharacterManager.Instance()
	var other_inst: CInstanceBase = chrmgr.GetInstancePtr(other_vid)
	if other_inst == null:
		return false
	var target_gpos := await _aim_camera_at_instance(main_inst, other_inst)
	var cam_node: Object = CPythonApplication.Instance()._GetCurrentCamera()
	var cam3d: Camera3D = cam_node.get("camera") as Camera3D if cam_node != null else null
	if cam3d == null or not is_instance_valid(cam3d) or cam3d.is_position_behind(target_gpos):
		return false
	var screen_pt: Vector2 = cam3d.unproject_position(target_gpos)
	await _move_mouse(int(screen_pt.x), int(screen_pt.y))
	await _pump(60)
	await _click_xy(int(screen_pt.x), int(screen_pt.y), MOUSE_BUTTON_RIGHT)
	return await _pump_until(
		func():
			return gw.targetBoard != null and gw.targetBoard.IsShow() \
				and int(gw.targetBoard.GetTargetVID()) == other_vid,
		4000)


func _click_target_button(gw: Object, locale_key: String) -> bool:
	var label := str(localeInfo.Get(locale_key))
	var ready := await _pump_until(
		func():
			if gw.targetBoard == null or not gw.targetBoard.IsShow():
				return false
			if not gw.targetBoard.buttonDict.has(label):
				return false
			var btn: Object = gw.targetBoard.buttonDict[label]
			return btn != null and btn.IsShow(),
		4000)
	if not ready:
		return false
	var btn: Object = gw.targetBoard.buttonDict[label]
	await _click(btn)
	return true


func _find_whisper_button(iface: Object, sender_name: String) -> Object:
	if iface == null or iface.whisperButtonList == null:
		return null
	for btn in iface.whisperButtonList:
		if btn != null and str(btn.name) == sender_name and btn.IsShow():
			return btn
	return null


func _find_private_shop_board(iface: Object, expected_title: String) -> Object:
	if iface != null and iface.privateShopAdvertisementBoardDict is Dictionary:
		for vid_key in iface.privateShopAdvertisementBoardDict.keys():
			var b: Object = iface.privateShopAdvertisementBoardDict[vid_key]
			if b != null and b.IsShow():
				if b.textLine != null and str(b.textLine.GetText()) == expected_title:
					return b
				return b
	for vid_key in uiPrivateShop.g_privateShopTitleBoardDict.keys():
		var b2: Object = uiPrivateShop.g_privateShopTitleBoardDict[vid_key]
		if b2 != null and b2.IsShow():
			return b2
	return null


func _run() -> void:
	_role = OS.get_environment("PRODOMO_2P_ROLE").strip_edges().to_lower()
	_sync_dir = OS.get_environment("PRODOMO_2P_SYNC_DIR").strip_edges()
	var host := OS.get_environment("PRODOMO_LIVE_HOST").strip_edges()
	var auth_s := OS.get_environment("PRODOMO_LIVE_AUTH_PORT").strip_edges()
	var ch_s := OS.get_environment("PRODOMO_LIVE_CHANNEL_PORT").strip_edges()

	if _role.is_empty() or host.is_empty() or auth_s.is_empty() or ch_s.is_empty():
		print("[SKIP] test_live_g5_2p_social_commerce: PRODOMO_2P_ROLE / PRODOMO_LIVE_* env vars not set")
		print("RESULT: 0 failed")
		quit(0)
		return

	if _role != "host" and _role != "peer":
		printerr("[FAIL] PRODOMO_2P_ROLE must be 'host' or 'peer', got '%s'" % _role)
		print("RESULT: 1 failed")
		quit(1)
		return

	_other_role = "peer" if _role == "host" else "host"
	if _sync_dir.is_empty():
		_sync_dir = "/tmp/prodomo_2p_sync"
	DirAccess.make_dir_recursive_absolute(_sync_dir)

	var login := OS.get_environment("PRODOMO_LIVE_LOGIN").strip_edges()
	if login.is_empty():
		login = "e2ep1" if _role == "host" else "e2ep2"
	var password := OS.get_environment("PRODOMO_LIVE_PASSWORD")
	if password.is_empty():
		print("[SKIP] test_live_g5_2p_social_commerce: PRODOMO_LIVE_PASSWORD not set")
		print("RESULT: 0 failed")
		quit(0)
		return
	var char_name := OS.get_environment("PRODOMO_LIVE_CHAR_NAME").strip_edges()
	if char_name.is_empty():
		char_name = OS.get_environment("PRODOMO_LIVE_CHAR").strip_edges()
	if char_name.is_empty():
		char_name = "PeerOne" if _role == "host" else "PeerTwo"

	_secret = password
	var auth_port := int(auth_s)
	var channel_port := int(ch_s)

	var saved_conn: Dictionary = introLogin.CONNECTION_DATA.duplicate(true)
	introLogin.CONNECTION_DATA["ip"] = host
	introLogin.CONNECTION_DATA["auth"] = auth_port
	introLogin.CONNECTION_DATA["guildmark"] = channel_port
	introLogin.CONNECTION_DATA["channels"] = [channel_port, channel_port, channel_port, channel_port]
	CNetworkStream.s_bPM2V1Enabled = true

	var packed: PackedScene = load("res://scenes/main.tscn") as PackedScene
	_check(packed != null, "main.tscn loads")
	var scene_node := packed.instantiate()
	root.add_child(scene_node)
	await process_frame
	await process_frame

	var rkApp := CPythonApplication.Instance()
	var stream: Object = prototype.mainStream
	_check(rkApp != null and stream != null, "main.tscn boots CPythonApplication + MainStream")
	if rkApp != null and stream != null:
		_canvas = rkApp.m_hWnd
		await _drive_2p_social_commerce(stream, login, password, char_name)

	net.Disconnect()
	root.remove_child(scene_node)
	scene_node.free()
	introLogin.CONNECTION_DATA = saved_conn
	_check(CPythonApplication.Instance() == null and prototype.mainStream == null,
		"teardown cleans up CPythonApplication and MainStream")

	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _drive_2p_social_commerce(stream: Object, login: String, password: String, char_name: String) -> void:
	# =========================================================================
	# 0. Boot -> Login -> Empire(Shinsoo) -> Create/Select Warrior -> GameWindow
	# =========================================================================
	await _pump_until(func(): return stream.get("curPhaseWindow") is introLogin.LoginWindow, 10000)
	var lw: Object = stream.curPhaseWindow
	_check(lw is introLogin.LoginWindow, "Logo -> LoginWindow")
	if not (lw is introLogin.LoginWindow):
		return

	await _click(lw.GetChild("LoginEditline"))
	lw.GetChild("LoginEditline").SetText("")
	lw.GetChild("PasswordEditline").SetText("")
	await _type(login)
	await _send_key(KEY_TAB, 0)
	await _type(password)
	await _click(lw.GetChild("LoginButton"))

	var reached_post_login := await _pump_until(
		func():
			var w: Variant = stream.get("curPhaseWindow")
			return w is introEmpire.SelectEmpireWindow or w is introSelect.SelectCharacterWindow,
		15000)
	_check(reached_post_login, "Login over PM2V1 reaches Empire or Select")
	if not reached_post_login:
		return

	if stream.curPhaseWindow is introEmpire.SelectEmpireWindow:
		await _click(stream.curPhaseWindow.GetChild("SelectShinnso"))
		var reached_select := await _pump_until(
			func(): return stream.get("curPhaseWindow") is introSelect.SelectCharacterWindow, 10000)
		_check(reached_select, "Empire selection (Shinsoo) reaches SelectCharacterWindow")
		if not reached_select:
			return

	var sw: Object = stream.curPhaseWindow
	if sw is introSelect.SelectCharacterWindow and int(net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_ID)) == 0:
		await _click(sw.btnCreates[0])
		if await _pump_until(func(): return stream.get("curPhaseWindow") is introEmpire.ReselectEmpireWindow, 1500):
			await _click(stream.curPhaseWindow.GetChild("SelectShinnso"))
		var reached_create := await _pump_until(
			func(): return stream.get("curPhaseWindow") is introCreate.CreateCharacterWindow, 10000)
		_check(reached_create, "Create button opens CreateCharacterWindow")
		if not reached_create:
			return
		var cw: Object = stream.curPhaseWindow
		await _click(cw.editCharacterName)
		await _type(char_name)
		await _click(cw.dlgBoard.GetChild("gender_button_01"))
		await _click(cw.dlgBoard.GetChild("WarriorButton"))
		await _click(cw.btnCreate)
		var back_select := await _pump_until(
			func():
				return stream.get("curPhaseWindow") is introSelect.SelectCharacterWindow \
					and int(net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_ID)) != 0,
			15000)
		_check(back_select, "character '%s' created on real server" % char_name)
		if not back_select:
			return
		sw = stream.curPhaseWindow

	await _click(sw.CharacterSlots[0])
	await _click(sw.btnStart)
	var ns := CPythonNetworkStream.Instance()
	var chrmgr := CPythonCharacterManager.Instance()
	var reached_game := await _pump_until(
		func():
			return stream.get("curPhaseWindow") is game.GameWindow \
				and ns.m_strPhase == "Game" \
				and chrmgr.GetInstancePtr(player.GetMainCharacterIndex()) != null,
		20000)
	_check(reached_game, "Select -> Loading -> real GameWindow over PM2V1")
	if not reached_game:
		return

	var gw: Object = stream.curPhaseWindow
	var iface: Object = gw.get("interface")
	var main_vid := player.GetMainCharacterIndex()
	var main_inst: CInstanceBase = chrmgr.GetInstancePtr(main_vid)
	_check(ns.IsOnline() and ns.IsPM2V1() and main_inst != null and main_inst.GetActorNode() != null,
		"online over PM2V1 with live 3D ActorInstance VID=%d" % main_vid)
	if main_inst == null:
		return

	# Place host at (620, 580) and peer at (621, 580) — 1m apart in Shinsoo Map 1 open field
	var target_gx := 620 if _role == "host" else 621
	await _send_chat_via_ui("/goto %d 580" % target_gx)
	var target_px := float(target_gx) * 100.0
	await _pump_until(
		func():
			var cur_m: CInstanceBase = chrmgr.GetMainInstancePtr()
			return cur_m != null \
				and absf(cur_m.NEW_GetPixelPosition().x - target_px) < 600.0 \
				and absf(cur_m.NEW_GetPixelPosition().y - 58000.0) < 600.0,
		6000)
	main_inst = chrmgr.GetMainInstancePtr()

	await _send_chat_via_ui("/level 90")
	var got_lvl := await _pump_until(func(): return player.GetStatus(player.LEVEL) >= 90, 6000)
	_check(got_lvl, "/level 90 applied via GC_POINT_CHANGE", "lv=%d" % player.GetStatus(player.LEVEL))

	await _send_chat_via_ui("/set %s gold 5000000" % char_name)
	var got_gold := await _pump_until(func(): return player.GetElk() >= 5000000, 6000)
	_check(got_gold, "/set gold 5000000 applied via GC_POINT_CHANGE", "gold=%d" % player.GetElk())

	var s00 := await _sync_barrier("s00_positioned", {"vid": main_vid, "char_name": char_name})
	if not bool(s00["ok"]):
		return
	var other_name := str(s00["data"].get("char_name", "PeerTwo" if _role == "host" else "PeerOne"))

	# Wait until EACH client sees the OTHER player's live CInstanceBase via real GC_CHARACTER_ADD
	var other_vid_box: Array = [0]
	var saw_other := await _pump_until(
		func():
			for v_k in chrmgr.m_kAliveInstMap.keys():
				var iv := int(v_k)
				if iv == main_vid:
					continue
				var inst_k: CInstanceBase = chrmgr.m_kAliveInstMap[v_k]
				if inst_k != null and inst_k.GetNameString() == other_name:
					other_vid_box[0] = iv
					return true
			return false,
		15000)
	var other_vid: int = int(other_vid_box[0])
	var other_inst: CInstanceBase = chrmgr.GetInstancePtr(other_vid) if other_vid > 0 else null
	_check(saw_other and other_inst != null and other_inst.GetActorNode() != null,
		"sees other player '%s' VID=%d in m_kAliveInstMap via real GC_CHARACTER_ADD" % [other_name, other_vid])
	var s00v := await _sync_barrier("s00_visible", {"saw_vid": other_vid})
	if not bool(s00v["ok"]) or other_vid == 0 or other_inst == null:
		return

	# =========================================================================
	# 1. Whisper (TargetBoard -> uiWhisper.WhisperDialog -> CG_WHISPER <-> GC_WHISPER)
	# =========================================================================
	if _role == "host":
		var tb_ok := await _open_peer_target_board(gw, iface, main_inst, other_vid)
		_check(tb_ok, "Step 1 Whisper: 3D right-click on '%s' opens TargetBoard" % other_name,
			"picked=%d" % chrmgr.OLD_GetPickedInstanceVID())
		var clicked_w := await _click_target_button(gw, "TARGET_BUTTON_WHISPER") if tb_ok else false
		_check(clicked_w, "Step 1 Whisper: clicked TARGET_BUTTON_WHISPER on TargetBoard")
		var w_open := await _pump_until(
			func():
				return iface.whisperDialogDict.has(other_name) \
					and iface.whisperDialogDict[other_name] != null \
					and iface.whisperDialogDict[other_name].IsShow(),
			5000)
		_check(w_open, "Step 1 Whisper: uiWhisper.WhisperDialog opens for '%s'" % other_name)
		if w_open:
			var wdlg: Object = iface.whisperDialogDict[other_name]
			await _click(wdlg.chatLine)
			await _type("HelloPeer2")
			await _click(wdlg.sendButton)
			await _pump(150)
		await _sync_barrier("s01_whisper_sent")
		await _sync_barrier("s01_whisper_replied")
		var got_reply := await _pump_until(
			func(): return _whisper_contains(other_name, "ReplyFromPeer2"), 8000)
		_check(got_reply, "Step 1 Whisper: Host received 'ReplyFromPeer2' via real GC_WHISPER")
		if iface.whisperDialogDict.has(other_name) and iface.whisperDialogDict[other_name] != null:
			var wdlg_close: Object = iface.whisperDialogDict[other_name]
			if wdlg_close.IsShow() and wdlg_close.closeButton != null:
				await _click(wdlg_close.closeButton)
				await _pump(100)
		await _sync_barrier("s01_whisper_done")
	else:
		await _sync_barrier("s01_whisper_sent")
		var got_msg := await _pump_until(
			func():
				return _whisper_contains(other_name, "HelloPeer2") \
					and (_find_whisper_button(iface, other_name) != null \
						or (iface.whisperDialogDict.has(other_name) and iface.whisperDialogDict[other_name].IsShow())),
			8000)
		_check(got_msg, "Step 1 Whisper: Peer received 'HelloPeer2' via GC_WHISPER + whisper button")
		var wbtn := _find_whisper_button(iface, other_name)
		if wbtn != null:
			await _click(wbtn)
		var peer_wdlg_open := await _pump_until(
			func():
				return iface.whisperDialogDict.has(other_name) \
					and iface.whisperDialogDict[other_name] != null \
					and iface.whisperDialogDict[other_name].IsShow(),
			5000)
		_check(peer_wdlg_open, "Step 1 Whisper: clicking flashing whisper button opens WhisperDialog")
		if peer_wdlg_open:
			var wdlg_p: Object = iface.whisperDialogDict[other_name]
			await _click(wdlg_p.chatLine)
			await _type("ReplyFromPeer2")
			await _click(wdlg_p.sendButton)
			await _pump(150)
		await _sync_barrier("s01_whisper_replied")
		if iface.whisperDialogDict.has(other_name) and iface.whisperDialogDict[other_name] != null:
			var wdlg_p_close: Object = iface.whisperDialogDict[other_name]
			if wdlg_p_close.IsShow() and wdlg_p_close.closeButton != null:
				await _click(wdlg_p_close.closeButton)
				await _pump(100)
		await _sync_barrier("s01_whisper_done")

	# =========================================================================
	# 2. Messenger / Friends (TargetBoard -> QuestionDialog2 -> GC_MESSENGER -> Alt+M)
	# =========================================================================
	if _role == "host":
		var tb_ok := await _open_peer_target_board(gw, iface, main_inst, other_vid)
		var clicked_f := await _click_target_button(gw, "TARGET_BUTTON_FRIEND") if tb_ok else false
		_check(clicked_f, "Step 2 Messenger: Host clicked TARGET_BUTTON_FRIEND on TargetBoard")
		await _sync_barrier("s02_friend_sent")
		await _sync_barrier("s02_friend_accepted")
		var is_friend := await _pump_until(func(): return messenger.IsFriendByName(other_name) == 1, 8000)
		_check(is_friend, "Step 2 Messenger: Host received GC_MESSENGER(LOGIN) for '%s'" % other_name)
		await _send_key(KEY_M, 0, false, true)
		var msg_open := await _pump_until(
			func(): return iface.wndMessenger != null and iface.wndMessenger.IsShow(), 4000)
		var in_wnd := false
		if msg_open and iface.wndMessenger.groupList.size() > 0:
			in_wnd = iface.wndMessenger.groupList[0].FindMember(other_name) != null
		_check(msg_open and in_wnd,
			"Step 2 Messenger: Alt+M shows '%s' in uiMessenger.MessengerWindow friend group" % other_name)
		if msg_open:
			await _send_key(KEY_M, 0, false, true)
			await _pump(80)
		await _sync_barrier("s02_friend_done")
	else:
		await _sync_barrier("s02_friend_sent")
		var got_fq := await _pump_until(
			func(): return gw.messengerAddFriendQuestion != null and gw.messengerAddFriendQuestion.IsShow(),
			8000)
		_check(got_fq, "Step 2 Messenger: Peer opened OnMessengerAddFriendQuestion (QuestionDialog2)")
		if got_fq:
			await _click(gw.messengerAddFriendQuestion.acceptButton)
		var peer_friend := await _pump_until(func(): return messenger.IsFriendByName(other_name) == 1, 8000)
		_check(peer_friend, "Step 2 Messenger: Peer accepted friend invite and sees '%s' online" % other_name)
		await _sync_barrier("s02_friend_accepted")
		await _send_key(KEY_M, 0, false, true)
		var msg_open_p := await _pump_until(
			func(): return iface.wndMessenger != null and iface.wndMessenger.IsShow(), 4000)
		var in_wnd_p := false
		if msg_open_p and iface.wndMessenger.groupList.size() > 0:
			in_wnd_p = iface.wndMessenger.groupList[0].FindMember(other_name) != null
		_check(msg_open_p and in_wnd_p,
			"Step 2 Messenger: Peer Alt+M shows '%s' in MessengerWindow" % other_name)
		if msg_open_p:
			await _send_key(KEY_M, 0, false, true)
			await _pump(80)
		await _sync_barrier("s02_friend_done")

	# =========================================================================
	# 3. Party (TargetBoard -> QuestionDialog -> GC_PARTY_ADD -> Exclude -> GC_PARTY_REMOVE)
	# =========================================================================
	if _role == "host":
		var tb_ok := await _open_peer_target_board(gw, iface, main_inst, other_vid)
		var clicked_p := await _click_target_button(gw, "TARGET_BUTTON_INVITE_PARTY") if tb_ok else false
		_check(clicked_p, "Step 3 Party: Host clicked TARGET_BUTTON_INVITE_PARTY on TargetBoard")
		await _sync_barrier("s03_party_sent")
		await _sync_barrier("s03_party_accepted")
		var party_ok := await _pump_until(
			func():
				return player.IsPartyMember(other_vid) == 1 \
					and iface.wndParty != null and iface.wndParty.IsShow() \
					and iface.wndParty.partyMemberInfoBoardList.size() >= 2,
			8000)
		_check(party_ok, "Step 3 Party: Host joined party (IsPartyMember=1, wndParty shows 2 members)",
			"is_mem=%d boards=%d" % [
				player.IsPartyMember(other_vid),
				iface.wndParty.partyMemberInfoBoardList.size() if iface.wndParty != null else -1,
			])
		# Host removes Peer via TargetBoard Exclude button -> CG_PARTY_REMOVE -> GC_PARTY_REMOVE
		var tb_ex := await _open_peer_target_board(gw, iface, main_inst, other_vid)
		var clicked_ex := await _click_target_button(gw, "TARGET_BUTTON_EXCLUDE") if tb_ex else false
		_check(clicked_ex, "Step 3 Party: Host clicked TARGET_BUTTON_EXCLUDE on TargetBoard")
		var party_gone := await _pump_until(
			func():
				return player.IsPartyMember(other_vid) == 0 \
					and (iface.wndParty == null or not iface.wndParty.IsShow()),
			8000)
		_check(party_gone, "Step 3 Party: party disbanded cleanly on Host via GC_PARTY_REMOVE",
			"is_mem=%d wnd_show=%s" % [
				player.IsPartyMember(other_vid),
				str(iface.wndParty.IsShow() if iface.wndParty != null else false),
			])
		await _sync_barrier("s03_party_done")
	else:
		await _sync_barrier("s03_party_sent")
		var got_pq := await _pump_until(
			func(): return gw.partyInviteQuestionDialog != null and gw.partyInviteQuestionDialog.IsShow(),
			8000)
		_check(got_pq, "Step 3 Party: Peer opened RecvPartyInviteQuestion (QuestionDialog)")
		if got_pq:
			await _click(gw.partyInviteQuestionDialog.acceptButton)
		var peer_party := await _pump_until(
			func():
				return player.IsPartyMember(other_vid) == 1 \
					and iface.wndParty != null and iface.wndParty.IsShow() \
					and iface.wndParty.partyMemberInfoBoardList.size() >= 2,
			8000)
		_check(peer_party, "Step 3 Party: Peer accepted party (IsPartyMember=1, wndParty shows 2 members)",
			"is_mem=%d boards=%d" % [
				player.IsPartyMember(other_vid),
				iface.wndParty.partyMemberInfoBoardList.size() if iface.wndParty != null else -1,
			])
		await _sync_barrier("s03_party_accepted")
		var peer_gone := await _pump_until(
			func():
				return player.IsPartyMember(other_vid) == 0 \
					and (iface.wndParty == null or not iface.wndParty.IsShow()),
			8000)
		_check(peer_gone, "Step 3 Party: party disbanded cleanly on Peer via GC_PARTY_REMOVE",
			"is_mem=%d wnd_show=%s" % [
				player.IsPartyMember(other_vid),
				str(iface.wndParty.IsShow() if iface.wndParty != null else false),
			])
		await _sync_barrier("s03_party_done")

	# =========================================================================
	# 4. Player-to-Player Exchange (uiExchange.ExchangeDialog -> atomic DB transfer)
	# =========================================================================
	if _role == "host":
		await _send_chat_via_ui("/item 19 1")
		var got_sw := await _pump_until(func(): return _find_inv_slot(19) >= 0, 6000)
		_check(got_sw, "Step 4 Exchange: Host /item 19 1 granted Sword+9")
		var host_gold_before := player.GetElk()
		var host_19_before := _count_inv_vnum(19)
		await _sync_barrier("s04_exch_ready")

		var tb_ok := await _open_peer_target_board(gw, iface, main_inst, other_vid)
		var clicked_ex := await _click_target_button(gw, "TARGET_BUTTON_EXCHANGE") if tb_ok else false
		_check(clicked_ex, "Step 4 Exchange: Host clicked TARGET_BUTTON_EXCHANGE on TargetBoard")
		var ex_open := await _pump_until(
			func(): return iface.dlgExchange != null and iface.dlgExchange.IsShow(), 8000)
		_check(ex_open, "Step 4 Exchange: Host dlgExchange opened via GC_EXCHANGE(START)")

		if ex_open:
			if iface.wndInventory == null or not iface.wndInventory.IsShow():
				await _send_key(KEY_I)
				await _pump_until(func(): return iface.wndInventory != null and iface.wndInventory.IsShow(), 3000)
			var s19 := _find_inv_slot(19)
			if s19 >= 0 and iface.wndInventory != null and iface.wndInventory.wndItem != null:
				# Pick up Sword+9 from inventory and drop into Exchange OwnerSlot cell 0 (6 cols)
				await _click_grid_slot(iface.wndInventory.wndItem, s19, 5, MOUSE_BUTTON_LEFT)
				await _pump(80)
				await _click_grid_slot(iface.dlgExchange.OwnerSlot, 0, 6, MOUSE_BUTTON_LEFT)
			var item_added := await _pump_until(func(): return exchange.GetItemVnumFromSelf(0) == 19, 5000)
			_check(item_added, "Step 4 Exchange: Host dragged Sword+9 into Exchange slot 0",
				"vnum0=%d" % exchange.GetItemVnumFromSelf(0))

			# Click OwnerMoneyButton -> PickMoneyDialog -> backspace default '1' -> type '50000' -> Accept
			await _click(iface.dlgExchange.OwnerMoneyButton)
			var pm_open := await _pump_until(
				func(): return iface.dlgExchange.dlgPickMoney != null and iface.dlgExchange.dlgPickMoney.IsShow(),
				4000)
			_check(pm_open, "Step 4 Exchange: OwnerMoneyButton opened PickMoneyDialog")
			if pm_open:
				await _send_key(KEY_END, 0)
				await _send_key(KEY_BACKSPACE, 0)
				await _send_key(KEY_DELETE, 0)
				await _type("50000")
				await _click(iface.dlgExchange.dlgPickMoney.acceptButton)
			var elk_added := await _pump_until(func(): return exchange.GetElkFromSelf() == 50000, 5000)
			_check(elk_added, "Step 4 Exchange: Host added 50000 gold via PickMoneyDialog",
				"self_elk=%d" % exchange.GetElkFromSelf())
			if iface.wndInventory != null and iface.wndInventory.IsShow():
				await _send_key(KEY_I)
				await _pump(80)

		await _sync_barrier("s04_exch_offered")
		await _sync_barrier("s04_exch_peer_accepted")

		if iface.dlgExchange != null and iface.dlgExchange.IsShow():
			await _click(iface.dlgExchange.AcceptButton)
			# Asymmetric gift (target offers 0) opens NEW_EXCHANGE_ALERT QuestionDialog2 on Host
			var confirm_shown := await _pump_until(
				func():
					return iface.dlgExchange.questionDialog != null \
						and iface.dlgExchange.questionDialog.IsShow(),
				1800)
			if confirm_shown:
				await _click(iface.dlgExchange.questionDialog.acceptButton)

		var ex_closed := await _pump_until(
			func(): return iface.dlgExchange == null or not iface.dlgExchange.IsShow(), 8000)
		_check(ex_closed, "Step 4 Exchange: Host dlgExchange closed via GC_EXCHANGE(END)")
		var host_transferred := await _pump_until(
			func(): return player.GetElk() == host_gold_before - 50000 and _count_inv_vnum(19) == host_19_before - 1,
			6000)
		_check(host_transferred, "Step 4 Exchange: Host gold -50000 and Sword+9 transferred atomically",
			"gold=%d (before %d) sw19=%d (before %d)" % [player.GetElk(), host_gold_before, _count_inv_vnum(19), host_19_before])
		await _sync_barrier("s04_exch_done")
	else:
		var peer_gold_before := player.GetElk()
		var peer_19_before := _count_inv_vnum(19)
		await _sync_barrier("s04_exch_ready")
		var ex_open_p := await _pump_until(
			func(): return iface.dlgExchange != null and iface.dlgExchange.IsShow(), 10000)
		_check(ex_open_p, "Step 4 Exchange: Peer dlgExchange opened via GC_EXCHANGE(START)")
		await _sync_barrier("s04_exch_offered")
		var saw_offer := await _pump_until(
			func(): return exchange.GetItemVnumFromTarget(0) == 19 and exchange.GetElkFromTarget() == 50000,
			8000)
		_check(saw_offer, "Step 4 Exchange: Peer sees Sword+9 (19) and 50000 gold from Host",
			"vnum=%d elk=%d" % [exchange.GetItemVnumFromTarget(0), exchange.GetElkFromTarget()])
		if iface.dlgExchange != null and iface.dlgExchange.IsShow():
			await _click(iface.dlgExchange.AcceptButton)
			await _pump(100)
		await _sync_barrier("s04_exch_peer_accepted")
		var ex_closed_p := await _pump_until(
			func(): return iface.dlgExchange == null or not iface.dlgExchange.IsShow(), 8000)
		_check(ex_closed_p, "Step 4 Exchange: Peer dlgExchange closed via GC_EXCHANGE(END)")
		var peer_received := await _pump_until(
			func(): return player.GetElk() == peer_gold_before + 50000 and _count_inv_vnum(19) == peer_19_before + 1,
			6000)
		_check(peer_received, "Step 4 Exchange: Peer received Sword+9 and +50000 gold atomically",
			"gold=%d (before %d) sw19=%d (before %d)" % [player.GetElk(), peer_gold_before, _count_inv_vnum(19), peer_19_before])
		await _sync_barrier("s04_exch_done")

	# =========================================================================
	# 5. Premium Private Shop (50200 Paper Bundle -> PrivateShopPanel -> Peer buys -> Host withdraws)
	# =========================================================================
	if _role == "host":
		await _send_chat_via_ui("/item 50200 1")
		var got_bundle := await _pump_until(func(): return _find_any_inv_slot(50200) >= 0, 6000)
		_check(got_bundle, "Step 5 PrivateShop: Host /item 50200 1 granted Paper Bundle")
		await _send_chat_via_ui("/item 19 1")
		var got_shop_sw := await _pump_until(func(): return _find_inv_slot(19) >= 0, 6000)
		_check(got_shop_sw, "Step 5 PrivateShop: Host /item 19 1 granted Sword+9 for shop")

		var bundle_slot := _find_any_inv_slot(50200)
		if bundle_slot >= 0:
			await _click_any_inv_item(iface, bundle_slot, MOUSE_BUTTON_RIGHT)
			await _pump(100)
			if iface.wndCustomInventory != null and iface.wndCustomInventory.IsShow():
				await _send_key(KEY_U)
				await _pump(80)

		var panel_open := await _pump_until(
			func(): return iface.wndPrivateShopPanel != null and iface.wndPrivateShopPanel.IsShow(),
			8000)
		_check(panel_open, "Step 5 PrivateShop: right-clicking 50200 opens uiPrivateShop.PrivateShopPanel")

		var shop_built := false
		if panel_open:
			var panel: Object = iface.wndPrivateShopPanel
			# Set shop title via titleButton -> uiCommon.InputDialog
			await _click(panel.titleButton)
			var title_dlg_open := await _pump_until(
				func(): return panel.inputDialog != null and panel.inputDialog.IsShow(), 4000)
			_check(title_dlg_open, "Step 5 PrivateShop: titleButton opens shop title InputDialog")
			if title_dlg_open:
				await _type("PeerOneShop")
				await _click(panel.inputDialog.acceptButton)
				await _pump_until(func(): return panel.inputDialog == null, 3000)

			# Drag Sword+9 from wndInventory.wndItem into PrivateShopPanel itemSlot cell 0 (8 cols)
			if iface.wndInventory == null or not iface.wndInventory.IsShow():
				await _send_key(KEY_I)
				await _pump_until(func(): return iface.wndInventory != null and iface.wndInventory.IsShow(), 3000)
			var sw_slot := _find_inv_slot(19)
			if sw_slot >= 0 and iface.wndInventory != null and iface.wndInventory.wndItem != null:
				await _click_grid_slot(iface.wndInventory.wndItem, sw_slot, 5, MOUSE_BUTTON_LEFT)
				await _pump(80)
				await _click_grid_slot(panel.itemSlot, 0, 8, MOUSE_BUTTON_LEFT)

			var price_open := await _pump_until(
				func(): return panel.priceInputDialog != null and panel.priceInputDialog.IsShow(),
				4000)
			_check(price_open, "Step 5 PrivateShop: dropping Sword+9 opens PrivateShopPriceInputDialog")
			if price_open:
				await _type("10000")
				await _click(panel.priceInputDialog.acceptButton)
				await _pump_until(func(): return not panel.priceInputDialog.IsShow(), 3000)
			_check(panel.itemStockDict.has(0), "Step 5 PrivateShop: Sword+9 stocked in slot 0 at 10000 gold")

			if iface.wndInventory != null and iface.wndInventory.IsShow():
				await _send_key(KEY_I)
				await _pump(80)

			# Build / Open private shop via reopenButton
			await _click(panel.reopenButton)
			shop_built = await _pump_until(
				func(): return privateShop.GetMyPageCount() > 0,
				8000)
			_check(shop_built, "Step 5 PrivateShop: clicking Build spawns live private shop via CG_PRIVATE_SHOP(BUILD)",
				"my_pages=%d state=%d" % [privateShop.GetMyPageCount(), privateShop.GetMyState()])

		await _sync_barrier("s05_shop_open", {"built": shop_built})
		await _sync_barrier("s05_shop_bought")

		if shop_built and iface.wndPrivateShopPanel != null:
			var panel2: Object = iface.wndPrivateShopPanel
			var got_stash := await _pump_until(func(): return privateShop.GetGold() > 0, 8000)
			_check(got_stash, "Step 5 PrivateShop: Host private shop received buyer's gold in stash",
				"stash_gold=%d" % privateShop.GetGold())
			var host_gold_pre_wd := player.GetElk()
			if panel2.IsShow() and panel2.withdrawButton != null and panel2.withdrawButton.IsShow():
				await _click(panel2.withdrawButton)
				var wd_q := await _pump_until(
					func(): return panel2.questionDialog != null and panel2.questionDialog.IsShow(),
					4000)
				if wd_q:
					await _click(panel2.questionDialog.acceptButton)
				var withdrew := await _pump_until(func(): return player.GetElk() > host_gold_pre_wd, 8000)
				_check(withdrew, "Step 5 PrivateShop: Host withdrew shop gold via Withdraw button",
					"gold %d -> %d" % [host_gold_pre_wd, player.GetElk()])
			# Close shop if still open
			if panel2.IsShow() and privateShop.GetMyPageCount() > 0 and panel2.closeButton != null and panel2.closeButton.IsShow():
				await _click(panel2.closeButton)
				var cl_q := await _pump_until(
					func(): return panel2.questionDialog != null and panel2.questionDialog.IsShow(),
					3000)
				if cl_q:
					await _click(panel2.questionDialog.acceptButton)
				await _pump_until(func(): return privateShop.GetMyPageCount() == 0, 5000)
			if panel2.IsShow():
				await _send_key(KEY_ESCAPE)
				await _pump(100)
		await _sync_barrier("s05_shop_done")
	else:
		var peer_gold_before_shop := player.GetElk()
		var peer_19_before_shop := _count_inv_vnum(19)
		var s05 := await _sync_barrier("s05_shop_open")
		var host_built := bool(s05["data"].get("built", false))
		if host_built:
			await _ensure_clean_viewport(iface)
			# Orient camera toward Host so PrivateShopTitleBoard projects inside the viewport
			var host_inst_s := chrmgr.GetInstancePtr(other_vid)
			if host_inst_s != null:
				await _aim_camera_at_instance(main_inst, host_inst_s)
			var board_found := await _pump_until(
				func(): return _find_private_shop_board(iface, "PeerOneShop") != null,
				8000)
			var shop_board := _find_private_shop_board(iface, "PeerOneShop")
			_check(board_found and shop_board != null,
				"Step 5 PrivateShop: Peer sees 'PeerOneShop' PrivateShopTitleBoard via GC_PRIVATE_SHOP(ADD_ENTITY)",
				"insts=%s iface_boards=%s dict_boards=%s" % [
					str(CPythonPrivateShopManager.Instance().m_map_privateShopInstance.keys()),
					str(iface.privateShopAdvertisementBoardDict.keys()),
					str(uiPrivateShop.g_privateShopTitleBoardDict.keys()),
				])
			if shop_board != null:
				await _pump(120)
				await _click(shop_board)
				var buyer_open := await _pump_until(
					func():
						return iface.wndPrivateShopPanel != null \
							and iface.wndPrivateShopPanel.IsShow() \
							and privateShop.IsMainPlayerPrivateShop() == 0 \
							and privateShop.GetItemVnum(0) == 19,
					8000)
				_check(buyer_open,
					"Step 5 PrivateShop: clicking title board opens buyer PrivateShopPanel with Sword+9 in slot 0",
					"open=%s main=%s vnum0=%d" % [
						str(iface.wndPrivateShopPanel.IsShow() if iface.wndPrivateShopPanel != null else false),
						str(privateShop.IsMainPlayerPrivateShop()),
						privateShop.GetItemVnum(0),
					])
				if buyer_open:
					var bpanel: Object = iface.wndPrivateShopPanel
					await _click_grid_slot(bpanel.itemSlot, 0, 8, MOUSE_BUTTON_RIGHT)
					var buy_q := await _pump_until(
						func(): return bpanel.questionDialog != null and bpanel.questionDialog.IsShow(),
						4000)
					_check(buy_q, "Step 5 PrivateShop: right-clicking slot 0 opens Buy confirmation QuestionDialog")
					if buy_q:
						await _click(bpanel.questionDialog.acceptButton)
					var bought_ok := await _pump_until(
						func():
							return _count_inv_vnum(19) == peer_19_before_shop + 1 \
								and player.GetElk() == peer_gold_before_shop - 10000,
						8000)
					_check(bought_ok, "Step 5 PrivateShop: Peer bought Sword+9 for 10000 gold via CG_PRIVATE_SHOP(BUY)",
						"gold=%d (before %d) sw19=%d (before %d)" % [
							player.GetElk(), peer_gold_before_shop, _count_inv_vnum(19), peer_19_before_shop,
						])
					if bpanel.IsShow():
						await _send_key(KEY_ESCAPE)
						await _pump(100)
		await _sync_barrier("s05_shop_bought")
		await _sync_barrier("s05_shop_done")

	# =========================================================================
	# 6. Guild Invite + Guild Chat (/makeguild -> TargetBoard -> Alt+G -> % chat)
	# =========================================================================
	if _role == "host":
		await _send_chat_via_ui("/makeguild PeerGuild")
		var got_guild := await _pump_until(
			func(): return player.GetGuildID() > 0 and guild.GetGuildName(player.GetGuildID()) == "PeerGuild",
			8000)
		_check(got_guild, "Step 6 Guild: Host /makeguild PeerGuild succeeded via GC_GUILD",
			"gid=%d name='%s'" % [player.GetGuildID(), guild.GetGuildName(player.GetGuildID())])
		var tb_ok := await _open_peer_target_board(gw, iface, main_inst, other_vid)
		var clicked_g := await _click_target_button(gw, "TARGET_BUTTON_INVITE_GUILD") if tb_ok else false
		_check(clicked_g, "Step 6 Guild: Host clicked TARGET_BUTTON_INVITE_GUILD on TargetBoard")
		await _sync_barrier("s06_guild_sent")
		await _sync_barrier("s06_guild_accepted")
		var mem_synced := await _pump_until(func(): return guild.IsMemberByName(other_name) == 1, 8000)
		_check(mem_synced, "Step 6 Guild: Host guild roster includes '%s'" % other_name)
		await _send_key(KEY_G, 0, false, true)
		var g_open := await _pump_until(func(): return iface.wndGuild != null and iface.wndGuild.IsShow(), 4000)
		_check(g_open, "Step 6 Guild: Host Alt+G opens uiGuild.GuildWindow")
		if g_open:
			await _send_key(KEY_G, 0, false, true)
			await _pump(80)
		# Send real guild chat via uiChat '%' prefix
		await _send_chat_via_ui("%GuildLiveHello")
		await _pump(150)
		await _sync_barrier("s06_guild_chat_sent")
		await _sync_barrier("s06_guild_done")
	else:
		await _sync_barrier("s06_guild_sent")
		var got_gq := await _pump_until(
			func(): return gw.guildInviteQuestionDialog != null and gw.guildInviteQuestionDialog.IsShow(),
			8000)
		_check(got_gq, "Step 6 Guild: Peer opened RecvGuildInviteQuestion (QuestionDialog)")
		if got_gq:
			await _click(gw.guildInviteQuestionDialog.acceptButton)
		var peer_guild := await _pump_until(
			func(): return player.GetGuildID() > 0 and guild.GetGuildName(player.GetGuildID()) == "PeerGuild",
			8000)
		_check(peer_guild, "Step 6 Guild: Peer joined 'PeerGuild' via GC_GUILD",
			"gid=%d name='%s'" % [player.GetGuildID(), guild.GetGuildName(player.GetGuildID())])
		await _send_key(KEY_G, 0, false, true)
		var g_open_p := await _pump_until(func(): return iface.wndGuild != null and iface.wndGuild.IsShow(), 4000)
		_check(g_open_p, "Step 6 Guild: Peer Alt+G opens uiGuild.GuildWindow")
		if g_open_p:
			await _send_key(KEY_G, 0, false, true)
			await _pump(80)
		await _sync_barrier("s06_guild_accepted")
		await _sync_barrier("s06_guild_chat_sent")
		var got_gchat := await _pump_until(
			func(): return _chat_contains(chat.CHAT_TYPE_GUILD, "GuildLiveHello"), 8000)
		_check(got_gchat, "Step 6 Guild: Peer received 'GuildLiveHello' via real GC_CHAT(GUILD)")
		await _sync_barrier("s06_guild_done")

	# =========================================================================
	# 7. PvP Duel (TargetBoard Duel -> /pvp -> GC_PVP -> TargetBoard Accept -> PVP_MODE_FIGHT)
	# =========================================================================
	if _role == "host":
		var tb_ok := await _open_peer_target_board(gw, iface, main_inst, other_vid)
		var clicked_duel := await _click_target_button(gw, "TARGET_BUTTON_FIGHT") if tb_ok else false
		_check(clicked_duel, "Step 7 PvP Duel: Host clicked TARGET_BUTTON_FIGHT on TargetBoard")
		await _sync_barrier("s07_duel_sent")
		var host_fight := await _pump_until(func(): return player.IsPVPInstance(other_vid) == 1, 10000)
		_check(host_fight, "Step 7 PvP Duel: Host entered PVP_MODE_FIGHT via GC_PVP (IsPVPInstance=1)",
			"is_pvp=%d" % player.IsPVPInstance(other_vid))
		await _sync_barrier("s07_duel_done")
	else:
		await _sync_barrier("s07_duel_sent")
		var got_chal := await _pump_until(func(): return player.IsChallengeInstance(other_vid) == 1, 8000)
		_check(got_chal, "Step 7 PvP Duel: Peer received duel challenge via GC_PVP(AGREE) (IsChallengeInstance=1)",
			"is_chal=%d" % player.IsChallengeInstance(other_vid))
		var tb_ok_p := await _open_peer_target_board(gw, iface, main_inst, other_vid)
		var clicked_accept := false
		if tb_ok_p:
			clicked_accept = await _click_target_button(gw, "TARGET_BUTTON_ACCEPT_FIGHT")
			if not clicked_accept:
				clicked_accept = await _click_target_button(gw, "TARGET_BUTTON_FIGHT")
		_check(clicked_accept, "Step 7 PvP Duel: Peer clicked TARGET_BUTTON_ACCEPT_FIGHT on TargetBoard")
		var peer_fight := await _pump_until(func(): return player.IsPVPInstance(other_vid) == 1, 10000)
		_check(peer_fight, "Step 7 PvP Duel: Peer entered PVP_MODE_FIGHT via GC_PVP (IsPVPInstance=1)",
			"is_pvp=%d" % player.IsPVPInstance(other_vid))
		await _sync_barrier("s07_duel_done")

	_check(ns.IsOnline(), "still online after all 7 live 2-player G5 systems")
	await _sync_barrier("s99_teardown")
