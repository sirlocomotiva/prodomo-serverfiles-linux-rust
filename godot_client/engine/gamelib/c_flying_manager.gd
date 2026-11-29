## Port of CFlyingManager (client/source/GameLib/FlyingObjectManager.cpp & FlyingInstance.cpp).
class_name CFlyingManager
extends RefCounted

const INDEX_FLY_TYPE_NORMAL := 0
const INDEX_FLY_TYPE_FIRE_CRACKER := 1
const INDEX_FLY_TYPE_AUTO_FIRE := 2

static var _instance: CFlyingManager = null

var _indexed_fly_data: Dictionary = {} # index -> { "type": int, "file_name": String, "crc": int }
var _flying_instances: Array = [] # Array[Dictionary]
var _next_instance_id: int = 1
var _map_manager: Variant = null
var _effect_node: Node3D = null
var _msf_data_map: Dictionary = {} # lower_path -> parsed CFlyingData Dictionary


static func Instance() -> CFlyingManager:
	if _instance == null:
		_instance = CFlyingManager.new()
	return _instance


func AttachEffectNode(node: Node3D) -> void:
	_effect_node = node


# FlyingObjectManager.cpp:15 CFlyingManager::Destroy
func Destroy() -> void:
	DeleteAllInstances()
	_indexed_fly_data.clear()
	_msf_data_map.clear()
	_map_manager = null


# FlyingObjectManager.cpp:36 CFlyingManager::DeleteAllInstances
func DeleteAllInstances() -> void:
	_flying_instances.clear()


# FlyingObjectManager.cpp:47 CFlyingManager::SetMapManagerPtr
func SetMapManagerPtr(pMapManager: Variant) -> void:
	_map_manager = pMapManager


# FlyingObjectManager.cpp:253 CFlyingManager::RegisterIndexedFlyData
func RegisterIndexedFlyData(dwIndex: int, byType: int, c_szFileName: String) -> bool:
	if byType >= 3 or byType < 0:
		return false
	if c_szFileName.is_empty():
		return false
	var msf_data: Dictionary = _load_or_cache_msf(c_szFileName)
	_indexed_fly_data[dwIndex] = {
		"type": byType,
		"file_name": c_szFileName,
		"crc": _calc_crc32(c_szFileName),
		"msf": msf_data,
	}
	return true


func RegisterFlyDataText(dwIndex: int, byType: int, c_szFileName: String, msf_text: String) -> bool:
	if byType >= 3 or byType < 0:
		return false
	var parsed: Dictionary = parse_msf_text(msf_text)
	if not c_szFileName.is_empty():
		_msf_data_map[c_szFileName.to_lower().replace("\\", "/")] = parsed
	_indexed_fly_data[dwIndex] = {
		"type": byType,
		"file_name": c_szFileName,
		"crc": _calc_crc32(c_szFileName),
		"msf": parsed,
	}
	return true


func HasIndexedFlyData(dwIndex: int) -> bool:
	return _indexed_fly_data.has(dwIndex)


func GetIndexedFlyData(dwIndex: int) -> Dictionary:
	return _indexed_fly_data.get(dwIndex, {})


func GetFlyData(dwIndex: int) -> Dictionary:
	if not _indexed_fly_data.has(dwIndex):
		return {}
	var info: Dictionary = _indexed_fly_data[dwIndex]
	var msf: Variant = info.get("msf", {})
	return msf as Dictionary if msf is Dictionary else {}


