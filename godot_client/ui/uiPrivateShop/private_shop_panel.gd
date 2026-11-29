# Port of `client/root/uiprivateshop.py` class `PrivateShopPanel` (line 411).
extends "res://ui/ui/script_window.gd"

const PrivateShopDecorationDialog = preload("res://ui/uiPrivateShop/private_shop_decoration_dialog.gd")


const MODE_BUILD = 1
const MODE_DECO = 2
const MODE_DEFAULT = 3
const MODE_SALE_ITEM = 4

const BUILD_DEFAULT = 1
const BUILD_PREMIUM = 2

const MAX_SALE_ITEM_COUNT = 14

var toolTip = null
var toolTipItem = null
var interface = null
var wndInventory = null
var wndDragonSoulInventory = null
var wndSpecialInventory = null
var questionDialog = null
var priceInputDialog = null
var inputDialog = null
var decoDialog = null
var privateShopTab: Array = []
var saleItemSlotList: Array = []
var saleItemList: Array = []
var selectedItemPos: int = -1
var checkinSrcPos: int = -1
var checkinSrcWindow: int = -1
var checkinDstPos: int = -1
var lastModifyTime = 0
var page: int = 0

var firstSlotIndex: int = 0
var itemStockDict: Dictionary = {}
var buildTitle: String = ""
var shopAppearance: int = 0
var titleAppearance: int = 0
var buildMode: int = BUILD_DEFAULT
var mode: int = MODE_DEFAULT
var grids: Array = []

var board = null
var locationButton = null
var titleText = null
var titleButton = null
var titleButtonFlash = null
var itemSlot = null
var shopNoticeText = null
var tab_button_group = null
var background_group = null
var render_title = null
var render_title_text = null
var information_group = null
var remainTimeText = null
var goldText = null
var chequeText = null
var button_group = null
var decoButton = null
var modifyButton = null
var reopenButton = null
var withdrawButton = null
var closeButton = null
var saleButton = null
var sandglassIcon = null
var chequeIcon = null
var goldIcon = null
var item_sale_group = null
var scroll_bar = null


# uiprivateshop.py:423 PrivateShopPanel.__init__
func _init():
	super._init()
	for _i in range(privateShop.PRIVATE_SHOP_PAGE_MAX_NUM):
		self.grids.append(grid.Grid.new(privateShop.PRIVATE_SHOP_WIDTH, privateShop.PRIVATE_SHOP_HEIGHT))

	self.__LoadWindow()


# uiprivateshop.py:464 PrivateShopPanel.__LoadWindow
func __LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/PrivateShopWindow.py")

	self.board = self.GetChild("board")
	self.locationButton = self.GetChild("location_button")
	self.titleText = self.GetChild("shop_name_text")
	self.titleButton = self.GetChild("shop_name_text_button")
	self.titleButtonFlash = self.GetChild("shop_name_text_flash_ani")
	self.itemSlot = self.GetChild("item_slot")
	self.shopNoticeText = self.GetChild("shop_notice_text")

	self.tab_button_group = self.GetChild("TabButtonGroup")
	self.privateShopTab.append(self.GetChild("tab1"))
	self.privateShopTab.append(self.GetChild("tab2"))

	self.background_group = self.GetChild("BackgroundGroup")
	self.render_title = self.GetChild("RenderTitle")
	self.render_title_text = self.GetChild("RenderTitleText")

	self.information_group = self.GetChild("information_group")
	self.remainTimeText = self.GetChild("remain_time_text")
	self.goldText = self.GetChild("gold_text")
	if app.ENABLE_PRIVATE_SHOP_CHEQUE:
		self.chequeText = self.GetChild("cheque_text")

	self.button_group = self.GetChild("button_group")
	self.decoButton = self.GetChild("deco_button")
	self.modifyButton = self.GetChild("modify_button")
	self.reopenButton = self.GetChild("reopen_button")
	self.withdrawButton = self.GetChild("tax_adjustment_button")
	self.closeButton = self.GetChild("shop_close_button")
	self.saleButton = self.GetChild("shop_sales_button")

	self.sandglassIcon = self.GetChild("sandglass_icon")
	if app.ENABLE_PRIVATE_SHOP_CHEQUE:
		self.chequeIcon = self.GetChild("cheque_icon")
	self.goldIcon = self.GetChild("gold_icon")

	self.item_sale_group = self.GetChild("ItemSaleGroup")
	self.scroll_bar = self.GetChild("ItemSaleScrollBar")

	self.board.SetCloseEvent(Callable(self, "Close"))

	self.sandglassIcon.SetEvent(Callable(self, "__IconToolTip"), "mouse_over_in", "TIME")
	self.sandglassIcon.SetEvent(Callable(self, "__IconToolTip"), "mouse_over_out", "TIME")

	if app.ENABLE_PRIVATE_SHOP_CHEQUE and self.chequeIcon:
		self.chequeIcon.SetEvent(Callable(self, "__IconToolTip"), "mouse_over_in", "CHEQUE")
		self.chequeIcon.SetEvent(Callable(self, "__IconToolTip"), "mouse_over_out", "CHEQUE")

	self.goldIcon.SetEvent(Callable(self, "__IconToolTip"), "mouse_over_in", "GOLD")
	self.goldIcon.SetEvent(Callable(self, "__IconToolTip"), "mouse_over_out", "GOLD")

	self.modifyButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("MODIFY"))
	self.modifyButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.modifyButton.SetEvent(Callable(self, "__OnClickModifyPrivateShop"))

	self.withdrawButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("WITHDRAW"))
	self.withdrawButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.withdrawButton.SetEvent(Callable(self, "__OnClickWithdrawPrivateShop"))

	self.reopenButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("REOPEN"))
	self.reopenButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.reopenButton.SetEvent(Callable(self, "__OnClickOpenPrivateShop"))

	self.closeButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("CLOSE"))
	self.closeButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.closeButton.SetEvent(Callable(self, "__OnClickClosePrivateShop"))

	self.saleButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("SALE_ITEM"))
	self.saleButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.saleButton.SetEvent(Callable(self, "__OnClickViewSaleButton"))

	self.titleButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("CHANGE_TITLE"))
	self.titleButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.titleButton.SetEvent(Callable(self, "__OpenTitleChangeDialog"))

	self.decoButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("DECORATE"))
	self.decoButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.decoButton.SetEvent(Callable(self, "__OnClickDecoPrivateShop"))

	self.locationButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("LOCATION"))
	self.locationButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.locationButton.SetEvent(Callable(self, "__OnClickWarpPrivateShop"))

	self.scroll_bar.SetScrollStep(0.15)
	self.scroll_bar.SetScrollEvent(Callable(self, "__OnScrollResultList"))

	for i in range(privateShop.PRIVATE_SHOP_PAGE_MAX_NUM):
		self.privateShopTab[i].SetEvent(Callable(self, "SetPrivateShopPage").bind(i))

	self.itemSlot.SetSelectItemSlotEvent(Callable(self, "OnSelectItemSlot"))
	self.itemSlot.SetSelectEmptySlotEvent(Callable(self, "OnSelectEmptySlot"))
	self.itemSlot.SetUnselectItemSlotEvent(Callable(self, "OnUnselectItemSlot"))
	self.itemSlot.SetOverInItemEvent(Callable(self, "__OnOverInItem"))
	self.itemSlot.SetOverOutItemEvent(Callable(self, "__OnOverOutItem"))

	self.toolTip = uiToolTip.ToolTip.new()
	self.toolTip.HideToolTip()

	self.questionDialog = uiCommon.QuestionDialog.new()
	self.questionDialog.Hide()
	self.priceInputDialog = uiCommon.PrivateShopPriceInputDialog.new()

	self.CreateSaleItemSlots()
	self.SetPrivateShopPage(0)

	self.decoDialog = PrivateShopDecorationDialog.new()
	self.decoDialog.BindPrivateShopWindow(self)
	self.decoDialog.Hide()


# uiprivateshop.py:588 PrivateShopPanel.CreateSaleItemSlots
func CreateSaleItemSlots():
	var yPos = 21
	for i in range(MAX_SALE_ITEM_COUNT):
		var itemSlotButton = ui.Button_.new()
		itemSlotButton.SetParent(self.item_sale_group)
		itemSlotButton.SetPosition(0, yPos)
		itemSlotButton.SetUpVisual("d:/ymir work/ui/game/premium_private_shop/shop_sale_slot_default.sub")
		itemSlotButton.SetOverVisual("d:/ymir work/ui/game/premium_private_shop/shop_sale_slot_over.sub")
		itemSlotButton.SetDownVisual("d:/ymir work/ui/game/premium_private_shop/shop_sale_slot_over.sub")
		itemSlotButton.SetShowToolTipEvent(Callable(self, "__OnOverInItem").bind(i))
		itemSlotButton.SetHideToolTipEvent(Callable(self, "__OnOverOutItem"))

		var itemNameText = ui.TextLine_.new()
		itemNameText.SetParent(itemSlotButton)
		itemNameText.SetPosition(5, 2)
		itemNameText.SetText("Item Name Text")
		itemNameText.Show()

		var dateText = ui.TextLine_.new()
		dateText.SetParent(itemSlotButton)
		dateText.SetPosition(175, 2)
		dateText.SetText("Date Text")
		dateText.Show()

		itemSlotButton.Hide()
		yPos += itemSlotButton.GetHeight() + 1

		self.saleItemSlotList.append(itemSlotButton)
		self.saleItemList.append([itemNameText, dateText])


# uiprivateshop.py:622 PrivateShopPanel.BindInterfaceClass
func BindInterfaceClass(p_interface):
	self.interface = p_interface


