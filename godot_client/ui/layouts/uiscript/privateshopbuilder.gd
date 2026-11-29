# Converted from client/root/uiscript/privateshopbuilder.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "PrivateShopBuilder",
		"x": 0,
		"y": 0,
		"style": ["movable", "float"],
		"width": 184,
		"height": (328 + 26),
		"children": [
			{
				"name": "board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": 184,
				"height": (328 + 26),
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 8,
						"y": 8,
						"width": 169,
						"color": "gray",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 84,
								"y": 4,
								"text": uiScriptLocale.Get("PRIVATE_SHOP_TITLE"),
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "NameSlot",
						"type": "slotbar",
						"x": 13,
						"y": 35,
						"width": (90 + 67),
						"height": 18,
						"children": [
							{
								"name": "NameLine",
								"type": "text",
								"x": 3,
								"y": 3,
								"width": 157,
								"height": 15,
								"input_limit": 25,
								"text": "1234567890123456789012345",
							},
						],
					},
					{
						"name": "ItemSlot",
						"type": "grid_table",
						"x": 12,
						"y": (34 + 26),
						"start_index": 0,
						"x_count": 5,
						"y_count": 8,
						"x_step": 32,
						"y_step": 32,
						"image": "d:/ymir work/ui/public/Slot_Base.sub",
					},
					{
						"name": "OkButton",
						"type": "button",
						"x": 21,
						"y": (295 + 26),
						"width": 61,
						"height": 21,
						"text": uiScriptLocale.Get("OK"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
					{
						"name": "CloseButton",
						"type": "button",
						"x": 104,
						"y": (295 + 26),
						"width": 61,
						"height": 21,
						"text": uiScriptLocale.Get("CLOSE"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
