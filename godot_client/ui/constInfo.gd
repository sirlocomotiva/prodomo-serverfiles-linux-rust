class_name constInfo
## Port of `client/root/constinfo.py` (godot_client/PORTING.md), the whole module: its settings
## and the state other modules keep in it are static variables, set by the module body in
## `_static_init` in source order, and its functions are static functions. Other modules assign
## its variables (`constInfo.INPUT_IGNORE = 1`), as Python code assigns module globals.
##
## Flags resolved when porting (app_constants.gd, all 1 in the release build):
## ENABLE_BIOLOGIST_RENEWAL_SYSTEM (line 10), __DUNGEON_INFO__ (21), ENABLE_DAILY_GIFT_SYSTEM (68),
## ENABLE_MULTI_LANGUAGE_SYSTEM (72), ENABLE_AFFECT_RENEWAL (354), ENABLE_REFINE_RENEWAL (394).
## `set_reg` / `get_reg` kept their values in the Windows registry under HKEY_CURRENT_USER\
## SOFTWARE\XERTH; the macOS port keeps them in `user://registry.cfg`, section REG_PATH.

# The C++ modules, reached through PyModules at run time (ui/pyscript/py_modules.gd), so that
# a module or function another port has not written yet is a run-time error where Python
# would raise, not a compile error. The names are the modules' own.
@warning_ignore("shadowed_global_identifier")
static var app = PyModules.find("app")
@warning_ignore("shadowed_global_identifier")
static var chrmgr = PyModules.find("chrmgr")
@warning_ignore("shadowed_global_identifier")
static var item = PyModules.find("item")
@warning_ignore("shadowed_global_identifier")
static var net = PyModules.find("net")
@warning_ignore("shadowed_global_identifier")
static var player = PyModules.find("player")

