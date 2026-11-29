# Port of `client/root/uiguild.py` class `CheckBox` (line 558).
extends "res://ui/ui/image_box.gd"

const MouseReflector = preload("res://ui/uiGuild/mouse_reflector.gd")

var mouseReflector = null
var Enable = true
var image = null
var event = null


# uiguild.py:559 CheckBox.__init__
func _init(parent, x, y, ev, filename = "d:/ymir work/ui/public/Parameter_Slot_01.sub"):
	super._init()
	self.SetParent(parent)
	self.SetPosition(x, y)
	self.LoadImage(filename)

	self.mouseReflector = MouseReflector.new(self)
	self.mouseReflector.SetSize(self.GetWidth(), self.GetHeight())

	var img = ui.MakeImageBox(self, "d:/ymir work/ui/public/check_image.sub", 0, 0)
	img.AddFlag("not_pick")
	img.SetWindowHorizontalAlignCenter()
	img.SetWindowVerticalAlignCenter()
	img.Hide()
	self.Enable = true
	self.image = img
	self.event = ev
	self.Show()

	self.mouseReflector.UpdateRect()


# uiguild.py:583 CheckBox.SetCheck
func SetCheck(flag):
	if flag:
		self.image.Show()
	else:
		self.image.Hide()


# uiguild.py:589 CheckBox.Disable
func Disable():
	self.Enable = false


# uiguild.py:592 CheckBox.OnMouseOverIn
func OnMouseOverIn():
	if not self.Enable:
		return
	self.mouseReflector.Show()


# uiguild.py:597 CheckBox.OnMouseOverOut
func OnMouseOverOut():
	if not self.Enable:
		return
	self.mouseReflector.Hide()


# uiguild.py:602 CheckBox.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	if not self.Enable:
		return
	self.mouseReflector.Down()


# uiguild.py:607 CheckBox.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if not self.Enable:
		return
	self.mouseReflector.Up()
	if self.event:
		self.event.call()
