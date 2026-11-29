# Port of CPythonBattlePass (client/source/UserInterface/PythonBattlePass.h/.cpp, ENABLE_BATTLE_PASS)
class_name CPythonBattlePass
extends RefCounted

# EBattlePassMissionTypes
const MISSION_TYPE_KILL := 0
const MISSION_TYPE_SELL := 1
const MISSION_TYPE_ITEM_DESTROY := 2
const MISSION_TYPE_ITEM_DROP := 3
const MISSION_TYPE_CRAFT := 4
const MISSION_TYPE_CHEST_OPEN := 5
const MISSION_TYPE_USE_ITEM := 6
const MISSION_TYPE_FINISH_DUNGEON := 7
const MISSION_TYPE_POLYMORPH := 8
const MISSION_TYPE_MESSAGES := 9
const MISSION_TYPE_PLAYTIME := 10

const MISSION_TYPE_SPECIFIC := 0
const MISSION_TYPE_GLOBAL := 1

const MISSION_TIME_DAILY := 0
const MISSION_TIME_WEEKLY := 1

static var _instance: CPythonBattlePass

# Dictionary<int, Dictionary>
var missionMap: Dictionary = {}
var battlePassSettings: Dictionary = {
	"maxDailyMissions": 0,
	"maxWeeklyMissions": 0,
	"endTime": 0,
	"rewardsFree": [],
	"rewardsPremium": [],
}
# Array<Dictionary {missionID, progress, endTime, type}>
var playerBattlePass: Array = []
var points: int = 0
var isPremium: bool = false


static func Instance() -> CPythonBattlePass:
	if _instance == null:
		_instance = CPythonBattlePass.new()
	return _instance


# PythonBattlePass.cpp:20 getMissionType
static func _get_mission_type(mission_type_str: String) -> int:
	match mission_type_str:
		"KILL": return MISSION_TYPE_KILL
		"SELL": return MISSION_TYPE_SELL
		"DESTROY": return MISSION_TYPE_ITEM_DESTROY
		"DROP": return MISSION_TYPE_ITEM_DROP
		"CRAFT": return MISSION_TYPE_CRAFT
		"CHEST_OPEN": return MISSION_TYPE_CHEST_OPEN
		"USE_ITEM": return MISSION_TYPE_USE_ITEM
		"FINISH_DUNGEON": return MISSION_TYPE_FINISH_DUNGEON
		"POLYMORPH": return MISSION_TYPE_POLYMORPH
		"MESSAGES": return MISSION_TYPE_MESSAGES
		"PLAYTIME": return MISSION_TYPE_PLAYTIME
	return MISSION_TYPE_KILL


# PythonBattlePass.cpp:43 getMissionTypeSpecific
static func _get_mission_type_specific(s: String) -> int:
	if s == "GLOBAL":
		return MISSION_TYPE_GLOBAL
	return MISSION_TYPE_SPECIFIC


# PythonBattlePass.cpp:54 getMissionTime
static func _get_mission_time(s: String) -> int:
	if s == "WEEKLY":
		return MISSION_TIME_WEEKLY
	return MISSION_TIME_DAILY


# PythonBattlePass.cpp:65 CPythonBattlePass::CPythonBattlePass
func _init() -> void:
	missionMap.clear()
	playerBattlePass.clear()


# PythonBattlePass.cpp:77 CPythonBattlePass::Initialize
func Initialize(filename: String) -> bool:
	var vfs: Object = null
	var loop: MainLoop = Engine.get_main_loop()
	if loop is SceneTree:
		vfs = (loop as SceneTree).root.get_node_or_null("VFS")
	if vfs == null or not vfs.file_exists(filename):
		return false
	var bytes: PackedByteArray = vfs.read_bytes(filename)
	return InitializeFromJson(bytes.get_string_from_utf8())


