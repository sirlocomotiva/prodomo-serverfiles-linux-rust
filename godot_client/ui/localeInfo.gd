class_name localeInfo
## Port of `client/root/localeinfo.py` (ADR-0011): module-level locale predicates, locale file
## loader with text formatters (`SNA`, `SA`, `SAN`, `SAA`), money/time helpers, and tables.
## `app`, `dbg`, and `constInfo` are called directly as GDScript `class_name` modules.

const _TEXT_FUNCTIONS: Array[String] = ["SA", "SNA", "SAA", "SAN"]
## The functions `getattr` hands out as attributes.
const _FUNCTIONS: Array[String] = [
	"IsYMIR", "IsJAPAN", "IsENGLISH", "IsHONGKONG", "IsTAIWAN", "IsNEWCIBN", "IsCIBN10",
	"IsEUROPE", "IsCANADA", "IsBRAZIL", "IsVIETNAM", "IsSINGAPORE", "IsARABIC", "IsWE_KOREA",
	"IsCHEONMA", "LoadLocaleData", "SNA", "SA", "SAN", "SAA", "LoadLocaleFile",
	"GetAuxiliaryWordType", "CutMoneyString", "SecondToDHM", "SecondToHM",
	"GetAlignmentTitleName", "NumberToShopEXP", "GetLetterImageName",
	"GetLetterOpenImageName", "GetLetterCloseImageName",
	"DO_YOU_SELL_ITEM", "DO_YOU_BUY_ITEM", "REFINE_FAILURE_CAN_NOT_ATTACH",
	"REFINE_FAILURE_NO_SOCKET", "REFINE_FAILURE_NO_GOLD_SOCKET",
	"HOW_MANY_ITEM_DO_YOU_DROP", "FISHING_NOTIFY", "FISHING_SUCCESS",
	"NumberToMoneyString", "MoneyFormat", "NumberToString2", "NumberToString",
	"NumberToSecondaryCoinString", "NumberToDecimalStringQuickSell",
	"GetVariableValue", "GetVariableName", "FormatTime", "FormatTimeSec",
	"SecondToDHMSNew", "SecondToDHMSGift", "NewFormatTime", "NumberWithPoint",
	"SecondToDHMS", "NumberToMoneyStringNEW",
	"GetFullDateFormat", "GetDateFormat", "NumberToMoneyStringNoUnit",
]
## The branch of `localeinfo.py:730-1077` whose functions are ported.
const _EUROPE_BRANCH := "EUROPE"

# localeinfo.py:26, :35, :239, :244 hold Korean text, which the checked-in file already
# carries as U+FFFD replacement characters encoded in UTF-8 (EF BF BD), not as its original
# code page 949 bytes. The bytes are kept as the file has them and decoded like every literal.
const _GUILD_MARK_NOT_ENOUGH_LEVEL_BYTES: PackedByteArray = [
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xE5, 0xB7, 0xB9, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0x20, 0x33, 0xEF, 0xBF, 0xBD, 0xCC, 0xBB, 0xEF, 0xBF, 0xBD, 0x20, 0xEF, 0xBF, 0xBD, 0xEF,
	0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0x20, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xD5, 0xB4, 0xCF, 0xB4, 0xEF, 0xBF,
	0xBD, 0x2E,
]
const _VIRTUAL_KEY_SYMBOLS_BR_BYTES: PackedByteArray = [
	0x21, 0x40, 0x23, 0x24, 0x25, 0x5E, 0x26, 0x2A, 0x28, 0x29, 0x5F, 0x2B, 0x7C, 0x7B, 0x7D,
	0x3A, 0x22, 0x3C, 0x3E, 0x3F, 0x7E, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
]
const _APP_TITLE_NEWCIBN_BYTES: PackedByteArray = [
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
	0xEF, 0xBF, 0xBD, 0x32,
]
const _APP_TITLE_TAIWAN_BYTES: PackedByteArray = [
	0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD, 0x49, 0x49, 0x49, 0xEF, 0xBF, 0xBD, 0xEF, 0xBF, 0xBD,
]

## The module's globals.
static var _module: Dictionary = {}
static var _imported := false
static var _import_error := ""
static var _branch := ""


## `getattr(localeInfo, name)`: `[true, value]` or `[false, message]`.
static func getattr(name: String) -> Array:
	if not _import():
		return [false, "import localeInfo failed: %s" % _import_error]
	if _module.has(name):
		return [true, _module[name]]
	if name in _FUNCTIONS:
		if name.begins_with("Number") or name == "MoneyFormat":
			if _branch != _EUROPE_BRANCH:
				return [false, "localeInfo.%s of the %s branch is not ported" % [name, _branch]]
		return [true, Callable(localeInfo, name)]
	return [false, "'module' object has no attribute '%s'" % name]


## The value of `localeInfo.<name>`, or `null` (with an error pushed) when it has none.
static func Get(name: String) -> Variant:
	var found := getattr(name)
	if not found[0]:
		push_error(found[1])
		return null
	return found[1]


## Forgets the module, as a fresh process would; the next use imports it again.
static func reload() -> void:
	_module = {}
	_imported = false
	_import_error = ""
	_branch = ""


