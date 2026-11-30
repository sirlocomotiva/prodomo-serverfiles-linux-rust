## Port of CInstanceBase (client/source/UserInterface/InstanceBase.h, InstanceBase.cpp,
## InstanceBaseMotion.cpp, InstanceBaseBattle.cpp, InstanceBaseMovement.cpp,
## InstanceBaseEffect.cpp, InstanceBaseEvent.cpp, InstanceBaseTransform.cpp) and
## CAffectFlagContainer (AffectFlagContainer.h/.cpp).
##
## Bridges onto scripts/actors/actor_instance.gd (ActorInstance) whenever
## CPythonCharacterManager.Instance().GetSceneRoot() holds a live Node3D, while preserving
## complete deterministic state in headless runs without a 3D scene root.
class_name CInstanceBase
extends RefCounted


# ==============================================================================
# AffectFlagContainer.h/.cpp: 64-bit affect flag bitset
# ==============================================================================
class CAffectFlagContainer:
	extends RefCounted

	const BIT_SIZE := 64
	const BYTE_SIZE := 8

	var m_aElement: PackedByteArray = PackedByteArray()

	# AffectFlagContainer.cpp:4 CAffectFlagContainer::CAffectFlagContainer
	func _init() -> void:
		m_aElement.resize(BYTE_SIZE)
		Clear()

	# AffectFlagContainer.cpp:13 CAffectFlagContainer::Clear
	func Clear() -> void:
		for i: int in range(BYTE_SIZE):
			m_aElement[i] = 0

	# AffectFlagContainer.cpp:18 CAffectFlagContainer::CopyInstance
	func CopyInstance(c_rkAffectContainer: CAffectFlagContainer) -> void:
		if c_rkAffectContainer == null:
			Clear()
			return
		for i: int in range(BYTE_SIZE):
			m_aElement[i] = c_rkAffectContainer.m_aElement[i]

	# AffectFlagContainer.cpp:23 CAffectFlagContainer::CopyData
	func CopyData(uPos: int, uByteSize: int, c_pvData: PackedByteArray) -> void:
		var dataIdx: int = 0
		var bMask: int = 0x01
		var uBitEnd: int = uPos + uByteSize * 8
		for i: int in range(uPos, uBitEnd):
			var curByte: int = c_pvData[dataIdx] if dataIdx < c_pvData.size() else 0
			Set(i, (curByte & bMask) != 0)
			bMask = (bMask << 1) & 0xFF
			if bMask == 0:
				dataIdx += 1
				bMask = 0x01

	# AffectFlagContainer.cpp:41 CAffectFlagContainer::ConvertToPosition
	func ConvertToPosition() -> Vector2i:
		var x: int = (int(m_aElement[0]) | (int(m_aElement[1]) << 8)
				| (int(m_aElement[2]) << 16) | (int(m_aElement[3]) << 24))
		var y: int = (int(m_aElement[4]) | (int(m_aElement[5]) << 8)
				| (int(m_aElement[6]) << 16) | (int(m_aElement[7]) << 24))
		return Vector2i(x, y)

	# AffectFlagContainer.cpp:58 CAffectFlagContainer::Set
	func Set(uPos: int, isSet: bool) -> void:
		if uPos < 0 or (uPos >> 3) >= BYTE_SIZE:
			push_error("CAffectFlagContainer::Set(uPos=%d>=%d, isSet=%s)" % [uPos, BYTE_SIZE * 8, str(isSet)])
			return
		var byteIdx: int = uPos >> 3
		var bMask: int = 1 << (uPos & 7)
		if isSet:
			m_aElement[byteIdx] = m_aElement[byteIdx] | bMask
		else:
			m_aElement[byteIdx] = m_aElement[byteIdx] & (~bMask & 0xFF)

	# AffectFlagContainer.cpp:75 CAffectFlagContainer::IsSet
	func IsSet(uPos: int) -> bool:
		if uPos < 0 or (uPos >> 3) >= BYTE_SIZE:
			push_error("CAffectFlagContainer::IsSet(uPos=%d>=%d)" % [uPos, BYTE_SIZE * 8])
			return false
		var byteIdx: int = uPos >> 3
		var bMask: int = 1 << (uPos & 7)
		return (m_aElement[byteIdx] & bMask) != 0

	func Duplicate() -> CAffectFlagContainer:
		var copy := CAffectFlagContainer.new()
		copy.CopyInstance(self)
		return copy


# ==============================================================================
# InstanceBase.h:22 CInstanceBase::SCreateData
# ==============================================================================
class SCreateData:
	extends RefCounted

	var m_bType: int = 6  # TYPE_PC
	var m_dwStateFlags: int = 0
	var m_dwEmpireID: int = 0
	var m_dwGuildID: int = 0
	var m_dwLevel: int = 0
	# ENABLE_CONQUEROR_LEVEL
	var m_dwConquerorLevel: int = 0
	var m_dwVID: int = 0
	var m_dwRace: int = 0
	var m_dwMovSpd: int = 100
	var m_dwAtkSpd: int = 100
	var m_lPosX: int = 0
	var m_lPosY: int = 0
	var m_fRot: float = 0.0
	var m_dwArmor: int = 0
	var m_dwWeapon: int = 0
	var m_dwHair: int = 0
	# ENABLE_SASH_SYSTEM
	var m_dwSash: int = 0
	# ENABLE_MULTI_LANGUAGE_SYSTEM
	var m_bLanguage: int = 0
	# ENABLE_AURA_SYSTEM
	var m_dwAura: int = 0
	# ENABLE_REFINE_ELEMENT
	var m_bRefineElementType: int = 0
	var m_dwMountVnum: int = 0
	# ENABLE_SHOW_LIDER_AND_GENERAL_GUILD
	var m_dwNewIsGuildName: int = 0
	# ENABLE_PREMIUM_PLAYERS
	var m_byPremium: int = 0
	var m_iPremiumTime: int = 0
	var m_sAlignment: int = 0
	var m_byPKMode: int = 0
	var m_kAffectFlags: CAffectFlagContainer = CAffectFlagContainer.new()
	var m_stName: String = ""
	var m_isMain: bool = false


# ==============================================================================
# InstanceBase.h:1066 CInstanceBase::SHORSE
# ==============================================================================
class SHorse:
	extends RefCounted

	var m_isMounting: bool = false
	var m_dwRace: int = 0
	var m_fAttackSpeed: float = 1.0
	var m_fMoveSpeed: float = 1.0
	var m_kPPos: Vector3 = Vector3.ZERO
	var m_dwHitEffect: int = 0
	var m_fAlpha: float = 1.0
	var m_kAttachedModels: Dictionary = {}  # int(part) -> Dictionary(bone, inst, src_part)

	# InstanceBase.cpp:173 CInstanceBase::SHORSE::SHORSE
	func _init() -> void:
		__Initialize()

	# InstanceBase.cpp:183 CInstanceBase::SHORSE::__Initialize
	func __Initialize() -> void:
		m_isMounting = false
		m_dwRace = 0
		m_fAttackSpeed = 1.0
		m_fMoveSpeed = 1.0
		m_kPPos = Vector3.ZERO
		m_dwHitEffect = 0
		m_fAlpha = 1.0
		m_kAttachedModels.clear()

	# InstanceBase.cpp:189 CInstanceBase::SHORSE::SetAttackSpeed
	func SetAttackSpeed(uAtkSpd: int) -> void:
		if not IsMounting():
			return
		m_fAttackSpeed = float(uAtkSpd) / 100.0

	# InstanceBase.cpp:198 CInstanceBase::SHORSE::SetMoveSpeed
	func SetMoveSpeed(uMovSpd: int) -> void:
		if not IsMounting():
			return
		m_fMoveSpeed = float(uMovSpd) / 100.0

	# InstanceBase.cpp:207 CInstanceBase::SHORSE::Create
	func Create(c_rkPPos: Vector3, eRace: int, eHitEffect: int) -> void:
		m_dwRace = eRace & 0xFFFFFFFF
		m_kPPos = c_rkPPos
		m_dwHitEffect = eHitEffect
		m_fAlpha = 1.0
		m_fMoveSpeed = 1.0
		m_fAttackSpeed = 1.0
		m_isMounting = true

	# InstanceBase.cpp:236 CInstanceBase::SHORSE::Destroy
	func Destroy() -> void:
		__Initialize()

	func AttachModelInstance(dwSrcPartIndex: int, c_szBoneName: String, rInstance: Variant, dwDstPartIndex: int) -> void:
		m_kAttachedModels[dwSrcPartIndex] = {
			"bone": c_szBoneName,
			"instance": rInstance,
			"dst_part": dwDstPartIndex,
		}

	func DetachModelInstance(dwSrcPartIndex: int, rInstance: Variant, dwDstPartIndex: int) -> void:
		if m_kAttachedModels.has(dwSrcPartIndex):
			var entry: Dictionary = m_kAttachedModels[dwSrcPartIndex]
			if entry.get("instance", null) == rInstance and int(entry.get("dst_part", -1)) == dwDstPartIndex:
				m_kAttachedModels.erase(dwSrcPartIndex)

	func IsSaddleAttached() -> bool:
		if not m_isMounting or not m_kAttachedModels.has(0):
			return false
		var entry: Dictionary = m_kAttachedModels[0]
		return String(entry.get("bone", "")) == "saddle"

	# InstanceBase.cpp:365 CInstanceBase::SHORSE::GetLevel
	func GetLevel() -> int:
		if not m_isMounting:
			return 0
		var mount: int = m_dwRace
		if mount >= 20101 and mount <= 20103:
			return 1
		if mount >= 20104 and mount <= 20106:
			return 2
		if (mount >= 20107 and mount <= 20118) or (mount >= 20120 and mount <= 20125):
			return 3
		if mount == 20119 or (mount >= 20219 and mount <= 20270 and mount != 20256):
			return 3
		if ((mount >= 3233 and mount <= 3241) or (mount >= 30333 and mount <= 30339)
				or mount == 31340 or mount == 31341 or (mount >= 31433 and mount <= 31439)
				or (mount >= 32440 and mount <= 32449 and mount != 32444)
				or (mount >= 33450 and mount <= 33452)):
			return 3
		if (mount >= 20205 and mount <= 20208) or mount == 20214 or mount == 20217:
			return 2
		if (mount >= 20209 and mount <= 20212) or mount == 20215 or mount == 20218 or mount == 20220:
			return 3
		return 0

	# InstanceBase.cpp:524 CInstanceBase::SHORSE::IsNewMount
	func IsNewMount() -> bool:
		return false

	# InstanceBase.cpp:539 CInstanceBase::SHORSE::CanUseSkill
	func CanUseSkill() -> bool:
		return true

	# InstanceBase.cpp:547 CInstanceBase::SHORSE::CanAttack
	func CanAttack() -> bool:
		if IsMounting():
			if GetLevel() <= 1:
				return false
		return true

	# InstanceBase.cpp:556 CInstanceBase::SHORSE::IsMounting
	func IsMounting() -> bool:
		return m_isMounting

	# InstanceBase.cpp:561 CInstanceBase::SHORSE::Deform
	func Deform() -> void:
		pass

	# InstanceBase.cpp:570 CInstanceBase::SHORSE::Render
	func Render() -> void:
		pass


# ==============================================================================
# Enums & Constants (InstanceBase.h, ActorInstance.h, RaceData.h, Packet.h)
# ==============================================================================

# GameLib/ActorInstance.h:76 CActorInstance::EType
const TYPE_ENEMY := 0
const TYPE_NPC := 1
const TYPE_STONE := 2
const TYPE_WARP := 3
const TYPE_DOOR := 4
const TYPE_BUILDING := 5
const TYPE_PC := 6
const TYPE_POLY := 7
const TYPE_HORSE := 8
const TYPE_GOTO := 9
const TYPE_OBJECT := 10

# GameLib/ActorInstance.h:91 CActorInstance::ERenderMode
const RENDER_MODE_NORMAL := 0
const RENDER_MODE_BLEND := 1
const RENDER_MODE_ADD := 2
const RENDER_MODE_MODULATE := 3

# GameLib/RaceData.h:30 CRaceData::EParts
const PART_MAIN := 0
const PART_WEAPON := 1
const PART_HEAD := 2
const PART_WEAPON_LEFT := 3
const PART_HAIR := 4
const PART_SASH := 5
const PART_AURA := 6
const PART_MAX_NUM := 7

const MAIN_RACE_MAX_NUM := 8
const SHAMAN_MOB_VNUM := 20114
const MELEY_LAIR_DUNGEON_STATUE := 6118

# InstanceBase.cpp:27
const c_fDefaultRotationSpeed := 1200.0
const c_fDefaultHorseRotationSpeed := 1500.0
const PC_DUST_RANGE := 2000.0
const NPC_DUST_RANGE := 1000.0

# EterLib/GrpMath.h
const DEGREE_DIRECTION_SAME := 0
const DEGREE_DIRECTION_RIGHT := 1
const DEGREE_DIRECTION_LEFT := 2

# Packet.h:1179
const ADD_CHARACTER_STATE_DEAD := 1 << 0
const ADD_CHARACTER_STATE_SPAWN := 1 << 1
const ADD_CHARACTER_STATE_GUNGON := 1 << 2
const ADD_CHARACTER_STATE_KILLER := 1 << 3
const ADD_CHARACTER_STATE_PARTY := 1 << 4

# Packet.h:1188
const PK_MODE_PEACE := 0
const PK_MODE_REVENGE := 1
const PK_MODE_FREE := 2
const PK_MODE_PROTECT := 3
const PK_MODE_GUILD := 4

# InstanceBase.h:75 EDirection
const DIR_NORTH := 0
const DIR_NORTHEAST := 1
const DIR_EAST := 2
const DIR_SOUTHEAST := 3
const DIR_SOUTH := 4
const DIR_SOUTHWEST := 5
const DIR_WEST := 6
const DIR_NORTHWEST := 7
const DIR_MAX_NUM := 8

# InstanceBase.h:88 FUNC_*
const FUNC_WAIT := 0
const FUNC_MOVE := 1
const FUNC_ATTACK := 2
const FUNC_COMBO := 3
const FUNC_MOB_SKILL := 4
const FUNC_EMOTION := 5
const FUNC_SKILL := 0x80

# InstanceBase.h:99 AFFECT_*
const AFFECT_YMIR := 0
const AFFECT_INVISIBILITY := 1
const AFFECT_SPAWN := 2
const AFFECT_POISON := 3
const AFFECT_SLOW := 4
const AFFECT_STUN := 5
const AFFECT_DUNGEON_READY := 6
const AFFECT_SHOW_ALWAYS := 7
const AFFECT_BUILDING_CONSTRUCTION_SMALL := 8
const AFFECT_BUILDING_CONSTRUCTION_LARGE := 9
const AFFECT_BUILDING_UPGRADE := 10
const AFFECT_MOV_SPEED_POTION := 11
const AFFECT_ATT_SPEED_POTION := 12
const AFFECT_FISH_MIND := 13
const AFFECT_JEONGWI := 14
const AFFECT_GEOMGYEONG := 15
const AFFECT_CHEONGEUN := 16
const AFFECT_GYEONGGONG := 17
const AFFECT_EUNHYEONG := 18
const AFFECT_GWIGEOM := 19
const AFFECT_GONGPO := 20
const AFFECT_JUMAGAP := 21
const AFFECT_HOSIN := 22
const AFFECT_BOHO := 23
const AFFECT_KWAESOK := 24
const AFFECT_HEUKSIN := 25
const AFFECT_MUYEONG := 26
const AFFECT_REVIVE_INVISIBILITY := 27
const AFFECT_FIRE := 28
const AFFECT_GICHEON := 29
const AFFECT_JEUNGRYEOK := 30
const AFFECT_DASH := 31
const AFFECT_PABEOP := 32
const AFFECT_FALLEN_CHEONGEUN := 33
const AFFECT_POLYMORPH := 34
const AFFECT_WAR_FLAG1 := 35
const AFFECT_WAR_FLAG2 := 36
const AFFECT_WAR_FLAG3 := 37
const AFFECT_CHINA_FIREWORK := 38
const AFFECT_PREMIUM_SILVER := 39
const AFFECT_PREMIUM_GOLD := 40
const AFFECT_RAMADAN_RING := 41
const AFFECT_PLAYER_TOP_1 := 42
const AFFECT_PLAYER_TOP_2 := 43
const AFFECT_PLAYER_TOP_3 := 44
const AFFECT_STATUE1 := 45
const AFFECT_STATUE2 := 46
const AFFECT_STATUE3 := 47
const AFFECT_STATUE4 := 48
const AFFECT_DEFENSE_WAVE_LASER := 49
const AFFECT_CHEONUN := 50
const AFFECT_CHUNWOON := 51
const AFFECT_NUM := 64
const AFFECT_HWAYEOM := AFFECT_GEOMGYEONG

# InstanceBase.h:290 STONE_SMOKE
const STONE_SMOKE1 := 0
const STONE_SMOKE2 := 1
const STONE_SMOKE3 := 2
const STONE_SMOKE4 := 3
const STONE_SMOKE5 := 4
const STONE_SMOKE6 := 5
const STONE_SMOKE7 := 6
const STONE_SMOKE8 := 7
const STONE_SMOKE_NUM := 4

# InstanceBase.h:309 WEAPON_*
const WEAPON_DUALHAND := 0
const WEAPON_ONEHAND := 1
const WEAPON_TWOHAND := 2
const WEAPON_NUM := 3

# InstanceBase.h:317 EMPIRE_*
const EMPIRE_NONE := 0
const EMPIRE_A := 1
const EMPIRE_B := 2
const EMPIRE_C := 3
const EMPIRE_NUM := 4

# InstanceBase.h:326 NAMECOLOR_*
const NAMECOLOR_MOB := 0
const NAMECOLOR_NPC := 1
const NAMECOLOR_PC := 2
const NAMECOLOR_PC_END := NAMECOLOR_PC + EMPIRE_NUM
const NAMECOLOR_NORMAL_MOB := 7
const NAMECOLOR_NORMAL_NPC := 8
const NAMECOLOR_NORMAL_PC := 9
const NAMECOLOR_NORMAL_PC_END := NAMECOLOR_NORMAL_PC + EMPIRE_NUM
const NAMECOLOR_EMPIRE_MOB := 14
const NAMECOLOR_EMPIRE_NPC := 15
const NAMECOLOR_EMPIRE_PC := 16
const NAMECOLOR_EMPIRE_PC_END := NAMECOLOR_EMPIRE_PC + EMPIRE_NUM
const NAMECOLOR_FUNC := 21
const NAMECOLOR_PK := 22
const NAMECOLOR_PVP := 23
const NAMECOLOR_PARTY := 24
const NAMECOLOR_WARP := 25
const NAMECOLOR_WAYPOINT := 26
const NAMECOLOR_METIN := 27
const NAMECOLOR_EXTRA := NAMECOLOR_FUNC + 10
const NAMECOLOR_NUM := NAMECOLOR_EXTRA + 10

# InstanceBase.h:367 ALIGNMENT_TYPE_*
const ALIGNMENT_TYPE_WHITE := 0
const ALIGNMENT_TYPE_NORMAL := 1
const ALIGNMENT_TYPE_DARK := 2

# InstanceBase.h:374 EMOTICON / TITLE
const EMOTICON_EXCLAMATION := 1
const EMOTICON_FISH := 11
const EMOTICON_NUM := 128
# ALIGN_SYSTEM_CUSTOM
const TITLE_NUM := 18
const TITLE_NONE := 4

# InstanceBase.h:388 EFFECT_REFINED_*
const EFFECT_REFINED_NONE := 0
const EFFECT_SWORD_REFINED7 := 1
const EFFECT_SWORD_REFINED8 := 2
const EFFECT_SWORD_REFINED9 := 3
const EFFECT_BOW_REFINED7 := 4
const EFFECT_BOW_REFINED8 := 5
const EFFECT_BOW_REFINED9 := 6
const EFFECT_FANBELL_REFINED7 := 7
const EFFECT_FANBELL_REFINED8 := 8
const EFFECT_FANBELL_REFINED9 := 9
const EFFECT_SMALLSWORD_REFINED7 := 10
const EFFECT_SMALLSWORD_REFINED8 := 11
const EFFECT_SMALLSWORD_REFINED9 := 12
const EFFECT_SMALLSWORD_REFINED7_LEFT := 13
const EFFECT_SMALLSWORD_REFINED8_LEFT := 14
const EFFECT_SMALLSWORD_REFINED9_LEFT := 15
const EFFECT_BODYARMOR_REFINED7 := 16
const EFFECT_BODYARMOR_REFINED8 := 17
const EFFECT_BODYARMOR_REFINED9 := 18
const EFFECT_BODYARMOR_SPECIAL := 19
const EFFECT_BODYARMOR_SPECIAL2 := 20
const EFFECT_BODYARMOR_SPECIAL3 := 21
const EFFECT_SASH := 22
const EFFECT_WINGS_NEWS1 := 23
const EFFECT_WINGS_NEWS2 := 24
const EFFECT_WINGS_NEWS3 := 25
const EFFECT_REFINED_NUM := 26

# InstanceBase.h:435 DamageFlag
const DAMAGE_NORMAL := 1 << 0
const DAMAGE_POISON := 1 << 1
const DAMAGE_DODGE := 1 << 2
const DAMAGE_BLOCK := 1 << 3
const DAMAGE_PENETRATE := 1 << 4
const DAMAGE_CRITICAL := 1 << 5

# InstanceBase.h:446 ENABLE_REFINE_ELEMENT
const EFFECT_REFINE_ELEMENT_WEAPON_SWORD := 0
const EFFECT_REFINE_ELEMENT_WEAPON_BOW := 1
const EFFECT_REFINE_ELEMENT_WEAPON_FAN := 2
const EFFECT_REFINE_ELEMENT_WEAPON_DAGGER := 3
const EFFECT_REFINE_ELEMENT_WEAPON_DAGGER_LEFT := 4
const EFFECT_REFINE_ELEMENT_WEAPON_MAX := 5

const REFINE_ELEMENT_CATEGORY_ELECT := 0
const REFINE_ELEMENT_CATEGORY_FIRE := 1
const REFINE_ELEMENT_CATEGORY_ICE := 2
const REFINE_ELEMENT_CATEGORY_WIND := 3
const REFINE_ELEMENT_CATEGORY_EARTH := 4
const REFINE_ELEMENT_CATEGORY_DARK := 5
const REFINE_ELEMENT_CATEGORY_MAX := 6

