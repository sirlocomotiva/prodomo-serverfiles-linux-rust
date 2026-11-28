extends Node
## Autoload SkillDB: Port of UserInterface/PythonSkill (SkillTable.txt + skilldesc/<lang>.txt).
## Defines all 4 playable classes x 2 doctrines (8 skill groups) + poly damage/cost formulas.

# Playable class job IDs (0=Warrior, 1=Assassin, 2=Sura, 3=Shaman)
# Skill groups: 1 & 2 per job
const CLASS_SKILLS: Dictionary = {
	# Job 0: Warrior — Group 1: Body (Aura), Group 2: Mental
	"0_1": [1, 2, 3, 4, 5, 6],
	"0_2": [16, 17, 18, 19, 20, 21],
	# Job 1: Assassin — Group 1: Blade (Dagger), Group 2: Archery (Bow)
	"1_1": [31, 32, 33, 34, 35, 36],
	"1_2": [46, 47, 48, 49, 50, 51],
	# Job 2: Sura — Group 1: Weaponry, Group 2: Black Magic
	"2_1": [61, 62, 63, 64, 65, 66],
	"2_2": [76, 77, 78, 79, 80, 81],
	# Job 3: Shaman — Group 1: Dragon, Group 2: Healing
	"3_1": [91, 92, 93, 94, 95, 96],
	"3_2": [106, 107, 108, 109, 110, 111],
}

const DOCTRINE_NAMES: Dictionary = {
	"0_1": "Body Force (Aura)", "0_2": "Mental Fight",
	"1_1": "Blade Fight", "1_2": "Archery",
	"2_1": "Weaponry", "2_2": "Black Magic",
	"3_1": "Dragon Force", "3_2": "Healing Force",
}

const FALLBACK_SKILL_NAMES: Dictionary = {
	1: "Three-Way Cut", 2: "Sword Spin", 3: "Berserk", 4: "Aura of the Sword", 5: "Dash", 6: "Life Force",
	16: "Spirit Strike", 17: "Bash", 18: "Stump", 19: "Strong Body", 20: "Sword Strike", 21: "Sword Orb",
	31: "Ambush", 32: "Fast Attack", 33: "Rolling Dagger", 34: "Stealth", 35: "Poisonous Cloud", 36: "Insidious Poison",
	46: "Repetitive Shot", 47: "Arrow Shower", 48: "Fire Arrow", 49: "Feather Walk", 50: "Poison Arrow", 51: "Spark",
	61: "Finger Strike", 62: "Dragon Swirl", 63: "Enchanted Blade", 64: "Fear", 65: "Enchanted Armour", 66: "Dispel",
	76: "Dark Strike", 77: "Flame Strike", 78: "Flame Spirit", 79: "Dark Protection", 80: "Spirit Strike", 81: "Dark Orb",
	91: "Flying Talisman", 92: "Shooting Dragon", 93: "Dragon's Roar", 94: "Blessing", 95: "Reflect", 96: "Dragon's Aid",
	106: "Lightning Throw", 107: "Summon Lightning", 108: "Lightning Claw", 109: "Cure", 110: "Swiftness", 111: "Attack Up",
}

const SKILL_ICON_NAMES: Dictionary = {
	1: "samyeon", 2: "palbang", 3: "jeongwi", 4: "geomgyeong", 5: "tanhwan", 6: "gihyeol",
	16: "gigongcham", 17: "gyeoksan", 18: "daejin", 19: "cheongeun", 20: "geompung", 21: "noegeom",
	31: "amseup", 32: "gungsin", 33: "charyun", 34: "eunhyeong", 35: "sangong", 36: "seomjeon",
	46: "yeonsa", 47: "gwangyeok", 48: "hwajo", 49: "gyeonggong", 50: "gigung", 51: "seomgwang",
	61: "swaeryeong", 62: "yonggwon", 63: "gwigeom", 64: "gongpo", 65: "jumagap", 66: "pabeop",
	76: "maryeong", 77: "hwayeom", 78: "muyeong", 79: "heuksin", 80: "tusok", 81: "mahwan",
	91: "bipabu", 92: "yongpa", 93: "paeryong", 94: "hosin", 95: "boho", 96: "gicheon",
	106: "noejeon", 107: "byeorak", 108: "pokroe", 109: "jeongeop", 110: "kwaesok", 111: "jeungryeok",
}

var skills: Dictionary = {} # vnum -> Dictionary


func _ready() -> void:
	if VFS.is_ready:
		reload()
	VFS.packs_initialized.connect(func(_n, _d): reload())


