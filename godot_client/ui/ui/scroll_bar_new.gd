# Port of `client/root/ui.py` class `ScrollBarNew` (line 6268).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var SCROLLBAR_WIDTH = 13 # ui.py:6270
var SCROLLBAR_MIDDLE_HEIGHT = 1 # ui.py:6271
var SCROLLBAR_BUTTON_WIDTH = 17 # ui.py:6272
var SCROLLBAR_BUTTON_HEIGHT = 17 # ui.py:6273
const SCROLL_BTN_XDIST = 2 # ui.py:6274
const SCROLL_BTN_YDIST = 2 # ui.py:6275
var MIDDLE_BAR_POS = 4 # ui.py:6276
var pageSize
var curPos
var eventScroll
var lockFlag
var scrollStep
var topImage
var bottomImage
var middleImage
var middleBar

# ui.py:6278 ScrollBarNew.MiddleBar
class MiddleBar extends "res://ui/ui/drag_button.gd":
	var top
	var topScale
	var bottom
	var bottomScale
	var middle

	# ui.py:6279 MiddleBar.__init__
	func _init():
		super()
		self.AddFlag("movable")
		self.SetWindowName("scrollbar_middlebar")

	# ui.py:6285 MiddleBar.MakeImage
	func MakeImage():
		var top
		var topScale
		var bottom
		var bottomScale
		var middle
		top = ui.ExpandedImageBox.new()
		top.SetParent(self)
		top.LoadImage("scripts/design/cream/searchshop/scrollbar.tga")
		top.AddFlag("not_pick")
		top.Show()
		topScale = ui.ExpandedImageBox.new()
		topScale.SetParent(self)
		topScale.SetPosition(0, top.GetHeight())
		topScale.LoadImage("scripts/design/cream/searchshop/scroll_top.tga")
		topScale.AddFlag("not_pick")
		topScale.Show()
		bottom = ui.ExpandedImageBox.new()
		bottom.SetParent(self)
		bottom.LoadImage("scripts/design/cream/searchshop/scrollbar.tga")
		bottom.AddFlag("not_pick")
		bottom.Show()
		bottomScale = ui.ExpandedImageBox.new()
		bottomScale.SetParent(self)
		bottomScale.LoadImage("scripts/design/cream/searchshop/scroll_bottom.tga")
		bottomScale.AddFlag("not_pick")
		bottomScale.Show()
		middle = ui.ExpandedImageBox.new()
		middle.SetParent(self)
		middle.LoadImage("scripts/design/cream/searchshop/scrollbar.tga")
		middle.AddFlag("not_pick")
		middle.Show()
		self.top = top
		self.topScale = topScale
		self.bottom = bottom
		self.bottomScale = bottomScale
		self.middle = middle

	# ui.py:6321 MiddleBar.Resize
	func Resize(height):
		height = max(12, height)
		super.SetSize(10, height)
		self.bottom.SetPosition(0, height - 4)
		height -= 4 * 3
		self.middle.SetRenderingRect(0, 0, 0, float(height) / 4.0)

	# ui.py:6329 MiddleBar.SetSize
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

# ui.py:6345 ScrollBarNew.__init__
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

# ui.py:6360 ScrollBarNew.__del__: Window's _notification already runs for every subclass.

# ui.py:6363 ScrollBarNew.CreateScrollBar
func CreateScrollBar():
	var topImage
	var middleImage
	var bottomImage
	var middleBar
	topImage = ui.ExpandedImageBox.new()
	topImage.SetParent(self)
	topImage.AddFlag("not_pick")
	topImage.LoadImage("scripts/design/cream/searchshop/scroll_top.tga")
	topImage.Show()
	middleImage = ui.ExpandedImageBox.new()
	middleImage.SetParent(self)
	middleImage.AddFlag("not_pick")
	middleImage.SetPosition(0, topImage.GetHeight())
	middleImage.LoadImage("scripts/design/cream/searchshop/scroll_center.tga")
	middleImage.Show()
	bottomImage = ui.ExpandedImageBox.new()
	bottomImage.SetParent(self)
	bottomImage.AddFlag("not_pick")
	bottomImage.LoadImage("scripts/design/cream/searchshop/scroll_bottom.tga")
	bottomImage.Show()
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

# ui.py:6395 ScrollBarNew.Destroy
func Destroy():
	self.eventScroll = null
	self.eventArgs = null

# ui.py:6399 ScrollBarNew.SetScrollEvent
func SetScrollEvent(event, ...args: Array):
	self.eventScroll = event
	self.eventArgs = args

# ui.py:6403 ScrollBarNew.SetMiddleBarSize
func SetMiddleBarSize(pageScale):
	var realHeight
	self.middleBar.Resize(int(pageScale * float(self.GetHeight() - (self.SCROLL_BTN_YDIST * 2))))
	realHeight = (self.GetHeight() - (self.SCROLL_BTN_YDIST * 2)) - self.middleBar.GetHeight()
	self.pageSize = realHeight

# ui.py:6408 ScrollBarNew.SetScrollBarSize
func SetScrollBarSize(height):
	var middleImageScale
	self.SetSize(self.SCROLLBAR_WIDTH, height)
	self.pageSize = (height - (self.SCROLL_BTN_YDIST * 2)) - self.middleBar.GetHeight()
	middleImageScale = float(((height - 3) - (self.SCROLL_BTN_YDIST * 2)) - self.middleImage.GetHeight()) / float(self.middleImage.GetHeight())
	self.middleImage.SetRenderingRect(0, 0, 0, middleImageScale)
	self.bottomImage.SetPosition(0, height - 6)
	self.middleBar.SetRestrictMovementArea(self.SCROLL_BTN_XDIST, self.SCROLL_BTN_YDIST, self.middleBar.GetWidth(), height - (self.SCROLL_BTN_YDIST * 2))
	self.middleBar.SetPosition(self.SCROLL_BTN_XDIST, self.SCROLL_BTN_YDIST)

# ui.py:6421 ScrollBarNew.SetScrollStep
func SetScrollStep(step):
	self.scrollStep = step

# ui.py:6424 ScrollBarNew.GetScrollStep
func GetScrollStep():
	return self.scrollStep

# ui.py:6427 ScrollBarNew.GetPos
func GetPos():
	return self.curPos

# ui.py:6430 ScrollBarNew.OnUp
func OnUp():
	self.SetPos(self.curPos - self.scrollStep)

# ui.py:6433 ScrollBarNew.OnDown
func OnDown():
	self.SetPos(self.curPos + self.scrollStep)

# ui.py:6436 ScrollBarNew.SetPos
func SetPos(pos, moveEvent = true):
	var newPos
	pos = max(0.0, pos)
	pos = min(1.0, pos)
	newPos = float(self.pageSize) * pos
	self.middleBar.SetPosition(self.SCROLL_BTN_XDIST, int(newPos) + self.SCROLL_BTN_YDIST)
	if (UiUtil.eq(moveEvent, true)):
		self.OnMove()

# ui.py:6445 ScrollBarNew.OnMove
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

# ui.py:6459 ScrollBarNew.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var xMouseLocalPosition
	var yMouseLocalPosition
	var newPos
	var _t1 = self.GetMouseLocalPosition()
	xMouseLocalPosition = _t1[0]
	yMouseLocalPosition = _t1[1]
	newPos = float(yMouseLocalPosition) / float(self.GetHeight())
	self.SetPos(newPos)

# ui.py:6464 ScrollBarNew.LockScroll
func LockScroll():
	self.lockFlag = true

# ui.py:6467 ScrollBarNew.UnlockScroll
func UnlockScroll():
	self.lockFlag = false
