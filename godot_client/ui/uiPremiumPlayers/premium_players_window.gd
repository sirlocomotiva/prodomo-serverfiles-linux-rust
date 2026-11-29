# Port of `client/root/uipremiumplayers.py` class `PremiumPlayersWindow` (line 20).
extends "res://ui/ui/script_window.gd"


var dialog_question
var tooltip_item
var interface
var board
var thinBoard
var statusValue
var starCheck
var timeBox
var activateButton
var listButton
var confirmButton
var dropDownButton
var dropUpButton
var timeValue
var timeGauge
var timeGaugeFull
var facilityContent
var activateBoard
var wndItem


# uipremiumplayers.py:21 PremiumPlayersWindow.__init__
func _init():
	super._init()
	self.dialog_question = uiCommon.QuestionDialog.new()
	self.tooltip_item = uiToolTip.ItemToolTip.new()
	if self.tooltip_item:
		self.tooltip_item.Hide()
	self.interface = null


# uipremiumplayers.py:29 PremiumPlayersWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uipremiumplayers.py:32 PremiumPlayersWindow.Destroy
func Destroy():
	self.ClearDictionary()


# uipremiumplayers.py:35 PremiumPlayersWindow.LoadWindow
func LoadWindow():
	ui.UILayoutLoader.new().LoadScriptFile(self, "uiscript/premiumplayerswindow.py")

	self.board = self.GetChild("board")
	self.board.SetCloseEvent(Callable(self, "Close"))
	self.thinBoard = self.GetChild("ThinBoard")
	self.statusValue = self.GetChild("StatusValue")
	self.starCheck = self.GetChild("StarCheck")
	self.timeBox = self.GetChild("TimeBox")

	self.activateButton = self.GetChild("ActivateButton")
	self.activateButton.SetEvent(Callable(self, "__OnClickActivateButton"))
	self.listButton = self.GetChild("ListButton")
	self.listButton.SetEvent(Callable(self, "__OnClickListButton"))
	self.confirmButton = self.GetChild("ConfirmButton")
	self.confirmButton.SetEvent(Callable(self, "__OnClickConfirmButton"))

	self.dropDownButton = self.GetChild("DropDownButton")
	self.dropDownButton.SAFE_SetEvent(Callable(self, "__OnClickDropButton"), true)
	self.dropUpButton = self.GetChild("DropUpButton")
	self.dropUpButton.SAFE_SetEvent(Callable(self, "__OnClickDropButton"), false)
	self.dropUpButton.Hide()

	self.timeValue = self.GetChild("TimeValue")
	self.timeGauge = self.GetChild("TimeGauge")
	self.timeGaugeFull = self.GetChild("TimeGaugeFull")
	self.timeGauge.Hide()

	self.facilityContent = self.GetChild("FacilityContent")
	self.facilityContent.Hide()

	self.activateBoard = self.GetChild("ActivateBoard")
	self.activateBoard.Hide()

	self.wndItem = self.GetChild("ItemSlot")
	self.wndItem.SetOverInItemEvent(Callable(self, "__OnOverInItem"))
	self.wndItem.SetOverOutItemEvent(Callable(self, "__OnOverOutItem"))

	for index in range(uiPremiumPlayers.reqDict.size()):
		self.wndItem.SetItemSlot(index, uiPremiumPlayers.reqDict[index], 1)


# uipremiumplayers.py:85 PremiumPlayersWindow.__OnClickListButton
func __OnClickListButton():
	constInfo.PREMIUM_PLAYERS_RANKING_LIST = []
	player.SendPremiumPlayersListRequest()


# uipremiumplayers.py:89 PremiumPlayersWindow.__OnOverInItem
func __OnOverInItem(slot_index):
	if self.tooltip_item == null:
		return
	self.tooltip_item.ClearToolTip()
	self.tooltip_item.AddItemData(uiPremiumPlayers.reqDict[slot_index], 0, 0, 0, player.INVENTORY)


# uipremiumplayers.py:93 PremiumPlayersWindow.__OnOverOutItem
func __OnOverOutItem():
	if self.tooltip_item:
		self.tooltip_item.Hide()


# uipremiumplayers.py:96 PremiumPlayersWindow.__OnClickActivateButton
func __OnClickActivateButton():
	if self.activateBoard.IsShow():
		self.activateBoard.Hide()
	else:
		self.activateBoard.Show()


# uipremiumplayers.py:102 PremiumPlayersWindow.__OnClickConfirmButton
func __OnClickConfirmButton():
	if self.dialog_question == null:
		return
	self.dialog_question.SetWidth(320)
	self.dialog_question.SetText(str(uiScriptLocale.Get("PREMIUM_PLAYERS_ACTIVATE_BOARD_CONFIRM_NOTICE")))
	self.dialog_question.SetAcceptEvent(Callable(self, "__RequestConfirmButton").bind(true))
	self.dialog_question.SetCancelEvent(Callable(self, "__RequestConfirmButton").bind(false))
	self.dialog_question.Open()


