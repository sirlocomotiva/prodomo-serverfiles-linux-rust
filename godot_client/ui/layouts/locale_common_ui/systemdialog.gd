# Converted from client/locale/common/ui/systemdialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/public/"
	window = {
		"name": "SystemDialog",
		"style": ["float", "animate"],
		"x": UiUtil.div((SCREEN_WIDTH - 200), 2),
		"y": UiUtil.div((SCREEN_HEIGHT - 288), 2),
		"width": 200,
		"height": 288,
		"children": [
			{
				"name": "board",
				"type": "thinboard",
				"x": 0,
				"y": 0,
				"width": 200,
				"height": 288,
				"children": [
					{
						"name": "help_button",
						"type": "button",
						"x": 10,
						"y": 17,
						"text": uiScriptLocale.Get("SYSTEM_HELP"),
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
					{
						"name": "movechannel_button",
						"type": "button",
						"x": 10,
						"y": 57,
						"text": uiScriptLocale.Get("SYSTEM_MOVE_CHANNEL"),
						"text_color": 4294491940,
						"default_image": (ROOT + "XLarge_Button_02.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_02.sub"),
					},
					{
						"name": "system_option_button",
						"type": "button",
						"x": 10,
						"y": 87,
						"text": uiScriptLocale.Get("SYSTEMOPTION_TITLE"),
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
					{
						"name": "game_option_button",
						"type": "button",
						"x": 10,
						"y": 117,
						"text": uiScriptLocale.Get("GAMEOPTION_TITLE"),
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
					{
						"name": "change_button",
						"type": "button",
						"x": 10,
						"y": 147,
						"text": uiScriptLocale.Get("SYSTEM_CHANGE"),
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
					{
						"name": "logout_button",
						"type": "button",
						"x": 10,
						"y": 177,
						"text": uiScriptLocale.Get("SYSTEM_LOGOUT"),
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
					{
						"name": "exit_button",
						"type": "button",
						"x": 10,
						"y": 217,
						"text": uiScriptLocale.Get("SYSTEM_EXIT"),
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
					{
						"name": "cancel_button",
						"type": "button",
						"x": 10,
						"y": 247,
						"text": uiScriptLocale.Get("CANCEL"),
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
