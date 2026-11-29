# Port of `client/root/uicards.py` class `CardsInfoWindow` (line 15).
extends "res://ui/ui/script_window.gd"


# uicards.py:16 CardsInfoWindow.DescriptionBox
class DescriptionBox extends ui.Window_:
	var descIndex: int = 0

	# uicards.py:17 DescriptionBox.__init__
	func _init():
		super._init()
		self.descIndex = 0

	# uicards.py:20 DescriptionBox.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uicards.py:22 DescriptionBox.SetIndex
	func SetIndex(index):
		self.descIndex = index

	# uicards.py:24 DescriptionBox.OnRender
	func OnRender():
		event.RenderEventSet(self.descIndex)


var descIndex: int = 0
var scrollPos = 0
var safemode = 1
var questionDialog = null
var titleBar = null
var textBoard = null
var scrollBar = null
var checkButton = null
var checkButton2 = null
var startButton = null
var descriptionBox = null


# uicards.py:26 CardsInfoWindow.__init__
func _init():
	super._init()
	self.LoadWindow()
	self.descIndex = 0
	self.scrollPos = 0
	self.safemode = 1
	self.questionDialog = null


# uicards.py:34 CardsInfoWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uicards.py:37 CardsInfoWindow.LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/minigamerumiwaitingpage.py")

	self.titleBar = self.GetChild("titlebar")
	self.textBoard = self.GetChild("desc_board")
	self.scrollBar = self.GetChild("scrollbar")
	self.checkButton = self.GetChild("check_image")
	self.checkButton2 = self.GetChild("confirm_check_button")
	self.startButton = self.GetChild("game_start_button")

	self.titleBar.SetCloseEvent(Callable(self, "__OnCloseButtonClick"))
	self.scrollBar.SetPos(0.0)
	self.scrollBar.SetScrollEvent(Callable(self, "OnScroll"))
	self.checkButton.SetEvent(Callable(self, "__OnSafeMode"))
	self.checkButton2.SetEvent(Callable(self, "__OnSafeMode"))
	self.startButton.SetEvent(Callable(self, "__OnStartQuestion"))


# uicards.py:65 CardsInfoWindow.Destroy
func Destroy():
	self.ClearDictionary()
	self.titleBar = null
	self.textBoard = null
	self.descriptionBox = null
	self.scrollPos = null
	self.safemode = null
	self.questionDialog = null


# uicards.py:74 CardsInfoWindow.Open
func Open():
	self.__SetDescriptionEvent()
	self.__CreateDescriptionBox()
	self.scrollBar.SetPos(0.0)
	self.Show()


# uicards.py:80 CardsInfoWindow.Close
func Close():
	event.ClearEventSet(self.descIndex)
	self.descIndex = 0
	self.Hide()


# uicards.py:85 CardsInfoWindow.__OnStartQuestion
func __OnStartQuestion():
	var qd = uiCommon.QuestionDialog2.new()
	qd.SetText1(str(localeInfo.Get("MINI_GAME_RUMI_START_QUESTION")) % [30000, 1])
	qd.SetText2(localeInfo.Get("MINI_GAME_RUMI_START_QUESTION2"))
	qd.SetAcceptEvent(Callable(self, "__OnStart"))
	qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
	qd.Open()
	self.questionDialog = qd


# uicards.py:94 CardsInfoWindow.OnCloseQuestionDialog
func OnCloseQuestionDialog():
	if self.questionDialog:
		self.questionDialog.Close()

	self.questionDialog = null


# uicards.py:100 CardsInfoWindow.__OnStart
func __OnStart():
	self.OnCloseQuestionDialog()
	self.Close()
	net.SendChatPacket("/cards o " + str(self.safemode))


# uicards.py:105 CardsInfoWindow.__OnSafeMode
func __OnSafeMode():
	if self.safemode == 0:
		self.safemode = 1
		self.checkButton.Show()
	else:
		self.checkButton.Hide()
		self.safemode = 0


# uicards.py:113 CardsInfoWindow.OnUpdate
func OnUpdate():
	var pos = self.textBoard.GetGlobalPosition()
	var xposEventSet = pos[0]
	var yposEventSet = pos[1]
	event.UpdateEventSet(self.descIndex, xposEventSet + 7, -(yposEventSet + 7 - (int(self.scrollPos) * 16)))
	self.descriptionBox.SetIndex(self.descIndex)


# uicards.py:118 CardsInfoWindow.OnScroll
func OnScroll():
	var pos = self.scrollBar.GetPos()
	var line_diff = event.GetLineCount(self.descIndex) - 18
	if line_diff > 0:
		self.scrollPos = floor(float(pos) / (1.0 / float(line_diff)) + 0.001)
	else:
		self.scrollPos = 0
	event.SetVisibleStartLine(self.descIndex, int(self.scrollPos))
	event.Skip(self.descIndex)


# uicards.py:125 CardsInfoWindow.__SetDescriptionEvent
func __SetDescriptionEvent():
	self.descIndex = event.RegisterEventSet(uiScriptLocale.Get("CARDS_DESC"))
	event.SetRestrictedCount(self.descIndex, 100)
	event.SetVisibleLineCount(self.descIndex, 18)


# uicards.py:131 CardsInfoWindow.__CreateDescriptionBox
func __CreateDescriptionBox():
	self.descriptionBox = DescriptionBox.new()
	self.descriptionBox.SetParent(self.textBoard)
	self.descriptionBox.Show()


# uicards.py:136 CardsInfoWindow.__OnCloseButtonClick
func __OnCloseButtonClick():
	self.Close()


# uicards.py:139 CardsInfoWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
