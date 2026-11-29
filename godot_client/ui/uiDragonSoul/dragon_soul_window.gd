# Port of `client/root/uidragonsoul.py` class `DragonSoulWindow` (line 25).
extends "res://ui/ui/script_window.gd"

static func _get_kind_tap_titles() -> Array:
	return [
		str(uiScriptLocale.Get("DRAGONSOUL_TAP_TITLE_1")),
		str(uiScriptLocale.Get("DRAGONSOUL_TAP_TITLE_2")),
		str(uiScriptLocale.Get("DRAGONSOUL_TAP_TITLE_3")),
		str(uiScriptLocale.Get("DRAGONSOUL_TAP_TITLE_4")),
		str(uiScriptLocale.Get("DRAGONSOUL_TAP_TITLE_5")),
		str(uiScriptLocale.Get("DRAGONSOUL_TAP_TITLE_6")),
	]

var questionDialog = null
var tooltipItem = null
var sellingSlotNumber: int = -1
var _sellingItemCount: int = 0
var isLoaded: int = 0
var isActivated: bool = false
var DSKindIndex: int = 0
var tabDict = null
var wndInventory = 0
var tabButtonDict = null
var deckPageIndex: int = 0
var inventoryPageIndex: int = 0
var wndPrivateShop = null
var wndPrivateShopSearch = null

var board = null
var wndItem = null
var wndEquip = null
var activateButton = null
var refineButton = null
var deckTab: Array = []
var inventoryTab: Array = []
var tabText = null
var dlgQuestion = null
var wndPopupDialog = null
var popup = null
var pop = null
var listHighlightedSlot: Array = []
var mallButton = null
var equipmentTab: Array = []
var wndDragonSoulRefine = null
var wndDragonSoulChangeAttr = null
var srcItemPos: Array = [0, 0]
var dstItemPos: Array = [0, 0]


# uidragonsoul.py:28 DragonSoulWindow.__init__
func _init() -> void:
	super()
	self.questionDialog = null
	self.tooltipItem = null
	self.sellingSlotNumber = -1
	self.isLoaded = 0
	self.isActivated = false
	self.DSKindIndex = 0
	self.tabDict = null
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		self.wndInventory = 0
	self.tabButtonDict = null
	self.deckPageIndex = 0
	self.inventoryPageIndex = 0
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		self.wndPrivateShop = null
		self.wndPrivateShopSearch = null
	self.SetWindowName("DragonSoulWindow")
	self.__LoadWindow()


# uidragonsoul.py:48 DragonSoulWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uidragonsoul.py:51 DragonSoulWindow.Show
func Show() -> void:
	self.__LoadWindow()
	super.Show()


