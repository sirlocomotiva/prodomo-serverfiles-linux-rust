# Port of `client/root/ui.py` class `ThinBoardGold` (line 5511), the live definition: ui.py also defines it at line(s) 5170, which the later definition replaces.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var CORNER_WIDTH = 16 # ui.py:5512
var CORNER_HEIGHT = 16 # ui.py:5513
var LINE_WIDTH = 16 # ui.py:5514
var LINE_HEIGHT = 16 # ui.py:5515
var LT = 0 # ui.py:5517
var LB = 1 # ui.py:5518
var RT = 2 # ui.py:5519
var RB = 3 # ui.py:5520
var L = 0 # ui.py:5521
var R = 1 # ui.py:5522
var T = 2 # ui.py:5523
var B = 3 # ui.py:5524
var Corners
var Lines
var Base

# ui.py:5526 ThinBoardGold.__init__
func _init(layer = "UI"):
	var CornerFileNames
	var LineFileNames
	var fileName
	var Corner
	var Line
	super(layer)
	CornerFileNames = ["LeftTop", "LeftBottom", "RightTop", "RightBottom"].map(func(dir): return ("d:/ymir work/ui/pattern/thinboardgold/ThinBoard_Corner_" + dir) + "_Gold.tga")
	LineFileNames = ["Left", "Right", "Top", "Bottom"].map(func(dir): return ("d:/ymir work/ui/pattern/thinboardgold/ThinBoard_Line_" + dir) + "_Gold.tga")
	self.MakeBase()
	self.Corners = []
	for _i1 in CornerFileNames:
		fileName = _i1
		Corner = ui.ExpandedImageBox.new()
		Corner.AddFlag("attach")
		Corner.AddFlag("not_pick")
		Corner.LoadImage(fileName)
		Corner.SetParent(self)
		Corner.SetPosition(0, 0)
		Corner.Show()
		self.Corners.append(Corner)
	self.Lines = []
	for _i2 in LineFileNames:
		fileName = _i2
		Line = ui.ExpandedImageBox.new()
		Line.AddFlag("attach")
		Line.AddFlag("not_pick")
		Line.LoadImage(fileName)
		Line.SetParent(self)
		Line.SetPosition(0, 0)
		Line.Show()
		self.Lines.append(Line)
	self.Lines[self.L].SetPosition(0, self.CORNER_HEIGHT)
	self.Lines[self.T].SetPosition(self.CORNER_WIDTH, 0)

# ui.py:5559 ThinBoardGold.__del__: Window's _notification already runs for every subclass.

# ui.py:5562 ThinBoardGold.SetSize
func SetSize(width, height):
	var verticalShowingPercentage
	var horizontalShowingPercentage
	width = max(self.CORNER_WIDTH * 2, width)
	height = max(self.CORNER_HEIGHT * 2, height)
	super.SetSize(width, height)
	self.Corners[self.LB].SetPosition(0, height - self.CORNER_HEIGHT)
	self.Corners[self.RT].SetPosition(width - self.CORNER_WIDTH, 0)
	self.Corners[self.RB].SetPosition(width - self.CORNER_WIDTH, height - self.CORNER_HEIGHT)
	self.Lines[self.R].SetPosition(width - self.CORNER_WIDTH, self.CORNER_HEIGHT)
	self.Lines[self.B].SetPosition(self.CORNER_HEIGHT, height - self.CORNER_HEIGHT)
	verticalShowingPercentage = float((height - (self.CORNER_HEIGHT * 2)) - self.LINE_HEIGHT) / self.LINE_HEIGHT
	horizontalShowingPercentage = float((width - (self.CORNER_WIDTH * 2)) - self.LINE_WIDTH) / self.LINE_WIDTH
	self.Lines[self.L].SetRenderingRect(0, 0, 0, verticalShowingPercentage)
	self.Lines[self.R].SetRenderingRect(0, 0, 0, verticalShowingPercentage)
	self.Lines[self.T].SetRenderingRect(0, 0, horizontalShowingPercentage, 0)
	self.Lines[self.B].SetRenderingRect(0, 0, horizontalShowingPercentage, 0)
	# Defalt Width : 128, Height : 128 
	# 			0.0 > 128, 1.0 > 256
	if self.Base:
		self.Base.SetRenderingRect(0, 0, ((float(width) - 32) / float(self.Base.GetWidth())) - 1.0, ((float(height) - 32) / float(self.Base.GetHeight())) - 1.0)

# ui.py:5591 ThinBoardGold.MakeBase
func MakeBase():
	self.Base = ui.ExpandedImageBox.new()
	self.Base.AddFlag("not_pick")
	self.Base.LoadImage("d:/ymir work/ui/pattern/Board_Base.tga")
	self.Base.SetParent(self)
	self.Base.SetPosition(16, 16)
	self.Base.SetAlpha(0.8)
	self.Base.Show()

# ui.py:5600 ThinBoardGold.ShowInternal
func ShowInternal():
	var wnd
	self.Base.Show()
	for _i1 in self.Lines:
		wnd = _i1
		wnd.Show()
	for _i2 in self.Corners:
		wnd = _i2
		wnd.Show()

# ui.py:5607 ThinBoardGold.HideInternal
func HideInternal():
	var wnd
	self.Base.Hide()
	for _i1 in self.Lines:
		wnd = _i1
		wnd.Hide()
	for _i2 in self.Corners:
		wnd = _i2
		wnd.Hide()
