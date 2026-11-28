import uiScriptLocale
import item
import app

import player

EQUIPMENT_START_INDEX = player.EQUIPMENT_SLOT_START

window = {
	"name" : "InventoryWindow",


	"x" : SCREEN_WIDTH - 198,
	"y" : SCREEN_HEIGHT - 37 - 543-30,

	"style" : ("movable", "float", "window_without_alpha",),

	"width" : 196,
	"height" : 543,

	"children" :
	(
		{
			"name" : "board",
			"type" : "board",
			"style" : ("attach",),

			"x" : 20,
			"y" : 0,

			"width" : 176,
			"height" : 543,

			"children" :
			(
				{
					"name" : "TitleBar",
					"type" : "titlebar",
					"style" : ("attach",),

					"x" : 8,
					"y" : 7,

					"width" : 161,
					"color" : "yellow",

					"children" :
					(
						{ "name":"TitleName", "type":"text", "x":77, "y":3, "text":uiScriptLocale.INVENTORY_TITLE, "text_horizontal_align":"center" },
					),
				},
				{
					"name" : "equipment_window",
					"type" : "window",
					"style" : ("window_without_alpha",),
					
					"x" : -13,
					"y" : 33,
					
					"width" : 178,
					"height" : 187,
					
					"children" :
					[
						{
							"name" : "Equipment_Base",
							"type" : "expanded_image",
							"style" : ("attach", "window_without_alpha",),

							"x" : 0,
							"y" : 0,

							"image" : "d:/ymir work/ui/game/inventory/equipment_bg_without_ring.tga",

							"children" :
							(

								{
									"name" : "EquipmentSlot",
									"type" : "slot",

									"x" : 25,
									"y" : 3,

									"width" : 150,
									"height" : 182,

									"slot" : (
												{"index":EQUIPMENT_START_INDEX+0, "x":39, "y":37, "width":32, "height":64},
												{"index":EQUIPMENT_START_INDEX+1, "x":39, "y":2, "width":32, "height":32},
												{"index":EQUIPMENT_START_INDEX+2, "x":39, "y":145, "width":32, "height":32},
												{"index":EQUIPMENT_START_INDEX+3, "x":75, "y":67, "width":32, "height":32},
												{"index":EQUIPMENT_START_INDEX+4, "x":3, "y":3, "width":32, "height":96},
												{"index":EQUIPMENT_START_INDEX+5, "x":114, "y":67, "width":32, "height":32},
												{"index":EQUIPMENT_START_INDEX+6, "x":114, "y":35, "width":32, "height":32},
												{"index":EQUIPMENT_START_INDEX+7, "x":2, "y":145, "width":32, "height":32},
												{"index":EQUIPMENT_START_INDEX+8, "x":75, "y":145, "width":32, "height":32},
												{"index":EQUIPMENT_START_INDEX+9, "x":114, "y":2, "width":32, "height":32},
												{"index":EQUIPMENT_START_INDEX+10, "x":75, "y":35, "width":32, "height":32},
												{"index":item.EQUIPMENT_BELT, "x":39, "y":106, "width":32, "height":32},
											),
								},
								{
									"name" : "Buttons_Base",
									"type" : "image",
				 
									"x" : 138,
									"y" : 146,
				 
									"image" : "d:/ymir work/ui/game/inventory/patrat.png",
				 
									"children" :
									(
										{
											"name" : "MallButton",
											"type" : "button",
				 
											"x" : 1.7,
											"y" : 1.5,
				 
											"tooltip_text" : uiScriptLocale.MALL_TITLE,
				 
											"default_image" : "d:/ymir work/ui/game/inventory/item_shop_01.tga",
											"over_image" : "d:/ymir work/ui/game/inventory/item_shop_02.tga",
											"down_image" : "d:/ymir work/ui/game/inventory/item_shop_03.tga",
										},
										{
											"name" : "SafeboxButton",
											"type" : "button",

											"x" : 18.5,
											"y" : 1.5,

											"tooltip_text" : uiScriptLocale.SAFE_TITLE,

											"default_image" : "d:/ymir work/ui/game/inventory/safebox_01.tga",
											"over_image" : "d:/ymir work/ui/game/inventory/safebox_02.tga",
											"down_image" : "d:/ymir work/ui/game/inventory/safebox_03.tga",
										},
										{
											"name" : "ShopButton",
											"type" : "button",

											"x" : 1.7,
											"y" : 18.5,

											"tooltip_text" : uiScriptLocale.SHOP_TITLE,

											"default_image" : "d:/ymir work/ui/game/inventory/shop_01.tga",
											"over_image" : "d:/ymir work/ui/game/inventory/shop_02.tga",
											"down_image" : "d:/ymir work/ui/game/inventory/shop_03.tga",
										},
									)
								},
							),
						},
					],
				},
				{
					"name" : "costume_window",
					"type" : "window",
					"style" : ("window_without_alpha",),
					
					"x" : -13,
					"y" : 33,
					
					"width" : 178,
					"height" : 187,
					
					"children" :
					[
						{
							"name" : "Costume_Base",
							"type" : "expanded_image",
							"style" : ("attach", "window_without_alpha",),

							"x" : 0,
							"y" : 0,

							"image" : "d:/ymir work/ui/game/inventory/equipment_bg_costume.tga",
							"children" :
							(
								{
									"name" : "CostumeSlot",
									"type" : "slot",
									"x" : 0,
									"y" : 0,
									"width" : 168,
									"height" : 182,
									"slot" : (
												{"index":item.COSTUME_SLOT_START+0, "x":85, "y":81, "width":32, "height":64},
												{"index":item.COSTUME_SLOT_START+1, "x":85, "y":40, "width":32, "height":32},
												{"index":item.COSTUME_SLOT_START+2, "x":135, "y":63, "width":32, "height":32},
												{"index":item.COSTUME_SLOT_START+3, "x":135, "y":25, "width":32, "height":32},
												{"index":item.COSTUME_SLOT_WEAPON, "x":35, "y":67, "width":32, "height":96},
												# {"index":item.EQUIPMENT_RING1, "x":8, "y":2, "width":32, "height":32},
												# {"index":item.EQUIPMENT_RING2, "x":44, "y":2, "width":32, "height":32},
												#{"index":item.EQUIPMENT_PET, "x":135, "y":103, "width":32, "height":32},
											),
								},
							),
						},
					],
				},
				{
					"name" : "Inventory_Tab_01",
					"type" : "radio_button",

					"x" : 10,
					"y" : 33 + 191,

					"default_image" : "d:/ymir work/ui/public/xsmall_button_01.sub",
					"over_image" : "d:/ymir work/ui/public/xsmall_button_02.sub",
					"down_image" : "d:/ymir work/ui/public/xsmall_button_03.sub",

					"children" :
					(
						{
							"name" : "Inventory_Tab_01_Print",
							"type" : "text",

							"x" : 0,
							"y" : 0,

							"all_align" : "center",

							"text" : "I",
						},
					),
				},
				{
					"name" : "Inventory_Tab_02",
					"type" : "radio_button",

					"x" : 10 + 39,
					"y" : 33 + 191,

					"default_image" : "d:/ymir work/ui/public/xsmall_button_01.sub",
					"over_image" : "d:/ymir work/ui/public/xsmall_button_02.sub",
					"down_image" : "d:/ymir work/ui/public/xsmall_button_03.sub",

					"children" :
					(
						{
							"name" : "Inventory_Tab_02_Print",
							"type" : "text",

							"x" : 0,
							"y" : 0,

							"all_align" : "center",

							"text" : "II",
						},
					),
				},

				{
					"name" : "Inventory_Tab_03",
					"type" : "radio_button",

					"x" : 10 + 39 + 39,
					"y" : 33 + 191,

					"default_image" : "d:/ymir work/ui/public/xsmall_button_01.sub",
					"over_image" : "d:/ymir work/ui/public/xsmall_button_02.sub",
					"down_image" : "d:/ymir work/ui/public/xsmall_button_03.sub",

					"children" :
					(
						{
							"name" : "Inventory_Tab_03_Print",
							"type" : "text",

							"x" : 0,
							"y" : 0,

							"all_align" : "center",

							"text" : "III",
						},
					),
				},

				{
					"name" : "Inventory_Tab_04",
					"type" : "radio_button",

					"x" : 10 + 39 + 39 + 39,
					"y" : 33 + 191,

					"default_image" : "d:/ymir work/ui/public/xsmall_button_01.sub",
					"over_image" : "d:/ymir work/ui/public/xsmall_button_02.sub",
					"down_image" : "d:/ymir work/ui/public/xsmall_button_03.sub",

					"children" :
					(
						{
							"name" : "Inventory_Tab_04_Print",
							"type" : "text",

							"x" : 0,
							"y" : 0,

							"all_align" : "center",

							"text" : "IV",
						},
					),
				},

				{
					"name" : "ItemSlot",
					"type" : "grid_table",

					"x" : 8,
					"y" : 246,

					"start_index" : 0,
					"x_count" : 5,
					"y_count" : 9,
					"x_step" : 32,
					"y_step" : 32,

					"image" : "d:/ymir work/ui/public/Slot_Base.sub"
				},
			),
		},
		{
			"name" : "Equipment_Tab_01",
			"type" : "radio_button",

			"x" : 5,
			"y" : 33,

			"default_image" : "d:/ymir work/ui/game/inventory/inv_cat_button.tga",
			"over_image" : "d:/ymir work/ui/game/inventory/inv_cat_button.tga",
			"down_image" : "d:/ymir work/ui/game/inventory/inv_cat_button.tga",
		},
		{
			"name" : "Equipment_Tab_02",
			"type" : "radio_button",

			"x" : 5,
			"y" : 33+22,

			"default_image" : "d:/ymir work/ui/game/inventory/inv_cat_button.tga",
			"over_image" : "d:/ymir work/ui/game/inventory/inv_cat_button.tga",
			"down_image" : "d:/ymir work/ui/game/inventory/inv_cat_button.tga",
		},
	),
}