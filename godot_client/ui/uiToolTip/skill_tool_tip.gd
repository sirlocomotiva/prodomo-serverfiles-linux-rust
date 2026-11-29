# Port of `client/root/uitooltip.py` class `SkillToolTip` (line 4358).
extends "res://ui/uiToolTip/tool_tip.gd"


# uitooltip.py:4405 SkillToolTip.__init__
func _init():
	super._init()

# uitooltip.py:4407 SkillToolTip.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		super._notification(what)

# uitooltip.py:4410 SkillToolTip.SetSkill
func SetSkill(skillIndex: int, skillLevel: int = -1):
	if 0 == skillIndex:
		return
	if -1 == skillLevel:
		skillLevel = int(player.GetSkillLevel(skillIndex))
	self.ClearToolTip()
	self.AppendDefaultData(skillIndex)
	self.ShowToolTip()

# uitooltip.py:4514 SkillToolTip.SetSkillNew
func SetSkillNew(slotIndex: int, skillIndex: int, skillGrade: int, skillLevel: int):
	if 0 == skillIndex:
		return
	self.ClearToolTip()
	self.__SetSkillTitle(skillIndex, skillGrade)
	self.AppendDefaultData(skillIndex, skillGrade)
	self.AppendSkillConditionData(skillIndex)

	var skillType = skill.GetSkillType(skillIndex)
	if UiUtil.eq(skill.SKILL_TYPE_GUILD, skillType):
		self.AppendGuildSkillData(skillIndex, skillLevel)
	else:
		var curPct: float = float(player.GetSkillCurrentEfficientPercentage(slotIndex))
		var nextPct: float = float(player.GetSkillNextEfficientPercentage(slotIndex))
		self.AppendSkillDataNew(slotIndex, skillIndex, skillGrade, skillLevel, curPct, nextPct)

	self.ShowToolTip()

# uitooltip.py:4585 SkillToolTip.__SetSkillTitle
func __SetSkillTitle(skillIndex: int, skillGrade: int):
	self.SetTitle(str(skill.GetSkillName(skillIndex, skillGrade)))
	self.__AppendSkillGradeName(skillIndex, skillGrade)

# uitooltip.py:4589 SkillToolTip.__AppendSkillGradeName
func __AppendSkillGradeName(skillIndex: int, skillGrade: int):
	if skillGrade > 0:
		self.AppendSpace(5)
		self.AppendTextLine(str(skill.GetSkillName(skillIndex, skillGrade)), self.HIGH_PRICE_COLOR)

# uitooltip.py:4594 SkillToolTip.SetSkillOnlyName
func SetSkillOnlyName(_slotIndex: int, skillIndex: int, skillGrade: int):
	if 0 == skillIndex:
		return
	self.ClearToolTip()
	self.__SetSkillTitle(skillIndex, skillGrade)
	self.ShowToolTip()

# uitooltip.py:4609 SkillToolTip.AppendDefaultData
func AppendDefaultData(skillIndex: int, _skillGrade: int = 0):
	var skillDescription: String = str(skill.GetSkillDescription(skillIndex))
	self.AppendDescription(skillDescription, 25)

# uitooltip.py:4628 SkillToolTip.AppendSupportSkillDefaultData
func AppendSupportSkillDefaultData(skillIndex: int, _skillGrade: int, skillLevel: int, maxLevel: int):
	self.AppendDefaultData(skillIndex)
	self.AppendSpace(5)
	self.AppendTextLine(str(localeInfo.Get("SKILL_TOOLTIP_LEVEL")) + " : %d / %d" % [skillLevel, maxLevel], self.NORMAL_COLOR)

# uitooltip.py:4646 SkillToolTip.AppendSkillConditionData
func AppendSkillConditionData(skillIndex: int):
	var conditionDataCount: int = int(skill.GetSkillConditionDescriptionCount(skillIndex))
	if conditionDataCount > 0:
		self.AppendSpace(5)
		for i in range(conditionDataCount):
			self.AppendTextLine(str(skill.GetSkillConditionDescription(skillIndex, i)), self.CONDITION_COLOR)

# uitooltip.py:4653 SkillToolTip.AppendGuildSkillData
func AppendGuildSkillData(skillIndex: int, skillLevel: int):
	var maxLevel: int = int(skill.GetSkillMaxLevel(skillIndex))
	self.AppendSpace(5)
	self.AppendTextLine("%d / %d" % [skillLevel, maxLevel], self.NORMAL_COLOR)

# uitooltip.py:4702 SkillToolTip.AppendSkillDataNew
func AppendSkillDataNew(_slotIndex: int, skillIndex: int, _skillGrade: int, skillLevel: int, skillCurrentPercentage: float, skillNextPercentage: float):
	if skillLevel > 0:
		self.AppendSpace(5)
		self.AppendSkillLevelDescriptionNew(skillIndex, skillCurrentPercentage, self.POSITIVE_COLOR)
	self.AppendSpace(5)
	self.AppendSkillLevelDescriptionNew(skillIndex, skillNextPercentage, self.NORMAL_COLOR)

# uitooltip.py:4736 SkillToolTip.AppendSkillLevelDescriptionNew
func AppendSkillLevelDescriptionNew(skillIndex: int, skillPercentage: float, color: int):
	var affectDataCount: int = int(skill.GetNewAffectDataCount(skillIndex))
	if affectDataCount > 0:
		for i in range(affectDataCount):
			var data = skill.GetNewAffectData(skillIndex, i, skillPercentage)
			if data is Array and data.size() >= 3:
				self.AppendTextLine(str(data[0]) % [data[1], data[2]], color)

# uitooltip.py:4794 SkillToolTip.AppendSkillRequirement
func AppendSkillRequirement(skillIndex: int, _skillLevel: int):
	var reqSkill = skill.GetSkillRequirementData(skillIndex)
	if reqSkill is Array and reqSkill.size() >= 3:
		self.AppendSpace(5)
		self.AppendTextLine(str(reqSkill[0]), self.CONDITION_COLOR)

# uitooltip.py:4851 SkillToolTip.AppendNeedHP
func AppendNeedHP(needHP: int, _continuationHP: int, color: int):
	if needHP > 0:
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_SKILL_NEED_HP", [needHP])), color)

# uitooltip.py:4858 SkillToolTip.AppendNeedSP
func AppendNeedSP(needSP: int, _continuationSP: int, color: int):
	if needSP > 0:
		self.AppendTextLine(str(localeInfo.Call("TOOLTIP_SKILL_NEED_SP", [needSP])), color)
