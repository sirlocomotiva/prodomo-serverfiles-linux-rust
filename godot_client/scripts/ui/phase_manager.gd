class_name PhaseManager
extends Node
## Root Controller for scenes/main.tscn (Metin2 Prodomo 5.3 — 5-Layer Phase Manager).
## Manages the 5 z-ordered Metin2 CanvasLayers (GAME=1, UI_BOTTOM=10, UI=20, TOP_MOST=30, CURTAIN=40),
## 3D WorldRoot lifecycle (SkyboxEnvironment, MapOutdoor, CollisionWorld, EffectManager, ActorManager, Metin2Camera),
## phase screens (LoginScreen, SelectScreen, CreateScreen, LoadingScreen, GameHUD), fade curtain,
## and CLI quick-boot flags (--auto-enter, --map=<name>, --screenshot=<path>).

const LAYER_GAME: int = 1
const LAYER_UI_BOTTOM: int = 10
const LAYER_UI: int = 20
const LAYER_TOP_MOST: int = 30
const LAYER_CURTAIN: int = 40

const MAP_BGM_TABLE: Dictionary = {
	"metin2_map_a1": "bgm/m2bg.mp3",
	"metin2_map_b1": "bgm/m2bg.mp3",
	"metin2_map_c1": "bgm/m2bg.mp3",
	"metin2_map_a3": "bgm/m2bg.mp3",
	"metin2_map_b3": "bgm/m2bg.mp3",
	"metin2_map_c3": "bgm/m2bg.mp3",
	"map_a2": "bgm/m2bg.mp3",
	"map_n_snowm_01": "bgm/moon_cave.mp3",
	"metin2_map_n_desert_01": "bgm/desert.mp3",
	"metin2_map_n_flame_01": "bgm/dungeon_fire.mp3",
	"metin2_map_deviltower1": "bgm/demon_dungeon.mp3",
	"metin2_map_devilcatacomb": "bgm/demon_dungeon.mp3",
	"metin2_map_spiderdungeon": "bgm/moon_cave.mp3",
	"metin2_map_spiderdungeon_02": "bgm/moon_cave.mp3",
	"metin2_map_wedding_01": "bgm/wedding.mp3",
}

# 5 Z-ordered CanvasLayers matching Metin2 EterPythonLib WindowManager layers
var game_layer: CanvasLayer = null
var ui_bottom_layer: CanvasLayer = null
var ui_layer: CanvasLayer = null
var top_most_layer: CanvasLayer = null
var curtain_layer: CanvasLayer = null
var curtain_rect: ColorRect = null
var _curtain_tween: Tween = null

# Phase UI Screens
var login_screen: LoginScreen = null
var select_screen: SelectScreen = null
var create_screen: CreateScreen = null
var loading_screen: LoadingScreen = null
var game_hud: Control = null

# 3D World Hierarchy (instantiated on entering LOADING / GAME)
var world_root: Node3D = null
var skybox_env: SkyboxEnvironment = null
var map_outdoor: MapOutdoor = null
var collision_world: CollisionWorld = null
var effect_manager: EffectManager = null
var actor_manager: Node3D = null
var metin2_camera: Metin2Camera = null

var _active_phase: int = -1
var _world_loaded_map: String = ""
var _in_create_overlay: bool = false

# CLI quick-boot flags
var _cli_auto_enter: bool = false
var _cli_map_override: String = ""
var _cli_screenshot_path: String = ""
var _cli_quit_after_shot: bool = false
var _cli_screen_target: String = ""
var _cli_open_hud_panels: bool = false
var _cli_open_prodomo: bool = false
var _cli_connect_live: String = ""
var _auto_enter_step: int = 0
var _auto_warp_sent: bool = false
var _screenshot_countdown: int = -1
var _screenshot_done: bool = false

func _ready() -> void:
	_parse_cli_args()
	_setup_canvas_layers()
	_setup_phase_screens()
	_connect_net_signals()

	# Start in LOGIN phase cleanly
	_enter_phase(NetClient.Phase.LOGIN if NetClient != null else 2)

	if _cli_screen_target == "login" and not _cli_screenshot_path.is_empty():
		_screenshot_countdown = 12
	elif _cli_screen_target == "select" or _cli_screen_target == "create":
		call_deferred("_run_cli_auto_enter")
	elif _cli_auto_enter or not _cli_map_override.is_empty():
		call_deferred("_run_cli_auto_enter")

