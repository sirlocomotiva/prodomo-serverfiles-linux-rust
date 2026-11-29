# Port of `client/root/uiswitchbot.py` class `SwitchbotWindow` (line 472).
extends "res://ui/ui/board_with_title_bar.gd"


var selectedSlot: int = 0
var alternative: int = 0
var alternativeButtons: Dictionary = {}
var itemTabs: Dictionary = {}
var attrDict: Dictionary = {}
var attributeSearchWindow = null
var attrSearchIdx: int = -1
var configurationSaveWindow = null

var topPanel = null
var mainPanel = null
var alternativePanel = null
var alternativeTextLine = null
var botPanel = null
var saveButton = null
var startButton = null
var stopButton = null


# uiswitchbot.py:473 SwitchbotWindow.__init__
func _init() -> void:
	super()
	self.__Initialize()
	self.__LoadWindow()
	self.__BindEvents()


# uiswitchbot.py:484 SwitchbotWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiswitchbot.py:487 SwitchbotWindow.__Initialize
func __Initialize() -> void:
	self.selectedSlot = 0
	self.alternative = 0
	self.alternativeButtons = {}
	self.itemTabs = {}
	self.attrDict = {}
	self.attributeSearchWindow = null
	self.attrSearchIdx = -1
	self.configurationSaveWindow = null
	self.topPanel = null
	self.mainPanel = null
	self.botPanel = null
	self.startButton = null
	self.stopButton = null


