# Port of `client/root/uicuberenewal.py` class `CubeRenewalWindows` (line 322).
extends "res://ui/ui/script_window.gd"


var categoria: Array = []
var showingItemList: Array = []
var categoria_list: Array = []
var startLine: int = 0
var MaxElements: int = 12
var cube_elements: Dictionary = {}
var selectedItem = null
var count_item_reward: int = 0

var vnum_item_improve: int = 79605
var max_count_item_improve: int = 40
var slot_item_improve: int = -1

var toolTip = null
var board = null
var item_slot = null
var cube_list_scroll_bar = null
var yang_text = null
var result_qty = null
var button_ok = null
var button_cancel = null
var qty_sub_button = null
var qty_add_button = null
var imporve_slot = null
var slot_improve = null
var icons_items = null


# uicuberenewal.py:324 CubeRenewalWindows.__init__
func _init() -> void:
	super()
	cube_renewal.SetCubeRenewalHandler(self)

	self.categoria = [
		[1, "WEAPON", "Arme"],
		[2, "ARMOR", "Armuri"],
		[3, "ENERGY", "Energie"],
		[4, "BELT", "Curele"],
		[5, "WRIST", "Bratari"],
		[6, "NECK", "Coliere"],
		[7, "EAR", "Cercei"],
		[8, "BOOT", "Papuci"],
		[9, "SHARK", "Rechin"],
		[10, "AURA", "Costum Aura"],
		[11, "ELEMENT", "Pergamente Elementale"],
		[12, "FRUNZA", "Item Frunza"],
		[13, "PVP", "Accesirii PVP"],
		[14, "ESARFE", "Esarfe"],
		[999, "WORLDARD", "Altele"],
	]

	self.showingItemList = []
	self.categoria_list = []
	self.startLine = 0
	self.MaxElements = 12
	self.cube_elements = {}
	self.selectedItem = null
	self.count_item_reward = 0

	self.vnum_item_improve = 79605
	self.max_count_item_improve = 40
	self.slot_item_improve = -1

	self.toolTip = uiToolTip.ItemToolTip.new()

	self.LoadWindow()


# uicuberenewal.py:363 CubeRenewalWindows.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uicuberenewal.py:367 CubeRenewalWindows.LoadWindow
func LoadWindow() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/cuberenewalwindow.py")
	self.SetCenterPosition()

	self.board = self.GetChild("item_list_board")
	self.item_slot = self.GetChild("item_slot")
	self.cube_list_scroll_bar = self.GetChild("cube_list_scroll_bar")
	self.yang_text = self.GetChild("yang_text")
	self.result_qty = self.GetChild("result_qty")
	self.button_ok = self.GetChild("button_ok")
	self.button_cancel = self.GetChild("button_cancel")

	self.qty_sub_button = self.GetChild("qty_sub_button")
	self.qty_add_button = self.GetChild("qty_add_button")

	self.imporve_slot = self.GetChild("imporve_slot")
	self.GetChild("board").SetCloseEvent(self.Close)

	for i in range(1, 6):
		self.cube_elements["count_elements_%d" % i] = self.GetChild("material_qty_text_%d" % i)

	self.slot_improve = ui.SlotWindow.new()
	self.slot_improve.SetParent(self.imporve_slot)
	self.slot_improve.SetSize(32, 32)
	self.slot_improve.SetPosition(6, 5)
	self.slot_improve.SetSelectEmptySlotEvent(self.__OnSelectEmptySlot)
	self.slot_improve.SetSelectItemSlotEvent(self.__OnSelectItemSlot)
	self.slot_improve.AppendSlot(0, 0, 0, 32, 32)
	self.slot_improve.Show()

	self.button_cancel.SetEvent(self.Close)
	self.button_ok.SetEvent(self.AceptCube)
	self.result_qty.SetReturnEvent(self.AceptInputItem)
	self.result_qty.CanEdit(false)

	self.qty_sub_button.SetEvent(self.QtySubButton)
	self.qty_add_button.SetEvent(self.QtyAddButton)
	self.cube_list_scroll_bar.SetScrollEvent(self.OnScroll)

	self.icons_items = ui.SlotWindow.new()
	self.icons_items.SetParent(self.item_slot)
	self.icons_items.SetPosition(25, 13)
	self.icons_items.SetSize(32 * 9, 32 * 3)
	self.icons_items.SetOverInItemEvent(self.OverInItem)
	self.icons_items.SetOverOutItemEvent(self.OverOutItem)
	self.icons_items.AppendSlot(0, 0, 0, 32, 32 * 3)

	for i in range(0, 6):
		self.icons_items.AppendSlot(i + 1, 46 * i + 62, 0, 32, 32 * 3)

	self.icons_items.Show()


