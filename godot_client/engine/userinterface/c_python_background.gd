## Port of CPythonBackground (client/source/UserInterface/PythonBackground.cpp).
## Loads atlasinfo.txt from VFS, manages coordinate <-> map-info lookup, environment data,
## view distance sets, shadow/splat/snow/xmas/guild-area state, and bridges onto
## scripts/world/map_outdoor.gd (MapOutdoor) & skybox_environment.gd (SkyboxEnvironment) when attached.
class_name CPythonBackground
extends RefCounted

const SHADOW_NONE := 0
const SHADOW_GROUND := 1
const SHADOW_GROUND_AND_SOLO := 2
const SHADOW_ALL := 3
const SHADOW_ALL_HIGH := 4
const SHADOW_ALL_MAX := 5

const PART_TERRAIN := 0
const PART_TREE := 1
const PART_OBJECT := 2
const PART_CLOUD := 3
const PART_WATER := 4
const PART_SKY := 5
const PART_NUM := 6

const DISTANCE0 := 0
const DISTANCE1 := 1
const DISTANCE2 := 2
const DISTANCE3 := 3
const DISTANCE4 := 4
const NUM_DISTANCE_SET := 5

const CELL_SIZE := 200
const TERRAIN_SIZE := 25600 # 128 cells * 200 cm = 25600 cm = 256 m

static var _instance: CPythonBackground = null

var _map_outdoor: Node3D = null
var _skybox_env: Node3D = null

var _atlas_loaded: bool = false
var _map_infos: Array = [] # Array[{ "name", "base_x", "base_y", "end_x", "end_y", "size_x", "size_y" }]
var _current_map_name: String = ""
var _current_map_size: Vector2i = Vector2i.ZERO
var _current_base_x: int = 0
var _current_base_y: int = 0
var _map_ready: bool = false

var _software_tiling: bool = false
var _snow_enabled: bool = false
var _shadow_level: int = SHADOW_ALL
var _render_shadow_time: int = 0
var _splat_limit: int = 50000
var _render_sort: int = 0
var _transparent_tree: bool = true
var _xmas_tree_grade: int = 0
var _guild_area_visible: bool = false
var _bg_loading: bool = false

var _visible_parts: Dictionary = {
	PART_TERRAIN: true,
	PART_TREE: true,
	PART_OBJECT: true,
	PART_CLOUD: true,
	PART_WATER: true,
	PART_SKY: true,
}

var _environments: Dictionary = {} # index (int) -> { "file_name": String }
var _current_env_index: int = 0
var _dungeon_map_names: Dictionary = {} # lower_name -> true
var _picking_point: Vector3 = Vector3.ZERO
var _camera_pos: Vector3 = Vector3.ZERO

var _view_distance_num: int = 0
var _view_distance_sets: Array = [
	{"start": 10000.0, "end": 18000.0, "far_clip": 25600.0},
	{"start": 12000.0, "end": 22000.0, "far_clip": 28000.0},
	{"start": 14000.0, "end": 26000.0, "far_clip": 32000.0},
	{"start": 16000.0, "end": 30000.0, "far_clip": 36000.0},
	{"start": 20000.0, "end": 36000.0, "far_clip": 44000.0},
]


static func Instance() -> CPythonBackground:
	if _instance == null:
		_instance = CPythonBackground.new()
	return _instance


static func _Autoload(node_name: String) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null(node_name)


func AttachMapOutdoor(map_node: Node3D, skybox_node: Node3D = null) -> void:
	_map_outdoor = map_node
	_skybox_env = skybox_node


# PythonBackground.cpp:120 CPythonBackground::Initialize / Create
func Create() -> void:
	if not _atlas_loaded:
		_LoadAtlasInfo()