# localeinfo.py:1-290, the module-level statements up to the locale file's load.
static func _import() -> bool:
	if _imported:
		return _import_error.is_empty()
	var _tree := Engine.get_main_loop() as SceneTree
	var _vfs: Node = _tree.root.get_node_or_null("VFS") if (_tree != null and _tree.root != null) else null
	if _vfs == null or not bool(_vfs.get("is_ready")):
		return false
	_imported = true
	var m := _module
	var codepage: Variant = _app_call("GetDefaultCodePage")
	var locale_name: Variant = _app_call("GetLocaleName")
	var locale_path: Variant = _app_call("GetLocalePath")
	var service: Variant = _app_call("GetLocaleServiceName")
	if not _import_error.is_empty():
		return false

	m["MAP_TRENT02"] = "MAP_TRENT02"
	m["MAP_WL"] = "MAP_WL"
	m["MAP_NUSLUCK"] = "MAP_NUSLUCK"
	m["MAP_TREE2"] = "MAP_TREE2"

	m["BLEND_POTION_NO_TIME"] = "BLEND_POTION_NO_TIME"
	m["BLEND_POTION_NO_INFO"] = "BLEND_POTION_NO_INFO"

	m["APP_TITLE"] = "prodomo.to"

	m["GUILD_HEADQUARTER"] = "Main Building"
	m["GUILD_FACILITY"] = "Facility"
	m["GUILD_OBJECT"] = "Object"
	m["GUILD_MEMBER_COUNT_INFINITY"] = "INFINIty"

	m["LOGIN_FAILURE_WEB_BLOCK"] = "BLOCK_LOGIN(WEB)"
	m["LOGIN_FAILURE_BLOCK_LOGIN"] = "BLOCK_LOGIN"
	m["CHANNEL_NOTIFY_FULL"] = "CHANNEL_NOTIFY_FULL"

	m["GUILD_BUILDING_LIST_TXT"] = "locale/GuildBuildingList/%s.txt" % locale_name

	m["GUILD_MARK_MIN_LEVEL"] = "3"
	m["GUILD_MARK_NOT_ENOUGH_LEVEL"] = _text(_GUILD_MARK_NOT_ENOUGH_LEVEL_BYTES, codepage)

	m["ERROR_MARK_UPLOAD_NEED_RECONNECT"] = "UploadMark: Reconnect to game"
	m["ERROR_MARK_CHECK_NEED_RECONNECT"] = "CheckMark: Reconnect to game"

	m["VIRTUAL_KEY_ALPHABET_LOWERS"] = "[1234567890]/qwertyuiop\\=asdfghjkl;`'zxcvbnm.,"
	m["VIRTUAL_KEY_ALPHABET_UPPERS"] = "{1234567890}?QWERTYUIOP|+ASDFGHJKL:~\"ZXCVBNM<>"
	m["VIRTUAL_KEY_SYMBOLS"] = "!@#$%^&*()_+|{}:\"<>?~"
	# `"1234567890-=\[];',./`"`: `\[` is no escape, so the backslash stays.
	m["VIRTUAL_KEY_NUMBERS"] = "1234567890-=\\[];',./`"
	m["VIRTUAL_KEY_SYMBOLS_BR"] = _text(_VIRTUAL_KEY_SYMBOLS_BR_BYTES, codepage)

	m["__IS_ENGLISH"] = "ENGLISH" == service
	m["__IS_HONGKONG"] = "HONGKONG" == service
	m["__IS_NEWCIBN"] = "locale/newcibn" == locale_path
	m["__IS_EUROPE"] = "EUROPE" == service
	m["__IS_CANADA"] = "locale/ca" == locale_path
	m["__IS_BRAZIL"] = "locale/br" == locale_path
	m["__IS_SINGAPORE"] = "locale/sg" == locale_path
	m["__IS_VIETNAM"] = "locale/vn" == locale_path
	m["__IS_ARABIC"] = "locale/ae" == locale_path
	m["__IS_CIBN10"] = "locale/cibn10" == locale_path
	m["__IS_WE_KOREA"] = "locale/we_korea" == locale_path
	m["__IS_TAIWAN"] = "locale/taiwan" == locale_path
	m["__IS_JAPAN"] = "locale/japan" == locale_path
	m["LOGIN_FAILURE_WRONG_SOCIALID"] = "ASDF"
	m["LOGIN_FAILURE_SHUTDOWN_TIME"] = "ASDF"

	if m["__IS_CANADA"]:
		m["__IS_EUROPE"] = true

	# localeinfo.py:227
	m["all"] = ["locale", "error"]

	if IsEUROPE() and IsBRAZIL():
		m["FN_GM_MARK"] = "locale/common/effect/gm.mse"
		m["LOCALE_FILE_NAME"] = "locale/locale_game/%s.txt" % locale_name
		constInfo.IN_GAME_SHOP_ENABLE = 0
	elif IsSINGAPORE():
		m["FN_GM_MARK"] = "locale/common/effect/gm.mse"
		m["LOCALE_FILE_NAME"] = "%s/locale_game.txt" % locale_path
		constInfo.IN_GAME_SHOP_ENABLE = 0
	elif IsNEWCIBN():
		m["APP_TITLE"] = _text(_APP_TITLE_NEWCIBN_BYTES, codepage)
		m["FN_GM_MARK"] = "locale/common/effect/gm.mse"
		m["LOCALE_FILE_NAME"] = "%s/locale_game.txt" % locale_path
		constInfo.IN_GAME_SHOP_ENABLE = 1
	elif IsTAIWAN():
		m["APP_TITLE"] = _text(_APP_TITLE_TAIWAN_BYTES, codepage)
		m["FN_GM_MARK"] = "locale/common/effect/gm.mse"
		m["LOCALE_FILE_NAME"] = "%s/locale_game.txt" % locale_path
		constInfo.IN_GAME_SHOP_ENABLE = 1
	else:
		m["FN_GM_MARK"] = "locale/common/effect/gm.mse"
		m["LOCALE_FILE_NAME"] = "locale/locale_game/%s.txt" % locale_name

	if _app_flag("ENABLE_MULTI_LANGUAGE_SYSTEM"):
		m["lang_tab"] = ["hu", "pl", "cz", "de", "ro", "tr", "es", "en", "pt", "it"]
		m["lang_code_tab"] = {
			"pl": 1250, "en": 1250, "de": 1250, "ro": 1250, "tr": 1254, "cz": 1250, "hu": 1250,
			"es": 1250, "pt": 1250, "it": 1250, "gr": 1250, "fr": 1250,
		}
		m["lang_tooltip"] = {
			"pl": "PL", "en": "EN", "de": "DE", "ro": "RO", "tr": "TR", "cz": "CZ", "hu": "HU",
			"es": "ES", "pt": "PT", "it": "IT",
		}
		constInfo.IN_GAME_SHOP_ENABLE = 1

	if not LoadLocaleFile(m["LOCALE_FILE_NAME"], m):
		_import_error = "loading %s failed" % m["LOCALE_FILE_NAME"]
		return false

	# localeinfo.py:730-1077: which branch defines NumberToMoneyString and its neighbours.
	if 949 == codepage:
		_branch = "949"
	elif 932 == codepage:
		_branch = "932"
	elif IsHONGKONG():
		_branch = "HONGKONG"
	elif IsNEWCIBN() or IsCIBN10():
		_branch = "NEWCIBN"
	elif IsEUROPE() and not IsWE_KOREA() and not IsYMIR():
		_branch = _EUROPE_BRANCH
	else:
		_branch = "none"

	_init_tables(m)
	return true


