# Port of CPythonExchange (client/source/UserInterface/PythonExchange.h/.cpp)
class_name CPythonExchange
extends RefCounted

# PythonExchange.h:12 (ENABLE_NEW_EXCHANGE_WINDOW)
const EXCHANGE_ITEM_MAX_NUM := 24
const ITEM_SOCKET_SLOT_MAX_NUM := 6
const ITEM_ATTRIBUTE_SLOT_MAX_NUM := 7

static var _instance: CPythonExchange

var m_isTrading: bool = false
var m_elk_mode: bool = false
var m_self: Dictionary = {}
var m_victim: Dictionary = {}


static func Instance() -> CPythonExchange:
	if _instance == null:
		_instance = CPythonExchange.new()
	return _instance


static func _make_trade_data() -> Dictionary:
	var item_vnum: Array[int] = []
	item_vnum.resize(EXCHANGE_ITEM_MAX_NUM)
	item_vnum.fill(0)
	var item_count: Array[int] = []
	item_count.resize(EXCHANGE_ITEM_MAX_NUM)
	item_count.fill(0)
	var item_metin: Array = []
	var item_attr: Array = []
	for _i in range(EXCHANGE_ITEM_MAX_NUM):
		var sockets: Array[int] = []
		sockets.resize(ITEM_SOCKET_SLOT_MAX_NUM)
		sockets.fill(0)
		item_metin.append(sockets)
		var attrs: Array = []
		for _j in range(ITEM_ATTRIBUTE_SLOT_MAX_NUM):
			attrs.append({"bType": 0, "sValue": 0})
		item_attr.append(attrs)
	var refine_elem: Array[int] = []
	refine_elem.resize(EXCHANGE_ITEM_MAX_NUM)
	refine_elem.fill(0)
	var transmutation: Array[int] = []
	transmutation.resize(EXCHANGE_ITEM_MAX_NUM)
	transmutation.fill(0)
	return {
		"name": "",
		"item_vnum": item_vnum,
		"item_count": item_count,
		"item_metin": item_metin,
		"item_attr": item_attr,
		"accept": false,
		"elk": 0,
		"dwRefineElement": refine_elem,
		"transmutation": transmutation,
		"race": 0,
		"level": 0,
	}


# PythonExchange.cpp:365 CPythonExchange::CPythonExchange
func _init() -> void:
	Clear()
	m_isTrading = false
	m_elk_mode = false


# PythonExchange.cpp:354 CPythonExchange::Clear
func Clear() -> void:
	m_self = _make_trade_data()
	m_victim = _make_trade_data()


# PythonExchange.cpp:339 CPythonExchange::Start
func Start() -> void:
	m_isTrading = true


# PythonExchange.cpp:344 CPythonExchange::End
func End() -> void:
	m_isTrading = false


# PythonExchange.cpp:349 CPythonExchange::isTrading
func isTrading() -> bool:
	return m_isTrading


# PythonExchange.cpp:4 CPythonExchange::SetSelfName
func SetSelfName(player_name: String) -> void:
	m_self["name"] = player_name


# PythonExchange.cpp:9 CPythonExchange::SetTargetName
func SetTargetName(player_name: String) -> void:
	m_victim["name"] = player_name


# PythonExchange.cpp:14 CPythonExchange::GetNameFromSelf
func GetNameFromSelf() -> String:
	return str(m_self["name"])


# PythonExchange.cpp:19 CPythonExchange::GetNameFromTarget
func GetNameFromTarget() -> String:
	return str(m_victim["name"])


# PythonExchange.cpp:85 CPythonExchange::SetSelfRace (ENABLE_NEW_EXCHANGE_WINDOW)
func SetSelfRace(race: int) -> void:
	m_self["race"] = race


# PythonExchange.cpp:90 CPythonExchange::SetTargetRace (ENABLE_NEW_EXCHANGE_WINDOW)
func SetTargetRace(race: int) -> void:
	m_victim["race"] = race


# PythonExchange.cpp:95 CPythonExchange::GetRaceFromSelf (ENABLE_NEW_EXCHANGE_WINDOW)
func GetRaceFromSelf() -> int:
	return int(m_self["race"])


