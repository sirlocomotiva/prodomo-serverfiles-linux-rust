# Converted from client/root/uiscript/refinedialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "RefineDialog",
		"style": ["movable", "float", "animate"],
		"x": (SCREEN_WIDTH - 400),
		"y": UiUtil.div((70 * 800), SCREEN_HEIGHT),
		"width": 0,
		"height": 0,
		"children": [
			{
				"name": "Board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": 0,
				"height": 0,
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 8,
						"y": 8,
						"width": 0,
						"color": "red",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"text": uiScriptLocale.Get("REFINE_TTILE"),
								"horizontal_align": "center",
								"text_horizontal_align": "center",
								"x": 0,
								"y": 3,
							},
						],
					},
					{
						"name": "SuccessPercentage",
						"type": "text",
						"text": uiScriptLocale.Get("REFINE_INFO"),
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"text_horizontal_align": "center",
						"x": 0,
						"y": 70,
					},
					{
						"name": "Cost",
						"type": "text",
						"text": uiScriptLocale.Get("REFINE_COST"),
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"text_horizontal_align": "center",
						"x": 0,
						"y": 54,
					},
					{
						"name": "AcceptButton",
						"type": "button",
						"x": (-35),
						"y": 35,
						"text": uiScriptLocale.Get("OK"),
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"default_image": "d:/ymir work/ui/public/Middle_Button_01.sub",
						"over_image": "d:/ymir work/ui/public/Middle_Button_02.sub",
						"down_image": "d:/ymir work/ui/public/Middle_Button_03.sub",
					},
					{
						"name": "CancelButton",
						"type": "button",
						"x": 35,
						"y": 35,
						"text": uiScriptLocale.Get("CANCEL"),
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"default_image": "d:/ymir work/ui/public/Middle_Button_01.sub",
						"over_image": "d:/ymir work/ui/public/Middle_Button_02.sub",
						"down_image": "d:/ymir work/ui/public/Middle_Button_03.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
