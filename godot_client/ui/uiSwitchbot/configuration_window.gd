# Port of `client/root/uiswitchbot.py` class `ConfigurationWindow` (line 1185).
extends "res://ui/ui/board_with_title_bar.gd"


const BOARD_WIDTH: int = 250
const CONFIG_PATH: String = "user://switchbot_config.json"


# uiswitchbot.py:1188 ConfigurationWindow.ConfigurationLine
class ConfigurationLine extends "res://ui/ui/window.gd":
	const LIST_ITEM_HEIGHT: int = 26
	var id = 0
	var name: String = ""
	var loadEvent = null
	var deleteEvent = null
	var nameTextLine = null
	var loadButton = null
	var deleteButton = null

	func _init(width: int) -> void:
		super()
		self.SetSize(width, 26)

		self.nameTextLine = ui.TextLine_.new()
		self.nameTextLine.SetParent(self)
		self.nameTextLine.SetVerticalAlignCenter()
		self.nameTextLine.SetWindowVerticalAlignCenter()
		self.nameTextLine.SetPosition(5, -1)
		self.nameTextLine.Show()

		self.loadButton = ui.Button_.new()
		self.loadButton.SetParent(self)
		self.loadButton.SetUpVisual("d:/ymir work/ui/switchbot/load_attr_01.sub")
		self.loadButton.SetOverVisual("d:/ymir work/ui/switchbot/load_attr_02.sub")
		self.loadButton.SetDownVisual("d:/ymir work/ui/switchbot/load_attr_03.sub")
		self.loadButton.SetDisableVisual("d:/ymir work/ui/switchbot/load_attr_03.sub")
		self.loadButton.SetWindowHorizontalAlignRight()
		self.loadButton.SetWindowVerticalAlignCenter()
		self.loadButton.SetPosition(24 * 2 + 2, 1)
		self.loadButton.SetToolTipText(str(localeInfo.Get("SWITCHBOT_LOAD_CONFIGURATION")))
		self.loadButton.SetEvent(self.__OnClickLoadButton)
		self.loadButton.Show()

		self.deleteButton = ui.Button_.new()
		self.deleteButton.SetParent(self)
		self.deleteButton.SetUpVisual("d:/ymir work/ui/switchbot/delete_attr_01.sub")
		self.deleteButton.SetOverVisual("d:/ymir work/ui/switchbot/delete_attr_02.sub")
		self.deleteButton.SetDownVisual("d:/ymir work/ui/switchbot/delete_attr_03.sub")
		self.deleteButton.SetDisableVisual("d:/ymir work/ui/switchbot/delete_attr_03.sub")
		self.deleteButton.SetWindowHorizontalAlignRight()
		self.deleteButton.SetWindowVerticalAlignCenter()
		self.deleteButton.SetPosition(24 + 2, 1)
		self.deleteButton.SetToolTipText(str(localeInfo.Get("SWITCHBOT_CLEAR_CONFIGURATION")))
		self.deleteButton.SetEvent(self.__OnClickDeleteButton)
		self.deleteButton.Show()

	func Load(p_id, p_name: String) -> void:
		self.id = p_id
		self.name = p_name
		self.nameTextLine.SetText(p_name)

	func SetLoadEvent(event: Callable) -> void:
		self.loadEvent = event

	func SetDeleteEvent(event: Callable) -> void:
		self.deleteEvent = event

	func __OnClickLoadButton() -> void:
		if self.loadEvent:
			self.loadEvent.call(self.id)

	func __OnClickDeleteButton() -> void:
		if self.deleteEvent:
			self.deleteEvent.call(self.id)


var wndSwitchbot = null
var saveButton = null
var nameInput = null
var nameEditLine = null
var valueEditLine = null
var scrollBar = null
var container = null
var listBox = null
var configDict: Dictionary = {}
var listItems: Dictionary = {}


# uiswitchbot.py:1266 ConfigurationWindow.__init__
func _init(p_wndSwitchbot = null) -> void:
	super()
	if not p_wndSwitchbot:
		push_error("ConfigurationWindow.__init__ Cannot initialize without binding to Switchbot window.")
		return
	self.wndSwitchbot = p_wndSwitchbot
	self.__LoadWindow()


# uiswitchbot.py:1277 ConfigurationWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		pass


# uiswitchbot.py:1280 ConfigurationWindow.Destroy
func Destroy() -> void:
	self.saveButton = null
	self.nameInput = null
	self.valueEditLine = null
	self.scrollBar = null
	self.container = null
	self.listBox = null
	self.listItems = {}


