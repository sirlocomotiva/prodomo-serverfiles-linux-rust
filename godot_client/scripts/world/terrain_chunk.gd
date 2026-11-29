class_name TerrainChunk
extends Node3D
## Loads modern converted chunk PNGs via VFS.load_modern_terrain_chunk,
## builds splatted terrain & animated water meshes, and instantiates AreaData.txt buildings,
## foliage, ambient effects, and ambience sound sources.
## (Text AreaData/AreaAmbience flows are passthrough via VFS.read_text.)

const CHUNK_SIZE_M := 256.0
const CELL_SIZE_M := 2.0
const H_DIM := 129
const ATTR_DIM := 256
const WATER_DIM := 128
const SPLAT_DIM := 256
const MAX_TERRAIN_LAYERS := 64
const WATER_FRAME_MS := 70 # 70ms/frame = 14.3 FPS (MapOutdoorWater.cpp)

const ATTRIBUTE_BLOCK := 1
const ATTRIBUTE_WATER := 2
const ATTRIBUTE_BANPK := 4

const TERRAIN_SHADER_PATH := "res://shaders/terrain_splat.gdshader"
const WATER_SHADER_PATH := "res://shaders/water.gdshader"
const TREE_LOD_VISIBILITY_END_M := 180.0
const TREE_LOD_FADE_MARGIN_M := 20.0

var cx: int = 0
var cy: int = 0
var map_dir: String = ""
var heights: PackedFloat32Array = PackedFloat32Array()
var attrs: PackedByteArray = PackedByteArray()
var water_heights: PackedFloat32Array = PackedFloat32Array()
var active_layers: PackedInt32Array = PackedInt32Array()

var terrain_mesh_inst: MeshInstance3D = null
var water_mesh_inst: MeshInstance3D = null
var terrain_material: ShaderMaterial = null
var water_material: ShaderMaterial = null
var objects_root: Node3D = null

var collisions: Array[Dictionary] = []
var ambient_effects: Array[Dictionary] = []
var ambience_points: Array[Dictionary] = []

var _water_frames: Array[Texture2D] = []
var _water_frame_idx: int = -1
var _is_loaded: bool = false

static func _get_autoload(node_name: StringName) -> Node:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null(NodePath(node_name))



