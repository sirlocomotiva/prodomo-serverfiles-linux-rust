# Port of CPythonGuild (client/source/UserInterface/PythonGuild.h/.cpp) + MarkManager helpers
class_name CPythonGuild
extends RefCounted

# PythonGuild.h:8
const GUILD_SKILL_MAX_NUM := 12
const ENEMY_GUILD_SLOT_MAX_COUNT := 6

# MarkImage.h:69 / MarkManager.h
const MARK_TOTAL_COUNT := 1280
const MAX_IMAGE_COUNT := 5
const INVALID_MARK_ID := 0xFFFFFFFF

# Locale.cpp:111 INTERNATIONAL_GUILDEXP_LIST
const GUILD_LEVEL_MAX := 20
const INTERNATIONAL_GUILDEXP_LIST: Array[int] = [
	0, 6000, 18000, 36000, 64000, 94000, 130000, 172000, 220000, 274000,
	334000, 400000, 600000, 840000, 1120000, 1440000, 1800000, 2600000,
	3200000, 4000000, 16800000,
]

static var _instance: CPythonGuild
static var _player_override: Object = null

var m_GuildInfo: Dictionary = {}
# Dictionary<int gradeNumber, Dictionary {byAuthorityFlag, strName}>
var m_GradeDataMap: Dictionary = {}
# Array<Dictionary {dwPID, strName, byGrade, byJob, byLevel, byGeneralFlag, dwOffer}>
var m_GuildMemberDataVector: Array = []
# Array<Dictionary {dwCommentID, strName, strComment}>
var m_GuildBoardCommentVector: Array = []
var m_GuildSkillData: Dictionary = {}
# Dictionary<int dwID, String strName>
var m_GuildNameMap: Dictionary = {}
var m_adwEnemyGuildID: Array[int] = []

var m_dwMemberLevelSummary: int = 0
var m_dwMemberLevelAverage: int = 0
var m_dwMemberExperienceSummary: int = 0
var m_bGuildEnable: bool = false
var m_ppyGuildBuildingList: Variant = null

# PythonGuild.cpp:6 g_GuildSkillSlotToIndexMap
var m_GuildSkillSlotToIndexMap: Dictionary = {}

# MarkManager.cpp state
var m_markPathPrefix: String = "0"
var m_mapGID_MarkID: Dictionary = {}


static func Instance() -> CPythonGuild:
	if _instance == null:
		_instance = CPythonGuild.new()
	return _instance


static func _get_player() -> Object:
	if _player_override != null:
		return _player_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_player.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


# Locale.cpp:75 LocaleService_GetLastExp
static func GetLastExp(level: int) -> int:
	# Defect: Locale.cpp:135 checked (level < 0 && level >= GUILD_LEVEL_MAX), always false.
	if level < 0 or level > GUILD_LEVEL_MAX:
		return 0
	return INTERNATIONAL_GUILDEXP_LIST[level]


# PythonGuild.cpp:370 CPythonGuild::CPythonGuild
func _init() -> void:
	__Initialize()


# PythonGuild.cpp:351 CPythonGuild::__Initialize
func __Initialize() -> void:
	m_GuildInfo = {
		"dwGuildID": 0,
		"szGuildName": "",
		"dwMasterPID": 0,
		"dwGuildLevel": 0,
		"dwCurrentExperience": 0,
		"dwCurrentMemberCount": 0,
		"dwMaxMemberCount": 0,
		"dwGuildMoney": 0,
		"bHasLand": false,
	}
	var skill_levels: Array[int] = []
	skill_levels.resize(GUILD_SKILL_MAX_NUM)
	skill_levels.fill(0)
	m_GuildSkillData = {
		"bySkillPoint": 0,
		"bySkillLevel": skill_levels,
		"wGuildPoint": 0,
		"wMaxGuildPoint": 0,
	}
	m_adwEnemyGuildID.clear()
	m_adwEnemyGuildID.resize(ENEMY_GUILD_SLOT_MAX_COUNT)
	m_adwEnemyGuildID.fill(0)
	m_GradeDataMap.clear()
	m_GuildMemberDataVector.clear()
	m_GuildBoardCommentVector.clear()
	m_dwMemberLevelSummary = 0
	m_dwMemberLevelAverage = 0
	m_dwMemberExperienceSummary = 0
	m_bGuildEnable = false
	m_GuildNameMap.clear()
	m_ppyGuildBuildingList = null