# uiswitchbot.py:507 SwitchbotWindow.__LoadWindow
func __LoadWindow() -> void:
	self.AddFlag("movable")
	self.SetSize(uiSwitchbot.BOARD_WIDTH, uiSwitchbot.BOARD_HEIGHT)
	self.SetTitleName(str(localeInfo.Get("SWITCHBOT_TITLE")))

	self.topPanel = ui.ThinBoardCircle.new()
	self.topPanel.SetParent(self)
	self.topPanel.SetSize(uiSwitchbot.TOP_PANEL_WIDTH, uiSwitchbot.TOP_PANEL_HEIGHT)
	self.topPanel.SetPosition(uiSwitchbot.BORDER_SPACE, uiSwitchbot.BORDER_SPACE_TOP)
	self.topPanel.Show()

	var tabWidth: int = uiSwitchbot.GetItemTabWidth()
	for i in range(int(switchbot.SLOT_COUNT)):
		var itemTab = uiSwitchbot.SwitchbotItemTab.new(i)
		itemTab.SetParent(self.topPanel)
		itemTab.SetPosition((tabWidth + uiSwitchbot.ITEM_TAB_SPACE) * i, 0)
		itemTab.SetOnSelectEvent(self.SelectSlot)
		itemTab.onPlacedItemEvent = self.__OnPlacedItem
		itemTab.Show()
		self.itemTabs[i] = itemTab

	self.mainPanel = ui.ThinBoardCircle.new()
	self.mainPanel.SetParent(self)
	self.mainPanel.SetSize(uiSwitchbot.MAIN_PANEL_WIDTH, uiSwitchbot.MAIN_PANEL_HEIGHT)
	self.mainPanel.SetPosition(uiSwitchbot.BORDER_SPACE, uiSwitchbot.BORDER_SPACE_TOP + uiSwitchbot.TOP_PANEL_HEIGHT)
	self.mainPanel.Show()

	self.alternativePanel = ui.ThinBoardCircle.new()
	self.alternativePanel.SetParent(self.mainPanel)
	self.alternativePanel.SetSize(uiSwitchbot.MAIN_PANEL_WIDTH, uiSwitchbot.INPUT_HEIGHT)
	self.alternativePanel.SetPosition(0, 0)
	self.alternativePanel.Show()

	self.alternativeTextLine = ui.TextLine_.new()
	self.alternativeTextLine.SetParent(self.alternativePanel)
	self.alternativeTextLine.SetPosition(5, -1)
	self.alternativeTextLine.SetVerticalAlignCenter()
	self.alternativeTextLine.SetWindowVerticalAlignCenter()
	self.alternativeTextLine.SetText("Alternativen:")
	self.alternativeTextLine.Show()

	for i in range(int(switchbot.ALTERNATIVE_COUNT)):
		var altIdx: int = i
		var alternativeButton = ui.RadioButton.new()
		alternativeButton.SetParent(self.alternativePanel)
		alternativeButton.SetUpVisual("d:/ymir work/ui/switchbot/btn_small_01.sub")
		alternativeButton.SetOverVisual("d:/ymir work/ui/switchbot/btn_small_02.sub")
		alternativeButton.SetDownVisual("d:/ymir work/ui/switchbot/btn_small_03.sub")
		alternativeButton.SetDisableVisual("d:/ymir work/ui/switchbot/btn_small_03.sub")
		alternativeButton.SetWindowVerticalAlignCenter()
		alternativeButton.SetPosition(80 + alternativeButton.GetWidth() * altIdx, 0)
		alternativeButton.SetText(str(altIdx + 1))
		alternativeButton.SetEvent(func(): self.SelectAlternative(altIdx))
		alternativeButton.Show()
		self.alternativeButtons[altIdx] = alternativeButton

	for i in range(uiSwitchbot.ATTR_SLOT_COUNT):
		var attr = uiSwitchbot.SwitchbotAttribute.new()
		attr.SetParent(self.mainPanel)
		attr.Create(uiSwitchbot.MAIN_PANEL_WIDTH, i)
		attr.SetPosition(0, uiSwitchbot.INPUT_HEIGHT + (uiSwitchbot.INPUT_HEIGHT * i))
		attr.SetSearchEvent(self.__OnSearchAttribute)
		attr.SetAttributeUpdateEvent(self.__OnAttributeUpdate)
		attr.SetEscapeEvent(self.Close)
		attr.Show()
		self.attrDict[i] = attr

	self.botPanel = ui.ThinBoardCircle.new()
	self.botPanel.SetParent(self)
	self.botPanel.SetSize(uiSwitchbot.BOT_PANEL_WIDTH, uiSwitchbot.BOT_PANEL_HEIGHT)
	self.botPanel.SetPosition(uiSwitchbot.BORDER_SPACE, uiSwitchbot.BORDER_SPACE_TOP + uiSwitchbot.TOP_PANEL_HEIGHT + uiSwitchbot.MAIN_PANEL_HEIGHT)
	self.botPanel.Show()

	self.saveButton = ui.Button_.new()
	self.saveButton.SetParent(self.botPanel)
	self.saveButton.SetUpVisual("d:/ymir work/ui/switchbot/save_attr_01.sub")
	self.saveButton.SetOverVisual("d:/ymir work/ui/switchbot/save_attr_02.sub")
	self.saveButton.SetDownVisual("d:/ymir work/ui/switchbot/save_attr_03.sub")
	self.saveButton.SetDisableVisual("d:/ymir work/ui/switchbot/save_attr_03.sub")
	self.saveButton.SetWindowVerticalAlignCenter()
	self.saveButton.SetPosition(uiSwitchbot.BORDER_SPACE, 0)
	self.saveButton.SetToolTipText(str(localeInfo.Get("SWITCHBOT_SAVE_BUTTON")))
	self.saveButton.Show()

	self.startButton = ui.RadioButton.new()
	self.startButton.SetParent(self.botPanel)
	self.startButton.SetUpVisual("d:/ymir work/ui/switchbot/btn_big_01.sub")
	self.startButton.SetOverVisual("d:/ymir work/ui/switchbot/btn_big_02.sub")
	self.startButton.SetDownVisual("d:/ymir work/ui/switchbot/btn_big_03.sub")
	self.startButton.SetDisableVisual("d:/ymir work/ui/switchbot/btn_big_03.sub")
	self.startButton.SetWindowVerticalAlignCenter()
	self.startButton.SetWindowHorizontalAlignCenter()
	self.startButton.SetPosition(-int(self.startButton.GetWidth() / 2), 0)
	self.startButton.SetText(str(localeInfo.Get("SWITCHBOT_START")))
	self.startButton.Show()

	self.stopButton = ui.RadioButton.new()
	self.stopButton.SetParent(self.botPanel)
	self.stopButton.SetUpVisual("d:/ymir work/ui/switchbot/btn_big_01.sub")
	self.stopButton.SetOverVisual("d:/ymir work/ui/switchbot/btn_big_02.sub")
	self.stopButton.SetDownVisual("d:/ymir work/ui/switchbot/btn_big_03.sub")
	self.stopButton.SetDisableVisual("d:/ymir work/ui/switchbot/btn_big_03.sub")
	self.stopButton.SetWindowVerticalAlignCenter()
	self.stopButton.SetWindowHorizontalAlignCenter()
	self.stopButton.SetPosition(int(self.stopButton.GetWidth() / 2) + 20, 0)
	self.stopButton.SetText(str(localeInfo.Get("SWITCHBOT_STOP")))
	self.stopButton.Show()

	self.SelectSlot(0)


