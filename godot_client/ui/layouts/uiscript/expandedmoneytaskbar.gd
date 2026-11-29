# Converted from client/root/uiscript/expandedmoneytaskbar.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var BOARD_ADD_X: Variant = null
	var BOARD_ADD_X_GAYA: Variant = null
	var BOARD_X: Variant = null
	var BOARD_WIDTH: Variant = null
	var BOARD_HEIGHT: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/game/"
	BOARD_ADD_X = 50
	BOARD_ADD_X_GAYA = (-20)
	BOARD_X = (SCREEN_WIDTH - (140 + BOARD_ADD_X))
	BOARD_WIDTH = (140 + BOARD_ADD_X)
	BOARD_HEIGHT = 50
	window = {
		"name": "ExpandedMoneyTaskbar",
		"x": (BOARD_X - 50),
		"y": (SCREEN_HEIGHT - 70),
		"width": (BOARD_WIDTH + 50),
		"height": BOARD_HEIGHT,
		"style": ["float", "animate"],
		"children": [
			{
				"name": "ExpanedMoneyTaskBar_Board",
				"type": "board",
				"x": 0,
				"y": 0,
				"width": (BOARD_WIDTH + 51),
				"height": BOARD_HEIGHT,
				"children": [
					{
						"name": "Money_Icon",
						"type": "image",
						"x": (26 + BOARD_ADD_X),
						"y": (11 + 2),
						"image": "d:/ymir work/ui/game/windows/money_icon.sub",
					},
					{
						"name": "Money_Slot",
						"type": "button",
						"x": (45 + BOARD_ADD_X),
						"y": (10 + 2),
						"default_image": "d:/ymir work/ui/public/parameter_slot_05.sub",
						"over_image": "d:/ymir work/ui/public/parameter_slot_05.sub",
						"down_image": "d:/ymir work/ui/public/parameter_slot_05.sub",
						"children": [
							{
								"name": "Money",
								"type": "text",
								"x": 3,
								"y": 3,
								"horizontal_align": "right",
								"text_horizontal_align": "right",
								"text": "99999999999999999999999999999",
							},
						],
					},
					{
						"name": "Gem_Icon",
						"type": "image",
						"x": (32 + BOARD_ADD_X_GAYA),
						"y": 15,
						"image": "d:/ymir work/ui/gemshop/gemshop_gemicon.sub",
					},
					{
						"name": "Gem_Slot",
						"type": "button",
						"x": (11 - BOARD_ADD_X_GAYA),
						"y": 12,
						"default_image": "d:/ymir work/ui/public/parameter_slot_00.sub",
						"over_image": "d:/ymir work/ui/public/parameter_slot_00.sub",
						"down_image": "d:/ymir work/ui/public/parameter_slot_00.sub",
						"children": [
							{
								"name": "Gem",
								"type": "text",
								"x": 3,
								"y": 3,
								"horizontal_align": "right",
								"text_horizontal_align": "right",
								"text": "9999",
							},
						],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
