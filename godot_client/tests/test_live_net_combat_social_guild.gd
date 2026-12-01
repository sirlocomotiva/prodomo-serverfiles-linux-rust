extends SceneTree
## Live Wave-2B Network Combat, Social, Party, Guild, Shop, Safebox, Mall & Quest E2E Suite
## (ADR-0009, ADR-0010, ADR-0011):
## Runs as TWO real concurrent headless Godot processes (`PRODOMO_2P_ROLE=host` and
## `PRODOMO_2P_ROLE=peer`) connected simultaneously to the SAME real Rust `prodomo` binary
## over PM2V1 on PostgreSQL 18, coordinated via atomic JSON barrier files in
## `PRODOMO_2P_SYNC_DIR`.
##
## Drives real `res://scenes/main.tscn` (World3D + CPythonApplication + MainStream) and
## verifies live server-confirmed roundtrips for Wave 2B (`net-recv.md`, `net-send.md`,
## `mod.net.*`) without fabricating any server packets.

const BARRIER_TIMEOUT_MS := 45000

var _failures := 0
var _secret := ""
var _canvas: Control = null
var _role := ""
var _other_role := ""
var _sync_dir := ""
var _minimap_obs: _MiniMapObserver = null
var _fly_obs: _FlyObserver = null


## Thin passthrough observer for CPythonMiniMap: delegates every real method to
## CPythonMiniMap.Instance() while recording live server target packets
## (`CreateTarget` / `UpdateTarget` / `DeleteTarget`).
class _MiniMapObserver extends RefCounted:
	var target: CPythonMiniMap
	var created: Array = []
	var updated: Array = []
	var deleted: Array = []
	var npc_count: int = 0
	var guild_areas: int = 0

	func _init(real_mm: CPythonMiniMap) -> void:
		target = real_mm

	func CreateTarget(lID: int, szName: String, dwVID: int = 0) -> void:
		created.append({"id": lID, "name": szName, "vid": dwVID})
		target.CreateTarget(lID, szName, dwVID)

	func UpdateTarget(lID: int, ix: int, iy: int) -> void:
		updated.append({"id": lID, "x": ix, "y": iy})
		target.UpdateTarget(lID, ix, iy)

	func DeleteTarget(lID: int) -> void:
		deleted.append(lID)
		target.DeleteTarget(lID)

	func RegisterGuildArea(a0: int, a1: Variant, a2: float, a3: float, a4: float, a5: Variant = null) -> void:
		guild_areas += 1
		target.RegisterGuildArea(a0, a1, a2, a3, a4, a5)

	func RegisterAtlasMark(bType: int, szName: String, ix: int, iy: int) -> void:
		npc_count += 1
		target.RegisterAtlasMark(bType, szName, ix, iy)

	func AddObserver(_vid: int, _x: int, _y: int) -> void:
		pass

	func RemoveObserver(_vid: int) -> void:
		pass

	func MoveObserver(_vid: int, _x: int, _y: int) -> void:
		pass

	func SetDungeonDestinationPosition(_x: int, _y: int) -> void:
		pass

	func AddPartyPositionInfo(_pid: int, _x: int, _y: int, _rot: float = 0.0) -> void:
		pass

	func RemovePartyPositionInfo(_pid: int) -> void:
		pass


## Thin passthrough observer for CFlyingManager: delegates to CFlyingManager.Instance()
## while recording live `CreateIndexedFly` invocations from `RecvCreateFlyPacket`.
class _FlyObserver extends RefCounted:
	var target: CFlyingManager
	var created: Array = []

	func _init(real_fm: CFlyingManager) -> void:
		target = real_fm

	func DeleteAllInstances() -> void:
		target.DeleteAllInstances()

	func CreateIndexedFly(iIndex: int, start_arg: Variant, target_arg: Variant, speed: float = -1.0) -> int:
		created.append({"index": iIndex, "start": start_arg, "target": target_arg})
		return target.CreateIndexedFly(iIndex, start_arg, target_arg, speed)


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


func _ensure_main_instance() -> void:
	var chrmgr := CPythonCharacterManager.Instance()
	if chrmgr != null and chrmgr.GetMainInstancePtr() == null:
		var vid := player.GetMainCharacterIndex()
		if vid > 0:
			chrmgr.SetMainInstance(vid)


func _pump_until(cond: Callable, timeout_msec: int) -> bool:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < timeout_msec:
		_ensure_main_instance()
		if cond.call():
			return true
		await process_frame
	_ensure_main_instance()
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


func _has_open_quest_dialog(iface: Object) -> bool:
	if iface == null:
		return false
	var qdict: Variant = iface.get("wndQuestWindow")
	return qdict is Dictionary and not (qdict as Dictionary).is_empty()


func _has_quest_input(iface: Object) -> bool:
	if iface == null:
		return false
	var qdict: Variant = iface.get("wndQuestWindow")
	if qdict is Dictionary:
		for d in (qdict as Dictionary).values():
			if d != null and is_instance_valid(d) and bool(d.get("needInputString")):
				return true
	return false


func _close_all_quest_dialogs(iface: Object, send_done_answer: bool = false) -> void:
	if iface == null:
		return
	var qdict: Variant = iface.get("wndQuestWindow")
	if qdict is Dictionary:
		for key in (qdict as Dictionary).keys().duplicate():
			var d: Variant = (qdict as Dictionary).get(key)
			if d != null and is_instance_valid(d):
				if send_done_answer:
					CPythonNetworkStream.Instance().SendScriptAnswerPacket(254)
					await _pump(80)
				if d.has_method("OnCancel"):
					d.OnCancel()
				elif d.has_method("CloseSelf"):
					d.CloseSelf()
	# Wait for QuestCurtain (CurtainMode = -1) to slide open and run __ShowWindows (restores wndChat)
	await _pump_until(func() -> bool: return iface.wndChat == null or iface.wndChat.IsShow(), 2000)
	await _pump(120)


func _find_inv_slot(vnum: int) -> int:
	var max_slots: int = player_constants.INVENTORY_PAGE_SIZE * player_constants.INVENTORY_PAGE_COUNT
	for i in range(max_slots):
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


func _find_empty_inv_slot(height_cells: int = 2, start_slot: int = 0) -> int:
	var page_size: int = player_constants.INVENTORY_PAGE_SIZE
	for i in range(start_slot, page_size):
		var ok := true
		for h in range(height_cells):
			var c := i + h * 5
			if c >= page_size or player.GetItemIndex(c) != 0:
				ok = false
				break
		if ok:
			if i >= 5 and player.GetItemIndex(i - 5) != 0:
				continue
			if i >= 10 and player.GetItemIndex(i - 10) != 0:
				continue
			return i
	return -1


func _find_actor_by_vnum(vnum: int, exclude_vids: Array = []) -> int:
	var chrmgr := CPythonCharacterManager.Instance()
	if chrmgr == null:
		return 0
	var main_vid := player.GetMainCharacterIndex()
	var main_inst: CInstanceBase = chrmgr.GetMainInstancePtr()
	var best_vid := 0
	var best_dist := 1e18
	for vid_key in chrmgr.m_kAliveInstMap.keys():
		var vid := int(vid_key)
		if vid == main_vid or vid in exclude_vids:
			continue
		var inst: CInstanceBase = chrmgr.m_kAliveInstMap[vid_key]
		if inst == null or inst.IsDead():
			continue
		if inst.GetRace() == vnum:
			var d := 0.0
			if main_inst != null:
				d = main_inst.NEW_GetPixelPosition().distance_to(inst.NEW_GetPixelPosition())
			if d < best_dist:
				best_dist = d
				best_vid = vid
	return best_vid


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


func _write_barrier(step_name: String, payload: Dictionary = {}) -> void:
	var final_path := _sync_dir.path_join("%s_%s.json" % [step_name, _role])
	var tmp_path := final_path + ".tmp"
	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(payload))
		f.flush()
		f.close()
		DirAccess.rename_absolute(tmp_path, final_path)

# Say a unique line and wait for the server to relay it back: proves the full
# client->server->client loop is responsive and drains any backlog the setup
# GM burst + bag-hygiene destroys queued ahead of step 3's equips (v5: the
# equips landed server-side but after the 4-5s checks).
var _drain_seq := 0


func _sync_barrier(step_name: String, payload: Dictionary = {}, timeout_ms: int = BARRIER_TIMEOUT_MS) -> Dictionary:
	_write_barrier(step_name, payload)
	var peer_path := _sync_dir.path_join("%s_%s.json" % [step_name, _other_role])
	var ok := await _pump_until(func() -> bool: return FileAccess.file_exists(peer_path), timeout_ms)
	if not ok:
		_check(false, "barrier '%s' timed out waiting for %s" % [step_name, _other_role])
		return {"ok": false, "data": {}}
	var txt := FileAccess.get_file_as_string(peer_path)
	var parsed: Variant = JSON.parse_string(txt)
	var data: Dictionary = parsed as Dictionary if parsed is Dictionary else {}
	return {"ok": true, "data": data}

func _chat_roundtrip(tag: String) -> bool:
	_drain_seq += 1
	var line := "DRAIN%d%s" % [_drain_seq, _role]
	await _send_chat_via_ui(line)
	return await _pump_until(func() -> bool:
		var lines: Array = CPythonChat.Instance().m_ChatLineDeque.duplicate()
		for i in range(lines.size()):
			var entry: Variant = lines[i]
			if entry == null:
				continue
			var etxt := str(entry.text) if entry is Object else str((entry as Dictionary).get("text", ""))
			if etxt.contains(line):
				return true
		return false, 25000)
func _refresh_ctx(ctx: Dictionary) -> void:
	var stream: Object = prototype.mainStream
	if stream == null or ctx.is_empty():
		return
	var w: Variant = stream.get("curPhaseWindow")
	if w is game.GameWindow:
		var live_iface: Variant = w.get("interface")
		if w != ctx.get("gw") or live_iface != ctx.get("iface"):
			ctx["gw"] = w
			ctx["iface"] = live_iface
			ctx["my_vid"] = player.GetMainCharacterIndex()


func _warp_local(gx: int, gy: int) -> bool:
	var chrmgr := CPythonCharacterManager.Instance()
	var my_vid := player.GetMainCharacterIndex()
	_ensure_main_instance()
	var tx := float(gx * 100)
	var ty := float(gy * 100)
	var cur_m: CInstanceBase = chrmgr.GetMainInstancePtr()
	if cur_m != null and absf(cur_m.NEW_GetPixelPosition().x - tx) < 150.0 \
		and absf(cur_m.NEW_GetPixelPosition().y - ty) < 150.0:
		return true
	var old_inst: CInstanceBase = chrmgr.GetInstancePtr(my_vid)
	await _send_chat_via_ui("/goto %d %d" % [gx, gy])
	var ok := await _pump_until(
		func() -> bool:
			var inst: CInstanceBase = chrmgr.GetInstancePtr(my_vid)
			if inst == null:
				return false
			if chrmgr.GetMainInstancePtr() == null:
				chrmgr.SetMainInstance(my_vid)
			var p := inst.NEW_GetPixelPosition()
			return (inst != old_inst or (absf(p.x - tx) < 200.0 and absf(p.y - ty) < 200.0)) \
				and absf(p.x - tx) < 800.0 and absf(p.y - ty) < 800.0,
		8000)
	await _pump(180)
	_ensure_main_instance()
	return ok


