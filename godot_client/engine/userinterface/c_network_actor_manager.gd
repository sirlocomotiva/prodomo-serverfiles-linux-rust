## Port of CNetworkActorManager (client/source/UserInterface/NetworkActorManager.h,
## NetworkActorManager.cpp) with SNetworkActorData, SNetworkMoveActorData, and
## SNetworkUpdateActorData.
##
## Tracks remote/main actor network state, performs distance visibility culling against
## CHAR_STAGE_VIEW_BOUND, and instantiates / updates / moves / syncs / removes actors
## inside CPythonCharacterManager.Instance().
class_name CNetworkActorManager
extends RefCounted


# ==============================================================================
# NetworkActorManager.h:5 SNetworkActorData
# ==============================================================================
class SNetworkActorData:
	extends RefCounted

	var m_stName: String = ""
	var m_kAffectFlags: CInstanceBase.CAffectFlagContainer = CInstanceBase.CAffectFlagContainer.new()
	var m_bType: int = 0
	var m_dwVID: int = 0
	var m_dwStateFlags: int = 0
	var m_dwEmpireID: int = 0
	var m_dwRace: int = 0
	var m_dwMovSpd: int = 100
	var m_dwAtkSpd: int = 100
	var m_fRot: float = 0.0
	var m_lCurX: int = 0
	var m_lCurY: int = 0
	var m_lSrcX: int = 0
	var m_lSrcY: int = 0
	var m_lDstX: int = 0
	var m_lDstY: int = 0

	var m_dwServerSrcTime: int = 0
	var m_dwClientSrcTime: int = 0
	var m_dwDuration: int = 0

	var m_dwArmor: int = 0
	var m_dwWeapon: int = 0
	var m_dwHair: int = 0
	# ENABLE_SASH_SYSTEM
	var m_dwSash: int = 0
	# ENABLE_AURA_SYSTEM
	var m_dwAura: int = 0
	# ENABLE_REFINE_ELEMENT
	var m_bRefineElementType: int = 0

	var m_dwOwnerVID: int = 0
	var m_sAlignment: int = 0
	var m_byPKMode: int = 0
	var m_dwMountVnum: int = 0
	var m_dwGuildID: int = 0
	# ENABLE_SHOW_LIDER_AND_GENERAL_GUILD
	var m_dwNewIsGuildName: int = 0
	var m_dwLevel: int = 0
	# ENABLE_CONQUEROR_LEVEL
	var m_dwConquerorLevel: int = 0
	# ENABLE_PREMIUM_PLAYERS
	var m_byPremium: int = 0
	var m_iPremiumTime: int = 0
	# ENABLE_MULTI_LANGUAGE_SYSTEM
	var m_bLanguage: int = 0

	# NetworkActorManager.cpp:7 SNetworkActorData::UpdatePosition
	func UpdatePosition() -> void:
		var dwClientCurTime: int = CTimer.ELTimer_GetMSec()
		var dwElapsedTime: int = (dwClientCurTime - m_dwClientSrcTime) & 0xFFFFFFFF
		if m_dwDuration > 0 and dwElapsedTime < m_dwDuration:
			var fRate: float = float(dwElapsedTime) / float(m_dwDuration)
			m_lCurX = int(float(m_lDstX - m_lSrcX) * fRate) + m_lSrcX
			m_lCurY = int(float(m_lDstY - m_lSrcY) * fRate) + m_lSrcY
		else:
			m_lCurX = m_lDstX
			m_lCurY = m_lDstY

	# NetworkActorManager.cpp:25 SNetworkActorData::SetDstPosition
	func SetDstPosition(dwServerTime: int, lDstX: int, lDstY: int, dwDuration: int) -> void:
		m_lSrcX = m_lCurX
		m_lSrcY = m_lCurY
		m_lDstX = lDstX
		m_lDstY = lDstY
		m_dwDuration = dwDuration
		m_dwServerSrcTime = dwServerTime
		m_dwClientSrcTime = CTimer.ELTimer_GetMSec()

	# NetworkActorManager.cpp:37 SNetworkActorData::SetPosition
	func SetPosition(lPosX: int, lPosY: int) -> void:
		m_lDstX = lPosX
		m_lSrcX = lPosX
		m_lCurX = lPosX
		m_lDstY = lPosY
		m_lSrcY = lPosY
		m_lCurY = lPosY

	# NetworkActorManager.cpp:54 SNetworkActorData::__copy__
	func CopyFrom(src: SNetworkActorData) -> void:
		if src == null:
			return
		m_bType = src.m_bType
		m_dwVID = src.m_dwVID
		m_dwStateFlags = src.m_dwStateFlags
		m_dwEmpireID = src.m_dwEmpireID
		m_dwRace = src.m_dwRace
		m_dwMovSpd = src.m_dwMovSpd
		m_dwAtkSpd = src.m_dwAtkSpd
		m_fRot = src.m_fRot
		m_lCurX = src.m_lCurX
		m_lCurY = src.m_lCurY
		m_lSrcX = src.m_lSrcX
		m_lSrcY = src.m_lSrcY
		m_lDstX = src.m_lDstX
		m_lDstY = src.m_lDstY
		m_kAffectFlags.CopyInstance(src.m_kAffectFlags)
		m_dwServerSrcTime = src.m_dwServerSrcTime
		m_dwClientSrcTime = src.m_dwClientSrcTime
		m_dwDuration = src.m_dwDuration
		m_dwArmor = src.m_dwArmor
		m_dwWeapon = src.m_dwWeapon
		m_dwHair = src.m_dwHair
		m_bRefineElementType = src.m_bRefineElementType
		m_dwSash = src.m_dwSash
		m_dwAura = src.m_dwAura
		m_dwOwnerVID = src.m_dwOwnerVID
		m_sAlignment = src.m_sAlignment
		m_byPKMode = src.m_byPKMode
		m_bLanguage = src.m_bLanguage
		m_dwMountVnum = src.m_dwMountVnum
		m_dwGuildID = src.m_dwGuildID
		m_dwNewIsGuildName = src.m_dwNewIsGuildName
		m_dwLevel = src.m_dwLevel
		m_dwConquerorLevel = src.m_dwConquerorLevel
		m_byPremium = src.m_byPremium
		m_iPremiumTime = src.m_iPremiumTime
		m_stName = src.m_stName

	func Duplicate() -> SNetworkActorData:
		var copy := SNetworkActorData.new()
		copy.CopyFrom(self)
		return copy


