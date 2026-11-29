# Converted from client/root/uiscript/beltinventorywindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var EQUIPMENT_START_INDEX: Variant = null
	var window: Variant = null
	EQUIPMENT_START_INDEX = 90
	window = {
		"name": "BeltInventoryWindow",
		"style": ["movable", "float", "animate"],
		"x": ((SCREEN_WIDTH - 176) - 140),
		"y": (((SCREEN_HEIGHT - 37) - 565) + 32),
		"width": 148,
		"height": 139,
		"type": "image",
		"image": "d:/ymir work/ui/game/belt_inventory/bg.tga",
		"children": [
			{
				"name": "ExpandBtn",
				"type": "button",
				"x": 2,
				"y": 57,
				"default_image": "d:/ymir work/ui/game/belt_inventory/btn_expand_normal.tga",
				"over_image": "d:/ymir work/ui/game/belt_inventory/btn_expand_over.tga",
				"down_image": "d:/ymir work/ui/game/belt_inventory/btn_expand_down.tga",
				"disable_image": "d:/ymir work/ui/game/belt_inventory/btn_expand_disabled.tga",
			},
			{
				"name": "BeltInventoryLayer",
				"x": 5,
				"y": 0,
				"width": 148,
				"height": 139,
				"children": [
					{
						"name": "MinimizeBtn",
						"type": "button",
						"x": 2,
						"y": 15,
						"width": 10,
						"default_image": "d:/ymir work/ui/game/belt_inventory/btn_minimize_normal.tga",
						"over_image": "d:/ymir work/ui/game/belt_inventory/btn_minimize_over.tga",
						"down_image": "d:/ymir work/ui/game/belt_inventory/btn_minimize_down.tga",
						"disable_image": "d:/ymir work/ui/game/belt_inventory/btn_minimize_disabled.tga",
					},
					{
						"name": "BeltInventoryBoard",
						"type": "board",
						"style": ["attach", "float"],
						"x": 10,
						"y": 0,
						"width": 138,
						"height": 139,
						"children": [
							{
								"name": "BeltInventorySlot",
								"type": "grid_table",
								"x": 5,
								"y": 5,
								"start_index": item.BELT_INVENTORY_SLOT_START,
								"x_count": 4,
								"y_count": 4,
								"x_step": 32,
								"y_step": 32,
								"image": "d:/ymir work/ui/public/Slot_Base.sub",
							},
						],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
