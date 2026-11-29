# Converted from client/root/uiscript/changepassworddialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "ChangePasswordDialog",
		"x": 0,
		"y": 0,
		"style": ["movable", "float"],
		"width": 220,
		"height": 137,
		"children": [
			{
				"name": "board",
				"type": "board",
				"x": 0,
				"y": 0,
				"width": 220,
				"height": 137,
				"children": [
					{
						"name": "titlebar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 8,
						"y": 8,
						"width": 204,
						"color": "gray",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"x": 0,
								"y": 3,
								"horizontal_align": "center",
								"text": uiScriptLocale.Get("CHANGE_PASSWORD_TITLE"),
								"text_horizontal_align": "center",
							},
						],
					},
					{
						"name": "old_password_slot",
						"type": "image",
						"x": 135,
						"y": 34,
						"image": "d:/ymir work/ui/public/Parameter_Slot_02.sub",
						"children": [
							{
								"name": "old_password_name",
								"type": "text",
								"x": (-110),
								"y": 3,
								"text": uiScriptLocale.Get("CHANGE_PASSWORD_OLD"),
							},
							{
								"name": "old_password_value",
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
						"name": "new_password_slot",
						"type": "image",
						"x": 135,
						"y": 59,
						"image": "d:/ymir work/ui/public/Parameter_Slot_02.sub",
						"children": [
							{
								"name": "new_password_name",
								"type": "text",
								"x": (-110),
								"y": 3,
								"text": uiScriptLocale.Get("CHANGE_PASSWORD_NEW"),
							},
							{
								"name": "new_password_value",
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
						"name": "new_password_check_slot",
						"type": "image",
						"x": 135,
						"y": 79,
						"image": "d:/ymir work/ui/public/Parameter_Slot_02.sub",
						"children": [
							{
								"name": "new_password_check_name",
								"type": "text",
								"x": (-110),
								"y": 3,
								"text": uiScriptLocale.Get("CHANGE_PASSWORD_CONFIRM"),
							},
							{
								"name": "new_password_check_value",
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
						"x": (-35),
						"y": 103,
						"text": uiScriptLocale.Get("OK"),
						"horizontal_align": "center",
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
					{
						"name": "cancel_button",
						"type": "button",
						"x": 35,
						"y": 103,
						"horizontal_align": "center",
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
