## Port of CPythonNetworkDatagram (client/source/UserInterface/PythonNetworkDatagram.cpp).
class_name CPythonNetworkDatagram
extends RefCounted

const HEADER_CC_STATE_WALKING: int = 1

static var _instance: CPythonNetworkDatagram = null

var _enabled: bool = false
var _sender: PacketPeerUDP = PacketPeerUDP.new()
var _receiver: PacketPeerUDP = PacketPeerUDP.new()
var _sender_connected: bool = false
var _receiver_bound: bool = false
var _recv_buffer_size: int = 65536
var _senders: Dictionary = {}
var _selected_senders: Array = []
var _last_sent_packet: PackedByteArray = PackedByteArray()


static func Instance() -> CPythonNetworkDatagram:
	if _instance == null:
		_instance = CPythonNetworkDatagram.new()
	return _instance


# PythonNetworkDatagram.cpp:205 CPythonNetworkDatagram::CPythonNetworkDatagram
func _init() -> void:
	_enabled = false
	_sender_connected = false
	_receiver_bound = false


# PythonNetworkDatagramModule.cpp:4 udpEnable
func Enable() -> void:
	_enabled = true


# PythonNetworkDatagramModule.cpp:10 udpDisable
func Disable() -> void:
	_enabled = false


func IsEnabled() -> bool:
	return _enabled


# PythonNetworkDatagram.cpp:16 CPythonNetworkDatagram::Destroy
func Destroy() -> void:
	_sender.close()
	_receiver.close()
	_sender_connected = false
	_receiver_bound = false
	for k in _senders.keys():
		var peer: PacketPeerUDP = _senders[k]
		if peer != null:
			peer.close()
	_senders.clear()
	_selected_senders.clear()


# PythonNetworkDatagram.cpp:76 CPythonNetworkDatagram::SetConnection
func SetConnection(c_szIP: String, wPortIndex: int) -> int:
	var err: int = _sender.connect_to_host(c_szIP, wPortIndex)
	_sender_connected = (err == OK)
	return err


# PythonNetworkDatagram.cpp:81 CPythonNetworkDatagram::SetRecvBufferSize
func SetRecvBufferSize(dwSize: int) -> void:
	_recv_buffer_size = dwSize


# PythonNetworkDatagram.cpp:86 CPythonNetworkDatagram::SendToServer
func SendToServer(c_pBuffer: PackedByteArray) -> int:
	if not _sender_connected:
		return ERR_UNCONFIGURED
	_last_sent_packet = c_pBuffer
	return _sender.put_packet(c_pBuffer)


# PythonNetworkDatagram.cpp:97 CPythonNetworkDatagram::Bind
func Bind(dwAddress: String, wPortIndex: int) -> int:
	var bind_addr: String = "*" if dwAddress.is_empty() else dwAddress
	var err: int = _receiver.bind(wPortIndex, bind_addr, _recv_buffer_size)
	_receiver_bound = (err == OK)
	return err


# PythonNetworkDatagram.cpp:102 CPythonNetworkDatagram::RegisterSender
func RegisterSender(dwID: int, dwAddress: String, wPortIndex: int) -> void:
	var peer: PacketPeerUDP = PacketPeerUDP.new()
	peer.connect_to_host(dwAddress, wPortIndex)
	_senders[dwID] = peer


# PythonNetworkDatagram.cpp:110 CPythonNetworkDatagram::DeleteSender
func DeleteSender(dwID: int) -> void:
	if _senders.has(dwID):
		var peer: PacketPeerUDP = _senders[dwID]
		if peer != null:
			peer.close()
		_senders.erase(dwID)


# PythonNetworkDatagram.cpp:121 CPythonNetworkDatagram::Select
func Select(dwID: int) -> void:
	if _senders.has(dwID):
		_selected_senders.append(_senders[dwID])


# PythonNetworkDatagram.cpp:129 CPythonNetworkDatagram::SendToSenders
func SendToSenders(c_pBuffer: PackedByteArray) -> void:
	for k in _senders.keys():
		_selected_senders.append(_senders[k])
	for peer in _selected_senders:
		if peer is PacketPeerUDP:
			peer.put_packet(c_pBuffer)
	_selected_senders.clear()


# PythonNetworkDatagram.cpp:51 CPythonNetworkDatagram::Process
func Process() -> void:
	if not _receiver_bound:
		return
	while _receiver.get_available_packet_count() > 0:
		var pkt: PackedByteArray = _receiver.get_packet()
		if pkt.is_empty():
			continue
		var header: int = pkt[0]
		if header == HEADER_CC_STATE_WALKING:
			RecvStateWalkingPacket(pkt)


# PythonNetworkDatagram.cpp:165 CPythonNetworkDatagram::SendCharacterStatePacket
func SendCharacterStatePacket(dwVID: int, dwCmdTime: int, c_rkPPosDst: Vector3, fDstRot: float, eFunc: int, uArg: int) -> PackedByteArray:
	var rot: float = fmod(fDstRot, 360.0)
	if rot < 0.0:
		# Defect: C++ wrote `360.0f - fDstRot` which exceeds 360 for negative values; wrap properly to [0, 360).
		rot = 360.0 + rot
	var buf: PackedByteArray = PackedByteArray()
	buf.resize(24)
	buf.encode_u8(0, HEADER_CC_STATE_WALKING)
	buf.encode_u8(1, eFunc & 0xFF)
	buf.encode_u8(2, uArg & 0xFF)
	buf.encode_u8(3, int(rot / 5.0) & 0xFF)
	buf.encode_u32(4, dwVID)
	buf.encode_u32(8, dwCmdTime)
	buf.encode_float(12, c_rkPPosDst.x)
	buf.encode_float(16, c_rkPPosDst.y)
	buf.encode_float(20, c_rkPPosDst.z)
	_last_sent_packet = buf
	return buf


# PythonNetworkDatagram.cpp:183 CPythonNetworkDatagram::RecvStateWalkingPacket
func RecvStateWalkingPacket(pkt: PackedByteArray) -> bool:
	if pkt.size() < 24:
		return false
	var eFunc: int = pkt.decode_u8(1)
	var uArg: int = pkt.decode_u8(2)
	var bRot: int = pkt.decode_u8(3)
	var dwVID: int = pkt.decode_u32(4)
	var dwTime: int = pkt.decode_u32(8)
	var pos: Vector3 = Vector3(pkt.decode_float(12), pkt.decode_float(16), pkt.decode_float(20))
	if ClassDB.class_exists("CPythonCharacterManager"):
		pass
	var chrmgr_cls: Variant = load("res://engine/userinterface/c_python_character_manager.gd")
	if chrmgr_cls != null and chrmgr_cls.has_method("Instance"):
		var mgr: Object = chrmgr_cls.call("Instance")
		if mgr != null and mgr.has_method("GetInstancePtr"):
			var inst: Object = mgr.call("GetInstancePtr", dwVID)
			if inst != null and inst.has_method("PushUDPState"):
				inst.call("PushUDPState", dwTime, pos, float(bRot) * 5.0, eFunc, uArg)
	return true
