# Port of `client/root/uiguild.py` class `BuildGuildBuildingWindow` (line 2034).
extends "res://ui/ui/script_window.gd"

const MODE_VIEW = 0
const MODE_POSITIONING = 1
const MODE_PREVIEW = 2
const BUILDING_ALPHA = 0.55
const START_INSTANCE_INDEX = 123450

const MATERIAL_STONE_INDEX = 0
const MATERIAL_LOG_INDEX = 1
const MATERIAL_PLYWOOD_INDEX = 2
const MATERIAL_STONE_ID = 90010
const MATERIAL_LOG_ID = 90011
const MATERIAL_PLYWOOD_ID = 90012

static var GUILD_CATEGORY_LIST = []
static var ENABLE_COLOR = 0
static var DISABLE_COLOR = 0
static var _statics_ready = false

var board = null
var categoryList = null
var buildingList = null
var listScrollBar = null
var positionButton = null
var previewButton = null
var posValueX = null
var posValueY = null
var ctrlRotationX = null
var ctrlRotationY = null
var ctrlRotationZ = null
var buildingPriceValue = null
var buildingMaterialStoneValue = null
var buildingMaterialLogValue = null
var buildingMaterialPlywoodValue = null

var closeEvent = null
var popup = null
var mode = MODE_VIEW
var race = 0
var type = null
var x = 0.0
var y = 0.0
var z = 0.0
var rot_x = 0.0
var rot_y = 0.0
var rot_z = 0.0
var rot_x_limit = 0.0
var rot_y_limit = 0.0
var rot_z_limit = 0.0
var needMoney = 0
var needStoneCount = 0
var needLogCount = 0
var needPlywoodCount = 0

var sxPos = 0.0
var syPos = 0.0
var eyPos = 0.0

var indexList = []
var raceList = []
var posList = []
var rotList = []


static func _ensure_statics():
	if _statics_ready:
		return
	_statics_ready = true
	var hq = localeInfo.Get("GUILD_HEADQUARTER")
	var fac = localeInfo.Get("GUILD_FACILITY")
	var obj = localeInfo.Get("GUILD_OBJECT")
	GUILD_CATEGORY_LIST = [
		["HEADQUARTER", hq if hq else "Main Building"],
		["FACILITY", fac if fac else "Facility"],
		["OBJECT", obj if obj else "Object"],
	]
	ENABLE_COLOR = grp.GenerateColor(0.7607, 0.7607, 0.7607, 1.0)
	DISABLE_COLOR = grp.GenerateColor(0.9, 0.4745, 0.4627, 1.0)


# uiguild.py:2068 BuildGuildBuildingWindow.__init__
func _init():
	_ensure_statics()
	super._init()
	self.__LoadWindow()

	self.closeEvent = null
	self.popup = null
	self.mode = MODE_VIEW
	self.race = 0
	self.type = null
	self.x = 0.0
	self.y = 0.0
	self.z = 0.0
	self.rot_x = 0.0
	self.rot_y = 0.0
	self.rot_z = 0.0
	self.rot_x_limit = 0.0
	self.rot_y_limit = 0.0
	self.rot_z_limit = 0.0
	self.needMoney = 0
	self.needStoneCount = 0
	self.needLogCount = 0
	self.needPlywoodCount = 0

	self.indexList = []
	self.raceList = []
	self.posList = []
	self.rotList = []

	var index = 0
	for category in GUILD_CATEGORY_LIST:
		self.categoryList.InsertItem(index, category[1])
		index += 1