func _LoadAtlasInfo() -> void:
	_map_infos.clear()
	var txt: String = ""
	var vfs := _Autoload("VFS")
	var candidates: Array[String] = [
		"atlasinfo.txt",
		"locale/common/atlasinfo.txt",
		"locale/ro/atlasinfo.txt",
		"locale/en/atlasinfo.txt",
	]
	if vfs != null and vfs.has_method("read_text"):
		for ap in candidates:
			txt = str(vfs.call("read_text", ap))
			if not txt.is_empty():
				break
	if txt.is_empty():
		# Fallback to direct res://assets read in headless tests without VFS autoload
		var direct_candidates: Array[String] = [
			"res://assets/data/atlasinfo.txt",
			"res://assets/data/locale/common/atlasinfo.txt",
			"res://assets/data/locale/en/atlasinfo.txt",
			"res://assets/data/locale/ro/atlasinfo.txt",
		]
		for dp in direct_candidates:
			if FileAccess.file_exists(dp):
				txt = FileAccess.get_file_as_string(dp)
				if not txt.is_empty():
					break
	if txt.is_empty():
		return
	ParseAtlasInfoText(txt)
	_atlas_loaded = true


func ParseAtlasInfoText(txt: String) -> int:
	_map_infos.clear()
	for raw_line in txt.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty() or line.begins_with("#") or line.begins_with("//"):
			continue
		var tokens := line.replace("\t", " ").split(" ", false)
		if tokens.size() < 5:
			continue
		var mname := tokens[0].strip_edges()
		var bx := int(tokens[1])
		var by := int(tokens[2])
		var sx := maxi(1, int(tokens[3]))
		var sy := maxi(1, int(tokens[4]))
		_map_infos.append({
			"name": mname,
			"base_x": bx,
			"base_y": by,
			"size_x": sx,
			"size_y": sy,
			"end_x": bx + sx * TERRAIN_SIZE,
			"end_y": by + sy * TERRAIN_SIZE,
		})
	_atlas_loaded = not _map_infos.is_empty()
	return _map_infos.size()


func GetMapInfoCount() -> int:
	if not _atlas_loaded:
		_LoadAtlasInfo()
	return _map_infos.size()


# PythonBackground.cpp:365 CPythonBackground::GlobalPositionToMapInfo
func GlobalPositionToMapInfo(dwGlobalX: int, dwGlobalY: int) -> Dictionary:
	if not _atlas_loaded:
		_LoadAtlasInfo()
	for info_v in _map_infos:
		var info: Dictionary = info_v
		if dwGlobalX >= int(info["base_x"]) and dwGlobalX < int(info["end_x"]) and dwGlobalY >= int(info["base_y"]) and dwGlobalY < int(info["end_y"]):
			return info
	return {}


# PythonBackground.cpp:385 CPythonBackground::GlobalPositionToLocalPosition
# Accepts either (rGlobalX: int, rGlobalY: int) or an in-place [x, y] ref array (C++ out-params).
func GlobalPositionToLocalPosition(rGlobalX: Variant, rGlobalY: Variant = null) -> Vector2i:
	var gx: int = int(rGlobalX[0]) if rGlobalX is Array else int(rGlobalX)
	var gy: int = int(rGlobalX[1]) if rGlobalX is Array else int(rGlobalY)
	var info := GlobalPositionToMapInfo(gx, gy)
	var lx: int = gx - _current_base_x if info.is_empty() else gx - int(info["base_x"])
	var ly: int = gy - _current_base_y if info.is_empty() else gy - int(info["base_y"])
	if rGlobalX is Array and (rGlobalX as Array).size() >= 2:
		rGlobalX[0] = lx
		rGlobalX[1] = ly
	return Vector2i(lx, ly)


# PythonBackground.cpp:399 CPythonBackground::LocalPositionToGlobalPosition
func LocalPositionToGlobalPosition(rLocalX: Variant, rLocalY: Variant = null) -> Vector2i:
	var lx: int = int(rLocalX[0]) if rLocalX is Array else int(rLocalX)
	var ly: int = int(rLocalX[1]) if rLocalX is Array else int(rLocalY)
	var gx: int = lx + _current_base_x
	var gy: int = ly + _current_base_y
	if rLocalX is Array and (rLocalX as Array).size() >= 2:
		rLocalX[0] = gx
		rLocalX[1] = gy
	return Vector2i(gx, gy)

