## Port of the "quest" module (source/UserInterface/PythonQuest.cpp).
class_name quest
extends quest_constants


# PythonQuest.cpp:187 questGetQuestCount
static func GetQuestCount() -> int:
	return CPythonQuest.Instance().GetQuestCount()


# PythonQuest.cpp:192 questGetQuestData (ENABLE_QUEST_RENEWAL)
static func GetQuestData(iIndex: int) -> Array:
	var pQuestInstance: CPythonQuest.SQuestInstance = CPythonQuest.Instance().GetQuestInstancePtr(iIndex)
	if pQuestInstance == null:
		push_error("quest.GetQuestData: Failed to find quest by index %d" % iIndex)
		return []

	var strIconFileName: String = ""
	if not pQuestInstance.strIconFileName.is_empty():
		strIconFileName = "d:/ymir work/ui/game/quest/questicon/" + pQuestInstance.strIconFileName
	else:
		strIconFileName = "season1/icon/scroll_open.tga"

	var pImage: Variant = strIconFileName
	if pQuestInstance.c_index == 99:
		pQuestInstance.c_index = 6

	return [
		pQuestInstance.dwIndex,
		pQuestInstance.strTitle,
		pQuestInstance.c_index,
		pImage,
		pQuestInstance.strCounterName,
		pQuestInstance.iCounterValue,
	]


# PythonQuest.cpp:235 questGetQuestIndex
static func GetQuestIndex(iIndex: int) -> int:
	var pQuestInstance: CPythonQuest.SQuestInstance = CPythonQuest.Instance().GetQuestInstancePtr(iIndex)
	if pQuestInstance == null:
		push_error("quest.GetQuestIndex: Failed to find quest by index %d" % iIndex)
		return 0
	return pQuestInstance.dwIndex


# PythonQuest.cpp:248 questGetQuestLastTime
static func GetQuestLastTime(iIndex: int) -> Array:
	var pQuestInstance: CPythonQuest.SQuestInstance = CPythonQuest.Instance().GetQuestInstancePtr(iIndex)
	if pQuestInstance == null:
		push_error("quest.GetQuestLastTime: Failed to find quest by index %d" % iIndex)
		return ["", 0]
	var iLastTime: int = 0
	if pQuestInstance.iClockValue >= 0:
		iLastTime = (pQuestInstance.iStartTime + pQuestInstance.iClockValue) - CPythonQuest._current_second()
	return [pQuestInstance.strClockName, iLastTime]


# PythonQuest.cpp:274 questClear
static func Clear() -> void:
	CPythonQuest.Instance().Clear()


# PythonQuest.cpp:281 questAdd (ENABLE_QUEST_RENEWAL)
static func Add(
	index: int,
	category: int,
	title: String,
	clockName: String,
	clockValue: int,
	counterName: String,
	counterValue: int,
	iconFilename: String
) -> void:
	var rkQuest: CPythonQuest = CPythonQuest.Instance()
	if rkQuest.IsQuest(index):
		push_error("quest.Add: Quest with index %d already exists" % index)
		return
	var inst: CPythonQuest.SQuestInstance = CPythonQuest.SQuestInstance.new()
	inst.dwIndex = index
	inst.c_index = category
	inst.strTitle = title
	inst.strClockName = clockName
	inst.iClockValue = clockValue
	inst.strCounterName = counterName
	inst.iCounterValue = counterValue
	inst.strIconFileName = iconFilename
	rkQuest.RegisterQuestInstance(inst)
