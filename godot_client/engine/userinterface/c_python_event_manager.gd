## Port of CPythonEventManager (client/source/UserInterface/PythonEventManager.h/.cpp).
class_name CPythonEventManager
extends RefCounted

const EVENT_POSITION_START: int = 0
const EVENT_POSITION_END: int = 1
const BOX_VISIBLE_LINE_COUNT: int = 14

const BUTTON_TYPE_NEXT: int = 0
const BUTTON_TYPE_DONE: int = 1
const BUTTON_TYPE_CANCEL: int = 2

const NORMAL_WAITING_TIME: int = 0
const LINE_TEMP: int = 16

enum EEventType {
	EVENT_TYPE_LETTER,
	EVENT_TYPE_COLOR,
	EVENT_TYPE_DELAY,
	EVENT_TYPE_ENTER,
	EVENT_TYPE_WAIT,
	EVENT_TYPE_CLEAR,
	EVENT_TYPE_QUESTION,
	EVENT_TYPE_NEXT,
	EVENT_TYPE_DONE,
	EVENT_TYPE_LEFT_IMAGE,
	EVENT_TYPE_TOP_IMAGE,
	EVENT_TYPE_BACKGROUND_IMAGE,
	EVENT_TYPE_IMAGE,
	EVENT_TYPE_ADD_MAP_SIGNAL,
	EVENT_TYPE_CLEAR_MAP_SIGNAL,
	EVENT_TYPE_SET_MESSAGE_POSITION,
	EVENT_TYPE_ADJUST_MESSAGE_POSITION,
	EVENT_TYPE_SET_CENTER_MAP_POSITION,
	EVENT_TYPE_QUEST_BUTTON,
	EVENT_TYPE_QUEST_BUTTON_CLOSE,
	EVENT_TYPE_SLEEP,
	EVENT_TYPE_SET_CAMERA,
	EVENT_TYPE_BLEND_CAMERA,
	EVENT_TYPE_RESTORE_CAMERA,
	EVENT_TYPE_FADE_OUT,
	EVENT_TYPE_FADE_IN,
	EVENT_TYPE_WHITE_OUT,
	EVENT_TYPE_WHITE_IN,
	EVENT_TYPE_CLEAR_TEXT,
	EVENT_TYPE_TEXT_HORIZONTAL_ALIGN_CENTER,
	EVENT_TYPE_TITLE_IMAGE,
	EVENT_TYPE_RUN_CINEMA,
	EVENT_TYPE_DUNGEON_RESULT,
	EVENT_TYPE_ITEM_NAME,
	EVENT_TYPE_MONSTER_NAME,
	EVENT_TYPE_COLOR256,
	EVENT_TYPE_WINDOW_SIZE,
	EVENT_TYPE_INPUT,
	EVENT_TYPE_CONFIRM_WAIT,
	EVENT_TYPE_END_CONFIRM_WAIT,
	EVENT_TYPE_INSERT_IMAGE,
	EVENT_TYPE_INSERT_ITEM_TOOLTIP_BY_CELL,
	EVENT_TYPE_SELECT_ITEM,
}


class STextLine extends RefCounted:
	var ixLocal: int = 0
	var iyLocal: int = 0
	var text: String = ""
	var color: Color = Color(1.0, 1.0, 1.0, 1.0)
	var align_center: bool = false
	var pos: Vector2 = Vector2.ZERO


class TArg extends RefCounted:
	var strName: String = ""
	var strValue: String = ""

	func _init(n: String = "", v: String = "") -> void:
		strName = n
		strValue = v


class TCmd extends RefCounted:
	var name: String = ""
	var argList: Array = []

	func _init(n: String = "", args: Array = []) -> void:
		name = n
		argList = args


class ScriptGroup extends RefCounted:
	var _cmds: Array = []
	var _cursor: int = 0

	func Create(src: String) -> bool:
		_cmds.clear()
		_cursor = 0
		var i: int = 0
		var n: int = src.length()
		while i < n:
			var ch: String = src.substr(i, 1)
			if ch == "[":
				var close_idx: int = src.find("]", i + 1)
				if close_idx == -1:
					return false
				var inside: String = src.substr(i + 1, close_idx - i - 1).strip_edges()
				i = close_idx + 1
				if inside.is_empty():
					continue
				var space_idx: int = inside.find(" ")
				var cmd_name: String = inside
				var arg_str: String = ""
				if space_idx != -1:
					cmd_name = inside.substr(0, space_idx).strip_edges()
					arg_str = inside.substr(space_idx + 1).strip_edges()
				var args: Array = []
				if not arg_str.is_empty():
					var tokens: PackedStringArray = arg_str.split("|")
					for tok in tokens:
						var t: String = tok.strip_edges()
						if t.is_empty():
							continue
						var semi: int = t.find(";")
						if semi != -1:
							args.append(TArg.new(t.substr(0, semi).strip_edges(), t.substr(semi + 1).strip_edges()))
						else:
							args.append(TArg.new("value", t))
				_cmds.append(TCmd.new(cmd_name, args))
			elif ch == "\r" or ch == "\n":
				i += 1
			else:
				_cmds.append(TCmd.new("LETTER", [TArg.new("value", ch)]))
				i += 1
		return true

	func ReadCmd() -> TCmd:
		if _cursor >= _cmds.size():
			return null
		return _cmds[_cursor]

	func GetCmd() -> TCmd:
		if _cursor >= _cmds.size():
			return null
		var c: TCmd = _cmds[_cursor]
		_cursor += 1
		return c

	func HasMore() -> bool:
		return _cursor < _cmds.size()


