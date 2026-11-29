# Port of `client/root/ui.py` class `ModernScrollBar` (line 4565).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var MIDDLE_BAR_POS = 2 # ui.py:4566
var MIDDLE_BAR_UPPER_PLACE = 1 # ui.py:4567
var MIDDLE_BAR_DOWNER_PLACE = 1 # ui.py:4568
var TEMP_SPACE = MIDDLE_BAR_UPPER_PLACE + MIDDLE_BAR_DOWNER_PLACE # ui.py:4569
var pageSize
var curPos
var eventScroll
var lockFlag
var scrollStep
var contentHeight
var barSlot
var middleBar

# ui.py:4571 ModernScrollBar.MiddleBar
class MiddleBar extends "res://ui/ui/drag_button.gd":
	var BUTTON_COLOR = grp.GenerateColor(0.4, 0.4, 0.4, 1.0) # ui.py:4572
	var BUTTON_ACTIVE_COLOR = grp.GenerateColor(0.7, 0.7, 0.7, 1.0) # ui.py:4573
	var bar

	# ui.py:4575 MiddleBar.__init__
	func _init():
		super()
		self.AddFlag("movable")
		self.bar = ui.Bar.new()

	# ui.py:4581 MiddleBar.MakeImage
	func MakeImage():
		self.bar = ui.Bar.new()
		self.bar.SetParent(self)
		self.bar.SetPosition(0, 0)
		self.bar.SetSize(10, 0)
		self.bar.SetColor(self.BUTTON_COLOR)
		self.bar.AddFlag("not_pick")
		self.bar.Show()

	# ui.py:4590 MiddleBar.OnMouseOverIn
	func OnMouseOverIn():
		self.bar.SetColor(self.BUTTON_ACTIVE_COLOR)

	# ui.py:4593 MiddleBar.OnMouseOverOut
	func OnMouseOverOut():
		self.bar.SetColor(self.BUTTON_COLOR)

	# ui.py:4596 MiddleBar.SetSize
	func SetSize(width, height, _unused1 = null):
		height = max(12, height)
		super.SetSize(width, height)
		self.bar.SetSize(width, height)

# ui.py:4601 ModernScrollBar.__init__
func _init():
	super()
	self.pageSize = 1
	self.curPos = 0.0
	self.eventScroll = func(...arg: Array): return null
	self.lockFlag = false
	self.scrollStep = 0.2
	self.contentHeight = 0
	self.CreateScrollBar()

# ui.py:4613 ModernScrollBar.__del__: Window's _notification already runs for every subclass.

# ui.py:4616 ModernScrollBar.CreateScrollBar
func CreateScrollBar():
	self.SetSize(10, 0)
	self.barSlot = ui.BoxedBoard.new()
	self.barSlot.SetParent(self)
	self.barSlot.AddFlag("not_pick")
	self.barSlot.Show()
	self.middleBar = MiddleBar.new()
	self.middleBar.SetParent(self)
	self.middleBar.SetMoveEvent(self.OnMove)
	self.middleBar.Show()
	self.middleBar.MakeImage()
	self.middleBar.SetSize(self.GetWidth() - 2, 12)

# ui.py:4631 ModernScrollBar.Destroy
func Destroy():
	self.barSlot = null
	self.middleBar = null
	self.eventScroll = func(...arg: Array): return null

# ui.py:4636 ModernScrollBar.SetScrollEvent
func SetScrollEvent(event):
	self.eventScroll = event

# ui.py:4639 ModernScrollBar.__SetMiddleBarSize
func __SetMiddleBarSize(pageScale):
	var realHeight
	realHeight = self.GetHeight() - 2
	self.middleBar.SetSize(self.GetWidth() - 2, int(pageScale * float(realHeight)))
	self.pageSize = (self.GetHeight() - self.middleBar.GetHeight()) - self.TEMP_SPACE