# PythonBackground.cpp:415 CPythonBackground::LoadMap
func LoadMap(c_szMapPathName: String, x: float, y: float, z: float) -> bool:
	if not _atlas_loaded:
		_LoadAtlasInfo()
	_current_map_name = c_szMapPathName
	_map_ready = true
	_camera_pos = Vector3(x, y, z)
	for info_v in _map_infos:
		var info: Dictionary = info_v
		if str(info["name"]).to_lower() == c_szMapPathName.to_lower():
			_current_base_x = int(info["base_x"])
			_current_base_y = int(info["base_y"])
			_current_map_size = Vector2i(int(info["size_x"]), int(info["size_y"]))
			break
	if _map_outdoor != null and is_instance_valid(_map_outdoor) and _map_outdoor.has_method("load_map"):
		_map_outdoor.call("load_map", c_szMapPathName)
		if (x != 0.0 or y != 0.0) and _map_outdoor.has_method("preload_around"):
			_map_outdoor.call("preload_around", Vector3(x * 0.01, z * 0.01, y * 0.01))
	# PythonBackground.cpp:769 CPythonMiniMap::Instance().LoadAtlas()
	CPythonMiniMap.Instance().LoadAtlas()
	return true

# PythonBackground.cpp:465 CPythonBackground::Warp
func Warp(dwX: int, dwY: int) -> bool:
	var info := GlobalPositionToMapInfo(dwX, dwY)
	if info.is_empty():
		return false
	var local_x := float(dwX - int(info["base_x"]))
	var local_y := float(dwY - int(info["base_y"]))
	return LoadMap(str(info["name"]), local_x, local_y, 0.0)


# PythonBackground.cpp:155 CPythonBackground::Destroy
func Destroy() -> void:
	_current_map_name = ""
	_current_map_size = Vector2i.ZERO
	_current_base_x = 0
	_current_base_y = 0
	_map_ready = false
	if _map_outdoor != null and is_instance_valid(_map_outdoor) and _map_outdoor.has_method("clear_chunks"):
		_map_outdoor.call("clear_chunks")


func IsMapReady() -> bool:
	return _map_ready


func GetWarpMapName() -> String:
	return _current_map_name


func GetCurrentMapSize() -> Vector2i:
	return _current_map_size


# PythonBackground.cpp:200 CPythonBackground::IsSoftwareTilingEnable / ReserveSoftwareTilingEnable
func IsSoftwareTilingEnable() -> bool:
	return _software_tiling


func ReserveSoftwareTilingEnable(isEnable: bool) -> void:
	_software_tiling = isEnable


# PythonBackground.cpp:525 CPythonBackground::EnableSnowEnvironment / DisableSnowEnvironment
func EnableSnowEnvironment() -> void:
	_snow_enabled = true
	var settings := _Autoload("GameSettings")
	if settings != null:
		settings.set("snow_mode", true)
	if _skybox_env != null and is_instance_valid(_skybox_env) and _skybox_env.has_method("apply_settings"):
		_skybox_env.call("apply_settings")


func DisableSnowEnvironment() -> void:
	_snow_enabled = false
	var settings := _Autoload("GameSettings")
	if settings != null:
		settings.set("snow_mode", false)
	if _skybox_env != null and is_instance_valid(_skybox_env) and _skybox_env.has_method("apply_settings"):
		_skybox_env.call("apply_settings")


func IsSnowEnabled() -> bool:
	return _snow_enabled


# PythonBackground.cpp:560 CPythonBackground::RegisterEnvironmentData / GetEnvironmentData / ResetEnvironmentDataPtr
func RegisterEnvironmentData(iIndex: int, c_szFileName: String) -> bool:
	if c_szFileName.is_empty():
		return false
	_environments[iIndex] = {"file_name": c_szFileName}
	return true


func HasEnvironmentData(iIndex: int) -> bool:
	return _environments.has(iIndex)


func SetEnvironmentData(iIndex: int) -> bool:
	if not _environments.has(iIndex):
		return false
	_current_env_index = iIndex
	var path: String = str(_environments[iIndex]["file_name"])
	if _skybox_env != null and is_instance_valid(_skybox_env) and _skybox_env.has_method("load_msenv"):
		_skybox_env.call("load_msenv", path)
	return true