func load_chunk(
	p_map_dir: String,
	p_cx: int,
	p_cy: int,
	height_scale: float,
	tex_array: Texture2DArray,
	uv_scales: Array[Vector4],
	layer_count: int,
	prop_mgr: PropertyManager,
	water_frames: Array[Texture2D]
) -> bool:
	_clear_chunk()

	map_dir = p_map_dir.replace("\\", "/").trim_suffix("/")
	cx = p_cx
	cy = p_cy
	_water_frames = water_frames

	name = "Chunk_%d_%d" % [cx, cy]
	position = Vector3(float(cx) * CHUNK_SIZE_M, 0.0, float(cy) * CHUNK_SIZE_M)

	var chunk_id: int = cx * 1000 + cy
	var subdir: String = "%s/%06d/" % [map_dir, chunk_id]

	## Modern-only: converted chunk PNGs + water.json resolved via the manifest map.
	var vfs: Node = _get_autoload(&"VFS")
	if vfs == null:
		return false
	var data: Dictionary = vfs.call(&"load_modern_terrain_chunk", map_dir, cx, cy, height_scale)
	if not bool(data.get("ok", false)):
		return false
	var h_val: Variant = data.get("heights", PackedFloat32Array())
	if h_val is PackedFloat32Array:
		heights = h_val
	var a_val: Variant = data.get("attrs", PackedByteArray())
	if a_val is PackedByteArray:
		attrs = a_val
	var wh_val: Variant = data.get("water_heights", PackedFloat32Array())
	if wh_val is PackedFloat32Array:
		water_heights = wh_val
	var al_val: Variant = data.get("active_layers", PackedInt32Array())
	if al_val is PackedInt32Array:
		active_layers = al_val

	# 1. Build terrain mesh & splat shader material
	var terrain_mesh_dict: Dictionary = data.get("terrain_mesh", {})
	var terrain_mesh: ArrayMesh = _build_array_mesh(terrain_mesh_dict, false)
	if terrain_mesh != null:
		terrain_mesh_inst = MeshInstance3D.new()
		terrain_mesh_inst.name = "TerrainMesh"
		terrain_mesh_inst.mesh = terrain_mesh
		terrain_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

		var splat_shader: Shader = load(TERRAIN_SHADER_PATH) as Shader
		if splat_shader != null:
			terrain_material = ShaderMaterial.new()
			terrain_material.shader = splat_shader

			var idx_bytes: PackedByteArray = data.get("splat_indices_rgba", PackedByteArray())
			var w_bytes: PackedByteArray = data.get("splat_weights_rgba", PackedByteArray())
			if idx_bytes.size() == SPLAT_DIM * SPLAT_DIM * 4:
				var idx_img: Image = Image.create_from_data(
					SPLAT_DIM, SPLAT_DIM, false, Image.FORMAT_RGBA8, idx_bytes
				)
				terrain_material.set_shader_parameter(&"splat_indices", ImageTexture.create_from_image(idx_img))
			if w_bytes.size() == SPLAT_DIM * SPLAT_DIM * 4:
				var w_img: Image = Image.create_from_data(
					SPLAT_DIM, SPLAT_DIM, false, Image.FORMAT_RGBA8, w_bytes
				)
				terrain_material.set_shader_parameter(&"splat_weights", ImageTexture.create_from_image(w_img))

			if tex_array != null:
				terrain_material.set_shader_parameter(&"terrain_textures", tex_array)

			var padded_scales: Array[Vector4] = []
			padded_scales.resize(MAX_TERRAIN_LAYERS)
			for i in range(MAX_TERRAIN_LAYERS):
				if i < uv_scales.size():
					padded_scales[i] = uv_scales[i]
				else:
					padded_scales[i] = Vector4(4.0, 4.0, 0.0, 0.0)
			terrain_material.set_shader_parameter(&"tex_uv_scales", padded_scales)
			terrain_material.set_shader_parameter(&"layer_count", clampi(layer_count, 1, MAX_TERRAIN_LAYERS))
			terrain_material.set_shader_parameter(&"chunk_origin_x", position.x)
			terrain_material.set_shader_parameter(&"chunk_origin_z", position.z)

			var shadow_tex: Texture2D = _load_shadow_texture(subdir)
			if shadow_tex != null:
				terrain_material.set_shader_parameter(&"shadow_map", shadow_tex)
				terrain_material.set_shader_parameter(&"has_shadow_map", true)
			else:
				terrain_material.set_shader_parameter(&"has_shadow_map", false)

			terrain_mesh_inst.material_override = terrain_material

		add_child(terrain_mesh_inst)

	# 2. Build water mesh if present
	var water_mesh_dict: Dictionary = data.get("water_mesh", {})
	var water_positions: PackedVector3Array = water_mesh_dict.get("positions", PackedVector3Array())
	if not water_positions.is_empty():
		var water_mesh: ArrayMesh = _build_array_mesh(water_mesh_dict, true)
		if water_mesh != null:
			water_mesh_inst = MeshInstance3D.new()
			water_mesh_inst.name = "WaterMesh"
			water_mesh_inst.mesh = water_mesh
			water_mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

			var w_shader: Shader = load(WATER_SHADER_PATH) as Shader
			if w_shader != null:
				water_material = ShaderMaterial.new()
				water_material.shader = w_shader
				if not _water_frames.is_empty():
					_water_frame_idx = int(floor(float(Time.get_ticks_msec()) / float(WATER_FRAME_MS))) % _water_frames.size()
					water_material.set_shader_parameter(&"water_tex", _water_frames[_water_frame_idx])
				else:
					var ac_w: Node = _get_autoload(&"AssetCache")
					if ac_w != null and ac_w.has_method(&"get_fallback_texture"):
						water_material.set_shader_parameter(&"water_tex", ac_w.call(&"get_fallback_texture"))
				water_mesh_inst.material_override = water_material

			add_child(water_mesh_inst)

	# 3. Parse AreaData.txt & AreaAmbienceData.txt
	objects_root = Node3D.new()
	objects_root.name = "Objects"
	add_child(objects_root)

	_load_area_data(subdir + "areadata.txt", prop_mgr)
	_load_area_ambience(subdir + "areaambiencedata.txt", prop_mgr)

	_is_loaded = true
	return true


func _process(_delta: float) -> void:
	if water_material == null or _water_frames.is_empty():
		return
	var idx: int = int(floor(float(Time.get_ticks_msec()) / float(WATER_FRAME_MS))) % _water_frames.size()
	if idx != _water_frame_idx:
		_water_frame_idx = idx
		water_material.set_shader_parameter(&"water_tex", _water_frames[idx])


func is_chunk_loaded() -> bool:
	return _is_loaded


func set_terrain_visible(visible_flag: bool) -> void:
	if terrain_mesh_inst != null:
		terrain_mesh_inst.visible = visible_flag


