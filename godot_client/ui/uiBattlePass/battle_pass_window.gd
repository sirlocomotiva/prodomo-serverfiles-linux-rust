# Port of `client/root/uibattlepass.py` class `BattlePassWindow` (line 212).
extends "res://ui/ui/script_window.gd"

var tab
var state
var freeTabs
var premiumTabs
var freeSlots
var premiumSlots
var freeSlotsLocked
var premiumSlotsLocked
var mainPages
var mainIndex
var pageTexts
var exp
var isPremium
var isShowingLocked
var isInitiated
var isContentOpen
var questionDialog
var BpToolTip
var tooltipItem
var tabDict
var tabButtonDict
var tabDictImages
var dailyMissions
var weeklyMissions
var scrollbarDaily
var scrollbarWeekly
var BPinfo
var dailyMissionList
var weeklyMissionsList
var missionDict


# uibattlepass.py:213 BattlePassWindow.__init__
func _init():
	super._init()

	self.tab = 0
	self.state = 0

	self.freeTabs = []
	self.premiumTabs = []

	self.freeSlots = []
	self.premiumSlots = []

	self.freeSlotsLocked = []
	self.premiumSlotsLocked = []

	self.mainPages = []
	self.mainIndex = 0

	self.pageTexts = []

	self.exp = 0
	self.isPremium = 0

	self.isShowingLocked = false
	self.isInitiated = false
	self.isContentOpen = false

	self.questionDialog = null
	self.BpToolTip = null
	self.missionDict = {}

	self.tooltipItem = uiToolTip.ItemToolTip.new()
	if self.tooltipItem:
		self.tooltipItem.Hide()

	self.__LoadWindow()


# uibattlepass.py:249 BattlePassWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		self.freeTabs = []
		self.premiumTabs = []
		self.freeSlots = []
		self.premiumSlots = []
		self.mainPages = []
		self.mainIndex = 0
		self.freeSlotsLocked = []
		self.premiumSlotsLocked = []
		self.pageTexts = []
		self.dailyMissionList = null
		self.weeklyMissions = null
		self.tooltipItem = null
		self.isInitiated = false
		self.isShowingLocked = false
		self.questionDialog = null
		self.exp = 0
		self.isPremium = 0
		self.missionDict = {}


