## Port of the "udp" module (source/UserInterface/PythonNetworkDatagramModule.cpp).
class_name udp
extends udp_constants


# PythonNetworkDatagramModule.cpp:4 udpEnable
static func Enable() -> void:
	CPythonNetworkDatagram.Instance().Enable()


# PythonNetworkDatagramModule.cpp:10 udpDisable
static func Disable() -> void:
	CPythonNetworkDatagram.Instance().Disable()