static var HIDDEN_BODY_COSTUME # constinfo.py:3
static var HIDDEN_HAIR_COSTUME # constinfo.py:4
static var HIDDEN_SASH_COSTUME # constinfo.py:5
static var HIDDEN_AURA_COSTUME # constinfo.py:6
static var HIDDEN_WEAPON_COSTUME # constinfo.py:7
static var DISABLE_MODEL_PREVIEW # constinfo.py:8
static var BIOLOGIST_CHECKBOX_ELIXIR # constinfo.py:11
static var BIOLOGIST_CHECKBOX_BOOK_TIME # constinfo.py:12
static var UPDATE_BTN # constinfo.py:15
static var LETTERS_EVENT # constinfo.py:16
static var CARDS_EVENT # constinfo.py:17
static var JIGSAW_EVENT # constinfo.py:18
static var dungeonInfoCMD # constinfo.py:22
static var dungeonInfoQuestIdx # constinfo.py:23
static var DETECT_LEAKING_WINDOWS # constinfo.py:25
static var GameAlreadyLoaded # constinfo.py:26
static var ENABLE_UI_DEBUG_WINDOW # constinfo.py:27
static var PREMIUM_PLAYERS_RANKING_LIST # constinfo.py:28
static var rank_tab # constinfo.py:30
static var rank_items # constinfo.py:31
static var rank_my_char # constinfo.py:32
static var rank_season # constinfo.py:33
static var INPUT_IGNORE # constinfo.py:36
static var ENABLE_NEW_LEVELSKILL_SYSTEM # constinfo.py:39
static var ENABLE_RANDOM_CHANNEL_SEL # constinfo.py:41
static var ENABLE_CLEAN_DATA_IF_FAIL_LOGIN # constinfo.py:43
static var ENABLE_PASTE_FEATURE # constinfo.py:45
static var ENABLE_FULLSTONE_DETAILS # constinfo.py:47
static var ENABLE_REFINE_PCT # constinfo.py:49
static var EXTRA_UI_FEATURE # constinfo.py:51
static var NEW_678TH_SKILL_ENABLE # constinfo.py:53
static var SORT_SPECIAL_INVENTORY # constinfo.py:56
static var SORT_INVENTORY # constinfo.py:57
static var ALREADY_NOTIFY_LIST # constinfo.py:60
static var ENABLE_EXPANDED_MONEY_TASKBAR # constinfo.py:63
static var ENABLE_PICKUP # constinfo.py:66
static var DAILY_GIFT_EVENT # constinfo.py:69
static var MULTI_LANGUAGE_NEED_RESTART_CLIENT # constinfo.py:73
static var drop_letters # constinfo.py:78
static var vnums_letters # constinfo.py:79
static var E_LITERE_STATUS # constinfo.py:80
static var SearchItemList # constinfo.py:83
static var shop_cost # constinfo.py:86
static var gift_items # constinfo.py:87
static var MyShops # constinfo.py:88
static var IN_GAME_SHOP_ENABLE # constinfo.py:91
static var CONSOLE_ENABLE # constinfo.py:92
static var PVPMODE_ENABLE # constinfo.py:94
static var PVPMODE_TEST_ENABLE # constinfo.py:95
static var PVPMODE_ACCELKEY_ENABLE # constinfo.py:96
static var PVPMODE_ACCELKEY_DELAY # constinfo.py:97
static var PVPMODE_PROTECTED_LEVEL # constinfo.py:98
static var FOG_LEVEL0 # constinfo.py:100
static var FOG_LEVEL1 # constinfo.py:101
static var FOG_LEVEL2 # constinfo.py:102
static var FOG_LEVEL # constinfo.py:103
static var FOG_LEVEL_LIST # constinfo.py:104
static var CAMERA_MAX_DISTANCE_SHORT # constinfo.py:106
static var CAMERA_MAX_DISTANCE_LONG # constinfo.py:107
static var CAMERA_MAX_DISTANCE_LIST # constinfo.py:108
static var CAMERA_MAX_DISTANCE # constinfo.py:109
static var CHRNAME_COLOR_INDEX # constinfo.py:111
static var ACCOUNT_NAME # constinfo.py:113
static var ENVIRONMENT_NIGHT # constinfo.py:115
static var ALCHEMY_SKYBOX_03 # constinfo.py:116
static var ALCHEMY_SKYBOX_12 # constinfo.py:117
static var ALCHEMY_SKYBOX_15 # constinfo.py:118
static var HIGH_PRICE # constinfo.py:120
static var MIDDLE_PRICE # constinfo.py:121
static var ERROR_METIN_STONE # constinfo.py:122
static var SUB2_LOADING_ENABLE # constinfo.py:123
static var EXPANDED_COMBO_ENABLE # constinfo.py:124
static var CONVERT_EMPIRE_LANGUAGE_ENABLE # constinfo.py:125
static var USE_ITEM_WEAPON_TABLE_ATTACK_BONUS # constinfo.py:126
static var ADD_DEF_BONUS_ENABLE # constinfo.py:127
static var LOGIN_COUNT_LIMIT_ENABLE # constinfo.py:128
static var USE_SKILL_EFFECT_UPGRADE_ENABLE # constinfo.py:130
static var VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD # constinfo.py:132
static var GUILD_MONEY_PER_GSP # constinfo.py:133
static var GUILD_WAR_TYPE_SELECT_ENABLE # constinfo.py:134
static var TWO_HANDED_WEAPON_ATT_SPEED_DECREASE_VALUE # constinfo.py:135
static var HAIR_COLOR_ENABLE # constinfo.py:137
static var ARMOR_SPECULAR_ENABLE # constinfo.py:138
static var WEAPON_SPECULAR_ENABLE # constinfo.py:139
static var KEEP_ACCOUNT_CONNETION_ENABLE # constinfo.py:140
static var MINIMAP_POSITIONINFO_ENABLE # constinfo.py:141
static var MINIMAP_CLOCKCERBERUS_ENABLE # constinfo.py:142
static var isItemQuestionDialog # constinfo.py:144
static var ACCESSORY_MATERIAL_LIST # constinfo.py:271
static var JewelAccessoryInfos # constinfo.py:272
static var _interface_instance # constinfo.py:373
static var _game_instance # constinfo.py:374
static var IS_AUTO_REFINE # constinfo.py:395
static var AUTO_REFINE_TYPE # constinfo.py:396
static var AUTO_REFINE_DATA # constinfo.py:397
static var REG_PATH # constinfo.py:405


