# Port of `client/root/uidragonsoul.py` class `DragonSoulChangeAttrWindow` (line 1548).
extends "res://ui/ui/script_window.gd"

# Defect: uidragonsoul.py:1716 referenced DragonSoulChangeAttrWindow.INVALID_DRAGON_SOUL_INFO without defining it.
const INVALID_DRAGON_SOUL_INFO: int = -1

var tooltipItem = null
var isLoaded: int = 0
var ChangeAttrButton = null
var wndNeededFlames = null
var wndNeededYang = null
var board = null
var wndChangeAttrSlot = null
var wndResultSlot = null
var wndPopupDialog = null
var changeattrItemInfo: Dictionary = {}
var resultItemInfo: Dictionary = {}
var currentRecipe: Dictionary = {}
var needFlameCount: int = 0
var needYang: int = 0
var changeattrSlotLockStartIndex: int = 2
var wndInventory = null
var wndDragonSoul = null


# uidragonsoul.py:1549 DragonSoulChangeAttrWindow.__init__
func _init() -> void:
	super()
	self.tooltipItem = null
	self.isLoaded = 0
	self.ChangeAttrButton = null
	self.wndNeededFlames = null
	self.wndNeededYang = null
	self.SetWindowName("DragonSoulChangeAttrWindow")
	self.__LoadWindow()


# uidragonsoul.py:1559 DragonSoulChangeAttrWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uidragonsoul.py:1566 DragonSoulChangeAttrWindow.__LoadWindow
func __LoadWindow() -> void:
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/dschangeattrwindow.py")

	if localeInfo.IsARABIC():
		self.board = self.GetChild("DragonSoulChangeAttrWindowBaseImage")
		self.board.SetScale(-1.0, 1.0)
		self.board.SetRenderingRect(-1.0, 0.0, 1.0, 0.0)

	var changeSlot = self.GetChild("ChangeAttrSlot")
	var resultSlot = self.GetChild("ResultSlot")
	self.GetChild("TitleBar").SetCloseEvent(self.Close)
	self.ChangeAttrButton = self.GetChild("ChangeAttrButton")
	self.wndNeededFlames = self.GetChild("NeededItems_Text")
	self.wndNeededYang = self.GetChild("Yang_Text")

	changeSlot.SetOverInItemEvent(self.__OverInChangeAttrItem)
	changeSlot.SetOverOutItemEvent(self.__OverOutItem)
	changeSlot.SetSelectEmptySlotEvent(self.__SelectChangeAttrEmptySlot)
	changeSlot.SetSelectItemSlotEvent(self.__SelectChangeAttrItemSlot)
	changeSlot.SetUseSlotEvent(self.__SelectChangeAttrItemSlot)
	changeSlot.SetUnselectItemSlotEvent(self.__SelectChangeAttrItemSlot)

	resultSlot.SetOverInItemEvent(self.__OverInResultItem)
	resultSlot.SetOverOutItemEvent(self.__OverOutItem)
	self.wndChangeAttrSlot = changeSlot
	self.wndResultSlot = resultSlot

	self.ChangeAttrButton.SetEvent(self.__PressChangeAttrButton)

	self.wndPopupDialog = uiCommon.PopupDialog.new()

	self.changeattrItemInfo = {}
	self.resultItemInfo = {}
	self.needFlameCount = 0
	self.needYang = 0
	self.wndNeededFlames.SetText(str(localeInfo.Get("DS_ALCHEMY_PLUS_NEEDED_COUNT")) % [self.needFlameCount])
	self.wndNeededYang.SetText(localeInfo.NumberToMoneyString(self.needYang))

	self.__Initialize()


# uidragonsoul.py:1622 DragonSoulChangeAttrWindow.Destroy
func Destroy() -> void:
	self.ClearDictionary()
	self.tooltipItem = null
	self.isLoaded = 0
	self.ChangeAttrButton = null
	self.wndNeededFlames = null
	self.wndNeededYang = null


# uidragonsoul.py:1630 DragonSoulChangeAttrWindow.Close
func Close() -> void:
	if null != self.tooltipItem:
		self.tooltipItem.HideToolTip()
	self.__FlushChangeAttrItemSlot()
	player.SendDragonSoulRefine(player.DRAGON_SOUL_REFINE_CLOSE)
	self.Hide()


# uidragonsoul.py:1638 DragonSoulChangeAttrWindow.Show
func Show() -> void:
	self.__LoadWindow()
	self.wndNeededFlames.SetText(str(localeInfo.Get("DS_ALCHEMY_PLUS_NEEDED_COUNT")) % [self.needFlameCount])
	self.wndNeededYang.SetText(localeInfo.NumberToMoneyString(self.needYang))
	self.Refresh()
	self.AutoSetFlameItem()
	super.Show()


