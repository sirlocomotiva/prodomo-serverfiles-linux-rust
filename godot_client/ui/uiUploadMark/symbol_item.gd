# Port of `client/root/uiuploadmark.py` class `SymbolItem` (line 49).
extends ui.ListBoxEx.Item


var textLine
var canLoad = 0
var imgWidth = 0
var imgHeight = 0


# uiuploadmark.py:50 SymbolItem.__init__
func _init(fileName):
	super._init()
	self.textLine = self.__CreateTextLine(fileName)
	var info = app.GetImageInfo("upload/" + fileName)
	self.canLoad = info[0]
	self.imgWidth = info[1]
	self.imgHeight = info[2]


# uiuploadmark.py:58 SymbolItem.GetText
func GetText():
	return self.textLine.GetText()


# uiuploadmark.py:61 SymbolItem.SetSize
func SetSize(_width, height):
	super.SetSize(6 * len(self.textLine.GetText()) + 4, height)


# uiuploadmark.py:64 SymbolItem.__CreateTextLine
func __CreateTextLine(fileName):
	var tl = ui.TextLine_.new()
	tl.SetParent(self)
	tl.SetPosition(1, 2)
	tl.SetText(fileName)
	tl.Show()
	return tl
