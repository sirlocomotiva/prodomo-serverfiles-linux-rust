## Port of CPythonCharacterManager (client/source/UserInterface/PythonCharacterManager.h,
## PythonCharacterManager.cpp, PythonCharacterManagerModule.cpp) plus CRaceManager/CRaceData
## registration tables needed by `chrmgr`.
##
## Bridges live CInstanceBase objects onto ActorInstance Node3D children whenever
## SetSceneRoot(parent_3d) is provided.
class_name CPythonCharacterManager
extends RefCounted

## Backward-compatibility alias for code that referenced the pre-3D SInstance stub.
const SInstance = preload("res://engine/userinterface/c_instance_base.gd")

# PythonCharacterManager.cpp:12
const CHAR_STAGE_VIEW_BOUND := 200 * 100

# Packet.h point indices used by ShowPointEffect / RegisterPointEffect
const POINT_LEVEL := 1
const POINT_LEVEL_STEP := 25
const POINT_CONQUEROR_LEVEL := 173
const POINT_CONQUEROR_LEVEL_STEP := 174
const POINT_MAX_NUM := 255


# ==============================================================================
# RaceData container (GameLib/RaceData.h/.cpp) for chrmgr race/motion/shape tables
# ==============================================================================
class SRaceData:
	extends RefCounted

	var m_dwRaceIndex: int = 0
	var m_strLoadedFileName: String = ""
	var m_strBaseModelFileName: String = ""
	var m_strMotionListFileName: String = "motlist.txt"
	var m_kAttachingBoneNameMap: Dictionary = {}   # int(part) -> String
	var m_kShapeMap: Dictionary = {}               # int(shape) -> Dictionary
	var m_kHairMap: Dictionary = {}                # int(hair) -> Dictionary
	var m_kMotionModeMap: Dictionary = {}          # int(mode) -> Dictionary(motion -> Array)
	var m_kNormalAttackMap: Dictionary = {}        # int(mode) -> int(motion)
	var m_kComboAttackMap: Dictionary = {}         # int(combo_key) -> Array[int]

	func _init(raceIndex: int = 0) -> void:
		m_dwRaceIndex = raceIndex & 0xFFFFFFFF

	static func MakeComboKey(motionMode: int, comboType: int) -> int:
		return ((motionMode & 0xFFFF) << 16) | (comboType & 0xFFFF)

	func LoadRaceData(c_szFileName: String) -> bool:
		if c_szFileName.is_empty():
			return false
		m_strLoadedFileName = c_szFileName
		return true

	func RegisterAttachingBoneName(dwPartIndex: int, c_szBoneName: String) -> void:
		m_kAttachingBoneNameMap[dwPartIndex] = c_szBoneName

	func GetAttachingBoneName(dwPartIndex: int) -> String:
		return String(m_kAttachingBoneNameMap.get(dwPartIndex, ""))

	func RegisterMotionMode(wMotionModeIndex: int) -> void:
		var mode: int = wMotionModeIndex & 0xFFFF
		if not m_kMotionModeMap.has(mode):
			m_kMotionModeMap[mode] = {}

	func RegisterMotionData(wMotionMode: int, wMotionIndex: int, c_szFileName: String, byPercentage: int = 0, isCache: bool = false) -> Dictionary:
		var mode: int = wMotionMode & 0xFFFF
		var mot: int = wMotionIndex & 0xFFFF
		if not m_kMotionModeMap.has(mode):
			m_kMotionModeMap[mode] = {}
		var motMap: Dictionary = m_kMotionModeMap[mode]
		if not motMap.has(mot):
			motMap[mot] = []
		var arr: Array = motMap[mot]
		var entry: Dictionary = {
			"file": c_szFileName,
			"weight": mini(100, maxi(0, byPercentage)),
			"cached": isCache,
		}
		arr.append(entry)
		return entry

	func SetMotionRandomWeight(wMotionMode: int, wMotionIndex: int, wSubMotionIndex: int, byPercentage: int) -> bool:
		var mode: int = wMotionMode & 0xFFFF
		var mot: int = wMotionIndex & 0xFFFF
		if not m_kMotionModeMap.has(mode):
			return false
		var motMap: Dictionary = m_kMotionModeMap[mode]
		if not motMap.has(mot):
			return false
		var arr: Array = motMap[mot]
		if wSubMotionIndex < 0 or wSubMotionIndex >= arr.size():
			return false
		var entry: Dictionary = arr[wSubMotionIndex]
		entry["weight"] = mini(100, maxi(0, byPercentage))
		return true

	func RegisterNormalAttack(dwMotionModeIndex: int, dwMotionIndex: int) -> void:
		m_kNormalAttackMap[dwMotionModeIndex] = dwMotionIndex

	func ReserveComboAttack(wMotionModeIndex: int, wComboType: int, dwComboCount: int) -> void:
		var key: int = MakeComboKey(wMotionModeIndex, wComboType)
		var arr: Array[int] = []
		arr.resize(maxi(0, dwComboCount))
		for i: int in range(arr.size()):
			arr[i] = 0
		m_kComboAttackMap[key] = arr

	func RegisterComboAttack(wMotionModeIndex: int, wComboType: int, dwComboIndex: int, dwMotionIndex: int) -> void:
		var key: int = MakeComboKey(wMotionModeIndex, wComboType)
		if not m_kComboAttackMap.has(key):
			ReserveComboAttack(wMotionModeIndex, wComboType, dwComboIndex + 1)
		var arr: Array[int] = m_kComboAttackMap[key]
		if dwComboIndex < 0:
			return
		if dwComboIndex >= arr.size():
			var oldSize: int = arr.size()
			arr.resize(dwComboIndex + 1)
			for i: int in range(oldSize, arr.size()):
				arr[i] = 0
		arr[dwComboIndex] = dwMotionIndex

	func SetShapeModel(eShape: int, c_szModelFileName: String) -> void:
		if not m_kShapeMap.has(eShape):
			m_kShapeMap[eShape] = {"model": "", "skins": [], "specular": 0.0}
		var shape: Dictionary = m_kShapeMap[eShape]
		shape["model"] = c_szModelFileName

	func AppendShapeSkin(eShape: int, ePart: int, c_szSrcFileName: String, c_szDstFileName: String) -> void:
		if not m_kShapeMap.has(eShape):
			m_kShapeMap[eShape] = {"model": "", "skins": [], "specular": 0.0}
		var shape: Dictionary = m_kShapeMap[eShape]
		var skins: Array = shape["skins"]
		skins.append({"part": ePart, "src": c_szSrcFileName, "dst": c_szDstFileName})

	func SetShapeSpecular(eShape: int, fSpecular: float) -> void:
		if not m_kShapeMap.has(eShape):
			m_kShapeMap[eShape] = {"model": "", "skins": [], "specular": 0.0}
		var shape: Dictionary = m_kShapeMap[eShape]
		shape["specular"] = fSpecular

	func SetHair(eHair: int, c_szModelFileName: String = "", skins: Array = []) -> void:
		m_kHairMap[eHair] = {"model": c_szModelFileName, "skins": skins.duplicate()}


