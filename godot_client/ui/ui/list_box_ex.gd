# Port of `client/root/ui.py` class `ListBoxEx` (line 583).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var viewItemCount
var basePos
var itemHeight
var itemStep
var selItem
var itemList
var onSelectItemEvent
var scrollBar
var itemWidth

# ui.py:584 ListBoxEx.Item
class Item extends "res://ui/ui/window.gd":
	var parent

	# ui.py:585 Item.__init__
	func _init():
		super()

	# ui.py:588 Item.__del__: Window's _notification already runs for every subclass.

	# ui.py:591 Item.SetParent
	func SetParent(parent):
		super.SetParent(parent)
		self.parent = parent

	# ui.py:595 Item.OnMouseLeftButtonDown
	func OnMouseLeftButtonDown():
		self.parent.SelectItem(self)

	# ui.py:598 Item.OnRender
	func OnRender():
		if (UiUtil.eq(self.parent.GetSelectedItem(), self)):
			self.OnSelectedRender()

	# ui.py:602 Item.OnSelectedRender
	func OnSelectedRender():
		var x
		var y
		var _t1 = self.GetGlobalPosition()
		x = _t1[0]
		y = _t1[1]
		grp.SetColor(grp.GenerateColor(0.0, 0.0, 0.7, 0.7))
		grp.RenderBar(x, y, self.GetWidth(), self.GetHeight())

# ui.py:607 ListBoxEx.__init__
func _init():
	super()
	self.viewItemCount = 10
	self.basePos = 0
	self.itemHeight = 16
	self.itemStep = 20
	self.selItem = 0
	self.itemList = []
	self.onSelectItemEvent = func(...arg: Array): return null
	if localeInfo.IsARABIC():
		self.itemWidth = 130
	else:
		self.itemWidth = 100
	self.scrollBar = null
	self.__UpdateSize()

# ui.py:626 ListBoxEx.__del__: Window's _notification already runs for every subclass.

# ui.py:629 ListBoxEx.__UpdateSize
func __UpdateSize():
	var height
	height = self.itemStep * self.__GetViewItemCount()
	self.SetSize(self.itemWidth, height)

# ui.py:634 ListBoxEx.IsEmpty
func IsEmpty():
	if (len(self.itemList) == 0):
		return 1
	return 0

# ui.py:639 ListBoxEx.SetItemStep
func SetItemStep(itemStep):
	self.itemStep = itemStep
	self.__UpdateSize()

# ui.py:643 ListBoxEx.SetItemSize
func SetItemSize(itemWidth, itemHeight):
	self.itemWidth = itemWidth
	self.itemHeight = itemHeight
	self.__UpdateSize()

# ui.py:648 ListBoxEx.SetViewItemCount
func SetViewItemCount(viewItemCount):
	self.viewItemCount = viewItemCount

# ui.py:651 ListBoxEx.SetSelectEvent
func SetSelectEvent(event):
	self.onSelectItemEvent = event

# ui.py:654 ListBoxEx.SetBasePos
func SetBasePos(basePos):
	var oldItem
	var pos
	var newItem
	var x
	var y
	for _i1 in UiUtil.slice(self.itemList, self.basePos, self.basePos + self.viewItemCount):
		oldItem = _i1
		oldItem.Hide()
	self.basePos = basePos
	pos = basePos
	for _i2 in UiUtil.slice(self.itemList, self.basePos, self.basePos + self.viewItemCount):
		newItem = _i2
		var _t3 = self.GetItemViewCoord(pos, newItem.GetWidth())
		x = _t3[0]
		y = _t3[1]
		newItem.SetPosition(x, y)
		newItem.Show()
		pos += 1

# ui.py:667 ListBoxEx.GetItemIndex
func GetItemIndex(argItem):
	return self.itemList.find(argItem)

# ui.py:670 ListBoxEx.GetSelectedItem
func GetSelectedItem():
	return self.selItem

