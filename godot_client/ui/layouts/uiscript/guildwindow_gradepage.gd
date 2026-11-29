# Converted from client/root/uiscript/guildwindow_gradepage.py to pure GDScript (ADR-0011).
extends RefCounted

@warning_ignore("unused_parameter", "shadowed_global_identifier")
static func build(SCREEN_WIDTH: int, SCREEN_HEIGHT: int, PLAYER_NAME_MAX_LEN: int, DRAGON_SOUL_EQUIPMENT_SLOT_START: int, LOCALE_PATH: String) -> Dictionary:
	var window: Variant = null
	window = {
		"name": "GuildWindow_BoardPage",
		"x": 8,
		"y": 30,
		"width": 500,
		"height": 298,
		"children": [
			{
				"name": "GradeNumber",
				"type": "text",
				"x": 21,
				"y": 5,
				"text": uiScriptLocale.Get("GUILD_GRADE_NUM"),
			},
			{
				"name": "GradeName",
				"type": "text",
				"x": 76,
				"y": 5,
				"text": uiScriptLocale.Get("GUILD_GRADE_RANK"),
			},
			{
				"name": "InviteAuthority",
				"type": "text",
				"x": 126,
				"y": 5,
				"text": uiScriptLocale.Get("GUILD_GRADE_PERMISSION_JOIN"),
			},
			{
				"name": "DriveOutAuthority",
				"type": "text",
				"x": 183,
				"y": 5,
				"text": uiScriptLocale.Get("GUILD_GRADE_PERMISSION_DELETE"),
			},
			{
				"name": "NoticeAuthority",
				"type": "text",
				"x": 240,
				"y": 5,
				"text": uiScriptLocale.Get("GUILD_GRADE_PERMISSION_NOTICE"),
			},
			{
				"name": "SkillAuthority",
				"type": "text",
				"x": 297,
				"y": 5,
				"text": uiScriptLocale.Get("GUILD_GRADE_PERMISSION_SKILL"),
			},
		],
	}
	return window if window is Dictionary else {}
