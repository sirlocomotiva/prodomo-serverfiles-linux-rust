# Port of `client/root/ui.py` class `TitleBar` (line 3488).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

const BLOCK_WIDTH = 32 # ui.py:3490
const BLOCK_HEIGHT = 23 # ui.py:3491
var imgLeft
var imgCenter
var imgRight
var btnClose
var btnMinimize

# ui.py:3493 TitleBar.__init__
func _init():
	super()
	self.AddFlag("attach")

# ui.py:3497 TitleBar.__del__: Window's _notification already runs for every subclass.

# ui.py:3500 TitleBar.MakeTitleBar
func MakeTitleBar(width, color):
	var imgLeft
	var imgCenter
	var imgRight
	var btnClose
	var btnMinimize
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
	if localeInfo.IsARABIC():
		imgLeft.LoadImage("locale/ae/ui/pattern/titlebar_left.tga")
		imgCenter.LoadImage("locale/ae/ui/pattern/titlebar_center.tga")
		imgRight.LoadImage("locale/ae/ui/pattern/titlebar_right.tga")
	else:
		imgLeft.LoadImage("d:/ymir work/ui/pattern/titlebar_left.tga")
		imgCenter.LoadImage("d:/ymir work/ui/pattern/titlebar_center.tga")
		imgRight.LoadImage("d:/ymir work/ui/pattern/titlebar_right.tga")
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
	btnMinimize = ui.ImageBox.new()
	btnMinimize.AddFlag("not_pick")
	btnMinimize.SetParent(self)
	btnMinimize.LoadImage("d:/ymir work/ui/pattern/titlebar_minimize_baseframe.tga")
	btnMinimize.Hide()
	btnMinimize.Button = ui.Button_.new()
	btnMinimize.Button.SetParent(btnMinimize)
	btnMinimize.Button.SetPosition(3, 3)
	btnMinimize.Button.SetUpVisual("d:/ymir work/ui/public/minimize_button_01.sub")
	btnMinimize.Button.SetOverVisual("d:/ymir work/ui/public/minimize_button_02.sub")
	btnMinimize.Button.SetDownVisual("d:/ymir work/ui/public/minimize_button_03.sub")
	btnMinimize.Button.Show()
	self.imgLeft = imgLeft
	self.imgCenter = imgCenter
	self.imgRight = imgRight
	self.btnClose = btnClose
	self.btnMinimize = btnMinimize
	self.SetWidth(width)

# ui.py:3561 TitleBar.AdjustButtonsPosition
func AdjustButtonsPosition():
	if localeInfo.IsARABIC():
		self.btnClose.SetPosition(3, 3)
		if self.btnClose.IsShow():
			self.btnMinimize.SetPosition(3 + self.btnClose.GetWidth(), 3)
		else:
			self.btnMinimize.SetPosition(3, 3)
	else:
		self.btnClose.SetPosition((self.GetWidth() - self.btnClose.GetWidth()) - 3, 3)
		if self.btnClose.IsShow():
			self.btnMinimize.SetPosition(((self.GetWidth() - self.btnClose.GetWidth()) - self.btnMinimize.GetWidth()) - 6, 0)
		else:
			self.btnMinimize.SetPosition(self.GetWidth() - self.btnMinimize.GetWidth(), 0)

# ui.py:3575 TitleBar.SetWidth
func SetWidth(width):
	self.imgCenter.SetRenderingRect(0.0, 0.0, float((width - (self.BLOCK_WIDTH * 2)) - self.BLOCK_WIDTH) / self.BLOCK_WIDTH, 0.0)
	self.imgCenter.SetPosition(self.BLOCK_WIDTH, 0)
	self.imgRight.SetPosition(width - self.BLOCK_WIDTH, 0)
	if localeInfo.IsARABIC():
		self.btnClose.SetPosition(3, 3)
	else:
		self.btnClose.SetPosition((width - self.btnClose.GetWidth()) - 3, 3)
	self.SetSize(width, self.BLOCK_HEIGHT)

# ui.py:3587 TitleBar.SetCloseEvent
func SetCloseEvent(event):
	self.btnClose.SetEvent(event)

# ui.py:3590 TitleBar.SetMinimizeEvent
func SetMinimizeEvent(event):
	self.btnMinimize.Button.SetEvent(event)

# ui.py:3594 TitleBar.CloseButtonHide (app.ENABLE_DETALII_RESCRISE)
func CloseButtonHide():
	if localeInfo.IsARABIC():
		self.imgLeft.LoadImage("d:/ymir work/ui/pattern/titlebar_right_02.tga")
		self.imgLeft.LeftRightReverse()
		self.btnClose.Hide()
	else:
		self.imgRight.LoadImage("d:/ymir work/ui/pattern/titlebar_right_02.tga")
		self.btnClose.Hide()

# ui.py:3603 TitleBar.MinimizeButtonShow
func MinimizeButtonShow():
	if not self.btnClose.IsShow():
		self.imgRight.LoadImage("d:/ymir work/ui/pattern/titlebar_right.tga")
	self.btnMinimize.Show()
	self.AdjustButtonsPosition()