# uiswitchbot.py:1290 ConfigurationWindow.__LoadWindow
func __LoadWindow() -> void:
	self.SetSize(BOARD_WIDTH, uiSwitchbot.BOARD_HEIGHT)
	self.SetTitleName(str(localeInfo.Get("SWITCHBOT_CONFIGURATION_TITLE")))
	self.SetCloseEvent(self.Close)
	self.AddFlag("attach")

	self.saveButton = ui.Button_.new()
	self.saveButton.SetParent(self)
	self.saveButton.SetUpVisual("d:/ymir work/ui/switchbot/btn_small_01.sub")
	self.saveButton.SetOverVisual("d:/ymir work/ui/switchbot/btn_small_02.sub")
	self.saveButton.SetDownVisual("d:/ymir work/ui/switchbot/btn_small_03.sub")
	self.saveButton.SetDisableVisual("d:/ymir work/ui/switchbot/btn_small_01.sub")
	self.saveButton.SetWindowHorizontalAlignRight()
	self.saveButton.SetPosition(self.saveButton.GetWidth() + uiSwitchbot.BORDER_SPACE, uiSwitchbot.BORDER_SPACE_TOP + 3)
	self.saveButton.SetText(str(localeInfo.Get("SWITCHBOT_SAVE")))
	self.saveButton.SetEvent(self.__OnSave)
	self.saveButton.Show()

	self.nameInput = ui.ThinBoardCircle.new()
	self.nameInput.SetParent(self)
	self.nameInput.SetSize(BOARD_WIDTH - (uiSwitchbot.BORDER_SPACE * 2) - self.saveButton.GetWidth() - 3, uiSwitchbot.INPUT_HEIGHT)
	self.nameInput.SetPosition(uiSwitchbot.BORDER_SPACE, uiSwitchbot.BORDER_SPACE_TOP)
	self.nameInput.Show()

	self.nameEditLine = ui.EditLine.new()
	self.nameEditLine.SetParent(self.nameInput)
	self.nameEditLine.SetSize(self.nameInput.GetWidth() - 20, 18)
	self.nameEditLine.SetMax(32)
	self.nameEditLine.SetPosition(10, 7)
	self.nameEditLine.Show()
	self.nameEditLine.SetEscapeEvent(self.__OnEscapeEvent)

	var height: int = uiSwitchbot.BOARD_HEIGHT - uiSwitchbot.BORDER_SPACE_TOP - uiSwitchbot.INPUT_HEIGHT - uiSwitchbot.BORDER_SPACE

	self.scrollBar = ui.ScrollBar_.new()
	self.scrollBar.SetParent(self)
	self.scrollBar.SetWindowHorizontalAlignRight()
	self.scrollBar.SetPosition(23, uiSwitchbot.BORDER_SPACE_TOP + uiSwitchbot.INPUT_HEIGHT + 2)
	self.scrollBar.SetScrollBarSize(height - 4)

	self.container = ui.ThinBoardCircle.new()
	self.container.SetParent(self)
	self.container.SetPosition(uiSwitchbot.BORDER_SPACE, uiSwitchbot.BORDER_SPACE_TOP + uiSwitchbot.INPUT_HEIGHT)
	self.container.SetSize(uiSwitchbot.BOARD_WIDTH - (uiSwitchbot.BORDER_SPACE * 2), height)
	self.container.Show()

	var listBoxHeight: int = int(self.container.GetHeight())
	var listBoxWidth: int = int(self.container.GetWidth())

	self.listBox = ui.ListBoxEx.new()
	self.listBox.SetParent(self.container)
	self.listBox.SetPosition(2, 2)
	self.listBox.SetSize(listBoxWidth, listBoxHeight)
	self.listBox.SetItemStep(ConfigurationLine.LIST_ITEM_HEIGHT + 1)
	self.listBox.SetViewItemCount(self.__GetViewItemCount())
	self.listBox.SetItemSize(listBoxWidth, ConfigurationLine.LIST_ITEM_HEIGHT)
	self.listBox.SetScrollBar(self.scrollBar)
	self.listBox.Show()

	self.__AdjustScrollbar()


