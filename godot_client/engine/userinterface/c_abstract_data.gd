## Port of AbstractData (client/source/UserInterface/AbstractData.h/.cpp).
class_name CAbstractData
extends RefCounted

const JOB_WARRIOR: int = 0
const JOB_ASSASSIN: int = 1
const JOB_SURA: int = 2
const JOB_SHAMAN: int = 3

const SKILL_INDEXES: Dictionary = {
	JOB_WARRIOR: {
		1: [1, 2, 3, 4, 5, 0, 0, 0, 137, 0, 138, 0, 139, 0],
		2: [16, 17, 18, 19, 20, 0, 0, 0, 137, 0, 138, 0, 139, 0],
	},
	JOB_ASSASSIN: {
		1: [31, 32, 33, 34, 35, 0, 0, 0, 137, 0, 138, 0, 139, 0, 140],
		2: [46, 47, 48, 49, 50, 51, 0, 0, 137, 0, 138, 0, 139, 0, 140],
	},
	JOB_SURA: {
		1: [61, 62, 63, 64, 65, 66, 0, 0, 137, 0, 138, 0, 139, 0],
		2: [76, 77, 78, 79, 80, 81, 0, 0, 137, 0, 138, 0, 139, 0],
	},
	JOB_SHAMAN: {
		1: [91, 92, 93, 94, 95, 96, 0, 0, 137, 0, 138, 0, 139, 0],
		2: [106, 107, 108, 109, 110, 111, 0, 0, 137, 0, 138, 0, 139, 0],
	},
}

const SUPPORT_SKILL_INDEXES: Array = [122, 123, 121, 124, 125, 129, 130, 131, 0, 0, 0, 0]
const GUILD_PASSIVE_SKILLS: Array = [151]
const GUILD_ACTIVE_SKILLS: Array = [152, 153, 154, 155, 156, 157]

static var _instance: CAbstractData = null
static var _last_applied_skills: Dictionary = {}


static func Instance() -> CAbstractData:
	if _instance == null:
		_instance = CAbstractData.new()
	return _instance


static func RaceToJob(race: int) -> int:
	return race % 4


static func _set_player_skill(player_inst: Object, slot: int, skill_idx: int) -> void:
	_last_applied_skills[slot] = skill_idx
	if player_inst != null and player_inst.has_method("SetSkill"):
		player_inst.call("SetSkill", slot, skill_idx)


# AbstractData.cpp:1477 AbstractData::InitSkillData
static func InitSkillData(dwRace: int, skill_group: int, empire: int) -> void:
	var playerJob: int = RaceToJob(dwRace)
	_last_applied_skills.clear()

	var player_inst: Object = null
	var player_script: Variant = load("res://engine/userinterface/c_python_player.gd")
	if player_script != null and player_script.has_method("Instance"):
		player_inst = player_script.call("Instance")

	# Player Skills
	if SKILL_INDEXES.has(playerJob):
		var job_map: Dictionary = SKILL_INDEXES[playerJob]
		if job_map.has(skill_group):
			var playerSkills: Array = job_map[skill_group]
			for slot in range(playerSkills.size()):
				_set_player_skill(player_inst, slot + 1, int(playerSkills[slot]))

	# Support Skills
	for slot in range(SUPPORT_SKILL_INDEXES.size()):
		_set_player_skill(player_inst, slot + 101, int(SUPPORT_SKILL_INDEXES[slot]))

	# Language Skills
	if empire != 0:
		for i in range(3):
			if (i + 1) != empire:
				_set_player_skill(player_inst, 107 + i, 125 + i)

	# Passive Guild Skills
	for j in range(GUILD_PASSIVE_SKILLS.size()):
		_set_player_skill(player_inst, 200 + j, int(GUILD_PASSIVE_SKILLS[j]))

	# Active Guild Skills
	for k in range(GUILD_ACTIVE_SKILLS.size()):
		_set_player_skill(player_inst, 210 + k, int(GUILD_ACTIVE_SKILLS[k]))


static func GetLastAppliedSkills() -> Dictionary:
	return _last_applied_skills.duplicate()
