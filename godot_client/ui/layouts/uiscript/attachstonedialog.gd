# Converted from client/root/uiscript/attachstonedialog.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "AttachStoneDialog",
		"style": ["movable", "float", "animate"],
		"x": 0,
		"y": 0,
		"width": 0,
		"height": 0,
		"children": [
			{
				"name": "Board",
				"type": "board",
				"style": ["attach"],
				"x": 0,
				"y": 0,
				"width": 0,
				"height": 0,
				"children": [
					{
						"name": "TitleBar",
						"type": "titlebar",
						"style": ["attach"],
						"x": 8,
						"y": 8,
						"width": 0,
						"color": "red",
						"children": [
							{
								"name": "TitleName",
								"type": "text",
								"text": uiScriptLocale.Get("ATTACH_METIN_TITLE"),
								"horizontal_align": "center",
								"text_horizontal_align": "center",
								"x": 0,
								"y": 3,
							},
						],
					},
					{
						"name": "AttachMetinArrow",
						"type": "image",
						"x": 0,
						"y": (-33),
						"horizontal_align": "center",
						"vertical_align": "center",
						"image": "d:/ymir work/ui/game/windows/attach_metin_arrow.sub",
					},
					{
						"name": "MetinSlot",
						"type": "image",
						"x": 0,
						"y": 5,
						"horizontal_align": "center",
						"vertical_align": "center",
						"image": "d:/ymir work/ui/game/windows/metin_slot_silver.sub",
						"children": [
							{
								"name": "MetinImage",
								"type": "image",
								"x": 1,
								"y": 1,
								"horizontal_align": "center",
								"image": "d:/ymir work/ui/game/windows/metin_slot_silver.sub",
							},
						],
					},
					{
						"name": "Question",
						"type": "text",
						"text": uiScriptLocale.Get("ATTACH_METIN_INFO"),
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"text_horizontal_align": "center",
						"x": 0,
						"y": 54,
					},
					{
						"name": "AcceptButton",
						"type": "button",
						"x": (-35),
						"y": 35,
						"text": uiScriptLocale.Get("YES"),
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"default_image": "d:/ymir work/ui/public/Middle_Button_01.sub",
						"over_image": "d:/ymir work/ui/public/Middle_Button_02.sub",
						"down_image": "d:/ymir work/ui/public/Middle_Button_03.sub",
					},
					{
						"name": "CancelButton",
						"type": "button",
						"x": 35,
						"y": 35,
						"text": uiScriptLocale.Get("NO"),
						"horizontal_align": "center",
						"vertical_align": "bottom",
						"default_image": "d:/ymir work/ui/public/Middle_Button_01.sub",
						"over_image": "d:/ymir work/ui/public/Middle_Button_02.sub",
						"down_image": "d:/ymir work/ui/public/Middle_Button_03.sub",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