# uipremiumplayers.py:109 PremiumPlayersWindow.__RequestConfirmButton
func __RequestConfirmButton(isConfirm):
	if isConfirm:
		player.SendPremiumPlayersActivateRequest()

		if self.dialog_question:
			self.dialog_question.Hide()
		if self.activateBoard:
			self.activateBoard.Hide()
	else:
		if self.dialog_question:
			self.dialog_question.Hide()


# uipremiumplayers.py:121 PremiumPlayersWindow.__GetPageSize
func __GetPageSize():
	var WINDOW_WIDTH = 250
	var WINDOW_HEIGHT = 112

	var THINBOARD_WIDTH = 229
	var THINBOARD_HEIGHT = 70

	if uiPremiumPlayers.IsPremium():
		WINDOW_HEIGHT = WINDOW_HEIGHT + 12
		THINBOARD_HEIGHT = THINBOARD_HEIGHT + 12
	if self.dropUpButton.IsShow():
		WINDOW_HEIGHT = WINDOW_HEIGHT + 105
		THINBOARD_HEIGHT = THINBOARD_HEIGHT + 105
	if self.activateBoard.IsShow():
		WINDOW_WIDTH = WINDOW_WIDTH + 160

	return [WINDOW_WIDTH, WINDOW_HEIGHT, THINBOARD_WIDTH, THINBOARD_HEIGHT]


# uipremiumplayers.py:139 PremiumPlayersWindow.__OnClickDropButton
func __OnClickDropButton(isDropDown):
	if isDropDown:
		self.facilityContent.Show()
		self.dropDownButton.Hide()
		self.dropUpButton.Show()
	else:
		self.facilityContent.Hide()
		self.dropDownButton.Show()
		self.dropUpButton.Hide()


# uipremiumplayers.py:149 PremiumPlayersWindow.__ArrangeElementsAndSetValues
func __ArrangeElementsAndSetValues():
	if uiPremiumPlayers.IsPremium():
		self.statusValue.SetText(str(uiScriptLocale.Get("PREMIUM_PLAYERS_STATUS_ACTIVE")))
		self.starCheck.LoadImage(uiPremiumPlayers.PATH + "star_active.png")
		self.timeBox.LoadImage(uiPremiumPlayers.PATH + "box_empty_large.png")
		self.activateButton.Hide()
		self.listButton.Show()
		self.timeGauge.Show()
	else:
		self.statusValue.SetText(str(uiScriptLocale.Get("PREMIUM_PLAYERS_STATUS_INACTIVE")))
		self.starCheck.LoadImage(uiPremiumPlayers.PATH + "star_inactive.png")
		self.timeBox.LoadImage(uiPremiumPlayers.PATH + "box_empty.png")
		self.activateButton.Show()
		self.listButton.Hide()
		self.timeGauge.Hide()

	if self.facilityContent.IsShow():
		self.timeBox.SetPosition(3, 150)
	else:
		self.timeBox.SetPosition(3, 45)

	var sz = self.__GetPageSize()
	self.SetSize(sz[0], sz[1])
	self.board.SetSize(250, sz[1])
	self.thinBoard.SetSize(sz[2], sz[3])


# uipremiumplayers.py:175 PremiumPlayersWindow.__GetTime
func __GetTime():
	var remainTime = player.GetPremiumTime() - app.GetGlobalTimeStamp()
	if remainTime <= 0:
		return 0
	return remainTime


# uipremiumplayers.py:182 PremiumPlayersWindow.BindInterfaceClass
func BindInterfaceClass(p_interface):
	self.interface = p_interface


# uipremiumplayers.py:185 PremiumPlayersWindow.OnUpdate
func OnUpdate():
	self.__ArrangeElementsAndSetValues()
	if uiPremiumPlayers.IsPremium():
		self.timeValue.SetText(str(uiScriptLocale.Get("PREMIUM_PLAYERS_TIME_VALUE_ACTIVE")) % uiPremiumPlayers.TimeFormat(self.__GetTime()))
		self.timeGaugeFull.SetPercentage(self.__GetTime(), 2592000)
	else:
		self.timeValue.SetText(str(uiScriptLocale.Get("PREMIUM_PLAYERS_TIME_VALUE_INACTIVE")))


# uipremiumplayers.py:193 PremiumPlayersWindow.Open
func Open():
	self.Show()


# uipremiumplayers.py:196 PremiumPlayersWindow.Close
func Close():
	self.Hide()


# uipremiumplayers.py:199 PremiumPlayersWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