# uiprivateshop.py:625 PrivateShopPanel.BindInventoryClass
func BindInventoryClass(inventory):
	self.wndInventory = inventory


# uiprivateshop.py:628 PrivateShopPanel.BindDragonSoulInventoryClass
func BindDragonSoulInventoryClass(dragonSoulInventory):
	self.wndDragonSoulInventory = dragonSoulInventory


# uiprivateshop.py:631 PrivateShopPanel.BindSpecialInventoryClass
func BindSpecialInventoryClass(specialInventory):
	self.wndSpecialInventory = specialInventory


# uiprivateshop.py:634 PrivateShopPanel.SetItemToolTip
func SetItemToolTip(tooltipItem):
	self.toolTipItem = tooltipItem


# uiprivateshop.py:637 PrivateShopPanel.Destroy
func Destroy():
	self.ClearDictionary()
	if self.questionDialog:
		self.questionDialog.Destroy()
	self.privateShopTab = []
	self.selectedItemPos = -1
	self.checkinSrcPos = -1
	self.checkinSrcWindow = -1
	self.checkinDstPos = -1
	self.lastModifyTime = 0
	self.buildTitle = ""
	self.itemStockDict = {}
	self.shopAppearance = 0
	self.titleAppearance = 0
	self.grids = []
	self.toolTip = null
	self.toolTipItem = null
	self.interface = null
	self.wndInventory = null
	self.wndDragonSoulInventory = null
	self.wndSpecialInventory = null
	self.questionDialog = null
	self.priceInputDialog = null
	self.inputDialog = null
	self.decoDialog = null


# uiprivateshop.py:666 PrivateShopPanel.__GetSlotLocalPosition
func __GetSlotLocalPosition(slotIndex):
	var lpos = self.itemSlot.GetLocalPosition()
	var index = 0
	for i in range(privateShop.PRIVATE_SHOP_HEIGHT):
		for j in range(privateShop.PRIVATE_SHOP_WIDTH):
			if index == slotIndex:
				return [lpos[0] + j * 32, lpos[1] + i * 32]
			index += 1
	return [-1, -1]


# uiprivateshop.py:679 PrivateShopPanel.__RepositionPriceInputDlg
func __RepositionPriceInputDlg(localSlotIndex):
	var gpos = self.GetGlobalPosition()
	var spos = self.__GetSlotLocalPosition(localSlotIndex)
	var priceBoardWidth = self.priceInputDialog.GetWidth()
	var privateShopWidth = self.GetWidth()
	var lx = int((privateShopWidth - priceBoardWidth) / 2)
	var priceBoardHeight = self.priceInputDialog.GetHeight()
	var ly = spos[1]
	if localSlotIndex >= int(privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM / 2):
		ly -= (priceBoardHeight + 16)
	else:
		ly += 36
	self.priceInputDialog.SetPosition(gpos[0] + lx, gpos[1] + ly)


# uiprivateshop.py:701 PrivateShopPanel.__IsLockedSlot
func __IsLockedSlot(slotIndex):
	if not app.ENABLE_PRIVATE_SHOP_LOCKED_SLOTS:
		return false
	if slotIndex >= privateShop.GetUnlockedSlots() + privateShop.PRIVATE_SHOP_LOCKED_SLOT_MAX_NUM:
		return true
	return false


# uiprivateshop.py:710 PrivateShopPanel.Open
func Open():
	self.ClearBuildInfo()
	self.SetPrivateShopPage(0)
	self.RefreshWindow()
	self.Refresh()
	self.Show()
	self.SetTop()
	self.titleButtonFlash.Hide()

	if privateShop.IsMainPlayerPrivateShop():
		if privateShop.GetMyState() == privateShop.STATE_MODIFY or self.mode == MODE_BUILD:
			if self.interface:
				self.interface.SetOnTopWindow(player.ON_TOP_WND_PRIVATE_SHOP)
				self.interface.RefreshMarkInventoryBag()

		if privateShop.GetMyState() == privateShop.STATE_MODIFY:
			if not privateShop.IsMarketItemPriceDataLoaded():
				net.SendPrivateShopMarketItemPriceDataReq()

		if self.mode == MODE_BUILD:
			if self.buildTitle == "":
				self.titleButtonFlash.Show()


# uiprivateshop.py:744 PrivateShopPanel.RequestOpen
func RequestOpen():
	if self.IsShow() and privateShop.IsMainPlayerPrivateShop():
		return false
	net.SendOpenPrivateShopPanelPacket()
	return true


# uiprivateshop.py:752 PrivateShopPanel.ClearBuildInfo
func ClearBuildInfo():
	if self.itemStockDict.size() > 0 and self.wndInventory:
		for privatePos in self.itemStockDict.keys():
			var pair = self.itemStockDict[privatePos]
			var itemSlotPos = pair[1]
			var itemInvenPage = int(itemSlotPos) / int(player.INVENTORY_PAGE_SIZE)
			if self.wndInventory.GetInventoryPageIndex() == itemInvenPage:
				self.wndInventory.wndItem.SetCanMouseEventSlot(itemSlotPos)

	if self.mode == MODE_DECO:
		self.__OnClickDecoPrivateShop()
		self.__OnOverOutButton()

	self.itemStockDict = {}
	self.buildTitle = ""
	self.shopAppearance = 0
	self.titleAppearance = 0
	self.buildMode = BUILD_DEFAULT
	privateShop.ClearPrivateShopStock()


# uiprivateshop.py:777 PrivateShopPanel.Close
func Close(bSendServer = true):
	if self.questionDialog:
		self.questionDialog.Close()
	if self.decoDialog and self.decoDialog.IsShow():
		self.decoDialog.Close()
	if self.selectedItemPos >= 0:
		self.CancelInputPrice()
	if self.checkinDstPos >= 0:
		self.CancelItemCheckin()

	self.lastModifyTime = 0

	if self.IsShow() and bSendServer:
		if privateShop.IsMainPlayerPrivateShop():
			net.SendClosePrivateShopPanelPacket()
		else:
			net.SendPrivateShopEndPacket()

	self.Hide()
	self.ClearBuildInfo()

	if self.mode == MODE_DECO:
		self.mode = MODE_BUILD

	if self.interface:
		self.interface.SetOnTopWindow(player.ON_TOP_WND_NONE)
		self.interface.RefreshMarkInventoryBag()


# uiprivateshop.py:808 PrivateShopPanel.OnTop
func OnTop():
	if self.interface and privateShop.IsMainPlayerPrivateShop() and (privateShop.GetMyState() == privateShop.STATE_MODIFY or self.mode == MODE_BUILD):
		self.interface.SetOnTopWindow(player.ON_TOP_WND_PRIVATE_SHOP)
		self.interface.RefreshMarkInventoryBag()


# uiprivateshop.py:813 PrivateShopPanel.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uiprivateshop.py:817 PrivateShopPanel.__GetShopNoticeText
func __GetShopNoticeText(state):
	if state == privateShop.STATE_CLOSED:
		return uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_NOTICE_NONE")
	elif state == privateShop.STATE_OPEN:
		return uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_NOTICE_OPEN")
	elif state == privateShop.STATE_MODIFY:
		return uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_NOTICE_MODIFY")
	return uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_NOTICE_NONE")


# uiprivateshop.py:829 PrivateShopPanel.Refresh
func Refresh():
	var title = ""
	if privateShop.IsMainPlayerPrivateShop():
		if self.mode == MODE_DEFAULT or self.mode == MODE_SALE_ITEM:
			title = privateShop.GetMyTitle()
		elif self.mode == MODE_BUILD or self.mode == MODE_DECO:
			title = self.buildTitle
	else:
		title = privateShop.GetTitle()
	self.titleText.SetText(str(title))

	var notice = ""
	if privateShop.IsMainPlayerPrivateShop():
		notice = self.__GetShopNoticeText(privateShop.GetMyState())
	else:
		notice = self.__GetShopNoticeText(privateShop.GetState())
	self.shopNoticeText.SetText(str(notice))

	var premiumTime = privateShop.GetPremiumTime()
	var remainingTime = premiumTime - app.GetGlobalTimeStamp()
	if remainingTime > 0:
		self.remainTimeText.SetText(localeInfo.SecondToDHM(remainingTime))
	else:
		self.remainTimeText.SetText(localeInfo.Get("PREMIUM_PRIVATE_SHOP_TIME_EXPIRED"))

	var gold = privateShop.GetGold()
	var cheque = privateShop.GetCheque()
	if self.mode == MODE_BUILD:
		var worth = self.__GetPrivateShopWorth()
		gold = worth[0]
		cheque = worth[1]

	self.goldText.SetText(localeInfo.NumberToMoneyStringNoUnit(gold))
	if app.ENABLE_PRIVATE_SHOP_CHEQUE and self.chequeText:
		self.chequeText.SetText(localeInfo.NumberToMoneyStringNoUnit(cheque))

	for i in range(privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM):
		var slotIndex = self.__LocalPosToGlobalPos(i)
		self.itemSlot.ClearSlot(i)

		if self.__IsLockedSlot(slotIndex):
			self.itemSlot.SetItemSlot(i, 0, 0)
			self.itemSlot.SetCoverButton(i, uiPrivateShop.LOCKED_SLOT_PATH, uiPrivateShop.LOCKED_SLOT_PATH, uiPrivateShop.LOCKED_SLOT_PATH, uiPrivateShop.LOCKED_SLOT_PATH, true, true)
			self.itemSlot.SetAlwaysRenderCoverButton(i)
			continue

		if self.mode == MODE_DEFAULT:
			var itemCount = privateShop.GetItemCount(slotIndex)
			if itemCount <= 1:
				itemCount = 0
			self.itemSlot.SetItemSlot(i, privateShop.GetItemVnum(slotIndex), itemCount)
		elif self.mode == MODE_BUILD:
			if not self.itemStockDict.has(slotIndex):
				continue
			var pair = self.itemStockDict[slotIndex]
			var itemCount = player.GetItemCount(pair[0], pair[1])
			if itemCount <= 1:
				itemCount = 0
			self.itemSlot.SetItemSlot(i, player.GetItemIndex(pair[0], pair[1]), itemCount)

	self.itemSlot.RefreshSlot()

	for i in range(MAX_SALE_ITEM_COUNT):
		if i >= privateShop.GetSaleItemMaxCount() or self.mode != MODE_SALE_ITEM:
			self.saleItemSlotList[i].Hide()
			continue

		var item_id = i + self.firstSlotIndex
		var saleItem = privateShop.GetSaleItem(item_id)
		var texts = self.saleItemList[i]
		texts[0].SetText(str(saleItem[0]))
		texts[1].SetText(localeInfo.GetDateFormat(saleItem[1]))
		self.saleItemSlotList[i].Show()

	self.RefreshLockedSlot()

	if self.mode == MODE_DEFAULT or self.mode == MODE_BUILD:
		self.RefreshGrid()


