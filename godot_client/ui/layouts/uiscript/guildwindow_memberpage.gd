# Converted from client/root/uiscript/guildwindow_memberpage.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "GuildWindow_MemberPage",
		"x": 8,
		"y": 30,
		"width": 360,
		"height": 298,
		"children": [
			{
				"name": "ScrollBar",
				"type": "scrollbar",
				"x": 341,
				"y": 20,
				"scrollbar_type": "normal",
				"size": 270,
			},
			{
				"name": "IndexName",
				"type": "text",
				"x": 43,
				"y": 8,
				"text": uiScriptLocale.Get("GUILD_MEMBER_NAME"),
			},
			{
				"name": "IndexGrade",
				"type": "text",
				"x": 119,
				"y": 8,
				"text": uiScriptLocale.Get("GUILD_MEMBER_RANK"),
			},
			{
				"name": "IndexJob",
				"type": "text",
				"x": 177,
				"y": 8,
				"text": uiScriptLocale.Get("GUILD_MEMBER_JOB"),
			},
			{
				"name": "IndexLevel",
				"type": "text",
				"x": 217,
				"y": 8,
				"text": uiScriptLocale.Get("GUILD_MEMBER_LEVEL"),
			},
			{
				"name": "IndexOffer",
				"type": "text",
				"x": 251,
				"y": 8,
				"text": uiScriptLocale.Get("GUILD_MEMBER_SPECIFIC_GRAVITY"),
			},
			{
				"name": "IndexGeneral",
				"type": "text",
				"x": 304,
				"y": 8,
				"text": uiScriptLocale.Get("GUILD_MEMBER_KNIGHT"),
			},
		],
	}
	return window if window is Dictionary else {}