# ==============================================================================
# NetworkActorManager.h:81 SNetworkMoveActorData
# ==============================================================================
class SNetworkMoveActorData:
	extends RefCounted

	var m_dwVID: int = 0
	var m_dwTime: int = 0
	var m_lPosX: int = 0
	var m_lPosY: int = 0
	var m_fRot: float = 0.0
	var m_dwFunc: int = 0
	var m_dwArg: int = 0
	var m_dwDuration: int = 0


# ==============================================================================
# NetworkActorManager.h:106 SNetworkUpdateActorData
# ==============================================================================
class SNetworkUpdateActorData:
	extends RefCounted

	var m_dwVID: int = 0
	var m_dwGuildID: int = 0
	var m_dwArmor: int = 0
	var m_dwWeapon: int = 0
	var m_dwSash: int = 0
	var m_dwAura: int = 0
	var m_bRefineElementType: int = 0
	var m_dwHair: int = 0
	var m_dwMovSpd: int = 100
	var m_dwAtkSpd: int = 100
	var m_sAlignment: int = 0
	var m_dwLevel: int = 0
	var m_dwConquerorLevel: int = 0
	var m_byPKMode: int = 0
	var m_dwMountVnum: int = 0
	var m_dwNewIsGuildName: int = 0
	var m_byPremium: int = 0
	var m_iPremiumTime: int = 0
	var m_bLanguage: int = 0
	var m_dwStateFlags: int = 0
	var m_kAffectFlags: CInstanceBase.CAffectFlagContainer = CInstanceBase.CAffectFlagContainer.new()


# ==============================================================================
# CNetworkActorManager state & singleton helper
# ==============================================================================
static var ms_singleton: CNetworkActorManager = null

var m_dwMainVID: int = 0
var m_lMainPosX: int = 0
var m_lMainPosY: int = 0
var m_kNetActorDict: Dictionary = {}  # int(vid) -> SNetworkActorData


static func Instance() -> CNetworkActorManager:
	if ms_singleton == null:
		ms_singleton = CNetworkActorManager.new()
	return ms_singleton


# NetworkActorManager.cpp:173 CNetworkActorManager::CNetworkActorManager
func _init() -> void:
	m_dwMainVID = 0
	m_lMainPosX = 0
	m_lMainPosY = 0


# NetworkActorManager.cpp:182 CNetworkActorManager::Destroy
func Destroy() -> void:
	m_kNetActorDict.clear()
	m_dwMainVID = 0
	m_lMainPosX = 0
	m_lMainPosY = 0