func reload() -> void:
	skills.clear()
	var txt: String = VFS.read_text("locale/common/skilltable.txt")
	if txt.is_empty():
		return
	for raw_line in txt.split("\n"):
		var line: String = raw_line.rstrip("\r\n")
		if line.is_empty() or line.begins_with("#") or line.begins_with("//"):
			continue
		var parts: PackedStringArray = line.split("\t")
		if parts.size() < 9:
			continue
		var vnum_str: String = parts[0].strip_edges()
		if not vnum_str.is_valid_int():
			continue
		var vnum: int = int(vnum_str)
		if vnum <= 0:
			continue
		if parts.size() >= 15:
			# Server-format 27+ column SkillTable.txt
			var flags_str: String = parts[14].strip_edges()
			var range_cm: float = 0.0
			if parts.size() > 26:
				var r_str: String = parts[26].strip_edges()
				if r_str.is_valid_float():
					range_cm = float(r_str)
			skills[vnum] = {
				"vnum": vnum,
				"point_on": parts[6].strip_edges() if parts.size() > 6 else "HP",
				"point_poly": parts[7].strip_edges() if parts.size() > 7 else "",
				"sp_cost_poly": parts[8].strip_edges() if parts.size() > 8 else "50",
				"duration_poly": parts[9].strip_edges() if parts.size() > 9 else "",
				"cooldown_poly": parts[11].strip_edges() if parts.size() > 11 else "12",
				"flags": flags_str,
				"is_attack": flags_str.contains("ATTACK"),
				"is_selfonly": flags_str.contains("SELFONLY"),
				"is_splash": flags_str.contains("SPLASH"),
				"is_toggle": flags_str.contains("TOGGLE"),
				"is_stun": flags_str.contains("STUN"),
				"range": range_cm * 0.01 if range_cm > 0.0 else 4.0,
			}
		else:
			# Standard 9-column client SkillTable.txt (PythonSkill.h ESkillTableTokenType)
			var range_cm: float = 0.0
			var r_str: String = parts[8].strip_edges()
			if r_str.is_valid_float():
				range_cm = float(r_str)
			var attrs_raw: String = ""
			if Locale != null:
				attrs_raw = str(Locale.get_skill_desc(vnum).get("attributes_raw", "")).to_upper()
			var is_atk: bool = attrs_raw.contains("ATTACK_SKILL") or attrs_raw.contains("MELEE_ATTACK") or attrs_raw.contains("CHARGE_ATTACK")
			var sp_poly: String = parts[4].strip_edges()
			var cd_poly: String = parts[7].strip_edges()
			skills[vnum] = {
				"vnum": vnum,
				"point_on": "HP",
				"point_poly": parts[3].strip_edges(),
				"sp_cost_poly": sp_poly if not sp_poly.is_empty() else "50",
				"duration_poly": parts[5].strip_edges(),
				"cooldown_poly": cd_poly if not cd_poly.is_empty() else "12",
				"flags": attrs_raw,
				"is_attack": is_atk,
				"is_selfonly": attrs_raw.contains("STANDING_SKILL") and not is_atk and not attrs_raw.contains("NEED_TARGET"),
				"is_splash": attrs_raw.contains("FAN_RANGE") or attrs_raw.contains("CIRCLE_RANGE"),
				"is_toggle": attrs_raw.contains("TOGGLE"),
				"is_stun": false,
				"range": range_cm * 0.01 if range_cm > 0.0 else 4.0,
			}
	print("[SkillDB] Loaded %d skills from SkillTable.txt" % skills.size())

func get_skill(vnum: int) -> Dictionary:
	return skills.get(vnum, {})


func get_skill_attributes(vnum: int) -> Array:
	if Locale == null:
		return []
	var sd: Dictionary = Locale.get_skill_desc(vnum)
	var attrs: Variant = sd.get("attributes", [])
	if attrs is Array:
		return attrs
	return []


func has_skill_attribute(vnum: int, attr: String) -> bool:
	var target: String = attr.strip_edges().to_upper()
	if target.is_empty():
		return false
	var attrs: Array = get_skill_attributes(vnum)
	for a in attrs:
		if str(a).to_upper() == target:
			return true
	return false


func is_charge_skill(vnum: int) -> bool:
	return has_skill_attribute(vnum, "CHARGE_ATTACK") or vnum in [5, 138]


func is_melee_skill(vnum: int) -> bool:
	return has_skill_attribute(vnum, "MELEE_ATTACK") or is_charge_skill(vnum)


