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

var _pc_msm_cache: Dictionary = {}    # race_id: int -> Dictionary
var _mob_cache: Dictionary = {}       # vnum: int -> Dictionary
var _motion_cache: Dictionary = {}    # cache_key: String -> String (resolved path)
var _skill_msa_cache: Dictionary = {} # "race_id:skill_vnum:grade" -> Dictionary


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


func resolve_pc_skill_motion_data(race_id: int, skill_vnum: int, skill_grade: int = 1) -> Dictionary:
	var rid: int = clampi(race_id, 0, 7)
	var grade: int = clampi(skill_grade, 1, 4)
	var cache_key: String = "%d:%d:%d" % [rid, skill_vnum, grade]
	if _skill_msa_cache.has(cache_key):
		return _skill_msa_cache[cache_key]

	var empty_effects: Array[Dictionary] = []
	var result: Dictionary = {
		"msa_path": "",
		"motion_file": "",
		"duration": 1.0,
		"accumulation": Vector3.ZERO,
		"hit_time": 0.22,
		"effects": empty_effects,
	}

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

	if msa_path.is_empty():
		# Fallback direct .gr2 probe when no .msa exists
		for sdir in search_dirs:
			var gr2_cand: String = "%s%s.gr2" % [sdir, stem]
			if VFS.file_exists(gr2_cand):
				result["motion_file"] = gr2_cand
				break
		_skill_msa_cache[cache_key] = result
		return result

	var loader: TextFileLoader = TextFileLoader.load_from_vfs(msa_path)
	if loader == null:
		_skill_msa_cache[cache_key] = result
		return result

	var msa_dir: String = _norm_dir(msa_path.get_base_dir())
	var mf_raw: String = loader.root.get_string("motionfilename", "")
	var motion_file: String = ""
	if not mf_raw.is_empty():
		var resolved_mf: String = _resolve_path(mf_raw, msa_dir)
		if VFS.file_exists(resolved_mf):
			motion_file = resolved_mf
		else:
			var local_mf: String = msa_dir + mf_raw.replace("\\", "/").get_file().to_lower()
			if VFS.file_exists(local_mf):
				motion_file = local_mf
	if motion_file.is_empty():
		for sdir in search_dirs:
			var fallback_gr2: String = "%s%s.gr2" % [sdir, stem]
			if VFS.file_exists(fallback_gr2):
				motion_file = fallback_gr2
				break

	var duration: float = loader.root.get_float("motionduration", 1.0)
	if duration <= 0.0:
		duration = 1.0

	var acc_m2: Vector3 = loader.root.get_vec3("accumulation", Vector3.ZERO)
	var accumulation: Vector3 = Vector3(acc_m2.x * 0.01, acc_m2.z * 0.01, -acc_m2.y * 0.01)

	var hit_time: float = -1.0
	var atk_grp: TextFileLoader.GroupNode = loader.root.get_child("attackingdata")
	if atk_grp != null:
		var hit0: TextFileLoader.GroupNode = atk_grp.get_child("hitdata00")
		if hit0 != null and hit0.props.has("attackingstarttime"):
			hit_time = hit0.get_float("attackingstarttime", -1.0)
		elif atk_grp.props.has("attackingstarttime"):
			hit_time = atk_grp.get_float("attackingstarttime", -1.0)
		else:
			for hc in atk_grp.children:
				if hc.props.has("attackingstarttime"):
					hit_time = hc.get_float("attackingstarttime", -1.0)
					break

	var effects: Array[Dictionary] = []
	var evt_grp: TextFileLoader.GroupNode = loader.root.get_child("motioneventdata")
	if evt_grp != null:
		for ev in evt_grp.children:
			var etype: int = ev.get_int("motioneventtype", 0)
			var st: float = ev.get_float("startingtime", 0.0)
			if etype == 4 and hit_time < 0.0:
				hit_time = st
			if etype == 1 or etype == 8 or etype == 10:
				var efile_raw: String = ev.get_string("effectfilename", "")
				if efile_raw.is_empty():
					continue
				var efile: String = _resolve_path(efile_raw, msa_dir)
				var att: bool = ev.get_bool("attachingenable", false)
				var bname: String = ev.get_string("attachingbonename", "")
				var fol: bool = ev.get_bool("followingenable", false)
				var epos_m2: Vector3 = ev.get_vec3("effectposition", Vector3.ZERO)
				var epos: Vector3 = Vector3(epos_m2.x * 0.01, epos_m2.z * 0.01, -epos_m2.y * 0.01)
				effects.append({
					"event_type": etype,
					"start_time": st,
					"attaching": att,
					"bone": bname,
					"following": fol,
					"effect_file": efile,
					"offset": epos,
				})

	if hit_time < 0.0:
		hit_time = 0.22

	result["msa_path"] = msa_path
	result["motion_file"] = motion_file
	result["duration"] = duration
	result["accumulation"] = accumulation
	result["hit_time"] = hit_time
	result["effects"] = effects
	_skill_msa_cache[cache_key] = result
	return result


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

	var motions: Dictionary = _resolve_mob_motions(dir_path)
	var result: Dictionary = {
		"dir": dir_path,
		"msm": msm_path,
		"model_path": model_path,
		"skins": skins,
		"motions": motions,
	}
	_mob_cache[vnum] = result
	return result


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
	return {
		"base_model": base_model,
		"shapes": shapes,
		"hairs": hairs,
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
	var motions: Dictionary = {}
	if dir_path.is_empty():
		return motions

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
			var gr2_candidate: String = _resolve_msa_or_gr2(dir_path + msa_or_gr2, dir_path)
			if gr2_candidate.is_empty():
				continue
			if (key_name == "wait" or key_name == "wait1") and not motions.has("wait"):
				motions["wait"] = gr2_candidate
			elif key_name == "walk" and not motions.has("walk"):
				motions["walk"] = gr2_candidate
			elif key_name == "run" and not motions.has("run"):
				motions["run"] = gr2_candidate
			elif (key_name == "normal_attack" or key_name == "normal_attack1") and not motions.has("attack"):
				motions["attack"] = gr2_candidate
			elif (key_name == "front_damage" or key_name == "damage") and not motions.has("damage"):
				motions["damage"] = gr2_candidate
			elif (key_name == "front_dead" or key_name == "dead") and not motions.has("dead"):
				motions["dead"] = gr2_candidate

	# 2) Direct .gr2 filename probing for any remaining motion slots
	var probes: Dictionary = {
		"wait":   ["wait.gr2", "00.gr2", "wait1.gr2", "wait_1.gr2", "stand.gr2"],
		"walk":   ["walk.gr2", "03.gr2", "run.gr2"],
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
	return motions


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
