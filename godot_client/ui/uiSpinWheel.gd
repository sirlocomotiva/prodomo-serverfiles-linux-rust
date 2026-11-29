class_name uiSpinWheel
## Port of `client/root/uispinwheel.py` (godot_client/PORTING.md).

const IMG_DIR = "scripts/design/others/spin_wheel/" # uispinwheel.py:10
const TOTAL_NEED_KILL_COUNT = 15 # uispinwheel.py:12

const InfoWindow = preload("res://ui/uiSpinWheel/info_window.gd") # uispinwheel.py:14
const SpinItem = preload("res://ui/uiSpinWheel/spin_item.gd") # uispinwheel.py:125
const WheelWindow = preload("res://ui/uiSpinWheel/wheel_window.gd") # uispinwheel.py:165
const Window_ = preload("res://ui/uiSpinWheel/window.gd") # uispinwheel.py:247 (`Window` is a Godot class)


# uispinwheel.py:338 CreateWindow
static func CreateWindow(window, parent, windowPos, windowArgument = "", windowPositionRule = "", windowSize = [-1, -1], windowFontName = -1):
	window.SetParent(parent)
	if windowSize[0] != -1 or windowSize[1] != -1:
		window.SetSize(windowSize[0], windowSize[1])
	if windowPositionRule:
		var splitList = str(windowPositionRule).split(":")
		if splitList.size() == 2:
			var p_type = splitList[0]
			var mode = splitList[1]
			if p_type == "horizontal":
				if window is ui.TextLine_:
					if mode == "center":
						window.SetHorizontalAlignCenter()
					elif mode == "right":
						window.SetHorizontalAlignRight()
					elif mode == "left":
						window.SetHorizontalAlignLeft()
				else:
					if mode == "center":
						window.SetWindowHorizontalAlignCenter()
					elif mode == "right":
						window.SetWindowHorizontalAlignRight()
					elif mode == "left":
						window.SetWindowHorizontalAlignLeft()
			elif p_type == "vertical":
				if window is ui.TextLine_:
					if mode == "center":
						window.SetVerticalAlignCenter()
					elif mode == "top":
						window.SetVerticalAlignTop()
					elif mode == "bottom":
						window.SetVerticalAlignBottom()
				else:
					if mode == "top":
						window.SetWindowVerticalAlignTop()
					elif mode == "center":
						window.SetWindowVerticalAlignCenter()
					elif mode == "bottom":
						window.SetWindowVerticalAlignBottom()
	if windowArgument:
		if window is ui.TextLine_:
			if not UiUtil.eq(windowFontName, -1):
				window.SetFontName(windowFontName)
			window.SetText(windowArgument)
		elif window is ui.NumberLine:
			window.SetNumber(windowArgument)
		elif window is ui.ExpandedImageBox or window is ui.ImageBox:
			var img_path = windowArgument if str(windowArgument).find("gr2") == -1 else "icon/item/27995.tga"
			window.LoadImage(img_path)
	window.SetPosition(windowPos[0], windowPos[1])
	window.Show()
	return window
