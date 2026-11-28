import uiScriptLocale

window = {
	"name" : "TeleportWindow",
	"style" : ("movable", "float",),

	"x" : 0,
	"y" : 0,

	"width" : 221,
	"height" : 284,

	"children" :
	(
		{
			"name" : "board",
			"type" : "board",

			"x" : 0,
			"y" : 0,

			"width" : 221,
			"height" : 284,
			
			"children" :
			(
				
				## Title
				{
					"name" : "titlebar",
					"type" : "titlebar",
					"style" : ["attach",],

					"x" : 8,
					"y" : 8,

					"width" : 205,
					"color" : "gray",

					"children" :
					[
						{ "name":"titlename", "type":"text", "x":0, "y":3,
						"text" : uiScriptLocale.TELEPORTWINDOW_TITLE,
						"horizontal_align":"center", "text_horizontal_align":"center" },
					],
				},
				## ScrollBar
				{
					"name" : "scrollbar",
					"type" : "scrollbar",

					"x" : 221 - 25 + 1,
					"y" : 35+2,

					"size" : 300 - 32 - 20 - 12 - 2,
				},
			),
		},
	),
}