# uicuberenewal.py:432 CubeRenewalWindows.BINARY_CUBE_RENEWAL_LOADING
func BINARY_CUBE_RENEWAL_LOADING() -> void:
	self.ClearElements()
	self.LoadCategoria()
	self.LoadSubCategoria()
	self.LoadSubObjects()
	self.OnRefresh()


# uicuberenewal.py:439 CubeRenewalWindows.BINARY_CUBE_RENEWAL_UPDATE
func BINARY_CUBE_RENEWAL_UPDATE() -> void:
	if self.selectedItem:
		self.UpdateCountSubCategoria()
		self.UpdateMaterialCount()


# uicuberenewal.py:444 CubeRenewalWindows.ClearElements
func ClearElements() -> void:
	if self.showingItemList.size() > 0:
		for w in self.showingItemList:
			w.Hide()

	for group in self.categoria_list:
		group.Close()
		for categorias in group.GetListSubCategorias():
			categorias.Close()

	for i in range(0, 6):
		self.icons_items.ClearSlot(i)
		if i > 0:
			self.cube_elements["count_elements_%d" % i].Hide()

	self.yang_text.Hide()
	self.result_qty.Hide()

	self.categoria_list = []
	self.startLine = 0
	self.cube_list_scroll_bar.SetPos(0)


# uicuberenewal.py:467 CubeRenewalWindows.CheckListCategoriasTotal
func CheckListCategoriasTotal() -> Array:
	var list1: Array = []
	var list2: Array = []
	for i2 in range(cube_renewal.CountDates()):
		list1.append(self.CheckCategoryIndex(uicuberenewal.FReturnInfo("category", i2)))
	for ia in list1:
		if not (ia in list2):
			list2.append(ia)
	return list2


# uicuberenewal.py:480 CubeRenewalWindows.LoadCategoria
func LoadCategoria() -> void:
	var world: Array = self.CheckListCategoriasTotal()
	for i in world:
		for i1 in range(self.categoria.size()):
			if self.categoria[i1][0] == i:
				var member = uicuberenewal.CubeRenewalCategoriaItem.new(self.GetSelf)
				member.SetCategoria(self.categoria[i1][0], self.categoria[i1][2])
				member.Close()
				member.Show()
				self.categoria_list.append(member)


# uicuberenewal.py:491 CubeRenewalWindows.CheckCategoryIndex
func CheckCategoryIndex(catName: String) -> int:
	for i in range(self.categoria.size()):
		if catName == self.categoria[i][1]:
			return self.categoria[i][0]
	for i in range(self.categoria.size()):
		if "WORLDARD" == self.categoria[i][1]:
			return self.categoria[i][0]
	return 999


# uicuberenewal.py:500 CubeRenewalWindows.LoadSubCategoria
func LoadSubCategoria() -> void:
	for group in self.categoria_list:
		for i in range(cube_renewal.CountDates()):
			if self.CheckCategoryIndex(uicuberenewal.FReturnInfo("category", i)) == group.GetIndexCategoria():
				if not group.FindVnumSubCategoria(uicuberenewal.FReturnInfo("vnum_reward", i)):
					group.AppendSubCategorias(i)


# uicuberenewal.py:507 CubeRenewalWindows.LoadSubObjects
func LoadSubObjects() -> void:
	for group in self.categoria_list:
		for i in range(cube_renewal.CountDates()):
			if self.CheckCategoryIndex(uicuberenewal.FReturnInfo("category", i)) == group.GetIndexCategoria():
				for categorias in group.GetListSubCategorias():
					if uicuberenewal.FReturnInfo("vnum_reward", i) == categorias.GetVnumReward():
						categorias.AppendSubCategoriaObjects(i)


# uicuberenewal.py:515 CubeRenewalWindows.OnScroll
func OnScroll() -> void:
	var scrollLineCount: int = self.showingItemList.size() - self.MaxElements
	var nextStartLine: int = int(scrollLineCount * self.cube_list_scroll_bar.GetPos())
	if nextStartLine != self.startLine:
		self.startLine = nextStartLine
		self.SetExtraInfo()


