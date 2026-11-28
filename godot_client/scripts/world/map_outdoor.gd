class_name MapOutdoor
extends Node3D
## Outdoor Map Manager & 3x3 Streaming Engine (port of GameLib/MapOutdoor + MapManager).
## Discovers all maps from atlasinfo.txt & VFS Setting.txt folders, builds unified
## Texture2DArray terrain splat atlases, loads 30-frame water flipbooks, streams a 3x3
## TerrainChunk window around the player, and serves terrain height/attr/raypick queries.

signal map_loaded(meta: Dictionary)
signal chunk_loaded(cx: int, cy: int, chunk: TerrainChunk)
signal chunk_unloaded(cx: int, cy: int)

const CHUNK_SIZE_M := 256.0
const TERRAIN_H_DIM := 129
const TERRAIN_CELL_M := 2.0
const AROUND_RADIUS := 1 # 3x3 window = AROUND_AREA_NUM = 9
const MAX_CHUNKS_PER_FRAME := 2
const TEX_LAYER_SIZE := 256
const MAX_TERRAIN_LAYERS := 64
const ATTRIBUTE_BLOCK := 1
const ATTRIBUTE_WATER := 2
const ATTRIBUTE_BANPK := 4

var map_catalog: Dictionary = {} # lower_map_name -> {name, base_x, base_y, size_x, size_y, dir}
var current_map_name: String = ""
var current_map_dir: String = ""
var map_size_x: int = 0
var map_size_y: int = 0
var map_width_m: float = 0.0
var map_depth_m: float = 0.0
var height_scale: float = 0.5
var base_x: int = 0
var base_y: int = 0
var terrain_visible: bool = true
var environment_path: String = ""

var skybox_env: SkyboxEnvironment = null
var property_manager: PropertyManager = null
var loaded_chunks: Dictionary = {} # Vector2i -> TerrainChunk

var _chunks_root: Node3D = null
var _pending_chunks: Array[Vector2i] = []
var _last_center_chunk: Vector2i = Vector2i(-9999, -9999)
var _tex_array: Texture2DArray = null
var _uv_scales: Array[Vector4] = []
var _layer_count: int = 1
var _water_frames: Array[Texture2D] = []
var _minimap_cache: Dictionary = {} # Vector2i -> Texture2D
var _catalog_built: bool = false


func _ready() -> void:
	_ensure_chunks_root()
	if VFS and VFS.is_ready:
		build_map_catalog()
	elif VFS:
		VFS.packs_initialized.connect(_on_packs_initialized)


func _on_packs_initialized(_count: int, _dir: String) -> void:
	build_map_catalog()


func _ensure_chunks_root() -> void:
	if _chunks_root == null:
		_chunks_root = Node3D.new()
		_chunks_root.name = "Chunks"
		add_child(_chunks_root)