# constinfo.py: the module body, run once when the module is first loaded.
static func _static_init() -> void:
	# constinfo.py:3
	HIDDEN_BODY_COSTUME = 0
	# constinfo.py:4
	HIDDEN_HAIR_COSTUME = 0
	# constinfo.py:5
	HIDDEN_SASH_COSTUME = 0
	# constinfo.py:6
	HIDDEN_AURA_COSTUME = 0
	# constinfo.py:7
	HIDDEN_WEAPON_COSTUME = 0
	# constinfo.py:8
	DISABLE_MODEL_PREVIEW = 1
	# constinfo.py:11
	BIOLOGIST_CHECKBOX_ELIXIR = false
	# constinfo.py:12
	BIOLOGIST_CHECKBOX_BOOK_TIME = false
	# constinfo.py:15
	UPDATE_BTN = 0
	# constinfo.py:16
	LETTERS_EVENT = 1
	# constinfo.py:17
	CARDS_EVENT = 1
	# constinfo.py:18
	JIGSAW_EVENT = 1
	# constinfo.py:22
	dungeonInfoCMD = ""
	# constinfo.py:23
	dungeonInfoQuestIdx = -1
	# constinfo.py:25
	DETECT_LEAKING_WINDOWS = false
	# constinfo.py:26
	GameAlreadyLoaded = false
	# constinfo.py:27
	ENABLE_UI_DEBUG_WINDOW = false
	# constinfo.py:28
	PREMIUM_PLAYERS_RANKING_LIST = []
	# constinfo.py:30
	rank_tab = {}
	# constinfo.py:31
	rank_items = {}
	# constinfo.py:32
	rank_my_char = {}
	# constinfo.py:33
	rank_season = 0
	# constinfo.py:36
	INPUT_IGNORE = 0
	# constinfo.py:39
	ENABLE_NEW_LEVELSKILL_SYSTEM = 0
	# constinfo.py:41
	ENABLE_RANDOM_CHANNEL_SEL = 0
	# constinfo.py:43
	ENABLE_CLEAN_DATA_IF_FAIL_LOGIN = 0
	# constinfo.py:45
	ENABLE_PASTE_FEATURE = 0
	# constinfo.py:47
	ENABLE_FULLSTONE_DETAILS = 1
	# constinfo.py:49
	ENABLE_REFINE_PCT = 0
	# constinfo.py:51
	EXTRA_UI_FEATURE = 1
	# constinfo.py:53
	NEW_678TH_SKILL_ENABLE = 1
	# constinfo.py:56
	SORT_SPECIAL_INVENTORY = false
	# constinfo.py:57
	SORT_INVENTORY = true
	# constinfo.py:60
	ALREADY_NOTIFY_LIST = []
	# constinfo.py:63
	ENABLE_EXPANDED_MONEY_TASKBAR = 1
	# constinfo.py:66
	ENABLE_PICKUP = 0
	# constinfo.py:69
	DAILY_GIFT_EVENT = 0
	# constinfo.py:73
	MULTI_LANGUAGE_NEED_RESTART_CLIENT = true
	# constinfo.py:78
	drop_letters = {}
	# constinfo.py:79
	vnums_letters = 0
	# constinfo.py:80
	E_LITERE_STATUS = 0
	# constinfo.py:83
	SearchItemList = []
	# constinfo.py:86
	shop_cost = []
	# constinfo.py:87
	gift_items = {}
	# constinfo.py:88
	MyShops = []
	# constinfo.py:91
	IN_GAME_SHOP_ENABLE = 0
	# constinfo.py:92
	CONSOLE_ENABLE = 0
	# constinfo.py:94
	PVPMODE_ENABLE = 1
	# constinfo.py:95
	PVPMODE_TEST_ENABLE = 0
	# constinfo.py:96
	PVPMODE_ACCELKEY_ENABLE = 1
	# constinfo.py:97
	PVPMODE_ACCELKEY_DELAY = 0.5
	# constinfo.py:98
	PVPMODE_PROTECTED_LEVEL = 15
	# constinfo.py:100
	FOG_LEVEL0 = 4800.0
	# constinfo.py:101
	FOG_LEVEL1 = 9600.0
	# constinfo.py:102
	FOG_LEVEL2 = 12800.0
	# constinfo.py:103
	FOG_LEVEL = FOG_LEVEL0
	# constinfo.py:104
	FOG_LEVEL_LIST = [FOG_LEVEL0, FOG_LEVEL1, FOG_LEVEL2]
	# constinfo.py:106
	CAMERA_MAX_DISTANCE_SHORT = 2500.0
	# constinfo.py:107
	CAMERA_MAX_DISTANCE_LONG = 3500.0
	# constinfo.py:108
	CAMERA_MAX_DISTANCE_LIST = [CAMERA_MAX_DISTANCE_SHORT, CAMERA_MAX_DISTANCE_LONG]
	# constinfo.py:109
	CAMERA_MAX_DISTANCE = CAMERA_MAX_DISTANCE_SHORT
	# constinfo.py:111
	CHRNAME_COLOR_INDEX = 0
	# constinfo.py:113
	ACCOUNT_NAME = "Lista caractere:"
	# constinfo.py:115
	ENVIRONMENT_NIGHT = "d:/ymir work/environment/moonlight04.msenv"
	# constinfo.py:116
	ALCHEMY_SKYBOX_03 = "d:/ymir work/environment/foggysunset_kf.msenv"
	# constinfo.py:117
	ALCHEMY_SKYBOX_12 = "d:/ymir work/environment/moonlight04.msenv"
	# constinfo.py:118
	ALCHEMY_SKYBOX_15 = "d:/ymir work/environment/baf.msenv"
	# constinfo.py:120
	HIGH_PRICE = 500000
	# constinfo.py:121
	MIDDLE_PRICE = 50000
	# constinfo.py:122
	ERROR_METIN_STONE = 28960
	# constinfo.py:123
	SUB2_LOADING_ENABLE = 1
	# constinfo.py:124
	EXPANDED_COMBO_ENABLE = 1
	# constinfo.py:125
	CONVERT_EMPIRE_LANGUAGE_ENABLE = 0
	# constinfo.py:126
	USE_ITEM_WEAPON_TABLE_ATTACK_BONUS = 0
	# constinfo.py:127
	ADD_DEF_BONUS_ENABLE = 0
	# constinfo.py:128
	LOGIN_COUNT_LIMIT_ENABLE = 0
	# constinfo.py:130
	USE_SKILL_EFFECT_UPGRADE_ENABLE = 1
	# constinfo.py:132
	VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD = 1
	# constinfo.py:133
	GUILD_MONEY_PER_GSP = 100
	# constinfo.py:134
	GUILD_WAR_TYPE_SELECT_ENABLE = 1
	# constinfo.py:135
	TWO_HANDED_WEAPON_ATT_SPEED_DECREASE_VALUE = 10
	# constinfo.py:137
	HAIR_COLOR_ENABLE = 1
	# constinfo.py:138
	ARMOR_SPECULAR_ENABLE = 1
	# constinfo.py:139
	WEAPON_SPECULAR_ENABLE = 1
	# constinfo.py:140
	KEEP_ACCOUNT_CONNETION_ENABLE = 1
	# constinfo.py:141
	MINIMAP_POSITIONINFO_ENABLE = 0
	# constinfo.py:142
	MINIMAP_CLOCKCERBERUS_ENABLE = 1
	# constinfo.py:144
	isItemQuestionDialog = 0
	# constinfo.py:271
	ACCESSORY_MATERIAL_LIST = [50623, 50624, 50625, 50626, 50627, 50628, 50629, 50630, 50631, 50632, 50633, 50634, 50635, 50636, 50637, 50638, 50639]
	# constinfo.py:272
	JewelAccessoryInfos = [[50634, 14420, 16220, 17220], [50635, 14500, 16500, 17500], [50636, 14520, 16520, 17520], [50637, 14540, 16540, 17540], [50638, 14560, 16560, 17560], [50639, 14570, 16570, 17570]]
	# constinfo.py:373
	_interface_instance = null
	# constinfo.py:374
	_game_instance = null
	# constinfo.py:395
	IS_AUTO_REFINE = false
	# constinfo.py:396
	AUTO_REFINE_TYPE = 0
	# constinfo.py:397
	AUTO_REFINE_DATA = {"ITEM": [-1, -1], "NPC": [0, -1, -1, 0]}
	# constinfo.py:405
	REG_PATH = "SOFTWARE\\XERTH"


