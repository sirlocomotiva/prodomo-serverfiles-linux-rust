# Port of `client/root/uiswitchbot.py` class `SearchListWindow` (line 908).
extends "res://ui/ui/board_with_title_bar.gd"


class _SearchEditLine extends "res://ui/ui/edit_line.gd":
	var _on_ime_update_cb = null
	func OnIMEUpdate() -> void:
		super.OnIMEUpdate()
		if self._on_ime_update_cb:
			self._on_ime_update_cb.call()


# uiswitchbot.py:909 SearchListWindow.SearchListItem
class SearchListItem extends "res://ui/ui/window.gd":
	const LIST_ITEM_HEIGHT: int = 12
	var key = null
	var value = null
	var isDown: bool = false
	var onClickEvent = null
	var textLine = null

	# uiswitchbot.py:912 SearchListItem.__init__
	func _init(p_key, p_value) -> void:
		super()
		self.key = p_key
		self.value = p_value
		self.isDown = false
		self.onClickEvent = null

		self.textLine = ui.TextLine_.new()
		self.textLine.AddFlag("not_pick")
		self.textLine.SetParent(self)
		self.textLine.SetVerticalAlignCenter()
		self.textLine.SetWindowVerticalAlignCenter()
		self.textLine.SetPosition(10, -1)
		self.textLine.SetText(str(p_value))
		self.textLine.UpdateRect()
		self.textLine.Show()

	# uiswitchbot.py:940 SearchListItem.OnMouseLeftButtonUp
	func OnMouseLeftButtonUp() -> void:
		if not self.isDown:
			self.__OnClick()
			self.Down()

	# uiswitchbot.py:945 SearchListItem.OnRender
	func OnRender() -> void:
		if self.IsIn() or self.isDown:
			self.RenderHoverOrSelected()

	# uiswitchbot.py:949 SearchListItem.RenderHoverOrSelected
	func RenderHoverOrSelected() -> void:
		var pos = self.GetGlobalPosition()
		grp.SetColor(grp.GenerateColor(0.0, 0.0, 0.7, 0.7))
		grp.RenderBar(pos[0], pos[1], self.GetWidth(), self.GetHeight())

	func SetUp() -> void:
		self.isDown = false

	func Down() -> void:
		self.isDown = true

	func IsDown() -> bool:
		return self.isDown

	func GetKey():
		return self.key

	func GetValue():
		return self.value

	func GetText() -> String:
		return str(self.textLine.GetText())

	func MatchText(text: String) -> bool:
		return self.GetText().find(text) != -1

	func SetOnClickEvent(event: Callable) -> void:
		self.onClickEvent = event

	func __OnClick() -> void:
		if self.onClickEvent:
			self.onClickEvent.call(self.key, self.value)


var listItems: Dictionary = {}
var acceptEvent = null
var acceptArgsType: String = "VALUE"
var cancelEvent = null

var searchInput = null
var searchEditLine = null
var scrollBar = null
var container = null
var listBox = null
var acceptButton = null
var cancelButton = null


# uiswitchbot.py:982 SearchListWindow.__init__
func _init() -> void:
	super()
	self.AddFlag("attach")
	self.AddFlag("movable")
	self.__Initialize()


# uiswitchbot.py:989 SearchListWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		listItems = {}
		acceptEvent = null
		acceptArgsType = "VALUE"
		cancelEvent = null


# uiswitchbot.py:993 SearchListWindow.__Initialize
func __Initialize() -> void:
	self.listItems = {}
	self.acceptEvent = null
	self.acceptArgsType = "VALUE"
	self.cancelEvent = null


