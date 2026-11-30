## Port of the "privateShop" module (source/UserInterface/PythonPrivateShopModule.cpp:887).
class_name privateShop
extends privateShop_constants


# PythonPrivateShopModule.cpp:8 privateShopBuild
static func BuildPrivateShop(szName: String, dwPolyVnum: int, bTitleType: int, bPageCount: int) -> void:
	CPythonPrivateShop.Instance().BuildPrivateShop(szName, dwPolyVnum, bTitleType, bPageCount)


# PythonPrivateShopModule.cpp:30 privateShopClearPrivateShopStock
static func ClearPrivateShopStock() -> void:
	CPythonPrivateShop.Instance().ClearPrivateShopStock()


# PythonPrivateShopModule.cpp:35 privateShopAddItemStock
static func AddItemStock(bItemWindowType: int, wItemSlotIndex: int, iDisplaySlotIndex: int, llPrice: int, dwCheque: int) -> void:
	CPythonPrivateShop.Instance().AddPrivateShopItemStock(bItemWindowType, wItemSlotIndex, iDisplaySlotIndex, llPrice, dwCheque)


# PythonPrivateShopModule.cpp:60 privateShopDeleteItemStock
static func DeleteItemStock(bItemWindowType: int, wItemSlotIndex: int) -> void:
	CPythonPrivateShop.Instance().DelPrivateShopItemStock(bItemWindowType, wItemSlotIndex)


# PythonPrivateShopModule.cpp:74 privateShopGetStockItemPrice
static func GetStockItemPrice(bItemWindowType: int, wItemSlotIndex: int) -> int:
	var pair: Array = CPythonPrivateShop.Instance().GetPrivateShopItemPrice(bItemWindowType, wItemSlotIndex)
	return int(pair[0])


# PythonPrivateShopModule.cpp:92 privateShopGetStockChequeItemPrice
static func GetStockChequeItemPrice(bItemWindowType: int, wItemSlotIndex: int) -> int:
	var pair: Array = CPythonPrivateShop.Instance().GetPrivateShopItemPrice(bItemWindowType, wItemSlotIndex)
	return int(pair[1])


# PythonPrivateShopModule.cpp:110 privateShopGetTotalStockGold
static func GetTotalStockGold() -> int:
	return CPythonPrivateShop.Instance().GetTotalStockGold()


# PythonPrivateShopModule.cpp:115 privateShopGetTotalStockCheque
static func GetTotalStockCheque() -> int:
	return CPythonPrivateShop.Instance().GetTotalStockCheque()


# PythonPrivateShopModule.cpp:120 privateShopGetLocation
static func GetLocation() -> Array:
	return CPythonPrivateShop.Instance().GetLocation()


# PythonPrivateShopModule.cpp:135 privateShopGetMyTitle
static func GetMyTitle() -> String:
	return CPythonPrivateShop.Instance().GetMyTitle()


# PythonPrivateShopModule.cpp:130 privateShopGetTitle
static func GetTitle() -> String:
	return CPythonPrivateShop.Instance().GeTitle()


# PythonPrivateShopModule.cpp:140 privateShopGetGold
static func GetGold() -> int:
	return CPythonPrivateShop.Instance().GetGold()


# PythonPrivateShopModule.cpp:145 privateShopGetCheque
static func GetCheque() -> int:
	return CPythonPrivateShop.Instance().GetCheque()


# PythonPrivateShopModule.cpp:150 privateShopGetPremiumTime
static func GetPremiumTime() -> int:
	return CPythonPrivateShop.Instance().GetPremiumTime()


# PythonPrivateShopModule.cpp:155 privateShopGetMyState
static func GetMyState() -> int:
	return CPythonPrivateShop.Instance().GetMyState()


# PythonPrivateShopModule.cpp:160 privateShopGetState
static func GetState() -> int:
	return CPythonPrivateShop.Instance().GetState()


