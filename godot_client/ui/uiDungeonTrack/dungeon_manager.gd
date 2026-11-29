# Port of `client/root/uidungeontrack.py` class `DungeonManager` (line 118).
extends "res://ui/ui/window.gd"

const MultiTextLine = preload("res://ui/uiDungeonTrack/multi_text_line.gd")


var __children: Dictionary = {}
var __leftTime: Dictionary = {}
var __texts: Dictionary = {}


# uidungeontrack.py:119 DungeonManager.__init__
func _init():
	super._init()
	self.Destroy()


# uidungeontrack.py:123 DungeonManager.Destroy
func Destroy():
	self.__children = {}
	self.__leftTime = {}
	self.__texts = {}


# uidungeontrack.py:126 DungeonManager.AddDungeon
func AddDungeon(dungeonBossIdx):
	if not uiDungeonTrack.dungeonData.has(dungeonBossIdx):
		return
	var image = uiDungeonTrack.CreateWindow(ui.ImageBox.new(), self, [0, 0], uiDungeonTrack.NOTIFICATIONS_IMG_DIR + str(uiDungeonTrack.dungeonData[dungeonBossIdx]["image"]))
	image.Hide()
	image.SetEvent(Callable(self, "__Click"), "mouse_click", dungeonBossIdx)
	self.__leftTime[dungeonBossIdx] = app.GetTime() + 10.0
	self.__children[dungeonBossIdx] = image

	var txt = uiDungeonTrack.CreateWindow(MultiTextLine.new(), image, [45, 8], "")
	txt.Hide()
	txt.SetTextRange(13)
	txt.SetText(str(localeInfo.Get("DUNGEON_TRACK_NOTIFICATION")) % str(uiDungeonTrack.dungeonData[dungeonBossIdx]["name"]))
	self.__texts[dungeonBossIdx] = txt

	self.Show()


# uidungeontrack.py:143 DungeonManager.__Click
func __Click(_emptyArg, mobIdx):
	if self.__children.has(mobIdx):
		var leftTime = self.__leftTime[mobIdx] - app.GetTime()
		self.__leftTime[mobIdx] = app.GetTime() + (leftTime if leftTime < 1.0 else 1.0)


# uidungeontrack.py:148 DungeonManager.SortWithIndex
func SortWithIndex(child):
	return child[1]


# uidungeontrack.py:151 DungeonManager.OnUpdate
func OnUpdate():
	var needRemoveList: Array = []
	var imageList: Array = []
	var now = app.GetTime()
	for key in self.__children.keys():
		var image = self.__children[key]
		if self.__leftTime[key] < now:
			needRemoveList.append(key)
		else:
			imageList.append([key, uiDungeonTrack.dungeonData[key]["static_listIndex"], image])

	for mobIdx in needRemoveList:
		self.__texts.erase(mobIdx)
		self.__children[mobIdx].Hide()
		self.__children.erase(mobIdx)
		self.__leftTime.erase(mobIdx)

	if imageList.size() > 0:
		imageList.sort_custom(func(a, b): return a[1] < b[1])
		var xPos = UiUtil.div(wndMgr.GetScreenWidth(), 2) - UiUtil.div(119, 2)
		var yPos = 0
		self.SetPosition(xPos, 100)

		for imageListInfo in imageList:
			var key = imageListInfo[0]
			var image = imageListInfo[2]
			image.SetPosition(0, yPos)
			yPos += image.GetHeight() + 4
			var leftTime = self.__leftTime[key] - now
			if leftTime < 1.0:
				image.SetAlpha(leftTime)
			if self.__texts.has(key):
				self.__texts[key].Show()
			image.Show()
		self.SetSize(119, yPos)
		self.Show()
	else:
		self.Hide()
