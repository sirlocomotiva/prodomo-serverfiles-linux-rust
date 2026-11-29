class_name emotion
## Port of `client/root/emotion.py` (godot_client/PORTING.md).

const EMOTION_CLAP = 1 # emotion.py:7
const EMOTION_CONGRATULATION = 2 # emotion.py:8
const EMOTION_FORGIVE = 3 # emotion.py:9
const EMOTION_ANGRY = 4 # emotion.py:10
const EMOTION_ATTRACTIVE = 5 # emotion.py:11
const EMOTION_SAD = 6 # emotion.py:12
const EMOTION_SHY = 7 # emotion.py:13
const EMOTION_CHEERUP = 8 # emotion.py:14
const EMOTION_BANTER = 9 # emotion.py:15
const EMOTION_JOY = 10 # emotion.py:16
const EMOTION_CHEERS_1 = 11 # emotion.py:17
const EMOTION_CHEERS_2 = 12 # emotion.py:18
const EMOTION_DANCE_1 = 13 # emotion.py:19
const EMOTION_DANCE_2 = 14 # emotion.py:20
const EMOTION_DANCE_3 = 15 # emotion.py:21
const EMOTION_DANCE_4 = 16 # emotion.py:22
const EMOTION_DANCE_5 = 17 # emotion.py:23
const EMOTION_DANCE_6 = 18 # emotion.py:24
const EMOTION_KISS = 51 # emotion.py:25
const EMOTION_FRENCH_KISS = 52 # emotion.py:26
const EMOTION_SLAP = 53 # emotion.py:27

# emotion.py:29 (app.ENABLE_EXPRESSING_EMOTION)
const EMOTION_PUSH_UP = 60 # emotion.py:30
const EMOTION_DANCE_7 = 61 # emotion.py:31
const EMOTION_EXERCISE = 62 # emotion.py:32
const EMOTION_DOZE = 63 # emotion.py:33
const EMOTION_SELFIE = 64 # emotion.py:34
const EMOTION_CHARGING = 65 # emotion.py:35
const EMOTION_NOSAY = 66 # emotion.py:36
const EMOTION_WEATHER_1 = 67 # emotion.py:37
const EMOTION_WEATHER_2 = 68 # emotion.py:38
const EMOTION_WEATHER_3 = 69 # emotion.py:39
const EMOTION_HUNGRY = 70 # emotion.py:40
const EMOTION_SIREN = 71 # emotion.py:41
const EMOTION_LETTER = 72 # emotion.py:42
const EMOTION_CALL = 73 # emotion.py:43
const EMOTION_CELEBRATION = 74 # emotion.py:44
const EMOTION_ALCOHOL = 75 # emotion.py:45
const EMOTION_BUSY = 76 # emotion.py:46
const EMOTION_WHIRL = 77 # emotion.py:47
const EMOTION_SMH = 78 # emotion.py:48

