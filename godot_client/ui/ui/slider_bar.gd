# Port of `client/root/ui.py` class `SliderBar` (line 6940).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var curPos
var pageSize
var eventChange
var backGroundImage
var cursor

# ui.py:6942 SliderBar.__init__
func _init():
	super()
	self.curPos = 1.0
	self.pageSize = 1.0
	self.eventChange = null
	self.__CreateBackGroundImage()
	self.__CreateCursor()

# ui.py:6952 SliderBar.__del__: Window's _notification already runs for every subclass.

# ui.py:6955 SliderBar.__CreateBackGroundImage
func __CreateBackGroundImage():
	var img
	img = ui.ImageBox.new()
	img.SetParent(self)
	img.LoadImage("d:/ymir work/ui/game/windows/sliderbar.sub")
	img.Show()
	self.backGroundImage = img
	self.SetSize(self.backGroundImage.GetWidth(), self.backGroundImage.GetHeight())

# ui.py:6965 SliderBar.__CreateCursor
func __CreateCursor():
	var cursor
	cursor = ui.DragButton.new()
	cursor.AddFlag("movable")
	cursor.AddFlag("restrict_y")
	cursor.SetParent(self)
	cursor.SetMoveEvent(self.__OnMove)
	cursor.SetUpVisual("d:/ymir work/ui/game/windows/sliderbar_cursor.sub")
	cursor.SetOverVisual("d:/ymir work/ui/game/windows/sliderbar_cursor.sub")
	cursor.SetDownVisual("d:/ymir work/ui/game/windows/sliderbar_cursor.sub")
	cursor.Show()
	self.cursor = cursor
	self.cursor.SetRestrictMovementArea(0, 0, self.backGroundImage.GetWidth(), 0)
	self.pageSize = self.backGroundImage.GetWidth() - self.cursor.GetWidth()

# ui.py:6981 SliderBar.__OnMove
func __OnMove():
	var xLocal
	var yLocal
	var _t1 = self.cursor.GetLocalPosition()
	xLocal = _t1[0]
	yLocal = _t1[1]
	self.curPos = float(xLocal) / float(self.pageSize)
	if self.eventChange:
		self.eventChange.call()

# ui.py:6988 SliderBar.SetSliderPos
func SetSliderPos(pos):
	self.curPos = pos
	self.cursor.SetPosition(int(self.pageSize * pos), 0)

# ui.py:6992 SliderBar.GetSliderPos
func GetSliderPos():
	return self.curPos

# ui.py:6995 SliderBar.SetEvent
func SetEvent(event):
	self.eventChange = event

# ui.py:6998 SliderBar.Enable
func Enable():
	self.cursor.Show()

# ui.py:7001 SliderBar.Disable
func Disable():
	self.cursor.Hide()
