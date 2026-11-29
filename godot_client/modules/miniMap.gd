## Port of the "miniMap" module (source/UserInterface/PythonMiniMapModule.cpp).
class_name miniMap
extends miniMap_constants


# PythonMiniMapModule.cpp:4 miniMapSetScale
static func SetScale(fScale: float) -> void:
	CPythonMiniMap.Instance().SetScale(fScale)


# PythonMiniMapModule.cpp:14 miniMapSetCenterPosition
static func SetCenterPosition(fCenterX: float, fCenterY: float) -> void:
	CPythonMiniMap.Instance().SetCenterPosition(fCenterX, fCenterY)


# PythonMiniMapModule.cpp:29 miniMapSetMiniMapSize
static func SetMiniMapSize(fWidth: float, fHeight: float) -> void:
	CPythonMiniMap.Instance().SetMiniMapSize(fWidth, fHeight)


# PythonMiniMapModule.cpp:43 miniMapDestroy
static func Destroy() -> void:
	CPythonMiniMap.Instance().Destroy()


# PythonMiniMapModule.cpp:49 miniMapCreate
static func Create() -> void:
	CPythonMiniMap.Instance().Create()


# PythonMiniMapModule.cpp:55 miniMapUpdate
static func Update(fCenterX: float, fCenterY: float) -> void:
	CPythonMiniMap.Instance().Update(fCenterX, fCenterY)


# PythonMiniMapModule.cpp:69 miniMapRender
static func Render(fScreenX: float, fScreenY: float) -> void:
	CPythonMiniMap.Instance().Render(fScreenX, fScreenY)


# PythonMiniMapModule.cpp:83 miniMapShow
static func Show() -> void:
	CPythonMiniMap.Instance().Show()


# PythonMiniMapModule.cpp:89 miniMapHide
static func Hide() -> void:
	CPythonMiniMap.Instance().Hide()


# PythonMiniMapModule.cpp:95 miniMapisShow
static func isShow() -> bool:
	return CPythonMiniMap.Instance().CanShow()


# PythonMiniMapModule.cpp:101 miniMapScaleUp
static func ScaleUp() -> void:
	CPythonMiniMap.Instance().ScaleUp()


# PythonMiniMapModule.cpp:107 miniMapScaleDown
static func ScaleDown() -> void:
	CPythonMiniMap.Instance().ScaleDown()


# PythonMiniMapModule.cpp:113 miniMapGetInfo
static func GetInfo(fScreenX: float, fScreenY: float) -> Array:
	var res := CPythonMiniMap.Instance().GetPickedInstanceInfo(fScreenX, fScreenY)
	var iPosX := int(float(res["x"])) / 100
	var iPosY := int(float(res["y"])) / 100
	return [1 if bool(res["found"]) else 0, str(res["name"]), iPosX, iPosY, int(res["color"])]


# PythonMiniMapModule.cpp:137 miniMapLoadAtlas
static func LoadAtlas() -> void:
	CPythonMiniMap.Instance().LoadAtlas()


# PythonMiniMapModule.cpp:144 miniMapUpdateAtlas
static func UpdateAtlas() -> void:
	CPythonMiniMap.Instance().UpdateAtlas()


# PythonMiniMapModule.cpp:150 miniMapRenderAtlas
static func RenderAtlas(fScreenX: float, fScreenY: float) -> void:
	CPythonMiniMap.Instance().RenderAtlas(fScreenX, fScreenY)


# PythonMiniMapModule.cpp:164 miniMapShowAtlas
static func ShowAtlas() -> void:
	CPythonMiniMap.Instance().ShowAtlas()


# PythonMiniMapModule.cpp:170 miniMapHideAtlas
static func HideAtlas() -> void:
	CPythonMiniMap.Instance().HideAtlas()


# PythonMiniMapModule.cpp:176 miniMapisShowAtlas
static func isShowAtlas() -> bool:
	return CPythonMiniMap.Instance().CanShowAtlas()


# PythonMiniMapModule.cpp:182 miniMapIsAtlas
static func IsAtlas() -> bool:
	return CPythonMiniMap.Instance().IsAtlas()


# PythonMiniMapModule.cpp:189 miniMapGetAtlasInfo
static func GetAtlasInfo(fScreenX: float, fScreenY: float) -> Array:
	var res := CPythonMiniMap.Instance().GetAtlasInfo(fScreenX, fScreenY)
	var iPosX := int(float(res["x"])) / 100
	var iPosY := int(float(res["y"])) / 100
	return [1 if bool(res["found"]) else 0, str(res["name"]), iPosX, iPosY, int(res["color"]), int(res["guild_id"])]


# PythonMiniMapModule.cpp:212 miniMapGetAtlasSize
static func GetAtlasSize() -> Array:
	var res := CPythonMiniMap.Instance().GetAtlasSize()
	return [bool(res["ok"]), int(float(res["x"])), int(float(res["y"]))]


# PythonMiniMapModule.cpp:240 miniMapAddWayPoint
static func AddWayPoint(iID: int, fX: float, fY: float, buf: String) -> void:
	CPythonMiniMap.Instance().AddWayPoint(CPythonMiniMap.TYPE_WAYPOINT, iID, fX, fY, buf)


# PythonMiniMapModule.cpp:263 miniMapRemoveWayPoint
static func RemoveWayPoint(iID: int) -> void:
	CPythonMiniMap.Instance().RemoveWayPoint(iID)


# PythonMiniMapModule.cpp:274 miniMapRegisterAtlasWindow
static func RegisterAtlasWindow(poHandler: Variant) -> void:
	CPythonMiniMap.Instance().RegisterAtlasWindow(poHandler)


# PythonMiniMapModule.cpp:283 miniMapUnregisterAtlasWindow
static func UnregisterAtlasWindow() -> void:
	CPythonMiniMap.Instance().UnregisterAtlasWindow()


# PythonMiniMapModule.cpp:289 miniMapGetGuildAreaID
static func GetGuildAreaID(fx: float, fy: float) -> int:
	return CPythonMiniMap.Instance().GetGuildAreaID(fx, fy)
