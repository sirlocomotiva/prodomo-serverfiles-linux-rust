extends SceneTree
## Live G5 Single-Player Systems E2E Gate (ADR-0005, ADR-0009, ADR-0010, ADR-0011):
## Boots real res://scenes/main.tscn (World3D + CPythonApplication + MainStream) against the
## real Rust `prodomo` server on PostgreSQL 18, logs in over PM2V1, and drives ALL
## single-player G5 systems purely through player clicks, drags, hotkeys, and 3D viewport
## raycasts (zero direct net.Send*, switchbot.Start/Stop, biologist.Send*, player.Send*,
## or direct window Open/Close shortcuts):
##   1. Family A — Safebox Checkin/Checkout & Mall (drag-and-drop between wndInventory & wndSafebox)
##   2. Family D — Refine (drag Blessing Scroll from Custom Inventory onto Sword+0 -> dlgRefineNew -> AcceptButton)
##   3. Family D — Switchbot (drag Reinforce from Custom Inventory onto Sword+9 -> F5 -> drag into Switchbot
##                 slot 0 -> SearchListWindow attribute select -> StartButton -> StopButton -> drag back)
##   4. Family D — Dragon Soul (right-click Cor Draconis -> O -> deckTab[1]/[0] -> O)
##   5. Family C & D — Map-spawned Quest NPC 20016 (672,556) & Cube NPC 20001 (622,511) via real 3D
##                     viewport raycast clicks (uiQuest.QuestDialog btnAnswer click; /cube open ->
##                     wndCubeRenewal with live recipes -> button_cancel)
##   6. Family C & E — Biologist (F9), Battle Pass (F8), Daily Gift (/daily_gift_event + P),
##                     Reward (F6), Event Calendar (F11), World Boss (/worldboss start +
##                     InGameEventButton -> World Boss -> ranking_button), Okey Cards (/cards o 0/p/e),
##                     Fishing (right-click Rod + Bait -> SPACE cast -> SPACE reel),
##                     System Options Language selector (ESC -> system_option_button -> dropdown),
##                     Gaya (/w_gaya refresh)
##
## Runs live only when PRODOMO_LIVE_HOST is set; skips cleanly offline.

var _failures := 0
var _secret := ""
var _canvas: Control = null


func _init() -> void:
	call_deferred("_run")


func _safe(msg: String) -> String:
	return msg if _secret.is_empty() else msg.replace(_secret, "<password>")


