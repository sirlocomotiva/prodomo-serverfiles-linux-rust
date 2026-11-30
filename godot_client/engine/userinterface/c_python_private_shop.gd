# Port of CPythonPrivateShop (client/source/UserInterface/PythonPrivateShop.h/.cpp +
# PythonPrivateShopManager.cpp:531-603 decoration loader, under ENABLE_PREMIUM_PRIVATE_SHOP).
class_name CPythonPrivateShop
extends RefCounted

const PRIVATE_SHOP_HOST_ITEM_MAX_NUM := 128
const ITEM_SOCKET_SLOT_MAX_NUM := 6
const ITEM_ATTRIBUTE_SLOT_MAX_NUM := 7
const POINT_PRIVATE_SHOP_UNLOCKED_SLOT := 210

# PythonPrivateShop.h:8 EPrivateShopState
const STATE_NONE := 0
const STATE_CLOSED := 1
const STATE_OPEN := 2
const STATE_MODIFY := 3

# PythonPrivateShop.h:137 EDeco
const DECO_TYPE_APPEARANCE := 1
const DECO_TYPE_TITLE := 2
const APPEARANCE_TOKEN_NAME := 1
const APPEARANCE_TOKEN_VNUM := 2
const APPEARANCE_MAX_TOKEN := 3
const TITLE_TOKEN_NAME := 1
const TITLE_TOKEN_PATH := 2
const TITLE_TOKEN_TEXTCOLOR := 3
const TITLE_MAX_TOKEN := 4

static var _instance: CPythonPrivateShop
static var _network_stream_override: Object = null
static var _player_override: Object = null
static var _item_manager_override: Object = null

# Stock map: "window:cell" -> {TPos: {window_type, cell}, llGold, dwCheque, wDisplayPos}
var m_map_privateShopItemStock: Dictionary = {}
var m_aPrivateShopItem: Array = []
var m_aMyPrivateShopItem: Array = []

var m_llGold: int = 0
var m_dwCheque: int = 0
var m_lX: int = 0
var m_lY: int = 0
var m_bChannel: int = 0
var m_dwPremiumTime: int = 0
var m_strMyTitle: String = ""
var m_bMyState: int = STATE_CLOSED
var m_bMyPageCount: int = 0

var m_strTitle: String = ""
var m_bState: int = STATE_CLOSED
var m_bPageCount: int = 0
var m_wUnlockedSlots: int = 0
var m_dwActiveVID: int = 0
var m_bIsMainPlayerPrivateShop: bool = false
var m_bIsMarketPriceDataLoaded: bool = false

var m_vec_searchItem: Array = []
var m_bResultPage: int = 0
var m_vec_saleItem: Array = []
var m_map_marketItemPrice: Dictionary = {}

# [{stName, dwVnum}] and [{stName, stPath, stTextColor}]
var m_vec_appearanceDeco: Array = []
var m_vec_titleDeco: Array = []


static func Instance() -> CPythonPrivateShop:
	if _instance == null:
		_instance = CPythonPrivateShop.new()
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


static func _make_empty_item() -> Dictionary:
	var sockets: Array[int] = []
	sockets.resize(ITEM_SOCKET_SLOT_MAX_NUM)
	sockets.fill(0)
	var attrs: Array = []
	for _i in range(ITEM_ATTRIBUTE_SLOT_MAX_NUM):
		attrs.append({"bType": 0, "sValue": 0})
	return {
		"wPos": 0,
		"dwVnum": 0,
		"dwCount": 0,
		"TPrice": {"llGold": 0, "dwCheque": 0},
		"alSockets": sockets,
		"aAttr": attrs,
	}


# PythonPrivateShop.cpp:5 CPythonPrivateShop::CPythonPrivateShop
func _init() -> void:
	Clear()
	ClearMyPrivateShop()
	m_bResultPage = 0


# PythonPrivateShop.cpp:26 CPythonPrivateShop::ClearMyPrivateShop
func ClearMyPrivateShop() -> void:
	m_llGold = 0
	m_dwCheque = 0
	m_lX = 0
	m_lY = 0
	m_bChannel = 0
	m_strMyTitle = ""
	m_bMyState = STATE_CLOSED
	m_bMyPageCount = 0
	m_aMyPrivateShopItem.clear()
	for _i in range(PRIVATE_SHOP_HOST_ITEM_MAX_NUM):
		m_aMyPrivateShopItem.append(_make_empty_item())
	m_map_privateShopItemStock.clear()


