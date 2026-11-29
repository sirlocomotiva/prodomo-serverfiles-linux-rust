# Converted from client/root/uiscript/questdialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var window: Variant = null
	var QUEST_BOARD_WIDTH_ADJUSTMENT_VALUE: Variant = null
	ROOT = "d:/ymir work/ui/public/"
	if app.ENABLE_QUEST_WIDTH_EXPANSION:
		QUEST_BOARD_WIDTH_ADJUSTMENT_VALUE = 2
	window = {
		"name": "QuestDialog",
		"style": ["float"],
		"x": 0,
		"y": 0,
		"width": 800,
		"height": 450,
		"children": [
			{
				"name": "board",
				"type": "thinboard",
				"style": ["attach", "ignore_size"],
				"x": 0,
				"y": 0,
				"horizontal_align": "center",
				"vertical_align": "center",
				"width": 350,
				"height": 300,
			},
		],
	}
	if app.ENABLE_QUEST_WIDTH_EXPANSION:
		window["children"][0]["width"] = (window["children"][0]["width"] * QUEST_BOARD_WIDTH_ADJUSTMENT_VALUE)
	return window if window is Dictionary else {}
