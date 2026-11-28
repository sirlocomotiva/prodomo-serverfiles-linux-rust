class_name Gr2ModelLoader
extends RefCounted
## Modern-only character/prop model and motion loader.
## Legacy VFS model paths (`*.gr2`) resolve through the manifest to their
## converted glTF 2.0 `.glb` files via AssetCache.load_glb_scene(): meshes +
## skins + animations ship in one file with embedded textures, and motion-only
## GLBs carry a flat synthesized skeleton whose tracks are retargeted onto the
## character skeleton BY BONE NAME at load time. No legacy binary model
## parsing happens here; missing GLBs (e.g. degenerate motion sources) load
## as null and callers fall back silently.

const CHARACTER_SHADER_PATH := "res://shaders/metin2_character.gdshader"

static var _character_shader: Shader = null
static var _character_shader_tried: bool = false
# Static building template cache: norm_vfs_path -> {entries: Array[Dictionary], bounds: AABB}
static var _building_cache: Dictionary = {}
# Built Animation cache: cache_key -> Animation
static var _anim_cache: Dictionary = {}
# Lazy VFS texture basename lookup table (built only on first direct-path miss): basename_lower -> vfs_path
static var _tex_basename_index: Dictionary = {}
static var _tex_basename_indexed: bool = false


static func clear_caches() -> void:
	_building_cache.clear()
	_anim_cache.clear()
	_tex_basename_index.clear()
	_tex_basename_indexed = false


## Builds a live Node3D hierarchy from a legacy VFS model path, resolved to
## its converted `.glb` (mesh + skin + embedded textures). Handles both rigid
## props/buildings/weapons and skinned skeletal characters/mobs/armor/hair.
## Returns {root: Node3D, skeleton: Skeleton3D (or null), mesh_instances: Array[MeshInstance3D], bounds: AABB, ok: bool}.
static func build_model_node(
	gr2_path: String,
	skin_overrides: Dictionary = {},
	specular_power: float = 0.0
) -> Dictionary:
	var norm_gr2 := _norm_path(gr2_path)
	var empty_meshes: Array[MeshInstance3D] = []
	var fail: Dictionary = {
		"root": null,
		"skeleton": null,
		"mesh_instances": empty_meshes,
		"bounds": AABB(Vector3(-0.5, 0.0, -0.5), Vector3(1.0, 2.0, 1.0)),
		"ok": false,
	}
	if norm_gr2.is_empty():
		return fail

	var placeholder := Node3D.new()
	var base_name := norm_gr2.get_file().get_basename()
	placeholder.name = _sanitize_node_name(base_name if not base_name.is_empty() else "Gr2Model")
	fail["root"] = placeholder

	var glb_root := _instantiate_glb_scene(norm_gr2)
	if glb_root == null:
		return fail

	glb_root.name = placeholder.name
	placeholder.free()

	var skeleton := _find_first_skeleton_recursive(glb_root)
	var mesh_instances: Array[MeshInstance3D] = []
	_collect_meshes_recursive(glb_root, mesh_instances)
	if skeleton == null and mesh_instances.is_empty():
		glb_root.free()
		return fail

	# Ensure Skeleton3D is a direct child of glb_root so AnimationPlayer tracks ("Skeleton3D:Bone") resolve identically
	if skeleton != null and skeleton.get_parent() != glb_root:
		var skel_rel_xf := _get_relative_transform(glb_root, skeleton)
		skeleton.get_parent().remove_child(skeleton)
		glb_root.add_child(skeleton)
		skeleton.transform = skel_rel_xf
		for mi in mesh_instances:
			if mi.skin != null:
				if mi.get_parent() == skeleton:
					mi.skeleton = NodePath("..")
				else:
					var mi_parent := mi.get_parent()
					if mi_parent != null:
						mi_parent.remove_child(mi)
					skeleton.add_child(mi)
					mi.transform = Transform3D.IDENTITY
					mi.skeleton = NodePath("..")

	_apply_glb_materials_and_overrides(mesh_instances, norm_gr2, skin_overrides, specular_power)

	var total_bounds := AABB()
	var has_bounds := false
	for mi in mesh_instances:
		if mi.mesh == null:
			continue
		var rel_xf := _get_relative_transform(glb_root, mi)
		var mb: AABB = rel_xf * mi.mesh.get_aabb()
		if not has_bounds:
			total_bounds = mb
			has_bounds = true
		else:
			total_bounds = total_bounds.merge(mb)

	return {
		"root": glb_root,
		"skeleton": skeleton,
		"mesh_instances": mesh_instances,
		"bounds": total_bounds if has_bounds else AABB(Vector3(-0.5, 0.0, -0.5), Vector3(1.0, 2.0, 1.0)),
		"ok": true,
	}


