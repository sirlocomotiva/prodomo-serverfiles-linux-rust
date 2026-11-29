# Converted from client/root/uiscript/changelookwindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var BUTTON_ROOT: Variant = null
	var window: Variant = null
	BUTTON_ROOT = "d:/ymir work/ui/public/"
	window = {
		"name": "ChangeLookWindow",
		"x": 0,
		"y": 0,
		"style": ["movable", "float"],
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
								"text": "",
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "ChangeLook_SlotImg",
						"type": "image",
						"x": 9,
						"y": 35,
						"image": (uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "changelook/ingame_convert.tga"),
						"children": [
							{
								"name": "ChangeLookSlot",
								"type": "slot",
								"x": 3,
								"y": 3,
								"width": 190,
								"height": 200,
								"slot": [
									{
										"index": 0,
										"x": 26,
										"y": 30,
										"width": 31,
										"height": 96,
									},
									{
										"index": 1,
										"x": 125,
										"y": 30,
										"width": 31,
										"height": 96,
									},
								],
							},
						],
					},
					{
						"name": "Cost",
						"type": "text",
						"text": "",
						"text_horizontal_align": "center",
						"x": 102,
						"y": 215,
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