# PythonGuild.cpp:365 CPythonGuild::Destroy
func Destroy() -> void:
	__Initialize()
	m_GuildSkillSlotToIndexMap.clear()


# PythonGuild.cpp:8 CPythonGuild::EnableGuild
func EnableGuild() -> void:
	m_bGuildEnable = true


# PythonGuild.cpp:13 CPythonGuild::SetGuildMoney
func SetGuildMoney(dwMoney: int) -> void:
	m_GuildInfo["dwGuildMoney"] = dwMoney


# PythonGuild.cpp:18 CPythonGuild::SetGuildEXP
func SetGuildEXP(byLevel: int, dwEXP: int) -> void:
	m_GuildInfo["dwGuildLevel"] = byLevel
	m_GuildInfo["dwCurrentExperience"] = dwEXP


# PythonGuild.cpp:24 CPythonGuild::SetGradeData
func SetGradeData(byGradeNumber: int, byAuthorityFlag: int, strName: String) -> void:
	m_GradeDataMap[byGradeNumber] = {
		"byAuthorityFlag": byAuthorityFlag,
		"strName": strName,
	}


# PythonGuild.cpp:29 CPythonGuild::SetGradeName
func SetGradeName(byGradeNumber: int, c_szName: String) -> void:
	if not __IsGradeData(byGradeNumber):
		return
	var grade: Dictionary = m_GradeDataMap[byGradeNumber]
	grade["strName"] = c_szName


# PythonGuild.cpp:38 CPythonGuild::SetGradeAuthority
func SetGradeAuthority(byGradeNumber: int, byAuthority: int) -> void:
	if not __IsGradeData(byGradeNumber):
		return
	var grade: Dictionary = m_GradeDataMap[byGradeNumber]
	grade["byAuthorityFlag"] = byAuthority


# PythonGuild.cpp:47 CPythonGuild::ClearComment
func ClearComment() -> void:
	m_GuildBoardCommentVector.clear()


# PythonGuild.cpp:52 CPythonGuild::RegisterComment
func RegisterComment(dwCommentID: int, c_szName: String, c_szComment: String) -> void:
	if c_szComment.is_empty():
		return
	m_GuildBoardCommentVector.append({
		"dwCommentID": dwCommentID,
		"strName": c_szName,
		"strComment": c_szComment,
	})


# PythonGuild.cpp:65 CPythonGuild::RegisterMember
func RegisterMember(member_data: Dictionary) -> void:
	var pid: int = int(member_data.get("dwPID", 0))
	var existing: Variant = GetMemberDataPtrByPID(pid)
	if existing != null:
		var d: Dictionary = existing
		d["byGeneralFlag"] = int(member_data.get("byGeneralFlag", 0))
		d["byGrade"] = int(member_data.get("byGrade", 0))
		d["byLevel"] = int(member_data.get("byLevel", 0))
		d["dwOffer"] = int(member_data.get("dwOffer", 0))
	else:
		m_GuildMemberDataVector.append({
			"dwPID": pid,
			"strName": str(member_data.get("strName", "")),
			"byGrade": int(member_data.get("byGrade", 0)),
			"byJob": int(member_data.get("byJob", 0)),
			"byLevel": int(member_data.get("byLevel", 0)),
			"byGeneralFlag": int(member_data.get("byGeneralFlag", 0)),
			"dwOffer": int(member_data.get("dwOffer", 0)),
		})
	__CalculateLevelAverage()
	__SortMember()


# PythonGuild.cpp:105 CPythonGuild::ChangeGuildMemberGrade
func ChangeGuildMemberGrade(dwPID: int, byGrade: int) -> void:
	var existing: Variant = GetMemberDataPtrByPID(dwPID)
	if existing == null:
		return
	var d: Dictionary = existing
	d["byGrade"] = byGrade