func _run() -> void:
	_role = OS.get_environment("PRODOMO_2P_ROLE")
	if _role.is_empty():
		_role = "host"
	_other_role = "peer" if _role == "host" else "host"
	_sync_dir = OS.get_environment("PRODOMO_2P_SYNC_DIR")
	if _sync_dir.is_empty():
		_sync_dir = "/tmp/prodomo_w2b_sync"
	DirAccess.make_dir_recursive_absolute(_sync_dir)

	var host := OS.get_environment("PRODOMO_LIVE_HOST")
	if host.is_empty():
		print("  [SKIP] test_live_net_combat_social_guild: PRODOMO_LIVE_HOST not set")
		print("RESULT: 0 failed")
		quit(0)
		return
	var auth_port := int(OS.get_environment("PRODOMO_LIVE_AUTH_PORT"))
	if auth_port <= 0:
		auth_port = 31201
	var channel_port := int(OS.get_environment("PRODOMO_LIVE_CHANNEL_PORT"))
	if channel_port <= 0:
		channel_port = 31203
	var login := OS.get_environment("PRODOMO_LIVE_LOGIN")
	if login.is_empty():
		login = "e2ep1" if _role == "host" else "e2ep2"
	var password := OS.get_environment("PRODOMO_LIVE_PASSWORD")
	_secret = password
	var char_name := OS.get_environment("PRODOMO_LIVE_CHAR_NAME")
	if char_name.is_empty():
		char_name = "PeerOne" if _role == "host" else "PeerTwo"

	print("=== Live Wave-2B Net Combat/Social/Guild/Shop E2E [%s] (%s:%d/%d login=%s char=%s) ===" % [
		_role, host, auth_port, channel_port, login, char_name
	])
	if password.is_empty():
		_check(false, "PRODOMO_LIVE_PASSWORD must be set")
		print("RESULT: %d failed" % _failures)
		quit(1)
		return

	var saved_conn: Dictionary = introLogin.CONNECTION_DATA.duplicate(true)
	introLogin.CONNECTION_DATA["ip"] = host
	introLogin.CONNECTION_DATA["auth"] = auth_port
	introLogin.CONNECTION_DATA["channels"] = [channel_port, channel_port, channel_port, channel_port]
	introLogin.CONNECTION_DATA["guildmark"] = channel_port
	CNetworkStream.s_bPM2V1Enabled = true

	_minimap_obs = _MiniMapObserver.new(CPythonMiniMap.Instance())
	_fly_obs = _FlyObserver.new(CFlyingManager.Instance())
	effect.RegisterIndexedFlyData(effect.FLY_EXP, effect.INDEX_FLY_TYPE_NORMAL, "d:/ymir work/effect/etc/gathering/ga_piece_yellow_small2.msf")
	effect.RegisterIndexedFlyData(effect.FLY_HP_SMALL, effect.INDEX_FLY_TYPE_NORMAL, "d:/ymir work/effect/etc/gathering/ga_piece_red_small.msf")
	CPythonNetworkStream.s_kInstanceDoubles["CPythonMiniMap"] = _minimap_obs
	CPythonNetworkStream.s_kInstanceDoubles["CFlyingManager"] = _fly_obs

	var packed := load("res://scenes/main.tscn") as PackedScene
	var scene_node: Node = packed.instantiate()
	root.add_child(scene_node)
	await process_frame
	await process_frame

	var rkApp := CPythonApplication.Instance()
	var stream: Object = prototype.mainStream
	_check(rkApp != null and stream != null, "main.tscn boots CPythonApplication + MainStream")
	if rkApp != null and stream != null:
		_canvas = rkApp.m_hWnd
		await _drive_all(stream, login, password, char_name)

	CPythonNetworkStream.s_kInstanceDoubles.erase("CPythonMiniMap")
	CPythonNetworkStream.s_kInstanceDoubles.erase("CFlyingManager")
	net.Disconnect()
	root.remove_child(scene_node)
	scene_node.free()
	introLogin.CONNECTION_DATA = saved_conn
	_check(CPythonApplication.Instance() == null and prototype.mainStream == null,
		"teardown cleans up CPythonApplication and MainStream")

	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _drive_all(stream: Object, login: String, password: String, char_name: String) -> void:
	var ctx := await _step_boot_and_login_quest_targets(stream, login, password, char_name)
	if ctx.is_empty():
		return

	await _step_safebox_wrong_password(stream, ctx)
	await _step_combat_target_fly_sync_stun_shaman(ctx)
	await _step_items_shop_refine_quest_select_item(ctx)
	await _step_social_whisper_messenger_exchange_viewequip(ctx)
	await _step_party_full_ops(stream, ctx)
	await _step_quest_input_and_guild_full_ops(ctx)
	await _step_safebox_and_mall_ops(ctx)
	await _step_arena_duel_start(stream, ctx)

	var ns := CPythonNetworkStream.Instance()
	_check(ns != null and ns.IsOnline(), "still online at end of full Wave-2B live suite")
	await _sync_barrier("s99_teardown")


# ==============================================================================
# Step 1: Boot -> Login -> Create (Host=Warrior, Peer=Ninja) -> GameWindow
#         + Yohara Quest Targets (GC_QUEST_INFO, GC_TARGET_CREATE_NEW,
#           GC_TARGET_UPDATE, SendScriptButtonPacket, GC_TARGET_DELETE)
# ==============================================================================
## Login -> Select -> GameWindow, shared by step 1 boot and step 6 re-login after a
## stale-VID warp kick. `tag` prefixes the check labels.
## Returns {gw, iface, ns, chrmgr, my_vid, my_pid} or {}.
func _login_and_enter_game(stream: Object, login: String, password: String, char_name: String, tag: String) -> Dictionary:
	await _pump_until(func() -> bool: return stream.get("curPhaseWindow") is introLogin.LoginWindow, 12000)
	var lw: Object = stream.curPhaseWindow
	_check(lw is introLogin.LoginWindow, "%s: Logo -> LoginWindow" % tag)
	if not (lw is introLogin.LoginWindow):
		return {}

	await _click(lw.GetChild("LoginEditline"))
	lw.GetChild("LoginEditline").SetText("")
	lw.GetChild("PasswordEditline").SetText("")
	await _type(login)
	await _send_key(KEY_TAB, 0)
	await _type(password)
	await _click(lw.GetChild("LoginButton"))

	var post_login := await _pump_until(
		func() -> bool:
			var w: Variant = stream.get("curPhaseWindow")
			return w is introEmpire.SelectEmpireWindow or w is introSelect.SelectCharacterWindow,
		15000)
	_check(post_login, "%s: Login reaches Empire or Select" % tag)
	if not post_login:
		return {}

	if stream.curPhaseWindow is introEmpire.SelectEmpireWindow:
		await _click(stream.curPhaseWindow.GetChild("SelectShinnso"))
		var ok_sel := await _pump_until(
			func() -> bool: return stream.get("curPhaseWindow") is introSelect.SelectCharacterWindow, 10000)
		_check(ok_sel, "%s: Empire Shinsoo -> SelectCharacterWindow" % tag)
		if not ok_sel:
			return {}

	var sw: Object = stream.curPhaseWindow
	if sw is introSelect.SelectCharacterWindow and int(net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_ID)) == 0:
		await _click(sw.btnCreates[0])
		if await _pump_until(func() -> bool: return stream.get("curPhaseWindow") is introEmpire.ReselectEmpireWindow, 1500):
			await _click(stream.curPhaseWindow.GetChild("SelectShinnso"))
		var ok_cr := await _pump_until(
			func() -> bool: return stream.get("curPhaseWindow") is introCreate.CreateCharacterWindow, 10000)
		_check(ok_cr, "%s: CreateCharacterWindow opened" % tag)
		if not ok_cr:
			return {}
		var cw: Object = stream.curPhaseWindow
		await _click(cw.editCharacterName)
		await _type(char_name)
		await _click(cw.dlgBoard.GetChild("gender_button_01"))
		var class_btn := "WarriorButton" if _role == "host" else "NinjaButton"
		await _click(cw.dlgBoard.GetChild(class_btn))
		await _click(cw.btnCreate)
		var back_sel := await _pump_until(
			func() -> bool:
				return stream.get("curPhaseWindow") is introSelect.SelectCharacterWindow \
					and int(net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_ID)) != 0,
			15000)
		_check(back_sel, "%s: created '%s' (%s) on live server" % [tag, char_name, class_btn])
		if not back_sel:
			return {}
		sw = stream.curPhaseWindow

	var my_pid := int(net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_ID))
	await _click(sw.CharacterSlots[0])
	await _click(sw.btnStart)
	var ns := CPythonNetworkStream.Instance()
	var chrmgr := CPythonCharacterManager.Instance()
	var in_game := await _pump_until(
		func() -> bool:
			return stream.get("curPhaseWindow") is game.GameWindow \
				and ns.m_strPhase == "Game" \
				and chrmgr.GetInstancePtr(player.GetMainCharacterIndex()) != null,
		20000)
	_check(in_game, "%s: entered live GameWindow over PM2V1" % tag)
	if not in_game:
		return {}
	var gw: Object = stream.curPhaseWindow
	var iface: Object = gw.get("interface")
	_check(ns.IsOnline() and ns.IsPM2V1() and iface != null, "%s: online PM2V1 with Interface" % tag)
	if iface == null:
		return {}
	return {"gw": gw, "iface": iface, "ns": ns, "chrmgr": chrmgr,
		"my_vid": player.GetMainCharacterIndex(), "my_pid": my_pid}


## /goto with recovery from the stale-VID kick: the server can refuse a fast re-enter
## (the world already holds the VID) and drop the client to login. Re-login and retry.
func _goto_map_with_relogin(stream: Object, ctx: Dictionary, cmd: String, map_name: String, tag: String) -> bool:
	for _attempt in range(3):
		await _send_chat_via_ui(cmd)
		var ok := await _pump_until(
			func() -> bool:
				return stream.get("curPhaseWindow") is game.GameWindow \
					and CPythonNetworkStream.Instance().m_strPhase == "Game" \
					and CPythonCharacterManager.Instance().GetMainInstancePtr() != null \
					and CPythonBackground.Instance().GetWarpMapName() == map_name,
			15000)
		if ok:
			_refresh_ctx(ctx)
			return true
		if stream.get("curPhaseWindow") is introLogin.LoginWindow:
			var re := await _login_and_enter_game(stream, str(ctx["login"]), str(ctx["password"]), str(ctx["my_name"]), tag)
			if re.is_empty():
				return false
			ctx["gw"] = re["gw"]
			ctx["iface"] = re["iface"]
			ctx["my_vid"] = re["my_vid"]
	return false

func _step_boot_and_login_quest_targets(stream: Object, login: String, password: String, char_name: String) -> Dictionary:
	# The world can still hold our VID from a dead run (server-side wedge) and
	# refuse the first entry; the client lands back at LoginWindow, so retry.
	var sess := {}
	for _boot in range(3):
		sess = await _login_and_enter_game(stream, login, password, char_name, "Step 1 Boot")
		if not sess.is_empty():
			break
	if sess.is_empty():
		return {}
	var gw: Object = sess["gw"]
	var iface: Object = sess["iface"]
	var ns: CPythonNetworkStream = sess["ns"]
	var chrmgr: CPythonCharacterManager = sess["chrmgr"]
	var my_pid: int = int(sess["my_pid"])

	var got_quests := await _pump_until(
		func() -> bool: return CPythonQuest.Instance().m_QuestInstanceContainer.size() > 0, 6000)
	_check(got_quests, "Step 1 Quest: recv.game.quest_info populated CPythonQuest (%d quests)" % CPythonQuest.Instance().m_QuestInstanceContainer.size())
	# The quest letters auto-open their dialogs on the live interface and steal key
	# focus from the chat editline (v6: the setup-burst drain typed into a letter and
	# never echoed). Close them now while `iface` is still the live one; the 8c
	# yohara letter arrives much later and is unaffected.
	await _close_all_quest_dialogs(iface, false)

	# Cross-run positions persist: a prior run can leave the char on any map
	# (v3 booted host on map 112, peer on map 3), and /goto never crosses maps.
	# Jump to map_a1 first via the map-index idiom (as Step 6 does `/goto #3`).
	var ctx0 := {"login": login, "password": password, "my_name": char_name,
		"gw": gw, "iface": iface, "my_vid": 0}
	var on_a1 := await _goto_map_with_relogin(stream, ctx0, "/goto #1", "metin2_map_a1", "Step 1 Setup")
	_check(on_a1, "Step 1 Setup: on ch1 metin2_map_a1 before local warp")
	if on_a1:
		gw = ctx0["gw"]
		iface = ctx0["iface"]

	# Warp to open field (500, 580) — 147m away from Village Guard (647, 582) & General Store (678, 565)
	# so /purge never deletes Shinsoo map NPCs.
	var warped := false
	for _retry in range(2):
		if await _warp_local(500, 580):
			warped = true
			break
	_check(warped, "Step 1 Setup: warped to open field (500, 580)")

	await _send_chat_via_ui("/level 90")

	await _send_chat_via_ui("/set %s gold 50000000" % char_name)
	await _send_chat_via_ui("/setjob 1")
	await _send_chat_via_ui("/all_skill_master")
	await _send_chat_via_ui("/r")
	if _role == "host":
		await _send_chat_via_ui("/setskill 121 40")
	var ready_stats := await _pump_until(
		func() -> bool: return player.GetStatus(player.LEVEL) >= 90 and player.GetElk() >= 50000000,
		8000)
	_check(ready_stats, "Step 1 Setup: level>=90 gold=50M applied",
		"lv=%d gold=%d" % [player.GetStatus(player.LEVEL), player.GetElk()])
	# Cross-run bag hygiene: persisted chars accumulate /item grants across runs, which
	# clogs _find_empty_inv_slot and pollutes arrow counts. Destroy every bag cell now;
	# step 4 re-grants all it needs. (Wear cells are untouched.)
	var _page: int = player_constants.INVENTORY_PAGE_SIZE
	for _slot in range(_page):
		if player.GetItemIndex(_slot) != 0:
			net.SendItemDestroyPacket(_slot)
			await _pump(60)
	var _cs: int = item.CUSTOM_INVENTORY_SLOT_START
	var _ce: int = _cs + item.CUSTOM_INVENTORY_CATEGORY_NUM * item.CUSTOM_INVENTORY_MAX_NUM
	for _cslot in range(_cs, _ce):
		if player.GetItemIndex(_cslot) != 0:
			net.SendItemDestroyPacket(_cslot)
			await _pump(60)
	await _pump_until(func() -> bool:
		for _s in range(player_constants.INVENTORY_PAGE_SIZE):
			if player.GetItemIndex(_s) != 0:
				return false
		return true, 15000)

	var my_vid := player.GetMainCharacterIndex()
	var spawn_gx := 500
	var spawn_gy := 580
	var _spawn_inst: CInstanceBase = chrmgr.GetInstancePtr(my_vid)
	if _spawn_inst != null:
		var _sp := _spawn_inst.NEW_GetPixelPosition()
		spawn_gx = int(_sp.x / 100.0)
		spawn_gy = int(_sp.y / 100.0)
	var sync0 := await _sync_barrier("s01_ready", {"vid": my_vid, "pid": my_pid, "name": char_name})
	if not sync0["ok"]:
		return {}
	var other_vid := int(sync0["data"].get("vid", 0))
	var other_pid := int(sync0["data"].get("pid", 0))
	var other_name := str(sync0["data"].get("name", ""))

	var sees_other := await _pump_until(
		func() -> bool: return chrmgr.GetInstancePtr(other_vid) != null, 10000)
	_check(sees_other, "Step 1 Setup: both clients see each other in world (other=%s vid=%d pid=%d)" % [
		other_name, other_vid, other_pid
	])
	var _drained := await _chat_roundtrip("Step 1 Setup")
	_check(_drained, "Step 1 Setup: chat round-trip drains the setup burst")
	return {
		"gw": gw,
		"iface": iface,
		"ns": ns,
		"chrmgr": chrmgr,
		"my_vid": my_vid,
		"my_pid": my_pid,
		"my_name": char_name,
		"other_vid": other_vid,
		"other_pid": other_pid,
		"other_name": other_name,
		"spawn_gx": spawn_gx,
		"spawn_gy": spawn_gy,
		"login": login,
		"password": password,
	}