class SEventSet extends RefCounted:
	var ix: int = 0
	var iy: int = 0
	var iWidth: int = 0
	var iyLocal: int = 0
	var isLock: bool = false
	var lLastDelayTime: int = 0
	var iCurrentLetter: int = 0
	var CurrentColor: Color = Color(1.0, 1.0, 1.0, 1.0)
	var strCurrentLine: String = ""
	var pCurrentTextLine: STextLine = null
	var ScriptTextLineList: Array = []
	var isConfirmWait: bool = false
	var pConfirmTimeTextLine: STextLine = null
	var iConfirmEndTime: int = 0
	var scriptGroup: ScriptGroup = ScriptGroup.new()
	var szFileName: String = ""
	var iVisibleStartLine: int = 0
	var iVisibleLineCount: int = CPythonEventManager.BOX_VISIBLE_LINE_COUNT
	var iTotalLineCount: int = 0
	var iAdjustLine: int = 0
	var DiffuseColor: Color = Color(1.0, 1.0, 1.0, 1.0)
	var lWaitingTime: int = CPythonEventManager.NORMAL_WAITING_TIME
	var iRestrictedCharacterCount: int = 30
	var nAnswer: int = 0
	var isTextCenterMode: bool = false
	var isWaitFlag: bool = false
	var poEventHandler: Variant = null
	var _lastUpdateMsec: int = 0


static var _instance: CPythonEventManager = null

var EventTypeMap: Dictionary = {}
var m_EventSetVector: Array = []
var m_isQuestConfirmWait: bool = false
var m_poInterface: Variant = null
var m_strLeftTimeString: String = "Left Time : %d sec"


static func Instance() -> CPythonEventManager:
	if _instance == null:
		_instance = CPythonEventManager.new()
	return _instance


static func _get_argument(arg_name: String, arg_list: Array) -> String:
	for i in range(arg_list.size()):
		var a: TArg = arg_list[i]
		if a.strName == arg_name:
			return a.strValue
	return ""


static func _call_handler(handler: Variant, method_name: String, args: Array = []) -> void:
	if handler == null:
		return
	if handler is Object and handler.has_method(method_name):
		handler.callv(method_name, args)


