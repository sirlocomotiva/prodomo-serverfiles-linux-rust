# Port of `client/root/uicommon.py` class `PrivateShopPriceInputDialog` (line 761).
extends "res://ui/ui/script_window.gd"


var toolTip = null
var cancelEvent = null
var itemVnum: int = -1
var itemCount: int = 1
var inputMarketPrice: bool = false
var marketGoldValue: int = 0
var marketChequeValue: int = 0

var board = null
var acceptButton = null
var cancelButton = null
var inputValue = null
var inputMoneyText = null
var marketMoneyText = null
var priceHintButton = null
var marketPriceButton = null
var inputChequeText = null
var marketChequeText = null
var inputChequeValue = null


# uicommon.py:763 PrivateShopPriceInputDialog.__init__
func _init() -> void:
	super()
	self.__CreateDialog()


# uicommon.py:777 PrivateShopPriceInputDialog.__CreateDialog
func __CreateDialog() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/privateshoppriceinputdialog.py")

	self.board = self.GetChild("board")
	self.acceptButton = self.GetChild("AcceptButton")
	self.cancelButton = self.GetChild("CancelButton")
	self.inputValue = self.GetChild("InputValue")
	self.inputMoneyText = self.GetChild("InputMoneyText")
	self.marketMoneyText = self.GetChild("MarketMoneyValue")
	self.priceHintButton = self.GetChild("PriceHintButton")
	self.marketPriceButton = self.GetChild("MarketPriceButton")

	self.inputValue.SetIMEUpdateEvent(self.__OnValueUpdate)

	self.priceHintButton.SetShowToolTipEvent(self.__OnOverInButton, "PRICE_HINT")
	self.priceHintButton.SetHideToolTipEvent(self.__OnOverOutButton)

	self.marketPriceButton.SetEvent(self.__OnClickMarketPriceButton)
	self.marketPriceButton.SetShowToolTipEvent(self.__OnOverInButton, "AUTO_MARKET_PRICE_INPUT")
	self.marketPriceButton.SetHideToolTipEvent(self.__OnOverOutButton)

	if app.ENABLE_PRIVATE_SHOP_CHEQUE:
		self.inputChequeText = self.GetChild("InputChequeText")
		self.marketChequeText = self.GetChild("MarketChequeValue")
		self.inputChequeValue = self.GetChild("InputValue_Cheque")

		self.inputChequeValue.SetIMEUpdateEvent(self.__OnValueUpdate)
		self.inputChequeValue.SetTabEvent(self.inputValue.SetFocus)
		self.inputValue.SetTabEvent(self.inputChequeValue.SetFocus)

	self.toolTip = uiToolTip.ToolTip.new()
	self.toolTip.HideToolTip()


# uicommon.py:814 PrivateShopPriceInputDialog.Open
func Open() -> void:
	self.inputValue.SetFocus()
	self.__OnValueUpdate()
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uicommon.py:821 PrivateShopPriceInputDialog.Clear
func Clear() -> void:
	self.itemVnum = -1
	self.itemCount = 1
	self.marketGoldValue = 0
	self.marketChequeValue = 0
	self.inputValue.SetText("")
	if app.ENABLE_PRIVATE_SHOP_CHEQUE and self.inputChequeValue:
		self.inputChequeValue.SetText("")


# uicommon.py:831 PrivateShopPriceInputDialog.Close
func Close() -> void:
	self.Clear()
	if self.cancelEvent is Callable and self.cancelEvent.is_valid():
		self.cancelEvent.call()
	self.Hide()


# uicommon.py:836 PrivateShopPriceInputDialog.SetItemVnum
func SetItemVnum(vnum: int) -> void:
	self.itemVnum = vnum


# uicommon.py:839 PrivateShopPriceInputDialog.GetItemVnum
func GetItemVnum() -> int:
	return self.itemVnum


# uicommon.py:842 PrivateShopPriceInputDialog.SetItemCount
func SetItemCount(count: int) -> void:
	self.itemCount = count


