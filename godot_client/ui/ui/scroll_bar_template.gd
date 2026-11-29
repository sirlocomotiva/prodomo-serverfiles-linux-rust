# Port of `client/root/ui.py` class `ScrollBarTemplate` (line 5871).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var MIDDLE_BAR_POS = 5 # ui.py:5873
var MIDDLE_BAR_UPPER_PLACE = 2 # ui.py:5874
var MIDDLE_BAR_DOWNER_PLACE = 2 # ui.py:5875
var TEMP_SPACE = MIDDLE_BAR_UPPER_PLACE + MIDDLE_BAR_DOWNER_PLACE # ui.py:5876
var pageSize
var curPos
var eventScroll
var lockFlag
var SCROLLBAR_WIDTH
var SCROLLBAR_BUTTON_WIDTH
var SCROLLBAR_BUTTON_HEIGHT
var SCROLLBAR_MIDDLE_HEIGHT
var scrollStep
var upButton
var downButton
var middleBar
var barImage
var barTopImage
var barCenterImage
var barBottomImage

# ui.py:5878 ScrollBarTemplate.MiddleBar
class MiddleBar extends "res://ui/ui/drag_button.gd":
	var middle

	# ui.py:5879 MiddleBar.__init__
	func _init():
		self.middle = null
		super()
		self.AddFlag("movable")

	# ui.py:5884 MiddleBar.MakeImage
	func MakeImage(img):
		var middle
		middle = ui.ExpandedImageBox.new()
		middle.SetParent(self)
		middle.LoadImage(img)
		middle.SetPosition(0, 0)
		middle.AddFlag("not_pick")
		middle.Show()
		self.middle = middle
		self.SetSize(self.GetHeight())

	# ui.py:5894 MiddleBar.SetSize
	func SetSize(height, _unused1 = null):
		var val
		height = max(12, height)
		if self.middle:
			super.SetSize(self.middle.GetWidth(), height)
			val = 0
			if (not ui._py.eq(self.middle.GetHeight(), 0)):
				val = float(height) / self.middle.GetHeight()
			self.middle.SetRenderingRect(0, 0, 0, (-1.0) + val)
		else:
			super.SetSize(self.GetWidth(), height)

# ui.py:5905 ScrollBarTemplate.__init__
func _init():
	super()
	self.pageSize = 1
	self.curPos = 0.0
	self.eventScroll = null
	self.eventArgs = null
	self.lockFlag = false
	self.SCROLLBAR_WIDTH = 0
	self.SCROLLBAR_BUTTON_WIDTH = 0
	self.SCROLLBAR_BUTTON_HEIGHT = 0
	self.SCROLLBAR_MIDDLE_HEIGHT = 0
	self.CreateScrollBar()
	self.scrollStep = 0.2

# ui.py:5923 ScrollBarTemplate.SetUpButton
func SetUpButton(upVisual, overVisual, downVisual):
	self.upButton.SetUpVisual(upVisual)
	self.upButton.SetOverVisual(overVisual)
	self.upButton.SetDownVisual(downVisual)
	self.upButton.Show()
	self.SCROLLBAR_BUTTON_WIDTH = self.upButton.GetWidth()
	self.SCROLLBAR_BUTTON_HEIGHT = self.upButton.GetHeight() + 3

# ui.py:5931 ScrollBarTemplate.SetDownButton
func SetDownButton(upVisual, overVisual, downVisual):
	self.downButton.SetUpVisual(upVisual)
	self.downButton.SetOverVisual(overVisual)
	self.downButton.SetDownVisual(downVisual)
	self.downButton.Show()

# ui.py:5937 ScrollBarTemplate.SetMiddleImage
func SetMiddleImage(img):
	self.middleBar.MakeImage(img)
	self.SCROLLBAR_MIDDLE_HEIGHT = self.middleBar.GetHeight()
	self.MIDDLE_BAR_POS = ui._py.div(self.SCROLLBAR_WIDTH - self.middleBar.GetWidth(), 2)

