# Port of `client/root/uiuploadmark.py` class `MarkItem` (line 6).
extends ui.ListBoxEx.Item


var imgWidth = 0
var imgHeight = 0
var canLoad = 0
var textLine
var imgBox


# uiuploadmark.py:7 MarkItem.__init__
func _init(fileName):
	super._init()
	self.imgWidth = 0
	self.imgHeight = 0
	self.canLoad = 0
	self.textLine = self.__CreateTextLine(fileName)
	self.imgBox = self.__CreateImageBox("upload/" + fileName)


# uiuploadmark.py:18 MarkItem.GetText
func GetText():
	return self.textLine.GetText()


# uiuploadmark.py:21 MarkItem.SetSize
func SetSize(_width, height):
	super.SetSize(20 + 6 * len(self.textLine.GetText()) + 4, height)


# uiuploadmark.py:24 MarkItem.__CreateTextLine
func __CreateTextLine(fileName):
	var tl = ui.TextLine_.new()
	tl.SetParent(self)
	tl.SetPosition(20, 0)
	tl.SetText(fileName)
	tl.Show()
	return tl


# uiuploadmark.py:32 MarkItem.__CreateImageBox
func __CreateImageBox(fileName):
	var info = app.GetImageInfo(fileName)
	self.canLoad = info[0]
	self.imgWidth = info[1]
	self.imgHeight = info[2]

	if 1 == self.canLoad:
		if 16 == self.imgWidth and 12 == self.imgHeight:
			var box = ui.ImageBox.new()
			box.AddFlag("not_pick")
			box.SetParent(self)
			box.SetPosition(0, 2)
			box.LoadImage(fileName)
			box.Show()
			return box
		else:
			return 0
	else:
		return 0