## Builds skinned armor/hair parts bound to an existing target_skeleton by
## bone name (exact CGrannyModelInstance::SetLinkedModelPointer behavior),
## OR rigid parts (weapons, sashes, shields) ready to attach to a BoneAttachment3D.
static func build_attached_part_mesh(
	gr2_path: String,
	target_skeleton: Skeleton3D,
	skin_overrides: Dictionary = {},
	specular_power: float = 0.0
) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	var norm_gr2 := _norm_path(gr2_path)
	if norm_gr2.is_empty():
		return out

	var glb_root := _instantiate_glb_scene(norm_gr2)
	if glb_root == null:
		return out

	var part_skel := _find_first_skeleton_recursive(glb_root)
	var part_meshes: Array[MeshInstance3D] = []
	_collect_meshes_recursive(glb_root, part_meshes)
	if part_meshes.is_empty():
		glb_root.free()
		return out

	_apply_glb_materials_and_overrides(part_meshes, norm_gr2, skin_overrides, specular_power)

	var has_target_skel: bool = (target_skeleton != null) and (target_skeleton.get_bone_count() > 0)
	var lower_target_map: Dictionary = _build_lower_bone_map(target_skeleton) if has_target_skel else {}

	for mi in part_meshes:
		if mi == null or mi.mesh == null:
			continue
		var rel_xf := _get_relative_transform(glb_root, mi)
		var parent := mi.get_parent()
		if parent != null:
			parent.remove_child(mi)
		mi.owner = null

		if has_target_skel and mi.skin != null:
			var orig_skin: Skin = mi.skin
			var bind_count: int = orig_skin.get_bind_count()
			var remapped_skin := Skin.new()
			var matched_binds := 0
			for b in range(bind_count):
				var orig_bidx: int = orig_skin.get_bind_bone(b)
				var bname: String = orig_skin.get_bind_name(b)
				if bname.is_empty() and part_skel != null and orig_bidx >= 0 and orig_bidx < part_skel.get_bone_count():
					bname = part_skel.get_bone_name(orig_bidx)
				var target_bidx := _resolve_glb_bone_to_target(
					bname, orig_bidx, part_skel, target_skeleton, lower_target_map
				)
				var inv_pose: Transform3D = orig_skin.get_bind_pose(b)
				if target_bidx >= 0:
					remapped_skin.add_bind(target_bidx, inv_pose)
					matched_binds += 1
				else:
					remapped_skin.add_bind(0, inv_pose)
			if matched_binds > 0:
				mi.skin = remapped_skin
				mi.transform = Transform3D.IDENTITY
				if target_skeleton.is_inside_tree():
					mi.skeleton = target_skeleton.get_path()
				else:
					mi.skeleton = NodePath("..")
			else:
				mi.skin = null
				mi.skeleton = NodePath()
				mi.transform = rel_xf
		else:
			mi.skin = null
			mi.skeleton = NodePath()
			mi.transform = rel_xf

		out.append(mi)

	glb_root.free()
	return out