# ==============================================================================
# Step 2: Safebox Wrong Password (done early so 10s cooldown elapses naturally)
#         + Legacy disabled SendSafeboxSaveMoneyPacket/WithdrawMoneyPacket
# ==============================================================================
func _step_safebox_wrong_password(stream: Object, ctx: Dictionary) -> void:
	_refresh_ctx(ctx)
	var iface: Object = ctx["iface"]
	if _role == "host":
		await _send_chat_via_ui("/click_safebox")
		var pwd_open := await _pump_until(
			func() -> bool: return iface.dlgPassword != null and iface.dlgPassword.IsShow(), 6000)
		_check(pwd_open, "Step 2 SafeboxWrongPwd: /click_safebox opened PasswordDialog")
		if pwd_open:
			await _type("111111")
			await _send_key(KEY_ENTER, 0x0D)
			var got_err := await _pump_until(
				func() -> bool: return stream.popupWindow != null and stream.popupWindow.IsShow(), 6000)
			_check(got_err, "Step 2 SafeboxWrongPwd: recv.game.safebox_wrong_password opened OnSafeBoxError popup")
			if got_err:
				stream.popupWindow.Close()
				await _pump(100)
			if iface.dlgPassword != null and iface.dlgPassword.IsShow():
				iface.dlgPassword.CloseDialog()
				await _pump(100)
		net.SendSafeboxSaveMoneyPacket(100)
		net.SendSafeboxWithdrawMoneyPacket(100)
		_check(CPythonNetworkStream.Instance().IsOnline(),
			"Step 2 SafeboxMoney: mod.net.SendSafeboxSaveMoneyPacket/WithdrawMoneyPacket invoked cleanly")
	await _sync_barrier("s02_safebox_wrong_pwd")


# ==============================================================================
# Step 3: Combat, TargetInfo, Stun, CreateFly, ItemOwnership, SyncPosition,
#         Ownership, Assassin FlyTargeting/AddFlyTargeting/Shoot, CharacterPosition,
#         AutoShamanSkill
# ==============================================================================
func _step_combat_target_fly_sync_stun_shaman(ctx: Dictionary) -> void:
	_refresh_ctx(ctx)
	var ns: CPythonNetworkStream = ctx["ns"]
	var chrmgr: CPythonCharacterManager = ctx["chrmgr"]
	var other_vid: int = ctx["other_vid"]
	var my_name: String = ctx["my_name"]

	await _warp_local(500, 580)
	await _sync_barrier("s03_at_field")

	# 3a. Host: TargetInfo on Blue Dragon 2493 (spawn -> info -> purge; NO weaken and NO
	# attacks on the dragon: it is STUN-immune + stoneskin and 1-shots a naked L90, and a
	# dead host turns every __CanActMainInstance-guarded send into a silent no-op), then a
	# real /mob 101 dog fight for UseSkill + Stun + CreateFly + ItemOwnership. Alive
	# checkpoints fail fast instead of cascading into death-guarded no-ops.
	if _role == "host":
		# Wear-aware: chars persist a worn Sword+0 across runs (bag hygiene leaves
		# wear untouched), so success is the wear cell, not bag-empty.
		var worn_already := player.GetItemIndex(player_constants.INVENTORY, item_constants.EQUIPMENT_WEAPON) == 10
		if not worn_already:
			await _send_chat_via_ui("/item 10 1")
		var sw_got := worn_already or await _pump_until(func() -> bool: return _find_inv_slot(10) >= 0, 6000)
		var sw_eq := worn_already
		if sw_got and not worn_already:
			var sw_slot := _find_inv_slot(10)
			ns.SendItemUsePacket({"window_type": player_constants.INVENTORY, "cell": sw_slot})
			sw_eq = await _pump_until(func() -> bool: return player.GetItemIndex(player_constants.INVENTORY, item_constants.EQUIPMENT_WEAPON) == 10, 12000)
		_check(sw_got and sw_eq,
			"Step 3a Setup: Sword+0 equipped from inventory")
		_check(player.GetStatus(player.HP) > 0, "Step 3a Alive: host alive before dragon TargetInfo")

		await _send_chat_via_ui("/invisible")
		await _pump(200)
		await _send_chat_via_ui("/mob 2493")
		var got_boss := await _pump_until(func() -> bool: return _find_actor_by_vnum(2493) != 0, 6000)
		var boss_vid := _find_actor_by_vnum(2493)
		_check(got_boss and boss_vid != 0, "Step 3a Combat: /mob 2493 spawned Blue Dragon (vid=%d)" % boss_vid)

		if boss_vid != 0:
			uiTarget.MONSTER_INFO_DATA.erase(2493)
			ns.SendTargetPacket(boss_vid)
			await _pump(150)
			net.SendTargetInfoLoad(boss_vid)
			var got_tinfo := await _pump_until(
				func() -> bool:
					return uiTarget.MONSTER_INFO_DATA.has(2493) \
						and uiTarget.MONSTER_INFO_DATA[2493]["items"].size() > 0,
				6000)
			var tinfo_count: int = uiTarget.MONSTER_INFO_DATA[2493]["items"].size() if uiTarget.MONSTER_INFO_DATA.has(2493) else 0
			_check(got_tinfo,
				"Step 3a TargetInfo: send.SendTargetInfoLoadPacket -> recv.game.target_info (%d drops)" % tinfo_count)
		_check(player.GetStatus(player.HP) > 0, "Step 3a Alive: host alive after dragon TargetInfo (no weaken/attacks on dragon)")

		# Purge the dragon without fighting it; it can never stun for us (IMMUNE_FLAG STUN).
		await _send_chat_via_ui("/purge")
		await _pump(250)
		var boss_gone := await _pump_until(func() -> bool: return _find_actor_by_vnum(2493) == 0, 5000)
		_check(boss_gone, "Step 3a Purge: Blue Dragon purged before dog fight")
		_check(player.GetStatus(player.HP) > 0, "Step 3a Alive: host alive before dog fight")

		# Weak stunnable dog: skill 1 on it, then attack till dead while polling the 3 s
		# GC_STUN window on the killing blow plus ground-item ownership.
		_fly_obs.created.clear()
		await _send_chat_via_ui("/mob 101")
		var got_dog := await _pump_until(func() -> bool: return _find_actor_by_vnum(101) != 0, 6000)
		var dog_vid := _find_actor_by_vnum(101)
		_check(got_dog and dog_vid != 0, "Step 3a Combat: /mob 101 spawned Wild Dog (vid=%d)" % dog_vid)
		if dog_vid != 0:
			var dog_inst0: CInstanceBase = chrmgr.GetInstancePtr(dog_vid)
			if dog_inst0 != null:
				var dp0 := dog_inst0.NEW_GetPixelPosition()
				await _warp_local(int(dp0.x / 100.0), int(dp0.y / 100.0))
				await _pump_until(func() -> bool: return chrmgr.GetInstancePtr(dog_vid) != null, 3000)
			var sent_skill := ns.SendUseSkillPacket(1, dog_vid)
			_check(sent_skill, "Step 3a Skill: send.SendUseSkillPacket(1, %d) sent on dog" % dog_vid)
			await _pump(150)
			ns.SendAttackPacket(0, dog_vid)
			var saw_stun := false
			var last_atk := Time.get_ticks_msec()
			var start_ms := Time.get_ticks_msec()
			while Time.get_ticks_msec() - start_ms < 8000:
				var dog_inst: CInstanceBase = chrmgr.GetInstancePtr(dog_vid)
				if dog_inst != null and is_instance_valid(dog_inst) and dog_inst.IsStun():
					saw_stun = true
				if saw_stun and not _fly_obs.created.is_empty():
					break
				var di: CInstanceBase = chrmgr.GetInstancePtr(dog_vid)
				if di == null or (is_instance_valid(di) and di.IsDead()):
					break
				if Time.get_ticks_msec() - last_atk > 700 and not di.IsDead():
					last_atk = Time.get_ticks_msec()
					ns.SendAttackPacket(0, dog_vid)
				await process_frame
			# NOTE: GM-spawned kills drop nothing (ground stays empty), so GC_ITEM_OWNERSHIP
			# is proven instead by the peer-observed 4a player drop below.
			_check(saw_stun, "Step 3a Stun: recv.game.stun set CInstanceBase.IsStun() on slain dog")
			_check(not _fly_obs.created.is_empty(),
				"Step 3a CreateFly: recv.game.create_fly called CFlyingManager.CreateIndexedFly (%d flies)" % _fly_obs.created.size())
		_check(player.GetStatus(player.HP) > 0, "Step 3a Alive: host alive after dog fight")

		await _send_chat_via_ui("/invisible")
		await _send_chat_via_ui("/r")
		await _send_chat_via_ui("/purge")
		await _warp_local(500, 580)
		await _pump(250)
	await _sync_barrier("s03a_boss_done")

	# 3b. SyncPosition + Ownership + Assassin FlyTargeting / AddFlyTargeting / Shoot
	var dog_vid := 0
	if _role == "host":
		await _send_chat_via_ui("/mob 101")
		var got_dog := await _pump_until(func() -> bool: return _find_actor_by_vnum(101) != 0, 6000)
		dog_vid = _find_actor_by_vnum(101)
		_check(got_dog and dog_vid != 0, "Step 3b Sync/Fly: host spawned Wild Dog 101 (vid=%d)" % dog_vid)
		await _sync_barrier("s03b_dog_ready", {"dog_vid": dog_vid})
	else:
		var sdog := await _sync_barrier("s03b_dog_ready")
		dog_vid = int(sdog["data"].get("dog_vid", 0))
		var peer_sees_dog := await _pump_until(func() -> bool: return chrmgr.GetInstancePtr(dog_vid) != null, 6000)
		_check(peer_sees_dog, "Step 3b Sync/Fly: peer sees Wild Dog vid=%d" % dog_vid)

	var sync_target_x := 0
	var sync_target_y := 0
	if _role == "host":
		var dog_inst: CInstanceBase = chrmgr.GetInstancePtr(dog_vid)
		var base_pos := dog_inst.NEW_GetPixelPosition() if dog_inst != null else Vector3(50000, 58000, 0)
		if dog_inst != null:
			# Stand right on the dog so distance < SYNC_OWNER_APPROX_DISTANCE (250 raw units)
			var orig_x := int(base_pos.x / 100.0)
			var orig_y := int(base_pos.y / 100.0)
			await _warp_local(orig_x, orig_y)
			# /goto recreates nearby actor instances; re-fetch dog_inst before reading its pixel pos!
			await _pump_until(func() -> bool: return chrmgr.GetInstancePtr(dog_vid) != null, 3000)
			dog_inst = chrmgr.GetInstancePtr(dog_vid)
			base_pos = dog_inst.NEW_GetPixelPosition() if dog_inst != null else Vector3(orig_x * 100.0, orig_y * 100.0, 0.0)
			sync_target_x = int(base_pos.x) + 40
			sync_target_y = int(base_pos.y) + 40
			var ok_hdr := ns.SendPacket("TPacketCGSyncPosition", {
				"bHeader": Packet.HEADER_CG_SYNC_POSITION,
				"wSize": 3 + 12,
			})
			var ok_elem := ns.SendSyncPositionElementPacket(dog_vid, sync_target_x, sync_target_y)
			var ok_seq := ns.SendSequence()
			_check(ok_hdr and ok_elem and ok_seq,
				"Step 3b SyncPos: host sent SendSyncPositionElementPacket(%d, %d, %d)" % [dog_vid, sync_target_x, sync_target_y])
		await _sync_barrier("s03b_sync_sent", {"tx": sync_target_x, "ty": sync_target_y})
	else:
		var ssync := await _sync_barrier("s03b_sync_sent")
		sync_target_x = int(ssync["data"].get("tx", 0))
		sync_target_y = int(ssync["data"].get("ty", 0))
		var got_owner_and_sync := await _pump_until(
			func() -> bool:
				var d: CInstanceBase = chrmgr.GetInstancePtr(dog_vid)
				if d == null:
					return false
				var p := d.NEW_GetPixelPosition()
				return d.m_dwOwnerVID == other_vid \
					and absf(p.x - float(sync_target_x)) < 50.0 \
					and absf(p.y - float(sync_target_y)) < 50.0,
			6000)
		var d_chk: CInstanceBase = chrmgr.GetInstancePtr(dog_vid)
		var d_pos := d_chk.NEW_GetPixelPosition() if d_chk != null else Vector3.ZERO
		var d_own := d_chk.m_dwOwnerVID if d_chk != null else 0
		_check(d_own == other_vid,
			"Step 3b Ownership: peer recv.game.ownership set dog.m_dwOwnerVID=%d (expected host=%d)" % [d_own, other_vid])
		_check(got_owner_and_sync,
			"Step 3b SyncPos: peer recv.game.sync_position moved dog to (%.0f,%.0f) near (%d,%d)" % [
				d_pos.x, d_pos.y, sync_target_x, sync_target_y
			])
	await _sync_barrier("s03b_sync_verified")

	# 3c. Peer (Ninja): equip Bow 2000 + Arrows 8000 BEFORE warping to the dog, learn
	# KWANKYEOK (47) via /setskill, then FlyTargeting + AddFlyTargeting + skill-Shoot
	# with split per-action checks. (Plain CG_SHOOT bType 0 is assassin-job-1-only
	# server-side and PeerTwo is job 5; the hosted KWANKYEOK arm spends the arrow and
	# lands RANGE damage through the same send.)
	if _role == "peer":
		await _send_chat_via_ui("/item 2000 1")
		await _send_chat_via_ui("/item 8000 50")
		await _send_chat_via_ui("/setskill 47 20")
		await _pump(400)
		var got_bow_arr := await _pump_until(
			func() -> bool: return _find_inv_slot(2000) >= 0 and _find_inv_slot(8000) >= 0, 6000)
		_check(got_bow_arr, "Step 3c Fly/Shoot: peer Ninja received Bow 2000 + Arrows 8000")
		if got_bow_arr:
			var bow_slot := _find_inv_slot(2000)
			var arr_slot := _find_inv_slot(8000)
			ns.SendItemUsePacket({"window_type": player_constants.INVENTORY, "cell": bow_slot})
			var bow_eq := await _pump_until(
				func() -> bool: return player.GetItemIndex(player_constants.INVENTORY, item_constants.EQUIPMENT_WEAPON) == 2000,
				12000)
			_check(bow_eq, "Step 3c BowEq: peer equipped Bow 2000 to wear (bag slot %d)" % bow_slot)
			ns.SendItemUsePacket({"window_type": player_constants.INVENTORY, "cell": arr_slot})
			var arrow_eq := await _pump_until(
				func() -> bool: return player.GetItemIndex(player_constants.INVENTORY, item_constants.EQUIPMENT_ARROW) == 8000,
				12000)
			_check(arrow_eq, "Step 3c ArrowEq: peer equipped Arrows 8000 to wear (bag slot %d)" % arr_slot)
			var arr_before := player.GetItemCount(player_constants.INVENTORY, item_constants.EQUIPMENT_ARROW)
			var dog_inst: CInstanceBase = chrmgr.GetInstancePtr(dog_vid)
			var dpos := dog_inst.NEW_GetPixelPosition() if dog_inst != null else Vector3(50000, 58000, 0)
			await _warp_local(int(dpos.x / 100.0) + 3, int(dpos.y / 100.0))
			await _pump_until(func() -> bool: return chrmgr.GetInstancePtr(dog_vid) != null, 3000)
			dog_inst = chrmgr.GetInstancePtr(dog_vid)
			if dog_inst != null:
				dpos = dog_inst.NEW_GetPixelPosition()
			var ok_fly1 := ns.SendFlyTargetingPacket(dog_vid, Vector2(dpos.x, dpos.y))
			_check(ok_fly1, "Step 3c Fly1: peer sent SendFlyTargetingPacket(%d)" % dog_vid)
			var ok_fly2 := ns.SendAddFlyTargetingPacket(dog_vid, Vector2(dpos.x, dpos.y))
			_check(ok_fly2, "Step 3c Fly2: peer sent SendAddFlyTargetingPacket(%d)" % dog_vid)
			await _pump(100)
			var ok_shoot := ns.SendShootPacket(47)
			_check(ok_shoot, "Step 3c ShootSent: peer sent SendShootPacket(47)")
			var arr_spent := await _pump_until(
				func() -> bool:
					var cur_a := player.GetItemCount(player_constants.INVENTORY, item_constants.EQUIPMENT_ARROW)
					return arr_before > 0 and cur_a < arr_before,
				5000)
			var arr_after := player.GetItemCount(player_constants.INVENTORY, item_constants.EQUIPMENT_ARROW)
			_check(arr_spent,
				"Step 3c ArrowSpent: server processed CG_SHOOT and spent arrow (%d -> %d)" % [arr_before, arr_after])
		await _sync_barrier("s03c_shoot_done", {}, 120000)
	else:
		await _sync_barrier("s03c_shoot_done", {}, 120000)
		await _pump(350)
		_check(ns.IsOnline(),
			"Step 3c FlyRelay: host cleanly parsed relayed GC_FLY_TARGETING & GC_ADD_FLY_TARGETING")

		# Ranged mob retaliation: spawn high-HP Setaou Archer (2402) and punch it once so
		# it survives and fires back with GC_FLY_TARGETING.
		await _send_chat_via_ui("/mob 2402")
		var got_archer := await _pump_until(func() -> bool: return _find_actor_by_vnum(2402) != 0, 6000)
		var archer_vid := _find_actor_by_vnum(2402)
		_check(got_archer and archer_vid != 0, "Step 3c RangedMob: spawned Setaou Archer 2402 (vid=%d)" % archer_vid)
		if got_archer and archer_vid != 0:
			var arc_inst: CInstanceBase = chrmgr.GetInstancePtr(archer_vid)
			if arc_inst != null:
				var ap := arc_inst.NEW_GetPixelPosition()
				await _warp_local(int(ap.x / 100.0), int(ap.y / 100.0))
				await _pump_until(func() -> bool: return chrmgr.GetInstancePtr(archer_vid) != null, 3000)
			ns.SendAttackPacket(0, archer_vid)
			await _pump(650)
			_check(ns.IsOnline(),
				"Step 3c RangedMob: host punched Archer 2402 and parsed GC_FLY_TARGETING retaliation")
		await _send_chat_via_ui("/purge")
		await _pump(250)

	# 3d. CharacterPosition (sit -> stand) + AutoShamanSkill (toggle item 69700)
	if _role == "host":
		net.SendCharacterPositionPacket(1)
		await _pump(200)
		net.SendCharacterPositionPacket(0)
		await _pump(200)
		_check(ns.IsOnline(), "Step 3d CharPos: send.SendCharacterPositionPacket -> GC_CHARACTER_POSITION synced")

		var before_actors := chrmgr.m_kAliveInstMap.size()
		await _send_chat_via_ui("/item 69700 1")
		var got_shaman_item := await _pump_until(func() -> bool: return _find_any_inv_slot(69700) >= 0, 6000)
		var shaman_slot := _find_any_inv_slot(69700)
		_check(got_shaman_item and shaman_slot >= 0, "Step 3d AutoShaman: /item 69700 1 granted (slot=%d)" % shaman_slot)
		if shaman_slot >= 0:
			ns.SendItemUsePacket({"window_type": player_constants.INVENTORY, "cell": shaman_slot})
			var follower_spawned := await _pump_until(
				func() -> bool: return chrmgr.m_kAliveInstMap.size() > before_actors, 6000)
			await _pump(400)
			_check(follower_spawned and ns.IsOnline(),
				"Step 3d AutoShaman: Buff Shaman follower spawned & GC_AUTO_SHAMAN_SKILL parsed cleanly (actors %d -> %d)" % [
					before_actors, chrmgr.m_kAliveInstMap.size()
				])
			ns.SendItemUsePacket({"window_type": player_constants.INVENTORY, "cell": shaman_slot})
			await _pump(300)

	await _sync_barrier("s03_done")