# NetworkActorManager.cpp:191 CNetworkActorManager::SetMainActorVID
func SetMainActorVID(dwVID: int) -> void:
	m_dwMainVID = dwVID & 0xFFFFFFFF
	m_lMainPosX = 0
	m_lMainPosY = 0
	m_kNetActorDict.clear()


func GetMainActorVID() -> int:
	return m_dwMainVID


# NetworkActorManager.cpp:354 CNetworkActorManager::__IsMainActorVID
func IsMainActorVID(dwVID: int) -> bool:
	return (dwVID & 0xFFFFFFFF) == m_dwMainVID


func __IsMainActorVID(dwVID: int) -> bool:
	return IsMainActorVID(dwVID)


# NetworkActorManager.cpp:200 CNetworkActorManager::Update
func Update() -> void:
	__OLD_Update()


# NetworkActorManager.cpp:205 CNetworkActorManager::__OLD_Update
func __OLD_Update() -> void:
	__UpdateMainActor()
	var rkChrMgr: CPythonCharacterManager = __GetCharacterManager()
	for vid_v: Variant in m_kNetActorDict.keys():
		var rkNetActorData: SNetworkActorData = m_kNetActorDict[vid_v] as SNetworkActorData
		if rkNetActorData == null:
			continue
		rkNetActorData.UpdatePosition()
		var pkInstFind: CInstanceBase = rkChrMgr.GetInstancePtr(rkNetActorData.m_dwVID)
		if pkInstFind == null:
			if __IsVisibleActor(rkNetActorData):
				__AppendCharacterManagerActor(rkNetActorData)


static func _U32Bytes(v: int) -> PackedByteArray:
	var b := PackedByteArray()
	b.resize(4)
	b.encode_u32(0, v & 0xFFFFFFFF)
	return b


# Coercion helpers so CPythonNetworkStreamPhaseGameActor dictionaries interoperate cleanly
# with SNetwork*ActorData instances.
static func _CoerceActorData(data: Variant) -> SNetworkActorData:
	if data is SNetworkActorData:
		return data as SNetworkActorData
	if not (data is Dictionary):
		return null
	var d: Dictionary = data
	var out := SNetworkActorData.new()
	out.m_stName = String(d.get("m_stName", ""))
	out.m_bType = int(d.get("m_bType", 0))
	out.m_dwVID = int(d.get("m_dwVID", 0))
	out.m_dwStateFlags = int(d.get("m_dwStateFlags", 0))
	out.m_dwEmpireID = int(d.get("m_dwEmpireID", 0))
	out.m_dwRace = int(d.get("m_dwRace", 0))
	out.m_dwMovSpd = int(d.get("m_dwMovSpd", 100))
	out.m_dwAtkSpd = int(d.get("m_dwAtkSpd", 100))
	out.m_fRot = float(d.get("m_fRot", 0.0))
	out.SetPosition(int(d.get("m_lCurX", 0)), int(d.get("m_lCurY", 0)))
	out.m_dwArmor = int(d.get("m_dwArmor", 0))
	out.m_dwWeapon = int(d.get("m_dwWeapon", 0))
	out.m_dwHair = int(d.get("m_dwHair", 0))
	out.m_dwSash = int(d.get("m_dwSash", 0))
	out.m_dwAura = int(d.get("m_dwAura", 0))
	out.m_bRefineElementType = int(d.get("m_bRefineElementType", 0))
	out.m_dwOwnerVID = int(d.get("m_dwOwnerVID", 0))
	out.m_sAlignment = int(d.get("m_sAlignment", 0))
	out.m_byPKMode = int(d.get("m_byPKMode", 0))
	out.m_dwMountVnum = int(d.get("m_dwMountVnum", 0))
	out.m_dwGuildID = int(d.get("m_dwGuildID", 0))
	out.m_dwNewIsGuildName = int(d.get("m_dwNewIsGuildName", 0))
	out.m_dwLevel = int(d.get("m_dwLevel", 0))
	out.m_dwConquerorLevel = int(d.get("m_dwConquerorLevel", 0))
	out.m_byPremium = int(d.get("m_byPremium", 0))
	out.m_iPremiumTime = int(d.get("m_iPremiumTime", 0))
	out.m_bLanguage = int(d.get("m_bLanguage", 0))
	var af: Variant = d.get("m_kAffectFlags", null)
	if af is CInstanceBase.CAffectFlagContainer:
		out.m_kAffectFlags.CopyInstance(af)
	elif af is Array and (af as Array).size() >= 2:
		out.m_kAffectFlags.CopyData(0, 4, _U32Bytes(int(af[0])))
		out.m_kAffectFlags.CopyData(32, 4, _U32Bytes(int(af[1])))
	return out


