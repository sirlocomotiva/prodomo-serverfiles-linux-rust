extends Node
## Autoload ItemDB: Port of GameLib/ItemManager + ItemData (Prodomo 5.3).
## Loads all 7,305 items from locale/item_proto/<lang>, item_list.txt, shiningtable.txt,
## item_scale.txt, and aura_scale.txt.

# CItemData::EItemType
enum ItemType {
	NONE = 0, WEAPON = 1, ARMOR = 2, USE = 3, AUTOUSE = 4, MATERIAL = 5,
	SPECIAL = 6, TOOL = 7, LOTTERY = 8, ELK = 9, METIN = 10, CONTAINER = 11,
	FISH = 12, ROD = 13, RESOURCE = 14, CAMPFIRE = 15, UNIQUE = 16,
	SKILLBOOK = 17, QUEST = 18, POLYMORPH = 19, TREASURE_BOX = 20,
	TREASURE_KEY = 21, SKILLFORGET = 22, GIFTBOX = 23, PICK = 24, HAIR = 25,
	TOTEM = 26, BLEND = 27, COSTUME = 28, DS = 29, SPECIAL_DS = 30,
	EXTRACT = 31, SECONDARY_COIN = 32, RING = 33, BELT = 34,
}

# CItemData::EWeaponSubTypes
enum WeaponSubType {
	SWORD = 0, DAGGER = 1, BOW = 2, TWO_HANDED = 3, BELL = 4, FAN = 5,
	ARROW = 6, MOUNT_SPEAR = 7, CLAW = 8, QUIVER = 9,
}

# CItemData::EArmorSubTypes
enum ArmorSubType {
	BODY = 0, HEAD = 1, SHIELD = 2, WRIST = 3, FOOTS = 4, NECK = 5, EAR = 6,
	PENDANT = 7, GLOVE = 8,
}

# CItemData::ECostumeSubTypes
enum CostumeSubType {
	BODY = 0, HAIR = 1, MOUNT = 2, SASH = 3, WEAPON = 4, AURA = 5, PET = 6, SASH_SKIN = 7,
}

# CItemData::EWearPositions (WEAR_MAX_NUM = 64)
enum WearPos {
	BODY = 0, HEAD = 1, FOOTS = 2, WRIST = 3, WEAPON = 4, NECK = 5, EAR = 6,
	UNIQUE1 = 7, UNIQUE2 = 8, ARROW = 9, SHIELD = 10,
	RING1 = 16, RING2 = 17, BELT = 18,
	COSTUME_BODY = 19, COSTUME_HAIR = 20, COSTUME_MOUNT = 21, COSTUME_SASH = 22,
	COSTUME_WEAPON = 23, COSTUME_AURA = 24, COSTUME_PET = 25, COSTUME_SASH_SKIN = 26,
	GLOVE = 27,
}

# Common APPLY_* bonus IDs
const APPLY_NAMES: Dictionary = {
	1: "Max HP", 2: "Max SP", 3: "Vitality (CON)", 4: "Intelligence (INT)",
	5: "Strength (STR)", 6: "Dexterity (DEX)", 7: "Attack Speed", 8: "Move Speed",
	9: "Cast Speed", 10: "HP Regen", 11: "SP Regen", 12: "Poison Chance",
	13: "Stun Chance", 14: "Slow Chance", 15: "Critical Hit %", 16: "Piercing Hit %",
	17: "Strong vs Half-Humans", 18: "Strong vs Animals", 19: "Strong vs Orcs",
	20: "Strong vs Mystics", 21: "Strong vs Undead", 22: "Strong vs Devils",
	23: "HP Absorb %", 24: "SP Absorb %", 27: "Block Melee %", 28: "Dodge Arrows %",
	29: "Sword Defense", 30: "Two-Hand Defense", 31: "Dagger Defense",
	32: "Bell Defense", 33: "Fan Defense", 34: "Arrow Resistance",
	35: "Fire Resistance", 36: "Lightning Resistance", 37: "Magic Resistance",
	38: "Wind Resistance", 43: "Double EXP %", 44: "Double Yang %", 45: "Double Drop %",
	48: "Immune to Stun", 49: "Immune to Slow", 53: "Attack Value", 54: "Defense",
	63: "Strong vs Monsters", 71: "Skill Damage %", 72: "Average Damage %",
	92: "Strong vs Metins", 93: "Strong vs Bosses",
}