func build_map_catalog() -> void:
	map_catalog.clear()

	# 1. Parse atlasinfo.txt from standard Metin2 locations
	var atlas_candidates: Array[String] = [
		"atlasinfo.txt",
		"locale/common/atlasinfo.txt",
		"locale/ro/atlasinfo.txt",
		"locale/en/atlasinfo.txt",
	]
	for ap in atlas_candidates:
		var txt: String = VFS.read_text(ap)
		if txt.is_empty():
			continue
		for raw_line in txt.split("\n"):
			var line: String = raw_line.strip_edges()
			if line.is_empty() or line.begins_with("#") or line.begins_with("//"):
				continue
			var tokens: PackedStringArray = line.replace("\t", " ").split(" ", false)
			if tokens.size() < 5:
				continue
			var mname: String = tokens[0].strip_edges()
			var key: String = mname.to_lower()
			if not map_catalog.has(key):
				map_catalog[key] = {
					"name": mname,
					"base_x": int(tokens[1]),
					"base_y": int(tokens[2]),
					"size_x": maxi(1, int(tokens[3])),
					"size_y": maxi(1, int(tokens[4])),
					"dir": "",
				}

	# 2. Scan all asset folders containing setting.txt (season1, season2, etc.)
	var setting_files: PackedStringArray = VFS.list_files("", "/setting.txt")
	for sf in setting_files:
		var norm: String = sf.replace("\\", "/")
		var folder: String = norm.get_base_dir()
		if folder.is_empty():
			continue
		var short_name: String = folder.get_file()
		var key: String = short_name.to_lower()
		var full_key: String = folder.to_lower()

		if map_catalog.has(key):
			var entry: Dictionary = map_catalog[key]
			if str(entry.get("dir", "")).is_empty():
				entry["dir"] = folder
		elif map_catalog.has(full_key):
			var entry2: Dictionary = map_catalog[full_key]
			if str(entry2.get("dir", "")).is_empty():
				entry2["dir"] = folder
		else:
			var meta_sz := _peek_setting_size(norm)
			map_catalog[key] = {
				"name": short_name,
				"base_x": int(meta_sz.get("base_x", 0)),
				"base_y": int(meta_sz.get("base_y", 0)),
				"size_x": maxi(1, int(meta_sz.get("size_x", 4))),
				"size_y": maxi(1, int(meta_sz.get("size_y", 4))),
				"dir": folder,
			}

	_catalog_built = true


func get_all_map_names() -> PackedStringArray:
	if not _catalog_built:
		build_map_catalog()
	var names: Array[String] = []
	for k in map_catalog.keys():
		var entry: Dictionary = map_catalog[k]
		names.append(str(entry.get("name", str(k))))
	names.sort()
	return PackedStringArray(names)


func load_map(map_name: String) -> Dictionary:
	_ensure_chunks_root()
	if not _catalog_built:
		build_map_catalog()

	clear_chunks()
	_minimap_cache.clear()
	_last_center_chunk = Vector2i(-9999, -9999)

	# Auto-locate sibling SkyboxEnvironment if not explicitly wired
	if skybox_env == null and get_parent() != null:
		for sib in get_parent().get_children():
			if sib is SkyboxEnvironment:
				skybox_env = sib
				break

	# Ensure PropertyManager is loaded once
	if property_manager == null:
		property_manager = PropertyManager.new()
		property_manager.load_all_properties()

	var resolved_dir: String = _resolve_map_dir(map_name)
	current_map_name = map_name
	current_map_dir = resolved_dir

	var catalog_entry: Dictionary = map_catalog.get(map_name.to_lower(), {})
	height_scale = 0.5
	map_size_x = maxi(1, int(catalog_entry.get("size_x", 4)))
	map_size_y = maxi(1, int(catalog_entry.get("size_y", 4)))
	base_x = int(catalog_entry.get("base_x", 0))
	base_y = int(catalog_entry.get("base_y", 0))
	terrain_visible = true

	var textureset_path: String = ""
	var env_name: String = ""

	# Parse <map_dir>/Setting.txt
	var setting_txt: String = VFS.read_text(current_map_dir + "/setting.txt")
	if not setting_txt.is_empty():
		for raw_line in setting_txt.split("\n"):
			var tokens: Array[String] = TextFileLoader.tokenize_line(raw_line)
			if tokens.size() < 2:
				continue
			match tokens[0].to_lower():
				"heightscale":
					height_scale = float(tokens[1])
				"mapsize":
					if tokens.size() >= 3:
						map_size_x = maxi(1, int(tokens[1]))
						map_size_y = maxi(1, int(tokens[2]))
				"baseposition":
					if tokens.size() >= 3:
						base_x = int(tokens[1])
						base_y = int(tokens[2])
				"textureset":
					textureset_path = tokens[1]
				"environment":
					env_name = tokens[1]
				"terrainvisible":
					terrain_visible = int(tokens[1]) != 0

	map_width_m = float(map_size_x) * CHUNK_SIZE_M
	map_depth_m = float(map_size_y) * CHUNK_SIZE_M

	# Load TextureSet into unified 256x256 RGBA8 Texture2DArray
	_load_texture_set(textureset_path)

	# Load 30-frame water flipbook once
	if _water_frames.is_empty():
		_load_water_frames()

	# Resolve & apply .msenv environment
	environment_path = _resolve_env_path(current_map_dir, map_name, env_name)
	if skybox_env != null:
		skybox_env.load_msenv(environment_path)

	var spawn_x: float = map_width_m * 0.5
	var spawn_z: float = map_depth_m * 0.5
	var spawn_y: float = _sample_raw_height(spawn_x, spawn_z)
	var default_spawn := Vector3(spawn_x, spawn_y, spawn_z)

	var meta: Dictionary = {
		"name": current_map_name,
		"dir": current_map_dir,
		"size_x": map_size_x,
		"size_y": map_size_y,
		"width_m": map_width_m,
		"depth_m": map_depth_m,
		"height_scale": height_scale,
		"base_x": base_x,
		"base_y": base_y,
		"default_spawn": default_spawn,
		"environment": environment_path,
	}
	map_loaded.emit(meta)
	return meta


