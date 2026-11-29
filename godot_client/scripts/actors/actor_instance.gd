extends Node3D
class_name ActorInstance
## Port of GameLib/ActorInstance + UserInterface/InstanceBase (CInstanceBase + CActorInstance).
## Renders modern-asset GLB rigged characters, armor shapes, hair, weapons (BoneAttachment3D),
## sashes, auras, and mounts with AnimationPlayer state machine (motion GLB tracks retargeted
## by bone name), hit-flash shader, knockback physics, smooth yaw interpolation,
## and StaticBody3D click-targeting collider.

signal motion_event_triggered(motion_event: Dictionary)

const TARGET_RING_SEGMENTS: int = 32
const TARGET_RING_GROUND_EPS: float = 0.05
static var _target_ring_tex: ImageTexture = null

enum AnimState {
	WAIT = 0,
	WALK = 1,
	RUN = 2,
	ATTACK = 3,
	SKILL = 4,
	DAMAGE = 5,
	DEAD = 6,
	EMOTION = 7,
}

const TYPE_MONSTER: int = 0
const TYPE_NPC: int = 1
const TYPE_STONE: int = 2
const TYPE_WARP: int = 3
const TYPE_BUILDING: int = 5
const TYPE_PC: int = 6
const TYPE_HORSE: int = 8

# Identity & Stats
var vid: int = 0
var race: int = 0
var actor_name: String = ""
var actor_type: int = TYPE_MONSTER
var level: int = 1
var empire: int = 0
var is_pc: bool = false
var is_gm: bool = false
var is_main: bool = false
var hp: int = 100
var max_hp: int = 100
var move_speed: int = 100
var attack_speed: int = 100
var ai_flag: int = 0
var is_dead: bool = false

# Equipment / Visual Parts
var armor_vnum: int = 0
var weapon_vnum: int = 0
var hair_idx: int = 0
var sash_vnum: int = 0
var aura_vnum: int = 0
var mount_vnum: int = 0

# Spatial & Combat State
var collision_radius: float = 0.55
var visual_height: float = 2.0
var anim_state: int = AnimState.WAIT
var combo_index: int = 1
var current_yaw: float = 0.0
var target_yaw: float = 0.0
var knockback: CollisionWorld.KnockbackPhysics = CollisionWorld.KnockbackPhysics.new()
var dash_speed_mult: float = 1.0

# Remote interpolation state
var is_moving_remote: bool = false
var _remote_start_pos: Vector3 = Vector3.ZERO
var _remote_dst_pos: Vector3 = Vector3.ZERO
var _remote_elapsed: float = 0.0
var _remote_duration: float = 0.0

var _effect_mgr: Node = null
var _collision_world: CollisionWorld = null
var _map_outdoor: Node3D = null
# Scene hierarchy
var _race_mgr: RaceManager = null
var _visual_root: Node3D = null
var _rider_holder: Node3D = null
var _model_root: Node3D = null
var _skeleton: Skeleton3D = null
var _anim_player: AnimationPlayer = null
var _anim_lib: AnimationLibrary = null
var _mesh_instances: Array[MeshInstance3D] = []
var _hair_nodes: Array[Node3D] = []
var _weapon_nodes: Array[Node3D] = []
var _sash_node: Node3D = null
var _sash_scale_holder: Node3D = null
var _sash_bone_proxy: Node3D = null
var _sash_spine_bone_idx: int = -1
var _sash_anim_player: AnimationPlayer = null
var _sash_base_offset: Vector3 = Vector3.ZERO
var _aura_node: Node3D = null
var _mount_root: Node3D = null
var _mount_anim_player: AnimationPlayer = null
var _target_ring: MeshInstance3D = null
var _pick_body: StaticBody3D = null
var _pick_shape: CollisionShape3D = null

var _loaded_anim_keys: Dictionary = {} # anim_name -> bool
var _effect_anchors: Dictionary = {} # lower_bone_name -> BoneAttachment3D
var _has_real_model: bool = false
var _hit_flash: float = 0.0
var _action_timer: float = 0.0
var _proc_time: float = 0.0
var _current_scale: float = 1.0
var _attack_lock_timer: float = 0.0
var _lunge_vel: Vector3 = Vector3.ZERO
var _lunge_timer: float = 0.0
var _lunge_duration: float = 0.0
var _smooth_visual_y_offset: float = 0.0
var _prev_ground_y: float = NAN
var _current_motion_data: Dictionary = {}
var _motion_elapsed: float = 0.0
var _motion_speed_scale: float = 1.0
var _fired_motion_events: Dictionary = {}
var _dispatched_motion_events: Array[Dictionary] = []
var _target_ring_mat: StandardMaterial3D = null
var _target_ring_last_pos: Vector3 = Vector3(NAN, NAN, NAN)
var _target_ring_dirty: bool = true
var _target_ring_inner_r: float = 0.55
var _target_ring_outer_r: float = 0.75


func _ready() -> void:
	if GameSettings and not GameSettings.settings_changed.is_connected(_apply_dynamic_scale):
		GameSettings.settings_changed.connect(_apply_dynamic_scale)


func set_effect_manager(em: Node) -> void:
	_effect_mgr = em
	if is_pc and aura_vnum > 0 and _rider_holder != null and _aura_node == null:
		_rebuild_aura()


func set_collision_world(col_world: CollisionWorld) -> void:
	_collision_world = col_world
	_target_ring_dirty = true


func set_map_outdoor(outdoor: Node3D) -> void:
	_map_outdoor = outdoor
	_target_ring_dirty = true

func init_from_info(info: Dictionary) -> void:
	vid = int(info.get("vid", 0))
	race = int(info.get("race", 0))
	actor_name = str(info.get("name", ""))
	actor_type = int(info.get("type", TYPE_MONSTER))
	level = int(info.get("level", 1))
	empire = int(info.get("empire", 0))
	is_pc = bool(info.get("is_pc", actor_type == TYPE_PC))
	is_gm = bool(info.get("is_gm", false))
	is_main = bool(info.get("is_main", false))
	hp = int(info.get("hp", 100))
	max_hp = maxi(1, int(info.get("max_hp", hp)))
	move_speed = maxi(30, int(info.get("move_speed", 100)))
	attack_speed = maxi(30, int(info.get("attack_speed", 100)))
	ai_flag = int(info.get("ai_flag", 0))
	is_dead = bool(info.get("is_dead", false))
	armor_vnum = int(info.get("armor_vnum", 0))
	weapon_vnum = int(info.get("weapon_vnum", 0))
	hair_idx = int(info.get("hair_idx", 0))
	sash_vnum = int(info.get("sash_vnum", 0))
	aura_vnum = int(info.get("aura_vnum", 0))
	mount_vnum = int(info.get("mount_vnum", 0))

	if actor_name.is_empty():
		actor_name = MobDB.get_mob_name(race) if (not is_pc and MobDB) else "Hero"

	name = "Actor_%d_%s" % [vid, actor_name.validate_node_name().substr(0, 18)]

	var pos_v: Variant = info.get("pos", Vector3.ZERO)
	if pos_v is Vector3:
		global_position = pos_v
		_prev_ground_y = global_position.y
		_smooth_visual_y_offset = 0.0
	var rot_deg: float = float(info.get("rot_deg", 0.0))
	set_yaw_degrees(rot_deg, true)

	if actor_type == TYPE_STONE:
		collision_radius = 1.05
	elif is_pc:
		collision_radius = 0.50
	elif not is_pc and MobDB:
		var m: Dictionary = MobDB.get_mob(race)
		var rank: int = int(m.get("rank", 0))
		collision_radius = 1.15 if rank >= MobDB.MobRank.BOSS else 0.65
	else:
		collision_radius = 0.60