static var _emotion_dict: Dictionary = {}
static var EMOTION_DICT: Dictionary: # emotion.py:50
	get:
		if _emotion_dict.is_empty():
			_emotion_dict = {
				EMOTION_CLAP: {"name": localeInfo.Get("EMOTION_CLAP"), "command": "/clap"},
				EMOTION_DANCE_1: {"name": localeInfo.Get("EMOTION_DANCE_1"), "command": "/dance1"},
				EMOTION_DANCE_2: {"name": localeInfo.Get("EMOTION_DANCE_2"), "command": "/dance2"},
				EMOTION_DANCE_3: {"name": localeInfo.Get("EMOTION_DANCE_3"), "command": "/dance3"},
				EMOTION_DANCE_4: {"name": localeInfo.Get("EMOTION_DANCE_4"), "command": "/dance4"},
				EMOTION_DANCE_5: {"name": localeInfo.Get("EMOTION_DANCE_5"), "command": "/dance5"},
				EMOTION_DANCE_6: {"name": localeInfo.Get("EMOTION_DANCE_6"), "command": "/dance6"},
				EMOTION_CONGRATULATION: {"name": localeInfo.Get("EMOTION_CONGRATULATION"), "command": "/congratulation"},
				EMOTION_FORGIVE: {"name": localeInfo.Get("EMOTION_FORGIVE"), "command": "/forgive"},
				EMOTION_ANGRY: {"name": localeInfo.Get("EMOTION_ANGRY"), "command": "/angry"},
				EMOTION_ATTRACTIVE: {"name": localeInfo.Get("EMOTION_ATTRACTIVE"), "command": "/attractive"},
				EMOTION_SAD: {"name": localeInfo.Get("EMOTION_SAD"), "command": "/sad"},
				EMOTION_SHY: {"name": localeInfo.Get("EMOTION_SHY"), "command": "/shy"},
				EMOTION_CHEERUP: {"name": localeInfo.Get("EMOTION_CHEERUP"), "command": "/cheerup"},
				EMOTION_BANTER: {"name": localeInfo.Get("EMOTION_BANTER"), "command": "/banter"},
				EMOTION_JOY: {"name": localeInfo.Get("EMOTION_JOY"), "command": "/joy"},
				EMOTION_CHEERS_1: {"name": localeInfo.Get("EMOTION_CHEERS_1"), "command": "/cheer1"},
				EMOTION_CHEERS_2: {"name": localeInfo.Get("EMOTION_CHEERS_2"), "command": "/cheer2"},
				EMOTION_KISS: {"name": localeInfo.Get("EMOTION_CLAP_KISS"), "command": "/kiss"},
				EMOTION_FRENCH_KISS: {"name": localeInfo.Get("EMOTION_FRENCH_KISS"), "command": "/french_kiss"},
				EMOTION_SLAP: {"name": localeInfo.Get("EMOTION_SLAP"), "command": "/slap"},
				EMOTION_PUSH_UP: {"name": localeInfo.Get("EMOTION_PUSH_UP"), "command": "/pushup"},
				EMOTION_DANCE_7: {"name": localeInfo.Get("EMOTION_DANCE_7"), "command": "/dance7"},
				EMOTION_EXERCISE: {"name": localeInfo.Get("EMOTION_EXERCISE"), "command": "/exercise"},
				EMOTION_DOZE: {"name": localeInfo.Get("EMOTION_DOZE"), "command": "/doze"},
				EMOTION_SELFIE: {"name": localeInfo.Get("EMOTION_SELFIE"), "command": "/selfie"},
				EMOTION_CHARGING: {"name": localeInfo.Get("EMOTION_CHARGING"), "command": "(charging)"},
				EMOTION_NOSAY: {"name": localeInfo.Get("EMOTION_NOSAY"), "command": "(nosay)"},
				EMOTION_WEATHER_1: {"name": localeInfo.Get("EMOTION_WEATHER_1"), "command": "(weather1)"},
				EMOTION_WEATHER_2: {"name": localeInfo.Get("EMOTION_WEATHER_2"), "command": "(weather2)"},
				EMOTION_WEATHER_3: {"name": localeInfo.Get("EMOTION_WEATHER_3"), "command": "(weather3)"},
				EMOTION_HUNGRY: {"name": localeInfo.Get("EMOTION_HUNGRY"), "command": "(hungry)"},
				EMOTION_SIREN: {"name": localeInfo.Get("EMOTION_SIREN"), "command": "(siren)"},
				EMOTION_LETTER: {"name": localeInfo.Get("EMOTION_LETTER"), "command": "(letter)"},
				EMOTION_CALL: {"name": localeInfo.Get("EMOTION_CALL"), "command": "(call)"},
				EMOTION_CELEBRATION: {"name": localeInfo.Get("EMOTION_CELEBRATION"), "command": "(celebration)"},
				EMOTION_ALCOHOL: {"name": localeInfo.Get("EMOTION_ALCOHOL"), "command": "(alcohol)"},
				EMOTION_BUSY: {"name": localeInfo.Get("EMOTION_BUSY"), "command": "(busy)"},
				EMOTION_WHIRL: {"name": localeInfo.Get("EMOTION_WHIRL"), "command": "(whirl)"},
			}
		return _emotion_dict
	set(v):
		_emotion_dict = v
