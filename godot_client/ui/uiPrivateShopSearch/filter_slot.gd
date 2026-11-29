# Port of `client/root/uiprivateshopsearch.py` class `FilterSlot` (line 60).
extends "res://ui/ui/script_window.gd"

const PRIVATESHOP_PATH = "d:/ymir work/ui/game/premium_private_shop/"

var toolTip = null
var backgroundImage = null
var applyButton = null
var removeButton = null
var titleText = null
var config = null
var questionDialog = null
var orig_x = 0
var orig_y = 0


# uiprivateshopsearch.py:61 FilterSlot.__init__
func _init(parent, x, y):
	super._init()
	self.toolTip = uiToolTip.ToolTip.new()
	self.toolTip.HideToolTip()

	self.backgroundImage = ui.ImageBox.new()
	self.backgroundImage.SetParent(self)
	self.backgroundImage.LoadImage(PRIVATESHOP_PATH + "filter_slot.sub")
	self.backgroundImage.Show()

	self.applyButton = ui.Button_.new()
	self.applyButton.SetParent(self)
	self.applyButton.SetPosition(150, 5)
	self.applyButton.SetUpVisual(PRIVATESHOP_PATH + "mini_accept_button_default.sub")
	self.applyButton.SetOverVisual(PRIVATESHOP_PATH + "mini_accept_button_over.sub")
	self.applyButton.SetDownVisual(PRIVATESHOP_PATH + "mini_accept_button_down.sub")
	self.applyButton.SetEvent(Callable(self, "OnApplyFilter"))
	self.applyButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("APPLY"))
	self.applyButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.applyButton.Show()

	self.removeButton = ui.Button_.new()
	self.removeButton.SetParent(self)
	self.removeButton.SetPosition(167, 5)
	self.removeButton.SetUpVisual(PRIVATESHOP_PATH + "mini_cancel_button_default.sub")
	self.removeButton.SetOverVisual(PRIVATESHOP_PATH + "mini_cancel_button_over.sub")
	self.removeButton.SetDownVisual(PRIVATESHOP_PATH + "mini_cancel_button_down.sub")
	self.removeButton.SetEvent(Callable(self, "OnRemoveFilter"))
	self.removeButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("REMOVE"))
	self.removeButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.removeButton.Show()

	self.titleText = ui.TextLine_.new()
	self.titleText.SetParent(self)
	self.titleText.SetPosition(9, 9)
	self.titleText.SetVerticalAlignCenter()
	self.titleText.Show()

	self.config = null
	self.questionDialog = null
	self.orig_x = x
	self.orig_y = y

	self.SetParent(parent)
	self.SetParentProxy(parent)
	self.SetPosition(x, y)
	self.SetSize(self.backgroundImage.GetWidth(), self.backgroundImage.GetHeight())


# uiprivateshopsearch.py:113 FilterSlot.SetTitle
func SetTitle(title):
	self.titleText.SetText(str(title))


# uiprivateshopsearch.py:116 FilterSlot.GetTitle
func GetTitle():
	return self.titleText.GetText()


# uiprivateshopsearch.py:119 FilterSlot.SetConfiguration
func SetConfiguration(p_config):
	self.config = p_config


# uiprivateshopsearch.py:122 FilterSlot.GetConfiguration
func GetConfiguration():
	return self.config


# uiprivateshopsearch.py:125 FilterSlot.OnApplyFilter
func OnApplyFilter():
	var qd = uiCommon.QuestionDialog.new()
	qd.SetText(str(localeInfo.Get("PRIVATE_SHOP_SEARCH_APPLY_FILTER_QUESTION")) % str(self.titleText.GetText()))
	qd.SetAcceptEvent(Callable(self, "OnApplyFilterAcceptEvent"))
	qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
	qd.Open()
	self.questionDialog = qd


# uiprivateshopsearch.py:134 FilterSlot.OnRemoveFilter
func OnRemoveFilter():
	var qd = uiCommon.QuestionDialog.new()
	qd.SetText(str(localeInfo.Get("PRIVATE_SHOP_SEARCH_REMOVE_FILTER_QUESTION")) % str(self.titleText.GetText()))
	qd.SetAcceptEvent(Callable(self, "OnRemoveFilterAcceptEvent"))
	qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
	qd.Open()
	self.questionDialog = qd


# uiprivateshopsearch.py:143 FilterSlot.OnApplyFilterAcceptEvent
func OnApplyFilterAcceptEvent():
	self.OnCloseQuestionDialog()
	var proxyParent = self.GetParentProxy()
	if proxyParent:
		proxyParent.ApplyFilter(self.GetConfiguration())


# uiprivateshopsearch.py:147 FilterSlot.OnRemoveFilterAcceptEvent
func OnRemoveFilterAcceptEvent():
	self.OnCloseQuestionDialog()
	var proxyParent = self.GetParentProxy()
	if proxyParent:
		proxyParent.RemoveFilter(self)


# uiprivateshopsearch.py:151 FilterSlot.OnCloseQuestionDialog
func OnCloseQuestionDialog():
	if self.questionDialog:
		self.questionDialog.Close()
		self.questionDialog = null


# uiprivateshopsearch.py:156 FilterSlot.AdjustOriginalPosition
func AdjustOriginalPosition(x = 0, y = 0):
	self.orig_x += x
	self.orig_y += y


# uiprivateshopsearch.py:160 FilterSlot.AdjustPosition
func AdjustPosition(x = 0, y = 0):
	self.SetPosition(self.orig_x + x, self.orig_y + y)


# uiprivateshopsearch.py:163 FilterSlot.__OnOverInButton
func __OnOverInButton(button):
	if not self.toolTip:
		return
	self.toolTip.ClearToolTip()
	var text = ""
	if button == "APPLY":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_APPLY_FILTER"))
	elif button == "REMOVE":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_REMOVE_FILTER"))
	self.toolTip.SetThinBoardSize(text.length() * 4 + 50, 10)
	self.toolTip.AppendTextLine(text, self.toolTip.SPECIAL_TITLE_COLOR)
	self.toolTip.ShowToolTip()


# uiprivateshopsearch.py:178 FilterSlot.__OnOverOutButton
func __OnOverOutButton():
	if self.toolTip:
		self.toolTip.HideToolTip()
