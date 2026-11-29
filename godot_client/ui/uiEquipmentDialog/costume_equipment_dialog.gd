# Port of `client/root/uiequipmentdialog.py` class `CostumeEquipmentDialog` (line 5).
extends "res://ui/ui/script_window.gd"


var isLoaded: int = 0
var wndEquipment = null
var wndCostumeEquipmentLayer = null
var wndCostumeEquipmentSlot = null
var expandBtn = null
var minBtn = null
var ORIGINAL_WIDTH: int = 0

# uiequipmentdialog.py:6 CostumeEquipmentDialog.__init__
func _init(p_wndEquipment):
	super._init()
	if not p_wndEquipment:
		push_error("wndEquipment parameter must be set to CostumeEquipmentDialog")
		return
	self.isLoaded = 0
	self.wndEquipment = p_wndEquipment
	self.wndCostumeEquipmentLayer = null
	self.wndCostumeEquipmentSlot = null
	self.expandBtn = null
	self.minBtn = null
	self.__LoadWindow()

# uiequipmentdialog.py:24 CostumeEquipmentDialog.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uiequipmentdialog.py:27 CostumeEquipmentDialog.Show
func Show():
	self.__LoadWindow()
	super.Show()
	self.CloseCostumeEquipment()

# uiequipmentdialog.py:33 CostumeEquipmentDialog.Close
func Close():
	self.Hide()

# uiequipmentdialog.py:36 CostumeEquipmentDialog.IsOpenedCostumeEquipment
func IsOpenedCostumeEquipment():
	return self.wndCostumeEquipmentLayer.IsShow()

# uiequipmentdialog.py:39 CostumeEquipmentDialog.OpenCostumeEquipment
func OpenCostumeEquipment():
	self.wndCostumeEquipmentLayer.Show()
	self.expandBtn.Hide()
	self.AdjustPositionAndSize()
	self.RefreshSlot()

# uiequipmentdialog.py:46 CostumeEquipmentDialog.CloseCostumeEquipment
func CloseCostumeEquipment():
	self.wndCostumeEquipmentLayer.Hide()
	self.expandBtn.Show()
	self.AdjustPositionAndSize()

# uiequipmentdialog.py:52 CostumeEquipmentDialog.GetBasePosition
func GetBasePosition():
	var pos = self.wndEquipment.GetGlobalPosition()
	return [pos[0] - 139, pos[1] + 30]

# uiequipmentdialog.py:56 CostumeEquipmentDialog.AdjustPositionAndSize
func AdjustPositionAndSize():
	var basePos = self.GetBasePosition()
	var bx = basePos[0]
	var by = basePos[1]
	if self.IsOpenedCostumeEquipment():
		self.SetPosition(bx, by)
		self.SetSize(self.ORIGINAL_WIDTH, self.GetHeight())
	else:
		self.SetPosition(bx + 129, by)
		self.SetSize(10, self.GetHeight())

# uiequipmentdialog.py:67 CostumeEquipmentDialog.__LoadWindow
func __LoadWindow():
	if self.isLoaded == 1:
		return
	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/CostumeEquipmentDialog.py")

	self.ORIGINAL_WIDTH = int(self.GetWidth())
	var slot = self.GetChild("CostumeEquipmentSlot")
	self.wndCostumeEquipmentLayer = self.GetChild("CostumeEquipmentLayer")
	self.expandBtn = self.GetChild("ExpandButton")
	self.minBtn = self.GetChild("MinimizeButton")

	self.expandBtn.SetEvent(Callable(self, "OpenCostumeEquipment"))
	self.minBtn.SetEvent(Callable(self, "CloseCostumeEquipment"))

	slot.SetOverInItemEvent(Callable(self.wndEquipment, "OverInItem"))
	slot.SetOverOutItemEvent(Callable(self.wndEquipment, "OverOutItem"))
	self.wndCostumeEquipmentSlot = slot

# uiequipmentdialog.py:98 CostumeEquipmentDialog.RefreshSlot
func RefreshSlot():
	var equipmentDict: Dictionary = self.wndEquipment.itemDataDict
	for i in [11, 12, 13, 14, 15, 16, 17, 18, 19, 20]:
		if equipmentDict.has(i):
			self.wndCostumeEquipmentSlot.SetItemSlot(i, equipmentDict[i][0], equipmentDict[i][1])
			if app.ENABLE_CHANGELOOK_SYSTEM:
				var transmutation = equipmentDict[i][2]
				if transmutation:
					self.wndCostumeEquipmentSlot.DisableCoverButton(i)
				else:
					self.wndCostumeEquipmentSlot.EnableCoverButton(i)