# PythonGuild.cpp:114 CPythonGuild::ChangeGuildMemberGeneralFlag
func ChangeGuildMemberGeneralFlag(dwPID: int, byFlag: int) -> void:
	var existing: Variant = GetMemberDataPtrByPID(dwPID)
	if existing == null:
		return
	var d: Dictionary = existing
	d["byGeneralFlag"] = byFlag


# PythonGuild.cpp:123 CPythonGuild::RemoveMember
func RemoveMember(dwPID: int) -> void:
	for i in range(m_GuildMemberDataVector.size()):
		var m: Dictionary = m_GuildMemberDataVector[i]
		if int(m["dwPID"]) == dwPID:
			m_GuildMemberDataVector.remove_at(i)
			return


# PythonGuild.cpp:136 CPythonGuild::RegisterGuildName
func RegisterGuildName(dwID: int, c_szName: String) -> void:
	if not m_GuildNameMap.has(dwID):
		m_GuildNameMap[dwID] = c_szName


# PythonGuild.cpp:141 CPythonGuild::IsMainPlayer
func IsMainPlayer(dwPID: int) -> bool:
	var existing: Variant = GetMemberDataPtrByPID(dwPID)
	if existing == null:
		return false
	var plr: Object = _get_player()
	if plr == null or not plr.has_method("GetName"):
		return false
	var d: Dictionary = existing
	return str(d["strName"]) == str(plr.call("GetName"))


# PythonGuild.cpp:151 CPythonGuild::IsGuildEnable
func IsGuildEnable() -> bool:
	return m_bGuildEnable


# PythonGuild.cpp:156 CPythonGuild::GetGuildInfoRef
func GetGuildInfoRef() -> Dictionary:
	return m_GuildInfo


# PythonGuild.cpp:161 CPythonGuild::GetGradeDataPtr
func GetGradeDataPtr(dwGradeNumber: int) -> Variant:
	if not m_GradeDataMap.has(dwGradeNumber):
		return null
	return m_GradeDataMap[dwGradeNumber]


# PythonGuild.cpp:172 CPythonGuild::GetGuildBoardCommentVector
func GetGuildBoardCommentVector() -> Array:
	return m_GuildBoardCommentVector


# PythonGuild.cpp:177 CPythonGuild::GetMemberCount
func GetMemberCount() -> int:
	return m_GuildMemberDataVector.size()


# PythonGuild.cpp:182 CPythonGuild::GetMemberDataPtr
func GetMemberDataPtr(dwIndex: int) -> Variant:
	if dwIndex < 0 or dwIndex >= m_GuildMemberDataVector.size():
		return null
	return m_GuildMemberDataVector[dwIndex]


# PythonGuild.cpp:192 CPythonGuild::GetMemberDataPtrByPID
func GetMemberDataPtrByPID(dwPID: int) -> Variant:
	for m in m_GuildMemberDataVector:
		var d: Dictionary = m
		if int(d["dwPID"]) == dwPID:
			return d
	return null


# PythonGuild.cpp:206 CPythonGuild::GetMemberDataPtrByName
func GetMemberDataPtrByName(c_szName: String) -> Variant:
	for m in m_GuildMemberDataVector:
		var d: Dictionary = m
		if str(d["strName"]) == c_szName:
			return d
	return null


# PythonGuild.cpp:220 CPythonGuild::GetGuildMemberLevelSummary
func GetGuildMemberLevelSummary() -> int:
	return m_dwMemberLevelSummary


# PythonGuild.cpp:225 CPythonGuild::GetGuildMemberLevelAverage
func GetGuildMemberLevelAverage() -> int:
	return m_dwMemberLevelAverage


# PythonGuild.cpp:230 CPythonGuild::GetGuildExperienceSummary
func GetGuildExperienceSummary() -> int:
	return m_dwMemberExperienceSummary


# PythonGuild.cpp:235 CPythonGuild::GetGuildSkillDataRef
func GetGuildSkillDataRef() -> Dictionary:
	return m_GuildSkillData