# PythonEventManager.cpp:1185 CPythonEventManager::CPythonEventManager
func _init() -> void:
	EventTypeMap = {
		"LETTER": EEventType.EVENT_TYPE_LETTER,
		"COLOR": EEventType.EVENT_TYPE_COLOR,
		"DELAY": EEventType.EVENT_TYPE_DELAY,
		"ENTER": EEventType.EVENT_TYPE_ENTER,
		"WAIT": EEventType.EVENT_TYPE_WAIT,
		"CLEAR": EEventType.EVENT_TYPE_CLEAR,
		"QUESTION": EEventType.EVENT_TYPE_QUESTION,
		"NEXT": EEventType.EVENT_TYPE_NEXT,
		"DONE": EEventType.EVENT_TYPE_DONE,
		"LEFTIMAGE": EEventType.EVENT_TYPE_LEFT_IMAGE,
		"TOPIMAGE": EEventType.EVENT_TYPE_TOP_IMAGE,
		"BGIMAGE": EEventType.EVENT_TYPE_BACKGROUND_IMAGE,
		"IMAGE": EEventType.EVENT_TYPE_IMAGE,
		"ADDMAPSIGNAL": EEventType.EVENT_TYPE_ADD_MAP_SIGNAL,
		"CLEARMAPSIGNAL": EEventType.EVENT_TYPE_CLEAR_MAP_SIGNAL,
		"SETMSGPOS": EEventType.EVENT_TYPE_SET_MESSAGE_POSITION,
		"ADJMSGPOS": EEventType.EVENT_TYPE_ADJUST_MESSAGE_POSITION,
		"SETCMAPPOS": EEventType.EVENT_TYPE_SET_CENTER_MAP_POSITION,
		"QUESTBUTTON": EEventType.EVENT_TYPE_QUEST_BUTTON,
		"QUESTBUTTON_CLOSE": EEventType.EVENT_TYPE_QUEST_BUTTON_CLOSE,
		"SLEEP": EEventType.EVENT_TYPE_SLEEP,
		"SET_CAMERA": EEventType.EVENT_TYPE_SET_CAMERA,
		"BLEND_CAMERA": EEventType.EVENT_TYPE_BLEND_CAMERA,
		"RESTORE_CAMERA": EEventType.EVENT_TYPE_RESTORE_CAMERA,
		"FADE_OUT": EEventType.EVENT_TYPE_FADE_OUT,
		"FADE_IN": EEventType.EVENT_TYPE_FADE_IN,
		"WHITE_OUT": EEventType.EVENT_TYPE_WHITE_OUT,
		"WHITE_IN": EEventType.EVENT_TYPE_WHITE_IN,
		"CLEAR_TEXT": EEventType.EVENT_TYPE_CLEAR_TEXT,
		"TEXT_HORIZONTAL_ALIGN_CENTER": EEventType.EVENT_TYPE_TEXT_HORIZONTAL_ALIGN_CENTER,
		"TITLE_IMAGE": EEventType.EVENT_TYPE_TITLE_IMAGE,
		"RUN_CINEMA": EEventType.EVENT_TYPE_RUN_CINEMA,
		"DUNGEON_RESULT": EEventType.EVENT_TYPE_DUNGEON_RESULT,
		"ITEM": EEventType.EVENT_TYPE_ITEM_NAME,
		"MOB": EEventType.EVENT_TYPE_MONSTER_NAME,
		"COLOR256": EEventType.EVENT_TYPE_COLOR256,
		"WINDOW_SIZE": EEventType.EVENT_TYPE_WINDOW_SIZE,
		"INPUT": EEventType.EVENT_TYPE_INPUT,
		"CONFIRM_WAIT": EEventType.EVENT_TYPE_CONFIRM_WAIT,
		"END_CONFIRM_WAIT": EEventType.EVENT_TYPE_END_CONFIRM_WAIT,
		"INSERT_IMAGE": EEventType.EVENT_TYPE_INSERT_IMAGE,
		"INSERT_ITEM_TOOLTIP_BY_CELL": EEventType.EVENT_TYPE_INSERT_ITEM_TOOLTIP_BY_CELL,
		"SELECT_ITEM": EEventType.EVENT_TYPE_SELECT_ITEM,
	}


# PythonEventManager.cpp:74 CPythonEventManager::__InitEventSet
func __InitEventSet(rEventSet: SEventSet) -> void:
	rEventSet.ix = 0
	rEventSet.iy = 0
	rEventSet.iWidth = 0
	rEventSet.iyLocal = 0
	rEventSet.isLock = false
	rEventSet.lLastDelayTime = 0
	rEventSet.iCurrentLetter = 0
	rEventSet.CurrentColor = Color(1.0, 1.0, 1.0, 1.0)
	rEventSet.strCurrentLine = ""
	rEventSet.pCurrentTextLine = null
	rEventSet.ScriptTextLineList.clear()
	rEventSet.isConfirmWait = false
	rEventSet.pConfirmTimeTextLine = null
	rEventSet.iConfirmEndTime = 0
	rEventSet.DiffuseColor = Color(1.0, 1.0, 1.0, 1.0)
	rEventSet.lWaitingTime = NORMAL_WAITING_TIME
	rEventSet.iRestrictedCharacterCount = 30
	rEventSet.iVisibleStartLine = 0
	rEventSet.iVisibleLineCount = BOX_VISIBLE_LINE_COUNT
	rEventSet.iTotalLineCount = 0
	rEventSet.iAdjustLine = 0
	rEventSet.isTextCenterMode = false
	rEventSet.isWaitFlag = false
	rEventSet._lastUpdateMsec = Time.get_ticks_msec()
	__InsertLine(rEventSet)


# PythonEventManager.cpp:228 CPythonEventManager::GetEmptyEventSetSlot
func GetEmptyEventSetSlot() -> int:
	for i in range(m_EventSetVector.size()):
		if m_EventSetVector[i] == null:
			return i
	m_EventSetVector.append(null)
	return m_EventSetVector.size() - 1


# PythonEventManager.cpp:1158 CPythonEventManager::CheckEventSetIndex
func CheckEventSetIndex(iIndex: int) -> bool:
	return iIndex >= 0 and iIndex < m_EventSetVector.size()


func _get_event_set(iIndex: int) -> SEventSet:
	if not CheckEventSetIndex(iIndex):
		return null
	return m_EventSetVector[iIndex]


