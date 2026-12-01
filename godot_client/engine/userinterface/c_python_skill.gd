# UserInterface/PythonSkill.cpp: CPythonSkill, skill descriptions, SkillTable.txt formulas,
# CPoly expression evaluator, and per-grade skill icon/motion metadata.
class_name CPythonSkill
extends RefCounted

# PythonSkill.h:12-20
const SKILL_TYPE_NONE := 0
const SKILL_TYPE_ACTIVE := 1
const SKILL_TYPE_SUPPORT := 2
const SKILL_TYPE_GUILD := 3
const SKILL_TYPE_HORSE := 4
const SKILL_TYPE_MAX_NUM := 5

# PythonSkill.h:22-34 ESkillTableTokenType
const TABLE_TOKEN_TYPE_VNUM := 0
const TABLE_TOKEN_TYPE_MAX_LEVEL := 1
const TABLE_TOKEN_TYPE_LEVEL_LIMIT := 2
const TABLE_TOKEN_TYPE_POINT_POLY := 3
const TABLE_TOKEN_TYPE_SP_COST_POLY := 4
const TABLE_TOKEN_TYPE_DURATION_POLY := 5
const TABLE_TOKEN_TYPE_DURATION_SP_COST_POLY := 6
const TABLE_TOKEN_TYPE_COOLDOWN_POLY := 7
const TABLE_TOKEN_TYPE_TARGET_RANGE := 8
const TABLE_TOKEN_TYPE_MAX_NUM := 9

# PythonSkill.h:36-71 ESkillDescTokenType
const DESC_TOKEN_TYPE_VNUM := 0
const DESC_TOKEN_TYPE_JOB := 1
const DESC_TOKEN_TYPE_NAME1 := 2
const DESC_TOKEN_TYPE_NAME2 := 3
const DESC_TOKEN_TYPE_NAME3 := 4
const DESC_TOKEN_TYPE_DESCRIPTION := 5
const DESC_TOKEN_TYPE_CONDITION1 := 6
const DESC_TOKEN_TYPE_CONDITION2 := 7
const DESC_TOKEN_TYPE_CONDITION3 := 8
const DESC_TOKEN_TYPE_CONDITION4 := 9
const DESC_TOKEN_TYPE_ATTRIBUTE := 10
const DESC_TOKEN_TYPE_WEAPON := 11
const DESC_TOKEN_TYPE_ICON_NAME := 12
const DESC_TOKEN_TYPE_MOTION_INDEX := 13
const DESC_TOKEN_TYPE_MOTION_INDEX_GRADE_NUM := 14
const DESC_TOKEN_TYPE_TARGET_COUNT_FORMULA := 15
const DESC_TOKEN_TYPE_MOTION_LOOP_COUNT_FORMULA := 16
const DESC_TOKEN_TYPE_AFFECT_DESCRIPTION_1 := 17
const DESC_TOKEN_TYPE_AFFECT_MIN_1 := 18
const DESC_TOKEN_TYPE_AFFECT_MAX_1 := 19
const DESC_TOKEN_TYPE_AFFECT_DESCRIPTION_2 := 20
const DESC_TOKEN_TYPE_AFFECT_MIN_2 := 21
const DESC_TOKEN_TYPE_AFFECT_MAX_2 := 22
const DESC_TOKEN_TYPE_AFFECT_DESCRIPTION_3 := 23
const DESC_TOKEN_TYPE_AFFECT_MIN_3 := 24
const DESC_TOKEN_TYPE_AFFECT_MAX_3 := 25
const DESC_TOKEN_TYPE_LEVEL_LIMIT := 26
const DESC_TOKEN_TYPE_MAX_LEVEL := 27
const DESC_TOKEN_TYPE_MAX_NUM := 28

const CONDITION_COLUMN_COUNT := 3
const AFFECT_COLUMN_COUNT := 3
const AFFECT_STEP_COUNT := 3

# PythonSkill.h:73-99
const SKILL_ATTRIBUTE_NEED_TARGET := 1 << 0
const SKILL_ATTRIBUTE_TOGGLE := 1 << 1
const SKILL_ATTRIBUTE_WEAPON_LIMITATION := 1 << 2
const SKILL_ATTRIBUTE_MELEE_ATTACK := 1 << 3
const SKILL_ATTRIBUTE_USE_HP := 1 << 4
const SKILL_ATTRIBUTE_CAN_CHANGE_DIRECTION := 1 << 5
const SKILL_ATTRIBUTE_STANDING_SKILL := 1 << 6
const SKILL_ATTRIBUTE_ONLY_FOR_ALLIANCE := 1 << 7
const SKILL_ATTRIBUTE_CAN_USE_FOR_ME := 1 << 8
const SKILL_ATTRIBUTE_NEED_CORPSE := 1 << 9
const SKILL_ATTRIBUTE_FAN_RANGE := 1 << 10
const SKILL_ATTRIBUTE_CAN_USE_IF_NOT_ENOUGH := 1 << 11
const SKILL_ATTRIBUTE_NEED_EMPTY_BOTTLE := 1 << 12
const SKILL_ATTRIBUTE_NEED_POISON_BOTTLE := 1 << 13
const SKILL_ATTRIBUTE_ATTACK_SKILL := 1 << 14
const SKILL_ATTRIBUTE_TIME_INCREASE_SKILL := 1 << 15
const SKILL_ATTRIBUTE_CHARGE_ATTACK := 1 << 16
const SKILL_ATTRIBUTE_PASSIVE := 1 << 17
const SKILL_ATTRIBUTE_CANNOT_LEVEL_UP := 1 << 18
const SKILL_ATTRIBUTE_ONLY_FOR_GUILD_WAR := 1 << 19
const SKILL_ATTRIBUTE_MOVING_SKILL := 1 << 20
const SKILL_ATTRIBUTE_HORSE_SKILL := 1 << 21
const SKILL_ATTRIBUTE_CIRCLE_RANGE := 1 << 22
const SKILL_ATTRIBUTE_SEARCH_TARGET := 1 << 23