# PythonPrivateShopModule.cpp:165 privateShopGetPageCount
static func GetPageCount() -> int:
	return CPythonPrivateShop.Instance().GetPageCount()


# PythonPrivateShopModule.cpp:170 privateShopGetMyPageCount
static func GetMyPageCount() -> int:
	return CPythonPrivateShop.Instance().GetMyPageCount()


# PythonPrivateShopModule.cpp:175 privateShopGetTotalGold
static func GetTotalGold() -> int:
	return CPythonPrivateShop.Instance().GetTotalGold()


# PythonPrivateShopModule.cpp:180 privateShopGetTotalCheque
static func GetTotalCheque() -> int:
	return CPythonPrivateShop.Instance().GetTotalCheque()


# PythonPrivateShopModule.cpp:185 privateShopGetUnlockedSlots
static func GetUnlockedSlots() -> int:
	var inst: CPythonPrivateShop = CPythonPrivateShop.Instance()
	if inst.IsMainPlayerPrivateShop():
		var plr: Object = CPythonPrivateShop._get_player()
		if plr != null and plr.has_method("GetStatus"):
			return int(plr.call("GetStatus", CPythonPrivateShop.POINT_PRIVATE_SHOP_UNLOCKED_SLOT))
		return 0
	return inst.GetUnlockedSlots()


# PythonPrivateShopModule.cpp:195 privateShopGetActiveVID
static func GetActiveVID() -> int:
	return CPythonPrivateShop.Instance().GetActiveVID()


# PythonPrivateShopModule.cpp:200 privateShopGetItemVnum
static func GetItemVnum(iPos: int) -> int:
	var inst: CPythonPrivateShop = CPythonPrivateShop.Instance()
	var item: Variant = inst.GetItemData(iPos, inst.IsMainPlayerPrivateShop())
	if item != null:
		return int(item["dwVnum"])
	return 0


# PythonPrivateShopModule.cpp:215 privateShopGetItemCount
static func GetItemCount(iPos: int) -> int:
	var inst: CPythonPrivateShop = CPythonPrivateShop.Instance()
	var item: Variant = inst.GetItemData(iPos, inst.IsMainPlayerPrivateShop())
	if item != null:
		return int(item["dwCount"])
	return 0


# PythonPrivateShopModule.cpp:230 privateShopGetItemPrice
static func GetItemPrice(iPos: int) -> int:
	var inst: CPythonPrivateShop = CPythonPrivateShop.Instance()
	var item: Variant = inst.GetItemData(iPos, inst.IsMainPlayerPrivateShop())
	if item != null:
		var price: Dictionary = item["TPrice"]
		return int(price["llGold"])
	return 0


# PythonPrivateShopModule.cpp:245 privateShopGetChequeItemPrice
static func GetChequeItemPrice(iPos: int) -> int:
	var inst: CPythonPrivateShop = CPythonPrivateShop.Instance()
	var item: Variant = inst.GetItemData(iPos, inst.IsMainPlayerPrivateShop())
	if item != null:
		var price: Dictionary = item["TPrice"]
		return int(price["dwCheque"])
	return 0


# PythonPrivateShopModule.cpp:260 privateShopGetItemMetinSocket
static func GetItemMetinSocket(iPos: int, iMetinSocketIndex: int) -> int:
	# Defect: PythonPrivateShopModule.cpp:274 did not bounds-check iMetinSocketIndex.
	if iMetinSocketIndex < 0 or iMetinSocketIndex >= CPythonPrivateShop.ITEM_SOCKET_SLOT_MAX_NUM:
		return 0
	var inst: CPythonPrivateShop = CPythonPrivateShop.Instance()
	var item: Variant = inst.GetItemData(iPos, inst.IsMainPlayerPrivateShop())
	if item != null:
		var sockets: Array = item["alSockets"]
		if iMetinSocketIndex < sockets.size():
			return int(sockets[iMetinSocketIndex])
	return 0


