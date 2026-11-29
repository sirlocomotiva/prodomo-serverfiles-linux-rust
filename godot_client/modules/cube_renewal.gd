## Port of the "cube_renewal" module (source/UserInterface/PythonCubeRenewal.cpp:119).
class_name cube_renewal
extends cube_renewal_constants


# PythonCubeRenewal.cpp:45 GetCountCubeRenewalList
static func CountDates() -> int:
	return CPythonCubeRenewal.Instance().GetCountList()


# PythonCubeRenewal.cpp:50 GetCubeRenewalDates
static func GetDates(index: int) -> Array:
	var cr_list: Array = CPythonCubeRenewal.Instance().GetList()
	if index < 0 or index >= cr_list.size():
		return [0, 0, false, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, "None"]
	var item: Dictionary = cr_list[index]
	return [
		int(item.get("vnum_reward", 0)),
		int(item.get("count_reward", 0)),
		bool(item.get("item_reward_stackable", false)),
		int(item.get("vnum_material_1", 0)),
		int(item.get("count_material_1", 0)),
		int(item.get("vnum_material_2", 0)),
		int(item.get("count_material_2", 0)),
		int(item.get("vnum_material_3", 0)),
		int(item.get("count_material_3", 0)),
		int(item.get("vnum_material_4", 0)),
		int(item.get("count_material_4", 0)),
		int(item.get("vnum_material_5", 0)),
		int(item.get("count_material_5", 0)),
		int(item.get("gold", 0)),
		int(item.get("percent", 0)),
		str(item.get("category", "None")),
	]


# PythonCubeRenewal.cpp:82 SetCubeRenewalHandler
static func SetCubeRenewalHandler(poEventHandler: Object) -> void:
	# Defect: PythonCubeRenewal.cpp:89 omitted return Py_BuildNone().
	CPythonCubeRenewal.Instance().SetCubeRenewalHandler(poEventHandler)


# PythonCubeRenewal.cpp:91 CubeRenewalMakeItem
static func CubeRenewalMakeItem(index_craft: int, count_item: int, index_item_improve: int) -> void:
	var net_stream: Object = CPythonCubeRenewal._get_network_stream()
	if net_stream != null and net_stream.has_method("CubeRenewalMakeItem"):
		net_stream.call("CubeRenewalMakeItem", index_craft, count_item, index_item_improve)


# PythonCubeRenewal.cpp:110 CubeRenewalClose
static func CubeRenewalClose() -> void:
	var net_stream: Object = CPythonCubeRenewal._get_network_stream()
	if net_stream != null and net_stream.has_method("CubeRenewalClose"):
		net_stream.call("CubeRenewalClose")
