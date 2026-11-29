# Port of `client/root/uiguild.py` class `EditableTextSlot` (line 506).
extends "res://ui/ui/image_box.gd"

const MouseReflector = preload("res://ui/uiGuild/mouse_reflector.gd")

var mouseReflector = null
var Enable = true
var textLine = null
var event = null
var arg = 0


# uiguild.py:507 EditableTextSlot.__init__
func _init(parent, x, y):
	super._init()
	self.SetParent(parent)
	self.SetPosition(x, y)
	self.LoadImage("d:/ymir work/ui/public/Parameter_Slot_02.sub")

	self.mouseReflector = MouseReflector.new(self)
	self.mouseReflector.SetSize(self.GetWidth(), self.GetHeight())

	self.Enable = true
	self.textLine = ui.MakeTextLine(self)
	self.event = func(_a = null): return null
	self.arg = 0
	self.Show()

	self.mouseReflector.UpdateRect()


# uiguild.py:527 EditableTextSlot.SetText
func SetText(text):
	self.textLine.SetText(text)


# uiguild.py:530 EditableTextSlot.SetEvent
func SetEvent(ev, ...args):
	self.event = ev
	self.arg = args[0] if args.size() > 0 else 0


# uiguild.py:534 EditableTextSlot.Disable
func Disable():
	self.Enable = false


# uiguild.py:537 EditableTextSlot.OnMouseOverIn
func OnMouseOverIn():
	if not self.Enable:
		return
	self.mouseReflector.Show()


# uiguild.py:542 EditableTextSlot.OnMouseOverOut
func OnMouseOverOut():
	if not self.Enable:
		return
	self.mouseReflector.Hide()


# uiguild.py:547 EditableTextSlot.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	if not self.Enable:
		return
	self.mouseReflector.Down()


# uiguild.py:552 EditableTextSlot.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if not self.Enable:
		return
	self.mouseReflector.Up()
	if self.event:
		self.event.call(self.arg)
