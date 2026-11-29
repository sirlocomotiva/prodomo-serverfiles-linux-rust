# Port of `client/root/uidungeontrack.py` class `DungeonTrack` (line 186).
extends "res://ui/ui/expanded_image_box.gd"

const Dungeon = preload("res://ui/uiDungeonTrack/dungeon.gd")
const ScrollBarSpecial = preload("res://ui/uiDungeonTrack/scroll_bar_special.gd")
const LogWindow = preload("res://ui/uiDungeonTrack/log_window.gd")

var __children: Dictionary = {}


# uidungeontrack.py:188 DungeonTrack.__init__
func _init():
	super._init()
	self.__LoadWindow()


# uidungeontrack.py:191 DungeonTrack.Destroy
func Destroy():
	var logManager = self.__children.get("logManager", null)
	if logManager:
		logManager.Close()
		logManager.Destroy()
		self.__children["logManager"] = null

	self.__children = {}


# uidungeontrack.py:200 DungeonTrack.__LoadWindow
func __LoadWindow():
	self.Destroy()
	self.LoadImage(uiDungeonTrack.IMG_DIR + "bg.png")
	self.AddFlag("float")
	self.AddFlag("movable")
	self.AddFlag("attach")

	var titleBar = uiDungeonTrack.CreateWindow(ui.TitleBar.new(), self, [35, 5])
	titleBar.MakeTitleBar(self.GetWidth() - 40, "red")
	titleBar.SetCloseEvent(Callable(self, "Close"))
	self.__children["titleBar"] = titleBar

	var titleName = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), titleBar, [0, 4], localeInfo.Get("DUNGEON_TRACK_TITLE"))
	titleName.SetWindowHorizontalAlignCenter()
	titleName.SetHorizontalAlignCenter()
	self.__children["titleName"] = titleName

	var scrollBar = uiDungeonTrack.CreateWindow(ScrollBarSpecial.new(false), self, [324, 35], "", "", [7, 376])
	scrollBar.SetScrollEvent(Callable(self, "__OnScroll"))
	self.__children["scrollBar"] = scrollBar

	var listWindow = uiDungeonTrack.CreateWindow(ui.Window_.new(), self, [18, 41], "", "", [300, 364])
	self.__children["listWindow"] = listWindow

	var clearBtn = uiDungeonTrack.CreateWindow(ui.Button_.new(), self, [5, 5])
	clearBtn.SetUpVisual("d:/ymir work/ui/game/windows/refresh_titlebar_up.sub")
	clearBtn.SetOverVisual("d:/ymir work/ui/game/windows/refresh_titlebar_over.sub")
	clearBtn.SetDownVisual("d:/ymir work/ui/game/windows/refresh_titlebar_down.sub")
	clearBtn.SetEvent(Callable(self, "__ClearBtn"))
	self.__children["clearBtn"] = clearBtn

	var dungeonBtnDict: Dictionary = {}
	for mobIdx in uiDungeonTrack.dungeonData.keys():
		var btn = uiDungeonTrack.CreateWindow(Dungeon.new(mobIdx, self), listWindow, [0, 0])
		btn.SetEvent(Callable(self, "__ClickDungeon"), "mouse_click", mobIdx)
		dungeonBtnDict[str(mobIdx) + "btn"] = btn
	self.__children["dungeonBtnDict"] = dungeonBtnDict

	var rightBG = uiDungeonTrack.CreateWindow(ui.ImageBox.new(), self, [340, 39], uiDungeonTrack.BG_IMG_DIR + "ape_dungeon.png")
	self.__children["rightBG"] = rightBG
	self.__children["clock"] = uiDungeonTrack.CreateWindow(ui.ImageBox.new(), rightBG, [10, 7], uiDungeonTrack.IMG_DIR + "clock.png")

	var checkBox = uiDungeonTrack.CreateWindow(ui.Button_.new(), rightBG, [34, 7])
	checkBox.SetUpVisual(uiDungeonTrack.IMG_DIR + "checkbox_new_unselected.tga")
	checkBox.SetOverVisual(uiDungeonTrack.IMG_DIR + "checkbox_new_unselected.tga")
	checkBox.SetDownVisual(uiDungeonTrack.IMG_DIR + "checkbox_new_unselected.tga")
	checkBox.SetEvent(Callable(self, "__ClickCheckBox"))
	checkBox.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_CHECKBOX"))
	self.__children["checkBox"] = checkBox

	self.__children["title"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [125, 7], "Unknown Dungeon", "horizontal:center")

	var wikiBtn = uiDungeonTrack.CreateWindow(ui.Button_.new(), rightBG, [222, 7])
	wikiBtn.SetUpVisual("d:/ymir work/ui/pattern/q_mark_01.tga")
	wikiBtn.SetOverVisual("d:/ymir work/ui/pattern/q_mark_02.tga")
	wikiBtn.SetDownVisual("d:/ymir work/ui/pattern/q_mark_01.tga")
	wikiBtn.SetEvent(Callable(self, "__WikiBtn"))
	wikiBtn.SetToolTipText("Wiki")
	self.__children["wikiBtn"] = wikiBtn

	self.__children["level_info"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [10, 32], localeInfo.Get("DUNGEON_TRACK_LEVEL_INFO"))
	self.__children["level_text"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [222 + 14, 32], "0 - 0", "horizontal:right")

	self.__children["group_info"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [10, 32 + 17], localeInfo.Get("DUNGEON_TRACK_GROUP_INFO"))
	self.__children["group_text"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [222 + 14, 32 + 17], "False", "horizontal:right")

	self.__children["cooldown_info"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [10, 32 + 34], localeInfo.Get("DUNGEON_TRACK_COOLDOWN_INFO"))
	self.__children["cooldown_text"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [222 + 14, 32 + 34], localeInfo.Get("GUILDLAND_NOT"), "horizontal:right")

	self.__children["ticket_info"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [10, 32 + 68], localeInfo.Get("DUNGEON_TRACK_TICKET_INFO"))

	var shopBtn = uiDungeonTrack.CreateWindow(ui.Button_.new(), rightBG, [209, 96])
	shopBtn.SetUpVisual(uiDungeonTrack.IMG_DIR + "shop_0.png")
	shopBtn.SetOverVisual(uiDungeonTrack.IMG_DIR + "shop_1.png")
	shopBtn.SetDownVisual(uiDungeonTrack.IMG_DIR + "shop_2.png")
	shopBtn.SetEvent(Callable(self, "__ShopBtn"))
	shopBtn.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_SHOP_INFO"))
	self.__children["shopBtn"] = shopBtn

	var enterBtn = uiDungeonTrack.CreateWindow(ui.Button_.new(), rightBG, [10, 324])
	enterBtn.SetUpVisual(uiDungeonTrack.IMG_DIR + "teleport_into_0.png")
	enterBtn.SetOverVisual(uiDungeonTrack.IMG_DIR + "teleport_into_1.png")
	enterBtn.SetDownVisual(uiDungeonTrack.IMG_DIR + "teleport_into_2.png")
	enterBtn.SAFE_SetEvent(Callable(self, "__ClickQuest"), "WARP")
	enterBtn.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_WARP"))
	self.__children["enterBtn"] = enterBtn

	var warpBtn = uiDungeonTrack.CreateWindow(ui.Button_.new(), rightBG, [90, 324])
	warpBtn.SetUpVisual(uiDungeonTrack.IMG_DIR + "teleport_0.png")
	warpBtn.SetOverVisual(uiDungeonTrack.IMG_DIR + "teleport_1.png")
	warpBtn.SetDownVisual(uiDungeonTrack.IMG_DIR + "teleport_2.png")
	warpBtn.SAFE_SetEvent(Callable(self, "__ClickQuest"), "WARP")
	warpBtn.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_WARP"))
	self.__children["warpBtn"] = warpBtn
	warpBtn.Hide()

	var testBtn = uiDungeonTrack.CreateWindow(ui.Button_.new(), rightBG, [170, 324])
	testBtn.SetUpVisual(uiDungeonTrack.IMG_DIR + "test_boss_0.png")
	testBtn.SetOverVisual(uiDungeonTrack.IMG_DIR + "test_boss_1.png")
	testBtn.SetDownVisual(uiDungeonTrack.IMG_DIR + "test_boss_2.png")
	testBtn.SAFE_SetEvent(Callable(self, "__ClickQuest"), "TEST")
	testBtn.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_TEST"))
	self.__children["testBtn"] = testBtn
	testBtn.Hide()

	self.__children["personal_info"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [125, 150], localeInfo.Get("DUNGEON_TRACK_PERSONAL_STATISTICS"), "horizontal:center")

	var completedRank = uiDungeonTrack.CreateWindow(ui.Button_.new(), rightBG, [10, 183])
	completedRank.SetUpVisual(uiDungeonTrack.IMG_DIR + "completed_0.png")
	completedRank.SetOverVisual(uiDungeonTrack.IMG_DIR + "completed_1.png")
	completedRank.SetDownVisual(uiDungeonTrack.IMG_DIR + "completed_2.png")
	completedRank.SAFE_SetEvent(Callable(self, "__ClickRank"), 0)
	completedRank.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_RANK_COMPLETED"))
	self.__children["completedRank"] = completedRank

	self.__children["completed_info"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [48, 185], localeInfo.Get("DUNGEON_TRACK_COMPLETED"))
	self.__children["completed_text"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [236, 185], "0", "horizontal:right")

	var fastRank = uiDungeonTrack.CreateWindow(ui.Button_.new(), rightBG, [10, 208])
	fastRank.SetUpVisual(uiDungeonTrack.IMG_DIR + "fastest_0.png")
	fastRank.SetOverVisual(uiDungeonTrack.IMG_DIR + "fastest_1.png")
	fastRank.SetDownVisual(uiDungeonTrack.IMG_DIR + "fastest_2.png")
	fastRank.SAFE_SetEvent(Callable(self, "__ClickRank"), 1)
	fastRank.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_RANK_FASTEST"))
	self.__children["fastRank"] = fastRank

	self.__children["fast_info"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [48, 210], localeInfo.Get("DUNGEON_TRACK_FASTEST"))
	self.__children["fast_text"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [236, 210], "0s", "horizontal:right")

	var damageRank = uiDungeonTrack.CreateWindow(ui.Button_.new(), rightBG, [10, 233])
	damageRank.SetUpVisual(uiDungeonTrack.IMG_DIR + "damage_0.png")
	damageRank.SetOverVisual(uiDungeonTrack.IMG_DIR + "damage_1.png")
	damageRank.SetDownVisual(uiDungeonTrack.IMG_DIR + "damage_2.png")
	damageRank.SAFE_SetEvent(Callable(self, "__ClickRank"), 2)
	damageRank.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_RANK_DMG"))
	self.__children["damageRank"] = damageRank

	self.__children["damage_info"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [48, 235], localeInfo.Get("DUNGEON_TRACK_DMG"))
	self.__children["damage_text"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [236, 235], "0", "horizontal:right")

	self.SetCenterPosition()
	uiDungeonTrack.LoadSettings()
	self.Refresh()