# PythonEventManager.cpp:111 CPythonEventManager::RegisterEventSet
func RegisterEventSet(c_szFileName: String) -> int:
	var script_text: String = pack.Get(c_szFileName)
	if script_text.is_empty():
		return -1
	var pEventSet: SEventSet = SEventSet.new()
	if not pEventSet.scriptGroup.Create(script_text):
		return -1
	pEventSet.szFileName = c_szFileName
	pEventSet.poEventHandler = null
	__InitEventSet(pEventSet)
	var slot: int = GetEmptyEventSetSlot()
	m_EventSetVector[slot] = pEventSet
	return slot


# PythonEventManager.cpp:146 CPythonEventManager::RegisterEventSetFromString
func RegisterEventSetFromString(strScript: String) -> int:
	var pEventSet: SEventSet = SEventSet.new()
	if not pEventSet.scriptGroup.Create(strScript):
		return -1
	pEventSet.szFileName = ""
	pEventSet.poEventHandler = null
	__InitEventSet(pEventSet)

	var first_cmd: TCmd = pEventSet.scriptGroup.ReadCmd()
	if first_cmd != null:
		var parsed: Array = GetScriptEventIndex(first_cmd.name)
		if bool(parsed[0]) and int(parsed[2]) == EEventType.EVENT_TYPE_RUN_CINEMA:
			var file_name: String = _get_argument("value", first_cmd.argList)
			return RegisterEventSet(file_name)

	var slot: int = GetEmptyEventSetSlot()
	m_EventSetVector[slot] = pEventSet
	return slot


# PythonEventManager.cpp:191 CPythonEventManager::ClearEventSeti
func ClearEventSeti(iIndex: int) -> void:
	if not CheckEventSetIndex(iIndex):
		return
	m_EventSetVector[iIndex] = null


# PythonEventManager.cpp:242 CPythonEventManager::SetRestrictedCount
func SetRestrictedCount(iIndex: int, iCount: int) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	pEventSet.iRestrictedCharacterCount = iCount


# PythonEventManager.cpp:257 CPythonEventManager::SetEventHandler
func SetEventHandler(iIndex: int, poEventHandler: Variant) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	pEventSet.poEventHandler = poEventHandler


# PythonEventManager.cpp:272 CPythonEventManager::GetEventSetLocalYPosition
func GetEventSetLocalYPosition(iIndex: int) -> int:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return 0
	return pEventSet.iyLocal


# PythonEventManager.cpp:284 CPythonEventManager::AddEventSetLocalYPosition
func AddEventSetLocalYPosition(iIndex: int, iAddValue: int) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	pEventSet.iyLocal += iAddValue


# PythonEventManager.cpp:296 CPythonEventManager::InsertText
func InsertText(iIndex: int, c_szText: String, iX_pos: int = 0) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	pEventSet.strCurrentLine = c_szText
	if pEventSet.pCurrentTextLine != null:
		pEventSet.pCurrentTextLine.text = c_szText
		if iX_pos == 0:
			pEventSet.pCurrentTextLine.align_center = true
	__InsertLine(pEventSet, false, iX_pos)


# PythonEventManager.cpp:319 CPythonEventManager::UpdateEventSet
func UpdateEventSet(iIndex: int, ix: int, iy: int) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	pEventSet.ix = ix
	pEventSet.iy = iy
	RefreshLinePosition(pEventSet)

	if pEventSet.isConfirmWait and pEventSet.pConfirmTimeTextLine != null:
		var left_time: int = maxi(0, pEventSet.iConfirmEndTime - int(Time.get_ticks_msec() / 1000))
		pEventSet.pConfirmTimeTextLine.text = m_strLeftTimeString % left_time

	if pEventSet.isWaitFlag:
		return

	var now: int = Time.get_ticks_msec()
	var elapsed: int = maxi(16, now - pEventSet._lastUpdateMsec)
	pEventSet._lastUpdateMsec = now

	pEventSet.lLastDelayTime = maxi(0, pEventSet.lLastDelayTime - elapsed)
	var guard: int = 0
	while elapsed > 0 and guard < 4096:
		guard += 1
		pEventSet.lLastDelayTime -= elapsed
		if pEventSet.lLastDelayTime <= 0:
			elapsed = -pEventSet.lLastDelayTime
			if elapsed <= 0:
				break
			ProcessEventSet(pEventSet)
			if pEventSet.isLock or pEventSet.isWaitFlag:
				break
			if pEventSet.lLastDelayTime < 0:
				pEventSet.lLastDelayTime = 0
				break
		else:
			break


# PythonEventManager.cpp:369 CPythonEventManager::SetEventSetWidth
func SetEventSetWidth(iIndex: int, iWidth: int) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	pEventSet.iWidth = iWidth


