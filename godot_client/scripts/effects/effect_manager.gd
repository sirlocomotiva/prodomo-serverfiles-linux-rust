class_name EffectManager
extends Node3D
## Port of EffectLib (CEffectManager, CEffectData, CParticleSystemData, CEffectMeshScript, CLightData)
## + CFlyingInstance projectiles + floating 3D combat damage popups + high-impact Metin2 skill/combat VFX.

const DAMAGE_NORMAL: int = 1 << 0
const DAMAGE_POISON: int = 1 << 1
const DAMAGE_DODGE: int = 1 << 2
const DAMAGE_BLOCK: int = 1 << 3
const DAMAGE_PENETRATE: int = 1 << 4
const DAMAGE_CRITICAL: int = 1 << 5

var _mse_cache: Dictionary = {} # norm_path -> Dictionary (parsed mse spec)
var _mde_cache: Dictionary = {} # norm_path -> Dictionary (VFS.load_mde result)
var _msf_cache: Dictionary = {} # norm_path -> Dictionary (parsed msf spec)
var _active_projectiles: Array[Dictionary] = []
var _active_mde_anims: Array[Dictionary] = []
var _active_popups: Array[Dictionary] = []
var _active_timed: Array[Dictionary] = []
var _scheduled_spawns: Array[Dictionary] = []
var _soft_particle_tex: ImageTexture = null
var _ring_glow_tex: ImageTexture = null
var _beam_glow_tex: ImageTexture = null
var _slash_glow_tex: ImageTexture = null
var _fallback_race_mgr: RaceManager = null
var _black_bg_cache: Dictionary = {} # int (RID id) -> bool


func _ready() -> void:
	_ensure_procedural_textures()


func _ensure_procedural_textures() -> void:
	if _soft_particle_tex == null:
		_soft_particle_tex = _build_radial_glow_texture(64)
	if _ring_glow_tex == null:
		_ring_glow_tex = _build_ring_glow_texture(64)
	if _beam_glow_tex == null:
		_beam_glow_tex = _build_beam_glow_texture(64)
	if _slash_glow_tex == null:
		_slash_glow_tex = _build_slash_glow_texture(64)


func _process(delta: float) -> void:
	_tick_scheduled_spawns(delta)
	_tick_projectiles(delta)
	_tick_mde_anims(delta)
	_tick_popups(delta)
	_tick_timed_effects(delta)


func clear_all() -> void:
	_scheduled_spawns.clear()

	for p in _active_projectiles:
		var n: Node = p.get("node", null)
		if is_instance_valid(n):
			n.queue_free()
	_active_projectiles.clear()

	for m in _active_mde_anims:
		var n: Node = m.get("node", null)
		if is_instance_valid(n):
			n.queue_free()
	_active_mde_anims.clear()

	for pop in _active_popups:
		var n: Node = pop.get("node", null)
		if is_instance_valid(n):
			n.queue_free()
	_active_popups.clear()

	for t in _active_timed:
		var n: Node = t.get("node", null)
		if is_instance_valid(n):
			n.queue_free()
	_active_timed.clear()

# ==============================================================================
# 1. Floating 3D Damage Popups
# ==============================================================================

static func _get_autoload(node_name: StringName) -> Node:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null(NodePath(node_name))


static func _vfs_file_exists(path: String) -> bool:
	var vfs: Node = _get_autoload(&"VFS")
	return vfs != null and bool(vfs.call(&"file_exists", path))


static func _norm_asset_path(path: String) -> String:
	var ac: Node = _get_autoload(&"AssetCache")
	if ac != null and ac.has_method(&"norm_path"):
		return str(ac.call(&"norm_path", path))
	return path.strip_edges().replace("\\", "/").to_lower()


func spawn_damage_popup(world_pos: Vector3, damage: int, flag: int, is_player_damage: bool) -> void:
	var gs: Node = _get_autoload(&"GameSettings")
	if gs != null and not bool(gs.get(&"show_damage_flag")):
		return
	var lbl := Label3D.new()
	lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lbl.no_depth_test = true
	lbl.shaded = false
	lbl.double_sided = true
	lbl.pixel_size = 0.0085
	lbl.outline_size = 12
	lbl.outline_modulate = Color(0.06, 0.04, 0.03, 0.95)
	lbl.font_size = 46

	var is_miss: bool = (flag & DAMAGE_DODGE) != 0
	var is_block: bool = (flag & DAMAGE_BLOCK) != 0
	var is_crit: bool = (flag & DAMAGE_CRITICAL) != 0
	var is_pierce: bool = (flag & DAMAGE_PENETRATE) != 0
	var is_poison: bool = (flag & DAMAGE_POISON) != 0

	var base_scale: float = 1.0
	var text_str: String = str(damage)
	var col := Color(1.0, 0.94, 0.55, 1.0)

	if is_miss or (damage <= 0 and not is_block):
		text_str = "MISS"
		col = Color(0.76, 0.80, 0.86, 1.0)
		lbl.font_size = 38
	elif is_block:
		text_str = "BLOCK"
		col = Color(0.72, 0.78, 0.88, 1.0)
		lbl.font_size = 38
	elif is_crit:
		text_str = "%d CRIT!" % damage
		col = Color(1.0, 0.64, 0.12, 1.0)
		lbl.font_size = 60
		base_scale = 1.38
	elif is_pierce:
		text_str = "%d PIERCE" % damage
		col = Color(0.28, 0.92, 1.0, 1.0)
		lbl.font_size = 54
		base_scale = 1.22
	elif is_poison:
		text_str = "%d" % damage
		col = Color(0.32, 0.92, 0.36, 1.0)
		lbl.font_size = 44
	elif is_player_damage:
		text_str = "%d" % damage
		col = Color(1.0, 0.92, 0.42, 1.0)
		lbl.font_size = 48
	else:
		text_str = "-%d" % damage
		col = Color(1.0, 0.36, 0.32, 1.0)
		lbl.font_size = 44

	lbl.text = text_str
	lbl.modulate = col
	add_child(lbl)

	var jitter := Vector3(randf_range(-0.42, 0.42), randf_range(0.05, 0.28), randf_range(-0.42, 0.42))
	var start_p: Vector3 = world_pos + Vector3(0.0, 1.55, 0.0) + jitter
	lbl.global_position = start_p
	lbl.scale = Vector3.ONE * (base_scale * 1.35)

	_active_popups.append({
		"node": lbl,
		"start_pos": start_p,
		"base_color": col,
		"base_scale": base_scale,
		"elapsed": 0.0,
		"duration": 0.92,
		"rise": 1.65 if is_crit else 1.35,
	})


func _tick_popups(delta: float) -> void:
	for i in range(_active_popups.size() - 1, -1, -1):
		var pop: Dictionary = _active_popups[i]
		var lbl: Label3D = pop["node"]
		if not is_instance_valid(lbl):
			_active_popups.remove_at(i)
			continue
		var elapsed: float = float(pop["elapsed"]) + delta
		pop["elapsed"] = elapsed
		var dur: float = float(pop["duration"])
		var t: float = clampf(elapsed / dur, 0.0, 1.0)

		# Smooth ease-out rise
		var ease_t: float = 1.0 - pow(1.0 - t, 3.0)
		var start_p: Vector3 = pop["start_pos"]
		lbl.global_position = start_p + Vector3(0.0, float(pop["rise"]) * ease_t, 0.0)

		# Crisp impact pop-in during first 15%, then hold
		var bs: float = float(pop["base_scale"])
		var sc: float = lerpf(bs * 1.45, bs, clampf(t / 0.16, 0.0, 1.0))
		lbl.scale = Vector3.ONE * sc

		# Fade out over final 40%
		var alpha: float = 1.0
		if t > 0.58:
			alpha = clampf(1.0 - (t - 0.58) / 0.42, 0.0, 1.0)
		var bc: Color = pop["base_color"]
		lbl.modulate = Color(bc.r, bc.g, bc.b, alpha)
		lbl.outline_modulate = Color(0.06, 0.04, 0.03, alpha * 0.95)

		if elapsed >= dur:
			lbl.queue_free()
			_active_popups.remove_at(i)


# ==============================================================================
# 2. Homing / Arc Projectiles (Port of CFlyingInstance)
# ==============================================================================

## Parses a Metin2 .msf (CFlyingData) script via CFlyingManager/TextFileLoader.
static func parse_msf_text(text: String) -> Dictionary:
	return CFlyingManager.parse_msf_text(text)


func load_msf_data(msf_path: String) -> Dictionary:
	var norm: String = _norm_asset_path(msf_path)
	if norm.is_empty():
		return {}
	if _msf_cache.has(norm):
		return _msf_cache[norm]
	var vfs: Node = _get_autoload(&"VFS")
	var txt: String = str(vfs.call(&"read_text", norm)) if vfs != null else ""
	if txt.is_empty():
		_msf_cache[norm] = {}
		return {}
	var parsed: Dictionary = parse_msf_text(txt)
	_msf_cache[norm] = parsed
	return parsed

func spawn_projectile_from_msf(msf_path: String, start_pos: Vector3, target_pos: Vector3,
		on_hit: Callable = Callable(), target_node: Node3D = null,
		color: Color = Color(1.0, 0.85, 0.35, 1.0)) -> Node3D:
	var msf: Dictionary = load_msf_data(msf_path)
	return spawn_projectile_with_msf_data(msf, start_pos, target_pos, on_hit, target_node, color)


func spawn_projectile_with_msf_data(msf: Dictionary, start_pos: Vector3, target_pos: Vector3,
		on_hit: Callable = Callable(), target_node: Node3D = null,
		color: Color = Color(1.0, 0.85, 0.35, 1.0)) -> Node3D:
	var raw_speed: float = float(msf.get("init_speed", 18.0))
	var speed_mps: float = raw_speed * 0.01 if raw_speed > 60.0 else raw_speed
	if speed_mps <= 0.1:
		speed_mps = 18.0
	var grav: float = float(msf.get("gravity", 0.0))
	var arc_h: float = 0.55 if absf(grav) < 1e-4 else clampf(absf(grav) * 0.005, 0.15, 3.5)
	var root: Node3D = spawn_projectile(start_pos, target_pos, color, speed_mps, on_hit, target_node, arc_h)
	if not _active_projectiles.is_empty():
		var proj: Dictionary = _active_projectiles[_active_projectiles.size() - 1]
		proj["homing_flag"] = bool(msf.get("homing_flag", false))
		proj["homing_start_time"] = float(msf.get("homing_start_time", 0.0))
		proj["homing_max_angle"] = float(msf.get("homing_max_angle", 3.0))
		proj["gravity"] = grav
		proj["piercing_size"] = int(msf.get("piercing_size", 0))
		proj["bomb_range"] = float(msf.get("bomb_range", 10.0))
		proj["bomb_effect_file_name"] = str(msf.get("bomb_effect_file_name", ""))
		proj["fly_effect_file_name"] = str(msf.get("fly_effect_file_name", ""))
		proj["trail_type"] = int(msf.get("trail_type", 0))
		var fly_eff: String = str(proj["fly_effect_file_name"])
		if not fly_eff.is_empty() and root != null and _vfs_file_exists(fly_eff):
			spawn_attached_mse_loop(fly_eff, root)
	return root


