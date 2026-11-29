# Port of `client/root/ui.py` class `BattlePassGauge` (line 4045), the live definition: ui.py also defines it at line(s) 3903, which the later definition replaces.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

const SLOT_WIDTH = 16 # ui.py:4047
const SLOT_HEIGHT = 7 # ui.py:4048
const GAUGE_TEMPORARY_PLACE = 12 # ui.py:4050
const GAUGE_WIDTH = 16 # ui.py:4051
var width
var showtooltipevent
var showtooltiparg
var ToolTipText
var imgLeft
var imgCenter
var imgRight
var imgGauge
var imgGaugeBack
var curValue
var maxValue
var currentGaugeColor
var lastCurValue
var lastMaxValue

# ui.py:4053 BattlePassGauge.__init__
func _init():
	super()
	self.width = 0
	self.showtooltipevent = null
	self.showtooltiparg = null
	self.hidetooltipevent = null
	self.hidetooltiparg = null
	self.ToolTipText = null

# ui.py:4062 BattlePassGauge.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	showtooltipevent = null
	showtooltiparg = null
	hidetooltipevent = null
	hidetooltiparg = null

# ui.py:4069 BattlePassGauge.MakeGauge
func MakeGauge(width, color):
	var imgSlotLeft
	var imgSlotRight
	var imgSlotCenter
	var imgGaugeBack
	var imgGauge
	self.width = max(48, width)
	imgSlotLeft = ui.ImageBox.new()
	imgSlotLeft.SetParent(self)
	imgSlotLeft.LoadImage("d:/ymir work/battle_pass/gauge/gauge_slot_left.tga")
	imgSlotLeft.Show()
	imgSlotRight = ui.ImageBox.new()
	imgSlotRight.SetParent(self)
	imgSlotRight.LoadImage("d:/ymir work/battle_pass/gauge/gauge_slot_right.tga")
	imgSlotRight.Show()
	imgSlotRight.SetPosition(width - self.SLOT_WIDTH, 0)
	imgSlotCenter = ui.ExpandedImageBox.new()
	imgSlotCenter.SetParent(self)
	imgSlotCenter.LoadImage("d:/ymir work/battle_pass/gauge/gauge_slot_center.tga")
	imgSlotCenter.Show()
	imgSlotCenter.SetRenderingRect(0.0, 0.0, float((width - (self.SLOT_WIDTH * 2)) - self.SLOT_WIDTH) / self.SLOT_WIDTH, 0.0)
	imgSlotCenter.SetPosition(self.SLOT_WIDTH, 0)
	imgGaugeBack = ui.ExpandedImageBox.new()
	imgGaugeBack.SetParent(self)
	imgGaugeBack.LoadImage(("d:/ymir work/battle_pass/gauge/gauge_" + color) + ".tga")
	imgGaugeBack.Hide()
	imgGaugeBack.SetRenderingRect(0.0, 0.0, 0.0, 0.0)
	imgGaugeBack.SetPosition(self.GAUGE_TEMPORARY_PLACE, 0)
	imgGauge = ui.ExpandedImageBox.new()
	imgGauge.SetParent(self)
	imgGauge.LoadImage(("d:/ymir work/battle_pass/gauge/gauge_" + color) + ".tga")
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
	self.imgGaugeBack = imgGaugeBack
	self.curValue = 100
	self.maxValue = 100
	self.currentGaugeColor = color
	self.SetSize(width, self.SLOT_HEIGHT)

# ui.py:4120 BattlePassGauge.SetColor
func SetColor(color):
	if (UiUtil.eq(self.currentGaugeColor, color)):
		return null
	self.currentGaugeColor = color
	self.imgGauge.LoadImage(("d:/ymir work/battle_pass/gauge/gauge_" + color) + ".tga")
	self.SetPercentage(self.curValue, self.maxValue)

# ui.py:4128 BattlePassGauge.SetPercentage
func SetPercentage(curValue, maxValue):
	var percentage
	var gaugeSize
	if (maxValue > 0.0):
		percentage = min(1.0, float(curValue) / float(maxValue))
	else:
		percentage = 0.0
	self.lastCurValue = curValue
	self.lastMaxValue = maxValue
	gaugeSize = (-1.0) + ((float(self.width - (self.GAUGE_TEMPORARY_PLACE * 2)) * percentage) / self.GAUGE_WIDTH)
	self.imgGauge.SetRenderingRect(0.0, 0.0, gaugeSize, 0.0)

# ui.py:4140 BattlePassGauge.SetPercentageBack
func SetPercentageBack(curValue, maxValue):
	var percentage
	var gaugeSize
	if not self.imgGaugeBack.IsShow():
		self.imgGaugeBack.Show()
	if (maxValue > 0.0):
		percentage = min(1.0, float(curValue) / float(maxValue))
	else:
		percentage = 0.0
	gaugeSize = (-1.0) + ((float(self.width - (self.GAUGE_TEMPORARY_PLACE * 2)) * percentage) / self.GAUGE_WIDTH)
	self.imgGaugeBack.SetRenderingRect(0.0, 0.0, gaugeSize, 0.0)

# ui.py:4154 BattlePassGauge.SetShowToolTipEvent
func SetShowToolTipEvent(func_, ...args: Array):
	self.showtooltipevent = func_
	self.showtooltiparg = args

# ui.py:4159 BattlePassGauge.SetHideToolTipEvent
func SetHideToolTipEvent(func_, ...args: Array):
	self.hidetooltipevent = func_
	self.hidetooltiparg = args

# ui.py:4163 BattlePassGauge.ShowToolTip
func ShowToolTip():
	if self.ToolTipText:
		self.ToolTipText.Show()

# ui.py:4167 BattlePassGauge.HideToolTip
func HideToolTip():
	if self.ToolTipText:
		self.ToolTipText.Hide()

# ui.py:4171 BattlePassGauge.SetToolTipText
func SetToolTipText(text, x = 0, y = -19):
	self.SetFormToolTipText("TEXT", text, x, y)

# ui.py:4174 BattlePassGauge.SetFormToolTipText
func SetFormToolTipText(type, text, x, y):
	var toolTip
	if not self.ToolTipText:
		toolTip = UiUtil.call0(ui.createToolTipWindowDict[type])
		toolTip.SetParent(self)
		toolTip.SetSize(0, 0)
		toolTip.SetHorizontalAlignCenter()
		toolTip.SetOutline()
		toolTip.Hide()
		toolTip.SetPosition(x + (UiUtil.div(self.GetWidth(), 2)), y)
		self.ToolTipText = toolTip
	self.ToolTipText.SetText(text)
