# Port of `client/root/uiworldboss.py` class `WorldBossRanking` (line 19).
extends "res://ui/ui/script_window.gd"


const M2EMPIRE_ICON = {
	0: "d:/ymir work/ui/public/battle/empire_empty.sub",
	1: "d:/ymir work/ui/public/battle/empire_shinsu.sub",
	2: "d:/ymir work/ui/public/battle/empire_chunjo.sub",
	3: "d:/ymir work/ui/public/battle/empire_jinno.sub",
}

const MAX_PAGE_BUTTON_SHOW = 5
const MAX_RANKING_PAGE = 10

const WORLD_BOSS_RANK_1_MIN = 1
const WORLD_BOSS_RANK_1_MAX = 10

const WORLD_BOSS_RANK_2_MIN = 11
const WORLD_BOSS_RANK_2_MAX = 25

const WORLD_BOSS_RANK_3_MIN = 26
const WORLD_BOSS_RANK_3_MAX = 100

const PAGE_NORMAL_TEXT_COLOR = 4294967295
const PAGE_SELECT_TEXT_COLOR = 4283317552

var ResultSlotList: Dictionary = {}
var PageButtonList: Dictionary = {}
var PageIndex: int = 0
var board = null
var page1_button = null
var page2_button = null
var page3_button = null
var page4_button = null
var page5_button = null
var prev_button = null
var next_button = null
var first_prev_button = null
var last_next_button = null
var my_rank_rank_text = null
var my_rank_name_text = null
var my_rank_guild_name_text = null
var my_rank_empire_img = null
var my_rank_tier_text = null


# uiworldboss.py:42 WorldBossRanking.__init__
func _init():
	super._init()
	self.Initialize()

	self.LoadWindow()


