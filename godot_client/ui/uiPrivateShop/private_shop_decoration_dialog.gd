# Port of `client/root/uiprivateshop.py` class `PrivateShopDecorationDialog` (line 174).
extends "res://ui/ui/script_window.gd"


const SLOT_MAX_COUNT = 9
const MODE_APPEARANCE = 1
const MODE_TITLE_TYPE = 2

var wndPrivateShop = null
var modeButtonList: Array = []
var buttonList: Array = []
var firstSlotIndex: int = 0
var selectedAppearanceIdx: int = 0
var selectedTitleTypeIdx: int = 0
var mode: int = MODE_APPEARANCE

var modeTitle = null
var background = null
var scroll_bar = null
var Board = null


# uiprivateshop.py:180 PrivateShopDecorationDialog.__init__
func _init():
	super._init()
	self.wndPrivateShop = null
	self.modeButtonList = []
	self.buttonList = []
	self.firstSlotIndex = 0
	self.selectedAppearanceIdx = 0
	self.selectedTitleTypeIdx = 0
	self.mode = MODE_APPEARANCE
	self.__LoadWindow()


# uiprivateshop.py:197 PrivateShopDecorationDialog.__LoadWindow
func __LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/privateshopdecorationdialog.py")

	self.modeTitle = self.GetChild("ModeTitleText")
	self.background = self.GetChild("BackgroundBoard")
	self.scroll_bar = self.GetChild("ScrollBar")
	self.modeButtonList.append(self.GetChild("AppearanceButton"))
	self.modeButtonList.append(self.GetChild("TitleButton"))

	self.modeButtonList[0].SAFE_SetEvent(Callable(self, "__OnClickAppearanceMode"))
	self.modeButtonList[1].SAFE_SetEvent(Callable(self, "__OnClickTitleMode"))

	self.scroll_bar.SetScrollStep(0.15)
	self.scroll_bar.SetScrollEvent(Callable(self, "__OnScrollResultList"))

	self.Board = self.GetChild("Board")

	for i in range(SLOT_MAX_COUNT):
		var button = ui.Button_.new()
		button.SetParent(self)
		button.SetPosition(17, 41 + i * 26)
		button.SetUpVisual("d:/ymir work/ui/game/myshop_deco/select_btn_01.sub")
		button.SetOverVisual("d:/ymir work/ui/game/myshop_deco/select_btn_02.sub")
		button.SetDownVisual("d:/ymir work/ui/game/myshop_deco/select_btn_03.sub")
		button.SetEvent(Callable(self, "OnSelectButton").bind(i))
		button.Hide()
		self.buttonList.append(button)


# uiprivateshop.py:240 PrivateShopDecorationDialog.BindPrivateShopWindow
func BindPrivateShopWindow(p_wndPrivateShop):
	self.wndPrivateShop = p_wndPrivateShop


# uiprivateshop.py:243 PrivateShopDecorationDialog.Open
func Open():
	self.__OnClickAppearanceMode()
	if self.wndPrivateShop:
		self.wndPrivateShop.SetShopAppearance(self.selectedAppearanceIdx)
		self.wndPrivateShop.SetShopTitleType(self.selectedTitleTypeIdx)
	self.Show()


# uiprivateshop.py:251 PrivateShopDecorationDialog.Close
func Close():
	self.selectedAppearanceIdx = 0
	self.selectedTitleTypeIdx = 0
	self.firstSlotIndex = 0
	self.scroll_bar.SetPos(0.0)
	self.Hide()


# uiprivateshop.py:259 PrivateShopDecorationDialog.__OnClickAppearanceMode
func __OnClickAppearanceMode():
	self.mode = MODE_APPEARANCE

	if privateShop.GetAppearanceDecoMaxCount() <= SLOT_MAX_COUNT:
		self.scroll_bar.Hide()
		self.firstSlotIndex = 0
	else:
		self.scroll_bar.SetPos(0.0)
		self.scroll_bar.SetMiddleBarSize(float(SLOT_MAX_COUNT) / float(privateShop.GetAppearanceDecoMaxCount()))
		self.scroll_bar.Show()

	self.Refresh()


# uiprivateshop.py:272 PrivateShopDecorationDialog.__OnClickTitleMode
func __OnClickTitleMode():
	self.mode = MODE_TITLE_TYPE

	if privateShop.GetTitleDecoMaxCount() <= SLOT_MAX_COUNT:
		self.scroll_bar.Hide()
		self.firstSlotIndex = 0
	else:
		self.scroll_bar.SetPos(0.0)
		# Defect: original has typo self.MAX_CATSLOT_MAX_COUNTEGORY instead of self.SLOT_MAX_COUNT
		self.scroll_bar.SetMiddleBarSize(float(SLOT_MAX_COUNT) / float(privateShop.GetTitleDecoMaxCount()))
		self.scroll_bar.Show()

	self.Refresh()