# PythonPrivateShopModule.cpp:279 privateShopGetItemAttribute
static func GetItemAttribute(iPos: int, iAttrSlotIndex: int) -> Array:
	if iAttrSlotIndex >= 0 and iAttrSlotIndex < CPythonPrivateShop.ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		var inst: CPythonPrivateShop = CPythonPrivateShop.Instance()
		var item: Variant = inst.GetItemData(iPos, inst.IsMainPlayerPrivateShop())
		if item != null:
			var attrs: Array = item["aAttr"]
			if iAttrSlotIndex < attrs.size():
				var attr: Dictionary = attrs[iAttrSlotIndex]
				return [int(attr["bType"]), int(attr["sValue"])]
	return [0, 0]


# PythonPrivateShopModule.cpp:302 privateShopClearSearchResult
static func ClearSearchResult() -> void:
	CPythonPrivateShop.Instance().ClearSearchResult()


# PythonPrivateShopModule.cpp:308 privateShopGetSearchResultMaxCount
static func GetSearchResultMaxCount() -> int:
	return CPythonPrivateShop.Instance().GetResultMaxCount()


# PythonPrivateShopModule.cpp:313 privateShopGetSearchResultPage
static func GetSearchResultPage() -> int:
	return CPythonPrivateShop.Instance().GetResultPage()


# PythonPrivateShopModule.cpp:318 privateShopSetSearchResultPage
static func SetSearchResultPage(iPage: int) -> void:
	CPythonPrivateShop.Instance().SetResultPage(iPage & 0xFF)


# PythonPrivateShopModule.cpp:329 privateShopGetSearchResult
static func GetSearchResult(iPos: int) -> Array:
	var item: Variant = CPythonPrivateShop.Instance().GetSearchItemData(iPos)
	if item == null:
		return [0, "", 0, 0, 0, 0]
	var d: Dictionary = item
	var price: Dictionary = d.get("TPrice", {"llGold": 0, "dwCheque": 0})
	return [
		int(d.get("dwVnum", 0)),
		str(d.get("szOwnerName", "")),
		int(d.get("dwCount", 0)),
		int(price.get("llGold", 0)),
		int(price.get("dwCheque", 0)),
		int(d.get("bState", 0)),
	]


# PythonPrivateShopModule.cpp:342 privateShopGetSearchItemVnum
static func GetSearchItemVnum(iPos: int) -> int:
	var item: Variant = CPythonPrivateShop.Instance().GetSearchItemData(iPos)
	if item != null:
		return int(item.get("dwVnum", 0))
	return 0


# PythonPrivateShopModule.cpp:355 privateShopGetSearchItemMetinSocket
static func GetSearchItemMetinSocket(iPos: int, iMetinSocketIndex: int) -> int:
	# Defect: PythonPrivateShopModule.cpp:367 did not bounds-check iMetinSocketIndex.
	if iMetinSocketIndex < 0 or iMetinSocketIndex >= CPythonPrivateShop.ITEM_SOCKET_SLOT_MAX_NUM:
		return 0
	var item: Variant = CPythonPrivateShop.Instance().GetSearchItemData(iPos)
	if item != null:
		var sockets: Array = item.get("alSockets", [])
		if iMetinSocketIndex < sockets.size():
			return int(sockets[iMetinSocketIndex])
	return 0


# PythonPrivateShopModule.cpp:372 privateShopGetSearchItemAttribute
static func GetSearchItemAttribute(iPos: int, iAttrSlotIndex: int) -> Array:
	if iAttrSlotIndex >= 0 and iAttrSlotIndex < CPythonPrivateShop.ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		var item: Variant = CPythonPrivateShop.Instance().GetSearchItemData(iPos)
		if item != null:
			var attrs: Array = item.get("aAttr", [])
			if iAttrSlotIndex < attrs.size():
				var attr: Dictionary = attrs[iAttrSlotIndex]
				return [int(attr["bType"]), int(attr["sValue"])]
	return [0, 0]