# localeinfo.py:294-722: module-level tables built after LoadLocaleFile.
static func _init_tables(m: Dictionary) -> void:
	m["dictSingleWord"] = {
		"m": 1, "n": 1, "r": 1, "M": 1, "N": 1, "R": 1, "l": 1, "L": 1,
		"1": 1, "3": 1, "6": 1, "7": 1, "8": 1, "0": 1,
	}
	m["dictDoubleWord"] = {}
	m["locale"] = {}
	m["OPTION_PVPMODE_MESSAGE_DICT"] = {
		0: m.get("PVP_MODE_NORMAL", ""),
		1: m.get("PVP_MODE_REVENGE", ""),
		2: m.get("PVP_MODE_KILL", ""),
		3: m.get("PVP_MODE_PROTECT", ""),
		4: m.get("PVP_MODE_GUILD", ""),
	}
	m["error"] = {
		"CREATE_WINDOW": m.get("GAME_INIT_ERROR_MAIN_WINDOW", ""),
		"CREATE_CURSOR": m.get("GAME_INIT_ERROR_CURSOR", ""),
		"CREATE_NETWORK": m.get("GAME_INIT_ERROR_NETWORK", ""),
		"CREATE_ITEM_PROTO": m.get("GAME_INIT_ERROR_ITEM_PROTO", ""),
		"CREATE_MOB_PROTO": m.get("GAME_INIT_ERROR_MOB_PROTO", ""),
		"CREATE_NO_DIRECTX": m.get("GAME_INIT_ERROR_DIRECTX", ""),
		"CREATE_DEVICE": m.get("GAME_INIT_ERROR_GRAPHICS_NOT_EXIST", ""),
		"CREATE_NO_APPROPRIATE_DEVICE": m.get("GAME_INIT_ERROR_GRAPHICS_BAD_PERFORMANCE", ""),
		"CREATE_FORMAT": m.get("GAME_INIT_ERROR_GRAPHICS_NOT_SUPPORT_32BIT", ""),
		"NO_ERROR": "",
	}
	m["GUILDWAR_NORMAL_DESCLIST"] = [
		m.get("GUILD_WAR_USE_NORMAL_MAP", ""),
		m.get("GUILD_WAR_LIMIT_30MIN", ""),
		m.get("GUILD_WAR_WIN_CHECK_SCORE", ""),
	]
	m["GUILDWAR_WARP_DESCLIST"] = [
		m.get("GUILD_WAR_USE_BATTLE_MAP", ""),
		m.get("GUILD_WAR_WIN_WIPE_OUT_GUILD", ""),
		m.get("GUILD_WAR_REWARD_POTION", ""),
	]
	m["GUILDWAR_CTF_DESCLIST"] = [
		m.get("GUILD_WAR_USE_BATTLE_MAP", ""),
		m.get("GUILD_WAR_WIN_TAKE_AWAY_FLAG1", ""),
		m.get("GUILD_WAR_WIN_TAKE_AWAY_FLAG2", ""),
		m.get("GUILD_WAR_REWARD_POTION", ""),
	]
	m["MINIMAP_ZONE_NAME_DICT"] = {
		"metin2_map_a1": m.get("MAP_A1", ""),
		"map_a2": m.get("MAP_A2", ""),
		"metin2_map_a3": m.get("MAP_A3", ""),
		"metin2_map_b1": m.get("MAP_B1", ""),
		"map_b2": m.get("MAP_B2", ""),
		"metin2_map_b3": m.get("MAP_B3", ""),
		"metin2_map_c1": m.get("MAP_C1", ""),
		"map_c2": m.get("MAP_C2", ""),
		"metin2_map_c3": m.get("MAP_C3", ""),
		"map_n_snowm_01": m.get("MAP_SNOW", ""),
		"metin2_map_n_flame_01": m.get("MAP_FLAME", ""),
		"metin2_map_n_desert_01": m.get("MAP_DESERT", ""),
		"metin2_map_milgyo": m.get("MAP_TEMPLE", ""),
		"metin2_map_spiderdungeon": m.get("MAP_SPIDER", ""),
		"metin2_map_deviltower1": m.get("MAP_SKELTOWER", ""),
		"metin2_map_guild_01": m.get("MAP_AG", ""),
		"metin2_map_guild_02": m.get("MAP_BG", ""),
		"metin2_map_guild_03": m.get("MAP_CG", ""),
		"metin2_map_trent": m.get("MAP_TREE", ""),
		"metin2_map_trent02": m.get("MAP_TREE2", ""),
		"season1/metin2_map_WL_01": m.get("MAP_WL", ""),
		"season1/metin2_map_nusluck01": m.get("MAP_NUSLUCK", ""),
		"Metin2_map_CapeDragonHead": m.get("MAP_CAPE", ""),
		"metin2_map_Mt_Thunder": m.get("MAP_THUNDER", ""),
		"metin2_map_dawnmistwood": m.get("MAP_DAWN", ""),
		"metin2_map_BayBlackSand": m.get("MAP_BAY", ""),
	}
	m["JOBINFO_TITLE"] = [
		[m.get("JOB_WARRIOR0", ""), m.get("JOB_WARRIOR1", ""), m.get("JOB_WARRIOR2", "")],
		[m.get("JOB_ASSASSIN0", ""), m.get("JOB_ASSASSIN1", ""), m.get("JOB_ASSASSIN2", "")],
		[m.get("JOB_SURA0", ""), m.get("JOB_SURA1", ""), m.get("JOB_SURA2", "")],
		[m.get("JOB_SHAMAN0", ""), m.get("JOB_SHAMAN1", ""), m.get("JOB_SHAMAN2", "")],
	]
	m["JOBINFO_DATA_LIST"] = [[[], [], []], [[], [], []], [[], [], []], [[], [], []]]
	m["WHISPER_ERROR"] = {
		1: m.get("CANNOT_WHISPER_NOT_LOGON", ""),
		2: m.get("CANNOT_WHISPER_DEST_REFUSE", ""),
		3: m.get("CANNOT_WHISPER_SELF_REFUSE", ""),
	}
	m["NOTIFY_MESSAGE"] = {
		"CANNOT_EQUIP_SHOP": m.get("CANNOT_EQUIP_IN_SHOP", ""),
		"CANNOT_EQUIP_EXCHANGE": m.get("CANNOT_EQUIP_IN_EXCHANGE", ""),
	}
	m["ATTACK_ERROR_TAIL_DICT"] = {
		"IN_SAFE": m.get("CANNOT_ATTACK_SELF_IN_SAFE", ""),
		"DEST_IN_SAFE": m.get("CANNOT_ATTACK_DEST_IN_SAFE", ""),
	}
	m["SHOT_ERROR_TAIL_DICT"] = {
		"EMPTY_ARROW": m.get("CANNOT_SHOOT_EMPTY_ARROW", ""),
		"IN_SAFE": m.get("CANNOT_SHOOT_SELF_IN_SAFE", ""),
		"DEST_IN_SAFE": m.get("CANNOT_SHOOT_DEST_IN_SAFE", ""),
	}
	m["USE_SKILL_ERROR_TAIL_DICT"] = {
		"IN_SAFE": m.get("CANNOT_SKILL_SELF_IN_SAFE", ""),
		"NEED_TARGET": m.get("CANNOT_SKILL_NEED_TARGET", ""),
		"NEED_EMPTY_BOTTLE": m.get("CANNOT_SKILL_NEED_EMPTY_BOTTLE", ""),
		"NEED_POISON_BOTTLE": m.get("CANNOT_SKILL_NEED_POISON_BOTTLE", ""),
		"REMOVE_FISHING_ROD": m.get("CANNOT_SKILL_REMOVE_FISHING_ROD", ""),
		"NOT_YET_LEARN": m.get("CANNOT_SKILL_NOT_YET_LEARN", ""),
		"NOT_MATCHABLE_WEAPON": m.get("CANNOT_SKILL_NOT_MATCHABLE_WEAPON", ""),
		"WAIT_COOLTIME": m.get("CANNOT_SKILL_WAIT_COOLTIME", ""),
		"NOT_ENOUGH_HP": m.get("CANNOT_SKILL_NOT_ENOUGH_HP", ""),
		"NOT_ENOUGH_SP": m.get("CANNOT_SKILL_NOT_ENOUGH_SP", ""),
		"CANNOT_USE_SELF": m.get("CANNOT_SKILL_USE_SELF", ""),
		"ONLY_FOR_ALLIANCE": m.get("CANNOT_SKILL_ONLY_FOR_ALLIANCE", ""),
		"CANNOT_ATTACK_ENEMY_IN_SAFE_AREA": m.get("CANNOT_SKILL_DEST_IN_SAFE", ""),
		"CANNOT_APPROACH": m.get("CANNOT_SKILL_APPROACH", ""),
		"CANNOT_ATTACK": m.get("CANNOT_SKILL_ATTACK", ""),
		"ONLY_FOR_CORPSE": m.get("CANNOT_SKILL_ONLY_FOR_CORPSE", ""),
		"EQUIP_FISHING_ROD": m.get("CANNOT_SKILL_EQUIP_FISHING_ROD", ""),
		"NOT_HORSE_SKILL": m.get("CANNOT_SKILL_NOT_HORSE_SKILL", ""),
		"HAVE_TO_RIDE": m.get("CANNOT_SKILL_HAVE_TO_RIDE", ""),
	}
	m["LEVEL_LIST"] = [
		"",
		m.get("HORSE_LEVEL1", ""),
		m.get("HORSE_LEVEL2", ""),
		m.get("HORSE_LEVEL3", ""),
	]
	m["HEALTH_LIST"] = [
		m.get("HORSE_HEALTH0", ""),
		m.get("HORSE_HEALTH1", ""),
		m.get("HORSE_HEALTH2", ""),
		m.get("HORSE_HEALTH3", ""),
	]
	m["USE_SKILL_ERROR_CHAT_DICT"] = {
		"NEED_EMPTY_BOTTLE": m.get("SKILL_NEED_EMPTY_BOTTLE", ""),
		"NEED_POISON_BOTTLE": m.get("SKILL_NEED_POISON_BOTTLE", ""),
		"ONLY_FOR_GUILD_WAR": m.get("SKILL_ONLY_FOR_GUILD_WAR", ""),
	}
	var shop_error_dict := {
		"NOT_ENOUGH_MONEY": m.get("SHOP_NOT_ENOUGH_MONEY", ""),
		"SOLDOUT": m.get("SHOP_SOLDOUT", ""),
		"INVENTORY_FULL": m.get("SHOP_INVENTORY_FULL", ""),
		"INVALID_POS": m.get("SHOP_INVALID_POS", ""),
		"NOT_ENOUGH_MONEY_EX": m.get("SHOP_NOT_ENOUGH_MONEY_EX", ""),
	}
	if _app_flag("ENABLE_RENEWAL_SHOPEX"):
		shop_error_dict["NOT_ENOUGH_ITEM"] = m.get("SHOP_NOT_ENOUGH_ITEM", "")
		shop_error_dict["NOT_ENOUGH_EXP"] = m.get("SHOP_NOT_ENOUGH_EXP", "")
	m["SHOP_ERROR_DICT"] = shop_error_dict
	m["STAT_MINUS_DESCRIPTION"] = {
		"HTH-": m.get("STAT_MINUS_CON", ""),
		"INT-": m.get("STAT_MINUS_INT", ""),
		"STR-": m.get("STAT_MINUS_STR", ""),
		"DEX-": m.get("STAT_MINUS_DEX", ""),
	}
	m["MODE_NAME_LIST"] = [
		m.get("PVP_OPTION_NORMAL", ""),
		m.get("PVP_OPTION_REVENGE", ""),
		m.get("PVP_OPTION_KILL", ""),
		m.get("PVP_OPTION_PROTECT", ""),
	]
	if _app_flag("ALIGN_SYSTEM_CUSTOM"):
		m["TITLE_NAME_LIST"] = [
			m.get("PVP_LEVEL0", ""), m.get("PVP_LEVEL1", ""), m.get("PVP_LEVEL2", ""),
			m.get("PVP_LEVEL3", ""), m.get("PVP_LEVEL4", ""), m.get("PVP_LEVEL5", ""),
			m.get("PVP_LEVEL6", ""), m.get("PVP_LEVEL7", ""), m.get("PVP_LEVEL8", ""),
			m.get("PVP_LEVEL9", ""), m.get("PVP_LEVEL10", ""), m.get("PVP_LEVEL11", ""),
			m.get("PVP_LEVEL12", ""), m.get("PVP_LEVEL13", ""), m.get("PVP_LEVEL14", ""),
			m.get("PVP_LEVEL15", ""), m.get("PVP_LEVEL16", ""), m.get("PVP_LEVEL17", ""),
		]
	else:
		m["TITLE_NAME_LIST"] = [
			m.get("PVP_LEVEL0", ""), m.get("PVP_LEVEL1", ""), m.get("PVP_LEVEL2", ""),
			m.get("PVP_LEVEL3", ""), m.get("PVP_LEVEL4", ""), m.get("PVP_LEVEL5", ""),
			m.get("PVP_LEVEL6", ""), m.get("PVP_LEVEL7", ""), m.get("PVP_LEVEL8", ""),
		]

