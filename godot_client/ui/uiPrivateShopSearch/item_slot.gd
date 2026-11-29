# Port of `client/root/uiprivateshopsearch.py` class `ItemSlot` (line 901).
extends "res://ui/ui/window.gd"


const PRIVATESHOP_PATH = "d:/ymir work/ui/game/premium_private_shop/"

var mainButton = null
var itemSlot = null
var itemCountText = null
var itemNameText = null
var chequePriceIcon = null
var chequePriceText = null
var goldPriceIcon = null
var goldPriceText = null
var searchSellerContentButton = null
var contactSellerButton = null
var sellerNameText = null

var orig_x = 0
var orig_y = 0
var isSelected: bool = false
var state: int = 0
var size: int = 1
var index: int = -1
var toolTip = null
var fullSellerName: String = ""

var onOverInItemEvent = null
var onOverOutItemEvent = null
var onSelectEvent = null
var onSearchSellerEvent = null
var onContactSellerEvent = null


# uiprivateshopsearch.py:902 ItemSlot.__init__
func _init(parent, x, y, p_size = 1, p_index = -1):
	super._init()

	self.mainButton = ui.Button_.new()
	self.mainButton.SetParent(self)
	self.mainButton.SetPosition(0, 0)
	self.mainButton.SetUpVisual(PRIVATESHOP_PATH + "item_slot_%d_default.sub" % p_size)
	self.mainButton.SetOverVisual(PRIVATESHOP_PATH + "item_slot_%d_over.sub" % p_size)
	self.mainButton.SetDownVisual(PRIVATESHOP_PATH + "item_slot_%d_down.sub" % p_size)
	self.mainButton.SetEvent(Callable(self, "OnSelect"))
	self.mainButton.Show()

	self.itemSlot = ui.GridSlotWindow.new()
	self.itemSlot.SetParent(self.mainButton)
	self.itemSlot.SetPosition(7, 3)
	self.itemSlot.ArrangeSlot(0, 1, p_size, 32, 32, 0, 0)
	self.itemSlot.SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)
	self.itemSlot.SetSize(32, 32 * p_size)
	self.itemSlot.SetOverInItemEvent(Callable(self, "__OnOverInItem"))
	self.itemSlot.SetOverOutItemEvent(Callable(self, "__OnOverOutItem"))
	self.itemSlot.Show()

	self.itemCountText = ui.TextLine_.new()
	self.itemCountText.SetParent(self.mainButton)
	self.itemCountText.SetPosition(48, 0)
	self.itemCountText.SetVerticalAlignCenter()
	self.itemCountText.SetWindowVerticalAlignCenter()
	self.itemCountText.Show()

	self.itemNameText = ui.TextLine_.new()
	self.itemNameText.SetParent(self.mainButton)
	self.itemNameText.SetPosition(73, 0)
	self.itemNameText.SetVerticalAlignCenter()
	self.itemNameText.SetWindowVerticalAlignCenter()
	self.itemNameText.Show()

	self.chequePriceIcon = ui.ImageBox.new()
	self.chequePriceIcon.SetParent(self.mainButton)
	self.chequePriceIcon.SetPosition(215, 0)
	self.chequePriceIcon.LoadImage("d:/ymir work/ui/game/windows/cheque_icon.sub")
	self.chequePriceIcon.SetWindowVerticalAlignCenter()
	self.chequePriceIcon.Show()

	self.chequePriceText = ui.TextLine_.new()
	self.chequePriceText.SetParent(self.mainButton)
	self.chequePriceText.SetPosition(215 + 18, 0)
	self.chequePriceText.SetVerticalAlignCenter()
	self.chequePriceText.SetWindowVerticalAlignCenter()
	self.chequePriceText.Show()

	self.goldPriceIcon = ui.ImageBox.new()
	self.goldPriceIcon.SetParent(self.mainButton)
	self.goldPriceIcon.SetPosition(215 + 35, 0)
	self.goldPriceIcon.LoadImage("d:/ymir work/ui/game/windows/money_icon.sub")
	self.goldPriceIcon.SetWindowVerticalAlignCenter()
	self.goldPriceIcon.Show()

	self.goldPriceText = ui.TextLine_.new()
	self.goldPriceText.SetParent(self.mainButton)
	self.goldPriceText.SetPosition(215 + 35 + 18, 0)
	self.goldPriceText.SetVerticalAlignCenter()
	self.goldPriceText.SetWindowVerticalAlignCenter()
	self.goldPriceText.Show()

	self.searchSellerContentButton = ui.Button_.new()
	self.searchSellerContentButton.SetParent(self.mainButton)
	self.searchSellerContentButton.SetUpVisual(PRIVATESHOP_PATH + "sandglass_button_default.sub")
	self.searchSellerContentButton.SetOverVisual(PRIVATESHOP_PATH + "sandglass_button_over.sub")
	self.searchSellerContentButton.SetDownVisual(PRIVATESHOP_PATH + "sandglass_button_down.sub")
	self.searchSellerContentButton.SetPosition(370, int(self.mainButton.GetHeight() / 2) - int(self.searchSellerContentButton.GetHeight() / 2))
	self.searchSellerContentButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("SEARCH"))
	self.searchSellerContentButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.searchSellerContentButton.SetEvent(Callable(self, "OnSearchSeller"))
	self.searchSellerContentButton.Show()

	self.contactSellerButton = ui.Button_.new()
	self.contactSellerButton.SetParent(self.mainButton)
	self.contactSellerButton.SetUpVisual(PRIVATESHOP_PATH + "letter_button_default.sub")
	self.contactSellerButton.SetOverVisual(PRIVATESHOP_PATH + "letter_button_over.sub")
	self.contactSellerButton.SetDownVisual(PRIVATESHOP_PATH + "letter_button_down.sub")
	self.contactSellerButton.SetPosition(390, int(self.mainButton.GetHeight() / 2) - int(self.contactSellerButton.GetHeight() / 2))
	self.contactSellerButton.SetShowToolTipEvent(Callable(self, "__OnOverInButton").bind("CONTACT"))
	self.contactSellerButton.SetHideToolTipEvent(Callable(self, "__OnOverOutButton"))
	self.contactSellerButton.SetEvent(Callable(self, "OnContactSeller"))
	self.contactSellerButton.Show()

	self.sellerNameText = ui.TextLine_.new()
	self.sellerNameText.SetParent(self.mainButton)
	self.sellerNameText.SetPosition(415, 0)
	self.sellerNameText.SetVerticalAlignCenter()
	self.sellerNameText.SetWindowVerticalAlignCenter()
	self.sellerNameText.Show()

	self.SetParentProxy(parent)
	self.SetSize(self.mainButton.GetWidth(), self.mainButton.GetHeight())
	self.SetPosition(x, y)

	self.orig_x = x
	self.orig_y = y
	self.isSelected = false
	self.state = privateShop.STATE_AVAILABLE
	self.size = p_size
	self.index = p_index
	self.toolTip = null


func _get_tooltip():
	if self.toolTip is WeakRef:
		return self.toolTip.get_ref()
	return self.toolTip


# uiprivateshopsearch.py:1015 ItemSlot.Initialize
func Initialize(p_size):
	self.isSelected = false
	self.state = privateShop.STATE_AVAILABLE
	self.size = p_size

	self.mainButton.SetUpVisual(PRIVATESHOP_PATH + "item_slot_%d_default.sub" % p_size)
	self.mainButton.SetOverVisual(PRIVATESHOP_PATH + "item_slot_%d_over.sub" % p_size)
	self.mainButton.SetDownVisual(PRIVATESHOP_PATH + "item_slot_%d_down.sub" % p_size)
	self.mainButton.SetDiffuseColor(1.0, 1.0, 1.0, 1.0)

	self.itemSlot.ClearAllSlot()
	self.itemSlot.ArrangeSlot(0, 1, p_size, 32, 32, 0, 0)
	self.itemSlot.SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)
	self.itemSlot.SetSize(32, 32 * p_size)

	self.SetSize(self.mainButton.GetWidth(), self.mainButton.GetHeight())

	self.itemNameText.SetVerticalAlignCenter()
	self.itemNameText.SetWindowVerticalAlignCenter()
	self.itemCountText.SetVerticalAlignCenter()
	self.itemCountText.SetWindowVerticalAlignCenter()
	self.chequePriceText.SetVerticalAlignCenter()
	self.chequePriceText.SetWindowVerticalAlignCenter()
	self.goldPriceText.SetVerticalAlignCenter()
	self.goldPriceText.SetWindowVerticalAlignCenter()
	self.sellerNameText.SetVerticalAlignCenter()
	self.sellerNameText.SetWindowVerticalAlignCenter()

	self.searchSellerContentButton.SetPosition(370, int(self.mainButton.GetHeight() / 2) - int(self.searchSellerContentButton.GetHeight() / 2))
	self.contactSellerButton.SetPosition(390, int(self.mainButton.GetHeight() / 2) - int(self.contactSellerButton.GetHeight() / 2))

	self.SetClippingMaskWindow(self.GetParentProxy())