# uidragonsoul.py:55 DragonSoulWindow.__LoadWindow
func __LoadWindow() -> void:
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, str(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH")) + "dragonsoulwindow.py")

	if localeInfo.IsARABIC():
		for childName in ["Equipment_Base", "Tab_01", "Tab_02", "Tab_03", "Tab_04", "Tab_05", "Tab_06"]:
			self.board = self.GetChild(childName)
			self.board.SetScale(-1.0, 1.0)
			self.board.SetRenderingRect(-1.0, 0.0, 1.0, 0.0)

	var itemWnd = self.GetChild("ItemSlot")
	var equipWnd = self.GetChild("EquipmentSlot")
	self.activateButton = self.GetChild("activate")
	self.refineButton = self.GetChild("refine")
	self.deckTab = [self.GetChild("deck1"), self.GetChild("deck2")]
	self.GetChild("TitleBar").SetCloseEvent(self.Close)
	self.inventoryTab = [
		self.GetChild("Inventory_Tab_01"),
		self.GetChild("Inventory_Tab_02"),
		self.GetChild("Inventory_Tab_03"),
		self.GetChild("Inventory_Tab_04"),
		self.GetChild("Inventory_Tab_05"),
	]
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		self.inventoryTab.append(self.GetChild("Inventory_Tab_06"))

	self.tabDict = {
		0: self.GetChild("Tab_01"),
		1: self.GetChild("Tab_02"),
		2: self.GetChild("Tab_03"),
		3: self.GetChild("Tab_04"),
		4: self.GetChild("Tab_05"),
		5: self.GetChild("Tab_06"),
	}
	self.tabButtonDict = {
		0: self.GetChild("Tab_Button_01"),
		1: self.GetChild("Tab_Button_02"),
		2: self.GetChild("Tab_Button_03"),
		3: self.GetChild("Tab_Button_04"),
		4: self.GetChild("Tab_Button_05"),
		5: self.GetChild("Tab_Button_06"),
	}
	self.tabText = self.GetChild("tab_text_area")

	for tabKey in self.tabButtonDict:
		self.tabButtonDict[tabKey].SetEvent(self.SetDSKindIndex, tabKey)

	itemWnd.SetOverInItemEvent(self.OverInItem)
	itemWnd.SetOverOutItemEvent(self.OverOutItem)
	itemWnd.SetSelectItemSlotEvent(self.SelectItemSlot)
	itemWnd.SetSelectEmptySlotEvent(self.SelectEmptySlot)
	itemWnd.SetUnselectItemSlotEvent(self.UseItemSlot)
	itemWnd.SetUseSlotEvent(self.UseItemSlot)

	equipWnd.SetSelectEmptySlotEvent(self.SelectEmptyEquipSlot)
	equipWnd.SetSelectItemSlotEvent(self.SelectEquipItemSlot)
	equipWnd.SetUnselectItemSlotEvent(self.UseEquipItemSlot)
	equipWnd.SetUseSlotEvent(self.UseEquipItemSlot)
	equipWnd.SetOverInItemEvent(self.OverInEquipItem)
	equipWnd.SetOverOutItemEvent(self.OverOutEquipItem)

	self.deckTab[0].SetToggleDownEvent(func(): self.SetDeckPage(0))
	self.deckTab[1].SetToggleDownEvent(func(): self.SetDeckPage(1))
	self.deckTab[0].SetToggleUpEvent(func(): self.__DeckButtonDown(0))
	self.deckTab[1].SetToggleUpEvent(func(): self.__DeckButtonDown(1))
	self.deckTab[0].Down()

	for p in range(self.inventoryTab.size()):
		var pageIdx: int = p
		self.inventoryTab[pageIdx].SetEvent(func(): self.SetInventoryPage(pageIdx))
	self.inventoryTab[0].Down()

	self.wndItem = itemWnd
	self.wndEquip = equipWnd

	self.dlgQuestion = uiCommon.QuestionDialog2.new()
	self.dlgQuestion.Close()
	self.refineButton.SetEvent(self.OpenRefineWindow)

	self.activateButton.SetToggleDownEvent(self.ActivateButtonClick)
	self.activateButton.SetToggleUpEvent(self.ActivateButtonClick)
	self.wndPopupDialog = uiCommon.PopupDialog.new()

	self.listHighlightedSlot = []

	self.SetInventoryPage(0)
	self.RefreshItemSlot()
	self.RefreshEquipSlotWindow()
	self.RefreshBagSlotWindow()
	self.SetDSKindIndex(0)
	self.activateButton.Enable()
	self.deckTab[self.deckPageIndex].Down()
	self.activateButton.SetUp()


# uidragonsoul.py:185 DragonSoulWindow.Destroy
func Destroy() -> void:
	self.ClearDictionary()
	self.tooltipItem = null
	self.wndItem = 0
	self.wndEquip = 0
	self.refineButton = null
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		self.wndInventory = 0
	self.activateButton = 0
	self.questionDialog = null
	self.mallButton = null
	self.inventoryTab = []
	self.deckTab = []
	self.equipmentTab = []
	self.tabDict = null
	self.tabButtonDict = null
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		self.wndPrivateShop = null
		self.wndPrivateShopSearch = null


# uidragonsoul.py:205 DragonSoulWindow.Close
func Close() -> void:
	if null != self.tooltipItem:
		self.tooltipItem.HideToolTip()
	self.Hide()


# uidragonsoul.py:210 DragonSoulWindow.__DeckButtonDown
func __DeckButtonDown(deck: int) -> void:
	self.deckTab[deck].Down()


# uidragonsoul.py:213 DragonSoulWindow.OpenRefineWindow
func OpenRefineWindow() -> void:
	player.SendDragonSoulRefine(player.DRAGON_SOUL_REFINE_OPEN)


# uidragonsoul.py:215 DragonSoulWindow.SetInventoryPage
func SetInventoryPage(page: int) -> void:
	if self.inventoryPageIndex != page:
		self.__HighlightSlot_ClearCurrentPage()
	self.inventoryPageIndex = page
	var g: int = 6 if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS else 5
	self.inventoryTab[(page + 1) % g].SetUp()
	self.inventoryTab[(page + 2) % g].SetUp()
	self.inventoryTab[(page + 3) % g].SetUp()
	self.inventoryTab[(page + 4) % g].SetUp()
	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		self.inventoryTab[(page + 5) % g].SetUp()
	self.RefreshBagSlotWindow()


# uidragonsoul.py:230 DragonSoulWindow.SetItemToolTip
func SetItemToolTip(tt) -> void:
	self.tooltipItem = tt


# uidragonsoul.py:233 DragonSoulWindow.RefreshItemSlot
func RefreshItemSlot() -> void:
	self.RefreshBagSlotWindow()
	self.RefreshEquipSlotWindow()


# uidragonsoul.py:237 DragonSoulWindow.RefreshEquipSlotWindow
func RefreshEquipSlotWindow() -> void:
	for i in range(6):
		var slotNumber: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.INVENTORY, player.DRAGON_SOUL_EQUIPMENT_SLOT_START + i)
		var itemVnum = player.GetItemIndex(slotNumber)
		self.wndEquip.SetItemSlot(player.DRAGON_SOUL_EQUIPMENT_SLOT_START + i, itemVnum, 0)
		self.wndEquip.EnableSlot(player.DRAGON_SOUL_EQUIPMENT_SLOT_START + i)

		if itemVnum != 0:
			item.SelectItem(itemVnum)
			for j in range(item.LIMIT_MAX_NUM):
				var lim = item.GetLimit(j)
				var limitType = lim[0]
				var remain_time = 999
				if item.LIMIT_REAL_TIME == limitType or item.LIMIT_REAL_TIME_START_FIRST_USE == limitType or item.LIMIT_TIMER_BASED_ON_WEAR == limitType:
					remain_time = player.GetItemMetinSocket(player.INVENTORY, slotNumber, 0)
				if remain_time <= 0:
					self.wndEquip.DisableSlot(player.DRAGON_SOUL_EQUIPMENT_SLOT_START + i)
					break

	self.wndEquip.RefreshSlot()