# ui.py:5942 ScrollBarTemplate.SetBarPartImages
func SetBarPartImages(topImg, centerImg, bottomImg):
	self.barTopImage.LoadImage(topImg)
	self.barTopImage.Show()
	self.barCenterImage.LoadImage(centerImg)
	self.barCenterImage.SetPosition(0, self.barTopImage.GetHeight())
	self.barCenterImage.Show()
	self.barBottomImage.LoadImage(bottomImg)
	self.barBottomImage.Show()
	self.SCROLLBAR_WIDTH = max(self.barTopImage.GetWidth(), self.SCROLLBAR_WIDTH)
	self.MIDDLE_BAR_POS = ui._py.div(self.SCROLLBAR_WIDTH - self.middleBar.GetWidth(), 2)

# ui.py:5953 ScrollBarTemplate.SetBarImage
func SetBarImage(img):
	self.barImage.LoadImage(img)
	self.barImage.Show()
	self.SCROLLBAR_WIDTH = max(self.barImage.GetWidth(), self.SCROLLBAR_WIDTH)
	self.MIDDLE_BAR_POS = ui._py.div(self.SCROLLBAR_WIDTH - self.middleBar.GetWidth(), 2)

# ui.py:5959 ScrollBarTemplate.CreateScrollBar
func CreateScrollBar():
	var barImage
	var barTopImage
	var barCenterImage
	var barBottomImage
	var middleBar
	var upButton
	var downButton
	barImage = ui.ExpandedImageBox.new()
	barImage.SetParent(self)
	barImage.AddFlag("not_pick")
	barImage.Hide()
	barTopImage = ui.ImageBox.new()
	barTopImage.SetParent(self)
	barTopImage.AddFlag("not_pick")
	barTopImage.Hide()
	barCenterImage = ui.ExpandedImageBox.new()
	barCenterImage.SetParent(self)
	barCenterImage.AddFlag("not_pick")
	barCenterImage.Hide()
	barBottomImage = ui.ImageBox.new()
	barBottomImage.SetParent(self)
	barBottomImage.AddFlag("not_pick")
	barBottomImage.Hide()
	middleBar = MiddleBar.new()
	middleBar.SetParent(self)
	middleBar.SetMoveEvent(self.OnMove)
	middleBar.Show()
	middleBar.SetSize(12)
	upButton = ui.Button_.new()
	upButton.SetParent(self)
	upButton.SetEvent(self.OnUp)
	upButton.SetWindowHorizontalAlignCenter()
	upButton.Hide()
	downButton = ui.Button_.new()
	downButton.SetParent(self)
	downButton.SetEvent(self.OnDown)
	downButton.SetWindowHorizontalAlignCenter()
	downButton.Hide()
	self.upButton = upButton
	self.downButton = downButton
	self.middleBar = middleBar
	self.barImage = barImage
	self.barTopImage = barTopImage
	self.barCenterImage = barCenterImage
	self.barBottomImage = barBottomImage

# ui.py:6006 ScrollBarTemplate.Destroy
func Destroy():
	self.middleBar = null
	self.upButton = null
	self.downButton = null
	self.barImage = null
	self.barTopImage = null
	self.barCenterImage = null
	self.barBottomImage = null
	self.eventScroll = null
	self.eventArgs = null

# ui.py:6017 ScrollBarTemplate.SetScrollEvent
func SetScrollEvent(event, ...args: Array):
	self.eventScroll = event
	self.eventArgs = args

# ui.py:6028 ScrollBarTemplate.SetMiddleBarSize
func SetMiddleBarSize(pageScale):
	var realHeight
	realHeight = self.GetHeight() - (self.SCROLLBAR_BUTTON_HEIGHT * 2)
	self.SCROLLBAR_MIDDLE_HEIGHT = max(12, int(pageScale * float(realHeight)))
	self.middleBar.SetSize(self.SCROLLBAR_MIDDLE_HEIGHT)
	self.pageSize = ((self.GetHeight() - (self.SCROLLBAR_BUTTON_HEIGHT * 2)) - self.SCROLLBAR_MIDDLE_HEIGHT) - self.TEMP_SPACE

