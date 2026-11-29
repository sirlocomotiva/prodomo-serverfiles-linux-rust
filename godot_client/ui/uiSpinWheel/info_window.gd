# Port of `client/root/uispinwheel.py` class `InfoWindow` (line 14).
extends "res://ui/ui/board_with_title_bar.gd"

var __children = {}


# uispinwheel.py:15 InfoWindow.__init__
func _init():
	super._init()
	self.__LoadWindow()


# uispinwheel.py:18 InfoWindow.Destroy
func Destroy():
	self.__children = {}


# uispinwheel.py:20 InfoWindow.__LoadWindow
func __LoadWindow():
	self.Destroy()

	self.AddFlag("movable")
	self.AddFlag("attach")
	self.AddFlag("float")
	self.SetCloseEvent(Callable(self, "Close"))
	self.SetTitleName("Power Bar Rewards")

	var bg = uiSpinWheel.CreateWindow(ui.ImageBox.new(), self, [8, 30], uiSpinWheel.IMG_DIR + "info_bg.png")
	self.__children["bg"] = bg

	var backBtn = uiSpinWheel.CreateWindow(ui.Button_.new(), bg, [37, 5])
	backBtn.SetUpVisual(uiSpinWheel.IMG_DIR + "left_01.png")
	backBtn.SetOverVisual(uiSpinWheel.IMG_DIR + "left_02.png")
	backBtn.SetDownVisual(uiSpinWheel.IMG_DIR + "left_03.png")
	backBtn.SAFE_SetEvent(Callable(self, "__ClickDirection"), "back")
	self.__children["backBtn"] = backBtn

	var nextBtn = uiSpinWheel.CreateWindow(ui.Button_.new(), bg, [176, 5])
	nextBtn.SetUpVisual(uiSpinWheel.IMG_DIR + "right_01.png")
	nextBtn.SetOverVisual(uiSpinWheel.IMG_DIR + "right_02.png")
	nextBtn.SetDownVisual(uiSpinWheel.IMG_DIR + "right_03.png")
	nextBtn.SAFE_SetEvent(Callable(self, "__ClickDirection"), "next")
	self.__children["nextBtn"] = nextBtn

	var titleImg = uiSpinWheel.CreateWindow(ui.ImageBox.new(), bg, [63, 5], uiSpinWheel.IMG_DIR + "level_range_background.png")
	self.__children["titleImg"] = titleImg

	self.__children["titleText"] = uiSpinWheel.CreateWindow(ui.TextLine_.new(), titleImg, [titleImg.GetWidth() / 2, 2], "-", "horizontal:center")

	self.SetSize(8 + bg.GetWidth() + 8, 30 + bg.GetHeight() + 8)
	self.SetCenterPosition()

	self.__children["data"] = {
		0: {
			"name": "Level Range 1 - 80",
			"items": [[0, 51501, 1], [0, 51501, 2], [1, 51501, 4], [1, 51501, 6], [2, 51501, 8], [2, 51501, 10], [2, 51501, 12], [2, 51501, 14]],
			"jackpot": [3, 71070, 1],
		},
		1: {
			"name": "Level Range 80 - 90",
			"items": [[0, 51501, 1], [0, 51501, 2], [1, 51501, 4], [1, 51501, 6], [2, 51501, 8], [2, 51501, 10], [2, 51501, 12], [2, 51501, 14]],
			"jackpot": [3, 71071, 1],
		},
		2: {
			"name": "Level Range 100 - 110",
			"items": [[0, 51501, 1], [0, 51501, 2], [1, 51501, 4], [1, 51501, 6], [2, 51501, 8], [2, 51501, 10], [2, 51501, 12], [2, 51501, 14]],
			"jackpot": [3, 71072, 1],
		},
		3: {
			"name": "Level Range 110 - 120",
			"items": [[0, 51501, 1], [0, 51501, 2], [1, 51501, 4], [1, 51501, 6], [2, 51501, 8], [2, 51501, 10], [2, 51501, 12], [2, 51501, 14]],
			"jackpot": [3, 71073, 1],
		},
	}

	self.SetPage(0)


# uispinwheel.py:78 InfoWindow.__ClickDirection
func __ClickDirection(direction):
	var pageIdx = self.__children["pageIdx"]
	if direction == "back":
		pageIdx -= 1
		if not self.__children["data"].has(pageIdx):
			return
		self.SetPage(pageIdx)
	else:
		pageIdx += 1
		if not self.__children["data"].has(pageIdx):
			return
		self.SetPage(pageIdx)


# uispinwheel.py:91 InfoWindow.SetPage
func SetPage(pageIdx):
	self.__children["pageIdx"] = pageIdx
	var pageData = self.__children["data"][pageIdx]
	self.__children["titleText"].SetText(pageData["name"])
	var xCount = 0
	var _x = 3
	var _y = 31
	var bg = self.__children["bg"]
	var itemList = []
	for j in range(25):
		if j < pageData["items"].size():
			var it = pageData["items"][j]
			itemList.append(uiSpinWheel.CreateWindow(uiSpinWheel.SpinItem.new(it[0], it[1], it[2]), bg, [_x, _y]))
		else:
			itemList.append(uiSpinWheel.CreateWindow(uiSpinWheel.SpinItem.new(0, -1, 0), bg, [_x, _y]))
		xCount += 1
		if xCount == 5:
			xCount = 0
			_x = 3
			_y += 44
		else:
			_x += 46
	var jp = pageData["jackpot"]
	itemList.append(uiSpinWheel.CreateWindow(uiSpinWheel.SpinItem.new(jp[0], jp[1], jp[2]), bg, [95, 272]))
	self.__children["itemList"] = itemList


# uispinwheel.py:116 InfoWindow.Open
func Open():
	self.Show()
	self.SetTop()


# uispinwheel.py:119 InfoWindow.Close
func Close():
	self.Hide()


# uispinwheel.py:121 InfoWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
