# Converted from client/root/uiscript/rankingwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT_PATH: Variant = null
	var RANKING_PATH: Variant = null
	var window: Variant = null
	ROOT_PATH = "d:/ymir work/ui/public/"
	RANKING_PATH = "d:/ymir work/ui/ranking/"
	window = {
		"name": "Rank",
		"style": ["movable", "float"],
		"x": 0,
		"y": 0,
		"width": 340,
		"height": 450,
		"children": [
			{
				"name": "board",
				"type": "board",
				"x": 0,
				"y": 0,
				"width": 340,
				"height": 450,
				"children": [
					{
						"name": "titlebar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 10,
						"y": 8,
						"width": (340 - 15),
						"color": "gray",
						"children": [
							{
								"name": "titlename",
								"type": "text",
								"x": 0,
								"y": 3,
								"horizontal_align": "center",
								"text_horizontal_align": "center",
								"outline": 1,
								"text": uiScriptLocale.Get("RANKING_WINDOW_TITLE"),
							},
						],
					},
					{
						"name": "background",
						"type": "boxed_board",
						"x": 6,
						"y": 28,
						"width": (340 - 12),
						"height": 294,
					},
					{
						"name": "bar_new",
						"type": "expanded_image",
						"x": 8,
						"y": 30,
						"x_scale": 1.0,
						"y_scale": 1.0,
						"image": (RANKING_PATH + "bar/bar.tga"),
					},
					{
						"name": "CategoriesTitle",
						"type": "image",
						"x": 6,
						"y": (342 - 22),
						"image": (RANKING_PATH + "categories_label.tga"),
						"children": [
							{
								"name": "CategoriesText",
								"type": "text",
								"x": 0,
								"y": 3,
								"text": uiScriptLocale.Get("RANKING_WINDOW_CATEGORIES"),
								"text_horizontal_align": "center",
								"horizontal_align": "center",
								"outline": 1,
							},
						],
					},
					{
						"name": "CategoriesBox",
						"type": "boxed_board",
						"x": 6,
						"y": 342,
						"width": 160,
						"height": 100,
					},
					{
						"name": "CategoryBox",
						"type": "listboxex",
						"x": 6,
						"y": 342,
						"width": 160,
						"height": 100,
					},
					{
						"name": "RewardsLabel",
						"type": "image",
						"x": (6 + 160),
						"y": (342 - 22),
						"image": (RANKING_PATH + "reward_label.tga"),
						"children": [
							{
								"name": "CategoriesText",
								"type": "text",
								"x": 0,
								"y": 3,
								"text": uiScriptLocale.Get("RANKING_WINDOW_REWARDS"),
								"text_horizontal_align": "center",
								"horizontal_align": "center",
								"outline": 1,
							},
							{
								"name": "PrevButton",
								"type": "button",
								"x": 2,
								"y": 2,
								"default_image": (RANKING_PATH + "prev_button01.tga"),
								"over_image": (RANKING_PATH + "prev_button02.tga"),
								"down_image": (RANKING_PATH + "prev_button01.tga"),
							},
							{
								"name": "NextButton",
								"type": "button",
								"x": 142,
								"y": 2,
								"default_image": (RANKING_PATH + "next_button01.tga"),
								"over_image": (RANKING_PATH + "next_button02.tga"),
								"down_image": (RANKING_PATH + "next_button01.tga"),
							},
						],
					},
					{
						"name": "RewardsBoxBoard",
						"type": "boxed_board",
						"x": (6 + 160),
						"y": 342,
						"width": 167,
						"height": 100,
						"children": [
							{
								"name": "ItemSlot",
								"type": "slot",
								"x": 0,
								"y": 2,
								"image": (RANKING_PATH + "slot_32x96.tga"),
								"width": 32,
								"height": 96,
								"slot": [
									{
										"index": 0,
										"x": 0,
										"y": 0,
										"width": 32,
										"height": 96,
									},
								],
							},
							{
								"name": "RewardName",
								"type": "text",
								"x": 36,
								"y": 8,
								"text": "",
								"outline": 1,
							},
							{
								"name": "RewardPlace",
								"type": "text",
								"x": 36,
								"y": (8 + 20),
								"text": "",
								"outline": 1,
							},
						],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
