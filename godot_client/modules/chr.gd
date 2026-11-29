## Port of the "chr" module (client/source/UserInterface/PythonCharacterModule.cpp).
## Exposes all 81 active release-build functions plus the 194 constants inherited from chr_constants (82 parity rows).
class_name chr
extends chr_constants


static func _Selected() -> CInstanceBase:
	return CPythonCharacterManager.Instance().GetSelectedInstancePtr()


# PythonCharacterModule.cpp:18 chrRaceToJob
static func RaceToJob(race: int) -> int:
	return CInstanceBase.RaceToJob(race)


# PythonCharacterModule.cpp:27 chrRaceToSex
static func RaceToSex(race: int) -> int:
	return CInstanceBase.RaceToSex(race)


# PythonCharacterModule.cpp:36 chrDestroy
static func Destroy() -> void:
	CPythonCharacterManager.Instance().Destroy()


# PythonCharacterModule.cpp:42 chrUpdate
static func Update() -> void:
	CPythonCharacterManager.Instance().Update()


# PythonCharacterModule.cpp:48 chrDeform
static func Deform() -> void:
	CPythonCharacterManager.Instance().Deform()


# PythonCharacterModule.cpp:54 chrRender
static func Render() -> void:
	CPythonCharacterManager.Instance().Render()


# PythonCharacterModule.cpp:60 chrRenderCollision
static func RenderCollision() -> void:
	CPythonCharacterManager.Instance().RenderCollision()


# PythonCharacterModule.cpp:67 chrCreateInstance
static func CreateInstance(iVirtualID: int, poDict: Variant = null) -> void:
	if poDict != null and poDict is Dictionary:
		var d: Dictionary = poDict as Dictionary
		var kCreateData := CInstanceBase.SCreateData.new()
		kCreateData.m_bType = CInstanceBase.TYPE_PC
		kCreateData.m_dwLevel = 0
		kCreateData.m_dwGuildID = 0
		kCreateData.m_dwEmpireID = 0
		kCreateData.m_dwVID = iVirtualID
		kCreateData.m_dwMountVnum = int(d.get("horse", 0))
		kCreateData.m_dwRace = int(d.get("race", 0))
		kCreateData.m_fRot = float(CInstanceBase.DIR_NORTH)
		kCreateData.m_lPosX = int(d.get("x", 0))
		# Defect: PythonCharacterModule.cpp:122 assigned poY to m_lPosX instead of m_lPosY;
		# fixed to assign m_lPosY.
		kCreateData.m_lPosY = int(d.get("y", 0))
		kCreateData.m_stName = String(d.get("name", "NONAME"))
		kCreateData.m_dwStateFlags = 0
		kCreateData.m_dwMovSpd = 100
		kCreateData.m_dwAtkSpd = 100
		kCreateData.m_sAlignment = 0
		kCreateData.m_byPKMode = 0
		kCreateData.m_kAffectFlags.Clear()
		kCreateData.m_dwArmor = 8
		kCreateData.m_dwWeapon = 0
		kCreateData.m_dwHair = 0
		kCreateData.m_dwSash = 0
		kCreateData.m_dwAura = 0
		kCreateData.m_byPremium = 0
		kCreateData.m_iPremiumTime = 0
		kCreateData.m_isMain = false
		CPythonCharacterManager.Instance().CreateInstance(kCreateData)
	else:
		CPythonCharacterManager.Instance().RegisterInstance(iVirtualID)


# PythonCharacterModule.cpp:134 chrDeleteInstance
static func DeleteInstance(iVirtualID: int) -> void:
	CPythonCharacterManager.Instance().DeleteInstance(iVirtualID)


# PythonCharacterModule.cpp:144 chrDeleteInstanceByFade
static func DeleteInstanceByFade(iVirtualID: int) -> void:
	CPythonCharacterManager.Instance().DeleteInstanceByFade(iVirtualID)


# PythonCharacterModule.cpp:154 chrSelectInstance
static func SelectInstance(iVirtualID: int) -> void:
	CPythonCharacterManager.Instance().SelectInstance(iVirtualID)


# PythonCharacterModule.cpp:165 chrSetAura (ENABLE_AURA_SYSTEM)
static func SetAura(iAura: int) -> void:
	var pCharacterInstance: CInstanceBase = _Selected()
	if pCharacterInstance != null:
		pCharacterInstance.SetAura(iAura)