# ==============================================================================
# Singleton & Fields
# ==============================================================================
static var ms_singleton: CPythonCharacterManager = null

## PythonCharacterManager.h m_kAliveInstMap: virtual ID -> CInstanceBase.
var m_kAliveInstMap: Dictionary = {}
## PythonCharacterManager.h m_kDeadInstList: Array of fading CInstanceBase.
var m_kDeadInstList: Array = []
## PythonCharacterManager.h m_kEntityMap: virtual ID -> CInstanceBase.SCreateData.
var m_kEntityMap: Dictionary = {}
var m_kVct_pkInstPicked: Array = []

var m_pkInstMain: CInstanceBase = null
var m_pkInstPick: CInstanceBase = null
var m_pkInstBind: CInstanceBase = null
var m_v2PickedInstProjPos: Vector2 = Vector2.ZERO
var m_adwPointEffect: Dictionary = {}          # int(point) -> String(filename)
var m_bSortRendering: bool = false
var m_isOldCacheMode: bool = false
var m_bAllChatMode: bool = false
var m_iShadowQualityLevel: int = 3

# RaceManager / GuildName registries
var m_strPathName: String = ""
var m_kRaceDataMap: Dictionary = {}            # int(race) -> SRaceData
var m_pSelectedRaceData: SRaceData = null
var m_kMap_dwRaceKey_stRaceName: Dictionary = {}   # int(race) -> String
var m_kMap_stRaceName_stSrcName: Dictionary = {}   # String -> String
var m_kGuildNameMap: Dictionary = {}               # int(guild_id) -> String

# 3D Scene Bridge
var m_pkSceneRoot: Node3D = null
var m_pkRaceManager: Variant = null
var m_pkMapOutdoor: Node3D = null
var m_pkCollisionWorld: Node = null
var m_pkEffectManager: Node3D = null

static func Instance() -> CPythonCharacterManager:
	if ms_singleton == null:
		ms_singleton = CPythonCharacterManager.new()
	return ms_singleton


func _init() -> void:
	__Initialize()


# PythonCharacterManager.cpp:964 CPythonCharacterManager::__Initialize
func __Initialize() -> void:
	m_adwPointEffect.clear()
	m_pkInstMain = null
	m_pkInstBind = null
	m_pkInstPick = null
	m_v2PickedInstProjPos = Vector2.ZERO
	m_kVct_pkInstPicked.clear()


# ==============================================================================
# 3D Scene Root Bridge
# ==============================================================================

func SetSceneRoot(parent_3d: Node3D) -> void:
	m_pkSceneRoot = parent_3d
	if m_pkSceneRoot != null and is_instance_valid(m_pkSceneRoot):
		for inst_v: Variant in m_kAliveInstMap.values():
			var inst: CInstanceBase = inst_v as CInstanceBase
			if inst != null:
				inst._SyncActorNodeFull()


func SetWorldBindings(map_outdoor: Node3D, collision_world: Node, effect_manager: Node3D) -> void:
	m_pkMapOutdoor = map_outdoor
	m_pkCollisionWorld = collision_world
	m_pkEffectManager = effect_manager
	for inst_v: Variant in m_kAliveInstMap.values():
		var inst: CInstanceBase = inst_v as CInstanceBase
		if inst != null:
			var node: Node3D = inst.GetActorNode()
			if node != null and is_instance_valid(node):
				if m_pkMapOutdoor != null and node.has_method("set_map_outdoor"):
					node.call("set_map_outdoor", m_pkMapOutdoor)
				if m_pkCollisionWorld != null and node.has_method("set_collision_world"):
					node.call("set_collision_world", m_pkCollisionWorld)
				if m_pkEffectManager != null and node.has_method("set_effect_manager"):
					node.call("set_effect_manager", m_pkEffectManager)


func GetMapOutdoor() -> Node3D:
	if m_pkMapOutdoor != null and not is_instance_valid(m_pkMapOutdoor):
		m_pkMapOutdoor = null
	return m_pkMapOutdoor


