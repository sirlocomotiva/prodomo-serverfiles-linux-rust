# Port of `client/root/uimessenger.py` class `MessengerItem` (line 19).
extends "res://ui/ui/window.gd"


var name = ""
var image = null
var text = null
var lovePoint = -1
var lovePointToolTip = null
var isSelected = false
var getParentEvent = null


# uimessenger.py:21 MessengerItem.__init__
func _init(parent_event):
	super._init()

	self.SetParent(parent_event.call())
	self.AddFlag("float")

	self.name = ""
	self.image = ui.ImageBox.new()
	self.image.AddFlag("not_pick")
	self.image.SetParent(self)
	self.image.Show()
	self.text = ui.TextLine_.new()
	self.text.SetParent(self)
	self.text.SetPosition(20, 2)
	self.text.Show()

	self.lovePoint = -1
	self.lovePointToolTip = null
	self.isSelected = false
	self.getParentEvent = parent_event


# uimessenger.py:44 MessengerItem.SetName
func SetName(item_name):
	self.name = item_name
	if item_name:
		self.text.SetText(item_name)
		self.SetSize(20 + 6 * len(item_name) + 4, 16)

		if localeInfo.IsARABIC():
			self.text.SetPosition(20 + 6 * len(item_name) + 4, 2)


# uimessenger.py:53 MessengerItem.SetLovePoint
func SetLovePoint(lp):
	self.lovePoint = lp


# uimessenger.py:56 MessengerItem.Select
func Select():
	self.isSelected = true


# uimessenger.py:59 MessengerItem.UnSelect
func UnSelect():
	self.isSelected = false


# uimessenger.py:62 MessengerItem.GetName
func GetName():
	return self.name


# uimessenger.py:65 MessengerItem.GetStepWidth
func GetStepWidth():
	return 0


# uimessenger.py:69 MessengerItem.CanWhisper
func CanWhisper():
	return false


# uimessenger.py:72 MessengerItem.IsOnline
func IsOnline():
	return false


# uimessenger.py:76 MessengerItem.OnWhisper
func OnWhisper():
	pass


# uimessenger.py:80 MessengerItem.CanRemove
func CanRemove():
	return false


# uimessenger.py:83 MessengerItem.OnRemove
func OnRemove():
	return false


# uimessenger.py:87 MessengerItem.CanWarp
func CanWarp():
	return false


# uimessenger.py:90 MessengerItem.OnWarp
func OnWarp():
	pass


# uimessenger.py:93 MessengerItem.OnMouseOverIn
func OnMouseOverIn():
	if -1 != self.lovePoint:
		if not self.lovePointToolTip:
			self.lovePointToolTip = uiToolTip.ToolTip.new(100)
			self.lovePointToolTip.SetTitle(self.name)
			self.lovePointToolTip.AppendTextLine(localeInfo.Get("AFF_LOVE_POINT") % [self.lovePoint])
			self.lovePointToolTip.ResizeToolTip()
		if self.lovePointToolTip:
			self.lovePointToolTip.ShowToolTip()


# uimessenger.py:102 MessengerItem.OnMouseOverOut
func OnMouseOverOut():
	if self.lovePointToolTip:
		self.lovePointToolTip.HideToolTip()


# uimessenger.py:106 MessengerItem.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	self.getParentEvent.call().OnSelectItem(self)


# uimessenger.py:109 MessengerItem.OnMouseLeftButtonDoubleClick
func OnMouseLeftButtonDoubleClick():
	self.getParentEvent.call().OnDoubleClickItem(self)


# uimessenger.py:112 MessengerItem.OnRender
func OnRender():
	if self.isSelected:
		var pos = self.GetGlobalPosition()
		grp.SetColor(grp.GenerateColor(0.0, 0.0, 0.7, 0.7))
		grp.RenderBar(pos[0] + 16, pos[1], self.GetWidth() - 16, self.GetHeight())
