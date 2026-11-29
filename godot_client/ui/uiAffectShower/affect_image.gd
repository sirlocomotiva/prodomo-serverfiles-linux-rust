extends "res://ui/ui/expanded_image_box.gd"
## Port of `AffectImage` from `client/root/uiaffectshower.py:350`.


var toolTip = null
var isSkillAffect = true
var description = null
var endTime = 0
var affect = null
var isClocked = true


# uiaffectshower.py:352 __init__
func _init() -> void:
	super._init()
	toolTip = uiToolTip.ToolTip.new()
	toolTip.HideToolTip()
	isSkillAffect = true
	description = null
	endTime = 0
	affect = null
	isClocked = true


# uiaffectshower.py:363 SetAffect
func SetAffect(pAffect):
	affect = pAffect


# uiaffectshower.py:366 GetAffect
func GetAffect():
	return affect


# uiaffectshower.py:369 FormatTime
func FormatTime(t):
	var secs = int(t)
	var text = ""
	var d = secs / (24 * 3600)
	secs = secs % (24 * 3600)
	var h = secs / 3600
	secs = secs % 3600
	var m = secs / 60
	secs = secs % 60
	var s = secs

	if d != 0:
		text += "%dz " % d
	if text != "" or h != 0:
		text += "%do " % h
	if text != "" or m != 0:
		text += "%dm " % m
	if text != "" or s != 0:
		text += "%ds " % s

	if len(text) > 0:
		return text.substr(0, len(text) - 1)
	return ""


# uiaffectshower.py:391 SetToolTipText
func SetToolTipText(text, _x = 0, _y = -19):
	if toolTip != null:
		toolTip.ClearToolTip()
		toolTip.AppendSpace(-5)
		toolTip.AppendDescription(text, 26)


# uiaffectshower.py:396 SetDescription
func SetDescription(pDescription):
	description = pDescription
	__UpdateDescription2()


# uiaffectshower.py:400 SetDuration
func SetDuration(duration):
	endTime = 0
	if duration > 0:
		endTime = app.GetGlobalTimeStamp() + duration
		var leftTime = FormatTime(endTime - app.GetGlobalTimeStamp())
		if toolTip != null:
			toolTip.AppendTextLine("(%s : %s)" % [localeInfo.Get("LEFT_TIME"), leftTime])
			toolTip.ResizeToolTip()


# uiaffectshower.py:408 UpdateAutoPotionDescription
func UpdateAutoPotionDescription():
	var potionType = player.AUTO_POTION_TYPE_HP if affect == chr.NEW_AFFECT_AUTO_HP_RECOVERY else player.AUTO_POTION_TYPE_SP
	var info = player.GetAutoPotionInfo(potionType)
	var currentAmount = info[1]
	var totalAmount = info[2]
	var amountPercent = 100.0
	if totalAmount != 0:
		amountPercent = (float(currentAmount) / float(totalAmount)) * 100.0
	if toolTip != null and len(toolTip.childrenList) > 0:
		toolTip.childrenList[-1].SetText(description % amountPercent)


# uiaffectshower.py:420 SetClock
func SetClock(pIsClocked):
	isClocked = pIsClocked
	SetDescription(description)


# uiaffectshower.py:424 UpdateDescription
func UpdateDescription():
	if not isClocked:
		return
	if not description:
		return
	if endTime > 0:
		var leftTime = FormatTime(endTime - app.GetGlobalTimeStamp())
		if toolTip != null and len(toolTip.childrenList) > 0:
			toolTip.childrenList[-1].SetText("(%s : %s)" % [localeInfo.Get("LEFT_TIME"), leftTime])


# uiaffectshower.py:436 __UpdateDescription2
func __UpdateDescription2():
	if not description:
		return
	SetToolTipText(description, 0, 40)


# uiaffectshower.py:444 SetSkillAffectFlag
func SetSkillAffectFlag(flag):
	isSkillAffect = flag


# uiaffectshower.py:447 IsSkillAffect
func IsSkillAffect():
	return isSkillAffect


# uiaffectshower.py:450 OnMouseOverIn
func OnMouseOverIn():
	if toolTip != null:
		toolTip.ShowToolTip()


# uiaffectshower.py:453 OnMouseOverOut
func OnMouseOverOut():
	if toolTip != null:
		toolTip.HideToolTip()
