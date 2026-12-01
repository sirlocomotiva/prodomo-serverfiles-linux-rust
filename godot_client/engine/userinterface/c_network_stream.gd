## Port of CNetworkStream (source/EterLib/NetStream.cpp, NetStream.h): the client's buffered
## TCP stream. The socket is a StreamPeerTCP polled from Process, as the original polls its
## non-blocking socket with a zero-timeout select. TEA (the live branch: _IMPROVED_PACKET_ENCRYPTION_
## is not defined) runs through the native helpers on the VFS autoload.
##
## PM2V1 (ADR-0010) is the Godot client's default transport and is not in the original: where
## the original echoes the server's handshake, the stream sends the PM2V1 hello instead
## (`__PM2V1_Begin`), and once the server's hello arrives every record is sealed and opened as
## one ChaCha20-Poly1305 frame; the TEA state the phases set is kept but not applied. A server
## whose first reply is not a PM2V1 hello gets the legacy echo and the legacy TEA stream.
## `s_bPM2V1Enabled = false` selects legacy TEA from the start.
class_name CNetworkStream
extends RefCounted

# EterBase/tea.h TEA_KEY_LENGTH.
const TEA_KEY_LENGTH := 16
# NetStream.h:21 Connect's default limitSec.
const CONNECT_LIMIT_SEC_DEFAULT := 3

# PM2V1 transport (ADR-0010; server crates/protocol/src/modern_aead.rs).
const PM2V1_HEADER := 0xFB
const PM2V1_MAGIC := [0x50, 0x4D, 0x32, 0x56] # "PM2V"
const PM2V1_VERSION := 1
const PM2V1_HELLO_WIRE_SIZE := 42
const PM2V1_TAG_SIZE := 16
const PM2V1_MAX_FRAME := 1048576
enum { PM2V1_NONE, PM2V1_PENDING, PM2V1_ACTIVE, PM2V1_DECLINED, PM2V1_BROKEN }

## Whether a new handshake offers PM2V1 (the default) or keeps legacy TEA.
static var s_bPM2V1Enabled := true

var m_sock: StreamPeerTCP = null
var m_addr: Array = ["", 0]

var m_isSecurityMode := false
var m_szEncryptKey := PackedByteArray()
var m_szDecryptKey := PackedByteArray()

var m_isOnline := false
var m_connectLimitTime := 0

var m_recvTEABuf := PackedByteArray()
var m_recvTEABufSize := 0
var m_recvTEABufInputPos := 0

var m_recvBuf := PackedByteArray()
var m_recvBufSize := 0
var m_recvBufOutputPos := 0
var m_recvBufInputPos := 0

var m_sendTEABuf := PackedByteArray()
var m_sendTEABufSize := 0
var m_sendTEABufInputPos := 0

var m_sendBuf := PackedByteArray()
var m_sendBufSize := 0
var m_sendBufOutputPos := 0
var m_sendBufInputPos := 0

# PM2V1 state.
var m_ePM2V1 := PM2V1_NONE
var m_dwPM2V1Token := 0
var m_dwPM2V1ServerTime := 0
var m_abPM2V1Secret := PackedByteArray()
var m_abPM2V1Public := PackedByteArray()
var m_abPM2V1C2S := PackedByteArray()
var m_abPM2V1S2C := PackedByteArray()
var m_iPM2V1SendSeq := 0
var m_iPM2V1RecvSeq := 0
var m_abPM2V1Wire := PackedByteArray() # sealed bytes not yet written
var m_abPM2V1Raw := PackedByteArray() # bytes read and not yet opened
var m_abPM2V1LegacyEcho := PackedByteArray() # the echo a non-PM2V1 server gets instead


# NetStream.cpp:2946 CNetworkStream::CNetworkStream
func _init() -> void:
	m_sock = null
	m_isSecurityMode = false
	m_isOnline = false
	m_connectLimitTime = 0
	m_szEncryptKey.resize(TEA_KEY_LENGTH)
	m_szDecryptKey.resize(TEA_KEY_LENGTH)