func _process(_delta: float) -> void:
	if _active_phase == (NetClient.Phase.GAME if NetClient != null else 6) and world_root != null:
		_tick_world_bindings()

	if _screenshot_countdown > 0:
		_screenshot_countdown -= 1
		if _screenshot_countdown == 0:
			_capture_cli_screenshot()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var kev := event as InputEventKey
		var is_alt_enter := (kev.keycode == KEY_ENTER or kev.keycode == KEY_KP_ENTER) and kev.alt_pressed
		var is_mac_fs := kev.keycode == KEY_F and kev.ctrl_pressed and kev.meta_pressed
		if is_alt_enter or is_mac_fs:
			if GameSettings != null:
				GameSettings.toggle_fullscreen()
			get_viewport().set_input_as_handled()

func _parse_cli_args() -> void:
	var all_args: Array[String] = []
	for a in OS.get_cmdline_args():
		all_args.append(a)
	for a in OS.get_cmdline_user_args():
		all_args.append(a)

	var i := 0
	while i < all_args.size():
		var arg := all_args[i]
		if arg == "--auto-enter":
			_cli_auto_enter = true
		elif arg.begins_with("--map="):
			_cli_map_override = arg.substr(6).strip_edges()
			_cli_auto_enter = true
		elif arg == "--map" and i + 1 < all_args.size():
			_cli_map_override = all_args[i + 1].strip_edges()
			_cli_auto_enter = true
			i += 1
		elif arg.begins_with("--screenshot="):
			_cli_screenshot_path = arg.substr(13).strip_edges()
		elif arg == "--screenshot" and i + 1 < all_args.size():
			_cli_screenshot_path = all_args[i + 1].strip_edges()
			i += 1
		elif arg == "--quit-after-screenshot":
			_cli_quit_after_shot = true
		elif arg.begins_with("--screen="):
			_cli_screen_target = arg.substr(9).strip_edges().to_lower()
		elif arg == "--open-hud":
			_cli_open_hud_panels = true
		elif arg == "--open-prodomo":
			_cli_open_prodomo = true
		elif arg.begins_with("--connect-live="):
			_cli_connect_live = arg.substr(15).strip_edges()
			_cli_auto_enter = true
		i += 1

func _setup_canvas_layers() -> void:
	game_layer = CanvasLayer.new()
	game_layer.name = "GameLayer"
	game_layer.layer = LAYER_GAME
	add_child(game_layer)

	ui_bottom_layer = CanvasLayer.new()
	ui_bottom_layer.name = "UIBottomLayer"
	ui_bottom_layer.layer = LAYER_UI_BOTTOM
	add_child(ui_bottom_layer)

	ui_layer = CanvasLayer.new()
	ui_layer.name = "UILayer"
	ui_layer.layer = LAYER_UI
	add_child(ui_layer)

	top_most_layer = CanvasLayer.new()
	top_most_layer.name = "TopMostLayer"
	top_most_layer.layer = LAYER_TOP_MOST
	add_child(top_most_layer)

	curtain_layer = CanvasLayer.new()
	curtain_layer.name = "CurtainLayer"
	curtain_layer.layer = LAYER_CURTAIN
	add_child(curtain_layer)

	curtain_rect = ColorRect.new()
	curtain_rect.name = "FadeCurtain"
	curtain_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	curtain_rect.color = Color(0.0, 0.0, 0.0, 0.0)
	curtain_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	curtain_rect.visible = false
	curtain_layer.add_child(curtain_rect)


func _setup_phase_screens() -> void:
	login_screen = LoginScreen.new()
	login_screen.name = "LoginScreen"
	login_screen.visible = false
	ui_layer.add_child(login_screen)

	select_screen = SelectScreen.new()
	select_screen.name = "SelectScreen"
	select_screen.visible = false
	select_screen.create_requested.connect(_on_create_requested)
	select_screen.back_to_login_requested.connect(_on_back_to_login_requested)
	ui_layer.add_child(select_screen)

	create_screen = CreateScreen.new()
	create_screen.name = "CreateScreen"
	create_screen.visible = false
	create_screen.cancelled.connect(_on_create_cancelled)
	ui_layer.add_child(create_screen)

	loading_screen = LoadingScreen.new()
	loading_screen.name = "LoadingScreen"
	loading_screen.visible = false
	top_most_layer.add_child(loading_screen)


