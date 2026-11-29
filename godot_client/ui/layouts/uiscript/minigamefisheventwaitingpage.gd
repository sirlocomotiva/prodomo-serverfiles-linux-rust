# Converted from client/root/uiscript/minigamefisheventwaitingpage.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var PUBLIC_PATH: Variant = null
	var WINDOW_WIDTH: Variant = null
	var WINDOW_HEIGHT: Variant = null
	var BOARD_WIDTH: Variant = null
	var BOARD_HEIGHT: Variant = null
	var window: Variant = null
	PUBLIC_PATH = "d:/ymir work/ui/public/"
	WINDOW_WIDTH = 288
	WINDOW_HEIGHT = 218
	BOARD_WIDTH = 256
	BOARD_HEIGHT = 138
	window = {
		"name": "MiniGameFishEventWaitingPage",
		"style": ["movable", "float", "animate"],
		"x": (UiUtil.div(SCREEN_WIDTH, 2) - UiUtil.div(WINDOW_WIDTH, 2)),
		"y": (UiUtil.div(SCREEN_HEIGHT, 2) - UiUtil.div(WINDOW_HEIGHT, 2)),
		"width": WINDOW_WIDTH,
		"height": WINDOW_HEIGHT,
		"children": [
			{
				"name": "board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": WINDOW_WIDTH,
				"height": WINDOW_HEIGHT,
				"children": [
					{
						"name": "titlebar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 5,
						"y": 7,
						"width": 276,
						"color": "yellow",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 0,
								"y": 0,
								"text": uiScriptLocale.Get("MINI_GAME_FISH_TITLE"),
								"all_align": "center",
							},
						],
					},
					{
						"name": "desc_board",
						"type": "bar",
						"x": 15,
						"y": 35,
						"width": BOARD_WIDTH,
						"height": BOARD_HEIGHT,
						"children": [
							{
								"name": "right_line",
								"type": "line",
								"x": (BOARD_WIDTH - 1),
								"y": 0,
								"width": 0,
								"height": BOARD_HEIGHT,
								"color": 4289373857,
							},
							{
								"name": "bottom_line",
								"type": "line",
								"x": 0,
								"y": (BOARD_HEIGHT - 1),
								"width": BOARD_WIDTH,
								"height": 0,
								"color": 4289373857,
							},
							{
								"name": "left_line",
								"type": "line",
								"x": 0,
								"y": 0,
								"width": 0,
								"height": BOARD_HEIGHT,
								"color": 4280952097,
							},
							{
								"name": "top_line",
								"type": "line",
								"x": 0,
								"y": 0,
								"width": BOARD_WIDTH,
								"height": 0,
								"color": 4280952097,
							},
						],
					},
					{
						"name": "prev_button",
						"type": "button",
						"x": (WINDOW_WIDTH - 60),
						"y": (WINDOW_HEIGHT - 30),
						"default_image": (PUBLIC_PATH + "public_intro_btn/prev_btn_01.sub"),
						"over_image": (PUBLIC_PATH + "public_intro_btn/prev_btn_02.sub"),
						"down_image": (PUBLIC_PATH + "public_intro_btn/prev_btn_01.sub"),
					},
					{
						"name": "next_button",
						"type": "button",
						"x": (WINDOW_WIDTH - 35),
						"y": (WINDOW_HEIGHT - 30),
						"default_image": (PUBLIC_PATH + "public_intro_btn/next_btn_01.sub"),
						"over_image": (PUBLIC_PATH + "public_intro_btn/next_btn_02.sub"),
						"down_image": (PUBLIC_PATH + "public_intro_btn/next_btn_01.sub"),
					},
					{
						"name": "game_start_button",
						"type": "button",
						"x": 0,
						"y": 35,
						"text": uiScriptLocale.Get("MINI_GAME_FISH_START_TEXT"),
						"vertical_align": "bottom",
						"horizontal_align": "center",
						"default_image": "d:/ymir work/ui/public/large_button_01.sub",
						"over_image": "d:/ymir work/ui/public/large_button_02.sub",
						"down_image": "d:/ymir work/ui/public/large_button_03.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