# PythonPrivateShop.cpp:40 CPythonPrivateShop::Clear
func Clear() -> void:
	m_strTitle = ""
	m_bState = STATE_CLOSED
	m_bPageCount = 0
	m_wUnlockedSlots = 0
	m_dwActiveVID = 0
	m_aPrivateShopItem.clear()
	for _i in range(PRIVATE_SHOP_HOST_ITEM_MAX_NUM):
		m_aPrivateShopItem.append(_make_empty_item())
	m_bIsMainPlayerPrivateShop = false
	m_bIsMarketPriceDataLoaded = false


# PythonPrivateShopManager.cpp:255 CPythonPrivateShop::Destroy
func Destroy() -> void:
	CPythonPrivateShopManager.Instance().Destroy()
	m_vec_saleItem.clear()
	m_map_marketItemPrice.clear()
	m_vec_searchItem.clear()
	m_dwPremiumTime = 0
	ClearMyPrivateShop()
	Clear()


static func _pos_key(window_type: int, cell: int) -> String:
	return "%d:%d" % [window_type, cell]


# PythonPrivateShop.cpp:54 CPythonPrivateShop::BuildPrivateShop
func BuildPrivateShop(c_szName: String, dwPolyVnum: int, bTitleType: int, bPageCount: int) -> void:
	var vec_itemStock: Array = []
	for key in m_map_privateShopItemStock.keys():
		vec_itemStock.append(m_map_privateShopItemStock[key])
	vec_itemStock.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["wDisplayPos"]) < int(b["wDisplayPos"])
	)
	var net_stream: Object = _get_network_stream()
	if net_stream != null and net_stream.has_method("SendBuildPrivateShopPacket"):
		net_stream.call("SendBuildPrivateShopPacket", c_szName, dwPolyVnum, bTitleType, bPageCount, vec_itemStock)


# PythonPrivateShop.cpp:72 CPythonPrivateShop::ClearPrivateShopStock
func ClearPrivateShopStock() -> void:
	m_map_privateShopItemStock.clear()


# PythonPrivateShop.cpp:76 CPythonPrivateShop::AddPrivateShopItemStock
func AddPrivateShopItemStock(window_type: int, cell: int, wDisplayPos: int, llPrice: int, dwCheque: int) -> void:
	DelPrivateShopItemStock(window_type, cell)
	var key: String = _pos_key(window_type, cell)
	m_map_privateShopItemStock[key] = {
		"TPos": {"window_type": window_type, "cell": cell},
		"llGold": llPrice,
		"dwCheque": dwCheque,
		"wDisplayPos": wDisplayPos,
	}


# PythonPrivateShop.cpp:88 CPythonPrivateShop::DelPrivateShopItemStock
func DelPrivateShopItemStock(window_type: int, cell: int) -> void:
	m_map_privateShopItemStock.erase(_pos_key(window_type, cell))


# PythonPrivateShop.cpp:96 CPythonPrivateShop::GetPrivateShopItemPrice
func GetPrivateShopItemPrice(window_type: int, cell: int) -> Array:
	var key: String = _pos_key(window_type, cell)
	if not m_map_privateShopItemStock.has(key):
		return [0, 0]
	var item: Dictionary = m_map_privateShopItemStock[key]
	return [int(item["llGold"]), int(item["dwCheque"])]


# PythonPrivateShop.cpp:113 CPythonPrivateShop::GetTotalStockGold
func GetTotalStockGold() -> int:
	var total: int = 0
	for key in m_map_privateShopItemStock.keys():
		var item: Dictionary = m_map_privateShopItemStock[key]
		total += int(item["llGold"])
	return total


# PythonPrivateShop.cpp:123 CPythonPrivateShop::GetTotalStockCheque
func GetTotalStockCheque() -> int:
	var total: int = 0
	for key in m_map_privateShopItemStock.keys():
		var item: Dictionary = m_map_privateShopItemStock[key]
		total += int(item["dwCheque"])
	return total


# PythonPrivateShop.cpp:133 CPythonPrivateShop::SetItemData
func SetItemData(c_rShopItemData: Dictionary, bIsMainPlayerPrivateShop: bool = false) -> void:
	var wPos: int = int(c_rShopItemData.get("wPos", -1))
	if wPos < 0 or wPos >= PRIVATE_SHOP_HOST_ITEM_MAX_NUM:
		return
	var entry: Dictionary = _make_empty_item()
	for k in c_rShopItemData.keys():
		entry[k] = c_rShopItemData[k]
	if bIsMainPlayerPrivateShop:
		m_aMyPrivateShopItem[wPos] = entry
	else:
		m_aPrivateShopItem[wPos] = entry


