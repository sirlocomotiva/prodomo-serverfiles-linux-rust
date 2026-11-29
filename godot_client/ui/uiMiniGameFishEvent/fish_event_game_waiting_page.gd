# Port of `client/root/uiminigamefishevent.py` class `FishEventGameWaitingPage` (line 22).
extends "res://ui/ui/script_window.gd"


# uiminigamefishevent.py:23 FishEventGameWaitingPage.DescriptionBox
class DescriptionBox extends ui.Window_:
	var descIndex: int = -1

	# uiminigamefishevent.py:24 DescriptionBox.__init__
	func _init():
		super._init()
		self.descIndex = -1

	# uiminigamefishevent.py:27 DescriptionBox.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uiminigamefishevent.py:29 DescriptionBox.SetIndex
	func SetIndex(index):
		self.descIndex = index

	# uiminigamefishevent.py:31 DescriptionBox.OnRender
	func OnRender():
		event.RenderEventSet(self.descIndex)


var isLoaded: int = 0
var wndMiniGameFish = null
var descIndex: int = -1
var descY: int = 0
var titleBar = null
var gameStartButton = null
var descBoard = null
var prevButton = null
var nextButton = null
var descriptionBox = null


# uiminigamefishevent.py:34 FishEventGameWaitingPage.__init__
func _init(p_wndMiniGameFish):
	if not p_wndMiniGameFish:
		push_error("wndMiniGameFish parameter must be set to MiniGameFish")
		return

	super._init()
	self.isLoaded = 0
	self.SetWindowName("FishEventGameWaitingPage")
	self.wndMiniGameFish = p_wndMiniGameFish

	self.descIndex = -1
	self.descY = 0

	self.__LoadWindow()


# uiminigamefishevent.py:51 FishEventGameWaitingPage.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiminigamefishevent.py:54 FishEventGameWaitingPage.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/minigamefisheventwaitingpage.py")

	self.titleBar = self.GetChild("titlebar")
	self.gameStartButton = self.GetChild("game_start_button")
	self.descBoard = self.GetChild("desc_board")
	self.prevButton = self.GetChild("prev_button")
	self.nextButton = self.GetChild("next_button")

	self.titleBar.SetCloseEvent(Callable(self, "Close"))
	self.gameStartButton.SetEvent(Callable(self, "__ClickStartButton"))

	self.prevButton.SetEvent(Callable(self, "PrevDescriptionPage"))
	self.nextButton.SetEvent(Callable(self, "NextDescriptionPage"))

	self.descriptionBox = DescriptionBox.new()
	self.descriptionBox.SetParent(self.descBoard)
	self.descriptionBox.Show()

	self.CreateDescription()


# uiminigamefishevent.py:86 FishEventGameWaitingPage.Show
func Show():
	if self.descriptionBox:
		self.descriptionBox.Show()

	super.Show()


# uiminigamefishevent.py:92 FishEventGameWaitingPage.CreateDescription
func CreateDescription():
	event.ClearEventSet(self.descIndex)
	self.descIndex = event.RegisterEventSet(uiScriptLocale.Get("FISH_EVENT_DESC_FILE_NAME"))
	event.SetRestrictedCount(self.descIndex, 60)
	event.SetVisibleLineCount(self.descIndex, 8)
	event.Skip(self.descIndex)


# uiminigamefishevent.py:99 FishEventGameWaitingPage.Close
func Close():
	if self.descriptionBox:
		self.descriptionBox.Hide()

	super.Hide()


# uiminigamefishevent.py:105 FishEventGameWaitingPage.Destroy
func Destroy():
	self.isLoaded = 0
	self.ClearDictionary()

	self.descIndex = -1
	self.titleBar = null
	self.descriptionBox = null
	self.descY = 0


# uiminigamefishevent.py:114 FishEventGameWaitingPage.__ClickStartButton
func __ClickStartButton():
	if self.wndMiniGameFish:
		if self.wndMiniGameFish.wndGamePage:
			self.wndMiniGameFish.wndGamePage.Show()
			self.Close()


# uiminigamefishevent.py:120 FishEventGameWaitingPage.PrevDescriptionPage
func PrevDescriptionPage():
	if UiUtil.eq(true, event.IsWait(self.descIndex)):
		if event.GetVisibleStartLine(self.descIndex) - 8 >= 0:
			event.SetVisibleStartLine(self.descIndex, event.GetVisibleStartLine(self.descIndex) - 8)
			event.Skip(self.descIndex)
	else:
		event.Skip(self.descIndex)


# uiminigamefishevent.py:128 FishEventGameWaitingPage.NextDescriptionPage
func NextDescriptionPage():
	if UiUtil.eq(true, event.IsWait(self.descIndex)):
		event.SetVisibleStartLine(self.descIndex, event.GetVisibleStartLine(self.descIndex) + 8)
		event.Skip(self.descIndex)
	else:
		event.Skip(self.descIndex)


# uiminigamefishevent.py:135 FishEventGameWaitingPage.OnUpdate
func OnUpdate():
	var pos = self.descBoard.GetGlobalPosition()
	var xposEventSet = pos[0]
	var yposEventSet = pos[1]
	event.UpdateEventSet(self.descIndex, xposEventSet + 7, -(yposEventSet + 7 + self.descY))
	self.descriptionBox.SetIndex(self.descIndex)


# uiminigamefishevent.py:140 FishEventGameWaitingPage.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
