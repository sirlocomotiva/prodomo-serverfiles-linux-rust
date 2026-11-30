# Port of CPythonSwitchbot (client/source/UserInterface/PythonSwitchbot.h/.cpp, ENABLE_SWITCHBOT)
class_name CPythonSwitchbot
extends RefCounted

const SWITCHBOT_SLOT_COUNT := 5
const SWITCHBOT_ALTERNATIVE_COUNT := 2
const MAX_NORM_ATTR_NUM := 5
const SWITCHBOT_WINDOW := 8

# GameType.h:402 EAttributeSet
const ATTRIBUTE_SET_WEAPON := 0
const ATTRIBUTE_SET_BODY := 1
const ATTRIBUTE_SET_WRIST := 2
const ATTRIBUTE_SET_FOOTS := 3
const ATTRIBUTE_SET_NECK := 4
const ATTRIBUTE_SET_HEAD := 5
const ATTRIBUTE_SET_SHIELD := 6
const ATTRIBUTE_SET_EAR := 7

# ItemData.h item types / subtypes
const ITEM_TYPE_WEAPON := 1
const ITEM_TYPE_ARMOR := 2
const ITEM_TYPE_COSTUME := 28
const WEAPON_ARROW := 7
const ARMOR_BODY := 0
const ARMOR_HEAD := 1
const ARMOR_SHIELD := 2
const ARMOR_WRIST := 3
const ARMOR_FOOTS := 4
const ARMOR_NECK := 5
const ARMOR_EAR := 6

static var _instance: CPythonSwitchbot
static var _network_stream_override: Object = null
static var _player_override: Object = null
static var _item_manager_override: Object = null

var m_SwitchbotTable: Dictionary = {}
# Dictionary<int attribute_set, Dictionary<int apply_num, int max_value>>
var m_map_AttributesBySet: Dictionary = {}


static func Instance() -> CPythonSwitchbot:
	if _instance == null:
		_instance = CPythonSwitchbot.new()
	return _instance


static func _get_network_stream() -> Object:
	if _network_stream_override != null:
		return _network_stream_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_network_stream.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


static func _get_player() -> Object:
	if _player_override != null:
		return _player_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_player.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