# PythonGuild.cpp:240 CPythonGuild::GetGuildName
func GetGuildName(dwID: int, out_name: Variant = null) -> Variant:
	if not m_GuildNameMap.has(dwID):
		if out_name is Array:
			return false
		return null
	var s: String = str(m_GuildNameMap[dwID])
	if out_name is Array:
		if (out_name as Array).is_empty():
			(out_name as Array).append(s)
		else:
			(out_name as Array)[0] = s
		return true
	return s


func SetGuildInfo(info: Dictionary) -> void:
	var gid: int = int(info.get("guild_id", 0))
	var raw_name: Variant = info.get("name", PackedByteArray())
	var gname: String = Packet.CString(raw_name) if raw_name is PackedByteArray else str(raw_name)
	m_GuildInfo["dwGuildID"] = gid
	m_GuildInfo["szGuildName"] = gname
	m_GuildInfo["dwMasterPID"] = int(info.get("master_pid", 0))
	m_GuildInfo["dwGuildLevel"] = int(info.get("level", 0))
	m_GuildInfo["dwCurrentExperience"] = int(info.get("exp", 0))
	m_GuildInfo["dwCurrentMemberCount"] = int(info.get("member_count", 0))
	m_GuildInfo["dwMaxMemberCount"] = int(info.get("max_member_count", 0))
	m_GuildInfo["dwGuildMoney"] = int(info.get("gold", 0))
	m_GuildInfo["bHasLand"] = int(info.get("hasLand", 0)) != 0
	if gid != 0 and not gname.is_empty():
		RegisterGuildName(gid, gname)
	EnableGuild()


func SetSkillInfo(body: PackedByteArray) -> void:
	if body.size() < 17:
		return
	m_GuildSkillData["bySkillPoint"] = int(body[0])
	var levels: Array[int] = m_GuildSkillData["bySkillLevel"]
	for i in range(GUILD_SKILL_MAX_NUM):
		levels[i] = int(body[1 + i])
	m_GuildSkillData["wGuildPoint"] = body.decode_u16(13)
	m_GuildSkillData["wMaxGuildPoint"] = body.decode_u16(15)


func ChangeGuildMemberOnline(dwPID: int, isOnline: int) -> void:
	var member: Variant = GetMemberDataPtrByPID(dwPID)
	if member == null:
		return
	var d: Dictionary = member
	var member_name: String = str(d.get("strName", ""))
	if member_name.is_empty():
		return
	var plr: Object = _get_player()
	if plr != null and plr.has_method("GetName") and member_name == str(plr.call("GetName")):
		return
	if isOnline != 0:
		CPythonMessenger.Instance().LoginGuildMember(member_name)
	else:
		CPythonMessenger.Instance().LogoutGuildMember(member_name)


func OnGuildWar(war: Dictionary) -> void:
	var opp: int = int(war.get("dwGuildOpp", 0))
	var state: int = int(war.get("bWarState", 0))
	if state != 0:
		StartGuildWar(opp)
	else:
		EndGuildWar(opp)

# PythonGuild.cpp:250 CPythonGuild::GetGuildID
func GetGuildID() -> int:
	return int(m_GuildInfo["dwGuildID"])


# PythonGuild.cpp:255 CPythonGuild::HasGuildLand
func HasGuildLand() -> bool:
	return bool(m_GuildInfo["bHasLand"])


# PythonGuild.cpp:260 CPythonGuild::StartGuildWar
func StartGuildWar(dwEnemyGuildID: int) -> void:
	for i in range(ENEMY_GUILD_SLOT_MAX_COUNT):
		if m_adwEnemyGuildID[i] == dwEnemyGuildID:
			return
	for i in range(ENEMY_GUILD_SLOT_MAX_COUNT):
		if m_adwEnemyGuildID[i] == 0:
			m_adwEnemyGuildID[i] = dwEnemyGuildID
			break


# PythonGuild.cpp:276 CPythonGuild::EndGuildWar
func EndGuildWar(dwEnemyGuildID: int) -> void:
	for i in range(ENEMY_GUILD_SLOT_MAX_COUNT):
		if m_adwEnemyGuildID[i] == dwEnemyGuildID:
			m_adwEnemyGuildID[i] = 0


