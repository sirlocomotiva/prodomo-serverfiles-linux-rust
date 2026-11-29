extends "res://ui/ui/script_window.gd"
## Port of `ExpandedMoneyTaskBar` from `client/root/uitaskbar.py:46`.


var wndMoney = null
var wndMoneySlot = null
var wndMoneyIcon = null
var Gem = null
var Gem_Slot = null
var wndGemSlotIcon = null


# uitaskbar.py:48 __init__
func _init() -> void:
	super._init()
	wndMoney = null
	wndMoneySlot = null
	wndMoneyIcon = null
	Gem = null
	Gem_Slot = null
	wndGemSlotIcon = null


# uitaskbar.py:61 Destroy
func Destroy():
	wndMoney = null
	wndMoneySlot = null
	wndMoneyIcon = null
	Gem = null
	Gem_Slot = null
	wndGemSlotIcon = null


# uitaskbar.py:70 LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/ExpandedMoneyTaskbar.py")
	wndMoney = GetChild("Money")
	wndMoneyIcon = GetChild("Money_Icon")
	wndMoneySlot = GetChild("Money_Slot")
	Gem = GetChild("Gem")
	Gem_Slot = GetChild("Gem_Slot")
	wndGemSlotIcon = GetChild("Gem_Icon")


# uitaskbar.py:87 GetMoneySlot
func GetMoneySlot():
	return wndMoneySlot


# uitaskbar.py:92 GetMoney
func GetMoney():
	return wndMoney


# uitaskbar.py:97 GetMoneyIcon
func GetMoneyIcon():
	return wndMoneyIcon


# uitaskbar.py:103 GetGayaSlot
func GetGayaSlot():
	return Gem_Slot


# uitaskbar.py:108 GetGaya
func GetGaya():
	return Gem


# uitaskbar.py:113 GetGayaIcon
func GetGayaIcon():
	return wndGemSlotIcon


# uitaskbar.py:119 RefreshStatus
func RefreshStatus():
	GetChild("Money").SetText(localeInfo.NumberToMoneyString(player.GetElk()))
	GetChild("Gem").SetText(localeInfo.NumberWithPoint(player.GetGaya()))


# uitaskbar.py:124 Show
func Show():
	SetTop()
	super.Show()


# uitaskbar.py:128 Close
func Close():
	Hide()


# uitaskbar.py:131 OnPressEscapeKey
func OnPressEscapeKey():
	Close()
	return true