# constinfo.py:146 GET_ITEM_QUESTION_DIALOG_STATUS
static func GET_ITEM_QUESTION_DIALOG_STATUS():
	return isItemQuestionDialog


# constinfo.py:150 SET_ITEM_QUESTION_DIALOG_STATUS
static func SET_ITEM_QUESTION_DIALOG_STATUS(flag):
	isItemQuestionDialog = flag


# constinfo.py:159 SET_DEFAULT_FOG_LEVEL
static func SET_DEFAULT_FOG_LEVEL():
	app.SetMinFog(FOG_LEVEL)


# constinfo.py:163 SET_FOG_LEVEL_INDEX
static func SET_FOG_LEVEL_INDEX(index):
	# constinfo.py:166 try: FOG_LEVEL_LIST[index] except IndexError: FOG_LEVEL_LIST[0]. A negative
	# index in range counts from the end, as Python's does.
	if index >= -len(FOG_LEVEL_LIST) and index < len(FOG_LEVEL_LIST):
		FOG_LEVEL = FOG_LEVEL_LIST[index]
	else:
		FOG_LEVEL = FOG_LEVEL_LIST[0]
	app.SetMinFog(FOG_LEVEL)


# constinfo.py:172 GET_FOG_LEVEL_INDEX
static func GET_FOG_LEVEL_INDEX():
	# list.index raises ValueError when FOG_LEVEL is not in the list; find gives -1.
	return FOG_LEVEL_LIST.find(FOG_LEVEL)


