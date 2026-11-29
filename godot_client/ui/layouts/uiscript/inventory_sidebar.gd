# Converted from client/root/uiscript/inventory_sidebar.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "sideBarBoard",
		"x": (-15),
		"y": 3,
		"width": 60,
		"height": 295,
		"style": ["attach", "float", "animate"],
		"children": [
			{
				"name": "board",
				"type": "invisibleboard",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": 60,
				"height": 325,
				"children": [
					{
						"name": "SpecialInventory",
						"type": "button",
						"x": 13,
						"y": 124,
						"default_image": "d:/ymir work/ui/inventory_buttons/btn_stack_1.png",
						"over_image": "d:/ymir work/ui/inventory_buttons/btn_stack_2.png",
						"down_image": "d:/ymir work/ui/inventory_buttons/btn_stack_3.png",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
