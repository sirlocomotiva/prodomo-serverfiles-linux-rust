# Port of CPythonCubeRenewal (client/source/UserInterface/PythonCubeRenewal.h/.cpp)
class_name CPythonCubeRenewal
extends RefCounted

static var _instance: CPythonCubeRenewal
static var _network_stream_override: Object = null

var cube_renewal_list: Array = []
var m_CubeRenewalHandler: Object = null


static func Instance() -> CPythonCubeRenewal:
	if _instance == null:
		_instance = CPythonCubeRenewal.new()
	return _instance


static func _get_network_stream() -> Object:
	if _network_stream_override != null:
		return _network_stream_override
	var scr: Variant = ResourceLoader.load("res://engine/userinterface/c_python_network_stream.gd")
	if scr != null and scr.has_method("Instance"):
		return scr.call("Instance")
	return null


# PythonCubeRenewal.cpp:7 CPythonCubeRenewal::CPythonCubeRenewal
func _init() -> void:
	m_CubeRenewalHandler = null
	ClearList()


# PythonCubeRenewal.cpp:19 CPythonCubeRenewal::LoadingList
func LoadingList() -> void:
	if m_CubeRenewalHandler != null and m_CubeRenewalHandler.has_method("BINARY_CUBE_RENEWAL_LOADING"):
		m_CubeRenewalHandler.call("BINARY_CUBE_RENEWAL_LOADING")


# PythonCubeRenewal.cpp:25 CPythonCubeRenewal::ClearList
func ClearList() -> void:
	cube_renewal_list.clear()


# PythonCubeRenewal.cpp:30 CPythonCubeRenewal::ReceiveList
func ReceiveList(info: Dictionary) -> void:
	cube_renewal_list.append(info)


# PythonCubeRenewal.cpp:35 CPythonCubeRenewal::GetCountList
func GetCountList() -> int:
	return cube_renewal_list.size()


# PythonCubeRenewal.cpp:40 CPythonCubeRenewal::GetList
func GetList() -> Array:
	return cube_renewal_list


# PythonCubeRenewal.h:24 CPythonCubeRenewal::SetCubeRenewalHandler
func SetCubeRenewalHandler(handler: Object) -> void:
	m_CubeRenewalHandler = handler