# PythonCharacterModule.cpp:180 chrHasInstance
static func HasInstance(iVirtualID: int) -> int:
	return 1 if CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID) != null else 0


# PythonCharacterModule.cpp:190 chrIsEnemy
static func IsEnemy(iVirtualID: int) -> int:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pInstance == null:
		return 0
	return 1 if pInstance.IsEnemy() else 0


# PythonCharacterModule.cpp:203 chrIsNPC
static func IsNPC(iVirtualID: int) -> int:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pInstance == null:
		return 0
	return 1 if pInstance.IsNPC() else 0


# PythonCharacterModule.cpp:216 chrIsGameMaster
static func IsGameMaster(iVirtualID: int) -> int:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pInstance == null:
		return 0
	return 1 if pInstance.IsGameMaster() else 0


# PythonCharacterModule.cpp:230 chrIsPartyMember
static func IsPartyMember(iVirtualID: int) -> int:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pInstance == null:
		return 0
	return 1 if pInstance.IsPartyMember() else 0


# PythonCharacterModule.cpp:243 chrSelect
static func Select(iVirtualID: int) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst == null:
		return
	if pkInst.IsNPC():
		pkInst.SetAddRenderMode()
		pkInst.SetAddColor(Color(0.0, 0.3, 0.0, 1.0))


# PythonCharacterModule.cpp:269 chrSetAddRenderMode
static func SetAddRenderMode(iVirtualID: int, fr: float, fg: float, fb: float) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst == null:
		return
	pkInst.SetAddRenderMode()
	pkInst.SetAddColor(Color(fr, fg, fb, 1.0))


# PythonCharacterModule.cpp:295 chrSetBlendRenderMode
static func SetBlendRenderMode(iVirtualID: int, fAlpha: float) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst == null:
		return
	pkInst.SetAlpha(fAlpha)


# PythonCharacterModule.cpp:315 chrUnselect
static func Unselect(iVirtualID: int) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst == null:
		return
	pkInst.RestoreRenderMode()


# PythonCharacterModule.cpp:329 chrPick
static func Pick() -> int:
	return CPythonCharacterManager.Instance().OLD_GetPickedInstanceVID()


# PythonCharacterModule.cpp:339 chrHide
static func Hide() -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.Hide()


# PythonCharacterModule.cpp:349 chrShow
static func Show() -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.Show()


# PythonCharacterModule.cpp:359 chrPickAll
static func PickAll() -> int:
	return CPythonCharacterManager.Instance().PickAll()