func GetCollisionWorld() -> Node:
	if m_pkCollisionWorld != null and not is_instance_valid(m_pkCollisionWorld):
		m_pkCollisionWorld = null
	return m_pkCollisionWorld


func GetEffectManager() -> Node3D:
	if m_pkEffectManager != null and not is_instance_valid(m_pkEffectManager):
		m_pkEffectManager = null
	return m_pkEffectManager


func GetSceneRoot() -> Node3D:
	if m_pkSceneRoot != null and not is_instance_valid(m_pkSceneRoot):
		m_pkSceneRoot = null
	return m_pkSceneRoot

func GetRaceManager() -> Variant:
	if m_pkRaceManager == null and m_pkSceneRoot != null:
		var rm_script: GDScript = load("res://scripts/actors/race_manager.gd") as GDScript
		if rm_script != null:
			m_pkRaceManager = rm_script.new()
	return m_pkRaceManager


# ==============================================================================
# Instance Lifecycle (PythonCharacterManager.cpp)
# ==============================================================================

# PythonCharacterManager.cpp:552 CPythonCharacterManager::CreateInstance
func CreateInstance(c_rkCreateData: CInstanceBase.SCreateData) -> CInstanceBase:
	if c_rkCreateData == null:
		return null
	var pCharacterInstance: CInstanceBase = RegisterInstance(c_rkCreateData.m_dwVID)
	if pCharacterInstance == null:
		return null
	if not pCharacterInstance.Create(c_rkCreateData):
		DeleteInstance(c_rkCreateData.m_dwVID)
		return null
	if c_rkCreateData.m_isMain:
		SelectInstance(c_rkCreateData.m_dwVID)
	return pCharacterInstance


# PythonCharacterManager.cpp:574 CPythonCharacterManager::RegisterInstance
func RegisterInstance(VirtualID: int) -> CInstanceBase:
	if m_kAliveInstMap.has(VirtualID):
		return null
	var pCharacterInstance: CInstanceBase = CInstanceBase.New()
	pCharacterInstance.m_dwVirtualID = VirtualID & 0xFFFFFFFF
	m_kAliveInstMap[VirtualID] = pCharacterInstance
	return pCharacterInstance


# PythonCharacterManager.cpp:942 CPythonCharacterManager::CreateEntity
func CreateEntity(c_dwVID: int, c_rkCreateData: CInstanceBase.SCreateData) -> CInstanceBase:
	if c_rkCreateData == null or m_kEntityMap.has(c_dwVID):
		return null
	m_kEntityMap[c_dwVID] = c_rkCreateData
	# Defect: PythonCharacterManager.cpp:950 allocated CInstanceBase via New() and called Create()
	# without inserting into m_kAliveInstMap, leaking the instance. Registered in m_kAliveInstMap
	# so it is tracked and destroyed cleanly.
	var pCharacterInstance: CInstanceBase = CInstanceBase.New()
	if not pCharacterInstance.Create(c_rkCreateData):
		CInstanceBase.Delete(pCharacterInstance)
		m_kEntityMap.erase(c_dwVID)
		return null
	m_kAliveInstMap[c_dwVID] = pCharacterInstance
	return pCharacterInstance


# PythonCharacterManager.cpp:589 CPythonCharacterManager::DeleteInstance
func DeleteInstance(dwDelVID: int) -> void:
	if not m_kAliveInstMap.has(dwDelVID):
		print("DeleteCharacterInstance: no vid by %d" % dwDelVID)
		return
	var pkInstDel: CInstanceBase = m_kAliveInstMap[dwDelVID]
	if pkInstDel == m_pkInstBind:
		m_pkInstBind = null
	if pkInstDel == m_pkInstMain:
		m_pkInstMain = null
	if pkInstDel == m_pkInstPick:
		m_pkInstPick = null
	CInstanceBase.Delete(pkInstDel)
	m_kAliveInstMap.erase(dwDelVID)
	m_kEntityMap.erase(dwDelVID)


# PythonCharacterManager.cpp:616 CPythonCharacterManager::__DeleteBlendOutInstance
func __DeleteBlendOutInstance(pkInstDel: CInstanceBase) -> void:
	if pkInstDel == null:
		return
	# Defect: PythonCharacterManager.cpp:625 erased from m_kAliveInstMap without clearing
	# m_pkInstBind/m_pkInstPick/m_pkInstMain, leaving dangling pointers once UpdateDeleting frees it.
	if pkInstDel == m_pkInstBind:
		m_pkInstBind = null
	if pkInstDel == m_pkInstMain:
		m_pkInstMain = null
	if pkInstDel == m_pkInstPick:
		m_pkInstPick = null
	pkInstDel.DeleteBlendOut()
	m_kDeadInstList.append(pkInstDel)


# PythonCharacterManager.cpp:625 CPythonCharacterManager::DeleteInstanceByFade
func DeleteInstanceByFade(dwVID: int) -> void:
	if not m_kAliveInstMap.has(dwVID):
		return
	var pkInst: CInstanceBase = m_kAliveInstMap[dwVID]
	__DeleteBlendOutInstance(pkInst)
	m_kAliveInstMap.erase(dwVID)


func DeleteVehicleInstance(dwVID: int) -> void:
	DeleteInstance(dwVID)


# PythonCharacterManager.cpp:922 CPythonCharacterManager::DeleteAllInstances
func DeleteAllInstances() -> void:
	DestroyAliveInstanceMap()
	DestroyDeadInstanceList()
	m_kEntityMap.clear()


