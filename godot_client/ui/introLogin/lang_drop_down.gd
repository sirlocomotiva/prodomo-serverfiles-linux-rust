# Port of `client/root/intrologin.py` class `LangDropDown` (line 49).
#
# `self.OnMouseLeftButtonDown = self.ChangeState` and the same on the slot and the text replace
# the handlers on those instances. The port defines OnMouseLeftButtonDown on this class and sets
# the children's mouse-down events, which Window's own OnMouseLeftButtonDown calls (ui.py:375).
extends "res://ui/ui/window.gd"

## intrologin.py:50 LangDropDown.State
class State:
	const EXPANDED = 0
	const COLLAPSED = 1

var __dropItem
var __state
var event
var slot
var text
var langFlag
var leftButtonImg
var badgeText


# intrologin.py:54 LangDropDown.__init__
func _init():
	super()
	self.__dropItem = []
	self.__state = State.COLLAPSED
	self.event = null
	self.__LoadWindow()


# intrologin.py:64 LangDropDown.__LoadWindow
func __LoadWindow():
	self.slot = ui.BoxedBoard.new()
	self.slot.SetParent(self)
	self.slot.SetSize(105, 26)
	self.slot.Show()

	self.text = ui.TextLine_.new()
	self.text.SetParent(self.slot)
	self.text.SetFontName(localeInfo.Get("UI_DEF_FONT_LARGE"))
	self.text.SetPosition(24, 0)
	self.text.SetVerticalAlignCenter()
	self.text.SetWindowVerticalAlignCenter()
	self.text.SetText("curr")
	self.text.SetOutline()
	self.text.Show()

	self.langFlag = ui.ImageBox.new()
	self.langFlag.SetParent(self.slot)
	self.langFlag.SetPosition(3, 9)
	self.langFlag.Show()

	self.leftButtonImg = ui.ImageBox.new()
	self.leftButtonImg.SetParent(self.slot)
	self.leftButtonImg.LoadImage("icon/emoji/key_lclick.tga")
	self.leftButtonImg.SetPosition(20, 5)
	self.leftButtonImg.SetWindowHorizontalAlignRight()
	self.leftButtonImg.Show()

	self.badgeText = ui.TextLine_.new()
	self.badgeText.SetParent(self.slot)
	self.badgeText.SetFontName(localeInfo.Get("UI_DEF_FONT_LARGE"))
	self.badgeText.SetPosition(-58, 5)
	self.badgeText.SetOutline()
	self.badgeText.SetText("Language: ")
	self.badgeText.Show()

	# self.OnMouseLeftButtonDown = self.ChangeState: this class's OnMouseLeftButtonDown.
	self.slot.SetMouseLeftButtonDownEvent(self.ChangeState)
	self.text.SetMouseLeftButtonDownEvent(self.ChangeState)

	var lang_name = {
		"hu": "Hungary",
		"pl": "Polonia",
		"cz": "Cehia",
		"de": "Germania",
		"ro": "Romania",
		"tr": "Turkey",
		"es": "Spania",
		"en": "England",
		"pt": "Portugal",
		"it": "Italy",
	}

	var lang_tab: Array = localeInfo.Get("lang_tab")
	for i in range(len(lang_tab)):
		var lang = lang_tab[i]
		var slot_ = ui.BoxedBoard.new()
		slot_.SetParent(self)
		slot_.SetSize(105, 26)
		slot_.Hide()

		var text_ = ui.TextLine_.new()
		text_.SetParent(slot_)
		text_.SetFontName(localeInfo.Get("UI_DEF_FONT_LARGE"))
		text_.SetPosition(24, 0)
		text_.SetVerticalAlignCenter()
		text_.SetWindowVerticalAlignCenter()
		text_.SetText(lang_name[lang])
		text_.SetOutline()
		text_.Hide()

		var langFlag_ = ui.ImageBox.new()
		langFlag_.SetParent(slot_)
		langFlag_.SetPosition(3, 9)
		langFlag_.LoadImage("d:/ymir work/ui/game/flag/%s.tga" % str(lang))
		langFlag_.Hide()

		slot_.SetMouseLeftButtonDownEvent(self.__OnClickSlot, i)
		text_.SetMouseLeftButtonDownEvent(self.__OnClickSlot, i)

		self.__dropItem.append([slot_, text_, langFlag_])
	self.text.SetText(lang_name[app.GetLoca()])
	self.langFlag.LoadImage("d:/ymir work/ui/game/flag/%s.tga" % str(app.GetLoca()))
	self.ChangeState(true)


# intrologin.py:100 `self.OnMouseLeftButtonDown = self.ChangeState`
func OnMouseLeftButtonDown():
	self.ChangeState()


# intrologin.py:150 LangDropDown.ChangeState
func ChangeState(onLoad = false):
	if self.__state == State.EXPANDED or onLoad:
		for item_ in self.__dropItem:
			item_[0].Hide()
			item_[1].Hide()
			item_[2].Hide()
		self.SetSize(self.slot.GetWidth(), self.slot.GetHeight())
		self.__state = State.COLLAPSED
	elif self.__state == State.COLLAPSED:
		var height = self.slot.GetHeight()
		for item_ in self.__dropItem:
			item_[0].Show()
			item_[0].SetPosition(0, height)
			item_[1].Show()
			item_[2].Show()
			height += item_[0].GetHeight()
		self.SetSize(self.slot.GetWidth(), height)
		self.__state = State.EXPANDED


# intrologin.py:169 LangDropDown.SetEvent
func SetEvent(event_):
	self.event = event_


# intrologin.py:172 LangDropDown.__OnClickSlot
func __OnClickSlot(index):
	if self.event:
		self.event.call(index)


# intrologin.py:176 LangDropDown.Close.
# Defect (latent, harmless): `self.text.SetText = ""` and `self.badgeText.SetText = ""` assign a
# string over the two TextLines' SetText method instead of calling it; nothing calls SetText on
# them afterwards and both are hidden on the next lines, so a player sees nothing. The port
# leaves the two statements out (a GDScript object's method cannot be assigned).
func Close():
	self.Hide()
	self.slot.Hide()
	self.text.Hide()
	self.badgeText.Hide()
	for item_ in self.__dropItem:
		item_[0].Hide()
		item_[1].Hide()