# uidungeontrack.py:350 DungeonTrack.GetCurrentSelectedDungeon
func GetCurrentSelectedDungeon():
	for mobIdx in uiDungeonTrack.dungeonData.keys():
		if uiDungeonTrack.dungeonData[mobIdx]["selected"]:
			return mobIdx
	return -1


# uidungeontrack.py:357 DungeonTrack.LoadServerData
func LoadServerData(mobIdx, rankIdx, cmd):
	var logManager = self.__children.get("logManager", null)
	if logManager:
		logManager.LoadServerData(int(mobIdx), int(rankIdx), cmd)


# uidungeontrack.py:362 DungeonTrack.__ClickRank
func __ClickRank(rankIdx):
	var logManager = self.__children.get("logManager", null)
	if not logManager:
		logManager = LogWindow.new()
		self.__children["logManager"] = logManager
	logManager.Open(self.GetCurrentSelectedDungeon(), rankIdx)


# uidungeontrack.py:369 DungeonTrack.__ClickQuest
func __ClickQuest(questMode):
	var currentDungeon = self.GetCurrentSelectedDungeon()
	if currentDungeon == -1:
		return
	constInfo.dungeonInfoCMD = str(questMode) + "#" + str(currentDungeon)
	event.QuestButtonClick(int(constInfo.dungeonInfoQuestIdx))