# PythonExchange.cpp:100 CPythonExchange::GetRaceFromTarget (ENABLE_NEW_EXCHANGE_WINDOW)
func GetRaceFromTarget() -> int:
	return int(m_victim["race"])


# PythonExchange.cpp:105 CPythonExchange::SetSelfLevel (ENABLE_NEW_EXCHANGE_WINDOW)
func SetSelfLevel(level: int) -> void:
	m_self["level"] = level


# PythonExchange.cpp:110 CPythonExchange::SetTargetLevel (ENABLE_NEW_EXCHANGE_WINDOW)
func SetTargetLevel(level: int) -> void:
	m_victim["level"] = level


# PythonExchange.cpp:115 CPythonExchange::GetLevelFromSelf (ENABLE_NEW_EXCHANGE_WINDOW)
func GetLevelFromSelf() -> int:
	return int(m_self["level"])


# PythonExchange.cpp:120 CPythonExchange::GetLevelFromTarget (ENABLE_NEW_EXCHANGE_WINDOW)
func GetLevelFromTarget() -> int:
	return int(m_victim["level"])


# PythonExchange.cpp:47 CPythonExchange::SetElkToTarget (ENABLE_REMOVE_LIMIT_GOLD)
func SetElkToTarget(elk: int) -> void:
	m_victim["elk"] = elk


# PythonExchange.cpp:56 CPythonExchange::SetElkToSelf (ENABLE_REMOVE_LIMIT_GOLD)
func SetElkToSelf(elk: int) -> void:
	m_self["elk"] = elk


# PythonExchange.cpp:65 CPythonExchange::GetElkFromTarget (ENABLE_REMOVE_LIMIT_GOLD)
func GetElkFromTarget() -> int:
	return int(m_victim["elk"])


# PythonExchange.cpp:74 CPythonExchange::GetElkFromSelf (ENABLE_REMOVE_LIMIT_GOLD)
func GetElkFromSelf() -> int:
	return int(m_self["elk"])


# PythonExchange.cpp:128 CPythonExchange::SetItemToTarget
func SetItemToTarget(pos: int, vnum: int, count: int) -> void:
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM:
		return
	var vnums: Array = m_victim["item_vnum"]
	var counts: Array = m_victim["item_count"]
	vnums[pos] = vnum
	counts[pos] = count


# PythonExchange.cpp:137 CPythonExchange::SetItemToSelf
func SetItemToSelf(pos: int, vnum: int, count: int) -> void:
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM:
		return
	var vnums: Array = m_self["item_vnum"]
	var counts: Array = m_self["item_count"]
	vnums[pos] = vnum
	counts[pos] = count


# PythonExchange.cpp:146 CPythonExchange::SetItemMetinSocketToTarget
func SetItemMetinSocketToTarget(pos: int, imetinpos: int, vnum: int) -> void:
	# Defect: PythonExchange.cpp:148 did not check pos < 0 or imetinpos bounds.
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM or imetinpos < 0 or imetinpos >= ITEM_SOCKET_SLOT_MAX_NUM:
		return
	var metin_arr: Array = m_victim["item_metin"]
	var sockets: Array = metin_arr[pos]
	sockets[imetinpos] = vnum


# PythonExchange.cpp:154 CPythonExchange::SetItemMetinSocketToSelf
func SetItemMetinSocketToSelf(pos: int, imetinpos: int, vnum: int) -> void:
	# Defect: PythonExchange.cpp:156 did not check pos < 0 or imetinpos bounds.
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM or imetinpos < 0 or imetinpos >= ITEM_SOCKET_SLOT_MAX_NUM:
		return
	var metin_arr: Array = m_self["item_metin"]
	var sockets: Array = metin_arr[pos]
	sockets[imetinpos] = vnum


# PythonExchange.cpp:162 CPythonExchange::SetItemAttributeToTarget
func SetItemAttributeToTarget(pos: int, iattrpos: int, byType: int, sValue: int) -> void:
	# Defect: PythonExchange.cpp:164 did not check pos < 0 or iattrpos bounds.
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM or iattrpos < 0 or iattrpos >= ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		return
	var attr_arr: Array = m_victim["item_attr"]
	var attrs: Array = attr_arr[pos]
	attrs[iattrpos] = {"bType": byType, "sValue": sValue}