var items: Dictionary = {}       # vnum -> Dictionary (proto)
var item_icons: Dictionary = {}  # vnum -> icon path
var item_models: Dictionary = {} # vnum -> 3d .gr2 model path
var shinings: Dictionary = {}    # vnum -> Array[String] .mse paths
var _item_scale_table: Dictionary = {} # "vnum_posKey" -> {"scale": Vector3, "pos": Vector3}
var _aura_scale_table: Dictionary = {} # "vnum_posKey" -> {"mesh_scale": Vector3, "particle_scale": float}
var is_loaded: bool = false


func _ready() -> void:
	if VFS.is_ready:
		reload()
	VFS.packs_initialized.connect(func(_n, _d): reload())
	if Locale:
		Locale.language_changed.connect(func(_l): _load_proto())


func reload() -> void:
	_load_proto()
	_load_item_list()
	_load_shining_table()
	_load_item_scale()
	_load_aura_scale()
	is_loaded = not items.is_empty()


func _load_proto() -> void:
	var lang := Locale.current_lang if Locale else GameSettings.language
	var path := "locale/item_proto/%s" % lang
	if not VFS.file_exists(path):
		path = "locale/item_proto/ro"
	if not VFS.file_exists(path):
		path = "locale/item_proto/en"
	var arr := VFS.load_item_proto(path)
	items.clear()
	for entry in arr:
		var vnum: int = entry["vnum"]
		items[vnum] = entry
	print("[ItemDB] Loaded %d items from %s" % [items.size(), path])


func _load_item_list() -> void:
	item_icons.clear()
	item_models.clear()
	var txt := VFS.read_text("locale/common/item_list.txt")
	if txt.is_empty():
		return
	for raw_line in txt.split("\n"):
		var parts := raw_line.strip_edges().split("\t", false)
		if parts.size() < 3:
			continue
		var vnum := int(parts[0])
		if vnum <= 0:
			continue
		item_icons[vnum] = parts[2].replace("\\", "/")
		if parts.size() >= 4 and not parts[3].strip_edges().is_empty():
			item_models[vnum] = parts[3].replace("\\", "/")


func _load_shining_table() -> void:
	shinings.clear()
	var txt := VFS.read_text("locale/common/shiningtable.txt")
	if txt.is_empty():
		return
	for raw_line in txt.split("\n"):
		var parts := raw_line.strip_edges().split("\t", false)
		if parts.size() < 2:
			continue
		var vnum := int(parts[0])
		if vnum <= 0:
			continue
		var list: Array[String] = []
		for i in range(1, parts.size()):
			var p := parts[i].strip_edges().replace("\\", "/")
			if not p.is_empty():
				list.append(p)
		if not list.is_empty():
			shinings[vnum] = list


static func _parse_scale_job(job_v: Variant) -> int:
	if job_v is int or job_v is float:
		var ji: int = int(job_v)
		return ji if (ji >= 0 and ji <= 3) else -1
	match str(job_v).strip_edges().to_upper():
		"JOB_WARRIOR", "WARRIOR", "0": return 0
		"JOB_ASSASSIN", "ASSASSIN", "1": return 1
		"JOB_SURA", "SURA", "2": return 2
		"JOB_SHAMAN", "SHAMAN", "3": return 3
	return -1


func _scale_pos_key(race_id: int) -> int:
	var job: int = PlayerState.race_to_job(race_id) if PlayerState else (race_id % 4)
	var is_female: bool = (race_id == 1 or race_id == 3 or race_id == 4 or race_id == 6)
	return job + 1 + (5 if is_female else 0)



## Modern scale tables resolve to JSON ({format, entries: [{vnum, job, sex,
## scale|mesh_scale: [x,y,z] (pre-scaled, axis-remapped), pos, replicate}]}).
static func _load_scale_entries(base_name: String) -> Array:
	for lang in ["common", "ro", "en"]:
		var txt := VFS.read_text("locale/%s/%s" % [lang, base_name])
		if txt.is_empty():
			continue
		var parsed: Variant = JSON.parse_string(txt)
		if parsed is Dictionary:
			var entries: Array = parsed.get("entries", [])
			if not entries.is_empty():
				return entries
	return []


static func _scale_table_pos_key(job: int, sex: String) -> int:
	return job + 1 + (5 if sex.to_upper() == "F" else 0)


static func _to_vec3(v: Variant) -> Vector3:
	if v is Array and (v as Array).size() >= 3:
		var a: Array = v
		return Vector3(float(a[0]), float(a[1]), float(a[2]))
	return Vector3.ZERO


