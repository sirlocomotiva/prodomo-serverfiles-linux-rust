# Converted from client/locale/common/ui/giftbox.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var Y_ADD_POSITION: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/game/"
	Y_ADD_POSITION = 0
	window = {
		"name": "GiftBox",
		"x": 0,
		"y": (SCREEN_HEIGHT - 45),
		"width": 50,
		"height": 50,
		"children": [
			{
				"name": "GiftBox_Icon",
				"type": "image",
				"x": 5,
				"y": ((-90) + Y_ADD_POSITION),
				"width": 50,
				"height": 50,
				"image": "D:/Ymir Work/UI/Pattern/GiftBox/present_for_fruends_icon.tga",
			},
			{
				"name": "GiftBox_ToolTip",
				"x": 0,
				"y": 0,
				"width": 50,
				"height": 10,
				"type": "window",
			},
		],
	}
	return window if window is Dictionary else {}