# uiprivateshop.py:928 PrivateShopPanel.RefreshWindow
func RefreshWindow():
	var page_count = 0
	if privateShop.IsMainPlayerPrivateShop():
		page_count = privateShop.GetMyPageCount()
	else:
		page_count = self.__GetPrivateShopMaxPage()
		self.mode = MODE_DEFAULT

	if privateShop.IsMainPlayerPrivateShop():
		if self.mode == MODE_DEFAULT and page_count <= 0:
			self.mode = MODE_BUILD
		elif (self.mode == MODE_BUILD or self.mode == MODE_DECO) and page_count > 0:
			self.mode = MODE_DEFAULT

		self.button_group.Show()

		if self.mode == MODE_BUILD:
			self.itemSlot.Show()
			self.information_group.Show()
			self.item_sale_group.Hide()
			self.render_title.Hide()
			self.render_title_text.Hide()

			self.decoButton.Show()
			self.modifyButton.Hide()
			self.withdrawButton.Hide()
			self.reopenButton.Show()
			self.closeButton.Hide()
			self.saleButton.Show()

			self.decoButton.Enable()
			self.modifyButton.Disable()
			self.withdrawButton.Disable()
			self.reopenButton.Enable()
			self.closeButton.Disable()
			self.saleButton.Enable()
			self.titleButton.Enable()

			for slot in self.saleItemSlotList:
				slot.Hide()

			if self.GetBuildMode() == BUILD_DEFAULT:
				self.tab_button_group.Hide()
				page_count = 1
			elif self.GetBuildMode() == BUILD_PREMIUM:
				self.tab_button_group.Show()
				page_count = privateShop.PRIVATE_SHOP_PAGE_MAX_NUM

		elif self.mode == MODE_DECO:
			self.tab_button_group.Hide()
			self.itemSlot.Hide()
			self.information_group.Hide()
			self.item_sale_group.Hide()
			self.render_title.Show()
			self.render_title_text.Show()

			self.decoButton.Show()
			self.modifyButton.Hide()
			self.withdrawButton.Hide()
			self.reopenButton.Show()
			self.closeButton.Hide()
			self.saleButton.Show()

			self.decoButton.Enable()
			self.modifyButton.Disable()
			self.withdrawButton.Disable()
			self.reopenButton.Enable()
			self.closeButton.Disable()
			self.saleButton.Disable()
			self.titleButton.Enable()

			for slot in self.saleItemSlotList:
				slot.Hide()

			if self.GetBuildMode() == BUILD_DEFAULT:
				page_count = 1
			elif self.GetBuildMode() == BUILD_PREMIUM:
				page_count = privateShop.PRIVATE_SHOP_PAGE_MAX_NUM

		elif self.mode == MODE_DEFAULT:
			self.itemSlot.Show()
			self.information_group.Show()
			self.item_sale_group.Hide()
			self.render_title.Hide()
			self.render_title_text.Hide()

			self.decoButton.Hide()
			self.modifyButton.Show()
			self.withdrawButton.Show()
			self.reopenButton.Hide()
			self.closeButton.Show()
			self.saleButton.Show()

			self.decoButton.Disable()
			self.modifyButton.Enable()
			self.withdrawButton.Enable()
			self.reopenButton.Enable()
			self.closeButton.Enable()
			self.titleButton.Enable()
			self.saleButton.Enable()

			for slot in self.saleItemSlotList:
				slot.Hide()

			if page_count <= 1:
				self.tab_button_group.Hide()
			else:
				self.tab_button_group.Show()

		elif self.mode == MODE_SALE_ITEM:
			self.itemSlot.Hide()
			self.tab_button_group.Hide()
			self.information_group.Hide()
			self.item_sale_group.Show()
			self.render_title.Hide()
			self.render_title_text.Hide()

			self.decoButton.Disable()
			self.modifyButton.Disable()
			self.withdrawButton.Disable()
			self.reopenButton.Disable()
			self.closeButton.Disable()
			self.titleButton.Disable()
			self.saleButton.Enable()

			for slot in self.saleItemSlotList:
				slot.Show()

			var saleMax = privateShop.GetSaleItemMaxCount()
			if saleMax > MAX_SALE_ITEM_COUNT:
				var step = max(0.02, 1.0 / float(saleMax))
				self.scroll_bar.SetScrollStep(step)
				self.scroll_bar.SetMiddleBarSize(float(MAX_SALE_ITEM_COUNT) / float(saleMax))
				self.scroll_bar.Show()
			else:
				self.scroll_bar.Hide()

		self.background_group.Show()
		var window_height = uiPrivateShop.WINDOW_HEIGHT
		if page_count <= 1:
			self.information_group.SetPosition(uiPrivateShop.INFORMATION_GROUP_X, uiPrivateShop.INFORMATION_GROUP_Y - int(uiPrivateShop.TAB_BUTTON_Y_DELTA / 2))
		else:
			self.information_group.SetPosition(uiPrivateShop.INFORMATION_GROUP_X, uiPrivateShop.INFORMATION_GROUP_Y)

		self.board.SetSize(uiPrivateShop.WINDOW_WIDTH, window_height)
		self.SetSize(uiPrivateShop.WINDOW_WIDTH, window_height)
	else:
		self.information_group.Hide()
		self.button_group.Hide()
		self.scroll_bar.Hide()
		self.background_group.Hide()
		self.item_sale_group.Hide()
		self.render_title.Hide()
		self.render_title_text.Hide()
		self.itemSlot.Show()

		if page_count <= 1:
			self.tab_button_group.Hide()
		else:
			self.tab_button_group.Show()

		var window_height = uiPrivateShop.SHOP_WINDOW_HEIGHT
		if page_count <= 1:
			window_height -= uiPrivateShop.TAB_BUTTON_Y_DELTA

		self.board.SetSize(uiPrivateShop.WINDOW_WIDTH, window_height)
		self.SetSize(uiPrivateShop.WINDOW_WIDTH, window_height)


# uiprivateshop.py:1121 PrivateShopPanel.RefreshGrid
func RefreshGrid():
	for i in range(privateShop.PRIVATE_SHOP_PAGE_MAX_NUM):
		self.grids[i].reset()

	for i in range(privateShop.PRIVATE_SHOP_HOST_ITEM_MAX_NUM):
		var pg = int(i / privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM)
		if self.__IsLockedSlot(i):
			var grid_pos = i - pg * privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM
			self.grids[pg].put(grid_pos, 1, 1)

	for i in range(privateShop.PRIVATE_SHOP_HOST_ITEM_MAX_NUM):
		var pg = int(i / privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM)
		var item_vnum = -1

		if self.mode == MODE_DEFAULT:
			var itemCount = privateShop.GetItemCount(i)
			if itemCount <= 0:
				continue
			item_vnum = privateShop.GetItemVnum(i)
		elif self.mode == MODE_BUILD:
			if not self.itemStockDict.has(i):
				continue
			var pair = self.itemStockDict[i]
			item_vnum = player.GetItemIndex(pair[0], pair[1])

		if item_vnum <= 0:
			continue

		item.SelectItem(item_vnum)
		var sz = item.GetItemSize()
		var grid_pos = i - pg * privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM
		self.grids[pg].put(grid_pos, sz[0], sz[1])


# uiprivateshop.py:1161 PrivateShopPanel.GetBuildMode
func GetBuildMode():
	return BUILD_PREMIUM


# uiprivateshop.py:1164 PrivateShopPanel.SetPremiumBuildMode
func SetPremiumBuildMode():
	self.buildMode = BUILD_PREMIUM
	if self.mode != MODE_DECO:
		self.__OnClickDecoPrivateShop()
		if self.toolTip and self.toolTip.IsShow():
			self.toolTip.ClearToolTip()


# uiprivateshop.py:1173 PrivateShopPanel.SetBuildMode
func SetBuildMode(p_buildMode):
	self.buildMode = p_buildMode


# uiprivateshop.py:1176 PrivateShopPanel.SetPrivateShopPage
func SetPrivateShopPage(p_page):
	self.page = p_page
	for tab in self.privateShopTab:
		tab.SetUp()
	if p_page >= 0 and p_page < self.privateShopTab.size():
		self.privateShopTab[p_page].Down()
	self.Refresh()


