# Converted from client/root/uiscript/minigamewindowcards.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var RUMI_ROOT: Variant = null
	var window: Variant = null
	RUMI_ROOT = "d:/ymir work/ui/minigame/rumi/"
	window = {
		"name": "MiniGameWindowCards",
		"x": ((SCREEN_WIDTH - 136) - 100),
		"y": 15,
		"width": 100,
		"height": 58,
		"children": [
			{
				"name": "mini_game_window_cards",
				"type": "window",
				"x": 0,
				"y": 0,
				"width": 100,
				"height": 58,
				"children": [
					{
						"name": "minigame_rumi_button",
						"type": "button",
						"x": 0,
						"y": 0,
						"default_image": (RUMI_ROOT + "rumi_button_min.sub"),
						"over_image": (RUMI_ROOT + "rumi_button_min.sub"),
						"down_image": (RUMI_ROOT + "rumi_button_min.sub"),
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