static func _get_item_manager() -> Object:
	if _item_manager_override != null:
		return _item_manager_override
	var scr: Variant = ResourceLoader.load("res://engine/gamelib/c_item_manager.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


static func _make_empty_alternative() -> Array:
	var attrs: Array = []
	for _i in range(MAX_NORM_ATTR_NUM):
		attrs.append({"bType": 0, "sValue": 0})
	return attrs


static func _make_empty_table() -> Dictionary:
	var active: Array[bool] = []
	active.resize(SWITCHBOT_SLOT_COUNT)
	active.fill(false)
	var finished: Array[bool] = []
	finished.resize(SWITCHBOT_SLOT_COUNT)
	finished.fill(false)
	var items: Array[int] = []
	items.resize(SWITCHBOT_SLOT_COUNT)
	items.fill(0)
	var alternatives: Array = []
	for _s in range(SWITCHBOT_SLOT_COUNT):
		var slot_alts: Array = []
		for _a in range(SWITCHBOT_ALTERNATIVE_COUNT):
			slot_alts.append(_make_empty_alternative())
		alternatives.append(slot_alts)
	return {
		"player_id": 0,
		"active": active,
		"finished": finished,
		"items": items,
		"alternatives": alternatives,
	}


# PythonSwitchbot.cpp:10 CPythonSwitchbot::CPythonSwitchbot
func _init() -> void:
	Initialize()


# PythonSwitchbot.cpp:20 CPythonSwitchbot::Initialize
func Initialize() -> void:
	m_SwitchbotTable = _make_empty_table()
	m_map_AttributesBySet.clear()


# PythonSwitchbot.cpp:26 CPythonSwitchbot::Update
func Update(table: Dictionary) -> void:
	if table.has("player_id"):
		m_SwitchbotTable["player_id"] = int(table["player_id"])
	if table.has("active"):
		var src_active: Array = table["active"]
		var dst_active: Array = m_SwitchbotTable["active"]
		for i in range(mini(src_active.size(), SWITCHBOT_SLOT_COUNT)):
			dst_active[i] = bool(src_active[i])
	if table.has("finished"):
		var src_fin: Array = table["finished"]
		var dst_fin: Array = m_SwitchbotTable["finished"]
		for i in range(mini(src_fin.size(), SWITCHBOT_SLOT_COUNT)):
			dst_fin[i] = bool(src_fin[i])
	if table.has("items"):
		var src_items: Array = table["items"]
		var dst_items: Array = m_SwitchbotTable["items"]
		for i in range(mini(src_items.size(), SWITCHBOT_SLOT_COUNT)):
			dst_items[i] = int(src_items[i])
	if table.has("alternatives"):
		var src_alts: Array = table["alternatives"]
		var dst_alts: Array = m_SwitchbotTable["alternatives"]
		for s in range(mini(src_alts.size(), SWITCHBOT_SLOT_COUNT)):
			var s_alts: Array = src_alts[s]
			var d_alts: Array = dst_alts[s]
			for a in range(mini(s_alts.size(), SWITCHBOT_ALTERNATIVE_COUNT)):
				var s_attrs: Array = s_alts[a]
				var d_attrs: Array = d_alts[a]
				for k in range(mini(s_attrs.size(), MAX_NORM_ATTR_NUM)):
					var attr: Dictionary = s_attrs[k]
					d_attrs[k] = {"bType": int(attr.get("bType", 0)), "sValue": int(attr.get("sValue", 0))}


# PythonSwitchbot.cpp:35 CPythonSwitchbot::SetAttribute
func SetAttribute(slot: int, alternative: int, attrIdx: int, attrType: int, attrValue: int) -> void:
	# Defect: PythonSwitchbot.cpp:47 did not bounds-check attrIdx >= MAX_NORM_ATTR_NUM.
	if slot < 0 or slot >= SWITCHBOT_SLOT_COUNT:
		return
	if alternative < 0 or alternative >= SWITCHBOT_ALTERNATIVE_COUNT:
		return
	if attrIdx < 0 or attrIdx >= MAX_NORM_ATTR_NUM:
		return
	var alts: Array = m_SwitchbotTable["alternatives"]
	var slot_alts: Array = alts[slot]
	var attrs: Array = slot_alts[alternative]
	attrs[attrIdx] = {"bType": attrType, "sValue": attrValue}


# PythonSwitchbot.cpp:51 CPythonSwitchbot::GetAttribute
func GetAttribute(slot: int, alternative: int, attrIdx: int) -> Dictionary:
	# Defect: PythonSwitchbot.cpp:65 did not bounds-check attrIdx >= MAX_NORM_ATTR_NUM.
	if slot < 0 or slot >= SWITCHBOT_SLOT_COUNT:
		return {"bType": 0, "sValue": 0}
	if alternative < 0 or alternative >= SWITCHBOT_ALTERNATIVE_COUNT:
		return {"bType": 0, "sValue": 0}
	if attrIdx < 0 or attrIdx >= MAX_NORM_ATTR_NUM:
		return {"bType": 0, "sValue": 0}
	var alts: Array = m_SwitchbotTable["alternatives"]
	var slot_alts: Array = alts[slot]
	var attrs: Array = slot_alts[alternative]
	var attr: Dictionary = attrs[attrIdx]
	return {"bType": int(attr["bType"]), "sValue": int(attr["sValue"])}


# PythonSwitchbot.cpp:71 CPythonSwitchbot::GetAlternatives
func GetAlternatives(slot: int) -> Array:
	if slot < 0 or slot >= SWITCHBOT_SLOT_COUNT:
		return []
	var alts: Array = m_SwitchbotTable["alternatives"]
	var slot_alts: Array = alts[slot]
	var result: Array = []
	for alt in slot_alts:
		result.append(alt.duplicate(true))
	return result


# PythonSwitchbot.cpp:84 CPythonSwitchbot::GetAttibuteSet
func GetAttibuteSet(slot: int) -> int:
	if slot < 0 or slot >= SWITCHBOT_SLOT_COUNT:
		return -1
	# Defect: PythonSwitchbot.cpp:94 left item_type uninitialized when GetItemDataPointer failed.
	var item_type: int = 0
	var item_subtype: int = 0
	var item_vnum: int = 0
	var plr: Object = _get_player()
	if plr != null:
		if plr.has_method("GetItemIndex"):
			item_vnum = int(plr.call("GetItemIndex", GameType.TItemPos(SWITCHBOT_WINDOW, slot)))
		elif plr.has_method("GetItemIndexByPos"):
			item_vnum = int(plr.call("GetItemIndexByPos", SWITCHBOT_WINDOW, slot))
	var item_mgr: Object = _get_item_manager()
	if item_vnum != 0 and item_mgr != null and item_mgr.has_method("GetItemDataPointer"):
		var item_data: Variant = item_mgr.call("GetItemDataPointer", item_vnum)
		if item_data != null:
			if item_data is Dictionary:
				item_type = int(item_data.get("bType", 0))
				item_subtype = int(item_data.get("bSubType", 0))
			elif item_data is Object:
				if item_data.has_method("GetType"):
					item_type = int(item_data.call("GetType"))
				if item_data.has_method("GetSubType"):
					item_subtype = int(item_data.call("GetSubType"))

	if item_type == 0 and item_subtype == 0:
		return -1
	if item_type == ITEM_TYPE_WEAPON:
		if item_subtype == WEAPON_ARROW:
			return -1
		return ATTRIBUTE_SET_WEAPON
	if item_type == ITEM_TYPE_ARMOR or item_type == ITEM_TYPE_COSTUME:
		match item_subtype:
			ARMOR_BODY:
				return ATTRIBUTE_SET_BODY
			ARMOR_WRIST:
				return ATTRIBUTE_SET_WRIST
			ARMOR_FOOTS:
				return ATTRIBUTE_SET_FOOTS
			ARMOR_NECK:
				return ATTRIBUTE_SET_NECK
			ARMOR_HEAD:
				return ATTRIBUTE_SET_HEAD
			ARMOR_SHIELD:
				return ATTRIBUTE_SET_SHIELD
			ARMOR_EAR:
				return ATTRIBUTE_SET_EAR
	return -1


# PythonSwitchbot.cpp:147 CPythonSwitchbot::IsActive
func IsActive(slot: int) -> bool:
	if slot < 0 or slot >= SWITCHBOT_SLOT_COUNT:
		return false
	var active: Array = m_SwitchbotTable["active"]
	return bool(active[slot])


# PythonSwitchbot.cpp:157 CPythonSwitchbot::IsFinished
func IsFinished(slot: int) -> bool:
	if slot < 0 or slot >= SWITCHBOT_SLOT_COUNT:
		return false
	var finished: Array = m_SwitchbotTable["finished"]
	return bool(finished[slot])


# PythonSwitchbot.cpp:167 CPythonSwitchbot::ClearSlot
func ClearSlot(slot: int) -> void:
	if slot < 0 or slot >= SWITCHBOT_SLOT_COUNT:
		return
	var active: Array = m_SwitchbotTable["active"]
	var items: Array = m_SwitchbotTable["items"]
	var alts: Array = m_SwitchbotTable["alternatives"]
	active[slot] = false
	items[slot] = 0
	var slot_alts: Array = []
	for _a in range(SWITCHBOT_ALTERNATIVE_COUNT):
		slot_alts.append(_make_empty_alternative())
	alts[slot] = slot_alts


# PythonSwitchbot.cpp:179 CPythonSwitchbot::ClearAttributeMap
func ClearAttributeMap() -> void:
	m_map_AttributesBySet.clear()


# PythonSwitchbot.cpp:184 CPythonSwitchbot::AddAttributeToMap
func AddAttributeToMap(attribute_set: int, apply_num: int, max_value: int) -> void:
	if not m_map_AttributesBySet.has(attribute_set):
		m_map_AttributesBySet[attribute_set] = {}
	var attr_map: Dictionary = m_map_AttributesBySet[attribute_set]
	attr_map[apply_num] = max_value


# PythonSwitchbot.cpp:208 CPythonSwitchbot::GetAttributesBySet
func GetAttributesBySet(iAttributeSet: int) -> Array:
	if iAttributeSet == -1 or not m_map_AttributesBySet.has(iAttributeSet):
		return []
	var attr_map: Dictionary = m_map_AttributesBySet[iAttributeSet]
	var result: Array = []
	for apply_num in attr_map.keys():
		result.append({"bType": int(apply_num), "sValue": int(attr_map[apply_num])})
	return result


# PythonSwitchbot.cpp:231 CPythonSwitchbot::GetAttributeMaxValue
func GetAttributeMaxValue(iAttributeSet: int, attrType: int) -> int:
	if iAttributeSet == -1 or not m_map_AttributesBySet.has(iAttributeSet):
		return 0
	var attr_map: Dictionary = m_map_AttributesBySet[iAttributeSet]
	if not attr_map.has(attrType):
		return 0
	return int(attr_map[attrType])
