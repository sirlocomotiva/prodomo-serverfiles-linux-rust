## Port of the "item" module (source/UserInterface/PythonItemModule.cpp). Functions are ported by the ports that need them.
class_name item
extends item_constants

# A call whose arguments the original refuses (Py_BuildException, Py_BadArgument) reports the
# error with push_error and returns null. A tuple is an Array.


static func __BuildException(c_szFunc: String, c_szMsg: String = "bad arguments") -> Variant:
	push_error("item.%s: %s" % [c_szFunc, c_szMsg])
	return null


static func _Selected() -> CItemData:
	return CItemManager.Instance().GetSelectedItemDataPointer()


# PythonItemModule.cpp:11 itemSetUseSoundFileName
static func SetUseSoundFileName(iUseSound: int, szFileName: String) -> void:
	CPythonItem.Instance().SetUseSoundFileName(iUseSound, szFileName)


# PythonItemModule.cpp:25 itemIsWeddingItem
static func IsWeddingItem(dwItemIndex: Variant = null) -> Variant:
	if dwItemIndex == null:
		var pItemData := _Selected()
		if not pItemData:
			return __BuildException("IsWeddingItem", "No item selected!")
		dwItemIndex = pItemData.GetIndex()
	match int(dwItemIndex) & 0xffffffff:
		CItemData.WEDDING_TUXEDO1, CItemData.WEDDING_TUXEDO2, CItemData.WEDDING_TUXEDO3, \
				CItemData.WEDDING_TUXEDO4, CItemData.WEDDING_BRIDE_DRESS1, \
				CItemData.WEDDING_BRIDE_DRESS2, CItemData.WEDDING_BRIDE_DRESS3, \
				CItemData.WEDDING_BRIDE_DRESS4, CItemData.WEDDING_BOUQUET1, \
				CItemData.WEDDING_BOUQUET2:
			return 1
	return 0


# PythonItemModule.cpp:69 itemGetItemNameByVnum
static func GetItemNameByVnum(dwItemIndex: int) -> String:
	if not CItemManager.Instance().SelectItemData(dwItemIndex):
		push_error("Cannot find item by vnum %d" % (dwItemIndex & 0xffffffff))
		return ""
	return _Selected().GetName()


# PythonItemModule.cpp:86 itemSetDropSoundFileName
static func SetDropSoundFileName(iDropSound: int, szFileName: String) -> void:
	CPythonItem.Instance().SetDropSoundFileName(iDropSound, szFileName)


# PythonItemModule.cpp:101 itemSelectItem
static func SelectItem(iIndex: int) -> void:
	if not CItemManager.Instance().SelectItemData(iIndex):
		push_error("Cannot find item by %d" % iIndex)
		CItemManager.Instance().SelectItemData(60001)


# PythonItemModule.cpp:116 itemGetItemName
static func GetItemName() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetItemName", "no selected item data")
	return pItemData.GetName()


# PythonItemModule.cpp:125 itemGetItemDescription
static func GetItemDescription() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetItemDescription", "no selected item data")
	return pItemData.GetDescription()


# PythonItemModule.cpp:134 itemGetItemSummary
static func GetItemSummary() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetItemSummary", "no selected item data")
	return pItemData.GetSummary()


# PythonItemModule.cpp:143 itemGetIconImage: the image handle (a CGraphicImage), or null where
# the original's handle is 0.
static func GetIconImage() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetIconImage", "no selected item data")
	return pItemData.GetIconImage()


# PythonItemModule.cpp:159 itemGetIconImageFileName
static func GetIconImageFileName() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetIconImageFileName", "no selected item data")
	var pImage := pItemData.GetIconImage()
	if not pImage:
		return "Noname"
	return pImage.GetFileName()


# PythonItemModule.cpp:172 itemGetItemSize: (1, size).
static func GetItemSize() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetItemSize", "no selected item data")
	return [1, pItemData.GetSize()]


# PythonItemModule.cpp:181 itemGetItemType
static func GetItemType() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetItemType", "no selected item data")
	return pItemData.GetType()


# PythonItemModule.cpp:190 itemGetItemSubType
static func GetItemSubType() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetItemSubType", "no selected item data")
	return pItemData.GetSubType()


# PythonItemModule.cpp:199 itemGetIBuyItemPrice
static func GetIBuyItemPrice() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetIBuyItemPrice", "no selected item data")
	return pItemData.GetIBuyItemPrice()


# PythonItemModule.cpp:209 itemGetISellItemPrice
static func GetISellItemPrice() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetISellItemPrice", "no selected item data")
	return pItemData.GetISellItemPrice()


# PythonItemModule.cpp:220 itemIsAntiFlag
static func IsAntiFlag(iFlag: int) -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("IsAntiFlag", "no selected item data")
	return int(pItemData.IsAntiFlag(iFlag & 0xffffffff))


