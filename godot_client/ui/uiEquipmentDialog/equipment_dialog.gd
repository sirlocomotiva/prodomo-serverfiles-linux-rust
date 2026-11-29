# Port of `client/root/uiequipmentdialog.py` class `EquipmentDialog` (line 110).
extends "res://ui/ui/script_window.gd"


const CostumeEquipmentDialog = preload("res://ui/uiEquipmentDialog/costume_equipment_dialog.gd")

var wndCostumeEquipment = null
var vid = null
var eventClose = null
var itemDataDict: Dictionary = {}
var tooltipItem = null
var board = null
var slotWindow = null

# uiequipmentdialog.py:113 EquipmentDialog.__init__
func _init():
	super._init()
	self.__LoadDialog()
	self.vid = null
	self.eventClose = null
	self.itemDataDict = {}
	self.tooltipItem = null

# uiequipmentdialog.py:123 EquipmentDialog.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uiequipmentdialog.py:127 EquipmentDialog.__LoadDialog
func __LoadDialog():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/EquipmentDialog.py")

	self.board = self.GetChild("Board")
	self.slotWindow = self.GetChild("EquipmentSlot")
	self.wndCostumeEquipment = CostumeEquipmentDialog.new(self)

	self.board.SetCloseEvent(Callable(self, "Close"))
	self.slotWindow.SetOverInItemEvent(Callable(self, "OverInItem"))
	self.slotWindow.SetOverOutItemEvent(Callable(self, "OverOutItem"))

# uiequipmentdialog.py:146 EquipmentDialog.Open
func Open(p_vid):
	self.vid = p_vid
	self.itemDataDict = {}

	var charName = chr.GetNameByVID(p_vid)
	self.board.SetTitleName(charName)

	self.SetCenterPosition()
	self.SetTop()
	self.Show()

	if self.wndCostumeEquipment:
		self.wndCostumeEquipment.Show()

# uiequipmentdialog.py:160 EquipmentDialog.Close
func Close():
	self.itemDataDict = {}
	self.tooltipItem = null
	self.Hide()

	if self.eventClose:
		self.eventClose.call(self.vid)

	if self.wndCostumeEquipment:
		self.wndCostumeEquipment.Close()

# uiequipmentdialog.py:171 EquipmentDialog.Destroy
func Destroy():
	self.eventClose = null
	self.Close()
	self.ClearDictionary()
	self.board = null
	self.slotWindow = null
	if self.wndCostumeEquipment:
		self.wndCostumeEquipment.Destroy()
		self.wndCostumeEquipment = null

# uiequipmentdialog.py:184 EquipmentDialog.SetEquipmentDialogItem
func SetEquipmentDialogItem(slotIndex: int, vnum: int, count: int, transmutation: int = 0, elementrefine: int = 0):
	if count <= 1:
		count = 0

	self.slotWindow.SetItemSlot(slotIndex, vnum, count)
	if app.ENABLE_CHANGELOOK_SYSTEM:
		if transmutation:
			self.slotWindow.DisableCoverButton(slotIndex)
		else:
			self.slotWindow.EnableCoverButton(slotIndex)

	var emptySocketList: Array = []
	var emptyAttrList: Array = []
	for i in range(int(player.METIN_SOCKET_MAX_NUM)):
		emptySocketList.append(0)
	for i in range(int(player.ATTRIBUTE_SLOT_MAX_NUM)):
		emptyAttrList.append([0, 0])

	if app.ENABLE_CHANGELOOK_SYSTEM:
		self.itemDataDict[slotIndex] = [vnum, count, transmutation, elementrefine, emptySocketList, emptyAttrList]
	else:
		self.itemDataDict[slotIndex] = [vnum, count, emptySocketList, emptyAttrList]

# uiequipmentdialog.py:207 EquipmentDialog.SetEquipmentDialogSocket
func SetEquipmentDialogSocket(slotIndex: int, socketIndex: int, value: int):
	if not self.itemDataDict.has(slotIndex):
		return
	if socketIndex < 0 or socketIndex >= int(player.METIN_SOCKET_MAX_NUM):
		return
	if app.ENABLE_CHANGELOOK_SYSTEM:
		self.itemDataDict[slotIndex][4][socketIndex] = value
	else:
		self.itemDataDict[slotIndex][2][socketIndex] = value

# uiequipmentdialog.py:218 EquipmentDialog.SetEquipmentDialogAttr
func SetEquipmentDialogAttr(slotIndex: int, attrIndex: int, attrType: int, value: int):
	if not self.itemDataDict.has(slotIndex):
		return
	if attrIndex < 0 or attrIndex >= int(player.ATTRIBUTE_SLOT_MAX_NUM):
		return
	if app.ENABLE_CHANGELOOK_SYSTEM:
		self.itemDataDict[slotIndex][5][attrIndex] = [attrType, value]
	else:
		self.itemDataDict[slotIndex][3][attrIndex] = [attrType, value]

# uiequipmentdialog.py:229 EquipmentDialog.SetItemToolTip
func SetItemToolTip(tooltip):
	self.tooltipItem = tooltip

# uiequipmentdialog.py:232 EquipmentDialog.SetCloseEvent
func SetCloseEvent(ev):
	self.eventClose = ev

# uiequipmentdialog.py:235 EquipmentDialog.OverInItem
func OverInItem(slotIndex: int):
	if null == self.tooltipItem:
		return
	if not self.itemDataDict.has(slotIndex):
		return
	var itemVnum: int = int(self.itemDataDict[slotIndex][0])
	if 0 == itemVnum:
		return

	self.tooltipItem.ClearToolTip()
	var metinSlot
	var attrSlot
	if app.ENABLE_CHANGELOOK_SYSTEM:
		metinSlot = self.itemDataDict[slotIndex][4]
		attrSlot = self.itemDataDict[slotIndex][5]
		var transmutation = self.itemDataDict[slotIndex][2]
		var refineElement = self.itemDataDict[slotIndex][3]
		self.tooltipItem.AddItemData(itemVnum, metinSlot, attrSlot, 0, transmutation, player.INVENTORY, -1, refineElement)
	else:
		metinSlot = self.itemDataDict[slotIndex][2]
		attrSlot = self.itemDataDict[slotIndex][3]
		self.tooltipItem.AddItemData(itemVnum, metinSlot, attrSlot)

	self.tooltipItem.ShowToolTip()

# uiequipmentdialog.py:264 EquipmentDialog.OverOutItem
func OverOutItem():
	if null != self.tooltipItem:
		self.tooltipItem.HideToolTip()

# uiequipmentdialog.py:268 EquipmentDialog.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true

# uiequipmentdialog.py:272 EquipmentDialog.OnMoveWindow
func OnMoveWindow(_x, _y):
	if self.wndCostumeEquipment:
		self.wndCostumeEquipment.AdjustPositionAndSize()
