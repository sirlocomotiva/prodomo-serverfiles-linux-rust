# Converted from client/root/uiscript/biologistwindowrenewal.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var WINDOW_WIDTH: Variant = null
	var WINDOW_HEIGHT: Variant = null
	var PATH: Variant = null
	var window: Variant = null
	WINDOW_WIDTH = 330
	WINDOW_HEIGHT = (270 + 33)
	PATH = "d:/ymir work/ui/public/biologist_system/"
	window = {
		"name": "BiologistWindow",
		"style": ["float", "movable", "animate"],
		"x": (UiUtil.div(SCREEN_WIDTH, 2) - UiUtil.div(WINDOW_WIDTH, 2)),
		"y": (UiUtil.div(SCREEN_HEIGHT, 2) - UiUtil.div(WINDOW_HEIGHT, 2)),
		"width": WINDOW_WIDTH,
		"height": WINDOW_HEIGHT,
		"children": [
			{
				"name": "board",
				"type": "board_with_titlebar",
				"x": 0,
				"y": 0,
				"width": WINDOW_WIDTH,
				"height": WINDOW_HEIGHT,
				"title": uiScriptLocale.Get("BIOLOGIST_WINDOW_TITLE"),
				"children": [
					{
						"name": "BoardBackground",
						"type": "thinboard",
						"x": 10,
						"y": 32,
						"width": (WINDOW_WIDTH - 20),
						"height": (WINDOW_HEIGHT - 44),
						"children": [
							{
								"name": "AttachedBoard",
								"type": "image",
								"x": 2,
								"y": 4,
								"image": (PATH + "bg_attach_base.png"),
								"children": [
									{
										"name": "ObjectNameValue",
										"type": "text",
										"x": 151,
										"y": 2,
										"text": "item_req (0/0)",
										"text_horizontal_align": "center",
										"color": 4294753419,
									},
									{
										"name": "TimeOutTitle",
										"type": "text",
										"x": 151,
										"y": 90,
										"text": uiScriptLocale.Get("BIOLOGIST_LIMIT_TIME_TITLE"),
										"text_horizontal_align": "center",
										"color": 4291786034,
									},
									{
										"name": "TimeOutValue",
										"type": "text",
										"x": 151,
										"y": 109,
										"text": uiScriptLocale.Get("BIOLOGIST_NO_LIMIT_TIME"),
										"text_horizontal_align": "center",
										"color": 4286868054,
									},
									{
										"name": "RewardTitle",
										"type": "text",
										"x": 151,
										"y": 148,
										"text": uiScriptLocale.Get("BIOLOGIST_REWARD_TITLE"),
										"text_horizontal_align": "center",
										"color": 4291786034,
									},
									{
										"name": "RewardValue0",
										"type": "text",
										"x": 151,
										"y": 167,
										"text": "--",
										"text_horizontal_align": "center",
										"color": 4286868054,
									},
									{
										"name": "RewardValue1",
										"type": "text",
										"x": 151,
										"y": (167 + 22),
										"text": "--",
										"text_horizontal_align": "center",
										"color": 4286868054,
									},
									{
										"name": "RewardValue2",
										"type": "text",
										"x": 151,
										"y": (167 + (22 * 2)),
										"text": "--",
										"text_horizontal_align": "center",
										"color": 4286868054,
									},
									{
										"name": "ItemSlot",
										"type": "slot",
										"x": 24,
										"y": 32,
										"width": 170,
										"height": 32,
										"slot": [
											{
												"index": 0,
												"x": 0,
												"y": 0,
												"width": 32,
												"height": 32,
											},
											{
												"index": 1,
												"x": 83,
												"y": 1,
												"width": 32,
												"height": 32,
											},
											{
												"index": 2,
												"x": 137,
												"y": 2,
												"width": 32,
												"height": 32,
											},
										],
									},
									{
										"name": "AcceptButton",
										"type": "button",
										"x": 241,
										"y": 35,
										"tooltip_text": uiScriptLocale.Get("BIOLOGIST_ACCEPT_BUTTON_TOOLTIP"),
										"default_image": (PATH + "ok_btn_01.png"),
										"over_image": (PATH + "ok_btn_02.png"),
										"down_image": (PATH + "ok_btn_03.png"),
									},
									{
										"name": "TimeButton",
										"type": "button",
										"x": 270,
										"y": 79,
										"tooltip_text": uiScriptLocale.Get("BIOLOGIST_TIME_BUTTON_TOOLTIP"),
										"default_image": (PATH + "time_btn_01.png"),
										"over_image": (PATH + "time_btn_02.png"),
										"down_image": (PATH + "time_btn_01.png"),
									},
								],
							},
						],
					},
					{
						"name": "BoardTimeControl",
						"type": "thinboard",
						"x": (WINDOW_WIDTH - 10),
						"y": 32,
						"width": 84,
						"height": (WINDOW_HEIGHT - 44),
						"children": [
							{
								"name": "AttachedTimeControl",
								"type": "image",
								"x": 2,
								"y": 4,
								"image": (PATH + "bg_attach_extended.png"),
							},
							{
								"name": "text",
								"type": "text",
								"x": 42,
								"y": 64,
								"text": uiScriptLocale.Get("BIOLOGIST_USE_FLOWERS"),
								"text_horizontal_align": "center",
								"color": 4286868054,
							},
							{
								"name": "text",
								"type": "text",
								"x": 42,
								"y": (64 + 61),
								"text": uiScriptLocale.Get("BIOLOGIST_USE_FLOWERS"),
								"text_horizontal_align": "center",
								"color": 4286868054,
							},
						],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
