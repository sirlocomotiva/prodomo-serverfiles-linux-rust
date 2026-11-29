# Port of CPythonChangeLook (client/source/UserInterface/PythonChangeLook.h/.cpp, ENABLE_CHANGELOOK_SYSTEM)
class_name CPythonChangeLook
extends RefCounted

const CL_WINDOW_MAX_MATERIALS := 3

static var _instance: CPythonChangeLook
static var _network_stream_override: Object = null

var dwCost: int = 0
var m_vMaterials: Array = []


static func Instance() -> CPythonChangeLook:
	if _instance == null:
		_instance = CPythonChangeLook.new()
	return _instance


static func _get_network_stream() -> Object:
	if _network_stream_override != null:
		return _network_stream_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_network_stream.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


# PythonChangeLook.cpp:7 CPythonChangeLook::CPythonChangeLook
func _init() -> void:
	Clear()


# PythonChangeLook.cpp:17 CPythonChangeLook::Clear
func Clear() -> void:
	dwCost = 0
	m_vMaterials.clear()
	for _i in range(CL_WINDOW_MAX_MATERIALS):
		m_vMaterials.append({"bHere": 0, "wCell": 0})


# PythonChangeLook.cpp:32 CPythonChangeLook::AddMaterial
func AddMaterial(bPos: int, wCell: int) -> void:
	if bPos < 0 or bPos >= CL_WINDOW_MAX_MATERIALS:
		return
	m_vMaterials[bPos] = {"bHere": 1, "wCell": wCell}


# PythonChangeLook.cpp:44 CPythonChangeLook::RemoveMaterial
func RemoveMaterial(bPos: int) -> void:
	if bPos < 0 or bPos >= CL_WINDOW_MAX_MATERIALS:
		return
	m_vMaterials[bPos] = {"bHere": 0, "wCell": 0}


# PythonChangeLook.cpp:56 CPythonChangeLook::RemoveAllMaterials
func RemoveAllMaterials() -> void:
	for bPos in range(CL_WINDOW_MAX_MATERIALS):
		m_vMaterials[bPos] = {"bHere": 0, "wCell": 0}


# PythonChangeLook.h:20 CPythonChangeLook::GetCost
func GetCost() -> int:
	return dwCost


# PythonChangeLook.h:21 CPythonChangeLook::SetCost
func SetCost(dwCostR: int) -> void:
	dwCost = dwCostR


# PythonChangeLook.cpp:68 CPythonChangeLook::GetAttachedItem
func GetAttachedItem(bPos: int) -> Array:
	if bPos < 0 or bPos >= CL_WINDOW_MAX_MATERIALS:
		return [false, 0, 0]
	var mat: Dictionary = m_vMaterials[bPos]
	return [true, int(mat["bHere"]), int(mat["wCell"])]
