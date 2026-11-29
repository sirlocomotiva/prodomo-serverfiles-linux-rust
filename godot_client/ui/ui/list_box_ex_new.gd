# Port of `client/root/ui.py` class `ListBoxExNew` (line 818), defined under `app.ENABLE_SEND_TARGET_INFO`.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var viewItemCount
var basePos
var baseIndex
var maxSteps
var viewSteps
var stepSize
var itemList
var scrollBar

# ui.py:819 ListBoxExNew.Item
class Item extends "res://ui/ui/window.gd":
	var realWidth
	var realHeight
	var removeTop
	var removeBottom
	var TEMPORARY_PLACE
	var isOver
	var parent

	# ui.py:820 Item.__init__
	func _init():
		super()
		self.realWidth = 0
		self.realHeight = 0
		self.removeTop = 0
		self.removeBottom = 0
		self.TEMPORARY_PLACE = 3
		self.isOver = false
		self.SetWindowName("NONAME_ListBoxExNew_Item")

	# ui.py:834 Item.__del__: Window's _notification already runs for every subclass.

	# ui.py:837 Item.SetParent
	func SetParent(parent):
		super.SetParent(parent)
		self.parent = parent

	# ui.py:841 Item.SetSize
	func SetSize(width, height):
		self.realWidth = width
		self.realHeight = height
		super.SetSize(width, height)

	# ui.py:846 Item.SetRemoveTop
	func SetRemoveTop(height):
		self.removeTop = height
		self.RefreshHeight()

	# ui.py:850 Item.SetRemoveBottom
	func SetRemoveBottom(height):
		self.removeBottom = height
		self.RefreshHeight()

	# ui.py:854 Item.SetCurrentHeight
	func SetCurrentHeight(height):
		super.SetSize(self.GetWidth(), height)

	# ui.py:857 Item.GetCurrentHeight
	func GetCurrentHeight():
		return super.GetHeight()

	# ui.py:860 Item.ResetCurrentHeight
	func ResetCurrentHeight():
		self.removeTop = 0
		self.removeBottom = 0
		self.RefreshHeight()

	# ui.py:865 Item.RefreshHeight
	func RefreshHeight():
		self.SetCurrentHeight((self.GetHeight() - self.removeTop) - self.removeBottom)

	# ui.py:868 Item.GetHeight
	func GetHeight():
		return self.realHeight

	# ui.py:871 Item.OnUpdate
	func OnUpdate():
		if self.IsIn():
			self.isOver = true
		else:
			self.isOver = false

	# ui.py:877 Item.OnRender
	func OnRender():
		var xRender
		var yRender
		var widthRender
		var heightRender
		var _t1 = self.GetGlobalPosition()
		xRender = _t1[0]
		yRender = _t1[1]
		yRender -= self.TEMPORARY_PLACE
		widthRender = self.realWidth
		heightRender = self.realHeight + (self.TEMPORARY_PLACE * 2)
		if self.isOver:
			grp.SetColor(ui.HALF_WHITE_COLOR)
			grp.RenderBar(xRender + 2, yRender + 3, widthRender - 3, heightRender - 5)
		super.OnRender()

# ui.py:889 ListBoxExNew.__init__
func _init(stepSize, viewSteps):
	super()
	self.viewItemCount = 10
	self.basePos = 0
	self.baseIndex = 0
	self.maxSteps = 0
	self.viewSteps = viewSteps
	self.stepSize = stepSize
	self.itemList = []
	self.scrollBar = null
	self.SetWindowName("NONAME_ListBoxEx")

# ui.py:904 ListBoxExNew.__del__: Window's _notification already runs for every subclass.

# ui.py:907 ListBoxExNew.IsEmpty
func IsEmpty():
	if (len(self.itemList) == 0):
		return 1
	return 0

# ui.py:912 ListBoxExNew.__CheckBasePos
func __CheckBasePos(pos):
	var start_pos
	var height
	self.viewItemCount = 0
	start_pos = pos
	height = 0
	while (height < self.GetHeight()):
		if (pos >= len(self.itemList)):
			return ui._py.eq(start_pos, 0)
		height += self.itemList[pos].GetHeight()
		pos += 1
		self.viewItemCount += 1
	return ui._py.eq(height, self.GetHeight())