static func _CoerceUpdateActorData(data: Variant) -> SNetworkUpdateActorData:
	if data is SNetworkUpdateActorData:
		return data as SNetworkUpdateActorData
	if not (data is Dictionary):
		return null
	var d: Dictionary = data
	var out := SNetworkUpdateActorData.new()
	out.m_dwVID = int(d.get("m_dwVID", 0))
	out.m_dwGuildID = int(d.get("m_dwGuildID", 0))
	out.m_dwArmor = int(d.get("m_dwArmor", 0))
	out.m_dwWeapon = int(d.get("m_dwWeapon", 0))
	out.m_dwSash = int(d.get("m_dwSash", 0))
	out.m_dwAura = int(d.get("m_dwAura", 0))
	out.m_bRefineElementType = int(d.get("m_bRefineElementType", 0))
	out.m_dwHair = int(d.get("m_dwHair", 0))
	out.m_dwMovSpd = int(d.get("m_dwMovSpd", 100))
	out.m_dwAtkSpd = int(d.get("m_dwAtkSpd", 100))
	out.m_sAlignment = int(d.get("m_sAlignment", 0))
	out.m_dwLevel = int(d.get("m_dwLevel", 0))
	out.m_dwConquerorLevel = int(d.get("m_dwConquerorLevel", 0))
	out.m_byPKMode = int(d.get("m_byPKMode", 0))
	out.m_dwMountVnum = int(d.get("m_dwMountVnum", 0))
	out.m_dwNewIsGuildName = int(d.get("m_dwNewIsGuildName", 0))
	out.m_byPremium = int(d.get("m_byPremium", 0))
	out.m_iPremiumTime = int(d.get("m_iPremiumTime", 0))
	out.m_bLanguage = int(d.get("m_bLanguage", 0))
	out.m_dwStateFlags = int(d.get("m_dwStateFlags", 0))
	var af: Variant = d.get("m_kAffectFlags", null)
	if af is CInstanceBase.CAffectFlagContainer:
		out.m_kAffectFlags.CopyInstance(af)
	elif af is Array and (af as Array).size() >= 2:
		out.m_kAffectFlags.CopyData(0, 4, _U32Bytes(int(af[0])))
		out.m_kAffectFlags.CopyData(32, 4, _U32Bytes(int(af[1])))
	return out


static func _CoerceMoveActorData(data: Variant) -> SNetworkMoveActorData:
	if data is SNetworkMoveActorData:
		return data as SNetworkMoveActorData
	if not (data is Dictionary):
		return null
	var d: Dictionary = data
	var out := SNetworkMoveActorData.new()
	out.m_dwVID = int(d.get("m_dwVID", 0))
	out.m_dwTime = int(d.get("m_dwTime", 0))
	out.m_lPosX = int(d.get("m_lPosX", 0))
	out.m_lPosY = int(d.get("m_lPosY", 0))
	out.m_fRot = float(d.get("m_fRot", 0.0))
	out.m_dwFunc = int(d.get("m_dwFunc", 0))
	out.m_dwArg = int(d.get("m_dwArg", 0))
	out.m_dwDuration = int(d.get("m_dwDuration", 0))
	return out


# NetworkActorManager.cpp:475 CNetworkActorManager::AppendActor
func AppendActor(raw_data: Variant) -> void:
	var c_rkNetActorData := _CoerceActorData(raw_data)
	if c_rkNetActorData == null:
		return
	if __IsMainActorVID(c_rkNetActorData.m_dwVID):
		var bChangeMountStatus: bool = false
		var pMainInstance: CInstanceBase = __GetCharacterManager().GetInstancePtr(c_rkNetActorData.m_dwVID)
		if pMainInstance != null:
			var bIsMountingHorse: bool = pMainInstance.IsMountingHorse()
			bChangeMountStatus = (bIsMountingHorse and c_rkNetActorData.m_dwMountVnum == 0) or (not bIsMountingHorse and c_rkNetActorData.m_dwMountVnum != 0)
		if not bChangeMountStatus:
			__RemoveDynamicActors()
			__RemoveAllGroundItems()

	var stored: SNetworkActorData = c_rkNetActorData.Duplicate()
	m_kNetActorDict[stored.m_dwVID] = stored
	if __IsVisibleActor(stored):
		if __AppendCharacterManagerActor(stored) == null:
			m_kNetActorDict.erase(stored.m_dwVID)


## Alias matching packet actor append naming.
func AppendCharacter(raw_data: Variant) -> void:
	AppendActor(raw_data)


