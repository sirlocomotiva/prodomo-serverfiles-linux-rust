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
	_indexed_fly_data[dwIndex] = {
		"type": byType,
		"file_name": c_szFileName,
		"crc": _calc_crc32(c_szFileName),
	}
	return true


func HasIndexedFlyData(dwIndex: int) -> bool:
	return _indexed_fly_data.has(dwIndex)


func GetIndexedFlyData(dwIndex: int) -> Dictionary:
	return _indexed_fly_data.get(dwIndex, {})


# FlyingObjectManager.cpp:171 CFlyingManager::CreateIndexedFly
func CreateIndexedFly(iIndex: int, start_pos: Vector3, target_pos: Vector3, speed: float = 18.0) -> int:
	if not _indexed_fly_data.has(iIndex):
		return 0
	var info: Dictionary = _indexed_fly_data[iIndex]
	var inst_id := _next_instance_id
	_next_instance_id += 1
	var dist := maxf(0.1, start_pos.distance_to(target_pos))
	var duration := clampf(dist / maxf(1.0, speed), 0.05, 5.0)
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
		"alive": true,
	})
	if _effect_node != null and is_instance_valid(_effect_node) and _effect_node.has_method("spawn_projectile"):
		var s_m := Vector3(start_pos.x * 0.01, start_pos.z * 0.01, -start_pos.y * 0.01)
		var t_m := Vector3(target_pos.x * 0.01, target_pos.z * 0.01, -target_pos.y * 0.01)
		_effect_node.call("spawn_projectile", s_m, t_m, Color(1.0, 0.85, 0.35, 1.0), speed)
	return inst_id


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
		inst["pos"] = sp.lerp(tp, t)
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