# uidragonsoul.py:263 DragonSoulWindow.ActivateEquipSlotWindow
func ActivateEquipSlotWindow(deck: int) -> void:
	for i in range(6):
		var plusCount: int = 6 if deck == 2 else 0
		self.wndEquip.ActivateSlot(player.DRAGON_SOUL_EQUIPMENT_SLOT_START + i + plusCount)


# uidragonsoul.py:271 DragonSoulWindow.DeactivateEquipSlotWindow
func DeactivateEquipSlotWindow() -> void:
	for i in range(12):
		self.wndEquip.DeactivateSlot(player.DRAGON_SOUL_EQUIPMENT_SLOT_START + i)


# uidragonsoul.py:275 DragonSoulWindow.RefreshStatus
func RefreshStatus() -> void:
	self.RefreshItemSlot()


# uidragonsoul.py:278 DragonSoulWindow.__InventoryLocalSlotPosToGlobalSlotPos
func __InventoryLocalSlotPosToGlobalSlotPos(window_type: int, local_slot_pos: int) -> int:
	if player.INVENTORY == window_type:
		return self.deckPageIndex * player.DRAGON_SOUL_EQUIPMENT_FIRST_SIZE + local_slot_pos

	if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
		return (self.DSKindIndex * 6 * player.DRAGON_SOUL_PAGE_SIZE) + self.inventoryPageIndex * player.DRAGON_SOUL_PAGE_SIZE + local_slot_pos
	else:
		return (self.DSKindIndex * 5 * player.DRAGON_SOUL_PAGE_SIZE) + self.inventoryPageIndex * player.DRAGON_SOUL_PAGE_SIZE + local_slot_pos


# uidragonsoul.py:287 DragonSoulWindow.RefreshBagSlotWindow
func RefreshBagSlotWindow() -> void:
	for i in range(player.DRAGON_SOUL_PAGE_SIZE):
		self.wndItem.EnableSlot(i)
		var slotNumber: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.DRAGON_SOUL_INVENTORY, i)
		var itemCount = player.GetItemCount(player.DRAGON_SOUL_INVENTORY, slotNumber)
		if 0 == itemCount:
			self.wndItem.ClearSlot(i)
			continue
		elif 1 == itemCount:
			itemCount = 0
		var itemVnum = player.GetItemIndex(player.DRAGON_SOUL_INVENTORY, slotNumber)
		self.wndItem.SetItemSlot(i, itemVnum, itemCount)

		if itemVnum != 0:
			item.SelectItem(itemVnum)
			for j in range(item.LIMIT_MAX_NUM):
				var lim = item.GetLimit(j)
				var limitType = lim[0]
				var remain_time = 999
				if item.LIMIT_REAL_TIME == limitType or item.LIMIT_REAL_TIME_START_FIRST_USE == limitType or item.LIMIT_TIMER_BASED_ON_WEAR == limitType:
					remain_time = player.GetItemMetinSocket(player.DRAGON_SOUL_INVENTORY, slotNumber, 0)
				if remain_time <= 0:
					self.wndItem.DisableSlot(i)
					break

	self.__HighlightSlot_RefreshCurrentPage()
	self.wndItem.RefreshSlot()

	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		if self.wndPrivateShop:
			self.wndPrivateShop.RefreshLockedSlot()


# uidragonsoul.py:330 DragonSoulWindow.ShowToolTip
func ShowToolTip(window_type: int, slotIndex: int) -> void:
	if null != self.tooltipItem:
		if player.INVENTORY == window_type:
			self.tooltipItem.SetInventoryItem(slotIndex)
		else:
			self.tooltipItem.SetInventoryItem(slotIndex, player.DRAGON_SOUL_INVENTORY)


# uidragonsoul.py:337 DragonSoulWindow.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.Close()
	return true


# uidragonsoul.py:341 DragonSoulWindow.OnTop
func OnTop() -> void:
	if null != self.tooltipItem:
		self.tooltipItem.SetTop()
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		if self.wndPrivateShop:
			self.wndPrivateShop.RefreshLockedSlot()