# PythonExchange.cpp:171 CPythonExchange::SetItemAttributeToSelf
func SetItemAttributeToSelf(pos: int, iattrpos: int, byType: int, sValue: int) -> void:
	# Defect: PythonExchange.cpp:173 did not check pos < 0 or iattrpos bounds.
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM or iattrpos < 0 or iattrpos >= ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		return
	var attr_arr: Array = m_self["item_attr"]
	var attrs: Array = attr_arr[pos]
	attrs[iattrpos] = {"bType": byType, "sValue": sValue}


# PythonExchange.cpp:180 CPythonExchange::DelItemOfTarget
func DelItemOfTarget(pos: int) -> void:
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM:
		return
	var vnums: Array = m_victim["item_vnum"]
	var counts: Array = m_victim["item_count"]
	vnums[pos] = 0
	counts[pos] = 0


# PythonExchange.cpp:189 CPythonExchange::DelItemOfSelf
func DelItemOfSelf(pos: int) -> void:
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM:
		return
	var vnums: Array = m_self["item_vnum"]
	var counts: Array = m_self["item_count"]
	vnums[pos] = 0
	counts[pos] = 0


# PythonExchange.cpp:198 CPythonExchange::GetItemVnumFromTarget
func GetItemVnumFromTarget(pos: int) -> int:
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM:
		return 0
	var vnums: Array = m_victim["item_vnum"]
	return int(vnums[pos])


# PythonExchange.cpp:206 CPythonExchange::GetItemVnumFromSelf
func GetItemVnumFromSelf(pos: int) -> int:
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM:
		return 0
	var vnums: Array = m_self["item_vnum"]
	return int(vnums[pos])


# PythonExchange.cpp:214 CPythonExchange::GetItemCountFromTarget
func GetItemCountFromTarget(pos: int) -> int:
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM:
		return 0
	var counts: Array = m_victim["item_count"]
	return int(counts[pos])


# PythonExchange.cpp:222 CPythonExchange::GetItemCountFromSelf
func GetItemCountFromSelf(pos: int) -> int:
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM:
		return 0
	var counts: Array = m_self["item_count"]
	return int(counts[pos])


# PythonExchange.cpp:230 CPythonExchange::GetItemMetinSocketFromTarget
func GetItemMetinSocketFromTarget(pos: int, iMetinSocketPos: int) -> int:
	# Defect: PythonExchange.cpp:232 did not check iMetinSocketPos bounds.
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM or iMetinSocketPos < 0 or iMetinSocketPos >= ITEM_SOCKET_SLOT_MAX_NUM:
		return 0
	var metin_arr: Array = m_victim["item_metin"]
	var sockets: Array = metin_arr[pos]
	return int(sockets[iMetinSocketPos])


# PythonExchange.cpp:238 CPythonExchange::GetItemMetinSocketFromSelf
func GetItemMetinSocketFromSelf(pos: int, iMetinSocketPos: int) -> int:
	# Defect: PythonExchange.cpp:240 did not check iMetinSocketPos bounds.
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM or iMetinSocketPos < 0 or iMetinSocketPos >= ITEM_SOCKET_SLOT_MAX_NUM:
		return 0
	var metin_arr: Array = m_self["item_metin"]
	var sockets: Array = metin_arr[pos]
	return int(sockets[iMetinSocketPos])


# PythonExchange.cpp:246 CPythonExchange::GetItemAttributeFromTarget
func GetItemAttributeFromTarget(pos: int, iAttrPos: int) -> Array:
	# Defect: PythonExchange.cpp:248 did not check iAttrPos bounds.
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM or iAttrPos < 0 or iAttrPos >= ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		return [0, 0]
	var attr_arr: Array = m_victim["item_attr"]
	var attrs: Array = attr_arr[pos]
	var attr: Dictionary = attrs[iAttrPos]
	return [int(attr["bType"]), int(attr["sValue"])]


