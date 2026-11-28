import app
import ui
import uiCommon

import event
#import ranking
import chat
import uiScriptLocale
import net
import player
import wndMgr
import localeInfo

def SecondToColonTypeHMS(seconds):
	hours, remainder = divmod(seconds, 3600)
	minutes, seconds = divmod(remainder, 60)
	return "%02d:%02d:%02d" % (hours, minutes, seconds)

class WorldBossRanking(ui.ScriptWindow):

	M2EMPIRE_ICON = {
		0 : 'd:/ymir work/ui/public/battle/empire_empty.sub',
		1 : 'd:/ymir work/ui/public/battle/empire_shinsu.sub',
		2 : 'd:/ymir work/ui/public/battle/empire_chunjo.sub',
		3 : 'd:/ymir work/ui/public/battle/empire_jinno.sub',
	}

	MAX_PAGE_BUTTON_SHOW = 5
	MAX_RANKING_PAGE = 10

	WORLD_BOSS_RANK_1_MIN = 1
	WORLD_BOSS_RANK_1_MAX = 10

	WORLD_BOSS_RANK_2_MIN = 11
	WORLD_BOSS_RANK_2_MAX = 25

	WORLD_BOSS_RANK_3_MIN = 26
	WORLD_BOSS_RANK_3_MAX = 100

	PAGE_NORMAL_TEXT_COLOR = 4294967295L
	PAGE_SELECT_TEXT_COLOR = 4283317552L

	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.Initialize()

		self.LoadWindow()

	def __del__(self):
		ui.ScriptWindow.__del__(self)
		self.Initialize()

	def LoadWindow(self):
		try:
			pyScrLoader = ui.PythonScriptLoader()
			pyScrLoader.LoadScriptFile(self, "UIScript/WorldBossRankingWindow.py")
		except:
			import exception
			exception.Abort("WorldBossRanking.LoadWindow.LoadScript")

		try:
			self.board = self.GetChild("board")

			self.page1_button = self.GetChild("page1_button")
			self.page2_button = self.GetChild("page2_button")
			self.page3_button = self.GetChild("page3_button")
			self.page4_button = self.GetChild("page4_button")
			self.page5_button = self.GetChild("page5_button")

			self.prev_button = self.GetChild("prev_button")
			self.next_button = self.GetChild("next_button")

			self.first_prev_button = self.GetChild("first_prev_button")
			self.last_next_button = self.GetChild("last_next_button")

			TempPageSlotButton = []
			TempPageSlotButton.append(self.page1_button)
			TempPageSlotButton.append(self.page2_button)
			TempPageSlotButton.append(self.page3_button)
			TempPageSlotButton.append(self.page4_button)
			TempPageSlotButton.append(self.page5_button)
			TempPageSlotButton.append(self.prev_button)
			TempPageSlotButton.append(self.next_button)
			TempPageSlotButton.append(self.first_prev_button)
			TempPageSlotButton.append(self.last_next_button)
			self.PageButtonList[0] = TempPageSlotButton

			self.my_rank_rank_text = self.GetChild("my_rank_rank_text")
			self.my_rank_name_text = self.GetChild("my_rank_name_text")
			self.my_rank_guild_name_text = self.GetChild("my_rank_guild_name_text")
			self.my_rank_empire_img = self.GetChild("my_rank_empire_img")
			self.my_rank_tier_text = self.GetChild("my_rank_tier_text")
		except:
			import exception
			exception.Abort("WorldBoss.LoadWindow.BindObject")

		try:
			self.board.SetCloseEvent(ui.__mem_func__(self.Close))

			self.page1_button.SetEvent(ui.__mem_func__(self.__OnClickPageButton), 0)
			self.page2_button.SetEvent(ui.__mem_func__(self.__OnClickPageButton), 1)
			self.page3_button.SetEvent(ui.__mem_func__(self.__OnClickPageButton), 2)
			self.page4_button.SetEvent(ui.__mem_func__(self.__OnClickPageButton), 3)
			self.page5_button.SetEvent(ui.__mem_func__(self.__OnClickPageButton), 4)

			self.prev_button.SetEvent(ui.__mem_func__(self.__PrevButton))
			self.next_button.SetEvent(ui.__mem_func__(self.__NextButton))

			self.first_prev_button.SetEvent(ui.__mem_func__(self.__FirstButton))
			self.last_next_button.SetEvent(ui.__mem_func__(self.__LastButton))
		except:
			import exception
			exception.Abort("WorldBoss.LoadWindow.BindEvent")

		try:
			yPos = 0
			for i in range(0, self.MAX_RANKING_PAGE):
				yPos = 58 + i * 23 # 5

				SlotCoverImage = ui.MakeImageBox(self,"d:/ymir work/ui/minigame/world_boss/ranking_rank_list_item.sub", 15, yPos)
				SlotCoverImage.SetAlpha(1.0)
				self.Children.append(SlotCoverImage)

				## Position
				RankSlotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/parameter_slot_00.sub", 40, yPos)
				RankSlotImage.SetAlpha(0)
				RankSlot = ui.MakeTextLine(RankSlotImage)
				RankSlot.SetHorizontalAlignRight()
				RankSlot.SetPackedFontColor(self.PAGE_NORMAL_TEXT_COLOR)
				self.Children.append(RankSlotImage)
				self.Children.append(RankSlot)

				## Player Name
				PlayerNameSlotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/parameter_slot_04.sub", 120, yPos)
				PlayerNameSlotImage.SetAlpha(0)
				PlayerNameSlot = ui.MakeTextLine(PlayerNameSlotImage)
				PlayerNameSlot.SetHorizontalAlignRight()
				PlayerNameSlot.SetPackedFontColor(self.PAGE_NORMAL_TEXT_COLOR)
				self.Children.append(PlayerNameSlotImage)
				self.Children.append(PlayerNameSlot)

				## Guild Name
				GuildNameSlotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/parameter_slot_00.sub", 255, yPos)
				GuildNameSlotImage.SetAlpha(0)
				GuildNameSlot = ui.MakeTextLine(GuildNameSlotImage)
				GuildNameSlot.SetHorizontalAlignRight()
				GuildNameSlot.SetPackedFontColor(self.PAGE_NORMAL_TEXT_COLOR)
				self.Children.append(GuildNameSlotImage)
				self.Children.append(GuildNameSlot)

				## Empire Flag
				EmpireFlagSlotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/parameter_slot_00.sub", 294, yPos + 3)
				EmpireFlagSlotImage.SetAlpha(0)
				EmpireFlagSlot = ui.MakeImageBox(EmpireFlagSlotImage, self.M2EMPIRE_ICON[0], 0, 0)
				self.Children.append(EmpireFlagSlotImage)
				self.Children.append(EmpireFlagSlot)

				## Tier
				TierSlotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/parameter_slot_01.sub", 325, yPos)
				TierSlotImage.SetAlpha(0)
				TierSlot = ui.MakeTextLine(TierSlotImage)
				TierSlot.SetHorizontalAlignCenter()
				TierSlot.SetPackedFontColor(self.PAGE_NORMAL_TEXT_COLOR)
				self.Children.append(TierSlotImage)
				self.Children.append(TierSlot)

				## Arabic Position Change
				if localeInfo.IsARABIC():
					SlotCoverImage.LeftRightReverse()
					SlotCoverImage.SetPosition(self.GetWidth() - 22 - SlotCoverImage.GetWidth(), yPos)

					RankSlotImage.SetPosition(self.GetWidth() - (23) - RankSlotImage.GetWidth(), yPos)
					PlayerNameSlotImage.SetPosition(self.GetWidth() - (77) - PlayerNameSlotImage.GetWidth(), yPos)
					GuildNameSlotImage.SetPosition(self.GetWidth() - (205) - GuildNameSlotImage.GetWidth(), yPos)
					EmpireFlagSlotImage.SetPosition(self.GetWidth() - (270) - EmpireFlagSlotImage.GetWidth(), yPos)
					TierSlotImage.SetPosition(self.GetWidth() - (357) - TierSlotImage.GetWidth(), yPos)

				RankingSlotList = []
				RankingSlotList.append(SlotCoverImage)
				RankingSlotList.append(RankSlot)
				RankingSlotList.append(PlayerNameSlot)
				RankingSlotList.append(GuildNameSlot)
				RankingSlotList.append(EmpireFlagSlot)
				RankingSlotList.append(TierSlot)

				self.ResultSlotList[i] = RankingSlotList
		except:
			import exception
			exception.Abort("WorldBoss.LoadWindow.MakeUI")

	def Initialize(self):
		self.ResultSlotList = {}
		self.PageButtonList = {}
		self.PageIndex = 0

	def Open(self):
		ui.ScriptWindow.Show(self)
		self.SetTop()

		self.__SelectPage(0)

	def Close(self):
		self.Hide()

	def __SetButton(self): pass

	def __SelectPage(self, page_index):
		RankingSize = player.GetWorldBossRankingSize()
		RankingPages = RankingSize / self.MAX_RANKING_PAGE

		if page_index <= 0:
			self.PageIndex = 0
		elif page_index >= RankingPages:
			self.PageIndex = RankingPages
		else:
			self.PageIndex = page_index

		for line, PageButton in self.PageButtonList.items():
			for i in range(0, self.MAX_PAGE_BUTTON_SHOW):
				if RankingPages >= i:
					PageButton[i].SetTextColor(self.PAGE_NORMAL_TEXT_COLOR)
					PageButton[i].SetUp()
					PageButton[i].Enable()
					PageButton[i].Show()
				else:
					PageButton[i].Hide()

		self.PageButtonList[0][self.PageIndex].SetTextColor(self.PAGE_SELECT_TEXT_COLOR)
		self.PageButtonList[0][self.PageIndex].Down()
		self.PageButtonList[0][self.PageIndex].Disable()

		self.RefreshRankingList(self.PageIndex)

	def __OnClickPageButton(self, button_index):
		self.__SelectPage(button_index)

	def __PrevButton(self):
		self.__SelectPage(self.PageIndex - 1)

	def __NextButton(self):
		self.__SelectPage(self.PageIndex + 1)

	def __FirstButton(self):
		self.__SelectPage(0)

	def __LastButton(self):
		self.__SelectPage(self.MAX_PAGE_BUTTON_SHOW)

	def RefreshRankingList(self, page_button_index = 0):
		for line, ResultSlotList in self.ResultSlotList.items():
			(name, guild, empire) = player.GetWorldBossRanking(line + (self.MAX_RANKING_PAGE * self.PageIndex))
			if name == "":
				ResultSlotList[0].Hide()
				ResultSlotList[1].SetText("")
				ResultSlotList[2].SetText("")
				ResultSlotList[3].SetText("")
				ResultSlotList[4].LoadImage(self.M2EMPIRE_ICON[0])
				ResultSlotList[5].SetText("")
			else:
				rank = (line + 1) + (self.MAX_RANKING_PAGE * self.PageIndex)

				ResultSlotList[0].Show()
				ResultSlotList[1].SetText(str(rank))
				ResultSlotList[2].SetText(str(name))
				ResultSlotList[3].SetText(str(guild))
				ResultSlotList[4].LoadImage(self.M2EMPIRE_ICON[empire])
				ResultSlotList[5].SetText(self.GetTierFromRank(rank))

		(my_rank, my_name, my_guild, my_empire) = player.GetMyWorldBossRanking()
		if my_name == "":
			self.my_rank_rank_text.SetText("")
			self.my_rank_name_text.SetText("")
			self.my_rank_guild_name_text.SetText("")
			self.my_rank_empire_img.LoadImage(self.M2EMPIRE_ICON[0])
			self.my_rank_tier_text.SetText("")
		else:
			self.my_rank_rank_text.SetText(str(my_rank))
			self.my_rank_name_text.SetText(str(my_name))
			self.my_rank_guild_name_text.SetText(str(my_guild))
			self.my_rank_empire_img.LoadImage(self.M2EMPIRE_ICON[my_empire])
			self.my_rank_tier_text.SetText(self.GetTierFromRank(my_rank))

	def OnPressEscapeKey(self):
		self.Close()
		return True

	def GetTierFromRank(self, rank):
		if rank >= self.WORLD_BOSS_RANK_1_MIN and rank <= self.WORLD_BOSS_RANK_1_MAX:
			return localeInfo.WORLD_BOSS_TIER_1_SYMBOL

		if rank >= self.WORLD_BOSS_RANK_2_MIN and rank <= self.WORLD_BOSS_RANK_2_MAX:
			return localeInfo.WORLD_BOSS_TIER_2_SYMBOL

		if rank >= self.WORLD_BOSS_RANK_3_MIN and rank <= self.WORLD_BOSS_RANK_3_MAX:
			return localeInfo.WORLD_BOSS_TIER_3_SYMBOL

		if rank > self.WORLD_BOSS_RANK_3_MAX:
			return localeInfo.WORLD_BOSS_TIER_4_SYMBOL

		return ""

