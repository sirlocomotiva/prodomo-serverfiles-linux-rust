#!/usr/bin/python
#-*- coding: iso-8859-1 -*-
import ui
import constInfo
import event
import grp 
import net 
import uiToolTip 
import item
import localeInfo

RANKING_PATH = "d:/ymir work/ui/ranking/"

RANKING_CATEGORIES = [
	localeInfo.RANKING_CATEGORY_01, 
	localeInfo.RANKING_CATEGORY_02,
	localeInfo.RANKING_CATEGORY_03

]

class Rank(ui.ScriptWindow):

	class CategoryButton(ui.RadioButton):
		BUTTON_SIZE = (148, 20)
		BUTTON_IMAGES = (RANKING_PATH+"button01.tga", RANKING_PATH+"button02.tga", RANKING_PATH+"button03.tga")
		def __init__(self, index):
			super(Rank.CategoryButton, self).__init__()
			self.__Index = index
			
			self.SetUpVisual(self.BUTTON_IMAGES[0])
			self.SetOverVisual(self.BUTTON_IMAGES[1])
			self.SetDownVisual(self.BUTTON_IMAGES[2])
			
			self.SetText(RANKING_CATEGORIES[self.__Index-1])
			self.ButtonText.SetOutline()
			
		def __del__(self):
			super(Rank.CategoryButton, self).__del__()
			self.__Index = 0
		
		def GetIndex(self):
			return self.__Index

	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.tooltipItem = uiToolTip.ItemToolTip()
		self.tooltipItem.Hide()
		self.my_id = 1
		self.bar_id = 0
		self.__RewardItems = []
		self.__ActualReward = 0
		self.__ActualRewardVnum = 0
		self.__ActualRewardPlace = 0
		self.__Load()

	def __del__(self):
		ui.ScriptWindow.__del__(self)

	def Destroy(self):
		self.ClearDictionary()
		self.rankLine = None
		self.rankData = None
		self.rankDataBackground = None
		self.rankPos = None
		self.my_id = None
		self.my_position = None
		self.my_position_text = None
		self.tooltipItem = None
		self.bar_id = None
		self.__CategoriesList.RemoveAllItems()
		self.__CategoriesList = None
		self.__RewardItems = []
		self.__ActualReward = 0

	def __Load_LoadScript(self, fileName):
		try:
			pyScriptLoader = ui.PythonScriptLoader()
			pyScriptLoader.LoadScriptFile(self, fileName)
		except:
			import exception
			exception.Abort("Load_Error: Rank")

	def __Load(self):
		self.__Load_LoadScript("UIScript/rankingwindow.py")
		self.__Load_BindObject()
		self.SetCenterPosition()
		
			
	def __Load_BindObject(self):
		try:
			GetObject = self.GetChild
			GetObject("titlebar").SetCloseEvent(ui.__mem_func__(self.Close))
			
			self.__CategoriesList = self.GetChild("CategoryBox")
			self.__CategoriesList.SetItemSize(160, 20)
			self.__CategoriesList.SetViewItemCount(5)
			self.__CategoriesList.SetItemStep(20)
			self.__CategoriesList.SetScrollBar(self.__MakeScrollBar(self.__CategoriesList))
			self.__CategoriesList.SetSelectEvent(ui.__mem_func__(self.__OnSelectCategory))
			
			self.__RewardItem = GetObject("ItemSlot")
			self.__RewardItem.SetOverInItemEvent(ui.__mem_func__(self.__OverInItem))
			self.__RewardItem.SetOverOutItemEvent(ui.__mem_func__(self.__OverOutItem))
		
			self.__RewardNext = GetObject("NextButton")
			self.__RewardPrev = GetObject("PrevButton")
			
			self.__RewardName = GetObject("RewardName")
			self.__RewardPlace = GetObject("RewardPlace")
			
			self.__RewardNext.SetEvent(ui.__mem_func__(self.__NextItem))
			self.__RewardPrev.SetEvent(ui.__mem_func__(self.__PrevItem))
			
			self.__MakeCategory()
							
		except:
			import exception
			exception.Abort("OptionDialog.__Load_BindObject")
			
		self.rankLine = []
		self.rankPos = []
		self.rankData = {
							"POSITION" : [],
							"NAME" : [],
							"POINTS" : [],
							"LV" : [],
							"EMPIRE" : [],
		}			
			
		self.rankDataBackground = {
							"POSITION" : [],
							"NAME" : [],
							"POINTS" : [],
							"LV" : [],
							"EMPIRE" : [],
		}

		for i in xrange(11):
			lineStep = 24
			yPos = i * lineStep + 50
			
			imgs = RANKING_PATH+"pos/all.tga"
			if (i % 2):
				imgs = RANKING_PATH+"pos/all1.tga"
				
			if (i >= 0 and i <= 2):
				imgs = (RANKING_PATH+"pos/%d.tga" % int(i+1))

			if i == 10:
				yPos += 10
				
			line = ui.MakeImageBox(self, imgs, 8, yPos) # Was 22

			self.rankLine.append(line)
			
			POS_BACKGROUND = ui.Bar("TOP_MOST")
			POS_BACKGROUND.SetParent(self.rankLine[i])
			POS_BACKGROUND.SetPosition(-58, 1)
			
			POS_BACKGROUND.SetSize(163, 16)
			POS_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			POS_BACKGROUND.Show()
			self.rankDataBackground["POSITION"].append(POS_BACKGROUND)
			
			NAME_BACKGROUND = ui.Bar("TOP_MOST")
			NAME_BACKGROUND.SetParent(self.rankLine[i])
			NAME_BACKGROUND.SetPosition(25, 1)
			
			NAME_BACKGROUND.SetSize(163, 16)
			NAME_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			NAME_BACKGROUND.Show()
			self.rankDataBackground["NAME"].append(NAME_BACKGROUND)
			
			POINTS_BACKGROUND = ui.Bar("TOP_MOST")
			POINTS_BACKGROUND.SetParent(self.rankLine[i])
			POINTS_BACKGROUND.SetPosition(244, 1)
			
			POINTS_BACKGROUND.SetSize(75, 16)
			POINTS_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			POINTS_BACKGROUND.Show()
			self.rankDataBackground["POINTS"].append(POINTS_BACKGROUND)
			
			#lv
			LV_BACKGROUND = ui.Bar("TOP_MOST")
			LV_BACKGROUND.SetParent(self.rankLine[i])
			LV_BACKGROUND.SetPosition(148, 1)
			
			LV_BACKGROUND.SetSize(75, 16)
			LV_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			LV_BACKGROUND.Show()
			self.rankDataBackground["LV"].append(LV_BACKGROUND)			
			
			
			#empire
			EMPIRE_BACKGROUND = ui.Bar("TOP_MOST")
			EMPIRE_BACKGROUND.SetParent(self.rankLine[i])
			EMPIRE_BACKGROUND.SetPosition(148, 1)
			
			EMPIRE_BACKGROUND.SetSize(75, 16)
			EMPIRE_BACKGROUND.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
			EMPIRE_BACKGROUND.Show()
			self.rankDataBackground["EMPIRE"].append(EMPIRE_BACKGROUND)					
			
			POS = ui.MakeTextLine(self.rankDataBackground["POSITION"][i])
			POS.SetOutline()
			NAME = ui.MakeTextLine(self.rankDataBackground["NAME"][i])
			NAME.SetOutline()
			POINTS = ui.MakeTextLine(self.rankDataBackground["POINTS"][i])
			POINTS.SetOutline()
			#lv
			LV = ui.MakeTextLine(self.rankDataBackground["LV"][i])
			LV.SetOutline()
			self.rankData["LV"].append(LV)	
			#empire
			EMPIRE = ui.MakeImageBox(self, RANKING_PATH+"emp/1.tga", 229, yPos+3)
			EMPIRE.Hide()
			self.rankData["EMPIRE"].append(EMPIRE)	
			
			self.rankData["POSITION"].append(POS)
			self.rankData["NAME"].append(NAME)
			self.rankData["POINTS"].append(POINTS)	

			if (i == 10):
				my_position = ui.Bar("TOP_MOST")
				my_position.SetParent(self.rankLine[i])
				my_position.SetPosition(9, 1)
				my_position.SetSize(30, 16)
				my_position.SetColor(grp.GenerateColor(0.0, 0.0, 0.0, 0.0))
				my_position.Show()			
				self.my_position = my_position
				self.my_position_text = ui.MakeTextLine(self.my_position)
				self.my_position_text.SetOutline()
				self.my_position_text.SetText("---")
			else:
				POS.SetText(str(i+1))

		self.__OnSelectCategory(self.__CategoriesList.itemList[0])
	
	def	__MakeScrollBar(self, nObject):
		newScroll = ui.ScrollBarTemplate()
		newScroll.SetParent(self)
		newScroll.SetBarPartImages("d:/ymir work/ui/ranking/scroll_top.tga", "d:/ymir work/ui/ranking/scroll_center.tga", "d:/ymir work/ui/ranking/scroll_bottom.tga")
		newScroll.SetMiddleImage("d:/ymir work/ui/ranking/scrollbar.tga")
		newScroll.SetScrollBarSize(nObject.GetHeight())
		newScroll.SetPosition(nObject.GetLocalPosition()[0] + (nObject.GetWidth() - 9), nObject.GetLocalPosition()[1])
		newScroll.Show()

		return newScroll
		
	def __MakeCategory(self):
		for i in xrange(len(RANKING_CATEGORIES)):
			self.__CategoriesList.AppendItem(self.CategoryButton(i+1), True)
			
	def	__OnSelectCategory(self, selItem):
		for obj in self.__CategoriesList.itemList:
			obj.SetUp()
		
		selItem.Down()
		self.my_id = selItem.GetIndex()
		self.OnLoad(self.my_id)
		self.__ActualReward = 0
		self.__RefreshReward()
	
	def __RefreshReward(self):
		actualIndex = self.my_id-1
		itemList = constInfo.rank_items.get(actualIndex)
		if itemList:
			itemList = sorted(itemList)
			maxLen = len(itemList)
			iVnum = itemList[self.__ActualReward][1]
			iCount = itemList[self.__ActualReward][2]
			iPlace = itemList[self.__ActualReward][0]
			self.__RewardItem.SetItemSlot(0, iVnum, iCount)
			self.__ActualRewardVnum = iVnum
			self.__ActualRewardPlace = iPlace
			self.__RewardItem.RefreshSlot()
			
			item.SelectItem(iVnum)
			self.__RewardName.SetText(item.GetItemName())
			self.__RewardPlace.SetText(localeInfo.RANKING_NEED_PLACE.format(iPlace))
		else:
			self.__RewardItem.ClearSlot(0)
			self.__ActualRewardVnum = 0
			self.__ActualRewardPlace = 0
			self.__RewardName.SetText("")
			self.__RewardPlace.SetText("")
			
	def __NextItem(self):
		actualIndex = self.my_id-1
		itemList = constInfo.rank_items.get(actualIndex)
		maxLen = 0
		if itemList:
			maxLen = len(itemList)
		
		if maxLen > self.__ActualReward+1:
			self.__ActualReward += 1
		else:
			self.__ActualReward = maxLen-1
			
		self.__RefreshReward()
		
	def __PrevItem(self):
		self.__ActualReward -= 1
		if self.__ActualReward < 0:
			self.__ActualReward = 0
		
		self.__RefreshReward()
			
	def __OverInItem(self, slot=0):
		if self.__ActualRewardVnum and self.tooltipItem:
			self.tooltipItem.SetItemToolTip(self.__ActualRewardVnum)
			if self.__ActualRewardPlace:
				self.tooltipItem.AutoAppendTextLine(localeInfo.RANKING_NEED_PLACE.format(self.__ActualRewardPlace), 0xfffca503)
				self.tooltipItem.ResizeToolTip()
				
	def __OverOutItem(self):
		if self.tooltipItem:
			self.tooltipItem.Hide()
					
	def OnLoad(self, id):
		self.my_id = id

		for i in xrange(10):
			self.rankData["NAME"][i].SetText("")
			self.rankData["POINTS"][i].SetText("")
			self.rankData["LV"][i].SetText("")
			self.rankData["EMPIRE"][i].Hide()
			
		self.rankData["NAME"][10].SetText("")
		self.rankData["POINTS"][10].SetText("")
		self.rankData["LV"][10].SetText("")
		self.rankData["EMPIRE"][10].Hide()
		self.my_position_text.SetText("---")			
			
		posid = int(id-1)
		try:
			self.rankData["NAME"][10].SetText(str(constInfo.rank_my_char[posid][0]))
			self.rankData["POINTS"][10].SetText(str(constInfo.rank_my_char[posid][2]))
			self.rankData["LV"][10].SetText(str(constInfo.rank_my_char[posid][3]))
			try:
				self.rankData["EMPIRE"][10].LoadImage(RANKING_PATH+"emp/%s.tga" % str(constInfo.rank_my_char[posid][4]))
			except:
				pass
			self.rankData["EMPIRE"][10].Show()
			self.my_position_text.SetText(str(constInfo.rank_my_char[posid][1]))
		except:
			pass
			
		try:
			if posid in constInfo.rank_tab:	
				for idx in xrange(10):
					try:
						act_t = constInfo.rank_tab[posid][idx]
						self.rankData["NAME"][idx].SetText(str(act_t[0]))
						self.rankData["POINTS"][idx].SetText(str(act_t[1]))	
						self.rankData["LV"][idx].SetText(str(act_t[2]))	
						try:					
							self.rankData["EMPIRE"][idx].LoadImage(RANKING_PATH+"emp/%s.tga" % str(act_t[3]))
						except:
							pass
						self.rankData["EMPIRE"][idx].Show()
					except:
						pass
		except:
			pass

	def Refresh(self):
		self.__OnSelectCategory(self.__CategoriesList.itemList[self.my_id-1])
		
	def OnPressEscapeKey(self):
		self.Close()
		return True
	
	def __GlobalRankData(self, arg):
		dat = arg.split("|")
		if str(dat[0]) == "clear_rank":
			constInfo.rank_season = {}
			return
		elif str(dat[0]) == "ref_season":
			constInfo.rank_season = int(dat[1])
			return
		
		type = int(dat[0])
		if not type in constInfo.rank_tab:
			constInfo.rank_tab[type] = []
		
		constInfo.rank_tab[type].append([str(dat[1]), str(dat[2])])
	
	def Show(self):
		ui.ScriptWindow.Show(self)
		try:
			net.SendChatPacket("/open_global_rank")
			self.__OnSelectCategory(self.__CategoriesList.itemList[0])
		except:
			pass

	def Close(self):
		self.__OverOutItem()
		self.Hide()

