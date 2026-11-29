## Port of the "background" module (source/UserInterface/PythonBackgroundModule.cpp).
class_name background
extends background_constants


# PythonBackgroundModule.cpp:7 backgroundIsSoftwareTiling
static func IsSoftwareTiling() -> int:
	return 1 if CPythonBackground.Instance().IsSoftwareTilingEnable() else 0


# PythonBackgroundModule.cpp:13 backgroundEnableSoftwareTiling
static func EnableSoftwareTiling(nIsEnable: int) -> void:
	var isEnable := nIsEnable != 0
	CPythonBackground.Instance().ReserveSoftwareTilingEnable(isEnable)
	var sys_cls: Variant = load("res://engine/userinterface/c_python_system.gd")
	if sys_cls != null and sys_cls.has_method("Instance"):
		var sys_inst: Variant = sys_cls.call("Instance")
		if sys_inst != null and sys_inst.has_method("SetSoftwareTiling"):
			sys_inst.call("SetSoftwareTiling", isEnable)


# PythonBackgroundModule.cpp:29 backgroundEnableSnow
static func EnableSnow(nIsEnable: int) -> void:
	if nIsEnable != 0:
		CPythonBackground.Instance().EnableSnowEnvironment()
	else:
		CPythonBackground.Instance().DisableSnowEnvironment()


# PythonBackgroundModule.cpp:44 backgroundLoadMap
static func LoadMap(pszMapPathName: String, x: float, y: float, z: float) -> void:
	CPythonBackground.Instance().LoadMap(pszMapPathName, x, y, z)


# PythonBackgroundModule.cpp:73 backgroundDestroy
static func Destroy() -> void:
	var rkBG := CPythonBackground.Instance()
	rkBG.SetShadowLevel(CPythonBackground.SHADOW_NONE)
	rkBG.Destroy()


# PythonBackgroundModule.cpp:81 backgroundRegisterEnvironmentData
static func RegisterEnvironmentData(iIndex: int, pszEnvironmentFileName: String) -> void:
	CPythonBackground.Instance().RegisterEnvironmentData(iIndex, pszEnvironmentFileName)


# PythonBackgroundModule.cpp:103 backgroundSetEnvironmentData
static func SetEnvironmentData(iIndex: int) -> void:
	CPythonBackground.Instance().SetEnvironmentData(iIndex)


# PythonBackgroundModule.cpp:119 backgroundGetCurrentMapName
static func GetCurrentMapName() -> String:
	return CPythonBackground.Instance().GetWarpMapName()


# PythonBackgroundModule.cpp:125 backgroundGetPickingPoint
static func GetPickingPoint() -> Array:
	var res := CPythonBackground.Instance().GetPickingPoint()
	var pos: Vector3 = res["pos"]
	if bool(res["ok"]):
		return [pos.x, -pos.y, pos.z]
	return [0.0, 0.0, 0.0]


# PythonBackgroundModule.cpp:137 backgroundBeginEnvironment
static func BeginEnvironment() -> void:
	CPythonBackground.Instance().BeginEnvironment()


# PythonBackgroundModule.cpp:144 backgroundEndEnvironemt
static func EndEnvironment() -> void:
	CPythonBackground.Instance().EndEnvironment()


# PythonBackgroundModule.cpp:151 backgroundSetCharacterDirLight
static func SetCharacterDirLight() -> void:
	CPythonBackground.Instance().SetCharacterDirLight()


# PythonBackgroundModule.cpp:158 backgroundSetBackgroundDirLight
static func SetBackgroundDirLight() -> void:
	CPythonBackground.Instance().SetBackgroundDirLight()


# PythonBackgroundModule.cpp:165 backgroundInitialize
static func Initialize() -> void:
	CPythonBackground.Instance().Create()


# PythonBackgroundModule.cpp:172 backgroundUpdate
static func Update(fCameraX: float, fCameraY: float, fCameraZ: float) -> void:
	CPythonBackground.Instance().Update(fCameraX, fCameraY, fCameraZ)


# PythonBackgroundModule.cpp:192 backgroundRender
static func Render() -> void:
	CPythonBackground.Instance().Render()


# PythonBackgroundModule.cpp:198 backgroundRenderPCBlocker
static func RenderPCBlocker() -> void:
	CPythonBackground.Instance().RenderPCBlocker()


# PythonBackgroundModule.cpp:204 backgroundRenderCollision
static func RenderCollision() -> void:
	CPythonBackground.Instance().RenderCollision()


# PythonBackgroundModule.cpp:210 backgroundRenderSky
static func RenderSky() -> void:
	CPythonBackground.Instance().RenderSky()


# PythonBackgroundModule.cpp:216 backgroundRenderCloud
static func RenderCloud() -> void:
	CPythonBackground.Instance().RenderCloud()


# PythonBackgroundModule.cpp:222 backgroundRenderWater
static func RenderWater() -> void:
	CPythonBackground.Instance().RenderWater()


# PythonBackgroundModule.cpp:228 backgroundRenderEffect
static func RenderEffect() -> void:
	CPythonBackground.Instance().RenderEffect()


# PythonBackgroundModule.cpp:234 backgroundRenderBeforeLensFlare
static func RenderBeforeLensFlare() -> void:
	CPythonBackground.Instance().RenderBeforeLensFlare()


# PythonBackgroundModule.cpp:240 backgroundRenderAfterLensFlare
static func RenderAfterLensFlare() -> void:
	CPythonBackground.Instance().RenderAfterLensFlare()


