# Port of `client/root/ui.py` class `DynamicComboBoxImage` (line 7949), defined under `app.ENABLE_PREMIUM_PRIVATE_SHOP`.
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
var listBox
var titleText
var x
var y
var width
var height
var textLine

# ui.py:7950 DynamicComboBoxImage.ListBoxWithBoard
class ListBoxWithBoard extends "res://ui/ui/dynamic_list_box.gd":
	var BG_COLOR = grp.GenerateColor(18.0 / 255.0, 18.0 / 255.0, 18.0 / 255.0, 1.0) # ui.py:7952

	# ui.py:7954 ListBoxWithBoard.__init__
	func _init(layer):
		super(layer)

	# ui.py:7957 ListBoxWithBoard.OnRender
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
		grp.SetColor(self.BG_COLOR)
		grp.RenderBar(xRender, yRender, widthRender, heightRender)
		grp.SetColor(grp.GenerateColor(51.0 / 255.0, 50.0 / 255.0, 49.0 / 255.0, 1.0))
		grp.RenderBox(xRender, yRender, widthRender, heightRender)
		super.OnRender()

# ui.py:7971 DynamicComboBoxImage.__init__
func _init(parent, name, x, y):
	var image
	self.isSelected = false
	self.isOver = false
	self.isListOpened = false
	self.event = func(...arg: Array): return null
	self.enable = true
	self.imagebox = null
	self.listBox = null
	self.titleText = null
	super()
	image = ui.ExpandedImageBox.new()
	image.SetParent(parent)
	image.LoadImage(name)
	image.SetPosition(x, y)
	image.Hide()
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
	self.listBox.SetVisibleLineCount(12)
	self.listBox.SetEvent(self.OnSelectItem)
	self.listBox.Hide()
	super.SetPosition(self.x, self.y)
	super.SetSize(self.width, self.height)
	self.textLine.UpdateRect()
	self.listBox.SetPosition(0, self.height + 5)
	self.__ArrangeListBox()

# ui.py:8016 DynamicComboBoxImage.__del__: Window's _notification already runs for every subclass.

# ui.py:8019 DynamicComboBoxImage.Hide
func Hide():
	super.Hide()
	if self.listBox:
		self.CloseListBox()
	if self.imagebox:
		self.imagebox.Hide()

# ui.py:8028 DynamicComboBoxImage.Show
func Show():
	super.Show()
	if self.imagebox:
		self.imagebox.Show()

# ui.py:8034 DynamicComboBoxImage.Destroy
func Destroy():
	self.textLine = null
	self.listBox = null
	self.imagebox = null

# ui.py:8039 DynamicComboBoxImage.Clear
func Clear():
	self.SelectItem(0)

# ui.py:8042 DynamicComboBoxImage.SetPosition
func SetPosition(x, y, _unused2 = null):
	super.SetPosition(x, y)
	self.imagebox.SetPosition(x, y)
	self.x = x
	self.y = y
	self.__ArrangeListBox()

# ui.py:8049 DynamicComboBoxImage.SetSize
func SetSize(width, height):
	super.SetSize(width, height)
	self.width = width
	self.height = height
	self.textLine.UpdateRect()
	self.__ArrangeListBox()

# ui.py:8056 DynamicComboBoxImage.SetImageScale
func SetImageScale(scale_x, scale_y):
	self.imagebox.SetScale(scale_x, scale_y)
	self.width = self.imagebox.GetWidth() - 3
	self.height = self.imagebox.GetHeight() - 3
	super.SetSize(self.width, self.height)
	self.textLine.UpdateRect()
	self.__ArrangeListBox()

# ui.py:8064 DynamicComboBoxImage.__ArrangeListBox
func __ArrangeListBox():
	self.listBox.SetPosition(0, self.height + 5)
	if (self.listBox.GetItemCount() <= self.listBox.GetVisibleLineCount()):
		self.listBox.SetSize(self.width, self.listBox.GetHeight())
	else:
		self.listBox.SetSize(self.width, self.listBox.GetVisibleHeight())

# ui.py:8072 DynamicComboBoxImage.Enable
func Enable():
	self.enable = true

# ui.py:8075 DynamicComboBoxImage.Disable
func Disable():
	self.enable = false
	self.CloseListBox()

# ui.py:8079 DynamicComboBoxImage.SetEvent
func SetEvent(event):
	self.event = event

# ui.py:8082 DynamicComboBoxImage.SetDefaultTitle
func SetDefaultTitle(title):
	self.titleText = title
	self.SetCurrentItem(self.titleText)

# ui.py:8087 DynamicComboBoxImage.UseDefaultTitle
func UseDefaultTitle():
	self.SetCurrentItem(self.titleText)

# ui.py:8090 DynamicComboBoxImage.SetTitle
func SetTitle(title):
	self.SetCurrentItem(title)

# ui.py:8093 DynamicComboBoxImage.GetTitle
func GetTitle():
	return self.titleText

# ui.py:8096 DynamicComboBoxImage.ClearItem
func ClearItem():
	self.CloseListBox()
	self.listBox.ClearItem()

# ui.py:8100 DynamicComboBoxImage.InsertItem
func InsertItem(index, name):
	self.listBox.InsertItem(index, name)
	self.listBox.ArrangeItem()

# ui.py:8104 DynamicComboBoxImage.SetCurrentItem
func SetCurrentItem(text):
	self.textLine.SetText(text)

# ui.py:8107 DynamicComboBoxImage.GetSelectedItemText
func GetSelectedItemText():
	return self.listBox.GetSelectedItemText()

# ui.py:8110 DynamicComboBoxImage.SelectItem
func SelectItem(key):
	self.listBox.SelectItem(key)

# ui.py:8113 DynamicComboBoxImage.OnSelectItem
func OnSelectItem(index, name):
	self.CloseListBox()
	self.event.call(index)

# ui.py:8117 DynamicComboBoxImage.CloseListBox
func CloseListBox():
	self.isListOpened = false
	self.listBox.Hide()

# ui.py:8121 DynamicComboBoxImage.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	if not self.enable:
		return null
	self.isSelected = true

# ui.py:8127 DynamicComboBoxImage.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if not self.enable:
		return null
	self.isSelected = false
	if self.isListOpened:
		self.CloseListBox()
	elif (self.listBox.GetItemCount() > 0):
		self.isListOpened = true
		self.listBox.Show()
		self.listBox.SetTop()
		self.__ArrangeListBox()

# ui.py:8142 DynamicComboBoxImage.OnMouseWheel
func OnMouseWheel(nLen):
	if (nLen > 0):
		self.listBox.OnUp()
		return true
	elif (nLen < 0):
		self.listBox.OnDown()
		return true
	return false

# ui.py:8153 DynamicComboBoxImage.OnUpdate
func OnUpdate():
	if not self.enable:
		return null
	if self.IsIn():
		self.isOver = true
	else:
		self.isOver = false

# ui.py:8162 DynamicComboBoxImage.OnRender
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
		grp.SetColor(grp.GenerateColor(51.0 / 255.0, 50.0 / 255.0, 49.0 / 255.0, 1.0))
		grp.RenderBar(xRender + 2, yRender + 3, self.width - 3, heightRender - 5)
		if self.isSelected:
			grp.SetColor(grp.GenerateColor(51.0 / 255.0, 50.0 / 255.0, 49.0 / 255.0, 1.0))
			grp.RenderBar(xRender + 2, yRender + 3, self.width - 3, heightRender - 5)