func _load_item_scale() -> void:
	_item_scale_table.clear()
	for e_v in _load_scale_entries("item_scale.txt"):
		var e: Dictionary = e_v
		var vnum := int(e.get("vnum", 0))
		var job := _parse_scale_job(e.get("job", ""))
		if vnum <= 0 or job < 0:
			continue
		var pos_key := _scale_table_pos_key(job, str(e.get("sex", "")))
		var sc := _to_vec3(e.get("scale", []))
		var pos := _to_vec3(e.get("pos", []))
		for k in range(int(e.get("replicate", 5))):
			_item_scale_table["%d_%d" % [vnum + k, pos_key]] = {"scale": sc, "pos": pos}
	print("[ItemDB] Loaded %d item_scale entries from VFS" % _item_scale_table.size())


func _load_aura_scale() -> void:
	_aura_scale_table.clear()
	for e_v in _load_scale_entries("aura_scale.txt"):
		var e: Dictionary = e_v
		var vnum := int(e.get("vnum", 0))
		var job := _parse_scale_job(e.get("job", ""))
		if vnum <= 0 or job < 0:
			continue
		var pos_key := _scale_table_pos_key(job, str(e.get("sex", "")))
		var msc := _to_vec3(e.get("mesh_scale", []))
		var pscale := float(e.get("particle_scale", 0.0))
		for k in range(int(e.get("replicate", 7))):
			_aura_scale_table["%d_%d" % [vnum + k, pos_key]] = {"mesh_scale": msc, "particle_scale": pscale}
	print("[ItemDB] Loaded %d aura_scale entries from VFS" % _aura_scale_table.size())


func get_item_scale(vnum: int, race_id: int) -> Dictionary:
	var key := "%d_%d" % [vnum, _scale_pos_key(race_id)]
	if _item_scale_table.has(key):
		var e: Dictionary = _item_scale_table[key]
		return {"found": true, "scale": e["scale"], "pos": e["pos"]}
	return {"found": false, "scale": Vector3.ONE, "pos": Vector3.ZERO}


func get_aura_scale(vnum: int, race_id: int) -> Dictionary:
	var key := "%d_%d" % [vnum, _scale_pos_key(race_id)]
	if _aura_scale_table.has(key):
		var e: Dictionary = _aura_scale_table[key]
		return {"found": true, "mesh_scale": e["mesh_scale"], "particle_scale": float(e["particle_scale"])}
	return {"found": false, "mesh_scale": Vector3.ONE, "particle_scale": 1.0}


func get_item(vnum: int) -> Dictionary:
	return items.get(vnum, {})


func get_item_name(vnum: int) -> String:
	var it: Dictionary = items.get(vnum, {})
	if it.is_empty():
		return "Item #%d" % vnum
	## Proto `name` is an internal id with mangled encoding; never display it.
	var ln: String = it.get("locale_name", "")
	if not ln.is_empty():
		return ln
	return "Item #%d" % vnum


func get_item_icon_path(vnum: int) -> String:
	if item_icons.has(vnum):
		return item_icons[vnum]
	# Fallback to standard Metin2 5-digit icon naming
	var base := vnum - (vnum % 10)
	if item_icons.has(base):
		return item_icons[base]
	return "icon/item/%05d.tga" % vnum


func get_item_icon(vnum: int) -> Texture2D:
	var p := get_item_icon_path(vnum)
	var tex := AssetCache.load_texture(p, false, false)
	if tex == null:
		tex = AssetCache.load_texture("icon/item/%05d.tga" % (vnum - (vnum % 10)), false, false)
	return tex


func get_item_model_path(vnum: int) -> String:
	if item_models.has(vnum):
		return item_models[vnum]
	var base := vnum - (vnum % 10)
	if item_models.has(base):
		return item_models[base]
	return ""


func get_item_size(vnum: int) -> int:
	var it: Dictionary = items.get(vnum, {})
	return clampi(int(it.get("size", 1)), 1, 3)


func get_apply_name(apply_type: int) -> String:
	return APPLY_NAMES.get(apply_type, "Bonus #%d" % apply_type)


