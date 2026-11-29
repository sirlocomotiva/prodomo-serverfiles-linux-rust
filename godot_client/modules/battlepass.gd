## Port of the "battlepass" module (source/UserInterface/PythonBattlePass.cpp:338, ENABLE_BATTLE_PASS).
class_name battlepass
extends battlepass_constants


# PythonBattlePass.cpp:254 battlepassGetMissionInfo
static func GetMissionInfo(vnum: int) -> Array:
	var mission: Variant = CPythonBattlePass.Instance().GetBattlePassMap(vnum)
	if mission == null:
		return [0, 0, "None"]
	var m: Dictionary = mission
	return [int(m["maxProgress"]), int(m["pointsReward"]), str(m["name"])]


# PythonBattlePass.cpp:267 battlepassGetMissions
static func GetMissions() -> Array:
	var bp_list: Array = CPythonBattlePass.Instance().GetPlayerBattlePass()
	var result: Array = []
	for entry in bp_list:
		var e: Dictionary = entry
		result.append({
			"id": int(e["missionID"]),
			"type": int(e["type"]),
		})
	return result


# PythonBattlePass.cpp:303 battlepassRewardsFree
static func GetRewardsFree() -> Array:
	var settings: Dictionary = CPythonBattlePass.Instance().GetBattlePassSettings()
	var rewards: Array = settings.get("rewardsFree", [])
	var result: Array = []
	for pair in rewards:
		var p: Array = pair
		result.append({"vnum": int(p[0]), "count": int(p[1])})
	return result


# PythonBattlePass.cpp:321 battlepassRewardsPremium
static func GetRewardsPremium() -> Array:
	var settings: Dictionary = CPythonBattlePass.Instance().GetBattlePassSettings()
	var rewards: Array = settings.get("rewardsPremium", [])
	var result: Array = []
	for pair in rewards:
		var p: Array = pair
		result.append({"vnum": int(p[0]), "count": int(p[1])})
	return result


# PythonBattlePass.cpp:285 battlepassGetMissionProgress
static func GetMissionProgress(vnum: int) -> Array:
	var bp_list: Array = CPythonBattlePass.Instance().GetPlayerBattlePass()
	for entry in bp_list:
		var e: Dictionary = entry
		if int(e["missionID"]) == vnum:
			return [int(e["progress"]), int(e["endTime"]), int(e["type"])]
	return [0, 0, 0]


# PythonBattlePass.cpp:244 battlepassGetPlayerInfo
static func GetPlayerInfo(_vnum: int = 0) -> Array:
	var pair: Array = CPythonBattlePass.Instance().GetPointsAndPremium()
	return [int(pair[0]), 1 if bool(pair[1]) else 0]
