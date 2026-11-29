# Port of `client/root/uiprivateshopsearch.py` class `DropDownList` (line 774).
extends "res://ui/ui/window.gd"


var x = 0
var y = 0
var width = 0
var height = 0
var isSelected: bool = false
var isOver: bool = false
var isListOpened: bool = false
var event = null
var listBox = null


# uiprivateshopsearch.py:775 DropDownList.__init__
func _init(parent, p_x, p_y):
	super._init()
	self.SetParent(parent)
	self.SetPosition(p_x, p_y)
	self.x = p_x
	self.y = p_y
	self.width = 0
	self.height = 0
	self.isSelected = false
	self.isOver = false
	self.isListOpened = false
	self.event = null
	self.eventArgs = null

	self.listBox = ui.DynamicListBox.new()
	self.listBox.SetParent(self)
	self.listBox.SetPickAlways()
	self.listBox.SetVisibleLineCount(12)
	self.listBox.SetEvent(Callable(self, "OnSelectItem"))
	self.listBox.Hide()


# uiprivateshopsearch.py:807 DropDownList.SetPosition
func SetPosition(p_x, p_y, flag = false):
	super.SetPosition(p_x, p_y, flag)
	self.x = p_x
	self.y = p_y


# uiprivateshopsearch.py:812 DropDownList.SetSize
func SetSize(p_width, p_height = 0):
	self.width = p_width
	self.height = p_height
	self.AdjustListBox()


# uiprivateshopsearch.py:818 DropDownList.AdjustListBox
func AdjustListBox():
	if self.listBox.GetItemCount() <= self.listBox.GetVisibleLineCount():
		self.listBox.SetSize(self.width, self.listBox.GetHeight())
		self.height = self.listBox.GetHeight()
	else:
		self.listBox.SetSize(self.width, self.listBox.GetVisibleHeight())
		self.height = self.listBox.GetVisibleHeight()
	super.SetSize(self.width, self.height)


# uiprivateshopsearch.py:828 DropDownList.SetEvent
func SetEvent(ev):
	self.event = ev


# uiprivateshopsearch.py:831 DropDownList.OnSelectItem
func OnSelectItem(index, _name):
	self.CloseListBox()
	if self.event:
		self.event.call(index)


# uiprivateshopsearch.py:837 DropDownList.ClearItem
func ClearItem():
	self.CloseListBox()
	self.listBox.ClearItem()


# uiprivateshopsearch.py:841 DropDownList.InsertItem
func InsertItem(index, p_name):
	self.listBox.InsertItem(index, p_name)
	self.listBox.ArrangeItem()


# uiprivateshopsearch.py:845 DropDownList.OpenListBox
func OpenListBox():
	self.isListOpened = true
	self.listBox.Show()
	self.Show()


# uiprivateshopsearch.py:850 DropDownList.CloseListBox
func CloseListBox():
	self.isListOpened = false
	self.listBox.Hide()
	self.Hide()


# uiprivateshopsearch.py:855 DropDownList.IsOpened
func IsOpened():
	return self.isListOpened


# uiprivateshopsearch.py:858 DropDownList.GetItemCount
func GetItemCount():
	return self.listBox.GetItemCount()


# uiprivateshopsearch.py:861 DropDownList.OnMouseWheel
func OnMouseWheel(nLen):
	if nLen > 0:
		self.listBox.OnUp()
		return true
	elif nLen < 0:
		self.listBox.OnDown()
		return true
	return false


# uiprivateshopsearch.py:870 DropDownList.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	self.isSelected = true


# uiprivateshopsearch.py:873 DropDownList.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	self.isSelected = false
	self.CloseListBox()


# uiprivateshopsearch.py:877 DropDownList.OnUpdate
func OnUpdate():
	self.isOver = self.IsIn()


# uiprivateshopsearch.py:883 DropDownList.OnRender
func OnRender():
	if self.isListOpened:
		var gpos = self.GetGlobalPosition()
		var xRender = gpos[0]
		var yRender = gpos[1]
		var widthRender = self.width
		var heightRender = self.height

		grp.SetColor(ui.BACKGROUND_COLOR)
		grp.RenderBar(xRender, yRender, widthRender, heightRender)

		if self.isOver:
			grp.SetColor(ui.HALF_WHITE_COLOR)
			grp.RenderBar(xRender + 2, yRender + 3, self.width - 3, heightRender - 5)
			if self.isSelected:
				grp.SetColor(ui.WHITE_COLOR)
				grp.RenderBar(xRender + 2, yRender + 3, self.width - 3, heightRender - 5)
