import uiScriptLocale

TITLE_BAR_Y = -70
BACKGROUND_Y = 80

EMPIRE_PATH = "d:/ymir work/ui/empire_select/"
window = {
	"name" : "SelectCharacterWindow",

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
			
			"image" : EMPIRE_PATH+"background.jpg",
		},

		{
			"name" : "ExitButton",
			"type" : "button",
			"x" : 0,
			"y" : 280,
			"default_image" : EMPIRE_PATH+"exit_button01.tga",
			"over_image" :  EMPIRE_PATH+"exit_button02.tga",
			"down_image" : EMPIRE_PATH+"exit_button01.tga",
			
			"horizontal_align" : "center",
			"vertical_align" : "center",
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
		{
			"name" : "JinnoBackground",
			"type" : "image",
			"x" : -200,
			"y" : BACKGROUND_Y,
			
			"image" : EMPIRE_PATH+"background.tga",
			
			"vertical_align": "center",
			"horizontal_align" : "center",
			"children":
			(
				{
					"name" : "FlagImage",
					"type" : "image",
					"x" : 0,
					"y" : 30,
					"image" : EMPIRE_PATH+"jinno_flag.tga",
					"horizontal_align" : "center",
				},
				
				{
					"name" : "JinnoDescription",
					"type" : "text",
					"x" : 6,
					"y": 135,
					"text" : "",
					"color" : 0xff664342,
				},
				
				{
					"name" : "SelectJinno",
					"type" : "button",
					"x" : 0,
					"y" : 240,
					
					"default_image" : EMPIRE_PATH+"select_button01.tga",
					"over_image" :  EMPIRE_PATH+"select_button02.tga",
					"down_image" : EMPIRE_PATH+"select_button01.tga",
					
					"text" : uiScriptLocale.EMPIRE_SELECT,
					"outline" : 1,
					"horizontal_align" : "center",
				},
			),
		},
		
		{
			"name" : "JinnoTitleBar",
			"type" : "image", 
			"x" : -200,
			"y" : TITLE_BAR_Y,
			
			"image" : EMPIRE_PATH+"label.tga",
			
			"vertical_align" : "center",
			"horizontal_align" : "center",
			"children":
			(
				{
					"name" : "JinnoText",
					"type" : "text",
					"x" : 0,
					"y" : 38,
					"text" : "",
					"color" : 0xff2a15e8,
					"horizontal_align" : "center",
					"text_horizontal_align" : "center",
				},
			),
		},
		
		{
			"name" : "ShinnsoBackground",
			"type" : "image",
			"x" : 200,
			"y" : BACKGROUND_Y,
			
			"image" : EMPIRE_PATH+"background.tga",
			
			"vertical_align": "center",
			"horizontal_align" : "center",
			"children":
			(
				{
					"name" : "FlagImage",
					"type" : "image",
					"x" : 0,
					"y" : 30,
					"image" : EMPIRE_PATH+"shinsoo_flag.tga",
					"horizontal_align" : "center",
				},
				
				{
					"name" : "ShinnsooDescription",
					"type" : "text",
					"x" : 6,
					"y": 135,
					"text" : "",
					"color" : 0xff664342,
				},
				
				{
					"name" : "SelectShinnso",
					"type" : "button",
					"x" : 0,
					"y" : 240,
					
					"default_image" : EMPIRE_PATH+"select_button01.tga",
					"over_image" :  EMPIRE_PATH+"select_button02.tga",
					"down_image" : EMPIRE_PATH+"select_button01.tga",
					
					"text" : uiScriptLocale.EMPIRE_SELECT,
					"outline" : 1,
					"horizontal_align" : "center",
				},
			),
		},
		
		{
			"name" : "ShinnsoTitleBar",
			"type" : "image", 
			"x" : 200,
			"y" : TITLE_BAR_Y,
			
			"image" : EMPIRE_PATH+"label.tga",
			
			"vertical_align" : "center",
			"horizontal_align" : "center",
			"children":
			(
				{
					"name" : "ShinsooText",
					"type" : "text",
					"x" : 0,
					"y" : 38,
					"text" : "",
					"color" : 0xffe30e0e,
					"horizontal_align" : "center",
					"text_horizontal_align" : "center",
				},
			),
		},
	),
}