# uiguild.py:2105 BuildGuildBuildingWindow.__LoadWindow
func __LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	if localeInfo.IsARABIC():
		pyScrLoader.LoadScriptFile(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "buildguildbuildingwindow.py")
	elif localeInfo.IsVIETNAM():
		pyScrLoader.LoadScriptFile(self, uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "buildguildbuildingwindow.py")
	else:
		pyScrLoader.LoadScriptFile(self, "uiscript/buildguildbuildingwindow.py")

	self.board = self.GetChild("Board")
	self.categoryList = self.GetChild("CategoryList")
	self.buildingList = self.GetChild("BuildingList")
	self.listScrollBar = self.GetChild("ListScrollBar")
	self.positionButton = self.GetChild("PositionButton")
	self.previewButton = self.GetChild("PreviewButton")
	self.posValueX = self.GetChild("BuildingPositionXValue")
	self.posValueY = self.GetChild("BuildingPositionYValue")
	self.ctrlRotationX = self.GetChild("BuildingRotationX")
	self.ctrlRotationY = self.GetChild("BuildingRotationY")
	self.ctrlRotationZ = self.GetChild("BuildingRotationZ")
	self.buildingPriceValue = self.GetChild("BuildingPriceValue")
	self.buildingMaterialStoneValue = self.GetChild("BuildingMaterialStoneValue")
	self.buildingMaterialLogValue = self.GetChild("BuildingMaterialLogValue")
	self.buildingMaterialPlywoodValue = self.GetChild("BuildingMaterialPlywoodValue")

	self.positionButton.SetEvent(self.__OnSelectPositioningMode)
	self.previewButton.SetToggleDownEvent(self.__OnEnterPreviewMode)
	self.previewButton.SetToggleUpEvent(self.__OnLeavePreviewMode)
	self.ctrlRotationX.SetEvent(self.__OnChangeRotation)
	self.ctrlRotationY.SetEvent(self.__OnChangeRotation)
	self.ctrlRotationZ.SetEvent(self.__OnChangeRotation)
	self.listScrollBar.SetScrollEvent(self.__OnScrollBuildingList)

	self.GetChild("CategoryList").SetEvent(self.__OnSelectCategory)
	self.GetChild("BuildingList").SetEvent(self.__OnSelectBuilding)
	self.GetChild("AcceptButton").SetEvent(self.Build)
	self.GetChild("CancelButton").SetEvent(self.Close)
	self.board.SetCloseEvent(self.Close)


# uiguild.py:2155 BuildGuildBuildingWindow.__CreateWallBlock
func __CreateWallBlock(obj_race, bx, by, rot = 0.0):
	var idx = START_INSTANCE_INDEX + len(self.indexList)
	self.indexList.append(idx)
	self.raceList.append(obj_race)
	self.posList.append([bx, by])
	self.rotList.append(rot)
	chr.CreateInstance(idx)
	chr.SelectInstance(idx)
	chr.SetVirtualID(idx)
	chr.SetInstanceType(chr.INSTANCE_TYPE_OBJECT)

	chr.SetRace(obj_race)
	chr.SetArmor(0)
	chr.Refresh()
	chr.SetLoopMotion(chr.MOTION_WAIT)
	chr.SetBlendRenderMode(idx, BUILDING_ALPHA)
	chr.SetRotationAll(0.0, 0.0, rot)

	self.ctrlRotationX.SetSliderPos(0.5)
	self.ctrlRotationY.SetSliderPos(0.5)
	self.ctrlRotationZ.SetSliderPos(0.5)


# uiguild.py:2177 BuildGuildBuildingWindow.__GetObjectSize
func __GetObjectSize(obj_race):
	var idx = START_INSTANCE_INDEX + 1000
	chr.CreateInstance(idx)
	chr.SelectInstance(idx)
	chr.SetVirtualID(idx)
	chr.SetInstanceType(chr.INSTANCE_TYPE_OBJECT)

	chr.SetRace(obj_race)
	chr.SetArmor(0)
	chr.Refresh()
	chr.SetLoopMotion(chr.MOTION_WAIT)
	var bbox = chr.GetBoundBoxOnlyXY(idx)
	chr.DeleteInstance(idx)
	return bbox