func spawn_projectile(start_pos: Vector3, target_pos: Vector3, color: Color, speed: float = 18.0,
		on_hit: Callable = Callable(), target_node: Node3D = null, arc_height: float = 0.55) -> Node3D:
	var root := Node3D.new()
	root.name = "FlyingProjectile"
	add_child(root)
	root.global_position = start_pos

	_ensure_procedural_textures()

	# Glowing outer soft-billboard halo (zero solid spheres)
	var outer := MeshInstance3D.new()
	var oquad := QuadMesh.new()
	oquad.size = Vector2(0.72, 0.72)
	outer.mesh = oquad
	var mat := _make_additive_mat(Color(color.r, color.g, color.b, 0.9), _soft_particle_tex)
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	outer.material_override = mat
	root.add_child(outer)

	# White-hot inner soft-glow core
	var inner := MeshInstance3D.new()
	var iquad := QuadMesh.new()
	iquad.size = Vector2(0.32, 0.32)
	inner.mesh = iquad
	var imat := _make_additive_mat(Color(1.0, 0.98, 0.92, 1.0), _soft_particle_tex)
	imat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	inner.material_override = imat
	root.add_child(inner)

	# Glowing particle trail
	var trail := _make_particles(24, 0.32, color, 0.24, 0.6, true)
	trail.local_coords = false
	trail.one_shot = false
	root.add_child(trail)

	# Dynamic glow light
	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 2.4
	light.omni_range = 6.0
	root.add_child(light)

	var dist: float = maxf(0.1, start_pos.distance_to(target_pos))
	var travel_time: float = clampf(dist / maxf(2.0, speed), 0.12, 3.0)

	_active_projectiles.append({
		"node": root,
		"start_pos": start_pos,
		"target_pos": target_pos,
		"target_node": target_node,
		"color": color,
		"speed": maxf(2.0, speed),
		"arc_height": arc_height,
		"elapsed": 0.0,
		"duration": travel_time,
		"on_hit": on_hit,
		"homing_flag": true,
		"homing_start_time": 0.0,
		"bomb_effect_file_name": "",
	})
	return root


func _tick_projectiles(delta: float) -> void:
	for i in range(_active_projectiles.size() - 1, -1, -1):
		var proj: Dictionary = _active_projectiles[i]
		var node: Node3D = proj["node"]
		if not is_instance_valid(node):
			_active_projectiles.remove_at(i)
			continue

		var elapsed: float = float(proj["elapsed"]) + delta
		proj["elapsed"] = elapsed

		var target_node: Variant = proj["target_node"]
		var end_pos: Vector3 = proj["target_pos"]
		var allow_homing: bool = bool(proj.get("homing_flag", true)) and elapsed >= float(proj.get("homing_start_time", 0.0))
		if allow_homing and target_node is Node3D and is_instance_valid(target_node):
			end_pos = (target_node as Node3D).global_position + Vector3(0.0, 1.15, 0.0)
			proj["target_pos"] = end_pos

		var dur: float = float(proj["duration"])
		var t: float = clampf(elapsed / dur, 0.0, 1.0)
		var start_p: Vector3 = proj["start_pos"]
		var arc: float = sin(t * PI) * float(proj["arc_height"])
		var pos: Vector3 = start_p.lerp(end_pos, t) + Vector3(0.0, arc, 0.0)
		node.global_position = pos

		if t >= 1.0:
			var cb: Callable = proj["on_hit"]
			if cb.is_valid():
				cb.call()
			var c: Color = proj["color"]
			_spawn_impact_burst(end_pos, c, 0.85)
			var bomb_eff: String = str(proj.get("bomb_effect_file_name", ""))
			if not bomb_eff.is_empty():
				spawn_mse_effect(bomb_eff, end_pos)
			node.queue_free()
			_active_projectiles.remove_at(i)

# ==============================================================================
# 3. Real Metin2 .mse Script & .mde Effect Mesh Player
# ==============================================================================

func spawn_mse_effect(mse_path: String, world_pos: Vector3, duration: float = 1.8,
		attach_to: Node3D = null, rot_rad: float = 0.0, local_offset: Vector3 = Vector3.ZERO,
		effect_scale: Variant = 1.0) -> Node3D:
	_ensure_procedural_textures()
	var norm: String = _norm_asset_path(mse_path)
	if norm.is_empty():
		return null

	var spec: Dictionary = _get_or_parse_mse(norm)
	if spec.is_empty():
		return null

	var m_scale := Vector3.ONE
	var p_scale: float = 1.0
	if effect_scale is Vector3:
		var sv: Vector3 = effect_scale as Vector3
		m_scale = Vector3(clampf(sv.x, 0.05, 10.0), clampf(sv.y, 0.05, 10.0), clampf(sv.z, 0.05, 10.0))
		p_scale = (m_scale.x + m_scale.y + m_scale.z) / 3.0
	else:
		p_scale = clampf(float(effect_scale), 0.05, 10.0)
		m_scale = Vector3(p_scale, p_scale, p_scale)

	var root := Node3D.new()
	root.name = "MseEffect_" + norm.get_file().get_basename()
	if attach_to != null and is_instance_valid(attach_to):
		attach_to.add_child(root)
		root.position = local_offset
	else:
		add_child(root)
		root.global_position = world_pos + local_offset.rotated(Vector3.UP, rot_rad)
		root.rotation.y = rot_rad

	var base_dir: String = norm.get_base_dir()
	var max_dur: float = maxf(0.4, duration)

	# 1) Particle emitters from Group Particle
	var particles_arr: Array = spec.get("particles", [])
	for pspec_v in particles_arr:
		var pspec: Dictionary = pspec_v
		var st: float = float(pspec.get("start_time", 0.0))
		var est_dur: float = float(pspec.get("lifetime", 1.0)) + float(pspec.get("cycle", 0.5))
		if st > 0.02:
			_scheduled_spawns.append({
				"kind": "mse_sub",
				"delay": st,
				"root": root,
				"sub_kind": "particle",
				"spec": pspec,
				"base_dir": base_dir,
				"p_scale": p_scale,
				"m_scale": m_scale,
			})
			max_dur = maxf(max_dur, st + est_dur)
		else:
			var pnode: CPUParticles3D = _build_mse_particle(pspec, base_dir, false, p_scale)
			if pnode != null:
				root.add_child(pnode)
				max_dur = maxf(max_dur, est_dur)

	# 2) Animated .mde effect meshes from Group Mesh
	var meshes_arr: Array = spec.get("meshes", [])
	for mspec_v in meshes_arr:
		var mspec: Dictionary = mspec_v
		var st: float = float(mspec.get("start_time", 0.0))
		if st > 0.02:
			_scheduled_spawns.append({
				"kind": "mse_sub",
				"delay": st,
				"root": root,
				"sub_kind": "mesh",
				"spec": mspec,
				"base_dir": base_dir,
				"p_scale": p_scale,
				"m_scale": m_scale,
			})
			max_dur = maxf(max_dur, st + 1.4)
		else:
			var mde_dur: float = _spawn_mse_mesh(root, mspec, base_dir, false, m_scale)
			max_dur = maxf(max_dur, mde_dur)

	# 3) Dynamic lights from Group Light
	var lights_arr: Array = spec.get("lights", [])
	for lspec_v in lights_arr:
		var lspec: Dictionary = lspec_v
		var st: float = float(lspec.get("start_time", 0.0))
		var ldur: float = float(lspec.get("duration", 1.0))
		if st > 0.02:
			_scheduled_spawns.append({
				"kind": "mse_sub",
				"delay": st,
				"root": root,
				"sub_kind": "light",
				"spec": lspec,
				"base_dir": base_dir,
			})
			max_dur = maxf(max_dur, st + ldur)
		else:
			_spawn_mse_light(root, lspec)
			max_dur = maxf(max_dur, ldur)
	# 4) Auto-linked .mss sound script (exact CEffectData::LoadScript rule)
	var header := "d:/ymir work/"
	if norm.begins_with(header):
		var rel: String = norm.substr(header.length()).get_basename()
		var mss_path: String = "sound/" + rel + ".mss"
		if _vfs_file_exists(mss_path):
			var snd: Node = _get_autoload(&"SoundMgr")
			if snd != null and snd.has_method(&"play_mss_script"):
				snd.call(&"play_mss_script", mss_path, world_pos)
	_register_timed_node(root, minf(max_dur, 6.0))
	return root


func spawn_attached_mse_loop(mse_path: String, parent_node: Node3D,
		mesh_scale: Vector3 = Vector3.ONE, particle_scale: float = 1.0) -> Node3D:
	_ensure_procedural_textures()
	if parent_node == null or not is_instance_valid(parent_node):
		return null
	var norm: String = _norm_asset_path(mse_path)
	if norm.is_empty():
		return null

	var spec: Dictionary = _get_or_parse_mse(norm)
	if spec.is_empty():
		return null

	var root := Node3D.new()
	root.name = "MseLoop_" + norm.get_file().get_basename()
	parent_node.add_child(root)

	var base_dir: String = norm.get_base_dir()
	var p_scale: float = clampf(particle_scale, 0.05, 10.0)
	var m_scale := Vector3(
		clampf(mesh_scale.x, 0.05, 10.0),
		clampf(mesh_scale.y, 0.05, 10.0),
		clampf(mesh_scale.z, 0.05, 10.0)
	)

	var spawned_any: bool = false
	for pspec_v in spec.get("particles", []):
		var pnode: CPUParticles3D = _build_mse_particle(pspec_v as Dictionary, base_dir, true, p_scale)
		if pnode != null:
			root.add_child(pnode)
			spawned_any = true

	for mspec_v in spec.get("meshes", []):
		var dur: float = _spawn_mse_mesh(root, mspec_v as Dictionary, base_dir, true, m_scale)
		if dur > 0.0:
			spawned_any = true

	for lspec_v in spec.get("lights", []):
		_spawn_mse_light(root, lspec_v as Dictionary)
		spawned_any = true

	if not spawned_any:
		root.queue_free()
		return null
	return root

func _spawn_mse_light(root: Node3D, lspec: Dictionary) -> void:
	var lnode := OmniLight3D.new()
	lnode.light_color = lspec.get("color", Color(1.0, 0.85, 0.5))
	lnode.omni_range = clampf(float(lspec.get("range", 5.0)), 1.5, 18.0)
	lnode.light_energy = 2.6
	lnode.position = lspec.get("offset", Vector3.ZERO)
	root.add_child(lnode)


