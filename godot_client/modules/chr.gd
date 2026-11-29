## Port of the "chr" module (source/UserInterface/PythonCharacterModule.cpp). Functions are ported by the ports that need them.
class_name chr
extends chr_constants


# --- The intro port (G3): the instance functions the select and create windows call. ----------
# The instance's values (and the motions asked for) are kept by CPythonCharacterManager; the 3D
# actor that plays them (Refresh, Update, Deform, Render) is the 3D engine port's.

static func _Selected() -> CPythonCharacterManager.SInstance:
	return CPythonCharacterManager.Instance().GetSelectedInstancePtr()


# PythonCharacterModule.cpp:18 chrRaceToJob -> RaceToJob (InstanceBase.h:1419)
static func RaceToJob(race: int) -> int:
	const JOB_NUM := 4
	return race % JOB_NUM


# PythonCharacterModule.cpp:67 chrCreateInstance: with one argument, RegisterInstance. The
# two-argument form (a create-data dict) builds a whole actor and is the 3D port's.
static func CreateInstance(iVirtualID: int) -> void:
	CPythonCharacterManager.Instance().RegisterInstance(iVirtualID)


# PythonCharacterModule.cpp:134 chrDeleteInstance
static func DeleteInstance(iVirtualID: int) -> void:
	CPythonCharacterManager.Instance().DeleteInstance(iVirtualID)


# PythonCharacterModule.cpp:154 chrSelectInstance
static func SelectInstance(iVirtualID: int) -> void:
	CPythonCharacterManager.Instance().SelectInstance(iVirtualID)


# PythonCharacterModule.cpp:180 chrHasInstance
static func HasInstance(iVirtualID: int) -> int:
	return 1 if CPythonCharacterManager.Instance().GetInstancePtr(iVirtualID) != null else 0


# PythonCharacterModule.cpp:340 chrHide
static func Hide() -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_isShow = false


# PythonCharacterModule.cpp:350 chrShow
static func Show() -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_isShow = true


# PythonCharacterModule.cpp:366 chrSetRace
static func SetRace(iRace: int) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_dwRace = iRace & 0xFFFFFFFF


# PythonCharacterModule.cpp:381 chrSetHair
static func SetHair(iRace: int) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_dwHair = iRace & 0xFFFFFFFF


# PythonCharacterModule.cpp:409 chrSetArmor
static func SetArmor(iForm: int) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_dwArmor = iForm & 0xFFFFFFFF


# PythonCharacterModule.cpp:426 chrChangeShape -> CInstanceBase::ChangeArmor
static func ChangeShape(iForm: int) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_dwArmor = iForm & 0xFFFFFFFF


# PythonCharacterModule.cpp:456 chrSetVirtualID
static func SetVirtualID(iVID: int) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_dwVirtualID = iVID & 0xFFFFFFFF


# PythonCharacterModule.cpp:469 chrSetNameString
static func SetNameString(c_szName: String) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_stName = c_szName


# PythonCharacterModule.cpp:632 chrSetMotionMode
static func SetMotionMode(iMotionMode: int) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_iMotionMode = iMotionMode


# PythonCharacterModule.cpp:646 chrSetLoopMotion (WORD)
static func SetLoopMotion(iMotionIndex: int) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_wLoopMotion = iMotionIndex & 0xFFFF


# PythonCharacterModule.cpp:660 chrBlendLoopMotion: SetLoopMotion with a blend time, which the
# 3D port's motion queue uses.
static func BlendLoopMotion(iMotionIndex: int, _fBlendTime: float) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_wLoopMotion = iMotionIndex & 0xFFFF


# PythonCharacterModule.cpp:677 chrPushOnceMotion: the blend time defaults to 0.1.
static func PushOnceMotion(iMotionIndex: int, fBlendTime: float = 0.1) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_kOnceMotions.append([iMotionIndex & 0xFFFF, fBlendTime])


# PythonCharacterModule.cpp:774 chrSetRotation: kept as fmod(r + 180, 360).
static func SetRotation(fRotation: float) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_fRotation = fmod(fRotation + 180.0, 360.0)


# PythonCharacterModule.cpp:844 chrGetRace: 0 without a selected instance.
static func GetRace() -> int:
	var pkInst := _Selected()
	if not pkInst:
		return 0
	return pkInst.m_dwRace


# PythonCharacterModule.cpp:1275 chrSetSash (ENABLE_SASH_SYSTEM)
static func SetSash(dwSash: int) -> void:
	var pkInst := _Selected()
	if pkInst:
		pkInst.m_dwSash = dwSash