## Deferred append: stores actor data and instantiates on the next Update() when visible.
func AppendPerformanceCharacter(raw_data: Variant) -> void:
	var c_rkNetActorData := _CoerceActorData(raw_data)
	if c_rkNetActorData == null:
		return
	var stored: SNetworkActorData = c_rkNetActorData.Duplicate()
	m_kNetActorDict[stored.m_dwVID] = stored

# NetworkActorManager.cpp:509 CNetworkActorManager::RemoveActor
func RemoveActor(dwVID: int) -> void:
	var vid: int = dwVID & 0xFFFFFFFF
	if not m_kNetActorDict.has(vid):
		return
	var rkNetActorData: SNetworkActorData = m_kNetActorDict[vid] as SNetworkActorData
	__RemoveCharacterManagerActor(rkNetActorData)
	m_kNetActorDict.erase(vid)


# NetworkActorManager.cpp:526 CNetworkActorManager::UpdateActor
func UpdateActor(raw_data: Variant) -> void:
	var c_rkNetUpdateActorData := _CoerceUpdateActorData(raw_data)
	if c_rkNetUpdateActorData == null:
		return
	var vid: int = c_rkNetUpdateActorData.m_dwVID & 0xFFFFFFFF
	if not m_kNetActorDict.has(vid):
		return
	var rkNetActorData: SNetworkActorData = m_kNetActorDict[vid] as SNetworkActorData
	var pkInstFind: CInstanceBase = __FindActor(rkNetActorData)
	if pkInstFind != null:
		pkInstFind.ChangeArmor(c_rkNetUpdateActorData.m_dwArmor)
		# ENABLE_REFINE_ELEMENT
		pkInstFind.SetRefineElementType(c_rkNetUpdateActorData.m_bRefineElementType)
		pkInstFind.ChangeWeapon(c_rkNetUpdateActorData.m_dwWeapon)
		pkInstFind.ChangeHair(c_rkNetUpdateActorData.m_dwHair)
		# ENABLE_SASH_SYSTEM
		pkInstFind.ChangeSash(c_rkNetUpdateActorData.m_dwSash)
		# ENABLE_AURA_SYSTEM
		pkInstFind.ChangeAura(c_rkNetUpdateActorData.m_dwAura)
		# ENABLE_SHOW_LIDER_AND_GENERAL_GUILD
		pkInstFind.ChangeGuild(c_rkNetUpdateActorData.m_dwGuildID, c_rkNetUpdateActorData.m_dwNewIsGuildName)
		pkInstFind.SetAffectFlagContainer(c_rkNetUpdateActorData.m_kAffectFlags)
		pkInstFind.SetMoveSpeed(c_rkNetUpdateActorData.m_dwMovSpd)
		pkInstFind.SetAttackSpeed(c_rkNetUpdateActorData.m_dwAtkSpd)
		pkInstFind.SetAlignment(c_rkNetUpdateActorData.m_sAlignment)
		# ENABLE_PREMIUM_PLAYERS
		pkInstFind.SetPremiumPlayer(c_rkNetUpdateActorData.m_byPremium)
		pkInstFind.SetPremiumPlayerTime(c_rkNetUpdateActorData.m_iPremiumTime)
		# FIX_UPDATE_LEVEL
		pkInstFind.SetLevel(c_rkNetUpdateActorData.m_dwLevel)
		# ENABLE_CONQUEROR_LEVEL
		if pkInstFind.IsPC():
			pkInstFind.SetConquerorLevelText(c_rkNetUpdateActorData.m_dwConquerorLevel)
		pkInstFind.SetLevelText(c_rkNetUpdateActorData.m_dwLevel)
		pkInstFind.SetPKMode(c_rkNetUpdateActorData.m_byPKMode)
		# ENABLE_MULTI_LANGUAGE_SYSTEM
		pkInstFind.SetLanguage(c_rkNetUpdateActorData.m_bLanguage)
		pkInstFind.SetStateFlags(c_rkNetUpdateActorData.m_dwStateFlags)

	rkNetActorData.m_kAffectFlags.CopyInstance(c_rkNetUpdateActorData.m_kAffectFlags)
	rkNetActorData.m_dwGuildID = c_rkNetUpdateActorData.m_dwGuildID
	rkNetActorData.m_dwNewIsGuildName = c_rkNetUpdateActorData.m_dwNewIsGuildName
	rkNetActorData.m_dwLevel = c_rkNetUpdateActorData.m_dwLevel
	rkNetActorData.m_dwConquerorLevel = c_rkNetUpdateActorData.m_dwConquerorLevel
	rkNetActorData.m_dwMovSpd = c_rkNetUpdateActorData.m_dwMovSpd
	rkNetActorData.m_dwAtkSpd = c_rkNetUpdateActorData.m_dwAtkSpd
	rkNetActorData.m_dwArmor = c_rkNetUpdateActorData.m_dwArmor
	rkNetActorData.m_dwWeapon = c_rkNetUpdateActorData.m_dwWeapon
	rkNetActorData.m_dwHair = c_rkNetUpdateActorData.m_dwHair
	rkNetActorData.m_bRefineElementType = c_rkNetUpdateActorData.m_bRefineElementType
	rkNetActorData.m_dwSash = c_rkNetUpdateActorData.m_dwSash
	rkNetActorData.m_bLanguage = c_rkNetUpdateActorData.m_bLanguage
	rkNetActorData.m_dwAura = c_rkNetUpdateActorData.m_dwAura
	rkNetActorData.m_sAlignment = c_rkNetUpdateActorData.m_sAlignment
	rkNetActorData.m_byPKMode = c_rkNetUpdateActorData.m_byPKMode
	rkNetActorData.m_byPremium = c_rkNetUpdateActorData.m_byPremium
	rkNetActorData.m_iPremiumTime = c_rkNetUpdateActorData.m_iPremiumTime


