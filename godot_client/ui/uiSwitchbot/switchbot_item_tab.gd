# Port of `client/root/uiswitchbot.py` class `SwitchbotItemTab` (line 61).
extends "res://ui/ui/thin_board_circle.gd"


var slot_num: int = 0
var tooltipItem = null
var onSelectEvent = null
var onPlacedItemEvent = null
var statusBar = null
var selectBox = null
var itemSlot = null
var selectButton = null
var lastSelectAlpha: int = 255
var lastSelectAlphaDir: int = 1


# uiswitchbot.py:62 SwitchbotItemTab.__init__
func _init(p_slot_num: int) -> void:
	super()
	self.slot_num = p_slot_num
	self.__Initialize()
	self.__LoadItemTab()
	self.__BindEvents()


# uiswitchbot.py:71 SwitchbotItemTab.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiswitchbot.py:74 SwitchbotItemTab.__Initialize
func __Initialize() -> void:
	self.tooltipItem = null
	self.onSelectEvent = null
	self.statusBar = null
	self.itemSlot = null
	self.selectButton = null
	self.lastSelectAlpha = 255
	self.lastSelectAlphaDir = 1


# uiswitchbot.py:85 SwitchbotItemTab.__LoadItemTab
func __LoadItemTab() -> void:
	var tabWidth: int = uiSwitchbot.GetItemTabWidth()
	var topHeight: int = uiSwitchbot.TOP_PANEL_HEIGHT

	self.SetSize(tabWidth, topHeight)

	self.statusBar = ui.Bar.new()
	self.statusBar.SetParent(self)
	self.statusBar.SetSize(tabWidth - 4, topHeight - 4)
	self.statusBar.SetPosition(2, 2)

	self.selectBox = ui.Box.new()
	self.selectBox.SetParent(self)
	self.selectBox.SetPosition(1, 1)
	self.selectBox.SetSize(tabWidth - 2, topHeight - 2)
	self.selectBox.SetColor(uiSwitchbot.GetColorSelected())

	self.selectButton = ui.RadioButton.new()
	self.selectButton.SetParent(self)
	self.selectButton.SetUpVisual("d:/ymir work/ui/switchbot/btn_small_01.sub")
	self.selectButton.SetOverVisual("d:/ymir work/ui/switchbot/btn_small_02.sub")
	self.selectButton.SetDownVisual("d:/ymir work/ui/switchbot/btn_small_03.sub")
	self.selectButton.SetDisableVisual("d:/ymir work/ui/switchbot/btn_small_01.sub")
	self.selectButton.SetWindowHorizontalAlignCenter()
	self.selectButton.SetPosition(0, 5)
	self.selectButton.SetText(str(self.slot_num + 1))
	self.selectButton.Show()

	self.itemSlot = ui.GridSlotWindow.new()
	self.itemSlot.SetParent(self)
	self.itemSlot.ArrangeSlot(0, 1, 3, 32, 32, 0, 0)
	self.itemSlot.SetSlotBaseImage("d:/ymir work/ui/public/slot_base.sub", 1.0, 1.0, 1.0, 1.0)
	self.itemSlot.SetWindowHorizontalAlignCenter()
	self.itemSlot.SetPosition(0, 30)
	self.itemSlot.Show()


# uiswitchbot.py:118 SwitchbotItemTab.__BindEvents
func __BindEvents() -> void:
	self.itemSlot.SetOverInItemEvent(self.OverInItem)
	self.itemSlot.SetOverOutItemEvent(self.OverOutItem)
	self.itemSlot.SetSelectEmptySlotEvent(self.SelectEmptySlot)
	self.itemSlot.SetSelectItemSlotEvent(self.SelectItemSlot)
	self.itemSlot.SetUnselectItemSlotEvent(self.UseItemSlot)
	self.itemSlot.SetUseSlotEvent(self.UseItemSlot)

	self.selectButton.SetEvent(self.__OnSelectButtonClick)


# uiswitchbot.py:128 SwitchbotItemTab.Destroy
func Destroy() -> void:
	self.__Initialize()


# uiswitchbot.py:131 SwitchbotItemTab.SetItemToolTip
func SetItemToolTip(tt) -> void:
	self.tooltipItem = tt


# uiswitchbot.py:134 SwitchbotItemTab.OnPlacedItem
func OnPlacedItem(p_slot_num: int) -> void:
	if self.onPlacedItemEvent:
		self.onPlacedItemEvent.call(p_slot_num)


# uiswitchbot.py:137 SwitchbotItemTab.OverOutItem
func OverOutItem() -> void:
	self.itemSlot.SetUsableItem(false)
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()


# uiswitchbot.py:142 SwitchbotItemTab.OverInItem
func OverInItem(_overSlotPos: int) -> void:
	self.itemSlot.SetUsableItem(true)
	if self.IsEmpty() or not self.tooltipItem:
		return

	self.tooltipItem.ClearToolTip()
	var itemVnum = player.GetItemIndex(player.SWITCHBOT, self.slot_num)
	var metinSlot: Array = []
	for i in range(player.METIN_SOCKET_MAX_NUM):
		metinSlot.append(player.GetItemMetinSocket(player.SWITCHBOT, self.slot_num, i))
	var attrSlot: Array = []
	for i in range(player.ATTRIBUTE_SLOT_MAX_NUM):
		attrSlot.append(player.GetItemAttribute(player.SWITCHBOT, self.slot_num, i))

	self.tooltipItem.AddItemData(itemVnum, metinSlot, attrSlot)
	self.tooltipItem.ShowToolTip()


