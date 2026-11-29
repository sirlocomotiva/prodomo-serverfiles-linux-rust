## Port of CPythonChat and CWhisper (client/source/UserInterface/PythonChat.h/.cpp).
class_name CPythonChat
extends RefCounted

const CHAT_TYPE_TALKING: int = 0
const CHAT_TYPE_INFO: int = 1
const CHAT_TYPE_NOTICE: int = 2
const CHAT_TYPE_PARTY: int = 3
const CHAT_TYPE_GUILD: int = 4
const CHAT_TYPE_COMMAND: int = 5
const CHAT_TYPE_SHOUT: int = 6
const CHAT_TYPE_WHISPER: int = 7
const CHAT_TYPE_BIG_NOTICE: int = 8
const CHAT_TYPE_MONARCH_NOTICE: int = 9
const CHAT_TYPE_DICE_INFO: int = 10
const CHAT_TYPE_MAX_NUM: int = 11

const WHISPER_TYPE_CHAT: int = 0
const WHISPER_TYPE_NOT_EXIST: int = 1
const WHISPER_TYPE_TARGET_BLOCKED: int = 2
const WHISPER_TYPE_SENDER_BLOCKED: int = 3
const WHISPER_TYPE_ERROR: int = 4
const WHISPER_TYPE_GM: int = 5
const WHISPER_TYPE_OFFLINE: int = 6
const WHISPER_TYPE_SYSTEM: int = 0xFF

const BOARD_STATE_VIEW: int = 0
const BOARD_STATE_EDIT: int = 1
const BOARD_STATE_LOG: int = 2

const CHAT_LINE_MAX_NUM: int = 300
const CHAT_LINE_COLOR_ARRAY_MAX_NUM: int = 3
const START_DISAPPEARING_TIME: float = 5.0
const MAX_VIEW_LINE_COUNT: int = 5


class SWhisperChatLine extends RefCounted:
	var text: String = ""
	var color: Color = Color(1.0, 1.0, 1.0, 1.0)
	var limit_width: float = 300.0
	var multi_line: bool = true
	var pos: Vector2 = Vector2.ZERO
	var line_count: int = 1

	func update_layout() -> void:
		if limit_width <= 0.0 or text.is_empty():
			line_count = 1
			return
		var chars_per_line: int = maxi(1, int(limit_width / 7.0))
		var lines: PackedStringArray = text.split("\n")
		var total: int = 0
		for l in lines:
			total += maxi(1, int(ceil(float(l.length()) / float(chars_per_line))))
		line_count = maxi(1, total)


