# Port of `client/root/ui.py` class `DynamicGauge` (line 4188).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/gauge.gd"

var dynamicGaugePerc = null # ui.py:4189
var newGaugePerc = 0 # ui.py:4190
var imgGauge2

# ui.py:4191 DynamicGauge.__init__
func _init():
	super()

# ui.py:4193 DynamicGauge.__del__: Window's _notification already runs for every subclass.

# ui.py:4196 DynamicGauge.MakeGauge
func MakeGauge(width, color1, color2 = null):
	var imgGauge2
	super.MakeGauge(width, color2)
	imgGauge2 = ui.ExpandedImageBox.new()
	imgGauge2.SetParent(self)
	imgGauge2.LoadImage(("d:/ymir work/ui/pattern/gauge_" + color1) + ".tga")
	imgGauge2.Show()
	imgGauge2.SetRenderingRect(0.0, 0.0, 0.0, 0.0)
	imgGauge2.SetPosition(self.GAUGE_TEMPORARY_PLACE, 0)
	self.imgGauge2 = imgGauge2

# ui.py:4207 DynamicGauge.SetPercentage
func SetPercentage(curValue, maxValue):
	var percentage
	var gaugeSize
	if (maxValue > 0.0):
		percentage = min(1.0, float(curValue) / float(maxValue))
	else:
		percentage = 0.0
	gaugeSize = (-1.0) + ((float(self.width - (self.GAUGE_TEMPORARY_PLACE * 2)) * percentage) / self.GAUGE_WIDTH)
	if (self.dynamicGaugePerc == null):
		self.imgGauge.SetRenderingRect(0.0, 0.0, (-1.0) + ((float(self.width - (self.GAUGE_TEMPORARY_PLACE * 2)) * percentage) / self.GAUGE_WIDTH), 0.0)
		self.dynamicGaugePerc = percentage
	elif ((self.dynamicGaugePerc + 0.2) < self.newGaugePerc):
		self.imgGauge.SetRenderingRect(0.0, 0.0, (-1.0) + ((float(self.width - (self.GAUGE_TEMPORARY_PLACE * 2)) * self.newGaugePerc) / self.GAUGE_WIDTH), 0.0)
		self.dynamicGaugePerc = self.newGaugePerc
	self.newGaugePerc = percentage
	self.imgGauge2.SetRenderingRect(0.0, 0.0, gaugeSize, 0.0)
	if (UiUtil.eq(percentage, 0)):
		self.imgGauge.Hide()
	else:
		self.imgGauge.Show()

# ui.py:4230 DynamicGauge.OnUpdate
func OnUpdate():
	if (self.dynamicGaugePerc > self.newGaugePerc):
		self.dynamicGaugePerc = self.dynamicGaugePerc - 0.005
		self.imgGauge.SetRenderingRect(0.0, 0.0, (-1.0) + ((float(self.width - (self.GAUGE_TEMPORARY_PLACE * 2)) * self.dynamicGaugePerc) / self.GAUGE_WIDTH), 0.0)
	elif (self.dynamicGaugePerc < self.newGaugePerc):
		self.dynamicGaugePerc = self.newGaugePerc
		self.imgGauge.SetRenderingRect(0.0, 0.0, (-1.0) + ((float(self.width - (self.GAUGE_TEMPORARY_PLACE * 2)) * self.dynamicGaugePerc) / self.GAUGE_WIDTH), 0.0)
