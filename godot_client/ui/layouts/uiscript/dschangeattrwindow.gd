# Converted from client/root/uiscript/dschangeattrwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "DragonSoulChangeAttrWindow",
		"x": (((SCREEN_WIDTH - 175) - 287) - 287),
		"y": ((SCREEN_HEIGHT - 37) - 565),
		"style": ["movable", "float"],
		"width": 287,
		"height": (232 - 25),
		"children": [
			{
				"name": "board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": 287,
				"height": (232 - 25),
				"children": [
					{
						"name": "DragonSoulRefineWindowBaseImage",
						"type": "expanded_image",
						"x": 0,
						"y": 0,
						"image": "d:/ymir work/ui/dragonsoul/dragon_soul_change_attr.tga",
					},
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 5,
						"y": 7,
						"width": 275,
						"color": "yellow",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 140,
								"y": 5,
								"text": uiScriptLocale.Get("DS_ALCHEMY_PLUS_TITLE"),
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "ChangeAttrSlot",
						"type": "grid_table",
						"image": "d:/ymir work/ui/dragonsoul/cap.tga",
						"x": 15,
						"y": 39,
						"start_index": 0,
						"x_count": 5,
						"y_count": 3,
						"x_step": 32,
						"y_step": 32,
					},
					{
						"name": "ResultSlot",
						"type": "grid_table",
						"x": 207,
						"y": 39,
						"start_index": 0,
						"x_count": 2,
						"y_count": 3,
						"x_step": 32,
						"y_step": 32,
					},
					{
						"name": "NeededItems_Text",
						"type": "text",
						"x": 20,
						"y": ((180 - 25) - 2),
						"horizontal_align": "right",
						"text_horizontal_align": "right",
						"text": "123456789",
					},
					{
						"name": "Yang_Text",
						"type": "text",
						"x": 40,
						"y": ((180 - 25) - 2),
						"horizontal_align": "left",
						"text_horizontal_align": "left",
						"text": "123456789",
					},
					{
						"name": "ChangeAttrButton",
						"type": "button",
						"x": 188,
						"y": (200 - 25),
						"default_image": "d:/ymir work/ui/dragonsoul/l_button01.tga",
						"over_image": "d:/ymir work/ui/dragonsoul/l_button02.tga",
						"down_image": "d:/ymir work/ui/dragonsoul/l_button03.tga",
						"children": [
							{
								"name": "ChangeAttrButtonTitle",
								"type": "text",
								"x": 0,
								"y": 0,
								"text": uiScriptLocale.Get("DS_ALCHEMY_PLUS_CHANGE_ATTR"),
								"all_align": "center",
							},
						],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
