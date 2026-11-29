# Converted from client/root/uiscript/privateshopsalehistorydialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var GOLD_COLOR: Variant = null
	var GREY_COLOR: Variant = null
	var BOARD_WIDTH: Variant = null
	var window: Variant = null
	LOCALE_PATH = "d:/ymir work/ui/privatesearch/"
	GOLD_COLOR = 4294894510
	GREY_COLOR = 4288716960
	BOARD_WIDTH = 730
	if app.ENABLE_CHEQUE_SYSTEM:
		window = {
			"name": "PrivateShopSaleHistoryDialog",
			"x": 0,
			"y": 0,
			"style": ["movable", "float"],
			"width": BOARD_WIDTH,
			"height": 410,
			"children": [
				{
					"name": "board",
					"type": "board_with_titlebar",
					"x": 0,
					"y": 0,
					"width": BOARD_WIDTH,
					"height": 410,
					"title": uiScriptLocale.Get("PRIVATESHOPSEARCH_SEARCH_BAR"),
				},
			],
		}
	else:
		window = {
			"name": "PrivateShopSaleHistoryDialog",
			"x": 0,
			"y": 0,
			"style": ["movable", "float"],
			"width": BOARD_WIDTH,
			"height": 410,
			"children": [
				{
					"name": "board",
					"type": "board_with_titlebar",
					"x": 0,
					"y": 0,
					"width": BOARD_WIDTH,
					"height": 410,
					"title": uiScriptLocale.Get("PRIVATESHOPSEARCH_SEARCH_BAR"),
				},
			],
		}
	return window if window is Dictionary else {}
