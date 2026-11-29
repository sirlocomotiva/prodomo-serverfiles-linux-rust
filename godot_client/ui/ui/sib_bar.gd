# Port of `client/root/ui.py` class `SibBar` (line 3745), defined under `app.ENABLE_MULTIFARM_BLOCK`.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

const BLOCK_WIDTH = 21 # ui.py:3746
const BLOCK_HEIGHT = 21 # ui.py:3747
var imgLeft
var imgCenter
var imgRight

# ui.py:3749 SibBar.__init__
func _init():
	super()
	self.AddFlag("attach")

# ui.py:3753 SibBar.__del__: Window's _notification already runs for every subclass.

# ui.py:3756 SibBar.Create
func Create(width):
	var imgLeft
	var imgCenter
	var imgRight
	width = max(96, width)
	imgLeft = ui.ImageBox.new()
	imgLeft.SetParent(self)
	imgLeft.AddFlag("not_pick")
	imgLeft.LoadImage("d:/ymir work/ui/pattern/border_c_left.tga")
	imgLeft.Show()
	imgCenter = ui.ExpandedImageBox.new()
	imgCenter.SetParent(self)
	imgCenter.AddFlag("not_pick")
	imgCenter.LoadImage("d:/ymir work/ui/pattern/border_c_middle.tga")
	imgCenter.Show()
	imgRight = ui.ImageBox.new()
	imgRight.SetParent(self)
	imgRight.AddFlag("not_pick")
	imgRight.LoadImage("d:/ymir work/ui/pattern/border_c_right.tga")
	imgRight.Show()
	self.imgLeft = imgLeft
	self.imgCenter = imgCenter
	self.imgRight = imgRight
	self.SetWidth(width)

# ui.py:3782 SibBar.SetWidth
func SetWidth(width):
	self.imgCenter.SetRenderingRect(0.0, 0.0, float((width - (self.BLOCK_WIDTH * 2)) - self.BLOCK_WIDTH) / self.BLOCK_WIDTH, 0.0)
	self.imgCenter.SetPosition(self.BLOCK_WIDTH, 0)
	self.imgRight.SetPosition(width - self.BLOCK_WIDTH, 0)
	self.SetSize(width, self.BLOCK_HEIGHT)
