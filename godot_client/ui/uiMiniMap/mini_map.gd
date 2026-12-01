extends "res://ui/ui/script_window.gd"
## Port of `MiniMap` from `client/root/uiminimap.py:197`.

const MapTextToolTip = preload("res://ui/uiMiniMap/map_text_tool_tip.gd")
const AtlasWindowClass = preload("res://ui/uiMiniMap/atlas_window.gd")

const CANNOT_SEE_INFO_MAP_DICT = {
	"metin2_map_monkeydungeon": false,
	"metin2_map_monkeydungeon_02": false,
	"metin2_map_monkeydungeon_03": false,
}

var renderInfo = 0
var positionInfo = 0
var observerCount = 0
var clockcerberus = 0

var OpenWindow = 0
var CloseWindow = 0
var MiniMapWindow = 0
var ScaleUpButton = 0
var ScaleDownButton = 0
var MiniMapHideButton = 0
var MiniMapShowButton = 0
var AtlasShowButton = 0
var BiologButton = 0
var DailyButton = 0
var RankingButton = null
var wndRanking = null
var InGameEventButton = 0

var tooltipMiniMapOpen = null
var tooltipMiniMapClose = null
var tooltipScaleUp = null
var tooltipScaleDown = null
var tooltipAtlasOpen = null
var tooltipBiolog = null
var tooltipDaily = null
var tooltipInfo = null
var serverInfo = null
var interface = null

var AtlasWindow = null
var mapName = ""
var isLoaded = 0
var canSeeInfo = true
var imprisonmentDuration = 0
var imprisonmentEndTime = 0
var imprisonmentEndTimeText = ""


# uiminimap.py:205 __init__
func _init() -> void:
	super._init()
	__Initialize()

	miniMap.Create()
	miniMap.SetScale(2.0)

	AtlasWindow = AtlasWindowClass.new()
	AtlasWindow.LoadWindow()
	AtlasWindow.Hide()

	tooltipMiniMapOpen = MapTextToolTip.new()
	tooltipMiniMapOpen.SetText(localeInfo.Get("MINIMAP"))
	tooltipMiniMapOpen.Show()
	tooltipMiniMapClose = MapTextToolTip.new()
	tooltipMiniMapClose.SetText(localeInfo.Get("UI_CLOSE"))
	tooltipMiniMapClose.Show()
	tooltipScaleUp = MapTextToolTip.new()
	tooltipScaleUp.SetText(localeInfo.Get("MINIMAP_INC_SCALE"))
	tooltipScaleUp.Show()
	tooltipScaleDown = MapTextToolTip.new()
	tooltipScaleDown.SetText(localeInfo.Get("MINIMAP_DEC_SCALE"))
	tooltipScaleDown.Show()
	tooltipAtlasOpen = MapTextToolTip.new()
	tooltipAtlasOpen.SetText(localeInfo.Get("MINIMAP_SHOW_AREAMAP"))
	tooltipAtlasOpen.Show()
	tooltipBiolog = MapTextToolTip.new()
	tooltipBiolog.SetText(localeInfo.Get("BIOLOG_MINIMAP_TOOLTIP"))
	tooltipBiolog.Show()
	tooltipDaily = MapTextToolTip.new()
	tooltipDaily.SetText("Daily Gift")
	tooltipDaily.Show()
	tooltipInfo = MapTextToolTip.new()
	tooltipInfo.Show()

	if miniMap.IsAtlas():
		tooltipAtlasOpen.SetText(localeInfo.Get("MINIMAP_SHOW_AREAMAP"))
	else:
		tooltipAtlasOpen.SetText(localeInfo.Get("MINIMAP_CAN_NOT_SHOW_AREAMAP"))

	mapName = ""
	isLoaded = 0
	canSeeInfo = true
	imprisonmentDuration = 0
	imprisonmentEndTime = 0
	imprisonmentEndTimeText = ""


# uiminimap.py:260 __del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		miniMap.Destroy()
		interface = null


