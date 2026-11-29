class_name uiRanking
## Port of `client/root/uiranking.py` (godot_client/PORTING.md).

const RANKING_PATH = "d:/ymir work/ui/ranking/" # uiranking.py:12

static var _ranking_categories: Array = []
static var RANKING_CATEGORIES: Array: # uiranking.py:14
	get:
		if _ranking_categories.is_empty():
			_ranking_categories = [
				localeInfo.Get("RANKING_CATEGORY_01"),
				localeInfo.Get("RANKING_CATEGORY_02"),
				localeInfo.Get("RANKING_CATEGORY_03"),
			]
		return _ranking_categories
	set(v):
		_ranking_categories = v

# uiranking.py:21 Rank
class Rank extends ui.ScriptWindow:
	# uiranking.py:23 Rank.CategoryButton
	class CategoryButton extends ui.RadioButton:
		const BUTTON_SIZE = [148, 20]
		const BUTTON_IMAGES = [
			"d:/ymir work/ui/ranking/button01.tga",
			"d:/ymir work/ui/ranking/button02.tga",
			"d:/ymir work/ui/ranking/button03.tga",
		]
		var __Index: int = 0

		# uiranking.py:26 CategoryButton.__init__
		func _init(index):
			super._init()
			self.__Index = index

			self.SetUpVisual(self.BUTTON_IMAGES[0])
			self.SetOverVisual(self.BUTTON_IMAGES[1])
			self.SetDownVisual(self.BUTTON_IMAGES[2])

			self.SetText(uiRanking.RANKING_CATEGORIES[self.__Index - 1])
			self.ButtonText.SetOutline()

		# uiranking.py:36 CategoryButton.__del__
		func _notification(what: int) -> void:
			if what == NOTIFICATION_PREDELETE:
				self.__Index = 0

		# uiranking.py:40 CategoryButton.GetIndex
		func GetIndex():
			return self.__Index

	var tooltipItem = null
	var my_id = 1
	var bar_id = 0
	var __RewardItems: Array = []
	var __ActualReward: int = 0
	var __ActualRewardVnum: int = 0
	var __ActualRewardPlace: int = 0
	var __CategoriesList = null
	var __RewardItem = null
	var __RewardNext = null
	var __RewardPrev = null
	var __RewardName = null
	var __RewardPlace = null
	var rankLine = null
	var rankPos = null
	var rankData = null
	var rankDataBackground = null
	var my_position = null
	var my_position_text = null

	# uiranking.py:43 Rank.__init__
	func _init():
		super._init()
		self.tooltipItem = uiToolTip.ItemToolTip.new()
		self.tooltipItem.Hide()
		self.my_id = 1
		self.bar_id = 0
		self.__RewardItems = []
		self.__ActualReward = 0
		self.__ActualRewardVnum = 0
		self.__ActualRewardPlace = 0
		self.__Load()

	# uiranking.py:55 Rank.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uiranking.py:58 Rank.Destroy
	func Destroy():
		self.ClearDictionary()
		self.rankLine = null
		self.rankData = null
		self.rankDataBackground = null
		self.rankPos = null
		self.my_id = null
		self.my_position = null
		self.my_position_text = null
		self.tooltipItem = null
		self.bar_id = null
		if self.__CategoriesList != null:
			self.__CategoriesList.RemoveAllItems()
		self.__CategoriesList = null
		self.__RewardItems = []
		self.__ActualReward = 0

	# uiranking.py:74 Rank.__Load_LoadScript
	func __Load_LoadScript(fileName):
		var pyScriptLoader = ui.UILayoutLoader.new()
		pyScriptLoader.LoadScriptFile(self, fileName)

	# uiranking.py:82 Rank.__Load
	func __Load():
		self.__Load_LoadScript("UIScript/rankingwindow.py")
		self.__Load_BindObject()
		self.SetCenterPosition()

	# uiranking.py:88 Rank.__Load_BindObject
	func __Load_BindObject():
		self.GetChild("titlebar").SetCloseEvent(Callable(self, "Close"))

		self.__CategoriesList = self.GetChild("CategoryBox")
		self.__CategoriesList.SetItemSize(160, 20)
		self.__CategoriesList.SetViewItemCount(5)
		self.__CategoriesList.SetItemStep(20)
		self.__CategoriesList.SetScrollBar(self.__MakeScrollBar(self.__CategoriesList))
		self.__CategoriesList.SetSelectEvent(Callable(self, "__OnSelectCategory"))

		self.__RewardItem = self.GetChild("ItemSlot")
		self.__RewardItem.SetOverInItemEvent(Callable(self, "__OverInItem"))
		self.__RewardItem.SetOverOutItemEvent(Callable(self, "__OverOutItem"))

		self.__RewardNext = self.GetChild("NextButton")
		self.__RewardPrev = self.GetChild("PrevButton")

		self.__RewardName = self.GetChild("RewardName")
		self.__RewardPlace = self.GetChild("RewardPlace")

		self.__RewardNext.SetEvent(Callable(self, "__NextItem"))
		self.__RewardPrev.SetEvent(Callable(self, "__PrevItem"))

		self.__MakeCategory()

		self.rankLine = []
		self.rankPos = []
		self.rankData = {
			"POSITION": [],
			"NAME": [],
			"POINTS": [],
			"LV": [],
			"EMPIRE": [],
		}

		self.rankDataBackground = {
			"POSITION": [],
			"NAME": [],
			"POINTS": [],
			"LV": [],
			"EMPIRE": [],
		}

		for i in range(11):
			var lineStep = 24
			var yPos = i * lineStep + 50

			var imgs = uiRanking.RANKING_PATH + "pos/all.tga"
			if (i % 2) != 0:
				imgs = uiRanking.RANKING_PATH + "pos/all1.tga"

			if i >= 0 and i <= 2:
				imgs = uiRanking.RANKING_PATH + "pos/%d.tga" % int(i + 1)

			if i == 10:
				yPos += 10

			var line = ui.MakeImageBox(self, imgs, 8, yPos)
			self.rankLine.append(line)

			var POS_BACKGROUND = ui.Bar.new("TOP_MOST")
			POS_BACKGROUND.SetParent(self.rankLine[i])
			POS_BACKGROUND.SetPosition(-58, 1)
			POS_BACKGROUND.SetSize(163, 16)
			POS_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			POS_BACKGROUND.Show()
			self.rankDataBackground["POSITION"].append(POS_BACKGROUND)

			var NAME_BACKGROUND = ui.Bar.new("TOP_MOST")
			NAME_BACKGROUND.SetParent(self.rankLine[i])
			NAME_BACKGROUND.SetPosition(25, 1)
			NAME_BACKGROUND.SetSize(163, 16)
			NAME_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			NAME_BACKGROUND.Show()
			self.rankDataBackground["NAME"].append(NAME_BACKGROUND)

			var POINTS_BACKGROUND = ui.Bar.new("TOP_MOST")
			POINTS_BACKGROUND.SetParent(self.rankLine[i])
			POINTS_BACKGROUND.SetPosition(244, 1)
			POINTS_BACKGROUND.SetSize(75, 16)
			POINTS_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			POINTS_BACKGROUND.Show()
			self.rankDataBackground["POINTS"].append(POINTS_BACKGROUND)

			var LV_BACKGROUND = ui.Bar.new("TOP_MOST")
			LV_BACKGROUND.SetParent(self.rankLine[i])
			LV_BACKGROUND.SetPosition(148, 1)
			LV_BACKGROUND.SetSize(75, 16)
			LV_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			LV_BACKGROUND.Show()
			self.rankDataBackground["LV"].append(LV_BACKGROUND)

			var EMPIRE_BACKGROUND = ui.Bar.new("TOP_MOST")
			EMPIRE_BACKGROUND.SetParent(self.rankLine[i])
			EMPIRE_BACKGROUND.SetPosition(148, 1)
			EMPIRE_BACKGROUND.SetSize(75, 16)
			EMPIRE_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			EMPIRE_BACKGROUND.Show()
			self.rankDataBackground["EMPIRE"].append(EMPIRE_BACKGROUND)

			var POS = ui.MakeTextLine(self.rankDataBackground["POSITION"][i])
			POS.SetOutline()
			var NAME = ui.MakeTextLine(self.rankDataBackground["NAME"][i])
			NAME.SetOutline()
			var POINTS = ui.MakeTextLine(self.rankDataBackground["POINTS"][i])
			POINTS.SetOutline()
			var LV = ui.MakeTextLine(self.rankDataBackground["LV"][i])
			LV.SetOutline()
			self.rankData["LV"].append(LV)

			var EMPIRE = ui.MakeImageBox(self, uiRanking.RANKING_PATH + "emp/1.tga", 229, yPos + 3)
			EMPIRE.Hide()
			self.rankData["EMPIRE"].append(EMPIRE)

			self.rankData["POSITION"].append(POS)
			self.rankData["NAME"].append(NAME)
			self.rankData["POINTS"].append(POINTS)

			if i == 10:
				var my_pos = ui.Bar.new("TOP_MOST")
				my_pos.SetParent(self.rankLine[i])
				my_pos.SetPosition(9, 1)
				my_pos.SetSize(30, 16)
				my_pos.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
				my_pos.Show()
				self.my_position = my_pos
				self.my_position_text = ui.MakeTextLine(self.my_position)
				self.my_position_text.SetOutline()
				self.my_position_text.SetText("---")
			else:
				POS.SetText(str(i + 1))

		self.__OnSelectCategory(self.__CategoriesList.itemList[0])

	# uiranking.py:241 Rank.__MakeScrollBar
	func __MakeScrollBar(nObject):
		var newScroll = ui.ScrollBarTemplate.new()
		newScroll.SetParent(self)
		newScroll.SetBarPartImages("d:/ymir work/ui/ranking/scroll_top.tga", "d:/ymir work/ui/ranking/scroll_center.tga", "d:/ymir work/ui/ranking/scroll_bottom.tga")
		newScroll.SetMiddleImage("d:/ymir work/ui/ranking/scrollbar.tga")
		newScroll.SetScrollBarSize(nObject.GetHeight())
		var localPos = nObject.GetLocalPosition()
		newScroll.SetPosition(localPos[0] + (nObject.GetWidth() - 9), localPos[1])
		newScroll.Show()

		return newScroll

	# uiranking.py:252 Rank.__MakeCategory
	func __MakeCategory():
		for i in range(uiRanking.RANKING_CATEGORIES.size()):
			self.__CategoriesList.AppendItem(CategoryButton.new(i + 1), true)

	# uiranking.py:256 Rank.__OnSelectCategory
	func __OnSelectCategory(selItem):
		for obj in self.__CategoriesList.itemList:
			obj.SetUp()

		selItem.Down()
		self.my_id = selItem.GetIndex()
		self.OnLoad(self.my_id)
		self.__ActualReward = 0
		self.__RefreshReward()

	# uiranking.py:266 Rank.__RefreshReward
	func __RefreshReward():
		var actualIndex = self.my_id - 1
		var itemList = constInfo.rank_items.get(actualIndex, null)
		if itemList and itemList.size() > 0:
			var sortedList = itemList.duplicate()
			sortedList.sort()
			var iVnum = sortedList[self.__ActualReward][1]
			var iCount = sortedList[self.__ActualReward][2]
			var iPlace = sortedList[self.__ActualReward][0]
			self.__RewardItem.SetItemSlot(0, iVnum, iCount)
			self.__ActualRewardVnum = iVnum
			self.__ActualRewardPlace = iPlace
			self.__RewardItem.RefreshSlot()

			item.SelectItem(iVnum)
			self.__RewardName.SetText(item.GetItemName())
			var fmt = str(localeInfo.Get("RANKING_NEED_PLACE"))
			self.__RewardPlace.SetText(fmt.replace("{}", str(iPlace)).replace("{0}", str(iPlace)))
		else:
			self.__RewardItem.ClearSlot(0)
			self.__ActualRewardVnum = 0
			self.__ActualRewardPlace = 0
			self.__RewardName.SetText("")
			self.__RewardPlace.SetText("")

	# uiranking.py:289 Rank.__NextItem
	func __NextItem():
		var actualIndex = self.my_id - 1
		var itemList = constInfo.rank_items.get(actualIndex, null)
		var maxLen = 0
		if itemList:
			maxLen = itemList.size()

		if maxLen > self.__ActualReward + 1:
			self.__ActualReward += 1
		else:
			self.__ActualReward = maxi(0, maxLen - 1)

		self.__RefreshReward()

	# uiranking.py:303 Rank.__PrevItem
	func __PrevItem():
		self.__ActualReward -= 1
		if self.__ActualReward < 0:
			self.__ActualReward = 0

		self.__RefreshReward()

	# uiranking.py:310 Rank.__OverInItem
	func __OverInItem(_slot = 0):
		if self.__ActualRewardVnum and self.tooltipItem:
			self.tooltipItem.SetItemToolTip(self.__ActualRewardVnum)
			if self.__ActualRewardPlace:
				var fmt = str(localeInfo.Get("RANKING_NEED_PLACE"))
				self.tooltipItem.AutoAppendTextLine(fmt.replace("{}", str(self.__ActualRewardPlace)).replace("{0}", str(self.__ActualRewardPlace)), 0xfffca503)
				self.tooltipItem.ResizeToolTip()

	# uiranking.py:317 Rank.__OverOutItem
	func __OverOutItem():
		if self.tooltipItem:
			self.tooltipItem.Hide()

	# uiranking.py:321 Rank.OnLoad
	func OnLoad(id):
		self.my_id = id

		for i in range(10):
			self.rankData["NAME"][i].SetText("")
			self.rankData["POINTS"][i].SetText("")
			self.rankData["LV"][i].SetText("")
			self.rankData["EMPIRE"][i].Hide()

		self.rankData["NAME"][10].SetText("")
		self.rankData["POINTS"][10].SetText("")
		self.rankData["LV"][10].SetText("")
		self.rankData["EMPIRE"][10].Hide()
		self.my_position_text.SetText("---")

		var posid = int(id - 1)
		if constInfo.rank_my_char.has(posid):
			var my_entry = constInfo.rank_my_char[posid]
			if my_entry.size() >= 5:
				self.rankData["NAME"][10].SetText(str(my_entry[0]))
				self.rankData["POINTS"][10].SetText(str(my_entry[2]))
				self.rankData["LV"][10].SetText(str(my_entry[3]))
				self.rankData["EMPIRE"][10].LoadImage(uiRanking.RANKING_PATH + "emp/%s.tga" % str(my_entry[4]))
				self.rankData["EMPIRE"][10].Show()
				self.my_position_text.SetText(str(my_entry[1]))

		if constInfo.rank_tab.has(posid):
			var entries = constInfo.rank_tab[posid]
			for idx in range(mini(10, entries.size())):
				var act_t = entries[idx]
				if act_t.size() >= 4:
					self.rankData["NAME"][idx].SetText(str(act_t[0]))
					self.rankData["POINTS"][idx].SetText(str(act_t[1]))
					self.rankData["LV"][idx].SetText(str(act_t[2]))
					self.rankData["EMPIRE"][idx].LoadImage(uiRanking.RANKING_PATH + "emp/%s.tga" % str(act_t[3]))
					self.rankData["EMPIRE"][idx].Show()

	# uiranking.py:368 Rank.Refresh
	func Refresh():
		self.__OnSelectCategory(self.__CategoriesList.itemList[self.my_id - 1])

	# uiranking.py:371 Rank.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true

	# uiranking.py:375 Rank.__GlobalRankData
	func __GlobalRankData(arg):
		var dat = str(arg).split("|")
		if str(dat[0]) == "clear_rank":
			constInfo.rank_season = {}
			return
		elif str(dat[0]) == "ref_season":
			constInfo.rank_season = int(dat[1])
			return

		var rank_type = int(dat[0])
		if not constInfo.rank_tab.has(rank_type):
			constInfo.rank_tab[rank_type] = []

		constInfo.rank_tab[rank_type].append([str(dat[1]), str(dat[2])])

	# uiranking.py:390 Rank.Show
	func Show():
		super.Show()
		net.SendChatPacket("/open_global_rank")
		if self.__CategoriesList != null and self.__CategoriesList.itemList.size() > 0:
			self.__OnSelectCategory(self.__CategoriesList.itemList[0])

	# uiranking.py:397 Rank.Close
	func Close():
		self.__OverOutItem()
		self.Hide()
