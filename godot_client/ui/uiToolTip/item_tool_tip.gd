# Port of `client/root/uitooltip.py` class `ItemToolTip` (line 536).
extends "res://ui/uiToolTip/tool_tip.gd"


const CHARACTER_NAMES: Array = [
	"TOOLTIP_WARRIOR",
	"TOOLTIP_ASSASSIN",
	"TOOLTIP_SURA",
	"TOOLTIP_SHAMAN",
]

var isShopItem: bool = false
var isOfflineShopItem: bool = false
var bCannotUseItemForceSetDisableColor: bool = true
var metinSlotIndex: int = 0
var itemVnum: int = 0
var AFFECT_DICT: Dictionary = {}

# uitooltip.py:978 ItemToolTip.__init__
func _init(width: int = TOOL_TIP_WIDTH, isPickable: bool = false):
	super._init(width, isPickable)
	self.isShopItem = false
	self.bCannotUseItemForceSetDisableColor = true
	self.__InitAffectDict()

func __InitAffectDict():
	self.AFFECT_DICT = {
		item.APPLY_MAX_HP: localeInfo.Get("TOOLTIP_MAX_HP"),
		item.APPLY_MAX_SP: localeInfo.Get("TOOLTIP_MAX_SP"),
		item.APPLY_CON: localeInfo.Get("TOOLTIP_CON"),
		item.APPLY_INT: localeInfo.Get("TOOLTIP_INT"),
		item.APPLY_STR: localeInfo.Get("TOOLTIP_STR"),
		item.APPLY_DEX: localeInfo.Get("TOOLTIP_DEX"),
		item.APPLY_ATT_SPEED: localeInfo.Get("TOOLTIP_ATT_SPEED"),
		item.APPLY_MOV_SPEED: localeInfo.Get("TOOLTIP_MOV_SPEED"),
		item.APPLY_CAST_SPEED: localeInfo.Get("TOOLTIP_CAST_SPEED"),
		item.APPLY_HP_REGEN: localeInfo.Get("TOOLTIP_HP_REGEN"),
		item.APPLY_SP_REGEN: localeInfo.Get("TOOLTIP_SP_REGEN"),
		item.APPLY_POISON_PCT: localeInfo.Get("TOOLTIP_APPLY_POISON_PCT"),
		item.APPLY_STUN_PCT: localeInfo.Get("TOOLTIP_APPLY_STUN_PCT"),
		item.APPLY_SLOW_PCT: localeInfo.Get("TOOLTIP_APPLY_SLOW_PCT"),
		item.APPLY_CRITICAL_PCT: localeInfo.Get("TOOLTIP_APPLY_CRITICAL_PCT"),
		item.APPLY_PENETRATE_PCT: localeInfo.Get("TOOLTIP_APPLY_PENETRATE_PCT"),
		item.APPLY_ATTBONUS_HUMAN: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_HUMAN"),
		item.APPLY_ATTBONUS_ANIMAL: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_ANIMAL"),
		item.APPLY_ATTBONUS_ORC: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_ORC"),
		item.APPLY_ATTBONUS_MILGYO: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_MILGYO"),
		item.APPLY_ATTBONUS_UNDEAD: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_UNDEAD"),
		item.APPLY_ATTBONUS_DEVIL: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_DEVIL"),
		item.APPLY_STEAL_HP: localeInfo.Get("TOOLTIP_APPLY_STEAL_HP"),
		item.APPLY_STEAL_SP: localeInfo.Get("TOOLTIP_APPLY_STEAL_SP"),
		item.APPLY_BLOCK: localeInfo.Get("TOOLTIP_APPLY_BLOCK"),
		item.APPLY_DODGE: localeInfo.Get("TOOLTIP_APPLY_DODGE"),
		item.APPLY_RESIST_SWORD: localeInfo.Get("TOOLTIP_APPLY_RESIST_SWORD"),
		item.APPLY_RESIST_TWOHAND: localeInfo.Get("TOOLTIP_APPLY_RESIST_TWOHAND"),
		item.APPLY_RESIST_DAGGER: localeInfo.Get("TOOLTIP_APPLY_RESIST_DAGGER"),
		item.APPLY_RESIST_BELL: localeInfo.Get("TOOLTIP_APPLY_RESIST_BELL"),
		item.APPLY_RESIST_FAN: localeInfo.Get("TOOLTIP_APPLY_RESIST_FAN"),
		item.APPLY_RESIST_BOW: localeInfo.Get("TOOLTIP_RESIST_BOW"),
		item.APPLY_RESIST_FIRE: localeInfo.Get("TOOLTIP_RESIST_FIRE"),
		item.APPLY_RESIST_ELEC: localeInfo.Get("TOOLTIP_RESIST_ELEC"),
		item.APPLY_RESIST_MAGIC: localeInfo.Get("TOOLTIP_RESIST_MAGIC"),
		item.APPLY_RESIST_WIND: localeInfo.Get("TOOLTIP_APPLY_RESIST_WIND"),
		item.APPLY_REFLECT_MELEE: localeInfo.Get("TOOLTIP_APPLY_REFLECT_MELEE"),
		item.APPLY_POISON_REDUCE: localeInfo.Get("TOOLTIP_APPLY_POISON_REDUCE"),
		item.APPLY_EXP_DOUBLE_BONUS: localeInfo.Get("TOOLTIP_APPLY_EXP_DOUBLE_BONUS"),
		item.APPLY_GOLD_DOUBLE_BONUS: localeInfo.Get("TOOLTIP_APPLY_GOLD_DOUBLE_BONUS"),
		item.APPLY_ITEM_DROP_BONUS: localeInfo.Get("TOOLTIP_APPLY_ITEM_DROP_BONUS"),
		item.APPLY_ATT_GRADE_BONUS: localeInfo.Get("TOOLTIP_ATT_GRADE"),
		item.APPLY_DEF_GRADE_BONUS: localeInfo.Get("TOOLTIP_DEF_GRADE"),
		item.APPLY_NORMAL_HIT_DAMAGE_BONUS: localeInfo.Get("TOOLTIP_NORMAL_HIT_DAMAGE_BONUS"),
		item.APPLY_SKILL_DAMAGE_BONUS: localeInfo.Get("TOOLTIP_SKILL_DAMAGE_BONUS"),
		item.APPLY_NORMAL_HIT_DEFEND_BONUS: localeInfo.Get("TOOLTIP_NORMAL_HIT_DEFEND_BONUS"),
		item.APPLY_SKILL_DEFEND_BONUS: localeInfo.Get("TOOLTIP_SKILL_DEFEND_BONUS"),
		item.APPLY_ATTBONUS_MONSTER: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_MONSTER"),
		item.APPLY_ATTBONUS_WARRIOR: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_WARRIOR"),
		item.APPLY_ATTBONUS_ASSASSIN: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_ASSASSIN"),
		item.APPLY_ATTBONUS_SURA: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_SURA"),
		item.APPLY_ATTBONUS_SHAMAN: localeInfo.Get("TOOLTIP_APPLY_ATTBONUS_SHAMAN"),
		item.APPLY_RESIST_WARRIOR: localeInfo.Get("TOOLTIP_APPLY_RESIST_WARRIOR"),
		item.APPLY_RESIST_ASSASSIN: localeInfo.Get("TOOLTIP_APPLY_RESIST_ASSASSIN"),
		item.APPLY_RESIST_SURA: localeInfo.Get("TOOLTIP_APPLY_RESIST_SURA"),
		item.APPLY_RESIST_SHAMAN: localeInfo.Get("TOOLTIP_APPLY_RESIST_SHAMAN"),
	}