func _tick_scheduled_spawns(delta: float) -> void:
	if _scheduled_spawns.is_empty():
		return
	for i in range(_scheduled_spawns.size() - 1, -1, -1):
		var item: Dictionary = _scheduled_spawns[i]
		var rem: float = float(item.get("delay", 0.0)) - delta
		if rem > 0.0:
			item["delay"] = rem
			continue
		_scheduled_spawns.remove_at(i)
		var kind: String = str(item.get("kind", ""))
		if kind == "mse_sub":
			var root_v: Variant = item.get("root", null)
			if not (root_v is Node3D) or not is_instance_valid(root_v):
				continue
			var root: Node3D = root_v as Node3D
			var sub_kind: String = str(item.get("sub_kind", ""))
			var spec: Dictionary = item.get("spec", {})
			var base_dir: String = str(item.get("base_dir", ""))
			if sub_kind == "particle":
				var ps: float = float(item.get("p_scale", 1.0))
				var pnode: CPUParticles3D = _build_mse_particle(spec, base_dir, false, ps)
				if pnode != null:
					root.add_child(pnode)
			elif sub_kind == "mesh":
				var ms: Vector3 = item.get("m_scale", Vector3.ONE)
				_spawn_mse_mesh(root, spec, base_dir, false, ms)
			elif sub_kind == "light":
				_spawn_mse_light(root, spec)
		elif kind == "mse":
			var mse_path: String = str(item.get("mse_path", ""))
			var dur: float = float(item.get("duration", 1.8))
			var rot_rad: float = float(item.get("rot_rad", 0.0))
			var local_offset: Vector3 = item.get("local_offset", Vector3.ZERO)
			var wpos: Vector3 = item.get("world_pos", Vector3.ZERO)
			var caster_v: Variant = item.get("caster", null)
			var attaching: bool = bool(item.get("attaching", false))
			var following: bool = bool(item.get("following", false))
			var is_to_target: bool = bool(item.get("is_to_target", false))
			var bone: String = str(item.get("bone", ""))
			var attach_node: Node3D = null
			if not is_to_target and attaching and following:
				if caster_v is Node3D and is_instance_valid(caster_v):
					var caster: Node3D = caster_v as Node3D
					if caster.has_method("find_or_create_effect_anchor"):
						attach_node = caster.call("find_or_create_effect_anchor", bone) as Node3D
					else:
						attach_node = caster
				else:
					continue
			elif not is_to_target and attaching and caster_v is Node3D and is_instance_valid(caster_v):
				var caster: Node3D = caster_v as Node3D
				if caster.has_method("get_bone_world_pos") and not bone.is_empty() and bone.to_lower() != "bip01 footsteps":
					wpos = caster.call("get_bone_world_pos", bone)
				else:
					wpos = caster.global_position
			spawn_mse_effect(mse_path, wpos, dur, attach_node, rot_rad, local_offset)


func _get_or_parse_mse(norm_path: String) -> Dictionary:
	if _mse_cache.has(norm_path):
		return _mse_cache[norm_path]
	var loader: TextFileLoader = TextFileLoader.load_from_vfs(norm_path)
	if loader == null:
		_mse_cache[norm_path] = {}
		return {}

	var spec: Dictionary = {
		"particles": [],
		"meshes": [],
		"lights": [],
	}
	for child in loader.root.children:
		var cname: String = child.name.to_lower()
		if cname.begins_with("particle"):
			spec["particles"].append(_parse_mse_particle_node(child))
		elif cname.begins_with("mesh"):
			spec["meshes"].append(_parse_mse_mesh_node(child))
		elif cname.begins_with("light"):
			spec["lights"].append(_parse_mse_light_node(child))

	_mse_cache[norm_path] = spec
	return spec


static func _parse_time_event_position(node: TextFileLoader.GroupNode) -> Vector3:
	if node == null:
		return Vector3.ZERO
	var pos_grp: TextFileLoader.GroupNode = node.get_child("timeeventposition")
	var toks: Array = []
	if pos_grp != null:
		var lines: Array = pos_grp.props.get("__lines__", [])
		for ln_v in lines:
			if ln_v is Array and not (ln_v as Array).is_empty():
				toks = ln_v as Array
				break
	if toks.is_empty():
		toks = node.get_tokens("timeeventposition")
	if toks.is_empty():
		return Vector3.ZERO
	var x: float = 0.0
	var y: float = 0.0
	var z: float = 0.0
	if toks.size() >= 5 and (str(toks[1]).to_lower() == "moving_type_direct" or str(toks[1]).to_lower() == "moving_type_bezier_curve"):
		x = float(toks[2])
		y = float(toks[3])
		z = float(toks[4])
	elif toks.size() >= 4:
		x = float(toks[1])
		y = float(toks[2])
		z = float(toks[3])
	elif toks.size() == 3:
		x = float(toks[0])
		y = float(toks[1])
		z = float(toks[2])
	else:
		return Vector3.ZERO
	return Vector3(x * 0.01, z * 0.01, -y * 0.01)


static func _parse_time_event_table(group: TextFileLoader.GroupNode, key: String) -> Array[Vector2]:
	var out: Array[Vector2] = []
	if group == null:
		return out
	var child: TextFileLoader.GroupNode = group.get_child(key)
	if child != null:
		var lines: Array = child.props.get("__lines__", [])
		for ln_v in lines:
			if ln_v is Array:
				var arr: Array = ln_v as Array
				if arr.size() >= 2:
					out.append(Vector2(float(arr[0]), float(arr[1])))
				elif arr.size() == 1:
					out.append(Vector2(0.0, float(arr[0])))
	if out.is_empty():
		var toks: Array = group.get_tokens(key)
		var i: int = 0
		while i + 1 < toks.size():
			out.append(Vector2(float(toks[i]), float(toks[i + 1])))
			i += 2
		if out.is_empty() and toks.size() == 1:
			out.append(Vector2(0.0, float(toks[0])))
	out.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	return out


static func _sample_time_event_table(table: Array, t: float, fallback: float) -> float:
	if table.is_empty():
		return fallback
	if table.size() == 1:
		return (table[0] as Vector2).y
	var first: Vector2 = table[0] as Vector2
	if t <= first.x:
		return first.y
	var last: Vector2 = table[table.size() - 1] as Vector2
	if t >= last.x:
		return last.y
	for i in range(table.size() - 1):
		var p0: Vector2 = table[i] as Vector2
		var p1: Vector2 = table[i + 1] as Vector2
		if t >= p0.x and t <= p1.x:
			var span: float = p1.x - p0.x
			if span <= 1e-5:
				return p1.y
			return lerpf(p0.y, p1.y, (t - p0.x) / span)
	return last.y


func _parse_mse_particle_node(node: TextFileLoader.GroupNode) -> Dictionary:
	var start_time: float = maxf(0.0, node.get_float("starttime", 0.0))
	var offset: Vector3 = _parse_time_event_position(node)
	var ep: TextFileLoader.GroupNode = node.get_child("emitterproperty")
	var pp: TextFileLoader.GroupNode = node.get_child("particleproperty")

	var max_count: int = clampi(ep.get_int("maxemissioncount", 24) if ep else 24, 4, 80)
	var cycle: float = maxf(0.1, ep.get_float("cyclelength", 0.6) if ep else 0.6)
	var loop_en: bool = ep.get_bool("cycleloopenable", false) if ep else false
	var emit_shape: int = ep.get_int("emittershape", 0) if ep else 0
	var emit_radius: float = (ep.get_float("emittingradius", 0.0) if ep else 0.0) * 0.01
	var emit_dir_m2: Vector3 = ep.get_vec3("emittingdirection", Vector3.ZERO) if ep else Vector3.ZERO
	var emit_dir := Vector3(emit_dir_m2.x, emit_dir_m2.z, -emit_dir_m2.y)
	var vel_m2: float = _first_time_event_val(ep, "timeeventemittingvelocity", 0.0)
	var attach_en: bool = pp.get_bool("attachenable", false) if pp else false
	var lifetime: float = clampf(_first_time_event_val(ep, "timeeventlifetime", 0.75), 0.15, 4.0)
	# In Metin2, TimeEventSizeX/Y are half-extents in cm -> full quad size = val * 0.01 * 2.0
	var size_x: float = clampf(_first_time_event_val(ep, "timeeventsizex", 22.5) * 0.02, 0.08, 4.5)
	var size_y: float = clampf(_first_time_event_val(ep, "timeeventsizey", 22.5) * 0.02, 0.08, 4.5)

	var billboard_type: int = pp.get_int("billboardtype", 1) if pp else 1
	var src_blend: int = pp.get_int("srcblendtype", 5) if pp else 5
	var dst_blend: int = pp.get_int("destblendtype", 2) if pp else 2 # D3DBLEND_ONE = 2 (additive)

	var tbl_r: Array[Vector2] = _parse_time_event_table(pp, "timeeventcolorred")
	var tbl_g: Array[Vector2] = _parse_time_event_table(pp, "timeeventcolorgreen")
	var tbl_b: Array[Vector2] = _parse_time_event_table(pp, "timeeventcolorblue")
	var tbl_a: Array[Vector2] = _parse_time_event_table(pp, "timeeventalpha")
	if tbl_a.is_empty():
		tbl_a = _parse_time_event_table(pp, "timeeventcoloralpha")

	var raw_times: Array[float] = [0.0, 1.0]
	var all_tables: Array[Array] = [tbl_r, tbl_g, tbl_b, tbl_a]
	for tbl in all_tables:
		for pt_v in tbl:
			var pt: Vector2 = pt_v as Vector2
			var tv: float = clampf(pt.x, 0.0, 1.0)
			var dup: bool = false
			for existing in raw_times:
				if absf(existing - tv) < 0.002:
					dup = true
					break
			if not dup:
				raw_times.append(tv)
	raw_times.sort()

	var color_stops: Array[Dictionary] = []
	for tv in raw_times:
		var cr: float = clampf(_sample_time_event_table(tbl_r, tv, 1.0), 0.0, 1.0)
		var cg: float = clampf(_sample_time_event_table(tbl_g, tv, 0.88), 0.0, 1.0)
		var cb: float = clampf(_sample_time_event_table(tbl_b, tv, 0.55), 0.0, 1.0)
		var ca_default: float = 0.9 if tv < 0.99 else 0.0
		var ca: float = clampf(_sample_time_event_table(tbl_a, tv, ca_default), 0.0, 1.0)
		color_stops.append({"t": tv, "c": Color(cr, cg, cb, ca)})

	var col0: Color = color_stops[0]["c"] if not color_stops.is_empty() else Color(1.0, 0.88, 0.55, 0.9)

	var tex_path: String = ""
	if pp != null:
		var tex_list: TextFileLoader.GroupNode = pp.get_child("texturefiles")
		if tex_list != null:
			var lines: Array = tex_list.props.get("__lines__", [])
			for ln_v in lines:
				if ln_v is Array and not (ln_v as Array).is_empty():
					tex_path = str((ln_v as Array)[0])
					break
		if tex_path.is_empty():
			tex_path = pp.get_string("texturefiles", "")

	return {
		"start_time": start_time,
		"offset": offset,
		"max_count": max_count,
		"cycle": cycle,
		"loop": loop_en,
		"emitter_shape": emit_shape,
		"attach_enable": attach_en,
		"radius": clampf(emit_radius, 0.0, 4.0),
		"dir": emit_dir.normalized() if emit_dir.length_squared() > 1e-4 else Vector3.UP,
		"speed": clampf(vel_m2 * 0.01, 0.0, 12.0),
		"lifetime": lifetime,
		"size_x": size_x,
		"size_y": size_y,
		"billboard_type": billboard_type,
		"src_blend": src_blend,
		"dst_blend": dst_blend,
		"additive": (dst_blend == 2) or (src_blend == 2),
		"color": col0,
		"color_stops": color_stops,
		"texture": tex_path,
	}