# uiswitchbot.py:157 SwitchbotItemTab.SelectEmptySlot
func SelectEmptySlot(_selectedSlotPos: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	if mouseModule.mouseController.isAttached():
		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedItemCount = mouseModule.mouseController.GetAttachedItemCount()

		if player.SLOT_TYPE_INVENTORY == attachedSlotType:
			net.SendItemMovePacket(player.INVENTORY, attachedSlotPos, player.SWITCHBOT, self.slot_num, int(attachedItemCount))
		elif player.SLOT_TYPE_SWITCHBOT == attachedSlotType:
			net.SendItemMovePacket(player.SWITCHBOT, attachedSlotPos, player.SWITCHBOT, self.slot_num, int(attachedItemCount))

		mouseModule.mouseController.DeattachObject()
		self.OnPlacedItem(self.slot_num)


# uiswitchbot.py:179 SwitchbotItemTab.SelectItemSlot
func SelectItemSlot(_itemSlotIndex: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return
	if switchbot.IsActive(self.slot_num):
		return

	if mouseModule.mouseController.isAttached():
		mouseModule.mouseController.DeattachObject()
	else:
		if app.IsPressed(app.DIK_LALT):
			var link = player.GetItemLink(player.SWITCHBOT, self.slot_num)
			ime.PasteString(link)
		else:
			var itemVnum = player.GetItemIndex(player.SWITCHBOT, self.slot_num)
			var itemCount = player.GetItemCount(player.SWITCHBOT, self.slot_num)
			mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_SWITCHBOT, self.slot_num, itemVnum, itemCount)


# uiswitchbot.py:198 SwitchbotItemTab.UseItemSlot
func UseItemSlot(_slotIndex: int) -> void:
	var curCursorNum = app.GetCursor()
	if app.SELL == curCursorNum:
		return
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	net.SendItemUsePacket(player.SWITCHBOT, self.slot_num)
	mouseModule.mouseController.DeattachObject()
	self.OverOutItem()


# uiswitchbot.py:210 SwitchbotItemTab.RefreshItemSlot
func RefreshItemSlot() -> void:
	if self.IsEmpty():
		switchbot.ClearSlot(self.slot_num)
		self.itemSlot.ClearSlot(0)
		self.statusBar.Hide()
	else:
		var itemCount = player.GetItemCount(player.SWITCHBOT, self.slot_num)
		var itemVnum = player.GetItemIndex(player.SWITCHBOT, self.slot_num)
		if itemCount == 1:
			itemCount = 0

		self.itemSlot.SetItemSlot(0, itemVnum, itemCount)
		self.statusBar.Show()
		if self.IsActive():
			self.itemSlot.ActivateSlot(0)
			self.statusBar.SetColor(uiSwitchbot.GetColorActive())
		else:
			self.itemSlot.DeactivateSlot(0)
			if self.IsFinished():
				self.statusBar.SetColor(uiSwitchbot.GetColorFinished())
			else:
				self.statusBar.SetColor(uiSwitchbot.GetColorInactive())

	self.itemSlot.RefreshSlot()


# uiswitchbot.py:237 SwitchbotItemTab.IsEmpty
func IsEmpty() -> bool:
	var itemVnum = player.GetItemIndex(player.SWITCHBOT, self.slot_num)
	return not bool(itemVnum)


# uiswitchbot.py:241 SwitchbotItemTab.IsActive
func IsActive() -> bool:
	return bool(switchbot.IsActive(self.slot_num))


# uiswitchbot.py:244 SwitchbotItemTab.IsFinished
func IsFinished() -> bool:
	return bool(switchbot.IsFinished(self.slot_num))


# uiswitchbot.py:247 SwitchbotItemTab.GetSlotNum
func GetSlotNum() -> int:
	return self.slot_num


# uiswitchbot.py:250 SwitchbotItemTab.SetOnSelectEvent
func SetOnSelectEvent(event: Callable) -> void:
	self.onSelectEvent = event


# uiswitchbot.py:253 SwitchbotItemTab.__OnSelectButtonClick
func __OnSelectButtonClick() -> void:
	if self.onSelectEvent:
		self.onSelectEvent.call(self.slot_num)


# uiswitchbot.py:257 SwitchbotItemTab.SetUp
func SetUp() -> void:
	if self.selectButton:
		self.selectButton.SetUp()
		self.selectBox.Hide()


# uiswitchbot.py:262 SwitchbotItemTab.Down
func Down() -> void:
	if self.selectButton:
		self.selectButton.Down()
		self.lastSelectAlpha = 255
		self.selectBox.Show()


# uiswitchbot.py:269 SwitchbotItemTab.OnUpdate
func OnUpdate() -> void:
	if self.selectBox.IsShow():
		var rate: int = 3
		self.lastSelectAlpha -= (rate * self.lastSelectAlphaDir)
		if self.lastSelectAlpha <= 0:
			self.lastSelectAlpha = 0
			self.lastSelectAlphaDir = -1
		elif self.lastSelectAlpha >= 255:
			self.lastSelectAlpha = 255
			self.lastSelectAlphaDir = 1
		self.selectBox.SetColor(grp.GenerateColor(1.0, 1.0, 1.0, float(self.lastSelectAlpha) / 255.0))
