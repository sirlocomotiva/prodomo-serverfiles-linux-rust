# Port of `client/root/uireward.py` class `ScrollBarSpecial` (line 655).
extends "res://ui/ui/window.gd"


static var BASE_COLOR # uireward.py:656
static var CORNERS_AND_LINES_COLOR # uireward.py:657
const BAR_NUMB = 9 # uireward.py:658
const SCROLL_WIDTH = 8 # uireward.py:659


static func _static_init() -> void:
	BASE_COLOR = grp.GenerateColor(0.0, 0.0, 0.0, 1.0)
	CORNERS_AND_LINES_COLOR = grp.GenerateColor(0.3411, 0.3411, 0.3411, 1.0)


# uireward.py:660 ScrollBarSpecial.MiddleBar
class MiddleBar extends ui.DragButton:
	var horizontal_scroll
	var middle

	# uireward.py:662 ScrollBarSpecial.MiddleBar.__init__
	func _init(p_horizontal_scroll):
		super._init()
		self.AddFlag("movable")
		self.horizontal_scroll = p_horizontal_scroll
		self.middle = ui.Bar.new()
		self.middle.SetParent(self)
		self.middle.AddFlag("attach")
		self.middle.AddFlag("not_pick")
		self.middle.SetColor(grp.GenerateColor(0.6470, 0.6470, 0.6470, 1.0))
		self.middle.SetSize(1, 1)
		self.middle.Show()

	# uireward.py:673 ScrollBarSpecial.MiddleBar.SetStaticScale
	func SetStaticScale(size):
		var base_width = self.middle.GetWidth()
		var base_height = self.middle.GetHeight()
		if not self.horizontal_scroll:
			super.SetSize(base_width, size)
			self.middle.SetSize(base_width, size)
		else:
			super.SetSize(size, base_height)
			self.middle.SetSize(size, base_height)

	# uireward.py:681 ScrollBarSpecial.MiddleBar.SetSize
	func SetSize(selfSize, fullSize):
		var base_width = self.middle.GetWidth()
		var base_height = self.middle.GetHeight()
		var ratio = float(int(selfSize)) / float(int(fullSize)) if int(fullSize) != 0 else 1.0
		if not self.horizontal_scroll:
			super.SetSize(base_width, ratio * selfSize)
			self.middle.SetSize(base_width, ratio * selfSize)
		else:
			super.SetSize(ratio * selfSize, base_height)
			self.middle.SetSize(ratio * selfSize, base_height)

	# uireward.py:690 ScrollBarSpecial.MiddleBar.SetStaticSize
	func SetStaticSize(size):
		var s = maxi(2, int(size))
		if not self.horizontal_scroll:
			super.SetSize(s, self.middle.GetHeight())
			self.middle.SetSize(s, self.middle.GetHeight())
		else:
			super.SetSize(self.middle.GetWidth(), s)
			self.middle.SetSize(self.middle.GetWidth(), s)


var horizontal_scroll
var scrollEvent
var scrollSpeed
var sizeScale
var bars
var middleBar


# uireward.py:699 ScrollBarSpecial.__init__
func _init(p_horizontal_scroll = false):
	super._init()
	self.horizontal_scroll = p_horizontal_scroll
	self.scrollEvent = null
	self.scrollSpeed = 50
	self.sizeScale = 1.0
	self.bars = []
	for i in range(BAR_NUMB):
		var br = ui.Bar.new()
		br.SetParent(self)
		br.AddFlag("attach")
		br.AddFlag("not_pick")
		br.SetColor(BASE_COLOR if i == (BAR_NUMB - 1) else CORNERS_AND_LINES_COLOR)
		if not (i % 2 == 0):
			br.SetSize(1, 1)
		br.Show()
		self.bars.append(br)
	self.middleBar = MiddleBar.new(self.horizontal_scroll)
	self.middleBar.SetParent(self)
	self.middleBar.SetMoveEvent(Callable(self, "OnScrollMove"))
	self.middleBar.Show()


# uireward.py:718 ScrollBarSpecial.OnScrollMove
func OnScrollMove():
	if not self.scrollEvent:
		return
	var arg = self.GetPos()
	if self.scrollEvent is Callable:
		if self.scrollEvent.get_argument_count() == 0:
			self.scrollEvent.call()
		else:
			self.scrollEvent.call(arg)

# uireward.py:724 ScrollBarSpecial.SetScrollEvent
func SetScrollEvent(p_func):
	self.scrollEvent = p_func


# uireward.py:726 ScrollBarSpecial.SetScrollSpeed
func SetScrollSpeed(speed):
	self.scrollSpeed = speed