# uiswitchbot.py:999 SearchListWindow.MakeWindow
func MakeWindow(width: int, height: int, maxInput: int = 50) -> void:
	self.SetSize(width, height)

	self.searchInput = ui.ThinBoardCircle.new()
	self.searchInput.SetParent(self)
	self.searchInput.SetSize(width - (uiSwitchbot.BORDER_SPACE * 2), uiSwitchbot.INPUT_HEIGHT)
	self.searchInput.SetPosition(uiSwitchbot.BORDER_SPACE, uiSwitchbot.BORDER_SPACE_TOP)
	self.searchInput.Show()

	self.searchEditLine = _SearchEditLine.new()
	self.searchEditLine.SetParent(self.searchInput)
	self.searchEditLine.SetPosition(10, 8)
	self.searchEditLine.SetSize(self.searchInput.GetWidth() - 20, self.searchInput.GetHeight() - 16)
	self.searchEditLine.SetMax(maxInput)
	self.searchEditLine.SetReturnEvent(self.__OnAccept)
	self.searchEditLine.SetEscapeEvent(self.Close)
	self.searchEditLine._on_ime_update_cb = self.__OnSearchIMEUpdate
	self.searchEditLine.Show()

	var containerHeight: int = height - (uiSwitchbot.BORDER_SPACE_TOP + uiSwitchbot.INPUT_HEIGHT + 30)

	self.scrollBar = ui.ScrollBar_.new()
	self.scrollBar.SetParent(self)
	self.scrollBar.SetWindowHorizontalAlignRight()
	self.scrollBar.SetPosition(23, uiSwitchbot.BORDER_SPACE_TOP + uiSwitchbot.INPUT_HEIGHT + 2)
	self.scrollBar.SetScrollBarSize(containerHeight - 4)

	self.container = ui.ThinBoardCircle.new()
	self.container.SetParent(self)
	self.container.SetPosition(uiSwitchbot.BORDER_SPACE, uiSwitchbot.BORDER_SPACE_TOP + uiSwitchbot.INPUT_HEIGHT)
	self.container.SetSize(width - (uiSwitchbot.BORDER_SPACE * 2), containerHeight)
	self.container.Show()

	var listBoxHeight: int = int(self.container.GetHeight())
	var listBoxWidth: int = int(self.container.GetWidth())

	self.listBox = ui.ListBoxEx.new()
	self.listBox.SetParent(self.container)
	self.listBox.SetPosition(2, 2)
	self.listBox.SetSize(listBoxWidth, listBoxHeight)
	self.listBox.SetItemStep(SearchListItem.LIST_ITEM_HEIGHT)
	self.listBox.SetViewItemCount(self.__GetViewItemCount())
	self.listBox.SetItemSize(listBoxWidth, SearchListItem.LIST_ITEM_HEIGHT)
	self.listBox.SetScrollBar(self.scrollBar)
	self.listBox.Show()

	var buttonWidth: int = int(width / 2) - 20

	self.acceptButton = ui.Button_.new()
	self.acceptButton.SetParent(self)
	self.acceptButton.SetUpVisual("d:/ymir work/ui/public/large_button_01.sub")
	self.acceptButton.SetOverVisual("d:/ymir work/ui/public/large_button_02.sub")
	self.acceptButton.SetDownVisual("d:/ymir work/ui/public/large_button_03.sub")
	self.acceptButton.SetDisableVisual("d:/ymir work/ui/public/large_button_03.sub")
	self.acceptButton.SetWindowVerticalAlignBottom()
	self.acceptButton.SetWindowHorizontalAlignCenter()
	self.acceptButton.SetPosition(-int(buttonWidth / 2) - 5, 29)
	self.acceptButton.SetText(str(localeInfo.Get("UI_ACCEPT")))
	self.acceptButton.SetEvent(self.__OnAccept)
	self.acceptButton.Show()

	self.cancelButton = ui.Button_.new()
	self.cancelButton.SetParent(self)
	self.cancelButton.SetUpVisual("d:/ymir work/ui/public/large_button_01.sub")
	self.cancelButton.SetOverVisual("d:/ymir work/ui/public/large_button_02.sub")
	self.cancelButton.SetDownVisual("d:/ymir work/ui/public/large_button_03.sub")
	self.cancelButton.SetDisableVisual("d:/ymir work/ui/public/large_button_03.sub")
	self.cancelButton.SetWindowVerticalAlignBottom()
	self.cancelButton.SetWindowHorizontalAlignCenter()
	self.cancelButton.SetPosition(int(buttonWidth / 2) - 5, 29)
	self.cancelButton.SetText(str(localeInfo.Get("UI_CANCEL")))
	self.cancelButton.SetEvent(self.__OnCancel)
	self.cancelButton.Show()

	self.__AdjustScrollbar()


# uiswitchbot.py:1075 SearchListWindow.__OnSearchIMEUpdate
func __OnSearchIMEUpdate() -> void:
	self.__RefreshListBox()


