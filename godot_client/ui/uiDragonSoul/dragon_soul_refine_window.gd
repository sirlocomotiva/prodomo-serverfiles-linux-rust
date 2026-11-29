# Port of `client/root/uidragonsoul.py` class `DragonSoulRefineWindow` (line 887).
extends "res://ui/ui/script_window.gd"

const REFINE_TYPE_GRADE: int = 0
const REFINE_TYPE_STEP: int = 1
const REFINE_TYPE_STRENGTH: int = 2
const REFINE_STONE_SLOT: int = 0
const DRAGON_SOUL_SLOT: int = 1
const INVALID_DRAGON_SOUL_INFO: int = -1

var tooltipItem = null
var sellingSlotNumber: int = -1
var isLoaded: int = 0
var rafinare1: int = 0
var rafinarezaman2: float = 0.0
var refineChoiceButtonDict = null
var doRefineButton = null
var doAllRefineButton = null
var wndMoney = null
var board = null
var wndRefineSlot = null
var wndResultSlot = null
var wndPopupDialog = null
var currentRefineType: int = 0
var refineItemInfo: Dictionary = {}
var resultItemInfo: Dictionary = {}
var currentRecipe: Dictionary = {}
var refineSlotLockStartIndex: int = 1
var wndInventory = null
var wndDragonSoul = null


static func _get_ds_sub_header(refineType: int) -> int:
	if refineType == REFINE_TYPE_GRADE:
		return player.DS_SUB_HEADER_DO_UPGRADE
	elif refineType == REFINE_TYPE_STEP:
		return player.DS_SUB_HEADER_DO_IMPROVEMENT
	return player.DS_SUB_HEADER_DO_REFINE


# uidragonsoul.py:898 DragonSoulRefineWindow.__init__
func _init() -> void:
	super()
	self.tooltipItem = null
	self.sellingSlotNumber = -1
	self.isLoaded = 0
	self.rafinare1 = 0
	self.rafinarezaman2 = 0.0
	self.refineChoiceButtonDict = null
	self.doRefineButton = null
	self.wndMoney = null
	self.SetWindowName("DragonSoulRefineWindow")
	self.__LoadWindow()