# PythonCharacterManager.cpp:929 CPythonCharacterManager::DestroyAliveInstanceMap
func DestroyAliveInstanceMap() -> void:
	for inst_v: Variant in m_kAliveInstMap.values():
		var inst: CInstanceBase = inst_v as CInstanceBase
		if inst != null:
			CInstanceBase.Delete(inst)
	m_kAliveInstMap.clear()
	m_pkInstMain = null
	m_pkInstBind = null
	m_pkInstPick = null


# PythonCharacterManager.cpp:937 CPythonCharacterManager::DestroyDeadInstanceList
func DestroyDeadInstanceList() -> void:
	for inst_v: Variant in m_kDeadInstList:
		var inst: CInstanceBase = inst_v as CInstanceBase
		if inst != null:
			CInstanceBase.Delete(inst)
	m_kDeadInstList.clear()


# PythonCharacterManager.cpp:955 CPythonCharacterManager::Destroy
func Destroy() -> void:
	DeleteAllInstances()
	CInstanceBase.DestroySystem()
	__Initialize()


# ==============================================================================
# Selection, Lookup & Queries (PythonCharacterManager.cpp)
# ==============================================================================

# PythonCharacterManager.cpp:635 CPythonCharacterManager::SelectInstance
func SelectInstance(VirtualID: int) -> void:
	if not m_kAliveInstMap.has(VirtualID):
		print("SelectCharacterInstance: no vid by %d" % VirtualID)
		return
	m_pkInstBind = m_kAliveInstMap[VirtualID]


# PythonCharacterManager.cpp:673 CPythonCharacterManager::GetSelectedInstancePtr
func GetSelectedInstancePtr() -> CInstanceBase:
	return m_pkInstBind


# PythonCharacterManager.cpp:648 CPythonCharacterManager::GetInstancePtr
func GetInstancePtr(VirtualID: int) -> CInstanceBase:
	if m_kAliveInstMap.has(VirtualID):
		return m_kAliveInstMap[VirtualID] as CInstanceBase
	return null


# PythonCharacterManager.cpp:658 CPythonCharacterManager::GetInstancePtrByName
func GetInstancePtrByName(c_szName: String) -> CInstanceBase:
	for inst_v: Variant in m_kAliveInstMap.values():
		var pInstance: CInstanceBase = inst_v as CInstanceBase
		if pInstance != null and pInstance.GetNameString() == c_szName:
			return pInstance
	return null


# PythonCharacterManager.cpp:105 CPythonCharacterManager::ClearMainInstance
func ClearMainInstance() -> void:
	m_pkInstMain = null


# PythonCharacterManager.cpp:110 CPythonCharacterManager::SetMainInstance
func SetMainInstance(dwVID: int) -> bool:
	m_pkInstMain = GetInstancePtr(dwVID)
	return m_pkInstMain != null


# PythonCharacterManager.cpp:120 CPythonCharacterManager::GetMainInstancePtr
func GetMainInstancePtr() -> CInstanceBase:
	return m_pkInstMain


# PythonCharacterManager.cpp:401 CPythonCharacterManager::IsRegisteredVID
func IsRegisteredVID(dwVID: int) -> bool:
	return m_kAliveInstMap.has(dwVID)


# PythonCharacterManager.cpp:409 CPythonCharacterManager::IsAliveVID
func IsAliveVID(dwVID: int) -> bool:
	return m_kAliveInstMap.has(dwVID)


# PythonCharacterManager.cpp:414 CPythonCharacterManager::IsDeadVID
func IsDeadVID(dwVID: int) -> bool:
	for inst_v: Variant in m_kDeadInstList:
		var inst: CInstanceBase = inst_v as CInstanceBase
		if inst != null and inst.GetVirtualID() == dwVID:
			return true
	return false


# PythonCharacterManager.cpp:136 CPythonCharacterManager::IsCacheMode
func IsCacheMode() -> bool:
	var isCache: bool = m_isOldCacheMode
	if m_isOldCacheMode:
		if m_kAliveInstMap.size() < 30:
			isCache = false
	else:
		if m_kAliveInstMap.size() > 40:
			isCache = true
	m_isOldCacheMode = isCache
	return isCache


# PythonCharacterManager.cpp:125 CPythonCharacterManager::GetInfo
func GetInfo() -> String:
	return "Actor: %sContainer - Live %d, Dead %d" % [
		CInstanceBase.GetInfo(), m_kAliveInstMap.size(), m_kDeadInstList.size()
	]


# ==============================================================================
# Frame Update, Transform, Deform, Render, Pick (PythonCharacterManager.cpp)
# ==============================================================================

func EnableSortRendering(isEnable: bool) -> void:
	m_bSortRendering = isEnable


func CreateDeviceObjects() -> bool:
	return true


func DestroyDeviceObjects() -> void:
	pass


# PythonCharacterManager.cpp:23 CPythonCharacterManager::AdjustCollisionWithOtherObjects
func AdjustCollisionWithOtherObjects(pInst: CInstanceBase) -> void:
	if pInst == null or not pInst.IsPC():
		return
	for inst_v: Variant in m_kAliveInstMap.values():
		var pkInstEach: CInstanceBase = inst_v as CInstanceBase
		if pkInstEach == null or pkInstEach == pInst:
			continue
		if pkInstEach.IsPC() or pkInstEach.IsNPC() or pkInstEach.IsEnemy():
			continue
		if pInst.TestPhysicsBlendingCollision(pkInstEach):
			var curPos: Vector3 = pInst.GetPixelPosition()
			pInst.SetBlendingPosition(curPos)
			break


