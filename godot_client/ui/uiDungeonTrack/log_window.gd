# Port of `client/root/uidungeontrack.py` class `LogWindow` (line 1068).
extends "res://ui/ui/board_with_title_bar.gd"


# uidungeontrack.py:1070 LogWindow.LogItem
class LogItem extends ui.ExpandedImageBox:
	var __children: Dictionary = {}

	# uidungeontrack.py:1071 LogItem.Destroy
	func Destroy():
		self.__children = {}

	# uidungeontrack.py:1073 LogItem.__init__
	func _init(idx, p_name, val, level, rankIdx):
		super._init()
		self.__LoadWindow(idx, p_name, val, level, rankIdx)

	# uidungeontrack.py:1077 LogItem.__LoadWindow
	func __LoadWindow(idx, p_name, val, level, rankIdx):
		self.Destroy()
		var is_me = (str(p_name) == str(player.GetName()))
		if is_me:
			self.LoadImage(uiDungeonTrack.IMG_DIR + "log_item_ex.tga")
		else:
			self.LoadImage(uiDungeonTrack.IMG_DIR + "log_item.tga")

		var indexText = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), self, [22, 3], str(idx + 1), "horizontal:center")
		self.__children["indexText"] = indexText

		var nameText = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), self, [113, 3], p_name, "horizontal:center")
		self.__children["nameText"] = nameText

		var levelText = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), self, [200, 3], str(level), "horizontal:center")
		self.__children["levelText"] = levelText

		var valueComparedTest = uiDungeonTrack.FormatTimeEx(val) if rankIdx == 1 else uiDungeonTrack.NumberToDecimalString(val)
		var valueText = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), self, [268, 3], valueComparedTest, "horizontal:center")
		self.__children["valueText"] = valueText

		if is_me:
			indexText.SetPackedFontColor(0xFFffcc00)
			nameText.SetPackedFontColor(0xFFffcc00)
			levelText.SetPackedFontColor(0xFFffcc00)
			valueText.SetPackedFontColor(0xFFffcc00)


var __children: Dictionary = {}


# uidungeontrack.py:1103 LogWindow.Destroy
func Destroy():
	var listBox = self.__children.get("listBox", null)
	if listBox:
		listBox.RemoveAllItems()
	self.__children = {}


# uidungeontrack.py:1108 LogWindow.__init__
func _init():
	super._init()
	self.Destroy()
	self.__LoadWindow()


# uidungeontrack.py:1113 LogWindow.__LoadWindow
func __LoadWindow():
	self.SetSize(362, 200)
	self.SetCenterPosition()
	self.AddFlag("float")
	self.AddFlag("movable")
	self.AddFlag("attach")

	var logTitle = uiDungeonTrack.CreateWindow(ui.ImageBox.new(), self, [19, 39], uiDungeonTrack.IMG_DIR + "log_title.tga")
	self.__children["logTitle"] = logTitle

	self.__children["rankText"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), logTitle, [24, 3], localeInfo.Get("DUNGEON_TRACK_RANK_INDEX"), "horizontal:center")
	self.__children["nameText"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), logTitle, [115, 3], localeInfo.Get("DUNGEON_TRACK_RANK_NAME"), "horizontal:center")
	self.__children["levelText"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), logTitle, [201, 3], localeInfo.Get("DUNGEON_TRACK_RANK_LEVEL"), "horizontal:center")
	self.__children["valueText"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), logTitle, [268, 3], "", "horizontal:center")

	var listBox = uiDungeonTrack.CreateWindow(ui.ListBoxEx.new(), self, [19, 39 + logTitle.GetHeight() + 5], "", "", [308, 23 * 5])
	listBox.AddFlag("attach")
	listBox.SetItemSize(308, 21)
	listBox.SetItemStep(23)
	listBox.SetViewItemCount(5)
	self.__children["listBox"] = listBox

	self.__children["loadingImage"] = uiDungeonTrack.CreateWindow(ui.ExpandedImageBox.new(), listBox, [UiUtil.div(listBox.GetWidth(), 2) - 16, UiUtil.div(listBox.GetHeight(), 2) - 16], uiDungeonTrack.IMG_DIR + "load_.tga")
	self.__children["loadingImage"].Hide()
	self.__children["loadingImageRotation"] = 0

	var scrollBar = uiDungeonTrack.CreateWindow(ui.ScrollBar_.new(), self, [19 + logTitle.GetWidth() + 5, 39 + logTitle.GetHeight()])
	scrollBar.SetScrollBarSize(21 * 5 + 15)
	listBox.SetScrollBar(scrollBar)
	self.__children["scrollBar"] = scrollBar
	self.__children["rankData"] = {}