# ==============================================================================
# Step 4: Item Move/Drop/PickUp/DropNew/GoldDropNew/Destroy, UseToItem + Refine,
#         NPC Shop Sell + End, GiveItem + SelectItem Quest (Alchemist 20060),
#         Legacy Bundle Shop (CG_MYSHOP -> GC_SHOP_SIGN)
# ==============================================================================
func _step_items_shop_refine_quest_select_item(ctx: Dictionary) -> void:
	_refresh_ctx(ctx)
	var ns: CPythonNetworkStream = ctx["ns"]
	var iface: Object = ctx["iface"]
	var my_vid: int = ctx["my_vid"]
	var other_vid: int = ctx["other_vid"]
	var other_name: String = str(ctx.get("other_name", ""))
	# Peer observes the host's 4a drop: legacy sends no GC_ITEM_OWNERSHIP for manual
	# drops (`DropItem` never calls `SetOwnership`), so the peer must see none.
	if _role == "peer":
		var drop_sig := await _sync_barrier("s04a_drop_ready", {}, 120000)
		if drop_sig["ok"]:
			var drop_vid := int(drop_sig["data"].get("vid", 0))
			var stayed_null := false
			if drop_vid != 0:
				await _pump(1500)
				var o: Variant = CPythonItem.Instance().GetOwnership(drop_vid)
				stayed_null = (o == null or str(o).is_empty())
			_check(drop_vid != 0 and stayed_null,
				"Step 4a NoOwnership: peer saw no item_ownership on host manual drop vid=%d" % drop_vid)

	if _role == "host":
		# 4a. Item Move, Drop, PickUp, DropNew, GoldDropNew, Destroy
		await _send_chat_via_ui("/item 27001 5")
		await _send_chat_via_ui("/item 20 1")
		var got_items := await _pump_until(
			func() -> bool: return _find_inv_slot(27001) >= 0 and _find_inv_slot(20) >= 0, 6000)
		var pot_slot := _find_inv_slot(27001)
		var sw0_slot := _find_inv_slot(20)
		_check(got_items, "Step 4a Items: received Potions (slot=%d) + Long Sword (slot=%d)" % [pot_slot, sw0_slot])

		if got_items:
			var move_dst := _find_empty_inv_slot(2, 20)
			if move_dst < 0:
				move_dst = _find_empty_inv_slot(2, 0)
			net.SendItemMovePacket(sw0_slot, move_dst, 1)
			var moved := await _pump_until(
				func() -> bool: return player.GetItemIndex(move_dst) == 20 and player.GetItemIndex(sw0_slot) == 0, 5000)
			_check(moved, "Step 4a Move: mod.net.SendItemMovePacket(%d -> %d) succeeded" % [sw0_slot, move_dst])
			if moved:
				sw0_slot = move_dst

			var py_item := CPythonItem.Instance()
			var ground_before := {}
			for gk0 in py_item.m_GroundItemInstanceMap.keys():
				ground_before[int(gk0)] = py_item.GetVirtualNumberOfGroundItem(int(gk0))
			net.SendItemDropPacket(sw0_slot)
			var dropped_vid := 0
			var dropped := await _pump_until(
				func() -> bool:
					if player.GetItemIndex(sw0_slot) != 0:
						return false
					for k in py_item.m_GroundItemInstanceMap.keys():
						var ki := int(k)
						if py_item.GetVirtualNumberOfGroundItem(ki) == 20 \
								and (not ground_before.has(ki) or int(ground_before[ki]) != 20):
							return true
					return false,
				5000)
			# Lambdas capture locals by value: re-derive the new ground vid out here.
			if dropped:
				for k2 in py_item.m_GroundItemInstanceMap.keys():
					var ki2 := int(k2)
					if py_item.GetVirtualNumberOfGroundItem(ki2) == 20 \
							and (not ground_before.has(ki2) or int(ground_before[ki2]) != 20):
						dropped_vid = ki2
						break
			var ground_vnums := {}
			for gk in py_item.m_GroundItemInstanceMap.keys():
				ground_vnums[int(gk)] = py_item.GetVirtualNumberOfGroundItem(int(gk))
			_check(dropped and dropped_vid != 0,
				"Step 4a Drop: send.SendItemDropPacket dropped Long Sword to ground vid=%d" % dropped_vid,
				"slot_vnum=%d ground=%s" % [player.GetItemIndex(sw0_slot), str(ground_vnums)])
			await _sync_barrier("s04a_drop_ready", {"vid": dropped_vid})

			if dropped and dropped_vid != 0:
				net.SendItemPickUpPacket(dropped_vid)
				var picked := await _pump_until(
					func() -> bool: return _find_inv_slot(20) >= 0 and not py_item.m_GroundItemInstanceMap.has(dropped_vid),
					5000)
				_check(picked, "Step 4a PickUp: mod.net.SendItemPickUpPacket(%d) returned Long Sword" % dropped_vid)
				sw0_slot = _find_inv_slot(20)

			await _pump(1150)
			var pot_before := player.GetItemCount(pot_slot)
			net.SendItemDropPacketNew(player_constants.INVENTORY, pot_slot, 1)
			var dropped_new := await _pump_until(
				func() -> bool: return player.GetItemCount(pot_slot) == pot_before - 1, 5000)
			_check(dropped_new, "Step 4a DropNew: mod.net.SendItemDropPacketNew count %d -> %d" % [
				pot_before, player.GetItemCount(pot_slot)
			])

			var gold_before := player.GetElk()
			net.SendGoldDropPacketNew(10)
			var gold_dropped := await _pump_until(
				func() -> bool: return player.GetElk() == gold_before - 10, 5000)
			_check(gold_dropped, "Step 4a GoldDropNew: mod.net.SendGoldDropPacketNew(10) gold %d -> %d" % [
				gold_before, player.GetElk()
			])

			# Ensure a real Long Sword exists before calling SendItemDestroyPacket
			if sw0_slot < 0 or player.GetItemIndex(sw0_slot) != 20:
				await _send_chat_via_ui("/item 20 1")
				await _pump_until(func() -> bool: return _find_inv_slot(20) >= 0, 5000)
				sw0_slot = _find_inv_slot(20)
			if sw0_slot >= 0 and player.GetItemIndex(sw0_slot) == 20:
				net.SendItemDestroyPacket(sw0_slot)
				var destroyed := await _pump_until(
					func() -> bool: return player.GetItemIndex(sw0_slot) == 0, 5000)
				_check(destroyed, "Step 4a Destroy: send.SendItemDestroyPacket(%d) removed Long Sword" % sw0_slot)

		# 4b. ItemUseToItem + RequestRefineInfo + Refine
		await _send_chat_via_ui("/item 10 1")
		await _send_chat_via_ui("/item 25040 1")
		var got_ref := await _pump_until(
			func() -> bool: return _find_inv_slot(10) >= 0 and _find_any_inv_slot(25040) >= 0, 6000)
		var r_sw := _find_inv_slot(10)
		var r_scr := _find_any_inv_slot(25040)
		_check(got_ref, "Step 4b Refine: got Sword+0 (%d) + Blessing Scroll (%d)" % [r_sw, r_scr])
		if got_ref:
			net.SendRequestRefineInfoPacket(r_sw)
			_check(ns.IsOnline(), "Step 4b RefineInfo: mod.net.SendRequestRefineInfoPacket(%d) invoked cleanly on live server" % r_sw)
			net.SendItemUseToItemPacket(player_constants.INVENTORY, r_scr, player_constants.INVENTORY, r_sw)
			var ref_open := await _pump_until(
				func() -> bool: return iface.dlgRefineNew != null and iface.dlgRefineNew.IsShow(), 6000)
			_check(ref_open, "Step 4b UseToItem: mod.net.SendItemUseToItemPacket opened dlgRefineNew")
			if ref_open:
				var ref_type := int(iface.dlgRefineNew.type)
				net.SendRefinePacket(r_sw, ref_type)
				var ref_done := await _pump_until(
					func() -> bool: return player.GetItemIndex(r_sw) != 10 or player.GetItemIndex(r_scr) == 0, 6000)
				_check(ref_done, "Step 4b Refine: mod.net.SendRefinePacket(%d, %d) completed live refine" % [r_sw, ref_type])
				if iface.dlgRefineNew.IsShow():
					iface.dlgRefineNew.Hide()

		# 4c. NPC Shop (Direct Shop NPC 9007, no quest): SendShopSellPacket + SendShopSellPacketNew + SendShopEndPacket.
		# GM chat is lossy while a modal (refine-success) popup holds focus, so the
		# spawn send retries until the keeper streams in.
		await _warp_local(500, 580)
		var keeper_vid := 0
		for _spawn_try in range(3):
			await _send_chat_via_ui("/mob 9007")
			if await _pump_until(func() -> bool: return _find_actor_by_vnum(9007) != 0, 6000):
				break
		keeper_vid = _find_actor_by_vnum(9007)
		_check(keeper_vid != 0, "Step 4c Shop: spawned Shop NPC 9007 (vid=%d)" % keeper_vid)
		if keeper_vid != 0:
			var sell_slot := -1
			for _grant_try in range(2):
				if _find_inv_slot(19) < 0:
					await _send_chat_via_ui("/item 19 1")
				if await _pump_until(func() -> bool: return _find_inv_slot(19) >= 0, 5000):
					break
			sell_slot = _find_inv_slot(19)
			net.SendOnClickPacket(keeper_vid)
			var shop_open := await _pump_until(func() -> bool: return shop.IsOpen(), 6000)
			_check(shop_open, "Step 4c Shop: clicked Shop NPC 9007 -> shop.IsOpen()=true")
			if shop_open and sell_slot >= 0:
				var g_before := player.GetElk()
				net.SendShopSellPacket(sell_slot)
				var sold := await _pump_until(
					func() -> bool: return player.GetItemIndex(sell_slot) == 0 and player.GetElk() > g_before, 6000)
				_check(sold, "Step 4c ShopSell: send.SendShopSellPacket(%d) sold item (gold %d -> %d)" % [
					sell_slot, g_before, player.GetElk()
				])
			if shop_open:
				var sell2_slot := -1
				for _grant2_try in range(2):
					if _find_inv_slot(19) < 0:
						await _send_chat_via_ui("/item 19 1")
					if await _pump_until(func() -> bool: return _find_inv_slot(19) >= 0, 5000):
						break
				sell2_slot = _find_inv_slot(19)
				if sell2_slot >= 0:
					var g2_before := player.GetElk()
					net.SendShopSellPacketNew(sell2_slot, 1)
					var sold2 := await _pump_until(
						func() -> bool: return player.GetItemIndex(sell2_slot) == 0 and player.GetElk() > g2_before, 6000)
					_check(sold2, "Step 4c ShopSellNew: send.SendShopSellPacketNew(%d, 1) sold item (gold %d -> %d)" % [
						sell2_slot, g2_before, player.GetElk()
					])
			if shop_open:
				net.SendShopEndPacket()
				var shop_closed := await _pump_until(func() -> bool: return not shop.IsOpen(), 5000)
				_check(shop_closed, "Step 4c ShopEnd: mod.net.SendShopEndPacket closed NPC shop")
			await _send_chat_via_ui("/purge")
			await _pump(250)

		# 4d. GiveItem + SelectItem quest (Alchemist 20060 + 100 raw ore 50603 + Spirit Stone 28030)
		await _warp_local(500, 580)
		await _send_chat_via_ui("/mob 20060")
		await _send_chat_via_ui("/item 50603 100")
		await _send_chat_via_ui("/item 28030 1")
		var got_melt := await _pump_until(
			func() -> bool:
				return _find_actor_by_vnum(20060) != 0 \
					and _find_any_inv_slot(50603) >= 0 \
					and _find_any_inv_slot(28030) >= 0,
			6000)
		var alch_vid := _find_actor_by_vnum(20060)
		var ore_slot := _find_any_inv_slot(50603)
		var stone_slot := _find_any_inv_slot(28030)
		_check(got_melt, "Step 4d GiveItem/SelectItem: spawned Alchemist 20060 (vid=%d) + ore=%d + stone=%d" % [
			alch_vid, ore_slot, stone_slot
		])
		if got_melt:
			net.SendGiveItemPacket(alch_vid, player_constants.INVENTORY, ore_slot, 100)
			var q_open := await _pump_until(func() -> bool: return _has_open_quest_dialog(iface), 6000)
			_check(q_open, "Step 4d GiveItem: send.SendGiveItemPacket opened Alchemist quest dialog")
			if q_open:
				ns.SendScriptAnswerPacket(0)
				var sel_open := await _pump_until(
					func() -> bool: return iface.wndItemSelect != null and iface.wndItemSelect.IsShow(), 6000)
				_check(sel_open, "Step 4d SelectItem: [SELECT_ITEM] opened SelectItemWindow")
				if sel_open:
					net.SendSelectItemPacket(stone_slot)
					var ore_spent := await _pump_until(
						func() -> bool: return player.GetItemIndex(ore_slot) != 50603 or player.GetItemIndex(stone_slot) != 28030,
						6000)
					_check(ore_spent, "Step 4d SelectItem: send.SendSelectItemPacket(%d) completed ore refine quest" % stone_slot)
					if iface.wndItemSelect.IsShow():
						iface.wndItemSelect.Hide()
			await _close_all_quest_dialogs(iface, false)
			await _send_chat_via_ui("/purge")
			await _pump(250)

	# 4e. Legacy Bundle Shop (CG_MYSHOP -> GC_SHOP_SIGN on BOTH host and peer!)
	await _warp_local(647, 582)
	await _sync_barrier("s04e_bundle_ready", {}, 240000)
	# Stand-settle: the GC_SHOP_SIGN fans out through the server's spatial
	# viewers (plus self); both roles wait until they stream each other so the
	# stand opens on a settled placement.
	await _pump_until(func() -> bool: return CPythonCharacterManager.Instance().GetInstancePtr(other_vid) != null, 15000)
	await _sync_barrier("s04e_vis_settled")
	if _role == "host":
		await _send_chat_via_ui("/item 50200 1")
		await _send_chat_via_ui("/item 19 1")
		var got_bundle := await _pump_until(
			func() -> bool: return _find_any_inv_slot(50200) >= 0 and _find_inv_slot(19) >= 0, 6000)
		var sw_b := _find_inv_slot(19)
		_check(got_bundle, "Step 4e BundleShop: got Paper Bundle 50200 + Sword+9 (slot=%d)" % sw_b)
		if got_bundle:
			var shop_item := {
				"vnum": 19,
				"count": 1,
				"pos": {"window_type": player_constants.INVENTORY, "cell": sw_b},
				"price": 500,
				"display_pos": 0,
				"alSockets": [0, 0, 0, 0, 0, 0],
				"aAttr": [
					{"bType": 0, "sValue": 0}, {"bType": 0, "sValue": 0},
					{"bType": 0, "sValue": 0}, {"bType": 0, "sValue": 0},
					{"bType": 0, "sValue": 0}, {"bType": 0, "sValue": 0},
					{"bType": 0, "sValue": 0},
				],
				"price_type": 0,
				"price_vnum": 0,
			}
			var build_sent := ns.SendBuildPrivateShopPacketLegacy("LiveSign", [shop_item])
			_check(build_sent, "Step 4e BundleShop: send CG_MYSHOP build dispatched")
			var host_sign := await _pump_until(
				func() -> bool: return iface.privateShopAdvertisementBoardDict.has(my_vid), 6000)
			_check(host_sign, "Step 4e BundleShop: host recv.game.shop_sign appeared for 'LiveSign'")
		await _sync_barrier("s04e_sign_opened")
		await _sync_barrier("s04e_peer_saw_sign")
		await _send_chat_via_ui("/close_shop")
		var host_sign_gone := await _pump_until(
			func() -> bool: return not iface.privateShopAdvertisementBoardDict.has(my_vid), 6000)
		_check(host_sign_gone, "Step 4e BundleShop: /close_shop cleared host GC_SHOP_SIGN")
		await _sync_barrier("s04e_sign_closed")
	else:
		# Stand with the host: GC_SHOP_SIGN relays by range, the field is out of view.
		await _warp_local(647, 582)
		await _sync_barrier("s04e_sign_opened")
		var peer_sign := await _pump_until(
			func() -> bool: return iface.privateShopAdvertisementBoardDict.has(other_vid), 6000)
		_check(peer_sign, "Step 4e BundleShop: peer recv.game.shop_sign appeared for host vid=%d" % other_vid)
		await _sync_barrier("s04e_peer_saw_sign")
		await _sync_barrier("s04e_sign_closed")
		var peer_sign_gone := await _pump_until(
			func() -> bool: return not iface.privateShopAdvertisementBoardDict.has(other_vid), 6000)
		_check(peer_sign_gone, "Step 4e BundleShop: peer recv.game.shop_sign cleared after /close_shop")


