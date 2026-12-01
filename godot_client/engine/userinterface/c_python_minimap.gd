## Port of CPythonMiniMap (client/source/UserInterface/PythonMiniMap.cpp).
## Reads atlas/minimap data from VFS and tracks marks, waypoints, guild areas, and scale.
class_name CPythonMiniMap
extends RefCounted

const TYPE_OPC := 0
const TYPE_OPCPVP := 1
const TYPE_OPCPVPSELF := 2
const TYPE_NPC := 3
const TYPE_MONSTER := 4
const TYPE_WARP := 5
const TYPE_WAYPOINT := 6
const TYPE_PARTY := 7
const TYPE_EMPIRE := 8
# TYPE_EMPIRE_END = 12, TYPE_TARGET = 13 (PythonMiniMap.h EType, EMPIRE_NUM = 4)
const TYPE_TARGET := 13

const MIN_SCALE := 0.5
const MAX_SCALE := 2.0

static var _instance: CPythonMiniMap = null

var _scale: float = 1.0
var _width: float = 128.0
var _height: float = 128.0
var _center_x: float = 0.0
var _center_y: float = 0.0
var _screen_x: float = 0.0
var _screen_y: float = 0.0
var _show: bool = false
var _show_atlas: bool = false
var _atlas_loaded: bool = false
var _atlas_size_x: float = 256.0
var _atlas_size_y: float = 256.0
# Atlas world span in local units: terrainCount * TERRAIN_XSIZE (128 * 200 = 25600).
# Bounds for UpdateTarget; 0 until LoadAtlas, as m_fAtlasMaxX in __Initialize.
var _atlas_max_x: float = 0.0
var _atlas_max_y: float = 0.0
var _atlas_screen_x: float = 0.0
var _atlas_screen_y: float = 0.0
var _atlas_window: WeakRef = null

var _waypoints: Dictionary = {}        # id (int) -> { "type", "id", "x", "y", "text" }
var _atlas_marks: Array = []           # Array[Dictionary]
var _guild_areas: Array = []           # Array[{ "guild_id", "x1", "y1", "x2", "y2" }]
var _party_positions: Dictionary = {}  # pid -> { "x", "y", "screen_x", "screen_y" }
var _minimap_marks: Array = []         # Array[{ "type", "name", "x", "y", "color" }]


static func Instance() -> CPythonMiniMap:
	if _instance == null:
		_instance = CPythonMiniMap.new()
	return _instance


# PythonMiniMap.cpp:65 CPythonMiniMap::Destroy
func Destroy() -> void:
	_waypoints.clear()
	_atlas_marks.clear()
	_guild_areas.clear()
	_party_positions.clear()
	_minimap_marks.clear()
	_atlas_loaded = false
	_show = false
	_show_atlas = false
	_atlas_window = null


# PythonMiniMap.cpp:115 CPythonMiniMap::Create
func Create() -> bool:
	_show = true
	return true


# PythonMiniMap.cpp:195 CPythonMiniMap::SetScale
func SetScale(fScale: float) -> void:
	_scale = clampf(fScale, MIN_SCALE, MAX_SCALE)


func GetScale() -> float:
	return _scale


# PythonMiniMap.cpp:205 CPythonMiniMap::ScaleUp
func ScaleUp() -> void:
	_scale = minf(MAX_SCALE, _scale * 2.0)


# PythonMiniMap.cpp:212 CPythonMiniMap::ScaleDown
func ScaleDown() -> void:
	_scale = maxf(MIN_SCALE, _scale * 0.5)


# PythonMiniMap.cpp:220 CPythonMiniMap::SetMiniMapSize
func SetMiniMapSize(fWidth: float, fHeight: float) -> void:
	_width = fWidth
	_height = fHeight


# PythonMiniMap.cpp:230 CPythonMiniMap::SetCenterPosition
func SetCenterPosition(fCenterX: float, fCenterY: float) -> void:
	_center_x = fCenterX
	_center_y = fCenterY


# PythonMiniMap.cpp:245 CPythonMiniMap::Update
func Update(fCenterX: float, fCenterY: float) -> void:
	_center_x = fCenterX
	_center_y = fCenterY


# PythonMiniMap.cpp:320 CPythonMiniMap::Render
func Render(fScreenX: float, fScreenY: float) -> void:
	_screen_x = fScreenX
	_screen_y = fScreenY


# PythonMiniMap.cpp:395 CPythonMiniMap::Show / Hide / CanShow
func Show() -> void:
	_show = true


func Hide() -> void:
	_show = false


func CanShow() -> bool:
	return _show


