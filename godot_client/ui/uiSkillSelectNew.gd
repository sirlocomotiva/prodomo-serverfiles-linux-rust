class_name uiSkillSelectNew
## Port of `client/root/uiskillselectnew.py`.

const SkillSelectWindowNew = preload("res://ui/uiSkillSelectNew/skill_select_window_new.gd") # uiskillselectnew.py:58

static var _job_dict: Dictionary = {}
static var job_dict: Dictionary: # uiskillselectnew.py:7
	get:
		if _job_dict.is_empty():
			_job_dict = {
				"JOB_WARRIOR": {
					"position": {
						"thinboard_image_index": 0,
						"slot_count": 5,
						"slot_skill_first_index": [1, 16],
					},
					"desc": {
						"header_title": ["Razboinic Corporal", "Razboinic Mental"],
						"footer_title": ["Lupta corp la corp", "Lupta psihica"],
						"footer_desc": [
							localeInfo.Get("ADVANCE_SKILL_SELECT_WARRIOR_SKILL_IMG_DESC_LEFT"),
							localeInfo.Get("ADVANCE_SKILL_SELECT_WARRIOR_SKILL_IMG_DESC_RIGHT"),
						],
					},
				},
				"JOB_ASSASSIN": {
					"position": {
						"thinboard_image_index": 1,
						"slot_count": 5,
						"slot_skill_first_index": [31, 46],
					},
					"desc": {
						"header_title": ["Asasin Lama", "Asasin Arc"],
						"footer_title": ["Lupta corp la corp", "Lupta la departare"],
						"footer_desc": [
							localeInfo.Get("ADVANCE_SKILL_SELECT_ASSASSIN_SKILL_IMG_DESC_LEFT"),
							localeInfo.Get("ADVANCE_SKILL_SELECT_ASSASSIN_SKILL_IMG_DESC_RIGHT"),
						],
					},
				},
				"JOB_SURA": {
					"position": {
						"thinboard_image_index": 2,
						"slot_count": 6,
						"slot_skill_first_index": [61, 76],
					},
					"desc": {
						"header_title": ["Sura Arme Magice", "Sura Magie Neagra"],
						"footer_title": ["Lupta corp la corp", "Lupta magica"],
						"footer_desc": [
							localeInfo.Get("ADVANCE_SKILL_SELECT_SURA_SKILL_IMG_DESC_LEFT"),
							localeInfo.Get("ADVANCE_SKILL_SELECT_SURA_SKILL_IMG_DESC_RIGHT"),
						],
					},
				},
				"JOB_SHAMAN": {
					"position": {
						"thinboard_image_index": 3,
						"slot_count": 6,
						"slot_skill_first_index": [91, 106],
					},
					"desc": {
						"header_title": ["Saman Zmeu", "Saman Vindecare"],
						"footer_title": ["Lupta defensiva corporala", "Lupta ofensiva psihica"],
						"footer_desc": [
							localeInfo.Get("ADVANCE_SKILL_SELECT_SHAMAN_SKILL_IMG_DESC_LEFT"),
							localeInfo.Get("ADVANCE_SKILL_SELECT_SHAMAN_SKILL_IMG_DESC_RIGHT"),
						],
					},
				},
			}
		return _job_dict
	set(v):
		_job_dict = v
