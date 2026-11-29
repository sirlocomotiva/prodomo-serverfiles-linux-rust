extends "res://ui/ui/script_window.gd"
## Port of `GameButtonWindow` from `client/root/uigamebutton.py:9`.

var gameButtonDict = {}
var thinBoardPremium = null
var textLine = null
var textLine2 = null


# uigamebutton.py:10 __init__
func _init() -> void:
	super._init()
	__LoadWindow("UIScript/gamewindow.py")


# uigamebutton.py:17 __LoadWindow
func __LoadWindow(filename):
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, filename)
	gameButtonDict = {
		"STATUS": GetChild("StatusPlusButton"),
		"SKILL": GetChild("SkillPlusButton"),
		"QUEST": GetChild("QuestButton"),
		"BUILD": GetChild("BuildGuildBuilding"),
		"EXIT_OBSERVER": GetChild("ExitObserver"),
		"GIFT": GetChild("GiftIcon"),
	}
	gameButtonDict["EXIT_OBSERVER"].SetEvent(Callable(self, "__OnClickExitObserver"))
	__HideAllGameButton()
	SetObserverMode(player.IsObserverMode())
	return true


# uigamebutton.py:49 Destroy
func Destroy():
	for key in gameButtonDict:
		gameButtonDict[key].SetEvent(0)
	gameButtonDict = {}


# uigamebutton.py:55 SetButtonEvent
func SetButtonEvent(name, event):
	if not gameButtonDict.has(name):
		print("GameButtonWindow.LoadScript - missing button: %s" % str(name))
		app.Abort()
		return
	gameButtonDict[name].SetEvent(event)


# uigamebutton.py:63 ShowBuildButton
func ShowBuildButton():
	gameButtonDict["BUILD"].Show()


# uigamebutton.py:66 HideBuildButton
func HideBuildButton():
	gameButtonDict["BUILD"].Hide()


# uigamebutton.py:69 ShowGiftButton
func ShowGiftButton():
	gameButtonDict["GIFT"].Show()


# uigamebutton.py:72 HideGiftButton
func HideGiftButton():
	gameButtonDict["GIFT"].Hide()


# uigamebutton.py:75 CheckGameButton
func CheckGameButton():
	if not IsShow():
		return
	var statusPlusButton = gameButtonDict["STATUS"]
	var skillPlusButton = gameButtonDict["SKILL"]
	if player.GetStatus(player.STAT) > 0:
		statusPlusButton.Show()
	else:
		statusPlusButton.Hide()
	if __IsSkillStat():
		skillPlusButton.Show()
	else:
		skillPlusButton.Hide()


# uigamebutton.py:93 __IsSkillStat
func __IsSkillStat():
	if player.GetStatus(player.SKILL_ACTIVE) > 0:
		return true
	return false


# uigamebutton.py:101 OverInToolTip (app.ENABLE_PREMIUM_PLAYERS)
func OverInToolTip(_slotIndex):
	var tl = ui.TextLine_.new()
	tl.SetParent(thinBoardPremium)
	tl.SetPosition(10, 10)
	if player.IsPremium():
		tl.SetText("Status Premium: |cFFffff00Activ")
	else:
		tl.SetText("Status Premium: |cFFff0000Inactiv")
	tl.Show()
	textLine = tl

	var tl2 = ui.TextLine_.new()
	tl2.SetParent(thinBoardPremium)
	tl2.SetPosition(62, 30)
	tl2.SetText("|cFF0cff00Click")
	tl2.SetHorizontalAlignCenter()
	tl2.Show()
	textLine2 = tl2

	thinBoardPremium.Show()


# uigamebutton.py:122 OverOutToolTip (app.ENABLE_PREMIUM_PLAYERS)
func OverOutToolTip(_slotIndex):
	thinBoardPremium.Hide()


# uigamebutton.py:126 __OnClickExitObserver
func __OnClickExitObserver():
	net.SendChatPacket("/observer_exit")


# uigamebutton.py:129 __HideAllGameButton
func __HideAllGameButton():
	for btn in gameButtonDict.values():
		btn.Hide()


# uigamebutton.py:133 SetObserverMode
func SetObserverMode(isEnable):
	if isEnable:
		gameButtonDict["EXIT_OBSERVER"].Show()
	else:
		gameButtonDict["EXIT_OBSERVER"].Hide()