func apply_patch(patch: Dictionary, race_mgr: RaceManager = null) -> void:
	if race_mgr != null:
		_race_mgr = race_mgr
	var rebuild_body: bool = false
	var rebuild_weapon: bool = false
	var rebuild_hair: bool = false
	var rebuild_sash: bool = false
	var rebuild_aura: bool = false
	var rebuild_mount: bool = false

	if patch.has("pos") and patch["pos"] is Vector3:
		var tp: Vector3 = patch["pos"] as Vector3
		if _collision_world != null and is_instance_valid(_collision_world):
			tp.y = _collision_world.get_ground_height(tp.x, tp.z, tp.y)
		global_position = tp
		_smooth_visual_y_offset = 0.0
		_prev_ground_y = global_position.y
		is_moving_remote = false
		_lunge_timer = 0.0
		_lunge_vel = Vector3.ZERO
		if is_instance_valid(_visual_root):
			_visual_root.position.y = 0.0
		if is_main and PlayerState:
			PlayerState.world_pos = global_position
	if patch.has("name"):
		actor_name = str(patch["name"])
	if patch.has("level"):
		level = int(patch["level"])
	if patch.has("hp"):
		hp = int(patch["hp"])
	if patch.has("max_hp"):
		max_hp = maxi(1, int(patch["max_hp"]))
	if patch.has("move_speed"):
		move_speed = maxi(30, int(patch["move_speed"]))
	if patch.has("attack_speed"):
		attack_speed = maxi(30, int(patch["attack_speed"]))
	if patch.has("is_dead"):
		var new_dead: bool = bool(patch["is_dead"])
		if new_dead != is_dead:
			is_dead = new_dead
			if is_dead:
				set_anim_state(AnimState.DEAD, true)
			else:
				set_anim_state(AnimState.WAIT, true)
	if patch.has("armor_vnum") and int(patch["armor_vnum"]) != armor_vnum:
		armor_vnum = int(patch["armor_vnum"])
		rebuild_body = true
	if patch.has("weapon_vnum") and int(patch["weapon_vnum"]) != weapon_vnum:
		weapon_vnum = int(patch["weapon_vnum"])
		rebuild_weapon = true
	if patch.has("hair_idx") and int(patch["hair_idx"]) != hair_idx:
		hair_idx = int(patch["hair_idx"])
		rebuild_hair = true
	if patch.has("sash_vnum") and int(patch["sash_vnum"]) != sash_vnum:
		sash_vnum = int(patch["sash_vnum"])
		rebuild_sash = true
	if patch.has("aura_vnum") and int(patch["aura_vnum"]) != aura_vnum:
		aura_vnum = int(patch["aura_vnum"])
		rebuild_aura = true
	if patch.has("mount_vnum") and int(patch["mount_vnum"]) != mount_vnum:
		mount_vnum = int(patch["mount_vnum"])
		rebuild_mount = true

	if rebuild_body and _race_mgr != null:
		setup_visuals(_race_mgr)
		return
	if rebuild_weapon:
		_rebuild_weapons()
		_loaded_anim_keys.clear()
		set_anim_state(anim_state, true)
	if rebuild_hair:
		_rebuild_hair()
	if rebuild_sash:
		_rebuild_sash()
	if rebuild_aura:
		_rebuild_aura()
	if rebuild_mount:
		_rebuild_mount()
		_loaded_anim_keys.clear()
		set_anim_state(anim_state, true)


# ==============================================================================
# Visual Rig Setup (.gr2 Skeleton3D + MeshInstance3D + Attachments + Fallback)
# ==============================================================================

func setup_visuals(race_mgr: RaceManager) -> void:
	_race_mgr = race_mgr
	_clear_visuals()

	_visual_root = Node3D.new()
	_visual_root.name = "VisualRoot"
	_visual_root.rotation.y = current_yaw
	add_child(_visual_root)

	_rider_holder = Node3D.new()
	_rider_holder.name = "RiderHolder"
	_visual_root.add_child(_rider_holder)

	var model_path: String = ""
	var skin_overrides: Dictionary = {}
	var spec_power: float = _compute_item_specular(armor_vnum)

	if is_pc:
		var shape_idx: int = race_mgr.get_armor_shape_index(armor_vnum)
		var shape: Dictionary = race_mgr.get_pc_shape(race, shape_idx)
		model_path = str(shape.get("model", ""))
		skin_overrides = shape.get("skins", {})
		if model_path.is_empty():
			model_path = race_mgr.get_pc_base_model(race)
	else:
		var mob_data: Dictionary = race_mgr.resolve_mob_data(race)
		model_path = str(mob_data.get("model_path", ""))
		skin_overrides = mob_data.get("skins", {})

	var built: Dictionary = {}
	if not model_path.is_empty():
		built = Gr2ModelLoader.build_model_node(model_path, skin_overrides, spec_power)

	if bool(built.get("ok", false)):
		_has_real_model = true
		_model_root = built["root"] as Node3D
		_skeleton = built.get("skeleton", null) as Skeleton3D
		var mis: Array = built.get("mesh_instances", [])
		for mi_v in mis:
			if mi_v is MeshInstance3D:
				_mesh_instances.append(mi_v as MeshInstance3D)
		_rider_holder.add_child(_model_root)

		var bounds: AABB = built.get("bounds", AABB(Vector3(-0.5, 0.0, -0.5), Vector3(1.0, 2.0, 1.0)))
		visual_height = clampf(bounds.size.y, 1.1, 6.5)
		if not is_pc and MobDB:
			var db_h: float = MobDB.get_mob_height(race)
			if db_h > 0.4 and absf(db_h - visual_height) > 1.2:
				visual_height = maxf(visual_height, db_h)

		# Prepare AnimationPlayer as child of _model_root so skeleton_path matches Skeleton3D.name
		if _skeleton != null:
			_anim_player = AnimationPlayer.new()
			_anim_player.name = "AnimPlayer"
			_model_root.add_child(_anim_player)
			_anim_lib = AnimationLibrary.new()
			_anim_player.add_animation_library(&"", _anim_lib)
	else:
		_has_real_model = false
		_model_root = _build_stylized_fallback_model()
		_rider_holder.add_child(_model_root)

	if is_pc:
		_rebuild_hair()
		_rebuild_weapons()
		_rebuild_sash()
		_rebuild_aura()
		_rebuild_mount()

	_build_target_ring()
	_build_pick_collider()
	_apply_dynamic_scale()
	set_anim_state(AnimState.DEAD if is_dead else AnimState.WAIT, true)


func _clear_visuals() -> void:
	_mesh_instances.clear()
	_hair_nodes.clear()
	_weapon_nodes.clear()
	_loaded_anim_keys.clear()
	_effect_anchors.clear()
	_skeleton = null
	_anim_player = null
	_anim_lib = null
	_model_root = null
	_sash_node = null
	_sash_scale_holder = null
	_sash_bone_proxy = null
	_sash_spine_bone_idx = -1
	_sash_anim_player = null
	_sash_base_offset = Vector3.ZERO
	_aura_node = null
	_mount_root = null
	_mount_anim_player = null
	if is_instance_valid(_visual_root):
		_visual_root.queue_free()
		_visual_root = null
	if is_instance_valid(_target_ring):
		_target_ring.queue_free()
		_target_ring = null
	_target_ring_mat = null
	_target_ring_dirty = true
	_target_ring_last_pos = Vector3(NAN, NAN, NAN)
	if is_instance_valid(_pick_body):
		_pick_body.queue_free()
		_pick_body = null


func _rebuild_hair() -> void:
	for n in _hair_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_hair_nodes.clear()
	if not is_pc or _race_mgr == null or _model_root == null:
		return

	var hair: Dictionary = _race_mgr.get_pc_hair(race, hair_idx)
	var hair_model: String = str(hair.get("model", ""))
	if hair_model.is_empty():
		return
	var hair_skins: Dictionary = hair.get("skins", {})
	var parts: Array[MeshInstance3D] = Gr2ModelLoader.build_attached_part_mesh(hair_model, _skeleton, hair_skins, 0.0)
	if parts.is_empty():
		return

	var head_attach: Node3D = null
	for mi in parts:
		if mi.skin != null and _skeleton != null:
			_skeleton.add_child(mi)
			mi.skeleton = NodePath("..")
			_hair_nodes.append(mi)
			_mesh_instances.append(mi)
		else:
			if head_attach == null:
				head_attach = _create_bone_attachment(["bip01 head", "head"], Vector3(0.0, visual_height * 0.85, 0.0))
				_hair_nodes.append(head_attach)
			head_attach.add_child(mi)
			_mesh_instances.append(mi)


