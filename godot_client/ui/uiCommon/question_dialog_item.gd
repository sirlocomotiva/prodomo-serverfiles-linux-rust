# Port of `client/root/uicommon.py` class `QuestionDialogItem` (line 308).
extends "res://ui/ui/script_window.gd"

var board = null
var textLine = null
var acceptButton = null
var destroyButton = null
var cancelButton = null


# uicommon.py:310 QuestionDialogItem.__init__
func _init() -> void:
	super()
	self.__CreateDialog()


# uicommon.py:317 QuestionDialogItem.__CreateDialog
func __CreateDialog() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/questiondialogitem.py")

	self.board = self.GetChild("board")
	self.textLine = self.GetChild("message")
	self.acceptButton = self.GetChild("accept")
	self.destroyButton = self.GetChild("destroy")
	self.cancelButton = self.GetChild("cancel")


# uicommon.py:327 QuestionDialogItem.Open
func Open() -> void:
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uicommon.py:332 QuestionDialogItem.Close
func Close() -> void:
	self.Hide()


# uicommon.py:335 QuestionDialogItem.SetWidth
func SetWidth(width) -> void:
	var height = self.GetHeight()
	self.SetSize(width, height)
	self.board.SetSize(width, height)
	self.SetCenterPosition()
	self.UpdateRect()


# uicommon.py:342 QuestionDialogItem.SAFE_SetAcceptEvent
func SAFE_SetAcceptEvent(cb) -> void:
	self.acceptButton.SAFE_SetEvent(cb)


# uicommon.py:345 QuestionDialogItem.SAFE_SetCancelEvent
func SAFE_SetCancelEvent(cb) -> void:
	self.cancelButton.SAFE_SetEvent(cb)


# uicommon.py:348 QuestionDialogItem.SetAcceptEvent
func SetAcceptEvent(cb) -> void:
	self.acceptButton.SetEvent(cb)


# uicommon.py:351 QuestionDialogItem.SetDestroyEvent
func SetDestroyEvent(cb) -> void:
	self.destroyButton.SetEvent(cb)


# uicommon.py:354 QuestionDialogItem.SetCancelEvent
func SetCancelEvent(cb) -> void:
	self.cancelButton.SetEvent(cb)


# uicommon.py:357 QuestionDialogItem.SetText
func SetText(text: String) -> void:
	self.textLine.SetText(text)


# uicommon.py:360 QuestionDialogItem.SetAcceptText
func SetAcceptText(text: String) -> void:
	self.acceptButton.SetText(text)


# uicommon.py:363 QuestionDialogItem.SetCancelText
func SetCancelText(text: String) -> void:
	self.cancelButton.SetText(text)


# uicommon.py:366 QuestionDialogItem.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.Close()
	return true
