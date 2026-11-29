# Converted from client/root/uiscript/selectitemwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "SelectItemWindow",
		"x": 100,
		"y": 20,
		"style": ["movable", "float"],
		"width": 184,
		"height": 332,
		"children": [
			{
				"name": "board",
				"type": "board",
				"x": 0,
				"y": 0,
				"width": 184,
				"height": 332,
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 8,
						"y": 7,
						"width": 169,
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 77,
								"y": 3,
								"text": uiScriptLocale.Get("SELECT_METIN_STONE_TITLE"),
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "ItemSlot",
						"type": "grid_table",
						"x": 12,
						"y": 34,
						"start_index": 0,
						"x_count": 5,
						"y_count": 8,
						"x_step": 32,
						"y_step": 32,
						"image": "d:/ymir work/ui/public/Slot_Base.sub",
					},
					{
						"name": "ExitButton",
						"type": "button",
						"x": 0,
						"y": 34,
						"text": uiScriptLocale.Get("CLOSE"),
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"default_image": "d:/ymir work/ui/public/large_button_01.sub",
						"over_image": "d:/ymir work/ui/public/large_button_02.sub",
						"down_image": "d:/ymir work/ui/public/large_button_03.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
