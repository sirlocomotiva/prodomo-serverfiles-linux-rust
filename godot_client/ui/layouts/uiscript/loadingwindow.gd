# Converted from client/root/uiscript/loadingwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "LoginWindow",
		"sytle": ["movable"],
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
				"image": "d:/ymir work/ui/intro/pattern/Line_Pattern.tga",
				"x_scale": UiUtil.div(float(SCREEN_WIDTH), 800.0),
				"y_scale": UiUtil.div(float(SCREEN_HEIGHT), 600.0),
			},
			{
				"name": "ErrorMessage",
				"type": "text",
				"x": 10,
				"y": 10,
				"text": uiScriptLocale.Get("LOAD_ERROR"),
			},
			{
				"name": "GageBoard",
				"type": "window",
				"x": (UiUtil.div((float(SCREEN_WIDTH) * 400), 800.0) - 200),
				"y": UiUtil.div((float(SCREEN_HEIGHT) * 500), 600.0),
				"width": 400,
				"height": 80,
				"children": [
					{
						"name": "BackGage",
						"type": "ani_image",
						"x": 0,
						"y": 0,
						"delay": 1,
						"images": [
							"d:/ymir work/ui/intro/loading/00.sub",
							"d:/ymir work/ui/intro/loading/01.sub",
							"d:/ymir work/ui/intro/loading/02.sub",
							"d:/ymir work/ui/intro/loading/03.sub",
							"d:/ymir work/ui/intro/loading/04.sub",
							"d:/ymir work/ui/intro/loading/05.sub",
							"d:/ymir work/ui/intro/loading/06.sub",
							"d:/ymir work/ui/intro/loading/07.sub",
							"d:/ymir work/ui/intro/loading/08.sub",
							"d:/ymir work/ui/intro/loading/09.sub",
							"d:/ymir work/ui/intro/loading/10.sub",
							"d:/ymir work/ui/intro/loading/11.sub",
							"d:/ymir work/ui/intro/loading/12.sub",
							"d:/ymir work/ui/intro/loading/13.sub",
							"d:/ymir work/ui/intro/loading/14.sub",
							"d:/ymir work/ui/intro/loading/15.sub",
							"d:/ymir work/ui/intro/loading/16.sub",
							"d:/ymir work/ui/intro/loading/17.sub",
							"d:/ymir work/ui/intro/loading/18.sub",
							"d:/ymir work/ui/intro/loading/19.sub",
							"d:/ymir work/ui/intro/loading/20.sub",
							"d:/ymir work/ui/intro/loading/21.sub",
							"d:/ymir work/ui/intro/loading/22.sub",
							"d:/ymir work/ui/intro/loading/23.sub",
						],
					},
					{
						"name": "BackGage",
						"type": "expanded_image",
						"x": 70,
						"y": 25,
						"image": "d:/ymir work/ui/intro/loading/gauge_empty.sub",
					},
					{
						"name": "FullGage",
						"type": "expanded_image",
						"x": 70,
						"y": 25,
						"image": "d:/ymir work/ui/intro/loading/gauge_full.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
