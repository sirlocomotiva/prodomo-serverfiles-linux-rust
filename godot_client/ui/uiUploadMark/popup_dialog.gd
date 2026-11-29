# Port of `client/root/uiuploadmark.py` class `PopupDialog` (line 72).
extends "res://ui/ui/script_window.gd"

var textLine
var okButton


# uiuploadmark.py:73 PopupDialog.__init__
func _init(_parent = null):
	super._init()
	self.__Load()
	self.__Bind()


# uiuploadmark.py:84 PopupDialog.__Load
func __Load():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/PopupDialog.py")


# uiuploadmark.py:92 PopupDialog.__Bind
func __Bind():
	self.textLine = self.GetChild("message")
	self.okButton = self.GetChild("accept")
	self.okButton.SetEvent(self.__OnOK)


# uiuploadmark.py:102 PopupDialog.Open
func Open(msg):
	self.textLine.SetText(msg)
	self.SetCenterPosition()
	self.Show()
	self.SetTop()


# uiuploadmark.py:108 PopupDialog.__OnOK
func __OnOK():
	self.Hide()
