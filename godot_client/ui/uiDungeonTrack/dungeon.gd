# Port of `client/root/uidungeontrack.py` class `Dungeon` (line 545).
extends "res://ui/ui/expanded_image_box.gd"


var __children: Dictionary = {}


# uidungeontrack.py:546 Dungeon.Destroy
func Destroy():
	self.__children = {}


# uidungeontrack.py:548 Dungeon.__init__
func _init(mobIdx, parent):
	super._init()
	self.__Load(mobIdx, parent)


# uidungeontrack.py:552 Dungeon.GetShowStatus
func GetShowStatus():
	return uiDungeonTrack.dungeonData[self.__children["mobIdx"]]["showStatus"]


# uidungeontrack.py:556 Dungeon.GetIndex
func GetIndex():
	return uiDungeonTrack.dungeonData[self.__children["mobIdx"]]["listIndex"]


# uidungeontrack.py:560 Dungeon.__Load
func __Load(mobIdx, parent):
	self.Destroy()
	self.__children["mobIdx"] = mobIdx
	self.__children["parent"] = weakref(parent)

	var data = uiDungeonTrack.dungeonData[mobIdx]

	self.__children["name"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), self, [66, 17], data["name"])
	self.__children["image"] = uiDungeonTrack.CreateWindow(ui.ExpandedImageBox.new(), self, [1, 0], uiDungeonTrack.ICON_IMG_DIR + str(data["image"]))
	self.__children["image"].AddFlag("not_pick")
	self.__children["status"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), self, [245, 11], "", "horizontal:right")
	self.__children["time"] = uiDungeonTrack.CreateWindow(ui.TextLine_.new(), self, [245, 24], "", "horizontal:right")

	var backBtn = uiDungeonTrack.CreateWindow(ui.Button_.new(), self, [280, 5])
	backBtn.SetWindowName("not_render")
	backBtn.SetUpVisual(uiDungeonTrack.IMG_DIR + "up_0.png")
	backBtn.SetOverVisual(uiDungeonTrack.IMG_DIR + "up_1.png")
	backBtn.SetDownVisual(uiDungeonTrack.IMG_DIR + "up_2.png")
	backBtn.SetEvent(Callable(self, "__BackBtn"))
	backBtn.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_MOVE_UP"))
	self.__children["backBtn"] = backBtn

	var nextBtn = uiDungeonTrack.CreateWindow(ui.Button_.new(), self, [280, 25])
	nextBtn.SetWindowName("not_render")
	nextBtn.SetUpVisual(uiDungeonTrack.IMG_DIR + "down_0.png")
	nextBtn.SetOverVisual(uiDungeonTrack.IMG_DIR + "down_1.png")
	nextBtn.SetDownVisual(uiDungeonTrack.IMG_DIR + "down_2.png")
	nextBtn.SetEvent(Callable(self, "__NextBtn"))
	nextBtn.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_MOVE_DOWN"))
	self.__children["nextBtn"] = nextBtn

	var eyeBtn = uiDungeonTrack.CreateWindow(ui.Button_.new(), self, [0, 33])
	eyeBtn.SetUpVisual(uiDungeonTrack.IMG_DIR + "btn_hide_1.png")
	eyeBtn.SetOverVisual(uiDungeonTrack.IMG_DIR + "btn_hide_2.png")
	eyeBtn.SetDownVisual(uiDungeonTrack.IMG_DIR + "btn_hide_3.png")
	eyeBtn.SetEvent(Callable(self, "__ShowBtn"))
	eyeBtn.SetToolTipText(localeInfo.Get("DUNGEON_TRACK_HIDE"))
	self.__children["eyeBtn"] = eyeBtn


# uidungeontrack.py:602 Dungeon.SortWithIndex
func SortWithIndex(child):
	return child[1]


# uidungeontrack.py:604 Dungeon.FindIndexInList
func FindIndexInList(idx, goingType):
	var btnList: Array = []
	for mobIdx in uiDungeonTrack.dungeonData.keys():
		var dungeonDict = uiDungeonTrack.dungeonData[mobIdx]
		if not dungeonDict["showStatus"]:
			continue
		btnList.append([mobIdx, dungeonDict["listIndex"]])
	if goingType:
		btnList.sort_custom(func(a, b): return a[1] < b[1])
	else:
		btnList.sort_custom(func(a, b): return a[1] > b[1])
	for child in btnList:
		if goingType:
			if child[1] >= idx:
				return child
		else:
			if child[1] <= idx:
				return child
	return -1


# uidungeontrack.py:621 Dungeon.__BackBtn
func __BackBtn():
	var mobIdx = self.__children["mobIdx"]
	var listIdx = uiDungeonTrack.dungeonData[mobIdx]["listIndex"]
	if listIdx <= 0:
		return
	var destIndex = self.FindIndexInList(listIdx - 1, false)
	if destIndex is Array:
		uiDungeonTrack.dungeonData[destIndex[0]]["listIndex"] = listIdx
		uiDungeonTrack.dungeonData[mobIdx]["listIndex"] = destIndex[1]
	else:
		uiDungeonTrack.dungeonData[mobIdx]["listIndex"] -= 1
	var p = self.__children["parent"].get_ref()
	if p != null:
		p.Refresh(false, true, false)
	uiDungeonTrack.SaveSettings()


