import chat, net, player, wndMgr, mouseModule, ui, uiToolTip, pack, datetime, app
import battlepass, uiCommon
from _weakref import proxy

import grp
import localeInfo

ROOT_PATH = "d:/ymir work/ui/game/battle_pass/"

BATTLE_PASS_PAGE_MAIN = 1
BATTLE_PASS_PAGE_MISSIONS = 2
BATTLE_PASS_PAGE_SHOP = 3

BATTLE_PASS_REWARDS_PER_PAGE = 6

BATTLE_PASS_EXP_PER_PAGE = 60000
BATTLE_PASS_EXP_PAGES = 5

BATTLE_PASS_START_TIME = 1691773200
BATTLE_PASS_END_TIME = 1694451600

def format_number(number):
	suffixes = {
		3: 'k',
		6: 'kk',
		9: 'kkk',
		12: 'kkkk'
	}

	for exponent in sorted(suffixes.keys(), reverse=True):
		if number >= 10 ** exponent:
			formatted_number = float(number) / 10 ** exponent
			if exponent == 3 and formatted_number >= 1 and formatted_number < 2:
				return '{:.1f}{}'.format(formatted_number, suffixes[exponent])

			return '{:.1f}{}'.format(formatted_number, suffixes[exponent])

	return str(number)

