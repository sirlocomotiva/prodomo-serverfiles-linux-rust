# Port of `client/root/ui.py` class `ScrollBarNew23` (line 6137).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var MIDDLE_BAR_POS = 4 # ui.py:6138
var SCROLLBAR_BUTTON_HEIGHT = 0 # ui.py:6139
var SCROLLBAR_WIDTH = 8 # ui.py:6140
var SCROLLBAR_MIDDLE_HEIGHT = 33 # ui.py:6141
var pageSize
var curPos
var eventScroll
var lockFlag
var scrollStep
var middleBar
var barSlot

# ui.py:6143 ScrollBarNew23.MiddleBar
class MiddleBar extends "res://ui/ui/drag_button.gd":
	var bar

	# ui.py:6144 MiddleBar.__init__
	func _init():
		super()
		self.AddFlag("movable")
		self.AddFlag("animate")

	# ui.py:6149 MiddleBar.MakeImage
	func MakeImage():
		var bar
		bar = ui.ImageBox.new()
		bar.SetParent(self)
		bar.LoadImage("scripts/design/switchbot/scroll_button_2.tga")
		bar.SetPosition(0, 0)
		bar.AddFlag("not_pick")
		bar.Show()
		self.bar = bar

	# ui.py:6159 MiddleBar.SetSize
	func SetSize(height, _unused1 = null):
		height = max(12, height)
		super.SetSize(10, height)
		height -= 4 * 3

# ui.py:6165 ScrollBarNew23.__init__
func _init():
	super()
	self.pageSize = 1
	self.curPos = 0.0
	self.eventScroll = func(...arg: Array): return null
	self.lockFlag = false
	self.scrollStep = 0.2
	self.CreateScrollBar()

# ui.py:6177 ScrollBarNew23.__del__: Window's _notification already runs for every subclass.

# ui.py:6180 ScrollBarNew23.CreateScrollBar
func CreateScrollBar():
	var barSlot
	var middleBar
	barSlot = ui.ImageBox.new()
	barSlot.SetParent(self)
	barSlot.AddFlag("not_pick")
	barSlot.LoadImage("scripts/design/switchbot/scroll_button_2.tga")
	barSlot.Show()
	middleBar = MiddleBar.new()
	middleBar.SetParent(self)
	middleBar.SetMoveEvent(self.OnMove)
	middleBar.Show()
	middleBar.MakeImage()
	middleBar.SetSize(33)
	self.middleBar = middleBar
	self.barSlot = barSlot
	self.SCROLLBAR_MIDDLE_HEIGHT = self.middleBar.GetHeight()

# ui.py:6200 ScrollBarNew23.Destroy
func Destroy():
	self.middleBar = null
	self.eventScroll = func(...arg: Array): return null

# ui.py:6204 ScrollBarNew23.SetScrollEvent
func SetScrollEvent(event):
	self.eventScroll = event

# ui.py:6207 ScrollBarNew23.GetPos
func GetPos():
	return self.curPos

# ui.py:6210 ScrollBarNew23.SetPos
func SetPos(pos):
	var newPos
	pos = max(0.0, pos)
	pos = min(1.0, pos)
	newPos = float(self.pageSize) * pos
	self.middleBar.SetPosition(self.MIDDLE_BAR_POS, int(newPos))
	self.OnMove()

# ui.py:6219 ScrollBarNew23.SetScrollBarSize
func SetScrollBarSize(height):
	self.pageSize = height - self.SCROLLBAR_MIDDLE_HEIGHT
	self.SetSize(self.SCROLLBAR_WIDTH, height)
	self.middleBar.SetRestrictMovementArea(self.MIDDLE_BAR_POS, 0, 8, 293)
	self.middleBar.SetPosition(self.MIDDLE_BAR_POS, 0)
	self.UpdateBarSlot()

# ui.py:6227 ScrollBarNew23.UpdateBarSlot
func UpdateBarSlot():
	self.barSlot.SetPosition(0, self.SCROLLBAR_BUTTON_HEIGHT)

# ui.py:6230 ScrollBarNew23.SetScrollStep
func SetScrollStep(step):
	self.scrollStep = step

# ui.py:6233 ScrollBarNew23.GetScrollStep
func GetScrollStep():
	return self.scrollStep

# ui.py:6236 ScrollBarNew23.OnUp
func OnUp():
	self.SetPos(self.curPos - self.scrollStep)

# ui.py:6239 ScrollBarNew23.OnDown
func OnDown():
	self.SetPos(self.curPos + self.scrollStep)

# ui.py:6242 ScrollBarNew23.OnMove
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
	self.curPos = float(yLocal) / float(self.pageSize)
	self.eventScroll.call()

# ui.py:6255 ScrollBarNew23.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var xMouseLocalPosition
	var yMouseLocalPosition
	var pickedPos
	var newPos
	var _t1 = self.GetMouseLocalPosition()
	xMouseLocalPosition = _t1[0]
	yMouseLocalPosition = _t1[1]
	pickedPos = yMouseLocalPosition - (ui._py.div(self.SCROLLBAR_MIDDLE_HEIGHT, 2))
	newPos = float(pickedPos) / float(self.pageSize)
	self.SetPos(newPos)

# ui.py:6261 ScrollBarNew23.LockScroll
func LockScroll():
	self.lockFlag = true

# ui.py:6264 ScrollBarNew23.UnlockScroll
func UnlockScroll():
	self.lockFlag = false