# uicommon.py:845 PrivateShopPriceInputDialog.GetItemCount
func GetItemCount() -> int:
	return self.itemCount


# uicommon.py:848 PrivateShopPriceInputDialog.SetTitle
func SetTitle(name: String) -> void:
	self.board.SetTitleName(name)


# uicommon.py:851 PrivateShopPriceInputDialog.SetFocus
func SetFocus() -> void:
	self.inputValue.SetFocus()


# uicommon.py:854 PrivateShopPriceInputDialog.KillFocus
func KillFocus() -> void:
	if self.inputValue.IsFocus():
		self.inputValue.KillFocus()
	elif app.ENABLE_PRIVATE_SHOP_CHEQUE and self.inputChequeValue and self.inputChequeValue.IsFocus():
		self.inputChequeValue.KillFocus()


# uicommon.py:861 PrivateShopPriceInputDialog.SetAcceptEvent
func SetAcceptEvent(cb) -> void:
	self.acceptButton.SetEvent(cb)
	self.inputValue.SetReturnEvent(cb)
	if app.ENABLE_PRIVATE_SHOP_CHEQUE and self.inputChequeValue:
		self.inputChequeValue.SetReturnEvent(cb)


# uicommon.py:868 PrivateShopPriceInputDialog.SetCancelEvent
func SetCancelEvent(cb) -> void:
	self.cancelEvent = cb
	self.board.SetCloseEvent(self.Close)
	self.cancelButton.SetEvent(self.Close)
	self.inputValue.SetEscapeEvent(self.Close)
	if app.ENABLE_PRIVATE_SHOP_CHEQUE and self.inputChequeValue:
		self.inputChequeValue.SetEscapeEvent(self.Close)


# uicommon.py:878 PrivateShopPriceInputDialog.SetValue
func SetValue(value) -> void:
	var s := str(value)
	self.inputValue.SetText(s)
	self.__OnValueUpdate()
	ime.SetCursorPosition(s.length() + 1)


# uicommon.py:884 PrivateShopPriceInputDialog.GetText
func GetText() -> String:
	var txt: String = str(self.inputValue.GetText())
	if txt.is_empty():
		return "0"
	return txt


# uicommon.py:890 PrivateShopPriceInputDialog.SetMarketValue
func SetMarketValue(gold: int, cheque: int) -> void:
	self.marketGoldValue = gold * self.itemCount
	self.marketChequeValue = cheque * self.itemCount

	if gold:
		self.marketMoneyText.SetText(localeInfo.NumberToMoneyString(gold))
		if self.inputMarketPrice:
			self.InputMarketPrice()
	else:
		self.marketMoneyText.SetText(str(localeInfo.Get("PREMIUM_PRIVATE_SHOP_MARKET_PRICE_NOT_AVAILABLE")))

	if app.ENABLE_PRIVATE_SHOP_CHEQUE and self.marketChequeText:
		if not gold and not cheque:
			self.marketChequeText.Hide()
		else:
			self.marketChequeText.SetText(localeInfo.NumberToString(cheque) + " " + str(localeInfo.Get("CHEQUE_SYSTEM_UNIT_WON")))
			self.marketChequeText.Show()
			if self.inputMarketPrice:
				self.InputMarketPrice()


# uicommon.py:913 PrivateShopPriceInputDialog.SetCheque
func SetCheque(cheque) -> void:
	if not app.ENABLE_PRIVATE_SHOP_CHEQUE or not self.inputChequeValue:
		return
	var s := str(cheque)
	self.inputChequeValue.SetText(s)
	self.__OnValueUpdate()
	ime.SetCursorPosition(s.length() + 1)


# uicommon.py:929 PrivateShopPriceInputDialog.GetCheque
func GetCheque() -> String:
	if not app.ENABLE_PRIVATE_SHOP_CHEQUE or not self.inputChequeValue:
		return "0"
	var txt: String = str(self.inputChequeValue.GetText())
	if txt.is_empty():
		return "0"
	return txt