# InstanceBase.h:470 EFFECT_* (exact values matching chrmgr_constants.gd)
const EFFECT_DUST := 0
const EFFECT_STUN := 1
const EFFECT_HIT := 2
const EFFECT_FLAME_ATTACK := 3
const EFFECT_FLAME_HIT := 4
const EFFECT_FLAME_ATTACH := 5
const EFFECT_ELECTRIC_ATTACK := 6
const EFFECT_ELECTRIC_HIT := 7
const EFFECT_ELECTRIC_ATTACH := 8
const EFFECT_SPAWN_APPEAR := 9
const EFFECT_SPAWN_DISAPPEAR := 10
const EFFECT_LEVELUP := 11
const EFFECT_SKILLUP := 12
const EFFECT_HPUP_RED := 13
const EFFECT_SPUP_BLUE := 14
const EFFECT_SPEEDUP_GREEN := 15
const EFFECT_DXUP_PURPLE := 16
const EFFECT_CRITICAL := 17
const EFFECT_PENETRATE := 18
const EFFECT_BLOCK := 19
const EFFECT_DODGE := 20
const EFFECT_FIRECRACKER := 21
const EFFECT_SPIN_TOP := 22
const EFFECT_WEAPON := 23
const EFFECT_WEAPON_END := EFFECT_WEAPON + WEAPON_NUM
const EFFECT_AFFECT := 27
const EFFECT_AFFECT_GYEONGGONG := EFFECT_AFFECT + AFFECT_GYEONGGONG
const EFFECT_AFFECT_KWAESOK := EFFECT_AFFECT + AFFECT_KWAESOK
const EFFECT_AFFECT_END := EFFECT_AFFECT + AFFECT_NUM
const EFFECT_EMOTICON := 92
const EFFECT_EMOTICON_END := EFFECT_EMOTICON + EMOTICON_NUM
const EFFECT_SELECT := 221
const EFFECT_TARGET := 222
const EFFECT_EMPIRE := 223
const EFFECT_EMPIRE_END := EFFECT_EMPIRE + EMPIRE_NUM
const EFFECT_HORSE_DUST := 228
const EFFECT_REFINED := 229
const EFFECT_REFINED_END := EFFECT_REFINED + EFFECT_REFINED_NUM
const EFFECT_DAMAGE_TARGET := 256
const EFFECT_DAMAGE_NOT_TARGET := 257
const EFFECT_DAMAGE_SELFDAMAGE := 258
const EFFECT_DAMAGE_SELFDAMAGE2 := 259
const EFFECT_DAMAGE_POISON := 260
const EFFECT_DAMAGE_MISS := 261
const EFFECT_DAMAGE_TARGETMISS := 262
const EFFECT_DAMAGE_CRITICAL := 263
const EFFECT_SUCCESS := 264
const EFFECT_FAIL := 265
const EFFECT_FR_SUCCESS := 266
const EFFECT_LEVELUP_ON_14_FOR_GERMANY := 267
const EFFECT_LEVELUP_UNDER_15_FOR_GERMANY := 268
const EFFECT_PERCENT_DAMAGE1 := 269
const EFFECT_PERCENT_DAMAGE2 := 270
const EFFECT_PERCENT_DAMAGE3 := 271
const EFFECT_AUTO_HPUP := 272
const EFFECT_AUTO_SPUP := 273
const EFFECT_RAMADAN_RING_EQUIP := 274
const EFFECT_HALLOWEEN_CANDY_EQUIP := 275
const EFFECT_HAPPINESS_RING_EQUIP := 276
const EFFECT_LOVE_PENDANT_EQUIP := 277
const EFFECT_SASH_SUCCEDED := 278
const EFFECT_SASH_EQUIP := 279
const EFFECT_SELECT_PRIVATE_SHOP := 280
const EFFECT_HEALER := 281
const EFFECT_TEMP := 282
const EFEKT_BOSSA := 283
const EFFECT_REFINE_ELEMENT := 284
const EFFECT_REFINE_ELEMENT_END := EFFECT_REFINE_ELEMENT + (EFFECT_REFINE_ELEMENT_WEAPON_MAX * REFINE_ELEMENT_CATEGORY_MAX)
const EFFECT_NUM := EFFECT_REFINE_ELEMENT_END + 1

# InstanceBase.h:572 DUEL_*
const DUEL_NONE := 0
const DUEL_CANNOTATTACK := 1
const DUEL_START := 2

# InstanceBase.cpp:36 BOSS vnums & resource vnums
const _BOSS_RACES: Dictionary = {
	691: true, 692: true, 693: true, 791: true, 991: true, 992: true, 993: true,
	1091: true, 1092: true, 1093: true, 1094: true, 1095: true, 1191: true, 1192: true,
	1304: true, 1306: true, 1307: true, 1901: true, 1902: true, 1903: true,
	2191: true, 2206: true, 2207: true, 2291: true, 2306: true, 2307: true,
	2492: true, 2493: true, 2494: true, 2598: true,
	3090: true, 3091: true, 3190: true, 3191: true, 3290: true, 3291: true,
	3390: true, 3391: true, 3490: true, 3491: true, 3590: true, 3591: true,
	3595: true, 3596: true, 3690: true, 3691: true, 3790: true, 3791: true,
	3890: true, 3891: true, 5001: true, 5002: true, 5004: true,
	5161: true, 5162: true, 5163: true, 6091: true, 6191: true,
}

const _EFEKT_BOSSA_RACES: Dictionary = {
	591: true, 592: true, 691: true, 692: true, 791: true, 793: true,
	1091: true, 1092: true, 1096: true, 1191: true, 1192: true,
	1304: true, 1306: true, 1334: true, 1901: true, 1902: true, 1907: true,
	2091: true, 2101: true, 2191: true, 2206: true, 2207: true, 2306: true,
	2492: true, 2495: true, 2591: true, 2595: true, 2596: true,
	3090: true, 3091: true, 3190: true, 3191: true, 3290: true, 3291: true,
	3390: true, 3391: true, 3490: true, 3491: true, 3590: true, 3591: true,
	3595: true, 3596: true, 3690: true, 3691: true, 3790: true, 3791: true,
	3890: true, 3891: true, 5001: true, 5002: true, 5161: true, 5162: true, 5163: true,
}


# ==============================================================================
# Static Global Tables (InstanceBaseEffect.cpp, InstanceBase.cpp)
# ==============================================================================
static var ms_fDustGap: float = 250.0
static var ms_fHorseDustGap: float = 500.0
static var ms_astAffectEffectAttachBone: Dictionary = {}  # int -> String
static var ms_astAffectEffectName: Dictionary = {}        # int -> String
static var ms_adwCRCAffectEffect: Dictionary = {}         # int -> int
static var ms_abCacheAffectEffect: Dictionary = {}        # int -> bool
static var g_akD3DXClrTitle: Dictionary = {}              # int -> Color
static var g_akD3DXClrName: Dictionary = {}               # int -> Color
static var g_TitleNameMap: Dictionary = {}                # int -> String
static var g_kSet_dwPVPReadyKey: Dictionary = {}          # int -> true
static var g_kSet_dwPVPKey: Dictionary = {}               # int -> true
static var g_kSet_dwGVGKey: Dictionary = {}               # int -> true
static var g_kSet_dwDUELKey: Dictionary = {}              # int -> true
static var g_isEmpireNameMode: bool = false
static var ms_isDirLine: bool = false
static var ms_dwUpdateCounter: int = 0
static var ms_dwRenderCounter: int = 0
static var ms_dwDeformCounter: int = 0
static var _ms_nextEffectInstanceID: int = 1


# ==============================================================================
# Instance Fields (superset of SInstance fields expected by introSelect/introCreate)
# ==============================================================================
var m_dwVirtualID: int = 0
var m_stName: String = ""
var m_dwRace: int = 0
var m_dwArmor: int = 0
var m_dwWeapon: int = 0
var m_dwHair: int = 0
var m_dwSash: int = 0
var m_dwAura: int = 0
var m_fRotation: float = 0.0
var m_isShow: bool = true
var m_iMotionMode: int = 0
var m_wLoopMotion: int = 0
## [motion index, blend time] in the order PushOnceMotion asked for them.
var m_kOnceMotions: Array = []

# Full CInstanceBase state
var m_awPart: Array[int] = [0, 0, 0, 0, 0, 0, 0]
var m_eType: int = TYPE_PC
var m_eRaceType: int = TYPE_PC
var m_eShape: int = 0
var m_dwVirtualNumber: int = 0
var m_dwLevel: int = 0
var m_dwConquerorLevel: int = 0
var m_dwEmpireID: int = 0
var m_dwGuildID: int = 0
var m_dwNewIsGuildName: int = 0
var m_bLanguage: int = 0
var m_bRefineElementType: int = 0
var m_byPremium: int = 0
var m_iPremiumTime: int = 0
var m_sAlignment: int = 0
var m_byPKMode: int = PK_MODE_PEACE
var m_isKiller: bool = false
var m_isPartyMember: bool = false
var m_dwDuelMode: int = DUEL_NONE
var m_dwShaman: bool = false
var m_isTextTail: bool = false
var m_IsAlwaysRender: bool = false

# Affects & Effects
var m_kAffectFlagContainer: CAffectFlagContainer = CAffectFlagContainer.new()
var m_adwCRCAffectEffect: Dictionary = {}      # affect_idx -> attached_eid
var m_kEffectContainer: Dictionary = {}        # effect_key -> attached_eid
var m_kAttachedEffects: Dictionary = {}        # eid -> Dictionary metadata
var m_kStoneSmokeEftID: int = 0
var m_dwGeomgyeongEffect: int = 0
var m_swordRefineEffectRight: int = 0
var m_swordRefineEffectLeft: int = 0
var m_armorRefineEffect: int = 0
var m_dwSashEffect: int = 0
var m_auraRefineEffect: int = 0
var m_dwEmoticonTime: int = 0
var m_dwLastEmoticon: int = -1

# Position, Movement & Rotation (Metin2 cm Z-up)
var m_kPPosCur: Vector3 = Vector3.ZERO
var m_kPPosSrc: Vector3 = Vector3.ZERO
var m_kPPosDst: Vector3 = Vector3.ZERO
var m_kPPosLast: Vector3 = Vector3.ZERO
var m_kPPosDust: Vector3 = Vector3.ZERO
var m_kPPosBlending: Vector3 = Vector3.ZERO
var m_bIsBlending: bool = false
var m_v3BlendingLastPos: Vector3 = Vector3.ZERO
var m_fBlendingTime: float = 0.0
var m_v3Movement: Vector3 = Vector3.ZERO
var m_fAdvancingRotation: float = 0.0
var m_fDstRot: float = 0.0
var m_fTargetRotation: float = 0.0
var m_fRotX: float = 0.0
var m_fRotY: float = 0.0
var m_fRotSpd: float = c_fDefaultRotationSpeed
var m_fMaxRotSpd: float = c_fDefaultRotationSpeed
var m_iRotatingDirection: int = DEGREE_DIRECTION_SAME
var m_fAttackSpeed: float = 1.0
var m_fMoveSpeed: float = 1.0
var m_isGoing: bool = false
var m_isWalking: bool = false
var m_isRunMode: bool = true
var m_isPushing: bool = false
var m_isSyncing: bool = false
var m_isSkipCollision: bool = false
var m_isInSafe: bool = false

# Action / Combat / Motion state
var m_isDead: bool = false
var m_isStun: bool = false
var m_isSleep: bool = false
var m_isFaint: bool = false
var m_isParalysis: bool = false
var m_isResistFallen: bool = false
var m_isAttacking: bool = false
var m_isNormalAttacking: bool = false
var m_isComboAttacking: bool = false
var m_isAttacked: bool = false
var m_isKnockDown: bool = false
var m_isUsingSkill: bool = false
var m_isUsingMovingSkill: bool = false
var m_canCancelSkill: bool = false
var m_isActingEmotion: bool = false
var m_isFishing: bool = false
var m_isLock: bool = false
var m_dwCurrentMotionIndex: int = 0
var m_kMotionQueue: Array = []
var m_fLocalTime: float = 0.0
var m_uComboType: int = 0
var m_dwComboIndex: int = 0
var m_dwLastComboIndex: int = 0
var m_isPreInput: bool = false
var m_fAttackElapsedTime: float = 0.0
var m_fReachScale: float = 1.0
var m_v3Scale: Vector3 = Vector3.ONE
var m_v3ScalePosition: Vector3 = Vector3.ZERO
var m_v3FishingPos: Vector3 = Vector3.ZERO
var m_dwOwnerVID: int = 0
var m_dwAdvActorVID: int = 0
var m_dwLastDmgActorVID: int = 0
var m_nAverageNetworkGap: int = 0
var m_dwNextUpdateHeightTime: int = 0
var m_bEnableTCPState: bool = true
var m_kMovAfterFunc: Dictionary = {"eFunc": FUNC_WAIT, "uArg": 0, "uArgExpanded": 0, "kPosDst": Vector3.ZERO}
var m_kQue_kCmdNew: Array = []
var m_DamageQueue: Array = []
var m_iLastDamage: int = 0
var m_iTotalDamageReceived: int = 0
var m_bDamageEffectType: bool = false
var m_kFlyTargets: Array = []
var m_kEventHandler: Variant = null

# Render Mode & Bounds
var m_iRenderMode: int = RENDER_MODE_NORMAL
var m_kAddColor: Color = Color(1.0, 1.0, 1.0, 1.0)
var m_fAlpha: float = 1.0
var m_kSpecularInfo: Dictionary = {}  # part -> {"enable": bool, "alpha": float, "force": bool}
var m_strWeaponTraceTexture: String = ""
var m_bWeaponTraceUseTexture: bool = false
var m_bWeaponTraceUseAlpha: bool = false
var m_v3BoundMin: Vector3 = Vector3(-50.0, -50.0, 0.0)
var m_v3BoundMax: Vector3 = Vector3(50.0, 50.0, 180.0)
var m_bPickHitTest: bool = false  # Deterministic picking flag for headless & ray tests

# Horse & 3D Bridge
var m_kHorse: SHorse = SHorse.new()
## Live ActorInstance Node3D when a 3D scene root is attached to CPythonCharacterManager.
var m_pkActorNode: Node3D = null


# ==============================================================================
# Static Helpers & Math
# ==============================================================================

# InstanceBase.cpp:159 IsWall
static func IsWall(race: int) -> bool:
	return race >= 14201 and race <= 14204


# InstanceBase.h:1419 RaceToJob
static func RaceToJob(race: int) -> int:
	const JOB_NUM := 4
	return race % JOB_NUM


# InstanceBase.h:1425 RaceToSex
static func RaceToSex(race: int) -> int:
	match race:
		0, 2, 5, 7:
			return 1
		1, 3, 4, 6:
			return 0
	return 0


## Metin2 Pixel Space (px, py, pz) cm -> Godot World Space (px*0.01, pz*0.01, +py*0.01) m Y-up.
## Matches TerrainChunk/MapOutdoor (+X East, +Y Up, +Z South = +PixelY = -D3DRenderY).
static func Metin2ToGodotPos(m2_pos: Vector3) -> Vector3:
	return Vector3(m2_pos.x * 0.01, m2_pos.z * 0.01, m2_pos.y * 0.01)

static func ClampDegree(fDegree: float) -> float:
	var deg: float = fmod(fDegree, 360.0)
	if deg < 0.0:
		deg += 360.0
	return deg


static func GetDegreeDifference(fSource: float, fTarget: float) -> float:
	var s: float = ClampDegree(fSource)
	var t: float = ClampDegree(fTarget)
	var diff: float = absf(s - t)
	if diff > 180.0:
		diff = 360.0 - diff
	return diff


static func GetRotatingDirection(fSource: float, fTarget: float) -> int:
	var s: float = ClampDegree(fSource)
	var t: float = ClampDegree(fTarget)
	var diff: float = fmod(t - s + 360.0, 360.0)
	if diff < 0.001 or diff > 359.999:
		return DEGREE_DIRECTION_SAME
	if diff <= 180.0:
		return DEGREE_DIRECTION_LEFT
	return DEGREE_DIRECTION_RIGHT


# InstanceBaseBattle.cpp:7 NEW_UnsignedDegreeToSignedDegree
static func NEW_UnsignedDegreeToSignedDegree(fUD: float) -> float:
	if fUD > 180.0:
		return -(360.0 - fUD)
	if fUD < -180.0:
		return 360.0 + fUD
	return fUD


# InstanceBaseBattle.cpp:20 NEW_GetSignedDegreeFromDirPixelPosition
static func NEW_GetSignedDegreeFromDirPixelPosition(kPPosDir: Vector3) -> float:
	var vtDir := Vector3(kPPosDir.x, -kPPosDir.y, kPPosDir.z)
	if vtDir.length_squared() < 1e-8:
		return 0.0
	var vtDirNormal := vtDir.normalized()
	var dotVal: float = clampf(vtDirNormal.dot(Vector3(0.0, -1.0, 0.0)), -1.0, 1.0)
	var fDirRot: float = rad_to_deg(acos(dotVal))
	if vtDirNormal.x < 0.0:
		fDirRot = -fDirRot
	return fDirRot


# InstanceBaseMovement.cpp:54 CInstanceBase_GetDegreeFromPosition
static func GetDegreeFromPosition(x: float, y: float) -> float:
	var vtDir := Vector3(floor(x), floor(y), 0.0)
	if vtDir.length_squared() < 1e-8:
		return 0.0
	vtDir = vtDir.normalized()
	var dotVal: float = clampf(vtDir.dot(Vector3(0.0, -1.0, 0.0)), -1.0, 1.0)
	var ret: float = rad_to_deg(acos(dotVal))
	if vtDir.x < 0.0:
		ret = 360.0 - ret
	return ret


# ==============================================================================
# Static System Management (InstanceBase.cpp, InstanceBaseEffect.cpp)
# ==============================================================================

# InstanceBase.cpp:1058 CInstanceBase::New
static func New() -> CInstanceBase:
	return CInstanceBase.new()


# InstanceBase.cpp:1063 CInstanceBase::Delete
static func Delete(pkInst: CInstanceBase) -> void:
	if pkInst != null:
		pkInst.Destroy()


# InstanceBase.cpp:1049 CInstanceBase::CreateSystem
static func CreateSystem(_uCapacity: int = 0) -> void:
	ms_adwCRCAffectEffect.clear()
	ms_astAffectEffectAttachBone.clear()
	ms_astAffectEffectName.clear()
	ms_abCacheAffectEffect.clear()
	ms_fDustGap = 250.0
	ms_fHorseDustGap = 500.0


# InstanceBase.cpp:1044 CInstanceBase::DestroySystem
static func DestroySystem() -> void:
	ClearPVPKeySystem()


# InstanceBase.cpp:1503 CInstanceBase::ResetPerformanceCounter
static func ResetPerformanceCounter() -> void:
	ms_dwUpdateCounter = 0
	ms_dwRenderCounter = 0
	ms_dwDeformCounter = 0


# InstanceBase.cpp:1491 CInstanceBase::GetInfo
static func GetInfo() -> String:
	return "Inst - UC %d, RC %d Pool - 0 " % [ms_dwUpdateCounter, ms_dwRenderCounter]


# InstanceBaseEffect.cpp:1174 CInstanceBase::RegisterEffect
static func RegisterEffect(eEftType: int, c_szEftAttachBone: String, c_szEftName: String, isCache: bool = false) -> bool:
	if eEftType < 0 or eEftType >= EFFECT_NUM:
		return false
	ms_astAffectEffectAttachBone[eEftType] = c_szEftAttachBone
	ms_astAffectEffectName[eEftType] = c_szEftName
	ms_abCacheAffectEffect[eEftType] = isCache
	ms_adwCRCAffectEffect[eEftType] = (hash(c_szEftName) & 0x7FFFFFFF) + 1
	return true


# InstanceBaseEffect.cpp:1192 CInstanceBase::RegisterTitleName
static func RegisterTitleName(iIndex: int, c_szTitleName: String) -> void:
	g_TitleNameMap[iIndex] = c_szTitleName


static func GetTitleName(iIndex: int) -> String:
	return String(g_TitleNameMap.get(iIndex, ""))


static func _RGBToColor(r: int, g: int, b: int) -> Color:
	return Color(float(r & 0xFF) / 255.0, float(g & 0xFF) / 255.0, float(b & 0xFF) / 255.0, 1.0)


# InstanceBaseEffect.cpp:1207 CInstanceBase::RegisterNameColor
static func RegisterNameColor(uIndex: int, r: int, g: int, b: int) -> bool:
	if uIndex < 0 or uIndex >= NAMECOLOR_NUM:
		return false
	g_akD3DXClrName[uIndex] = _RGBToColor(r, g, b)
	return true


# InstanceBaseEffect.cpp:1216 CInstanceBase::RegisterTitleColor
static func RegisterTitleColor(uIndex: int, r: int, g: int, b: int) -> bool:
	if uIndex < 0 or uIndex >= TITLE_NUM:
		return false
	g_akD3DXClrTitle[uIndex] = _RGBToColor(r, g, b)
	return true


# InstanceBaseEffect.cpp:32 CInstanceBase::SetEmpireNameMode
static func SetEmpireNameMode(isEnable: bool) -> void:
	g_isEmpireNameMode = isEnable
	if isEnable:
		if g_akD3DXClrName.has(NAMECOLOR_EMPIRE_MOB):
			g_akD3DXClrName[NAMECOLOR_MOB] = g_akD3DXClrName[NAMECOLOR_EMPIRE_MOB]
		if g_akD3DXClrName.has(NAMECOLOR_EMPIRE_NPC):
			g_akD3DXClrName[NAMECOLOR_NPC] = g_akD3DXClrName[NAMECOLOR_EMPIRE_NPC]
		if g_akD3DXClrName.has(NAMECOLOR_NORMAL_PC):
			g_akD3DXClrName[NAMECOLOR_PC] = g_akD3DXClrName[NAMECOLOR_NORMAL_PC]
		for uEmpire: int in range(1, EMPIRE_NUM):
			if g_akD3DXClrName.has(NAMECOLOR_EMPIRE_PC + uEmpire):
				g_akD3DXClrName[NAMECOLOR_PC + uEmpire] = g_akD3DXClrName[NAMECOLOR_EMPIRE_PC + uEmpire]
	else:
		if g_akD3DXClrName.has(NAMECOLOR_NORMAL_MOB):
			g_akD3DXClrName[NAMECOLOR_MOB] = g_akD3DXClrName[NAMECOLOR_NORMAL_MOB]
		if g_akD3DXClrName.has(NAMECOLOR_NORMAL_NPC):
			g_akD3DXClrName[NAMECOLOR_NPC] = g_akD3DXClrName[NAMECOLOR_NORMAL_NPC]
		for uEmpire: int in range(0, EMPIRE_NUM):
			if g_akD3DXClrName.has(NAMECOLOR_NORMAL_PC):
				g_akD3DXClrName[NAMECOLOR_PC + uEmpire] = g_akD3DXClrName[NAMECOLOR_NORMAL_PC]


# InstanceBaseEffect.cpp:54 CInstanceBase::GetIndexedNameColor
static func GetIndexedNameColor(eNameColor: int) -> Color:
	if eNameColor < 0 or eNameColor >= NAMECOLOR_NUM:
		return Color(1.0, 1.0, 1.0, 1.0)
	if g_akD3DXClrName.has(eNameColor):
		return g_akD3DXClrName[eNameColor] as Color
	return Color(1.0, 1.0, 1.0, 1.0)


# InstanceBaseEffect.cpp:1100 CInstanceBase::SetDustGap
static func SetDustGap(fDustGap: float) -> void:
	ms_fDustGap = fDustGap


# InstanceBaseEffect.cpp:1105 CInstanceBase::SetHorseDustGap
static func SetHorseDustGap(fDustGap: float) -> void:
	ms_fHorseDustGap = fDustGap