# PythonSkill.h:101-114
const SKILL_NEED_WEAPON_SWORD := 1 << CItemData.WEAPON_SWORD
const SKILL_NEED_WEAPON_DAGGER := 1 << CItemData.WEAPON_DAGGER
const SKILL_NEED_WEAPON_BOW := 1 << CItemData.WEAPON_BOW
const SKILL_NEED_WEAPON_TWO_HANDED := 1 << CItemData.WEAPON_TWO_HANDED
const SKILL_NEED_WEAPON_DOUBLE_SWORD := 1 << CItemData.WEAPON_DAGGER
const SKILL_NEED_WEAPON_BELL := 1 << CItemData.WEAPON_BELL
const SKILL_NEED_WEAPON_FAN := 1 << CItemData.WEAPON_FAN
const SKILL_NEED_WEAPON_ARROW := 1 << CItemData.WEAPON_ARROW
const SKILL_NEED_WEAPON_MOUNT_SPEAR := 1 << CItemData.WEAPON_MOUNT_SPEAR
const SKILL_NEED_WEAPON_EMPTY_HAND := 1 << CItemData.WEAPON_NONE

# PythonSkill.h:116-121
const VALUE_TYPE_FREE := 0
const VALUE_TYPE_MIN := 1
const VALUE_TYPE_MAX := 2

# PythonSkill.h:123-129
const SKILL_GRADE_COUNT := 3
const SKILL_EFFECT_COUNT := 4
const SKILL_GRADE_STEP_COUNT := 20
const SKILL_GRADEGAP := 25

# Packet.h:1510,1519,1520,1660-1664 EPointTypes (internal point IDs not exported to Python `player`)
const _POINT_NONE := 0
const _POINT_MAGIC_ATT_GRADE := 22
const _POINT_MIN_ATK := 29
const _POINT_MAX_ATK := 30
const _POINT_MIN_WEP := 200
const _POINT_MAX_WEP := 201
const _POINT_HIT_RATE := 204
const c_iSkillIndex_Riding := 122
const g_strImagePath := "d:/ymir work/ui/"

static var _instance: CPythonSkill = null


static func Instance() -> CPythonSkill:
	if _instance == null:
		_instance = CPythonSkill.new()
	return _instance


static func _Vfs() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("VFS")


## EterBase/Poly/Poly.cpp: CPoly expression evaluator for Metin2 skill formulas.
class CPoly:
	extends RefCounted
	var _src: String = ""
	var _tokens: Array = []
	var _vars: Array = []
	var _var_values: Dictionary = {}
	var _pos: int = 0
	var _valid: bool = false

	func SetStr(s: String) -> void:
		_src = s
		_tokens.clear()
		_vars.clear()
		_var_values.clear()
		_pos = 0
		_valid = false

	func Analyze() -> bool:
		_tokens.clear()
		_vars.clear()
		_pos = 0
		if _src.strip_edges().is_empty():
			_valid = true
			return true
		var i := 0
		var n := _src.length()
		var var_set: Dictionary = {}
		while i < n:
			var ch := _src[i]
			if ch == " " or ch == "\t" or ch == "\r" or ch == "\n":
				i += 1
				continue
			if (ch >= "0" and ch <= "9") or ch == ".":
				var start := i
				var has_dot := ch == "."
				i += 1
				while i < n:
					var c := _src[i]
					if c >= "0" and c <= "9":
						i += 1
					elif c == "." and not has_dot:
						has_dot = true
						i += 1
					else:
						break
				_tokens.append({"t": "num", "v": float(_src.substr(start, i - start))})
			elif (ch >= "a" and ch <= "z") or (ch >= "A" and ch <= "Z") or ch == "_":
				var start := i
				i += 1
				while i < n:
					var c := _src[i]
					if (c >= "a" and c <= "z") or (c >= "A" and c <= "Z") or (c >= "0" and c <= "9") or c == "_":
						i += 1
					else:
						break
				var ident := _src.substr(start, i - start)
				# Check if followed by '(' -> function name
				var j := i
				while j < n and (_src[j] == " " or _src[j] == "\t"):
					j += 1
				if j < n and _src[j] == "(":
					_tokens.append({"t": "fn", "v": ident})
				else:
					_tokens.append({"t": "var", "v": ident})
					if not var_set.has(ident):
						var_set[ident] = true
						_vars.append(ident)
						_var_values[ident] = 0.0
			elif ch in ["+", "-", "*", "/", "%", "^", "(", ")", ","]:
				_tokens.append({"t": "op", "v": ch})
				i += 1
			else:
				_valid = false
				return false
		_valid = true
		return true

	func GetVarCount() -> int:
		return _vars.size()

	func GetVarName(idx: int) -> String:
		if idx < 0 or idx >= _vars.size():
			return ""
		return _vars[idx]

	func SetVar(name: String, val: float) -> void:
		_var_values[name] = val

	func Eval() -> float:
		if not _valid or _tokens.is_empty():
			return 0.0
		_pos = 0
		return _parse_expr()

	func _peek() -> Dictionary:
		if _pos < _tokens.size():
			return _tokens[_pos]
		return {}

	func _match_op(op: String) -> bool:
		if _pos < _tokens.size() and _tokens[_pos]["t"] == "op" and _tokens[_pos]["v"] == op:
			_pos += 1
			return true
		return false

	func _parse_expr() -> float:
		var v := _parse_term()
		while _pos < _tokens.size():
			if _match_op("+"):
				v += _parse_term()
			elif _match_op("-"):
				v -= _parse_term()
			else:
				break
		return v

	func _parse_term() -> float:
		var v := _parse_power()
		while _pos < _tokens.size():
			if _match_op("*"):
				v *= _parse_power()
			elif _match_op("/"):
				var d := _parse_power()
				v = v / d if d != 0.0 else 0.0
			elif _match_op("%"):
				var d := _parse_power()
				v = fmod(v, d) if d != 0.0 else 0.0
			else:
				break
		return v

	func _parse_power() -> float:
		var v := _parse_unary()
		if _match_op("^"):
			v = pow(v, _parse_power())
		return v

	func _parse_unary() -> float:
		if _match_op("+"):
			return _parse_unary()
		if _match_op("-"):
			return -_parse_unary()
		return _parse_primary()

	func _parse_primary() -> float:
		var tok := _peek()
		if tok.is_empty():
			return 0.0
		var t: String = tok["t"]
		if t == "num":
			_pos += 1
			return float(tok["v"])
		if t == "var":
			_pos += 1
			return float(_var_values.get(tok["v"], 0.0))
		if t == "fn":
			var fn_name: String = str(tok["v"]).to_lower()
			_pos += 1
			_match_op("(")
			var args: Array = []
			if not _match_op(")"):
				args.append(_parse_expr())
				while _match_op(","):
					args.append(_parse_expr())
				_match_op(")")
			match fn_name:
				"min":
					return minf(args[0], args[1]) if args.size() >= 2 else (args[0] if args.size() == 1 else 0.0)
				"max":
					return maxf(args[0], args[1]) if args.size() >= 2 else (args[0] if args.size() == 1 else 0.0)
				"number":
					if args.size() >= 2:
						return (args[0] + args[1]) * 0.5
					return args[0] if args.size() == 1 else 0.0
				"abs":
					return absf(args[0]) if args.size() >= 1 else 0.0
				"floor":
					return floorf(args[0]) if args.size() >= 1 else 0.0
				"ceil":
					return ceilf(args[0]) if args.size() >= 1 else 0.0
				"sqrt":
					return sqrt(maxf(args[0], 0.0)) if args.size() >= 1 else 0.0
				"log", "ln":
					return log(maxf(args[0], 0.000001)) if args.size() >= 1 else 0.0
				"sin":
					return sin(args[0]) if args.size() >= 1 else 0.0
				"cos":
					return cos(args[0]) if args.size() >= 1 else 0.0
				"tan":
					return tan(args[0]) if args.size() >= 1 else 0.0
			return args[0] if args.size() >= 1 else 0.0
		if _match_op("("):
			var v := _parse_expr()
			_match_op(")")
			return v
		_pos += 1
		return 0.0


