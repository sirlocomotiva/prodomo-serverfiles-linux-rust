# Converted from client/root/uiscript/changegradenamedialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "ChangeGradeNameDialog",
		"x": 0,
		"y": 0,
		"style": ["movable", "float"],
		"width": 170,
		"height": 90,
		"children": [
			{
				"name": "Board",
				"type": "board_with_titlebar",
				"x": 0,
				"y": 0,
				"width": 170,
				"height": 90,
				"title": uiScriptLocale.Get("GUILD_GRADE_CHANGE_GRADE_NAME"),
				"children": [
					{
						"name": "GradeNameSlot",
						"type": "image",
						"x": 0,
						"y": 34,
						"horizontal_align": "center",
						"image": "d:/ymir work/ui/public/Parameter_Slot_02.sub",
						"children": [
							{
								"name": "GradeNameValue",
								"type": "editline",
								"x": 3,
								"y": 3,
								"width": 60,
								"height": 18,
								"input_limit": 8,
							},
						],
					},
					{
						"name": "AcceptButton",
						"type": "button",
						"x": ((UiUtil.div(170, 2) - 61) - 5),
						"y": 58,
						"text": uiScriptLocale.Get("OK"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
					{
						"name": "CancelButton",
						"type": "button",
						"x": (UiUtil.div(170, 2) + 5),
						"y": 58,
						"text": uiScriptLocale.Get("CANCEL"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
