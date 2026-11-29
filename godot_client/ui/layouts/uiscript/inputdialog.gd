# Converted from client/root/uiscript/inputdialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "InputDialog",
		"x": 0,
		"y": 0,
		"style": ["movable", "float", "animate"],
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
				"title": "",
				"children": [
					{
						"name": "InputSlot",
						"type": "slotbar",
						"x": 0,
						"y": 34,
						"width": 90,
						"height": 18,
						"horizontal_align": "center",
						"children": [
							{
								"name": "InputValue",
								"type": "editline",
								"x": 3,
								"y": 3,
								"width": 90,
								"height": 18,
								"input_limit": 12,
							},
						],
					},
					{
						"name": "AcceptButton",
						"type": "button",
						"x": (((-61) - 5) + 30),
						"y": 58,
						"horizontal_align": "center",
						"text": uiScriptLocale.Get("OK"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
					{
						"name": "CancelButton",
						"type": "button",
						"x": (5 + 30),
						"y": 58,
						"horizontal_align": "center",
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
