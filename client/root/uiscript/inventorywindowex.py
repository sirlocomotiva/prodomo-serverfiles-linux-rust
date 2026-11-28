import uiScriptLocale
import item
import player
import app

EQUIPMENT_START_INDEX = player.EQUIPMENT_SLOT_START
COSTUME_START_INDEX = item.COSTUME_SLOT_START
GET_PATH_FROM_UPDATE = "d:/ymir work/ui/inventory_update/"
NEW_EQUIPMENT_BAR = 23

window = {
	"name" : "InventoryWindow",

	## 600 - (width + ���������� ���� ���� 24 px)
	"x" : SCREEN_WIDTH - 176,
	"y" : SCREEN_HEIGHT - 37 - 575 - 21,

	"style" : ("movable", "float", "animate",),

	"width" : 176,
	"height" : 575 + 10,

	"children" :
	(

		## Inventory, Equipment Slots
		{
			"name" : "board",
			"type" : "board",
			"style" : ("attach",),

			"x" : 0,
			"y" : 0,

			"width" : 176,
			"height" : 570 + 30 + NEW_EQUIPMENT_BAR,

			"children" :
			(
            
			## Separate
				# {
					# "name" : "SeparateBaseImage",
					# "type" : "image",
					# "style" : ("attach", "animate",),

					# "x" : 8,
					# "y" : 7,

					# "image" : "d:/ymir work/ui/pattern/titlebar_inv_refresh_baseframe.tga",

					# "children" :
					# (
						# Separate Button (38x24)
						# {
							# "name" : "SortInventoryButton",
							# "type" : "button",

							# "x" : 8,
							# "y" : 7,

							# "tooltip_text" : uiScriptLocale.INVENTORY_ITEM_SORT_TOOLTIP,
							# "tooltip_x" : 0,
							# "tooltip_y" : -23,

							# "default_image": "d:/ymir work/ui/game/sort_inventory/default.sub",
							# "over_image": "d:/ymir work/ui/game/sort_inventory/over.sub",
							# "down_image": "d:/ymir work/ui/game/sort_inventory/down.sub"
						# },
					# ),
				# },
                
				#{
					#"name": "SortInventoryButton",
					#"type": "button",
					
					#"x": 8,
					#"y": 7,
					
					#"default_image": "d:/ymir work/ui/game/sort_inventory/default.sub",
					#"over_image": "d:/ymir work/ui/game/sort_inventory/over.sub",
					#"down_image": "d:/ymir work/ui/game/sort_inventory/down.sub"
				#},
				## Title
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
						{ "name":"TitleName", "type":"text", "x":0, "y":3, "text":uiScriptLocale.INVENTORY_TITLE, "text_horizontal_align":"center", "horizontal_align":"center" },
					),
				},

				## Equipment Slot
				{
					"name" : "Equipment_Base",
					"type" : "image",

					"x" : 10,
                    "y" : 32 + NEW_EQUIPMENT_BAR,

					"image" : "d:/ymir work/ui/inventory_buttons/eq_primary_page.tga",

					"children" :
					(
						{
							"name" : "EquipmentSlot",
							"type" : "slot",

							"x" : 3,
							"y" : 8,

							"width" : 150,
							"height" : 182,

							"slot" : (
										{"index":EQUIPMENT_START_INDEX+0, "x":39, "y":30, "width":32, "height":64},
										{"index":EQUIPMENT_START_INDEX+1, "x":39, "y":-3, "width":32, "height":32},
										{"index":EQUIPMENT_START_INDEX+2, "x":39, "y":140, "width":32, "height":32},
										{"index":EQUIPMENT_START_INDEX+3, "x":75, "y":60, "width":32, "height":32},
										{"index":EQUIPMENT_START_INDEX+4, "x":3, "y":2, "width":32, "height":96},
										{"index":EQUIPMENT_START_INDEX+5, "x":114, "y":60, "width":32, "height":32},
										{"index":EQUIPMENT_START_INDEX+6, "x":114, "y":30, "width":32, "height":32},
										{"index":EQUIPMENT_START_INDEX+7, "x":2, "y":140, "width":32, "height":32},
										{"index":EQUIPMENT_START_INDEX+8, "x":75, "y":140, "width":32, "height":32},
										{"index":EQUIPMENT_START_INDEX+9, "x":114, "y":1, "width":32, "height":32},
										{"index":EQUIPMENT_START_INDEX+10, "x":75, "y":30, "width":32, "height":32},
										{"index":item.EQUIPMENT_BELT, "x":36, "y":100, "width":32, "height":32},
										{"index":item.EQUIPMENT_GLOVE, "x":75, "y":106, "width":32, "height":32},
									),
						},

								{
									"name" : "NewOfflineShopButton",
									"type" : "button",

									"x" : 117,
									"y" : 6+100,

									"default_image" : GET_PATH_FROM_UPDATE + "private_button_01.tga",
									"over_image" : GET_PATH_FROM_UPDATE + "private_button_02.tga",
									"down_image" : GET_PATH_FROM_UPDATE + "private_button_03.tga",
								},                 
												
								##new button box
								{
									"name" : "newButtonsBox",
									"type" : "image",

									"x" : 115,
									"y" : 142,
									
									"image" : "d:/ymir work/ui/inventorywnd_buttons.png",
									
									"children" :
									(
										##Dragon Soul Button
										{
											"name" : "DSSButton",
											"type" : "button",

											"x" : 2,
											"y" : 2,

											"default_image" : GET_PATH_FROM_UPDATE + "alch_1.png",
											"over_image" : GET_PATH_FROM_UPDATE + "alch_2.png",
											"down_image" : GET_PATH_FROM_UPDATE + "alch_3.png",
										},
                                        
										##Mall Button
										{
											"name" : "MallButton",
											"type" : "button",

											"x" : 3 + 15,
											"y" : 2,

											"default_image" : GET_PATH_FROM_UPDATE + "mall_1.png",
											"over_image" : GET_PATH_FROM_UPDATE + "mall_2.png",
											"down_image" : GET_PATH_FROM_UPDATE + "mall_3.png",
										},
										##Offline Shop
										{
											"name" : "LockButton",
											"type" : "button",

											"x" : 2,
											"y" : 2+16,

											"default_image" : "d:/ymir work/ui/public/lock_system/btn_01.png",
											"over_image" : "d:/ymir work/ui/public/lock_system/btn_02.png",
											"down_image" : "d:/ymir work/ui/public/lock_system/btn_03.png",
										},
									)
								},
					),
				},
                
              ## Costume Equipment Slot
                {
                    "name" : "Costume_Base",
                    "type" : "expanded_image",

                    "x" : 10,
                    "y" : 32 + NEW_EQUIPMENT_BAR,

                    "image" : "d:/ymir work/ui/inventory_buttons/eq_cosmetics_page_v2.jpg",
                    "children" :
                    (
                        {
                            "name" : "CostumeSlot",
                            "type" : "slot",
                            "x" : 3,
                            "y" : 3,
                            "width" : 150,
                            "height" : 182,
                            "slot" : (
													 {"index":item.COSTUME_SLOT_BODY, "x":55, "y":74, "width":32, "height":64}, # Body
													 {"index":item.COSTUME_SLOT_HAIR, "x":56, "y":28, "width":32, "height":32}, # Hair
													 {"index":item.COSTUME_SLOT_SASH, "x":106, "y":7 , "width":32, "height":32}, #Sash
													  {"index":item.COSTUME_SASH_SKIN, "x":106, "y":55, "width":32, "height":32}, #Sash
													 # {"index":item.COSTUME_SLOT_AURA, "x":106, "y":55, "width":32, "height":32}, #Aura
													 {"index":item.COSTUME_SLOT_MOUNT, "x":106, "y":95, "width":32, "height":32}, # Mount
													 {"index":item.COSTUME_SLOT_WEAPON, "x":8, "y":10, "width":32, "height":96}, # Weapon
													 {"index":item.COSTUME_SLOT_PET, "x":106, "y":136, "width":32, "height":32}, # Pet
													 {"index":item.EQUIPMENT_RING1, "x":55, "y":145, "width":32, "height":32}, # Ring 1
													 {"index":item.EQUIPMENT_RING2, "x":10, "y":120, "width":32, "height":32}, # Ring 2
                                    ),
                        },

						## ENABLE_HIDE_COSTUME_SYSTEM
						{
							"name" : "BodyToolTipButton",
							"type" : "toggle_button",

							"x" : 54,
							"y" : 70,
							"tooltip_text" : uiScriptLocale.HIDE_COSTUME,

							"default_image" : "d:/ymir work/ui/pattern/visible_mark_01.tga",
							"over_image" : "d:/ymir work/ui/pattern/visible_mark_02.tga",
							"down_image" : "d:/ymir work/ui/pattern/visible_mark_03.tga",
						},
						{
							"name" : "HairToolTipButton",
							"type" : "toggle_button",

							"x" : 54,
							"y" : 20,
							"tooltip_text" : uiScriptLocale.HIDE_COSTUME,

							"default_image" : "d:/ymir work/ui/pattern/visible_mark_01.tga",
							"over_image" : "d:/ymir work/ui/pattern/visible_mark_02.tga",
							"down_image" : "d:/ymir work/ui/pattern/visible_mark_03.tga",
						},
						{
							"name" : "SashToolTipButton",
							"type" : "toggle_button",

							"x" : 131,
							"y" : 0,

							"default_image" : "d:/ymir work/ui/pattern/visible_mark_01.tga",
							"over_image" : "d:/ymir work/ui/pattern/visible_mark_02.tga",
							"down_image" : "d:/ymir work/ui/pattern/visible_mark_03.tga",
						},
						{
							"name" : "AuraToolTipButton",
							"type" : "toggle_button",

							"x" : 130,
							"y" : 80,
							"tooltip_text" : uiScriptLocale.HIDE_COSTUME,

							"default_image" : "d:/ymir work/ui/pattern/visible_mark_01.tga",
							"over_image" : "d:/ymir work/ui/pattern/visible_mark_02.tga",
							"down_image" : "d:/ymir work/ui/pattern/visible_mark_03.tga",
						},
						{
							"name" : "WeaponToolTipButton",
							"type" : "toggle_button",

							"x" : 5,
							"y" : 3,

							"default_image" : "d:/ymir work/ui/pattern/visible_mark_01.tga",
							"over_image" : "d:/ymir work/ui/pattern/visible_mark_02.tga",
							"down_image" : "d:/ymir work/ui/pattern/visible_mark_03.tga",
						},
						## END_OF_ENABLE_HIDE_COSTUME_SYSTEM


                    ),
                },
                ## Talisman Equipment Slot
                {
                    "name" : "Talisman_Base",
                    "type" : "expanded_image",


                    "x" : 10,
                    "y" : 32 + NEW_EQUIPMENT_BAR,

                    "image" : "d:/ymir work/ui/inventory_buttons/eq_pendant_page.jpg",
                    "children" :
                    (
                        {
                            "name" : "TalismanSlot",
                            "type" : "slot",
                            "x" : 3,
                            "y" : 3,
                            "width" : 150,
                            "height" : 182,
                            "slot" : (
										 {"index":item.EQUIPMENT_FIRE,	 "x" : 59, "y": 9, "width" : 32, "height" : 32 },
										 {"index":item.EQUIPMENT_ICE,	  "x" : 110, "y": 45, "width" : 32, "height" : 32 },
										 {"index":item.EQUIPMENT_EARTH,	"x" : 110, "y": 106, "width" : 32, "height" : 32 },
										 {"index":item.EQUIPMENT_DARK,	 "x" : 59, "y": 143, "width" : 32, "height" : 32 },
										 {"index":item.EQUIPMENT_WIND,	 "x" : 9, "y": 106, "width" : 32, "height" : 32 },
										 {"index":item.EQUIPMENT_ELEC,	 "x" : 9, "y": 45, "width" : 32, "height" : 32 },
                                    ),
                        },
                    ),
                },
                {
                    "name" : "Equipment_Tab_01",
                    "type" : "radio_button",

                    "x" : 10,
                    "y" : 33 -1 + NEW_EQUIPMENT_BAR,

                    "default_image" : "d:/ymir work/ui/game/windows/tab_button_small_01.sub",
                    "over_image" : "d:/ymir work/ui/game/windows/tab_button_small_02.sub",
                    "down_image" : "d:/ymir work/ui/game/windows/tab_button_small_03.sub",

					"tooltip_text" : "I",
					"tooltip_x" : 0,
					"tooltip_y" : -40,

                    "children" :
                    (
                        {
                            "name" : "Equipment_Tab_01_Print",
                            "type" : "text",

                            "x" : 1,
                            "y" : -1,

                            "all_align" : "center",

                            #"text" : "I",
                        },
                    ),
                },
                {
                    "name" : "Equipment_Tab_02",
                    "type" : "radio_button",

                    "x" : 10 + 22,
                    "y" : 10 - 1 + NEW_EQUIPMENT_BAR,

                    "default_image" : "d:/ymir work/ui/game/windows/tab_button_small_01.sub",
                    "over_image" : "d:/ymir work/ui/game/windows/tab_button_small_02.sub",
                    "down_image" : "d:/ymir work/ui/game/windows/tab_button_small_03.sub",

					"tooltip_text" : "II",
					"tooltip_x" : 0,
					"tooltip_y" : -40,

                    "children" :
                    (
                        {
                            "name" : "Equipment_Tab_02_Print",
                            "type" : "text",

                            "x" : 1,
                            "y" : -1,

                            "all_align" : "center",

                            #"text" : "II",
                        },
                    ),
                },


				{
					"name": "window_tabs_1",
					"type": "image",
					"x": 10,
					"y": 30,
					"image" : "locale/common/ui/button_inventory/inventory_tabs_1.png"
				},
				{
					"name": "window_tabs_2",
					"type": "image",
					"x": 10,
					"y": 30,
					"image" : "locale/common/ui/button_inventory/inventory_tabs_2.png"
				},
				{
					"name": "window_tabs_3",
					"type": "image",
					"x": 10,
					"y": 30,
					"image" : "locale/common/ui/button_inventory/inventory_tabs_3.png"
				},
                {
                    "name" : "Costume_Tab_01",
                    "type" : "button",

                    "x" : 12,
					"y" : 33,
					"width": 50,
					"height": 20,
                    "tooltip_text" : "Echipament",
                },
				{
                    "name" : "Costume_Tab_02",
                    "type" : "button",

                    "x" : 12 + 50,
					"y" : 33,
					"width": 50,
					"height": 20,
                    "tooltip_text" : "Costume",
                },
				{
                    "name" : "Costume_Tab_03",
                    "type" : "button",

                    "x" : 12 + 50 * 2,
					"y" : 33,
					"width": 50,
					"height": 20,
                    "tooltip_text" : "Talismane",
                },
				{
					"name" : "Inventory_Tab_01",
					"type" : "radio_button",

					"x" : 10,
					"y" : 225 + 18,

					"default_image" : "locale/common/ui/binventar/butoninventar_1.tga",
					"over_image" : "locale/common/ui/binventar/butoninventar_2.tga",
					"down_image" : "locale/common/ui/binventar/butoninventar_3.tga",
					"tooltip_text" : "I",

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

					#"x" : 10 + 78,
					"x" : 10 + 39,
					"y" : 225 + 18,

					"default_image" : "locale/common/ui/binventar/butoninventar_1.tga",
					"over_image" : "locale/common/ui/binventar/butoninventar_2.tga",
					"down_image" : "locale/common/ui/binventar/butoninventar_3.tga",
					"tooltip_text" : "II",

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
					"y" : 225 + 18,

					"default_image" : "locale/common/ui/binventar/butoninventar_1.tga",
					"over_image" : "locale/common/ui/binventar/butoninventar_2.tga",
					"down_image" : "locale/common/ui/binventar/butoninventar_3.tga",
					"tooltip_text" : "III",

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
					"y" : 225 + 18,

					"default_image" : "locale/common/ui/binventar/butoninventar_1.tga",
					"over_image" : "locale/common/ui/binventar/butoninventar_2.tga",
					"down_image" : "locale/common/ui/binventar/butoninventar_3.tga",
					"tooltip_text" : "IV",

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

				## Item Slot
				{
					"name" : "ItemSlot",
					"type" : "grid_table",

					"x" : 8,
					"y" : 250 + 16,

					"start_index" : 0,
					"x_count" : 5,
					"y_count" : 9,
					"x_step" : 32,
					"y_step" : 32,

					"image" : "d:/ymir work/ui/public/Slot_Base.sub"
				},

				## Print
				{
					"name":"Money_Slot",
					"type":"button",

					"x":8,
					"y":28,

					"horizontal_align":"center",
					"vertical_align":"bottom",

					"default_image" : "d:/ymir work/ui/public/parameter_slot_05.sub",
					"over_image" : "d:/ymir work/ui/public/parameter_slot_05.sub",
					"down_image" : "d:/ymir work/ui/public/parameter_slot_05.sub",

					"children" :
					(
						{
							"name":"Money_Icon",
							"type":"image",

							"x":-18,
							"y":2,

							"image":"d:/ymir work/ui/game/windows/money_icon.sub",
						},

						{
							"name" : "Money",
							"type" : "text",

							"x" : 3,
							"y" : 3,

							"horizontal_align" : "right",
							"text_horizontal_align" : "right",

							"text" : "123456789",
						},
					),
				},
			),
		},
	),
}