# PythonPrivateShop.cpp:146 CPythonPrivateShop::GetItemData
func GetItemData(wPos: int, bIsMainPlayerPrivateShop: bool) -> Variant:
	if wPos < 0 or wPos >= PRIVATE_SHOP_HOST_ITEM_MAX_NUM:
		return null
	if bIsMainPlayerPrivateShop:
		return m_aMyPrivateShopItem[wPos]
	return m_aPrivateShopItem[wPos]


# PythonPrivateShop.cpp:160 CPythonPrivateShop::RemoveItemData
func RemoveItemData(wPos: int, bIsMainPlayerPrivateShop: bool) -> void:
	if wPos < 0 or wPos >= PRIVATE_SHOP_HOST_ITEM_MAX_NUM:
		return
	if bIsMainPlayerPrivateShop:
		m_aMyPrivateShopItem[wPos] = _make_empty_item()
	else:
		m_aPrivateShopItem[wPos] = _make_empty_item()


# PythonPrivateShop.cpp:171 CPythonPrivateShop::ChangeItemPrice
func ChangeItemPrice(wPos: int, llGold: int, dwCheque: int) -> void:
	# Defect: PythonPrivateShop.cpp:175 did not bounds-check wPos.
	if wPos < 0 or wPos >= PRIVATE_SHOP_HOST_ITEM_MAX_NUM:
		return
	var item: Dictionary = m_aMyPrivateShopItem[wPos] if IsMainPlayerPrivateShop() else m_aPrivateShopItem[wPos]
	item["TPrice"] = {"llGold": llGold, "dwCheque": dwCheque}


# PythonPrivateShop.cpp:187 CPythonPrivateShop::MoveItem
func MoveItem(wPos: int, wChangePos: int) -> void:
	# Defect: PythonPrivateShop.cpp:193 did not bounds-check wPos or wChangePos.
	if wPos < 0 or wPos >= PRIVATE_SHOP_HOST_ITEM_MAX_NUM or wChangePos < 0 or wChangePos >= PRIVATE_SHOP_HOST_ITEM_MAX_NUM:
		return
	var is_main: bool = IsMainPlayerPrivateShop()
	if is_main:
		m_aMyPrivateShopItem[wChangePos] = (m_aMyPrivateShopItem[wPos] as Dictionary).duplicate(true)
		RemoveItemData(wPos, true)
	else:
		m_aPrivateShopItem[wChangePos] = (m_aPrivateShopItem[wPos] as Dictionary).duplicate(true)
		RemoveItemData(wPos, false)


# PythonPrivateShop.h:203-233 getters/setters
func SetMyState(bState: int) -> void: m_bMyState = bState
func SetGold(llGold: int) -> void: m_llGold = llGold
func SetCheque(dwCheque: int) -> void: m_dwCheque = dwCheque
func ChangeGold(llGold: int) -> void: m_llGold += llGold
func ChangeCheque(dwCheque: int) -> void: m_dwCheque += dwCheque
func SetLocation(lX: int, lY: int, bChannel: int) -> void:
	m_lX = lX
	m_lY = lY
	m_bChannel = bChannel
func SetMyTitle(strTitle: String) -> void: m_strMyTitle = strTitle
func SetPremiumTime(dwPremiumTime: int) -> void: m_dwPremiumTime = dwPremiumTime
func SetMyPageCount(bPageCount: int) -> void: m_bMyPageCount = bPageCount

func GetMyState() -> int: return m_bMyState
func GetGold() -> int: return m_llGold
func GetCheque() -> int: return m_dwCheque
func GetLocation() -> Array: return [m_lX, m_lY, m_bChannel]
func GetMyTitle() -> String: return m_strMyTitle
func GetPremiumTime() -> int: return m_dwPremiumTime
func GetMyPageCount() -> int: return m_bMyPageCount


# PythonPrivateShop.cpp:203 CPythonPrivateShop::GetTotalGold
func GetTotalGold() -> int:
	var total: int = GetGold()
	for item in m_aMyPrivateShopItem:
		var d: Dictionary = item
		var price: Dictionary = d["TPrice"]
		total += int(price["llGold"])
	return total


