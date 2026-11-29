## Port of CServerStateChecker (source/UserInterface/ServerStateChecker.cpp): asks the first
## Channel of the login window's list for the state of every Channel, over a plain
## CNetworkStream (no handshake, no TEA, no PM2V1), and hands each answer to the window's
## `NotifyChannelState(index, state)`.
class_name CServerStateChecker
extends RefCounted

# Packet.h:227. packet.gd lists the headers the stream's phases register; this one only the
# state checker reads, raw.
const HEADER_GC_RESPOND_CHANNELSTATUS := 210

static var ms_singleton: CServerStateChecker = null

## ServerStateChecker.h:20 TChannel: {"uServerIndex", "c_szAddr", "uPort"}.
var m_lstChannel: Array = []
## The window, as a WeakRef (PyObject* m_poWnd holds no reference the port needs).
var m_poWnd: Variant = null
var m_kStream := CNetworkStream.new()


static func Instance() -> CServerStateChecker:
	if ms_singleton == null:
		ms_singleton = CServerStateChecker.new()
	return ms_singleton


# ServerStateChecker.cpp:16 CServerStateChecker::CServerStateChecker
func _init() -> void:
	Initialize()


# ServerStateChecker.cpp:27 CServerStateChecker::Create
func Create(poWnd: Variant) -> void:
	m_poWnd = CPythonNetworkStream._Handler(poWnd)


# ServerStateChecker.cpp:32 CServerStateChecker::AddChannel
func AddChannel(uServerIndex: int, c_szAddr: String, uPort: int) -> void:
	m_lstChannel.push_back({"uServerIndex": uServerIndex, "c_szAddr": c_szAddr, "uPort": uPort})


func _NotifyAll(bState: int) -> void:
	for it: Dictionary in m_lstChannel:
		CWindow.CallHandler(m_poWnd, "NotifyChannelState", [it["uServerIndex"], bState])


# ServerStateChecker.cpp:42 CServerStateChecker::Request
func Request() -> void:
	if m_lstChannel.is_empty():
		return

	var first: Dictionary = m_lstChannel[0]
	if not m_kStream.Connect(String(first["c_szAddr"]), int(first["uPort"])):
		_NotifyAll(0)
		return
	m_kStream.ClearRecvBuffer()
	m_kStream.SetSendBufferSize(1024)
	m_kStream.SetRecvBufferSize(1024)

	var bHeader := PackedByteArray([Packet.HEADER_CG_STATE_CHECKER])
	if not m_kStream.Send(bHeader):
		_NotifyAll(0)
		Initialize()
		return


# ServerStateChecker.cpp:71 CServerStateChecker::Update: one answer, header 210, an `int`
# count and that many packed TChannelStatus {short nPort; BYTE bStatus;} (Packet.h:2852). A
# byte that is not the header is dropped, one per call, as the original drops it. A status
# whose port is no listed Channel's is skipped; the `short` is compared with the UINT port as
# C converts it (a negative short never matches).
func Update() -> void:
	m_kStream.Process()

	var bHeader := m_kStream.RecvBytes(1)
	if bHeader.is_empty():
		return
	if HEADER_GC_RESPOND_CHANNELSTATUS != bHeader[0]:
		return
	var abSize := m_kStream.RecvBytes(4)
	if abSize.is_empty():
		return
	var nSize := abSize.decode_s32(0)
	for i in nSize:
		var abStatus := m_kStream.RecvBytes(3)
		if abStatus.is_empty():
			return
		var nPort := abStatus.decode_s16(0)
		var bStatus := abStatus[2]
		for it: Dictionary in m_lstChannel:
			if (nPort & 0xFFFFFFFF) == int(it["uPort"]):
				CWindow.CallHandler(m_poWnd, "NotifyChannelState", [it["uServerIndex"], bStatus])
				break
	Initialize()


# ServerStateChecker.cpp:99 CServerStateChecker::Initialize
func Initialize() -> void:
	m_lstChannel.clear()
	m_kStream.Disconnect()