# ui.py:926 ListBoxExNew.SetBasePos
func SetBasePos(basePos, forceRefresh = true):
	var oldItem
	var baseIndex
	var stepCount
	var y
	var newItem
	if (ui._py.eq(forceRefresh, false)) and (ui._py.eq(self.basePos, basePos)):
		return null
	for _i1 in ui._py.slice(self.itemList, self.baseIndex, self.baseIndex + self.viewItemCount):
		oldItem = _i1
		oldItem.ResetCurrentHeight()
		oldItem.Hide()
	self.basePos = basePos
	baseIndex = 0
	while (basePos > 0):
		basePos -= ui._py.div(self.itemList[baseIndex].GetHeight(), self.stepSize)
		if (basePos < 0):
			self.itemList[baseIndex].SetRemoveTop(self.stepSize * abs(basePos))
			break
		baseIndex += 1
	self.baseIndex = baseIndex
	stepCount = 0
	self.viewItemCount = 0
	while (baseIndex < len(self.itemList)):
		stepCount += ui._py.div(self.itemList[baseIndex].GetCurrentHeight(), self.stepSize)
		self.viewItemCount += 1
		if (stepCount > self.viewSteps):
			self.itemList[baseIndex].SetRemoveBottom(self.stepSize * (stepCount - self.viewSteps))
			break
		elif (ui._py.eq(stepCount, self.viewSteps)):
			break
		baseIndex += 1
	y = 0
	for _i2 in ui._py.slice(self.itemList, self.baseIndex, self.baseIndex + self.viewItemCount):
		newItem = _i2
		newItem.SetPosition(0, y)
		newItem.Show()
		y += newItem.GetCurrentHeight()

# ui.py:963 ListBoxExNew.GetItemIndex
func GetItemIndex(argItem):
	return self.itemList.find(argItem)

# ui.py:966 ListBoxExNew.GetSelectedItem
func GetSelectedItem():
	return self.get("selItem")

# ui.py:969 ListBoxExNew.GetSelectedItemIndex
func GetSelectedItemIndex():
	return self.get("selItemIdx")

# ui.py:972 ListBoxExNew.RemoveAllItems
func RemoveAllItems():
	self.itemList = []
	self.maxSteps = 0
	if self.scrollBar:
		self.scrollBar.SetPos(0)

# ui.py:979 ListBoxExNew.RemoveItem
func RemoveItem(delItem):
	self.maxSteps -= ui._py.div(delItem.GetHeight(), self.stepSize)
	self.itemList.erase(delItem)

# ui.py:983 ListBoxExNew.AppendItem
func AppendItem(newItem):
	if (not ui._py.eq(ui._py.mod(newItem.GetHeight(), self.stepSize), 0)):
		# import dbg
		dbg.TraceError("Invalid AppendItem height %d stepSize %d" % [newItem.GetHeight(), self.stepSize])
		return null
	self.maxSteps += ui._py.div(newItem.GetHeight(), self.stepSize)
	newItem.SetParent(self)
	self.itemList.append(newItem)

# ui.py:993 ListBoxExNew.SetScrollBar
func SetScrollBar(scrollBar):
	scrollBar.SetScrollEvent(self.__OnScroll)
	self.scrollBar = scrollBar

# ui.py:997 ListBoxExNew.__OnScroll
func __OnScroll():
	self.SetBasePos(int(self.scrollBar.GetPos() * self.__GetScrollLen()), false)

# ui.py:1000 ListBoxExNew.__GetScrollLen
func __GetScrollLen():
	var scrollLen
	scrollLen = self.maxSteps - self.viewSteps
	if (scrollLen < 0):
		return 0
	return scrollLen

# ui.py:1007 ListBoxExNew.__GetViewItemCount
func __GetViewItemCount():
	return self.viewItemCount

# ui.py:1010 ListBoxExNew.__GetItemCount
func __GetItemCount():
	return len(self.itemList)

# ui.py:1013 ListBoxExNew.GetViewItemCount
func GetViewItemCount():
	return self.viewItemCount

# ui.py:1016 ListBoxExNew.GetItemCount
func GetItemCount():
	return len(self.itemList)
