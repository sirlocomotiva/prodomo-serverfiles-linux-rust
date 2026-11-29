# Port of `client/root/uicommon.py` class `InputNewPinCodeDialog` (line 674).
extends "res://ui/ui/script_window.gd"

var board = null
var acceptButton = null
var cancelButton = null
var pinCodeSlot = null
var pinCodeSlotCheck = null
var pinCodeValue = null
var pinCodeValueCheck = null


# uicommon.py:675 InputNewPinCodeDialog.__init__
func _init() -> void:
	super()
	self.__CreateDialog()


# uicommon.py:682 InputNewPinCodeDialog.__CreateDialog
func __CreateDialog() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/InputNewPinCodeDialog.py")

	var getObject = self.GetChild
	self.board = getObject.call("Board")
	self.acceptButton = getObject.call("AcceptButton")
	self.cancelButton = getObject.call("CancelButton")
	self.pinCodeSlot = getObject.call("PinCodeSlot")
	self.pinCodeSlotCheck = getObject.call("PinCodeSlotCheck")
	self.pinCodeValue = getObject.call("PinCodeValue")
	self.pinCodeValueCheck = getObject.call("PinCodeValueCheck")

	self.pinCodeValue.SetTabEvent(func(): self.OnNextFocus(1))
	self.pinCodeValueCheck.SetTabEvent(func(): self.OnNextFocus(2))


# uicommon.py:698 InputNewPinCodeDialog.OnNextFocus
func OnNextFocus(arg: int) -> void:
	if 1 == arg:
		self.pinCodeValue.KillFocus()
		self.pinCodeValueCheck.SetFocus()
	elif 2 == arg:
		self.pinCodeValueCheck.KillFocus()
		self.pinCodeValue.SetFocus()


# uicommon.py:706 InputNewPinCodeDialog.Open
func Open() -> void:
	self.pinCodeValue.SetFocus()
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uicommon.py:712 InputNewPinCodeDialog.Destroy
func Destroy() -> void:
	self.Close()


# uicommon.py:715 InputNewPinCodeDialog.Close
func Close() -> void:
	self.ClearDictionary()
	self.board = null
	self.acceptButton = null
	self.cancelButton = null
	self.pinCodeSlot = null
	self.pinCodeSlotCheck = null
	self.pinCodeValue = null
	self.pinCodeValueCheck = null
	self.Hide()


# uicommon.py:726 InputNewPinCodeDialog.SetTitle
func SetTitle(name: String) -> void:
	self.board.SetTitleName(name)


# uicommon.py:729 InputNewPinCodeDialog.SetNumberMode
func SetNumberMode() -> void:
	self.pinCodeValue.SetNumberMode()
	self.pinCodeValueCheck.SetNumberMode()


# uicommon.py:733 InputNewPinCodeDialog.SetUseCodePage
func SetUseCodePage(bUse: bool = true) -> void:
	self.pinCodeValue.SetUseCodePage(bUse)
	self.pinCodeValueCheck.SetUseCodePage(bUse)


# uicommon.py:737 InputNewPinCodeDialog.SetSecretMode
func SetSecretMode() -> void:
	self.pinCodeValue.SetSecret()
	self.pinCodeValueCheck.SetSecret()


# uicommon.py:741 InputNewPinCodeDialog.SetFocus
func SetFocus() -> void:
	self.pinCodeValue.SetFocus()


# uicommon.py:744 InputNewPinCodeDialog.SetAcceptEvent
func SetAcceptEvent(cb) -> void:
	self.acceptButton.SetEvent(cb)
	self.pinCodeValueCheck.SetReturnEvent(cb)


# uicommon.py:748 InputNewPinCodeDialog.SetCancelEvent
func SetCancelEvent(cb) -> void:
	self.board.SetCloseEvent(cb)
	self.cancelButton.SetEvent(cb)
	self.pinCodeValue.SetEscapeEvent(cb)
	self.pinCodeValueCheck.SetEscapeEvent(cb)


# uicommon.py:754 InputNewPinCodeDialog.GetText
func GetText():
	return self.pinCodeValue.GetText()


# uicommon.py:757 InputNewPinCodeDialog.GetTextCheck
func GetTextCheck():
	return self.pinCodeValueCheck.GetText()