# uidragonsoul.py:911 DragonSoulRefineWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uidragonsoul.py:918 DragonSoulRefineWindow.__LoadWindow
func __LoadWindow() -> void:
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, str(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH")) + "dragonsoulrefinewindow.py")

	if localeInfo.IsARABIC():
		self.board = self.GetChild("DragonSoulRefineWindowBaseImage")
		self.board.SetScale(-1.0, 1.0)
		self.board.SetRenderingRect(-1.0, 0.0, 1.0, 0.0)

	var refineSlot = self.GetChild("RefineSlot")
	var resultSlot = self.GetChild("ResultSlot")
	self.GetChild("TitleBar").SetCloseEvent(self.Close)
	self.refineChoiceButtonDict = {
		REFINE_TYPE_GRADE: self.GetChild("GradeButton"),
		REFINE_TYPE_STEP: self.GetChild("StepButton"),
		REFINE_TYPE_STRENGTH: self.GetChild("StrengthButton"),
	}
	self.wndMoney = self.GetChild("Money_Slot")
	self.doRefineButton = self.GetChild("DoRefineButton")
	self.doAllRefineButton = self.GetChild("DoAllRefineButton")

	refineSlot.SetOverInItemEvent(self.__OverInRefineItem)
	refineSlot.SetOverOutItemEvent(self.__OverOutItem)
	refineSlot.SetSelectEmptySlotEvent(self.__SelectRefineEmptySlot)
	refineSlot.SetSelectItemSlotEvent(self.__SelectRefineItemSlot)
	refineSlot.SetUseSlotEvent(self.__SelectRefineItemSlot)
	refineSlot.SetUnselectItemSlotEvent(self.__SelectRefineItemSlot)

	resultSlot.SetOverInItemEvent(self.__OverInResultItem)
	resultSlot.SetOverOutItemEvent(self.__OverOutItem)
	self.wndRefineSlot = refineSlot
	self.wndResultSlot = resultSlot

	self.refineChoiceButtonDict[REFINE_TYPE_GRADE].SetToggleDownEvent(self.__ToggleDownGradeButton)
	self.refineChoiceButtonDict[REFINE_TYPE_STEP].SetToggleDownEvent(self.__ToggleDownStepButton)
	self.refineChoiceButtonDict[REFINE_TYPE_STRENGTH].SetToggleDownEvent(self.__ToggleDownStrengthButton)
	self.refineChoiceButtonDict[REFINE_TYPE_GRADE].SetToggleUpEvent(func(): self.__ToggleUpButton(REFINE_TYPE_GRADE))
	self.refineChoiceButtonDict[REFINE_TYPE_STEP].SetToggleUpEvent(func(): self.__ToggleUpButton(REFINE_TYPE_STEP))
	self.refineChoiceButtonDict[REFINE_TYPE_STRENGTH].SetToggleUpEvent(func(): self.__ToggleUpButton(REFINE_TYPE_STRENGTH))
	self.doRefineButton.SetEvent(self.__PressDoRefineButton)
	self.doAllRefineButton.SetEvent(self.__PressDoAllRefineButton)

	self.wndPopupDialog = uiCommon.PopupDialog.new()

	self.currentRefineType = REFINE_TYPE_GRADE
	self.refineItemInfo = {}
	self.resultItemInfo = {}
	self.currentRecipe = {}

	self.wndMoney.SetText(localeInfo.NumberToMoneyString(0))
	self.refineChoiceButtonDict[REFINE_TYPE_GRADE].Down()
	self.__Initialize()


# uidragonsoul.py:987 DragonSoulRefineWindow.Destroy
func Destroy() -> void:
	self.ClearDictionary()
	self.tooltipItem = null
	self.doAllRefineButton = null


# uidragonsoul.py:1002 DragonSoulRefineWindow.Close
func Close() -> void:
	if null != self.tooltipItem:
		self.tooltipItem.HideToolTip()
	self.__FlushRefineItemSlot()
	player.SendDragonSoulRefine(player.DRAGON_SOUL_REFINE_CLOSE)
	self.Hide()


# uidragonsoul.py:1010 DragonSoulRefineWindow.Show
func Show() -> void:
	self.__LoadWindow()
	self.currentRefineType = REFINE_TYPE_GRADE
	self.wndMoney.SetText(localeInfo.NumberToMoneyString(0))
	self.refineChoiceButtonDict[REFINE_TYPE_GRADE].Down()
	self.refineChoiceButtonDict[REFINE_TYPE_STEP].SetUp()
	self.refineChoiceButtonDict[REFINE_TYPE_STRENGTH].SetUp()

	self.Refresh()
	super.Show()


# uidragonsoul.py:1021 DragonSoulRefineWindow.SetItemToolTip
func SetItemToolTip(tt) -> void:
	self.tooltipItem = tt


# uidragonsoul.py:1025 DragonSoulRefineWindow.__Initialize
func __Initialize() -> void:
	self.currentRecipe = {}
	self.refineItemInfo = {}
	self.resultItemInfo = {}

	if REFINE_TYPE_STRENGTH == self.currentRefineType:
		self.refineSlotLockStartIndex = 2
	else:
		self.refineSlotLockStartIndex = 1

	for i in range(self.refineSlotLockStartIndex):
		self.wndRefineSlot.HideSlotBaseImage(i)

	self.wndMoney.SetText(localeInfo.NumberToMoneyString(0))


# uidragonsoul.py:1040 DragonSoulRefineWindow.__FlushRefineItemSlot
func __FlushRefineItemSlot() -> void:
	for info in self.refineItemInfo.values():
		var remainCount = player.GetItemCount(info[0], info[1])
		player.SetItemCount(info[0], info[1], remainCount + info[2])
	self.__Initialize()


# uidragonsoul.py:1048 DragonSoulRefineWindow.__ToggleUpButton
func __ToggleUpButton(idx: int) -> void:
	self.refineChoiceButtonDict[idx].Down()


# uidragonsoul.py:1052 DragonSoulRefineWindow.__ToggleDownGradeButton
func __ToggleDownGradeButton() -> void:
	if REFINE_TYPE_GRADE == self.currentRefineType:
		return
	self.refineChoiceButtonDict[self.currentRefineType].SetUp()
	self.currentRefineType = REFINE_TYPE_GRADE
	self.__FlushRefineItemSlot()
	self.Refresh()


# uidragonsoul.py:1060 DragonSoulRefineWindow.__ToggleDownStepButton
func __ToggleDownStepButton() -> void:
	if REFINE_TYPE_STEP == self.currentRefineType:
		return
	self.refineChoiceButtonDict[self.currentRefineType].SetUp()
	self.currentRefineType = REFINE_TYPE_STEP
	self.__FlushRefineItemSlot()
	self.Refresh()


# uidragonsoul.py:1068 DragonSoulRefineWindow.__ToggleDownStrengthButton
func __ToggleDownStrengthButton() -> void:
	if REFINE_TYPE_STRENGTH == self.currentRefineType:
		return
	self.refineChoiceButtonDict[self.currentRefineType].SetUp()
	self.currentRefineType = REFINE_TYPE_STRENGTH
	self.__FlushRefineItemSlot()
	self.Refresh()


# uidragonsoul.py:1076 DragonSoulRefineWindow.__PopUp
func __PopUp(message: String) -> void:
	self.wndPopupDialog.SetText(message)
	self.wndPopupDialog.Open()


# uidragonsoul.py:1080 DragonSoulRefineWindow.__SetItem
func __SetItem(inven: Array, dstSlotIndex: int, itemCount: int) -> bool:
	var invenType: int = int(inven[0])
	var invenPos: int = int(inven[1])

	if dstSlotIndex >= self.refineSlotLockStartIndex:
		return false

	var itemVnum: int = int(player.GetItemIndex(invenType, invenPos))
	var maxCount: int = int(player.GetItemCount(invenType, invenPos))
	if itemCount > maxCount:
		push_error("Invalid attachedItemCount(%d). (base pos (%d, %d), base itemCount(%d))" % [itemCount, invenType, invenPos, maxCount])
		return false

	if REFINE_TYPE_STRENGTH == self.currentRefineType:
		if self.__IsDragonSoul(itemVnum):
			dstSlotIndex = 1
		else:
			dstSlotIndex = 0

	if self.refineItemInfo.has(dstSlotIndex):
		return false

	if false == self.__CheckCanRefine(itemVnum):
		return false

	player.SetItemCount(invenType, invenPos, maxCount - itemCount)
	self.refineItemInfo[dstSlotIndex] = [invenType, invenPos, itemCount]
	self.Refresh()
	return true


# uidragonsoul.py:1120 DragonSoulRefineWindow.__CheckCanRefine
func __CheckCanRefine(vnum: int) -> bool:
	if REFINE_TYPE_GRADE == self.currentRefineType:
		return self.__CanRefineGrade(vnum)
	elif REFINE_TYPE_STEP == self.currentRefineType:
		return self.__CanRefineStep(vnum)
	elif REFINE_TYPE_STRENGTH == self.currentRefineType:
		return self.__CanRefineStrength(vnum)
	return false


# uidragonsoul.py:1133 DragonSoulRefineWindow.__CanRefineGrade
func __CanRefineGrade(vnum: int) -> bool:
	var ds_info = self.__GetDragonSoulTypeInfo(vnum)
	if typeof(ds_info) == TYPE_INT and ds_info == INVALID_DRAGON_SOUL_INFO:
		self.__PopUp(str(localeInfo.Get("DRAGON_SOUL_IS_NOT_DRAGON_SOUL")))
		return false

	if self.currentRecipe.size() > 0:
		var curInfo = self.currentRecipe["ds_info"]
		if not (curInfo[0] == ds_info[0] and curInfo[1] == ds_info[1]):
			self.__PopUp(str(localeInfo.Get("DRAGON_SOUL_INVALID_DRAGON_SOUL")))
			return false
		return true
	else:
		var recipe = self.__GetRefineGradeRecipe(vnum)
		if recipe != null:
			self.currentRecipe = recipe
			self.refineSlotLockStartIndex = int(self.currentRecipe["need_count"])
			self.wndMoney.SetText(localeInfo.NumberToMoneyString(self.currentRecipe["fee"]))
			return true
		else:
			self.__PopUp(str(localeInfo.Get("DRAGON_SOUL_CANNOT_REFINE")))
			return false


# uidragonsoul.py:1162 DragonSoulRefineWindow.__CanRefineStep
func __CanRefineStep(vnum: int) -> bool:
	var ds_info = self.__GetDragonSoulTypeInfo(vnum)
	if typeof(ds_info) == TYPE_INT and ds_info == INVALID_DRAGON_SOUL_INFO:
		self.__PopUp(str(localeInfo.Get("DRAGON_SOUL_IS_NOT_DRAGON_SOUL")))
		return false

	if self.currentRecipe.size() > 0:
		var curInfo = self.currentRecipe["ds_info"]
		if not (curInfo[0] == ds_info[0] and curInfo[1] == ds_info[1] and curInfo[2] == ds_info[2]):
			self.__PopUp(str(localeInfo.Get("DRAGON_SOUL_INVALID_DRAGON_SOUL")))
			return false
		return true
	else:
		var recipe = self.__GetRefineStepRecipe(vnum)
		if recipe != null:
			self.currentRecipe = recipe
			self.refineSlotLockStartIndex = int(self.currentRecipe["need_count"])
			self.wndMoney.SetText(localeInfo.NumberToMoneyString(self.currentRecipe["fee"]))
			return true
		else:
			self.__PopUp(str(localeInfo.Get("DRAGON_SOUL_CANNOT_REFINE")))
			return false


# uidragonsoul.py:1192 DragonSoulRefineWindow.__CanRefineStrength
func __CanRefineStrength(vnum: int) -> bool:
	if self.__IsDragonSoul(vnum):
		var ds_info = self.__GetDragonSoulTypeInfo(vnum)
		if app.ENABLE_DRAGONSOUL_ALCHEMY_PLUS:
			if ds_info[3] >= dragon_soul_refine_settings.dragon_soul_refine_info[ds_info[0]]["strength_max_table"][ds_info[1]][ds_info[2]]:
				self.__PopUp(str(localeInfo.Get("DRAGON_SOUL_CANNOT_REFINE_MORE")))
				return false
			else:
				return true
		return true
	else:
		if self.currentRecipe.size() > 0:
			self.__PopUp(str(localeInfo.Get("DRAGON_SOUL_IS_NOT_DRAGON_SOUL")))
			return false
		else:
			var refineRecipe = self.__GetRefineStrengthInfo(vnum)
			if refineRecipe != null:
				self.currentRecipe = refineRecipe
				self.wndMoney.SetText(localeInfo.NumberToMoneyString(self.currentRecipe["fee"]))
				return true
			else:
				self.__PopUp(str(localeInfo.Get("DRAGON_SOUL_NOT_DRAGON_SOUL_REFINE_STONE")))
				return false


# uidragonsoul.py:1224 DragonSoulRefineWindow.__GetRefineGradeRecipe
func __GetRefineGradeRecipe(vnum: int):
	var ds_info = self.__GetDragonSoulTypeInfo(vnum)
	if typeof(ds_info) == TYPE_INT:
		return null
	var ds_type: int = ds_info[0]
	var grade: int = ds_info[1]
	if not dragon_soul_refine_settings.dragon_soul_refine_info.has(ds_type):
		return null
	var info = dragon_soul_refine_settings.dragon_soul_refine_info[ds_type]
	if grade >= info["grade_need_count"].size() or grade >= info["grade_fee"].size():
		return null
	return {
		"ds_info": ds_info,
		"need_count": info["grade_need_count"][grade],
		"fee": info["grade_fee"][grade],
	}


# uidragonsoul.py:1237 DragonSoulRefineWindow.__GetRefineStepRecipe
func __GetRefineStepRecipe(vnum: int):
	var ds_info = self.__GetDragonSoulTypeInfo(vnum)
	if typeof(ds_info) == TYPE_INT:
		return null
	var ds_type: int = ds_info[0]
	var step: int = ds_info[2]
	if not dragon_soul_refine_settings.dragon_soul_refine_info.has(ds_type):
		return null
	var info = dragon_soul_refine_settings.dragon_soul_refine_info[ds_type]
	if step >= info["step_need_count"].size() or step >= info["step_fee"].size():
		return null
	return {
		"ds_info": ds_info,
		"need_count": info["step_need_count"][step],
		"fee": info["step_fee"][step],
	}


# uidragonsoul.py:1251 DragonSoulRefineWindow.__GetRefineStrengthInfo
func __GetRefineStrengthInfo(itemVnum: int):
	item.SelectItem(itemVnum)
	var subType = item.GetItemSubType()
	if not (item.ITEM_TYPE_MATERIAL == item.GetItemType() and item.MATERIAL_DS_REFINE_NORMAL <= subType and subType <= item.MATERIAL_DS_REFINE_HOLLY):
		return null
	if not dragon_soul_refine_settings.strength_fee.has(subType):
		return null
	return {"fee": dragon_soul_refine_settings.strength_fee[subType]}


# uidragonsoul.py:1265 DragonSoulRefineWindow.__IsDragonSoul
func __IsDragonSoul(vnum: int) -> bool:
	item.SelectItem(vnum)
	return item.GetItemType() == item.ITEM_TYPE_DS


# uidragonsoul.py:1274 DragonSoulRefineWindow.__GetDragonSoulTypeInfo
func __GetDragonSoulTypeInfo(vnum: int):
	if not self.__IsDragonSoul(vnum):
		return INVALID_DRAGON_SOUL_INFO
	var ds_type: int = int(vnum / 10000)
	var grade: int = int((vnum % 10000) / 1000)
	var step: int = int((vnum % 1000) / 100)
	var strength: int = int((vnum % 100) / 10)
	return [ds_type, grade, step, strength]


# uidragonsoul.py:1284 DragonSoulRefineWindow.__MakeDragonSoulVnum
func __MakeDragonSoulVnum(ds_type: int, grade: int, step: int, strength: int) -> int:
	return ds_type * 10000 + grade * 1000 + step * 100 + strength * 10


# uidragonsoul.py:1288 DragonSoulRefineWindow.__SelectRefineEmptySlot
func __SelectRefineEmptySlot(selectedSlotPos: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return
	if selectedSlotPos >= self.refineSlotLockStartIndex:
		return

	if mouseModule.mouseController.isAttached():
		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedItemCount = mouseModule.mouseController.GetAttachedItemCount()
		mouseModule.mouseController.DeattachObject()

		if uiPrivateShopBuilder.IsBuildingPrivateShop():
			chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_ITEM_FAILURE_PRIVATE_SHOP")))
			return

		var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
		if player.INVENTORY == attachedInvenType and player.IsEquipmentSlot(attachedSlotPos):
			return
		if player.INVENTORY != attachedInvenType and player.DRAGON_SOUL_INVENTORY != attachedInvenType:
			return

		if true == self.__SetItem([attachedInvenType, attachedSlotPos], selectedSlotPos, attachedItemCount):
			self.Refresh()


# uidragonsoul.py:1323 DragonSoulRefineWindow.__SelectRefineItemSlot
func __SelectRefineItemSlot(selectedSlotPos: int) -> void:
	if constInfo.GET_ITEM_QUESTION_DIALOG_STATUS() == 1:
		return

	if not self.refineItemInfo.has(selectedSlotPos):
		if mouseModule.mouseController.isAttached():
			var attachedSlotType = mouseModule.mouseController.GetAttachedType()
			var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
			mouseModule.mouseController.DeattachObject()

			if uiPrivateShopBuilder.IsBuildingPrivateShop():
				chat.AppendChat(chat.CHAT_TYPE_INFO, str(localeInfo.Get("MOVE_ITEM_FAILURE_PRIVATE_SHOP")))
				return

			var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
			if player.INVENTORY == attachedInvenType and player.IsEquipmentSlot(attachedSlotPos):
				return
			if player.INVENTORY != attachedInvenType and player.DRAGON_SOUL_INVENTORY != attachedInvenType:
				return

			self.AutoSetItem([attachedInvenType, attachedSlotPos], 1)
		return
	elif mouseModule.mouseController.isAttached():
		return

	var info = self.refineItemInfo[selectedSlotPos]
	var selectedItemVnum = player.GetItemIndex(info[0], info[1])
	var remainCount = player.GetItemCount(info[0], info[1])
	player.SetItemCount(info[0], info[1], remainCount + info[2])
	self.refineItemInfo.erase(selectedSlotPos)

	if self.refineItemInfo.size() == 0:
		self.__Initialize()
	else:
		item.SelectItem(selectedItemVnum)
		var subType = item.GetItemSubType()
		if item.ITEM_TYPE_MATERIAL == item.GetItemType() and item.MATERIAL_DS_REFINE_NORMAL <= subType and subType <= item.MATERIAL_DS_REFINE_HOLLY:
			self.currentRecipe = {}
			self.wndMoney.SetText(localeInfo.NumberToMoneyString(0))

	self.Refresh()


# uidragonsoul.py:1385 DragonSoulRefineWindow.__OverInRefineItem
func __OverInRefineItem(slotIndex: int) -> void:
	if self.refineItemInfo.has(slotIndex) and self.tooltipItem:
		var info = self.refineItemInfo[slotIndex]
		self.tooltipItem.SetInventoryItem(info[1], info[0])


# uidragonsoul.py:1390 DragonSoulRefineWindow.__OverInResultItem
func __OverInResultItem(slotIndex: int) -> void:
	if self.resultItemInfo.has(slotIndex) and self.tooltipItem:
		var info = self.resultItemInfo[slotIndex]
		self.tooltipItem.SetInventoryItem(info[1], info[0])


# uidragonsoul.py:1395 DragonSoulRefineWindow.__OverOutItem
func __OverOutItem() -> void:
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()


# uidragonsoul.py:1399 DragonSoulRefineWindow.__PressDoAllRefineButton
func __PressDoAllRefineButton() -> void:
	if self.wndDragonSoul:
		player.SendDragonSoulRefine(player.DRAGON_SOUL_REFINE_ALL, self.wndDragonSoul.DSKindIndex, self.wndDragonSoul.inventoryPageIndex)


# uidragonsoul.py:1402 DragonSoulRefineWindow.__PressDoRefineButton
func __PressDoRefineButton() -> void:
	for i in range(self.refineSlotLockStartIndex):
		if not self.refineItemInfo.has(i):
			self.wndPopupDialog.SetText(str(localeInfo.Get("DRAGON_SOUL_NOT_ENOUGH_MATERIAL")))
			self.wndPopupDialog.Open()
			return

	player.SendDragonSoulRefine(_get_ds_sub_header(self.currentRefineType), self.refineItemInfo)


# uidragonsoul.py:1412 DragonSoulRefineWindow.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.Close()
	return true


# uidragonsoul.py:1416 DragonSoulRefineWindow.Refresh
func Refresh() -> void:
	self.__RefreshRefineItemSlot()
	self.__ClearResultItemSlot()

	if self.currentRefineType == REFINE_TYPE_GRADE and self.wndDragonSoul and self.wndDragonSoul.inventoryPageIndex < 4:
		self.doAllRefineButton.Show()
	else:
		self.doAllRefineButton.Hide()


# uidragonsoul.py:1425 DragonSoulRefineWindow.__RefreshRefineItemSlot
func __RefreshRefineItemSlot() -> void:
	for slotPos in range(self.wndRefineSlot.GetSlotCount()):
		self.wndRefineSlot.ClearSlot(slotPos)
		if slotPos < self.refineSlotLockStartIndex:
			if self.refineItemInfo.has(slotPos):
				var info = self.refineItemInfo[slotPos]
				var itemVnum = player.GetItemIndex(info[0], info[1])
				if itemVnum:
					self.wndRefineSlot.SetItemSlot(slotPos, itemVnum, info[2])
				else:
					self.refineItemInfo.erase(slotPos)

			if not self.refineItemInfo.has(slotPos):
				var reference_vnum: int = 0
				if REFINE_TYPE_STRENGTH == self.currentRefineType:
					if REFINE_STONE_SLOT == slotPos:
						reference_vnum = 100300
				elif self.currentRecipe.has("ds_info"):
					var dsInfo = self.currentRecipe["ds_info"]
					reference_vnum = self.__MakeDragonSoulVnum(dsInfo[0], dsInfo[1], dsInfo[2], dsInfo[3])
				if 0 != reference_vnum:
					item.SelectItem(reference_vnum)
					var itemIcon = item.GetIconImage()
					var sz = item.GetItemSize()
					self.wndRefineSlot.SetSlot(slotPos, 0, sz[0], sz[1], itemIcon, [1.0, 1.0, 1.0, 0.5])
					self.wndRefineSlot.SetSlotCount(slotPos, 0)
			self.wndRefineSlot.HideSlotBaseImage(slotPos)
		else:
			if self.refineItemInfo.has(slotPos):
				var info = self.refineItemInfo[slotPos]
				var remainCount = player.GetItemCount(info[0], info[1])
				player.SetItemCount(info[0], info[1], remainCount + info[2])
				self.refineItemInfo.erase(slotPos)
			self.wndRefineSlot.ShowSlotBaseImage(slotPos)

	if self.refineItemInfo.size() == 0:
		self.__Initialize()

	self.wndRefineSlot.RefreshSlot()


# uidragonsoul.py:1490 DragonSoulRefineWindow.__GetEmptySlot
func __GetEmptySlot(itemVnum: int = 0) -> int:
	if REFINE_TYPE_STRENGTH == self.currentRefineType:
		if 0 == itemVnum:
			return -1
		if self.__IsDragonSoul(itemVnum):
			if not self.refineItemInfo.has(DRAGON_SOUL_SLOT):
				return DRAGON_SOUL_SLOT
		else:
			if not self.refineItemInfo.has(REFINE_STONE_SLOT):
				return REFINE_STONE_SLOT
	else:
		for slotPos in range(self.wndRefineSlot.GetSlotCount()):
			if not self.refineItemInfo.has(slotPos):
				return slotPos
	return -1


# uidragonsoul.py:1510 DragonSoulRefineWindow.AutoSetItem
func AutoSetItem(inven: Array, itemCount: int) -> void:
	var itemVnum = player.GetItemIndex(inven[0], inven[1])
	var emptySlot: int = self.__GetEmptySlot(itemVnum)
	if -1 == emptySlot:
		return
	self.__SetItem(inven, emptySlot, itemCount)


# uidragonsoul.py:1519 DragonSoulRefineWindow.__ClearResultItemSlot
func __ClearResultItemSlot() -> void:
	self.wndResultSlot.ClearSlot(0)
	self.resultItemInfo = {}


# uidragonsoul.py:1523 DragonSoulRefineWindow.RefineSucceed
func RefineSucceed(inven_type: int, inven_pos: int) -> void:
	self.__Initialize()
	self.Refresh()

	var itemCount = player.GetItemCount(inven_type, inven_pos)
	if itemCount > 0:
		self.resultItemInfo[0] = [inven_type, inven_pos, itemCount]
		self.wndResultSlot.SetItemSlot(0, player.GetItemIndex(inven_type, inven_pos), itemCount)


# uidragonsoul.py:1532 DragonSoulRefineWindow.RefineFail
func RefineFail(reason: int, inven_type: int, inven_pos: int) -> void:
	if net.DS_SUB_HEADER_REFINE_FAIL == reason:
		self.__Initialize()
		self.Refresh()
		var itemCount = player.GetItemCount(inven_type, inven_pos)
		if itemCount > 0:
			self.resultItemInfo[0] = [inven_type, inven_pos, itemCount]
			self.wndResultSlot.SetItemSlot(0, player.GetItemIndex(inven_type, inven_pos), itemCount)
	else:
		self.Refresh()


# uidragonsoul.py:1543 DragonSoulRefineWindow.SetInventoryWindows
func SetInventoryWindows(inv, dsWnd) -> void:
	self.wndInventory = inv
	self.wndDragonSoul = dsWnd
