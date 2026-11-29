# Port of `client/root/uiselectitem.py` class `SelectItemWindow` (line 7).
extends "res://ui/ui/script_window.gd"


var tooltipItem = null
var inventorySlotPosDict: Dictionary = {}
var board = null
var titleBar = null
var itemSlot = null
var btnExit = null

# uiselectitem.py:9 SelectItemWindow.__init__
func _init():
	super._init()
	self.tooltipItem = null
	self.inventorySlotPosDict = {}
	self.LoadWindow()

# uiselectitem.py:17 SelectItemWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uiselectitem.py:20 SelectItemWindow.LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/selectitemwindow.py")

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

# uiselectitem.py:45 SelectItemWindow.Open
func Open():
	self.RefreshSlot()
	self.Show()

# uiselectitem.py:49 SelectItemWindow.Close
func Close():
	wndMgr.OnceIgnoreMouseLeftButtonUpEvent()
	net.SendSelectItemPacket(0)
	self.Hide()

# uiselectitem.py:54 SelectItemWindow.SetItemToolTip
func SetItemToolTip(tooltip):
	self.tooltipItem = tooltip

# uiselectitem.py:57 SelectItemWindow.SelectItemSlot
func SelectItemSlot(slotPos):
	wndMgr.OnceIgnoreMouseLeftButtonUpEvent()
	var inventorySlotPos = self.inventorySlotPosDict[slotPos]
	net.SendSelectItemPacket(inventorySlotPos)
	self.Hide()

# uiselectitem.py:63 SelectItemWindow.SetTableSize
func SetTableSize(size: int):
	var SLOT_X_COUNT: int = 5
	self.itemSlot.ArrangeSlot(0, SLOT_X_COUNT, size, 32, 32, 0, 0)
	self.itemSlot.RefreshSlot()
	self.itemSlot.SetSlotBaseImage("d:/ymir work/ui/public/Slot_Base.sub", 1.0, 1.0, 1.0, 1.0)

	self.board.SetSize(self.board.GetWidth(), 76 + 32 * size)
	self.SetSize(self.board.GetWidth(), 76 + 32 * size)
	self.UpdateRect()

# uiselectitem.py:74 SelectItemWindow.RefreshSlot
func RefreshSlot():
	var slotPos: int = 0
	self.inventorySlotPosDict = {}

	var totalSlots: int = int(player.INVENTORY_PAGE_SIZE) * int(player.INVENTORY_PAGE_COUNT)
	for i in range(totalSlots):
		var slotNumber: int = i
		var itemVNum: int = int(player.GetItemIndex(slotNumber))
		if 0 == itemVNum:
			continue
		if not item.IsMetin(itemVNum):
			continue
		var itemGrade: int = int(player.GetItemGrade(slotNumber))
		if itemGrade > 2:
			continue

		self.inventorySlotPosDict[slotPos] = i
		slotPos += 1
		if slotPos > 54:
			break

	var itemCount: int = self.inventorySlotPosDict.size()
	if itemCount < 15:
		self.SetTableSize(3)
	else:
		var lineCount: int = 3
		lineCount += int(UiUtil.div(itemCount - 15, 5))
		if itemCount % 5 != 0:
			lineCount += 1
		self.SetTableSize(lineCount)

	for selectWndPos in self.inventorySlotPosDict:
		var inventoryPos = self.inventorySlotPosDict[selectWndPos]
		var itemVNum = player.GetItemIndex(inventoryPos)
		var count: int = int(player.GetItemCount(inventoryPos))
		if count <= 1:
			count = 0
		self.itemSlot.SetItemSlot(selectWndPos, itemVNum, count)

	self.itemSlot.RefreshSlot()

# uiselectitem.py:126 SelectItemWindow.OverOutItem
func OverOutItem():
	if null != self.tooltipItem:
		self.tooltipItem.HideToolTip()

# uiselectitem.py:130 SelectItemWindow.OverInItem
func OverInItem(slotIndex):
	if null != self.tooltipItem:
		var inventorySlotPos = self.inventorySlotPosDict[slotIndex]
		self.tooltipItem.SetInventoryItem(inventorySlotPos)