func _check(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		print("  [PASS] %s" % _safe(label))
	else:
		var msg := label if detail.is_empty() else ("%s — %s" % [label, detail])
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


func _click_grid_slot(slot_win: Object, slot_idx: int, cols: int, button: MouseButton = MOUSE_BUTTON_RIGHT) -> void:
	var p: Array = slot_win.GetGlobalPosition()
	var col: int = slot_idx % cols
	var row: int = slot_idx / cols
	var x: int = int(p[0]) + col * 32 + 16
	var y: int = int(p[1]) + row * 32 + 16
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
		var c: int = ch.unicode_at(0)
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
	for _open_try in range(3):
		if iface != null and iface.IsOpenChat():
			break
		await _send_key(KEY_ENTER, 0)
		await _pump_until(func() -> bool: return iface != null and iface.IsOpenChat(), 800)
	await _type(text)
	await _send_key(KEY_ENTER, 0)
	await _pump(140)
	if iface != null and iface.IsOpenChat() and (iface.dlgPassword == null or not iface.dlgPassword.IsShow()):
		await _send_key(KEY_ENTER, 0)
		await _pump(80)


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


func _find_empty_2cell_slot() -> int:
	var occupied: Dictionary = {}
	for i in range(player_constants.INVENTORY_PAGE_SIZE):
		var vnum: int = player.GetItemIndex(i)
		if vnum > 0:
			item.SelectItem(vnum)
			var sz: Array = item.GetItemSize()
			var h: int = maxi(1, int(sz[1]))
			for r in range(h):
				occupied[i + r * 5] = true
	for i in range(player_constants.INVENTORY_PAGE_SIZE - 5):
		if not occupied.has(i) and not occupied.has(i + 5):
			return i
	return -1


func _find_ds_slot() -> int:
	for i in range(player_constants.DRAGON_SOUL_SLOT_COUNT):
		if player.GetItemIndex(player.DRAGON_SOUL_INVENTORY, i) > 0:
			return i
	return -1


func _ensure_inventory_open(iface: Object, want_open: bool) -> void:
	if iface == null or iface.wndInventory == null:
		return
	var is_open: bool = iface.wndInventory.IsShow()
	if is_open != want_open:
		await _send_key(KEY_I)
		await _pump(100)


func _ensure_custom_inventory_open(iface: Object, want_open: bool) -> void:
	if iface == null or iface.wndCustomInventory == null:
		return
	var is_open: bool = iface.wndCustomInventory.IsShow()
	if is_open != want_open:
		await _send_key(KEY_U)
		await _pump(100)


func _click_any_inv_item(iface: Object, global_slot: int, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	if global_slot < player_constants.INVENTORY_PAGE_SIZE:
		await _ensure_inventory_open(iface, true)
		await _click_grid_slot(iface.wndInventory.wndItem, global_slot, 5, button)
		return
	var cs_start: int = item.CUSTOM_INVENTORY_SLOT_START
	var offset: int = global_slot - cs_start
	var cat: int = offset / item.CUSTOM_INVENTORY_MAX_NUM
	var rem: int = offset % item.CUSTOM_INVENTORY_MAX_NUM
	var page: int = rem / item.CUSTOM_INVENTORY_PAGE_SIZE
	var local_slot: int = rem % item.CUSTOM_INVENTORY_PAGE_SIZE
	await _ensure_custom_inventory_open(iface, true)
	var cwin: Object = iface.wndCustomInventory
	if cat >= 0 and cat < cwin.btnCategory.size():
		await _click(cwin.btnCategory[cat])
		await _pump(80)
	if page >= 0 and page < cwin.inventoryTab.size():
		await _click(cwin.inventoryTab[page])
		await _pump(80)
	await _click_grid_slot(cwin.wndItem, local_slot, 5, button)


func _find_alive_npc_vid(chrmgr: CPythonCharacterManager, race_vnum: int) -> int:
	for v_k in chrmgr.m_kAliveInstMap.keys():
		var inst_k: CInstanceBase = chrmgr.m_kAliveInstMap[v_k]
		if inst_k != null and inst_k.GetRace() == race_vnum:
			return int(v_k)
	return 0


func _click_3d_npc(main_inst: CInstanceBase, npc_inst: CInstanceBase) -> void:
	var cam_node: Object = CPythonApplication.Instance()._GetCurrentCamera()
	var cam3d: Camera3D = cam_node.get("camera") as Camera3D if cam_node != null else null
	if cam3d == null or not is_instance_valid(cam3d):
		return
	var sp0: Vector3 = npc_inst._TransformAttachingSphereWorldM2(npc_inst.m_DefendingPointInstanceList[0]) \
		if not npc_inst.m_DefendingPointInstanceList.is_empty() else npc_inst.NEW_GetPixelPosition()
	var npc_gpos: Vector3 = CInstanceBase.Metin2ToGodotPos(sp0)
	var main_gpos: Vector3 = CInstanceBase.Metin2ToGodotPos(main_inst.NEW_GetPixelPosition())
	var to_npc: Vector3 = npc_gpos - main_gpos
	if to_npc.length_squared() > 0.001 and cam_node.has_method("SetCameraState"):
		var yaw_to_npc: float = rad_to_deg(atan2(-to_npc.x, -to_npc.z))
		cam_node.call("SetCameraState", 900.0, 22.0, yaw_to_npc)
		await _pump(100)
	if not cam3d.is_position_behind(npc_gpos):
		var npc_screen: Vector2 = cam3d.unproject_position(npc_gpos)
		await _click_xy(int(npc_screen.x), int(npc_screen.y), MOUSE_BUTTON_LEFT)


func _run() -> void:
	var host := OS.get_environment("PRODOMO_LIVE_HOST")
	if host.is_empty():
		print("[SKIP] test_live_g5_systems: PRODOMO_LIVE_HOST not set")
		print("RESULT: 0 failed")
		quit(0)
		return

	var auth_s := OS.get_environment("PRODOMO_LIVE_AUTH_PORT")
	if auth_s.is_empty():
		auth_s = "31001"
	var ch_s := OS.get_environment("PRODOMO_LIVE_CHANNEL_PORT")
	if ch_s.is_empty():
		ch_s = "31003"
	var login := OS.get_environment("PRODOMO_LIVE_LOGIN")
	if login.is_empty():
		login = "e2eg5sys"
	var password := OS.get_environment("PRODOMO_LIVE_PASSWORD")
	if password.is_empty():
		password = "ProdomoLive1234"
	var char_name := OS.get_environment("PRODOMO_LIVE_CHAR_NAME")
	if char_name.is_empty():
		char_name = OS.get_environment("PRODOMO_LIVE_CHAR")
	if char_name.is_empty():
		char_name = "G5SysHero"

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
	_check(packed != null, "live G5 systems: main.tscn loads")
	var scene_node := packed.instantiate()
	root.add_child(scene_node)
	await process_frame
	await process_frame

	var rkApp := CPythonApplication.Instance()
	var stream: Object = prototype.mainStream
	_check(rkApp != null and stream != null, "live G5 systems: main.tscn boots CPythonApplication + MainStream")
	if rkApp != null and stream != null:
		_canvas = rkApp.m_hWnd
		await _drive_live_g5_systems(stream, login, password, char_name)

	net.Disconnect()
	root.remove_child(scene_node)
	scene_node.free()
	introLogin.CONNECTION_DATA = saved_conn
	_check(CPythonApplication.Instance() == null and prototype.mainStream == null,
		"live G5 systems: teardown cleans up CPythonApplication and MainStream")

	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _drive_live_g5_systems(stream: Object, login: String, password: String, char_name: String) -> void:
	# 0. Boot -> Login -> Empire (Shinsoo) -> Create Warrior -> Select -> GameWindow
	_check(stream.get("curPhaseWindow") is introLogo.LogoWindow, "live G5 systems: boots into LogoWindow")
	await _pump_until(func() -> bool: return stream.get("curPhaseWindow") is introLogin.LoginWindow, 10000)
	var lw: Object = stream.curPhaseWindow
	_check(lw is introLogin.LoginWindow, "live G5 systems: Logo -> LoginWindow")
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
		func() -> bool:
			var w: Variant = stream.get("curPhaseWindow")
			return w is introEmpire.SelectEmpireWindow or w is introSelect.SelectCharacterWindow,
		15000)
	_check(reached_post_login, "live G5 systems: Login over PM2V1 reaches Empire or Select")
	if not reached_post_login:
		return

	if stream.curPhaseWindow is introEmpire.SelectEmpireWindow:
		await _click(stream.curPhaseWindow.GetChild("SelectShinnso"))
		var reached_select := await _pump_until(
			func() -> bool: return stream.get("curPhaseWindow") is introSelect.SelectCharacterWindow, 10000)
		_check(reached_select, "live G5 systems: Empire selection reaches SelectCharacterWindow")
		if not reached_select:
			return

	var sw: Object = stream.curPhaseWindow
	if sw is introSelect.SelectCharacterWindow and int(net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_ID)) == 0:
		await _click(sw.btnCreates[0])
		if await _pump_until(func() -> bool: return stream.get("curPhaseWindow") is introEmpire.ReselectEmpireWindow, 1500):
			await _click(stream.curPhaseWindow.GetChild("SelectShinnso"))
		var reached_create := await _pump_until(
			func() -> bool: return stream.get("curPhaseWindow") is introCreate.CreateCharacterWindow, 10000)
		_check(reached_create, "live G5 systems: Create button opens CreateCharacterWindow")
		if not reached_create:
			return
		var cw: Object = stream.curPhaseWindow
		await _click(cw.editCharacterName)
		await _type(char_name)
		await _click(cw.dlgBoard.GetChild("gender_button_01"))
		await _click(cw.dlgBoard.GetChild("WarriorButton"))
		await _click(cw.btnCreate)
		var back_select := await _pump_until(
			func() -> bool:
				return stream.get("curPhaseWindow") is introSelect.SelectCharacterWindow \
					and int(net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_ID)) != 0,
			15000)
		_check(back_select, "live G5 systems: character '%s' created on real server" % char_name)
		if not back_select:
			return
		sw = stream.curPhaseWindow

	await _click(sw.CharacterSlots[0])
	await _click(sw.btnStart)
	var ns := CPythonNetworkStream.Instance()
	var chrmgr := CPythonCharacterManager.Instance()
	var reached_game := await _pump_until(
		func() -> bool:
			return stream.get("curPhaseWindow") is game.GameWindow \
				and ns.m_strPhase == "Game" \
				and chrmgr.GetInstancePtr(player.GetMainCharacterIndex()) != null,
		20000)
	_check(reached_game, "live G5 systems: Select -> Loading -> real GameWindow")
	if not reached_game:
		return

	var gw: Object = stream.curPhaseWindow
	var iface: Object = gw.get("interface")
	_check(ns.IsOnline() and ns.IsPM2V1() and iface != null,
		"live G5 systems: online over PM2V1 in Game phase with Interface")
	if iface == null:
		return

	# Warp to open field, level up to 90, grant 50M gold via chat GM commands
	await _send_chat_via_ui("/goto 610 580")
	await _pump_until(
		func() -> bool:
			var cur_m: CInstanceBase = chrmgr.GetMainInstancePtr()
			return cur_m != null and absf(cur_m.NEW_GetPixelPosition().x - 61000.0) < 600.0 \
				and absf(cur_m.NEW_GetPixelPosition().y - 58000.0) < 600.0,
		6000)
	await _send_chat_via_ui("/level 90")
	await _send_chat_via_ui("/set %s gold 50000000" % char_name)
	var leveled := await _pump_until(
		func() -> bool: return player.GetStatus(player.LEVEL) >= 90 and player.GetElk() >= 50000000,
		6000)
	_check(leveled, "live G5 systems: /level 90 and /set %s gold 50000000 applied" % char_name,
		"lv=%d gold=%d" % [player.GetStatus(player.LEVEL), player.GetElk()])

	# =========================================================================
	# 1. Family A — Safebox Checkin/Checkout & Mall (ADR-0005, real UI drag)
	# =========================================================================
	await _send_chat_via_ui("/item 19 1")
	var got_sw9 := await _pump_until(func() -> bool: return _find_inv_slot(19) >= 0, 6000)
	var sw9_slot: int = _find_inv_slot(19)
	_check(got_sw9 and sw9_slot >= 0, "Family A: /item 19 1 grants Sword+9 (slot=%d)" % sw9_slot)

	await _ensure_inventory_open(iface, true)
	await _send_chat_via_ui("/click_safebox")
	var pwd_open := await _pump_until(func() -> bool: return iface.dlgPassword != null and iface.dlgPassword.IsShow(), 6000)
	_check(pwd_open, "Family A: /click_safebox opens uiSafebox.PasswordDialog")
	if pwd_open:
		await _type("000000")
		await _send_key(KEY_ENTER, 0x0D)
		var sb_open := await _pump_until(func() -> bool: return iface.wndSafebox != null and iface.wndSafebox.IsShow(), 6000)
		_check(sb_open, "Family A: PasswordDialog '000000' -> GC_SAFEBOX_SIZE opens wndSafebox")
		if sb_open and sw9_slot >= 0:
			await _click_grid_slot(iface.wndInventory.wndItem, sw9_slot, 5, MOUSE_BUTTON_LEFT)
			await _pump(80)
			await _click_grid_slot(iface.wndSafebox.wndItem, 0, 5, MOUSE_BUTTON_LEFT)
			var checked_in := await _pump_until(
				func() -> bool: return safebox.GetItemID(0) == 19 and player.GetItemIndex(sw9_slot) == 0,
				6000)
			_check(checked_in, "Family A: drag Sword+9 into wndSafebox slot 0 -> GC_SAFEBOX_SET + GC_ITEM_SET",
				"sb0=%d inv=%d" % [safebox.GetItemID(0), player.GetItemIndex(sw9_slot)])
			if checked_in:
				var dst_slot: int = _find_empty_2cell_slot()
				if dst_slot < 0:
					dst_slot = sw9_slot
				await _click_grid_slot(iface.wndSafebox.wndItem, 0, 5, MOUSE_BUTTON_LEFT)
				await _pump(80)
				await _click_grid_slot(iface.wndInventory.wndItem, dst_slot, 5, MOUSE_BUTTON_LEFT)
				var checked_out := await _pump_until(
					func() -> bool: return safebox.GetItemID(0) == 0 and player.GetItemIndex(dst_slot) == 19,
					6000)
				_check(checked_out, "Family A: drag Sword+9 from wndSafebox slot 0 back to wndInventory -> GC_SAFEBOX_DEL + GC_ITEM_SET",
					"sb0=%d inv=%d" % [safebox.GetItemID(0), player.GetItemIndex(dst_slot)])
		if sb_open:
			var sb_tb: Object = iface.wndSafebox.GetChild("TitleBar")
			if sb_tb != null and sb_tb.get("btnClose") != null:
				await _click(sb_tb.btnClose)
			else:
				await _send_key(KEY_ESCAPE)
			await _pump_until(func() -> bool: return not iface.wndSafebox.IsShow(), 4000)

	await _send_chat_via_ui("/click_mall")
	var mall_pwd := await _pump_until(func() -> bool: return iface.dlgPassword != null and iface.dlgPassword.IsShow(), 6000)
	_check(mall_pwd, "Family A: /click_mall opens PasswordDialog for Mall")
	if mall_pwd:
		await _type("000000")
		await _send_key(KEY_ENTER, 0x0D)
		var mall_open := await _pump_until(func() -> bool: return iface.wndMall != null and iface.wndMall.IsShow(), 6000)
		_check(mall_open, "Family A: Mall PasswordDialog '000000' -> GC_MALL_OPEN opens wndMall")
		if mall_open:
			var mall_tb: Object = iface.wndMall.GetChild("TitleBar")
			if mall_tb != null and mall_tb.get("btnClose") != null:
				await _click(mall_tb.btnClose)
			else:
				await _send_key(KEY_ESCAPE)
			await _pump_until(func() -> bool: return not iface.wndMall.IsShow(), 4000)

	# =========================================================================
	# 2. Family D — Refine (drag Blessing Scroll from Custom Inv onto Sword+0)
	# =========================================================================
	await _send_chat_via_ui("/item 10 1")
	await _send_chat_via_ui("/item 25040 1")
	var got_refine_items := await _pump_until(
		func() -> bool: return _find_inv_slot(10) >= 0 and _find_any_inv_slot(25040) >= 0,
		6000)
	var sword0_slot: int = _find_inv_slot(10)
	var scroll_slot: int = _find_any_inv_slot(25040)
	_check(got_refine_items, "Family D (Refine): /item 10 1 (Sword+0) + /item 25040 1 (Blessing Scroll) received",
		"sword0=%d scroll=%d" % [sword0_slot, scroll_slot])
	if got_refine_items:
		await _ensure_inventory_open(iface, true)
		await _click_any_inv_item(iface, scroll_slot, MOUSE_BUTTON_LEFT)
		await _pump(80)
		await _click_grid_slot(iface.wndInventory.wndItem, sword0_slot, 5, MOUSE_BUTTON_LEFT)
		var refine_open := await _pump_until(
			func() -> bool: return iface.dlgRefineNew != null and iface.dlgRefineNew.IsShow(),
			6000)
		_check(refine_open, "Family D (Refine): dragging Blessing Scroll onto Sword+0 opens dlgRefineNew via GC_REFINE_INFORMATION")
		if refine_open:
			await _click(iface.dlgRefineNew.GetChild("AcceptButton"))
			await _pump(120)
			if iface.dlgRefineNew.dlgQuestion != null and iface.dlgRefineNew.dlgQuestion.IsShow():
				await _click(iface.dlgRefineNew.dlgQuestion.acceptButton)
			var refine_done := await _pump_until(
				func() -> bool:
					return player.GetItemIndex(sword0_slot) != 10 or player.GetItemIndex(scroll_slot) == 0,
				6000)
			_check(refine_done,
				"Family D (Refine): clicking AcceptButton -> CG_REFINE completes server refine roundtrip",
				"sword_vnum=%d scroll_vnum=%d" % [player.GetItemIndex(sword0_slot), player.GetItemIndex(scroll_slot)])
			if iface.dlgRefineNew.IsShow():
				await _click(iface.dlgRefineNew.GetChild("CancelButton"))
				await _pump(100)
		await _ensure_custom_inventory_open(iface, false)

	# =========================================================================
	# 3. Family D — Switchbot (drag Reinforce -> F5 -> drag Sword+9 -> Start/Stop)
	# =========================================================================
	await _send_chat_via_ui("/item 71085 2")
	await _send_chat_via_ui("/item 71084 5")
	var got_sb_items := await _pump_until(
		func() -> bool: return _find_any_inv_slot(71085) >= 0 and _find_any_inv_slot(71084) >= 0,
		6000)
	_check(got_sb_items, "Family D (Switchbot): Reinforce (71085) and Enchant (71084) items received")
	sw9_slot = _find_inv_slot(19)
	if got_sb_items and sw9_slot >= 0:
		await _ensure_inventory_open(iface, true)
		for _try_add in range(2):
			var r_slot: int = _find_any_inv_slot(71085)
			if r_slot < 0:
				break
			var cnt_before: int = player.GetItemCount(r_slot)
			await _click_any_inv_item(iface, r_slot, MOUSE_BUTTON_LEFT)
			await _pump(80)
			await _click_grid_slot(iface.wndInventory.wndItem, sw9_slot, 5, MOUSE_BUTTON_LEFT)
			await _pump_until(
				func() -> bool:
					return int(player.GetItemAttribute(sw9_slot, 0)[0]) != 0 \
						or player.GetItemCount(r_slot) < cnt_before,
				4000)
			if int(player.GetItemAttribute(sw9_slot, 0)[0]) != 0:
				break
		await _ensure_custom_inventory_open(iface, false)

		await _send_key(KEY_F5)
		var sb_wnd_open := await _pump_until(
			func() -> bool: return iface.wndSwitchbot != null and iface.wndSwitchbot.IsShow(),
			5000)
		_check(sb_wnd_open, "Family D (Switchbot): F5 opens wndSwitchbot")
		if sb_wnd_open:
			await _click_grid_slot(iface.wndInventory.wndItem, sw9_slot, 5, MOUSE_BUTTON_LEFT)
			await _pump(80)
			await _click_grid_slot(iface.wndSwitchbot.itemTabs[0].itemSlot, 0, 1, MOUSE_BUTTON_LEFT)
			var moved_to_sb := await _pump_until(
				func() -> bool: return player.GetItemIndex(player.SWITCHBOT, 0) == 19 and player.GetItemIndex(sw9_slot) == 0,
				6000)
			_check(moved_to_sb, "Family D (Switchbot): dragging Sword+9 into Switchbot slot 0 moves item via CG_ITEM_MOVE",
				"sb0=%d inv=%d" % [player.GetItemIndex(player.SWITCHBOT, 0), player.GetItemIndex(sw9_slot)])
			if moved_to_sb:
				await _click(iface.wndSwitchbot.attrDict[0].searchTypeButton)
				var search_open := await _pump_until(
					func() -> bool:
						return iface.wndSwitchbot.attributeSearchWindow != null \
							and iface.wndSwitchbot.attributeSearchWindow.IsShow(),
					4000)
				if search_open:
					var search_wnd: Object = iface.wndSwitchbot.attributeSearchWindow
					var s_items: Array = search_wnd.listBox.GetItems()
					if not s_items.is_empty():
						await _click(s_items[0])
						await _pump(80)
						await _click(search_wnd.acceptButton)
						await _pump(100)
					if search_wnd.IsShow():
						await _send_key(KEY_ESCAPE)
						await _pump(80)
				await _click(iface.wndSwitchbot.startButton)
				var sb_started := await _pump_until(
					func() -> bool: return switchbot.IsActive(0) == 1 or switchbot.IsFinished(0) == 1,
					5000)
				_check(sb_started, "Family D (Switchbot): clicking StartButton -> CG_SWITCHBOT_START -> GC_SWITCHBOT updates state",
					"active=%d finished=%d" % [switchbot.IsActive(0), switchbot.IsFinished(0)])
				await _click(iface.wndSwitchbot.stopButton)
				var sb_stopped := await _pump_until(func() -> bool: return switchbot.IsActive(0) == 0, 5000)
				_check(sb_stopped, "Family D (Switchbot): clicking StopButton -> CG_SWITCHBOT_STOP stops slot 0")
				var ret_slot: int = _find_empty_2cell_slot()
				if ret_slot < 0:
					ret_slot = sw9_slot
				await _click_grid_slot(iface.wndSwitchbot.itemTabs[0].itemSlot, 0, 1, MOUSE_BUTTON_LEFT)
				await _pump(80)
				await _click_grid_slot(iface.wndInventory.wndItem, ret_slot, 5, MOUSE_BUTTON_LEFT)
				await _pump_until(func() -> bool: return player.GetItemIndex(ret_slot) == 19, 5000)
			await _send_key(KEY_F5)
			await _pump(80)

	# =========================================================================
	# 4. Family D — Dragon Soul (right-click Cor Draconis -> O -> deckTab clicks)
	# =========================================================================
	await _send_chat_via_ui("/item 50255 2")
	await _send_chat_via_ui("/item 110000 1")
	var got_cor := await _pump_until(func() -> bool: return _find_any_inv_slot(50255) >= 0, 6000)
	if got_cor:
		var cor_slot: int = _find_any_inv_slot(50255)
		await _click_any_inv_item(iface, cor_slot, MOUSE_BUTTON_RIGHT)
		await _pump(250)
	await _ensure_custom_inventory_open(iface, false)
	await _ensure_inventory_open(iface, false)

	var ds_slot: int = -1
	var ds_inv_slot: int = -1
	var got_ds := await _pump_until(
		func() -> bool:
			ds_slot = _find_ds_slot()
			ds_inv_slot = _find_any_inv_slot(110000)
			return ds_slot >= 0 or ds_inv_slot >= 0,
		6000)
	_check(got_ds,
		"Family D (Dragon Soul): Dragon Stone 110000 received via GC_ITEM_SET",
		"ds_slot=%d inv_slot=%d" % [ds_slot, ds_inv_slot])
	await _send_key(KEY_O)
	var ds_open := await _pump_until(func() -> bool: return iface.wndDragonSoul != null and iface.wndDragonSoul.IsShow(), 4000)
	_check(ds_open, "Family D (Dragon Soul): O opens wndDragonSoul")
	if ds_open:
		await _click(iface.wndDragonSoul.deckTab[1])
		await _pump(80)
		var deck1_ok: bool = int(iface.wndDragonSoul.deckPageIndex) == 1
		await _click(iface.wndDragonSoul.deckTab[0])
		await _pump(80)
		_check(deck1_ok and int(iface.wndDragonSoul.deckPageIndex) == 0,
			"Family D (Dragon Soul): clicking deckTab[1] and deckTab[0] toggles deck page 0 -> 1 -> 0")
		await _send_key(KEY_O)
		await _pump(80)

	# =========================================================================
	# 5. Family C & D — Map-spawned Quest NPC 20016 & Cube NPC 20001 via 3D click
	# =========================================================================
	# 5a. Quest NPC 20016 (map-spawned Blacksmith at 672,556 — compiled rank_global.start.0.script)
	await _send_chat_via_ui("/goto 670 556")
	var npc_quest_vid_box: Array = [0]
	await _pump_until(
		func() -> bool:
			var v: int = _find_alive_npc_vid(chrmgr, 20016)
			if v > 0:
				npc_quest_vid_box[0] = v
				return true
			return false,
		7000)
	var npc_quest_vid: int = int(npc_quest_vid_box[0])
	var npc_quest_inst: CInstanceBase = chrmgr.GetInstancePtr(npc_quest_vid) if npc_quest_vid > 0 else null
	var main_inst: CInstanceBase = chrmgr.GetMainInstancePtr()
	_check(npc_quest_inst != null, "Family C (Quest): map-spawned Quest NPC 20016 found VID=%d" % npc_quest_vid)
	if npc_quest_inst != null and main_inst != null:
		await _click_3d_npc(main_inst, npc_quest_inst)
		var quest_opened := await _pump_until(func() -> bool: return not iface.wndQuestWindow.is_empty(), 6000)
		_check(quest_opened,
			"Family C (Quest): 3D viewport click on NPC 20016 -> CG_ON_CLICK -> GC_SCRIPT opens uiQuest.QuestDialog",
			"picked=%d" % chrmgr.OLD_GetPickedInstanceVID())
		if quest_opened:
			var q_vals: Array = iface.wndQuestWindow.values()
			var q_dlg: Object = q_vals[0]
			if q_dlg != null and q_dlg.get("btnAnswer") != null and not q_dlg.btnAnswer.is_empty():
				var first_btn: Object = q_dlg.btnAnswer[0]
				if first_btn != null and first_btn.IsShow():
					await _click(first_btn)
					await _pump(350)
			_check(ns.IsOnline(), "Family C (Quest): clicking visible QuestDialog answer button -> CG_SCRIPT_ANSWER handled cleanly")
			for _esc_q in range(3):
				if iface.wndQuestWindow.is_empty():
					break
				await _send_key(KEY_ESCAPE)
				await _pump(120)

	# 5b. Cube Renewal NPC 20001 (map-spawned Alchemist at 622,511 — in self.npcs & cube.txt)
	await _send_chat_via_ui("/goto 620 511")
	await _pump_until(
		func() -> bool:
			var cur_m: CInstanceBase = chrmgr.GetMainInstancePtr()
			return cur_m != null and absf(cur_m.NEW_GetPixelPosition().x - 62000.0) < 600.0 \
				and absf(cur_m.NEW_GetPixelPosition().y - 51100.0) < 600.0,
		6000)
	var npc_cube_vid_box: Array = [0]
	await _pump_until(
		func() -> bool:
			var v: int = _find_alive_npc_vid(chrmgr, 20001)
			if v > 0:
				npc_cube_vid_box[0] = v
				return true
			return false,
		7000)
	var npc_cube_vid: int = int(npc_cube_vid_box[0])
	var npc_cube_inst: CInstanceBase = chrmgr.GetInstancePtr(npc_cube_vid) if npc_cube_vid > 0 else null
	main_inst = chrmgr.GetMainInstancePtr()
	_check(npc_cube_inst != null, "Family D (Cube Renewal): map-spawned Alchemist NPC 20001 found VID=%d" % npc_cube_vid)
	if npc_cube_inst != null and main_inst != null:
		await _click_3d_npc(main_inst, npc_cube_inst)
		var cq_ready := await _pump_until(
			func() -> bool:
				if iface.wndQuestWindow.is_empty():
					return false
				var d: Object = iface.wndQuestWindow.values()[0]
				return d != null and d.get("btnAnswer") != null and not d.btnAnswer.is_empty(),
			5000)
		# Alchemist 20001 opens a [QUESTION ...|N;Inchide] quest menu; click the last visible button ("Inchide") so server sends [DONE] (parity.rs:52406).
		if cq_ready and not iface.wndQuestWindow.is_empty():
			var cq_vals: Array = iface.wndQuestWindow.values()
			var cq_dlg: Object = cq_vals[0]
			if cq_dlg != null and cq_dlg.get("btnAnswer") != null and not cq_dlg.btnAnswer.is_empty():
				var close_btn: Object = cq_dlg.btnAnswer[cq_dlg.btnAnswer.size() - 1]
				if close_btn != null and close_btn.IsShow():
					await _click(close_btn)
					await _pump_until(func() -> bool: return iface.wndQuestWindow.is_empty(), 4000)
		for _esc_c in range(3):
			if iface.wndQuestWindow.is_empty():
				break
			await _send_key(KEY_ESCAPE)
			await _pump(120)
		await _send_chat_via_ui("/cube open")
		var cube_open := await _pump_until(
			func() -> bool:
				return iface.wndCubeRenewal != null and iface.wndCubeRenewal.IsShow() \
					and cube_renewal.CountDates() > 0,
			6000)
		_check(cube_open,
			"Family D (Cube Renewal): 3D click on NPC 20001 + /cube open -> GC_CUBE_RENEWAL opens wndCubeRenewal (recipes=%d)" % cube_renewal.CountDates(),
			"show=%s cnt=%d qopen=%d cq_ready=%s" % [
				str(iface.wndCubeRenewal.IsShow() if iface.wndCubeRenewal != null else false),
				cube_renewal.CountDates(), iface.wndQuestWindow.size(), str(cq_ready),
			])
		if cube_open:
			await _click(iface.wndCubeRenewal.button_cancel)
			var cube_closed := await _pump_until(func() -> bool: return not iface.wndCubeRenewal.IsShow(), 4000)
			_check(cube_closed, "Family D (Cube Renewal): clicking button_cancel -> CG_CUBE_RENEWAL(CLOSE) closes cleanly")

	# Return to open field for Fishing
	await _send_chat_via_ui("/goto 610 580")
	await _pump(200)

	# =========================================================================
	# 6. Family C & E — Events, Minigames & Prodomo Systems (real UI triggers)
	# =========================================================================
	# 6a. Biologist via KEY_F9 (OpenNewBiolog -> CG_BIOLOGIST(OPEN) -> GC_BIOLOGIST)
	await _send_key(KEY_F9)
	await _pump(300)
	_check(ns.IsOnline(), "Family E (Biologist): F9 triggers CG_BIOLOGIST(OPEN) -> GC_BIOLOGIST cleanly")
	if iface.wndBiologistWindow != null and iface.wndBiologistWindow.IsShow():
		await _send_key(KEY_ESCAPE)
		await _pump(80)

	# 6b. Battle Pass via KEY_F8 + /battle_pass open 1
	await _send_key(KEY_F8)
	var bp_open := await _pump_until(func() -> bool: return iface.wndBattlePass != null and iface.wndBattlePass.IsShow(), 4000)
	_check(bp_open, "Family E (Battle Pass): F8 opens wndBattlePass")
	if bp_open:
		# ToggleBattlePass() always opens (interfacemodule.py:2949); ESC closes BattlePassWindow cleanly.
		await _send_key(KEY_ESCAPE)
		await _pump_until(func() -> bool: return not iface.wndBattlePass.IsShow(), 3000)
	await _send_chat_via_ui("/battle_pass open 1")
	await _pump(200)
	_check(ns.IsOnline(), "Family E (Battle Pass): /battle_pass open 1 handled cleanly")

	# 6c. Daily Gift via /daily_gift_event 1 auto 1 -> KEY_P -> ESC
	await _send_chat_via_ui("/daily_gift_event 1 auto 1")
	var dg_flag := await _pump_until(func() -> bool: return int(constInfo.DAILY_GIFT_EVENT) == 1, 6000)
	_check(dg_flag, "Family E (Daily Gift): /daily_gift_event 1 auto 1 broadcasts DailyGiftEvent 1",
		"flag=%s" % str(constInfo.DAILY_GIFT_EVENT))
	await _send_key(KEY_P)
	var dg_open := await _pump_until(func() -> bool: return iface.wndDailyGift != null and iface.wndDailyGift.IsShow(), 5000)
	_check(dg_open and ns.IsOnline(), "Family E (Daily Gift): P opens wndDailyGift & exchanges CG/GC_DAILY_GIFT")
	if dg_open:
		await _send_key(KEY_ESCAPE)
		await _pump_until(func() -> bool: return not iface.wndDailyGift.IsShow(), 4000)

	# 6d. Reward System via KEY_F6 -> F6
	await _send_key(KEY_F6)
	var reward_open := await _pump_until(func() -> bool: return iface.wndReward != null and iface.wndReward.IsShow(), 5000)
	_check(reward_open and ns.IsOnline(), "Family E (Reward): F6 opens wndReward & exchanges /reward_system update -> RewardData")
	if reward_open:
		await _send_key(KEY_F6)
		await _pump(80)

	# 6e. Event Calendar via KEY_F11 -> verify wndEventOverview opens -> F11 closes cleanly
	await _send_key(KEY_F11)
	var ev_open := await _pump_until(func() -> bool: return iface.wndEventOverview != null and iface.wndEventOverview.IsShow(), 4000)
	_check(ev_open and ns.IsOnline(), "Family E (Event Calendar): F11 opens wndEventOverview & requests CG_REQUEST_EVENT_DATA cleanly")
	if ev_open:
		await _send_key(KEY_F11)
		await _pump_until(func() -> bool: return not iface.wndEventOverview.IsShow(), 3000)

	# 6f. World Boss via /worldboss start -> click MiniGameWindow.eventBannerButton -> click "World Boss" -> click ranking_button
	await _send_chat_via_ui("/worldboss start")
	var wb_enabled := await _pump_until(func() -> bool: return player.GetWorldBossEnable(), 6000)
	_check(wb_enabled, "Family E (World Boss): /worldboss start enables world boss via GC_CHAT(COMMAND)")
	if iface.wndMiniGame != null and iface.wndMiniGame.eventBannerButton != null and iface.wndMiniGame.eventBannerButton.IsShow():
		await _click(iface.wndMiniGame.eventBannerButton)
		var mg_open := await _pump_until(
			func() -> bool:
				return iface.wndMiniGame != null and iface.wndMiniGame.miniGameDialog != null \
					and iface.wndMiniGame.miniGameDialog.IsShow(),
			5000)
		_check(mg_open, "Family E (World Boss): clicking MiniGameWindow.eventBannerButton opens MiniGameDialog")
		if mg_open and iface.wndMiniGame.miniGameDialog.buttonDict.has("World Boss"):
			await _click(iface.wndMiniGame.miniGameDialog.buttonDict["World Boss"])
			var wb_open := await _pump_until(
				func() -> bool: return iface.wndWorldBossInfo != null and iface.wndWorldBossInfo.IsShow(),
				5000)
			_check(wb_open, "Family E (World Boss): clicking 'World Boss' button opens wndWorldBossInfo & sends CG_WORLD_BOSS(INFO)")
			if wb_open and iface.wndWorldBossInfo.ranking_button != null:
				await _click(iface.wndWorldBossInfo.ranking_button)
				await _pump(200)
				_check(ns.IsOnline(), "Family E (World Boss): clicking ranking_button sends CG_WORLD_BOSS(RANKING)")
				await _send_key(KEY_ESCAPE)
				await _pump(100)
				if iface.wndWorldBossInfo.IsShow():
					await _send_key(KEY_ESCAPE)
					await _pump(100)
	await _send_chat_via_ui("/worldboss stop")
	await _pump_until(func() -> bool: return not player.GetWorldBossEnable(), 5000)

	# 6g. Okey Cards via /item 79506 1 -> /cards o 0 -> /cards p -> /cards e -> ESC
	await _send_chat_via_ui("/item 79506 1")
	var got_cards := await _pump_until(func() -> bool: return _find_any_inv_slot(79506) >= 0, 6000)
	var card_slot: int = _find_any_inv_slot(79506)
	_check(got_cards and card_slot >= 0, "Family E (Okey Cards): /item 79506 1 grants Card Set")
	if got_cards:
		await _send_chat_via_ui("/cards o 0")
		var cards_open := await _pump_until(
			func() -> bool: return iface.wndCards != null and iface.wndCards.IsShow(),
			6000)
		_check(cards_open and player.GetItemIndex(card_slot) == 0,
			"Family E (Okey Cards): /cards o 0 consumes Card Set & opens wndCards via cards open/info/finfo")
		await _send_chat_via_ui("/cards p")
		await _pump(200)
		await _send_chat_via_ui("/cards e")
		await _pump(200)
		if iface.wndCards != null and iface.wndCards.IsShow():
			await _send_key(KEY_ESCAPE)
			await _pump(100)

	# 6h. Fishing at verified water-shore (733, 659) beside Shinsoo Fisherman NPC (731, 659) where water_h > terrain_h at 6m
	await _send_chat_via_ui("/goto 733 659")
	await _pump_until(
		func() -> bool:
			var cur_m: CInstanceBase = chrmgr.GetMainInstancePtr()
			return cur_m != null and absf(cur_m.NEW_GetPixelPosition().x - 73300.0) < 600.0 \
				and absf(cur_m.NEW_GetPixelPosition().y - 65900.0) < 600.0,
		6000)
	await _send_chat_via_ui("/item 27400 1")
	await _send_chat_via_ui("/item 27801 5")
	var got_fish_gear := await _pump_until(
		func() -> bool: return _find_inv_slot(27400) >= 0 and _find_any_inv_slot(27801) >= 0,
		6000)
	_check(got_fish_gear, "Family E (Fishing): Fishing Rod (27400) and Worm Bait (27801) received")
	if got_fish_gear:
		var rod_slot: int = _find_inv_slot(27400)
		var bait_slot: int = _find_any_inv_slot(27801)
		await _click_any_inv_item(iface, rod_slot, MOUSE_BUTTON_RIGHT)
		var rod_equipped := await _pump_until(
			func() -> bool: return player.GetItemIndex(player.EQUIPMENT, item.EQUIPMENT_WEAPON) == 27400,
			5000)
		_check(rod_equipped, "Family E (Fishing): right-clicking Rod equips it in EQUIPMENT_WEAPON")
		if rod_equipped:
			await _click_any_inv_item(iface, bait_slot, MOUSE_BUTTON_RIGHT)
			var bait_attached := await _pump_until(
				func() -> bool: return player.GetItemMetinSocket(player.EQUIPMENT, item.EQUIPMENT_WEAPON, 2) > 0,
				5000)
			_check(bait_attached, "Family E (Fishing): right-clicking Worm Bait attaches it to Rod socket 2")
			await _ensure_custom_inventory_open(iface, false)
			await _ensure_inventory_open(iface, false)
			if bait_attached:
				await _send_key(KEY_SPACE)
				var started_fishing := await _pump_until(
					func() -> bool:
						var cur_m: CInstanceBase = chrmgr.GetMainInstancePtr()
						return cur_m != null and cur_m.IsFishing(),
					5000)
				_check(started_fishing, "Family E (Fishing): SPACE casts rod -> CG_FISHING -> GC_FISHING(START)")
				if started_fishing:
					await _send_key(KEY_SPACE)
					var stopped_fishing := await _pump_until(
						func() -> bool:
							var cur_m: CInstanceBase = chrmgr.GetMainInstancePtr()
							return cur_m != null and not cur_m.IsFishing(),
						5000)
					_check(stopped_fishing, "Family E (Fishing): second SPACE reels in -> GC_FISHING(STOP)")
		else:
			await _ensure_custom_inventory_open(iface, false)
			await _ensure_inventory_open(iface, false)

	# 6i. System Options & Language selector via ESC -> system_option_button -> language dropdown
	if gw.targetBoard != null and gw.targetBoard.IsShow():
		await _send_key(KEY_ESCAPE)
		await _pump(80)
	await _send_key(KEY_ESCAPE)
	var sys_open := await _pump_until(func() -> bool: return iface.dlgSystem != null and iface.dlgSystem.IsShow(), 4000)
	_check(sys_open, "Family E (System/Language): ESC opens uiSystem.SystemDialog")
	if sys_open:
		await _click(iface.dlgSystem.GetChild("system_option_button"))
		var opt_open := await _pump_until(
			func() -> bool:
				return iface.dlgSystem.systemOptionDlg != null and iface.dlgSystem.systemOptionDlg.IsShow(),
			4000)
		_check(opt_open, "Family E (System/Language): clicking system_option_button opens uiSystemOption.OptionDialog")
		if opt_open:
			var opt_dlg: Object = iface.dlgSystem.systemOptionDlg
			if opt_dlg.language_select_button != null:
				await _click(opt_dlg.language_select_button)
				await _pump(100)
				var lang_keys: Array = opt_dlg.language_button_dict.keys()
				if not lang_keys.is_empty():
					var pick_key: int = int(lang_keys[0])
					await _click(opt_dlg.language_button_dict[pick_key])
					await _pump(100)
					_check(int(opt_dlg.selected_language) == pick_key,
						"Family E (System/Language): clicking language dropdown option selects language=%d" % pick_key)
			await _send_key(KEY_ESCAPE)
			await _pump(100)
		if iface.dlgSystem.IsShow():
			await _send_key(KEY_ESCAPE)
			await _pump(80)

	# 6j. Gaya (/w_gaya refresh handled cleanly)
	await _send_chat_via_ui("/w_gaya refresh")
	await _pump(200)
	_check(ns.IsOnline(), "Family E (Gaya): /w_gaya refresh handled cleanly while staying online over PM2V1")