# InstanceBaseEffect.cpp:412 CInstanceBase::ClearPVPKeySystem
static func ClearPVPKeySystem() -> void:
	g_kSet_dwPVPReadyKey.clear()
	g_kSet_dwPVPKey.clear()
	g_kSet_dwGVGKey.clear()
	g_kSet_dwDUELKey.clear()


# InstanceBaseEffect.cpp:454 CInstanceBase::__GetPVPKey
static func __GetPVPKey(dwVIDSrc: int, dwVIDDst: int) -> int:
	var a: int = dwVIDSrc & 0xFFFFFFFF
	var b: int = dwVIDDst & 0xFFFFFFFF
	if a > b:
		var tmp: int = a
		a = b
		b = tmp
	var h: int = 0
	for shift: int in [0, 8, 16, 24]:
		h = ((h * 16777619) & 0xFFFFFFFF) ^ ((a >> shift) & 0xFF)
	for shift: int in [0, 8, 16, 24]:
		h = ((h * 16777619) & 0xFFFFFFFF) ^ ((b >> shift) & 0xFF)
	return h


# InstanceBaseEffect.cpp:420 CInstanceBase::InsertPVPKey
static func InsertPVPKey(dwVIDSrc: int, dwVIDDst: int) -> void:
	g_kSet_dwPVPKey[__GetPVPKey(dwVIDSrc, dwVIDDst)] = true


# InstanceBaseEffect.cpp:427 CInstanceBase::InsertPVPReadyKey
static func InsertPVPReadyKey(dwVIDSrc: int, dwVIDDst: int) -> void:
	# Defect: InstanceBaseEffect.cpp:427 inserted into g_kSet_dwPVPKey instead of
	# g_kSet_dwPVPReadyKey, causing __FindPVPReadyKey to always return false.
	g_kSet_dwPVPReadyKey[__GetPVPKey(dwVIDSrc, dwVIDDst)] = true


# InstanceBaseEffect.cpp:434 CInstanceBase::RemovePVPKey
static func RemovePVPKey(dwVIDSrc: int, dwVIDDst: int) -> void:
	g_kSet_dwPVPKey.erase(__GetPVPKey(dwVIDSrc, dwVIDDst))


# InstanceBaseEffect.cpp:441 CInstanceBase::InsertGVGKey
static func InsertGVGKey(dwSrcGuildVID: int, dwDstGuildVID: int) -> void:
	g_kSet_dwGVGKey[__GetPVPKey(dwSrcGuildVID, dwDstGuildVID)] = true


# InstanceBaseEffect.cpp:447 CInstanceBase::RemoveGVGKey
static func RemoveGVGKey(dwSrcGuildVID: int, dwDstGuildVID: int) -> void:
	g_kSet_dwGVGKey.erase(__GetPVPKey(dwSrcGuildVID, dwDstGuildVID))


# InstanceBaseEffect.cpp:452 CInstanceBase::InsertDUELKey
static func InsertDUELKey(dwVIDSrc: int, dwVIDDst: int) -> void:
	g_kSet_dwDUELKey[__GetPVPKey(dwVIDSrc, dwVIDDst)] = true


static func __FindPVPKey(dwVIDSrc: int, dwVIDDst: int) -> bool:
	return g_kSet_dwPVPKey.has(__GetPVPKey(dwVIDSrc, dwVIDDst))


static func __FindPVPReadyKey(dwVIDSrc: int, dwVIDDst: int) -> bool:
	return g_kSet_dwPVPReadyKey.has(__GetPVPKey(dwVIDSrc, dwVIDDst))


static func __FindGVGKey(dwSrcGuildID: int, dwDstGuildID: int) -> bool:
	return g_kSet_dwGVGKey.has(__GetPVPKey(dwSrcGuildID, dwDstGuildID))


static func __FindDUELKey(dwVIDSrc: int, dwVIDDst: int) -> bool:
	return g_kSet_dwDUELKey.has(__GetPVPKey(dwVIDSrc, dwVIDDst))


# ==============================================================================
# Construction, Initialization, Create, Destroy
# ==============================================================================

# InstanceBase.cpp:4156 CInstanceBase::CInstanceBase
func _init() -> void:
	__Initialize()


# InstanceBase.cpp:4052 CInstanceBase::__Initialize
func __Initialize() -> void:
	m_dwGeomgyeongEffect = 0
	m_kStoneSmokeEftID = 0
	m_kEffectContainer.clear()
	m_kAttachedEffects.clear()
	m_adwCRCAffectEffect.clear()
	m_fMaxRotSpd = c_fDefaultRotationSpeed
	m_fRotSpd = c_fDefaultRotationSpeed
	m_kEventHandler = null

	m_kAffectFlagContainer.Clear()

	m_dwVirtualID = 0
	m_dwLevel = 0
	m_dwConquerorLevel = 0
	m_dwGuildID = 0
	m_dwNewIsGuildName = 0
	m_dwEmpireID = 0
	m_bLanguage = 0
	m_bRefineElementType = 0

	m_eType = TYPE_PC
	m_eRaceType = TYPE_PC
	m_eShape = 0
	m_dwRace = 0
	m_dwVirtualNumber = 0

	m_dwArmor = 0
	m_dwWeapon = 0
	m_dwHair = 0
	m_dwSash = 0
	m_dwAura = 0
	m_awPart = [0, 0, 0, 0, 0, 0, 0]

	m_fRotation = 0.0
	m_fAdvancingRotation = 0.0
	m_fDstRot = 0.0
	m_fTargetRotation = 0.0
	m_fRotX = 0.0
	m_fRotY = 0.0
	m_isShow = true
	m_iMotionMode = 0
	m_wLoopMotion = 0
	m_kOnceMotions.clear()
	m_kMotionQueue.clear()

	m_kPPosCur = Vector3.ZERO
	m_kPPosSrc = Vector3.ZERO
	m_kPPosDst = Vector3.ZERO
	m_kPPosLast = Vector3.ZERO
	m_kPPosDust = Vector3.ZERO
	m_kPPosBlending = Vector3.ZERO
	m_bIsBlending = false
	m_v3BlendingLastPos = Vector3.ZERO
	m_fBlendingTime = 0.0
	m_v3Movement = Vector3.ZERO

	m_dwAdvActorVID = 0
	m_dwLastDmgActorVID = 0
	m_nAverageNetworkGap = 0
	m_dwNextUpdateHeightTime = 0
	m_iRotatingDirection = DEGREE_DIRECTION_SAME
	m_isTextTail = false
	m_isGoing = false
	m_isWalking = false
	m_isRunMode = true
	m_isPushing = false
	m_isSyncing = false
	m_isSkipCollision = false
	m_isInSafe = false

	m_isDead = false
	m_isStun = false
	m_isSleep = false
	m_isFaint = false
	m_isParalysis = false
	m_isResistFallen = false
	m_isAttacking = false
	m_isNormalAttacking = false
	m_isComboAttacking = false
	m_isAttacked = false
	m_isKnockDown = false
	m_isUsingSkill = false
	m_isUsingMovingSkill = false
	m_canCancelSkill = false
	m_isActingEmotion = false
	m_isFishing = false
	m_isLock = false
	m_dwCurrentMotionIndex = 0
	m_fLocalTime = 0.0
	m_fAttackSpeed = 1.0
	m_fMoveSpeed = 1.0
	m_uComboType = 0
	m_dwComboIndex = 0
	m_dwLastComboIndex = 0
	m_fAttackElapsedTime = 0.0
	m_fReachScale = 1.0
	m_v3Scale = Vector3.ONE
	m_v3ScalePosition = Vector3.ZERO
	m_dwOwnerVID = 0

	m_kQue_kCmdNew.clear()
	m_DamageQueue.clear()
	m_iLastDamage = 0
	m_iTotalDamageReceived = 0
	m_kFlyTargets.clear()
	m_kMovAfterFunc = {"eFunc": FUNC_WAIT, "uArg": 0, "uArgExpanded": 0, "kPosDst": Vector3.ZERO}

	m_swordRefineEffectRight = 0
	m_swordRefineEffectLeft = 0
	m_armorRefineEffect = 0
	m_dwSashEffect = 0
	m_auraRefineEffect = 0

	m_sAlignment = 0
	m_byPKMode = PK_MODE_PEACE
	m_isKiller = false
	m_isPartyMember = false
	m_bEnableTCPState = true
	m_dwShaman = false
	m_stName = ""
	m_bDamageEffectType = false
	m_dwDuelMode = DUEL_NONE
	m_dwEmoticonTime = 0
	m_dwLastEmoticon = -1
	m_IsAlwaysRender = false
	m_byPremium = 0
	m_iPremiumTime = 0

	m_iRenderMode = RENDER_MODE_NORMAL
	m_kAddColor = Color(1.0, 1.0, 1.0, 1.0)
	m_fAlpha = 1.0
	m_kSpecularInfo.clear()
	m_strWeaponTraceTexture = ""
	m_bWeaponTraceUseTexture = false
	m_bWeaponTraceUseAlpha = false
	m_v3BoundMin = Vector3(-50.0, -50.0, 0.0)
	m_v3BoundMax = Vector3(50.0, 50.0, 180.0)
	m_bPickHitTest = false
	m_kHorse.__Initialize()


# InstanceBase.cpp:1129 CInstanceBase::Create
func Create(c_rkCreateData: SCreateData) -> bool:
	if c_rkCreateData == null:
		return false

	# __ENABLE_SHAMAN_SYSTEM__
	if c_rkCreateData.m_dwRace == SHAMAN_MOB_VNUM:
		SetInstanceType(TYPE_PC)
		if not SetRace(3):
			return false
		SetShaman()
	else:
		SetInstanceType(c_rkCreateData.m_bType)
		if not SetRace(c_rkCreateData.m_dwRace):
			return false

	SetVirtualID(c_rkCreateData.m_dwVID)

	if c_rkCreateData.m_isMain:
		SetMainInstance()

	if IsGuildWall():
		var center: Vector2i = c_rkCreateData.m_kAffectFlags.ConvertToPosition()
		var center_z: float = __GetBackgroundHeight(float(center.x), float(center.y))
		NEW_SetPixelPosition(Vector3(float(c_rkCreateData.m_lPosX), float(c_rkCreateData.m_lPosY), center_z))
	else:
		SCRIPT_SetPixelPosition(float(c_rkCreateData.m_lPosX), float(c_rkCreateData.m_lPosY))

	if c_rkCreateData.m_dwMountVnum != 0:
		MountHorse(c_rkCreateData.m_dwMountVnum)

	SetArmor(c_rkCreateData.m_dwArmor)

	if IsPC() or IsShaman():
		SetHair(c_rkCreateData.m_dwHair)
		# ENABLE_SASH_SYSTEM
		SetSash(c_rkCreateData.m_dwSash)
		# ENABLE_AURA_SYSTEM
		SetAura(c_rkCreateData.m_dwAura)
		# ENABLE_REFINE_ELEMENT
		SetRefineElementType(c_rkCreateData.m_bRefineElementType)
		# ENABLE_MULTI_LANGUAGE_SYSTEM
		SetLanguage(c_rkCreateData.m_bLanguage)
		SetWeapon(c_rkCreateData.m_dwWeapon)

	__Create_SetName(c_rkCreateData)

	m_dwLevel = c_rkCreateData.m_dwLevel
	# ENABLE_CONQUEROR_LEVEL
	m_dwConquerorLevel = c_rkCreateData.m_dwConquerorLevel
	m_dwGuildID = c_rkCreateData.m_dwGuildID
	m_dwEmpireID = c_rkCreateData.m_dwEmpireID
	# ENABLE_SHOW_LIDER_AND_GENERAL_GUILD
	m_dwNewIsGuildName = c_rkCreateData.m_dwNewIsGuildName

	SetVirtualNumber(c_rkCreateData.m_dwRace)
	SetRotation(c_rkCreateData.m_fRot)

	SetAlignment(c_rkCreateData.m_sAlignment)
	SetPKMode(c_rkCreateData.m_byPKMode)
	SetMoveSpeed(c_rkCreateData.m_dwMovSpd)
	SetAttackSpeed(c_rkCreateData.m_dwAtkSpd)
	SetLevelText(c_rkCreateData.m_dwLevel)

	# ENABLE_PREMIUM_PLAYERS
	SetPremiumPlayer(c_rkCreateData.m_byPremium)
	SetPremiumPlayerTime(c_rkCreateData.m_iPremiumTime)

	if not IsGuildWall():
		SetAffectFlagContainer(c_rkCreateData.m_kAffectFlags)

	AttachTextTail()
	RefreshTextTail()

	if (c_rkCreateData.m_dwStateFlags & ADD_CHARACTER_STATE_SPAWN) != 0:
		if IsAffect(AFFECT_SPAWN):
			__AttachEffect(EFFECT_SPAWN_APPEAR)
		if IsPC():
			Refresh(chr_constants.MOTION_WAIT, true)
		else:
			Refresh(chr_constants.MOTION_SPAWN, false)
	else:
		Refresh(chr_constants.MOTION_WAIT, true)

	__AttachEmpireEffect(c_rkCreateData.m_dwEmpireID)
	RegisterBoundingSphere()

	if _EFEKT_BOSSA_RACES.has(m_dwRace):
		__AttachEfektBossa()

	if (c_rkCreateData.m_dwStateFlags & ADD_CHARACTER_STATE_DEAD) != 0:
		m_isDead = true

	SetStateFlags(c_rkCreateData.m_dwStateFlags)
	__AttachHorseSaddle()

	# 3D Bridge: instantiate & sync ActorInstance if scene root is present
	_EnsureActorNode()
	_SyncActorNodeFull()
	return true


# InstanceBase.cpp:4024 CInstanceBase::Destroy
func Destroy() -> void:
	DetachTextTail()
	DismountHorse()
	m_kQue_kCmdNew.clear()
	__EffectContainer_Destroy()
	__StoneSmoke_Destroy()
	if __IsMainInstance():
		__ClearMainInstance()
	_DestroyActorNode()
	__Initialize()


# InstanceBase.cpp:4014 CInstanceBase::CreateDeviceObjects
func CreateDeviceObjects() -> bool:
	return true


# InstanceBase.cpp:4019 CInstanceBase::DestroyDeviceObjects
func DestroyDeviceObjects() -> void:
	pass


# ==============================================================================
# 3D ActorInstance Bridge (Optional; no-op when CPythonCharacterManager scene root is null)
# ==============================================================================

func GetActorNode() -> Node3D:
	return m_pkActorNode


func _EnsureActorNode() -> void:
	if m_pkActorNode != null and is_instance_valid(m_pkActorNode):
		return
	var mgr: CPythonCharacterManager = CPythonCharacterManager.Instance()
	var scene_root: Node3D = mgr.GetSceneRoot()
	if scene_root == null or not is_instance_valid(scene_root):
		return
	var actor_script: GDScript = load("res://scripts/actors/actor_instance.gd") as GDScript
	if actor_script == null:
		return
	var node: Node3D = actor_script.new() as Node3D
	if node == null:
		return
	scene_root.add_child(node)
	m_pkActorNode = node
	var mo: Node3D = mgr.GetMapOutdoor()
	if mo != null and m_pkActorNode.has_method("set_map_outdoor"):
		m_pkActorNode.call("set_map_outdoor", mo)
	var cw: Node = mgr.GetCollisionWorld()
	if cw != null and m_pkActorNode.has_method("set_collision_world"):
		m_pkActorNode.call("set_collision_world", cw)
	var em: Node3D = mgr.GetEffectManager()
	if em != null and m_pkActorNode.has_method("set_effect_manager"):
		m_pkActorNode.call("set_effect_manager", em)
	var info: Dictionary = {
		"vid": m_dwVirtualID,
		"race": m_dwRace,
		"name": m_stName,
		"type": m_eType,
		"level": m_dwLevel,
		"empire": m_dwEmpireID,
		"is_pc": IsPC(),
		"is_gm": IsGameMaster(),
		"is_main": __IsMainInstance(),
		"move_speed": int(round(m_fMoveSpeed * 100.0)),
		"attack_speed": int(round(m_fAttackSpeed * 100.0)),
		"is_dead": m_isDead,
		"armor_vnum": m_dwArmor,
		"weapon_vnum": m_dwWeapon,
		"hair_idx": m_dwHair,
		"sash_vnum": m_dwSash,
		"aura_vnum": m_dwAura,
		"mount_vnum": m_kHorse.m_dwRace if m_kHorse.IsMounting() else 0,
		"rot_deg": m_fRotation,
	}
	var gpos: Vector3 = Metin2ToGodotPos(m_kPPosCur)
	if m_pkActorNode.is_inside_tree():
		info["pos"] = gpos
	m_pkActorNode.call("init_from_info", info)
	if not m_pkActorNode.is_inside_tree():
		m_pkActorNode.position = gpos
	var rm: Variant = mgr.GetRaceManager()
	if rm != null and m_pkActorNode.has_method("setup_visuals"):
		m_pkActorNode.call("setup_visuals", rm)
	m_pkActorNode.visible = m_isShow

func _SyncActorNodeFull() -> void:
	_EnsureActorNode()
	if m_pkActorNode == null or not is_instance_valid(m_pkActorNode):
		return
	var gpos: Vector3 = Metin2ToGodotPos(m_kPPosCur)
	if m_pkActorNode.is_inside_tree():
		m_pkActorNode.global_position = gpos
	else:
		m_pkActorNode.position = gpos
	m_pkActorNode.call("set_yaw_degrees", m_fRotation, true)
	m_pkActorNode.visible = m_isShow
	var patch: Dictionary = {
		"name": m_stName,
		"level": m_dwLevel,
		"move_speed": int(round(m_fMoveSpeed * 100.0)),
		"attack_speed": int(round(m_fAttackSpeed * 100.0)),
		"is_dead": m_isDead,
		"armor_vnum": m_dwArmor,
		"weapon_vnum": m_dwWeapon,
		"hair_idx": m_dwHair,
		"sash_vnum": m_dwSash,
		"aura_vnum": m_dwAura,
		"mount_vnum": m_kHorse.m_dwRace if m_kHorse.IsMounting() else 0,
	}
	var race_mgr: Variant = CPythonCharacterManager.Instance().GetRaceManager()
	m_pkActorNode.call("apply_patch", patch, race_mgr)


func _SyncActorPosition() -> void:
	_EnsureActorNode()
	if m_pkActorNode == null or not is_instance_valid(m_pkActorNode):
		return
	var gpos: Vector3 = Metin2ToGodotPos(m_kPPosCur)
	if m_pkActorNode.is_inside_tree():
		m_pkActorNode.global_position = gpos
	else:
		m_pkActorNode.position = gpos


func _SyncActorRotation(instant: bool = true) -> void:
	_EnsureActorNode()
	if m_pkActorNode == null or not is_instance_valid(m_pkActorNode):
		return
	m_pkActorNode.call("set_yaw_degrees", m_fRotation, instant)


func _SyncActorPatch(patch: Dictionary) -> void:
	_EnsureActorNode()
	if m_pkActorNode == null or not is_instance_valid(m_pkActorNode):
		return
	m_pkActorNode.call("apply_patch", patch, null)


func _SyncActorMotion(wMotion: int) -> void:
	if m_pkActorNode == null or not is_instance_valid(m_pkActorNode):
		return
	var state: int = 0 # WAIT
	match wMotion:
		chr_constants.MOTION_WAIT, chr_constants.MOTION_INTRO_WAIT, chr_constants.MOTION_STOP:
			state = 0 # WAIT
		chr_constants.MOTION_WALK:
			state = 1 # WALK
		chr_constants.MOTION_RUN:
			state = 2 # RUN
		chr_constants.MOTION_NORMAL_ATTACK, chr_constants.MOTION_COMBO_ATTACK_1, chr_constants.MOTION_COMBO_ATTACK_2, chr_constants.MOTION_COMBO_ATTACK_3, chr_constants.MOTION_COMBO_ATTACK_4, chr_constants.MOTION_COMBO_ATTACK_5, chr_constants.MOTION_COMBO_ATTACK_6, chr_constants.MOTION_COMBO_ATTACK_7, chr_constants.MOTION_COMBO_ATTACK_8:
			state = 3 # ATTACK
		chr_constants.MOTION_DAMAGE, chr_constants.MOTION_DAMAGE_BACK, chr_constants.MOTION_DAMAGE_FLYING, chr_constants.MOTION_DAMAGE_FLYING_BACK:
			state = 5 # DAMAGE
		chr_constants.MOTION_DEAD, chr_constants.MOTION_DEAD_BACK:
			state = 6 # DEAD
		_:
			if wMotion >= chr_constants.MOTION_SKILL and wMotion < chr_constants.MOTION_CLAP:
				state = 4 # SKILL
			elif wMotion >= chr_constants.MOTION_CLAP:
				state = 7 # EMOTION
	m_pkActorNode.call("set_anim_state", state, true)


func _DestroyActorNode() -> void:
	if m_pkActorNode != null and is_instance_valid(m_pkActorNode):
		var parent: Node = m_pkActorNode.get_parent()
		if parent != null:
			parent.remove_child(m_pkActorNode)
		m_pkActorNode.free()
	m_pkActorNode = null


# ==============================================================================
# Identity, Type & Attributes (InstanceBase.cpp)
# ==============================================================================

func SetMainInstance() -> void:
	CPythonCharacterManager.Instance().SetMainInstance(GetVirtualID())


func __GetMainInstancePtr() -> CInstanceBase:
	return CPythonCharacterManager.Instance().GetMainInstancePtr()


func __ClearMainInstance() -> void:
	CPythonCharacterManager.Instance().ClearMainInstance()


func __IsMainInstance() -> bool:
	return self == __GetMainInstancePtr()


func __IsExistMainInstance() -> bool:
	return __GetMainInstancePtr() != null


func __MainCanSeeHiddenThing() -> bool:
	# ENABLE_CANSEEHIDDENTHING_FOR_GM
	var pMain: CInstanceBase = __GetMainInstancePtr()
	return pMain != null and pMain.IsGameMaster()


func __GetBowRange() -> float:
	return 2500.0 - 100.0


# InstanceBase.cpp:753 CInstanceBase::__GetBackgroundHeight
func __GetBackgroundHeight(x: float, y: float) -> float:
	return float(CPythonNetworkStream._CallInstance("CPythonBackground", "GetHeight", [x, y], 0.0))


func __Create_SetName(c_rkCreateData: SCreateData) -> void:
	if IsGoto():
		SetNameString("", 0)
		return
	SetNameString(c_rkCreateData.m_stName, c_rkCreateData.m_stName.length())


# InstanceBase.cpp:1388 CInstanceBase::SetNameString
func SetNameString(c_szName: String, length: int = -1) -> void:
	if length >= 0 and length < c_szName.length():
		m_stName = c_szName.substr(0, length)
	else:
		m_stName = c_szName
	_SyncActorPatch({"name": m_stName})


# InstanceBase.cpp:2728 CInstanceBase::GetNameString
func GetNameString() -> String:
	return m_stName