func preload_around(focus_pos: Vector3) -> void:
	if current_map_dir.is_empty():
		return
	var center := Vector2i(
		int(floor(focus_pos.x / CHUNK_SIZE_M)),
		int(floor(focus_pos.z / CHUNK_SIZE_M))
	)
	_last_center_chunk = center
	_pending_chunks.clear()

	var desired: Dictionary = _build_desired_window(center)
	_unload_outside_window(desired)

	var ordered: Array[Vector2i] = _sort_coords_by_distance(desired.keys(), center)
	for coord in ordered:
		if not loaded_chunks.has(coord):
			_instantiate_chunk(coord.x, coord.y)

	if skybox_env != null:
		skybox_env.set_snow_focus(focus_pos)


func update_streaming(focus_pos: Vector3) -> void:
	if current_map_dir.is_empty():
		return

	if skybox_env != null:
		skybox_env.set_snow_focus(focus_pos)

	var center := Vector2i(
		int(floor(focus_pos.x / CHUNK_SIZE_M)),
		int(floor(focus_pos.z / CHUNK_SIZE_M))
	)
	if center != _last_center_chunk:
		_last_center_chunk = center
		var desired: Dictionary = _build_desired_window(center)
		_unload_outside_window(desired)

		var missing: Array[Vector2i] = []
		for coord_v in desired.keys():
			var coord: Vector2i = coord_v
			if not loaded_chunks.has(coord):
				missing.append(coord)
		_pending_chunks = _sort_coords_by_distance(missing, center)

	var budget: int = MAX_CHUNKS_PER_FRAME
	while budget > 0 and not _pending_chunks.is_empty():
		var next_coord: Vector2i = _pending_chunks.pop_front()
		if not loaded_chunks.has(next_coord):
			_instantiate_chunk(next_coord.x, next_coord.y)
			budget -= 1


func clear_chunks() -> void:
	_pending_chunks.clear()
	for coord_v in loaded_chunks.keys():
		var coord: Vector2i = coord_v
		var chunk: TerrainChunk = loaded_chunks[coord]
		if chunk != null:
			chunk.queue_free()
		chunk_unloaded.emit(coord.x, coord.y)
	loaded_chunks.clear()


func get_height(wx: float, wz: float) -> float:
	var cx: int = int(floor(wx / CHUNK_SIZE_M))
	var cy: int = int(floor(wz / CHUNK_SIZE_M))
	var key := Vector2i(cx, cy)
	if not loaded_chunks.has(key):
		return 0.0
	var chunk: TerrainChunk = loaded_chunks[key]
	return chunk.get_height_local(wx - float(cx) * CHUNK_SIZE_M, wz - float(cy) * CHUNK_SIZE_M)


