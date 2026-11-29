class_name RaceManager
extends RefCounted
## Port of GameLib/RaceManager + RaceData (CRaceData::LoadRaceData).
## Maps all 8 playable races (0..7) to their .msm files, parses BaseModelFileName / ShapeData / HairData,
## and resolves PC, Monster, NPC, Stone, and Mount motion `.gr2` VFS paths for the modern-asset runtime:
## legacy paths are kept verbatim (manifest-backed `VFS.file_exists` probes) and resolve to converted
## `.glb` models/motions at load time via the TFL JSON shim (`.msm`/`.msa`) + AssetCache GLB loading,
## with armor/weapon/motion parts bound onto the base skeleton by bone name.
# Exact CRaceData::ERaces mapping (0..7)
const PC_RACES: Dictionary = {
	0: {"name": "warrior_m",  "msm": "warrior_m.msm",  "folder": "d:/ymir work/pc/warrior/",   "job": 0, "sex": 1},
	1: {"name": "assassin_w", "msm": "assassin_w.msm", "folder": "d:/ymir work/pc/assassin/",  "job": 1, "sex": 0},
	2: {"name": "sura_m",     "msm": "sura_m.msm",     "folder": "d:/ymir work/pc/sura/",      "job": 2, "sex": 1},
	3: {"name": "shaman_w",   "msm": "shaman_w.msm",   "folder": "d:/ymir work/pc/shaman/",    "job": 3, "sex": 0},
	4: {"name": "warrior_w",  "msm": "warrior_w.msm",  "folder": "d:/ymir work/pc2/warrior/",  "job": 0, "sex": 0},
	5: {"name": "assassin_m", "msm": "assassin_m.msm", "folder": "d:/ymir work/pc2/assassin/", "job": 1, "sex": 1},
	6: {"name": "sura_w",     "msm": "sura_w.msm",     "folder": "d:/ymir work/pc2/sura/",     "job": 2, "sex": 0},
	7: {"name": "shaman_m",   "msm": "shaman_m.msm",   "folder": "d:/ymir work/pc2/shaman/",   "job": 3, "sex": 1},
}

# Skill vnum -> PC motion filename inside <pc_folder>/skill/
const SKILL_ANIM_FILES: Dictionary = {
	1: "samyeon.gr2", 2: "palbang.gr2", 3: "jeongwi.gr2", 4: "geomgyeong.gr2", 5: "tanhwan.gr2", 6: "gihyeol.gr2",
	16: "gigongcham.gr2", 17: "gyeoksan.gr2", 18: "daejin.gr2", 19: "cheongeun.gr2", 20: "geompung.gr2", 21: "noegeom.gr2",
	31: "amseup.gr2", 32: "gungsin.gr2", 33: "charyun.gr2", 34: "eunhyeong.gr2", 35: "sangong.gr2", 36: "seomjeon.gr2",
	46: "yeonsa.gr2", 47: "gwangyeok.gr2", 48: "hwajo.gr2", 49: "gyeonggong.gr2", 50: "gigung.gr2", 51: "seomgwang.gr2",
	61: "swaeryeong.gr2", 62: "yonggwon.gr2", 63: "gwigeom.gr2", 64: "gongpo.gr2", 65: "jumagap.gr2", 66: "pabeop.gr2",
	76: "maryeong.gr2", 77: "hwayeom.gr2", 78: "muyeong.gr2", 79: "heuksin.gr2", 80: "tusok.gr2", 81: "mahwan.gr2",
	91: "bipabu.gr2", 92: "yongpa.gr2", 93: "paeryong.gr2", 94: "hosin.gr2", 95: "boho.gr2", 96: "gicheon.gr2",
	106: "noejeon.gr2", 107: "byeorak.gr2", 108: "pokroe.gr2", 109: "jeongeop.gr2", 110: "kwaesok.gr2", 111: "jeungryeok.gr2",
}

# CRaceMotionData::EMotionEventType (GameLib/RaceMotionData.h:205)
const MOTION_EVENT_TYPE_NONE: int = 0
const MOTION_EVENT_TYPE_EFFECT: int = 1
const MOTION_EVENT_TYPE_SCREEN_WAVING: int = 2
const MOTION_EVENT_TYPE_SCREEN_FLASHING: int = 3
const MOTION_EVENT_TYPE_SPECIAL_ATTACKING: int = 4
const MOTION_EVENT_TYPE_SOUND: int = 5
const MOTION_EVENT_TYPE_FLY: int = 6
const MOTION_EVENT_TYPE_CHARACTER_SHOW: int = 7
const MOTION_EVENT_TYPE_CHARACTER_HIDE: int = 8
const MOTION_EVENT_TYPE_WARP: int = 9
const MOTION_EVENT_TYPE_EFFECT_TO_TARGET: int = 10

var _pc_msm_cache: Dictionary = {}    # race_id: int -> Dictionary
var _mob_cache: Dictionary = {}       # vnum: int -> Dictionary
var _motion_cache: Dictionary = {}    # cache_key: String -> String (resolved path)
var _skill_msa_cache: Dictionary = {} # "race_id:skill_vnum:grade" -> Dictionary
var _melee_msa_cache: Dictionary = {} # "race_id:combo:wfolder:mounted" -> Dictionary
var _mob_msa_cache: Dictionary = {}   # "mob_vnum:motion_key" -> Dictionary
var _msa_file_cache: Dictionary = {}  # norm_msa_path -> Dictionary


func get_pc_race_info(race_id: int) -> Dictionary:
	return PC_RACES.get(race_id, PC_RACES[0])


func get_pc_folder(race_id: int) -> String:
	return str(get_pc_race_info(race_id).get("folder", "d:/ymir work/pc/warrior/"))


func get_pc_msm_data(race_id: int) -> Dictionary:
	var rid: int = clampi(race_id, 0, 7)
	if _pc_msm_cache.has(rid):
		return _pc_msm_cache[rid]
	var info: Dictionary = PC_RACES[rid]
	var msm_name: String = str(info["msm"])
	var parsed: Dictionary = _parse_msm_file(msm_name, str(info["folder"]))
	if parsed.is_empty():
		parsed = _parse_msm_file("root/" + msm_name, str(info["folder"]))
	if parsed.is_empty():
		var job_names: Array[String] = ["warrior", "assassin", "sura", "shaman"]
		var jn: String = job_names[int(info["job"])]
		parsed = {
			"base_model": str(info["folder"]) + jn + "_novice.gr2",
			"shapes": {},
			"hairs": {},
		}
	_pc_msm_cache[rid] = parsed
	return parsed


func get_pc_base_model(race_id: int) -> String:
	return str(get_pc_msm_data(race_id).get("base_model", ""))


## In Metin2 item_proto, armor alValues[3] stores the .msm ShapeIndex.
func get_armor_shape_index(armor_vnum: int) -> int:
	if armor_vnum <= 0 or ItemDB == null:
		return 0
	var it: Dictionary = ItemDB.get_item(armor_vnum)
	if it.is_empty():
		return 0
	var vals: PackedInt32Array = it.get("values", PackedInt32Array())
	if vals.size() >= 4 and vals[3] > 0:
		return int(vals[3])
	return 0


