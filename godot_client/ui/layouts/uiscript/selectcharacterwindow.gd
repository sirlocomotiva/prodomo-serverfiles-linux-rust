# Converted from client/root/uiscript/selectcharacterwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT_PATH: Variant = null
	var BOARD_X: Variant = null
	var BOARD_Y: Variant = null
	var X_GAP: Variant = null
	var Y_GAP: Variant = null
	var STAT_GAUGE_BAR_WIDTH: Variant = null
	var STAT_GAUGE_GAP: Variant = null
	var RIGHT_PANEL_WIDTH: Variant = null
	var RIGHT_PANEL_HEIGHT: Variant = null
	var LEFT_PANEL_WIDTH: Variant = null
	var FACE_X: Variant = null
	var FACE_Y: Variant = null
	var SELECT_BTN_X: Variant = null
	var SELECT_BTN_Y: Variant = null
	var SELECT_BTN_GAP: Variant = null
	var TEXT_COLOR: Variant = null
	var GRAPHIC_PATH: Variant = null
	var window: Variant = null
	ROOT_PATH = "d:/ymir work/ui/public/"
	LOCALE_PATH = uiScriptLocale.Get("SELECT_PATH")
	BOARD_X = UiUtil.div((SCREEN_WIDTH * 25), 800)
	BOARD_Y = UiUtil.div((SCREEN_HEIGHT * 156), 600)
	X_GAP = 11
	Y_GAP = 12
	STAT_GAUGE_BAR_WIDTH = 160
	STAT_GAUGE_GAP = 23
	RIGHT_PANEL_WIDTH = 260
	RIGHT_PANEL_HEIGHT = 364
	LEFT_PANEL_WIDTH = 320
	FACE_X = 15
	FACE_Y = 10
	SELECT_BTN_X = (X_GAP + 4)
	SELECT_BTN_Y = 10
	SELECT_BTN_GAP = 55
	TEXT_COLOR = 4291927967
	GRAPHIC_PATH = "d:/ymir work/ui/character_select/"
	window = {
		"name": "SelectCharacterWindow",
		"x": 0,
		"y": 0,
		"width": SCREEN_WIDTH,
		"height": SCREEN_HEIGHT,
		"children": [
			{
				"name": "Background",
				"type": "expanded_image",
				"x": 0,
				"y": 0,
				"x_scale": UiUtil.div(float(SCREEN_WIDTH), 1920.0),
				"y_scale": UiUtil.div(float(SCREEN_HEIGHT), 1080.0),
				"image": (GRAPHIC_PATH + "background.jpg"),
			},
			{
				"name": "Shadow",
				"type": "expanded_image",
				"x": 0,
				"y": (300 * UiUtil.div(float(SCREEN_HEIGHT), 1080.0)),
				"x_scale": UiUtil.div(float(SCREEN_WIDTH), 1920.0),
				"y_scale": UiUtil.div(float(SCREEN_HEIGHT), 1080.0),
				"image": (GRAPHIC_PATH + "under_character.tga"),
				"vertical_align": "bottom",
				"horizontal_align": "center",
			},
			{
				"name": "RenderParent",
				"type": "window",
				"x": 0,
				"y": 0,
				"width": SCREEN_WIDTH,
				"height": SCREEN_HEIGHT,
			},
			{
				"name": "LeftPanel",
				"type": "window",
				"x": BOARD_X,
				"y": BOARD_Y,
				"width": LEFT_PANEL_WIDTH,
				"height": 400,
				"children": [
					{
						"name": "CharacterLabel",
						"type": "image",
						"x": 0,
						"y": 10,
						"image": (GRAPHIC_PATH + "label.tga"),
						"children": [
							{
								"name": "CharacterInformations",
								"type": "text",
								"x": 90,
								"y": 38,
								"text": uiScriptLocale.Get("CHARACTER_SELECT_MY_CHARACTER"),
							},
						],
					},
					{
						"name": "SelectJobSlot",
						"type": "window",
						"x": X_GAP,
						"y": 90,
						"width": LEFT_PANEL_WIDTH,
						"height": (400 - 90),
						"children": [
							{
								"name": "NoneButton_0",
								"type": "image",
								"x": SELECT_BTN_X,
								"y": SELECT_BTN_Y,
								"image": (GRAPHIC_PATH + "character_label01.tga"),
							},
							{
								"name": "NoneButton_1",
								"type": "image",
								"x": SELECT_BTN_X,
								"y": (SELECT_BTN_Y + SELECT_BTN_GAP),
								"image": (GRAPHIC_PATH + "character_label01.tga"),
							},
							{
								"name": "NoneButton_2",
								"type": "image",
								"x": SELECT_BTN_X,
								"y": (SELECT_BTN_Y + (SELECT_BTN_GAP * 2)),
								"image": (GRAPHIC_PATH + "character_label01.tga"),
							},
							{
								"name": "NoneButton_3",
								"type": "image",
								"x": SELECT_BTN_X,
								"y": (SELECT_BTN_Y + (SELECT_BTN_GAP * 3)),
								"image": (GRAPHIC_PATH + "character_label01.tga"),
							},
							{
								"name": "CharacterSlot_0",
								"type": "radio_button",
								"x": SELECT_BTN_X,
								"y": SELECT_BTN_Y,
								"default_image": (GRAPHIC_PATH + "character_label01.tga"),
								"over_image": (GRAPHIC_PATH + "character_label02.tga"),
								"down_image": (GRAPHIC_PATH + "character_label03.tga"),
							},
							{
								"name": "CharacterSlot_1",
								"type": "radio_button",
								"x": SELECT_BTN_X,
								"y": (SELECT_BTN_Y + SELECT_BTN_GAP),
								"default_image": (GRAPHIC_PATH + "character_label01.tga"),
								"over_image": (GRAPHIC_PATH + "character_label02.tga"),
								"down_image": (GRAPHIC_PATH + "character_label03.tga"),
							},
							{
								"name": "CharacterSlot_2",
								"type": "radio_button",
								"x": SELECT_BTN_X,
								"y": (SELECT_BTN_Y + (SELECT_BTN_GAP * 2)),
								"default_image": (GRAPHIC_PATH + "character_label01.tga"),
								"over_image": (GRAPHIC_PATH + "character_label02.tga"),
								"down_image": (GRAPHIC_PATH + "character_label03.tga"),
							},
							{
								"name": "CharacterSlot_3",
								"type": "radio_button",
								"x": SELECT_BTN_X,
								"y": (SELECT_BTN_Y + (SELECT_BTN_GAP * 3)),
								"default_image": (GRAPHIC_PATH + "character_label01.tga"),
								"over_image": (GRAPHIC_PATH + "character_label02.tga"),
								"down_image": (GRAPHIC_PATH + "character_label03.tga"),
							},
							{
								"name": "DeleteButton01",
								"type": "button",
								"x": 275,
								"y": 16,
								"default_image": (GRAPHIC_PATH + "delete_button01.tga"),
								"over_image": (GRAPHIC_PATH + "delete_button02.tga"),
								"down_image": (GRAPHIC_PATH + "delete_button01.tga"),
							},
							{
								"name": "DeleteButton02",
								"type": "button",
								"x": 275,
								"y": (16 + (SELECT_BTN_GAP * 1)),
								"default_image": (GRAPHIC_PATH + "delete_button01.tga"),
								"over_image": (GRAPHIC_PATH + "delete_button02.tga"),
								"down_image": (GRAPHIC_PATH + "delete_button01.tga"),
							},
							{
								"name": "DeleteButton03",
								"type": "button",
								"x": 275,
								"y": (16 + (SELECT_BTN_GAP * 2)),
								"default_image": (GRAPHIC_PATH + "delete_button01.tga"),
								"over_image": (GRAPHIC_PATH + "delete_button02.tga"),
								"down_image": (GRAPHIC_PATH + "delete_button01.tga"),
							},
							{
								"name": "DeleteButton04",
								"type": "button",
								"x": 275,
								"y": (16 + (SELECT_BTN_GAP * 3)),
								"default_image": (GRAPHIC_PATH + "delete_button01.tga"),
								"over_image": (GRAPHIC_PATH + "delete_button02.tga"),
								"down_image": (GRAPHIC_PATH + "delete_button01.tga"),
							},
							{
								"name": "CreateButton01",
								"type": "button",
								"x": 275,
								"y": 16,
								"default_image": (GRAPHIC_PATH + "create_button01.tga"),
								"over_image": (GRAPHIC_PATH + "create_button02.tga"),
								"down_image": (GRAPHIC_PATH + "create_button01.tga"),
							},
							{
								"name": "CreateButton02",
								"type": "button",
								"x": 275,
								"y": (16 + (SELECT_BTN_GAP * 1)),
								"default_image": (GRAPHIC_PATH + "create_button01.tga"),
								"over_image": (GRAPHIC_PATH + "create_button02.tga"),
								"down_image": (GRAPHIC_PATH + "create_button01.tga"),
							},
							{
								"name": "CreateButton03",
								"type": "button",
								"x": 275,
								"y": (16 + (SELECT_BTN_GAP * 2)),
								"default_image": (GRAPHIC_PATH + "create_button01.tga"),
								"over_image": (GRAPHIC_PATH + "create_button02.tga"),
								"down_image": (GRAPHIC_PATH + "create_button01.tga"),
							},
							{
								"name": "CreateButton04",
								"type": "button",
								"x": 275,
								"y": (16 + (SELECT_BTN_GAP * 3)),
								"default_image": (GRAPHIC_PATH + "create_button01.tga"),
								"over_image": (GRAPHIC_PATH + "create_button02.tga"),
								"down_image": (GRAPHIC_PATH + "create_button01.tga"),
							},
							{
								"name": "CharacterFace_0",
								"type": "image",
								"x": (SELECT_BTN_X - FACE_X),
								"y": (SELECT_BTN_Y - FACE_Y),
								"image": "D:/ymir work/ui/intro/public_intro/face/face_warrior_m_01.sub",
							},
							{
								"name": "CharacterFace_1",
								"type": "image",
								"x": (SELECT_BTN_X - FACE_X),
								"y": ((SELECT_BTN_Y + SELECT_BTN_GAP) - FACE_Y),
								"image": "D:/ymir work/ui/intro/public_intro/face/face_warrior_m_01.sub",
							},
							{
								"name": "CharacterFace_2",
								"type": "image",
								"x": (SELECT_BTN_X - FACE_X),
								"y": ((SELECT_BTN_Y + (SELECT_BTN_GAP * 2)) - FACE_Y),
								"image": "D:/ymir work/ui/intro/public_intro/face/face_warrior_m_01.sub",
							},
							{
								"name": "CharacterFace_3",
								"type": "image",
								"x": (SELECT_BTN_X - FACE_X),
								"y": ((SELECT_BTN_Y + (SELECT_BTN_GAP * 3)) - FACE_Y),
								"image": "D:/ymir work/ui/intro/public_intro/face/face_warrior_m_01.sub",
							},
							{
								"name": "start_button",
								"type": "button",
								"x": 0,
								"y": 230,
								"text": uiScriptLocale.Get("CHARACTER_SELECT_PLAY"),
								"outline": 1,
								"default_image": (GRAPHIC_PATH + "select_button01.tga"),
								"over_image": (GRAPHIC_PATH + "select_button02.tga"),
								"down_image": (GRAPHIC_PATH + "select_button01.tga"),
								"horizontal_align": "center",
							},
							{
								"name": "exit_button",
								"type": "button",
								"x": 0,
								"y": 265,
								"default_image": (GRAPHIC_PATH + "exit_button01.tga"),
								"over_image": (GRAPHIC_PATH + "exit_button02.tga"),
								"down_image": (GRAPHIC_PATH + "exit_button01.tga"),
								"horizontal_align": "center",
								"children": [
									{
										"name": "ExitText",
										"type": "text",
										"x": 26,
										"y": 3,
										"text": uiScriptLocale.Get("EMPIRE_EXIT"),
										"color": 4287254864,
									},
								],
							},
						],
					},
				],
			},
			{
				"name": "RightPanel",
				"type": "image",
				"x": ((SCREEN_WIDTH - BOARD_X) - (RIGHT_PANEL_WIDTH + (X_GAP * 2))),
				"y": (BOARD_Y + 62),
				"width": ((RIGHT_PANEL_WIDTH + (X_GAP * 2)) + 1),
				"height": RIGHT_PANEL_HEIGHT,
				"image": (GRAPHIC_PATH + "background.tga"),
				"children": [
					{
						"name": "DetailsLabel",
						"type": "image",
						"x": (-25),
						"y": (-50),
						"image": (GRAPHIC_PATH + "label.tga"),
						"children": [
							{
								"name": "DetailsText",
								"type": "text",
								"x": 90,
								"y": 38,
								"text": uiScriptLocale.Get("CHARACTER_SELECT_DETAILS"),
							},
						],
					},
					{
						"name": "NameInfoText",
						"type": "text",
						"x": 12,
						"y": 37,
						"text": uiScriptLocale.Get("CHARACTER_SELECT_NAME"),
						"color": TEXT_COLOR,
					},
					{
						"name": "NameLabel",
						"type": "image",
						"x": 50,
						"y": 35,
						"image": (GRAPHIC_PATH + "big_label.tga"),
						"horizontal_align": "center",
						"children": [
							{
								"name": "NameText",
								"type": "text",
								"x": 0,
								"y": 0,
								"all_align": "center",
								"text": "",
								"color": TEXT_COLOR,
							},
						],
					},
					{
						"name": "LevelInfoText",
						"type": "text",
						"x": 12,
						"y": (37 + (24 * 1)),
						"text": uiScriptLocale.Get("CHARACTER_SELECT_LEVEL"),
						"color": TEXT_COLOR,
					},
					{
						"name": "LevelLabel",
						"type": "image",
						"x": 50,
						"y": (35 + (24 * 1)),
						"image": (GRAPHIC_PATH + "big_label.tga"),
						"horizontal_align": "center",
						"children": [
							{
								"name": "LevelText",
								"type": "text",
								"x": 0,
								"y": 0,
								"all_align": "center",
								"text": "",
								"color": TEXT_COLOR,
							},
						],
					},
					{
						"name": "GuildInfoText",
						"type": "text",
						"x": 12,
						"y": (37 + (24 * 2)),
						"text": uiScriptLocale.Get("CHARACTER_SELECT_GUILD"),
						"color": TEXT_COLOR,
					},
					{
						"name": "GuildLabel",
						"type": "image",
						"x": 50,
						"y": (35 + (24 * 2)),
						"image": (GRAPHIC_PATH + "big_label.tga"),
						"horizontal_align": "center",
						"children": [
							{
								"name": "GuildText",
								"type": "text",
								"x": 0,
								"y": 0,
								"all_align": "center",
								"text": "",
								"color": TEXT_COLOR,
							},
						],
					},
					{
						"name": "PlayTimeInfo",
						"type": "text",
						"x": 12,
						"y": (37 + (24 * 3)),
						"text": uiScriptLocale.Get("CHARACTER_SELECT_PLAYTIME"),
						"color": TEXT_COLOR,
					},
					{
						"name": "PlaytimeLabel",
						"type": "image",
						"x": 50,
						"y": (35 + (24 * 3)),
						"image": (GRAPHIC_PATH + "big_label.tga"),
						"horizontal_align": "center",
						"children": [
							{
								"name": "PlaytimeText",
								"type": "text",
								"x": 0,
								"y": 0,
								"all_align": "center",
								"text": "",
								"color": TEXT_COLOR,
							},
						],
					},
					{
						"name": "hth",
						"type": "text",
						"x": 10,
						"y": 192,
						"text": uiScriptLocale.Get("CREATE_HP"),
						"color": TEXT_COLOR,
						"children": [
							{
								"name": "HPGauge",
								"type": "expanded_image",
								"x": 22,
								"y": 2,
								"image": (GRAPHIC_PATH + "empty_bar.tga"),
								"children": [
									{
										"name": "HPGaugeFull",
										"type": "expanded_image",
										"x": 1,
										"y": 1,
										"image": (GRAPHIC_PATH + "full_bar.tga"),
									},
								],
							},
							{
								"name": "hth_slot",
								"type": "image",
								"x": 192,
								"y": (-2),
								"image": (GRAPHIC_PATH + "small_label.tga"),
								"children": [
									{
										"name": "hth_value",
										"type": "text",
										"x": 0,
										"y": 0,
										"all_align": "center",
										"text": "0",
										"color": TEXT_COLOR,
									},
								],
							},
						],
					},
					{
						"name": "int",
						"type": "text",
						"x": 10,
						"y": (192 + STAT_GAUGE_GAP),
						"text": uiScriptLocale.Get("CREATE_SP"),
						"color": TEXT_COLOR,
						"children": [
							{
								"name": "INTGauge",
								"type": "expanded_image",
								"x": 22,
								"y": 2,
								"image": (GRAPHIC_PATH + "empty_bar.tga"),
								"children": [
									{
										"name": "INTGaugeFull",
										"type": "expanded_image",
										"x": 1,
										"y": 1,
										"image": (GRAPHIC_PATH + "full_bar.tga"),
									},
								],
							},
							{
								"name": "int_slot",
								"type": "image",
								"x": 192,
								"y": (-2),
								"image": (GRAPHIC_PATH + "small_label.tga"),
								"children": [
									{
										"name": "int_value",
										"type": "text",
										"x": 0,
										"y": 0,
										"all_align": "center",
										"text": "0",
										"color": TEXT_COLOR,
									},
								],
							},
						],
					},
					{
						"name": "str",
						"type": "text",
						"x": 10,
						"y": (192 + (STAT_GAUGE_GAP * 2)),
						"text": uiScriptLocale.Get("CREATE_ATT_GRADE"),
						"color": TEXT_COLOR,
						"children": [
							{
								"name": "STRGauge",
								"type": "expanded_image",
								"x": 22,
								"y": 2,
								"image": (GRAPHIC_PATH + "empty_bar.tga"),
								"children": [
									{
										"name": "STRGaugeFull",
										"type": "expanded_image",
										"x": 1,
										"y": 1,
										"image": (GRAPHIC_PATH + "full_bar.tga"),
									},
								],
							},
							{
								"name": "str_slot",
								"type": "image",
								"x": 192,
								"y": (-2),
								"image": (GRAPHIC_PATH + "small_label.tga"),
								"children": [
									{
										"name": "str_value",
										"type": "text",
										"x": 0,
										"y": 0,
										"all_align": "center",
										"text": "0",
										"color": TEXT_COLOR,
									},
								],
							},
						],
					},
					{
						"name": "dex",
						"type": "text",
						"x": 10,
						"y": (192 + (STAT_GAUGE_GAP * 3)),
						"text": uiScriptLocale.Get("CREATE_DEX_GRADE"),
						"color": TEXT_COLOR,
						"children": [
							{
								"name": "DEXGauge",
								"type": "expanded_image",
								"x": 22,
								"y": 2,
								"image": (GRAPHIC_PATH + "empty_bar.tga"),
								"children": [
									{
										"name": "DEXGaugeFull",
										"type": "expanded_image",
										"x": 1,
										"y": 1,
										"image": (GRAPHIC_PATH + "full_bar.tga"),
									},
								],
							},
							{
								"name": "dex_slot",
								"type": "image",
								"x": 192,
								"y": (-2),
								"image": (GRAPHIC_PATH + "small_label.tga"),
								"children": [
									{
										"name": "dex_value",
										"type": "text",
										"x": 0,
										"y": 0,
										"all_align": "center",
										"text": "0",
										"color": TEXT_COLOR,
									},
								],
							},
						],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