# PythonEventManager.cpp:381 CPythonEventManager::ProcessEventSet
func ProcessEventSet(pEventSet: SEventSet) -> void:
	if pEventSet.isLock:
		return
	var cmd: TCmd = pEventSet.scriptGroup.GetCmd()
	if cmd == null:
		pEventSet.isLock = true
		return
	var parsed: Array = GetScriptEventIndex(cmd.name)
	if not bool(parsed[0]):
		return
	var pos: int = int(parsed[1])
	var event_type: int = int(parsed[2])

	match event_type:
		EEventType.EVENT_TYPE_LETTER:
			var val: String = _get_argument("value", cmd.argList)
			pEventSet.strCurrentLine += val
			if pEventSet.pCurrentTextLine != null:
				pEventSet.pCurrentTextLine.text = pEventSet.strCurrentLine
				pEventSet.pCurrentTextLine.color = pEventSet.CurrentColor
			pEventSet.iCurrentLetter += val.length()
			if pEventSet.iCurrentLetter >= pEventSet.iRestrictedCharacterCount:
				__InsertLine(pEventSet)
			pEventSet.lLastDelayTime = pEventSet.lWaitingTime

		EEventType.EVENT_TYPE_DELAY:
			if pos == EVENT_POSITION_START:
				pEventSet.lWaitingTime = _get_argument("value", cmd.argList).to_int()
			else:
				pEventSet.lWaitingTime = NORMAL_WAITING_TIME

		EEventType.EVENT_TYPE_COLOR:
			if pos == EVENT_POSITION_START:
				pEventSet.CurrentColor = Color(
					_get_argument("r", cmd.argList).to_float(),
					_get_argument("g", cmd.argList).to_float(),
					_get_argument("b", cmd.argList).to_float(),
					1.0
				)
			else:
				pEventSet.CurrentColor = Color(1.0, 1.0, 1.0, 1.0)

		EEventType.EVENT_TYPE_COLOR256:
			if pos == EVENT_POSITION_START:
				pEventSet.CurrentColor = Color(
					_get_argument("r", cmd.argList).to_float() / 255.0,
					_get_argument("g", cmd.argList).to_float() / 255.0,
					_get_argument("b", cmd.argList).to_float() / 255.0,
					1.0
				)
			else:
				pEventSet.CurrentColor = Color(1.0, 1.0, 1.0, 1.0)

		EEventType.EVENT_TYPE_ENTER:
			__InsertLine(pEventSet)

		EEventType.EVENT_TYPE_WAIT:
			pEventSet.iyLocal = 0
			pEventSet.isLock = true

		EEventType.EVENT_TYPE_NEXT:
			MakeNextButton(pEventSet, BUTTON_TYPE_NEXT)
			pEventSet.iAdjustLine += 2

		EEventType.EVENT_TYPE_DONE:
			MakeNextButton(pEventSet, BUTTON_TYPE_DONE)
			_call_handler(pEventSet.poEventHandler, "DoneEvent", [])
			pEventSet.iAdjustLine += 2

		EEventType.EVENT_TYPE_CLEAR, EEventType.EVENT_TYPE_CLEAR_TEXT:
			ClearLine(pEventSet)

		EEventType.EVENT_TYPE_QUESTION:
			MakeQuestion(pEventSet, cmd.argList)

		EEventType.EVENT_TYPE_LEFT_IMAGE:
			_call_handler(pEventSet.poEventHandler, "OnLeftImage", [_get_argument("src", cmd.argList)])

		EEventType.EVENT_TYPE_TOP_IMAGE:
			_call_handler(pEventSet.poEventHandler, "OnTopImage", [_get_argument("src", cmd.argList)])

		EEventType.EVENT_TYPE_BACKGROUND_IMAGE:
			_call_handler(pEventSet.poEventHandler, "OnBackgroundImage", [_get_argument("src", cmd.argList)])

		EEventType.EVENT_TYPE_IMAGE:
			_call_handler(pEventSet.poEventHandler, "OnImage", [
				_get_argument("x", cmd.argList).to_int(),
				_get_argument("y", cmd.argList).to_int(),
				_get_argument("src", cmd.argList),
			])

		EEventType.EVENT_TYPE_INSERT_ITEM_TOOLTIP_BY_CELL:
			var win_type: int = _get_argument("window_type", cmd.argList).to_int()
			var cell: int = _get_argument("cell", cmd.argList).to_int()
			_call_handler(pEventSet.poEventHandler, "OnInsertImageShowItemToolTipByCell", [win_type, cell])
			pEventSet.iAdjustLine += 2

		EEventType.EVENT_TYPE_INSERT_IMAGE:
			var image_file: String = _get_argument("image_name", cmd.argList)
			var title: String = _get_argument("title", cmd.argList)
			var desc: String = _get_argument("desc", cmd.argList)
			var idx: int = _get_argument("index", cmd.argList).to_int()
			var total: int = _get_argument("total", cmd.argList).to_int()
			if image_file.is_empty():
				var img_type: String = _get_argument("image_type", cmd.argList)
				var item_idx: int = _get_argument("idx", cmd.argList).to_int()
				_call_handler(pEventSet.poEventHandler, "OnInsertItemIcon", [img_type, item_idx, title, desc, idx, total])
			else:
				_call_handler(pEventSet.poEventHandler, "OnInsertImage", [image_file, title, title, desc, idx, total])
			pEventSet.iAdjustLine += 2

		EEventType.EVENT_TYPE_QUEST_BUTTON_CLOSE:
			_call_handler(m_poInterface, "BINARY_ClearQuest", [_get_argument("idx", cmd.argList).to_int()])

		EEventType.EVENT_TYPE_QUEST_BUTTON:
			var c_rstType: String = _get_argument("icon_type", cmd.argList)
			var c_rstFile: String = _get_argument("icon_name", cmd.argList)
			var idx: int = _get_argument("idx", cmd.argList).to_int()
			var qname: String = _get_argument("name", cmd.argList)
			if c_rstFile.is_empty():
				_call_handler(m_poInterface, "RecvQuest", [idx, qname])
			else:
				_call_handler(m_poInterface, "BINARY_RecvQuest", [idx, qname, c_rstType, c_rstFile])

		EEventType.EVENT_TYPE_SLEEP:
			pEventSet.lLastDelayTime = _get_argument("value", cmd.argList).to_int()

		EEventType.EVENT_TYPE_FADE_OUT:
			_call_handler(pEventSet.poEventHandler, "FadeOut", [_get_argument("speed", cmd.argList).to_float()])
			pEventSet.isWaitFlag = true

		EEventType.EVENT_TYPE_FADE_IN:
			_call_handler(pEventSet.poEventHandler, "FadeIn", [_get_argument("speed", cmd.argList).to_float()])
			pEventSet.isWaitFlag = true

		EEventType.EVENT_TYPE_WHITE_OUT:
			_call_handler(pEventSet.poEventHandler, "WhiteOut", [_get_argument("speed", cmd.argList).to_float()])
			pEventSet.isWaitFlag = true

		EEventType.EVENT_TYPE_WHITE_IN:
			_call_handler(pEventSet.poEventHandler, "WhiteIn", [_get_argument("speed", cmd.argList).to_float()])
			pEventSet.isWaitFlag = true

		EEventType.EVENT_TYPE_TEXT_HORIZONTAL_ALIGN_CENTER:
			pEventSet.isTextCenterMode = true
			if pEventSet.pCurrentTextLine != null:
				pEventSet.pCurrentTextLine.align_center = true

		EEventType.EVENT_TYPE_TITLE_IMAGE:
			_call_handler(pEventSet.poEventHandler, "OnTitleImage", [_get_argument("src", cmd.argList)])

		EEventType.EVENT_TYPE_DUNGEON_RESULT:
			_call_handler(m_poInterface, "ShowDungeonResult", [
				_get_argument("killstone_count", cmd.argList).to_int(),
				_get_argument("killmob_count", cmd.argList).to_int(),
				_get_argument("find_hidden", cmd.argList).to_int(),
				_get_argument("hidden_total", cmd.argList).to_int(),
				_get_argument("use_potion", cmd.argList).to_int(),
				_get_argument("is_revived", cmd.argList).to_int(),
				_get_argument("killallmob", cmd.argList).to_int(),
				_get_argument("total_time", cmd.argList).to_int(),
				_get_argument("bonus_exp", cmd.argList).to_int(),
			])

		EEventType.EVENT_TYPE_ITEM_NAME:
			var vnum: int = _get_argument("value", cmd.argList).to_int()
			var item_name: String = ""
			var item_mod: Variant = load("res://modules/item.gd")
			if item_mod != null and item_mod.has_method("SelectItem") and item_mod.has_method("GetItemName"):
				item_mod.call("SelectItem", vnum)
				item_name = str(item_mod.call("GetItemName"))
			if not item_name.is_empty():
				pEventSet.strCurrentLine += item_name
				if pEventSet.pCurrentTextLine != null:
					pEventSet.pCurrentTextLine.text = pEventSet.strCurrentLine
					pEventSet.pCurrentTextLine.color = Color(1.0, 0.2, 0.2, 1.0)
				pEventSet.iCurrentLetter += item_name.length()
				if pEventSet.iCurrentLetter >= pEventSet.iRestrictedCharacterCount:
					__InsertLine(pEventSet)
				pEventSet.lLastDelayTime = pEventSet.lWaitingTime

		EEventType.EVENT_TYPE_MONSTER_NAME:
			var mob_vnum: int = _get_argument("value", cmd.argList).to_int()
			var mob_name: String = ""
			var nonplayer_mod: Variant = load("res://modules/nonplayer.gd")
			if nonplayer_mod != null and nonplayer_mod.has_method("GetMonsterName"):
				mob_name = str(nonplayer_mod.call("GetMonsterName", mob_vnum))
			if not mob_name.is_empty():
				pEventSet.strCurrentLine += mob_name
				if pEventSet.pCurrentTextLine != null:
					pEventSet.pCurrentTextLine.text = pEventSet.strCurrentLine
				pEventSet.iCurrentLetter += mob_name.length()
				if pEventSet.iCurrentLetter >= pEventSet.iRestrictedCharacterCount:
					__InsertLine(pEventSet)
				pEventSet.lLastDelayTime = pEventSet.lWaitingTime

		EEventType.EVENT_TYPE_WINDOW_SIZE:
			_call_handler(pEventSet.poEventHandler, "OnSize", [
				_get_argument("width", cmd.argList).to_int(),
				_get_argument("height", cmd.argList).to_int(),
			])

		EEventType.EVENT_TYPE_INPUT:
			__InsertLine(pEventSet)
			_call_handler(pEventSet.poEventHandler, "OnInput", [])

		EEventType.EVENT_TYPE_CONFIRM_WAIT:
			var timeout: int = _get_argument("timeout", cmd.argList).to_int()
			pEventSet.isConfirmWait = true
			pEventSet.pConfirmTimeTextLine = pEventSet.pCurrentTextLine
			pEventSet.iConfirmEndTime = int(Time.get_ticks_msec() / 1000) + timeout
			__InsertLine(pEventSet, true)
			MakeNextButton(pEventSet, BUTTON_TYPE_CANCEL)

		EEventType.EVENT_TYPE_END_CONFIRM_WAIT:
			for i in range(m_EventSetVector.size()):
				var pSet: SEventSet = m_EventSetVector[i]
				if pSet == null or not pSet.isConfirmWait:
					continue
				pSet.isConfirmWait = false
				pSet.pConfirmTimeTextLine = null
				pSet.iConfirmEndTime = 0
				_call_handler(pSet.poEventHandler, "CloseSelf", [])

		EEventType.EVENT_TYPE_SELECT_ITEM:
			_call_handler(m_poInterface, "BINARY_OpenSelectItemWindow", [])