# PythonPrivateShop.cpp:213 CPythonPrivateShop::GetTotalCheque
func GetTotalCheque() -> int:
	var total: int = GetCheque()
	for item in m_aMyPrivateShopItem:
		var d: Dictionary = item
		var price: Dictionary = d["TPrice"]
		total += int(price["dwCheque"])
	return total


func SetTitle(strTitle: String) -> void: m_strTitle = strTitle
func GeTitle() -> String: return m_strTitle
func SetState(bState: int) -> void: m_bState = bState
func GetState() -> int: return m_bState
func SetPageCount(bPageCount: int) -> void: m_bPageCount = bPageCount
func GetPageCount() -> int: return m_bPageCount
func SetUnlockedSlots(wUnlockedSlots: int) -> void: m_wUnlockedSlots = wUnlockedSlots
func GetUnlockedSlots() -> int: return m_wUnlockedSlots
func SetMainPlayerPrivateShop(bIsMain: bool) -> void: m_bIsMainPlayerPrivateShop = bIsMain
func IsMainPlayerPrivateShop() -> bool: return m_bIsMainPlayerPrivateShop
func SetResultPage(bPage: int) -> void: m_bResultPage = bPage
func GetResultPage() -> int: return m_bResultPage
func SetActiveVID(dwVID: int) -> void: m_dwActiveVID = dwVID
func GetActiveVID() -> int: return m_dwActiveVID
func GetResultMaxCount() -> int: return m_vec_searchItem.size()
func SetMarketItemPriceDataLoaded(loaded: bool) -> void: m_bIsMarketPriceDataLoaded = loaded
func IsMarketItemPriceDataLoaded() -> bool: return m_bIsMarketPriceDataLoaded
func GetSaleItemMaxCount() -> int: return m_vec_saleItem.size()


# PythonPrivateShop.cpp:223 CPythonPrivateShop::ClearSearchResult
func ClearSearchResult() -> void:
	m_vec_searchItem.clear()
	m_bResultPage = 0


# PythonPrivateShop.cpp:253 CPythonPrivateShop::SetSearchItemData
func SetSearchItemData(rSearchItem: Dictionary) -> void:
	m_vec_searchItem.append(rSearchItem)


# PythonPrivateShop.cpp:258 CPythonPrivateShop::GetSearchItemData
func GetSearchItemData(wIndex: int) -> Variant:
	if wIndex < 0 or wIndex >= m_vec_searchItem.size():
		return null
	return m_vec_searchItem[wIndex]


# PythonPrivateShop.cpp:268 CPythonPrivateShop::GetSearchItemDataPos
func GetSearchItemDataPos(dwShopID: int, wPos: int) -> int:
	for i in range(m_vec_searchItem.size()):
		var item: Dictionary = m_vec_searchItem[i]
		if int(item.get("dwShopID", 0)) == dwShopID and int(item.get("wPos", -1)) == wPos:
			return i
	return -1


# PythonPrivateShop.cpp:293 CPythonPrivateShop::SetSearchItemDataState
func SetSearchItemDataState(dwShopID: int, bState: int, iPos: int = -1) -> void:
	for item in m_vec_searchItem:
		var d: Dictionary = item
		if int(d.get("dwShopID", 0)) != dwShopID:
			continue
		if iPos > -1 and iPos != int(d.get("wPos", -1)):
			continue
		d["bState"] = bState
		if iPos > -1:
			break


# PythonPrivateShop.cpp:310 CPythonPrivateShop::SetSaleItemData
func SetSaleItemData(rSale: Dictionary) -> void:
	m_vec_saleItem.append(rSale)
	m_vec_saleItem.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a.get("tTime", 0)) < int(b.get("tTime", 0))
	)


# PythonPrivateShop.cpp:322 CPythonPrivateShop::GetSaleItemData
func GetSaleItemData(wIndex: int) -> Variant:
	if wIndex < 0 or wIndex >= m_vec_saleItem.size():
		return null
	return m_vec_saleItem[wIndex]


# PythonPrivateShop.cpp:332 CPythonPrivateShop::SetMarketItemPrice
func SetMarketItemPrice(dwVnum: int, llGold: int, dwCheque: int) -> void:
	m_map_marketItemPrice[dwVnum] = {"llGold": llGold, "dwCheque": dwCheque}


# PythonPrivateShop.cpp:345 CPythonPrivateShop::GetMarketItemPrice
func GetMarketItemPrice(dwVnum: int) -> Variant:
	if not m_map_marketItemPrice.has(dwVnum):
		return null
	return m_map_marketItemPrice[dwVnum]


