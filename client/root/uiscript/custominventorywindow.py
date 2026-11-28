import localeInfo
import item
import app

WINDOW_WIDTH = 186
WINDOW_HEIGHT = 430

SELECT_CATEGORY_X = 14
SELECT_CATEGORY_Y = 325

window = {
	"name" : "ExpandedInventoryWindow",

	"x" : SCREEN_WIDTH - 176 - 188,
	"y" : SCREEN_HEIGHT - 605,

	"style" : ("movable", "float",),

	"width" : WINDOW_WIDTH,
	"height" : WINDOW_HEIGHT,
	
	"window_effect" : True,

	"children" :
	(
		## Inventory Slots
		{
			"name" : "board",
			"type" : "board",
			"style" : ("attach",),

			"x" : 0,
			"y" : 0,

			"width" : WINDOW_WIDTH,
			"height" : WINDOW_HEIGHT,

			"children" :
			(
				## Title
				{
					"name" : "TitleBar",
					"type" : "titlebar",
					"style" : ("attach",),

					"x" : 37,
					"y" : 7,

					"width" : 143,
					"color" : "yellow",

					"children" :
					(
						{ 
							"name":"TitleName", 
							"type":"text", 
							
							"x": (WINDOW_WIDTH - 15 - 40 - 2) / 2, 
							"y":3, 
							
							"text": "Rucsac", 
							"text_horizontal_align":"center" 
						},
					),
				},
				{
					"name":"SetItemsStorage",
					"type":"button",
					"x":7,
					"y":7,
					#"tooltip_text" : localeInfo.UISCRIPT_CUSTOM_SORT,
					"horizontal_align":"left",
					"default_image" : "d:/ymir work/ui/public/button_refresh_02.sub",
					"over_image" : "d:/ymir work/ui/public/button_refresh_01.sub",
					"down_image" : "d:/ymir work/ui/public/button_refresh_03.sub",
				},
				{
					"name" : "Inventory_Page_01",
					"type" : "radio_button",
				
					"x" : SELECT_CATEGORY_X,
					"y" : SELECT_CATEGORY_Y,
				
					"default_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_01.sub",
					"over_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_02.sub",
					"down_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_03.sub",
				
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
					"name" : "Inventory_Page_02",
					"type" : "radio_button",
				
					"x" : SELECT_CATEGORY_X + 39,
					"y" : SELECT_CATEGORY_Y,
				
					"default_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_01.sub",
					"over_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_02.sub",
					"down_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_03.sub",
				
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
					"name" : "Inventory_Page_03",
					"type" : "radio_button",
				
					"x" : SELECT_CATEGORY_X + 39 + 39,
					"y" : SELECT_CATEGORY_Y,
				
					"default_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_01.sub",
					"over_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_02.sub",
					"down_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_03.sub",
				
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
					"name" : "Inventory_Page_04",
					"type" : "radio_button",
				
					"x" : SELECT_CATEGORY_X + 39 + 39 + 39,
					"y" : SELECT_CATEGORY_Y,
				
					"default_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_01.sub",
					"over_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_02.sub",
					"down_image" : "d:/ymir work/ui/game/windows/tab_button_large_half_03.sub",
				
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
		
					"x" : 12,
					"y" : 32,
		
					"start_index" : 0,
					"x_count" : 5,
					"y_count" : 9,
					"x_step" : 32,
					"y_step" : 32,
		
					"image" : "d:/ymir work/ui/public/Slot_Base.sub"
				},
				
				#{
				#	"name" : "LockItemGridSlots_0",
				#	"type" : "grid_table",
				#
				#	"x" : 12,
				#	"y" : 32,
				#
				#	"start_index" : 2,
				#	"x_count" : 5,
				#	"y_count" : 9,
				#	"x_step" : 32,
				#	"y_step" : 32,
				#
				#	"image" : "d:/ymir work/ui/game/costume_inventory/Locked/slot_locked_v2.tga"
				#},
				#{
				#	"name" : "LockItemGridSlots_1",
				#	"type" : "grid_table",
				#
				#	"x" : 12,
				#	"y" : 32,
				#
				#	"start_index" : 0,
				#	"x_count" : 5,
				#	"y_count" : 9,
				#	"x_step" : 32,
				#	"y_step" : 32,
				#
				#	"image" : "d:/ymir work/ui/game/costume_inventory/Locked/slot_locked_v2.tga"
				#},	
				#{
				#	"name" : "LockItemGridSlots_2",
				#	"type" : "grid_table",
				#
				#	"x" : 12,
				#	"y" : 32,
				#
				#	"start_index" : 0,
				#	"x_count" : 5,
				#	"y_count" : 9,
				#	"x_step" : 32,
				#	"y_step" : 32,
				#
				#	"image" : "d:/ymir work/ui/game/costume_inventory/Locked/slot_locked_v2.tga"
				#},
				#{
				#	"name" : "LockItemGridSlots_3",
				#	"type" : "grid_table",
				#
				#	"x" : 12,
				#	"y" : 32,
				#
				#	"start_index" : 0,
				#	"x_count" : 5,
				#	"y_count" : 9,
				#	"x_step" : 32,
				#	"y_step" : 32,
				#
				#	"image" : "d:/ymir work/ui/game/costume_inventory/Locked/slot_locked_v2.tga"
				#},	
				#{
				#	"name" : "LockItemGridSlots_4",
				#	"type" : "grid_table",
				#
				#	"x" : 12,
				#	"y" : 32,
				#
				#	"start_index" : 0,
				#	"x_count" : 5,
				#	"y_count" : 9,
				#	"x_step" : 32,
				#	"y_step" : 32,
				#
				#	"image" : "d:/ymir work/ui/game/costume_inventory/Locked/slot_locked_v2.tga"
				#},	
				#{
				#	"name" : "LockItemGridSlots_5",
				#	"type" : "grid_table",
				#
				#	"x" : 12,
				#	"y" : 32,
				#
				#	"start_index" : 0,
				#	"x_count" : 5,
				#	"y_count" : 9,
				#	"x_step" : 32,
				#	"y_step" : 32,
				#
				#	"image" : "d:/ymir work/ui/game/costume_inventory/Locked/slot_locked_v2.tga"
				#},				
			),
		},
	),
}