# PythonPrivateShopModule.cpp:392 privateShopGetSeachItemVID (sic: Seach)
static func GetSeachItemVID(iPos: int) -> int:
	var item: Variant = CPythonPrivateShop.Instance().GetSearchItemData(iPos)
	if item != null:
		return int(item.get("dwShopID", 0))
	return 0


# PythonPrivateShopModule.cpp:405 privateShopGetSaleItemMaxCount
static func GetSaleItemMaxCount() -> int:
	return CPythonPrivateShop.Instance().GetSaleItemMaxCount()


# PythonPrivateShopModule.cpp:436 privateShopGetSaleItem
static func GetSaleItem(iPos: int) -> Array:
	var sale: Variant = CPythonPrivateShop.Instance().GetSaleItemData(iPos)
	if sale == null:
		return ["", 0]
	var d: Dictionary = sale
	var t_item: Dictionary = d.get("TItem", {})
	var vnum: int = int(t_item.get("dwVnum", 0))
	var item_mgr: Object = CPythonPrivateShop._get_item_manager()
	if item_mgr != null and item_mgr.has_method("GetItemDataPointer"):
		var item_data: Variant = item_mgr.call("GetItemDataPointer", vnum)
		if item_data != null:
			if item_data is Dictionary:
				return [str(item_data.get("szLocaleName", item_data.get("szName", ""))), int(d.get("tTime", 0))]
			elif item_data is Object and item_data.has_method("GetName"):
				return [str(item_data.call("GetName")), int(d.get("tTime", 0))]
	return ["", 0]


# PythonPrivateShopModule.cpp:410 privateShopGetSaleCustomerName
static func GetSaleCustomerName(iPos: int) -> String:
	var sale: Variant = CPythonPrivateShop.Instance().GetSaleItemData(iPos)
	if sale != null:
		return str(sale.get("szCustomer", ""))
	return ""


# PythonPrivateShopModule.cpp:423 privateShopGetSaleTime
static func GetSaleTime(iPos: int) -> int:
	var sale: Variant = CPythonPrivateShop.Instance().GetSaleItemData(iPos)
	if sale != null:
		return int(sale.get("tTime", 0))
	return 0


# PythonPrivateShopModule.cpp:453 privateShopGetSaleItemVnum
static func GetSaleItemVnum(iPos: int) -> int:
	var sale: Variant = CPythonPrivateShop.Instance().GetSaleItemData(iPos)
	if sale != null:
		var t_item: Dictionary = sale.get("TItem", {})
		return int(t_item.get("dwVnum", 0))
	return 0


# PythonPrivateShopModule.cpp:466 privateShopGetSaleItemCount
static func GetSaleItemCount(iPos: int) -> int:
	var sale: Variant = CPythonPrivateShop.Instance().GetSaleItemData(iPos)
	if sale != null:
		var t_item: Dictionary = sale.get("TItem", {})
		return int(t_item.get("dwCount", 0))
	return 0


# PythonPrivateShopModule.cpp:479 privateShopGetSaleItemPrice
static func GetSaleItemPrice(iPos: int) -> int:
	var sale: Variant = CPythonPrivateShop.Instance().GetSaleItemData(iPos)
	if sale != null:
		var t_item: Dictionary = sale.get("TItem", {})
		var price: Dictionary = t_item.get("TPrice", {"llGold": 0, "dwCheque": 0})
		return int(price.get("llGold", 0))
	return 0


# PythonPrivateShopModule.cpp:492 privateShopGetSaleChequeItemPrice
static func GetSaleChequeItemPrice(iPos: int) -> int:
	var sale: Variant = CPythonPrivateShop.Instance().GetSaleItemData(iPos)
	if sale != null:
		var t_item: Dictionary = sale.get("TItem", {})
		var price: Dictionary = t_item.get("TPrice", {"llGold": 0, "dwCheque": 0})
		return int(price.get("dwCheque", 0))
	return 0


