# Port of `client/root/uiinventory.py` class `InventoryWindow` (line 553).
extends "res://ui/ui/script_window.gd"

const CostumeWindow = preload("res://ui/uiInventory/costume_window.gd")
const BeltInventoryWindow = preload("res://ui/uiInventory/belt_inventory_window.gd")
const SideBarInventoryWindow = preload("res://ui/uiInventory/side_bar_inventory_window.gd")

const USE_TYPE_TUPLE: Array = [
	"USE_CLEAN_SOCKET", "USE_CHANGE_ATTRIBUTE", "USE_ADD_ATTRIBUTE", "USE_ADD_ATTRIBUTE2",
	"USE_ADD_ACCESSORY_SOCKET", "USE_PUT_INTO_ACCESSORY_SOCKET", "USE_PUT_INTO_BELT_SOCKET",
	"USE_PUT_INTO_RING_SOCKET", "USE_CHANGE_COSTUME_ATTR", "USE_RESET_COSTUME_ATTR",
	"USE_CHANGE_ATTRIBUTE2", "USE_ATTR_SET_PET", "USE_ATTR_SET_MOUNT",
]

var questionDialog = null
var tooltipItem = null
var dlgSplitItem = null
var dlgPickMoney = null
var attachMetinDialog = null
var sellingSlotNumber: int = -1
var isLoaded: int = 0
var isOpenedCostumeWindowWhenClosingInventory: int = 0
var isOpenedBeltWindowWhenClosingInventory: int = 0
var interface = null
var wndDragonSoulRefine = null
var wndPrivateShop = null
var wndPrivateShopSearch = null

var wndItem = null
var wndEquip = null
var wndCostume = null
var wndTalisman = null
var wndCostumeWindow = null
var wndBelt = null
var wndSideBar = null
var wndMoney = null
var wndMoneySlot = null
var mallButton = null
var DSSButton = null
var costumeButton = null
var NewOfflineShopButton = null
var inventoryTab: Array = []
var equipmentTab: Array = []
var inventoryPageIndex: int = 0
var equipmentPageIndex: int = 0
var listHighlightedSlot: Array = []
var popupDialog = null
var bindWnds: Array = []
var wndExpandedMoneyBar = null
var wndGem = null
var wndDragonSoulChangeAttr = null
var wndChangeLook = null
var wndSashCombine = null
var wndSashAbsorption = null
# uiinventory.py:617 InventoryWindow.__init__
func _init():
	super._init()
	self.isLoaded = 0
	self.__LoadWindow()

# uiinventory.py:634 InventoryWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uiinventory.py:641 InventoryWindow.Show
func Show():
	self.__LoadWindow()
	super.Show()

	if self.isOpenedCostumeWindowWhenClosingInventory and self.wndCostumeWindow:
		self.wndCostumeWindow.Show()
	if self.wndBelt:
		self.wndBelt.Show(bool(self.isOpenedBeltWindowWhenClosingInventory))
	if self.wndSideBar:
		self.wndSideBar.Show()

# uiinventory.py:659 InventoryWindow.BindInterfaceClass
func BindInterfaceClass(p_interface):
	self.interface = p_interface
	if self.wndSideBar:
		self.wndSideBar.bind_interface(p_interface)

