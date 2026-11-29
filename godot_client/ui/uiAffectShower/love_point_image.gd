extends "res://ui/ui/expanded_image_box.gd"
## Port of `LovePointImage` from `client/root/uiaffectshower.py:17`.

const FILE_PATH = "d:/ymir work/ui/pattern/LovePoint/"
const FILE_DICT = {
	0: FILE_PATH + "01.dds",
	1: FILE_PATH + "02.dds",
	2: FILE_PATH + "02.dds",
	3: FILE_PATH + "03.dds",
	4: FILE_PATH + "04.dds",
	5: FILE_PATH + "05.dds",
}

var loverName = ""
var lovePoint = 0
var toolTip = null


# uiaffectshower.py:29 __init__
func _init() -> void:
	super._init()
	loverName = ""
	lovePoint = 0
	toolTip = uiToolTip.ToolTip.new(100)
	toolTip.HideToolTip()


# uiaffectshower.py:41 SetLoverInfo
func SetLoverInfo(pName, pLovePoint):
	loverName = pName
	lovePoint = pLovePoint
	__Refresh()


# uiaffectshower.py:46 OnUpdateLovePoint
func OnUpdateLovePoint(pLovePoint):
	lovePoint = pLovePoint
	__Refresh()


# uiaffectshower.py:50 __Refresh
func __Refresh():
	lovePoint = maxi(0, lovePoint)
	lovePoint = mini(100, lovePoint)

	var loveGrade = 0
	if 0 != lovePoint:
		loveGrade = int(lovePoint / 25) + 1
	var fileName = FILE_DICT.get(loveGrade, FILE_PATH + "00.dds")
	LoadImage(fileName)
	SetScale(0.9, 0.9)

	if toolTip != null:
		toolTip.ClearToolTip()
		toolTip.SetTitle(loverName)
		toolTip.AppendTextLine(localeInfo.Get("AFF_LOVE_POINT") % lovePoint)
		toolTip.ResizeToolTip()


# uiaffectshower.py:73 OnMouseOverIn
func OnMouseOverIn():
	if toolTip != null:
		toolTip.ShowToolTip()


# uiaffectshower.py:76 OnMouseOverOut
func OnMouseOverOut():
	if toolTip != null:
		toolTip.HideToolTip()
