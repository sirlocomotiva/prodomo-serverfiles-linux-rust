"""
* Date : YMD.2020.08.23
* File : DailyGiftWindow.py
* Author : Owsap
* 0x001
*
* (C) 2020 Owsap Productions
"""

import uiScriptLocale

GRID_TABLE_WIDTH = 362
GRID_TABLE_HEIGHT = 93

THINBOARD_HEIGHT = 25
BOARD_WIDTH = GRID_TABLE_WIDTH + 16
BOARD_HEIGHT = GRID_TABLE_HEIGHT + 40 + THINBOARD_HEIGHT

ROOT = "d:/ymir work/ui/game/daily_gift/"

window = {
	"name" : "DailyGiftWindow",

	"x" : 0,
	"y" : 0,

	"style" : ("movable", "float", "animate",),

	"width" : BOARD_WIDTH,
	"height" : BOARD_HEIGHT,

	"children" :
	(
		{
			"name" : "board",
			"type" : "board_with_titlebar",

			"x" : 0,
			"y" : 0,

			"width" : BOARD_WIDTH,
			"height" : BOARD_HEIGHT,

			"title" : uiScriptLocale.DAILY_GIFT_TITLE,

			"children" :
			(
				{
					"name" : "GridTableBgImage",
					"type" : "image",

					"x" : 8,
					"y" : 30,

					"image" : ROOT + "grid_table_bg.tga",

					"children" :
					(
						# Slots, ...
						{
							"name" : "ItemSlot",
							"type" : "slot",

							"x" : 15,
							"y" : 15,

							"width" : 332,
							"height" : 32,

							"image" : "d:/ymir work/ui/public/Slot_Base.sub",

							"slot" :
							(
								{ "index" : 0, "x" : 0, "y" : 0, "width" : 32, "height" : 32 },
								{ "index" : 1, "x" : 50, "y" : 0, "width" : 32, "height" : 32 },
								{ "index" : 2, "x" : 100, "y" : 0, "width" : 32, "height" : 32 },
								{ "index" : 3, "x" : 150, "y" : 0, "width" : 32, "height" : 32 },
								{ "index" : 4, "x" : 200, "y" : 0, "width" : 32, "height" : 32 },
								{ "index" : 5, "x" : 250, "y" : 0, "width" : 32, "height" : 32 },
								{ "index" : 6, "x" : 300, "y" : 0, "width" : 32, "height" : 32 },
							)
						},
					)
				},
				{
					"name" : "CashThinBoard",
					"type" : "thinboard_circle",

					"x" : 8,
					"y" : THINBOARD_HEIGHT + 10 - 1,

					"width" : BOARD_WIDTH - 20,
					"height" : THINBOARD_HEIGHT,

					"vertical_align" : "bottom",

					"children" :
					(
						{
							"name" : "ExpandedImgBg",
							"type" : "expanded_image",

							"x" : 30,
							"y" : 0,
							"vertical_align" : "center",

							"image" : "d:/ymir work/ui/quest_re/quest_tab_01.tga",
						},
						{
							"name" : "ToolTipButton",
							"type" : "button",

							"x" : 5, # (BOARD_WIDTH - 115) - 8,
							"y" : 0,
							"vertical_align" : "center",

							"default_image" : "d:/ymir work/ui/pattern/q_mark_01.tga",
							"over_image" : "d:/ymir work/ui/pattern/q_mark_02.tga",
							"down_image" : "d:/ymir work/ui/pattern/q_mark_01.tga",
						},
						# {
							# "name" : "ResetButton",
							# "type" : "button",

							# "x" : 5,
							# "y" : 0,
							# "vertical_align" : "center",

							# "text" : "",
							# "text_height" : 6,

							# "default_image" : "d:/ymir work/ui/gemshop/gemshop_refreshbutton_down.sub",
							# "over_image" : "d:/ymir work/ui/gemshop/gemshop_refreshbutton_over.sub",
							# "down_image" : "d:/ymir work/ui/gemshop/gemshop_refreshbutton_up.sub",
						# },
						{
							"name" : "CashIconImg",
							"type" : "expanded_image",

							"x" : (BOARD_WIDTH - 88) - 8 - 7,
							"y" : 0,
							"vertical_align" : "center",

							"x_scale" : 0.8,
							"y_scale" : 0.8,

							"image" : "icon/item/money.tga",
						},
						{
							"name" : "CashSlotImg",
							"type" : "image",

							"x" : (BOARD_WIDTH - 88) - 8 + 20,
							"y" : 0,
							"vertical_align" : "center",

							"image" : "d:/ymir work/ui/public/Parameter_Slot_01.sub",

							"children" :
							(
								{
									"name" : "CashText",
									"type" : "text",

									"x" : 3,
									"y" : 3,

									"horizontal_align" : "right",
									"text_horizontal_align" : "right",

									"text" : "0",
								},
							),
						},
					)
				},
			)
		},
	)
}