# uiinventory.py:668 InventoryWindow.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	if app.ENABLE_EXTEND_INVEN_SYSTEM:
		pyScrLoader.LoadScriptFile(self, "UIScript/InventoryWindowEx.py")
	else:
		if uiInventory.ITEM_MALL_BUTTON_ENABLE:
			pyScrLoader.LoadScriptFile(self, str(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH")) + "InventoryWindow.py")
		else:
			pyScrLoader.LoadScriptFile(self, "UIScript/InventoryWindow.py")

	self.wndItem = self.GetChild("ItemSlot")
	self.wndEquip = self.GetChild("EquipmentSlot")
	self.wndCostume = self.GetChild2("CostumeSlot")
	self.wndTalisman = self.GetChild2("TalismanSlot")
	# uiinventory.py:717-722 Hide inventory-protection lock overlays until explicitly locked
	for lock_name in ["LockBoardEquipment", "LockBoardSlots", "UnlockBoard"]:
		var lock_wnd = self.GetChild2(lock_name)
		if lock_wnd != null:
			lock_wnd.Hide()

	self.GetChild("TitleBar").SetCloseEvent(Callable(self, "Close"))
	self.wndMoney = self.GetChild("Money")
	self.wndMoneySlot = self.GetChild("Money_Slot")
	self.mallButton = self.GetChild2("MallButton")
	self.NewOfflineShopButton = self.GetChild2("NewOfflineShopButton")
	self.DSSButton = self.GetChild2("DSSButton")
	self.costumeButton = self.GetChild2("CostumeButton")

	self.inventoryTab = []
	for i in range(4):
		var tab = self.GetChild2("Inventory_Tab_%02d" % (i + 1))
		if tab:
			self.inventoryTab.append(tab)

	self.equipmentTab = []
	for i in range(3):
		var etab = self.GetChild2("Equipment_Tab_%02d" % (i + 1))
		if etab:
			self.equipmentTab.append(etab)

	if self.costumeButton and not app.ENABLE_COSTUME_SYSTEM:
		self.costumeButton.Hide()
		self.costumeButton.Destroy()
		self.costumeButton = null

	# Item Slot Events
	self.wndItem.SetSelectEmptySlotEvent(Callable(self, "SelectEmptySlot"))
	self.wndItem.SetSelectItemSlotEvent(Callable(self, "SelectItemSlot"))
	self.wndItem.SetUnselectItemSlotEvent(Callable(self, "UseItemSlot"))
	self.wndItem.SetUseSlotEvent(Callable(self, "UseItemSlot"))
	self.wndItem.SetOverInItemEvent(Callable(self, "OverInItem"))
	self.wndItem.SetOverOutItemEvent(Callable(self, "OverOutItem"))

	# Equipment Slot Events
	for slotWnd in [self.wndEquip, self.wndCostume, self.wndTalisman]:
		if not slotWnd:
			continue
		slotWnd.SetSelectEmptySlotEvent(Callable(self, "SelectEmptySlot"))
		slotWnd.SetSelectItemSlotEvent(Callable(self, "SelectItemSlot"))
		slotWnd.SetUnselectItemSlotEvent(Callable(self, "UseItemSlot"))
		slotWnd.SetUseSlotEvent(Callable(self, "UseItemSlot"))
		slotWnd.SetOverInItemEvent(Callable(self, "OverInItem"))
		slotWnd.SetOverOutItemEvent(Callable(self, "OverOutItem"))

	# PickMoneyDialog
	self.dlgPickMoney = uiPickMoney.PickMoneyDialog.new()
	self.dlgPickMoney.LoadDialog()
	self.dlgPickMoney.Hide()

	# AttachMetinDialog
	self.attachMetinDialog = uiAttachMetin.AttachMetinDialog.new(self)
	self.attachMetinDialog.Hide()

	# Money slot
	if self.wndMoneySlot:
		self.wndMoneySlot.SetEvent(Callable(self, "OpenPickMoneyDialog"))

	for i in range(self.inventoryTab.size()):
		self.inventoryTab[i].SetEvent(Callable(self, "SetInventoryPage"), i)
	if self.inventoryTab.size() > 0:
		self.inventoryTab[0].Down()

	for i in range(self.equipmentTab.size()):
		self.equipmentTab[i].SetEvent(Callable(self, "SetEquipmentPage"), i)
	if self.equipmentTab.size() > 0:
		self.equipmentTab[0].Down()

	if self.mallButton:
		self.mallButton.SetEvent(Callable(self, "ClickMallButton"))
	if self.DSSButton:
		self.DSSButton.SetEvent(Callable(self, "ClickDSSButton"))
	if self.costumeButton:
		self.costumeButton.SetEvent(Callable(self, "ClickCostumeButton"))
	if self.NewOfflineShopButton:
		self.NewOfflineShopButton.SetEvent(Callable(self, "ClickNewOfflineShopButton"))

	# uiinventory.py:695-700, 826-836 Hide-costume visibility toggle buttons
	self.visibleButtonList = []
	for vbtn_name in ["BodyToolTipButton", "HairToolTipButton", "SashToolTipButton", "AuraToolTipButton", "WeaponToolTipButton"]:
		var vbtn = self.GetChild2(vbtn_name)
		if vbtn != null:
			self.visibleButtonList.append(vbtn)
	for vi in range(self.visibleButtonList.size()):
		var part_id: int = vi + 1
		self.visibleButtonList[vi].SetToggleUpEvent(Callable(self, "VisibleCostume"), part_id, 0)
		self.visibleButtonList[vi].SetToggleDownEvent(Callable(self, "VisibleCostume"), part_id, 1)
	self.wndCostumeWindow = null
	if app.ENABLE_NEW_EQUIPMENT_SYSTEM:
		self.wndBelt = BeltInventoryWindow.new(self)

	self.SetInventoryPage(0)
	self.SetEquipmentPage(0)
	self.RefreshItemSlot()
	self.RefreshStatus()

# uiinventory.py:908 InventoryWindow.Destroy
func Destroy():
	self.ClearDictionary()
	if self.dlgPickMoney:
		self.dlgPickMoney.Destroy()
		self.dlgPickMoney = null
	if self.attachMetinDialog:
		self.attachMetinDialog.Destroy()
		self.attachMetinDialog = null
	self.tooltipItem = null
	self.wndItem = null
	self.wndEquip = null
	self.dlgSplitItem = null
	self.questionDialog = null
	if self.wndCostumeWindow:
		self.wndCostumeWindow.Destroy()
		self.wndCostumeWindow = null
	if self.wndBelt:
		self.wndBelt.Destroy()
		self.wndBelt = null
	if self.wndSideBar:
		self.wndSideBar.Destroy()
		self.wndSideBar = null
	self.interface = null
	self.wndDragonSoulRefine = null

# uiinventory.py:966 InventoryWindow.Hide
func Hide():
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS():
		self.OnCloseQuestionDialog()
		return
	if null != self.tooltipItem:
		self.tooltipItem.HideToolTip()
	if self.wndCostumeWindow:
		self.isOpenedCostumeWindowWhenClosingInventory = 1 if self.wndCostumeWindow.IsShow() else 0
		self.wndCostumeWindow.Close()
	if self.wndBelt:
		self.isOpenedBeltWindowWhenClosingInventory = 1 if self.wndBelt.IsOpeningInventory() else 0
		self.wndBelt.Close()
	if self.wndSideBar:
		self.wndSideBar.Close()
	if self.dlgPickMoney:
		self.dlgPickMoney.Close()
	super.Hide()

# uiinventory.py:999 InventoryWindow.OnRunMouseWheel
func OnRunMouseWheel(a: int):
	if a > 0:
		if self.inventoryPageIndex > 0:
			self.SetInventoryPage(self.inventoryPageIndex - 1)
	else:
		if self.inventoryPageIndex < self.inventoryTab.size() - 1:
			self.SetInventoryPage(self.inventoryPageIndex + 1)

# uiinventory.py:1024 InventoryWindow.Close
func Close():
	self.Hide()

# uiinventory.py:1091 InventoryWindow.SetInventoryPage
func SetInventoryPage(page: int):
	self.inventoryPageIndex = page
	for i in range(self.inventoryTab.size()):
		if i == page:
			self.inventoryTab[i].Down()
		else:
			self.inventoryTab[i].SetUp()
	self.RefreshBagSlotWindow()

# uiinventory.py:1098 InventoryWindow.OnCreatePopUp
func OnCreatePopUp(msg: String):
	var dlg = uiCommon.PopupDialog.new()
	dlg.SetText(msg)
	dlg.SetAcceptEvent(Callable(self, "__OnClosePopupDialog"))
	dlg.Open()
	self.popupDialog = dlg

# uiinventory.py:1105 InventoryWindow.SetEquipmentPage
func SetEquipmentPage(page: int):
	self.equipmentPageIndex = page
	for i in range(self.equipmentTab.size()):
		if i == page:
			self.equipmentTab[i].Down()
		else:
			self.equipmentTab[i].SetUp()
	self.RefreshEquipSlotWindow()

# uiinventory.py:1242 InventoryWindow.ClickMallButton
func ClickMallButton():
	net.SendChatPacket("/click_mall")

# uiinventory.py:1247 InventoryWindow.ClickDSSButton
func ClickDSSButton():
	if self.interface:
		self.interface.ToggleDragonSoulWindow()

# uiinventory.py:1250 InventoryWindow.ClickNewOfflineShopButton
func ClickNewOfflineShopButton():
	if self.interface:
		self.interface.ToggleOfflineShopWindow()

# uiinventory.py:1253 InventoryWindow.ClickCostumeButton
func ClickCostumeButton():
	if self.wndCostumeWindow:
		if self.wndCostumeWindow.IsShow():
			self.wndCostumeWindow.Hide()
		else:
			self.wndCostumeWindow.Show()
	else:
		self.wndCostumeWindow = CostumeWindow.new(self)
		self.wndCostumeWindow.Show()

# uiinventory.py:1264 InventoryWindow.OpenPickMoneyDialog
func OpenPickMoneyDialog():
	if mouseModule.mouseController.isAttached():
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		if UiUtil.eq(player.SLOT_TYPE_SAFEBOX, mouseModule.mouseController.GetAttachedType()):
			if UiUtil.eq(player.ITEM_MONEY, mouseModule.mouseController.GetAttachedItemIndex()):
				net.SendSafeboxWithdrawMoneyPacket(mouseModule.mouseController.GetAttachedItemCount())
				snd.PlaySound("sound/ui/money.wav")
		mouseModule.mouseController.DeattachObject()
	else:
		var curMoney: int = int(player.GetElk())
		if curMoney <= 0:
			return
		self.dlgPickMoney.SetTitleName(str(localeInfo.Get("PICK_MONEY_TITLE")))
		self.dlgPickMoney.SetAcceptEvent(Callable(self, "OnPickMoney"))
		self.dlgPickMoney.Open(curMoney)
		self.dlgPickMoney.SetMax(7)

# uiinventory.py:1288 InventoryWindow.OnPickMoney
func OnPickMoney(money: int):
	mouseModule.mouseController.AttachMoney(self, player.SLOT_TYPE_INVENTORY, money)

# uiinventory.py:1291 InventoryWindow.OnPickItem
func OnPickItem(count: int):
	var itemSlotIndex = self.dlgPickMoney.itemGlobalSlotIndex
	var selectedItemVNum = player.GetItemIndex(itemSlotIndex)
	mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_INVENTORY, itemSlotIndex, selectedItemVNum, count)

# uiinventory.py:1296 InventoryWindow.__InventoryLocalSlotPosToGlobalSlotPos
func __InventoryLocalSlotPosToGlobalSlotPos(local: int) -> int:
	if player.IsEquipmentSlot(local) or player.IsCostumeSlot(local):
		return local
	if app.ENABLE_NEW_EQUIPMENT_SYSTEM and player.IsBeltInventorySlot(local):
		return local
	return self.inventoryPageIndex * int(player.INVENTORY_PAGE_SIZE) + local

# uiinventory.py:1303 InventoryWindow.GetInventoryPageIndex
func GetInventoryPageIndex() -> int:
	return self.inventoryPageIndex

# uiinventory.py:1362 InventoryWindow.RefreshBagSlotWindow
func RefreshBagSlotWindow():
	if not self.wndItem:
		return
	var pageSize: int = int(player.INVENTORY_PAGE_SIZE)
	for i in range(pageSize):
		var slotNumber: int = self.__InventoryLocalSlotPosToGlobalSlotPos(i)
		var itemCount: int = int(player.GetItemCount(slotNumber))
		if 0 == itemCount:
			self.wndItem.ClearSlot(i)
			continue
		elif 1 == itemCount:
			itemCount = 0

		var itemVnum: int = int(player.GetItemIndex(slotNumber))
		self.wndItem.SetItemSlot(i, itemVnum, itemCount)

		if constInfo.IS_AUTO_POTION(itemVnum):
			var metinSocket: Array = []
			for j in range(int(player.METIN_SOCKET_MAX_NUM)):
				metinSocket.append(player.GetItemMetinSocket(slotNumber, j))
			var isActivated: bool = 0 != int(metinSocket[0])
			if isActivated:
				self.wndItem.ActivateSlot(i)
			else:
				self.wndItem.DeactivateSlot(i)

		if app.ENABLE_CHANGELOOK_SYSTEM:
			var itemTransmutedVnum = player.GetItemTransmutation(slotNumber)
			if itemTransmutedVnum:
				self.wndItem.DisableCoverButton(i)
			else:
				self.wndItem.EnableCoverButton(i)

	self.wndItem.RefreshSlot()
	if self.wndBelt:
		self.wndBelt.RefreshSlot()
	if app.WJ_ENABLE_TRADABLE_ICON and self.attachMetinDialog and self.attachMetinDialog.IsShow():
		self.attachMetinDialog.RefreshLockedSlot()

# uiinventory.py:1526 InventoryWindow.RefreshEquipSlotWindow
func RefreshEquipSlotWindow():
	if not self.wndEquip:
		return
	for i in range(int(player.EQUIPMENT_PAGE_COUNT)):
		var slotNumber: int = int(player.EQUIPMENT_SLOT_START) + i
		var itemCount: int = int(player.GetItemCount(slotNumber))
		if itemCount <= 1:
			itemCount = 0
		self.wndEquip.SetItemSlot(slotNumber, player.GetItemIndex(slotNumber), itemCount)
		if app.ENABLE_CHANGELOOK_SYSTEM:
			var itemTransmutedVnum = player.GetItemTransmutation(slotNumber)
			if itemTransmutedVnum:
				self.wndEquip.DisableCoverButton(slotNumber)
			else:
				self.wndEquip.EnableCoverButton(slotNumber)

	if app.ENABLE_NEW_EQUIPMENT_SYSTEM:
		for i in range(int(player.NEW_EQUIPMENT_SLOT_COUNT)):
			var slotNumber: int = int(player.NEW_EQUIPMENT_SLOT_START) + i
			var itemCount: int = int(player.GetItemCount(slotNumber))
			if itemCount <= 1:
				itemCount = 0
			self.wndEquip.SetItemSlot(slotNumber, player.GetItemIndex(slotNumber), itemCount)

	self.wndEquip.RefreshSlot()
	if self.wndCostumeWindow:
		self.wndCostumeWindow.RefreshCostumeSlot()

# uiinventory.py:1585 InventoryWindow.RefreshItemSlot
func RefreshItemSlot():
	self.RefreshBagSlotWindow()
	self.RefreshEquipSlotWindow()

# uiinventory.py:1589 InventoryWindow.RefreshStatus
func RefreshStatus():
	var money: int = int(player.GetElk())
	if self.wndMoney:
		self.wndMoney.SetText(str(localeInfo.NumberToMoneyString(money)))

# uiinventory.py:1592 InventoryWindow.OnUpdate
func OnUpdate():
	pass

# uiinventory.py:1596 InventoryWindow.SetItemToolTip
func SetItemToolTip(p_tooltipItem):
	self.tooltipItem = p_tooltipItem

# uiinventory.py:1599 InventoryWindow.SellItem
func SellItem():
	if self.sellingSlotNumber >= 0:
		var itemVnum = player.GetItemIndex(self.sellingSlotNumber)
		var itemCount = player.GetItemCount(self.sellingSlotNumber)
		net.SendShopSellPacketNew(self.sellingSlotNumber, itemCount, player.INVENTORY)
		snd.PlaySound("sound/ui/money.wav")
	self.OnCloseQuestionDialog()

# uiinventory.py:1607 InventoryWindow.OnDetachMetinFromItem
func OnDetachMetinFromItem():
	if null == self.questionDialog:
		return
	self.__SendUseItemToItemPacket(self.questionDialog.sourcePos, self.questionDialog.targetPos)
	self.OnCloseQuestionDialog()

# uiinventory.py:1615 InventoryWindow.OnCloseQuestionDialog
func OnCloseQuestionDialog():
	if not self.questionDialog:
		return
	self.questionDialog.Close()
	self.questionDialog = null
	constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(0)

# uiinventory.py:1624 InventoryWindow.SelectEmptySlot
func SelectEmptySlot(selectedSlotPos: int):
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return
	if app.ENABLE_AURA_SYSTEM and player.IsAuraRefineWindowOpen():
		return

	selectedSlotPos = self.__InventoryLocalSlotPosToGlobalSlotPos(selectedSlotPos)
	var mc = mouseModule.mouseController

	if mc.isAttached():
		var attachedSlotType = mc.GetAttachedType()
		var attachedSlotPos = mc.GetAttachedSlotNumber()
		var attachedItemCount = mc.GetAttachedItemCount()
		var attachedItemIndex = mc.GetAttachedItemIndex()

		if UiUtil.eq(player.SLOT_TYPE_INVENTORY, attachedSlotType):
			var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
			if player.IsDSEquipmentSlot(attachedInvenType, attachedSlotPos):
				mc.DeattachObject()
				return
			self.__SendMoveItemPacket(attachedSlotPos, selectedSlotPos, attachedItemCount)
			if item.IsRefineScroll(attachedItemIndex):
				self.wndItem.SetUseMode(false)
		elif app.ENABLE_AURA_SYSTEM and UiUtil.eq(player.SLOT_TYPE_AURA, attachedSlotType):
			net.SendAuraRefineCheckOut(attachedSlotPos, player.GetAuraRefineWindowType())
		elif app.ENABLE_SWITCHBOT and UiUtil.eq(player.SLOT_TYPE_SWITCHBOT, attachedSlotType):
			net.SendItemMovePacket(player.SWITCHBOT, attachedSlotPos, player.INVENTORY, selectedSlotPos, attachedItemCount)
		elif UiUtil.eq(player.SLOT_TYPE_PRIVATE_SHOP, attachedSlotType):
			mc.RunCallBack("INVENTORY")
		elif UiUtil.eq(player.SLOT_TYPE_SHOP, attachedSlotType):
			net.SendShopBuyPacket(attachedSlotPos)
		elif UiUtil.eq(player.SLOT_TYPE_SAFEBOX, attachedSlotType):
			if UiUtil.eq(player.ITEM_MONEY, attachedItemIndex):
				net.SendSafeboxWithdrawMoneyPacket(attachedItemCount)
				snd.PlaySound("sound/ui/money.wav")
			else:
				net.SendSafeboxCheckoutPacket(attachedSlotPos, selectedSlotPos)
		elif UiUtil.eq(player.SLOT_TYPE_MALL, attachedSlotType):
			net.SendMallCheckoutPacket(attachedSlotPos, selectedSlotPos)

		mc.DeattachObject()

# uiinventory.py:1699 InventoryWindow.SelectItemSlot
func SelectItemSlot(itemSlotIndex: int):
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	itemSlotIndex = self.__InventoryLocalSlotPosToGlobalSlotPos(itemSlotIndex)
	var mc = mouseModule.mouseController

	if mc.isAttached():
		var attachedSlotType = mc.GetAttachedType()
		var attachedSlotPos = mc.GetAttachedSlotNumber()
		var attachedItemVID = mc.GetAttachedItemIndex()

		if UiUtil.eq(player.SLOT_TYPE_INVENTORY, attachedSlotType):
			self.__DropSrcItemToDestItemInInventory(attachedItemVID, attachedSlotPos, itemSlotIndex)

		mc.DeattachObject()
	else:
		var curCursorNum = app.GetCursor()
		if UiUtil.eq(app.SELL, curCursorNum):
			self.__SellItem(itemSlotIndex)
		elif UiUtil.eq(app.BUY, curCursorNum):
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("SHOP_BUY_INFO")))
		elif app.IsPressed(app.DIK_LALT):
			var link = player.GetItemLink(itemSlotIndex)
			ime.PasteString(link)
		elif app.IsPressed(app.DIK_LSHIFT):
			var itemCount: int = int(player.GetItemCount(itemSlotIndex))
			if itemCount > 1:
				self.dlgPickMoney.SetTitleName(str(localeInfo.Get("PICK_ITEM_TITLE")))
				self.dlgPickMoney.SetAcceptEvent(Callable(self, "OnPickItem"))
				self.dlgPickMoney.Open(itemCount)
				self.dlgPickMoney.itemGlobalSlotIndex = itemSlotIndex
		elif app.IsPressed(app.DIK_LCONTROL):
			var itemIndex: int = int(player.GetItemIndex(itemSlotIndex))
			if item.CanAddToQuickSlotItem(itemIndex):
				player.RequestAddToEmptyLocalQuickSlot(player.SLOT_TYPE_INVENTORY, itemSlotIndex)
			else:
				chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("QUICKSLOT_REGISTER_DISABLE_ITEM")))
		else:
			var selectedItemVNum: int = int(player.GetItemIndex(itemSlotIndex))
			var itemCount: int = int(player.GetItemCount(itemSlotIndex))
			mc.AttachObject(self, player.SLOT_TYPE_INVENTORY, itemSlotIndex, selectedItemVNum, itemCount)
			if self.__IsUsableItemToItem(selectedItemVNum, itemSlotIndex):
				self.wndItem.SetUseMode(true)
			else:
				self.wndItem.SetUseMode(false)
			snd.PlaySound("sound/ui/pick.wav")