## Builds and caches static building Node3D templates so repeating AreaData.txt
## buildings instantiate instantly with shared GPU mesh & material resources.
static func build_static_building(gr2_path: String) -> Node3D:
	var norm_gr2 := _norm_path(gr2_path)
	var root := Node3D.new()
	var base_name := norm_gr2.get_file().get_basename()
	root.name = _sanitize_node_name(base_name if not base_name.is_empty() else "Building")
	if norm_gr2.is_empty():
		return root

	if not _building_cache.has(norm_gr2):
		var entries: Array[Dictionary] = []
		var total_bounds := AABB()
		var has_bounds := false

		var glb_root := _instantiate_glb_scene(norm_gr2)
		if glb_root != null:
			var glb_meshes: Array[MeshInstance3D] = []
			_collect_meshes_recursive(glb_root, glb_meshes)
			for i in range(glb_meshes.size()):
				var gmi := glb_meshes[i]
				if gmi.mesh == null:
					continue
				var rel_xf := _get_relative_transform(glb_root, gmi)
				entries.append({
					"name": _sanitize_node_name(String(gmi.name) if not String(gmi.name).is_empty() else ("Mesh_%d" % i)),
					"mesh": gmi.mesh,
					"transform": rel_xf,
				})
				var mb: AABB = rel_xf * gmi.mesh.get_aabb()
				if not has_bounds:
					total_bounds = mb
					has_bounds = true
				else:
					total_bounds = total_bounds.merge(mb)
			glb_root.free()

		_building_cache[norm_gr2] = {
			"entries": entries,
			"bounds": total_bounds if has_bounds else AABB(Vector3(-1.0, 0.0, -1.0), Vector3(2.0, 2.0, 2.0)),
		}

	var cached: Dictionary = _building_cache[norm_gr2]
	var cached_entries: Array = cached["entries"]
	for e_var in cached_entries:
		var entry: Dictionary = e_var
		var mi := MeshInstance3D.new()
		mi.name = str(entry["name"])
		mi.mesh = entry["mesh"] as Mesh
		if entry.has("transform"):
			mi.transform = entry["transform"] as Transform3D
		root.add_child(mi)
	root.set_meta(&"bounds", cached["bounds"])
	return root


## Loads the motion GLB behind a legacy VFS motion path (resolved through the
## manifest; motion-only GLBs carry a flat synthesized skeleton) and retargets
## its tracks onto target_skeleton BY BONE NAME. Returns null when the motion
## has no usable tracks (degenerate sources fall back silently).
static func load_gr2_animation(
	gr2_path: String,
	target_skeleton: Skeleton3D,
	loop: bool = false,
	skeleton_path: String = ""
) -> Animation:
	if target_skeleton == null or target_skeleton.get_bone_count() == 0:
		return null
	var norm_gr2 := _norm_path(gr2_path)
	if norm_gr2.is_empty():
		return null

	var skel_node_path := skeleton_path
	if skel_node_path.is_empty():
		var sname := String(target_skeleton.name)
		skel_node_path = sname if not sname.is_empty() else "Skeleton3D"

	var bcount: int = target_skeleton.get_bone_count()
	var skel_sig := "%d:%s:%s" % [
		bcount,
		target_skeleton.get_bone_name(0),
		target_skeleton.get_bone_name(bcount - 1),
	]
	var cache_key := "%s|%s|%s|%s" % [norm_gr2, skel_node_path, "1" if loop else "0", skel_sig]
	if _anim_cache.has(cache_key):
		return _anim_cache[cache_key] as Animation

	var glb_root := _instantiate_glb_scene(norm_gr2)
	if glb_root == null:
		return null

	var ap := _find_first_anim_player_recursive(glb_root)
	if ap == null:
		glb_root.free()
		return null

	var anim_list := ap.get_animation_list()
	if anim_list.is_empty():
		glb_root.free()
		return null

	var chosen_name: StringName = anim_list[0]
	for aname in anim_list:
		if String(aname) != "RESET":
			chosen_name = aname
			break
	var src_anim: Animation = ap.get_animation(chosen_name)
	if src_anim == null:
		glb_root.free()
		return null

	var anim := Animation.new()
	anim.resource_name = src_anim.resource_name if not src_anim.resource_name.is_empty() else norm_gr2.get_file().get_basename()
	anim.length = maxf(src_anim.length, 0.001)
	anim.step = src_anim.step if src_anim.step > 0.0005 else (1.0 / 30.0)
	anim.loop_mode = Animation.LOOP_LINEAR if loop else Animation.LOOP_NONE

	var lower_bone_map := _build_lower_bone_map(target_skeleton)
	var added_tracks := 0
	for t in range(src_anim.get_track_count()):
		var ttype := src_anim.track_get_type(t)
		if ttype != Animation.TYPE_POSITION_3D and ttype != Animation.TYPE_ROTATION_3D and ttype != Animation.TYPE_SCALE_3D:
			continue
		var orig_path := src_anim.track_get_path(t)
		# Skinless motion GLBs import as node tracks (path = bare joint node
		# name, no subnames); skinned GLBs import as skeleton bone tracks
		# (subname = bone name). Try both, exact then case-insensitive.
		var candidates: Array[String] = []
		var sub := String(orig_path.get_concatenated_subnames())
		if not sub.is_empty():
			candidates.append(sub)
		if orig_path.get_name_count() > 0:
			var node_name := String(orig_path.get_name(orig_path.get_name_count() - 1))
			if not node_name.is_empty() and not candidates.has(node_name):
				candidates.append(node_name)
		var bone_idx := -1
		for cand in candidates:
			bone_idx = target_skeleton.find_bone(cand)
			if bone_idx < 0:
				var low_key := _strip_blender_suffix(cand.strip_edges().to_lower())
				if lower_bone_map.has(low_key):
					bone_idx = int(lower_bone_map[low_key])
			if bone_idx >= 0:
				break
		if bone_idx < 0:
			continue

		var resolved_bone := target_skeleton.get_bone_name(bone_idx)
		var new_t := anim.add_track(ttype)
		anim.track_set_path(new_t, NodePath("%s:%s" % [skel_node_path, resolved_bone]))
		anim.track_set_interpolation_type(new_t, src_anim.track_get_interpolation_type(t))
		var key_count := src_anim.track_get_key_count(t)
		for k in range(key_count):
			var kt := src_anim.track_get_key_time(t, k)
			var kv: Variant = src_anim.track_get_key_value(t, k)
			match ttype:
				Animation.TYPE_POSITION_3D:
					anim.position_track_insert_key(new_t, kt, kv as Vector3)
				Animation.TYPE_ROTATION_3D:
					anim.rotation_track_insert_key(new_t, kt, kv as Quaternion)
				Animation.TYPE_SCALE_3D:
					anim.scale_track_insert_key(new_t, kt, kv as Vector3)
		if key_count > 0:
			added_tracks += 1

	glb_root.free()
	if added_tracks == 0:
		return null

	anim.length = maxf(anim.length, 0.001)
	_anim_cache[cache_key] = anim
	return anim