func _parse_mse_mesh_node(node: TextFileLoader.GroupNode) -> Dictionary:
	var start_time: float = maxf(0.0, node.get_float("starttime", 0.0))
	var offset: Vector3 = _parse_time_event_position(node)
	var mde_file: String = node.get_string("meshfilename", "")
	var loop_en: bool = node.get_bool("meshanimationloopenable", false)
	var frame_delay: float = clampf(node.get_float("meshanimationframedelay", 0.033), 0.01, 0.25)

	var elements: Array[Dictionary] = []
	for child in node.children:
		var cname: String = child.name.to_lower()
		if cname == "timeeventposition":
			continue
		if cname.begins_with("meshelement") or child.props.has("billboardtype") or child.props.has("colorfactor"):
			var btype: int = child.get_int("billboardtype", 0)
			var blend_en: bool = child.get_bool("blendingenable", true)
			var src_blend: int = child.get_int("blendingsrctype", 3)
			var dst_blend: int = child.get_int("blendingdesttype", 2)
			var color: Color = child.get_color("colorfactor", Color.WHITE)
			var alpha_curve: Array[Vector2] = _parse_time_event_table(child, "timeeventalpha")
			var is_add: bool = (dst_blend == 2) or (src_blend == 3) or (src_blend == 2)
			elements.append({
				"billboard_type": btype,
				"blending_enable": blend_en,
				"src_blend": src_blend,
				"dst_blend": dst_blend,
				"additive": is_add,
				"color": color,
				"alpha_curve": alpha_curve,
			})

	if elements.is_empty():
		var empty_curve: Array[Vector2] = []
		elements.append({
			"billboard_type": 0,
			"blending_enable": true,
			"src_blend": 3,
			"dst_blend": 2,
			"additive": true,
			"color": Color.WHITE,
			"alpha_curve": empty_curve,
		})

	return {
		"start_time": start_time,
		"offset": offset,
		"mesh_file": mde_file,
		"loop": loop_en,
		"frame_delay": frame_delay,
		"elements": elements,
	}


func _parse_mse_light_node(node: TextFileLoader.GroupNode) -> Dictionary:
	var start_time: float = maxf(0.0, node.get_float("starttime", 0.0))
	var offset: Vector3 = _parse_time_event_position(node)
	var dur: float = clampf(node.get_float("duration", 0.8), 0.15, 4.0)
	var diff: Color = node.get_color("diffusecolor", Color(1.0, 0.85, 0.45, 1.0))
	var amb: Color = node.get_color("ambientcolor", Color(0.5, 0.4, 0.2, 1.0))
	var col: Color = diff if (diff.r + diff.g + diff.b) > 0.05 else amb
	var max_r: float = clampf(node.get_float("maxrange", 400.0) * 0.01, 2.0, 16.0)
	return {
		"start_time": start_time,
		"offset": offset,
		"duration": dur,
		"color": col,
		"range": max_r,
	}


static func _first_time_event_val(group: TextFileLoader.GroupNode, key: String, fallback: float) -> float:
	if group == null:
		return fallback
	var child: TextFileLoader.GroupNode = group.get_child(key)
	if child != null:
		var lines: Array = child.props.get("__lines__", [])
		for ln_v in lines:
			if ln_v is Array:
				var arr: Array = ln_v as Array
				if arr.size() >= 2:
					return float(arr[1])
				elif arr.size() == 1:
					return float(arr[0])
	var toks: Array = group.get_tokens(key)
	if toks.size() >= 2:
		return float(toks[1])
	elif toks.size() == 1:
		return float(toks[0])
	return fallback


func _try_load_tex_with_ext_swap(path: String) -> Texture2D:
	if path.is_empty():
		return null
	var ac: Node = _get_autoload(&"AssetCache")
	if ac == null or not ac.has_method(&"load_texture"):
		return null
	var tex: Texture2D = ac.call(&"load_texture", path, false, true) as Texture2D
	if tex != null:
		return tex
	var low: String = path.to_lower()
	if low.ends_with(".tga"):
		return ac.call(&"load_texture", path.substr(0, path.length() - 4) + ".dds", false, true) as Texture2D
	if low.ends_with(".dds"):
		return ac.call(&"load_texture", path.substr(0, path.length() - 4) + ".tga", false, true) as Texture2D
	return null

func _load_mde_texture(diff_map: String, mde_path: String, base_dir: String) -> Texture2D:
	if diff_map.is_empty():
		return null
	var clean: String = diff_map.strip_edges().replace("\\", "/")
	var fname: String = clean.get_file()
	var mde_dir: String = mde_path.get_base_dir()
	var candidates: Array[String] = []
	if not mde_dir.is_empty():
		candidates.append(mde_dir.path_join(clean))
		if not fname.is_empty() and fname != clean:
			candidates.append(mde_dir.path_join(fname))
	if not base_dir.is_empty():
		candidates.append(base_dir.path_join(clean))
		if not fname.is_empty() and fname != clean:
			candidates.append(base_dir.path_join(fname))
	candidates.append(clean)
	for c in candidates:
		var tex: Texture2D = _try_load_tex_with_ext_swap(c)
		if tex != null:
			return tex
	return null


func _is_opaque_black_bg_texture(tex: Texture2D) -> bool:
	if tex == null or tex == _soft_particle_tex or tex == _ring_glow_tex or tex == _beam_glow_tex or tex == _slash_glow_tex:
		return false
	var key: int = tex.get_rid().get_id()
	if _black_bg_cache.has(key):
		return bool(_black_bg_cache[key])
	var img: Image = tex.get_image()
	if img == null or img.is_compressed() or img.get_width() < 4 or img.get_height() < 4:
		_black_bg_cache[key] = false
		return false
	var w: int = img.get_width() - 1
	var h: int = img.get_height() - 1
	var corners: Array[Color] = [
		img.get_pixel(0, 0),
		img.get_pixel(w, 0),
		img.get_pixel(0, h),
		img.get_pixel(w, h),
	]
	var all_opaque_black: bool = true
	for c in corners:
		if c.a <= 0.95 or maxf(c.r, maxf(c.g, c.b)) > 0.08:
			all_opaque_black = false
			break
	_black_bg_cache[key] = all_opaque_black
	return all_opaque_black


func _build_mse_particle(pspec: Dictionary, base_dir: String, force_loop: bool = false, particle_scale: float = 1.0) -> CPUParticles3D:
	_ensure_procedural_textures()
	var ps: float = maxf(0.05, particle_scale)
	var p := CPUParticles3D.new()
	p.position = (pspec.get("offset", Vector3.ZERO) as Vector3) * ps
	p.amount = int(pspec.get("max_count", 20))
	p.lifetime = float(pspec.get("lifetime", 0.75))
	p.one_shot = false if force_loop else (not bool(pspec.get("loop", false)))
	p.explosiveness = 0.35 if p.one_shot else 0.0
	var attach_en: bool = bool(pspec.get("attach_enable", false))
	var emit_shape: int = int(pspec.get("emitter_shape", 0))
	var rad: float = float(pspec.get("radius", 0.0)) * ps
	var spd: float = float(pspec.get("speed", 0.0)) * ps
	p.local_coords = attach_en or force_loop
	if emit_shape == 0 and rad <= 0.005:
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_POINT
	else:
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = maxf(0.01, rad)
	p.direction = pspec.get("dir", Vector3.UP)
	p.spread = 0.0 if spd <= 0.001 else 55.0
	p.initial_velocity_min = spd * 0.6
	p.initial_velocity_max = spd * 1.2
	p.gravity = Vector3.ZERO if (attach_en or spd <= 0.001) else Vector3(0.0, 0.5 * ps, 0.0)
	var sx: float = float(pspec.get("size_x", 0.45)) * ps
	var sy: float = float(pspec.get("size_y", 0.45)) * ps
	var btype: int = int(pspec.get("billboard_type", 1))
	if btype == 3:
		# BILLBOARD_TYPE_LIE: flat horizontal ground quad
		var plane := PlaneMesh.new()
		plane.size = Vector2(sx, sy)
		p.mesh = plane
	else:
		var quad := QuadMesh.new()
		quad.size = Vector2(sx, sy)
		p.mesh = quad
	var tex_str: String = str(pspec.get("texture", "")).replace("\\", "/")
	var tex: Texture2D = null
	if not tex_str.is_empty():
		if not tex_str.to_lower().begins_with("d:/") and not tex_str.contains("/"):
			tex = _try_load_tex_with_ext_swap(base_dir.path_join(tex_str))
		if tex == null:
			tex = _try_load_tex_with_ext_swap(base_dir.path_join(tex_str.get_file()))
		if tex == null:
			tex = _try_load_tex_with_ext_swap(tex_str)
	if tex == null:
		tex = _soft_particle_tex

	var additive: bool = bool(pspec.get("additive", true))
	if not additive and _is_opaque_black_bg_texture(tex):
		additive = true

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	if btype == 3:
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_DISABLED
	elif btype == 2:
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	else:
		mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
		mat.particles_anim_h_frames = 1
		mat.particles_anim_v_frames = 1
		mat.particles_anim_loop = false
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.albedo_texture = tex
	mat.albedo_color = Color.WHITE
	mat.vertex_color_use_as_albedo = true
	p.material_override = mat

	var grad := Gradient.new()
	var stops: Array = pspec.get("color_stops", [])
	if stops.size() >= 2:
		var offsets := PackedFloat32Array()
		var colors := PackedColorArray()
		for st_v in stops:
			var st_d: Dictionary = st_v
			offsets.append(float(st_d.get("t", 0.0)))
			colors.append(st_d.get("c", Color.WHITE) as Color)
		grad.offsets = offsets
		grad.colors = colors
	else:
		var base_c: Color = pspec.get("color", Color.WHITE)
		grad.set_color(0, Color(base_c.r, base_c.g, base_c.b, base_c.a))
		grad.set_color(1, Color(base_c.r, base_c.g, base_c.b, 0.0))
	p.color_ramp = grad
	p.emitting = true
	return p