# PythonItemModule.cpp:233 itemIsFlag
static func IsFlag(iFlag: int) -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("IsFlag", "no selected item data")
	return int(pItemData.IsFlag(iFlag & 0xffffffff))


# PythonItemModule.cpp:246 itemIsWearableFlag
static func IsWearableFlag(iFlag: int) -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("IsWearableFlag", "no selected item data")
	return int(pItemData.IsWearableFlag(iFlag & 0xffffffff))


# PythonItemModule.cpp:259 itemIs1GoldItem
static func Is1GoldItem() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("Is1GoldItem", "no selected item data")
	return int(pItemData.IsFlag(CItemData.ITEM_FLAG_COUNT_PER_1GOLD))


# PythonItemModule.cpp:268 itemGetLimit: (type, value).
static func GetLimit(iValueIndex: int) -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetLimit", "Not yet select item data")
	var ItemLimit: Variant = pItemData.GetLimit(iValueIndex)
	if ItemLimit == null:
		return __BuildException("GetLimit")
	return [ItemLimit["bType"], ItemLimit["lValue"]]


# PythonItemModule.cpp:285 itemGetAffect: (type, value); a two-handed weapon's attack speed
# loses TWOHANDED_WEWAPON_ATT_SPEED_DECREASE_VALUE.
static func GetAffect(iValueIndex: int) -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetAffect", "Not yet select item data")
	var ItemApply: Variant = pItemData.GetApply(iValueIndex)
	if ItemApply == null:
		return __BuildException("GetAffect")
	if CItemData.APPLY_ATT_SPEED == ItemApply["bType"] \
			and CItemData.ITEM_TYPE_WEAPON == pItemData.GetType() \
			and CItemData.WEAPON_TWO_HANDED == pItemData.GetSubType():
		ItemApply["lValue"] -= CItemData.TWOHANDED_WEWAPON_ATT_SPEED_DECREASE_VALUE
	return [ItemApply["bType"], ItemApply["lValue"]]


# PythonItemModule.cpp:307 itemGetValue
static func GetValue(iValueIndex: int) -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetValue", "Not yet select item data")
	return pItemData.GetValue(iValueIndex)


# PythonItemModule.cpp:320 itemGetSocket
static func GetSocket(iValueIndex: int) -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetSocket", "Not yet select item data")
	return pItemData.GetSocket(iValueIndex)


# PythonItemModule.cpp:333 itemGetIconInstance
static func GetIconInstance() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetIconInstance", "Not yet select item data")
	var pImage := pItemData.GetIconImage()
	if not pImage:
		return __BuildException("GetIconInstance", "Cannot get icon image by %d" % pItemData.GetIndex())
	var pImageInstance := CGraphicImageInstance.New()
	pImageInstance.SetImagePointer(pImage)
	return pImageInstance


# PythonItemModule.cpp:349 itemDeleteIconInstance
static func DeleteIconInstance(iHandle: Variant) -> void:
	if iHandle is CGraphicImageInstance:
		CGraphicImageInstance.Delete(iHandle)


# PythonItemModule.cpp:360 itemIsEquipmentVID
static func IsEquipmentVID(iItemVID: int) -> Variant:
	CItemManager.Instance().SelectItemData(iItemVID)
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("IsEquipmentVID", "Not yet select item data")
	return int(pItemData.IsEquipment())


# PythonItemModule.cpp:375 itemGetUseType
static func GetUseType(iItemVID: int) -> Variant:
	CItemManager.Instance().SelectItemData(iItemVID)
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetUseType", "Can't find select item data")
	return pItemData.GetUseTypeString()


# PythonItemModule.cpp:389 itemIsRefineScroll
static func IsRefineScroll(iItemIndex: int) -> Variant:
	CItemManager.Instance().SelectItemData(iItemIndex)
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("IsRefineScroll", "Can't find select item data")
	if pItemData.GetType() != CItemData.ITEM_TYPE_USE:
		return 0
	if pItemData.GetSubType() == CItemData.USE_TUNING:
		return 1
	return 0


# PythonItemModule.cpp:413 itemIsDetachScroll
static func IsDetachScroll(iItemIndex: int) -> Variant:
	CItemManager.Instance().SelectItemData(iItemIndex)
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("IsDetachScroll", "Can't find select item data")
	if pItemData.GetType() == CItemData.ITEM_TYPE_USE and pItemData.GetSubType() == CItemData.USE_DETACHMENT:
		return 1
	return 0


# PythonItemModule.cpp:435 itemCanAddToQuickSlotItem
static func CanAddToQuickSlotItem(iItemIndex: int) -> Variant:
	CItemManager.Instance().SelectItemData(iItemIndex)
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("CanAddToQuickSlotItem", "Can't find select item data")
	if CItemData.ITEM_TYPE_USE == pItemData.GetType() or CItemData.ITEM_TYPE_QUEST == pItemData.GetType():
		return 1
	return 0


