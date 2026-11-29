# Converted from client/root/uiscript/custominventorywindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var WINDOW_WIDTH: Variant = null
	var WINDOW_HEIGHT: Variant = null
	var SELECT_CATEGORY_X: Variant = null
	var SELECT_CATEGORY_Y: Variant = null
	var window: Variant = null
	WINDOW_WIDTH = 186
	WINDOW_HEIGHT = 430
	SELECT_CATEGORY_X = 14
	SELECT_CATEGORY_Y = 325
	window = {
		"name": "ExpandedInventoryWindow",
		"x": ((SCREEN_WIDTH - 176) - 188),
		"y": (SCREEN_HEIGHT - 605),
		"style": ["movable", "float"],
		"width": WINDOW_WIDTH,
		"height": WINDOW_HEIGHT,
		"window_effect": true,
		"children": [
			{
				"name": "board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": WINDOW_WIDTH,
				"height": WINDOW_HEIGHT,
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 37,
						"y": 7,
						"width": 143,
						"color": "yellow",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": UiUtil.div((((WINDOW_WIDTH - 15) - 40) - 2), 2),
								"y": 3,
								"text": "Rucsac",
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "SetItemsStorage",
						"type": "button",
						"x": 7,
						"y": 7,
						"horizontal_align": "left",
						"default_image": "d:/ymir work/ui/public/button_refresh_02.sub",
						"over_image": "d:/ymir work/ui/public/button_refresh_01.sub",
						"down_image": "d:/ymir work/ui/public/button_refresh_03.sub",
					},
					{
						"name": "Inventory_Page_01",
						"type": "radio_button",
						"x": SELECT_CATEGORY_X,
						"y": SELECT_CATEGORY_Y,
						"default_image": "d:/ymir work/ui/game/windows/tab_button_large_half_01.sub",
						"over_image": "d:/ymir work/ui/game/windows/tab_button_large_half_02.sub",
						"down_image": "d:/ymir work/ui/game/windows/tab_button_large_half_03.sub",
						"children": [
							{
								"name": "Inventory_Tab_01_Print",
								"type": "text",
								"x": 0,
								"y": 0,
								"all_align": "center",
								"text": "I",
							},
						],
					},
					{
						"name": "Inventory_Page_02",
						"type": "radio_button",
						"x": (SELECT_CATEGORY_X + 39),
						"y": SELECT_CATEGORY_Y,
						"default_image": "d:/ymir work/ui/game/windows/tab_button_large_half_01.sub",
						"over_image": "d:/ymir work/ui/game/windows/tab_button_large_half_02.sub",
						"down_image": "d:/ymir work/ui/game/windows/tab_button_large_half_03.sub",
						"children": [
							{
								"name": "Inventory_Tab_02_Print",
								"type": "text",
								"x": 0,
								"y": 0,
								"all_align": "center",
								"text": "II",
							},
						],
					},
					{
						"name": "Inventory_Page_03",
						"type": "radio_button",
						"x": ((SELECT_CATEGORY_X + 39) + 39),
						"y": SELECT_CATEGORY_Y,
						"default_image": "d:/ymir work/ui/game/windows/tab_button_large_half_01.sub",
						"over_image": "d:/ymir work/ui/game/windows/tab_button_large_half_02.sub",
						"down_image": "d:/ymir work/ui/game/windows/tab_button_large_half_03.sub",
						"children": [
							{
								"name": "Inventory_Tab_03_Print",
								"type": "text",
								"x": 0,
								"y": 0,
								"all_align": "center",
								"text": "III",
							},
						],
					},
					{
						"name": "Inventory_Page_04",
						"type": "radio_button",
						"x": (((SELECT_CATEGORY_X + 39) + 39) + 39),
						"y": SELECT_CATEGORY_Y,
						"default_image": "d:/ymir work/ui/game/windows/tab_button_large_half_01.sub",
						"over_image": "d:/ymir work/ui/game/windows/tab_button_large_half_02.sub",
						"down_image": "d:/ymir work/ui/game/windows/tab_button_large_half_03.sub",
						"children": [
							{
								"name": "Inventory_Tab_04_Print",
								"type": "text",
								"x": 0,
								"y": 0,
								"all_align": "center",
								"text": "IV",
							},
						],
					},
					{
						"name": "ItemSlot",
						"type": "grid_table",
						"x": 12,
						"y": 32,
						"start_index": 0,
						"x_count": 5,
						"y_count": 9,
						"x_step": 32,
						"y_step": 32,
						"image": "d:/ymir work/ui/public/Slot_Base.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
