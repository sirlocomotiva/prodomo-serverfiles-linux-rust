class_name SpeedTreeBuilder
extends RefCounted
## Modern-only SpeedTree loader: legacy `.spt` VFS paths resolve through the
## manifest to converted `.glb` static meshes (bark + leaf surfaces with
## embedded textures) via AssetCache.load_glb_scene(). Surfaces merge into one
## cached ArrayMesh with node transforms baked; leaf surfaces keep the wind
## sway shader fed by the imported albedo, bark keeps its imported material.

const SPEED_TREE_SHADER_PATH := "res://shaders/speed_tree.gdshader"

static var _tree_mesh_cache: Dictionary = {} # norm_spt_path -> ArrayMesh (or null)
static var _speed_tree_shader: Shader = null
static var _speed_tree_shader_tried: bool = false


static func clear_caches() -> void:
	_tree_mesh_cache.clear()


static func _get_speed_tree_shader() -> Shader:
	if not _speed_tree_shader_tried:
		_speed_tree_shader_tried = true
		if ResourceLoader.exists(SPEED_TREE_SHADER_PATH):
			_speed_tree_shader = load(SPEED_TREE_SHADER_PATH) as Shader
	return _speed_tree_shader


## Builds (or returns cached) combined ArrayMesh for a SpeedTree asset.
static func build_tree_mesh(spt_path: String) -> ArrayMesh:
	var norm_path := _norm_path(spt_path)
	if norm_path.is_empty():
		return null

	if _tree_mesh_cache.has(norm_path):
		return _tree_mesh_cache[norm_path] as ArrayMesh

	var combined := _build_combined_mesh(norm_path)
	_tree_mesh_cache[norm_path] = combined
	return combined


## Instantiates a MeshInstance3D referencing the cached SpeedTree ArrayMesh.
static func instantiate_tree(spt_path: String, scale_factor: float = 1.0) -> MeshInstance3D:
	var tree_mesh := build_tree_mesh(spt_path)
	if tree_mesh == null:
		return null

	var mi := MeshInstance3D.new()
	var norm_path := _norm_path(spt_path)
	var base := norm_path.get_file().get_basename()
	mi.name = base if not base.is_empty() else "SpeedTree"
	mi.mesh = tree_mesh
	var clamped_scale: float = maxf(0.05, scale_factor)
	mi.scale = Vector3(clamped_scale, clamped_scale, clamped_scale)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	return mi

## Loads the converted tree `.glb` and merges every surface into one ArrayMesh
## with node transforms baked, adapting materials per surface kind.
static func _build_combined_mesh(norm_path: String) -> ArrayMesh:
	var packed: PackedScene = AssetCache.load_glb_scene(norm_path)
	if packed == null:
		return null
	var inst := packed.instantiate()
	if not (inst is Node3D):
		if inst != null:
			inst.free()
		return null
	var glb_root := inst as Node3D

	var sources: Array[MeshInstance3D] = []
	_collect_meshes_recursive(glb_root, sources)

	var combined := ArrayMesh.new()
	var added_surfaces := 0
	for mi in sources:
		if mi == null or mi.mesh == null:
			continue
		var rel_xf := _get_relative_transform(glb_root, mi)
		var mesh := mi.mesh
		for s in range(mesh.get_surface_count()):
			var arrays := mesh.surface_get_arrays(s)
			if (arrays[Mesh.ARRAY_VERTEX] as PackedVector3Array).is_empty():
				continue
			if not (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).is_empty() and (arrays[Mesh.ARRAY_INDEX] as PackedInt32Array).size() < 3:
				continue
			if rel_xf != Transform3D.IDENTITY:
				arrays = _bake_transform(arrays, rel_xf)
			combined.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
			var surf_idx := combined.get_surface_count() - 1
			var imported_mat: Material = mi.get_active_material(s)
			combined.surface_set_material(surf_idx, _adapt_surface_material(mi, s, imported_mat))
			added_surfaces += 1

	glb_root.free()
	if added_surfaces == 0:
		return null

	combined.resource_name = norm_path.get_file().get_basename()
	return combined