# localeinfo.py:56
static func IsYMIR() -> bool:
	return "locale/ymir" == _app_call("GetLocalePath")


# localeinfo.py:59
static func IsJAPAN() -> bool:
	return "locale/japan" == _app_call("GetLocalePath")


# localeinfo.py:62
static func IsENGLISH() -> bool:
	return _flag("__IS_ENGLISH")


# localeinfo.py:66
static func IsHONGKONG() -> bool:
	return _flag("__IS_HONGKONG")


# localeinfo.py:70
static func IsTAIWAN() -> bool:
	return "locale/taiwan" == _app_call("GetLocalePath")


# localeinfo.py:73
static func IsNEWCIBN() -> bool:
	return "locale/newcibn" == _app_call("GetLocalePath")


# localeinfo.py:76
static func IsCIBN10() -> bool:
	return _flag("__IS_CIBN10")


# localeinfo.py:80
static func IsEUROPE() -> bool:
	return _flag("__IS_EUROPE")


# localeinfo.py:84
static func IsCANADA() -> bool:
	return _flag("__IS_CANADA")


# localeinfo.py:88
static func IsBRAZIL() -> bool:
	return _flag("__IS_BRAZIL")


# localeinfo.py:92
static func IsVIETNAM() -> bool:
	return _flag("__IS_VIETNAM")


