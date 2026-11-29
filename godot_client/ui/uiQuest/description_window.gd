# Port of `client/root/uiquest.py` class `DescriptionWindow` (line 232).
extends "res://ui/ui/window.gd"


var descIndex = 0


# uiquest.py:233 DescriptionWindow.__init__
func _init(idx):
	super._init("TOP_MOST")
	self.descIndex = idx


# uiquest.py:236 DescriptionWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiquest.py:238 DescriptionWindow.OnRender
func OnRender():
	event.RenderEventSet(self.descIndex)