# uidragonsoul.py:350 DragonSoulWindow.OverOutItem
func OverOutItem() -> void:
	self.wndItem.SetUsableItem(false)
	if null != self.tooltipItem:
		self.tooltipItem.HideToolTip()


# uidragonsoul.py:355 DragonSoulWindow.OverInItem
func OverInItem(overSlotPos: int) -> void:
	self.wndItem.DeactivateSlot(overSlotPos)
	var globalPos: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.DRAGON_SOUL_INVENTORY, overSlotPos)
	var idx: int = self.listHighlightedSlot.find(globalPos)
	if idx != -1:
		self.listHighlightedSlot.remove_at(idx)

	self.wndItem.SetUsableItem(false)
	self.ShowToolTip(player.DRAGON_SOUL_INVENTORY, globalPos)


# uidragonsoul.py:366 DragonSoulWindow.__UseItem
func __UseItem(slotIndex: int) -> void:
	if 0 == player.GetItemMetinSocket(player.DRAGON_SOUL_INVENTORY, slotIndex, 0):
		self.wndPopupDialog.SetText(str(localeInfo.Get("DRAGON_SOUL_EXPIRED")))
		self.wndPopupDialog.Open()
		return
	self.__EquipItem(slotIndex)


func _get_refine_window():
	if self.wndDragonSoulRefine is WeakRef:
		return self.wndDragonSoulRefine.get_ref()
	return self.wndDragonSoulRefine


# uidragonsoul.py:375 DragonSoulWindow.__EquipItem
func __EquipItem(slotIndex: int) -> void:
	var itemVNum = player.GetItemIndex(player.DRAGON_SOUL_INVENTORY, slotIndex)
	item.SelectItem(itemVNum)
	var subType = item.GetItemSubType()
	var equipSlotPos: int = player.DRAGON_SOUL_EQUIPMENT_SLOT_START + self.deckPageIndex * player.DRAGON_SOUL_EQUIPMENT_FIRST_SIZE + int(subType)
	var srcPos: Array = [player.DRAGON_SOUL_INVENTORY, slotIndex]
	var dstPos: Array = [player.INVENTORY, equipSlotPos]
	var refineWnd = self._get_refine_window()
	if refineWnd == null or not refineWnd.IsShow():
		self.__OpenQuestionDialog(true, srcPos, dstPos)


# uidragonsoul.py:387 DragonSoulWindow.SelectItemSlot
func SelectItemSlot(localSlotIndex: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	var itemSlotIndex: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.DRAGON_SOUL_INVENTORY, localSlotIndex)

	if mouseModule.mouseController.isAttached():
		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedItemVID = mouseModule.mouseController.GetAttachedItemIndex()
		var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)

		if player.SLOT_TYPE_INVENTORY == attachedSlotType:
			if player.IsDSEquipmentSlot(attachedInvenType, attachedSlotPos):
				self.__OpenQuestionDialog(false, [attachedInvenType, attachedSlotPos], [player.DRAGON_SOUL_INVENTORY, itemSlotIndex])
			else:
				var ITEM_USE: int = 3
				var ITEM_EXTRACT: int = 31
				item.SelectItem(attachedItemVID)
				var iType = item.GetItemType()
				var iSubType = item.GetItemSubType()
				if iType == ITEM_EXTRACT or (iType == ITEM_USE and iSubType in [item.USE_TIME_CHARGE_PER, item.USE_TIME_CHARGE_FIX]):
					net.SendItemUseToItemPacket(attachedInvenType, attachedSlotPos, player.DRAGON_SOUL_INVENTORY, itemSlotIndex)
		elif player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == attachedInvenType:
			net.SendItemUseToItemPacket(attachedInvenType, attachedSlotPos, player.DRAGON_SOUL_INVENTORY, itemSlotIndex)

		mouseModule.mouseController.DeattachObject()
	else:
		var curCursorNum = app.GetCursor()
		if app.SELL == curCursorNum:
			self.__SellItem(itemSlotIndex)
		elif app.BUY == curCursorNum:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("SHOP_BUY_INFO")))
		elif app.IsPressed(app.DIK_LALT):
			var link = player.GetItemLink(player.DRAGON_SOUL_INVENTORY, itemSlotIndex)
			ime.PasteString(link)

			if app.ENABLE_PREMIUM_PRIVATE_SHOP:
				if self.wndPrivateShop and self.wndPrivateShop.IsShow():
					self.wndPrivateShop.AttachItemToPrivateShop(itemSlotIndex, player.SLOT_TYPE_DRAGON_SOUL_INVENTORY)
					return
				if self.wndPrivateShopSearch and self.wndPrivateShopSearch.IsShow():
					# Defect: uidragonsoul.py:439 referenced undefined `itemIndex`.
					self.wndPrivateShopSearch.SelectItem(player.GetItemIndex(player.DRAGON_SOUL_INVENTORY, itemSlotIndex))
					return
		else:
			var selectedItemVNum = player.GetItemIndex(player.DRAGON_SOUL_INVENTORY, itemSlotIndex)
			var itemCount = player.GetItemCount(player.DRAGON_SOUL_INVENTORY, itemSlotIndex)
			mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_DRAGON_SOUL_INVENTORY, itemSlotIndex, selectedItemVNum, itemCount)
			self.wndItem.SetUseMode(false)
			snd.PlaySound("sound/ui/pick.wav")


