## Port of the "nonplayer" module (source/UserInterface/PythonNonPlayerModule.cpp).
class_name nonplayer
extends nonplayer_constants


# PythonNonPlayerModule.cpp:7 nonplayerGetEventType
static func GetEventType(iVirtualNumber: int) -> int:
	return CPythonNonPlayer.Instance().GetEventType(iVirtualNumber)


# PythonNonPlayerModule.cpp:18 nonplayerGetEventTypeByVID
static func GetEventTypeByVID(iVirtualID: int) -> int:
	return CPythonNonPlayer.Instance().GetEventTypeByVID(iVirtualID)


# PythonNonPlayerModule.cpp:29 nonplayerGetLevelByVID
static func GetLevelByVID(iVirtualID: int) -> int:
	var np := CPythonNonPlayer.Instance()
	var vnum := np._GetVnumByVID(iVirtualID)
	if vnum < 0:
		return -1
	var pMobTable := np.GetTable(vnum)
	if pMobTable.is_empty():
		return -1
	return int(floor(float(pMobTable.get("level", 0)) + 0.5))


# PythonNonPlayerModule.cpp:50 nonplayerGetGradeByVID
static func GetGradeByVID(iVirtualID: int) -> int:
	var np := CPythonNonPlayer.Instance()
	var vnum := np._GetVnumByVID(iVirtualID)
	if vnum < 0:
		return -1
	var pMobTable := np.GetTable(vnum)
	if pMobTable.is_empty():
		return -1
	return int(pMobTable.get("rank", 0))


# PythonNonPlayerModule.cpp:70 nonplayerGetMonsterName
static func GetMonsterName(iVNum: int) -> String:
	return CPythonNonPlayer.Instance().GetMonsterName(iVNum)


# PythonNonPlayerModule.cpp:80 nonplayerLoadNonPlayerData
static func LoadNonPlayerData(szFileName: String) -> void:
	CPythonNonPlayer.Instance().LoadNonPlayerData(szFileName)


# PythonNonPlayerModule.cpp:91 nonplayerGetMonsterMaxHP
static func GetMonsterMaxHP(race: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterMaxHP(race)


# PythonNonPlayerModule.cpp:102 nonplayerGetRaceNumByVID
static func GetRaceNumByVID(iVirtualID: int) -> int:
	var np := CPythonNonPlayer.Instance()
	var vnum := np._GetVnumByVID(iVirtualID)
	if vnum < 0:
		return -1
	var pMobTable := np.GetTable(vnum)
	if pMobTable.is_empty():
		return -1
	return int(pMobTable.get("vnum", -1))


# PythonNonPlayerModule.cpp:121 nonplayerGetMonsterRaceFlag
static func GetMonsterRaceFlag(race: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterRaceFlag(race)


# PythonNonPlayerModule.cpp:132 nonplayerGetMonsterLevel
static func GetMonsterLevel(race: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterLevel(race)


# PythonNonPlayerModule.cpp:143 nonplayerGetMonsterDamage
static func GetMonsterDamage(race: int) -> Array:
	var np := CPythonNonPlayer.Instance()
	return [np.GetMonsterDamage1(race), np.GetMonsterDamage2(race)]


# PythonNonPlayerModule.cpp:157 nonplayerGetMonsterExp
static func GetMonsterExp(race: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterExp(race)


# PythonNonPlayerModule.cpp:168 nonplayerGetMonsterGoldMin
static func GetMonsterGoldMin(race: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterGoldMin(race)


# PythonNonPlayerModule.cpp:179 nonplayerGetMonsterGoldMax
static func GetMonsterGoldMax(race: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterGoldMax(race)


# PythonNonPlayerModule.cpp:190 nonplayerGetMonsterRegenCycle
static func GetMonsterRegenCycle(race: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterRegenCycle(race)


# PythonNonPlayerModule.cpp:201 nonplayerGetMonsterRegenPercent
static func GetMonsterRegenPercent(race: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterRegenPercent(race)


# PythonNonPlayerModule.cpp:212 nonplayerGetMonsterResistsPercent
static func GetMonsterResistsPercent(race: int, pos: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterResistsValues(race, pos)


# PythonNonPlayerModule.cpp:226 nonplayerGetMonsterDamageMultiply
static func GetMonsterDamageMultiply(race: int) -> float:
	return CPythonNonPlayer.Instance().GetMonsterDamageMultiply(race)


# PythonNonPlayerModule.cpp:237 nonplayerGetMonsterST
static func GetMonsterST(race: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterST(race)


# PythonNonPlayerModule.cpp:248 nonplayerGetMonsterDX
static func GetMonsterDX(race: int) -> int:
	return CPythonNonPlayer.Instance().GetMonsterDX(race)


# PythonNonPlayerModule.cpp:259 nonplayerIsMonsterStone
static func IsMonsterStone(race: int) -> int:
	return 1 if CPythonNonPlayer.Instance().IsMonsterStone(race) else 0