# PythonCharacterModule.cpp:365 chrSetRace
static func SetRace(iRace: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetRace(iRace)


# PythonCharacterModule.cpp:380 chrSetHair
static func SetHair(iRace: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetHair(iRace)


# PythonCharacterModule.cpp:395 chrChangeHair
static func ChangeHair(iHair: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.ChangeHair(iHair)


# PythonCharacterModule.cpp:408 chrSetArmor
static func SetArmor(iForm: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetArmor(iForm)
		pkInst.RegisterBoundingSphere()


# PythonCharacterModule.cpp:425 chrChangeShape
static func ChangeShape(iForm: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.ChangeArmor(iForm)


# PythonCharacterModule.cpp:440 chrSetWeapon
static func SetWeapon(iForm: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetWeapon(iForm)


# PythonCharacterModule.cpp:455 chrSetVirtualID
static func SetVirtualID(iVID: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetVirtualID(iVID)


# PythonCharacterModule.cpp:468 chrSetNameString
static func SetNameString(c_szName: String) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetNameString(c_szName, c_szName.length())


# PythonCharacterModule.cpp:481 chrSetInstanceType
static func SetInstanceType(iInstanceType: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetInstanceType(iInstanceType)


# PythonCharacterModule.cpp:494 chrAttachEffectByName
static func AttachEffectByName(iParentPartIndex: int, pszBoneName: Variant, pszEffectName: String, iLife: int = -1) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst == null:
		return
	pkInst.AttachEffectByName(iParentPartIndex, pszBoneName, pszEffectName, iLife)


# PythonCharacterModule.cpp:529 chrAttachEffectByID
static func AttachEffectByID(iParentPartIndex: int, pszBoneName: Variant, iEffectID: int, iLife: int = -1) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst == null:
		return
	pkInst.AttachEffectByID(iParentPartIndex, pszBoneName, iEffectID, iLife)


# PythonCharacterModule.cpp:562 chrRefresh (ENABLE_SOME_FIXES)
static func Refresh() -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst == null:
		return
	pkInst.Refresh(MOTION_WAIT, true)


# PythonCharacterModule.cpp:576 chrMountHorse
static func MountHorse() -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.MountHorse(20030)


# PythonCharacterModule.cpp:585 chrDismountHorse
static func DismountHorse() -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.DismountHorse()


# PythonCharacterModule.cpp:594 chrRevive
static func Revive() -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.Revive()


# PythonCharacterModule.cpp:603 chrDie
static func Die() -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.Die()


# PythonCharacterModule.cpp:612 chrLookAt
static func LookAt(iCellX: int, iCellY: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst == null:
		return
	# c_Section_xAttributeCellSize = 200
	pkInst.NEW_LookAtDestPixelPosition(Vector3(float(iCellX * 200), float(iCellY * 200), 0.0))


# PythonCharacterModule.cpp:631 chrSetMotionMode
static func SetMotionMode(iMotionMode: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetMotionMode(iMotionMode)


# PythonCharacterModule.cpp:645 chrSetLoopMotion
static func SetLoopMotion(iMotionIndex: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetLoopMotion(iMotionIndex & 0xFFFF)


# PythonCharacterModule.cpp:659 chrBlendLoopMotion
static func BlendLoopMotion(iMotionIndex: int, fBlendTime: float) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetLoopMotion(iMotionIndex & 0xFFFF, fBlendTime)


# PythonCharacterModule.cpp:676 chrPushOnceMotion
static func PushOnceMotion(iMotionIndex: int, fBlendTime: float = 0.1) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.PushOnceMotion(iMotionIndex & 0xFFFF, fBlendTime)


# PythonCharacterModule.cpp:694 chrPushLoopMotion
static func PushLoopMotion(iMotionIndex: int, fBlendTime: float = 0.1) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.PushLoopMotion(iMotionIndex & 0xFFFF, fBlendTime)


# PythonCharacterModule.cpp:712 chrSetPixelPosition
static func SetPixelPosition(iX: int, iY: int, iZ: Variant = null) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst == null:
		return
	if iZ != null:
		pkInst.NEW_SetPixelPosition(Vector3(float(iX), float(iY), float(iZ)))
	else:
		pkInst.SCRIPT_SetPixelPosition(float(iX), float(iY))


# PythonCharacterModule.cpp:735 chrSetDirection
static func SetDirection(iDirection: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	# Defect: PythonCharacterModule.cpp:742 dereferences pkInst without null check; guarded.
	if pkInst == null:
		return
	pkInst.SetDirection(iDirection)


# PythonCharacterModule.cpp:746 chrGetPixelPosition (ENABLE_SOME_FIXES)
static func GetPixelPosition(iVirtualID: int) -> Array:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst == null:
		return [0.0, 0.0, 0.0]
	var pos: Vector3 = pkInst.NEW_GetPixelPosition()
	return [pos.x, pos.y, pos.z]


# PythonCharacterModule.cpp:766 chrSetRotation
static func SetRotation(fRotation: float) -> void:
	var pCharacterInstance: CInstanceBase = _Selected()
	if pCharacterInstance == null:
		return
	var rot: float = fmod(fRotation + 180.0, 360.0)
	pCharacterInstance.SetRotation(rot)


# PythonCharacterModule.cpp:783 chrSetRotationAll
static func SetRotationAll(fRotX: float, fRotY: float, fRotZ: float) -> void:
	var pCharacterInstance: CInstanceBase = _Selected()
	if pCharacterInstance == null:
		return
	pCharacterInstance.SetXYRotation(fRotX, fRotY)
	pCharacterInstance.SetRotation(fRotZ)


# PythonCharacterModule.cpp:804 chrBlendRotation
static func BlendRotation(fRotation: float, fBlendTime: float) -> void:
	var rot: float = fmod(720.0 - fRotation, 360.0)
	var pCharacterInstance: CInstanceBase = _Selected()
	if pCharacterInstance == null:
		return
	pCharacterInstance.BlendRotation(rot, fBlendTime)


# PythonCharacterModule.cpp:821 chrGetRotation
static func GetRotation() -> float:
	var pCharacterInstance: CInstanceBase = _Selected()
	if pCharacterInstance == null:
		return 0.0
	return 360.0 - pCharacterInstance.GetRotation()


# PythonCharacterModule.cpp:833 chrGetRace
static func GetRace() -> int:
	var pCharacterInstance: CInstanceBase = _Selected()
	if pCharacterInstance == null:
		return 0
	return pCharacterInstance.GetRace()


# PythonCharacterModule.cpp:843 chrGetName
static func GetName() -> Variant:
	var pCharacterInstance: CInstanceBase = _Selected()
	if pCharacterInstance == null:
		# Quirk: PythonCharacterModule.cpp:848 returns integer 0 when no instance is selected.
		return 0
	return pCharacterInstance.GetNameString()


# PythonCharacterModule.cpp:853 chrGetNameByVID
static func GetNameByVID(iVirtualID: int) -> String:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pInstance == null:
		return "None"
	return pInstance.GetNameString()


# PythonCharacterModule.cpp:867 chrGetGuildID
static func GetGuildID(iVirtualID: int) -> int:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pInstance == null:
		return 0
	return pInstance.GetGuildID()


# PythonCharacterModule.cpp:881 chrGetProjectPosition
static func GetProjectPosition(iVirtualID: int, iHeight: int) -> Array:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pInstance == null:
		return [-100, -100]
	var pos: Vector3 = pInstance.NEW_GetPixelPosition()
	var proj: Array = CPythonGraphic.Instance().ProjectPosition(pos.x, -pos.y, pos.z + float(iHeight))
	if int(float(proj[2])) == 1:
		return [-100, -100]
	return [int(float(proj[0])), int(float(proj[1]))]


# PythonCharacterModule.cpp:912 chrGetVirtualNumber
static func GetVirtualNumber(iVirtualID: int) -> int:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst != null:
		return pkInst.GetVirtualNumber()
	return CInstanceBase.TYPE_PC


# PythonCharacterModule.cpp:926 chrGetInstanceType
static func GetInstanceType(iVirtualID: int) -> int:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst != null:
		return pkInst.GetInstanceType()
	return CInstanceBase.TYPE_PC


# PythonCharacterModule.cpp:940 chrGetBoundBoxOnlyXY
static func GetBoundBoxOnlyXY() -> Array:
	var pkInst: CInstanceBase = _Selected()
	if pkInst == null:
		return [0.0, 0.0, 0.0, 0.0]
	return pkInst.GetBoundBoxOnlyXY()


# PythonCharacterModule.cpp:953 chrtestGetPKData
static func testGetPKData() -> Array:
	var pkInst: CInstanceBase = _Selected()
	if pkInst == null:
		return [0, 4]
	return [pkInst.GetAlignment(), pkInst.GetAlignmentGrade()]


# PythonCharacterModule.cpp:963 chrtestSetComboType
static func testSetComboType(iComboType: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetComboType(iComboType)


# PythonCharacterModule.cpp:977 chrtestSetAddRenderMode
static func testSetAddRenderMode(iVirtualID: int, iColor: int) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst != null:
		pkInst.SetAddRenderMode()
		pkInst.SetAddColor(0xFF000000 | (iColor & 0xFFFFFF))


# PythonCharacterModule.cpp:995 chrtestSetModulateRenderMode
static func testSetModulateRenderMode(iVirtualID: int, iColor: int) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst != null:
		pkInst.SetModulateRenderMode()
		pkInst.SetAddColor(0xFF000000 | (iColor & 0xFFFFFF))


# PythonCharacterModule.cpp:1013 chrtestSetAddRenderModeRGB
static func testSetAddRenderModeRGB(iVirtualID: int, fr: float, fg: float, fb: float) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst != null:
		pkInst.SetAddRenderMode()
		pkInst.SetAddColor(Color(fr, fg, fb, 1.0))


# PythonCharacterModule.cpp:1037 chrtestSetModulateRenderModeRGB
static func testSetModulateRenderModeRGB(iVirtualID: int, fr: float, fg: float, fb: float) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst != null:
		pkInst.SetModulateRenderMode()
		pkInst.SetAddColor(Color(fr, fg, fb, 1.0))


# PythonCharacterModule.cpp:1061 chrtestSetSpecularRenderMode
static func testSetSpecularRenderMode(iVirtualID: int, iPart: int, fAlpha: float) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst != null:
		pkInst.SetSpecularInfo(true, iPart, fAlpha, false)


# PythonCharacterModule.cpp:1082 chrtestSetSpecularRenderMode2
static func testSetSpecularRenderMode2(iVirtualID: int, iPart: int, fAlpha: float) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst != null:
		pkInst.SetSpecularInfo(true, iPart, fAlpha, true)


# PythonCharacterModule.cpp:1103 chrtestRestoreRenderMode
static func testRestoreRenderMode(iVirtualID: int) -> void:
	var pkInst: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pkInst != null:
		pkInst.RestoreRenderMode()


# PythonCharacterModule.cpp:1117 chrFaintTest
static func FaintTest() -> void:
	var pCharacterInstance: CInstanceBase = _Selected()
	if pCharacterInstance == null:
		return
	if pCharacterInstance.IsFaint():
		pCharacterInstance.SetFaint(false)
	else:
		pCharacterInstance.InterceptOnceMotion(MOTION_DAMAGE_FLYING)
		pCharacterInstance.PushOnceMotion(MOTION_STAND_UP)
		pCharacterInstance.PushLoopMotion(MOTION_WAIT)
		pCharacterInstance.SetFaint(true)


# PythonCharacterModule.cpp:1138-1153 chrSetMoveSpeed
static func SetMoveSpeed(_iSpeed: Variant = null) -> void:
	# Quirk: PythonCharacterModule.cpp:1140-1150 body is commented out in the Reference client
	# release build (always returns Py_BuildNone()).
	pass


# PythonCharacterModule.cpp:1155-1169 chrSetAttackSpeed
static func SetAttackSpeed(_iSpeed: Variant = null) -> void:
	# Quirk: PythonCharacterModule.cpp:1157-1167 body is commented out in the Reference client
	# release build (always returns Py_BuildNone()).
	pass


# PythonCharacterModule.cpp:1170 chrWeaponTraceSetTexture
static func WeaponTraceSetTexture(szPathName: String) -> void:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetMainInstancePtr()
	if pInstance != null:
		pInstance.SetWeaponTraceTexture(szPathName)


# PythonCharacterModule.cpp:1184 chrWeaponTraceUseTexture
static func WeaponTraceUseTexture() -> void:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetMainInstancePtr()
	if pInstance != null:
		pInstance.UseTextureWeaponTrace()


# PythonCharacterModule.cpp:1194 chrWeaponTraceUseAlpha
static func WeaponTraceUseAlpha() -> void:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetMainInstancePtr()
	if pInstance != null:
		pInstance.UseAlphaWeaponTrace()


# PythonCharacterModule.cpp:1204 chrMoveToDestPosition
static func MoveToDestPosition(iVID: int, ix: int, iy: int) -> void:
	var pCharacterInstance: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVID)
	if pCharacterInstance == null:
		return
	pCharacterInstance.NEW_MoveToDestPixelPositionDirection(Vector3(float(ix), float(iy), 0.0))


# PythonCharacterModule.cpp:1224 chrtestSetRideMan
static func testSetRideMan(ix: int, iy: int, imount: int = 20030) -> void:
	var pCharacterInstance: CInstanceBase = CPythonCharacterManager.Instance().RegisterInstance(1)
	# Defect: PythonCharacterModule.cpp:1251 dereferences RegisterInstance(1) without null check
	# (crashes if VID 1 already exists); guarded cleanly.
	if pCharacterInstance == null:
		return
	var kCreateData := CInstanceBase.SCreateData.new()
	kCreateData.m_bType = CInstanceBase.TYPE_PC
	kCreateData.m_dwVID = 1
	kCreateData.m_dwRace = 0
	kCreateData.m_dwArmor = 0
	kCreateData.m_dwHair = 100
	kCreateData.m_dwSash = 0
	kCreateData.m_dwMovSpd = 100
	kCreateData.m_dwAtkSpd = 100
	kCreateData.m_dwMountVnum = imount
	kCreateData.m_lPosX = ix
	kCreateData.m_lPosY = iy
	pCharacterInstance.Create(kCreateData)


# PythonCharacterModule.cpp:1256 chrSetSash (ENABLE_SASH_SYSTEM)
static func SetSash(dwSash: int) -> void:
	var pkInst: CInstanceBase = _Selected()
	if pkInst != null:
		pkInst.SetSash(dwSash)


# PythonCharacterModule.cpp:1272 chrIsStone (ENABLE_MELEY_LAIR_DUNGEON)
static func IsStone(iVirtualID: int) -> int:
	var pInstance: CInstanceBase = CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID)
	if pInstance == null:
		return 0
	return 1 if pInstance.IsStone() else 0