func _connect_net_signals() -> void:
	if NetClient == null:
		push_warning("[PhaseManager] NetClient autoload not present.")
		return
	if not NetClient.phase_changed.is_connected(_on_net_phase_changed):
		NetClient.phase_changed.connect(_on_net_phase_changed)
	if not NetClient.warp_started.is_connected(_on_net_warp_started):
		NetClient.warp_started.connect(_on_net_warp_started)
	if not NetClient.loading_started.is_connected(_on_net_loading_started):
		NetClient.loading_started.connect(_on_net_loading_started)
	if not NetClient.character_created.is_connected(_on_net_character_created):
		NetClient.character_created.connect(_on_net_character_created)

func _ensure_world_created() -> void:
	if world_root != null and is_instance_valid(world_root):
		return

	world_root = Node3D.new()
	world_root.name = "WorldRoot"
	add_child(world_root)

	skybox_env = SkyboxEnvironment.new()
	skybox_env.name = "SkyboxEnvironment"
	world_root.add_child(skybox_env)

	map_outdoor = MapOutdoor.new()
	map_outdoor.name = "MapOutdoor"
	map_outdoor.skybox_env = skybox_env
	world_root.add_child(map_outdoor)

	collision_world = CollisionWorld.new()
	collision_world.name = "CollisionWorld"
	world_root.add_child(collision_world)
	collision_world.set_map_outdoor(map_outdoor)

	if not map_outdoor.chunk_loaded.is_connected(_on_chunk_changed):
		map_outdoor.chunk_loaded.connect(_on_chunk_changed)
	if not map_outdoor.chunk_unloaded.is_connected(_on_chunk_unloaded):
		map_outdoor.chunk_unloaded.connect(_on_chunk_unloaded)

	effect_manager = EffectManager.new()
	effect_manager.name = "EffectManager"
	world_root.add_child(effect_manager)

	metin2_camera = Metin2Camera.new()
	metin2_camera.name = "Metin2Camera"
	world_root.add_child(metin2_camera)
	metin2_camera.set_map_outdoor(map_outdoor)

	# Instantiate ActorManager dynamically/safely
	var actor_mgr_script: GDScript = load("res://scripts/actors/actor_manager.gd") as GDScript
	if actor_mgr_script != null:
		actor_manager = actor_mgr_script.new() as Node3D
		actor_manager.name = "ActorManager"
		world_root.add_child(actor_manager)
		_wire_actor_manager()

	# Wire NetClient terrain height provider so server spawns always sit on real terrain
	if NetClient != null:
		NetClient.set_world_height_provider(Callable(map_outdoor, &"get_height"))

	# Instantiate GameHUD into UI layers
	if game_hud == null or not is_instance_valid(game_hud):
		var hud_script: GDScript = load("res://scripts/ui/game_hud.gd") as GDScript
		if hud_script != null:
			game_hud = hud_script.new() as Control
			game_hud.name = "GameHUD"
			game_hud.visible = false
			ui_layer.add_child(game_hud)
			if game_hud.has_method(&"bind_world"):
				game_hud.call(&"bind_world", map_outdoor, actor_manager, metin2_camera, skybox_env)
			_wire_actor_manager()


func _wire_actor_manager() -> void:
	if actor_manager == null:
		return
	var wired := false
	for method_name in [&"bind_world", &"setup", &"configure"]:
		if actor_manager.has_method(method_name):
			var arg_count := _get_method_arg_count(actor_manager, String(method_name))
			var full_args: Array = [map_outdoor, collision_world, effect_manager, metin2_camera, game_hud]
			if arg_count >= 0 and arg_count <= full_args.size():
				actor_manager.callv(method_name, full_args.slice(0, arg_count))
				wired = true
				break
	if not wired:
		if "map_outdoor" in actor_manager:
			actor_manager.set(&"map_outdoor", map_outdoor)
		if "collision_world" in actor_manager:
			actor_manager.set(&"collision_world", collision_world)
		if "effect_manager" in actor_manager:
			actor_manager.set(&"effect_manager", effect_manager)
		if "camera" in actor_manager:
			actor_manager.set(&"camera", metin2_camera)
		if "metin2_camera" in actor_manager:
			actor_manager.set(&"metin2_camera", metin2_camera)
		if game_hud != null and "game_hud" in actor_manager:
			actor_manager.set(&"game_hud", game_hud)


