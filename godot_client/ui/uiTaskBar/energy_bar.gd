extends "res://ui/ui/script_window.gd"
## Port of `EnergyBar` from `client/root/uitaskbar.py:136`.



# uitaskbar.py:137 TextToolTip
class TextToolTip extends "res://ui/ui/window.gd":

	var textLine = null

	func _init() -> void:
		super._init("TOP_MOST")
		SetWindowName("EnergyBar")
		textLine = ui.TextLine_.new()
		textLine.SetParent(self)
		textLine.SetHorizontalAlignCenter()
		textLine.SetOutline()
		textLine.Show()

	func SetText(text):
		textLine.SetText(text)

	func OnRender():
		var mpos = wndMgr.GetMousePosition()
		textLine.SetPosition(mpos[0], mpos[1] - 15)


var tooltipEnergy = null
var energyEmpty = null
var energyHungry = null
var energyFull = null
var energyGaugeBoard = null
var energyGaugeToolTip = null


# uitaskbar.py:158 __init__
func _init() -> void:
	super._init()
	tooltipEnergy = TextToolTip.new()
	tooltipEnergy.Show()


# uitaskbar.py:168 LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, str(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH")) + "EnergyBar.py")

	energyEmpty = GetChild("EnergyGauge_Empty")
	energyHungry = GetChild("EnergyGauge_Hungry")
	energyFull = GetChild("EnergyGauge_Full")
	energyGaugeBoard = GetChild("EnergyGauge_Board")
	energyGaugeToolTip = GetChild("EnergyGauge_ToolTip")


# uitaskbar.py:184 Destroy
func Destroy():
	energyEmpty = null
	energyHungry = null
	energyFull = null
	energyGaugeBoard = null
	energyGaugeToolTip = null
	tooltipEnergy = null


# uitaskbar.py:193 RefreshStatus
func RefreshStatus():
	var pointEnergy = player.GetStatus(player.ENERGY)
	var leftTimeEnergy
	if app.ENABLE_AFFECT_RENEWAL:
		if pointEnergy != 0:
			leftTimeEnergy = 7200
		else:
			leftTimeEnergy = player.GetStatus(player.ENERGY_END_TIME) - app.GetGlobalTimeStamp()
	else:
		leftTimeEnergy = player.GetStatus(player.ENERGY_END_TIME) - app.GetGlobalTimeStamp()
	SetEnergy(pointEnergy, leftTimeEnergy, 7200)


# uitaskbar.py:205 SetEnergy
func SetEnergy(point, leftTime, maxTime):
	leftTime = maxi(leftTime, 0)
	maxTime = maxi(maxTime, 0)

	energyEmpty.Hide()
	energyHungry.Hide()
	energyFull.Hide()

	if leftTime == 0:
		energyEmpty.Show()
	elif maxTime > 0 and ((leftTime * 100) / maxTime) < 15:
		energyHungry.Show()
	else:
		energyFull.Show()

	var tooltipFn = localeInfo.Get("TOOLTIP_ENERGY")
	if tooltipFn is Callable:
		tooltipEnergy.SetText("%s" % str(tooltipFn.call(point)))
	else:
		tooltipEnergy.SetText("%s" % str(tooltipFn))


# uitaskbar.py:222 OnUpdate
func OnUpdate():
	if energyGaugeToolTip != null and energyGaugeToolTip.IsIn():
		RefreshStatus()
		tooltipEnergy.Show()
	else:
		if tooltipEnergy != null:
			tooltipEnergy.Hide()
