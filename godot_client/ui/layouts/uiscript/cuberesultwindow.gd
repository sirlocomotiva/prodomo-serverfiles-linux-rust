# Converted from client/root/uiscript/cuberesultwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "CubeWindow",
		"x": 430,
		"y": 230,
		"style": ["movable", "float"],
		"width": 176,
		"height": 175,
		"children": [
			{
				"name": "board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": 176,
				"height": 175,
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 8,
						"y": 7,
						"width": 161,
						"color": "yellow",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 77,
								"y": 3,
								"text": "ÇŐĽş °á°ú",
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "CubeSlot",
						"type": "grid_table",
						"x": (UiUtil.div(176, 2) - 32),
						"y": (40 - 2),
						"start_index": 0,
						"x_count": 2,
						"y_count": 2,
						"x_step": 32,
						"y_step": 32,
						"image": "d:/ymir work/ui/public/Slot_Base.sub",
					},
					{
						"name": "label",
						"type": "text",
						"x": 0,
						"y": 60,
						"vertical_align": "bottom",
						"horizontal_align": "center",
						"text": "ÇŐĽşżˇ Ľş°ř Çß˝Ŕ´Ď´Ů",
						"text_horizontal_align": "center",
					},
					{
						"name": "CloseButton",
						"type": "button",
						"x": 0,
						"y": 35,
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"text": uiScriptLocale.Get("OK"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