func _rebuild_weapons() -> void:
	for n in _weapon_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_weapon_nodes.clear()
	if not is_pc or weapon_vnum <= 0 or _model_root == null:
		return

	var wpath: String = ItemDB.get_item_model_path(weapon_vnum) if ItemDB else ""
	var spec: float = _compute_item_specular(weapon_vnum)
	var right_holder: Node3D = _create_bone_attachment(
		["equip_right", "equip_right_hand", "bip01 r hand", "r_hand", "right_hand"],
		Vector3(-0.34, visual_height * 0.52, 0.22)
	)
	_weapon_nodes.append(right_holder)

	var attached_any: bool = false
	if not wpath.is_empty():
		var parts: Array[MeshInstance3D] = Gr2ModelLoader.build_attached_part_mesh(wpath, null, {}, spec)
		for mi in parts:
			right_holder.add_child(mi)
			_mesh_instances.append(mi)
			attached_any = true

	if not attached_any:
		var fallback_sword := _build_fallback_weapon_mesh(spec)
		right_holder.add_child(fallback_sword)
		_mesh_instances.append(fallback_sword)

	# Dual-wield daggers attach a second blade to the left hand bone
	if ItemDB:
		var it: Dictionary = ItemDB.get_item(weapon_vnum)
		var sub: int = int(it.get("subtype", 0))
		if int(it.get("type", 0)) == ItemDB.ItemType.WEAPON and (sub == ItemDB.WeaponSubType.DAGGER or sub == ItemDB.WeaponSubType.CLAW):
			var left_holder: Node3D = _create_bone_attachment(
				["equip_left", "equip_left_hand", "bip01 l hand", "l_hand", "left_hand"],
				Vector3(0.34, visual_height * 0.52, 0.22)
			)
			_weapon_nodes.append(left_holder)
			if not wpath.is_empty():
				var lparts: Array[MeshInstance3D] = Gr2ModelLoader.build_attached_part_mesh(wpath, null, {}, spec)
				for mi in lparts:
					left_holder.add_child(mi)
					_mesh_instances.append(mi)


func _rebuild_sash() -> void:
	if is_instance_valid(_sash_scale_holder):
		_sash_scale_holder.queue_free()
	elif is_instance_valid(_sash_node):
		_sash_node.queue_free()
	_sash_scale_holder = null
	_sash_bone_proxy = null
	_sash_spine_bone_idx = -1
	_sash_anim_player = null
	_sash_node = null
	_sash_base_offset = Vector3.ZERO
	if not is_pc or sash_vnum <= 0 or _rider_holder == null:
		return

	var eff_vnum: int = sash_vnum
	if eff_vnum > 0 and eff_vnum < 10000:
		eff_vnum += 85000
	var spec: float = 0.35
	if eff_vnum > 87000:
		eff_vnum -= 2000
		spec = 0.70

	var spath: String = ItemDB.get_item_model_path(eff_vnum) if ItemDB else ""
	var scale_info: Dictionary = ItemDB.get_item_scale(eff_vnum, race) if ItemDB else {}
	var sc: Vector3 = Vector3(0.78, 0.78, 0.80)
	var off: Vector3 = Vector3(0.0, 0.28, 0.0)
	if bool(scale_info.get("found", false)):
		sc = scale_info.get("scale", sc) as Vector3
		off = scale_info.get("pos", off) as Vector3
	_sash_base_offset = off

	_sash_scale_holder = Node3D.new()
	_sash_scale_holder.name = "SashScaleHolder"
	_sash_scale_holder.scale = sc
	_sash_scale_holder.position = off + (Vector3(0.0, 0.10, 0.0) if mount_vnum > 0 else Vector3.ZERO)
	_rider_holder.add_child(_sash_scale_holder)
	_sash_node = _sash_scale_holder

	_sash_bone_proxy = Node3D.new()
	_sash_bone_proxy.name = "SashBoneProxy"
	_sash_scale_holder.add_child(_sash_bone_proxy)

	var built_any: bool = false
	if not spath.is_empty():
		var sash_built: Dictionary = Gr2ModelLoader.build_model_node(spath, {}, spec)
		if bool(sash_built.get("ok", false)) and sash_built.get("root", null) != null:
			var sash_root: Node3D = sash_built["root"] as Node3D
			_sash_bone_proxy.add_child(sash_root)
			var mis: Array = sash_built.get("mesh_instances", [])
			for mi_v in mis:
				if mi_v is MeshInstance3D:
					_mesh_instances.append(mi_v as MeshInstance3D)
			var sash_skel: Skeleton3D = sash_built.get("skeleton", null) as Skeleton3D
			if sash_skel != null:
				var sash_anim: Animation = Gr2ModelLoader.load_gr2_animation(spath, sash_skel, true)
				if sash_anim != null:
					_sash_anim_player = AnimationPlayer.new()
					_sash_anim_player.name = "SashAnimPlayer"
					sash_root.add_child(_sash_anim_player)
					var slib := AnimationLibrary.new()
					slib.add_animation(&"sash_idle", sash_anim)
					_sash_anim_player.add_animation_library(&"", slib)
					_sash_anim_player.play(&"sash_idle")
			built_any = true

	if not built_any:
		# Clean golden-crimson wing sash silhouette fallback
		var wing := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.92, 0.44, 0.08)
		wing.mesh = box
		wing.position = Vector3(0.0, visual_height * 0.66, -0.18)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.88, 0.68, 0.22, 1.0)
		mat.emission_enabled = true
		mat.emission = Color(0.65, 0.42, 0.12)
		mat.emission_energy_multiplier = 0.55
		wing.material_override = mat
		_sash_scale_holder.add_child(wing)

	if _skeleton != null:
		var bname: String = _find_matching_bone_name(["bip01 spine2", "bip01 spine1", "spine2"])
		if not bname.is_empty():
			_sash_spine_bone_idx = _skeleton.find_bone(bname)
	_sync_sash_pose()


func _sync_sash_pose() -> void:
	if is_instance_valid(_sash_bone_proxy) and _skeleton != null and _sash_spine_bone_idx >= 0:
		_sash_bone_proxy.transform = _skeleton.get_bone_global_pose(_sash_spine_bone_idx)


func _rebuild_aura() -> void:
	if is_instance_valid(_aura_node):
		_aura_node.queue_free()
		_aura_node = null
	if not is_pc or aura_vnum <= 0 or _rider_holder == null:
		return

	var em: Node = _effect_mgr
	if em == null or not is_instance_valid(em):
		if is_inside_tree() and get_tree() != null and get_tree().root != null:
			em = get_tree().root.find_child("EffectManager", true, false)
			if em != null:
				_effect_mgr = em
	if em == null or not em.has_method("spawn_attached_mse_loop"):
		return

	var eff_vnum: int = aura_vnum
	if eff_vnum > 0 and eff_vnum < 10000:
		eff_vnum += 49000

	var mse_path: String = ItemDB.get_item_model_path(eff_vnum) if ItemDB else ""
	if mse_path.is_empty() or not mse_path.to_lower().ends_with(".mse"):
		mse_path = "d:/ymir work/pc/common/effect/aura/aura_01_49_001.mse"

	var ascale: Dictionary = ItemDB.get_aura_scale(eff_vnum, race) if ItemDB else {}
	var mesh_scale: Vector3 = ascale.get("mesh_scale", Vector3.ONE) as Vector3
	var particle_scale: float = float(ascale.get("particle_scale", 1.0))
	var anchor: Node3D = find_or_create_effect_anchor("Bip01 Spine2")
	_aura_node = em.call("spawn_attached_mse_loop", mse_path, anchor, mesh_scale, particle_scale) as Node3D
func _rebuild_mount() -> void:
	if is_instance_valid(_mount_root):
		_mount_root.queue_free()
		_mount_root = null
		_mount_anim_player = null
	if _rider_holder == null:
		return

	if mount_vnum <= 0:
		_rider_holder.position = Vector3.ZERO
		if is_instance_valid(_sash_scale_holder):
			_sash_scale_holder.position = _sash_base_offset
		return

	var hpath: String = _race_mgr.resolve_horse_model_path(mount_vnum) if _race_mgr else ""
	var built: Dictionary = {}
	if not hpath.is_empty():
		built = Gr2ModelLoader.build_model_node(hpath, {}, 0.15)

	if bool(built.get("ok", false)):
		_mount_root = built["root"] as Node3D
		_visual_root.add_child(_mount_root)
		var hskel: Skeleton3D = built.get("skeleton", null) as Skeleton3D
		if hskel != null:
			_mount_anim_player = AnimationPlayer.new()
			_mount_root.add_child(_mount_anim_player)
			var hlib := AnimationLibrary.new()
			_mount_anim_player.add_animation_library(&"", hlib)
			var hdir: String = hpath.get_base_dir() + "/"
			for pair in [["wait", "wait.gr2"], ["run", "run.gr2"], ["walk", "walk.gr2"]]:
				var ap: String = hdir + str(pair[1])
				if VFS.file_exists(ap):
					var anim: Animation = Gr2ModelLoader.load_gr2_animation(ap, hskel, true)
					if anim != null:
						hlib.add_animation(StringName(pair[0]), anim)
			if hlib.has_animation(&"wait"):
				_mount_anim_player.play(&"wait")
	else:
		_mount_root = _build_fallback_horse()
		_visual_root.add_child(_mount_root)

	# Lift rider onto saddle
	_rider_holder.position = Vector3(0.0, 1.02, -0.08)
	if is_instance_valid(_sash_scale_holder):
		_sash_scale_holder.position = _sash_base_offset + Vector3(0.0, 0.10, 0.0)


