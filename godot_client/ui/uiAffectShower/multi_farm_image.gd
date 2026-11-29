extends "res://ui/ui/expanded_image_box.gd"
## Port of `MultiFarmImage` from `client/root/uiaffectshower.py:308`.

var multiFarmStatus = 0
var players = []


# uiaffectshower.py:312 Destroy
func Destroy():
	multiFarmStatus = 0
	players = []


# uiaffectshower.py:316 __init__
func _init() -> void:
	super._init()
	Destroy()


# uiaffectshower.py:320 SetMultiFarmInfo
func SetMultiFarmInfo(status):
	multiFarmStatus = status
	if multiFarmStatus:
		LoadImage("d:/ymir work/ui/game/farm/can_farm.tga")
	else:
		LoadImage("d:/ymir work/ui/game/farm/cant_farm.tga")


# uiaffectshower.py:327 OnMouseOverIn
func OnMouseOverIn():
	var iface = constInfo.GetInterfaceInstance()
	if iface != null and iface.tooltipItem != null:
		iface.tooltipItem.ClearToolTip()
		iface.tooltipItem.AutoAppendTextLine("|cffF1E6C0" + str(localeInfo.Get("MULTI_FARM_TITLE")), false)
		iface.tooltipItem.AppendSpace(5)
		iface.tooltipItem.AutoAppendTextLine(localeInfo.Get("MULTI_FARM_TEXT"), false)
		iface.tooltipItem.AppendSpace(5)
		for pName in players:
			iface.tooltipItem.AutoAppendTextLine("|cffF1E6C0" + str(pName), false)
			iface.tooltipItem.AppendSpace(5)
		iface.tooltipItem.ShowToolTip()


# uiaffectshower.py:341 OnMouseOverOut
func OnMouseOverOut():
	var iface = constInfo.GetInterfaceInstance()
	if iface != null and iface.tooltipItem != null:
		iface.tooltipItem.HideToolTip()