# uidungeontrack.py:376 DungeonTrack.__ShopBtn
func __ShopBtn():
	var currentDungeon = self.GetCurrentSelectedDungeon()
	if currentDungeon != -1:
		var lastShopBtnClick = self.__children.get("lastShopBtnClick", 0)
		if lastShopBtnClick > app.GetGlobalTimeStamp():
			chat.AppendChat(chat.CHAT_TYPE_INFO, localeInfo.Get("DUNGEON_TRACK_SLOW_INFO"))
			return
		self.__children["lastShopBtnClick"] = app.GetGlobalTimeStamp() + 2
		net.SendChatPacket("/open_shop %d" % 1003)


# uidungeontrack.py:388 DungeonTrack.__WikiBtn
func __WikiBtn():
	var currentDungeon = self.GetCurrentSelectedDungeon()
	var wikiCommandDict = {
		1093: "dungeon#18",
		693: "dungeon#17",
		2598: "dungeon#19",
		2092: "dungeon#20",
		2493: "dungeon#21",
		4469: "dungeon#26",
		6091: "dungeon#22",
		6191: "dungeon#23",
		6192: "dungeon#24",
		3962: "dungeon#25",
		6500: "dungeon#27",
		6501: "dungeon#28",
		2872: "dungeon#29",
	}
	if wikiCommandDict.has(currentDungeon):
		var interface = constInfo.GetInterfaceInstance()
		if interface:
			interface.OpenWikiWindow()
			interface.wndWiki.LoadData(wikiCommandDict[currentDungeon])
			interface.wndWiki.SetTop()


