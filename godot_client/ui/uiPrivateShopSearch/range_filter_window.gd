# Port of `client/root/uiprivateshopsearch.py` class `RangeFilterWindow` (line 479).
extends "res://ui/ui/window.gd"

const PRIVATESEARCH_PATH = "d:/ymir work/ui/privatesearch/"

var titleText = null
var min_bg = null
var min_input = null
var max_bg = null
var max_input = null
var separator = null
var minInputEvent = null
var maxInputEvent = null


# uiprivateshopsearch.py:480 RangeFilterWindow.__init__
func _init(parent):
	super._init()
	self.SetParent(parent)
	self.SetSize(115, 30)

	self.titleText = ui.TextLine_.new()
	self.titleText.SetParent(self)
	self.titleText.SetPosition(int(self.GetWidth() / 2), 0)
	self.titleText.SetHorizontalAlignCenter()
	self.titleText.Show()

	var m_bg = ui.ImageBox.new()
	m_bg.SetParent(self)
	m_bg.SetPosition(0, 13)
	m_bg.LoadImage(PRIVATESEARCH_PATH + "private_leftSlotHalfImg.sub")
	m_bg.Show()
	self.min_bg = m_bg

	var m_in = ui.EditLine.new()
	m_in.SetParent(self.min_bg)
	m_in.SetSize(self.min_bg.GetWidth() + 3, self.min_bg.GetHeight() + 3)
	m_in.SetPosition(2, 3)
	m_in.SetMax(6)
	m_in.SetNumberMode()
	m_in.SetBackgroundText(localeInfo.Get("PRIVATE_SHOP_SEARCH_MIN"))
	m_in.SAFE_SetUpdateEvent(Callable(self, "OnChangeMinValue"))
	m_in.Show()
	self.min_input = m_in

	var mx_bg = ui.ImageBox.new()
	mx_bg.SetParent(self)
	mx_bg.LoadImage(PRIVATESEARCH_PATH + "private_leftSlotHalfImg.sub")
	mx_bg.SetPosition(self.GetWidth() - mx_bg.GetWidth(), 13)
	mx_bg.Show()
	self.max_bg = mx_bg

	var mx_in = ui.EditLine.new()
	mx_in.SetParent(self.max_bg)
	mx_in.SetSize(self.max_bg.GetWidth() + 3, self.max_bg.GetHeight() + 3)
	mx_in.SetPosition(2, 3)
	mx_in.SetMax(6)
	mx_in.SetNumberMode()
	mx_in.SetBackgroundText(localeInfo.Get("PRIVATE_SHOP_SEARCH_MAX"))
	mx_in.SAFE_SetUpdateEvent(Callable(self, "OnChangeMaxValue"))
	mx_in.Show()
	self.max_input = mx_in

	self.separator = ui.TextLine_.new()
	self.separator.SetParent(self)
	self.separator.SetPosition(int(self.GetWidth() / 2), 16)
	self.separator.SetHorizontalAlignCenter()
	self.separator.SetText("~")
	self.separator.Show()

	self.minInputEvent = null
	self.maxInputEvent = null


# uiprivateshopsearch.py:546 RangeFilterWindow.Clear
func Clear():
	self.min_input.SetText("")
	self.max_input.SetText("")
	self.OnChangeMinValue()
	self.OnChangeMaxValue()


# uiprivateshopsearch.py:553 RangeFilterWindow.KillFocus
func KillFocus():
	self.min_input.KillFocus()
	self.max_input.KillFocus()


# uiprivateshopsearch.py:557 RangeFilterWindow.SetTitle
func SetTitle(title):
	self.titleText.SetText(str(title))


# uiprivateshopsearch.py:560 RangeFilterWindow.SetMinInputTabEvent
func SetMinInputTabEvent(ev):
	self.min_input.SetTabEvent(ev)


# uiprivateshopsearch.py:566 RangeFilterWindow.SetMaxInputTabEvent
func SetMaxInputTabEvent(ev):
	self.max_input.SetTabEvent(ev)


# uiprivateshopsearch.py:572 RangeFilterWindow.SetMinInputReturnEvent
func SetMinInputReturnEvent(ev):
	self.min_input.SetReturnEvent(ev)


# uiprivateshopsearch.py:578 RangeFilterWindow.SetMaxInputReturnEvent
func SetMaxInputReturnEvent(ev):
	self.max_input.SetReturnEvent(ev)


# uiprivateshopsearch.py:584 RangeFilterWindow.SetMinInputEscapeEvent
func SetMinInputEscapeEvent(ev):
	self.min_input.SetEscapeEvent(ev)


# uiprivateshopsearch.py:590 RangeFilterWindow.SetMaxInputEscapeEvent
func SetMaxInputEscapeEvent(ev):
	self.max_input.SetEscapeEvent(ev)


# uiprivateshopsearch.py:596 RangeFilterWindow.SetInputMaxLenght
func SetInputMaxLenght(lenght):
	self.min_input.SetMax(lenght)
	self.max_input.SetMax(lenght)


# uiprivateshopsearch.py:600 RangeFilterWindow.SelectMinInput
func SelectMinInput():
	self.min_input.SetFocus()
	self.min_input.SetEndPosition()


# uiprivateshopsearch.py:604 RangeFilterWindow.SelectMaxInput
func SelectMaxInput():
	self.max_input.SetFocus()
	self.max_input.SetEndPosition()


# uiprivateshopsearch.py:608 RangeFilterWindow.SetMinInputUpdateEvent
func SetMinInputUpdateEvent(ev):
	self.minInputEvent = ev


# uiprivateshopsearch.py:611 RangeFilterWindow.SetMaxInputUpdateEvent
func SetMaxInputUpdateEvent(ev):
	self.maxInputEvent = ev


# uiprivateshopsearch.py:614 RangeFilterWindow.SetMin
func SetMin(minVal):
	if int(minVal) > 0:
		self.min_input.SetText(str(minVal))
	self.OnChangeMinValue()


# uiprivateshopsearch.py:619 RangeFilterWindow.SetMax
func SetMax(maxVal):
	if int(maxVal) > 0:
		self.max_input.SetText(str(maxVal))
	self.OnChangeMaxValue()


# uiprivateshopsearch.py:624 RangeFilterWindow.OnChangeMinValue
func OnChangeMinValue():
	var value = str(self.min_input.GetText())
	if value == "":
		self.min_input.SetBackgroundText(localeInfo.Get("PRIVATE_SHOP_SEARCH_MIN"))
		if self.minInputEvent:
			self.minInputEvent.call(0)
	else:
		var iv = int(value)
		self.min_input.SetBackgroundText("")
		if self.minInputEvent:
			self.minInputEvent.call(iv)


# uiprivateshopsearch.py:636 RangeFilterWindow.OnChangeMaxValue
func OnChangeMaxValue():
	var value = str(self.max_input.GetText())
	if value == "":
		self.max_input.SetBackgroundText(localeInfo.Get("PRIVATE_SHOP_SEARCH_MAX"))
		if self.maxInputEvent:
			self.maxInputEvent.call(0)
	elif value == "0":
		if self.maxInputEvent:
			self.maxInputEvent.call(0)
	else:
		var iv = int(value)
		self.max_input.SetBackgroundText("")
		if self.maxInputEvent:
			self.maxInputEvent.call(iv)
