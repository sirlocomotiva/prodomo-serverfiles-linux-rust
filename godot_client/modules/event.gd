## Port of the "event" module (source/UserInterface/PythonEventManagerMoudle.cpp).
class_name event
extends event_constants


# PythonEventManagerMoudle.cpp:5 eventRegisterEventSet
static func RegisterEventSet(szFileName: String) -> int:
	return CPythonEventManager.Instance().RegisterEventSet(szFileName)


# PythonEventManagerMoudle.cpp:15 eventRegisterEventSetFromString
static func RegisterEventSetFromString(szEventString: String) -> int:
	return CPythonEventManager.Instance().RegisterEventSetFromString(szEventString)


# PythonEventManagerMoudle.cpp:25 eventClearEventSet
static func ClearEventSet(iIndex: int) -> void:
	CPythonEventManager.Instance().ClearEventSeti(iIndex)


# PythonEventManagerMoudle.cpp:35 eventSetRestrictedCount
static func SetRestrictedCount(iIndex: int, iCount: int) -> void:
	CPythonEventManager.Instance().SetRestrictedCount(iIndex, iCount)


# PythonEventManagerMoudle.cpp:49 eventGetEventSetLocalYPosition
static func GetEventSetLocalYPosition(iIndex: int) -> int:
	return CPythonEventManager.Instance().GetEventSetLocalYPosition(iIndex)


# PythonEventManagerMoudle.cpp:58 eventAddEventSetLocalYPosition
static func AddEventSetLocalYPosition(iIndex: int, iPos: int) -> void:
	CPythonEventManager.Instance().AddEventSetLocalYPosition(iIndex, iPos)


# PythonEventManagerMoudle.cpp:71 eventInsertText
static func InsertText(iIndex: int, szText: String) -> void:
	CPythonEventManager.Instance().InsertText(iIndex, szText)


# PythonEventManagerMoudle.cpp:84 eventInsertTextInline
static func InsertTextInline(iIndex: int, szText: String, iXIndex: int) -> void:
	CPythonEventManager.Instance().InsertText(iIndex, szText, iXIndex)


# PythonEventManagerMoudle.cpp:100 eventUpdateEventSet
static func UpdateEventSet(iIndex: int, ix: int, iy: int) -> void:
	CPythonEventManager.Instance().UpdateEventSet(iIndex, ix, -iy)


# PythonEventManagerMoudle.cpp:118 eventRenderEventSet
static func RenderEventSet(iIndex: int) -> void:
	CPythonEventManager.Instance().RenderEventSet(iIndex)


# PythonEventManagerMoudle.cpp:128 eventSetEventSetWidth
static func SetEventSetWidth(iIndex: int, iWidth: int) -> void:
	CPythonEventManager.Instance().SetEventSetWidth(iIndex, iWidth)


# PythonEventManagerMoudle.cpp:141 eventSkip
static func Skip(iIndex: int) -> void:
	CPythonEventManager.Instance().Skip(iIndex)


# PythonEventManagerMoudle.cpp:151 eventIsWait
static func IsWait(iIndex: int) -> int:
	return 1 if CPythonEventManager.Instance().IsWait(iIndex) else 0


# PythonEventManagerMoudle.cpp:160 eventEndEventProcess
static func EndEventProcess(iIndex: int) -> void:
	CPythonEventManager.Instance().EndEventProcess(iIndex)


# PythonEventManagerMoudle.cpp:171 eventSetEventHandler
static func SetEventHandler(iIndex: int, poEventHandler: Variant) -> void:
	CPythonEventManager.Instance().SetEventHandler(iIndex, poEventHandler)


# PythonEventManagerMoudle.cpp:185 eventSelectAnswer
static func SelectAnswer(iIndex: int, iAnswer: int) -> void:
	CPythonEventManager.Instance().SelectAnswer(iIndex, iAnswer)


# PythonEventManagerMoudle.cpp:199 eventGetLineCount
static func GetLineCount(iIndex: int) -> int:
	return CPythonEventManager.Instance().GetLineCount(iIndex)


# PythonEventManagerMoudle.cpp:209 eventSetVisibleStartLine
static func SetVisibleStartLine(iIndex: int, iStartLine: int) -> void:
	CPythonEventManager.Instance().SetVisibleStartLine(iIndex, iStartLine)


# PythonEventManagerMoudle.cpp:223 eventGetVisibleStartLine
static func GetVisibleStartLine(iIndex: int) -> int:
	return CPythonEventManager.Instance().GetVisibleStartLine(iIndex)


# PythonEventManagerMoudle.cpp:232 eventSetVisibleLineCount
static func SetVisibleLineCount(iIndex: int, iVisibleLine: int) -> void:
	CPythonEventManager.Instance().SetVisibleLineCount(iIndex, iVisibleLine)


# PythonEventManagerMoudle.cpp:246 eventQuestButtonClick
static func QuestButtonClick(iIndex: int) -> void:
	var net_cls: Variant = load("res://engine/userinterface/c_python_network_stream.gd")
	if net_cls != null and net_cls.has_method("Instance"):
		var stream: Object = net_cls.call("Instance")
		if stream != null and stream.has_method("SendScriptButtonPacket"):
			stream.call("SendScriptButtonPacket", iIndex)


# PythonEventManagerMoudle.cpp:257 eventSetInterfaceWindow
static func SetInterfaceWindow(pyHandle: Variant) -> void:
	CPythonEventManager.Instance().SetInterfaceWindow(pyHandle)


# PythonEventManagerMoudle.cpp:268 eventSetLeftTimeString
static func SetLeftTimeString(szText: String) -> void:
	CPythonEventManager.Instance().SetLeftTimeString(szText)


# PythonEventManagerMoudle.cpp:279 eventDestroy
static func Destroy() -> void:
	CPythonEventManager.Instance().Destroy()


# PythonEventManagerMoudle.cpp:286 eventSetFontColor
static func SetFontColor(iIndex: int, fR: float, fG: float, fB: float, fA: float = 1.0) -> void:
	CPythonEventManager.Instance().SetFontColor(iIndex, fR, fG, fB, fA)


# PythonEventManagerMoudle.cpp:311 eventGetTotalLineCount
static func GetTotalLineCount(iIndex: int) -> int:
	return CPythonEventManager.Instance().GetTotalLineCount(iIndex)
