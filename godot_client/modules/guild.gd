## Port of the "guild" module (source/UserInterface/PythonGuild.cpp:741).
class_name guild
extends guild_constants


# PythonGuild.cpp:382 guildIsGuildEnable
static func IsGuildEnable() -> int:
	return 1 if CPythonGuild.Instance().IsGuildEnable() else 0


# PythonGuild.cpp:704 guildGuildIDToMarkID
static func GuildIDToMarkID(guild_id: int) -> int:
	return CPythonGuild.Instance().GuildIDToMarkID(guild_id)


# PythonGuild.cpp:714 guildGetMarkImageFilenameByMarkID
static func GetMarkImageFilenameByMarkID(markID: int) -> String:
	return CPythonGuild.Instance().GetMarkImageFilenameByMarkID(markID)


# PythonGuild.cpp:726 guildGetMarkIndexByMarkID
static func GetMarkIndexByMarkID(markID: int) -> int:
	return CPythonGuild.Instance().GetMarkIndexByMarkID(markID)


# PythonGuild.cpp:387 guildGetGuildID
static func GetGuildID() -> int:
	return CPythonGuild.Instance().GetGuildID()


# PythonGuild.cpp:392 guildHasGuildLand
static func HasGuildLand() -> int:
	return 1 if CPythonGuild.Instance().HasGuildLand() else 0


# PythonGuild.cpp:397 guildGetGuildName
static func GetGuildName(iGuildID: Variant = null) -> String:
	if iGuildID == null:
		var info: Dictionary = CPythonGuild.Instance().GetGuildInfoRef()
		return str(info["szGuildName"])
	var found: Variant = CPythonGuild.Instance().GetGuildName(int(iGuildID))
	if found == null:
		return "Noname"
	return str(found)


# PythonGuild.cpp:412 guildGetGuildMasterName
static func GetGuildMasterName() -> String:
	var info: Dictionary = CPythonGuild.Instance().GetGuildInfoRef()
	var data: Variant = CPythonGuild.Instance().GetMemberDataPtrByPID(int(info["dwMasterPID"]))
	if data == null:
		return "Noname"
	var d: Dictionary = data
	return str(d["strName"])


# PythonGuild.cpp:423 guildGetEnemyGuildName
static func GetEnemyGuildName(iIndex: int) -> String:
	var enemy_id: int = CPythonGuild.Instance().GetEnemyGuildID(iIndex)
	var found: Variant = CPythonGuild.Instance().GetGuildName(enemy_id)
	if found == null:
		return ""
	return str(found)


# PythonGuild.cpp:438 guildGetGuildMoney
static func GetGuildMoney() -> int:
	var info: Dictionary = CPythonGuild.Instance().GetGuildInfoRef()
	return int(info["dwGuildMoney"])


# PythonGuild.cpp:444 guildGetGuildBoardCommentCount
static func GetGuildBoardCommentCount() -> int:
	return CPythonGuild.Instance().GetGuildBoardCommentVector().size()


# PythonGuild.cpp:450 guildGetGuildBoardCommentData
static func GetGuildBoardCommentData(iIndex: int) -> Array:
	var vec: Array = CPythonGuild.Instance().GetGuildBoardCommentVector()
	if iIndex < 0 or iIndex >= vec.size():
		return [0, "Noname", "Noname"]
	var d: Dictionary = vec[iIndex]
	return [int(d["dwCommentID"]), str(d["strName"]), str(d["strComment"])]


# PythonGuild.cpp:465 guildGetGuildLevel
static func GetGuildLevel() -> int:
	var info: Dictionary = CPythonGuild.Instance().GetGuildInfoRef()
	return int(info["dwGuildLevel"])


# PythonGuild.cpp:473 guildGetGuildExperience
static func GetGuildExperience() -> Array:
	var info: Dictionary = CPythonGuild.Instance().GetGuildInfoRef()
	var level: int = int(info["dwGuildLevel"])
	if level >= CPythonGuild.GUILD_LEVEL_MAX:
		return [0, 0]
	var cur_exp: int = int(info["dwCurrentExperience"])
	var last_exp: int = CPythonGuild.GetLastExp(level)
	return [cur_exp, last_exp - cur_exp]


# PythonGuild.cpp:486 guildGetGuildMemberCount
static func GetGuildMemberCount() -> Array:
	var info: Dictionary = CPythonGuild.Instance().GetGuildInfoRef()
	return [int(info["dwCurrentMemberCount"]), int(info["dwMaxMemberCount"])]


# PythonGuild.cpp:492 guildGetGuildMemberLevelSummary
static func GetGuildMemberLevelSummary() -> int:
	return CPythonGuild.Instance().GetGuildMemberLevelSummary()


# PythonGuild.cpp:497 guildGetGuildMemberLevelAverage
static func GetGuildMemberLevelAverage() -> int:
	return CPythonGuild.Instance().GetGuildMemberLevelAverage()


# PythonGuild.cpp:502 guildGetGuildExperienceSummary
static func GetGuildExperienceSummary() -> int:
	return CPythonGuild.Instance().GetGuildExperienceSummary()


# PythonGuild.cpp:507 guildGetGuildSkillPoint
static func GetGuildSkillPoint() -> int:
	var skill_data: Dictionary = CPythonGuild.Instance().GetGuildSkillDataRef()
	return int(skill_data["bySkillPoint"])


