# Converted from client/root/uiscript/atlaswindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/minimap/"
	window = {
		"name": "AtlasWindow",
		"style": ["movable", "float"],
		"x": (((SCREEN_WIDTH - 136) - 256) - 10),
		"y": 0,
		"width": (256 + 15),
		"height": (256 + 38),
		"children": [
			{
				"name": "board",
				"type": "board_with_titlebar",
				"x": 0,
				"y": 0,
				"width": (256 + 15),
				"height": (256 + 38),
				"title": uiScriptLocale.Get("ZONE_MAP"),
			},
		],
	}
	return window if window is Dictionary else {}