# FileLoader.cpp:146 CMemoryTextFileLoader::Bind
static func _BindLines(buf: PackedByteArray) -> Array[PackedByteArray]:
	var lines: Array[PackedByteArray] = []
	var line := PackedByteArray()
	var pos := 0
	while pos < buf.size():
		var c := buf[pos]
		pos += 1
		if c == 0x0A or c == 0x0D:
			if pos < buf.size() and (buf[pos] == 0x0A or buf[pos] == 0x0D):
				pos += 1
			lines.append(line)
			line = PackedByteArray()
		else:
			line.append(c)
	lines.append(line)
	return lines


# FileLoader.cpp:13 CMemoryTextFileLoader::SplitLineByTab
static func _SplitLineByTab(line: PackedByteArray) -> PackedStringArray:
	var tokens := PackedStringArray()
	if line.is_empty():
		return tokens
	for token in line.get_string_from_ascii().split("\t"):
		tokens.append(token)
	return tokens


# PythonPrivateShopManager.cpp:531 CPythonPrivateShop::LoadDecoration
func LoadDecoration(c_szFilePath: String) -> bool:
	var vfs: Object = (Engine.get_main_loop() as SceneTree).root.get_node_or_null("VFS")
	if vfs == null or not vfs.file_exists(c_szFilePath):
		print("CPythonPrivateShop::LoadDecoration(c_szFileName=%s) - Load Error" % c_szFilePath)
		return false

	m_vec_appearanceDeco.clear()
	m_vec_titleDeco.clear()

	var lines := _BindLines(vfs.read_bytes(c_szFilePath))
	for i in lines.size():
		var kTokenVector := _SplitLineByTab(lines[i])
		if kTokenVector.is_empty():
			continue

		var bDecoType := kTokenVector[0].to_int() & 0xFF

		if bDecoType == DECO_TYPE_APPEARANCE:
			if kTokenVector.size() < APPEARANCE_MAX_TOKEN:
				print("CPythonPrivateShop::LoadDecoration(%s) - StrangeLine in %d" % [c_szFilePath, i])
				continue
			m_vec_appearanceDeco.append({"stName": kTokenVector[APPEARANCE_TOKEN_NAME],
				"dwVnum": kTokenVector[APPEARANCE_TOKEN_VNUM].to_int()})
		elif bDecoType == DECO_TYPE_TITLE:
			if kTokenVector.size() < TITLE_MAX_TOKEN:
				print("CPythonPrivateShop::LoadDecoration(%s) - StrangeLine in %d" % [c_szFilePath, i])
				continue
			m_vec_titleDeco.append({"stName": kTokenVector[TITLE_TOKEN_NAME],
				"stPath": kTokenVector[TITLE_TOKEN_PATH],
				"stTextColor": kTokenVector[TITLE_TOKEN_TEXTCOLOR]})

	return true


# PythonPrivateShop.h:262
func GetAppearanceDecoMaxCount() -> int:
	return m_vec_appearanceDeco.size()


# PythonPrivateShop.h:263
func GetTitleDecoMaxCount() -> int:
	return m_vec_titleDeco.size()


# PythonPrivateShopManager.cpp:587 GetAppearanceDeco
func GetAppearanceDeco(index: int) -> Variant:
	if index < 0 or index >= m_vec_appearanceDeco.size():
		return null
	return m_vec_appearanceDeco[index]


# PythonPrivateShopManager.cpp:596 GetTitleDeco
func GetTitleDeco(index: int) -> Variant:
	if index < 0 or index >= m_vec_titleDeco.size():
		return null
	return m_vec_titleDeco[index]