func get_height_local(lx: float, lz: float) -> float:
	if heights.size() < H_DIM * H_DIM:
		return 0.0
	var fx: float = clampf(lx / CELL_SIZE_M, 0.0, float(H_DIM - 1))
	var fz: float = clampf(lz / CELL_SIZE_M, 0.0, float(H_DIM - 1))
	var x0: int = mini(int(floor(fx)), H_DIM - 2)
	var z0: int = mini(int(floor(fz)), H_DIM - 2)
	var tx: float = fx - float(x0)
	var tz: float = fz - float(z0)

	var row0: int = z0 * H_DIM
	var row1: int = (z0 + 1) * H_DIM
	var h00: float = heights[row0 + x0]
	var h10: float = heights[row0 + x0 + 1]
	var h01: float = heights[row1 + x0]
	var h11: float = heights[row1 + x0 + 1]

	var hx0: float = lerpf(h00, h10, tx)
	var hx1: float = lerpf(h01, h11, tx)
	return lerpf(hx0, hx1, tz)


func get_attr_local(lx: float, lz: float) -> int:
	if attrs.size() < ATTR_DIM * ATTR_DIM:
		return 0
	var ax: int = clampi(int(floor(lx)), 0, ATTR_DIM - 1)
	var az: int = clampi(int(floor(lz)), 0, ATTR_DIM - 1)
	return int(attrs[az * ATTR_DIM + ax])


func get_water_height_local(lx: float, lz: float) -> float:
	if water_heights.size() < WATER_DIM * WATER_DIM:
		return -10000.0
	var wx: int = clampi(int(floor(lx / CELL_SIZE_M)), 0, WATER_DIM - 1)
	var wz: int = clampi(int(floor(lz / CELL_SIZE_M)), 0, WATER_DIM - 1)
	return water_heights[wz * WATER_DIM + wx]


func get_collisions() -> Array:
	return collisions


func get_ambient_effects() -> Array[Dictionary]:
	return ambient_effects


func get_ambience_points() -> Array[Dictionary]:
	return ambience_points


func _clear_chunk() -> void:
	_is_loaded = false
	collisions.clear()
	ambient_effects.clear()
	ambience_points.clear()
	_water_frame_idx = -1

	if terrain_mesh_inst != null:
		terrain_mesh_inst.queue_free()
		terrain_mesh_inst = null
	if water_mesh_inst != null:
		water_mesh_inst.queue_free()
		water_mesh_inst = null
	if objects_root != null:
		objects_root.queue_free()
		objects_root = null
	terrain_material = null
	water_material = null


## Loads the optional modern `shadow.png` chunk overlay (manifest-resolved, may be absent).
func _load_shadow_texture(subdir: String) -> Texture2D:
	var ac: Node = _get_autoload(&"AssetCache")
	if ac == null or not ac.has_method(&"load_texture"):
		return null
	return ac.call(&"load_texture", subdir + "shadow.png", false, false) as Texture2D

