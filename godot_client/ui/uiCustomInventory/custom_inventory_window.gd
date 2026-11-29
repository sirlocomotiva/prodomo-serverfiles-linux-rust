# Port of `client/root/uicustominventory.py` class `CustomInventoryWindow` (line 51).
extends "res://ui/ui/script_window.gd"

const USE_TYPE_TUPLE = [ # uicustominventory.py:52
	"USE_CLEAN_SOCKET",
	"USE_ADD_ATTRIBUTE",
	"USE_ADD_ATTRIBUTE2",
	"USE_ADD_ACCESSORY_SOCKET",
	"USE_PUT_INTO_ACCESSORY_SOCKET",
	"USE_PUT_INTO_BELT_SOCKET",
	"USE_PUT_INTO_RING_SOCKET",
	"USE_BIND",
	"USE_UNBIND",
	"USE_ADD_ATTRIBUTE_COSTUME",
]

const WINDOW_NAMES = { # uicustominventory.py:65
	0: "Books",
	1: "Stones",
	2: "Materials",
	3: "Chests",
	4: "Special Items",
	5: "Costumes",
	6: "Safebox",
	7: "ItemShop",
}

var questionDialog = null
var _questionCount = 0
var _questionSourcePos = -1
var _questionTargetPos = -1
var _questionSlotIndex = -1
var tooltipItem = null
var dlgSplitItems = null
var wndInterface = null
var affectShower = null
var wndSashCombine = null
var wndSashAbsorption = null
var sellingSlotNumber = -1
var sellingSlotitemIndex = 0
var sellingSlotitemCount = 0
var isLoaded = 0
var infoTooltip = null
var gridDict = null
var inventoryTab = []
var inventoryPageIndex = []
var btnCategory = []
var categoryPageIndex = 0
var categoryIndex = 0
var wndItem = null
var boardCategory = null
var listHighlightedSashSlot = []
var listCantMouseSlot = []


# uicustominventory.py:88 CustomInventoryWindow.__init__
func _init():
	super._init()
	self.infoTooltip = uiToolTip.ToolTip.new()
	if self.infoTooltip:
		self.infoTooltip.ClearToolTip()

	self.gridDict = null
	self.__LoadWindow()


# uicustominventory.py:99 CustomInventoryWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uicustominventory.py:102 CustomInventoryWindow.Show
func Show():
	self.__LoadWindow()
	super.Show()


# uicustominventory.py:106 CustomInventoryWindow.BindInterfaceClass
func BindInterfaceClass(p_interface):
	self.wndInterface = p_interface


