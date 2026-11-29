# Port of CPythonSash (client/source/UserInterface/PythonSash.h/.cpp, ENABLE_SASH_SYSTEM)
class_name CPythonSash
extends RefCounted

const SASH_WINDOW_MAX_MATERIALS := 2

static var _instance: CPythonSash
static var _network_stream_override: Object = null

var dwPrice: int = 0
var m_vSashResult: Dictionary = {"dwItemVnum": 0, "dwMinAbs": 0, "dwMaxAbs": 0}
var m_vSashMaterials: Array = []


static func Instance() -> CPythonSash:
	if _instance == null:
		_instance = CPythonSash.new()
	return _instance


static func _get_network_stream() -> Object:
	if _network_stream_override != null:
		return _network_stream_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_network_stream.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


# PythonSash.cpp:7 CPythonSash::CPythonSash
func _init() -> void:
	Clear()


# PythonSash.cpp:17 CPythonSash::Clear
func Clear() -> void:
	dwPrice = 0
	m_vSashResult = {"dwItemVnum": 0, "dwMinAbs": 0, "dwMaxAbs": 0}
	m_vSashMaterials.clear()
	for _i in range(SASH_WINDOW_MAX_MATERIALS):
		m_vSashMaterials.append({"bHere": 0, "wCell": 0})


# PythonSash.cpp:34 CPythonSash::AddMaterial
func AddMaterial(dwRefPrice: int, bPos: int, wCell: int) -> void:
	if bPos < 0 or bPos >= SASH_WINDOW_MAX_MATERIALS:
		return
	if bPos == 0:
		dwPrice = dwRefPrice
	m_vSashMaterials[bPos] = {"bHere": 1, "wCell": wCell}


# PythonSash.cpp:48 CPythonSash::AddResult
func AddResult(dwItemVnum: int, dwMinAbs: int, dwMaxAbs: int) -> void:
	m_vSashResult = {"dwItemVnum": dwItemVnum, "dwMinAbs": dwMinAbs, "dwMaxAbs": dwMaxAbs}


# PythonSash.cpp:57 CPythonSash::RemoveMaterial
func RemoveMaterial(dwRefPrice: int, bPos: int) -> void:
	if bPos < 0 or bPos >= SASH_WINDOW_MAX_MATERIALS:
		return
	if bPos == 1:
		dwPrice = dwRefPrice
	m_vSashMaterials[bPos] = {"bHere": 0, "wCell": 0}


# PythonSash.h:20 CPythonSash::GetPrice
func GetPrice() -> int:
	return dwPrice


# PythonSash.cpp:71 CPythonSash::GetAttachedItem
func GetAttachedItem(bPos: int) -> Array:
	if bPos < 0 or bPos >= SASH_WINDOW_MAX_MATERIALS:
		return [false, 0, 0]
	var mat: Dictionary = m_vSashMaterials[bPos]
	return [true, int(mat["bHere"]), int(mat["wCell"])]


# PythonSash.cpp:81 CPythonSash::GetResultItem
func GetResultItem() -> Array:
	return [
		int(m_vSashResult["dwItemVnum"]),
		int(m_vSashResult["dwMinAbs"]),
		int(m_vSashResult["dwMaxAbs"]),
	]