# uiprivateshopsearch.py:1053 ItemSlot.SetToolTip
func SetToolTip(p_toolTip):
	self.toolTip = weakref(p_toolTip)


# uiprivateshopsearch.py:1056 ItemSlot.SetSelected
func SetSelected(selected):
	self.isSelected = selected


# uiprivateshopsearch.py:1059 ItemSlot.IsSelected
func IsSelected():
	return self.isSelected


# uiprivateshopsearch.py:1062 ItemSlot.GetSize
func GetSize():
	return self.size


# uiprivateshopsearch.py:1065 ItemSlot.SetIndex
func SetIndex(p_index):
	self.index = p_index


# uiprivateshopsearch.py:1068 ItemSlot.GetIndex
func GetIndex():
	return self.index


# uiprivateshopsearch.py:1071 ItemSlot.OnSelect
func OnSelect():
	if self.state == privateShop.STATE_REMOVED or self.state == privateShop.STATE_RESTRICTED:
		chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("PRIVATE_SHOP_BUY_ITEM_SELECTED_FAILURE"))
		return

	if self.onSelectEvent:
		var result = self.onSelectEvent.call(self.GetIndex(), not self.IsSelected())
		if result:
			if self.IsSelected():
				self.Unselect()
				self.SetSelected(false)
			else:
				self.Select()
				self.SetSelected(true)


# uiprivateshopsearch.py:1086 ItemSlot.Select
func Select():
	self.mainButton.SetDownVisual(PRIVATESHOP_PATH + "item_slot_%d_default.sub" % self.GetSize())
	self.mainButton.SetUpVisual(PRIVATESHOP_PATH + "item_slot_%d_down.sub" % self.GetSize())


# uiprivateshopsearch.py:1090 ItemSlot.Unselect
func Unselect():
	self.mainButton.SetUpVisual(PRIVATESHOP_PATH + "item_slot_%d_default.sub" % self.GetSize())
	self.mainButton.SetDownVisual(PRIVATESHOP_PATH + "item_slot_%d_down.sub" % self.GetSize())


# uiprivateshopsearch.py:1094 ItemSlot.OnSearchSeller
func OnSearchSeller():
	if self.onSearchSellerEvent:
		self.onSearchSellerEvent.call(self.fullSellerName)


# uiprivateshopsearch.py:1098 ItemSlot.OnContactSeller
func OnContactSeller():
	if self.onContactSellerEvent:
		self.onContactSellerEvent.call(self.fullSellerName)


# uiprivateshopsearch.py:1102 ItemSlot.SetState
func SetState(p_state):
	if p_state == privateShop.STATE_REMOVED:
		if self.IsSelected():
			self.Unselect()
			self.SetSelected(false)

	if self.state == privateShop.STATE_REMOVED:
		return

	self.state = p_state

	if p_state == privateShop.STATE_REMOVED:
		self.mainButton.SetDiffuseColor(1.0, 0.0, 0.0, 1.0)
	elif p_state == privateShop.STATE_RESTRICTED:
		self.mainButton.SetDiffuseColor(1.0, 1.0, 0.0, 1.0)
	elif p_state == privateShop.STATE_AVAILABLE:
		self.mainButton.SetDiffuseColor(1.0, 1.0, 1.0, 1.0)


# uiprivateshopsearch.py:1127 ItemSlot.SetItem
func SetItem(item_vnum):
	self.itemSlot.SetItemSlot(0, item_vnum)