func get_attr(wx: float, wz: float) -> int:
	if wx < 0.0 or wz < 0.0 or wx >= map_width_m or wz >= map_depth_m:
		return ATTRIBUTE_BLOCK
	var cx: int = int(floor(wx / CHUNK_SIZE_M))
	var cy: int = int(floor(wz / CHUNK_SIZE_M))
	var key := Vector2i(cx, cy)
	if not loaded_chunks.has(key):
		return 0
	var chunk: TerrainChunk = loaded_chunks[key]
	return chunk.get_attr_local(wx - float(cx) * CHUNK_SIZE_M, wz - float(cy) * CHUNK_SIZE_M)


func is_blocked(wx: float, wz: float) -> bool:
	if wx < 0.0 or wz < 0.0 or wx >= map_width_m or wz >= map_depth_m:
		return true
	return (get_attr(wx, wz) & ATTRIBUTE_BLOCK) != 0


func is_water(wx: float, wz: float) -> bool:
	if (get_attr(wx, wz) & ATTRIBUTE_WATER) != 0:
		return true
	var cx: int = int(floor(wx / CHUNK_SIZE_M))
	var cy: int = int(floor(wz / CHUNK_SIZE_M))
	var key := Vector2i(cx, cy)
	if not loaded_chunks.has(key):
		return false
	var chunk: TerrainChunk = loaded_chunks[key]
	var lx: float = wx - float(cx) * CHUNK_SIZE_M
	var lz: float = wz - float(cy) * CHUNK_SIZE_M
	var wh: float = chunk.get_water_height_local(lx, lz)
	return wh > -9000.0 and wh > chunk.get_height_local(lx, lz)


func is_safe_zone(wx: float, wz: float) -> bool:
	return (get_attr(wx, wz) & ATTRIBUTE_BANPK) != 0


func raycast_terrain(origin: Vector3, dir: Vector3, max_dist: float = 120.0) -> Dictionary:
	var n_dir: Vector3 = dir.normalized()
	if n_dir.length_squared() < 0.5 or loaded_chunks.is_empty():
		return {"hit": false, "position": Vector3.ZERO, "distance": 0.0}

	var t: float = 0.0
	var prev_t: float = 0.0
	var had_above := false

	while t <= max_dist:
		var p: Vector3 = origin + n_dir * t
		var cx: int = int(floor(p.x / CHUNK_SIZE_M))
		var cy: int = int(floor(p.z / CHUNK_SIZE_M))
		var key := Vector2i(cx, cy)

		if loaded_chunks.has(key):
			var chunk: TerrainChunk = loaded_chunks[key]
			var th: float = chunk.get_height_local(
				p.x - float(cx) * CHUNK_SIZE_M,
				p.z - float(cy) * CHUNK_SIZE_M
			)
			var diff: float = p.y - th
			if diff <= 0.0:
				var lo: float = prev_t if had_above else maxf(0.0, t - 1.0)
				var hi: float = t
				for _iter in range(8):
					var mid: float = (lo + hi) * 0.5
					var mp: Vector3 = origin + n_dir * mid
					var mh: float = get_height(mp.x, mp.z)
					if mp.y <= mh:
						hi = mid
					else:
						lo = mid
				var hit_t: float = (lo + hi) * 0.5
				var hit_pos: Vector3 = origin + n_dir * hit_t
				hit_pos.y = get_height(hit_pos.x, hit_pos.z)
				return {"hit": true, "position": hit_pos, "distance": hit_t}

			had_above = true
			prev_t = t
			t += clampf(0.25 + diff * 0.22, 0.25, 2.5)
		else:
			prev_t = t
			t += 2.0

	return {"hit": false, "position": Vector3.ZERO, "distance": 0.0}


func get_minimap_tile(cx: int, cy: int) -> Texture2D:
	var key := Vector2i(cx, cy)
	if _minimap_cache.has(key):
		return _minimap_cache[key]
	if current_map_dir.is_empty() or cx < 0 or cy < 0 or cx >= map_size_x or cy >= map_size_y:
		return null
	var chunk_id: int = cx * 1000 + cy
	var path: String = "%s/%06d/minimap.dds" % [current_map_dir, chunk_id]
	var tex: Texture2D = AssetCache.load_texture(path, false, false)
	_minimap_cache[key] = tex
	return tex


