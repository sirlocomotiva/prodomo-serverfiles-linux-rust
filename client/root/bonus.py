import uiScriptLocale

QUEST_ICON_BACKGROUND = 'd:/ymir work/ui/game/quest/slot_base.sub'

SMALL_VALUE_FILE = "d:/ymir work/ui/public/Parameter_Slot_00.sub"
MIDDLE_VALUE_FILE = "d:/ymir work/ui/public/Parameter_Slot_01.sub"
LARGE_VALUE_FILE = "d:/ymir work/ui/public/Parameter_Slot_03.sub"
ICON_SLOT_FILE = "d:/ymir work/ui/public/Slot_Base.sub"
FACE_SLOT_FILE = "d:/ymir work/ui/game/windows/box_face.sub"

ROOT_PATH = "d:/ymir work/ui/public/"

TEMPORARY_X = +13
TEXT_TEMPORARY_X = -10
BUTTON_TEMPORARY_X = 5
PVP_X = -10

window = {
	"name" : "SystemOptionDialog",
	"style" : ("movable", "float",),

	"x" : 0,
	"y" : 0,

	"width" : 253,
	"height" : 340,

	"children" :
	(
		{
			"name" : "board",
			"type" : "board",

			"x" : 0,
			"y" : 24,

			"width" : 253,
			"height" : 340,

			"children" :
			(
				## Title
				{
					"name" : "titlebar",
					"type" : "titlebar",
					"style" : ("attach",),

					"x" : 8,
					"y" : 8,

					"width" : 238,
					"color" : "gray",

					"children" :
					(
						{ 
						"name":"titlename", "type":"text", "x":0, "y":3, 
						"horizontal_align":"center", "text_horizontal_align":"center",
						"text" : "Bonus List",
						},
					),
				},
				## Page Area
				{
					"name" : "Bonus_Page",
					"type" : "window",
					"style" : ("attach",),

					"x" : 0,
					"y" : 24,

					"width" : 270,
					"height" : 304,

					"children" :
					(
						{ "name":"Bonus_Bar_Difese", "type":"horizontalbar", "x":12, "y":11, "width":233, },
						{ "name":"Bonus_Bar_Text_Difese", "type":"text", "x":15, "y":13, "text":"Defence" },

						
						{ "name":"Difesa_spada", "type":"text", "x":10, "y":35, "text":"Sword:" },
						{
							"name":"Dif_spada", "type":"window", "x":75, "y":35, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Dif_spada_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Dif_spada_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
			
						{ "name":"Difesa_spadone", "type":"text", "x":10, "y":60, "text":"Two-Handed:" },
						{
							"name":"Dif_spada", "type":"window", "x":75, "y":60, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Dif_spadone_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Dif_spadone_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
					
						{ "name":"Difesa_pugnale", "type":"text", "x":10, "y":85, "text":"Dagger:" },
						{
							"name":"Dif_pugnale", "type":"window", "x":75, "y":85, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Dif_pugnale_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Dif_pugnale_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
			
						{ "name":"Resistenza_magia", "type":"text", "x":10, "y":110, "text":"Magic:" },
						{
							"name":"Res_magia", "type":"window", "x":75, "y":110, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Res_magia_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Res_magia_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
					
						{ "name":"Resistenza_freccia", "type":"text", "x":10, "y":135, "text":"Arrow:" },
						{
							"name":"Res_freccia", "type":"window", "x":75, "y":135, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Res_freccia_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Res_freccia_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
					
						{ "name":"Blocco", "type":"text", "x":135, "y":35, "text":"Poison:" },
						{
							"name":"Blocco", "type":"window", "x":190, "y":35, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Blocco_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Blocco_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
					
						{ "name":"Res_War", "type":"text", "x":135, "y":60, "text":"Warrior:" },
						{
							"name":"Res_war", "type":"window", "x":190, "y":60, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Res_war_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Res_war_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						
						{ "name":"Res_Sura", "type":"text", "x":135, "y":85, "text":"Sura:" },
						{
							"name":"Res_Sura", "type":"window", "x":190, "y":85, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Res_Sura_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Res_Sura_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
					
						{ "name":"Res_Ninja", "type":"text", "x":135, "y":110, "text":"Ninja:" },
						{
							"name":"Res_Ninja", "type":"window", "x":190, "y":110, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Res_Ninja_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Res_Ninja_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						
						{ "name":"Res_Shamy", "type":"text", "x":135, "y":135, "text":"Shaman:" },
						{
							"name":"Res_Shamy", "type":"window", "x":190, "y":135, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Res_Shamy_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Res_Shamy_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},

						{ "name":"Reaction_Bar", "type":"horizontalbar", "x":12, "y":158, "width":233, },
						{ "name":"Reaction_Bar_Text", "type":"text", "x":15, "y":160, "text":"Attack" },


						{ "name":"Vs_mezzi", "type":"text", "x":10, "y":180, "text":"Half Humans:" },
						{
							"name":"Mezziuomini", "type":"window", "x":75, "y":180, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Mezziuomini_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Mezziuomini_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						
						{ "name":"Danni_medi", "type":"text", "x":10, "y":205, "text":"Attack:" },
						{
							"name":"Danni_medi", "type":"window", "x":75, "y":205, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Danni_medi_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Danni_medi_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						{ "name":"Danni_abi", "type":"text", "x":10, "y":230, "text":"Magic Attack:" },
						{
							"name":"Danni_abi", "type":"window", "x":75, "y":230, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Danni_abi_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Danni_abi_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						{ "name":"Mostri", "type":"text", "x":10, "y":255, "text":"Monster:" },
						{
							"name":"Mostri", "type":"window", "x":75, "y":255, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Mostri_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Mostri_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						{ "name":"Vs_zombie", "type":"text", "x":10, "y":280, "text":"Undead:" },
						{
							"name":"Vs_zombie", "type":"window", "x":75, "y":280, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Vs_zombie_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Vs_zombie_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						
						{ "name":"Critici", "type":"text", "x":135, "y":180, "text":"Critical:" },
						{
							"name":"Critici", "type":"window", "x":190, "y":180, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Critici_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Critici_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						
						{ "name":"Trafiggenti", "type":"text", "x":135, "y":205, "text":"Piercing:" },
						{
							"name":"Trafiggenti", "type":"window", "x":190, "y":205, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Trafiggenti_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Trafiggenti_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						{ "name":"Rig_HP", "type":"text", "x":135, "y":230, "text":"HP Reg.:" },
						{
							"name":"Rig_HP", "type":"window", "x":190, "y":230, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Rig_HP_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Rig_HP_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						{ "name":"Rig_MP", "type":"text", "x":135, "y":255, "text":"SP Reg.:" },
						{
							"name":"Rig_MP", "type":"window", "x":190, "y":255, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Rig_MP_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Rig_MP_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
						{ "name":"Veleno", "type":"text", "x":135, "y":280, "text":"Poison:" },
						{
							"name":"Veleno", "type":"window", "x":190, "y":280, "width":50, "height":20, 
							"children" :
							(
								{ "name":"Veleno_Slot", "type":"image", "x":0, "y":0, "image":MIDDLE_VALUE_FILE },
								{ "name":"Veleno_Value", "type":"text", "x":26, "y":3, "text":"999", "r":1.0, "g":1.0, "b":1.0, "a":1.0, "text_horizontal_align":"center" },
							)
						},
					),
				},
			),
		},
	),
}
