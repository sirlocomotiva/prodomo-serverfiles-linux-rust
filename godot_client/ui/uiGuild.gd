class_name uiGuild
## Port of `client/root/uiguild.py` (godot_client/PORTING.md).

static var DISABLE_GUILD_SKILL = false # uiguild.py:24
static var DISABLE_DECLARE_WAR = false # uiguild.py:25

const MATERIAL_STONE_INDEX = 0 # uiguild.py:37
const MATERIAL_LOG_INDEX = 1 # uiguild.py:38
const MATERIAL_PLYWOOD_INDEX = 2 # uiguild.py:39

const MATERIAL_STONE_ID = 90010 # uiguild.py:41
const MATERIAL_LOG_ID = 90011 # uiguild.py:42
const MATERIAL_PLYWOOD_ID = 90012 # uiguild.py:43

static var BUILDING_DATA_LIST = [] # uiguild.py:46

const DeclareGuildWarDialog = preload("res://ui/uiGuild/declare_guild_war_dialog.gd") # uiguild.py:55
const AcceptGuildWarDialog = preload("res://ui/uiGuild/accept_guild_war_dialog.gd") # uiguild.py:225
const GuildWarScoreBoard = preload("res://ui/uiGuild/guild_war_score_board.gd") # uiguild.py:388
const MouseReflector = preload("res://ui/uiGuild/mouse_reflector.gd") # uiguild.py:482
const EditableTextSlot = preload("res://ui/uiGuild/editable_text_slot.gd") # uiguild.py:506
const CheckBox_ = preload("res://ui/uiGuild/check_box.gd") # uiguild.py:558 (`CheckBox` is a Godot class)
const ChangeGradeNameDialog = preload("res://ui/uiGuild/change_grade_name_dialog.gd") # uiguild.py:613
const CommentSlot = preload("res://ui/uiGuild/comment_slot.gd") # uiguild.py:639
const GuildWindow = preload("res://ui/uiGuild/guild_window.gd") # uiguild.py:696
const BuildGuildBuildingWindow = preload("res://ui/uiGuild/build_guild_building_window.gd") # uiguild.py:2034


# uiguild.py:27 NumberToMoneyString
static func NumberToMoneyString(n):
	if localeInfo.IsEUROPE() and app.GetLocalePath() != "locale/br":
		var val = int(n)
		if val <= 0:
			return "0"
		var s = str(val)
		var out = ""
		var rem = len(s) % 3
		for i in range(len(s)):
			if i > 0 and (i - rem) % 3 == 0:
				out += ","
			out += s[i]
		return out
	return localeInfo.NumberToMoneyString(n)


# uiguild.py:48 GetGVGKey
static func GetGVGKey(srcGuildID, dstGuildID):
	var minID = min(srcGuildID, dstGuildID)
	var maxID = max(srcGuildID, dstGuildID)
	return minID * 1000 + maxID


# uiguild.py:52 unsigned32
static func unsigned32(n):
	return int(n) & 0xFFFFFFFF