# uiprivateshop.py:1186 PrivateShopPanel.__OnClickModifyPrivateShop
func __OnClickModifyPrivateShop():
	if self.mode != MODE_DEFAULT:
		return
	if self.questionDialog.IsShow():
		return
	if not privateShop.IsMainPlayerPrivateShop():
		return

	var remainingTime = app.GetGlobalTimeStamp() - self.lastModifyTime
	if remainingTime > 1:
		net.SendModifyPrivateShopPacket()
		self.lastModifyTime = app.GetGlobalTimeStamp() + 1
	else:
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_MODIFY_STATE_OPEN_FAIL_TIME"))


# uiprivateshop.py:1203 PrivateShopPanel.__OnClickWithdrawPrivateShop
func __OnClickWithdrawPrivateShop():
	if self.questionDialog.IsShow():
		return
	if not privateShop.IsMainPlayerPrivateShop():
		return

	self.questionDialog.SetText(localeInfo.Get("PREMIUM_PRIVATE_SHOP_WITHDRAW_QUESTIONG"))
	self.questionDialog.SetAcceptEvent(Callable(self, "__ShopWithdrawAnswer").bind(true))
	self.questionDialog.SetCancelEvent(Callable(self, "__ShopWithdrawAnswer").bind(false))
	self.questionDialog.Open()


# uiprivateshop.py:1215 PrivateShopPanel.__ShopWithdrawAnswer
func __ShopWithdrawAnswer(answer):
	self.questionDialog.Close()
	if answer:
		if app.ENABLE_PRIVATE_SHOP_CHEQUE:
			pass # Defect (latent, ADR-0008): player.GetCheque and constInfo.CHEQUE_MAX do not exist in Reference client.
		net.SendWithdrawPrivateShopPacket()


# uiprivateshop.py:1232 PrivateShopPanel.__OnClickClosePrivateShop
func __OnClickClosePrivateShop():
	if self.questionDialog.IsShow():
		return
	if not privateShop.IsMainPlayerPrivateShop():
		return

	self.questionDialog.SetText(localeInfo.Get("PREMIUM_PRIVATE_SHOP_CLOSE_QUESTIONG"))
	self.questionDialog.SetAcceptEvent(Callable(self, "__ShopCloseAnswer").bind(true))
	self.questionDialog.SetCancelEvent(Callable(self, "__ShopCloseAnswer").bind(false))
	self.questionDialog.Open()


# uiprivateshop.py:1244 PrivateShopPanel.__ShopCloseAnswer
func __ShopCloseAnswer(answer):
	self.questionDialog.Close()
	if answer:
		net.SendClosePrivateShopPacket()


# uiprivateshop.py:1250 PrivateShopPanel.__OnClickViewSaleButton
func __OnClickViewSaleButton():
	if self.mode == MODE_DEFAULT or self.mode == MODE_BUILD:
		self.mode = MODE_SALE_ITEM
		self.saleButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("DEFAULT_WINDOW"))
		self.__OnOverInButton("DEFAULT_WINDOW")
		self.saleButton.SetUpVisual(uiPrivateShop.ROOT_PATH + "return_home_button_default.sub")
		self.saleButton.SetOverVisual(uiPrivateShop.ROOT_PATH + "return_home_button_over.sub")
		self.saleButton.SetDownVisual(uiPrivateShop.ROOT_PATH + "return_home_button_down.sub")
	elif self.mode == MODE_SALE_ITEM:
		if privateShop.GetMyPageCount():
			self.mode = MODE_DEFAULT
		else:
			self.mode = MODE_BUILD
		self.saleButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("SALE_ITEM"))
		self.__OnOverInButton("SALE_ITEM")
		self.saleButton.SetUpVisual(uiPrivateShop.ROOT_PATH + "sale_button_default.sub")
		self.saleButton.SetOverVisual(uiPrivateShop.ROOT_PATH + "sale_button_over.sub")
		self.saleButton.SetDownVisual(uiPrivateShop.ROOT_PATH + "sale_button_down.sub")

	self.RefreshWindow()
	self.Refresh()


# uiprivateshop.py:1283 PrivateShopPanel.__OnClickDecoPrivateShop
func __OnClickDecoPrivateShop():
	if self.mode != MODE_BUILD and self.mode != MODE_DECO:
		return

	if app.ENABLE_PRIVATE_SHOP_BUNDLE_REQ:
		if self.GetBuildMode() != BUILD_PREMIUM:
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_NO_PREMIUM_BUNDLE_ITEM"))
			return

	if self.mode == MODE_BUILD:
		self.mode = MODE_DECO
		self.decoButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("DEFAULT_WINDOW"))
		self.__OnOverInButton("DEFAULT_WINDOW")
		self.decoButton.SetUpVisual(uiPrivateShop.ROOT_PATH + "return_home_button_default.sub")
		self.decoButton.SetOverVisual(uiPrivateShop.ROOT_PATH + "return_home_button_over.sub")
		self.decoButton.SetDownVisual(uiPrivateShop.ROOT_PATH + "return_home_button_down.sub")
		self.decoDialog.Open()
		self.decoDialog.AdjustPosition()
		self.RefreshWindow()
	elif self.mode == MODE_DECO:
		self.mode = MODE_BUILD
		self.decoButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("DECORATE"))
		self.__OnOverInButton("DECORATE")
		self.decoButton.SetUpVisual(uiPrivateShop.ROOT_PATH + "deco_button_default.sub")
		self.decoButton.SetOverVisual(uiPrivateShop.ROOT_PATH + "deco_button_over.sub")
		self.decoButton.SetDownVisual(uiPrivateShop.ROOT_PATH + "deco_button_down.sub")
		self.decoDialog.Hide()
		self.RefreshWindow()


# uiprivateshop.py:1327 PrivateShopPanel.__OnClickOpenPrivateShop
func __OnClickOpenPrivateShop():
	var page_count = 1

	if app.ENABLE_PRIVATE_SHOP_BUILD_LIMITATIONS:
		if not self.__CanBuildPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_BUILD_RESTRICTED"))
			return

	if app.ENABLE_PRIVATE_SHOP_BUNDLE_REQ:
		if self.GetBuildMode() == BUILD_PREMIUM:
			page_count = privateShop.PRIVATE_SHOP_PAGE_MAX_NUM
		else:
			self.shopAppearance = 0
			self.titleAppearance = 0
	else:
		page_count = privateShop.PRIVATE_SHOP_PAGE_MAX_NUM

	if self.buildTitle.length() < privateShop.TITLE_MIN_LEN:
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_SHORT_TITLE"))
		return

	privateShop.BuildPrivateShop(self.buildTitle, self.shopAppearance, self.titleAppearance, page_count)


# uiprivateshop.py:1362 PrivateShopPanel.__OnClickWarpPrivateShop
func __OnClickWarpPrivateShop():
	if not privateShop.IsMainPlayerPrivateShop():
		return
	net.SendPrivateShopWarpRequest()


# uiprivateshop.py:1368 PrivateShopPanel.OpenBuyItemDialog
func OpenBuyItemDialog(slotPos):
	if self.questionDialog.IsShow():
		return

	var itemVnum = privateShop.GetItemVnum(slotPos)
	var goldPrice = privateShop.GetItemPrice(slotPos)
	var chequePrice = privateShop.GetChequeItemPrice(slotPos)
	var itemCount = privateShop.GetItemCount(slotPos)

	item.SelectItem(itemVnum)
	var itemName = item.GetItemName()

	if app.ENABLE_PRIVATE_SHOP_CHEQUE:
		pass # Defect (latent, ADR-0008): 4-arg localeInfo.DO_YOU_BUY_ITEM does not exist in Reference client.
	self.questionDialog.SetText(localeInfo.DO_YOU_BUY_ITEM(itemName, itemCount, localeInfo.NumberToMoneyStringNoUnit(goldPrice)))

	self.questionDialog.SetAcceptEvent(Callable(self, "__BuyItemAnswer").bind(true))
	self.questionDialog.SetCancelEvent(Callable(self, "__BuyItemAnswer").bind(false))
	self.selectedItemPos = slotPos
	self.LockPrivateShopSlot(slotPos)
	self.questionDialog.Open()


# uiprivateshop.py:1393 PrivateShopPanel.__BuyItemAnswer
func __BuyItemAnswer(answer):
	if answer:
		net.SendPrivateShopBuyPacket(self.selectedItemPos)
	self.UnlockPrivateShopSlot(self.selectedItemPos)
	self.selectedItemPos = -1
	self.questionDialog.Close()


# uiprivateshop.py:1401 PrivateShopPanel.__OpenTitleChangeDialog
func __OpenTitleChangeDialog():
	if self.inputDialog:
		return
	if not privateShop.IsMainPlayerPrivateShop():
		return
	if app.ENABLE_PRIVATE_SHOP_BUILD_LIMITATIONS:
		if not self.__CanBuildPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_BUILD_RESTRICTED"))
			return

	self.inputDialog = uiCommon.InputDialog.new()
	self.inputDialog.SetTitle(localeInfo.Get("PRIVATE_SHOP_INPUT_NAME_DIALOG_TITLE"))
	self.inputDialog.SetMaxLength(privateShop.TITLE_MAX_LEN)
	self.inputDialog.SetAcceptEvent(Callable(self, "__ChangePrivateShopTitleAnswer").bind(true))
	self.inputDialog.SetCancelEvent(Callable(self, "__ChangePrivateShopTitleAnswer").bind(false))
	self.inputDialog.Open()


# uiprivateshop.py:1420 PrivateShopPanel.__ChangePrivateShopTitleAnswer
func __ChangePrivateShopTitleAnswer(answer):
	if answer:
		var title = str(self.inputDialog.GetText())
		if title.is_empty():
			return
		if title.length() < privateShop.TITLE_MIN_LEN:
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_SHORT_TITLE"))
			return

		if self.mode == MODE_DEFAULT:
			net.SendTitleChangePrivateShopPacket(title)
		elif self.mode == MODE_BUILD or self.mode == MODE_DECO:
			self.buildTitle = title
			self.render_title_text.SetText(title)
			self.titleButtonFlash.Hide()
			self.Refresh()

	self.inputDialog.Close()
	self.inputDialog = null


