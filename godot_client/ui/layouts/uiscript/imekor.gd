# Converted from client/root/uiscript/imekor.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/game/"
	window = {
		"name": "IME",
		"x": 100,
		"y": 300,
		"width": 155,
		"height": 25,
		"children": [
			{
				"name": "Base_Board_01",
				"type": "image",
				"x": 0,
				"y": 0,
				"image": "d:/ymir work/ui/public/HorizontalCandidateBoard.sub",
			},
			{
				"name": "CandidateList",
				"type": "candidate_list",
				"x": (5 + 2),
				"y": 10,
				"item_xsize": 16,
				"item_ysize": 16,
				"item_step": 16,
			},
		],
	}
	return window if window is Dictionary else {}
