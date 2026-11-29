# Converted from client/root/scripts/prodomo_loading/prodomo_loading_ui.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT_PATH: Variant = null
	var window: Variant = null
	ROOT_PATH = "d:/ymir work/ui/interface/intro_design/loading/{}"
	window = {
		"name": "LoadingWindow",
		"x": 0,
		"y": 0,
		"width": SCREEN_WIDTH,
		"height": SCREEN_HEIGHT,
		"children": [
			{
				"name": "BackGround",
				"type": "expanded_image",
				"x": 0,
				"y": 0,
				"x_scale": UiUtil.div(float(SCREEN_WIDTH), 1920.0),
				"y_scale": UiUtil.div(float(SCREEN_HEIGHT), 1080.0),
				"image": str(ROOT_PATH).replace("{}", str("background.jpg")),
			},
		],
	}
	return window if window is Dictionary else {}
