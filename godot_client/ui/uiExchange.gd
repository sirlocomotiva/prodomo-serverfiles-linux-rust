class_name uiExchange
## Port of `client/root/uiexchange.py` (godot_client/PORTING.md).

const NEW_YANG_LIMIT = 1 # uiexchange.py:17


# uiexchange.py:19 ExchangeDialog
class ExchangeDialog extends ui.ScriptWindow:
	var FACE_IMAGE_DICT: Dictionary = {}
	var TitleName = 0
	var tooltipItem = 0
	var xStart = 0
	var yStart = 0
	var interface = 0
	var wndInventory = 0
	var lockedItems: Dictionary = {}

	var OwnerSlot = 0
	var OwnerMoney = 0
	var OwnerAcceptLight = 0
	var OwnerMoneyButton = 0
	var TargetSlot = 0
	var TargetMoney = 0
	var TargetAcceptLight = 0
	var dlgPickMoney = 0
	var AcceptButton = 0
	var TargetAcceptButton = 0
	var FaceOwnerImage = null
	var FaceTargetImage = null
	var TargetName = null
	var TargetLevel = null
	var ExchangeLogs = null
	var ExchangesLogsWindow = null
	var LogsScrollBar = null
	var LogsDropList = null
	var listOwnerSlot: Array = []
	var listTargetSlot: Array = []
	var questionDialog = null

	# uiexchange.py:47 ExchangeDialog.Item
	class Item extends ui.ListBoxEx.Item:
		var textBox
		var value = 0

		func _init(_parent, text, p_value = 0):
			super._init()
			self.textBox = ui.TextLine_.new()
			self.textBox.SetParent(self)
			self.textBox.SetText(str(text))
			self.textBox.Show()
			self.value = p_value

		func GetValue():
			return self.value

	# uiexchange.py:32 ExchangeDialog.__init__
	func _init():
		super._init()
		FACE_IMAGE_DICT = {
			playerSettingModule.RACE_WARRIOR_M: "icon/face/warrior_m.tga",
			playerSettingModule.RACE_WARRIOR_W: "icon/face/warrior_w.tga",
			playerSettingModule.RACE_ASSASSIN_M: "icon/face/assassin_m.tga",
			playerSettingModule.RACE_ASSASSIN_W: "icon/face/assassin_w.tga",
			playerSettingModule.RACE_SURA_M: "icon/face/sura_m.tga",
			playerSettingModule.RACE_SURA_W: "icon/face/sura_w.tga",
			playerSettingModule.RACE_SHAMAN_M: "icon/face/shaman_m.tga",
			playerSettingModule.RACE_SHAMAN_W: "icon/face/shaman_w.tga",
		}
		self.TitleName = 0
		self.tooltipItem = 0
		self.xStart = 0
		self.yStart = 0
		if app.WJ_ENABLE_TRADABLE_ICON:
			self.interface = 0
			self.wndInventory = 0
			self.lockedItems = {}
			for i in range(exchange.EXCHANGE_ITEM_MAX_NUM):
				self.lockedItems[i] = [-1, -1]

	func _get_inven():
		if self.wndInventory is WeakRef:
			return self.wndInventory.get_ref()
		return self.wndInventory

	# uiexchange.py:62 ExchangeDialog.LoadDialog
	func LoadDialog():
		var layoutLoader = ui.UILayoutLoader.new()
		if app.ENABLE_NEW_EXCHANGE_WINDOW:
			layoutLoader.LoadScriptFile(self, "UIScript/exchangedialog_new.py")
		else:
			layoutLoader.LoadScriptFile(self, "UIScript/exchangedialog.py")

		self.OwnerSlot = self.GetChild("Owner_Slot")
		self.OwnerSlot.SetSelectEmptySlotEvent(Callable(self, "SelectOwnerEmptySlot"))
		self.OwnerSlot.SetSelectItemSlotEvent(Callable(self, "SelectOwnerItemSlot"))
		self.OwnerSlot.SetOverInItemEvent(Callable(self, "OverInOwnerItem"))
		self.OwnerSlot.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		self.OwnerMoney = self.GetChild("Owner_Money_Value")
		if not app.ENABLE_NEW_EXCHANGE_WINDOW:
			self.OwnerAcceptLight = self.GetChild("Owner_Accept_Light")
			self.OwnerAcceptLight.Disable()
		self.OwnerMoneyButton = self.GetChild("Owner_Money")
		self.OwnerMoneyButton.SetEvent(Callable(self, "OpenPickMoneyDialog"))

		self.TargetSlot = self.GetChild("Target_Slot")
		self.TargetSlot.SetOverInItemEvent(Callable(self, "OverInTargetItem"))
		self.TargetSlot.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		self.TargetMoney = self.GetChild("Target_Money_Value")
		if not app.ENABLE_NEW_EXCHANGE_WINDOW:
			self.TargetAcceptLight = self.GetChild("Target_Accept_Light")
			self.TargetAcceptLight.Disable()

		var dlg = uiPickMoney.PickMoneyDialog.new()
		dlg.LoadDialog()
		dlg.SetAcceptEvent(Callable(self, "OnPickMoney"))
		dlg.SetTitleName(localeInfo.Get("EXCHANGE_MONEY"))
		if not app.ENABLE_NEW_EXCHANGE_WINDOW:
			dlg.SetMax(13)
		else:
			dlg.SetMax(20)
		dlg.Hide()
		self.dlgPickMoney = dlg

		self.AcceptButton = self.GetChild("Owner_Accept_Button")
		self.AcceptButton.SetToggleDownEvent(Callable(self, "AcceptExchange"))

		if app.ENABLE_NEW_EXCHANGE_WINDOW:
			self.TargetAcceptButton = self.GetChild("Target_Accept_Button")

		self.TitleName = self.GetChild("TitleName")
		self.GetChild("TitleBar").SetCloseEvent(Callable(net, "SendExchangeExitPacket"))
		if app.ENABLE_NEW_EXCHANGE_WINDOW:
			self.FaceOwnerImage = self.GetChild("FaceOwner_Image")
			self.FaceTargetImage = self.GetChild("FaceTarget_Image")
			self.TargetName = self.GetChild("target_NameText")
			self.TargetLevel = self.GetChild("target_LvText")
			self.ExchangeLogs = self.GetChild("ExchangeLogs")
			self.LogsScrollBar = ui.ThinScrollBar.new()
			self.LogsScrollBar.SetParent(self.ExchangeLogs)
			self.LogsScrollBar.SetPosition(442 - 75, 17)
			self.LogsScrollBar.SetScrollBarSize(50)
			self.LogsScrollBar.Show()
			self.LogsDropList = ui.ListBoxEx.new()
			self.LogsDropList.SetParent(self.ExchangeLogs)
			self.LogsDropList.itemHeight = 12
			self.LogsDropList.itemStep = 13
			self.LogsDropList.SetPosition(35, 27)
			self.LogsDropList.SetSize(0, 45)
			self.LogsDropList.SetScrollBar(self.LogsScrollBar)
			self.LogsDropList.SetViewItemCount(2)
			self.LogsDropList.Show()
			self.LogsScrollBar.Show()
			self.listOwnerSlot = []
			self.listTargetSlot = []

	# uiexchange.py:132 ExchangeDialog.Destroy
	func Destroy():
		print("---------------------------------------------------------------------------- DESTROY EXCHANGE")
		self.ClearDictionary()
		if self.dlgPickMoney:
			self.dlgPickMoney.Destroy()
		self.dlgPickMoney = 0
		self.OwnerSlot = 0
		self.OwnerMoney = 0
		if not app.ENABLE_NEW_EXCHANGE_WINDOW:
			self.OwnerAcceptLight = 0
		self.OwnerMoneyButton = 0
		self.TargetSlot = 0
		self.TargetMoney = 0
		if not app.ENABLE_NEW_EXCHANGE_WINDOW:
			self.TargetAcceptLight = 0
		self.TitleName = 0
		self.AcceptButton = 0
		if app.ENABLE_NEW_EXCHANGE_WINDOW:
			self.TargetAcceptButton = 0
			self.FaceOwnerImage = null
			self.FaceTargetImage = null
			self.TargetName = null
			self.TargetLevel = null
			self.ExchangesLogsWindow = null
			if self.LogsDropList != null:
				self.LogsDropList.RemoveAllItems()
			self.LogsScrollBar = null
			self.LogsDropList = null

		self.tooltipItem = 0
		if app.WJ_ENABLE_TRADABLE_ICON:
			self.interface = 0
			self.wndInventory = 0
			self.lockedItems = {}
			for i in range(exchange.EXCHANGE_ITEM_MAX_NUM):
				self.lockedItems[i] = [-1, -1]

	# uiexchange.py:165 ExchangeDialog.OpenDialog
	func OpenDialog():
		var titleFmt = str(localeInfo.Get("EXCHANGE_TITLE"))
		self.TitleName.SetText(titleFmt % str(exchange.GetNameFromTarget()))

		self.AcceptButton.Enable()
		self.AcceptButton.SetUp()
		if app.ENABLE_NEW_EXCHANGE_WINDOW:
			self.TargetAcceptButton.Disable()
			self.TargetAcceptButton.SetUp()
			var selfRace = exchange.GetRaceFromSelf()
			var targetRace = exchange.GetRaceFromTarget()
			if self.FACE_IMAGE_DICT.has(selfRace):
				self.FaceOwnerImage.LoadImage(self.FACE_IMAGE_DICT[selfRace])
			if self.FACE_IMAGE_DICT.has(targetRace):
				self.FaceTargetImage.LoadImage(self.FACE_IMAGE_DICT[targetRace])
			self.TargetName.SetText(str(exchange.GetNameFromTarget()))
			var lvFmt = str(localeInfo.Get("NEW_EXCHANGE_LEVEL"))
			self.TargetLevel.SetText(lvFmt % exchange.GetLevelFromTarget())
			self.LogsDropList.RemoveAllItems()
			var readyFmt = str(localeInfo.Get("NEW_EXCHANGE_YOU_READY"))
			self.LogsDropList.AppendItem(Item.new(self, readyFmt % ("[%s]" % Time.get_time_string_from_system()), 0))

		self.Show()
		if app.WJ_ENABLE_TRADABLE_ICON:
			if self.interface:
				self.interface.SetOnTopWindow(player.ON_TOP_WND_EXCHANGE)
				self.interface.RefreshMarkInventoryBag()

		var pos = player.GetMainCharacterPosition()
		self.xStart = pos[0]
		self.yStart = pos[1]

	# uiexchange.py:187 ExchangeDialog.CloseDialog
	func CloseDialog():
		wndMgr.OnceIgnoreMouseLeftButtonUpEvent()
		if not UiUtil.eq(0, self.tooltipItem) and self.tooltipItem != null:
			self.tooltipItem.HideToolTip()

		if self.dlgPickMoney:
			self.dlgPickMoney.Close()

		self.Hide()

		if app.WJ_ENABLE_TRADABLE_ICON:
			var inv = _get_inven()
			if inv:
				for exchangePos in self.lockedItems.keys():
					var pair = self.lockedItems[exchangePos]
					var itemInvenPage = pair[0]
					var itemSlotPos = pair[1]
					if itemInvenPage == inv.GetInventoryPageIndex():
						inv.wndItem.SetCanMouseEventSlot(itemSlotPos)

			self.lockedItems = {}
			for i in range(exchange.EXCHANGE_ITEM_MAX_NUM):
				self.lockedItems[i] = [-1, -1]
			if self.interface:
				self.interface.SetOnTopWindow(player.ON_TOP_WND_NONE)
				self.interface.RefreshMarkInventoryBag()

	# uiexchange.py:206 ExchangeDialog.SetItemToolTip
	func SetItemToolTip(p_tooltipItem):
		self.tooltipItem = p_tooltipItem

	# uiexchange.py:209 ExchangeDialog.OpenPickMoneyDialog
	func OpenPickMoneyDialog():
		if exchange.GetElkFromSelf() > 0:
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("EXCHANGE_CANT_EDIT_MONEY"))
			return

		self.dlgPickMoney.Open(player.GetElk())

	# uiexchange.py:216 ExchangeDialog.OnPickMoney
	func OnPickMoney(money):
		net.SendExchangeElkAddPacket(money)

	# uiexchange.py:219 ExchangeDialog.AcceptExchange
	func AcceptExchange():
		if app.ENABLE_NEW_EXCHANGE_WINDOW:
			var atLeastOneItem = 0
			var atLeastOneYang = 0
			for i in range(exchange.EXCHANGE_ITEM_MAX_NUM):
				var itemCount = exchange.GetItemCountFromTarget(i)
				if itemCount >= 1:
					atLeastOneYang = 1
					break

			if exchange.GetElkFromTarget() >= 1:
				atLeastOneYang = 1

			if atLeastOneItem or atLeastOneYang:
				net.SendExchangeAcceptPacket()
				self.AcceptButton.Disable()
			else:
				atLeastOneItem = 0
				atLeastOneYang = 0
				for i in range(exchange.EXCHANGE_ITEM_MAX_NUM):
					var itemCount = exchange.GetItemCountFromSelf(i)
					if itemCount >= 1:
						atLeastOneYang = 1
						break

				if exchange.GetElkFromSelf() >= 1:
					atLeastOneYang = 1

				if atLeastOneItem or atLeastOneYang:
					self.questionDialog = uiCommon.QuestionDialog2.new()
					self.questionDialog.SetText1(localeInfo.Get("NEW_EXCHANGE_ALERT1"))
					self.questionDialog.SetText2(localeInfo.Get("NEW_EXCHANGE_ALERT2"))
					self.questionDialog.SetAcceptEvent(Callable(self, "AcceptQuestion"))
					self.questionDialog.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
					self.questionDialog.Open()
				else:
					net.SendExchangeAcceptPacket()
					self.AcceptButton.Disable()
		else:
			net.SendExchangeAcceptPacket()
			self.AcceptButton.Disable()

	# uiexchange.py:262 ExchangeDialog.AcceptQuestion (app.ENABLE_NEW_EXCHANGE_WINDOW)
	func AcceptQuestion():
		net.SendExchangeAcceptPacket()
		self.AcceptButton.Disable()
		if self.questionDialog:
			self.questionDialog.Close()

		self.questionDialog = null

	# uiexchange.py:270 ExchangeDialog.OnCloseQuestionDialog (app.ENABLE_NEW_EXCHANGE_WINDOW)
	func OnCloseQuestionDialog():
		if self.questionDialog:
			self.questionDialog.Close()

		self.questionDialog = null
		self.AcceptButton.Enable()
		self.AcceptButton.SetUp()

	# uiexchange.py:278 ExchangeDialog.SelectOwnerEmptySlot
	func SelectOwnerEmptySlot(SlotIndex):
		if not mouseModule.mouseController.isAttached():
			return

		if mouseModule.mouseController.IsAttachedMoney():
			net.SendExchangeElkAddPacket(int(mouseModule.mouseController.GetAttachedMoneyAmount()))
		else:
			var attachedSlotType = mouseModule.mouseController.GetAttachedType()
			if (player.SLOT_TYPE_INVENTORY == attachedSlotType
				or player.SLOT_TYPE_DRAGON_SOUL_INVENTORY == attachedSlotType):
				var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
				var SrcSlotNumber = mouseModule.mouseController.GetAttachedSlotNumber()
				var DstSlotNumber = SlotIndex
				var itemID = player.GetItemIndex(attachedInvenType, SrcSlotNumber)
				item.SelectItem(itemID)
				if item.IsAntiFlag(item.ANTIFLAG_GIVE):
					chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("EXCHANGE_CANNOT_GIVE"))
					mouseModule.mouseController.DeattachObject()
					return

				net.SendExchangeItemAddPacket(attachedInvenType, SrcSlotNumber, DstSlotNumber)

		mouseModule.mouseController.DeattachObject()

	# uiexchange.py:302 ExchangeDialog.SelectOwnerItemSlot
	func SelectOwnerItemSlot(_SlotIndex):
		if player.ITEM_MONEY == mouseModule.mouseController.GetAttachedItemIndex():
			var money = mouseModule.mouseController.GetAttachedItemCount()
			net.SendExchangeElkAddPacket(int(money))

	# uiexchange.py:307 ExchangeDialog.RefreshOwnerSlot
	func RefreshOwnerSlot():
		for i in range(exchange.EXCHANGE_ITEM_MAX_NUM):
			var itemIndex = exchange.GetItemVnumFromSelf(i)
			var itemCount = exchange.GetItemCountFromSelf(i)
			if 1 == itemCount:
				itemCount = 0

			self.OwnerSlot.SetItemSlot(i, itemIndex, itemCount)

			if app.ENABLE_CHANGELOOK_SYSTEM:
				var itemTransmutedVnum = exchange.GetItemTransmutation(i, true)
				if itemTransmutedVnum:
					self.OwnerSlot.DisableCoverButton(i)
				else:
					self.OwnerSlot.EnableCoverButton(i)

		self.OwnerSlot.RefreshSlot()

	# uiexchange.py:325 ExchangeDialog.RefreshTargetSlot
	func RefreshTargetSlot():
		for i in range(exchange.EXCHANGE_ITEM_MAX_NUM):
			var itemIndex = exchange.GetItemVnumFromTarget(i)
			var itemCount = exchange.GetItemCountFromTarget(i)
			if 1 == itemCount:
				itemCount = 0

			self.TargetSlot.SetItemSlot(i, itemIndex, itemCount)

			if app.ENABLE_CHANGELOOK_SYSTEM:
				var itemTransmutedVnum = exchange.GetItemTransmutation(i, false)
				if itemTransmutedVnum:
					self.TargetSlot.DisableCoverButton(i)
				else:
					self.TargetSlot.EnableCoverButton(i)

		self.TargetSlot.RefreshSlot()

	# uiexchange.py:343 ExchangeDialog.Refresh
	func Refresh():
		self.RefreshOwnerSlot()
		self.RefreshTargetSlot()

		if app.WJ_ENABLE_TRADABLE_ICON:
			self.RefreshLockedSlot()

		self.OwnerMoney.SetText(localeInfo.NumberToMoneyString(exchange.GetElkFromSelf()))
		self.TargetMoney.SetText(localeInfo.NumberToMoneyString(exchange.GetElkFromTarget()))
		var ts = "[%s]" % Time.get_time_string_from_system()
		if UiUtil.eq(exchange.GetAcceptFromSelf(), true):
			if not app.ENABLE_NEW_EXCHANGE_WINDOW:
				self.OwnerAcceptLight.Down()
			else:
				self.OwnerSlot.SetSlotBaseImage("d:/ymir work/ui/public/slot_base.sub", 0.3500, 0.8500, 0.3500, 1.0)
				self.LogsDropList.AppendItem(Item.new(self, str(localeInfo.Get("NEW_EXCHANGE_YOU_ACCEPT")) % ts, 0))
		else:
			if UiUtil.eq(self.AcceptButton.IsDown(), true):
				if self.LogsDropList != null:
					self.LogsDropList.AppendItem(Item.new(self, str(localeInfo.Get("NEW_EXCHANGE_YOU_ABORT")) % ts, 0))

			self.AcceptButton.Enable()
			self.AcceptButton.SetUp()
			if not app.ENABLE_NEW_EXCHANGE_WINDOW:
				self.OwnerAcceptLight.SetUp()
			else:
				self.OwnerSlot.SetSlotBaseImage("d:/ymir work/ui/public/slot_base.sub", 1.0, 1.0, 1.0, 1.0)

		if UiUtil.eq(exchange.GetAcceptFromTarget(), true):
			if not app.ENABLE_NEW_EXCHANGE_WINDOW:
				self.TargetAcceptLight.Down()
			else:
				self.TargetAcceptButton.Down()
				self.TargetSlot.SetSlotBaseImage("d:/ymir work/ui/public/slot_base.sub", 0.3500, 0.8500, 0.3500, 1.0)
				self.LogsDropList.AppendItem(Item.new(self, str(localeInfo.Get("NEW_EXCHANGE_ACCEPT")) % [ts, exchange.GetNameFromTarget()], 0))
		else:
			if not app.ENABLE_NEW_EXCHANGE_WINDOW:
				self.TargetAcceptLight.SetUp()
			else:
				if UiUtil.eq(self.TargetAcceptButton.IsDown(), true):
					self.LogsDropList.AppendItem(Item.new(self, str(localeInfo.Get("NEW_EXCHANGE_ABORT")) % [ts, exchange.GetNameFromTarget()], 0))

				self.TargetAcceptButton.SetUp()
				self.TargetSlot.SetSlotBaseImage("d:/ymir work/ui/public/slot_base.sub", 1.0, 1.0, 1.0, 1.0)

	# uiexchange.py:386 ExchangeDialog.OverInOwnerItem
	func OverInOwnerItem(slotIndex):
		if not UiUtil.eq(0, self.tooltipItem) and self.tooltipItem != null:
			self.tooltipItem.SetExchangeOwnerItem(slotIndex)

	# uiexchange.py:390 ExchangeDialog.OverInTargetItem
	func OverInTargetItem(slotIndex):
		if not UiUtil.eq(0, self.tooltipItem) and self.tooltipItem != null:
			self.tooltipItem.SetExchangeTargetItem(slotIndex)

	# uiexchange.py:394 ExchangeDialog.OverOutItem
	func OverOutItem():
		if not UiUtil.eq(0, self.tooltipItem) and self.tooltipItem != null:
			self.tooltipItem.HideToolTip()

	# uiexchange.py:398 ExchangeDialog.OnTop
	func OnTop():
		if not UiUtil.eq(0, self.tooltipItem) and self.tooltipItem != null:
			self.tooltipItem.SetTop()

	# uiexchange.py:401 ExchangeDialog.OnUpdate
	func OnUpdate():
		var USE_EXCHANGE_LIMIT_RANGE = 1000
		var pos = player.GetMainCharacterPosition()
		var x = pos[0]
		var y = pos[1]
		if abs(x - self.xStart) > USE_EXCHANGE_LIMIT_RANGE or abs(y - self.yStart) > USE_EXCHANGE_LIMIT_RANGE:
			var pos2 = player.GetMainCharacterPosition()
			self.xStart = pos2[0]
			self.yStart = pos2[1]
			net.SendExchangeExitPacket()

	# uiexchange.py:409 ExchangeDialog.CantTradableItem (app.WJ_ENABLE_TRADABLE_ICON)
	func CantTradableItem(destSlotIndex, srcSlotIndex):
		if UiUtil.eq(true, exchange.GetAcceptFromTarget()):
			return

		var itemInvenPage = int(srcSlotIndex) / int(player.INVENTORY_PAGE_SIZE)
		var localSlotPos = srcSlotIndex - (itemInvenPage * player.INVENTORY_PAGE_SIZE)
		self.lockedItems[destSlotIndex] = [itemInvenPage, localSlotPos]

		var inv = _get_inven()
		if inv and inv.GetInventoryPageIndex() == itemInvenPage and self.IsShow():
			inv.wndItem.SetCantMouseEventSlot(localSlotPos)

	# uiexchange.py:420 ExchangeDialog.RefreshLockedSlot (app.WJ_ENABLE_TRADABLE_ICON)
	func RefreshLockedSlot():
		var inv = _get_inven()
		if inv:
			for exchangePos in self.lockedItems.keys():
				var pair = self.lockedItems[exchangePos]
				var itemInvenPage = pair[0]
				var itemSlotPos = pair[1]
				if inv.GetInventoryPageIndex() == itemInvenPage:
					inv.wndItem.SetCantMouseEventSlot(itemSlotPos)

			inv.wndItem.RefreshSlot()

	# uiexchange.py:428 ExchangeDialog.BindInterface (app.WJ_ENABLE_TRADABLE_ICON)
	func BindInterface(p_interface):
		self.interface = p_interface

	# uiexchange.py:431 ExchangeDialog.SetInven (app.WJ_ENABLE_TRADABLE_ICON)
	func SetInven(p_wndInventory):
		self.wndInventory = weakref(p_wndInventory)
