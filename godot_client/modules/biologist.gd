## Port of the "biologist" module (source/UserInterface/PythonBiologistModule.cpp:85, ENABLE_BIOLOGIST_RENEWAL_SYSTEM).
class_name biologist
extends biologist_constants


# PythonBiologistModule.cpp:8 biologistSendOpenRequest
static func SendOpenRequest() -> void:
	var net_stream: Object = CPythonBiologist._get_network_stream()
	if net_stream != null and net_stream.has_method("SendBiologistOpenPacket"):
		net_stream.call("SendBiologistOpenPacket")


# PythonBiologistModule.cpp:15 biologistSendProvidesMaterialRequest
static func SendProvidesMaterialRequest(byIsElixirUse: int, byIsBookTimeUse: int) -> void:
	var net_stream: Object = CPythonBiologist._get_network_stream()
	if net_stream != null and net_stream.has_method("SendBiologistProvidesMaterialPacket"):
		net_stream.call("SendBiologistProvidesMaterialPacket", byIsElixirUse, byIsBookTimeUse)


# PythonBiologistModule.cpp:30 biologistSendChosenAffectPackett
static func SendChosenAffectPacket(byChosenAffect: int) -> void:
	var net_stream: Object = CPythonBiologist._get_network_stream()
	if net_stream != null and net_stream.has_method("SendChosenAffectPacket"):
		net_stream.call("SendChosenAffectPacket", byChosenAffect)


# PythonBiologistModule.cpp:41 biologistSendDecreaseTimePacket
static func SendDecreaseTimePacket(byDecreaseTimeIndex: int) -> void:
	var net_stream: Object = CPythonBiologist._get_network_stream()
	if net_stream != null and net_stream.has_method("SendDecreaseTimePacket"):
		net_stream.call("SendDecreaseTimePacket", byDecreaseTimeIndex)


# PythonBiologistModule.cpp:52 biologistGetElements
static func GetElements() -> Array:
	return CPythonBiologist.Instance().GetElements()


# PythonBiologistModule.cpp:68 biologistGetRewardPoints
static func GetRewardPoints() -> Array:
	return CPythonBiologist.Instance().GetRewardPoints()


# PythonBiologistModule.cpp:61 biologistGetTime
static func GetTime() -> int:
	return CPythonBiologist.Instance().GetTime()


# PythonBiologistModule.cpp:75 biologistGetItemsTaken
static func GetItemsTaken() -> int:
	var plr: Object = CPythonBiologist._get_player()
	if plr != null and plr.has_method("GetStatus"):
		return int(plr.call("GetStatus", CPythonBiologist.POINT_BIOLOGIST_ITEMS_TAKEN))
	return 0


# PythonBiologistModule.cpp:80 biologistIsWindowShow
static func IsWindowShow() -> int:
	return 1 if CPythonBiologist.Instance().IsWindowShow() else 0