func get_active_collisions() -> Array:
	var all_cols: Array = []
	for chunk_v in loaded_chunks.values():
		var chunk: TerrainChunk = chunk_v
		if chunk != null:
			all_cols.append_array(chunk.get_collisions())
	return all_cols


func _build_desired_window(center: Vector2i) -> Dictionary:
	var desired: Dictionary = {}
	var min_x: int = maxi(center.x - AROUND_RADIUS, 0)
	var max_x: int = mini(center.x + AROUND_RADIUS, maxi(map_size_x - 1, 0))
	var min_y: int = maxi(center.y - AROUND_RADIUS, 0)
	var max_y: int = mini(center.y + AROUND_RADIUS, maxi(map_size_y - 1, 0))
	for cy in range(min_y, max_y + 1):
		for cx in range(min_x, max_x + 1):
			desired[Vector2i(cx, cy)] = true
	return desired


func _unload_outside_window(desired: Dictionary) -> void:
	var to_remove: Array[Vector2i] = []
	for coord_v in loaded_chunks.keys():
		var coord: Vector2i = coord_v
		if not desired.has(coord):
			to_remove.append(coord)
	for coord in to_remove:
		var chunk: TerrainChunk = loaded_chunks[coord]
		loaded_chunks.erase(coord)
		if chunk != null:
			chunk.queue_free()
		chunk_unloaded.emit(coord.x, coord.y)


func _instantiate_chunk(cx: int, cy: int) -> void:
	var chunk := TerrainChunk.new()
	var ok: bool = chunk.load_chunk(
		current_map_dir,
		cx,
		cy,
		height_scale,
		_tex_array,
		_uv_scales,
		_layer_count,
		property_manager,
		_water_frames
	)
	if not ok:
		chunk.queue_free()
		return
	chunk.set_terrain_visible(terrain_visible)
	_chunks_root.add_child(chunk)
	loaded_chunks[Vector2i(cx, cy)] = chunk
	chunk_loaded.emit(cx, cy, chunk)


func _load_texture_set(textureset_path: String) -> void:
	_uv_scales.clear()
	_tex_array = null
	_layer_count = 1

	var resolved: String = _resolve_textureset_path(textureset_path)
	var entries: Dictionary = {} # 1-based layer idx -> {path, scale: Vector4}
	var max_idx: int = 0

	if not resolved.is_empty():
		var txt: String = VFS.read_text(resolved)
		if not txt.is_empty():
			var parsed: Dictionary = TextFileLoader.parse_start_end_blocks(txt)
			var blocks: Array = parsed.get("blocks", [])
			var seq_idx: int = 1
			for blk_v in blocks:
				if not (blk_v is Dictionary):
					continue
				var blk: Dictionary = blk_v
				var blk_name: String = str(blk.get("name", "")).to_lower()
				var layer_idx: int = seq_idx
				if blk_name.begins_with("texture"):
					var num_str: String = blk_name.substr(7)
					if num_str.is_valid_int():
						layer_idx = int(num_str)
				seq_idx += 1

				if layer_idx < 1 or layer_idx >= MAX_TERRAIN_LAYERS:
					continue

				var flat: Array[String] = []
				for line_v in blk.get("lines", []):
					if line_v is Array:
						for tok in line_v:
							flat.append(str(tok))
				if flat.is_empty():
					continue

				var tex_path: String = flat[0]
				var u_scale: float = float(flat[1]) if flat.size() > 1 else 4.0
				var v_scale: float = float(flat[2]) if flat.size() > 2 else 4.0
				var u_off: float = float(flat[3]) if flat.size() > 3 else 0.0
				var v_off: float = float(flat[4]) if flat.size() > 4 else 0.0
				if absf(u_scale) < 0.001:
					u_scale = 4.0
				if absf(v_scale) < 0.001:
					v_scale = 4.0

				entries[layer_idx] = {
					"path": tex_path,
					"uv_scale": Vector4(u_scale, v_scale, u_off, v_off),
				}
				max_idx = maxi(max_idx, layer_idx)

	var total_layers: int = clampi(max_idx + 1, 2, MAX_TERRAIN_LAYERS)
	var fallback_img: Image = _create_fallback_terrain_image()

	var images: Array[Image] = []
	images.resize(total_layers)
	_uv_scales.resize(total_layers)

	for idx in range(1, total_layers):
		if entries.has(idx):
			var info: Dictionary = entries[idx]
			var raw_img: Image = AssetCache.load_image(str(info["path"]), false)
			images[idx] = _normalize_terrain_layer(raw_img, fallback_img)
			_uv_scales[idx] = info["uv_scale"]
		else:
			images[idx] = fallback_img.duplicate()
			_uv_scales[idx] = Vector4(4.0, 4.0, 0.0, 0.0)

	# Layer 0 = Metin2 TextureSet eraser slot -> copy layer 1 so index 0 blends seamlessly
	images[0] = images[1].duplicate() if total_layers > 1 else fallback_img.duplicate()
	_uv_scales[0] = _uv_scales[1] if total_layers > 1 else Vector4(4.0, 4.0, 0.0, 0.0)

	var arr := Texture2DArray.new()
	if arr.create_from_images(images) == OK:
		_tex_array = arr
		_layer_count = total_layers
	else:
		push_warning("MapOutdoor: Failed to build Texture2DArray for %s" % resolved)
		_layer_count = 1


