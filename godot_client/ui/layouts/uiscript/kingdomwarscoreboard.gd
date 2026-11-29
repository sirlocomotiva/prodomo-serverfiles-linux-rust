# Converted from client/root/uiscript/kingdomwarscoreboard.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var THINBOARD_WIDTH: Variant = null
	var THINBOARD_HEIGHT: Variant = null
	var POS_X: Variant = null
	var POS_Y: Variant = null
	var window: Variant = null
	THINBOARD_WIDTH = 160
	THINBOARD_HEIGHT = 85
	POS_X = 25
	POS_Y = 210
	window = {
		"name": "EventRewardListWindow",
		"type": "window",
		"style": ["movable", "float"],
		"x": POS_X,
		"y": (SCREEN_HEIGHT - POS_Y),
		"width": THINBOARD_WIDTH,
		"height": THINBOARD_HEIGHT,
		"children": [
			{
				"name": "board",
				"type": "thinboard",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": THINBOARD_WIDTH,
				"height": THINBOARD_HEIGHT,
				"children": [
					{
						"name": "ShinsooFlag",
						"type": "image",
						"x": 10,
						"y": 10,
						"image": "d:/ymir work/ui/public/battle/empire_shinsu.sub",
					},
					{
						"name": "ShinsooScoreText",
						"type": "text",
						"x": 40,
						"y": 10,
						"text": localeInfo.Get("EMPIRE_A"),
					},
					{
						"name": "ChunjoFlag",
						"type": "image",
						"x": 10,
						"y": 35,
						"image": "d:/ymir work/ui/public/battle/empire_chunjo.sub",
					},
					{
						"name": "ChunjoScoreText",
						"type": "text",
						"x": 40,
						"y": 35,
						"text": localeInfo.Get("EMPIRE_B"),
					},
					{
						"name": "JinnoFlag",
						"type": "image",
						"x": 10,
						"y": 60,
						"image": "d:/ymir work/ui/public/battle/empire_jinno.sub",
					},
					{
						"name": "JinnoScoreText",
						"type": "text",
						"x": 40,
						"y": 60,
						"text": localeInfo.Get("EMPIRE_C"),
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