# FlyingData.cpp:113 CFlyingData::LoadScriptFile
static func parse_msf_text(text: String) -> Dictionary:
	if text.strip_edges().is_empty():
		return {}
	var loader := TextFileLoader.new()
	loader.parse_text(text)
	var r: TextFileLoader.GroupNode = loader.root
	if r == null:
		return {}

	var init_speed: float = r.get_float("initspeed", -1.0)
	if init_speed < 0.0:
		init_speed = r.get_float("initialvelocity", 200.0)
	var gravity: float = r.get_float("gravity", 0.0)
	var homing_flag: bool = r.get_bool("homingflag", false)
	var homing_start_time: float = r.get_float("homingstarttime", 0.0)
	var homing_max_angle: float = r.get_float("homingmaxangle", 3.0)
	var piercing_size: int = r.get_int("piercingsize", -1)
	if piercing_size < 0:
		piercing_size = r.get_int("piercecount", 0)
	var bomb_range: float = r.get_float("bombrange", 10.0)
	var bomb_effect: String = r.get_string("bombeffectfilename", "")
	if bomb_effect.is_empty():
		bomb_effect = r.get_string("bombeffect", "")
	var fly_effect: String = r.get_string("flyeffectfilename", "")
	var trail_type: int = r.get_int("trailtype", -1)
	var fly_range: float = r.get_float("range", 500.0)
	var cone_angle: float = r.get_float("coneangle", 0.0)
	var roll_angle: float = r.get_float("rollangle", 0.0)
	var spreading_flag: bool = r.get_bool("spreadingflag", false)
	var maintain_parallel: bool = r.get_bool("maintainparallelflag", false)
	var hit_bg: bool = r.get_bool("hitonbackground", false)
	var hit_other_mob: bool = r.get_bool("hitonanothermonster", false)
	var col_radius: float = r.get_float("collisionsphereradius", 0.0)
	var accel: Vector3 = r.get_vec3("acceleration", Vector3.ZERO)
	var ang_vel: Vector3 = r.get_vec3("angularvelocity", Vector3.ZERO)

	var attach_list: Array[Dictionary] = []
	for child in r.children:
		if child.name == "attachdata" or child.name.begins_with("attachdata"):
			var ad: Dictionary = {
				"type": child.get_int("type", child.get_int("flyattachtype", 0)),
				"fly_type": child.get_int("flytype", child.get_int("flyattachobjecttype", 0)),
				"attach_file": child.get_string("attachfile", ""),
				"tail_flag": child.get_bool("tailflag", false),
				"tail_color": child.get_int("tailcolor", 0xFFFFFFFF),
				"tail_length": child.get_float("taillength", 1.0),
				"tail_size": child.get_float("tailsize", 10.0),
				"tail_shape_rect": child.get_bool("tailshaperect", false),
				"roll": child.get_float("roll", 0.0),
				"distance": child.get_float("distance", 0.0),
				"period": child.get_float("period", 1.0),
				"amplitude": child.get_float("amplitude", 0.0),
			}
			attach_list.append(ad)
			if fly_effect.is_empty() and not str(ad["attach_file"]).is_empty():
				fly_effect = str(ad["attach_file"])
			if trail_type < 0:
				if bool(ad["tail_flag"]):
					trail_type = maxi(1, int(ad["fly_type"]))
				else:
					trail_type = int(ad["fly_type"])

	if trail_type < 0:
		trail_type = 0

	return {
		"init_speed": init_speed,
		"gravity": gravity,
		"homing_flag": homing_flag,
		"homing_start_time": homing_start_time,
		"homing_max_angle": homing_max_angle,
		"piercing_size": piercing_size,
		"bomb_range": bomb_range,
		"bomb_effect_file_name": bomb_effect,
		"fly_effect_file_name": fly_effect,
		"trail_type": trail_type,
		"range": fly_range,
		"cone_angle": cone_angle,
		"roll_angle": roll_angle,
		"spreading_flag": spreading_flag,
		"maintain_parallel": maintain_parallel,
		"hit_on_background": hit_bg,
		"hit_on_another_monster": hit_other_mob,
		"collision_sphere_radius": col_radius,
		"acceleration": accel,
		"angular_velocity": ang_vel,
		"attach_data": attach_list,
	}

func _load_or_cache_msf(c_szFileName: String) -> Dictionary:
	var norm: String = c_szFileName.strip_edges().replace("\\", "/").to_lower()
	if _msf_data_map.has(norm):
		return _msf_data_map[norm]
	var tree := Engine.get_main_loop() as SceneTree
	var vfs: Node = tree.root.get_node_or_null("VFS") if tree != null and tree.root != null else null
	if vfs != null and vfs.has_method("read_text"):
		var txt: String = str(vfs.call("read_text", c_szFileName))
		if not txt.is_empty():
			var parsed: Dictionary = parse_msf_text(txt)
			_msf_data_map[norm] = parsed
			return parsed
	return {}


# FlyingObjectManager.cpp:171 CFlyingManager::CreateIndexedFly
static func _ResolveFlyPos(arg: Variant) -> Vector3:
	if arg is Vector3:
		return arg as Vector3
	if arg is Object and (arg as Object).has_method("NEW_GetPixelPosition"):
		return (arg as Object).call("NEW_GetPixelPosition") as Vector3
	return Vector3.ZERO