# uicustominventory.py:109 CustomInventoryWindow.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return

	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/CustomInventoryWindow.py")

	self.GetChild("TitleBar").SetCloseEvent(Callable(self, "Close"))
	self.GetChild("SetItemsStorage").SetEvent(Callable(self, "SetItems"))

	var slot_wnd = self.GetChild("ItemSlot")

	self.inventoryTab = []
	self.inventoryTab.append(self.GetChild("Inventory_Page_01"))
	self.inventoryTab.append(self.GetChild("Inventory_Page_02"))
	self.inventoryTab.append(self.GetChild("Inventory_Page_03"))
	self.inventoryTab.append(self.GetChild("Inventory_Page_04"))

	## Item
	slot_wnd.SetSelectEmptySlotEvent(Callable(self, "SelectEmptySlot"))
	slot_wnd.SetSelectItemSlotEvent(Callable(self, "SelectItemSlot"))
	slot_wnd.SetUnselectItemSlotEvent(Callable(self, "UseItemSlot"))
	slot_wnd.SetUseSlotEvent(Callable(self, "UseItemSlot"))
	slot_wnd.SetOverInItemEvent(Callable(self, "OverInItem"))
	slot_wnd.SetOverOutItemEvent(Callable(self, "OverOutItem"))

	self.inventoryTab[0].SetEvent(Callable(self, "SetInventoryPage").bind(0))
	self.inventoryTab[1].SetEvent(Callable(self, "SetInventoryPage").bind(1))
	self.inventoryTab[2].SetEvent(Callable(self, "SetInventoryPage").bind(2))
	self.inventoryTab[3].SetEvent(Callable(self, "SetInventoryPage").bind(3))
	self.inventoryTab[0].Down()
	self.inventoryPageIndex = []
	self.inventoryPageIndex.resize(item.CUSTOM_INVENTORY_CATEGORY_NUM)
	self.inventoryPageIndex.fill(0)

	self.btnCategory = []
	var categoryVnumList = [55012, 28000, 31007, 50129, 71027, 85001, 71009, 80016]
	for i in range(categoryVnumList.size()):
		var tempCategory = uiCustomInventory.CategoryButton.new(categoryVnumList[i])
		tempCategory.SetParent(self)
		if i < 4:
			tempCategory.SetPosition(10 + (i * 42), 352)
		else:
			tempCategory.SetPosition(10 + ((i - 4) * 42), 387)
		tempCategory.SetUpVisual("d:/ymir work/ui/game/custom_inventory/custom_inventory_normal.tga")
		tempCategory.SetOverVisual("d:/ymir work/ui/game/custom_inventory/custom_inventory_over.tga")
		tempCategory.SetDownVisual("d:/ymir work/ui/game/custom_inventory/custom_inventory_down.tga")
		tempCategory.Show()

		self.btnCategory.append(tempCategory)

	for i in range(8):
		self.btnCategory[i].SetEvent(Callable(self, "SelectCategory").bind(i))

	self.btnCategory[0].Down()

	for x in range(8):
		self.btnCategory[x].SetShowToolTipEvent(Callable(self, "OverInToolTip"), x)
		self.btnCategory[x].SetHideToolTipEvent(Callable(self, "OverOutToolTip"))

	self.categoryPageIndex = 0
	self.wndItem = slot_wnd

	if app.ENABLE_SASH_SYSTEM:
		self.listHighlightedSashSlot = []

	if app.WJ_ENABLE_TRADABLE_ICON:
		self.listCantMouseSlot = []

	self.categoryIndex = 0
	self.SelectCategory(4)
	self.SetInventoryPage(0)
	self.RefreshItemSlot()


# uicustominventory.py:209 CustomInventoryWindow.Destroy
func Destroy():
	self.ClearDictionary()

	self.tooltipItem = null
	self.wndItem = 0

	self.questionDialog = null
	self.wndInterface = null
	self.boardCategory = null
	self.affectShower = null

	if app.ENABLE_SASH_SYSTEM:
		self.wndSashCombine = null
		self.wndSashAbsorption = null
		self.listHighlightedSashSlot = []

	if app.WJ_ENABLE_TRADABLE_ICON:
		self.listCantMouseSlot = []

	if self.inventoryTab:
		self.inventoryTab.clear()

	if self.btnCategory:
		self.btnCategory.clear()


# uicustominventory.py:249 CustomInventoryWindow.Hide
func Hide():
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS():
		self.OnCloseQuestionDialog()
		return

	if self.tooltipItem:
		self.tooltipItem.HideToolTip()

	wndMgr.Hide(self.hWnd)


# uicustominventory.py:262 CustomInventoryWindow.Close
func Close():
	self.Hide()


# uicustominventory.py:274 CustomInventoryWindow.SelectCategory
func SelectCategory(catIndex):
	if catIndex == 6:
		self.RequestOpenSafebox()
		self.btnCategory[catIndex].SetUp()
		return

	if catIndex == 7:
		self.RequestOpenMall()
		self.btnCategory[catIndex].SetUp()
		return

	self.btnCategory[self.categoryPageIndex].SetUp()
	self.categoryPageIndex = catIndex
	self.btnCategory[self.categoryPageIndex].Down()

	self.categoryIndex = catIndex

	self.RefreshInventoryPage()
	self.RefreshItemSlot()
	self.GetChild("TitleName").SetText(WINDOW_NAMES[self.categoryIndex])


# uicustominventory.py:295 CustomInventoryWindow.RefreshInventoryPage
func RefreshInventoryPage():
	for page in self.inventoryTab:
		page.SetUp()

	self.SetInventoryPage(self.inventoryPageIndex[self.categoryIndex])


# uicustominventory.py:301 CustomInventoryWindow.SetInventoryPage
func SetInventoryPage(page):
	self.inventoryTab[self.inventoryPageIndex[self.categoryIndex]].SetUp()
	self.inventoryPageIndex[self.categoryIndex] = page
	self.inventoryTab[self.inventoryPageIndex[self.categoryIndex]].Down()

	self.RefreshItemSlot()