# PythonMiniMap.cpp:415 CPythonMiniMap::GetPickedInstanceInfo
func GetPickedInstanceInfo(fScreenX: float, fScreenY: float) -> Dictionary:
	for mark_v in _minimap_marks:
		var mark: Dictionary = mark_v
		var mx: float = float(mark.get("screen_x", 0.0))
		var my: float = float(mark.get("screen_y", 0.0))
		if absf(fScreenX - mx) <= 5.0 and absf(fScreenY - my) <= 5.0:
			return {
				"found": true,
				"name": str(mark.get("name", "")),
				"x": float(mark.get("x", 0.0)),
				"y": float(mark.get("y", 0.0)),
				"color": int(mark.get("color", 0xFFFFFFFF)),
			}
	return {"found": false, "name": "", "x": 0.0, "y": 0.0, "color": 0}


func AddMiniMapMark(mark_type: int, mark_name: String, world_x: float, world_y: float, screen_x: float, screen_y: float, color: int = 0xFFFFFFFF) -> void:
	_minimap_marks.append({
		"type": mark_type,
		"name": mark_name,
		"x": world_x,
		"y": world_y,
		"screen_x": screen_x,
		"screen_y": screen_y,
		"color": color,
	})


# PythonMiniMap.cpp:520 CPythonMiniMap::LoadAtlas
func LoadAtlas() -> bool:
	_atlas_marks.clear()
	_atlas_loaded = true
	var bg_cls: Variant = load("res://engine/userinterface/c_python_background.gd")
	if bg_cls != null and bg_cls.has_method("Instance"):
		var bg: Variant = bg_cls.call("Instance")
		if bg != null and bg.has_method("GetCurrentMapSize"):
			var sz: Vector2i = bg.call("GetCurrentMapSize")
			if sz.x > 0 and sz.y > 0:
				_atlas_size_x = float(sz.x) * 256.0
				_atlas_size_y = float(sz.y) * 256.0
				_atlas_max_x = float(sz.x) * 25600.0
				_atlas_max_y = float(sz.y) * 25600.0
				return true
	_atlas_size_x = 256.0
	_atlas_size_y = 256.0
	return true


# PythonMiniMap.cpp:610 CPythonMiniMap::UpdateAtlas
func UpdateAtlas() -> void:
	pass


# PythonMiniMap.cpp:635 CPythonMiniMap::RenderAtlas
func RenderAtlas(fScreenX: float, fScreenY: float) -> void:
	_atlas_screen_x = fScreenX
	_atlas_screen_y = fScreenY


# PythonMiniMap.cpp:710 CPythonMiniMap::ShowAtlas / HideAtlas / CanShowAtlas / IsAtlas
func ShowAtlas() -> void:
	_show_atlas = true


func HideAtlas() -> void:
	_show_atlas = false


func CanShowAtlas() -> bool:
	return _show_atlas


func IsAtlas() -> bool:
	return _atlas_loaded


# PythonMiniMap.cpp:735 CPythonMiniMap::GetAtlasInfo
func GetAtlasInfo(fScreenX: float, fScreenY: float) -> Dictionary:
	var local_x := fScreenX - _atlas_screen_x
	var local_y := fScreenY - _atlas_screen_y
	if local_x < 0.0 or local_y < 0.0 or local_x > _atlas_size_x or local_y > _atlas_size_y:
		return {"found": false, "name": "", "x": 0.0, "y": 0.0, "color": 0, "guild_id": 0}
	for wp_v in _waypoints.values():
		var wp: Dictionary = wp_v
		var wx: float = float(wp["x"])
		var wy: float = float(wp["y"])
		if absf(local_x - wx) <= 8.0 and absf(local_y - wy) <= 8.0:
			return {
				"found": true,
				"name": str(wp["text"]),
				"x": wx * 100.0,
				"y": wy * 100.0,
				"color": 0xFFFFFF00,
				"guild_id": 0,
			}
	var guild_id := GetGuildAreaID(local_x, local_y)
	return {
		"found": true,
		"name": "",
		"x": local_x * 100.0,
		"y": local_y * 100.0,
		"color": 0xFFFFFFFF,
		"guild_id": guild_id,
	}


# PythonMiniMap.cpp:820 CPythonMiniMap::GetAtlasSize
func GetAtlasSize() -> Dictionary:
	return {
		"ok": _atlas_loaded,
		"x": _atlas_size_x,
		"y": _atlas_size_y,
	}


# PythonMiniMap.cpp:845 CPythonMiniMap::AddWayPoint
func AddWayPoint(byType: int, dwID: int, fX: float, fY: float, strText: String, dwChrVID: int = 0) -> void:
	_waypoints[dwID] = {
		"type": byType,
		"id": dwID,
		"x": fX,
		"y": fY,
		"text": strText,
		"chr_vid": dwChrVID,
	}


# PythonMiniMap.cpp:865 CPythonMiniMap::RemoveWayPoint
func RemoveWayPoint(dwID: int) -> void:
	_waypoints.erase(dwID)


