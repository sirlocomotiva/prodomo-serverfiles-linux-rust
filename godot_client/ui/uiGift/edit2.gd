# Port of `client/root/uigift.py` class `Edit2` (line 251).
extends "res://ui/ui/edit_line.gd"

var imageSlot
var main


# uigift.py:252 Edit2.__init__
func _init(parent, text, x, y, width, height, number = false, slot = 2, max_len = 12):
	super._init()
	self.imageSlot = ui.MakeImageBox(parent, "d:/ymir work/ui/public/Parameter_Slot_0" + str(slot) + ".sub", x, y)
	self.SetText(text)
	self.main = text
	self.SetMax(max_len)
	self.SetUserMax(max_len)
	self.SetParent(self.imageSlot)
	if number:
		self.SetNumberMode()
	self.SetSize(width, height)
	self.SetPosition(5, 2)
	self.Show()


# uigift.py:266 Edit2.GetText
func GetText():
	var res = super.GetText()
	if res == "":
		return ""
	else:
		return res


# uigift.py:273 Edit2.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uigift.py:276 Edit2.OnSetFocus
func OnSetFocus():
	super.OnSetFocus()
	if super.GetText() == self.main:
		self.SetText("")


# uigift.py:281 Edit2.OnKillFocus
func OnKillFocus():
	super.OnKillFocus()
	if super.GetText() == "":
		self.SetText(self.main)