func get_pc_shape(race_id: int, shape_index: int) -> Dictionary:
	var data: Dictionary = get_pc_msm_data(race_id)
	var shapes: Dictionary = data.get("shapes", {})
	if shapes.has(shape_index):
		return shapes[shape_index]
	if shapes.has(0):
		return shapes[0]
	return {
		"model": str(data.get("base_model", "")),
		"skins": {},
	}


func get_pc_hair(race_id: int, hair_index: int) -> Dictionary:
	var data: Dictionary = get_pc_msm_data(race_id)
	var hairs: Dictionary = data.get("hairs", {})
	if hairs.has(hair_index):
		return hairs[hair_index]
	if hairs.has(0):
		return hairs[0]
	return {}


func get_pc_weapon_folder(race_id: int, weapon_vnum: int) -> String:
	if weapon_vnum <= 0 or ItemDB == null:
		return "general"
	var it: Dictionary = ItemDB.get_item(weapon_vnum)
	if it.is_empty():
		return "general"
	var itype: int = int(it.get("type", 0))
	if itype != ItemDB.ItemType.WEAPON:
		return "general"
	var sub: int = int(it.get("subtype", 0))
	match sub:
		ItemDB.WeaponSubType.SWORD:
			return "onehand_sword"
		ItemDB.WeaponSubType.TWO_HANDED:
			return "twohand_sword"
		ItemDB.WeaponSubType.DAGGER, ItemDB.WeaponSubType.CLAW:
			return "dualhand_sword"
		ItemDB.WeaponSubType.BOW:
			return "bow"
		ItemDB.WeaponSubType.BELL:
			return "bell"
		ItemDB.WeaponSubType.FAN:
			return "fan"
		_:
			var job: int = int(get_pc_race_info(race_id).get("job", 0))
			return "onehand_sword" if (job == 0 or job == 2) else "general"


func resolve_weapon_folder_from_type(race_id: int, weapon_type: Variant) -> String:
	if weapon_type is String:
		var s: String = (weapon_type as String).strip_edges().replace("\\", "/").to_lower()
		if s.is_empty() or s == "unarmed" or s == "fist" or s == "none":
			return "general"
		match s:
			"sword", "onehand", "onehand_sword":
				return "onehand_sword"
			"twohand", "two_handed", "twohand_sword":
				return "twohand_sword"
			"dagger", "claw", "dualhand", "dualhand_sword":
				return "dualhand_sword"
			"bow":
				return "bow"
			"bell":
				return "bell"
			"fan":
				return "fan"
			"general":
				return "general"
			_:
				return s
	var wt: int = int(weapon_type)
	if wt <= 0:
		return "general"
	if ItemDB != null:
		var it: Dictionary = ItemDB.get_item(wt)
		if not it.is_empty() and int(it.get("type", 0)) == ItemDB.ItemType.WEAPON:
			return get_pc_weapon_folder(race_id, wt)
		match wt:
			ItemDB.WeaponSubType.DAGGER, ItemDB.WeaponSubType.CLAW:
				return "dualhand_sword"
			ItemDB.WeaponSubType.BOW:
				return "bow"
			ItemDB.WeaponSubType.TWO_HANDED:
				return "twohand_sword"
			ItemDB.WeaponSubType.BELL:
				return "bell"
			ItemDB.WeaponSubType.FAN:
				return "fan"
			_:
				return "onehand_sword"
	match wt:
		1, 8:
			return "dualhand_sword"
		2:
			return "bow"
		3:
			return "twohand_sword"
		4:
			return "bell"
		5:
			return "fan"
		_:
			return "onehand_sword"


# GameLib/RaceMotionData.cpp:333 CRaceMotionData::LoadMotionData (skills)
func resolve_pc_skill_motion_data(race_id: int, skill_vnum: int, skill_grade: int = 1) -> Dictionary:
	var rid: int = clampi(race_id, 0, 7)
	var grade: int = clampi(skill_grade, 1, 4)
	var cache_key: String = "%d:%d:%d" % [rid, skill_vnum, grade]
	if _skill_msa_cache.has(cache_key):
		return _skill_msa_cache[cache_key]

	var result: Dictionary = _make_empty_motion_data(1.0, 0.22)
	var anim_entry: String = str(SKILL_ANIM_FILES.get(skill_vnum, ""))
	var stem: String = anim_entry.get_basename()
	if stem.is_empty():
		_skill_msa_cache[cache_key] = result
		return result

	var folder: String = get_pc_folder(rid)
	var search_dirs: Array[String] = [folder + "skill/"]
	if folder.contains("/pc2/"):
		search_dirs.append(folder.replace("/pc2/", "/pc/") + "skill/")

	var msa_path: String = ""
	for sdir in search_dirs:
		for g in range(grade, 1, -1):
			var cand_g: String = "%s%s_%d.msa" % [sdir, stem, g]
			if VFS.file_exists(cand_g):
				msa_path = cand_g
				break
		if not msa_path.is_empty():
			break
		var cand_base: String = "%s%s.msa" % [sdir, stem]
		if VFS.file_exists(cand_base):
			msa_path = cand_base
			break

	var fallback_gr2: String = ""
	for sdir in search_dirs:
		var gr2_cand: String = "%s%s.gr2" % [sdir, stem]
		if VFS.file_exists(gr2_cand):
			fallback_gr2 = gr2_cand
			break

	if msa_path.is_empty():
		result["motion_file"] = fallback_gr2
		_skill_msa_cache[cache_key] = result
		return result

	result = _load_msa_from_vfs(msa_path, fallback_gr2, 1.0, 0.22)
	_skill_msa_cache[cache_key] = result
	return result


# GameLib/RaceMotionData.cpp:333 CRaceMotionData::LoadMotionData (PC melee combos & normal attack)
func resolve_melee_motion_data(race_vnum: int, combo_index: int = 1, weapon_type: Variant = 0, is_mounted: bool = false) -> Dictionary:
	if race_vnum > 7:
		return resolve_mob_attack_motion_data(race_vnum, "attack")

	var rid: int = clampi(race_vnum, 0, 7)
	var cidx: int = clampi(combo_index, 0, 8)
	var wfolder: String = resolve_weapon_folder_from_type(rid, weapon_type)
	var cache_key: String = "%d:%d:%s:%d" % [rid, cidx, wfolder, 1 if is_mounted else 0]
	if _melee_msa_cache.has(cache_key):
		return _melee_msa_cache[cache_key]

	var folder: String = get_pc_folder(rid)
	var folders_to_try: Array[String] = [folder]
	if folder.contains("/pc2/"):
		folders_to_try.append(folder.replace("/pc2/", "/pc/"))

	var prefixes: Array[String] = []
	for fdir in folders_to_try:
		if is_mounted:
			if wfolder != "general" and not wfolder.begins_with("horse"):
				prefixes.append(fdir + "horse_" + wfolder + "/")
			prefixes.append(fdir + "horse/")
		if wfolder != "general":
			prefixes.append(fdir + wfolder + "/")
		prefixes.append(fdir + "general/")
		if wfolder != "onehand_sword":
			prefixes.append(fdir + "onehand_sword/")

	var msa_names: Array[String] = []
	if cidx <= 0:
		msa_names = ["attack.msa", "normal_attack.msa", "attack_1.msa", "combo_01.msa"]
	elif cidx == 1:
		msa_names = ["combo_01.msa", "attack.msa", "normal_attack.msa", "attack_1.msa"]
	else:
		msa_names = ["combo_%02d.msa" % cidx, "attack_%d.msa" % (cidx - 1), "combo_01.msa", "attack.msa"]

	var msa_path: String = ""
	for pref in prefixes:
		for fn in msa_names:
			var cand: String = pref + fn
			if VFS.file_exists(cand):
				msa_path = cand
				break
		if not msa_path.is_empty():
			break

	var motion_key: String = "attack" if cidx <= 1 else ("attack_%d" % clampi(cidx, 1, 4))
	var fallback_gr2: String = ""
	if not msa_path.is_empty():
		var sibling_gr2: String = msa_path.get_basename() + ".gr2"
		if VFS.file_exists(sibling_gr2):
			fallback_gr2 = sibling_gr2
	if fallback_gr2.is_empty():
		var wvnum: int = int(weapon_type) if (weapon_type is int) else 0
		fallback_gr2 = resolve_pc_motion_path(rid, motion_key, wvnum, is_mounted, 0, 1)

	var result: Dictionary = _make_empty_motion_data(0.0, 0.0)
	if not msa_path.is_empty():
		result = _load_msa_from_vfs(msa_path, fallback_gr2, 0.0, 0.0)
	else:
		result["motion_file"] = fallback_gr2

	_melee_msa_cache[cache_key] = result
	return result