def unix_time_difference(start_time, end_time):
	start_dt = datetime.datetime.fromtimestamp(start_time)
	end_dt = datetime.datetime.fromtimestamp(end_time)

	# Calculate the timedelta between the two datetime objects
	timedelta = end_dt - start_dt

	# Extract days, hours, minutes, and seconds from the timedelta
	days = timedelta.days
	hours = timedelta.seconds // 3600
	minutes = (timedelta.seconds // 60) % 60
	seconds = timedelta.seconds % 60

	# Create a formatted string representation
	time_parts = []

	if days > 0:
		time_parts.append("{}Zile".format(days))
	if hours > 0:
		time_parts.append("{}Ore".format(hours))
	if minutes > 0:
		time_parts.append("{}Minute".format(minutes))
	#if seconds > 0:
	#	time_parts.append("{}Secunde".format(seconds))

	time_string = " ".join(time_parts)

	return time_string

class RenderBoxItem(ui.Window):
	class Item(ui.Window):
		def __init__(self, id, mainWindow):
			ui.Window.__init__(self)
			self.SetWindowName("RenderBoxItem")
			self.id = id
			self.baseX, self.baseY = 0, 0

			[progress, endTime, missionType] = battlepass.GetMissionProgress(id)
			[maxProgress, missionPoints, missionName] = battlepass.GetMissionInfo(id)

			self.mainWindow = mainWindow

			if missionType == 0:
				self.backGround = ui.MakeExpandedImageBox(self, "d:/ymir work/ui/game/battle_pass/missions/daily.png", 0, 0, "not_pick")
			else:
				self.backGround = ui.MakeExpandedImageBox(self, "d:/ymir work/ui/game/battle_pass/missions/weekly.png", 0, 0, "not_pick")

			self.missionImage = ui.MakeExpandedImageBox(self.backGround, "d:/ymir work/ui/game/battle_pass/missions/icons/stones.png", 3, 3, "not_pick")
			self.missionImage.SetScale(0.8, 0.8)

			self.missionTitle = ui.MakeTextLineNew(self.backGround, 52, 2, missionName)
			if maxProgress == 0:
				self.missionTitle.SetText("Missing Mission {}".format(id))
			self.missionCount = ui.MakeTextLineNew(self.backGround, 100, 27, "{} / {}".format(format_number(progress), format_number(maxProgress)))
			self.missionCount.SetHorizontalAlignCenter()
			self.missionCount.SetOutline()

			self.rewardStars = ui.MakeTextLineNew(self.backGround, 180, 27, str(missionPoints))
			self.rewardStars.SetHorizontalAlignCenter()
			self.rewardStars.SetOutline()

			self.tooltipItem = uiToolTip.ItemToolTip()
			self.tooltipItem.Hide()
			
		def __del__(self):
			ui.Window.__del__(self)

			self.baseX, self.baseY = 0, 0

			self.mainWindow = None
			self.tooltipItem = None
			self.bIsSelected = False

			self.tooltipItem = None

			self.parent = None

		def SetBasePosition(self, x, y):
			self.baseX = x
			self.baseY = y

		def GetDungeonID(self):
			return self.id

		def GetBasePosition(self):
			return (self.baseX, self.baseY)

		def Show(self):
			ui.Window.Show(self)

		def OnRender(self):
			xList, yList = self.parent.GetGlobalPosition()
			widthList, heightList = self.parent.GetWidth(), self.parent.GetHeight()	

			texts = [self.missionCount, self.rewardStars, self.missionTitle]
			for text in texts:
				if text:
					xText, yText = text.GetGlobalPosition()
					wText, hText = text.GetTextSize()
					
					if yText < yList or (yText + hText > yList + self.parent.GetHeight()):
						text.Hide()
					else:
						text.Show()


					
		def SetParent(self, parent):
			ui.Window.SetParent(self, parent)
			self.parent = proxy(parent)

		def OnUpdate(self):
			[progress, endTime, missionType] = battlepass.GetMissionProgress(self.id)
			[maxProgress, missionPoints, missionName] = battlepass.GetMissionInfo(self.id)

			self.missionCount.SetText("{} / {}".format(format_number(progress), format_number(maxProgress)))


	def __init__(self):
		ui.Window.__init__(self)
		self.SetWindowName("ListBoxMissions")
		self.itemList = []

		self.selectedDungeon = 0

	def __del__(self):
		ui.Window.__del__(self)

		self.itemList = []

		self.selectedDungeon = 0
		self.globalParent = None

	def SetGlobalParent(self, parent):
		self.globalParent = proxy(parent)

	def OnScroll(self, scrollPos):
		totalHeight = 0
		for itemH in self.itemList:
			totalHeight += itemH.GetHeight()

		totalHeight -= self.GetHeight()

		for i in xrange(len(self.itemList)):
			x, y = self.itemList[i].GetLocalPosition()
			xB, yB = self.itemList[i].GetBasePosition()
			setPos = yB - int(scrollPos * totalHeight)
			self.itemList[i].SetPosition(xB, setPos)

	def AppendWindow(self, itemHeight, id, mainWindow):
		item = self.Item(id, mainWindow)
		item.SetParent(self)
		item.SetSize(self.GetWidth(), itemHeight)

		if len(self.itemList) == 0:
			item.SetPosition(0, 0)
			item.SetBasePosition(0, 0)
		else:
			x, y = self.itemList[-1].GetLocalPosition()
			item.SetPosition(0, y + self.itemList[-1].GetHeight())
			item.SetBasePosition(0, y + self.itemList[-1].GetHeight())

		item.Show()
		self.itemList.append(item)

	def ClearRenderBox(self):
		for items in xrange(len(self.itemList)):
			self.itemList[items].Hide()
			self.itemList[items].Destroy()

		self.itemList = []

class BattlePassWindow(ui.ScriptWindow):
	def __init__(self):
		ui.ScriptWindow.__init__(self)

		self.tab = 0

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

		self.isShowingLocked = False

		self.isInitiated = False

		self.questionDialog = None

		self.BpToolTip = None

		self.tooltipItem = uiToolTip.ItemToolTip()
		self.tooltipItem.Hide()

		self.__LoadWindow()

	def __del__(self):
		ui.ScriptWindow.__del__(self)

		self.freeTabs = []
		self.premiumTabs = []

		self.freeSlots = []
		self.premiumSlots = []

		self.mainPages = []
		self.mainIndex = 0		

		self.freeSlotsLocked = []
		self.premiumSlotsLocked = []

		self.pageTexts = []

		self.dailyMissionList = None
		self.weeklyMissions = None

		self.tooltipItem = None

		self.isInitiated = False

		self.isShowingLocked = False

		self.questionDialog = None

		self.exp = 0
		self.isPremium = 0

		self.missionDict = {}

	def __LoadWindow(self):
		try:
			PythonScriptLoader = ui.PythonScriptLoader()
			PythonScriptLoader.LoadScriptFile(self, "UIScript/battlepasswindow.py")
			self.GetChild("TitleBar").SetCloseEvent(ui.__mem_func__(self.Close))

		except:
			import exception
			exception.Abort("TestWindow.__LoadWindow.LoadObject")

		self.tabDict = {
			BATTLE_PASS_PAGE_MAIN					: self.GetChild("board_01"),
			BATTLE_PASS_PAGE_MISSIONS				: self.GetChild("board_02"),
			BATTLE_PASS_PAGE_SHOP					: self.GetChild("board_03"),
		}

		self.tabButtonDict = {
			BATTLE_PASS_PAGE_MAIN					: self.GetChild("Tab_Button_01"),
			BATTLE_PASS_PAGE_MISSIONS				: self.GetChild("Tab_Button_02"),
			BATTLE_PASS_PAGE_SHOP					: self.GetChild("Tab_Button_03"),
		}

		self.tabDictImages = {
			BATTLE_PASS_PAGE_MAIN					: self.GetChild("board_01_window"),
			BATTLE_PASS_PAGE_MISSIONS				: self.GetChild("board_02_window"),
			BATTLE_PASS_PAGE_SHOP					: self.GetChild("board_03_window"),
		}

		self.dailyMissions = self.GetChild("window_daily")
		self.weeklyMissions = self.GetChild("window_weekly")

		self.scrollbarDaily = self.GetChild("ItemScrollbardaily")
		self.scrollbarWeekly = self.GetChild("ItemScrollbarweekly")

		self.BPinfo = self.GetChild("BpInfo")

		self.BPinfo.SetEvent(ui.__mem_func__(self.ShowInfo), "MOUSE_OVER_IN")
		self.BPinfo.SetEvent(ui.__mem_func__(self.HideInfo), "MOUSE_OVER_OUT")

		self.BpToolTip = uiToolTip.ToolTip()

		self.scrollbarDaily.SetScrollEvent(ui.__mem_func__(self.OnScrollDaily))
		self.scrollbarWeekly.SetScrollEvent(ui.__mem_func__(self.OnScrollWeekly))

		self.dailyMissionList = RenderBoxItem()
		self.dailyMissionList.SetParent(self.dailyMissions)
		self.dailyMissionList.SetGlobalParent(self)
		self.dailyMissionList.SetPosition(0, 0)
		self.dailyMissionList.SetSize(250, 200)
		self.dailyMissionList.Show()

		self.weeklyMissionsList = RenderBoxItem()
		self.weeklyMissionsList.SetParent(self.weeklyMissions)
		self.weeklyMissionsList.SetGlobalParent(self)
		self.weeklyMissionsList.SetPosition(0, 0)
		self.weeklyMissionsList.SetSize(250, 200)
		self.weeklyMissionsList.Show()

		for tab in self.tabButtonDict:
			self.tabButtonDict[tab].SetEvent(ui.__mem_func__(self.SetState), tab)

		for x in xrange(BATTLE_PASS_REWARDS_PER_PAGE):

			self.freeTabs.append(self.GetChild("bg_free_0{}".format(x + 1))) 
			self.premiumTabs.append(self.GetChild("bg_premium_0{}".format(x + 1))) 

			self.freeSlots.append(self.GetChild("slot_free_0{}".format(x + 1))) 
			self.premiumSlots.append(self.GetChild("slot_premium_0{}".format(x + 1)))

			self.freeSlots[x].SetOverInItemEvent(lambda slotNumber, type=x: self.__OverInResultItem(slotNumber, type))
			self.freeSlots[x].SetOverOutItemEvent(ui.__mem_func__(self.__OverOutItem))

			self.premiumSlots[x].SetOverInItemEvent(lambda slotNumber, type=x: self.__OverInResultItemPremium(slotNumber, type))
			self.premiumSlots[x].SetOverOutItemEvent(ui.__mem_func__(self.__OverOutItem))

			self.freeSlotsLocked.append(self.GetChild("status_free_0{}".format(x + 1))) 
			self.premiumSlotsLocked.append(self.GetChild("status_premium_0{}".format(x + 1)))	

		for slot in self.freeSlots:
			slot.ClearSlot(0)

		for slot in self.premiumSlots:
			slot.ClearSlot(0)

		for x in xrange(5):
			self.mainPages.append(self.GetChild("page_{}".format(x)))
			self.pageTexts.append(self.GetChild("text_{}".format(x)))

			self.mainPages[x].SetToggleDownEvent(lambda arg=x: self.SetMainPageIndex(arg))
			self.mainPages[x].SetToggleUpEvent(lambda arg=x: self.SetMainPageIndex(arg))

		self.GetChild("ContentButton").SetEvent(ui.__mem_func__(self.OnContentButton))
		self.GetChild("ContentButtonUnlock").SetEvent(ui.__mem_func__(self.OnContentButtonUnlock))
		self.mainPages[0].Down()

		#self.SetCenterPosition()
		wndMgr.SetOutlineFlag(False)		

		questionDialog = uiCommon.QuestionDialog2()
		questionDialog.SetText1("Esti sigur ca vrei sa selectezi aceasta optiune?")
		questionDialog.SetText2("O sa-ti activezi versiunea premium!")
		questionDialog.SetAcceptEvent(lambda arg = True: self.__AnswerSelectIncrease(arg))
		questionDialog.SetCancelEvent(lambda arg = False: self.__AnswerSelectIncrease(arg))
		questionDialog.Hide()

		self.questionDialog = questionDialog

		self.SetState(BATTLE_PASS_PAGE_MAIN)
		self.SetMainPageIndex(0)
		#self.RefreshGlobal()

	def Close(self):
		self.Hide()

		if self.questionDialog:
			self.questionDialog.Close()

	def Destroy(self):
		self.ClearDictionary()

		if self.questionDialog:
			self.questionDialog.Close()

		self.freeTabs = []
		self.premiumTabs = []

		self.freeSlots = []
		self.premiumSlots = []

		self.mainPages = []
		self.mainIndex = 0

	def Open(self):
		if player.GetStatus(player.LEVEL) < 30:
			chat.AppendChat(chat.CHAT_TYPE_INFO, "Trebuie sa ai nivelul 30 pentru a putea accesa Battle Pass-ul!")
			return
		self.Show()
		if self.isInitiated == False:
			net.SendChatPacket("/battle_pass open 1")
			self.isInitiated = True

	def __AnswerSelectIncrease(self, answer):
		if answer == True:
			net.SendChatPacket("/battle_pass premium 1")

		self.questionDialog.Hide()

	def OnContentButton(self):
		self.isContentOpen = True
		self.GetChild("content_locked").Hide()

	def OnPressEscapeKey(self):
		self.Close()
		return True

	def SetState(self, stateKey):
		if stateKey == 3:
			return
		
		self.state = stateKey
		
		for (tabKey, tabButton) in self.tabButtonDict.items():
			if stateKey!=tabKey:
				tabButton.SetUp()

		for tabValue in self.tabDict.itervalues():
			tabValue.Hide()
			
		for tabValue in self.tabDictImages.itervalues():
			tabValue.Hide()

		self.tabDict[stateKey].Show()
		self.tabDictImages[stateKey].Show()
		self.RefreshGlobal()

	def SetMainPageIndex(self, index):
		self.ClearMainPage()

		self.mainIndex = index

		for items in range(len(self.mainPages)):
			self.mainPages[items].SetUp()
			self.pageTexts[items].SetPackedFontColor(0xFFa1a1a1)

		self.pageTexts[index].SetPackedFontColor(0xFFe5bf93)

		self.mainPages[index].Down()
		self.RefreshMainPage()

	def OnContentButtonUnlock(self):
		self.questionDialog.Show()
		self.questionDialog.SetTop()

	def RefreshMainPage(self):
		try:
			self.GetChild("content_locked").Show()
			if self.isPremium == 1:
				self.GetChild("content_locked").Hide()

			# Calculate the remaining experience points on the last page
			remaining_exp = (self.exp // BATTLE_PASS_EXP_PER_PAGE) % BATTLE_PASS_REWARDS_PER_PAGE

			# Calculate the completed missions
			
			actual_mission = self.exp // 60000

			if self.mainIndex < actual_mission:
				for bg in self.freeTabs:
					bg.LoadImage(ROOT_PATH + "main/slot_free_completed.png")

				for bg in self.freeSlotsLocked:
					bg.LoadImage(ROOT_PATH + "main/completed.png")

				if self.isPremium == 1:
					for bg in self.premiumSlotsLocked:
						bg.LoadImage(ROOT_PATH + "main/completed.png")

					for bg in self.premiumTabs:
						bg.LoadImage(ROOT_PATH + "main/slot_premium_completed.png")

				self.GetChild("ExpGauge").SetPercentage(1, 1)

			if actual_mission > self.mainIndex:
				pass

			if actual_mission == self.mainIndex:
				unlockedPages = self.exp / 10000
				startingPoint = actual_mission * 6

				totalToUnlock = unlockedPages - startingPoint

				self.GetChild("ExpGauge").SetPercentage(self.exp - actual_mission * 60000, (actual_mission + 1) * 60000 - actual_mission * 60000)
				#self.GetChild("ExpGauge").SetPercentage(1, 1)

				for x in xrange(totalToUnlock):
					self.freeTabs[x].LoadImage(ROOT_PATH + "main/slot_free_completed.png")
					self.freeSlotsLocked[x].LoadImage(ROOT_PATH + "main/completed.png")

					if self.isPremium == 1:
						self.premiumTabs[x].LoadImage(ROOT_PATH + "main/slot_premium_completed.png")
						self.premiumSlotsLocked[x].LoadImage(ROOT_PATH + "main/completed.png")

			for itemSlot in xrange(len(self.freeSlots)):
				freeItemsDict = battlepass.GetRewardsFree()
				premiumItemsDict = battlepass.GetRewardsPremium()

				itemCount = 0
				if freeItemsDict[self.mainIndex * 6 + itemSlot]["count"] >= 2:
					itemCount = freeItemsDict[self.mainIndex * 6 + itemSlot]["count"]
				self.freeSlots[itemSlot].SetItemSlot(0, freeItemsDict[self.mainIndex * 6 + itemSlot]["vnum"], itemCount)

				itemCount = 0
				if premiumItemsDict[self.mainIndex * 6 + itemSlot]["count"] >= 2:
					itemCount = premiumItemsDict[self.mainIndex * 6 + itemSlot]["count"]
				self.premiumSlots[itemSlot].SetItemSlot(0, premiumItemsDict[self.mainIndex * 6 + itemSlot]["vnum"], itemCount)
		except:
			pass	

	def ClearMainPage(self):
		for slot in self.freeSlots:
			slot.ClearSlot(0)

		for slot in self.premiumSlots:
			slot.ClearSlot(0)

		for bg in self.freeTabs:
			bg.LoadImage(ROOT_PATH + "main/slot_free.png")

		for bg in self.premiumTabs:
			bg.LoadImage(ROOT_PATH + "main/slot_premium.png")

		for bg in self.freeSlotsLocked:
			bg.LoadImage(ROOT_PATH + "main/locked.png")

		for bg in self.premiumSlotsLocked:
			bg.LoadImage(ROOT_PATH + "main/locked.png")

		self.GetChild("ExpGauge").SetPercentage(0, 1)

	def OnUpdate(self):
		current_time = app.GetGlobalTimeStamp()
		self.GetChild("ContentButtonUnlock").Hide()
		self.GetChild("Premium").Hide()
		if self.isPremium:
			self.GetChild("Premium").Show()
		else:
			self.GetChild("ContentButtonUnlock").Show()


		if current_time > BATTLE_PASS_END_TIME:
			self.GetChild("expPoints").SetText("Expired")
			self.GetChild("battlePassEnd").SetText("Battlepass expired")
			self.GetChild("timeGauge").SetPercentage(1, 1)
			self.GetChild("battlePoints").SetPercentage(0, 1)
			self.GetChild("premiumPoints").SetText("0")
		else:		
			self.GetChild("battlePassEnd").SetText("{}".format(unix_time_difference(app.GetGlobalTimeStamp(), BATTLE_PASS_END_TIME)))
			actual_level = self.exp // 10000

			self.GetChild("premiumPoints").SetText("{}".format(actual_level))
			self.GetChild("battlePoints").SetPercentage(0, 30)

			self.GetChild("expPoints").SetText("{} / {}".format(self.exp, (actual_level + 1) * 10000))
			self.GetChild("timeGauge").SetPercentage(app.GetGlobalTimeStamp() - BATTLE_PASS_START_TIME, BATTLE_PASS_END_TIME - BATTLE_PASS_START_TIME)

	def OnScrollDaily(self):
		if self.scrollbarDaily:
			self.dailyMissionList.OnScroll(self.scrollbarDaily.GetPos())

	def OnScrollWeekly(self):
		if self.scrollbarWeekly:
			self.weeklyMissionsList.OnScroll(self.scrollbarWeekly.GetPos())

	def RefreshGlobal(self):
		self.missionDict = battlepass.GetMissions()

		self.scrollbarDaily.SetPos(0)
		self.scrollbarWeekly.SetPos(0)

		self.ClearMainPage()

		self.dailyMissionList.ClearRenderBox()
		self.weeklyMissionsList.ClearRenderBox()

		[exp, premium] = battlepass.GetPlayerInfo(0)

		self.exp = exp
		self.isPremium = premium

		dailyCount = 0
		weeklyCount = 0

		for mission in self.missionDict:
			mission_id = mission['id']
			mission_type = mission['type']

			if mission_type == 0:
				self.dailyMissionList.AppendWindow(50, mission_id, self)
				dailyCount = dailyCount + 1
			else:
				self.weeklyMissionsList.AppendWindow(50, mission_id, self)
				weeklyCount = weeklyCount + 1

		self.scrollbarDaily.SetContentHeight(160 + dailyCount * 9.4)
		self.scrollbarWeekly.SetContentHeight(160 + weeklyCount * 9.4)

		self.RefreshMainPage()

	def RefreshLocal(self):
		[exp, premium] = battlepass.GetPlayerInfo(0)

		self.exp = exp
		self.isPremium = premium

		self.RefreshMainPage()		

	def __OverInResultItem(self, slotIndex, index):
		if self.tooltipItem:		
			self.tooltipItem.ClearToolTip()
			
			itemIndex = self.freeSlots[index].GetItemIndex(0)
			if itemIndex:
				self.tooltipItem.AddItemData(itemIndex, [0, 0, 0, 0, 0, 0])
				self.tooltipItem.ShowToolTip()

	def __OverInResultItemPremium(self, slotIndex, index):
		if self.tooltipItem:		
			self.tooltipItem.ClearToolTip()
			
			itemIndex = self.premiumSlots[index].GetItemIndex(0)
			if itemIndex:
				self.tooltipItem.AddItemData(itemIndex, [0, 0, 0, 0, 0, 0])
				self.tooltipItem.ShowToolTip()

	def __OverOutItem(self):
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()		


	def ShowInfo(self):
		self.BpToolTip.ClearToolTip()
		#self.BpToolTip.AutoAppendTextLine(localeInfo.BATTLEPASS_INFO, grp.GenerateColor(0.9490, 0.9058, 0.7568, 1.0))
		self.BpToolTip.ShowToolTip()

	def HideInfo(self):
		self.BpToolTip.HideToolTip()

