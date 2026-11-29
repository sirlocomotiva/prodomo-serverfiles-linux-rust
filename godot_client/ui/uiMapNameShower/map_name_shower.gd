extends "res://ui/ui/expanded_image_box.gd"
## Port of `MapNameShower` from `client/root/uimapnameshower.py:8`.


const STATE_HIDE = 0
const STATE_FADE_IN = 1
const STATE_SHOW = 2
const STATE_FADE_OUT = 3

var MAP_NAME_IMAGE = {}
var floorImage = null
var objectiveImage = null
var fadeStartTime = 0.0
var state = STATE_HIDE
var curAlpha = 0.0


# uimapnameshower.py:17 __init__
func _init() -> void:
	var locale_path = str(uiScriptLocale.Get("MAPNAME_PATH"))
	MAP_NAME_IMAGE = {
		"metin2_map_a1": locale_path + "a1.tga",
		"map_a2": locale_path + "a2.tga",
		"metin2_map_a3": locale_path + "a3.tga",
		"metin2_map_b1": locale_path + "b1.tga",
		"map_b2": locale_path + "b2.tga",
		"metin2_map_b3": locale_path + "b3.tga",
		"metin2_map_c1": locale_path + "c1.tga",
		"map_c2": locale_path + "c2.tga",
		"metin2_map_c3": locale_path + "c3.tga",
		"map_n_snowm_01": locale_path + "snow1.tga",
		"metin2_map_deviltower1": locale_path + "devil1_title.tga",
		"metin2_map_n_flame_01": locale_path + "frame1.tga",
		"metin2_map_n_desert_01": locale_path + "desert1.tga",
		"metin2_map_milgyo": locale_path + "milgyo.tga",
		"metin2_map_monkeydungeon": locale_path + "monkey1.tga",
		"metin2_map_monkeydungeon_02": locale_path + "monkey2.tga",
		"metin2_map_monkeydungeon_03": locale_path + "monkey3.tga",
		"metin2_map_guild_01": locale_path + "guild1.tga",
		"metin2_map_guild_02": locale_path + "guild2.tga",
		"metin2_map_guild_03": locale_path + "guild3.tga",
		"metin2_map_trent": locale_path + "trent.tga",
		"metin2_map_trent02": locale_path + "trent02.tga",
		"season2/map_n_snowm_02": locale_path + "snow2.tga",
		"season2/metin2_map_a2_1": locale_path + "a2_2.tga",
		"season2/metin2_map_n_desert_02": locale_path + "desert2.tga",
		"season2/metin2_map_n_flame_02": locale_path + "frame2.tga",
		"season2/metin2_map_milgyo_a": locale_path + "milgyo2.tga",
		"season2/metin2_map_trent_a": locale_path + "trent_a.tga",
		"season2/metin2_map_trent02_a": locale_path + "trent02_a.tga",
	}
	super._init("TOP_MOST")
	AddFlag("not_pick")
	__Initialize()


# uimapnameshower.py:70 __Initialize
func __Initialize():
	floorImage = null
	objectiveImage = null
	fadeStartTime = 0.0
	state = STATE_HIDE
	curAlpha = 0.0
	SetAlpha(0.0)
	SetWindowHorizontalAlignCenter()
	SetPosition(0, 80)
	Hide()


# uimapnameshower.py:81 __GetDevilTowerFloor
func __GetDevilTowerFloor(x, y):
	if x > 10000 and y > 58000 and x < 25000 and y < 72000:
		return 1
	elif x > 10000 and y > 35000 and x < 25000 and y < 50000:
		return 2
	elif x > 10000 and y > 10000 and x < 25000 and y < 25000:
		return 3
	elif x > 35000 and y > 61000 and x < 43500 and y < 70500:
		return 4
	elif x > 35000 and y > 38000 and x < 43500 and y < 48000:
		return 5
	elif x > 14000 and y > 14000 and x < 43500 and y < 24500:
		return 6
	elif x > 56000 and y > 60000 and x < 68000 and y < 73000:
		return 7
	elif x > 56000 and y > 38000 and x < 68000 and y < 49000:
		return 8
	elif x > 56000 and y > 13000 and x < 68000 and y < 23000:
		return 9
	return 0