# constinfo.py:179 SET_DEFAULT_CAMERA_MAX_DISTANCE
static func SET_DEFAULT_CAMERA_MAX_DISTANCE():
	app.SetCameraMaxDistance(CAMERA_MAX_DISTANCE)


# constinfo.py:183 SET_CAMERA_MAX_DISTANCE_INDEX
static func SET_CAMERA_MAX_DISTANCE_INDEX(index):
	# constinfo.py:186 try: CAMERA_MAX_DISTANCE_LIST[index] except: CAMERA_MAX_DISTANCE_LIST[0]
	if typeof(index) == TYPE_INT and index >= -len(CAMERA_MAX_DISTANCE_LIST) and index < len(CAMERA_MAX_DISTANCE_LIST):
		CAMERA_MAX_DISTANCE = CAMERA_MAX_DISTANCE_LIST[index]
	else:
		CAMERA_MAX_DISTANCE = CAMERA_MAX_DISTANCE_LIST[0]
	app.SetCameraMaxDistance(CAMERA_MAX_DISTANCE)


# constinfo.py:193 GET_CAMERA_MAX_DISTANCE_INDEX
static func GET_CAMERA_MAX_DISTANCE_INDEX():
	# list.index raises ValueError when the distance is not in the list; find gives -1.
	return CAMERA_MAX_DISTANCE_LIST.find(CAMERA_MAX_DISTANCE)


# constinfo.py:204 SET_DEFAULT_CHRNAME_COLOR
static func SET_DEFAULT_CHRNAME_COLOR():
	chrmgr.SetEmpireNameMode(CHRNAME_COLOR_INDEX)


# constinfo.py:208 SET_CHRNAME_COLOR_INDEX
static func SET_CHRNAME_COLOR_INDEX(index):
	CHRNAME_COLOR_INDEX = index
	chrmgr.SetEmpireNameMode(index)


# constinfo.py:213 GET_CHRNAME_COLOR_INDEX
static func GET_CHRNAME_COLOR_INDEX():
	return CHRNAME_COLOR_INDEX


# constinfo.py:217 SET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD
static func SET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD(index):
	VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD = index


# constinfo.py:221 GET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD
static func GET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD():
	return VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD


