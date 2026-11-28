import uiScriptLocale

GRAPHIC_PATH = "d:/ymir work/ui/character_create/"

window = {
	"name" : "CreateCharacterWindow",

	"x" : 0,
	"y" : 0,

	"width" : SCREEN_WIDTH,
	"height" : SCREEN_HEIGHT,

	"children" :
	(
		## Background
		{
			"name" : "Background", 
			"type" : "expanded_image", 
			"x" : 0, 
			"y" : 0,
			
			"x_scale" : float(SCREEN_WIDTH) / 1920.0, 
			"y_scale" : float(SCREEN_HEIGHT) / 1080.0,
			
			"image" : GRAPHIC_PATH+"background.jpg",

		},

		{
			"name" : "Rakieta",
			"type" : "expanded_image",
			"x" : 0,
			"y" : 300*(float(SCREEN_HEIGHT) / 1080.0),
			"x_scale" : float(SCREEN_WIDTH) / 1920.0, 
			"y_scale" : float(SCREEN_HEIGHT) / 1080.0,
			
			"image" : GRAPHIC_PATH+"under_character.tga",
			"vertical_align" : "bottom",
			"horizontal_align" : "center",
		},
		
		{
			"name" : "ParentWindow",
			"type" : "window",
			"x" : 0,
			"y" : 0,
			"width" : SCREEN_WIDTH,
			"height" : SCREEN_HEIGHT,
		},
		
		## Left Panel
		{
			"name" : "LeftPanel",
			"type" : "window",
			"x" : -500*(float(SCREEN_WIDTH) / 1920.0),
			"y" : 80,
			"width": 340,
			"height": 360,
			"horizontal_align" : "center",
			"vertical_align" : "center",
			"children":
			(
				{
					"name" : "ClassLabel",
					"type" : "image",
					"x": 0,
					"y": 0,
					"image" : GRAPHIC_PATH+"label.tga",
					"children":
					(
						{
							"name" : "ClassText",
							"type" : "text",
							"x" : 90,
							"y" : 38,
							"text" : uiScriptLocale.CHARACTER_CREATE_SELECT_CLASS,
						},
					),
				},
				
				{
					"name" : "WarriorButton",
					"type" : "radio_button",

					"x" : 10,
					"y" : 80,

					"default_image" : GRAPHIC_PATH + "btn_warrior01.tga",
					"over_image"	: GRAPHIC_PATH + "btn_warrior02.tga",
					"down_image"	: GRAPHIC_PATH + "btn_warrior03.tga",
				},
				
				{
					"name" : "NinjaButton",
					"type" : "radio_button",

					"x" : 75*1+10,
					"y" : 80,

					"default_image" : GRAPHIC_PATH + "btn_ninja01.tga",
					"over_image"	: GRAPHIC_PATH + "btn_ninja02.tga",
					"down_image"	: GRAPHIC_PATH + "btn_ninja03.tga",
				},
				
				{
					"name" : "SuraButton",
					"type" : "radio_button",

					"x" : 75*2+10,
					"y" : 80,

					"default_image" : GRAPHIC_PATH + "btn_sura01.tga",
					"over_image"	: GRAPHIC_PATH + "btn_sura02.tga",
					"down_image"	: GRAPHIC_PATH + "btn_sura03.tga",
				},
				
				{
					"name" : "ShamanButton",
					"type" : "radio_button",

					"x" : 75*3+10,
					"y" : 80,

					"default_image" : GRAPHIC_PATH + "btn_shaman01.tga",
					"over_image"	: GRAPHIC_PATH + "btn_shaman02.tga",
					"down_image"	: GRAPHIC_PATH + "btn_shaman03.tga",
				},
				
				{
					"name" : "ClassLabel",
					"type" : "image",
					"x": 0,
					"y": 160,
					"image" : GRAPHIC_PATH+"label.tga",
					"children":
					(
						{
							"name" : "ClassText",
							"type" : "text",
							"x" : 90,
							"y" : 38,
							"text" : uiScriptLocale.CHARACTER_CREATE_SELECT_NAME,
						},
					),
				},
				
				{
					"name" : "character_name_slot",
					"type" : "image",

					"x" : 0,
					"y" : 242,

					"image" : GRAPHIC_PATH+"user_label.tga",
					"horizontal_align" : "center",
					"children" :
					(
						{
							"name" : "character_name_value",
							"type" : "editline",

							"x" : 4,
							"y" : 6,

							"input_limit" : 12,

							"width" : 90,
							"height" : 20,
						},
					),
				},
				
				{
					"name" : "create_button",
					"type" : "button",

					"x" : 0,
					"y" : 280,

					"text" : uiScriptLocale.CREATE_CREATE,
					"outline" : 1,
					"default_image" : GRAPHIC_PATH + "select_button01.tga",
					"over_image" : GRAPHIC_PATH + "select_button02.tga",
					"down_image" : GRAPHIC_PATH + "select_button01.tga",
					
					"horizontal_align" : "center",
				},
				
				{
					"name" : "cancel_button",
					"type" : "button",
					"x" : 0,
					"y" : 315,
					"default_image" : GRAPHIC_PATH+"exit_button01.tga",
					"over_image" :  GRAPHIC_PATH+"exit_button02.tga",
					"down_image" : GRAPHIC_PATH+"exit_button01.tga",
					
					"horizontal_align" : "center",
					"children":
					(
						{
							"name" : "ExitText",
							"type" : "text",
							"x" : 26,
							"y" : 3,
							"text" : uiScriptLocale.EMPIRE_EXIT,
							"color": 0xff8a5150,
						},
					),
				},
			),
		},
		
		## Right Panel
		{
			"name": "RigthPanel",
			"type" : "window",
			"x" : 550*(float(SCREEN_WIDTH) / 1920.0),
			"y" : 0,
			"width" : 350,
			"height" : 200,
			"horizontal_align" : "center",
			"vertical_align" : "center",
			"children":
			(
				{
					"name" : "CustomizeLabel",
					"type" : "image",
					"x" : 0,
					"y" : 0,
					"image" : GRAPHIC_PATH+"label.tga",
					"children" :
					(
						{
							"name" : "CustomizeText",
							"type" : "text",
							"x" : 90,
							"y" : 38,
							"text" : uiScriptLocale.CHARACTER_CREATE_CUSTOMIZE,
						},
					),
				},
				{
					"name" : "gender_button_01",
					"type" : "radio_button",

					"x" : 10,
					"y" : 80,

					"default_image" : GRAPHIC_PATH + "btn_male01.tga",
					"over_image"	: GRAPHIC_PATH + "btn_male02.tga",
					"down_image"	: GRAPHIC_PATH + "btn_male03.tga",
				},
				
				{
					"name" : "gender_button_02",
					"type" : "radio_button",

					"x" : 75*1+10,
					"y" : 80,

					"default_image" : GRAPHIC_PATH + "btn_female01.tga",
					"over_image"	: GRAPHIC_PATH + "btn_female02.tga",
					"down_image"	: GRAPHIC_PATH + "btn_female03.tga",
				},
				
				{
					"name" : "shape_button_01",
					"type" : "radio_button",

					"x" : 75*2+10,
					"y" : 80,

					"text" : "I",

					"default_image" : GRAPHIC_PATH + "btn_apperance01.tga",
					"over_image" : GRAPHIC_PATH + "btn_apperance02.tga",
					"down_image" : GRAPHIC_PATH + "btn_apperance03.tga",
				},
				
				{
					"name" : "shape_button_02",
					"type" : "radio_button",

					"x" : 75*3+10,
					"y" : 80,

					"text" : "II",

					"default_image" : GRAPHIC_PATH + "btn_apperance01.tga",
					"over_image" : GRAPHIC_PATH + "btn_apperance02.tga",
					"down_image" : GRAPHIC_PATH + "btn_apperance03.tga",
				},
			),
		},
	),
}