# PythonCharacterManager.cpp:155 CPythonCharacterManager::Update
func Update() -> void:
	CInstanceBase.ResetPerformanceCounter()
	var pkInstMain: CInstanceBase = GetMainInstancePtr()
	var keys: Array = m_kAliveInstMap.keys()
	for vid_v: Variant in keys:
		if not m_kAliveInstMap.has(vid_v):
			continue
		var pkInstEach: CInstanceBase = m_kAliveInstMap[vid_v] as CInstanceBase
		if pkInstEach == null:
			continue
		pkInstEach.Update()
		if pkInstMain != null and pkInstEach != pkInstMain:
			var nDistance: int = int(pkInstEach.NEW_GetDistanceFromDestInstance(pkInstMain))
			if nDistance > CHAR_STAGE_VIEW_BOUND + 10:
				__DeleteBlendOutInstance(pkInstEach)
				m_kAliveInstMap.erase(vid_v)
	UpdateTransform()
	UpdateDeleting()
	__NEW_Pick()


# PythonCharacterManager.cpp:277 CPythonCharacterManager::UpdateTransform
func UpdateTransform() -> void:
	var pMainInstance: CInstanceBase = GetMainInstancePtr()
	if pMainInstance != null:
		for inst_v: Variant in m_kAliveInstMap.values():
			var pSrcInstance: CInstanceBase = inst_v as CInstanceBase
			if pSrcInstance != null:
				pSrcInstance.CheckAdvancing()
	for inst_v: Variant in m_kAliveInstMap.values():
		var pInstance: CInstanceBase = inst_v as CInstanceBase
		if pInstance != null:
			pInstance.Transform()


# PythonCharacterManager.cpp:344 CPythonCharacterManager::UpdateDeleting
func UpdateDeleting() -> void:
	var remaining: Array = []
	for inst_v: Variant in m_kDeadInstList:
		var pInstance: CInstanceBase = inst_v as CInstanceBase
		if pInstance == null:
			continue
		if pInstance.UpdateDeleting():
			remaining.append(pInstance)
		else:
			CInstanceBase.Delete(pInstance)
	m_kDeadInstList = remaining


# PythonCharacterManager.cpp:379 CPythonCharacterManager::Deform
func Deform() -> void:
	for inst_v: Variant in m_kAliveInstMap.values():
		var inst: CInstanceBase = inst_v as CInstanceBase
		if inst != null:
			inst.Deform()
	for inst_v: Variant in m_kDeadInstList:
		var inst: CInstanceBase = inst_v as CInstanceBase
		if inst != null:
			inst.Deform()


# PythonCharacterManager.cpp:494 CPythonCharacterManager::Render
func Render() -> void:
	var aliveSorted: Array = m_kAliveInstMap.values()
	aliveSorted.sort_custom(func(a: CInstanceBase, b: CInstanceBase) -> bool: return a.LessRenderOrder(b))
	for inst_v: Variant in aliveSorted:
		var inst: CInstanceBase = inst_v as CInstanceBase
		if inst != null:
			inst.Render()
			inst.RenderTrace()
	var deadSorted: Array = m_kDeadInstList.duplicate()
	deadSorted.sort_custom(func(a: CInstanceBase, b: CInstanceBase) -> bool: return a.LessRenderOrder(b))
	for inst_v: Variant in deadSorted:
		var inst: CInstanceBase = inst_v as CInstanceBase
		if inst != null:
			inst.Render()
	var pkPickedInst: CInstanceBase = OLD_GetPickedInstancePtr()
	if pkPickedInst != null:
		var pos: Vector3 = pkPickedInst.NEW_GetPixelPosition()
		var proj: Array = CPythonGraphic.Instance().ProjectPosition(pos.x, -pos.y, pos.z)
		m_v2PickedInstProjPos = Vector2(float(proj[0]), float(proj[1]))


# PythonCharacterManager.cpp:520 CPythonCharacterManager::RenderShadowMainInstance
func RenderShadowMainInstance() -> void:
	var pkInstMain: CInstanceBase = GetMainInstancePtr()
	if pkInstMain != null:
		pkInstMain.RenderToShadowMap()


# PythonCharacterManager.cpp:535 CPythonCharacterManager::RenderShadowAllInstances
func RenderShadowAllInstances() -> void:
	for inst_v: Variant in m_kAliveInstMap.values():
		var inst: CInstanceBase = inst_v as CInstanceBase
		if inst != null:
			inst.RenderToShadowMap()


# PythonCharacterManager.cpp:547 CPythonCharacterManager::RenderCollision
func RenderCollision() -> void:
	for inst_v: Variant in m_kAliveInstMap.values():
		var inst: CInstanceBase = inst_v as CInstanceBase
		if inst != null:
			inst.RenderCollision()


# ==============================================================================
# Picking (PythonCharacterManager.cpp)
# ==============================================================================

# PythonCharacterManager.cpp:388 CPythonCharacterManager::OLD_GetPickedInstanceVID
func OLD_GetPickedInstanceVID() -> int:
	if m_pkInstPick == null:
		return -1
	return m_pkInstPick.GetVirtualID()


# PythonCharacterManager.cpp:396 CPythonCharacterManager::OLD_GetPickedInstancePtr
func OLD_GetPickedInstancePtr() -> CInstanceBase:
	return m_pkInstPick


func OLD_GetPickedInstPosReference() -> Vector2:
	return m_v2PickedInstProjPos


func SetPickedInstance(pkInst: CInstanceBase) -> void:
	if m_pkInstPick != null and m_pkInstPick != pkInst:
		m_pkInstPick.OnUnselected()
	m_pkInstPick = pkInst
	if m_pkInstPick != null:
		m_pkInstPick.OnSelected()


