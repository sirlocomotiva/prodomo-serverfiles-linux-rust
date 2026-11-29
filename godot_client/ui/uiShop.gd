class_name uiShop
## Port of `client/root/uishop.py` (godot_client/PORTING.md).


# uishop.py:20 ShopDialog
class ShopDialog extends ui.ScriptWindow:
	var tooltipItem = 0
	var xShopStart = 0
	var yShopStart = 0
	var vid = 0
	var questionDialog = null
	var popup = null
	var pop = null
	var itemBuyQuestionDialog = null
	var _buySlotPos: int = -1
	var interface = null

	var itemSlotWindow = null
	var btnBuy = null
	var btnSell = null
	var btnClose = null
	var titleBar = null
	var smallRadioButtonGroup = null
	var middleRadioButtonGroup = null
	var reworkedRadioButtonGroup = null
	var tabIdx: int = 0
	var coinType: int = 0

	# uishop.py:22 ShopDialog.__init__
	func _init():
		super._init()
		self.tooltipItem = 0
		self.xShopStart = 0
		self.yShopStart = 0
		self.vid = 0
		self.questionDialog = null
		self.popup = null
		self.itemBuyQuestionDialog = null
		if app.WJ_ENABLE_TRADABLE_ICON:
			self.interface = null

	# uishop.py:37 ShopDialog.__GetRealIndex
	func __GetRealIndex(i):
		return self.tabIdx * shop.SHOP_SLOT_COUNT + i

	# uishop.py:40 ShopDialog.Refresh
	func Refresh():
		for i in range(shop.SHOP_SLOT_COUNT):
			var idx = self.__GetRealIndex(i)
			var itemCount = shop.GetItemCount(idx)
			if itemCount <= 1:
				itemCount = 0
			self.itemSlotWindow.SetItemSlot(i, shop.GetItemID(idx), itemCount)

			if app.ENABLE_CHANGELOOK_SYSTEM:
				var itemTransmutedVnum = shop.GetItemTransmutation(idx)
				if itemTransmutedVnum:
					self.itemSlotWindow.DisableCoverButton(i)
				else:
					self.itemSlotWindow.EnableCoverButton(i)

		wndMgr.RefreshSlot(self.itemSlotWindow.GetWindowHandle())

	# uishop.py:60 ShopDialog.SetItemData
	func SetItemData(_pos, _itemID, _itemCount, _itemPrice):
		# Defect (latent): `shop.SetItemData` is undefined in Reference client (PythonShop.cpp).
		dbg.TraceError("Defect (latent): shop.SetItemData undefined in Reference client")

	# uishop.py:63 ShopDialog.LoadDialog
	func LoadDialog():
		var layoutLoader = ui.UILayoutLoader.new()
		layoutLoader.LoadScriptFile(self, "UIScript/shopdialog.py")

		self.itemSlotWindow = self.GetChild("ItemSlot")
		self.btnBuy = self.GetChild("BuyButton")
		self.btnSell = self.GetChild("SellButton")
		self.btnClose = self.GetChild("CloseButton")
		self.titleBar = self.GetChild("TitleBar")
		var middleTab1 = self.GetChild("MiddleTab1")
		var middleTab2 = self.GetChild("MiddleTab2")
		var smallTab1 = self.GetChild("SmallTab1")
		var smallTab2 = self.GetChild("SmallTab2")
		var smallTab3 = self.GetChild("SmallTab3")

		self.itemSlotWindow.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
		self.itemSlotWindow.SAFE_SetButtonEvent("LEFT", "EMPTY", Callable(self, "SelectEmptySlot"))
		self.itemSlotWindow.SAFE_SetButtonEvent("LEFT", "EXIST", Callable(self, "SelectItemSlot"))
		self.itemSlotWindow.SAFE_SetButtonEvent("RIGHT", "EXIST", Callable(self, "UnselectItemSlot"))

		self.itemSlotWindow.SetOverInItemEvent(Callable(self, "OverInItem"))
		self.itemSlotWindow.SetOverOutItemEvent(Callable(self, "OverOutItem"))

		self.btnBuy.SetToggleUpEvent(Callable(self, "CancelShopping"))
		self.btnBuy.SetToggleDownEvent(Callable(self, "OnBuy"))

		self.btnSell.SetToggleUpEvent(Callable(self, "CancelShopping"))
		self.btnSell.SetToggleDownEvent(Callable(self, "OnSell"))

		self.btnClose.SetEvent(Callable(self, "AskClosePrivateShop"))

		self.titleBar.SetCloseEvent(Callable(self, "Close"))

		self.smallRadioButtonGroup = ui.RadioButtonGroup.Create([
			[smallTab1, Callable(self, "OnClickTabButton"), null],
			[smallTab2, Callable(self, "OnClickTabButton"), null],
			[smallTab3, Callable(self, "OnClickTabButton"), null]
		])
		self.middleRadioButtonGroup = ui.RadioButtonGroup.Create([
			[middleTab1, Callable(self, "OnClickTabButton"), null],
			[middleTab2, Callable(self, "OnClickTabButton"), null]
		])
		self.reworkedRadioButtonGroup = null

		self.__HideMiddleTabs()
		self.__HideSmallTabs()

		self.tabIdx = 0
		self.coinType = shop.SHOP_COIN_TYPE_GOLD

		self.Refresh()

	# uishop.py:124 ShopDialog.__ShowBuySellButton
	func __ShowBuySellButton():
		self.btnBuy.Show()
		self.btnSell.Show()

	# uishop.py:128 ShopDialog.__ShowMiddleTabs
	func __ShowMiddleTabs():
		self.middleRadioButtonGroup.Show()

	# uishop.py:131 ShopDialog.__ShowSmallTabs
	func __ShowSmallTabs():
		self.smallRadioButtonGroup.Show()

	# uishop.py:136 ShopDialog.__ShowReworkedShopTabs
	func __ShowReworkedShopTabs():
		if self.reworkedRadioButtonGroup:
			self.reworkedRadioButtonGroup.Show()

	# uishop.py:140 ShopDialog.__HideReworkedShopTabs
	func __HideReworkedShopTabs():
		if self.reworkedRadioButtonGroup:
			self.reworkedRadioButtonGroup.Hide()

	# uishop.py:144 ShopDialog.__CreateReworkedShopButtons
	func __CreateReworkedShopButtons(groupSize):
		self.reworkedRadioButtonGroup = ui.RadioButtonGroup.new()
		for buttonNumb in range(groupSize):
			var tmpRB = ui.RadioButton.new()
			tmpRB.SetParent(self)
			tmpRB.SetUpVisual("d:/ymir work/ui/pages/buttons/but_pages_norm.tga")
			tmpRB.SetOverVisual("d:/ymir work/ui/pages/buttons/but_pages_hover.tga")
			tmpRB.SetDownVisual("d:/ymir work/ui/pages/buttons/but_pages_down.tga")
			tmpRB.SetDisableVisual("d:/ymir work/ui/pages/buttons/but_pages_disable.tga")
			var w = tmpRB.GetWidth()
			var CENTER_X = int(self.GetWidth() / 2) + (2 if groupSize != 1 else 0)
			var realgroupSize = groupSize - 1
			var bx = CENTER_X - (int(w / 2) - int((w / 2.0) * realgroupSize) + ((realgroupSize - buttonNumb) * w))
			tmpRB.SetPosition(bx, 298)
			tmpRB.Show()
			self.reworkedRadioButtonGroup.AddButton(tmpRB, Callable(self, "OnClickTabButton"), null)

	# uishop.py:162 ShopDialog.__SetReworkedTabNames
	func __SetReworkedTabNames(groupSize):
		for buttonNumb in range(groupSize):
			self.reworkedRadioButtonGroup.SetText(buttonNumb, constInfo.NumberToStrRomanNumerals(buttonNumb + 1))
			self.reworkedRadioButtonGroup.SetTextPosition(buttonNumb, 1, -1)
			self.reworkedRadioButtonGroup.SetToolTipText(buttonNumb, str(shop.GetTabName(buttonNumb)).replace("_", " "))

	# uishop.py:170 ShopDialog.__HideBuySellButton
	func __HideBuySellButton():
		self.btnBuy.Hide()
		self.btnSell.Hide()

	# uishop.py:174 ShopDialog.__HideMiddleTabs
	func __HideMiddleTabs():
		self.middleRadioButtonGroup.Hide()

	# uishop.py:177 ShopDialog.__HideSmallTabs
	func __HideSmallTabs():
		self.smallRadioButtonGroup.Hide()

	# uishop.py:180 ShopDialog.__SetTabNames
	func __SetTabNames():
		if shop.GetTabCount() == 2:
			self.middleRadioButtonGroup.SetText(0, shop.GetTabName(0))
			self.middleRadioButtonGroup.SetText(1, shop.GetTabName(1))
		elif shop.GetTabCount() == 3:
			self.smallRadioButtonGroup.SetText(0, shop.GetTabName(0))
			self.smallRadioButtonGroup.SetText(1, shop.GetTabName(1))
			self.smallRadioButtonGroup.SetText(2, shop.GetTabName(2))

	# uishop.py:189 ShopDialog.Destroy
	func Destroy():
		if app.WJ_ENABLE_TRADABLE_ICON:
			self.Close(true)
			self.interface = null
		else:
			self.Close()
		self.ClearDictionary()

		self.tooltipItem = 0
		self.itemSlotWindow = 0
		self.btnBuy = 0
		self.btnSell = 0
		self.btnClose = 0
		self.titleBar = 0
		self.vid = 0
		self.questionDialog = null
		self.popup = null

	# uishop.py:207 ShopDialog.Open
	func Open(p_vid, _type = 0):
		self.vid = int(p_vid)
		var isPrivateShop = false
		var isMainPlayerPrivateShop = false
		var myshop = false
		var myShops = constInfo.Get("MyShops")
		if myShops != null:
			for i in range(myShops.size()):
				if int(myShops[i]["vid"]) == int(self.vid):
					myshop = true
					self.vid = int(myShops[i]["id"])
		chr.SelectInstance(self.vid)
		if chr.GetRace() == 30000 or not chr.IsNPC(self.vid):
			isPrivateShop = true
		if player.IsMainCharacterIndex(self.vid):
			myshop = true
			self.vid = ""
		if myshop == true:
			isMainPlayerPrivateShop = true
			self.btnBuy.Hide()
			self.btnSell.Hide()
			self.btnClose.Show()
		else:
			isMainPlayerPrivateShop = false
			self.btnBuy.Show()
			self.btnSell.Show()
			self.btnClose.Hide()
		shop.Open(isPrivateShop, isMainPlayerPrivateShop)

		self.tabIdx = 0

		if isPrivateShop:
			self.__HideMiddleTabs()
			self.__HideSmallTabs()
		else:
			var tabCount = shop.GetTabCount()
			if tabCount > 0:
				self.__CreateReworkedShopButtons(tabCount)
				self.__SetReworkedTabNames(tabCount)
				self.reworkedRadioButtonGroup.OnClick(0)

		self.Refresh()
		self.SetTop()
		self.Show()

		var pos = player.GetMainCharacterPosition()
		self.xShopStart = pos[0]
		self.yShopStart = pos[1]

		if app.WJ_ENABLE_TRADABLE_ICON:
			if not isPrivateShop and self.interface != null:
				self.interface.SetOnTopWindow(player.ON_TOP_WND_SHOP)
				self.interface.RefreshMarkInventoryBag()

	# uishop.py:263 ShopDialog.Close
	func Close(isDestroy = false):
		if app.WJ_ENABLE_TRADABLE_ICON and self.interface != null:
			self.interface.SetOnTopWindow(player.ON_TOP_WND_NONE)
			if not isDestroy:
				self.interface.RefreshMarkInventoryBag()

		if self.itemBuyQuestionDialog:
			self.itemBuyQuestionDialog.Close()
			self.itemBuyQuestionDialog = null
			constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(0)
		if self.questionDialog:
			self.OnCloseQuestionDialog()
		self.OnCloseQuestionDialog()
		shop.Close()
		net.SendShopEndPacket()
		self.CancelShopping()
		if not UiUtil.eq(0, self.tooltipItem) and self.tooltipItem != null:
			self.tooltipItem.HideToolTip()
		self.Hide()

	# uishop.py:295 ShopDialog.GetIndexFromSlotPos
	func GetIndexFromSlotPos(slotPos):
		return self.tabIdx * shop.SHOP_SLOT_COUNT + slotPos

	# uishop.py:298 ShopDialog.OnClickTabButton
	func OnClickTabButton(idx):
		self.tabIdx = idx
		self.Refresh()

	# uishop.py:302 ShopDialog.AskClosePrivateShop
	func AskClosePrivateShop():
		var qd = uiCommon.QuestionDialog.new()
		qd.SetText(localeInfo.Get("PRIVATE_SHOP_CLOSE_QUESTION"))
		qd.SetAcceptEvent(Callable(self, "OnClosePrivateShop"))
		qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
		qd.Open()
		self.questionDialog = qd

		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)
		return true

	# uishop.py:314 ShopDialog.OnClosePrivateShop
	func OnClosePrivateShop():
		net.SendChatPacket("/close_shop " + str(self.vid))
		self.OnCloseQuestionDialog()
		return true

	# uishop.py:319 ShopDialog.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true

	# uishop.py:323 ShopDialog.OnPressExitKey
	func OnPressExitKey():
		self.Close()
		return true

	# uishop.py:327 ShopDialog.OnBuy
	func OnBuy():
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("SHOP_BUY_INFO"))
		app.SetCursor(app.BUY)
		self.btnSell.SetUp()

	# uishop.py:332 ShopDialog.OnSell
	func OnSell():
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("SHOP_SELL_INFO"))
		app.SetCursor(app.SELL)
		self.btnBuy.SetUp()

	# uishop.py:337 ShopDialog.CancelShopping
	func CancelShopping():
		if self.btnBuy:
			self.btnBuy.SetUp()
		if self.btnSell:
			self.btnSell.SetUp()
		app.SetCursor(app.NORMAL)

	# uishop.py:342 ShopDialog.__OnClosePopupDialog
	func __OnClosePopupDialog():
		self.pop = null
		self.popup = null
		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(0)

	# uishop.py:347 ShopDialog.SellAttachedItem
	func SellAttachedItem():
		if shop.IsPrivateShop():
			mouseModule.mouseController.DeattachObject()
			return

		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedCount = mouseModule.mouseController.GetAttachedItemCount()
		var attachedItemIndex = mouseModule.mouseController.GetAttachedItemIndex()

		if player.SLOT_TYPE_INVENTORY == attachedSlotType or player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == attachedSlotType:
			item.SelectItem(attachedItemIndex)

			if item.IsAntiFlag(item.ANTIFLAG_SELL):
				var p = uiCommon.PopupDialog.new()
				p.SetText(localeInfo.Get("SHOP_CANNOT_SELL_ITEM"))
				p.SetAcceptEvent(Callable(self, "__OnClosePopupDialog"))
				p.Open()
				self.popup = p
				return

			var itemtype = player.INVENTORY
			if player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == attachedSlotType:
				itemtype = player.DRAGON_SOUL_INVENTORY

			if player.IsValuableItem(itemtype, attachedSlotPos):
				var itemPrice = item.GetISellItemPrice()

				if item.Is1GoldItem():
					itemPrice = int(attachedCount / max(1, itemPrice) / 5)
				else:
					itemPrice = int(itemPrice * max(1, attachedCount) / 5)

				var itemName = item.GetItemName()

				var qd = uiCommon.QuestionDialog.new()
				qd.SetText(localeInfo.DO_YOU_SELL_ITEM(itemName, attachedCount, itemPrice))
				qd.SetAcceptEvent(Callable(self, "OnSellItem").bind(attachedSlotPos, attachedCount, itemtype))
				qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
				qd.Open()
				self.questionDialog = qd

				constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)
			else:
				self.OnSellItem(attachedSlotPos, attachedCount, itemtype)
		else:
			snd.PlaySound("sound/ui/loginfail.wav")

		mouseModule.mouseController.DeattachObject()

	# uishop.py:404 ShopDialog.OnSellItem
	func OnSellItem(slotPos, count, itemtype):
		net.SendShopSellPacketNew(slotPos, count, itemtype)
		snd.PlaySound("sound/ui/money.wav")
		self.OnCloseQuestionDialog()

	# uishop.py:409 ShopDialog.OnCloseQuestionDialog
	func OnCloseQuestionDialog():
		if not self.questionDialog:
			return

		self.questionDialog.Close()
		self.questionDialog = null
		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(0)

	# uishop.py:417 ShopDialog.SelectEmptySlot
	func SelectEmptySlot(_selectedSlotPos):
		if mouseModule.mouseController.isAttached():
			self.SellAttachedItem()

	# uishop.py:423 ShopDialog.UnselectItemSlot
	func UnselectItemSlot(selectedSlotPos):
		if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
			return

		if shortcuts_helper.IsChestPreview(shop.GetItemID(self.__GetRealIndex(selectedSlotPos))) and shortcuts_helper.IsKeyChestPreview():
			if interfaceModule.GetInstance() != null:
				interfaceModule.GetInstance().wndCasketPreview.LoadItemByVnum(shop.GetItemID(self.__GetRealIndex(selectedSlotPos)))
			return

		if shop.IsPrivateShop():
			self.AskBuyItem(selectedSlotPos)
		else:
			net.SendShopBuyPacket(self.__GetRealIndex(selectedSlotPos))

	# uishop.py:436 ShopDialog.SelectItemSlot
	func SelectItemSlot(selectedSlotPos):
		if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
			return

		var isAttached = mouseModule.mouseController.isAttached()
		selectedSlotPos = self.__GetRealIndex(selectedSlotPos)
		if isAttached:
			self.SellAttachedItem()
		else:
			if UiUtil.eq(true, shop.IsMainPlayerPrivateShop()):
				return

			var curCursorNum = app.GetCursor()
			if app.BUY == curCursorNum:
				self.AskBuyItem(selectedSlotPos)
			elif app.SELL == curCursorNum:
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("SHOP_SELL_INFO"))
			else:
				var selectedItemID = shop.GetItemID(selectedSlotPos)
				var itemCount = shop.GetItemCount(selectedSlotPos)

				var slotType = player.SLOT_TYPE_SHOP
				if shop.IsPrivateShop():
					slotType = player.SLOT_TYPE_PRIVATE_SHOP

				mouseModule.mouseController.AttachObject(self, slotType, selectedSlotPos, selectedItemID, itemCount)
				mouseModule.mouseController.SetCallBack("INVENTORY", Callable(self, "DropToInventory"))
				snd.PlaySound("sound/ui/pick.wav")

	# uishop.py:469 ShopDialog.DropToInventory
	func DropToInventory():
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		self.AskBuyItem(attachedSlotPos)

	# uishop.py:473 ShopDialog.AskBuyItem
	func AskBuyItem(slotPos):
		slotPos = self.__GetRealIndex(slotPos)

		var itemIndex = shop.GetItemID(slotPos)
		var itemPrice = shop.GetItemPrice(slotPos)
		var itemCount = shop.GetItemCount(slotPos)

		item.SelectItem(itemIndex)
		var itemName = item.GetItemName()

		var dlg = uiCommon.QuestionDialog.new()
		dlg.SetText(localeInfo.DO_YOU_BUY_ITEM(itemName, itemCount, localeInfo.NumberToMoneyString(itemPrice)))
		dlg.SetAcceptEvent(Callable(self, "AnswerBuyItem").bind(true))
		dlg.SetCancelEvent(Callable(self, "AnswerBuyItem").bind(false))
		dlg.Open()
		self._buySlotPos = slotPos
		self.itemBuyQuestionDialog = dlg

		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(1)

	# uishop.py:494 ShopDialog.AnswerBuyItem
	func AnswerBuyItem(flag):
		if flag:
			net.SendShopBuyPacket(self._buySlotPos)

		if self.itemBuyQuestionDialog:
			self.itemBuyQuestionDialog.Close()
		self.itemBuyQuestionDialog = null

		constInfo.SET_ITEM_QUESTION_DIALOG_STATUS(0)

	# uishop.py:506 ShopDialog.SetItemToolTip
	func SetItemToolTip(p_tooltipItem):
		self.tooltipItem = p_tooltipItem

	# uishop.py:509 ShopDialog.OverInItem
	func OverInItem(slotIndex):
		slotIndex = self.__GetRealIndex(slotIndex)
		if mouseModule.mouseController.isAttached():
			return

		if self.tooltipItem:
			if app.ENABLE_RENEWAL_SHOPEX:
				var PriceType = shop.GetItemPriceType(slotIndex)
				if PriceType == shop.SHOPEX_GOLD:
					self.tooltipItem.SetShopItem(slotIndex)
				elif PriceType == shop.SHOPEX_SECONDCOIN:
					self.tooltipItem.SetShopItemBySecondaryCoin(slotIndex)
				else:
					self.tooltipItem.SetShopItemByShopEx(slotIndex, PriceType)
			else:
				if shop.SHOP_COIN_TYPE_GOLD == shop.GetTabCoinType(self.tabIdx):
					self.tooltipItem.SetShopItem(slotIndex)
				else:
					self.tooltipItem.SetShopItemBySecondaryCoin(slotIndex)

			if self.tooltipItem.has_method("AppendEmojiData"):
				self.tooltipItem.AppendEmojiData(shortcuts_helper.SHORTCUT_TYPE_SHOP, shop.GetItemID(slotIndex))

	# uishop.py:531 ShopDialog.OverOutItem
	func OverOutItem():
		if not UiUtil.eq(0, self.tooltipItem) and self.tooltipItem != null:
			self.tooltipItem.HideToolTip()

	# uishop.py:535 ShopDialog.OnUpdate
	func OnUpdate():
		var USE_SHOP_LIMIT_RANGE = 1000
		var pos = player.GetMainCharacterPosition()
		if abs(pos[0] - self.xShopStart) > USE_SHOP_LIMIT_RANGE or abs(pos[1] - self.yShopStart) > USE_SHOP_LIMIT_RANGE:
			self.Close()

	# uishop.py:544 ShopDialog.BindInterface (app.WJ_ENABLE_TRADABLE_ICON)
	func BindInterface(p_interface):
		self.interface = p_interface

	# uishop.py:547 ShopDialog.OnTop (app.WJ_ENABLE_TRADABLE_ICON)
	func OnTop():
		if not shop.IsPrivateShop() and self.interface != null:
			self.interface.SetOnTopWindow(player.ON_TOP_WND_SHOP)
			self.interface.RefreshMarkInventoryBag()


# uishop.py:552 MallPageDialog
class MallPageDialog extends ui.ScriptWindow:

	# uishop.py:553 MallPageDialog.__init__
	func _init():
		super._init()

	# uishop.py:559 MallPageDialog.Destroy
	func Destroy():
		self.ClearDictionary()

	# uishop.py:562 MallPageDialog.Open
	func Open():
		var scriptLoader = ui.UILayoutLoader.new()
		scriptLoader.LoadScriptFile(self, "uiscript/mallpagedialog.py")

		self.GetChild("titlebar").SetCloseEvent(Callable(self, "Close"))

		var gpos = self.GetGlobalPosition()
		var x = gpos[0] + 10
		var y = gpos[1] + 30

		var MALL_PAGE_WIDTH = 600
		var MALL_PAGE_HEIGHT = 480

		app.ShowWebPage(
			"http://metin2.co.kr/08_mall/game_mall/login_fail.htm",
			[x, y, x + MALL_PAGE_WIDTH, y + MALL_PAGE_HEIGHT]
		)

		self.Lock()
		self.Show()

	# uishop.py:582 MallPageDialog.Close
	func Close():
		app.HideWebPage()
		self.Unlock()
		self.Hide()

	# uishop.py:587 MallPageDialog.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true