# uiminimap.py:265 __Initialize
func __Initialize():
	renderInfo = 0
	positionInfo = 0
	observerCount = 0
	clockcerberus = 0
	OpenWindow = 0
	CloseWindow = 0
	ScaleUpButton = 0
	ScaleDownButton = 0
	MiniMapHideButton = 0
	MiniMapShowButton = 0
	AtlasShowButton = 0
	BiologButton = 0
	DailyButton = 0
	tooltipMiniMapOpen = null
	tooltipMiniMapClose = null
	tooltipScaleUp = null
	tooltipScaleDown = null
	tooltipAtlasOpen = null
	tooltipBiolog = null
	tooltipDaily = null
	tooltipInfo = null
	serverInfo = null
	if app.ENABLE_EVENT_MANAGER:
		InGameEventButton = 0
	interface = null


# uiminimap.py:293 SetMapName
func SetMapName(pMapName):
	mapName = pMapName
	AtlasWindow.SetMapName(pMapName)

	if CANNOT_SEE_INFO_MAP_DICT.has(pMapName):
		canSeeInfo = false
		HideMiniMap()
		tooltipMiniMapOpen.SetText(localeInfo.Get("MINIMAP_CANNOT_SEE"))
	else:
		canSeeInfo = true
		ShowMiniMap()
		tooltipMiniMapOpen.SetText(localeInfo.Get("MINIMAP"))


# uiminimap.py:307 SetImprisonmentDuration
func SetImprisonmentDuration(duration):
	imprisonmentDuration = duration
	imprisonmentEndTime = app.GetGlobalTimeStamp() + duration
	__UpdateImprisonmentDurationText()


# uiminimap.py:313 __UpdateImprisonmentDurationText
func __UpdateImprisonmentDurationText():
	var restTime = maxi(imprisonmentEndTime - app.GetGlobalTimeStamp(), 0)
	var endText = localeInfo.SecondToDHM(restTime)
	if endText != imprisonmentEndTimeText:
		imprisonmentEndTimeText = endText
		serverInfo.SetText("%s: %s" % [uiScriptLocale.Get("AUTOBAN_QUIZ_REST_TIME"), imprisonmentEndTimeText])


# uiminimap.py:322 Show
func Show():
	__LoadWindow()
	super.Show()


# uiminimap.py:327 __LoadWindow
func __LoadWindow():
	if isLoaded == 1:
		return
	isLoaded = 1

	var pyScrLoader = ui.UILayoutLoader.new()
	if localeInfo.IsARABIC():
		pyScrLoader.LoadScriptFile(self, str(uiScriptLocale.Get("LOCALE_UISCRIPT_PATH")) + "Minimap.py")
	else:
		pyScrLoader.LoadScriptFile(self, "UIScript/MiniMap.py")

	OpenWindow = GetChild("OpenWindow")
	MiniMapWindow = GetChild("MiniMapWindow")
	ScaleUpButton = GetChild("ScaleUpButton")
	ScaleDownButton = GetChild("ScaleDownButton")
	MiniMapHideButton = GetChild("MiniMapHideButton")
	AtlasShowButton = GetChild("AtlasShowButton")
	CloseWindow = GetChild("CloseWindow")
	MiniMapShowButton = GetChild("MiniMapShowButton")
	positionInfo = GetChild("PositionInfo")
	clockcerberus = GetChild("ClockCERBERUS")
	observerCount = GetChild("ObserverCount")
	renderInfo = GetChild("RenderInfo")
	serverInfo = GetChild("ServerInfo")
	if app.ENABLE_EVENT_MANAGER:
		InGameEventButton = GetChild("InGameEventButton")
		InGameEventButton.SetEvent(Callable(self, "ToggleInGameEvent"))
	RankingButton = GetChild("rankButton")
	wndRanking = uiRanking.Rank.new()
	wndRanking.Hide()

	if IsChild("dungeon_info"):
		if app.__DUNGEON_INFO__:
			GetChild("dungeon_info").SetEvent(Callable(self, "__OpenDungeonInfo"))
		else:
			GetChild("dungeon_info").Hide()

	BiologButton = GetChild("butonbio")
	DailyButton = GetChild("butondaily")
	RankingButton.SetEvent(Callable(self, "__ToggleRanking"))

	if constInfo.MINIMAP_POSITIONINFO_ENABLE == 0:
		positionInfo.Hide()

	if constInfo.MINIMAP_CLOCKCERBERUS_ENABLE == 1:
		clockcerberus.Show()

	serverInfo.SetText(net.GetServerInfo())
	ScaleUpButton.SetEvent(Callable(self, "ScaleUp"))
	ScaleDownButton.SetEvent(Callable(self, "ScaleDown"))
	MiniMapHideButton.SetEvent(Callable(self, "HideMiniMap"))
	MiniMapShowButton.SetEvent(Callable(self, "ShowMiniMap"))

	if miniMap.IsAtlas():
		AtlasShowButton.SetEvent(Callable(self, "ToggleAtlasWindow"))

	var bpos = MiniMapShowButton.GetGlobalPosition()
	tooltipMiniMapOpen.SetTooltipPosition(bpos[0], bpos[1])

	bpos = MiniMapHideButton.GetGlobalPosition()
	tooltipMiniMapClose.SetTooltipPosition(bpos[0], bpos[1])

	bpos = ScaleUpButton.GetGlobalPosition()
	tooltipScaleUp.SetTooltipPosition(bpos[0], bpos[1])

	bpos = ScaleDownButton.GetGlobalPosition()
	tooltipScaleDown.SetTooltipPosition(bpos[0], bpos[1])

	bpos = AtlasShowButton.GetGlobalPosition()
	tooltipAtlasOpen.SetTooltipPosition(bpos[0], bpos[1])

	bpos = BiologButton.GetGlobalPosition()
	tooltipBiolog.SetTooltipPosition(bpos[0], bpos[1])

	bpos = DailyButton.GetGlobalPosition()
	tooltipDaily.SetTooltipPosition(bpos[0], bpos[1])

	ShowMiniMap()


