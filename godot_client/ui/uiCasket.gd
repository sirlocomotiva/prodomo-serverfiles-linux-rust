class_name uiCasket
## Port of `client/root/uicasket.py` (godot_client/PORTING.md).

static var CHEST_ITEMS = {} # uicasket.py:8


# uicasket.py:10 CasketDialog
class CasketDialog extends ui.ScriptWindow:
	const MAX_SHOW = 4 # uicasket.py:12

	# uicasket.py:13 CasketDialog.CasketItem
	class CasketItem extends ui.BoxedBoard:
		const ITEM_SIZE = [134, 134] # uicasket.py:14
		const ITEM_Y = 200 # uicasket.py:15

		var __Vnum
		var __BackName
		var __ItemName
		var __ItemImage
		var __ItemToolTip
		var __ToolTip

		# uicasket.py:17 CasketDialog.CasketItem.__init__
		func _init(iVnum, iCount):
			super._init()
			self.SetSize(ITEM_SIZE[0], ITEM_SIZE[1])

			item.SelectItem(iVnum)
			self.__Vnum = iVnum

			self.__BackName = ui.BoxedBoard.new()
			self.__BackName.SetParent(self)
			self.__BackName.SetPosition(0, 100)
			self.__BackName.SetSize(134, 34)
			self.__BackName.Show()

			self.__ItemName = ui.TextLine_.new()
			self.__ItemName.SetParent(self.__BackName)
			self.__ItemName.SetPosition(0, 0)
			self.__ItemName.SetText(item.GetItemName())
			self.__ItemName.SetOutline()
			self.__ItemName.SetFeather()
			self.__ItemName.SetLimitWidth(134)
			self.__ItemName.SetMultiLine()
			self.__ItemName.SetWindowHorizontalAlignCenter()
			self.__ItemName.SetHorizontalAlignCenter()
			self.__ItemName.SetText("%sx %s" % [str(iCount), str(item.GetItemName())])
			self.__ItemName.Show()

			var ySize = item.GetItemSize()[1] * 32

			self.__ItemImage = ui.SlotWindow.new()
			self.__ItemImage.SetParent(self)
			self.__ItemImage.SetWindowHorizontalAlignCenter()
			self.__ItemImage.SetWindowVerticalAlignCenter()
			self.__ItemImage.SetPosition(0, -16)
			self.__ItemImage.AppendSlot(0, 0, 0, 32, ySize)
			self.__ItemImage.SetSize(32, ySize)
			self.__ItemImage.SetOverInItemEvent(Callable(self, "__OverInItem"))
			self.__ItemImage.SetOverOutItemEvent(Callable(self, "__OverOutItem"))
			self.__ItemImage.SetItemSlot(0, self.__Vnum, 0)
			self.__ItemImage.RefreshSlot()
			self.__ItemImage.Show()

			self.__ItemToolTip = uiToolTip.ItemToolTip.new()

		# uicasket.py:60 CasketDialog.CasketItem.__OverInItem
		func __OverInItem(_slotIndex = 0):
			if self.__ItemToolTip:
				self.__ItemToolTip.SetItemToolTip(self.__Vnum)
				self.__ItemToolTip.ShowToolTip()

		# uicasket.py:65 CasketDialog.CasketItem.__OverOutItem
		func __OverOutItem():
			if self.__ItemToolTip:
				self.__ItemToolTip.HideToolTip()

		# uicasket.py:69 CasketDialog.CasketItem.__del__
		func _notification(what: int) -> void:
			if what == NOTIFICATION_PREDELETE:
				__BackName = null
				__ItemImage = null
				__ItemName = null
				__ToolTip = null
				__Vnum = 0

	var __ActualItems
	var __ActualPage
	var __ActualSlot
	var __ActualVnum
	var __ItemSlot
	var __PrevButton
	var __NextButton
	var __ToolTip
	var __ArrowImg
	var __IsByVnum

	# uicasket.py:75 CasketDialog.__init__
	func _init():
		super._init()
		self.__Clear()
		self.__LoadWindow()

	# uicasket.py:80 CasketDialog.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uicasket.py:83 CasketDialog.__LoadWindow
	func __LoadWindow():
		var layoutLoader = ui.UILayoutLoader.new()
		layoutLoader.LoadScriptFile(self, "UIScript/casketwindow.py")

		self.GetChild("TitleBar").SetCloseEvent(Callable(self, "Hide"))
		self.__ItemSlot = self.GetChild("ItemSlot")

		self.__PrevButton = self.GetChild("PrevButton")
		self.__NextButton = self.GetChild("NextButton")

		self.__PrevButton.SetEvent(Callable(self, "__PageBack"))
		self.__NextButton.SetEvent(Callable(self, "__PageForward"))

		self.__ArrowImg = self.GetChild("ItemArrow")

		var toolTip = uiToolTip.ItemToolTip.new()
		toolTip.SetParent(self)
		toolTip.SetPosition(0, 30)
		toolTip.SetFollow(false)
		toolTip.SetWindowHorizontalAlignCenter()
		self.__ToolTip = toolTip

	# uicasket.py:105 CasketDialog.__Clear
	func __Clear():
		self.__ActualItems = []
		self.__ActualPage = 0
		self.__ActualSlot = -1
		self.__ActualVnum = 0
		self.__ItemSlot = null
		self.__PrevButton = null
		self.__NextButton = null
		self.__ToolTip = null
		self.__ArrowImg = null
		self.__IsByVnum = false

	# uicasket.py:117 CasketDialog.__PageForward
	func __PageForward():
		var nextPage = self.__GetCurrentPage() + MAX_SHOW
		if nextPage < self.__GetPageCount():
			self.__SetPage(nextPage)

	# uicasket.py:122 CasketDialog.__PageBack
	func __PageBack():
		var nextPage = self.__GetCurrentPage() - MAX_SHOW
		if nextPage >= 0:
			self.__SetPage(nextPage)

	# uicasket.py:127 CasketDialog.__GetCurrentPage
	func __GetCurrentPage():
		return self.__ActualPage

	# uicasket.py:130 CasketDialog.__SetPage
	func __SetPage(page):
		var slice_end = mini(self.__ActualPage + MAX_SHOW, self.__ActualItems.size())
		for idx in range(self.__ActualPage, slice_end):
			self.__ActualItems[idx].Hide()

		self.__ActualPage = page
		self.__RefreshPage()

	# uicasket.py:137 CasketDialog.__GetPageCount
	func __GetPageCount():
		return self.__ActualItems.size()

	# uicasket.py:140 CasketDialog.__RefreshPage
	func __RefreshPage():
		var i = 0
		var slice_end = mini(self.__ActualPage + MAX_SHOW, self.__ActualItems.size())
		for idx in range(self.__ActualPage, slice_end):
			var element = self.__ActualItems[idx]
			element.SetPosition(24 + (CasketItem.ITEM_SIZE[0] * i), CasketItem.ITEM_Y)
			element.Show()
			i += 1

	# uicasket.py:147 CasketDialog.Destroy
	func Destroy():
		self.__Clear()
		self.ClearDictionary()
		self.Hide()

	# uicasket.py:152 CasketDialog.OnPressEscapeKey
	func OnPressEscapeKey():
		self.Hide()
		return true

	# uicasket.py:156 CasketDialog.LoadItem
	func LoadItem(iSlot):
		self.__ActualPage = 0
		self.__ActualSlot = iSlot
		self.__ActualVnum = player.GetItemIndex(iSlot)
		self.__IsByVnum = false
		self.Build()

	# uicasket.py:163 CasketDialog.LoadItemByVnum
	func LoadItemByVnum(iVnum):
		self.__ActualPage = 0
		self.__ActualVnum = iVnum
		self.__IsByVnum = true
		self.BuildByVnum()

	# uicasket.py:169 CasketDialog.AddItem
	func AddItem(base_vnum, vnum, count):
		if not uiCasket.CHEST_ITEMS.has(base_vnum):
			uiCasket.CHEST_ITEMS[base_vnum] = []

		uiCasket.CHEST_ITEMS[base_vnum].append([vnum, count])

	# uicasket.py:175 CasketDialog.BuildByVnum
	func BuildByVnum():
		self.__ActualItems = []

		if self.__ActualVnum == 0:
			return

		if uiCasket.CHEST_ITEMS.has(self.__ActualVnum):
			for entry in uiCasket.CHEST_ITEMS[self.__ActualVnum]:
				var vnum = entry[0]
				var count = entry[1]
				var element = CasketItem.new(vnum, count)
				element.SetParent(self)
				self.__ActualItems.append(element)

			if self.__ToolTip:
				self.__ToolTip.ClearToolTip()
				self.__ToolTip.SetItemToolTip(self.__ActualVnum)
				self.__ToolTip.SetWindowHorizontalAlignCenter()
				self.__ToolTip.Show()
				self.__ArrowImg.SetPosition(0, self.__ToolTip.GetHeight() + self.__ArrowImg.GetHeight() / 2 + 30)

			self.__ItemSlot.SetItemSlot(0, self.__ActualVnum, 0)
			self.__ItemSlot.RefreshSlot()

			self.SetTop()
			self.Show()
		else:
			net.SendChatPacket("/fetch_casket_items %s" % str(self.__ActualVnum))

		self.__RefreshPage()

	# uicasket.py:203 CasketDialog.Build
	func Build():
		if UiUtil.eq(self.__IsByVnum, true):
			self.BuildByVnum()
			return

		self.__ActualItems = []

		if self.__ActualSlot == -1 or self.__ActualVnum == 0:
			return

		if uiCasket.CHEST_ITEMS.has(self.__ActualVnum):
			for entry in uiCasket.CHEST_ITEMS[self.__ActualVnum]:
				var vnum = entry[0]
				var count = entry[1]
				var element = CasketItem.new(vnum, count)
				element.SetParent(self)
				self.__ActualItems.append(element)

			if self.__ToolTip:
				self.__ToolTip.ClearToolTip()
				self.__ToolTip.SetInventoryItem(self.__ActualSlot)
				self.__ToolTip.SetWindowHorizontalAlignCenter()
				self.__ToolTip.Show()
				self.__ArrowImg.SetPosition(0, self.__ToolTip.GetHeight() + self.__ArrowImg.GetHeight() / 2 + 30)

			self.__ItemSlot.SetItemSlot(0, self.__ActualVnum, 0)
			self.__ItemSlot.RefreshSlot()

			self.SetTop()
			self.Show()
		else:
			net.SendChatPacket("/fetch_casket_items %s" % str(self.__ActualVnum))

		self.__RefreshPage()