# uidragonsoul.py:451 DragonSoulWindow.__SellItem
func __SellItem(itemSlotPos: int) -> void:
	if not player.IsDSEquipmentSlot(player.DRAGON_SOUL_INVENTORY, itemSlotPos):
		self.sellingSlotNumber = itemSlotPos
		var itemIndex = player.GetItemIndex(player.DRAGON_SOUL_INVENTORY, itemSlotPos)
		var itemCount: int = int(player.GetItemCount(player.DRAGON_SOUL_INVENTORY, itemSlotPos))

		item.SelectItem(itemIndex)

		if item.IsAntiFlag(item.ANTIFLAG_SELL):
			var dlg = uiCommon.PopupDialog.new()
			dlg.SetText(str(localeInfo.Get("SHOP_CANNOT_SELL_ITEM")))
			dlg.SetAcceptEvent(self.__OnClosePopupDialog)
			dlg.Open()
			self.popup = dlg
			return

		var itemPrice: int = int(item.GetISellItemPrice())
		if item.Is1GoldItem():
			itemPrice = int(int(itemCount / maxi(1, itemPrice)) / 5)
		else:
			itemPrice = int((itemPrice * itemCount) / 5)

		var itemName = item.GetItemName()
		self.questionDialog = uiCommon.QuestionDialog.new()
		self.questionDialog.SetText(localeInfo.DO_YOU_SELL_ITEM(itemName, itemCount, itemPrice))
		self.questionDialog.SetAcceptEvent(self.SellItem)
		self.questionDialog.SetCancelEvent(self.OnCloseQuestionDialog)
		self.questionDialog.Open()
		self._sellingItemCount = itemCount


# uidragonsoul.py:485 DragonSoulWindow.SellItem
func SellItem() -> void:
	net.SendShopSellPacketNew(self.sellingSlotNumber, self._sellingItemCount, player.DRAGON_SOUL_INVENTORY)
	snd.PlaySound("sound/ui/money.wav")
	self.OnCloseQuestionDialog()


# uidragonsoul.py:492 DragonSoulWindow.OnCloseQuestionDialog
func OnCloseQuestionDialog() -> void:
	if self.questionDialog:
		self.questionDialog.Close()
	self.questionDialog = null


# uidragonsoul.py:499 DragonSoulWindow.__OnClosePopupDialog
func __OnClosePopupDialog() -> void:
	self.pop = null


# uidragonsoul.py:502 DragonSoulWindow.SelectEmptySlot
func SelectEmptySlot(localSlotPos: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	var selectedSlotPos: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.DRAGON_SOUL_INVENTORY, localSlotPos)
	if mouseModule.mouseController.isAttached():
		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedItemIndex = mouseModule.mouseController.GetAttachedItemIndex()
		var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)

		if player.SLOT_TYPE_PRIVATE_SHOP == attachedSlotType:
			if app.ENABLE_PREMIUM_PRIVATE_SHOP:
				if not uiPrivateShopBuilder.IsBuildingPrivateShop():
					self.wndPrivateShop.SendItemCheckoutPacket(attachedSlotPos, selectedSlotPos)
					mouseModule.mouseController.DeattachObject()
					return
			mouseModule.mouseController.RunCallBack("INVENTORY")
		elif player.SLOT_TYPE_SHOP == attachedSlotType:
			net.SendShopBuyPacket(attachedSlotPos)
		elif player.SLOT_TYPE_SAFEBOX == attachedSlotType:
			if player.ITEM_MONEY == attachedItemIndex:
				net.SendSafeboxWithdrawMoneyPacket(mouseModule.mouseController.GetAttachedItemCount())
				snd.PlaySound("sound/ui/money.wav")
			else:
				net.SendSafeboxCheckoutPacket(attachedSlotPos, player.DRAGON_SOUL_INVENTORY, selectedSlotPos)
		elif player.SLOT_TYPE_MALL == attachedSlotType:
			net.SendMallCheckoutPacket(attachedSlotPos, player.DRAGON_SOUL_INVENTORY, selectedSlotPos)
		elif player.SLOT_TYPE_INVENTORY == attachedSlotType:
			if player.IsDSEquipmentSlot(attachedInvenType, attachedSlotPos):
				self.__OpenQuestionDialog(false, [attachedInvenType, attachedSlotPos], [player.DRAGON_SOUL_INVENTORY, selectedSlotPos])
		elif player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == attachedSlotType:
			var attachedCount = mouseModule.mouseController.GetAttachedItemCount()
			self.__SendMoveItemPacket(attachedInvenType, attachedSlotPos, player.DRAGON_SOUL_INVENTORY, selectedSlotPos, attachedCount)

		mouseModule.mouseController.DeattachObject()


