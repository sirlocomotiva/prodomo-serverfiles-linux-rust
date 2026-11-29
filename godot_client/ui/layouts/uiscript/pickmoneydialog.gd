# Converted from client/root/uiscript/pickmoneydialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "PickMoneyDialog",
		"x": 100,
		"y": 100,
		"style": ["movable", "float", "animate"],
		"width": 170,
		"height": 90,
		"children": [
			{
				"name": "board",
				"type": "board_with_titlebar",
				"x": 0,
				"y": 0,
				"width": 170,
				"height": 90,
				"title": uiScriptLocale.Get("PICK_MONEY_TITLE"),
				"children": [
					{
						"name": "money_slot",
						"type": "image",
						"x": 20,
						"y": 34,
						"image": "d:/ymir work/ui/public/Parameter_Slot_02.sub",
						"children": [
							{
								"name": "money_value",
								"type": "editline",
								"x": 3,
								"y": 2,
								"width": 60,
								"height": 18,
								"input_limit": 6,
								"only_number": 1,
								"text": "1",
							},
							{
								"name": "max_value",
								"type": "text",
								"x": 63,
								"y": 3,
								"text": "/ 999999",
							},
						],
					},
					{
						"name": "accept_button",
						"type": "button",
						"x": ((UiUtil.div(170, 2) - 61) - 5),
						"y": 58,
						"text": uiScriptLocale.Get("OK"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
					{
						"name": "cancel_button",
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