# uiinventory.py:1781 InventoryWindow.__DropSrcItemToDestItemInInventory
func __DropSrcItemToDestItemInInventory(srcItemVID: int, srcItemSlotPos: int, dstItemSlotPos: int):
	if app.ENABLE_AURA_SYSTEM and player.IsAuraRefineWindowOpen():
		return
	if srcItemSlotPos == dstItemSlotPos:
		return
	elif srcItemVID == int(player.GetItemIndex(dstItemSlotPos)):
		self.__SendMoveItemPacket(srcItemSlotPos, dstItemSlotPos, 0)
		return

	if app.ENABLE_SOULBIND_SYSTEM:
		# Disabled in Reference client (ENABLE_SOULBIND_SYSTEM == 0); item.IsSealScroll not exported.
		return

	if item.IsRefineScroll(srcItemVID):
		if int(player.GetItemIndex(srcItemSlotPos)) == int(player.GetItemIndex(dstItemSlotPos)):
			self.__SendMoveItemPacket(srcItemSlotPos, dstItemSlotPos, 0)
		else:
			self.RefineItem(srcItemSlotPos, dstItemSlotPos)
			self.wndItem.SetUseMode(false)
	elif item.IsMetin(srcItemVID):
		self.AttachMetinToItem(srcItemSlotPos, dstItemSlotPos)
	elif item.IsDetachScroll(srcItemVID):
		self.DetachMetinFromItem(srcItemSlotPos, dstItemSlotPos)
	elif item.IsKey(srcItemVID):
		self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)
	elif (int(player.GetItemFlags(srcItemSlotPos)) & uiInventory.ITEM_FLAG_APPLICABLE) == uiInventory.ITEM_FLAG_APPLICABLE:
		self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)
	elif self.USE_TYPE_TUPLE.has(item.GetUseType(srcItemVID)):
		self.__SendUseItemToItemPacket(srcItemSlotPos, dstItemSlotPos)
	else:
		if player.IsEquipmentSlot(dstItemSlotPos):
			if item.IsEquipmentVID(srcItemVID):
				self.__UseItem(srcItemSlotPos)
		else:
			self.__SendMoveItemPacket(srcItemSlotPos, dstItemSlotPos, 0)

