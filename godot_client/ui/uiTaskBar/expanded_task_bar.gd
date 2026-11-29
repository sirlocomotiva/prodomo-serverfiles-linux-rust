extends "res://ui/ui/script_window.gd"
## Port of `ExpandedTaskBar` from `client/root/uitaskbar.py:229`.

var expandedTaskBarBoard = null
var toggleButtonDict = {}


# uitaskbar.py:230 __init__
func _init() -> void:
	super._init()
	SetWindowName("ExpandedTaskBar")


# uitaskbar.py:234 LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, str(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH")) + "ExpandedTaskBar.py")
	expandedTaskBarBoard = GetChild("ExpanedTaskBar_Board")
	toggleButtonDict = {}


# uitaskbar.py:246 SetTop
func SetTop():
	super.SetTop()
	for button in toggleButtonDict.values():
		button.SetTop()


# uitaskbar.py:251 Show
func Show():
	super.Show()


# uitaskbar.py:254 Close
func Close():
	Hide()


# uitaskbar.py:257 SetToolTipText
func SetToolTipText(eButton, text):
	toggleButtonDict[eButton].SetToolTipText(text)


# uitaskbar.py:260 SetToggleButtonEvent
func SetToggleButtonEvent(eButton, kEventFunc):
	toggleButtonDict[eButton].SetEvent(kEventFunc)


# uitaskbar.py:263 OnPressEscapeKey
func OnPressEscapeKey():
	Close()
	return true
