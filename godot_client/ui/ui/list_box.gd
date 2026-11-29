# Port of `client/root/ui.py` class `ListBox` (line 7004).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var TEMPORARY_PLACE = 3 # ui.py:7006
var overLine
var selectedLine
var width
var height
var stepSize
var basePos
var showLineCount
var itemCenterAlign
var itemList
var keyDict
var textDict
var event

# ui.py:7008 ListBox.__init__
func _init(layer = "UI"):
	super(layer)
	self.overLine = -1
	self.selectedLine = -1
	self.width = 0
	self.height = 0
	self.stepSize = 17
	self.basePos = 0
	self.showLineCount = 0
	self.itemCenterAlign = true
	self.itemList = []
	self.keyDict = {}
	self.textDict = {}
	self.event = func(...arg: Array): return null

# ui.py:7022 ListBox.__del__: Window's _notification already runs for every subclass.

# ui.py:7025 ListBox.SetWidth
func SetWidth(width):
	self.SetSize(width, self.height)

# ui.py:7028 ListBox.SetSize
func SetSize(width, height):
	super.SetSize(width, height)
	self.width = width
	self.height = height

# ui.py:7033 ListBox.SetTextCenterAlign
func SetTextCenterAlign(flag):
	self.itemCenterAlign = flag

# ui.py:7036 ListBox.SetBasePos
func SetBasePos(pos):
	self.basePos = pos
	self._LocateItem()

# ui.py:7040 ListBox.ClearItem
func ClearItem():
	self.keyDict = {}
	self.textDict = {}
	self.itemList = []
	self.overLine = -1
	self.selectedLine = -1

# ui.py:7047 ListBox.InsertItem
func InsertItem(number, text):
	var textLine
	self.keyDict[len(self.itemList)] = number
	self.textDict[len(self.itemList)] = text
	textLine = ui.TextLine_.new()
	textLine.SetParent(self)
	textLine.SetText(text)
	textLine.Show()
	if self.itemCenterAlign:
		textLine.SetWindowHorizontalAlignCenter()
		textLine.SetHorizontalAlignCenter()
	self.itemList.append(textLine)
	self._LocateItem()

# ui.py:7064 ListBox.ChangeItem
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

# ui.py:7074 ListBox.LocateItem
func LocateItem():
	self._LocateItem()

# ui.py:7077 ListBox._LocateItem
func _LocateItem():
	var skipCount
	var yPos
	var textLine
	var w
	var h
	skipCount = self.basePos
	yPos = 0
	self.showLineCount = 0
	for _i1 in self.itemList:
		textLine = _i1
		textLine.Hide()
		if (skipCount > 0):
			skipCount -= 1
			continue
		if localeInfo.IsARABIC():
			var _t2 = textLine.GetTextSize()
			w = _t2[0]
			h = _t2[1]
			textLine.SetPosition(w + 10, yPos + 3)
		else:
			textLine.SetPosition(0, yPos + 3)
		yPos += self.stepSize
		if (yPos <= self.GetHeight()):
			self.showLineCount += 1
			textLine.Show()

# ui.py:7102 ListBox.ArrangeItem
func ArrangeItem():
	self.SetSize(self.width, len(self.itemList) * self.stepSize)
	self._LocateItem()

# ui.py:7106 ListBox.GetViewItemCount
func GetViewItemCount():
	return int(ui._py.div(self.GetHeight(), self.stepSize))

# ui.py:7109 ListBox.GetItemCount
func GetItemCount():
	return len(self.itemList)

# ui.py:7112 ListBox.SetEvent
func SetEvent(event):
	self.event = event

# ui.py:7115 ListBox.SelectItem
func SelectItem(line):
	if not self.keyDict.has(line):
		return null
	if (ui._py.eq(line, self.selectedLine)):
		return null
	self.selectedLine = line
	self.event.call(self.keyDict.get(line, 0), self.textDict.get(line, "None"))

# ui.py:7126 ListBox.GetSelectedItem
func GetSelectedItem():
	return self.keyDict.get(self.selectedLine, 0)

# ui.py:7129 ListBox.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	if (self.overLine < 0):
		return null

# ui.py:7133 ListBox.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if (self.overLine >= 0):
		self.SelectItem(self.overLine + self.basePos)

# ui.py:7137 ListBox.OnUpdate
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

# ui.py:7154 ListBox.OnRender
func OnRender():
	var xRender
	var yRender
	var widthRender
	var heightRender
	var _t1 = self.GetGlobalPosition()
	xRender = _t1[0]
	yRender = _t1[1]
	yRender -= self.TEMPORARY_PLACE
	widthRender = self.width
	heightRender = self.height + (self.TEMPORARY_PLACE * 2)
	if localeInfo.IsCIBN10():
		if (not ui._py.eq(-1, self.overLine)) and (not ui._py.eq(self.keyDict[self.overLine], -1)):
			grp.SetColor(ui.HALF_WHITE_COLOR)
			grp.RenderBar(xRender + 2, (yRender + (self.overLine * self.stepSize)) + 4, self.width - 3, self.stepSize)
		if (not ui._py.eq(-1, self.selectedLine)) and (not ui._py.eq(self.keyDict[self.selectedLine], -1)):
			if (self.selectedLine >= self.basePos):
				if ((self.selectedLine - self.basePos) < self.showLineCount):
					grp.SetColor(ui.SELECT_COLOR)
					grp.RenderBar(xRender + 2, (yRender + ((self.selectedLine - self.basePos) * self.stepSize)) + 4, self.width - 3, self.stepSize)
	else:
		if (not ui._py.eq(-1, self.overLine)):
			grp.SetColor(ui.HALF_WHITE_COLOR)
			grp.RenderBar(xRender + 2, (yRender + (self.overLine * self.stepSize)) + 4, self.width - 3, self.stepSize)
		if (not ui._py.eq(-1, self.selectedLine)):
			if (self.selectedLine >= self.basePos):
				if ((self.selectedLine - self.basePos) < self.showLineCount):
					grp.SetColor(ui.SELECT_COLOR)
					grp.RenderBar(xRender + 2, (yRender + ((self.selectedLine - self.basePos) * self.stepSize)) + 4, self.width - 3, self.stepSize)