# uicustominventory.py:308 CustomInventoryWindow.RequestOpenSafebox
func RequestOpenSafebox():
	net.SendChatPacket("/click_safebox")


# uicustominventory.py:311 CustomInventoryWindow.RequestOpenMall
func RequestOpenMall():
	net.SendChatPacket("/click_mall")


# uicustominventory.py:314 CustomInventoryWindow.SetItems
func SetItems():
	net.SendChatPacket("/click_sort_special_storage %d" % int(self.categoryPageIndex))


# uicustominventory.py:317 CustomInventoryWindow.OverInToolTip
func OverInToolTip(arg):
	if self.infoTooltip == null:
		return
	var pos = self.GetGlobalPosition()
	var x = pos[0]
	var y = pos[1]
	self.infoTooltip.ClearToolTip()
	self.infoTooltip.SetThinBoardSize(205)
	self.infoTooltip.AppendTextLine(str(localeInfo.Get("SPECIAL_TOOLTIP_CUSTOM_INVENTORY_%d" % arg)))
	self.infoTooltip.SetToolTipPosition(x + (self.GetWidth() / 2), y + self.GetHeight() + self.infoTooltip.GetHeight() - 10)
	self.infoTooltip.Show()


# uicustominventory.py:338 CustomInventoryWindow.OverOutToolTip
func OverOutToolTip():
	if self.infoTooltip:
		self.infoTooltip.Hide()


# uicustominventory.py:341 CustomInventoryWindow.OnRunMouseWheel
func OnRunMouseWheel(nLen):
	if nLen > 0:
		if self.inventoryPageIndex[self.categoryIndex] > 0:
			self.SetInventoryPage(self.inventoryPageIndex[self.categoryIndex] - 1)
	else:
		if self.inventoryPageIndex[self.categoryIndex] < 3:
			self.SetInventoryPage(self.inventoryPageIndex[self.categoryIndex] + 1)


# uicustominventory.py:349 CustomInventoryWindow.OnPickItem
func OnPickItem(_count):
	pass


# uicustominventory.py:377 CustomInventoryWindow.__InventoryLocalSlotPosToGlobalSlotPos
func __InventoryLocalSlotPosToGlobalSlotPos(local_pos):
	return item.CUSTOM_INVENTORY_SLOT_START + (self.categoryIndex * item.CUSTOM_INVENTORY_MAX_NUM) + (self.inventoryPageIndex[self.categoryIndex] * item.CUSTOM_INVENTORY_PAGE_SIZE + local_pos)


# uicustominventory.py:380 CustomInventoryWindow.__InventoryGlobalSlotPosToLocalSlotPos
func __InventoryGlobalSlotPosToLocalSlotPos(globalPos):
	return (globalPos - self.inventoryPageIndex[self.categoryIndex] * item.CUSTOM_INVENTORY_PAGE_SIZE) - (self.categoryIndex * item.CUSTOM_INVENTORY_MAX_NUM) - item.CUSTOM_INVENTORY_SLOT_START


# uicustominventory.py:383 CustomInventoryWindow.GetInventoryPageIndex
func GetInventoryPageIndex():
	return self.inventoryPageIndex[self.categoryIndex]


# uicustominventory.py:386 CustomInventoryWindow.SetItemToolTip
func SetItemToolTip(p_tooltipItem):
	self.tooltipItem = p_tooltipItem


# uicustominventory.py:389 CustomInventoryWindow.__SellItem
func __SellItem(itemSlotPos):
	if not player.IsEquipmentSlot(itemSlotPos):
		var itemIndex = player.GetItemIndex(itemSlotPos)
		var itemCount = player.GetItemCount(itemSlotPos)

		self.sellingSlotNumber = itemSlotPos
		self.sellingSlotitemIndex = itemIndex
		self.sellingSlotitemCount = itemCount

		item.SelectItem(itemIndex)
		# Defect (latent): `player.GetItemPrice` is undefined in Reference client (client/root/uicustominventory.py:400).
		var itemPrice = item.GetIBuyItemPrice()
		var itemName = item.GetItemName()

		self.questionDialog = uiCommon.QuestionDialog.new()
		self.questionDialog.SetText(localeInfo.DO_YOU_SELL_ITEM(itemName, itemCount, itemPrice))
		self.questionDialog.SetAcceptEvent(Callable(self, "SellItem"))
		self.questionDialog.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
		self.questionDialog.Open()
		self._questionCount = itemCount

		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)