# uiprivateshop.py:1446 PrivateShopPanel.OpenUnlockSlotDialog
func OpenUnlockSlotDialog(keyPos):
	if self.questionDialog.IsShow():
		return
	if not privateShop.IsMainPlayerPrivateShop():
		return

	self.selectedItemPos = keyPos
	self.UnlockPrivateShopSlot(self.selectedItemPos)

	self.questionDialog.SetText(localeInfo.Get("PREMIUM_PRIVATE_SHOP_LOCKED_SLOT_QUESTION"))
	self.questionDialog.SetAcceptEvent(Callable(self, "__UnlockSlotAnswer").bind(true))
	self.questionDialog.SetCancelEvent(Callable(self, "__UnlockSlotAnswer").bind(false))
	self.questionDialog.Open()


# uiprivateshop.py:1461 PrivateShopPanel.__UnlockSlotAnswer
func __UnlockSlotAnswer(answer):
	if answer:
		net.SendPrivateShopSlotUnlockRequest(self.selectedItemPos)
	self.UnlockPrivateShopSlot(self.selectedItemPos)
	self.selectedItemPos = -1
	self.questionDialog.Close()


# uiprivateshop.py:1470 PrivateShopPanel.__IconToolTip
func __IconToolTip(ev, icon):
	if not self.toolTip:
		return
	self.toolTip.ClearToolTip()
	if ev == "mouse_over_in":
		if not privateShop.IsMainPlayerPrivateShop():
			return
		var text = ""
		if icon == "TIME":
			text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_REMAIN_TEXT_ICON"))
		elif icon == "GOLD":
			text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_YANG_ICON"))
		elif icon == "CHEQUE":
			text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_WON_ICON"))
		self.toolTip.SetThinBoardSize(text.length() * 4 + 50, 10)
		self.toolTip.AppendTextLine(text, self.toolTip.SPECIAL_TITLE_COLOR)
		self.toolTip.ShowToolTip()
	elif ev == "mouse_over_out":
		self.toolTip.HideToolTip()


# uiprivateshop.py:1496 PrivateShopPanel.__OnOverInButton
func __OnOverInButton(button):
	if not privateShop.IsMainPlayerPrivateShop() or not self.toolTip:
		return

	self.toolTip.ClearToolTip()
	var text = ""
	if button == "MODIFY":
		text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_MODIFY_BUTTON"))
	elif button == "WITHDRAW":
		text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_TAX_ADJUSTMENT_BUTTON"))
	elif button == "REOPEN":
		text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_REOPEN_BUTTON"))
	elif button == "CLOSE":
		text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_SHOP_CLOSE_BUTTON"))
	elif button == "CHANGE_TITLE":
		text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_SHOP_RENAME_BUTTON"))
	elif button == "SALE_ITEM":
		text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_SHOP_SALE_BUTTON"))
	elif button == "DEFAULT_WINDOW":
		text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_TITLE"))
	elif button == "DECORATE":
		text = str(uiScriptLocale.Get("PREMIUM_PRIVATE_SHOP_DECO_BUTTON"))
	elif button == "LOCATION":
		if self.mode != MODE_BUILD:
			var loc = privateShop.GetLocation()
			var mapInfo = background.GlobalPositionToMapInfo(loc[0], loc[1])
			var mapName = mapInfo[0]
			var zoneDict = localeInfo.Get("MINIMAP_ZONE_NAME_DICT")
			var localeMapName = zoneDict.get(mapName, "") if zoneDict is Dictionary else ""
			if localeMapName != "":
				var xPos = int(loc[0] - mapInfo[1]) / 100
				var yPos = int(loc[1] - mapInfo[2]) / 100
				text = str(localeInfo.Get("PREMIUM_PRIVATE_SHOP_POSITION")) % [localeMapName, xPos, yPos, loc[2]]
				self.toolTip.SetThinBoardSize(str(localeInfo.Get("PREMIUM_PRIVATE_SHOP_HYPERLINK_HELP_TOOLTIP")).length() * 3 + 50, 10)
				self.toolTip.AppendTextLine(text, self.toolTip.TITLE_COLOR)
				self.toolTip.AppendSpace(3)
				self.toolTip.AppendTextLine(localeInfo.Get("PREMIUM_PRIVATE_SHOP_WARP_HELP_TOOLTIP"))
				var worth = self.__GetPrivateShopWorth()
				self.toolTip.AppendSpace(3)
				self.toolTip.AppendTextLine(localeInfo.Get("PREMIUM_PRIVATE_SHOP_TOTAL_WORTH"), self.toolTip.TITLE_COLOR)
				self.toolTip.AppendSpace(1)
				self.toolTip.AppendTextLine(localeInfo.NumberToMoneyString(worth[0]), grp.GenerateColor(1.0, 0.7843, 0.0, 1.0))
				if app.ENABLE_PRIVATE_SHOP_CHEQUE and worth[1] > 0:
					self.toolTip.AppendTextLine(str(worth[1]) + " " + str(localeInfo.Get("CHEQUE_SYSTEM_UNIT_WON")), grp.GenerateColor(0.0, 0.8470, 1.0, 1.0))
				self.toolTip.ShowToolTip()
		return

	self.toolTip.SetThinBoardSize(text.length() * 4 + 50, 10)
	self.toolTip.AppendTextLine(text, self.toolTip.SPECIAL_TITLE_COLOR)
	self.toolTip.ShowToolTip()


# uiprivateshop.py:1566 PrivateShopPanel.__OnOverOutButton
func __OnOverOutButton():
	if self.toolTip:
		self.toolTip.HideToolTip()


# uiprivateshop.py:1571 PrivateShopPanel.__LocalPosToGlobalPos
func __LocalPosToGlobalPos(i):
	return self.page * privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM + i


# uiprivateshop.py:1574 PrivateShopPanel.__OnOverInItem
func __OnOverInItem(localSlotIndex):
	var globalSlotIndex = self.__LocalPosToGlobalPos(localSlotIndex)
	if self.mode == MODE_BUILD:
		if self.itemStockDict.has(globalSlotIndex) and self.toolTipItem:
			var pair = self.itemStockDict[globalSlotIndex]
			self.toolTipItem.SetPrivateShopBuilderItem(pair[0], pair[1], globalSlotIndex)
	elif self.mode == MODE_DEFAULT:
		if mouseModule.mouseController.isAttached():
			self.itemSlot.SetUsableItem(false)
		if self.toolTipItem:
			self.toolTipItem.ClearToolTip()
			self.toolTipItem.SetPrivateShopItem(globalSlotIndex)
	elif self.mode == MODE_SALE_ITEM:
		if self.toolTipItem:
			self.toolTipItem.ClearToolTip()
			var itemIndex = localSlotIndex + self.firstSlotIndex
			self.toolTipItem.SetPrivateShopSaleItem(itemIndex)


# uiprivateshop.py:1597 PrivateShopPanel.__OnOverOutItem
func __OnOverOutItem():
	if self.mode == MODE_DEFAULT:
		self.itemSlot.SetUsableItem(false)
	if self.toolTipItem:
		self.toolTipItem.HideToolTip()


# uiprivateshop.py:1604 PrivateShopPanel.__OnScrollResultList
func __OnScrollResultList():
	var max_count = privateShop.GetSaleItemMaxCount()
	var scrollLineCount = max(0, max_count - MAX_SALE_ITEM_COUNT)
	var startIndex = int(scrollLineCount * self.scroll_bar.GetPos())
	if startIndex != self.firstSlotIndex:
		self.firstSlotIndex = startIndex
		self.Refresh()


# uiprivateshop.py:1613 PrivateShopPanel.OnMouseWheel
func OnMouseWheel(nLen):
	for slot in self.saleItemSlotList:
		if slot.IsIn():
			if nLen > 0:
				self.scroll_bar.OnUp()
			else:
				self.scroll_bar.OnDown()
			return true

	if self.background_group.IsIn():
		if nLen > 0:
			self.scroll_bar.OnUp()
		else:
			self.scroll_bar.OnDown()
		return true

	return false


# uiprivateshop.py:1633 PrivateShopPanel.LockPrivateShopSlot
func LockPrivateShopSlot(slotIndex):
	if slotIndex == -1:
		return
	var min_range = self.page * privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM
	var max_range = (self.page + 1) * privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM
	if slotIndex >= min_range and slotIndex < max_range:
		self.itemSlot.SetCantMouseEventSlot(slotIndex - min_range)


# uiprivateshop.py:1646 PrivateShopPanel.UnlockPrivateShopSlot
func UnlockPrivateShopSlot(slotIndex):
	if slotIndex == -1:
		return
	var min_range = self.page * privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM
	var max_range = (self.page + 1) * privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM
	if slotIndex >= min_range and slotIndex < max_range:
		self.itemSlot.SetCanMouseEventSlot(slotIndex - min_range)


