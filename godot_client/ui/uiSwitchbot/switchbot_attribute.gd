# Port of `client/root/uiswitchbot.py` class `SwitchbotAttribute` (line 284).
extends "res://ui/ui/window.gd"


const VALUE_WIDTH: int = 50

class _ValueEditLine extends "res://ui/ui/edit_line.gd":
	var _on_ime_update_cb = null
	func OnIMEUpdate() -> void:
		super.OnIMEUpdate()
		if self._on_ime_update_cb:
			self._on_ime_update_cb.call()

var selectedSlot: int = -1
var alternative: int = 0
var index: int = -1
var attributeType: int = 0
var attributeValue: int = 0
var searchEvent = null
var attributeUpdateEvent = null
var escapeEvent = null
var attributeMaxValue: int = 0

var typeInput = null
var typeTextLine = null
var searchTypeButton = null
var deleteAttributeButton = null
var valueInput = null
var valueEditLine = null


# uiswitchbot.py:294 SwitchbotAttribute.__init__
func _init() -> void:
	super()
	self.__Initialize()


# uiswitchbot.py:298 SwitchbotAttribute.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiswitchbot.py:301 SwitchbotAttribute.__Initialize
func __Initialize() -> void:
	self.selectedSlot = -1
	self.alternative = 0
	self.index = -1
	self.attributeType = 0
	self.attributeValue = 0
	self.searchEvent = null
	self.attributeMaxValue = 0
	self.typeInput = null
	self.typeTextLine = null
	self.searchTypeButton = null
	self.deleteAttributeButton = null
	self.valueInput = null
	self.valueEditLine = null


# uiswitchbot.py:319 SwitchbotAttribute.Create
func Create(width: int, p_index: int) -> void:
	self.index = p_index
	self.SetSize(width, uiSwitchbot.INPUT_HEIGHT)

	self.typeInput = ui.ThinBoardCircle.new()
	self.typeInput.SetParent(self)
	self.typeInput.SetSize(width - VALUE_WIDTH, uiSwitchbot.INPUT_HEIGHT)
	self.typeInput.SetPosition(0, 0)
	self.typeInput.Show()

	self.typeTextLine = ui.TextLine_.new()
	self.typeTextLine.SetParent(self.typeInput)
	self.typeTextLine.SetText(str(localeInfo.Get("SWITCHBOT_EMPTY_ATTR")))
	self.typeTextLine.SetVerticalAlignCenter()
	self.typeTextLine.SetWindowVerticalAlignCenter()
	self.typeTextLine.SetHorizontalAlignCenter()
	self.typeTextLine.SetWindowHorizontalAlignCenter()
	self.typeTextLine.SetPosition(-20, -1)
	self.typeTextLine.Show()

	self.searchTypeButton = ui.Button_.new()
	self.searchTypeButton.SetParent(self.typeInput)
	self.searchTypeButton.SetUpVisual("d:/ymir work/ui/switchbot/search_attr_01.sub")
	self.searchTypeButton.SetOverVisual("d:/ymir work/ui/switchbot/search_attr_02.sub")
	self.searchTypeButton.SetDownVisual("d:/ymir work/ui/switchbot/search_attr_03.sub")
	self.searchTypeButton.SetDisableVisual("d:/ymir work/ui/switchbot/search_attr_03.sub")
	self.searchTypeButton.SetWindowHorizontalAlignRight()
	self.searchTypeButton.SetWindowVerticalAlignCenter()
	self.searchTypeButton.SetPosition(24 * 2 + 2, 1)
	self.searchTypeButton.SetEvent(self.__OnClickSearchButton)
	self.searchTypeButton.Show()

	self.deleteAttributeButton = ui.Button_.new()
	self.deleteAttributeButton.SetParent(self.typeInput)
	self.deleteAttributeButton.SetUpVisual("d:/ymir work/ui/switchbot/delete_attr_01.sub")
	self.deleteAttributeButton.SetOverVisual("d:/ymir work/ui/switchbot/delete_attr_02.sub")
	self.deleteAttributeButton.SetDownVisual("d:/ymir work/ui/switchbot/delete_attr_03.sub")
	self.deleteAttributeButton.SetDisableVisual("d:/ymir work/ui/switchbot/delete_attr_03.sub")
	self.deleteAttributeButton.SetWindowHorizontalAlignRight()
	self.deleteAttributeButton.SetWindowVerticalAlignCenter()
	self.deleteAttributeButton.SetPosition(24 + 2, 1)
	self.deleteAttributeButton.SetToolTipText(str(localeInfo.Get("SWITCHBOT_CLEAR_ATTR")))
	self.deleteAttributeButton.SetEvent(self.__OnClickClearButton)
	self.deleteAttributeButton.Show()

	self.valueInput = ui.ThinBoardCircle.new()
	self.valueInput.SetParent(self)
	self.valueInput.SetSize(VALUE_WIDTH, uiSwitchbot.INPUT_HEIGHT)
	self.valueInput.SetPosition(width - VALUE_WIDTH, 0)
	self.valueInput.Show()

	self.valueEditLine = _ValueEditLine.new()
	self.valueEditLine.SetParent(self.valueInput)
	self.valueEditLine.SetSize(VALUE_WIDTH, 18)
	self.valueEditLine.SetMax(4)
	self.valueEditLine.SetNumberMode()
	self.valueEditLine.SetText("0")
	self.valueEditLine.SetPosition(10, 7)
	self.valueEditLine.Show()
	self.valueEditLine._on_ime_update_cb = self.__OnEditLineIMEUpdate
	self.valueEditLine.SetEscapeEvent(self.__OnEscapeEvent)


