class_name uidailygift
## Port of `client/root/uidailygift.py` (godot_client/PORTING.md).

const DAILY_GIFT_CLOSE = 0 # uidailygift.py:21
const DAILY_GIFT_OPEN = 1 # uidailygift.py:22
const DAILY_GIFT_COLLECT = 2 # uidailygift.py:23
const DAILY_GIFT_COLLECT_USE_TICKET = 3 # uidailygift.py:24
const DAILY_GIFT_RESET = 4 # uidailygift.py:25

const DAILY_GIFT_TICKET_ITEM = 72319 # uidailygift.py:27

const GIFT_STATUS_LOCKED = 0 # uidailygift.py:29
const GIFT_STATUS_COLLECT = 1 # uidailygift.py:30
const GIFT_STATUS_COLLECTED = 2 # uidailygift.py:31

const GIFT_COLLECT_STATUS_PATH_DICT = { # uidailygift.py:33
	0: "d:/ymir work/ui/game/daily_gift/collect_0.tga",
	1: "d:/ymir work/ui/game/daily_gift/collect_1.tga",
	2: "d:/ymir work/ui/game/daily_gift/collect_2.tga",
}

static var _gift_collect_status_text_dict: Dictionary = {}
static var GIFT_COLLECT_STATUS_TEXT_DICT: Dictionary: # uidailygift.py:39
	get:
		if _gift_collect_status_text_dict.is_empty():
			_gift_collect_status_text_dict = {
				0: "",
				1: str(localeInfo.Get("DAILY_GIFT_COLLECT")),
				2: "",
			}
		return _gift_collect_status_text_dict
	set(v):
		_gift_collect_status_text_dict = v
static var _daily_gift_tool_tip_dict: Dictionary = {}
static var DAILY_GIFT_TOOL_TIP_DICT: Dictionary: # uidailygift.py:45
	get:
		if _daily_gift_tool_tip_dict.is_empty():
			_daily_gift_tool_tip_dict = {
				1: str(localeInfo.Get("DAILY_GIFT_TOOL_TIP_01")),
				2: str(localeInfo.Get("DAILY_GIFT_TOOL_TIP_02")),
				3: str(localeInfo.Get("DAILY_GIFT_TOOL_TIP_03")),
				4: str(localeInfo.Get("DAILY_GIFT_TOOL_TIP_04")),
				5: "[ENTER]",
				6: str(localeInfo.Get("DAILY_GIFT_TOOL_TIP_05")),
				7: str(localeInfo.Get("DAILY_GIFT_TOOL_TIP_06")),
				8: str(localeInfo.Get("DAILY_GIFT_TOOL_TIP_07")),
				9: str(localeInfo.Get("DAILY_GIFT_TOOL_TIP_08")),
			}
		return _daily_gift_tool_tip_dict
	set(v):
		_daily_gift_tool_tip_dict = v