# uiswitchbot.py:618 SwitchbotWindow.__BindEvents
func __BindEvents() -> void:
	self.SetCloseEvent(self.Close)
	self.startButton.SetEvent(func(): self.SetActive(true))
	self.stopButton.SetEvent(func(): self.SetActive(false))
	self.saveButton.SetEvent(self.OpenSaveConfiguration)


# uiswitchbot.py:625 SwitchbotWindow.Destroy
func Destroy() -> void:
	self.__Initialize()


# uiswitchbot.py:628 SwitchbotWindow.Open
func Open() -> void:
	self.Show()
	self.SetTop()
	self.SetCenterPosition()
	self.RefreshSwitchbotWindow()


# uiswitchbot.py:634 SwitchbotWindow.Close
func Close() -> bool:
	if self.attributeSearchWindow:
		self.attributeSearchWindow.Close()
	if self.configurationSaveWindow:
		self.configurationSaveWindow.Close()
	self.Hide()
	return true


# uiswitchbot.py:644 SwitchbotWindow.__OnPlacedItem
func __OnPlacedItem(slot_num: int) -> void:
	self.SelectSlot(slot_num)


# uiswitchbot.py:647 SwitchbotWindow.SelectSlot
func SelectSlot(p_selectedSlot: int) -> void:
	if self.itemTabs.has(self.selectedSlot):
		self.itemTabs[self.selectedSlot].SetUp()
	self.selectedSlot = p_selectedSlot
	if self.itemTabs.has(self.selectedSlot):
		self.itemTabs[self.selectedSlot].Down()
	self.SelectAlternative(0)


# uiswitchbot.py:654 SwitchbotWindow.GetSelectedSlot
func GetSelectedSlot() -> int:
	return self.selectedSlot


# uiswitchbot.py:657 SwitchbotWindow.SelectAlternative
func SelectAlternative(p_alternative: int) -> void:
	if self.alternativeButtons.has(self.alternative):
		self.alternativeButtons[self.alternative].SetUp()
	self.alternative = p_alternative
	if self.alternativeButtons.has(self.alternative):
		self.alternativeButtons[self.alternative].Down()
	self.RefreshSwitchbotWindow()


# uiswitchbot.py:664 SwitchbotWindow.SetActive
func SetActive(active: bool) -> void:
	if self.selectedSlot >= switchbot.SLOT_COUNT:
		return
	if active and self.IsActiveSlot():
		return
	if not active and not self.IsActiveSlot():
		return
	if active:
		switchbot.Start(self.selectedSlot)
	else:
		switchbot.Stop(self.selectedSlot)


# uiswitchbot.py:679 SwitchbotWindow.OpenSaveConfiguration
func OpenSaveConfiguration() -> void:
	if not self.configurationSaveWindow:
		self.configurationSaveWindow = uiSwitchbot.ConfigurationWindow.new(self)
	if self.configurationSaveWindow.IsShow():
		self.configurationSaveWindow.Close()
	else:
		self.configurationSaveWindow.Open()


# uiswitchbot.py:688 SwitchbotWindow.SetItemToolTip
func SetItemToolTip(tooltipItem) -> void:
	for i in range(int(switchbot.SLOT_COUNT)):
		if self.itemTabs.has(i):
			self.itemTabs[i].SetItemToolTip(tooltipItem)


# uiswitchbot.py:692 SwitchbotWindow.__AnyAttributeConfigured
func __AnyAttributeConfigured() -> bool:
	for i in range(int(switchbot.ALTERNATIVE_COUNT)):
		for j in range(uiSwitchbot.ATTR_SLOT_COUNT):
			var attr = switchbot.GetAttribute(self.selectedSlot, i, j)
			if attr[0] and attr[1]:
				return true
	return false