# uiprivateshop.py:1659 PrivateShopPanel.LockInventorySlot
func LockInventorySlot(slotIndex, windowType = -1):
	if windowType == -1:
		windowType = player.INVENTORY
	if windowType == player.INVENTORY:
		if slotIndex >= 0 and slotIndex < player.INVENTORY_PAGE_SIZE * player.INVENTORY_PAGE_COUNT:
			if self.wndInventory:
				var inventoryPage = int(slotIndex) / int(player.INVENTORY_PAGE_SIZE)
				var localSlotPos = slotIndex - (inventoryPage * player.INVENTORY_PAGE_SIZE)
				if self.wndInventory.GetInventoryPageIndex() == inventoryPage:
					self.wndInventory.wndItem.SetCantMouseEventSlot(localSlotPos)
		elif self.wndSpecialInventory:
			# Defect (latent): `item.SKILL_BOOK_INVENTORY_SLOT_START` and `player.SPECIAL_INVENTORY_PAGE_SIZE` are undefined in Reference client.
			dbg.TraceError("Defect (latent): special inventory slot constants undefined in Reference client")
	elif windowType == player.DRAGON_SOUL_INVENTORY:
		if self.wndDragonSoulInventory:
			var gradePageSize = player.DRAGON_SOUL_GRADE_MAX * player.DRAGON_SOUL_PAGE_SIZE
			var DSKindIndex = int(slotIndex / gradePageSize)
			var DSInventoryPage = int((slotIndex - DSKindIndex * gradePageSize) / player.DRAGON_SOUL_PAGE_SIZE)
			var localSlotPos = slotIndex - (DSKindIndex * gradePageSize) - DSInventoryPage * player.DRAGON_SOUL_PAGE_SIZE
			if self.wndDragonSoulInventory.GetInventoryPageIndex() == DSInventoryPage and self.wndDragonSoulInventory.GetDSKindIndex() == DSKindIndex:
				self.wndDragonSoulInventory.wndItem.SetCantMouseEventSlot(localSlotPos)


# uiprivateshop.py:1702 PrivateShopPanel.UnlockInventorySlot
func UnlockInventorySlot(slotIndex, windowType = -1):
	if windowType == -1:
		windowType = player.INVENTORY
	if windowType == player.INVENTORY:
		if slotIndex >= 0 and slotIndex < player.INVENTORY_PAGE_SIZE * player.INVENTORY_PAGE_COUNT:
			if self.wndInventory:
				var inventoryPage = int(slotIndex) / int(player.INVENTORY_PAGE_SIZE)
				var localSlotPos = slotIndex - (inventoryPage * player.INVENTORY_PAGE_SIZE)
				if self.wndInventory.GetInventoryPageIndex() == inventoryPage:
					self.wndInventory.wndItem.SetCanMouseEventSlot(localSlotPos)
		elif self.wndSpecialInventory:
			# Defect (latent): `item.SKILL_BOOK_INVENTORY_SLOT_START` and `player.SPECIAL_INVENTORY_PAGE_SIZE` are undefined in Reference client.
			dbg.TraceError("Defect (latent): special inventory slot constants undefined in Reference client")
	elif windowType == player.DRAGON_SOUL_INVENTORY:
		if self.wndDragonSoulInventory:
			var gradePageSize = player.DRAGON_SOUL_GRADE_MAX * player.DRAGON_SOUL_PAGE_SIZE
			var DSKindIndex = int(slotIndex / gradePageSize)
			var DSInventoryPage = int((slotIndex - DSKindIndex * gradePageSize) / player.DRAGON_SOUL_PAGE_SIZE)
			var localSlotPos = slotIndex - (DSKindIndex * gradePageSize) - DSInventoryPage * player.DRAGON_SOUL_PAGE_SIZE
			if self.wndDragonSoulInventory.GetInventoryPageIndex() == DSInventoryPage and self.wndDragonSoulInventory.GetDSKindIndex() == DSKindIndex:
				self.wndDragonSoulInventory.wndItem.SetCanMouseEventSlot(localSlotPos)


# uiprivateshop.py:1745 PrivateShopPanel.RefreshLockedSlot
func RefreshLockedSlot():
	if self.mode == MODE_DEFAULT:
		self.LockInventorySlot(self.checkinSrcPos, self.checkinSrcWindow)
		if self.selectedItemPos >= 0:
			self.LockPrivateShopSlot(self.selectedItemPos)
	elif self.mode == MODE_BUILD:
		for privatePos in self.itemStockDict.keys():
			var pair = self.itemStockDict[privatePos]
			self.LockInventorySlot(pair[1], pair[0])

	if self.wndInventory:
		self.wndInventory.wndItem.RefreshSlot()
	if self.wndDragonSoulInventory:
		self.wndDragonSoulInventory.wndItem.RefreshSlot()
	if self.wndSpecialInventory:
		self.wndSpecialInventory.wndItem.RefreshSlot()


# uiprivateshop.py:1765 PrivateShopPanel.OnSelectItemSlot
func OnSelectItemSlot(selectedSlotPos):
	if mouseModule.mouseController.isAttached():
		return false

	selectedSlotPos = self.__LocalPosToGlobalPos(selectedSlotPos)

	if privateShop.IsMainPlayerPrivateShop():
		if self.mode == MODE_DEFAULT:
			if app.IsPressed(app.DIK_LCONTROL):
				self.SendItemCheckoutPacket(selectedSlotPos)
				return true

			var selectedItemVnum = privateShop.GetItemVnum(selectedSlotPos)
			var selectedItemCount = privateShop.GetItemCount(selectedSlotPos)
			mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_PRIVATE_SHOP, selectedSlotPos, selectedItemVnum, selectedItemCount)
		if self.mode == MODE_BUILD:
			if not self.itemStockDict.has(selectedSlotPos):
				return false

			var pair = self.itemStockDict[selectedSlotPos]
			privateShop.DeleteItemStock(pair[0], pair[1])
			self.UnlockInventorySlot(pair[1], pair[0])
			self.itemStockDict.erase(selectedSlotPos)
			self.Refresh()
	else:
		self.OpenBuyItemDialog(selectedSlotPos)
	return true


# uiprivateshop.py:1805 PrivateShopPanel.OnSelectEmptySlot
func OnSelectEmptySlot(selectedSlotPos):
	if self.questionDialog.IsShow():
		return
	if not privateShop.IsMainPlayerPrivateShop():
		return

	if self.checkinDstPos >= 0:
		self.CancelItemCheckin()
	if self.selectedItemPos >= 0:
		self.CancelInputPrice()

	var localSlotPos = selectedSlotPos
	if selectedSlotPos >= 0:
		selectedSlotPos = self.__LocalPosToGlobalPos(selectedSlotPos)

	if self.__IsLockedSlot(selectedSlotPos):
		if self.mode == MODE_DEFAULT:
			if privateShop.GetMyState() != privateShop.STATE_MODIFY:
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_NOT_MODIFY_STATE"))
				return
		var keyPos = player.GetItemSlotIndex(privateShop.PRIVATE_SHOP_SLOT_UNLOCK_ITEM)
		if keyPos < 0:
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_UNLOCK_KEY_MISSING"))
			return
		self.OpenUnlockSlotDialog(keyPos)
		return

	if not mouseModule.mouseController.isAttached():
		return

	var attachedSlotType = mouseModule.mouseController.GetAttachedType()
	var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
	var attachedItemCount = mouseModule.mouseController.GetAttachedItemCount()
	mouseModule.mouseController.DeattachObject()

	if app.ENABLE_PRIVATE_SHOP_BUILD_LIMITATIONS and self.mode == MODE_BUILD:
		if not self.__CanBuildPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_BUILD_RESTRICTED"))
			return

	if self.mode == MODE_DEFAULT:
		if privateShop.GetMyState() != privateShop.STATE_MODIFY:
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_NOT_MODIFY_STATE"))
			return

	if attachedSlotType == player.SLOT_TYPE_PRIVATE_SHOP:
		if self.mode == MODE_DEFAULT:
			net.SendItemMovePrivateShopPacket(attachedSlotPos, selectedSlotPos)
	elif attachedSlotType == player.SLOT_TYPE_INVENTORY or attachedSlotType == player.SLOT_TYPE_DRAGON_SOUL_INVENTORY:
		var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
		var itemVnum = player.GetItemIndex(attachedInvenType, attachedSlotPos)
		item.SelectItem(itemVnum)

		if item.IsAntiFlag(item.ANTIFLAG_GIVE) or item.IsAntiFlag(item.ANTIFLAG_MYSHOP):
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PRIVATE_SHOP_CANNOT_SELL_ITEM"))
			return

		if player.SLOT_TYPE_INVENTORY == attachedSlotType:
			if player.IsEquipmentSlot(attachedSlotPos) or player.IsCostumeSlot(attachedSlotPos):
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("SHOP_CANNOT_SELL_EQUIPMENT"))
				return
		elif player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == attachedSlotType:
			if player.IsDSEquipmentSlot(attachedSlotPos):
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("SHOP_CANNOT_SELL_EQUIPMENT"))
				return

		var sz = item.GetItemSize()
		if localSlotPos < 0:
			var recommendedPos = self.__GetBlankSpace(sz[0], sz[1])
			if recommendedPos < 0:
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_INVALID_ITEM_CHECKIN_POSITION"))
				return
			self.checkinDstPos = recommendedPos
		else:
			if not self.__IsEmptySpace(localSlotPos, sz[0], sz[1]):
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_INVALID_ITEM_CHECKIN_POSITION"))
				return
			self.checkinDstPos = selectedSlotPos

		self.LockInventorySlot(attachedSlotPos, attachedInvenType)

		var marketPrice = privateShop.GetMarketItemPrice(itemVnum)
		var marketGoldPrice = marketPrice[0]
		var marketChequePrice = marketPrice[1]
		if marketGoldPrice < 0 and marketChequePrice < 0:
			net.SendPrivateShopMarketItemPriceReq(itemVnum)

		var stored = self.__GetStoredPrice(attachedSlotPos, attachedInvenType)
		var goldPrice = stored[0]
		var chequePrice = stored[1]

		self.checkinSrcPos = attachedSlotPos
		self.checkinSrcWindow = attachedInvenType

		self.priceInputDialog.SetAcceptEvent(Callable(self, "AcceptItemCheckin"))
		self.priceInputDialog.SetCancelEvent(Callable(self, "CancelItemCheckin"))
		self.priceInputDialog.Open()
		if self.priceInputDialog.has_method("SetItemVnum"):
			self.priceInputDialog.SetItemVnum(itemVnum)
		if self.priceInputDialog.has_method("SetItemCount"):
			self.priceInputDialog.SetItemCount(attachedItemCount)
		if chequePrice and self.priceInputDialog.has_method("SetCheque"):
			self.priceInputDialog.SetCheque(chequePrice)
		if goldPrice:
			self.priceInputDialog.SetValue(goldPrice)
		if self.priceInputDialog.has_method("SetMarketValue"):
			self.priceInputDialog.SetMarketValue(marketGoldPrice, marketChequePrice)

		self.__RepositionPriceInputDlg(localSlotPos)