static var ICON_DICT: Dictionary = {} # emotion.py:92
static var ANI_DICT: Dictionary = {} # emotion.py:140


static func _static_init() -> void:
	ICON_DICT = {
		EMOTION_CLAP: "d:/ymir work/ui/game/windows/emotion_clap.sub",
		EMOTION_CHEERS_1: "d:/ymir work/ui/game/windows/emotion_cheers_1.sub",
		EMOTION_CHEERS_2: "d:/ymir work/ui/game/windows/emotion_cheers_2.sub",
		EMOTION_CONGRATULATION: "icon/action/congratulation.tga",
		EMOTION_FORGIVE: "icon/action/forgive.tga",
		EMOTION_ANGRY: "icon/action/angry.tga",
		EMOTION_ATTRACTIVE: "icon/action/attractive.tga",
		EMOTION_SAD: "icon/action/sad.tga",
		EMOTION_SHY: "icon/action/shy.tga",
		EMOTION_CHEERUP: "icon/action/cheerup.tga",
		EMOTION_BANTER: "icon/action/banter.tga",
		EMOTION_JOY: "icon/action/joy.tga",
		EMOTION_DANCE_1: "icon/action/dance1.tga",
		EMOTION_DANCE_2: "icon/action/dance2.tga",
		EMOTION_DANCE_3: "icon/action/dance3.tga",
		EMOTION_DANCE_4: "icon/action/dance4.tga",
		EMOTION_DANCE_5: "icon/action/dance5.tga",
		EMOTION_DANCE_6: "icon/action/dance6.tga",
		EMOTION_KISS: "d:/ymir work/ui/game/windows/emotion_kiss.sub",
		EMOTION_FRENCH_KISS: "d:/ymir work/ui/game/windows/emotion_french_kiss.sub",
		EMOTION_SLAP: "d:/ymir work/ui/game/windows/emotion_slap.sub",
		EMOTION_PUSH_UP: "icon/action/pushup.tga",
		EMOTION_DANCE_7: "icon/action/dance7.tga",
		EMOTION_EXERCISE: "icon/action/exercise.tga",
		EMOTION_DOZE: "icon/action/doze.tga",
		EMOTION_SELFIE: "icon/action/selfie.tga",
		EMOTION_CHARGING: "icon/action/charging.tga",
		EMOTION_NOSAY: "icon/action/nosay.tga",
		EMOTION_WEATHER_1: "icon/action/weather1.tga",
		EMOTION_WEATHER_2: "icon/action/weather2.tga",
		EMOTION_WEATHER_3: "icon/action/weather3.tga",
		EMOTION_HUNGRY: "icon/action/hungry.tga",
		EMOTION_SIREN: "icon/action/siren.tga",
		EMOTION_LETTER: "icon/action/letter.tga",
		EMOTION_CALL: "icon/action/call.tga",
		EMOTION_CELEBRATION: "icon/action/celebration.tga",
		EMOTION_ALCOHOL: "icon/action/alcohol.tga",
		EMOTION_BUSY: "icon/action/busy.tga",
		EMOTION_WHIRL: "icon/action/whirl.tga",
	}

	ANI_DICT = {
		chr.MOTION_CLAP: "clap.msa",
		chr.MOTION_CHEERS_1: "cheers_1.msa",
		chr.MOTION_CHEERS_2: "cheers_2.msa",
		chr.MOTION_DANCE_1: "dance_1.msa",
		chr.MOTION_DANCE_2: "dance_2.msa",
		chr.MOTION_DANCE_3: "dance_3.msa",
		chr.MOTION_DANCE_4: "dance_4.msa",
		chr.MOTION_DANCE_5: "dance_5.msa",
		chr.MOTION_DANCE_6: "dance_6.msa",
		chr.MOTION_CONGRATULATION: "congratulation.msa",
		chr.MOTION_FORGIVE: "forgive.msa",
		chr.MOTION_ANGRY: "angry.msa",
		chr.MOTION_ATTRACTIVE: "attractive.msa",
		chr.MOTION_SAD: "sad.msa",
		chr.MOTION_SHY: "shy.msa",
		chr.MOTION_CHEERUP: "cheerup.msa",
		chr.MOTION_BANTER: "banter.msa",
		chr.MOTION_JOY: "joy.msa",
		chr.MOTION_FRENCH_KISS_WITH_WARRIOR: "french_kiss_with_warrior.msa",
		chr.MOTION_FRENCH_KISS_WITH_ASSASSIN: "french_kiss_with_assassin.msa",
		chr.MOTION_FRENCH_KISS_WITH_SURA: "french_kiss_with_sura.msa",
		chr.MOTION_FRENCH_KISS_WITH_SHAMAN: "french_kiss_with_shaman.msa",
		chr.MOTION_KISS_WITH_WARRIOR: "kiss_with_warrior.msa",
		chr.MOTION_KISS_WITH_ASSASSIN: "kiss_with_assassin.msa",
		chr.MOTION_KISS_WITH_SURA: "kiss_with_sura.msa",
		chr.MOTION_KISS_WITH_SHAMAN: "kiss_with_shaman.msa",
		chr.MOTION_SLAP_HIT_WITH_WARRIOR: "slap_hit.msa",
		chr.MOTION_SLAP_HIT_WITH_ASSASSIN: "slap_hit.msa",
		chr.MOTION_SLAP_HIT_WITH_SURA: "slap_hit.msa",
		chr.MOTION_SLAP_HIT_WITH_SHAMAN: "slap_hit.msa",
		chr.MOTION_SLAP_HURT_WITH_WARRIOR: "slap_hurt.msa",
		chr.MOTION_SLAP_HURT_WITH_ASSASSIN: "slap_hurt.msa",
		chr.MOTION_SLAP_HURT_WITH_SURA: "slap_hurt.msa",
		chr.MOTION_SLAP_HURT_WITH_SHAMAN: "slap_hurt.msa",
	}
	if app.ENABLE_EXPRESSING_EMOTION:
		ANI_DICT[chr.EMOTION_PUSH_UP] = "pushup.msa"
		ANI_DICT[chr.EMOTION_DANCE_7] = "dance_7.msa"
		ANI_DICT[chr.EMOTION_EXERCISE] = "exercise.msa"
		ANI_DICT[chr.EMOTION_DOZE] = "doze.msa"
		ANI_DICT[chr.EMOTION_SELFIE] = "selfie.msa"