# NetworkActorManager.cpp:614 CNetworkActorManager::MoveActor
func MoveActor(raw_data: Variant) -> void:
	var c_rkNetMoveActorData := _CoerceMoveActorData(raw_data)
	if c_rkNetMoveActorData == null:
		return
	var vid: int = c_rkNetMoveActorData.m_dwVID & 0xFFFFFFFF
	if not m_kNetActorDict.has(vid):
		return
	var rkNetActorData: SNetworkActorData = m_kNetActorDict[vid] as SNetworkActorData
	var pkInstFind: CInstanceBase = __FindActorAt(rkNetActorData, c_rkNetMoveActorData.m_lPosX, c_rkNetMoveActorData.m_lPosY)
	if pkInstFind != null:
		var kPPosDst := Vector3(float(c_rkNetMoveActorData.m_lPosX), float(c_rkNetMoveActorData.m_lPosY), 0.0)
		pkInstFind.PushTCPState(
			c_rkNetMoveActorData.m_dwTime,
			kPPosDst,
			c_rkNetMoveActorData.m_fRot,
			c_rkNetMoveActorData.m_dwFunc,
			c_rkNetMoveActorData.m_dwArg
		)
	rkNetActorData.SetDstPosition(
		c_rkNetMoveActorData.m_dwTime,
		c_rkNetMoveActorData.m_lPosX,
		c_rkNetMoveActorData.m_lPosY,
		c_rkNetMoveActorData.m_dwDuration
	)
	rkNetActorData.m_fRot = c_rkNetMoveActorData.m_fRot


# NetworkActorManager.cpp:645 CNetworkActorManager::SyncActor
func SyncActor(dwVID: int, lPosX: int, lPosY: int) -> void:
	var vid: int = dwVID & 0xFFFFFFFF
	if not m_kNetActorDict.has(vid):
		return
	var rkNetActorData: SNetworkActorData = m_kNetActorDict[vid] as SNetworkActorData
	var pkInstFind: CInstanceBase = __FindActor(rkNetActorData)
	if pkInstFind != null:
		pkInstFind.NEW_SyncPixelPosition(lPosX, lPosY)
	rkNetActorData.SetPosition(lPosX, lPosY)


# NetworkActorManager.cpp:668 CNetworkActorManager::SetActorOwner
func SetActorOwner(dwOwnerVID: int, dwVictimVID: int) -> void:
	var vid: int = dwVictimVID & 0xFFFFFFFF
	if not m_kNetActorDict.has(vid):
		return
	var rkNetActorData: SNetworkActorData = m_kNetActorDict[vid] as SNetworkActorData
	rkNetActorData.m_dwOwnerVID = dwOwnerVID & 0xFFFFFFFF
	var pkInstFind: CInstanceBase = __FindActor(rkNetActorData)
	if pkInstFind != null:
		pkInstFind.NEW_SetOwner(rkNetActorData.m_dwOwnerVID)


# ==============================================================================
# Protected Helpers (NetworkActorManager.cpp)
# ==============================================================================

func __GetCharacterManager() -> CPythonCharacterManager:
	return CPythonCharacterManager.Instance()


func __FindActorData(dwVID: int) -> SNetworkActorData:
	var vid: int = dwVID & 0xFFFFFFFF
	if m_kNetActorDict.has(vid):
		return m_kNetActorDict[vid] as SNetworkActorData
	return null


