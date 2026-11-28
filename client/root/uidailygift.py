"""
* Date : YMD.2020.08.23
* File : uiDailyGift.py
* Author : Owsap
* 0x001
*
* (C) 2020 Owsap Productions
"""

import app
import ui
import item
import net
import grp
import uiCommon
import localeInfo
import uiToolTip
import mouseModule
import player

DAILY_GIFT_CLOSE = 0
DAILY_GIFT_OPEN = 1
DAILY_GIFT_COLLECT = 2
DAILY_GIFT_COLLECT_USE_TICKET = 3
DAILY_GIFT_RESET = 4 # Unused

DAILY_GIFT_TICKET_ITEM = 72319

GIFT_STATUS_LOCKED = 0
GIFT_STATUS_COLLECT = 1
GIFT_STATUS_COLLECTED = 2

GIFT_COLLECT_STATUS_PATH_DICT = {
	0 : "d:/ymir work/ui/game/daily_gift/collect_0.tga",
	1 : "d:/ymir work/ui/game/daily_gift/collect_1.tga",
	2 : "d:/ymir work/ui/game/daily_gift/collect_2.tga",
}

GIFT_COLLECT_STATUS_TEXT_DICT = {
	0 : "",
	1 : localeInfo.DAILY_GIFT_COLLECT,
	2 : "",
}

DAILY_GIFT_TOOL_TIP_DICT = {
	1 : localeInfo.DAILY_GIFT_TOOL_TIP_01,
	2 : localeInfo.DAILY_GIFT_TOOL_TIP_02,
	3 : localeInfo.DAILY_GIFT_TOOL_TIP_03,
	4 : localeInfo.DAILY_GIFT_TOOL_TIP_04,
	5 : "[ENTER]",
	6 : localeInfo.DAILY_GIFT_TOOL_TIP_05,
	7 : localeInfo.DAILY_GIFT_TOOL_TIP_06,
	8 : localeInfo.DAILY_GIFT_TOOL_TIP_07,
	9 : localeInfo.DAILY_GIFT_TOOL_TIP_08,
}

