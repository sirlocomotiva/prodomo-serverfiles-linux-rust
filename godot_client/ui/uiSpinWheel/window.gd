# Port of `client/root/uispinwheel.py` class `Window` (line 247).
extends "res://ui/ui/window.gd"

# Defect: reference calls chat.AppendChat in __ClickSpin without importing chat.

var __children = {}


# uispinwheel.py:249 Window.__init__
func _init():
	super._init()
	self.__LoadWindow()


# uispinwheel.py:252 Window.Destroy
func Destroy():
	var wheelWindow = self.__children["wheelWindow"] if self.__children.has("wheelWindow") else null
	if wheelWindow:
		wheelWindow.Close()
		wheelWindow.Destroy()
		self.__children["wheelWindow"] = null
	var infoWindow = self.__children["infoWindow"] if self.__children.has("infoWindow") else null
	if infoWindow:
		infoWindow.Close()
		infoWindow.Destroy()
		self.__children["infoWindow"] = null
	self.__children = {}


# uispinwheel.py:265 Window.__LoadWindow
func __LoadWindow():
	self.Destroy()
	self.AddFlag("attach")

	var bg = uiSpinWheel.CreateWindow(ui.ExpandedImageBox.new(), self, [0, 0], uiSpinWheel.IMG_DIR + "bg.png")
	self.__children["bg"] = bg
	self.SetSize(bg.GetWidth(), bg.GetHeight())
	self.SetCenterPosition()

	var gaugeImg = uiSpinWheel.CreateWindow(ui.ExpandedImageBox.new(), bg, [37, 14], uiSpinWheel.IMG_DIR + "unavailable.png")
	self.__children["gaugeImg"] = gaugeImg
	self.__children["gaugeImgFolder"] = uiSpinWheel.IMG_DIR + "unavailable.png"

	var gaugeText = uiSpinWheel.CreateWindow(ui.TextLine_.new(), bg, [37 + (gaugeImg.GetWidth() / 2), 12], "0 / " + str(uiSpinWheel.TOTAL_NEED_KILL_COUNT), "horizontal:center")
	gaugeText.SetOutline()
	self.__children["gaugeText"] = gaugeText

	var spinBtn = uiSpinWheel.CreateWindow(ui.Button_.new(), bg, [0, 5])
	spinBtn.SetUpVisual(uiSpinWheel.IMG_DIR + "spin_1.png")
	spinBtn.SetOverVisual(uiSpinWheel.IMG_DIR + "spin_2.png")
	spinBtn.SetDownVisual(uiSpinWheel.IMG_DIR + "spin_2.png")
	spinBtn.SetDisableVisual(uiSpinWheel.IMG_DIR + "spin_0.png")
	spinBtn.SetEvent(Callable(self, "__ClickSpin"), "mouse_click")
	self.__children["spinBtn"] = spinBtn

	var questionMark = uiSpinWheel.CreateWindow(ui.ExpandedImageBox.new(), bg, [144, 13], uiSpinWheel.IMG_DIR + "question_mark.png")
	questionMark.SetEvent(Callable(self, "__ClickMark"), "mouse_click")
	self.__children["questionMark"] = questionMark

	self.SetPosition(125, wndMgr.GetScreenHeight() - 100)

	self.SetSpinData(0)


# uispinwheel.py:296 Window.__ClickMark
func __ClickMark():
	var infoWindow = self.__children["infoWindow"] if self.__children.has("infoWindow") else null
	if not infoWindow:
		infoWindow = uiSpinWheel.InfoWindow.new()
		self.__children["infoWindow"] = infoWindow

	if infoWindow.IsShow():
		infoWindow.Close()
	else:
		infoWindow.Open()


# uispinwheel.py:307 Window.SetSpinReward
func SetSpinReward(selectedItemIdx, selectedItemCount, cmdData):
	var wheelWindow = uiSpinWheel.WheelWindow.new()
	var pos = self.GetGlobalPosition()
	wheelWindow.SetPosition(pos[0] + 30, pos[1] - 60)
	wheelWindow.SetSpin(int(selectedItemIdx), int(selectedItemCount), cmdData)
	wheelWindow.Show()
	self.__children["wheelWindow"] = wheelWindow


# uispinwheel.py:315 Window.SetSpinData
func SetSpinData(count):
	self.__children["currentCount"] = count
	var newImageFolder = uiSpinWheel.IMG_DIR + "unavailable.png" if count != uiSpinWheel.TOTAL_NEED_KILL_COUNT else uiSpinWheel.IMG_DIR + "full.png"
	var gaugeImg = self.__children["gaugeImg"]
	if newImageFolder != self.__children["gaugeImgFolder"]:
		gaugeImg.LoadImage(newImageFolder)
		self.__children["gaugeImgFolder"] = newImageFolder
	gaugeImg.SetRenderingRect(0.0, 0.0, -1.0 + float(count) / float(uiSpinWheel.TOTAL_NEED_KILL_COUNT), 0.0)
	self.__children["gaugeText"].SetText(str(count) + " / " + str(uiSpinWheel.TOTAL_NEED_KILL_COUNT))

	if count != uiSpinWheel.TOTAL_NEED_KILL_COUNT:
		self.__children["spinBtn"].Disable()
	else:
		self.__children["spinBtn"].Enable()


# uispinwheel.py:329 Window.__ClickSpin
func __ClickSpin(_emptyArg = ""):
	if self.__children["currentCount"] != uiSpinWheel.TOTAL_NEED_KILL_COUNT:
		chat.AppendChat(chat.CHAT_TYPE_INFO, "You need finish first")
		return
	net.SendChatPacket("/spin_wheel spin")


# uispinwheel.py:336 Window.Open
func Open():
	self.Show()
	self.SetTop()


# uispinwheel.py:339 Window.Close
func Close():
	self.Hide()


# uispinwheel.py:341 Window.OnPressEscapeKey
func OnPressEscapeKey():
	return true