# uiminimap.py:416 Destroy
func Destroy():
	HideMiniMap()
	Hide()
	if AtlasWindow != null:
		AtlasWindow.Destroy()
		AtlasWindow = null
	if wndRanking != null:
		wndRanking.Destroy()
		wndRanking = null
	RankingButton = null
	ClearDictionary()
	__Initialize()
	if hWnd != null:
		wndMgr.Destroy(hWnd)
		hWnd = null

# uiminimap.py:428 RankGlobalRefresh
func RankGlobalRefresh():
	if wndRanking != null:
		wndRanking.Refresh()


# uiminimap.py:432 __ToggleRanking
func __ToggleRanking():
	if wndRanking == null:
		return
	if wndRanking.IsShow():
		wndRanking.Hide()
	else:
		wndRanking.Show()


# uiminimap.py:439 __OpenDungeonInfo
func __OpenDungeonInfo():
	var iface = constInfo.GetInterfaceInstance()
	if iface != null:
		iface.OpenDungeonInfo()


# uiminimap.py:444 UpdateObserverCount
func UpdateObserverCount(count):
	if count > 0:
		observerCount.Show()
	elif count <= 0:
		observerCount.Hide()
	observerCount.SetText(localeInfo.Get("MINIMAP_OBSERVER_COUNT") % count)


