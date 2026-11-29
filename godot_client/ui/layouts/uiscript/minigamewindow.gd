# Converted from client/root/uiscript/minigamewindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "MiniGameWindow",
		"x": ((SCREEN_WIDTH - 190) - 100),
		"y": 15,
		"width": 100,
		"height": 58,
		"children": [
			{
				"name": "mini_game_window",
				"type": "window",
				"x": 0,
				"y": 0,
				"width": 100,
				"height": 58,
			},
		],
	}
	return window if window is Dictionary else {}
