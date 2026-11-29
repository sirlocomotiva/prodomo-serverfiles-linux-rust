# Converted from client/root/uiscript/inventorymenu.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/game/"
	window = {
		"name": "InventoryMenu",
		"style": ["movable", "float", "animate"],
		"x": UiUtil.div(SCREEN_WIDTH, 2),
		"y": UiUtil.div(SCREEN_HEIGHT, 2),
		"width": 180,
		"height": 134,
		"children": [
			{
				"name": "board",
				"type": "board_with_titlebar",
				"x": 0,
				"y": 0,
				"width": 180,
				"height": 105,
				"title": uiScriptLocale.Get("INVENTORY_MENU_TITLE"),
				"children": [
					{
						"name": "menue_board",
						"type": "thinboard_circle",
						"x": 10,
						"y": 35,
						"width": 160,
						"height": 60,
						"children": [
							{
								"name": "normal_storage",
								"type": "button",
								"x": 6,
								"y": 4,
								"text": uiScriptLocale.Get("INVENTORY_MENU_NORMAL"),
								"default_image": "d:/ymir work/ui/game/myshop_deco/select_btn_01.sub",
								"over_image": "d:/ymir work/ui/game/myshop_deco/select_btn_02.sub",
								"down_image": "d:/ymir work/ui/game/myshop_deco/select_btn_03.sub",
							},
							{
								"name": "itemshop_storage",
								"type": "button",
								"x": 6,
								"y": (4 + 28),
								"text": uiScriptLocale.Get("INVENTORY_MENU_ITEMSHOP"),
								"default_image": "d:/ymir work/ui/game/myshop_deco/select_btn_01.sub",
								"over_image": "d:/ymir work/ui/game/myshop_deco/select_btn_02.sub",
								"down_image": "d:/ymir work/ui/game/myshop_deco/select_btn_03.sub",
							},
						],
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