# PythonExchange.cpp:255 CPythonExchange::GetItemAttributeFromSelf
func GetItemAttributeFromSelf(pos: int, iAttrPos: int) -> Array:
	# Defect: PythonExchange.cpp:257 did not check iAttrPos bounds.
	if pos < 0 or pos >= EXCHANGE_ITEM_MAX_NUM or iAttrPos < 0 or iAttrPos >= ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		return [0, 0]
	var attr_arr: Array = m_self["item_attr"]
	var attrs: Array = attr_arr[pos]
	var attr: Dictionary = attrs[iAttrPos]
	return [int(attr["bType"]), int(attr["sValue"])]


# PythonExchange.cpp:264 CPythonExchange::SetItemRefineElementToSelf (ENABLE_REFINE_ELEMENT)
func SetItemRefineElementToSelf(bPos: int, dwRefineElement: int) -> void:
	if bPos < 0 or bPos >= EXCHANGE_ITEM_MAX_NUM:
		return
	var arr: Array = m_self["dwRefineElement"]
	arr[bPos] = dwRefineElement


# PythonExchange.cpp:272 CPythonExchange::SetItemRefineElementToTarget (ENABLE_REFINE_ELEMENT)
func SetItemRefineElementToTarget(bPos: int, dwRefineElement: int) -> void:
	if bPos < 0 or bPos >= EXCHANGE_ITEM_MAX_NUM:
		return
	var arr: Array = m_victim["dwRefineElement"]
	arr[bPos] = dwRefineElement


# PythonExchange.cpp:280 CPythonExchange::GetItemRefineElementFromSelf (ENABLE_REFINE_ELEMENT)
func GetItemRefineElementFromSelf(bPos: int) -> int:
	if bPos < 0 or bPos >= EXCHANGE_ITEM_MAX_NUM:
		return 0
	var arr: Array = m_self["dwRefineElement"]
	return int(arr[bPos])


# PythonExchange.cpp:288 CPythonExchange::GetItemRefineElementFromTarget (ENABLE_REFINE_ELEMENT)
func GetItemRefineElementFromTarget(bPos: int) -> int:
	if bPos < 0 or bPos >= EXCHANGE_ITEM_MAX_NUM:
		return 0
	var arr: Array = m_victim["dwRefineElement"]
	return int(arr[bPos])


# PythonExchange.cpp:297 CPythonExchange::SetItemTransmutation (ENABLE_CHANGELOOK_SYSTEM)
func SetItemTransmutation(iPos: int, dwTransmutation: int, bSelf: bool) -> void:
	# Defect: PythonExchange.cpp:299 did not check iPos < 0.
	if iPos < 0 or iPos >= EXCHANGE_ITEM_MAX_NUM:
		return
	var arr: Array = m_self["transmutation"] if bSelf else m_victim["transmutation"]
	arr[iPos] = dwTransmutation


# PythonExchange.cpp:308 CPythonExchange::GetItemTransmutation (ENABLE_CHANGELOOK_SYSTEM)
func GetItemTransmutation(iPos: int, bSelf: bool) -> int:
	# Defect: PythonExchange.cpp:310 did not check iPos < 0.
	if iPos < 0 or iPos >= EXCHANGE_ITEM_MAX_NUM:
		return 0
	var arr: Array = m_self["transmutation"] if bSelf else m_victim["transmutation"]
	return int(arr[iPos])


# PythonExchange.cpp:318 CPythonExchange::SetAcceptToTarget
func SetAcceptToTarget(Accept: Variant) -> void:
	m_victim["accept"] = bool(Accept)


# PythonExchange.cpp:323 CPythonExchange::SetAcceptToSelf
func SetAcceptToSelf(Accept: Variant) -> void:
	m_self["accept"] = bool(Accept)


# PythonExchange.cpp:328 CPythonExchange::GetAcceptFromTarget
func GetAcceptFromTarget() -> bool:
	return bool(m_victim["accept"])


# PythonExchange.cpp:333 CPythonExchange::GetAcceptFromSelf
func GetAcceptFromSelf() -> bool:
	return bool(m_self["accept"])


# PythonExchange.cpp:338 CPythonExchange::GetElkMode
func GetElkMode() -> bool:
	return m_elk_mode


# PythonExchange.cpp:343 CPythonExchange::SetElkMode
func SetElkMode(value: bool) -> void:
	m_elk_mode = value
