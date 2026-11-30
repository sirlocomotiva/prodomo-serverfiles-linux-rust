extends SceneTree
## Live G4 + G5 Core Gameplay, Commerce, Social, Crafting & Prodomo Systems E2E Gate
## (ADR-0009, ADR-0010, ADR-0011):
## Boots real res://scenes/main.tscn (World3D + CPythonApplication + MainStream) against the
## real Rust `prodomo` server on PostgreSQL 18, logs in and creates a GM-granted character
## purely through player clicks and keystrokes (zero direct net.Send* calls), and drives:
##   - G4: WASD movement (.msa Accumulation + CG_CHARACTER_MOVE), chat GM commands via uiChat
##         (/level, /set gold, /setjob, /all_skill_master, /item, /sort_inventory, /invisible),
##         Character window (C/V/N + clicking STR_Plus), Inventory window (I + right-clicking
##         Sword+9 to equip + hover tooltip + right-clicking potion), Live Combat (/mob 101 +
##         holding SPACE for real .msa mapHitPosition swept-cylinder hit -> CG_ATTACK -> real
##         server GC_TARGET / GC_DAMAGE_INFO / GC_DEAD), Horse, Emotion, Notice/BigNotice, Minimap.
##   - G5: Safebox & Mall (ADR-0005: /safebox 1, /click_safebox -> PasswordDialog "000000" ->
##         wndSafebox; /click_mall -> PasswordDialog -> wndMall), NPC Shop via real 3D viewport
##         click on spawned General Store 9003 (ray vs .msm defending sphere -> __OnClickActor ->
##         CG_ON_CLICK -> GC_SHOP -> right-click slot 0 buy), Guild (/makeguild + Alt+G),
##         Messenger (Alt+M), Dragon Soul (O), Switchbot (F5), Custom Inventory (U), System (ESC).
##
## Runs live only when PRODOMO_LIVE_HOST, PRODOMO_LIVE_AUTH_PORT, PRODOMO_LIVE_CHANNEL_PORT,
## PRODOMO_LIVE_LOGIN and PRODOMO_LIVE_PASSWORD are set; skips cleanly offline.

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

func _hold_key(keycode: Key, hold_msec: int) -> void:
	var ev := InputEventKey.new()
	ev.keycode = keycode
	ev.physical_keycode = keycode
	ev.pressed = true
	Input.parse_input_event(ev)
	await _pump(hold_msec)
	var up := InputEventKey.new()
	up.keycode = keycode
	up.physical_keycode = keycode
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
	# Second Enter on empty chat line closes chat input & restores focus to GameWindow (uichat.py:362).
	if iface != null and iface.IsOpenChat() and (iface.dlgPassword == null or not iface.dlgPassword.IsShow()):
		await _send_key(KEY_ENTER, 0)
		await _pump(80)

func _find_inv_slot(vnum: int) -> int:
	for i in range(player_constants.INVENTORY_PAGE_SIZE):
		if player.GetItemIndex(i) == vnum:
			return i
	return -1

func _find_all_inv_slots(vnum: int) -> Array[int]:
	var out: Array[int] = []
	for i in range(player_constants.INVENTORY_PAGE_SIZE):
		if player.GetItemIndex(i) == vnum:
			out.append(i)
	return out
func _find_custom_inv_slot(vnum: int) -> int:
	for i in range(item.CUSTOM_INVENTORY_SLOT_START, item.CUSTOM_INVENTORY_SLOT_START + item.CUSTOM_INVENTORY_CATEGORY_NUM * item.CUSTOM_INVENTORY_MAX_NUM):
		if player.GetItemIndex(i) == vnum:
			return i
	return -1



func _find_empty_2cell_slot() -> int:
	var occupied: Dictionary = {}
	for i in range(player_constants.INVENTORY_PAGE_SIZE):
		var vnum := player.GetItemIndex(i)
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


func _click_grid_slot(slot_win: Object, slot_idx: int, cols: int, button: MouseButton = MOUSE_BUTTON_RIGHT) -> void:
	var p: Array = slot_win.GetGlobalPosition()
	var col: int = slot_idx % cols
	var row: int = slot_idx / cols
	var x: int = int(p[0]) + col * 32 + 16
	var y: int = int(p[1]) + row * 32 + 16
	await _click_xy(x, y, button)


