import uiScriptLocale

LOGIN_PATH_PRODOMO = "d:/ymir work/ui/login/"
window = {
	"name" : "LoginWindow",
	"sytle" : ("movable",),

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
			
			"image" : LOGIN_PATH_PRODOMO+"background.jpg",

		},

		## Login Panel
		{
			"name" : "LoginPanel",
			"type" : "image",
			"x" : 0,
			"y" : 100,
			"image" : LOGIN_PATH_PRODOMO+"login_background.tga",
			
			"vertical_align" : "center",
			"horizontal_align" : "center",
			"children":
			(
				{
					"name" : "LoginInput",
					"type" : "image",
					"x" : 0,
					"y" : 90,
					
					"image": LOGIN_PATH_PRODOMO+"user_label.tga",
					"horizontal_align" : "center",
					
					"children" :
					(
						{
							"name" : "LoginEditline",
							"type" : "editline",

							"x" : 70,
							"y" : 2,

							"width" : 120,
							"height" : 18,

							"input_limit" : 16,
							"enable_codepage" : 0,

							"r" : 1.0,
							"g" : 1.0,
							"b" : 1.0,
							"a" : 1.0,
							
							"vertical_align" : "center",
						},
					),
				},
				
				{
					"name" : "PasswordInput",
					"type" : "image",
					"x" : 0,
					"y" : 130,
					
					"image": LOGIN_PATH_PRODOMO+"user_label.tga",
					"horizontal_align" : "center",
					"children" :
					(
						{
							"name" : "PasswordEditline",
							"type" : "editline",

							"x" : 65,
							"y" : 3,

							"width" : 120,
							"height" : 18,

							"input_limit" : 16,
							"secret_flag" : 1,
							"enable_codepage" : 0,

							"r" : 1.0,
							"g" : 1.0,
							"b" : 1.0,
							"a" : 1.0,
							"vertical_align" : "center",
						},
					),
				},
				
				{
					"name" : "LoginButton",
					"type" : "button",
					"x" : 0,
					"y" : 220,
					
					"default_image" : LOGIN_PATH_PRODOMO+"login_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"login_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"login_button01.tga",
					
					#"text" : uiScriptLocale.INTRO_LOGIN_LOGIN,
					#"outline" : 1,
					"horizontal_align" : "center",
				},
				
				{
					"name" : "CreateButton",
					"type" : "button",
					"x" : 0,
					"y" : 270,
					
					"default_image" : LOGIN_PATH_PRODOMO+"button_create_account_01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"button_create_account_02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"button_create_account_01.tga",
					
					"text" : "Inregistreaza-te acum!",
					"horizontal_align" : "center",
				},
				
				{
					"name" : "ExitButton",
					"type" : "button",
					"x" : 0+20,
					"y" : 320,
					
					"default_image" : LOGIN_PATH_PRODOMO+"exit_game_button.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"exit_game_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"exit_game_button.tga",
					
					"width" : 100,
					"height": 30,
					"horizontal_align" : "center",
					
					"children":
					(
						{
							"name" : "ExitText",
							"type" : "text",
							"x": 20,
							"y": 3,
							
							"text" : uiScriptLocale.INTRO_LOGIN_EXIT,
						},
					),
				},
				
				
			),
		},
		
		## Account Panel
		{
			"name" : "AccountsPanel",
			"type" : "image",
			"x" : 264,
			"y" : 102,
			"image" : LOGIN_PATH_PRODOMO+"save_accounts_background.tga",
			"vertical_align" : "center",
			"horizontal_align" : "center",
			
			"children" : 
			(
				{
					"name" : "ActualPageBackground",
					"type" : "image",
					"x" : 2,
					"y" : 64,
					"image" : LOGIN_PATH_PRODOMO+"channel_and_pages_label.tga",
					"children" :
					(
						{
							"name" : "ActualPage",
							"type" : "text",
							"text" : "",
							"x" : 0,
							"y" : 7,
							"text" : "",
							"horizontal_align": "center",
							"text_horizontal_align" : "center",
						},
						{
							"name" : "PrevButton",
							"type" : "button",
							"x" : -76,
							"y" : 4,
							
							"default_image" : LOGIN_PATH_PRODOMO+"page_left01.tga",
							"over_image" :  LOGIN_PATH_PRODOMO+"page_left02.tga",
							"down_image" : LOGIN_PATH_PRODOMO+"page_left01.tga",
							"horizontal_align" : "center",
						},
						
						{
							"name" : "NextButton",
							"type" : "button",
							"x" : 76,
							"y" : 4,
							
							"default_image" : LOGIN_PATH_PRODOMO+"page_right01.tga",
							"over_image" :  LOGIN_PATH_PRODOMO+"page_right02.tga",
							"down_image" : LOGIN_PATH_PRODOMO+"page_right01.tga",
							"horizontal_align" : "center",
						},
						
					),
				},
				
				{
					"name" : "SavedAccount1",
					"type" : "text",
					"text" : "",
					"x" : 6,
					"y" : 124+2+(33*0),
				},
				
				{
					"name" : "SaveButton1",
					"type" : "button",
					"x" : 180,
					"y" : 124+(33*0),
					
					"default_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"save_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
				},
				
				{
					"name" : "DeleteButton1",
					"type" : "button",
					"x" : 205,
					"y" : 124+(33*0),
					
					"default_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"delete_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
				},
				
				{
					"name" : "SavedAccount2",
					"type" : "text",
					"text" : "",
					"x" : 6,
					"y" : 124+2+(33*1),
				},
				
				{
					"name" : "SaveButton2",
					"type" : "button",
					"x" : 180,
					"y" : 124+(33*1),
					
					"default_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"save_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
				},
				
				{
					"name" : "DeleteButton2",
					"type" : "button",
					"x" : 205,
					"y" : 124+(33*1),
					
					"default_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"delete_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
				},
				
				{
					"name" : "SavedAccount3",
					"type" : "text",
					"text" : "",
					"x" : 6,
					"y" : 124+2+(33*2),
				},
				
				{
					"name" : "SaveButton3",
					"type" : "button",
					"x" : 180,
					"y" : 124+(33*2),
					
					"default_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"save_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
				},
				
				{
					"name" : "DeleteButton3",
					"type" : "button",
					"x" : 205,
					"y" : 124+(33*2),
					
					"default_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"delete_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
				},
				
				{
					"name" : "SavedAccount4",
					"type" : "text",
					"text" : "",
					"x" : 6,
					"y" : 124+2+(33*3),
				},
				
				{
					"name" : "SaveButton4",
					"type" : "button",
					"x" : 180,
					"y" : 124+(33*3),
					
					"default_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"save_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
				},
				
				{
					"name" : "DeleteButton4",
					"type" : "button",
					"x" : 205,
					"y" : 124+(33*3),
					
					"default_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"delete_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
				},
				
				{
					"name" : "SavedAccount5",
					"type" : "text",
					"text" : "",
					"x" : 6,
					"y" : 124+2+(33*0),
				},
				
				{
					"name" : "SaveButton5",
					"type" : "button",
					"x" : 180,
					"y" : 124+(33*0),
					
					"default_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"save_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
				},
				
				{
					"name" : "DeleteButton5",
					"type" : "button",
					"x" : 205,
					"y" : 124+(33*0),
					
					"default_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"delete_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
				},
				
				{
					"name" : "SavedAccount6",
					"type" : "text",
					"text" : "",
					"x" : 6,
					"y" : 124+2+(33*1),
				},
				
				{
					"name" : "SaveButton6",
					"type" : "button",
					"x" : 180,
					"y" : 124+(33*1),
					
					"default_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"save_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
				},
				
				{
					"name" : "DeleteButton6",
					"type" : "button",
					"x" : 205,
					"y" : 124+(33*1),
					
					"default_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"delete_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
				},
				
				{
					"name" : "SavedAccount7",
					"type" : "text",
					"text" : "",
					"x" : 6,
					"y" : 124+2+(33*2),
				},
				
				{
					"name" : "SaveButton7",
					"type" : "button",
					"x" : 180,
					"y" : 124+(33*2),
					
					"default_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"save_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
				},
				
				{
					"name" : "DeleteButton7",
					"type" : "button",
					"x" : 205,
					"y" : 124+(33*2),
					
					"default_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"delete_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
				},
				
				{
					"name" : "SavedAccount8",
					"type" : "text",
					"text" : "",
					"x" : 6,
					"y" : 124+2+(33*3),
				},
				
				{
					"name" : "SaveButton8",
					"type" : "button",
					"x" : 180,
					"y" : 124+(33*3),
					
					"default_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"save_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"save_button01.tga",
				},
				
				{
					"name" : "DeleteButton8",
					"type" : "button",
					"x" : 205,
					"y" : 124+(33*3),
					
					"default_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"delete_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"delete_button01.tga",
				},
			),
		},
		
		{
			"name" : "ChannelsPanel",
			"type" : "image",
			"x" : -263,
			"y" : 102,
			"image" : LOGIN_PATH_PRODOMO+"channel_select_background.tga",
			"vertical_align" : "center",
			"horizontal_align" : "center",
			
			"children" : 
			(
				{
					"name" : "ChannelBackground",
					"type" : "image",
					"x" : 2,
					"y" : 64,
					"image" : LOGIN_PATH_PRODOMO+"channel_and_pages_label.tga",
					"children" :
					(
						{
							"name" : "ActualChannel",
							"type" : "text",
							"text" : "",
							"x" : 0,
							"y" : 6,
							"horizontal_align" : "center",
							"text_horizontal_align" : "center",
						},
					),
				},
				
				{
					"name" : "Channel1",
					"type" : "radio_button",
					"x" : 2,
					"y" : 120,
					
					"default_image" : LOGIN_PATH_PRODOMO+"channel_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"channel_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"channel_button03.tga",
					
					"text" : uiScriptLocale.INTRO_LOGIN_CHANNEL1,
				},
				
				{
					"name" : "Channel2",
					"type" : "radio_button",
					"x" : 2,
					"y" : 120+33,
					
					"default_image" : LOGIN_PATH_PRODOMO+"channel_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"channel_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"channel_button03.tga",
					
					"text" : uiScriptLocale.INTRO_LOGIN_CHANNEL2,
				},
				
				{
					"name" : "Channel3",
					"type" : "radio_button",
					"x" : 2,
					"y" : 120+33+33,
					
					"default_image" : LOGIN_PATH_PRODOMO+"channel_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"channel_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"channel_button03.tga",
					
					"text" : uiScriptLocale.INTRO_LOGIN_CHANNEL3,
				},
				
				{
					"name" : "Channel4",
					"type" : "radio_button",
					"x" : 2,
					"y" : 120+33+33+33,
					
					"default_image" : LOGIN_PATH_PRODOMO+"channel_button01.tga",
					"over_image" :  LOGIN_PATH_PRODOMO+"channel_button02.tga",
					"down_image" : LOGIN_PATH_PRODOMO+"channel_button03.tga",
					
					"text" : uiScriptLocale.INTRO_LOGIN_CHANNEL4,
				},
				
				
			),
		},
	),
}
