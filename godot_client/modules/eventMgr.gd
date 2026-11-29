## Port of the "eventMgr" module (source/UserInterface/PythonGameEventManagerModule.cpp).
class_name eventMgr
extends eventMgr_constants


# PythonGameEventManagerModule.cpp:4 eventMgrUpdate
static func Update(fx: float, fy: float, fz: float) -> void:
	var mgr: CPythonGameEventManager = CPythonGameEventManager.Instance()
	mgr.SetCenterPosition(fx, fy, fz)
	mgr.Update()


# PythonGameEventManagerModule.cpp:23 eventMgrGetDayEventCount
static func GetDayEventCount(iDay: int) -> int:
	return CPythonGameEventManager.Instance().GetDayEventCount(iDay)


# PythonGameEventManagerModule.cpp:32 eventMgrGetEventData
static func GetEventData(iIndex: int, iDay: int) -> Array:
	var table: CPythonGameEventManager.TEventTable = CPythonGameEventManager.Instance().GetEventData(iIndex, iDay)
	return [
		table.dwID,
		table.bType,
		table.startTime,
		table.endTime,
		table.iValue0,
		table.iValue1,
		1 if table.bCompleted else 0,
	]


# PythonGameEventManagerModule.cpp:50 eventMgrSetRequestEventData
static func SetRequestEventData(bRequest: bool) -> void:
	CPythonGameEventManager.Instance().SetRequestEventData(bRequest)


# PythonGameEventManagerModule.cpp:61 eventMgrGetRequestEventData
static func GetRequestEventData() -> bool:
	return CPythonGameEventManager.Instance().GetRequestEventData()


# PythonGameEventManagerModule.cpp:66 eventMgrGetEventRewardData
static func GetEventRewardData(iIndex: int, iPos: int) -> Array:
	var reward: CPythonGameEventManager.TEventReward = CPythonGameEventManager.Instance().GetEventRewardData(iIndex, iPos)
	return [reward.dwVnum, reward.dwCount]