func Pick() -> int:
	__NEW_Pick()
	return OLD_GetPickedInstanceVID()


# PythonCharacterManager.cpp:858 CPythonCharacterManager::PickAll
func PickAll() -> int:
	for inst_v: Variant in m_kAliveInstMap.values():
		var pInstance: CInstanceBase = inst_v as CInstanceBase
		if pInstance != null and pInstance.IntersectDefendingSphere():
			return pInstance.GetVirtualID()
	return -1


# PythonCharacterManager.cpp:693 CPythonCharacterManager::__UpdatePickedActorList
func __UpdatePickedActorList() -> void:
	m_kVct_pkInstPicked.clear()
	for inst_v: Variant in m_kAliveInstMap.values():
		var pkInstEach: CInstanceBase = inst_v as CInstanceBase
		if pkInstEach == null or not pkInstEach.CanPickInstance():
			continue
		if pkInstEach.IsDead():
			if pkInstEach.IntersectBoundingBox():
				m_kVct_pkInstPicked.append(pkInstEach)
		else:
			if pkInstEach.IntersectDefendingSphere():
				m_kVct_pkInstPicked.append(pkInstEach)


# PythonCharacterManager.cpp:747 CPythonCharacterManager::__NEW_Pick
func __NEW_Pick() -> void:
	__UpdatePickedActorList()
	var pkInstMain: CInstanceBase = GetMainInstancePtr()
	for inst_v: Variant in m_kVct_pkInstPicked:
		var pkInstEach: CInstanceBase = inst_v as CInstanceBase
		if pkInstEach != pkInstMain and pkInstEach.IntersectBoundingBox():
			if m_pkInstPick != null and m_pkInstPick != pkInstEach:
				m_pkInstPick.OnUnselected()
			if pkInstEach.CanPickInstance():
				m_pkInstPick = pkInstEach
				m_pkInstPick.OnSelected()
				return
	for inst_v: Variant in m_kVct_pkInstPicked:
		var pkInstEach: CInstanceBase = inst_v as CInstanceBase
		if pkInstEach != pkInstMain:
			if m_pkInstPick != null and m_pkInstPick != pkInstEach:
				m_pkInstPick.OnUnselected()
			if pkInstEach.CanPickInstance():
				m_pkInstPick = pkInstEach
				m_pkInstPick.OnSelected()
				return
	if pkInstMain != null and pkInstMain.CanPickInstance() and m_kVct_pkInstPicked.has(pkInstMain):
		if m_pkInstPick != null and m_pkInstPick != pkInstMain:
			m_pkInstPick.OnUnselected()
		m_pkInstPick = pkInstMain
		m_pkInstPick.OnSelected()
		return
	if m_pkInstPick != null:
		m_pkInstPick.OnUnselected()
		m_pkInstPick = null


# PythonCharacterManager.cpp:872 CPythonCharacterManager::GetCloseInstance
func GetCloseInstance(pInstance: CInstanceBase) -> CInstanceBase:
	if pInstance == null:
		return null
	var fMinDistance: float = 10000.0
	var pCloseInstance: CInstanceBase = null
	for inst_v: Variant in m_kAliveInstMap.values():
		var pTargetInstance: CInstanceBase = inst_v as CInstanceBase
		if pTargetInstance == null or pTargetInstance == pInstance:
			continue
		if not pInstance.IsAttackableInstance(pTargetInstance):
			continue
		var fDistance: float = pInstance.GetDistance(pTargetInstance)
		if fDistance < fMinDistance:
			fMinDistance = fDistance
			pCloseInstance = pTargetInstance
	return pCloseInstance


func FindClickableInstancePtr() -> CInstanceBase:
	return null


# ==============================================================================
# PVP / GVG / Affects / Emoticons / Point Effects / TextTail
# ==============================================================================

# PythonCharacterManager.cpp:58 CPythonCharacterManager::InsertPVPKey
func InsertPVPKey(dwVIDSrc: int, dwVIDDst: int) -> void:
	CInstanceBase.InsertPVPKey(dwVIDSrc, dwVIDDst)
	var pkInstSrc: CInstanceBase = GetInstancePtr(dwVIDSrc)
	if pkInstSrc != null:
		pkInstSrc.RefreshTextTail()
	var pkInstDst: CInstanceBase = GetInstancePtr(dwVIDDst)
	if pkInstDst != null:
		pkInstDst.RefreshTextTail()


# PythonCharacterManager.cpp:72 CPythonCharacterManager::RemovePVPKey
func RemovePVPKey(dwVIDSrc: int, dwVIDDst: int) -> void:
	CInstanceBase.RemovePVPKey(dwVIDSrc, dwVIDDst)
	var pkInstSrc: CInstanceBase = GetInstancePtr(dwVIDSrc)
	if pkInstSrc != null:
		pkInstSrc.RefreshTextTail()
	var pkInstDst: CInstanceBase = GetInstancePtr(dwVIDDst)
	if pkInstDst != null:
		pkInstDst.RefreshTextTail()


# PythonCharacterManager.cpp:86 CPythonCharacterManager::ChangeGVG
func ChangeGVG(dwSrcGuildID: int, dwDstGuildID: int) -> void:
	for inst_v: Variant in m_kAliveInstMap.values():
		var pInstance: CInstanceBase = inst_v as CInstanceBase
		if pInstance == null:
			continue
		var dwInstanceGuildID: int = pInstance.GetGuildID()
		if dwSrcGuildID == dwInstanceGuildID or dwDstGuildID == dwInstanceGuildID:
			pInstance.RefreshTextTail()


