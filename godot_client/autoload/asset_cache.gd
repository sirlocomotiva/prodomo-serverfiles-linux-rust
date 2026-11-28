extends Node
## Autoload AssetCache: modern-only cache over VFS manifest assets (PNG/JPG images,
## .sub atlases, GLB scenes, MDATR collisions, JSON docs) across all converted assets.
const _TFL = preload("res://scripts/graphics/text_file_loader.gd")

var _tex_cache: Dictionary = {} # norm_path -> Texture2D (or null)
var _img_cache: Dictionary = {} # norm_path -> Image (or null)
var _glb_cache: Dictionary = {} # norm_path -> PackedScene (or null)
var _mdatr_cache: Dictionary = {} # norm_path -> Dictionary
var _fallback_tex: ImageTexture = null


func _ready() -> void:
	var img := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.55, 0.52, 0.48, 1.0))
	_fallback_tex = ImageTexture.create_from_image(img)


## Fallback texture used when a modern asset is missing.
func get_fallback_texture() -> Texture2D:
	return _fallback_tex


## Canonical VFS key: unified separators, collapsed //, no ./ prefix, lowercased.
static func norm_path(path: String) -> String:
	var p := path.strip_edges().replace("\\", "/").to_lower()
	while p.contains("//"):
		p = p.replace("//", "/")
	if p.begins_with("./"):
		p = p.substr(2)
	return p


## Loads a GLB scene resolved through the VFS manifest (legacy .gr2/.spt VFS paths
## work: the manifest maps them to their converted .glb). Cached by norm path.
func load_glb_scene(vfs_path: String) -> PackedScene:
	var p := norm_path(vfs_path)
	if _glb_cache.has(p):
		return _glb_cache[p] as PackedScene
	var raw := VFS.read_bytes(vfs_path)
	if raw.is_empty():
		_glb_cache[p] = null
		return null
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_buffer(raw, "", state) != OK:
		push_warning("AssetCache: GLB parse failed for '%s'" % vfs_path)
		_glb_cache[p] = null
		return null
	var node: Node = doc.generate_scene(state)
	if node == null:
		push_warning("AssetCache: GLB scene generation failed for '%s'" % vfs_path)
		_glb_cache[p] = null
		return null
	var packed := PackedScene.new()
	if packed.pack(node) != OK:
		push_warning("AssetCache: GLB pack failed for '%s'" % vfs_path)
		node.free()
		_glb_cache[p] = null
		return null
	node.free()
	_glb_cache[p] = packed
	return packed


## Loads and parses a modern JSON doc resolved through VFS; null when missing/invalid.
func load_modern_json(vfs_path: String) -> Variant:
	var raw := VFS.read_bytes(vfs_path)
	if raw.is_empty():
		return null
	var parser := JSON.new()
	if parser.parse(raw.get_string_from_utf8()) != OK:
		push_warning("AssetCache: Failed to parse JSON '%s' (line %d: %s)" % [
			vfs_path, parser.get_error_line(), parser.get_error_message()
		])
		return null
	return parser.data


## Applies EterLib magenta color-key transparency in place.
static func _apply_color_key_magenta(img: Image) -> void:
	if img == null:
		return
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var c := img.get_pixel(x, y)
			if c.r > 0.98 and c.g < 0.02 and c.b > 0.98:
				img.set_pixel(x, y, Color(0, 0, 0, 0))


## Loads a modern PNG/JPG image through VFS (magenta color-key optional, cached).
func load_image(path: String, color_key_magenta: bool = false, _skip_modern: bool = false) -> Image:
	var key := norm_path(path) + ("#ck" if color_key_magenta else "")
	if _img_cache.has(key):
		return _img_cache[key] as Image
	var bytes := VFS.read_bytes(path)
	if bytes.is_empty():
		_img_cache[key] = null
		return null
	var img: Image = null
	if bytes.size() >= 8 and bytes[0] == 0x89 and bytes[1] == 0x50 and bytes[2] == 0x4E and bytes[3] == 0x47:
		img = Image.new()
		if img.load_png_from_buffer(bytes) != OK:
			img = null
	elif bytes.size() >= 3 and bytes[0] == 0xFF and bytes[1] == 0xD8 and bytes[2] == 0xFF:
		img = Image.new()
		if img.load_jpg_from_buffer(bytes) != OK:
			img = null
	if img == null:
		_img_cache[key] = null
		return null
	if color_key_magenta:
		_apply_color_key_magenta(img)
	_img_cache[key] = img
	return img


## Loads a modern texture through VFS (.sub atlases supported; mipmap optional, cached).
func load_texture(path: String, color_key_magenta: bool = false, generate_mipmaps: bool = true) -> Texture2D:
	if path.is_empty():
		return null
	var p := norm_path(path)
	var cache_key := p + ("#ck" if color_key_magenta else "") + ("#m" if generate_mipmaps else "")
	if _tex_cache.has(cache_key):
		return _tex_cache[cache_key] as Texture2D
	if p.ends_with(".sub"):
		var atlas := _load_sub_texture(p, color_key_magenta)
		_tex_cache[cache_key] = atlas
		return atlas
	var img := load_image(p, color_key_magenta)
	if img == null:
		_tex_cache[cache_key] = null
		return null
	if generate_mipmaps and not img.has_mipmaps() and img.get_width() >= 4 and img.get_height() >= 4:
		var dup := img.duplicate()
		dup.generate_mipmaps()
		var tex := ImageTexture.create_from_image(dup)
		_tex_cache[cache_key] = tex
		return tex
	var tex := ImageTexture.create_from_image(img)
	_tex_cache[cache_key] = tex
	return tex


## Exact port of EterLib/GrpSubImage.cpp (.sub atlas descriptor over modern images).
func _load_sub_texture(sub_path: String, color_key_magenta: bool) -> Texture2D:
	var txt := VFS.read_text(sub_path)
	if txt.is_empty():
		return null
	var version := "1.0"
	var img_name := ""
	var left := 0
	var top := 0
	var right := 0
	var bottom := 0
	for raw_line in txt.split("\n"):
		var tokens: PackedStringArray = _TFL.tokenize_line(raw_line)
		if tokens.size() < 2:
			continue
		match tokens[0].to_lower():
			"version": version = tokens[1]
			"image": img_name = tokens[1]
			"left": left = int(tokens[1])
			"top": top = int(tokens[1])
			"right": right = int(tokens[1])
			"bottom": bottom = int(tokens[1])
	if img_name.is_empty():
		return null
	var base_path := ""
	if version == "2.0":
		base_path = sub_path.get_base_dir().path_join(img_name)
	else:
		base_path = "d:/ymir work/ui/" + img_name
		if not VFS.file_exists(base_path):
			base_path = sub_path.get_base_dir().path_join(img_name)
	var base_tex := load_texture(base_path, color_key_magenta, false)
	if base_tex == null:
		return null
	var atlas := AtlasTexture.new()
	atlas.atlas = base_tex
	var w := maxi(1, right - left)
	var h := maxi(1, bottom - top)
	atlas.region = Rect2(left, top, w, h)
	return atlas


## Loads converted MDATR collision data through VFS (cached by norm path).
func load_mdatr_data(path: String) -> Dictionary:
	var p := norm_path(path)
	if _mdatr_cache.has(p):
		return _mdatr_cache[p]
	var data := VFS.load_mdatr(p)
	_mdatr_cache[p] = data
	return data


## Drops per-world caches (GLB scenes, MDATR collisions).
func clear_world_caches() -> void:
	_glb_cache.clear()
	_mdatr_cache.clear()
