# Port of `client/root/uiinventorymenu.py` class `InventoryMenuDialog` (line 4).
extends "res://ui/ui/script_window.gd"


var isLoaded: bool = false
var interface = null
var elements: Dictionary = {}

# uiinventorymenu.py:6 InventoryMenuDialog.__init__
func _init():
	super._init()
	self.isLoaded = false
	self.interface = null
	if false == self.isLoaded:
		self._LoadScript()

# uiinventorymenu.py:13 InventoryMenuDialog.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		self.interface = null
		super._notification(what)

# uiinventorymenu.py:17 InventoryMenuDialog.Destroy
func Destroy():
	self.Hide()

# uiinventorymenu.py:20 InventoryMenuDialog.Close
func Close():
	self.Hide()

# uiinventorymenu.py:23 InventoryMenuDialog._LoadScript
func _LoadScript():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/inventorymenu.py")
	self._LoadUi()
	self._LoadEvents()
	self.isLoaded = true

# uiinventorymenu.py:42 InventoryMenuDialog._LoadUi
func _LoadUi():
	self.elements = {
		"board": self.GetChild("board"),
		"buttons": {
			"normal_storage_button": self.GetChild("normal_storage"),
			"itemshop_storage": self.GetChild("itemshop_storage"),
		},
	}

# uiinventorymenu.py:51 InventoryMenuDialog._LoadEvents
func _LoadEvents():
	self.elements["board"].SetCloseEvent(Callable(self, "Close"))
	self.elements["buttons"]["normal_storage_button"].SetEvent(Callable(self, "__OnClickNormalStorageButton"))
	self.elements["buttons"]["itemshop_storage"].SetEvent(Callable(self, "__OnClickItemShopStorageButton"))

# uiinventorymenu.py:56 InventoryMenuDialog.Open
func Open():
	self.SetCenterPosition()
	self.SetTop()
	self.Show()

# uiinventorymenu.py:61 InventoryMenuDialog.__OnClickNormalStorageButton
func __OnClickNormalStorageButton():
	self.Close()
	net.SendChatPacket("/click_safebox")

# uiinventorymenu.py:66 InventoryMenuDialog.__OnClickItemShopStorageButton
func __OnClickItemShopStorageButton():
	self.Close()
	net.SendChatPacket("/click_mall")

# uiinventorymenu.py:71 InventoryMenuDialog.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true

# uiinventorymenu.py:75 InventoryMenuDialog.OnPressExitKey
func OnPressExitKey():
	self.Close()
	return true