# NetStream.cpp:12 CNetworkStream::SetSecurityMode(bool, const char*) and :19 (bool, enc, dec).
# A key is 16 bytes (`const char*`) or four DWORDs (`g_adwEncryptKey`).
func SetSecurityMode(isSecurityMode: bool, c_szTeaEncryptKey: Variant,
		c_szTeaDecryptKey: Variant = null) -> void:
	m_isSecurityMode = isSecurityMode
	m_szEncryptKey = _KeyBytes(c_szTeaEncryptKey)
	m_szDecryptKey = _KeyBytes(c_szTeaDecryptKey if c_szTeaDecryptKey != null else c_szTeaEncryptKey)


static func _KeyBytes(key: Variant) -> PackedByteArray:
	var out := PackedByteArray()
	if key is PackedByteArray:
		out = (key as PackedByteArray).duplicate()
	elif key is String:
		out = (key as String).to_ascii_buffer()
	elif key is PackedInt32Array or key is Array:
		out.resize(16)
		for i in 4:
			out.encode_u32(i * 4, int(key[i]) & 0xFFFFFFFF)
	out.resize(TEA_KEY_LENGTH)
	return out


# NetStream.cpp:28 CNetworkStream::IsSecurityMode
func IsSecurityMode() -> bool:
	return m_isSecurityMode


# NetStream.cpp:37 CNetworkStream::SetRecvBufferSize
func SetRecvBufferSize(recvBufSize: int) -> void:
	if not m_recvBuf.is_empty():
		if m_recvBufSize > recvBufSize:
			return
	m_recvBufSize = recvBufSize
	m_recvBuf = PackedByteArray()
	m_recvBuf.resize(m_recvBufSize)
	m_recvTEABufSize = ((m_recvBufSize >> 3) + 1) << 3
	m_recvTEABuf = PackedByteArray()
	m_recvTEABuf.resize(m_recvTEABufSize)


# NetStream.cpp:55 CNetworkStream::SetSendBufferSize
func SetSendBufferSize(sendBufSize: int) -> void:
	if not m_sendBuf.is_empty():
		if m_sendBufSize > sendBufSize:
			return
	m_sendBufSize = sendBufSize
	m_sendBuf = PackedByteArray()
	m_sendBuf.resize(m_sendBufSize)
	m_sendTEABufSize = ((m_sendBufSize >> 3) + 1) << 3
	m_sendTEABuf = PackedByteArray()
	m_sendTEABuf.resize(m_sendTEABufSize)


# recv(): the bytes waiting, up to `maxSize`. An empty array is WSAEWOULDBLOCK; null is a
# closed or failed connection (recv returned 0 or an error).
func _SocketRecv(maxSize: int) -> Variant:
	if m_sock == null:
		return null
	if m_sock.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		return null
	var avail := m_sock.get_available_bytes()
	if avail <= 0 or maxSize <= 0:
		return PackedByteArray()
	var res: Array = m_sock.get_partial_data(mini(avail, maxSize))
	if int(res[0]) != OK:
		return null
	return res[1]


# send(): the number of bytes written, or -1 (SOCKET_ERROR).
func _SocketSend(data: PackedByteArray) -> int:
	if m_sock == null or m_sock.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		return -1
	if data.is_empty():
		return 0
	var res: Array = m_sock.put_partial_data(data)
	if int(res[0]) != OK:
		return -1
	return int(res[1])


# Copies `data` into m_recvBuf at the input position. The callers bound it by the room left;
# a TEA block tail can pass that by up to 7 bytes, where the original writes past its buffer,
# and the buffer grows instead.
func _RecvBufAppend(data: PackedByteArray) -> void:
	if m_recvBufInputPos + data.size() > m_recvBuf.size():
		m_recvBuf.resize(m_recvBufInputPos + data.size())
	for i in data.size():
		m_recvBuf[m_recvBufInputPos + i] = data[i]
	m_recvBufInputPos += data.size()