# PythonBackground.cpp:610 CPythonBackground::GetPickingPoint
func GetPickingPoint() -> Dictionary:
	var app_inst: CPythonApplication = CPythonApplication.Instance()
	var cam_wrap: Object = app_inst._GetCurrentCamera() if app_inst != null else null
	if cam_wrap != null and _map_outdoor != null and is_instance_valid(_map_outdoor):
		var cam: Camera3D = cam_wrap.get("camera") as Camera3D
		if cam != null and is_instance_valid(cam):
			var mp: Array = CWindowManager.Instance().GetMousePosition()
			var screen_pt := Vector2(float(mp[0]), float(mp[1]))
			var ro: Vector3 = cam.project_ray_origin(screen_pt)
			var rd: Vector3 = cam.project_ray_normal(screen_pt)
			# Ray-march terrain heightfield in Godot meters, convert hit to Metin2 world cm
			var prev_t: float = 0.0
			var prev_diff: float = 1.0
			var t: float = 1.0
			while t <= 200.0:
				var pt: Vector3 = ro + rd * t
				var m2_x: float = pt.x * 100.0
				var m2_py: float = pt.z * 100.0
				var h_cm: float = GetHeight(m2_x, m2_py)
				var diff: float = pt.y - (h_cm * 0.01)
				if diff <= 0.0:
					var frac: float = prev_diff / maxf(0.0001, prev_diff - diff)
					var hit_pt: Vector3 = ro + rd * lerpf(prev_t, t, clampf(frac, 0.0, 1.0))
					var hit_m2 := Vector3(hit_pt.x * 100.0, -hit_pt.z * 100.0, hit_pt.y * 100.0)
					_picking_point = hit_m2
					return {"ok": true, "pos": hit_m2}
				prev_t = t
				prev_diff = diff
				t += 1.0
			return {"ok": false, "pos": _picking_point}
	return {"ok": true, "pos": _picking_point}
func SetPickingPoint(pos: Vector3) -> void:
	_picking_point = pos


# Environment & lighting render brackets
func BeginEnvironment() -> void:
	pass


func EndEnvironment() -> void:
	pass


func SetCharacterDirLight() -> void:
	pass


func SetBackgroundDirLight() -> void:
	pass


# PythonBackground.cpp:645 CPythonBackground::Update
func Update(fCenterX: float, fCenterY: float, fCenterZ: float) -> void:
	_camera_pos = Vector3(fCenterX, fCenterY, fCenterZ)
	if _map_outdoor != null and is_instance_valid(_map_outdoor) and _map_outdoor.has_method("update_streaming"):
		_map_outdoor.call("update_streaming", Vector3(fCenterX * 0.01, fCenterZ * 0.01, fCenterY * 0.01))

func Render() -> void:
	pass


func RenderPCBlocker() -> void:
	pass


func RenderCollision() -> void:
	pass


func RenderSky() -> void:
	pass


func RenderCloud() -> void:
	pass


func RenderWater() -> void:
	pass


func RenderEffect() -> void:
	pass


func RenderBeforeLensFlare() -> void:
	pass


func RenderAfterLensFlare() -> void:
	pass


func RenderCharacterShadowToTexture() -> void:
	pass


# PythonBackground.cpp:740 CPythonBackground::GetHeight
func GetHeight(fx: float, fy: float) -> float:
	if _map_outdoor != null and is_instance_valid(_map_outdoor) and _map_outdoor.has_method("get_height"):
		# Metin2 pixel space (fx, fy) cm -> Godot (x, z) meters (+Z = +PixelY), height returned in meters -> cm
		return float(_map_outdoor.call("get_height", fx * 0.01, fy * 0.01)) * 100.0
	return 0.0

const ATTRIBUTE_BLOCK := 1