# emotion.py:185 __RegisterSharedEmotionAnis
static func __RegisterSharedEmotionAnis(mode, path) -> void:
	chrmgr.SetPathName(path)
	chrmgr.RegisterMotionMode(mode)
	for key in ANI_DICT:
		chrmgr.RegisterMotionData(mode, key, ANI_DICT[key])


# emotion.py:192 RegisterEmotionAnis
static func RegisterEmotionAnis(path: String) -> void:
	var actionPath := path + "action/"
	var weddingPath := path + "wedding/"

	__RegisterSharedEmotionAnis(chr.MOTION_MODE_GENERAL, actionPath)
	__RegisterSharedEmotionAnis(chr.MOTION_MODE_WEDDING_DRESS, actionPath)

	chrmgr.SetPathName(weddingPath)
	chrmgr.RegisterMotionMode(chr.MOTION_MODE_WEDDING_DRESS)
	chrmgr.RegisterMotionData(chr.MOTION_MODE_WEDDING_DRESS, chr.MOTION_WAIT, "wait.msa")
	chrmgr.RegisterMotionData(chr.MOTION_MODE_WEDDING_DRESS, chr.MOTION_WALK, "walk.msa")
	chrmgr.RegisterMotionData(chr.MOTION_MODE_WEDDING_DRESS, chr.MOTION_RUN, "walk.msa")


# emotion.py:205 RegisterEmotionIcons
static func RegisterEmotionIcons() -> void:
	for key in ICON_DICT:
		player.RegisterEmotionIcon(key, ICON_DICT[key])
