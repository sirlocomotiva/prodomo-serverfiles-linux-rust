## Port of the "shop" module (source/UserInterface/PythonShop.cpp:493).
class_name shop
extends shop_constants


# PythonShop.cpp:221 shopOpen
static func Open(isPrivateShop: Variant = false, isMainPrivateShop: Variant = false) -> void:
	CPythonShop.Instance().Open(bool(isPrivateShop), bool(isMainPrivateShop))


# PythonShop.cpp:233 shopClose
static func Close() -> void:
	CPythonShop.Instance().Close()


# PythonShop.cpp:240 shopIsOpen
static func IsOpen() -> int:
	return 1 if CPythonShop.Instance().IsOpen() else 0


# PythonShop.cpp:246 shopIsPrviateShop
static func IsPrivateShop() -> int:
	return 1 if CPythonShop.Instance().IsPrivateShop() else 0


# PythonShop.cpp:252 shopIsMainPlayerPrivateShop
static func IsMainPlayerPrivateShop() -> int:
	return 1 if CPythonShop.Instance().IsMainPlayerPrivateShop() else 0


# PythonShop.cpp:258 shopGetItemID
static func GetItemID(nPos: int) -> int:
	var item_data: Variant = CPythonShop.Instance().GetItemData(nPos)
	if item_data != null:
		return int(item_data["vnum"])
	return 0


# PythonShop.cpp:271 shopGetItemCount
static func GetItemCount(iIndex: int) -> int:
	var item_data: Variant = CPythonShop.Instance().GetItemData(iIndex)
	if item_data != null:
		return int(item_data["count"])
	return 0


# PythonShop.cpp:284 shopGetItemPrice (ENABLE_REMOVE_LIMIT_GOLD)
static func GetItemPrice(iIndex: int) -> int:
	var item_data: Variant = CPythonShop.Instance().GetItemData(iIndex)
	if item_data != null:
		return int(item_data["price"])
	return 0


# PythonShop.cpp:303 shopGetItemMetinSocket
static func GetItemMetinSocket(iIndex: int, iMetinSocketIndex: int) -> int:
	# Defect: PythonShop.cpp:314 indexed alSockets[iMetinSocketIndex] without bounds checks.
	if iMetinSocketIndex < 0 or iMetinSocketIndex >= CPythonShop.ITEM_SOCKET_SLOT_MAX_NUM:
		return 0
	var item_data: Variant = CPythonShop.Instance().GetItemData(iIndex)
	if item_data != null:
		var sockets: Array = item_data["alSockets"]
		if iMetinSocketIndex < sockets.size():
			return int(sockets[iMetinSocketIndex])
	return 0


# PythonShop.cpp:319 shopGetItemAttribute
static func GetItemAttribute(iIndex: int, iAttrSlotIndex: int) -> Array:
	if iAttrSlotIndex >= 0 and iAttrSlotIndex < CPythonShop.ITEM_ATTRIBUTE_SLOT_MAX_NUM:
		var item_data: Variant = CPythonShop.Instance().GetItemData(iIndex)
		if item_data != null:
			var attrs: Array = item_data["aAttr"]
			if iAttrSlotIndex < attrs.size():
				var attr: Dictionary = attrs[iAttrSlotIndex]
				return [int(attr["bType"]), int(attr["sValue"])]
	return [0, 0]


# PythonShop.cpp:454 shopGetTabCount
static func GetTabCount() -> int:
	return CPythonShop.Instance().GetTabCount()


# PythonShop.cpp:459 shopGetTabName
static func GetTabName(bTabIdx: int) -> String:
	return CPythonShop.Instance().GetTabName(bTabIdx)


# PythonShop.cpp:468 shopGetTabCoinType
static func GetTabCoinType(bTabIdx: int) -> int:
	return CPythonShop.Instance().GetTabCoinType(bTabIdx)


# PythonShop.cpp:478 shopGetItemTransmutation (ENABLE_CHANGELOOK_SYSTEM)
static func GetItemTransmutation(iIndex: int) -> int:
	var item_data: Variant = CPythonShop.Instance().GetItemData(iIndex)
	if item_data != null:
		return int(item_data["transmutation"])
	return 0


# PythonShop.cpp:369 shopClearPrivateShopStock
static func ClearPrivateShopStock() -> void:
	CPythonShop.Instance().ClearPrivateShopStock()


# PythonShop.cpp:374 shopAddPrivateShopItemStock (ENABLE_REMOVE_LIMIT_GOLD)
static func AddPrivateShopItemStock(bItemWindowType: int, wItemSlotIndex: int, iDisplaySlotIndex: int, iPrice: int) -> void:
	CPythonShop.Instance().AddPrivateShopItemStock(bItemWindowType, wItemSlotIndex, iDisplaySlotIndex, iPrice)


# PythonShop.cpp:398 shopDelPrivateShopItemStock
static func DelPrivateShopItemStock(bItemWindowType: int, wItemSlotIndex: int) -> void:
	CPythonShop.Instance().DelPrivateShopItemStock(bItemWindowType, wItemSlotIndex)


# PythonShop.cpp:410 shopGetPrivateShopItemPrice (ENABLE_REMOVE_LIMIT_GOLD)
static func GetPrivateShopItemPrice(bItemWindowType: int, wItemSlotIndex: int) -> int:
	return CPythonShop.Instance().GetPrivateShopItemPrice(bItemWindowType, wItemSlotIndex)


# PythonShop.cpp:428 shopBuildPrivateShop
static func BuildPrivateShop(szName: String, _iDays: int = 0) -> void:
	CPythonShop.Instance().BuildPrivateShop(szName)


# PythonShop.cpp:341 shopGetItemPriceType (ENABLE_RENEWAL_SHOPEX)
static func GetItemPriceType(nPos: int) -> int:
	var item_data: Variant = CPythonShop.Instance().GetItemData(nPos)
	if item_data != null:
		return int(item_data["price_type"])
	return 1


# PythonShop.cpp:353 shopGetItemPriceVnum (ENABLE_RENEWAL_SHOPEX)
static func GetItemPriceVnum(nPos: int) -> int:
	var item_data: Variant = CPythonShop.Instance().GetItemData(nPos)
	if item_data != null:
		return int(item_data["price_vnum"])
	return 0


# PythonShop.cpp:439 shopGetItemRefineElement (ENABLE_REFINE_ELEMENT)
static func GetItemRefineElement(iIndex: int) -> int:
	var item_data: Variant = CPythonShop.Instance().GetItemData(iIndex)
	if item_data != null:
		return int(item_data["dwRefineElement"])
	return 0