# uiguild.py:2192 BuildGuildBuildingWindow.__GetBuildInPosition
func __GetBuildInPosition():
	var zList = []
	zList.append(background.GetHeight(self.x + self.sxPos, self.y + self.syPos))
	zList.append(background.GetHeight(self.x + self.sxPos, self.y + self.eyPos))
	zList.append(background.GetHeight(self.x + self.exPos, self.y + self.syPos))
	zList.append(background.GetHeight(self.x + self.exPos, self.y + self.eyPos))
	zList.append(background.GetHeight(self.x + (self.exPos + self.sxPos) / 2.0, self.y + (self.eyPos + self.syPos) / 2.0))
	zList.sort()
	return zList[3]


# uiguild.py:2203 BuildGuildBuildingWindow.__CreateBuildInInstance
func __CreateBuildInInstance(obj_race):
	self.__DeleteInstance()

	var object_base = obj_race - (obj_race % 10)
	var door = self.__GetObjectSize(object_base + 4)
	var corner = self.__GetObjectSize(object_base + 1)
	var line = self.__GetObjectSize(object_base + 2)
	var door_minX = door[0]
	var door_maxX = door[2]
	var corner_minX = corner[0]
	var corner_maxY = corner[3]
	var line_minX = line[0]
	var line_maxX = line[2]

	var line_width = line_maxX - line_minX
	var line_width_half = line_width / 2.0

	const X_SIZE_STEP = 4
	const Y_SIZE_STEP = 8
	self.sxPos = door_maxX - corner_minX + (line_width_half * X_SIZE_STEP)
	self.exPos = -self.sxPos
	self.syPos = 0.0
	self.eyPos = -(corner_maxY * 2.0 + line_width * Y_SIZE_STEP)

	self.__CreateWallBlock(object_base + 4, 0.0, self.syPos)
	self.__CreateWallBlock(object_base + 1, self.sxPos, self.syPos)
	self.__CreateWallBlock(object_base + 1, self.exPos, self.syPos, 270.0)
	self.__CreateWallBlock(object_base + 1, self.sxPos, self.eyPos, 90.0)
	self.__CreateWallBlock(object_base + 1, self.exPos, self.eyPos, 180.0)

	var lineBlock = object_base + 2
	var line_startX = -door_maxX - line_minX - (line_width_half * X_SIZE_STEP)
	self.__CreateWallBlock(lineBlock, line_startX, self.eyPos)
	self.__CreateWallBlock(lineBlock, line_startX + line_width * 1, self.eyPos)
	self.__CreateWallBlock(lineBlock, line_startX + line_width * 2, self.eyPos)
	self.__CreateWallBlock(lineBlock, line_startX + line_width * 3, self.eyPos)
	for i in range(X_SIZE_STEP):
		self.__CreateWallBlock(lineBlock, line_startX + line_width * (3 + i + 1), self.eyPos)
	for i in range(X_SIZE_STEP / 2):
		self.__CreateWallBlock(lineBlock, door_minX - line_maxX - line_width * i, self.syPos)
		self.__CreateWallBlock(lineBlock, door_maxX - line_minX + line_width * i, self.syPos)
	for i in range(Y_SIZE_STEP):
		self.__CreateWallBlock(lineBlock, self.sxPos, line_minX + corner_minX - line_width * i, 90.0)
		self.__CreateWallBlock(lineBlock, self.exPos, line_minX + corner_minX - line_width * i, 90.0)

	self.SetBuildingPosition(int(self.x), int(self.y), self.__GetBuildInPosition())


# uiguild.py:2256 BuildGuildBuildingWindow.__DeleteInstance
func __DeleteInstance():
	if len(self.indexList) == 0:
		return
	for idx in self.indexList:
		chr.DeleteInstance(idx)
	self.indexList = []
	self.raceList = []
	self.posList = []
	self.rotList = []