# uidailygift.py:57 DailyGiftWindow
class DailyGiftWindow extends ui.ScriptWindow:
	var isLoaded
	var slotDayTextList
	var slotDayArrowAniList
	var slotDayClockImgList
	var slotDayItemStatusList
	var slotDayItemCostList
	var toolTipItem
	var toolTipItemClock
	var questionDialog
	var _questionSlotIndex
	var popup
	var cash
	var itemDict
	var board
	var imgGridTableBg
	var wndItemSlot
	var cashText
	var toolTipButton
	var toolTipInfo

	# uidailygift.py:58 DailyGiftWindow.__init__
	func _init():
		super._init()
		self.__Initialize()

	# uidailygift.py:66 DailyGiftWindow.__Initialize
	func __Initialize():
		self.isLoaded = 0

		self.slotDayTextList = []
		self.slotDayArrowAniList = []
		self.slotDayClockImgList = []
		self.slotDayItemStatusList = []
		self.slotDayItemCostList = []

		self.toolTipItem = null
		self.toolTipItemClock = uiToolTip.ItemToolTip.new()
		if self.toolTipItemClock:
			self.toolTipItemClock.Hide()
		self.questionDialog = null
		self._questionSlotIndex = -1
		self.popup = null
		self.cash = 0

		self.itemDict = {}

	# uidailygift.py:83 DailyGiftWindow.__LoadWindow
	func __LoadWindow():
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "uiscript/dailygiftwindow.py")
		self.__BindObject()
		self.__BindEvent()

	# uidailygift.py:101 DailyGiftWindow.__BindObject
	func __BindObject():
		self.board = self.GetChild("board")
		self.imgGridTableBg = self.GetChild("GridTableBgImage")
		self.wndItemSlot = self.GetChild("ItemSlot")
		self.cashText = self.GetChild("CashText")
		self.toolTipButton = self.GetChild("ToolTipButton")

	# uidailygift.py:112 DailyGiftWindow.__BindEvent
	func __BindEvent():
		self.board.SetCloseEvent(Callable(self, "Close"))

		self.wndItemSlot.SetOverInItemEvent(Callable(self, "OverInItem"))
		self.wndItemSlot.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		self.wndItemSlot.SAFE_SetButtonEvent("LEFT", "EXIST", Callable(self, "OnSelectItemSlot"))

		self.toolTipInfo = self.__CreateGameTypeToolTip(str(localeInfo.Get("DAILY_GIFT_TOOL_TIP")), uidailygift.DAILY_GIFT_TOOL_TIP_DICT)
		if self.toolTipInfo:
			self.toolTipInfo.SetTop()
			self.toolTipButton.SetToolTipWindow(self.toolTipInfo)

	# uidailygift.py:127 DailyGiftWindow.__CreateGameTypeToolTip
	func __CreateGameTypeToolTip(title, descList):
		var toolTip = uiToolTip.ToolTip.new()
		toolTip.SetTitle(title)

		for desc in descList.values():
			if desc == "[ENTER]":
				toolTip.AppendHorizontalLine()
			else:
				toolTip.AutoAppendTextLine(desc)
				toolTip.AppendSpace(1)

		toolTip.TextAlignHorizonalCenter()
		toolTip.SetTop()
		return toolTip

	# uidailygift.py:142 DailyGiftWindow.SetItemToolTip
	func SetItemToolTip(p_toolTipItem):
		self.toolTipItem = p_toolTipItem

	# uidailygift.py:145 DailyGiftWindow.ClearItems
	func ClearItems():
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

		if self.wndItemSlot:
			for slotIndex in range(self.wndItemSlot.GetSlotCount()):
				self.wndItemSlot.ClearSlot(slotIndex)
			self.wndItemSlot.RefreshSlot()

	# uidailygift.py:168 DailyGiftWindow.SetCash
	func SetCash(p_cash):
		self.cash = p_cash
		if self.cashText:
			self.cashText.SetText(localeInfo.NumberToMoneyString(p_cash))

	# uidailygift.py:173 DailyGiftWindow.AddItem
	func AddItem(day, week, itemVnum, itemCount, collectTime, itemCost, collectStatus):
		self.itemDict[day] = [week, itemVnum, itemCount, collectTime, itemCost, collectStatus]
		self.LoadDailyGifts()

	# uidailygift.py:177 DailyGiftWindow.LoadDailyGifts
	func LoadDailyGifts():
		if self.imgGridTableBg == null or self.wndItemSlot == null:
			return
		self.slotDayTextList = []
		self.slotDayArrowAniList = []
		self.slotDayClockImgList = []
		self.slotDayItemStatusList = []
		self.slotDayItemCostList = []

		for key in self.itemDict.keys():
			var day = key
			var slotIndex = key - 1

			var data = self.GetItemData(day)
			var itemVnum = data[1]
			var itemCount = data[2]
			var itemCollectTime = data[3]
			var itemCost = data[4]
			var itemStatus = data[5]

			## Slot Day Text
			var slotDayText = ui.TextLine_.new()
			slotDayText.SetParent(self.imgGridTableBg)
			slotDayText.SetPosition(20 + (50 * slotIndex), 65 + 4)
			slotDayText.SetText(str(localeInfo.Get("DAILY_GIFT_DAY")) + " %d" % (slotIndex + 1))
			slotDayText.Show()
			self.slotDayTextList.append(slotDayText)

			## Slot Day Arrow Animation
			var slotDayArrowAniImg = ui.AniImageBox.new()
			slotDayArrowAniImg.SetParent(self)
			for i in range(6):
				slotDayArrowAniImg.AppendImage("d:/ymir work/ui/minigame/yutnori/move_arrow/%d.sub" % i)
			slotDayArrowAniImg.SetPosition(35 + (50 * slotIndex) - 5, 15)
			slotDayArrowAniImg.SetDelay(8)
			if itemStatus == uidailygift.GIFT_STATUS_COLLECT:
				slotDayArrowAniImg.Show()
			else:
				slotDayArrowAniImg.Hide()
			self.slotDayArrowAniList.append(slotDayArrowAniImg)

			## Slot Day Clock Expanded Image
			if itemCollectTime > app.GetGlobalTimeStamp():
				var slotDayClockImg = ui.ImageBox.new()
				slotDayClockImg.SetParent(self.imgGridTableBg)
				slotDayClockImg.LoadImage("d:/ymir work/ui/game/daily_gift/clock.tga")
				slotDayClockImg.SetPosition(35 + (50 * slotIndex), 5)
				slotDayClockImg.SetWindowHorizontalAlignLeft()
				slotDayClockImg.SetEvent(Callable(self, "ClockImageEventProgress"), "MOUSE_OVER_IN", day)
				slotDayClockImg.SetEvent(Callable(self, "ClockImageEventProgress"), "MOUSE_OVER_OUT", 0)

				if itemStatus == uidailygift.GIFT_STATUS_LOCKED:
					slotDayClockImg.Show()
				else:
					slotDayClockImg.Hide()
				self.slotDayClockImgList.append(slotDayClockImg)

			## Slot Item
			self.wndItemSlot.SetItemSlot(slotIndex, itemVnum, itemCount)
			if itemStatus >= uidailygift.GIFT_STATUS_COLLECTED:
				self.wndItemSlot.SetCantMouseEventSlot(slotIndex)
				self.wndItemSlot.DisableHighLightImage(slotIndex)
			elif itemStatus == uidailygift.GIFT_STATUS_COLLECT:
				self.wndItemSlot.AppendHighLightImage(
					slotIndex,
					"d:/ymir work/ui/game/glow/slot_glow.tga",
					0.05,
					0.0, 1.0,
					grp.GenerateColor(0.0 / 255.0, 255.0 / 255.0, 0.0 / 255.0, 1.0)
				)
				self.wndItemSlot.EnableHighLightImage(slotIndex)
			else:
				self.wndItemSlot.SetCoverButton(
					slotIndex,
					"d:/ymir work/ui/pet/skill_button/skill_enable_button.sub",
					"d:/ymir work/ui/pet/skill_button/skill_enable_button.sub",
					"d:/ymir work/ui/pet/skill_button/skill_enable_button.sub",
					"d:/ymir work/ui/pet/skill_button/skill_enable_button.sub", false, false
				)
				self.wndItemSlot.SetAlwaysRenderCoverButton(slotIndex)

			## Slot Item Status Image
			var slotDayItemStatusImg = ui.ImageBox.new()
			slotDayItemStatusImg.SetParent(self.imgGridTableBg)
			slotDayItemStatusImg.LoadImage(uidailygift.GIFT_COLLECT_STATUS_PATH_DICT[itemStatus])
			slotDayItemStatusImg.SetPosition(10 + (50 * slotIndex), 55 + 1)
			slotDayItemStatusImg.Show()
			self.slotDayItemStatusList.append(slotDayItemStatusImg)

			## Slot Item Cost Text
			var slotDayItemCostText = ui.TextLine_.new()
			slotDayItemCostText.SetParent(slotDayItemStatusImg)
			slotDayItemCostText.SetPosition(0, -1)
			if itemStatus > uidailygift.GIFT_STATUS_LOCKED:
				slotDayItemCostText.SetText(uidailygift.GIFT_COLLECT_STATUS_TEXT_DICT[itemStatus])
			else:
				slotDayItemCostText.SetText(localeInfo.NumberToMoneyString(itemCost))
			slotDayItemCostText.SetWindowHorizontalAlignCenter()
			slotDayItemCostText.SetWindowVerticalAlignCenter()
			slotDayItemCostText.SetVerticalAlignCenter()
			slotDayItemCostText.SetHorizontalAlignCenter()
			slotDayItemCostText.Show()
			self.slotDayItemCostList.append(slotDayItemCostText)

	# uidailygift.py:282 DailyGiftWindow.GetItemData
	func GetItemData(day):
		if not self.itemDict or not self.itemDict.has(day):
			return [0, 0, 0, 0, 0, 0]

		var entry = self.itemDict[day]
		return [entry[0], entry[1], entry[2], entry[3], entry[4], entry[5]]

	# uidailygift.py:295 DailyGiftWindow.OnSelectItemSlot
	func OnSelectItemSlot(selectedSlotPos):
		if self.questionDialog:
			return

		var day = selectedSlotPos + 1
		if not self.itemDict or not self.itemDict.has(day):
			return

		var data = self.GetItemData(day)
		var itemVnum = data[1]
		var itemCost = data[4]
		var itemStatus = data[5]

		if mouseModule.mouseController.isAttached():
			var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			var attachedItemVnum = player.GetItemIndex(attachedSlotPos)

			if attachedItemVnum != uidailygift.DAILY_GIFT_TICKET_ITEM:
				return

			if itemStatus != uidailygift.GIFT_STATUS_LOCKED:
				return

			item.SelectItem(itemVnum)

			var qd = uiCommon.QuestionDialog.new()
			qd.SetText(str(localeInfo.Get("DAILY_GIFT_CONFIRM_COLLECT")) % item.GetItemName())
			qd.SetAcceptEvent(Callable(self, "OnCollectItem").bind(true))
			qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
			qd.Open()
			self._questionSlotIndex = selectedSlotPos
			self.questionDialog = qd

			mouseModule.mouseController.DeattachObject()
		else:
			item.SelectItem(itemVnum)

			var qd = uiCommon.QuestionDialog.new()
			if itemCost > 0 and itemStatus == uidailygift.GIFT_STATUS_LOCKED:
				qd.SetText(str(localeInfo.Get("DAILY_GIFT_CONFIRM_BUY")) % [item.GetItemName(), localeInfo.NumberToMoneyString(itemCost)])
			else:
				qd.SetText(str(localeInfo.Get("DAILY_GIFT_CONFIRM_COLLECT")) % item.GetItemName())

			qd.SetAcceptEvent(Callable(self, "OnCollectItem").bind(false))
			qd.SetCancelEvent(Callable(self, "OnCloseQuestionDialog"))
			qd.Open()
			self._questionSlotIndex = selectedSlotPos
			self.questionDialog = qd

	# uidailygift.py:345 DailyGiftWindow.OnCloseQuestionDialog
	func OnCloseQuestionDialog():
		if not self.questionDialog:
			return

		self.questionDialog.Close()
		self.questionDialog = null
		self._questionSlotIndex = -1

	# uidailygift.py:352 DailyGiftWindow.OnCollectItem
	func OnCollectItem(useTicket = 0):
		if not self.questionDialog:
			return

		var slotIndex = self._questionSlotIndex
		var day = slotIndex + 1
		if not self.itemDict or not self.itemDict.has(day):
			return

		var data = self.GetItemData(day)
		var itemCost = data[4]
		var itemStatus = data[5]

		self.OnCloseQuestionDialog()

		if int(useTicket) > 0:
			var ticketVnum = player.GetItemCountByVnum(uidailygift.DAILY_GIFT_TICKET_ITEM)

			if ticketVnum <= 0:
				self.popup = uiCommon.PopupDialog.new()
				self.popup.SetWidth(280)
				self.popup.SetText(str(localeInfo.Get("DAILY_GIFT_NO_TICKET")))
				self.popup.Open()
				return

			net.SendDailyGift(uidailygift.DAILY_GIFT_COLLECT_USE_TICKET, slotIndex)
		else:
			if self.cash < itemCost and itemStatus == uidailygift.GIFT_STATUS_LOCKED:
				self.popup = uiCommon.PopupDialog.new()
				self.popup.SetWidth(280)
				self.popup.SetText(str(localeInfo.Get("DAILY_GIFT_NO_CASH")))
				self.popup.Open()
				return

			net.SendDailyGift(uidailygift.DAILY_GIFT_COLLECT, slotIndex)

	# uidailygift.py:388 DailyGiftWindow.ClockImageEventProgress
	func ClockImageEventProgress(event_type, day):
		if "MOUSE_OVER_IN" == event_type:
			if not self.itemDict or not self.itemDict.has(day):
				return

			var data = self.GetItemData(day)
			var itemCollectTime = data[3]

			var leftSec = maxi(0, itemCollectTime - app.GetGlobalTimeStamp())
			if self.toolTipItemClock:
				self.toolTipItemClock.ClearToolTip()
				self.toolTipItemClock.AutoAppendTextLine(
					str(localeInfo.Get("LEFT_TIME")) + " : " + str(localeInfo.SecondToDHMSNew(leftSec)),
					grp.GenerateColor(255.0 / 255.0, 255.0 / 255.0, 77.0 / 255.0, 1.0)
				)
				self.toolTipItemClock.AlignHorizonalCenter()
				self.toolTipItemClock.ShowToolTip()

		elif "MOUSE_OVER_OUT" == event_type:
			if self.toolTipItemClock:
				self.toolTipItemClock.Hide()

	# uidailygift.py:408 DailyGiftWindow.OverInItem
	func OverInItem(slotIndex):
		var day = slotIndex + 1
		if not self.itemDict or not self.itemDict.has(day):
			return

		var data = self.GetItemData(day)
		var itemVnum = data[1]
		var itemCollectTime = data[3]
		var itemCost = data[4]
		var itemStatus = data[5]

		if self.toolTipItem:
			self.toolTipItem.SetItemToolTip(itemVnum)
			if itemCollectTime > app.GetGlobalTimeStamp() or itemStatus == uidailygift.GIFT_STATUS_LOCKED:
				self.toolTipItem.AppendTextLine(
					"[ " + (str(localeInfo.Get("DAILY_GIFT_PRICE_TOOLTIP")) % (localeInfo.NumberToMoneyString(itemCost) + " ]")),
					grp.GenerateColor(0.0, 0.8470, 1.0, 1.0)
				).SetFeather()

	# uidailygift.py:421 DailyGiftWindow.OverOutItem
	func OverOutItem():
		if self.toolTipItem:
			self.toolTipItem.HideToolTip()

	# uidailygift.py:425 DailyGiftWindow.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Close()
		return true

	# uidailygift.py:429 DailyGiftWindow.Close
	func Close():
		net.SendDailyGift(uidailygift.DAILY_GIFT_CLOSE)
		self.Hide()

	# uidailygift.py:433 DailyGiftWindow.Open
	func Open():
		if self.isLoaded == 0:
			self.isLoaded = 1
			self.__LoadWindow()

		net.SendDailyGift(uidailygift.DAILY_GIFT_OPEN)

		self.Show()
		self.SetTop()
		self.SetCenterPosition()