# uicuberenewal.py:524 CubeRenewalWindows.OnMouseWheelButtonUp
func OnMouseWheelButtonUp() -> bool:
	if self.cube_list_scroll_bar:
		self.cube_list_scroll_bar.OnUp()
		return true
	return false


# uicuberenewal.py:531 CubeRenewalWindows.OnMouseWheelButtonDown
func OnMouseWheelButtonDown() -> bool:
	if self.cube_list_scroll_bar:
		self.cube_list_scroll_bar.OnDown()
		return true
	return false


# uicuberenewal.py:541 CubeRenewalWindows.__OnSelectEmptySlot
func __OnSelectEmptySlot(selectedSlotPos: int) -> void:
	var isAttached = mouseModule.mouseController.isAttached()
	if not self.selectedItem:
		return
	if self.selectedItem.GetPorcentaje() >= 100:
		return

	if isAttached:
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		mouseModule.mouseController.DeattachObject()

		var itemVNum = player.GetItemIndex(attachedSlotPos)
		var itemCount = player.GetItemCount(attachedSlotPos)

		if itemVNum == self.vnum_item_improve and itemCount <= self.max_count_item_improve:
			self.slot_improve.SetItemSlot(selectedSlotPos, itemVNum, itemCount)
			self.slot_item_improve = attachedSlotPos


# uicuberenewal.py:563 CubeRenewalWindows.__OnSelectItemSlot
func __OnSelectItemSlot(selectedSlotPos: int) -> void:
	var isAttached = mouseModule.mouseController.isAttached()
	if not self.selectedItem:
		return
	if self.selectedItem.GetPorcentaje() >= 100:
		return

	if isAttached:
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		mouseModule.mouseController.DeattachObject()

		var itemVNum = player.GetItemIndex(attachedSlotPos)
		var itemCount = player.GetItemCount(attachedSlotPos)

		if itemVNum == self.vnum_item_improve and itemCount <= self.max_count_item_improve:
			self.slot_improve.SetItemSlot(selectedSlotPos, itemVNum, itemCount)
			self.slot_item_improve = attachedSlotPos
	else:
		self.slot_improve.SetItemSlot(0, 0, 0)
		self.slot_item_improve = -1


# uicuberenewal.py:587 CubeRenewalWindows.OnRefresh
func OnRefresh() -> void:
	self.showingItemList = []
	for group in self.categoria_list:
		self.showingItemList.append(group)
		if group.IsOpen():
			for categorias in group.GetListSubCategorias():
				self.showingItemList.append(categorias)
				if categorias.IsOpen():
					for a in categorias.GetListSubCategoriasObjects():
						self.showingItemList.append(a)
	self.SetExtraInfo()


# uicuberenewal.py:603 CubeRenewalWindows.SetExtraInfo
func SetExtraInfo() -> void:
	if self.MaxElements >= self.showingItemList.size():
		self.cube_list_scroll_bar.Hide()
		self.startLine = 0
	else:
		if self.showingItemList.size() > 0:
			self.cube_list_scroll_bar.SetMiddleBarSize(float(self.MaxElements) / float(self.showingItemList.size()))
		self.cube_list_scroll_bar.Show()

	for w in self.showingItemList:
		w.Hide()

	var yPos: int = 11
	var heightLimit: int = 240

	for idx in range(self.startLine, self.showingItemList.size()):
		var entry = self.showingItemList[idx]
		var xPos: int = 0
		if entry.GetType() == 2:
			xPos += 15
		if entry.GetType() == 3:
			xPos += 35
		entry.SetPosition(6 + xPos, yPos)
		entry.SetTop()
		entry.Show()
		yPos += 20
		if yPos > heightLimit:
			break


# uicuberenewal.py:632 CubeRenewalWindows.SelectObject
func SelectObject(entry) -> void:
	self.selectedItem = entry
	if self.selectedItem:
		self.UpdateInfoSelect()
		self.UpdateSelectSubCategoria()