func CreateIndexedFly(iIndex: int, start_arg: Variant, target_arg: Variant, speed: float = -1.0) -> int:
	if not _indexed_fly_data.has(iIndex):
		return 0
	var start_pos: Vector3 = _ResolveFlyPos(start_arg)
	var target_pos: Vector3 = _ResolveFlyPos(target_arg)
	var info: Dictionary = _indexed_fly_data[iIndex]
	var msf: Dictionary = info.get("msf", {})
	var eff_speed: float = speed
	if eff_speed < 0.0:
		if not msf.is_empty() and float(msf.get("init_speed", 0.0)) > 0.0:
			eff_speed = float(msf["init_speed"])
		else:
			eff_speed = 18.0
	var inst_id := _next_instance_id
	_next_instance_id += 1
	var dist := maxf(0.1, start_pos.distance_to(target_pos))
	var duration := clampf(dist / maxf(1.0, eff_speed), 0.05, 5.0)
	var gravity: float = float(msf.get("gravity", 0.0))
	var homing_flag: bool = bool(msf.get("homing_flag", false))
	var homing_start: float = float(msf.get("homing_start_time", 0.0))
	var homing_max_angle: float = float(msf.get("homing_max_angle", 3.0))
	var piercing_size: int = int(msf.get("piercing_size", 0))
	var bomb_range: float = float(msf.get("bomb_range", 10.0))
	var bomb_effect: String = str(msf.get("bomb_effect_file_name", ""))
	var fly_effect: String = str(msf.get("fly_effect_file_name", ""))
	var trail_type: int = int(msf.get("trail_type", 0))

	_flying_instances.append({
		"id": inst_id,
		"index": iIndex,
		"type": int(info["type"]),
		"file_name": str(info["file_name"]),
		"start_pos": start_pos,
		"target_pos": target_pos,
		"pos": start_pos,
		"elapsed": 0.0,
		"duration": duration,
		"speed": eff_speed,
		"gravity": gravity,
		"homing_flag": homing_flag,
		"homing_start_time": homing_start,
		"homing_max_angle": homing_max_angle,
		"piercing_size": piercing_size,
		"bomb_range": bomb_range,
		"bomb_effect_file_name": bomb_effect,
		"fly_effect_file_name": fly_effect,
		"trail_type": trail_type,
		"alive": true,
	})
	if _effect_node != null and is_instance_valid(_effect_node):
		var s_m := Vector3(start_pos.x * 0.01, start_pos.z * 0.01, start_pos.y * 0.01)
		var t_m := Vector3(target_pos.x * 0.01, target_pos.z * 0.01, target_pos.y * 0.01)
		if not msf.is_empty() and _effect_node.has_method("spawn_projectile_with_msf_data"):
			_effect_node.call("spawn_projectile_with_msf_data", msf, s_m, t_m, Callable(), null, Color(1.0, 0.85, 0.35, 1.0))
		elif _effect_node.has_method("spawn_projectile"):
			var speed_m: float = eff_speed * 0.01 if eff_speed > 60.0 else eff_speed
			_effect_node.call("spawn_projectile", s_m, t_m, Color(1.0, 0.85, 0.35, 1.0), speed_m)
	return inst_id


func GetInstanceInfo(inst_id: int) -> Dictionary:
	for inst_v in _flying_instances:
		var inst: Dictionary = inst_v
		if int(inst.get("id", 0)) == inst_id:
			return inst
	return {}

func GetInstanceCount() -> int:
	return _flying_instances.size()


# FlyingObjectManager.cpp:200 CFlyingManager::Update
func Update(delta: float = 0.016) -> void:
	for i in range(_flying_instances.size() - 1, -1, -1):
		var inst: Dictionary = _flying_instances[i]
		var elapsed: float = float(inst["elapsed"]) + delta
		inst["elapsed"] = elapsed
		var dur: float = float(inst["duration"])
		var t: float = clampf(elapsed / maxf(0.001, dur), 0.0, 1.0)
		var sp: Vector3 = inst["start_pos"]
		var tp: Vector3 = inst["target_pos"]
		var pos: Vector3 = sp.lerp(tp, t)
		var grav: float = float(inst.get("gravity", 0.0))
		if absf(grav) > 1e-4:
			# Ballistic vertical arc in Metin2 Z-up coordinates
			pos.z += sin(t * PI) * clampf(absf(grav) * 0.05, 0.0, 150.0)
		inst["pos"] = pos
		if t >= 1.0:
			inst["alive"] = false
			_flying_instances.remove_at(i)

# FlyingObjectManager.cpp:225 CFlyingManager::Render
func Render() -> void:
	# 3D projectile nodes are rendered by Godot's scene tree when _effect_node is attached.
	pass


static func _calc_crc32(s: String) -> int:
	var bytes := s.to_lower().to_utf8_buffer()
	var crc: int = 0xFFFFFFFF
	for b in bytes:
		crc ^= b
		for _bit in range(8):
			if (crc & 1) != 0:
				crc = (crc >> 1) ^ 0xEDB88320
			else:
				crc >>= 1
	return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF
