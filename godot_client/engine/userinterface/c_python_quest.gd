## Port of CPythonQuest (client/source/UserInterface/PythonQuest.h/.cpp).
class_name CPythonQuest
extends RefCounted

class SQuestInstance extends RefCounted:
	var dwIndex: int = 0
	var c_index: int = 0
	var strIconFileName: String = ""
	var strTitle: String = ""
	var strClockName: String = ""
	var strCounterName: String = ""
	var iClockValue: int = 0
	var iCounterValue: int = 0
	var iStartTime: int = 0

	func duplicate_quest() -> SQuestInstance:
		var q: SQuestInstance = SQuestInstance.new()
		q.dwIndex = dwIndex
		q.c_index = c_index
		q.strIconFileName = strIconFileName
		q.strTitle = strTitle
		q.strClockName = strClockName
		q.strCounterName = strCounterName
		q.iClockValue = iClockValue
		q.iCounterValue = iCounterValue
		q.iStartTime = iStartTime
		return q

static var _instance: CPythonQuest = null

var m_QuestInstanceContainer: Array = []


static func Instance() -> CPythonQuest:
	if _instance == null:
		_instance = CPythonQuest.new()
	return _instance


static func _current_second() -> int:
	return int(Time.get_ticks_msec() / 1000)


# PythonQuest.cpp:173 CPythonQuest::CPythonQuest
func _init() -> void:
	__Initialize()


# PythonQuest.cpp:146 CPythonQuest::__Initialize
func __Initialize() -> void:
	pass


# PythonQuest.cpp:168 CPythonQuest::Clear
func Clear() -> void:
	m_QuestInstanceContainer.clear()


# PythonQuest.cpp:4 CPythonQuest::RegisterQuestInstance
func RegisterQuestInstance(c_rQuestInstance: SQuestInstance) -> void:
	DeleteQuestInstance(c_rQuestInstance.dwIndex)
	var copy: SQuestInstance = c_rQuestInstance.duplicate_quest()
	copy.iStartTime = _current_second()
	m_QuestInstanceContainer.append(copy)


# PythonQuest.cpp:25 CPythonQuest::DeleteQuestInstance
func DeleteQuestInstance(dwIndex: int) -> void:
	for i in range(m_QuestInstanceContainer.size()):
		var q: SQuestInstance = m_QuestInstanceContainer[i]
		if q.dwIndex == dwIndex:
			m_QuestInstanceContainer.remove_at(i)
			return


# PythonQuest.cpp:34 CPythonQuest::IsQuest
func IsQuest(dwIndex: int) -> bool:
	for i in range(m_QuestInstanceContainer.size()):
		var q: SQuestInstance = m_QuestInstanceContainer[i]
		if q.dwIndex == dwIndex:
			return true
	return false


# PythonQuest.cpp:41 CPythonQuest::MakeQuest (ENABLE_QUEST_RENEWAL)
func MakeQuest(dwIndex: int, c_index: int = 0) -> void:
	DeleteQuestInstance(dwIndex)
	var q: SQuestInstance = SQuestInstance.new()
	q.dwIndex = dwIndex
	q.c_index = c_index
	q.iStartTime = _current_second()
	m_QuestInstanceContainer.append(q)


# PythonQuest.cpp:58 CPythonQuest::SetQuestTitle
func SetQuestTitle(dwIndex: int, c_szTitle: String) -> void:
	var q: SQuestInstance = __GetQuestInstancePtr(dwIndex)
	if q == null:
		return
	q.strTitle = c_szTitle


# PythonQuest.cpp:67 CPythonQuest::SetQuestClockName
func SetQuestClockName(dwIndex: int, c_szClockName: String) -> void:
	var q: SQuestInstance = __GetQuestInstancePtr(dwIndex)
	if q == null:
		return
	q.strClockName = c_szClockName


# PythonQuest.cpp:76 CPythonQuest::SetQuestCounterName
func SetQuestCounterName(dwIndex: int, c_szCounterName: String) -> void:
	var q: SQuestInstance = __GetQuestInstancePtr(dwIndex)
	if q == null:
		return
	q.strCounterName = c_szCounterName


# PythonQuest.cpp:85 CPythonQuest::SetQuestClockValue
func SetQuestClockValue(dwIndex: int, iClockValue: int) -> void:
	var q: SQuestInstance = __GetQuestInstancePtr(dwIndex)
	if q == null:
		return
	q.iClockValue = iClockValue
	q.iStartTime = _current_second()


# PythonQuest.cpp:95 CPythonQuest::SetQuestCounterValue
func SetQuestCounterValue(dwIndex: int, iCounterValue: int) -> void:
	var q: SQuestInstance = __GetQuestInstancePtr(dwIndex)
	if q == null:
		return
	q.iCounterValue = iCounterValue


# PythonQuest.cpp:104 CPythonQuest::SetQuestIconFileName
func SetQuestIconFileName(dwIndex: int, c_szIconFileName: String) -> void:
	var q: SQuestInstance = __GetQuestInstancePtr(dwIndex)
	if q == null:
		return
	q.strIconFileName = c_szIconFileName


# PythonQuest.cpp:113 CPythonQuest::GetQuestCount
func GetQuestCount() -> int:
	return m_QuestInstanceContainer.size()


# PythonQuest.cpp:118 CPythonQuest::GetQuestInstancePtr
func GetQuestInstancePtr(dwArrayIndex: int) -> SQuestInstance:
	if dwArrayIndex < 0 or dwArrayIndex >= m_QuestInstanceContainer.size():
		return null
	return m_QuestInstanceContainer[dwArrayIndex]


# PythonQuest.cpp:128 CPythonQuest::__GetQuestInstancePtr
func __GetQuestInstancePtr(dwQuestIndex: int) -> SQuestInstance:
	for i in range(m_QuestInstanceContainer.size()):
		var q: SQuestInstance = m_QuestInstanceContainer[i]
		if q.dwIndex == dwQuestIndex:
			return q
	return null