## PythonSkill.h:153 SSkillData
class SSkillData:
	extends RefCounted
	const MELEE_SKILL_TARGET_RANGE := 170

	static var ms_StatusNameMap: Dictionary = {}
	static var ms_NewMinStatusNameMap: Dictionary = {}
	static var ms_NewMaxStatusNameMap: Dictionary = {}
	static var ms_dwTimeIncreaseSkillNumber: int = 0

	var byType: int = 0
	var dwSkillIndex: int = 0
	var byMaxLevel: int = 20
	var byLevelUpPoint: int = 1
	var byLevelLimit: int = 0
	var bNoMotion: bool = false

	var strName: String = ""
	var strIconFileName: String = ""
	var strDescription: String = ""
	var strMotionScriptFileName: String = ""

	var ConditionDataVector: Array = []
	var AffectDataVector: Array = []       # Array of {"strAffectDescription", "strAffectMinFormula", "strAffectMaxFormula"}
	var AffectDataNewVector: Array = []    # Array of {"strPointType", "strPointPoly"}
	var RequireStatDataVector: Array = []  # Array of {"byPoint", "byLevel"}
	var strCoolTimeFormula: String = ""
	var strTargetCountFormula: String = ""
	var strMotionLoopCountFormula: String = ""
	var strNeedSPFormula: String = ""
	var strContinuationSPFormula: String = ""
	var strDuration: String = ""

	var dwSkillAttribute: int = 0
	var dwNeedWeapon: int = 0
	var dwTargetRange: int = 0
	var wMotionIndex: int = 0
	var wMotionIndexForMe: int = 0

	var isRequirement: bool = false
	var strRequireSkillName: String = ""
	var byRequireSkillLevel: int = 0

	# Array of 4 dicts: {"strName", "pImage", "wMotionIndex"}
	var GradeData: Array = []
	var pImage: CGraphicImage = null

	# PythonSkill.cpp:1464 SSkillData::SSkillData
	func _init() -> void:
		for _i in SKILL_EFFECT_COUNT:
			GradeData.append({"strName": "", "pImage": null, "wMotionIndex": 0})

	# PythonSkill.cpp:1058
	func GetName() -> String:
		return strName

	# PythonSkill.cpp:1063
	func GetType() -> int:
		return byType

	# PythonSkill.cpp:1068
	func IsMeleeSkill() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_MELEE_ATTACK) != 0

	# PythonSkill.cpp:1076
	func IsChargeSkill() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_CHARGE_ATTACK) != 0

	# PythonSkill.cpp:1084
	func IsOnlyForGuildWar() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_ONLY_FOR_GUILD_WAR) != 0

	# PythonSkill.cpp:1092
	func GetTargetRange() -> int:
		if (dwSkillAttribute & SKILL_ATTRIBUTE_MELEE_ATTACK) != 0:
			return MELEE_SKILL_TARGET_RANGE
		if (dwSkillAttribute & SKILL_ATTRIBUTE_CHARGE_ATTACK) != 0:
			return 0
		return dwTargetRange

	# PythonSkill.cpp:1103-1204
	func CanChangeDirection() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_CAN_CHANGE_DIRECTION) != 0

	func IsFanRange() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_FAN_RANGE) != 0

	func IsCircleRange() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_CIRCLE_RANGE) != 0

	func IsAutoSearchTarget() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_SEARCH_TARGET) != 0

	func IsNeedCorpse() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_NEED_CORPSE) != 0

	func IsNeedTarget() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_NEED_TARGET) != 0

	func IsToggleSkill() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_TOGGLE) != 0

	func IsUseHPSkill() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_USE_HP) != 0

	func IsStandingSkill() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_STANDING_SKILL) != 0

	func CanUseWeaponType(dwWeaponType: int) -> bool:
		if (dwSkillAttribute & SKILL_ATTRIBUTE_WEAPON_LIMITATION) == 0:
			return true
		return (dwNeedWeapon & (1 << dwWeaponType)) != 0

	func IsOnlyForAlliance() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_ONLY_FOR_ALLIANCE) != 0

	func CanUseForMe() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_CAN_USE_FOR_ME) != 0

	func CanUseIfNotEnough() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_CAN_USE_IF_NOT_ENOUGH) != 0

	func IsNeedEmptyBottle() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_NEED_EMPTY_BOTTLE) != 0

	func IsNeedPoisonBottle() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_NEED_POISON_BOTTLE) != 0

	func IsNeedBow() -> bool:
		if (dwSkillAttribute & SKILL_ATTRIBUTE_WEAPON_LIMITATION) == 0:
			return false
		return (dwNeedWeapon & SKILL_NEED_WEAPON_BOW) != 0

	func IsHorseSkill() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_HORSE_SKILL) != 0

	func IsMovingSkill() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_MOVING_SKILL) != 0

	func IsAttackSkill() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_ATTACK_SKILL) != 0

	func IsTimeIncreaseSkill() -> bool:
		return (dwSkillAttribute & SKILL_ATTRIBUTE_TIME_INCREASE_SKILL) != 0

	# PythonSkill.cpp:1209 SSkillData::GetState
	func GetState(c_szStateName: String, iMinMaxType: int = VALUE_TYPE_FREE) -> Variant:
		var pStatusNameMap: Dictionary
		match iMinMaxType:
			VALUE_TYPE_FREE:
				pStatusNameMap = ms_StatusNameMap
			VALUE_TYPE_MIN:
				pStatusNameMap = ms_NewMinStatusNameMap
			VALUE_TYPE_MAX:
				pStatusNameMap = ms_NewMaxStatusNameMap
			_:
				return null
		if pStatusNameMap.has(c_szStateName):
			return CPythonPlayer.Instance().GetStatus(int(pStatusNameMap[c_szStateName]))
		if c_szStateName.begins_with("JeungJi"):
			return 0
		return 0

	# PythonSkill.cpp:1255 SSkillData::ProcessFormula
	func ProcessFormula(pPoly: CPoly, fSkillLevel: float = 0.0, iMinMaxType: int = VALUE_TYPE_FREE) -> float:
		if pPoly.Analyze():
			for i in pPoly.GetVarCount():
				var c_szVarName := pPoly.GetVarName(i)
				var fState := 0.0
				if c_szVarName == "SkillPoint" or c_szVarName == "k":
					fState = fSkillLevel
				else:
					var iState: Variant = GetState(c_szVarName, iMinMaxType)
					if iState == null:
						return 0.0
					fState = float(int(iState))
					if c_szVarName == "ar":
						fState /= 100.0
				pPoly.SetVar(c_szVarName, fState)
		else:
			push_error("skillGetAffect - Strange Formula [%s]" % strName)
			return 0.0
		return pPoly.Eval()

	# PythonSkill.cpp:1290 SSkillData::GetAffectDescription
	func GetAffectDescription(dwIndex: int, fSkillLevel: float) -> Variant:
		if dwIndex < 0 or dwIndex >= AffectDataVector.size():
			return null
		var affect: Dictionary = AffectDataVector[dwIndex]
		var c_rstrAffectDescription: String = affect["strAffectDescription"]
		var c_rstrAffectMinFormula: String = affect["strAffectMinFormula"]
		var c_rstrAffectMaxFormula: String = affect["strAffectMaxFormula"]

		var minPoly := CPoly.new()
		var maxPoly := CPoly.new()
		minPoly.SetStr(c_rstrAffectMinFormula)
		maxPoly.SetStr(c_rstrAffectMaxFormula)

		var fMinValue := ProcessFormula(minPoly, fSkillLevel)
		var fMaxValue := ProcessFormula(maxPoly, fSkillLevel)
		if fMinValue < 0.0:
			fMinValue = -fMinValue
		if fMaxValue < 0.0:
			fMaxValue = -fMaxValue

		if c_rstrAffectDescription.contains("%.0f"):
			fMinValue = floorf(fMinValue)
			fMaxValue = floorf(fMaxValue)

		# Format placeholders safely (C printf allows extra args; GDScript % requires exact count).
		var placeholder_count := _count_format_specifiers(c_rstrAffectDescription)
		if placeholder_count == 0:
			return c_rstrAffectDescription
		if placeholder_count == 1:
			return c_rstrAffectDescription % [fMinValue]
		return c_rstrAffectDescription % [fMinValue, fMaxValue]

	static func _count_format_specifiers(fmt: String) -> int:
		var count := 0
		var i := 0
		var n := fmt.length()
		while i < n:
			if fmt[i] == "%":
				if i + 1 < n and fmt[i + 1] == "%":
					i += 2
					continue
				count += 1
				i += 1
				while i < n and not ((fmt[i] >= "a" and fmt[i] <= "z") or (fmt[i] >= "A" and fmt[i] <= "Z")):
					i += 1
			i += 1
		return count

	# PythonSkill.cpp:1354
	func GetSkillCoolTime(fSkillPoint: float) -> int:
		if strCoolTimeFormula.is_empty():
			return 0
		var poly := CPoly.new()
		poly.SetStr(strCoolTimeFormula)
		return maxi(0, int(ProcessFormula(poly, fSkillPoint)))

	# PythonSkill.cpp:1366
	func GetTargetCount(fSkillPoint: float) -> int:
		if strTargetCountFormula.is_empty():
			return 0
		var poly := CPoly.new()
		poly.SetStr(strTargetCountFormula)
		return maxi(0, int(ProcessFormula(poly, fSkillPoint)))

	# PythonSkill.cpp:1377
	func GetSkillMotionIndex(iGrade: int = -1) -> int:
		if iGrade != -1 and byType == SKILL_TYPE_ACTIVE:
			if iGrade >= 0 and iGrade < SKILL_EFFECT_COUNT:
				return int(GradeData[iGrade]["wMotionIndex"])
		return wMotionIndex

	# PythonSkill.cpp:1397-1419
	func GetMaxLevel() -> int:
		return byMaxLevel

	func GetLevelUpPoint() -> int:
		return byLevelUpPoint

	func IsNoMotion() -> bool:
		return bNoMotion

	func IsCanUseSkill() -> bool:
		if (dwSkillAttribute & SKILL_ATTRIBUTE_PASSIVE) != 0:
			return false
		return true

	# PythonSkill.cpp:1420
	func GetMotionLoopCount(fSkillPoint: float) -> int:
		if strMotionLoopCountFormula.is_empty():
			return 0
		var poly := CPoly.new()
		poly.SetStr(strMotionLoopCountFormula)
		return maxi(0, int(ProcessFormula(poly, fSkillPoint)))

	# PythonSkill.cpp:1431
	func GetNeedSP(fSkillPoint: float) -> int:
		if strNeedSPFormula.is_empty():
			return 0
		var poly := CPoly.new()
		poly.SetStr(strNeedSPFormula)
		return int(ProcessFormula(poly, fSkillPoint))

	# PythonSkill.cpp:1442
	func GetContinuationSP(fSkillPoint: float) -> int:
		if strContinuationSPFormula.is_empty():
			return 0
		var poly := CPoly.new()
		poly.SetStr(strContinuationSPFormula)
		return maxi(0, int(ProcessFormula(poly, fSkillPoint)))

	# PythonSkill.cpp:1453
	func GetDuration(fSkillPoint: float) -> int:
		if strDuration.is_empty():
			return 0
		var poly := CPoly.new()
		poly.SetStr(strDuration)
		return maxi(0, int(ProcessFormula(poly, fSkillPoint)))