func _create_bone_attachment(bone_candidates: Array[String], fallback_offset: Vector3) -> Node3D:
	if _skeleton != null:
		var bone_name: String = _find_matching_bone_name(bone_candidates)
		if not bone_name.is_empty():
			var attach := BoneAttachment3D.new()
			attach.bone_name = bone_name
			_skeleton.add_child(attach)
			return attach
	var holder := Node3D.new()
	holder.position = fallback_offset
	_model_root.add_child(holder)
	return holder


func _find_matching_bone_name(candidates: Array[String]) -> String:
	if _skeleton == null:
		return ""
	var bcount: int = _skeleton.get_bone_count()
	# Exact case-insensitive pass first
	for cand in candidates:
		for i in range(bcount):
			if _skeleton.get_bone_name(i).to_lower() == cand:
				return _skeleton.get_bone_name(i)
	# Substring fallback
	for cand in candidates:
		for i in range(bcount):
			if _skeleton.get_bone_name(i).to_lower().contains(cand):
				return _skeleton.get_bone_name(i)
	return ""


func _resolve_effect_bone_name(bone_name: String) -> String:
	var key: String = bone_name.strip_edges().to_lower()
	if key.is_empty() or key == "bip01 footsteps" or _skeleton == null:
		return ""
	var matched: String = _find_matching_bone_name([key])
	if matched.is_empty():
		if key == "equip_right_hand" or key == "equip_right":
			matched = _find_matching_bone_name(["equip_right_hand", "equip_right", "bip01 r hand", "r_hand", "right_hand"])
		elif key == "equip_left_hand" or key == "equip_left":
			matched = _find_matching_bone_name(["equip_left_hand", "equip_left", "bip01 l hand", "l_hand", "left_hand"])
	return matched


func find_or_create_effect_anchor(bone_name: String) -> Node3D:
	var fallback_node: Node3D = _visual_root if is_instance_valid(_visual_root) else self
	var key: String = bone_name.strip_edges().to_lower()
	if key.is_empty() or key == "bip01 footsteps" or _skeleton == null:
		return fallback_node
	if _effect_anchors.has(key):
		var cached: Variant = _effect_anchors[key]
		if cached is Node3D and is_instance_valid(cached):
			return cached as Node3D
		_effect_anchors.erase(key)
	var matched: String = _resolve_effect_bone_name(key)
	if matched.is_empty():
		return fallback_node
	var attach := BoneAttachment3D.new()
	attach.name = "EffectAnchor_" + matched.validate_node_name()
	attach.bone_name = matched
	_skeleton.add_child(attach)
	_effect_anchors[key] = attach
	return attach


func get_bone_world_pos(bone_name: String) -> Vector3:
	if _skeleton != null:
		var matched: String = _resolve_effect_bone_name(bone_name)
		if not matched.is_empty():
			var bidx: int = _skeleton.find_bone(matched)
			if bidx >= 0:
				return _skeleton.global_transform * _skeleton.get_bone_global_pose(bidx).origin
	return global_position + Vector3(0.0, 1.0, 0.0)


# GameLib/TerrainDecal.cpp:25 CTerrainDecal::Make
static func _get_target_ring_texture() -> ImageTexture:
	if _target_ring_tex != null:
		return _target_ring_tex
	var w: int = 64
	var h: int = 16
	var img: Image = Image.create(w, h, false, Image.FORMAT_RGBA8)
	for y in range(h):
		var v: float = (float(y) + 0.5) / float(h)
		var radial: float = pow(sin(clampf(v, 0.0, 1.0) * PI), 1.15)
		var core: float = exp(-pow((v - 0.5) * 4.5, 2.0)) * 0.45
		for x in range(w):
			var u: float = float(x) / float(w)
			var arc_pulse: float = 0.68 + 0.32 * pow(absf(sin(u * 2.0 * PI)), 1.4)
			var alpha: float = clampf((radial * 0.85 + core) * arc_pulse, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	_target_ring_tex = ImageTexture.create_from_image(img)
	return _target_ring_tex


func _build_target_ring() -> void:
	_target_ring = MeshInstance3D.new()
	_target_ring.name = "TargetRing"
	_target_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_target_ring_inner_r = maxf(0.55, collision_radius * 0.95)
	_target_ring_outer_r = maxf(0.75, collision_radius * 1.22)

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_texture = _get_target_ring_texture()
	if actor_type == TYPE_NPC:
		mat.albedo_color = Color(0.28, 0.95, 0.42, 0.92)
	elif actor_type == TYPE_STONE:
		mat.albedo_color = Color(0.88, 0.35, 1.0, 0.94)
	else:
		mat.albedo_color = Color(1.0, 0.25, 0.20, 0.94)
	_target_ring_mat = mat
	_target_ring.material_override = mat
	_target_ring.visible = false
	add_child(_target_ring)
	_target_ring_dirty = true
	_update_target_ring_conformance()


func _sample_target_ring_height(wx: float, wz: float, ref_y: float) -> float:
	if _collision_world != null and is_instance_valid(_collision_world):
		return _collision_world.get_ground_height(wx, wz, ref_y)
	if _map_outdoor != null and is_instance_valid(_map_outdoor) and _map_outdoor.has_method(&"get_height"):
		return float(_map_outdoor.call(&"get_height", wx, wz))
	return ref_y


func update_target_ring_conformance(col_world: CollisionWorld = null) -> void:
	if col_world != null:
		_collision_world = col_world
	_target_ring_dirty = true
	_update_target_ring_conformance()


func _update_target_ring_conformance() -> void:
	if not is_instance_valid(_target_ring):
		return
	var base_pos: Vector3 = global_position if is_inside_tree() else position
	var segs: int = TARGET_RING_SEGMENTS
	var inner_r: float = _target_ring_inner_r
	var outer_r: float = _target_ring_outer_r
	var has_terrain: bool = (
		(_collision_world != null and is_instance_valid(_collision_world))
		or (_map_outdoor != null and is_instance_valid(_map_outdoor) and _map_outdoor.has_method(&"get_height"))
	)

	var verts := PackedVector3Array()
	var norms := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()
	verts.resize((segs + 1) * 2)
	norms.resize((segs + 1) * 2)
	uvs.resize((segs + 1) * 2)
	indices.resize(segs * 6)

	for i in range(segs + 1):
		var t: float = float(i) / float(segs)
		var ang: float = t * TAU
		var ca: float = cos(ang)
		var sa: float = sin(ang)
		var ix: float = ca * inner_r
		var iz: float = sa * inner_r
		var ox: float = ca * outer_r
		var oz: float = sa * outer_r
		var iy: float = TARGET_RING_GROUND_EPS
		var oy: float = TARGET_RING_GROUND_EPS
		if has_terrain:
			var hi: float = _sample_target_ring_height(base_pos.x + ix, base_pos.z + iz, base_pos.y)
			var ho: float = _sample_target_ring_height(base_pos.x + ox, base_pos.z + oz, base_pos.y)
			iy = clampf(hi - base_pos.y + TARGET_RING_GROUND_EPS, -1.5, 1.5)
			oy = clampf(ho - base_pos.y + TARGET_RING_GROUND_EPS, -1.5, 1.5)
		var vi: int = i * 2
		verts[vi] = Vector3(ix, iy, iz)
		verts[vi + 1] = Vector3(ox, oy, oz)
		norms[vi] = Vector3.UP
		norms[vi + 1] = Vector3.UP
		uvs[vi] = Vector2(t, 0.0)
		uvs[vi + 1] = Vector2(t, 1.0)

	for i in range(segs):
		var v0: int = i * 2
		var v1: int = v0 + 1
		var v2: int = v0 + 2
		var v3: int = v0 + 3
		var idx: int = i * 6
		indices[idx] = v0
		indices[idx + 1] = v2
		indices[idx + 2] = v1
		indices[idx + 3] = v1
		indices[idx + 4] = v2
		indices[idx + 5] = v3

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_NORMAL] = norms
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	_target_ring.mesh = mesh
	_target_ring.position = Vector3.ZERO
	_target_ring.rotation = Vector3.ZERO
	_target_ring_last_pos = base_pos
	_target_ring_dirty = false

