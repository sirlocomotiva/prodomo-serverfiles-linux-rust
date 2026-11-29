# Port of `client/root/ui.py` class `ShopDecoThinboard` (line 8177), defined under `app.ENABLE_PREMIUM_PRIVATE_SHOP`.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

const DEFAULT_VALUE = 16 # ui.py:8178
var CORNER_WIDTH = 48 # ui.py:8179
var CORNER_HEIGHT = 32 # ui.py:8180
var LINE_WIDTH = 16 # ui.py:8181
var LINE_HEIGHT = 32 # ui.py:8182
const DEFAULT_CORNER_WIDTH = 16 # ui.py:8184
const DEFAULT_CORNER_HEIGHT = 16 # ui.py:8185
const DEFAULT_LINE_WIDTH = 16 # ui.py:8186
const DEFAULT_LINE_HEIGHT = 16 # ui.py:8187
var DEFAULT_BOARD_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 0.51) # ui.py:8188
var LT = 0 # ui.py:8190
var LB = 1 # ui.py:8191
var RT = 2 # ui.py:8192
var RB = 3 # ui.py:8193
var L = 0 # ui.py:8194
var R = 1 # ui.py:8195
var T = 2 # ui.py:8196
var B = 3 # ui.py:8197
var type
var base
var width
var height
var Corners
var Lines

# ui.py:8199 ShopDecoThinboard.__init__
func _init(type = 0, layer = "UI"):
	var base
	super(layer)
	self.type = type
	base = ui.Bar.new()
	base.SetParent(self)
	base.AddFlag("attach")
	base.AddFlag("not_pick")
	base.SetPosition(self.DEFAULT_CORNER_WIDTH, self.DEFAULT_CORNER_HEIGHT)
	base.SetColor(self.DEFAULT_BOARD_COLOR)
	base.Hide()
	self.base = base
	self.width = 190
	self.height = 32
	self.SetStyle(type)
	self.Refresh()

# ui.py:8219 ShopDecoThinboard.__del__: Window's _notification already runs for every subclass.

# ui.py:8222 ShopDecoThinboard.GetStyle
func GetStyle(type):
	var name
	var path
	var text_color
	var CornerFileNames
	var LineFileNames
	# import privateShop
	var _t1 = privateShop.GetTitleDeco(type)
	name = _t1[0]
	path = _t1[1]
	text_color = _t1[2]
	CornerFileNames = ["left_top", "left_bottom", "right_top", "right_bottom"].map(func(dir): return ((path + "_") + dir) + ".tga")
	LineFileNames = ["left", "right", "top", "bottom"].map(func(dir): return ((path + "_") + dir) + ".tga")
	return [CornerFileNames, LineFileNames]

# ui.py:8232 ShopDecoThinboard.SetStyle
func SetStyle(type):
	var CornerFileNames
	var LineFileNames
	var fileName
	var Corner
	var Line
	self.type = type
	var _t1 = self.GetStyle(type)
	CornerFileNames = _t1[0]
	LineFileNames = _t1[1]
	if (CornerFileNames == null) or (LineFileNames == null):
		return null
	self.Corners = []
	for _i2 in CornerFileNames:
		fileName = _i2
		Corner = ui.ExpandedImageBox.new()
		Corner.AddFlag("attach")
		Corner.AddFlag("not_pick")
		Corner.LoadImage(fileName)
		Corner.SetParent(self)
		Corner.SetPosition(0, 0)
		Corner.Show()
		self.Corners.append(Corner)
	self.Lines = []
	for _i3 in LineFileNames:
		fileName = _i3
		Line = ui.ExpandedImageBox.new()
		Line.AddFlag("attach")
		Line.AddFlag("not_pick")
		Line.LoadImage(fileName)
		Line.SetParent(self)
		Line.SetPosition(0, 0)
		Line.Show()
		self.Lines.append(Line)
	if (ui._py.eq(self.type, 0)):
		self.base.Show()
	else:
		self.base.Hide()
	self.Refresh()

# ui.py:8269 ShopDecoThinboard.SetBoardSize
func SetBoardSize(width, height):
	if (ui._py.eq(self.type, 0)):
		self.width = max(self.DEFAULT_CORNER_WIDTH * 2, width)
		self.height = max(self.DEFAULT_CORNER_HEIGHT * 2, height)
	else:
		self.width = max(self.DEFAULT_VALUE * 2, width)
		self.height = max(self.DEFAULT_VALUE * 2, height)
	super.SetSize(self.width, self.height)
	self.Refresh()