# ui.py:4645 ModernScrollBar.SetMiddleBarSize
func SetMiddleBarSize(tmp):
	self.SetContentHeight(self.contentHeight)

# ui.py:4648 ModernScrollBar.SetContentHeight
func SetContentHeight(contentHeight):
	contentHeight = max(contentHeight, self.GetHeight() - self.TEMP_SPACE)
	self.contentHeight = contentHeight
	self.__SetMiddleBarSize(float(self.GetHeight() - 2) / float(contentHeight))

# ui.py:4653 ModernScrollBar.SetScrollBarSize
func SetScrollBarSize(height):
	self.pageSize = (height - self.middleBar.GetHeight()) - self.TEMP_SPACE
	self.SetSize(self.GetWidth(), height)
	self.middleBar.SetRestrictMovementArea(1, self.MIDDLE_BAR_UPPER_PLACE, self.middleBar.GetWidth(), height - self.TEMP_SPACE)
	self.middleBar.SetPosition(1, self.MIDDLE_BAR_UPPER_PLACE)
	self.UpdateBarSlot()

# ui.py:4661 ModernScrollBar.UpdateBarSlot
func UpdateBarSlot():
	self.barSlot.SetSize(self.GetWidth(), self.GetHeight())

# ui.py:4664 ModernScrollBar.SetWidth
func SetWidth(width):
	self.SetSize(width, self.GetHeight())
	self.middleBar.SetSize(width - 2, self.middleBar.GetHeight())
	self.SetScrollBarSize(self.GetHeight())

# ui.py:4669 ModernScrollBar.GetPos
func GetPos():
	return self.curPos

# ui.py:4672 ModernScrollBar.SetPos
func SetPos(pos):
	var newPos
	pos = max(0.0, pos)
	pos = min(1.0, pos)
	newPos = float(self.pageSize) * pos
	self.middleBar.SetPosition(self.MIDDLE_BAR_POS, int(newPos) + self.MIDDLE_BAR_UPPER_PLACE)
	self.OnMove()

# ui.py:4680 ModernScrollBar.SetScrollStep
func SetScrollStep(step):
	self.scrollStep = step

# ui.py:4683 ModernScrollBar.GetScrollStep
func GetScrollStep():
	return self.scrollStep

# ui.py:4686 ModernScrollBar.OnUp
func OnUp():
	self.SetPos(self.curPos - self.scrollStep)

# ui.py:4689 ModernScrollBar.OnDown
func OnDown():
	self.SetPos(self.curPos + self.scrollStep)

# ui.py:4692 ModernScrollBar.OnMove
func OnMove():
	var xLocal
	var yLocal
	if self.lockFlag:
		return null
	if (ui._py.eq(0, self.pageSize)):
		return null
	var _t1 = self.middleBar.GetLocalPosition()
	xLocal = _t1[0]
	yLocal = _t1[1]
	self.curPos = float(yLocal - self.MIDDLE_BAR_UPPER_PLACE) / float(self.pageSize)
	self.eventScroll.call()

# ui.py:4704 ModernScrollBar.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var xMouseLocalPosition
	var yMouseLocalPosition
	var pickedPos
	var newPos
	var _t1 = self.GetMouseLocalPosition()
	xMouseLocalPosition = _t1[0]
	yMouseLocalPosition = _t1[1]
	pickedPos = yMouseLocalPosition - (ui._py.div(self.middleBar.GetHeight(), 2))
	newPos = float(pickedPos) / float(self.pageSize)
	self.SetPos(newPos)

# ui.py:4710 ModernScrollBar.LockScroll
func LockScroll():
	self.lockFlag = true

# ui.py:4713 ModernScrollBar.UnlockScroll
func UnlockScroll():
	self.lockFlag = false

# ui.py:4716 ModernScrollBar.OnMouseWheel
func OnMouseWheel(len_):
	var curY
	curY = int(self.GetPos() * float(self.contentHeight)) - len_
	self.SetPos(float(curY) / float(self.contentHeight))
	return true
