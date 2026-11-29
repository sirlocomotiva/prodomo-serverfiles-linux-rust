class_name uiCharacter
## Port of `client/root/uicharacter.py`.

const CharacterWindow = preload("res://ui/uiCharacter/character_window.gd") # uicharacter.py:93

const SHOW_ONLY_ACTIVE_SKILL: bool = false # uicharacter.py:29
const SHOW_LIMIT_SUPPORT_SKILL_LIST: Array = [] # uicharacter.py:30
const HIDE_SUPPORT_SKILL_POINT: bool = true # uicharacter.py:31
const BLOCK_SUPPORT_SKILL_LIST: Array = [125] # uicharacter.py:33

static var FACE_IMAGE_DICT: Dictionary = {} # uicharacter.py:35
static var quest_slot_listbar: Dictionary = {} # uicharacter.py:50
static var quest_lable_expend_img_path_dict: Dictionary = {} # uicharacter.py:71
static var _quest_label_dict: Dictionary = {}
static var quest_label_dict: Dictionary: # uicharacter.py:82
	get:
		if _quest_label_dict.is_empty():
			_quest_label_dict = {
				0: localeInfo.Get("QUEST_CATEGORY_00"),
				1: localeInfo.Get("QUEST_CATEGORY_01"),
				2: localeInfo.Get("QUEST_CATEGORY_02"),
				3: localeInfo.Get("QUEST_CATEGORY_03"),
				4: localeInfo.Get("QUEST_CATEGORY_04"),
				5: localeInfo.Get("QUEST_CATEGORY_05"),
				6: localeInfo.Get("QUEST_CATEGORY_06"),
				7: localeInfo.Get("QUEST_CATEGORY_07"),
			}
		return _quest_label_dict
	set(v):
		_quest_label_dict = v

static func _static_init() -> void:
	FACE_IMAGE_DICT = {
		playerSettingModule.RACE_WARRIOR_M: "icon/face/warrior_m.tga",
		playerSettingModule.RACE_WARRIOR_W: "icon/face/warrior_w.tga",
		playerSettingModule.RACE_ASSASSIN_M: "icon/face/assassin_m.tga",
		playerSettingModule.RACE_ASSASSIN_W: "icon/face/assassin_w.tga",
		playerSettingModule.RACE_SURA_M: "icon/face/sura_m.tga",
		playerSettingModule.RACE_SURA_W: "icon/face/sura_w.tga",
		playerSettingModule.RACE_SHAMAN_M: "icon/face/shaman_m.tga",
		playerSettingModule.RACE_SHAMAN_W: "icon/face/shaman_w.tga",
	}
	quest_slot_listbar = {
		"name": "Quest_Slot",
		"type": "listbar",
		"x": 0,
		"y": 0,
		"width": 210,
		"height": 20,
		"text": "Quest title",
		"align": "left",
		"horizontal_align": "left",
		"vertical_align": "left",
		"text_horizontal_align": "left",
		"all_align": "left",
		"text_height": 40,
	}
	quest_lable_expend_img_path_dict = {
		0: "d:/ymir work/ui/quest_re/tabcolor_1_main.tga",
		1: "d:/ymir work/ui/quest_re/tabcolor_2_sub.tga",
		2: "d:/ymir work/ui/quest_re/tabcolor_3_levelup.tga",
		3: "d:/ymir work/ui/quest_re/tabcolor_4_event.tga",
		4: "d:/ymir work/ui/quest_re/tabcolor_5_collection.tga",
		5: "d:/ymir work/ui/quest_re/tabcolor_6_system.tga",
		6: "d:/ymir work/ui/quest_re/tabcolor_7_scroll.tga",
		7: "d:/ymir work/ui/quest_re/tabcolor_8_daily.tga",
	}

# uicharacter.py:46 unsigned32
static func unsigned32(n: int) -> int:
	return n & 0xFFFFFFFF
