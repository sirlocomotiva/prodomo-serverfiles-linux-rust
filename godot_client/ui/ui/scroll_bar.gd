# Port of `client/root/ui.py` class `ScrollBar` (line 6474).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

static var SCROLLBAR_WIDTH = 17 # ui.py:6476
var SCROLLBAR_MIDDLE_HEIGHT = 9 # ui.py:6477
var SCROLLBAR_BUTTON_WIDTH = 17 # ui.py:6478
var SCROLLBAR_BUTTON_HEIGHT = 17 # ui.py:6479
var MIDDLE_BAR_POS = 5 # ui.py:6480
var MIDDLE_BAR_UPPER_PLACE = 3 # ui.py:6481
var MIDDLE_BAR_DOWNER_PLACE = 4 # ui.py:6482
var TEMP_SPACE = MIDDLE_BAR_UPPER_PLACE + MIDDLE_BAR_DOWNER_PLACE # ui.py:6483
var pageSize
var curPos
var eventScroll
var lockFlag
var scrollStep
var scroll_span
var upButton
var downButton
var middleBar
var barSlot

# ui.py:6485 ScrollBar.MiddleBar
class MiddleBar extends "res://ui/ui/drag_button.gd":
	var top
	var bottom
	var middle

	# ui.py:6486 MiddleBar.__init__
	func _init():
		super()
		self.AddFlag("movable")

	# ui.py:6491 MiddleBar.MakeImage
	func MakeImage():
		var top
		var bottom
		var middle
		top = ui.ImageBox.new()
		top.SetParent(self)
		top.LoadImage("d:/ymir work/ui/pattern/ScrollBar_Top.tga")
		top.SetPosition(0, 0)
		top.AddFlag("not_pick")
		top.Show()
		bottom = ui.ImageBox.new()
		bottom.SetParent(self)
		bottom.LoadImage("d:/ymir work/ui/pattern/ScrollBar_Bottom.tga")
		bottom.AddFlag("not_pick")
		bottom.Show()
		middle = ui.ExpandedImageBox.new()
		middle.SetParent(self)
		middle.LoadImage("d:/ymir work/ui/pattern/ScrollBar_Middle.tga")
		middle.SetPosition(0, 4)
		middle.AddFlag("not_pick")
		middle.Show()
		self.top = top
		self.bottom = bottom
		self.middle = middle

	# ui.py:6515 MiddleBar.SetSize
	func SetSize(height, _unused1 = null):
		height = max(12, height)
		super.SetSize(10, height)
		self.bottom.SetPosition(0, height - 4)
		height -= 4 * 3
		self.middle.SetRenderingRect(0, 0, 0, float(height) / 4.0)

# ui.py:6523 ScrollBar.__init__
func _init():
	super()
	self.pageSize = 1
	self.curPos = 0.0
	self.eventScroll = func(...arg: Array): return null
	self.lockFlag = false
	self.scrollStep = 0.2
	self.scroll_span = 0
	self.CreateScrollBar()

# ui.py:6535 ScrollBar.__del__: Window's _notification already runs for every subclass.

# ui.py:6538 ScrollBar.CreateScrollBar
func CreateScrollBar():
	var barSlot
	var middleBar
	var upButton
	var downButton
	barSlot = ui.Bar3D.new()
	barSlot.SetParent(self)
	barSlot.AddFlag("not_pick")
	barSlot.Show()
	middleBar = MiddleBar.new()
	middleBar.SetParent(self)
	middleBar.SetMoveEvent(self.OnMove)
	middleBar.Show()
	middleBar.MakeImage()
	middleBar.SetSize(12)
	upButton = ui.Button_.new()
	upButton.SetParent(self)
	upButton.SetEvent(self.OnUp)
	upButton.SetUpVisual("d:/ymir work/ui/public/scrollbar_up_button_01.sub")
	upButton.SetOverVisual("d:/ymir work/ui/public/scrollbar_up_button_02.sub")
	upButton.SetDownVisual("d:/ymir work/ui/public/scrollbar_up_button_03.sub")
	upButton.Show()
	downButton = ui.Button_.new()
	downButton.SetParent(self)
	downButton.SetEvent(self.OnDown)
	downButton.SetUpVisual("d:/ymir work/ui/public/scrollbar_down_button_01.sub")
	downButton.SetOverVisual("d:/ymir work/ui/public/scrollbar_down_button_02.sub")
	downButton.SetDownVisual("d:/ymir work/ui/public/scrollbar_down_button_03.sub")
	downButton.Show()
	self.upButton = upButton
	self.downButton = downButton
	self.middleBar = middleBar
	self.barSlot = barSlot
	self.SCROLLBAR_WIDTH = self.upButton.GetWidth()
	self.SCROLLBAR_MIDDLE_HEIGHT = self.middleBar.GetHeight()
	self.SCROLLBAR_BUTTON_WIDTH = self.upButton.GetWidth()
	self.SCROLLBAR_BUTTON_HEIGHT = self.upButton.GetHeight()

