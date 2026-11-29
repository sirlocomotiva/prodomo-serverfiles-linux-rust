# Port of `client/root/uigift.py` class `GiftDialog` (line 21).
extends "res://ui/ui/script_window.gd"

var UI
var pop
var pages
var pageCur
var pageNum
var search
var tooltipItem


# uigift.py:22 GiftDialog.__init__
func _init():
	super._init()
	self.UI = {}
	self.pop = null
	self.pages = []
	self.pageCur = 1
	self.pageNum = 0
	self.search = ""
	self.tooltipItem = uiToolTip.ItemToolTip.new()
	if self.tooltipItem:
		self.tooltipItem.Hide()
	self.LoadWindow()


# uigift.py:34 GiftDialog.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uigift.py:37 GiftDialog.LoadWindow
func LoadWindow():
	self.UI["board"] = ui.BoardWithTitleBar.new()
	self.UI["board"].SetSize(500, 320)
	self.UI["board"].SetTitleName(str(uiScriptLocale.Get("GIFT_WINDOW_NAME")))
	self.UI["board"].SetCloseEvent(Callable(self, "Close"))
	self.UI["board"].AddFlag("movable")
	self.UI["board"].AddFlag("float")
	self.UI["board"].Hide()

	self.UI["slots"] = ui.GridSlotWindow.new()
	self.UI["slots"].SetParent(self.UI["board"])
	self.UI["slots"].SetPosition(10, 30)
	self.UI["slots"].SetSize(480, 280)
	self.UI["slots"].ArrangeSlot(0, 15, 8, 32, 31, 0, 0)
	self.UI["slots"].RefreshSlot()
	self.UI["slots"].SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)
	self.UI["slots"].SAFE_SetButtonEvent("LEFT", "EXIST", Callable(self, "OnSelectItemSlot"))
	self.UI["slots"].SAFE_SetButtonEvent("RIGHT", "EXIST", Callable(self, "UnselectItemSlot"))
	self.UI["slots"].SetOverInItemEvent(Callable(self, "OverInItem"))
	self.UI["slots"].SetOverOutItemEvent(Callable(self, "OverOutItem"))

	self.UI["slots"].Show()
	var Y = self.UI["board"].GetHeight() - 30

	self.UI["get_button"] = ui.MakeButton(self.UI["board"], 250, Y, "", "d:/ymir work/ui/public/", "large_Button_01.sub", "large_Button_02.sub", "large_Button_03.sub")
	self.UI["get_button"].SetText(str(uiScriptLocale.Get("GIFT_GET_ALL")))
	self.UI["get_button"].SetEvent(Callable(self, "GetAll"))
	self.UI["get_button"].Show()

	self.UI["pageSlotImage"] = ui.MakeImageBox(self.UI["board"], "d:/ymir work/ui/public/Parameter_Slot_00.sub", self.UI["board"].GetWidth() - 110, Y)
	self.UI["pageSlot"] = ui.MakeTextLine(self.UI["pageSlotImage"])
	self.UI["pageSlot"].SetWindowHorizontalAlignCenter()
	self.UI["pageSlot"].SetHorizontalAlignCenter()
	self.UI["pageSlot"].SetText(str(self.pageCur) + " - " + str(self.pageNum + 1))
	self.UI["pageSlot"].Show()

	## Prev Button
	self.UI["prevButton"] = ui.MakeButton(self.UI["board"], self.UI["board"].GetWidth() - 160, Y, str(uiScriptLocale.Get("GIFT_PREV_PAGE")), "d:/ymir work/ui/public/", "small_button_01.sub", "small_button_02.sub", "small_button_03.sub")
	self.UI["prevButton"].SetText("<<")
	self.UI["prevButton"].SetEvent(Callable(self, "PrepPage"), -1)

	## Next Button
	self.UI["nextButton"] = ui.MakeButton(self.UI["board"], self.UI["board"].GetWidth() - 65, Y, str(uiScriptLocale.Get("GIFT_NEXT_PAGE")), "d:/ymir work/ui/public/", "small_button_01.sub", "small_button_02.sub", "small_button_03.sub")
	self.UI["nextButton"].SetText(">>")
	self.UI["nextButton"].SetEvent(Callable(self, "PrepPage"), 1)

	self.AddFlag("movable")
	self.AddFlag("float")
	self.SetCenterPosition()
	self.Show()


