# Port of `client/root/ui.py` class `HorizontalBar` (line 3697).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

const BLOCK_WIDTH = 32 # ui.py:3699
const BLOCK_HEIGHT = 17 # ui.py:3700
var imgLeft
var imgCenter
var imgRight

# ui.py:3702 HorizontalBar.__init__
func _init():
	super()
	self.AddFlag("attach")

# ui.py:3706 HorizontalBar.__del__: Window's _notification already runs for every subclass.

# ui.py:3709 HorizontalBar.Create
func Create(width):
	var imgLeft
	var imgCenter
	var imgRight
	width = max(96, width)
	imgLeft = ui.ImageBox.new()
	imgLeft.SetParent(self)
	imgLeft.AddFlag("not_pick")
	imgLeft.LoadImage("d:/ymir work/ui/pattern/horizontalbar_left.tga")
	imgLeft.Show()
	imgCenter = ui.ExpandedImageBox.new()
	imgCenter.SetParent(self)
	imgCenter.AddFlag("not_pick")
	imgCenter.LoadImage("d:/ymir work/ui/pattern/horizontalbar_center.tga")
	imgCenter.Show()
	imgRight = ui.ImageBox.new()
	imgRight.SetParent(self)
	imgRight.AddFlag("not_pick")
	imgRight.LoadImage("d:/ymir work/ui/pattern/horizontalbar_right.tga")
	imgRight.Show()
	self.imgLeft = imgLeft
	self.imgCenter = imgCenter
	self.imgRight = imgRight
	self.SetWidth(width)

# ui.py:3736 HorizontalBar.SetWidth
func SetWidth(width):
	self.imgCenter.SetRenderingRect(0.0, 0.0, float((width - (self.BLOCK_WIDTH * 2)) - self.BLOCK_WIDTH) / self.BLOCK_WIDTH, 0.0)
	self.imgCenter.SetPosition(self.BLOCK_WIDTH, 0)
	self.imgRight.SetPosition(width - self.BLOCK_WIDTH, 0)
	self.SetSize(width, self.BLOCK_HEIGHT)