func is_standing_skill(vnum: int) -> bool:
	var sk: Dictionary = get_skill(vnum)
	return has_skill_attribute(vnum, "STANDING_SKILL") or bool(sk.get("is_selfonly", false)) or bool(sk.get("is_toggle", false)) or vnum in [3, 4, 19, 34, 49, 63, 64, 65, 78, 79, 94, 95, 96, 109, 110, 111]


func is_shoot_skill(vnum: int) -> bool:
	return vnum in [20, 35, 46, 47, 48, 50, 51, 76, 77, 80, 81, 91, 92, 106, 107, 108]


func needs_target(vnum: int) -> bool:
	var sk: Dictionary = get_skill(vnum)
	return has_skill_attribute(vnum, "NEED_TARGET") or (bool(sk.get("is_attack", false)) and not is_standing_skill(vnum))


func get_target_range_m(vnum: int) -> float:
	if is_melee_skill(vnum) or is_charge_skill(vnum):
		return 1.70
	var sk: Dictionary = get_skill(vnum)
	var r: float = float(sk.get("range", 4.0))
	if r <= 0.0:
		r = 4.0
	if is_shoot_skill(vnum) and r < 6.0:
		r = maxf(r, 8.0)
	return r


func get_motion_index(vnum: int) -> int:
	if Locale != null:
		var sd: Dictionary = Locale.get_skill_desc(vnum)
		var idx: int = int(sd.get("motion_index", 0))
		if idx > 0:
			return idx
	return vnum


func get_skill_grade_from_level(level: int) -> int:
	return 4 if level >= 40 else (3 if level >= 30 else (2 if level >= 20 else 1))


func get_skill_name(vnum: int) -> String:
	var sd := Locale.get_skill_desc(vnum)
	if sd.has("name") and not str(sd["name"]).is_empty():
		return str(sd["name"])
	return FALLBACK_SKILL_NAMES.get(vnum, "Skill #%d" % vnum)


func get_skill_desc_text(vnum: int) -> String:
	var sd := Locale.get_skill_desc(vnum)
	return str(sd.get("desc", ""))


func get_skills_for_job(job: int, skill_group: int) -> Array:
	var key := "%d_%d" % [job, maxi(1, skill_group)]
	return CLASS_SKILLS.get(key, CLASS_SKILLS["0_1"])


func get_skill_icon(vnum: int, grade: int = 1) -> Texture2D:
	var base: String = SKILL_ICON_NAMES.get(vnum, "")
	if base.is_empty():
		return null
	var suffix := "_03.sub" if grade >= 3 else ("_02.sub" if grade == 2 else "_01.sub")
	var job_dirs := ["warrior", "assassin", "sura", "shaman"]
	var job_idx := clampi((vnum - 1) / 30, 0, 3)
	var path := "d:/ymir work/ui/skill/%s/%s%s" % [job_dirs[job_idx], base, suffix]
	var tex := AssetCache.load_texture(path, false, false)
	if tex == null:
		tex = AssetCache.load_texture("d:/ymir work/ui/skill/%s/%s_01.sub" % [job_dirs[job_idx], base], false, false)
	return tex


## Compute Metin2 skill power coefficient k from skill level (1..40: 1-19 normal, 20-29 M, 30-39 G, 40 P)
static func skill_level_to_k(level: int) -> float:
	if level <= 0:
		return 0.05
	if level <= 19:
		return 0.05 + float(level) * 0.025
	if level <= 29:
		return 0.55 + float(level - 19) * 0.025
	if level <= 39:
		return 0.85 + float(level - 29) * 0.03
	return 1.25


func compute_skill_sp_cost(vnum: int, level: int) -> int:
	var k := skill_level_to_k(level)
	return int(40.0 + 110.0 * k)


func compute_skill_cooldown(vnum: int) -> float:
	var sk := get_skill(vnum)
	var cd_str := str(sk.get("cooldown_poly", "10"))
	var cd := float(cd_str) if cd_str.is_valid_float() else 10.0
	return clampf(cd, 4.0, 60.0)


func compute_skill_damage(vnum: int, level: int, base_atk: float, st: int, dx: int, ht: int, iq: int) -> int:
	var k := skill_level_to_k(level)
	var dmg := (base_atk * 2.1 + float(st * 4 + dx * 2 + iq * 3 + ht) * (1.2 + k * 2.0)) * (0.85 + k * 0.75)
	return maxi(10, int(dmg))