# NetworkActorManager.cpp:225 CNetworkActorManager::__FindActor (pos overload)
func __FindActorAt(rkNetActorData: SNetworkActorData, lDstX: int, lDstY: int) -> CInstanceBase:
	var rkChrMgr: CPythonCharacterManager = __GetCharacterManager()
	var pkInstFind: CInstanceBase = rkChrMgr.GetInstancePtr(rkNetActorData.m_dwVID)
	if pkInstFind == null:
		if __IsVisiblePos(lDstX, lDstY):
			return __AppendCharacterManagerActor(rkNetActorData)
		return null
	return pkInstFind


# NetworkActorManager.cpp:239 CNetworkActorManager::__FindActor
func __FindActor(rkNetActorData: SNetworkActorData) -> CInstanceBase:
	var rkChrMgr: CPythonCharacterManager = __GetCharacterManager()
	var pkInstFind: CInstanceBase = rkChrMgr.GetInstancePtr(rkNetActorData.m_dwVID)
	if pkInstFind == null:
		if __IsVisibleActor(rkNetActorData):
			return __AppendCharacterManagerActor(rkNetActorData)
		return null
	return pkInstFind


# NetworkActorManager.cpp:253 CNetworkActorManager::__RemoveAllGroundItems
func __RemoveAllGroundItems() -> void:
	CPythonItem.Instance().DeleteAllItems()


# NetworkActorManager.cpp:259 CNetworkActorManager::__RemoveAllActors
func __RemoveAllActors() -> void:
	m_kNetActorDict.clear()
	__GetCharacterManager().DeleteAllInstances()


# NetworkActorManager.cpp:267 CNetworkActorManager::__RemoveDynamicActors
func __RemoveDynamicActors() -> void:
	var rkChrMgr: CPythonCharacterManager = __GetCharacterManager()
	var dwCharacterVIDList: Array = rkChrMgr.m_kAliveInstMap.keys()
	for vid_v: Variant in dwCharacterVIDList:
		var vid: int = int(vid_v)
		var pkInstEach: CInstanceBase = rkChrMgr.GetInstancePtr(vid)
		if pkInstEach == null:
			continue
		if pkInstEach.IsPC() or pkInstEach.IsNPC() or pkInstEach.IsEnemy() or pkInstEach.IsStone():
			rkChrMgr.DeleteInstance(vid)
			m_kNetActorDict.erase(vid)
	rkChrMgr.DestroyDeadInstanceList()


# NetworkActorManager.cpp:300 CNetworkActorManager::__UpdateMainActor
func __UpdateMainActor() -> void:
	var pkInstMain: CInstanceBase = __GetCharacterManager().GetMainInstancePtr()
	if pkInstMain == null:
		return
	var kPPosMain: Vector3 = pkInstMain.NEW_GetPixelPosition()
	m_lMainPosX = int(kPPosMain.x)
	m_lMainPosY = int(kPPosMain.y)


# NetworkActorManager.cpp:316 CNetworkActorManager::__IsVisibleActor
func __IsVisibleActor(c_rkNetActorData: SNetworkActorData) -> bool:
	if c_rkNetActorData == null:
		return false
	if __IsMainActorVID(c_rkNetActorData.m_dwVID):
		return true
	if c_rkNetActorData.m_kAffectFlags.IsSet(CInstanceBase.AFFECT_SHOW_ALWAYS):
		return true
	if __IsVisiblePos(c_rkNetActorData.m_lCurX, c_rkNetActorData.m_lCurY):
		return true
	if CInstanceBase.IsWall(c_rkNetActorData.m_dwRace):
		return true
	return false


# NetworkActorManager.cpp:336 CNetworkActorManager::__IsVisiblePos
func __IsVisiblePos(lPosX: int, lPosY: int) -> bool:
	var dx: float = float(lPosX - m_lMainPosX)
	var dy: float = float(lPosY - m_lMainPosY)
	var length: int = int(sqrt(dx * dx + dy * dy))
	return length < CPythonCharacterManager.CHAR_STAGE_VIEW_BOUND


# NetworkActorManager.cpp:367 CNetworkActorManager::__RemoveCharacterManagerActor
func __RemoveCharacterManagerActor(rkNetActorData: SNetworkActorData) -> void:
	if rkNetActorData == null:
		return
	var rkChrMgr: CPythonCharacterManager = __GetCharacterManager()
	if __IsMainActorVID(rkNetActorData.m_dwVID):
		rkChrMgr.DeleteInstance(rkNetActorData.m_dwVID)
	else:
		rkChrMgr.DeleteInstanceByFade(rkNetActorData.m_dwVID)