# uicustominventory.py:412 CustomInventoryWindow.SellItem
func SellItem():
	if self.sellingSlotitemIndex == player.GetItemIndex(self.sellingSlotNumber):
		if self.sellingSlotitemCount == player.GetItemCount(self.sellingSlotNumber):
			net.SendShopSellPacketNew(self.sellingSlotNumber, self._questionCount)
			snd.PlaySound("sound/ui/money.wav")

	self.OnCloseQuestionDialog()


# uicustominventory.py:420 CustomInventoryWindow.OnCloseQuestionDialog
func OnCloseQuestionDialog():
	if not self.questionDialog:
		return

	self.questionDialog.Close()
	self.questionDialog = null
	constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(0)


# uicustominventory.py:428 CustomInventoryWindow.SelectEmptySlot
func SelectEmptySlot(selectedSlotPos):
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	selectedSlotPos = self.__InventoryLocalSlotPosToGlobalSlotPos(selectedSlotPos)

	if mouseModule.mouseController.isAttached():
		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedItemCount = mouseModule.mouseController.GetAttachedItemCount()
		var attachedItemIndex = mouseModule.mouseController.GetAttachedItemIndex()

		if player.SLOT_TYPE_INVENTORY == attachedSlotType:
			self.__SendMoveItemPacket(attachedSlotPos, selectedSlotPos, attachedItemCount)

			if item.IsRefineScroll(attachedItemIndex):
				self.wndItem.SetUseMode(false)

		elif player.SLOT_TYPE_PRIVATE_SHOP == attachedSlotType:
			mouseModule.mouseController.RunCallBack("INVENTORY")

		elif player.SLOT_TYPE_SHOP == attachedSlotType:
			net.SendShopBuyPacket(attachedSlotPos)

		elif player.SLOT_TYPE_SAFEBOX == attachedSlotType:
			net.SendSafeboxCheckoutPacket(attachedSlotPos, selectedSlotPos)

		elif player.SLOT_TYPE_MALL == attachedSlotType:
			net.SendMallCheckoutPacket(attachedSlotPos, selectedSlotPos)

		elif false:
			# Defect (latent): `player.SLOT_TYPE_MYSHOP` is undefined in Reference client (client/root/uicustominventory.py:461).
			mouseModule.mouseController.RunCallBack("INVENTORY", player.SLOT_TYPE_INVENTORY, selectedSlotPos)

		mouseModule.mouseController.DeattachObject()


# uicustominventory.py:466 CustomInventoryWindow.UnlockSlot
func UnlockSlot(itemSlotIndex):
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	itemSlotIndex = self.__InventoryLocalSlotPosToGlobalSlotPos(itemSlotIndex)

	if not mouseModule.mouseController.isAttached():
		if self.wndInterface:
			if self.wndInterface.dlgShop:
				if self.wndInterface.dlgShop.IsSellModeEnabled():
					if self.wndInterface.dlgShop.IsItemInSellList(itemSlotIndex, player.INVENTORY):
						self.wndInterface.dlgShop.RemoveItemFromSellList(itemSlotIndex, player.INVENTORY)


