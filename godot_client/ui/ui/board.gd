# Port of `client/root/ui.py` class `Board` (line 4238).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var CORNER_WIDTH = 32 # ui.py:4239
var CORNER_HEIGHT = 32 # ui.py:4240
var LINE_WIDTH = 128 # ui.py:4241
var LINE_HEIGHT = 128 # ui.py:4242
var LT = 0 # ui.py:4244
var LB = 1 # ui.py:4245
var RT = 2 # ui.py:4246
var RB = 3 # ui.py:4247
var L = 0 # ui.py:4248
var R = 1 # ui.py:4249
var T = 2 # ui.py:4250
var B = 3 # ui.py:4251
var BASE_PATH = "d:/ymir work/ui/pattern" # ui.py:4253
var IMAGES = {"CORNER": {0: "Board_Corner_LeftTop", 1: "Board_Corner_LeftBottom", 2: "Board_Corner_RightTop", 3: "Board_Corner_RightBottom"}, "BAR": {0: "Board_Line_Left", 1: "Board_Line_Right", 2: "Board_Line_Top", 3: "Board_Line_Bottom"}, "FILL": "Board_Base"} # ui.py:4254
var skipMaxCheck
var Corners
var Lines
var Base

# ui.py:4270 Board.__init__
func _init(layer = "UI"):
	super(layer)
	self.skipMaxCheck = false
	self.MakeBoard()

# ui.py:4276 Board.MakeBoard
func MakeBoard():
	var CornerFileNames
	var LineFileNames
	var imageDictKey
	var x
	var fileName
	var Corner
	var Line
	CornerFileNames = []
	LineFileNames = []
	for _i1 in ["CORNER", "BAR"]:
		imageDictKey = _i1
		for _i2 in range(len(self.IMAGES[imageDictKey])):
			x = _i2
			if (ui._py.eq(imageDictKey, "CORNER")):
				CornerFileNames.append("%s/%s.tga" % [self.BASE_PATH, self.IMAGES[imageDictKey][x]])
			elif (ui._py.eq(imageDictKey, "BAR")):
				LineFileNames.append("%s/%s.tga" % [self.BASE_PATH, self.IMAGES[imageDictKey][x]])
	self.Corners = []
	for _i3 in CornerFileNames:
		fileName = _i3
		Corner = ui.ExpandedImageBox.new()
		Corner.AddFlag("not_pick")
		Corner.LoadImage(fileName)
		Corner.SetParent(self)
		Corner.SetPosition(0, 0)
		Corner.Show()
		self.Corners.append(Corner)
	self.Lines = []
	for _i4 in LineFileNames:
		fileName = _i4
		Line = ui.ExpandedImageBox.new()
		Line.AddFlag("not_pick")
		Line.LoadImage(fileName)
		Line.SetParent(self)
		Line.SetPosition(0, 0)
		Line.Show()
		self.Lines.append(Line)
	self.Lines[self.L].SetPosition(0, self.CORNER_HEIGHT)
	self.Lines[self.T].SetPosition(self.CORNER_WIDTH, 0)
	self.Base = ui.ExpandedImageBox.new()
	self.Base.AddFlag("not_pick")
	self.Base.LoadImage("%s/%s.tga" % [self.BASE_PATH, self.IMAGES["FILL"]])
	self.Base.SetParent(self)
	self.Base.SetPosition(self.CORNER_WIDTH, self.CORNER_HEIGHT)
	self.Base.Show()

# ui.py:4317 Board.__del__: Window's _notification already runs for every subclass.

# ui.py:4320 Board.SetSize
func SetSize(width, height):
	var verticalShowingPercentage
	var horizontalShowingPercentage
	if not self.skipMaxCheck:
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
