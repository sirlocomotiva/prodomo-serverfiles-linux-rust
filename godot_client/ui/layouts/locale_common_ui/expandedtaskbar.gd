# Converted from client/locale/common/ui/expandedtaskbar.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var Y_ADD_POSITION: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/game/"
	Y_ADD_POSITION = 0
	window = {
		"name": "ExpandTaskBar",
		"x": (UiUtil.div(SCREEN_WIDTH, 2) - 5),
		"y": (SCREEN_HEIGHT - 74),
		"width": 37,
		"height": 37,
		"children": [
			{
				"name": "ExpanedTaskBar_Board",
				"type": "window",
				"x": 0,
				"y": 0,
				"width": 37,
				"height": 37,
				"children": [],
			},
		],
	}
	return window if window is Dictionary else {}