# uicustominventory.py:479 CustomInventoryWindow.SelectItemSlot
func SelectItemSlot(itemSlotIndex):
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	itemSlotIndex = self.__InventoryLocalSlotPosToGlobalSlotPos(itemSlotIndex)
	var is_attached = mouseModule.mouseController.isAttached()

	if is_attached:
		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedItemVID = mouseModule.mouseController.GetAttachedItemIndex()
		if player.SLOT_TYPE_INVENTORY == attachedSlotType:
			self.__DropSrcItemToDestItemInInventory(attachedItemVID, attachedSlotPos, itemSlotIndex)

		mouseModule.mouseController.DeattachObject()
	else:
		var curCursorNum = app.GetCursor()

		if app.SELL == curCursorNum:
			self.__SellItem(itemSlotIndex)

		elif app.BUY == curCursorNum:
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("SHOP_BUY_INFO")))

		elif app.IsPressed(app.DIK_LALT):
			var link = player.GetItemLink(player.SLOT_TYPE_INVENTORY, itemSlotIndex)
			ime.PasteString(link)

		elif app.IsPressed(app.DIK_LCONTROL):
			var itemIndex = player.GetItemIndex(itemSlotIndex)

			if self.wndInterface:
				if self.wndInterface.wndSafebox and self.wndInterface.wndSafebox.IsShow():
					net.SendSafeboxCheckinPacket(player.INVENTORY, itemSlotIndex, -1)
					return

				if self.wndInterface.dlgExchange and self.wndInterface.dlgExchange.IsShow():
					net.SendExchangeItemAddPacket(player.INVENTORY, itemSlotIndex, -1)
					return

				if self.wndInterface.wndInventory and self.wndInterface.wndInventory.IsShow():
					self.__SendMoveItemPacket(itemSlotIndex, -1, player.GetItemCount(itemSlotIndex))
					return
			else:
				if item.CanAddToQuickSlotItem(itemIndex):
					player.RequestAddToEmptyLocalQuickSlot(player.SLOT_TYPE_INVENTORY, itemSlotIndex)
				else:
					chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("QUICKSLOT_REGISTER_DISABLE_ITEM")))
		else:
			var selectedItemVNum = player.GetItemIndex(itemSlotIndex)
			var itemCount = player.GetItemCount(itemSlotIndex)

			mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_INVENTORY, itemSlotIndex, selectedItemVNum, itemCount)

			if self.__IsUsableItemToItem(selectedItemVNum, itemSlotIndex):
				self.wndItem.SetUseMode(true)
			else:
				self.wndItem.SetUseMode(false)

			snd.PlaySound("sound/ui/pick.wav")


# uicustominventory.py:553 CustomInventoryWindow.__DropSrcItemToDestItemInInventory
func __DropSrcItemToDestItemInInventory(srcItemVID, srcItemSlotPos, dstItemSlotPos):
	if srcItemSlotPos == dstItemSlotPos:
		return

	if srcItemVID == 27989 or srcItemVID == 76006:
		if player.GetItemIndex(dstItemSlotPos) == srcItemVID:
			self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)
			return

	if srcItemVID == player.GetItemIndex(dstItemSlotPos):
		self.__SendMoveItemPacket(srcItemSlotPos, dstItemSlotPos, 0)

	elif item.IsRefineScroll(srcItemVID):
		self.RefineItem(srcItemSlotPos, dstItemSlotPos)
		self.wndItem.SetUseMode(false)

	elif item.IsDetachScroll(srcItemVID):
		self.DetachMetinFromItem(srcItemSlotPos, dstItemSlotPos)

	elif item.IsKey(srcItemVID):
		self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)

	elif (player.GetItemFlags(srcItemSlotPos) & uiCustomInventory.ITEM_FLAG_APPLICABLE) == uiCustomInventory.ITEM_FLAG_APPLICABLE:
		self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)

	elif item.GetUseType(srcItemVID) in USE_TYPE_TUPLE:
		self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)

	else:
		if player.IsEquipmentSlot(dstItemSlotPos):
			if item.IsEquipmentVID(srcItemVID):
				self.__UseItem(srcItemSlotPos)
		else:
			self.__SendMoveItemPacket(srcItemSlotPos, dstItemSlotPos, 0)


# uicustominventory.py:589 CustomInventoryWindow.RefineItem
func RefineItem(scrollSlotPos, targetSlotPos):
	var scrollIndex = player.GetItemIndex(scrollSlotPos)

	if player.REFINE_OK != player.CanRefine(scrollIndex, targetSlotPos):
		return

	self.__SendUseItemToItemPacket(scrollSlotPos, targetSlotPos)


# uicustominventory.py:598 CustomInventoryWindow.OverOutItem
func OverOutItem():
	self.wndItem.SetUsableItem(false)
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()


# uicustominventory.py:603 CustomInventoryWindow.OverInItem
func OverInItem(overSlotPos):
	var overInvenSlotPos = self.__InventoryLocalSlotPosToGlobalSlotPos(overSlotPos)
	self.wndItem.SetUsableItem(false)

	if mouseModule.mouseController.isAttached():
		var attachedItemType = mouseModule.mouseController.GetAttachedType()
		if player.SLOT_TYPE_INVENTORY == attachedItemType:
			var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			var attachedItemVNum = mouseModule.mouseController.GetAttachedItemIndex()

			if self.__CanUseSrcItemToDstItem(attachedItemVNum, attachedSlotPos, overInvenSlotPos):
				self.wndItem.SetUsableItem(true)
				self.ShowToolTip(overInvenSlotPos)
				return

	self.ShowToolTip(overInvenSlotPos)


