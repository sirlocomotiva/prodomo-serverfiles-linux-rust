extends Node
## Autoload VFS: modern-asset-only virtual filesystem backed by godot_client/assets/.
## manifest.json maps legacy VFS paths to converted outputs; ALL reads resolve through
## that map (never by string manipulation). Native Metin2Native stays loaded for crypto
## helpers (TEA, PM2V1) ONLY; pack loading is never initialized.

signal packs_initialized(entry_count: int, assets_dir: String)

var native: RefCounted = null
var assets_dir: String = ""
var entry_count: int = 0
var is_ready: bool = false
var _bootstrapped: bool = false

var _keys: PackedStringArray = PackedStringArray()
var _modern: Dictionary = {} # verbatim-or-norm VFS key -> modern rel path under assets_dir


func _enter_tree() -> void:
	_bootstrap()


## Bootstraps crypto native + assets dir + manifest, then announces readiness.
func _ready() -> void:
	_bootstrap()
	packs_initialized.emit(entry_count, assets_dir)


func _bootstrap() -> void:
	if _bootstrapped:
		return
	_bootstrapped = true
	_init_native_crypto()
	_discover_assets_dir()
	_load_manifest()
	is_ready = entry_count > 0
	print("[VFS] Initialized %d modern assets from '%s'" % [entry_count, assets_dir])

## Instantiates Metin2Native for crypto helpers only. NEVER calls init_packs.
func _init_native_crypto() -> void:
	if native != null:
		return
	if ClassDB.class_exists(&"Metin2Native"):
		native = ClassDB.instantiate(&"Metin2Native")
	else:
		push_error("VFS: Metin2Native GDExtension class is not loaded!")


## Locates godot_client/assets/ next to the binary or inside the project.
func _discover_assets_dir() -> void:
	var exe_dir := OS.get_executable_path().get_base_dir()
	var proj_assets := ProjectSettings.globalize_path("res://assets").simplify_path().rstrip("/")
	var candidates: Array[String] = [
		exe_dir.path_join("../Resources/assets").simplify_path().rstrip("/"),
		exe_dir.path_join("assets").simplify_path().rstrip("/"),
		proj_assets,
	]
	for c in candidates:
		if c.is_empty():
			continue
		var manifest_path := c.path_join("manifest.json") if not c.begins_with("res://") else c + "/manifest.json"
		if FileAccess.file_exists(manifest_path):
			assets_dir = c
			return
	assets_dir = proj_assets


## ASCII-only lowercase norm: separators unified, dup slashes collapsed, ./ stripped.
## High bytes (CP1250-mapped names) are preserved untouched.
static func _norm_key(path: String) -> String:
	var p: String = path.replace("\\", "/")
	while p.contains("//"):
		p = p.replace("//", "/")
	if p.begins_with("./"):
		p = p.substr(2)
	var chars := PackedStringArray()
	chars.resize(p.length())
	for i in range(p.length()):
		var code: int = p.unicode_at(i)
		if code >= 65 and code <= 90:
			chars[i] = String.chr(code + 32)
		else:
			chars[i] = p[i]
	return "".join(chars)


## Loads manifest.json into the verbatim->modern map (plus norm aliases).
func _load_manifest() -> void:
	_keys = PackedStringArray()
	_modern.clear()
	if assets_dir.is_empty():
		push_warning("VFS: no assets dir discovered; manifest not loaded")
		return
	var manifest_text := _read_asset_file(_full_path("manifest.json")).get_string_from_utf8()
	if manifest_text.is_empty():
		push_warning("VFS: manifest.json missing under '%s'" % assets_dir)
		return
	var parser := JSON.new()
	if parser.parse(manifest_text) != OK:
		push_error("VFS: manifest.json parse failed: %s" % parser.get_error_message())
		return
	var root: Variant = parser.data
	if not (root is Dictionary):
		push_error("VFS: manifest.json root is not a dictionary")
		return
	var items: Array = (root as Dictionary).get("assets", [])
	var verbatim: PackedStringArray = PackedStringArray()
	verbatim.resize(items.size())
	var count := 0
	for item in items:
		if not (item is Dictionary):
			continue
		var vfs_path := str((item as Dictionary).get("vfs_path", ""))
		var modern_path := str((item as Dictionary).get("modern_path", ""))
		if vfs_path.is_empty() or modern_path.is_empty():
			continue
		verbatim[count] = vfs_path
		count += 1
		_modern[vfs_path] = modern_path
		_modern[_norm_key(vfs_path)] = modern_path
	verbatim.resize(count)
	_keys = verbatim
	entry_count = count


