# Converted from client/root/uiscript/declareguildwardialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "InputDialog",
		"x": 0,
		"y": 0,
		"style": ["movable", "float"],
		"width": 230,
		"height": 130,
		"children": [
			{
				"name": "Board",
				"type": "board_with_titlebar",
				"x": 0,
				"y": 0,
				"width": 230,
				"height": 130,
				"title": uiScriptLocale.Get("GUILD_WAR_DECLARE"),
				"children": [
					{
						"name": "InputName",
						"type": "text",
						"x": 15,
						"y": 40,
						"text": uiScriptLocale.Get("GUILD_WAR_ENEMY"),
					},
					{
						"name": "InputSlot",
						"type": "slotbar",
						"x": 80,
						"y": 37,
						"width": 130,
						"height": 18,
						"children": [
							{
								"name": "InputValue",
								"type": "editline",
								"x": 3,
								"y": 3,
								"width": 90,
								"height": 18,
								"input_limit": 12,
							},
						],
					},
					{
						"name": "GameType",
						"x": 15,
						"y": 65,
						"width": (65 + (45 * 4)),
						"height": 20,
						"children": [
							{
								"name": "GameTypeLabel",
								"type": "text",
								"x": 0,
								"y": 3,
								"text": uiScriptLocale.Get("GUILD_WAR_BATTLE_TYPE"),
							},
							{
								"name": "NormalButton",
								"type": "radio_button",
								"x": 65,
								"y": 0,
								"text": uiScriptLocale.Get("GUILD_WAR_NORMAL"),
								"default_image": "d:/ymir work/ui/public/small_button_01.sub",
								"over_image": "d:/ymir work/ui/public/small_button_02.sub",
								"down_image": "d:/ymir work/ui/public/small_button_03.sub",
							},
							{
								"name": "WarpButton",
								"type": "radio_button",
								"x": (65 + (45 * 1)),
								"y": 0,
								"text": uiScriptLocale.Get("GUILD_WAR_WARP"),
								"default_image": "d:/ymir work/ui/public/small_button_01.sub",
								"over_image": "d:/ymir work/ui/public/small_button_02.sub",
								"down_image": "d:/ymir work/ui/public/small_button_03.sub",
							},
							{
								"name": "CTFButton",
								"type": "radio_button",
								"x": (65 + (45 * 2)),
								"y": 0,
								"text": uiScriptLocale.Get("GUILD_WAR_CTF"),
								"default_image": "d:/ymir work/ui/public/small_button_01.sub",
								"over_image": "d:/ymir work/ui/public/small_button_02.sub",
								"down_image": "d:/ymir work/ui/public/small_button_03.sub",
							},
						],
					},
					{
						"name": "AcceptButton",
						"type": "button",
						"x": (((-61) - 5) + 30),
						"y": 95,
						"horizontal_align": "center",
						"text": uiScriptLocale.Get("OK"),
						"default_image": "d:/ymir work/ui/public/middle_button_01.sub",
						"over_image": "d:/ymir work/ui/public/middle_button_02.sub",
						"down_image": "d:/ymir work/ui/public/middle_button_03.sub",
					},
					{
						"name": "CancelButton",
						"type": "button",
						"x": (5 + 30),
						"y": 95,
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
