# Port of `client/root/ui.py` class `SibBoard` (line 4818), defined under `app.ENABLE_MULTIFARM_BLOCK`.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var CORNER_WIDTH = 16 # ui.py:4819
var CORNER_HEIGHT = 16 # ui.py:4820
var LINE_WIDTH = 16 # ui.py:4821
var LINE_HEIGHT = 16 # ui.py:4822
var LT = 0 # ui.py:4824
var LB = 1 # ui.py:4825
var RT = 2 # ui.py:4826
var RB = 3 # ui.py:4827
var L = 0 # ui.py:4828
var R = 1 # ui.py:4829
var T = 2 # ui.py:4830
var B = 3 # ui.py:4831
var Corners
var Lines
var Base

# ui.py:4833 SibBoard.__init__
func _init():
	super()
	self.MakeBoard("d:/ymir work/ui/pattern/border_a_", "d:/ymir work/ui/pattern/border_a_")
	self.MakeBase()

# ui.py:4839 SibBoard.MakeBoard
func MakeBoard(cornerPath, linePath):
	var CornerFileNames
	var LineFileNames
	var fileName
	var Corner
	var Line
	CornerFileNames = ["Left_Top", "Left_Bottom", "Right_Top", "Right_Bottom"].map(func(dir): return (cornerPath + dir) + ".tga")
	LineFileNames = ["Left", "Right", "Top", "Bottom"].map(func(dir): return (linePath + dir) + ".tga")
	self.Corners = []
	for _i1 in CornerFileNames:
		fileName = _i1
		Corner = ui.ExpandedImageBox.new()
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
		Line.AddFlag("not_pick")
		Line.LoadImage(fileName)
		Line.SetParent(self)
		Line.SetPosition(0, 0)
		Line.Show()
		self.Lines.append(Line)
	self.Lines[self.L].SetPosition(0, self.CORNER_HEIGHT)
	self.Lines[self.T].SetPosition(self.CORNER_WIDTH, 0)

# ui.py:4866 SibBoard.MakeBase
func MakeBase():
	self.Base = ui.ExpandedImageBox.new()
	self.Base.AddFlag("not_pick")
	self.Base.LoadImage("d:/ymir work/ui/pattern/border_a_center.tga")
	self.Base.SetParent(self)
	self.Base.SetPosition(self.CORNER_WIDTH, self.CORNER_HEIGHT)
	self.Base.Show()

# ui.py:4874 SibBoard.__del__: Window's _notification already runs for every subclass.

# ui.py:4877 SibBoard.SetSize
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
	if self.Base:
		self.Base.SetRenderingRect(0, 0, horizontalShowingPercentage, verticalShowingPercentage)