# uiguild.py:2268 BuildGuildBuildingWindow.__CreateInstance
func __CreateInstance(obj_race):
	self.__DeleteInstance()
	self.race = obj_race

	var idx = START_INSTANCE_INDEX
	self.indexList.append(idx)
	self.posList.append([0, 0])
	self.rotList.append(0)

	chr.CreateInstance(idx)
	chr.SelectInstance(idx)
	chr.SetVirtualID(idx)
	chr.SetInstanceType(chr.INSTANCE_TYPE_OBJECT)

	chr.SetRace(obj_race)
	chr.SetArmor(0)
	chr.Refresh()
	chr.SetLoopMotion(chr.MOTION_WAIT)
	chr.SetBlendRenderMode(idx, BUILDING_ALPHA)

	self.SetBuildingPosition(int(self.x), int(self.y), 0)
	self.ctrlRotationX.SetSliderPos(0.5)
	self.ctrlRotationY.SetSliderPos(0.5)
	self.ctrlRotationZ.SetSliderPos(0.5)


# uiguild.py:2295 BuildGuildBuildingWindow.Build
func Build():
	if not self.__IsEnoughMoney():
		self.__PopupDialog(localeInfo.Get("GUILD_NOT_ENOUGH_MONEY"))
		return
	if not self.__IsEnoughMaterialStone():
		self.__PopupDialog(localeInfo.Get("GUILD_NOT_ENOUGH_MATERIAL"))
		return
	if not self.__IsEnoughMaterialLog():
		self.__PopupDialog(localeInfo.Get("GUILD_NOT_ENOUGH_MATERIAL"))
		return
	if not self.__IsEnoughMaterialPlywood():
		self.__PopupDialog(localeInfo.Get("GUILD_NOT_ENOUGH_MATERIAL"))
		return

	if "BUILDIN" == self.type:
		for i in range(len(self.raceList)):
			var obj_race = self.raceList[i]
			var pos = self.posList[i]
			var rot = self.rotList[i]
			net.SendChatPacket("/build c %d %d %d %d %d %d" % [obj_race, int(self.x + pos[0]), int(self.y + pos[1]), int(self.rot_x), int(self.rot_y), int(rot)])
	else:
		net.SendChatPacket("/build c %d %d %d %d %d %d" % [self.race, int(self.x), int(self.y), int(self.rot_x), int(self.rot_y), int(self.rot_z)])

	self.Close()


# uiguild.py:2323 BuildGuildBuildingWindow.Open
func Open():
	var pos = player.GetMainCharacterPosition()
	app.SetCameraSetting(int(pos[0]), int(-pos[1]), int(pos[2]), 3000, 0, 30)

	background.VisibleGuildArea()

	self.x = pos[0]
	self.y = pos[1]
	self.z = pos[2]
	self.categoryList.SelectItem(0)
	self.buildingList.SelectItem(0)
	self.SetTop()
	self.Show()
	self.__DisablePCBlocker()

	if debugInfo.IsDebugMode():
		self.categoryList.SelectItem(2)
		self.buildingList.SelectItem(0)


# uiguild.py:2343 BuildGuildBuildingWindow.Close
func Close():
	self.__DeleteInstance()
	background.DisableGuildArea()
	self.Hide()
	self.__OnClosePopupDialog()
	self.__EnablePCBlocker()
	self.__UnlockCameraMoving()
	if self.closeEvent:
		self.closeEvent.call()


# uiguild.py:2356 BuildGuildBuildingWindow.Destory
func Destory():
	self.Close()
	self.ClearDictionary()
	self.board = null
	self.categoryList = null
	self.buildingList = null
	self.listScrollBar = null
	self.positionButton = null
	self.previewButton = null
	self.posValueX = null
	self.posValueY = null
	self.ctrlRotationX = null
	self.ctrlRotationY = null
	self.ctrlRotationZ = null
	self.buildingPriceValue = null
	self.buildingMaterialStoneValue = null
	self.buildingMaterialLogValue = null
	self.buildingMaterialPlywoodValue = null
	self.closeEvent = null