# uiswitchbot.py:1352 ConfigurationWindow.LoadConfigurations
func LoadConfigurations() -> void:
	self.configDict = {}
	if FileAccess.file_exists(CONFIG_PATH):
		var f = FileAccess.open(CONFIG_PATH, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			if parsed is Dictionary:
				self.configDict = parsed
			f.close()

	self.listBox.RemoveAllItems()
	var lineWidth: int = int(self.listBox.GetWidth())
	if self.configDict.size() > self.__GetViewItemCount():
		lineWidth -= 20

	self.__AdjustScrollbar()

	for key in self.configDict:
		var config = self.configDict.get(key, null)
		if not config:
			continue
		var line = ConfigurationLine.new(lineWidth)
		line.Load(key, str(config["name"]))
		line.SetLoadEvent(self.__OnApplyConfiguration)
		line.SetDeleteEvent(self.__OnDeleteConfiguration)
		self.listBox.AppendItem(line)
		self.listItems[key] = line


# uiswitchbot.py:1380 ConfigurationWindow.SaveConfigurations
func SaveConfigurations() -> void:
	var f = FileAccess.open(CONFIG_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(self.configDict))
		f.close()


# uiswitchbot.py:1384 ConfigurationWindow.__OnApplyConfiguration
func __OnApplyConfiguration(key) -> void:
	var config = self.configDict.get(key, null)
	if not config or not self.wndSwitchbot:
		return
	var selectedSlot: int = int(self.wndSwitchbot.GetSelectedSlot())
	var alts: Array = config["alternatives"]
	for alternativeIdx in range(alts.size()):
		var alt: Array = alts[alternativeIdx]
		for attrIdx in range(alt.size()):
			var pair = alt[attrIdx]
			self.wndSwitchbot.SetSavedAttribute(selectedSlot, alternativeIdx, attrIdx, int(pair[0]), int(pair[1]))


# uiswitchbot.py:1399 ConfigurationWindow.__OnDeleteConfiguration
func __OnDeleteConfiguration(key) -> void:
	if not self.configDict.has(key):
		return
	self.listItems.erase(key)
	self.configDict.erase(key)
	self.SaveConfigurations()
	self.LoadConfigurations()


# uiswitchbot.py:1409 ConfigurationWindow.Open
func Open() -> void:
	self.Show()
	self.LoadConfigurations()
	self.AdjustPosition()


# uiswitchbot.py:1414 ConfigurationWindow.Close
func Close() -> void:
	self.Hide()


# uiswitchbot.py:1417 ConfigurationWindow.AdjustPosition
func AdjustPosition() -> void:
	if not self.wndSwitchbot:
		return
	var pos = self.wndSwitchbot.GetGlobalPosition()
	self.SetPosition(int(pos[0]) - int(self.GetWidth()), int(pos[1]))


# uiswitchbot.py:1424 ConfigurationWindow.__GetViewItemCount
func __GetViewItemCount() -> int:
	return int(self.container.GetHeight() / (ConfigurationLine.LIST_ITEM_HEIGHT + 1))


# uiswitchbot.py:1427 ConfigurationWindow.__AdjustScrollbar
func __AdjustScrollbar() -> void:
	if self.configDict.size() > self.__GetViewItemCount():
		var listBoxWidth: int = int(self.GetWidth()) - (uiSwitchbot.BORDER_SPACE * 2) - 20
		self.container.SetSize(listBoxWidth, self.container.GetHeight())
		self.listBox.SetSize(listBoxWidth - 4, self.listBox.GetHeight() - 4)
		self.listBox.SetItemSize(listBoxWidth - 4, ConfigurationLine.LIST_ITEM_HEIGHT)
		var scrollBarHeight: float = minf(float(self.__GetViewItemCount()) / float(self.configDict.size()), 1.0)
		self.scrollBar.SetMiddleBarSize(scrollBarHeight)
		self.scrollBar.Show()
	else:
		var listBoxWidth: int = int(self.GetWidth()) - (uiSwitchbot.BORDER_SPACE * 2)
		self.container.SetSize(listBoxWidth, self.container.GetHeight())
		self.listBox.SetSize(listBoxWidth - 4, self.listBox.GetHeight() - 4)
		self.listBox.SetItemSize(listBoxWidth - 4, ConfigurationLine.LIST_ITEM_HEIGHT)
		self.scrollBar.Hide()


func __OnEscapeEvent() -> void:
	self.Close()


func __GetNewKey() -> String:
	var key: int = 0
	while self.configDict.has(str(key)):
		key += 1
	return str(key)


func __BuildDict(slot: int, p_name: String) -> Array:
	var key: String = self.__GetNewKey()
	var alternatives: Array = []
	for alt in range(int(switchbot.ALTERNATIVE_COUNT)):
		var attributes: Array = []
		for i in range(player.ATTRIBUTE_SLOT_MAX_NUM):
			attributes.append(switchbot.GetAttribute(slot, alt, i))
		alternatives.append(attributes)

	var new_dict: Dictionary = {
		"name": p_name,
		"alternatives": alternatives,
	}
	return [key, new_dict]


func __OnSave() -> void:
	if not self.wndSwitchbot:
		return
	var selectedSlot: int = int(self.wndSwitchbot.GetSelectedSlot())
	var cfgName: String = str(self.nameEditLine.GetText())
	if cfgName == "":
		return
	var built = self.__BuildDict(selectedSlot, cfgName)
	self.configDict[built[0]] = built[1]
	self.nameEditLine.SetText("")
	self.SaveConfigurations()
	self.LoadConfigurations()
