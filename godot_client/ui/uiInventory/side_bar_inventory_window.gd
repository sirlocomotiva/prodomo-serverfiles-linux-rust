# Port of `client/root/uiinventory.py` class `SideBarInventoryWindow` (line 492).
extends "res://ui/ui/script_window.gd"

var isLoaded: int = 0
var wndInventory = null
var interface = null
var wndSpecialInventory = null

# uiinventory.py:493 SideBarInventoryWindow.__init__
func _init(p_wndInventory):
	super._init()
	if not p_wndInventory:
		push_error("wndInventory parameter must be set to SideBarInventoryWindow")
		return
	self.isLoaded = 0
	self.wndInventory = p_wndInventory
	self.interface = null
	self.__LoadWindow()

# uiinventory.py:507 SideBarInventoryWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uiinventory.py:510 SideBarInventoryWindow.Show
func Show():
	self.__LoadWindow()
	self.AdjustPosition()
	super.Show()

# uiinventory.py:515 SideBarInventoryWindow.Close
func Close():
	self.Hide()

# uiinventory.py:518 SideBarInventoryWindow.bind_interface
func bind_interface(p_interface):
	self.interface = p_interface

# uiinventory.py:521 SideBarInventoryWindow.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIscript/inventory_sidebar.py")
	self.wndSpecialInventory = self.GetChild2("SpecialInventory")

	self.AdjustPosition()
	if self.wndSpecialInventory:
		self.wndSpecialInventory.SetEvent(Callable(self, "ClickSpecialInventoryButton"))

# uiinventory.py:542 SideBarInventoryWindow.GetBasePosition
func GetBasePosition() -> Array:
	var pos = self.wndInventory.GetGlobalPosition()
	return [pos[0], pos[1]]

# uiinventory.py:546 SideBarInventoryWindow.AdjustPosition
func AdjustPosition():
	var basePos = self.GetBasePosition()
	self.SetPosition(basePos[0] - 40, basePos[1] + 3)

# uiinventory.py:550 SideBarInventoryWindow.ClickSpecialInventoryButton
func ClickSpecialInventoryButton():
	if self.interface:
		self.interface.ToggleCustomInventoryWindow()
