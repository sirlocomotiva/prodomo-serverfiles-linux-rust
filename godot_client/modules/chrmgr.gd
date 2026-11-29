## Port of the "chrmgr" module (client/source/UserInterface/PythonCharacterManagerModule.cpp).
## Exposes all 36 active release-build functions plus the 82 constants inherited from chrmgr_constants (37 parity rows).
class_name chrmgr
extends chrmgr_constants

static var _s_isDirectionLineVisible: bool = true


# PythonCharacterManagerModule.cpp:11 chrmgrSetEmpireNameMode
static func SetEmpireNameMode(iEnable: int) -> void:
	CPythonCharacterManager.Instance().SetEmpireNameMode(iEnable != 0)


# PythonCharacterManagerModule.cpp:23 chrmgrRegisterTitleName
static func RegisterTitleName(iIndex: int, szTitleName: String) -> void:
	CPythonCharacterManager.Instance().RegisterTitleName(iIndex, szTitleName)


# PythonCharacterManagerModule.cpp:37 chrmgrRegisterNameColor
static func RegisterNameColor(index: int, ir: int, ig: int, ib: int) -> void:
	CPythonCharacterManager.Instance().RegisterNameColor(index, ir, ig, ib)


# PythonCharacterManagerModule.cpp:57 chrmgrRegisterTitleColor
static func RegisterTitleColor(iIndex: int, ir: int, ig: int, ib: int) -> void:
	CPythonCharacterManager.Instance().RegisterTitleColor(iIndex, ir, ig, ib)


# PythonCharacterManagerModule.cpp:80 chrmgrGetPickedVID
static func GetPickedVID() -> int:
	return CPythonCharacterManager.Instance().OLD_GetPickedInstanceVID()


# PythonCharacterManagerModule.cpp:91 chrmgrGetVIDInfo
static func GetVIDInfo(nVID: int) -> String:
	var rkChrMgr: CPythonCharacterManager = CPythonCharacterManager.Instance()
	var szDetail: String = ""
	var pkInstBase: CInstanceBase = rkChrMgr.GetInstancePtr(nVID)
	if pkInstBase != null:
		var kPPosInst: Vector3 = pkInstBase.NEW_GetPixelPosition()
		szDetail = "pos=(%d, %d)" % [int(kPPosInst.x), int(kPPosInst.y)]
	return "VID %d (isRegistered=%d, isAlive=%d, isDead=%d) %s" % [
		nVID,
		1 if rkChrMgr.IsRegisteredVID(nVID) else 0,
		1 if rkChrMgr.IsAliveVID(nVID) else 0,
		1 if rkChrMgr.IsDeadVID(nVID) else 0,
		szDetail,
	]


# PythonCharacterManagerModule.cpp:128 chrmgrSetPathName
static func SetPathName(szPathName: String) -> void:
	CPythonCharacterManager.Instance().SetPathName(szPathName)


# PythonCharacterManagerModule.cpp:138 chrmgrCreateRace
static func CreateRace(iRace: int) -> void:
	CPythonCharacterManager.Instance().CreateRace(iRace)


# PythonCharacterManagerModule.cpp:148 chrmgrSelectRace
static func SelectRace(iRace: int) -> void:
	CPythonCharacterManager.Instance().SelectRace(iRace)


# PythonCharacterManagerModule.cpp:158 chrmgrRegisterAttachingBoneName
static func RegisterAttachingBoneName(iPartIndex: int, szBoneName: String) -> void:
	if not CPythonCharacterManager.Instance().RegisterAttachingBoneName(iPartIndex, szBoneName):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:175 chrmgrRegisterMotionMode
static func RegisterMotionMode(iMotionIndex: int) -> void:
	if not CPythonCharacterManager.Instance().RegisterMotionMode(iMotionIndex):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:191 chrmgrSetMotionRandomWeight
static func SetMotionRandomWeight(iMode: int, iMotion: int, iSubMotion: int, iPercentage: int) -> void:
	var mgr: CPythonCharacterManager = CPythonCharacterManager.Instance()
	if mgr.GetSelectedRaceDataPointer() == null:
		push_error("RaceData has not selected!")
		return
	if not mgr.SetMotionRandomWeight(iMode, iMotion, iSubMotion, iPercentage):
		push_error("Failed to SetMotionRandomWeight")


# PythonCharacterManagerModule.cpp:219 chrmgrRegisterNormalAttack
static func RegisterNormalAttack(iMode: int, iMotion: int) -> void:
	if not CPythonCharacterManager.Instance().RegisterNormalAttack(iMode, iMotion):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:239 chrmgrReserveComboAttack
static func ReserveComboAttack(iMode: int, iCount: int) -> void:
	if not CPythonCharacterManager.Instance().ReserveComboAttack(iMode, iCount):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:257 chrmgrRegisterComboAttack
static func RegisterComboAttack(iMode: int, iComboIndex: int, iMotionIndex: int) -> void:
	if not CPythonCharacterManager.Instance().RegisterComboAttack(iMode, iComboIndex, iMotionIndex):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:281 chrmgrReserveComboAttackNew
static func ReserveComboAttackNew(iMotionMode: int, iComboType: int, iCount: int) -> void:
	if not CPythonCharacterManager.Instance().ReserveComboAttackNew(iMotionMode, iComboType, iCount):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:303 chrmgrRegisterComboAttackNew
static func RegisterComboAttackNew(iMotionMode: int, iComboType: int, iComboIndex: int, iMotionIndex: int) -> void:
	if not CPythonCharacterManager.Instance().RegisterComboAttackNew(iMotionMode, iComboType, iComboIndex, iMotionIndex):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:329 chrmgrLoadRaceData