# uigift.py:86 GiftDialog.Open
func Open():
	self.SetCenterPosition()
	self.Show()
	self.UI["board"].Show()
	self.UI["board"].SetCenterPosition()
	self.LoadPage(self.pageCur)


# uigift.py:93 GiftDialog.LoadPage
func LoadPage(page):
	self.pageCur = page
	net.SendChatPacket("/gift_refresh " + str(page))


# uigift.py:97 GiftDialog.PrepPage
func PrepPage(page):
	if (page == 1 and self.pageCur == self.pageNum) or (self.pageCur == 1 and page < 1):
		return
	var next_page = self.pageCur + page
	self.LoadPage(next_page)


# uigift.py:103 GiftDialog.OnUpdate
func OnUpdate():
	self.UI["pageSlot"].SetText(str(self.pageCur) + " - " + str(self.pageNum))


# uigift.py:106 GiftDialog.Close
func Close():
	if null != self.tooltipItem:
		self.tooltipItem.HideToolTip()
	self.Hide()
	self.UI["board"].Hide()
	return true


# uigift.py:113 GiftDialog.Clear
func Clear():
	constInfo.gift_items = {}
	self.Refresh()


# uigift.py:117 GiftDialog.GetItemCount
func GetItemCount(slot):
	var key = int(slot)
	if constInfo.gift_items.has(key):
		return int(constInfo.gift_items[key]["count"])
	return 0


# uigift.py:123 GiftDialog.GetItemID
func GetItemID(slot):
	var key = int(slot)
	if constInfo.gift_items.has(key):
		return int(constInfo.gift_items[key]["vnum"])
	return 0


# uigift.py:130 GiftDialog.GetItemTransmutation (app.ENABLE_CHANGELOOK_SYSTEM)
func GetItemTransmutation(slot):
	var key = int(slot)
	if constInfo.gift_items.has(key) and constInfo.gift_items[key].has("look"):
		return int(constInfo.gift_items[key]["look"])
	return 0


# uigift.py:136 GiftDialog.Refresh
func Refresh():
	for i in range(self.UI["slots"].GetSlotCount()):
		var vnum = self.GetItemID(i)
		var itemCount = self.GetItemCount(i)
		if vnum == 1 or itemCount == 0:
			itemCount = 0
		self.UI["slots"].SetItemSlot(i, vnum, itemCount)

		if app.ENABLE_CHANGELOOK_SYSTEM:
			if self.GetItemTransmutation(i):
				self.UI["slots"].DisableCoverButton(i)
			else:
				self.UI["slots"].EnableCoverButton(i)

	wndMgr.RefreshSlot(self.UI["slots"].GetWindowHandle())
	self.UI["slots"].RefreshSlot()


