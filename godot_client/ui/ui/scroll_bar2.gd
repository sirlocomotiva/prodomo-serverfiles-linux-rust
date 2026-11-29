# Port of `client/root/ui.py` class `ScrollBar2` (line 6664).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var SCROLLBAR_WIDTH = 13 # ui.py:6666
var SCROLLBAR_MIDDLE_HEIGHT = 1 # ui.py:6667
var SCROLLBAR_BUTTON_WIDTH = 17 # ui.py:6668
var SCROLLBAR_BUTTON_HEIGHT = 17 # ui.py:6669
const SCROLL_BTN_XDIST = 2 # ui.py:6670
const SCROLL_BTN_YDIST = 2 # ui.py:6671
var pageSize
var curPos
var eventScroll
var lockFlag
var scrollStep
var topImage
var bottomImage
var middleImage
var middleBar

# ui.py:6673 ScrollBar2.MiddleBar
class MiddleBar extends "res://ui/ui/drag_button.gd":
	var top
	var topScale
	var bottom
	var bottomScale
	var middle

	# ui.py:6674 MiddleBar.__init__
	func _init():
		super()
		self.AddFlag("movable")
		self.SetWindowName("scrollbar_middlebar")

	# ui.py:6680 MiddleBar.MakeImage
	func MakeImage():
		var top
		var topScale
		var bottom
		var bottomScale
		var middle
		top = ui.ImageBox.new()
		top.SetParent(self)
		top.LoadImage("d:/ymir work/battle_pass/scrollbar/scrollbar_middle_top.tga")
		top.AddFlag("not_pick")
		top.Show()
		topScale = ui.ExpandedImageBox.new()
		topScale.SetParent(self)
		topScale.SetPosition(0, top.GetHeight())
		topScale.LoadImage("d:/ymir work/battle_pass/scrollbar/scrollbar_middle_topscale.tga")
		topScale.AddFlag("not_pick")
		topScale.Show()
		bottom = ui.ImageBox.new()
		bottom.SetParent(self)
		bottom.LoadImage("d:/ymir work/battle_pass/scrollbar/scrollbar_middle_bottom.tga")
		bottom.AddFlag("not_pick")
		bottom.Show()
		bottomScale = ui.ExpandedImageBox.new()
		bottomScale.SetParent(self)
		bottomScale.LoadImage("d:/ymir work/battle_pass/scrollbar/scrollbar_middle_bottomscale.tga")
		bottomScale.AddFlag("not_pick")
		bottomScale.Show()
		middle = ui.ExpandedImageBox.new()
		middle.SetParent(self)
		middle.LoadImage("d:/ymir work/battle_pass/scrollbar/scrollbar_middle_middle.tga")
		middle.AddFlag("not_pick")
		middle.Show()
		self.top = top
		self.topScale = topScale
		self.bottom = bottom
		self.bottomScale = bottomScale
		self.middle = middle

	# ui.py:6716 MiddleBar.SetSize
	func SetSize(height, _unused1 = null):
		var minHeight
		var scale
		var extraScale
		minHeight = (self.top.GetHeight() + self.bottom.GetHeight()) + self.middle.GetHeight()
		height = max(minHeight, height)
		super.SetSize(10, height)
		scale = UiUtil.div(height - minHeight, 2)
		extraScale = 0
		if (UiUtil.eq(UiUtil.mod(height - minHeight, 2), 1)):
			extraScale = 1
		self.topScale.SetRenderingRect(0, 0, 0, scale - 1)
		self.middle.SetPosition(0, self.top.GetHeight() + scale)
		self.bottomScale.SetPosition(0, self.middle.GetBottom())
		self.bottomScale.SetRenderingRect(0, 0, 0, (scale - 1) + extraScale)
		self.bottom.SetPosition(0, height - self.bottom.GetHeight())

# ui.py:6732 ScrollBar2.__init__
func _init():
	super()
	self.pageSize = 1
	self.curPos = 0.0
	self.eventScroll = null
	self.eventArgs = null
	self.lockFlag = false
	self.CreateScrollBar()
	self.SetScrollBarSize(0)
	self.scrollStep = 0.2
	self.SetWindowName("NONAME_ScrollBar")

# ui.py:6747 ScrollBar2.__del__: Window's _notification already runs for every subclass.

