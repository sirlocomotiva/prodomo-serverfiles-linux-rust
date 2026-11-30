# Port of CPythonShop (client/source/UserInterface/PythonShop.h/.cpp)
class_name CPythonShop
extends RefCounted

const SHOP_HOST_ITEM_MAX_NUM := 40
const SHOP_TAB_COUNT_MAX := 5
const ITEM_SOCKET_SLOT_MAX_NUM := 6
const ITEM_ATTRIBUTE_SLOT_MAX_NUM := 7

# PythonShop.h:15 EShopCoinType
const SHOP_COIN_TYPE_GOLD := 0
const SHOP_COIN_TYPE_SECONDARY_COIN := 1

static var _instance: CPythonShop
static var _network_stream_override: Object = null

var m_isShoping: bool = false
var m_isPrivateShop: bool = false
var m_isMainPlayerPrivateShop: bool = false
var m_bTabCount: int = 1
var m_aShoptabs: Array = []
# Dictionary keyed by "window:cell" -> Dictionary {vnum, count, pos: {window_type, cell}, price, display_pos}
var m_PrivateShopItemStock: Dictionary = {}


static func Instance() -> CPythonShop:
	if _instance == null:
		_instance = CPythonShop.new()
	return _instance


static func _make_empty_item() -> Dictionary:
	var sockets: Array[int] = []
	sockets.resize(ITEM_SOCKET_SLOT_MAX_NUM)
	sockets.fill(0)
	var attrs: Array = []
	for _i in range(ITEM_ATTRIBUTE_SLOT_MAX_NUM):
		attrs.append({"bType": 0, "sValue": 0})
	return {
		"vnum": 0,
		"count": 0,
		"price": 0,
		"price_type": 1,
		"price_vnum": 0,
		"transmutation": 0,
		"dwRefineElement": 0,
		"alSockets": sockets,
		"aAttr": attrs,
	}


static func _get_network_stream() -> Object:
	if _network_stream_override != null:
		return _network_stream_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_network_stream.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


# PythonShop.cpp:212 CPythonShop::CPythonShop
func _init() -> void:
	Clear()


# PythonShop.cpp:200 CPythonShop::Clear
func Clear() -> void:
	m_isShoping = false
	m_isPrivateShop = false
	m_isMainPlayerPrivateShop = false
	ClearPrivateShopStock()
	m_bTabCount = 1
	m_aShoptabs.clear()
	for _t in range(SHOP_TAB_COUNT_MAX):
		var items: Array = []
		for _s in range(SHOP_HOST_ITEM_MAX_NUM):
			items.append(_make_empty_item())
		m_aShoptabs.append({
			"coinType": SHOP_COIN_TYPE_GOLD,
			"name": "",
			"items": items,
		})


# PythonShop.h:34 CPythonShop::SetTabCount
func SetTabCount(bTabCount: int) -> void:
	m_bTabCount = clampi(bTabCount, 0, SHOP_TAB_COUNT_MAX)


# PythonShop.h:35 CPythonShop::GetTabCount
func GetTabCount() -> int:
	return m_bTabCount


# PythonShop.cpp:16 CPythonShop::SetTabCoinType
func SetTabCoinType(tabIdx: int, coinType: int) -> void:
	if tabIdx < 0 or tabIdx >= m_bTabCount:
		push_error("Out of Index. tabIdx(%d) must be less than %d." % [tabIdx, SHOP_TAB_COUNT_MAX])
		return
	var tab: Dictionary = m_aShoptabs[tabIdx]
	tab["coinType"] = coinType


# PythonShop.cpp:26 CPythonShop::GetTabCoinType
func GetTabCoinType(tabIdx: int) -> int:
	if tabIdx < 0 or tabIdx >= m_bTabCount:
		push_error("Out of Index. tabIdx(%d) must be less than %d." % [tabIdx, SHOP_TAB_COUNT_MAX])
		return 0xFF
	var tab: Dictionary = m_aShoptabs[tabIdx]
	return int(tab["coinType"])


# PythonShop.cpp:36 CPythonShop::SetTabName
func SetTabName(tabIdx: int, tab_name: String) -> void:
	if tabIdx < 0 or tabIdx >= m_bTabCount:
		push_error("Out of Index. tabIdx(%d) must be less than %d." % [tabIdx, SHOP_TAB_COUNT_MAX])
		return
	var tab: Dictionary = m_aShoptabs[tabIdx]
	tab["name"] = tab_name


# PythonShop.cpp:46 CPythonShop::GetTabName
func GetTabName(tabIdx: int) -> String:
	if tabIdx < 0 or tabIdx >= m_bTabCount:
		push_error("Out of Index. tabIdx(%d) must be less than %d." % [tabIdx, SHOP_TAB_COUNT_MAX])
		return ""
	var tab: Dictionary = m_aShoptabs[tabIdx]
	return str(tab["name"])


# PythonShop.cpp:57 CPythonShop::SetItemData (by flat index)
func SetItemData(dwIndex: int, c_rShopItemData: Dictionary) -> void:
	if dwIndex < 0:
		return
	@warning_ignore("integer_division")
	var tabIdx: int = dwIndex / SHOP_HOST_ITEM_MAX_NUM
	var dwSlotPos: int = dwIndex % SHOP_HOST_ITEM_MAX_NUM
	SetItemDataTab(tabIdx, dwSlotPos, c_rShopItemData)