# PythonBackgroundModule.cpp:246 backgroundRenderCharacterShadowToTexture
static func RenderCharacterShadowToTexture() -> void:
	CPythonBackground.Instance().RenderCharacterShadowToTexture()


# PythonBackgroundModule.cpp:252 backgroundRenderDungeon
static func RenderDungeon() -> void:
	# PythonBackgroundModule.cpp:254: assert(!"background.RenderDungeon() - Don't use this function - [levites]");
	pass


# PythonBackgroundModule.cpp:258 backgroundGetHeight
static func GetHeight(fx: float, fy: float) -> float:
	return CPythonBackground.Instance().GetHeight(fx, fy)


# PythonBackgroundModule.cpp:272 backgroundGetRenderedSplatNum
static func GetRenderedSplatNum() -> Array:
	return CPythonBackground.Instance().GetRenderedSplatNum()


# PythonBackgroundModule.cpp:289 backgroundGetRenderedGTINum
static func GetRenderedGraphicThingInstanceNum() -> Array:
	return CPythonBackground.Instance().GetRenderedGraphicThingInstanceNum()


# PythonBackgroundModule.cpp:306 backgroundGetRenderShadowTime
static func GetRenderShadowTime() -> int:
	return CPythonBackground.Instance().GetRenderShadowTime()


# PythonBackgroundModule.cpp:312 backgroundGetShadowMapcolor
static func GetShadowMapColor(fx: float, fy: float) -> int:
	return CPythonBackground.Instance().GetShadowMapColor(fx, fy)


# PythonBackgroundModule.cpp:326 backgroundSetShadowLevel
static func SetShadowLevel(iLevel: int) -> void:
	CPythonBackground.Instance().SetShadowLevel(iLevel)


# PythonBackgroundModule.cpp:339 backgroundSetVisiblePart
static func SetVisiblePart(ePart: int, isVisible: int) -> void:
	CPythonBackground.Instance().SetVisiblePart(ePart, isVisible != 0)


# PythonBackgroundModule.cpp:358 backgroundSetSpaltLimit
static func SetSplatLimit(iSplatNum: int) -> void:
	CPythonBackground.Instance().SetSplatLimit(iSplatNum)


# PythonBackgroundModule.cpp:373 backgroundSelectViewDistanceNum
static func SelectViewDistanceNum(iNum: int) -> void:
	CPythonBackground.Instance().SelectViewDistanceNum(iNum)


# PythonBackgroundModule.cpp:385 backgroundSetViewDistanceSet
static func SetViewDistanceSet(iNum: int, fFarClip: float) -> void:
	CPythonBackground.Instance().SetViewDistanceSet(iNum, fFarClip)


# PythonBackgroundModule.cpp:400 backgroundGetFarClip
static func GetFarClip() -> float:
	return CPythonBackground.Instance().GetFarClip()


# PythonBackgroundModule.cpp:406 backgroundGetDistanceSetInfo
static func GetDistanceSetInfo() -> Array:
	return CPythonBackground.Instance().GetDistanceSetInfo()


# PythonBackgroundModule.cpp:414 backgroundSetBGLoading
static func SetBGLoading(bBGLoading: bool) -> void:
	CPythonBackground.Instance().SetBGLoading(bBGLoading)


# PythonBackgroundModule.cpp:425 backgroundSetRenderSort
static func SetRenderSort(eSort: int) -> void:
	CPythonBackground.Instance().SetTerrainRenderSort(eSort)


# PythonBackgroundModule.cpp:436 backgroundSetTransparentTree
static func SetTransparentTree(bTransparent: int) -> void:
	CPythonBackground.Instance().SetTransparentTree(bTransparent != 0)


# PythonBackgroundModule.cpp:447 backgroundGlobalPositionToLocalPosition
static func GlobalPositionToLocalPosition(iX: int, iY: int) -> Array:
	var local_pos := CPythonBackground.Instance().GlobalPositionToLocalPosition(iX, iY)
	return [local_pos.x, local_pos.y]


# PythonBackgroundModule.cpp:465 backgroundGlobalPositionToMapInfo
static func GlobalPositionToMapInfo(iX: int, iY: int) -> Array:
	var info := CPythonBackground.Instance().GlobalPositionToMapInfo(iX, iY)
	if not info.is_empty():
		return [str(info["name"]), int(info["base_x"]), int(info["base_y"])]
	return ["", 0, 0]


# PythonBackgroundModule.cpp:486 backgroundWarpTest
static func WarpTest(iX: int, iY: int) -> void:
	CPythonBackground.Instance().Warp(iX * 100, iY * 100)


# PythonBackgroundModule.cpp:500 backgroundSetXMasTree
static func SetXMasTree(iGrade: int) -> void:
	CPythonBackground.Instance().SetXMaxTree(iGrade)


# PythonBackgroundModule.cpp:511 backgroundRegisterDungeonMapName
static func RegisterDungeonMapName(szName: String) -> void:
	CPythonBackground.Instance().RegisterDungeonMapName(szName)


# PythonBackgroundModule.cpp:522 backgroundVisibleGuildArea
static func VisibleGuildArea() -> void:
	CPythonBackground.Instance().VisibleGuildArea()


# PythonBackgroundModule.cpp:528 backgroundDisableGuildArea
static func DisableGuildArea() -> void:
	CPythonBackground.Instance().DisableGuildArea()
