# Converted from client/root/uiscript/selectempirewindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var TITLE_BAR_Y: Variant = null
	var BACKGROUND_Y: Variant = null
	var EMPIRE_PATH: Variant = null
	var window: Variant = null
	TITLE_BAR_Y = (-70)
	BACKGROUND_Y = 80
	EMPIRE_PATH = "d:/ymir work/ui/empire_select/"
	window = {
		"name": "SelectCharacterWindow",
		"x": 0,
		"y": 0,
		"width": SCREEN_WIDTH,
		"height": SCREEN_HEIGHT,
		"children": [
			{
				"name": "Background",
				"type": "expanded_image",
				"x": 0,
				"y": 0,
				"x_scale": UiUtil.div(float(SCREEN_WIDTH), 1920.0),
				"y_scale": UiUtil.div(float(SCREEN_HEIGHT), 1080.0),
				"image": (EMPIRE_PATH + "background.jpg"),
			},
			{
				"name": "ExitButton",
				"type": "button",
				"x": 0,
				"y": 280,
				"default_image": (EMPIRE_PATH + "exit_button01.tga"),
				"over_image": (EMPIRE_PATH + "exit_button02.tga"),
				"down_image": (EMPIRE_PATH + "exit_button01.tga"),
				"horizontal_align": "center",
				"vertical_align": "center",
				"children": [
					{
						"name": "ExitText",
						"type": "text",
						"x": 26,
						"y": 3,
						"text": uiScriptLocale.Get("EMPIRE_EXIT"),
						"color": 4287254864,
					},
				],
			},
			{
				"name": "JinnoBackground",
				"type": "image",
				"x": (-200),
				"y": BACKGROUND_Y,
				"image": (EMPIRE_PATH + "background.tga"),
				"vertical_align": "center",
				"horizontal_align": "center",
				"children": [
					{
						"name": "FlagImage",
						"type": "image",
						"x": 0,
						"y": 30,
						"image": (EMPIRE_PATH + "jinno_flag.tga"),
						"horizontal_align": "center",
					},
					{
						"name": "JinnoDescription",
						"type": "text",
						"x": 6,
						"y": 135,
						"text": "",
						"color": 4284891970,
					},
					{
						"name": "SelectJinno",
						"type": "button",
						"x": 0,
						"y": 240,
						"default_image": (EMPIRE_PATH + "select_button01.tga"),
						"over_image": (EMPIRE_PATH + "select_button02.tga"),
						"down_image": (EMPIRE_PATH + "select_button01.tga"),
						"text": uiScriptLocale.Get("EMPIRE_SELECT"),
						"outline": 1,
						"horizontal_align": "center",
					},
				],
			},
			{
				"name": "JinnoTitleBar",
				"type": "image",
				"x": (-200),
				"y": TITLE_BAR_Y,
				"image": (EMPIRE_PATH + "label.tga"),
				"vertical_align": "center",
				"horizontal_align": "center",
				"children": [
					{
						"name": "JinnoText",
						"type": "text",
						"x": 0,
						"y": 38,
						"text": "",
						"color": 4280948200,
						"horizontal_align": "center",
						"text_horizontal_align": "center",
					},
				],
			},
			{
				"name": "ShinnsoBackground",
				"type": "image",
				"x": 200,
				"y": BACKGROUND_Y,
				"image": (EMPIRE_PATH + "background.tga"),
				"vertical_align": "center",
				"horizontal_align": "center",
				"children": [
					{
						"name": "FlagImage",
						"type": "image",
						"x": 0,
						"y": 30,
						"image": (EMPIRE_PATH + "shinsoo_flag.tga"),
						"horizontal_align": "center",
					},
					{
						"name": "ShinnsooDescription",
						"type": "text",
						"x": 6,
						"y": 135,
						"text": "",
						"color": 4284891970,
					},
					{
						"name": "SelectShinnso",
						"type": "button",
						"x": 0,
						"y": 240,
						"default_image": (EMPIRE_PATH + "select_button01.tga"),
						"over_image": (EMPIRE_PATH + "select_button02.tga"),
						"down_image": (EMPIRE_PATH + "select_button01.tga"),
						"text": uiScriptLocale.Get("EMPIRE_SELECT"),
						"outline": 1,
						"horizontal_align": "center",
					},
				],
			},
			{
				"name": "ShinnsoTitleBar",
				"type": "image",
				"x": 200,
				"y": TITLE_BAR_Y,
				"image": (EMPIRE_PATH + "label.tga"),
				"vertical_align": "center",
				"horizontal_align": "center",
				"children": [
					{
						"name": "ShinsooText",
						"type": "text",
						"x": 0,
						"y": 38,
						"text": "",
						"color": 4293070350,
						"horizontal_align": "center",
						"text_horizontal_align": "center",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