func _spawn_mse_mesh(parent: Node3D, mspec: Dictionary, base_dir: String, force_loop: bool = false, mesh_scale: Vector3 = Vector3.ONE) -> float:
	_ensure_procedural_textures()
	var mde_rel: String = str(mspec.get("mesh_file", "")).replace("\\", "/")
	if mde_rel.is_empty():
		return 0.0
	var mde_path: String = mde_rel
	if not mde_path.to_lower().begins_with("d:/"):
		mde_path = base_dir.path_join(mde_rel)
	var norm_mde: String = _norm_asset_path(mde_path)
	if not _mde_cache.has(norm_mde):
		var vfs: Node = _get_autoload(&"VFS")
		_mde_cache[norm_mde] = vfs.call(&"load_mde", norm_mde) if vfs != null else {}
	var mde_data: Dictionary = _mde_cache[norm_mde]
	if not bool(mde_data.get("ok", false)):
		return 0.0

	var geoms: Array = mde_data.get("geoms", [])
	var frame_count: int = int(mde_data.get("frame_count", 0))
	if geoms.is_empty() or frame_count <= 0:
		return 0.0

	var frame_delay: float = float(mspec.get("frame_delay", 0.033))
	var loop_en: bool = force_loop or bool(mspec.get("loop", false))
	var offset: Vector3 = mspec.get("offset", Vector3.ZERO)
	var elements: Array = mspec.get("elements", [])

	for geom_idx in range(geoms.size()):
		var geom: Dictionary = geoms[geom_idx]
		var frames: Array = geom.get("frames", [])
		if frames.is_empty():
			continue

		var elem: Dictionary = {}
		if geom_idx < elements.size():
			elem = elements[geom_idx]
		elif not elements.is_empty():
			elem = elements[0]

		var base_col: Color = elem.get("color", Color.WHITE)
		var additive: bool = bool(elem.get("additive", true))
		var btype: int = int(elem.get("billboard_type", 0))
		var alpha_curve: Array = elem.get("alpha_curve", [])

		var frame_meshes: Array[ArrayMesh] = []
		var frame_vis: Array[float] = []
		for fr_v in frames:
			var fr: Dictionary = fr_v
			var positions: PackedVector3Array = fr.get("positions", PackedVector3Array())
			var uvs: PackedVector2Array = fr.get("uvs", PackedVector2Array())
			var indices: PackedInt32Array = fr.get("indices", PackedInt32Array())
			var am := ArrayMesh.new()
			if not positions.is_empty() and not indices.is_empty():
				var arrays: Array = []
				arrays.resize(Mesh.ARRAY_MAX)
				arrays[Mesh.ARRAY_VERTEX] = positions
				if uvs.size() == positions.size():
					arrays[Mesh.ARRAY_TEX_UV] = uvs
				arrays[Mesh.ARRAY_INDEX] = indices
				am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			frame_meshes.append(am)
			frame_vis.append(float(fr.get("visibility", 1.0)))

		var diff_map: String = str(geom.get("diffuse_map", "")).replace("\\", "/")
		var tex: Texture2D = _load_mde_texture(diff_map, norm_mde, base_dir)
		if tex == null:
			tex = _soft_particle_tex
		if not additive and _is_opaque_black_bg_texture(tex):
			additive = true

		var mi := MeshInstance3D.new()
		mi.mesh = frame_meshes[0]
		mi.position = offset * mesh_scale
		mi.scale = mesh_scale
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		if btype == 1:
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
		elif btype == 2:
			mat.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
		mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
		mat.albedo_texture = tex
		var init_alpha: float = _sample_time_event_table(alpha_curve, 0.0, 1.0)
		mat.albedo_color = Color(base_col.r, base_col.g, base_col.b, base_col.a * clampf(init_alpha * float(frame_vis[0]), 0.0, 1.0))
		mi.material_override = mat
		parent.add_child(mi)

		_active_mde_anims.append({
			"node": mi,
			"mat": mat,
			"meshes": frame_meshes,
			"vis": frame_vis,
			"alpha_curve": alpha_curve,
			"base_color": base_col,
			"frame_delay": frame_delay,
			"loop": loop_en,
			"elapsed": 0.0,
		})

	return maxf(0.4, float(frame_count) * frame_delay)


func _tick_mde_anims(delta: float) -> void:
	for i in range(_active_mde_anims.size() - 1, -1, -1):
		var item: Dictionary = _active_mde_anims[i]
		var mi: MeshInstance3D = item["node"]
		if not is_instance_valid(mi):
			_active_mde_anims.remove_at(i)
			continue
		var meshes: Array = item["meshes"]
		if meshes.is_empty():
			_active_mde_anims.remove_at(i)
			continue
		var elapsed: float = float(item["elapsed"]) + delta
		item["elapsed"] = elapsed
		var fdelay: float = maxf(0.01, float(item["frame_delay"]))
		var idx: int = int(elapsed / fdelay)
		if bool(item["loop"]):
			idx = idx % meshes.size()
		elif idx >= meshes.size():
			idx = meshes.size() - 1
		mi.mesh = meshes[idx]
		var vis_arr: Array = item["vis"]
		var v: float = clampf(float(vis_arr[idx]), 0.0, 1.0)
		var alpha_curve: Array = item.get("alpha_curve", [])
		var curve_t: float = elapsed
		if bool(item["loop"]):
			var cycle_len: float = maxf(fdelay * float(meshes.size()), 0.1)
			if not alpha_curve.is_empty():
				var last_t: float = (alpha_curve[alpha_curve.size() - 1] as Vector2).x
				if last_t > 0.05:
					cycle_len = last_t
			curve_t = fmod(elapsed, cycle_len)
		var curve_a: float = clampf(_sample_time_event_table(alpha_curve, curve_t, 1.0), 0.0, 1.0)
		var mat: StandardMaterial3D = item["mat"]
		var bc: Color = item["base_color"]
		mat.albedo_color = Color(bc.r, bc.g, bc.b, bc.a * v * curve_a)

# ==============================================================================
# 4. Built-In High-Impact Metin2 Visual Effects
# ==============================================================================

func spawn_named_effect(effect_name: String, world_pos: Vector3, rot_rad: float = 0.0,
		target_pos: Vector3 = Vector3.ZERO, attach_to: Node3D = null) -> Node3D:
	_ensure_procedural_textures()
	var key: String = effect_name.strip_edges().to_lower()
	if key.is_empty():
		return null

	# If caller passed a real VFS .mse path, play it directly
	if key.ends_with(".mse") and _vfs_file_exists(key):
		return spawn_mse_effect(key, world_pos, 1.8, attach_to, rot_rad)
	# Check skill_<vnum> mapping
	if key.begins_with("skill_"):
		var vnum: int = int(key.substr(6))
		var rid: int = int(attach_to.get("race")) if (attach_to != null and "race" in attach_to) else 0
		return spawn_skill_effect(vnum, world_pos, rot_rad, target_pos, attach_to, rid)
	# Standard Metin2 SPECIAL_EFFECT (Packet.h:2470-2505) se_<N> mapping
	if key.begins_with("se_"):
		var se_id: int = int(key.substr(3))
		return _spawn_special_effect(se_id, world_pos, rot_rad, attach_to)

	match key:
		"slash", "melee_slash", "combo_1":
			return spawn_weapon_slash(world_pos, rot_rad, 1, false)
		"combo_2":
			return spawn_weapon_slash(world_pos, rot_rad, 2, false)
		"combo_3":
			return spawn_weapon_slash(world_pos, rot_rad, 3, false)
		"combo_4":
			return spawn_weapon_slash(world_pos, rot_rad, 4, true)
		"crit", "critical", "critical_hit":
			if _vfs_file_exists("d:/ymir work/effect/hit/critical.mse"):
				return spawn_mse_effect("d:/ymir work/effect/hit/critical.mse", world_pos, 1.2, attach_to, rot_rad)
			return _spawn_crit_burst(world_pos)
		"aura", "aura_of_sword", "geomgyeong":
			return _spawn_aura_of_sword(world_pos, attach_to)
		"sword_spin", "whirlwind", "palbang":
			return _spawn_sword_spin(world_pos)
		"three_way_cut", "samyeon":
			return _spawn_three_way_cut(world_pos, rot_rad)
		"berserk", "jeongwi":
			return _spawn_buff_pillar(world_pos, Color(1.0, 0.25, 0.16), attach_to)
		"stump", "shockwave", "daejin":
			return _spawn_shockwave(world_pos, Color(1.0, 0.72, 0.25), 4.6)
		"strong_body", "cheongeun":
			return _spawn_buff_pillar(world_pos, Color(0.95, 0.78, 0.28), attach_to)
		"fire", "fire_burst", "flame":
			return _spawn_elemental_burst(world_pos, Color(1.0, 0.42, 0.10), Color(1.0, 0.85, 0.25), 3.4)
		"lightning", "lightning_burst", "thunder":
			return _spawn_lightning_strike(target_pos if target_pos != Vector3.ZERO else world_pos)
		"ice", "ice_burst", "frost":
			return _spawn_elemental_burst(world_pos, Color(0.32, 0.84, 1.0), Color(0.85, 0.98, 1.0), 3.2)
		"dark", "dark_orb", "shadow":
			return _spawn_elemental_burst(world_pos, Color(0.58, 0.20, 0.95), Color(0.92, 0.55, 1.0), 3.2)
		"heal", "buff", "blessing":
			return _spawn_buff_pillar(world_pos, Color(0.35, 1.0, 0.58), attach_to)
		"level_up", "levelup":
			if _vfs_file_exists("d:/ymir work/effect/etc/levelup_1/level_up.mse"):
				return spawn_mse_effect("d:/ymir work/effect/etc/levelup_1/level_up.mse", world_pos, 2.2, attach_to, rot_rad)
			return _spawn_level_up(world_pos, attach_to)
		"warp", "portal", "teleport":
			return _spawn_warp_portal(world_pos)
		"pickup", "loot", "sparkle":
			return _spawn_pickup_sparkle(world_pos)
		"click", "move_ring":
			return _spawn_ground_ring_pulse(world_pos, Color(0.45, 0.95, 0.55), 0.75, 0.45)
		"hit", "impact":
			return _spawn_impact_burst(world_pos, Color(1.0, 0.82, 0.45), 0.65)
		_:
			return _spawn_impact_burst(world_pos, Color(1.0, 0.88, 0.52), 0.8)


