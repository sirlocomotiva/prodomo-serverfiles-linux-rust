# Port of `client/root/uiguild.py` class `MouseReflector` (line 482).
extends "res://ui/ui/window.gd"


var width = 0
var height = 0
var isDown = false


# uiguild.py:483 MouseReflector.__init__
func _init(parent):
	super._init()
	self.SetParent(parent)
	self.AddFlag("not_pick")
	self.width = 0
	self.height = 0
	self.isDown = false


# uiguild.py:490 MouseReflector.Down
func Down():
	self.isDown = true


# uiguild.py:493 MouseReflector.Up
func Up():
	self.isDown = false


# uiguild.py:496 MouseReflector.OnRender
func OnRender():
	if self.isDown:
		grp.SetColor(ui.WHITE_COLOR)
	else:
		grp.SetColor(ui.HALF_WHITE_COLOR)

	var pos = self.GetGlobalPosition()
	grp.RenderBar(pos[0] + 2, pos[1] + 2, self.GetWidth() - 4, self.GetHeight() - 4)