# PythonItemModule.cpp:454 itemIsKey
static func IsKey(iItemIndex: int) -> Variant:
	CItemManager.Instance().SelectItemData(iItemIndex)
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("IsKey", "Can't find select item data")
	return int(CItemData.ITEM_TYPE_TREASURE_KEY == pItemData.GetType())


# PythonItemModule.cpp:473 itemIsMetin
static func IsMetin(iItemIndex: int) -> Variant:
	CItemManager.Instance().SelectItemData(iItemIndex)
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("IsMetin", "Can't find select item data")
	return int(CItemData.ITEM_TYPE_METIN == pItemData.GetType())


# PythonItemModule.cpp:492 itemRender
static func Render() -> void:
	CPythonItem.Instance().Render()


# PythonItemModule.cpp:498 itemUpdate: IAbstractApplication::GetMousePosition.
static func Update() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return
	var kPos: Array = rkApp.GetMousePosition()
	CPythonItem.Instance().Update(Vector2i(int(kPos[0]), int(kPos[1])))


# PythonItemModule.cpp:509 itemCreateItem
static func CreateItem(iVirtualID: int, iVirtualNumber: int, x: float, y: float, z: float,
		bDrop: bool = true) -> void:
	CPythonItem.Instance().CreateItem(iVirtualID, iVirtualNumber, x, y, z, bDrop)


# PythonItemModule.cpp:536 itemDeleteItem
static func DeleteItem(iVirtualID: int) -> void:
	CPythonItem.Instance().DeleteItem(iVirtualID)


# PythonItemModule.cpp:546 itemPick: the picked VID, or -1.
static func Pick() -> int:
	var dwItemID: Variant = CPythonItem.Instance().GetPickedItemID()
	if dwItemID != null:
		return dwItemID
	return -1


# PythonItemModule.cpp:555 itemLoadItemTable
static func LoadItemTable(szFileName: String) -> void:
	CItemManager.Instance().LoadItemTable(szFileName)


# PythonItemModule.cpp:565 itemGetRefineLevel
static func GetRefineLevel() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetRefineLevel", "no selected item data")
	return pItemData.GetRefine()


# PythonItemModule.cpp:576 itemGetAttr67MaterialVnum
static func GetAttr67MaterialVnum() -> Variant:
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException("GetAttr67MaterialVnum",
				"Selected item data pointer is null. (not yet selected?)")
	return pItemData.GetAttr67MaterialVnum()


# PythonItemModule.cpp:586 itemGetApplyPoint
static func GetApplyPoint(applyType: int) -> int:
	return GameType.ApplyTypeToPointType(applyType & 0xff)


# PythonItemModule.cpp:596-684 the ITEM_STACK_ATTR getters: an index outside 0..3 answers 0.
# Quirk: index 3 passes the check and reads past the three-entry arrays in the original (the
# next array's first entry); it answers 0 here.
static func _StackAttr(c_szFunc: String, c_szKey: String, index: int) -> Variant:
	if index < 0 or index > 3:
		return 0
	var pItemData := _Selected()
	if not pItemData:
		return __BuildException(c_szFunc, "no selected item data")
	var tItemStack := pItemData.GetItemStackAttrTable()
	var a: Array = tItemStack[c_szKey]
	return a[index] if index < a.size() else 0


# PythonItemModule.cpp:596 itemGetTypeBonus
static func GetTypeBonus(index: int) -> Variant:
	return _StackAttr("GetTypeBonus", "TypeBonus", index)


# PythonItemModule.cpp:614 itemGetBonusType
static func GetBonusType(index: int) -> Variant:
	return _StackAttr("GetBonusType", "BonusType", index)


# PythonItemModule.cpp:632 itemGetRewardPrg
static func GetRewardPrg(index: int) -> Variant:
	return _StackAttr("GetRewardPrg", "BonusRewardProgress", index)


# PythonItemModule.cpp:650 itemGetBonusMaxStack
static func GetBonusMaxStack(index: int) -> Variant:
	return _StackAttr("GetBonusMaxStack", "BonusMaxStack", index)


# PythonItemModule.cpp:668 itemGetBonusVnum
static func GetBonusVnum(index: int) -> Variant:
	return _StackAttr("GetBonusVnum", "GetBonusVnum", index)


# PythonItemModule.cpp:690 itemGetItemByName: (vnum, name), or (-1, "").
static func GetItemByName(c_szText: Variant = null) -> Array:
	if not c_szText is String:
		return [-1, ""]
	var pItemData := CItemManager.Instance().GetItemByName(c_szText)
	if pItemData == null:
		return [-1, ""]
	return [pItemData.GetIndex(), pItemData.GetName()]


# PythonItemModule.cpp:703 itemGetItemListByName: a list of (vnum, name).
static func GetItemListByName(c_szText: Variant = null) -> Variant:
	if not c_szText is String:
		return null
	var vec_itemName: Array = []
	CItemManager.Instance().GetItemListByName(c_szText, vec_itemName)
	return vec_itemName