# uibattlepass.py:282 BattlePassWindow.__LoadWindow
func __LoadWindow():
	var layoutLoader = ui.UILayoutLoader.new()
	layoutLoader.LoadScriptFile(self, "UIScript/battlepasswindow.py")
	self.GetChild("TitleBar").SetCloseEvent(Callable(self, "Close"))

	self.tabDict = {
		uiBattlePass.BATTLE_PASS_PAGE_MAIN: self.GetChild("board_01"),
		uiBattlePass.BATTLE_PASS_PAGE_MISSIONS: self.GetChild("board_02"),
		uiBattlePass.BATTLE_PASS_PAGE_SHOP: self.GetChild("board_03"),
	}

	self.tabButtonDict = {
		uiBattlePass.BATTLE_PASS_PAGE_MAIN: self.GetChild("Tab_Button_01"),
		uiBattlePass.BATTLE_PASS_PAGE_MISSIONS: self.GetChild("Tab_Button_02"),
		uiBattlePass.BATTLE_PASS_PAGE_SHOP: self.GetChild("Tab_Button_03"),
	}

	self.tabDictImages = {
		uiBattlePass.BATTLE_PASS_PAGE_MAIN: self.GetChild("board_01_window"),
		uiBattlePass.BATTLE_PASS_PAGE_MISSIONS: self.GetChild("board_02_window"),
		uiBattlePass.BATTLE_PASS_PAGE_SHOP: self.GetChild("board_03_window"),
	}

	self.dailyMissions = self.GetChild("window_daily")
	self.weeklyMissions = self.GetChild("window_weekly")

	self.scrollbarDaily = self.GetChild("ItemScrollbardaily")
	self.scrollbarWeekly = self.GetChild("ItemScrollbarweekly")

	self.BPinfo = self.GetChild("BpInfo")
	self.BPinfo.SetEvent(Callable(self, "ShowInfo"), "MOUSE_OVER_IN")
	self.BPinfo.SetEvent(Callable(self, "HideInfo"), "MOUSE_OVER_OUT")

	self.BpToolTip = uiToolTip.ToolTip.new()

	self.scrollbarDaily.SetScrollEvent(Callable(self, "OnScrollDaily"))
	self.scrollbarWeekly.SetScrollEvent(Callable(self, "OnScrollWeekly"))

	self.dailyMissionList = uiBattlePass.RenderBoxItem.new()
	self.dailyMissionList.SetParent(self.dailyMissions)
	self.dailyMissionList.SetGlobalParent(self)
	self.dailyMissionList.SetPosition(0, 0)
	self.dailyMissionList.SetSize(250, 200)
	self.dailyMissionList.Show()

	self.weeklyMissionsList = uiBattlePass.RenderBoxItem.new()
	self.weeklyMissionsList.SetParent(self.weeklyMissions)
	self.weeklyMissionsList.SetGlobalParent(self)
	self.weeklyMissionsList.SetPosition(0, 0)
	self.weeklyMissionsList.SetSize(250, 200)
	self.weeklyMissionsList.Show()

	for tab_key in self.tabButtonDict.keys():
		self.tabButtonDict[tab_key].SetEvent(Callable(self, "SetState"), tab_key)

	for x in range(uiBattlePass.BATTLE_PASS_REWARDS_PER_PAGE):
		self.freeTabs.append(self.GetChild("bg_free_0%d" % (x + 1)))
		self.premiumTabs.append(self.GetChild("bg_premium_0%d" % (x + 1)))

		self.freeSlots.append(self.GetChild("slot_free_0%d" % (x + 1)))
		self.premiumSlots.append(self.GetChild("slot_premium_0%d" % (x + 1)))

		self.freeSlots[x].SetOverInItemEvent(Callable(self, "__OverInResultItem").bind(x))
		self.freeSlots[x].SetOverOutItemEvent(Callable(self, "__OverOutItem"))

		self.premiumSlots[x].SetOverInItemEvent(Callable(self, "__OverInResultItemPremium").bind(x))
		self.premiumSlots[x].SetOverOutItemEvent(Callable(self, "__OverOutItem"))

		self.freeSlotsLocked.append(self.GetChild("status_free_0%d" % (x + 1)))
		self.premiumSlotsLocked.append(self.GetChild("status_premium_0%d" % (x + 1)))

	for slot in self.freeSlots:
		slot.ClearSlot(0)

	for slot in self.premiumSlots:
		slot.ClearSlot(0)

	for x in range(5):
		self.mainPages.append(self.GetChild("page_%d" % x))
		self.pageTexts.append(self.GetChild("text_%d" % x))

		self.mainPages[x].SetToggleDownEvent(Callable(self, "SetMainPageIndex").bind(x))
		self.mainPages[x].SetToggleUpEvent(Callable(self, "SetMainPageIndex").bind(x))

	self.GetChild("ContentButton").SetEvent(Callable(self, "OnContentButton"))
	self.GetChild("ContentButtonUnlock").SetEvent(Callable(self, "OnContentButtonUnlock"))
	self.mainPages[0].Down()

	wndMgr.SetOutlineFlag(false)

	var qd = uiCommon.QuestionDialog2.new()
	qd.SetText1("Esti sigur ca vrei sa selectezi aceasta optiune?")
	qd.SetText2("O sa-ti activezi versiunea premium!")
	qd.SetAcceptEvent(Callable(self, "__AnswerSelectIncrease").bind(true))
	qd.SetCancelEvent(Callable(self, "__AnswerSelectIncrease").bind(false))
	qd.Hide()
	self.questionDialog = qd

	self.SetState(uiBattlePass.BATTLE_PASS_PAGE_MAIN)
	self.SetMainPageIndex(0)