# GameLib/RaceMotionData.cpp:333 CRaceMotionData::LoadMotionData (Monster/NPC motions)
func resolve_mob_attack_motion_data(mob_vnum: int, motion_key: String = "attack") -> Dictionary:
	var mkey: String = motion_key.strip_edges().to_lower()
	if mkey.is_empty():
		mkey = "attack"
	var cache_key: String = "%d:%s" % [mob_vnum, mkey]
	if _mob_msa_cache.has(cache_key):
		return _mob_msa_cache[cache_key]

	var mob_data: Dictionary = resolve_mob_data(mob_vnum)
	var msa_path: String = ""
	if not mob_data.is_empty():
		var motion_msas: Dictionary = mob_data.get("motion_msas", {})
		if motion_msas.has(mkey):
			msa_path = str(motion_msas[mkey])
		elif (mkey == "normal_attack" or mkey.begins_with("attack")) and motion_msas.has("attack"):
			msa_path = str(motion_msas["attack"])
		elif mkey == "walk" and motion_msas.has("run"):
			msa_path = str(motion_msas["run"])
		elif mkey == "run" and motion_msas.has("walk"):
			msa_path = str(motion_msas["walk"])

	var fallback_gr2: String = resolve_mob_motion_path(mob_vnum, mkey)
	if msa_path.is_empty() and not fallback_gr2.is_empty():
		var cand_msa: String = fallback_gr2.get_basename() + ".msa"
		if VFS.file_exists(cand_msa):
			msa_path = cand_msa

	var result: Dictionary = _make_empty_motion_data(0.0, 0.0)
	if not msa_path.is_empty():
		result = _load_msa_from_vfs(msa_path, fallback_gr2, 0.0, 0.0)
	else:
		result["motion_file"] = fallback_gr2

	_mob_msa_cache[cache_key] = result
	return result


## Unified PC motion data resolver (skill, melee combo, or general .msa companion).
func resolve_pc_motion_data(race_id: int, motion_key: String, weapon_vnum: int = 0,
		is_mounted: bool = false, skill_vnum: int = 0, skill_grade: int = 1) -> Dictionary:
	var mkey: String = motion_key.strip_edges().to_lower()
	if mkey == "skill" and skill_vnum > 0:
		return resolve_pc_skill_motion_data(race_id, skill_vnum, skill_grade)
	if mkey == "normal_attack":
		return resolve_melee_motion_data(race_id, 0, weapon_vnum, is_mounted)
	if mkey == "attack":
		return resolve_melee_motion_data(race_id, 1, weapon_vnum, is_mounted)
	if mkey.begins_with("attack_"):
		var idx: int = int(mkey.substr(7))
		return resolve_melee_motion_data(race_id, maxi(1, idx), weapon_vnum, is_mounted)

	var gr2_path: String = resolve_pc_motion_path(race_id, mkey, weapon_vnum, is_mounted, skill_vnum, skill_grade)
	if not gr2_path.is_empty():
		var msa_cand: String = gr2_path.get_basename() + ".msa"
		if VFS.file_exists(msa_cand):
			return _load_msa_from_vfs(msa_cand, gr2_path, 0.0, 0.0)
	var res: Dictionary = _make_empty_motion_data(0.0, 0.0)
	res["motion_file"] = gr2_path
	return res


## Deterministic .msa text/JSON parser (GameLib/RaceMotionData.cpp:333 + GameType.cpp:19-115).
static func parse_msa_text(txt: String, msa_path: String = "") -> Dictionary:
	if txt.strip_edges().is_empty():
		return _make_empty_motion_data(0.0, 0.0)
	var loader := TextFileLoader.new()
	loader.source_path = msa_path
	if not TextFileLoader._try_parse_modern_json(loader, txt):
		loader.parse_text(txt)
	return _parse_msa_loader(loader, msa_path, "", 0.0, 0.0, null)


func _load_msa_from_vfs(msa_path: String, fallback_gr2: String = "",
		default_duration: float = 0.0, default_hit_time: float = 0.0) -> Dictionary:
	var norm_key: String = "%s|%s|%.3f|%.3f" % [msa_path.to_lower(), fallback_gr2.to_lower(), default_duration, default_hit_time]
	if _msa_file_cache.has(norm_key):
		return _msa_file_cache[norm_key]
	var loader: TextFileLoader = TextFileLoader.load_from_vfs(msa_path)
	if loader == null:
		var fallback_res: Dictionary = _make_empty_motion_data(default_duration, default_hit_time)
		fallback_res["motion_file"] = fallback_gr2
		_msa_file_cache[norm_key] = fallback_res
		return fallback_res
	var parsed: Dictionary = _parse_msa_loader(loader, msa_path, fallback_gr2, default_duration, default_hit_time, VFS)
	_msa_file_cache[norm_key] = parsed
	return parsed

static func _make_empty_motion_data(default_duration: float = 0.0, default_hit_time: float = 0.0) -> Dictionary:
	var empty_effects: Array[Dictionary] = []
	var empty_events: Array[Dictionary] = []
	var empty_hits: Array[Dictionary] = []
	return {
		"has_msa": false,
		"msa_path": "",
		"motion_file": "",
		"sound_script_path": "",
		"duration": default_duration,
		"accumulation": Vector3.ZERO,
		"accumulation_m2": Vector3.ZERO,
		"is_combo_motion": false,
		"combo_input_start_time": 0.0,
		"next_combo_time": 0.0,
		"combo_input_end_time": 0.0,
		"is_attacking_motion": false,
		"attack_type": 0,
		"hitting_type": 0,
		"stiffen_time": 0.0,
		"invisible_time": 0.0,
		"external_force": 0.0,
		"hit_limit_count": 0,
		"motion_type": 0,
		"attacking_start_time": 0.0,
		"attacking_end_time": 0.0,
		"hit_time": default_hit_time,
		"hit_data": empty_hits,
		"is_loop_motion": false,
		"loop_count": 0,
		"cancel_enable_skill": false,
		"loop_start_time": 0.0,
		"loop_end_time": 0.0,
		"has_splash_event": false,
		"motion_events": empty_events,
		"effects": empty_effects,
	}