if app.ENABLE_INVENTORY_PROTECTED_SYSTEM:	
	window['children'] += (
		{'name': 'LockBoardEquipment', 'type': 'image', 'x': 10, 'y': 50, 'image': 'd:/ymir work/ui/public/lock_system/equipment_lock.png'},
		{'name': 'LockBoardSlots', 'type': 'thinboard_new', 'x': 8, 'y': 244, 'width': 160, 'height': 313,
			'children': [
				{'name': 'LockBoardLabel', 'type': 'image', 'x': 3, 'y': 3, 'image': 'd:/ymir work/ui/public/lock_system/label.png',
					'children': [
						{'name': 'LockBoardLabelTitle', 'type': 'text', 'x': 77, 'y': 3, 'text': uiScriptLocale.INVENTORY_LOCK_TITLE_ACTIVE, 'text_horizontal_align': 'center', 'color': 0xFF78b9ad},
					],
				},
				
				{'name': 'UnlockBoard', 'type': 'image', 'x': 4, 'y': 100, 'image': 'd:/ymir work/ui/public/lock_system/unloack_board.png',
					'children': [
						{'name': 'UnlockBoardTitle', 'type': 'text', 'x': 77, 'y': 6, 'text': uiScriptLocale.INVENTORY_LOCK_TITLE_DEZACTIVATE, 'text_horizontal_align': 'center', 'color': 0xFF78b9ad},
						{'name': 'UnlockBoardValueInputEmpty', 'type': 'text', 'x': 52, 'y': 29, 'text': uiScriptLocale.INVENTORY_LOCK_INPUT_PASSWORD_DEFAULT_VALUE, 'color': 0xFF474847},
						{'name': 'UnlockBoardValueInput', 'type': 'editline', 'x': 8, 'y': 30, 'width': 180, 'height': 18, 'input_limit': 6},
						{"name": "UnlockButton", "type": "button",  "x": 131, "y": 27, "default_image": "d:/ymir work/ui/public/lock_system/btn_unlock_01.png", "over_image": "d:/ymir work/ui/public/lock_system/btn_unlock_02.png", "down_image": "d:/ymir work/ui/public/lock_system/btn_unlock_03.png"},
					],
				},
			],
		},
	)