# uicommon.py:935 PrivateShopPriceInputDialog.__OnValueUpdate
func __OnValueUpdate() -> void:
	if app.ENABLE_PRIVATE_SHOP_CHEQUE:
		if self.inputValue.IsFocus():
			var money: String = str(self.inputValue.GetText())
			if money.is_empty():
				money = "0"
			else:
				var k_pos := money.find("K")
				if k_pos >= 0:
					money = money.substr(0, k_pos) + "000".repeat(money.count("K"))
			self.inputMoneyText.SetText(localeInfo.NumberToMoneyString(int(money)))
		elif self.inputChequeValue and self.inputChequeValue.IsFocus():
			var cheque: String = str(self.inputChequeValue.GetText())
			if cheque.is_empty():
				cheque = "0"
			self.inputChequeText.SetText(localeInfo.NumberToString(int(cheque)) + " " + str(localeInfo.Get("CHEQUE_SYSTEM_UNIT_WON")))


# uicommon.py:964 PrivateShopPriceInputDialog.__OnClickMarketPriceButton
func __OnClickMarketPriceButton() -> void:
	if self.inputMarketPrice:
		self.inputMarketPrice = false
		self.marketPriceButton.SetUpVisual("d:/ymir work/ui/game/premium_private_shop/mini_empty_button_default.sub")
		self.marketPriceButton.SetOverVisual("d:/ymir work/ui/game/premium_private_shop/mini_empty_button_over.sub")
		self.marketPriceButton.SetDownVisual("d:/ymir work/ui/game/premium_private_shop/mini_empty_button_down.sub")
	else:
		self.inputMarketPrice = true
		self.marketPriceButton.SetUpVisual("d:/ymir work/ui/game/premium_private_shop/mini_accept_button_default.sub")
		self.marketPriceButton.SetOverVisual("d:/ymir work/ui/game/premium_private_shop/mini_accept_button_over.sub")
		self.marketPriceButton.SetDownVisual("d:/ymir work/ui/game/premium_private_shop/mini_accept_button_down.sub")
		self.InputMarketPrice()


# uicommon.py:980 PrivateShopPriceInputDialog.InputMarketPrice
func InputMarketPrice() -> void:
	if self.marketGoldValue > 0:
		self.SetValue(str(self.marketGoldValue))
	if app.ENABLE_PRIVATE_SHOP_CHEQUE and self.marketChequeValue > 0:
		self.SetCheque(str(self.marketChequeValue))


# uicommon.py:988 PrivateShopPriceInputDialog.__OnOverInButton
func __OnOverInButton(button: String) -> void:
	if not self.toolTip:
		return
	self.toolTip.ClearToolTip()
	if button == "PRICE_HINT":
		var msg := str(localeInfo.Get("PREMIUM_PRIVATE_SHOP_MARKET_PRICE_HINT_MSG"))
		self.toolTip.SetThinBoardSize(msg.length() * 4 + 50, 10)
		self.toolTip.AppendTextLine(msg, self.toolTip.SPECIAL_TITLE_COLOR)
	elif button == "AUTO_MARKET_PRICE_INPUT":
		var msg := str(localeInfo.Get("PREMIUM_PRIVATE_SHOP_AUTO_MARKET_PRICE_INPUT_TOOLTIP"))
		self.toolTip.SetThinBoardSize(msg.length() * 4 + 50, 10)
		self.toolTip.AppendTextLine(msg, self.toolTip.SPECIAL_TITLE_COLOR)
	self.toolTip.ShowToolTip()


# uicommon.py:1002 PrivateShopPriceInputDialog.__OnOverOutButton
func __OnOverOutButton() -> void:
	if self.toolTip:
		self.toolTip.HideToolTip()


# uicommon.py:1006 PrivateShopPriceInputDialog.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.Close()
	return true
