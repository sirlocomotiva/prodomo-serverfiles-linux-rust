# Port of `client/root/uiinventory.py` class `CostumeWindow` (line 44).
extends "res://ui/ui/script_window.gd"


var isLoaded: int = 0
var wndInventory = null
var wndEquip = null

# uiinventory.py:46 CostumeWindow.__init__
func _init(p_wndInventory):
	super._init()
	if not p_wndInventory:
		push_error("wndInventory parameter must be set to CostumeWindow")
		return
	self.isLoaded = 0
	self.wndInventory = p_wndInventory
	self.__LoadWindow()

# uiinventory.py:63 CostumeWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uiinventory.py:66 CostumeWindow.Show
func Show():
	self.__LoadWindow()
	self.RefreshCostumeSlot()
	super.Show()

# uiinventory.py:72 CostumeWindow.Close
func Close():
	self.Hide()

# uiinventory.py:75 CostumeWindow.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/CostumeWindow.py")

	var equip = self.GetChild("CostumeSlot")
	self.GetChild("TitleBar").SetCloseEvent(Callable(self, "Close"))

	equip.SetOverInItemEvent(Callable(self.wndInventory, "OverInItem"))
	equip.SetOverOutItemEvent(Callable(self.wndInventory, "OverOutItem"))
	equip.SetUnselectItemSlotEvent(Callable(self.wndInventory, "UseItemSlot"))
	equip.SetUseSlotEvent(Callable(self.wndInventory, "UseItemSlot"))
	equip.SetSelectEmptySlotEvent(Callable(self.wndInventory, "SelectEmptySlot"))
	equip.SetSelectItemSlotEvent(Callable(self.wndInventory, "SelectItemSlot"))

	self.wndEquip = equip

# uiinventory.py:107 CostumeWindow.RefreshCostumeSlot
func RefreshCostumeSlot():
	if not self.wndEquip:
		return
	for i in range(int(item.COSTUME_SLOT_COUNT)):
		var slotNumber: int = int(item.COSTUME_SLOT_START) + i
		self.wndEquip.SetItemSlot(slotNumber, player.GetItemIndex(slotNumber), 0)
		if app.ENABLE_CHANGELOOK_SYSTEM:
			var itemTransmutedVnum = player.GetItemTransmutation(slotNumber)
			if itemTransmutedVnum:
				self.wndEquip.DisableCoverButton(slotNumber)
			else:
				self.wndEquip.EnableCoverButton(slotNumber)
	self.wndEquip.RefreshSlot()