func _build_array_mesh(mesh_dict: Dictionary, include_colors: bool) -> ArrayMesh:
	var positions: PackedVector3Array = mesh_dict.get("positions", PackedVector3Array())
	var indices: PackedInt32Array = mesh_dict.get("indices", PackedInt32Array())
	if positions.is_empty() or indices.is_empty():
		return null

	var normals: PackedVector3Array = mesh_dict.get("normals", PackedVector3Array())
	var uvs: PackedVector2Array = mesh_dict.get("uvs", PackedVector2Array())

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = positions
	if normals.size() == positions.size():
		arrays[Mesh.ARRAY_NORMAL] = normals
	if uvs.size() == positions.size():
		arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices

	if include_colors and mesh_dict.has("colors"):
		var raw_colors: PackedByteArray = mesh_dict.get("colors", PackedByteArray())
		if raw_colors.size() == positions.size() * 4:
			var colors := PackedColorArray()
			colors.resize(positions.size())
			const INV_255 := 1.0 / 255.0
			for i in range(positions.size()):
				var off: int = i * 4
				colors[i] = Color(
					float(raw_colors[off + 0]) * INV_255,
					float(raw_colors[off + 1]) * INV_255,
					float(raw_colors[off + 2]) * INV_255,
					float(raw_colors[off + 3]) * INV_255
				)
			arrays[Mesh.ARRAY_COLOR] = colors

	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _load_area_data(path: String, prop_mgr: PropertyManager) -> void:
	if prop_mgr == null:
		return
	var vfs: Node = _get_autoload(&"VFS")
	var txt: String = str(vfs.call(&"read_text", path)) if vfs != null else ""
	if txt.is_empty():
		return

	var parsed: Dictionary = TextFileLoader.parse_start_end_blocks(txt)
	var blocks: Array = parsed.get("blocks", [])

	for blk_v in blocks:
		if not (blk_v is Dictionary):
			continue
		var blk: Dictionary = blk_v
		var tokens: Array[String] = _flatten_block_lines(blk.get("lines", []))
		if tokens.size() < 4:
			continue

		var ox: float = float(tokens[0])
		var oy: float = float(tokens[1])
		var oz: float = float(tokens[2])
		var crc: int = int(tokens[3])

		var yaw_deg: float = 0.0
		var pitch_deg: float = 0.0
		var roll_deg: float = 0.0
		if tokens.size() > 4:
			var rot_tok: String = tokens[4]
			if rot_tok.contains("#"):
				var parts: PackedStringArray = rot_tok.split("#")
				if parts.size() >= 3:
					yaw_deg = float(parts[0])
					pitch_deg = float(parts[1])
					roll_deg = float(parts[2])
			else:
				roll_deg = float(rot_tok)

		var height_bias: float = 0.0
		if tokens.size() > 5:
			height_bias = float(tokens[5])

		var prop: Dictionary = prop_mgr.get_property(crc)
		if prop.is_empty():
			continue

		# Metin2 render space (ox, oy, oz) -> Godot world space (ox*0.01, (oz+bias)*0.01, -oy*0.01)
		var world_pos := Vector3(ox * 0.01, (oz + height_bias) * 0.01, -oy * 0.01)
		var local_pos: Vector3 = world_pos - position
		var obj_basis: Basis = (
			Basis(Vector3.UP, deg_to_rad(roll_deg))
			* Basis(Vector3.RIGHT, deg_to_rad(pitch_deg))
			* Basis(Vector3.BACK, deg_to_rad(-yaw_deg))
		)

		var prop_type: String = str(prop.get("property_type", "")).to_lower()
		match prop_type:
			"building", "dungeonblock":
				var model_file: String = str(prop.get("building_file", ""))
				if model_file.is_empty():
					model_file = str(prop.get("dungeon_block_file", ""))
				if not model_file.is_empty():
					## Modern-only: legacy .gr2 VFS path resolves through the manifest to .glb.
					var ac_b: Node = _get_autoload(&"AssetCache")
					var bldg_scene: PackedScene = ac_b.call(&"load_glb_scene", model_file) as PackedScene if ac_b != null else null
					if bldg_scene != null:
						var bldg: Node3D = bldg_scene.instantiate() as Node3D
						if bldg != null:
							bldg.position = local_pos
							bldg.basis = obj_basis
							objects_root.add_child(bldg)
						_record_mdatr_collisions(model_file, world_pos, obj_basis)

			"tree":
				var tree_file: String = str(prop.get("tree_file", ""))
				if not tree_file.is_empty():
					var tree_scale: float = _compute_tree_scale(prop, ox, oy)
					var tree_inst: Node3D = instantiate_tree_object(tree_file, local_pos, obj_basis, tree_scale)
					if tree_inst != null:
						objects_root.add_child(tree_inst)
			"effect":
				var effect_file: String = str(prop.get("effect_file", ""))
				if not effect_file.is_empty():
					ambient_effects.append({
						"effect_file": effect_file,
						"position": world_pos,
						"rotation_deg": Vector3(pitch_deg, roll_deg, yaw_deg),
					})

			"ambience":
				_append_ambience_point(prop, world_pos, 15.0, 0.5)


func _load_area_ambience(path: String, prop_mgr: PropertyManager) -> void:
	if prop_mgr == null:
		return
	var vfs: Node = _get_autoload(&"VFS")
	var txt: String = str(vfs.call(&"read_text", path)) if vfs != null else ""
	if txt.is_empty():
		return

	var parsed: Dictionary = TextFileLoader.parse_start_end_blocks(txt)
	var blocks: Array = parsed.get("blocks", [])

	for blk_v in blocks:
		if not (blk_v is Dictionary):
			continue
		var blk: Dictionary = blk_v
		var tokens: Array[String] = _flatten_block_lines(blk.get("lines", []))
		if tokens.size() < 5:
			continue

		var ox: float = float(tokens[0])
		var oy: float = float(tokens[1])
		var oz: float = float(tokens[2])
		var crc: int = int(tokens[3])
		var range_m: float = float(tokens[4]) * 0.01
		var max_vol_pct: float = float(tokens[5]) if tokens.size() >= 6 else 0.5

		var prop: Dictionary = prop_mgr.get_property(crc)
		if prop.is_empty():
			continue

		var world_pos := Vector3(ox * 0.01, oz * 0.01, -oy * 0.01)
		_append_ambience_point(prop, world_pos, maxf(range_m, 2.0), clampf(max_vol_pct, 0.0, 1.0))