# NetworkActorManager.cpp:381 CNetworkActorManager::__AppendCharacterManagerActor
func __AppendCharacterManagerActor(rkNetActorData: SNetworkActorData) -> CInstanceBase:
	var dwVID: int = rkNetActorData.m_dwVID
	var rkChrMgr: CPythonCharacterManager = __GetCharacterManager()

	var kCreateData := CInstanceBase.SCreateData.new()
	kCreateData.m_bType = rkNetActorData.m_bType
	kCreateData.m_dwLevel = rkNetActorData.m_dwLevel
	kCreateData.m_dwConquerorLevel = rkNetActorData.m_dwConquerorLevel
	kCreateData.m_dwGuildID = rkNetActorData.m_dwGuildID
	kCreateData.m_dwEmpireID = rkNetActorData.m_dwEmpireID
	kCreateData.m_dwVID = rkNetActorData.m_dwVID
	kCreateData.m_dwMountVnum = rkNetActorData.m_dwMountVnum
	kCreateData.m_dwNewIsGuildName = rkNetActorData.m_dwNewIsGuildName
	kCreateData.m_dwRace = rkNetActorData.m_dwRace
	kCreateData.m_fRot = rkNetActorData.m_fRot
	kCreateData.m_lPosX = rkNetActorData.m_lCurX
	kCreateData.m_lPosY = rkNetActorData.m_lCurY
	kCreateData.m_stName = rkNetActorData.m_stName
	kCreateData.m_dwStateFlags = rkNetActorData.m_dwStateFlags
	kCreateData.m_dwMovSpd = rkNetActorData.m_dwMovSpd
	kCreateData.m_dwAtkSpd = rkNetActorData.m_dwAtkSpd
	kCreateData.m_sAlignment = rkNetActorData.m_sAlignment
	kCreateData.m_byPKMode = rkNetActorData.m_byPKMode
	kCreateData.m_kAffectFlags = rkNetActorData.m_kAffectFlags.Duplicate()
	kCreateData.m_dwArmor = rkNetActorData.m_dwArmor
	kCreateData.m_dwWeapon = rkNetActorData.m_dwWeapon
	kCreateData.m_dwHair = rkNetActorData.m_dwHair
	kCreateData.m_bRefineElementType = rkNetActorData.m_bRefineElementType
	kCreateData.m_dwSash = rkNetActorData.m_dwSash
	kCreateData.m_dwAura = rkNetActorData.m_dwAura
	kCreateData.m_byPremium = rkNetActorData.m_byPremium
	kCreateData.m_iPremiumTime = rkNetActorData.m_iPremiumTime
	kCreateData.m_isMain = __IsMainActorVID(dwVID)
	kCreateData.m_bLanguage = rkNetActorData.m_bLanguage

	var pOldInstance: CInstanceBase = rkChrMgr.GetInstancePtr(dwVID)
	if pOldInstance != null:
		var oldPos: Vector3 = pOldInstance.NEW_GetPixelPosition()
		var bIsMountingHorse: bool = pOldInstance.IsMountingHorse()
		if (bIsMountingHorse and kCreateData.m_dwMountVnum == 0) or (not bIsMountingHorse and kCreateData.m_dwMountVnum != 0):
			kCreateData.m_lPosX = int(oldPos.x)
			kCreateData.m_lPosY = int(oldPos.y)
		rkChrMgr.DeleteInstance(dwVID)

	var pNewInstance: CInstanceBase = rkChrMgr.CreateInstance(kCreateData)
	if pNewInstance == null:
		return null

	if kCreateData.m_isMain:
		m_lMainPosX = rkNetActorData.m_lCurX
		m_lMainPosY = rkNetActorData.m_lCurY

	var dwClientCurTime: int = CTimer.ELTimer_GetMSec()
	var dwElapsedTime: int = (dwClientCurTime - rkNetActorData.m_dwClientSrcTime) & 0xFFFFFFFF
	if rkNetActorData.m_dwDuration > 0 and dwElapsedTime < rkNetActorData.m_dwDuration and not kCreateData.m_isMain:
		var kPPosDst := Vector3(float(rkNetActorData.m_lDstX), float(rkNetActorData.m_lDstY), 0.0)
		pNewInstance.PushTCPState(rkNetActorData.m_dwServerSrcTime + dwElapsedTime, kPPosDst, rkNetActorData.m_fRot, CInstanceBase.FUNC_MOVE, 0)

	return pNewInstance
