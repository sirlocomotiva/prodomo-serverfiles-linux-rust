# Converted from client/root/uiscript/privateshopsearchfilterslot.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var BOARD_WIDTH: Variant = null
	var BOARD_HEIGHT: Variant = null
	var window: Variant = null
	BOARD_WIDTH = 220
	BOARD_HEIGHT = 160
	window = {
		"name": "PrivateShopSearchFilterSlot",
		"x": 0,
		"y": 0,
		"width": BOARD_WIDTH,
		"height": BOARD_HEIGHT,
		"children": [
			{
				"name": "Background",
				"type": "imagebox",
				"x": 0,
				"y": 0,
				"width": BOARD_WIDTH,
				"height": BOARD_HEIGHT,
				"title": uiScriptLocale.Get("PRIVATESHOPSEARCH_FILTER_SELECT_TITLE"),
				"children": [
					{
						"name": "FilterScrollBar",
						"type": "scrollbar",
						"x": (BOARD_WIDTH - 30),
						"y": 30,
						"size": 123,
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