# ui.py:6750 ScrollBar2.CreateScrollBar
func CreateScrollBar():
	var topImage
	var bottomImage
	var middleImage
	var middleBar
	topImage = ui.ImageBox.new()
	topImage.SetParent(self)
	topImage.AddFlag("not_pick")
	topImage.LoadImage("d:/ymir work/battle_pass/scrollbar/scrollbar_top.tga")
	topImage.Show()
	bottomImage = ui.ImageBox.new()
	bottomImage.SetParent(self)
	bottomImage.AddFlag("not_pick")
	bottomImage.LoadImage("d:/ymir work/battle_pass/scrollbar/scrollbar_bottom.tga")
	bottomImage.Show()
	middleImage = ui.ExpandedImageBox.new()
	middleImage.SetParent(self)
	middleImage.AddFlag("not_pick")
	middleImage.SetPosition(0, topImage.GetHeight())
	middleImage.LoadImage("d:/ymir work/battle_pass/scrollbar/scrollbar_middle.tga")
	middleImage.Show()
	self.topImage = topImage
	self.bottomImage = bottomImage
	self.middleImage = middleImage
	middleBar = MiddleBar.new()
	middleBar.SetParent(self)
	middleBar.SetMoveEvent(self.OnMove)
	middleBar.Show()
	middleBar.MakeImage()
	middleBar.SetSize(0)
	self.middleBar = middleBar

# ui.py:6779 ScrollBar2.Destroy
func Destroy():
	self.eventScroll = null
	self.eventArgs = null

# ui.py:6783 ScrollBar2.SetScrollEvent
func SetScrollEvent(event, ...args: Array):
	self.eventScroll = event
	self.eventArgs = args

# ui.py:6787 ScrollBar2.SetMiddleBarSize
func SetMiddleBarSize(pageScale):
	var realHeight
	self.middleBar.SetSize(int(pageScale * float(self.GetHeight() - (self.SCROLL_BTN_YDIST * 2))))
	realHeight = (self.GetHeight() - (self.SCROLL_BTN_YDIST * 2)) - self.middleBar.GetHeight()
	self.pageSize = realHeight

# ui.py:6792 ScrollBar2.SetScrollBarSize
func SetScrollBarSize(height):
	var middleImageScale
	self.SetSize(self.SCROLLBAR_WIDTH, height)
	self.pageSize = (height - (self.SCROLL_BTN_YDIST * 2)) - self.middleBar.GetHeight()
	middleImageScale = float((height - (self.SCROLL_BTN_YDIST * 2)) - self.middleImage.GetHeight()) / float(self.middleImage.GetHeight())
	self.middleImage.SetRenderingRect(0, 0, 0, middleImageScale)
	self.bottomImage.SetPosition(0, height - self.bottomImage.GetHeight())
	self.middleBar.SetRestrictMovementArea(self.SCROLL_BTN_XDIST, self.SCROLL_BTN_YDIST, self.middleBar.GetWidth(), height - (self.SCROLL_BTN_YDIST * 2))
	self.middleBar.SetPosition(self.SCROLL_BTN_XDIST, self.SCROLL_BTN_YDIST)

# ui.py:6805 ScrollBar2.SetScrollStep
func SetScrollStep(step):
	self.scrollStep = step

# ui.py:6808 ScrollBar2.GetScrollStep
func GetScrollStep():
	return self.scrollStep

# ui.py:6811 ScrollBar2.GetPos
func GetPos():
	return self.curPos

# ui.py:6814 ScrollBar2.OnUp
func OnUp():
	self.SetPos(self.curPos - self.scrollStep)

# ui.py:6817 ScrollBar2.OnDown
func OnDown():
	self.SetPos(self.curPos + self.scrollStep)

# ui.py:6820 ScrollBar2.SetPos
func SetPos(pos, moveEvent = true):
	var newPos
	pos = max(0.0, pos)
	pos = min(1.0, pos)
	newPos = float(self.pageSize) * pos
	self.middleBar.SetPosition(self.SCROLL_BTN_XDIST, int(newPos) + self.SCROLL_BTN_YDIST)
	if (UiUtil.eq(moveEvent, true)):
		self.OnMove()

# ui.py:6829 ScrollBar2.OnMove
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
	self.curPos = float(yLocal - self.SCROLL_BTN_YDIST) / float(self.pageSize)
	if self.eventScroll:
		self.eventScroll.callv(self.eventArgs)

# ui.py:6843 ScrollBar2.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var xMouseLocalPosition
	var yMouseLocalPosition
	var newPos
	var _t1 = self.GetMouseLocalPosition()
	xMouseLocalPosition = _t1[0]
	yMouseLocalPosition = _t1[1]
	newPos = float(yMouseLocalPosition) / float(self.GetHeight())
	self.SetPos(newPos)

# ui.py:6848 ScrollBar2.LockScroll
func LockScroll():
	self.lockFlag = true

# ui.py:6851 ScrollBar2.UnlockScroll
func UnlockScroll():
	self.lockFlag = false
