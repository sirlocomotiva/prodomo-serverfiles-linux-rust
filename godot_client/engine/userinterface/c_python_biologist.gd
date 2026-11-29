# Port of CPythonBiologist (client/source/UserInterface/PythonBiologist.h/.cpp, ENABLE_BIOLOGIST_RENEWAL_SYSTEM)
class_name CPythonBiologist
extends RefCounted

const POINT_BIOLOGIST_ITEMS_TAKEN := 167

static var _instance: CPythonBiologist
static var _network_stream_override: Object = null
static var _player_override: Object = null

var bIsWindow: bool = false
var m_vBiologistElements: Dictionary = {}
var m_vBiologistRewardPoints: Dictionary = {}
var m_vBiologistTimes: int = 0


static func Instance() -> CPythonBiologist:
	if _instance == null:
		_instance = CPythonBiologist.new()
	return _instance


static func _get_network_stream() -> Object:
	if _network_stream_override != null:
		return _network_stream_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_network_stream.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


static func _get_player() -> Object:
	if _player_override != null:
		return _player_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_player.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


# PythonBiologist.cpp:5 CPythonBiologist::CPythonBiologist
func _init() -> void:
	Clear()
	bIsWindow = false


# PythonBiologist.cpp:17 CPythonBiologist::Clear
func Clear() -> void:
	m_vBiologistElements = {
		"szTitle": "",
		"dwLevelLimit": 0,
		"dwItemReq": 0,
		"dwItemReqCount": 0,
		"dwItemIncreaseRate": 0,
		"dwItemForgetTime": 0,
	}
	m_vBiologistRewardPoints = {
		"dwRewardBonusVnum": [0, 0, 0],
		"dwRewardBonusValue": [0, 0, 0],
	}
	m_vBiologistTimes = 0


# PythonBiologist.h:13 CPythonBiologist::SetWindowState
func SetWindowState(bState: bool) -> void:
	bIsWindow = bState


# PythonBiologist.h:14 CPythonBiologist::IsWindowShow
func IsWindowShow() -> bool:
	return bIsWindow


# PythonBiologist.cpp:24 CPythonBiologist::SetElements
func SetElements(szTitle: String, dwLevelLimit: int, dwItemReq: int, dwItemReqCount: int, dwItemIncreaseRate: int, dwItemForgetTime: int) -> void:
	m_vBiologistElements = {
		"szTitle": szTitle,
		"dwLevelLimit": dwLevelLimit,
		"dwItemReq": dwItemReq,
		"dwItemReqCount": dwItemReqCount,
		"dwItemIncreaseRate": dwItemIncreaseRate,
		"dwItemForgetTime": dwItemForgetTime,
	}


# PythonBiologist.cpp:35 CPythonBiologist::GetElements
func GetElements() -> Array:
	return [
		str(m_vBiologistElements["szTitle"]),
		int(m_vBiologistElements["dwLevelLimit"]),
		int(m_vBiologistElements["dwItemReq"]),
		int(m_vBiologistElements["dwItemReqCount"]),
		int(m_vBiologistElements["dwItemIncreaseRate"]),
		int(m_vBiologistElements["dwItemForgetTime"]),
	]


# PythonBiologist.cpp:45 CPythonBiologist::SetRewardPoints
func SetRewardPoints(v0: int, v1: int, v2: int, val0: int, val1: int, val2: int) -> void:
	m_vBiologistRewardPoints = {
		"dwRewardBonusVnum": [v0, v1, v2],
		"dwRewardBonusValue": [val0, val1, val2],
	}


# PythonBiologist.cpp:56 CPythonBiologist::GetRewardPoints
func GetRewardPoints() -> Array:
	var vnums: Array = m_vBiologistRewardPoints["dwRewardBonusVnum"]
	var vals: Array = m_vBiologistRewardPoints["dwRewardBonusValue"]
	return [
		int(vnums[0]), int(vnums[1]), int(vnums[2]),
		int(vals[0]), int(vals[1]), int(vals[2]),
	]


# PythonBiologist.cpp:66 CPythonBiologist::SetTime
func SetTime(iTime: int) -> void:
	m_vBiologistTimes = iTime


# PythonBiologist.cpp:72 CPythonBiologist::GetTime
func GetTime() -> int:
	return m_vBiologistTimes