# uibattlepass.py:392 BattlePassWindow.Close
func Close():
	self.Hide()

	if self.questionDialog:
		self.questionDialog.Close()


# uibattlepass.py:398 BattlePassWindow.Destroy
func Destroy():
	self.ClearDictionary()

	if self.questionDialog:
		self.questionDialog.Close()

	self.freeTabs = []
	self.premiumTabs = []

	self.freeSlots = []
	self.premiumSlots = []

	self.mainPages = []
	self.mainIndex = 0


# uibattlepass.py:413 BattlePassWindow.Open
func Open():
	if player.GetStatus(player.LEVEL) < 30:
		chat.AppendChat(chat.CHAT_TYPE_INFO, "Trebuie sa ai nivelul 30 pentru a putea accesa Battle Pass-ul!")
		return
	self.Show()
	if UiUtil.eq(self.isInitiated, false):
		net.SendChatPacket("/battle_pass open 1")
		self.isInitiated = true


# uibattlepass.py:422 BattlePassWindow.__AnswerSelectIncrease
func __AnswerSelectIncrease(answer):
	if UiUtil.eq(answer, true):
		net.SendChatPacket("/battle_pass premium 1")

	if self.questionDialog:
		self.questionDialog.Hide()


# uibattlepass.py:428 BattlePassWindow.OnContentButton
func OnContentButton():
	self.isContentOpen = true
	self.GetChild("content_locked").Hide()


# uibattlepass.py:432 BattlePassWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uibattlepass.py:436 BattlePassWindow.SetState
func SetState(stateKey):
	if stateKey == 3:
		return

	self.state = stateKey

	for tabKey in self.tabButtonDict.keys():
		if stateKey != tabKey:
			self.tabButtonDict[tabKey].SetUp()

	for tabValue in self.tabDict.values():
		tabValue.Hide()

	for tabValue in self.tabDictImages.values():
		tabValue.Hide()

	self.tabDict[stateKey].Show()
	self.tabDictImages[stateKey].Show()
	self.RefreshGlobal()


# uibattlepass.py:456 BattlePassWindow.SetMainPageIndex
func SetMainPageIndex(index):
	self.ClearMainPage()

	self.mainIndex = index

	for i in range(self.mainPages.size()):
		self.mainPages[i].SetUp()
		self.pageTexts[i].SetPackedFontColor(0xFFa1a1a1)

	self.pageTexts[index].SetPackedFontColor(0xFFe5bf93)

	self.mainPages[index].Down()
	self.RefreshMainPage()


# uibattlepass.py:470 BattlePassWindow.OnContentButtonUnlock
func OnContentButtonUnlock():
	if self.questionDialog:
		self.questionDialog.Show()
		self.questionDialog.SetTop()


