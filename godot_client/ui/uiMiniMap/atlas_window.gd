extends "res://ui/ui/script_window.gd"
## Port of `AtlasWindow` from `client/root/uiminimap.py:48`.

const MapTextToolTip = preload("res://ui/uiMiniMap/map_text_tool_tip.gd")


# uiminimap.py:50 AtlasRenderer
class AtlasRenderer extends "res://ui/ui/window.gd":
	func _init() -> void:
		super._init()
		AddFlag("not_pick")

	func OnUpdate():
		miniMap.UpdateAtlas()

	func OnRender():
		var pos = GetGlobalPosition()
		miniMap.RenderAtlas(float(pos[0]), float(pos[1]))

	func HideAtlas():
		miniMap.HideAtlas()

	func ShowAtlas():
		miniMap.ShowAtlas()


var tooltipInfo = null
var infoGuildMark = null
var AtlasMainWindow = null
var mapName = ""
var board = 0
var tooltipAtlasClose = 0


# uiminimap.py:70 __init__
func _init() -> void:
	tooltipInfo = MapTextToolTip.new()
	tooltipInfo.Hide()
	infoGuildMark = ui.MarkBox.new()
	infoGuildMark.Hide()
	AtlasMainWindow = null
	mapName = ""
	board = 0
	super._init()


# uiminimap.py:84 SetMapName
func SetMapName(pMapName):
	if 949 == app.GetDefaultCodePage():
		var zoneDict = localeInfo.Get("MINIMAP_ZONE_NAME_DICT")
		if zoneDict is Dictionary and zoneDict.has(pMapName):
			board.SetTitleName(zoneDict[pMapName])


# uiminimap.py:91 LoadWindow
func LoadWindow():
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(self, "UIScript/AtlasWindow.py")
	board = GetChild("board")

	AtlasMainWindow = AtlasRenderer.new()
	board.SetCloseEvent(Callable(self, "Hide"))
	AtlasMainWindow.SetParent(board)
	AtlasMainWindow.SetPosition(7, 30)
	tooltipInfo.SetParent(board)
	infoGuildMark.SetParent(board)
	SetPosition(wndMgr.GetScreenWidth() - 136 - 256 - 10, 0)
	Hide()

	miniMap.RegisterAtlasWindow(self)


# uiminimap.py:117 Destroy
func Destroy():
	miniMap.UnregisterAtlasWindow()
	ClearDictionary()
	AtlasMainWindow = null
	tooltipAtlasClose = 0
	tooltipInfo = null
	infoGuildMark = null
	board = null


# uiminimap.py:126 OnUpdate
func OnUpdate():
	if tooltipInfo == null:
		return
	if infoGuildMark == null:
		return

	infoGuildMark.Hide()
	tooltipInfo.Hide()

	if not board.IsIn():
		return

	var mpos = wndMgr.GetMousePosition()
	var mouseX = mpos[0]
	var mouseY = mpos[1]
	var info = miniMap.GetAtlasInfo(mouseX, mouseY)
	var bFind = info[0]
	var sName = info[1]
	var iPosX = info[2]
	var iPosY = info[3]
	var dwTextColor = info[4]
	var dwGuildID = info[5]

	if not bFind:
		return

	if "empty_guild_area" == sName:
		sName = localeInfo.Get("GUILD_EMPTY_AREA")

	if localeInfo.IsARABIC() and len(sName) > 0:
		tooltipInfo.SetText("(%s)%d, %d" % [sName, iPosX, iPosY])
	else:
		tooltipInfo.SetText("%s(%d, %d)" % [sName, iPosX, iPosY])

	var gpos = GetGlobalPosition()
	var x = gpos[0]
	var y = gpos[1]
	tooltipInfo.SetTooltipPosition(mouseX - x, mouseY - y)
	tooltipInfo.SetTextColor(dwTextColor)
	tooltipInfo.Show()
	tooltipInfo.SetTop()

	if 0 != dwGuildID:
		var tsz = tooltipInfo.GetTextSize()
		infoGuildMark.SetIndex(dwGuildID)
		infoGuildMark.SetPosition(mouseX - x - tsz[0] - 18 - 5, mouseY - y)
		infoGuildMark.Show()


# uiminimap.py:166 Hide
func Hide():
	if AtlasMainWindow != null:
		AtlasMainWindow.HideAtlas()
		AtlasMainWindow.Hide()
	super.Hide()


# uiminimap.py:172 Show
func Show():
	if AtlasMainWindow != null:
		var asz = miniMap.GetAtlasSize()
		var bGet = asz[0]
		var iSizeX = asz[1]
		var iSizeY = asz[2]
		if bGet:
			SetSize(iSizeX + 15, iSizeY + 38)
			if localeInfo.IsARABIC():
				board.SetPosition(iSizeX + 15, 0)
			board.SetSize(iSizeX + 15, iSizeY + 38)
			AtlasMainWindow.ShowAtlas()
			AtlasMainWindow.Show()
	super.Show()


# uiminimap.py:187 SetCenterPositionAdjust
func SetCenterPositionAdjust(x, y):
	SetPosition((wndMgr.GetScreenWidth() - GetWidth()) / 2 + x, (wndMgr.GetScreenHeight() - GetHeight()) / 2 + y)


# uiminimap.py:190 OnPressEscapeKey
func OnPressEscapeKey():
	Hide()
	return true
