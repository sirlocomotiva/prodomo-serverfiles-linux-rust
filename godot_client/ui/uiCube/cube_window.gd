# Port of `client/root/uicube.py` class `CubeWindow` (line 86).
extends "res://ui/ui/script_window.gd"

var xShopStart = 0
var yShopStart = 0
var isUsable: bool = false
var inven = null

var board = null
var titleBar = null
var btnAccept = null
var btnCancel = null
var cubeSlot = null
var needMoney = null
var contentScrollbar = null
var resultSlots: Array = []
var materialSlots: Array = []

var cubeItemInfo: Dictionary = {}
var cubeResultInfos: Array = []
var cubeMaterialInfos: Dictionary = {}
var tooltipItem = null

var firstSlotIndex: int = 0
var RESULT_SLOT_COUNT: int = 3
var SLOT_SIZEX: int = 32
var SLOT_SIZEY: int = 32
var CUBE_SLOT_COUNTX: int = 8
var CUBE_SLOT_COUNTY: int = 3


# uicube.py:87 CubeWindow.__init__
func _init() -> void:
	super()
	self.xShopStart = 0
	self.yShopStart = 0
	self.isUsable = false
	self.inven = null


# uicube.py:94 CubeWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		self.inven = null


# uicube.py:99 CubeWindow.LoadWindow
func LoadWindow() -> void:
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/CubeWindow.py")

	if localeInfo.IsARABIC():
		self.board = self.GetChild("board")
		self.board.SetScale(-1.0, 1.0)
		self.board.SetRenderingRect(-1.0, 0.0, 1.0, 0.0)

	self.titleBar = self.GetChild("TitleBar")
	self.btnAccept = self.GetChild("AcceptButton")
	self.btnCancel = self.GetChild("CancelButton")
	self.cubeSlot = self.GetChild("CubeSlot")
	self.needMoney = self.GetChild("NeedMoney")
	self.contentScrollbar = self.GetChild("contentScrollbar")
	self.resultSlots = [self.GetChild("result1"), self.GetChild("result2"), self.GetChild("result3")]
	self.materialSlots = [
		[self.GetChild("material11"), self.GetChild("material12"), self.GetChild("material13"), self.GetChild("material14"), self.GetChild("material15")],
		[self.GetChild("material21"), self.GetChild("material22"), self.GetChild("material23"), self.GetChild("material24"), self.GetChild("material25")],
		[self.GetChild("material31"), self.GetChild("material32"), self.GetChild("material33"), self.GetChild("material34"), self.GetChild("material35")],
	]

	for row in range(self.materialSlots.size()):
		var materialRow = self.materialSlots[row]
		for col in range(materialRow.size()):
			var material = materialRow[col]
			material.SetOverInItemEvent(func(trash = 0): self.__OverInMaterialSlot(trash, row, col))
			material.SetSelectItemSlotEvent(func(trash = 0): self.__OnSelectMaterialSlot(trash, row, col))
			material.SetOverOutItemEvent(self.__OverOutMaterialSlot)

	for row in range(self.resultSlots.size()):
		var resultSlot = self.resultSlots[row]
		resultSlot.SetOverInItemEvent(func(trash = 0): self.__OverInCubeResultSlot(trash, row))
		resultSlot.SetOverOutItemEvent(self.__OverOutMaterialSlot)

	self.contentScrollbar.SetScrollStep(0.15)
	self.contentScrollbar.SetScrollEvent(self.OnScrollResultList)
	self.cubeSlot.SetSelectEmptySlotEvent(self.__OnSelectEmptySlot)
	self.cubeSlot.SetSelectItemSlotEvent(self.__OnSelectItemSlot)
	self.cubeSlot.SetOverInItemEvent(self.__OnOverInItem)
	self.cubeSlot.SetOverOutItemEvent(self.__OnOverOutItem)

	self.titleBar.SetCloseEvent(self.__OnCloseButtonClick)
	self.btnCancel.SetEvent(self.__OnCloseButtonClick)
	self.btnAccept.SetEvent(self.__OnAcceptButtonClick)

	self.cubeItemInfo = {}
	self.cubeResultInfos = []
	self.cubeMaterialInfos = {}
	self.tooltipItem = null

	self.firstSlotIndex = 0
	self.RESULT_SLOT_COUNT = self.resultSlots.size()
	self.SLOT_SIZEX = 32
	self.SLOT_SIZEY = 32
	self.CUBE_SLOT_COUNTX = 8
	self.CUBE_SLOT_COUNTY = 3


