import app
ROOT = "d:/ymir work/ui/minimap/"

window = {
	"name" : "MiniMap",

	"x" : SCREEN_WIDTH - 136,
	"y" : 0,

	"width" : 136,
	"height" : 137,

	"children" :
	(
		## OpenWindow
		{
			"name" : "OpenWindow",
			"type" : "window",

			"x" : 0,
			"y" : 0,

			"width" : 136,
			"height" : 137,

			"children" :
			(
				{
					"name" : "OpenWindowBGI",
					"type" : "image",
					"x" : 0,
					"y" : 0,
					"image" : ROOT + "minimap.sub",
				},
				## MiniMapWindow
				{
					"name" : "MiniMapWindow",
					"type" : "window",

					"x" : 4,
					"y" : 5,

					"width" : 128,
					"height" : 128,
				},
				## ScaleUpButton
				{
					"name" : "ScaleUpButton",
					"type" : "button",

					"x" : 101,
					"y" : 116,

					"default_image" : ROOT + "minimap_scaleup_default.sub",
					"over_image" : ROOT + "minimap_scaleup_over.sub",
					"down_image" : ROOT + "minimap_scaleup_down.sub",
				},
				## ScaleDownButton
				{
					"name" : "ScaleDownButton",
					"type" : "button",

					"x" : 115,
					"y" : 103,

					"default_image" : ROOT + "minimap_scaledown_default.sub",
					"over_image" : ROOT + "minimap_scaledown_over.sub",
					"down_image" : ROOT + "minimap_scaledown_down.sub",
				},
				## MiniMapHideButton
				{
					"name" : "MiniMapHideButton",
					"type" : "button",

					"x" : 111,
					"y" : 6,

					"default_image" : ROOT + "minimap_close_default.sub",
					"over_image" : ROOT + "minimap_close_over.sub",
					"down_image" : ROOT + "minimap_close_down.sub",
				},
				## AtlasShowButton
				{
					"name" : "AtlasShowButton",
					"type" : "button",

					"x" : 12,
					"y" : 12,

					"default_image" : ROOT + "atlas_open_default.sub",
					"over_image" : ROOT + "atlas_open_over.sub",
					"down_image" : ROOT + "atlas_open_down.sub",
				},
				## ServerInfo
				{
					"name" : "ServerInfo",
					"type" : "text",
					
					"text_horizontal_align" : "center",

					"outline" : 1,

					"x" : 70,
					"y" : 140,

					"text" : "",
				},
 				## Daily-Gift
				{
					"name" : "butondaily",
					"type" : "button",

					"x" : -7,
					"y" : 30,

					"default_image" : ROOT + "e_open_default.tga",
					"over_image" : ROOT + "e_open_over.tga",
					"down_image" : ROOT + "e_open_down.tga",
				},
                ## Dungeon-Info			
				{
					"name" : "dungeon_info",
					"type" : "button",
					"x" : -10,
					"y" : 77,
					"default_image" : ROOT + "btn_timer_normal.png",
					"over_image" : ROOT + "btn_timer_hover.png",
					"down_image" : ROOT + "btn_timer_down.png",
					"tooltip_text": "Dungeon Info",
				},
 				## Biolog
				{
					"name" : "butonbio",
					"type" : "button",

					"x" : 0,
					"y" : 99,

					"default_image" : ROOT + "biolog_open_default.tga",
					"over_image" : ROOT + "biolog_open_over.tga",
					"down_image" : ROOT + "biolog_open_down.tga",
				},
                ## Ranking
				{
					"name" : "rankButton",
					"type" : "button",

					"x" : 21,
					"y" : 115,
					
					"default_image" : ROOT + "btn_ranking_normal.tga",
					"over_image" : ROOT + "btn_ranking_hover.tga",
					"down_image" : ROOT + "btn_ranking_down.tga",
					
					"tooltip_text" : "Ranking",
				},
                ## Event
				{
					"name" : "InGameEventButton",
					"type" : "button",

					"x" : -13,
					"y" : 54,

					"tooltip_text" : "Events",
					"default_image" : "d:/ymir work/ui/minimap/event_open_default.tga",
					"over_image" : "d:/ymir work/ui/minimap/event_open_hover.tga",
					"down_image" : "d:/ymir work/ui/minimap/event_open_down.tga",
				},
				## ceas
				{
					"name" : "ClockCERBERUS",
					"type" : "text",
					
					"text_horizontal_align" : "center",

					"outline" : 1,

					"x" : 70,
					"y" : 176,

					"text" : "",
				},
				## gtb
				{
					"name" : "daylighttime",
					"type" : "text",
					
					"text_horizontal_align" : "center",

					"outline" : 1,

					"x" : 70,
					"y" : 156,

					"text" : "GTB Daylight Time",
				},
				## gtb
				{
					"name" : "daylighttime",
					"type" : "text",
					
					"text_horizontal_align" : "center",

					"outline" : 1,

					"x" : 70,
					"y" : 166,

					"text" : "summer time",
				},
				## RenderInfo
				{
					"name" : "RenderInfo",
					"type" : "text",
					
					"text_horizontal_align" : "center",	

					"outline" : 1,

					"x" : -70,
					"y" : 0,

					"text" : "",
				},
				## PositionInfo
				{
					"name" : "PositionInfo",
					"type" : "text",
					
					"text_horizontal_align" : "center",

					"outline" : 1,

					"x" : 70,
					"y" : 180,

					"text" : "",
				},
				## ObserverCount
				{
					"name" : "ObserverCount",
					"type" : "text",
					
					"text_horizontal_align" : "center",

					"outline" : 1,

					"x" : 70,
					"y" : 180,

					"text" : "",
				},
			),
		},
		{
			"name" : "CloseWindow",
			"type" : "window",

			"x" : 0,
			"y" : 0,

			"width" : 132,
			"height" : 48,

			"children" :
			(
				## ShowButton
				{
					"name" : "MiniMapShowButton",
					"type" : "button",

					"x" : 100,
					"y" : 4,

					"default_image" : ROOT + "minimap_open_default.sub",
					"over_image" : ROOT + "minimap_open_default.sub",
					"down_image" : ROOT + "minimap_open_default.sub",
				},
			),
		},
	),
}