# Packet.h:3413 EPrivateShopGCSubheader
const SUBHEADER_GC_PRIVATE_SHOP_ADD_ENTITY := 0
const SUBHEADER_GC_PRIVATE_SHOP_DEL_ENTITY := 1
const SUBHEADER_GC_PRIVATE_SHOP_TITLE := 2
const SUBHEADER_GC_PRIVATE_SHOP_LOAD := 3
const SUBHEADER_GC_PRIVATE_SHOP_SET_ITEM := 4
const SUBHEADER_GC_PRIVATE_SHOP_SET_SALE := 5
const SUBHEADER_GC_PRIVATE_SHOP_BALANCE_UPDATE := 6
const SUBHEADER_GC_PRIVATE_SHOP_OPEN_PANEL := 7
const SUBHEADER_GC_PRIVATE_SHOP_CLOSE_PANEL := 8
const SUBHEADER_GC_PRIVATE_SHOP_CLOSE := 9
const SUBHEADER_GC_PRIVATE_SHOP_START := 10
const SUBHEADER_GC_PRIVATE_SHOP_END := 11
const SUBHEADER_GC_PRIVATE_SHOP_REMOVE_ITEM := 12
const SUBHEADER_GC_PRIVATE_SHOP_REMOVE_MY_ITEM := 13
const SUBHEADER_GC_PRIVATE_SHOP_ADD_ITEM := 14
const SUBHEADER_GC_PRIVATE_SHOP_STATE_UPDATE := 15
const SUBHEADER_GC_PRIVATE_SHOP_WITHDRAW := 16
const SUBHEADER_GC_PRIVATE_SHOP_ITEM_PRICE_CHANGE := 17
const SUBHEADER_GC_PRIVATE_SHOP_ITEM_MOVE := 18
const SUBHEADER_GC_PRIVATE_SHOP_TITLE_CHANGE := 19
const SUBHEADER_GC_PRIVATE_SHOP_UNLOCKED_SLOTS_CHANGE := 20
const SUBHEADER_GC_PRIVATE_SHOP_SEARCH_OPEN_LOOK_MODE := 21
const SUBHEADER_GC_PRIVATE_SHOP_SEARCH_OPEN_TRADE_MODE := 22
const SUBHEADER_GC_PRIVATE_SHOP_SEARCH_RESULT := 23
const SUBHEADER_GC_PRIVATE_SHOP_SEARCH_UPDATE := 24
const SUBHEADER_GC_PRIVATE_SHOP_MARKET_ITEM_PRICE_DATA_RESULT := 25
const SUBHEADER_GC_PRIVATE_SHOP_MARKET_ITEM_PRICE_RESULT := 26


func _call_game(method: String, args: Array = []) -> void:
	var ns: Object = _get_network_stream()
	if ns != null and ns.has_method("_CallPhaseWnd"):
		ns.call("_CallPhaseWnd", CPythonNetworkStream.PHASE_WINDOW_GAME, method, args)


