# Port of `client/root/uicommon.py` class `PopupDialog` (line 12).
extends "res://ui/ui/script_window.gd"

var board = null
var message = null
var accceptButton = null
var acceptEvent = Callable()


# uicommon.py:14 PopupDialog.__init__
func _init() -> void:
	super()
	self.__LoadDialog()
	self.acceptEvent = Callable()


# uicommon.py:22 PopupDialog.__LoadDialog
func __LoadDialog() -> void:
	var layoutLoader = ui.UILayoutLoader.new()
	layoutLoader.LoadScriptFile(self, "UIScript/PopupDialog.py")

	self.board = self.GetChild("board")
	self.message = self.GetChild("message")
	self.accceptButton = self.GetChild("accept")
	self.accceptButton.SetEvent(self.Close)


# uicommon.py:36 PopupDialog.Open
func Open() -> void:
	self.SetCenterPosition()
	self.SetTop()
	self.Show()


# uicommon.py:41 PopupDialog.Close
func Close() -> void:
	self.Hide()
	if self.acceptEvent is Callable and self.acceptEvent.is_valid():
		self.acceptEvent.call()


# uicommon.py:45 PopupDialog.Destroy
func Destroy() -> void:
	self.Close()
	self.ClearDictionary()


# uicommon.py:49 PopupDialog.SetWidth
func SetWidth(width) -> void:
	var height = self.GetHeight()
	self.SetSize(width, height)
	self.board.SetSize(width, height)
	self.SetCenterPosition()
	self.UpdateRect()


# uicommon.py:56 PopupDialog.SetText
func SetText(text: String) -> void:
	self.message.SetText(text)


# uicommon.py:59 PopupDialog.SetAcceptEvent
func SetAcceptEvent(cb) -> void:
	self.acceptEvent = cb


# uicommon.py:62 PopupDialog.SetButtonName
func SetButtonName(name: String) -> void:
	self.accceptButton.SetText(name)


# uicommon.py:65 PopupDialog.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.Close()
	return true


# uicommon.py:69 PopupDialog.OnIMEReturn
func OnIMEReturn() -> bool:
	self.Close()
	return true


# uicommon.py:73 PopupDialog.GetTextSize (app.ENABLE_EXTEND_INVEN_SYSTEM)
func GetTextSize():
	if self.message:
		return self.message.GetTextSize()
	return [0, 0]


# uicommon.py:77 PopupDialog.GetLineHeight (app.ENABLE_EXTEND_INVEN_SYSTEM)
func GetLineHeight():
	if self.message:
		return self.message.GetLineHeight()
	return 0


# uicommon.py:81 PopupDialog.SetLineHeight (app.ENABLE_EXTEND_INVEN_SYSTEM)
func SetLineHeight(height) -> void:
	self.message.SetLineHeight(height)


# uicommon.py:83 PopupDialog.GetTextLineCount (app.ENABLE_EXTEND_INVEN_SYSTEM)
func GetTextLineCount():
	return self.message.GetTextLineCount()