static func LoadRaceData(szFileName: String) -> void:
	var mgr: CPythonCharacterManager = CPythonCharacterManager.Instance()
	if mgr.GetSelectedRaceDataPointer() == null:
		push_error("RaceData has not selected!")
		return
	if not mgr.LoadRaceData(szFileName):
		push_error("Failed to load race data : %s" % mgr.GetFullPathFileName(szFileName))


# PythonCharacterManagerModule.cpp:348 chrmgrLoadLocalRaceData
static func LoadLocalRaceData(szFileName: String) -> void:
	var mgr: CPythonCharacterManager = CPythonCharacterManager.Instance()
	if mgr.GetSelectedRaceDataPointer() == null:
		push_error("RaceData has not selected!")
		return
	if not mgr.LoadLocalRaceData(szFileName):
		push_error("Failed to load race data : %s" % szFileName)


# PythonCharacterManagerModule.cpp:394 chrmgrRegisterCacheMotionData
static func RegisterCacheMotionData(iMode: int, iMotion: int, szFileName: String, iWeight: int = 0) -> void:
	if not CPythonCharacterManager.Instance().RegisterCacheMotionData(iMode, iMotion, szFileName, mini(100, iWeight)):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:425 chrmgrRegisterMotionData (FIX_PLAYERS_LOAD)
static func RegisterMotionData(iMode: int, iMotion: int, szFileName: String, iWeight: int = 0) -> void:
	if not CPythonCharacterManager.Instance().RegisterMotionData(iMode, iMotion, szFileName, mini(100, iWeight)):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:461 chrmgrRegisterRaceSrcName
static func RegisterRaceSrcName(szName: String, szSrcName: String) -> void:
	CPythonCharacterManager.Instance().RegisterRaceSrcName(szName, szSrcName)


# PythonCharacterManagerModule.cpp:476 chrmgrRegisterRaceName
static func RegisterRaceName(iRaceIndex: int, szName: String) -> void:
	CPythonCharacterManager.Instance().RegisterRaceName(iRaceIndex, szName)


# PythonCharacterManagerModule.cpp:491 chrmgrSetShapeModel
static func SetShapeModel(eShape: int, szFileName: String) -> void:
	if not CPythonCharacterManager.Instance().SetShapeModel(eShape, szFileName):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:510 chrmgrAppendShapeSkin
static func AppendShapeSkin(eShape: int, ePart: int, szSrcFileName: String, szDstFileName: String) -> void:
	if not CPythonCharacterManager.Instance().AppendShapeSkin(eShape, ePart, szSrcFileName, szDstFileName):
		push_error("RaceData has not selected!")


# PythonCharacterManagerModule.cpp:539 chrmgrSetMovingSpeed
static func SetMovingSpeed(_nMovSpd: int) -> void:
	# Quirk: PythonCharacterManagerModule.cpp:541 body is guarded by #ifndef NDEBUG (no-op in release build).
	pass


# PythonCharacterManagerModule.cpp:559 chrmgrRegisterEffect
static func RegisterEffect(eEftType: int, szBoneName: String, szPathName: String) -> void:
	CPythonCharacterManager.Instance().RegisterEffect(eEftType, szBoneName, szPathName, false)


# PythonCharacterManagerModule.cpp:577 chrmgrRegisterCacheEffect
static func RegisterCacheEffect(eEftType: int, szBoneName: String, szPathName: String) -> void:
	CPythonCharacterManager.Instance().RegisterEffect(eEftType, szBoneName, szPathName, true)


# PythonCharacterManagerModule.cpp:596 chrmgrSetDustGap
static func SetDustGap(nGap: int) -> void:
	CPythonCharacterManager.Instance().SetDustGap(float(nGap))


# PythonCharacterManagerModule.cpp:606 chrmgrSetHorseDustGap
static func SetHorseDustGap(nGap: int) -> void:
	CPythonCharacterManager.Instance().SetHorseDustGap(float(nGap))


# PythonCharacterManagerModule.cpp:616 chrmgrToggleDirectionLine
static func ToggleDirectionLine() -> void:
	CInstanceBase.ms_isDirLine = _s_isDirectionLineVisible
	_s_isDirectionLineVisible = not _s_isDirectionLineVisible


# PythonCharacterManagerModule.cpp:625 chrmgrRegisterPointEffect
static func RegisterPointEffect(iEft: int, szFileName: String) -> void:
	CPythonCharacterManager.Instance().RegisterPointEffect(iEft, szFileName)


# PythonCharacterManagerModule.cpp:640 chrmgrShowPointEffect
static func ShowPointEffect(nVID: int, nEft: int) -> void:
	CPythonCharacterManager.Instance().ShowPointEffect(nEft, nVID if nVID >= 0 else 0xFFFFFFFF)


# PythonCharacterManagerModule.cpp:665 chrmgrSetAffect
static func SetAffect(nVID: int, nEft: int, nVisible: int) -> void:
	CPythonCharacterManager.Instance().SCRIPT_SetAffect(nVID if nVID >= 0 else 0xFFFFFFFF, nEft, nVisible != 0)


# PythonCharacterManagerModule.cpp:702 chrmgrSetEmoticon
static func SetEmoticon(nVID: int, nEft: int) -> void:
	CPythonCharacterManager.Instance().SetEmoticon(nVID if nVID >= 0 else 0xFFFFFFFF, nEft)


# PythonCharacterManagerModule.cpp:717 chrmgrIsPossibleEmoticon
static func IsPossibleEmoticon(nVID: int) -> int:
	return 1 if CPythonCharacterManager.Instance().IsPossibleEmoticon(nVID if nVID >= 0 else 0xFFFFFFFF) else 0
