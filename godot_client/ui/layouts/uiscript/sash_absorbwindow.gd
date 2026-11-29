# Converted from client/root/uiscript/sash_absorbwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var BUTTON_ROOT: Variant = null
	var window: Variant = null
	BUTTON_ROOT = "d:/ymir work/ui/public/"
	window = {
		"name": "Sash_AbsorbtionWindow",
		"x": 0,
		"y": 0,
		"style": ["movable", "float", "animate"],
		"width": 205,
		"height": 270,
		"children": [
			{
				"name": "board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": 205,
				"height": 270,
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 5,
						"y": 7,
						"width": 193,
						"color": "yellow",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 95,
								"y": 3,
								"text": uiScriptLocale.Get("SASH_ABSORB"),
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "Sash_Combine",
						"type": "image",
						"x": 9,
						"y": 35,
						"image": (uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "Acce/Acce_absorb.tga"),
						"children": [
							{
								"name": "SashSlot",
								"type": "slot",
								"x": 3,
								"y": 3,
								"width": 190,
								"height": 200,
								"slot": [
									{
										"index": 0,
										"x": 26,
										"y": 41,
										"width": 31,
										"height": 31,
									},
									{
										"index": 1,
										"x": 125,
										"y": 8,
										"width": 31,
										"height": 96,
									},
									{
										"index": 2,
										"x": 75,
										"y": 126,
										"width": 31,
										"height": 31,
									},
								],
							},
						],
					},
					{
						"name": "AcceptButton",
						"type": "button",
						"x": 30,
						"y": 235,
						"default_image": (BUTTON_ROOT + "AcceptButton00.sub"),
						"over_image": (BUTTON_ROOT + "AcceptButton01.sub"),
						"down_image": (BUTTON_ROOT + "AcceptButton02.sub"),
					},
					{
						"name": "CancelButton",
						"type": "button",
						"x": 114,
						"y": 235,
						"default_image": (BUTTON_ROOT + "CancleButton00.sub"),
						"over_image": (BUTTON_ROOT + "CancleButton01.sub"),
						"down_image": (BUTTON_ROOT + "CancleButton02.sub"),
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
