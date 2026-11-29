# Port of `client/root/uiprivateshopsearch.py` class `TypeValueFilter` (line 653).
extends "res://ui/ui/window.gd"

var typeSelector = null
var valueBackground = null
var valueInput = null
var typeChangeEvent = null
var valueChangeEvent = null


# uiprivateshopsearch.py:654 TypeValueFilter.__init__
func _init(parent, x, y):
	super._init()
	var ts = ui.DynamicComboBoxImage.new(self, "d:/ymir work/ui/privatesearch/private_leftSlotImg.sub", 0, 0)
	ts.SetEvent(Callable(self, "OnChangeItemType"))
	ts.Show()
	self.typeSelector = ts

	var vb = ui.ImageBox.new()
	vb.SetParent(self)
	vb.LoadImage("d:/ymir work/ui/privatesearch/private_leftSlotHalfImg.sub")
	vb.SetPosition(120, 0)
	vb.Show()
	self.valueBackground = vb

	var vi = ui.EditLine.new()
	vi.SetParent(self)
	vi.SetPosition(122, 4)
	vi.SetSize(vb.GetWidth() + 3, vb.GetHeight() + 3)
	vi.SetNumberMode()
	vi.SetMax(4)
	vi.SAFE_SetUpdateEvent(Callable(self, "OnChangeItemValue"))
	vi.SetBackgroundText("0")
	vi.Show()
	self.valueInput = vi

	self.SetParent(parent)
	self.SetSize(160, 17)
	self.SetPosition(x, y)

	self.typeChangeEvent = null
	self.valueChangeEvent = null


# uiprivateshopsearch.py:693 TypeValueFilter.Clear
func Clear():
	self.typeSelector.SelectItem(0)
	self.valueInput.SetText("")
	self.OnChangeItemValue()


# uiprivateshopsearch.py:699 TypeValueFilter.KillFocus
func KillFocus():
	self.valueInput.KillFocus()


# uiprivateshopsearch.py:702 TypeValueFilter.SelectInput
func SelectInput():
	self.valueInput.SetFocus()
	self.valueInput.SetEndPosition()


# uiprivateshopsearch.py:706 TypeValueFilter.SetItem
func SetItem(key):
	self.typeSelector.SelectItem(key)


# uiprivateshopsearch.py:709 TypeValueFilter.SetValue
func SetValue(value):
	self.valueInput.SetText(str(value))
	self.OnChangeItemValue()


# uiprivateshopsearch.py:713 TypeValueFilter.SetItemValue
func SetItemValue(key, value):
	self.typeSelector.SelectItem(key)
	self.valueInput.SetText(str(value))
	self.OnChangeItemValue()


# uiprivateshopsearch.py:718 TypeValueFilter.SetDefaultTitle
func SetDefaultTitle(title):
	self.typeSelector.SetDefaultTitle(title)


# uiprivateshopsearch.py:721 TypeValueFilter.UseDefaultTitle
func UseDefaultTitle():
	self.typeSelector.UseDefaultTitle()


# uiprivateshopsearch.py:724 TypeValueFilter.SetTitle
func SetTitle(title):
	self.typeSelector.SetTitle(title)


# uiprivateshopsearch.py:727 TypeValueFilter.InsertItem
func InsertItem(p_type, value):
	self.typeSelector.InsertItem(p_type, value)


# uiprivateshopsearch.py:730 TypeValueFilter.SetInputMaxLenght
func SetInputMaxLenght(lenght):
	self.valueInput.SetMax(lenght)


# uiprivateshopsearch.py:733 TypeValueFilter.SetInputTabEvent
func SetInputTabEvent(ev):
	self.valueInput.SetTabEvent(ev)


# uiprivateshopsearch.py:739 TypeValueFilter.SetInputReturnEvent
func SetInputReturnEvent(ev):
	self.valueInput.SetReturnEvent(ev)


# uiprivateshopsearch.py:745 TypeValueFilter.SetInputEscapeEvent
func SetInputEscapeEvent(ev):
	self.valueInput.SetEscapeEvent(ev)


# uiprivateshopsearch.py:751 TypeValueFilter.SetTypeChangeEvent
func SetTypeChangeEvent(ev):
	self.typeChangeEvent = ev


# uiprivateshopsearch.py:754 TypeValueFilter.SetValueChangeEvent
func SetValueChangeEvent(ev):
	self.valueChangeEvent = ev


# uiprivateshopsearch.py:757 TypeValueFilter.OnChangeItemValue
func OnChangeItemValue():
	var raw = str(self.valueInput.GetText())
	var value = 0
	if raw != "" and raw != "0":
		value = int(raw)

	if value == 0:
		self.valueInput.SetBackgroundText("0")
	else:
		self.valueInput.SetBackgroundText("")

	if self.valueChangeEvent:
		self.valueChangeEvent.call(value)


# uiprivateshopsearch.py:771 TypeValueFilter.OnChangeItemType
func OnChangeItemType(value):
	if self.typeChangeEvent:
		self.typeChangeEvent.call(value)