# NetStream.cpp:74 CNetworkStream::__RecvInternalBuffer
func __RecvInternalBuffer() -> bool:
	if m_recvBufOutputPos > 0:
		var recvBufDataSize := m_recvBufInputPos - m_recvBufOutputPos
		if recvBufDataSize > 0:
			var rest := m_recvBuf.slice(m_recvBufOutputPos, m_recvBufInputPos)
			for i in rest.size():
				m_recvBuf[i] = rest[i]
		m_recvBufInputPos -= m_recvBufOutputPos
		m_recvBufOutputPos = 0

	if m_ePM2V1 == PM2V1_BROKEN:
		return false
	if m_ePM2V1 == PM2V1_PENDING or m_ePM2V1 == PM2V1_ACTIVE:
		return __PM2V1_RecvInternalBuffer()

	if IsSecurityMode():
		var restSize := mini(m_recvTEABufSize - m_recvTEABufInputPos, m_recvBufSize - m_recvBufInputPos)
		if restSize > 0:
			var got: Variant = _SocketRecv(restSize)
			if got == null:
				return false
			var chunk: PackedByteArray = got
			for i in chunk.size():
				m_recvTEABuf[m_recvTEABufInputPos + i] = chunk[i]
			m_recvTEABufInputPos += chunk.size()

			var decodeSize := m_recvTEABufInputPos
			if decodeSize >= 8:
				decodeSize >>= 3
				decodeSize <<= 3
				var plain: PackedByteArray = _VFS().tea_decrypt(m_recvTEABuf.slice(0, decodeSize),
					m_szDecryptKey.to_int32_array())
				_RecvBufAppend(plain)
				if m_recvTEABufInputPos > decodeSize:
					var tail := m_recvTEABuf.slice(decodeSize, m_recvTEABufInputPos)
					for i in tail.size():
						m_recvTEABuf[i] = tail[i]
				m_recvTEABufInputPos -= decodeSize
	else:
		var restSize := m_recvBufSize - m_recvBufInputPos
		if restSize > 0:
			var got: Variant = _SocketRecv(restSize)
			if got == null:
				return false
			_RecvBufAppend(got)
	return true


# NetStream.cpp:204 CNetworkStream::__SendInternalBuffer
func __SendInternalBuffer() -> bool:
	if m_ePM2V1 == PM2V1_BROKEN:
		return false
	if m_ePM2V1 == PM2V1_PENDING or m_ePM2V1 == PM2V1_ACTIVE:
		return __PM2V1_SendInternalBuffer()

	if IsSecurityMode():
		var encodeSize := __GetSendBufferSize()
		if encodeSize <= 0:
			return true
		# EterBase tea_encrypt pads the plaintext with zeroes to a multiple of 8.
		var cipher: PackedByteArray = _VFS().tea_encrypt(
			m_sendBuf.slice(m_sendBufOutputPos, m_sendBufOutputPos + encodeSize),
			m_szEncryptKey.to_int32_array())
		for i in cipher.size():
			m_sendTEABuf[m_sendTEABufInputPos + i] = cipher[i]
		m_sendTEABufInputPos += cipher.size()
		m_sendBufOutputPos += encodeSize

		if m_sendTEABufInputPos > 0:
			var sendSize := _SocketSend(m_sendTEABuf.slice(0, m_sendTEABufInputPos))
			if sendSize < 0:
				return false
			if m_sendTEABufInputPos > sendSize:
				var tail := m_sendTEABuf.slice(sendSize, m_sendTEABufInputPos)
				for i in tail.size():
					m_sendTEABuf[i] = tail[i]
			m_sendTEABufInputPos -= sendSize
		__PopSendBuffer()
	else:
		var dataSize := __GetSendBufferSize()
		if dataSize <= 0:
			return true
		var sendSize := _SocketSend(m_sendBuf.slice(m_sendBufOutputPos, m_sendBufOutputPos + dataSize))
		if sendSize < 0:
			return false
		m_sendBufOutputPos += sendSize
		__PopSendBuffer()
	return true


# NetStream.cpp:268 CNetworkStream::__PopSendBuffer
func __PopSendBuffer() -> void:
	if m_sendBufOutputPos <= 0:
		return
	var sendBufDataSize := m_sendBufInputPos - m_sendBufOutputPos
	if sendBufDataSize > 0:
		var rest := m_sendBuf.slice(m_sendBufOutputPos, m_sendBufInputPos)
		for i in rest.size():
			m_sendBuf[i] = rest[i]
	m_sendBufInputPos = sendBufDataSize
	m_sendBufOutputPos = 0


