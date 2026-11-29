# Port of `client/root/uisash.py` class `AbsorbWindow` (line 165).
extends "res://ui/ui/script_window.gd"


var isLoaded: int = 0
var PositionOut: int = 0
var PositionStartX = 0
var PositionStartY = 0
var titleBar = null
var btnAccept = null
var btnCancel = null
var sashSlot = null
var tooltipItem = null


# uisash.py:166 AbsorbWindow.__init__
func _init() -> void:
	super()
	self.isLoaded = 0
	self.PositionOut = 0
	self.PositionStartX = 0
	self.PositionStartY = 0


# uisash.py:173 AbsorbWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uisash.py:176 AbsorbWindow.Destroy
func Destroy() -> void:
	self.ClearDictionary()
	self.titleBar = null
	self.btnAccept = null
	self.btnCancel = null
	self.sashSlot = null
	self.PositionOut = 0
	self.PositionStartX = 0
	self.PositionStartY = 0


# uisash.py:186 AbsorbWindow.LoadWindow
func LoadWindow() -> void:
	if self.isLoaded:
		return

	self.isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "uiscript/sash_absorbwindow.py")
	self.SetCenterPosition()

	self.titleBar = self.GetChild("TitleBar")
	self.btnAccept = self.GetChild("AcceptButton")
	self.btnCancel = self.GetChild("CancelButton")
	self.sashSlot = self.GetChild("SashSlot")

	self.sashSlot.SetSelectEmptySlotEvent(self.OnSelectEmptySlot)
	self.sashSlot.SetUnselectItemSlotEvent(self.OnSelectItemSlot)
	self.sashSlot.SetUseSlotEvent(self.OnSelectItemSlot)
	self.sashSlot.SetOverInItemEvent(self.OnOverInItem)
	self.sashSlot.SetOverOutItemEvent(self.OnOverOutItem)
	self.titleBar.SetCloseEvent(self.OnClose)
	self.btnCancel.SetEvent(self.OnClose)
	self.btnAccept.SetEvent(self.OnAccept)

	self.tooltipItem = null


# uisash.py:221 AbsorbWindow.SetItemToolTip
func SetItemToolTip(itemTooltip) -> void:
	self.tooltipItem = itemTooltip


# uisash.py:224 AbsorbWindow.IsOpened
func IsOpened() -> bool:
	if self.IsShow() and self.isLoaded:
		return true
	return false


# uisash.py:230 AbsorbWindow.Open
func Open() -> void:
	self.PositionOut = 0
	var pos = player.GetMainCharacterPosition()
	self.PositionStartX = pos[0]
	self.PositionStartY = pos[1]
	for i in range(sash.WINDOW_MAX_MATERIALS + 1):
		self.sashSlot.ClearSlot(i)
	self.Show()


# uisash.py:238 AbsorbWindow.Close
func Close() -> void:
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()
	self.Hide()


# uisash.py:244 AbsorbWindow.OnClose
func OnClose() -> void:
	sash.SendCloseRequest()


# uisash.py:247 AbsorbWindow.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.OnClose()
	return true


# uisash.py:251 AbsorbWindow.OnAccept
func OnAccept() -> void:
	sash.SendRefineRequest()


# uisash.py:254 AbsorbWindow.OnUpdate
func OnUpdate() -> void:
	var LIMIT_RANGE = sash.LIMIT_RANGE
	var pos = player.GetMainCharacterPosition()
	if abs(pos[0] - self.PositionStartX) >= LIMIT_RANGE or abs(pos[1] - self.PositionStartY) >= LIMIT_RANGE:
		if not self.PositionOut:
			self.PositionOut += 1
			self.OnClose()


# uisash.py:262 AbsorbWindow.OnSelectEmptySlot
func OnSelectEmptySlot(selectedSlotPos: int) -> void:
	var isAttached = mouseModule.mouseController.isAttached()
	if not isAttached or selectedSlotPos == sash.WINDOW_MAX_MATERIALS:
		return

	var attachedSlotType = mouseModule.mouseController.GetAttachedType()
	var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
	var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
	mouseModule.mouseController.DeattachObject()
	if attachedSlotType == player.SLOT_TYPE_INVENTORY and attachedInvenType == player.INVENTORY:
		sash.Add(attachedInvenType, attachedSlotPos, selectedSlotPos)


# uisash.py:274 AbsorbWindow.OnSelectItemSlot
func OnSelectItemSlot(selectedSlotPos: int) -> void:
	if selectedSlotPos == sash.WINDOW_MAX_MATERIALS:
		return
	mouseModule.mouseController.DeattachObject()
	sash.Remove(selectedSlotPos)


# uisash.py:281 AbsorbWindow.OnOverInItem
func OnOverInItem(selectedSlotPos: int) -> void:
	if self.tooltipItem:
		if selectedSlotPos == sash.WINDOW_MAX_MATERIALS:
			var attached1 = sash.GetAttachedItem(0)
			var attached2 = sash.GetAttachedItem(1)
			if attached1[0] and attached2[0]:
				self.tooltipItem.SetSashResultAbsItem(attached1[1], attached2[1])
		else:
			var attached = sash.GetAttachedItem(selectedSlotPos)
			if attached[0]:
				self.tooltipItem.SetInventoryItem(attached[1])


# uisash.py:293 AbsorbWindow.OnOverOutItem
func OnOverOutItem() -> void:
	if self.tooltipItem:
		self.tooltipItem.HideToolTip()


# uisash.py:297 AbsorbWindow.Refresh
func Refresh(_iAct) -> void:
	self.sashSlot.ClearSlot(sash.WINDOW_MAX_MATERIALS)
	for i in range(sash.WINDOW_MAX_MATERIALS):
		self.sashSlot.ClearSlot(i)
		var attached = sash.GetAttachedItem(i)
		if attached[0]:
			self.sashSlot.SetItemSlot(i, player.GetItemIndex(attached[1]), 0)
			if i == int(sash.WINDOW_MAX_MATERIALS - 1):
				var res = sash.GetResultItem()
				var itemVnum = res[0]
				if not itemVnum:
					break
				self.sashSlot.SetItemSlot(i + 1, itemVnum, 0)
				break
