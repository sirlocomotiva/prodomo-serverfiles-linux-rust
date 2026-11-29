# Port of `client/root/ui.py` class `ComboBoxImage` (line 9750).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var isSelected
var isOver
var isListOpened
var event
var enable
var imagebox
var x
var y
var width
var height
var textLine
var listBox

# ui.py:9751 ComboBoxImage.ListBoxWithBoard
class ListBoxWithBoard extends "res://ui/ui/list_box.gd":

	# ui.py:9753 ListBoxWithBoard.__init__
	func _init(layer):
		super(layer)

	# ui.py:9756 ListBoxWithBoard.__del__: Window's _notification already runs for every subclass.

	# ui.py:9759 ListBoxWithBoard.OnRender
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
		grp.SetColor(ui.BACKGROUND_COLOR)
		grp.RenderBar(xRender, yRender, widthRender, heightRender)
		grp.SetColor(ui.DARK_COLOR)
		grp.RenderLine(xRender, yRender, widthRender, 0)
		grp.RenderLine(xRender, yRender, 0, heightRender)
		super.OnRender()

# ui.py:9771 ComboBoxImage.__init__
func _init(parent, name, x, y):
	var image
	super()
	self.isSelected = false
	self.isOver = false
	self.isListOpened = false
	self.event = func(...arg: Array): return null
	self.enable = true
	self.imagebox = null
	image = ui.ImageBox.new()
	image.SetParent(parent)
	image.LoadImage(name)
	image.SetPosition(x, y)
	image.Show()
	self.imagebox = image
	self.x = x + 1
	self.y = y + 1
	self.width = self.imagebox.GetWidth() - 3
	self.height = self.imagebox.GetHeight() - 3
	self.SetParent(parent)
	self.textLine = ui.MakeTextLine(self)
	self.textLine.SetText(localeInfo.Get("UI_ITEM"))
	self.listBox = ListBoxWithBoard.new("TOP_MOST")
	self.listBox.SetPickAlways()
	self.listBox.SetParent(self)
	self.listBox.SetEvent(self.OnSelectItem)
	self.listBox.Hide()
	super.SetPosition(self.x, self.y)
	super.SetSize(self.width, self.height)
	self.textLine.UpdateRect()
	self.__ArrangeListBox()

# ui.py:9811 ComboBoxImage.__del__: Window's _notification already runs for every subclass.

# ui.py:9814 ComboBoxImage.Destroy
func Destroy():
	self.ClearItem()
	self.textLine = 0
	if self.listBox:
		self.listBox.ClearItem()
	self.listBox = 0
	self.imagebox = 0
	self.isSelected = 0
	self.isOver = 0
	self.isListOpened = 0
	self.event = 0
	self.enable = 0
	self.imagebox = 0
	self.width = 0
	self.height = 0
	self.x = 0
	self.y = 0

# ui.py:9832 ComboBoxImage.SetPosition
func SetPosition(x, y, _unused2 = null):
	super.SetPosition(x, y)
	self.imagebox.SetPosition(x, y)
	self.x = x
	self.y = y
	self.__ArrangeListBox()

# ui.py:9839 ComboBoxImage.SetSize
func SetSize(width, height):
	super.SetSize(width, height)
	self.width = width
	self.height = height
	self.textLine.UpdateRect()
	self.__ArrangeListBox()

# ui.py:9846 ComboBoxImage.__ArrangeListBox
func __ArrangeListBox():
	self.listBox.SetPosition(0, self.height + 5)
	self.listBox.SetWidth(self.width)

# ui.py:9850 ComboBoxImage.Enable
func Enable():
	self.enable = true

# ui.py:9853 ComboBoxImage.Disable
func Disable():
	self.enable = false
	self.textLine.SetText("")
	self.CloseListBox()

# ui.py:9858 ComboBoxImage.SetEvent
func SetEvent(event):
	self.event = event

# ui.py:9861 ComboBoxImage.ClearItem
func ClearItem():
	self.CloseListBox()
	self.listBox.ClearItem()

# ui.py:9865 ComboBoxImage.InsertItem
func InsertItem(index, name):
	self.listBox.InsertItem(index, name)
	self.listBox.ArrangeItem()

# ui.py:9869 ComboBoxImage.SetCurrentItem
func SetCurrentItem(text):
	self.textLine.SetText(text)

# ui.py:9872 ComboBoxImage.SelectItem
func SelectItem(key):
	self.listBox.SelectItem(key)

# ui.py:9875 ComboBoxImage.OnSelectItem
func OnSelectItem(index, name):
	self.CloseListBox()
	self.event.call(index)

# ui.py:9879 ComboBoxImage.CloseListBox
func CloseListBox():
	self.isListOpened = false
	self.listBox.Hide()

# ui.py:9883 ComboBoxImage.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	if not self.enable:
		return null
	self.isSelected = true

# ui.py:9890 ComboBoxImage.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if not self.enable:
		return null
	self.isSelected = false
	if self.isListOpened:
		self.CloseListBox()
	elif (self.listBox.GetItemCount() > 0):
		self.isListOpened = true
		self.listBox.Show()
		self.__ArrangeListBox()

# ui.py:9904 ComboBoxImage.OnUpdate
func OnUpdate():
	if not self.enable:
		return null
	if self.IsIn():
		self.isOver = true
	else:
		self.isOver = false

# ui.py:9914 ComboBoxImage.OnRender
func OnRender():
	var xRender
	var yRender
	var widthRender
	var heightRender
	var _t1 = self.GetGlobalPosition()
	self.x = _t1[0]
	self.y = _t1[1]
	xRender = self.x
	yRender = self.y
	widthRender = self.width
	heightRender = self.height
	if self.isOver:
		grp.SetColor(ui.HALF_WHITE_COLOR)
		grp.RenderBar(xRender + 2, yRender + 3, self.width - 3, heightRender - 5)
		if self.isSelected:
			grp.SetColor(ui.WHITE_COLOR)
			grp.RenderBar(xRender + 2, yRender + 3, self.width - 3, heightRender - 5)