# uiprivateshop.py:1923 PrivateShopPanel.OnUnselectItemSlot
func OnUnselectItemSlot(selectedSlotPos):
	if self.questionDialog.IsShow():
		return false

	if mouseModule.mouseController.isAttached():
		return false

	if self.checkinDstPos >= 0:
		self.CancelItemCheckin()
	if self.selectedItemPos >= 0:
		self.CancelInputPrice()

	var localSlotPos = selectedSlotPos
	selectedSlotPos = self.__LocalPosToGlobalPos(selectedSlotPos)

	if privateShop.IsMainPlayerPrivateShop():
		if self.mode == MODE_BUILD:
			return false
		if privateShop.GetMyState() != privateShop.STATE_MODIFY:
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_SHOP_NOT_MODIFY_STATE"))
			return false
		if self.priceInputDialog.IsShow():
			return false

		var itemVnum = privateShop.GetItemVnum(selectedSlotPos)
		var itemCount = privateShop.GetItemCount(selectedSlotPos)
		var goldPrice = privateShop.GetItemPrice(selectedSlotPos)
		var chequePrice = privateShop.GetChequeItemPrice(selectedSlotPos)

		self.selectedItemPos = selectedSlotPos
		self.LockPrivateShopSlot(selectedSlotPos)

		var marketPrice = privateShop.GetMarketItemPrice(itemVnum)
		if marketPrice[0] < 0 and marketPrice[1] < 0:
			net.SendPrivateShopMarketItemPriceReq(itemVnum)

		self.priceInputDialog.SetAcceptEvent(Callable(self, "AcceptInputPrice"))
		self.priceInputDialog.SetCancelEvent(Callable(self, "CancelInputPrice"))
		self.priceInputDialog.Open()
		if self.priceInputDialog.has_method("SetItemVnum"):
			self.priceInputDialog.SetItemVnum(itemVnum)
		if self.priceInputDialog.has_method("SetItemCount"):
			self.priceInputDialog.SetItemCount(itemCount)
		if chequePrice and self.priceInputDialog.has_method("SetCheque"):
			self.priceInputDialog.SetCheque(chequePrice)
		if goldPrice:
			self.priceInputDialog.SetValue(goldPrice)
		if self.priceInputDialog.has_method("SetMarketValue"):
			self.priceInputDialog.SetMarketValue(marketPrice[0], marketPrice[1])

		self.__RepositionPriceInputDlg(localSlotPos)
	else:
		self.OpenBuyItemDialog(selectedSlotPos)
	return true


# uiprivateshop.py:1983 PrivateShopPanel.AttachItemToPrivateShop
func AttachItemToPrivateShop(slotIndex, slotType):
	if not privateShop.IsMainPlayerPrivateShop():
		return false

	if mouseModule.mouseController.isAttached():
		self.OnSelectEmptySlot(-1)
		return true
	else:
		var selectedItemVnum = player.GetItemIndex(slotIndex)
		var itemCount = player.GetItemCount(slotIndex)
		mouseModule.mouseController.AttachObject(self, slotType, slotIndex, selectedItemVnum, itemCount)
		self.OnSelectEmptySlot(-1)
		return true


# uiprivateshop.py:1998 PrivateShopPanel.SendItemCheckoutPacket
func SendItemCheckoutPacket(globalSrcPos, dstPos = -1):
	if not self.IsShow():
		return false
	if not privateShop.IsMainPlayerPrivateShop():
		return false
	net.SendItemCheckoutPrivateShopPacket(globalSrcPos, dstPos)
	return true


func _parse_k_price(text: String) -> int:
	var s = text.strip_edges()
	var k_pos = s.find("K")
	if k_pos >= 0:
		var k_count = s.count("K")
		s = s.substr(0, k_pos) + "000".repeat(k_count)
	return int(s) if s.is_valid_int() else 0


# uiprivateshop.py:2009 PrivateShopPanel.AcceptInputPrice
func AcceptInputPrice():
	if not self.priceInputDialog:
		return true

	var goldPrice = _parse_k_price(str(self.priceInputDialog.GetText()))
	var chequePrice = 0
	if app.ENABLE_PRIVATE_SHOP_CHEQUE and self.priceInputDialog.has_method("GetCheque"):
		chequePrice = int(self.priceInputDialog.GetCheque())

	if not goldPrice and not chequePrice:
		return true

	var oldChequePrice = privateShop.GetChequeItemPrice(self.selectedItemPos)
	var itemVnum = self.priceInputDialog.GetItemVnum() if self.priceInputDialog.has_method("GetItemVnum") else 0

	if app.ENABLE_PRIVATE_SHOP_DIFFERENT_PRICE_RESTRICTION:
		if not self.__IsItemPriceRestricted(itemVnum):
			var stored = self.__GetStoredPrice(self.selectedItemPos, player.RESERVED_WINDOW, self.selectedItemPos)
			if (stored[0] > 0 and goldPrice != stored[0]) or (stored[1] > 0 and chequePrice != stored[1]):
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_ITEM_ADD_DIFFERENCE_PRICE_WARNING"))
				return true

	if app.ENABLE_PRIVATE_SHOP_CHEQUE:
		pass # Defect (latent, ADR-0008): player.GetCheque and constInfo.CHEQUE_MAX do not exist in Reference client.

	if self.mode == MODE_DEFAULT:
		net.SendItemPriceChangePrivateShopPacket(self.selectedItemPos, goldPrice, chequePrice)

	self.CancelInputPrice()
	return true


# uiprivateshop.py:2056 PrivateShopPanel.CancelInputPrice
func CancelInputPrice():
	if self.priceInputDialog:
		if self.priceInputDialog.has_method("KillFocus"):
			self.priceInputDialog.KillFocus()
		if self.priceInputDialog.has_method("Clear"):
			self.priceInputDialog.Clear()
		self.priceInputDialog.Hide()

	self.UnlockPrivateShopSlot(self.selectedItemPos)
	self.selectedItemPos = -1


# uiprivateshop.py:2065 PrivateShopPanel.AppendMarketItemPrice
func AppendMarketItemPrice(marketGoldPrice, marketChequePrice):
	if self.priceInputDialog and self.priceInputDialog.IsShow() and self.priceInputDialog.has_method("SetMarketValue"):
		self.priceInputDialog.SetMarketValue(marketGoldPrice, marketChequePrice)


# uiprivateshop.py:2069 PrivateShopPanel.AcceptItemCheckin
func AcceptItemCheckin():
	if not self.priceInputDialog:
		return true

	var goldPrice = _parse_k_price(str(self.priceInputDialog.GetText()))
	var chequePrice = 0
	if app.ENABLE_PRIVATE_SHOP_CHEQUE and self.priceInputDialog.has_method("GetCheque"):
		chequePrice = int(self.priceInputDialog.GetCheque())

	if not goldPrice and not chequePrice:
		return true

	var itemVnum = self.priceInputDialog.GetItemVnum() if self.priceInputDialog.has_method("GetItemVnum") else 0

	if app.ENABLE_PRIVATE_SHOP_DIFFERENT_PRICE_RESTRICTION:
		if not self.__IsItemPriceRestricted(itemVnum):
			var saved = self.__GetStoredPrice(self.checkinSrcPos, self.checkinSrcWindow)
			if (goldPrice > 0 and saved[0] > 0 and goldPrice != saved[0]) or (chequePrice > 0 and saved[1] > 0 and chequePrice != saved[1]):
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PREMIUM_PRIVATE_ITEM_ADD_DIFFERENCE_PRICE_WARNING"))
				return true

	if self.mode == MODE_DEFAULT:
		if app.ENABLE_PRIVATE_SHOP_CHEQUE:
			pass # Defect (latent, ADR-0008): player.GetCheque and constInfo.CHEQUE_MAX do not exist in Reference client.
		net.SendItemCheckinPrivateShopPacket(self.checkinSrcPos, self.checkinSrcWindow, goldPrice, chequePrice, self.checkinDstPos)
	elif self.mode == MODE_BUILD:
		if app.ENABLE_PRIVATE_SHOP_CHEQUE:
			pass # Defect (latent, ADR-0008): player.GetCheque and constInfo.CHEQUE_MAX do not exist in Reference client.
		privateShop.AddItemStock(self.checkinSrcWindow, self.checkinSrcPos, self.checkinDstPos, goldPrice, chequePrice)
		self.itemStockDict[self.checkinDstPos] = [self.checkinSrcWindow, self.checkinSrcPos]
		snd.PlaySound("sound/ui/drop.wav")
		self.Refresh()

	self.CancelItemCheckin()
	return true