# uiinventory.py:1833 InventoryWindow.__SellItem
func __SellItem(itemSlotPos: int):
	if not player.IsEquipmentSlot(itemSlotPos):
		self.sellingSlotNumber = itemSlotPos
		var itemIndex: int = int(player.GetItemIndex(itemSlotPos))
		var itemCount: int = int(player.GetItemCount(itemSlotPos))
		item.SelectItem(itemIndex)
		if item.IsAntiFlag(item.ANTIFLAG_SELL):
			self.OnCreatePopUp(str(localeInfo.Get("SHOP_CANNOT_SELL_ITEM")))
			return
		var itemPrice: int = int(item.GetISellItemPrice())
		if item.Is1GoldItem():
			itemPrice = int(UiUtil.div(itemCount, itemPrice)) / 5 if itemPrice != 0 else 0
		else:
			itemPrice = itemPrice * itemCount / 5
		var itemName: String = str(item.GetItemName())
		var qd = uiCommon.QuestionDialog.new()
		qd.SetText(str(localeInfo.DO_YOU_SELL_ITEM(itemName, itemCount, itemPrice)))
		qd.SetAcceptEvent(Callable(self, "SellItem"))
		qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
		qd.Open()
		self.questionDialog = qd
		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)

# uiinventory.py:1873 InventoryWindow.__OnClosePopupDialog
func __OnClosePopupDialog():
	self.popupDialog = null