# uidungeontrack.py:635 Dungeon.__NextBtn
func __NextBtn():
	var mobIdx = self.__children["mobIdx"]
	var listIdx = uiDungeonTrack.dungeonData[mobIdx]["listIndex"]
	if listIdx >= uiDungeonTrack.dungeonData.size() - 1:
		return
	var destIndex = self.FindIndexInList(listIdx + 1, true)
	if destIndex is Array:
		uiDungeonTrack.dungeonData[destIndex[0]]["listIndex"] = listIdx
		uiDungeonTrack.dungeonData[mobIdx]["listIndex"] = destIndex[1]
	else:
		uiDungeonTrack.dungeonData[mobIdx]["listIndex"] += 1
	var p = self.__children["parent"].get_ref()
	if p != null:
		p.Refresh(false, true, false)
	uiDungeonTrack.SaveSettings()


# uidungeontrack.py:650 Dungeon.__ShowBtn
func __ShowBtn():
	var mobIdx = self.__children["mobIdx"]
	uiDungeonTrack.dungeonData[mobIdx]["showStatus"] = false
	var p = self.__children["parent"].get_ref()
	if p != null:
		p.Refresh(true, true, false)
	uiDungeonTrack.SaveSettings()


# uidungeontrack.py:656 Dungeon.Refresh
func Refresh():
	var mobIdx = self.__children["mobIdx"]
	var data = uiDungeonTrack.dungeonData[mobIdx]

	var lv = player.GetStatus(player.LEVEL)
	var isDeactive = data["server_cooldown"] > app.GetGlobalTimeStamp() or lv < data["levelrange"][0] or lv > data["levelrange"][1]

	self.__children["status"].SetText(localeInfo.Get("DUNGEON_TRACK_DEACTIVE") if isDeactive else localeInfo.Get("DUNGEON_TRACK_ACTIVE"))

	if isDeactive:
		self.__children["time"].Show()
	else:
		self.__children["time"].Hide()

		if not data["whisper_info"]:
			if data["alarm"]:
				var game = constInfo.GetGameInstance()
				if game != null:
					game.BINARY_OnRecvBulkWhisper(str(localeInfo.Get("DUNGEON_TRACK_WHISPER_MESSAGE")) % str(data["name"]))

				var interface = constInfo.GetInterfaceInstance()
				if interface != null:
					interface.wndDungeonManager.AddDungeon(mobIdx)

			data["whisper_info"] = true

	if lv < data["levelrange"][0]:
		self.__children["time"].SetText(localeInfo.Get("DUNGEON_TRACK_LOW_LEVEL"))
		self.__children["time"].Show()
	elif lv > data["levelrange"][1]:
		self.__children["time"].SetText(localeInfo.Get("DUNGEON_TRACK_HIGH_LEVEL"))
		self.__children["time"].Show()

	var currentImage = uiDungeonTrack.IMG_DIR + ("quest_red.png" if isDeactive else "quest_blue.png")
	if currentImage != self.__children.get("currentImage", ""):
		self.__children["currentImage"] = currentImage
		self.LoadImage(currentImage)
	self.SetAlpha(1.0 if data["selected"] else 0.6)


# uidungeontrack.py:696 Dungeon.OnUpdate
func OnUpdate():
	var mobIdx = self.__children["mobIdx"]
	var lastUpdate = self.__children.get("lastUpdate", 0)
	if lastUpdate < app.GetTime():
		self.__children["lastUpdate"] = app.GetTime() + 0.3
		var leftTime = uiDungeonTrack.dungeonData[mobIdx]["server_cooldown"] - app.GetGlobalTimeStamp()
		if leftTime <= 0:
			self.Refresh()
		else:
			self.__children["time"].SetText(uiDungeonTrack.FormatTime(leftTime))

	if self.__children["eyeBtn"].IsIn() or self.__children["backBtn"].IsIn() or self.__children["nextBtn"].IsIn():
		return
	if self.IsIn():
		var listIdx = uiDungeonTrack.dungeonData[mobIdx]["listIndex"]
		if listIdx > 0:
			self.__children["backBtn"].Show()
		else:
			self.__children["backBtn"].Hide()
		if listIdx < uiDungeonTrack.dungeonData.size() - 1:
			self.__children["nextBtn"].Show()
		else:
			self.__children["nextBtn"].Hide()
		self.__children["eyeBtn"].Show()
	else:
		self.__children["backBtn"].Hide()
		self.__children["nextBtn"].Hide()
		self.__children["eyeBtn"].Hide()


func OnMouseWheel(length):
	var p = self.__children["parent"].get_ref()
	if p != null:
		return p.OnMouseWheel(length)
	return false