func _spawn_special_effect(se_id: int, world_pos: Vector3, rot_rad: float, attach_to: Node3D) -> Node3D:
	var mse_candidates: Array[String] = []
	match se_id:
		1: # SE_HPUP_RED
			mse_candidates = ["d:/ymir work/effect/etc/recovery/potion_red.mse"]
		2: # SE_SPUP_BLUE
			mse_candidates = ["d:/ymir work/effect/etc/recovery/potion_blue.mse"]
		3: # SE_SPEEDUP_GREEN
			mse_candidates = ["d:/ymir work/effect/etc/recovery/potion_green.mse"]
		4: # SE_DXUP_PURPLE
			mse_candidates = ["d:/ymir work/effect/etc/recovery/potion_purple.mse"]
		5: # SE_CRITICAL
			mse_candidates = ["d:/ymir work/effect/hit/critical.mse"]
		6: # SE_PENETRATE
			mse_candidates = ["d:/ymir work/effect/hit/percent_damage1.mse"]
		11, 14, 15: # SE_SUCCESS / SE_LEVELUP_*
			mse_candidates = ["d:/ymir work/effect/etc/levelup_1/level_up.mse"]
		16: # SE_PERCENT_DAMAGE1 / skillup
			mse_candidates = [
				"d:/ymir work/effect/etc/skillup/skillup_1.mse",
				"d:/ymir work/effect/hit/percent_damage1.mse",
				"d:/ymir work/effect/etc/levelup_1/level_up.mse",
			]
		17: # SE_PERCENT_DAMAGE2 / success
			mse_candidates = [
				"d:/ymir work/effect/etc/skillup/skillup_2.mse",
				"d:/ymir work/effect/hit/percent_damage2.mse",
				"d:/ymir work/effect/etc/levelup_1/level_up.mse",
			]

	for cand in mse_candidates:
		if _vfs_file_exists(cand):
			return spawn_mse_effect(cand, world_pos, 1.8, attach_to, rot_rad)
	match se_id:
		1:
			return _spawn_impact_burst(world_pos + Vector3(0.0, 1.0, 0.0), Color(1.0, 0.28, 0.24), 0.75)
		2:
			return _spawn_impact_burst(world_pos + Vector3(0.0, 1.0, 0.0), Color(0.28, 0.62, 1.0), 0.75)
		3:
			return _spawn_impact_burst(world_pos + Vector3(0.0, 1.0, 0.0), Color(0.32, 0.96, 0.45), 0.75)
		4:
			return _spawn_impact_burst(world_pos + Vector3(0.0, 1.0, 0.0), Color(0.76, 0.36, 1.0), 0.75)
		5:
			return _spawn_crit_burst(world_pos)
		6:
			return _spawn_impact_burst(world_pos + Vector3(0.0, 1.1, 0.0), Color(0.28, 0.92, 1.0), 0.65)
		11, 14, 15:
			return _spawn_level_up(world_pos, attach_to)
		16, 17:
			return _spawn_buff_pillar(world_pos, Color(1.0, 0.86, 0.34), attach_to)
		_:
			return _spawn_impact_burst(world_pos + Vector3(0.0, 1.0, 0.0), Color(1.0, 0.88, 0.52), 0.7)


func spawn_skill_effect(skill_vnum: int, caster_pos: Vector3, rot_rad: float,
		target_pos: Vector3 = Vector3.ZERO, attach_to: Node3D = null,
		race_id: int = 0, skill_grade: int = 1, race_mgr: RaceManager = null) -> Node3D:
	_ensure_procedural_textures()
	var hit_pos: Vector3 = target_pos if target_pos != Vector3.ZERO else caster_pos + Vector3(sin(rot_rad), 0.0, cos(rot_rad)) * 2.5

	# 1) Authentic Metin2 .msa -> .mse effects FIRST
	var rm: RaceManager = race_mgr
	if rm == null:
		if _fallback_race_mgr == null:
			_fallback_race_mgr = RaceManager.new()
		rm = _fallback_race_mgr

	var msa_data: Dictionary = rm.resolve_pc_skill_motion_data(race_id, skill_vnum, skill_grade)
	var msa_effects: Array = msa_data.get("effects", [])
	if not msa_effects.is_empty():
		var first_node: Node3D = null
		var spawned_any: bool = false
		var msa_dur: float = maxf(1.2, float(msa_data.get("duration", 1.4)))
		for ev_v in msa_effects:
			var ev: Dictionary = ev_v
			var efile: String = str(ev.get("effect_file", ""))
			if efile.is_empty() or not _vfs_file_exists(efile):
				continue
			var etype: int = int(ev.get("event_type", 1))
			var st: float = float(ev.get("start_time", 0.0))
			var att: bool = bool(ev.get("attaching", false))
			var bone: String = str(ev.get("bone", ""))
			var fol: bool = bool(ev.get("following", false))
			var offset: Vector3 = ev.get("offset", Vector3.ZERO)
			var is_to_target: bool = (etype == 8 or etype == 10)

			var spawn_pos: Vector3 = hit_pos if is_to_target else caster_pos
			if st > 0.02:
				_scheduled_spawns.append({
					"kind": "mse",
					"delay": st,
					"mse_path": efile,
					"world_pos": spawn_pos,
					"duration": msa_dur,
					"caster": attach_to,
					"attaching": att,
					"following": fol,
					"is_to_target": is_to_target,
					"bone": bone,
					"rot_rad": rot_rad,
					"local_offset": offset,
				})
				spawned_any = true
			else:
				var attach_node: Node3D = null
				if not is_to_target and att and fol and attach_to != null and is_instance_valid(attach_to):
					if attach_to.has_method("find_or_create_effect_anchor"):
						attach_node = attach_to.call("find_or_create_effect_anchor", bone) as Node3D
					else:
						attach_node = attach_to
				elif not is_to_target and att and attach_to != null and is_instance_valid(attach_to):
					if attach_to.has_method("get_bone_world_pos") and not bone.is_empty() and bone.to_lower() != "bip01 footsteps":
						spawn_pos = attach_to.call("get_bone_world_pos", bone)
				var spawned: Node3D = spawn_mse_effect(efile, spawn_pos, msa_dur, attach_node, rot_rad, offset)
				if spawned != null:
					spawned_any = true
					if first_node == null:
						first_node = spawned
		if spawned_any:
			if first_node != null:
				return first_node
			var marker := Node3D.new()
			marker.name = "ScheduledSkillMse_%d" % skill_vnum
			add_child(marker)
			marker.global_position = caster_pos
			_register_timed_node(marker, msa_dur)
			return marker

	# 2) Direct .mse probe in <pc_folder>/effect/<stem>.mse (with grade suffixes)
	var stem: String = str(RaceManager.SKILL_ANIM_FILES.get(skill_vnum, "")).get_basename()
	if not stem.is_empty():
		var folder: String = rm.get_pc_folder(race_id)
		var effect_dirs: Array[String] = [folder + "effect/"]
		if folder.contains("/pc2/"):
			effect_dirs.append(folder.replace("/pc2/", "/pc/") + "effect/")
		var grade: int = clampi(skill_grade, 1, 4)
		for edir in effect_dirs:
			for g in range(grade, 1, -1):
				var mse_g: String = "%s%s_%d.mse" % [edir, stem, g]
				if _vfs_file_exists(mse_g):
					return spawn_mse_effect(mse_g, caster_pos, 1.8, attach_to, rot_rad)
			var mse_base: String = "%s%s.mse" % [edir, stem]
			if _vfs_file_exists(mse_base):
				return spawn_mse_effect(mse_base, caster_pos, 1.8, attach_to, rot_rad)
	# 3) Soft-textured procedural fallback ONLY when no .mse exists in VFS
	match skill_vnum:
		1: # Three-Way Cut
			return _spawn_three_way_cut(caster_pos, rot_rad)
		2: # Sword Spin
			return _spawn_sword_spin(caster_pos)
		3: # Berserk
			return _spawn_buff_pillar(caster_pos, Color(1.0, 0.28, 0.14), attach_to)
		4: # Aura of the Sword
			return _spawn_aura_of_sword(caster_pos, attach_to)
		5, 6, 16, 17, 20, 21: # Warrior strikes / Dash / Spirit Strike
			return _spawn_shockwave(hit_pos, Color(1.0, 0.58, 0.18), 3.8)
		18: # Stump
			return _spawn_shockwave(caster_pos, Color(1.0, 0.72, 0.22), 5.0)
		19: # Strong Body
			return _spawn_buff_pillar(caster_pos, Color(1.0, 0.82, 0.30), attach_to)
		31, 32, 33, 36: # Assassin Blade skills
			return _spawn_three_way_cut(caster_pos, rot_rad)
		34, 49: # Stealth / Feather Walk
			return _spawn_buff_pillar(caster_pos, Color(0.55, 0.88, 1.0), attach_to)
		35, 50: # Poison Cloud / Poison Arrow
			return _spawn_elemental_burst(hit_pos, Color(0.32, 0.92, 0.28), Color(0.70, 1.0, 0.45), 3.5)
		46, 47, 48, 51: # Archer shots
			spawn_projectile(caster_pos + Vector3(0.0, 1.35, 0.0), hit_pos + Vector3(0.0, 1.1, 0.0), Color(1.0, 0.55, 0.15), 24.0)
			return _spawn_elemental_burst(hit_pos, Color(1.0, 0.45, 0.12), Color(1.0, 0.85, 0.3), 2.5)
		61, 62, 66: # Weaponry Sura slashes
			return _spawn_elemental_burst(hit_pos, Color(0.75, 0.22, 0.95), Color(1.0, 0.55, 1.0), 3.6)
		63, 64, 65, 79: # Sura buffs
			return _spawn_buff_pillar(caster_pos, Color(0.68, 0.24, 0.98), attach_to)
		76, 77, 78, 80, 81: # Black Magic Sura
			spawn_projectile(caster_pos + Vector3(0.0, 1.35, 0.0), hit_pos + Vector3(0.0, 1.1, 0.0), Color(0.62, 0.22, 1.0), 20.0)
			return _spawn_elemental_burst(hit_pos, Color(0.55, 0.18, 0.95), Color(1.0, 0.45, 0.25), 3.8)
		91, 92, 93: # Dragon Shaman fire/dragon
			spawn_projectile(caster_pos + Vector3(0.0, 1.35, 0.0), hit_pos + Vector3(0.0, 1.1, 0.0), Color(1.0, 0.45, 0.12), 20.0)
			return _spawn_elemental_burst(hit_pos, Color(1.0, 0.42, 0.12), Color(1.0, 0.88, 0.35), 4.0)
		94, 95, 96, 109, 110, 111: # Shaman buffs & heal
			return _spawn_buff_pillar(caster_pos, Color(0.35, 1.0, 0.65), attach_to)
		106, 107, 108: # Lightning Shaman
			return _spawn_lightning_strike(hit_pos)
		_:
			return _spawn_shockwave(hit_pos, Color(1.0, 0.80, 0.32), 3.2)


func spawn_weapon_slash(world_pos: Vector3, yaw_rad: float, combo_idx: int = 1, is_crit: bool = false) -> Node3D:
	_ensure_procedural_textures()
	var root := Node3D.new()
	root.name = "WeaponSlash"
	add_child(root)
	root.global_position = world_pos + Vector3(0.0, 1.15, 0.0)
	root.rotation.y = yaw_rad

	var slash_col := Color(1.0, 0.68, 0.18, 0.95) if is_crit else Color(0.95, 0.92, 0.72, 0.85)
	if combo_idx == 4:
		slash_col = Color(1.0, 0.52, 0.16, 0.95)

	var arc := MeshInstance3D.new()
	arc.mesh = _build_crescent_arc_mesh(1.55 if combo_idx == 4 else 1.25, 0.42, 130.0)
	var mat := _make_additive_mat(slash_col, _slash_glow_tex)
	arc.material_override = mat

	# Alternate slash tilt across the 4-hit Metin2 combo chain
	match ((combo_idx - 1) % 4) + 1:
		1: arc.rotation_degrees = Vector3(14.0, 0.0, -24.0)
		2: arc.rotation_degrees = Vector3(-12.0, 0.0, 26.0)
		3: arc.rotation_degrees = Vector3(4.0, 0.0, -8.0)
		4: arc.rotation_degrees = Vector3(18.0, 0.0, 0.0)
	root.add_child(arc)

	var sparks := _make_particles(14 if is_crit else 8, 0.28, slash_col, 0.14, 3.8, true)
	sparks.position = Vector3(0.0, 0.0, 1.15)
	root.add_child(sparks)

	_register_timed_node(root, 0.28, {
		"spin_node": arc,
		"spin_speed": 10.5 if (combo_idx % 2 == 1) else -10.5,
		"fade_mat": mat,
		"base_color": slash_col,
		"grow_rate": 1.35,
	})
	return root


