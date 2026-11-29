# Port of `client/root/ui.py` class `ListBoxNew` (line 508).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var itemList
var scrollBar
var basePos
var scrollLen
var scrollLenExtra
var isHorizontal

# ui.py:509 ListBoxNew.__del__: Window's _notification already runs for every subclass.

# ui.py:511 ListBoxNew.Destroy
func Destroy():
	var item
	for _i1 in self.itemList:
		item = _i1
		item.Destroy()
	self.itemList = []
	self.scrollBar = null
	self.basePos = 0
	self.scrollLen = 0
	self.scrollLenExtra = 0
	self.isHorizontal = 0

# ui.py:520 ListBoxNew.__init__
func _init(isHorizontal = false):
	super()
	self.itemList = []
	self.Destroy()
	self.isHorizontal = isHorizontal

# ui.py:525 ListBoxNew.RemoveAllItems
func RemoveAllItems():
	var item
	for _i1 in self.itemList:
		item = _i1
		item.Destroy()
	self.itemList = []
	if self.scrollBar:
		self.scrollBar.SetPos(0)
	self.RefreshAll()

# ui.py:532 ListBoxNew.SetExtraScrollLen
func SetExtraScrollLen(extraLen):
	self.scrollLenExtra = extraLen

# ui.py:534 ListBoxNew.GetItems
func GetItems():
	return self.itemList

# ui.py:536 ListBoxNew.AppendItem
func AppendItem(newItem):
	self.itemList.append(newItem)
	self.RefreshAll()

# ui.py:539 ListBoxNew.SetScrollBar
func SetScrollBar(scrollBar):
	scrollBar.SetScrollEvent(self.__OnScroll)
	self.scrollBar = scrollBar

# ui.py:542 ListBoxNew.OnMouseWheel
func OnMouseWheel(nLen):
	if self.scrollBar:
		if self.scrollBar.IsShow():
			if (nLen > 0):
				self.scrollBar.OnUp()
			else:
				self.scrollBar.OnDown()
			return true
	return false

# ui.py:551 ListBoxNew.__OnScroll
func __OnScroll():
	self.SetBasePos(int(self.scrollBar.GetPos() * self.scrollLen))

# ui.py:553 ListBoxNew.RefreshAll
func RefreshAll():
	var windowHeight
	var scrollBar
	var screenSize
	var child
	var scrollLen
	windowHeight = self.GetHeight()
	scrollBar = self.scrollBar
	screenSize = 0
	for _i1 in self.itemList:
		child = _i1
		if ((child.exPos[1] + child.GetHeight()) > screenSize):
			screenSize = child.exPos[1] + child.GetHeight()
	if (screenSize > windowHeight):
		scrollLen = screenSize - windowHeight
		if (not ui._py.eq(scrollLen, 0)):
			scrollLen += self.scrollLenExtra
		self.scrollLen = scrollLen
		scrollBar.SetMiddleBarSize(float(windowHeight - 5) / float(screenSize))
	else:
		scrollBar.SetMiddleBarSize(1.0)

# ui.py:568 ListBoxNew.Render
func Render(basePos):
	var item
	var ex
	var ey
	for _i1 in self.itemList:
		item = _i1
		var _t2 = item.exPos
		ex = _t2[0]
		ey = _t2[1]
		if self.isHorizontal:
			item.SetPosition(ex - basePos, ey)
		else:
			item.SetPosition(ex, ey - basePos)
		item.OnRender()

# ui.py:576 ListBoxNew.SetBasePos
func SetBasePos(basePos):
	if (ui._py.eq(self.basePos, basePos)):
		return null
	self.Render(basePos)
	self.basePos = basePos