# InstanceBase.cpp:1394 CInstanceBase::SetRace
# InstanceBase.cpp:1394 CInstanceBase::SetRace + ActorInstanceAttach.cpp:336 __BuildCollisionData
func SetRace(dwRaceIndex: int) -> bool:
	m_dwRace = dwRaceIndex & 0xFFFFFFFF
	m_dwVirtualNumber = m_dwRace
	if m_dwRace < MAIN_RACE_MAX_NUM:
		m_eRaceType = TYPE_PC
	_BuildCollisionData()
	_EnsureActorNode()
	if m_pkActorNode != null and is_instance_valid(m_pkActorNode):
		m_pkActorNode.set("race", m_dwRace)
		m_pkActorNode.set("is_pc", IsPC())
	return true

# InstanceBase.cpp:2772 CInstanceBase::GetRace
func GetRace() -> int:
	return m_dwRace


# InstanceBase.cpp:2635 CInstanceBase::SetVirtualID
func SetVirtualID(dwVirtualID: int) -> void:
	m_dwVirtualID = dwVirtualID & 0xFFFFFFFF
	if m_pkActorNode != null and is_instance_valid(m_pkActorNode):
		m_pkActorNode.set("vid", m_dwVirtualID)


# InstanceBase.cpp:3264 CInstanceBase::GetVirtualID
func GetVirtualID() -> int:
	return m_dwVirtualID


# InstanceBase.cpp:2640 CInstanceBase::SetVirtualNumber
func SetVirtualNumber(dwVirtualNumber: int) -> void:
	m_dwVirtualNumber = dwVirtualNumber & 0xFFFFFFFF


# InstanceBase.cpp:3269 CInstanceBase::GetVirtualNumber
func GetVirtualNumber() -> int:
	return m_dwVirtualNumber


# InstanceBase.cpp:2645 CInstanceBase::SetInstanceType
func SetInstanceType(iInstanceType: int) -> void:
	m_eType = iInstanceType
	if m_pkActorNode != null and is_instance_valid(m_pkActorNode):
		m_pkActorNode.set("actor_type", m_eType)
		m_pkActorNode.set("is_pc", IsPC())


# InstanceBase.cpp:3259 CInstanceBase::GetInstanceType
func GetInstanceType() -> int:
	return m_eType


func SetLevel(level: int) -> void:
	# FIX_UPDATE_LEVEL
	if GetInstanceType() == TYPE_STONE:
		return
	m_dwLevel = level & 0xFFFFFFFF
	RefreshTextTail()
	_SyncActorPatch({"level": m_dwLevel})


func SetLevelText(sLevel: int) -> void:
	m_dwLevel = sLevel & 0xFFFFFFFF
	_SyncActorPatch({"level": m_dwLevel})


func SetConquerorLevelText(dwLevel: int) -> void:
	m_dwConquerorLevel = dwLevel & 0xFFFFFFFF


func GetLevel() -> int:
	return m_dwLevel


func GetConquerorLevel() -> int:
	return m_dwConquerorLevel


func GetEmpireID() -> int:
	return m_dwEmpireID


func GetGuildID() -> int:
	return m_dwGuildID


func GetNewIsGuildName() -> int:
	return m_dwNewIsGuildName


func SetLanguage(bLang: int) -> void:
	m_bLanguage = bLang & 0xFF


func GetLanguage() -> int:
	return m_bLanguage


func SetRefineElementType(bRefineElementType: int) -> void:
	m_bRefineElementType = bRefineElementType & 0xFF


func GetRefineElementType() -> int:
	return m_bRefineElementType


func GetPremiumPlayer() -> int:
	return m_byPremium


func SetPremiumPlayer(byValue: int) -> void:
	m_byPremium = byValue & 0xFF


func GetPremiumPlayerTime() -> int:
	return m_iPremiumTime


func SetPremiumPlayerTime(iValue: int) -> void:
	m_iPremiumTime = iValue


func IsPremiumPlayer() -> bool:
	return m_byPremium != 0


func SetShaman() -> void:
	m_dwShaman = true


func IsShaman() -> bool:
	return m_dwShaman


# InstanceBase.cpp:1572 CInstanceBase::ChangeGuild
func ChangeGuild(dwGuildID: int, dwNewIsGuildName: int = 0) -> void:
	m_dwGuildID = dwGuildID & 0xFFFFFFFF
	m_dwNewIsGuildName = dwNewIsGuildName & 0xFF
	DetachTextTail()
	AttachTextTail()
	RefreshTextTail()


# InstanceBase.cpp:2650 CInstanceBase::SetAlignment
func SetAlignment(sAlignment: int) -> void:
	m_sAlignment = sAlignment
	RefreshTextTailTitle()


# InstanceBase.cpp:898 CInstanceBase::GetAlignment
func GetAlignment() -> int:
	return m_sAlignment


# InstanceBase.cpp:904 CInstanceBase::GetAlignmentGrade (ALIGN_SYSTEM_CUSTOM)
func GetAlignmentGrade() -> int:
	if IsPC():
		if m_stName.find("[SA]") != -1:
			return 10
		if m_stName.find("[VIP]") != -1:
			return 11
		if m_stName.find("[TikTok]") != -1:
			return 12
		if m_stName.find("[CM]") != -1:
			return 13
		if m_stName.find("[YT]") != -1:
			return 14
		if m_stName.find("[H]") != -1:
			return 15
		if m_stName.find("[GA]") != -1:
			return 16
		if m_stName.find("[GM]") != -1:
			return 17
	if m_sAlignment >= 12000:
		return 0
	if m_sAlignment >= 8000:
		return 1
	if m_sAlignment >= 4000:
		return 2
	if m_sAlignment >= 1000:
		return 3
	if m_sAlignment >= 0:
		return 4
	if m_sAlignment > -4000:
		return 5
	if m_sAlignment > -8000:
		return 6
	if m_sAlignment > -12000:
		return 7
	return 8


# InstanceBase.cpp:971 CInstanceBase::GetAlignmentType
func GetAlignmentType() -> int:
	match GetAlignmentGrade():
		0, 1, 2, 3:
			return ALIGNMENT_TYPE_WHITE
		5, 6, 7, 8:
			return ALIGNMENT_TYPE_DARK
	return ALIGNMENT_TYPE_NORMAL


# InstanceBase.cpp:2678 CInstanceBase::SetPKMode
func SetPKMode(byPKMode: int) -> void:
	if m_byPKMode == byPKMode:
		return
	m_byPKMode = byPKMode & 0xFF


func GetPKMode() -> int:
	return m_byPKMode


func SetKiller(bFlag: bool) -> void:
	if m_isKiller == bFlag:
		return
	m_isKiller = bFlag
	RefreshTextTail()


func IsKiller() -> bool:
	return m_isKiller


func SetPartyMemberFlag(bFlag: bool) -> void:
	m_isPartyMember = bFlag


func IsPartyMember() -> bool:
	return m_isPartyMember


# InstanceBase.cpp:2707 CInstanceBase::SetStateFlags
func SetStateFlags(dwStateFlags: int) -> void:
	SetKiller((dwStateFlags & ADD_CHARACTER_STATE_KILLER) != 0)
	SetPartyMemberFlag((dwStateFlags & ADD_CHARACTER_STATE_PARTY) != 0)


func SetDuelMode(type: int) -> void:
	m_dwDuelMode = type


func GetDuelMode() -> int:
	return m_dwDuelMode


# ==============================================================================
# Type & State Predicates (InstanceBase.cpp)
# ==============================================================================

func IsPoly() -> bool:
	if m_eType == TYPE_POLY:
		return true
	if m_eType == TYPE_PC and m_dwRace >= MAIN_RACE_MAX_NUM:
		return true
	return false


func IsPC() -> bool:
	return m_eType == TYPE_PC


func IsNPC() -> bool:
	return m_eType == TYPE_NPC


func IsEnemy() -> bool:
	return m_eType == TYPE_ENEMY


func IsStone() -> bool:
	return m_eType == TYPE_STONE


func IsBoss() -> bool:
	return _BOSS_RACES.has(m_dwRace)


func IsGuildWall() -> bool:
	return IsWall(m_dwRace)


func IsResource() -> bool:
	return (m_dwVirtualNumber >= 20047 and m_dwVirtualNumber <= 20059) or (m_dwVirtualNumber >= 30301 and m_dwVirtualNumber <= 30306)


func IsWarp() -> bool:
	return m_eType == TYPE_WARP


func IsGoto() -> bool:
	return m_eType == TYPE_GOTO


func IsObject() -> bool:
	return m_eType == TYPE_OBJECT


func IsBuilding() -> bool:
	return m_eType == TYPE_BUILDING


func IsDoor() -> bool:
	return m_eType == TYPE_DOOR


func IsWoodenDoor() -> bool:
	if not IsDoor():
		return false
	var vnum: int = GetVirtualNumber()
	return vnum == 13000 or (vnum >= 30111 and vnum <= 30119)


func IsStoneDoor() -> bool:
	return IsDoor() and GetVirtualNumber() == 13001


func IsFlag() -> bool:
	return m_dwRace == 20035 or m_dwRace == 20036 or m_dwRace == 20037


func IsForceVisible() -> bool:
	if IsAffect(AFFECT_SHOW_ALWAYS):
		return true
	return IsObject() or IsBuilding() or IsDoor()


func IsGameMaster() -> bool:
	return m_kAffectFlagContainer.IsSet(AFFECT_YMIR)


func IsInvisibility() -> bool:
	# ENABLE_CANSEEHIDDENTHING_FOR_GM
	if IsAffect(AFFECT_INVISIBILITY) and not __MainCanSeeHiddenThing():
		return true
	return false


func IsStealth() -> bool:
	return IsAffect(AFFECT_EUNHYEONG)


func IsParalysis() -> bool:
	return m_isParalysis


func IsSameEmpire(rkInstDst: CInstanceBase) -> bool:
	if rkInstDst == null:
		return false
	if rkInstDst.m_dwEmpireID == 0:
		return true
	if IsGameMaster() or rkInstDst.IsGameMaster():
		return true
	return rkInstDst.m_dwEmpireID == m_dwEmpireID


func IsInSafe() -> bool:
	return m_isInSafe


func SetInSafe(bSafe: bool) -> void:
	m_isInSafe = bSafe


func IsWearingDress() -> bool:
	return m_eShape == 201


func IsHoldingPickAxe() -> bool:
	var w: int = m_awPart[PART_WEAPON]
	return w >= 29101 and w <= 29110


func IsMountingHorse() -> bool:
	return m_kHorse.IsMounting()


func IsNewMount() -> bool:
	return m_kHorse.IsNewMount()


func IsBowMode() -> bool:
	return m_iMotionMode == chr_constants.MOTION_MODE_BOW or m_iMotionMode == chr_constants.MOTION_MODE_HORSE_BOW


func IsHandMode() -> bool:
	return m_iMotionMode == chr_constants.MOTION_MODE_GENERAL or m_iMotionMode == chr_constants.MOTION_MODE_HORSE


func IsFishingMode() -> bool:
	return m_iMotionMode == chr_constants.MOTION_MODE_FISHING


func IsFishing() -> bool:
	return m_isFishing


func IsDead() -> bool:
	return m_isDead


func IsStun() -> bool:
	return m_isStun


func IsSleep() -> bool:
	return m_isSleep


func IsFaint() -> bool:
	return m_isFaint


func SetFaint(bFaint: bool) -> void:
	m_isFaint = bFaint


func __IsSyncing() -> bool:
	return m_isSyncing


func IsWaiting() -> bool:
	return not m_isWalking and not m_isAttacking and not m_isDead and not m_isUsingSkill


func IsWalking() -> bool:
	return m_isWalking


func IsGoing() -> bool:
	return m_isGoing


func IsPushing() -> bool:
	return m_isPushing


func IsAttacking() -> bool:
	return m_isAttacking


func isNormalAttacking() -> bool:
	return m_isNormalAttacking


func isComboAttacking() -> bool:
	return m_isComboAttacking


func IsActingEmotion() -> bool:
	return m_isActingEmotion


func IsAttacked() -> bool:
	return m_isAttacked


func IsKnockDown() -> bool:
	return m_isKnockDown


func IsUsingSkill() -> bool:
	return m_isUsingSkill


func IsUsingMovingSkill() -> bool:
	return m_isUsingMovingSkill


func CanCancelSkill() -> bool:
	return m_canCancelSkill


func CanAttackHorseLevel() -> bool:
	if not IsMountingHorse():
		return false
	return m_kHorse.CanAttack()


func CanAct() -> bool:
	return not m_isDead and not m_isStun and not m_isSleep and not m_isFaint and not m_isKnockDown


func CanMove() -> bool:
	return CanAct() and not m_isLock and not m_isParalysis


func CanAttack() -> bool:
	if not m_kHorse.CanAttack():
		return false
	if IsWearingDress() or IsHoldingPickAxe():
		return false
	return CanAct()


func CanUseSkill() -> bool:
	if IsPoly() or IsWearingDress() or IsHoldingPickAxe():
		return false
	if not m_kHorse.CanUseSkill():
		return false
	return CanAct()


func CanFishing() -> bool:
	return IsFishingMode() and CanAct()

# InstanceBaseMotion.cpp:GetFishingRot
func GetFishingRot() -> Dictionary:
	var fCharacterRot: float = GetRotation()
	var c_fFishingDistance: float = 600.0
	var bg: Object = CPythonBackground.Instance()
	if bg == null or not bg.has_method("IsWater"):
		return {"ok": false, "rot": 0}
	var fRot: float = 0.0
	while fRot <= 180.0:
		for sign_dir in [1.0, -1.0]:
			var test_deg: float = fposmod(fCharacterRot + sign_dir * fRot, 360.0)
			var rad: float = deg_to_rad(test_deg)
			var rx: float = m_kPPosCur.x + sin(rad) * c_fFishingDistance
			var ry: float = m_kPPosCur.y + cos(rad) * c_fFishingDistance
			if bool(bg.call("IsWater", rx, ry)):
				return {"ok": true, "rot": int(test_deg)}
		fRot += 10.0
	return {"ok": false, "rot": 0}


func CanChangeTarget() -> bool:
	return not m_isUsingSkill


func isLock() -> bool:
	return m_isLock


func IsAlwaysRender() -> bool:
	return m_IsAlwaysRender


func SetAlwaysRender(val: bool) -> void:
	m_IsAlwaysRender = val


func __IsInViewFrustum() -> bool:
	return m_isShow


func __CanRender() -> bool:
	if IsAlwaysRender():
		return true
	if not __IsInViewFrustum():
		return false
	# ENABLE_CANSEEHIDDENTHING_FOR_GM
	if IsAffect(AFFECT_INVISIBILITY) and not __MainCanSeeHiddenThing():
		return false
	return true


# InstanceBase.cpp:2934 CInstanceBase::CanPickInstance
func CanPickInstance() -> bool:
	if not __IsInViewFrustum():
		return false
	if IsDoor() and IsDead():
		return false
	if IsPC():
		if IsShaman():
			return true
		if IsAffect(AFFECT_EUNHYEONG) and not __MainCanSeeHiddenThing():
			return false
		if IsAffect(AFFECT_REVIVE_INVISIBILITY) and not __MainCanSeeHiddenThing():
			return false
		if IsAffect(AFFECT_INVISIBILITY) and not __MainCanSeeHiddenThing():
			return false
	if IsDead():
		return false
	return true


# InstanceBase.cpp:2978 CInstanceBase::CanViewTargetHP
func CanViewTargetHP(rkInstVictim: CInstanceBase) -> bool:
	if rkInstVictim == null:
		return false
	if rkInstVictim.IsStone() or rkInstVictim.IsWoodenDoor() or rkInstVictim.IsEnemy():
		return true
	if rkInstVictim.IsShaman():
		return false
	# ENABLE_VIEW_TARGET_PLAYER_HP
	if rkInstVictim.IsPC():
		return true
	return false


# InstanceBase.cpp:2778 CInstanceBase::IsConflictAlignmentInstance
func IsConflictAlignmentInstance(rkInstVictim: CInstanceBase) -> bool:
	if rkInstVictim == null:
		return false
	if PK_MODE_PROTECT == rkInstVictim.GetPKMode():
		return false
	match GetAlignmentType():
		ALIGNMENT_TYPE_NORMAL, ALIGNMENT_TYPE_WHITE:
			return rkInstVictim.GetAlignmentType() == ALIGNMENT_TYPE_DARK
		ALIGNMENT_TYPE_DARK:
			return GetAlignmentType() != rkInstVictim.GetAlignmentType()
	return false


# InstanceBaseEffect.cpp:501 CInstanceBase::IsPVPInstance
func IsPVPInstance(rkInstSel: CInstanceBase) -> bool:
	if rkInstSel == null:
		return false
	if GetDuelMode() != DUEL_NONE:
		return true
	return __FindPVPKey(GetVirtualID(), rkInstSel.GetVirtualID()) or __FindGVGKey(GetGuildID(), rkInstSel.GetGuildID())


# InstanceBase.cpp:2808 CInstanceBase::IsAttackableInstance
func IsAttackableInstance(rkInstVictim: CInstanceBase) -> bool:
	if rkInstVictim == null:
		return false
	if GetVirtualID() == rkInstVictim.GetVirtualID():
		return false
	if IsStone():
		return rkInstVictim.IsPC()
	if IsPC():
		if rkInstVictim.IsStone():
			return true
		if rkInstVictim.IsShaman():
			return false
		if rkInstVictim.IsPC():
			if GetDuelMode() != DUEL_NONE:
				match GetDuelMode():
					DUEL_CANNOTATTACK:
						return false
					DUEL_START:
						return __FindDUELKey(GetVirtualID(), rkInstVictim.GetVirtualID())
			if PK_MODE_GUILD == GetPKMode() and GetGuildID() == rkInstVictim.GetGuildID():
				return false
			if rkInstVictim.IsKiller():
				return true
			if PK_MODE_PROTECT != GetPKMode():
				if PK_MODE_FREE == GetPKMode() and PK_MODE_PROTECT != rkInstVictim.GetPKMode():
					return true
				if PK_MODE_GUILD == GetPKMode() and PK_MODE_PROTECT != rkInstVictim.GetPKMode() and GetGuildID() != rkInstVictim.GetGuildID():
					return true
			if IsSameEmpire(rkInstVictim):
				if IsPVPInstance(rkInstVictim):
					return true
				if PK_MODE_REVENGE == GetPKMode() and IsConflictAlignmentInstance(rkInstVictim):
					return true
			else:
				return true
		if rkInstVictim.IsEnemy() or rkInstVictim.IsWoodenDoor():
			return true
	elif IsEnemy():
		if rkInstVictim.IsShaman():
			return false
		return rkInstVictim.IsPC() or rkInstVictim.IsBuilding()
	elif IsPoly():
		if rkInstVictim.IsShaman():
			return false
		return rkInstVictim.IsPC() or rkInstVictim.IsEnemy()
	return false


func IsTargetableInstance(rkInstVictim: CInstanceBase) -> bool:
	return rkInstVictim != null and rkInstVictim.CanPickInstance()


# ==============================================================================
# Equipment & Visual Parts (InstanceBase.cpp)
# ==============================================================================

func GetPart(part: int) -> int:
	if part < 0 or part >= PART_MAX_NUM:
		return 0
	return m_awPart[part]


func GetPartData(partIndex: int) -> int:
	return GetPart(partIndex)


func GetShape() -> int:
	return m_eShape


func __IsShapeAnimalWear() -> bool:
	return m_eShape >= 100 and m_eShape <= 103


func __IsChangableWeapon(iWeaponID: int) -> bool:
	if IsWearingDress():
		return iWeaponID == 50201 or iWeaponID == 50202 or iWeaponID == 50203 or iWeaponID == 50204
	return true


func _ArmorVnumToShape(iVnum: int) -> Array:
	var dwShape: int = iVnum
	if iVnum == 0 or iVnum == 1:
		return [false, dwShape]
	if CPythonApplication.USE_ARMOR_SPECULAR == 0:
		return [false, dwShape]
	var pItemData: CItemData = CItemManager.Instance().GetItemDataPointer(iVnum)
	if pItemData == null:
		return [false, dwShape]
	dwShape = pItemData.GetValue(3)
	return [true, dwShape]


# InstanceBase.cpp:3433 CInstanceBase::SetArmor
func SetArmor(dwArmor: int) -> void:
	m_dwArmor = dwArmor & 0xFFFFFFFF
	m_awPart[PART_MAIN] = m_dwArmor
	var mapped: Array = _ArmorVnumToShape(m_dwArmor)
	if bool(mapped[0]):
		var dwShape: int = int(mapped[1])
		var pItemData: CItemData = CItemManager.Instance().GetItemDataPointer(m_dwArmor)
		if pItemData != null:
			SetShape(dwShape, pItemData.GetSpecularPowerf())
			_SyncActorPatch({"armor_vnum": m_dwArmor})
			return
		__ClearArmorRefineEffect()
	SetShape(m_dwArmor)
	_SyncActorPatch({"armor_vnum": m_dwArmor})


# InstanceBase.cpp:3525 CInstanceBase::SetShape
func SetShape(eShape: int, _fSpecular: float = 0.0) -> void:
	m_eShape = eShape & 0xFFFFFFFF


# InstanceBase.cpp:3833 CInstanceBase::ChangeArmor
func ChangeArmor(dwArmor: int) -> bool:
	var mapped: Array = _ArmorVnumToShape(dwArmor)
	var eShape: int = int(mapped[1])
	if GetShape() == eShape and m_dwArmor == (dwArmor & 0xFFFFFFFF):
		return false
	var kAffectCopy: CAffectFlagContainer = m_kAffectFlagContainer.Duplicate()
	var eHair: int = GetPart(PART_HAIR)
	var dwSash: int = m_dwSash
	var eAura: int = GetPart(PART_AURA)
	var eWeapon: int = GetPart(PART_WEAPON)
	var fRot: float = GetRotation()
	var fAdvRot: float = GetAdvancingRotation()
	if IsWalking():
		EndWalking()
	__ClearAffects()
	SetArmor(dwArmor)
	SetHair(eHair)
	SetSash(dwSash)
	SetAura(eAura)
	SetWeapon(eWeapon)
	SetRotation(fRot)
	SetAdvancingRotation(fAdvRot)
	__AttachHorseSaddle()
	RefreshState(chr_constants.MOTION_WAIT, true)
	SetAffectFlagContainer(kAffectCopy)
	return true


# InstanceBase.cpp:3401 CInstanceBase::SetHair
func SetHair(eHair: int) -> void:
	if not IsPC():
		return
	m_dwHair = eHair & 0xFFFFFFFF
	m_awPart[PART_HAIR] = m_dwHair
	_SyncActorPatch({"hair_idx": m_dwHair})


# InstanceBase.cpp:3412 CInstanceBase::ChangeHair
func ChangeHair(eHair: int) -> void:
	if not IsPC():
		return
	if GetPart(PART_HAIR) == (eHair & 0xFFFFFFFF):
		return
	SetHair(eHair)
	RefreshState(chr_constants.MOTION_WAIT, true)