# uicube.py:172 CubeWindow.SetItemToolTip
func SetItemToolTip(itemTooltip) -> void:
	self.tooltipItem = itemTooltip


# uicube.py:175 CubeWindow.GetResultCount
func GetResultCount() -> int:
	return self.cubeResultInfos.size()


# uicube.py:178 CubeWindow.OnScrollResultList
func OnScrollResultList() -> void:
	var count: int = self.GetResultCount()
	var scrollLineCount: int = maxi(0, count - self.RESULT_SLOT_COUNT)
	var startIndex: int = int(scrollLineCount * self.contentScrollbar.GetPos())

	if startIndex != self.firstSlotIndex:
		self.firstSlotIndex = startIndex
		self.Refresh()


# uicube.py:187 CubeWindow.OnRunMouseWheel
func OnRunMouseWheel(nLen: int) -> void:
	if nLen > 0:
		self.contentScrollbar.OnUp()
	else:
		self.contentScrollbar.OnDown()


# uicube.py:193 CubeWindow.AddCubeResultItem
func AddCubeResultItem(itemVnum: int, count: int) -> void:
	self.cubeResultInfos.append([itemVnum, count])


# uicube.py:197 CubeWindow.AddMaterialInfo
func AddMaterialInfo(itemIndex: int, orderIndex: int, itemVnum: int, itemCount: int) -> void:
	if not self.cubeMaterialInfos.has(itemIndex):
		self.cubeMaterialInfos[itemIndex] = [[], [], [], [], []]
	self.cubeMaterialInfos[itemIndex][orderIndex].append([itemVnum, itemCount])


# uicube.py:204 CubeWindow.ClearCubeResultItem
func ClearCubeResultItem() -> void:
	self.cubeResultInfos = []
	self.Refresh()


# uicube.py:208 CubeWindow.Destroy
func Destroy() -> void:
	self.ClearDictionary()
	self.titleBar = null
	self.btnAccept = null
	self.btnCancel = null
	self.cubeSlot = null
	self.tooltipItem = null
	self.needMoney = null


# uicube.py:218 CubeWindow.__OverOutMaterialSlot
func __OverOutMaterialSlot() -> void:
	if self.tooltipItem:
		self.tooltipItem.SetCannotUseItemForceSetDisableColor(true)
		self.tooltipItem.HideToolTip()


# uicube.py:222 CubeWindow.__OverInCubeResultSlot
func __OverInCubeResultSlot(_trash, resultIndex: int) -> void:
	if not self.tooltipItem:
		return
	self.tooltipItem.ClearToolTip()
	self.tooltipItem.SetCannotUseItemForceSetDisableColor(true)

	var metinSlot: Array = []
	for i in range(player.METIN_SOCKET_MAX_NUM):
		metinSlot.append(0)
	var attrSlot: Array = []
	for i in range(player.ATTRIBUTE_SLOT_MAX_NUM):
		attrSlot.append([0, 0])

	var idx: int = resultIndex + self.firstSlotIndex
	var itemVnum = self.cubeResultInfos[idx][0]
	self.tooltipItem.AddItemData(itemVnum, metinSlot, attrSlot)