# uiinventory.py:2060 InventoryWindow.RefineItem
func RefineItem(scrollSlotPos: int, targetSlotPos: int):
	var scrollIndex: int = int(player.GetItemIndex(scrollSlotPos))
	var targetIndex: int = int(player.GetItemIndex(targetSlotPos))
	if not player.CanRefine(scrollIndex, targetSlotPos):
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("REFINE_FAILURE_CAN_NOT_REFINE")))
		return
	self.__SendUseItemToItemPacket(scrollSlotPos, targetSlotPos)

# uiinventory.py:2110 InventoryWindow.DetachMetinFromItem
func DetachMetinFromItem(scrollSlotPos: int, targetSlotPos: int):
	var scrollIndex: int = int(player.GetItemIndex(scrollSlotPos))
	var targetIndex: int = int(player.GetItemIndex(targetSlotPos))
	if not player.CanDetach(scrollIndex, targetSlotPos):
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("REFINE_FAILURE_METIN_INSEPARABLE_ITEM")))
		return
	var qd = uiCommon.QuestionDialog.new()
	qd.SetText(str(localeInfo.Get("REFINE_DO_YOU_SEPARATE_METIN")))
	qd.SetAcceptEvent(Callable(self, "OnDetachMetinFromItem"))
	qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
	qd.Open()
	qd.sourcePos = scrollSlotPos
	qd.targetPos = targetSlotPos
	self.questionDialog = qd
	constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)