# uireward.py:728 ScrollBarSpecial.OnMouseWheel
func OnMouseWheel(length):
	if not self.IsShow():
		return false
	var step = int((length * 0.01) * self.scrollSpeed)
	if not self.horizontal_scroll:
		var val = minf(maxf(1.0, self.middleBar.GetLocalPosition()[1] - (step * 0.01) * self.scrollSpeed * self.sizeScale), float(self.GetHeight() - self.middleBar.GetHeight() - 1))
		self.middleBar.SetPosition(1, val)
	else:
		var val = minf(maxf(1.0, self.middleBar.GetLocalPosition()[0] - (step * 0.01) * self.scrollSpeed * self.sizeScale), float(self.GetWidth() - self.middleBar.GetWidth() - 1))
		self.middleBar.SetPosition(val, 1)
	self.OnScrollMove()
	return true


# uireward.py:740 ScrollBarSpecial.GetPos
func GetPos():
	if not self.horizontal_scroll:
		var denom = float(self.GetHeight() - 2 - self.middleBar.GetHeight())
		if denom == 0.0:
			return 0.0
		return float(self.middleBar.GetLocalPosition()[1] - 1) / denom
	else:
		var denom = float(self.GetWidth() - 2 - self.middleBar.GetWidth())
		if denom == 0.0:
			return 0.0
		return float(self.middleBar.GetLocalPosition()[0] - 1) / denom


# uireward.py:742 ScrollBarSpecial.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var mousePos = self.GetMouseLocalPosition()
	var xMouseLocalPosition = mousePos[0]
	var yMouseLocalPosition = mousePos[1]
	if not self.horizontal_scroll:
		if xMouseLocalPosition == 0 or xMouseLocalPosition == self.GetWidth():
			return
		var y_pos = yMouseLocalPosition - self.middleBar.GetHeight() / 2
		self.middleBar.SetPosition(1, y_pos)
	else:
		if yMouseLocalPosition == 0 or yMouseLocalPosition == self.GetHeight():
			return
		var x_pos = xMouseLocalPosition - self.middleBar.GetWidth() / 2
		self.middleBar.SetPosition(x_pos, 1)
	self.OnScrollMove()


# uireward.py:755 ScrollBarSpecial.SetSize
func SetSize(w, h):
	var width = maxi(3, int(w))
	var height = maxi(3, int(h))
	super.SetSize(width, height)
	self.bars[0].SetSize(1, height - 2)
	self.bars[0].SetPosition(0, 1)
	self.bars[2].SetSize(width - 2, 1)
	self.bars[2].SetPosition(1, 0)
	self.bars[4].SetSize(1, height - 2)
	self.bars[4].SetPosition(width - 1, 1)
	self.bars[6].SetSize(width - 2, 1)
	self.bars[6].SetPosition(1, height - 1)
	self.bars[8].SetSize(width - 2, height - 2)
	self.bars[8].SetPosition(1, 1)
	self.bars[1].SetPosition(0, 0)
	self.bars[3].SetPosition(width - 1, 0)
	self.bars[5].SetPosition(width - 1, height - 1)
	self.bars[7].SetPosition(0, height - 1)
	if not self.horizontal_scroll:
		self.middleBar.SetStaticSize(width - 2)
		self.middleBar.SetSize(12, self.GetHeight())
	else:
		self.middleBar.SetStaticSize(height - 2)
		self.middleBar.SetSize(12, self.GetWidth())
	self.middleBar.SetRestrictMovementArea(1, 1, width - 2, height - 2)


# uireward.py:779 ScrollBarSpecial.SetScale
func SetScale(selfSize, fullSize):
	self.sizeScale = float(selfSize) / float(fullSize) if float(fullSize) != 0.0 else 1.0
	if self.sizeScale <= 0.0305:
		self.sizeScale = 0.05
	self.middleBar.SetSize(selfSize, fullSize)


# uireward.py:784 ScrollBarSpecial.SetStaticScale
func SetStaticScale(r_size):
	self.middleBar.SetStaticScale(r_size)


# uireward.py:786 ScrollBarSpecial.SetPosScale
func SetPosScale(fScale):
	var pos = (ceil((self.GetHeight() - 2 - self.middleBar.GetHeight()) * fScale) + 1) if not self.horizontal_scroll else (ceil((self.GetWidth() - 2 - self.middleBar.GetWidth()) * fScale) + 1)
	self.SetPos(pos)


# uireward.py:789 ScrollBarSpecial.SetPos
func SetPos(pos):
	if not self.horizontal_scroll:
		self.middleBar.SetPosition(1, pos)
	else:
		self.middleBar.SetPosition(pos, 1)
	self.OnScrollMove()
