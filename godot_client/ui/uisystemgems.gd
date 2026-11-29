class_name uisystemgems
## Port of `client/root/uisystemgems.py` (godot_client/PORTING.md).


# uisystemgems.py:14 SelectGems
class SelectGems extends ui.ScriptWindow:
	var tooltipItem = null
	var slot_inventario: Array = []
	var slot_gui: Array = []
	var slotPos: int = 0
	var slot_select: int = 0

	var board = null
	var titleBar = null
	var itemSlot = null
	var btnExit = null

	# uisystemgems.py:16 SelectGems.__init__
	func _init():
		super._init()
		self.tooltipItem = uiToolTip.ItemToolTip.new()
		self.tooltipItem.Hide()
		self.slot_inventario = []
		self.slot_gui = []
		self.slotPos = 0
		self.slot_select = 0

	# uisystemgems.py:27 SelectGems.LoadWindow
	func LoadWindow():
		var layoutLoader = ui.UILayoutLoader.new()
		layoutLoader.LoadScriptFile(self, "UIScript/selectitemwindow.py")

		self.board = self.GetChild("board")
		self.titleBar = self.GetChild("TitleBar")
		self.itemSlot = self.GetChild("ItemSlot")
		self.btnExit = self.GetChild("ExitButton")

		self.titleBar.SetCloseEvent(Callable(self, "Close"))
		self.btnExit.SetEvent(Callable(self, "Close"))
		self.itemSlot.SetSlotStyle(wndMgr.SLOT_STYLE_NONE)
		self.itemSlot.SAFE_SetButtonEvent("LEFT", "EXIST", Callable(self, "SelectItemSlot"))
		self.itemSlot.SetOverInItemEvent(Callable(self, "OverInItem"))
		self.itemSlot.SetOverOutItemEvent(Callable(self, "OverOutItem"))

	# uisystemgems.py:49 SelectGems.Close
	func Close():
		wndMgr.OnceIgnoreMouseLeftButtonUpEvent()
		self.Hide()

	# uisystemgems.py:53 SelectGems.Open
	func Open():
		self.Clear()
		self.Show()
		self.RefreshSlot(false)

	# uisystemgems.py:58 SelectGems.Clear
	func Clear():
		self.slot_inventario = []
		self.slot_gui = []
		self.slotPos = 0
		self.slot_select = 0

	# uisystemgems.py:61 SelectGems.SelectItemSlot
	func SelectItemSlot(p_slotPos):
		wndMgr.OnceIgnoreMouseLeftButtonUpEvent()
		var SlotInventario = self.slot_inventario[p_slotPos]
		self.slot_select = p_slotPos
		net.SendChatPacket("/w_gaya craft %d" % SlotInventario)

	# uisystemgems.py:67 SelectGems.SetTableSize
	func SetTableSize(size):
		var SLOT_X_COUNT = 5
		self.itemSlot.ArrangeSlot(0, SLOT_X_COUNT, size, 32, 32, 0, 0)
		self.itemSlot.RefreshSlot()
		self.itemSlot.SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)
		self.board.SetSize(self.board.GetWidth(), 76 + 32 * size)
		self.SetSize(self.board.GetWidth(), 76 + 32 * size)
		self.UpdateRect()

	# uisystemgems.py:76 SelectGems.RefreshSlot
	func RefreshSlot(refresh = false):
		if not refresh:
			for i in range(player.INVENTORY_PAGE_SIZE * 5):
				var slotNumber = i
				var itemVNum = player.GetItemIndex(slotNumber)

				if 0 == itemVNum or not item.IsMetin(itemVNum):
					continue

				item.SelectItem(itemVNum)
				var itemGrade = self.CheckGradeStone(item.GetItemName())
				if itemGrade > "3":
					continue

				self.slot_inventario.append(slotNumber)
				self.slot_gui.append(self.slotPos)

				self.slotPos += 1
				if self.slotPos > 54:
					break

		var itemCount = self.slot_inventario.size()
		if itemCount < 15:
			self.SetTableSize(3)
		else:
			var lineCount = 3
			lineCount += int(itemCount - 15) / 5
			if itemCount % 5:
				lineCount += 1
			self.SetTableSize(lineCount)

		var count = 0
		for inventoryPos in self.slot_inventario:
			var itemVNum = player.GetItemIndex(inventoryPos)
			var cnt = player.GetItemCount(inventoryPos)

			if cnt <= 1:
				cnt = 0

			self.itemSlot.SetItemSlot(count, itemVNum, cnt)
			count += 1

		self.itemSlot.RefreshSlot()
		if refresh and self.tooltipItem != null:
			self.tooltipItem.Hide()

	# uisystemgems.py:127 SelectGems.OverOutItem
	func OverOutItem():
		if self.tooltipItem != null:
			self.tooltipItem.HideToolTip()

	# uisystemgems.py:131 SelectGems.OverInItem
	func OverInItem(slotIndex):
		if self.tooltipItem != null:
			var inventorySlotPos = self.slot_inventario[slotIndex]
			self.tooltipItem.SetInventoryItem(inventorySlotPos)

	# uisystemgems.py:136 SelectGems.CheckGradeStone
	func CheckGradeStone(p_name):
		var s = str(p_name)
		var Search = s.rfind("+")
		if Search < 0 or Search + 1 >= s.length():
			return "0"
		return s.substr(Search + 1, 1)

	# uisystemgems.py:141 SelectGems.SucceedGaya
	func SucceedGaya():
		if self.slot_select >= 0 and self.slot_select < self.slot_inventario.size():
			self.slot_inventario.remove_at(self.slot_select)
		if self.slot_select >= 0 and self.slot_select < self.slot_gui.size():
			self.slot_gui.remove_at(self.slot_select)
		self.RefreshSlot(true)


