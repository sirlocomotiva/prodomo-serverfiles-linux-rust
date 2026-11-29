# Port of `client/root/uiquest.py` class `ToolTipImageBox` (line 21).
extends "res://ui/ui/image_box.gd"

var toolTip = null


# uiquest.py:22 ToolTipImageBox.__init__
func _init():
	super._init()
	self.DestroyToolTip()


# uiquest.py:25 ToolTipImageBox.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiquest.py:28 ToolTipImageBox.CreateToolTip
func CreateToolTip(_parent, title, desc, x, y):
	self.toolTip = uiToolTip.ToolTip.new()
	self.toolTip.SetWindowHorizontalAlignCenter()
	self.toolTip.SetFollow(false)
	self.toolTip.SetTitle(title)
	self.toolTip.SetPosition(x, y)

	var normalized = str(desc).replace("|", "/")
	for line in normalized.split("/"):
		self.toolTip.AutoAppendTextLine(line)

	self.toolTip.ResizeToolTip()
	self.toolTip.Hide()


# uiquest.py:43 ToolTipImageBox.DestroyToolTip
func DestroyToolTip():
	self.toolTip = null


# uiquest.py:46 ToolTipImageBox.OnMouseOverIn
func OnMouseOverIn():
	if self.toolTip:
		self.toolTip.SetTop()
		self.toolTip.Show()


# uiquest.py:51 ToolTipImageBox.OnMouseOverOut
func OnMouseOverOut():
	if self.toolTip:
		self.toolTip.Hide()