# PythonCharacterManagerModule.cpp:656 CPythonCharacterManager::SCRIPT_SetAffect
func SCRIPT_SetAffect(dwVID: int, eState: int, isVisible: bool) -> void:
	var pkInstSel: CInstanceBase = GetSelectedInstancePtr() if dwVID == 0xFFFFFFFF else GetInstancePtr(dwVID)
	if pkInstSel == null:
		return
	pkInstSel.SCRIPT_SetAffect(eState, isVisible)


# PythonCharacterManagerModule.cpp:684 CPythonCharacterManager::SetEmoticon
func SetEmoticon(dwVID: int, eState: int) -> void:
	var pkInstSel: CInstanceBase = GetSelectedInstancePtr() if dwVID == 0xFFFFFFFF else GetInstancePtr(dwVID)
	if pkInstSel == null:
		return
	pkInstSel.SetEmoticon(eState)


# PythonCharacterManagerModule.cpp:693 CPythonCharacterManager::IsPossibleEmoticon
func IsPossibleEmoticon(dwVID: int) -> bool:
	var pkInstSel: CInstanceBase = GetSelectedInstancePtr() if dwVID == 0xFFFFFFFF else GetInstancePtr(dwVID)
	if pkInstSel == null:
		return false
	return pkInstSel.IsPossibleEmoticon()


# PythonCharacterManager.cpp:244 CPythonCharacterManager::ShowPointEffect
func ShowPointEffect(ePoint: int, dwVID: int = 0xFFFFFFFF) -> void:
	var pkInstSel: CInstanceBase = GetMainInstancePtr() if dwVID == 0xFFFFFFFF else GetInstancePtr(dwVID)
	if pkInstSel == null:
		return
	match ePoint:
		POINT_LEVEL, POINT_CONQUEROR_LEVEL:
			pkInstSel.LevelUp()
		POINT_LEVEL_STEP, POINT_CONQUEROR_LEVEL_STEP:
			pkInstSel.SkillUp()


# PythonCharacterManager.cpp:266 CPythonCharacterManager::RegisterPointEffect
func RegisterPointEffect(ePoint: int, c_szFileName: String) -> bool:
	if ePoint < 0 or ePoint >= POINT_MAX_NUM:
		return false
	m_adwPointEffect[ePoint] = c_szFileName
	return true


# PythonCharacterManager.cpp:897 CPythonCharacterManager::RefreshAllPCTextTail
func RefreshAllPCTextTail() -> void:
	for inst_v: Variant in m_kAliveInstMap.values():
		var pInstance: CInstanceBase = inst_v as CInstanceBase
		if pInstance != null and pInstance.IsPC():
			pInstance.RefreshTextTail()


# PythonCharacterManager.cpp:909 CPythonCharacterManager::RefreshAllGuildMark
func RefreshAllGuildMark() -> void:
	for inst_v: Variant in m_kAliveInstMap.values():
		var pInstance: CInstanceBase = inst_v as CInstanceBase
		if pInstance != null and pInstance.IsPC():
			pInstance.ChangeGuild(pInstance.GetGuildID(), pInstance.GetNewIsGuildName())
			pInstance.RefreshTextTail()


func ToggleAllChatMode() -> bool:
	m_bAllChatMode = not m_bAllChatMode
	return m_bAllChatMode


func RegisterGuildName(dwGuildID: int, c_szGuildName: String) -> void:
	m_kGuildNameMap[dwGuildID] = c_szGuildName


func GetGuildName(dwGuildID: int) -> String:
	return String(m_kGuildNameMap.get(dwGuildID, ""))


func SetShadowQualityLevel(iLevel: int) -> void:
	m_iShadowQualityLevel = iLevel


func GetShadowQualityLevel() -> int:
	return m_iShadowQualityLevel


# ==============================================================================
# Race / Motion / Shape / Effect / Name / Title Registration (chrmgr + CRaceManager)
# ==============================================================================

# RaceManager.cpp:427 CRaceManager::SetPathName
func SetPathName(c_szPathName: String) -> void:
	m_strPathName = c_szPathName


func GetPathName() -> String:
	return m_strPathName


# RaceManager.cpp:432 CRaceManager::GetFullPathFileName
func GetFullPathFileName(c_szFileName: String) -> String:
	if c_szFileName.is_empty():
		return m_strPathName
	if c_szFileName[0] != ".":
		return m_strPathName + c_szFileName
	return c_szFileName


# RaceManager.cpp:365 CRaceManager::CreateRace
func CreateRace(dwRaceIndex: int) -> SRaceData:
	var key: int = dwRaceIndex & 0xFFFFFFFF
	if m_kRaceDataMap.has(key):
		return m_kRaceDataMap[key] as SRaceData
	var pRaceData := SRaceData.new(key)
	m_kRaceDataMap[key] = pRaceData
	return pRaceData


# RaceManager.cpp:380 CRaceManager::SelectRace
func SelectRace(dwRaceIndex: int) -> bool:
	var key: int = dwRaceIndex & 0xFFFFFFFF
	if not m_kRaceDataMap.has(key):
		return false
	m_pSelectedRaceData = m_kRaceDataMap[key] as SRaceData
	return true


func SelectRaceData(dwRaceIndex: int) -> SRaceData:
	if SelectRace(dwRaceIndex):
		return m_pSelectedRaceData
	return null


func GetSelectedRaceDataPointer() -> SRaceData:
	return m_pSelectedRaceData


