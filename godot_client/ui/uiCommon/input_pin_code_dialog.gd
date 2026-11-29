# Port of `client/root/uicommon.py` class `InputPinCodeDialog` (line 582).
extends "res://ui/ui/script_window.gd"

var board = null
var pinCodeSlot = null
var pinCodeValue = null
var acceptButton = null
var savePinButton = null
var cancelButton = null
var toolTipButton = null
var toolTip = null


# uicommon.py:591 InputPinCodeDialog.__init__
func _init() -> void:
	super()
	self.__CreateDialog()


# uicommon.py:598 InputPinCodeDialog.__CreateDialog
func __CreateDialog() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/InputPinCodeDialog.py")

	var getObject = self.GetChild
	self.board = getObject.call("Board")
	self.pinCodeSlot = getObject.call("PinCodeSlot")
	self.pinCodeValue = getObject.call("PinCodeValue")
	self.acceptButton = getObject.call("AcceptButton")
	self.savePinButton = getObject.call("SavePinButton")
	self.cancelButton = getObject.call("CancelButton")
	self.toolTipButton = getObject.call("ToolTipButton")

	var pin_tooltip := [
		str(localeInfo.Get("PIN_CODE_TOOLTIP_LINE1")),
		str(localeInfo.Get("PIN_CODE_TOOLTIP_LINE2")),
		str(localeInfo.Get("PIN_CODE_TOOLTIP_LINE3")),
		str(localeInfo.Get("PIN_CODE_TOOLTIP_LINE4")),
		str(localeInfo.Get("PIN_CODE_TOOLTIP_LINE5")),
	]
	self.toolTip = self.CreateToolTip(str(localeInfo.Get("INPUT_PIN_CODE_DIALOG_TITLE")), pin_tooltip)
	if self.toolTip:
		self.toolTip.SetTop()
		self.toolTipButton.SetToolTipWindow(self.toolTip)


# uicommon.py:614 InputPinCodeDialog.CreateToolTip
func CreateToolTip(title: String, descList: Array):
	var tt = uiToolTip.ToolTip.new()
	tt.SetTitle(title)
	tt.AppendSpace(7)
	for desc in descList:
		tt.AutoAppendTextLine(desc)
	tt.AlignHorizonalCenter()
	tt.SetTop()
	return tt


# uicommon.py:626 InputPinCodeDialog.Open
func Open() -> void:
	self.pinCodeValue.SetFocus()
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uicommon.py:632 InputPinCodeDialog.Close
func Close() -> void:
	self.ClearDictionary()
	self.board = null
	self.toolTipButton = null
	self.toolTip = null
	self.acceptButton = null
	self.savePinButton = null
	self.cancelButton = null
	self.pinCodeSlot = null
	self.pinCodeValue = null
	self.Hide()


# uicommon.py:644 InputPinCodeDialog.SetTitle
func SetTitle(name: String) -> void:
	self.board.SetTitleName(name)


# uicommon.py:647 InputPinCodeDialog.SetNumberMode
func SetNumberMode() -> void:
	self.pinCodeValue.SetNumberMode()


# uicommon.py:650 InputPinCodeDialog.SetUseCodePage
func SetUseCodePage(bUse: bool = true) -> void:
	self.pinCodeValue.SetUseCodePage(bUse)


# uicommon.py:653 InputPinCodeDialog.SetSecretMode
func SetSecretMode() -> void:
	self.pinCodeValue.SetSecret()


# uicommon.py:656 InputPinCodeDialog.SetFocus
func SetFocus() -> void:
	self.pinCodeValue.SetFocus()


# uicommon.py:659 InputPinCodeDialog.SetAcceptEvent
func SetAcceptEvent(cb) -> void:
	self.acceptButton.SetEvent(cb)
	self.pinCodeValue.SetReturnEvent(cb)


# uicommon.py:663 InputPinCodeDialog.SetSavePinEvent
func SetSavePinEvent(cb) -> void:
	self.savePinButton.SetEvent(cb)


# uicommon.py:666 InputPinCodeDialog.SetCancelEvent
func SetCancelEvent(cb) -> void:
	self.board.SetCloseEvent(cb)
	self.cancelButton.SetEvent(cb)
	self.pinCodeValue.SetEscapeEvent(cb)


# uicommon.py:671 InputPinCodeDialog.GetText
func GetText():
	return self.pinCodeValue.GetText()