# PythonGuild.cpp:513 guildGetDragonPowerPoint
static func GetDragonPowerPoint() -> Array:
	var skill_data: Dictionary = CPythonGuild.Instance().GetGuildSkillDataRef()
	return [int(skill_data["wGuildPoint"]), int(skill_data["wMaxGuildPoint"])]


# PythonGuild.cpp:519 guildGetGuildSkillLevel
static func GetGuildSkillLevel(iSkillIndex: int) -> int:
	# Defect: PythonGuild.cpp:528 indexed bySkillLevel without bounds check.
	if iSkillIndex < 0 or iSkillIndex >= CPythonGuild.GUILD_SKILL_MAX_NUM:
		return 0
	var skill_data: Dictionary = CPythonGuild.Instance().GetGuildSkillDataRef()
	var levels: Array = skill_data["bySkillLevel"]
	return int(levels[iSkillIndex])


# PythonGuild.cpp:531 guildGetSkillLevel
static func GetSkillLevel(iSlotIndex: int) -> int:
	var inst: CPythonGuild = CPythonGuild.Instance()
	if not inst.m_GuildSkillSlotToIndexMap.has(iSlotIndex):
		return 0
	var dwSkillIndex: int = int(inst.m_GuildSkillSlotToIndexMap[iSlotIndex])
	if dwSkillIndex < 0 or dwSkillIndex >= CPythonGuild.GUILD_SKILL_MAX_NUM:
		return 0
	var skill_data: Dictionary = inst.GetGuildSkillDataRef()
	var levels: Array = skill_data["bySkillLevel"]
	return int(levels[dwSkillIndex])


# PythonGuild.cpp:549 guildGetSkillMaxLevelNew
static func GetSkillMaxLevelNew(iSlotIndex: int) -> int:
	return GetSkillLevel(iSlotIndex)


# PythonGuild.cpp:567 guildSetSkillIndex
static func SetSkillIndex(iSlotIndex: int, iSkillIndex: int) -> void:
	CPythonGuild.Instance().SetSkillIndex(iSlotIndex, iSkillIndex)


# PythonGuild.cpp:581 guildGetSkillIndex
static func GetSkillIndex(iSlotIndex: int) -> int:
	return CPythonGuild.Instance().GetSkillIndex(iSlotIndex)


# PythonGuild.cpp:597 guildGetGradeData
static func GetGradeData(iGradeNumber: int) -> Array:
	var data: Variant = CPythonGuild.Instance().GetGradeDataPtr(iGradeNumber)
	if data == null:
		return ["?", 0]
	var d: Dictionary = data
	return [str(d["strName"]), int(d["byAuthorityFlag"])]


# PythonGuild.cpp:610 guildGetGradeName
static func GetGradeName(iGradeNumber: int) -> String:
	var data: Variant = CPythonGuild.Instance().GetGradeDataPtr(iGradeNumber)
	if data == null:
		return "?"
	var d: Dictionary = data
	return str(d["strName"])


# PythonGuild.cpp:623 guildGetMemberCount
static func GetMemberCount() -> int:
	return CPythonGuild.Instance().GetMemberCount()


# PythonGuild.cpp:628 guildGetMemberData
static func GetMemberData(iIndex: int) -> Array:
	var data: Variant = CPythonGuild.Instance().GetMemberDataPtr(iIndex)
	if data == null:
		return [-1, "", 0, 0, 0, 0, 0]
	var d: Dictionary = data
	return [
		int(d["dwPID"]),
		str(d["strName"]),
		int(d["byGrade"]),
		int(d["byJob"]),
		int(d["byLevel"]),
		int(d["dwOffer"]),
		int(d["byGeneralFlag"]),
	]


# PythonGuild.cpp:641 guildMemberIndexToPID
static func MemberIndexToPID(iIndex: int) -> int:
	var data: Variant = CPythonGuild.Instance().GetMemberDataPtr(iIndex)
	if data == null:
		return -1
	var d: Dictionary = data
	return int(d["dwPID"])


# PythonGuild.cpp:654 guildIsMember
static func IsMember(iIndex: int) -> int:
	return 1 if CPythonGuild.Instance().GetMemberDataPtr(iIndex) != null else 0


# PythonGuild.cpp:668 guildIsMemberByName
static func IsMemberByName(szName: String) -> int:
	return 1 if CPythonGuild.Instance().GetMemberDataPtrByName(szName) != null else 0


# PythonGuild.cpp:682 guildMainPlayerHasAuthority
static func MainPlayerHasAuthority(iAuthority: int) -> int:
	var plr: Object = CPythonGuild._get_player()
	if plr == null or not plr.has_method("GetName"):
		return 0
	var main_name: String = str(plr.call("GetName"))
	var member_data: Variant = CPythonGuild.Instance().GetMemberDataPtrByName(main_name)
	if member_data == null:
		return 0
	var m: Dictionary = member_data
	var grade_data: Variant = CPythonGuild.Instance().GetGradeDataPtr(int(m["byGrade"]))
	if grade_data == null:
		return 0
	var g: Dictionary = grade_data
	return 1 if iAuthority == (int(g["byAuthorityFlag"]) & iAuthority) else 0


# PythonGuild.cpp:697 guildDestroy
static func Destroy() -> void:
	CPythonGuild.Instance().Destroy()


# PythonGuild.cpp:736 guildGetGuildBuildingList
static func GetGuildBuildingList() -> Variant:
	return CPythonGuild.Instance().GetGuildBuildingList()