# uiworldboss.py:48 WorldBossRanking.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiworldboss.py:52 WorldBossRanking.LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/WorldBossRankingWindow.py")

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

	var TempPageSlotButton = [
		self.page1_button,
		self.page2_button,
		self.page3_button,
		self.page4_button,
		self.page5_button,
		self.prev_button,
		self.next_button,
		self.first_prev_button,
		self.last_next_button,
	]
	self.PageButtonList[0] = TempPageSlotButton

	self.my_rank_rank_text = self.GetChild("my_rank_rank_text")
	self.my_rank_name_text = self.GetChild("my_rank_name_text")
	self.my_rank_guild_name_text = self.GetChild("my_rank_guild_name_text")
	self.my_rank_empire_img = self.GetChild("my_rank_empire_img")
	self.my_rank_tier_text = self.GetChild("my_rank_tier_text")

	self.board.SetCloseEvent(Callable(self, "Close"))

	self.page1_button.SetEvent(Callable(self, "__OnClickPageButton"), 0)
	self.page2_button.SetEvent(Callable(self, "__OnClickPageButton"), 1)
	self.page3_button.SetEvent(Callable(self, "__OnClickPageButton"), 2)
	self.page4_button.SetEvent(Callable(self, "__OnClickPageButton"), 3)
	self.page5_button.SetEvent(Callable(self, "__OnClickPageButton"), 4)

	self.prev_button.SetEvent(Callable(self, "__PrevButton"))
	self.next_button.SetEvent(Callable(self, "__NextButton"))

	self.first_prev_button.SetEvent(Callable(self, "__FirstButton"))
	self.last_next_button.SetEvent(Callable(self, "__LastButton"))

	var yPos = 0
	for i in range(0, MAX_RANKING_PAGE):
		yPos = 58 + i * 23

		var SlotCoverImage = ui.MakeImageBox(self, "d:/ymir work/ui/minigame/world_boss/ranking_rank_list_item.sub", 15, yPos)
		SlotCoverImage.SetAlpha(1.0)
		self.Children.append(SlotCoverImage)

		var RankSlotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/parameter_slot_00.sub", 40, yPos)
		RankSlotImage.SetAlpha(0)
		var RankSlot = ui.MakeTextLine(RankSlotImage)
		RankSlot.SetHorizontalAlignRight()
		RankSlot.SetPackedFontColor(PAGE_NORMAL_TEXT_COLOR)
		self.Children.append(RankSlotImage)
		self.Children.append(RankSlot)

		var PlayerNameSlotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/parameter_slot_04.sub", 120, yPos)
		PlayerNameSlotImage.SetAlpha(0)
		var PlayerNameSlot = ui.MakeTextLine(PlayerNameSlotImage)
		PlayerNameSlot.SetHorizontalAlignRight()
		PlayerNameSlot.SetPackedFontColor(PAGE_NORMAL_TEXT_COLOR)
		self.Children.append(PlayerNameSlotImage)
		self.Children.append(PlayerNameSlot)

		var GuildNameSlotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/parameter_slot_00.sub", 255, yPos)
		GuildNameSlotImage.SetAlpha(0)
		var GuildNameSlot = ui.MakeTextLine(GuildNameSlotImage)
		GuildNameSlot.SetHorizontalAlignRight()
		GuildNameSlot.SetPackedFontColor(PAGE_NORMAL_TEXT_COLOR)
		self.Children.append(GuildNameSlotImage)
		self.Children.append(GuildNameSlot)

		var EmpireFlagSlotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/parameter_slot_00.sub", 294, yPos + 3)
		EmpireFlagSlotImage.SetAlpha(0)
		var EmpireFlagSlot = ui.MakeImageBox(EmpireFlagSlotImage, M2EMPIRE_ICON[0], 0, 0)
		self.Children.append(EmpireFlagSlotImage)
		self.Children.append(EmpireFlagSlot)

		var TierSlotImage = ui.MakeImageBox(self, "d:/ymir work/ui/public/parameter_slot_01.sub", 325, yPos)
		TierSlotImage.SetAlpha(0)
		var TierSlot = ui.MakeTextLine(TierSlotImage)
		TierSlot.SetHorizontalAlignCenter()
		TierSlot.SetPackedFontColor(PAGE_NORMAL_TEXT_COLOR)
		self.Children.append(TierSlotImage)
		self.Children.append(TierSlot)

		if localeInfo.IsARABIC():
			SlotCoverImage.LeftRightReverse()
			SlotCoverImage.SetPosition(self.GetWidth() - 22 - SlotCoverImage.GetWidth(), yPos)

			RankSlotImage.SetPosition(self.GetWidth() - 23 - RankSlotImage.GetWidth(), yPos)
			PlayerNameSlotImage.SetPosition(self.GetWidth() - 77 - PlayerNameSlotImage.GetWidth(), yPos)
			GuildNameSlotImage.SetPosition(self.GetWidth() - 205 - GuildNameSlotImage.GetWidth(), yPos)
			EmpireFlagSlotImage.SetPosition(self.GetWidth() - 270 - EmpireFlagSlotImage.GetWidth(), yPos)
			TierSlotImage.SetPosition(self.GetWidth() - 357 - TierSlotImage.GetWidth(), yPos)

		self.ResultSlotList[i] = [
			SlotCoverImage,
			RankSlot,
			PlayerNameSlot,
			GuildNameSlot,
			EmpireFlagSlot,
			TierSlot,
		]


# uiworldboss.py:194 WorldBossRanking.Initialize
func Initialize():
	self.ResultSlotList = {}
	self.PageButtonList = {}
	self.PageIndex = 0


# uiworldboss.py:199 WorldBossRanking.Open
func Open():
	super.Show()
	self.SetTop()

	self.__SelectPage(0)


# uiworldboss.py:205 WorldBossRanking.Close
func Close():
	self.Hide()


# uiworldboss.py:208 WorldBossRanking.__SetButton
func __SetButton():
	pass


# uiworldboss.py:210 WorldBossRanking.__SelectPage
func __SelectPage(page_index):
	var RankingSize = int(player.GetWorldBossRankingSize())
	var RankingPages = UiUtil.div(RankingSize, MAX_RANKING_PAGE)

	if page_index <= 0:
		self.PageIndex = 0
	elif page_index >= RankingPages:
		self.PageIndex = RankingPages
	else:
		self.PageIndex = page_index

	for line in self.PageButtonList.keys():
		var PageButton = self.PageButtonList[line]
		for i in range(0, MAX_PAGE_BUTTON_SHOW):
			if RankingPages >= i:
				PageButton[i].SetTextColor(PAGE_NORMAL_TEXT_COLOR)
				PageButton[i].SetUp()
				PageButton[i].Enable()
				PageButton[i].Show()
			else:
				PageButton[i].Hide()

	self.PageButtonList[0][self.PageIndex].SetTextColor(PAGE_SELECT_TEXT_COLOR)
	self.PageButtonList[0][self.PageIndex].Down()
	self.PageButtonList[0][self.PageIndex].Disable()

	self.RefreshRankingList(self.PageIndex)


