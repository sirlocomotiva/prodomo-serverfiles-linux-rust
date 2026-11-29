# Converted from client/root/uiscript/shamansystem.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var BOARD_WIDTH: Variant = null
	var BOARD_HEIGHT: Variant = null
	var PATH_SKILL: Variant = null
	var ICON_SLOT_FILE: Variant = null
	var ICON_LOCK_FILE: Variant = null
	var window: Variant = null
	BOARD_WIDTH = (158 + 35)
	BOARD_HEIGHT = 80
	PATH_SKILL = "d:/ymir work/ui/skill/shaman/"
	ICON_SLOT_FILE = "d:/ymir work/ui/public/Slot_Base.sub"
	ICON_LOCK_FILE = "d:/ymir work/ui/buffi/lock.tga"
	window = {
		"name": "ShamanSystemWindow",
		"style": ["movable", "float"],
		"x": UiUtil.div((SCREEN_WIDTH - BOARD_WIDTH), 2),
		"y": UiUtil.div((SCREEN_HEIGHT - BOARD_HEIGHT), 2),
		"width": BOARD_WIDTH,
		"height": BOARD_HEIGHT,
		"children": [
			{
				"name": "board",
				"type": "board_with_titlebar",
				"x": 0,
				"y": 0,
				"width": BOARD_WIDTH,
				"height": BOARD_HEIGHT,
				"title": uiScriptLocale.Get("BUFF_CHARACTER_TITLE"),
				"children": [
					{
						"name": "Slots",
						"type": "slot",
						"x": 12,
						"y": 35,
						"width": (35 * 5),
						"height": 50,
						"image": ICON_SLOT_FILE,
						"slot": [
							{
								"index": 0,
								"x": 0,
								"y": 0,
								"width": 32,
								"height": 32,
							},
							{
								"index": 1,
								"x": (35 * 1),
								"y": 0,
								"width": 32,
								"height": 32,
							},
							{
								"index": 2,
								"x": (35 * 2),
								"y": 0,
								"width": 32,
								"height": 32,
							},
							{
								"index": 3,
								"x": (35 * 3),
								"y": 0,
								"width": 32,
								"height": 32,
							},
							{
								"index": 4,
								"x": (35 * 4),
								"y": 0,
								"width": 32,
								"height": 32,
							},
						],
					},
					{
						"name": "LockToolTipButton1",
						"type": "expanded_image",
						"x": 138,
						"y": (-2),
						"vertical_align": "center",
						"x_scale": 0.8,
						"y_scale": 0.8,
						"image": "d:/ymir work/ui/buffi/lock.tga",
					},
					{
						"name": "LockToolTipButton2",
						"type": "expanded_image",
						"x": 171,
						"y": (-2),
						"vertical_align": "center",
						"x_scale": 0.8,
						"y_scale": 0.8,
						"image": "d:/ymir work/ui/buffi/lock.tga",
					},
				],
			},
		],
	}
	return window if window is Dictionary else {}