func HasWayPoint(dwID: int) -> bool:
	return _waypoints.has(dwID)


# PythonMiniMap.cpp:729 CPythonMiniMap::ClearAtlasMarkInfo
func ClearAtlasMarkInfo() -> void:
	_atlas_marks.clear()


# PythonMiniMap.cpp:735 CPythonMiniMap::RegisterAtlasMark
# CActorInstance::TYPE_NPC = 1, TYPE_WARP = 3 (ActorInstance.h EType). Other types are
# ignored, as the switch has no default. The port keeps one mark array; Reference keeps
# NPC and warp vectors apart for rendering, which the port stubs (UpdateAtlas is pass).
func RegisterAtlasMark(byType: int, c_szName: String, lx: int, ly: int) -> void:
	var text := c_szName
	var mark_type := -1
	if byType == 1:
		mark_type = TYPE_NPC
	elif byType == 3:
		mark_type = TYPE_WARP
		var sp := text.find(" ")
		if sp >= 0:
			text = text.substr(0, sp)
	else:
		return
	_atlas_marks.append({"type": mark_type, "name": text, "x": float(lx), "y": float(ly)})


# PythonMiniMap.cpp:800/829 CPythonMiniMap::CreateTarget (both overloads; dwVID defaults 0)
# Reference AddWayPoint ignores a duplicate id; the port's overwrites, so guard here.
func CreateTarget(iID: int, c_szName: String, dwVID: int = 0) -> void:
	if HasWayPoint(iID):
		return
	AddWayPoint(TYPE_TARGET, iID, 0.0, 0.0, c_szName, dwVID)


# PythonMiniMap.cpp:805 CPythonMiniMap::UpdateTarget
# ix/iy are map-local world units (after __GlobalPositionToLocalPosition). The port atlas
# is origin-based (no base offset; see GetAtlasInfo), so the bounds are [0, world span]
# rather than [base, base + max]. Waypoints store atlas units (world / 100), which
# GetAtlasInfo multiplies back.
func UpdateTarget(iID: int, ix: int, iy: int) -> void:
	if not HasWayPoint(iID):
		return
	var wp: Dictionary = _waypoints[iID]
	if int(wp.get("chr_vid", 0)) != 0:
		if CPythonCharacterManager.Instance().GetInstancePtr(int(wp["chr_vid"])) != null:
			return
	if ix < 0 or iy < 0 or float(ix) > _atlas_max_x or float(iy) > _atlas_max_y:
		return
	wp["x"] = float(ix) / 100.0
	wp["y"] = float(iy) / 100.0


# PythonMiniMap.cpp:834 CPythonMiniMap::DeleteTarget
func DeleteTarget(iID: int) -> void:
	RemoveWayPoint(iID)


# PythonMiniMap.cpp:890 CPythonMiniMap::RegisterAtlasWindow / UnregisterAtlasWindow
func RegisterAtlasWindow(poHandler: Variant) -> void:
	if poHandler is Object:
		_atlas_window = weakref(poHandler)
	else:
		_atlas_window = null


func UnregisterAtlasWindow() -> void:
	_atlas_window = null


func GetAtlasWindow() -> Variant:
	if _atlas_window == null:
		return null
	return _atlas_window.get_ref()


# PythonMiniMap.cpp:903 CPythonMiniMap::RegisterGuildArea(dwID, dwGuildID, sx, sy, width, height)
# Also accepts the 5-arg (dwGuildID, x1, y1, x2, y2) form used by unit tests.
func RegisterGuildArea(a0: int, a1: Variant, a2: float, a3: float, a4: float, a5: Variant = null) -> void:
	var dwID: int = 0
	var dwGuildID: int = a0
	var x1: float = 0.0
	var y1: float = 0.0
	var x2: float = 0.0
	var y2: float = 0.0
	if a5 != null:
		dwID = a0
		dwGuildID = int(a1)
		x1 = a2
		y1 = a3
		x2 = a2 + a4
		y2 = a3 + float(a5)
	else:
		x1 = float(a1)
		y1 = a2
		x2 = a3
		y2 = a4
	_guild_areas.append({
		"id": dwID,
		"guild_id": dwGuildID,
		"x1": minf(x1, x2),
		"y1": minf(y1, y2),
		"x2": maxf(x1, x2),
		"y2": maxf(y1, y2),
	})


# PythonMiniMap.cpp:915 CPythonMiniMap::GetGuildAreaID
func GetGuildAreaID(x: float, y: float) -> int:
	for area_v in _guild_areas:
		var area: Dictionary = area_v
		if x >= float(area["x1"]) and x <= float(area["x2"]) and y >= float(area["y1"]) and y <= float(area["y2"]):
			return int(area["guild_id"])
	return 0xFFFFFFFF
