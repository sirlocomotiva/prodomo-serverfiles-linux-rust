# Port of `client/root/ui.py` class `ComboBox` (line 7458).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var x
var y
var width
var height
var isSelected
var isOver
var isListOpened
var event
var enable
var textLine
var listBox

# ui.py:7460 ComboBox.ListBoxWithBoard
class ListBoxWithBoard extends "res://ui/ui/list_box.gd":

	# ui.py:7462 ListBoxWithBoard.__init__
	func _init(layer):
		super(layer)

	# ui.py:7465 ListBoxWithBoard.OnRender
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
		grp.SetColor(ui.BRIGHT_COLOR)
		grp.RenderLine(xRender, yRender + heightRender, widthRender, 0)
		grp.RenderLine(xRender + widthRender, yRender, 0, heightRender)
		super.OnRender()

# ui.py:7481 ComboBox.__init__
func _init():
	super()
	self.x = 0
	self.y = 0
	self.width = 0
	self.height = 0
	self.isSelected = false
	self.isOver = false
	self.isListOpened = false
	self.event = func(...arg: Array): return null
	self.enable = true
	self.textLine = ui.MakeTextLine(self)
	self.textLine.SetText(localeInfo.Get("UI_ITEM"))
	self.listBox = ListBoxWithBoard.new("TOP_MOST")
	self.listBox.SetPickAlways()
	self.listBox.SetParent(self)
	self.listBox.SetEvent(self.OnSelectItem)
	self.listBox.Hide()

# ui.py:7502 ComboBox.__del__: Window's _notification already runs for every subclass.

# ui.py:7505 ComboBox.Destroy
func Destroy():
	self.textLine = null
	self.listBox = null

# ui.py:7509 ComboBox.SetPosition
func SetPosition(x, y, _unused2 = null):
	super.SetPosition(x, y)
	self.x = x
	self.y = y
	self.__ArrangeListBox()

# ui.py:7515 ComboBox.SetSize
func SetSize(width, height):
	super.SetSize(width, height)
	self.width = width
	self.height = height
	self.textLine.UpdateRect()
	self.__ArrangeListBox()

# ui.py:7522 ComboBox.__ArrangeListBox
func __ArrangeListBox():
	self.listBox.SetPosition(0, self.height + 5)
	self.listBox.SetWidth(self.width)

# ui.py:7526 ComboBox.Enable
func Enable():
	self.enable = true

# ui.py:7529 ComboBox.Disable
func Disable():
	self.enable = false
	self.textLine.SetText("")
	self.CloseListBox()

# ui.py:7534 ComboBox.SetEvent
func SetEvent(event):
	self.event = event

# ui.py:7537 ComboBox.ClearItem
func ClearItem():
	self.CloseListBox()
	self.listBox.ClearItem()

# ui.py:7541 ComboBox.InsertItem
func InsertItem(index, name):
	self.listBox.InsertItem(index, name)
	self.listBox.ArrangeItem()

# ui.py:7545 ComboBox.SetCurrentItem
func SetCurrentItem(text):
	self.textLine.SetText(text)

# ui.py:7548 ComboBox.SelectItem
func SelectItem(key):
	self.listBox.SelectItem(key)

# ui.py:7551 ComboBox.OnSelectItem
func OnSelectItem(index, name):
	self.CloseListBox()
	self.event.call(index)

# ui.py:7556 ComboBox.CloseListBox
func CloseListBox():
	self.isListOpened = false
	self.listBox.Hide()

# ui.py:7560 ComboBox.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	if not self.enable:
		return null
	self.isSelected = true

# ui.py:7567 ComboBox.OnMouseLeftButtonUp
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

# ui.py:7582 ComboBox.OnUpdate
func OnUpdate():
	if not self.enable:
		return null
	if self.IsIn():
		self.isOver = true
	else:
		self.isOver = false

# ui.py:7592 ComboBox.OnRender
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
	grp.SetColor(ui.BACKGROUND_COLOR)
	grp.RenderBar(xRender, yRender, widthRender, heightRender)
	grp.SetColor(ui.DARK_COLOR)
	grp.RenderLine(xRender, yRender, widthRender, 0)
	grp.RenderLine(xRender, yRender, 0, heightRender)
	grp.SetColor(ui.BRIGHT_COLOR)
	grp.RenderLine(xRender, yRender + heightRender, widthRender, 0)
	grp.RenderLine(xRender + widthRender, yRender, 0, heightRender)
	if self.isOver:
		grp.SetColor(ui.HALF_WHITE_COLOR)
		grp.RenderBar(xRender + 2, yRender + 3, self.width - 3, heightRender - 5)
		if self.isSelected:
			grp.SetColor(ui.WHITE_COLOR)
			grp.RenderBar(xRender + 2, yRender + 3, self.width - 3, heightRender - 5)