class CWhisper extends RefCounted:
	var m_fLineStep: float = 15.0
	var m_fWidth: float = 300.0
	var m_fHeight: float = 120.0
	var m_fcurPosition: float = 1.0
	var m_ChatLineDeque: Array = []
	var m_ShowingChatLineList: Array = []
	var _last_render_pos: Vector2 = Vector2.ZERO

	# PythonChat.cpp:898 CWhisper::CWhisper
	func _init() -> void:
		__Initialize()

	# PythonChat.cpp:883 CWhisper::__Initialize
	func __Initialize() -> void:
		m_fLineStep = 15.0
		m_fWidth = 300.0
		m_fHeight = 120.0
		m_fcurPosition = 1.0

	# PythonChat.cpp:891 CWhisper::Destroy
	func Destroy() -> void:
		m_ChatLineDeque.clear()
		m_ShowingChatLineList.clear()

	# PythonChat.cpp:768 CWhisper::SetPosition
	func SetPosition(fPosition: float) -> void:
		m_fcurPosition = clampf(fPosition, 0.0, 1.0)
		__ArrangeChat()

	# PythonChat.cpp:774 CWhisper::SetBoxSize
	func SetBoxSize(fWidth: float, fHeight: float) -> void:
		m_fWidth = fWidth
		m_fHeight = fHeight
		for i in range(m_ChatLineDeque.size()):
			var line: SWhisperChatLine = m_ChatLineDeque[i]
			line.limit_width = fWidth
			line.update_layout()

	# PythonChat.cpp:786 CWhisper::AppendChat
	func AppendChat(iType: int, c_szChat: String) -> void:
		var line: SWhisperChatLine = SWhisperChatLine.new()
		line.text = c_szChat
		line.limit_width = m_fWidth
		line.multi_line = true
		match iType:
			CPythonChat.WHISPER_TYPE_SYSTEM:
				line.color = Color(1.0, 0.785, 0.785, 1.0)
			CPythonChat.WHISPER_TYPE_GM:
				line.color = Color(1.0, 0.632, 0.0, 1.0)
			CPythonChat.WHISPER_TYPE_OFFLINE:
				line.color = Color(0.725, 0.949, 1.0, 1.0)
			_:
				line.color = Color(1.0, 1.0, 1.0, 1.0)
		m_ChatLineDeque.append(line)
		__ArrangeChat()

	# PythonChat.cpp:837 CWhisper::__ArrangeChat
	func __ArrangeChat() -> void:
		for i in range(m_ChatLineDeque.size()):
			var line: SWhisperChatLine = m_ChatLineDeque[i]
			line.update_layout()

	# PythonChat.cpp:846 CWhisper::Render
	func Render(fx: float, fy: float) -> void:
		_last_render_pos = Vector2(fx, fy)
		var fHeight: float = fy + m_fHeight
		var iViewCount: int = maxi(1, int(m_fHeight / m_fLineStep) - 1)
		var iLineCount: int = m_ChatLineDeque.size()
		var iStartLine: int = -1
		if iLineCount > iViewCount:
			iStartLine = int(float(iLineCount - iViewCount) * m_fcurPosition) + iViewCount - 1
		elif iLineCount > 0:
			iStartLine = iLineCount - 1
		iStartLine = mini(iStartLine, iLineCount - 1)
		m_ShowingChatLineList.clear()
		var i: int = iStartLine
		while i >= 0:
			var line: SWhisperChatLine = m_ChatLineDeque[i]
			fHeight -= float(line.line_count) * m_fLineStep
			line.pos = Vector2(fx, fHeight)
			m_ShowingChatLineList.push_front(line)
			if fHeight < fy:
				break
			i -= 1

	func GetLineCount() -> int:
		return m_ChatLineDeque.size()


class SChatLine extends RefCounted:
	var iType: int = 0
	var fAppendedTime: float = 0.0
	var text: String = ""
	var language_flag: String = ""
	var aColor: Array[Color] = []
	var pos: Vector2 = Vector2.ZERO

	# PythonChat.cpp:74 CPythonChat::SChatLine::SChatLine
	func _init() -> void:
		aColor = []
		for _i in range(CPythonChat.CHAT_LINE_COLOR_ARRAY_MAX_NUM):
			aColor.append(Color(0.0, 0.0, 1.0, 1.0))

	# PythonChat.cpp:47 CPythonChat::SChatLine::SetColor
	func SetColor(dwID: int, c: Color) -> void:
		if dwID < 0 or dwID >= CPythonChat.CHAT_LINE_COLOR_ARRAY_MAX_NUM:
			return
		aColor[dwID] = c

	# PythonChat.cpp:57 CPythonChat::SChatLine::SetColorAll
	func SetColorAll(c: Color) -> void:
		for i in range(CPythonChat.CHAT_LINE_COLOR_ARRAY_MAX_NUM):
			aColor[i] = c

	# PythonChat.cpp:63 CPythonChat::SChatLine::GetColorRef
	func GetColor(dwID: int) -> Color:
		if dwID < 0 or dwID >= CPythonChat.CHAT_LINE_COLOR_ARRAY_MAX_NUM:
			return Color(1.0, 0.0, 0.0, 1.0)
		return aColor[dwID]


class SWaitChat extends RefCounted:
	var iType: int = 0
	var strChat: String = ""
	var dwAppendingTime: int = 0


class SChatSet extends RefCounted:
	var m_ix: int = 0
	var m_iy: int = 0
	var m_iHeight: int = 0
	var m_iStep: int = 15
	var m_fEndPos: float = 1.0
	var m_iBoardState: int = CPythonChat.BOARD_STATE_VIEW
	var m_iMode: Array[int] = []
	var m_ShowingChatLineList: Array = []

	func _init() -> void:
		m_iMode = []
		for _i in range(CPythonChat.CHAT_TYPE_MAX_NUM):
			m_iMode.append(1)

	func CheckMode(dwType: int) -> bool:
		if dwType < 0 or dwType >= m_iMode.size():
			return false
		return m_iMode[dwType] != 0


static var _instance: CPythonChat = null