# uibattlepass.py:474 BattlePassWindow.RefreshMainPage
func RefreshMainPage():
	self.GetChild("content_locked").Show()
	if self.isPremium == 1:
		self.GetChild("content_locked").Hide()

	var actual_mission = int(self.exp) / 60000

	if self.mainIndex < actual_mission:
		for bg in self.freeTabs:
			bg.LoadImage(uiBattlePass.ROOT_PATH + "main/slot_free_completed.png")

		for bg in self.freeSlotsLocked:
			bg.LoadImage(uiBattlePass.ROOT_PATH + "main/completed.png")

		if self.isPremium == 1:
			for bg in self.premiumSlotsLocked:
				bg.LoadImage(uiBattlePass.ROOT_PATH + "main/completed.png")

			for bg in self.premiumTabs:
				bg.LoadImage(uiBattlePass.ROOT_PATH + "main/slot_premium_completed.png")

		self.GetChild("ExpGauge").SetPercentage(1, 1)

	if actual_mission == self.mainIndex:
		var unlockedPages = int(self.exp) / 10000
		var startingPoint = actual_mission * 6
		var totalToUnlock = unlockedPages - startingPoint

		self.GetChild("ExpGauge").SetPercentage(self.exp - actual_mission * 60000, (actual_mission + 1) * 60000 - actual_mission * 60000)

		for x in range(mini(totalToUnlock, self.freeTabs.size())):
			self.freeTabs[x].LoadImage(uiBattlePass.ROOT_PATH + "main/slot_free_completed.png")
			self.freeSlotsLocked[x].LoadImage(uiBattlePass.ROOT_PATH + "main/completed.png")

			if self.isPremium == 1:
				self.premiumTabs[x].LoadImage(uiBattlePass.ROOT_PATH + "main/slot_premium_completed.png")
				self.premiumSlotsLocked[x].LoadImage(uiBattlePass.ROOT_PATH + "main/completed.png")

	var freeItemsDict = battlepass.GetRewardsFree()
	var premiumItemsDict = battlepass.GetRewardsPremium()
	for itemSlot in range(self.freeSlots.size()):
		var reward_idx = self.mainIndex * 6 + itemSlot
		if freeItemsDict != null and reward_idx < freeItemsDict.size():
			var itemCount = 0
			if freeItemsDict[reward_idx]["count"] >= 2:
				itemCount = freeItemsDict[reward_idx]["count"]
			self.freeSlots[itemSlot].SetItemSlot(0, freeItemsDict[reward_idx]["vnum"], itemCount)

		if premiumItemsDict != null and reward_idx < premiumItemsDict.size():
			var itemCount = 0
			if premiumItemsDict[reward_idx]["count"] >= 2:
				itemCount = premiumItemsDict[reward_idx]["count"]
			self.premiumSlots[itemSlot].SetItemSlot(0, premiumItemsDict[reward_idx]["vnum"], itemCount)


# uibattlepass.py:534 BattlePassWindow.ClearMainPage
func ClearMainPage():
	for slot in self.freeSlots:
		slot.ClearSlot(0)

	for slot in self.premiumSlots:
		slot.ClearSlot(0)

	for bg in self.freeTabs:
		bg.LoadImage(uiBattlePass.ROOT_PATH + "main/slot_free.png")

	for bg in self.premiumTabs:
		bg.LoadImage(uiBattlePass.ROOT_PATH + "main/slot_premium.png")

	for bg in self.freeSlotsLocked:
		bg.LoadImage(uiBattlePass.ROOT_PATH + "main/locked.png")

	for bg in self.premiumSlotsLocked:
		bg.LoadImage(uiBattlePass.ROOT_PATH + "main/locked.png")

	self.GetChild("ExpGauge").SetPercentage(0, 1)


# uibattlepass.py:555 BattlePassWindow.OnUpdate
func OnUpdate():
	var current_time = app.GetGlobalTimeStamp()
	self.GetChild("ContentButtonUnlock").Hide()
	self.GetChild("Premium").Hide()
	if self.isPremium:
		self.GetChild("Premium").Show()
	else:
		self.GetChild("ContentButtonUnlock").Show()

	if current_time > uiBattlePass.BATTLE_PASS_END_TIME:
		self.GetChild("expPoints").SetText("Expired")
		self.GetChild("battlePassEnd").SetText("Battlepass expired")
		self.GetChild("timeGauge").SetPercentage(1, 1)
		self.GetChild("battlePoints").SetPercentage(0, 1)
		self.GetChild("premiumPoints").SetText("0")
	else:
		self.GetChild("battlePassEnd").SetText("%s" % uiBattlePass.unix_time_difference(app.GetGlobalTimeStamp(), uiBattlePass.BATTLE_PASS_END_TIME))
		var actual_level = int(self.exp) / 10000

		self.GetChild("premiumPoints").SetText("%d" % actual_level)
		self.GetChild("battlePoints").SetPercentage(0, 30)

		self.GetChild("expPoints").SetText("%s / %d" % [str(self.exp), (actual_level + 1) * 10000])
		self.GetChild("timeGauge").SetPercentage(app.GetGlobalTimeStamp() - uiBattlePass.BATTLE_PASS_START_TIME, uiBattlePass.BATTLE_PASS_END_TIME - uiBattlePass.BATTLE_PASS_START_TIME)