func get_wear_slot_for_item(vnum: int) -> int:
	var it := get_item(vnum)
	if it.is_empty():
		return -1
	var t: int = it.get("type", 0)
	var st: int = it.get("subtype", 0)
	match t:
		ItemType.WEAPON:
			return WearPos.ARROW if (st == WeaponSubType.ARROW or st == WeaponSubType.QUIVER) else WearPos.WEAPON
		ItemType.ARMOR:
			match st:
				ArmorSubType.BODY: return WearPos.BODY
				ArmorSubType.HEAD: return WearPos.HEAD
				ArmorSubType.SHIELD: return WearPos.SHIELD
				ArmorSubType.WRIST: return WearPos.WRIST
				ArmorSubType.FOOTS: return WearPos.FOOTS
				ArmorSubType.NECK: return WearPos.NECK
				ArmorSubType.EAR: return WearPos.EAR
				ArmorSubType.GLOVE: return WearPos.GLOVE
		ItemType.BELT:
			return WearPos.BELT
		ItemType.RING:
			return WearPos.RING1
		ItemType.COSTUME:
			match st:
				CostumeSubType.BODY: return WearPos.COSTUME_BODY
				CostumeSubType.HAIR: return WearPos.COSTUME_HAIR
				CostumeSubType.MOUNT: return WearPos.COSTUME_MOUNT
				CostumeSubType.SASH: return WearPos.COSTUME_SASH
				CostumeSubType.WEAPON: return WearPos.COSTUME_WEAPON
				CostumeSubType.AURA: return WearPos.COSTUME_AURA
				CostumeSubType.PET: return WearPos.COSTUME_PET
				CostumeSubType.SASH_SKIN: return WearPos.COSTUME_SASH_SKIN
	return -1


func format_tooltip_lines(vnum: int, attrs: Array = [], sockets: Array = [], refine_elem: int = 0) -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	var it := get_item(vnum)
	if it.is_empty():
		lines.append({"text": "Unknown Item #%d" % vnum, "color": Color.WHITE})
		return lines

	lines.append({"text": get_item_name(vnum), "color": Color(1.0, 0.85, 0.35)})
	var desc_info := Locale.get_item_desc(vnum)
	var desc: String = desc_info.get("desc", "")
	if not desc.is_empty():
		lines.append({"text": desc, "color": Color(0.75, 0.78, 0.82)})
	## Proto int arrays decode as plain Godot Arrays; index with int() casts.
	var limits: Array = it.get("limits", [])
	if limits.size() >= 2 and int(limits[0]) == 1 and int(limits[1]) > 0:
		lines.append({"text": "Required Level: %d" % int(limits[1]), "color": Color(0.85, 0.85, 0.85)})

	var t: int = it.get("type", 0)
	var vals: Array = it.get("values", [])
	if t == ItemType.WEAPON and vals.size() >= 6:
		var bonus := int(vals[5])
		if int(vals[3]) > 0 or int(vals[4]) > 0:
			lines.append({"text": "Attack Value: %d - %d" % [int(vals[3]) + bonus, int(vals[4]) + bonus], "color": Color(0.75, 0.92, 1.0)})
		if int(vals[1]) > 0 or int(vals[2]) > 0:
			lines.append({"text": "Magic Attack: %d - %d" % [int(vals[1]) + bonus, int(vals[2]) + bonus], "color": Color(0.75, 0.92, 1.0)})
	elif t == ItemType.ARMOR and vals.size() >= 6:
		var def_val := int(vals[1]) + int(vals[5]) * 2
		if def_val > 0:
			lines.append({"text": "Defense: +%d" % def_val, "color": Color(0.75, 0.92, 1.0)})

	var applies: Array = it.get("applies", [])
	for i in range(0, mini(applies.size(), 6), 2):
		var at := int(applies[i])
		var av := int(applies[i + 1])
		if at > 0 and av != 0:
			lines.append({"text": "%s +%d" % [get_apply_name(at), av], "color": Color(0.62, 0.95, 0.62)})

	for a in attrs:
		if a is Dictionary and int(a.get("type", 0)) > 0 and int(a.get("value", 0)) != 0:
			lines.append({"text": "%s +%d" % [get_apply_name(int(a["type"])), int(a["value"])], "color": Color(0.55, 0.82, 1.0)})

	if refine_elem > 0:
		var elems := ["", "Lightning", "Fire", "Ice", "Wind", "Earth", "Darkness"]
		var ename: String = elems[refine_elem] if refine_elem < elems.size() else "Element"
		lines.append({"text": "Elemental Power: %s" % ename, "color": Color(1.0, 0.65, 0.25)})

	for s in sockets:
		if int(s) > 28000:
			lines.append({"text": "Socket: %s" % get_item_name(int(s)), "color": Color(0.95, 0.72, 1.0)})

	var sell_p: int = it.get("sell_price", 0)
	if sell_p > 0:
		lines.append({"text": "Price: %d Yang" % sell_p, "color": Color(1.0, 0.9, 0.45)})
	return lines