# constinfo.py:252 SET_DEFAULT_CONVERT_EMPIRE_LANGUAGE_ENABLE
static func SET_DEFAULT_CONVERT_EMPIRE_LANGUAGE_ENABLE():
	net.SetEmpireLanguageMode(CONVERT_EMPIRE_LANGUAGE_ENABLE)


# constinfo.py:256 SET_DEFAULT_USE_ITEM_WEAPON_TABLE_ATTACK_BONUS
static func SET_DEFAULT_USE_ITEM_WEAPON_TABLE_ATTACK_BONUS():
	player.SetWeaponAttackBonusFlag(USE_ITEM_WEAPON_TABLE_ATTACK_BONUS)


# constinfo.py:260 SET_DEFAULT_USE_SKILL_EFFECT_ENABLE
static func SET_DEFAULT_USE_SKILL_EFFECT_ENABLE():
	app.SetSkillEffectUpgradeEnable(USE_SKILL_EFFECT_UPGRADE_ENABLE)


# constinfo.py:264 SET_TWO_HANDED_WEAPON_ATT_SPEED_DECREASE_VALUE
static func SET_TWO_HANDED_WEAPON_ATT_SPEED_DECREASE_VALUE():
	app.SetTwoHandedWeaponAttSpeedDecreaseValue(TWO_HANDED_WEAPON_ATT_SPEED_DECREASE_VALUE)


# constinfo.py:281 GET_ACCESSORY_MATERIAL_VNUM
static func GET_ACCESSORY_MATERIAL_VNUM(vnum, subType):
	var ret
	var item_base
	var info
	var WRIST_ITEM_VNUM_BASE
	var NECK_ITEM_VNUM_BASE
	var EAR_ITEM_VNUM_BASE
	var type
	ret = vnum
	item_base = (py.div(vnum, 10)) * 10
	for _i1 in JewelAccessoryInfos:
		info = _i1
		if (item.ARMOR_WRIST == subType):
			if (info[1] == item_base):
				return info[0]
		elif (item.ARMOR_NECK == subType):
			if (info[2] == item_base):
				return info[0]
		elif (item.ARMOR_EAR == subType):
			if (info[3] == item_base):
				return info[0]
	if (vnum >= 16210) and (vnum <= 16219):
		return 50625
	if (item.ARMOR_WRIST == subType):
		WRIST_ITEM_VNUM_BASE = 14000
		ret -= WRIST_ITEM_VNUM_BASE
	elif (item.ARMOR_NECK == subType):
		NECK_ITEM_VNUM_BASE = 16000
		ret -= NECK_ITEM_VNUM_BASE
	elif (item.ARMOR_EAR == subType):
		EAR_ITEM_VNUM_BASE = 17000
		ret -= EAR_ITEM_VNUM_BASE
	type = py.div(ret, 20)
	if (type < 0) or (type >= len(ACCESSORY_MATERIAL_LIST)):
		type = py.div(ret - 170, 20)
		if (type < 0) or (type >= len(ACCESSORY_MATERIAL_LIST)):
			return 0
	return ACCESSORY_MATERIAL_LIST[type]


# constinfo.py:321 GET_BELT_MATERIAL_VNUM
static func GET_BELT_MATERIAL_VNUM(vnum, subType = 0):
	return 18900


# constinfo.py:329 IS_AUTO_POTION
static func IS_AUTO_POTION(itemVnum):
	return (IS_AUTO_POTION_HP(itemVnum) if IS_AUTO_POTION_HP(itemVnum) else IS_AUTO_POTION_SP(itemVnum))


# constinfo.py:333 IS_AUTO_POTION_HP
static func IS_AUTO_POTION_HP(itemVnum):
	if (72723 <= itemVnum) and (72726 >= itemVnum):
		return 1
	elif (itemVnum >= 76021) and (itemVnum <= 76022):
		return 1
	elif (itemVnum == 79012):
		return 1
	return 0


# constinfo.py:344 IS_AUTO_POTION_SP
static func IS_AUTO_POTION_SP(itemVnum):
	if (72727 <= itemVnum) and (72730 >= itemVnum):
		return 1
	elif (itemVnum >= 76004) and (itemVnum <= 76005):
		return 1
	elif (itemVnum == 79013):
		return 1
	return 0


