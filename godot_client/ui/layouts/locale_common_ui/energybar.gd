# Converted from client/locale/common/ui/energybar.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var Y_ADD_POSITION: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/game/"
	Y_ADD_POSITION = 0
	window = {
		"name": "EnergyBar",
		"x": 0,
		"y": (SCREEN_HEIGHT - 55),
		"width": 50,
		"height": 10,
		"children": [
			{
				"name": "EnergyGauge_Board",
				"type": "image",
				"x": 0,
				"y": ((-10) + Y_ADD_POSITION),
				"image": "D:/Ymir Work/UI/Pattern/EnergyGauge/energygauge_base.tga",
				"children": [
					{
						"name": "EnergyGauge_Empty",
						"type": "expanded_image",
						"x": 5,
						"y": 8,
						"image": "D:/Ymir Work/UI/Pattern/EnergyGauge/gauge_empty.tga",
					},
					{
						"name": "EnergyGauge_Hungry",
						"type": "expanded_image",
						"x": 5,
						"y": 8,
						"image": "D:/Ymir Work/UI/Pattern/EnergyGauge/gauge_hungry.tga",
					},
					{
						"name": "EnergyGauge_Full",
						"type": "expanded_image",
						"x": 5,
						"y": 8,
						"image": "D:/Ymir Work/UI/Pattern/EnergyGauge/gauge_full.tga",
					},
				],
			},
			{
				"name": "EnergyGauge_ToolTip",
				"x": 0,
				"y": 0,
				"width": 50,
				"height": 10,
				"type": "window",
			},
		],
	}
	return window if window is Dictionary else {}
