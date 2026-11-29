extends Node
## Main application entry point for the ported Metin2 Prodomo 5.3 Godot client (ADR-0009, ADR-0011).
## Mounts the 3D world scene nodes (SkyboxEnvironment, MapOutdoor, CollisionWorld, EffectManager,
## ActorManager, Metin2Camera), binds them to the ported Reference engine singletons
## (CPythonBackground, CEffectManager, CPythonCharacterManager, CPythonApplication), and boots
## the Reference UI flow through system.Boot() -> prototype.StartApp().

var app_instance: CPythonApplication = null
var main_stream: Object = null
var world_root: Node3D = null
var skybox: Node3D = null
var map_outdoor: Node3D = null
var collision_world: Node = null
var effect_manager: Node3D = null
var actor_manager: Node3D = null
var camera: Node3D = null


func _ready() -> void:
	_mount_world_3d()
	app_instance = CPythonApplication.new()
	app_instance.Initialize(self)
	if camera != null:
		app_instance.RegisterCamera(camera)
	var cmdline := " ".join(OS.get_cmdline_args())
	main_stream = system.Boot(cmdline, false)


func _mount_world_3d() -> void:
	world_root = Node3D.new()
	world_root.name = "World3D"
	add_child(world_root)

	var sky_scr := load("res://scripts/world/skybox_environment.gd") as GDScript
	if sky_scr != null:
		skybox = sky_scr.new() as Node3D
		skybox.name = "SkyboxEnvironment"
		world_root.add_child(skybox)

	var map_scr := load("res://scripts/world/map_outdoor.gd") as GDScript
	if map_scr != null:
		map_outdoor = map_scr.new() as Node3D
		map_outdoor.name = "MapOutdoor"
		world_root.add_child(map_outdoor)

	var col_scr := load("res://scripts/physics/collision_world.gd") as GDScript
	if col_scr != null:
		collision_world = col_scr.new() as Node
		collision_world.name = "CollisionWorld"
		world_root.add_child(collision_world)
		if map_outdoor != null:
			collision_world.set(&"map_outdoor", map_outdoor)

	var fx_scr := load("res://scripts/effects/effect_manager.gd") as GDScript
	if fx_scr != null:
		effect_manager = fx_scr.new() as Node3D
		effect_manager.name = "EffectManager"
		world_root.add_child(effect_manager)

	var am_scr := load("res://scripts/actors/actor_manager.gd") as GDScript
	if am_scr != null:
		actor_manager = am_scr.new() as Node3D
		actor_manager.name = "ActorManager"
		world_root.add_child(actor_manager)
		if map_outdoor != null:
			actor_manager.set(&"map_outdoor", map_outdoor)
		if collision_world != null:
			actor_manager.set(&"collision_world", collision_world)
		if effect_manager != null:
			actor_manager.set(&"effect_manager", effect_manager)

	var cam_scr := load("res://scripts/world/metin2_camera.gd") as GDScript
	if cam_scr != null:
		camera = cam_scr.new() as Node3D
		camera.name = "Metin2Camera"
		world_root.add_child(camera)
		if collision_world != null and camera.has_method(&"set_collision_world"):
			camera.call(&"set_collision_world", collision_world)

	CPythonBackground.Instance().AttachMapOutdoor(map_outdoor, skybox)
	CEffectManager.Instance().AttachEffectNode(effect_manager)
	CPythonCharacterManager.Instance().SetSceneRoot(world_root)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var kev := event as InputEventKey
		var is_alt_enter := (kev.keycode == KEY_ENTER or kev.keycode == KEY_KP_ENTER) and kev.alt_pressed
		var is_mac_fs := kev.keycode == KEY_F and kev.ctrl_pressed and kev.meta_pressed
		if is_alt_enter or is_mac_fs:
			var gs := get_node_or_null("/root/GameSettings")
			if gs != null and gs.has_method(&"toggle_fullscreen"):
				gs.call(&"toggle_fullscreen")
			get_viewport().set_input_as_handled()


func _process(_delta: float) -> void:
	if app_instance == null:
		return
	if app_instance.m_bQuitMessage:
		set_process(false)
		var tree := get_tree()
		if tree != null:
			tree.quit(app_instance.m_iQuitCode)
		return
	if not app_instance.Process():
		set_process(false)


func _exit_tree() -> void:
	prototype.ShutdownApp()
	CPythonBackground.Instance().AttachMapOutdoor(null, null)
	CEffectManager.Instance().AttachEffectNode(null)
	CPythonCharacterManager.Instance().SetSceneRoot(null)
	if app_instance != null:
		app_instance.RegisterCamera(null)
		app_instance.Destroy()
		app_instance = null
	main_stream = null