# PythonNetworkStreamPhaseGame.cpp:6739-7108 CPythonNetworkStream::RecvPrivateShop subheader dispatch
func RecvPrivateShop(sub_header: int, body: PackedByteArray) -> void:
	match sub_header:
		SUBHEADER_GC_PRIVATE_SHOP_ADD_ENTITY:
			var sz := Packet.SizeOf("TPacketGCPrivateShopAddEntity")
			if body.size() < sz:
				return
			var p := Packet.Decode("TPacketGCPrivateShopAddEntity", body, 0)
			var lx := int(p["lX"])
			var ly := int(p["lY"])
			var ns: Object = _get_network_stream()
			if ns != null and ns.has_method("__GlobalPositionToLocalPosition"):
				var pos := [lx, ly]
				ns.call("__GlobalPositionToLocalPosition", pos)
				lx = int(pos[0])
				ly = int(pos[1])
			var vid := int(p["dwVID"])
			var vnum := int(p["dwVnum"])
			var owner_name := Packet.CString(p["szName"])
			var title := Packet.CString(p["szTitle"])
			var title_type := int(p["bTitleType"])
			CPythonPrivateShopManager.Instance().CreatePrivateShopInstance(
				vid, vnum, owner_name, float(lx), float(ly), float(int(p["lZ"])))
			_call_game("AddPrivateShopTitleBoard", [vid, title, title_type])

		SUBHEADER_GC_PRIVATE_SHOP_DEL_ENTITY:
			if body.size() < 4:
				return
			var vid := body.decode_u32(0)
			CPythonPrivateShopManager.Instance().DeletePrivateShopInstance(vid)
			_call_game("RemovePrivateShopTitleBoard", [vid])

		SUBHEADER_GC_PRIVATE_SHOP_TITLE:
			var sz := Packet.SizeOf("TPacketGCPrivateShopTitle")
			if body.size() < sz:
				return
			var p := Packet.Decode("TPacketGCPrivateShopTitle", body, 0)
			var vid := int(p["dwVID"])
			var title := Packet.CString(p["szTitle"])
			if title.is_empty():
				_call_game("RemovePrivateShopTitleBoard", [vid])
			else:
				_call_game("AddPrivateShopTitleBoard", [vid, title, int(p["bTitleType"])])

		SUBHEADER_GC_PRIVATE_SHOP_LOAD:
			var sz := Packet.SizeOf("TPacketGCPrivateShopLoad")
			if body.size() < sz:
				return
			var p := Packet.Decode("TPacketGCPrivateShopLoad", body, 0)
			ClearPrivateShopStock()
			SetGold(int(p["llGold"]))
			SetCheque(int(p["dwCheque"]))
			SetLocation(int(p["lX"]), int(p["lY"]), int(p["bChannel"]))
			SetMyTitle(Packet.CString(p["szTitle"]))
			SetMyState(int(p["bState"]))
			SetMyPageCount(int(p["bPageCount"]))

		SUBHEADER_GC_PRIVATE_SHOP_SET_ITEM:
			var sz := Packet.SizeOf("TPrivateShopItemData")
			if body.size() < sz:
				return
			SetItemData(Packet.Decode("TPrivateShopItemData", body, 0), true)

		SUBHEADER_GC_PRIVATE_SHOP_SET_SALE:
			var sz := Packet.SizeOf("TPrivateShopSaleData")
			if body.size() < sz:
				return
			var p := Packet.Decode("TPrivateShopSaleData", body, 0)
			p["szCustomer"] = Packet.CString(p["szCustomer"])
			SetSaleItemData(p)

		SUBHEADER_GC_PRIVATE_SHOP_BALANCE_UPDATE:
			var sz := Packet.SizeOf("TPacketGCPrivateShopBalanceUpdate")
			if body.size() < sz:
				return
			var p := Packet.Decode("TPacketGCPrivateShopBalanceUpdate", body, 0)
			var price: Dictionary = p["TPrice"]
			ChangeGold(int(price["llGold"]))
			ChangeCheque(int(price["dwCheque"]))

		SUBHEADER_GC_PRIVATE_SHOP_OPEN_PANEL:
			SetMainPlayerPrivateShop(true)
			_call_game("OpenPrivateShopPanel", [])

		SUBHEADER_GC_PRIVATE_SHOP_CLOSE_PANEL:
			_call_game("ClosePrivateShopPanel", [])

		SUBHEADER_GC_PRIVATE_SHOP_CLOSE:
			ClearMyPrivateShop()
			_call_game("ClosePrivateShopPanel", [])

		SUBHEADER_GC_PRIVATE_SHOP_START:
			var sz := Packet.SizeOf("TPacketGCPrivateShopOpen")
			if body.size() < sz:
				return
			var p := Packet.Decode("TPacketGCPrivateShopOpen", body, 0)
			Clear()
			SetTitle(Packet.CString(p["szTitle"]))
			SetState(int(p["bState"]))
			SetPageCount(int(p["bPageCount"]))
			SetUnlockedSlots(int(p["wUnlockedSlots"]))
			SetActiveVID(int(p["dwVID"]))
			SetMainPlayerPrivateShop(false)
			var items: Array = p["aItems"]
			for item_d in items:
				if item_d is Dictionary and int(item_d.get("dwVnum", 0)) != 0:
					SetItemData(item_d, false)
			_call_game("OpenPrivateShopPanel", [])

		SUBHEADER_GC_PRIVATE_SHOP_END:
			Clear()
			_call_game("ClosePrivateShopPanel", [])

		SUBHEADER_GC_PRIVATE_SHOP_REMOVE_ITEM:
			if body.size() < 2:
				return
			RemoveItemData(body.decode_u16(0), false)

		SUBHEADER_GC_PRIVATE_SHOP_REMOVE_MY_ITEM:
			if body.size() < 2:
				return
			RemoveItemData(body.decode_u16(0), true)

		SUBHEADER_GC_PRIVATE_SHOP_ADD_ITEM:
			var sz := Packet.SizeOf("TPrivateShopItemData")
			if body.size() < sz:
				return
			SetItemData(Packet.Decode("TPrivateShopItemData", body, 0), false)

		SUBHEADER_GC_PRIVATE_SHOP_STATE_UPDATE:
			var sz := Packet.SizeOf("TPacketGCPrivateStateUpdate")
			if body.size() < sz:
				return
			var p := Packet.Decode("TPacketGCPrivateStateUpdate", body, 0)
			var bState := int(p["bState"])
			if int(p["bIsMainPlayerPrivateShop"]) != 0:
				SetMyState(bState)
				if bState == STATE_MODIFY and not IsMarketItemPriceDataLoaded():
					var ns: Object = _get_network_stream()
					if ns != null and ns.has_method("SendPrivateShopMarketItemPriceDataReqPacket"):
						ns.call("SendPrivateShopMarketItemPriceDataReqPacket")
			else:
				SetState(bState)
			_call_game("PrivateShopStateUpdate", [])

		SUBHEADER_GC_PRIVATE_SHOP_WITHDRAW:
			SetGold(0)
			SetCheque(0)

		SUBHEADER_GC_PRIVATE_SHOP_ITEM_PRICE_CHANGE:
			var sz := Packet.SizeOf("TPacketGCPrivateShopItemPriceChange")
			if body.size() < sz:
				return
			var p := Packet.Decode("TPacketGCPrivateShopItemPriceChange", body, 0)
			var price: Dictionary = p["TPrice"]
			ChangeItemPrice(int(p["wPos"]), int(price["llGold"]), int(price["dwCheque"]))

		SUBHEADER_GC_PRIVATE_SHOP_ITEM_MOVE:
			var sz := Packet.SizeOf("TPacketGCPrivateShopItemMove")
			if body.size() < sz:
				return
			var p := Packet.Decode("TPacketGCPrivateShopItemMove", body, 0)
			MoveItem(int(p["wPos"]), int(p["wChangePos"]))

		SUBHEADER_GC_PRIVATE_SHOP_TITLE_CHANGE:
			SetMyTitle(Packet.CString(body))

		SUBHEADER_GC_PRIVATE_SHOP_UNLOCKED_SLOTS_CHANGE:
			if body.size() < 2:
				return
			SetUnlockedSlots(body.decode_u16(0))

		SUBHEADER_GC_PRIVATE_SHOP_SEARCH_OPEN_LOOK_MODE:
			_call_game("OpenPrivateShopSearch", [0])

		SUBHEADER_GC_PRIVATE_SHOP_SEARCH_OPEN_TRADE_MODE:
			_call_game("OpenPrivateShopSearch", [1])

		SUBHEADER_GC_PRIVATE_SHOP_SEARCH_RESULT:
			var stride := Packet.SizeOf("TPrivateShopSearchData")
			if stride <= 0 or body.size() < stride:
				return
			var off := 0
			while off + stride <= body.size():
				var item_d := Packet.Decode("TPrivateShopSearchData", body, off)
				item_d["szOwnerName"] = Packet.CString(item_d["szOwnerName"])
				SetSearchItemData(item_d)
				off += stride
			if GetResultPage() == 0:
				SetResultPage(1)
			_call_game("PrivateShopSearchRefresh", [])

		SUBHEADER_GC_PRIVATE_SHOP_SEARCH_UPDATE:
			var sz := Packet.SizeOf("TPacketGCPrivateShopSearchUpdate")
			if body.size() < sz:
				return
			var p := Packet.Decode("TPacketGCPrivateShopSearchUpdate", body, 0)
			var shop_id := int(p["dwShopID"])
			var spec_pos := int(p["iSpecificItemPos"])
			var bState := int(p["bState"])
			if spec_pos < 0:
				SetSearchItemDataState(shop_id, bState)
				for i in range(m_vec_searchItem.size()):
					if int(m_vec_searchItem[i].get("dwShopID", 0)) == shop_id:
						_call_game("PrivateShopSearchUpdate", [i, bState])
			else:
				var idx := GetSearchItemDataPos(shop_id, spec_pos)
				if idx != -1:
					SetSearchItemDataState(shop_id, bState, spec_pos)
					_call_game("PrivateShopSearchUpdate", [idx, bState])

		SUBHEADER_GC_PRIVATE_SHOP_MARKET_ITEM_PRICE_DATA_RESULT:
			var stride := Packet.SizeOf("TMarketItemPrice")
			if stride <= 0:
				return
			var off := 0
			while off + stride <= body.size():
				var m := Packet.Decode("TMarketItemPrice", body, off)
				var pr: Dictionary = m["TPrice"]
				SetMarketItemPrice(int(m["dwVnum"]), int(pr["llGold"]), int(pr["dwCheque"]))
				off += stride
			SetMarketItemPriceDataLoaded(true)

		SUBHEADER_GC_PRIVATE_SHOP_MARKET_ITEM_PRICE_RESULT:
			var sz := Packet.SizeOf("TMarketItemPrice")
			if body.size() < sz:
				return
			var m := Packet.Decode("TMarketItemPrice", body, 0)
			var pr: Dictionary = m["TPrice"]
			SetMarketItemPrice(int(m["dwVnum"]), int(pr["llGold"]), int(pr["dwCheque"]))
			_call_game("AppendMarketItemPrice", [int(pr["llGold"]), int(pr["dwCheque"])])
