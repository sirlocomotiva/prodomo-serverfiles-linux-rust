# Port of `client/root/uiguild.py` class `CommentSlot` (line 639).
extends "res://ui/ui/window.gd"

const TEXT_LIMIT = 35

var slotImage = null
var slotSimpleText = null
var bar = null
var slotFullText = null
var text_len = 0


# uiguild.py:643 CommentSlot.__init__
func _init():
	super._init()

	self.slotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/Parameter_Slot_06.sub", 0, 0)
	self.slotImage.AddFlag("not_pick")

	self.slotSimpleText = ui.MakeTextLine(self)
	self.slotSimpleText.SetPosition(2, 0)
	if localeInfo.IsARABIC():
		self.slotSimpleText.SetWindowHorizontalAlignCenter()
		self.slotSimpleText.SetHorizontalAlignCenter()
	else:
		self.slotSimpleText.SetWindowHorizontalAlignLeft()
		self.slotSimpleText.SetHorizontalAlignLeft()

	self.bar = ui.SlotBar.new()
	self.bar.SetParent(self)
	self.bar.AddFlag("not_pick")
	self.bar.Hide()

	self.slotFullText = ui.MakeTextLine(self)
	self.slotFullText.SetPosition(2, 0)
	self.slotFullText.SetWindowHorizontalAlignLeft()
	self.slotFullText.SetHorizontalAlignLeft()

	self.SetSize(self.slotImage.GetWidth(), self.slotImage.GetHeight())
	self.text_len = 0


# uiguild.py:672 CommentSlot.SetText
func SetText(text):
	self.text_len = len(text)
	if self.text_len > TEXT_LIMIT:
		var limitText = grpText.GetSplitingTextLine(text, TEXT_LIMIT - 3, 0)
		self.slotSimpleText.SetText(limitText + "...")
		self.bar.SetSize(self.text_len * 6 + 5, 17)
	else:
		self.slotSimpleText.SetText(text)

	self.slotFullText.SetText(text)
	self.slotFullText.SetPosition(2, 0)
	self.slotFullText.Hide()


# uiguild.py:686 CommentSlot.OnMouseOverIn
func OnMouseOverIn():
	if self.text_len > TEXT_LIMIT:
		self.bar.Show()
		self.slotFullText.Show()


# uiguild.py:691 CommentSlot.OnMouseOverOut
func OnMouseOverOut():
	if self.text_len > TEXT_LIMIT:
		self.bar.Hide()
		self.slotFullText.Hide()