# uidragonsoul.py:1645 DragonSoulChangeAttrWindow.SetItemToolTip
func SetItemToolTip(tt) -> void:
	self.tooltipItem = tt


# uidragonsoul.py:1648 DragonSoulChangeAttrWindow.__Initialize
func __Initialize() -> void:
	self.needFlameCount = 0
	self.needYang = 0
	self.changeattrItemInfo = {}
	self.resultItemInfo = {}
	self.changeattrSlotLockStartIndex = 2

	for i in range(self.changeattrSlotLockStartIndex):
		self.wndChangeAttrSlot.HideSlotBaseImage(i)

	self.wndNeededFlames.SetText(str(localeInfo.Get("DS_ALCHEMY_PLUS_NEEDED_COUNT")) % [self.needFlameCount])
	self.wndNeededYang.SetText(localeInfo.NumberToMoneyString(self.needYang))


# uidragonsoul.py:1662 DragonSoulChangeAttrWindow.__FlushChangeAttrItemSlot
func __FlushChangeAttrItemSlot() -> void:
	for info in self.changeattrItemInfo.values():
		var remainCount = player.GetItemCount(info[0], info[1])
		player.SetItemCount(info[0], info[1], remainCount + info[2])
	self.__Initialize()


# uidragonsoul.py:1668 DragonSoulChangeAttrWindow.__PopUp
func __PopUp(message: String) -> void:
	self.wndPopupDialog.SetText(message)
	self.wndPopupDialog.Open()


# uidragonsoul.py:1672 DragonSoulChangeAttrWindow.__SetItem
func __SetItem(inven: Array, dstSlotIndex: int, itemCount: int) -> bool:
	var invenType: int = int(inven[0])
	var invenPos: int = int(inven[1])

	if dstSlotIndex >= self.changeattrSlotLockStartIndex:
		return false

	var itemVnum: int = int(player.GetItemIndex(invenType, invenPos))
	var maxCount: int = int(player.GetItemCount(invenType, invenPos))
	if itemCount > maxCount:
		push_error("Invalid attachedItemCount(%d). (base pos (%d, %d), base itemCount(%d))" % [itemCount, invenType, invenPos, maxCount])
		return false

	if self.__IsDragonSoul(itemVnum):
		dstSlotIndex = 0
		self.__SetAttrCountInfo(itemVnum)
	else:
		dstSlotIndex = 1

	if self.changeattrItemInfo.has(dstSlotIndex):
		return false

	player.SetItemCount(invenType, invenPos, maxCount - itemCount)
	self.changeattrItemInfo[dstSlotIndex] = [invenType, invenPos, itemCount]
	self.Refresh()
	return true


# uidragonsoul.py:1700 DragonSoulChangeAttrWindow.__SetAttrCountInfo
func __SetAttrCountInfo(vnum: int) -> void:
	var ds_info = self.__GetDragonSoulTypeInfo(vnum)
	if typeof(ds_info) == TYPE_INT:
		return
	var step: int = ds_info[2]
	if step < dragon_soul_refine_settings.default_fire_need_count.size() and step < dragon_soul_refine_settings.change_attr_need_yang.size():
		self.needFlameCount = int(dragon_soul_refine_settings.default_fire_need_count[step])
		self.needYang = int(dragon_soul_refine_settings.change_attr_need_yang[step])
		self.wndNeededFlames.SetText(str(localeInfo.Get("DS_ALCHEMY_PLUS_NEEDED_COUNT")) % [self.needFlameCount])
		self.wndNeededYang.SetText(localeInfo.NumberToMoneyString(self.needYang))


# uidragonsoul.py:1710 DragonSoulChangeAttrWindow.__IsDragonSoul
func __IsDragonSoul(vnum: int) -> bool:
	item.SelectItem(vnum)
	return item.GetItemType() == item.ITEM_TYPE_DS


# uidragonsoul.py:1714 DragonSoulChangeAttrWindow.__GetDragonSoulTypeInfo
func __GetDragonSoulTypeInfo(vnum: int):
	if not self.__IsDragonSoul(vnum):
		return INVALID_DRAGON_SOUL_INFO
	var ds_type: int = int(vnum / 10000)
	var grade: int = int((vnum % 10000) / 1000)
	var step: int = int((vnum % 1000) / 100)
	var strength: int = int((vnum % 100) / 10)
	return [ds_type, grade, step, strength]


# uidragonsoul.py:1724 DragonSoulChangeAttrWindow.__MakeDragonSoulVnum
func __MakeDragonSoulVnum(ds_type: int, grade: int, step: int, strength: int) -> int:
	return ds_type * 10000 + grade * 1000 + step * 100 + strength * 10