# uiminimap.py:452 OnUpdate
func OnUpdate():
	var pos = player.GetMainCharacterPosition()
	var x = pos[0]
	var y = pos[1]
	miniMap.Update(x, y)

	positionInfo.SetText("(%.0f, %.0f)" % [x / 100.0, y / 100.0])
	var dt = Time.get_datetime_dict_from_system()
	clockcerberus.SetText("[%02d:%02d:%02d - %02d/%02d/%02d]" % [dt["hour"], dt["minute"], dt["second"], dt["month"], dt["day"], dt["year"] % 100])

	var nRenderFPS = app.GetRenderFPS()
	var nRenderUFPS = app.GetUpdateFPS()
	renderInfo.SetText("RFPS: %3d UFPS: %3d" % [nRenderFPS, nRenderUFPS])

	if tooltipInfo != null:
		if MiniMapWindow.IsIn():
			var mpos = wndMgr.GetMousePosition()
			var mouseX = mpos[0]
			var mouseY = mpos[1]
			var info = miniMap.GetInfo(mouseX, mouseY)
			var bFind = info[0]
			var sName = info[1]
			var iPosX = info[2]
			var iPosY = info[3]
			var dwTextColor = info[4]
			if bFind == 0:
				tooltipInfo.Hide()
			elif not canSeeInfo:
				tooltipInfo.SetText("%s(%s)" % [sName, localeInfo.Get("UI_POS_UNKNOWN")])
				tooltipInfo.SetTooltipPosition(mouseX - 5, mouseY)
				tooltipInfo.SetTextColor(dwTextColor)
				tooltipInfo.Show()
			else:
				if localeInfo.IsARABIC() and len(sName) > 0:
					tooltipInfo.SetText("(%s)%d, %d" % [sName, iPosX, iPosY])
				else:
					tooltipInfo.SetText("%s(%d, %d)" % [sName, iPosX, iPosY])
				tooltipInfo.SetTooltipPosition(mouseX - 5, mouseY)
				tooltipInfo.SetTextColor(dwTextColor)
				tooltipInfo.Show()
		else:
			tooltipInfo.Hide()

		if imprisonmentDuration:
			__UpdateImprisonmentDurationText()

	if MiniMapShowButton.IsIn():
		tooltipMiniMapOpen.Show()
	else:
		tooltipMiniMapOpen.Hide()

	if MiniMapHideButton.IsIn():
		tooltipMiniMapClose.Show()
	else:
		tooltipMiniMapClose.Hide()

	if ScaleUpButton.IsIn():
		tooltipScaleUp.Show()
	else:
		tooltipScaleUp.Hide()

	if ScaleDownButton.IsIn():
		tooltipScaleDown.Show()
	else:
		tooltipScaleDown.Hide()

	if BiologButton.IsIn():
		tooltipBiolog.Show()
	else:
		tooltipBiolog.Hide()

	if DailyButton.IsIn():
		tooltipDaily.Show()
	else:
		tooltipDaily.Hide()

	if AtlasShowButton.IsIn():
		tooltipAtlasOpen.Show()
	else:
		tooltipAtlasOpen.Hide()


# uiminimap.py:529 OnRender
func OnRender():
	var pos = GetGlobalPosition()
	miniMap.Render(float(pos[0]) + 4.0, float(pos[1]) + 5.0)


# uiminimap.py:535 Close
func Close():
	HideMiniMap()


# uiminimap.py:538 HideMiniMap
func HideMiniMap():
	miniMap.Hide()
	if not UiUtil.eq(OpenWindow, 0) and OpenWindow != null:
		OpenWindow.Hide()
	if not UiUtil.eq(CloseWindow, 0) and CloseWindow != null:
		CloseWindow.Show()


# uiminimap.py:543 ShowMiniMap
func ShowMiniMap():
	if not canSeeInfo:
		return
	miniMap.Show()
	if not UiUtil.eq(OpenWindow, 0) and OpenWindow != null:
		OpenWindow.Show()
	if not UiUtil.eq(CloseWindow, 0) and CloseWindow != null:
		CloseWindow.Hide()


# uiminimap.py:551 isShowMiniMap
func isShowMiniMap():
	return miniMap.isShow()


# uiminimap.py:554 ScaleUp
func ScaleUp():
	miniMap.ScaleUp()


# uiminimap.py:557 ScaleDown
func ScaleDown():
	miniMap.ScaleDown()


# uiminimap.py:560 ShowAtlas
func ShowAtlas():
	if not miniMap.IsAtlas():
		return
	if not AtlasWindow.IsShow():
		AtlasWindow.Show()


# uiminimap.py:566 ToggleAtlasWindow
func ToggleAtlasWindow():
	if not miniMap.IsAtlas():
		return
	if AtlasWindow.IsShow():
		AtlasWindow.Hide()
	else:
		AtlasWindow.Show()


# uiminimap.py:575 RefreshServerInfo
func RefreshServerInfo():
	serverInfo.SetText(net.GetServerInfo())


# uiminimap.py:582 ToggleInGameEvent
func ToggleInGameEvent():
	var iface = interface.get_ref() if interface is WeakRef else interface
	if iface != null:
		iface.ToggleInGameEvent()


# uiminimap.py:585 ShowDungeonInfo
func ShowDungeonInfo():
	var iface = interface.get_ref() if interface is WeakRef else interface
	if iface != null:
		iface.ToggleDungeonInfoWindow()


# uiminimap.py:588 BindInterfaceClass
func BindInterfaceClass(pInterface):
	interface = weakref(pInterface)
