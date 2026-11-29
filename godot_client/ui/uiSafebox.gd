class_name uiSafebox
## Port of `client/root/uisafebox.py` (godot_client/PORTING.md).


# uisafebox.py:13 PasswordDialog
class PasswordDialog extends ui.ScriptWindow:
	var sendMessage: String = "/safebox_password "
	var passwordValue = null
	var acceptButton = null
	var cancelButton = null
	var titleName = null

	# uisafebox.py:14 PasswordDialog.__init__
	func _init():
		super._init()
		self.__LoadDialog()
		self.sendMessage = "/safebox_password "

	# uisafebox.py:23 PasswordDialog.__LoadDialog
	func __LoadDialog():
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, str(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH")) + "passworddialog.py")

		self.passwordValue = self.GetChild("password_value")
		self.acceptButton = self.GetChild("accept_button")
		self.cancelButton = self.GetChild("cancel_button")
		self.titleName = self.GetChild("TitleName")
		self.GetChild("titlebar").SetCloseEvent(Callable(self, "CloseDialog"))

		self.passwordValue.SetReturnEvent(Callable(self, "OnAccept"))
		self.passwordValue.SetEscapeEvent(Callable(self, "OnCancel"))
		self.acceptButton.SetEvent(Callable(self, "OnAccept"))
		self.cancelButton.SetEvent(Callable(self, "OnCancel"))

	# uisafebox.py:49 PasswordDialog.Destroy
	func Destroy():
		self.ClearDictionary()
		self.passwordValue = null
		self.acceptButton = null
		self.cancelButton = null
		self.titleName = null

	# uisafebox.py:56 PasswordDialog.SetTitle
	func SetTitle(title):
		self.titleName.SetText(str(title))

	# uisafebox.py:59 PasswordDialog.SetSendMessage
	func SetSendMessage(msg):
		self.sendMessage = str(msg)

	# uisafebox.py:62 PasswordDialog.ShowDialog
	func ShowDialog():
		self.passwordValue.SetText("")
		self.passwordValue.SetFocus()
		self.SetCenterPosition()
		self.Show()

	# uisafebox.py:68 PasswordDialog.CloseDialog
	func CloseDialog():
		self.passwordValue.KillFocus()
		self.Hide()

	# uisafebox.py:72 PasswordDialog.OnAccept
	func OnAccept():
		net.SendChatPacket(self.sendMessage + str(self.passwordValue.GetText()))
		self.CloseDialog()
		return true

	# uisafebox.py:77 PasswordDialog.OnCancel
	func OnCancel():
		self.CloseDialog()
		return true


# uisafebox.py:81 ChangePasswordDialog
class ChangePasswordDialog extends ui.ScriptWindow:
	var dlgMessage = null
	var oldPassword = null
	var newPassword = null
	var newPasswordCheck = null

	# uisafebox.py:82 ChangePasswordDialog.__init__
	func _init():
		super._init()
		self.__LoadDialog()

	# uisafebox.py:89 ChangePasswordDialog.__LoadDialog
	func __LoadDialog():
		self.dlgMessage = ui.ScriptWindow.new()
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self.dlgMessage, "uiscript/popupdialog.py")
		self.dlgMessage.GetChild("message").SetText(localeInfo.Get("SAFEBOX_WRONG_PASSWORD"))
		self.dlgMessage.GetChild("accept").SetEvent(Callable(self, "OnCloseMessageDialog"))

	# uisafebox.py:100 ChangePasswordDialog.LoadDialog
	func LoadDialog():
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "uiscript/changepassworddialog.py")

		self.GetChild("accept_button").SetEvent(Callable(self, "OnAccept"))
		self.GetChild("cancel_button").SetEvent(Callable(self, "OnCancel"))
		self.GetChild("titlebar").SetCloseEvent(Callable(self, "OnCancel"))
		var oldPwd = self.GetChild("old_password_value")
		var newPwd = self.GetChild("new_password_value")
		var newPwdCheck = self.GetChild("new_password_check_value")

		oldPwd.SetTabEvent(Callable(self, "OnNextFocus").bind(1))
		newPwd.SetTabEvent(Callable(self, "OnNextFocus").bind(2))
		newPwdCheck.SetTabEvent(Callable(self, "OnNextFocus").bind(3))
		oldPwd.SetReturnEvent(Callable(self, "OnNextFocus").bind(1))
		newPwd.SetReturnEvent(Callable(self, "OnNextFocus").bind(2))
		newPwdCheck.SetReturnEvent(Callable(self, "OnAccept"))
		oldPwd.SetEscapeEvent(Callable(self, "OnCancel"))
		newPwd.SetEscapeEvent(Callable(self, "OnCancel"))
		newPwdCheck.SetEscapeEvent(Callable(self, "OnCancel"))

		self.oldPassword = oldPwd
		self.newPassword = newPwd
		self.newPasswordCheck = newPwdCheck

	# uisafebox.py:134 ChangePasswordDialog.OnNextFocus
	func OnNextFocus(arg):
		if 1 == arg:
			self.oldPassword.KillFocus()
			self.newPassword.SetFocus()
		elif 2 == arg:
			self.newPassword.KillFocus()
			self.newPasswordCheck.SetFocus()
		elif 3 == arg:
			self.newPasswordCheck.KillFocus()
			self.oldPassword.SetFocus()

	# uisafebox.py:145 ChangePasswordDialog.Destroy
	func Destroy():
		self.ClearDictionary()
		if self.dlgMessage != null:
			self.dlgMessage.ClearDictionary()
		self.oldPassword = null
		self.newPassword = null
		self.newPasswordCheck = null

	# uisafebox.py:152 ChangePasswordDialog.Open
	func Open():
		self.oldPassword.SetText("")
		self.newPassword.SetText("")
		self.newPasswordCheck.SetText("")
		self.oldPassword.SetFocus()
		self.SetCenterPosition()
		self.SetTop()
		self.Show()

	# uisafebox.py:161 ChangePasswordDialog.Close
	func Close():
		self.oldPassword.SetText("")
		self.newPassword.SetText("")
		self.newPasswordCheck.SetText("")
		self.oldPassword.KillFocus()
		self.newPassword.KillFocus()
		self.newPasswordCheck.KillFocus()
		self.Hide()

	# uisafebox.py:170 ChangePasswordDialog.OnAccept
	func OnAccept():
		var oldPasswordText = str(self.oldPassword.GetText())
		var newPasswordText = str(self.newPassword.GetText())
		var newPasswordCheckText = str(self.newPasswordCheck.GetText())
		if newPasswordText != newPasswordCheckText:
			self.dlgMessage.SetCenterPosition()
			self.dlgMessage.SetTop()
			self.dlgMessage.Show()
			return true
		net.SendChatPacket("/safebox_change_password %s %s" % [oldPasswordText, newPasswordText])
		self.Close()
		return true

	# uisafebox.py:183 ChangePasswordDialog.OnCancel
	func OnCancel():
		self.Close()
		return true

	# uisafebox.py:187 ChangePasswordDialog.OnCloseMessageDialog
	func OnCloseMessageDialog():
		self.newPassword.SetText("")
		self.newPasswordCheck.SetText("")
		self.newPassword.SetFocus()
		self.dlgMessage.Hide()