var m_SkillDataMap: Dictionary = {}
var m_SkillTypeIndexMap: Dictionary = {}
var m_SkillAttributeIndexMap: Dictionary = {}
var m_SkillNeedWeaponIndexMap: Dictionary = {}
var m_SkillWeaponTypeIndexMap: Dictionary = {}
var m_PathNameMap: Dictionary = {}
var m_strPathName: String = ""


# PythonSkill.cpp:908 CPythonSkill::CPythonSkill
func _init() -> void:
	m_SkillTypeIndexMap = {
		"none": SKILL_TYPE_NONE,
		"active": SKILL_TYPE_ACTIVE,
		"support": SKILL_TYPE_SUPPORT,
		"guild": SKILL_TYPE_GUILD,
		"horse": SKILL_TYPE_HORSE,
		"warrior": SKILL_TYPE_ACTIVE,
		"assassin": SKILL_TYPE_ACTIVE,
		"sura": SKILL_TYPE_ACTIVE,
		"shaman": SKILL_TYPE_ACTIVE,
		"passive": SKILL_TYPE_ACTIVE,
	}

	m_SkillAttributeIndexMap = {
		"NEED_POISON_BOTTLE": SKILL_ATTRIBUTE_NEED_POISON_BOTTLE,
		"NEED_EMPTY_BOTTLE": SKILL_ATTRIBUTE_NEED_EMPTY_BOTTLE,
		"CAN_USE_IF_NOT_ENOUGH": SKILL_ATTRIBUTE_CAN_USE_IF_NOT_ENOUGH,
		"FAN_RANGE": SKILL_ATTRIBUTE_FAN_RANGE,
		"NEED_CORPSE": SKILL_ATTRIBUTE_NEED_CORPSE,
		"NEED_TARGET": SKILL_ATTRIBUTE_NEED_TARGET,
		"TOGGLE": SKILL_ATTRIBUTE_TOGGLE,
		"WEAPON_LIMITATION": SKILL_ATTRIBUTE_WEAPON_LIMITATION,
		"MELEE_ATTACK": SKILL_ATTRIBUTE_MELEE_ATTACK,
		"CHARGE_ATTACK": SKILL_ATTRIBUTE_CHARGE_ATTACK,
		"USE_HP": SKILL_ATTRIBUTE_USE_HP,
		"CAN_CHANGE_DIRECTION": SKILL_ATTRIBUTE_CAN_CHANGE_DIRECTION,
		"STANDING_SKILL": SKILL_ATTRIBUTE_STANDING_SKILL,
		"ONLY_FOR_ALLIANCE": SKILL_ATTRIBUTE_ONLY_FOR_ALLIANCE,
		"CAN_USE_FOR_ME": SKILL_ATTRIBUTE_CAN_USE_FOR_ME,
		"ATTACK_SKILL": SKILL_ATTRIBUTE_ATTACK_SKILL,
		"MOVING_SKILL": SKILL_ATTRIBUTE_MOVING_SKILL,
		"HORSE_SKILL": SKILL_ATTRIBUTE_HORSE_SKILL,
		"TIME_INCREASE_SKILL": SKILL_ATTRIBUTE_TIME_INCREASE_SKILL,
		"PASSIVE": SKILL_ATTRIBUTE_PASSIVE,
		"CANNOT_LEVEL_UP": SKILL_ATTRIBUTE_CANNOT_LEVEL_UP,
		"ONLY_FOR_GUILD_WAR": SKILL_ATTRIBUTE_ONLY_FOR_GUILD_WAR,
		"CIRCLE_RANGE": SKILL_ATTRIBUTE_CIRCLE_RANGE,
		"SEARCH_TARGET": SKILL_ATTRIBUTE_SEARCH_TARGET,
	}

	m_SkillNeedWeaponIndexMap = {
		"SWORD": SKILL_NEED_WEAPON_SWORD,
		"DAGGER": SKILL_NEED_WEAPON_DAGGER,
		"BOW": SKILL_NEED_WEAPON_BOW,
		"TWO_HANDED": SKILL_NEED_WEAPON_TWO_HANDED,
		"DOUBLE_SWORD": SKILL_NEED_WEAPON_DOUBLE_SWORD,
		"BELL": SKILL_NEED_WEAPON_BELL,
		"FAN": SKILL_NEED_WEAPON_FAN,
		"ARROW": SKILL_NEED_WEAPON_ARROW,
		"EMPTY_HAND": SKILL_NEED_WEAPON_EMPTY_HAND,
		"MOUNT_SPEAR": SKILL_NEED_WEAPON_MOUNT_SPEAR,
	}

	m_SkillWeaponTypeIndexMap = {
		"SWORD": CItemData.WEAPON_SWORD,
		"DAGGER": CItemData.WEAPON_DAGGER,
		"BOW": CItemData.WEAPON_BOW,
		"TWO_HANDED": CItemData.WEAPON_TWO_HANDED,
		"DOUBLE_SWORD": CItemData.WEAPON_DAGGER,
		"BELL": CItemData.WEAPON_BELL,
		"FAN": CItemData.WEAPON_FAN,
		"ARROW": CItemData.WEAPON_ARROW,
		"MOUNT_SPEAR": CItemData.WEAPON_MOUNT_SPEAR,
	}

	SSkillData.ms_StatusNameMap = {
		"chain": _POINT_NONE,
		"HR": _POINT_HIT_RATE,
		"LV": player_constants.LEVEL,
		"Level": player_constants.LEVEL,
		"MaxHP": player_constants.MAX_HP,
		"MaxSP": player_constants.MAX_SP,
		"MinMWEP": _POINT_MIN_WEP,
		"MaxMWEP": _POINT_MAX_WEP,
		"MinWEP": _POINT_MIN_WEP,
		"MaxWEP": _POINT_MAX_WEP,
		"MinATK": _POINT_MIN_ATK,
		"MaxATK": _POINT_MAX_ATK,
		"ATKSPD": player_constants.ATT_SPEED,
		"AttackPower": _POINT_MIN_ATK,
		"AtkMin": _POINT_MIN_ATK,
		"AtkMax": _POINT_MAX_ATK,
		"DefencePower": player_constants.DEF_GRADE,
		"DEF": player_constants.DEF_GRADE,
		"MWEP": _POINT_MAGIC_ATT_GRADE,
		"MagicAttackPower": _POINT_MAGIC_ATT_GRADE,
		"INT": player_constants.IQ,
		"STR": player_constants.ST,
		"DEX": player_constants.DX,
		"CON": player_constants.HT,
		"minatk": _POINT_MIN_ATK,
		"maxatk": _POINT_MAX_ATK,
		"minmtk": _POINT_MIN_WEP,
		"maxmtk": _POINT_MAX_WEP,
		"maxhp": player_constants.MAX_HP,
		"maxsp": player_constants.MAX_SP,
		"odef": player_constants.DEF_GRADE,
		"minwep": _POINT_MIN_WEP,
		"maxwep": _POINT_MAX_WEP,
		"minmwep": player_constants.MIN_MAGIC_WEP,
		"maxmwep": player_constants.MAX_MAGIC_WEP,
		"lv": player_constants.LEVEL,
		"ar": _POINT_HIT_RATE,
		"iq": player_constants.IQ,
		"str": player_constants.ST,
		"dex": player_constants.DX,
		"con": player_constants.HT,
	}

	SSkillData.ms_NewMinStatusNameMap = {
		"atk": _POINT_MIN_ATK,
		"mtk": _POINT_MIN_WEP,
		"wep": _POINT_MIN_WEP,
		"lv": player_constants.LEVEL,
		"ar": _POINT_HIT_RATE,
		"iq": player_constants.IQ,
		"str": player_constants.ST,
		"dex": player_constants.DX,
		"con": player_constants.HT,
	}

	# Defect: PythonSkill.cpp:1030 inserts "wep" -> POINT_MAX_WEP into ms_NewMinStatusNameMap
	# instead of ms_NewMaxStatusNameMap (a no-op in std::map::insert). Fixed to populate Max.
	SSkillData.ms_NewMaxStatusNameMap = {
		"atk": _POINT_MAX_ATK,
		"mtk": _POINT_MAX_WEP,
		"wep": _POINT_MAX_WEP,
		"lv": player_constants.LEVEL,
		"ar": _POINT_HIT_RATE,
		"iq": player_constants.IQ,
		"str": player_constants.ST,
		"dex": player_constants.DX,
		"con": player_constants.HT,
	}

	m_PathNameMap = {
		"WARRIOR": "warrior",
		"ASSASSIN": "assassin",
		"SURA": "sura",
		"SHAMAN": "shaman",
		"PASSIVE": "passive",
		"SUPPORT": "common/support",
		"GUILD": "common/guild",
		"HORSE": "common/horse",
	}


