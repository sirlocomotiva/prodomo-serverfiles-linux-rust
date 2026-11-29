## Port of the "chat" module (source/UserInterface/PythonChatModule.cpp).
class_name chat
extends chat_constants


# PythonChatModule.cpp:6 chatSetChatColor
static func SetChatColor(iType: int, r: int, g: int, b: int) -> void:
	CPythonChat.Instance().SetChatColor(iType, r, g, b)


# Optional test hook for intro tests replacing PyModules.override("chat", ...) (ADR-0011).
static var _test_clear_hook: Callable = Callable()

# PythonChatModule.cpp:28 chatClear
static func Clear() -> void:
	if _test_clear_hook.is_valid():
		_test_clear_hook.call()
		return
	CPythonChat.Instance().Destroy()

# PythonChatModule.cpp:34 chatClose
static func Close() -> void:
	CPythonChat.Instance().Close()


# PythonChatModule.cpp:40 chatCreateChatSet
static func CreateChatSet(iID: int) -> int:
	return CPythonChat.Instance().CreateChatSet(iID)


# PythonChatModule.cpp:49 chatUpdate
static func Update(iID: int) -> void:
	CPythonChat.Instance().Update(iID)


# PythonChatModule.cpp:59 chatRender
static func Render(iID: int) -> void:
	CPythonChat.Instance().Render(iID)


# PythonChatModule.cpp:69 chatSetBoardState
static func SetBoardState(iID: int, iState: int) -> void:
	CPythonChat.Instance().SetBoardState(iID, iState)


# PythonChatModule.cpp:83 chatSetPosition
static func SetPosition(iID: int, ix: int, iy: int) -> void:
	CPythonChat.Instance().SetPosition(iID, ix, iy)


# PythonChatModule.cpp:100 chatSetHeight
static func SetHeight(iID: int, iHeight: int) -> void:
	CPythonChat.Instance().SetHeight(iID, iHeight)


# PythonChatModule.cpp:114 chatSetStep
static func SetStep(iID: int, iStep: int) -> void:
	CPythonChat.Instance().SetStep(iID, iStep)


# PythonChatModule.cpp:128 chatToggleChatMode
static func ToggleChatMode(iID: int, iType: int) -> void:
	CPythonChat.Instance().ToggleChatMode(iID, iType)


# PythonChatModule.cpp:142 chatEnableChatMode
static func EnableChatMode(iID: int, iType: int) -> void:
	CPythonChat.Instance().EnableChatMode(iID, iType)


# PythonChatModule.cpp:156 chatDisableChatMode
static func DisableChatMode(iID: int, iType: int) -> void:
	CPythonChat.Instance().DisableChatMode(iID, iType)


# PythonChatModule.cpp:170 chatSetEndPos
static func SetEndPos(iID: int, fPos: float) -> void:
	CPythonChat.Instance().SetEndPos(iID, fPos)


# PythonChatModule.cpp:184 chatGetLineCount
static func GetLineCount(iID: int) -> int:
	return CPythonChat.Instance().GetLineCount(iID)


# PythonChatModule.cpp:193 chatGetVisibleLineCount
static func GetVisibleLineCount(iID: int) -> int:
	return CPythonChat.Instance().GetVisibleLineCount(iID)


# PythonChatModule.cpp:202 chatGetLineStep
static func GetLineStep(iID: int) -> int:
	return CPythonChat.Instance().GetLineStep(iID)


# PythonChatModule.cpp:211 chatAppendChat
static func AppendChat(iType: int, szChat: String) -> void:
	CPythonChat.Instance().AppendChat(iType, szChat)


# PythonChatModule.cpp:226 chatAppendChatWithDelay
static func AppendChatWithDelay(iType: int, szChat: String, iDelay: int) -> void:
	CPythonChat.Instance().AppendChatWithDelay(iType, szChat, iDelay)


# PythonChatModule.cpp:245 chatArrangeShowingChat
static func ArrangeShowingChat(iID: int) -> void:
	CPythonChat.Instance().ArrangeShowingChat(iID)


# PythonChatModule.cpp:256 chatIgnoreCharacter
static func IgnoreCharacter(szName: String) -> void:
	CPythonChat.Instance().IgnoreCharacter(szName)