# ui.py:6034 ScrollBarTemplate.SetScrollBarSize
func SetScrollBarSize(height):
	self.pageSize = ((height - (self.SCROLLBAR_BUTTON_HEIGHT * 2)) - self.SCROLLBAR_MIDDLE_HEIGHT) - self.TEMP_SPACE
	self.SetSize(self.SCROLLBAR_WIDTH, height)
	self.upButton.SetPosition(0, 3)
	self.downButton.SetPosition(0, height - self.SCROLLBAR_BUTTON_HEIGHT)
	self.middleBar.SetRestrictMovementArea(self.MIDDLE_BAR_POS, self.SCROLLBAR_BUTTON_HEIGHT + self.MIDDLE_BAR_UPPER_PLACE, self.middleBar.GetWidth(), (height - (self.SCROLLBAR_BUTTON_HEIGHT * 2)) - self.TEMP_SPACE)
	self.middleBar.SetPosition(self.MIDDLE_BAR_POS, 0)
	self.UpdateBarImage()
	self.upButton.UpdateRect()
	self.downButton.UpdateRect()

# ui.py:6046 ScrollBarTemplate.SetScrollStep
func SetScrollStep(step):
	self.scrollStep = step

# ui.py:6049 ScrollBarTemplate.GetScrollStep
func GetScrollStep():
	return self.scrollStep

# ui.py:6052 ScrollBarTemplate.UpdateBarImage
func UpdateBarImage():
	var val
	var centerHeight
	if self.barImage.IsShow():
		val = 0
		if (not ui._py.eq(self.barImage.GetHeight(), 0)):
			val = self.GetHeight() / float(self.barImage.GetHeight())
		self.barImage.SetRenderingRect(0.0, 0.0, 0.0, (-1.0) + val)
	if self.barCenterImage.IsShow():
		centerHeight = self.GetHeight() - (self.barTopImage.GetHeight() + self.barBottomImage.GetHeight())
		val = 0
		if (not ui._py.eq(self.barCenterImage.GetHeight(), 0)):
			val = centerHeight / float(self.barCenterImage.GetHeight())
		self.barCenterImage.SetRenderingRect(0.0, 0.0, 0.0, (-1.0) + val)
	if self.barBottomImage.IsShow():
		self.barBottomImage.SetPosition(0, self.GetHeight() - self.barBottomImage.GetHeight())

# ui.py:6074 ScrollBarTemplate.GetPos
func GetPos():
	return self.curPos

# ui.py:6077 ScrollBarTemplate.SetPos
func SetPos(pos):
	var newPos
	pos = max(0.0, pos)
	pos = min(1.0, pos)
	newPos = float(self.pageSize) * pos
	self.middleBar.SetPosition(self.MIDDLE_BAR_POS, (int(newPos) + self.SCROLLBAR_BUTTON_HEIGHT) + self.MIDDLE_BAR_UPPER_PLACE)
	self.OnMove()

# ui.py:6086 ScrollBarTemplate.OnUp
func OnUp():
	self.SetPos(self.curPos - self.scrollStep)

# ui.py:6089 ScrollBarTemplate.OnDown
func OnDown():
	self.SetPos(self.curPos + self.scrollStep)

# ui.py:6092 ScrollBarTemplate.OnMove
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
	self.curPos = float((yLocal - self.SCROLLBAR_BUTTON_HEIGHT) - self.MIDDLE_BAR_UPPER_PLACE) / float(self.pageSize)
	if self.eventScroll:
		self.eventScroll.callv(self.eventArgs)

# ui.py:6107 ScrollBarTemplate.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var xMouseLocalPosition
	var yMouseLocalPosition
	var pickedPos
	var newPos
	var _t1 = self.GetMouseLocalPosition()
	xMouseLocalPosition = _t1[0]
	yMouseLocalPosition = _t1[1]
	pickedPos = (yMouseLocalPosition - self.SCROLLBAR_BUTTON_HEIGHT) - (ui._py.div(self.SCROLLBAR_MIDDLE_HEIGHT, 2))
	newPos = float(pickedPos) / float(self.pageSize)
	self.SetPos(newPos)

# ui.py:6115 ScrollBarTemplate.LockScroll
func LockScroll():
	self.lockFlag = true

# ui.py:6118 ScrollBarTemplate.UnlockScroll
func UnlockScroll():
	self.lockFlag = false

# ui.py:6122 ScrollBarTemplate.OnWheelMove
func OnWheelMove(iLen):
	var pos
	pos = self.GetPos()
	iLen = (float(abs(iLen) - 100) / 100.0) * (ui._py.div(iLen, abs(iLen)))
	iLen *= -1
	pos += iLen
	self.SetPos(pos)
	return true