# uisafebox.py:193 SafeboxWindow
class SafeboxWindow extends ui.ScriptWindow:
	const BOX_WIDTH = 176
	const BUTTON_PER_LINE = 3

	var tooltipItem = null
	var interface = null
	var sellingSlotNumber: int = -1
	var pageButtonList: Array = []
	var curPageIndex: int = 0
	var isLoaded: int = 0
	var xSafeBoxStart = 0
	var ySafeBoxStart = 0

	var wndItem = null
	var dlgPickMoney = null
	var dlgChangePassword = null
	var wndBoard = null
	var wndMoneySlot = null
	var wndMoney = null

	# uisafebox.py:200 SafeboxWindow.__init__
	func _init():
		super._init()
		self.tooltipItem = null
		if app.WJ_ENABLE_TRADABLE_ICON:
			self.interface = null
		self.sellingSlotNumber = -1
		self.pageButtonList = []
		self.curPageIndex = 0
		self.isLoaded = 0
		self.xSafeBoxStart = 0
		self.ySafeBoxStart = 0

		self.__LoadWindow()

	# uisafebox.py:217 SafeboxWindow.Show
	func Show():
		self.__LoadWindow()
		super.Show()

	# uisafebox.py:222 SafeboxWindow.Destroy
	func Destroy():
		self.ClearDictionary()

		if self.dlgPickMoney != null:
			self.dlgPickMoney.Destroy()
		self.dlgPickMoney = null
		if self.dlgChangePassword != null:
			self.dlgChangePassword.Destroy()
		self.dlgChangePassword = null

		self.tooltipItem = null
		self.wndMoneySlot = null
		self.wndMoney = null
		self.wndBoard = null
		self.wndItem = null
		if app.WJ_ENABLE_TRADABLE_ICON:
			self.interface = null

		self.pageButtonList = []

	# uisafebox.py:240 SafeboxWindow.__LoadWindow
	func __LoadWindow():
		if self.isLoaded == 1:
			return

		self.isLoaded = 1

		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/SafeboxWindow.py")

		var wItem = ui.GridSlotWindow.new()
		wItem.SetParent(self)
		wItem.SetPosition(8, 35)
		wItem.SetSelectEmptySlotEvent(Callable(self, "SelectEmptySlot"))
		wItem.SetSelectItemSlotEvent(Callable(self, "SelectItemSlot"))
		wItem.SetUnselectItemSlotEvent(Callable(self, "UseItemSlot"))
		wItem.SetUseSlotEvent(Callable(self, "UseItemSlot"))
		wItem.SetOverInItemEvent(Callable(self, "OverInItem"))
		wItem.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		wItem.Show()

		var dPickMoney = uiPickMoney.PickMoneyDialog.new()
		dPickMoney.LoadDialog()
		dPickMoney.SetAcceptEvent(Callable(self, "OnPickMoney"))
		dPickMoney.Hide()

		var dChangePassword = ChangePasswordDialog.new()
		dChangePassword.LoadDialog()
		dChangePassword.Hide()

		self.GetChild("TitleBar").SetCloseEvent(Callable(self, "Close"))
		self.GetChild("ChangePasswordButton").SetEvent(Callable(self, "OnChangePassword"))
		self.GetChild("ExitButton").SetEvent(Callable(self, "Close"))

		self.wndItem = wItem
		self.dlgPickMoney = dPickMoney
		self.dlgChangePassword = dChangePassword
		self.wndBoard = self.GetChild("board")

		self.SetTableSize(3)
		self.RefreshSafeboxMoney()

	# uisafebox.py:292 SafeboxWindow.OpenPickMoneyDialog
	func OpenPickMoneyDialog():
		if mouseModule.mouseController.isAttached():
			if player.SLOT_TYPE_INVENTORY == mouseModule.mouseController.GetAttachedType():
				if player.ITEM_MONEY == mouseModule.mouseController.GetAttachedItemIndex():
					net.SendSafeboxSaveMoneyPacket(mouseModule.mouseController.GetAttachedItemCount())
					snd.PlaySound("sound/ui/money.wav")

			mouseModule.mouseController.DeattachObject()
		else:
			var curMoney = safebox.GetMoney()
			if curMoney <= 0:
				return
			self.dlgPickMoney.Open(curMoney)

	# uisafebox.py:313 SafeboxWindow.ShowWindow
	func ShowWindow(size):
		if app.WJ_ENABLE_TRADABLE_ICON and self.interface != null:
			self.interface.SetOnTopWindow(player.ON_TOP_WND_SAFEBOX)
			self.interface.RefreshMarkInventoryBag()

		var pos = player.GetMainCharacterPosition()
		self.xSafeBoxStart = pos[0]
		self.ySafeBoxStart = pos[1]

		self.SetTableSize(size)
		self.Show()

	# uisafebox.py:325 SafeboxWindow.__MakePageButton
	func __MakePageButton(pageCount):
		self.curPageIndex = 0
		self.pageButtonList = []
		if app.__EXTENDED_SAFEBOX__:
			var page_names = ["I", "II", "III", "IV", "V", "VI"]
			var width = 52
			var pos = []
			for i in range(pageCount):
				if i > page_names.size() - 1:
					page_names.append("X")
				if (i % self.BUTTON_PER_LINE) == 0:
					pos.append(-int((max(1, min(self.BUTTON_PER_LINE, pageCount)) - 1) * (width / 2)))
				var button = ui.RadioButton.new()
				button.SetParent(self)
				button.SetUpVisual("d:/ymir work/ui/game/windows/tab_button_middle_01.sub")
				button.SetOverVisual("d:/ymir work/ui/game/windows/tab_button_middle_02.sub")
				button.SetDownVisual("d:/ymir work/ui/game/windows/tab_button_middle_03.sub")
				button.SetWindowHorizontalAlignCenter()
				button.SetWindowVerticalAlignBottom()
				button.SetPosition(pos[pos.size() - 1], (85 + ((pageCount - self.BUTTON_PER_LINE) + (1 % 3)) * 4) - (pos.size() - 1) * 20)
				pos[pos.size() - 1] += width
				button.SetText(page_names[i])
				button.SetEvent(Callable(self, "SelectPage").bind(i))
				button.Show()
				self.pageButtonList.append(button)
			if self.pageButtonList.size() > 0:
				self.pageButtonList[0].Down()
		else:
			var text = "I"
			var pos = -int(float(pageCount - 1) / 2.0 * 52.0)
			for i in range(pageCount):
				var button = ui.RadioButton.new()
				button.SetParent(self)
				button.SetUpVisual("d:/ymir work/ui/game/windows/tab_button_middle_01.sub")
				button.SetOverVisual("d:/ymir work/ui/game/windows/tab_button_middle_02.sub")
				button.SetDownVisual("d:/ymir work/ui/game/windows/tab_button_middle_03.sub")
				button.SetWindowHorizontalAlignCenter()
				button.SetWindowVerticalAlignBottom()
				button.SetPosition(pos, 85)
				button.SetText(text)
				button.SetEvent(Callable(self, "SelectPage").bind(i))
				button.Show()
				self.pageButtonList.append(button)
				pos += 52
				text += "I"
			if self.pageButtonList.size() > 0:
				self.pageButtonList[0].Down()

	# uisafebox.py:373 SafeboxWindow.SelectPage
	func SelectPage(index):
		self.curPageIndex = index

		for btn in self.pageButtonList:
			btn.SetUp()

		self.pageButtonList[index].Down()
		self.RefreshSafebox()

	# uisafebox.py:383 SafeboxWindow.__LocalPosToGlobalPos
	func __LocalPosToGlobalPos(local):
		return self.curPageIndex * safebox.SAFEBOX_PAGE_SIZE + local

	# uisafebox.py:386 SafeboxWindow.SetTableSize
	func SetTableSize(size):
		var pageCount = max(1, int(size) / int(safebox.SAFEBOX_SLOT_Y_COUNT))
		var rowCount = safebox.SAFEBOX_SLOT_Y_COUNT

		self.__MakePageButton(pageCount)

		self.wndItem.ArrangeSlot(0, safebox.SAFEBOX_SLOT_X_COUNT, rowCount, 32, 32, 0, 0)
		self.wndItem.RefreshSlot()
		self.wndItem.SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)

		var wnd_height = 130 + 32 * rowCount
		if app.__EXTENDED_SAFEBOX__:
			wnd_height += int(self.pageButtonList.size() / self.BUTTON_PER_LINE) * 7
		self.wndBoard.SetSize(self.BOX_WIDTH, wnd_height)
		self.SetSize(self.BOX_WIDTH, wnd_height)
		self.UpdateRect()

	# uisafebox.py:404 SafeboxWindow.RefreshSafebox
	func RefreshSafebox():
		for i in range(safebox.SAFEBOX_PAGE_SIZE):
			var slotIndex = self.__LocalPosToGlobalPos(i)
			var itemCount = safebox.GetItemCount(slotIndex)
			if itemCount <= 1:
				itemCount = 0
			self.wndItem.SetItemSlot(i, safebox.GetItemID(slotIndex), itemCount)

			if app.ENABLE_CHANGELOOK_SYSTEM:
				var itemTransmutedVnum = safebox.GetItemTransmutation(slotIndex)
				if itemTransmutedVnum:
					self.wndItem.DisableCoverButton(i)
				else:
					self.wndItem.EnableCoverButton(i)

		self.wndItem.RefreshSlot()

	# uisafebox.py:425 SafeboxWindow.RefreshSafeboxMoney
	func RefreshSafeboxMoney():
		pass

	# uisafebox.py:429 SafeboxWindow.SetItemToolTip
	func SetItemToolTip(tooltip):
		self.tooltipItem = tooltip

	# uisafebox.py:432 SafeboxWindow.Close
	func Close():
		if app.WJ_ENABLE_TRADABLE_ICON and self.interface != null:
			self.interface.SetOnTopWindow(player.ON_TOP_WND_NONE)
		net.SendChatPacket("/safebox_close")
		self.Hide()
		if app.WJ_ENABLE_TRADABLE_ICON and self.interface != null:
			self.interface.RefreshMarkInventoryBag()

	# uisafebox.py:440 SafeboxWindow.CommandCloseSafebox
	func CommandCloseSafebox():
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()

		if self.dlgPickMoney:
			self.dlgPickMoney.Close()
		if self.dlgChangePassword:
			self.dlgChangePassword.Close()
		self.Hide()

	# uisafebox.py:449 SafeboxWindow.SelectEmptySlot
	func SelectEmptySlot(selectedSlotPos):
		selectedSlotPos = self.__LocalPosToGlobalPos(selectedSlotPos)

		if mouseModule.mouseController.isAttached():
			var attachedSlotType = mouseModule.mouseController.GetAttachedType()
			var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()

			if player.SLOT_TYPE_SAFEBOX == attachedSlotType:
				net.SendSafeboxItemMovePacket(attachedSlotPos, selectedSlotPos, 0)
			else:
				var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
				if player.RESERVED_WINDOW == attachedInvenType:
					return

				if player.ITEM_MONEY == mouseModule.mouseController.GetAttachedItemIndex():
					net.SendSafeboxSaveMoneyPacket(mouseModule.mouseController.GetAttachedItemCount())
					snd.PlaySound("sound/ui/money.wav")
				else:
					net.SendSafeboxCheckinPacket(attachedInvenType, attachedSlotPos, selectedSlotPos)

			mouseModule.mouseController.DeattachObject()

	# uisafebox.py:478 SafeboxWindow.SelectItemSlot
	func SelectItemSlot(selectedSlotPos):
		selectedSlotPos = self.__LocalPosToGlobalPos(selectedSlotPos)

		if mouseModule.mouseController.isAttached():
			var attachedSlotType = mouseModule.mouseController.GetAttachedType()

			if player.SLOT_TYPE_INVENTORY == attachedSlotType:
				if player.ITEM_MONEY == mouseModule.mouseController.GetAttachedItemIndex():
					net.SendSafeboxSaveMoneyPacket(mouseModule.mouseController.GetAttachedItemCount())
					snd.PlaySound("sound/ui/money.wav")

			mouseModule.mouseController.DeattachObject()
		else:
			var curCursorNum = app.GetCursor()
			if app.SELL == curCursorNum:
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("SAFEBOX_SELL_DISABLE_SAFEITEM"))
			elif app.BUY == curCursorNum:
				chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("SHOP_BUY_INFO"))
			else:
				var selectedItemID = safebox.GetItemID(selectedSlotPos)
				mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_SAFEBOX, selectedSlotPos, selectedItemID)
				snd.PlaySound("sound/ui/pick.wav")

	# uisafebox.py:506 SafeboxWindow.UseItemSlot
	func UseItemSlot(_slotIndex):
		mouseModule.mouseController.DeattachObject()

	# uisafebox.py:509 SafeboxWindow.__ShowToolTip
	func __ShowToolTip(slotIndex):
		if self.tooltipItem:
			self.tooltipItem.SetSafeBoxItem(slotIndex)

	# uisafebox.py:513 SafeboxWindow.OverInItem
	func OverInItem(slotIndex):
		slotIndex = self.__LocalPosToGlobalPos(slotIndex)
		self.wndItem.SetUsableItem(false)
		self.__ShowToolTip(slotIndex)

	# uisafebox.py:518 SafeboxWindow.OverOutItem
	func OverOutItem():
		self.wndItem.SetUsableItem(false)
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()

	# uisafebox.py:523 SafeboxWindow.OnPickMoney
	func OnPickMoney(money):
		mouseModule.mouseController.AttachMoney(self, player.SLOT_TYPE_SAFEBOX, money)

	# uisafebox.py:526 SafeboxWindow.OnChangePassword
	func OnChangePassword():
		self.dlgChangePassword.Open()

	# uisafebox.py:529 SafeboxWindow.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true

	# uisafebox.py:533 SafeboxWindow.OnUpdate
	func OnUpdate():
		var USE_SAFEBOX_LIMIT_RANGE = 1000
		var pos = player.GetMainCharacterPosition()
		if abs(pos[0] - self.xSafeBoxStart) > USE_SAFEBOX_LIMIT_RANGE or abs(pos[1] - self.ySafeBoxStart) > USE_SAFEBOX_LIMIT_RANGE:
			self.Close()

	# uisafebox.py:542 SafeboxWindow.BindInterface (app.WJ_ENABLE_TRADABLE_ICON)
	func BindInterface(p_interface):
		self.interface = p_interface

	# uisafebox.py:545 SafeboxWindow.OnTop (app.WJ_ENABLE_TRADABLE_ICON)
	func OnTop():
		if self.interface != null:
			self.interface.SetOnTopWindow(player.ON_TOP_WND_SAFEBOX)
			self.interface.RefreshMarkInventoryBag()