func create_aura_attachment(color: Color = Color(1.0, 0.82, 0.28, 0.85)) -> Node3D:
	_ensure_procedural_textures()
	var root := Node3D.new()
	root.name = "AuraAttachment"

	var ring := _make_ring_mesh(0.52, 0.68, color)
	ring.position = Vector3(0.0, 1.05, 0.0)
	root.add_child(ring)

	var p := _make_particles(12, 0.9, color, 0.12, 0.7, true)
	p.one_shot = false
	p.position = Vector3(0.0, 0.9, 0.0)
	p.emission_sphere_radius = 0.45
	p.direction = Vector3.UP
	p.gravity = Vector3(0.0, 0.35, 0.0)
	root.add_child(p)
	return root


func _spawn_crit_burst(world_pos: Vector3) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos + Vector3(0.0, 1.1, 0.0)

	var col := Color(1.0, 0.68, 0.14, 1.0)
	var ring := _make_ring_mesh(0.25, 0.55, col)
	root.add_child(ring)
	var sparks := _make_particles(26, 0.48, col, 0.22, 6.2, true)
	root.add_child(sparks)

	var light := OmniLight3D.new()
	light.light_color = col
	light.light_energy = 4.0
	light.omni_range = 7.0
	root.add_child(light)

	_register_timed_node(root, 0.52, {
		"expand_node": ring,
		"expand_to": 3.4,
		"fade_mat": ring.material_override,
		"base_color": col,
		"light": light,
	})
	return root


func _spawn_aura_of_sword(world_pos: Vector3, attach_to: Node3D = null) -> Node3D:
	var root := Node3D.new()
	if attach_to != null and is_instance_valid(attach_to):
		attach_to.add_child(root)
		root.position = Vector3.ZERO
	else:
		add_child(root)
		root.global_position = world_pos

	var gold := Color(1.0, 0.84, 0.24, 0.92)
	var pillar := _make_cylinder_glow(0.75, 2.8, gold)
	pillar.position = Vector3(0.0, 1.4, 0.0)
	root.add_child(pillar)

	var ring := _make_ring_mesh(0.8, 1.1, gold)
	ring.position = Vector3(0.0, 0.15, 0.0)
	root.add_child(ring)

	var p := _make_particles(34, 1.15, gold, 0.22, 3.2, true)
	p.position = Vector3(0.0, 0.4, 0.0)
	p.direction = Vector3.UP
	p.spread = 28.0
	p.emission_sphere_radius = 0.7
	root.add_child(p)

	var light := OmniLight3D.new()
	light.light_color = gold
	light.light_energy = 4.2
	light.omni_range = 9.0
	light.position = Vector3(0.0, 1.3, 0.0)
	root.add_child(light)

	_register_timed_node(root, 1.4, {
		"expand_node": ring,
		"expand_to": 2.8,
		"spin_node": pillar,
		"spin_speed": 4.5,
		"fade_mat": pillar.material_override,
		"base_color": gold,
		"light": light,
	})
	return root


func _spawn_sword_spin(world_pos: Vector3) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos + Vector3(0.0, 0.95, 0.0)

	var cyan := Color(0.58, 0.92, 1.0, 0.92)
	var ring1 := _make_ring_mesh(1.1, 2.1, cyan)
	root.add_child(ring1)

	var ring2 := _make_ring_mesh(0.7, 1.5, Color(1.0, 0.88, 0.45, 0.9))
	ring2.position = Vector3(0.0, 0.35, 0.0)
	ring2.rotation_degrees = Vector3(12.0, 0.0, -10.0)
	root.add_child(ring2)

	var p := _make_particles(36, 0.65, cyan, 0.24, 6.5, true)
	p.emission_sphere_radius = 1.1
	p.spread = 180.0
	root.add_child(p)

	var light := OmniLight3D.new()
	light.light_color = cyan
	light.light_energy = 3.6
	light.omni_range = 8.0
	root.add_child(light)

	_register_timed_node(root, 0.78, {
		"spin_node": root,
		"spin_speed": 14.0,
		"expand_node": ring1,
		"expand_to": 2.2,
		"fade_mat": ring1.material_override,
		"base_color": cyan,
		"light": light,
	})
	return root


func _spawn_three_way_cut(world_pos: Vector3, rot_rad: float) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos + Vector3(0.0, 1.15, 0.0)
	root.rotation.y = rot_rad

	var crimson := Color(1.0, 0.36, 0.16, 0.95)
	var angles: Array[Vector3] = [
		Vector3(16.0, -12.0, -32.0),
		Vector3(-12.0, 8.0, 32.0),
		Vector3(6.0, 0.0, 0.0),
	]
	var last_mat: StandardMaterial3D = null
	for i in range(3):
		var arc := MeshInstance3D.new()
		arc.mesh = _build_crescent_arc_mesh(1.8 + float(i) * 0.22, 0.48, 145.0)
		var c: Color = crimson if i < 2 else Color(1.0, 0.82, 0.22, 0.95)
		last_mat = _make_additive_mat(c, _slash_glow_tex)
		arc.material_override = last_mat
		arc.rotation_degrees = angles[i]
		arc.position = Vector3(0.0, float(i - 1) * 0.15, 0.25 * float(i))
		root.add_child(arc)

	var p := _make_particles(28, 0.5, crimson, 0.22, 5.8, true)
	p.position = Vector3(0.0, 0.0, 1.4)
	root.add_child(p)

	var light := OmniLight3D.new()
	light.light_color = crimson
	light.light_energy = 3.8
	light.omni_range = 7.5
	root.add_child(light)

	_register_timed_node(root, 0.58, {
		"expand_node": root,
		"expand_to": 1.45,
		"fade_mat": last_mat,
		"base_color": crimson,
		"light": light,
	})
	return root


func _spawn_shockwave(world_pos: Vector3, color: Color, radius: float) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos + Vector3(0.0, 0.12, 0.0)

	var ring := _make_ring_mesh(0.55, 1.0, color)
	root.add_child(ring)

	var p := _make_particles(34, 0.72, color, 0.26, 6.0, true)
	p.direction = Vector3.UP
	p.spread = 75.0
	p.emission_sphere_radius = 0.8
	root.add_child(p)

	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 4.0
	light.omni_range = radius * 2.2
	light.position = Vector3(0.0, 0.8, 0.0)
	root.add_child(light)

	_register_timed_node(root, 0.75, {
		"expand_node": ring,
		"expand_to": radius,
		"fade_mat": ring.material_override,
		"base_color": color,
		"light": light,
	})
	return root


func _spawn_elemental_burst(world_pos: Vector3, primary: Color, secondary: Color, radius: float) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos + Vector3(0.0, 0.85, 0.0)

	var core := MeshInstance3D.new()
	var cquad := QuadMesh.new()
	cquad.size = Vector2(1.45, 1.45)
	core.mesh = cquad
	var cmat := _make_additive_mat(secondary, _soft_particle_tex)
	cmat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	core.material_override = cmat
	root.add_child(core)

	var ring := _make_ring_mesh(0.45, 0.85, primary)
	ring.position = Vector3(0.0, -0.7, 0.0)
	root.add_child(ring)

	var p := _make_particles(38, 0.82, primary, 0.28, 5.4, true)
	p.spread = 180.0
	root.add_child(p)

	var light := OmniLight3D.new()
	light.light_color = primary
	light.light_energy = 4.4
	light.omni_range = radius * 2.4
	root.add_child(light)

	_register_timed_node(root, 0.88, {
		"expand_node": ring,
		"expand_to": radius,
		"fade_mat": cmat,
		"base_color": secondary,
		"light": light,
	})
	return root


func _spawn_lightning_strike(world_pos: Vector3) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos

	var elec := Color(0.45, 0.88, 1.0, 1.0)
	var bolt := _make_cylinder_glow(0.18, 9.5, Color(0.85, 0.97, 1.0, 1.0))
	bolt.position = Vector3(0.0, 4.75, 0.0)
	root.add_child(bolt)

	var halo := _make_cylinder_glow(0.48, 9.5, elec)
	halo.position = Vector3(0.0, 4.75, 0.0)
	root.add_child(halo)

	var ring := _make_ring_mesh(0.4, 0.9, elec)
	ring.position = Vector3(0.0, 0.14, 0.0)
	root.add_child(ring)

	var sparks := _make_particles(30, 0.55, elec, 0.20, 7.0, true)
	sparks.position = Vector3(0.0, 0.4, 0.0)
	root.add_child(sparks)

	var light := OmniLight3D.new()
	light.light_color = elec
	light.light_energy = 6.0
	light.omni_range = 12.0
	light.position = Vector3(0.0, 1.8, 0.0)
	root.add_child(light)

	_register_timed_node(root, 0.62, {
		"expand_node": ring,
		"expand_to": 3.8,
		"fade_mat": halo.material_override,
		"base_color": elec,
		"light": light,
	})
	return root


func _spawn_buff_pillar(world_pos: Vector3, color: Color, attach_to: Node3D = null) -> Node3D:
	var root := Node3D.new()
	if attach_to != null and is_instance_valid(attach_to):
		attach_to.add_child(root)
		root.position = Vector3.ZERO
	else:
		add_child(root)
		root.global_position = world_pos

	var pillar := _make_cylinder_glow(0.68, 2.7, color)
	pillar.position = Vector3(0.0, 1.35, 0.0)
	root.add_child(pillar)

	var p := _make_particles(26, 1.05, color, 0.20, 2.6, true)
	p.position = Vector3(0.0, 0.2, 0.0)
	p.direction = Vector3.UP
	p.spread = 24.0
	p.emission_sphere_radius = 0.65
	root.add_child(p)

	var light := OmniLight3D.new()
	light.light_color = color
	light.light_energy = 3.2
	light.omni_range = 7.0
	light.position = Vector3(0.0, 1.2, 0.0)
	root.add_child(light)

	_register_timed_node(root, 1.15, {
		"spin_node": pillar,
		"spin_speed": 3.5,
		"fade_mat": pillar.material_override,
		"base_color": color,
		"light": light,
	})
	return root


