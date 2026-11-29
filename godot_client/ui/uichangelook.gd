class_name uichangelook
## Port of `client/root/uichangelook.py` (godot_client/PORTING.md).

const ChangeLookWindow = Window_


# uichangelook.py:9 Window (`Window` is a Godot class)
class Window_ extends "res://ui/ui/script_window.gd":
	var isLoaded: int = 0
	var PositionOut: int = 0
	var PositionStartX = 0
	var PositionStartY = 0
	var dialog = null
	var titleBar = null
	var titleName = null
	var accept = null
	var cancel = null
	var slot = null
	var cost = null
	var tooltipItem = null

	# uichangelook.py:10 Window.NumberToMoneyString
	func NumberToMoneyString(number) -> String:
		var s: String = str(number)
		var out: String = ""
		var count: int = 0
		for i in range(s.length() - 1, -1, -1):
			if count > 0 and count % 3 == 0:
				out = "," + out
			out = s[i] + out
			count += 1
		return out

	# uichangelook.py:16 Window.__init__
	func _init() -> void:
		super()
		self.isLoaded = 0
		self.PositionOut = 0
		self.PositionStartX = 0
		self.PositionStartY = 0
		self.dialog = null

	# uichangelook.py:24 Window.__del__
	func _notification(what: int) -> void:
		if what == NOTIFICATION_PREDELETE:
			pass

	# uichangelook.py:27 Window.Destroy
	func Destroy() -> void:
		self.ClearDictionary()
		self.titleBar = null
		self.titleName = null
		self.accept = null
		self.cancel = null
		self.slot = null
		self.cost = null
		self.PositionOut = 0
		self.PositionStartX = 0
		self.PositionStartY = 0
		self.dialog = null

	# uichangelook.py:40 Window.LoadWindow
	func LoadWindow() -> void:
		if self.isLoaded:
			return

		self.isLoaded = 1

		var pyScrLoader = ui.UILayoutLoader.new()
		pyScrLoader.LoadScriptFile(self, "uiscript/changelookwindow.py")
		self.SetCenterPosition()

		self.titleBar = self.GetChild("TitleBar")
		self.titleName = self.GetChild("TitleName")
		self.accept = self.GetChild("AcceptButton")
		self.cancel = self.GetChild("CancelButton")
		self.cost = self.GetChild("Cost")
		self.slot = self.GetChild("ChangeLookSlot")

		self.titleBar.SetCloseEvent(self.OnClose)
		self.titleName.SetText(str(localeInfo.Get("CHANGE_LOOK_TITLE")))
		self.cancel.SetEvent(self.OnClose)
		self.accept.SetEvent(self.OnPressAccept)
		self.cost.SetText(str(localeInfo.Get("CHANGE_LOOK_COST")) % self.NumberToMoneyString(changelook.GetCost()))
		self.slot.SetSelectEmptySlotEvent(self.OnSelectEmptySlot)
		self.slot.SetUnselectItemSlotEvent(self.OnSelectItemSlot)
		self.slot.SetUseSlotEvent(self.OnSelectItemSlot)
		self.slot.SetOverInItemEvent(self.OnOverInItem)
		self.slot.SetOverOutItemEvent(self.OnOverOutItem)
		self.tooltipItem = null

	# uichangelook.py:78 Window.SetItemToolTip
	func SetItemToolTip(itemTooltip) -> void:
		self.tooltipItem = itemTooltip

	# uichangelook.py:81 Window.IsOpened
	func IsOpened() -> bool:
		if self.IsShow() and self.isLoaded:
			return true
		return false

	# uichangelook.py:87 Window.Open
	func Open() -> void:
		self.PositionOut = 0
		var pos = player.GetMainCharacterPosition()
		self.PositionStartX = pos[0]
		self.PositionStartY = pos[1]
		self.cost.SetText(str(localeInfo.Get("CHANGE_LOOK_COST")) % self.NumberToMoneyString(changelook.GetCost()))
		for i in range(changelook.WINDOW_MAX_MATERIALS):
			self.slot.ClearSlot(i)
		self.Show()

	# uichangelook.py:96 Window.Close
	func Close() -> void:
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()
		self.OnCancelAccept()
		self.Hide()

	# uichangelook.py:103 Window.OnClose
	func OnClose() -> void:
		changelook.SendCloseRequest()

	# uichangelook.py:106 Window.OnPressEscapeKey
	func OnPressEscapeKey() -> bool:
		self.OnClose()
		return true

	# uichangelook.py:110 Window.OnPressAccept
	func OnPressAccept() -> void:
		var attached = changelook.GetAttachedItem(1)
		var isHere = attached[0]
		if not isHere:
			return

		var dlg = uiCommon.QuestionDialog.new()
		dlg.SetText(str(localeInfo.Get("CHANGE_LOOK_CHANGE_ITEM")))
		dlg.SetAcceptEvent(self.OnAccept)
		dlg.SetCancelEvent(self.OnCancelAccept)
		dlg.Open()
		self.dialog = dlg

	# uichangelook.py:122 Window.OnAccept
	func OnAccept() -> void:
		changelook.SendRefineRequest()
		self.OnCancelAccept()

	# uichangelook.py:126 Window.OnCancelAccept
	func OnCancelAccept() -> bool:
		if self.dialog:
			self.dialog.Close()
		self.dialog = null
		return true

	# uichangelook.py:133 Window.OnUpdate
	func OnUpdate() -> void:
		var LIMIT_RANGE = changelook.LIMIT_RANGE
		var pos = player.GetMainCharacterPosition()
		var x = pos[0]
		var y = pos[1]
		if abs(x - self.PositionStartX) >= LIMIT_RANGE or abs(y - self.PositionStartY) >= LIMIT_RANGE:
			if not self.PositionOut:
				self.PositionOut += 1
				self.OnClose()

	# uichangelook.py:141 Window.OnSelectEmptySlot
	func OnSelectEmptySlot(selectedSlotPos: int) -> void:
		var isAttached = mouseModule.mouseController.isAttached()
		if not isAttached:
			return

		var attachedSlotType = mouseModule.mouseController.GetAttachedType()
		var attachedSlotPos = mouseModule.mouseController.GetAttachedSlotNumber()
		var attachedInvenType = player.SlotTypeToInvenType(attachedSlotType)
		mouseModule.mouseController.DeattachObject()
		if attachedSlotType == player.SLOT_TYPE_INVENTORY and attachedInvenType == player.INVENTORY:
			changelook.Add(attachedInvenType, attachedSlotPos, selectedSlotPos)

	# uichangelook.py:153 Window.OnSelectItemSlot
	func OnSelectItemSlot(selectedSlotPos: int) -> void:
		mouseModule.mouseController.DeattachObject()
		changelook.Remove(selectedSlotPos)

	# uichangelook.py:157 Window.OnOverInItem
	func OnOverInItem(selectedSlotPos: int) -> void:
		if self.tooltipItem:
			var attached = changelook.GetAttachedItem(selectedSlotPos)
			var isHere = attached[0]
			var iCell = attached[1]
			if isHere:
				self.tooltipItem.SetInventoryItem(iCell)

	# uichangelook.py:163 Window.OnOverOutItem
	func OnOverOutItem() -> void:
		if self.tooltipItem:
			self.tooltipItem.HideToolTip()

	# uichangelook.py:167 Window.Refresh
	func Refresh() -> void:
		for i in range(changelook.WINDOW_MAX_MATERIALS):
			self.slot.ClearSlot(i)
			var attached = changelook.GetAttachedItem(i)
			var isHere = attached[0]
			var iCell = attached[1]
			if isHere:
				self.slot.SetItemSlot(i, player.GetItemIndex(iCell), 1)
