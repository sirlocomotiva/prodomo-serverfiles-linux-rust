# Port of `client/root/ui.py` class `MultiTextLineAuto` (line 1106).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var textRules
var children

# ui.py:1107 MultiTextLineAuto.__del__: Window's _notification already runs for every subclass.

# ui.py:1109 MultiTextLineAuto.Destroy
func Destroy():
	self.textRules = {}

# ui.py:1111 MultiTextLineAuto.__init__
func _init():
	super()
	self.Destroy()
	self.AddFlag("not_pick")
	self.textRules["textRange"] = 15
	self.textRules["text"] = ""
	self.textRules["textType"] = ""
	self.textRules["fontName"] = ""
	self.textRules["hexColor"] = 0
	self.textRules["fontColor"] = 0
	self.textRules["outline"] = 0

# ui.py:1122 MultiTextLineAuto.SetTextType
func SetTextType(textType):
	self.textRules["textType"] = textType
	self.Refresh()

# ui.py:1125 MultiTextLineAuto.SetTextRange
func SetTextRange(textRange):
	self.textRules["textRange"] = textRange
	self.Refresh()

# ui.py:1128 MultiTextLineAuto.SetOutline
func SetOutline(outline):
	self.textRules["outline"] = outline
	self.Refresh()

# ui.py:1131 MultiTextLineAuto.SetPackedFontColor
func SetPackedFontColor(hexColor):
	self.textRules["hexColor"] = hexColor
	self.Refresh()

# ui.py:1134 MultiTextLineAuto.SetFontColor
func SetFontColor(r, g, b):
	self.textRules["fontColor"] = [r, g, b]
	self.Refresh()

# ui.py:1137 MultiTextLineAuto.SetFontName
func SetFontName(fontName):
	self.textRules["fontName"] = fontName
	self.Refresh()

# ui.py:1140 MultiTextLineAuto.SetText
func SetText(newText):
	self.textRules["text"] = newText
	self.Refresh()

# ui.py:1143 MultiTextLineAuto.Refresh
func Refresh():
	var textRules
	var outline
	var fontColor
	var hexColor
	var yRange
	var fontName
	var textTypeList
	var totalTextList
	var xPosition
	var yPosition
	var width
	var text
	var childText
	var textType
	textRules = self.textRules
	if (UiUtil.eq(textRules["text"], "")):
		return null
	self.children = []
	outline = textRules["outline"]
	fontColor = textRules["fontColor"]
	hexColor = textRules["hexColor"]
	yRange = textRules["textRange"]
	fontName = textRules["fontName"]
	textTypeList = textRules["textType"].split("?")
	totalTextList = textRules["text"].split("#")
	var _t1 = [0, 0]
	xPosition = _t1[0]
	yPosition = _t1[1]
	width = 0
	for _i2 in totalTextList:
		text = _i2
		childText = ui.TextLine_.new()
		childText.SetParent(self)
		childText.AddFlag("not_pick")
		childText.SetPosition(xPosition, yPosition)
		if (not UiUtil.eq(fontName, "")):
			childText.SetFontName(fontName)
		if (not UiUtil.eq(hexColor, 0)):
			childText.SetPackedFontColor(hexColor)
		if (not UiUtil.eq(fontColor, 0)):
			Callable(childText, "SetFontColor").callv(fontColor)
		if outline:
			childText.SetOutline()
		for _i3 in textTypeList:
			textType = _i3
			self.AddTextType(childText, textType.split("#"))
		childText.SetText(str(text))
		if (childText.GetTextSize()[0] > width):
			width = childText.GetTextSize()[0]
		childText.Show()
		self.children.append(childText)
		yPosition += yRange

# ui.py:1181 MultiTextLineAuto.AddTextType
func AddTextType(text, typeArg):
	var _typeDict
	var firstToken
	var secondToken
	var textType
	var rule
	if (len(typeArg) != 2):
		return null
	_typeDict = {"vertical": {"top": text.SetVerticalAlignTop, "bottom": text.SetVerticalAlignBottom, "center": text.SetVerticalAlignCenter}, "horizontal": {"left": text.SetHorizontalAlignLeft, "right": text.SetHorizontalAlignRight, "center": text.SetHorizontalAlignCenter}, "all_align": {"1": [text.SetHorizontalAlignCenter, text.SetVerticalAlignCenter, text.SetWindowHorizontalAlignCenter, text.SetWindowVerticalAlignCenter]}}
	var _t1 = Array(typeArg)
	firstToken = _t1[0]
	secondToken = _t1[1]
	if _typeDict.has(firstToken):
		textType = _typeDict[firstToken][secondToken] if _typeDict[firstToken].has(secondToken) else null
		if (textType != null):
			if (textType is Array):
				for _i2 in textType:
					rule = _i2
					rule.call()
			else:
				textType.call()
