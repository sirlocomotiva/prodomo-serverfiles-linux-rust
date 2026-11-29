# Port of `client/root/ui.py` class `DynamicListBox` (line 7753), defined under `app.ENABLE_PREMIUM_PRIVATE_SHOP`.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var TEMPORARY_PLACE = 3 # ui.py:7758
var overLine
var selectedLine
var width
var height
var stepSize
var basePos
var showLineCount
var visibleLineCount
var currentPosition
var itemCenterAlign
var itemList
var keyDict
var textDict
var event

# ui.py:7889 DynamicListBox.GetSelectedItemText; redefines ui.py:7755, which is dead
func GetSelectedItemText():
	return self.itemList[self.selectedLine].GetText()

# ui.py:7760 DynamicListBox.__init__
func _init(layer = "UI"):
	super(layer)
	self.overLine = -1
	self.selectedLine = -1
	self.width = 0
	self.height = 0
	self.stepSize = 17
	self.basePos = 0
	self.showLineCount = 0
	self.visibleLineCount = 10
	self.currentPosition = 0
	self.itemCenterAlign = true
	self.itemList = []
	self.keyDict = {}
	self.textDict = {}
	self.event = func(...arg: Array): return null

# ui.py:7777 DynamicListBox.__del__: Window's _notification already runs for every subclass.

# ui.py:7780 DynamicListBox.SetWidth
func SetWidth(width):
	self.SetSize(width, self.height)

# ui.py:7783 DynamicListBox.SetSize
func SetSize(width, height):
	super.SetSize(width, height)
	self.width = width
	self.height = height

# ui.py:7788 DynamicListBox.SetTextCenterAlign
func SetTextCenterAlign(flag):
	self.itemCenterAlign = flag

# ui.py:7791 DynamicListBox.SetBasePos
func SetBasePos(pos):
	self.basePos = pos
	self._LocateItem()

# ui.py:7795 DynamicListBox.ClearItem
func ClearItem():
	self.keyDict = {}
	self.textDict = {}
	self.itemList = []
	self.overLine = -1
	self.selectedLine = -1

# ui.py:7802 DynamicListBox.InsertItem
func InsertItem(number, text):
	var textLine
	self.keyDict[len(self.itemList)] = number
	self.textDict[len(self.itemList)] = text
	textLine = ui.TextLine_.new()
	textLine.SetParent(self)
	textLine.SetText(text)
	textLine.Hide()
	if self.itemCenterAlign:
		textLine.SetWindowHorizontalAlignCenter()
		textLine.SetHorizontalAlignCenter()
	self.itemList.append(textLine)
	self._LocateItem()

# ui.py:7819 DynamicListBox.ChangeItem
func ChangeItem(number, text):
	var key
	var value
	for _i1 in self.keyDict:
		key = _i1
		value = self.keyDict[_i1]
		if (ui._py.eq(value, number)):
			self.textDict[key] = text
			if (number < len(self.itemList)):
				self.itemList[key].SetText(text)
			return null

# ui.py:7829 DynamicListBox.LocateItem
func LocateItem():
	self._LocateItem()

# ui.py:7832 DynamicListBox.SetVisibleLineCount
func SetVisibleLineCount(count):
	self.visibleLineCount = count

# ui.py:7835 DynamicListBox.GetVisibleLineCount
func GetVisibleLineCount():
	return self.visibleLineCount

# ui.py:7838 DynamicListBox.GetVisibleHeight
func GetVisibleHeight():
	return self.visibleLineCount * self.stepSize

# ui.py:7841 DynamicListBox._LocateItem
func _LocateItem():
	var yPos
	var i
	var textLine
	var w
	var h
	yPos = 0
	self.showLineCount = 0
	i = 0
	for _i1 in self.itemList:
		textLine = _i1
		if (i >= self.currentPosition) and (i < (self.currentPosition + self.GetVisibleLineCount())):
			if localeInfo.IsARABIC():
				var _t2 = textLine.GetTextSize()
				w = _t2[0]
				h = _t2[1]
				textLine.SetPosition(w + 10, yPos + 3)
			else:
				textLine.SetPosition(0, yPos + 3)
			textLine.Show()
			yPos += self.stepSize
		else:
			textLine.Hide()
		self.showLineCount += 1
		i += 1