# NetStream.cpp:286 CNetworkStream::Process. The select() on the socket is a StreamPeerTCP poll:
# "writable" is a connected peer; "readable" is read through __RecvInternalBuffer, which treats
# no data as WSAEWOULDBLOCK and a closed peer as recv() returning 0.
func Process() -> void:
	if m_sock == null:
		return
	m_sock.poll()
	var isWritable := m_sock.get_status() == StreamPeerTCP.STATUS_CONNECTED

	if not m_isOnline:
		if isWritable:
			m_isOnline = true
			m_sock.set_no_delay(true)
			OnConnectSuccess()
		elif int(Time.get_unix_time_from_system()) > m_connectLimitTime:
			Clear()
			OnConnectFailure()
		return

	if isWritable and (m_sendBufInputPos > m_sendBufOutputPos or not m_abPM2V1Wire.is_empty()
			or m_ePM2V1 == PM2V1_BROKEN):
		if not __SendInternalBuffer():
			OnRemoteDisconnect()
			Clear()
			return

	if not __RecvInternalBuffer():
		OnRemoteDisconnect()
		Clear()
		return

	if not OnProcess():
		OnRemoteDisconnect()
		Clear()


# NetStream.cpp:357 CNetworkStream::Disconnect
func Disconnect() -> void:
	if m_sock == null:
		return
	Clear()


# NetStream.cpp:367 CNetworkStream::Clear
func Clear() -> void:
	# The legacy Clear always resets buffers and keys; only the socket
	# disconnect is conditional (a null socket is already disconnected).
	if m_sock != null:
		m_sock.disconnect_from_host()
		m_sock = null

	m_szEncryptKey.fill(0)
	m_szDecryptKey.fill(0)
	m_isSecurityMode = false

	m_isOnline = false
	m_connectLimitTime = 0

	m_recvTEABufInputPos = 0
	m_sendTEABufInputPos = 0

	m_recvBufInputPos = 0
	m_recvBufOutputPos = 0

	m_sendBufInputPos = 0
	m_sendBufOutputPos = 0

	__PM2V1_Clear()


# NetStream.cpp:400 CNetworkStream::Connect(const CNetworkAddress&, int limitSec), with the
# FIX_CONNECT retry. CNetworkAddress::Set resolves a host name as gethostbyname does.
func _ConnectNetAddress(c_szAddr: String, port: int, limitSec: int = CONNECT_LIMIT_SEC_DEFAULT) -> bool:
	Clear()
	var host := c_szAddr
	if not host.is_valid_ip_address():
		host = IP.resolve_hostname(c_szAddr, IP.TYPE_IPV4)
	m_addr = [host, port]

	m_sock = StreamPeerTCP.new()
	if host.is_empty() or m_sock.connect_to_host(host, port) != OK:
		# FIX_CONNECT: wait a second and try once more.
		OS.delay_msec(1000)
		Clear()
		m_sock = StreamPeerTCP.new()
		if host.is_empty() or m_sock.connect_to_host(host, port) != OK:
			Clear()
			OnConnectFailure()
			return false

	m_connectLimitTime = int(Time.get_unix_time_from_system()) + limitSec
	return true


# NetStream.cpp:465 CNetworkStream::Connect(DWORD dwAddr, int port, int limitSec) and
# NetStream.cpp:481 Connect(const char*, int port, int limitSec), which ignores limitSec (a
# Quirk kept: the limit is always Connect's default of 3 seconds).
func Connect(addr: Variant, port: int, _limitSec: int = CONNECT_LIMIT_SEC_DEFAULT) -> bool:
	var c_szAddr := ""
	if addr is int:
		var dwAddr := int(addr)
		var ip: Array = []
		for i in 4:
			ip.append(dwAddr & 0xff)
			dwAddr >>= 8
		c_szAddr = "%d.%d.%d.%d" % ip
	else:
		c_szAddr = str(addr)
	return _ConnectNetAddress(c_szAddr, port)


# NetStream.cpp:489 CNetworkStream::ClearRecvBuffer
func ClearRecvBuffer() -> void:
	m_recvBufOutputPos = 0
	m_recvBufInputPos = 0


# NetStream.cpp:494 CNetworkStream::GetRecvBufferSize
func GetRecvBufferSize() -> int:
	return m_recvBufInputPos - m_recvBufOutputPos