# uidragonsoul.py:1727 DragonSoulChangeAttrWindow.__SelectChangeAttrEmptySlot
func __SelectChangeAttrEmptySlot(selectedSlotPos: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return
	if selectedSlotPos >= self.changeattrSlotLockStartIndex:
		return

	if mouseModule.mouseController.isAttached():
		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedItemCount = mouseModule.mouseController.GetAttachedItemCount()
		mouseModule.mouseController.DeattachObject()

		if uiPrivateShopBuilder.IsBuildingPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_ITEM_FAILURE_PRIVATE_SHOP")))
			return

		var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
		if player.INVENTORY == attachedInvenType and player.IsEquipmentSlot(attachedSlotPos):
			return
		if player.INVENTORY != attachedInvenType and player.DRAGON_SOUL_INVENTORY != attachedInvenType:
			return

		if true == self.__SetItem([attachedInvenType, attachedSlotPos], selectedSlotPos, attachedItemCount):
			self.Refresh()


# uidragonsoul.py:1761 DragonSoulChangeAttrWindow.__SelectChangeAttrItemSlot
func __SelectChangeAttrItemSlot(selectedSlotPos: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	if not self.changeattrItemInfo.has(selectedSlotPos):
		if mouseModule.mouseController.isAttached():
			var attachedSlotType = mouseModule.mouseController.GetAttachedType()
			var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			mouseModule.mouseController.DeattachObject()

			if uiPrivateShopBuilder.IsBuildingPrivateShop():
				chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_ITEM_FAILURE_PRIVATE_SHOP")))
				return

			var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
			if player.INVENTORY == attachedInvenType and player.IsEquipmentSlot(attachedSlotPos):
				return
			if player.INVENTORY != attachedInvenType and player.DRAGON_SOUL_INVENTORY != attachedInvenType:
				return

			self.AutoSetItem([attachedInvenType, attachedSlotPos], 1)
		return
	elif mouseModule.mouseController.isAttached():
		return

	var info = self.changeattrItemInfo[selectedSlotPos]
	var remainCount = player.GetItemCount(info[0], info[1])
	player.SetItemCount(info[0], info[1], remainCount + info[2])
	self.changeattrItemInfo.erase(selectedSlotPos)

	if self.changeattrItemInfo.size() == 0:
		self.__Initialize()
	else:
		self.needFlameCount = 0
		self.needYang = 0
		self.currentRecipe = {}
		self.wndNeededFlames.SetText(str(localeInfo.Get("DS_ALCHEMY_PLUS_NEEDED_COUNT")) % [self.needFlameCount])
		self.wndNeededYang.SetText(localeInfo.NumberToMoneyString(self.needYang))

	self.Refresh()


# uidragonsoul.py:1814 DragonSoulChangeAttrWindow.__OverInChangeAttrItem
func __OverInChangeAttrItem(slotIndex: int) -> void:
	if self.changeattrItemInfo.has(slotIndex) and self.tooltipItem:
		var info = self.changeattrItemInfo[slotIndex]
		self.tooltipItem.SetInventoryItem(info[1], info[0])


# uidragonsoul.py:1819 DragonSoulChangeAttrWindow.__OverInResultItem
func __OverInResultItem(slotIndex: int) -> void:
	if self.resultItemInfo.has(slotIndex) and self.tooltipItem:
		var info = self.resultItemInfo[slotIndex]
		self.tooltipItem.SetInventoryItem(info[1], info[0])


# uidragonsoul.py:1824 DragonSoulChangeAttrWindow.__OverOutItem
func __OverOutItem() -> void:
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()


# uidragonsoul.py:1828 DragonSoulChangeAttrWindow.__PressChangeAttrButton
func __PressChangeAttrButton() -> void:
	for i in range(self.changeattrSlotLockStartIndex):
		if not self.changeattrItemInfo.has(i):
			self.wndPopupDialog.SetText(str(localeInfo.Get("DS_ALCHEMY_PLUS_NO_NEEDED_ITEM")))
			self.wndPopupDialog.Open()
			return
	var info = self.changeattrItemInfo[0]
	net.SendChatPacket("/ds_change_attr %s" % str(info[1]))


# uidragonsoul.py:1838 DragonSoulChangeAttrWindow.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.Close()
	return true


# uidragonsoul.py:1842 DragonSoulChangeAttrWindow.Refresh
func Refresh() -> void:
	self.__RefreshChangeAttrItemSlot()
	self.__ClearResultItemSlot()


# uidragonsoul.py:1846 DragonSoulChangeAttrWindow.__RefreshChangeAttrItemSlot
func __RefreshChangeAttrItemSlot() -> void:
	for slotPos in range(self.wndChangeAttrSlot.GetSlotCount()):
		self.wndChangeAttrSlot.ClearSlot(slotPos)
		if slotPos < self.changeattrSlotLockStartIndex:
			if self.changeattrItemInfo.has(slotPos):
				var info = self.changeattrItemInfo[slotPos]
				var itemVnum = player.GetItemIndex(info[0], info[1])
				if itemVnum:
					self.wndChangeAttrSlot.SetItemSlot(slotPos, itemVnum, info[2])
				else:
					self.changeattrItemInfo.erase(slotPos)

			if not self.changeattrItemInfo.has(slotPos):
				var reference_vnum: int = 0
				if 1 == slotPos:
					reference_vnum = int(dragon_soul_refine_settings.change_attr_flame_vnum)
				if 0 != reference_vnum:
					item.SelectItem(reference_vnum)
					var itemIcon = item.GetIconImage()
					var sz = item.GetItemSize()
					self.wndChangeAttrSlot.SetSlot(slotPos, 0, sz[0], sz[1], itemIcon, [1.0, 1.0, 1.0, 0.5])
					self.wndChangeAttrSlot.SetSlotCount(slotPos, 0)
			self.wndChangeAttrSlot.HideSlotBaseImage(slotPos)
		else:
			if self.changeattrItemInfo.has(slotPos):
				var info = self.changeattrItemInfo[slotPos]
				var remainCount = player.GetItemCount(info[0], info[1])
				player.SetItemCount(info[0], info[1], remainCount + info[2])
				self.changeattrItemInfo.erase(slotPos)
			self.wndChangeAttrSlot.ShowSlotBaseImage(slotPos)

	if self.changeattrItemInfo.size() == 0:
		self.__Initialize()

	self.wndChangeAttrSlot.RefreshSlot()


# uidragonsoul.py:1889 DragonSoulChangeAttrWindow.__GetEmptySlot
func __GetEmptySlot(itemVnum: int = 0) -> int:
	if 0 == itemVnum:
		return -1
	if self.__IsDragonSoul(itemVnum):
		if not self.changeattrItemInfo.has(0):
			return 0
	elif dragon_soul_refine_settings.change_attr_flame_vnum == itemVnum:
		if not self.changeattrItemInfo.has(1):
			return 1
	return -1


# uidragonsoul.py:1902 DragonSoulChangeAttrWindow.AutoSetItem
func AutoSetItem(inven: Array, itemCount: int) -> void:
	var itemVnum = player.GetItemIndex(inven[0], inven[1])
	var emptySlot: int = self.__GetEmptySlot(itemVnum)
	if -1 == emptySlot:
		return
	self.__SetItem(inven, emptySlot, itemCount)


# uidragonsoul.py:1911 DragonSoulChangeAttrWindow.__ClearResultItemSlot
func __ClearResultItemSlot() -> void:
	self.wndResultSlot.ClearSlot(0)
	self.resultItemInfo = {}


# uidragonsoul.py:1915 DragonSoulChangeAttrWindow.ChangeAttr_Success
func ChangeAttr_Success() -> void:
	if not self.changeattrItemInfo.has(0):
		self.__Initialize()
		self.Refresh()
		self.AutoSetFlameItem()
		return
	var info = self.changeattrItemInfo[0]
	var itemCount = player.GetItemCount(info[0], info[1])
	self.__Initialize()
	self.Refresh()
	self.AutoSetFlameItem()
	if itemCount > 0:
		self.resultItemInfo[0] = [info[0], info[1], itemCount]
		self.wndResultSlot.SetItemSlot(0, player.GetItemIndex(info[0], info[1]), itemCount)
		if self.wndDragonSoul:
			self.wndDragonSoul.HighlightSlot(info[1])


# uidragonsoul.py:1926 DragonSoulChangeAttrWindow.ChangeAttr_Failed
func ChangeAttr_Failed() -> void:
	self.__Initialize()
	self.Refresh()


# uidragonsoul.py:1930 DragonSoulChangeAttrWindow.AutoSetFlameItem
func AutoSetFlameItem() -> void:
	for itemSlot in range(player.INVENTORY_PAGE_SIZE * player.INVENTORY_PAGE_COUNT):
		var itemVnum = player.GetItemIndex(itemSlot)
		if itemVnum == dragon_soul_refine_settings.change_attr_flame_vnum:
			self.AutoSetItem([player.INVENTORY, itemSlot], player.GetItemCount(player.INVENTORY, itemSlot))


# uidragonsoul.py:1936 DragonSoulChangeAttrWindow.SetInventoryWindows
func SetInventoryWindows(inv, dsWnd) -> void:
	self.wndInventory = inv
	self.wndDragonSoul = dsWnd
