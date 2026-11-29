# Port of `client/root/ui.py` class `Gauge` (line 3790).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

const SLOT_WIDTH = 16 # ui.py:3792
const SLOT_HEIGHT = 7 # ui.py:3793
const GAUGE_TEMPORARY_PLACE = 12 # ui.py:3795
const GAUGE_WIDTH = 16 # ui.py:3796
var width
var ShowToolTipEvent
var ShowToolTipArg
var HideToolTipEvent
var HideToolTipArg
var ToolTipText
var imgLeft
var imgCenter
var imgRight
var imgGauge

# ui.py:3798 Gauge.__init__
func _init():
	super()
	self.width = 0
	if app.ENABLE_SHIP_DEFENSE:
		self.ShowToolTipEvent = null
		self.ShowToolTipArg = null
		self.HideToolTipEvent = null
		self.HideToolTipArg = null
		self.ToolTipText = null

# ui.py:3809 Gauge.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	if app.ENABLE_SHIP_DEFENSE:
		ShowToolTipEvent = null
		ShowToolTipArg = null
		HideToolTipEvent = null
		HideToolTipArg = null

# ui.py:3818 Gauge.MakeGauge
func MakeGauge(width, color):
	var imgSlotLeft
	var imgSlotRight
	var imgSlotCenter
	var imgGauge
	self.width = max(48, width)
	imgSlotLeft = ui.ImageBox.new()
	imgSlotLeft.SetParent(self)
	imgSlotLeft.LoadImage("d:/ymir work/ui/pattern/gauge_slot_left.tga")
	imgSlotLeft.Show()
	imgSlotRight = ui.ImageBox.new()
	imgSlotRight.SetParent(self)
	imgSlotRight.LoadImage("d:/ymir work/ui/pattern/gauge_slot_right.tga")
	imgSlotRight.Show()
	imgSlotRight.SetPosition(width - self.SLOT_WIDTH, 0)
	imgSlotCenter = ui.ExpandedImageBox.new()
	imgSlotCenter.SetParent(self)
	imgSlotCenter.LoadImage("d:/ymir work/ui/pattern/gauge_slot_center.tga")
	imgSlotCenter.Show()
	imgSlotCenter.SetRenderingRect(0.0, 0.0, float((width - (self.SLOT_WIDTH * 2)) - self.SLOT_WIDTH) / self.SLOT_WIDTH, 0.0)
	imgSlotCenter.SetPosition(self.SLOT_WIDTH, 0)
	imgGauge = ui.ExpandedImageBox.new()
	imgGauge.SetParent(self)
	imgGauge.LoadImage(("d:/ymir work/ui/pattern/gauge_" + color) + ".tga")
	imgGauge.Show()
	imgGauge.SetRenderingRect(0.0, 0.0, 0.0, 0.0)
	imgGauge.SetPosition(self.GAUGE_TEMPORARY_PLACE, 0)
	imgSlotLeft.AddFlag("attach")
	imgSlotCenter.AddFlag("attach")
	imgSlotRight.AddFlag("attach")
	self.imgLeft = imgSlotLeft
	self.imgCenter = imgSlotCenter
	self.imgRight = imgSlotRight
	self.imgGauge = imgGauge
	self.SetSize(width, self.SLOT_HEIGHT)

# ui.py:3858 Gauge.SetPercentage
func SetPercentage(curValue, maxValue):
	var percentage
	var gaugeSize
	if (maxValue > 0.0):
		percentage = min(1.0, float(curValue) / float(maxValue))
	else:
		percentage = 0.0
	gaugeSize = (-1.0) + ((float(self.width - (self.GAUGE_TEMPORARY_PLACE * 2)) * percentage) / self.GAUGE_WIDTH)
	self.imgGauge.SetRenderingRect(0.0, 0.0, gaugeSize, 0.0)

# ui.py:3871 Gauge.SetShowToolTipEvent (app.ENABLE_SHIP_DEFENSE)
func SetShowToolTipEvent(func_, ...args: Array):
	self.ShowToolTipEvent = func_
	self.ShowToolTipArg = args

# ui.py:3875 Gauge.SetHideToolTipEvent (app.ENABLE_SHIP_DEFENSE)
func SetHideToolTipEvent(func_, ...args: Array):
	self.HideToolTipEvent = func_
	self.HideToolTipArg = args

# ui.py:3879 Gauge.ShowToolTip (app.ENABLE_SHIP_DEFENSE)
func ShowToolTip():
	if self.ToolTipText:
		self.ToolTipText.Show()

# ui.py:3883 Gauge.HideToolTip (app.ENABLE_SHIP_DEFENSE)
func HideToolTip():
	if self.ToolTipText:
		self.ToolTipText.Hide()

# ui.py:3887 Gauge.SetToolTipText (app.ENABLE_SHIP_DEFENSE)
func SetToolTipText(text, x = 0, y = -19):
	self.SetFormToolTipText("TEXT", text, x, y)

# ui.py:3890 Gauge.SetFormToolTipText (app.ENABLE_SHIP_DEFENSE)
func SetFormToolTipText(type, text, x, y):
	var toolTip
	if not self.ToolTipText:
		toolTip = ui._py.call0(ui.createToolTipWindowDict[type])
		toolTip.SetParent(self)
		toolTip.SetSize(0, 0)
		toolTip.SetHorizontalAlignCenter()
		toolTip.SetOutline()
		toolTip.Hide()
		toolTip.SetPosition(x + (ui._py.div(self.GetWidth(), 2)), y)
		self.ToolTipText = toolTip
	self.ToolTipText.SetText(text)