# GameLib/RaceMotionData.cpp:333-497 + GameType.cpp:19-115 + RaceMotionDataEvent.h
static func _parse_msa_loader(loader: TextFileLoader, msa_path: String, fallback_gr2: String = "",
		default_duration: float = 0.0, default_hit_time: float = 0.0, vfs_ref: Variant = null) -> Dictionary:
	var result: Dictionary = _make_empty_motion_data(default_duration, default_hit_time)
	if loader == null or loader.root == null:
		result["motion_file"] = fallback_gr2
		return result

	var msa_norm: String = msa_path.strip_edges().replace("\\", "/")
	var msa_dir: String = _norm_dir(msa_norm.get_base_dir())
	var mf_raw: String = loader.root.get_string("motionfilename", "")
	var motion_file: String = ""
	if not mf_raw.is_empty():
		var resolved_mf: String = _resolve_path(mf_raw, msa_dir)
		if vfs_ref == null:
			motion_file = resolved_mf
		elif bool(vfs_ref.call("file_exists", resolved_mf)):
			motion_file = resolved_mf
		else:
			var local_mf: String = msa_dir + mf_raw.replace("\\", "/").get_file().to_lower()
			if bool(vfs_ref.call("file_exists", local_mf)):
				motion_file = local_mf
	if motion_file.is_empty():
		motion_file = fallback_gr2

	var duration: float = loader.root.get_float("motionduration", 0.0)
	if duration <= 0.0:
		duration = default_duration

	var acc_m2: Vector3 = loader.root.get_vec3("accumulation", Vector3.ZERO)
	var accumulation: Vector3 = Vector3(acc_m2.x * 0.01, acc_m2.z * 0.01, -acc_m2.y * 0.01)

	var sound_script_path: String = ""
	var msa_low: String = msa_norm.to_lower()
	if msa_low.begins_with("d:/ymir work/") and msa_low.length() > 13:
		sound_script_path = "sound/" + msa_low.substr(13).get_basename() + ".mss"

	# ComboInputData (RaceMotionData.cpp:378-388)
	var is_combo_motion: bool = false
	var combo_start: float = 0.0
	var combo_next: float = 0.0
	var combo_end: float = 0.0
	var cmb_grp: TextFileLoader.GroupNode = loader.root.get_child("comboinputdata")
	if cmb_grp != null:
		is_combo_motion = true
		if cmb_grp.props.has("preinputtime"):
			combo_start = cmb_grp.get_float("preinputtime", 0.0)
		else:
			combo_start = cmb_grp.get_float("comboinputstarttime", 0.0)
		if cmb_grp.props.has("directinputtime"):
			combo_next = cmb_grp.get_float("directinputtime", combo_start)
		else:
			combo_next = cmb_grp.get_float("nextcombotime", combo_start)
		if cmb_grp.props.has("inputlimittime"):
			combo_end = cmb_grp.get_float("inputlimittime", 0.0)
		else:
			combo_end = cmb_grp.get_float("comboinputendtime", 0.0)
	elif loader.root.props.has("comboinputstarttime") or loader.root.props.has("preinputtime"):
		is_combo_motion = true
		combo_start = loader.root.get_float("preinputtime", loader.root.get_float("comboinputstarttime", 0.0))
		combo_next = loader.root.get_float("directinputtime", loader.root.get_float("nextcombotime", combo_start))
		combo_end = loader.root.get_float("inputlimittime", loader.root.get_float("comboinputendtime", 0.0))

	# AttackingData (GameType.cpp:19-115)
	var is_attacking_motion: bool = false
	var attack_type: int = 0
	var hitting_type: int = 0
	var stiffen_time: float = 0.0
	var invisible_time: float = 0.0
	var external_force: float = 0.0
	var hit_limit_count: int = 0
	var motion_type: int = 0
	var hit_data: Array[Dictionary] = []

	var atk_grp: TextFileLoader.GroupNode = loader.root.get_child("attackingdata")
	if atk_grp != null:
		is_attacking_motion = true
		attack_type = atk_grp.get_int("attacktype", 0)
		hitting_type = atk_grp.get_int("hittingtype", 0)
		stiffen_time = atk_grp.get_float("stiffentime", 0.0)
		invisible_time = atk_grp.get_float("invisibletime", 0.0)
		external_force = atk_grp.get_float("externalforce", 0.0)
		hit_limit_count = atk_grp.get_int("hitlimitcount", 0)
		if atk_grp.props.has("motiontype"):
			motion_type = atk_grp.get_int("motiontype", 0)
		else:
			motion_type = atk_grp.get_int("attackingtype", 0)

		if atk_grp.props.has("hitdatacount"):
			var hit_count: int = atk_grp.get_int("hitdatacount", 0)
			for hi in range(hit_count):
				var hnode: TextFileLoader.GroupNode = atk_grp.get_child("hitdata%02d" % hi)
				if hnode == null and hi < atk_grp.children.size():
					var cand_child: TextFileLoader.GroupNode = atk_grp.children[hi]
					if cand_child.name != "hitposition":
						hnode = cand_child
				if hnode != null:
					hit_data.append(_parse_hit_data_node(hnode))
			if hit_data.is_empty():
				for hc in atk_grp.children:
					if hc.props.has("attackingstarttime") or hc.props.has("attackingendtime"):
						hit_data.append(_parse_hit_data_node(hc))
		elif atk_grp.props.has("attackingstarttime") or atk_grp.props.has("attackingendtime"):
			hit_data.append(_parse_hit_data_node(atk_grp))
		else:
			for hc in atk_grp.children:
				if hc.props.has("attackingstarttime") or hc.props.has("attackingendtime"):
					hit_data.append(_parse_hit_data_node(hc))
	elif loader.root.props.has("attackingstarttime") or loader.root.props.has("hittingtype"):
		is_attacking_motion = true
		attack_type = loader.root.get_int("attacktype", 0)
		hitting_type = loader.root.get_int("hittingtype", 0)
		stiffen_time = loader.root.get_float("stiffentime", 0.0)
		invisible_time = loader.root.get_float("invisibletime", 0.0)
		external_force = loader.root.get_float("externalforce", 0.0)
		hit_limit_count = loader.root.get_int("hitlimitcount", 0)
		motion_type = loader.root.get_int("motiontype", loader.root.get_int("attackingtype", 0))
		if loader.root.props.has("attackingstarttime") or loader.root.props.has("attackingendtime"):
			hit_data.append(_parse_hit_data_node(loader.root))

	# LoopData (RaceMotionData.cpp:396-411)
	var is_loop_motion: bool = false
	var loop_count: int = 0
	var cancel_enable_skill: bool = false
	var loop_start_time: float = 0.0
	var loop_end_time: float = 0.0
	var lp_grp: TextFileLoader.GroupNode = loader.root.get_child("loopdata")
	if lp_grp != null:
		is_loop_motion = true
		loop_count = lp_grp.get_int("motionloopcount", -1)
		cancel_enable_skill = lp_grp.get_bool("loopcancelenable", false)
		loop_start_time = lp_grp.get_float("loopstarttime", 0.0)
		loop_end_time = lp_grp.get_float("loopendtime", 0.0)

	# MotionEventData (RaceMotionData.cpp:412-479 + RaceMotionDataEvent.h)
	var motion_events: Array[Dictionary] = []
	var effects: Array[Dictionary] = []
	var has_splash_event: bool = false
	var first_splash_event: Dictionary = {}

	var evt_grp: TextFileLoader.GroupNode = loader.root.get_child("motioneventdata")
	if evt_grp != null:
		for ev in evt_grp.children:
			var etype: int = ev.get_int("motioneventtype", 0)
			var st: float = ev.get_float("startingtime", 0.0)
			var dur: float = ev.get_float("duringtime", 0.0)
			var ev_dict: Dictionary = {
				"event_type": etype,
				"start_time": st,
				"duration": dur,
			}
			match etype:
				MOTION_EVENT_TYPE_EFFECT:
					var efile_raw: String = ev.get_string("effectfilename", "")
					var efile: String = _resolve_path(efile_raw, msa_dir) if not efile_raw.is_empty() else ""
					var att: bool = ev.get_bool("attachingenable", false)
					var bname: String = ev.get_string("attachingbonename", "")
					var fol: bool = ev.get_bool("followingenable", false)
					var indep: bool = ev.get_bool("independentflag", false)
					var epos_m2: Vector3 = ev.get_vec3("effectposition", Vector3.ZERO)
					var epos: Vector3 = Vector3(epos_m2.x * 0.01, epos_m2.z * 0.01, -epos_m2.y * 0.01)
					ev_dict["independent"] = indep
					ev_dict["attaching"] = att
					ev_dict["bone"] = bname
					ev_dict["following"] = fol
					ev_dict["effect_file"] = efile
					ev_dict["offset"] = epos
					ev_dict["offset_m2"] = epos_m2
					if not efile.is_empty():
						effects.append({
							"event_type": etype,
							"start_time": st,
							"attaching": att,
							"bone": bname,
							"following": fol,
							"effect_file": efile,
							"offset": epos,
						})
				MOTION_EVENT_TYPE_EFFECT_TO_TARGET:
					var efile_raw2: String = ev.get_string("effectfilename", "")
					var efile2: String = _resolve_path(efile_raw2, msa_dir) if not efile_raw2.is_empty() else ""
					var fol2: bool = ev.get_bool("followingenable", false)
					var fish2: bool = ev.get_bool("fishingeffectflag", false)
					var epos2_m2: Vector3 = ev.get_vec3("effectposition", Vector3.ZERO)
					var epos2: Vector3 = Vector3(epos2_m2.x * 0.01, epos2_m2.z * 0.01, -epos2_m2.y * 0.01)
					ev_dict["following"] = fol2
					ev_dict["fishing_effect"] = fish2
					ev_dict["effect_file"] = efile2
					ev_dict["offset"] = epos2
					ev_dict["offset_m2"] = epos2_m2
					if not efile2.is_empty():
						effects.append({
							"event_type": etype,
							"start_time": st,
							"attaching": false,
							"bone": "",
							"following": fol2,
							"effect_file": efile2,
							"offset": epos2,
						})
				MOTION_EVENT_TYPE_SCREEN_WAVING:
					ev_dict["power"] = ev.get_int("power", 0)
					ev_dict["affecting_range"] = ev.get_int("affectingrange", 0)
				MOTION_EVENT_TYPE_SPECIAL_ATTACKING:
					has_splash_event = true
					ev_dict["enable_hit_process"] = ev.get_bool("enablehitprocess", true)
					ev_dict["attack_type"] = ev.get_int("attacktype", 0)
					ev_dict["hitting_type"] = ev.get_int("hittingtype", 0)
					ev_dict["stiffen_time"] = ev.get_float("stiffentime", 0.0)
					ev_dict["invisible_time"] = ev.get_float("invisibletime", 0.0)
					ev_dict["external_force"] = ev.get_float("externalforce", 0.0)
					ev_dict["hit_limit_count"] = ev.get_int("hitlimitcount", 0)
					ev_dict["collision_type"] = ev.get_int("collisiontype", 0)
					var spheres: Array[Dictionary] = []
					for sc in ev.children:
						if sc.name.begins_with("spheredata") or sc.props.has("radius"):
							var sr_m2: float = sc.get_float("radius", 0.0)
							var sp_m2: Vector3 = sc.get_vec3("position", Vector3.ZERO)
							spheres.append({
								"radius": sr_m2 * 0.01,
								"radius_m2": sr_m2,
								"position": Vector3(sp_m2.x * 0.01, sp_m2.z * 0.01, -sp_m2.y * 0.01),
								"position_m2": sp_m2,
							})
					ev_dict["spheres"] = spheres
					if first_splash_event.is_empty():
						first_splash_event = ev_dict
				MOTION_EVENT_TYPE_SOUND:
					var sfile_raw: String = ev.get_string("soundfilename", "")
					ev_dict["sound_file"] = _resolve_sound_path(sfile_raw, msa_dir)
				MOTION_EVENT_TYPE_FLY:
					var ffile_raw: String = ev.get_string("flyfilename", "")
					var fpos_m2: Vector3 = ev.get_vec3("flyposition", Vector3.ZERO)
					ev_dict["attaching"] = ev.get_bool("attachingenable", false)
					ev_dict["bone"] = ev.get_string("attachingbonename", "")
					ev_dict["fly_file"] = _resolve_path(ffile_raw, msa_dir) if not ffile_raw.is_empty() else ""
					ev_dict["offset"] = Vector3(fpos_m2.x * 0.01, fpos_m2.z * 0.01, -fpos_m2.y * 0.01)
					ev_dict["offset_m2"] = fpos_m2
				MOTION_EVENT_TYPE_CHARACTER_SHOW, MOTION_EVENT_TYPE_CHARACTER_HIDE, MOTION_EVENT_TYPE_WARP, MOTION_EVENT_TYPE_SCREEN_FLASHING:
					pass
			motion_events.append(ev_dict)

	# Compute primary attacking_start_time / attacking_end_time / hit_time
	var atk_start: float = -1.0
	var atk_end: float = -1.0
	for hd in hit_data:
		var hs: float = float(hd.get("attacking_start_time", 0.0))
		var he: float = float(hd.get("attacking_end_time", 0.0))
		if hs > 0.0 or he > 0.0:
			atk_start = hs
			atk_end = he
			break
	if atk_start < 0.0 and not first_splash_event.is_empty():
		atk_start = float(first_splash_event.get("start_time", 0.0))
		atk_end = atk_start + maxf(0.0, float(first_splash_event.get("duration", 0.0)))
		if hit_limit_count <= 0:
			hit_limit_count = int(first_splash_event.get("hit_limit_count", 0))
		if external_force <= 0.0:
			external_force = float(first_splash_event.get("external_force", 0.0))
		if hitting_type == 0:
			hitting_type = int(first_splash_event.get("hitting_type", 0))
	elif atk_start < 0.0 and not hit_data.is_empty():
		atk_start = float(hit_data[0].get("attacking_start_time", 0.0))
		atk_end = float(hit_data[0].get("attacking_end_time", 0.0))

	if atk_start < 0.0:
		atk_start = 0.0
	if atk_end < atk_start:
		atk_end = atk_start

	var hit_time: float = atk_start if atk_start > 0.0 else default_hit_time

	result["has_msa"] = true
	result["msa_path"] = msa_norm
	result["motion_file"] = motion_file
	result["sound_script_path"] = sound_script_path
	result["duration"] = duration
	result["accumulation"] = accumulation
	result["accumulation_m2"] = acc_m2
	result["is_combo_motion"] = is_combo_motion
	result["combo_input_start_time"] = combo_start
	result["next_combo_time"] = combo_next
	result["combo_input_end_time"] = combo_end
	result["is_attacking_motion"] = is_attacking_motion
	result["attack_type"] = attack_type
	result["hitting_type"] = hitting_type
	result["stiffen_time"] = stiffen_time
	result["invisible_time"] = invisible_time
	result["external_force"] = external_force
	result["hit_limit_count"] = hit_limit_count
	result["motion_type"] = motion_type
	result["attacking_start_time"] = atk_start
	result["attacking_end_time"] = atk_end
	result["hit_time"] = hit_time
	result["hit_data"] = hit_data
	result["is_loop_motion"] = is_loop_motion
	result["loop_count"] = loop_count
	result["cancel_enable_skill"] = cancel_enable_skill
	result["loop_start_time"] = loop_start_time
	result["loop_end_time"] = loop_end_time
	result["has_splash_event"] = has_splash_event
	result["motion_events"] = motion_events
	result["effects"] = effects
	return result


