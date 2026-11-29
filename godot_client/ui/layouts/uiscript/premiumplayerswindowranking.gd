# Converted from client/root/uiscript/premiumplayerswindowranking.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var PATH: Variant = null
	var WINDOW_WIDTH: Variant = null
	var WINDOW_HEIGHT: Variant = null
	var window: Variant = null
	PATH = "d:/ymir work/ui/premium_prodomo/"
	WINDOW_WIDTH = 205
	WINDOW_HEIGHT = 305
	window = {
		"name": "PremiumPlayersWindowRanking",
		"style": ["float", "movable"],
		"x": 310,
		"y": 100,
		"width": WINDOW_WIDTH,
		"height": WINDOW_HEIGHT,
		"children": [
			{
				"name": "board",
				"type": "board_with_titlebar",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": WINDOW_WIDTH,
				"height": WINDOW_HEIGHT,
				"title": "Jucători Premium",
				"children": [
					{
						"name": "RankingTitle",
						"type": "image",
						"x": 11,
						"y": 33,
						"image": (PATH + "ranking_list_header.png"),
						"children": [
							{
								"name": "RankingTitlePos",
								"type": "text",
								"x": 8,
								"y": 3,
								"text": "Poziţia",
							},
							{
								"name": "RankingTitleName",
								"type": "text",
								"x": 100,
								"y": 3,
								"text": "Nume",
							},
						],
					},
					{
						"name": "RankingBoard",
						"type": "thinboard",
						"x": 8,
						"y": 55,
						"width": 188,
						"height": 240,
						"children": [
							{
								"name": "ScrollBar",
								"type": "scrollbar",
								"x": 182,
								"y": 1,
								"size": 238,
							},
						],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