# uidungeontrack.py:412 DungeonTrack.__ClickCheckBox
func __ClickCheckBox():
	var currentDungeon = self.GetCurrentSelectedDungeon()
	if currentDungeon != -1:
		uiDungeonTrack.dungeonData[currentDungeon]["alarm"] = not uiDungeonTrack.dungeonData[currentDungeon]["alarm"]
		self.Refresh(false, false, true)


# uidungeontrack.py:419 DungeonTrack.__ClickDungeon
func __ClickDungeon(_emptyArg, mobIdx):
	for key in uiDungeonTrack.dungeonData.keys():
		uiDungeonTrack.dungeonData[key]["selected"] = false
	if uiDungeonTrack.dungeonData.has(mobIdx):
		uiDungeonTrack.dungeonData[mobIdx]["selected"] = true
	self.Refresh()
	uiDungeonTrack.SaveSettings()


# uidungeontrack.py:428 DungeonTrack.__OnScroll
func __OnScroll(_pos = 0.0):
	self.Refresh(false, false, false)


# uidungeontrack.py:431 DungeonTrack.__ClearBtn
func __ClearBtn():
	uiDungeonTrack.ClearSettings()
	self.Refresh(true)


# uidungeontrack.py:435 DungeonTrack.SortWithIndex
func SortWithIndex(child):
	return child.GetIndex()


# uidungeontrack.py:438 DungeonTrack.OnMouseWheel
func OnMouseWheel(length):
	self.__children["scrollBar"].OnMouseWheel(length)
	return true


