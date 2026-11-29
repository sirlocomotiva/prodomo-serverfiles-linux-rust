## Port of the "textTail" module (source/UserInterface/PythonTextTailModule.cpp).
class_name textTail
extends textTail_constants


# PythonTextTailModule.cpp:5 textTailClear
static func Clear() -> void:
	CPythonTextTail.Instance().Clear()


# PythonTextTailModule.cpp:11 textTailUpdateAllTextTail
static func UpdateAllTextTail() -> void:
	CPythonTextTail.Instance().UpdateAllTextTail()


# PythonTextTailModule.cpp:17 textTailUpdateShowingTextTail
static func UpdateShowingTextTail() -> void:
	CPythonTextTail.Instance().UpdateShowingTextTail()


# PythonTextTailModule.cpp:23 textTailRender
static func Render() -> void:
	CPythonTextTail.Instance().Render()


# PythonTextTailModule.cpp:29 textTailRegisterCharacterTextTail
# Supports both 2-arg (iGuildID, iVirtualID) and 3-arg ENABLE_SHOW_LIDER_AND_GENERAL_GUILD (iGuildID, iNewIsGuildName, iVirtualID)
static func RegisterCharacterTextTail(iGuildID: int, arg1: int, arg2: int = -1) -> void:
	if arg2 >= 0:
		CPythonTextTail.Instance().RegisterCharacterTextTail(iGuildID, arg2, Color.WHITE, 10.0, arg1)
	else:
		CPythonTextTail.Instance().RegisterCharacterTextTail(iGuildID, arg1, Color.WHITE, 10.0, 0)


# PythonTextTailModule.cpp:55 textTailGetPosition
static func GetPosition(VirtualID: int) -> Array:
	var res := CPythonTextTail.Instance().GetTextTailPosition(VirtualID)
	if bool(res["found"]):
		return [float(res["x"]), float(res["y"]), float(res["z"])]
	return [0.0, 0.0, 0.0]


# PythonTextTailModule.cpp:79 textTailIsChat
static func IsChat(VirtualID: int) -> int:
	return 1 if CPythonTextTail.Instance().IsChatTextTail(VirtualID) else 0


# PythonTextTailModule.cpp:88 textTailRegisterChatTail
static func RegisterChatTail(VirtualID: int, szText: String) -> void:
	CPythonTextTail.Instance().RegisterChatTail(VirtualID, szText)


# PythonTextTailModule.cpp:103 textTailRegisterInfoTail
static func RegisterInfoTail(VirtualID: int, szText: String) -> void:
	CPythonTextTail.Instance().RegisterInfoTail(VirtualID, szText)


# PythonTextTailModule.cpp:118 textTailAttachTitle
static func AttachTitle(iVirtualID: int, szName: String, fr: float, fg: float, fb: float) -> void:
	CPythonTextTail.Instance().AttachTitle(iVirtualID, szName, Color(fr, fg, fb, 1.0))


# PythonTextTailModule.cpp:141 textTailShowCharacterTextTail
static func ShowCharacterTextTail(VirtualID: int) -> void:
	CPythonTextTail.Instance().ShowCharacterTextTail(VirtualID)


# PythonTextTailModule.cpp:151 textTailShowItemTextTail
static func ShowItemTextTail(VirtualID: int) -> void:
	CPythonTextTail.Instance().ShowItemTextTail(VirtualID)


# PythonTextTailModule.cpp:161 textTailArrangeTextTail
static func ArrangeTextTail() -> void:
	CPythonTextTail.Instance().ArrangeTextTail()


# PythonTextTailModule.cpp:167 textTailHideAllTextTail
static func HideAllTextTail() -> void:
	CPythonTextTail.Instance().HideAllTextTail()


# PythonTextTailModule.cpp:173 textTailShowAllTextTail
static func ShowAllTextTail() -> void:
	CPythonTextTail.Instance().ShowAllTextTail()


# PythonTextTailModule.cpp:179 textTailPick
static func Pick(ix: int, iy: int) -> int:
	return CPythonTextTail.Instance().Pick(ix, iy)


# PythonTextTailModule.cpp:192 textTailSelectItemName
static func SelectItemName(iVirtualID: int) -> void:
	CPythonTextTail.Instance().SelectItemName(iVirtualID)


# PythonTextTailModule.cpp:202 textTailEnablePKTitle
static func EnablePKTitle(iFlag: int) -> void:
	CPythonTextTail.Instance().EnablePKTitle(iFlag != 0)
