import uiScriptLocale

window = {
	"name" : "CostumeEquipmentDialog",

	"x" : 0,
	"y" : 0,

	"width" : 140,
	"height" : 196,

	"children" :
	(
		{
			"name" : "ExpandButton",
			"type" : "button",

			"x" : 2,
			"y" : 15,

			"default_image" : "d:/ymir work/ui/game/belt_inventory/btn_expand_normal.tga",
			"over_image" : "d:/ymir work/ui/game/belt_inventory/btn_expand_over.tga",
			"down_image" : "d:/ymir work/ui/game/belt_inventory/btn_expand_down.tga",
			"disable_image" : "d:/ymir work/ui/game/belt_inventory/btn_expand_disabled.tga",
		},

		{
			"name" : "CostumeEquipmentLayer",

			"x" : -25,
			"y" : 0,

			"width" : 140,
			"height" : 196,

			"children" :
			(
				{
					"name" : "MinimizeButton",
					"type" : "button",

					"x" : 2,
					"y" : 15,

					"default_image" : "d:/ymir work/ui/game/belt_inventory/btn_minimize_normal.tga",
					"over_image" : "d:/ymir work/ui/game/belt_inventory/btn_minimize_over.tga",
					"down_image" : "d:/ymir work/ui/game/belt_inventory/btn_minimize_down.tga",
					"disable_image" : "d:/ymir work/ui/game/belt_inventory/btn_minimize_disabled.tga",
				},

				{
					"name" : "CostumeEquipmentBoard",
					"type" : "board",
					"style" : ("attach", "float", "animate",),

					"x" : 10,
					"y" : 0,

					"width" : 160,
					"height" : 210,

					"children" :
					(
						{
							"name" : "Costume_Base",
							"type" : "image",

							"x" : 10,
							"y" : 10,

							"image" : "d:/ymir work/ui/inventory_buttons/eq_cosmetics_page_v2.jpg",

							"children" :
							(
								{
									"name" : "CostumeEquipmentSlot",
									"type" : "slot",

									"x" : 3,
									"y" : 3,

									"width" : 140,
									"height" : 196,

									"slot" : (
										{"index":11, "x":55, "y":70, "width":32, "height":64},
										{"index":12, "x":55, "y": 30, "width":32, "height":32},
										{"index":13, "x":105, "y": 95, "width":32, "height":32},
										{"index":14, "x":5, "y": 15, "width":32, "height":32},
										{"index":15, "x":105, "y":10, "width":32, "height":96},
										## Index 16 costume aura.
										{"index":17, "x":5, "y": 120, "width":32, "height":32},
										{"index":18, "x":55, "y": 145, "width":32, "height":32},
										{"index":20, "x":105, "y": 135, "width":32, "height":32},
									),
								},
							),
						},
					),
				},
			),
		},
	),
}
