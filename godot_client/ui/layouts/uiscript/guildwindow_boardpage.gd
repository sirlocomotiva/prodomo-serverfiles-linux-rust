# Converted from client/root/uiscript/guildwindow_boardpage.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var BOARD_VALUE_FILE: Variant = null
	var window: Variant = null
	BOARD_VALUE_FILE = "d:/ymir work/ui/public/Parameter_Slot_06.sub"
	window = {
		"name": "GuildWindow_BoardPage",
		"x": 8,
		"y": 30,
		"width": 360,
		"height": 298,
		"children": [
			{
				"name": "IndexID",
				"type": "text",
				"x": 42,
				"y": 8,
				"text": uiScriptLocale.Get("GUILD_BOARD_ID"),
			},
			{
				"name": "IndexMessages",
				"type": "text",
				"x": 212,
				"y": 8,
				"text": uiScriptLocale.Get("GUILD_BOARD_TEXT"),
			},
			{
				"name": "RefreshButton",
				"type": "button",
				"x": 337,
				"y": 5,
				"default_image": "d:/ymir work/ui/game/guild/Refresh_Button_01.sub",
				"over_image": "d:/ymir work/ui/game/guild/Refresh_Button_02.sub",
				"down_image": "d:/ymir work/ui/game/guild/Refresh_Button_03.sub",
				"tooltip_text": uiScriptLocale.Get("GUILD_BOARD_REFRESH"),
			},
			{
				"name": "PostCommentButton",
				"type": "button",
				"x": 337,
				"y": 273,
				"default_image": "d:/ymir work/ui/game/taskbar/Send_Chat_Button_01.sub",
				"over_image": "d:/ymir work/ui/game/taskbar/Send_Chat_Button_02.sub",
				"down_image": "d:/ymir work/ui/game/taskbar/Send_Chat_Button_03.sub",
				"tooltip_text": uiScriptLocale.Get("GUILD_GRADE_WRITE"),
			},
			{
				"name": "CommentSlot",
				"type": "slotbar",
				"x": 15,
				"y": 272,
				"width": 315,
				"height": 18,
				"children": [
					{
						"name": "CommentValue",
						"type": "editline",
						"x": 2,
						"y": 3,
						"width": 317,
						"height": 15,
						"input_limit": 49,
						"text": "",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