# uicustominventory.py:622 CustomInventoryWindow.__IsUsableItemToItem
func __IsUsableItemToItem(srcItemVNum, srcSlotPos):
	if item.IsRefineScroll(srcItemVNum):
		return true
	elif item.IsKey(srcItemVNum):
		return true
	elif (player.GetItemFlags(srcSlotPos) & uiCustomInventory.ITEM_FLAG_APPLICABLE) == uiCustomInventory.ITEM_FLAG_APPLICABLE:
		return true
	else:
		if item.GetUseType(srcItemVNum) in USE_TYPE_TUPLE:
			return true

	return false


# uicustominventory.py:635 CustomInventoryWindow.__CanUseSrcItemToDstItem
func __CanUseSrcItemToDstItem(srcItemVnum, srcSlotPos, dstSlotPos):
	item.SelectItem(srcItemVnum)

	if srcSlotPos == dstSlotPos:
		return false

	if item.IsRefineScroll(srcItemVnum):
		if player.REFINE_OK == player.CanRefine(srcItemVnum, dstSlotPos):
			return true

	elif item.IsKey(srcItemVnum):
		if player.CanUnlock(srcItemVnum, dstSlotPos):
			return true

	elif (player.GetItemFlags(srcSlotPos) & uiCustomInventory.ITEM_FLAG_APPLICABLE) == uiCustomInventory.ITEM_FLAG_APPLICABLE:
		return true

	return false


# uicustominventory.py:654 CustomInventoryWindow.DetachMetinFromItem
func DetachMetinFromItem(scrollSlotPos, targetSlotPos):
	var scrollIndex = player.GetItemIndex(scrollSlotPos)

	if not player.CanDetach(scrollIndex, targetSlotPos):
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("REFINE_FAILURE_METIN_INSEPARABLE_ITEM")))
		return

	self.questionDialog = uiCommon.QuestionDialog.new()
	self.questionDialog.SetText(str(localeInfo.Get("REFINE_DO_YOU_SEPARATE_METIN")))
	self.questionDialog.SetAcceptEvent(Callable(self, "OnDetachMetinFromItem"))
	self.questionDialog.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
	self.questionDialog.AutoResize()
	self.questionDialog.Open()
	self._questionSourcePos = scrollSlotPos
	self._questionTargetPos = targetSlotPos


# uicustominventory.py:694 CustomInventoryWindow.OnDetachMetinFromItem
func OnDetachMetinFromItem():
	if null == self.questionDialog:
		return

	self.__SendUseItemToItemPacket(self._questionSourcePos, self._questionTargetPos)
	self.OnCloseQuestionDialog()


# uicustominventory.py:701 CustomInventoryWindow.__SendUseItemToItemPacket
func __SendUseItemToItemPacket(srcSlotPos, dstSlotPos):
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("USE_ITEM_FAILURE_PRIVATE_SHOP")))
		return

	net.SendItemUseToItemPacket(srcSlotPos, dstSlotPos)


# uicustominventory.py:708 CustomInventoryWindow.ShowToolTip
func ShowToolTip(slotIndex):
	if self.tooltipItem:
		self.tooltipItem.SetInventoryItem(slotIndex)


# uicustominventory.py:712 CustomInventoryWindow.OnTop
func OnTop():
	if self.tooltipItem:
		self.tooltipItem.SetTop()


# uicustominventory.py:716 CustomInventoryWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uicustominventory.py:720 CustomInventoryWindow.UseItemSlot
func UseItemSlot(slotIndex):
	var curCursorNum = app.GetCursor()
	if app.SELL == curCursorNum:
		return

	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS():
		return

	slotIndex = self.__InventoryLocalSlotPosToGlobalSlotPos(slotIndex)

	if app.ENABLE_SASH_SYSTEM:
		if self.isShowSashWindow():
			sash.Add(player.SLOT_TYPE_INVENTORY, slotIndex, item.CUSTOM_INVENTORY_SLOT_END)
			return

	self.__UseItem(slotIndex)
	mouseModule.mouseController.DeattachObject()

	self.OverOutItem()