func _run() -> void:
	var host := OS.get_environment("PRODOMO_LIVE_HOST")
	var auth_s := OS.get_environment("PRODOMO_LIVE_AUTH_PORT")
	var ch_s := OS.get_environment("PRODOMO_LIVE_CHANNEL_PORT")
	var login := OS.get_environment("PRODOMO_LIVE_LOGIN")
	var password := OS.get_environment("PRODOMO_LIVE_PASSWORD")
	var char_name := OS.get_environment("PRODOMO_LIVE_CHAR")
	if char_name.is_empty():
		char_name = "G45Hero"
	if host.is_empty() or auth_s.is_empty() or ch_s.is_empty() or login.is_empty() or password.is_empty():
		print("[SKIP] test_live_g45_gameplay: PRODOMO_LIVE_* env vars not set")
		print("RESULT: 0 failed")
		quit(0)
		return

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
	_check(packed != null, "live G4/G5: main.tscn loads")
	var scene_node := packed.instantiate()
	root.add_child(scene_node)
	await process_frame
	await process_frame

	var rkApp := CPythonApplication.Instance()
	var stream: Object = prototype.mainStream
	_check(rkApp != null and stream != null, "live G4/G5: main.tscn boots CPythonApplication + MainStream")
	if rkApp != null and stream != null:
		_canvas = rkApp.m_hWnd
		await _drive_live_g45(stream, login, password, char_name)

	net.Disconnect()
	root.remove_child(scene_node)
	scene_node.free()
	introLogin.CONNECTION_DATA = saved_conn
	_check(CPythonApplication.Instance() == null and prototype.mainStream == null,
		"live G4/G5: teardown cleans up CPythonApplication and MainStream")

	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _drive_live_g45(stream: Object, login: String, password: String, char_name: String) -> void:
	# 1. Logo -> Login -> Empire -> Create -> Select -> Loading -> GameWindow via clicks & keys
	_check(stream.get("curPhaseWindow") is introLogo.LogoWindow, "live G4/G5: boots into LogoWindow")
	await _pump_until(func(): return stream.get("curPhaseWindow") is introLogin.LoginWindow, 10000)
	var lw: Object = stream.curPhaseWindow
	_check(lw is introLogin.LoginWindow, "live G4/G5: Logo -> LoginWindow")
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
	_check(reached_post_login, "live G4/G5: Login over PM2V1 reaches Empire or Select")
	if not reached_post_login:
		return

	if stream.curPhaseWindow is introEmpire.SelectEmpireWindow:
		await _click(stream.curPhaseWindow.GetChild("SelectShinnso"))
		var reached_select := await _pump_until(
			func(): return stream.get("curPhaseWindow") is introSelect.SelectCharacterWindow, 10000)
		_check(reached_select, "live G4/G5: Empire selection reaches SelectCharacterWindow")
		if not reached_select:
			return

	var sw: Object = stream.curPhaseWindow
	if sw is introSelect.SelectCharacterWindow and int(net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_ID)) == 0:
		await _click(sw.btnCreates[0])
		if await _pump_until(func(): return stream.get("curPhaseWindow") is introEmpire.ReselectEmpireWindow, 1500):
			await _click(stream.curPhaseWindow.GetChild("SelectShinnso"))
		var reached_create := await _pump_until(
			func(): return stream.get("curPhaseWindow") is introCreate.CreateCharacterWindow, 10000)
		_check(reached_create, "live G4/G5: Create button opens CreateCharacterWindow")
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
		_check(back_select, "live G4/G5: character '%s' created on real server" % char_name)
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
	_check(reached_game, "live G4/G5: Select -> Loading -> real GameWindow")
	if not reached_game:
		return

	var gw: Object = stream.curPhaseWindow
	var iface: Object = gw.get("interface")
	_check(ns.IsOnline() and ns.IsPM2V1(), "live G4/G5: online over PM2V1 in Game phase")

	var main_vid := player.GetMainCharacterIndex()
	var main_inst: CInstanceBase = chrmgr.GetInstancePtr(main_vid)
	_check(main_inst != null and main_inst.GetActorNode() != null,
		"live G4/G5: main character VID=%d spawned with live 3D ActorInstance" % main_vid)
	if main_inst == null:
		return
	_check(main_inst.GetNameString() == char_name and main_inst.GetEmpireID() == 1,
		"live G4: main actor name and empire populated via GC_CHAR_ADDITIONAL_INFO",
		"name='%s' empire=%d" % [main_inst.GetNameString(), main_inst.GetEmpireID()])

	# 2. G4 Live WASD Movement (.msa Accumulation + CPythonPlayerEventHandler CG_CHARACTER_MOVE)
	var pos_before: Vector3 = main_inst.NEW_GetPixelPosition()
	await _hold_key(KEY_W, 350)
	await _pump(150)
	var pos_after: Vector3 = main_inst.NEW_GetPixelPosition()
	var moved_cm: float = Vector2(pos_after.x - pos_before.x, pos_after.y - pos_before.y).length()
	_check(moved_cm > 20.0 and ns.IsOnline(),
		"live G4: holding W moves main character via .msa Accumulation & keeps server synced",
		"moved=%.1f cm" % moved_cm)

	# 3. G4 Exit Criterion #1: Level-1 real swing damages & kills Wild Dog 101
	#    Move out of Shinsoo town square safe zone (469300,964200 has ATTR_BANPK=0x04)
	#    to open combat field local (59700, 59000) (world 469300,955000, ATTR=0x00)
	await _send_chat_via_ui("/goto 597 590")
	await _pump_until(
		func():
			var cur_m: CInstanceBase = chrmgr.GetMainInstancePtr()
			return cur_m != null and absf(cur_m.NEW_GetPixelPosition().y - 59000.0) < 500.0,
		6000)
	main_inst = chrmgr.GetMainInstancePtr()
	#    (.msa mapHitPosition -> CG_ATTACK -> GC_DAMAGE_INFO -> GC_TARGET HP drop -> GC_DEAD + EXP)
	await _send_chat_via_ui("/item 10 1")
	var got_starter_sword := await _pump_until(func(): return _find_inv_slot(10) >= 0, 6000)
	_check(got_starter_sword, "live G4: /item 10 1 grants Sword+0 for level-1 combat")
	if got_starter_sword:
		await _send_key(KEY_I)
		await _pump(100)
		var sw0_slot := _find_inv_slot(10)
		await _click_grid_slot(iface.wndInventory.wndItem, sw0_slot, 5, MOUSE_BUTTON_RIGHT)
		await _pump_until(func(): return player.GetItemIndex(player.EQUIPMENT, item.EQUIPMENT_WEAPON) == 10, 5000)
		await _send_key(KEY_I)
		await _pump(80)

	var existing_dogs: Dictionary = {}
	for v_k in chrmgr.m_kAliveInstMap.keys():
		var inst_k: CInstanceBase = chrmgr.m_kAliveInstMap[v_k]
		if inst_k != null and inst_k.GetRace() == 101:
			existing_dogs[int(v_k)] = true
	await _send_chat_via_ui("/mob 101")
	var dog_vid_box: Array = [0]
	var got_dog := await _pump_until(
		func():
			for v_k in chrmgr.m_kAliveInstMap.keys():
				var iv := int(v_k)
				if existing_dogs.has(iv):
					continue
				var inst_k: CInstanceBase = chrmgr.m_kAliveInstMap[v_k]
				if inst_k != null and inst_k.GetRace() == 101:
					dog_vid_box[0] = iv
					return true
			return false,
		8000)
	var dog_vid: int = int(dog_vid_box[0])
	var dog_inst: CInstanceBase = chrmgr.GetInstancePtr(dog_vid) if dog_vid > 0 else null
	_check(got_dog and dog_inst != null and dog_inst.GetActorNode() != null,
		"live G4: /mob 101 spawns Wild Dog VID=%d via GC_CHARACTER_ADD with 3D ActorInstance" % dog_vid)
	if dog_inst != null:
		var mp: Vector3 = main_inst.NEW_GetPixelPosition()
		var dp: Vector3 = dog_inst.NEW_GetPixelPosition()
		var delta_xy := Vector2(dp.x - mp.x, dp.y - mp.y)
		if delta_xy.length() > 115.0:
			main_inst.NEW_MoveToDestPixelPositionDirection(Vector3(dp.x - delta_xy.normalized().x * 75.0, dp.y - delta_xy.normalized().y * 75.0, dp.z))
			await _pump_until(func(): return main_inst.NEW_GetDistanceFromDestInstance(dog_inst) <= 130.0, 5000)
		main_inst.NEW_LookAtDestInstance(dog_inst)
		var exp_before: int = player.GetStatus(player.EXP)
		var saw_damage := [false]
		var saw_kill := [false]
		var saw_target_board := [false]
		var atk_sent_before: int = ns.m_nAttackPacketsSent
		for _swing_round in range(14):
			var cur_d: CInstanceBase = chrmgr.GetInstancePtr(dog_vid)
			if cur_d == null or cur_d.IsDead():
				saw_kill[0] = true
				break
			main_inst = chrmgr.GetMainInstancePtr()
			var cur_mp: Vector3 = main_inst.NEW_GetPixelPosition()
			var cur_dp: Vector3 = cur_d.NEW_GetPixelPosition()
			var dxy := Vector2(cur_dp.x - cur_mp.x, cur_dp.y - cur_mp.y)
			if dxy.length() > 80.0:
				var approach := Vector3(cur_dp.x - dxy.normalized().x * 55.0, cur_dp.y - dxy.normalized().y * 55.0, cur_dp.z)
				main_inst.NEW_MoveToDestPixelPositionDirection(approach)
				await _pump_until(func(): return cur_d.IsDead() or main_inst.NEW_GetDistanceFromDestInstance(cur_d) <= 82.0, 2000)
				if cur_d.IsDead():
					saw_kill[0] = true
					break
			main_inst.NEW_LookAtDestInstance(cur_d)
			await _hold_key(KEY_SPACE, 700)
			await _pump(100)
			if dog_inst.m_iTotalDamageReceived > 0:
				saw_damage[0] = true
			if gw.targetBoard != null and gw.targetBoard.IsShow() and gw.targetBoard.GetTargetVID() == dog_vid:
				saw_target_board[0] = true
			if dog_inst.IsDead() or player.GetStatus(player.EXP) > exp_before:
				saw_kill[0] = true
				break
		if not saw_kill[0]:
			await _pump_until(
				func():
					if dog_inst.m_iTotalDamageReceived > 0:
						saw_damage[0] = true
					if gw.targetBoard != null and gw.targetBoard.IsShow() and gw.targetBoard.GetTargetVID() == dog_vid:
						saw_target_board[0] = true
					if dog_inst.IsDead() or player.GetStatus(player.EXP) > exp_before:
						saw_kill[0] = true
						return true
					return false,
				4000)
		_check(saw_damage[0] and dog_inst.m_iTotalDamageReceived > 0,
			"live G4 [Exit #1]: SPACE swing damages Wild Dog via CG_ATTACK -> GC_DAMAGE_INFO",
			"dog_vid=%d total_dmg=%d last_dmg=%d atk_sent=%d" % [dog_vid, dog_inst.m_iTotalDamageReceived, dog_inst.m_iLastDamage, ns.m_nAttackPacketsSent - atk_sent_before])
		_check(saw_target_board[0],
			"live G4: TargetBoard shown via CG_TARGET -> GC_TARGET during combat")
		_check(saw_kill[0],
			"live G4 [Exit #1]: continued swings kill Wild Dog via GC_DEAD and grant EXP",
			"dead=%s exp=%d->%d" % [str(dog_inst.IsDead()), exp_before, player.GetStatus(player.EXP)])
		var dog_despawned := await _pump_until(func(): return chrmgr.GetInstancePtr(dog_vid) == null, 6000)
		_check(dog_despawned, "live G4: killed Wild Dog despawns via GC_CHARACTER_DEL")

	# 4. G4 Exit Criterion #2: Skill-up needs a skill group; stat-up & real UI '+' skill-up click
	await _send_chat_via_ui("/level 90")
	var got_lvl := await _pump_until(func(): return player.GetStatus(player.LEVEL) >= 90, 6000)
	_check(got_lvl, "live G4: /level 90 updates player.LEVEL via GC_CHARACTER_POINTS/POINT_CHANGE",
		"level=%d" % player.GetStatus(player.LEVEL))

	await _send_chat_via_ui("/set %s gold 5000000" % char_name)
	var got_gold := await _pump_until(func(): return player.GetElk() >= 5000000, 6000)
	_check(got_gold, "live G4: /set gold updates player.GetElk() via GC_POINT_CHANGE",
		"gold=%d" % player.GetElk())

	# Open CharacterWindow (C), click STR_Plus, switch to SKILL tab (V) BEFORE choosing a skill group
	await _send_key(KEY_C)
	await _pump(120)
	_check(iface.wndCharacter != null and iface.wndCharacter.IsShow(), "live G4: C opens wndCharacter")
	var st_before: int = player.GetStatus(player.ST)
	var st_pts_before: int = player.GetStatus(player.STAT)
	if iface.wndCharacter != null and iface.wndCharacter.statusPlusButtonDict.has("STR") and st_pts_before > 0:
		var str_btn: Object = iface.wndCharacter.statusPlusButtonDict["STR"]
		if str_btn.IsShow():
			await _click(str_btn)
			var st_up := await _pump_until(func(): return player.GetStatus(player.ST) > st_before, 5000)
			_check(st_up, "live G4: clicking STR_Plus in wndCharacter increments real server STR",
				"before=%d after=%d pts=%d" % [st_before, player.GetStatus(player.ST), st_pts_before])

	await _send_key(KEY_V)
	await _pump(100)
	_check(iface.wndCharacter.GetState() == "SKILL", "live G4: V switches wndCharacter to SKILL tab")
	var no_grp_blocked: bool = net.GetMainActorSkillGroup() == 0 \
		and not iface.wndCharacter.CanShowPlusButton(player.GetSkillIndex(1), 0, player.GetStatus(player.SKILL_ACTIVE))
	await _send_chat_via_ui("/skillup 1")
	await _pump(250)
	_check(no_grp_blocked and player.GetSkillLevel(1) == 0,
		"live G4 [Exit #2]: skill-up is refused before choosing a skill group (UI + server)",
		"group=%d skill1_lv=%d" % [net.GetMainActorSkillGroup(), player.GetSkillLevel(1)])

	# Choose skill group 1 (Body Warrior) -> click real '+' slot button in CharacterWindow -> skill 1 goes 0 -> 1
	await _send_chat_via_ui("/setjob 1")
	var got_grp := await _pump_until(
		func(): return net.GetMainActorSkillGroup() == 1 and player.GetSkillIndex(1) == 1 and player.GetStatus(player.SKILL_ACTIVE) > 0,
		6000)
	_check(got_grp, "live G4 [Exit #2]: /setjob 1 sets skill group 1 with active skill points",
		"group=%d idx1=%d pts=%d" % [net.GetMainActorSkillGroup(), player.GetSkillIndex(1), player.GetStatus(player.SKILL_ACTIVE)])
	if got_grp:
		iface.wndCharacter.RefreshSkill()
		await _pump(80)
		var active_page: Object = iface.wndCharacter.skillPageDict.get("ACTIVE")
		var slot1_ptr: Variant = active_page.hWnd.GetSlotPointer(1) if (active_page != null and active_page.hWnd != null) else null
		var plus_btn: Object = slot1_ptr.pSlotButton if slot1_ptr != null else null
		_check(plus_btn != null and plus_btn.IsShow(),
			"live G4 [Exit #2]: CharacterWindow SKILL tab shows '+' button after joining skill group")
		if plus_btn != null and plus_btn.IsShow():
			await _click(plus_btn)
			var sk1_up := await _pump_until(func(): return player.GetSkillLevel(1) >= 1, 5000)
			_check(sk1_up, "live G4 [Exit #2]: clicking skill '+' button increments real server skill 1 via GC_SKILL_LEVEL_NEW",
				"skill1_lv=%d" % player.GetSkillLevel(1))

	await _send_chat_via_ui("/all_skill_master")
	var got_skills := await _pump_until(func(): return player.GetSkillLevel(1) >= 20 or player.GetSkillGrade(1) >= 1, 6000)
	_check(got_skills, "live G4: /all_skill_master syncs master skills via GC_SKILL_LEVEL_NEW",
		"skill1_lv=%d grade=%d" % [player.GetSkillLevel(1), player.GetSkillGrade(1)])

	await _send_key(KEY_N)
	await _pump(80)
	_check(iface.wndCharacter.GetState() == "QUEST", "live G4: N switches wndCharacter to QUEST tab")
	await _send_key(KEY_N)
	await _pump(80)

	# 5. G4 Exit Criteria #3 & #4: Multi-cell 2x1 Sword+9 placement, Spirit Stone socket fill via AttachMetinDialog,
	#    Item Move (CG_ITEM_MOVE), QuickSlots (CG_QUICKSLOT_ADD/SWAP/DEL), and Drop+Pickup (CG_ITEM_DROP2/PICKUP)
	await _send_chat_via_ui("/item 19 1")
	await _send_chat_via_ui("/item 19 1")
	await _send_chat_via_ui("/item 11299 1")
	await _send_chat_via_ui("/item 27003 10")
	await _send_chat_via_ui("/item 28030 1")
	var got_items := await _pump_until(
		func():
			return _find_all_inv_slots(19).size() >= 2 \
				and _find_inv_slot(11299) >= 0 \
				and _find_inv_slot(27003) >= 0 \
				and _find_custom_inv_slot(28030) >= 0,
		8000)
	_check(got_items, "live G4: /item grants 2x Sword+9 (19), Armor (11299), Red Potion L (27003), Spirit Stone (28030 in CustomInv)")

	await _send_key(KEY_I)
	await _pump(120)
	_check(iface.wndInventory != null and iface.wndInventory.IsShow(), "live G4: I opens wndInventory")

	var sword_slots := _find_all_inv_slots(19)
	var s1: int = sword_slots[0] if sword_slots.size() >= 1 else -1
	var s2: int = sword_slots[1] if sword_slots.size() >= 2 else -1
	item.SelectItem(19)
	var s19_size: Array = item.GetItemSize()
	var multi_cell_ok: bool = s1 >= 0 and s2 >= 0 and int(s19_size[1]) == 2 \
		and s2 != s1 and s2 != s1 + 5 and player.GetItemIndex(s1 + 5) == 0
	_check(multi_cell_ok,
		"live G4 [Exit #3]: 2-cell Sword+9 reserves cells (s1, s1+5) without overlap in inventory grid",
		"s1=%d s2=%d size=%s below_s1=%d" % [s1, s2, str(s19_size), player.GetItemIndex(s1 + 5) if s1 >= 0 else -1])

	if s1 >= 0 and iface.wndInventory != null and iface.wndInventory.wndItem != null:
		var slot_p: Array = iface.wndInventory.wndItem.GetGlobalPosition()
		var sx: int = int(slot_p[0]) + (s1 % 5) * 32 + 16
		var sy: int = int(slot_p[1]) + (s1 / 5) * 32 + 16
		await _move_mouse(sx, sy)
		await _pump(80)
		var tt_shown: bool = iface.tooltipItem != null and iface.tooltipItem.IsShow()
		_check(tt_shown, "live G4: hovering Sword+9 slot opens uiToolTip.ItemToolTip")
		await _click_grid_slot(iface.wndInventory.wndItem, s1, 5, MOUSE_BUTTON_RIGHT)
		var equipped_weapon := await _pump_until(
			func(): return player.GetItemIndex(player.EQUIPMENT, item.EQUIPMENT_WEAPON) == 19, 6000)
		_check(equipped_weapon, "live G4: right-clicking Sword+9 equips it via CG_ITEM_USE -> GC_ITEM_SET + GC_CHARACTER_UPDATE",
			"eq_weapon=%d actor_weapon=%d" % [player.GetItemIndex(player.EQUIPMENT, item.EQUIPMENT_WEAPON), main_inst.GetPart(CInstanceBase.PART_WEAPON)])

	# Exit Criterion #4: drag Spirit Stone (28030 in CustomInventory Stones tab) onto Sword+9 (s2) -> AttachMetinDialog -> Accept -> socket filled!
	var stone_slot := _find_custom_inv_slot(28030)
	if s2 >= 0 and stone_slot >= 0 and iface.wndInventory != null and iface.wndInventory.wndItem != null:
		var sock0_before: int = player.GetItemMetinSocket(s2, 0)
		_check(sock0_before == 1, "live G4 [Exit #4]: Sword+9 starts with open metin socket 0 (value=1)",
			"sock0=%d" % sock0_before)
		await _send_key(KEY_U)
		await _pump(100)
		if iface.wndCustomInventory != null and iface.wndCustomInventory.IsShow():
			if iface.wndCustomInventory.btnCategory.size() > 1:
				await _click(iface.wndCustomInventory.btnCategory[1])
				await _pump(80)
			var stone_local: int = stone_slot - (item.CUSTOM_INVENTORY_SLOT_START + 1 * item.CUSTOM_INVENTORY_MAX_NUM)
			if stone_local >= 0 and stone_local < item.CUSTOM_INVENTORY_PAGE_SIZE:
				await _click_grid_slot(iface.wndCustomInventory.wndItem, stone_local, 5, MOUSE_BUTTON_LEFT)
				await _pump(80)
			await _send_key(KEY_U)
			await _pump(80)
		await _click_grid_slot(iface.wndInventory.wndItem, s2, 5, MOUSE_BUTTON_LEFT)
		var attach_open := await _pump_until(
			func(): return iface.wndInventory.attachMetinDialog != null and iface.wndInventory.attachMetinDialog.IsShow(),
			5000)
		_check(attach_open, "live G4 [Exit #4]: dropping Spirit Stone onto Sword+9 opens uiAttachMetin.AttachMetinDialog")
		if attach_open:
			var accept_btn: Object = iface.wndInventory.attachMetinDialog.GetChild("AcceptButton")
			await _click(accept_btn)
			var sock_filled := await _pump_until(
				func(): return player.GetItemMetinSocket(s2, 0) != 1 and player.GetItemIndex(stone_slot) == 0,
				6000)
			var sock0_after: int = player.GetItemMetinSocket(s2, 0)
			_check(sock_filled and (sock0_after == 28030 or sock0_after == 28960),
				"live G4 [Exit #4]: confirming AttachMetinDialog fills weapon socket via CG_ITEM_USE_TO_ITEM -> GC_ITEM_SET",
				"sock0=%d->%d" % [sock0_before, sock0_after])
	# Item Move (CG_ITEM_MOVE -> GC_ITEM_SET) on 2-cell Sword+9
	var dst_slot := _find_empty_2cell_slot()
	if s2 >= 0 and dst_slot >= 0 and iface.wndInventory != null and iface.wndInventory.wndItem != null:
		await _click_grid_slot(iface.wndInventory.wndItem, s2, 5, MOUSE_BUTTON_LEFT)
		await _pump(80)
		await _click_grid_slot(iface.wndInventory.wndItem, dst_slot, 5, MOUSE_BUTTON_LEFT)
		var moved_ok := await _pump_until(
			func(): return player.GetItemIndex(dst_slot) == 19 and player.GetItemIndex(s2) == 0,
			5000)
		_check(moved_ok, "live G4 [Exit #3]: dragging 2-cell Sword+9 moves it via CG_ITEM_MOVE -> GC_ITEM_SET",
			"src=%d->%d dst=%d->%d" % [s2, player.GetItemIndex(s2), dst_slot, player.GetItemIndex(dst_slot)])
		if moved_ok:
			s2 = dst_slot

	# QuickSlot Add / Swap / Use / Delete (CG_QUICKSLOT_ADD/SWAP/DEL -> GC_QUICKSLOT_ADD/SWAP/DEL)
	var pot_slot := _find_inv_slot(27003)
	if pot_slot >= 0 and iface.wndTaskBar != null and iface.wndTaskBar.quickslot.size() > 0:
		var qs_bar: Object = iface.wndTaskBar.quickslot[0]
		await _click_grid_slot(iface.wndInventory.wndItem, pot_slot, 5, MOUSE_BUTTON_LEFT)
		await _pump(80)
		await _click_grid_slot(qs_bar, 0, 4, MOUSE_BUTTON_LEFT)
		var qs_added := await _pump_until(
			func():
				var q: Array = player.GetLocalQuickSlot(0)
				return int(q[0]) == player.SLOT_TYPE_INVENTORY and int(q[1]) == pot_slot,
			5000)
		_check(qs_added, "live G4: dragging Red Potion L onto QuickSlot 0 syncs via CG_QUICKSLOT_ADD -> GC_QUICKSLOT_ADD",
			"qs0=%s" % str(player.GetLocalQuickSlot(0)))
		if qs_added:
			await _click_grid_slot(qs_bar, 0, 4, MOUSE_BUTTON_LEFT)
			await _pump(80)
			await _click_grid_slot(qs_bar, 1, 4, MOUSE_BUTTON_LEFT)
			var qs_swapped := await _pump_until(
				func():
					var q0: Array = player.GetLocalQuickSlot(0)
					var q1: Array = player.GetLocalQuickSlot(1)
					return int(q0[0]) == 0 and int(q1[0]) == player.SLOT_TYPE_INVENTORY and int(q1[1]) == pot_slot,
				5000)
			_check(qs_swapped, "live G4: moving QuickSlot 0 -> 1 syncs via CG_QUICKSLOT_SWAP -> GC_QUICKSLOT_SWAP",
				"qs0=%s qs1=%s" % [str(player.GetLocalQuickSlot(0)), str(player.GetLocalQuickSlot(1))])
			await _click_grid_slot(qs_bar, 1, 4, MOUSE_BUTTON_RIGHT)
			await _pump(150)
			# Delete QuickSlot 1 purely via UI drag-off onto empty viewport (game.py:1556 -> CG_QUICKSLOT_DEL)
			await _click_grid_slot(qs_bar, 1, 4, MOUSE_BUTTON_LEFT)
			await _pump(80)
			await _click_xy(180, 220, MOUSE_BUTTON_LEFT)
			var qs_deleted := await _pump_until(func(): return int(player.GetLocalQuickSlot(1)[0]) == 0, 5000)
			_check(qs_deleted, "live G4: dragging QuickSlot 1 off to viewport clears slot via CG_QUICKSLOT_DEL -> GC_QUICKSLOT_DEL",
				"qs1=%s" % str(player.GetLocalQuickSlot(1)))

	# Item Drop (CG_ITEM_DROP2 -> GC_ITEM_GROUND_ADD) & Pickup via Z (CG_ITEM_PICKUP -> GC_ITEM_GROUND_DEL + GC_ITEM_SET)
	if s2 >= 0 and iface.wndInventory != null and iface.wndInventory.wndItem != null:
		var py_item := CPythonItem.Instance()
		var gnd_before: int = py_item.m_GroundItemInstanceMap.size()
		await _click_grid_slot(iface.wndInventory.wndItem, s2, 5, MOUSE_BUTTON_LEFT)
		await _pump(80)
		await _click_xy(180, 220, MOUSE_BUTTON_LEFT)
		var drop_dlg_open := await _pump_until(
			func(): return gw.itemDropQuestionDialog != null and gw.itemDropQuestionDialog.IsShow(),
			5000)
		_check(drop_dlg_open, "live G4: clicking viewport with attached Sword+9 opens QuestionDialogItem")
		if drop_dlg_open:
			await _click(gw.itemDropQuestionDialog.acceptButton)
			var dropped_ok := await _pump_until(
				func(): return player.GetItemIndex(s2) == 0 and py_item.m_GroundItemInstanceMap.size() > gnd_before,
				6000)
			_check(dropped_ok, "live G4: accepting drop sends CG_ITEM_DROP2 -> GC_ITEM_GROUND_ADD",
				"slot=%d ground=%d->%d" % [player.GetItemIndex(s2), gnd_before, py_item.m_GroundItemInstanceMap.size()])
			await _send_key(KEY_I)
			await _pump(80)
			if dropped_ok:
				await _send_key(KEY_Z)
				var picked_ok := await _pump_until(
					func(): return _find_inv_slot(19) >= 0 and py_item.m_GroundItemInstanceMap.size() <= gnd_before,
					6000)
				_check(picked_ok, "live G4: pressing Z picks up ground Sword+9 via CG_ITEM_PICKUP -> GC_ITEM_GROUND_DEL + GC_ITEM_SET",
					"inv_slot=%d ground=%d" % [_find_inv_slot(19), py_item.m_GroundItemInstanceMap.size()])
		else:
			await _send_key(KEY_I)
			await _pump(80)
	else:
		await _send_key(KEY_I)
		await _pump(80)

	# Invisibility affect toggle (GC_AFFECT_ADD + GC_CHARACTER_UPDATE)
	main_inst = chrmgr.GetMainInstancePtr()
	await _send_chat_via_ui("/invisible")
	var got_invis := await _pump_until(
		func():
			var cur_m: CInstanceBase = chrmgr.GetMainInstancePtr()
			return cur_m != null and cur_m.IsAffect(CInstanceBase.AFFECT_INVISIBILITY),
		5000)
	_check(got_invis, "live G4: /invisible sets AFFECT_INVISIBILITY via GC_AFFECT_ADD / GC_CHARACTER_UPDATE")
	await _send_chat_via_ui("/invisible")
	var invis_cleared := await _pump_until(
		func():
			var cur_m: CInstanceBase = chrmgr.GetMainInstancePtr()
			return cur_m != null and not cur_m.IsAffect(CInstanceBase.AFFECT_INVISIBILITY),
		5000)
	_check(invis_cleared, "live G4: second /invisible clears AFFECT_INVISIBILITY via GC_AFFECT_REMOVE")
	# 7. G4 Horse, Emotion, Notice, BigNotice, Minimap/Log Toggles
	await _send_chat_via_ui("/horse_level %s 21" % char_name)
	await _pump(200)
	await _send_chat_via_ui("/horse_summon")
	await _pump(250)
	await _send_chat_via_ui("/clap")
	await _pump(150)
	await _send_chat_via_ui("/notice LiveG45Notice")
	var got_notice := await _pump_until(
		func(): return iface.tipBoard != null and iface.tipBoard.IsShow(), 5000)
	_check(got_notice, "live G4: /notice opens uiTip.TipBoard via GC_CHAT(NOTICE)")
	await _send_chat_via_ui("/big_notice LiveG45Big")
	var got_big := await _pump_until(
		func(): return iface.bigBoard != null and iface.bigBoard.IsShow(), 5000)
	_check(got_big, "live G4: /big_notice opens uiTip.BigBoard via GC_CHAT(BIG_NOTICE)")
	await _send_key(KEY_M)
	var got_atlas := await _pump_until(
		func(): return iface.wndMiniMap != null and iface.wndMiniMap.AtlasWindow != null and iface.wndMiniMap.AtlasWindow.IsShow(),
		3000)
	_check(got_atlas, "live G4: M opens uiMiniMap.AtlasWindow")
	await _send_key(KEY_M)
	await _pump(80)
	await _send_key(KEY_L)
	var got_chatlog := await _pump_until(
		func(): return iface.wndChatLog != null and iface.wndChatLog.IsShow(),
		3000)
	_check(got_chatlog, "live G4: L opens uiChat.ChatLogWindow")
	await _send_key(KEY_L)
	await _pump(80)

	# 8. G5 Safebox & Mall (ADR-0005): /click_safebox -> ShowMeSafeboxPassword -> PasswordDialog -> argon2id check -> GC_SAFEBOX_SIZE -> wndSafebox
	await _send_chat_via_ui("/click_safebox")
	var pwd_open := await _pump_until(func(): return iface.dlgPassword != null and iface.dlgPassword.IsShow(), 6000)
	_check(pwd_open, "live G5: /click_safebox opens uiSafebox.PasswordDialog")
	if pwd_open:
		await _type("000000")
		await _send_key(KEY_ENTER, 0x0D)
		var sb_open := await _pump_until(func(): return iface.wndSafebox != null and iface.wndSafebox.IsShow(), 6000)
		_check(sb_open, "live G5: PasswordDialog '000000' -> real argon2id check -> GC_SAFEBOX_SIZE opens wndSafebox")
		if sb_open:
			iface.wndSafebox.Close()
			await _pump(120)

	await _send_chat_via_ui("/click_mall")
	var mall_pwd := await _pump_until(func(): return iface.dlgPassword != null and iface.dlgPassword.IsShow(), 6000)
	_check(mall_pwd, "live G5: /click_mall opens uiSafebox.PasswordDialog for Mall")
	if mall_pwd:
		await _type("000000")
		await _send_key(KEY_ENTER, 0x0D)
		var mall_open := await _pump_until(func(): return iface.wndMall != null and iface.wndMall.IsShow(), 6000)
		_check(mall_open, "live G5: Mall PasswordDialog '000000' -> GC_MALL_OPEN opens wndMall")
		if mall_open:
			iface.wndMall.Close()
			await _pump(120)

	# 9. G5 NPC Shop via REAL 3D viewport click on General Store (9003) -> CG_ON_CLICK -> GC_SHOP -> Buy slot 0
	var existing_9007: Dictionary = {}
	for v_k in chrmgr.m_kAliveInstMap.keys():
		var inst_k: CInstanceBase = chrmgr.m_kAliveInstMap[v_k]
		if inst_k != null and inst_k.GetRace() == 9007:
			existing_9007[int(v_k)] = true
	await _send_chat_via_ui("/mob 9007")
	var npc_vid_box: Array = [0]
	var got_npc := await _pump_until(
		func():
			for v_k in chrmgr.m_kAliveInstMap.keys():
				var iv := int(v_k)
				if existing_9007.has(iv):
					continue
				var inst_k: CInstanceBase = chrmgr.m_kAliveInstMap[v_k]
				if inst_k != null and inst_k.GetRace() == 9007:
					npc_vid_box[0] = iv
					return true
			return false,
		8000)
	var npc_vid: int = int(npc_vid_box[0])
	var npc_inst: CInstanceBase = chrmgr.GetInstancePtr(npc_vid) if npc_vid > 0 else null
	_check(got_npc and npc_inst != null, "live G5: /mob 9007 spawns stocked Shop NPC VID=%d" % npc_vid)
	if npc_inst != null:
		_check(not npc_inst.m_DefendingPointInstanceList.is_empty(),
			"live G5: Shop NPC 9007 loaded real .msm defending spheres (%d)" % npc_inst.m_DefendingPointInstanceList.size())
		# Orient camera toward Shop NPC 9007, unproject its .msm defending sphere, and left-click on viewport
		var cam_node2: Object = CPythonApplication.Instance()._GetCurrentCamera()
		var cam3d2: Camera3D = cam_node2.get("camera") as Camera3D if cam_node2 != null else null
		if cam3d2 != null and is_instance_valid(cam3d2):
			var sp0: Vector3 = npc_inst._TransformAttachingSphereWorldM2(npc_inst.m_DefendingPointInstanceList[0]) if not npc_inst.m_DefendingPointInstanceList.is_empty() else npc_inst.NEW_GetPixelPosition()
			var npc_gpos: Vector3 = CInstanceBase.Metin2ToGodotPos(sp0)
			var main_gpos: Vector3 = CInstanceBase.Metin2ToGodotPos(main_inst.NEW_GetPixelPosition())
			var to_npc: Vector3 = npc_gpos - main_gpos
			if to_npc.length_squared() > 0.001 and cam_node2.has_method("SetCameraState"):
				var yaw_to_npc: float = rad_to_deg(atan2(-to_npc.x, -to_npc.z))
				cam_node2.call("SetCameraState", 900.0, 22.0, yaw_to_npc)
				await _pump(80)
			if not cam3d2.is_position_behind(npc_gpos):
				var npc_screen: Vector2 = cam3d2.unproject_position(npc_gpos)
				await _click_xy(int(npc_screen.x), int(npc_screen.y), MOUSE_BUTTON_LEFT)
		var shop_open := await _pump_until(
			func(): return iface.dlgShop != null and iface.dlgShop.IsShow() and shop.GetItemID(0) > 0,
			6000)
		_check(shop_open, "live G5: clicking 3D Shop NPC 9007 opens uiShop.ShopDialog via ray->.msm sphere->CG_ON_CLICK->GC_SHOP",
			"picked=%d open=%s item0=%d" % [chrmgr.OLD_GetPickedInstanceVID(), str(iface.dlgShop.IsShow() if iface.dlgShop != null else false), shop.GetItemID(0)])
		if shop_open and iface.dlgShop.itemSlotWindow != null:
			var gold_before_buy: int = player.GetElk()
			await _click_grid_slot(iface.dlgShop.itemSlotWindow, 0, 5, MOUSE_BUTTON_RIGHT)
			var bought := await _pump_until(func(): return player.GetElk() < gold_before_buy, 5000)
			_check(bought, "live G5: right-clicking shop slot 0 buys item from real Rust server",
				"gold %d -> %d" % [gold_before_buy, player.GetElk()])
			if iface.dlgShop.titleBar != null and iface.dlgShop.titleBar.btnClose != null:
				await _click(iface.dlgShop.titleBar.btnClose)
			var shop_closed := await _pump_until(func(): return not iface.dlgShop.IsShow(), 4000)
			_check(shop_closed, "live G5: clicking ShopDialog close button sends CG_SHOP(END) and closes dlgShop")
		if iface.wndInventory != null and iface.wndInventory.IsShow():
			await _send_key(KEY_I)
			await _pump(80)
	# 10. G5 Guild (/makeguild + Alt+G), Messenger (Alt+M), Dragon Soul (O), Switchbot (F5), CustomInv (U), System (ESC)
	await _send_chat_via_ui("/makeguild G45Guild")
	var got_guild := await _pump_until(
		func(): return player.GetGuildID() > 0 and guild.GetGuildName(player.GetGuildID()) == "G45Guild",
		6000)
	_check(got_guild, "live G5: /makeguild G45Guild creates guild via GC_GUILD",
		"gid=%d name=%s" % [player.GetGuildID(), guild.GetGuildName(player.GetGuildID())])

	await _send_key(KEY_G, 0, false, true)
	await _pump(120)
	_check(iface.wndGuild != null and iface.wndGuild.IsShow(), "live G5: Alt+G opens wndGuild")
	await _send_key(KEY_G, 0, false, true)
	await _pump(80)

	await _send_key(KEY_M, 0, false, true)
	await _pump(120)
	_check(iface.wndMessenger != null and iface.wndMessenger.IsShow(), "live G5: Alt+M opens wndMessenger")
	await _send_key(KEY_M, 0, false, true)
	await _pump(80)

	await _send_key(KEY_O)
	await _pump(120)
	_check(iface.wndDragonSoul != null and iface.wndDragonSoul.IsShow(), "live G5: O opens wndDragonSoul")
	await _send_key(KEY_O)
	await _pump(80)

	await _send_key(KEY_F5)
	await _pump(120)
	_check(iface.wndSwitchbot != null and iface.wndSwitchbot.IsShow(), "live G5: F5 opens wndSwitchbot")
	await _send_key(KEY_F5)
	await _pump(80)

	await _send_key(KEY_U)
	await _pump(120)
	_check(iface.wndCustomInventory != null and iface.wndCustomInventory.IsShow(), "live G5: U opens wndCustomInventory")
	await _send_key(KEY_U)
	await _pump(80)

	await _send_chat_via_ui("/open_global_rank")
	await _pump(200)
	await _send_chat_via_ui("/dungeon_info")
	await _pump(200)
	if iface.wndDungeonTrack != null and iface.wndDungeonTrack.IsShow():
		iface.wndDungeonTrack.Close()
		await _pump(80)
	_check(ns.IsOnline(), "live G5: /open_global_rank and /dungeon_info handled cleanly")
	# Close TargetBoard if still showing from earlier target selection (in Metin2, ESC closes TargetBoard first).
	if gw.targetBoard != null and gw.targetBoard.IsShow():
		await _send_key(KEY_ESCAPE)
		await _pump_until(func(): return not gw.targetBoard.IsShow(), 3000)
	# Clean ESC precondition: collect any visible windows with OnPressEscapeKey for diagnostics, then one ESC opens uiSystem.SystemDialog.
	var _vis_esc: PackedStringArray = []
	var _walk_esc: Array = [CWindowManager.Instance().m_pRootWindow]
	while not _walk_esc.is_empty():
		var w: CWindow = _walk_esc.pop_back()
		if w == null or not w.IsShow():
			continue
		var po: Object = w.m_poHandler.get_ref() if w.m_poHandler != null else null
		if po != null and po.has_method("OnPressEscapeKey"):
			_vis_esc.append("%s(%s)" % [w.GetName(), str(po.get_script().resource_path.get_file() if po.get_script() != null else "obj")])
		for ch in w.m_pChildList:
			_walk_esc.append(ch)
	await _send_key(KEY_ESCAPE)
	var sys_opened := await _pump_until(func(): return iface.dlgSystem != null and iface.dlgSystem.IsShow(), 4000)
	_check(sys_opened, "live G4/G5: single ESC with clean HUD opens uiSystem.SystemDialog",
		"vis_esc=%s lock=%s" % [",".join(_vis_esc), str(CWindowManager.Instance().m_pLockWindow)])
	if sys_opened:
		await _send_key(KEY_ESCAPE)
		await _pump(80)