func _append_ambience_point(prop: Dictionary, world_pos: Vector3, range_m: float, max_vol_pct: float) -> void:
	var files: Array = prop.get("ambience_files", [])
	if files.is_empty():
		return
	ambience_points.append({
		"position": world_pos,
		"range_m": range_m,
		"max_vol_pct": max_vol_pct,
		"files": files,
		"play_type": str(prop.get("play_type", "LOOP")).to_upper(),
		"interval": float(prop.get("play_interval", 5.0)),
		"interval_var": float(prop.get("play_interval_variation", 2.0)),
		"next_play_time": 0.0,
	})


func _record_mdatr_collisions(model_file: String, world_pos: Vector3, obj_basis: Basis) -> void:
	var mdatr_path: String = _replace_extension(model_file, ".mdatr")
	var vfs: Node = _get_autoload(&"VFS")
	if vfs == null or not bool(vfs.call(&"file_exists", mdatr_path)):
		return
	var ac: Node = _get_autoload(&"AssetCache")
	if ac == null or not ac.has_method(&"load_mdatr_data"):
		return
	var mdatr: Dictionary = ac.call(&"load_mdatr_data", mdatr_path)
	if not bool(mdatr.get("ok", false)):
		return

	var col_list: Array = mdatr.get("collisions", [])
	var hverts: PackedVector3Array = mdatr.get("height_verts", PackedVector3Array())
	if col_list.is_empty() and hverts.is_empty():
		return
	collisions.append({
		"mdatr": mdatr,
		"transform": Transform3D(obj_basis, world_pos),
	})


static func _compute_tree_scale(prop: Dictionary, ox: float, oy: float) -> float:
	var raw_size: float = float(prop.get("tree_size", 0.0))
	var raw_var: float = float(prop.get("tree_variance", 0.0))
	var base_scale: float = 1.0
	if raw_size > 10.0:
		base_scale = clampf(raw_size / 1000.0, 0.55, 2.2)
	elif raw_size > 0.05:
		base_scale = clampf(raw_size, 0.55, 2.2)

	var var_ratio: float = 0.0
	if raw_size > 0.01 and raw_var > 0.0:
		var_ratio = clampf(raw_var / raw_size, 0.0, 0.18)

	if var_ratio > 0.001:
		var h: int = hash(Vector2i(int(ox), int(oy)))
		var norm: float = (float(h & 0xFFFF) / 32767.5) - 1.0
		base_scale = clampf(base_scale * (1.0 + norm * var_ratio), 0.45, 2.5)
	return base_scale


## Instantiates a world tree via SpeedTreeBuilder (speed_tree.gdshader wind sway + shared
## ArrayMesh cache) with AssetCache.load_glb_scene fallback, and configures distance LOD.
static func instantiate_tree_object(
	tree_file: String,
	local_pos: Vector3,
	obj_basis: Basis,
	tree_scale: float
) -> Node3D:
	var tree_inst: Node3D = SpeedTreeBuilder.instantiate_tree(tree_file, tree_scale)
	if tree_inst == null:
		var ac: Node = _get_autoload(&"AssetCache")
		var tree_scene: PackedScene = ac.call(&"load_glb_scene", tree_file) as PackedScene if ac != null else null
		if tree_scene != null:
			tree_inst = tree_scene.instantiate() as Node3D
	if tree_inst == null:
		return null
	tree_inst.position = local_pos
	tree_inst.basis = obj_basis.scaled(Vector3.ONE * maxf(0.05, tree_scale))
	_apply_tree_lod(tree_inst)
	return tree_inst


static func _apply_tree_lod(node: Node) -> void:
	if node is MeshInstance3D:
		var mi: MeshInstance3D = node as MeshInstance3D
		mi.visibility_range_end = TREE_LOD_VISIBILITY_END_M
		mi.visibility_range_end_margin = TREE_LOD_FADE_MARGIN_M
		mi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF
	for child in node.get_children():
		_apply_tree_lod(child)


static func _flatten_block_lines(lines: Array) -> Array[String]:
	var out: Array[String] = []
	for line_v in lines:
		if line_v is Array:
			for tok in line_v:
				out.append(str(tok))
	return out


static func _replace_extension(path: String, new_ext: String) -> String:
	var norm: String = path.replace("\\", "/")
	var dot: int = norm.rfind(".")
	var slash: int = norm.rfind("/")
	if dot > slash:
		return norm.substr(0, dot) + new_ext
	return norm + new_ext