# localeinfo.py:96
static func IsSINGAPORE() -> bool:
	return _flag("__IS_SINGAPORE")


# localeinfo.py:100
static func IsARABIC() -> bool:
	return _flag("__IS_ARABIC")


# localeinfo.py:104
static func IsWE_KOREA() -> bool:
	return "locale/we_korea" == _app_call("GetLocalePath")


# localeinfo.py:123
static func IsCHEONMA() -> bool:
	return IsYMIR()


# localeinfo.py:130 SNA: a text function that ignores its argument.
static func SNA(text: String) -> Callable:
	return func(_x: Variant) -> Variant: return text


# localeinfo.py:135 SA: `text % x`.
static func SA(text: String) -> Callable:
	return func(x: Variant) -> Variant: return _format(text, x)


# localeinfo.py:141 SAN
static func SAN(text: String) -> Callable:
	return func(x: Variant) -> Variant: return _format(text, x)


# localeinfo.py:146 SAA
static func SAA(text: String) -> Callable:
	return func(x: Variant) -> Variant: return _format(text, x)


## `text % x`; a Python error is pushed and gives `null`.
static func _format(text: String, x: Variant) -> Variant:
	var result := UiUtil.percent(text, x)
	if not result[0]:
		push_error("localeInfo: %s in %s" % [result[1], JSON.stringify(text)])
		return null
	return result[1]


# localeinfo.py:189 LoadLocaleFile
static func LoadLocaleFile(srcFileName: String, localeDict: Dictionary) -> bool:
	var lineIndex := 1

	var lines: Variant = uiScriptLocale.readlines(srcFileName)
	if lines == null:
		# IOError: dbg.LogBox(...) and app.Abort(), then `lines` is unbound (NameError).
		_log_box("LoadLocaleError(%s)" % srcFileName)
		app.Abort()
		return false

	var multi_textline := _app_flag("ENABLE_MULTI_TEXTLINE")
	for line: String in lines:
		var tokens := uiScriptLocale._chop_newline(line).split("\t")
		if multi_textline:
			for k in range(1, tokens.size()):
				tokens[k] = tokens[k].replace("\\n", "\n")
		if tokens.size() == 2:
			localeDict[tokens[0]] = tokens[1]
		elif tokens.size() >= 3:
			var type := _strip(tokens[2])
			if not type.is_empty():
				if not (type in _TEXT_FUNCTIONS):
					# funcDict[type] raises KeyError; the loader logs it and re-raises.
					_log_box("%s: line(%d): %s" % [srcFileName, lineIndex, line])
					_import_error = "KeyError: '%s' at %s line %d" % [type, srcFileName, lineIndex]
					return false
				localeDict[tokens[0]] = Callable(localeInfo, type).call(tokens[1])
			else:
				localeDict[tokens[0]] = tokens[1]
		else:
			_log_box("%s: line(%d): %s" % [srcFileName, lineIndex, line])
			_import_error = "RuntimeError: Unknown TokenSize at %s line %d" % [srcFileName, lineIndex]
			return false
		lineIndex += 1
	return true


## Python 2 `str.strip()`: drops the ASCII whitespace " \t\n\r\v\f" at both ends.
static func _strip(s: String) -> String:
	var ws := " \t\n\r" + char(11) + char(12)
	var a := 0
	var b := s.length()
	while a < b and ws.contains(s[a]):
		a += 1
	while b > a and ws.contains(s[b - 1]):
		b -= 1
	return s.substr(a, b - a)


## `'.'.join([ i-3<0 and str(n)[:i] or str(n)[i-3:i] for i in range(len(str(n))%3,
## len(str(n))+1, 3) if i ])`: `str(n)` in groups of three digits joined by dots.
static func _group3(n: int) -> String:
	var s := str(n)
	var parts := PackedStringArray()
	for i in range(s.length() % 3, s.length() + 1, 3):
		if i == 0:
			continue
		parts.append(s.substr(0, i) if i - 3 < 0 else s.substr(i - 3, 3))
	return ".".join(parts)


# localeinfo.py:1050 NumberToMoneyString (the EUROPE branch)
static func NumberToMoneyString(n: int) -> String:
	if n <= 0:
		return "0 %s" % _module.get("MONETARY_UNIT0", "")
	return "%s %s" % [_group3(n), _module.get("MONETARY_UNIT0", "")]