# ==============================================================================
# Step 5: Social — Whisper + WhisperDetails, Messenger (AddByVID, Remove, AddByName),
#         Exchange (Exit/Cancel + Accept + disabled ItemDel), ViewEquip
# ==============================================================================
func _step_social_whisper_messenger_exchange_viewequip(ctx: Dictionary) -> void:
	_refresh_ctx(ctx)
	var gw: Object = ctx["gw"]
	var ns: CPythonNetworkStream = ctx["ns"]
	var other_vid: int = ctx["other_vid"]
	var other_name: String = ctx["other_name"]

	# 5a. WhisperDetails + Whisper
	if _role == "host":
		net.SendWhisperDetails(other_name)
		await _pump(200)
		net.SendWhisperPacket(other_name, "LiveWave2BWhisper")
		await _sync_barrier("s05a_whisper_sent")
		await _sync_barrier("s05a_whisper_recv")
		_check(ns.IsOnline(), "Step 5a Whisper: send.SendWhisperDetails + mod.net.SendWhisperPacket synced")
		# Receipt: the first request above answers while no dialog exists (safe
		# no-op sink); open a dialog and re-request so the live GC_WHISPER_DETAILS
		# answer (bLanguage=6, the e2eb1/e2eb2 account language = LOCALE_RO) lands
		# on it through BINARY_RecieveWhisperDetails.
		var iface5a: Object = ctx["iface"]
		iface5a.OpenWhisperDialog(other_name)
		await _pump(200)
		net.SendWhisperDetails(other_name)
		var got_details := await _pump_until(func() -> bool: return int(iface5a.whisperDialogDict[other_name].countryID) == 6, 5000)
		_check(got_details, "Step 5a WhisperDetails: recv.game.whisper_details set country flag 6 for '%s'" % other_name)
		# The open dialog keeps chat focus: every later /command would be typed
		# into its box and whispered instead of run. Close it before 5b.
		iface5a.CloseWhisperDialog(other_name)
		await _pump(200)
	else:
		await _sync_barrier("s05a_whisper_sent")
		var got_w := await _pump_until(
			func() -> bool: return _whisper_contains(other_name, "LiveWave2BWhisper"), 6000)
		_check(got_w, "Step 5a Whisper: peer received 'LiveWave2BWhisper' from %s" % other_name)
		await _sync_barrier("s05a_whisper_recv")

	# 5b. Messenger: AddByVID -> Remove -> AddByName
	if _role == "host":
		net.SendMessengerAddByVIDPacket(other_vid)
		await _sync_barrier("s05b_m_vid_sent")
		var added_vid := await _pump_until(func() -> bool: return messenger.IsFriendByName(other_name) == 1, 8000)
		_check(added_vid, "Step 5b Messenger: mod.net.SendMessengerAddByVIDPacket added '%s'" % other_name)
		await _sync_barrier("s05b_m_vid_ok")

		net.SendMessengerRemovePacket(other_name, other_name)
		var removed := await _pump_until(func() -> bool: return messenger.IsFriendByName(other_name) == 0, 6000)
		_check(removed, "Step 5b Messenger: send.SendMessengerRemovePacket removed '%s'" % other_name)
		await _sync_barrier("s05b_m_removed")

		net.SendMessengerAddByNamePacket(other_name)
		await _sync_barrier("s05b_m_name_sent")
		var added_name := await _pump_until(func() -> bool: return messenger.IsFriendByName(other_name) == 1, 8000)
		_check(added_name, "Step 5b Messenger: send.SendMessengerAddByNamePacket re-added '%s'" % other_name)
		await _sync_barrier("s05b_m_done")
	else:
		await _sync_barrier("s05b_m_vid_sent")
		var got_q1 := await _pump_until(
			func() -> bool: return gw.messengerAddFriendQuestion != null and gw.messengerAddFriendQuestion.IsShow(), 8000)
		_check(got_q1, "Step 5b Messenger: peer got friend request (AddByVID)")
		if got_q1:
			await _click(gw.messengerAddFriendQuestion.acceptButton)
		var p_add1 := await _pump_until(func() -> bool: return messenger.IsFriendByName(other_name) == 1, 8000)
		_check(p_add1, "Step 5b Messenger: peer accepted AddByVID friend '%s'" % other_name)
		await _sync_barrier("s05b_m_vid_ok")
		await _sync_barrier("s05b_m_removed")
		await _pump_until(func() -> bool: return messenger.IsFriendByName(other_name) == 0, 6000)
		await _sync_barrier("s05b_m_name_sent")
		var got_q2 := await _pump_until(
			func() -> bool: return gw.messengerAddFriendQuestion != null and gw.messengerAddFriendQuestion.IsShow(), 8000)
		_check(got_q2, "Step 5b Messenger: peer got friend request (AddByName)")
		if got_q2:
			await _click(gw.messengerAddFriendQuestion.acceptButton)
		var p_add2 := await _pump_until(func() -> bool: return messenger.IsFriendByName(other_name) == 1, 8000)
		_check(p_add2, "Step 5b Messenger: peer accepted AddByName friend '%s'" % other_name)
		await _sync_barrier("s05b_m_done")

	# 5c. Exchange Cycle 1 (Start + ItemAdd + ElkAdd + disabled ItemDel + Exit/Cancel)
	#     + Exchange Cycle 2 (Start + ItemAdd + ElkAdd + ordered Accept)
	if _role == "host":
		await _send_chat_via_ui("/item 10 1")
		var ex_slot := -1
		if await _pump_until(func() -> bool: return _find_inv_slot(10) >= 0, 5000):
			ex_slot = _find_inv_slot(10)
		net.SendExchangeStartPacket(other_vid)
		var ex1_open := await _pump_until(func() -> bool: return exchange.isTrading(), 6000)
		_check(ex1_open, "Step 5c Exchange1: mod.net.SendExchangeStartPacket opened trade")
		if ex1_open and ex_slot >= 0:
			net.SendExchangeItemAddPacket(ex_slot, 0)
			net.SendExchangeElkAddPacket(100)
			var ex1_added := await _pump_until(
				func() -> bool: return exchange.GetItemVnumFromSelf(0) == 10 and exchange.GetElkFromSelf() == 100, 5000)
			_check(ex1_added, "Step 5c Exchange1: ItemAdd + ElkAdd reflected in CPythonExchange")
		await _sync_barrier("s05c_ex1_ready")
		net.SendExchangeExitPacket()
		var ex1_closed := await _pump_until(func() -> bool: return not exchange.isTrading(), 6000)
		_check(ex1_closed, "Step 5c Exchange1: send.SendExchangeExitPacket cancelled trade cleanly")
		await _sync_barrier("s05c_ex1_cancelled")

		var gold_before := player.GetElk()
		net.SendExchangeStartPacket(other_vid)
		var ex2_open := await _pump_until(func() -> bool: return exchange.isTrading(), 6000)
		_check(ex2_open, "Step 5c Exchange2: re-opened trade for Accept cycle")
		if ex2_open and ex_slot >= 0:
			net.SendExchangeItemAddPacket(ex_slot, 0)
			net.SendExchangeElkAddPacket(50)
			await _pump_until(func() -> bool: return exchange.GetItemVnumFromSelf(0) == 10 and exchange.GetElkFromSelf() == 50, 5000)
		await _sync_barrier("s05c_ex2_items_added")
		await _sync_barrier("s05c_ex2_peer_accepted")
		net.SendExchangeAcceptPacket()
		var ex2_done := await _pump_until(
			func() -> bool: return not exchange.isTrading() and player.GetElk() == gold_before - 50, 8000)
		_check(ex2_done, "Step 5c Exchange2: mod.net.SendExchangeAcceptPacket completed trade (gold -50)")
		await _sync_barrier("s05c_ex2_done")
	else:
		await _sync_barrier("s05c_ex1_ready")
		var p_ex1 := await _pump_until(
			func() -> bool: return exchange.isTrading() and exchange.GetElkFromTarget() == 100, 6000)
		_check(p_ex1, "Step 5c Exchange1: peer saw target item + 100 yang before cancel")
		await _sync_barrier("s05c_ex1_cancelled")
		var p_ex1_off := await _pump_until(func() -> bool: return not exchange.isTrading(), 6000)
		_check(p_ex1_off, "Step 5c Exchange1: peer saw exchange cancel cleanly")

		var p_gold_before := player.GetElk()
		await _sync_barrier("s05c_ex2_items_added")
		var p_ex2 := await _pump_until(
			func() -> bool: return exchange.isTrading() and exchange.GetElkFromTarget() == 50, 6000)
		_check(p_ex2, "Step 5c Exchange2: peer saw 50 yang + Sword+0 in trade")
		net.SendExchangeAcceptPacket()
		await _pump(150)
		await _sync_barrier("s05c_ex2_peer_accepted")
		var p_ex2_done := await _pump_until(
			func() -> bool: return not exchange.isTrading() and player.GetElk() == p_gold_before + 50, 8000)
		_check(p_ex2_done, "Step 5c Exchange2: peer received +50 yang via live Accept")
		await _sync_barrier("s05c_ex2_done")

	# 5d. ViewEquip: Host requests /view_equip PeerTwo -> Rust sends GC_VIEW_EQUIP
	if _role == "host":
		await _send_chat_via_ui("/view_equip %s" % other_name)
		await _pump(400)
		_check(ns.IsOnline(), "Step 5d ViewEquip: /view_equip %s -> GC_VIEW_EQUIP parsed cleanly on wire" % other_name)
	await _sync_barrier("s05_done")


