class_name playerSettingModule
## Port of `client/root/playersettingmodule.py`: the job and race numbers, the face tables, the
## skill index table with `RegisterSkill`, and `LoadGuildBuildingList`.
##
## `RegisterSkill` calls `player.SetSkill`, and `LoadGuildBuildingList` imports `uiGuild` and
## calls `chrmgr.RegisterRaceSrcName` / `chrmgr.RegisterRaceName`: those belong to the game
## window's and the 3D engine's ports, and a call to one not yet ported fails at run time where
## Python would raise.

@warning_ignore("shadowed_global_identifier")
static var app = PyModules.find("app")
@warning_ignore("shadowed_global_identifier")
static var chr = PyModules.find("chr")
@warning_ignore("shadowed_global_identifier")
static var player = PyModules.find("player")
@warning_ignore("shadowed_global_identifier")
static var dbg = PyModules.find("dbg")

const JOB_WARRIOR = 0 # playersettingmodule.py:16
const JOB_ASSASSIN = 1
const JOB_SURA = 2
const JOB_SHAMAN = 3

const RACE_WARRIOR_M = 0 # playersettingmodule.py:21
const RACE_ASSASSIN_W = 1
const RACE_SURA_M = 2
const RACE_SHAMAN_W = 3
const RACE_WARRIOR_W = 4
const RACE_ASSASSIN_M = 5
const RACE_SURA_W = 6
const RACE_SHAMAN_M = 7

const FACE_DICT = { # playersettingmodule.py:30
	RACE_WARRIOR_M: "icon/face/warrior_m.tga",
	RACE_WARRIOR_W: "icon/face/warrior_w.tga",
	RACE_ASSASSIN_M: "icon/face/assassin_m.tga",
	RACE_ASSASSIN_W: "icon/face/assassin_w.tga",
	RACE_SURA_M: "icon/face/sura_m.tga",
	RACE_SURA_W: "icon/face/sura_w.tga",
	RACE_SHAMAN_M: "icon/face/shaman_m.tga",
	RACE_SHAMAN_W: "icon/face/shaman_w.tga",
}

const FACE_IMAGE_DICT = { # playersettingmodule.py:42
	RACE_WARRIOR_M: "d:/ymir work/ui/game/windows/face_warrior.sub",
	RACE_ASSASSIN_W: "d:/ymir work/ui/game/windows/face_assassin.sub",
	RACE_SURA_M: "d:/ymir work/ui/game/windows/face_sura.sub",
	RACE_SHAMAN_W: "d:/ymir work/ui/game/windows/face_shaman.sub",
}

const PASSIVE_GUILD_SKILL_INDEX_LIST = [151] # playersettingmodule.py:49
const ACTIVE_GUILD_SKILL_INDEX_LIST = [152, 153, 154, 155, 156, 157]

static var NEW_678TH_SKILL_ENABLE = 1 # playersettingmodule.py:52
static var SKILL_INDEX_DICT = []