# uicube.py:241 CubeWindow.__OnSelectMaterialSlot
func __OnSelectMaterialSlot(_trash, resultIndex: int, materialIndex: int) -> void:
	var idx: int = resultIndex + self.firstSlotIndex
	if not self.cubeMaterialInfos.has(idx):
		return

	var materialInfo = self.cubeMaterialInfos[idx]
	var materialCount: int = materialInfo[materialIndex].size()
	if 0 == materialCount:
		return

	for pair in materialInfo[materialIndex]:
		var itemVnum = pair[0]
		var itemCount = pair[1]
		var bAddedNow: bool = false
		item.SelectItem(itemVnum)
		var sz = item.GetItemSize()
		var itemSizeY: int = int(sz[1])

		if player.GetItemCountByVnum(itemVnum) >= itemCount:
			for i in range(player.INVENTORY_SLOT_COUNT):
				var vnum = player.GetItemIndex(i)
				var count = player.GetItemCount(i)

				if vnum == itemVnum and count >= itemCount:
					var bAlreadyExists: bool = false
					for slotPos in self.cubeItemInfo:
						if self.cubeItemInfo[slotPos] == i:
							bAlreadyExists = true
					if bAlreadyExists:
						continue

					var bCanAddSlot: bool = false
					for slotPos in range(self.cubeSlot.GetSlotCount()):
						if not self.cubeItemInfo.has(slotPos):
							var upperColumnItemSizeY: int = -1
							var currentSlotLine: int = int(slotPos / self.CUBE_SLOT_COUNTX)
							var cubeColumn: int = int(slotPos % self.CUBE_SLOT_COUNTX)

							if self.cubeItemInfo.has(cubeColumn):
								var columnVNUM = player.GetItemIndex(self.cubeItemInfo[cubeColumn])
								item.SelectItem(columnVNUM)
								var colSz = item.GetItemSize()
								if 3 == int(colSz[1]):
									continue

							if 0 < currentSlotLine and self.cubeItemInfo.has(slotPos - self.CUBE_SLOT_COUNTX):
								var upperColumnVNUM = player.GetItemIndex(self.cubeItemInfo[slotPos - self.CUBE_SLOT_COUNTX])
								item.SelectItem(upperColumnVNUM)
								var upSz = item.GetItemSize()
								upperColumnItemSizeY = int(upSz[1])

							if 1 == itemSizeY:
								if 0 == currentSlotLine:
									bCanAddSlot = true
								elif 1 == currentSlotLine and 1 == upperColumnItemSizeY:
									bCanAddSlot = true
								elif 2 == currentSlotLine:
									bCanAddSlot = true
							elif 2 == itemSizeY:
								if 0 == currentSlotLine and not self.cubeItemInfo.has(cubeColumn + self.CUBE_SLOT_COUNTX):
									bCanAddSlot = true
								elif 1 == currentSlotLine and 1 == upperColumnItemSizeY and not self.cubeItemInfo.has(cubeColumn + (self.CUBE_SLOT_COUNTX * 2)):
									bCanAddSlot = true
							else:
								if not self.cubeItemInfo.has(cubeColumn) and not self.cubeItemInfo.has(cubeColumn + self.CUBE_SLOT_COUNTX) and not self.cubeItemInfo.has(cubeColumn + (self.CUBE_SLOT_COUNTX * 2)):
									bCanAddSlot = true

							if bCanAddSlot:
								self.cubeItemInfo[slotPos] = i
								self.cubeSlot.SetItemSlot(slotPos, vnum, count)
								net.SendChatPacket("/cube add %d %d" % [slotPos, i])
								bAddedNow = true

						if bAddedNow:
							break

					if bAddedNow:
						break

			if bAddedNow:
				break


# uicube.py:333 CubeWindow.__OverInMaterialSlot
func __OverInMaterialSlot(_trash, resultIndex: int, col: int) -> void:
	if not self.tooltipItem:
		return
	self.tooltipItem.ClearToolTip()
	self.tooltipItem.SetCannotUseItemForceSetDisableColor(false)

	var idx: int = resultIndex + self.firstSlotIndex
	if not self.cubeMaterialInfos.has(idx):
		return

	var i: int = 0
	var materialInfo = self.cubeMaterialInfos[idx]
	var materialCount: int = materialInfo[col].size()

	for pair in materialInfo[col]:
		var itemVnum = pair[0]
		var count = pair[1]
		item.SelectItem(itemVnum)
		if player.GetItemCountByVnum(itemVnum) >= count:
			self.tooltipItem.AppendTextLine("%s" % item.GetItemName(), grp.GenerateColor(0.5411, 0.7254, 0.5568, 1.0)).SetFeather()
		else:
			self.tooltipItem.AppendTextLine("%s" % item.GetItemName(), grp.GenerateColor(0.9, 0.4745, 0.4627, 1.0)).SetFeather()

		if i < materialCount - 1:
			self.tooltipItem.AppendTextLine(str(uiScriptLocale.Get("CUBE_REQUIRE_MATERIAL_OR")))
		i += 1

	self.tooltipItem.Show()


# uicube.py:360 CubeWindow.Open
func Open() -> void:
	self.cubeItemInfo = {}
	self.cubeResultInfos = []
	self.cubeMaterialInfos = {}

	self.Refresh()
	self.Show()

	self.isUsable = true
	var pos = player.GetMainCharacterPosition()
	self.xShopStart = pos[0]
	self.yShopStart = pos[1]


# uicube.py:371 CubeWindow.UpdateInfo
func UpdateInfo(gold: int, _itemVnum: int, _count: int) -> void:
	if self.needMoney:
		self.needMoney.SetText(localeInfo.NumberToMoneyString(gold))
	self.Refresh()


# uicube.py:377 CubeWindow.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.__OnCloseButtonClick()
	return true


