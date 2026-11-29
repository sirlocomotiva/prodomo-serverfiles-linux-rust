# Converted from client/root/uiscript/costumewindow.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var COSTUME_START_INDEX: Variant = null
	var window: Variant = null
	COSTUME_START_INDEX = item.COSTUME_SLOT_START
	if app.ENABLE_WEAPON_COSTUME_SYSTEM:
		window = {
			"name": "CostumeWindow",
			"x": ((SCREEN_WIDTH - 175) - 140),
			"y": ((SCREEN_HEIGHT - 37) - 565),
			"style": ["movable", "float", "animate"],
			"width": 140,
			"height": (180 + 47),
			"children": [
				{
					"name": "board",
					"type": "board",
					"style": ["attach"],
					"x": 0,
					"y": 0,
					"width": 140,
					"height": (180 + 47),
					"children": [
						{
							"name": "TitleBar",
							"type": "titlebar",
							"style": ["attach"],
							"x": 6,
							"y": 6,
							"width": 130,
							"color": "yellow",
							"children": [
								{
									"name": "TitleName",
									"type": "text",
									"x": 60,
									"y": 3,
									"text": uiScriptLocale.Get("COSTUME_WINDOW_TITLE"),
									"text_horizontal_align": "center",
								},
							],
						},
						{
							"name": "Costume_Base",
							"type": "image",
							"x": 13,
							"y": 38,
							"image": (uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "costume/new_costume_bg.jpg"),
							"children": [
								{
									"name": "CostumeSlot",
									"type": "slot",
									"x": 3,
									"y": 3,
									"width": 127,
									"height": 145,
									"slot": [
										{
											"index": (COSTUME_START_INDEX + 0),
											"x": 62,
											"y": 45,
											"width": 32,
											"height": 64,
										},
										{
											"index": (COSTUME_START_INDEX + 1),
											"x": 62,
											"y": 9,
											"width": 32,
											"height": 32,
										},
										{
											"index": (COSTUME_START_INDEX + 2),
											"x": 13,
											"y": 126,
											"width": 32,
											"height": 32,
										},
										{
											"index": (COSTUME_START_INDEX + 3),
											"x": 62,
											"y": 126,
											"width": 32,
											"height": 32,
										},
										{
											"index": item.COSTUME_SLOT_WEAPON,
											"x": 13,
											"y": 13,
											"width": 32,
											"height": 96,
										},
									],
								},
								{
									"name": "BodyToolTipButton",
									"type": "toggle_button",
									"x": 62,
									"y": 45,
									"tooltip_text": uiScriptLocale.Get("HIDE_COSTUME"),
									"default_image": "d:/ymir work/ui/pattern/visible_mark_01.tga",
									"over_image": "d:/ymir work/ui/pattern/visible_mark_02.tga",
									"down_image": "d:/ymir work/ui/pattern/visible_mark_03.tga",
								},
								{
									"name": "HairToolTipButton",
									"type": "toggle_button",
									"x": 62,
									"y": 9,
									"tooltip_text": uiScriptLocale.Get("HIDE_COSTUME"),
									"default_image": "d:/ymir work/ui/pattern/visible_mark_01.tga",
									"over_image": "d:/ymir work/ui/pattern/visible_mark_02.tga",
									"down_image": "d:/ymir work/ui/pattern/visible_mark_03.tga",
								},
								{
									"name": "SashToolTipButton",
									"type": "toggle_button",
									"x": 62,
									"y": 126,
									"tooltip_text": uiScriptLocale.Get("HIDE_COSTUME"),
									"default_image": "d:/ymir work/ui/pattern/visible_mark_01.tga",
									"over_image": "d:/ymir work/ui/pattern/visible_mark_02.tga",
									"down_image": "d:/ymir work/ui/pattern/visible_mark_03.tga",
								},
								{
									"name": "WeaponToolTipButton",
									"type": "toggle_button",
									"x": 13,
									"y": 13,
									"tooltip_text": uiScriptLocale.Get("HIDE_COSTUME"),
									"default_image": "d:/ymir work/ui/pattern/visible_mark_01.tga",
									"over_image": "d:/ymir work/ui/pattern/visible_mark_02.tga",
									"down_image": "d:/ymir work/ui/pattern/visible_mark_03.tga",
								},
								{
									"name": "AuraToolTipButton",
									"type": "toggle_button",
									"x": 13,
									"y": 30,
									"tooltip_text": uiScriptLocale.Get("HIDE_COSTUME"),
									"default_image": "d:/ymir work/ui/pattern/visible_mark_01.tga",
									"over_image": "d:/ymir work/ui/pattern/visible_mark_02.tga",
									"down_image": "d:/ymir work/ui/pattern/visible_mark_03.tga",
								},
							],
						},
					],
				},
			],
		}
	else:
		if app.ENABLE_MOUNT_COSTUME_SYSTEM:
			if false:
				window = {
					"name": "CostumeWindow",
					"x": ((SCREEN_WIDTH - 175) - 140),
					"y": ((SCREEN_HEIGHT - 37) - 565),
					"style": ["movable", "float"],
					"width": 140,
					"height": (180 + 47),
					"children": [
						{
							"name": "board",
							"type": "board",
							"style": ["attach"],
							"x": 0,
							"y": 0,
							"width": 140,
							"height": (180 + 47),
							"children": [
								{
									"name": "TitleBar",
									"type": "titlebar",
									"style": ["attach"],
									"x": 6,
									"y": 6,
									"width": 130,
									"color": "yellow",
									"children": [
										{
											"name": "TitleName",
											"type": "text",
											"x": 60,
											"y": 3,
											"text": uiScriptLocale.Get("COSTUME_WINDOW_TITLE"),
											"text_horizontal_align": "center",
										},
									],
								},
								{
									"name": "Costume_Base",
									"type": "image",
									"x": 13,
									"y": 38,
									"image": (uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "costume/new_costume_bg.jpg"),
									"children": [
										{
											"name": "CostumeSlot",
											"type": "slot",
											"x": 3,
											"y": 3,
											"width": 127,
											"height": 145,
											"slot": [
												{
													"index": (COSTUME_START_INDEX + 0),
													"x": 62,
													"y": 45,
													"width": 32,
													"height": 64,
												},
												{
													"index": (COSTUME_START_INDEX + 1),
													"x": 62,
													"y": 9,
													"width": 32,
													"height": 32,
												},
												{
													"index": (COSTUME_START_INDEX + 2),
													"x": 13,
													"y": 126,
													"width": 32,
													"height": 32,
												},
												{
													"index": (COSTUME_START_INDEX + 3),
													"x": 62,
													"y": 126,
													"width": 32,
													"height": 32,
												},
											],
										},
									],
								},
							],
						},
					],
				}
			else:
				window = {
					"name": "CostumeWindow",
					"x": ((SCREEN_WIDTH - 175) - 140),
					"y": ((SCREEN_HEIGHT - 37) - 565),
					"style": ["movable", "float"],
					"width": 140,
					"height": (180 + 47),
					"children": [
						{
							"name": "board",
							"type": "board",
							"style": ["attach"],
							"x": 0,
							"y": 0,
							"width": 140,
							"height": (180 + 47),
							"children": [
								{
									"name": "TitleBar",
									"type": "titlebar",
									"style": ["attach"],
									"x": 6,
									"y": 6,
									"width": 130,
									"color": "yellow",
									"children": [
										{
											"name": "TitleName",
											"type": "text",
											"x": 60,
											"y": 3,
											"text": uiScriptLocale.Get("COSTUME_WINDOW_TITLE"),
											"text_horizontal_align": "center",
										},
									],
								},
								{
									"name": "Costume_Base",
									"type": "image",
									"x": 13,
									"y": 38,
									"image": (uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "costume/new_costume_bg.jpg"),
									"children": [
										{
											"name": "CostumeSlot",
											"type": "slot",
											"x": 3,
											"y": 3,
											"width": 127,
											"height": 145,
											"slot": [
												{
													"index": (COSTUME_START_INDEX + 0),
													"x": 62,
													"y": 45,
													"width": 32,
													"height": 64,
												},
												{
													"index": (COSTUME_START_INDEX + 1),
													"x": 62,
													"y": 9,
													"width": 32,
													"height": 32,
												},
												{
													"index": (COSTUME_START_INDEX + 2),
													"x": 13,
													"y": 125,
													"width": 32,
													"height": 32,
												},
											],
										},
									],
								},
							],
						},
					],
				}
		else:
			window = {
				"name": "CostumeWindow",
				"x": ((SCREEN_WIDTH - 175) - 140),
				"y": ((SCREEN_HEIGHT - 37) - 565),
				"style": ["movable", "float"],
				"width": 140,
				"height": 180,
				"children": [
					{
						"name": "board",
						"type": "board",
						"style": ["attach"],
						"x": 0,
						"y": 0,
						"width": 140,
						"height": 180,
						"children": [
							{
								"name": "TitleBar",
								"type": "titlebar",
								"style": ["attach"],
								"x": 6,
								"y": 6,
								"width": 130,
								"color": "yellow",
								"children": [
									{
										"name": "TitleName",
										"type": "text",
										"x": 60,
										"y": 3,
										"text": uiScriptLocale.Get("COSTUME_WINDOW_TITLE"),
										"text_horizontal_align": "center",
									},
								],
							},
							{
								"name": "Costume_Base",
								"type": "image",
								"x": 13,
								"y": 38,
								"image": (uiScriptLocale.Get("LOCALE_UISCRIPT_PATH") + "costume/costume_bg.jpg"),
								"children": [
									{
										"name": "CostumeSlot",
										"type": "slot",
										"x": 3,
										"y": 3,
										"width": 127,
										"height": 145,
										"slot": [
											{
												"index": (COSTUME_START_INDEX + 0),
												"x": 61,
												"y": 45,
												"width": 32,
												"height": 64,
											},
											{
												"index": (COSTUME_START_INDEX + 1),
												"x": 61,
												"y": 8,
												"width": 32,
												"height": 32,
											},
											{
												"index": (COSTUME_START_INDEX + 2),
												"x": 5,
												"y": 145,
												"width": 32,
												"height": 32,
											},
										],
									},
								],
							},
						],
					},
				],
			}
	return window if window is Dictionary else {}