## Joins a manifest modern rel path onto the discovered assets dir.
func _full_path(rel: String) -> String:
	if assets_dir.begins_with("res://"):
		return assets_dir.path_join(rel)
	return assets_dir.path_join(rel)


## Reads a full/res:// file path as bytes (empty when missing).
static func _read_asset_file(full: String) -> PackedByteArray:
	if not FileAccess.file_exists(full):
		return PackedByteArray()
	return FileAccess.get_file_as_bytes(full)


## Resolves a VFS path through the manifest map to a modern rel path ("" when unknown).
## Tries the caller path verbatim first, then the normalized form.
func _resolve(vfs_path: String) -> String:
	if _modern.has(vfs_path):
		return str(_modern[vfs_path])
	var normed := AssetCache.norm_path(vfs_path)
	if _modern.has(normed):
		return str(_modern[normed])
	return ""


## Manifest-backed existence probe (legacy .gr2/.spt paths keep working).
func file_exists(path: String) -> bool:
	return not _resolve(path).is_empty()


## Reads a modern asset's raw bytes via the manifest map.
func read_bytes(path: String) -> PackedByteArray:
	var rel := _resolve(path)
	if rel.is_empty():
		return PackedByteArray()
	return _read_asset_file(_full_path(rel))


## Reads a modern text asset (already clean UTF-8); use_cp1250 is ignored.
func read_text(path: String, use_cp1250: bool = true) -> String:
	var raw := read_bytes(path)
	if raw.is_empty():
		return ""
	return raw.get_string_from_utf8()


## Legacy-compatible filter over manifest keys (returned verbatim): norm prefix
## match + case-insensitive ext SUFFIX match (mirrors EterPackVFS::list_files).
func list_files(prefix: String = "", ext: String = "") -> PackedStringArray:
	var pre := _norm_key(prefix)
	var e := _norm_key(ext)
	var out := PackedStringArray()
	for k in _keys:
		var nk := _norm_key(k)
		if not pre.is_empty() and not nk.begins_with(pre):
			continue
		if not e.is_empty() and not nk.ends_with(e):
			continue
		out.append(k)
	return out


## Client loose configs (loca.cfg etc.) are manifest keys mapping to data/client/....
func read_client_file_text(rel_path: String) -> String:
	return read_text(rel_path)