static func _get_method_arg_count(obj: Object, method_name: String) -> int:
	for m in obj.get_method_list():
		if str(m.get("name", "")) == method_name:
			var args: Array = m.get("args", [])
			return args.size()
	return -1


func _teardown_world() -> void:
	if actor_manager != null and actor_manager.has_method(&"clear_all"):
		actor_manager.call(&"clear_all")
	if effect_manager != null:
		effect_manager.clear_all()
	if map_outdoor != null:
		map_outdoor.clear_chunks()
	if collision_world != null:
		collision_world.clear_static_colliders()
	if game_hud != null and is_instance_valid(game_hud):
		game_hud.visible = false
	if world_root != null and is_instance_valid(world_root):
		world_root.visible = false
	_world_loaded_map = ""


func _on_chunk_changed(_cx: int, _cy: int, _chunk: TerrainChunk) -> void:
	if collision_world != null:
		collision_world.sync_from_map_outdoor()


func _on_chunk_unloaded(_cx: int, _cy: int) -> void:
	if collision_world != null:
		collision_world.sync_from_map_outdoor()


func _on_net_phase_changed(new_phase: int) -> void:
	_enter_phase(new_phase)


func _on_net_warp_started() -> void:
	_teardown_world()
	_in_create_overlay = false
	login_screen.visible = false
	select_screen.visible = false
	create_screen.visible = false
	if game_hud != null:
		game_hud.visible = false
	loading_screen.open_for_map("Warping...", Vector3.ZERO)
	loading_screen.set_progress(0.15, "Teleporting to new map...")


func _on_net_loading_started(map_name: String, spawn_pos: Vector3) -> void:
	_ensure_world_created()
	_in_create_overlay = false
	login_screen.visible = false
	select_screen.visible = false
	create_screen.visible = false
	if game_hud != null:
		game_hud.visible = false

	loading_screen.open_for_map(map_name, spawn_pos)
	loading_screen.set_progress(0.25, "Loading map data for %s..." % map_name)

	var target_map := map_name if not map_name.is_empty() else "metin2_map_c1"
	var switching_maps := (_world_loaded_map != target_map)
	if actor_manager != null and actor_manager.has_method(&"clear_all"):
		actor_manager.call(&"clear_all")
	if effect_manager != null:
		effect_manager.clear_all()
	if switching_maps and collision_world != null:
		collision_world.clear_static_colliders()

	var meta: Dictionary = {}
	if map_outdoor != null:
		if switching_maps:
			meta = map_outdoor.load_map(target_map)
			_world_loaded_map = target_map
		var width_m: float = float(meta.get("width_m", float(map_outdoor.map_size_x) * 256.0))
		var depth_m: float = float(meta.get("depth_m", float(map_outdoor.map_size_y) * 256.0))
		if collision_world != null:
			collision_world.set_map_outdoor(map_outdoor, width_m, depth_m)

	loading_screen.set_progress(0.55, "Streaming terrain chunks & buildings...")

	var focus := spawn_pos
	if focus.x == 0.0 and focus.z == 0.0 and meta.has("default_spawn"):
		focus = meta["default_spawn"]
	if map_outdoor != null:
		map_outdoor.preload_around(focus)
		focus.y = map_outdoor.get_height(focus.x, focus.z)
	if collision_world != null:
		collision_world.sync_from_map_outdoor()

	if metin2_camera != null:
		metin2_camera.set_target_position(focus)
		metin2_camera.snap_to_target()
		var cam3d := metin2_camera.get_camera()
		if cam3d != null:
			cam3d.current = true

	loading_screen.set_progress(0.95, "Finalizing world & actors...")

func _on_net_character_created(_slot: int, _info: Dictionary) -> void:
	if _in_create_overlay:
		_in_create_overlay = false
		_enter_phase(NetClient.Phase.SELECT if NetClient != null else 3)


func _on_create_requested(slot_idx: int) -> void:
	_in_create_overlay = true
	select_screen.visible = false
	create_screen.open_for_slot(slot_idx)
	_fade_from_black(0.25)


func _on_create_cancelled() -> void:
	_in_create_overlay = false
	create_screen.visible = false
	select_screen.on_screen_entered()
	_fade_from_black(0.25)


func _on_back_to_login_requested() -> void:
	_in_create_overlay = false
	_enter_phase(NetClient.Phase.LOGIN if NetClient != null else 2)