# localeinfo.py:1057 MoneyFormat
static func MoneyFormat(n: int) -> String:
	return _group3(n)


# localeinfo.py:1061 NumberToString2
static func NumberToString2(n) -> String:
	return _group3(int(n))


# localeinfo.py:1065 NumberToString
static func NumberToString(n: int) -> String:
	if n <= 0:
		return "0"
	return _group3(n)


# localeinfo.py:1072 NumberToSecondaryCoinString
static func NumberToSecondaryCoinString(n: int) -> String:
	if n <= 0:
		return "0 %s" % _module.get("MONETARY_UNIT_JUN", "")
	return "%s %s" % [_group3(n), _module.get("MONETARY_UNIT_JUN", "")]


static func _flag(name: String) -> bool:
	_import()
	return bool(_module.get(name, false))


static func _text(raw: PackedByteArray, codepage: Variant) -> String:
	var text: Variant = UiUtil.decode_bytes(raw, int(codepage))
	return text if text != null else raw.get_string_from_ascii()


static func _app_call(function: String) -> Variant:
	match function:
		"GetDefaultCodePage":
			return app.GetDefaultCodePage()
		"GetLocaleName":
			return app.GetLocaleName()
		"GetLocalePath":
			return app.GetLocalePath()
		"GetLocaleServiceName":
			return app.GetLocaleServiceName()
		_:
			if _import_error.is_empty():
				_import_error = "app.%s: unknown function" % function
				push_error("localeInfo: " + _import_error)
			return null


## The truth of `app.<name>`; a switch the `app` port does not have is false.
static func _app_flag(name: String) -> bool:
	match name:
		"ENABLE_MULTI_LANGUAGE_SYSTEM":
			return bool(app.ENABLE_MULTI_LANGUAGE_SYSTEM)
		"ENABLE_MULTI_TEXTLINE":
			return bool(app.ENABLE_MULTI_TEXTLINE)
		"ENABLE_FISH_EVENT":
			return bool(app.ENABLE_FISH_EVENT)
		"ENABLE_PREMIUM_PRIVATE_SHOP":
			return bool(app.ENABLE_PREMIUM_PRIVATE_SHOP)
		_:
			return false


static func _log_box(message: String) -> void:
	dbg.LogBox(message)

# --- The intro port (G3). -----------------------------------------------------------------------

# localeinfo.py:108 LoadLocaleData (SUPPORT_NEW_KOREA_SERVER). Only the else branch is ported:
# the IsYMIR() branch compares the server name with Korean text the checked-in file no longer
# has (see the note on localeinfo.py:26) and is dead in the europe Locale. `app.LoadLocaleData`
# loads the item, skill and effect tables (PythonApplication.cpp:921), the game-data port's
# work; while it is not ported the call fails where Python would raise AttributeError. Returns
# true when the original would have returned (its value is ignored, as Python ignored it), false
# with the error pushed when it would have raised.
static func LoadLocaleData() -> bool:
	if IsYMIR():
		push_error("localeInfo.LoadLocaleData: the YMIR branch is not ported")
		return false
	return app.LoadLocaleData(app.GetLocalePath()) != 0


# localeinfo.py:1227 SecondToDHMS, for the whole seconds its callers pass (introSelect: the play
# time in minutes times 60). Floor division / modulo via UiUtil.idiv / UiUtil.imod.
static func SecondToDHMS(time: int) -> String:
	_import()
	var second := UiUtil.imod(time, 60)
	var minute := UiUtil.imod(UiUtil.idiv(time, 60), 60)
	var hour := UiUtil.imod(UiUtil.idiv(UiUtil.idiv(time, 60), 60), 24)
	var day := UiUtil.idiv(UiUtil.idiv(UiUtil.idiv(time, 60), 60), 24)

	var text := ""

	if day > 0:
		text += str(day) + str(_module.get("DAY"))
		text += " "

	if hour > 0:
		text += str(hour) + str(_module.get("HOUR"))
		text += " "

	if minute > 0:
		text += str(minute) + str(_module.get("MINUTE"))
		text += " "

	if second > 0:
		text += str(second) + str(_module.get("SECOND"))

	return text


# localeinfo.py:324 GetAuxiliaryWordType
static func GetAuxiliaryWordType(text: String) -> int:
	_import()
	var textLength := text.length()
	if textLength > 1:
		var singleWord := text.substr(textLength - 1, 1)
		if (singleWord >= "0" and singleWord <= "9") or \
			(singleWord >= "a" and singleWord <= "z") or \
			(singleWord >= "A" and singleWord <= "Z"):
			if not _module["dictSingleWord"].has(singleWord):
				return 1
		elif _module["dictDoubleWord"].has(text.substr(textLength - 2, 2)):
			return 1
	return 0


# localeinfo.py:345 CutMoneyString
static func CutMoneyString(sourceText: String, startIndex: int, endIndex: int, insertingText: String, backText: String) -> String:
	var sourceLength := sourceText.length()
	if sourceLength < startIndex:
		return backText
	var from_idx := maxi(0, sourceLength - endIndex)
	var to_idx := sourceLength - startIndex
	var text := sourceText.substr(from_idx, maxi(0, to_idx - from_idx))
	if text.is_empty():
		return backText
	if int(text) <= 0:
		return backText
	text = str(int(text))
	if not backText.is_empty():
		backText = " " + backText
	return text + insertingText + backText


# localeinfo.py:367 SecondToDHM
static func SecondToDHM(time) -> String:
	_import()
	if time < 60:
		if IsARABIC():
			return "%.2f %s" % [float(time), str(_module.get("SECOND", ""))]
		else:
			return "0" + str(_module.get("MINUTE", ""))
	var t := int(time)
	var minute := UiUtil.imod(UiUtil.idiv(t, 60), 60)
	var hour := UiUtil.imod(UiUtil.idiv(UiUtil.idiv(t, 60), 60), 24)
	var day := UiUtil.idiv(UiUtil.idiv(UiUtil.idiv(t, 60), 60), 24)
	var text := ""
	if day > 0:
		text += str(day) + str(_module.get("DAY", ""))
		text += " "
	if hour > 0:
		text += str(hour) + str(_module.get("HOUR", ""))
		text += " "
	if minute > 0:
		text += str(minute) + str(_module.get("MINUTE", ""))
	return text


