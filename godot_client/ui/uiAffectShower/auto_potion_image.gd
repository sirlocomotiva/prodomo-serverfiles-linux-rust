extends "res://ui/ui/expanded_image_box.gd"
## Port of `AutoPotionImage` from `client/root/uiaffectshower.py:229`.


const FILE_PATH_HP = "d:/ymir work/ui/pattern/auto_hpgauge/"
const FILE_PATH_SP = "d:/ymir work/ui/pattern/auto_spgauge/"

var loverName = ""
var lovePoint = 0
var potionType = 0
var filePath = ""
var toolTip = null


# uiaffectshower.py:234 __init__
func _init() -> void:
	super._init()
	loverName = ""
	lovePoint = 0
	potionType = player.AUTO_POTION_TYPE_HP
	filePath = ""
	toolTip = uiToolTip.ToolTip.new(100)
	toolTip.HideToolTip()


# uiaffectshower.py:248 SetPotionType
func SetPotionType(pType):
	potionType = pType
	if player.AUTO_POTION_TYPE_HP == pType:
		filePath = FILE_PATH_HP
	elif player.AUTO_POTION_TYPE_SP == pType:
		filePath = FILE_PATH_SP


# uiaffectshower.py:257 OnUpdateAutoPotionImage
func OnUpdateAutoPotionImage():
	__Refresh()


# uiaffectshower.py:260 __Refresh
func __Refresh():
	var info = player.GetAutoPotionInfo(potionType)
	var currentAmount = info[1]
	var totalAmount = info[2]

	var amountPercent = 100.0
	if totalAmount != 0:
		amountPercent = (float(currentAmount) / float(totalAmount)) * 100.0
	var grade = int(ceil(amountPercent / 20.0))

	if 5.0 > amountPercent:
		grade = 0
	if 80.0 < amountPercent:
		grade = 4
		if 90.0 < amountPercent:
			grade = 5

	var fileName = filePath + "%02d.dds" % grade
	LoadImage(fileName)
	SetScale(0.9, 0.9)

	if toolTip != null:
		toolTip.ClearToolTip()
		# Defect: uiaffectshower.py:291 compared against Python builtin `type` instead of `self.potionType`
		if player.AUTO_POTION_TYPE_HP == potionType:
			toolTip.SetTitle(localeInfo.Get("TOOLTIP_AUTO_POTION_HP"))
		else:
			toolTip.SetTitle(localeInfo.Get("TOOLTIP_AUTO_POTION_SP"))
		toolTip.AppendTextLine(localeInfo.Get("TOOLTIP_AUTO_POTION_REST") % amountPercent)
		toolTip.ResizeToolTip()


# uiaffectshower.py:299 OnMouseOverIn
func OnMouseOverIn():
	if toolTip != null:
		toolTip.ShowToolTip()


# uiaffectshower.py:302 OnMouseOverOut
func OnMouseOverOut():
	if toolTip != null:
		toolTip.HideToolTip()