# uitooltip.py:993 ItemToolTip.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uitooltip.py:1034 ItemToolTip.SetCannotUseItemForceSetDisableColor
func SetCannotUseItemForceSetDisableColor(enable: bool):
	self.bCannotUseItemForceSetDisableColor = enable

# uitooltip.py:1038 ItemToolTip.GetAffectString
func GetAffectString(affectType: int, affectValue: int):
	if 0 == affectType or 0 == affectValue:
		return null
	if self.AFFECT_DICT.has(affectType):
		var fn = self.AFFECT_DICT[affectType]
		if fn is Callable:
			return fn.call(affectValue)
	return null

# uitooltip.py:1052 ItemToolTip.CanEquip
func CanEquip() -> bool:
	if not item.IsEquipmentVID(self.itemVnum):
		return true
	var race: int = int(player.GetRace())
	var job: int = int(chr.RaceToJob(race))
	if not item.IsAntiFlag(item.ITEM_ANTIFLAG_WARRIOR) and job == 0:
		return true
	if not item.IsAntiFlag(item.ITEM_ANTIFLAG_ASSASSIN) and job == 1:
		return true
	if not item.IsAntiFlag(item.ITEM_ANTIFLAG_SURA) and job == 2:
		return true
	if not item.IsAntiFlag(item.ITEM_ANTIFLAG_SHAMAN) and job == 3:
		return true
	return false