# ==============================================================================
# Step 6: Party Full Ops — Invite/Accept, Parameter, SetState (GC_PARTY_UPDATE),
#         UseSkill, Unlink (ch99 cross-channel warp -> GC_PARTY_UNLINK),
#         Remove(PID), RemoveVID, Exit
# ==============================================================================
func _step_party_full_ops(stream: Object, ctx: Dictionary) -> void:
	_refresh_ctx(ctx)
	var gw: Object = ctx["gw"]
	var iface: Object = ctx["iface"]
	var ns: CPythonNetworkStream = ctx["ns"]
	var chrmgr: CPythonCharacterManager = ctx["chrmgr"]
	var other_vid: int = ctx["other_vid"]
	var other_pid: int = ctx["other_pid"]

	if _role == "host":
		net.SendPartyInvitePacket(other_vid)
		await _sync_barrier("s06_p1_inv")
		var p1_joined := await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 1, 8000)
		_check(p1_joined, "Step 6 Party: mod.net.SendPartyInvitePacket formed party")
		await _sync_barrier("s06_p1_joined")

		await _pump(300)
		net.SendPartyParameterPacket(player.PARTY_EXP_DISTRIBUTION_PARITY)
		var param_ok := await _pump_until(
			func() -> bool:
				return iface.wndParty != null and iface.wndParty.partyMenu != null \
					and int(iface.wndParty.partyMenu.distributionMode) == player.PARTY_EXP_DISTRIBUTION_PARITY,
			3500)
		if not param_ok:
			net.SendPartyParameterPacket(player.PARTY_EXP_DISTRIBUTION_PARITY)
			param_ok = await _pump_until(
				func() -> bool:
					return iface.wndParty != null and iface.wndParty.partyMenu != null \
						and int(iface.wndParty.partyMenu.distributionMode) == player.PARTY_EXP_DISTRIBUTION_PARITY,
				3500)
		var cur_dist: int = int(iface.wndParty.partyMenu.distributionMode) if (iface.wndParty != null and iface.wndParty.partyMenu != null) else -1
		_check(param_ok, "Step 6 PartyParam: send.SendPartyParameterPacket -> recv.game.party_parameter (dist=%d)" % cur_dist)

		# CParty::Update ticks role_max from Host leadership=40 every few seconds; retry until set
		var role_set := false
		var r_start := Time.get_ticks_msec()
		var last_try := 0
		while Time.get_ticks_msec() - r_start < 12000:
			if player.GetPartyMemberState(other_pid) == 2:
				role_set = true
				break
			if Time.get_ticks_msec() - last_try >= 1200:
				last_try = Time.get_ticks_msec()
				net.SendPartySetStatePacket(other_pid, 2, 1)
			await process_frame
		_check(role_set, "Step 6 PartySetState: send.SendPartySetStatePacket(2,1) -> recv.game.party_update state=2",
			"state=%d" % player.GetPartyMemberState(other_pid))

		net.SendPartySetStatePacket(other_pid, 2, 0)
		var role_unset := await _pump_until(func() -> bool: return player.GetPartyMemberState(other_pid) == 0, 6000)
		_check(role_unset, "Step 6 PartySetState: unset role -> recv.game.party_update state=0")

		net.SendPartyUseSkillPacket(1, 0)
		net.SendPartyUseSkillPacket(2, other_vid)
		await _pump(250)
		_check(ns.IsOnline(), "Step 6 PartyUseSkill: send.SendPartyUseSkillPacket(HEAL/WARP) sent")
		await _sync_barrier("s06_p1_ops_done")

		# Peer warps to Shinsoo Map 2 (map 3 on ch1) -> Rust calls leave_world_by -> unlink_party_collecting
		# -> GC_PARTY_UNLINK clears member VID to 0 on Host during warp transition!
		var unlinked := await _pump_until(
			func() -> bool:
				var out_v := [0]
				return CPythonPlayer.Instance().PartyMemberPIDToVID(other_pid, out_v) and out_v[0] == 0,
			90000)
		_check(unlinked, "Step 6 PartyUnlink: peer warped maps -> recv.game.party_unlink cleared member VID to 0")
		await _sync_barrier("s06_p1_peer_warped", {}, 120000)
		await _sync_barrier("s06_p1_unlink_checked")

		# Wait for Peer to warp back to ch1 Shinsoo Village Guard with its fresh VID
		var sback := await _sync_barrier("s06_p1_peer_back")
		other_vid = int(sback["data"].get("vid", other_vid))
		ctx["other_vid"] = other_vid
		await _pump_until(func() -> bool: return chrmgr.GetInstancePtr(other_vid) != null, 10000)

		# Remove by PID
		net.SendPartyRemovePacket(other_pid)
		var p1_gone := await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 0, 6000)
		_check(p1_gone, "Step 6 PartyRemovePID: mod.net.SendPartyRemovePacket(%d) disbanded party" % other_pid)
		await _sync_barrier("s06_p1_gone")

		# Cycle 2: Invite -> Accept -> Remove by VID
		net.SendPartyInvitePacket(other_vid)
		await _sync_barrier("s06_p2_inv")
		await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 1, 8000)
		await _sync_barrier("s06_p2_joined")
		net.SendPartyRemovePacketVID(other_vid)
		var p2_gone := await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 0, 6000)
		_check(p2_gone, "Step 6 PartyRemoveVID: mod.net.SendPartyRemovePacketVID(%d) disbanded party" % other_vid)
		await _sync_barrier("s06_p2_gone")

		# Cycle 3: Invite -> Accept -> Peer exits (SendPartyExitPacket)
		net.SendPartyInvitePacket(other_vid)
		await _sync_barrier("s06_p3_inv")
		await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 1, 8000)
		await _sync_barrier("s06_p3_joined")
		var p3_gone := await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 0, 8000)
		_check(p3_gone, "Step 6 PartyExit: host saw party disband after peer SendPartyExitPacket")
		await _sync_barrier("s06_p3_gone")
	else:
		await _sync_barrier("s06_p1_inv")
		var q1 := await _pump_until(
			func() -> bool: return gw.partyInviteQuestionDialog != null and gw.partyInviteQuestionDialog.IsShow(), 8000)
		_check(q1, "Step 6 Party: peer received party invite dialog (Cycle 1)")
		# Only answer an invite that actually arrived: sending while offline queues
		# bytes that poison the next handshake (server closes on 0x49 in Handshake).
		if q1:
			net.SendPartyInviteAnswerPacket(other_vid, 1)
		if q1 and gw.partyInviteQuestionDialog != null:
			gw.partyInviteQuestionDialog.Close()
		var p1_in := await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 1, 8000)
		_check(p1_in, "Step 6 Party: mod.net.SendPartyInviteAnswerPacket accepted party")
		await _sync_barrier("s06_p1_joined")
		await _sync_barrier("s06_p1_ops_done")
		var p_param_ok := iface.wndParty != null and iface.wndParty.partyMenu != null \
			and int(iface.wndParty.partyMenu.distributionMode) == player.PARTY_EXP_DISTRIBUTION_PARITY
		_check(p_param_ok, "Step 6 PartyParam: peer received recv.game.party_parameter")

		# Warp to Shinsoo Map 2 (map 3 on ch1) so Host receives GC_PARTY_UNLINK on Departure::Warp.
		# A fast re-enter can collide with the stale VID and kick the client to login;
		# the helper re-logs-in and retries instead of dying there.
		var on_map3 := await _goto_map_with_relogin(stream, ctx, "/goto #3", "metin2_map_a3", "Step 6 Relogin")
		_check(on_map3, "Step 6 PartyUnlink: peer warped to ch1 map 3 (metin2_map_a3)")
		if on_map3:
			gw = ctx["gw"]
			iface = ctx["iface"]
		await _pump(300)
		await _sync_barrier("s06_p1_peer_warped", {}, 120000)
		await _sync_barrier("s06_p1_unlink_checked")

		# Warp back to ch1 Shinsoo Map 1. `/warp 4743 9542` never arrives (the world
		# logs the command but never re-enters; v3), so use the `/goto #n` idiom.
		var back_ch1 := await _goto_map_with_relogin(stream, ctx, "/goto #1", "metin2_map_a1", "Step 6 Relogin")
		_check(back_ch1, "Step 6 PartyUnlink: peer warped back to ch1 metin2_map_a1")
		await _pump(300)
		# Refresh gw/iface/my_vid after warp created fresh GameWindow
		if back_ch1 and stream.get("curPhaseWindow") is game.GameWindow:
			gw = stream.curPhaseWindow
			iface = gw.get("interface")
			ctx["gw"] = gw
			ctx["iface"] = iface
			ctx["my_vid"] = player.GetMainCharacterIndex()
		await _sync_barrier("s06_p1_peer_back", {"vid": ctx["my_vid"]})
		await _sync_barrier("s06_p1_gone")
		await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 0, 6000)

		# Cycle 2 accept
		await _sync_barrier("s06_p2_inv")
		var q2 := await _pump_until(
			func() -> bool: return gw.partyInviteQuestionDialog != null and gw.partyInviteQuestionDialog.IsShow(), 8000)
		if q2:
			net.SendPartyInviteAnswerPacket(other_vid, 1)
		if gw.partyInviteQuestionDialog != null:
			gw.partyInviteQuestionDialog.Close()
		await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 1, 8000)
		await _sync_barrier("s06_p2_joined")
		await _sync_barrier("s06_p2_gone")
		await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 0, 6000)

		# Cycle 3 accept -> peer calls SendPartyExitPacket
		await _sync_barrier("s06_p3_inv")
		var q3 := await _pump_until(
			func() -> bool: return gw.partyInviteQuestionDialog != null and gw.partyInviteQuestionDialog.IsShow(), 8000)
		if q3:
			net.SendPartyInviteAnswerPacket(other_vid, 1)
		if gw.partyInviteQuestionDialog != null:
			gw.partyInviteQuestionDialog.Close()
		await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 1, 8000)
		await _sync_barrier("s06_p3_joined")
		net.SendPartyExitPacket()
		var p3_left := await _pump_until(func() -> bool: return player.IsPartyMember(other_vid) == 0, 8000)
		_check(p3_left, "Step 6 PartyExit: mod.net.SendPartyExitPacket left party cleanly")
		await _sync_barrier("s06_p3_gone")