var m_ChatLineDeque: Array = []
var m_ShowingChatLineList: Array = []
var m_ChatSetMap: Dictionary = {}
var m_WhisperMap: Dictionary = {}
var m_IgnoreCharacterSet: Dictionary = {}
var m_WaitChatList: Array = []
var m_akD3DXClrChat: Array[Color] = []


static func Instance() -> CPythonChat:
	if _instance == null:
		_instance = CPythonChat.new()
	return _instance


static func _now_sec() -> float:
	return float(Time.get_ticks_msec()) / 1000.0


static func _now_msec() -> int:
	return Time.get_ticks_msec()


# PythonChat.cpp:740 CPythonChat::CPythonChat
func _init() -> void:
	__Initialize()


# PythonChat.cpp:723 CPythonChat::__Initialize
func __Initialize() -> void:
	m_akD3DXClrChat = []
	for _i in range(CHAT_TYPE_MAX_NUM):
		m_akD3DXClrChat.append(Color(1.0, 1.0, 1.0, 1.0))
	m_akD3DXClrChat[CHAT_TYPE_TALKING] = Color(1.0, 1.0, 1.0, 1.0)
	m_akD3DXClrChat[CHAT_TYPE_INFO] = Color(1.0, 0.785, 0.785, 1.0)
	m_akD3DXClrChat[CHAT_TYPE_NOTICE] = Color(1.0, 0.902, 0.730, 1.0)
	m_akD3DXClrChat[CHAT_TYPE_PARTY] = Color(0.542, 1.0, 0.949, 1.0)
	m_akD3DXClrChat[CHAT_TYPE_GUILD] = Color(0.906, 0.847, 1.0, 1.0)
	m_akD3DXClrChat[CHAT_TYPE_COMMAND] = Color(0.658, 1.0, 0.835, 1.0)
	m_akD3DXClrChat[CHAT_TYPE_SHOUT] = Color(0.658, 1.0, 0.835, 1.0)
	m_akD3DXClrChat[CHAT_TYPE_WHISPER] = Color(0x4A / 255.0, 0xE1 / 255.0, 0x4A / 255.0, 1.0)
	m_akD3DXClrChat[CHAT_TYPE_BIG_NOTICE] = Color(1.0, 0.902, 0.730, 1.0)
	m_akD3DXClrChat[CHAT_TYPE_MONARCH_NOTICE] = Color(1.0, 0.902, 0.730, 1.0)
	m_akD3DXClrChat[CHAT_TYPE_DICE_INFO] = Color(0xCC / 255.0, 0.0, 0xCC / 255.0, 1.0)


# PythonChat.cpp:17 CPythonChat::SetChatColor
func SetChatColor(eType: int, r: int, g: int, b: int) -> void:
	if eType < 0 or eType >= CHAT_TYPE_MAX_NUM:
		return
	m_akD3DXClrChat[eType] = Color(float(r & 0xFF) / 255.0, float(g & 0xFF) / 255.0, float(b & 0xFF) / 255.0, 1.0)


# PythonChat.cpp:580 CPythonChat::GetChatColor
func GetChatColor(iType: int) -> Color:
	if iType >= 0 and iType < CHAT_TYPE_MAX_NUM:
		return m_akD3DXClrChat[iType]
	return Color(0.0, 0.0, 1.0, 1.0)


# PythonChat.cpp:89 CPythonChat::CreateChatSet
func CreateChatSet(dwID: int) -> int:
	if not m_ChatSetMap.has(dwID):
		m_ChatSetMap[dwID] = SChatSet.new()
	return dwID


func GetChatSetPtr(dwID: int) -> SChatSet:
	if not m_ChatSetMap.has(dwID):
		return null
	return m_ChatSetMap[dwID]


# PythonChat.cpp:95 CPythonChat::UpdateViewMode
func UpdateViewMode(dwID: int) -> void:
	var fcurTime: float = _now_sec()
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	var pLineList: Array = pChatSet.m_ShowingChatLineList
	var iLineIndex: int = pLineList.size()
	var iHeight: int = -((pLineList.size() + 1) * pChatSet.m_iStep)
	var idx: int = 0
	while idx < pLineList.size():
		var pChatLine: SChatLine = pLineList[idx]
		var rColor: Color = pChatLine.GetColor(dwID)
		var fElapsedTime: float = fcurTime - pChatLine.fAppendedTime
		if fElapsedTime >= START_DISAPPEARING_TIME or iLineIndex >= MAX_VIEW_LINE_COUNT:
			rColor.a -= rColor.a / 10.0
			pChatLine.SetColor(dwID, rColor)
			if rColor.a <= 0.1:
				pLineList.remove_at(idx)
			else:
				idx += 1
		else:
			idx += 1
		iHeight += pChatSet.m_iStep
		iLineIndex -= 1
		pChatLine.pos = Vector2(float(pChatSet.m_ix), float(pChatSet.m_iy + iHeight))