# uicuberenewal.py:638 CubeRenewalWindows.UpdateInfoSelect
func UpdateInfoSelect() -> void:
	self.icons_items.ClearSlot(0)
	self.icons_items.SetItemSlot(0, self.selectedItem.GetVnumReward(), self.selectedItem.GetCountReward())

	for i in range(1, 6):
		self.icons_items.ClearSlot(i)
		self.icons_items.SetItemSlot(i, self.selectedItem.GetVnumMaterial(i), self.selectedItem.GetCountMaterial(i))

	self.result_qty.KillFocus()
	self.result_qty.CanEdit(bool(self.selectedItem.GetItemStackable()))
	self.result_qty.SetText("%s" % str(self.selectedItem.GetCountReward()))
	self.result_qty.Show()

	self.count_item_reward = int(self.selectedItem.GetCountReward())

	self.UpdateMaterialCount()
	self.UpdateSlotItemImprove()


# uicuberenewal.py:658 CubeRenewalWindows.UpdateSlotItemImprove
func UpdateSlotItemImprove() -> void:
	if self.selectedItem.GetPorcentaje() >= 100 and self.slot_item_improve != -1:
		self.slot_improve.SetItemSlot(0, 0, 0)
		self.slot_item_improve = -1


# uicuberenewal.py:663 CubeRenewalWindows.UpdateMaterialCount
func UpdateMaterialCount() -> void:
	var rewardCount: int = maxi(1, int(self.selectedItem.GetCountReward()))
	var count: int = int(self.count_item_reward / rewardCount)

	for i in range(1, 6):
		if self.selectedItem.GetVnumMaterial(i) != 0:
			if player.GetItemCountByVnum(self.selectedItem.GetVnumMaterial(i)) >= (int(self.selectedItem.GetCountMaterial(i)) * count):
				self.cube_elements["count_elements_%d" % i].SetPackedFontColor(grp.GenerateColor(0.5411, 0.7254, 0.5568, 1.0))
			else:
				self.cube_elements["count_elements_%d" % i].SetPackedFontColor(grp.GenerateColor(0.9, 0.4745, 0.4627, 1.0))

			self.cube_elements["count_elements_%d" % i].SetText("%d/%d" % [player.GetItemCountByVnum(self.selectedItem.GetVnumMaterial(i)), int(self.selectedItem.GetCountMaterial(i)) * count])
			self.cube_elements["count_elements_%d" % i].Show()
		else:
			self.cube_elements["count_elements_%d" % i].Hide()

	self.yang_text.SetText(localeInfo.NumberToMoneyString(int(self.selectedItem.GetGold()) * count))
	self.yang_text.Show()


# uicuberenewal.py:683 CubeRenewalWindows.ConvertInputResult
func ConvertInputResult() -> int:
	var edit: int = int(self.result_qty.GetText())
	var total: int = maxi(1, int(self.selectedItem.GetCountReward()))
	return edit % total


# uicuberenewal.py:689 CubeRenewalWindows.AceptInputItem
func AceptInputItem() -> void:
	self.result_qty.KillFocus()
	var result_total: int = int(self.result_qty.GetText())
	var rewardCount: int = maxi(1, int(self.selectedItem.GetCountReward()))

	if result_total < rewardCount:
		result_total = rewardCount
	elif result_total > 200:
		result_total = 200
	else:
		var rem: int = self.ConvertInputResult()
		if rem != 0:
			result_total = result_total - rem

	self.count_item_reward = result_total
	self.result_qty.SetText("%d" % result_total)

	var count: int = int(self.count_item_reward / rewardCount)
	for i in range(0, 6):
		self.icons_items.ClearSlot(i)
		if i == 0:
			self.icons_items.SetItemSlot(i, self.selectedItem.GetVnumReward(), self.count_item_reward)
		else:
			self.icons_items.SetItemSlot(i, self.selectedItem.GetVnumMaterial(i), int(self.selectedItem.GetCountMaterial(i)) * count)


# uicuberenewal.py:715 CubeRenewalWindows.AceptCube
func AceptCube() -> void:
	if self.selectedItem:
		var index = self.selectedItem.GetIndex()
		self.CheckInputFocus()
		var rewardCount: int = maxi(1, int(self.selectedItem.GetCountReward()))
		var count: int = int(self.count_item_reward / rewardCount)
		var index_improve: int = self.slot_item_improve
		cube_renewal.CubeRenewalMakeItem(index, count, index_improve)