# ============================================================================
# Modern GLB template loading (manifest-resolved via AssetCache)
# ============================================================================

## Instantiates a fresh scene tree from the converted `.glb` behind a legacy
## VFS path. Returns null when the manifest has no GLB (degenerate sources).
## Caller owns the returned tree.
static func _instantiate_glb_scene(norm_vfs_path: String) -> Node3D:
	if norm_vfs_path.is_empty():
		return null
	var packed: PackedScene = AssetCache.load_glb_scene(norm_vfs_path)
	if packed == null:
		return null
	var inst := packed.instantiate()
	if inst is Node3D:
		return inst as Node3D
	if inst != null:
		inst.free()
	return null


static func _find_first_skeleton_recursive(node: Node) -> Skeleton3D:
	if node is Skeleton3D:
		return node as Skeleton3D
	for child in node.get_children():
		var hit := _find_first_skeleton_recursive(child)
		if hit != null:
			return hit
	return null


static func _find_first_anim_player_recursive(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node as AnimationPlayer
	for child in node.get_children():
		var hit := _find_first_anim_player_recursive(child)
		if hit != null:
			return hit
	return null


static func _collect_anim_players_recursive(node: Node, out: Array[AnimationPlayer]) -> void:
	if node is AnimationPlayer:
		out.append(node as AnimationPlayer)
	for child in node.get_children():
		_collect_anim_players_recursive(child, out)


static func _collect_meshes_recursive(node: Node, out: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		out.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_meshes_recursive(child, out)


static func _get_relative_transform(ancestor: Node3D, node: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var cur: Node = node
	while cur != null and cur != ancestor:
		if cur is Node3D:
			xf = (cur as Node3D).transform * xf
		cur = cur.get_parent()
	return xf


static func _resolve_glb_bone_to_target(
	bname: String,
	part_bone_idx: int,
	part_skel: Skeleton3D,
	target_skeleton: Skeleton3D,
	lower_target_map: Dictionary
) -> int:
	if not bname.is_empty():
		var direct := target_skeleton.find_bone(bname)
		if direct >= 0:
			return direct
		var low := bname.strip_edges().to_lower()
		if lower_target_map.has(low):
			return int(lower_target_map[low])
	if part_skel == null or part_bone_idx < 0 or part_bone_idx >= part_skel.get_bone_count():
		return -1
	var cur := part_bone_idx
	var limit := part_skel.get_bone_count()
	var steps := 0
	while cur >= 0 and cur < limit and steps < limit:
		steps += 1
		var parent_idx := part_skel.get_bone_parent(cur)
		if parent_idx < 0 or parent_idx == cur:
			break
		cur = parent_idx
		var pname := part_skel.get_bone_name(cur)
		if not pname.is_empty():
			var hit := target_skeleton.find_bone(pname)
			if hit >= 0:
				return hit
			var plow := pname.strip_edges().to_lower()
			if lower_target_map.has(plow):
				return int(lower_target_map[plow])
	return -1


static func _build_lower_bone_map(skeleton: Skeleton3D) -> Dictionary:
	var out: Dictionary = {}
	if skeleton == null:
		return out
	var count: int = skeleton.get_bone_count()
	for i in range(count):
		var low := skeleton.get_bone_name(i).strip_edges().to_lower()
		if not out.has(low):
			out[low] = i
	return out


static func _strip_blender_suffix(name_lower: String) -> String:
	var dot := name_lower.rfind(".")
	if dot > 0 and name_lower.length() - dot == 4:
		var tail := name_lower.substr(dot + 1)
		if tail.is_valid_int():
			return name_lower.substr(0, dot)
	return name_lower


static func _strip_ext_str(p: String) -> String:
	var slash := p.rfind("/")
	var dot := p.rfind(".")
	if dot > slash:
		return p.substr(0, dot)
	return p


static func _match_glb_skin_override(
	mi: MeshInstance3D,
	surf_idx: int,
	base_mat: Material,
	norm_overrides: Dictionary,
	gr2_dir: String
) -> String:
	if norm_overrides.is_empty():
		return ""
	var candidates: Array[String] = []
	if base_mat != null and not base_mat.resource_name.is_empty():
		candidates.append(base_mat.resource_name)
	if mi != null and mi.mesh is ArrayMesh:
		var sname: String = (mi.mesh as ArrayMesh).surface_get_name(surf_idx)
		if not sname.is_empty():
			candidates.append(sname)
	if base_mat is BaseMaterial3D:
		var atex := (base_mat as BaseMaterial3D).albedo_texture
		if atex != null and not atex.resource_name.is_empty():
			candidates.append(atex.resource_name)
	if mi != null and not String(mi.name).is_empty():
		candidates.append(String(mi.name))

	for raw_cand in candidates:
		var lower := raw_cand.strip_edges().replace("\\", "/").to_lower()
		var clean := _strip_blender_suffix(lower)
		for probe_v in [lower, clean]:
			var probe: String = str(probe_v)
			var base_k: String = probe.get_file()
			var stem_k := _strip_ext_str(base_k)
			var override_target := ""
			if norm_overrides.has(base_k):
				override_target = str(norm_overrides[base_k])
			elif norm_overrides.has(probe):
				override_target = str(norm_overrides[probe])
			elif not stem_k.is_empty() and norm_overrides.has("stem:" + stem_k):
				override_target = str(norm_overrides["stem:" + stem_k])
			if not override_target.is_empty():
				var resolved := _resolve_vfs_texture_candidate(override_target, gr2_dir)
				if not resolved.is_empty():
					return resolved
	return ""


static func _apply_glb_materials_and_overrides(
	mesh_instances: Array[MeshInstance3D],
	norm_gr2: String,
	skin_overrides: Dictionary,
	specular_power: float
) -> void:
	var norm_overrides := _normalize_skin_overrides(skin_overrides)
	if norm_overrides.is_empty() and specular_power <= 0.0:
		return

	var gr2_dir := norm_gr2.get_base_dir()
	var shader := _get_character_shader()

	for mi in mesh_instances:
		if mi == null or mi.mesh == null:
			continue
		var surf_count := mi.mesh.get_surface_count()
		for s in range(surf_count):
			var base_mat: Material = mi.get_active_material(s)
			var override_path := _match_glb_skin_override(mi, s, base_mat, norm_overrides, gr2_dir)
			var has_override := not override_path.is_empty()
			if not has_override and specular_power <= 0.0:
				continue

			var base_tex: Texture2D = null
			var base_color: Color = Color.WHITE
			var use_scissor: bool = false
			var scissor_thresh: float = 0.30
			var two_sided: bool = true

			if base_mat is BaseMaterial3D:
				var bm := base_mat as BaseMaterial3D
				base_tex = bm.albedo_texture
				base_color = bm.albedo_color
				use_scissor = (
					bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
					or bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA
				)
				if bm.transparency == BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR:
					scissor_thresh = bm.alpha_scissor_threshold
				two_sided = (bm.cull_mode == BaseMaterial3D.CULL_DISABLED)
			elif base_mat is ShaderMaterial:
				var existing_sm := base_mat as ShaderMaterial
				var t_var: Variant = existing_sm.get_shader_parameter(&"albedo_tex")
				if t_var is Texture2D:
					base_tex = t_var as Texture2D
				use_scissor = bool(existing_sm.get_shader_parameter(&"use_alpha_scissor"))

			var final_tex: Texture2D = base_tex
			if has_override:
				var ov_tex := AssetCache.load_texture(override_path, false, true)
				if ov_tex != null:
					final_tex = ov_tex

			if shader != null:
				var sm := ShaderMaterial.new()
				sm.shader = shader
				if final_tex != null:
					sm.set_shader_parameter(&"albedo_tex", final_tex)
					sm.set_shader_parameter(&"has_albedo_tex", true)
				else:
					sm.set_shader_parameter(&"has_albedo_tex", false)
				sm.set_shader_parameter(&"has_opacity_tex", false)
				sm.set_shader_parameter(&"use_alpha_scissor", use_scissor)
				sm.set_shader_parameter(&"alpha_scissor_threshold", scissor_thresh)
				sm.set_shader_parameter(&"albedo_color", base_color)
				sm.set_shader_parameter(&"specular_power", specular_power)
				sm.set_shader_parameter(&"hit_flash", 0.0)
				mi.set_surface_override_material(s, sm)
			else:
				var std: StandardMaterial3D = (base_mat.duplicate() as StandardMaterial3D) if (base_mat is StandardMaterial3D) else StandardMaterial3D.new()
				if final_tex != null:
					std.albedo_texture = final_tex
				std.albedo_color = base_color
				std.cull_mode = BaseMaterial3D.CULL_DISABLED if two_sided else BaseMaterial3D.CULL_BACK
				if use_scissor:
					std.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
					std.alpha_scissor_threshold = scissor_thresh
				var clamped_spec := clampf(specular_power, 0.0, 1.0)
				std.roughness = lerpf(0.85, 0.25, clamped_spec)
				std.metallic = clampf(specular_power * 0.5, 0.0, 0.6)
				mi.set_surface_override_material(s, std)


static func _get_character_shader() -> Shader:
	if not _character_shader_tried:
		_character_shader_tried = true
		if ResourceLoader.exists(CHARACTER_SHADER_PATH):
			_character_shader = load(CHARACTER_SHADER_PATH) as Shader
	return _character_shader


static func _normalize_skin_overrides(overrides: Dictionary) -> Dictionary:
	var out: Dictionary = {}
	for k_var in overrides.keys():
		var raw_k := str(k_var).strip_edges().replace("\\", "/").to_lower()
		var val := str(overrides[k_var]).strip_edges().replace("\\", "/")
		if raw_k.is_empty() or val.is_empty():
			continue
		var base_k := raw_k.get_file()
		var stem_k := base_k.get_basename()
		out[raw_k] = val
		if not base_k.is_empty():
			out[base_k] = val
		if not stem_k.is_empty():
			out["stem:" + stem_k] = val
	return out


static func _resolve_vfs_texture_candidate(raw_path: String, gr2_dir: String) -> String:
	var norm := raw_path.strip_edges().replace("\\", "/")
	while norm.contains("//"):
		norm = norm.replace("//", "/")
	var lower := norm.to_lower()
	var base_name := lower.get_file()

	var candidates: Array[String] = []
	var has_drive: bool = lower.length() >= 2 and lower[1] == ":"

	# Relative to model directory first (exact EterGrnLib/Material.cpp SUPPORT_LOCAL_TEXTURE)
	if not gr2_dir.is_empty():
		if not has_drive:
			candidates.append(_simplify_vfs_path(gr2_dir.path_join(lower)))
		if not base_name.is_empty():
			candidates.append(_simplify_vfs_path(gr2_dir.path_join(base_name)))

	# VFS full path (d:/ymir work/...)
	candidates.append(_simplify_vfs_path(lower))
	if not has_drive and lower.begins_with("ymir work/"):
		candidates.append("d:/" + lower)
	var yw_pos: int = lower.find("ymir work/")
	if yw_pos >= 0:
		candidates.append("d:/" + lower.substr(yw_pos))

	for cand in candidates:
		if cand.is_empty():
			continue
		var hit := _probe_vfs_texture_with_ext_fallback(cand)
		if not hit.is_empty():
			return hit

	# Final fallback: VFS basename index lookup
	if not base_name.is_empty():
		var by_base := _lookup_texture_by_basename(base_name)
		if not by_base.is_empty():
			return by_base

	return ""


static func _probe_vfs_texture_with_ext_fallback(path: String) -> String:
	if VFS.file_exists(path):
		return path
	if path.ends_with(".tga"):
		var alt := path.substr(0, path.length() - 4) + ".dds"
		if VFS.file_exists(alt):
			return alt
	elif path.ends_with(".dds"):
		var alt := path.substr(0, path.length() - 4) + ".tga"
		if VFS.file_exists(alt):
			return alt
	return ""


static func _lookup_texture_by_basename(base_name_lower: String) -> String:
	if not _tex_basename_indexed:
		_tex_basename_indexed = true
		var dds_files: PackedStringArray = VFS.list_files("", ".dds")
		for f in dds_files:
			var bn := f.get_file().to_lower()
			if not _tex_basename_index.has(bn):
				_tex_basename_index[bn] = f
		var tga_files: PackedStringArray = VFS.list_files("", ".tga")
		for f in tga_files:
			var bn := f.get_file().to_lower()
			if not _tex_basename_index.has(bn):
				_tex_basename_index[bn] = f

	if _tex_basename_index.has(base_name_lower):
		return str(_tex_basename_index[base_name_lower])
	if base_name_lower.ends_with(".tga"):
		var alt := base_name_lower.substr(0, base_name_lower.length() - 4) + ".dds"
		if _tex_basename_index.has(alt):
			return str(_tex_basename_index[alt])
	elif base_name_lower.ends_with(".dds"):
		var alt := base_name_lower.substr(0, base_name_lower.length() - 4) + ".tga"
		if _tex_basename_index.has(alt):
			return str(_tex_basename_index[alt])
	return ""


static func _simplify_vfs_path(path: String) -> String:
	var p := path.strip_edges().replace("\\", "/").to_lower()
	var prefix := ""
	if p.length() >= 3 and p[1] == ":" and p[2] == "/":
		prefix = p.substr(0, 3)
		p = p.substr(3)
	var stack: Array[String] = []
	for seg in p.split("/", false):
		if seg == "." or seg.is_empty():
			continue
		if seg == "..":
			if not stack.is_empty():
				stack.pop_back()
		else:
			stack.append(seg)
	return prefix + "/".join(stack)


static func _sanitize_node_name(raw: String) -> String:
	var s := raw.strip_edges()
	if s.is_empty():
		return "Node"
	s = s.replace(":", "_").replace("/", "_").replace("@", "_").replace(".", "_").replace("\"", "_").replace("%", "_")
	return s


static func _norm_path(path: String) -> String:
	var p := path.strip_edges().replace("\\", "/").to_lower()
	while p.contains("//"):
		p = p.replace("//", "/")
	if p.begins_with("./"):
		p = p.substr(2)
	return p