# Helper for loading battle pass JSON directly (used by Initialize and tests)
func InitializeFromJson(json_text: String) -> bool:
	missionMap.clear()
	battlePassSettings = {
		"maxDailyMissions": 0,
		"maxWeeklyMissions": 0,
		"endTime": 0,
		"rewardsFree": [],
		"rewardsPremium": [],
	}
	var parsed: Variant = JSON.parse_string(json_text)
	if not (parsed is Dictionary):
		push_error("Invalid BattlePass JSON.")
		return false
	var doc: Dictionary = parsed
	if not doc.has("Settings") or not (doc["Settings"] is Dictionary):
		push_error("Missing or invalid 'Settings' object in JSON.")
		return false
	var settings: Dictionary = doc["Settings"]
	if not settings.has("maxDailyMissions") or not settings.has("maxWeeklyMissions") or not settings.has("endTime"):
		push_error("Missing required Settings fields in JSON.")
		return false
	battlePassSettings["maxDailyMissions"] = int(settings["maxDailyMissions"])
	battlePassSettings["maxWeeklyMissions"] = int(settings["maxWeeklyMissions"])
	battlePassSettings["endTime"] = int(settings["endTime"])

	if not settings.has("rewardsFree") or not (settings["rewardsFree"] is Array):
		push_error("Missing or invalid 'rewardsFree' array in JSON.")
		return false
	var free_list: Array = []
	for entry in settings["rewardsFree"]:
		if not (entry is Array) or entry.size() != 2:
			push_error("Invalid reward format in 'rewardsFree' array.")
			return false
		free_list.append([int(entry[0]), int(entry[1])])
	battlePassSettings["rewardsFree"] = free_list

	if not settings.has("rewardsPremium") or not (settings["rewardsPremium"] is Array):
		push_error("Missing or invalid 'rewardsPremium' array in JSON.")
		return false
	var prem_list: Array = []
	for entry in settings["rewardsPremium"]:
		if not (entry is Array) or entry.size() != 2:
			push_error("Invalid reward format in 'rewardsPremium' array.")
			return false
		prem_list.append([int(entry[0]), int(entry[1])])
	battlePassSettings["rewardsPremium"] = prem_list

	if not doc.has("missions") or not (doc["missions"] is Array):
		push_error("Missing or invalid 'missions' array in JSON.")
		return false
	var missions: Array = doc["missions"]
	for i in range(missions.size()):
		var m_var: Variant = missions[i]
		if not (m_var is Dictionary):
			continue
		var m: Dictionary = m_var
		if not (m.has("missionType") and m.has("missionSpecific") and m.has("maxProgress") and m.has("timeInfo") and m.has("points") and m.has("desc")):
			push_error("Missing required mission fields in JSON at index %d." % i)
			return false
		missionMap[i] = {
			"id": i,
			"missionType": _get_mission_type(str(m["missionType"])),
			"missionSpecific": _get_mission_type_specific(str(m["missionSpecific"])),
			"maxProgress": int(m["maxProgress"]),
			"timeInfo": _get_mission_time(str(m["timeInfo"])),
			"pointsReward": int(m["points"]),
			"name": str(m["desc"]),
		}
	return true


# PythonBattlePass.cpp:224 CPythonBattlePass::Destroy
func Destroy() -> void:
	missionMap.clear()
	playerBattlePass.clear()


# PythonBattlePass.cpp:230 CPythonBattlePass::GetBattlePassMap
func GetBattlePassMap(vnum: int) -> Variant:
	if not missionMap.has(vnum):
		return null
	return missionMap[vnum]


# PythonBattlePass.cpp:239 CPythonBattlePass::UpdateBattlePass
func UpdateBattlePass(info: Dictionary) -> void:
	playerBattlePass.append({
		"missionID": int(info.get("missionID", 0)),
		"progress": int(info.get("progress", 0)),
		"endTime": int(info.get("endTime", 0)),
		"type": int(info.get("type", 0)),
	})


# PythonBattlePass.h:15 CPythonBattlePass::ClearPlayerBattlePass
func ClearPlayerBattlePass() -> void:
	playerBattlePass.clear()


# PythonBattlePass.h:17 CPythonBattlePass::SetPoints
func SetPoints(p: int) -> void:
	points = p


# PythonBattlePass.h:18 CPythonBattlePass::SetPremium
func SetPremium(premium: bool) -> void:
	isPremium = premium


# PythonBattlePass.h:20 CPythonBattlePass::GetPlayerBattlePass
func GetPlayerBattlePass() -> Array:
	return playerBattlePass


# PythonBattlePass.h:21 CPythonBattlePass::GetBattlePassSettings
func GetBattlePassSettings() -> Dictionary:
	return battlePassSettings


# PythonBattlePass.h:23 CPythonBattlePass::GetPointsAndPremium
func GetPointsAndPremium() -> Array:
	return [points, isPremium]