func _load_water_frames() -> void:
	_water_frames.clear()
	for i in range(1, 31):
		var path: String = "d:/ymir work/special/water/%02d.dds" % i
		var tex: Texture2D = AssetCache.load_texture(path, false, true)
		if tex != null:
			_water_frames.append(tex)


func _resolve_map_dir(map_name: String) -> String:
	var key: String = map_name.replace("\\", "/").trim_suffix("/").to_lower()
	if map_catalog.has(key):
		var entry: Dictionary = map_catalog[key]
		var d: String = str(entry.get("dir", ""))
		if not d.is_empty():
			return d

	var candidates: Array[String] = [
		key,
		"season1/" + key,
		"season2/" + key,
		"map/" + key,
		"ymir work/map/" + key,
	]
	for c in candidates:
		if VFS.file_exists(c + "/setting.txt"):
			return c
	return key


func _resolve_textureset_path(raw_path: String) -> String:
	var norm: String = raw_path.strip_edges().replace("\\", "/").to_lower()
	if norm.is_empty():
		return ""
	if VFS.file_exists(norm):
		return norm
	if not norm.begins_with("textureset/"):
		var prefixed: String = "textureset/" + norm
		if VFS.file_exists(prefixed):
			return prefixed
	var fname: String = norm.get_file()
	if VFS.file_exists("textureset/" + fname):
		return "textureset/" + fname
	return norm


func _resolve_env_path(map_dir: String, map_name: String, env_name: String) -> String:
	var clean_env: String = env_name.strip_edges().replace("\\", "/")
	if not clean_env.is_empty():
		var local_path: String = map_dir + "/" + clean_env
		if VFS.file_exists(local_path):
			return local_path
		if VFS.file_exists(clean_env):
			return clean_env
		var global_path: String = "d:/ymir work/environment/" + clean_env
		if VFS.file_exists(global_path):
			return global_path

	if map_name.length() >= 2:
		var suffix_env: String = "d:/ymir work/environment/" + map_name.substr(map_name.length() - 2).to_lower() + ".msenv"
		if VFS.file_exists(suffix_env):
			return suffix_env

	if VFS.file_exists("d:/ymir work/environment/a1.msenv"):
		return "d:/ymir work/environment/a1.msenv"
	return ""