## Keeps bark PBR materials as imported; wraps leaf surfaces in the wind sway
## shader fed by the imported albedo texture.
static func _adapt_surface_material(mi: MeshInstance3D, surf_idx: int, imported_mat: Material) -> Material:
	var surf_name := ""
	if mi.mesh != null and surf_idx < mi.mesh.get_surface_count():
		surf_name = mi.mesh.surface_get_name(surf_idx)
	if _is_leaf_surface(String(mi.name), surf_name, imported_mat):
		return _create_leaf_material(_extract_albedo(imported_mat))
	if imported_mat != null:
		return imported_mat
	var bark := StandardMaterial3D.new()
	bark.albedo_color = Color(0.40, 0.30, 0.21, 1.0)
	bark.roughness = 0.92
	bark.metallic = 0.0
	bark.cull_mode = BaseMaterial3D.CULL_BACK
	return bark


static func _is_leaf_surface(mi_name: String, surf_name: String, mat: Material) -> bool:
	var n := (mi_name + " " + surf_name).to_lower()
	for kw in ["leaf", "leaves", "frond", "crown", "canopy", "foliage", "needle", "branchlets"]:
		if n.contains(kw):
			return true
	if mat is BaseMaterial3D:
		return (mat as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED
	return mat is ShaderMaterial


static func _extract_albedo(mat: Material) -> Texture2D:
	if mat is BaseMaterial3D:
		return (mat as BaseMaterial3D).albedo_texture
	if mat is ShaderMaterial:
		var t_var: Variant = (mat as ShaderMaterial).get_shader_parameter(&"albedo_tex")
		if t_var is Texture2D:
			return t_var as Texture2D
	return null


static func _create_leaf_material(base_tex: Texture2D) -> Material:
	var shader := _get_speed_tree_shader()
	if shader != null:
		var sm := ShaderMaterial.new()
		sm.shader = shader
		if base_tex != null:
			sm.set_shader_parameter(&"leaf_tex", base_tex)
			sm.set_shader_parameter(&"has_tex", true)
		else:
			sm.set_shader_parameter(&"has_tex", false)
		sm.set_shader_parameter(&"tint", Color.WHITE)
		sm.set_shader_parameter(&"wind_strength", 0.08)
		sm.set_shader_parameter(&"wind_speed", 1.6)
		sm.set_shader_parameter(&"alpha_cutoff", 0.33)
		return sm

	# Fallback StandardMaterial3D if shader resource is unavailable
	var std := StandardMaterial3D.new()
	if base_tex != null:
		std.albedo_texture = base_tex
		std.albedo_color = Color.WHITE
	else:
		std.albedo_color = Color(0.22, 0.44, 0.18, 1.0)
	std.cull_mode = BaseMaterial3D.CULL_DISABLED
	std.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	std.alpha_scissor_threshold = 0.33
	std.roughness = 0.9
	return std


## Returns a copy of the surface arrays with a node transform baked into
## vertices (and normals via the inverse-transpose basis).
static func _bake_transform(arrays: Array, xf: Transform3D) -> Array:
	var out := arrays.duplicate()
	var verts: PackedVector3Array = out[Mesh.ARRAY_VERTEX]
	for i in range(verts.size()):
		verts[i] = xf * verts[i]
	out[Mesh.ARRAY_VERTEX] = verts
	var normals: PackedVector3Array = out[Mesh.ARRAY_NORMAL]
	if normals.size() == verts.size() and not normals.is_empty():
		var nbasis := xf.basis.inverse().transposed()
		for i in range(normals.size()):
			normals[i] = (nbasis * normals[i]).normalized()
		out[Mesh.ARRAY_NORMAL] = normals
	return out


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


static func _norm_path(path: String) -> String:
	var p := path.strip_edges().replace("\\", "/").to_lower()
	while p.contains("//"):
		p = p.replace("//", "/")
	if p.begins_with("./"):
		p = p.substr(2)
	return p