# uiswitchbot.py:1079 SearchListWindow.__GetViewItemCount
func __GetViewItemCount() -> int:
	return int(self.container.GetHeight() / SearchListItem.LIST_ITEM_HEIGHT)


# uiswitchbot.py:1082 SearchListWindow.__AdjustScrollbar
func __AdjustScrollbar() -> void:
	if self.listItems.size() > self.__GetViewItemCount():
		var listBoxWidth: int = int(self.GetWidth()) - (uiSwitchbot.BORDER_SPACE * 2) - 20
		self.container.SetSize(listBoxWidth, self.container.GetHeight())
		self.listBox.SetSize(listBoxWidth - 4, self.listBox.GetHeight() - 4)
		self.listBox.SetItemSize(listBoxWidth - 4, SearchListItem.LIST_ITEM_HEIGHT)
		var attachmentCount: int = self.listItems.size()
		var scrollBarHeight: float = minf(float(self.__GetViewItemCount()) / float(attachmentCount), 1.0)
		self.scrollBar.SetMiddleBarSize(scrollBarHeight)
		self.scrollBar.Show()
	else:
		var listBoxWidth: int = int(self.GetWidth()) - (uiSwitchbot.BORDER_SPACE * 2)
		self.container.SetSize(listBoxWidth, self.container.GetHeight())
		self.listBox.SetSize(listBoxWidth - 4, self.listBox.GetHeight() - 4)
		self.listBox.SetItemSize(listBoxWidth - 4, SearchListItem.LIST_ITEM_HEIGHT)
		self.scrollBar.Hide()


# uiswitchbot.py:1099 SearchListWindow.RemoveAllItems
func RemoveAllItems() -> void:
	self.listItems = {}
	self.listBox.RemoveAllItems()


# uiswitchbot.py:1103 SearchListWindow.AppendItem
func AppendItem(key, value = "") -> void:
	if self.listItems.has(key):
		return
	if not value:
		value = key
	self.listItems[key] = {"value": value, "item": null}
	self.__RefreshListBox()


# uiswitchbot.py:1113 SearchListWindow.__RefreshListBox
func __RefreshListBox() -> void:
	self.listBox.RemoveAllItems()
	self.__AdjustScrollbar()

	var query: String = str(self.searchEditLine.GetText()).to_lower()
	for key in self.listItems:
		var entry = self.listItems[key]
		if query == "" or str(entry["value"]).to_lower().find(query) != -1:
			var listItem = SearchListItem.new(key, entry["value"])
			listItem.SetOnClickEvent(self.__OnClickListItem)
			self.listBox.AppendItem(listItem)


# uiswitchbot.py:1127 SearchListWindow.GetSelectedItem
func GetSelectedItem():
	for listItem in self.listBox.GetItems():
		if listItem.IsDown():
			return listItem
	return null


func SetCancelEvent(event: Callable) -> void:
	self.cancelEvent = event


func SetAcceptEvent(event: Callable) -> void:
	self.acceptEvent = event


func SetAcceptArgsType(argsType: String) -> void:
	self.acceptArgsType = argsType


func __OnClickListItem(_key, _value) -> void:
	var curItem = self.GetSelectedItem()
	if curItem:
		curItem.SetUp()


func __OnCancel() -> void:
	if self.cancelEvent:
		self.cancelEvent.call()
	self.Close()


func __OnAccept() -> void:
	var selItem = self.GetSelectedItem()
	if not selItem:
		var items = self.listBox.GetItems()
		if items.size() == 1:
			selItem = items[0]
		else:
			return

	if self.acceptEvent:
		if self.acceptArgsType == "VALUES":
			self.acceptEvent.call(selItem.GetValue())
		elif self.acceptArgsType == "KEY":
			self.acceptEvent.call(selItem.GetKey())
		elif self.acceptArgsType == "KEY_VALUE":
			self.acceptEvent.call(selItem.GetKey(), selItem.GetValue())

	self.Close()


func OnPressEscapeKey() -> bool:
	self.Close()
	return true


func Open() -> void:
	self.Show()
	self.searchEditLine.SetFocus()


func Close() -> void:
	self.searchEditLine.SetText("")
	self.searchEditLine.KillFocus()
	self.Hide()