# uidragonsoul.py:554 DragonSoulWindow.BindPrivateShopClass (ENABLE_PREMIUM_PRIVATE_SHOP)
func BindPrivateShopClass(wnd) -> void:
	self.wndPrivateShop = wnd


# uidragonsoul.py:557 DragonSoulWindow.BindPrivateShopSearchClass (ENABLE_PREMIUM_PRIVATE_SHOP)
func BindPrivateShopSearchClass(wnd) -> void:
	self.wndPrivateShopSearch = wnd


# uidragonsoul.py:560 DragonSoulWindow.GetDSKindIndex
func GetDSKindIndex() -> int:
	return self.DSKindIndex


# uidragonsoul.py:563 DragonSoulWindow.GetInventoryPageIndex
func GetInventoryPageIndex() -> int:
	return self.inventoryPageIndex


# uidragonsoul.py:566 DragonSoulWindow.UseItemSlot
func UseItemSlot(localSlotIndex: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS():
		return
	var slotIndex: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.DRAGON_SOUL_INVENTORY, localSlotIndex)
	var refineWnd = self._get_refine_window()
	if refineWnd and refineWnd.IsShow():
		if uiPrivateShopBuilder.IsBuildingPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_ITEM_FAILURE_PRIVATE_SHOP")))
			return
		refineWnd.AutoSetItem([player.DRAGON_SOUL_INVENTORY, slotIndex], 1)
		return

	self.__UseItem(slotIndex)
	mouseModule.mouseController.DeattachObject()
	self.OverOutItem()


# uidragonsoul.py:586 DragonSoulWindow.IsActiveDragonSoul (ENABLE_DRAGONSOUL_ALCHEMY_PLUS)
func IsActiveDragonSoul() -> bool:
	return self.isActivated


# uidragonsoul.py:599 DragonSoulWindow.UseItemFastSlot
func UseItemFastSlot(slotIndex: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS():
		return
	var refineWnd = self._get_refine_window()
	if refineWnd and refineWnd.IsShow():
		if uiPrivateShopBuilder.IsBuildingPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_ITEM_FAILURE_PRIVATE_SHOP")))
			return
		refineWnd.AutoSetItem([player.DRAGON_SOUL_INVENTORY, slotIndex], 1)


# uidragonsoul.py:613 DragonSoulWindow.UseItemFastSlotTest
func UseItemFastSlotTest(slot: int) -> int:
	if self.inventoryPageIndex >= 0 and self.inventoryPageIndex <= 2:
		return self.__InventoryLocalSlotPosToGlobalSlotPos(player.DRAGON_SOUL_INVENTORY, slot)
	else:
		chat.AppendChat(chat.CHAT_TYPE_INFO, "localeInfo.RAFINARE_2")
		return -1


# uidragonsoul.py:620 DragonSoulWindow.InventoryPageIndexDS
func InventoryPageIndexDS() -> int:
	return self.inventoryPageIndex


# uidragonsoul.py:624 DragonSoulWindow.__SendMoveItemPacket
func __SendMoveItemPacket(srcSlotWindow: int, srcSlotPos: int, dstSlotWindow: int, dstSlotPos: int, srcItemCount: int) -> void:
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_ITEM_FAILURE_PRIVATE_SHOP")))
		return
	net.SendItemMovePacket(srcSlotWindow, srcSlotPos, dstSlotWindow, dstSlotPos, srcItemCount)


# uidragonsoul.py:632 DragonSoulWindow.OverOutEquipItem
func OverOutEquipItem() -> void:
	self.OverOutItem()


# uidragonsoul.py:635 DragonSoulWindow.OverInEquipItem
func OverInEquipItem(overSlotPos: int) -> void:
	var globalPos: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.INVENTORY, overSlotPos)
	self.wndItem.SetUsableItem(false)
	self.ShowToolTip(player.INVENTORY, globalPos)


# uidragonsoul.py:640 DragonSoulWindow.UseEquipItemSlot
func UseEquipItemSlot(localSlotIndex: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS():
		return
	var slotIndex: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.INVENTORY, localSlotIndex)
	self.__UseEquipItem(slotIndex)
	mouseModule.mouseController.DeattachObject()
	self.OverOutEquipItem()


# uidragonsoul.py:650 DragonSoulWindow.__UseEquipItem
func __UseEquipItem(slotIndex: int) -> void:
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("USE_ITEM_FAILURE_PRIVATE_SHOP")))
		return
	self.__OpenQuestionDialog(false, [player.INVENTORY, slotIndex], [1, 1])


