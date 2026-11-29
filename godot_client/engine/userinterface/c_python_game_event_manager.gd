## Port of InGameEventManager (client/source/UserInterface/PythonGameEventManager.h/.cpp).
class_name CPythonGameEventManager
extends RefCounted

enum EEventTypes {
	EVENT_TYPE_NONE = 0,
	EVENT_TYPE_EXPERIENCE = 1,
	EVENT_TYPE_ITEM_DROP = 2,
	EVENT_TYPE_BOSS = 3,
	EVENT_TYPE_METIN = 4,
	EVENT_TYPE_MINING = 5,
	EVENT_TYPE_GOLD_FROG = 6,
	EVENT_TYPE_MOONLIGHT = 7,
	EVENT_TYPE_HEXEGONAL_CHEST = 8,
	EVENT_TYPE_FISHING = 9,
	EVENT_TYPE_HIDE_AND_SEEK = 10,
	EVENT_TYPE_OX = 11,
	EVENT_TYPE_TANAKA = 12,
	EVENT_TYPE_SIEGE_WAR = 13,
	EVENT_TYPE_KINGDOM_WAR = 14,
	EVENT_MAX_NUM = 15,
}

const MONTH_MAX_NUM: int = 11
const DAY_MAX_NUM: int = 31
const REWARD_MAX_NUM: int = 3

class TEventTable extends RefCounted:
	var dwID: int = 0
	var bType: int = 0
	var startTime: int = 0
	var endTime: int = 0
	var iValue0: int = 0
	var iValue1: int = 0
	var bCompleted: bool = false

class TEventReward extends RefCounted:
	var dwVnum: int = 0
	var dwCount: int = 0

static var _instance: CPythonGameEventManager = null

var m_vec_EventData: Array = []
var m_map_Event: Dictionary = {}
var m_map_EventReward: Dictionary = {}
var m_mapEventName: Dictionary = {}
var m_bIsRequestEventDataed: bool = false
var _center_pos: Vector3 = Vector3.ZERO
var _event_handler: Variant = null


static func Instance() -> CPythonGameEventManager:
	if _instance == null:
		_instance = CPythonGameEventManager.new()
	return _instance


# PythonGameEventManager.cpp:5 InGameEventManager::InGameEventManager
func _init() -> void:
	m_bIsRequestEventDataed = false
	m_map_EventReward.clear()
	m_mapEventName.clear()
	BuildEventMap()
	BuildEventNameMap()


# PythonGameEventManagerModule.cpp:16 eventMgrUpdate
func SetCenterPosition(fx: float, fy: float, fz: float) -> void:
	_center_pos = Vector3(fx, fy, fz)


func Update() -> void:
	pass


func SetEventHandler(handler: Variant) -> void:
	_event_handler = handler


func Clear() -> void:
	m_vec_EventData.clear()
	BuildEventMap()
	m_map_EventReward.clear()
	m_bIsRequestEventDataed = false


# PythonGameEventManager.cpp:67 InGameEventManager::BuildEventMap
func BuildEventMap() -> void:
	m_map_Event.clear()
	for i in range(1, DAY_MAX_NUM + 1):
		m_map_Event[i] = []


# PythonGameEventManager.cpp:75 InGameEventManager::BuildEventNameMap
func BuildEventNameMap() -> void:
	m_mapEventName["EVENT_TYPE_NONE"] = EEventTypes.EVENT_TYPE_NONE
	m_mapEventName["EVENT_TYPE_EXPERIENCE"] = EEventTypes.EVENT_TYPE_EXPERIENCE
	m_mapEventName["EVENT_TYPE_ITEM_DROP"] = EEventTypes.EVENT_TYPE_ITEM_DROP
	m_mapEventName["EVENT_TYPE_BOSS"] = EEventTypes.EVENT_TYPE_BOSS
	m_mapEventName["EVENT_TYPE_METIN"] = EEventTypes.EVENT_TYPE_METIN
	m_mapEventName["EVENT_TYPE_MINING"] = EEventTypes.EVENT_TYPE_MINING
	m_mapEventName["EVENT_TYPE_GOLD_FROG"] = EEventTypes.EVENT_TYPE_GOLD_FROG
	m_mapEventName["EVENT_TYPE_MOONLIGHT"] = EEventTypes.EVENT_TYPE_MOONLIGHT
	m_mapEventName["EVENT_TYPE_HEXEGONAL_CHEST"] = EEventTypes.EVENT_TYPE_HEXEGONAL_CHEST
	m_mapEventName["EVENT_TYPE_FISHING"] = EEventTypes.EVENT_TYPE_FISHING
	m_mapEventName["EVENT_TYPE_HIDE_AND_SEEK"] = EEventTypes.EVENT_TYPE_HIDE_AND_SEEK
	m_mapEventName["EVENT_TYPE_OX"] = EEventTypes.EVENT_TYPE_OX
	m_mapEventName["EVENT_TYPE_TANAKA"] = EEventTypes.EVENT_TYPE_TANAKA
	m_mapEventName["EVENT_TYPE_SIEGE_WAR"] = EEventTypes.EVENT_TYPE_SIEGE_WAR
	m_mapEventName["EVENT_TYPE_KINGDOM_WAR"] = EEventTypes.EVENT_TYPE_KINGDOM_WAR