# PythonGuild.cpp:283 CPythonGuild::GetEnemyGuildID
func GetEnemyGuildID(dwIndex: int) -> int:
	if dwIndex < 0 or dwIndex >= ENEMY_GUILD_SLOT_MAX_COUNT:
		return 0
	return m_adwEnemyGuildID[dwIndex]


# PythonGuild.cpp:291 CPythonGuild::IsDoingGuildWar
func IsDoingGuildWar() -> bool:
	for i in range(ENEMY_GUILD_SLOT_MAX_COUNT):
		if m_adwEnemyGuildID[i] != 0:
			return true
	return false


# PythonGuild.h:106 CPythonGuild::SetGuildBuildingList
func SetGuildBuildingList(ppyAppendingList: Variant) -> void:
	m_ppyGuildBuildingList = ppyAppendingList


# PythonGuild.h:107 CPythonGuild::GetGuildBuildingList
func GetGuildBuildingList() -> Variant:
	return m_ppyGuildBuildingList


# PythonGuild.cpp:302 CPythonGuild::__CalculateLevelAverage
func __CalculateLevelAverage() -> void:
	m_dwMemberLevelSummary = 0
	m_dwMemberLevelAverage = 0
	m_dwMemberExperienceSummary = 0
	if m_GuildMemberDataVector.is_empty():
		return
	for m in m_GuildMemberDataVector:
		var d: Dictionary = m
		m_dwMemberLevelSummary += int(d["byLevel"])
		m_dwMemberExperienceSummary += int(d["dwOffer"])
	@warning_ignore("integer_division")
	m_dwMemberLevelAverage = m_dwMemberLevelSummary / m_GuildMemberDataVector.size()


# PythonGuild.cpp:337 CPythonGuild::__SortMember
func __SortMember() -> void:
	m_GuildMemberDataVector.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return int(a["byGrade"]) < int(b["byGrade"])
	)


# PythonGuild.cpp:342 CPythonGuild::__IsGradeData
func __IsGradeData(byGradeNumber: int) -> bool:
	return m_GradeDataMap.has(byGradeNumber)


# PythonGuild.cpp:562 g_GuildSkillSlotToIndexMap helpers
func SetSkillIndex(iSlotIndex: int, iSkillIndex: int) -> void:
	if not m_GuildSkillSlotToIndexMap.has(iSlotIndex):
		m_GuildSkillSlotToIndexMap[iSlotIndex] = iSkillIndex


func GetSkillIndex(iSlotIndex: int) -> int:
	if not m_GuildSkillSlotToIndexMap.has(iSlotIndex):
		return 0
	return int(m_GuildSkillSlotToIndexMap[iSlotIndex])


# MarkManager.cpp:51 CGuildMarkManager::SetMarkPathPrefix
func SetMarkPathPrefix(prefix: String) -> void:
	m_markPathPrefix = prefix


func RegisterMarkID(guild_id: int, mark_id: int) -> void:
	m_mapGID_MarkID[guild_id] = mark_id


# MarkManager.cpp:165 CGuildMarkManager::GetMarkID
func GuildIDToMarkID(guild_id: int) -> int:
	if not m_mapGID_MarkID.has(guild_id):
		return INVALID_MARK_ID
	return int(m_mapGID_MarkID[guild_id])


# MarkManager.cpp:41 CGuildMarkManager::GetMarkImageFilename
func GetMarkImageFilenameByMarkID(mark_id: int) -> String:
	if mark_id < 0:
		return ""
	@warning_ignore("integer_division")
	var img_idx: int = mark_id / MARK_TOTAL_COUNT
	if img_idx >= MAX_IMAGE_COUNT:
		return ""
	return "mark/%s_%d.tga" % [m_markPathPrefix, img_idx]


# PythonGuild.cpp:726 guildGetMarkIndexByMarkID
func GetMarkIndexByMarkID(mark_id: int) -> int:
	if mark_id < 0:
		return 0
	return mark_id % MARK_TOTAL_COUNT
