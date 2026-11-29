## Port of CPythonLoading (client/source/UserInterface/PythonLoading.cpp & PythonLoading.hpp).
class_name CPythonLoading
extends RefCounted

const JOB_WARRIOR := 0
const JOB_ASSASSIN := 1
const JOB_SURA := 2
const JOB_SHAMAN := 3
const JOB_MAX_NUM := 4

const SKILL_INDEX_LANGUAGE1 := 126

static var _instance: CPythonLoading = null

# PythonLoading.hpp:548 g_vMapPlayerSkillIndex
const PLAYER_SKILL_INDEX := {
	0: {
		1: [1, 2, 3, 4, 5, 6, 0, 0, 137, 0, 138, 0, 139, 0],
		2: [16, 17, 18, 19, 20, 21, 0, 0, 137, 0, 138, 0, 139, 0],
	},
	1: {
		1: [31, 32, 33, 34, 35, 36, 0, 0, 137, 0, 138, 0, 139, 0, 140],
		2: [46, 47, 48, 49, 50, 51, 0, 0, 137, 0, 138, 0, 139, 0, 140],
	},
	2: {
		1: [61, 62, 63, 64, 65, 66, 0, 0, 137, 0, 138, 0, 139, 0],
		2: [76, 77, 78, 79, 80, 81, 0, 0, 137, 0, 138, 0, 139, 0],
	},
	3: {
		1: [91, 92, 93, 94, 95, 96, 0, 0, 137, 0, 138, 0, 139, 0],
		2: [106, 107, 108, 109, 110, 111, 0, 0, 137, 0, 138, 0, 139, 0],
	},
}

# PythonLoading.hpp:570 g_vSupportSkillIndex
const SUPPORT_SKILL_INDEX: Array[int] = [122, 123, 121, 124, 164, 129, 0, 0, 130, 131, 165, 166]

# PythonLoading.hpp:576 g_vMapGuildSkillIndex
const GUILD_SKILL_INDEX := {
	"PASSIVE": [151],
	"ACTIVE": [152, 153, 154, 155, 156, 157],
}

# PythonLoading.hpp:583 g_vDungeonMapName
const DUNGEON_MAP_NAMES: Array[String] = [
	"metin2_map_spiderdungeon",
	"metin2_map_monkeydungeon",
	"metin2_map_monkeydungeon_02",
	"metin2_map_monkeydungeon_03",
	"metin2_map_deviltower1",
]

var _registered_skills: Dictionary = {} # slot_index -> skill_index
var _guild_building_list: Array = []


static func Instance() -> CPythonLoading:
	if _instance == null:
		_instance = CPythonLoading.new()
	return _instance


static func RaceToJob(bRace: int) -> int:
	# GameLib/RaceData.h RaceToJob: 0,4 -> WARRIOR(0); 1,5 -> ASSASSIN(1); 2,6 -> SURA(2); 3,7 -> SHAMAN(3)
	return bRace % 4


func _SetPlayerSkill(slot_index: int, skill_index: int) -> void:
	_registered_skills[slot_index] = skill_index
	var player_cls: Variant = load("res://engine/userinterface/c_python_player.gd")
	if player_cls != null and player_cls.has_method("Instance"):
		var inst: Variant = player_cls.call("Instance")
		if inst != null and inst.has_method("SetSkill"):
			inst.call("SetSkill", slot_index, skill_index)


# PythonLoading.cpp:1200 CPythonLoading::RegisterSkills
func RegisterSkills(c_bJob: int, c_bSkillGroupIndex: int, c_bEmpire: int) -> void:
	if c_bJob < 0 or c_bJob >= JOB_MAX_NUM:
		return

	# Player Skills
	if PLAYER_SKILL_INDEX.has(c_bJob):
		var job_map: Dictionary = PLAYER_SKILL_INDEX[c_bJob]
		if job_map.has(c_bSkillGroupIndex):
			var skill_vec: Array = job_map[c_bSkillGroupIndex]
			for nIndex in range(skill_vec.size()):
				if nIndex != 6 and nIndex != 7:
					_SetPlayerSkill(nIndex + 1, int(skill_vec[nIndex]))

	# Support Skills
	for nIndex in range(SUPPORT_SKILL_INDEX.size()):
		_SetPlayerSkill(nIndex + 100 + 1, SUPPORT_SKILL_INDEX[nIndex])

	# Language Skill
	if c_bEmpire != 0:
		var lang_skills: Array[int] = []
		for nIndex in range(3):
			if (nIndex + 1) != c_bEmpire:
				lang_skills.append(SKILL_INDEX_LANGUAGE1 + nIndex)
		for nIndex in range(lang_skills.size()):
			_SetPlayerSkill(107 + nIndex, lang_skills[nIndex])

	# Guild Skills
	var passive_vec: Array = GUILD_SKILL_INDEX["PASSIVE"]
	for nIndex in range(passive_vec.size()):
		_SetPlayerSkill(200 + nIndex, int(passive_vec[nIndex]))

	var active_vec: Array = GUILD_SKILL_INDEX["ACTIVE"]
	for nIndex in range(active_vec.size()):
		_SetPlayerSkill(210 + nIndex, int(active_vec[nIndex]))


func GetRegisteredSkills() -> Dictionary:
	return _registered_skills.duplicate()


# PythonLoading.cpp:1165 CPythonLoading::__RegisterDungeonMapName
func RegisterDungeonMapNames() -> void:
	var bg_cls: Variant = load("res://engine/userinterface/c_python_background.gd")
	if bg_cls != null and bg_cls.has_method("Instance"):
		var bg: Variant = bg_cls.call("Instance")
		if bg != null and bg.has_method("RegisterDungeonMapName"):
			for map_name in DUNGEON_MAP_NAMES:
				bg.call("RegisterDungeonMapName", map_name)


# PythonLoading.cpp:645 CPythonLoading::LoadGuildBuildingList
func LoadGuildBuildingList(c_szFileName: String) -> bool:
	_guild_building_list.clear()
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return false
	var vfs := tree.root.get_node_or_null("VFS")
	if vfs == null or not vfs.has_method("read_text"):
		return false
	var txt: String = str(vfs.call("read_text", c_szFileName))
	if txt.is_empty():
		return false
	for raw_line in txt.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty() or line.begins_with("#") or line.begins_with("//"):
			continue
		var cols := line.split("\t", false)
		if cols.size() >= 2:
			_guild_building_list.append(cols)
	return true
