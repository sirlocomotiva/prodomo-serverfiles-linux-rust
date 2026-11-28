import uiScriptLocale

BOARD_WIDTH = 158+35
BOARD_HEIGHT = 80

PATH_SKILL = "d:/ymir work/ui/skill/shaman/"
ICON_SLOT_FILE = "d:/ymir work/ui/public/Slot_Base.sub"
ICON_LOCK_FILE = "d:/ymir work/ui/buffi/lock.tga"
#boho_01.sub
#gicheon_01.sub
#hosin_01.sub
window = {
	"name" : "ShamanSystemWindow",
	"style" : ("movable", "float",),

	"x" : (SCREEN_WIDTH - BOARD_WIDTH) / 2,
	"y" : (SCREEN_HEIGHT - BOARD_HEIGHT) / 2,

	"width" : BOARD_WIDTH,
	"height" : BOARD_HEIGHT,

	"children" :
	(
		{
			"name" : "board",
			"type" : "board_with_titlebar",

			"x" : 0,
			"y" : 0,

			"width" : BOARD_WIDTH,
			"height" : BOARD_HEIGHT,

			"title" : uiScriptLocale.BUFF_CHARACTER_TITLE,

			"children" :
			(
				{
					"name" : "Slots",
					"type" : "slot",

					"x" : 12,
					"y" : 35,
					
					"width" : 35*5,
					"height" : 50,
					
					"image" : ICON_SLOT_FILE,

					"slot" :
					(
						{"index":0, "x": 0, "y":  0, "width":32, "height":32},
						{"index":1, "x": 35*1, "y":  0, "width":32, "height":32},
						{"index":2, "x": 35*2, "y":  0, "width":32, "height":32},
						{"index":3, "x": 35*3, "y" : 0,  "width":32, "height":32},
						{"index":4, "x": 35*4, "y" : 0,  "width":32, "height":32},
					),
				},
                

				{
					"name" : "LockToolTipButton1",
					"type" : "expanded_image",

					"x" : 138,
					"y" : -2,
					"vertical_align" : "center",

					"x_scale" : 0.8,
					"y_scale" : 0.8,

					"image" : "d:/ymir work/ui/buffi/lock.tga",
				},
                    

				{
					"name" : "LockToolTipButton2",
					"type" : "expanded_image",

					"x" : 171,
					"y" : -2,
					"vertical_align" : "center",

					"x_scale" : 0.8,
					"y_scale" : 0.8,

					"image" : "d:/ymir work/ui/buffi/lock.tga",
				},



			),            
		},
	),
    

}