func _build_pick_collider() -> void:
	_pick_body = StaticBody3D.new()
	_pick_body.name = "PickBody"
	_pick_body.collision_layer = 2
	_pick_body.collision_mask = 0
	_pick_body.set_meta(&"actor_vid", vid)

	_pick_shape = CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = maxf(0.55, collision_radius)
	cap.height = maxf(1.6, visual_height + 0.35)
	_pick_shape.shape = cap
	_pick_shape.position = Vector3(0.0, cap.height * 0.5, 0.0)
	_pick_body.add_child(_pick_shape)
	add_child(_pick_body)


func _apply_dynamic_scale() -> void:
	var sc: float = 1.0
	if GameSettings:
		if actor_type == TYPE_STONE:
			sc = clampf(GameSettings.stone_scale, 0.6, 2.5)
		elif actor_type == TYPE_MONSTER and MobDB:
			var m: Dictionary = MobDB.get_mob(race)
			if int(m.get("rank", 0)) >= MobDB.MobRank.BOSS:
				sc = clampf(GameSettings.boss_scale, 0.7, 2.5)
	_current_scale = sc
	if is_instance_valid(_visual_root):
		_visual_root.scale = Vector3.ONE * sc


# ==============================================================================
# Animation State Machine & Combat Actions
# ==============================================================================

func get_current_motion_data() -> Dictionary:
	return _current_motion_data


func get_motion_elapsed() -> float:
	return _motion_elapsed


func get_motion_speed_scale() -> float:
	return _motion_speed_scale


func get_dispatched_motion_events() -> Array[Dictionary]:
	return _dispatched_motion_events


# GameLib/ActorInstanceBattle.cpp:173 CActorInstance::InputComboAttackCommand
func is_in_combo_input_window() -> bool:
	if is_dead or anim_state != AnimState.ATTACK:
		return false
	var start_t: float = float(_current_motion_data.get("combo_input_start_time", 0.0))
	var end_t: float = float(_current_motion_data.get("combo_input_end_time", 0.0))
	if end_t <= start_t:
		return false
	var spd: float = maxf(0.25, _motion_speed_scale)
	var scaled_start: float = start_t / spd
	var scaled_end: float = end_t / spd
	return _motion_elapsed >= scaled_start and _motion_elapsed <= scaled_end


func apply_motion_data_for_test(motion_data: Dictionary, state: int = AnimState.ATTACK, speed_scale: float = 1.0) -> void:
	anim_state = state
	var spd: float = maxf(0.25, speed_scale)
	var is_one_shot: bool = (state == AnimState.ATTACK or state == AnimState.SKILL or state == AnimState.DAMAGE or state == AnimState.EMOTION)
	_start_motion_tracking(motion_data, spd, is_one_shot, state == AnimState.DEAD)
	if state == AnimState.ATTACK:
		_attack_lock_timer = clampf(_action_timer * 0.72, 0.16, 0.55)


# GameLib/ActorInstanceMotion.cpp:344 CActorInstance::InterceptMotion
func set_anim_state(new_state: int, force: bool = false, skill_vnum: int = 0, skill_grade: int = 1) -> void:
	if not force and anim_state == new_state and new_state != AnimState.ATTACK and new_state != AnimState.SKILL:
		return
	anim_state = new_state
	# Restore visibility if a previous motion ended while hidden (ActorInstanceMotion.cpp:741)
	if is_instance_valid(_visual_root):
		_visual_root.visible = true

	var motion_key: String = "wait"
	var loop: bool = true
	var speed_scale: float = 1.0
	var fallback_action_timer: float = 0.0

	match new_state:
		AnimState.WAIT:
			motion_key = "wait"
			loop = true
			_attack_lock_timer = 0.0
		AnimState.WALK:
			motion_key = "walk"
			loop = true
			speed_scale = clampf(float(move_speed) / 100.0, 0.7, 2.0)
		AnimState.RUN:
			motion_key = "run"
			loop = true
			speed_scale = clampf(float(move_speed) / 100.0, 0.75, 2.2)
		AnimState.ATTACK:
			motion_key = "attack_%d" % clampi(combo_index, 1, 4)
			loop = false
			speed_scale = clampf(float(attack_speed) / 100.0, 0.8, 2.4)
			fallback_action_timer = clampf(0.56 / speed_scale, 0.25, 0.85)
		AnimState.SKILL:
			motion_key = "skill"
			loop = false
			fallback_action_timer = 0.72
		AnimState.DAMAGE:
			motion_key = "damage"
			loop = false
			fallback_action_timer = 0.34
		AnimState.DEAD:
			motion_key = "dead"
			loop = false
			fallback_action_timer = 0.0
			_attack_lock_timer = 0.0
		AnimState.EMOTION:
			motion_key = "emotion_clap"
			loop = false
			fallback_action_timer = 2.0

	_action_timer = fallback_action_timer
	var grade_clamped: int = clampi(skill_grade, 1, 4)
	var mdata: Dictionary = _resolve_motion_data_for_key(motion_key, skill_vnum, grade_clamped)
	var has_msa_dur: bool = _start_motion_tracking(mdata, speed_scale, not loop, new_state == AnimState.DEAD)
	_play_motion(motion_key, loop, speed_scale, skill_vnum, grade_clamped, mdata, has_msa_dur)
	if new_state == AnimState.ATTACK:
		var next_combo_t: float = float(mdata.get("next_combo_time", 0.0))
		var msa_dur: float = float(mdata.get("duration", 0.0))
		if has_msa_dur and next_combo_t > 0.05 and next_combo_t <= msa_dur:
			_attack_lock_timer = clampf((next_combo_t * 0.82) / maxf(0.25, speed_scale), 0.16, 0.55)
		else:
			_attack_lock_timer = clampf(_action_timer * 0.72, 0.16, 0.45)
	_sync_mount_anim(new_state)


func _resolve_motion_data_for_key(motion_key: String, skill_vnum: int = 0, skill_grade: int = 1) -> Dictionary:
	if _race_mgr == null:
		return {}
	if is_pc:
		return _race_mgr.resolve_pc_motion_data(race, motion_key, weapon_vnum, mount_vnum > 0, skill_vnum, skill_grade)
	return _race_mgr.resolve_mob_attack_motion_data(race, motion_key)


func _start_motion_tracking(mdata: Dictionary, speed_scale: float, is_one_shot: bool, is_dead_state: bool = false) -> bool:
	_current_motion_data = mdata
	_motion_elapsed = 0.0
	_motion_speed_scale = maxf(0.25, speed_scale)
	_fired_motion_events.clear()
	_dispatched_motion_events.clear()

	var has_msa_dur: bool = false
	if bool(mdata.get("has_msa", false)):
		var raw_dur: float = float(mdata.get("duration", 0.0))
		if raw_dur > 0.05 and is_one_shot and not is_dead_state:
			_action_timer = clampf(raw_dur / _motion_speed_scale, 0.12, 6.0)
			has_msa_dur = true
		if is_one_shot and SoundMgr != null:
			var mss_path: String = str(mdata.get("sound_script_path", ""))
			if not mss_path.is_empty() and VFS != null and VFS.file_exists(mss_path):
				var spos: Vector3 = global_position if is_inside_tree() else position
				SoundMgr.play_mss_script(mss_path, spos, _motion_speed_scale)
	return has_msa_dur


func play_attack(combo_override: int = -1) -> int:
	if combo_override >= 1 and combo_override <= 4:
		combo_index = combo_override
	var used_combo: int = combo_index
	set_anim_state(AnimState.ATTACK, true)
	combo_index = (combo_index % 4) + 1
	return used_combo


