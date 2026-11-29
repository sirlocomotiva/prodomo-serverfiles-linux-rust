extends "res://ui/ui/thin_board.gd"
## Port of `AllianceTargetBoard` from `client/root/uitarget.py:1069`.



# uitarget.py:1070 TextToolTip
class TextToolTip extends "res://ui/ui/window.gd":

	var textLine = null

	func _init() -> void:
		super._init("TOP_MOST")
		textLine = ui.TextLine_.new()
		textLine.SetParent(self)
		textLine.SetHorizontalAlignCenter()
		textLine.SetOutline()
		textLine.Show()

	func SetText(text):
		textLine.SetText(text)

	func OnRender():
		var mpos = wndMgr.GetMousePosition()
		textLine.SetPosition(mpos[0], mpos[1] + 30)


var name = null
var hpGauge = null
var toolTipHP = null
var nameLength = 0
var vid = 0


# uitarget.py:1091 __init__
func _init() -> void:
	super._init()
	name = ui.TextLine_.new()
	name.SetParent(self)
	name.SetDefaultFontName()
	name.SetOutline()
	name.Show()

	hpGauge = ui.Gauge.new()
	hpGauge.SetParent(self)
	hpGauge.MakeGauge(80, "red")
	hpGauge.SetPosition(10, 25)
	hpGauge.SetShowToolTipEvent(Callable(hpGauge, "ShowToolTip"))
	hpGauge.SetHideToolTipEvent(Callable(hpGauge, "HideToolTip"))
	hpGauge.Hide()

	toolTipHP = TextToolTip.new()
	toolTipHP.Hide()

	Initialize()
	ResetTargetBoard()


# uitarget.py:1122 Initialize
func Initialize():
	nameLength = 0
	vid = 0


# uitarget.py:1126 Destroy
func Destroy():
	name = null
	hpGauge = null
	# Defect: uitarget.py:1129,1135 referenced `self.tooltipHP` instead of `self.toolTipHP`
	toolTipHP = null
	Initialize()


# uitarget.py:1133 Close
func Close():
	Initialize()
	if toolTipHP != null:
		toolTipHP.Hide()
	Hide()


# uitarget.py:1138 ResetTargetBoard
func ResetTargetBoard():
	Initialize()
	name.SetPosition(0, 13)
	name.SetHorizontalAlignCenter()
	name.SetWindowHorizontalAlignCenter()
	hpGauge.Hide()
	SetSize(100, 40)


# uitarget.py:1148 SetTargetVID
func SetTargetVID(pVid):
	vid = pVid


# uitarget.py:1151 SetTarget
func SetTarget(pVid):
	SetTargetVID(pVid)
	SetTargetName(chr.GetNameByVID(pVid))


# uitarget.py:1157 GetTargetVID
func GetTargetVID():
	return vid


# uitarget.py:1160 SetTargetName
func SetTargetName(pName):
	nameLength = len(pName)
	name.SetText(pName)


# uitarget.py:1164 SetHP
func SetHP(hp, hpMax):
	hp = mini(hp, hpMax)
	if hp > 0:
		SetSize(100, GetHeight())
		if localeInfo.IsARABIC():
			name.SetPosition(GetWidth() - 10, 10)
		else:
			name.SetPosition(10, 10)
		name.SetWindowHorizontalAlignLeft()
		name.SetHorizontalAlignLeft()
		hpGauge.Show()
		UpdatePosition()

	hpGauge.SetPercentage(hp, hpMax)
	hpGauge.SetToolTipText("%s : %d / %d" % [localeInfo.Get("TASKBAR_HP"), hp, hpMax])


# uitarget.py:1182 UpdatePosition
func UpdatePosition():
	SetPosition(wndMgr.GetScreenWidth() - GetWidth() - 18, 250)


# uitarget.py:1186 IsOut
func IsOut():
	if toolTipHP != null:
		toolTipHP.Hide()


# uitarget.py:1190 IsIn
func IsIn(_checkChilds = false):
	if toolTipHP != null:
		toolTipHP.Show()


# uitarget.py:1195 SetMouseEvent
func SetMouseEvent():
	pass