# InstanceBase.cpp:3789 CInstanceBase::SetWeapon
func SetWeapon(eWeapon: int) -> bool:
	if IsPoly():
		return false
	if __IsShapeAnimalWear():
		return false
	var w: int = eWeapon & 0xFFFFFFFF
	if not __IsChangableWeapon(w):
		w = 0
	m_dwWeapon = w
	m_awPart[PART_WEAPON] = w
	if w == 0:
		__ClearWeaponRefineEffect()
	_SyncActorPatch({"weapon_vnum": m_dwWeapon})
	return true


# InstanceBase.cpp:3824 CInstanceBase::ChangeWeapon
func ChangeWeapon(eWeapon: int) -> void:
	if (eWeapon & 0xFFFFFFFF) == m_awPart[PART_WEAPON]:
		return
	if SetWeapon(eWeapon):
		RefreshState(chr_constants.MOTION_WAIT, true)


# InstanceBase.cpp:3542 CInstanceBase::GetWeaponType
func GetWeaponType() -> int:
	var dwWeapon: int = GetPart(PART_WEAPON)
	var pItemData: CItemData = CItemManager.Instance().GetItemDataPointer(dwWeapon)
	if pItemData == null:
		return CItemData.WEAPON_NUM_TYPES + 1
	return pItemData.GetWeaponType()


# InstanceBase.cpp:3461 CInstanceBase::SetSash (ENABLE_SASH_SYSTEM)
func SetSash(dwSash: int) -> void:
	if not IsPC():
		return
	if IsPoly():
		return
	ClearSashEffect()
	m_dwSash = dwSash & 0xFFFFFFFF
	if m_dwSash == 0:
		m_awPart[PART_SASH] = 0
		_SyncActorPatch({"sash_vnum": 0})
		return
	var vnum: int = m_dwSash
	if vnum < 85000:
		vnum += 85000
	if vnum > 87000:
		vnum -= 2000
		m_dwSashEffect = EFFECT_REFINED + EFFECT_SASH
		__EffectContainer_AttachEffect(m_dwSashEffect)
	if vnum == 85025:
		m_dwSashEffect = EFFECT_REFINED + EFFECT_WINGS_NEWS1
		__EffectContainer_AttachEffect(m_dwSashEffect)
	m_awPart[PART_SASH] = vnum
	_SyncActorPatch({"sash_vnum": vnum})


# InstanceBase.cpp:3509 CInstanceBase::ChangeSash
func ChangeSash(dwSash: int) -> void:
	if not IsPC():
		return
	SetSash(dwSash)


func ClearSashEffect() -> void:
	if m_dwSashEffect == 0:
		return
	__EffectContainer_DetachEffect(m_dwSashEffect)
	m_dwSashEffect = 0


# InstanceBase.cpp:4166 CInstanceBase::ChangeAura (ENABLE_AURA_SYSTEM)
func ChangeAura(eAura: int) -> void:
	if m_awPart[PART_AURA] != (eAura & 0xFFFFFFFF):
		SetAura(eAura)


# InstanceBase.cpp:4172 CInstanceBase::SetAura (ENABLE_AURA_SYSTEM)
func SetAura(eAura: int) -> bool:
	if not IsPC() or IsPoly() or __IsShapeAnimalWear():
		return false
	var a: int = eAura & 0xFFFFFFFF
	m_dwAura = a
	if a == 0:
		if m_auraRefineEffect != 0:
			__DetachEffect(m_auraRefineEffect)
			m_auraRefineEffect = 0
		m_awPart[PART_AURA] = 0
		_SyncActorPatch({"aura_vnum": 0})
		return true
	m_awPart[PART_AURA] = a
	var pItemData: CItemData = CItemManager.Instance().GetItemDataPointer(a)
	if pItemData != null:
		m_auraRefineEffect = AttachEffectByID(0, "Bip01 Spine2", pItemData.GetAuraEffectID())
	_SyncActorPatch({"aura_vnum": a})
	return true


func __ClearWeaponRefineEffect() -> void:
	if m_swordRefineEffectRight != 0:
		__DetachEffect(m_swordRefineEffectRight)
		m_swordRefineEffectRight = 0
	if m_swordRefineEffectLeft != 0:
		__DetachEffect(m_swordRefineEffectLeft)
		m_swordRefineEffectLeft = 0


func __ClearArmorRefineEffect() -> void:
	if m_armorRefineEffect != 0:
		__DetachEffect(m_armorRefineEffect)
		m_armorRefineEffect = 0


# ==============================================================================
# Horse / Mount (InstanceBase.cpp)
# ==============================================================================

# InstanceBase.cpp:1475 CInstanceBase::MountHorse
func MountHorse(eRace: int) -> void:
	m_kHorse.Destroy()
	m_kHorse.Create(m_kPPosCur, eRace, int(ms_adwCRCAffectEffect.get(EFFECT_HIT, 0)))
	SetMotionMode(chr_constants.MOTION_MODE_HORSE)
	SetRotationSpeed(c_fDefaultHorseRotationSpeed)
	m_isWalking = false
	__AttachHorseSaddle()
	_SyncActorPatch({"mount_vnum": m_kHorse.m_dwRace})


# InstanceBase.cpp:1487 CInstanceBase::DismountHorse
func DismountHorse() -> void:
	__DetachHorseSaddle()
	m_kHorse.Destroy()
	SetRotationSpeed(c_fDefaultRotationSpeed)
	_SyncActorPatch({"mount_vnum": 0})


# InstanceBase.cpp:570 CInstanceBase::__AttachHorseSaddle
func __AttachHorseSaddle() -> void:
	if not IsMountingHorse():
		return
	m_kHorse.AttachModelInstance(PART_MAIN, "saddle", self, PART_MAIN)


# InstanceBase.cpp:577 CInstanceBase::__DetachHorseSaddle
func __DetachHorseSaddle() -> void:
	if not IsMountingHorse():
		return
	m_kHorse.DetachModelInstance(PART_MAIN, self, PART_MAIN)


# ==============================================================================
# Visibility, Life Cycle, Render Mode, Bounds (InstanceBase.cpp)
# ==============================================================================

func Show() -> void:
	m_isShow = true
	if m_pkActorNode != null and is_instance_valid(m_pkActorNode):
		m_pkActorNode.visible = true


func Hide() -> void:
	m_isShow = false
	if m_pkActorNode != null and is_instance_valid(m_pkActorNode):
		m_pkActorNode.visible = false


func Die() -> void:
	m_isDead = true
	m_isWalking = false
	m_isGoing = false
	m_isAttacking = false
	m_dwCurrentMotionIndex = chr_constants.MOTION_DEAD
	_SyncActorPatch({"is_dead": true})


func Revive() -> void:
	m_isDead = false
	m_isStun = false
	m_isSleep = false
	m_isFaint = false
	m_dwCurrentMotionIndex = chr_constants.MOTION_WAIT
	_SyncActorPatch({"is_dead": false})


func Stun() -> void:
	m_isStun = true
	m_isWalking = false
	m_isGoing = false
	__AttachEffect(EFFECT_STUN)


func RestoreRenderMode() -> void:
	m_iRenderMode = RENDER_MODE_NORMAL
	m_kAddColor = Color(1.0, 1.0, 1.0, 1.0)
	m_fAlpha = 1.0


func SetAddRenderMode() -> void:
	m_iRenderMode = RENDER_MODE_ADD


func SetModulateRenderMode() -> void:
	m_iRenderMode = RENDER_MODE_MODULATE


func SetRenderMode(iRenderMode: int) -> void:
	m_iRenderMode = iRenderMode


func SetAddColor(c_rColor: Variant) -> void:
	if c_rColor is Color:
		m_kAddColor = c_rColor as Color
	elif c_rColor is int:
		var dw: int = int(c_rColor)
		m_kAddColor = Color(
			float((dw >> 16) & 0xFF) / 255.0,
			float((dw >> 8) & 0xFF) / 255.0,
			float(dw & 0xFF) / 255.0,
			float((dw >> 24) & 0xFF) / 255.0,
		)


func SetAlpha(fAlpha: float) -> void:
	m_iRenderMode = RENDER_MODE_BLEND
	m_fAlpha = clampf(fAlpha, 0.0, 1.0)


func GetAlphaValue() -> float:
	return m_fAlpha


func SetSpecularInfo(bEnable: bool, iPart: int, fAlpha: float, bForce: bool = false) -> void:
	m_kSpecularInfo[iPart] = {"enable": bEnable, "alpha": fAlpha, "force": bForce}


func SetWeaponTraceTexture(szPathName: String) -> void:
	m_strWeaponTraceTexture = szPathName


func UseTextureWeaponTrace() -> void:
	m_bWeaponTraceUseTexture = true
	m_bWeaponTraceUseAlpha = false


func UseAlphaWeaponTrace() -> void:
	m_bWeaponTraceUseAlpha = true
	m_bWeaponTraceUseTexture = false


func RegisterBoundingSphere() -> void:
	var r: float = 50.0
	var h: float = 180.0
	if IsStone():
		r = 105.0
		h = 240.0
	elif IsBoss():
		r = 115.0
		h = 260.0
	m_v3BoundMin = Vector3(m_kPPosCur.x - r, m_kPPosCur.y - r, m_kPPosCur.z)
	m_v3BoundMax = Vector3(m_kPPosCur.x + r, m_kPPosCur.y + r, m_kPPosCur.z + h)


func GetBoundBox() -> Array:
	return [m_v3BoundMin, m_v3BoundMax]


func GetBoundBoxOnlyXY() -> Array:
	return [m_v3BoundMin.x, m_v3BoundMin.y, m_v3BoundMax.x, m_v3BoundMax.y]

var m_DefendingPointInstanceList: Array = [] # [{radius, position: Vector3, is_attaching: bool, bone_name: String}]
var m_BodyPointInstanceList: Array = []


# GameLib/ActorInstanceAttach.cpp:336 CActorInstance::__BuildCollisionData
func _BuildCollisionData() -> void:
	m_DefendingPointInstanceList.clear()
	m_BodyPointInstanceList.clear()
	var rm: Variant = _GetRaceManager()
	if rm == null:
		return
	var data: Dictionary = rm.call("resolve_attaching_collision_spheres", m_dwRace)
	var bodies: Variant = data.get("body", [])
	if bodies is Array:
		m_BodyPointInstanceList = (bodies as Array).duplicate(true)
	var defs: Variant = data.get("defending", [])
	if defs is Array:
		m_DefendingPointInstanceList = (defs as Array).duplicate(true)

func GetGraphicThingInstancePtr() -> CInstanceBase:
	return self


func _GetCursorMetin2Ray() -> Dictionary:
	var app_inst: CPythonApplication = CPythonApplication.Instance()
	if app_inst == null:
		return {}
	var cam_wrap: Object = app_inst._GetCurrentCamera()
	if cam_wrap == null:
		return {}
	var cam: Camera3D = cam_wrap.get("camera") as Camera3D
	if cam == null or not is_instance_valid(cam):
		return {}
	var mp: Array = CWindowManager.Instance().GetMousePosition()
	var screen_pt := Vector2(float(mp[0]), float(mp[1]))
	var ro_g: Vector3 = cam.project_ray_origin(screen_pt)
	var rd_g: Vector3 = cam.project_ray_normal(screen_pt)
	# Godot (x, y, z) m -> Metin2 pixel space (x*100, z*100, y*100) cm
	var ro_m2 := Vector3(ro_g.x * 100.0, ro_g.z * 100.0, ro_g.y * 100.0)
	var rd_m2 := Vector3(rd_g.x, rd_g.z, rd_g.y).normalized()
	return {"orig": ro_m2, "dir": rd_m2}


func _TransformAttachingSphereWorldM2(sp: Dictionary) -> Vector3:
	var local_pos: Vector3 = sp.get("position", Vector3.ZERO)
	if bool(sp.get("is_attaching", false)) and m_pkActorNode != null and is_instance_valid(m_pkActorNode):
		var skel: Variant = m_pkActorNode.get("_skeleton")
		var bname: String = str(sp.get("bone_name", ""))
		if skel is Skeleton3D and not bname.is_empty():
			var bidx: int = (skel as Skeleton3D).find_bone(bname)
			if bidx >= 0:
				var bworld: Vector3 = ((skel as Skeleton3D).global_transform * (skel as Skeleton3D).get_bone_global_pose(bidx)).origin
				var bpos_m2 := Vector3(bworld.x * 100.0, bworld.z * 100.0, bworld.y * 100.0)
				var rad_b: float = deg_to_rad(m_fRotation)
				var cb: float = cos(rad_b)
				var sb: float = sin(rad_b)
				return bpos_m2 + Vector3(local_pos.x * cb - local_pos.y * sb, -(local_pos.x * sb + local_pos.y * cb), local_pos.z)
	# D3D local sphere offset -> Metin2 pixel space (px, py, pz)
	var rad: float = deg_to_rad(m_fRotation)
	var c: float = cos(rad)
	var s: float = sin(rad)
	var rot_local := Vector3(local_pos.x * c - local_pos.y * s, -(local_pos.x * s + local_pos.y * c), local_pos.z)
	return m_kPPosCur + rot_local


# InstanceBase.cpp:3308 CInstanceBase::IntersectBoundingBox (slab test vs m_v3BoundMin..m_v3BoundMax)
func IntersectBoundingBox() -> bool:
	if m_bPickHitTest:
		return true
	var ray: Dictionary = _GetCursorMetin2Ray()
	if ray.is_empty():
		return false
	var ro: Vector3 = ray["orig"]
	var rd: Vector3 = ray["dir"]
	var base: Vector3 = m_kPPosCur
	var bmin: Vector3 = base + m_v3BoundMin
	var bmax: Vector3 = base + m_v3BoundMax
	var tmin: float = -1e20
	var tmax: float = 1e20
	for axis in range(3):
		var d: float = rd[axis]
		if absf(d) < 1e-6:
			if ro[axis] < bmin[axis] or ro[axis] > bmax[axis]:
				return false
		else:
			var t1: float = (bmin[axis] - ro[axis]) / d
			var t2: float = (bmax[axis] - ro[axis]) / d
			if t1 > t2:
				var tmp := t1
				t1 = t2
				t2 = tmp
			tmin = maxf(tmin, t1)
			tmax = minf(tmax, t2)
			if tmin > tmax:
				return false
	return tmax >= 0.0


# GameLib/ActorInstance.cpp:754 CActorInstance::IntersectDefendingSphere
func IntersectDefendingSphere() -> bool:
	if m_bPickHitTest:
		return true
	var ray: Dictionary = _GetCursorMetin2Ray()
	if ray.is_empty():
		return false
	var v3Orig: Vector3 = ray["orig"]
	var v3Dir: Vector3 = ray["dir"]
	for sp_v in m_DefendingPointInstanceList:
		if not (sp_v is Dictionary):
			continue
		var sp: Dictionary = sp_v as Dictionary
		var v3SpherePosition: Vector3 = _TransformAttachingSphereWorldM2(sp)
		var fRadius: float = float(sp.get("radius", 0.0))
		var v3Distance: Vector3 = v3Orig - v3SpherePosition
		var b: float = v3Dir.dot(v3Distance)
		var c: float = v3Distance.dot(v3Distance) - fRadius * fRadius
		if b * b - c >= 0.0:
			return true
	return false
func LessRenderOrder(pkInst: CInstanceBase) -> bool:
	if pkInst == null:
		return false
	var nMainAlpha: int = 1 if m_fAlpha < 1.0 else 0
	var nTestAlpha: int = 1 if pkInst.m_fAlpha < 1.0 else 0
	if nMainAlpha != nTestAlpha:
		return nMainAlpha < nTestAlpha
	if GetRace() != pkInst.GetRace():
		return GetRace() < pkInst.GetRace()
	if GetShape() != pkInst.GetShape():
		return GetShape() < pkInst.GetShape()
	return m_awPart[PART_WEAPON] < pkInst.m_awPart[PART_WEAPON]


# ==============================================================================
# Position, Rotation, Distance (InstanceBaseTransform.cpp, InstanceBaseBattle.cpp)
# ==============================================================================

# InstanceBaseTransform.cpp:8 CInstanceBase::SCRIPT_SetPixelPosition
func SCRIPT_SetPixelPosition(fx: float, fy: float) -> void:
	var fz: float = __GetBackgroundHeight(fx, fy)
	NEW_SetPixelPosition(Vector3(fx, fy, fz))


# InstanceBaseTransform.cpp:14 CInstanceBase::NEW_SetPixelPosition
func NEW_SetPixelPosition(c_rPixelPosition: Vector3) -> void:
	m_kPPosCur = c_rPixelPosition
	RegisterBoundingSphere()
	_SyncActorPosition()


func SetPixelPosition(c_rPixelPosition: Vector3) -> void:
	NEW_SetPixelPosition(c_rPixelPosition)


# InstanceBaseTransform.cpp:19 CInstanceBase::NEW_GetPixelPosition
func NEW_GetPixelPosition() -> Vector3:
	return m_kPPosCur


func GetPixelPosition() -> Vector3:
	return m_kPPosCur


func NEW_GetCurPixelPositionRef() -> Vector3:
	return m_kPPosCur


func NEW_GetSrcPixelPositionRef() -> Vector3:
	return m_kPPosSrc


func NEW_GetDstPixelPositionRef() -> Vector3:
	return m_kPPosDst


func NEW_GetLastPixelPositionRef() -> Vector3:
	return m_kPPosLast


func NEW_SetSrcPixelPosition(p: Vector3) -> void:
	m_kPPosSrc = p


func NEW_SetDstPixelPosition(p: Vector3) -> void:
	m_kPPosDst = p


func NEW_SetDstPixelPositionZ(z: float) -> void:
	m_kPPosDst.z = z


# ActorInstanceBattle.cpp:925 CActorInstance::GetBlendingPosition
func GetBlendingPosition() -> Vector3:
	if m_bIsBlending:
		return Vector3(
			m_kPPosCur.x + m_v3BlendingLastPos.x,
			m_kPPosCur.y + m_v3BlendingLastPos.y,
			m_kPPosCur.z + m_v3BlendingLastPos.z
		)
	return m_kPPosCur


# ActorInstanceBattle.cpp:906 CActorInstance::SetBlendingPosition
func SetBlendingPosition(c_rPixelPosition: Vector3, fBlendingTime: float = 1.0) -> void:
	m_kPPosBlending = c_rPixelPosition
	m_v3BlendingLastPos = Vector3(
		c_rPixelPosition.x - m_kPPosCur.x,
		c_rPixelPosition.y - m_kPPosCur.y,
		0.0
	)
	m_fBlendingTime = fBlendingTime
	m_bIsBlending = true


# ActorInstanceBattle.cpp:920 CActorInstance::ResetBlendingPosition
func ResetBlendingPosition() -> void:
	m_bIsBlending = false
	m_v3BlendingLastPos = Vector3.ZERO
	m_kPPosBlending = m_kPPosCur
	m_fBlendingTime = 0.0


# ActorInstanceCollisionDetection.cpp:493 CActorInstance::TestPhysicsBlendingCollision
func TestPhysicsBlendingCollision(rVictim: CInstanceBase) -> bool:
	if rVictim == null or rVictim.IsDead():
		return false
	var kPPosLast: Vector3 = GetBlendingPosition()
	var victimPos: Vector3 = rVictim.NEW_GetPixelPosition()
	var v3Distance: Vector3 = victimPos - kPPosLast
	if v3Distance.length_squared() > 800.0 * 800.0:
		return false
	var mainRadius: float = maxf(
		absf(m_v3BoundMax.x - m_v3BoundMin.x) * 0.5,
		absf(m_v3BoundMax.y - m_v3BoundMin.y) * 0.5
	)
	var victimRadius: float = maxf(
		absf(rVictim.m_v3BoundMax.x - rVictim.m_v3BoundMin.x) * 0.5,
		absf(rVictim.m_v3BoundMax.y - rVictim.m_v3BoundMin.y) * 0.5
	)
	var radiusSumSq: float = (mainRadius + victimRadius) * (mainRadius + victimRadius)
	var kPDelta: Vector3 = m_v3BlendingLastPos if m_bIsBlending else Vector3.ZERO
	const nSubCheckCount := 50
	for step: int in range(1, nSubCheckCount + 1):
		var t: float = float(step) / float(nSubCheckCount)
		var samplePos: Vector3 = m_kPPosCur + kPDelta * t
		var dx: float = victimPos.x - samplePos.x
		var dy: float = victimPos.y - samplePos.y
		if dx * dx + dy * dy <= radiusSumSq:
			return true
	return false


# InstanceBaseTransform.cpp:24 CInstanceBase::SetRotation
func SetRotation(fRotation: float) -> void:
	m_fRotation = ClampDegree(fRotation)
	m_fTargetRotation = m_fRotation
	_SyncActorRotation(true)


func SetXYRotation(fRotX: float, fRotY: float) -> void:
	m_fRotX = fRotX
	m_fRotY = fRotY


# InstanceBaseTransform.cpp:29 CInstanceBase::BlendRotation
func BlendRotation(fRotation: float, _fBlendTime: float = 0.1) -> void:
	m_fTargetRotation = ClampDegree(fRotation)
	m_fRotation = m_fTargetRotation
	_SyncActorRotation(false)


# InstanceBaseTransform.cpp:51 CInstanceBase::GetRotation
func GetRotation() -> float:
	return m_fRotation


# InstanceBaseTransform.cpp:56 CInstanceBase::GetAdvancingRotation
func GetAdvancingRotation() -> float:
	return m_fAdvancingRotation


# InstanceBaseTransform.cpp:61 CInstanceBase::SetDirection
func SetDirection(dir: int) -> void:
	var fDegree: float = GetDegreeFromDirection(dir)
	SetRotation(fDegree)
	SetAdvancingRotation(fDegree)


# InstanceBaseTransform.cpp:68 CInstanceBase::BlendDirection
func BlendDirection(dir: int, blendTime: float) -> void:
	BlendRotation(GetDegreeFromDirection(dir), blendTime)


# InstanceBaseTransform.cpp:73 CInstanceBase::GetDegreeFromDirection
func GetDegreeFromDirection(dir: int) -> float:
	if dir < 0 or dir >= DIR_MAX_NUM:
		return 0.0
	const s_dirRot: Array[float] = [
		180.0, 135.0, 90.0, 45.0, 0.0, 315.0, 270.0, 225.0,
	]
	return s_dirRot[dir]


# InstanceBaseTransform.cpp:39 CInstanceBase::NEW_LookAtDestPixelPosition
func NEW_LookAtDestPixelPosition(c_rkPPosDst: Vector3) -> void:
	var fRot: float = NEW_GetAdvancingRotationFromDestPixelPosition(c_rkPPosDst)
	m_fTargetRotation = fRot
	SetRotation(fRot)


# InstanceBaseTransform.cpp:44 CInstanceBase::NEW_LookAtDestInstance
func NEW_LookAtDestInstance(rkInstDst: CInstanceBase) -> void:
	if rkInstDst == null:
		return
	NEW_LookAtDestPixelPosition(rkInstDst.NEW_GetPixelPosition())


func CalculateDistanceSq3d(c_rkPPosDst: Vector3) -> float:
	return m_kPPosCur.distance_squared_to(c_rkPPosDst)


