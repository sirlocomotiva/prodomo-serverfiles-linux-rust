import uiScriptLocale
import item

window = {
	"name" : "sideBarBoard",

	"x" : -15,
	"y" : 3,

	"width" : 60,
	"height" : 295,


	"style" : ("attach", "float", "animate"),

	"children" :
	(
		{
			"name" : "board",
			"type" : "invisibleboard",
			"style" : ("attach",),

			"x" : 0,
			"y" : 0,

			"width" : 60,
			"height" : 325,

			"children" : 
			(
				## dungeonlist
				{
					"name" : "SpecialInventory",
					"type" : "button",

					"x" : 13,
					"y" : 124,

					"default_image" : "d:/ymir work/ui/inventory_buttons/btn_stack_1.png",
					"over_image" : "d:/ymir work/ui/inventory_buttons/btn_stack_2.png",
					"down_image" : "d:/ymir work/ui/inventory_buttons/btn_stack_3.png",
				},			
			),
		},
	),
}