# uidungeontrack.py:1145 LogWindow.LoadServerData
func LoadServerData(mobIdx, rankIdx, cmd):
	var rankData = self.__children["rankData"].get(mobIdx, {})
	var data = rankData.get(rankIdx, {})
	var rankList: Array = []
	if str(cmd) != "-":
		var cmdSplit = str(cmd).split("#")
		for cmdInfo in cmdSplit:
			var cmdInfoSplit = cmdInfo.split("|")
			if cmdInfoSplit.size() != 3:
				continue
			rankList.append({"name": cmdInfoSplit[0], "val": int(cmdInfoSplit[1]), "level": int(cmdInfoSplit[2])})

	data["leftTime"] = app.GetGlobalTimeStamp() + uiDungeonTrack.LOG_UPDATE_TIME
	data["data"] = rankList

	rankData[rankIdx] = data
	self.__children["rankData"][mobIdx] = rankData
	self.__LoadData(mobIdx, rankIdx)


# uidungeontrack.py:1164 LogWindow.__LoadData
func __LoadData(mobIdx, rankIdx):
	self.__children["listBox"].RemoveAllItems()
	if not uiDungeonTrack.dungeonData.has(mobIdx):
		return
	var titleNames = [
		localeInfo.Get("DUNGEON_TRACK_RANK_COMPLETED_TITLE"),
		localeInfo.Get("DUNGEON_TRACK_RANK_FASTEST_TITLE"),
		localeInfo.Get("DUNGEON_TRACK_RANK_DMG_TITLE"),
	]
	self.__children["valueText"].SetText(titleNames[rankIdx])
	self.SetTitleName(str(uiDungeonTrack.dungeonData[mobIdx]["name"]) + " - " + str(titleNames[rankIdx]))

	self.__children["mobIdx"] = mobIdx
	self.__children["rankIdx"] = rankIdx

	if self.__CheckRankNeedUpdate(mobIdx, rankIdx):
		self.__children["loadingImage"].Show()
		net.SendChatPacket("/dungeon_info rank %d %d" % [int(mobIdx), int(rankIdx)])
	else:
		self.__children["loadingImage"].Hide()

		var rankData = self.__GetData(mobIdx, rankIdx)
		if rankData != null:
			var rankList = rankData["data"]
			for j in range(rankList.size()):
				self.__children["listBox"].AppendItem(LogItem.new(j, rankList[j]["name"], rankList[j]["val"], rankList[j]["level"], rankIdx))
	self.Show()
	self.SetTop()


# uidungeontrack.py:1187 LogWindow.__GetData
func __GetData(mobIdx, rankIdx):
	var rankData = self.__children["rankData"]
	if rankData.has(mobIdx):
		if rankData[mobIdx].has(rankIdx):
			return rankData[mobIdx][rankIdx]
	return null


# uidungeontrack.py:1193 LogWindow.__GetLeftTime
func __GetLeftTime(mobIdx, rankIdx):
	var rankData = self.__children["rankData"]
	if rankData.has(mobIdx):
		if rankData[mobIdx].has(rankIdx):
			return rankData[mobIdx][rankIdx]["leftTime"]
	return -1


# uidungeontrack.py:1199 LogWindow.__CheckRankNeedUpdate
func __CheckRankNeedUpdate(mobIdx, rankIdx):
	return false if self.__GetLeftTime(mobIdx, rankIdx) > app.GetGlobalTimeStamp() else true


# uidungeontrack.py:1201 LogWindow.OnUpdate
func OnUpdate():
	var loadingImage = self.__children.get("loadingImage", null)
	if loadingImage:
		if loadingImage.IsShow():
			var newRotation = self.__children["loadingImageRotation"] + 10
			self.__children["loadingImageRotation"] = newRotation
			loadingImage.SetRotation(newRotation)


# uidungeontrack.py:1207 LogWindow.Open
func Open(mobIdx, rankIdx):
	self.__LoadData(mobIdx, rankIdx)


# uidungeontrack.py:1210 LogWindow.OnMouseWheel
func OnMouseWheel(nLen):
	var sb = self.__children.get("scrollBar", null)
	if sb:
		if nLen > 0:
			sb.OnUp()
		else:
			sb.OnDown()
		return true
	return false


# uidungeontrack.py:1216 LogWindow.Close
func Close():
	self.Hide()


# uidungeontrack.py:1218 LogWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
