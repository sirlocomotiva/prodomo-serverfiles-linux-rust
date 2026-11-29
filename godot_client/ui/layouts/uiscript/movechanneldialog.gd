# Converted from client/root/uiscript/movechanneldialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "MoveChannelDialog",
		"style": ["movable", "float", "ltr", "animate"],
		"x": (UiUtil.div(SCREEN_WIDTH, 2) - UiUtil.div(190, 2)),
		"y": (UiUtil.div(SCREEN_HEIGHT, 2) - 100),
		"width": 0,
		"height": 0,
		"children": [
			{
				"name": "MoveChannelBoard",
				"type": "board",
				"style": ["attach", "ltr"],
				"x": 0,
				"y": 0,
				"width": 0,
				"height": 0,
				"children": [
					{
						"name": "MoveChannelTitle",
						"type": "titlebar",
						"style": ["attach"],
						"x": 6,
						"y": 7,
						"width": (190 - 13),
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 0,
								"y": 0,
								"text": localeInfo.Get("MOVE_CHANNEL_TITLE"),
								"all_align": "center",
							},
						],
					},
					{
						"name": "BlackBoard",
						"type": "thinboard_circle",
						"x": 13,
						"y": 36,
						"width": 0,
						"height": 0,
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