# uiguild.py:2377 BuildGuildBuildingWindow.SetCloseEvent
func SetCloseEvent(ev):
	self.closeEvent = ev


# uiguild.py:2380 BuildGuildBuildingWindow.__PopupDialog
func __PopupDialog(text):
	var p = uiCommon.PopupDialog.new()
	p.SetText(text)
	p.SetAcceptEvent(self.__OnClosePopupDialog)
	p.Open()
	self.popup = p


# uiguild.py:2387 BuildGuildBuildingWindow.__OnClosePopupDialog
func __OnClosePopupDialog():
	self.popup = null


# uiguild.py:2390 BuildGuildBuildingWindow.__EnablePCBlocker
func __EnablePCBlocker():
	chr.SetInstanceType(chr.INSTANCE_TYPE_BUILDING)
	for idx in self.indexList:
		chr.SetBlendRenderMode(idx, 1.0)


# uiguild.py:2397 BuildGuildBuildingWindow.__DisablePCBlocker
func __DisablePCBlocker():
	chr.SetInstanceType(chr.INSTANCE_TYPE_OBJECT)
	for idx in self.indexList:
		chr.SetBlendRenderMode(idx, BUILDING_ALPHA)


# uiguild.py:2404 BuildGuildBuildingWindow.__OnSelectPositioningMode
func __OnSelectPositioningMode():
	if MODE_PREVIEW == self.mode:
		self.positionButton.SetUp()
		return
	self.mode = MODE_POSITIONING
	self.Hide()


# uiguild.py:2412 BuildGuildBuildingWindow.__OnEnterPreviewMode
func __OnEnterPreviewMode():
	if MODE_POSITIONING == self.mode:
		self.previewButton.SetUp()
		return
	self.mode = MODE_PREVIEW
	self.positionButton.SetUp()
	self.__UnlockCameraMoving()
	self.__EnablePCBlocker()


# uiguild.py:2423 BuildGuildBuildingWindow.__OnLeavePreviewMode
func __OnLeavePreviewMode():
	self.__RestoreViewMode()


# uiguild.py:2426 BuildGuildBuildingWindow.__RestoreViewMode
func __RestoreViewMode():
	self.__DisablePCBlocker()
	self.__LockCameraMoving()
	self.mode = MODE_VIEW
	self.positionButton.SetUp()
	self.previewButton.SetUp()


# uiguild.py:2433 BuildGuildBuildingWindow.__IsEnoughMoney
func __IsEnoughMoney():
	if app.IsEnableTestServerFlag():
		return true
	var curMoney = player.GetMoney()
	if curMoney < self.needMoney:
		return false
	return true


# uiguild.py:2443 BuildGuildBuildingWindow.__IsEnoughMaterialStone
func __IsEnoughMaterialStone():
	if app.IsEnableTestServerFlag():
		return true
	var curStoneCount = player.GetItemCountByVnum(MATERIAL_STONE_ID)
	if curStoneCount < self.needStoneCount:
		return false
	return true


# uiguild.py:2453 BuildGuildBuildingWindow.__IsEnoughMaterialLog
func __IsEnoughMaterialLog():
	if app.IsEnableTestServerFlag():
		return true
	var curLogCount = player.GetItemCountByVnum(MATERIAL_LOG_ID)
	if curLogCount < self.needLogCount:
		return false
	return true


# uiguild.py:2463 BuildGuildBuildingWindow.__IsEnoughMaterialPlywood
func __IsEnoughMaterialPlywood():
	if app.IsEnableTestServerFlag():
		return true
	var curPlywoodCount = player.GetItemCountByVnum(MATERIAL_PLYWOOD_ID)
	if curPlywoodCount < self.needPlywoodCount:
		return false
	return true


# uiguild.py:2473 BuildGuildBuildingWindow.__OnSelectCategory
func __OnSelectCategory(_key = null, _text = null):
	self.listScrollBar.SetPos(0.0)
	self.__RefreshItem()