# uiworldboss.py:236 WorldBossRanking.__OnClickPageButton
func __OnClickPageButton(button_index):
	self.__SelectPage(button_index)


# uiworldboss.py:239 WorldBossRanking.__PrevButton
func __PrevButton():
	self.__SelectPage(self.PageIndex - 1)


# uiworldboss.py:242 WorldBossRanking.__NextButton
func __NextButton():
	self.__SelectPage(self.PageIndex + 1)


# uiworldboss.py:245 WorldBossRanking.__FirstButton
func __FirstButton():
	self.__SelectPage(0)


# uiworldboss.py:248 WorldBossRanking.__LastButton
func __LastButton():
	self.__SelectPage(MAX_PAGE_BUTTON_SHOW)


# uiworldboss.py:251 WorldBossRanking.RefreshRankingList
func RefreshRankingList(_page_button_index = 0):
	for line in self.ResultSlotList.keys():
		var slotList = self.ResultSlotList[line]
		var rankData = player.GetWorldBossRanking(line + (MAX_RANKING_PAGE * self.PageIndex))
		var p_name = rankData[0]
		var p_guild = rankData[1]
		var p_empire = rankData[2]
		if p_name == "":
			slotList[0].Hide()
			slotList[1].SetText("")
			slotList[2].SetText("")
			slotList[3].SetText("")
			slotList[4].LoadImage(M2EMPIRE_ICON[0])
			slotList[5].SetText("")
		else:
			var rank = (line + 1) + (MAX_RANKING_PAGE * self.PageIndex)

			slotList[0].Show()
			slotList[1].SetText(str(rank))
			slotList[2].SetText(str(p_name))
			slotList[3].SetText(str(p_guild))
			slotList[4].LoadImage(M2EMPIRE_ICON[p_empire])
			slotList[5].SetText(self.GetTierFromRank(rank))

	var myData = player.GetMyWorldBossRanking()
	var my_rank = myData[0]
	var my_name = myData[1]
	var my_guild = myData[2]
	var my_empire = myData[3]
	if my_name == "":
		self.my_rank_rank_text.SetText("")
		self.my_rank_name_text.SetText("")
		self.my_rank_guild_name_text.SetText("")
		self.my_rank_empire_img.LoadImage(M2EMPIRE_ICON[0])
		self.my_rank_tier_text.SetText("")
	else:
		self.my_rank_rank_text.SetText(str(my_rank))
		self.my_rank_name_text.SetText(str(my_name))
		self.my_rank_guild_name_text.SetText(str(my_guild))
		self.my_rank_empire_img.LoadImage(M2EMPIRE_ICON[my_empire])
		self.my_rank_tier_text.SetText(self.GetTierFromRank(my_rank))


# uiworldboss.py:283 WorldBossRanking.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true


# uiworldboss.py:287 WorldBossRanking.GetTierFromRank
func GetTierFromRank(rank):
	if rank >= WORLD_BOSS_RANK_1_MIN and rank <= WORLD_BOSS_RANK_1_MAX:
		return localeInfo.Get("WORLD_BOSS_TIER_1_SYMBOL")

	if rank >= WORLD_BOSS_RANK_2_MIN and rank <= WORLD_BOSS_RANK_2_MAX:
		return localeInfo.Get("WORLD_BOSS_TIER_2_SYMBOL")

	if rank >= WORLD_BOSS_RANK_3_MIN and rank <= WORLD_BOSS_RANK_3_MAX:
		return localeInfo.Get("WORLD_BOSS_TIER_3_SYMBOL")

	if rank > WORLD_BOSS_RANK_3_MAX:
		return localeInfo.Get("WORLD_BOSS_TIER_4_SYMBOL")

	return ""
