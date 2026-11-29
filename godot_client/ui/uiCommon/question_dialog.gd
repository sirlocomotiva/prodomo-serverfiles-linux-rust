# Port of `client/root/uicommon.py` class `QuestionDialog` (line 236).
extends "res://ui/ui/script_window.gd"

var board = null
var textLine = null
var acceptButton = null
var cancelButton = null


# uicommon.py:238 QuestionDialog.__init__
func _init(createDialog = true) -> void:
	super()
	if createDialog:
		self.__CreateDialog()


# uicommon.py:245 QuestionDialog.__CreateDialog
func __CreateDialog() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/questiondialog.py")

	self.board = self.GetChild("board")
	self.textLine = self.GetChild("message")
	self.acceptButton = self.GetChild("accept")
	self.cancelButton = self.GetChild("cancel")


# uicommon.py:254 QuestionDialog.Open
func Open() -> void:
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uicommon.py:259 QuestionDialog.Close
func Close() -> void:
	self.Hide()


# uicommon.py:262 QuestionDialog.SetWidth
func SetWidth(width) -> void:
	var height = self.GetHeight()
	self.SetSize(width, height)
	self.board.SetSize(width, height)
	self.SetCenterPosition()
	self.UpdateRect()


# uicommon.py:269 QuestionDialog.SAFE_SetAcceptEvent
func SAFE_SetAcceptEvent(cb) -> void:
	self.acceptButton.SAFE_SetEvent(cb)


# uicommon.py:272 QuestionDialog.SAFE_SetCancelEvent
func SAFE_SetCancelEvent(cb) -> void:
	self.cancelButton.SAFE_SetEvent(cb)


# uicommon.py:275 QuestionDialog.SetAcceptEvent
func SetAcceptEvent(cb) -> void:
	self.acceptButton.SetEvent(cb)


# uicommon.py:278 QuestionDialog.SetCancelEvent
func SetCancelEvent(cb) -> void:
	self.cancelButton.SetEvent(cb)


# uicommon.py:281 QuestionDialog.SetText
func SetText(text: String) -> void:
	self.textLine.SetText(text)


# uicommon.py:284 QuestionDialog.SetAcceptText
func SetAcceptText(text: String) -> void:
	self.acceptButton.SetText(text)


# uicommon.py:287 QuestionDialog.SetCancelText
func SetCancelText(text: String) -> void:
	self.cancelButton.SetText(text)


# uicommon.py:290 QuestionDialog.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.Close()
	return true


# uicommon.py:295 QuestionDialog.GetTextSize (app.ENABLE_EXTEND_INVEN_SYSTEM)
func GetTextSize():
	if self.textLine:
		return self.textLine.GetTextSize()
	return [0, 0]


# uicommon.py:299 QuestionDialog.GetLineHeight (app.ENABLE_EXTEND_INVEN_SYSTEM)
func GetLineHeight():
	if self.textLine:
		return self.textLine.GetLineHeight()
	return 0


# uicommon.py:303 QuestionDialog.SetLineHeight (app.ENABLE_EXTEND_INVEN_SYSTEM)
func SetLineHeight(height) -> void:
	self.textLine.SetLineHeight(height)


# uicommon.py:305 QuestionDialog.GetTextLineCount (app.ENABLE_EXTEND_INVEN_SYSTEM)
func GetTextLineCount():
	return self.textLine.GetTextLineCount()