# PythonChat.cpp:159 CPythonChat::UpdateEditMode
func UpdateEditMode(dwID: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	var c_iAlphaLine: int = maxi(0, GetVisibleLineCount(dwID) - GetEditableLineCount(dwID) + 2)
	var iLineIndex: int = 0
	var fAlpha: float = 0.0
	var fAlphaStep: float = 1.0 / float(c_iAlphaLine) if c_iAlphaLine > 0 else 0.0
	var pLineList: Array = pChatSet.m_ShowingChatLineList
	var iHeight: int = -((pLineList.size() + 1) * pChatSet.m_iStep)
	for i in range(pLineList.size()):
		var pChatLine: SChatLine = pLineList[i]
		var rColor: Color = pChatLine.GetColor(dwID)
		if iLineIndex < c_iAlphaLine:
			rColor.a += (fAlpha - rColor.a) / 10.0
			fAlpha = minf(fAlpha + fAlphaStep, 1.0)
		else:
			rColor.a = minf(rColor.a + 0.05, 1.0)
		pChatLine.SetColor(dwID, rColor)
		iHeight += pChatSet.m_iStep
		pChatLine.pos = Vector2(float(pChatSet.m_ix), float(pChatSet.m_iy + iHeight))
		iLineIndex += 1


# PythonChat.cpp:210 CPythonChat::UpdateLogMode
func UpdateLogMode(dwID: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	var pLineList: Array = pChatSet.m_ShowingChatLineList
	var iHeight: int = 0
	for i in range(pLineList.size() - 1, -1, -1):
		var pChatLine: SChatLine = pLineList[i]
		iHeight -= pChatSet.m_iStep
		pChatLine.pos = Vector2(float(pChatSet.m_ix), float(pChatSet.m_iy + iHeight))


# PythonChat.cpp:231 CPythonChat::Update
func Update(dwID: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	match pChatSet.m_iBoardState:
		BOARD_STATE_VIEW:
			UpdateViewMode(dwID)
		BOARD_STATE_EDIT:
			UpdateEditMode(dwID)
		BOARD_STATE_LOG:
			UpdateLogMode(dwID)
			UpdateViewMode(dwID)
			UpdateEditMode(dwID)

	var dwcurTime: int = _now_msec()
	var i: int = 0
	while i < m_WaitChatList.size():
		var w: SWaitChat = m_WaitChatList[i]
		if w.dwAppendingTime <= dwcurTime:
			AppendChat(w.iType, w.strChat)
			m_WaitChatList.remove_at(i)
		else:
			i += 1


# PythonChat.cpp:277 CPythonChat::Render
func Render(dwID: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	# Headless-safe render pass (UI canvas renders text instances when attached).


# PythonChat.cpp:300 CPythonChat::SetBoardState
func SetBoardState(dwID: int, iState: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	pChatSet.m_iBoardState = iState
	ArrangeShowingChat(dwID)


# PythonChat.cpp:309 CPythonChat::SetPosition
func SetPosition(dwID: int, ix: int, iy: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	pChatSet.m_ix = ix
	pChatSet.m_iy = iy


# PythonChat.cpp:318 CPythonChat::SetHeight
func SetHeight(dwID: int, iHeight: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	pChatSet.m_iHeight = iHeight


# PythonChat.cpp:326 CPythonChat::SetStep
func SetStep(dwID: int, iStep: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	# Defect: guard against non-positive step causing division by zero in GetEditableLineCount/ArrangeShowingChat.
	pChatSet.m_iStep = maxi(1, iStep)


# PythonChat.cpp:334 CPythonChat::ToggleChatMode
func ToggleChatMode(dwID: int, iMode: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null or iMode < 0 or iMode >= pChatSet.m_iMode.size():
		return
	pChatSet.m_iMode[iMode] = 1 - pChatSet.m_iMode[iMode]
	ArrangeShowingChat(dwID)


# PythonChat.cpp:344 CPythonChat::EnableChatMode
func EnableChatMode(dwID: int, iMode: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null or iMode < 0 or iMode >= pChatSet.m_iMode.size():
		return
	pChatSet.m_iMode[iMode] = 1
	ArrangeShowingChat(dwID)


# PythonChat.cpp:354 CPythonChat::DisableChatMode
func DisableChatMode(dwID: int, iMode: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null or iMode < 0 or iMode >= pChatSet.m_iMode.size():
		return
	pChatSet.m_iMode[iMode] = 0
	ArrangeShowingChat(dwID)


# PythonChat.cpp:364 CPythonChat::SetEndPos
func SetEndPos(dwID: int, fPos: float) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	fPos = clampf(fPos, 0.0, 1.0)
	if pChatSet.m_fEndPos != fPos:
		pChatSet.m_fEndPos = fPos
		ArrangeShowingChat(dwID)


# PythonChat.cpp:380 CPythonChat::GetVisibleLineCount
func GetVisibleLineCount(dwID: int) -> int:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return 0
	return pChatSet.m_ShowingChatLineList.size()


# PythonChat.cpp:389 CPythonChat::GetEditableLineCount
func GetEditableLineCount(dwID: int) -> int:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return 0
	return int(pChatSet.m_iHeight / maxi(1, pChatSet.m_iStep)) + 1


# PythonChat.cpp:398 CPythonChat::GetLineCount
func GetLineCount(dwID: int) -> int:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return 0
	var iCount: int = 0
	for i in range(m_ChatLineDeque.size()):
		var line: SChatLine = m_ChatLineDeque[i]
		if pChatSet.CheckMode(line.iType):
			iCount += 1
	return iCount


# PythonChat.cpp:415 CPythonChat::GetLineStep
func GetLineStep(dwID: int) -> int:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return 0
	return pChatSet.m_iStep


# PythonChat.cpp:446 CPythonChat::ArrangeShowingChat
func ArrangeShowingChat(dwID: int) -> void:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return
	pChatSet.m_ShowingChatLineList.clear()
	var temp: Array = []
	for i in range(m_ChatLineDeque.size()):
		var line: SChatLine = m_ChatLineDeque[i]
		if pChatSet.CheckMode(line.iType):
			temp.append(line)
	var icurLineCount: int = temp.size()
	var step: int = maxi(1, pChatSet.m_iStep)
	var iVisibleLineCount: int = mini(icurLineCount, int((pChatSet.m_iHeight + step) / step))
	var iEndLine: int = iVisibleLineCount + int(float(icurLineCount - iVisibleLineCount - 1) * pChatSet.m_fEndPos)
	var iHeight: int = 12
	var i: int = mini(icurLineCount - 1, iEndLine)
	while i >= 0:
		var line: SChatLine = temp[i]
		if pChatSet.CheckMode(line.iType):
			if pChatSet.m_iHeight + step <= iHeight:
				break
			pChatSet.m_ShowingChatLineList.push_front(line)
			iHeight += step
		i -= 1


# PythonChat.cpp:483 CPythonChat::AppendChat
func AppendChat(iType: int, c_szChat: String) -> void:
	var pChatLine: SChatLine = SChatLine.new()
	var chatStr: String = c_szChat
	var startLang: int = chatStr.find("|L")
	var endLang: int = chatStr.find("|l")
	if startLang != -1 and endLang != -1 and endLang > startLang + 2:
		pChatLine.language_flag = chatStr.substr(startLang + 2, endLang - (startLang + 2))
		var after_idx: int = mini(endLang + 3, chatStr.length())
		chatStr = chatStr.substr(after_idx)

	pChatLine.iType = iType
	pChatLine.text = chatStr
	pChatLine.fAppendedTime = _now_sec()
	pChatLine.SetColorAll(GetChatColor(iType))

	m_ChatLineDeque.append(pChatLine)
	if m_ChatLineDeque.size() > CHAT_LINE_MAX_NUM:
		m_ChatLineDeque.pop_front()

	for k in m_ChatSetMap.keys():
		var dwID: int = int(k)
		var pChatSet: SChatSet = m_ChatSetMap[dwID]
		if pChatSet.m_iBoardState == BOARD_STATE_EDIT:
			ArrangeShowingChat(dwID)
		else:
			pChatSet.m_ShowingChatLineList.append(pChatLine)
			if pChatSet.m_ShowingChatLineList.size() > CHAT_LINE_MAX_NUM:
				pChatSet.m_ShowingChatLineList.pop_front()


# PythonChat.cpp:571 CPythonChat::AppendChatWithDelay
func AppendChatWithDelay(iType: int, c_szChat: String, iDelay: int) -> void:
	var w: SWaitChat = SWaitChat.new()
	w.iType = iType
	w.strChat = c_szChat
	w.dwAppendingTime = _now_msec() + iDelay
	m_WaitChatList.append(w)


# PythonChat.cpp:590 CPythonChat::IgnoreCharacter
func IgnoreCharacter(c_szName: String) -> void:
	if m_IgnoreCharacterSet.has(c_szName):
		m_IgnoreCharacterSet.erase(c_szName)
	else:
		m_IgnoreCharacterSet[c_szName] = true


# PythonChat.cpp:605 CPythonChat::IsIgnoreCharacter
func IsIgnoreCharacter(c_szName: String) -> bool:
	return m_IgnoreCharacterSet.has(c_szName)


# PythonChat.cpp:615 CPythonChat::CreateWhisper
func CreateWhisper(c_szName: String) -> CWhisper:
	var pWhisper: CWhisper = CWhisper.new()
	m_WhisperMap[c_szName] = pWhisper
	return pWhisper


# PythonChat.cpp:622 CPythonChat::AppendWhisper
func AppendWhisper(iType: int, c_szName: String, c_szChat: String) -> void:
	var pWhisper: CWhisper = null
	if m_WhisperMap.has(c_szName):
		pWhisper = m_WhisperMap[c_szName]
	else:
		pWhisper = CreateWhisper(c_szName)
	pWhisper.AppendChat(iType, c_szChat)


# PythonChat.cpp:639 CPythonChat::ClearWhisper
func ClearWhisper(c_szName: String) -> void:
	if m_WhisperMap.has(c_szName):
		var pWhisper: CWhisper = m_WhisperMap[c_szName]
		pWhisper.Destroy()
		m_WhisperMap.erase(c_szName)


# PythonChat.cpp:653 CPythonChat::GetWhisper
func GetWhisper(c_szName: String) -> CWhisper:
	if m_WhisperMap.has(c_szName):
		return m_WhisperMap[c_szName]
	return null


# PythonChat.cpp:665 CPythonChat::InitWhisper
func InitWhisper(ppyObject: Variant) -> void:
	if ppyObject == null:
		return
	for k in m_WhisperMap.keys():
		var strName: String = str(k)
		if ppyObject is Object and ppyObject.has_method("MakeWhisperButton"):
			ppyObject.call("MakeWhisperButton", strName)


# PythonChat.cpp:686 CPythonChat::Close
func Close() -> void:
	for k in m_ChatSetMap.keys():
		var pChatSet: SChatSet = m_ChatSetMap[k]
		for i in range(pChatSet.m_ShowingChatLineList.size()):
			var line: SChatLine = pChatSet.m_ShowingChatLineList[i]
			line.fAppendedTime = 0.0


# PythonChat.cpp:702 CPythonChat::Destroy
func Destroy() -> void:
	for k in m_WhisperMap.keys():
		var w: CWhisper = m_WhisperMap[k]
		if w != null:
			w.Destroy()
	m_WhisperMap.clear()
	m_ShowingChatLineList.clear()
	m_ChatSetMap.clear()
	m_ChatLineDeque.clear()
	m_IgnoreCharacterSet.clear()
	m_WaitChatList.clear()
	__Initialize()


# PythonChat.cpp:927 CPythonChat::GetChatMode (FIX_CHAT_HISTORY_UPDATE, ENABLE_DICE_SYSTEM)
func GetChatMode(dwID: int) -> Array:
	var pChatSet: SChatSet = GetChatSetPtr(dwID)
	if pChatSet == null:
		return [0, 0]
	var modes: Array[int] = [
		CHAT_TYPE_TALKING,
		CHAT_TYPE_INFO,
		CHAT_TYPE_NOTICE,
		CHAT_TYPE_PARTY,
		CHAT_TYPE_GUILD,
		CHAT_TYPE_SHOUT,
		CHAT_TYPE_DICE_INFO,
	]
	var iRet: int = 0
	for m in modes:
		if pChatSet.CheckMode(m):
			iRet += (1 << m)
	return [1 if iRet > 0 else 0, iRet]