# uimapnameshower.py:101 __GetDevilBase
func __GetDevilBase(x, y):
	if x > 3000 and y > 4500 and x < 45000 and y < 45000:
		return 1
	elif x > 54000 and y > 3900 and x < 100000 and y < 46200:
		return 2
	elif x > 104800 and y > 3500 and x < 145500 and y < 45800:
		return 3
	elif x > 3100 and y > 54100 and x < 56400 and y < 105800:
		return 4
	elif x > 65000 and y > 54000 and x < 105000 and y < 95500:
		return 5
	elif x > 117500 and y > 57600 and x < 142000 and y < 81000:
		return 6
	elif x > 5000 and y > 104900 and x < 15000 and y < 122000:
		return 7
	return 0


# uimapnameshower.py:117 ShowMapName
func ShowMapName(mapName, x, y):
	if not MAP_NAME_IMAGE.has(mapName):
		print(" [ERROR] - There is no map name image ", mapName)
		return
	LoadImage(MAP_NAME_IMAGE[mapName])
	__Initialize()

	var locale_path = str(uiScriptLocale.Get("MAPNAME_PATH"))
	if mapName == "metin2_map_deviltower1":
		SetPosition(-80, 80)
		floorImage = ui.ExpandedImageBox.new()
		floorImage.AddFlag("not_pick")
		floorImage.SetWindowHorizontalAlignCenter()
		floorImage.SetPosition(120, 70)
		floorImage.SetAlpha(0.0)
		floorImage.Show()
		var floor = __GetDevilTowerFloor(x, y)
		floorImage.LoadImage(locale_path + "devil1_%df.tga" % floor)

		if localeInfo.IsYMIR() or localeInfo.IsWE_KOREA():
			objectiveImage = ui.ExpandedImageBox.new()
			objectiveImage.AddFlag("not_pick")
			objectiveImage.SetWindowHorizontalAlignCenter()
			objectiveImage.SetPosition(0, 200)
			objectiveImage.SetAlpha(0.0)
			objectiveImage.Show()
			objectiveImage.LoadImage(locale_path + mapName + "/obj_%02df.tga" % floor)

	if mapName == "metin2_map_devilsCatacomb":
		SetPosition(-75, 80)
		floorImage = ui.ExpandedImageBox.new()
		floorImage.AddFlag("not_pick")
		floorImage.SetWindowHorizontalAlignCenter()
		floorImage.SetPosition(100, 80)
		floorImage.SetAlpha(0.0)
		floorImage.Show()
		var floor = __GetDevilBase(x, y)
		floorImage.LoadImage(locale_path + "devil1_%df.tga" % floor)

		if localeInfo.IsYMIR() or localeInfo.IsWE_KOREA():
			objectiveImage = ui.ExpandedImageBox.new()
			objectiveImage.AddFlag("not_pick")
			objectiveImage.SetWindowHorizontalAlignCenter()
			objectiveImage.SetPosition(0, 200)
			objectiveImage.SetAlpha(0.0)
			objectiveImage.Show()
			objectiveImage.LoadImage(locale_path + mapName + "/obj_%02df.tga" % floor)

	state = STATE_FADE_IN
	fadeStartTime = app.GetTime() + 1.0
	Show()


# uimapnameshower.py:210 Update
func Update():
	SetAlpha(curAlpha)
	if floorImage != null:
		floorImage.SetAlpha(curAlpha)
	if objectiveImage != null:
		objectiveImage.SetAlpha(curAlpha)

	if STATE_FADE_IN == state:
		if app.GetTime() > fadeStartTime:
			curAlpha += 0.05
			if curAlpha > 0.9:
				state = STATE_SHOW
				fadeStartTime = app.GetTime() + 5.0
	elif STATE_SHOW == state:
		if app.GetTime() > fadeStartTime:
			state = STATE_FADE_OUT
	elif STATE_FADE_OUT == state:
		curAlpha -= 0.05
		if curAlpha < 0.0001:
			Hide()
			if floorImage != null:
				floorImage.Hide()
				floorImage = null
			if objectiveImage != null:
				objectiveImage.Hide()
				objectiveImage = null
			return