# PythonChatModule.cpp:267 chatIsIgnoreCharacter
static func IsIgnoreCharacter(szName: String) -> int:
	# Defect: C++ called IsIgnoreCharacter and discarded the result, returning Py_BuildNone().
	return 1 if CPythonChat.Instance().IsIgnoreCharacter(szName) else 0


# PythonChatModule.cpp:278 chatCreateWhisper
static func CreateWhisper(szName: String) -> void:
	CPythonChat.Instance().CreateWhisper(szName)


# PythonChatModule.cpp:289 chatAppendWhisper
static func AppendWhisper(iType: int, szName: String, szChat: String) -> void:
	CPythonChat.Instance().AppendWhisper(iType, szName, szChat)


# PythonChatModule.cpp:307 chatRenderWhisper
static func RenderWhisper(szName: String, fx: float, fy: float) -> void:
	var pWhisper: CPythonChat.CWhisper = CPythonChat.Instance().GetWhisper(szName)
	if pWhisper != null:
		pWhisper.Render(fx, fy)


# PythonChatModule.cpp:330 chatSetWhisperBoxSize
static func SetWhisperBoxSize(szName: String, fWidth: float, fHeight: float) -> void:
	var pWhisper: CPythonChat.CWhisper = CPythonChat.Instance().GetWhisper(szName)
	if pWhisper != null:
		pWhisper.SetBoxSize(fWidth, fHeight)


# PythonChatModule.cpp:353 chatSetWhisperPosition
static func SetWhisperPosition(szName: String, fPosition: float) -> void:
	var pWhisper: CPythonChat.CWhisper = CPythonChat.Instance().GetWhisper(szName)
	if pWhisper != null:
		pWhisper.SetPosition(fPosition)


# PythonChatModule.cpp:372 chatClearWhisper
static func ClearWhisper(szName: String) -> void:
	CPythonChat.Instance().ClearWhisper(szName)


# PythonChatModule.cpp:383 chatInitWhisper
static func InitWhisper(poInterface: Variant) -> void:
	CPythonChat.Instance().InitWhisper(poInterface)


static func _hex_to_int(s: String) -> int:
	var clean: String = s.strip_edges()
	if clean.is_empty():
		return 0
	return clean.hex_to_int()


# PythonChatModule.cpp:393 chatGetLinkFromHyperlink
static func GetLinkFromHyperlink(szHyperlink: String) -> String:
	var results: PackedStringArray = szHyperlink.split(":")
	if results.is_empty():
		return ""
	if results[0] == "item":
		if results.size() < 9:
			return ""
		var vnum: int = _hex_to_int(results[1])
		var item_name: String = ""
		var item_mod: Variant = load("res://modules/item.gd")
		if item_mod != null and item_mod.has_method("SelectItem") and item_mod.has_method("GetItemName"):
			item_mod.call("SelectItem", vnum)
			item_name = str(item_mod.call("GetItemName"))
		if item_name.is_empty():
			return ""
		var parts: Array[String] = [
			"item",
			"%x" % _hex_to_int(results[1]),
			"%x" % _hex_to_int(results[2]),
			"%x" % _hex_to_int(results[3]),
			"%x" % _hex_to_int(results[4]),
			"%x" % _hex_to_int(results[5]),
			"%x" % _hex_to_int(results[6]),
			"%x" % _hex_to_int(results[7]),
			"%x" % _hex_to_int(results[8]),
		]
		if results.size() > 9:
			parts.append("%x" % _hex_to_int(results[9]))
		if results.size() > 10:
			parts.append("%x" % _hex_to_int(results[10]))
		var is_attr: bool = false
		if results.size() >= 12:
			var i: int = 11
			while i + 1 < results.size():
				parts.append("%x" % _hex_to_int(results[i]))
				parts.append("%d" % results[i + 1].to_int())
				is_attr = true
				i += 2
		var itemlink: String = ":".join(parts)
		if is_attr:
			return "|cffffc700|H%s|h[%s]|h|r" % [itemlink, item_name]
		return "|cfff1e6c0|H%s|h[%s]|h|r" % [itemlink, item_name]
	elif results[0] == "link":
		if results.size() < 2:
			return ""
		return "|cffc9c0f1|H|h%s|h|r" % results[1]
	return ""


# PythonChatModule.cpp:483 chatGetChatMode
static func GetChatMode(iID: int) -> Array:
	return CPythonChat.Instance().GetChatMode(iID)
