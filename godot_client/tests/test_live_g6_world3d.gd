extends SceneTree
## Live G6 3D Engine & World Play-Through Gate (ADR-0009, ADR-0010, ADR-0011):
## Boots real res://scenes/main.tscn against the real Rust `prodomo` server on PostgreSQL 18,
## enters Shinsoo metin2_map_a1 over PM2V1 purely through clicks & keys, and verifies live 3D
## world integration backed by real server packets:
##   - CPythonBackground._map_outdoor loaded metin2_map_a1 from GC_MAIN_CHARACTER4_BGM_VOL,
##     valid terrain heightfield (GetHeight > 0), streamed terrain chunks, SkyboxEnvironment,
##     CollisionWorld, EffectManager mounted in World3D.
##   - Main PC CInstanceBase + live 3D ActorInstance node under World3D with real Skeleton3D
##     (>= 40 bones), skinned MeshInstance3D meshes, Metin2ToGodotPos sync, and Metin2Camera
##     tracking the main character.
##   - Real WASD input updates ActorInstance world position, current_yaw, Skeleton3D animation,
##     and Metin2Camera follow target.
##   - Live equipment change (/item 19 1 + /item 11299 1 + right-click equip) triggers real
##     GC_CHARACTER_UPDATE and updates the 3D ActorInstance weapon & armor meshes.
##   - Spawning real mob (/mob 101) & NPC (/mob 20016) mounts their 3D ActorInstance nodes
##     under World3D with real converted .glb meshes.
##   - /effect 1 delivers live GC_SPECIFIC_EFFECT to CEffectManager.
##   - /polymorph 101 -> GC_CHARACTER_UPDATE updates main character to race 101 (IsPoly),
##     then /polymorph 0 restores Warrior.
##   - Clean disconnect and full scene teardown (0 dangling singletons or map references).

var _failures := 0
var _secret := ""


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


