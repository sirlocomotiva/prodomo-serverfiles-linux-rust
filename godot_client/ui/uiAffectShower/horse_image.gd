extends "res://ui/ui/expanded_image_box.gd"
## Port of `HorseImage` from `client/root/uiaffectshower.py:127`.

const FILE_PATH = "d:/ymir work/ui/pattern/HorseState/"
const FILE_DICT = {
	0: FILE_PATH + "00.dds",
	1: FILE_PATH + "00.dds",
	2: FILE_PATH + "00.dds",
	3: FILE_PATH + "00.dds",
	10: FILE_PATH + "10.dds",
	11: FILE_PATH + "11.dds",
	12: FILE_PATH + "12.dds",
	13: FILE_PATH + "13.dds",
	20: FILE_PATH + "20.dds",
	21: FILE_PATH + "21.dds",
	22: FILE_PATH + "22.dds",
	23: FILE_PATH + "23.dds",
	30: FILE_PATH + "30.dds",
	31: FILE_PATH + "31.dds",
	32: FILE_PATH + "32.dds",
	33: FILE_PATH + "33.dds",
}

var toolTip = null


# uiaffectshower.py:150 __init__
func _init() -> void:
	super._init()
	toolTip = uiToolTip.ToolTip.new(100)
	toolTip.HideToolTip()


# uiaffectshower.py:157 __GetHorseGrade
func __GetHorseGrade(level):
	if 0 == level:
		return 0
	return int((level - 1) / 10) + 1


# uiaffectshower.py:163 SetState
func SetState(level, health, battery):
	if toolTip != null:
		toolTip.ClearToolTip()

	if level > 0:
		var grade = __GetHorseGrade(level)
		var levelList = localeInfo.Get("LEVEL_LIST")
		if grade < len(levelList):
			__AppendText(levelList[grade])
		else:
			return

		var healthList = localeInfo.Get("HEALTH_LIST")
		if health < len(healthList):
			var healthName = healthList[health]
			if len(healthName) > 0:
				__AppendText(healthName)
		else:
			return

		if health > 0 and battery == 0:
			__AppendText(localeInfo.Get("NEEFD_REST"))

		var key = health * 10 + battery
		if FILE_DICT.has(key):
			LoadImage(FILE_DICT[key])

	SetScale(0.9, 0.9)


# uiaffectshower.py:200 __AppendText
func __AppendText(text):
	if toolTip != null:
		toolTip.AppendTextLine(text)
		toolTip.ResizeToolTip()


# uiaffectshower.py:215 OnMouseOverIn
func OnMouseOverIn():
	if toolTip != null:
		toolTip.ShowToolTip()


# uiaffectshower.py:221 OnMouseOverOut
func OnMouseOverOut():
	if toolTip != null:
		toolTip.HideToolTip()
