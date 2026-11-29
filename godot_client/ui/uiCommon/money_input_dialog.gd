# Port of `client/root/uicommon.py` class `MoneyInputDialog` (line 428).
extends "res://ui/ui/script_window.gd"


var moneyHeaderText: String = ""
var board = null
var acceptButton = null
var cancelButton = null
var inputValue = null
var moneyText = null


# uicommon.py:430 MoneyInputDialog.__init__
func _init() -> void:
	super()
	self.moneyHeaderText = str(localeInfo.Get("MONEY_INPUT_DIALOG_SELLPRICE"))
	self.__CreateDialog()
	self.SetMaxLength(20)


# uicommon.py:440 MoneyInputDialog.__CreateDialog
func __CreateDialog() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/moneyinputdialog.py")

	var getObject = self.GetChild
	self.board = self.GetChild("board")
	self.acceptButton = getObject.call("AcceptButton")
	self.cancelButton = getObject.call("CancelButton")
	self.inputValue = getObject.call("InputValue")
	self.inputValue.SetNumberMode()
	self.inputValue.SetIMEUpdateEvent(self.__OnValueUpdate)
	self.moneyText = getObject.call("MoneyValue")


# uicommon.py:454 MoneyInputDialog.Open
func Open() -> void:
	self.inputValue.SetText("")
	self.inputValue.SetFocus()
	self.__OnValueUpdate()
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uicommon.py:462 MoneyInputDialog.Close
func Close() -> void:
	self.ClearDictionary()
	self.board = null
	self.acceptButton = null
	self.cancelButton = null
	self.inputValue = null
	self.moneyText = null
	self.Hide()


# uicommon.py:470 MoneyInputDialog.SetTitle
func SetTitle(name: String) -> void:
	self.board.SetTitleName(name)


# uicommon.py:473 MoneyInputDialog.SetFocus
func SetFocus() -> void:
	self.inputValue.SetFocus()


# uicommon.py:476 MoneyInputDialog.SetMaxLength
func SetMaxLength(length: int) -> void:
	length = mini(13, length)
	self.inputValue.SetMax(length)


# uicommon.py:480 MoneyInputDialog.SetMoneyHeaderText
func SetMoneyHeaderText(text: String) -> void:
	self.moneyHeaderText = text


# uicommon.py:483 MoneyInputDialog.SetAcceptEvent
func SetAcceptEvent(cb) -> void:
	self.acceptButton.SetEvent(cb)
	self.inputValue.SetReturnEvent(cb)


# uicommon.py:487 MoneyInputDialog.SetCancelEvent
func SetCancelEvent(cb) -> void:
	self.board.SetCloseEvent(cb)
	self.cancelButton.SetEvent(cb)
	self.inputValue.SetEscapeEvent(cb)


# uicommon.py:492 MoneyInputDialog.SetValue
func SetValue(value) -> void:
	var s := str(value)
	self.inputValue.SetText(s)
	self.__OnValueUpdate()
	ime.SetCursorPosition(s.length())


# uicommon.py:499 MoneyInputDialog.GetText
func GetText():
	return self.inputValue.GetText()


# uicommon.py:502 MoneyInputDialog.__OnValueUpdate
func __OnValueUpdate() -> void:
	var text: String = str(self.inputValue.GetText())
	var money: int = 0
	if not text.is_empty() and text.is_valid_int() and not text.begins_with("-") and not text.begins_with("+"):
		money = int(text)
	self.moneyText.SetText(self.moneyHeaderText + localeInfo.NumberToMoneyString(money))