func _enter_phase(new_phase: int) -> void:
	var prev_phase := _active_phase
	_active_phase = new_phase
	_in_create_overlay = false

	var p_login: int = NetClient.Phase.LOGIN if NetClient != null else 2
	var p_offline: int = NetClient.Phase.OFFLINE if NetClient != null else 0
	var p_handshake: int = NetClient.Phase.HANDSHAKE if NetClient != null else 1
	var p_select: int = NetClient.Phase.SELECT if NetClient != null else 3
	var p_create: int = NetClient.Phase.CREATE if NetClient != null else 4
	var p_loading: int = NetClient.Phase.LOADING if NetClient != null else 5
	var p_game: int = NetClient.Phase.GAME if NetClient != null else 6

	if NetClient != null and NetClient.is_warping() and (new_phase == p_handshake or new_phase == p_login or new_phase == p_select):
		login_screen.visible = false
		select_screen.visible = false
		create_screen.visible = false
		if game_hud != null:
			game_hud.visible = false
		if not loading_screen.visible:
			loading_screen.open_for_map("Warping...", Vector3.ZERO)
		loading_screen.set_progress(0.35 if new_phase == p_select else 0.22, "Teleporting to new map...")
		return

	if new_phase == p_offline or new_phase == p_handshake or new_phase == p_login:
		var was_login_visible := login_screen != null and login_screen.visible
		if _world_loaded_map != "" or (world_root != null and world_root.visible):
			_teardown_world()
		select_screen.visible = false
		create_screen.visible = false
		loading_screen.visible = false
		if not was_login_visible:
			login_screen.on_screen_entered()
			if prev_phase >= 0:
				_fade_from_black(0.35)
		else:
			login_screen.visible = true

	elif new_phase == p_select:
		_teardown_world()
		login_screen.visible = false
		create_screen.visible = false
		loading_screen.visible = false
		select_screen.on_screen_entered()
		_fade_from_black(0.35)
		if (_cli_auto_enter or _cli_screen_target == "select" or _cli_screen_target == "create") and _auto_enter_step == 1:
			_auto_enter_step = 2
			call_deferred("_cli_auto_select_and_enter")

	elif new_phase == p_create:
		login_screen.visible = false
		select_screen.visible = false
		loading_screen.visible = false
		create_screen.open_for_slot(1)
		_fade_from_black(0.28)

	elif new_phase == p_loading:
		_ensure_world_created()
		login_screen.visible = false
		select_screen.visible = false
		create_screen.visible = false
		if game_hud != null:
			game_hud.visible = false
		if not loading_screen.visible:
			var mname := PlayerState.map_name if PlayerState != null else "metin2_map_c1"
			var spos := PlayerState.world_pos if PlayerState != null else Vector3.ZERO
			loading_screen.open_for_map(mname, spos)

	elif new_phase == p_game:
		_ensure_world_created()
		login_screen.visible = false
		select_screen.visible = false
		create_screen.visible = false
		loading_screen.visible = false
		if world_root != null:
			world_root.visible = true
		if metin2_camera != null:
			var cam3d := metin2_camera.get_camera()
			if cam3d != null:
				cam3d.current = true
		if game_hud != null:
			game_hud.visible = true
		_play_map_bgm(_world_loaded_map)
		_fade_from_black(0.45)

		# Optional CLI map warp override once initial enter finishes
		if not _cli_map_override.is_empty() and not _auto_warp_sent and _world_loaded_map != _cli_map_override:
			_auto_warp_sent = true
			if NetClient != null:
				NetClient.warp_to_map(_cli_map_override)
				return

		# Optional CLI screenshot capture after world renders cleanly
		if not _cli_screenshot_path.is_empty() and not _screenshot_done:
			_screenshot_countdown = 18


func _tick_world_bindings() -> void:
	var main_actor: Node3D = null
	if actor_manager != null and actor_manager.has_method(&"get_main_actor"):
		var a: Variant = actor_manager.call(&"get_main_actor")
		if a is Node3D and is_instance_valid(a):
			main_actor = a as Node3D

	var focus_pos: Vector3 = PlayerState.world_pos if PlayerState != null else Vector3.ZERO
	if main_actor != null:
		focus_pos = main_actor.global_position
		if metin2_camera != null and metin2_camera.follow_target != main_actor:
			metin2_camera.set_follow_target(main_actor)
	elif metin2_camera != null:
		metin2_camera.set_target_position(focus_pos)

	if map_outdoor != null:
		map_outdoor.update_streaming(focus_pos)

	if SoundMgr != null:
		SoundMgr.set_listener_position(focus_pos)

	# Pause orbit camera hotkeys while user types in Chat / LineEdit
	if metin2_camera != null and game_hud != null and game_hud.has_method(&"is_text_input_focused"):
		metin2_camera.input_enabled = not bool(game_hud.call(&"is_text_input_focused"))