# localeinfo.py:394 SecondToHM
static func SecondToHM(time) -> String:
	_import()
	if time < 60:
		if IsARABIC():
			return "%.2f %s" % [float(time), str(_module.get("SECOND", ""))]
		else:
			return "0" + str(_module.get("MINUTE", ""))
	var t := int(time)
	var minute := UiUtil.imod(UiUtil.idiv(t, 60), 60)
	var hour := UiUtil.imod(UiUtil.idiv(t, 60), 60)
	var text := ""
	if hour > 0:
		text += str(hour) + str(_module.get("HOUR", ""))
		text += " "
	if minute > 0:
		text += str(minute) + str(_module.get("MINUTE", ""))
	return text


# localeinfo.py:419 GetAlignmentTitleName
static func GetAlignmentTitleName(alignment: int) -> String:
	_import()
	var titles: Array = _module["TITLE_NAME_LIST"]
	if alignment >= 12000:
		return titles[0]
	elif alignment >= 8000:
		return titles[1]
	elif alignment >= 4000:
		return titles[2]
	elif alignment >= 1000:
		return titles[3]
	elif alignment >= 0:
		return titles[4]
	elif alignment > -4000:
		return titles[5]
	elif alignment > -8000:
		return titles[6]
	elif alignment > -12000:
		return titles[7]
	return titles[8]


# localeinfo.py:703 NumberToShopEXP (app.ENABLE_RENEWAL_SHOPEX)
static func NumberToShopEXP(n: int) -> String:
	if n <= 0:
		return "0 EXP"
	return "%s EXP" % _group3(n)


# localeinfo.py:723 GetLetterImageName
static func GetLetterImageName() -> String:
	return "season1/icon/scroll_close.tga"


# localeinfo.py:725 GetLetterOpenImageName
static func GetLetterOpenImageName() -> String:
	return "season1/icon/scroll_open.tga"


# localeinfo.py:727 GetLetterCloseImageName
static func GetLetterCloseImageName() -> String:
	return "season1/icon/scroll_close.tga"


# localeinfo.py:1011 DO_YOU_SELL_ITEM (EUROPE branch)
static func DO_YOU_SELL_ITEM(sellItemName, sellItemCount: int, sellItemPrice: int):
	_import()
	if sellItemCount > 1:
		return _format(str(_module.get("DO_YOU_SELL_ITEM2", "%s %d %s")), [sellItemName, sellItemCount, NumberToMoneyString(sellItemPrice)])
	else:
		return _format(str(_module.get("DO_YOU_SELL_ITEM1", "%s %s")), [sellItemName, NumberToMoneyString(sellItemPrice)])


# localeinfo.py:1017 DO_YOU_BUY_ITEM (EUROPE branch)
static func DO_YOU_BUY_ITEM(buyItemName, buyItemCount: int, buyItemPrice):
	_import()
	if buyItemCount > 1:
		return _format(str(_module.get("DO_YOU_BUY_ITEM2", "%s %d %s")), [buyItemName, buyItemCount, buyItemPrice])
	else:
		return _format(str(_module.get("DO_YOU_BUY_ITEM1", "%s %s")), [buyItemName, buyItemPrice])


# localeinfo.py:175 GetFullDateFormat (ENABLE_PREMIUM_PRIVATE_SHOP; local time via system timezone bias)
static func GetFullDateFormat(timestamp) -> String:
	if not bool(app.ENABLE_PREMIUM_PRIVATE_SHOP):
		push_error("localeInfo.GetFullDateFormat requires ENABLE_PREMIUM_PRIVATE_SHOP")
		return ""
	var tz_bias: int = int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var dt := Time.get_datetime_dict_from_unix_time(int(timestamp) + tz_bias)
	var hour12: int = int(dt["hour"]) % 12
	if hour12 == 0:
		hour12 = 12
	return "%02d/%02d/%04d - %02d:%02d:%02d" % [
		int(dt["day"]), int(dt["month"]), int(dt["year"]),
		hour12, int(dt["minute"]), int(dt["second"])
	]


# localeinfo.py:178 GetDateFormat (ENABLE_PREMIUM_PRIVATE_SHOP; local time via system timezone bias)
static func GetDateFormat(timestamp) -> String:
	if not bool(app.ENABLE_PREMIUM_PRIVATE_SHOP):
		push_error("localeInfo.GetDateFormat requires ENABLE_PREMIUM_PRIVATE_SHOP")
		return ""
	var tz_bias: int = int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var dt := Time.get_datetime_dict_from_unix_time(int(timestamp) + tz_bias)
	return "%02d/%02d/%04d" % [int(dt["day"]), int(dt["month"]), int(dt["year"])]


# localeinfo.py:181 NumberToMoneyStringNoUnit (ENABLE_PREMIUM_PRIVATE_SHOP)
static func NumberToMoneyStringNoUnit(n) -> String:
	if not bool(app.ENABLE_PREMIUM_PRIVATE_SHOP):
		push_error("localeInfo.NumberToMoneyStringNoUnit requires ENABLE_PREMIUM_PRIVATE_SHOP")
		return "0"
	var v: int = int(n)
	if v <= 0:
		return "0"
	return _group3(v)

## Calls a locale-file callable entry (`SA`/`SNA`/`SAA`/`SAN`) by name, or formats a string entry.
static func Call(key: String, args = []) -> String:
	_import()
	var entry = _module.get(key, null)
	if entry is Callable:
		var arr: Array = args if args is Array else [args]
		if arr.size() == 1:
			return str(entry.call(arr[0]))
		return str(entry.callv(arr))
	if entry != null:
		return _format(str(entry), args)
	return key

# localeinfo.py:1023 REFINE_FAILURE_CAN_NOT_ATTACH (EUROPE branch)
static func REFINE_FAILURE_CAN_NOT_ATTACH(attachedItemName):
	_import()
	return _format(str(_module.get("REFINE_FAILURE_CAN_NOT_ATTACH0", "%s")), attachedItemName)


# localeinfo.py:1026 REFINE_FAILURE_NO_SOCKET (EUROPE branch)
static func REFINE_FAILURE_NO_SOCKET(attachedItemName):
	_import()
	return _format(str(_module.get("REFINE_FAILURE_NO_SOCKET0", "%s")), attachedItemName)


