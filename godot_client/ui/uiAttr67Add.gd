class_name uiAttr67Add
## Port of `client/root/uiattr67add.py` (godot_client/PORTING.md).

const MATERIAL_MAX_COUNT: int = 10 # uiattr67add.py:28
const ROOT_PATH: String = "d:/ymir work/ui/game/attr6th7th/" # uiattr67add.py:29
const SUCCESS_PER_MATERIAL: float = 2.0 # uiattr67add.py:30
const SUPPORT_MAX_COUNT: int = 5 # uiattr67add.py:31


# uiattr67add.py:33 Attr67AddWindow
class Attr67AddWindow extends "res://ui/ui/script_window.gd":
	var is_loaded: bool = false

	var regist_slot = null
	var regist_item_inven_pos: int = -1

	var material_up_button = null
	var material_down_button = null
	var material_count_text = null
	var material_slot = null
	var material_item_vnum: int = -1
	var material_item_count: int = 0

	var support_up_button = null
	var support_down_button = null
	var support_count_text = null
	var support_slot = null
	var support_item_inven_pos: int = -1
	var support_item_vnum: int = -1
	var support_item_count: int = 0
	var support_increase_per: int = 0

	var attr_add_button = null
	var total_success_text = null
	var total_success_per: float = 0.0

	var interface = null
	var inven = null

	var question_button = null
	var question_button_tooltip = null
	var question_button_tooltip_list: Array = []

	var attr_add_question_dlg = null
	var start_pos_x = 0
	var start_pos_y = 0
	var item_tooltip = null

	# uiattr67add.py:34 Attr67AddWindow.__init__
	func _init() -> void:
		super()
		self.is_loaded = false

		self.question_button_tooltip_list = [
			str(localeInfo.Get("ATTR_6TH_7TH_DESC1")),
			str(localeInfo.Get("ATTR_6TH_7TH_DESC2")),
			str(localeInfo.Get("ATTR_6TH_7TH_DESC3")),
			str(localeInfo.Get("ATTR_6TH_7TH_DESC4")),
		]

		self.attr_add_question_dlg = uiCommon.QuestionDialog2.new()
		self.attr_add_question_dlg.Close()

		self.item_tooltip = uiToolTip.ItemToolTip.new()

		self.__LoadWindow()

	# uiattr67add.py:95 Attr67AddWindow.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uiattr67add.py:99 Attr67AddWindow.__LoadWindow
	func __LoadWindow() -> void:
		self.__LoadScript("Attr67AddDialog.py")
		self.__BindObject()
		self.__BindEvent()
		self.is_loaded = true

	# uiattr67add.py:120 Attr67AddWindow.__LoadScript
	func __LoadScript(fileName: String) -> void:
		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "UIScript/" + fileName)

	# uiattr67add.py:124 Attr67AddWindow.__BindObject
	func __BindObject() -> void:
		self.material_up_button = self.GetChild("material_slot_arrow_up_button")
		self.material_down_button = self.GetChild("material_slot_arrow_down_button")
		self.material_count_text = self.GetChild("material_slot_count_text")

		self.support_up_button = self.GetChild("support_slot_arrow_up_button")
		self.support_down_button = self.GetChild("support_slot_arrow_down_button")
		self.support_count_text = self.GetChild("support_slot_count_text")

		self.attr_add_button = self.GetChild("attr_add_button")
		self.regist_slot = self.GetChild("regist_slot")
		self.material_slot = self.GetChild("material_slot")
		self.support_slot = self.GetChild("support_slot")
		self.total_success_text = self.GetChild("TotalSuccessText")

	# uiattr67add.py:150 Attr67AddWindow.__BindEvent
	func __BindEvent() -> void:
		self.GetChild("board").SetCloseEvent(self.Close)

		if self.material_up_button:
			self.material_up_button.SetEvent(self.ClickMaterialButton, true)
		if self.material_down_button:
			self.material_down_button.SetEvent(self.ClickMaterialButton, false)
		if self.material_slot:
			self.material_slot.SetOverInItemEvent(self.OverInMaterialSlot)
			self.material_slot.SetOverOutItemEvent(self.OverOutItem)

		if self.support_up_button:
			self.support_up_button.SetEvent(self.ClickSuppotButton, true)
		if self.support_down_button:
			self.support_down_button.SetEvent(self.ClickSuppotButton, false)
		if self.support_slot:
			self.support_slot.SetOverInItemEvent(self.OverInSupportSlot)
			self.support_slot.SetOverOutItemEvent(self.OverOutItem)

		if self.regist_slot:
			self.regist_slot.SetSelectEmptySlotEvent(self.SelectEmptyRegistSlot)
			self.regist_slot.SetSelectItemSlotEvent(self.SelectItemRegistSlot)
			self.regist_slot.SetOverInItemEvent(self.OverInRegistSlot)
			self.regist_slot.SetOverOutItemEvent(self.OverOutItem)

		if self.attr_add_button:
			self.attr_add_button.SetEvent(self.__ClickAttrAddButton)

		if self.total_success_text:
			self.total_success_text.SetText(str(localeInfo.Get("ATTR_6TH_7TH_TOTAL_SUCCESS_PERCENT")) % [self.total_success_per])

		if self.support_slot:
			self.support_slot.SetSelectEmptySlotEvent(self.SelectEmptySupportSlot)
			self.support_slot.SetSelectItemSlotEvent(self.SelectItemSupportSlot)

		self.question_button = self.GetChild("question_button")
		self.question_button_tooltip = self.__CreateGameTypeToolTip("", self.question_button_tooltip_list)
		self.question_button_tooltip.SetTop()
		self.question_button.SetToolTipWindow(self.question_button_tooltip)

	# uiattr67add.py:197 Attr67AddWindow.ClickMaterialButton
	func ClickMaterialButton(is_up_button_click: bool) -> void:
		if self.material_item_vnum < 0:
			return

		var count: int = self.material_item_count
		if is_up_button_click:
			if count < uiAttr67Add.MATERIAL_MAX_COUNT:
				if count < player.GetItemCountByVnum(self.material_item_vnum):
					count += 1
		else:
			count -= 1

		self.material_item_count = maxi(0, count)
		self.__CalculateTotalSuccessPer()

	# uiattr67add.py:213 Attr67AddWindow.ClickSuppotButton
	func ClickSuppotButton(is_up_button_click: bool) -> void:
		if self.support_item_vnum < 0:
			return
		if self.support_item_inven_pos < 0:
			return

		var count: int = self.support_item_count
		if is_up_button_click:
			if count < uiAttr67Add.SUPPORT_MAX_COUNT:
				if count < player.GetItemCountByVnum(self.support_item_vnum):
					count += 1
		else:
			count -= 1

		self.support_item_count = maxi(0, count)
		self.__CalculateTotalSuccessPer()

	# uiattr67add.py:232 Attr67AddWindow.CantAttachToAttrSlot
	func CantAttachToAttrSlot(inven_slot: int) -> bool:
		var itemIndex = player.GetItemIndex(inven_slot)
		if itemIndex:
			var attrCount: int = 0
			for i in range(player.ATTRIBUTE_SLOT_MAX_NUM):
				if player.GetItemAttribute(inven_slot, i)[0] != 0:
					attrCount += 1
			if attrCount < player.ATTRIBUTE_SLOT_MAX_NUM - 2 or attrCount >= player.ATTRIBUTE_SLOT_MAX_NUM:
				return true
		return false

	# uiattr67add.py:246 Attr67AddWindow.BindInterface (WJ_ENABLE_TRADABLE_ICON)
	func BindInterface(iface) -> void:
		self.interface = iface

	# uiattr67add.py:250 Attr67AddWindow.SetInven (WJ_ENABLE_TRADABLE_ICON)
	func SetInven(inv) -> void:
		self.inven = inv

	# uiattr67add.py:253 Attr67AddWindow.OnTop (WJ_ENABLE_TRADABLE_ICON)
	func OnTop() -> void:
		if self.regist_item_inven_pos >= 0:
			return
		if self.interface:
			self.interface.SetOnTopWindow(player.ON_TOP_WND_ATTR67)
			self.interface.RefreshMarkInventoryBag()

	# uiattr67add.py:261 Attr67AddWindow.__SetOnTopWindowNone
	func __SetOnTopWindowNone() -> void:
		if self.interface:
			self.interface.SetOnTopWindow(player.ON_TOP_WND_NONE)
			self.interface.RefreshMarkInventoryBag()

	# uiattr67add.py:266 Attr67AddWindow.Close
	func Close() -> void:
		if self.item_tooltip:
			self.item_tooltip.HideToolTip()
		if self.attr_add_question_dlg:
			self.attr_add_question_dlg.Close()

		self.__ClearData()
		net.SendAttr67ClosePacket()
		self.Hide()

	# uiattr67add.py:279 Attr67AddWindow.Destroy
	func Destroy() -> void:
		self.ClearDictionary()
		self.is_loaded = false
		self.regist_slot = null
		self.regist_item_inven_pos = -1
		self.material_up_button = null
		self.material_down_button = null
		self.material_count_text = null
		self.material_slot = null
		self.material_item_vnum = -1
		self.material_item_count = 0
		self.support_up_button = null
		self.support_down_button = null
		self.support_count_text = null
		self.support_slot = null
		self.support_item_inven_pos = -1
		self.support_item_vnum = -1
		self.support_item_count = 0
		self.support_increase_per = 0
		self.attr_add_button = null
		self.total_success_text = null
		self.total_success_per = 0.0
		if app.WJ_ENABLE_TRADABLE_ICON:
			self.interface = null
			self.inven = null
		self.question_button = null
		self.question_button_tooltip = null
		self.question_button_tooltip_list = []
		self.attr_add_question_dlg = null
		self.start_pos_x = 0
		self.start_pos_y = 0
		self.item_tooltip = null

	# uiattr67add.py:332 Attr67AddWindow.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		self.Close()
		return true

	# uiattr67add.py:335 Attr67AddWindow.OnUpdate
	func OnUpdate() -> void:
		self.__RangeCheck()

	# uiattr67add.py:338 Attr67AddWindow.OverInMaterialSlot
	func OverInMaterialSlot(_slot_index: int) -> void:
		if self.item_tooltip and self.material_item_vnum >= 0:
			self.item_tooltip.SetItemToolTip(self.material_item_vnum)

	# uiattr67add.py:342 Attr67AddWindow.OverInRegistSlot
	func OverInRegistSlot(_slot_index: int) -> void:
		if self.item_tooltip and self.regist_item_inven_pos >= 0:
			self.item_tooltip.SetInventoryItem(self.regist_item_inven_pos)

	# uiattr67add.py:346 Attr67AddWindow.OverInSupportSlot
	func OverInSupportSlot(_slot_index: int) -> void:
		if self.item_tooltip and self.support_item_inven_pos >= 0:
			self.item_tooltip.SetInventoryItem(self.support_item_inven_pos)

	# uiattr67add.py:350 Attr67AddWindow.OverOutItem
	func OverOutItem() -> void:
		if self.item_tooltip:
			self.item_tooltip.HideToolTip()

	# uiattr67add.py:354 Attr67AddWindow.SelectEmptyRegistSlot
	func SelectEmptyRegistSlot(slot_index: int) -> void:
		if not mouseModule.mouseController.isAttached():
			return

		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedItemVnum = player.GetItemIndex(attachedSlotPos)
		item.SelectItem(attachedItemVnum)

		if player.SLOT_TYPE_INVENTORY != attachedSlotType:
			return
		if attachedSlotPos >= player.ITEM_SLOT_COUNT:
			return
		if not (item.GetItemType() in [item.ITEM_TYPE_WEAPON, item.ITEM_TYPE_ARMOR]):
			return
		if self.CantAttachToAttrSlot(attachedSlotPos):
			return

		mouseModule.mouseController.DeattachObject()

		if self.regist_slot:
			self.regist_item_inven_pos = attachedSlotPos
			self.regist_slot.SetItemSlot(slot_index, attachedItemVnum)
			self.regist_slot.RefreshSlot()

		if self.material_slot:
			item.SelectItem(attachedItemVnum)
			self.material_item_vnum = int(item.GetAttr67MaterialVnum())
			self.material_slot.SetItemSlot(slot_index, self.material_item_vnum)
			self.material_slot.RefreshSlot()

	# uiattr67add.py:388 Attr67AddWindow.SelectItemRegistSlot
	func SelectItemRegistSlot(_slot_index: int) -> void:
		if mouseModule.mouseController.isAttached():
			return
		self.__ClearData()
		self.SetTop()

	# uiattr67add.py:395 Attr67AddWindow.SelectEmptySupportSlot
	func SelectEmptySupportSlot(slot_index: int) -> void:
		if not mouseModule.mouseController.isAttached():
			return

		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedItemVnum = player.GetItemIndex(attachedSlotPos)
		item.SelectItem(attachedItemVnum)

		if attachedItemVnum < 72064 or attachedItemVnum > 72068:
			return

		mouseModule.mouseController.DeattachObject()

		if self.support_slot:
			self.support_item_inven_pos = attachedSlotPos
			self.support_item_vnum = attachedItemVnum
			self.support_item_count = 1
			self.support_increase_per = int(item.GetValue(3))
			self.support_slot.SetItemSlot(slot_index, attachedItemVnum)
			self.support_slot.RefreshSlot()

		self.__CalculateTotalSuccessPer()

	# uiattr67add.py:419 Attr67AddWindow.SelectItemSupportSlot
	func SelectItemSupportSlot(_slot_index: int) -> void:
		if mouseModule.mouseController.isAttached():
			return
		self.__ClearSupportSlot()

	# uiattr67add.py:425 Attr67AddWindow.Show
	func Show() -> void:
		if not self.is_loaded:
			self.__LoadWindow()

		var pos = player.GetMainCharacterPosition()
		self.start_pos_x = pos[0]
		self.start_pos_y = pos[1]
		net.SendAttr67AddPacket()

		self.SetCenterPosition()
		self.SetTop()
		super.Show()

	# uiattr67add.py:436 Attr67AddWindow.__CalculateTotalSuccessPer
	func __CalculateTotalSuccessPer() -> void:
		if self.material_count_text:
			self.material_count_text.SetText(str(self.material_item_count))
		if self.support_count_text:
			self.support_count_text.SetText(str(self.support_item_count))

		self.total_success_per = float((self.material_item_count * uiAttr67Add.SUCCESS_PER_MATERIAL) + (int(self.support_increase_per / uiAttr67Add.SUPPORT_MAX_COUNT) * self.support_item_count))

		if self.total_success_text:
			self.total_success_text.SetText(str(localeInfo.Get("ATTR_6TH_7TH_TOTAL_SUCCESS_PERCENT")) % [self.total_success_per])

	# uiattr67add.py:448 Attr67AddWindow.__CheckCantMouseEvent
	func __CheckCantMouseEvent() -> void:
		if not self.inven:
			return
		var page: int = int(self.inven.GetInventoryPageIndex())
		var min_range: int = page * player.INVENTORY_PAGE_SIZE
		var max_range: int = (page + 1) * player.INVENTORY_PAGE_SIZE

		if self.regist_item_inven_pos >= 0:
			if min_range <= self.regist_item_inven_pos and self.regist_item_inven_pos < max_range:
				self.inven.wndItem.SetCantMouseEventSlot(self.regist_item_inven_pos - min_range)

		if self.support_item_inven_pos >= 0:
			if min_range <= self.support_item_inven_pos and self.support_item_inven_pos < max_range:
				self.inven.wndItem.SetCantMouseEventSlot(self.support_item_inven_pos - min_range)

	# uiattr67add.py:468 Attr67AddWindow.__ClearData
	func __ClearData() -> void:
		self.__ClearRegistSlot()
		self.__ClearMaterialSlot()
		self.__ClearSupportSlot()
		self.__CalculateTotalSuccessPer()

	# uiattr67add.py:481 Attr67AddWindow.__ClearRegistSlot
	func __ClearRegistSlot() -> void:
		self.regist_item_inven_pos = -1
		if self.regist_slot:
			for i in range(self.regist_slot.GetSlotCount()):
				self.regist_slot.ClearSlot(i)
			self.regist_slot.RefreshSlot()

	# uiattr67add.py:489 Attr67AddWindow.__ClearMaterialSlot
	func __ClearMaterialSlot() -> void:
		self.material_item_vnum = -1
		self.material_item_count = 0
		if self.material_slot:
			for i in range(self.material_slot.GetSlotCount()):
				self.material_slot.ClearSlot(i)
			self.material_slot.RefreshSlot()
		self.__CalculateTotalSuccessPer()

	# uiattr67add.py:500 Attr67AddWindow.__ClearSupportSlot
	func __ClearSupportSlot() -> void:
		self.support_item_inven_pos = -1
		self.support_item_count = 0
		if self.support_slot:
			for i in range(self.support_slot.GetSlotCount()):
				self.support_slot.ClearSlot(i)
			self.support_slot.RefreshSlot()
		self.__CalculateTotalSuccessPer()

	# uiattr67add.py:511 Attr67AddWindow.__ClickAttrAddButton
	func __ClickAttrAddButton() -> void:
		if self.regist_item_inven_pos < 0:
			return
		if self.material_item_count <= 0:
			return

		if self.attr_add_question_dlg:
			self.attr_add_question_dlg.SetText1(str(localeInfo.Get("ATTR_6TH_7TH_ADD_QUESTION1")))
			self.attr_add_question_dlg.SetText2(str(localeInfo.Get("ATTR_6TH_7TH_ADD_QUESTION2")))
			self.attr_add_question_dlg.SetAcceptEvent(self.__SendAttr67AddPacket)
			self.attr_add_question_dlg.SetCancelEvent(self.attr_add_question_dlg.Close)
			self.attr_add_question_dlg.Open()

	# uiattr67add.py:525 Attr67AddWindow.__CreateGameTypeToolTip
	func __CreateGameTypeToolTip(_title: String, descList: Array):
		var toolTip = uiToolTip.ToolTip.new()
		toolTip.AppendSpace(7)
		for desc in descList:
			toolTip.AutoAppendTextLine(desc)
		toolTip.AlignHorizonalCenter()
		toolTip.SetTop()
		return toolTip

	# uiattr67add.py:537 Attr67AddWindow.__RangeCheck
	func __RangeCheck() -> void:
		var USE_LIMIT_RANGE: int = 1000
		var pos = player.GetMainCharacterPosition()
		if abs(pos[0] - self.start_pos_x) > USE_LIMIT_RANGE or abs(pos[1] - self.start_pos_y) > USE_LIMIT_RANGE:
			self.Close()

	# uiattr67add.py:544 Attr67AddWindow.__SendAttr67AddPacket
	func __SendAttr67AddPacket() -> void:
		if self.attr_add_question_dlg:
			self.attr_add_question_dlg.Close()
		net.SendAttr67AddPacket(self.regist_item_inven_pos, self.material_item_count, self.support_item_inven_pos, self.support_item_count)
		self.Close()