func GetDistance(target: Variant) -> float:
	if target is CInstanceBase:
		return NEW_GetDistanceFromDestInstance(target as CInstanceBase)
	if target is Vector3:
		return NEW_GetDistanceFromDestPixelPosition(target as Vector3)
	return 0.0


func NEW_GetDistanceFromDirPixelPosition(c_rkPPosDir: Vector3) -> float:
	return sqrt(c_rkPPosDir.x * c_rkPPosDir.x + c_rkPPosDir.y * c_rkPPosDir.y)


func NEW_GetDistanceFromDestPixelPosition(c_rkPPosDst: Vector3) -> float:
	return NEW_GetDistanceFromDirPixelPosition(c_rkPPosDst - m_kPPosCur)


func NEW_GetDistanceFromDestInstance(rkInstDst: CInstanceBase) -> float:
	if rkInstDst == null:
		return 0.0
	return NEW_GetDistanceFromDestPixelPosition(rkInstDst.NEW_GetPixelPosition())


func NEW_GetRotation() -> float:
	return NEW_UnsignedDegreeToSignedDegree(GetRotation())


func NEW_GetRotationFromDirPixelPosition(c_rkPPosDir: Vector3) -> float:
	return NEW_GetSignedDegreeFromDirPixelPosition(c_rkPPosDir)


func NEW_GetRotationFromDestPixelPosition(c_rkPPosDst: Vector3) -> float:
	return NEW_GetRotationFromDirPixelPosition(c_rkPPosDst - m_kPPosCur)


func NEW_GetRotationFromDestInstance(rkInstDst: CInstanceBase) -> float:
	if rkInstDst == null:
		return 0.0
	return NEW_GetRotationFromDestPixelPosition(rkInstDst.NEW_GetPixelPosition())


func NEW_GetAdvancingRotationFromDirPixelPosition(c_rkPPosDir: Vector3) -> float:
	return ClampDegree(GetDegreeFromPosition(c_rkPPosDir.x, -c_rkPPosDir.y))


func NEW_GetAdvancingRotationFromPixelPosition(c_rkPPosSrc: Vector3, c_rkPPosDst: Vector3) -> float:
	return NEW_GetAdvancingRotationFromDirPixelPosition(c_rkPPosDst - c_rkPPosSrc)


func NEW_GetAdvancingRotationFromDestPixelPosition(c_rkPPosDst: Vector3) -> float:
	return NEW_GetAdvancingRotationFromPixelPosition(m_kPPosCur, c_rkPPosDst)


# InstanceBaseMovement.cpp:91 CInstanceBase::NEW_SetAdvancingRotationFromDirPixelPosition
func NEW_SetAdvancingRotationFromDirPixelPosition(c_rkPPosDir: Vector3) -> void:
	var fClampDirRot: float = NEW_GetAdvancingRotationFromDirPixelPosition(c_rkPPosDir)
	m_fAdvancingRotation = fClampDirRot
	m_iRotatingDirection = GetRotatingDirection(m_fRotation, m_fAdvancingRotation)


func NEW_SetAdvancingRotationFromPixelPosition(c_rkPPosSrc: Vector3, c_rkPPosDst: Vector3) -> void:
	NEW_SetAdvancingRotationFromDirPixelPosition(c_rkPPosDst - c_rkPPosSrc)


func NEW_SetAdvancingRotationFromDestPixelPosition(c_rkPPosDst: Vector3) -> bool:
	if not NEW_CanMoveToDestPixelPosition(c_rkPPosDst):
		return false
	NEW_SetAdvancingRotationFromPixelPosition(m_kPPosCur, c_rkPPosDst)
	return true


# InstanceBaseMovement.cpp:124 CInstanceBase::SetAdvancingRotation
func SetAdvancingRotation(fRotation: float) -> void:
	var frotDifference: float = GetDegreeDifference(GetRotation(), fRotation)
	if frotDifference > 45.0:
		m_fRotSpd = m_fMaxRotSpd
	else:
		m_fRotSpd = m_fMaxRotSpd * 5.0 / 12.0
	m_fAdvancingRotation = ClampDegree(fRotation)
	m_iRotatingDirection = GetRotatingDirection(m_fRotation, m_fAdvancingRotation)


# ==============================================================================
# Movement & Speed (InstanceBaseMovement.cpp)
# ==============================================================================

# InstanceBaseMovement.cpp:6 CInstanceBase::SetAttackSpeed
func SetAttackSpeed(uAtkSpd: int) -> void:
	var spd: int = uAtkSpd
	if spd > 1100:
		spd = 0
	m_fAttackSpeed = float(spd) / 100.0
	m_kHorse.SetAttackSpeed(spd)
	_SyncActorPatch({"attack_speed": spd})


# InstanceBaseMovement.cpp:15 CInstanceBase::SetMoveSpeed
func SetMoveSpeed(uMovSpd: int) -> void:
	var spd: int = uMovSpd
	if spd > 1100:
		spd = 0
	m_fMoveSpeed = float(spd) / 100.0
	m_kHorse.SetMoveSpeed(spd)
	_SyncActorPatch({"move_speed": spd})


func SetRotationSpeed(fRotSpd: float) -> void:
	m_fMaxRotSpd = fRotSpd


func NEW_CanMoveToDestPixelPosition(c_rkPPosDst: Vector3) -> bool:
	return not (is_equal_approx(m_kPPosCur.x, c_rkPPosDst.x) and is_equal_approx(m_kPPosCur.y, c_rkPPosDst.y))


func StartWalking() -> void:
	m_isWalking = true
	m_dwCurrentMotionIndex = chr_constants.MOTION_RUN if m_isRunMode else chr_constants.MOTION_WALK
	if IsAffect(AFFECT_GYEONGGONG):
		m_adwCRCAffectEffect[AFFECT_GYEONGGONG] = __EffectContainer_AttachEffect(EFFECT_AFFECT_GYEONGGONG)
	elif IsAffect(AFFECT_KWAESOK):
		m_adwCRCAffectEffect[AFFECT_KWAESOK] = __EffectContainer_AttachEffect(EFFECT_AFFECT_KWAESOK)


func EndWalking(_fBlendingTime: float = 0.15) -> void:
	m_isGoing = false
	if m_isWalking or not m_isAttacked:
		m_isWalking = false
		m_dwCurrentMotionIndex = chr_constants.MOTION_WAIT
		if IsAffect(AFFECT_GYEONGGONG):
			__EffectContainer_DetachEffect(EFFECT_AFFECT_GYEONGGONG)
		elif IsAffect(AFFECT_KWAESOK):
			__EffectContainer_DetachEffect(EFFECT_AFFECT_KWAESOK)


func EndWalkingWithoutBlending() -> void:
	EndWalking(0.0)


func EndGoing() -> void:
	if not IsWaiting():
		EndWalking()
	m_isGoing = false


func NEW_Stop() -> void:
	if __IsSyncing() or isLock() or IsUsingSkill():
		return
	var was_moving: bool = m_isGoing or m_isWalking
	if not IsWaiting():
		EndWalking()
	m_isGoing = false
	m_isWalking = false
	if was_moving and __IsMainInstance():
		CPythonPlayerEventHandler.Instance().OnStop(m_kPPosCur, GetRotation())

func SetRunMode() -> void:
	m_isRunMode = true


func SetWalkMode() -> void:
	m_isRunMode = false


func BlockMovement() -> void:
	m_v3Movement = Vector3.ZERO


func NEW_SyncPixelPosition(nPPosX: int, nPPosY: int) -> void:
	SCRIPT_SetPixelPosition(float(nPPosX), float(nPPosY))


func NEW_SetOwner(dwOwnerVID: int) -> void:
	m_dwOwnerVID = dwOwnerVID & 0xFFFFFFFF


# InstanceBaseMovement.cpp:250 CInstanceBase::NEW_Goto
func NEW_Goto(c_rkPPosDst: Vector3, fDstRot: float) -> bool:
	if __IsSyncing():
		return false
	if IsUsingMovingSkill():
		SetAdvancingRotation(fDstRot)
		return true
	if isLock():
		return false
	if not NEW_CanMoveToDestPixelPosition(c_rkPPosDst):
		if not IsWaiting():
			EndWalking()
		return true
	var was_walking: bool = IsWalking()
	NEW_SetSrcPixelPosition(m_kPPosCur)
	NEW_SetDstPixelPosition(c_rkPPosDst)
	NEW_SetDstPixelPositionZ(m_kPPosSrc.z)
	m_fDstRot = fDstRot
	m_isGoing = true
	if not was_walking:
		StartWalking()
	NEW_SetAdvancingRotationFromPixelPosition(m_kPPosSrc, m_kPPosDst)
	if __IsMainInstance():
		if not was_walking:
			CPythonPlayerEventHandler.Instance().OnMove(m_kPPosCur, fDstRot)
		else:
			CPythonPlayerEventHandler.Instance().OnMoving(m_kPPosCur, fDstRot)
	return true

# InstanceBaseMovement.cpp:242 CInstanceBase::NEW_MoveToDestPixelPositionDirection
func NEW_MoveToDestPixelPositionDirection(c_rkPPosDst: Vector3) -> bool:
	var fDstRot: float = NEW_GetAdvancingRotationFromPixelPosition(m_kPPosCur, c_rkPPosDst)
	return NEW_Goto(c_rkPPosDst, fDstRot)


# InstanceBaseMovement.cpp:234 CInstanceBase::NEW_MoveToDestInstanceDirection
func NEW_MoveToDestInstanceDirection(rkInstDst: CInstanceBase) -> void:
	if rkInstDst == null:
		return
	NEW_MoveToDestPixelPositionDirection(rkInstDst.NEW_GetPixelPosition())


# InstanceBaseMovement.cpp:289 CInstanceBase::NEW_MoveToDirection
func NEW_MoveToDirection(fDirRot: float) -> void:
	if __IsSyncing():
		return
	if IsUsingMovingSkill():
		SetAdvancingRotation(fDirRot)
		return
	if isLock():
		return
	var was_walking: bool = IsWalking()
	SetAdvancingRotation(fDirRot)
	if not was_walking:
		StartWalking()
	var rad: float = deg_to_rad(fDirRot)
	var dx: float = sin(rad) * 300.0
	var dy: float = cos(rad) * 300.0
	NEW_SetSrcPixelPosition(m_kPPosCur)
	NEW_SetDstPixelPosition(Vector3(m_kPPosCur.x + dx, m_kPPosCur.y + dy, m_kPPosCur.z))
	m_isGoing = true
	if __IsMainInstance():
		if not was_walking:
			CPythonPlayerEventHandler.Instance().OnMove(m_kPPosCur, fDirRot)
		else:
			CPythonPlayerEventHandler.Instance().OnMoving(m_kPPosCur, fDirRot)

# ==============================================================================
# Motion & Fishing (InstanceBaseMotion.cpp, InstanceBase.cpp)
# ==============================================================================

# InstanceBaseMotion.cpp:9 CInstanceBase::SetMotionMode
func SetMotionMode(iMotionMode: int) -> void:
	m_iMotionMode = iMotionMode


# InstanceBaseMotion.cpp:14 CInstanceBase::GetMotionMode
func GetMotionMode(_dwMotionIndex: int = 0) -> int:
	return m_iMotionMode


# InstanceBaseMotion.cpp:19 CInstanceBase::SetLoopMotion
func SetLoopMotion(wMotion: int, _fBlendTime: float = 0.1, _fSpeedRatio: float = 1.0) -> void:
	m_wLoopMotion = wMotion & 0xFFFF
	m_dwCurrentMotionIndex = m_wLoopMotion
	_SyncActorMotion(m_wLoopMotion)


# InstanceBaseMotion.cpp:24 CInstanceBase::PushOnceMotion
func PushOnceMotion(wMotion: int, fBlendTime: float = 0.1, fSpeedRatio: float = 1.0) -> void:
	var mot: int = wMotion & 0xFFFF
	m_kOnceMotions.append([mot, fBlendTime])
	m_kMotionQueue.append({"type": "once", "motion": mot, "blend": fBlendTime, "speed": fSpeedRatio})
	m_dwCurrentMotionIndex = mot
	_SyncActorMotion(mot)


# InstanceBaseMotion.cpp:29 CInstanceBase::PushLoopMotion
func PushLoopMotion(wMotion: int, fBlendTime: float = 0.1, fSpeedRatio: float = 1.0) -> void:
	var mot: int = wMotion & 0xFFFF
	m_wLoopMotion = mot
	m_kMotionQueue.append({"type": "loop", "motion": mot, "blend": fBlendTime, "speed": fSpeedRatio})


func InterceptOnceMotion(wMotion: int, fBlendTime: float = 0.1, _uSkill: int = 0, fSpeedRatio: float = 1.0) -> bool:
	var mot: int = wMotion & 0xFFFF
	m_kMotionQueue.clear()
	m_dwCurrentMotionIndex = mot
	m_kOnceMotions.append([mot, fBlendTime])
	m_kMotionQueue.append({"type": "once", "motion": mot, "blend": fBlendTime, "speed": fSpeedRatio})
	_SyncActorMotion(mot)
	return true

func SetMotionIndex(motionIndex: int) -> bool:
	return InterceptOnceMotion(motionIndex)


func ResetLocalTime() -> void:
	m_fLocalTime = 0.0


func GetLocalTime() -> float:
	return m_fLocalTime


func SetEndStopMotion() -> void:
	m_isWalking = false


# InstanceBase.cpp:3350 CInstanceBase::Refresh
func Refresh(dwMotIndex: int = 1, isLoop: bool = true) -> void:
	RefreshState(dwMotIndex, isLoop)
	_SyncActorNodeFull()


# InstanceBase.cpp:3904 CInstanceBase::RefreshState
func RefreshState(dwMotIndex: int, isLoop: bool) -> void:
	var dwPartItemID: int = m_awPart[PART_WEAPON]
	var byItemType: int = 0xFF
	var bySubType: int = 0xFF
	var pItemData: CItemData = CItemManager.Instance().GetItemDataPointer(dwPartItemID)
	if pItemData != null:
		byItemType = pItemData.GetType()
		bySubType = pItemData.GetWeaponType()

	if IsPoly():
		SetMotionMode(chr_constants.MOTION_MODE_GENERAL)
	elif IsWearingDress():
		SetMotionMode(chr_constants.MOTION_MODE_WEDDING_DRESS)
	elif IsHoldingPickAxe():
		SetMotionMode(chr_constants.MOTION_MODE_HORSE if m_kHorse.IsMounting() else chr_constants.MOTION_MODE_GENERAL)
	elif byItemType == CItemData.ITEM_TYPE_ROD:
		SetMotionMode(chr_constants.MOTION_MODE_HORSE if m_kHorse.IsMounting() else chr_constants.MOTION_MODE_FISHING)
	elif m_kHorse.IsMounting():
		match bySubType:
			CItemData.WEAPON_SWORD:
				SetMotionMode(chr_constants.MOTION_MODE_HORSE_ONEHAND_SWORD)
			CItemData.WEAPON_TWO_HANDED:
				SetMotionMode(chr_constants.MOTION_MODE_HORSE_TWOHAND_SWORD)
			CItemData.WEAPON_DAGGER:
				SetMotionMode(chr_constants.MOTION_MODE_HORSE_DUALHAND_SWORD)
			CItemData.WEAPON_FAN:
				SetMotionMode(chr_constants.MOTION_MODE_HORSE_FAN)
			CItemData.WEAPON_BELL:
				SetMotionMode(chr_constants.MOTION_MODE_HORSE_BELL)
			CItemData.WEAPON_BOW:
				SetMotionMode(chr_constants.MOTION_MODE_HORSE_BOW)
			_:
				SetMotionMode(chr_constants.MOTION_MODE_HORSE)
	else:
		match bySubType:
			CItemData.WEAPON_SWORD:
				SetMotionMode(chr_constants.MOTION_MODE_ONEHAND_SWORD)
			CItemData.WEAPON_TWO_HANDED:
				SetMotionMode(chr_constants.MOTION_MODE_TWOHAND_SWORD)
			CItemData.WEAPON_DAGGER:
				SetMotionMode(chr_constants.MOTION_MODE_DUALHAND_SWORD)
			CItemData.WEAPON_BOW:
				SetMotionMode(chr_constants.MOTION_MODE_BOW)
			CItemData.WEAPON_FAN:
				SetMotionMode(chr_constants.MOTION_MODE_FAN)
			CItemData.WEAPON_BELL:
				SetMotionMode(chr_constants.MOTION_MODE_BELL)
			_:
				SetMotionMode(chr_constants.MOTION_MODE_GENERAL)

	if isLoop:
		SetLoopMotion(dwMotIndex)
	else:
		InterceptOnceMotion(dwMotIndex)


func ActEmotion(dwMotionNumber: int) -> void:
	m_isActingEmotion = true
	PushOnceMotion(dwMotionNumber)


# InstanceBaseMotion.cpp:133 CInstanceBase::ActDualEmotion
func ActDualEmotion(rkDstInst: CInstanceBase, wMotionNumber1: int, wMotionNumber2: int) -> void:
	if rkDstInst == null:
		return
	if not IsWaiting():
		SetLoopMotion(chr_constants.MOTION_WAIT, 0.05)
	if not rkDstInst.IsWaiting():
		rkDstInst.SetLoopMotion(chr_constants.MOTION_WAIT, 0.05)
	const c_fEmotionDistance := 100.0
	var kDirection: Vector3 = m_kPPosCur - rkDstInst.m_kPPosCur
	var fDistance: float = sqrt(kDirection.x * kDirection.x + kDirection.y * kDirection.y)
	var kDstPosition: Vector3 = rkDstInst.m_kPPosCur
	# Defect: InstanceBaseMotion.cpp:151 divided by fDistance without zero-distance check (NaN when overlapping).
	if fDistance > 0.0001:
		kDstPosition.x = rkDstInst.m_kPPosCur.x + (kDirection.x / fDistance) * c_fEmotionDistance
		kDstPosition.y = rkDstInst.m_kPPosCur.y + (kDirection.y / fDistance) * c_fEmotionDistance
	var dwCurTime: int = CTimer.ELTimer_GetServerMSec() + 500
	var packed: int = ((wMotionNumber1 & 0xFFFF) << 16) | (wMotionNumber2 & 0xFFFF)
	PushTCPStateExpanded(dwCurTime, kDstPosition, 0.0, FUNC_EMOTION, packed, rkDstInst.GetVirtualID())
	m_bEnableTCPState = false
	rkDstInst.m_bEnableTCPState = false


func StartFishing(frot: float) -> void:
	BlendRotation(frot)
	m_isFishing = true
	PushOnceMotion(chr_constants.MOTION_FISHING_THROW)
	PushLoopMotion(chr_constants.MOTION_FISHING_WAIT)


func StopFishing() -> void:
	m_isFishing = false
	InterceptOnceMotion(chr_constants.MOTION_FISHING_STOP)
	PushLoopMotion(chr_constants.MOTION_WAIT)


func ReactFishing() -> void:
	PushOnceMotion(chr_constants.MOTION_FISHING_REACT)
	PushLoopMotion(chr_constants.MOTION_FISHING_WAIT)


func CatchSuccess() -> void:
	m_isFishing = false
	InterceptOnceMotion(chr_constants.MOTION_FISHING_CATCH)
	PushLoopMotion(chr_constants.MOTION_WAIT)


func CatchFail() -> void:
	m_isFishing = false
	InterceptOnceMotion(chr_constants.MOTION_FISHING_FAIL)
	PushLoopMotion(chr_constants.MOTION_WAIT)


# ==============================================================================
# Combat & Skills (InstanceBaseBattle.cpp)
# ==============================================================================

func SetComboType(uComboType: int) -> void:
	m_uComboType = uComboType


func GetComboIndex() -> int:
	return m_dwComboIndex


# InstanceBaseBattle.cpp:358 CInstanceBase::NEW_UseSkill
func NEW_UseSkill(uSkill: int, uMot: int, _uMotLoopCount: int = 0, isMovingSkill: bool = false) -> bool:
	if IsDead() or IsStun() or IsKnockDown():
		return false
	if isMovingSkill:
		if not IsWalking():
			StartWalking()
		m_isGoing = true
	else:
		if IsWalking():
			EndWalking()
		m_isGoing = false
	SetAdvancingRotation(m_fTargetRotation)
	m_isUsingSkill = true
	m_isUsingMovingSkill = isMovingSkill
	InterceptOnceMotion(chr_constants.MOTION_SKILL + uMot, 0.1, uSkill, 1.0)
	return true


# InstanceBaseBattle.cpp:395 CInstanceBase::NEW_Attack
func NEW_Attack(fDirRot: Variant = null) -> void:
	var rot: float = GetRotation() if fDirRot == null else float(fDirRot)
	if IsDead() or IsStun() or IsKnockDown() or IsUsingSkill():
		return
	if IsWalking():
		EndWalking()
	m_isGoing = false
	if IsPoly():
		InputNormalAttack(rot)
	else:
		InputComboAttack(rot)


func NEW_AttackToDestPixelPositionDirection(c_rkPPosDst: Vector3) -> void:
	var fDirRot: float = NEW_GetRotationFromDestPixelPosition(c_rkPPosDst)
	NEW_Attack(fDirRot)


func NEW_AttackToDestInstanceDirection(rkInstDst: CInstanceBase) -> bool:
	if rkInstDst == null:
		return false
	NEW_AttackToDestPixelPositionDirection(rkInstDst.NEW_GetPixelPosition())
	return true


# GameLib/GameType.h:58-64 NRaceData::EMotionType
const NRACE_MOTION_TYPE_NONE: int = 0
const NRACE_MOTION_TYPE_NORMAL: int = 1
const NRACE_MOTION_TYPE_COMBO: int = 2
const NRACE_MOTION_TYPE_SKILL: int = 3

# GameLib/ActorInstance.h EMotionPushType
const MOT_PUSH_NONE: int = 0
const MOT_PUSH_ONCE: int = 1
const MOT_PUSH_LOOP: int = 2

# GameLib/ActorInstance.h m_kCurMotNode & m_pkCurRaceMotionData
var m_kCurAttackMotionData: Dictionary = {}
var m_kCurMotNode: Dictionary = {
	"iMotionType": MOT_PUSH_NONE,
	"fStartTime": 0.0,
	"fEndTime": 0.0,
	"fDuration": 0.0,
	"fSpeedRatio": 1.0,
	"uSkill": 0,
}
var m_HitDataMap: Dictionary = {} # hit_data_idx -> { victim_vid: next_hit_local_time }
var m_fSecondElapsed: float = 0.0
var _m_moveMsaCacheKey: String = ""
var _m_moveMsaData: Dictionary = {}


func _GetRaceManager() -> Variant:
	var rm: Variant = CPythonCharacterManager.Instance().GetRaceManager()
	if rm == null:
		var rm_scr: GDScript = load("res://scripts/actors/race_manager.gd") as GDScript
		if rm_scr != null:
			rm = rm_scr.new()
			CPythonCharacterManager.Instance().m_pkRaceManager = rm
	return rm