# uicuberenewal.py:724 CubeRenewalWindows.QtyAddButton
func QtyAddButton() -> void:
	if self.selectedItem and self.selectedItem.GetItemStackable():
		self.result_qty.SetText("%d" % (int(self.selectedItem.GetCountReward()) * int(self.selectedItem.GetCount())))
		self.AceptInputItem()


# uicuberenewal.py:729 CubeRenewalWindows.QtySubButton
func QtySubButton() -> void:
	if self.selectedItem and self.selectedItem.GetItemStackable():
		self.result_qty.SetText("%d" % int(self.selectedItem.GetCountReward()))
		self.AceptInputItem()


# uicuberenewal.py:734 CubeRenewalWindows.CheckInputFocus
func CheckInputFocus() -> void:
	if self.result_qty.IsFocus():
		self.result_qty.SetText("%d" % int(self.selectedItem.GetCountReward()))
		self.AceptInputItem()


# uicuberenewal.py:739 CubeRenewalWindows.OnSelectItem
func OnSelectItem(entry) -> void:
	self.selectedItem = entry
	if self.selectedItem:
		self.selectedItem.Select()


# uicuberenewal.py:745 CubeRenewalWindows.OnUpdate
func OnUpdate() -> void:
	if self.showingItemList.size() > 0:
		self.UpdateCountSubCategoria()
	if self.selectedItem:
		self.UpdateMaterialCount()

	var index_improve: int = self.slot_item_improve
	if index_improve != -1:
		var itemVNum = player.GetItemIndex(index_improve)
		var itemCount = player.GetItemCount(index_improve)
		if itemVNum == self.vnum_item_improve and itemCount <= self.max_count_item_improve:
			self.slot_improve.SetItemSlot(0, itemVNum, itemCount)
		else:
			self.slot_improve.SetItemSlot(0, 0, 0)
			self.slot_item_improve = -1
	else:
		self.slot_improve.SetItemSlot(0, 0, 0)
		self.slot_item_improve = -1


# uicuberenewal.py:765 CubeRenewalWindows.GetPorcentNew
func GetPorcentNew() -> int:
	var index_improve: int = self.slot_item_improve
	if index_improve != -1:
		var itemVNum = player.GetItemIndex(index_improve)
		var itemCount = player.GetItemCount(index_improve)
		if itemVNum == self.vnum_item_improve and itemCount <= self.max_count_item_improve:
			return int(itemCount)
	return 0


# uicuberenewal.py:774 CubeRenewalWindows.UpdateCountSubCategoria
func UpdateCountSubCategoria() -> void:
	for group in self.categoria_list:
		if group.IsOpen():
			for categorias in group.GetListSubCategorias():
				if categorias.IsOpen():
					for a in categorias.GetListSubCategoriasObjects():
						a.CountTotal()
						a.UpdatePorcentaje()


# uicuberenewal.py:783 CubeRenewalWindows.UpdateSelectSubCategoria
func UpdateSelectSubCategoria() -> void:
	for group in self.categoria_list:
		for categorias in group.GetListSubCategorias():
			for a in categorias.GetListSubCategoriasObjects():
				a.UnSelect()
	if self.selectedItem:
		self.selectedItem.SetSelect()


# uicuberenewal.py:790 CubeRenewalWindows.GetBoard
func GetBoard():
	return self.board


# uicuberenewal.py:793 CubeRenewalWindows.GetSelf
func GetSelf():
	return self


# uicuberenewal.py:796 CubeRenewalWindows.OverInItem
func OverInItem(index: int) -> void:
	self.toolTip.ClearToolTip()
	if not self.selectedItem:
		return

	var vnum = 0
	if index == 0:
		vnum = self.selectedItem.GetVnumReward()
	else:
		vnum = self.selectedItem.GetVnumMaterial(index)

	var metinSlot: Array = []
	for i in range(player.METIN_SOCKET_MAX_NUM):
		metinSlot.append(0)

	self.toolTip.AddItemData(vnum, metinSlot)


# uicuberenewal.py:811 CubeRenewalWindows.OverOutItem
func OverOutItem() -> void:
	self.toolTip.Hide()


# uicuberenewal.py:814 CubeRenewalWindows.Close
func Close() -> void:
	cube_renewal.CubeRenewalClose()
	self.slot_item_improve = -1
	self.selectedItem = null
	self.Hide()


# uicuberenewal.py:820 CubeRenewalWindows.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.Close()
	return true