# constinfo.py:355 IS_BLEND_POTION (app.ENABLE_AFFECT_RENEWAL)
static func IS_BLEND_POTION(itemVnum):
	if (itemVnum >= 50821) and (itemVnum <= 50826):
		return 1
	elif (itemVnum == 51002):
		return 1
	return 0


# constinfo.py:363 IS_EXTENDED_BLEND_POTION (app.ENABLE_AFFECT_RENEWAL)
static func IS_EXTENDED_BLEND_POTION(itemVnum):
	if (itemVnum >= 20201) and (itemVnum <= 20217):
		return 1
	# constinfo.py:367: 20216 is inside the range above, so this arm never decides anything.
	elif (itemVnum == 20216):
		return 1
	return 0


# constinfo.py:375 GetGameInstance
static func GetGameInstance():
	return _game_instance


# constinfo.py:378 SetGameInstance
static func SetGameInstance(instance):
	if _game_instance:
		_game_instance = null
	_game_instance = instance


# constinfo.py:383 GetInterfaceInstance
static func GetInterfaceInstance():
	return _interface_instance


# constinfo.py:386 SetInterfaceInstance
static func SetInterfaceInstance(instance):
	if _interface_instance:
		_interface_instance = null
	_interface_instance = instance


# constinfo.py:226 NumberToStrRomanNumerals
static func NumberToStrRomanNumerals(number):
	var ROMAN = [
		[1000, "M"],
		[900, "CM"],
		[500, "D"],
		[400, "CD"],
		[100, "C"],
		[90, "XC"],
		[50, "L"],
		[40, "XL"],
		[10, "X"],
		[9, "IX"],
		[5, "V"],
		[4, "IV"],
		[1, "I"],
	]
	var result = ""
	for pair in ROMAN:
		var arabic: int = pair[0]
		var roman: String = pair[1]
		# (factor, number) = divmod(number, arabic); `roman * factor` is "" for factor <= 0.
		var factor = py.div(number, arabic)
		number = py.mod(number, arabic)
		result += roman.repeat(maxi(factor, 0))
	return result


## The file that stands in for the registry key HKEY_CURRENT_USER\REG_PATH.
const _REG_FILE := "user://registry.cfg"


# constinfo.py:407 set_reg: the value as a REG_SZ string; True, or False when it cannot be
# written (WindowsError).
static func set_reg(name, value):
	var cfg := ConfigFile.new()
	var err := cfg.load(_REG_FILE)
	if err != OK and err != ERR_FILE_NOT_FOUND:
		return false
	# _winreg.SetValueEx with REG_SZ takes only a string (or None); anything else raises a
	# TypeError, which the `except WindowsError` does not catch.
	if typeof(value) != TYPE_STRING:
		push_error("TypeError: Objects of type '%s' can not be converted to Unicode." % type_string(typeof(value)))
		return null
	cfg.set_value(REG_PATH, name, value)
	return cfg.save(_REG_FILE) == OK


# constinfo.py:418 get_reg: str(value), or `default` when the key or value is missing.
static func get_reg(name, default = null):
	var cfg := ConfigFile.new()
	if cfg.load(_REG_FILE) != OK or not cfg.has_section_key(REG_PATH, name):
		return default
	return str(cfg.get_value(REG_PATH, name))


## `getattr(constInfo, name)` for PyModules (ui/pyscript/py_modules.gd), which reads a module's
## constants and functions but not its static variables, where this module keeps its state:
## `[true, value]` or `[false, message]`.
static func getattr(name: String) -> Array:
	var script: Script = load("res://ui/constInfo.gd")
	# A script's static variables are in its object property list (not get_script_property_list).
	for property: Dictionary in script.get_property_list():
		if property["name"] == name and (property["usage"] & PROPERTY_USAGE_SCRIPT_VARIABLE):
			return [true, script.get(name)]
	for method: Dictionary in script.get_script_method_list():
		if method["name"] == name:
			return [true, Callable(constInfo, name)]
	return [false, "'module' object has no attribute '%s'" % name]