# NetStream.cpp:499 CNetworkStream::Peek(int size)
func Peek(size: int) -> bool:
	if GetRecvBufferSize() < size:
		return false
	return true


# NetStream.cpp:507 CNetworkStream::Peek(int size, char* pDestBuf): the bytes, or an empty
# array when fewer than `size` are buffered.
func PeekBytes(size: int) -> PackedByteArray:
	if GetRecvBufferSize() < size:
		return PackedByteArray()
	return m_recvBuf.slice(m_recvBufOutputPos, m_recvBufOutputPos + size)


## Peek(sizeof(T), &t) for a Packet.h layout: the decoded record, or {} when not buffered.
func PeekPacket(layout: String) -> Dictionary:
	var size := Packet.SizeOf(layout)
	if not Peek(size):
		return {}
	return Packet.Decode(layout, PeekBytes(size))


# NetStream.cpp:743 CNetworkStream::Recv(int size)
func Recv(size: int) -> bool:
	if not Peek(size):
		return false
	m_recvBufOutputPos += size
	return true


# NetStream.cpp:752 CNetworkStream::Recv(int size, char* pDestBuf): the bytes, or an empty
# array when fewer than `size` are buffered.
func RecvBytes(size: int) -> PackedByteArray:
	if not Peek(size):
		return PackedByteArray()
	var out := PeekBytes(size)
	m_recvBufOutputPos += size
	return out


## Recv(sizeof(T), &t) for a Packet.h layout: the decoded record, or {} when not buffered.
func RecvPacket(layout: String) -> Dictionary:
	var size := Packet.SizeOf(layout)
	if not Peek(size):
		return {}
	return Packet.Decode(layout, RecvBytes(size))


# NetStream.cpp:777 CNetworkStream::__GetSendBufferSize
func __GetSendBufferSize() -> int:
	return m_sendBufInputPos - m_sendBufOutputPos


# NetStream.cpp:783 CNetworkStream::Send(int size, const char* pSrcBuf)
func Send(pSrcBuf: PackedByteArray) -> bool:
	var size := pSrcBuf.size()
	var sendBufRestSize := m_sendBufSize - m_sendBufInputPos
	if (size + 1) > sendBufRestSize:
		return false
	for i in size:
		m_sendBuf[m_sendBufInputPos + i] = pSrcBuf[i]
	m_sendBufInputPos += size
	return true


## Send(sizeof(T), &t) for a Packet.h layout.
func SendPacket(layout: String, values: Dictionary) -> bool:
	return Send(Packet.Encode(layout, values))


# NetStream.cpp:838 CNetworkStream::SendFlush
func SendFlush(pSrcBuf: PackedByteArray) -> bool:
	if not Send(pSrcBuf):
		return false
	return __SendInternalBuffer()


# NetStream.cpp:851 CNetworkStream::IsOnline
func IsOnline() -> bool:
	return m_isOnline


# NetStream.cpp:856 CNetworkStream::SendSequence (ENABLE_SEQUENCE_SYSTEM is not defined: it only
# returns true). Every intro record is followed by it, so under PM2V1 it is the record boundary:
# the record sent since the last one is sealed as a frame here.
func SendSequence() -> bool:
	if m_ePM2V1 == PM2V1_ACTIVE:
		__PM2V1_SealPending()
	return true


# NetStream.cpp:861 CNetworkStream::OnProcess
func OnProcess() -> bool:
	return true


# NetStream.cpp:866 CNetworkStream::OnRemoteDisconnect
func OnRemoteDisconnect() -> void:
	pass


# NetStream.cpp:870 CNetworkStream::OnDisconnect
func OnDisconnect() -> void:
	pass


# NetStream.cpp:874 CNetworkStream::OnConnectSuccess
func OnConnectSuccess() -> void:
	print("Succeed connecting.")


# NetStream.cpp:879 CNetworkStream::OnConnectFailure
func OnConnectFailure() -> void:
	print("Failed to connect.")


# ---------------------------------------------------------------------------------------------
# PM2V1 (ADR-0010). Not in the original; it replaces the TEA boundary when the server agrees.