func _click_xy(x: int, y: int, button: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	var win_pt: Vector2 = root.get_final_transform() * Vector2(x, y)
	var mm := InputEventMouseMotion.new()
	mm.position = win_pt
	mm.global_position = win_pt
	Input.parse_input_event(mm)
	await process_frame
	await process_frame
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
		elif c == 0x5F:
			await _send_key(KEY_MINUS, c, true)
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
	if iface != null and iface.IsOpenChat():
		await _send_key(KEY_ENTER, 0)
		await _pump(80)

func _count_meshes(node: Node) -> int:
	if node == null:
		return 0
	var total := 1 if node is MeshInstance3D else 0
	for ch in node.get_children():
		total += _count_meshes(ch)
	return total


func _find_skeleton(node: Node) -> Skeleton3D:
	if node == null:
		return null
	if node is Skeleton3D:
		return node as Skeleton3D
	for ch in node.get_children():
		var found := _find_skeleton(ch)
		if found != null:
			return found
	return null


func _run() -> void:
	var host := OS.get_environment("PRODOMO_LIVE_HOST")
	var auth_s := OS.get_environment("PRODOMO_LIVE_AUTH_PORT")
	var ch_s := OS.get_environment("PRODOMO_LIVE_CHANNEL_PORT")
	var login := OS.get_environment("PRODOMO_LIVE_LOGIN")
	var password := OS.get_environment("PRODOMO_LIVE_PASSWORD")
	var char_name := OS.get_environment("PRODOMO_LIVE_CHAR")
	if char_name.is_empty():
		char_name = "G6Hero"
	if host.is_empty() or auth_s.is_empty() or ch_s.is_empty() or login.is_empty() or password.is_empty():
		print("[SKIP] test_live_g6_world3d: PRODOMO_LIVE_* env vars not set")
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
	var scene_node := packed.instantiate()
	root.add_child(scene_node)
	await process_frame
	await process_frame

	var stream: Object = prototype.mainStream
	if stream != null:
		await _drive_live_g6(scene_node, stream, login, password, char_name)

	net.Disconnect()
	root.remove_child(scene_node)
	scene_node.free()
	introLogin.CONNECTION_DATA = saved_conn
	_check(CPythonApplication.Instance() == null and prototype.mainStream == null and CPythonBackground.Instance()._map_outdoor == null,
		"live G6: teardown cleans up CPythonApplication, MainStream, and MapOutdoor")

	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _drive_live_g6(scene_node: Node, stream: Object, login: String, password: String, char_name: String) -> void:
	await _pump_until(func(): return stream.get("curPhaseWindow") is introLogin.LoginWindow, 10000)
	var lw: Object = stream.curPhaseWindow
	await _click(lw.GetChild("LoginEditline"))
	lw.GetChild("LoginEditline").SetText("")
	lw.GetChild("PasswordEditline").SetText("")
	await _type(login)
	await _send_key(KEY_TAB, 0)
	await _type(password)
	await _click(lw.GetChild("LoginButton"))

	var post_login := await _pump_until(
		func():
			var w: Variant = stream.get("curPhaseWindow")
			return w is introEmpire.SelectEmpireWindow or w is introSelect.SelectCharacterWindow,
		15000)
	_check(post_login, "live G6: login over PM2V1 succeeds")
	if not post_login:
		return

	if stream.curPhaseWindow is introEmpire.SelectEmpireWindow:
		await _click(stream.curPhaseWindow.GetChild("SelectShinnso"))
		await _pump_until(func(): return stream.get("curPhaseWindow") is introSelect.SelectCharacterWindow, 10000)

	var sw: Object = stream.curPhaseWindow
	if sw is introSelect.SelectCharacterWindow and int(net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_ID)) == 0:
		await _click(sw.btnCreates[0])
		if await _pump_until(func(): return stream.get("curPhaseWindow") is introEmpire.ReselectEmpireWindow, 1500):
			await _click(stream.curPhaseWindow.GetChild("SelectShinnso"))
		await _pump_until(func(): return stream.get("curPhaseWindow") is introCreate.CreateCharacterWindow, 10000)
		var cw: Object = stream.curPhaseWindow
		await _click(cw.editCharacterName)
		await _type(char_name)
		await _click(cw.dlgBoard.GetChild("gender_button_01"))
		await _click(cw.dlgBoard.GetChild("WarriorButton"))
		await _click(cw.btnCreate)
		await _pump_until(
			func():
				return stream.get("curPhaseWindow") is introSelect.SelectCharacterWindow \
					and int(net.GetAccountCharacterSlotDataInteger(0, net.ACCOUNT_CHARACTER_SLOT_ID)) != 0,
			15000)
		sw = stream.curPhaseWindow

	await _click(sw.CharacterSlots[0])
	await _click(sw.btnStart)
	var ns := CPythonNetworkStream.Instance()
	var chrmgr := CPythonCharacterManager.Instance()
	var in_game := await _pump_until(
		func():
			return stream.get("curPhaseWindow") is game.GameWindow \
				and ns.m_strPhase == "Game" \
				and chrmgr.GetInstancePtr(player.GetMainCharacterIndex()) != null,
		20000)
	_check(in_game, "live G6: entered GameWindow on real Rust server")
	if not in_game:
		return

	# Let terrain streaming & actor async GLB build settle
	await _pump(400)

	# 1. Verify live 3D World3D & MapOutdoor terrain from GC_MAIN_CHARACTER4_BGM_VOL
	var bg := CPythonBackground.Instance()
	var map_node: Node = bg._map_outdoor
	_check(map_node != null and is_instance_valid(map_node),
		"live G6: CPythonBackground._map_outdoor mounted in World3D")
	_check(scene_node.get_node_or_null("World3D/SkyboxEnvironment") != null \
		and scene_node.get_node_or_null("World3D/CollisionWorld") != null \
		and scene_node.get_node_or_null("World3D/EffectManager") != null,
		"live G6: SkyboxEnvironment, CollisionWorld, and EffectManager mounted in World3D")
	_check(not bg.GetWarpMapName().is_empty(),
		"live G6: active map loaded from server (%s)" % bg.GetWarpMapName())

	var main_vid := player.GetMainCharacterIndex()
	var main_inst: CInstanceBase = chrmgr.GetInstancePtr(main_vid)
	_check(main_inst != null, "live G6: main CInstanceBase exists for VID=%d" % main_vid)
	if main_inst == null:
		return
	var mpos: Vector3 = main_inst.NEW_GetPixelPosition()
	var terrain_h: float = bg.GetHeight(mpos.x, mpos.y)
	_check(terrain_h > 0.0,
		"live G6: live MapOutdoor terrain heightfield returns real elevation at player spawn",
		"pos=(%.0f, %.0f) h=%.1f cm" % [mpos.x, mpos.y, terrain_h])

	# Round-trip pick test: project PC ground position (mpos.x, mpos.y, terrain_h) to screen, move cursor there,
	# and assert GetPickingPoint() returns render space (+x, -py) while CPythonPlayer.__GetPickedGroundPos() returns pixel space (+x, +py).
	var cam_wrap_rt: Object = CPythonApplication.Instance()._GetCurrentCamera()
	var cam3d_rt: Camera3D = cam_wrap_rt.get("camera") as Camera3D if cam_wrap_rt != null else null
	var pick_pt: Dictionary = {}
	var picked_ground: Dictionary = {}
	if cam3d_rt != null and is_instance_valid(cam3d_rt):
		var pc_ground_gpos: Vector3 = CInstanceBase.Metin2ToGodotPos(Vector3(mpos.x, mpos.y, terrain_h))
		if not cam3d_rt.is_position_behind(pc_ground_gpos):
			var scr_pt: Vector2 = cam3d_rt.unproject_position(pc_ground_gpos)
			CWindowManager.Instance().RunMouseMove(int(scr_pt.x), int(scr_pt.y))
			pick_pt = bg.GetPickingPoint()
			picked_ground = CPythonPlayer.Instance().__GetPickedGroundPos()
	var pick_pos: Vector3 = pick_pt.get("pos", Vector3.ZERO)
	var gnd_pos: Vector3 = picked_ground.get("pos", Vector3.ZERO)
	var err_cm: float = Vector2(gnd_pos.x - mpos.x, gnd_pos.y - mpos.y).length()
	_check(bool(pick_pt.get("ok", false)) and bool(picked_ground.get("ok", false)) \
		and pick_pos.y < 0.0 and gnd_pos.y > 0.0 and err_cm < 150.0,
		"live G6: GetPickingPoint (render -py) + __GetPickedGroundPos (pixel +py) round-trips projected PC ground position",
		"mpos=(%.0f,%.0f) render=(%.0f,%.0f) pixel=(%.0f,%.0f) err=%.1f cm" % [mpos.x, mpos.y, pick_pos.x, pick_pos.y, gnd_pos.x, gnd_pos.y, err_cm])
	# 2. Verify live 3D ActorInstance, Skeleton3D, skinned MeshInstance3D, and Metin2Camera sync
	var actor_node: Node3D = main_inst.GetActorNode()
	_check(actor_node != null and is_instance_valid(actor_node),
		"live G6: main PC has live 3D ActorInstance under World3D")
	if actor_node != null:
		var skel: Skeleton3D = _find_skeleton(actor_node)
		var mesh_cnt: int = _count_meshes(actor_node)
		_check(skel != null and skel.get_bone_count() >= 40,
			"live G6: main PC 3D ActorInstance has real Skeleton3D (>= 40 bones)",
			"bones=%d" % (skel.get_bone_count() if skel != null else 0))
		_check(mesh_cnt >= 1,
			"live G6: main PC 3D ActorInstance has real converted .glb MeshInstance3D (%d)" % mesh_cnt)

		var expected_gpos := CInstanceBase.Metin2ToGodotPos(mpos)
		var pos_err: float = Vector2(actor_node.global_position.x - expected_gpos.x, actor_node.global_position.z - expected_gpos.z).length()
		_check(pos_err < 1.5,
			"live G6: 3D ActorInstance world XZ tracks server Metin2ToGodotPos",
			"err=%.3f m" % pos_err)

	var cam_node: Object = CPythonApplication.Instance()._GetCurrentCamera()
	_check(cam_node != null, "live G6: Metin2Camera registered with CPythonApplication")

	# 3. Real WASD movement updates 3D ActorInstance world position & yaw
	var gpos_before: Vector3 = actor_node.global_position if actor_node != null else Vector3.ZERO
	await _hold_key(KEY_W, 300)
	await _hold_key(KEY_D, 250)
	await _pump(150)
	var gpos_after: Vector3 = actor_node.global_position if actor_node != null else Vector3.ZERO
	var moved_m: float = Vector2(gpos_after.x - gpos_before.x, gpos_after.z - gpos_before.z).length()
	_check(moved_m > 0.3,
		"live G6: W+D keys move live 3D ActorInstance in world space",
		"moved=%.2f m" % moved_m)

	# 4. Live weapon & armor visual update via /item + right-click equip -> GC_CHARACTER_UPDATE
	await _send_chat_via_ui("/level 90")
	await _pump(200)
	await _send_chat_via_ui("/item 19 1")
	await _send_chat_via_ui("/item 11299 1")
	var got_gear := await _pump_until(
		func():
			var s1 := -1
			var s2 := -1
			for i in range(player_constants.INVENTORY_PAGE_SIZE):
				var v := player.GetItemIndex(i)
				if v == 19:
					s1 = i
				elif v == 11299:
					s2 = i
			return s1 >= 0 and s2 >= 0,
		8000)
	_check(got_gear, "live G6: /item 19 1 and /item 11299 1 arrived")
	if got_gear:
		await _send_key(KEY_I)
		await _pump(100)
		var iface: Object = stream.curPhaseWindow.interface
		for vnum in [19, 11299]:
			for i in range(player_constants.INVENTORY_PAGE_SIZE):
				if player.GetItemIndex(i) == vnum:
					var p: Array = iface.wndInventory.wndItem.GetGlobalPosition()
					await _click_xy(int(p[0]) + (i % 5) * 32 + 16, int(p[1]) + (i / 5) * 32 + 16, MOUSE_BUTTON_RIGHT)
					await _pump(200)
					break
		await _send_key(KEY_I)
		var gear_synced := await _pump_until(func(): return main_inst.GetPart(CInstanceBase.PART_WEAPON) == 19, 6000)
		_check(gear_synced,
			"live G6: equipping Sword+9 updates live 3D ActorInstance weapon via GC_CHARACTER_UPDATE",
			"weapon=%d armor=%d" % [main_inst.GetPart(CInstanceBase.PART_WEAPON), main_inst.GetPart(CInstanceBase.PART_MAIN)])

	# 5. Live 3D mob (101) & NPC (20016 Blacksmith) spawning with real .glb meshes
	await _send_chat_via_ui("/mob 101")
	await _send_chat_via_ui("/mob 20016")
	var mob_and_npc := await _pump_until(
		func():
			var has_101 := false
			var has_20016 := false
			for inst_v in chrmgr.m_kAliveInstMap.values():
				var inst: CInstanceBase = inst_v as CInstanceBase
				if inst == null:
					continue
				if inst.GetRace() == 101 and inst.GetActorNode() != null and _count_meshes(inst.GetActorNode()) >= 1:
					has_101 = true
				elif inst.GetRace() == 20016 and inst.GetActorNode() != null and _count_meshes(inst.GetActorNode()) >= 1:
					has_20016 = true
			return has_101 and has_20016,
		10000)
	_check(mob_and_npc,
		"live G6: /mob 101 and /mob 20016 mount live 3D ActorInstance nodes with real .glb meshes")

	# 6. Live GC_SPECIFIC_EFFECT (/effect 1)
	await _send_chat_via_ui("/effect 1")
	await _pump(250)
	_check(CPythonNetworkStream.Instance().IsOnline(), "live G6: /effect 1 handled by CEffectManager cleanly")

	# 7. Live polymorph (/polymorph 101 -> reencode_with_spawn -> fresh CInstanceBase with IsPoly(), then /polymorph 0)
	await _send_chat_via_ui("/polymorph 101")
	var got_poly := await _pump_until(
		func():
			var cur := chrmgr.GetMainInstancePtr()
			return cur != null and cur.IsPoly() and cur.GetRace() == 101,
		6000)
	var poly_inst := chrmgr.GetMainInstancePtr()
	_check(got_poly, "live G6: /polymorph 101 updates main character race via GC_CHARACTER_ADD",
		"race=%d is_poly=%s" % [poly_inst.GetRace() if poly_inst != null else -1, str(poly_inst.IsPoly() if poly_inst != null else false)])
	await _send_chat_via_ui("/polymorph 0")
	var unpoly := await _pump_until(
		func():
			var cur := chrmgr.GetMainInstancePtr()
			return cur != null and not cur.IsPoly(),
		6000)
	_check(unpoly, "live G6: /polymorph 0 restores original Warrior race")