# uidragonsoul.py:659 DragonSoulWindow.SetDragonSoulChangeAttrWindow
func SetDragonSoulChangeAttrWindow(wnd) -> void:
	self.wndDragonSoulChangeAttr = weakref(wnd) if wnd != null else null


# uidragonsoul.py:663 DragonSoulWindow.SetInventoryWindows
func SetInventoryWindows(inv) -> void:
	self.wndInventory = inv


# uidragonsoul.py:667 DragonSoulWindow.SelectEquipItemSlot
func SelectEquipItemSlot(localSlotIndex: int) -> void:
	var curCursorNum = app.GetCursor()
	if app.SELL == curCursorNum:
		return
	elif app.BUY == curCursorNum:
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("SHOP_BUY_INFO")))
		return

	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	var itemSlotIndex: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.INVENTORY, localSlotIndex)

	if mouseModule.mouseController.isAttached():
		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		if player.SLOT_TYPE_INVENTORY == attachedSlotType and itemSlotIndex == attachedSlotPos:
			mouseModule.mouseController.DeattachObject()
			return

		var attachedItemVID = mouseModule.mouseController.GetAttachedItemIndex()
		var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
		if player.SLOT_TYPE_INVENTORY == attachedSlotType:
			var ITEM_USE: int = 3
			var ITEM_EXTRACT: int = 31
			item.SelectItem(attachedItemVID)
			var iType = item.GetItemType()
			var iSubType = item.GetItemSubType()
			if iType == ITEM_EXTRACT or (iType == ITEM_USE and iSubType in [item.USE_TIME_CHARGE_PER, item.USE_TIME_CHARGE_FIX]):
				net.SendItemUseToItemPacket(attachedInvenType, attachedSlotPos, player.INVENTORY, itemSlotIndex)

		mouseModule.mouseController.DeattachObject()
	else:
		var selectedItemVNum = player.GetItemIndex(player.INVENTORY, itemSlotIndex)
		var itemCount = player.GetItemCount(player.INVENTORY, itemSlotIndex)
		mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_INVENTORY, itemSlotIndex, selectedItemVNum, itemCount)
		self.wndItem.SetUseMode(false)
		snd.PlaySound("sound/ui/pick.wav")


# uidragonsoul.py:711 DragonSoulWindow.SelectEmptyEquipSlot
func SelectEmptyEquipSlot(selectedSlot: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	var selectedSlotPos: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.INVENTORY, selectedSlot)

	if mouseModule.mouseController.isAttached():
		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedItemIndex = mouseModule.mouseController.GetAttachedItemIndex()

		if player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == attachedSlotType:
			if 0 == player.GetItemMetinSocket(player.DRAGON_SOUL_INVENTORY, attachedSlotPos, 0):
				self.wndPopupDialog.SetText(str(localeInfo.Get("DRAGON_SOUL_EXPIRED")))
				self.wndPopupDialog.Open()
				return

			item.SelectItem(attachedItemIndex)
			var subType = item.GetItemSubType()
			if subType != (selectedSlot - player.DRAGON_SOUL_EQUIPMENT_SLOT_START):
				self.wndPopupDialog.SetText(str(localeInfo.Get("DRAGON_SOUL_UNMATCHED_SLOT")))
				self.wndPopupDialog.Open()
			else:
				self.__OpenQuestionDialog(true, [player.DRAGON_SOUL_INVENTORY, attachedSlotPos], [player.INVENTORY, selectedSlotPos])

		mouseModule.mouseController.DeattachObject()


# uidragonsoul.py:743 DragonSoulWindow.__OpenQuestionDialog
func __OpenQuestionDialog(isEquip: bool, srcPos: Array, dstPos: Array) -> void:
	self.srcItemPos = srcPos
	self.dstItemPos = dstPos

	self.dlgQuestion.SetAcceptEvent(self.__Accept)
	self.dlgQuestion.SetCancelEvent(self.__Cancel)

	if isEquip:
		self.dlgQuestion.SetText1(str(localeInfo.Get("DRAGON_SOUL_EQUIP_WARNING1")))
		self.dlgQuestion.SetText2(str(localeInfo.Get("DRAGON_SOUL_EQUIP_WARNING2")))
	else:
		self.dlgQuestion.SetText1(str(localeInfo.Get("DRAGON_SOUL_UNEQUIP_WARNING1")))
		self.dlgQuestion.SetText2(str(localeInfo.Get("DRAGON_SOUL_UNEQUIP_WARNING2")))

	self.dlgQuestion.Open()


# uidragonsoul.py:759 DragonSoulWindow.__Accept
func __Accept() -> void:
	if self.dstItemPos == [-1, -1]:
		net.SendItemUsePacket(self.srcItemPos[0], self.srcItemPos[1])
	else:
		self.__SendMoveItemPacket(self.srcItemPos[0], self.srcItemPos[1], self.dstItemPos[0], self.dstItemPos[1], 0)
	self.dlgQuestion.Close()