# uicustominventory.py:772 CustomInventoryWindow.__UseItem
func __UseItem(slotIndex):
	var ItemVnum = player.GetItemIndex(slotIndex)
	item.SelectItem(ItemVnum)

	if item.IsFlag(item.ITEM_FLAG_CONFIRM_WHEN_USE):
		self.questionDialog = uiCommon.QuestionDialog.new()
		self.questionDialog.SetText(str(localeInfo.Get("INVENTORY_REALLY_USE_ITEM")))
		self.questionDialog.SetAcceptEvent(Callable(self, "__UseItemQuestionDialog_OnAccept"))
		self.questionDialog.SetCancelEvent(Callable(self, "__UseItemQuestionDialog_OnCancel"))
		self._questionSlotIndex = slotIndex
		self.questionDialog.Open()
		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)
	else:
		self.__SendUseItemPacket(slotIndex)


# uicustominventory.py:813 CustomInventoryWindow.SetSashWindow (app.ENABLE_SASH_SYSTEM)
func SetSashWindow(p_wndSashCombine, p_wndSashAbsorption):
	self.wndSashCombine = p_wndSashCombine
	self.wndSashAbsorption = p_wndSashAbsorption


# uicustominventory.py:817 CustomInventoryWindow.isShowSashWindow (app.ENABLE_SASH_SYSTEM)
func isShowSashWindow():
	if self.wndSashCombine:
		if self.wndSashCombine.IsShow():
			return 1

	if self.wndSashAbsorption:
		if self.wndSashAbsorption.IsShow():
			return 1

	return 0


# uicustominventory.py:828 CustomInventoryWindow.IsDlgQuestionShow
func IsDlgQuestionShow():
	# Defect: reference checks self.dlgQuestion instead of self.questionDialog.
	if self.questionDialog and self.questionDialog.IsShow():
		return true
	else:
		return false


# uicustominventory.py:834 CustomInventoryWindow.__UseItemQuestionDialog_OnCancel
func __UseItemQuestionDialog_OnCancel():
	self.OnCloseQuestionDialog()


# uicustominventory.py:837 CustomInventoryWindow.__UseItemQuestionDialog_OnAccept
func __UseItemQuestionDialog_OnAccept():
	self.__SendUseItemPacket(self._questionSlotIndex)
	self.OnCloseQuestionDialog()


# uicustominventory.py:848 CustomInventoryWindow.__SendUseItemPacket
func __SendUseItemPacket(slotPos):
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("USE_ITEM_FAILURE_PRIVATE_SHOP")))
		return

	net.SendItemUsePacket(slotPos)


# uicustominventory.py:855 CustomInventoryWindow.__SendMoveItemPacket
func __SendMoveItemPacket(srcSlotPos, dstSlotPos, srcItemCount):
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_ITEM_FAILURE_PRIVATE_SHOP")))
		return

	net.SendItemMovePacket(srcSlotPos, dstSlotPos, srcItemCount)


# uicustominventory.py:876 CustomInventoryWindow.BindAffectShower
func BindAffectShower(p_affectShower):
	self.affectShower = p_affectShower


# uicustominventory.py:898 CustomInventoryWindow.GetCustomInventoryCatIndex
func GetCustomInventoryCatIndex():
	return self.categoryIndex


# uicustominventory.py:901 CustomInventoryWindow.RefreshItemSlot
func RefreshItemSlot():
	if not self.wndItem:
		return

	for i in range(item.CUSTOM_INVENTORY_PAGE_SIZE):
		self.wndItem.EnableSlot(i)
		var slotNumber = self.__InventoryLocalSlotPosToGlobalSlotPos(i)

		var itemCount = player.GetItemCount(player.SLOT_TYPE_INVENTORY, slotNumber)
		var itemVnum = player.GetItemIndex(player.SLOT_TYPE_INVENTORY, slotNumber)

		if 0 == itemCount:
			self.wndItem.ClearSlot(i)
			continue
		elif 1 == itemCount:
			itemCount = 0

		self.wndItem.SetItemSlot(i, itemVnum, itemCount)

		if constInfo.IS_AUTO_POTION(itemVnum):
			var metinSocket = []
			for j in range(player.METIN_SOCKET_MAX_NUM):
				metinSocket.append(player.GetItemMetinSocket(slotNumber, j))
			var isActivated = 0 != metinSocket[0]

			if isActivated:
				self.wndItem.ActivateSlot(i)
				var potionType = 0
				if constInfo.IS_AUTO_POTION_HP(itemVnum):
					potionType = player.AUTO_POTION_TYPE_HP
				elif constInfo.IS_AUTO_POTION_SP(itemVnum):
					potionType = player.AUTO_POTION_TYPE_SP

				var usedAmount = int(metinSocket[1])
				var totalAmount = int(metinSocket[2])
				player.SetAutoPotionInfo(potionType, isActivated, (totalAmount - usedAmount), totalAmount, self.__InventoryLocalSlotPosToGlobalSlotPos(i))
			else:
				self.wndItem.DeactivateSlot(i)

	if app.WJ_ENABLE_TRADABLE_ICON:
		self.MouseSlotEventRefresh()

	self.wndItem.RefreshSlot()


