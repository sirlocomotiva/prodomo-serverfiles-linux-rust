extends "res://ui/ui/window.gd"
## Port of `MapTextToolTip` from `client/root/uiminimap.py:17`.

var textLine = null


# uiminimap.py:18 __init__
func _init() -> void:
	super._init()
	var tl = ui.TextLine_.new()
	tl.SetParent(self)
	tl.SetHorizontalAlignCenter()
	tl.SetOutline()
	tl.SetHorizontalAlignRight()
	tl.Show()
	textLine = tl


# uiminimap.py:32 SetText
func SetText(text):
	textLine.SetText(text)


# uiminimap.py:35 SetTooltipPosition
func SetTooltipPosition(PosX, PosY):
	if localeInfo.IsARABIC():
		var sz = textLine.GetTextSize()
		textLine.SetPosition(PosX - sz[0] - 5, PosY)
	else:
		textLine.SetPosition(PosX - 5, PosY)


# uiminimap.py:42 SetTextColor
func SetTextColor(TextColor):
	textLine.SetPackedFontColor(TextColor)


# uiminimap.py:45 GetTextSize
func GetTextSize():
	return textLine.GetTextSize()