# PythonEventManager.cpp:832 CPythonEventManager::RenderEventSet
func RenderEventSet(iIndex: int) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return


# PythonEventManager.cpp:866 CPythonEventManager::Skip
func Skip(iIndex: int) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	if pEventSet.isLock:
		pEventSet.lLastDelayTime = 0
		pEventSet.isLock = false
	else:
		pEventSet.lLastDelayTime = -1000


# PythonEventManager.cpp:885 CPythonEventManager::IsWait
func IsWait(iIndex: int) -> bool:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return false
	return pEventSet.isLock


# PythonEventManager.cpp:899 CPythonEventManager::EndEventProcess
func EndEventProcess(iIndex: int) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	pEventSet.isWaitFlag = false


# PythonEventManager.cpp:913 CPythonEventManager::MakeNextButton
func MakeNextButton(pEventSet: SEventSet, iButtonType: int) -> void:
	__AddSpace(pEventSet, LINE_TEMP + 5)
	_call_handler(pEventSet.poEventHandler, "MakeNextButton", [iButtonType])


# PythonEventManager.cpp:919 CPythonEventManager::MakeQuestion
func MakeQuestion(pEventSet: SEventSet, rArgumentList: Array) -> void:
	if rArgumentList.is_empty():
		return
	_call_handler(pEventSet.poEventHandler, "MakeQuestion", [rArgumentList.size()])
	pEventSet.nAnswer = rArgumentList.size()
	for i in range(rArgumentList.size()):
		var arg: TArg = rArgumentList[i]
		_call_handler(pEventSet.poEventHandler, "AppendQuestion", [arg.strValue, i])