# playersettingmodule.py:55 DefineSkillIndexDict
static func DefineSkillIndexDict():
	#NEW_678TH_SKILL_ENABLE = localeInfo.IsYMIR()
	if NEW_678TH_SKILL_ENABLE:
		SKILL_INDEX_DICT = {
			JOB_WARRIOR: {
				1: [1, 2, 3, 4, 5, 6, 0, 0, 137, 0, 138, 0, 139, 0],
				2: [16, 17, 18, 19, 20, 21, 0, 0, 137, 0, 138, 0, 139, 0],
				"SUPPORT": [122, 123, 121, 124, 125, 129, 0, 0, 130, 131],
			},
			JOB_ASSASSIN: {
				1: [31, 32, 33, 34, 35, 36, 0, 0, 137, 0, 138, 0, 139, 0, 140],
				2: [46, 47, 48, 49, 50, 51, 0, 0, 137, 0, 138, 0, 139, 0, 140],
				"SUPPORT": [122, 123, 121, 124, 125, 129, 0, 0, 130, 131],
			},
			JOB_SURA: {
				1: [61, 62, 63, 64, 65, 66, 0, 0, 137, 0, 138, 0, 139, 0],
				2: [76, 77, 78, 79, 80, 81, 0, 0, 137, 0, 138, 0, 139, 0],
				"SUPPORT": [122, 123, 121, 124, 125, 129, 0, 0, 130, 131],
			},
			JOB_SHAMAN: {
				1: [91, 92, 93, 94, 95, 96, 0, 0, 137, 0, 138, 0, 139, 0],
				2: [106, 107, 108, 109, 110, 111, 0, 0, 137, 0, 138, 0, 139, 0],
				"SUPPORT": [122, 123, 121, 124, 125, 129, 0, 0, 130, 131],
			},
		}
	else:
		SKILL_INDEX_DICT = {
			JOB_WARRIOR: {
				1: [1, 2, 3, 4, 5, 0, 0, 0, 137, 0, 138, 0, 139, 0],
				2: [16, 17, 18, 19, 20, 0, 0, 0, 137, 0, 138, 0, 139, 0],
				"SUPPORT": [122, 123, 121, 124, 125, 129, 0, 0, 130, 131],
			},
			JOB_ASSASSIN: {
				1: [31, 32, 33, 34, 35, 0, 0, 0, 137, 0, 138, 0, 139, 0, 140],
				2: [46, 47, 48, 49, 50, 0, 0, 0, 137, 0, 138, 0, 139, 0, 140],
				"SUPPORT": [122, 123, 121, 124, 125, 129, 0, 0, 130, 131],
			},
			JOB_SURA: {
				1: [61, 62, 63, 64, 65, 66, 0, 0, 137, 0, 138, 0, 139, 0],
				2: [76, 77, 78, 79, 80, 81, 0, 0, 137, 0, 138, 0, 139, 0],
				"SUPPORT": [122, 123, 121, 124, 125, 129, 0, 0, 130, 131],
			},
			JOB_SHAMAN: {
				1: [91, 92, 93, 94, 95, 96, 0, 0, 137, 0, 138, 0, 139, 0],
				2: [106, 107, 108, 109, 110, 111, 0, 0, 137, 0, 138, 0, 139, 0],
				"SUPPORT": [122, 123, 121, 124, 125, 129, 0, 0, 130, 131],
			},
		}


# playersettingmodule.py:107 RegisterSkill
static func RegisterSkill(race, group, empire = 0):
	DefineSkillIndexDict()
	var job = chr.RaceToJob(race)

	## Character Skill
	if SKILL_INDEX_DICT.has(job):
		if SKILL_INDEX_DICT[job].has(group):
			var activeSkillList = SKILL_INDEX_DICT[job][group]
			for i in range(len(activeSkillList)):
				var skillIndex = activeSkillList[i]
				## skills 7 and 8 are not registered here
				if i != 6 and i != 7:
					player.SetSkill(i + 1, skillIndex)

			var supportSkillList = SKILL_INDEX_DICT[job]["SUPPORT"]
			for i in range(len(supportSkillList)):
				player.SetSkill(i + 100 + 1, supportSkillList[i])

	## Language Skill
	if 0 != empire:
		var languageSkillList = []
		for i in range(3):
			if (i + 1) != empire:
				languageSkillList.append(player.SKILL_INDEX_LANGUAGE1 + i)
		for i in range(len(languageSkillList)):
			player.SetSkill(107 + i, languageSkillList[i])

	## Guild Skill
	for i in range(len(PASSIVE_GUILD_SKILL_INDEX_LIST)):
		player.SetSkill(200 + i, PASSIVE_GUILD_SKILL_INDEX_LIST[i])

	for i in range(len(ACTIVE_GUILD_SKILL_INDEX_LIST)):
		player.SetSkill(210 + i, ACTIVE_GUILD_SKILL_INDEX_LIST[i])