# uibattlepass.py:582 BattlePassWindow.OnScrollDaily
func OnScrollDaily():
	if self.scrollbarDaily:
		self.dailyMissionList.OnScroll(self.scrollbarDaily.GetPos())


# uibattlepass.py:586 BattlePassWindow.OnScrollWeekly
func OnScrollWeekly():
	if self.scrollbarWeekly:
		self.weeklyMissionsList.OnScroll(self.scrollbarWeekly.GetPos())


# uibattlepass.py:590 BattlePassWindow.RefreshGlobal
func RefreshGlobal():
	self.missionDict = battlepass.GetMissions()

	self.scrollbarDaily.SetPos(0)
	self.scrollbarWeekly.SetPos(0)

	self.ClearMainPage()

	self.dailyMissionList.ClearRenderBox()
	self.weeklyMissionsList.ClearRenderBox()

	var pinfo = battlepass.GetPlayerInfo(0)
	self.exp = pinfo[0]
	self.isPremium = pinfo[1]

	var dailyCount = 0
	var weeklyCount = 0

	if self.missionDict != null:
		for mission in self.missionDict:
			var mission_id = mission["id"]
			var mission_type = mission["type"]

			if mission_type == 0:
				self.dailyMissionList.AppendWindow(50, mission_id, self)
				dailyCount = dailyCount + 1
			else:
				self.weeklyMissionsList.AppendWindow(50, mission_id, self)
				weeklyCount = weeklyCount + 1

	self.scrollbarDaily.SetContentHeight(160 + dailyCount * 9.4)
	self.scrollbarWeekly.SetContentHeight(160 + weeklyCount * 9.4)

	self.RefreshMainPage()


# uibattlepass.py:626 BattlePassWindow.RefreshLocal
func RefreshLocal():
	var pinfo = battlepass.GetPlayerInfo(0)
	self.exp = pinfo[0]
	self.isPremium = pinfo[1]

	self.RefreshMainPage()


# uibattlepass.py:634 BattlePassWindow.__OverInResultItem
func __OverInResultItem(_slotIndex, index):
	if self.tooltipItem:
		self.tooltipItem.ClearToolTip()

		var itemIndex = self.freeSlots[index].GetItemIndex(0)
		if itemIndex:
			self.tooltipItem.AddItemData(itemIndex, [0, 0, 0, 0, 0, 0])
			self.tooltipItem.ShowToolTip()


# uibattlepass.py:643 BattlePassWindow.__OverInResultItemPremium
func __OverInResultItemPremium(_slotIndex, index):
	if self.tooltipItem:
		self.tooltipItem.ClearToolTip()

		var itemIndex = self.premiumSlots[index].GetItemIndex(0)
		if itemIndex:
			self.tooltipItem.AddItemData(itemIndex, [0, 0, 0, 0, 0, 0])
			self.tooltipItem.ShowToolTip()


# uibattlepass.py:652 BattlePassWindow.__OverOutItem
func __OverOutItem():
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()


# uibattlepass.py:657 BattlePassWindow.ShowInfo
func ShowInfo():
	if self.BpToolTip:
		self.BpToolTip.ClearToolTip()
		self.BpToolTip.ShowToolTip()


# uibattlepass.py:662 BattlePassWindow.HideInfo
func HideInfo():
	if self.BpToolTip:
		self.BpToolTip.HideToolTip()
