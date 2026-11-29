# Converted from client/root/uiscript/restartdialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/public/"
	window = {
		"name": "RestartDialog",
		"style": ["float"],
		"x": 50,
		"y": 50,
		"width": 200,
		"height": 115,
		"children": [
			{
				"name": "board",
				"type": "thinboard",
				"x": 0,
				"y": 0,
				"width": 200,
				"height": 115,
				"r": 0.3333,
				"g": 0.2941,
				"b": 0.2588,
				"a": 1.0,
				"children": [
					{
						"name": "restart_here_button",
						"type": "button",
						"x": 10,
						"y": 17,
						"text": uiScriptLocale.Get("RESTART_HERE"),
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
					{
						"name": "restart_town_button",
						"type": "button",
						"x": 10,
						"y": 47,
						"text": uiScriptLocale.Get("RESTART_TOWN"),
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
					{
						"name": "restart_now_button",
						"type": "button",
						"x": 10,
						"y": 77,
						"text": "Restart Now",
						"text_color": 4294491940,
						"tooltip_text": "|cffffff00You have to pay 300000 Gold",
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