# uicube.py:381 CubeWindow.Close
func Close() -> void:
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()

	self.__ClearCubeItemMouseEvent()

	self.Hide()
	self.cubeItemInfo = {}
	self.cubeMaterialInfos = {}
	# Defect: uicube.py:391 reset cubeResultInfos to {} instead of [] (list).
	self.cubeResultInfos = []
	self.firstSlotIndex = 0
	self.contentScrollbar.SetPos(0)

	if self.needMoney:
		self.needMoney.SetText("0")


# uicube.py:398 CubeWindow.Clear
func Clear() -> void:
	self.Refresh()


# uicube.py:401 CubeWindow.ClearOldSlots
func ClearOldSlots() -> void:
	for x in self.resultSlots:
		x.ClearSlot(0)
	for row in self.materialSlots:
		for x in row:
			x.ClearSlot(0)


# uicube.py:405 CubeWindow.Refresh
func Refresh() -> void:
	for slotPos in range(self.cubeSlot.GetSlotCount()):
		if not self.cubeItemInfo.has(slotPos):
			self.cubeSlot.ClearSlot(slotPos)
			continue

		var invenPos = self.cubeItemInfo[slotPos]
		var itemCount = player.GetItemCount(invenPos)
		if itemCount > 0:
			self.cubeSlot.SetItemSlot(slotPos, player.GetItemIndex(invenPos), itemCount)
		else:
			self.cubeItemInfo.erase(slotPos)
			self.cubeSlot.ClearSlot(slotPos)

	var i: int = 0
	for idx in range(self.firstSlotIndex, self.cubeResultInfos.size()):
		var pair = self.cubeResultInfos[idx]
		var itemVnum = pair[0]
		var count = pair[1]
		var currentSlot = self.resultSlots[i]

		item.SelectItem(itemVnum)
		currentSlot.SetItemSlot(0, itemVnum, count)
		currentSlot.Show()

		item.SelectItem(itemVnum)
		var sz = item.GetItemSize()
		var sizeY: int = int(sz[1])
		var lpos = currentSlot.GetLocalPosition()
		currentSlot.SetSize(self.SLOT_SIZEX, self.SLOT_SIZEY * sizeY)

		var adjustLocalY: int = 0
		if sizeY < 3:
			adjustLocalY = int(32 / sizeY)
		currentSlot.SetPosition(lpos[0], adjustLocalY)

		i += 1
		if 3 <= i:
			break

	if self.cubeMaterialInfos.has(self.firstSlotIndex):
		for rowIdx in range(self.RESULT_SLOT_COUNT):
			if not self.cubeMaterialInfos.has(self.firstSlotIndex + rowIdx):
				break
			var materialList = self.cubeMaterialInfos[self.firstSlotIndex + rowIdx]
			var j: int = 0
			for materialInfo in materialList:
				if 0 < materialInfo.size():
					var currentSlot = self.materialSlots[rowIdx][j]
					var itemVnum = materialInfo[0][0]
					var itemCount = materialInfo[0][1]
					currentSlot.SetItemSlot(0, itemVnum, itemCount)
					j += 1

					item.SelectItem(itemVnum)
					var sz = item.GetItemSize()
					var sizeY: int = int(sz[1])
					var lpos = currentSlot.GetLocalPosition()
					currentSlot.SetSize(self.SLOT_SIZEX, self.SLOT_SIZEY * sizeY)

					var adjustLocalY: int = 0
					if sizeY < 3:
						adjustLocalY = int(32 / sizeY)
					currentSlot.SetPosition(lpos[0], adjustLocalY)

			for k in range(5):
				if k >= j:
					self.materialSlots[rowIdx][k].ClearSlot(0)

	self.cubeSlot.RefreshSlot()


# uicube.py:481 CubeWindow.__OnCloseButtonClick
func __OnCloseButtonClick() -> void:
	if self.isUsable:
		self.isUsable = false
		net.SendChatPacket("/cube close")
	self.Close()


# uicube.py:490 CubeWindow.__OnAcceptButtonClick
func __OnAcceptButtonClick() -> void:
	if self.cubeItemInfo.size() == 0:
		return
	net.SendChatPacket("/cube make")


