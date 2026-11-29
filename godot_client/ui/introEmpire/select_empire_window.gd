# Port of `client/root/introempire.py` class `SelectEmpireWindow` (line 10).
extends "res://ui/ui/script_window.gd"

@warning_ignore("shadowed_global_identifier")
static var net: Variant = preload("res://modules/net.gd")

## The children __LoadScript binds; a layout without one went to exception.Abort.
const BOUND_CHILDREN = ["ExitButton", "SelectShinnso", "ShinnsooDescription", "ShinsooText",
	"JinnoDescription", "JinnoText", "SelectJinno"]

var ActualEmpire
var stream
var __ExitButton
var __SelectShinsoo
var __DescriptionShinsoo
var __TitleShinsoo
var __DescriptionJinno
var __TitleJinno
var __SelectJinno


# introempire.py:11 SelectEmpireWindow.__init__
func _init(stream_):
	super()
	net.SetPhaseWindow(net.PHASE_WINDOW_EMPIRE, self)

	self.ActualEmpire = net.EMPIRE_A
	self.stream = stream_


# introempire.py:18 SelectEmpireWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		net.SetPhaseWindow(net.PHASE_WINDOW_EMPIRE, 0)


# introempire.py:22 SelectEmpireWindow.Close
func Close():
	self.ClearDictionary()
	self.Hide()
	app.HideCursor()


# introempire.py:27 SelectEmpireWindow.Open
func Open():
	self.Show()

	if not self.__LoadScript("UIScript/SelectEmpireWindow.py"):
		dbg.TraceError("SelectEmpireWindow.Open - __LoadScript Error")
		return

	app.ShowCursor()


# introempire.py:36 SelectEmpireWindow.__LoadScript
func __LoadScript(fileName):
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, fileName)

	for name in BOUND_CHILDREN:
		if not self.IsChild(name):
			exception.Abort("SelectEmpireWindow.__LoadScript.BindObject")
			return false

	self.__ExitButton = self.GetChild("ExitButton")
	self.__ExitButton.SetEvent(self.ClickExitButton)

	self.__SelectShinsoo = self.GetChild("SelectShinnso")
	self.__SelectShinsoo.SetEvent(self.__ChangeEmpire, net.EMPIRE_A)
	self.__DescriptionShinsoo = self.GetChild("ShinnsooDescription")
	self.__DescriptionShinsoo.SetMultiLine()
	self.__DescriptionShinsoo.SetLimitWidth(240)
	self.__DescriptionShinsoo.SetText(localeInfo.Get("EMIPRE_DESC_SHINNSO"))
	self.__TitleShinsoo = self.GetChild("ShinsooText")
	self.__TitleShinsoo.SetText(localeInfo.Get("EMPIRE_A"))

	self.__DescriptionJinno = self.GetChild("JinnoDescription")
	self.__DescriptionJinno.SetMultiLine()
	self.__DescriptionJinno.SetLimitWidth(240)
	self.__DescriptionJinno.SetText(localeInfo.Get("EMIPRE_DESC_JINNO"))
	self.__TitleJinno = self.GetChild("JinnoText")
	self.__TitleJinno.SetText(localeInfo.Get("EMPIRE_C"))
	self.__SelectJinno = self.GetChild("SelectJinno")
	self.__SelectJinno.SetEvent(self.__ChangeEmpire, net.EMPIRE_C)

	return true


# introempire.py:72 SelectEmpireWindow.__ChangeEmpire
func __ChangeEmpire(index):
	self.ActualEmpire = index
	self.ClickSelectButton()


# introempire.py:76 SelectEmpireWindow.ClickSelectButton
func ClickSelectButton():
	net.SendSelectEmpirePacket(self.ActualEmpire)
	self.stream.SetSelectCharacterPhase()


# introempire.py:80 SelectEmpireWindow.ClickExitButton
func ClickExitButton():
	self.stream.SetLoginPhase()


# introempire.py:83 SelectEmpireWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.ClickExitButton()
	return true
