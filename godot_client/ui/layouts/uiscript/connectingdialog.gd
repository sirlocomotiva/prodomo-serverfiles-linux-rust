# Converted from client/root/uiscript/connectingdialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "QuestionDialog",
		"x": (UiUtil.div(SCREEN_WIDTH, 2) - 125),
		"y": (UiUtil.div(SCREEN_HEIGHT, 2) - 52),
		"width": 280,
		"height": 75,
		"children": [
			{
				"name": "board",
				"type": "board",
				"x": 0,
				"y": 0,
				"width": 280,
				"height": 75,
				"children": [
					{
						"name": "message",
						"type": "text",
						"x": 0,
						"y": 25,
						"text": uiScriptLocale.Get("LOGIN_CONNECTING"),
						"horizontal_align": "center",
						"text_horizontal_align": "center",
						"text_vertical_align": "center",
					},
					{
						"name": "countdown_message",
						"type": "text",
						"x": 0,
						"y": 50,
						"text": uiScriptLocale.Get("MESSAGE"),
						"horizontal_align": "center",
						"text_horizontal_align": "center",
						"text_vertical_align": "center",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