## Whether the stream runs the PM2V1 AEAD transport.
func IsPM2V1() -> bool:
	return m_ePM2V1 == PM2V1_ACTIVE


func __PM2V1_Clear() -> void:
	m_ePM2V1 = PM2V1_NONE
	m_dwPM2V1Token = 0
	m_dwPM2V1ServerTime = 0
	m_abPM2V1Secret.fill(0)
	m_abPM2V1Secret = PackedByteArray()
	m_abPM2V1Public = PackedByteArray()
	m_abPM2V1C2S.fill(0)
	m_abPM2V1C2S = PackedByteArray()
	m_abPM2V1S2C.fill(0)
	m_abPM2V1S2C = PackedByteArray()
	m_iPM2V1SendSeq = 0
	m_iPM2V1RecvSeq = 0
	m_abPM2V1Wire = PackedByteArray()
	m_abPM2V1Raw = PackedByteArray()
	m_abPM2V1LegacyEcho = PackedByteArray()


## In place of the handshake echo: offers PM2V1 with the server's handshake token. Returns
## false (and the caller sends the legacy echo) when PM2V1 is off, already negotiated, or the
## native helpers are missing. `c_rkEcho` is the echo the original would send, kept for a
## server that does not answer with a PM2V1 hello.
func __PM2V1_Begin(dwHandshake: int, c_rkEcho: PackedByteArray) -> bool:
	if not s_bPM2V1Enabled or m_ePM2V1 != PM2V1_NONE or IsSecurityMode():
		return false
	var vfs := _VFS()
	if vfs == null:
		return false
	var kp: Dictionary = vfs.pm2v1_keygen()
	if not bool(kp.get("ok", false)):
		return false
	m_abPM2V1Secret = kp["secret"]
	m_abPM2V1Public = kp["public"]
	m_dwPM2V1Token = dwHandshake & 0xFFFFFFFF
	m_abPM2V1LegacyEcho = c_rkEcho
	var hello := PackedByteArray([PM2V1_HEADER])
	hello.append_array(PackedByteArray(PM2V1_MAGIC))
	hello.append(PM2V1_VERSION)
	var token := PackedByteArray()
	token.resize(4)
	token.encode_u32(0, m_dwPM2V1Token)
	hello.append_array(token)
	hello.append_array(m_abPM2V1Public)
	m_abPM2V1Wire.append_array(hello)
	m_ePM2V1 = PM2V1_PENDING
	return true


# PM2V1 counterpart of __RecvInternalBuffer: reads raw bytes, completes the hello, opens frames
# into m_recvBuf while it has room.
func __PM2V1_RecvInternalBuffer() -> bool:
	var got: Variant = _SocketRecv(1 << 16)
	if got == null:
		return false
	m_abPM2V1Raw.append_array(got)

	if m_ePM2V1 == PM2V1_PENDING:
		if m_abPM2V1Raw.is_empty():
			return true
		if m_abPM2V1Raw[0] != PM2V1_HEADER:
			# The server is not a PM2V1 server: fall back to the legacy echo and stream.
			var raw := m_abPM2V1Raw
			var echo := m_abPM2V1LegacyEcho
			__PM2V1_Clear()
			m_ePM2V1 = PM2V1_DECLINED
			var room := m_recvBufSize - m_recvBufInputPos
			_RecvBufAppend(raw.slice(0, room))
			if not echo.is_empty():
				Send(echo)
			return true
		if m_abPM2V1Raw.size() < PM2V1_HELLO_WIRE_SIZE:
			return true
		if not __PM2V1_Complete(m_abPM2V1Raw.slice(0, PM2V1_HELLO_WIRE_SIZE)):
			return false
		m_abPM2V1Raw = m_abPM2V1Raw.slice(PM2V1_HELLO_WIRE_SIZE)

	while m_abPM2V1Raw.size() >= 4:
		var ptLen := m_abPM2V1Raw.decode_u32(0)
		if ptLen <= 0 or ptLen > PM2V1_MAX_FRAME:
			push_error("CNetworkStream PM2V1: invalid frame length %d" % ptLen)
			return false
		var wireSize := 4 + ptLen + PM2V1_TAG_SIZE
		if m_abPM2V1Raw.size() < wireSize:
			break
		if m_recvBufSize - m_recvBufInputPos < ptLen:
			break
		var opened: Dictionary = _VFS().pm2v1_open(m_abPM2V1S2C, m_iPM2V1RecvSeq,
			m_abPM2V1Raw.slice(0, wireSize))
		if not bool(opened.get("ok", false)):
			push_error("CNetworkStream PM2V1: frame %d failed authentication" % m_iPM2V1RecvSeq)
			return false
		m_iPM2V1RecvSeq += 1
		_RecvBufAppend(opened["data"])
		m_abPM2V1Raw = m_abPM2V1Raw.slice(wireSize)
	return true


