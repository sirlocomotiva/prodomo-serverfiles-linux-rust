# Port of `client/root/uidungeontrack.py` class `MultiTextLine` (line 969).
extends "res://ui/ui/window.gd"

var textRules: Dictionary = {}
var children: Array = []


# uidungeontrack.py:970 MultiTextLine.Destroy
func Destroy():
	self.textRules = {}


# uidungeontrack.py:972 MultiTextLine.__init__
func _init():
	super._init()
	self.Destroy()
	self.AddFlag("not_pick")
	self.textRules["textRange"] = 15
	self.textRules["text"] = ""
	self.textRules["textType"] = ""
	self.textRules["fontName"] = ""
	self.textRules["hexColor"] = 0
	self.textRules["fontColor"] = 0
	self.textRules["outline"] = 0


# uidungeontrack.py:983 MultiTextLine.SetTextType
func SetTextType(textType):
	self.textRules["textType"] = textType
	self.Refresh()


# uidungeontrack.py:986 MultiTextLine.SetTextRange
func SetTextRange(textRange):
	self.textRules["textRange"] = textRange
	self.Refresh()


# uidungeontrack.py:989 MultiTextLine.SetOutline
func SetOutline(outline):
	self.textRules["outline"] = outline
	self.Refresh()


# uidungeontrack.py:992 MultiTextLine.SetPackedFontColor
func SetPackedFontColor(hexColor):
	self.textRules["hexColor"] = hexColor
	self.Refresh()


# uidungeontrack.py:995 MultiTextLine.SetFontColor
func SetFontColor(r, g, b):
	self.textRules["fontColor"] = [r, g, b]
	self.Refresh()


# uidungeontrack.py:998 MultiTextLine.SetFontName
func SetFontName(fontName):
	self.textRules["fontName"] = fontName
	self.Refresh()


# uidungeontrack.py:1001 MultiTextLine.SetText
func SetText(newText):
	self.textRules["text"] = newText
	self.Refresh()


# uidungeontrack.py:1004 MultiTextLine.Refresh
func Refresh():
	if str(self.textRules["text"]) == "":
		return
	self.children = []
	var outline = self.textRules["outline"]
	var fontColor = self.textRules["fontColor"]
	var hexColor = self.textRules["hexColor"]
	var yRange = self.textRules["textRange"]
	var fontName = self.textRules["fontName"]
	var textType = str(self.textRules["textType"]).split("#")
	var totalTextList = str(self.textRules["text"]).split("#")

	var xPosition = 0
	var yPosition = 0
	var width = 0
	for text in totalTextList:
		var childText = ui.TextLine_.new()
		childText.SetParent(self)
		childText.AddFlag("not_pick")
		childText.SetPosition(xPosition, yPosition)
		if str(fontName) != "":
			childText.SetFontName(fontName)
		if not UiUtil.eq(hexColor, 0):
			childText.SetPackedFontColor(hexColor)
		if fontColor is Array and fontColor.size() >= 3:
			childText.SetFontColor(fontColor[0], fontColor[1], fontColor[2])
		if outline:
			childText.SetOutline()
		self.AddTextType(childText, textType)
		childText.SetText(str(text))
		var tsize = childText.GetTextSize()
		if tsize[0] > width:
			width = tsize[0]
		childText.Show()
		self.children.append(childText)
		yPosition += yRange


# uidungeontrack.py:1040 MultiTextLine.AddTextType
func AddTextType(text, typeArg):
	if typeArg.size() != 2:
		return
	var firstToken = typeArg[0]
	var secondToken = typeArg[1]
	if firstToken == "vertical":
		if secondToken == "top":
			text.SetVerticalAlignTop()
		elif secondToken == "bottom":
			text.SetVerticalAlignBottom()
		elif secondToken == "center":
			text.SetVerticalAlignCenter()
	elif firstToken == "horizontal":
		if secondToken == "left":
			text.SetHorizontalAlignLeft()
		elif secondToken == "right":
			text.SetHorizontalAlignRight()
		elif secondToken == "center":
			text.SetHorizontalAlignCenter()
	elif firstToken == "all_align":
		if secondToken == "1":
			text.SetHorizontalAlignCenter()
			text.SetVerticalAlignCenter()
			text.SetWindowHorizontalAlignCenter()
			text.SetWindowVerticalAlignCenter()