# localeinfo.py:1029 REFINE_FAILURE_NO_GOLD_SOCKET (EUROPE branch)
static func REFINE_FAILURE_NO_GOLD_SOCKET(attachedItemName):
	_import()
	return _format(str(_module.get("REFINE_FAILURE_NO_GOLD_SOCKET0", "%s")), attachedItemName)


# localeinfo.py:1032 HOW_MANY_ITEM_DO_YOU_DROP (EUROPE branch)
static func HOW_MANY_ITEM_DO_YOU_DROP(dropItemName, dropItemCount: int):
	_import()
	if dropItemCount > 1:
		return _format(str(_module.get("HOW_MANY_ITEM_DO_YOU_DROP2", "%s %d")), [dropItemName, dropItemCount])
	else:
		return _format(str(_module.get("HOW_MANY_ITEM_DO_YOU_DROP1", "%s")), dropItemName)


# localeinfo.py:1038 FISHING_NOTIFY (EUROPE branch)
static func FISHING_NOTIFY(isFish, fishName):
	_import()
	if isFish:
		return _format(str(_module.get("FISHING_NOTIFY1", "%s")), fishName)
	else:
		return _format(str(_module.get("FISHING_NOTIFY2", "%s")), fishName)


# localeinfo.py:1044 FISHING_SUCCESS (EUROPE branch)
static func FISHING_SUCCESS(isFish, fishName):
	_import()
	if isFish:
		return _format(str(_module.get("FISHING_SUCCESS1", "%s")), fishName)
	else:
		return _format(str(_module.get("FISHING_SUCCESS2", "%s")), fishName)


# localeinfo.py:1079 NumberToDecimalStringQuickSell
static func NumberToDecimalStringQuickSell(n: int) -> String:
	return _group3(UiUtil.idiv(n, 5))


# localeinfo.py:1082 GetVariableValue
static func GetVariableValue(varName):
	_import()
	var key := str(varName)
	if _module.has(key):
		return str(_module[key])
	return null


# localeinfo.py:1087 GetVariableName
static func GetVariableName(varValue):
	_import()
	var needle := str(varValue)
	for k in _module:
		if _module[k] is String and needle == _module[k]:
			return str(k)
	return null


# localeinfo.py:1093 FormatTime
static func FormatTime(time: int):
	if time == 0:
		return 0
	var m := UiUtil.idiv(time, 60)
	var s := UiUtil.imod(time, 60)
	var h := UiUtil.idiv(m, 60)
	m = UiUtil.imod(m, 60)
	return "%02d:%02d:%02d" % [h, m, s]


# localeinfo.py:1101 FormatTimeSec
static func FormatTimeSec(time: int):
	if time == 0:
		return 0
	var s := UiUtil.imod(time, 10)
	return "%d" % s


# localeinfo.py:1109 SecondToDHMSNew
static func SecondToDHMSNew(time) -> String:
	_import()
	if time < 60:
		return "0" + str(_module.get("MINUTE", ""))
	var t := int(time)
	var second := UiUtil.imod(t, 60)
	var minute := UiUtil.imod(UiUtil.idiv(t, 60), 60)
	var hour := UiUtil.imod(UiUtil.idiv(UiUtil.idiv(t, 60), 60), 24)
	var day := UiUtil.idiv(UiUtil.idiv(UiUtil.idiv(t, 60), 60), 24)
	var text := ""
	if day > 0:
		text += str(day) + str(_module.get("DAY", ""))
		text += " "
	if hour > 0:
		text += str(hour) + str(_module.get("HOUR", ""))
		text += " "
	if minute > 0:
		text += str(minute) + str(_module.get("MINUTE", ""))
	if second > 0:
		text += str(second) + "s"
	return text


# localeinfo.py:1135 SecondToDHMSGift
static func SecondToDHMSGift(time) -> String:
	_import()
	if time < 60:
		return "0" + str(_module.get("MINUTE", ""))
	var t := int(time)
	var minute := UiUtil.imod(UiUtil.idiv(t, 60), 60)
	var hour := UiUtil.imod(UiUtil.idiv(UiUtil.idiv(t, 60), 60), 24)
	var day := UiUtil.idiv(UiUtil.idiv(UiUtil.idiv(t, 60), 60), 24)
	var text := ""
	if day > 0:
		text += str(day) + "z"
	if hour > 0:
		text += str(hour) + "h"
	if minute > 0:
		text += str(minute) + "'"
	return text


# localeinfo.py:1160 NewFormatTime
static func NewFormatTime(time, acDay = false, acHour = false, acMinute = false, acSecond = false, useShortName = false, introSelect = false) -> String:
	var text := ""
	var t := int(time)
	if t < 0:
		t *= -1
		text = "-"
	var second := UiUtil.imod(t, 60)
	var minute: int
	var hour: int
	var day: int
	if introSelect:
		minute = UiUtil.imod(t, 60)
		hour = UiUtil.imod(UiUtil.idiv(t, 60), 24)
		day = UiUtil.idiv(UiUtil.idiv(t, 60), 24)
	else:
		minute = UiUtil.imod(UiUtil.idiv(t, 60), 60)
		hour = UiUtil.imod(UiUtil.idiv(UiUtil.idiv(t, 60), 60), 24)
		day = UiUtil.idiv(UiUtil.idiv(UiUtil.idiv(t, 60), 60), 24)
	if day > 0 and acDay:
		text += str(day) + " "
		if useShortName:
			text += " D. "
		else:
			text += (str(day) + " Day ") if day == 1 else (str(day) + " Days ")
	if hour > 0 and acHour:
		text += str(hour) + " "
		if useShortName:
			text += " H. "
		else:
			text += " Hour " if hour == 1 else " Hours "
	if minute > 0 and acMinute:
		text += str(minute) + " "
		if useShortName:
			text += " Min. "
		else:
			text += " Minute " if minute == 1 else " Minutes "
	if (second > 0 and acSecond) or (day == 0 and hour == 0 and minute == 0):
		text += str(second) + " "
		if useShortName:
			text += " Sec. "
		else:
			text += " Second " if second == 1 else " Seconds "
	return text.substr(0, maxi(0, text.length() - 1))


# localeinfo.py:1221 NumberWithPoint
static func NumberWithPoint(n: int) -> String:
	if n <= 0:
		return "0"
	return _group3(n)


# localeinfo.py:1253 NumberToMoneyStringNEW
static func NumberToMoneyStringNEW(n: int) -> String:
	if n <= 0:
		return "0"
	return _group3(n)