func __PM2V1_Complete(serverHello: PackedByteArray) -> bool:
	if serverHello.slice(1, 5) != PackedByteArray(PM2V1_MAGIC) or serverHello[5] != PM2V1_VERSION:
		push_error("CNetworkStream PM2V1: malformed server hello")
		return false
	m_dwPM2V1ServerTime = serverHello.decode_u32(6)
	var derived: Dictionary = _VFS().pm2v1_derive_keys(m_dwPM2V1Token, m_abPM2V1Secret,
		m_abPM2V1Public, serverHello.slice(10, PM2V1_HELLO_WIRE_SIZE))
	m_abPM2V1Secret.fill(0)
	m_abPM2V1Secret = PackedByteArray()
	if not bool(derived.get("ok", false)):
		return false
	m_abPM2V1C2S = derived["c2s"]
	m_abPM2V1S2C = derived["s2c"]
	m_abPM2V1LegacyEcho = PackedByteArray()
	m_iPM2V1SendSeq = 0
	m_iPM2V1RecvSeq = 0
	m_ePM2V1 = PM2V1_ACTIVE
	return true


# Seals the plaintext sent since the last boundary. The server reads each frame as one record
# at its own width; the client's TPacketCGLogin3 is 69 bytes and the server's 66 (a DWORD
# bLanguage the server reads as a BYTE), and over legacy TEA the server reads the three high
# bytes of bLanguage as three zero keepalive headers. The same split is sealed here: the 66-byte
# record, then each trailing byte as its own frame.
func __PM2V1_SealPending() -> void:
	var size := __GetSendBufferSize()
	if size <= 0:
		return
	var plain := m_sendBuf.slice(m_sendBufOutputPos, m_sendBufOutputPos + size)
	# TEMP W2C debug: tap sealed client records (removed before landing).
	if plain.size() >= 2 and int(plain[0]) == int(Packet.HEADER_CG_PRIVATE_SHOP):
		print("TAP send shop sub=%d len=%d" % [int(plain[1]), plain.size()])
		if int(plain[1]) == 0:
			print("TAP build hex=" + plain.hex_encode())
	m_sendBufOutputPos += size
	__PopSendBuffer()
	var login3Client := Packet.SizeOf("TPacketCGLogin3")
	if plain[0] == Packet.HEADER_CG_LOGIN3 and plain.size() == login3Client:
		var login3Server := login3Client - 3
		__PM2V1_Seal(plain.slice(0, login3Server))
		for i in range(login3Server, login3Client):
			__PM2V1_Seal(plain.slice(i, i + 1))
		return
	__PM2V1_Seal(plain)


func __PM2V1_Seal(plain: PackedByteArray) -> void:
	var sealed: PackedByteArray = _VFS().pm2v1_seal(m_abPM2V1C2S, m_iPM2V1SendSeq, plain)
	if sealed.is_empty():
		# Never fall back to plaintext once sealed: the next send closes the stream.
		m_ePM2V1 = PM2V1_BROKEN
		return
	m_iPM2V1SendSeq += 1
	m_abPM2V1Wire.append_array(sealed)


func __PM2V1_SendInternalBuffer() -> bool:
	if m_ePM2V1 == PM2V1_ACTIVE:
		__PM2V1_SealPending()
	if m_abPM2V1Wire.is_empty():
		return true
	var sendSize := _SocketSend(m_abPM2V1Wire)
	if sendSize < 0:
		return false
	m_abPM2V1Wire = m_abPM2V1Wire.slice(sendSize)
	return true


static func _VFS() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("VFS")