# uisystemgems.py:147 SelectGemsShop
class SelectGemsShop extends ui.ScriptWindow:
	var tooltipItem = null
	var MessageBuy = null
	var pLeftTime: int = 0
	var items: Array = []
	var slots_block: Array = []

	var bg = null
	var refresh_items = null
	var btnExit = null
	var time_gaya = null
	var ItemSlotResult = null
	var name: Dictionary = {}
	var icongaya: Dictionary = {}

	# uisystemgems.py:149 SelectGemsShop.__init__
	func _init():
		super._init()
		self.tooltipItem = uiToolTip.ItemToolTip.new()
		self.tooltipItem.Hide()
		self.MessageBuy = uiCommon.QuestionDialog.new()
		self.pLeftTime = 0
		self.items = []
		self.slots_block = []

	# uisystemgems.py:165 SelectGemsShop.LoadWindow
	func LoadWindow():
		var layoutLoader = ui.UILayoutLoader.new()
		layoutLoader.LoadScriptFile(self, "UIScript/gemshopwindow.py")

		self.bg = self.GetChild("bg_slots")
		self.refresh_items = self.GetChild("refresh_button")
		self.btnExit = self.GetChild("TitleBar")
		self.time_gaya = self.GetChild("time_gaya")

		self.btnExit.SetCloseEvent(Callable(self, "Close"))
		self.refresh_items.SetEvent(Callable(self, "RefreshItems"))

		self.ItemSlotResult = ui.GridSlotWindow.new()
		self.ItemSlotResult.SetParent(self.bg)
		self.ItemSlotResult.SetPosition(8, 28)
		self.ItemSlotResult.ArrangeSlot(0, 3, 3, 32, 32, 13, 26)
		self.ItemSlotResult.SAFE_SetButtonEvent("LEFT", "EXIST", Callable(self, "SelectItemSlot"))
		self.ItemSlotResult.SetOverInItemEvent(Callable(self, "OverInItem"))
		self.ItemSlotResult.SetOverOutItemEvent(Callable(self, "OverOutItem"))
		self.ItemSlotResult.Show()

		var positions = [
			[8, 28], [8 + 45, 28], [8 + (45 * 2), 28],
			[8, 28 + 58], [8 + 45, 28 + 58], [8 + (45 * 2), 28 + 58],
			[8, 28 + (58 * 2)], [8 + 45, 28 + (58 * 2)], [8 + (45 * 2), 28 + (58 * 2)]
		]

		self.name = {}
		self.icongaya = {}
		var count = 0
		for _i in positions:
			self.icongaya[count] = ui.ImageBox.new()
			self.icongaya[count].SetParent(self.bg)
			self.icongaya[count].SetPosition(positions[count][0] - 2, positions[count][1] + 40)
			self.icongaya[count].LoadImage("d:/ymir work/ui/gemshop/gemshop_gemicon.sub")
			self.icongaya[count].Show()

			self.name[count] = ui.TextLine_.new()
			self.name[count].SetParent(self.bg)
			self.name[count].SetPosition(positions[count][0] + 14, positions[count][1] + 39)
			self.name[count].Show()
			count += 1

	# uisystemgems.py:217 SelectGemsShop.Open
	func Open():
		self.Show()

	# uisystemgems.py:220 SelectGemsShop.Time
	func Time(p_time):
		self.pLeftTime = int(p_time)

	# uisystemgems.py:223 SelectGemsShop.SetTime
	func SetTime(p_time):
		var time_collect = p_time - app.GetGlobalTimeStamp()

		if time_collect < 0:
			time_collect = 0
			net.SendChatPacket("/w_gaya refresh_time")

		self.time_gaya.SetText(self.__FormatTime(time_collect))

	# uisystemgems.py:232 SelectGemsShop.__FormatTime
	func __FormatTime(p_time):
		var t = int(p_time)
		var m = int(t / 60)
		var s = t % 60
		var h = int(m / 60)
		m = m % 60
		return "%d:%02d:%02d" % [h, m, s]

	# uisystemgems.py:237 SelectGemsShop.OnUpdate
	func OnUpdate():
		self.SetTime(self.pLeftTime)

	# uisystemgems.py:240 SelectGemsShop.Clear
	func Clear():
		self.items = []
		self.slots_block = []

	# uisystemgems.py:244 SelectGemsShop.Close
	func Close():
		self.Clear()
		self.Hide()

	# uisystemgems.py:248 SelectGemsShop.Information
	func Information(vnums, precios, count):
		self.items.append([int(vnums), int(precios), int(count)])

	# uisystemgems.py:251 SelectGemsShop.SlotsDesblock
	func SlotsDesblock(slot0, slot1, slot2, slot3, slot4, slot5):
		self.slots_block.append([slot0, slot1, slot2, slot3, slot4, slot5])
		var count = 0
		for i in range(0, 6):
			if str(self.slots_block[0][i]) == "0":
				self.ItemSlotResult.DisableSlot(count + 3)
			count += 1

	# uisystemgems.py:259 SelectGemsShop.LoadInformation
	func LoadInformation():
		for i in range(0, self.items.size()):
			self.name[i].SetText(str(self.items[i][1]))
			self.ItemSlotResult.SetItemSlot(i, self.items[i][0], self.items[i][2])

	# uisystemgems.py:264 SelectGemsShop.SelectItemSlot
	func SelectItemSlot(slotPos):
		if slotPos >= 3:
			if self.slots_block.size() > 0 and str(self.slots_block[0][slotPos - 3]) == "0":
				self.MessageBuy.SetText(localeInfo.Get("GEMS1"))
			else:
				self.MessageBuy.SetText(localeInfo.Get("GEMS2"))
		else:
			self.MessageBuy.SetText(localeInfo.Get("GEMS3"))
		self.MessageBuy.SetAcceptEvent(Callable(self, "BuyFunction").bind(true, slotPos))
		self.MessageBuy.SetCancelEvent(Callable(self, "BuyFunction").bind(false, slotPos))
		self.MessageBuy.Open()

	# uisystemgems.py:276 SelectGemsShop.OverOutItem
	func OverOutItem():
		if self.tooltipItem != null:
			self.tooltipItem.HideToolTip()

	# uisystemgems.py:280 SelectGemsShop.OverInItem
	func OverInItem(slotIndex):
		if self.tooltipItem != null:
			self.tooltipItem.ClearToolTip()
			self.tooltipItem.AddItemData(int(self.items[slotIndex][0]), 0)

	# uisystemgems.py:285 SelectGemsShop.RefreshItems
	func RefreshItems():
		self.MessageBuy.SetText(localeInfo.Get("GEMS4"))
		self.MessageBuy.SetAcceptEvent(Callable(self, "RefreshFunction").bind(true))
		self.MessageBuy.SetCancelEvent(Callable(self, "RefreshFunction").bind(false))
		self.MessageBuy.Open()

	# uisystemgems.py:291 SelectGemsShop.BuyFunction
	func BuyFunction(arg, slot = -1):
		self.MessageBuy.Close()

		if arg:
			net.SendChatPacket("/w_gaya market %d" % slot)

	# uisystemgems.py:297 SelectGemsShop.RefreshFunction
	func RefreshFunction(arg):
		self.MessageBuy.Close()

		if arg:
			net.SendChatPacket("/w_gaya refresh")
