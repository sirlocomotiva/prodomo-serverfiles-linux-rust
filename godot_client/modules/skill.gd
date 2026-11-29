## Port of the "skill" module (source/UserInterface/PythonSkill.cpp).
class_name skill
extends skill_constants


static func __BuildException(c_szFunc: String, c_szMsg: String = "bad arguments") -> Variant:
	push_error("skill.%s: %s" % [c_szFunc, c_szMsg])
	return null


# PythonSkill.cpp:1498 skillSetPathName
static func SetPathName(szPathName: String) -> void:
	CPythonSkill.Instance().SetPathName(szPathName)


# PythonSkill.cpp:1508 skillRegisterSkill
static func RegisterSkill(iSkillIndex: int, szFileName: String) -> void:
	var strFullFileName := CPythonSkill.Instance().GetPathName() + szFileName
	CPythonSkill.Instance().RegisterSkill(iSkillIndex, strFullFileName)


# PythonSkill.cpp:1527 skillLoadSkillData
# PythonSkill.cpp:1527 skillLoadSkillData: empty in Reference client (returns Py_BuildNone).
static func LoadSkillData() -> void:
	pass

# PythonSkill.cpp:1547 skillClearSkillData
static func ClearSkillData() -> void:
	CPythonSkill.Instance().Destroy()


# PythonSkill.cpp:1553 skillGetSkillName
static func GetSkillName(iSkillIndex: int, iSkillGrade: int = -1) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillName", "Failed to find skill by %d" % iSkillIndex)
	if iSkillGrade != -1 and iSkillGrade >= 0 and iSkillGrade < CPythonSkill.SKILL_GRADE_COUNT:
		return str(c_pSkillData.GradeData[iSkillGrade]["strName"])
	return c_pSkillData.strName


