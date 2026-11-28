import app
import item
import uiScriptLocale

BUTTON_ROOT = "d:/ymir work/ui/public/"

window = {
	"name" : "Sash_CombineWindow",
	"x" : 0,
	"y" : 0,
	"style" : ("movable", "float", "animate",),
	"width" : 215,
	"height" : 270,
	"children" :
	(
		{
			"name" : "board",
			"type" : "board",
			"style" : ("attach",),
			"x" : 0,
			"y" : 0,
			"width" : 215,
			"height" : 270,
			"children" :
			(
				{
					"name" : "TitleBar",
					"type" : "titlebar",
					"style" : ("attach",),
					"x" : 5,
					"y" : 7,
					"width" : 203,
					"color" : "yellow",
					"children" :
					(
						{
							"name" : "TitleName",
							"type" : "text",
							"x" : 95,
							"y" : 3,
							"text" : uiScriptLocale.SASH_COMBINE,
							"text_horizontal_align" : "center"
						},
					),
				},
				{
					"name" : "Sash_Combine",
					"type" : "image",
					"x" : 9,
					"y" : 35,
					"image" : uiScriptLocale.LOCALE_UISCRIPT_PATH + "acce/acce_combine.tga",
					"children" :
					(
						{
							"name" : "SashSlot",
							"type" : "slot",
							"x" : 3,
							"y" : 3,
							"width" : 200,
							"height" : 150,
							"slot" : (
										{
											"index":0,
											"x":78,
											"y":7,
											"width":32,
											"height":32
										},
										{
											"index":1,
											"x":78,
											"y":60,
											"width":32,
											"height":32
										},
										{
											"index":2,
											"x":78,
											"y":115,
											"width":32,
											"height":32
										},
							),
						},
						{
							"name" : "Main",
							"type" : "text",
							"text" : uiScriptLocale.SASH_MAIN,
							"text_horizontal_align":"center",
							"x" : 85 + 12,
							"y" : 7 + 36,
						},
						{
							"name" : "serve",
							"type" : "text",
							"text" : uiScriptLocale.SASH_SERVE,
							"text_horizontal_align" : "center",
							"x" : 85 + 12,
							"y" : 60 + 38,
						},
						{
							"name" : "Result",
							"type" : "text", 
							"text" : uiScriptLocale.SASH_RESULT,
							"text_horizontal_align":"center",
							"x" : 85 + 12,
							"y" : 115 + 40
						},
					),
				},
				{
					"name" : "NeedMoney",
					"type" : "text",
					"text" : "",
					"text_horizontal_align" : "center",
					"x" : 105,
					"y" : 215,
				},
				{
					"name" : "AcceptButton",
					"type" : "button",
					"x" : 30,
					"y" : 235,
					"default_image" : BUTTON_ROOT + "AcceptButton00.sub",
					"over_image" : BUTTON_ROOT + "AcceptButton01.sub",
					"down_image" : BUTTON_ROOT + "AcceptButton02.sub",
				},
				{
					"name" : "CancelButton",
					"type" : "button",
					"x" : 123,
					"y" : 235,
					"default_image" : BUTTON_ROOT + "CancleButton00.sub",
					"over_image" : BUTTON_ROOT + "CancleButton01.sub",
					"down_image" : BUTTON_ROOT + "CancleButton02.sub",
				},
			),
		},
	),
}