# uiinventory.py:2149 InventoryWindow.AttachMetinToItem
func AttachMetinToItem(metinSlotPos: int, targetSlotPos: int):
	var metinIndex: int = int(player.GetItemIndex(metinSlotPos))
	item.SelectItem(metinIndex)
	var itemName: String = str(item.GetItemName())

	var result = player.CanAttachMetin(metinIndex, targetSlotPos)
	if UiUtil.eq(player.ATTACH_METIN_NOT_MATCHABLE_ITEM, result):
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.REFINE_FAILURE_CAN_NOT_ATTACH(itemName)))
	if UiUtil.eq(player.ATTACH_METIN_NO_MATCHABLE_SOCKET, result):
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.REFINE_FAILURE_NO_SOCKET(itemName)))
	elif UiUtil.eq(player.ATTACH_METIN_NOT_EXIST_GOLD_SOCKET, result):
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.REFINE_FAILURE_NO_GOLD_SOCKET(itemName)))
	elif UiUtil.eq(player.ATTACH_METIN_CANT_ATTACH_TO_EQUIPMENT, result):
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("REFINE_FAILURE_EQUIP_ITEM")))

	if not UiUtil.eq(player.ATTACH_METIN_OK, result):
		return

	if self.attachMetinDialog:
		self.attachMetinDialog.Open(metinSlotPos, targetSlotPos)

# uiinventory.py:2175 InventoryWindow.OverOutItem
func OverOutItem():
	if self.wndItem:
		self.wndItem.SetUsableItem(false)
	if null != self.tooltipItem:
		self.tooltipItem.HideToolTip()

# uiinventory.py:2180 InventoryWindow.OverInItem
func OverInItem(overSlotPos: int):
	var globalPos: int = self.__InventoryLocalSlotPosToGlobalSlotPos(overSlotPos)
	if mouseModule.mouseController.isAttached():
		var attachedItemType = mouseModule.mouseController.GetAttachedType()
		if UiUtil.eq(player.SLOT_TYPE_INVENTORY, attachedItemType):
			var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			var attachedItemVNum = mouseModule.mouseController.GetAttachedItemIndex()
			if self.__CanUseSrcItemToDstItem(attachedItemVNum, attachedSlotPos, globalPos):
				self.wndItem.SetUsableItem(true)
				self.ShowToolTip(globalPos)
				return
	self.ShowToolTip(globalPos)

# uiinventory.py:2221 InventoryWindow.__IsUsableItemToItem
func __IsUsableItemToItem(srcItemVNum: int, srcSlotPos: int) -> bool:
	if item.IsRefineScroll(srcItemVNum):
		return true
	elif item.IsMetin(srcItemVNum):
		return true
	elif item.IsDetachScroll(srcItemVNum):
		return true
	elif item.IsKey(srcItemVNum):
		return true
	elif (int(player.GetItemFlags(srcSlotPos)) & uiInventory.ITEM_FLAG_APPLICABLE) == uiInventory.ITEM_FLAG_APPLICABLE:
		return true
	elif self.USE_TYPE_TUPLE.has(item.GetUseType(srcItemVNum)):
		return true
	return false

# uiinventory.py:2240 InventoryWindow.OverOutEmptySlot
func OverOutEmptySlot():
	pass

# uiinventory.py:2245 InventoryWindow.OverInEmptySlot
func OverInEmptySlot(_overSlotPos: int):
	pass

# uiinventory.py:2255 InventoryWindow.__CanUseSrcItemToDstItem
func __CanUseSrcItemToDstItem(srcItemVNum: int, srcSlotPos: int, dstSlotPos: int) -> bool:
	if srcSlotPos == dstSlotPos:
		return false
	if item.IsRefineScroll(srcItemVNum):
		return bool(player.CanRefine(srcItemVNum, dstSlotPos))
	elif item.IsMetin(srcItemVNum):
		return UiUtil.eq(player.ATTACH_METIN_OK, player.CanAttachMetin(srcItemVNum, dstSlotPos))
	elif item.IsDetachScroll(srcItemVNum):
		return bool(player.CanDetach(srcItemVNum, dstSlotPos))
	elif item.IsKey(srcItemVNum):
		return bool(player.CanUnlock(srcItemVNum, dstSlotPos))
	elif (int(player.GetItemFlags(srcSlotPos)) & uiInventory.ITEM_FLAG_APPLICABLE) == uiInventory.ITEM_FLAG_APPLICABLE:
		return true
	return false

# uiinventory.py:2740 InventoryWindow.ShowToolTip
func ShowToolTip(slotIndex: int):
	if null != self.tooltipItem:
		self.tooltipItem.SetInventoryItem(slotIndex)

# uiinventory.py:2745 InventoryWindow.OnTop
func OnTop():
	if null != self.tooltipItem:
		self.tooltipItem.SetTop()

# uiinventory.py:2754 InventoryWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true

