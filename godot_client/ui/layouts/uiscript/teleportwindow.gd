# Converted from client/root/uiscript/teleportwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "TeleportWindow",
		"style": ["movable", "float"],
		"x": 0,
		"y": 0,
		"width": 221,
		"height": 284,
		"children": [
			{
				"name": "board",
				"type": "board",
				"x": 0,
				"y": 0,
				"width": 221,
				"height": 284,
				"children": [
					{
						"name": "titlebar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 8,
						"y": 8,
						"width": 205,
						"color": "gray",
						"children": [
							{
								"name": "titlename",
								"type": "text",
								"x": 0,
								"y": 3,
								"text": uiScriptLocale.Get("TELEPORTWINDOW_TITLE"),
								"horizontal_align": "center",
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "scrollbar",
						"type": "scrollbar",
						"x": ((221 - 25) + 1),
						"y": (35 + 2),
						"size": ((((300 - 32) - 20) - 12) - 2),
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