# uicustominventory.py:1032 CustomInventoryWindow.HighlightSlotSashClear (app.ENABLE_SASH_SYSTEM)
func HighlightSlotSashClear():
	for i in range(self.wndItem.GetSlotCount()):
		var slotNumber = self.__InventoryLocalSlotPosToGlobalSlotPos(i)
		if slotNumber in self.listHighlightedSashSlot:
			self.wndItem.DeactivateSlot(i)
			self.listHighlightedSashSlot.erase(slotNumber)


# uicustominventory.py:1039 CustomInventoryWindow.HighlightSlotSash (app.ENABLE_SASH_SYSTEM)
func HighlightSlotSash(slot):
	if not (slot in self.listHighlightedSashSlot):
		self.listHighlightedSashSlot.append(slot)


# uicustominventory.py:1043 CustomInventoryWindow.DelHighlightSlotSash (app.ENABLE_SASH_SYSTEM)
func DelHighlightSlotSash(inventorylocalslot):
	if inventorylocalslot in self.listHighlightedSashSlot:
		var localSlot = self.__InventoryGlobalSlotPosToLocalSlotPos(inventorylocalslot)
		self.wndItem.DeactivateSlot(localSlot)
		self.listHighlightedSashSlot.erase(inventorylocalslot)


# uicustominventory.py:1050 CustomInventoryWindow.MouseSlotEventRefresh (app.WJ_ENABLE_TRADABLE_ICON)
func MouseSlotEventRefresh():
	for i in range(self.wndItem.GetSlotCount()):
		var slotNumber = self.__InventoryLocalSlotPosToGlobalSlotPos(i)
		if slotNumber in self.listCantMouseSlot:
			self.wndItem.SetCantMouseEventSlot(i)


# uicustominventory.py:1056 CustomInventoryWindow.MouseSlotEventClear (app.WJ_ENABLE_TRADABLE_ICON)
func MouseSlotEventClear():
	for i in range(self.wndItem.GetSlotCount()):
		var slotNumber = self.__InventoryLocalSlotPosToGlobalSlotPos(i)
		if slotNumber in self.listCantMouseSlot:
			self.wndItem.SetCanMouseEventSlot(i)
			self.listCantMouseSlot.erase(slotNumber)

	for i in range(item.CUSTOM_INVENTORY_SLOT_START, item.CUSTOM_INVENTORY_SLOT_END):
		if i in self.listCantMouseSlot:
			self.listCantMouseSlot.erase(i)


# uicustominventory.py:1067 CustomInventoryWindow.SetCantMouseSlot (app.WJ_ENABLE_TRADABLE_ICON)
func SetCantMouseSlot(slot):
	if slot > item.CUSTOM_INVENTORY_SLOT_START + (item.CUSTOM_INVENTORY_MAX_NUM * item.CUSTOM_INVENTORY_CATEGORY_NUM):
		return

	if not (slot in self.listCantMouseSlot):
		self.listCantMouseSlot.append(slot)


# uicustominventory.py:1074 CustomInventoryWindow.SetCanMouseSlot (app.WJ_ENABLE_TRADABLE_ICON)
func SetCanMouseSlot(slot):
	if slot > item.CUSTOM_INVENTORY_SLOT_START + (item.CUSTOM_INVENTORY_MAX_NUM * item.CUSTOM_INVENTORY_CATEGORY_NUM):
		return

	if slot in self.listCantMouseSlot:
		self.listCantMouseSlot.erase(slot)