# PythonShop.cpp:65 CPythonShop::GetItemData (by flat index)
func GetItemData(dwIndex: int) -> Variant:
	if dwIndex < 0:
		return null
	@warning_ignore("integer_division")
	var tabIdx: int = dwIndex / SHOP_HOST_ITEM_MAX_NUM
	var dwSlotPos: int = dwIndex % SHOP_HOST_ITEM_MAX_NUM
	return GetItemDataTab(tabIdx, dwSlotPos)


# PythonShop.cpp:73 CPythonShop::SetItemData (by tabIdx, dwSlotPos)
func SetItemDataTab(tabIdx: int, dwSlotPos: int, c_rShopItemData: Dictionary) -> void:
	if tabIdx < 0 or tabIdx >= SHOP_TAB_COUNT_MAX or dwSlotPos < 0 or dwSlotPos >= SHOP_HOST_ITEM_MAX_NUM:
		push_error("Out of Index. tabIdx(%d) must be less than %d. dwSlotPos(%d) must be less than %d" % [tabIdx, SHOP_TAB_COUNT_MAX, dwSlotPos, SHOP_HOST_ITEM_MAX_NUM])
		return
	var entry: Dictionary = _make_empty_item()
	for k in c_rShopItemData.keys():
		entry[k] = c_rShopItemData[k]
	var tab: Dictionary = m_aShoptabs[tabIdx]
	var items: Array = tab["items"]
	items[dwSlotPos] = entry


# PythonShop.cpp:84 CPythonShop::GetItemData (by tabIdx, dwSlotPos)
func GetItemDataTab(tabIdx: int, dwSlotPos: int) -> Variant:
	if tabIdx < 0 or tabIdx >= SHOP_TAB_COUNT_MAX or dwSlotPos < 0 or dwSlotPos >= SHOP_HOST_ITEM_MAX_NUM:
		push_error("Out of Index. tabIdx(%d) must be less than %d. dwSlotPos(%d) must be less than %d" % [tabIdx, SHOP_TAB_COUNT_MAX, dwSlotPos, SHOP_HOST_ITEM_MAX_NUM])
		return null
	var tab: Dictionary = m_aShoptabs[tabIdx]
	var items: Array = tab["items"]
	return items[dwSlotPos]


static func _pos_key(window_type: int, cell: int) -> String:
	return "%d:%d" % [window_type, cell]


# PythonShop.cpp:105 CPythonShop::ClearPrivateShopStock
func ClearPrivateShopStock() -> void:
	m_PrivateShopItemStock.clear()


# PythonShop.cpp:111 CPythonShop::AddPrivateShopItemStock (ENABLE_REMOVE_LIMIT_GOLD)
func AddPrivateShopItemStock(window_type: int, cell: int, dwDisplayPos: int, dwPrice: int) -> void:
	DelPrivateShopItemStock(window_type, cell)
	var key: String = _pos_key(window_type, cell)
	m_PrivateShopItemStock[key] = {
		"vnum": 0,
		"count": 0,
		"pos": {"window_type": window_type, "cell": cell},
		"price": dwPrice,
		"display_pos": dwDisplayPos,
	}


# PythonShop.cpp:126 CPythonShop::DelPrivateShopItemStock
func DelPrivateShopItemStock(window_type: int, cell: int) -> void:
	var key: String = _pos_key(window_type, cell)
	m_PrivateShopItemStock.erase(key)


# PythonShop.cpp:134 CPythonShop::GetPrivateShopItemPrice (ENABLE_REMOVE_LIMIT_GOLD)
func GetPrivateShopItemPrice(window_type: int, cell: int) -> int:
	var key: String = _pos_key(window_type, cell)
	if not m_PrivateShopItemStock.has(key):
		return 0
	var item_table: Dictionary = m_PrivateShopItemStock[key]
	return int(item_table["price"])


# PythonShop.cpp:155 CPythonShop::BuildPrivateShop
func BuildPrivateShop(c_szName: String) -> void:
	var item_stock: Array = []
	for key in m_PrivateShopItemStock.keys():
		item_stock.append(m_PrivateShopItemStock[key])
	item_stock.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["display_pos"]) < int(b["display_pos"])
	)
	var net_stream: Object = _get_network_stream()
	if net_stream != null and net_stream.has_method("SendBuildPrivateShopPacketLegacy"):
		net_stream.call("SendBuildPrivateShopPacketLegacy", c_szName, item_stock)


# PythonShop.cpp:171 CPythonShop::Open
func Open(isPrivateShop: bool, isMainPrivateShop: bool) -> void:
	m_isShoping = true
	m_isPrivateShop = isPrivateShop
	m_isMainPlayerPrivateShop = isMainPrivateShop


# PythonShop.cpp:178 CPythonShop::Close
func Close() -> void:
	m_isShoping = false
	m_isPrivateShop = false
	m_isMainPlayerPrivateShop = false


# PythonShop.cpp:185 CPythonShop::IsOpen
func IsOpen() -> bool:
	return m_isShoping


# PythonShop.cpp:190 CPythonShop::IsPrivateShop
func IsPrivateShop() -> bool:
	return m_isPrivateShop


# PythonShop.cpp:195 CPythonShop::IsMainPlayerPrivateShop
func IsMainPlayerPrivateShop() -> bool:
	return m_isMainPlayerPrivateShop
