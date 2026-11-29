## Port of CEffectManager (client/source/EffectLib/EffectManager.cpp).
## Bridges onto scripts/effects/effect_manager.gd (EffectManager 3D node) when attached.
class_name CEffectManager
extends RefCounted

static var _instance: CEffectManager = null

var _effect_data_map: Dictionary = {}      # crc32 (int) -> { "file_name": String, "crc": int }
var _effect_instance_map: Dictionary = {}  # instance_id (int) -> Dictionary
var _selected_instance_id: int = 0
var _next_instance_id: int = 1
var _effect_node: Node3D = null            # Optional attached scripts/effects/effect_manager.gd


static func Instance() -> CEffectManager:
	if _instance == null:
		_instance = CEffectManager.new()
	return _instance


func AttachEffectNode(node: Node3D) -> void:
	_effect_node = node


# EffectManager.cpp:28 CEffectManager::Destroy
func Destroy() -> void:
	if _effect_node != null and is_instance_valid(_effect_node) and _effect_node.has_method("clear_all"):
		_effect_node.call("clear_all")
	_effect_instance_map.clear()
	_effect_data_map.clear()
	_selected_instance_id = 0


# EffectManager.cpp:228 CEffectManager::RegisterEffect
func RegisterEffect(c_szFileName: String, isExistDelete: bool = false, isNeedCache: bool = false) -> bool:
	if c_szFileName.is_empty():
		return false
	var crc := GetCaseCRC32(c_szFileName)
	if _effect_data_map.has(crc) and not isExistDelete:
		return true
	_effect_data_map[crc] = {
		"file_name": c_szFileName,
		"crc": crc,
		"cached": isNeedCache,
	}
	return true


# EffectManager.cpp:277 CEffectManager::RegisterEffect2
func RegisterEffect2(c_szFileName: String, isNeedCache: bool = false) -> int:
	if c_szFileName.is_empty():
		return 0
	var crc := GetCaseCRC32(c_szFileName)
	RegisterEffect(c_szFileName, false, isNeedCache)
	return crc


func IsRegistered(c_szFileName: String) -> bool:
	return _effect_data_map.has(GetCaseCRC32(c_szFileName))


# EffectManager.cpp:358 CEffectManager::CreateEffect (by name or CRC)
func CreateEffect(effect_key: Variant, v3Position: Vector3 = Vector3.ZERO, v3Rotation: Vector3 = Vector3.ZERO) -> int:
	return CreateEffectWithScale(effect_key, v3Position, v3Rotation, 1.0)


# EffectManager.cpp:397 CEffectManager::CreateEffectWithScale
func CreateEffectWithScale(effect_key: Variant, v3Position: Vector3 = Vector3.ZERO, v3Rotation: Vector3 = Vector3.ZERO, fParticleScale: Variant = 1.0) -> int:
	var crc: int = 0
	var file_name: String = ""
	if effect_key is String:
		file_name = effect_key
		crc = GetCaseCRC32(file_name)
		if not _effect_data_map.has(crc):
			RegisterEffect(file_name)
	else:
		crc = int(effect_key)
		if not _effect_data_map.has(crc):
			return 0
		file_name = str(_effect_data_map[crc]["file_name"])

	var scale_vec := Vector3.ONE
	if fParticleScale is Vector3:
		scale_vec = fParticleScale as Vector3
	else:
		var s: float = maxf(0.05, float(fParticleScale))
		scale_vec = Vector3(s, s, s)

	var idx := _next_instance_id
	_next_instance_id += 1

	var node3d: Node3D = null
	if _effect_node != null and is_instance_valid(_effect_node) and _effect_node.has_method("spawn_mse_effect"):
		var world_pos := Vector3(v3Position.x * 0.01, v3Position.z * 0.01, -v3Position.y * 0.01)
		var rot_rad: float = deg_to_rad(v3Rotation.z)
		node3d = _effect_node.call("spawn_mse_effect", file_name, world_pos, 1.8, null, rot_rad, Vector3.ZERO, scale_vec) as Node3D

	_effect_instance_map[idx] = {
		"id": idx,
		"crc": crc,
		"file_name": file_name,
		"position": v3Position,
		"rotation": v3Rotation,
		"scale": scale_vec,
		"visible": true,
		"alive": true,
		"node": node3d,
		"actor": null,
		"bone_name": "",
		"attach_node": null,
	}
	return idx