# GameLib/GameType.cpp:44-78 SHitData::Load (including mapHitPosition swept segments)
static func _parse_hit_data_node(node: TextFileLoader.GroupNode) -> Dictionary:
	var wlen_cm: float = node.get_float("weaponlength", 0.0)
	var map_hit_pos: Array[Dictionary] = []
	var hp_grp: TextFileLoader.GroupNode = node.get_child("hitposition")
	if hp_grp != null:
		for k_raw in hp_grp.props.keys():
			var k_str: String = str(k_raw)
			if k_str == "__lines__" or not k_str.is_valid_float():
				continue
			var t: float = float(k_str)
			var vals: Variant = hp_grp.props[k_raw]
			if vals is Array and (vals as Array).size() >= 6:
				var arr: Array = vals as Array
				if arr[0] is Array:
					continue
				map_hit_pos.append({
					"time": t,
					"last_pos": Vector3(float(arr[0]), float(arr[1]), float(arr[2])),
					"pos": Vector3(float(arr[3]), float(arr[4]), float(arr[5])),
				})
	elif node.props.has("hitposition"):
		var tv: Variant = node.props["hitposition"]
		if tv is Array:
			var arr2: Array = tv as Array
			var idx := 0
			while idx + 6 < arr2.size():
				map_hit_pos.append({
					"time": float(arr2[idx]),
					"last_pos": Vector3(float(arr2[idx + 1]), float(arr2[idx + 2]), float(arr2[idx + 3])),
					"pos": Vector3(float(arr2[idx + 4]), float(arr2[idx + 5]), float(arr2[idx + 6])),
				})
				idx += 7
	map_hit_pos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["time"]) < float(b["time"]))
	return {
		"attacking_start_time": node.get_float("attackingstarttime", 0.0),
		"attacking_end_time": node.get_float("attackingendtime", 0.0),
		"attacking_bone": node.get_string("attackingbone", ""),
		"weapon_length": wlen_cm,
		"weapon_length_m": wlen_cm * 0.01,
		"map_hit_position": map_hit_pos,
	}