## Samples spawn height from the modern converted chunk (manifest-resolved, no raw reads).
func _sample_raw_height(wx: float, wz: float) -> float:
	if current_map_dir.is_empty():
		return 0.0
	var cx: int = clampi(int(floor(wx / CHUNK_SIZE_M)), 0, maxi(map_size_x - 1, 0))
	var cy: int = clampi(int(floor(wz / CHUNK_SIZE_M)), 0, maxi(map_size_y - 1, 0))
	var data: Dictionary = VFS.load_modern_terrain_chunk(current_map_dir, cx, cy, height_scale)
	if not bool(data.get("ok", false)):
		return 0.0
	var heights: PackedFloat32Array = data.get("heights", PackedFloat32Array())
	if heights.size() < TERRAIN_H_DIM * TERRAIN_H_DIM:
		return 0.0
	var lx: float = wx - float(cx) * CHUNK_SIZE_M
	var lz: float = wz - float(cy) * CHUNK_SIZE_M
	var fx: float = clampf(lx / TERRAIN_CELL_M, 0.0, float(TERRAIN_H_DIM - 1))
	var fz: float = clampf(lz / TERRAIN_CELL_M, 0.0, float(TERRAIN_H_DIM - 1))
	var x0: int = mini(int(floor(fx)), TERRAIN_H_DIM - 2)
	var z0: int = mini(int(floor(fz)), TERRAIN_H_DIM - 2)
	var tx: float = fx - float(x0)
	var tz: float = fz - float(z0)
	var h00: float = heights[z0 * TERRAIN_H_DIM + x0]
	var h10: float = heights[z0 * TERRAIN_H_DIM + x0 + 1]
	var h01: float = heights[(z0 + 1) * TERRAIN_H_DIM + x0]
	var h11: float = heights[(z0 + 1) * TERRAIN_H_DIM + x0 + 1]
	return lerpf(lerpf(h00, h10, tx), lerpf(h01, h11, tx), tz)


func _peek_setting_size(setting_path: String) -> Dictionary:
	var res := {"size_x": 4, "size_y": 4, "base_x": 0, "base_y": 0}
	var txt: String = VFS.read_text(setting_path)
	if txt.is_empty():
		return res
	for raw_line in txt.split("\n"):
		var tokens: Array[String] = TextFileLoader.tokenize_line(raw_line)
		if tokens.size() < 3:
			continue
		var k: String = tokens[0].to_lower()
		if k == "mapsize":
			res["size_x"] = maxi(1, int(tokens[1]))
			res["size_y"] = maxi(1, int(tokens[2]))
		elif k == "baseposition":
			res["base_x"] = int(tokens[1])
			res["base_y"] = int(tokens[2])
	return res


static func _normalize_terrain_layer(src: Image, fallback: Image) -> Image:
	if src == null or src.is_empty():
		return fallback.duplicate()
	var img: Image = src.duplicate()
	if img.is_compressed():
		img.decompress()
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	if img.get_width() != TEX_LAYER_SIZE or img.get_height() != TEX_LAYER_SIZE:
		img.resize(TEX_LAYER_SIZE, TEX_LAYER_SIZE, Image.INTERPOLATE_BILINEAR)
	if not img.has_mipmaps():
		img.generate_mipmaps()
	return img


static func _create_fallback_terrain_image() -> Image:
	var img: Image = Image.create(TEX_LAYER_SIZE, TEX_LAYER_SIZE, false, Image.FORMAT_RGBA8)
	for y in range(TEX_LAYER_SIZE):
		for x in range(TEX_LAYER_SIZE):
			var n: float = sin(float(x) * 0.14) * cos(float(y) * 0.14) * 0.05
			img.set_pixel(x, y, Color(0.32 + n, 0.42 + n, 0.24 + n, 1.0))
	img.generate_mipmaps()
	return img


static func _sort_coords_by_distance(coords: Array, center: Vector2i) -> Array[Vector2i]:
	var list: Array[Vector2i] = []
	for c_v in coords:
		if c_v is Vector2i:
			list.append(c_v)
	list.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var da: int = (a.x - center.x) * (a.x - center.x) + (a.y - center.y) * (a.y - center.y)
		var db: int = (b.x - center.x) * (b.x - center.x) + (b.y - center.y) * (b.y - center.y)
		return da < db
	)
	return list
