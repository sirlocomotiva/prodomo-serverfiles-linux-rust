class_name uiDungeonTrack
## Port of `client/root/uidungeontrack.py` (godot_client/PORTING.md).

const LOG_UPDATE_TIME = 1 # uidungeontrack.py:10

const IMG_DIR = "scripts/design/dungeon_info/" # uidungeontrack.py:12
const BG_IMG_DIR = "scripts/design/dungeon_info/bg/" # uidungeontrack.py:14
const ICON_IMG_DIR = "scripts/design/dungeon_info/icons/" # uidungeontrack.py:15
const NOTIFICATIONS_IMG_DIR = "scripts/design/dungeon_info/notifications/" # uidungeontrack.py:16

const DungeonManager = preload("res://ui/uiDungeonTrack/dungeon_manager.gd") # uidungeontrack.py:118
const DungeonTrack = preload("res://ui/uiDungeonTrack/dungeon_track.gd") # uidungeontrack.py:186
const Dungeon = preload("res://ui/uiDungeonTrack/dungeon.gd") # uidungeontrack.py:545
const ScrollBarSpecial = preload("res://ui/uiDungeonTrack/scroll_bar_special.gd") # uidungeontrack.py:830
const MultiTextLine = preload("res://ui/uiDungeonTrack/multi_text_line.gd") # uidungeontrack.py:969
const LogWindow = preload("res://ui/uiDungeonTrack/log_window.gd") # uidungeontrack.py:1068

static var _dungeon_data: Dictionary = {}
static var dungeonData: Dictionary: # uidungeontrack.py:43
	get:
		if _dungeon_data.is_empty():
			_dungeon_data = {
				1093: GetCloneDungeonData({
					"name": localeInfo.Get("MAP_DEVILTOWER1"),
					"image": "deviltower_new.png",
					"levelrange": [40, 100],
					"group": false,
					"cooldown": 60 * 20,
					"ticket": [[30320, 1]],
					"server_shop_idx": 0,
					"listIndex": 0,
					"static_listIndex": 0,
					"whisper_info": true,
				}),
				2598: GetCloneDungeonData({
					"name": localeInfo.Get("MAP_DEVILCATACOMB"),
					"image": "devilcatacomb_new.png",
					"levelrange": [75, 105],
					"group": false,
					"cooldown": 60 * 60 * 1,
					"ticket": [[30319, 1]],
					"server_shop_idx": 0,
					"listIndex": 2,
					"static_listIndex": 2,
					"whisper_info": true,
				}),
				2092: GetCloneDungeonData({
					"name": nonplayer.GetMonsterName(2092),
					"image": "sd3_new.png",
					"levelrange": [60, 90],
					"group": false,
					"cooldown": 60 * 60 * 1,
					"ticket": [[30324, 1]],
					"server_shop_idx": 0,
					"listIndex": 3,
					"static_listIndex": 3,
					"whisper_info": true,
				}),
				2493: GetCloneDungeonData({
					"name": nonplayer.GetMonsterName(2493),
					"image": "dragon_lair.png",
					"levelrange": [75, 105],
					"group": false,
					"cooldown": 60 * 60 * 1,
					"ticket": [[30179, 1]],
					"server_shop_idx": 0,
					"listIndex": 4,
					"static_listIndex": 4,
					"whisper_info": true,
				}),
				6091: GetCloneDungeonData({
					"name": localeInfo.Get("MAP_N_FLAME_DUNGEON_01"),
					"image": "flame_dungeon.png",
					"levelrange": [95, 105],
					"group": false,
					"cooldown": 60 * 60 * 1 + 60 * 30,
					"ticket": [[71095, 1]],
					"server_shop_idx": 0,
					"listIndex": 6,
					"static_listIndex": 6,
					"whisper_info": true,
				}),
				6191: GetCloneDungeonData({
					"name": localeInfo.Get("MAP_N_SNOW_DUNGEON_01"),
					"image": "snow_dungeon.png",
					"levelrange": [95, 105],
					"group": false,
					"cooldown": 60 * 60 * 1 + 60 * 30,
					"ticket": [[71095, 1]],
					"server_shop_idx": 0,
					"listIndex": 7,
					"static_listIndex": 7,
					"whisper_info": true,
				}),
			}
		return _dungeon_data
	set(v):
		_dungeon_data = v

# uidungeontrack.py:18 GetCloneDungeonData
static func GetCloneDungeonData(infoDict: Dictionary) -> Dictionary:
	var _dict = {
		"name": "Unknown Dungeon",
		"image": "sd3_new.png",
		"levelrange": [0, 0],
		"group": false,
		"cooldown": 0,
		"ticket": [],
		"server_shop_idx": 0,
		"listIndex": 0,
		"static_listIndex": 0,
		"showStatus": true,
		"alarm": false,
		"server_cooldown": 0,
		"server_completed": 0,
		"server_fastest": 0,
		"server_damage": 0,
		"selected": true,
		"whisper_info": false,
	}
	for key in infoDict.keys():
		_dict[key] = infoDict[key]
	return _dict


# uidungeontrack.py:727 NumberToDecimalString
static func NumberToDecimalString(n) -> String:
	var s = str(int(n))
	var out = ""
	var count = 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and (count % 3) == 0:
			out = "." + out
		out = s[i] + out
		count += 1
	return out