# uigift.py:152 GiftDialog.__ShowToolTip
func __ShowToolTip(slot):
	if self.tooltipItem:
		self.tooltipItem.ClearToolTip()
		self.tooltipItem.SetCannotUseItemForceSetDisableColor(0)
		var key = int(slot)
		if constInfo.gift_items.has(key):
			var it = constInfo.gift_items[key]
			if it["vnum"] == 1:
				self.tooltipItem.ClearToolTip()
				self.tooltipItem.SetTitle(localeInfo.NumberToMoneyString(it["count"]))
				self.tooltipItem.AppendDescription(str(uiScriptLocale.Get("GIFT_MONEY_DESC")), 26)
				self.tooltipItem.AppendDescription(item.GetItemSummary(), 26, 0xffBEB47D)
				self.tooltipItem.ShowToolTip()
			else:
				if app.ENABLE_CHANGELOOK_SYSTEM:
					self.tooltipItem.AddItemData(int(it["vnum"]), it["sockets"], it["attrs"], 0, player.INVENTORY, -1, it.get("look", 0))
				else:
					self.tooltipItem.AddItemData(int(it["vnum"]), it["sockets"], it["attrs"])
			self.tooltipItem.AppendTextLine("%s |cffFFB96D|h%s|h|r" % [str(uiScriptLocale.Get("GIFT_FROM")), str(it["give"])])
			self.tooltipItem.AppendSpace(3)
			self.tooltipItem.AppendTextLine("%s |cffFFB96D|h%s|h|r" % [str(uiScriptLocale.Get("GIFT_REASON")), str(it["reason"])])
			self.tooltipItem.AppendSpace(3)
		else:
			self.tooltipItem.ClearToolTip()
			self.tooltipItem.HideToolTip()


# uigift.py:179 GiftDialog.OverInItem
func OverInItem(slotIndex):
	self.UI["slots"].SetUsableItem(false)
	self.__ShowToolTip(slotIndex)


# uigift.py:184 GiftDialog.OverOutItem
func OverOutItem():
	self.UI["slots"].SetUsableItem(false)
	if self.tooltipItem:
		self.tooltipItem.ClearToolTip()
		self.tooltipItem.HideToolTip()


# uigift.py:190 GiftDialog.UnselectItemSlot
func UnselectItemSlot(_selectedSlotPos):
	self.__OnClosePopupDialog()


# uigift.py:193 GiftDialog.OnSelectItemSlot
func OnSelectItemSlot(selectedSlotPos):
	var isAttached = mouseModule.mouseController.isAttached()
	if isAttached:
		snd.PlaySound("sound/ui/loginfail.wav")
		mouseModule.mouseController.DeattachObject()
		self.UI["board"].Hide()
	else:
		if not constInfo.gift_items.has(int(selectedSlotPos)):
			self.UI["board"].Hide()
			return

		snd.PlaySound("sound/ui/drop.wav")
		self.Get(selectedSlotPos)


# uigift.py:207 GiftDialog.__OnClosePopupDialog
func __OnClosePopupDialog():
	if self.pop != null:
		if self.pop.IsShow():
			self.pop.Hide()
	self.pop = null


# uigift.py:213 GiftDialog.PopupMessage
func PopupMessage(text):
	var p = uiCommon.PopupDialog.new()
	p.SetText(text)
	p.SetAcceptEvent(Callable(self, "__OnClosePopupDialog"))
	p.Open()
	self.pop = p
	self.pop.SetTop()


# uigift.py:221 GiftDialog.Get
func Get(slot):
	var key = int(slot)
	if constInfo.gift_items.has(key):
		var it = constInfo.gift_items[key]
		item.SelectItem(int(it["vnum"]))
		self.pop = uiCommon.QuestionDialog.new()
		self.pop.SetText(str(uiScriptLocale.Get("GIFT_GET_QUEST")) % item.GetItemName())
		self.pop.SetAcceptEvent(Callable(self, "OnGet").bind(str(it["id"])))
		self.pop.SetCancelEvent(Callable(self, "__OnClosePopupDialog"))
		self.pop.Open()


# uigift.py:232 GiftDialog.GetAll
func GetAll():
	self.pop = uiCommon.QuestionDialog.new()
	self.pop.SetText(str(uiScriptLocale.Get("GIFT_GET_QUEST_ALL")))
	self.pop.SetAcceptEvent(Callable(self, "OnGet").bind(""))
	self.pop.SetCancelEvent(Callable(self, "__OnClosePopupDialog"))
	self.pop.Open()


# uigift.py:239 GiftDialog.OnGet
func OnGet(id):
	net.SendChatPacket("/gift_get " + str(id))
	self.__OnClosePopupDialog()
	if constInfo.gift_items.keys().size() - 1 <= 0:
		self.Close()


# uigift.py:245 GiftDialog.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