# PythonSkill.cpp:543 CPythonSkill::Destroy
func Destroy() -> void:
	m_SkillDataMap.clear()


# PythonSkill.cpp:249 CPythonSkill::__RegisterGradeIconImage
func __RegisterGradeIconImage(rData: SSkillData, c_szHeader: String, c_szImageName: String) -> void:
	for j in SKILL_GRADE_COUNT:
		var szIconFileName := "%s%s_%02d.sub" % [c_szHeader, c_szImageName, j + 1]
		var res: CResource = CResourceManager.Instance().GetResourcePointer(szIconFileName)
		rData.GradeData[j]["pImage"] = res as CGraphicImage
	rData.strIconFileName = "%s%s_01.sub" % [c_szHeader, c_szImageName]
	rData.pImage = rData.GradeData[0]["pImage"]


# PythonSkill.cpp:267 CPythonSkill::__RegisterNormalIconImage
func __RegisterNormalIconImage(rData: SSkillData, c_szHeader: String, c_szImageName: String) -> void:
	var szIconFileName := "%s%s.sub" % [c_szHeader, c_szImageName]
	var res: CResource = CResourceManager.Instance().GetResourcePointer(szIconFileName)
	var img := res as CGraphicImage
	rData.strIconFileName = szIconFileName
	rData.pImage = img
	for j in SKILL_GRADE_COUNT:
		rData.GradeData[j]["pImage"] = img