# Windows-1250 -> Unicode table for bytes 0x80..0xFF (kept for packet string compat).
const CP1250_HIGH: PackedInt32Array = [
	0x20AC, 0x0081, 0x201A, 0x0083, 0x201E, 0x2026, 0x2020, 0x2021,
	0x0088, 0x2030, 0x0160, 0x2039, 0x015A, 0x0164, 0x017D, 0x0179,
	0x0090, 0x2018, 0x2019, 0x201C, 0x201D, 0x2022, 0x2013, 0x2014,
	0x0098, 0x2122, 0x0161, 0x203A, 0x015B, 0x0165, 0x017E, 0x017A,
	0x00A0, 0x02C7, 0x02D8, 0x0141, 0x00A4, 0x0104, 0x00A6, 0x00A7,
	0x00A8, 0x00A9, 0x015E, 0x00AB, 0x00AC, 0x00AD, 0x00AE, 0x017B,
	0x00B0, 0x00B1, 0x02DB, 0x0142, 0x00B4, 0x00B5, 0x00B6, 0x00B7,
	0x00B8, 0x0105, 0x015F, 0x00BB, 0x013D, 0x02DD, 0x013E, 0x017C,
	0x0154, 0x00C1, 0x00C2, 0x0102, 0x00C4, 0x0139, 0x0106, 0x00C7,
	0x010C, 0x00C9, 0x0118, 0x00CB, 0x011A, 0x00CD, 0x00CE, 0x010E,
	0x0110, 0x0143, 0x0147, 0x00D3, 0x00D4, 0x0150, 0x00D6, 0x00D7,
	0x0158, 0x016E, 0x00DA, 0x0170, 0x00DC, 0x00DD, 0x0162, 0x00DF,
	0x0155, 0x00E1, 0x00E2, 0x0103, 0x00E4, 0x013A, 0x0107, 0x00E7,
	0x010D, 0x00E9, 0x0119, 0x00EB, 0x011B, 0x00ED, 0x00EE, 0x010F,
	0x0111, 0x0144, 0x0148, 0x00F3, 0x00F4, 0x0151, 0x00F6, 0x00F7,
	0x0159, 0x016F, 0x00FA, 0x0171, 0x00FC, 0x00FD, 0x0163, 0x02D9,
]


## Decodes CP1250 bytes (BOM-aware) for legacy packet/config strings.
static func decode_cp1250(raw: PackedByteArray) -> String:
	var has_high := false
	for b in raw:
		if b >= 0x80:
			has_high = true
			break
	if not has_high:
		return raw.get_string_from_ascii()
	if raw.size() >= 3 and raw[0] == 0xEF and raw[1] == 0xBB and raw[2] == 0xBF:
		return raw.slice(3).get_string_from_utf8()
	var chars := PackedStringArray()
	chars.resize(raw.size())
	for i in range(raw.size()):
		var b := raw[i]
		if b < 0x80:
			chars[i] = char(b)
		else:
			chars[i] = char(CP1250_HIGH[b - 0x80])
	return "".join(chars)


# --- Native crypto helpers (ONLY native use; never pack/asset decoding) ---

## Encrypts with TEA under a 128-bit key.
func tea_encrypt(data: PackedByteArray, key: PackedInt32Array) -> PackedByteArray:
	return native.call(&"tea_encrypt", data, key) if native else PackedByteArray()


## Decrypts with TEA under a 128-bit key.
func tea_decrypt(data: PackedByteArray, key: PackedInt32Array) -> PackedByteArray:
	return native.call(&"tea_decrypt", data, key) if native else PackedByteArray()


## Builds the MyEvan stream-cipher key from the client key.
func build_myevan_decrypt_key(client_key: PackedInt32Array) -> PackedInt32Array:
	return native.call(&"build_myevan_decrypt_key", client_key) if native else PackedInt32Array()


## Generates a fresh PM2V1 session keypair.
func pm2v1_keygen() -> Dictionary:
	return native.call(&"pm2v1_keygen") if native else {"ok": false}


## Derives PM2V1 session keys from the handshake token and key shares.
func pm2v1_derive_keys(handshake_token: int, secret: PackedByteArray, client_pub: PackedByteArray, server_pub: PackedByteArray) -> Dictionary:
	return native.call(&"pm2v1_derive_keys", handshake_token, secret, client_pub, server_pub) if native else {"ok": false}


## Seals one PM2V1 frame under the session key.
func pm2v1_seal(key: PackedByteArray, seq: int, plaintext: PackedByteArray) -> PackedByteArray:
	return native.call(&"pm2v1_seal", key, seq, plaintext) if native else PackedByteArray()


## Opens one PM2V1 frame under the session key.
func pm2v1_open(key: PackedByteArray, seq: int, frame: PackedByteArray) -> Dictionary:
	return native.call(&"pm2v1_open", key, seq, frame) if native else {"ok": false}


