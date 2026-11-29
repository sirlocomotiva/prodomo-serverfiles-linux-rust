# Port of `client/root/uispinwheel.py` class `WheelWindow` (line 165).
extends "res://ui/ui/board.gd"


var __children = {}


# uispinwheel.py:166 WheelWindow.__init__
func _init():
	super._init()
	self.__LoadWindow()


# uispinwheel.py:169 WheelWindow.Destroy
func Destroy():
	self.__children = {}


# uispinwheel.py:171 WheelWindow.__LoadWindow
func __LoadWindow():
	self.Destroy()
	self.AddFlag("attach")

	var bg = uiSpinWheel.CreateWindow(ui.ThinBoardCircle.new(), self, [8, 8], "", "", [(46 * 4) + 4, 42 + 4])
	self.__children["bg"] = bg

	self.SetSize(8 + bg.GetWidth() + 8, 8 + bg.GetHeight() + 8)
	self.SetCenterPosition()

	var renderWnd = uiSpinWheel.CreateWindow(ui.Window_.new(), bg, [2, 2], "", "", [46 * 4, 42])
	renderWnd.SetInsideRender(true)
	self.__children["renderWnd"] = renderWnd

	self.__children["needleImg"] = uiSpinWheel.CreateWindow(ui.ImageBox.new(), bg, [bg.GetWidth() / 2 - 6, -5], uiSpinWheel.IMG_DIR + "needle.png")


# uispinwheel.py:188 WheelWindow.SetSpin
func SetSpin(selectedItemIdx, selectedItemCount, cmdData):
	var spinItemList = []
	self.__children["selectedItemData"] = [selectedItemIdx, selectedItemCount]
	if cmdData != "-":
		var cmdSplit = str(cmdData).split("?")
		var xPos = 0
		var renderWnd = self.__children["renderWnd"]
		for cmd in cmdSplit:
			var itemList = str(cmd).split("|")
			if itemList.size() == 3:
				spinItemList.append(uiSpinWheel.CreateWindow(uiSpinWheel.SpinItem.new(int(itemList[0]), int(itemList[1]), int(itemList[2])), renderWnd, [xPos, 0]))
				xPos += 44
	self.__children["spinItemList"] = spinItemList
	self.__children["spinStatus"] = true
	self.__children["spinTime"] = app.GetTime() + float(app.GetRandom(7, 12))


# uispinwheel.py:204 WheelWindow.OnUpdate
func OnUpdate():
	var currentTime = app.GetTime()

	var spinStatus = self.__children["spinStatus"] if self.__children.has("spinStatus") else false
	if not spinStatus:
		var leftTimeForClose = self.__children["leftTimeForClose"] if self.__children.has("leftTimeForClose") else 0.0
		if leftTimeForClose < currentTime:
			self.Hide()
		return
	var spinLeftTime = self.__children["spinTime"] - currentTime
	var spinCurrentX = (spinLeftTime * 2.0) * 2.0 if spinLeftTime > 0 else 1.0
	var spinItemList = self.__children["spinItemList"] if self.__children.has("spinItemList") else []

	for child in spinItemList:
		var xPos = child.GetLocalPosition()[0] - ceil(spinCurrentX)
		child.SetPosition(xPos, 0)
		if spinLeftTime < 0:
			var selectedItemData = self.__children["selectedItemData"]
			if child.itemData == selectedItemData:
				if xPos >= 50 and xPos <= 75:
					self.__children["spinStatus"] = false
					self.__children["leftTimeForClose"] = currentTime + 2.0
					net.SendChatPacket("/spin_wheel ani_done")
					for childEx in spinItemList:
						if childEx != child:
							childEx.SetAlpha(0.6)
					return
	for child in spinItemList:
		if child.GetLocalPosition()[0] < -50:
			var xPosHighest = 0
			for childEx in spinItemList:
				if xPosHighest < childEx.GetLocalPosition()[0] + 44:
					xPosHighest = childEx.GetLocalPosition()[0] + 44
			child.SetPosition(xPosHighest, 0)


# uispinwheel.py:239 WheelWindow.Open
func Open():
	self.Show()
	self.SetTop()


# uispinwheel.py:242 WheelWindow.Close
func Close():
	self.Hide()


# uispinwheel.py:244 WheelWindow.OnPressEscapeKey
func OnPressEscapeKey():
	return true