func _spawn_level_up(world_pos: Vector3, attach_to: Node3D = null) -> Node3D:
	var root := Node3D.new()
	if attach_to != null and is_instance_valid(attach_to):
		attach_to.add_child(root)
		root.position = Vector3.ZERO
	else:
		add_child(root)
		root.global_position = world_pos

	var gold := Color(1.0, 0.88, 0.30, 0.95)
	var beam := _make_cylinder_glow(0.95, 7.5, gold)
	beam.position = Vector3(0.0, 3.75, 0.0)
	root.add_child(beam)

	var ring := _make_ring_mesh(0.75, 1.25, gold)
	ring.position = Vector3(0.0, 0.14, 0.0)
	root.add_child(ring)

	var p := _make_particles(48, 1.65, gold, 0.26, 4.4, true)
	p.position = Vector3(0.0, 0.3, 0.0)
	p.direction = Vector3.UP
	p.spread = 35.0
	p.emission_sphere_radius = 0.9
	root.add_child(p)

	var light := OmniLight3D.new()
	light.light_color = gold
	light.light_energy = 5.5
	light.omni_range = 12.0
	light.position = Vector3(0.0, 2.0, 0.0)
	root.add_child(light)

	_register_timed_node(root, 1.85, {
		"expand_node": ring,
		"expand_to": 3.6,
		"spin_node": beam,
		"spin_speed": 2.8,
		"fade_mat": beam.material_override,
		"base_color": gold,
		"light": light,
	})
	return root


func _spawn_warp_portal(world_pos: Vector3) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos + Vector3(0.0, 0.15, 0.0)

	var portal_c := Color(0.36, 0.78, 1.0, 0.92)
	var ring1 := _make_ring_mesh(0.9, 1.3, portal_c)
	root.add_child(ring1)
	var ring2 := _make_ring_mesh(0.6, 0.95, Color(0.68, 0.45, 1.0, 0.88))
	ring2.position = Vector3(0.0, 1.2, 0.0)
	root.add_child(ring2)

	var p := _make_particles(36, 1.25, portal_c, 0.22, 3.0, true)
	p.direction = Vector3.UP
	p.spread = 22.0
	p.emission_sphere_radius = 1.0
	root.add_child(p)

	_register_timed_node(root, 1.45, {
		"spin_node": root,
		"spin_speed": 3.8,
		"fade_mat": ring1.material_override,
		"base_color": portal_c,
	})
	return root


func _spawn_pickup_sparkle(world_pos: Vector3) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos + Vector3(0.0, 0.4, 0.0)
	var gold := Color(1.0, 0.93, 0.48, 1.0)
	var p := _make_particles(18, 0.55, gold, 0.16, 2.8, true)
	p.direction = Vector3.UP
	p.spread = 50.0
	root.add_child(p)
	_register_timed_node(root, 0.65)
	return root


func _spawn_ground_ring_pulse(world_pos: Vector3, color: Color, target_scale: float, duration: float) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos + Vector3(0.0, 0.08, 0.0)
	var ring := _make_ring_mesh(0.35, 0.50, color)
	root.add_child(ring)
	_register_timed_node(root, duration, {
		"expand_node": ring,
		"expand_to": target_scale,
		"fade_mat": ring.material_override,
		"base_color": color,
	})
	return root


func _spawn_impact_burst(world_pos: Vector3, color: Color, duration: float) -> Node3D:
	var root := Node3D.new()
	add_child(root)
	root.global_position = world_pos
	var p := _make_particles(16, duration * 0.85, color, 0.18, 4.4, true)
	root.add_child(p)
	_register_timed_node(root, duration)
	return root


# ==============================================================================
# 5. Timed Effect Ticker & Procedural Mesh/Texture Builders
# ==============================================================================

func _register_timed_node(node: Node3D, duration: float, anim: Dictionary = {}) -> void:
	var entry: Dictionary = {
		"node": node,
		"elapsed": 0.0,
		"duration": maxf(0.15, duration),
	}
	for k in anim.keys():
		entry[k] = anim[k]
	if anim.has("light") and anim["light"] is OmniLight3D:
		entry["base_energy"] = (anim["light"] as OmniLight3D).light_energy
	_active_timed.append(entry)


func _tick_timed_effects(delta: float) -> void:
	for i in range(_active_timed.size() - 1, -1, -1):
		var item: Dictionary = _active_timed[i]
		var node: Node3D = item["node"]
		if not is_instance_valid(node):
			_active_timed.remove_at(i)
			continue
		var elapsed: float = float(item["elapsed"]) + delta
		item["elapsed"] = elapsed
		var dur: float = float(item["duration"])
		var t: float = clampf(elapsed / dur, 0.0, 1.0)

		if item.has("spin_node"):
			var sn: Node3D = item["spin_node"]
			if is_instance_valid(sn):
				sn.rotate_y(float(item.get("spin_speed", 4.0)) * delta)

		if item.has("expand_node"):
			var en: Node3D = item["expand_node"]
			if is_instance_valid(en):
				var sc: float = lerpf(0.35, float(item.get("expand_to", 2.5)), 1.0 - pow(1.0 - t, 2.0))
				en.scale = Vector3(sc, 1.0, sc)

		if item.has("grow_rate"):
			var gr: float = 1.0 + t * (float(item["grow_rate"]) - 1.0)
			node.scale = Vector3.ONE * gr

		if item.has("fade_mat"):
			var fm: StandardMaterial3D = item["fade_mat"]
			if fm != null:
				var bc: Color = item.get("base_color", Color.WHITE)
				fm.albedo_color = Color(bc.r, bc.g, bc.b, bc.a * (1.0 - t))

		if item.has("light"):
			var lt: OmniLight3D = item["light"]
			if is_instance_valid(lt):
				lt.light_energy = float(item.get("base_energy", 2.5)) * (1.0 - t)

		if elapsed >= dur:
			node.queue_free()
			_active_timed.remove_at(i)


func _make_additive_mat(color: Color, tex: Texture2D = null) -> StandardMaterial3D:
	_ensure_procedural_textures()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.albedo_texture = tex if tex != null else _soft_particle_tex
	mat.albedo_color = color
	return mat


func _make_ring_mesh(_inner_r: float, outer_r: float, color: Color) -> MeshInstance3D:
	_ensure_procedural_textures()
	var mi := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	var diam: float = maxf(0.4, outer_r * 2.0)
	plane.size = Vector2(diam, diam)
	mi.mesh = plane
	mi.material_override = _make_additive_mat(color, _ring_glow_tex)
	return mi


func _make_cylinder_glow(radius: float, height: float, color: Color) -> MeshInstance3D:
	_ensure_procedural_textures()
	var mi := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius * 1.08
	cyl.height = height
	cyl.radial_segments = 16
	cyl.cap_top = false
	cyl.cap_bottom = false
	mi.mesh = cyl
	mi.material_override = _make_additive_mat(color, _beam_glow_tex)
	return mi


func _make_particles(count: int, lifetime: float, color: Color, quad_size: float, speed: float, one_shot: bool) -> CPUParticles3D:
	_ensure_procedural_textures()
	var p := CPUParticles3D.new()
	p.amount = count
	p.lifetime = lifetime
	p.one_shot = one_shot
	p.explosiveness = 0.85 if one_shot else 0.0
	p.spread = 180.0
	p.initial_velocity_min = speed * 0.45
	p.initial_velocity_max = speed
	p.gravity = Vector3(0.0, -1.5, 0.0)

	var q := QuadMesh.new()
	q.size = Vector2(quad_size, quad_size)
	p.mesh = q

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	mat.particles_anim_h_frames = 1
	mat.particles_anim_v_frames = 1
	mat.particles_anim_loop = false
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mat.albedo_texture = _soft_particle_tex
	mat.vertex_color_use_as_albedo = true
	p.material_override = mat

	var grad := Gradient.new()
	grad.set_color(0, Color(color.r, color.g, color.b, 1.0))
	grad.set_color(1, Color(color.r, color.g, color.b, 0.0))
	p.color_ramp = grad
	p.emitting = true
	return p


static func _build_crescent_arc_mesh(radius: float, width: float, span_deg: float) -> ArrayMesh:
	var segs: int = 16
	var half_rad: float = deg_to_rad(span_deg * 0.5)
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var indices := PackedInt32Array()

	for i in range(segs + 1):
		var t: float = float(i) / float(segs)
		var ang: float = lerpf(-half_rad, half_rad, t)
		var taper: float = sin(t * PI)
		var r_out: float = radius
		var r_in: float = maxf(0.1, radius - width * (0.35 + 0.65 * taper))
		var s: float = sin(ang)
		var c: float = cos(ang)
		verts.append(Vector3(s * r_in, 0.0, c * r_in))
		verts.append(Vector3(s * r_out, 0.0, c * r_out))
		uvs.append(Vector2(t, 0.0))
		uvs.append(Vector2(t, 1.0))
		if i < segs:
			var b: int = i * 2
			indices.append(b)
			indices.append(b + 1)
			indices.append(b + 2)
			indices.append(b + 1)
			indices.append(b + 3)
			indices.append(b + 2)

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var am := ArrayMesh.new()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return am


static func _build_radial_glow_texture(size: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var half: float = float(size) * 0.5
	for y in range(size):
		for x in range(size):
			var dx: float = (float(x) + 0.5 - half) / half
			var dy: float = (float(y) + 0.5 - half) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var a: float = clampf(1.0 - r, 0.0, 1.0)
			a = a * a * (3.0 - 2.0 * a)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)


static func _build_ring_glow_texture(size: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var half: float = float(size) * 0.5
	for y in range(size):
		for x in range(size):
			var dx: float = (float(x) + 0.5 - half) / half
			var dy: float = (float(y) + 0.5 - half) / half
			var r: float = sqrt(dx * dx + dy * dy)
			var ang: float = atan2(dy, dx)
			# Luminous soft ring peaking at r=0.72, smoothly zero at center and outer edge
			var band: float = exp(-pow((r - 0.72) / 0.16, 2.0))
			var outer_fade: float = clampf((1.0 - r) / 0.12, 0.0, 1.0)
			var shimmer: float = 0.82 + 0.18 * sin(ang * 8.0)
			var a: float = clampf(band * outer_fade * shimmer, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)


static func _build_beam_glow_texture(size: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		var v: float = (float(y) + 0.5) / float(size)
		var vert_fade: float = pow(sin(v * PI), 1.65)
		for x in range(size):
			var u: float = (float(x) + 0.5) / float(size)
			var streaks: float = 0.58 + 0.28 * sin(u * TAU * 6.0) + 0.14 * sin(u * TAU * 12.0 + v * 4.0)
			var a: float = clampf(vert_fade * streaks, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)


static func _build_slash_glow_texture(size: int) -> ImageTexture:
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	for y in range(size):
		var v: float = (float(y) + 0.5) / float(size)
		# Bright leading blade edge near v=0.78, soft trailing glow toward v=0.0
		var edge: float = exp(-pow((v - 0.78) / 0.22, 2.0))
		var outer_clip: float = clampf((1.0 - v) / 0.12, 0.0, 1.0)
		var inner_clip: float = clampf(v / 0.25, 0.0, 1.0)
		var radial: float = edge * outer_clip * inner_clip
		for x in range(size):
			var u: float = (float(x) + 0.5) / float(size)
			var along: float = pow(sin(u * PI), 0.75)
			var a: float = clampf(radial * along, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, a))
	return ImageTexture.create_from_image(img)