# GameLib/ActorInstance.cpp:461 CActorInstance::__AccumulationMovement
# Applies the active run/walk .msa Accumulation vector per frame (zero invented fallback speeds).
func __AccumulationMovement(fRot: float) -> void:
	if IsWaiting():
		return
	var is_mount: bool = m_kHorse.IsMounting()
	var mkey: String = "run" if m_isRunMode else "walk"
	var key: String = "%d|%d|%s|%d" % [m_dwRace, m_dwWeapon, mkey, 1 if is_mount else 0]
	if _m_moveMsaCacheKey != key:
		_m_moveMsaCacheKey = key
		_m_moveMsaData = {}
		var rm: Variant = _GetRaceManager()
		if rm != null and IsPC():
			_m_moveMsaData = rm.call("resolve_pc_motion_data", m_dwRace, mkey, m_dwWeapon, is_mount)
	var dur: float = float(_m_moveMsaData.get("duration", 0.0))
	var acc_v: Variant = _m_moveMsaData.get("accumulation_m2", Vector3.ZERO)
	if dur <= 0.001 or not (acc_v is Vector3):
		return
	var acc: Vector3 = acc_v as Vector3
	var step_scale: float = (m_fSecondElapsed * maxf(0.1, m_fMoveSpeed)) / dur
	var dx_local: float = acc.x * step_scale
	var dy_local: float = acc.y * step_scale
	var rad: float = deg_to_rad(fRot)
	var c: float = cos(rad)
	var s: float = sin(rad)
	# ActorInstance.cpp:469-472 D3DXMatrixRotationZ(fRot) * accumulation; pixel Y is -world Y
	var world_dx: float = dx_local * c - dy_local * s
	var world_dy: float = dx_local * s + dy_local * c
	m_v3Movement += Vector3(world_dx, -world_dy, 0.0)


func _StartAttackMotionNode(combo_idx: int) -> void:
	m_kCurAttackMotionData = {}
	m_HitDataMap.clear()
	var rm: Variant = _GetRaceManager()
	var dur: float = 0.0
	if rm != null:
		var msa: Dictionary = rm.call("resolve_melee_motion_data", m_dwRace, combo_idx, m_dwWeapon, m_kHorse.IsMounting())
		m_kCurAttackMotionData = msa
		dur = float(msa.get("duration", 0.0))
	var speed_ratio: float = maxf(0.1, m_fAttackSpeed)
	m_kCurMotNode["iMotionType"] = MOT_PUSH_ONCE
	m_kCurMotNode["fStartTime"] = m_fLocalTime
	m_kCurMotNode["fDuration"] = dur
	m_kCurMotNode["fSpeedRatio"] = speed_ratio
	m_kCurMotNode["fEndTime"] = m_fLocalTime + (dur / speed_ratio)
	m_kCurMotNode["uSkill"] = 0


# GameLib/ActorInstanceBattle.cpp:448 CActorInstance::GetAttackingElapsedTime
func GetAttackingElapsedTime() -> float:
	return (m_fLocalTime - float(m_kCurMotNode["fStartTime"])) * float(m_kCurMotNode["fSpeedRatio"])


# GameLib/ActorInstanceMotion.cpp:155 CActorInstance::CurrentMotionProcess
func CurrentMotionProcess() -> void:
	if IsDead():
		return
	if int(m_kCurMotNode["iMotionType"]) == MOT_PUSH_ONCE and float(m_kCurMotNode["fDuration"]) > 0.0:
		if m_fLocalTime > float(m_kCurMotNode["fEndTime"]):
			m_kCurMotNode["iMotionType"] = MOT_PUSH_LOOP
			m_isAttacking = false
			m_isNormalAttacking = false
			m_isComboAttacking = false
			m_dwComboIndex = 0
			m_isPreInput = false
			m_kCurAttackMotionData = {}
			m_HitDataMap.clear()
			SetLoopMotion(chr_constants.MOTION_WAIT)


# GameLib/ActorInstanceBattle.cpp:454 CActorInstance::__CanInputNormalAttackCommand
func __CanInputNormalAttackCommand() -> bool:
	if not m_isAttacking:
		return true
	if m_isNormalAttacking:
		var dur: float = float(m_kCurMotNode["fDuration"])
		if dur <= 0.0 or GetAttackingElapsedTime() > dur * 0.9:
			return true
	return false


# InstanceBaseBattle.cpp:445 / ActorInstanceBattle.cpp:151 CInstanceBase::InputNormalAttack
func InputNormalAttack(fAtkDirRot: float) -> void:
	if not __CanInputNormalAttackCommand():
		return
	SetRotation(fAtkDirRot)
	m_isAttacking = true
	m_isNormalAttacking = true
	m_isComboAttacking = false
	m_dwComboIndex = 0
	m_isPreInput = false
	m_fAttackElapsedTime = 0.0
	_StartAttackMotionNode(0)
	InterceptOnceMotion(chr_constants.MOTION_NORMAL_ATTACK)
	if __IsMainInstance():
		CPythonPlayerEventHandler.Instance().OnAttack(m_kPPosCur, fAtkDirRot, 0)


func __RunNextCombo(fAtkDirRot: float) -> void:
	SetRotation(fAtkDirRot)
	m_isAttacking = true
	m_isComboAttacking = true
	m_isNormalAttacking = false
	m_isPreInput = false
	m_dwComboIndex = (m_dwComboIndex % 4) + 1
	m_dwLastComboIndex = m_dwComboIndex
	m_fAttackElapsedTime = 0.0
	_StartAttackMotionNode(m_dwComboIndex)
	InterceptOnceMotion(chr_constants.MOTION_COMBO_ATTACK_1 + m_dwComboIndex - 1)
	if __IsMainInstance():
		CPythonPlayerEventHandler.Instance().OnAttack(m_kPPosCur, fAtkDirRot, m_dwComboIndex)


# InstanceBaseBattle.cpp:450 / ActorInstanceBattle.cpp:160 CInstanceBase::InputComboAttack
func InputComboAttack(fAtkDirRot: float) -> void:
	if m_isPreInput:
		return
	if not m_isAttacking or m_dwComboIndex == 0:
		__RunNextCombo(fAtkDirRot)
		return
	var fElapsedTime: float = GetAttackingElapsedTime()
	if bool(m_kCurAttackMotionData.get("is_combo_motion", false)):
		var fEnd: float = float(m_kCurAttackMotionData.get("combo_input_end_time", 0.0))
		var fNext: float = float(m_kCurAttackMotionData.get("next_combo_time", 0.0))
		var fStart: float = float(m_kCurAttackMotionData.get("combo_input_start_time", 0.0))
		if fEnd > 0.0 and fElapsedTime > fEnd:
			return
		if fNext > 0.0 and fElapsedTime > fNext:
			__RunNextCombo(fAtkDirRot)
			return
		if fStart > 0.0 and fElapsedTime > fStart:
			m_isPreInput = true
			return
	else:
		var dur: float = float(m_kCurMotNode["fDuration"])
		if dur <= 0.0 or fElapsedTime > dur * 0.9:
			__RunNextCombo(fAtkDirRot)


# GameLib/ActorInstanceBattle.cpp:219 CActorInstance::ComboProcess
func ComboProcess() -> void:
	if m_dwComboIndex == 0:
		m_isPreInput = false
		return
	if m_isPreInput:
		var fNext: float = float(m_kCurAttackMotionData.get("next_combo_time", 0.0))
		if fNext <= 0.0 or GetAttackingElapsedTime() > fNext:
			m_isPreInput = false
			__RunNextCombo(m_fTargetRotation)
func RunNormalAttack(fAtkDirRot: float) -> void:
	EndGoing()
	InputNormalAttack(fAtkDirRot)


func RunComboAttack(fAtkDirRot: float, wMotionIndex: int) -> void:
	EndGoing()
	SetRotation(fAtkDirRot)
	m_isAttacking = true
	m_isComboAttacking = true
	m_dwComboIndex = wMotionIndex
	m_fAttackElapsedTime = 0.0
	InterceptOnceMotion(wMotionIndex)


func NEW_IsClickableDistanceDestPixelPosition(c_rkPPosDst: Vector3) -> bool:
	return NEW_GetDistanceFromDestPixelPosition(c_rkPPosDst) <= 150.0


func NEW_IsClickableDistanceDestInstance(rkInstDst: CInstanceBase) -> bool:
	if rkInstDst == null:
		return false
	var fDistance: float = 150.0
	if IsBowMode():
		fDistance = __GetBowRange()
	if rkInstDst.IsNPC():
		fDistance = 500.0
	if rkInstDst.IsResource():
		fDistance = 100.0
	return NEW_GetDistanceFromDestInstance(rkInstDst) <= fDistance


func NEW_GetInstanceVectorInCircleRange(fSkillDistance: float) -> Array:
	var result: Array = []
	var mgr: CPythonCharacterManager = CPythonCharacterManager.Instance()
	for inst_v: Variant in mgr.m_kAliveInstMap.values():
		var pkInstEach: CInstanceBase = inst_v as CInstanceBase
		if pkInstEach == null or pkInstEach == self:
			continue
		if not IsAttackableInstance(pkInstEach):
			continue
		var d: float = NEW_GetDistanceFromDestInstance(pkInstEach)
		if d <= fSkillDistance:
			result.append({"dist": d, "inst": pkInstEach})
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dist"]) < float(b["dist"]))
	var out: Array = []
	for item: Dictionary in result:
		out.append(item["inst"])
	return out


# Helper returning this actor's collision radius in Metin2 cm from its bound 3D ActorInstance
# (or registered bounding sphere when headless without a 3D node).
func _GetCollisionRadiusCm() -> float:
	if m_pkActorNode != null and is_instance_valid(m_pkActorNode):
		var r_m: float = float(m_pkActorNode.get("collision_radius"))
		if r_m > 0.0:
			return r_m * 100.0
	var r_box: float = (m_v3BoundMax.x - m_v3BoundMin.x) * 0.5
	return r_box if r_box > 0.0 else 50.0


# ActorInstanceCollisionDetection.cpp:578 CActorInstance::TestActorCollision
func TestActorCollision(rkVictim: CInstanceBase) -> bool:
	if rkVictim == null or rkVictim == self or rkVictim.IsDead():
		return false
	var v_race: int = rkVictim.GetRace()
	# ENABLE_PETS_WITHOUT_COLLISIONS / ENABLE_SHOPS_WITHOUT_COLLISIONS / ENABLE_MOUNTS_WITHOUT_COLLISIONS
	if (v_race >= 34001 and v_race <= 34099) or (v_race >= 30000 and v_race <= 30001) or (v_race >= 20101 and v_race <= 20299):
		return false
	var v3Next: Vector3 = m_kPPosCur + m_v3Movement
	var dx_cur: float = rkVictim.m_kPPosCur.x - m_kPPosCur.x
	var dy_cur: float = rkVictim.m_kPPosCur.y - m_kPPosCur.y
	var dist_cur_sq: float = dx_cur * dx_cur + dy_cur * dy_cur
	if dist_cur_sq > 800.0 * 800.0:
		return false
	var dx_next: float = rkVictim.m_kPPosCur.x - v3Next.x
	var dy_next: float = rkVictim.m_kPPosCur.y - v3Next.y
	var dist_next_sq: float = dx_next * dx_next + dy_next * dy_next
	var min_dist: float = _GetCollisionRadiusCm() + rkVictim._GetCollisionRadiusCm()
	if dist_next_sq < min_dist * min_dist and dist_next_sq <= dist_cur_sq:
		return true
	return false


# InstanceBaseBattle.cpp:504 CInstanceBase::CheckAdvancing
func CheckAdvancing() -> bool:
	if IsAffect(AFFECT_INVISIBILITY) and not __MainCanSeeHiddenThing():
		return false
	if m_isSkipCollision:
		return false
	var uCollisionCount: int = 0
	var mgr: CPythonCharacterManager = CPythonCharacterManager.Instance()
	for inst_v: Variant in mgr.m_kAliveInstMap.values():
		var pkInstEach: CInstanceBase = inst_v as CInstanceBase
		if pkInstEach == null or pkInstEach == self or pkInstEach.m_isSkipCollision or pkInstEach.IsShaman():
			continue
		if TestActorCollision(pkInstEach):
			uCollisionCount += 1
			if uCollisionCount == 2:
				BlockMovement()
				return true
			# AdjustDynamicCollisionMovement: project out penetration component along victim normal
			var v3Next: Vector3 = m_kPPosCur + m_v3Movement
			var dx: float = v3Next.x - pkInstEach.m_kPPosCur.x
			var dy: float = v3Next.y - pkInstEach.m_kPPosCur.y
			var dist: float = sqrt(dx * dx + dy * dy)
			var min_dist: float = _GetCollisionRadiusCm() + pkInstEach._GetCollisionRadiusCm()
			if dist > 0.001:
				var push: float = min_dist - dist
				m_v3Movement.x += (dx / dist) * push
				m_v3Movement.y += (dy / dist) * push
			if TestActorCollision(pkInstEach):
				BlockMovement()
				return true

	var rkBG: CPythonBackground = CPythonBackground.Instance()
	# Defect: InstanceBaseBattle.cpp:567 divided by float(iStep) when iStep == 0; guarded cleanly.
	var iStep: int = int(m_v3Movement.length() / 10.0)
	if iStep > 0:
		var v3CheckStep: Vector3 = m_v3Movement / float(iStep)
		var v3CheckPosition: Vector3 = m_kPPosCur
		for _j in range(iStep):
			v3CheckPosition += v3CheckStep
			if rkBG.isAttrOn(v3CheckPosition.x, -v3CheckPosition.y, CPythonBackground.ATTRIBUTE_BLOCK):
				BlockMovement()
	var v3NextPosition: Vector3 = m_kPPosCur + m_v3Movement
	if rkBG.isAttrOn(v3NextPosition.x, -v3NextPosition.y, CPythonBackground.ATTRIBUTE_BLOCK):
		BlockMovement()
		return true
	return false


# GameLib/ActorInstanceCollisionDetection.cpp CActorInstance::CanCheckAttacking
func CanCheckAttacking() -> bool:
	if not m_isAttacking or m_kCurAttackMotionData.is_empty():
		return false
	return bool(m_kCurAttackMotionData.get("is_attacking_motion", false)) or not (m_kCurAttackMotionData.get("hit_data", []) as Array).is_empty()


# InstanceBaseBattle.cpp:413 CInstanceBase::AttackProcess
func AttackProcess() -> void:
	if not CanCheckAttacking():
		return
	var pkInstLast: CInstanceBase = null
	var rkChrMgr := CPythonCharacterManager.Instance()
	for inst_v: Variant in rkChrMgr.m_kAliveInstMap.values():
		var pkInstEach: CInstanceBase = inst_v as CInstanceBase
		if pkInstEach == null or pkInstEach == self:
			continue
		if not IsAttackableInstance(pkInstEach):
			continue
		if CheckAttacking(pkInstEach):
			pkInstLast = pkInstEach
	if pkInstLast != null:
		m_dwLastDmgActorVID = pkInstLast.GetVirtualID()


# InstanceBaseBattle.cpp:592 CInstanceBase::CheckAttacking
func CheckAttacking(rkInstVictim: CInstanceBase) -> bool:
	if rkInstVictim == null:
		return false
	if IsInSafe() or rkInstVictim.IsInSafe():
		return false
	return AttackingProcess(rkInstVictim)


# GameLib/ActorInstanceCollisionDetection.cpp:479 CActorInstance::AttackingProcess
func AttackingProcess(rVictim: CInstanceBase) -> bool:
	if rVictim == null or rVictim.IsAffect(AFFECT_INVISIBILITY):
		return false
	if __NormalAttackProcess(rVictim):
		return true
	return false


# GameLib/ActorInstanceCollisionDetection.cpp:333 CActorInstance::__NormalAttackProcess
func __NormalAttackProcess(rVictim: CInstanceBase) -> bool:
	if not CanCheckAttacking() or not IsAttackableInstance(rVictim):
		return false
	var self_pos := Vector3(m_kPPosCur.x, -m_kPPosCur.y, m_kPPosCur.z)
	var victim_pos := Vector3(rVictim.m_kPPosCur.x, -rVictim.m_kPPosCur.y, rVictim.m_kPPosCur.z)
	var diff := Vector3(victim_pos.x - self_pos.x, victim_pos.y - self_pos.y, 0.0)
	var dist_sq: float = diff.length_squared()
	# ActorInstanceCollisionDetection.cpp:340-350
	if GameUtil.IS_HUGE_RACE(rVictim.GetRace()):
		if dist_sq >= 500.0 * 500.0:
			return false
	else:
		if dist_sq >= 300.0 * 300.0:
			return false

	const c_fAttackRadius: float = 20.0 # ActorInstanceCollisionDetection.cpp:355
	var hit_list: Array = m_kCurAttackMotionData.get("hit_data", [])
	if hit_list.is_empty():
		return false
	var motiontime: float = GetAttackingElapsedTime()
	var prev_motiontime: float = motiontime - m_fSecondElapsed * float(m_kCurMotNode["fSpeedRatio"])
	var motion_type: int = int(m_kCurAttackMotionData.get("motion_type", 0))
	var invisible_time: float = float(m_kCurAttackMotionData.get("invisible_time", 0.0))
	var hit_limit: int = int(m_kCurAttackMotionData.get("hit_limit_count", 0))
	var victim_vid: int = rVictim.GetVirtualID()
	var victim_radius: float = rVictim._GetCollisionRadiusCm()
	var rad: float = deg_to_rad(GetRotation())
	var c: float = cos(rad)
	var s: float = sin(rad)

	for hi in range(hit_list.size()):
		var hd: Dictionary = hit_list[hi]
		var hit_map: Dictionary = m_HitDataMap.get(hi, {})
		if hit_map.has(victim_vid):
			# ActorInstanceCollisionDetection.cpp:374
			if motion_type == NRACE_MOTION_TYPE_COMBO or float(hit_map[victim_vid]) > m_fLocalTime:
				continue
		var map_hit_pos: Array = hd.get("map_hit_position", [])
		for hp_v in map_hit_pos:
			var hp: Dictionary = hp_v as Dictionary
			var t: float = float(hp["time"])
			# ActorInstanceCollisionDetection.cpp:380-381 [motiontime - elapsed, motiontime]
			if t < prev_motiontime or t > motiontime:
				continue
			var src_last: Vector3 = hp["last_pos"] as Vector3
			var src_pos: Vector3 = hp["pos"] as Vector3
			var dsi_pos := Vector3(
				src_pos.x * c - src_pos.y * s + self_pos.x,
				src_pos.x * s + src_pos.y * c + self_pos.y,
				src_pos.z + self_pos.z)
			var dsi_last := Vector3(
				src_last.x * c - src_last.y * s + self_pos.x,
				src_last.x * s + src_last.y * c + self_pos.y,
				src_last.z + self_pos.z)
			# ActorInstanceCollisionDetection.cpp:420 DetectCollisionDynamicZCylinderVSDynamicZCylinder
			if GameUtil.DetectCollisionDynamicZCylinderVSDynamicZCylinder(
					dsi_last, dsi_pos, c_fAttackRadius,
					victim_pos, victim_pos, victim_radius):
				var cur_hits: int = hit_map.size() + 1
				# ActorInstanceCollisionDetection.cpp:441-456
				if motion_type == NRACE_MOTION_TYPE_COMBO or motion_type == NRACE_MOTION_TYPE_NORMAL:
					if cur_hits > 32:
						return false
				else:
					if hit_limit > 0 and cur_hits > hit_limit:
						return false
				hit_map[victim_vid] = m_fLocalTime + invisible_time
				m_HitDataMap[hi] = hit_map
				__ProcessDataAttackSuccess(rVictim, int(m_kCurMotNode["uSkill"]))
				return true
	return false


# GameLib/ActorInstanceBattle.cpp CActorInstance::__ProcessDataAttackSuccess
func __ProcessDataAttackSuccess(rVictim: CInstanceBase, uSkill: int) -> void:
	if __IsMainInstance():
		CPythonPlayerEventHandler.Instance().OnHit(uSkill, rVictim, true)
# ==============================================================================
# Effects, Affects, Emoticons, Name/Title Colors (InstanceBaseEffect.cpp)
# ==============================================================================

func AttachEffect(eEftType: int, fScale: float = 1.0) -> int:
	return __AttachEffect(eEftType, fScale)


func DetachEffect(dwEID: int) -> void:
	__DetachEffect(dwEID)


func AttachEffectByID(iParentPartIndex: int, pszBoneName: Variant, iEffectID: int, iLife: int = -1) -> int:
	var eid: int = _ms_nextEffectInstanceID
	_ms_nextEffectInstanceID += 1
	m_kAttachedEffects[eid] = {
		"part": iParentPartIndex,
		"bone": "" if pszBoneName == null else String(pszBoneName),
		"effect_id": iEffectID,
		"life": iLife,
	}
	return eid


func AttachEffectByName(iParentPartIndex: int, pszBoneName: Variant, pszEffectName: String, iLife: int = -1) -> int:
	var eid: int = _ms_nextEffectInstanceID
	_ms_nextEffectInstanceID += 1
	m_kAttachedEffects[eid] = {
		"part": iParentPartIndex,
		"bone": "" if pszBoneName == null else String(pszBoneName),
		"effect_name": pszEffectName,
		"life": iLife,
	}
	return eid


func __AttachEffect(eEftType: int, fScale: float = 1.0) -> int:
	if IsAffect(AFFECT_INVISIBILITY) and not __MainCanSeeHiddenThing():
		return 0
	if eEftType < 0 or eEftType >= EFFECT_NUM:
		return 0
	var bone: String = String(ms_astAffectEffectAttachBone.get(eEftType, ""))
	var crc: int = int(ms_adwCRCAffectEffect.get(eEftType, eEftType + 1))
	var eid: int = AttachEffectByID(0, bone, crc)
	m_kAttachedEffects[eid]["type"] = eEftType
	m_kAttachedEffects[eid]["scale"] = fScale
	return eid


func __DetachEffect(dwEID: int) -> void:
	if dwEID != 0:
		m_kAttachedEffects.erase(dwEID)


func __EffectContainer_AttachEffect(dwEftKey: int) -> int:
	if m_kEffectContainer.has(dwEftKey):
		return 0
	var dwEftID: int = __AttachEffect(dwEftKey, m_v3Scale.x)
	m_kEffectContainer[dwEftKey] = dwEftID
	return dwEftID


func __EffectContainer_DetachEffect(dwEftKey: int) -> void:
	if not m_kEffectContainer.has(dwEftKey):
		return
	var dwEftID: int = int(m_kEffectContainer[dwEftKey])
	__DetachEffect(dwEftID)
	m_kEffectContainer.erase(dwEftKey)


func __EffectContainer_Destroy() -> void:
	for eid_v: Variant in m_kEffectContainer.values():
		__DetachEffect(int(eid_v))
	m_kEffectContainer.clear()


func __AttachEfektBossa() -> void:
	if not __IsExistMainInstance():
		return
	if IsWarp() or IsObject() or IsFlag() or IsResource():
		return
	__EffectContainer_AttachEffect(EFEKT_BOSSA)