func is_attack_locked() -> bool:
	return anim_state == AnimState.ATTACK and _attack_lock_timer > 0.0


func apply_attack_lunge(dir: Vector3, speed: float = 2.6, duration: float = 0.16) -> void:
	if is_dead:
		return
	var flat := Vector3(dir.x, 0.0, dir.z)
	if flat.length_squared() < 1e-6:
		flat = get_forward_dir()
	else:
		flat = flat.normalized()
	_lunge_vel = flat * maxf(0.0, speed)
	_lunge_duration = maxf(0.02, duration)
	_lunge_timer = _lunge_duration

func play_skill(skill_vnum: int, skill_grade: int = 1) -> void:
	set_anim_state(AnimState.SKILL, true, skill_vnum, skill_grade)


func play_emotion(emotion_name: String) -> void:
	anim_state = AnimState.EMOTION
	if is_instance_valid(_visual_root):
		_visual_root.visible = true
	_action_timer = 2.2
	var mkey: String = "emotion_" + emotion_name.to_lower()
	var mdata: Dictionary = _resolve_motion_data_for_key(mkey, 0, 1)
	var has_msa_dur: bool = _start_motion_tracking(mdata, 1.0, true, false)
	_play_motion(mkey, false, 1.0, 0, 1, mdata, has_msa_dur)


func _play_motion(motion_key: String, loop: bool, speed_scale: float, skill_vnum: int,
		skill_grade: int = 1, mdata: Dictionary = {}, has_msa_dur: bool = false) -> void:
	if _anim_player == null or _anim_lib == null or _skeleton == null or _race_mgr == null:
		return

	var grade_clamped: int = clampi(skill_grade, 1, 4)
	var anim_name: String = motion_key if skill_vnum <= 0 else ("%s_%d_%d" % [motion_key, skill_vnum, grade_clamped])
	if not _loaded_anim_keys.has(anim_name):
		var gr2_path: String = str(mdata.get("motion_file", ""))
		if gr2_path.is_empty() or (VFS != null and not VFS.file_exists(gr2_path)):
			if is_pc:
				gr2_path = _race_mgr.resolve_pc_motion_path(race, motion_key, weapon_vnum, mount_vnum > 0, skill_vnum, grade_clamped)
			else:
				gr2_path = _race_mgr.resolve_mob_motion_path(race, motion_key)

		if not gr2_path.is_empty():
			var anim: Animation = Gr2ModelLoader.load_gr2_animation(gr2_path, _skeleton, loop)
			if anim != null:
				if _anim_lib.has_animation(StringName(anim_name)):
					_anim_lib.remove_animation(StringName(anim_name))
				_anim_lib.add_animation(StringName(anim_name), anim)
				_loaded_anim_keys[anim_name] = true
			else:
				_loaded_anim_keys[anim_name] = false
		else:
			_loaded_anim_keys[anim_name] = false

	if bool(_loaded_anim_keys.get(anim_name, false)) and _anim_lib.has_animation(StringName(anim_name)):
		var blend: float = 0.15
		match anim_state:
			AnimState.ATTACK:
				blend = 0.10
			AnimState.DAMAGE:
				blend = 0.08
			AnimState.DEAD:
				blend = 0.06
			_:
				blend = 0.15
		var anim_sn: StringName = StringName(anim_name)
		_anim_player.speed_scale = speed_scale
		if not loop and _anim_player.current_animation == anim_sn:
			_anim_player.seek(0.0, true)
		_anim_player.play(anim_sn, blend)
		if not has_msa_dur and not loop and _anim_player.current_animation_length > 0.05 and anim_state != AnimState.DEAD:
			_action_timer = clampf(_anim_player.current_animation_length / maxf(0.25, speed_scale), 0.25, 2.5)


# GameLib/ActorInstanceMotionEvent.cpp:13 CActorInstance::MotionEventProcess
func _tick_motion_events() -> void:
	if _current_motion_data.is_empty():
		return
	var events_v: Variant = _current_motion_data.get("motion_events", null)
	if not (events_v is Array):
		return
	var events: Array = events_v as Array
	if events.is_empty():
		return
	var motion_time: float = _motion_elapsed * _motion_speed_scale
	for idx in range(events.size()):
		if _fired_motion_events.has(idx):
			continue
		var ev_v: Variant = events[idx]
		if not (ev_v is Dictionary):
			_fired_motion_events[idx] = true
			continue
		var ev: Dictionary = ev_v as Dictionary
		var st: float = float(ev.get("start_time", 0.0))
		if motion_time >= st:
			_fired_motion_events[idx] = true
			_dispatch_motion_event(ev)


# GameLib/ActorInstanceMotionEvent.cpp:38 CActorInstance::MotionEventProcess
func _dispatch_motion_event(ev: Dictionary) -> void:
	var etype: int = int(ev.get("event_type", 0))
	var cur_pos: Vector3 = global_position if is_inside_tree() else position
	match etype:
		RaceManager.MOTION_EVENT_TYPE_EFFECT:
			# Skill VFX are scheduled by ActorManager/EffectManager.spawn_skill_effect to avoid duplicates
			if anim_state != AnimState.SKILL and _effect_mgr != null and is_instance_valid(_effect_mgr) and _effect_mgr.has_method(&"spawn_mse_effect"):
				var efile: String = str(ev.get("effect_file", ""))
				if not efile.is_empty() and (VFS == null or VFS.file_exists(efile)):
					var att: bool = bool(ev.get("attaching", false))
					var fol: bool = bool(ev.get("following", false))
					var bone: String = str(ev.get("bone", ""))
					var offset: Vector3 = ev.get("offset", Vector3.ZERO) as Vector3
					var attach_node: Node3D = null
					var spawn_pos: Vector3 = cur_pos
					if att and fol:
						attach_node = find_or_create_effect_anchor(bone)
					elif att and not bone.is_empty() and bone.to_lower() != "bip01 footsteps":
						spawn_pos = get_bone_world_pos(bone)
					var dur: float = maxf(0.8, float(_current_motion_data.get("duration", 1.2)))
					_effect_mgr.call(&"spawn_mse_effect", efile, spawn_pos, dur, attach_node, current_yaw, offset)
		RaceManager.MOTION_EVENT_TYPE_EFFECT_TO_TARGET:
			if anim_state != AnimState.SKILL and _effect_mgr != null and is_instance_valid(_effect_mgr) and _effect_mgr.has_method(&"spawn_mse_effect"):
				var efile2: String = str(ev.get("effect_file", ""))
				if not efile2.is_empty() and (VFS == null or VFS.file_exists(efile2)):
					var offset2: Vector3 = ev.get("offset", Vector3.ZERO) as Vector3
					var dur2: float = maxf(0.8, float(_current_motion_data.get("duration", 1.2)))
					_effect_mgr.call(&"spawn_mse_effect", efile2, cur_pos, dur2, null, current_yaw, offset2)
		RaceManager.MOTION_EVENT_TYPE_SOUND:
			var sfile: String = str(ev.get("sound_file", ""))
			if not sfile.is_empty() and SoundMgr != null:
				if sfile.to_lower().ends_with(".mss"):
					SoundMgr.play_mss_script(sfile, cur_pos, _motion_speed_scale)
				else:
					SoundMgr.play_3d_sfx(sfile, cur_pos, not is_pc)
		RaceManager.MOTION_EVENT_TYPE_CHARACTER_SHOW:
			if is_instance_valid(_visual_root):
				_visual_root.visible = true
		RaceManager.MOTION_EVENT_TYPE_CHARACTER_HIDE:
			if is_instance_valid(_visual_root):
				_visual_root.visible = false
		_:
			pass
	_dispatched_motion_events.append(ev)
	motion_event_triggered.emit(ev)
func _sync_mount_anim(state: int) -> void:
	if _mount_anim_player == null:
		return
	var target: StringName = &"wait"
	if state == AnimState.RUN:
		target = &"run"
	elif state == AnimState.WALK:
		target = &"walk"
	if _mount_anim_player.has_animation(target):
		if _mount_anim_player.current_animation != target:
			_mount_anim_player.play(target, 0.15)


# ==============================================================================
# Combat Feedback, Orientation, & Per-Frame Update
# ==============================================================================