# ui.py:673 ListBoxEx.SelectIndex
func SelectIndex(index):
	if (index >= len(self.itemList)) or (index < 0):
		self.selItem = null
		return null
	# try/except: an index outside the list leaves selItem as it was.
	if index >= -len(self.itemList) and index < len(self.itemList):
		self.selItem = self.itemList[index]

# ui.py:684 ListBoxEx.SelectItem
func SelectItem(selItem):
	self.selItem = selItem
	self.onSelectItemEvent.call(selItem)

# ui.py:688 ListBoxEx.RemoveAllItems
func RemoveAllItems():
	self.selItem = null
	self.itemList = []
	if self.scrollBar:
		self.scrollBar.SetPos(0)

# ui.py:696 ListBoxEx.GetItems (app.ENABLE_SWITCHBOT)
func GetItems():
	return self.itemList

# ui.py:699 ListBoxEx.RemoveItem
func RemoveItem(delItem):
	if (UiUtil.eq(delItem, self.selItem)):
		self.selItem = null
	self.itemList.erase(delItem)

# ui.py:705 ListBoxEx.AppendItem
func AppendItem(newItem, isButton = false):
	var pos
	var x
	var y
	newItem.SetParent(self)
	newItem.SetSize(self.itemWidth, self.itemHeight)
	pos = len(self.itemList)
	if self.__IsInViewRange(pos):
		var _t1 = self.GetItemViewCoord(pos, newItem.GetWidth())
		x = _t1[0]
		y = _t1[1]
		newItem.SetPosition(x, y)
		newItem.Show()
	else:
		newItem.Hide()
	if isButton:
		newItem.SAFE_SetEvent(self.SelectItem, newItem)
	self.itemList.append(newItem)

# ui.py:722 ListBoxEx.AppendItemWithIndex
func AppendItemWithIndex(index, newItem):
	var pos
	var x
	var y
	newItem.SetParent(self)
	newItem.SetSize(self.itemWidth, self.itemHeight)
	pos = len(self.itemList)
	if self.__IsInViewRange(pos):
		var _t1 = self.GetItemViewCoord(pos, newItem.GetWidth())
		x = _t1[0]
		y = _t1[1]
		newItem.SetPosition(x, y)
		newItem.Show()
	else:
		newItem.Hide()
	self.itemList.insert(index, newItem)

# ui.py:737 ListBoxEx.SetScrollBar
func SetScrollBar(scrollBar):
	scrollBar.SetScrollEvent(self.__OnScroll)
	self.scrollBar = scrollBar

# ui.py:741 ListBoxEx.OnMouseWheel
func OnMouseWheel(nLen):
	if self.scrollBar:
		if self.scrollBar.IsShow():
			if (nLen > 0):
				self.scrollBar.OnUp()
			else:
				self.scrollBar.OnDown()
			return true
	return false

# ui.py:751 ListBoxEx.__OnScroll
func __OnScroll():
	self.SetBasePos(int(self.scrollBar.GetPos() * self.__GetScrollLen()))

# ui.py:754 ListBoxEx.__GetScrollLen
func __GetScrollLen():
	var scrollLen
	scrollLen = self.__GetItemCount() - self.__GetViewItemCount()
	if (scrollLen < 0):
		return 0
	return scrollLen

# ui.py:761 ListBoxEx.__GetViewItemCount
func __GetViewItemCount():
	return self.viewItemCount

# ui.py:764 ListBoxEx.__GetItemCount
func __GetItemCount():
	return len(self.itemList)

# ui.py:1016 ListBoxEx.GetItemCount
func GetItemCount():
	return len(self.itemList)

# ui.py:767 ListBoxEx.GetItemViewCoord
func GetItemViewCoord(pos, itemWidth):
	if localeInfo.IsARABIC():
		return [(self.GetWidth() - itemWidth) - 10, (pos - self.basePos) * self.itemStep]
	else:
		return [0, (pos - self.basePos) * self.itemStep]

# ui.py:773 ListBoxEx.__IsInViewRange
func __IsInViewRange(pos):
	if (pos < self.basePos):
		return 0
	if (pos >= (self.basePos + self.viewItemCount)):
		return 0
	return 1