# uiprivateshopsearch.py:1130 ItemSlot.SetSellerName
func SetSellerName(p_name):
	var s = str(p_name)
	self.fullSellerName = s
	self.sellerNameText.SetText(s)

	var maxLen = s.length()
	while maxLen > 1 and self.sellerNameText.GetTextSize()[0] >= 100:
		maxLen -= 1
		self.sellerNameText.SetText(s.substr(0, maxLen))

	if maxLen != s.length():
		var shortenedName = s.substr(0, max(0, maxLen - 1)) + ".."
		self.sellerNameText.SetText(shortenedName)


# uiprivateshopsearch.py:1143 ItemSlot.SetItemName
func SetItemName(p_name):
	var s = str(p_name)
	self.itemNameText.SetText(s)

	var maxLen = s.length()
	while maxLen > 1 and self.itemNameText.GetTextSize()[0] >= 125:
		maxLen -= 1
		self.itemNameText.SetText(s.substr(0, maxLen))

	if maxLen != s.length():
		var shortenedName = s.substr(0, max(0, maxLen - 1)) + ".."
		self.itemNameText.SetText(shortenedName)


# uiprivateshopsearch.py:1155 ItemSlot.SetItemCount
func SetItemCount(count):
	self.itemCountText.SetText("x" + str(count))


# uiprivateshopsearch.py:1158 ItemSlot.SetGoldPrice
func SetGoldPrice(goldPrice):
	self.goldPriceText.SetText(localeInfo.NumberToMoneyStringNoUnit(goldPrice))


# uiprivateshopsearch.py:1161 ItemSlot.SetChequePrice
func SetChequePrice(chequePrice):
	self.chequePriceText.SetText(localeInfo.NumberToMoneyStringNoUnit(chequePrice))


# uiprivateshopsearch.py:1164 ItemSlot.SetOnOverInItemEvent
func SetOnOverInItemEvent(ev):
	self.onOverInItemEvent = ev


# uiprivateshopsearch.py:1167 ItemSlot.SetOnOverOutItemEvent
func SetOnOverOutItemEvent(ev):
	self.onOverOutItemEvent = ev


# uiprivateshopsearch.py:1170 ItemSlot.__OnOverInItem
func __OnOverInItem(_slotIndex = 0):
	if self.onOverInItemEvent:
		self.onOverInItemEvent.call(self.GetIndex())


# uiprivateshopsearch.py:1173 ItemSlot.__OnOverOutItem
func __OnOverOutItem():
	if self.onOverOutItemEvent:
		self.onOverOutItemEvent.call()


# uiprivateshopsearch.py:1176 ItemSlot.SetOnSelectEvent
func SetOnSelectEvent(ev):
	self.onSelectEvent = ev


# uiprivateshopsearch.py:1179 ItemSlot.SetOnSearchSellerEvent
func SetOnSearchSellerEvent(ev):
	self.onSearchSellerEvent = ev


# uiprivateshopsearch.py:1182 ItemSlot.SetOnContactSellerEvent
func SetOnContactSellerEvent(ev):
	self.onContactSellerEvent = ev


# uiprivateshopsearch.py:1185 ItemSlot.SetOriginalPosition
func SetOriginalPosition(x, y):
	self.orig_x = x
	self.orig_y = y


# uiprivateshopsearch.py:1189 ItemSlot.AdjustPosition
func AdjustPosition(x = 0, y = 0):
	self.SetPosition(self.orig_x + x, self.orig_y + y)


# uiprivateshopsearch.py:1192 ItemSlot.__OnOverInButton
func __OnOverInButton(button):
	var tt = _get_tooltip()
	if not tt:
		return

	tt.ClearToolTip()
	var text = ""
	if button == "SEARCH":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_SEARCH_SELLER"))
	elif button == "CONTACT":
		text = str(uiScriptLocale.Get("PRIVATESHOPSEARCH_CONTACT_SELLER"))

	tt.SetThinBoardSize(text.length() * 4 + 50, 10)
	tt.AppendTextLine(text, tt.SPECIAL_TITLE_COLOR)
	tt.ShowToolTip()


# uiprivateshopsearch.py:1210 ItemSlot.__OnOverOutButton
func __OnOverOutButton():
	var tt = _get_tooltip()
	if tt:
		tt.HideToolTip()