# PythonPrivateShopModule.cpp:505 privateShopGetSaleItemMetinSocket
static func GetSaleItemMetinSocket(iPos: int, iMetinSocketIndex: int) -> int:
	# Defect: PythonPrivateShopModule.cpp:517 did not bounds-check iMetinSocketIndex.
	if iMetinSocketIndex < 0 or iMetinSocketIndex >= CPythonPrivateShop.ITEM_SOCKET_SLOT_MAX_NUM:
		return 0
	var sale: Variant = CPythonPrivateShop.Instance().GetSaleItemData(iPos)
	if sale != null:
		var t_item: Dictionary = sale.get("TItem", {})
		var sockets: Array = t_item.get("alSockets", [])
		if iMetinSocketIndex < sockets.size():
			return int(sockets[iMetinSocketIndex])
	return 0


# PythonPrivateShopModule.cpp:522 privateShopGetSaleItemAttribute
static func GetSaleItemAttribute(iPos: int, iAttrSlotIndex: int) -> Array:
	if iAttrSlotIndex >= 0 and iAttrSlotIndex < CPythonPrivateShop.ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		var sale: Variant = CPythonPrivateShop.Instance().GetSaleItemData(iPos)
		if sale != null:
			var t_item: Dictionary = sale.get("TItem", {})
			var attrs: Array = t_item.get("aAttr", [])
			if iAttrSlotIndex < attrs.size():
				var attr: Dictionary = attrs[iAttrSlotIndex]
				return [int(attr["bType"]), int(attr["sValue"])]
	return [0, 0]


# PythonPrivateShopModule.cpp:542 privateShopIsMarketItemPriceDataLoaded
static func IsMarketItemPriceDataLoaded() -> int:
	return 1 if CPythonPrivateShop.Instance().IsMarketItemPriceDataLoaded() else 0


# PythonPrivateShopModule.cpp:547 privateShopGetMarketItemPrice
static func GetMarketItemPrice(dwVnum: int) -> Array:
	var price: Variant = CPythonPrivateShop.Instance().GetMarketItemPrice(dwVnum)
	if price == null:
		return [-1, -1]
	var d: Dictionary = price
	return [int(d.get("llGold", 0)), int(d.get("dwCheque", 0))]


# PythonPrivateShopModule.cpp:560 privateShopIsMainPlayerPrivateShop
static func IsMainPlayerPrivateShop() -> int:
	return 1 if CPythonPrivateShop.Instance().IsMainPlayerPrivateShop() else 0


# PythonPrivateShopModule.cpp:565 privateShopGetName
static func GetName(iVirtualID: int) -> String:
	var inst: Variant = CPythonPrivateShopManager.Instance().GetPrivateShopInstance(iVirtualID)
	if inst == null:
		return ""
	return str(inst["strName"])


# PythonPrivateShopModule.cpp:578 privateShopGetProjectPosition
static func GetProjectPosition(iVirtualID: int, iHeight: int) -> Array:
	var inst: Variant = CPythonPrivateShopManager.Instance().GetPrivateShopInstance(iVirtualID)
	if inst == null:
		return [-100, -100]
	var app_scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_application.gd")
	if app_scr != null and app_scr.has_method("Instance"):
		var app_inst: Object = app_scr.call("Instance")
		if app_inst != null and app_inst.has_method("_GetCurrentCamera"):
			var cam_node: Variant = app_inst.call("_GetCurrentCamera")
			var cam3d: Camera3D = cam_node.get("camera") as Camera3D if cam_node != null else null
			if cam3d != null and is_instance_valid(cam3d):
				var gpos := CInstanceBase.Metin2ToGodotPos(Vector3(float(inst["x"]), -float(inst["y"]), float(inst["z"]) + float(iHeight)))
				if cam3d.is_position_behind(gpos):
					return [-100, -100]
				var sp: Vector2 = cam3d.unproject_position(gpos)
				return [int(sp.x), int(sp.y)]
	var grp_obj: Object = CPythonPrivateShopManager._get_graphic()
	if grp_obj != null and grp_obj.has_method("ProjectPosition"):
		var proj: Variant = grp_obj.call("ProjectPosition", float(inst["x"]), float(inst["y"]), float(inst["z"]) + float(iHeight))
		if proj is Array and proj.size() >= 3:
			if int(proj[2]) == 1:
				return [-100, -100]
			return [int(proj[0]), int(proj[1])]
		elif proj is Vector3:
			var v: Vector3 = proj
			if int(v.z) == 1:
				return [-100, -100]
			return [int(v.x), int(v.y)]
	return [-100, -100]


