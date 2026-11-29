# Converted from client/root/uiscript/minigamedialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/public/"
	window = {
		"name": "MiniGameDialog",
		"style": ["float"],
		"x": ((SCREEN_WIDTH - 136) - 200),
		"y": 78,
		"width": 200,
		"height": 258,
		"children": [
			{
				"name": "board",
				"type": "thinboard",
				"x": 0,
				"y": 0,
				"width": 200,
				"height": 45,
				"children": [
					{
						"name": "close_button",
						"type": "button",
						"x": 10,
						"y": 10,
						"text": uiScriptLocale.Get("CLOSE"),
						"default_image": (ROOT + "XLarge_Button_01.sub"),
						"over_image": (ROOT + "XLarge_Button_02.sub"),
						"down_image": (ROOT + "XLarge_Button_03.sub"),
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
