# Converted from client/root/uiscript/messengerwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var BUTTON_START_X_POS: Variant = null
	var BUTTON_X_STEP: Variant = null
	var window: Variant = null
	BUTTON_START_X_POS = (-60)
	BUTTON_X_STEP = 30
	window = {
		"name": "MessengerWindow",
		"x": (SCREEN_WIDTH - 200),
		"y": ((SCREEN_HEIGHT - 400) - 50),
		"style": ["movable", "float", "animate"],
		"width": 170,
		"height": 300,
		"children": [
			{
				"name": "board",
				"type": "board_with_titlebar",
				"x": 0,
				"y": 0,
				"width": 170,
				"height": 300,
				"title": uiScriptLocale.Get("MESSENGER_TITLE"),
			},
			{
				"name": "ScrollBar",
				"type": "scrollbar",
				"x": 27,
				"y": 40,
				"size": 100,
				"horizontal_align": "right",
			},
			{
				"name": "AddFriendButton",
				"type": "button",
				"x": (BUTTON_START_X_POS + (BUTTON_X_STEP * 0)),
				"y": 30,
				"horizontal_align": "center",
				"vertical_align": "bottom",
				"tooltip_text": uiScriptLocale.Get("MESSENGER_ADD_FRIEND"),
				"tooltip_x": 0,
				"tooltip_y": 35,
				"default_image": "d:/ymir work/ui/game/windows/messenger_add_friend_01.sub",
				"over_image": "d:/ymir work/ui/game/windows/messenger_add_friend_02.sub",
				"down_image": "d:/ymir work/ui/game/windows/messenger_add_friend_03.sub",
				"disable_image": "d:/ymir work/ui/game/windows/messenger_add_friend_04.sub",
			},
			{
				"name": "WhisperButton",
				"type": "button",
				"x": (BUTTON_START_X_POS + (BUTTON_X_STEP * 1)),
				"y": 30,
				"horizontal_align": "center",
				"vertical_align": "bottom",
				"tooltip_text": uiScriptLocale.Get("MESSENGER_WHISPER"),
				"tooltip_x": 0,
				"tooltip_y": 35,
				"default_image": "d:/ymir work/ui/game/windows/messenger_whisper_01.sub",
				"over_image": "d:/ymir work/ui/game/windows/messenger_whisper_02.sub",
				"down_image": "d:/ymir work/ui/game/windows/messenger_whisper_03.sub",
				"disable_image": "d:/ymir work/ui/game/windows/messenger_whisper_04.sub",
			},
			{
				"name": "RemoveButton",
				"type": "button",
				"x": (BUTTON_START_X_POS + (BUTTON_X_STEP * 3)),
				"y": 30,
				"horizontal_align": "center",
				"vertical_align": "bottom",
				"tooltip_text": uiScriptLocale.Get("MESSENGER_DELETE_FRIEND"),
				"tooltip_x": 0,
				"tooltip_y": 35,
				"default_image": "d:/ymir work/ui/game/windows/messenger_delete_01.sub",
				"over_image": "d:/ymir work/ui/game/windows/messenger_delete_02.sub",
				"down_image": "d:/ymir work/ui/game/windows/messenger_delete_03.sub",
				"disable_image": "d:/ymir work/ui/game/windows/messenger_delete_04.sub",
			},
			{
				"name": "GuildButton",
				"type": "button",
				"x": (BUTTON_START_X_POS + (BUTTON_X_STEP * 4)),
				"y": 30,
				"horizontal_align": "center",
				"vertical_align": "bottom",
				"tooltip_text": uiScriptLocale.Get("MESSENGER_OPEN_GUILD"),
				"tooltip_x": 0,
				"tooltip_y": 35,
				"default_image": "d:/ymir work/ui/game/windows/messenger_guild_01.sub",
				"over_image": "d:/ymir work/ui/game/windows/messenger_guild_02.sub",
				"down_image": "d:/ymir work/ui/game/windows/messenger_guild_03.sub",
				"disable_image": "d:/ymir work/ui/game/windows/messenger_guild_04.sub",
			},
		],
	}
	return window if window is Dictionary else {}