## Runs the native PM2V1 self-test vector.
func pm2v1_self_test() -> bool:
	return bool(native.call(&"pm2v1_self_test")) if native else false


## Parses proto JSON entries[]; returns Array[Dictionary] with ORIGINAL key names.
func _load_proto_entries(path: String) -> Array:
	var raw := read_bytes(path)
	if raw.is_empty():
		return []
	var parser := JSON.new()
	if parser.parse(raw.get_string_from_utf8()) != OK:
		push_warning("VFS: proto JSON parse failed for '%s'" % path)
		return []
	var root: Variant = parser.data
	if root is Dictionary and (root as Dictionary).has("entries"):
		var entries: Array = (root as Dictionary)["entries"]
		return entries
	return []


## Loads item_proto entries (locale_name is displayable; name is an opaque id).
func load_item_proto(path: String) -> Array:
	return _load_proto_entries(path)


## Loads mob_proto entries (locale_name is displayable; name is an opaque id).
func load_mob_proto(path: String) -> Array:
	return _load_proto_entries(path)


## Decodes PNG/JPG bytes with Godot (compat shim; modern assets are PNG/JPG only).
func decode_image_rgba(raw: PackedByteArray, ext: String, color_key_magenta: bool = false) -> Dictionary:
	if raw.is_empty():
		return {"ok": false}
	var e := ext.strip_edges().to_lower().trim_prefix(".")
	var img := Image.new()
	var err := ERR_INVALID_DATA
	if e == "png":
		err = img.load_png_from_buffer(raw)
	elif e == "jpg" or e == "jpeg":
		err = img.load_jpg_from_buffer(raw)
	else:
		return {"ok": false}
	if err != OK or img.is_empty():
		return {"ok": false}
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	if color_key_magenta:
		for y in range(img.get_height()):
			for x in range(img.get_width()):
				var c := img.get_pixel(x, y)
				if c.r > 0.98 and c.g < 0.02 and c.b > 0.98:
					img.set_pixel(x, y, Color(0, 0, 0, 0))
	return {"ok": true, "width": img.get_width(), "height": img.get_height(), "rgba": img.get_data()}


## Converts a JSON [[x,y,z],...] list into a PackedVector3Array.
static func _to_pv3(items: Array) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(items.size())
	for i in range(items.size()):
		var p: Array = items[i]
		out[i] = Vector3(float(p[0]), float(p[1]), float(p[2]))
	return out


## Converts a JSON [[u,v],...] list into a PackedVector2Array.
static func _to_pv2(items: Array) -> PackedVector2Array:
	var out := PackedVector2Array()
	out.resize(items.size())
	for i in range(items.size()):
		var p: Array = items[i]
		out[i] = Vector2(float(p[0]), float(p[1]))
	return out


## Converts a JSON [n,...] list into a PackedInt32Array.
static func _to_pi32(items: Array) -> PackedInt32Array:
	var out := PackedInt32Array()
	out.resize(items.size())
	for i in range(items.size()):
		out[i] = int(items[i])
	return out


## Loads a converted MDE JSON doc into the legacy mesh-frame shape (packed arrays).
func load_mde(path: String) -> Dictionary:
	var raw := read_bytes(path)
	if raw.is_empty():
		return {"ok": false}
	var parser := JSON.new()
	if parser.parse(raw.get_string_from_utf8()) != OK:
		return {"ok": false}
	var root: Variant = parser.data
	if not (root is Dictionary):
		return {"ok": false}
	var geoms_out: Array = []
	for g in (root as Dictionary).get("geoms", []):
		if not (g is Dictionary):
			continue
		var frames_out: Array = []
		for f in (g as Dictionary).get("frames", []):
			if not (f is Dictionary):
				continue
			frames_out.append({
				"visibility": float((f as Dictionary).get("visibility", 1.0)),
				"positions": _to_pv3((f as Dictionary).get("positions", [])),
				"uvs": _to_pv2((f as Dictionary).get("uvs", [])),
				"indices": _to_pi32((f as Dictionary).get("indices", [])),
			})
		geoms_out.append({
			"object_name": str((g as Dictionary).get("object_name", "")),
			"diffuse_map": str((g as Dictionary).get("diffuse_map", "")),
			"frames": frames_out,
		})
	return {"ok": true, "frame_count": int((root as Dictionary).get("frame_count", 0)), "geoms": geoms_out}