# uiswitchbot.py:701 SwitchbotWindow.RefreshSwitchbotWindow
func RefreshSwitchbotWindow() -> void:
	self.__RefreshItemSlots()
	self.__RefreshAlternatives()
	self.__RefreshAttributeRows()
	self.__RefreshButtons()


# uiswitchbot.py:707 SwitchbotWindow.RefreshSwitchbotItem
func RefreshSwitchbotItem(slot: int) -> void:
	var itemTab = self.itemTabs.get(slot, null)
	if not itemTab:
		return
	itemTab.RefreshItemSlot()


# uiswitchbot.py:714 SwitchbotWindow.__RefreshItemSlots
func __RefreshItemSlots() -> void:
	for i in range(int(switchbot.SLOT_COUNT)):
		var itemTab = self.itemTabs.get(i, null)
		if itemTab:
			itemTab.RefreshItemSlot()


# uiswitchbot.py:722 SwitchbotWindow.__RefreshAlternatives
func __RefreshAlternatives() -> void:
	if self.IsEmptySlot():
		self.alternativePanel.Hide()
	else:
		self.alternativePanel.Show()


# uiswitchbot.py:728 SwitchbotWindow.__RefreshAttributeRows
func __RefreshAttributeRows() -> void:
	for i in range(uiSwitchbot.ATTR_SLOT_COUNT):
		var row = self.attrDict.get(i, null)
		if not row:
			continue
		var attr = player.GetItemAttribute(player.SWITCHBOT, self.selectedSlot, i)
		if attr[0] and attr[1]:
			row.Show()
		else:
			row.Hide()
		row.RefreshAttributeRow(self.selectedSlot, self.alternative, i)


# uiswitchbot.py:742 SwitchbotWindow.__RefreshButtons
func __RefreshButtons() -> void:
	if self.IsEmptySlot() or not self.__AnyAttributeConfigured():
		self.startButton.Disable()
		self.stopButton.Disable()
		return

	self.startButton.Enable()
	self.stopButton.Enable()

	if self.IsActiveSlot():
		self.stopButton.SetUp()
		self.startButton.Down()
	else:
		self.stopButton.Down()
		self.startButton.SetUp()


# uiswitchbot.py:758 SwitchbotWindow.__ClearAttributes
func __ClearAttributes() -> void:
	for index in self.attrDict:
		var row = self.attrDict[index]
		for alt in range(int(switchbot.ALTERNATIVE_COUNT)):
			row.RefreshAttributeRow(self.selectedSlot, alt, index)


# uiswitchbot.py:765 SwitchbotWindow.__OnAttributeUpdate
func __OnAttributeUpdate(_attrIdx: int) -> void:
	self.__RefreshButtons()


# uiswitchbot.py:768 SwitchbotWindow.__OnSearchAttribute
func __OnSearchAttribute(attrIdx: int) -> void:
	if self.attributeSearchWindow:
		self.attributeSearchWindow.Close()
		self.attributeSearchWindow = null

	self.attrSearchIdx = attrIdx

	var wnd = uiSwitchbot.SearchListWindow.new()
	var width: int = 260
	var height: int = 260
	wnd.MakeWindow(width, height)
	wnd.SetTitleName(str(localeInfo.Get("SWITCHBOT_SELECT_ATTR")))
	wnd.SetAcceptArgsType("KEY_VALUE")

	var mpos = wndMgr.GetMousePosition()
	var mouseX: int = int(mpos[0])
	var mouseY: int = int(mpos[1])
	var xPos: int
	if mouseX + int(width / 2) > wndMgr.GetScreenWidth():
		xPos = wndMgr.GetScreenWidth() - width
	elif mouseX - int(width / 2) < 0:
		xPos = 0
	else:
		xPos = mouseX - int(width / 2)

	var yPos: int
	if mouseY + int(height / 2) > wndMgr.GetScreenHeight():
		yPos = wndMgr.GetScreenHeight() - height
	elif mouseY - int(height / 2) < 0:
		yPos = 0
	else:
		yPos = mouseY - int(height / 2)

	wnd.SetPosition(xPos, yPos)

	var addonTypes: Dictionary = uiSwitchbot.GetAddonTypes()
	var firstAttrType = player.GetItemAttribute(player.SWITCHBOT, self.selectedSlot, 0)[0]
	if addonTypes.has(firstAttrType):
		for addonType in addonTypes:
			var maxValue = addonTypes[addonType]
			var affectString = uiSwitchbot.GetAffectString(addonType, maxValue)
			if affectString:
				wnd.AppendItem(addonType, affectString)

	var attributes = switchbot.GetAttributesForSet(self.selectedSlot)
	var selectedAttributes: Array = []
	for attrIndex in range(uiSwitchbot.ATTR_SLOT_COUNT):
		selectedAttributes.append(switchbot.GetAttribute(self.selectedSlot, self.alternative, attrIndex)[0])

	for pair in attributes:
		var attrType = pair[0]
		var attrVal = pair[1]
		if attrType in selectedAttributes:
			continue
		var affectString = uiSwitchbot.GetAffectString(attrType, attrVal)
		if affectString:
			wnd.AppendItem(attrType, affectString)

	wnd.SetAcceptEvent(self.__OnAcceptSearch)
	wnd.SetCancelEvent(self.__OnCancelSearch)
	wnd.SetTop()
	wnd.Open()
	self.attributeSearchWindow = wnd