# ui.py:8281 ShopDecoThinboard.Refresh
func Refresh():
	var verticalShowingPercentage
	var horizontalShowingPercentage
	if (ui._py.eq(self.type, 0)):
		self.Corners[self.LB].SetPosition(0, self.height - self.DEFAULT_CORNER_HEIGHT)
		self.Corners[self.RT].SetPosition(self.width - self.DEFAULT_CORNER_WIDTH, 0)
		self.Corners[self.RB].SetPosition(self.width - self.DEFAULT_CORNER_WIDTH, self.height - self.DEFAULT_CORNER_HEIGHT)
		self.Lines[self.L].SetPosition(0, self.DEFAULT_CORNER_HEIGHT)
		self.Lines[self.T].SetPosition(self.DEFAULT_CORNER_WIDTH, 0)
		self.Lines[self.R].SetPosition(self.width - self.DEFAULT_CORNER_WIDTH, self.DEFAULT_CORNER_HEIGHT)
		self.Lines[self.B].SetPosition(self.DEFAULT_CORNER_HEIGHT, self.height - self.DEFAULT_CORNER_HEIGHT)
		verticalShowingPercentage = float((self.height - (self.DEFAULT_CORNER_HEIGHT * 2)) - self.DEFAULT_LINE_HEIGHT) / self.DEFAULT_LINE_HEIGHT
		horizontalShowingPercentage = float((self.width - (self.DEFAULT_CORNER_WIDTH * 2)) - self.DEFAULT_LINE_WIDTH) / self.DEFAULT_LINE_WIDTH
		self.Lines[self.L].SetRenderingRect(0, 0, 0, verticalShowingPercentage)
		self.Lines[self.R].SetRenderingRect(0, 0, 0, verticalShowingPercentage)
		self.Lines[self.T].SetRenderingRect(0, 0, horizontalShowingPercentage, 0)
		self.Lines[self.B].SetRenderingRect(0, 0, horizontalShowingPercentage, 0)
		self.base.SetSize(self.width - (self.DEFAULT_CORNER_WIDTH * 2), self.height - (self.DEFAULT_CORNER_HEIGHT * 2))
		self.base.Show()
	else:
		self.Corners[self.LT].SetPosition((-self.CORNER_WIDTH) + self.DEFAULT_VALUE, (-self.CORNER_HEIGHT) + self.DEFAULT_VALUE)
		self.Corners[self.LB].SetPosition((-self.CORNER_WIDTH) + self.DEFAULT_VALUE, (self.height - self.CORNER_HEIGHT) + self.DEFAULT_VALUE)
		self.Corners[self.RT].SetPosition(self.width - self.DEFAULT_VALUE, (-self.CORNER_HEIGHT) + self.DEFAULT_VALUE)
		self.Corners[self.RB].SetPosition(self.width - self.DEFAULT_VALUE, (self.height - self.CORNER_HEIGHT) + self.DEFAULT_VALUE)
		self.Lines[self.L].SetPosition(0, self.DEFAULT_VALUE)
		self.Lines[self.R].SetPosition(self.width - self.DEFAULT_VALUE, self.DEFAULT_VALUE)
		self.Lines[self.B].SetPosition(self.DEFAULT_VALUE, (self.height - self.LINE_HEIGHT) + self.DEFAULT_VALUE)
		self.Lines[self.T].SetPosition(self.DEFAULT_VALUE, (-self.LINE_HEIGHT) + self.DEFAULT_VALUE)
		verticalShowingPercentage = float((self.height - (self.DEFAULT_VALUE * 2)) - self.DEFAULT_VALUE) / self.DEFAULT_VALUE
		horizontalShowingPercentage = float((self.width - (self.DEFAULT_VALUE * 2)) - self.DEFAULT_VALUE) / self.DEFAULT_VALUE
		self.Lines[self.L].SetRenderingRect(0, 0, 0, verticalShowingPercentage)
		self.Lines[self.R].SetRenderingRect(0, 0, 0, verticalShowingPercentage)
		self.Lines[self.T].SetRenderingRect(0, 0, horizontalShowingPercentage, 0)
		self.Lines[self.B].SetRenderingRect(0, 0, horizontalShowingPercentage, 0)
		self.base.Hide()

# ui.py:8324 ShopDecoThinboard.ShowInternal
func ShowInternal():
	var wnd
	for _i1 in self.Lines:
		wnd = _i1
		wnd.Show()
	for _i2 in self.Corners:
		wnd = _i2
		wnd.Show()

# ui.py:8330 ShopDecoThinboard.HideInternal
func HideInternal():
	var wnd
	for _i1 in self.Lines:
		wnd = _i1
		wnd.Hide()
	for _i2 in self.Corners:
		wnd = _i2
		wnd.Hide()
