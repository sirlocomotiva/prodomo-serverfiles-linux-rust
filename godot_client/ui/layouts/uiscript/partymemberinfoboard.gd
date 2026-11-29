# Converted from client/root/uiscript/partymemberinfoboard.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var ROOT: Variant = null
	var window: Variant = null
	ROOT = "d:/ymir work/ui/public/"
	window = {
		"name": "PartyMemeberInfoBoard",
		"x": 0,
		"y": 0,
		"width": 106,
		"height": 36,
		"children": [
			{
				"name": "StateButton",
				"type": "button",
				"x": 0,
				"y": 0,
				"default_image": "d:/ymir work/ui/game/windows/party_state_normal_01.sub",
				"over_image": "d:/ymir work/ui/game/windows/party_state_normal_02.sub",
				"down_image": "d:/ymir work/ui/game/windows/party_state_normal_03.sub",
			},
			{
				"name": "NameSlot",
				"type": "bar",
				"style": ["not_pick"],
				"x": 22,
				"y": 0,
				"width": 84,
				"height": 17,
				"color": 2566914048,
				"children": [
					{
						"name": "NamePrint",
						"type": "text",
						"x": 3,
						"y": 2,
						"text": uiScriptLocale.Get("PARTY_MEMBER_INFO_NAME"),
					},
				],
			},
			{
				"name": "Gauge",
				"type": "gauge",
				"style": ["not_pick"],
				"x": 22,
				"y": 17,
				"width": 84,
				"color": "red",
			},
			{
				"name": "ExperienceImage",
				"type": "image",
				"x": 22,
				"y": 24,
				"image": "d:/ymir work/ui/game/windows/party_affect_experience.sub",
			},
			{
				"name": "AttackerImage",
				"type": "image",
				"x": 34,
				"y": 24,
				"image": "d:/ymir work/ui/game/windows/party_affect_attackgrade.sub",
			},
			{
				"name": "DefenderImage",
				"type": "image",
				"x": 46,
				"y": 24,
				"image": "d:/ymir work/ui/game/windows/party_affect_defencegrade.sub",
			},
			{
				"name": "BufferImage",
				"type": "image",
				"x": 34,
				"y": 24,
				"image": "d:/ymir work/ui/game/windows/party_affect_attackgrade.sub",
			},
			{
				"name": "SkillMasterImage",
				"type": "image",
				"x": 46,
				"y": 24,
				"image": "d:/ymir work/ui/game/windows/party_affect_attackgrade.sub",
			},
			{
				"name": "TimeBonusImage",
				"type": "image",
				"x": 58,
				"y": 24,
				"image": "d:/ymir work/ui/game/windows/party_affect_timebonus.sub",
			},
			{
				"name": "RegenBonus",
				"type": "image",
				"x": 70,
				"y": 24,
				"image": "d:/ymir work/ui/game/windows/party_affect_regenbonus.sub",
			},
			{
				"name": "IncreaseArea150",
				"type": "image",
				"x": 82,
				"y": 24,
				"image": "d:/ymir work/ui/game/windows/party_affect_increasearea_150.sub",
			},
			{
				"name": "IncreaseArea200",
				"type": "image",
				"x": 94,
				"y": 24,
				"image": "d:/ymir work/ui/game/windows/party_affect_increasearea_200.sub",
			},
		],
	}
	return window if window is Dictionary else {}