# PythonSkill.cpp:281 CPythonSkill::RegisterSkillDesc
func RegisterSkillDesc(c_szFileName: String) -> bool:
	var vfs := _Vfs()
	if vfs == null:
		return false
	var data: PackedByteArray = vfs.read_bytes(c_szFileName)
	if data.is_empty():
		return false
	var lines := CItemManager._Bind(data)
	for i in lines.size():
		var tv: Variant = CItemManager._SplitLineByTab(lines[i])
		if tv == null:
			continue
		var tokens: PackedStringArray = tv
		if DESC_TOKEN_TYPE_VNUM >= tokens.size():
			continue
		var iSkillIndex := CItemManager._atoi(tokens[DESC_TOKEN_TYPE_VNUM])
		if iSkillIndex == 0:
			continue
		if DESC_TOKEN_TYPE_JOB >= tokens.size():
			continue

		var rSkillData := SSkillData.new()
		m_SkillDataMap[iSkillIndex] = rSkillData
		rSkillData.dwSkillIndex = iSkillIndex

		var strJob := tokens[DESC_TOKEN_TYPE_JOB].to_lower()
		if not m_SkillTypeIndexMap.has(strJob):
			continue
		rSkillData.byType = int(m_SkillTypeIndexMap[strJob])

		if tokens.size() > DESC_TOKEN_TYPE_NAME1:
			rSkillData.strName = tokens[DESC_TOKEN_TYPE_NAME1]
			rSkillData.GradeData[0]["strName"] = tokens[DESC_TOKEN_TYPE_NAME1]
		if tokens.size() > DESC_TOKEN_TYPE_NAME2:
			rSkillData.GradeData[1]["strName"] = tokens[DESC_TOKEN_TYPE_NAME2]
		if tokens.size() > DESC_TOKEN_TYPE_NAME3:
			rSkillData.GradeData[2]["strName"] = tokens[DESC_TOKEN_TYPE_NAME3]
		if str(rSkillData.GradeData[1]["strName"]).is_empty():
			rSkillData.GradeData[1]["strName"] = rSkillData.strName
		if str(rSkillData.GradeData[2]["strName"]).is_empty():
			rSkillData.GradeData[2]["strName"] = rSkillData.strName

		if tokens.size() > DESC_TOKEN_TYPE_DESCRIPTION:
			rSkillData.strDescription = tokens[DESC_TOKEN_TYPE_DESCRIPTION]

		rSkillData.ConditionDataVector.clear()
		for j in CONDITION_COLUMN_COUNT:
			var idx := DESC_TOKEN_TYPE_CONDITION1 + j
			if idx < tokens.size() and not tokens[idx].is_empty():
				rSkillData.ConditionDataVector.append(tokens[idx])

		if tokens.size() > DESC_TOKEN_TYPE_ATTRIBUTE:
			for tok in tokens[DESC_TOKEN_TYPE_ATTRIBUTE].split("|", false):
				var key := tok.strip_edges()
				if m_SkillAttributeIndexMap.has(key):
					rSkillData.dwSkillAttribute |= int(m_SkillAttributeIndexMap[key])

		if tokens.size() > DESC_TOKEN_TYPE_WEAPON:
			for tok in tokens[DESC_TOKEN_TYPE_WEAPON].split("|", false):
				var key := tok.strip_edges()
				if m_SkillNeedWeaponIndexMap.has(key):
					rSkillData.dwNeedWeapon |= int(m_SkillNeedWeaponIndexMap[key])

		if tokens.size() > DESC_TOKEN_TYPE_ICON_NAME:
			var c_rstrJob := tokens[DESC_TOKEN_TYPE_JOB]
			var c_rstrIconName := tokens[DESC_TOKEN_TYPE_ICON_NAME]
			if iSkillIndex == c_iSkillIndex_Riding:
				__RegisterGradeIconImage(rSkillData, "%sskill/common/support/" % g_strImagePath, c_rstrIconName)
			elif m_PathNameMap.has(c_rstrJob):
				var szHeader := "%sskill/%s/" % [g_strImagePath, m_PathNameMap[c_rstrJob]]
				if rSkillData.byType == SKILL_TYPE_ACTIVE:
					__RegisterGradeIconImage(rSkillData, szHeader, c_rstrIconName)
				else:
					__RegisterNormalIconImage(rSkillData, szHeader, c_rstrIconName)

		if tokens.size() > DESC_TOKEN_TYPE_MOTION_INDEX:
			var c_rstrMotionIndex := tokens[DESC_TOKEN_TYPE_MOTION_INDEX]
			if c_rstrMotionIndex.is_empty():
				rSkillData.bNoMotion = true
				rSkillData.wMotionIndex = 0
			else:
				rSkillData.bNoMotion = false
				rSkillData.wMotionIndex = CItemManager._atoi(c_rstrMotionIndex) & 0xffff
		else:
			rSkillData.wMotionIndex = 0

		if tokens.size() > DESC_TOKEN_TYPE_TARGET_COUNT_FORMULA:
			rSkillData.strTargetCountFormula = tokens[DESC_TOKEN_TYPE_TARGET_COUNT_FORMULA]
		if tokens.size() > DESC_TOKEN_TYPE_MOTION_LOOP_COUNT_FORMULA:
			rSkillData.strMotionLoopCountFormula = tokens[DESC_TOKEN_TYPE_MOTION_LOOP_COUNT_FORMULA]

		rSkillData.AffectDataNewVector.clear()
		for j in AFFECT_COLUMN_COUNT:
			var iDescIdx := DESC_TOKEN_TYPE_AFFECT_DESCRIPTION_1 + j * AFFECT_STEP_COUNT
			var iMinIdx := DESC_TOKEN_TYPE_AFFECT_MIN_1 + j * AFFECT_STEP_COUNT
			var iMaxIdx := DESC_TOKEN_TYPE_AFFECT_MAX_1 + j * AFFECT_STEP_COUNT
			if tokens.size() > iDescIdx and not tokens[iDescIdx].is_empty():
				var min_f := tokens[iMinIdx] if tokens.size() > iMinIdx else ""
				var max_f := tokens[iMaxIdx] if tokens.size() > iMaxIdx else ""
				rSkillData.AffectDataVector.append({
					"strAffectDescription": tokens[iDescIdx],
					"strAffectMinFormula": min_f,
					"strAffectMaxFormula": max_f,
				})

		if tokens.size() > DESC_TOKEN_TYPE_MOTION_INDEX_GRADE_NUM:
			var numGrade := CItemManager._atoi(tokens[DESC_TOKEN_TYPE_MOTION_INDEX_GRADE_NUM])
			if numGrade > SKILL_EFFECT_COUNT:
				push_error("%s[%s] Skill grade motion [%d] Out Of Range." % [
					rSkillData.strName, tokens[DESC_TOKEN_TYPE_MOTION_INDEX_GRADE_NUM], SKILL_EFFECT_COUNT])
				return false
			for iGrade in numGrade:
				rSkillData.GradeData[iGrade]["wMotionIndex"] = rSkillData.wMotionIndex + iGrade * SKILL_GRADEGAP
			for iSpace in range(numGrade, SKILL_EFFECT_COUNT):
				rSkillData.GradeData[iSpace]["wMotionIndex"] = rSkillData.wMotionIndex

		if tokens.size() > DESC_TOKEN_TYPE_LEVEL_LIMIT:
			var s := tokens[DESC_TOKEN_TYPE_LEVEL_LIMIT]
			rSkillData.byLevelLimit = 0 if s.is_empty() else (CItemManager._atoi(s) & 0xff)

		if tokens.size() > DESC_TOKEN_TYPE_MAX_LEVEL:
			var s := tokens[DESC_TOKEN_TYPE_MAX_LEVEL]
			if s.is_empty():
				rSkillData.byMaxLevel = rSkillData.byLevelLimit if rSkillData.byLevelLimit > 1 else 20
			else:
				rSkillData.byMaxLevel = CItemManager._atoi(s) & 0xff
	return true


