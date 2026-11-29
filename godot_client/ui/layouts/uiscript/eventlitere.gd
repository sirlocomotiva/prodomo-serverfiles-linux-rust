# Converted from client/root/uiscript/eventlitere.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "Letters Event",
		"x": ((SCREEN_WIDTH - 175) - 650),
		"y": ((SCREEN_HEIGHT - 37) - 575),
		"style": ["movable", "float", "animate"],
		"width": 294,
		"height": 334,
		"children": [
			{
				"name": "board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": 294,
				"height": 334,
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 6,
						"y": 7,
						"width": 282,
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 140,
								"y": 3,
								"text": "Letters Event",
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "board_event",
						"type": "image",
						"style": ["attach"],
						"x": 6,
						"y": 28,
						"image": "d:/ymir work/eventlitere/letters_event.tga",
					},
					{
						"name": "board_reward",
						"type": "border_a",
						"x": 47,
						"y": 180,
						"width": 200,
						"height": 110,
					},
					{
						"name": "board_letters",
						"type": "border_a",
						"x": 24,
						"y": 51,
						"width": 245,
						"height": 50,
					},
					{
						"name": "TakeReward",
						"type": "button",
						"x": 98,
						"y": 294,
						"default_image": "d:/ymir work/eventlitere/take_reward_normal.tga",
						"over_image": "d:/ymir work/eventlitere/take_reward_over.tga",
						"down_image": "d:/ymir work/eventlitere/take_reward_down.tga",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
