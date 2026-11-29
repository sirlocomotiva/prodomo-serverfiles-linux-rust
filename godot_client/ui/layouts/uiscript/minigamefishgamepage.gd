# Converted from client/root/uiscript/minigamefishgamepage.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var WINDOW_WIDTH: Variant = null
	var WINDOW_HEIGHT: Variant = null
	var NORMAL_SLOT_FILE: Variant = null
	var SPECIAL_SLOT_FILE: Variant = null
	var WHITE_COLOR: Variant = null
	var window: Variant = null
	WINDOW_WIDTH = 288
	WINDOW_HEIGHT = 218
	NORMAL_SLOT_FILE = "d:/ymir work/ui/minigame/fish_event/fish_normal_slot.sub"
	SPECIAL_SLOT_FILE = "d:/ymir work/ui/minigame/fish_event/fish_special_slot.sub"
	WHITE_COLOR = 4294967295
	window = {
		"name": "MiniGameFishEventGamePage",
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
						"name": "GameSlotImg",
						"type": "expanded_image",
						"style": ["attach"],
						"x": 14,
						"y": 35,
						"image": "d:/ymir work/ui/minigame/fish_event/fish_grid_slot.sub",
					},
					{
						"name": "GameSlot",
						"type": "grid_table",
						"x": 18,
						"y": 39,
						"start_index": 0,
						"x_count": 6,
						"y_count": 4,
						"x_step": 32,
						"y_step": 32,
					},
					{
						"name": "SpecialItemSlotBG",
						"type": "expanded_image",
						"style": ["attach"],
						"x": 225,
						"y": 54,
						"image": SPECIAL_SLOT_FILE,
					},
					{
						"name": "SpecialItemSlot",
						"type": "slot",
						"x": (225 + 7),
						"y": (54 + 7),
						"width": 32,
						"height": 32,
						"slot": [
							{
								"index": 0,
								"x": 0,
								"y": 0,
								"width": 32,
								"height": 32,
							},
						],
					},
					{
						"name": "NormalItemSlotBG",
						"type": "expanded_image",
						"style": ["attach"],
						"x": 225,
						"y": 105,
						"image": NORMAL_SLOT_FILE,
					},
					{
						"name": "NormalItemSlot",
						"type": "slot",
						"x": (225 + 7),
						"y": (105 + 7),
						"width": 32,
						"height": 32,
						"slot": [
							{
								"index": 0,
								"x": 0,
								"y": 0,
								"width": 32,
								"height": 32,
							},
						],
					},
					{
						"name": "help_button",
						"type": "button",
						"x": 15,
						"y": 177,
						"text": uiScriptLocale.Get("MINI_GAME_FISH_HELP_TEXT"),
						"default_image": "d:/ymir work/ui/public/large_button_01.sub",
						"over_image": "d:/ymir work/ui/public/large_button_02.sub",
						"down_image": "d:/ymir work/ui/public/large_button_03.sub",
					},
					{
						"name": "count_text",
						"type": "text",
						"x": 166,
						"y": 182,
						"text": uiScriptLocale.Get("MINIGAME_FISH_EVENT_USE_COUNT"),
					},
					{
						"name": "use_count_area",
						"type": "expanded_image",
						"style": ["attach"],
						"x": 219,
						"y": 178,
						"image": "d:/ymir work/ui/minigame/fish_event/fish_use_count_area.sub",
					},
					{
						"name": "use_count_window",
						"type": "window",
						"x": 219,
						"y": 178,
						"width": 51,
						"height": 18,
						"style": ["attach"],
						"children": [
							{
								"name": "use_count_text",
								"type": "text",
								"x": 0,
								"y": 0,
								"text": "",
								"color": WHITE_COLOR,
								"all_align": "center",
							},
						],
					},
					{
						"name": "score_completion_effect1",
						"type": "ani_image",
						"x": 10,
						"y": 28,
						"delay": 6,
						"images": [
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff1.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff2.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff3.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff4.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff5.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff6.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff7.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff8.sub",
						],
					},
					{
						"name": "score_completion_effect2",
						"type": "ani_image",
						"x": (10 + 43),
						"y": 28,
						"delay": 6,
						"images": [
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff1.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff2.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff3.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff4.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff5.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff6.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff7.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff8.sub",
						],
					},
					{
						"name": "score_completion_effect3",
						"type": "ani_image",
						"x": ((10 + 43) + 43),
						"y": 28,
						"delay": 6,
						"images": [
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff1.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff2.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff3.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff4.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff5.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff6.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff7.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_eff8.sub",
						],
					},
					{
						"name": "score_completion_text_effect",
						"type": "ani_image",
						"x": 29,
						"y": 61,
						"delay": 0,
						"images": [
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect1.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect5.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect5.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect5.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect5.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect5.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect6.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect6.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect7.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect8.sub",
							"D:/Ymir Work/UI/minigame/rumi/card_completion_effect/card_completion_text_effect9.sub",
						],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