static func _resolve_sound_path(p: String, base_dir: String) -> String:
	var s: String = p.strip_edges().replace("\\", "/")
	if s.is_empty():
		return ""
	var low: String = s.to_lower()
	if low.begins_with("sound/") or low.begins_with("bgm/") or low.begins_with("d:/") or low.begins_with("ymir work/"):
		return low
	return _norm_dir(base_dir) + low


func resolve_pc_motion_path(race_id: int, motion_key: String, weapon_vnum: int = 0,
		is_mounted: bool = false, skill_vnum: int = 0, skill_grade: int = 1) -> String:
	var cache_key: String = "pc:%d:%s:%d:%d:%d:%d" % [race_id, motion_key, weapon_vnum, 1 if is_mounted else 0, skill_vnum, skill_grade]
	if _motion_cache.has(cache_key):
		return str(_motion_cache[cache_key])

	var folder: String = get_pc_folder(race_id)
	var wfolder: String = get_pc_weapon_folder(race_id, weapon_vnum)
	var candidates: Array[String] = []

	if motion_key == "skill" and skill_vnum > 0:
		var msa_data: Dictionary = resolve_pc_skill_motion_data(race_id, skill_vnum, skill_grade)
		var msa_mf: String = str(msa_data.get("motion_file", ""))
		if not msa_mf.is_empty() and VFS.file_exists(msa_mf):
			_motion_cache[cache_key] = msa_mf
			return msa_mf
		var sf: String = str(SKILL_ANIM_FILES.get(skill_vnum, ""))
		if not sf.is_empty():
			candidates.append(folder + "skill/" + sf)
			if folder.contains("/pc2/"):
				candidates.append(folder.replace("/pc2/", "/pc/") + "skill/" + sf)
		candidates.append(folder + wfolder + "/combo_04.gr2")
		candidates.append(folder + "onehand_sword/combo_04.gr2")
		candidates.append(folder + "general/combo_01.gr2")
	elif motion_key.begins_with("emotion_"):
		var emo: String = motion_key.substr(8)
		var emo_map: Dictionary = {
			"clap": ["action/clap.gr2", "action/cheer1.gr2"],
			"dance": ["action/dance_1.gr2", "action/dance_2.gr2", "action/dance_3.gr2"],
			"dance1": ["action/dance_1.gr2"],
			"dance2": ["action/dance_2.gr2"],
			"dance3": ["action/dance_3.gr2"],
			"cheer": ["action/cheer1.gr2", "action/cheer2.gr2"],
			"bow": ["action/congratulation.gr2", "action/french_kiss_with_warrior.gr2"],
			"pushup": ["action/pushup.gr2", "action/exercise.gr2"],
		}
		var emo_list: Array = emo_map.get(emo, ["action/clap.gr2"])
		for ef_v in emo_list:
			candidates.append(folder + str(ef_v))
		candidates.append(folder + "general/wait.gr2")
	else:
		var prefixes: Array[String] = []
		if is_mounted:
			if wfolder != "general":
				prefixes.append(folder + "horse_" + wfolder + "/")
			prefixes.append(folder + "horse/")
		if wfolder != "general":
			prefixes.append(folder + wfolder + "/")
		prefixes.append(folder + "general/")
		if wfolder != "onehand_sword":
			prefixes.append(folder + "onehand_sword/")

		var filenames: Array[String] = []
		match motion_key:
			"wait":
				filenames = ["wait.gr2", "wait_1.gr2", "wait1.gr2"]
			"walk":
				filenames = ["walk.gr2", "run.gr2"]
			"run":
				filenames = ["run.gr2", "walk.gr2"]
			"attack", "attack_1":
				filenames = ["combo_01.gr2", "attack.gr2", "normal_attack.gr2"]
			"attack_2":
				filenames = ["combo_02.gr2", "combo_01.gr2"]
			"attack_3":
				filenames = ["combo_03.gr2", "combo_01.gr2"]
			"attack_4":
				filenames = ["combo_04.gr2", "combo_03.gr2", "combo_01.gr2"]
			"damage":
				filenames = ["damage.gr2", "front_damage.gr2", "damage_1.gr2"]
			"dead":
				filenames = ["dead.gr2", "front_dead.gr2"]
			_:
				filenames = ["wait.gr2"]

		for pref in prefixes:
			for fn in filenames:
				candidates.append(pref + fn)

	var found: String = _first_existing(candidates)
	_motion_cache[cache_key] = found
	return found


