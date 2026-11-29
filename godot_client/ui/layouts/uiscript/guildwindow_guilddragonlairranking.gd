# Converted from client/root/uiscript/guildwindow_guilddragonlairranking.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var BOARD_WIDTH: Variant = null
	var ROOT_PATH: Variant = null
	var BACK_IMG_PATH: Variant = null
	var window: Variant = null
	BOARD_WIDTH = 368
	ROOT_PATH = "d:/ymir work/ui/game/guild/dragonlairranking/"
	BACK_IMG_PATH = "d:/ymir work/ui/public/public_board_back/"
	window = {
		"name": "GuildDragonLairWindow",
		"x": 0,
		"y": 0,
		"style": ["movable", "float"],
		"width": BOARD_WIDTH,
		"height": 238,
		"children": [
			{
				"name": "board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": BOARD_WIDTH,
				"height": 238,
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 6,
						"y": 6,
						"width": 355,
						"color": "yellow",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": UiUtil.div(BOARD_WIDTH, 2),
								"y": 3,
								"text": uiScriptLocale.Get("GUILD_DRAGONLAIR_RANKING"),
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "LeftTop",
						"type": "image",
						"x": 17,
						"y": 38,
						"image": (BACK_IMG_PATH + "boardback_mainboxlefttop.sub"),
					},
					{
						"name": "RightTop",
						"type": "image",
						"x": 318,
						"y": 38,
						"image": (BACK_IMG_PATH + "boardback_mainboxrighttop.sub"),
					},
					{
						"name": "LeftBottom",
						"type": "image",
						"x": 17,
						"y": 173,
						"image": (BACK_IMG_PATH + "boardback_mainboxleftbottom.sub"),
					},
					{
						"name": "RightBottom",
						"type": "image",
						"x": 318,
						"y": 173,
						"image": (BACK_IMG_PATH + "boardback_mainboxrightbottom.sub"),
					},
					{
						"name": "leftcenterImg",
						"type": "expanded_image",
						"x": 17,
						"y": (38 + 16),
						"image": (BACK_IMG_PATH + "boardback_leftcenterImg.tga"),
						"rect": [0.0, 0.0, 0, 6],
					},
					{
						"name": "rightcenterImg",
						"type": "expanded_image",
						"x": 317,
						"y": (38 + 16),
						"image": (BACK_IMG_PATH + "boardback_rightcenterImg.tga"),
						"rect": [0.0, 0.0, 0, 6],
					},
					{
						"name": "topcenterImg",
						"type": "expanded_image",
						"x": (17 + 15),
						"y": 38,
						"image": (BACK_IMG_PATH + "boardback_topcenterImg.tga"),
						"rect": [0.0, 0.0, 16, 0],
					},
					{
						"name": "bottomcenterImg",
						"type": "expanded_image",
						"x": (17 + 15),
						"y": 173,
						"image": (BACK_IMG_PATH + "boardback_bottomcenterImg.tga"),
						"rect": [0.0, 0.0, 16, 0],
					},
					{
						"name": "centerImg",
						"type": "expanded_image",
						"x": (17 + 15),
						"y": (38 + 15),
						"image": (BACK_IMG_PATH + "boardback_centerImg.tga"),
						"rect": [0.0, 0.0, 16, 6],
					},
					{
						"name": "GuildTiTleImg",
						"type": "image",
						"x": 20,
						"y": 41,
						"image": (ROOT_PATH + "ranking_list_menu.sub"),
						"children": [
							{
								"name": "ResultNameRanking",
								"type": "text",
								"x": 10,
								"y": 4,
								"text": uiScriptLocale.Get("GUILD_DRAGONLAIR_RANKING_COUNT"),
							},
							{
								"name": "ResultNameGuild",
								"type": "text",
								"x": 95,
								"y": 4,
								"text": uiScriptLocale.Get("GUILD_DRAGONLAIR_RANKING_NAME"),
							},
							{
								"name": "ResultMemberCount",
								"type": "text",
								"x": 180,
								"y": 4,
								"text": uiScriptLocale.Get("GUILD_DRAGONLAIR_RANKING_MEMBER"),
							},
							{
								"name": "ResultClearTime",
								"type": "text",
								"x": 240,
								"y": 4,
								"text": uiScriptLocale.Get("GUILD_DRAGONLAIR_RANKING_TIME"),
							},
						],
					},
					{
						"name": "GuildDragonLairScrollBar",
						"type": "scrollbar",
						"x": 340,
						"y": 38,
						"size": 180,
					},
					{
						"name": "LeftTopSelf",
						"type": "image",
						"x": 17,
						"y": 190,
						"image": (BACK_IMG_PATH + "boardback_mainboxlefttop.sub"),
					},
					{
						"name": "RightTopSelf",
						"type": "image",
						"x": 318,
						"y": 190,
						"image": (BACK_IMG_PATH + "boardback_mainboxrighttop.sub"),
					},
					{
						"name": "LeftBottomSelf",
						"type": "image",
						"x": 17,
						"y": (190 + 15),
						"image": (BACK_IMG_PATH + "boardback_mainboxleftbottom.sub"),
					},
					{
						"name": "RightBottomSelf",
						"type": "image",
						"x": 318,
						"y": (190 + 15),
						"image": (BACK_IMG_PATH + "boardback_mainboxrightbottom.sub"),
					},
					{
						"name": "topcenterImgSelf",
						"type": "expanded_image",
						"x": (17 + 15),
						"y": 190,
						"image": (BACK_IMG_PATH + "boardback_topcenterImg.tga"),
						"rect": [0.0, 0.0, 16, 0],
					},
					{
						"name": "bottomcenterImgSelf",
						"type": "expanded_image",
						"x": (17 + 15),
						"y": (190 + 15),
						"image": (BACK_IMG_PATH + "boardback_bottomcenterImg.tga"),
						"rect": [0.0, 0.0, 16, 0],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