# PythonEventManager.cpp:938 CPythonEventManager::SelectAnswer
func SelectAnswer(iIndex: int, iAnswer: int) -> void:
	if not CheckEventSetIndex(iIndex):
		return
	var net_cls: Variant = load("res://engine/userinterface/c_python_network_stream.gd")
	if net_cls != null and net_cls.has_method("Instance"):
		var stream: Object = net_cls.call("Instance")
		if stream != null and stream.has_method("SendScriptAnswerPacket"):
			stream.call("SendScriptAnswerPacket", iAnswer)


# PythonEventManager.cpp:948 CPythonEventManager::SetVisibleStartLine
func SetVisibleStartLine(iIndex: int, iStartLine: int) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	if iStartLine < 0 or iStartLine > pEventSet.ScriptTextLineList.size():
		return
	pEventSet.iVisibleStartLine = iStartLine


# PythonEventManager.cpp:961 CPythonEventManager::SetVisibleLineCount
func SetVisibleLineCount(iIndex: int, iLineCount: int) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	pEventSet.iVisibleLineCount = iLineCount


# PythonEventManager.cpp:971 CPythonEventManager::GetVisibleStartLine
func GetVisibleStartLine(iIndex: int) -> int:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return 0
	return pEventSet.iVisibleStartLine