func resolve_mob_data(vnum: int) -> Dictionary:
	if _mob_cache.has(vnum):
		return _mob_cache[vnum]

	var paths: Dictionary = MobDB.resolve_mob_model_paths(vnum) if MobDB else {}
	if paths.is_empty():
		_mob_cache[vnum] = {}
		return {}

	var dir_path: String = str(paths.get("dir", ""))
	var msm_path: String = str(paths.get("msm", ""))
	var model_path: String = str(paths.get("gr2", ""))
	var skins: Dictionary = {}
	var body_spheres: Array = []
	var defending_spheres: Array = []

	if not msm_path.is_empty():
		var msm_parsed: Dictionary = _parse_msm_file(msm_path, dir_path)
		var base_m: String = str(msm_parsed.get("base_model", ""))
		if not base_m.is_empty() and VFS.file_exists(base_m):
			model_path = base_m
		var shapes: Dictionary = msm_parsed.get("shapes", {})
		if shapes.has(0):
			var s0: Dictionary = shapes[0]
			var sm: String = str(s0.get("model", ""))
			if not sm.is_empty() and VFS.file_exists(sm):
				model_path = sm
			skins = s0.get("skins", {})
		body_spheres = msm_parsed.get("body_spheres", [])
		defending_spheres = msm_parsed.get("defending_spheres", [])

	var mob_mots: Dictionary = _resolve_mob_motions_and_msas(dir_path)
	var result: Dictionary = {
		"dir": dir_path,
		"msm": msm_path,
		"model_path": model_path,
		"skins": skins,
		"body_spheres": body_spheres,
		"defending_spheres": defending_spheres,
		"motions": mob_mots.get("motions", {}),
		"motion_msas": mob_mots.get("motion_msas", {}),
	}
	_mob_cache[vnum] = result
	return result


# GameLib/ActorInstanceAttach.cpp:336 CRaceData::GetAttachingDataPointer (BODY=1, DEFENDING=3)
func resolve_attaching_collision_spheres(race_vnum: int) -> Dictionary:
	if race_vnum >= 0 and race_vnum < 8:
		var msm: Dictionary = get_pc_msm_data(race_vnum)
		return {
			"body": msm.get("body_spheres", []),
			"defending": msm.get("defending_spheres", []),
		}
	var md: Dictionary = resolve_mob_data(race_vnum)
	return {
		"body": md.get("body_spheres", []),
		"defending": md.get("defending_spheres", []),
	}

func resolve_mob_motion_path(vnum: int, motion_key: String) -> String:
	var data: Dictionary = resolve_mob_data(vnum)
	if data.is_empty():
		return ""
	var motions: Dictionary = data.get("motions", {})
	if motions.has(motion_key):
		return str(motions[motion_key])
	if motion_key.begins_with("attack") and motions.has("attack"):
		return str(motions["attack"])
	if motion_key == "walk" and motions.has("run"):
		return str(motions["run"])
	if motion_key == "run" and motions.has("walk"):
		return str(motions["walk"])
	return str(motions.get("wait", ""))


func resolve_horse_model_path(mount_vnum: int) -> String:
	if mount_vnum > 0:
		var md: Dictionary = resolve_mob_data(mount_vnum)
		var mp: String = str(md.get("model_path", ""))
		if not mp.is_empty() and VFS.file_exists(mp):
			return mp
	var fallbacks: Array[String] = [
		"d:/ymir work/npc/horse/horse.gr2",
		"d:/ymir work/npc/horse2/horse2.gr2",
		"d:/ymir work/npc/horse_normal/horse_normal.gr2",
		"d:/ymir work/npc_mount/horse/horse.gr2",
	]
	return _first_existing(fallbacks)


# ==============================================================================
# Internal .msm & motlist.txt Parsers
# ==============================================================================

func _parse_msm_file(msm_path: String, fallback_folder: String) -> Dictionary:
	var loader: TextFileLoader = TextFileLoader.load_from_vfs(msm_path)
	if loader == null:
		return {}

	var base_model: String = _resolve_path(loader.root.get_string("basemodelfilename", ""), fallback_folder)
	var shapes: Dictionary = {}
	var hairs: Dictionary = {}

	var shape_grp: TextFileLoader.GroupNode = loader.root.get_child("shapedata")
	if shape_grp != null:
		var shape_path: String = _norm_dir(shape_grp.get_string("pathname", fallback_folder))
		var cur_shape_dir: String = shape_path
		for c in shape_grp.children:
			var special: String = c.get_string("specialpath", "")
			if not special.is_empty():
				cur_shape_dir = _norm_dir(special)
			var idx: int = c.get_int("shapeindex", -1)
			if idx < 0:
				continue
			var model_raw: String = c.get_string("model", "")
			var model_full: String = _resolve_path(model_raw, cur_shape_dir) if not model_raw.is_empty() else base_model
			var skins: Dictionary = _extract_skin_overrides(c, cur_shape_dir)
			shapes[idx] = {
				"model": model_full,
				"skins": skins,
			}

	var hair_grp: TextFileLoader.GroupNode = loader.root.get_child("hairdata")
	if hair_grp != null:
		var hair_path: String = _norm_dir(hair_grp.get_string("pathname", fallback_folder))
		var cur_hair_dir: String = hair_path
		for c in hair_grp.children:
			var special: String = c.get_string("specialpath", "")
			if not special.is_empty():
				cur_hair_dir = _norm_dir(special)
			var idx: int = c.get_int("hairindex", -1)
			if idx < 0:
				continue
			var model_raw: String = c.get_string("model", "")
			var model_full: String = _resolve_path(model_raw, cur_hair_dir) if not model_raw.is_empty() else ""
			var skins: Dictionary = _extract_skin_overrides(c, cur_hair_dir)
			hairs[idx] = {
				"model": model_full,
				"skins": skins,
			}
	# GameLib/RaceDataFile.cpp + GameType.h:105-111 AttachingData (COLLISION_TYPE_BODY=1, DEFENDING=3)
	var body_spheres: Array = []
	var defending_spheres: Array = []
	var att_grp: TextFileLoader.GroupNode = loader.root.get_child("attachingdata")
	if att_grp != null:
		for ac in att_grp.children:
			if ac.get_int("attachingdatatype", 0) != 1:
				continue
			var ctype: int = ac.get_int("collisiontype", 0)
			if ctype != 1 and ctype != 3:
				continue
			var is_att: bool = ac.get_int("isattaching", 0) != 0
			var bone_name: String = ac.get_string("attachingbonename", "")
			for sc in ac.children:
				if not sc.name.begins_with("spheredata"):
					continue
				var r: float = sc.get_float("radius", 0.0)
				if r <= 0.0:
					continue
				var entry: Dictionary = {
					"radius": r,
					"position": sc.get_vec3("position", Vector3.ZERO),
					"is_attaching": is_att,
					"bone_name": bone_name,
				}
				if ctype == 1:
					body_spheres.append(entry)
				elif ctype == 3:
					defending_spheres.append(entry)
	return {
		"base_model": base_model,
		"shapes": shapes,
		"hairs": hairs,
		"body_spheres": body_spheres,
		"defending_spheres": defending_spheres,
	}

