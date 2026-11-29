extends "res://ui/ui/expanded_image_box.gd"
## Port of `SungMaAffectImage` from `client/root/uiaffectshower.py:81`.

var sungmaStr = 0
var sungmaHp = 0
var sungmaMove = 0
var sungmaImmune = 0
var toolTip = null


# uiaffectshower.py:82 __init__
func _init(pStr = 0, pHp = 0, pMove = 0, pImmune = 0) -> void:
	super._init()
	sungmaStr = pStr
	sungmaHp = pHp
	sungmaMove = pMove
	sungmaImmune = pImmune
	toolTip = uiToolTip.ToolTip.new(100)
	toolTip.HideToolTip()


# uiaffectshower.py:93 SetSungmaValue
func SetSungmaValue(pStr, pHp, pMove, pImmune):
	sungmaStr = pStr
	sungmaHp = pHp
	sungmaMove = pMove
	sungmaImmune = pImmune
	Refresh()


# uiaffectshower.py:101 Refresh
func Refresh():
	var fileName = "d:/ymir work/ui/skill/common/affect/sungma_buff.sub"
	LoadImage(fileName)
	SetScale(0.9, 0.9)
	if toolTip != null:
		toolTip.ClearToolTip()
		toolTip.AppendSpace(5)
		toolTip.AutoAppendTextLine(localeInfo.Get("TOOLTIP_AFFECT_SUNGMA_DESC"), toolTip.TITLE_COLOR, false)
		toolTip.AutoAppendTextLine(localeInfo.Get("TOOLTIP_AFFECT_SUNGMA_STR") % sungmaStr, toolTip.FONT_COLOR, false)
		toolTip.AutoAppendTextLine(localeInfo.Get("TOOLTIP_AFFECT_SUNGMA_HP") % sungmaHp, toolTip.FONT_COLOR, false)
		toolTip.AutoAppendTextLine(localeInfo.Get("TOOLTIP_AFFECT_SUNGMA_MOVE") % sungmaMove, toolTip.FONT_COLOR, false)
		toolTip.AutoAppendTextLine(localeInfo.Get("TOOLTIP_AFFECT_SUNGMA_IMMUNE") % sungmaImmune, toolTip.FONT_COLOR, false)
		toolTip.ResizeToolTip()


# uiaffectshower.py:121 OnMouseOverIn
func OnMouseOverIn():
	if toolTip != null:
		toolTip.ShowToolTip()


# uiaffectshower.py:124 OnMouseOverOut
func OnMouseOverOut():
	if toolTip != null:
		toolTip.HideToolTip()