# uidragonsoul.py:766 DragonSoulWindow.__Cancel
func __Cancel() -> void:
	self.srcItemPos = [0, 0]
	self.dstItemPos = [0, 0]
	self.dlgQuestion.Close()


# uidragonsoul.py:773 DragonSoulWindow.SetDSKindIndex
func SetDSKindIndex(kindIndex: int) -> void:
	if self.DSKindIndex != kindIndex:
		self.__HighlightSlot_ClearCurrentPage()

	self.DSKindIndex = kindIndex

	for tabKey in self.tabButtonDict:
		if kindIndex != tabKey:
			self.tabButtonDict[tabKey].SetUp()

	for tabValue in self.tabDict.values():
		tabValue.Hide()

	self.tabDict[kindIndex].Show()
	var titles: Array = _get_kind_tap_titles()
	if kindIndex >= 0 and kindIndex < titles.size():
		self.tabText.SetText(titles[kindIndex])

	self.RefreshBagSlotWindow()


# uidragonsoul.py:791 DragonSoulWindow.SetDeckPage
func SetDeckPage(page: int) -> void:
	if page == self.deckPageIndex:
		return

	if self.isActivated:
		self.DeactivateDragonSoul()
		net.SendChatPacket("/dragon_soul deactivate")
	self.deckPageIndex = page
	self.deckTab[page].Down()
	self.deckTab[(page + 1) % 2].SetUp()

	self.RefreshEquipSlotWindow()


# uidragonsoul.py:805 DragonSoulWindow.ActivateDragonSoulByExtern
func ActivateDragonSoulByExtern(deck: int) -> void:
	self.ActivateEquipSlotWindow(deck)
	self.isActivated = true
	self.activateButton.Down()
	self.deckPageIndex = deck
	self.deckTab[deck].Down()
	self.deckTab[(deck + 1) % 2].SetUp()
	self.RefreshEquipSlotWindow()


# uidragonsoul.py:814 DragonSoulWindow.DeactivateDragonSoul
func DeactivateDragonSoul() -> void:
	self.DeactivateEquipSlotWindow()
	self.isActivated = false
	self.activateButton.SetUp()


# uidragonsoul.py:819 DragonSoulWindow.ActivateButtonClick
func ActivateButtonClick() -> void:
	self.isActivated = not self.isActivated
	if self.isActivated:
		if self.__CanActivateDeck():
			net.SendChatPacket("/dragon_soul activate " + str(self.deckPageIndex))
		else:
			self.isActivated = false
			self.activateButton.SetUp()
	else:
		net.SendChatPacket("/dragon_soul deactivate")


# uidragonsoul.py:830 DragonSoulWindow.__CanActivateDeck
func __CanActivateDeck() -> bool:
	var canActiveNum: int = 0
	for i in range(6):
		var slotNumber: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.INVENTORY, player.DRAGON_SOUL_EQUIPMENT_SLOT_START + i)
		var itemVnum = player.GetItemIndex(slotNumber)

		if itemVnum != 0:
			item.SelectItem(itemVnum)
			var isNoLimit: bool = true
			for j in range(item.LIMIT_MAX_NUM):
				var lim = item.GetLimit(j)
				var limitType = lim[0]
				if item.LIMIT_TIMER_BASED_ON_WEAR == limitType:
					isNoLimit = false
					var remain_time = player.GetItemMetinSocket(player.INVENTORY, slotNumber, 0)
					if 0 != remain_time:
						canActiveNum += 1
						break
			if isNoLimit:
				canActiveNum += 1

	return canActiveNum > 0


# uidragonsoul.py:860 DragonSoulWindow.__HighlightSlot_ClearCurrentPage
func __HighlightSlot_ClearCurrentPage() -> void:
	for i in range(self.wndItem.GetSlotCount()):
		var slotNumber: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.DRAGON_SOUL_INVENTORY, i)
		var idx: int = self.listHighlightedSlot.find(slotNumber)
		if idx != -1:
			self.wndItem.DeactivateSlot(i)
			self.listHighlightedSlot.remove_at(idx)


# uidragonsoul.py:867 DragonSoulWindow.__HighlightSlot_RefreshCurrentPage
func __HighlightSlot_RefreshCurrentPage() -> void:
	for i in range(self.wndItem.GetSlotCount()):
		var slotNumber: int = self.__InventoryLocalSlotPosToGlobalSlotPos(player.DRAGON_SOUL_INVENTORY, i)
		if slotNumber in self.listHighlightedSlot:
			self.wndItem.ActivateSlot(i)


# uidragonsoul.py:873 DragonSoulWindow.HighlightSlot
func HighlightSlot(slot: int) -> void:
	if not (slot in self.listHighlightedSlot):
		self.listHighlightedSlot.append(slot)


# uidragonsoul.py:878 DragonSoulWindow.SetDragonSoulRefineWindow
func SetDragonSoulRefineWindow(wnd) -> void:
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		self.wndDragonSoulRefine = weakref(wnd) if wnd != null else null