# PythonGameEventManager.cpp:92 InGameEventManager::AddEventData
func AddEventData(eventVec: Array) -> void:
	BuildEventMap()
	m_vec_EventData = eventVec.duplicate()
	for i in range(eventVec.size()):
		var eventTable: TEventTable = eventVec[i]
		var dt: Dictionary = Time.get_datetime_dict_from_unix_time(eventTable.startTime)
		var day: int = int(dt.get("day", 1))
		if day >= 1 and day <= DAY_MAX_NUM:
			var arr: Array = m_map_Event[day]
			arr.append(eventTable)


func AddEventReward(eventIdx: int, vnum: int, count: int) -> void:
	if not m_map_EventReward.has(eventIdx):
		m_map_EventReward[eventIdx] = []
	var r: TEventReward = TEventReward.new()
	r.dwVnum = vnum
	r.dwCount = count
	var arr: Array = m_map_EventReward[eventIdx]
	arr.append(r)


# PythonGameEventManager.cpp:106 InGameEventManager::GetEvent
func GetEvent(strEventName: String) -> int:
	if m_mapEventName.has(strEventName):
		return int(m_mapEventName[strEventName])
	return EEventTypes.EVENT_TYPE_NONE


# PythonGameEventManager.h:63 InGameEventManager::SetRequestEventData
func SetRequestEventData(isRequested: bool) -> void:
	m_bIsRequestEventDataed = isRequested


# PythonGameEventManager.h:64 InGameEventManager::GetRequestEventData
func GetRequestEventData() -> bool:
	return m_bIsRequestEventDataed


# PythonGameEventManager.cpp:114 InGameEventManager::GetDayEventCount
func GetDayEventCount(iDay: int) -> int:
	# Defect: C++ only checked `iDay > DAY_MAX_NUM`, missing `iDay < 1`.
	if iDay < 1 or iDay > DAY_MAX_NUM:
		return 0
	var arr: Array = m_map_Event.get(iDay, [])
	return arr.size()


# PythonGameEventManager.cpp:122 InGameEventManager::GetEventData
func GetEventData(eventIdx: int, iDay: int) -> TEventTable:
	var table: TEventTable = TEventTable.new()
	if iDay >= 1 and iDay <= DAY_MAX_NUM:
		var vec: Array = m_map_Event.get(iDay, [])
		if eventIdx >= 0 and eventIdx < vec.size():
			var t: TEventTable = vec[eventIdx]
			table.dwID = t.dwID
			table.bType = t.bType
			table.startTime = t.startTime
			table.endTime = t.endTime
			table.iValue0 = t.iValue0
			table.iValue1 = t.iValue1
			table.bCompleted = t.bCompleted
	return table


# PythonGameEventManager.cpp:135 InGameEventManager::GetEventRewardData
func GetEventRewardData(eventIdx: int, pos: int) -> TEventReward:
	var reward: TEventReward = TEventReward.new()
	if m_map_EventReward.has(eventIdx):
		var rewardVec: Array = m_map_EventReward[eventIdx]
		if pos >= 0 and pos < rewardVec.size():
			var src: TEventReward = rewardVec[pos]
			reward.dwVnum = src.dwVnum
			reward.dwCount = src.dwCount
	return reward