## Loads a converted MDATR JSON doc into the legacy collision shape (packed arrays).
func load_mdatr(path: String) -> Dictionary:
	var raw := read_bytes(path)
	if raw.is_empty():
		return {"ok": false}
	var parser := JSON.new()
	if parser.parse(raw.get_string_from_utf8()) != OK:
		return {"ok": false}
	var root: Variant = parser.data
	if not (root is Dictionary):
		return {"ok": false}
	var cols_out: Array = []
	for c in (root as Dictionary).get("collisions", []):
		if not (c is Dictionary):
			continue
		var pos: Array = (c as Dictionary).get("position", [0.0, 0.0, 0.0])
		var dim: Array = (c as Dictionary).get("dimensions", [0.0, 0.0, 0.0])
		var rot: Array = (c as Dictionary).get("rotation", [0.0, 0.0, 0.0, 1.0])
		cols_out.append({
			"type": int((c as Dictionary).get("type", 0)),
			"position": Vector3(float(pos[0]), float(pos[1]), float(pos[2])),
			"dimensions": Vector3(float(dim[0]), float(dim[1]), float(dim[2])),
			"rotation": Quaternion(float(rot[0]), float(rot[1]), float(rot[2]), float(rot[3])),
			"radius": float((c as Dictionary).get("radius", 0.0)),
		})
	return {
		"ok": true,
		"collisions": cols_out,
		"height_verts": _to_pv3((root as Dictionary).get("height_verts", [])),
	}


## Resolves a map chunk dir through the manifest (conventional data/<map>/<chunk>/ fallback).
func _chunk_dir(map_dir: String, cx: int, cy: int) -> String:
	var base := map_dir.replace("\\", "/").trim_suffix("/")
	if base.contains("/"):
		base = base.get_file()
	var chunk := "%06d" % (cx * 1000 + cy)
	var dir_key := base + "/" + chunk + "/"
	var rel := _resolve(dir_key)
	if not rel.is_empty():
		return rel.trim_suffix("/")
	return ("data/" + base + "/" + chunk).trim_suffix("/")


## Builds a terrain chunk from converted PNGs + water.json via native mesh builder.
## Returns the exact legacy dict shape (heights/attrs/splat/terrain_mesh/water_mesh/...).
func load_modern_terrain_chunk(map_dir: String, cx: int, cy: int, height_scale: float, _tex_layer_count: int = -1) -> Dictionary:
	if native == null:
		return {"ok": false}
	var dir_rel := _chunk_dir(map_dir, cx, cy)
	var hpng := _read_asset_file(_full_path(dir_rel + "/height.png"))
	var tpng := _read_asset_file(_full_path(dir_rel + "/tile.png"))
	var apng := _read_asset_file(_full_path(dir_rel + "/attr.png"))
	var wpng := _read_asset_file(_full_path(dir_rel + "/water.png"))
	var spng := _read_asset_file(_full_path(dir_rel + "/shadow.png"))
	if hpng.is_empty() or tpng.is_empty() or apng.is_empty():
		return {"ok": false, "cx": cx, "cy": cy}
	var wheights := PackedInt32Array()
	var wraw := _read_asset_file(_full_path(dir_rel + "/water.json"))
	if not wraw.is_empty():
		var parser := JSON.new()
		if parser.parse(wraw.get_string_from_utf8()) == OK and parser.data is Dictionary:
			for h in (parser.data as Dictionary).get("heights_raw", []):
				wheights.append(int(h))
	return native.call(&"build_terrain_chunk_modern", hpng, tpng, apng, wpng, wheights, spng, height_scale, cx, cy)