# uiprivateshop.py:2127 PrivateShopPanel.CancelItemCheckin
func CancelItemCheckin():
	if self.priceInputDialog:
		if self.priceInputDialog.has_method("KillFocus"):
			self.priceInputDialog.KillFocus()
		if self.priceInputDialog.has_method("Clear"):
			self.priceInputDialog.Clear()
		self.priceInputDialog.Hide()

	if self.mode == MODE_DEFAULT:
		self.UnlockInventorySlot(self.checkinSrcPos, self.checkinSrcWindow)
	elif self.mode == MODE_BUILD:
		if not self.itemStockDict.has(self.checkinDstPos):
			self.UnlockInventorySlot(self.checkinSrcPos, self.checkinSrcWindow)

	self.checkinSrcPos = -1
	self.checkinSrcWindow = -1
	self.checkinDstPos = -1


# uiprivateshop.py:2145 PrivateShopPanel.OnMoveWindow
func OnMoveWindow(_x, _y):
	if self.decoDialog:
		self.decoDialog.AdjustPosition()


# uiprivateshop.py:2149 PrivateShopPanel.SetShopAppearance
func SetShopAppearance(polyType):
	var deco = privateShop.GetAppearanceDeco(polyType)
	self.shopAppearance = deco[1]


# uiprivateshop.py:2157 PrivateShopPanel.SetShopTitleType
func SetShopTitleType(titleType):
	self.titleAppearance = titleType
	var deco = privateShop.GetTitleDeco(titleType)
	var text_color = str(deco[2]).hex_to_int()
	var RED = (text_color & 0xFF0000) >> 16
	var GREEN = (text_color & 0x00FF00) >> 8
	var BLUE = text_color & 0x0000FF

	self.render_title_text.SetText(self.buildTitle)
	if titleType:
		self.render_title_text.SetFontColor(float(RED) / 255.0, float(GREEN) / 255.0, float(BLUE) / 255.0)
	else:
		self.render_title_text.SetFontColor(0.8549, 0.8549, 0.8549)
	self.render_title.SetStyle(titleType)


# uiprivateshop.py:2176 PrivateShopPanel.__CanBuildPrivateShop
func __CanBuildPrivateShop():
	return true


# uiprivateshop.py:2179 PrivateShopPanel.__IsEmptySpace
func __IsEmptySpace(pos, x_size, y_size):
	return self.grids[self.page].is_empty(pos, x_size, y_size)


# uiprivateshop.py:2185 PrivateShopPanel.__GetBlankSpace
func __GetBlankSpace(x_size, y_size):
	for i in range(privateShop.PRIVATE_SHOP_PAGE_MAX_NUM):
		var pos = self.grids[i].find_blank(x_size, y_size)
		if pos >= 0:
			return pos + i * privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM
	return -1


# uiprivateshop.py:2196 PrivateShopPanel.__GetStoredPrice
func __GetStoredPrice(slotIndex, window, excludeSlotIndex = -1):
	var vnum = 0
	var count = 0
	var metinSlot: Array = []
	if window == player.INVENTORY or window == player.DRAGON_SOUL_INVENTORY:
		vnum = player.GetItemIndex(window, slotIndex)
		count = player.GetItemCount(window, slotIndex)
		for i in range(player.METIN_SOCKET_MAX_NUM):
			metinSlot.append(player.GetItemMetinSocket(window, slotIndex, i))
	else:
		vnum = privateShop.GetItemVnum(slotIndex)
		count = privateShop.GetItemCount(slotIndex)
		for i in range(player.METIN_SOCKET_MAX_NUM):
			metinSlot.append(privateShop.GetItemMetinSocket(slotIndex, i))

	if self.mode == MODE_BUILD:
		for i in range(privateShop.PRIVATE_SHOP_HOST_ITEM_MAX_NUM):
			if excludeSlotIndex >= 0 and i == excludeSlotIndex:
				continue
			if not self.itemStockDict.has(i):
				continue
			var pair = self.itemStockDict[i]
			var itemVnum = player.GetItemIndex(pair[0], pair[1])
			var itemCount = player.GetItemCount(pair[0], pair[1])
			if itemVnum <= 0:
				continue
			item.SelectItem(itemVnum)
			if itemVnum == 50300 or item.GetItemType() == item.ITEM_TYPE_POLYMORPH:
				if metinSlot[0] != player.GetItemMetinSocket(pair[0], pair[1], 0):
					continue
			elif item.GetItemType() == item.ITEM_TYPE_BLEND:
				if metinSlot[1] != player.GetItemMetinSocket(pair[0], pair[1], 1) or metinSlot[2] != player.GetItemMetinSocket(pair[0], pair[1], 2):
					continue
			if itemVnum == vnum and itemCount == count:
				return [privateShop.GetStockItemPrice(pair[0], pair[1]), privateShop.GetStockChequeItemPrice(pair[0], pair[1])]
	else:
		for i in range(privateShop.PRIVATE_SHOP_HOST_ITEM_MAX_NUM):
			if excludeSlotIndex >= 0 and i == excludeSlotIndex:
				continue
			var itemVnum = privateShop.GetItemVnum(i)
			var itemCount = privateShop.GetItemCount(i)
			if itemVnum <= 0:
				continue
			item.SelectItem(itemVnum)
			if itemVnum == 50300 or item.GetItemType() == item.ITEM_TYPE_POLYMORPH:
				if metinSlot[0] != privateShop.GetItemMetinSocket(i, 0):
					continue
			elif item.GetItemType() == item.ITEM_TYPE_BLEND:
				if metinSlot[1] != privateShop.GetItemMetinSocket(i, 1) or metinSlot[2] != privateShop.GetItemMetinSocket(i, 2):
					continue
			if itemVnum == vnum and itemCount == count:
				return [privateShop.GetItemPrice(i), privateShop.GetChequeItemPrice(i)]

	return [0, 0]


# uiprivateshop.py:2273 PrivateShopPanel.__IsItemPriceRestricted
func __IsItemPriceRestricted(itemVnum):
	item.SelectItem(itemVnum)
	if itemVnum in uiPrivateShop.PRICE_RESTRICTION_IGNORE_DICT["VNUM"]:
		return true
	var itemType = item.GetItemType()
	if uiPrivateShop.PRICE_RESTRICTION_IGNORE_DICT["TYPE"].has(itemType):
		var subTypes = uiPrivateShop.PRICE_RESTRICTION_IGNORE_DICT["TYPE"][itemType]
		if subTypes.is_empty():
			return true
		if item.GetItemSubType() in subTypes:
			return true
	return false


# uiprivateshop.py:2289 PrivateShopPanel.OnStateUpdate
func OnStateUpdate():
	if privateShop.IsMainPlayerPrivateShop():
		if privateShop.GetMyState() == privateShop.STATE_MODIFY:
			self.modifyButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("REOPEN"))
			if self.toolTip and self.toolTip.IsShow():
				self.__OnOverInButton("REOPEN")
			self.modifyButton.SetUpVisual(uiPrivateShop.ROOT_PATH + "reopen_button_default.sub")
			self.modifyButton.SetOverVisual(uiPrivateShop.ROOT_PATH + "reopen_button_over.sub")
			self.modifyButton.SetDownVisual(uiPrivateShop.ROOT_PATH + "reopen_button_down.sub")
			if self.interface:
				self.interface.SetOnTopWindow(player.ON_TOP_WND_PRIVATE_SHOP)
				self.interface.RefreshMarkInventoryBag()
		elif privateShop.GetMyState() == privateShop.STATE_OPEN:
			self.modifyButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("MODIFY"))
			if self.toolTip and self.toolTip.IsShow():
				self.__OnOverInButton("MODIFY")
			self.modifyButton.SetUpVisual(uiPrivateShop.ROOT_PATH + "modify_button_default.sub")
			self.modifyButton.SetOverVisual(uiPrivateShop.ROOT_PATH + "modify_button_over.sub")
			self.modifyButton.SetDownVisual(uiPrivateShop.ROOT_PATH + "modify_button_down.sub")
			if self.interface:
				self.interface.SetOnTopWindow(player.ON_TOP_WND_NONE)
				self.interface.RefreshMarkInventoryBag()
	else:
		if self.questionDialog and self.questionDialog.IsShow():
			self.__BuyItemAnswer(false)


# uiprivateshop.py:2325 PrivateShopPanel.__GetPrivateShopWorth
func __GetPrivateShopWorth():
	var gold = 0
	var cheque = 0
	if self.mode == MODE_BUILD:
		for i in range(privateShop.PRIVATE_SHOP_HOST_ITEM_MAX_NUM):
			if not self.itemStockDict.has(i):
				continue
			var pair = self.itemStockDict[i]
			var itemVnum = player.GetItemIndex(pair[0], pair[1])
			if itemVnum <= 0:
				continue
			gold += privateShop.GetStockItemPrice(pair[0], pair[1])
			cheque += privateShop.GetStockChequeItemPrice(pair[0], pair[1])
	else:
		for i in range(privateShop.PRIVATE_SHOP_HOST_ITEM_MAX_NUM):
			var itemVnum = privateShop.GetItemVnum(i)
			if itemVnum <= 0:
				continue
			gold += privateShop.GetItemPrice(i)
			cheque += privateShop.GetChequeItemPrice(i)
	return [gold, cheque]


# uiprivateshop.py:2356 PrivateShopPanel.__GetPrivateShopMaxPage
func __GetPrivateShopMaxPage():
	var maxPage = 1
	for i in range(privateShop.PRIVATE_SHOP_HOST_ITEM_MAX_NUM):
		var itemVnum = privateShop.GetItemVnum(i)
		if itemVnum <= 0:
			continue
		maxPage = max(int(i / privateShop.PRIVATE_SHOP_PAGE_ITEM_MAX_NUM) + 1, maxPage)
	return maxPage