func trigger_hit_flash(intensity: float = 1.0) -> void:
	_hit_flash = clampf(intensity, 0.0, 1.0)
	_apply_hit_flash_param(_hit_flash)


func _apply_hit_flash_param(val: float) -> void:
	for mi in _mesh_instances:
		if not is_instance_valid(mi):
			continue
		if mi.material_override is ShaderMaterial:
			(mi.material_override as ShaderMaterial).set_shader_parameter(&"hit_flash", val)
		elif mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var mat: Material = mi.get_active_material(s)
				if mat is ShaderMaterial:
					(mat as ShaderMaterial).set_shader_parameter(&"hit_flash", val)
				elif mat is StandardMaterial3D:
					var sm: StandardMaterial3D = mat as StandardMaterial3D
					if val > 0.01:
						sm.emission_enabled = true
						sm.emission = Color(1.0, 0.35, 0.22)
						sm.emission_energy_multiplier = val * 1.1
					elif sm.emission == Color(1.0, 0.35, 0.22):
						sm.emission_energy_multiplier = 0.0


func apply_knockback(from_pos: Vector3, impulse: float = 4.2) -> void:
	if actor_type == TYPE_STONE or actor_type == TYPE_NPC or is_dead:
		return
	if not is_pc and MobDB:
		var m: Dictionary = MobDB.get_mob(race)
		if int(m.get("rank", 0)) >= MobDB.MobRank.BOSS:
			return
	if is_moving_remote and not is_main:
		return
	var push_dir: Vector3 = global_position - from_pos
	push_dir.y = 0.0
	if push_dir.length_squared() < 1e-4:
		push_dir = -get_forward_dir()
	knockback.set_knockback(push_dir, impulse, 11.0)

func set_targeted(active: bool) -> void:
	if active and not is_instance_valid(_target_ring):
		_build_target_ring()
	if is_instance_valid(_target_ring):
		_target_ring.visible = active
		if active:
			_update_target_ring_conformance()

func set_yaw_degrees(deg: float, instant: bool = false) -> void:
	target_yaw = deg_to_rad(deg)
	if instant:
		current_yaw = target_yaw
		if is_instance_valid(_visual_root):
			_visual_root.rotation.y = current_yaw


func face_world_pos(world_target: Vector3, instant: bool = false) -> void:
	var dx: float = world_target.x - global_position.x
	var dz: float = world_target.z - global_position.z
	if dx * dx + dz * dz < 1e-5:
		return
	target_yaw = atan2(dx, dz)
	if instant:
		current_yaw = target_yaw
		if is_instance_valid(_visual_root):
			_visual_root.rotation.y = current_yaw


func get_forward_dir() -> Vector3:
	return Vector3(sin(current_yaw), 0.0, cos(current_yaw)).normalized()


func get_move_speed_mps() -> float:
	var base: float = 5.4 * (float(move_speed) / 100.0)
	if mount_vnum > 0:
		base *= 1.42
	var mult: float = maxf(0.1, dash_speed_mult)
	base *= mult
	return clampf(base, 1.8, 16.0 * maxf(1.0, mult))


func get_attack_cooldown() -> float:
	if anim_state == AnimState.ATTACK and bool(_current_motion_data.get("has_msa", false)):
		var spd: float = clampf(float(attack_speed) / 100.0, 0.8, 2.4)
		var next_t: float = float(_current_motion_data.get("next_combo_time", 0.0))
		var end_t: float = float(_current_motion_data.get("combo_input_end_time", 0.0))
		var dur: float = float(_current_motion_data.get("duration", 0.0))
		if next_t > 0.05 and (end_t <= 0.0 or next_t <= end_t + 0.05):
			return clampf(next_t / spd, 0.18, 1.5)
		if dur > 0.05:
			return clampf((dur * 0.72) / spd, 0.22, 1.5)
	return clampf(0.58 * (100.0 / maxf(40.0, float(attack_speed))), 0.22, 1.2)


func get_head_world_pos() -> Vector3:
	var mount_h: float = 0.82 if mount_vnum > 0 else 0.0
	return global_position + Vector3(0.0, visual_height * _current_scale + mount_h + 0.35, 0.0)


func start_remote_move(dst_pos: Vector3, rot_deg: float, duration_ms: int) -> void:
	_remote_start_pos = global_position
	_remote_dst_pos = dst_pos
	_remote_elapsed = 0.0
	var dist: float = Vector2(dst_pos.x - global_position.x, dst_pos.z - global_position.z).length()
	if duration_ms > 0:
		_remote_duration = maxf(0.05, float(duration_ms) * 0.001)
	else:
		_remote_duration = maxf(0.1, dist / maxf(1.5, get_move_speed_mps()))
	if dist > 0.08:
		face_world_pos(dst_pos, false)
		is_moving_remote = true
		if not is_dead and anim_state != AnimState.ATTACK and anim_state != AnimState.SKILL:
			set_anim_state(AnimState.RUN if dist > 1.8 else AnimState.WALK)
	else:
		set_yaw_degrees(rot_deg, false)
		is_moving_remote = false
		if not is_dead and (anim_state == AnimState.WALK or anim_state == AnimState.RUN):
			set_anim_state(AnimState.WAIT)


func tick_actor(delta: float, collision_world: CollisionWorld) -> void:
	_proc_time += delta
	_motion_elapsed += delta
	if collision_world != null:
		if _collision_world != collision_world:
			_collision_world = collision_world
			_target_ring_dirty = true
	# Authentic Metin2 constant-angular-velocity turning (InstanceBaseMovement.cpp:131-143)
	var diff: float = wrapf(target_yaw - current_yaw, -PI, PI)
	var max_rot_rad: float = deg_to_rad(1500.0 if mount_vnum > 0 else 1200.0)
	var rot_spd: float = max_rot_rad * (5.0 / 12.0) if absf(diff) <= deg_to_rad(45.0) else max_rot_rad
	var step: float = rot_spd * delta
	if absf(diff) <= step:
		current_yaw = target_yaw
	else:
		current_yaw = wrapf(current_yaw + signf(diff) * step, -PI, PI)
	if is_instance_valid(_visual_root):
		_visual_root.rotation.y = current_yaw

	# Keep sash bone proxy synced to animated Spine2 pose
	_sync_sash_pose()

	# Scroll target ring UV highlight and keep vertices conformed to terrain slope
	if is_instance_valid(_target_ring) and _target_ring.visible:
		if _target_ring_mat != null:
			_target_ring_mat.uv1_offset.x = fmod(_target_ring_mat.uv1_offset.x + delta * 0.28, 1.0)
		var cur_p: Vector3 = global_position if is_inside_tree() else position
		if _target_ring_dirty or is_nan(_target_ring_last_pos.x) or cur_p.distance_squared_to(_target_ring_last_pos) > 0.0025:
			_update_target_ring_conformance()
	# Decay hit-flash shader uniform
	if _hit_flash > 0.0:
		_hit_flash = maxf(0.0, _hit_flash - delta * 4.5)
		_apply_hit_flash_param(_hit_flash)

	# Attack-lock timer
	if _attack_lock_timer > 0.0:
		_attack_lock_timer = maxf(0.0, _attack_lock_timer - delta)
	if is_dead:
		_attack_lock_timer = 0.0
		_lunge_timer = 0.0

	# Forward attack lunge with collision resolution
	if _lunge_timer > 0.0 and not is_dead:
		var cur_lunge_pos: Vector3 = global_position if is_inside_tree() else position
		var frac: float = clampf(_lunge_timer / maxf(0.02, _lunge_duration), 0.0, 1.0)
		var desired: Vector3 = cur_lunge_pos + _lunge_vel * frac * delta
		var next_lunge_pos: Vector3 = collision_world.resolve_movement(cur_lunge_pos, desired, collision_radius) if collision_world != null else desired
		if is_inside_tree():
			global_position = next_lunge_pos
		else:
			position = next_lunge_pos
		_lunge_timer = maxf(0.0, _lunge_timer - delta)
		if _lunge_timer <= 0.0:
			_lunge_vel = Vector3.ZERO

	# Knockback physics slide
	if knockback.is_moving():
		var cur_kb_pos: Vector3 = global_position if is_inside_tree() else position
		var next_kb_pos: Vector3 = knockback.update(delta, cur_kb_pos, collision_world, collision_radius)
		if is_inside_tree():
			global_position = next_kb_pos
		else:
			position = next_kb_pos

	# Remote movement interpolation (for NPCs, Mobs, and remote PCs)
	if is_moving_remote and not is_main and not is_dead:
		_remote_elapsed += delta
		var t: float = clampf(_remote_elapsed / maxf(0.05, _remote_duration), 0.0, 1.0)
		var next_p: Vector3 = _remote_start_pos.lerp(_remote_dst_pos, t)
		var cur_rm_y: float = global_position.y if is_inside_tree() else position.y
		if collision_world != null:
			next_p.y = collision_world.get_ground_height(next_p.x, next_p.z, cur_rm_y)
		if is_inside_tree():
			global_position = next_p
		else:
			position = next_p
		if t >= 1.0:
			is_moving_remote = false
			if anim_state == AnimState.WALK or anim_state == AnimState.RUN:
				set_anim_state(AnimState.WAIT)

	# Dispatch timed .msa MotionEventData entries as playback crosses each StartingTime
	_tick_motion_events()

	# Return one-shot animations to WAIT when finished
	if _action_timer > 0.0:
		_action_timer -= delta
		if _action_timer <= 0.0 and not is_dead:
			if anim_state == AnimState.ATTACK or anim_state == AnimState.SKILL or anim_state == AnimState.DAMAGE or anim_state == AnimState.EMOTION:
				set_anim_state(AnimState.RUN if is_moving_remote else AnimState.WAIT)
	# Subtle procedural motion when no skeletal GR2 animation is active
	if is_instance_valid(_model_root) and (_anim_player == null or not _anim_player.is_playing()):
		_tick_procedural_motion()

	# Smooth vertical visual grounding for terrain/stair micro-steps
	var cur_ground_y: float = global_position.y if is_inside_tree() else position.y
	if is_nan(_prev_ground_y):
		_prev_ground_y = cur_ground_y
	else:
		var dy: float = cur_ground_y - _prev_ground_y
		_prev_ground_y = cur_ground_y
		if absf(dy) > 0.001:
			if absf(dy) < 1.2:
				_smooth_visual_y_offset = clampf(_smooth_visual_y_offset - dy, -1.2, 1.2)
			else:
				_smooth_visual_y_offset = 0.0
	if absf(_smooth_visual_y_offset) > 0.0005:
		_smooth_visual_y_offset *= exp(-22.0 * delta)
		if absf(_smooth_visual_y_offset) <= 0.0005:
			_smooth_visual_y_offset = 0.0
	if is_instance_valid(_visual_root):
		_visual_root.position.y = _smooth_visual_y_offset