# EffectManager.cpp:397 + ActorInstanceAttach.cpp: attaches an effect by name or CRC onto a 3D ActorInstance (optionally to a named bone anchor).
func AttachEffectByInstance(effect_key: Variant, actor: Node3D, bone_name: String = "", local_offset: Vector3 = Vector3.ZERO, fScale: Variant = 1.0, looping: bool = false) -> int:
	var crc: int = 0
	var file_name: String = ""
	if effect_key is String:
		file_name = effect_key
		crc = GetCaseCRC32(file_name)
		if not _effect_data_map.has(crc):
			RegisterEffect(file_name)
	else:
		crc = int(effect_key)
		if not _effect_data_map.has(crc):
			return 0
		file_name = str(_effect_data_map[crc]["file_name"])

	var scale_vec := Vector3.ONE
	var p_scale: float = 1.0
	if fScale is Vector3:
		scale_vec = fScale as Vector3
		p_scale = (scale_vec.x + scale_vec.y + scale_vec.z) / 3.0
	else:
		p_scale = maxf(0.05, float(fScale))
		scale_vec = Vector3(p_scale, p_scale, p_scale)

	var attach_parent: Node3D = null
	if actor != null and is_instance_valid(actor):
		if not bone_name.is_empty() and actor.has_method("find_or_create_effect_anchor"):
			attach_parent = actor.call("find_or_create_effect_anchor", bone_name) as Node3D
		if attach_parent == null:
			attach_parent = actor

	var idx := _next_instance_id
	_next_instance_id += 1

	var node3d: Node3D = null
	if _effect_node != null and is_instance_valid(_effect_node) and attach_parent != null:
		if looping and _effect_node.has_method("spawn_attached_mse_loop"):
			node3d = _effect_node.call("spawn_attached_mse_loop", file_name, attach_parent, scale_vec, p_scale) as Node3D
			if node3d != null and local_offset != Vector3.ZERO:
				node3d.position = local_offset
		elif _effect_node.has_method("spawn_mse_effect"):
			node3d = _effect_node.call("spawn_mse_effect", file_name, attach_parent.global_position, 1.8, attach_parent, 0.0, local_offset, scale_vec) as Node3D

	_effect_instance_map[idx] = {
		"id": idx,
		"crc": crc,
		"file_name": file_name,
		"position": attach_parent.global_position if attach_parent != null else Vector3.ZERO,
		"rotation": Vector3.ZERO,
		"scale": scale_vec,
		"visible": true,
		"alive": true,
		"node": node3d,
		"actor": actor,
		"bone_name": bone_name,
		"attach_node": attach_parent,
		"looping": looping,
	}
	return idx


# EffectManager.cpp:470 CEffectManager::DestroyEffectInstance
func DestroyEffectInstance(dwInstanceIndex: int) -> bool:
	if not _effect_instance_map.has(dwInstanceIndex):
		return false
	var inst: Dictionary = _effect_instance_map[dwInstanceIndex]
	var n: Variant = inst.get("node", null)
	if n is Node and is_instance_valid(n):
		(n as Node).queue_free()
	_effect_instance_map.erase(dwInstanceIndex)
	if _selected_instance_id == dwInstanceIndex:
		_selected_instance_id = 0
	return true


# EffectManager.cpp:489 CEffectManager::SelectEffectInstance
func SelectEffectInstance(dwInstanceIndex: int) -> bool:
	if not _effect_instance_map.has(dwInstanceIndex):
		_selected_instance_id = 0
		return false
	_selected_instance_id = dwInstanceIndex
	return true


# EffectManager.cpp:504 CEffectManager::SetEffectInstancePosition
func SetEffectInstancePosition(v3Position: Vector3) -> void:
	if not _effect_instance_map.has(_selected_instance_id):
		return
	var inst: Dictionary = _effect_instance_map[_selected_instance_id]
	inst["position"] = v3Position
	var n: Variant = inst.get("node", null)
	if n is Node3D and is_instance_valid(n):
		(n as Node3D).global_position = Vector3(v3Position.x * 0.01, v3Position.z * 0.01, -v3Position.y * 0.01)


func GetEffectInstancePosition(dwInstanceIndex: int) -> Vector3:
	if not _effect_instance_map.has(dwInstanceIndex):
		return Vector3.ZERO
	return _effect_instance_map[dwInstanceIndex]["position"]


func SetEffectInstanceScale(v3Scale: Vector3) -> void:
	if not _effect_instance_map.has(_selected_instance_id):
		return
	var inst: Dictionary = _effect_instance_map[_selected_instance_id]
	inst["scale"] = v3Scale
	var n: Variant = inst.get("node", null)
	if n is Node3D and is_instance_valid(n):
		(n as Node3D).scale = v3Scale


func GetEffectInstanceScale(dwInstanceIndex: int) -> Vector3:
	if not _effect_instance_map.has(dwInstanceIndex):
		return Vector3.ONE
	return _effect_instance_map[dwInstanceIndex].get("scale", Vector3.ONE)


func GetEffectInstanceInfo(dwInstanceIndex: int) -> Dictionary:
	return _effect_instance_map.get(dwInstanceIndex, {})


func GetEffectInstanceCount() -> int:
	return _effect_instance_map.size()


# EffectManager.cpp:100 CEffectManager::Update
func Update() -> void:
	var to_remove: Array[int] = []
	for k in _effect_instance_map.keys():
		var inst: Dictionary = _effect_instance_map[k]
		if not bool(inst.get("alive", true)):
			to_remove.append(int(k))
	for id in to_remove:
		DestroyEffectInstance(id)


# EffectManager.cpp:142 CEffectManager::Render
func Render() -> void:
	# 3D effect nodes are rendered by Godot's scene tree when _effect_node is attached.
	pass


static func GetCaseCRC32(c_szName: String) -> int:
	var bytes := c_szName.to_lower().replace("\\", "/").to_utf8_buffer()
	var crc: int = 0xFFFFFFFF
	for b in bytes:
		crc ^= b
		for _bit in range(8):
			if (crc & 1) != 0:
				crc = (crc >> 1) ^ 0xEDB88320
			else:
				crc >>= 1
	return (crc ^ 0xFFFFFFFF) & 0xFFFFFFFF