# MapManager.cpp:259 CMapManager::isAttrOn (delegated through CPythonBackground)
func isAttrOn(fx: float, fy: float, byAttr: int) -> bool:
	if _map_outdoor != null and is_instance_valid(_map_outdoor) and _map_outdoor.has_method("get_attr"):
		var attr: int = int(_map_outdoor.call("get_attr", fx * 0.01, fy * 0.01))
		return (attr & byAttr) != 0
	return false

# MapManager.cpp:270 CMapManager::IsWaterPixelPosition (delegated through CPythonBackground)
func IsWater(fx: float, fy: float) -> bool:
	if _map_outdoor != null and is_instance_valid(_map_outdoor) and _map_outdoor.has_method("is_water"):
		return bool(_map_outdoor.call("is_water", fx * 0.01, fy * 0.01))
	return false

# PythonBackground.cpp:770 CPythonBackground::SetShadowLevel
func SetShadowLevel(eLevel: int) -> void:
	_shadow_level = clampi(eLevel, SHADOW_NONE, SHADOW_ALL_MAX)
	var settings := _Autoload("GameSettings")
	if settings != null:
		settings.set("shadow_level", _shadow_level)


func GetShadowLevel() -> int:
	return _shadow_level


func GetRenderShadowTime() -> int:
	return _render_shadow_time


func GetShadowMapColor(_fx: float, _fy: float) -> int:
	return 0xFFFFFFFF


# PythonBackground.cpp:800 CPythonBackground::SetVisiblePart
func SetVisiblePart(ePart: int, isVisible: bool) -> bool:
	if ePart < 0 or ePart >= PART_NUM:
		return false
	_visible_parts[ePart] = isVisible
	if ePart == PART_TERRAIN and _map_outdoor != null and is_instance_valid(_map_outdoor):
		_map_outdoor.set("terrain_visible", isVisible)
	return true


func IsVisiblePart(ePart: int) -> bool:
	return bool(_visible_parts.get(ePart, true))


# PythonBackground.cpp:820 CPythonBackground::SetSplatLimit
func SetSplatLimit(iSplatNum: int) -> void:
	if iSplatNum >= 0:
		_splat_limit = iSplatNum


func GetSplatLimit() -> int:
	return _splat_limit


func GetRenderedSplatNum() -> Array:
	return [0, 0, 0.0, ""]


func GetRenderedGraphicThingInstanceNum() -> Array:
	return [0, 0]


# PythonBackground.cpp:855 CPythonBackground::SelectViewDistanceNum / SetViewDistanceSet / GetFarClip / GetDistanceSetInfo
func SelectViewDistanceNum(iNum: int) -> void:
	_view_distance_num = clampi(iNum, 0, NUM_DISTANCE_SET - 1)


func SetViewDistanceSet(iNum: int, fFarClip: float) -> void:
	if iNum < 0 or iNum >= NUM_DISTANCE_SET:
		return
	var dset: Dictionary = _view_distance_sets[iNum]
	dset["far_clip"] = fFarClip


func GetFarClip() -> float:
	var dset: Dictionary = _view_distance_sets[_view_distance_num]
	return float(dset["far_clip"])


func GetDistanceSetInfo() -> Array:
	var dset: Dictionary = _view_distance_sets[_view_distance_num]
	return [_view_distance_num, float(dset["start"]), float(dset["end"]), float(dset["far_clip"])]


func SetBGLoading(bBGLoading: bool) -> void:
	_bg_loading = bBGLoading


func SetTerrainRenderSort(eSort: int) -> void:
	_render_sort = eSort


func SetTransparentTree(bTransparent: bool) -> void:
	_transparent_tree = bTransparent


func SetXMaxTree(iGrade: int) -> void:
	_xmas_tree_grade = iGrade


func RegisterDungeonMapName(c_szMapName: String) -> void:
	_dungeon_map_names[c_szMapName.to_lower()] = true


func IsDungeonMap(c_szMapName: String) -> bool:
	return _dungeon_map_names.has(c_szMapName.to_lower())


func VisibleGuildArea() -> void:
	_guild_area_visible = true


func DisableGuildArea() -> void:
	_guild_area_visible = false


func IsGuildAreaVisible() -> bool:
	return _guild_area_visible