# uiinventory.py:2758 InventoryWindow.UseItemSlot
func UseItemSlot(slotIndex: int):
	var curCursorNum = app.GetCursor()
	if UiUtil.eq(app.SELL, curCursorNum):
		return
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS():
		return

	slotIndex = self.__InventoryLocalSlotPosToGlobalSlotPos(slotIndex)
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		if self.wndDragonSoulRefine and self.wndDragonSoulRefine.IsShow():
			self.wndDragonSoulRefine.AutoSetItem([player.INVENTORY, slotIndex], 1)
			return

	self.__UseItem(slotIndex)
	mouseModule.mouseController.DeattachObject()
	self.OverOutItem()

# uiinventory.py:2809 InventoryWindow.__UseItem
func __UseItem(slotIndex: int):
	var ItemVNum: int = int(player.GetItemIndex(slotIndex))
	item.SelectItem(ItemVNum)
	if item.IsFlag(item.ITEM_FLAG_CONFIRM_WHEN_USE):
		self.questionDialog = uiCommon.QuestionDialog.new()
		self.questionDialog.SetText(str(localeInfo.Get("INVENTORY_REALLY_USE_ITEM")))
		self.questionDialog.SetAcceptEvent(Callable(self, "__UseItemQuestionDialog_OnAccept"))
		self.questionDialog.SetCancelEvent(Callable(self, "__UseItemQuestionDialog_OnCancel"))
		self.questionDialog.Open()
		self.questionDialog.slotIndex = slotIndex
		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)
	else:
		self.__SendUseItemPacket(slotIndex)

# uiinventory.py:2835 InventoryWindow.__UseItemQuestionDialog_OnCancel
func __UseItemQuestionDialog_OnCancel():
	self.OnCloseQuestionDialog()

# uiinventory.py:2838 InventoryWindow.__UseItemQuestionDialog_OnAccept
func __UseItemQuestionDialog_OnAccept():
	if self.questionDialog:
		self.__SendUseItemPacket(self.questionDialog.slotIndex)
	self.OnCloseQuestionDialog()

# uiinventory.py:2842 InventoryWindow.__SendUseItemToItemPacket
func __SendUseItemToItemPacket(srcSlotPos: int, dstSlotPos: int):
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("USE_ITEM_FAILURE_PRIVATE_SHOP")))
		return
	net.SendItemUseToItemPacket(srcSlotPos, dstSlotPos)

# uiinventory.py:2850 InventoryWindow.__SendUseItemPacket
func __SendUseItemPacket(slotPos: int):
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("USE_ITEM_FAILURE_PRIVATE_SHOP")))
		return
	net.SendItemUsePacket(slotPos)

# uiinventory.py:2858 InventoryWindow.__SendMoveItemPacket
func __SendMoveItemPacket(srcSlotPos: int, dstSlotPos: int, srcItemCount: int):
	if uiPrivateShopBuilder.IsBuildingPrivateShop():
		chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_ITEM_FAILURE_PRIVATE_SHOP")))
		return
	net.SendItemMovePacket(srcSlotPos, dstSlotPos, srcItemCount)

# uiinventory.py:2873 InventoryWindow.SetDragonSoulRefineWindow
func SetDragonSoulRefineWindow(p_wndDragonSoulRefine):
	if app.ENABLE_DRAGON_SOUL_SYSTEM:
		self.wndDragonSoulRefine = p_wndDragonSoulRefine

# uiinventory.py:2913 InventoryWindow.OnMoveWindow
func OnMoveWindow(_x: int, _y: int):
	if self.wndBelt:
		self.wndBelt.AdjustPositionAndSize()
	if self.wndSideBar:
		self.wndSideBar.AdjustPosition()

# uiinventory.py:2928 InventoryWindow.ActivateSlot
func ActivateSlot(slotindex: int, _slotType = 0):
	if self.wndItem:
		self.wndItem.ActivateSlot(slotindex)

# uiinventory.py:2932 InventoryWindow.DeactivateSlot
func DeactivateSlot(slotindex: int, _slotType = 0):
	if self.wndItem:
		self.wndItem.DeactivateSlot(slotindex)

# uiinventory.py:2936 InventoryWindow.__HighlightSlot_Refresh
func __HighlightSlot_Refresh():
	for i in range(self.listHighlightedSlot.size()):
		var slotNumber: int = int(self.listHighlightedSlot[i])
		var pageSize: int = int(player.INVENTORY_PAGE_SIZE)
		var page: int = int(UiUtil.div(slotNumber, pageSize))
		if page == self.inventoryPageIndex:
			self.wndItem.ActivateSlot(slotNumber - page * pageSize)

# uiinventory.py:2942 InventoryWindow.__HighlightSlot_Clear
func __HighlightSlot_Clear():
	for i in range(self.listHighlightedSlot.size()):
		var slotNumber: int = int(self.listHighlightedSlot[i])
		var pageSize: int = int(player.INVENTORY_PAGE_SIZE)
		var page: int = int(UiUtil.div(slotNumber, pageSize))
		if page == self.inventoryPageIndex:
			self.wndItem.DeactivateSlot(slotNumber - page * pageSize)

# uiinventory.py:2949 InventoryWindow.HighlightSlot
func HighlightSlot(slot: int):
	if not self.listHighlightedSlot.has(slot):
		self.listHighlightedSlot.append(slot)
	self.__HighlightSlot_Refresh()

# uiinventory.py:2956 InventoryWindow.DelHighlightSlot
func DelHighlightSlot(inventorylocalslot: int):
	var globalSlot: int = self.__InventoryLocalSlotPosToGlobalSlotPos(inventorylocalslot)
	if self.listHighlightedSlot.has(globalSlot):
		self.listHighlightedSlot.erase(globalSlot)
	self.wndItem.DeactivateSlot(inventorylocalslot)

# uiinventory.py:664 InventoryWindow.BindWindow (app.WJ_ENABLE_TRADABLE_ICON)
func BindWindow(wnd):
	self.bindWnds.append(wnd)