# uiguild.py:2477 BuildGuildBuildingWindow.__SetBuildingData
func __SetBuildingData(data):
	var price_str = uiGuild.NumberToMoneyString(data["PRICE"])
	self.buildingPriceValue.SetText(price_str)

	self.needMoney = int(data["PRICE"])

	var materialList = data["MATERIAL"]
	self.needStoneCount = int(materialList[MATERIAL_STONE_INDEX])
	self.needLogCount = int(materialList[MATERIAL_LOG_INDEX])
	self.needPlywoodCount = int(materialList[MATERIAL_PLYWOOD_INDEX])

	if (localeInfo.IsEUROPE() and app.GetLocalePath() != "locale/ca") and (localeInfo.IsEUROPE() and app.GetLocalePath() != "locale/br"):
		self.buildingMaterialStoneValue.SetText(str(materialList[MATERIAL_STONE_INDEX]))
		self.buildingMaterialLogValue.SetText(str(materialList[MATERIAL_LOG_INDEX]))
		self.buildingMaterialPlywoodValue.SetText(str(materialList[MATERIAL_PLYWOOD_INDEX]))
	else:
		var tc = localeInfo.Get("THING_COUNT")
		self.buildingMaterialStoneValue.SetText(str(materialList[MATERIAL_STONE_INDEX]) + tc)
		self.buildingMaterialLogValue.SetText(str(materialList[MATERIAL_LOG_INDEX]) + tc)
		self.buildingMaterialPlywoodValue.SetText(str(materialList[MATERIAL_PLYWOOD_INDEX]) + tc)

	self.buildingPriceValue.SetPackedFontColor(ENABLE_COLOR if self.__IsEnoughMoney() else DISABLE_COLOR)
	self.buildingMaterialStoneValue.SetPackedFontColor(ENABLE_COLOR if self.__IsEnoughMaterialStone() else DISABLE_COLOR)
	self.buildingMaterialLogValue.SetPackedFontColor(ENABLE_COLOR if self.__IsEnoughMaterialLog() else DISABLE_COLOR)
	self.buildingMaterialPlywoodValue.SetPackedFontColor(ENABLE_COLOR if self.__IsEnoughMaterialPlywood() else DISABLE_COLOR)

	self.rot_x_limit = data["X_ROT_LIMIT"]
	self.rot_y_limit = data["Y_ROT_LIMIT"]
	self.rot_z_limit = data["Z_ROT_LIMIT"]
	self.ctrlRotationX.Enable()
	self.ctrlRotationY.Enable()
	self.ctrlRotationZ.Enable()
	if 0 == self.rot_x_limit:
		self.ctrlRotationX.Disable()
	if 0 == self.rot_y_limit:
		self.ctrlRotationY.Disable()
	if 0 == self.rot_z_limit:
		self.ctrlRotationZ.Disable()


# uiguild.py:2528 BuildGuildBuildingWindow.__OnSelectBuilding
func __OnSelectBuilding(_key = null, _text = null):
	var data_list = uiGuild.BUILDING_DATA_LIST
	var buildingIndex = self.buildingList.GetSelectedItem()
	if buildingIndex >= len(data_list):
		return

	var categoryIndex = self.categoryList.GetSelectedItem()
	if categoryIndex >= len(GUILD_CATEGORY_LIST):
		return
	var selectedType = GUILD_CATEGORY_LIST[categoryIndex][0]

	var index = 0
	for data in data_list:
		var btype = data["TYPE"]
		var vnum = data["VNUM"]
		if selectedType != btype:
			continue

		if index == buildingIndex:
			self.type = btype
			if "BUILDIN" == self.type:
				self.__CreateBuildInInstance(vnum)
			else:
				self.__CreateInstance(vnum)
			self.__SetBuildingData(data)

		index += 1


