# Converted from client/locale/common/ui/webwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	var WEB_WIDTH: Variant = null
	var WEB_HEIGHT: Variant = null
	if (bool((SCREEN_WIDTH >= 1036)) and bool((SCREEN_HEIGHT >= 695))):
		WEB_WIDTH = 1016
		WEB_HEIGHT = 655
	else:
		WEB_WIDTH = 740
		WEB_HEIGHT = 550
	window = {
		"name": "MallWindow",
		"x": 0,
		"y": 0,
		"style": ["movable", "float"],
		"width": (WEB_WIDTH + 20),
		"height": (WEB_HEIGHT + 40),
		"children": [
			{
				"name": "board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": (WEB_WIDTH + 20),
				"height": (WEB_HEIGHT + 40),
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 8,
						"y": 7,
						"width": (WEB_WIDTH + 10),
						"color": "yellow",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 50,
								"y": 3,
								"text": uiScriptLocale.Get("SYSTEM_MALL"),
								"text_horizontal_align": "center",
							},
						],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
