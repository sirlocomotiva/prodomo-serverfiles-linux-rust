# Converted from client/root/uiscript/passworddialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "PasswordDialog",
		"x": 0,
		"y": 0,
		"style": ["movable", "float", "animate"],
		"width": 170,
		"height": 90,
		"children": [
			{
				"name": "board",
				"type": "board",
				"x": 0,
				"y": 0,
				"width": 170,
				"height": 90,
				"children": [
					{
						"name": "titlebar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 8,
						"y": 8,
						"width": 154,
						"color": "gray",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": UiUtil.div(154, 2),
								"y": 3,
								"text": uiScriptLocale.Get("PASSWORD_TITLE"),
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "password_slot",
						"type": "image",
						"x": 0,
						"y": 34,
						"horizontal_align": "center",
						"image": "d:/ymir work/ui/public/Parameter_Slot_02.sub",
						"children": [
							{
								"name": "password_value",
								"type": "editline",
								"x": 3,
								"y": 3,
								"width": 60,
								"height": 18,
								"input_limit": 6,
								"secret_flag": 1,
							},
						],
					},
					{
						"name": "accept_button",
						"type": "button",
						"x": ((UiUtil.div(170, 2) - 61) - 5),
						"y": 58,
						"text": uiScriptLocale.Get("OK"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
					{
						"name": "cancel_button",
						"type": "button",
						"x": (UiUtil.div(170, 2) + 5),
						"y": 58,
						"text": uiScriptLocale.Get("CANCEL"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