func _extract_skin_overrides(node: TextFileLoader.GroupNode, base_dir: String) -> Dictionary:
	var skins: Dictionary = {}
	var pairs: Array[Array] = [
		["sourceskin", "targetskin"],
		["sourceskin2", "targetskin2"],
		["sourceskin3", "targetskin3"],
	]
	for pair in pairs:
		var src: String = node.get_string(str(pair[0]), "").replace("\\", "/")
		var dst: String = node.get_string(str(pair[1]), "").replace("\\", "/")
		if not src.is_empty() and not dst.is_empty():
			var src_base: String = src.get_file().to_lower()
			var dst_full: String = _resolve_path(dst, base_dir)
			skins[src_base] = dst_full
	return skins


func _resolve_mob_motions(dir_path: String) -> Dictionary:
	return _resolve_mob_motions_and_msas(dir_path).get("motions", {})


func _resolve_mob_motions_and_msas(dir_path: String) -> Dictionary:
	var motions: Dictionary = {}
	var motion_msas: Dictionary = {}
	if dir_path.is_empty():
		return {"motions": motions, "motion_msas": motion_msas}

	# 1) Parse motlist.txt if present inside mob folder (authentic Metin2 monster motion table)
	var motlist_path: String = dir_path + "motlist.txt"
	var mot_txt: String = VFS.read_text(motlist_path)
	if not mot_txt.is_empty():
		for raw_line in mot_txt.split("\n"):
			var toks: Array[String] = TextFileLoader.tokenize_line(raw_line)
			if toks.size() < 3:
				continue
			var key_name: String = toks[1].to_lower()
			var msa_or_gr2: String = toks[2].replace("\\", "/")
			var full_entry: String = dir_path + msa_or_gr2
			var is_msa: bool = full_entry.to_lower().ends_with(".msa") and VFS.file_exists(full_entry)
			var gr2_candidate: String = _resolve_msa_or_gr2(full_entry, dir_path)
			if gr2_candidate.is_empty() and not is_msa:
				continue
			var mapped_key: String = ""
			if key_name == "wait" or key_name == "wait1":
				mapped_key = "wait"
			elif key_name == "walk":
				mapped_key = "walk"
			elif key_name == "run":
				mapped_key = "run"
			elif key_name == "normal_attack" or key_name == "normal_attack1":
				mapped_key = "attack"
			elif key_name == "normal_attack2":
				mapped_key = "attack_2"
			elif key_name == "special" or key_name == "special1":
				mapped_key = "special_1"
			elif key_name == "special2":
				mapped_key = "special_2"
			elif key_name == "front_damage" or key_name == "damage":
				mapped_key = "damage"
			elif key_name == "front_dead" or key_name == "dead":
				mapped_key = "dead"
			if not mapped_key.is_empty():
				if not gr2_candidate.is_empty() and not motions.has(mapped_key):
					motions[mapped_key] = gr2_candidate
				if is_msa and not motion_msas.has(mapped_key):
					motion_msas[mapped_key] = full_entry
				if mapped_key == "attack_2" and not motions.has("attack") and not gr2_candidate.is_empty():
					motions["attack"] = gr2_candidate
				if mapped_key == "attack_2" and is_msa and not motion_msas.has("attack"):
					motion_msas["attack"] = full_entry

	# 2) Direct .msa probing for any remaining motion slots
	var msa_probes: Dictionary = {
		"wait":      ["00.msa", "wait.msa", "wait1.msa"],
		"walk":      ["02.msa", "walk.msa", "03.msa"],
		"run":       ["03.msa", "run.msa", "02.msa"],
		"attack":    ["20.msa", "20_1.msa", "normal_attack.msa", "normal_attack1.msa", "attack.msa", "attack1.msa"],
		"attack_2":  ["20_1.msa", "21.msa", "normal_attack2.msa", "attack2.msa"],
		"special_1": ["24.msa", "special.msa", "special1.msa"],
		"special_2": ["25.msa", "special2.msa"],
		"damage":    ["30.msa", "front_damage.msa", "damage.msa", "34.msa"],
		"dead":      ["31.msa", "front_dead.msa", "dead.msa", "37.msa"],
	}
	for mkey_v in msa_probes.keys():
		var mkey: String = str(mkey_v)
		if motion_msas.has(mkey):
			continue
		var msa_fnames: Array = msa_probes[mkey]
		for fn_v in msa_fnames:
			var fp: String = dir_path + str(fn_v)
			if VFS.file_exists(fp):
				motion_msas[mkey] = fp
				if not motions.has(mkey):
					var gr2_c: String = _resolve_msa_or_gr2(fp, dir_path)
					if not gr2_c.is_empty():
						motions[mkey] = gr2_c
				break

	# 3) Direct .gr2 filename probing for any remaining motion slots
	var probes: Dictionary = {
		"wait":   ["wait.gr2", "00.gr2", "wait1.gr2", "wait_1.gr2", "stand.gr2"],
		"walk":   ["walk.gr2", "02.gr2", "03.gr2", "run.gr2"],
		"run":    ["run.gr2", "03.gr2", "walk.gr2"],
		"attack": ["normal_attack.gr2", "normal_attack1.gr2", "20.gr2", "attack.gr2", "attack1.gr2"],
		"damage": ["front_damage.gr2", "damage.gr2", "30.gr2", "back_damage.gr2"],
		"dead":   ["front_dead.gr2", "dead.gr2", "31.gr2", "back_dead.gr2"],
	}
	for mkey_v in probes.keys():
		var mkey: String = str(mkey_v)
		if motions.has(mkey):
			continue
		var fnames: Array = probes[mkey]
		for fn_v in fnames:
			var fp: String = dir_path + str(fn_v)
			if VFS.file_exists(fp):
				motions[mkey] = fp
				break
	return {"motions": motions, "motion_msas": motion_msas}

func _resolve_msa_or_gr2(path: String, dir_path: String) -> String:
	var low: String = path.to_lower()
	if low.ends_with(".gr2"):
		return path if VFS.file_exists(path) else ""
	if low.ends_with(".msa"):
		var loader: TextFileLoader = TextFileLoader.load_from_vfs(path)
		if loader != null:
			var mf: String = loader.root.get_string("motionfilename", "")
			if not mf.is_empty():
				var full: String = _resolve_path(mf, dir_path)
				if VFS.file_exists(full):
					return full
		var alt: String = path.get_basename() + ".gr2"
		if VFS.file_exists(alt):
			return alt
	return ""


static func _norm_dir(p: String) -> String:
	var s: String = p.strip_edges().replace("\\", "/").to_lower()
	if not s.is_empty() and not s.ends_with("/"):
		s += "/"
	return s


static func _resolve_path(p: String, base_dir: String) -> String:
	var s: String = p.strip_edges().replace("\\", "/")
	if s.is_empty():
		return ""
	if s.to_lower().begins_with("d:/") or s.to_lower().begins_with("ymir work/"):
		return s.to_lower()
	return _norm_dir(base_dir) + s.to_lower()


static func _first_existing(candidates: Array[String]) -> String:
	for c in candidates:
		if VFS.file_exists(c):
			return c
	return ""