class DailyGiftWindow(ui.ScriptWindow):
	def __init__(self):
		ui.ScriptWindow.__init__(self)
		self.__Initialize()

	def __del__(self):
		ui.ScriptWindow.__del__(self)
		self.__Initialize()

	def __Initialize(self):
		self.isLoaded = 0

		self.slotDayTextList = []
		self.slotDayArrowAniList = []
		self.slotDayClockImgList = []
		self.slotDayItemStatusList = []
		self.slotDayItemCostList = []

		self.toolTipItem = None
		self.toolTipItemClock = uiToolTip.ItemToolTip()
		self.toolTipItemClock.Hide()
		self.questionDialog = None
		self.cash = 0

		self.itemDict = {}

	def __LoadWindow(self):
		try:
			pyScrLoader = ui.PythonScriptLoader()
			pyScrLoader.LoadScriptFile(self, "uiscript/dailygiftwindow.py")
		except:
			import exception
			exception.Abort("DailyGiftWindow.__LoadWindow")

		try:
			self.__BindObject()
		except:
			import exception
			exception.Abort("DailyGiftWindow.__BindObject")

		try:
			self.__BindEvent()
		except:
			import exception
			exception.Abort("DailyGiftWindow.__BindEvent")

	def __BindObject(self):
		try:
			self.board = self.GetChild("board")
			self.imgGridTableBg = self.GetChild("GridTableBgImage")
			self.wndItemSlot = self.GetChild("ItemSlot")
			self.cashText = self.GetChild("CashText")
			self.toolTipButton = self.GetChild("ToolTipButton")
		except:
			import exception
			exception.Abort("DailyGiftWindow.__BindObject")

	def __BindEvent(self):
		try:
			self.board.SetCloseEvent(ui.__mem_func__(self.Close))

			self.wndItemSlot.SetOverInItemEvent(ui.__mem_func__(self.OverInItem))
			self.wndItemSlot.SetOverOutItemEvent(ui.__mem_func__(self.OverOutItem))
			self.wndItemSlot.SAFE_SetButtonEvent("LEFT", "EXIST", self.OnSelectItemSlot)

			self.toolTipInfo = self.__CreateGameTypeToolTip(localeInfo.DAILY_GIFT_TOOL_TIP, DAILY_GIFT_TOOL_TIP_DICT)
			self.toolTipInfo.SetTop()
			self.toolTipButton.SetToolTipWindow(self.toolTipInfo)
		except:
			import exception
			exception.Abort("DailyGiftWindow.__BindObject")

	def __CreateGameTypeToolTip(self, title, descList):
		toolTip = uiToolTip.ToolTip()
		toolTip.SetTitle(title)

		for desc in descList.itervalues():
			if desc == "[ENTER]":
				toolTip.AppendHorizontalLine()
			else:
				toolTip.AutoAppendTextLine(desc)
				toolTip.AppendSpace(1)

		toolTip.TextAlignHorizonalCenter()
		toolTip.SetTop()
		return toolTip

	def SetItemToolTip(self, toolTipItem):
		self.toolTipItem = toolTipItem

	def ClearItems(self):
		self.itemDict = {}

		if self.slotDayTextList:
			self.slotDayTextList = []

		if self.slotDayArrowAniList:
			self.slotDayArrowAniList = []

		if self.slotDayClockImgList:
			self.slotDayClockImgList = []

		if self.slotDayItemStatusList:
			self.slotDayItemStatusList = []

		if self.slotDayItemCostList:
			self.slotDayItemCostList = []

		for slotIndex in xrange(self.wndItemSlot.GetSlotCount()):
			self.wndItemSlot.ClearSlot(slotIndex)

		self.wndItemSlot.RefreshSlot()

	def SetCash(self, cash):
		self.cash = cash
		if self.cashText:
			self.cashText.SetText(localeInfo.NumberToMoneyString(cash))

	def AddItem(self, day, week, itemVnum, itemCount, collectTime, itemCost, collectStatus):
		self.itemDict.update({day : [week, itemVnum, itemCount, collectTime, itemCost, collectStatus]})
		self.LoadDailyGifts()

	def LoadDailyGifts(self):
		try:
			self.slotDayTextList = []
			self.slotDayArrowAniList = []
			self.slotDayClockImgList = []
			self.slotDayItemStatusList = []
			self.slotDayItemCostList = []

			for key, index in self.itemDict.iteritems():
				day = key
				slotIndex = key - 1

				(week, itemVnum, itemCount, itemCollectTime, itemCost, itemStatus) = self.GetItemData(day)

				## Slot Day Text
				slotDayText = ui.TextLine()
				slotDayText.SetParent(self.imgGridTableBg)
				slotDayText.SetPosition(20 + (50 * slotIndex), 65 + 4)
				slotDayText.SetText(localeInfo.DAILY_GIFT_DAY + " {}".format(slotIndex + 1))
				slotDayText.Show()
				self.slotDayTextList.append(slotDayText)

				## Slot Day Arrow Animation
				slotDayArrowAniImg = ui.AniImageBox()
				slotDayArrowAniImg.SetParent(self)
				for i in xrange(6):
					slotDayArrowAniImg.AppendImage("d:/ymir work/ui/minigame/yutnori/move_arrow/%d.sub" % i)
				slotDayArrowAniImg.SetPosition(35 + (50 * slotIndex) - 5, 15)
				slotDayArrowAniImg.SetDelay(8)
				if itemStatus == GIFT_STATUS_COLLECT:
					slotDayArrowAniImg.Show()
				else:
					slotDayArrowAniImg.Hide()
				self.slotDayArrowAniList.append(slotDayArrowAniImg)

				## Slot Day Clock Expanded Image
				if itemCollectTime > app.GetGlobalTimeStamp():
					slotDayClockImg = ui.ImageBox()
					slotDayClockImg.SetParent(self.imgGridTableBg)
					slotDayClockImg.LoadImage("d:/ymir work/ui/game/daily_gift/clock.tga")
					slotDayClockImg.SetPosition(35 + (50 * slotIndex), 5)
					slotDayClockImg.SetWindowHorizontalAlignLeft()

					
					#slotDayClockImg.SetEvent(ui.__mem_func__(self.ClockImageEventProgress), "mouse_over_in", day)
					#slotDayClockImg.SetEvent(ui.__mem_func__(self.ClockImageEventProgress), "mouse_over_out", 0)

					#slotDayClockImg.SetEvent(ui.__mem_func__(self.ClockImageEventProgress), day)
					#slotDayClockImg.SetEvent(ui.__mem_func__(self.ClockImageEventProgress), 0)


					slotDayClockImg.SetEvent(ui.__mem_func__(self.ClockImageEventProgress), "MOUSE_OVER_IN", day)
					slotDayClockImg.SetEvent(ui.__mem_func__(self.ClockImageEventProgress), "MOUSE_OVER_OUT", 0)


					if itemStatus == GIFT_STATUS_LOCKED:
						slotDayClockImg.Show()
					else:
						slotDayClockImg.Hide()
					self.slotDayClockImgList.append(slotDayClockImg)

				## Slot Item
				self.wndItemSlot.SetItemSlot(slotIndex, itemVnum, itemCount)
				if itemStatus >= GIFT_STATUS_COLLECTED:
					self.wndItemSlot.SetCantMouseEventSlot(slotIndex)
					self.wndItemSlot.DisableHighLightImage(slotIndex)
				elif itemStatus == GIFT_STATUS_COLLECT:
					self.wndItemSlot.AppendHighLightImage(slotIndex,\
						"d:/ymir work/ui/game/glow/slot_glow.tga",\
						0.05,\
						0.0, 1.0,\
						grp.GenerateColor((0.00 / 255.0), (255.00 / 255.0), (0.00 / 255.0), 1.0)\
					)
					self.wndItemSlot.EnableHighLightImage(slotIndex)
				else:
					self.wndItemSlot.SetCoverButton(slotIndex,\
						"d:/ymir work/ui/pet/skill_button/skill_enable_button.sub",\
						"d:/ymir work/ui/pet/skill_button/skill_enable_button.sub",\
						"d:/ymir work/ui/pet/skill_button/skill_enable_button.sub",\
						"d:/ymir work/ui/pet/skill_button/skill_enable_button.sub", False, False)
					self.wndItemSlot.SetAlwaysRenderCoverButton(slotIndex)

				## Slot Item Status Image
				slotDayItemStatusImg = ui.ImageBox()
				slotDayItemStatusImg.SetParent(self.imgGridTableBg)
				slotDayItemStatusImg.LoadImage(GIFT_COLLECT_STATUS_PATH_DICT[itemStatus])
				slotDayItemStatusImg.SetPosition(10 + (50 * slotIndex), 55 + 1)
				slotDayItemStatusImg.Show()
				self.slotDayItemStatusList.append(slotDayItemStatusImg)

				## Slot Item Cost Text
				slotDayItemCostText = ui.TextLine()
				slotDayItemCostText.SetParent(slotDayItemStatusImg)
				slotDayItemCostText.SetPosition(0, -1)
				if itemStatus > GIFT_STATUS_LOCKED:
					slotDayItemCostText.SetText(GIFT_COLLECT_STATUS_TEXT_DICT[itemStatus])
				else:
					slotDayItemCostText.SetText(localeInfo.NumberToMoneyString(itemCost))
				slotDayItemCostText.SetWindowHorizontalAlignCenter()
				slotDayItemCostText.SetWindowVerticalAlignCenter()
				slotDayItemCostText.SetVerticalAlignCenter()
				slotDayItemCostText.SetHorizontalAlignCenter()
				slotDayItemCostText.Show()
				self.slotDayItemCostList.append(slotDayItemCostText)
		except:
			pass

	def GetItemData(self, day):
		if not self.itemDict or not day in self.itemDict:
			return (0, 0, 0, 0, 0, 0)

		week = self.itemDict[day][0]
		itemVnum = self.itemDict[day][1]
		itemCount = self.itemDict[day][2]
		itemCollectTime = self.itemDict[day][3]
		itemCost = self.itemDict[day][4]
		itemStatus = self.itemDict[day][5]

		return (week, itemVnum, itemCount, itemCollectTime, itemCost, itemStatus)

	def OnSelectItemSlot(self, selectedSlotPos):
		if self.questionDialog:
			return

		day = selectedSlotPos + 1
		if not self.itemDict or not day in self.itemDict:
			return

		(week, itemVnum, itemCount, itemCollectTime, itemCost, itemStatus) = self.GetItemData(day)

		if mouseModule.mouseController.isAttached():
			attachedSlotType = mouseModule.mouseController.GetAttachedType()
			attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
			attachedItemVnum = player.GetItemIndex(attachedSlotPos)

			if attachedItemVnum != DAILY_GIFT_TICKET_ITEM:
				return

			if itemStatus != GIFT_STATUS_LOCKED:
				return

			item.SelectItem(itemVnum)

			questionDialog = uiCommon.QuestionDialog()
			questionDialog.SetText(localeInfo.DAILY_GIFT_CONFIRM_COLLECT % (item.GetItemName()))

			questionDialog.SetAcceptEvent(lambda useTicket = True: self.OnCollectItem(useTicket))
			questionDialog.SetCancelEvent(ui.__mem_func__(self.OnCloseQuestionDialog))
			questionDialog.Open()
			questionDialog.slotIndex = selectedSlotPos
			self.questionDialog = questionDialog

			mouseModule.mouseController.DeattachObject()
		else:
			item.SelectItem(itemVnum)

			questionDialog = uiCommon.QuestionDialog()
			if itemCost > 0 and itemStatus == GIFT_STATUS_LOCKED:
				questionDialog.SetText(localeInfo.DAILY_GIFT_CONFIRM_BUY % (item.GetItemName(), localeInfo.NumberToMoneyString(itemCost)))
			else:
				questionDialog.SetText(localeInfo.DAILY_GIFT_CONFIRM_COLLECT % (item.GetItemName()))

			questionDialog.SetAcceptEvent(lambda useTicket = False: self.OnCollectItem(useTicket))
			questionDialog.SetCancelEvent(ui.__mem_func__(self.OnCloseQuestionDialog))
			questionDialog.Open()
			questionDialog.slotIndex = selectedSlotPos
			self.questionDialog = questionDialog

	def OnCloseQuestionDialog(self):
		if not self.questionDialog:
			return

		self.questionDialog.Close()
		self.questionDialog = None

	def OnCollectItem(self, useTicket = 0):
		if not self.questionDialog:
			return

		slotIndex = self.questionDialog.slotIndex
		day = slotIndex + 1
		if not self.itemDict or not day in self.itemDict:
			return

		(week, itemVnum, itemCount, itemCollectTime, itemCost, itemStatus) = self.GetItemData(day)

		self.OnCloseQuestionDialog()

		if useTicket > 0:
			ticketVnum = player.GetItemCountByVnum(DAILY_GIFT_TICKET_ITEM)

			if ticketVnum <= 0:
				self.popup = uiCommon.PopupDialog()
				self.popup.SetWidth(280)
				self.popup.SetText(localeInfo.DAILY_GIFT_NO_TICKET)
				self.popup.Open()
				return

			net.SendDailyGift(DAILY_GIFT_COLLECT_USE_TICKET, slotIndex)
		else:
			if self.cash < itemCost and itemStatus == GIFT_STATUS_LOCKED:
				self.popup = uiCommon.PopupDialog()
				self.popup.SetWidth(280)
				self.popup.SetText(localeInfo.DAILY_GIFT_NO_CASH)
				self.popup.Open()
				return

			net.SendDailyGift(DAILY_GIFT_COLLECT, slotIndex)

	def ClockImageEventProgress(self, event_type, day):
		if "MOUSE_OVER_IN" == event_type:
			if not self.itemDict or not day in self.itemDict:
				return

			(week, itemVnum, itemCount, itemCollectTime, itemCost, itemStatus) = self.GetItemData(day)

			leftSec = max(0, itemCollectTime - app.GetGlobalTimeStamp())
			if self.toolTipItemClock:
				self.toolTipItemClock.ClearToolTip()
				self.toolTipItemClock.AutoAppendTextLine(localeInfo.LEFT_TIME + " : " + localeInfo.SecondToDHMSNew(leftSec),\
					grp.GenerateColor((255.00 / 255), (255.00 / 255), (77.00 / 255), 1.0))
				self.toolTipItemClock.AlignHorizonalCenter()
				self.toolTipItemClock.ShowToolTip()

		elif "MOUSE_OVER_OUT" == event_type:
			if self.toolTipItemClock:
				self.toolTipItemClock.Hide()

	def OverInItem(self, slotIndex):
		day = slotIndex + 1
		if not self.itemDict or not day in self.itemDict:
			return

		(week, itemVnum, itemCount, itemCollectTime, itemCost, itemStatus) = self.GetItemData(day)

		if self.toolTipItem:
			self.toolTipItem.SetItemToolTip(itemVnum)
			if itemCollectTime > app.GetGlobalTimeStamp() or itemStatus == GIFT_STATUS_LOCKED:
				self.toolTipItem.AppendTextLine("[ " + localeInfo.DAILY_GIFT_PRICE_TOOLTIP % (localeInfo.NumberToMoneyString(itemCost) + " ]"), grp.GenerateColor(0.0, 0.8470, 1.0, 1.0)).SetFeather()

	def OverOutItem(self):
		if self.toolTipItem:
			self.toolTipItem.HideToolTip()

	def OnPressEscapeKey(self):
		self.Close()
		return True

	def Close(self):
		net.SendDailyGift(DAILY_GIFT_CLOSE)
		self.Hide()

	def Open(self):
		if self.isLoaded == 0:
			self.isLoaded = 1
			self.__LoadWindow()

		net.SendDailyGift(DAILY_GIFT_OPEN)

		self.Show()
		self.SetTop()
		self.SetCenterPosition()