## Port of the "sash" module (source/UserInterface/PythonSash.cpp:169, ENABLE_SASH_SYSTEM).
class_name sash
extends sash_constants


# PythonSash.cpp:88 SendSashCloseRequest
static func SendCloseRequest() -> void:
	var net_stream: Object = CPythonSash._get_network_stream()
	if net_stream != null and net_stream.has_method("SendSashClosePacket"):
		net_stream.call("SendSashClosePacket")


# PythonSash.cpp:95 SendSashAdd
static func Add(window_type: int, cell: int, bPos: int) -> void:
	var net_stream: Object = CPythonSash._get_network_stream()
	if net_stream != null and net_stream.has_method("SendSashAddPacket"):
		net_stream.call("SendSashAddPacket", {"window_type": window_type, "cell": cell}, bPos)


# PythonSash.cpp:111 SendSashRemove
static func Remove(bPos: int) -> void:
	var net_stream: Object = CPythonSash._get_network_stream()
	if net_stream != null and net_stream.has_method("SendSashRemovePacket"):
		net_stream.call("SendSashRemovePacket", bPos)


# PythonSash.cpp:122 GetSashPrice
static func GetPrice() -> int:
	return CPythonSash.Instance().GetPrice()


# PythonSash.cpp:127 GetSashAttachedItem
static func GetAttachedItem(bPos: int) -> Array:
	var res: Array = CPythonSash.Instance().GetAttachedItem(bPos)
	if not bool(res[0]):
		return [0, 0]
	return [int(res[1]), int(res[2])]


# PythonSash.cpp:145 GetSashResultItem
static func GetResultItem() -> Array:
	return CPythonSash.Instance().GetResultItem()


# PythonSash.cpp:152 SendSashRefineRequest
static func SendRefineRequest() -> void:
	var res: Array = CPythonSash.Instance().GetAttachedItem(1)
	if bool(res[0]) and int(res[1]) != 0:
		var net_stream: Object = CPythonSash._get_network_stream()
		if net_stream != null and net_stream.has_method("SendSashRefinePacket"):
			net_stream.call("SendSashRefinePacket")
