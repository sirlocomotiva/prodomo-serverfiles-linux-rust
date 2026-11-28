class_name PropertyManager
extends RefCounted
## Faithful port of GameLib/PropertyManager.cpp & GameLib/Property.cpp.
## Loads all Metin2 'YPRT' property descriptors (.prb, .prt, .pre, .pra, .prd)
## from the VFS and indexes them by decimal CRC32 for AreaData.txt object placement.

const PROPERTY_EXTENSIONS: PackedStringArray = [".prb", ".prt", ".pre", ".pra", ".prd"]

var properties: Dictionary = {}         # crc (int) -> property Dictionary
var properties_by_path: Dictionary = {} # norm_path (String) -> property Dictionary
var is_loaded: bool = false


func clear() -> void:
	properties.clear()
	properties_by_path.clear()
	is_loaded = false


## Lists and parses all .prb/.prt/.pre/.pra/.prd property files under VFS "property".
## Returns the total number of registered property definitions.
func load_all_properties() -> int:
	properties.clear()
	properties_by_path.clear()

	var all_files: PackedStringArray = VFS.list_files("property", "")
	if all_files.is_empty():
		all_files = VFS.list_files("d:/ymir work/property", "")

	var loaded_count: int = 0
	for raw_path in all_files:
		var low := raw_path.to_lower()
		if not _has_property_extension(low):
			continue
		if _load_property_file(raw_path):
			loaded_count += 1

	is_loaded = true
	return loaded_count


## Looks up a property dictionary by its decimal CRC. Returns empty Dictionary if absent.
func get_property(crc: int) -> Dictionary:
	if properties.has(crc):
		return properties[crc] as Dictionary
	if crc < 0:
		var unsigned_crc: int = crc & 0xFFFFFFFF
		if properties.has(unsigned_crc):
			return properties[unsigned_crc] as Dictionary
	return {}


func has_property(crc: int) -> bool:
	if properties.has(crc):
		return true
	if crc < 0:
		return properties.has(crc & 0xFFFFFFFF)
	return false


func get_property_by_path(path: String) -> Dictionary:
	var norm := _norm_path(path)
	if properties_by_path.has(norm):
		return properties_by_path[norm] as Dictionary
	return {}


static func _has_property_extension(low_path: String) -> bool:
	for ext in PROPERTY_EXTENSIONS:
		if low_path.ends_with(ext):
			return true
	return false


func _load_property_file(path: String) -> bool:
	var txt := VFS.read_text(path)
	if txt.is_empty():
		return false

	var parsed := parse_yprt_text(txt, path)
	if parsed.is_empty():
		return false

	var crc: int = int(parsed["crc"])
	properties[crc] = parsed
	properties_by_path[_norm_path(path)] = parsed
	return true


## Parses a single Metin2 YPRT property text file into a normalized Dictionary.
static func parse_yprt_text(txt: String, path: String = "") -> Dictionary:
	var lines := txt.split("\n")
	if lines.size() < 2:
		return {}

	var header := lines[0].strip_edges()
	if not header.begins_with("YPRT"):
		return {}

	# Line 0 after YPRT is decimal CRC
	var crc_line_idx: int = 1
	while crc_line_idx < lines.size() and lines[crc_line_idx].strip_edges().is_empty():
		crc_line_idx += 1
	if crc_line_idx >= lines.size():
		return {}

	var crc_str := lines[crc_line_idx].strip_edges()
	if not crc_str.is_valid_int():
		return {}
	var crc: int = crc_str.to_int()

	var property_type := _infer_type_from_ext(path)
	var property_name := ""
	var building_file := ""
	var tree_file := ""
	var tree_size: float = 0.0
	var tree_variance: float = 0.0
	var effect_file := ""
	var shadow_flag: bool = false
	var ambience_files: Array[String] = []
	var dungeon_block_file := ""
	var play_type := ""
	var play_interval: float = 0.0
	var play_interval_variation: float = 0.0
	var max_volume_area_pct: float = 0.0

	for i in range(crc_line_idx + 1, lines.size()):
		var tokens: Array[String] = TextFileLoader.tokenize_line(lines[i])
		if tokens.size() < 2:
			continue
		var key := tokens[0].to_lower()
		var val := tokens[1]
		match key:
			"propertytype":
				property_type = val
			"propertyname":
				property_name = val
			"buildingfile":
				building_file = _clean_asset_path(val)
			"treefile":
				tree_file = _clean_asset_path(val)
			"treesize":
				tree_size = float(val)
			"treevariance":
				tree_variance = float(val)
			"effectfile":
				effect_file = _clean_asset_path(val)
			"shadowflag":
				shadow_flag = int(val) != 0
			"ambiencesoundvector":
				for k in range(1, tokens.size()):
					var snd := _clean_asset_path(tokens[k])
					if not snd.is_empty():
						ambience_files.append(snd)
			"dungeonblockfile":
				dungeon_block_file = _clean_asset_path(val)
			"playtype":
				play_type = val
			"playinterval":
				play_interval = float(val)
			"playintervalvariation":
				play_interval_variation = float(val)
			"maxvolumeareapercentage":
				max_volume_area_pct = float(val)

	var attr_file := ""
	if not building_file.is_empty():
		attr_file = _replace_extension(building_file, ".mdatr")
	elif not dungeon_block_file.is_empty():
		attr_file = _replace_extension(dungeon_block_file, ".mdatr")

	return {
		"crc": crc,
		"path": _clean_asset_path(path),
		"property_type": property_type,
		"property_name": property_name,
		"building_file": building_file,
		"tree_file": tree_file,
		"tree_size": tree_size,
		"tree_variance": tree_variance,
		"effect_file": effect_file,
		"shadow_flag": shadow_flag,
		"ambience_files": ambience_files,
		"dungeon_block_file": dungeon_block_file,
		"attribute_file": attr_file,
		"play_type": play_type,
		"play_interval": play_interval,
		"play_interval_variation": play_interval_variation,
		"max_volume_area_percentage": max_volume_area_pct,
	}


static func _infer_type_from_ext(path: String) -> String:
	var low := path.to_lower()
	if low.ends_with(".prb"):
		return "Building"
	if low.ends_with(".prt"):
		return "Tree"
	if low.ends_with(".pre"):
		return "Effect"
	if low.ends_with(".pra"):
		return "Ambience"
	if low.ends_with(".prd"):
		return "DungeonBlock"
	return ""


static func _clean_asset_path(raw: String) -> String:
	var p := raw.strip_edges().replace("\\", "/")
	while p.contains("//"):
		p = p.replace("//", "/")
	return p


static func _replace_extension(path: String, new_ext: String) -> String:
	var dot := path.rfind(".")
	var slash := path.rfind("/")
	if dot > slash:
		return path.substr(0, dot) + new_ext
	return path + new_ext


static func _norm_path(path: String) -> String:
	var p := path.strip_edges().replace("\\", "/").to_lower()
	while p.contains("//"):
		p = p.replace("//", "/")
	if p.begins_with("./"):
		p = p.substr(2)
	return p