# uitooltip.py:1422 ItemToolTip.ClearToolTip
func ClearToolTip():
	self.isShopItem = false
	self.toolTipWidth = self.TOOL_TIP_WIDTH
	super.ClearToolTip()

# uitooltip.py:1434 ItemToolTip.SetInventoryItem
func SetInventoryItem(slotIndex: int, window_type: int = -1):
	if window_type == -1:
		window_type = int(player.INVENTORY)
	var itemVnum: int = int(player.GetItemIndex(window_type, slotIndex))
	if 0 == itemVnum:
		return

	self.ClearToolTip()
	if shop.IsOpen():
		if not shop.IsPrivateShop():
			item.SelectItem(itemVnum)
			self.AppendSellingPrice(player.GetISellItemPrice(window_type, slotIndex))

	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(player.GetItemMetinSocket(window_type, slotIndex, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(player.GetItemAttribute(window_type, slotIndex, i))

	var transmutation: int = -1
	if app.ENABLE_CHANGELOOK_SYSTEM:
		transmutation = int(player.GetItemTransmutation(window_type, slotIndex))

	self.AddItemData(itemVnum, metinSlot, attrSlot, 0, transmutation, window_type, slotIndex)
	self.ShowToolTip()

# uitooltip.py:1513 ItemToolTip.SetShopItem
func SetShopItem(slotIndex: int):
	var itemVnum: int = int(shop.GetItemID(slotIndex))
	if 0 == itemVnum:
		return
	var price: int = int(shop.GetItemPrice(slotIndex))
	self.ClearToolTip()
	self.isShopItem = true

	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(shop.GetItemMetinSocket(slotIndex, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(shop.GetItemAttribute(slotIndex, i))

	self.AddItemData(itemVnum, metinSlot, attrSlot)
	self.AppendPrice(price)
	self.ShowToolTip()

# uitooltip.py:1743 ItemToolTip.SetShopItemBySecondaryCoin
func SetShopItemBySecondaryCoin(slotIndex: int):
	var itemVnum: int = int(shop.GetItemID(slotIndex))
	if 0 == itemVnum:
		return
	var price: int = int(shop.GetItemPrice(slotIndex))
	self.ClearToolTip()
	self.isShopItem = true
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(shop.GetItemMetinSocket(slotIndex, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(shop.GetItemAttribute(slotIndex, i))
	self.AddItemData(itemVnum, metinSlot, attrSlot)
	self.AppendPriceBySecondaryCoin(price)
	self.ShowToolTip()

# uitooltip.py:1776 ItemToolTip.SetExchangeOwnerItem
func SetExchangeOwnerItem(slotIndex: int):
	var itemVnum: int = int(exchange.GetItemVnumFromSelf(slotIndex))
	if 0 == itemVnum:
		return
	self.ClearToolTip()
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(exchange.GetItemMetinSocketFromSelf(slotIndex, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(exchange.GetItemAttributeFromSelf(slotIndex, i))
	self.AddItemData(itemVnum, metinSlot, attrSlot)
	self.ShowToolTip()

# uitooltip.py:1804 ItemToolTip.SetExchangeTargetItem
func SetExchangeTargetItem(slotIndex: int):
	var itemVnum: int = int(exchange.GetItemVnumFromTarget(slotIndex))
	if 0 == itemVnum:
		return
	self.ClearToolTip()
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(exchange.GetItemMetinSocketFromTarget(slotIndex, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(exchange.GetItemAttributeFromTarget(slotIndex, i))
	self.AddItemData(itemVnum, metinSlot, attrSlot)
	self.ShowToolTip()

# uitooltip.py:1834 ItemToolTip.SetEditPrivateShopItem
func SetEditPrivateShopItem(invenType: int, invenPos: int, price: int):
	var itemVnum: int = int(player.GetItemIndex(invenType, invenPos))
	if 0 == itemVnum:
		return
	self.ClearToolTip()
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(player.GetItemMetinSocket(invenType, invenPos, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(player.GetItemAttribute(invenType, invenPos, i))
	self.AddItemData(itemVnum, metinSlot, attrSlot)
	self.AppendSellingPrice(price, true)
	self.ShowToolTip()

# uitooltip.py:1852 ItemToolTip.SetPrivateShopBuilderItem
func SetPrivateShopBuilderItem(invenType: int, invenPos: int, privateShopSlotIndex: int):
	var itemVnum: int = int(player.GetItemIndex(invenType, invenPos))
	if 0 == itemVnum:
		return
	self.ClearToolTip()
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(player.GetItemMetinSocket(invenType, invenPos, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(player.GetItemAttribute(invenType, invenPos, i))
	self.AddItemData(itemVnum, metinSlot, attrSlot)
	var price: int = int(shop.GetPrivateShopItemPrice(invenType, invenPos))
	self.AppendSellingPrice(price, true)
	self.ShowToolTip()


# uitooltip.py:1872 ItemToolTip.SetPrivateShopItem
func SetPrivateShopItem(slotIndex: int):
	var itemVnum: int = int(privateShop.GetItemVnum(slotIndex))
	if 0 == itemVnum:
		return
	self.ClearToolTip()
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(privateShop.GetItemMetinSocket(slotIndex, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(privateShop.GetItemAttribute(slotIndex, i))
	self.AddItemData(itemVnum, metinSlot, attrSlot)
	self.AppendSellingPrice(int(privateShop.GetItemPrice(slotIndex)), true)
	self.ShowToolTip()

# uitooltip.py:1915 ItemToolTip.SetPrivateShopSearchItem
func SetPrivateShopSearchItem(slotIndex: int):
	var itemVnum: int = int(privateShop.GetSearchItemVnum(slotIndex))
	if 0 == itemVnum:
		return
	self.ClearToolTip()
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(privateShop.GetSearchItemMetinSocket(slotIndex, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(privateShop.GetSearchItemAttribute(slotIndex, i))
	self.AddItemData(itemVnum, metinSlot, attrSlot)
	self.ShowToolTip()

# uitooltip.py:1121 ItemToolTip.SetAuraWindowItem
func SetAuraWindowItem(slotIndex: int):
	var itemVnum: int = int(player.GetAuraItemID(slotIndex))
	if 0 == itemVnum:
		return
	self.ClearToolTip()
	if shop.IsOpen() and not shop.IsPrivateShop():
		item.SelectItem(itemVnum)
		self.AppendSellingPrice(int(item.GetISellItemPrice()))
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(player.GetAuraItemMetinSocket(slotIndex, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(player.GetAuraItemAttribute(slotIndex, i))
	self.AddItemData(itemVnum, metinSlot, attrSlot)
	self.ShowToolTip()
# uitooltip.py:1891 ItemToolTip.SetSafeBoxItem
func SetSafeBoxItem(slotIndex: int):
	var itemVnum: int = int(safebox.GetItemID(slotIndex))
	if 0 == itemVnum:
		return
	self.ClearToolTip()
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(safebox.GetItemMetinSocket(slotIndex, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(safebox.GetItemAttribute(slotIndex, i))
	self.AddItemData(itemVnum, metinSlot, attrSlot, safebox.GetItemFlags(slotIndex))
	self.ShowToolTip()

# uitooltip.py:1921 ItemToolTip.SetMallItem
func SetMallItem(slotIndex: int):
	var itemVnum: int = int(safebox.GetMallItemID(slotIndex))
	if 0 == itemVnum:
		return
	self.ClearToolTip()
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(safebox.GetMallItemMetinSocket(slotIndex, i))
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append(safebox.GetMallItemAttribute(slotIndex, i))
	self.AddItemData(itemVnum, metinSlot, attrSlot)
	self.ShowToolTip()

# uitooltip.py:1947 ItemToolTip.SetItemToolTip
func SetItemToolTip(itemVnum: int):
	self.ClearToolTip()
	var metinSlot: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		metinSlot.append(0)
	var attrSlot: Array = []
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		attrSlot.append([0, 0])
	self.AddItemData(itemVnum, metinSlot, attrSlot)
	self.ShowToolTip()

# uitooltip.py:1990 ItemToolTip.__AppendAttackPowerInfo
func __AppendAttackPowerInfo(itemAbsChance: int = 0, _refineElement: int = 0):
	var minPower: int = int(item.GetValue(3))
	var maxPower: int = int(item.GetValue(4))
	var addPower: int = int(item.GetValue(5))
	if maxPower > minPower:
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_ITEM_ATT_POWER", [minPower + addPower, maxPower + addPower])), self.POSITIVE_COLOR)
	elif minPower > 0 or addPower > 0:
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_ITEM_ATT_POWER_ONE_ARG", [minPower + addPower])), self.POSITIVE_COLOR)

# uitooltip.py:2045 ItemToolTip.__AppendMagicAttackInfo
func __AppendMagicAttackInfo(_itemAbsChance: int = 0):
	var minMagicAttackPower: int = int(item.GetValue(1))
	var maxMagicAttackPower: int = int(item.GetValue(2))
	var addPower: int = int(item.GetValue(5))
	if minMagicAttackPower > 0 or maxMagicAttackPower > 0:
		if maxMagicAttackPower > minMagicAttackPower:
			self.AppendTextLine(str(localeInfo.Call("TOOLTIP_ITEM_MAGIC_ATT_POWER", [minMagicAttackPower + addPower, maxMagicAttackPower + addPower])), self.POSITIVE_COLOR)
		else:
			self.AppendTextLine(str(localeInfo.Call("TOOLTIP_ITEM_MAGIC_ATT_POWER_ONE_ARG", [minMagicAttackPower + addPower])), self.POSITIVE_COLOR)

# uitooltip.py:2062 ItemToolTip.__AppendMagicDefenceInfo
func __AppendMagicDefenceInfo(_itemAbsChance: int = 0, _reputation: int = 0):
	var magicDefencePower: int = int(item.GetValue(0))
	if magicDefencePower > 0:
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_ITEM_MAGIC_DEF_POWER", [magicDefencePower])), self.GetChangeTextLineColor(magicDefencePower))

# uitooltip.py:2137 ItemToolTip.__AppendAttributeInformation
func __AppendAttributeInformation(attrSlot, _itemAbsChance: int = 0):
	if not (attrSlot is Array):
		return
	for i in range(mini(int(player.ATTRIBUTE_SLOT_MAX_NUM), attrSlot.size())):
		var pair = attrSlot[i]
		if not (pair is Array) or pair.size() < 2:
			continue
		var attrType: int = int(pair[0])
		var attrValue: int = int(pair[1])
		if 0 == attrValue:
			continue
		var affectString = self.GetAffectString(attrType, attrValue)
		if affectString:
			var affectColor: int = self.__GetAttributeColor(i, attrValue)
			self.AppendTextLine(str(affectString), affectColor)

# uitooltip.py:2204 ItemToolTip.__GetAttributeColor
func __GetAttributeColor(index: int, value: int) -> int:
	if value > 0:
		if index >= 5:
			return self.SPECIAL_POSITIVE_COLOR2
		else:
			return self.SPECIAL_POSITIVE_COLOR
	elif value == 0:
		return self.NORMAL_COLOR
	else:
		return self.NEGATIVE_COLOR

# uitooltip.py:2249 ItemToolTip.__SetItemTitle
func __SetItemTitle(itemVnum: int, metinSlot, attrSlot):
	var itemName: String = str(item.GetItemName())
	if self.__IsAttr(attrSlot):
		self.SetTitle(itemName)
	else:
		self.AppendTextLine(itemName, self.TITLE_COLOR)

# uitooltip.py:2345 ItemToolTip.__IsAttr
func __IsAttr(attrSlot) -> bool:
	if not (attrSlot is Array):
		return false
	for i in range(mini(int(player.ATTRIBUTE_SLOT_MAX_NUM), attrSlot.size())):
		var pair = attrSlot[i]
		if pair is Array and pair.size() >= 1 and int(pair[0]) != 0:
			return true
	return false

# uitooltip.py:2373 ItemToolTip.AddItemData_Offline
func AddItemData_Offline(itemVnum: int, itemDesc: String, _itemSummary: String, metinSlot, attrSlot, window_type: int = -1, slotIndex: int = -1):
	self.AddItemData(itemVnum, metinSlot, attrSlot, 0, -1, window_type, slotIndex)
	if not itemDesc.is_empty():
		self.AppendDescription(itemDesc, 26)

# uitooltip.py:2389 ItemToolTip.AddItemData
func AddItemData(itemVnum: int, metinSlot, attrSlot = 0, _flags: int = 0, _transmutation: int = -1, _window_type: int = -1, _slotIndex: int = -1, refineElement: int = 0, _isShopItem: int = 0, _window_open: int = 0, _preview: int = 1):
	self.itemVnum = itemVnum
	item.SelectItem(itemVnum)
	var itemType: int = int(item.GetItemType())
	var itemSubType: int = int(item.GetItemSubType())
	var itemDesc: String = str(item.GetItemDescription())
	var itemSummary: String = str(item.GetItemSummary())

	self.__SetItemTitle(itemVnum, metinSlot, attrSlot)
	self.AppendDescription(itemDesc, 26)
	self.AppendDescription(itemSummary, 26, self.CONDITION_COLOR)

	if item.ITEM_TYPE_WEAPON == itemType:
		self.__AppendLimitInformation()
		self.AppendSpace(5)
		self.__AppendAttackPowerInfo(0, refineElement)
		self.__AppendMagicAttackInfo()
		self.__AppendAffectInformation()
		self.__AppendAttributeInformation(attrSlot)
		self.AppendWearableInformation()
		self.__AppendMetinSlotInfo(metinSlot)
	elif item.ITEM_TYPE_ARMOR == itemType:
		self.__AppendLimitInformation()
		var defGrade: int = int(item.GetValue(1))
		var defBonus: int = int(item.GetValue(5)) * 2
		if defGrade > 0:
			self.AppendSpace(5)
			self.AppendTextLine(str(localeInfo.Call("TOOLTIP_ITEM_DEF_GRADE", [defGrade + defBonus])), self.GetChangeTextLineColor(defGrade))
		self.__AppendMagicDefenceInfo()
		self.__AppendAffectInformation()
		self.__AppendAttributeInformation(attrSlot)
		self.AppendWearableInformation()
		if itemSubType == item.ARMOR_BODY:
			self.__AppendMetinSlotInfo(metinSlot)
	elif item.ITEM_TYPE_COSTUME == itemType:
		self.__AppendLimitInformation()
		self.__AppendAffectInformation()
		self.__AppendAttributeInformation(attrSlot)
		self.AppendWearableInformation()
	elif item.ITEM_TYPE_METIN == itemType:
		self.AppendMetinInformation()
		self.AppendMetinWearInformation()
	elif item.ITEM_TYPE_USE == itemType:
		self.__AppendLimitInformation()
		if item.USE_POTION == itemSubType or item.USE_POTION_NODELAY == itemSubType:
			self.__AppendPotionInformation()
		self.__AppendAffectInformation()
		self.__AppendAttributeInformation(attrSlot)
	else:
		self.__AppendLimitInformation()
		self.__AppendAffectInformation()
		self.__AppendAttributeInformation(attrSlot)

	self.ResizeToolTip()

# uitooltip.py:3474 ItemToolTip.ResizeToolTipWidth
func ResizeToolTipWidth(width: int):
	self.toolTipWidth = width

# uitooltip.py:3536 ItemToolTip.__AppendLimitInformation
func __AppendLimitInformation():
	var appendSpace: bool = false
	for i in range(int(item.LIMIT_MAX_NUM)):
		var limitPair = item.GetLimit(i)
		var limitType: int = int(limitPair[0])
		var limitValue: int = int(limitPair[1])
		if limitValue > 0:
			if false == appendSpace:
				self.AppendSpace(5)
				appendSpace = true
		else:
			continue
		if item.LIMIT_LEVEL == limitType:
			var color: int = self.GetLimitTextLineColor(int(player.GetStatus(player.LEVEL)), limitValue)
			self.AppendTextLine(str(localeInfo.Call("TOOLTIP_ITEM_LIMIT_LEVEL", [limitValue])), color)

# uitooltip.py:3607 ItemToolTip.__AppendAffectInformation
func __AppendAffectInformation(_reputation: int = 0):
	for i in range(int(item.ITEM_APPLY_MAX_NUM)):
		var affectPair = item.GetAffect(i)
		var affectType: int = int(affectPair[0])
		var affectValue: int = int(affectPair[1])
		var affectString = self.GetAffectString(affectType, affectValue)
		if affectString:
			self.AppendTextLine(str(affectString), self.GetChangeTextLineColor(affectValue))

# uitooltip.py:3671 ItemToolTip.AppendWearableInformation
func AppendWearableInformation():
	self.AppendSpace(5)
	self.AppendTextLine(str(localeInfo.Get("TOOLTIP_ITEM_WEARABLE_JOB")), self.NORMAL_COLOR)
	var flagList: Array = [
		not item.IsAntiFlag(item.ITEM_ANTIFLAG_WARRIOR),
		not item.IsAntiFlag(item.ITEM_ANTIFLAG_ASSASSIN),
		not item.IsAntiFlag(item.ITEM_ANTIFLAG_SURA),
		not item.IsAntiFlag(item.ITEM_ANTIFLAG_SHAMAN),
	]
	var characterNames: String = ""
	for i in range(flagList.size()):
		if flagList[i]:
			characterNames += " " + str(localeInfo.Get(self.CHARACTER_NAMES[i]))
	self.AppendTextLine(characterNames.strip_edges(), self.NORMAL_COLOR)

# uitooltip.py:3705 ItemToolTip.__AppendPotionInformation
func __AppendPotionInformation():
	self.AppendSpace(5)
	var healHP: int = int(item.GetValue(0))
	var healSP: int = int(item.GetValue(1))
	var healStatus: int = int(item.GetValue(2))
	var healPercentageHP: int = int(item.GetValue(3))
	var healPercentageSP: int = int(item.GetValue(4))
	if healHP > 0 and healSP > 0:
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_POTION_PLUS_HP_POINT", [healHP])), self.POSITIVE_COLOR)
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_POTION_PLUS_SP_POINT", [healSP])), self.POSITIVE_COLOR)
	elif healHP > 0:
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_POTION_PLUS_HP_POINT", [healHP])), self.POSITIVE_COLOR)
	elif healSP > 0:
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_POTION_PLUS_SP_POINT", [healSP])), self.POSITIVE_COLOR)
	if healPercentageHP > 0:
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_POTION_PLUS_HP_PERCENT", [healPercentageHP])), self.POSITIVE_COLOR)
	if healPercentageSP > 0:
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_POTION_PLUS_SP_PERCENT", [healPercentageSP])), self.POSITIVE_COLOR)

# uitooltip.py:3750 ItemToolTip.GetPriceColor
func GetPriceColor(price: int) -> int:
	if price >= 100000000:
		return self.HIGH_PRICE_COLOR
	if price >= 10000000:
		return self.MIDDLE_PRICE_COLOR
	return self.LOW_PRICE_COLOR

# uitooltip.py:3758 ItemToolTip.AppendPrice
func AppendPrice(price: int):
	self.AppendSpace(5)
	self.AppendTextLine(str(localeInfo.Call("TOOLTIP_BUYPRICE", [localeInfo.NumberToMoneyString(price)])), self.GetPriceColor(price))

# uitooltip.py:3762 ItemToolTip.AppendPriceBySecondaryCoin
func AppendPriceBySecondaryCoin(price: int):
	self.AppendSpace(5)
	self.AppendTextLine(str(localeInfo.Call("TOOLTIP_BUYPRICE", [localeInfo.NumberToSecondaryCoinString(price)])), self.GetPriceColor(price))

# uitooltip.py:3766 ItemToolTip.AppendSellingPrice
func AppendSellingPrice(price: int, _isPrivateShopBuilder: bool = false):
	if item.IsAntiFlag(item.ITEM_ANTIFLAG_SELL):
		self.AppendTextLine(str(localeInfo.Get("TOOLTIP_ANTI_SELL")), self.DISABLE_COLOR)
		self.AppendSpace(5)
	else:
		var itemPrice: int = price
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_SELLPRICE", [localeInfo.NumberToMoneyString(itemPrice)])), self.GetPriceColor(itemPrice))
		self.AppendSpace(5)

# uitooltip.py:3774 ItemToolTip.AppendMetinInformation
func AppendMetinInformation():
	var affectPair = item.GetAffect(0)
	var affectString = self.GetAffectString(int(affectPair[0]), int(affectPair[1]))
	if affectString:
		self.AppendSpace(5)
		self.AppendTextLine(str(affectString), self.GetChangeTextLineColor(int(affectPair[1])))

# uitooltip.py:3783 ItemToolTip.AppendMetinWearInformation
func AppendMetinWearInformation():
	self.AppendSpace(5)
	self.AppendTextLine(str(localeInfo.Get("TOOLTIP_SOCKET_REFINABLE_ITEM")), self.NORMAL_COLOR)

# uitooltip.py:3881 ItemToolTip.__AppendMetinSlotInfo
func __AppendMetinSlotInfo(metinSlot):
	if not (metinSlot is Array):
		return
	var hasSocket: bool = false
	for slotVal in metinSlot:
		if int(slotVal) != 0:
			hasSocket = true
			break
	if not hasSocket:
		return
	self.AppendSpace(5)
	for i in range(mini(int(player.METIN_SOCKET_MAX_NUM), metinSlot.size())):
		var metinIndex: int = int(metinSlot[i])
		if metinIndex == 0:
			continue
		if metinIndex == int(player.METIN_SOCKET_TYPE_SILVER) or metinIndex == int(player.METIN_SOCKET_TYPE_GOLD):
			self.AppendTextLine(str(localeInfo.Get("TOOLTIP_SOCKET_EMPTY")), self.NORMAL_COLOR)
		else:
			item.SelectItem(metinIndex)
			self.AppendTextLine(str(item.GetItemName()), self.POSITIVE_COLOR)

# uitooltip.py:2356 ItemToolTip.AddRefineItemData
func AddRefineItemData(itemVnum: int, metinSlot, attrSlot = 0, refineElement = 0):
	var slots: Array = metinSlot.duplicate() if metinSlot is Array else []
	for i in range(mini(int(player.METIN_SOCKET_MAX_NUM), slots.size())):
		var metinSlotData = slots[i]
		if self.GetMetinItemIndex(metinSlotData) == constInfo.ERROR_METIN_STONE:
			slots[i] = player.METIN_SOCKET_TYPE_SILVER
	self.AddItemData(itemVnum, slots, attrSlot, 0, -1, -1, -1, refineElement)

# uitooltip.py:2342 ItemToolTip.GetMetinItemIndex
func GetMetinItemIndex(number):
	if player.METIN_SOCKET_TYPE_SILVER == number:
		return 0
	if player.METIN_SOCKET_TYPE_GOLD == number:
		return 0
	return int(number)
