extends SceneTree
## Comprehensive End-to-End Parity & Protocol Verification Suite
## for the Metin2 Prodomo 5.3 -> Godot 4.7.2 port.
## Run: Godot --headless --path godot_client --script res://tests/test_metin2_port.gd

var _pass_count: int = 0
var _fail_count: int = 0


func _assert(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		_pass_count += 1
		print("  [PASS] %s%s" % [label, (" — " + detail) if detail != "" else ""])
	else:
		_fail_count += 1
		printerr("  [FAIL] %s%s" % [label, (" — " + detail) if detail != "" else ""])


func _init() -> void:
	call_deferred("_run_all")


func _run_all() -> void:
	print("============================================================")
	print("  Metin2 Prodomo 5.3 -> Godot 4.7.2 Full E2E Parity Suite   ")
	print("============================================================")

	await _test_native_vfs_and_databases()
	await _test_3d_assets_and_multi_biome_maps()
	await _test_audio_streams()
	await _test_online_only_sash_minimap_physics_and_glb()
	await _test_live_loopback_tcp_protocol()
	await _test_combat_hair_and_vfx_regressions()
	var snd: Node = root.get_node_or_null("SoundMgr")
	if snd != null and snd.has_method(&"_exit_tree"):
		snd.call(&"_exit_tree")
	await process_frame
	await process_frame

	print("============================================================")
	print("  RESULT: %d PASSED, %d FAILED" % [_pass_count, _fail_count])
	print("============================================================")
	quit(0 if _fail_count == 0 else 1)

func _test_native_vfs_and_databases() -> void:
	print("\n[1] Native GDExtension, VFS, Crypto, & Databases")
	var vfs: Node = root.get_node_or_null("VFS")
	_assert(vfs != null and vfs.is_ready, "VFS autoload initialized", "entries=%d" % (vfs.entry_count if vfs else 0))
	_assert(vfs != null and vfs.entry_count >= 70000, "Modern assets/ manifest indexed (no .pd2/.data packs)", "count=%d" % vfs.entry_count)

	# XTEA & Myevan key round-trip (both aligned and unaligned lengths)
	var key4 := PackedInt32Array([45129401, 92367215, 681285731, 1710201])
	var plain := "Metin2Prodomo53!".to_utf8_buffer()
	var enc: PackedByteArray = vfs.tea_encrypt(plain, key4)
	var dec: PackedByteArray = vfs.tea_decrypt(enc, key4)
	_assert(enc.size() == 16 and enc != plain and dec == plain, "XTEA 16-byte round-trip")

	var unaligned := "Hello".to_utf8_buffer() # 5 bytes -> pads to 8
	var enc_u: PackedByteArray = vfs.tea_encrypt(unaligned, key4)
	var dec_u: PackedByteArray = vfs.tea_decrypt(enc_u, key4)
	_assert(enc_u.size() == 8 and dec_u.slice(0, 5) == unaligned, "XTEA unaligned 5B -> 8B zero-pad round-trip")

	var myevan: PackedInt32Array = vfs.build_myevan_decrypt_key(key4)
	_assert(myevan.size() == 4 and myevan != key4, "Myevan asymmetric key derivation")

	# Databases
	var locale: Node = root.get_node_or_null("Locale")
	var item_db: Node = root.get_node_or_null("ItemDB")
	var mob_db: Node = root.get_node_or_null("MobDB")
	var skill_db: Node = root.get_node_or_null("SkillDB")
	_assert(locale != null and locale.game_strings.size() > 1000, "Locale tables loaded", "game=%d" % locale.game_strings.size())
	_assert(item_db != null and item_db.items.size() > 7000, "ItemDB loaded item_proto JSON", "items=%d" % item_db.items.size())
	_assert(item_db.get_item_name(19) == "Sabie+9", "ItemDB vnum 19 resolved", item_db.get_item_name(19))
	_assert(mob_db != null and mob_db.mobs.size() > 1600, "MobDB loaded mob_proto JSON", "mobs=%d" % mob_db.mobs.size())
	_assert(mob_db.get_mob_name(20016) == "Fierar", "MobDB vnum 20016 Blacksmith resolved", mob_db.get_mob_name(20016))
	_assert(skill_db != null and skill_db.skills.size() >= 100, "SkillDB loaded SkillTable.txt", "skills=%d" % skill_db.skills.size())


func _test_3d_assets_and_multi_biome_maps() -> void:
	print("\n[2] 3D Models (.glb), Textures (PNG), & Multi-Biome Maps")
	var cache: Node = root.get_node_or_null("AssetCache")

	var dds_tex: Texture2D = cache.load_texture("d:/ymir work/pc/warrior/warrior_face.dds")
	_assert(dds_tex != null and dds_tex.get_width() == 256, "Texture resolved via manifest (warrior_face.dds -> .png)", "%dx%d" % [dds_tex.get_width() if dds_tex else 0, dds_tex.get_height() if dds_tex else 0])

	# Magic-byte PNG shipped as .tga (Prodomo country flag)
	var flag_tex: Texture2D = cache.load_texture("d:/ymir work/ui/game/flag/ro.tga")
	_assert(flag_tex != null and flag_tex.get_width() > 0, "Sniffed PNG-as-TGA flag decode (ro.tga)", "%dx%d" % [flag_tex.get_width() if flag_tex else 0, flag_tex.get_height() if flag_tex else 0])

	# Converted glTF 2.0: PC model + skeleton, prop, skeletal animation
	var novice_scene: PackedScene = cache.load_glb_scene("d:/ymir work/pc/warrior/warrior_novice.gr2")
	var novice_root: Node = novice_scene.instantiate() if novice_scene != null else null
	var novice_skel: Skeleton3D = null
	if novice_root != null:
		var stack: Array[Node] = [novice_root]
		while not stack.is_empty() and novice_skel == null:
			var n: Node = stack.pop_back()
			if n is Skeleton3D:
				novice_skel = n
			for c in n.get_children():
				stack.append(c)
	var novice_meshes := 0
	if novice_root != null:
		var mstack: Array[Node] = [novice_root]
		while not mstack.is_empty():
			var n: Node = mstack.pop_back()
			if n is MeshInstance3D:
				novice_meshes += 1
			for c in n.get_children():
				mstack.append(c)
	_assert(novice_root != null and novice_skel != null and novice_skel.get_bone_count() == 75 and novice_meshes == 3,
		"GLB PC model + full 75-bone skeleton + 3 skinned meshes",
		"bones=%d meshes=%d" % [novice_skel.get_bone_count() if novice_skel else 0, novice_meshes])
	if novice_root != null:
		novice_root.free()

	var prop_scene: PackedScene = cache.load_glb_scene("d:/ymir work/item/etc/plechito/elephant_stone_piece.gr2")
	var prop_root: Node = prop_scene.instantiate() if prop_scene != null else null
	var prop_meshes := 0
	if prop_root != null:
		var pstack: Array[Node] = [prop_root]
		while not pstack.is_empty():
			var n: Node = pstack.pop_back()
			if n is MeshInstance3D:
				prop_meshes += 1
			for c in n.get_children():
				pstack.append(c)
	_assert(prop_root != null and prop_meshes >= 1, "GLB prop model loads with meshes", "meshes=%d" % prop_meshes)
	if prop_root != null:
		prop_root.free()

	var wait_scene: PackedScene = cache.load_glb_scene("d:/ymir work/pc/warrior/general/wait.gr2")
	var wait_root: Node = wait_scene.instantiate() if wait_scene != null else null
	var wait_tracks := 0
	if wait_root != null:
		var wstack: Array[Node] = [wait_root]
		while not wstack.is_empty() and wait_tracks == 0:
			var n: Node = wstack.pop_back()
			if n is AnimationPlayer:
				for aname in (n as AnimationPlayer).get_animation_list():
					var a: Animation = (n as AnimationPlayer).get_animation(aname)
					if a != null:
						wait_tracks = maxi(wait_tracks, a.get_track_count())
			for c in n.get_children():
				wstack.append(c)
	_assert(wait_root != null and wait_tracks > 50, "GLB motion file carries skeletal animation", "tracks=%d" % wait_tracks)
	if wait_root != null:
		wait_root.free()

	var gr2_loader_res: GDScript = load("res://scripts/graphics/gr2_model_loader.gd")
	var gr2_built: Dictionary = gr2_loader_res.call("build_model_node", "d:/ymir work/pc/warrior/warrior_novice.gr2")
	var skel: Skeleton3D = gr2_built.get("skeleton") as Skeleton3D
	var anim_res: Animation = gr2_loader_res.call("load_gr2_animation", "d:/ymir work/pc/warrior/general/wait.gr2", skel, true)
	_assert(gr2_built.get("ok", false) and skel != null and anim_res != null and anim_res.get_track_count() > 50,
		"Gr2ModelLoader builds live Skeleton3D + bound wait.gr2 Animation", "tracks=%d" % (anim_res.get_track_count() if anim_res else 0))
	if gr2_built.get("root") != null:
		gr2_built["root"].free()

	# SpeedTree with real leaf texture resolution
	var spt_builder: GDScript = load("res://scripts/world/speed_tree_builder.gd")
	var tree_mesh: ArrayMesh = spt_builder.call("build_tree_mesh", "d:/ymir work/tree/b1_baobab_rt.spt")
	var leaf_ok := false
	if tree_mesh != null:
		for si in range(tree_mesh.get_surface_count()):
			var sm := tree_mesh.surface_get_material(si) as ShaderMaterial
			if sm != null and bool(sm.get_shader_parameter(&"has_tex")):
				leaf_ok = true
				break
	_assert(tree_mesh != null and leaf_ok,
		"SpeedTreeBuilder resolves alpha-cutout leaf texture")

	# PropertyManager + Multi-biome MapOutdoor streaming
	var prop_mgr_script: GDScript = load("res://scripts/world/property_manager.gd")
	var prop_mgr: RefCounted = prop_mgr_script.new()
	prop_mgr.call("load_all_properties")
	_assert(prop_mgr.get("properties").size() > 3000, "PropertyManager indexed .prb/.prt/.pre/.pra CRC table", "props=%d" % prop_mgr.get("properties").size())

	var map_script: GDScript = load("res://scripts/world/map_outdoor.gd")
	var map_node: Node3D = map_script.new()
	root.add_child(map_node)
	var maps: PackedStringArray = map_node.call("get_all_map_names")
	_assert(maps.size() >= 70, "MapOutdoor parsed world map catalog", "maps=%d" % maps.size())

	# Test 4 distinct biomes: Jinno Village, Shinsoo Village, Yongbi Desert, Mt. Sohan Snow
	for map_name in ["metin2_map_c1", "metin2_map_a1", "metin2_map_n_desert_01", "map_n_snowm_01"]:
		var meta: Dictionary = map_node.call("load_map", map_name)
		var spawn: Vector3 = meta.get("default_spawn", Vector3(384.0, 0.0, 384.0))
		map_node.call("preload_around", spawn)
		var h: float = map_node.call("get_height", spawn.x, spawn.z)
		_assert(int(meta.get("size_x", 0)) > 0 and h > -50.0 and h < 600.0,
			"Biome map '%s' loaded & streamed terrain chunks" % map_name,
			"size=%dx%d h=%.2fm" % [int(meta.get("size_x", 0)), int(meta.get("size_y", 0)), h])

	map_node.free()
	gr2_loader_res.call("clear_caches")
	spt_builder.call("clear_caches")


func _test_audio_streams() -> void:
	print("\n[3] MilesLib Audio (BGM MP3 + 2D/3D WAV SFX)")
	var sound: Node = root.get_node_or_null("SoundMgr")
	var vfs: Node = root.get_node_or_null("VFS")
	_assert(sound != null, "SoundMgr autoload alive")
	var bgm_stream: AudioStream = sound.call("_load_audio_stream", "bgm/login_window.mp3", true)
	var town_bgm: AudioStream = sound.call("_load_audio_stream", "bgm/m2bg.mp3", true)
	var desert_bgm: AudioStream = sound.call("_load_audio_stream", "bgm/desert.mp3", true)
	_assert(bgm_stream is AudioStreamMP3 and bgm_stream.get_length() > 10.0,
		"Decoded bgm/login_window.mp3 via VFS", "len=%.1fs" % (bgm_stream.get_length() if bgm_stream else 0.0))
	_assert(town_bgm is AudioStreamMP3 and town_bgm.get_length() > 30.0,
		"Decoded bgm/m2bg.mp3 (Prodomo village theme) via VFS", "len=%.1fs" % (town_bgm.get_length() if town_bgm else 0.0))
	_assert(desert_bgm is AudioStreamMP3 and desert_bgm.get_length() > 30.0,
		"Decoded bgm/desert.mp3 via VFS", "len=%.1fs" % (desert_bgm.get_length() if desert_bgm else 0.0))
	var wav_files: PackedStringArray = vfs.list_files("sound/ui/", ".wav")
	if wav_files.is_empty():
		wav_files = vfs.list_files("sound/", ".wav")
	var wav_ok := false
	var wav_name := ""
	for wf in wav_files:
		var ws: AudioStream = sound.call("_load_audio_stream", wf, false)
		if ws is AudioStreamWAV and (ws as AudioStreamWAV).data.size() > 64:
			wav_ok = true
			wav_name = wf
			break
	_assert(wav_ok, "Decoded real .wav SFX via VFS", wav_name)


func _test_online_only_sash_minimap_physics_and_glb() -> void:
	print("\n[4] Online-Only Guard, Sash/Aura Scale & Rigging, Minimap Arrow, Physics/Collision, & Modern glTF .glb")
	var net: Node = root.get_node_or_null("NetClient")
	var pstate: Node = root.get_node_or_null("PlayerState")
	var idb: Node = root.get_node_or_null("ItemDB")
	var prodomo: Node = root.get_node_or_null("ProdomoSystems")
	var ac: Node = root.get_node_or_null("AssetCache")

	# 4a. Strictly online-only NetClient (no offline bypass)
	_assert(not ResourceLoader.exists("res://scripts/net/local_server.gd") and net.mode == net.Mode.ONLINE_TCP,
		"Offline LocalMetin2Server removed; NetClient is strictly ONLINE_TCP")
	var fail_box := {"reason": ""}
	var on_fail := func(r: String) -> void: fail_box["reason"] = r
	net.login_failed.connect(on_fail)
	net.connect_login("", 30001, 30003, "alice", "pass1234", "prodomo_rust", "CH1")
	_assert(fail_box["reason"] == "INVALID_SERVER_ADDRESS" and net.phase != net.Phase.SELECT and net.phase != net.Phase.GAME,
		"Client refuses login without valid server address (never enters game offline)", "reason=%s" % str(fail_box["reason"]))
	net.login_failed.disconnect(on_fail)
	net.disconnect_to_login()

	# 4b. ItemDB item_scale.txt & aura_scale.txt loading
	var sscale: Dictionary = idb.call("get_item_scale", 85004, 0) # Warrior M (inherits 85001..85005)
	var ascale: Dictionary = idb.call("get_aura_scale", 49001, 0) # Warrior M
	var sc_v: Vector3 = sscale.get("scale", Vector3.ZERO)
	var sp_v: Vector3 = sscale.get("pos", Vector3.ZERO)
	_assert(bool(sscale.get("found", false)) and absf(sc_v.x - 0.78) < 0.02 and absf(sp_v.y - 0.30) < 0.02,
		"ItemDB parsed item_scale.txt (85004 Warrior M -> scale=0.78,0.78,0.83 pos_y=0.30)",
		"scale=%s pos=%s" % [str(sc_v), str(sp_v)])
	_assert(bool(ascale.get("found", false)) and absf(float(ascale.get("particle_scale", 0.0)) - 0.8) < 0.02,
		"ItemDB parsed aura_scale.txt (49001 Warrior M -> particle_scale=0.8)",
		"mesh_scale=%s pscale=%.2f" % [str(ascale.get("mesh_scale", Vector3.ZERO)), float(ascale.get("particle_scale", 0.0))])

	# 4c. Sash & Aura visual rigging on Warrior M (centered on upper back, real .mse aura with zero placeholder TorusMesh)
	var rm = load("res://scripts/actors/race_manager.gd").new()
	var em = load("res://scripts/effects/effect_manager.gd").new()
	root.add_child(em)
	var actor_cls = load("res://scripts/actors/actor_instance.gd")
	var w_actor = actor_cls.new()
	root.add_child(w_actor)
	w_actor.set_effect_manager(em)
	w_actor.init_from_info({
		"vid": 9950, "name": "SashHero", "race": 0, "type": 6, "is_pc": true, "is_main": true,
		"armor_vnum": 11299, "weapon_vnum": 19, "sash_vnum": 85004, "aura_vnum": 49001,
	})
	w_actor.setup_visuals(rm)
	w_actor.tick_actor(0.05, null)
	await process_frame
	var sash_ok := false
	var sash_center := Vector3.ZERO
	if w_actor._sash_node != null and is_instance_valid(w_actor._sash_node):
		# Confirm sash scale holder has item_scale applied and bone proxy tracks Bip01 Spine2
		var sc_ok: bool = w_actor._sash_node.scale.x < 0.90 and w_actor._sash_node.position.y > 0.20
		var proxy_y: float = w_actor._sash_bone_proxy.position.y if w_actor._sash_bone_proxy != null else 0.0
		sash_center = Vector3(w_actor._sash_bone_proxy.position.x, proxy_y * w_actor._sash_node.scale.y + w_actor._sash_node.position.y, w_actor._sash_bone_proxy.position.z)
		sash_ok = sc_ok and absf(sash_center.x) < 0.35 and sash_center.y > 0.45 and sash_center.y < 1.85
	_assert(sash_ok, "Sash (85004) mounted via item_scale + Bip01 Spine2 pose (no 1.5m sideways drift)", "center=%s" % str(sash_center))
	var has_torus_aura := false
	if w_actor._aura_node != null and is_instance_valid(w_actor._aura_node):
		for ch in w_actor._aura_node.get_children():
			if ch is MeshInstance3D and (ch as MeshInstance3D).mesh is TorusMesh:
				has_torus_aura = true
	_assert(w_actor._aura_node != null and not has_torus_aura, "Aura (49001) uses real looping .mse effect (no placeholder blue TorusMesh)")

	# 4d. Constant-speed Metin2 turning (1200 deg/s) & MiniMap arrow tracks current_yaw
	w_actor.set_yaw_degrees(0.0, true)
	w_actor.set_yaw_degrees(120.0, false)
	w_actor.tick_actor(0.05, null) # 1200 deg/s * 0.05s = 60 deg step
	var deg_turned: float = rad_to_deg(w_actor.current_yaw)
	_assert(deg_turned > 50.0 and deg_turned < 70.0, "ActorInstance turns at authentic Metin2 1200 deg/s linear rate", "turned=%.1f deg in 50ms" % deg_turned)
	var mm_cls = load("res://scripts/ui/minimap_ui.gd")
	var mm_ui = mm_cls.new()
	var am_tmp = load("res://scripts/actors/actor_manager.gd").new()
	root.add_child(am_tmp)
	am_tmp.actors[w_actor.vid] = w_actor
	am_tmp.main_vid = w_actor.vid
	root.add_child(mm_ui)
	mm_ui.bind_world(null, am_tmp, null)
	var radar_yaw: float = float(mm_ui._radar_canvas.call("_get_player_yaw"))
	_assert(absf(radar_yaw - w_actor.current_yaw) < 0.001 and absf(radar_yaw) > 0.5,
		"MiniMapUI player arrow reads live ActorInstance.current_yaw (not frozen 0.0 rotation.y)",
		"radar_yaw=%.3f actor_yaw=%.3f" % [radar_yaw, w_actor.current_yaw])
	am_tmp.actors.erase(w_actor.vid)
	mm_ui.queue_free()
	am_tmp.queue_free()
	w_actor.queue_free()
	em.queue_free()
	await process_frame

	# 4e. CollisionWorld continuous tangent sliding, dynamic Stone blocking, & escape-from-blocked spawn
	var cw = load("res://scripts/physics/collision_world.gd").new()
	root.add_child(cw)
	cw.set_map_bounds(512.0, 512.0)
	# Diagonal 45-deg OBB wall at (50, 0, 50)
	cw.add_raw_collider({
		"type": cw.COLLISION_TYPE_OBB,
		"position": Vector3(50.0, 0.0, 50.0),
		"dimensions": Vector3(4.0, 3.0, 0.6),
		"rotation": Quaternion(Vector3.UP, deg_to_rad(45.0)),
		"radius": 4.2,
	})
	var start_w := Vector3(48.5, 0.0, 51.2)
	var want_w := start_w + Vector3(1.5, 0.0, 0.0) # Push obliquely into diagonal wall
	var slid_w: Vector3 = cw.resolve_movement(start_w, want_w, 0.45)
	var slid_moved: float = Vector2(slid_w.x - start_w.x, slid_w.z - start_w.z).length()
	_assert(slid_moved > 0.25 and not cw.is_position_blocked(slid_w, 0.45),
		"CollisionWorld slides smoothly along diagonal OBB wall without snagging",
		"moved=%.2fm to %s" % [slid_moved, str(slid_w)])
	# Dynamic Metin Stone blocking
	var stone_obs := [{"pos": Vector3(100.0, 0.0, 100.0), "radius": 1.05, "hard": true}]
	var res_stone: Vector3 = cw.resolve_movement(Vector3(98.2, 0.0, 100.0), Vector3(99.8, 0.0, 100.0), 0.50, stone_obs)
	var dist_stone: float = Vector2(res_stone.x - 100.0, res_stone.z - 100.0).length()
	_assert(dist_stone >= 1.45, "CollisionWorld blocks player against dynamic Metin Stone collider", "dist=%.2fm" % dist_stone)
	# Escape-from-blocked spawn guarantee: start overlapping collider edge -> must be able to walk OUT
	var trapped_start := Vector3(50.2, 0.0, 50.2)
	var escape_want := Vector3(47.0, 0.0, 53.0)
	var escaped: Vector3 = cw.resolve_movement(trapped_start, escape_want, 0.45)
	_assert(Vector2(escaped.x - trapped_start.x, escaped.z - trapped_start.z).length() > 0.3,
		"CollisionWorld allows escaping when spawned overlapping a blocked collider",
		"from=%s -> %s" % [str(trapped_start), str(escaped)])
	cw.queue_free()
	await process_frame

	# 4f. Prodomo systems sanity (Multi-Farm, Daily Gift, Biologist)
	var mf_before: bool = prodomo.multifarm_active
	prodomo.toggle_multifarm()
	_assert(prodomo.multifarm_active != mf_before, "Prodomo Multi-Farm Block toggle")
	_assert(prodomo.claim_daily_gift(1), "Prodomo Daily Gift claim grants inventory item")
	var bio_before: int = int(prodomo.biologist_missions[prodomo.biologist_current_idx]["delivered"])
	prodomo.deliver_biologist_item()
	_assert(int(prodomo.biologist_missions[prodomo.biologist_current_idx]["delivered"]) == bio_before + 1, "Prodomo Biologist item delivery")

	# 4g. Converted glTF 2.0 (.glb) sash loads with meshes
	var glb_sash_scene: PackedScene = ac.load_glb_scene("d:/ymir work/item/wing/Acce_01_85_004.gr2")
	_assert(glb_sash_scene != null, "Manifest resolves sash .gr2 to converted .glb")
	if glb_sash_scene != null:
		var gr2_cls_m = load("res://scripts/graphics/gr2_model_loader.gd")
		var glb_built: Dictionary = gr2_cls_m.call("build_model_node", "d:/ymir work/item/wing/Acce_01_85_004.gr2")
		_assert(bool(glb_built.get("ok", false)) and not (glb_built.get("mesh_instances", []) as Array).is_empty(),
			"Converted glTF 2.0 (.glb) sash built with meshes")
		if glb_built.get("root", null) != null:
			(glb_built["root"] as Node).queue_free()


func _test_live_loopback_tcp_protocol() -> void:
	print("\n[5] Live Loopback TCP Protocol (ServerStateChecker + Auth XTEA + Game Myevan + 4B Headers)")
	var vfs: Node = root.get_node_or_null("VFS")
	var net: Node = root.get_node_or_null("NetClient")
	var pstate: Node = root.get_node_or_null("PlayerState")
	var static_key: PackedInt32Array = PacketCodec.string_to_xtea_key(PacketCodec.STATIC_XTEA_KEY_STR)

	# 5a. ServerStateChecker (206 -> 210) over real TCPServer
	var probe_srv := TCPServer.new()
	var probe_port := 39101
	var err_p := probe_srv.listen(probe_port, "127.0.0.1")
	_assert(err_p == OK, "Bound loopback ServerStateChecker TCPServer", "port=%d" % probe_port)
	var probe_state := {"res": {}}
	var on_probe := func(st: Dictionary) -> void: probe_state["res"] = st
	net.channel_status_updated.connect(on_probe)
	net.probe_channel_status("127.0.0.1", [probe_port])

	var srv_peer: StreamPeerTCP = null
	for _step in range(80):
		net._process(0.016)
		if srv_peer == null and probe_srv.is_connection_available():
			srv_peer = probe_srv.take_connection()
			srv_peer.set_no_delay(true)
		if srv_peer != null:
			srv_peer.poll()
			if srv_peer.get_status() == StreamPeerTCP.STATUS_CONNECTED and srv_peer.get_available_bytes() >= 1:
				var req: Array = srv_peer.get_partial_data(1)
				if int(req[0]) == OK and (req[1] as PackedByteArray)[0] == PacketCodec.HEADER_CG_STATE_CHECKER:
					var resp := PackedByteArray()
					resp.resize(8)
					resp[0] = PacketCodec.HEADER_GC_RESPOND_CHANNELSTATUS
					resp.encode_s32(1, 1)
					resp.encode_u16(5, probe_port)
					resp[7] = 1 # ONLINE
					srv_peer.put_data(resp)
		if not (probe_state["res"] as Dictionary).is_empty():
			break
		OS.delay_msec(5)

	var probe_result: Dictionary = probe_state["res"]
	_assert(int(probe_result.get(probe_port, 0)) == 1, "Live TCP ServerStateChecker 206->210 channel ONLINE")
	net.channel_status_updated.disconnect(on_probe)
	if srv_peer != null:
		srv_peer.disconnect_from_host()
	probe_srv.stop()

	# 5b. Full Online TCP Auth (Static XTEA LOGIN3 -> AUTH_SUCCESS) + Game (LOGIN2 -> Myevan XTEA -> SELECT + 4B-header PointChange/GoldChange + Chat)
	var auth_srv := TCPServer.new()
	var game_srv := TCPServer.new()
	var auth_port := 39102
	var game_port := 39103
	_assert(auth_srv.listen(auth_port, "127.0.0.1") == OK and game_srv.listen(game_port, "127.0.0.1") == OK,
		"Bound loopback Auth & Game TCPServers", "%d/%d" % [auth_port, game_port])

	var wire_state := {"chars": [], "chat": ""}
	var on_chars := func(chars: Array) -> void: wire_state["chars"] = chars.duplicate(true)
	var on_chat := func(_t: int, txt: String, _s: String) -> void: wire_state["chat"] = txt
	net.character_list_updated.connect(on_chars)
	pstate.chat_received.connect(on_chat)
	net.set_prefer_modern_aead(false) # Loopback mock tests legacy XTEA wire path
	net.connect_login("127.0.0.1", auth_port, game_port, "tcpuser", "tcppass", "prodomo_bsd", "CH1")
	var auth_peer: StreamPeerTCP = null
	var auth_stage := 0
	var auth_raw := PackedByteArray()
	var client_key_from_wire := PackedInt32Array()

	var game_peer: StreamPeerTCP = null
	var game_stage := 0
	var game_raw := PackedByteArray()
	var game_enc_key := PackedInt32Array()

	var login3_verified := false
	var login2_verified := false

	for _tick in range(250):
		net._process(0.016)

		# --- Auth Server State Machine ---
		if auth_peer == null and auth_srv.is_connection_available():
			auth_peer = auth_srv.take_connection()
			auth_peer.set_no_delay(true)
			# Send GC_PHASE(HANDSHAKE=1) + GC_HANDSHAKE
			var w := PacketCodec.PacketWriter.new()
			w.write_u8(PacketCodec.HEADER_GC_PHASE)
			w.write_u8(PacketCodec.WirePhase.HANDSHAKE)
			w.write_u8(PacketCodec.HEADER_GC_HANDSHAKE)
			w.write_u32(7777)
			w.write_u32(5000)
			w.write_i32(0)
			auth_peer.put_data(w.to_bytes())
			auth_stage = 1
		if auth_peer != null:
			auth_peer.poll()
			var av := auth_peer.get_available_bytes() if auth_peer.get_status() == StreamPeerTCP.STATUS_CONNECTED else 0
			if av > 0:
				var rd: Array = auth_peer.get_partial_data(av)
				if int(rd[0]) == OK:
					auth_raw.append_array(rd[1] as PackedByteArray)
			if auth_stage == 1 and auth_raw.size() >= 13 and auth_raw[0] == PacketCodec.HEADER_CG_HANDSHAKE:
				auth_raw = auth_raw.slice(13)
				# Send GC_PHASE(AUTH=10)
				var w2 := PacketCodec.PacketWriter.new()
				w2.write_u8(PacketCodec.HEADER_GC_PHASE)
				w2.write_u8(PacketCodec.WirePhase.AUTH)
				auth_peer.put_data(w2.to_bytes())
				auth_stage = 2
			elif auth_stage == 2 and auth_raw.size() >= 64:
				# Decrypt CG_LOGIN3 using static XTEA key
				var aligned := auth_raw.size() & ~7
				var dec_l3: PackedByteArray = vfs.tea_decrypt(auth_raw.slice(0, aligned), static_key)
				if dec_l3.size() >= 64 and dec_l3[0] == PacketCodec.HEADER_CG_LOGIN3:
					var r := PacketCodec.PacketReader.new(dec_l3)
					r.read_u8()
					var uname: String = r.read_fixed_string(PacketCodec.ID_MAX_NUM + 1)
					var upass: String = r.read_fixed_string(PacketCodec.PASS_MAX_NUM + 1)
					client_key_from_wire = PackedInt32Array([r.read_i32(), r.read_i32(), r.read_i32(), r.read_i32()])
					login3_verified = (uname == "tcpuser" and upass == "tcppass")
					# Reply with encrypted GC_AUTH_SUCCESS(login_key=0x11223344, result=1)
					var wa := PacketCodec.PacketWriter.new()
					wa.write_u8(PacketCodec.HEADER_GC_AUTH_SUCCESS)
					wa.write_u32(0x11223344)
					wa.write_u8(1)
					auth_peer.put_data(vfs.tea_encrypt(wa.to_bytes(), static_key))
					auth_stage = 3

		# --- Game Server State Machine ---
		if game_peer == null and game_srv.is_connection_available():
			game_peer = game_srv.take_connection()
			game_peer.set_no_delay(true)
			var wg := PacketCodec.PacketWriter.new()
			wg.write_u8(PacketCodec.HEADER_GC_PHASE)
			wg.write_u8(PacketCodec.WirePhase.HANDSHAKE)
			wg.write_u8(PacketCodec.HEADER_GC_HANDSHAKE)
			wg.write_u32(8888)
			wg.write_u32(6000)
			wg.write_i32(0)
			game_peer.put_data(wg.to_bytes())
			game_stage = 1
		if game_peer != null:
			game_peer.poll()
			var gav := game_peer.get_available_bytes() if game_peer.get_status() == StreamPeerTCP.STATUS_CONNECTED else 0
			if gav > 0:
				var grd: Array = game_peer.get_partial_data(gav)
				if int(grd[0]) == OK:
					game_raw.append_array(grd[1] as PackedByteArray)
			if game_stage == 1 and game_raw.size() >= 13 and game_raw[0] == PacketCodec.HEADER_CG_HANDSHAKE:
				game_raw = game_raw.slice(13)
				var wg2 := PacketCodec.PacketWriter.new()
				wg2.write_u8(PacketCodec.HEADER_GC_PHASE)
				wg2.write_u8(PacketCodec.WirePhase.LOGIN)
				game_peer.put_data(wg2.to_bytes())
				game_stage = 2
			elif game_stage == 2 and game_raw.size() >= 56:
				# Decrypt CG_LOGIN2 using static XTEA key
				var aligned2 := game_raw.size() & ~7
				var dec_l2: PackedByteArray = vfs.tea_decrypt(game_raw.slice(0, aligned2), static_key)
				if dec_l2.size() >= 52 and dec_l2[0] == PacketCodec.HEADER_CG_LOGIN2:
					var r2 := PacketCodec.PacketReader.new(dec_l2)
					r2.read_u8()
					var g_user: String = r2.read_fixed_string(PacketCodec.ID_MAX_NUM + 1)
					var g_lkey: int = r2.read_u32()
					var g_ckey := PackedInt32Array([r2.read_i32(), r2.read_i32(), r2.read_i32(), r2.read_i32()])
					login2_verified = (g_user == "tcpuser" and g_lkey == 0x11223344)
					# Switch server send key to client's Myevan decrypt key!
					game_enc_key = vfs.build_myevan_decrypt_key(g_ckey)
					# Build GC_PHASE(SELECT) + GC_LOGIN_SUCCESS4 + 4B-header PointChange + 4B-header GoldChange + GC_CHAT
					var batch := PacketCodec.PacketWriter.new()
					batch.write_u8(PacketCodec.HEADER_GC_PHASE)
					batch.write_u8(PacketCodec.WirePhase.SELECT)
					# GC_LOGIN_SUCCESS4
					batch.write_u8(PacketCodec.HEADER_GC_LOGIN_SUCCESS4)
					# Slot 0: SimplePlayer (70B)
					batch.write_u32(9001) # id
					batch.write_fixed_string("WireHero", PacketCodec.CHARACTER_NAME_MAX_LEN + 1)
					batch.write_u8(0) # job
					batch.write_u8(99) # level
					batch.write_u32(120) # playtime
					batch.write_u8(90); batch.write_u8(90); batch.write_u8(90); batch.write_u8(90) # st, ht, dx, iq
					batch.write_u16(11299) # main_part
					batch.write_u8(0) # change_name
					batch.write_u16(0) # hair_part
					batch.write_u16(0) # sash_part
					batch.write_bytes(PackedByteArray([0, 0, 0, 0])) # bDummy[4]
					batch.write_i32(960000); batch.write_i32(256000) # x, y
					batch.write_i32(0); batch.write_u16(30003) # addr, port
					batch.write_u8(1) # skill_group
					batch.write_u8(0) # conqueror_level
					batch.write_u8(0); batch.write_u8(0); batch.write_u8(0); batch.write_u8(0) # sungma
					var z_slots := PackedByteArray()
					z_slots.resize(3 * PacketCodec.SIZE_SIMPLE_PLAYER + 16 + 4 * (PacketCodec.GUILD_NAME_MAX_LEN + 1))
					batch.write_bytes(z_slots)
					batch.write_u32(0); batch.write_u32(0) # handle, random_key
					# GC_PLAYER_POINT_CHANGE (4-byte int header=17 + vid + u8 type + i64 amount + i64 value = 25B)
					batch.write_i32(PacketCodec.HEADER_GC_PLAYER_POINT_CHANGE)
					batch.write_u32(0)
					batch.write_u8(pstate.Point.LEVEL)
					batch.write_i64(1)
					batch.write_i64(105)
					# GC_CHARACTER_GOLD_CHANGE (4-byte int header=225 + vid + i64 amount + i64 value = 24B)
					batch.write_i32(PacketCodec.HEADER_GC_CHARACTER_GOLD_CHANGE)
					batch.write_u32(0)
					batch.write_i64(777)
					batch.write_i64(888999)
					# GC_CHAT (dynamic: header=4, u16 size, u8 type, u32 vid, u8 empire, bool can_format [LOCALE_STRING_RENEWAL], msg\0)
					var msg_bytes := "Myevan TCP OK!".to_utf8_buffer()
					batch.write_u8(PacketCodec.HEADER_GC_CHAT)
					batch.write_u16(10 + msg_bytes.size() + 1)
					batch.write_u8(1)
					batch.write_u32(0)
					batch.write_u8(3)
					batch.write_bool(false)
					batch.write_bytes(msg_bytes)
					batch.write_u8(0)

					game_peer.put_data(vfs.tea_encrypt(batch.to_bytes(), game_enc_key))
					game_stage = 3

		if game_stage == 3 and not (wire_state["chars"] as Array).is_empty() and str(wire_state["chat"]) == "Myevan TCP OK!":
			break
		OS.delay_msec(5)

	var tcp_chars: Array = wire_state["chars"]
	var tcp_chat_seen: String = str(wire_state["chat"])
	_assert(login3_verified, "Live TCP Auth Handshake + Static XTEA CG_LOGIN3 decrypted & verified")
	_assert(login2_verified, "Live TCP Auth->Game redirect + Static XTEA CG_LOGIN2 decrypted & verified")
	_assert(not tcp_chars.is_empty() and str(tcp_chars[0].get("name", "")) == "WireHero" and int(tcp_chars[0].get("level", 0)) == 99,
		"Live TCP Asymmetric Myevan XTEA GC_LOGIN_SUCCESS4 decoded",
		"hero=%s lv=%d" % [str(tcp_chars[0].get("name", "")) if not tcp_chars.is_empty() else "none", int(tcp_chars[0].get("level", 0)) if not tcp_chars.is_empty() else 0])
	_assert(pstate.get_point(pstate.Point.LEVEL, 0) == 105 and pstate.gold == 888999,
		"Live TCP 4-byte int header PointChange(17) & GoldChange(225) decoded",
		"lv=%d gold=%d" % [pstate.get_point(pstate.Point.LEVEL, 0), pstate.gold])
	_assert(tcp_chat_seen == "Myevan TCP OK!", "Live TCP dynamic-size GC_CHAT decoded over Myevan XTEA", tcp_chat_seen)
	net.character_list_updated.disconnect(on_chars)
	pstate.chat_received.disconnect(on_chat)
	net.disconnect_to_login()
	if auth_peer != null:
		auth_peer.disconnect_from_host()
	if game_peer != null:
		game_peer.disconnect_from_host()
	auth_srv.stop()
	game_srv.stop()


func _test_combat_hair_and_vfx_regressions() -> void:
	print("\n[6] Combat Skill Chase, TargetBoardUI HP Drain, Rigid Hair Skinning, & .msa/.mse VFX")
	var sdb: Node = root.get_node_or_null("SkillDB")
	var pstate: Node = root.get_node_or_null("PlayerState")
	var net: Node = root.get_node_or_null("NetClient")

	# 6a. SkillDB skilldesc attributes & range parsing (Izbitura = vnum 5)
	_assert(sdb.call("is_charge_skill", 5) and sdb.call("needs_target", 5) and absf(float(sdb.call("get_target_range_m", 5)) - 1.70) < 0.05,
		"SkillDB Izbitura (5) parsed CHARGE_ATTACK + NEED_TARGET + 1.70m melee range",
		"range=%.2f" % float(sdb.call("get_target_range_m", 5)))
	_assert(sdb.call("is_standing_skill", 4) and not sdb.call("needs_target", 4),
		"SkillDB Aura of Sword (4) parsed STANDING_SKILL without target requirement")

	# 6b. RaceManager .msa -> MotionFileName & .mse MotionEventData parsing
	var rm = load("res://scripts/actors/race_manager.gd").new()
	var msa5: Dictionary = rm.resolve_pc_skill_motion_data(0, 5, 1)
	_assert(str(msa5.get("motion_file", "")).to_lower().ends_with("gitu.gr2") and not (msa5.get("effects", []) as Array).is_empty(),
		"RaceManager resolves tanhwan.msa -> gitu.gr2 + tanhwan.mse effect event",
		"motion=%s fx=%d" % [str(msa5.get("motion_file", "")), (msa5.get("effects", []) as Array).size()])

	# 6c. Rigid single-bone hair (hair_15_1.gr2) binds directly to Skeleton3D with Skin
	var msm0: Dictionary = rm.get_pc_msm_data(0)
	var hairs0: Dictionary = msm0.get("hairs", {})
	var rigid_idx := 0
	for k in hairs0.keys():
		if str(hairs0[k].get("model", "")).to_lower().ends_with("hair_15_1.gr2"):
			rigid_idx = int(k)
			break
	var actor_cls = load("res://scripts/actors/actor_instance.gd")
	var test_actor = actor_cls.new()
	root.add_child(test_actor)
	test_actor.init_from_info({"vid": 9901, "name": "HairTest", "race": 0, "actor_type": 6, "is_pc": true, "armor_vnum": 11299, "hair_idx": rigid_idx})
	test_actor.setup_visuals(rm)
	var hair_skinned := false
	for hn in test_actor._hair_nodes:
		if hn is MeshInstance3D and (hn as MeshInstance3D).skin != null:
			hair_skinned = true
	_assert(rigid_idx > 0 and hair_skinned, "Rigid single-bone hair (hair_15_1.gr2) skinned onto Skeleton3D", "hair_idx=%d" % rigid_idx)
	test_actor.queue_free()
	await process_frame

	# 6d. Out-of-range Izbitura auto-chase + TargetBoardUI HP drain persistence across _process/GC_CHARACTER_UPDATE
	var am = load("res://scripts/actors/actor_manager.gd").new()
	root.add_child(am)
	var tb_layer := CanvasLayer.new()
	root.add_child(tb_layer)
	var tb = load("res://scripts/ui/target_board_ui.gd").new()
	tb_layer.add_child(tb)
	tb.bind_actor_manager(am)

	# Simulate online GAME phase with main actor & a mob 8.5m away
	net.phase = net.Phase.GAME
	pstate.main_vid = 1001
	pstate.set_skill_level(5, 20)
	am.call("_on_actor_added", {"vid": 1001, "name": "ChaseHero", "race": 0, "type": 6, "is_pc": true, "is_main": true, "pos": Vector3(100.0, 0.0, 100.0)})
	am.call("_on_actor_added", {"vid": 2002, "name": "TargetOrc", "race": 691, "type": 0, "is_pc": false, "is_main": false, "pos": Vector3(108.5, 0.0, 100.0), "hp": 5000, "max_hp": 5000})
	for _i in range(4): await process_frame

	var main_a = am.call("get_main_actor")
	var mob = am.call("get_actor", 2002)
	var chase_ok := false
	var hp_persisted := false
	if main_a != null and mob != null:
		am.call("_select_target", mob)
		pstate.set_target(mob.vid, mob.actor_name, mob.level, 5000, 5000, false, 0)
		for _i in range(3): await process_frame
		am.call("cast_skill", 5)
		var started_dash: bool = (am._pending_skill_vnum == 5 and am._pending_skill_dashed and main_a.dash_speed_mult > 1.2)
		var arrived := false
		for _s in range(180):
			await physics_frame
			if am._pending_skill_vnum == 0:
				arrived = true
				break
		for _i in range(4): await process_frame
		var end_d: float = Vector2(mob.global_position.x - main_a.global_position.x, mob.global_position.z - main_a.global_position.z).length()
		chase_ok = started_dash and arrived and end_d < 2.2
		# Simulate authoritative GC_TARGET HP drain (5000 -> 3750) while ActorInstance.hp stays stale at 5000
		pstate.set_target(mob.vid, mob.actor_name, mob.level, 3750, 5000, false, 0)
		mob.hp = 5000
		am.call("_on_actor_updated", mob.vid, {"move_speed": 100})
		for _f in range(8): await process_frame
		hp_persisted = pstate.target_hp == 3750 and tb._hp_bar.value == 3750.0
	_assert(chase_ok, "Out-of-range Izbitura (5) dashes toward targeted mob and auto-executes on arrival")
	_assert(hp_persisted, "TargetBoardUI._hp_bar drains on hit and never resets to 100% on _process or GC_CHARACTER_UPDATE")

	net.call("disconnect_to_login")
	tb_layer.queue_free()
	am.queue_free()
	await process_frame