# playersettingmodule.py:145 LoadGuildBuildingList. `import uiGuild` is looked up when the
# function runs, as the import is; while `uiGuild` is not ported the import fails, which in
# Python raised ImportError out of the function (and out of introLoading.LoadingWindow()). Here
# the failure is written with dbg.TraceError and the function returns false; it returns true when
# it ran.
static func LoadGuildBuildingList(filename) -> bool:
	if not PyModules.getattr("uiGuild", "")[0]:
		dbg.TraceError("ImportError: No module named uiGuild (playerSettingModule.LoadGuildBuildingList)")
		return false
	PyModules.setattr("uiGuild", "BUILDING_DATA_LIST", [])
	var BUILDING_DATA_LIST: Array = PyModules.getattr("uiGuild", "BUILDING_DATA_LIST")[1]

	var handle = app.OpenTextFile(filename)
	var count = app.GetTextFileLineCount(handle)
	for i in range(count):
		var line: String = app.GetTextFileLine(handle, i)
		var tokens := line.split("\t")

		const TOKEN_VNUM = 0
		const TOKEN_TYPE = 1
		const TOKEN_NAME = 2
		const TOKEN_LOCAL_NAME = 3
		const TOKEN_X_ROT_LIMIT = 8
		const TOKEN_Y_ROT_LIMIT = 9
		const TOKEN_Z_ROT_LIMIT = 10
		const TOKEN_PRICE = 11
		const TOKEN_MATERIAL = 12
		const TOKEN_ENABLE_FLAG = 16
		const LIMIT_TOKEN_COUNT = 17

		# str.isdigit: non-empty and every character a digit.
		if not _isdigit(tokens[TOKEN_VNUM]):
			continue

		if len(tokens) < LIMIT_TOKEN_COUNT:
			dbg.TraceError("Strange token count [%d/%d] [%s]" % [len(tokens), LIMIT_TOKEN_COUNT, line])
			continue

		const ENABLE_FLAG_TYPE_NOT_USE = 0 # False
		const ENABLE_FLAG_TYPE_USE_BUT_HIDE = 2

		if ENABLE_FLAG_TYPE_NOT_USE == int(tokens[TOKEN_ENABLE_FLAG]):
			continue

		var vnum = int(tokens[TOKEN_VNUM])
		var type = tokens[TOKEN_TYPE]
		var name = tokens[TOKEN_NAME]
		var localName = tokens[TOKEN_LOCAL_NAME]
		var xRotLimit = int(tokens[TOKEN_X_ROT_LIMIT])
		var yRotLimit = int(tokens[TOKEN_Y_ROT_LIMIT])
		var zRotLimit = int(tokens[TOKEN_Z_ROT_LIMIT])
		var price = tokens[TOKEN_PRICE]
		var material: String = tokens[TOKEN_MATERIAL]

		var folderName = ""
		if "HEADQUARTER" == type:
			folderName = "headquarter"
		elif "FACILITY" == type:
			folderName = "facility"
		elif "OBJECT" == type:
			folderName = "object"
		elif "WALL" == type:
			folderName = "fence"

		var materialList = ["0", "0", "0"]
		if material:
			if material[0] == "\"":
				material = material.substr(1)
			if material[material.length() - 1] == "\"":
				material = material.substr(0, material.length() - 1)
			for one in material.split("/"):
				var data = one.split(",")
				if 2 != len(data):
					continue
				var itemID = int(data[0])
				var count_ = data[1]
				var uiGuild = PyModules.find("uiGuild")
				if itemID == uiGuild.MATERIAL_STONE_ID:
					materialList[uiGuild.MATERIAL_STONE_INDEX] = count_
				elif itemID == uiGuild.MATERIAL_LOG_ID:
					materialList[uiGuild.MATERIAL_LOG_INDEX] = count_
				elif itemID == uiGuild.MATERIAL_PLYWOOD_ID:
					materialList[uiGuild.MATERIAL_PLYWOOD_INDEX] = count_

		## GuildSymbol is registered together with the ordinary NPCs.
		var chrmgr = PyModules.find("chrmgr")
		chrmgr.RegisterRaceSrcName(name, folderName)
		chrmgr.RegisterRaceName(vnum, name)

		var appendingData = {"VNUM": vnum,
			"TYPE": type,
			"NAME": name,
			"LOCAL_NAME": localName,
			"X_ROT_LIMIT": xRotLimit,
			"Y_ROT_LIMIT": yRotLimit,
			"Z_ROT_LIMIT": zRotLimit,
			"PRICE": price,
			"MATERIAL": materialList,
			"SHOW": true}

		if ENABLE_FLAG_TYPE_USE_BUT_HIDE == int(tokens[TOKEN_ENABLE_FLAG]):
			appendingData["SHOW"] = false

		BUILDING_DATA_LIST.append(appendingData)

	app.CloseTextFile(handle)
	return true


static func _isdigit(s: String) -> bool:
	if s.is_empty():
		return false
	for c in s:
		if c < "0" or c > "9":
			return false
	return true
