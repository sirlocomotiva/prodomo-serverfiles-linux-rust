## Port of CPythonTextTail (client/source/UserInterface/PythonTextTail.cpp).
class_name CPythonTextTail
extends RefCounted

static var _instance: CPythonTextTail = null

var _character_tails: Dictionary = {}  # vid (int) -> Dictionary
var _item_tails: Dictionary = {}       # vid (int) -> Dictionary
var _chat_tails: Dictionary = {}       # vid (int) -> Dictionary
var _info_tails: Dictionary = {}       # vid (int) -> Dictionary
var _showing_character_vids: Array[int] = []
var _showing_item_vids: Array[int] = []
var _selected_item_vid: int = 0
var _pk_title_enabled: bool = true
var _living_time_ms: int = 5000


static func Instance() -> CPythonTextTail:
	if _instance == null:
		_instance = CPythonTextTail.new()
	return _instance


# PythonTextTail.cpp:950 CPythonTextTail::Clear
func Clear() -> void:
	_character_tails.clear()
	_item_tails.clear()
	_chat_tails.clear()
	_info_tails.clear()
	_showing_character_vids.clear()
	_showing_item_vids.clear()
	_selected_item_vid = 0


# PythonTextTail.cpp:135 CPythonTextTail::UpdateAllTextTail
func UpdateAllTextTail() -> void:
	var now_ms := Time.get_ticks_msec()
	var expired_chat: Array[int] = []
	for vid_v in _chat_tails.keys():
		var vid: int = int(vid_v)
		var entry: Dictionary = _chat_tails[vid]
		if now_ms >= int(entry.get("end_time_ms", 0)):
			expired_chat.append(vid)
	for vid in expired_chat:
		_chat_tails.erase(vid)


# PythonTextTail.cpp:150 CPythonTextTail::UpdateShowingTextTail
func UpdateShowingTextTail() -> void:
	for vid in _showing_character_vids:
		if _character_tails.has(vid):
			var tail: Dictionary = _character_tails[vid]
			tail["updated"] = true
	for vid in _showing_item_vids:
		if _item_tails.has(vid):
			var tail: Dictionary = _item_tails[vid]
			tail["updated"] = true


# PythonTextTail.cpp:175 CPythonTextTail::Render
func Render() -> void:
	# 2D overlay rendering is handled by the UI/3D label bridge when attached.
	pass


# PythonTextTail.cpp:445 CPythonTextTail::RegisterCharacterTextTail
func RegisterCharacterTextTail(dwGuildID: int, dwVirtualID: int, color: Color = Color.WHITE, fAddHeight: float = 10.0, iNewIsGuildName: int = 0) -> void:
	_character_tails[dwVirtualID] = {
		"vid": dwVirtualID,
		"guild_id": dwGuildID,
		"guild_name_flag": iNewIsGuildName,
		"color": color,
		"add_height": fAddHeight,
		"x": 0.0,
		"y": 0.0,
		"z": 0.0,
		"width": 80.0,
		"height": 18.0,
		"title": "",
		"title_color": Color.WHITE,
		"level": "",
		"name": "",
		"updated": false,
	}


# PythonTextTail.cpp:520 CPythonTextTail::RegisterItemTextTail
func RegisterItemTextTail(dwVirtualID: int, c_szText: String, x: float = 0.0, y: float = 0.0, z: float = 0.0) -> void:
	_item_tails[dwVirtualID] = {
		"vid": dwVirtualID,
		"text": c_szText,
		"x": x,
		"y": y,
		"z": z,
		"width": maxf(40.0, float(c_szText.length()) * 7.0),
		"height": 18.0,
		"selected": false,
		"updated": false,
	}


# PythonTextTail.cpp:555 CPythonTextTail::RegisterChatTail
func RegisterChatTail(dwVirtualID: int, c_szChat: String) -> void:
	_chat_tails[dwVirtualID] = {
		"vid": dwVirtualID,
		"text": c_szChat,
		"end_time_ms": Time.get_ticks_msec() + _living_time_ms,
	}


# PythonTextTail.cpp:585 CPythonTextTail::RegisterInfoTail
func RegisterInfoTail(dwVirtualID: int, c_szChat: String) -> void:
	_info_tails[dwVirtualID] = {
		"vid": dwVirtualID,
		"text": c_szChat,
		"end_time_ms": Time.get_ticks_msec() + _living_time_ms,
	}


# PythonTextTail.cpp:620 CPythonTextTail::AttachTitle
func AttachTitle(dwVID: int, c_szName: String, c_rColor: Variant) -> void:
	if not _character_tails.has(dwVID):
		return
	var tail: Dictionary = _character_tails[dwVID]
	tail["title"] = c_szName
	tail["title_color"] = c_rColor


# PythonTextTail.cpp:635 CPythonTextTail::SetCharacterTextTailColor
func SetCharacterTextTailColor(dwVirtualID: int, c_rColor: Variant) -> void:
	if not _character_tails.has(dwVirtualID):
		return
	var tail: Dictionary = _character_tails[dwVirtualID]
	tail["color"] = c_rColor