# uiswitchbot.py:381 SwitchbotAttribute.Destroy
func Destroy() -> void:
	self.__Initialize()


# uiswitchbot.py:384 SwitchbotAttribute.Hide
func Hide() -> void:
	super.Hide()
	if self.valueEditLine:
		self.valueEditLine.KillFocus()


# uiswitchbot.py:390 SwitchbotAttribute.RefreshAttributeRow
func RefreshAttributeRow(slot_num: int, p_alternative: int, p_index: int) -> void:
	self.selectedSlot = slot_num
	self.alternative = p_alternative
	self.index = p_index

	if switchbot.IsActive(slot_num):
		self.searchTypeButton.Disable()
		self.deleteAttributeButton.Disable()
		self.valueEditLine.Hide()
	else:
		self.searchTypeButton.Enable()
		self.deleteAttributeButton.Enable()
		self.valueEditLine.Show()

	var attr = switchbot.GetAttribute(slot_num, p_alternative, p_index)
	var attrType: int = int(attr[0])
	var attrVal = attr[1]
	if not attrType:
		self.SetAttribute(str(localeInfo.Get("SWITCHBOT_EMPTY_ATTR")), 0)
		return

	var affectString = uiSwitchbot.GetAffectString(attrType, attrVal)
	if not affectString:
		return

	self.SetAttribute(str(affectString), attrVal)


# uiswitchbot.py:415 SwitchbotAttribute.__OnEditLineIMEUpdate
func __OnEditLineIMEUpdate() -> void:
	var text: String = str(self.valueEditLine.GetText())
	if text.length() > 0 and text.is_valid_int():
		var attr = switchbot.GetAttribute(self.selectedSlot, self.alternative, self.index)
		var curType: int = int(attr[0])
		var curValue: int = int(attr[1])

		var maxValue: int = 0
		var addonTypes: Dictionary = uiSwitchbot.GetAddonTypes()
		if not addonTypes.has(curType):
			maxValue = int(switchbot.GetAttributeMaxValue(self.selectedSlot, curType))

		var value: int = int(text)
		if value == curValue:
			return
		if maxValue != 0 and value > maxValue:
			value = maxValue
			self.valueEditLine.SetText(str(value))

		switchbot.SetAttribute(self.selectedSlot, self.alternative, self.index, curType, value)
		var affectStr = uiSwitchbot.GetAffectString(curType, value)
		if affectStr != null:
			self.typeTextLine.SetText(str(affectStr))
		self.__OnAttributeUpdate()


# uiswitchbot.py:439 SwitchbotAttribute.SetSearchEvent
func SetSearchEvent(event: Callable) -> void:
	self.searchEvent = event


# uiswitchbot.py:442 SwitchbotAttribute.__OnClickSearchButton
func __OnClickSearchButton() -> void:
	if self.searchEvent:
		self.searchEvent.call(self.index)


# uiswitchbot.py:446 SwitchbotAttribute.SetAttributeUpdateEvent
func SetAttributeUpdateEvent(event: Callable) -> void:
	self.attributeUpdateEvent = event


# uiswitchbot.py:449 SwitchbotAttribute.__OnAttributeUpdate
func __OnAttributeUpdate() -> void:
	if self.attributeUpdateEvent:
		self.attributeUpdateEvent.call(self.index)


# uiswitchbot.py:453 SwitchbotAttribute.SetEscapeEvent
func SetEscapeEvent(event: Callable) -> void:
	self.escapeEvent = event


# uiswitchbot.py:456 SwitchbotAttribute.__OnEscapeEvent
func __OnEscapeEvent() -> void:
	if self.escapeEvent:
		self.escapeEvent.call()


# uiswitchbot.py:460 SwitchbotAttribute.__OnClickClearButton
func __OnClickClearButton() -> void:
	self.SetAttribute(str(localeInfo.Get("SWITCHBOT_EMPTY_ATTR")), 0)
	switchbot.SetAttribute(self.selectedSlot, self.alternative, self.index, 0, 0)
	self.__OnAttributeUpdate()


# uiswitchbot.py:465 SwitchbotAttribute.SetAttribute
func SetAttribute(applyname: String, maxValue) -> void:
	self.typeTextLine.SetText(applyname)
	self.valueEditLine.SetText(str(maxValue))


# uiswitchbot.py:469 SwitchbotAttribute.GetIndex
func GetIndex() -> int:
	return self.index