func __AttachEmpireEffect(eEmpire: int) -> void:
	if not __IsExistMainInstance():
		return
	var pkInstMain: CInstanceBase = __GetMainInstancePtr()
	if IsWarp() or IsObject() or IsFlag() or IsResource() or IsShaman():
		return
	if not pkInstMain.IsGameMaster():
		if pkInstMain.IsSameEmpire(self):
			return
		if IsAffect(AFFECT_EUNHYEONG):
			return
	if IsGameMaster():
		return
	__EffectContainer_AttachEffect(EFFECT_EMPIRE + eEmpire)


func __StoneSmoke_Destroy() -> void:
	if m_kStoneSmokeEftID == 0:
		return
	__DetachEffect(m_kStoneSmokeEftID)
	m_kStoneSmokeEftID = 0


func __StoneSmoke_Create(eSmoke: int) -> void:
	m_kStoneSmokeEftID = AttachEffectByID(0, "", eSmoke + 1)


func LevelUp() -> void:
	__AttachEffect(EFFECT_LEVELUP)


func SkillUp() -> void:
	__AttachEffect(EFFECT_SKILLUP)


func AttachSpecialEffect(effect: int, fScale: float = 1.0) -> void:
	__AttachEffect(effect, fScale)


func OnSelected() -> void:
	if IsStoneDoor() or IsDead():
		return
	__EffectContainer_AttachEffect(EFFECT_SELECT)


func OnUnselected() -> void:
	__EffectContainer_DetachEffect(EFFECT_SELECT)


func OnTargeted() -> void:
	if IsStoneDoor() or IsDead():
		return
	__EffectContainer_AttachEffect(EFFECT_TARGET)


func OnUntargeted() -> void:
	__EffectContainer_DetachEffect(EFFECT_TARGET)


func AttachTextTail() -> void:
	if m_isTextTail:
		return
	m_isTextTail = true


# InstanceBaseEffect.cpp:712 CInstanceBase::DetachTextTail
func DetachTextTail() -> void:
	if not m_isTextTail:
		return
	m_isTextTail = false
	CPythonNetworkStream._CallInstance("CPythonTextTail", "DeleteCharacterTextTail", [GetVirtualID()])


# InstanceBaseEffect.cpp:748 CInstanceBase::RefreshTextTail
func RefreshTextTail() -> void:
	CPythonNetworkStream._CallInstance(
		"CPythonTextTail", "SetCharacterTextTailColor", [GetVirtualID(), GetNameColor()]
	)
	var iAlignmentGrade: int = GetAlignmentGrade()
	if iAlignmentGrade == TITLE_NONE:
		CPythonNetworkStream._CallInstance("CPythonTextTail", "DetachTitle", [GetVirtualID()])
	else:
		if g_TitleNameMap.has(iAlignmentGrade):
			var c_rstrTitleName: String = String(g_TitleNameMap[iAlignmentGrade])
			CPythonNetworkStream._CallInstance(
				"CPythonTextTail", "AttachTitle", [GetVirtualID(), c_rstrTitleName, GetTitleColor()]
			)


func RefreshTextTailTitle() -> void:
	RefreshTextTail()


# InstanceBaseEffect.cpp:515 CInstanceBase::GetNameColor
func GetNameColor() -> Color:
	return GetIndexedNameColor(GetNameColorIndex())


# InstanceBaseEffect.cpp:520 CInstanceBase::GetNameColorIndex
func GetNameColorIndex() -> int:
	if IsPC():
		if m_isKiller:
			return NAMECOLOR_PK
		if __IsExistMainInstance() and not __IsMainInstance():
			var pkInstMain: CInstanceBase = __GetMainInstancePtr()
			if pkInstMain != null:
				var dwVIDMain: int = pkInstMain.GetVirtualID()
				var dwVIDSelf: int = GetVirtualID()
				if pkInstMain.GetDuelMode() != DUEL_NONE:
					if pkInstMain.GetDuelMode() == DUEL_CANNOTATTACK:
						return NAMECOLOR_PC + GetEmpireID()
					if pkInstMain.GetDuelMode() == DUEL_START:
						return NAMECOLOR_PVP if __FindDUELKey(dwVIDMain, dwVIDSelf) else NAMECOLOR_PC + GetEmpireID()
				if pkInstMain.IsSameEmpire(self):
					if __FindPVPKey(dwVIDMain, dwVIDSelf):
						return NAMECOLOR_PVP
					if __FindGVGKey(pkInstMain.GetGuildID(), GetGuildID()):
						return NAMECOLOR_PVP
				else:
					return NAMECOLOR_PVP
		if IsPartyMember():
			return NAMECOLOR_PARTY
		return NAMECOLOR_PC + GetEmpireID()
	elif IsNPC():
		return NAMECOLOR_NPC
	elif IsEnemy() or IsPoly():
		return NAMECOLOR_MOB
	# Defect: InstanceBaseEffect.cpp:580 returned D3DXCOLOR(0xffffffff) cast to UINT;
	# returning NAMECOLOR_NUM safely yields default white in GetIndexedNameColor.
	return NAMECOLOR_NUM


# InstanceBaseEffect.cpp:583 CInstanceBase::GetTitleColor
func GetTitleColor() -> Color:
	var uGrade: int = GetAlignmentGrade()
	if uGrade < 0 or uGrade >= TITLE_NUM:
		return Color(1.0, 1.0, 1.0, 1.0)
	if g_akD3DXClrTitle.has(uGrade):
		return g_akD3DXClrTitle[uGrade] as Color
	return Color(1.0, 1.0, 1.0, 1.0)


func IsAffect(uAffect: int) -> bool:
	return m_kAffectFlagContainer.IsSet(uAffect)


func __ClearAffects() -> void:
	if IsStone() and GetVirtualNumber() != MELEY_LAIR_DUNGEON_STATUE:
		__StoneSmoke_Destroy()
	else:
		for key_v: Variant in m_adwCRCAffectEffect.keys():
			__DetachEffect(int(m_adwCRCAffectEffect[key_v]))
		m_adwCRCAffectEffect.clear()
		m_kAffectFlagContainer.Clear()


# InstanceBaseEffect.cpp:855 CInstanceBase::SetAffectFlagContainer
func SetAffectFlagContainer(c_rkAffectFlagContainer: CAffectFlagContainer) -> void:
	if c_rkAffectFlagContainer == null:
		return
	if IsBuilding():
		return
	if IsStone() and GetVirtualNumber() != MELEY_LAIR_DUNGEON_STATUE:
		m_kAffectFlagContainer.CopyInstance(c_rkAffectFlagContainer)
		var eSmoke: int = 0
		if m_kAffectFlagContainer.IsSet(STONE_SMOKE8):
			eSmoke = 3
		elif m_kAffectFlagContainer.IsSet(STONE_SMOKE5) or m_kAffectFlagContainer.IsSet(STONE_SMOKE6) or m_kAffectFlagContainer.IsSet(STONE_SMOKE7):
			eSmoke = 2
		elif m_kAffectFlagContainer.IsSet(STONE_SMOKE2) or m_kAffectFlagContainer.IsSet(STONE_SMOKE3) or m_kAffectFlagContainer.IsSet(STONE_SMOKE4):
			eSmoke = 1
		__StoneSmoke_Destroy()
		__StoneSmoke_Create(eSmoke)
		return
	for i: int in range(CAffectFlagContainer.BIT_SIZE):
		var isOldSet: bool = m_kAffectFlagContainer.IsSet(i)
		var isNewSet: bool = c_rkAffectFlagContainer.IsSet(i)
		if isOldSet != isNewSet:
			__SetAffect(i, isNewSet)
	m_kAffectFlagContainer.CopyInstance(c_rkAffectFlagContainer)


# InstanceBaseEffect.cpp:876 CInstanceBase::SCRIPT_SetAffect
func SCRIPT_SetAffect(eAffect: int, isVisible: bool) -> void:
	if eAffect >= 0 and eAffect < CAffectFlagContainer.BIT_SIZE:
		m_kAffectFlagContainer.Set(eAffect, isVisible)
	__SetAffect(eAffect, isVisible)


# InstanceBaseEffect.cpp:950 CInstanceBase::__SetAffect
func __SetAffect(eAffect: int, isVisible: bool) -> void:
	match eAffect:
		AFFECT_YMIR:
			if IsAffect(AFFECT_INVISIBILITY) and not __MainCanSeeHiddenThing():
				return
		AFFECT_CHEONGEUN:
			m_isResistFallen = isVisible
		AFFECT_GEOMGYEONG:
			if isVisible:
				if IsWearingDress():
					return
				if m_dwGeomgyeongEffect != 0:
					__DetachEffect(m_dwGeomgyeongEffect)
				m_fReachScale = 1.5
				var eff: int = (EFFECT_WEAPON + WEAPON_TWOHAND) if m_iMotionMode == chr_constants.MOTION_MODE_TWOHAND_SWORD else (EFFECT_WEAPON + WEAPON_ONEHAND)
				m_dwGeomgyeongEffect = __AttachEffect(eff)
			else:
				m_fReachScale = 1.0
				__DetachEffect(m_dwGeomgyeongEffect)
				m_dwGeomgyeongEffect = 0
			return
		AFFECT_REVIVE_INVISIBILITY, AFFECT_EUNHYEONG:
			if isVisible:
				if not IsWearingDress():
					SetAlpha(0.5 if (__IsMainInstance() or __MainCanSeeHiddenThing()) else 0.0)
			else:
				if not (IsAffect(AFFECT_INVISIBILITY) and __MainCanSeeHiddenThing()):
					SetAlpha(1.0)
		AFFECT_GYEONGGONG, AFFECT_KWAESOK:
			if isVisible and not IsWalking():
				return
		AFFECT_INVISIBILITY:
			if __MainCanSeeHiddenThing():
				SetAlpha(0.5 if isVisible else 1.0)
			else:
				if isVisible:
					__EffectContainer_Destroy()
					DetachTextTail()
				else:
					SetAlpha(1.0)
					AttachTextTail()
					RefreshTextTail()
				return
		AFFECT_STUN:
			m_isSleep = isVisible
			m_isStun = isVisible

	if eAffect < 0 or eAffect >= AFFECT_NUM:
		# Defect: InstanceBaseEffect.cpp:1022 passed 3 args for 4 printf specifiers; fixed format args.
		push_error("CInstanceBase[VID:%d]::SetAffect(eAffect:%d<AFFECT_NUM:%d, isVisible=%s)" % [
				GetVirtualID(), eAffect, AFFECT_NUM, str(isVisible)])
		return

	if isVisible:
		if int(m_adwCRCAffectEffect.get(eAffect, 0)) == 0:
			m_adwCRCAffectEffect[eAffect] = __AttachEffect(EFFECT_AFFECT + eAffect)
	else:
		var curEID: int = int(m_adwCRCAffectEffect.get(eAffect, 0))
		if curEID != 0:
			__DetachEffect(curEID)
			m_adwCRCAffectEffect[eAffect] = 0


# InstanceBaseEffect.cpp:1046 CInstanceBase::IsPossibleEmoticon
func IsPossibleEmoticon() -> bool:
	var now: int = CTimer.ELTimer_GetMSec()
	if m_dwEmoticonTime != 0 and ((now - m_dwEmoticonTime) & 0xFFFFFFFF) < 1000:
		return false
	return true


func SetFishEmoticon() -> void:
	SetEmoticon(EMOTICON_FISH)


# InstanceBaseEffect.cpp:1066 CInstanceBase::SetEmoticon
func SetEmoticon(eEmoticon: int) -> void:
	if eEmoticon < 0 or eEmoticon >= EMOTICON_NUM:
		# Defect: InstanceBaseEffect.cpp:1071 passed 2 args for 4 printf specifiers; fixed format args.
		push_error("CInstanceBase[VID:%d]::SetEmoticon(eEmoticon:%d<EMOTICON_NUM:%d)" % [
				GetVirtualID(), eEmoticon, EMOTICON_NUM])
		return
	if IsNPC():
		return
	if IsPossibleEmoticon():
		m_dwLastEmoticon = eEmoticon
		AttachEffectByID(0, "", int(ms_adwCRCAffectEffect.get(EFFECT_EMOTICON + eEmoticon, EFFECT_EMOTICON + eEmoticon)))
		m_dwEmoticonTime = CTimer.ELTimer_GetMSec()
		if m_dwEmoticonTime == 0:
			m_dwEmoticonTime = 1


func AddDamageEffect(damage: int, flag: int, bSelf: bool, bTarget: bool) -> void:
	m_DamageQueue.append({"damage": damage, "flag": flag, "bSelf": bSelf, "bTarget": bTarget})
	m_iLastDamage = damage
	m_iTotalDamageReceived += maxi(0, damage)


func ProcessDamage() -> void:
	if m_DamageQueue.is_empty():
		return
	var sDamage: Dictionary = m_DamageQueue.pop_front()
	if bool(sDamage.get("bSelf", false)):
		m_bDamageEffectType = not m_bDamageEffectType


# ==============================================================================
# TCP Command Queue & Frame Loop (InstanceBase.cpp)
# ==============================================================================

# InstanceBase.cpp:1716 CInstanceBase::PushTCPStateExpanded
func PushTCPStateExpanded(dwCmdTime: int, c_rkPPosDst: Vector3, fDstRot: float, eFunc: int, uArg: int, uTargetVID: int) -> void:
	m_kQue_kCmdNew.append({
		"m_kPPosDst": c_rkPPosDst,
		"m_dwChkTime": dwCmdTime + 100,
		"m_dwCmdTime": dwCmdTime,
		"m_fDstRot": fDstRot,
		"m_eFunc": eFunc,
		"m_uArg": uArg,
		"m_uTargetVID": uTargetVID,
	})


# InstanceBase.cpp:1730 CInstanceBase::PushTCPState
func PushTCPState(dwCmdTime: int, c_rkPPosDst: Vector3, fDstRot: float, eFunc: int, uArg: int) -> void:
	if __IsMainInstance():
		push_error("CInstanceBase::PushTCPState You can't send move packets to yourself!")
		return
	var nNetworkGap: int = CTimer.ELTimer_GetServerFrameMSec() - dwCmdTime
	m_nAverageNetworkGap = int((m_nAverageNetworkGap * 70 + nNetworkGap * 30) / 100)
	m_kQue_kCmdNew.append({
		"m_kPPosDst": c_rkPPosDst,
		"m_dwChkTime": dwCmdTime + m_nAverageNetworkGap,
		"m_dwCmdTime": dwCmdTime,
		"m_fDstRot": fDstRot,
		"m_eFunc": eFunc,
		"m_uArg": uArg,
		"m_uTargetVID": 0,
	})


func __CanProcessNetworkStatePacket() -> bool:
	if m_isDead or m_isKnockDown:
		return false
	if m_isUsingSkill and not m_canCancelSkill:
		return false
	return true


func __IsEnableTCPProcess(eCurFunc: int) -> bool:
	if m_isActingEmotion:
		return false
	if not m_bEnableTCPState and eCurFunc != FUNC_EMOTION:
		return false
	return true


# InstanceBase.cpp:1810 CInstanceBase::StateProcess
func StateProcess() -> void:
	while not m_kQue_kCmdNew.is_empty():
		var front: Dictionary = m_kQue_kCmdNew[0]
		var dwDstChkTime: int = int(front["m_dwChkTime"])
		var dwCurChkTime: int = CTimer.ELTimer_GetServerFrameMSec()
		if dwCurChkTime < dwDstChkTime:
			return
		var kCmdTop: Dictionary = m_kQue_kCmdNew.pop_front()
		if not __CanProcessNetworkStatePacket():
			return
		var eFunc: int = int(kCmdTop["m_eFunc"])
		if not __IsEnableTCPProcess(eFunc):
			return
		var kPPosDst: Vector3 = kCmdTop["m_kPPosDst"] as Vector3
		var fRotDst: float = float(kCmdTop["m_fDstRot"])
		var uArg: int = int(kCmdTop["m_uArg"])
		var fDirLen: float = NEW_GetDistanceFromDestPixelPosition(kPPosDst)
		match eFunc:
			FUNC_WAIT:
				if fDirLen > 1.0:
					NEW_SetSrcPixelPosition(m_kPPosCur)
					NEW_SetDstPixelPosition(kPPosDst)
					m_fDstRot = fRotDst
					m_isGoing = true
					m_kMovAfterFunc["eFunc"] = FUNC_WAIT
					if not IsWalking():
						StartWalking()
				else:
					m_isGoing = false
					if not IsWaiting():
						EndWalking()
					SCRIPT_SetPixelPosition(kPPosDst.x, kPPosDst.y)
					SetAdvancingRotation(fRotDst)
					SetRotation(fRotDst)
			FUNC_MOVE:
				NEW_SetSrcPixelPosition(m_kPPosCur)
				NEW_SetDstPixelPosition(kPPosDst)
				m_fDstRot = fRotDst
				m_isGoing = true
				m_kMovAfterFunc["eFunc"] = FUNC_MOVE
				if not IsWalking():
					StartWalking()
			FUNC_ATTACK:
				if fDirLen >= 50.0:
					NEW_SetSrcPixelPosition(m_kPPosCur)
					NEW_SetDstPixelPosition(kPPosDst)
					m_fDstRot = fRotDst
					m_isGoing = true
					m_kMovAfterFunc["eFunc"] = FUNC_ATTACK
					if not IsWalking():
						StartWalking()
				else:
					m_isGoing = false
					if IsWalking():
						EndWalking()
					SCRIPT_SetPixelPosition(kPPosDst.x, kPPosDst.y)
					BlendRotation(fRotDst)
					RunNormalAttack(fRotDst)
			FUNC_COMBO:
				if fDirLen >= 50.0:
					NEW_SetSrcPixelPosition(m_kPPosCur)
					NEW_SetDstPixelPosition(kPPosDst)
					m_fDstRot = fRotDst
					m_isGoing = true
					m_kMovAfterFunc["eFunc"] = FUNC_COMBO
					m_kMovAfterFunc["uArg"] = uArg
					if not IsWalking():
						StartWalking()
				else:
					m_isGoing = false
					if IsWalking():
						EndWalking()
					SCRIPT_SetPixelPosition(kPPosDst.x, kPPosDst.y)
					RunComboAttack(fRotDst, uArg)
			_:
				if (eFunc & FUNC_SKILL) != 0:
					m_isGoing = false
					if IsWalking():
						EndWalking()
					SCRIPT_SetPixelPosition(kPPosDst.x, kPPosDst.y)
					SetAdvancingRotation(fRotDst)
					SetRotation(fRotDst)
					NEW_UseSkill(0, eFunc & 0x7F, uArg & 0x0F, (uArg >> 4) != 0)


# InstanceBase.cpp:2261 CInstanceBase::Update
func Update() -> void:
	ms_dwUpdateCounter += 1
	var dt: float = maxf(0.0, CTimer.Instance().GetElapsedSecond())
	if dt <= 0.0:
		dt = 0.016
	m_fSecondElapsed = dt
	m_fLocalTime += dt
	if m_isAttacking:
		m_fAttackElapsedTime = GetAttackingElapsedTime()
		AttackProcess()
		ComboProcess()
		CurrentMotionProcess()
	StateProcess()

	# Apply motion Accumulation movement (ActorInstance.cpp:461-495)
	if m_isGoing and m_isWalking:
		m_v3Movement = Vector3.ZERO
		__AccumulationMovement(m_fAdvancingRotation)
		var delta: Vector3 = m_kPPosDst - m_kPPosCur
		var flatDist: float = sqrt(delta.x * delta.x + delta.y * delta.y)
		var stepDist: float = sqrt(m_v3Movement.x * m_v3Movement.x + m_v3Movement.y * m_v3Movement.y)
		if stepDist > 0.0:
			if flatDist <= stepDist:
				m_v3Movement = delta
				var dst_z: float = __GetBackgroundHeight(m_kPPosDst.x, m_kPPosDst.y)
				NEW_SetPixelPosition(Vector3(m_kPPosDst.x, m_kPPosDst.y, dst_z))
				m_isGoing = false
				EndWalking()
				if __IsMainInstance():
					CPythonPlayerEventHandler.Instance().OnStop(m_kPPosCur, GetRotation())
			else:
				var next_p: Vector3 = m_kPPosCur + m_v3Movement
				var next_z: float = __GetBackgroundHeight(next_p.x, next_p.y)
				NEW_SetPixelPosition(Vector3(next_p.x, next_p.y, next_z))
				if __IsMainInstance():
					CPythonPlayerEventHandler.Instance().OnMoving(m_kPPosCur, m_fAdvancingRotation)
		if __IsMainInstance():
			CPythonPlayer.Instance().m_v3MainPosition = m_kPPosCur
		if m_iRotatingDirection != DEGREE_DIRECTION_SAME:
			var fRot: float = m_fRotation
			if m_iRotatingDirection == DEGREE_DIRECTION_LEFT:
				fRot = ClampDegree(fRot + m_fRotSpd * dt)
			elif m_iRotatingDirection == DEGREE_DIRECTION_RIGHT:
				fRot = ClampDegree(fRot - m_fRotSpd * dt)
			if m_iRotatingDirection != GetRotatingDirection(fRot, m_fAdvancingRotation):
				m_iRotatingDirection = DEGREE_DIRECTION_SAME
				fRot = m_fAdvancingRotation
			SetRotation(fRot)

	ProcessDamage()
	if m_pkActorNode != null and is_instance_valid(m_pkActorNode):
		var col_world: Node = CPythonCharacterManager.Instance().GetCollisionWorld()
		m_pkActorNode.call("tick_actor", dt, col_world)

# InstanceBase.cpp:2508 CInstanceBase::Transform
func Transform() -> void:
	_SyncActorPosition()


# InstanceBase.cpp:2530 CInstanceBase::Deform
func Deform() -> void:
	if not __CanRender():
		return
	ms_dwDeformCounter += 1
	m_kHorse.Deform()


# InstanceBase.cpp:2543 CInstanceBase::RenderTrace
func RenderTrace() -> void:
	if not __CanRender():
		return


# InstanceBase.cpp:2553 CInstanceBase::Render
func Render() -> void:
	if not __CanRender():
		return
	ms_dwRenderCounter += 1
	m_kHorse.Render()


# InstanceBase.cpp:2601 CInstanceBase::RenderToShadowMap
func RenderToShadowMap() -> void:
	if IsDoor() or IsBuilding() or not __CanRender():
		return
	if not __IsExistMainInstance():
		return
	var pkInstMain: CInstanceBase = __GetMainInstancePtr()
	if NEW_GetDistanceFromDestInstance(pkInstMain) >= 2500.0:
		return


# InstanceBase.cpp:2624 CInstanceBase::RenderCollision
func RenderCollision() -> void:
	pass


# InstanceBaseEffect.cpp:382 CInstanceBase::UpdateDeleting
func UpdateDeleting() -> bool:
	Update()
	Transform()
	var dt: float = CTimer.Instance().GetElapsedSecond()
	if dt <= 0.0:
		dt = 0.05
	m_fAlpha -= dt * 1.5
	if m_fAlpha < 0.0:
		m_fAlpha = 0.0
		return false
	return true


# InstanceBaseEffect.cpp:400 CInstanceBase::DeleteBlendOut
func DeleteBlendOut() -> void:
	m_iRenderMode = RENDER_MODE_BLEND
	m_fAlpha = 1.0
	DetachTextTail()