func _play_map_bgm(map_name: String) -> void:
	if SoundMgr == null:
		return
	var track: String = str(MAP_BGM_TABLE.get(map_name, "bgm/m2bg.mp3"))
	SoundMgr.fade_in_music(track, 0.72, 0.5)


func _fade_from_black(duration: float = 0.35) -> void:
	if curtain_rect == null:
		return
	if _curtain_tween != null and _curtain_tween.is_valid():
		_curtain_tween.kill()
	curtain_rect.visible = true
	curtain_rect.color = Color(0.0, 0.0, 0.0, 0.85)
	_curtain_tween = create_tween()
	_curtain_tween.tween_property(curtain_rect, "color:a", 0.0, maxf(0.08, duration))
	_curtain_tween.tween_callback(func() -> void: curtain_rect.visible = false)


# --- CLI Quick-Boot & Screenshot Automation ---

func _run_cli_auto_enter() -> void:
	if NetClient == null:
		return
	if _cli_connect_live.is_empty():
		push_warning("[PhaseManager] Offline mode removed; pass --connect-live=ip:auth:game:user:pass to auto-enter.")
		return
	_auto_enter_step = 1
	var parts := _cli_connect_live.split(":")
	var ip := parts[0] if parts.size() > 0 else "127.0.0.1"
	var auth_p := int(parts[1]) if parts.size() > 1 else 30001
	var game_p := int(parts[2]) if parts.size() > 2 else 30003
	var user := parts[3] if parts.size() > 3 else "alice"
	var passw := parts[4] if parts.size() > 4 else "pass1234"
	print("[PhaseManager] CLI --connect-live: connecting ONLINE TCP to %s:%d/%d as '%s'..." % [ip, auth_p, game_p, user])
	NetClient.connect_login(ip, auth_p, game_p, user, passw, "prodomo_rust", "CH1")
func _cli_auto_select_and_enter() -> void:
	if NetClient == null:
		return
	if _cli_screen_target == "select":
		if not _cli_screenshot_path.is_empty():
			_screenshot_countdown = 24
		return
	if _cli_screen_target == "create":
		_on_create_requested(1)
		if not _cli_screenshot_path.is_empty():
			_screenshot_countdown = 24
		return
	NetClient.select_character(0)
	NetClient.enter_game()


func _exit_tree() -> void:
	if world_root != null and is_instance_valid(world_root):
		world_root.free()
		world_root = null
	Gr2ModelLoader.clear_caches()
	SpeedTreeBuilder.clear_caches()

func _capture_cli_screenshot() -> void:
	if _screenshot_done or _cli_screenshot_path.is_empty():
		return
	_screenshot_done = true
	if actor_manager != null and actor_manager.has_method(&"flush_pending_visuals"):
		actor_manager.call(&"flush_pending_visuals")
		await get_tree().process_frame
	if _cli_open_hud_panels and game_hud != null:
		var inv := game_hud.get("inventory_ui") as Control
		var ch := game_hud.get("character_ui") as Control
		if inv != null:
			inv.visible = true
		if ch != null:
			ch.visible = true
		await get_tree().process_frame
		await get_tree().process_frame
	if _cli_open_prodomo and game_hud != null:
		var prod := game_hud.get("prodomo_panels_ui") as Control
		if prod != null:
			prod.visible = true
		await get_tree().process_frame
		await get_tree().process_frame
	var vp := get_viewport()
	if vp == null:
		return
	var tex := vp.get_texture()
	if tex == null:
		return
	var img := tex.get_image()
	if img == null:
		return
	var err := img.save_png(_cli_screenshot_path)
	if err == OK:
		print("[PhaseManager] Saved screenshot: %s (%dx%d)" % [_cli_screenshot_path, img.get_width(), img.get_height()])
	else:
		push_error("[PhaseManager] Failed to save screenshot to %s (err=%d)" % [_cli_screenshot_path, err])
	if _cli_quit_after_shot:
		get_tree().quit()