# PythonEventManager.cpp:980 CPythonEventManager::GetLineCount
func GetLineCount(iIndex: int) -> int:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return 0
	return pEventSet.ScriptTextLineList.size() + pEventSet.iAdjustLine


# PythonEventManager.cpp:989 CPythonEventManager::SetFontColor
func SetFontColor(iIndex: int, fR: float, fG: float, fB: float, fA: float) -> void:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return
	pEventSet.DiffuseColor = Color(fR, fG, fB, fA)


# PythonEventManager.cpp:1004 CPythonEventManager::GetTotalLineCount
func GetTotalLineCount(iIndex: int) -> int:
	var pEventSet: SEventSet = _get_event_set(iIndex)
	if pEventSet == null:
		return 0
	return pEventSet.iTotalLineCount


# PythonEventManager.cpp:1017 CPythonEventManager::ClearLine
func ClearLine(pEventSet: SEventSet) -> void:
	if pEventSet == null:
		return
	pEventSet.pCurrentTextLine = null
	pEventSet.ScriptTextLineList.clear()
	__InsertLine(pEventSet)


# PythonEventManager.cpp:1039 CPythonEventManager::__InsertLine
func __InsertLine(rEventSet: SEventSet, isCenter: bool = false, iX_pos: int = 0) -> void:
	if rEventSet.pCurrentTextLine != null:
		var kLine: STextLine = rEventSet.pCurrentTextLine
		if kLine.align_center:
			kLine.ixLocal = int(rEventSet.iWidth / 2)
			kLine.iyLocal = rEventSet.iyLocal
		else:
			kLine.ixLocal = (iX_pos - 20) if iX_pos != 0 else 0
			kLine.iyLocal = rEventSet.iyLocal
		rEventSet.ScriptTextLineList.append(kLine)
		rEventSet.iTotalLineCount += 1
		__AddSpace(rEventSet, LINE_TEMP)

	var next_line: STextLine = STextLine.new()
	next_line.color = rEventSet.CurrentColor
	next_line.text = ""
	next_line.align_center = (rEventSet.isTextCenterMode or isCenter)
	next_line.pos = Vector2(
		float(rEventSet.ix + (int(rEventSet.iWidth / 2) if next_line.align_center else 0)),
		float(rEventSet.iy + rEventSet.iyLocal)
	)
	rEventSet.pCurrentTextLine = next_line
	rEventSet.iCurrentLetter = 0
	rEventSet.strCurrentLine = ""


# PythonEventManager.cpp:1113 CPythonEventManager::RefreshLinePosition
func RefreshLinePosition(pEventSet: SEventSet) -> void:
	for i in range(pEventSet.ScriptTextLineList.size()):
		var kLine: STextLine = pEventSet.ScriptTextLineList[i]
		kLine.pos = Vector2(float(pEventSet.ix + kLine.ixLocal), float(pEventSet.iy + kLine.iyLocal))
	if pEventSet.pCurrentTextLine != null:
		var ixTextPos: int = pEventSet.ix + (int(pEventSet.iWidth / 2) if pEventSet.pCurrentTextLine.align_center else 0)
		pEventSet.pCurrentTextLine.pos = Vector2(float(ixTextPos), float(pEventSet.iy + pEventSet.iyLocal))


# PythonEventManager.cpp:1138 CPythonEventManager::__AddSpace
func __AddSpace(rEventSet: SEventSet, iSpace: int) -> void:
	rEventSet.iyLocal += iSpace


# PythonEventManager.cpp:1143 CPythonEventManager::GetScriptEventIndex
func GetScriptEventIndex(c_szName: String) -> Array:
	var pos: int = EVENT_POSITION_START
	var event_name: String = c_szName
	if c_szName.begins_with("/"):
		pos = EVENT_POSITION_END
		event_name = c_szName.substr(1)
	if not EventTypeMap.has(event_name):
		return [false, pos, -1]
	return [true, pos, int(EventTypeMap[event_name])]


# PythonEventManager.cpp:1169 CPythonEventManager::Destroy
func Destroy() -> void:
	m_EventSetVector.clear()


# PythonEventManager.cpp:1176 CPythonEventManager::SetInterfaceWindow
func SetInterfaceWindow(poInterface: Variant) -> void:
	m_poInterface = poInterface


# PythonEventManager.cpp:1181 CPythonEventManager::SetLeftTimeString
func SetLeftTimeString(c_szString: String) -> void:
	m_strLeftTimeString = c_szString