# PythonSkill.cpp:91 CPythonSkill::RegisterSkillTable
func RegisterSkillTable(c_szFileName: String) -> bool:
	var vfs := _Vfs()
	if vfs == null:
		return false
	var data: PackedByteArray = vfs.read_bytes(c_szFileName)
	if data.is_empty():
		return false
	var lines := CItemManager._Bind(data)
	for i in lines.size():
		var tv: Variant = CItemManager._SplitLineByTab(lines[i])
		if tv == null:
			continue
		var tokens: PackedStringArray = tv
		var is_proto_27: bool = tokens.size() >= 15
		if not is_proto_27 and tokens.size() != TABLE_TOKEN_TYPE_MAX_NUM:
			continue
		var iVnum := CItemManager._atoi(tokens[TABLE_TOKEN_TYPE_VNUM])
		if not m_SkillDataMap.has(iVnum):
			continue
		var rSkillData: SSkillData = m_SkillDataMap[iVnum]

		# The 27-column rows follow the `skill_proto` dump order (`legacy/sql/gamedata/player.sql`):
		# 0 dwVnum, 2 bType, 3 bLevelStep, 4 bMaxLevel, 5 bLevelLimit, 7 szPointPoly,
		# 8 szSPCostPoly, 9 szDurationPoly, 10 szDurationSPCostPoly, 11 szCooldownPoly.
		var tok_max_level: String = tokens[4] if is_proto_27 else tokens[TABLE_TOKEN_TYPE_MAX_LEVEL]
		var tok_level_limit: String = tokens[5] if is_proto_27 else tokens[TABLE_TOKEN_TYPE_LEVEL_LIMIT]
		var tok_point_poly: String = tokens[7] if is_proto_27 else tokens[TABLE_TOKEN_TYPE_POINT_POLY]
		var tok_sp_cost: String = tokens[8] if is_proto_27 else tokens[TABLE_TOKEN_TYPE_SP_COST_POLY]
		var tok_duration: String = tokens[9] if is_proto_27 else tokens[TABLE_TOKEN_TYPE_DURATION_POLY]
		var tok_dur_sp: String = tokens[10] if is_proto_27 else tokens[TABLE_TOKEN_TYPE_DURATION_SP_COST_POLY]
		var tok_cooldown: String = tokens[11] if is_proto_27 else tokens[TABLE_TOKEN_TYPE_COOLDOWN_POLY]
		var tok_range: String = (tokens[26] if tokens.size() > 26 else "") if is_proto_27 else tokens[TABLE_TOKEN_TYPE_TARGET_RANGE]

		if not tok_sp_cost.is_empty():
			rSkillData.strNeedSPFormula = tok_sp_cost
		if not tok_cooldown.is_empty():
			rSkillData.strCoolTimeFormula = tok_cooldown
		if not tok_dur_sp.is_empty():
			rSkillData.strContinuationSPFormula = tok_dur_sp
		if not tok_range.is_empty():
			rSkillData.dwTargetRange = CItemManager._atoi(tok_range)
		rSkillData.strDuration = tok_duration

		if not tok_max_level.is_empty():
			var maxLevel := CItemManager._atoi(tok_max_level)
			if maxLevel > 1:
				rSkillData.byMaxLevel = maxLevel & 0xff
		if not tok_level_limit.is_empty():
			var levelLimit := CItemManager._atoi(tok_level_limit)
			if rSkillData.byLevelLimit > 1:
				rSkillData.byLevelLimit = levelLimit & 0xff

		var c_strPointPoly := tok_point_poly
		var use_skill_proto := not (iVnum == 34 or (iVnum >= 151 and iVnum <= 157))
		if not rSkillData.AffectDataVector.is_empty() and use_skill_proto:
			var affect: Dictionary = rSkillData.AffectDataVector[0]
			if c_strPointPoly.contains("atk") or c_strPointPoly.contains("mwep") or c_strPointPoly.contains("number"):
				var min_f := c_strPointPoly.replace("number", "min").replace("atk", "minatk").replace("mwep", "minmwep")
				var max_f := c_strPointPoly.replace("number", "max").replace("atk", "maxatk").replace("mwep", "maxmwep")
				if iVnum == 1:
					min_f += "* 3"
					max_f += "* 3"
				affect["strAffectMinFormula"] = min_f
				affect["strAffectMaxFormula"] = max_f
			else:
				affect["strAffectMinFormula"] = c_strPointPoly
				affect["strAffectMaxFormula"] = ""
	return true