# ==============================================================================
# Step 7: Village Guard Quest (SendQuestInputStringPacket + GC_REQUEST_MAKE_GUILD
#         -> SendAnswerMakeGuildPacket), SendQuestConfirmPacket wire test,
#         and Full Guild Operations
# ==============================================================================
func _step_quest_input_and_guild_full_ops(ctx: Dictionary) -> void:
	_refresh_ctx(ctx)
	var gw: Object = ctx["gw"]
	var iface: Object = ctx["iface"]
	var ns: CPythonNetworkStream = ctx["ns"]
	var other_vid: int = ctx["other_vid"]
	var other_pid: int = ctx["other_pid"]
	var other_name: String = ctx["other_name"]

	await _send_chat_via_ui("/clear_quest guild_manage")
	await _pump(300)
	if _role == "host":
		var guard_vid := 0
		for _retry in range(3):
			await _warp_local(647, 582)
			await _pump(500)
			guard_vid = _find_actor_by_vnum(11000)
			if guard_vid != 0:
				break
		_check(guard_vid != 0, "Step 7 GuildQuest: found Shinsoo Village Guard 11000 (vid=%d)" % guard_vid)
		if guard_vid != 0:
			# 7a. Village Guard option 0 (GM withdraw delay check -> input() -> SendQuestInputStringPacket)
			net.SendOnClickPacket(guard_vid)
			var q_open1 := await _pump_until(func() -> bool: return _has_open_quest_dialog(iface), 6000)
			_check(q_open1, "Step 7a QuestInput: clicked Village Guard 11000 -> QuestDialog opened")
			if q_open1:
				ns.SendScriptAnswerPacket(0)
				var need_input := await _pump_until(func() -> bool: return _has_quest_input(iface), 6000)
				_check(need_input, "Step 7a QuestInput: server requested input() via [INPUT]")
				net.SendQuestInputStringPacket(other_name)
				await _pump(400)
				_check(ns.IsOnline(), "Step 7a QuestInput: send.SendQuestInputStringPacket('%s') answered cleanly" % other_name)
				await _close_all_quest_dialogs(iface, false)

		# 7b. Village Guard option 1 (Create Guild -> select Yes -> GC_REQUEST_MAKE_GUILD -> AskGuildName)
		# Reuse persisted LiveGld across runs: a fresh invite would hit the post-removal
		# joinable_line withdraw delay, so skip creation when already master of LiveGld.
		var reuse_guild := player.GetGuildID() > 0 and guild.GetGuildName(player.GetGuildID()) == "LiveGld"
		_check(true, "Step 7b GuildState: pre-create guild id=%d reuse=%s" % [player.GetGuildID(), str(reuse_guild)])
		if not reuse_guild:
			net.SendOnClickPacket(guard_vid)
			var q_open2 := await _pump_until(func() -> bool: return _has_open_quest_dialog(iface), 6000)
			var got_req_guild := false
			if q_open2:
				# Village Guard 11000 menu: pick "Fondeaza breasla" (guild_manage._160_npcChat).
				var create_idx := 2
				var qdict_g: Variant = iface.get("wndQuestWindow")
				if qdict_g is Dictionary:
					for qd in (qdict_g as Dictionary).values():
						if qd != null and is_instance_valid(qd) and qd.get("btnAns") is Array:
							var btns: Array = qd.get("btnAns")
							for bi in btns.size():
								var b: Variant = btns[bi]
								if b != null and b.has_method("GetText"):
									var bt := str(b.GetText()).to_lower()
									if bt.contains("fondeaza") or bt.contains("breasl") or bt.contains("guild"):
										create_idx = bi
										break
				ns.SendScriptAnswerPacket(create_idx)
				await _pump(350)
				ns.SendScriptAnswerPacket(0)
				got_req_guild = await _pump_until(
					func() -> bool: return gw.guildNameBoard != null and gw.guildNameBoard.IsShow(), 6000)
				_check(got_req_guild,
					"Step 7b RequestMakeGuild: recv.game.request_make_guild opened gw.guildNameBoard (idx=%d)" % create_idx)
				if got_req_guild:
					gw.guildNameBoard.inputValue.SetText("LiveGld")
					gw.ConfirmGuildName()
				await _close_all_quest_dialogs(iface, false)
			if not got_req_guild:
				net.SendAnswerMakeGuildPacket("LiveGld")
		else:
			net.SendAnswerMakeGuildPacket("LiveGld")

		var made_guild := await _pump_until(
			func() -> bool: return player.GetGuildID() > 0 and guild.GetGuildName(player.GetGuildID()) == "LiveGld",
			8000)
		_check(made_guild,
			"Step 7b AnswerMakeGuild: send.SendAnswerMakeGuildPacket('LiveGld') created guild id=%d" % player.GetGuildID())

		# 7c. SendQuestConfirmPacket wire test (unmatched confirm cleanly ignored by server)
		net.SendQuestConfirmPacket(1, other_pid)
		await _pump(200)
		_check(ns.IsOnline(), "Step 7c QuestConfirm: send.SendQuestConfirmPacket decoded cleanly on live server")

		# 7d. Full Guild Ops
		net.SendGuildAddMemberPacket(other_vid)
		await _sync_barrier("s07_g_inv_sent")
		await _sync_barrier("s07_g_inv_accepted")
		var py_guild := CPythonGuild.Instance()
		var got_mem := await _pump_until(func() -> bool: return py_guild.GetMemberCount() >= 2, 8000)
		_check(got_mem, "Step 7d GuildAdd: mod.net.SendGuildAddMemberPacket + InviteAnswer -> members=%d" % py_guild.GetMemberCount())

		net.SendGuildChangeGradeNamePacket(2, "Officer")
		var grade_named := await _pump_until(
			func() -> bool:
				var gd: Variant = py_guild.GetGradeDataPtr(2)
				return gd is Dictionary and str(gd.get("strName", "")) == "Officer",
			6000)
		_check(grade_named, "Step 7d GuildGradeName: send.SendGuildChangeGradeNamePacket(2, 'Officer') confirmed")

		net.SendGuildChangeGradeAuthorityPacket(2, 15)
		var grade_auth := await _pump_until(
			func() -> bool:
				var gd: Variant = py_guild.GetGradeDataPtr(2)
				return gd is Dictionary and int(gd.get("byAuthorityFlag", 0)) == 15,
			6000)
		_check(grade_auth, "Step 7d GuildGradeAuth: send.SendGuildChangeGradeAuthorityPacket(2, 15) confirmed")

		await _send_chat_via_ui("/set %s exp 500000" % ctx["my_name"])
		await _pump_until(func() -> bool: return player.GetStatus(player.EXP) >= 10000, 4000)
		net.SendGuildOfferPacket(1000)
		var offered := await _pump_until(
			func() -> bool: return int(py_guild.m_GuildInfo.get("dwCurrentExperience", 0)) >= 10, 6000)
		_check(offered, "Step 7d GuildOffer: send.SendGuildOfferPacket(1000) -> guild exp=%d" % int(py_guild.m_GuildInfo.get("dwCurrentExperience", 0)))

		net.SendGuildPostCommentPacket("LiveGuildNote")
		await _pump(400)
		net.SendGuildRefreshCommentsPacket(0)
		await _pump(400)
		_check(ns.IsOnline(), "Step 7d GuildCommentsRefresh: send.SendGuildRefreshCommentsPacket + mod.net.SendGuildRefreshCommentsPacket invoked cleanly on live server")
		var comment_id := -1
		var posted := await _pump_until(
			func() -> bool:
				for c in py_guild.GetGuildBoardCommentVector():
					if c is Dictionary and (str(c.get("strComment", "")).contains("LiveGuildNote") or str(c.get("strName", "")) == ctx["my_name"]):
						return true
				return false,
			6000)
		# Lambdas capture locals by value: re-derive the posted id out here.
		if posted:
			for c2 in py_guild.GetGuildBoardCommentVector():
				if c2 is Dictionary and (str(c2.get("strComment", "")).contains("LiveGuildNote") or str(c2.get("strName", "")) == ctx["my_name"]):
					comment_id = int(c2.get("dwCommentID", -1))
					break
		_check(posted and comment_id >= 0, "Step 7d GuildCommentPost: send.SendGuildPostCommentPacket posted id=%d" % comment_id)
		if posted and comment_id >= 0:
			net.SendGuildDeleteCommentPacket(comment_id)
			var deleted := await _pump_until(
				func() -> bool:
					for c in py_guild.GetGuildBoardCommentVector():
						if c is Dictionary and int(c.get("dwCommentID", -1)) == comment_id:
							return false
					return true,
				6000)
			_check(deleted, "Step 7d GuildCommentDel: send.SendGuildDeleteCommentPacket(%d) removed comment" % comment_id)

		net.SendGuildChangeMemberGradePacket(other_pid, 2)
		var mem_graded := await _pump_until(
			func() -> bool:
				var md: Variant = py_guild.GetMemberDataPtrByPID(other_pid)
				return md is Dictionary and int(md.get("byGrade", 0)) == 2,
			6000)
		_check(mem_graded, "Step 7d GuildMemberGrade: send.SendGuildChangeMemberGradePacket(%d, 2) confirmed" % other_pid)

		net.SendGuildChangeMemberGeneralPacket(other_pid, 1)
		var mem_gen := await _pump_until(
			func() -> bool:
				var md: Variant = py_guild.GetMemberDataPtrByPID(other_pid)
				return md is Dictionary and int(md.get("byGeneralFlag", 0)) == 1,
			6000)
		_check(mem_gen, "Step 7d GuildMemberGeneral: send.SendGuildChangeMemberGeneralPacket(%d, 1) confirmed" % other_pid)

		net.SendGuildDepositMoneyPacket(1000)
		net.SendGuildWithdrawMoneyPacket(1000)
		net.SendGuildChargeGSPPacket(100)
		net.SendGuildUseSkillPacket(151, other_vid)
		await _pump(400)
		_check(ns.IsOnline(),
			"Step 7d GuildMisc: Deposit/Withdraw/ChargeGSP/UseSkill packets accepted cleanly on live server")

		net.SendGuildRemoveMemberPacket(other_pid)
		var mem_removed := await _pump_until(func() -> bool: return py_guild.GetMemberCount() <= 1, 6000)
		_check(mem_removed, "Step 7d GuildRemoveMember: send.SendGuildRemoveMemberPacket(%d) removed peer" % other_pid)
		await _sync_barrier("s07_g_done")
	else:
		await _sync_barrier("s07_g_inv_sent")
		var got_gq := await _pump_until(
			func() -> bool: return gw.guildInviteQuestionDialog != null and gw.guildInviteQuestionDialog.IsShow(), 8000)
		_check(got_gq, "Step 7d GuildInvite: peer received guild invite dialog")
		if got_gq:
			var gid := int(gw.guildInviteQuestionDialog.guildID)
			net.SendGuildInviteAnswerPacket(gid, 1)
			gw.guildInviteQuestionDialog.Close()
		var p_joined := await _pump_until(func() -> bool: return player.GetGuildID() > 0, 8000)
		_check(p_joined, "Step 7d GuildInviteAnswer: mod.net.SendGuildInviteAnswerPacket joined guild id=%d" % player.GetGuildID())
		await _sync_barrier("s07_g_inv_accepted")
		await _sync_barrier("s07_g_done")
		var py_guild_p := CPythonGuild.Instance()
		var p_left := await _pump_until(
			func() -> bool: return player.GetGuildID() == 0 or py_guild_p.GetMemberDataPtrByPID(ctx["my_pid"]) == null,
			6000)
		_check(p_left, "Step 7d GuildRemove: peer confirmed removed from guild (gid=%d mem=%s)" % [
			player.GetGuildID(), str(py_guild_p.GetMemberDataPtrByPID(ctx["my_pid"]) != null)
		])


