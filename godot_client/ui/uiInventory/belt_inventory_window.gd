# Port of `client/root/uiinventory.py` class `BeltInventoryWindow` (line 154).
extends "res://ui/ui/script_window.gd"


var isLoaded: int = 0
var wndInventory = null
var wndBeltInventoryLayer = null
var wndBeltInventorySlot = null
var expandBtn = null
var minBtn = null
var ORIGINAL_WIDTH: int = 0

# uiinventory.py:156 BeltInventoryWindow.__init__
func _init(p_wndInventory):
	super._init()
	if not p_wndInventory:
		push_error("wndInventory parameter must be set to BeltInventoryWindow")
		return
	self.isLoaded = 0
	self.wndInventory = p_wndInventory
	self.wndBeltInventoryLayer = null
	self.wndBeltInventorySlot = null
	self.expandBtn = null
	self.minBtn = null
	self.__LoadWindow()

# uiinventory.py:179 BeltInventoryWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uiinventory.py:182 BeltInventoryWindow.Show
func Show(openBeltSlot: bool = false):
	self.__LoadWindow()
	self.RefreshSlot()
	super.Show()
	if openBeltSlot:
		self.OpenInventory()
	else:
		self.CloseInventory()

# uiinventory.py:193 BeltInventoryWindow.Close
func Close():
	self.Hide()

# uiinventory.py:196 BeltInventoryWindow.IsOpeningInventory
func IsOpeningInventory() -> bool:
	return self.wndBeltInventoryLayer.IsShow() if self.wndBeltInventoryLayer else false

# uiinventory.py:199 BeltInventoryWindow.OpenInventory
func OpenInventory():
	if self.wndBeltInventoryLayer:
		self.wndBeltInventoryLayer.Show()
	if self.expandBtn:
		self.expandBtn.Hide()
	self.AdjustPositionAndSize()

# uiinventory.py:204 BeltInventoryWindow.CloseInventory
func CloseInventory():
	if self.wndBeltInventoryLayer:
		self.wndBeltInventoryLayer.Hide()
	if self.expandBtn:
		self.expandBtn.Show()
	self.AdjustPositionAndSize()

# uiinventory.py:209 BeltInventoryWindow.GetBasePosition
func GetBasePosition() -> Array:
	var pos = self.wndInventory.GetGlobalPosition()
	return [pos[0] - 148, pos[1] + 241]

# uiinventory.py:213 BeltInventoryWindow.AdjustPositionAndSize
func AdjustPositionAndSize():
	var basePos = self.GetBasePosition()
	var bx = basePos[0]
	var by = basePos[1]
	if self.IsOpeningInventory():
		self.SetPosition(bx, by)
		self.SetSize(self.ORIGINAL_WIDTH, self.GetHeight())
	else:
		self.SetPosition(bx + 138, by)
		self.SetSize(10, self.GetHeight())

# uiinventory.py:224 BeltInventoryWindow.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/BeltInventoryWindow.py")

	self.ORIGINAL_WIDTH = int(self.GetWidth())
	var slot = self.GetChild("BeltInventorySlot")
	self.wndBeltInventoryLayer = self.GetChild("BeltInventoryLayer")
	self.expandBtn = self.GetChild("ExpandBtn")
	self.minBtn = self.GetChild("MinimizeBtn")

	self.expandBtn.SetEvent(Callable(self, "OpenInventory"))
	self.minBtn.SetEvent(Callable(self, "CloseInventory"))

	for i in range(int(item.BELT_INVENTORY_SLOT_COUNT)):
		var slotNumber: int = int(item.BELT_INVENTORY_SLOT_START) + i
		slot.SetCoverButton(slotNumber,
			"d:/ymir work/ui/game/quest/slot_button_01.sub",
			"d:/ymir work/ui/game/quest/slot_button_01.sub",
			"d:/ymir work/ui/game/quest/slot_button_01.sub",
			"d:/ymir work/ui/game/belt_inventory/slot_disabled.tga", false, false)

	slot.SetOverInItemEvent(Callable(self.wndInventory, "OverInItem"))
	slot.SetOverOutItemEvent(Callable(self.wndInventory, "OverOutItem"))
	slot.SetUnselectItemSlotEvent(Callable(self.wndInventory, "UseItemSlot"))
	slot.SetUseSlotEvent(Callable(self.wndInventory, "UseItemSlot"))
	slot.SetSelectEmptySlotEvent(Callable(self.wndInventory, "SelectEmptySlot"))
	slot.SetSelectItemSlotEvent(Callable(self.wndInventory, "SelectItemSlot"))

	self.wndBeltInventorySlot = slot

# uiinventory.py:268 BeltInventoryWindow.RefreshSlot
func RefreshSlot():
	if not self.wndBeltInventorySlot:
		return
	for i in range(int(item.BELT_INVENTORY_SLOT_COUNT)):
		var slotNumber: int = int(item.BELT_INVENTORY_SLOT_START) + i
		var itemVNum: int = int(player.GetItemIndex(slotNumber))
		var itemCount: int = int(player.GetItemCount(slotNumber))
		if itemCount <= 1:
			itemCount = 0
		self.wndBeltInventorySlot.SetItemSlot(slotNumber, itemVNum, itemCount)
		if player.IsAvailableBeltInventoryCell(slotNumber):
			self.wndBeltInventorySlot.EnableCoverButton(slotNumber)
		else:
			self.wndBeltInventorySlot.DisableCoverButton(slotNumber)
	self.wndBeltInventorySlot.RefreshSlot()
