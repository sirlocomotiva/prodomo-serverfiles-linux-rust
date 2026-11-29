# Port of `client/root/ui.py` class `ThinBoardCircle` (line 5614), the live definition: ui.py also defines it at line(s) 5273, which the later definition replaces.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var CORNER_WIDTH = 4 # ui.py:5615
var CORNER_HEIGHT = 4 # ui.py:5616
var LINE_WIDTH = 4 # ui.py:5617
var LINE_HEIGHT = 4 # ui.py:5618
var BOARD_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 1.0) # ui.py:5619
var LT = 0 # ui.py:5621
var LB = 1 # ui.py:5622
var RT = 2 # ui.py:5623
var RB = 3 # ui.py:5624
var L = 0 # ui.py:5625
var R = 1 # ui.py:5626
var T = 2 # ui.py:5627
var B = 3 # ui.py:5628
var Corners
var Lines
var Base
var ButtonText
var BonusId

# ui.py:5630 ThinBoardCircle.__init__
func _init(layer = "UI"):
	var CornerFileNames
	var LineFileNames
	var fileName
	var Corner
	var Line
	var Base
	super(layer)
	CornerFileNames = ["LeftTop", "LeftBottom", "RightTop", "RightBottom"].map(func(dir): return ("d:/ymir work/ui/pattern/thinboardcircle/ThinBoard_Corner_" + dir) + "_Circle.tga")
	LineFileNames = ["Left", "Right", "Top", "Bottom"].map(func(dir): return ("d:/ymir work/ui/pattern/thinboardcircle/ThinBoard_Line_" + dir) + "_Circle.tga")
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
	Base = ui.Bar.new()
	Base.SetParent(self)
	Base.AddFlag("attach")
	Base.AddFlag("not_pick")
	Base.SetPosition(self.CORNER_WIDTH, self.CORNER_HEIGHT)
	Base.SetColor(self.BOARD_COLOR)
	Base.Show()
	self.Base = Base
	self.ButtonText = null
	self.BonusId = 0
	self.Lines[self.L].SetPosition(0, self.CORNER_HEIGHT)
	self.Lines[self.T].SetPosition(self.CORNER_WIDTH, 0)

# ui.py:5673 ThinBoardCircle.__del__: Window's _notification already runs for every subclass.

# ui.py:5676 ThinBoardCircle.Destroy
func Destroy():
	self.ButtonText = 0
	self.Base = 0
	self.Lines = 0
	self.Corners = 0
	self.CORNER_WIDTH = 0
	self.CORNER_HEIGHT = 0
	self.LINE_WIDTH = 0
	self.LINE_HEIGHT = 0
	self.BOARD_COLOR = 0
	self.LT = 0
	self.LB = 0
	self.RT = 0
	self.RB = 0
	self.L = 0
	self.R = 0
	self.T = 0
	self.B = 0

# ui.py:5760 ThinBoardCircle.GetText; redefines ui.py:5695, which is dead
func GetText():
	if not self.ButtonText:
		return ""
	return self.ButtonText.GetText()

# ui.py:5700 ThinBoardCircle.SetTextColor
func SetTextColor(color):
	if not self.ButtonText:
		return null
	self.ButtonText.SetPackedFontColor(color)

# ui.py:5748 ThinBoardCircle.SetText; redefines ui.py:5705, which is dead
func SetText(text):
	var textLine
	if not self.ButtonText:
		textLine = ui.TextLine_.new()
		textLine.SetParent(self)
		textLine.SetPosition(ui._py.div(self.GetWidth(), 2), ui._py.div(self.GetHeight(), 2))
		textLine.SetVerticalAlignCenter()
		textLine.SetHorizontalAlignCenter()
		textLine.Show()
		self.ButtonText = textLine
	self.ButtonText.SetText(text)

# ui.py:5716 ThinBoardCircle.SetFontName
func SetFontName(font):
	if self.ButtonText:
		self.ButtonText.SetFontName(font)

# ui.py:5720 ThinBoardCircle.SetColor
func SetColor(color):
	self.Base.SetColor(color)

# ui.py:5724 ThinBoardCircle.SetAlpha
func SetAlpha(alpha):
	var color
	color = grp.GenerateColor(0.0, 0.0, 0.0, alpha)
	self.Base.SetColor(color)

# ui.py:5728 ThinBoardCircle.SetSize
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
	self.Base.SetSize(width - (self.CORNER_WIDTH * 2), height - (self.CORNER_HEIGHT * 2))

# ui.py:5765 ThinBoardCircle.SetBonusId
func SetBonusId(bnsId):
	self.BonusId = bnsId

# ui.py:5768 ThinBoardCircle.GetBonusId
func GetBonusId():
	if (not ui._py.eq(self.BonusId, 0)):
		return self.BonusId

# ui.py:5772 ThinBoardCircle.ShowInternal
func ShowInternal():
	var wnd
	self.Base.Show()
	for _i1 in self.Lines:
		wnd = _i1
		wnd.Show()
	for _i2 in self.Corners:
		wnd = _i2
		wnd.Show()

# ui.py:5779 ThinBoardCircle.HideInternal
func HideInternal():
	var wnd
	self.Base.Hide()
	for _i1 in self.Lines:
		wnd = _i1
		wnd.Hide()
	for _i2 in self.Corners:
		wnd = _i2
		wnd.Hide()
