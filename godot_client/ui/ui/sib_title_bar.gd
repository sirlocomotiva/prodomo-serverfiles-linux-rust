# Port of `client/root/ui.py` class `SibTitleBar` (line 3427), defined under `app.ENABLE_MULTIFARM_BLOCK`.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

const BLOCK_WIDTH = 21 # ui.py:3428
const BLOCK_HEIGHT = 21 # ui.py:3429
var imgLeft
var imgCenter
var imgRight
var btnClose

# ui.py:3431 SibTitleBar.__init__
func _init():
	super()
	self.AddFlag("attach")

# ui.py:3435 SibTitleBar.__del__: Window's _notification already runs for every subclass.

# ui.py:3438 SibTitleBar.MakeTitleBar
func MakeTitleBar(width, color):
	var imgLeft
	var imgCenter
	var imgRight
	var btnClose
	width = max(64, width)
	imgLeft = ui.ImageBox.new()
	imgCenter = ui.ExpandedImageBox.new()
	imgRight = ui.ImageBox.new()
	imgLeft.AddFlag("not_pick")
	imgCenter.AddFlag("not_pick")
	imgRight.AddFlag("not_pick")
	imgLeft.SetParent(self)
	imgCenter.SetParent(self)
	imgRight.SetParent(self)
	imgLeft.LoadImage("d:/ymir work/ui/pattern/border_c_left.tga")
	imgCenter.LoadImage("d:/ymir work/ui/pattern/border_c_middle.tga")
	imgRight.LoadImage("d:/ymir work/ui/pattern/border_c_right.tga")
	imgLeft.Show()
	imgCenter.Show()
	imgRight.Show()
	btnClose = ui.Button_.new()
	btnClose.SetParent(self)
	btnClose.SetUpVisual("d:/ymir work/ui/public/close_button_01.sub")
	btnClose.SetOverVisual("d:/ymir work/ui/public/close_button_02.sub")
	btnClose.SetDownVisual("d:/ymir work/ui/public/close_button_03.sub")
	btnClose.SetToolTipText(localeInfo.Get("UI_CLOSE"), 0, -23)
	btnClose.Show()
	self.imgLeft = imgLeft
	self.imgCenter = imgCenter
	self.imgRight = imgRight
	self.btnClose = btnClose
	self.SetWidth(width)

# ui.py:3473 SibTitleBar.SetWidth
func SetWidth(width):
	self.imgCenter.SetRenderingRect(0.0, 0.0, float((width - (self.BLOCK_WIDTH * 2)) - self.BLOCK_WIDTH) / self.BLOCK_WIDTH, 0.0)
	self.imgCenter.SetPosition(self.BLOCK_WIDTH, 0)
	self.imgRight.SetPosition(width - self.BLOCK_WIDTH, 0)
	self.btnClose.SetPosition((width - self.btnClose.GetWidth()) - 3, 3)
	self.SetSize(width, self.BLOCK_HEIGHT)

# ui.py:3480 SibTitleBar.SetCloseEvent
func SetCloseEvent(event):
	self.btnClose.SetEvent(event)

# ui.py:3483 SibTitleBar.CloseButtonHide
func CloseButtonHide():
	self.imgRight.LoadImage("d:/ymir work/ui/pattern/titlebar_right_02.tga")
	self.btnClose.Hide()