# uidungeontrack.py:730 FormatTimeEx
static func FormatTimeEx(seconds) -> String:
	var secs = int(seconds)
	if secs <= 0:
		return str(localeInfo.Get("GUILDLAND_NOT"))
	var m = UiUtil.div(secs, 60)
	var s = UiUtil.mod(secs, 60)
	var h = UiUtil.div(m, 60)
	m = UiUtil.mod(m, 60)
	var d = UiUtil.div(h, 24)
	h = UiUtil.mod(h, 24)
	var text = ""
	if d > 0:
		text += "%d %s " % [d, str(localeInfo.Get("DAY"))]
	if h > 0:
		text += "%d %s " % [h, str(localeInfo.Get("HOUR"))]
	if m > 0:
		text += "%d %s " % [m, str(localeInfo.Get("MINUTE"))]
	if s > 0:
		text += "%d %s " % [s, str(localeInfo.Get("SECOND"))]
	return text.substr(0, text.length() - 1) if text.length() > 0 else str(localeInfo.Get("GUILDLAND_NOT"))


# uidungeontrack.py:747 FormatTime
static func FormatTime(seconds) -> String:
	var secs = int(seconds)
	if secs <= 0:
		return "00:00:00"
	var m = UiUtil.div(secs, 60)
	var s = UiUtil.mod(secs, 60)
	var h = UiUtil.div(m, 60)
	m = UiUtil.mod(m, 60)
	h = UiUtil.mod(h, 24)
	return "%02d:%02d:%02d" % [h, m, s]


# uidungeontrack.py:755 CreateWindow
static func CreateWindow(window, parent, windowPos, windowArgument = "", windowPositionRule = "", windowSize = [-1, -1], windowFontName = -1):
	window.SetParent(parent)
	window.SetPosition(windowPos[0], windowPos[1])
	if windowSize[0] != -1 or windowSize[1] != -1:
		window.SetSize(windowSize[0], windowSize[1])
	if windowPositionRule:
		var splitList = str(windowPositionRule).split(":")
		if splitList.size() == 2:
			var r_type = splitList[0]
			var mode = splitList[1]
			if r_type == "horizontal":
				if window is ui.TextLine_:
					if mode == "center":
						window.SetHorizontalAlignCenter()
					elif mode == "right":
						window.SetHorizontalAlignRight()
					elif mode == "left":
						window.SetHorizontalAlignLeft()
				else:
					if mode == "center":
						window.SetWindowHorizontalAlignCenter()
					elif mode == "right":
						window.SetWindowHorizontalAlignRight()
					elif mode == "left":
						window.SetWindowHorizontalAlignLeft()
			elif r_type == "vertical":
				if window is ui.TextLine_:
					if mode == "center":
						window.SetVerticalAlignCenter()
					elif mode == "top":
						window.SetVerticalAlignTop()
					elif mode == "bottom":
						window.SetVerticalAlignBottom()
				else:
					if mode == "top":
						window.SetWindowVerticalAlignTop()
					elif mode == "center":
						window.SetWindowVerticalAlignCenter()
					elif mode == "bottom":
						window.SetWindowVerticalAlignBottom()
	if windowArgument:
		if window is ui.TextLine_:
			if not UiUtil.eq(windowFontName, -1):
				window.SetFontName(windowFontName)
			window.SetText(windowArgument)
		elif window is ui.NumberLine:
			window.SetNumber(windowArgument)
		elif window is ui.ExpandedImageBox or window is ui.ImageBox:
			var img_arg = str(windowArgument)
			window.LoadImage(img_arg if img_arg.find("gr2") == -1 else "icon/item/27995.tga")
	window.Show()
	return window


# uidungeontrack.py:803 ClearSettings
static func ClearSettings():
	for mobIdx in dungeonData.keys():
		var dungeonInfo = dungeonData[mobIdx]
		dungeonInfo["listIndex"] = dungeonInfo["static_listIndex"]
		dungeonInfo["showStatus"] = true
	SaveSettings()


# uidungeontrack.py:810 LoadSettings
static func LoadSettings():
	var path = "user://%s_track.json" % str(player.GetName())
	if not FileAccess.file_exists(path):
		return
	var f = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return
	var parsed = JSON.parse_string(f.get_as_text())
	f.close()
	if not (parsed is Dictionary):
		return
	for k in parsed.keys():
		var mobIdx = int(k)
		if dungeonData.has(mobIdx):
			var settingData = parsed[k]
			var dungeonInfo = dungeonData[mobIdx]
			if settingData is Dictionary:
				if settingData.has("listIndex"):
					dungeonInfo["listIndex"] = int(settingData["listIndex"])
				if settingData.has("showStatus"):
					dungeonInfo["showStatus"] = bool(settingData["showStatus"])
				if settingData.has("alarm"):
					dungeonInfo["alarm"] = bool(settingData["alarm"])
				if settingData.has("selected"):
					dungeonInfo["selected"] = bool(settingData["selected"])


# uidungeontrack.py:825 SaveSettings
static func SaveSettings():
	var path = "user://%s_track.json" % str(player.GetName())
	var f = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(dungeonData))
	f.close()