# uicube.py:496 CubeWindow.__OnSelectEmptySlot
func __OnSelectEmptySlot(selectedSlotPos: int) -> void:
	if mouseModule.mouseController.isAttached():
		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		mouseModule.mouseController.DeattachObject()

		if app.ENABLE_EXTEND_INVEN_SYSTEM:
			if player.SLOT_TYPE_INVENTORY != attachedSlotType:
				return
			for slotPos in self.cubeItemInfo.keys():
				if self.cubeItemInfo[slotPos] == attachedSlotPos:
					self.cubeItemInfo.erase(slotPos)
			self.cubeItemInfo[selectedSlotPos] = attachedSlotPos
			net.SendChatPacket("/cube add %d %d" % [selectedSlotPos, attachedSlotPos])
		else:
			if player.IsEquipmentSlot(attachedSlotPos):
				return
			if player.SLOT_TYPE_INVENTORY != attachedSlotType:
				return
			for slotPos in self.cubeItemInfo.keys():
				if self.cubeItemInfo[slotPos] == attachedSlotPos:
					self.cubeItemInfo.erase(slotPos)
			self.cubeItemInfo[selectedSlotPos] = attachedSlotPos
			net.SendChatPacket("/cube add %d %d" % [selectedSlotPos, attachedSlotPos])

	self.Refresh()


# uicube.py:531 CubeWindow.__OnSelectItemSlot
func __OnSelectItemSlot(selectedSlotPos: int) -> void:
	if mouseModule.mouseController.isAttached():
		snd.PlaySound("sound/ui/loginfail.wav")
		mouseModule.mouseController.DeattachObject()
	else:
		if not self.cubeItemInfo.has(selectedSlotPos):
			return
		self.__SetCanMouseEventSlot(self.cubeItemInfo[selectedSlotPos])
		snd.PlaySound("sound/ui/drop.wav")
		net.SendChatPacket("/cube del %d " % selectedSlotPos)
		self.cubeItemInfo.erase(selectedSlotPos)
		self.Refresh()


# uicube.py:549 CubeWindow.__OnOverInItem
func __OnOverInItem(slotIndex: int) -> void:
	if self.tooltipItem:
		if self.cubeItemInfo.has(slotIndex):
			self.tooltipItem.SetInventoryItem(self.cubeItemInfo[slotIndex])


# uicube.py:554 CubeWindow.__OnOverOutItem
func __OnOverOutItem() -> void:
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()


# uicube.py:558 CubeWindow.OnUpdate
func OnUpdate() -> void:
	var USE_SHOP_LIMIT_RANGE: int = 1000
	var pos = player.GetMainCharacterPosition()
	if abs(pos[0] - self.xShopStart) > USE_SHOP_LIMIT_RANGE or abs(pos[1] - self.yShopStart) > USE_SHOP_LIMIT_RANGE:
		self.__OnCloseButtonClick()
	self.__UpdateCantMouseEvent()


# uicube.py:569 CubeWindow.__UpdateCantMouseEvent
func __UpdateCantMouseEvent() -> void:
	if not self.inven:
		return
	var invenPage: int = int(self.inven.GetInventoryPageIndex())
	var min_range: int = invenPage * player.INVENTORY_PAGE_SIZE
	var max_range: int = (invenPage + 1) * player.INVENTORY_PAGE_SIZE

	for slotPos in self.cubeItemInfo:
		var inven_slot_pos: int = int(self.cubeItemInfo[slotPos])
		if min_range <= inven_slot_pos and inven_slot_pos < max_range:
			self.inven.wndItem.SetCantMouseEventSlot(inven_slot_pos - min_range)


# uicube.py:588 CubeWindow.__SetCanMouseEventSlot
func __SetCanMouseEventSlot(invenPos: int) -> void:
	if not self.inven:
		return
	var invenPage: int = int(self.inven.GetInventoryPageIndex())
	var min_range: int = invenPage * player.INVENTORY_PAGE_SIZE
	var max_range: int = (invenPage + 1) * player.INVENTORY_PAGE_SIZE
	if min_range <= invenPos and invenPos < max_range:
		self.inven.wndItem.SetCanMouseEventSlot(invenPos - min_range)


# uicube.py:603 CubeWindow.__ClearCubeItemMouseEvent
func __ClearCubeItemMouseEvent() -> void:
	if not self.inven:
		return
	var invenPage: int = int(self.inven.GetInventoryPageIndex())
	var min_range: int = invenPage * player.INVENTORY_PAGE_SIZE
	var max_range: int = (invenPage + 1) * player.INVENTORY_PAGE_SIZE

	for slotPos in self.cubeItemInfo:
		var inven_slot_pos: int = int(self.cubeItemInfo[slotPos])
		if min_range <= inven_slot_pos and inven_slot_pos < max_range:
			self.inven.wndItem.SetCanMouseEventSlot(inven_slot_pos - min_range)


# uicube.py:621 CubeWindow.SetInven
func SetInven(inv) -> void:
	self.inven = inv