# uiprivateshop.py:285 PrivateShopDecorationDialog.Refresh
func Refresh():
	if self.mode == MODE_APPEARANCE:
		self.modeButtonList[0].Down()
		self.modeButtonList[1].SetUp()
		self.modeTitle.SetText(uiScriptLocale.Get("MYSHOP_DECO_SELECT_MODEL"))

		var maxCount = privateShop.GetAppearanceDecoMaxCount()
		for i in range(self.buttonList.size()):
			var button = self.buttonList[i]
			if i >= maxCount:
				button.Hide()
				continue

			var idx = i + self.firstSlotIndex
			var deco = privateShop.GetAppearanceDeco(idx)
			button.SetText(str(deco[0]))
			button.Show()

			if idx == self.selectedAppearanceIdx:
				button.Down()
				button.Disable()
			else:
				button.SetUp()
				button.Enable()

			var xPos = 17
			if maxCount <= SLOT_MAX_COUNT:
				xPos += 7
			button.SetPosition(xPos, 41 + i * 26)

	elif self.mode == MODE_TITLE_TYPE:
		self.modeButtonList[0].SetUp()
		self.modeButtonList[1].Down()
		self.modeTitle.SetText(uiScriptLocale.Get("MYSHOP_DECO_SELECT_TITLE"))

		var maxCount = privateShop.GetTitleDecoMaxCount()
		for i in range(self.buttonList.size()):
			var button = self.buttonList[i]
			if i >= maxCount:
				button.Hide()
				continue

			var idx = i + self.firstSlotIndex
			var deco = privateShop.GetTitleDeco(idx)
			button.SetText(str(deco[0]))
			button.Show()

			if idx == self.selectedTitleTypeIdx:
				button.Down()
				button.Disable()
			else:
				button.SetUp()
				button.Enable()

			var xPos = 17
			if maxCount <= SLOT_MAX_COUNT:
				xPos += 7
			button.SetPosition(xPos, 41 + i * 26)


# uiprivateshop.py:350 PrivateShopDecorationDialog.__OnScrollResultList
func __OnScrollResultList():
	var max_count = 0
	if self.mode == MODE_APPEARANCE:
		max_count = privateShop.GetAppearanceDecoMaxCount()
	elif self.mode == MODE_TITLE_TYPE:
		max_count = privateShop.GetTitleDecoMaxCount()

	var scrollLineCount = max(0, max_count - SLOT_MAX_COUNT)
	var startIndex = int(scrollLineCount * self.scroll_bar.GetPos())

	if startIndex != self.firstSlotIndex:
		self.firstSlotIndex = startIndex
		self.Refresh()


# uiprivateshop.py:365 PrivateShopDecorationDialog.OnMouseWheel
func OnMouseWheel(nLen):
	if self.background.IsIn():
		if nLen > 0:
			self.scroll_bar.OnUp()
		else:
			self.scroll_bar.OnDown()
		return true

	for button in self.buttonList:
		if button.IsIn():
			if nLen > 0:
				self.scroll_bar.OnUp()
			else:
				self.scroll_bar.OnDown()
			return true

	return false


# uiprivateshop.py:385 PrivateShopDecorationDialog.OnSelectButton
func OnSelectButton(index):
	for button in self.buttonList:
		button.SetUp()
		button.Enable()

	self.buttonList[index].Down()
	self.buttonList[index].Disable()

	if self.mode == MODE_APPEARANCE:
		self.selectedAppearanceIdx = index + self.firstSlotIndex
		if self.wndPrivateShop:
			self.wndPrivateShop.SetShopAppearance(self.selectedAppearanceIdx)
	elif self.mode == MODE_TITLE_TYPE:
		self.selectedTitleTypeIdx = index + self.firstSlotIndex
		if self.wndPrivateShop:
			self.wndPrivateShop.SetShopTitleType(self.selectedTitleTypeIdx)


# uiprivateshop.py:401 PrivateShopDecorationDialog.AdjustPosition
func AdjustPosition():
	if not self.wndPrivateShop:
		return
	var pos = self.wndPrivateShop.GetGlobalPosition()
	self.SetPosition(pos[0] - 210, pos[1] + 75)
