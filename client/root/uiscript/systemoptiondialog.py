import uiScriptLocale
import app

ROOT_PATH = "d:/ymir work/ui/public/"

TEMPORARY_X = +13
TEXT_TEMPORARY_X = -10
BUTTON_TEMPORARY_X = 5
PVP_X = -10
if app.ENABLE_GRAPHIC_ON_OFF:
	GRAPHIC_ON_OFF_WINDOW_Y = 320
	MULTI_LANGUAGE_WINDOW_Y = 305




if app.ENABLE_ENVIRONMENT_EFFECT_OPTION:
	window = {
		"name" : "SystemOptionDialog",
		"style" : ("movable", "float", "animate",),

		"x" : 0,
		"y" : 0,

		"width" : 305,
		"height" : 350,

		"children" :
		(
			{
				"name" : "board",
				"type" : "board",

				"x" : 0,
				"y" : 0,

				"width" : 305,
				"height" : 350,

				"children" :
				(
					## Title
					{
						"name" : "titlebar",
						"type" : "titlebar",
						"style" : ("attach",),

						"x" : 8,
						"y" : 8,

						"width" : 340,
						"color" : "gray",

						"children" :
						(
							{ 
							"name":"titlename", "type":"text", "x":0, "y":3, 
							"horizontal_align":"center", "text_horizontal_align":"center",
							"text": uiScriptLocale.SYSTEMOPTION_TITLE, 
							 },
						),
					},

					
					## Music
					{
						"name" : "music_name",
						"type" : "text",

						"x" : 30,
						"y" : 75,

						"text" : uiScriptLocale.OPTION_MUSIC,
					},
					
					{
						"name" : "music_volume_controller",
						"type" : "sliderbar",

						"x" : 110,
						"y" : 75,
					},
					
					{
						"name" : "bgm_button",
						"type" : "button",

						"x" : 20,
						"y" : 100,

						"text" : uiScriptLocale.OPTION_MUSIC_CHANGE,

						"default_image" : ROOT_PATH + "Middle_Button_01.sub",
						"over_image" : ROOT_PATH + "Middle_Button_02.sub",
						"down_image" : ROOT_PATH + "Middle_Button_03.sub",
					},
					
					{
						"name" : "bgm_file",
						"type" : "text",

						"x" : 100,
						"y" : 102,

						"text" : uiScriptLocale.OPTION_MUSIC_DEFAULT_THEMA,
					},
					
					## Sound
					{
						"name" : "sound_name",
						"type" : "text",

						"x" : 20,
						"y" : 50,

						"text" : uiScriptLocale.OPTION_SOUND,
					},

					{
						"name" : "sound_volume_controller",
						"type" : "sliderbar",

						"x" : 110,
						"y" : 50,
					},

					{
						"name" : "fov_mode",
						"type" : "text",
						"x" : 20,
						"y" : 210,
						"text" : "FOV",
					},
                
					{
					"name" : "fov_bar",
					"type" : "sliderbar",
					"x" : 110,
					"y" : 210,
					},	

					{
					"name" : "fov_mode",
					"type" : "text",
					"x" : 110,
					"y" : 212,

					"text": "",

					},	

					## ī�޶�
					{
						"name" : "camera_mode",
						"type" : "text",

						"x" : 20,
						"y" : 135+2,

						"text" : uiScriptLocale.OPTION_CAMERA_DISTANCE,
					},
					
					{
						"name" : "camera_short",
						"type" : "radio_button",

						"x" : 110,
						"y" : 135,

						"text" : uiScriptLocale.OPTION_CAMERA_DISTANCE_SHORT,

						"default_image" : ROOT_PATH + "Middle_Button_01.sub",
						"over_image" : ROOT_PATH + "Middle_Button_02.sub",
						"down_image" : ROOT_PATH + "Middle_Button_03.sub",
					},
					
					{
						"name" : "camera_long",
						"type" : "radio_button",

						"x" : 110+70,
						"y" : 135,

						"text" : uiScriptLocale.OPTION_CAMERA_DISTANCE_LONG,

						"default_image" : ROOT_PATH + "Middle_Button_01.sub",
						"over_image" : ROOT_PATH + "Middle_Button_02.sub",
						"down_image" : ROOT_PATH + "Middle_Button_03.sub",
					},

					## �Ȱ�
					{
						"name" : "fog_mode",
						"type" : "text",

						"x" : 20,
						"y" : 160+2,

						"text" : uiScriptLocale.OPTION_FOG,
					},
					
					{
						"name" : "fog_level0",
						"type" : "radio_button",

						"x" : 110,
						"y" : 160,

						"text" : uiScriptLocale.OPTION_FOG_DENSE,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "fog_level1",
						"type" : "radio_button",

						"x" : 110+50,
						"y" : 160,

						"text" : uiScriptLocale.OPTION_FOG_MIDDLE,
						
						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "fog_level2",
						"type" : "radio_button",

						"x" : 110 + 100,
						"y" : 160,

						"text" : uiScriptLocale.OPTION_FOG_LIGHT,
						
						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},

					## Ÿ�� ����
					{
						"name" : "tiling_mode",
						"type" : "text",

						"x" : 20,
						"y" : 185+2,

						"text" : uiScriptLocale.OPTION_TILING,
					},
					
					{
						"name" : "tiling_cpu",
						"type" : "radio_button",

						"x" : 110,
						"y" : 185,

						"text" : uiScriptLocale.OPTION_TILING_CPU,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "tiling_gpu",
						"type" : "radio_button",

						"x" : 110+50,
						"y" : 185,

						"text" : uiScriptLocale.OPTION_TILING_GPU,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "tiling_apply",
						"type" : "button",

						"x" : 110+100,
						"y" : 185,

						"text" : uiScriptLocale.OPTION_TILING_APPLY,

						"default_image" : ROOT_PATH + "middle_Button_01.sub",
						"over_image" : ROOT_PATH + "middle_Button_02.sub",
						"down_image" : ROOT_PATH + "middle_Button_03.sub",
					},

					## ȯ�� ȿ��
					## �� on/off
					{
						"name" : "night_mode",
						"type" : "text",

						"x" : 20,
						"y" : 210,

						"text" : uiScriptLocale.OPTION_NIGHT_MODE,
					},
					
					{
						"name" : "night_mode_on",
						"type" : "radio_button",

						"x" : 110,
						"y" : 210,

						"text" : uiScriptLocale.OPTION_NIGHT_MODE_ON,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "night_mode_off",
						"type" : "radio_button",

						"x" : 110+50,
						"y" : 210,

						"text" : uiScriptLocale.OPTION_NIGHT_MODE_OFF,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					## �� ������ on/off
					{
						"name" : "snow_mode",
						"type" : "text",

						"x" : 20,
						"y" : 235,

						"text" : uiScriptLocale.OPTION_SNOW_MODE,
					},
					
					{
						"name" : "snow_mode_on",
						"type" : "radio_button",

						"x" : 110,
						"y" : 235,

						"text" : uiScriptLocale.OPTION_SNOW_MODE_ON,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "snow_mode_off",
						"type" : "radio_button",

						"x" : 110+50,
						"y" : 235,

						"text" : uiScriptLocale.OPTION_SNOW_MODE_OFF,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					## �� �ٴ� �ؽ��� on/off
					{
						"name" : "snow_texture_mode",
						"type" : "text",

						"x" : 20,
						"y" : 260,

						"text" : uiScriptLocale.OPTION_SNOW_TEXTURE_MODE,
					},
					
					{
						"name" : "snow_texture_mode_on",
						"type" : "radio_button",

						"x" : 110,
						"y" : 260,

						"text" : uiScriptLocale.OPTION_SNOW_TEXTURE_MODE_ON,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "snow_texture_mode_off",
						"type" : "radio_button",

						"x" : 110+50,
						"y" : 260,

						"text" : uiScriptLocale.OPTION_SNOW_TEXTURE_MODE_OFF,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					{
						"name" : "language_select_text",
						"type" : "text",

						"x" : 40 + TEXT_TEMPORARY_X,
						"y" : 0,

						"text" : uiScriptLocale.OPTION_LANGUAGE_SELECT,
					},
					{
						"name" : "language_select_img",
						"type" : "image",
						"x" : 40 + TEXT_TEMPORARY_X,
						"y" : 20,
						"image" : "d:/ymir work/ui/quest_re/button_one.sub",
					},
					{
						"name" : "cur_language_text_window",
						"type" : "window",

						"x" : 40 + TEXT_TEMPORARY_X,
						"y" : 20,
						"width" : 210-16,
						"height" : 16,

						"children" :
						(
							{
								"name" : "cur_language_text",
								"type" : "text",

								"x" : 0,
								"y" : 0,

								"text" : "-",
								"all_align" : "center"
							},
						),
					},
					{
						"name" : "language_select_button",
						"type" : "button",

						"x" : 40 + TEXT_TEMPORARY_X + 210 -16,
						"y" : 20,

						"default_image" : "d:/ymir work/ui/game/party_match/arrow_default.sub",
						"over_image" : "d:/ymir work/ui/game/party_match/arrow_over.sub",
						"down_image" : "d:/ymir work/ui/game/party_match/arrow_down.sub",
					},
					{
						"name" : "language_change_button",
						"type" : "button",

						"x" : 40 + TEXT_TEMPORARY_X + 210 + 10,
						"y" : -3 + 20,

						"text" : uiScriptLocale.OPTION_LANGUAGE_CHANGE,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
						"disable_image" : ROOT_PATH + "small_Button_03.sub",
					},
					{
						"name" : "language_select_pivot_window",
						"type" : "window",

						"x" : 40 + TEXT_TEMPORARY_X,
						"y" : 16+20,
						"width" : 210,
						"height" : 0,
					},
					{
						"name" : "mouse_over_image",
						"type" : "expanded_image",
						"style" : ("not_pick",),
						"x" : 0 + 10,
						"y" : 0 + 32,
						"image" : "d:/ymir work/ui/quest_re/button_over.sub",
					},
					## �׸���
	#				{
	#					"name" : "shadow_mode",
	#					"type" : "text",

	#					"x" : 30,
	#					"y" : 210,

	#					"text" : uiScriptLocale.OPTION_SHADOW,
	#				},
					
	#				{
	#					"name" : "shadow_bar",
	#					"type" : "sliderbar",

	#					"x" : 110,
	#					"y" : 210,
	#				},
				),
			},
		),
	}
else:
	window = {
		"name" : "SystemOptionDialog",
		"style" : ("movable", "float", "animate",),

		"x" : 0,
		"y" : 0,

		"width" : 305,
		"height" : 335,

		"children" :
		(
			{
				"name" : "board",
				"type" : "board",

				"x" : 0,
				"y" : 0,

				"width" : 305,
				"height" : 335,

				"children" :
				(
					## Title
					{
						"name" : "titlebar",
						"type" : "titlebar",
						"style" : ("attach",),

						"x" : 8,
						"y" : 8,

						"width" : 289,
						"color" : "gray",

						"children" :
						(
							{ 
							"name":"titlename", "type":"text", "x":0, "y":3, 
							"horizontal_align":"center", "text_horizontal_align":"center",
							"text": uiScriptLocale.SYSTEMOPTION_TITLE, 
							 },
						),
					},

					
					## Music
					{
						"name" : "music_name",
						"type" : "text",

						"x" : 20,
						"y" : 75,

						"text" : uiScriptLocale.OPTION_MUSIC,
					},
					
					{
						"name" : "music_volume_controller",
						"type" : "sliderbar",

						"x" : 110,
						"y" : 75,
					},
					{
						"name" : "fov_mode",
						"type" : "text",
						"x" : 20,
						"y" : 210,
						"text" : uiScriptLocale.OPTION_FOV,
					},
                
					{
					"name" : "fov_bar",
					"type" : "sliderbar",
					"x" : 110,
					"y" : 210,
					},					
					{
						"name" : "bgm_button",
						"type" : "button",

						"x" : 20,
						"y" : 100,

						"text" : uiScriptLocale.OPTION_MUSIC_CHANGE,

						"default_image" : ROOT_PATH + "Middle_Button_01.sub",
						"over_image" : ROOT_PATH + "Middle_Button_02.sub",
						"down_image" : ROOT_PATH + "Middle_Button_03.sub",
					},
					
					{
						"name" : "bgm_file",
						"type" : "text",

						"x" : 100,
						"y" : 102,

						"text" : uiScriptLocale.OPTION_MUSIC_DEFAULT_THEMA,
					},
					
					## Sound
					{
						"name" : "sound_name",
						"type" : "text",

						"x" : 20,
						"y" : 50,

						"text" : uiScriptLocale.OPTION_SOUND,
					},
					
					{
						"name" : "sound_volume_controller",
						"type" : "sliderbar",

						"x" : 110,
						"y" : 50,
					},	

					## ī�޶�
					{
						"name" : "camera_mode",
						"type" : "text",

						"x" : 20,
						"y" : 135+2,

						"text" : uiScriptLocale.OPTION_CAMERA_DISTANCE,
					},
					
					{
						"name" : "camera_short",
						"type" : "radio_button",

						"x" : 110,
						"y" : 135,

						"text" : uiScriptLocale.OPTION_CAMERA_DISTANCE_SHORT,

						"default_image" : ROOT_PATH + "Middle_Button_01.sub",
						"over_image" : ROOT_PATH + "Middle_Button_02.sub",
						"down_image" : ROOT_PATH + "Middle_Button_03.sub",
					},
					
					{
						"name" : "camera_long",
						"type" : "radio_button",

						"x" : 110+70,
						"y" : 135,

						"text" : uiScriptLocale.OPTION_CAMERA_DISTANCE_LONG,

						"default_image" : ROOT_PATH + "Middle_Button_01.sub",
						"over_image" : ROOT_PATH + "Middle_Button_02.sub",
						"down_image" : ROOT_PATH + "Middle_Button_03.sub",
					},

					## �Ȱ�
					{
						"name" : "fog_mode",
						"type" : "text",

						"x" : 20,
						"y" : 160+2,

						"text" : uiScriptLocale.OPTION_FOG,
					},
					
					{
						"name" : "fog_level0",
						"type" : "radio_button",

						"x" : 110,
						"y" : 160,

						"text" : uiScriptLocale.OPTION_FOG_DENSE,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "fog_level1",
						"type" : "radio_button",

						"x" : 110+50,
						"y" : 160,

						"text" : uiScriptLocale.OPTION_FOG_MIDDLE,
						
						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "fog_level2",
						"type" : "radio_button",

						"x" : 110 + 100,
						"y" : 160,

						"text" : uiScriptLocale.OPTION_FOG_LIGHT,
						
						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},

					## Ÿ�� ����
					{
						"name" : "tiling_mode",
						"type" : "text",

						"x" : 20,
						"y" : 185+2,

						"text" : uiScriptLocale.OPTION_TILING,
					},
					
					{
						"name" : "tiling_cpu",
						"type" : "radio_button",

						"x" : 110,
						"y" : 185,

						"text" : uiScriptLocale.OPTION_TILING_CPU,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "tiling_gpu",
						"type" : "radio_button",

						"x" : 110+50,
						"y" : 185,

						"text" : uiScriptLocale.OPTION_TILING_GPU,

						"default_image" : ROOT_PATH + "small_Button_01.sub",
						"over_image" : ROOT_PATH + "small_Button_02.sub",
						"down_image" : ROOT_PATH + "small_Button_03.sub",
					},
					
					{
						"name" : "tiling_apply",
						"type" : "button",

						"x" : 110+100,
						"y" : 185,

						"text" : uiScriptLocale.OPTION_TILING_APPLY,

						"default_image" : ROOT_PATH + "middle_Button_01.sub",
						"over_image" : ROOT_PATH + "middle_Button_02.sub",
						"down_image" : ROOT_PATH + "middle_Button_03.sub",
					},
					## �׷��� ON/OFF: EFFECT
					{
						"name" : "effect_level",
						"type" : "text",

						"x" : 20,
						"y" : 230,

						"text" : uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL, 
					},
					
					{
						"name" : "effect_level1",
						"type" : "radio_button",

						"x" : 110,
						"y" : 229,

						"text" :  uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL1,
						"tooltip_text" : uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL1_TOOLTIP,

						"default_image" : ROOT_PATH + "minimize_empty_button_01.sub",
						"over_image" : ROOT_PATH + "minimize_empty_button_02.sub",
						"down_image" : ROOT_PATH + "minimize_empty_button_03.sub",
					},
					
					{
						"name" : "effect_level2",
						"type" : "radio_button",

						"x" : 110 + 20,
						"y" : 229,

						"text" :  uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL2,
						"tooltip_text" : uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL2_TOOLTIP,

						"default_image" : ROOT_PATH + "minimize_empty_button_01.sub",
						"over_image" : ROOT_PATH + "minimize_empty_button_02.sub",
						"down_image" : ROOT_PATH + "minimize_empty_button_03.sub",
					},
					
					{
						"name" : "effect_level3",
						"type" : "radio_button",

						"x" : 110 + 40,
						"y" : 229,

						"text" :  uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL3,
						"tooltip_text" : uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL3_TOOLTIP,

						"default_image" : ROOT_PATH + "minimize_empty_button_01.sub",
						"over_image" : ROOT_PATH + "minimize_empty_button_02.sub",
						"down_image" : ROOT_PATH + "minimize_empty_button_03.sub",
					},
					
					{
						"name" : "effect_level4",
						"type" : "radio_button",

						"x" : 110 + 60,
						"y" : 229,

						"text" :  uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL4,
						"tooltip_text" : uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL4_TOOLTIP,

						"default_image" : ROOT_PATH + "minimize_empty_button_01.sub",
						"over_image" : ROOT_PATH + "minimize_empty_button_02.sub",
						"down_image" : ROOT_PATH + "minimize_empty_button_03.sub",
					},
					
					{
						"name" : "effect_level5",
						"type" : "radio_button",

						"x" : 110 + 80,
						"y" : 229,

						"text" :  uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL5,
						"tooltip_text" : uiScriptLocale.GRAPHICONOFF_EFFECT_LEVEL5_TOOLTIP,

						"default_image" : ROOT_PATH + "minimize_empty_button_01.sub",
						"over_image" : ROOT_PATH + "minimize_empty_button_02.sub",
						"down_image" : ROOT_PATH + "minimize_empty_button_03.sub",
					},
					
					{
						"name" : "effect_apply",
						"type" : "button",

						"x" : 110+105,
						"y" : 229,

						"text" : uiScriptLocale.GRAPHICONOFF_EFFECT_APPLY,

						"default_image" : ROOT_PATH + "middle_Button_01.sub",
						"over_image" : ROOT_PATH + "middle_Button_02.sub",
						"down_image" : ROOT_PATH + "middle_Button_03.sub",
					},

					## �׷��� ON/OFF: Drop Item
					{
						"name" : "dropItem_level",
						"type" : "text",

						"x" : 20,
						"y" : 250+2,

						"text" : uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL, 
					},
					
					{
						"name" : "dropItem_level1",
						"type" : "radio_button",

						"x" : 110,
						"y" : 250,

						"text" :  uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL1,
						"tooltip_text" : uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL1_TOOLTIP, 

						"default_image" : ROOT_PATH + "minimize_empty_button_01.sub",
						"over_image" : ROOT_PATH + "minimize_empty_button_02.sub",
						"down_image" : ROOT_PATH + "minimize_empty_button_03.sub",
					},
					
					{
						"name" : "dropItem_level2",
						"type" : "radio_button",

						"x" : 110 + 20,
						"y" : 250,

						"text" :  uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL2,
						"tooltip_text" : uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL2_TOOLTIP, 

						"default_image" : ROOT_PATH + "minimize_empty_button_01.sub",
						"over_image" : ROOT_PATH + "minimize_empty_button_02.sub",
						"down_image" : ROOT_PATH + "minimize_empty_button_03.sub",
					},
					
					{
						"name" : "dropItem_level3",
						"type" : "radio_button",

						"x" : 110 + 40,
						"y" : 250,

						"text" :  uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL3,
						"tooltip_text" : uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL3_TOOLTIP, 

						"default_image" : ROOT_PATH + "minimize_empty_button_01.sub",
						"over_image" : ROOT_PATH + "minimize_empty_button_02.sub",
						"down_image" : ROOT_PATH + "minimize_empty_button_03.sub",
					},
					
					{
						"name" : "dropItem_level4",
						"type" : "radio_button",

						"x" : 110 + 60,
						"y" : 250,

						"text" :  uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL4,
						"tooltip_text" : uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL4_TOOLTIP, 

						"default_image" : ROOT_PATH + "minimize_empty_button_01.sub",
						"over_image" : ROOT_PATH + "minimize_empty_button_02.sub",
						"down_image" : ROOT_PATH + "minimize_empty_button_03.sub",
					},
					
					{
						"name" : "dropItem_level5",
						"type" : "radio_button",

						"x" : 110 + 80,
						"y" : 250,

						"text" :  uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL5,
						"tooltip_text" : uiScriptLocale.GRAPHICONOFF_DROP_ITEM_LEVEL5_TOOLTIP, 

						"default_image" : ROOT_PATH + "minimize_empty_button_01.sub",
						"over_image" : ROOT_PATH + "minimize_empty_button_02.sub",
						"down_image" : ROOT_PATH + "minimize_empty_button_03.sub",
					},
					
					{
						"name" : "dropItem_apply",
						"type" : "button",

						"x" : 110+105,
						"y" : 250,

						"text" : uiScriptLocale.GRAPHICONOFF_DROP_ITEM_APPLY,

						"default_image" : ROOT_PATH + "middle_Button_01.sub",
						"over_image" : ROOT_PATH + "middle_Button_02.sub",
						"down_image" : ROOT_PATH + "middle_Button_03.sub",
					},

                    {
                        "name" : "language_change_window",
                        "type" : "window",
            
                        "x" : 0,
                        "y" : MULTI_LANGUAGE_WINDOW_Y,
                        "width" : 305,
                        "height" : 22+20,
            
                        "children" :
                        (
                            {
                                "name" : "language_select_text",
                                "type" : "text",
            
                                "x" : 115 + TEXT_TEMPORARY_X,
                                "y" : -30,
            
                                "text" : "Select Language",
                            },
                            {
                                "name" : "language_select_img",
                                "type" : "image",
                                "x" : 55 + TEXT_TEMPORARY_X,
                                "y" : -5,
                                "image" : "d:/ymir work/ui/quest_re/button_one.sub",
                            },
                            {
                                "name" : "cur_language_text_window",
                                "type" : "window",
            
                                "x" : 55 + TEXT_TEMPORARY_X,
                                "y" : -5,
                                "width" : 210-16,
                                "height" : 16,
            
                                "children" :
                                (
                                    {"name":"cur_language_text", "type":"text", "x":0, "y":0, "text": "-", "all_align" : "center"},
                                ),
                            },
                            {
                                "name" : "language_select_button",
                                "type" : "button",
            
                                "x" : 55 + TEXT_TEMPORARY_X + 210 -16,
                                "y" : -5,
            
                                "default_image" : "d:/ymir work/ui/game/party_match/arrow_default.sub",
                                "over_image" : "d:/ymir work/ui/game/party_match/arrow_over.sub",
                                "down_image" : "d:/ymir work/ui/game/party_match/arrow_down.sub",
                            },
                            {
                                "name" : "language_change_button",
                                "type" : "button",
            
                                "x" : 46 + TEXT_TEMPORARY_X + 210 + 10,
                                "y" : -7,
            
                                "text" : "Change",
            
                                "default_image" : ROOT_PATH + "small_Button_01.sub",
                                "over_image" : ROOT_PATH + "small_Button_02.sub",
                                "down_image" : ROOT_PATH + "small_Button_03.sub",
                                "disable_image" : ROOT_PATH + "small_Button_03.sub",
                            },
                            {
                                "name" : "language_select_pivot_window",
                                "type" : "window",
            
                                "x" : 40 + TEXT_TEMPORARY_X,
                                "y" : 16+20,
                                "width" : 210,
                                "height" : 0,
                            },
							{
								"name" : "mouse_over_image",
								"type" : "expanded_image",
								"style" : ("not_pick",),
								"x" : 0 + 10,
								"y" : 0 + 32,
								"image" : "d:/ymir work/ui/quest_re/button_over.sub",
							},
                        ),
                    },

				),
			},
		),
	}