# uiswitchbot.py:830 SwitchbotWindow.__OnAcceptSearch
func __OnAcceptSearch(key, value) -> void:
	if self.attrSearchIdx < 0 or self.attrSearchIdx >= uiSwitchbot.ATTR_SLOT_COUNT:
		return
	var attrRow = self.attrDict.get(self.attrSearchIdx, null)
	if not attrRow:
		return

	var addonTypes: Dictionary = uiSwitchbot.GetAddonTypes()
	var maxValue = addonTypes.get(key, 0)
	if not maxValue:
		maxValue = switchbot.GetAttributeMaxValue(self.selectedSlot, key)

	attrRow.SetAttribute(str(value), maxValue)
	switchbot.SetAttribute(self.selectedSlot, self.alternative, self.attrSearchIdx, key, maxValue)
	self.__RefreshButtons()


# uiswitchbot.py:847 SwitchbotWindow.SetSavedAttribute
func SetSavedAttribute(slot: int, p_alternative: int, attrIndex: int, attrType: int, attrValue: int) -> void:
	if attrIndex < 0 or attrIndex >= uiSwitchbot.ATTR_SLOT_COUNT:
		return
	if not self.attrDict.has(attrIndex):
		return
	if slot >= switchbot.SLOT_COUNT:
		return
	if switchbot.IsActive(slot):
		return

	var rawAttrs = switchbot.GetAttributesForSet(slot)
	var attributes: Array = []
	for pair in rawAttrs:
		attributes.append(pair[0])

	var addonTypes: Dictionary = uiSwitchbot.GetAddonTypes()
	var firstAttrType = player.GetItemAttribute(player.SWITCHBOT, slot, 0)[0]
	if addonTypes.has(firstAttrType):
		for addon in addonTypes.keys():
			attributes.append(addon)

	if not (attrType in attributes):
		switchbot.SetAttribute(slot, p_alternative, attrIndex, 0, 0)
	else:
		switchbot.SetAttribute(slot, p_alternative, attrIndex, attrType, attrValue)

	self.RefreshSwitchbotWindow()


# uiswitchbot.py:876 SwitchbotWindow.IsEmptySlot
func IsEmptySlot() -> bool:
	var slot = self.itemTabs.get(self.selectedSlot, null)
	if not slot:
		return true
	return slot.IsEmpty()


# uiswitchbot.py:883 SwitchbotWindow.IsActiveSlot
func IsActiveSlot() -> bool:
	var slot = self.itemTabs.get(self.selectedSlot, null)
	if not slot:
		return false
	return slot.IsActive()


# uiswitchbot.py:890 SwitchbotWindow.GetSlotAttributeCount
func GetSlotAttributeCount() -> int:
	var slot = self.itemTabs.get(self.selectedSlot, null)
	if not slot:
		return 0
	return slot.GetAttributeCount()


# uiswitchbot.py:897 SwitchbotWindow.OnMoveWindow
func OnMoveWindow(_x, _y) -> void:
	if self.configurationSaveWindow:
		self.configurationSaveWindow.AdjustPosition()


# uiswitchbot.py:901 SwitchbotWindow.__OnCancelSearch
func __OnCancelSearch() -> void:
	pass


# uiswitchbot.py:904 SwitchbotWindow.OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	self.Close()
	return true
