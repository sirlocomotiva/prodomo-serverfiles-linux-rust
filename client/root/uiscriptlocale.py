import app

AUTOBAN_QUIZ_ANSWER = "ANSWER"
AUTOBAN_QUIZ_REFRESH = "REFRESH"
AUTOBAN_QUIZ_REST_TIME = "REST_TIME"

OPTION_SHADOW = "SHADOW"

CODEPAGE = str(app.GetDefaultCodePage())

#CUBE_TITLE = "Cube Window"

def LoadLocaleFile(srcFileName, localeDict):
	localeDict["CUBE_INFO_TITLE"] = "Recipe"
	localeDict["CUBE_REQUIRE_MATERIAL"] = "Requirements"
	localeDict["CUBE_REQUIRE_MATERIAL_OR"] = "or"

	try:
		lines = open(srcFileName, "r").readlines()
	except IOError:
		import dbg
		dbg.LogBox("LoadUIScriptLocaleError(%(srcFileName)s)" % locals())
		app.Abort()

	for line in lines:
		tokens = line[:-1].split("\t")
		
		if app.ENABLE_MULTI_TEXTLINE:
			for k in range(1, len(tokens)):
				tokens[k] = tokens[k].replace("\\n", "\n")
				
		if len(tokens) >= 2:
			localeDict[tokens[0]] = tokens[1]

		else:
			print len(tokens), lines.index(line), line


if "locale/ymir" == app.GetLocalePath():

	LOCALE_UISCRIPT_PATH	= "locale/ymir_ui/"

	WINDOWS_PATH	= "d:/ymir work/ui/game/949_windows/"
	SELECT_PATH		= "d:/ymir work/ui/intro/949_select/"
	GUILD_PATH		= "d:/ymir work/ui/game/949_guild/"
	EMPIRE_PATH		= "d:/ymir work/ui/intro/949_empire/"
	MAPNAME_PATH		= "locale/ymir_ui/mapname/"
	LOGIN_PATH		= "d:/ymir work/ui/intro/949_login/"

	JOBDESC_WARRIOR_PATH	= "locale/ymir/desc_warrior.txt"
	JOBDESC_ASSASSIN_PATH	= "locale/ymir/desc_assassin.txt"
	JOBDESC_SURA_PATH		= "locale/ymir/desc_sura.txt"
	JOBDESC_SHAMAN_PATH		= "locale/ymir/desc_shaman.txt"


	EMPIREDESC_A = "locale/ymir/desc_empire_a.txt"
	EMPIREDESC_B = "locale/ymir/desc_empire_b.txt"
	EMPIREDESC_C = "locale/ymir/desc_empire_c.txt"

	LOCALE_INTERFACE_FILE_NAME = "locale/ymir/locale_interface.txt"
else:
	if "HONGKONG" == app.GetLocaleServiceName():
		name = "locale/hongkong"
	elif "JAPAN" == app.GetLocaleServiceName():
		name = "locale/japan"
	elif "TAIWAN" == app.GetLocaleServiceName():
		name = "locale/taiwan"
	elif "NEWCIBN" == app.GetLocaleServiceName():
		name = "locale/newcibn"
	elif "EUROPE" == app.GetLocaleServiceName():
		name = app.GetLocalePath()
	else:
		name = "locale/ymir"

	if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
		LOCALE_UISCRIPT_PATH = "locale/common/ui/"
	else:
		LOCALE_UISCRIPT_PATH = "%s/ui/" % (name)
	if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
		LOGIN_PATH = "locale/common/ui/login/"
	else:
		LOGIN_PATH = "%s/ui/login/" % (name)
	EMPIRE_PATH = "%s/ui/empire/" % (name)
	if app.ENABLE_MULTI_LANGUAGE_SYSTEM:
		GUILD_PATH = "locale/common/ui/guild/"
	else:
		GUILD_PATH = "%s/ui/guild/" % (name)
	SELECT_PATH = "locale/common/ui/select/" #% (name)
	WINDOWS_PATH = "locale/common/ui/windows/" #% (name)
	MAPNAME_PATH = "locale/common/ui/mapname/" #% (name)

	JOBDESC_WARRIOR_PATH = "locale/jobdesc_warrior/%s.txt" % app.GetLocaleName()
	JOBDESC_ASSASSIN_PATH = "locale/jobdesc_assassin/%s.txt" % app.GetLocaleName()
	JOBDESC_SURA_PATH = "locale/jobdesc_sura/%s.txt" % app.GetLocaleName()
	JOBDESC_SHAMAN_PATH = "locale/jobdesc_shaman/%s.txt" % app.GetLocaleName()

	EMPIREDESC_A = "locale/empiredesc_a/%s.txt" % app.GetLocaleName()
	EMPIREDESC_B = "locale/empiredesc_b/%s.txt" % app.GetLocaleName()
	EMPIREDESC_C = "locale/empiredesc_c/%s.txt" % app.GetLocaleName()

	CARDS_DESC = "locale/minigame_okeycard/%s.txt" % app.GetLocaleName()

	WORLD_BOSS_DESC_FILE = "locale/world_boss/%s.txt" % app.GetLocaleName()

if app.ENABLE_FISH_EVENT:
	FISH_EVENT_DESC_FILE_NAME = "locale/fish_event/%s.txt" % app.GetLocaleName()

	LOCALE_INTERFACE_FILE_NAME = "locale/locale_interface/%s.txt" % app.GetLocaleName()# % (name)

tipList = "%s/loading_tips.txt" % (name)

LoadLocaleFile(LOCALE_INTERFACE_FILE_NAME, locals())