# ui.py:7862 DynamicListBox.ArrangeItem
func ArrangeItem():
	self.SetSize(self.width, len(self.itemList) * self.stepSize)
	self._LocateItem()

# ui.py:7866 DynamicListBox.GetViewItemCount
func GetViewItemCount():
	return int(ui._py.div(self.GetHeight(), self.stepSize))

# ui.py:7869 DynamicListBox.GetItemCount
func GetItemCount():
	return len(self.itemList)

# ui.py:7872 DynamicListBox.SetEvent
func SetEvent(event):
	self.event = event

# ui.py:7875 DynamicListBox.SelectItem
func SelectItem(line):
	if not self.keyDict.has(line):
		return null
	if (ui._py.eq(line, self.selectedLine)):
		return null
	self.selectedLine = line + self.currentPosition
	self.event.call(self.keyDict.get(self.selectedLine, 0), self.textDict.get(self.selectedLine, "None"))

# ui.py:7886 DynamicListBox.GetSelectedItem
func GetSelectedItem():
	return self.keyDict.get(self.selectedLine, 0)

# ui.py:7892 DynamicListBox.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	if (self.overLine < 0):
		return null

# ui.py:7896 DynamicListBox.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if (self.overLine >= 0):
		self.SelectItem(self.overLine + self.basePos)

# ui.py:7900 DynamicListBox.OnDown
func OnDown():
	if (self.GetItemCount() > self.GetVisibleLineCount()):
		self.currentPosition = min(self.GetItemCount() - self.GetVisibleLineCount(), self.currentPosition + 1)
		self._LocateItem()

# ui.py:7906 DynamicListBox.OnUp
func OnUp():
	if (self.GetItemCount() > self.GetVisibleLineCount()):
		self.currentPosition = max(0, self.currentPosition - 1)
		self._LocateItem()

# ui.py:7912 DynamicListBox.OnUpdate
func OnUpdate():
	var x
	var y
	var height
	var xMouse
	var yMouse
	self.overLine = -1
	if self.IsIn():
		var _t1 = self.GetGlobalPosition()
		x = _t1[0]
		y = _t1[1]
		height = self.GetHeight()
		var _t2 = wndMgr.GetMousePosition()
		xMouse = _t2[0]
		yMouse = _t2[1]
		if ((yMouse - y) < (height - 1)):
			self.overLine = ui._py.div(yMouse - y, self.stepSize)
			if (self.overLine < 0):
				self.overLine = -1
			if (self.overLine >= len(self.itemList)):
				self.overLine = -1

# ui.py:7928 DynamicListBox.OnRender
func OnRender():
	var xRender
	var yRender
	var widthRender
	var heightRender
	var max_count
	var i
	var _t1 = self.GetGlobalPosition()
	xRender = _t1[0]
	yRender = _t1[1]
	yRender -= self.TEMPORARY_PLACE
	widthRender = self.width
	heightRender = self.height + (self.TEMPORARY_PLACE * 2)
	if (not ui._py.eq(-1, self.overLine)):
		grp.SetColor(grp.GenerateColor(51.0 / 255.0, 50.0 / 255.0, 49.0 / 255.0, 1.0))
		grp.RenderBar(xRender + 2, (yRender + (self.overLine * self.stepSize)) + 4, self.width - 3, self.stepSize)
	if (not ui._py.eq(-1, self.selectedLine)):
		if (self.selectedLine >= self.currentPosition) and (self.selectedLine < (self.currentPosition + self.GetVisibleLineCount())):
			if ((self.selectedLine - self.basePos) < self.showLineCount):
				grp.SetColor(grp.GenerateColor(255.0 / 255.0, 150.0 / 255.0, 95.0 / 255.0, 0.2))
				grp.RenderBar(xRender + 2, (yRender + (((self.selectedLine - self.basePos) - self.currentPosition) * self.stepSize)) + 4, self.width - 3, self.stepSize)
	max_count = min(self.GetVisibleLineCount(), self.GetItemCount())
	for _i2 in range(1, max_count):
		i = _i2
		grp.SetColor(grp.GenerateColor(51.0 / 255.0, 50.0 / 255.0, 49.0 / 255.0, 1.0))
		grp.RenderBar(xRender, (yRender + (i * self.stepSize)) + 4, self.width, 1)
