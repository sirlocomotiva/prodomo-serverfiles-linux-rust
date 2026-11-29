# Converted from client/root/uiscript/safeboxwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "SafeboxWindow",
		"x": 100,
		"y": 20,
		"style": ["movable", "float"],
		"width": 176,
		"height": 250,
		"children": [
			{
				"name": "board",
				"type": "board",
				"x": 0,
				"y": 0,
				"width": 176,
				"height": 250,
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 8,
						"y": 7,
						"width": 161,
						"color": "yellow",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 77,
								"y": 3,
								"text": uiScriptLocale.Get("SAFE_TITLE"),
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "ChangePasswordButton",
						"type": "button",
						"x": 0,
						"y": 58,
						"text": uiScriptLocale.Get("SAFE_CHANGE_PASSWORD"),
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"default_image": "d:/ymir work/ui/public/large_button_01.sub",
						"over_image": "d:/ymir work/ui/public/large_button_02.sub",
						"down_image": "d:/ymir work/ui/public/large_button_03.sub",
					},
					{
						"name": "ExitButton",
						"type": "button",
						"x": 0,
						"y": 37,
						"text": uiScriptLocale.Get("CLOSE"),
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"default_image": "d:/ymir work/ui/public/large_button_01.sub",
						"over_image": "d:/ymir work/ui/public/large_button_02.sub",
						"down_image": "d:/ymir work/ui/public/large_button_03.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