# PythonPrivateShopModule.cpp:613 privateShopGetMainCharacterDistance
static func GetMainCharacterDistance(iVirtualID: int) -> float:
	var inst: Variant = CPythonPrivateShopManager.Instance().GetPrivateShopInstance(iVirtualID)
	if inst == null:
		return -1.0
	if not bool(inst.get("visible", true)):
		return -1.0
	var plr: Object = CPythonPrivateShopManager._get_player()
	if plr == null or not plr.has_method("NEW_GetMainActorPosition"):
		return -1.0
	var main_pos: Variant = plr.call("NEW_GetMainActorPosition")
	var mx: float = 0.0
	var my: float = 0.0
	if main_pos is Vector3:
		mx = (main_pos as Vector3).x
		my = (main_pos as Vector3).y
	elif main_pos is Array and main_pos.size() >= 2:
		mx = float(main_pos[0])
		my = float(main_pos[1])
	var fdx: float = mx - float(inst["x"])
	var fdy: float = my - (-float(inst["y"]))
	return sqrt((fdx * fdx) + (fdy * fdy))


# PythonPrivateShopModule.cpp:645 privateShopCreatePrivateShopSearchPos
static func CreatePrivateShopSearchPos(c_szOwnerName: String) -> void:
	var mgr: CPythonPrivateShopManager = CPythonPrivateShopManager.Instance()
	var vid: int = mgr.GetPrivateShopInstanceVID(c_szOwnerName)
	if vid != 0:
		mgr.SelectSearchPrivateShop(vid)


# PythonPrivateShopModule.cpp:658 privateShopDeletePrivateShopSearchPos
static func DeletePrivateShopSearchPos(c_szOwnerName: Variant = null) -> void:
	var mgr: CPythonPrivateShopManager = CPythonPrivateShopManager.Instance()
	if c_szOwnerName == null:
		mgr.ClearSelectedSearchPrivateShop()
	else:
		var vid: int = mgr.GetPrivateShopInstanceVID(str(c_szOwnerName))
		if vid != 0:
			mgr.UnselectSearchPrivateShop(vid)


# PythonPrivateShopModule.cpp:682 privateShopGetAppearanceDecoMaxCount
static func GetAppearanceDecoMaxCount() -> int:
	return CPythonPrivateShop.Instance().GetAppearanceDecoMaxCount()


# PythonPrivateShopModule.cpp:687 privateShopGetTitleDecoMaxCount
static func GetTitleDecoMaxCount() -> int:
	return CPythonPrivateShop.Instance().GetTitleDecoMaxCount()


# PythonPrivateShopModule.cpp:692 privateShopGetAppearanceDeco
static func GetAppearanceDeco(iPos: int) -> Array:
	var pAppearanceDeco: Variant = CPythonPrivateShop.Instance().GetAppearanceDeco(iPos)
	if pAppearanceDeco == null:
		return ["", 0]
	return [pAppearanceDeco["stName"], pAppearanceDeco["dwVnum"]]


# PythonPrivateShopModule.cpp:705 privateShopGetTitleDeco
static func GetTitleDeco(iPos: int) -> Array:
	var pTitleDeco: Variant = CPythonPrivateShop.Instance().GetTitleDeco(iPos)
	if pTitleDeco == null:
		return ["", "", ""]
	return [pTitleDeco["stName"], pTitleDeco["stPath"], pTitleDeco["stTextColor"]]