func GetRaceDataPointer(dwRaceIndex: int) -> SRaceData:
	var key: int = dwRaceIndex & 0xFFFFFFFF
	if m_kRaceDataMap.has(key):
		return m_kRaceDataMap[key] as SRaceData
	return null


# RaceManager.cpp:360 CRaceManager::RegisterRaceName
func RegisterRaceName(dwRaceIndex: int, c_szName: String) -> void:
	m_kMap_dwRaceKey_stRaceName[dwRaceIndex & 0xFFFFFFFF] = c_szName


func GetRaceName(dwRaceIndex: int) -> String:
	return String(m_kMap_dwRaceKey_stRaceName.get(dwRaceIndex & 0xFFFFFFFF, ""))


# RaceManager.cpp:355 CRaceManager::RegisterRaceSrcName
func RegisterRaceSrcName(c_szName: String, c_szSrcName: String) -> void:
	m_kMap_stRaceName_stSrcName[c_szName] = c_szSrcName


func GetRaceSrcName(c_szName: String) -> String:
	return String(m_kMap_stRaceName_stSrcName.get(c_szName, ""))


func LoadRaceData(c_szFileName: String) -> bool:
	if m_pSelectedRaceData == null:
		return false
	return m_pSelectedRaceData.LoadRaceData(GetFullPathFileName(c_szFileName))


func LoadLocalRaceData(c_szFileName: String) -> bool:
	if m_pSelectedRaceData == null:
		return false
	return m_pSelectedRaceData.LoadRaceData(c_szFileName)


func RegisterAttachingBoneName(iPartIndex: int, szBoneName: String) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.RegisterAttachingBoneName(iPartIndex, szBoneName)
	return true


func RegisterMotionMode(iMotionMode: int) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.RegisterMotionMode(iMotionMode)
	return true


func SetMotionRandomWeight(iMode: int, iMotion: int, iSubMotion: int, iPercentage: int) -> bool:
	if m_pSelectedRaceData == null:
		return false
	return m_pSelectedRaceData.SetMotionRandomWeight(iMode, iMotion, iSubMotion, iPercentage)


func RegisterNormalAttackMode(iMode: int, iMotion: int) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.RegisterNormalAttack(iMode, iMotion)
	return true


func RegisterNormalAttack(iMode: int, iMotion: int) -> bool:
	return RegisterNormalAttackMode(iMode, iMotion)


func ReserveComboAttack(iMode: int, iCount: int) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.ReserveComboAttack(iMode, 0, iCount)
	return true


func RegisterComboAttack(iMode: int, iComboIndex: int, iMotionIndex: int) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.RegisterComboAttack(iMode, 0, iComboIndex, iMotionIndex)
	return true


func ReserveComboAttackNew(iMotionMode: int, iComboType: int, iCount: int) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.ReserveComboAttack(iMotionMode, iComboType, iCount)
	return true


func RegisterComboAttackMode(iMotionMode: int, iComboType: int, iComboIndex: int, iMotionIndex: int) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.RegisterComboAttack(iMotionMode, iComboType, iComboIndex, iMotionIndex)
	return true


func RegisterComboAttackNew(iMotionMode: int, iComboType: int, iComboIndex: int, iMotionIndex: int) -> bool:
	return RegisterComboAttackMode(iMotionMode, iComboType, iComboIndex, iMotionIndex)


func RegisterMotionData(iMode: int, iMotion: int, szFileName: String, iWeight: int = 0) -> bool:
	if m_pSelectedRaceData == null:
		return false
	# FIX_PLAYERS_LOAD: caches motion data identically to RegisterCacheMotionData
	m_pSelectedRaceData.RegisterMotionData(iMode, iMotion, GetFullPathFileName(szFileName), iWeight, true)
	return true


func RegisterCacheMotionData(iMode: int, iMotion: int, szFileName: String, iWeight: int = 0) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.RegisterMotionData(iMode, iMotion, GetFullPathFileName(szFileName), iWeight, true)
	return true


func SetShapeModel(eShape: int, szFileName: String) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.SetShapeModel(eShape, szFileName)
	return true


func AppendShapeSkin(eShape: int, ePart: int, szSrcFileName: String, szDstFileName: String) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.AppendShapeSkin(eShape, ePart, szSrcFileName, szDstFileName)
	return true


func SetShapeSpecular(eShape: int, fSpecular: float) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.SetShapeSpecular(eShape, fSpecular)
	return true


func SetHair(eHair: int, szModelFileName: String = "", skins: Array = []) -> bool:
	if m_pSelectedRaceData == null:
		return false
	m_pSelectedRaceData.SetHair(eHair, szModelFileName, skins)
	return true


func RegisterEffect(eEftType: int, szBoneName: String, szPathName: String, isCache: bool = false) -> bool:
	return CInstanceBase.RegisterEffect(eEftType, szBoneName, szPathName, isCache)


func RegisterNameColor(index: int, r: int, g: int, b: int) -> bool:
	return CInstanceBase.RegisterNameColor(index, r, g, b)


func RegisterTitleName(index: int, szTitleName: String) -> void:
	CInstanceBase.RegisterTitleName(index, szTitleName)


func RegisterTitleColor(index: int, r: int, g: int, b: int) -> bool:
	return CInstanceBase.RegisterTitleColor(index, r, g, b)


func SetDustGap(fGap: float) -> void:
	CInstanceBase.SetDustGap(fGap)


func SetHorseDustGap(fGap: float) -> void:
	CInstanceBase.SetHorseDustGap(fGap)


func SetEmpireNameMode(isEnable: bool) -> void:
	CInstanceBase.SetEmpireNameMode(isEnable)
	RefreshAllPCTextTail()
