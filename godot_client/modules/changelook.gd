## Port of the "changelook" module (source/UserInterface/PythonChangeLook.cpp:152, ENABLE_CHANGELOOK_SYSTEM).
class_name changelook
extends changelook_constants


# PythonChangeLook.cpp:78 SendClCloseRequest
static func SendCloseRequest() -> void:
	var net_stream: Object = CPythonChangeLook._get_network_stream()
	if net_stream != null and net_stream.has_method("SendClClosePacket"):
		net_stream.call("SendClClosePacket")


# PythonChangeLook.cpp:85 SendClAdd
static func Add(window_type: int, cell: int, bPos: int) -> void:
	var net_stream: Object = CPythonChangeLook._get_network_stream()
	if net_stream != null and net_stream.has_method("SendClAddPacket"):
		net_stream.call("SendClAddPacket", {"window_type": window_type, "cell": cell}, bPos)


# PythonChangeLook.cpp:101 SendClRemove
static func Remove(bPos: int) -> void:
	var net_stream: Object = CPythonChangeLook._get_network_stream()
	if net_stream != null and net_stream.has_method("SendClRemovePacket"):
		net_stream.call("SendClRemovePacket", bPos)


# PythonChangeLook.cpp:112 GetClCost
static func GetCost() -> int:
	return CPythonChangeLook.Instance().GetCost()


# PythonChangeLook.cpp:117 GetClAttachedItem
static func GetAttachedItem(bPos: int) -> Array:
	var res: Array = CPythonChangeLook.Instance().GetAttachedItem(bPos)
	if not bool(res[0]):
		return [0, 0]
	return [int(res[1]), int(res[2])]


# PythonChangeLook.cpp:135 SendClRefineRequest
static func SendRefineRequest() -> void:
	var res: Array = CPythonChangeLook.Instance().GetAttachedItem(1)
	if bool(res[0]) and int(res[1]) != 0:
		var net_stream: Object = CPythonChangeLook._get_network_stream()
		if net_stream != null and net_stream.has_method("SendClRefinePacket"):
			net_stream.call("SendClRefinePacket")
