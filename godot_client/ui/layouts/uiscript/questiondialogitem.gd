# Converted from client/root/uiscript/questiondialogitem.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "QuestionDialog",
		"style": ["movable", "float"],
		"x": (UiUtil.div(SCREEN_WIDTH, 2) - 125),
		"y": (UiUtil.div(SCREEN_HEIGHT, 2) - 52),
		"width": 340,
		"height": 105,
		"children": [
			{
				"name": "board",
				"type": "board",
				"x": 0,
				"y": 0,
				"width": 340,
				"height": 105,
				"children": [
					{
						"name": "message",
						"type": "text",
						"x": 0,
						"y": 38,
						"horizontal_align": "center",
						"text": uiScriptLocale.Get("MESSAGE"),
						"text_horizontal_align": "center",
						"text_vertical_align": "center",
					},
					{
						"name": "accept",
						"type": "button",
						"x": (-60),
						"y": 63,
						"width": 61,
						"height": 21,
						"horizontal_align": "center",
						"text": uiScriptLocale.Get("YES"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
					{
						"name": "destroy",
						"type": "button",
						"x": 0,
						"y": 63,
						"width": 61,
						"height": 21,
						"horizontal_align": "center",
						"text": uiScriptLocale.Get("DESTROY"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
					{
						"name": "cancel",
						"type": "button",
						"x": 60,
						"y": 63,
						"width": 61,
						"height": 21,
						"horizontal_align": "center",
						"text": uiScriptLocale.Get("NO"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