# PythonSkill.cpp:1575 skillGetSkillDescription
static func GetSkillDescription(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillDescription", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.strDescription


# PythonSkill.cpp:1588 skillGetSkillType
static func GetSkillType(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillType", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.byType


# PythonSkill.cpp:1601 skillGetSkillConditionDescriptionCount
static func GetSkillConditionDescriptionCount(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillConditionDescriptionCount", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.ConditionDataVector.size()


# PythonSkill.cpp:1614 skillGetSkillConditionDescription
static func GetSkillConditionDescription(iSkillIndex: int, iConditionIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillConditionDescription", "Failed to find skill by %d" % iSkillIndex)
	if iConditionIndex < 0 or iConditionIndex >= c_pSkillData.ConditionDataVector.size():
		return ""
	return str(c_pSkillData.ConditionDataVector[iConditionIndex])


# PythonSkill.cpp:1634 skillGetSkillAffectDescriptionCount
static func GetSkillAffectDescriptionCount(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillAffectDescriptionCount", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.AffectDataVector.size()


# PythonSkill.cpp:1647 skillGetSkillAffectDescription
static func GetSkillAffectDescription(iSkillIndex: int, iAffectIndex: int, fSkillPoint: float) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillAffectDescription", "Failed to find skill by %d" % iSkillIndex)
	var desc: Variant = c_pSkillData.GetAffectDescription(iAffectIndex, fSkillPoint)
	return "" if desc == null else str(desc)


# PythonSkill.cpp:1668 skillGetSkillCoolTime
static func GetSkillCoolTime(iSkillIndex: int, fSkillPoint: float) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillCoolTime", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.GetSkillCoolTime(fSkillPoint)


# PythonSkill.cpp:1685 skillGetSkillNeedSP
static func GetSkillNeedSP(iSkillIndex: int, fSkillPoint: float) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillNeedSP", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.GetNeedSP(fSkillPoint)


# PythonSkill.cpp:1702 skillGetSkillContinuationSP
static func GetSkillContinuationSP(iSkillIndex: int, fSkillPoint: float) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillContinuationSP", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.GetContinuationSP(fSkillPoint)


# PythonSkill.cpp:1719 skillGetSkillMaxLevel
static func GetSkillMaxLevel(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillMaxLevel", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.GetMaxLevel()


# PythonSkill.cpp:1732 skillGetSkillLevelUpPoint
static func GetSkillLevelUpPoint(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillLevelUpPoint", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.GetLevelUpPoint()


# PythonSkill.cpp:1745 skillGetSkillLevelLimit
static func GetSkillLevelLimit(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillLevelLimit", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.byLevelLimit


# PythonSkill.cpp:1758 skillIsSkillRequirement
static func IsSkillRequirement(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("IsSkillRequirement", "Failed to find skill by %d" % iSkillIndex)
	if c_pSkillData.isRequirement:
		var pRequireSkillData := CPythonSkill.Instance().GetSkillDataByName(c_pSkillData.strRequireSkillName)
		if pRequireSkillData != null:
			var dwRequireSkillSlotIndex := CPythonPlayer.Instance().FindSkillSlotIndexBySkillIndex(pRequireSkillData.dwSkillIndex)
			if dwRequireSkillSlotIndex >= 0:
				var iSkillGrade := CPythonPlayer.Instance().GetSkillGrade(dwRequireSkillSlotIndex)
				var iSkillLevel := CPythonPlayer.Instance().GetSkillLevel(dwRequireSkillSlotIndex)
				if iSkillGrade <= 0 and iSkillLevel < c_pSkillData.byRequireSkillLevel:
					return 1
	return 0


# PythonSkill.cpp:1785 skillGetSkillRequirementData
static func GetSkillRequirementData(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillRequirementData", "Failed to find skill by %d" % iSkillIndex)
	var pRequireSkillData := CPythonSkill.Instance().GetSkillDataByName(c_pSkillData.strRequireSkillName)
	if pRequireSkillData == null:
		return [0, "", 0]
	var iNeedSkillLevel := c_pSkillData.byRequireSkillLevel
	return [pRequireSkillData.dwSkillIndex, pRequireSkillData.strName, iNeedSkillLevel]


# PythonSkill.cpp:1803 skillGetSkillRequireStatCount
static func GetSkillRequireStatCount(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillRequireStatCount", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.RequireStatDataVector.size()


# PythonSkill.cpp:1816 skillGetSkillRequireStatData
static func GetSkillRequireStatData(iSkillIndex: int, iStatIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetSkillRequireStatData", "Failed to find skill by %d" % iSkillIndex)
	if iStatIndex < 0 or iStatIndex >= c_pSkillData.RequireStatDataVector.size():
		return [0, 0]
	var r: Dictionary = c_pSkillData.RequireStatDataVector[iStatIndex]
	return [int(r["byPoint"]), int(r["byLevel"])]


# PythonSkill.cpp:1837 skillCanLevelUpSkill
static func CanLevelUpSkill(iSkillIndex: int, iSkillLevel: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("CanLevelUpSkill", "Failed to find skill by %d" % iSkillIndex)
	if iSkillLevel >= c_pSkillData.GetMaxLevel():
		return 0
	if c_pSkillData.isRequirement:
		var pRequireSkillData := CPythonSkill.Instance().GetSkillDataByName(c_pSkillData.strRequireSkillName)
		if pRequireSkillData != null:
			var dwRequireSkillSlotIndex := CPythonPlayer.Instance().FindSkillSlotIndexBySkillIndex(pRequireSkillData.dwSkillIndex)
			if dwRequireSkillSlotIndex >= 0:
				var iSkillGrade := CPythonPlayer.Instance().GetSkillGrade(dwRequireSkillSlotIndex)
				var iCurLevel := CPythonPlayer.Instance().GetSkillLevel(dwRequireSkillSlotIndex)
				if iSkillGrade <= 0 and iCurLevel < c_pSkillData.byRequireSkillLevel:
					return 0
	for r: Dictionary in c_pSkillData.RequireStatDataVector:
		if CPythonPlayer.Instance().GetStatus(int(r["byPoint"])) < int(r["byLevel"]):
			return 0
	if (c_pSkillData.dwSkillAttribute & CPythonSkill.SKILL_ATTRIBUTE_CANNOT_LEVEL_UP) != 0:
		return 0
	return 1


# PythonSkill.cpp:1883 skillCheckRequirementSueccess
static func CheckRequirementSueccess(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("CheckRequirementSueccess", "Failed to find skill by %d" % iSkillIndex)
	if c_pSkillData.isRequirement:
		var pRequireSkillData := CPythonSkill.Instance().GetSkillDataByName(c_pSkillData.strRequireSkillName)
		if pRequireSkillData != null:
			var dwRequireSkillSlotIndex := CPythonPlayer.Instance().FindSkillSlotIndexBySkillIndex(pRequireSkillData.dwSkillIndex)
			if dwRequireSkillSlotIndex >= 0:
				var iSkillGrade := CPythonPlayer.Instance().GetSkillGrade(dwRequireSkillSlotIndex)
				var iSkillLevel := CPythonPlayer.Instance().GetSkillLevel(dwRequireSkillSlotIndex)
				if iSkillGrade <= 0 and iSkillLevel < c_pSkillData.byRequireSkillLevel:
					return 0
	return 1


# PythonSkill.cpp:1913 skillGetNeedCharacterLevel
static func GetNeedCharacterLevel(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetNeedCharacterLevel", "Failed to find skill by %d" % iSkillIndex)
	for r: Dictionary in c_pSkillData.RequireStatDataVector:
		if int(r["byPoint"]) == player_constants.LEVEL:
			return int(r["byLevel"])
	return 0


# PythonSkill.cpp:1935 skillIsToggleSkill
static func IsToggleSkill(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("IsToggleSkill", "Failed to find skill by %d" % iSkillIndex)
	return int(c_pSkillData.IsToggleSkill())


# PythonSkill.cpp:1948 skillIsUseHPSkill
static func IsUseHPSkill(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("IsUseHPSkill", "Failed to find skill by %d" % iSkillIndex)
	return int(c_pSkillData.IsUseHPSkill())


# PythonSkill.cpp:1961 skillIsStandingSkill
static func IsStandingSkill(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("IsStandingSkill", "Failed to find skill by %d" % iSkillIndex)
	return int(c_pSkillData.IsStandingSkill())


# PythonSkill.cpp:1974 skillCanUseSkill
static func CanUseSkill(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("CanUseSkill", "Failed to find skill by %d" % iSkillIndex)
	return int(c_pSkillData.IsCanUseSkill())


# PythonSkill.cpp:1987 skillIsLevelUpSkill
static func IsLevelUpSkill(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("IsLevelUpSkill", "Failed to find skill by %d" % iSkillIndex)
	return 1


# PythonSkill.cpp:2002 skillGetIconName
static func GetIconName(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetIconName", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.strIconFileName


# PythonSkill.cpp:2015 skillGetIconImage
static func GetIconImage(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return 0
	return c_pSkillData.pImage


# PythonSkill.cpp:2030 skillGetIconInstance
static func GetIconInstance(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetIconInstance", "Failed to find skill by %d" % iSkillIndex)
	if c_pSkillData.pImage == null:
		return null
	var pImageInstance := CGraphicImageInstance.New()
	pImageInstance.SetImagePointer(c_pSkillData.pImage)
	return pImageInstance


# PythonSkill.cpp:2046 skillGetIconImageNew
static func GetIconImageNew(iSkillIndex: int, iGradeIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return 0
	if iGradeIndex < 0 or iGradeIndex >= CPythonSkill.SKILL_GRADE_COUNT:
		return 0
	return c_pSkillData.GradeData[iGradeIndex]["pImage"]


# PythonSkill.cpp:2069 skillGetIconInstanceNew
static func GetIconInstanceNew(iSkillIndex: int, iGradeIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetIconInstanceNew", "Failed to find skill by %d" % iSkillIndex)
	if iGradeIndex < 0 or iGradeIndex >= CPythonSkill.SKILL_GRADE_COUNT:
		return null
	var img: CGraphicImage = c_pSkillData.GradeData[iGradeIndex]["pImage"]
	if img == null:
		return null
	var pImageInstance := CGraphicImageInstance.New()
	pImageInstance.SetImagePointer(img)
	return pImageInstance


# PythonSkill.cpp:2097 skillDeleteIconInstance
static func DeleteIconInstance(iHandle: Variant) -> void:
	if iHandle is CGraphicImageInstance:
		CGraphicImageInstance.Delete(iHandle)


# PythonSkill.cpp:2107 skillGetGradeData
static func GetGradeData(iSkillIndex: int, iGradeIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetGradeData", "Failed to find skill by %d" % iSkillIndex)
	if iGradeIndex < 0 or iGradeIndex >= CPythonSkill.SKILL_GRADE_COUNT:
		return __BuildException("GetGradeData", "Strange grade index")
	return str(c_pSkillData.GradeData[iGradeIndex]["strName"])


# PythonSkill.cpp:2127 skillGetNewAffectDataCount
static func GetNewAffectDataCount(iSkillIndex: int) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetNewAffectDataCount", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.AffectDataNewVector.size()


# PythonSkill.cpp:2140 skillGetNewAffectData
static func GetNewAffectData(iSkillIndex: int, iAffectIndex: int, fSkillLevel: float) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetNewAffectData", "Failed to find skill by %d" % iSkillIndex)
	if iAffectIndex < 0 or iAffectIndex >= c_pSkillData.AffectDataNewVector.size():
		return ["", 0.0, 0.0]
	var rAffectData: Dictionary = c_pSkillData.AffectDataNewVector[iAffectIndex]
	var poly := CPythonSkill.CPoly.new()
	poly.SetStr(str(rAffectData["strPointPoly"]))
	var fMinValue := c_pSkillData.ProcessFormula(poly, fSkillLevel, CPythonSkill.VALUE_TYPE_MIN)
	var fMaxValue := c_pSkillData.ProcessFormula(poly, fSkillLevel, CPythonSkill.VALUE_TYPE_MAX)
	return [str(rAffectData["strPointType"]), fMinValue, fMaxValue]


# PythonSkill.cpp:2173 skillGetDuration
static func GetDuration(iSkillIndex: int, fSkillLevel: float) -> Variant:
	var c_pSkillData := CPythonSkill.Instance().GetSkillData(iSkillIndex)
	if c_pSkillData == null:
		return __BuildException("GetDuration", "Failed to find skill by %d" % iSkillIndex)
	return c_pSkillData.GetDuration(fSkillLevel)


# PythonSkill.cpp:2189 skillTEST
static func TEST() -> void:
	CPythonSkill.Instance().TEST()