# ui.py:6577 ScrollBar.Destroy
func Destroy():
	self.middleBar = null
	self.upButton = null
	self.downButton = null
	self.eventScroll = func(...arg: Array): return null

# ui.py:6583 ScrollBar.SetScrollEvent
func SetScrollEvent(event):
	self.eventScroll = event

# ui.py:6586 ScrollBar.SetMiddleBarSize
func SetMiddleBarSize(pageScale):
	var realHeight
	realHeight = self.GetHeight() - (self.SCROLLBAR_BUTTON_HEIGHT * 2)
	self.SCROLLBAR_MIDDLE_HEIGHT = int(pageScale * float(realHeight))
	self.middleBar.SetSize(self.SCROLLBAR_MIDDLE_HEIGHT)
	self.pageSize = ((self.GetHeight() - (self.SCROLLBAR_BUTTON_HEIGHT * 2)) - self.SCROLLBAR_MIDDLE_HEIGHT) - self.TEMP_SPACE

# ui.py:6592 ScrollBar.SetScrollBarSize
func SetScrollBarSize(height):
	self.pageSize = ((height - (self.SCROLLBAR_BUTTON_HEIGHT * 2)) - self.SCROLLBAR_MIDDLE_HEIGHT) - self.TEMP_SPACE
	self.SetSize(self.SCROLLBAR_WIDTH, height)
	self.upButton.SetPosition(0, 0)
	self.downButton.SetPosition(0, height - self.SCROLLBAR_BUTTON_HEIGHT)
	self.middleBar.SetRestrictMovementArea(self.MIDDLE_BAR_POS, self.SCROLLBAR_BUTTON_HEIGHT + self.MIDDLE_BAR_UPPER_PLACE, self.MIDDLE_BAR_POS + 2, (height - (self.SCROLLBAR_BUTTON_HEIGHT * 2)) - self.TEMP_SPACE)
	self.middleBar.SetPosition(self.MIDDLE_BAR_POS, 0)
	self.UpdateBarSlot()

# ui.py:6602 ScrollBar.UpdateBarSlot
func UpdateBarSlot():
	self.barSlot.SetPosition(0, self.SCROLLBAR_BUTTON_HEIGHT)
	self.barSlot.SetSize(self.GetWidth() - 2, (self.GetHeight() - (self.SCROLLBAR_BUTTON_HEIGHT * 2)) - 2)

# ui.py:6606 ScrollBar.GetPos
func GetPos():
	return self.curPos

# ui.py:6610 ScrollBar.SetSpan
func SetSpan(span):
	self.scroll_span = span

# ui.py:6613 ScrollBar.IncreaseSpan
func IncreaseSpan(span):
	self.scroll_span += span

# ui.py:6616 ScrollBar.GetSpan
func GetSpan():
	return self.scroll_span

# ui.py:6619 ScrollBar.SetPos
func SetPos(pos):
	var newPos
	pos = max(0.0, pos)
	pos = min(1.0, pos)
	newPos = float(self.pageSize) * pos
	self.middleBar.SetPosition(self.MIDDLE_BAR_POS, (int(newPos) + self.SCROLLBAR_BUTTON_HEIGHT) + self.MIDDLE_BAR_UPPER_PLACE)
	self.OnMove()

# ui.py:6627 ScrollBar.SetScrollStep
func SetScrollStep(step):
	self.scrollStep = step

# ui.py:6630 ScrollBar.GetScrollStep
func GetScrollStep():
	return self.scrollStep

# ui.py:6633 ScrollBar.OnUp
func OnUp():
	self.SetPos(self.curPos - self.scrollStep)

# ui.py:6636 ScrollBar.OnDown
func OnDown():
	self.SetPos(self.curPos + self.scrollStep)

# ui.py:6639 ScrollBar.OnMove
func OnMove():
	var xLocal
	var yLocal
	if self.lockFlag:
		return null
	if (UiUtil.eq(0, self.pageSize)):
		return null
	var _t1 = self.middleBar.GetLocalPosition()
	xLocal = _t1[0]
	yLocal = _t1[1]
	self.curPos = float((yLocal - self.SCROLLBAR_BUTTON_HEIGHT) - self.MIDDLE_BAR_UPPER_PLACE) / float(self.pageSize)
	self.eventScroll.call()

# ui.py:6652 ScrollBar.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var xMouseLocalPosition
	var yMouseLocalPosition
	var pickedPos
	var newPos
	var _t1 = self.GetMouseLocalPosition()
	xMouseLocalPosition = _t1[0]
	yMouseLocalPosition = _t1[1]
	pickedPos = (yMouseLocalPosition - self.SCROLLBAR_BUTTON_HEIGHT) - (UiUtil.div(self.SCROLLBAR_MIDDLE_HEIGHT, 2))
	newPos = float(pickedPos) / float(self.pageSize)
	self.SetPos(newPos)

# ui.py:6658 ScrollBar.LockScroll
func LockScroll():
	self.lockFlag = true

# ui.py:6661 ScrollBar.UnlockScroll
func UnlockScroll():
	self.lockFlag = false