# uisafebox.py:549 MallWindow
class MallWindow extends ui.ScriptWindow:
	const BOX_WIDTH = 176

	var tooltipItem = null
	var sellingSlotNumber: int = -1
	var pageButtonList: Array = []
	var curPageIndex: int = 0
	var isLoaded: int = 0
	var xSafeBoxStart = 0
	var ySafeBoxStart = 0

	var wndBoard = null
	var wndItem = null

	# uisafebox.py:553 MallWindow.__init__
	func _init():
		super._init()
		self.tooltipItem = null
		self.sellingSlotNumber = -1
		self.pageButtonList = []
		self.curPageIndex = 0
		self.isLoaded = 0
		self.xSafeBoxStart = 0
		self.ySafeBoxStart = 0

		self.__LoadWindow()

	# uisafebox.py:568 MallWindow.Show
	func Show():
		self.__LoadWindow()
		super.Show()

	# uisafebox.py:573 MallWindow.Destroy
	func Destroy():
		self.ClearDictionary()
		self.tooltipItem = null
		self.wndBoard = null
		self.wndItem = null
		self.pageButtonList = []

	# uisafebox.py:582 MallWindow.__LoadWindow
	func __LoadWindow():
		if self.isLoaded == 1:
			return

		self.isLoaded = 1

		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/MallWindow.py")

		var wItem = ui.GridSlotWindow.new()
		wItem.SetParent(self)
		wItem.SetPosition(8, 35)
		wItem.SetSelectEmptySlotEvent(Callable(self, "SelectEmptySlot"))
		wItem.SetSelectItemSlotEvent(Callable(self, "SelectItemSlot"))
		wItem.SetUnselectItemSlotEvent(Callable(self, "UseItemSlot"))
		wItem.SetUseSlotEvent(Callable(self, "UseItemSlot"))
		wItem.SetOverInItemEvent(Callable(self, "OverInItem"))
		wItem.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		wItem.Show()

		self.GetChild("TitleBar").SetCloseEvent(Callable(self, "Close"))
		self.GetChild("ExitButton").SetEvent(Callable(self, "Close"))

		self.wndItem = wItem
		self.wndBoard = self.GetChild("board")

		self.SetTableSize(3)

	# uisafebox.py:615 MallWindow.ShowWindow
	func ShowWindow(size):
		var pos = player.GetMainCharacterPosition()
		self.xSafeBoxStart = pos[0]
		self.ySafeBoxStart = pos[1]

		self.SetTableSize(size)
		self.Show()

	# uisafebox.py:622 MallWindow.SetTableSize
	func SetTableSize(_size):
		var rowCount = safebox.SAFEBOX_SLOT_Y_COUNT

		self.wndItem.ArrangeSlot(0, safebox.SAFEBOX_SLOT_X_COUNT, rowCount, 32, 32, 0, 0)
		self.wndItem.RefreshSlot()
		self.wndItem.SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)

		self.wndBoard.SetSize(self.BOX_WIDTH, 82 + 32 * rowCount)
		self.SetSize(self.BOX_WIDTH, 85 + 32 * rowCount)
		self.UpdateRect()

	# uisafebox.py:635 MallWindow.RefreshMall
	func RefreshMall():
		for i in range(safebox.GetMallSize()):
			var itemID = safebox.GetMallItemID(i)
			var itemCount = safebox.GetMallItemCount(i)
			if itemCount <= 1:
				itemCount = 0
			self.wndItem.SetItemSlot(i, itemID, itemCount)

			if app.ENABLE_CHANGELOOK_SYSTEM:
				var itemTransmutedVnum = safebox.GetMallItemTransmutation(i)
				if itemTransmutedVnum:
					self.wndItem.DisableCoverButton(i)
				else:
					self.wndItem.EnableCoverButton(i)

		self.wndItem.RefreshSlot()

	# uisafebox.py:656 MallWindow.SetItemToolTip
	func SetItemToolTip(tooltip):
		self.tooltipItem = tooltip

	# uisafebox.py:659 MallWindow.Close
	func Close():
		net.SendChatPacket("/mall_close")
		self.Hide()

	# uisafebox.py:663 MallWindow.CommandCloseMall
	func CommandCloseMall():
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()
		self.Hide()

	# uisafebox.py:670 MallWindow.SelectEmptySlot
	func SelectEmptySlot(_selectedSlotPos):
		if mouseModule.mouseController.isAttached():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("MALL_CANNOT_INSERT"))
			mouseModule.mouseController.DeattachObject()

	# uisafebox.py:677 MallWindow.SelectItemSlot
	func SelectItemSlot(selectedSlotPos):
		if mouseModule.mouseController.isAttached():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("MALL_CANNOT_INSERT"))
			mouseModule.mouseController.DeattachObject()
		else:
			var selectedItemID = safebox.GetMallItemID(selectedSlotPos)
			mouseModule.mouseController.AttachObject(self, player.SLOT_TYPE_MALL, selectedSlotPos, selectedItemID)
			snd.PlaySound("sound/ui/pick.wav")

	# uisafebox.py:691 MallWindow.UseItemSlot
	func UseItemSlot(_slotIndex):
		mouseModule.mouseController.DeattachObject()

	# uisafebox.py:694 MallWindow.__ShowToolTip
	func __ShowToolTip(slotIndex):
		if self.tooltipItem:
			self.tooltipItem.SetMallItem(slotIndex)

	# uisafebox.py:698 MallWindow.OverInItem
	func OverInItem(slotIndex):
		self.__ShowToolTip(slotIndex)

	# uisafebox.py:701 MallWindow.OverOutItem
	func OverOutItem():
		self.wndItem.SetUsableItem(false)
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()

	# uisafebox.py:706 MallWindow.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true

	# uisafebox.py:710 MallWindow.OnUpdate
	func OnUpdate():
		var USE_SAFEBOX_LIMIT_RANGE = 1000
		var pos = player.GetMainCharacterPosition()
		if abs(pos[0] - self.xSafeBoxStart) > USE_SAFEBOX_LIMIT_RANGE or abs(pos[1] - self.ySafeBoxStart) > USE_SAFEBOX_LIMIT_RANGE:
			self.Close()