# PythonTextTail.cpp:650 CPythonTextTail::DetachTitle
func DetachTitle(dwVID: int) -> void:
	if not _character_tails.has(dwVID):
		return
	var tail: Dictionary = _character_tails[dwVID]
	tail["title"] = ""


# PythonTextTail.cpp:720 CPythonTextTail::ShowCharacterTextTail
func ShowCharacterTextTail(dwVirtualID: int) -> void:
	if _character_tails.has(dwVirtualID) and not _showing_character_vids.has(dwVirtualID):
		_showing_character_vids.append(dwVirtualID)


# PythonTextTail.cpp:735 CPythonTextTail::ShowItemTextTail
func ShowItemTextTail(dwVirtualID: int) -> void:
	if _item_tails.has(dwVirtualID) and not _showing_item_vids.has(dwVirtualID):
		_showing_item_vids.append(dwVirtualID)


# PythonTextTail.cpp:750 CPythonTextTail::ShowAllTextTail
func ShowAllTextTail() -> void:
	_showing_character_vids.clear()
	for vid_v in _character_tails.keys():
		_showing_character_vids.append(int(vid_v))
	_showing_item_vids.clear()
	for vid_v in _item_tails.keys():
		_showing_item_vids.append(int(vid_v))


# PythonTextTail.cpp:765 CPythonTextTail::HideAllTextTail
func HideAllTextTail() -> void:
	_showing_character_vids.clear()
	_showing_item_vids.clear()


# PythonTextTail.cpp:250 CPythonTextTail::ArrangeTextTail
func ArrangeTextTail() -> void:
	# Separate overlapping item text tails vertically (bottom-up), matching CPythonTextTail::ArrangeTextTail.
	for i in range(_showing_item_vids.size()):
		var vid_a := _showing_item_vids[i]
		if not _item_tails.has(vid_a):
			continue
		var tail_a: Dictionary = _item_tails[vid_a]
		for j in range(i + 1, _showing_item_vids.size()):
			var vid_b := _showing_item_vids[j]
			if not _item_tails.has(vid_b):
				continue
			var tail_b: Dictionary = _item_tails[vid_b]
			var dx := absf(float(tail_a["x"]) - float(tail_b["x"]))
			var dy := absf(float(tail_a["y"]) - float(tail_b["y"]))
			if dx < (float(tail_a["width"]) + float(tail_b["width"])) * 0.5 and dy < float(tail_a["height"]):
				tail_b["y"] = float(tail_a["y"]) - float(tail_a["height"]) - 2.0


# PythonTextTail.cpp:320 CPythonTextTail::Pick
func Pick(ixMouse: int, iyMouse: int) -> int:
	for vid in _showing_item_vids:
		if not _item_tails.has(vid):
			continue
		var tail: Dictionary = _item_tails[vid]
		var cx: float = float(tail["x"])
		var cy: float = float(tail["y"])
		var hw: float = float(tail["width"]) * 0.5
		var hh: float = float(tail["height"]) * 0.5
		if float(ixMouse) >= cx - hw and float(ixMouse) <= cx + hw and float(iyMouse) >= cy - hh and float(iyMouse) <= cy + hh:
			return vid
	return -1


# PythonTextTail.cpp:345 CPythonTextTail::SelectItemName
func SelectItemName(dwVirtualID: int) -> void:
	if _selected_item_vid != 0 and _item_tails.has(_selected_item_vid):
		_item_tails[_selected_item_vid]["selected"] = false
	_selected_item_vid = dwVirtualID
	if _item_tails.has(dwVirtualID):
		_item_tails[dwVirtualID]["selected"] = true


# PythonTextTail.cpp:800 CPythonTextTail::GetTextTailPosition
func GetTextTailPosition(dwVID: int) -> Dictionary:
	if _character_tails.has(dwVID):
		var tail: Dictionary = _character_tails[dwVID]
		return {
			"found": true,
			"x": float(tail["x"]),
			"y": float(tail["y"]),
			"z": float(tail["z"]),
		}
	return {"found": false, "x": 0.0, "y": 0.0, "z": 0.0}


func SetTextTailPosition(dwVID: int, x: float, y: float, z: float) -> void:
	if _character_tails.has(dwVID):
		var tail: Dictionary = _character_tails[dwVID]
		tail["x"] = x
		tail["y"] = y
		tail["z"] = z
	elif _item_tails.has(dwVID):
		var tail: Dictionary = _item_tails[dwVID]
		tail["x"] = x
		tail["y"] = y
		tail["z"] = z


# PythonTextTail.cpp:820 CPythonTextTail::IsChatTextTail
func IsChatTextTail(dwVID: int) -> bool:
	return _chat_tails.has(dwVID)


# PythonTextTail.cpp:830 CPythonTextTail::EnablePKTitle
func EnablePKTitle(bFlag: bool) -> void:
	_pk_title_enabled = bFlag


func IsPKTitleEnabled() -> bool:
	return _pk_title_enabled