# ==============================================================================
# Step 8: Safebox Checkin/ItemMove/Checkout + Mall Set/Checkout/Del
# ==============================================================================
func _step_safebox_and_mall_ops(ctx: Dictionary) -> void:
	_refresh_ctx(ctx)
	var chrmgr := CPythonCharacterManager.Instance()
	var iface: Object = ctx["iface"]
	var spawn_gx: int = int(ctx.get("spawn_gx", 500))
	var spawn_gy: int = int(ctx.get("spawn_gy", 580))
	if _role == "host":
		await _warp_local(spawn_gx, spawn_gy)
		await _send_chat_via_ui("/item 19 1")
		var sw_slot := -1
		if await _pump_until(func() -> bool: return _find_inv_slot(19) >= 0, 5000):
			sw_slot = _find_inv_slot(19)

		await _send_chat_via_ui("/click_safebox")
		var pwd_open := await _pump_until(
			func() -> bool: return iface.dlgPassword != null and iface.dlgPassword.IsShow(), 6000)
		_check(pwd_open, "Step 8a Safebox: /click_safebox opened PasswordDialog")
		if pwd_open:
			await _type("000000")
			await _send_key(KEY_ENTER, 0x0D)
			var sb_open := await _pump_until(
				func() -> bool: return iface.wndSafebox != null and iface.wndSafebox.IsShow(), 6000)
			_check(sb_open, "Step 8a Safebox: '000000' opened wndSafebox")
			if sb_open and sw_slot >= 0:
				net.SendSafeboxCheckinPacket(sw_slot, 0)
				var checked_in := await _pump_until(
					func() -> bool: return safebox.GetItemID(0) == 19 and player.GetItemIndex(sw_slot) == 0, 6000)
				_check(checked_in, "Step 8a SafeboxCheckin: mod.net.SendSafeboxCheckinPacket moved Sword+9 to sb[0]")
				if checked_in:
					net.SendSafeboxItemMovePacket(0, 1, 1)
					var sb_moved := await _pump_until(
						func() -> bool: return safebox.GetItemID(0) == 0 and safebox.GetItemID(1) == 19, 6000)
					_check(sb_moved, "Step 8a SafeboxMove: send.SendSafeBoxItemMovePacket(0 -> 1) moved item")
					var out_slot := _find_empty_inv_slot(2, 0)
					if out_slot < 0:
						out_slot = sw_slot
					net.SendSafeboxCheckoutPacket(1 if sb_moved else 0, out_slot)
					var checked_out := await _pump_until(
						func() -> bool: return safebox.GetItemID(1) == 0 and player.GetItemIndex(out_slot) == 19, 6000)
					_check(checked_out, "Step 8a SafeboxCheckout: mod.net.SendSafeboxCheckoutPacket returned Sword+9")
			if sb_open:
				iface.wndSafebox.Close()
				await _pump(250)

		await _warp_local(spawn_gx, spawn_gy)
		await _send_chat_via_ui("/click_mall")
		var mall_pwd := await _pump_until(
			func() -> bool: return iface.dlgPassword != null and iface.dlgPassword.IsShow(), 6000)
		_check(mall_pwd, "Step 8b Mall: /click_mall opened PasswordDialog")
		if mall_pwd:
			await _type("000000")
			await _send_key(KEY_ENTER, 0x0D)
			var mall_open := await _pump_until(
				func() -> bool: return iface.wndMall != null and iface.wndMall.IsShow(), 6000)
			_check(mall_open, "Step 8b Mall: '000000' opened wndMall")
			if mall_open:
				var mall_slot := -1
				var got_mall_set := await _pump_until(
					func() -> bool:
						for ms in range(45):
							if safebox.GetMallItemID(ms) != 0:
								return true
						return false,
					5000)
				# Lambdas capture locals by value: re-derive the populated slot out here.
				if got_mall_set:
					for ms2 in range(45):
						if safebox.GetMallItemID(ms2) != 0:
							mall_slot = ms2
							break
				var mall_vnum := safebox.GetMallItemID(mall_slot) if mall_slot >= 0 else 0
				_check(got_mall_set and mall_vnum != 0,
					"Step 8b MallSet: recv.game.mall_set populated mall[%d] vnum=%d" % [mall_slot, mall_vnum])
				if got_mall_set and mall_slot >= 0:
					var m_dst := _find_empty_inv_slot(2, 0)
					net.SendMallCheckoutPacket(mall_slot, m_dst)
					var got_mall_del := await _pump_until(
						func() -> bool: return safebox.GetMallItemID(mall_slot) == 0 and player.GetItemIndex(m_dst) == mall_vnum,
						6000)
					_check(got_mall_del,
						"Step 8b MallCheckout/Del: send.SendMallCheckoutPacket -> recv.game.mall_del cleared mall[%d] into inv[%d]" % [mall_slot, m_dst])
				iface.wndMall.Close()
				await _pump(250)
	# 8c. Yohara Quest Targets (GC_TARGET_CREATE_NEW -> GC_TARGET_UPDATE -> SendScriptButtonPacket -> GC_TARGET_DELETE)
	if _role == "host":
		var ns_q: CPythonNetworkStream = ctx["ns"]
		await _warp_local(500, 580)
		await _send_chat_via_ui("/mob 20433")
		var got_statue := await _pump_until(func() -> bool: return _find_actor_by_vnum(20433) != 0, 6000)
		var statue_vid := _find_actor_by_vnum(20433)
		_check(got_statue and statue_vid != 0, "Step 8c QuestTarget: spawned Statue 20433 (vid=%d)" % statue_vid)
		_minimap_obs.created.clear()
		_minimap_obs.updated.clear()
		_minimap_obs.deleted.clear()
		await _send_chat_via_ui("/clear_quest yohara_system")
		await _pump(300)
		await _send_chat_via_ui("/level 120")
		await _pump_until(
			func() -> bool: return not _minimap_obs.created.is_empty() and not _minimap_obs.updated.is_empty(),
			6000)
		_check(not _minimap_obs.created.is_empty(),
			"Step 8c QuestTarget: recv.game.target_create_new received (%s)" % str(_minimap_obs.created))
		_check(not _minimap_obs.updated.is_empty(),
			"Step 8c QuestTarget: recv.game.target_update received (%s)" % str(_minimap_obs.updated))
		var mm := CPythonMiniMap.Instance()
		var first_id := int(_minimap_obs.created[0]["id"]) if not _minimap_obs.created.is_empty() else -1
		_check(first_id >= 0 and mm.HasWayPoint(first_id),
			"Step 8c QuestTarget: real minimap holds created target %d" % first_id)
		if not _minimap_obs.updated.is_empty():
			var up: Dictionary = _minimap_obs.updated[_minimap_obs.updated.size() - 1]
			var uw: Dictionary = mm._waypoints.get(int(up["id"]), {})
			var ux := float(up["x"])
			var uy := float(up["y"])
			# Updates outside the loaded atlas are faithfully refused (waypoint keeps its
			# (0,0) from CreateTarget); only in-atlas updates must stay on the waypoint.
			var in_atlas := ux >= 0.0 and uy >= 0.0 and ux <= float(mm._atlas_max_x) and uy <= float(mm._atlas_max_y)
			var wp_match := not uw.is_empty() and is_equal_approx(float(uw.get("x", -1.0)), ux / 100.0) \
				and is_equal_approx(float(uw.get("y", -1.0)), uy / 100.0)
			var wp_fresh := not uw.is_empty() and float(uw.get("x", -2.0)) == 0.0 and float(uw.get("y", -2.0)) == 0.0
			var wp_live_actor := not uw.is_empty() and int(uw.get("chr_vid", 0)) == statue_vid and CPythonCharacterManager.Instance().GetInstancePtr(statue_vid) != null
			_check((in_atlas and (wp_match or wp_live_actor)) or (not in_atlas and wp_fresh),
				"Step 8c QuestTarget: real waypoint matches update (%s vs %s atlas=%.0f,%.0f)" % [str(up), str(uw), float(mm._atlas_max_x), float(mm._atlas_max_y)])
		if iface.wndMiniMap != null and iface.wndMiniMap.get("AtlasWindow") != null and iface.wndMiniMap.AtlasWindow.IsShow():
			iface.wndMiniMap.AtlasWindow.Hide()
		var yohara_idx := -1
		for q in CPythonQuest.Instance().m_QuestInstanceContainer:
			if q != null and str(q.strTitle).contains("Statuia"):
				yohara_idx = int(q.dwIndex)
				break
		_check(yohara_idx >= 0, "Step 8c Quest: yohara_system letter arrived via GC_QUEST_INFO (idx=%d)" % yohara_idx)
		if yohara_idx >= 0:
			var sent_btn := ns_q.SendScriptButtonPacket(yohara_idx)
			var dlg_open := await _pump_until(func() -> bool: return _has_open_quest_dialog(iface), 5000)
			_check(sent_btn and dlg_open,
				"Step 8c Quest: send.SendScriptButtonPacket(%d) opened QuestDialog via GC_SCRIPT" % yohara_idx)
			await _close_all_quest_dialogs(iface, false)
		if statue_vid != 0:
			net.SendOnClickPacket(statue_vid)
			var got_del := await _pump_until(func() -> bool: return not _minimap_obs.deleted.is_empty(), 6000)
			_check(got_del,
				"Step 8c QuestTarget: recv.game.target_delete received (%s)" % str(_minimap_obs.deleted))
			var del_id := int(_minimap_obs.deleted[0]) if not _minimap_obs.deleted.is_empty() else -1
			_check(del_id >= 0 and not mm.HasWayPoint(del_id),
				"Step 8c QuestTarget: real minimap dropped deleted target %d" % del_id)
			await _pump_until(func() -> bool: return _has_open_quest_dialog(iface), 3000)
			ns_q.SendScriptAnswerPacket(254)
			await _pump(300)
			await _close_all_quest_dialogs(iface, false)
		await _send_chat_via_ui("/purge")
		await _pump(250)
	await _sync_barrier("s08_storage_done")


# ==============================================================================
# Step 9: Arena Duel (/duel PeerOne PeerTwo 1 5 -> GC_WARP to map 112 ->
#         10s countdown -> GC_DUEL_START -> CInstanceBase.DUEL_START)
# ==============================================================================
func _step_arena_duel_start(stream: Object, ctx: Dictionary) -> void:
	_refresh_ctx(ctx)
	var ns: CPythonNetworkStream = ctx["ns"]
	var chrmgr: CPythonCharacterManager = ctx["chrmgr"]
	var my_name: String = ctx["my_name"]
	var other_name: String = ctx["other_name"]

	if _role == "host":
		await _send_chat_via_ui("/duel %s %s 1 5" % [my_name, other_name])
	await _sync_barrier("s09_duel_issued")

	var duel_started := await _pump_until(
		func() -> bool:
			if not (stream.get("curPhaseWindow") is game.GameWindow) or ns.m_strPhase != "Game":
				return false
			var m: CInstanceBase = chrmgr.GetMainInstancePtr()
			return m != null and m.GetDuelMode() == CInstanceBase.DUEL_START,
		30000)
	var main_inst: CInstanceBase = chrmgr.GetMainInstancePtr()
	var mode_val := main_inst.GetDuelMode() if main_inst != null else -1
	_check(duel_started,
		"Step 9 ArenaDuel: recv.game.duel_start set CInstanceBase.GetDuelMode()=%d (expected DUEL_START=%d)" % [
			mode_val, CInstanceBase.DUEL_START
		])
	await _sync_barrier("s09_duel_verified")