# PythonSkill.cpp:548 CPythonSkill::RegisterSkill
func RegisterSkill(dwSkillIndex: int, c_szFileName: String) -> bool:
	var vfs := _Vfs()
	if vfs == null:
		return false
	var data: PackedByteArray = vfs.read_bytes(c_szFileName)
	if data.is_empty():
		return false
	var rSkillData := SSkillData.new()
	rSkillData.dwSkillIndex = dwSkillIndex
	m_SkillDataMap[dwSkillIndex] = rSkillData
	return true


# PythonSkill.cpp:749 CPythonSkill::GetSkillData
func GetSkillData(dwSkillIndex: int) -> SSkillData:
	return m_SkillDataMap.get(dwSkillIndex, null)


# PythonSkill.cpp:760 CPythonSkill::GetSkillDataByName
func GetSkillDataByName(c_szName: String) -> SSkillData:
	for sd: SSkillData in m_SkillDataMap.values():
		if sd.strName == c_szName:
			return sd
	return null


# PythonSkill.cpp:775 CPythonSkill::SetPathName
func SetPathName(c_szFileName: String) -> void:
	m_strPathName = c_szFileName


# PythonSkill.cpp:780 CPythonSkill::GetPathName
func GetPathName() -> String:
	return m_strPathName


# PythonSkill.cpp:785 CPythonSkill::TEST
func TEST() -> void:
	pass