func _tick_procedural_motion() -> void:
	if is_dead:
		_model_root.rotation.x = lerpf(_model_root.rotation.x, deg_to_rad(-82.0), 0.14)
		_model_root.position.y = lerpf(_model_root.position.y, 0.25, 0.14)
		return
	_model_root.rotation.x = lerpf(_model_root.rotation.x, 0.0, 0.18)
	if actor_type == TYPE_STONE:
		_model_root.position.y = sin(_proc_time * 2.1) * 0.05
		return
	match anim_state:
		AnimState.RUN, AnimState.WALK:
			var freq: float = 11.0 if anim_state == AnimState.RUN else 7.0
			_model_root.position.y = absf(sin(_proc_time * freq)) * 0.08
		AnimState.ATTACK, AnimState.SKILL:
			_model_root.position.y = 0.05
			_model_root.rotation.x = deg_to_rad(14.0) * sin(_action_timer * 14.0)
		_:
			_model_root.position.y = sin(_proc_time * 2.6) * 0.02


# ==============================================================================
# Clean Proportionate Stylized Fallbacks (Guarantees Zero Invisible Entities)
# ==============================================================================

func _build_stylized_fallback_model() -> Node3D:
	var root := Node3D.new()
	root.name = "FallbackActorModel"

	if actor_type == TYPE_STONE:
		visual_height = 2.4
		var crystal := MeshInstance3D.new()
		var prism := CylinderMesh.new()
		prism.top_radius = 0.45
		prism.bottom_radius = 0.92
		prism.height = 2.2
		prism.radial_segments = 6
		crystal.mesh = prism
		crystal.position = Vector3(0.0, 1.1, 0.0)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.28, 0.14, 0.36)
		mat.emission_enabled = true
		mat.emission = Color(0.75, 0.28, 0.95)
		mat.emission_energy_multiplier = 0.75
		crystal.material_override = mat
		root.add_child(crystal)
		_mesh_instances.append(crystal)
		return root

	if actor_type == TYPE_MONSTER and not is_pc:
		visual_height = 1.45
		var body := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(0.72, 0.62, 1.25)
		body.mesh = box
		body.position = Vector3(0.0, 0.65, 0.0)
		var bmat := StandardMaterial3D.new()
		bmat.albedo_color = Color(0.54, 0.34, 0.24)
		body.material_override = bmat
		root.add_child(body)
		_mesh_instances.append(body)

		var head := MeshInstance3D.new()
		var sph := SphereMesh.new()
		sph.radius = 0.30
		sph.height = 0.54
		head.mesh = sph
		head.position = Vector3(0.0, 0.92, 0.65)
		head.material_override = bmat
		root.add_child(head)
		_mesh_instances.append(head)
		return root

	# Humanoid silhouette for PC or NPC
	visual_height = 1.92
	var primary_col := Color(0.26, 0.36, 0.58)
	if actor_type == TYPE_NPC:
		primary_col = Color(0.32, 0.56, 0.36)
	elif is_pc:
		var job_cols: Array[Color] = [
			Color(0.58, 0.22, 0.18), # Warrior crimson/steel
			Color(0.22, 0.44, 0.52), # Assassin teal
			Color(0.38, 0.20, 0.52), # Sura violet
			Color(0.62, 0.52, 0.24), # Shaman gold
		]
		var job_idx: int = PlayerState.race_to_job(race) if PlayerState else 0
		primary_col = job_cols[clampi(job_idx, 0, 3)]

	var torso := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.28
	cap.height = 1.25
	torso.mesh = cap
	torso.position = Vector3(0.0, 0.96, 0.0)
	var tmat := StandardMaterial3D.new()
	tmat.albedo_color = primary_col
	tmat.roughness = 0.62
	torso.material_override = tmat
	root.add_child(torso)
	_mesh_instances.append(torso)

	var head := MeshInstance3D.new()
	var hsph := SphereMesh.new()
	hsph.radius = 0.20
	hsph.height = 0.40
	head.mesh = hsph
	head.position = Vector3(0.0, 1.72, 0.0)
	var hmat := StandardMaterial3D.new()
	hmat.albedo_color = Color(0.88, 0.74, 0.62)
	head.material_override = hmat
	root.add_child(head)
	_mesh_instances.append(head)
	return root


func _build_fallback_weapon_mesh(spec: float) -> MeshInstance3D:
	var blade := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.07, 1.18, 0.14)
	blade.mesh = box
	blade.position = Vector3(0.0, 0.48, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.82, 0.86, 0.92)
	mat.metallic = clampf(0.45 + spec * 0.4, 0.45, 0.95)
	mat.roughness = 0.28
	if spec > 0.35:
		mat.emission_enabled = true
		mat.emission = Color(0.75, 0.85, 1.0)
		mat.emission_energy_multiplier = spec * 0.55
	blade.material_override = mat
	return blade


func _build_fallback_horse() -> Node3D:
	var root := Node3D.new()
	root.name = "FallbackHorse"
	var body := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.75, 0.72, 1.85)
	body.mesh = box
	body.position = Vector3(0.0, 1.05, 0.0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.42, 0.28, 0.18)
	body.material_override = mat
	root.add_child(body)

	var neck := MeshInstance3D.new()
	var nbox := BoxMesh.new()
	nbox.size = Vector3(0.36, 0.72, 0.44)
	neck.mesh = nbox
	neck.position = Vector3(0.0, 1.48, 0.86)
	neck.rotation_degrees = Vector3(24.0, 0.0, 0.0)
	neck.material_override = mat
	root.add_child(neck)
	return root


static func _compute_item_specular(vnum: int) -> float:
	if vnum <= 0:
		return 0.0
	var plus_lvl: int = vnum % 10
	if plus_lvl >= 9:
		return 0.95
	if plus_lvl == 8:
		return 0.65
	if plus_lvl == 7:
		return 0.40
	return 0.0