# uidungeontrack.py:442 DungeonTrack.Refresh
func Refresh(resetPos = false, _refreshItems = true, refreshRightTable = true):
	var dungeonBtnDict = self.__children["dungeonBtnDict"]
	var btnList: Array = []
	for key in dungeonBtnDict.keys():
		var dungeonBtn = dungeonBtnDict[key]
		dungeonBtn.Refresh()
		if dungeonBtn.GetShowStatus():
			dungeonBtn.Show()
			btnList.append(dungeonBtn)
		else:
			dungeonBtn.Hide()
	btnList.sort_custom(func(a, b): return a.GetIndex() < b.GetIndex())
	var scrollBar = self.__children["scrollBar"]
	if resetPos:
		scrollBar.SetPos(0)
	if btnList.size() > 0:
		var scrollLen = 0
		var screenSize = btnList.size() * (46 + 7)
		var windowHeight = 364
		if screenSize != 0:
			screenSize -= 7
		var basePos = 0
		if screenSize > windowHeight:
			scrollLen = screenSize - windowHeight
			scrollBar.SetScale(windowHeight, screenSize)
			basePos = int(scrollBar.GetPos() * scrollLen)
		else:
			scrollBar.SetScale(376, 376)
			basePos = 0
		var yPos = 0
		for child in btnList:
			child.SetPosition(0, yPos - basePos)
			yPos += child.GetHeight() + 7
	else:
		scrollBar.SetScale(376, 376)

	if refreshRightTable:
		var currentDungeon = self.GetCurrentSelectedDungeon()
		if currentDungeon != -1:
			var dungeonInfo = uiDungeonTrack.dungeonData[currentDungeon]
			self.__children["title"].SetText(dungeonInfo["name"])
			self.__children["title"].SetOutline()
			self.__children["level_text"].SetText(str(dungeonInfo["levelrange"][0]) + " - " + str(dungeonInfo["levelrange"][1]))
			self.__children["level_text"].SetOutline()
			self.__children["group_text"].SetText(localeInfo.Get("DUNGEON_TRACK_TRUE") if dungeonInfo["group"] else localeInfo.Get("DUNGEON_TRACK_FALSE"))
			self.__children["group_text"].SetOutline()
			self.__children["cooldown_text"].SetText(uiDungeonTrack.FormatTimeEx(dungeonInfo["cooldown"]))
			self.__children["cooldown_text"].SetOutline()

			self.__children["completed_text"].SetText(uiDungeonTrack.NumberToDecimalString(dungeonInfo["server_completed"]))
			self.__children["completed_text"].SetOutline()
			self.__children["fast_text"].SetText(uiDungeonTrack.FormatTimeEx(dungeonInfo["server_fastest"]))
			self.__children["fast_text"].SetOutline()
			self.__children["damage_text"].SetText(uiDungeonTrack.NumberToDecimalString(dungeonInfo["server_damage"]))
			self.__children["damage_text"].SetOutline()

			var checkBox = self.__children["checkBox"]
			var cb_img = uiDungeonTrack.IMG_DIR + ("checkbox_new_unselected.tga" if not dungeonInfo["alarm"] else "checkbox_new_selected.tga")
			checkBox.SetUpVisual(cb_img)
			checkBox.SetOverVisual(cb_img)
			checkBox.SetDownVisual(cb_img)

			var rightBG = self.__children["rightBG"]
			rightBG.LoadImage(uiDungeonTrack.BG_IMG_DIR + str(dungeonInfo["image"]))

			var ticketItemList = dungeonInfo["ticket"]
			var ticketImageList: Array = []
			for j in range(ticketItemList.size()):
				item.SelectItem(ticketItemList[j][0])
				var xCalculate = 163 - (((ticketItemList.size() - 1) - j) * 37)
				var itemIcon = uiDungeonTrack.CreateWindow(ui.ExpandedImageBox.new(), rightBG, [xCalculate, 96], item.GetIconImageFileName())
				itemIcon.SAFE_SetStringEvent("MOUSE_OVER_IN", Callable(self, "__OverInItem"), ticketItemList[j][0])
				itemIcon.SAFE_SetStringEvent("MOUSE_OVER_OUT", Callable(self, "__OverOutItem"))
				ticketImageList.append(itemIcon)
				if ticketItemList[j][1] > 1:
					var itemCounText = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), rightBG, [xCalculate + 22, 96 + 22], str(ticketItemList[j][1]))
					itemCounText.SetOutline()
					ticketImageList.append(itemCounText)
			self.__children["ticketImageList"] = ticketImageList


# uidungeontrack.py:518 DungeonTrack.__OverOutItem
func __OverOutItem():
	var interface = constInfo.GetInterfaceInstance()
	if interface:
		if interface.tooltipItem:
			interface.tooltipItem.HideToolTip()


# uidungeontrack.py:523 DungeonTrack.__OverInItem
func __OverInItem(itemIdx):
	var interface = constInfo.GetInterfaceInstance()
	if interface:
		if interface.tooltipItem:
			interface.tooltipItem.SetItemToolTip(itemIdx)


# uidungeontrack.py:528 DungeonTrack.OnUpdate
func OnUpdate():
	var dungeonBtnDict = self.__children["dungeonBtnDict"]
	for key in dungeonBtnDict.keys():
		dungeonBtnDict[key].OnUpdate()


# uidungeontrack.py:532 DungeonTrack.Open
func Open():
	self.Refresh()
	self.Show()
	self.SetTop()


# uidungeontrack.py:537 DungeonTrack.Close
func Close():
	self.Hide()


# uidungeontrack.py:540 DungeonTrack.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
