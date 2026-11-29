# Converted from client/root/uiscript/skillpointresetdialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/public/"
	window = {
		"name": "SkillResetDialog",
		"style": ["float"],
		"x": (UiUtil.div(SCREEN_WIDTH, 2) - 100),
		"y": (UiUtil.div(SCREEN_HEIGHT, 2) - 114),
		"width": 200,
		"height": 228,
		"children": [
			{
				"name": "board",
				"type": "thinboard",
				"x": 0,
				"y": 0,
				"width": 200,
				"height": 98,
				"children": [
					{
						"name": "reset_button",
						"type": "button",
						"x": 10,
						"y": 17,
						"text": "˝şĹłĆ÷ŔÎĆ® ¸®ĽÂ",
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
					{
						"name": "cancel_button",
						"type": "button",
						"x": 10,
						"y": 57,
						"text": "ĂëĽŇ",
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