# uiinventory.py:1029 InventoryWindow.SetExpandedMoneyBar (constInfo.ENABLE_EXPANDED_MONEY_TASKBAR)
func SetExpandedMoneyBar(wndBar):
	self.wndExpandedMoneyBar = wndBar
	if self.wndExpandedMoneyBar:
		self.wndMoneySlot = self.wndExpandedMoneyBar.GetMoneySlot()
		self.wndMoney = self.wndExpandedMoneyBar.GetMoney()
		self.wndGem = self.wndExpandedMoneyBar.GetGaya()
	else:
		if self.wndMoneySlot:
			self.wndMoneySlot.SetEvent(Callable(self, "OpenPickMoneyDialog"))

# uiinventory.py:2883 InventoryWindow.SetDragonSoulChangeAttrWindow (app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS)
func SetDragonSoulChangeAttrWindow(wndDragonSoulChangeAttr):
	self.wndDragonSoulChangeAttr = wndDragonSoulChangeAttr

# uiinventory.py:2887 InventoryWindow.SetChangeLookWindow (app.ENABLE_CHANGELOOK_SYSTEM)
func SetChangeLookWindow(wndChangeLook):
	self.wndChangeLook = wndChangeLook

# uiinventory.py:2890 InventoryWindow.isShowChangeLookWindow
func isShowChangeLookWindow():
	if self.wndChangeLook:
		if self.wndChangeLook.IsShow():
			return 1
	return 0

# uiinventory.py:2898 InventoryWindow.SetSashWindow (app.ENABLE_SASH_SYSTEM)
func SetSashWindow(wndSashCombine, wndSashAbsorption):
	self.wndSashCombine = wndSashCombine
	self.wndSashAbsorption = wndSashAbsorption

# uiinventory.py:2902 InventoryWindow.isShowSashWindow
func isShowSashWindow():
	if self.wndSashCombine:
		if self.wndSashCombine.IsShow():
			return 1
	if self.wndSashAbsorption:
		if self.wndSashAbsorption.IsShow():
			return 1
	return 0

# uiinventory.py:2867 InventoryWindow.BindPrivateShopClass (app.ENABLE_PREMIUM_PRIVATE_SHOP)
func BindPrivateShopClass(window):
	self.wndPrivateShop = window

# uiinventory.py:2870 InventoryWindow.BindPrivateShopSearchClass (app.ENABLE_PREMIUM_PRIVATE_SHOP)
func BindPrivateShopSearchClass(window):
	self.wndPrivateShopSearch = window

# uiinventory.py:1307 InventoryWindow.RefreshMarkSlots (app.WJ_ENABLE_TRADABLE_ICON)
func RefreshMarkSlots(localIndex = null):
	if not self.interface or not self.wndItem:
		return
	var onTopWnd = self.interface.GetOnTopWindow()
	var indices: Array = [int(localIndex)] if localIndex != null else range(int(player.INVENTORY_PAGE_SIZE))
	for idx in indices:
		var slotNumber: int = self.__InventoryLocalSlotPosToGlobalSlotPos(idx)
		if onTopWnd == player.ON_TOP_WND_NONE:
			self.wndItem.SetUsableSlotOnTopWnd(idx)
		elif onTopWnd == player.ON_TOP_WND_SHOP:
			if player.IsAntiFlagBySlot(slotNumber, item.ANTIFLAG_SELL):
				self.wndItem.SetUnusableSlotOnTopWnd(idx)
			else:
				self.wndItem.SetUsableSlotOnTopWnd(idx)
		elif onTopWnd == player.ON_TOP_WND_PRIVATE_SHOP:
			if player.IsAntiFlagBySlot(slotNumber, item.ITEM_ANTIFLAG_MYSHOP):
				self.wndItem.SetUnusableSlotOnTopWnd(idx)
			else:
				self.wndItem.SetUsableSlotOnTopWnd(idx)
		elif onTopWnd == player.ON_TOP_WND_SAFEBOX:
			if player.IsAntiFlagBySlot(slotNumber, item.ANTIFLAG_SAFEBOX):
				self.wndItem.SetUnusableSlotOnTopWnd(idx)
			else:
				self.wndItem.SetUsableSlotOnTopWnd(idx)
		else:
			self.wndItem.SetUsableSlotOnTopWnd(idx)

var visibleButtonList: Array = []

# uiinventory.py:1044 InventoryWindow.RefreshVisibleCostume (app.ENABLE_HIDE_COSTUME_SYSTEM)
func RefreshVisibleCostume():
	if self.visibleButtonList.size() < 5:
		return
	var states: Array = [
		constInfo.HIDDEN_BODY_COSTUME,
		constInfo.HIDDEN_HAIR_COSTUME,
		constInfo.HIDDEN_SASH_COSTUME,
		constInfo.HIDDEN_AURA_COSTUME,
		constInfo.HIDDEN_WEAPON_COSTUME,
	]
	for i in range(5):
		var btn = self.visibleButtonList[i]
		if btn == null:
			continue
		if int(states[i]) == 1:
			btn.SetToolTipText(localeInfo.Get("SHOW_COSTUME"))
			btn.Down()
		else:
			btn.SetToolTipText(localeInfo.Get("HIDE_COSTUME"))
			btn.SetUp()

# uiinventory.py:1086 InventoryWindow.VisibleCostume (app.ENABLE_HIDE_COSTUME_SYSTEM)
func VisibleCostume(part, hidden):
	net.SendChatPacket("/hide_costume %d %d" % [int(part), int(hidden)])

# uiinventory.py:1205 InventoryWindow.OpenExInvenFallShortCountMsgDlg
func OpenExInvenFallShortCountMsgDlg(enough_count):
	var fmt: String = str(localeInfo.Get("EXINVEN_USE_ITEM_FAIL_FALL_SHORT"))
	var msg: String = (fmt % int(enough_count)) if fmt.contains("%") else ("%s (%d)" % [fmt, int(enough_count)])
	self.OnCreatePopUp(msg)
