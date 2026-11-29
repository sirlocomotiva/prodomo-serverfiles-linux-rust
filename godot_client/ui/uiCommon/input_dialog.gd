# Port of `client/root/uicommon.py` class `InputDialog` (line 87).
#
# `self.inputValue.OnIMEReturn = event` and `.OnPressEscapeKey = event` replace the EditLine's
# own handlers on that one instance; a GDScript object cannot replace a method, so the port sets
# the EditLine's return and escape events, which its OnIMEReturn and OnPressEscapeKey call
# (ui.py:1589, :1595). The difference: the EditLine's OnIMEReturn plays sound/ui/click.wav
# before the event, which the replaced handler did not.
extends "res://ui/ui/script_window.gd"

var board
var acceptButton
var cancelButton
var inputSlot
var inputValue


# uicommon.py:89 InputDialog.__init__. InputDialogWithDescription runs ScriptWindow's __init__
# and its own __CreateDialog, not this one's (uicommon.py:172): it passes false.
func _init(createDialog = true):
	super()
	if createDialog:
		self.__CreateDialog()


# uicommon.py:97 InputDialog.__CreateDialog
func __CreateDialog():
	var pyScrLoader = ui.PythonScriptLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/inputdialog.py")

	var getObject = self.GetChild
	self.board = getObject.call("Board")
	self.acceptButton = getObject.call("AcceptButton")
	self.cancelButton = getObject.call("CancelButton")
	self.inputSlot = getObject.call("InputSlot")
	self.inputValue = getObject.call("InputValue")


# uicommon.py:109 InputDialog.Open
func Open():
	self.inputValue.SetFocus()
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uicommon.py:115 InputDialog.Close
func Close():
	self.ClearDictionary()
	self.board = null
	self.acceptButton = null
	self.cancelButton = null
	self.inputSlot = null
	self.inputValue = null
	self.Hide()


# uicommon.py:124 InputDialog.SetTitle
func SetTitle(name):
	self.board.SetTitleName(name)


# uicommon.py:127 InputDialog.SetNumberMode
func SetNumberMode():
	self.inputValue.SetNumberMode()


# uicommon.py:130 InputDialog.SetSecretMode
func SetSecretMode():
	self.inputValue.SetSecret()


# uicommon.py:133 InputDialog.SetFocus
func SetFocus():
	self.inputValue.SetFocus()


# uicommon.py:136 InputDialog.SetMaxLength
func SetMaxLength(length):
	var width = length * 6 + 10
	self.SetBoardWidth(max(width + 50, 160))
	self.SetSlotWidth(width)
	self.inputValue.SetMax(length)


# uicommon.py:142 InputDialog.SetSlotWidth
func SetSlotWidth(width):
	self.inputSlot.SetSize(width, self.inputSlot.GetHeight())
	self.inputValue.SetSize(width, self.inputValue.GetHeight())
	if self.IsRTL():
		self.inputValue.SetPosition(self.inputValue.GetWidth(), 0)


# uicommon.py:148 InputDialog.SetBoardWidth
func SetBoardWidth(width):
	self.SetSize(max(width + 50, 160), self.GetHeight())
	self.board.SetSize(max(width + 50, 160), self.GetHeight())
	if self.IsRTL():
		self.board.SetPosition(self.board.GetWidth(), 0)
	self.UpdateRect()


# uicommon.py:155 InputDialog.SetAcceptEvent
func SetAcceptEvent(event):
	self.acceptButton.SetEvent(event)
	self.inputValue.SetReturnEvent(event)


# uicommon.py:159 InputDialog.SetCancelEvent
func SetCancelEvent(event):
	self.board.SetCloseEvent(event)
	self.cancelButton.SetEvent(event)
	self.inputValue.SetEscapeEvent(event)


# uicommon.py:164 InputDialog.GetText
func GetText():
	return self.inputValue.GetText()