# uiguild.py:2556 BuildGuildBuildingWindow.__OnScrollBuildingList
func __OnScrollBuildingList():
	var viewItemCount = self.buildingList.GetViewItemCount()
	var itemCount = self.buildingList.GetItemCount()
	var pos = self.listScrollBar.GetPos() * (itemCount - viewItemCount)
	self.buildingList.SetBasePos(int(pos))


# uiguild.py:2562 BuildGuildBuildingWindow.__OnChangeRotation
func __OnChangeRotation():
	self.rot_x = self.ctrlRotationX.GetSliderPos() * self.rot_x_limit - self.rot_x_limit / 2.0
	self.rot_y = self.ctrlRotationY.GetSliderPos() * self.rot_y_limit - self.rot_y_limit / 2.0
	self.rot_z = fmod(self.ctrlRotationZ.GetSliderPos() * 360.0 + 180.0, 360.0)
	chr.SetRotationAll(self.rot_x, self.rot_y, self.rot_z)


# uiguild.py:2571 BuildGuildBuildingWindow.__LockCameraMoving
func __LockCameraMoving():
	app.SetCameraSetting(int(self.x), int(-self.y), int(self.z), 3000, 0, 30)


# uiguild.py:2574 BuildGuildBuildingWindow.__UnlockCameraMoving
func __UnlockCameraMoving():
	app.SetDefaultCamera()


# uiguild.py:2577 BuildGuildBuildingWindow.__RefreshItem
func __RefreshItem():
	self.buildingList.ClearItem()

	var categoryIndex = self.categoryList.GetSelectedItem()
	if categoryIndex >= len(GUILD_CATEGORY_LIST):
		return
	var selectedType = GUILD_CATEGORY_LIST[categoryIndex][0]

	var data_list = uiGuild.BUILDING_DATA_LIST
	var index = 0
	for data in data_list:
		if selectedType != data["TYPE"]:
			continue
		if data["SHOW"]:
			self.buildingList.InsertItem(index, data["LOCAL_NAME"])
		index += 1

	self.buildingList.SelectItem(0)

	if self.buildingList.GetItemCount() < self.buildingList.GetViewItemCount():
		self.buildingList.SetSize(120, self.buildingList.GetHeight())
		self.buildingList.LocateItem()
		self.listScrollBar.Hide()
	else:
		self.buildingList.SetSize(105, self.buildingList.GetHeight())
		self.buildingList.LocateItem()
		self.listScrollBar.Show()


# uiguild.py:2607 BuildGuildBuildingWindow.SettleCurrentPosition
func SettleCurrentPosition():
	var guildID = miniMap.GetGuildAreaID(self.x, self.y)

	if debugInfo.IsDebugMode():
		guildID = player.GetGuildID()

	if guildID != player.GetGuildID():
		return

	self.__RestoreViewMode()
	self.__LockCameraMoving()
	self.Show()


# uiguild.py:2621 BuildGuildBuildingWindow.SetBuildingPosition
func SetBuildingPosition(bx, by, bz):
	self.x = bx
	self.y = by
	self.posValueX.SetText(str(int(bx)))
	self.posValueY.SetText(str(int(by)))

	for i in range(len(self.indexList)):
		var idx = self.indexList[i]
		var pos = self.posList[i]
		chr.SelectInstance(idx)
		if 0 != bz:
			self.z = bz
			chr.SetPixelPosition(int(bx + pos[0]), int(by + pos[1]), int(bz))
		else:
			chr.SetPixelPosition(int(bx + pos[0]), int(by + pos[1]))


# uiguild.py:2638 BuildGuildBuildingWindow.IsPositioningMode
func IsPositioningMode():
	return MODE_POSITIONING == self.mode


# uiguild.py:2643 BuildGuildBuildingWindow.IsPreviewMode
func IsPreviewMode():
	return MODE_PREVIEW == self.mode


# uiguild.py:2648 BuildGuildBuildingWindow.OnPressEscapeKey
func OnPressEscapeKey():
	self.Close()
	return true