class WorldBoss(ui.ScriptWindow):

	class DescriptionBox(ui.Window):
		def __init__(self):
			ui.Window.__init__(self)
			self.desc_index = -1

		def __del__(self):
			ui.Window.__del__(self)

		def SetIndex(self, index):
			self.desc_index = index

		def OnRender(self):
			event.RenderEventSet(self.desc_index)

	STATE_TEXT_COLOR = 4290945094L

	WORLD_BOSS_STATE_NONE = 0
	WORLD_BOSS_STATE_WAIT_FOR_SPAWN = 1
	WORLD_BOSS_STATE_BOSS_SPAWNED = 2
	WORLD_BOSS_STATE_BOSS_KILLED = 3
	WORLD_BOSS_STATE_BREAK_TIME = 4
	WORLD_BOSS_STATE_END_CYCLE = 5

	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.Initialize()

		self.LoadWindow()

	def __del__(self):
		ui.ScriptWindow.__del__(self)
		self.Destroy()

	def LoadWindow(self):
		try:
			pyScrLoader = ui.PythonScriptLoader()
			pyScrLoader.LoadScriptFile(self, "UIScript/WorldBossWindow.py")
		except:
			import exception
			exception.Abort("WorldBoss.LoadWindow.LoadScript")

		try:
			self.board = self.GetChild("board")

			self.desc_board = self.GetChild("desc_board")
			self.button_prev = self.GetChild("prev_button")
			self.button_next = self.GetChild("next_button")

			self.current_state_text = self.GetChild("current_state_text")

			self.run_time_text = self.GetChild("run_time_text")
			self.break_time_text = self.GetChild("break_time_text")
			self.total_damage_text = self.GetChild("total_damage_text")
			self.min_damage_text = self.GetChild("min_damage_text")

			self.ranking_button = self.GetChild("ranking_button")
			self.reward_button = self.GetChild("reward_button")

		except:
			import exception
			exception.Abort("WorldBoss.LoadWindow.BindObject")

		self.board.SetCloseEvent(ui.__mem_func__(self.Close))

		## Description Box
		self.description_box = self.DescriptionBox()
		self.description_box.SetParent(self.desc_board)
		self.description_box.Show()

		self.button_prev.SetEvent(ui.__mem_func__(self.PrevDescriptionPage))
		self.button_next.SetEvent(ui.__mem_func__(self.NextDescriptionPage))

		self.ranking_button.SetEvent(ui.__mem_func__(self.ClickRankingButton))
		self.reward_button.SetEvent(ui.__mem_func__(self.ClickRewardButton))

		self.current_state_text.SetText("")
		self.current_state_text.SetPackedFontColor(self.STATE_TEXT_COLOR)

		self.run_time_text.SetText("--:--")
		self.break_time_text.SetText("--:--")
		self.total_damage_text.SetText("0")
		self.min_damage_text.SetText("0")

		## Ranking Board
		self.ranking_board = WorldBossRanking()

	def Destroy(self):
		self.desc_index = -1
		self.desc_line_count = 11
		self.desc_y = 7
		self.description_box = None
		self.ranking_board = None

		self.current_state = self.WORLD_BOSS_STATE_NONE
		self.run_time_end = 0
		self.cooldown_end = 0

	def Initialize(self):
		self.desc_index = -1
		self.desc_line_count = 11
		self.desc_y = 7
		self.description_box = None
		self.ranking_board = None

		self.current_state = self.WORLD_BOSS_STATE_NONE
		self.run_time_end = 0
		self.cooldown_end = 0

	def ClickRankingButton(self):
		net.SendWorldBossRanking()

		if self.ranking_board:
			self.ranking_board.Open()

	def ClickRewardButton(self):
		net.SendWorldBossGetReward()

	def Close(self):
		if self.ranking_board:
			self.ranking_board.Close()

		event.ClearEventSet(self.desc_index)
		self.desc_index = -1

		if self.description_box:
			self.description_box.Hide()

		self.desc_y = 7

		self.Hide()

	def OnPressEscapeKey(self):
		self.Close()
		return True

	def PrevDescriptionPage(self):
		line_height = uiCommon.GetLineHeight(self.desc_index) + 4
		if localeInfo.IsARABIC():
			line_height = line_height - 4

		cur_start_line = event.GetVisibleStartLine(self.desc_index)

		decrease_count = self.desc_line_count

		if cur_start_line - decrease_count < 0:
			return;

		event.SetVisibleStartLine(self.desc_index, cur_start_line - decrease_count)
		self.desc_y += (line_height * decrease_count)

	def NextDescriptionPage(self):
		line_height = uiCommon.GetLineHeight(self.desc_index) + 4
		if localeInfo.IsARABIC():
			line_height = line_height - 4

		total_line_count = event.GetProcessedLineCount(self.desc_index)
		cur_start_line = event.GetVisibleStartLine(self.desc_index)

		increase_count = self.desc_line_count

		if cur_start_line + increase_count >= total_line_count:
			increase_count = total_line_count - cur_start_line

		if increase_count < 0 or cur_start_line + increase_count >= total_line_count:
			return

		event.SetVisibleStartLine(self.desc_index, cur_start_line + increase_count)
		self.desc_y -= (line_height * increase_count)

	def OnUpdate(self):
		(xposEventSet, yposEventSet) = self.desc_board.GetGlobalPosition()
		event.UpdateEventSet(self.desc_index, xposEventSet + 7, -(yposEventSet + self.desc_y))

		self.description_box.SetIndex(self.desc_index)
		self.description_box.SetTop()

		if self.current_state == self.WORLD_BOSS_STATE_BREAK_TIME:
			left_cooldown = max(0, self.cooldown_end - app.GetGlobalTimeStamp())
			self.break_time_text.SetText(SecondToColonTypeHMS(left_cooldown))

			if left_cooldown <= 0:
				self.break_time_text.SetText("--:--")
				net.SendWorldBossRequestInfo()

		elif self.current_state in [self.WORLD_BOSS_STATE_WAIT_FOR_SPAWN, self.WORLD_BOSS_STATE_BOSS_SPAWNED, self.WORLD_BOSS_STATE_BOSS_KILLED]:
			left_run_time = max(0, self.run_time_end - app.GetGlobalTimeStamp())
			self.run_time_text.SetText(SecondToColonTypeHMS(left_run_time))

			if left_run_time <= 0:
				self.break_time_text.SetText("--:--")
				net.SendWorldBossRequestInfo()

		else:
			pass

	def Open(self):
		ui.ScriptWindow.Show(self)

		event.ClearEventSet(self.desc_index)
		self.desc_index = event.RegisterEventSet(uiScriptLocale.WORLD_BOSS_DESC_FILE)
		self.desc_y = 7

		event.SetFontColor(self.desc_index, 0.7843, 0.7843, 0.7843)
		event.SetVisibleLineCount(self.desc_index, self.desc_line_count)

		if localeInfo.IsARABIC():
			event.SetEventSetWidth(self.desc_index, self.desc_board.GetWidth() - 20)

		event.SetRestrictedCount(self.desc_index, 120)
		#event.AllProcessEventSet(self.desc_index)

		if self.desc_line_count >= event.GetTotalLineCount(self.desc_index):
			self.button_prev.Hide()
			self.button_next.Hide()
		else:
			self.button_prev.Show()
			self.button_next.Show()

		if self.description_box:
			self.description_box.Show()

		net.SendWorldBossRequestInfo()

	def RefreshRankingList(self):
		if self.ranking_board:
			self.ranking_board.RefreshRankingList()

	def WorldBossProcess(self, type = None, data = None):
		if type == player.WORLD_BOSS_SUBHEADER_GC_INFO:
			(state, run_time, cooldown, total_damage, min_damage) = data

			self.current_state = state
			self.run_time_end = run_time
			self.cooldown_end = cooldown

			if state == self.WORLD_BOSS_STATE_WAIT_FOR_SPAWN:
				self.current_state_text.SetText(localeInfo.WORLD_BOSS_STATE_WAIT_FOR_SPAWN)
			elif state == self.WORLD_BOSS_STATE_BOSS_SPAWNED:
				self.current_state_text.SetText(localeInfo.WORLD_BOSS_STATE_BOSS_SPAWNED)
			elif state == self.WORLD_BOSS_STATE_BOSS_KILLED:
				self.current_state_text.SetText(localeInfo.WORLD_BOSS_STATE_BOSS_KILLED)
			elif state == self.WORLD_BOSS_STATE_BREAK_TIME:
				self.current_state_text.SetText(localeInfo.WORLD_BOSS_STATE_BREAK_TIME)

			self.total_damage_text.SetText(localeInfo.NumberToMoneyString(total_damage))
			self.min_damage_text.SetText(localeInfo.NumberToMoneyString(min_damage))

		elif type == player.WORLD_BOSS_SUBHEADER_GC_DAMAGE:

			self.total_damage_text.SetText(localeInfo.NumberToMoneyString(data))

		elif type == player.WORLD_BOSS_SUBHEADER_GC_RANKING:

			self.RefreshRankingList()

		else:
			pass
