## Port of CGuildMarkUploader (client/source/UserInterface/GuildMarkUploader.h & .cpp).
## Connects to the mark server over CNetworkStream and uploads 16x12 guild marks
## (HEADER_CG_MARK_UPLOAD, 773 bytes) or 64x128 guild symbols (HEADER_CG_GUILD_SYMBOL_UPLOAD).
class_name CGuildMarkUploader
extends CNetworkStream

# GuildMarkUploader.h:35
const ERROR_NONE := 0
const ERROR_CONNECT := 1
const ERROR_LOAD := 2
const ERROR_WIDTH := 3
const ERROR_HEIGHT := 4

# GuildMarkUploader.h:44
const SEND_TYPE_MARK := 0
const SEND_TYPE_SYMBOL := 1

# GuildMarkUploader.h:61
const STATE_OFFLINE := 0
const STATE_LOGIN := 1
const STATE_COMPLETE := 2

const GC_PHASE_SIZE := 2
const GC_HANDSHAKE_SIZE := 13
const GC_PING_SIZE := 1

const CG_MARK_UPLOAD_WIRE_SIZE := 773 # 1 header + 4 gid + 768 BGRA image
const CG_SYMBOL_UPLOAD_HEAD_SIZE := 7 # 1 header + 2 size + 4 handle (gid)

static var _instance: CGuildMarkUploader = null

var m_eState: int = STATE_OFFLINE
var m_dwSendType: int = SEND_TYPE_MARK
var m_dwHandle: int = 0
var m_dwRandomKey: int = 0
var m_dwGuildID: int = 0
var m_kMark: CGuildMarkImage.SGuildMark = CGuildMarkImage.SGuildMark.new()
var m_dwSymbolBufSize: int = 0
var m_dwSymbolCRC32: int = 0
var m_pbySymbolBuf: PackedByteArray = PackedByteArray()
var m_bEnableSecurityOnLogin: bool = true


static func Instance() -> CGuildMarkUploader:
	if _instance == null:
		_instance = CGuildMarkUploader.new()
	return _instance


# GuildMarkUploader.cpp:10 CGuildMarkUploader::CGuildMarkUploader
func _init() -> void:
	super()
	SetRecvBufferSize(1024)
	SetSendBufferSize(64 * 1024)
	__Inialize()


# GuildMarkUploader.cpp:22 CGuildMarkUploader::Disconnect
func Disconnect() -> void:
	__OfflineState_Set()
	super.Disconnect()


# GuildMarkUploader.cpp:27 CGuildMarkUploader::IsCompleteUploading
func IsCompleteUploading() -> bool:
	return STATE_OFFLINE == m_eState


# GuildMarkUploader.cpp:150 CGuildMarkUploader::Connect (named ConnectMark to avoid GDScript overload clash)
func ConnectMark(c_rkNetAddr: Variant, dwHandle: int, dwRandomKey: int, dwGuildID: int, c_szFileName: String, peError: Array = []) -> bool:
	__OfflineState_Set()
	SetRecvBufferSize(1024)
	SetSendBufferSize(2048)

	m_dwSendType = SEND_TYPE_MARK
	m_dwHandle = dwHandle & 0xFFFFFFFF
	m_dwRandomKey = dwRandomKey & 0xFFFFFFFF
	m_dwGuildID = dwGuildID & 0xFFFFFFFF

	if not __Load(c_szFileName, peError):
		return false

	var addr: Array = CGuildMarkDownloader._ParseNetAddr(c_rkNetAddr)
	if str(addr[0]).is_empty() or int(addr[1]) <= 0 or not super.Connect(str(addr[0]), int(addr[1])):
		_set_error(peError, ERROR_CONNECT)
		return false
	return true


# GuildMarkUploader.cpp:174 CGuildMarkUploader::ConnectToSendSymbol
func ConnectToSendSymbol(c_rkNetAddr: Variant, dwHandle: int, dwRandomKey: int, dwGuildID: int, c_szFileName: String, peError: Array = []) -> bool:
	__OfflineState_Set()
	SetRecvBufferSize(1024)
	SetSendBufferSize(64 * 1024)

	m_dwSendType = SEND_TYPE_SYMBOL
	m_dwHandle = dwHandle & 0xFFFFFFFF
	m_dwRandomKey = dwRandomKey & 0xFFFFFFFF
	m_dwGuildID = dwGuildID & 0xFFFFFFFF

	if not __LoadSymbol(c_szFileName, peError):
		return false

	var addr: Array = CGuildMarkDownloader._ParseNetAddr(c_rkNetAddr)
	if str(addr[0]).is_empty() or int(addr[1]) <= 0 or not super.Connect(str(addr[0]), int(addr[1])):
		_set_error(peError, ERROR_CONNECT)
		return false
	return true


# GuildMarkUploader.cpp:196 CGuildMarkUploader::Process
func Process() -> void:
	super.Process()
	if not __StateProcess():
		__OfflineState_Set()
		Disconnect()


func OnConnectFailure() -> void:
	__OfflineState_Set()


func OnConnectSuccess() -> void:
	__LoginState_Set()


func OnRemoteDisconnect() -> void:
	__OfflineState_Set()


func OnDisconnect() -> void:
	__OfflineState_Set()


# GuildMarkUploader.cpp:69 CGuildMarkUploader::__Load
func __Load(c_szFileName: String, peError: Array = []) -> bool:
	var img: Image = _load_image_file(c_szFileName)
	if img == null or img.is_empty():
		_set_error(peError, ERROR_LOAD)
		return false
	if img.get_width() != CGuildMarkImage.SGuildMark.WIDTH:
		_set_error(peError, ERROR_WIDTH)
		return false
	if img.get_height() != CGuildMarkImage.SGuildMark.HEIGHT:
		_set_error(peError, ERROR_HEIGHT)
		return false
	img.convert(Image.FORMAT_RGBA8)
	var rgba: PackedByteArray = img.get_data()
	m_kMark = CGuildMarkImage.SGuildMark.new()
	for i in range(CGuildMarkImage.SGuildMark.SIZE):
		var off: int = i * 4
		m_kMark.m_apxBuf[off + 0] = rgba[off + 2] # B
		m_kMark.m_apxBuf[off + 1] = rgba[off + 1] # G
		m_kMark.m_apxBuf[off + 2] = rgba[off + 0] # R
		m_kMark.m_apxBuf[off + 3] = rgba[off + 3] # A
	_set_error(peError, ERROR_NONE)
	return true


# GuildMarkUploader.cpp:102 CGuildMarkUploader::__LoadSymbol
func __LoadSymbol(c_szFileName: String, peError: Array = []) -> bool:
	var img: Image = _load_image_file(c_szFileName)
	if img == null or img.is_empty():
		_set_error(peError, ERROR_LOAD)
		return false
	if img.get_width() != 64:
		_set_error(peError, ERROR_WIDTH)
		return false
	if img.get_height() != 128:
		_set_error(peError, ERROR_HEIGHT)
		return false
	if not FileAccess.file_exists(c_szFileName):
		_set_error(peError, ERROR_LOAD)
		return false
	m_pbySymbolBuf = FileAccess.get_file_as_bytes(c_szFileName)
	m_dwSymbolBufSize = m_pbySymbolBuf.size()
	m_dwSymbolCRC32 = CGuildMarkImage.CalcCRC32(m_pbySymbolBuf)
	_set_error(peError, ERROR_NONE)
	return true


static func _load_image_file(path: String) -> Image:
	if not FileAccess.file_exists(path):
		return null
	var raw: PackedByteArray = FileAccess.get_file_as_bytes(path)
	if raw.is_empty():
		return null
	var img := Image.new()
	var ext: String = path.get_extension().to_lower()
	var err: Error = ERR_INVALID_DATA
	if ext == "tga":
		err = img.load_tga_from_buffer(raw)
	elif ext == "png":
		err = img.load_png_from_buffer(raw)
	elif ext == "jpg" or ext == "jpeg":
		err = img.load_jpg_from_buffer(raw)
	elif ext == "bmp":
		err = img.load_bmp_from_buffer(raw)
	else:
		err = img.load_png_from_buffer(raw)
		if err != OK:
			err = img.load_tga_from_buffer(raw)
		if err != OK:
			err = img.load_jpg_from_buffer(raw)
	return img if err == OK else null


static func _set_error(peError: Array, code: int) -> void:
	if peError.size() > 0:
		peError[0] = code


# GuildMarkUploader.cpp:227 CGuildMarkUploader::__Inialize
func __Inialize() -> void:
	m_eState = STATE_OFFLINE
	m_dwGuildID = 0
	m_dwHandle = 0
	m_dwRandomKey = 0
	m_dwSymbolBufSize = 0
	m_dwSymbolCRC32 = 0
	m_pbySymbolBuf = PackedByteArray()


func __StateProcess() -> bool:
	match m_eState:
		STATE_LOGIN:
			return __LoginState_Process()
	return true


func __OfflineState_Set() -> void:
	__Inialize()


func __CompleteState_Set() -> void:
	m_eState = STATE_COMPLETE
	__OfflineState_Set()


func __LoginState_Set() -> void:
	m_eState = STATE_LOGIN


# GuildMarkUploader.cpp:271 CGuildMarkUploader::__LoginState_Process
func __LoginState_Process() -> bool:
	if not __AnalyzePacket(Packet.HEADER_GC_PHASE, GC_PHASE_SIZE, __LoginState_RecvPhase):
		return false
	if not __AnalyzePacket(Packet.HEADER_GC_HANDSHAKE, GC_HANDSHAKE_SIZE, __LoginState_RecvHandshake):
		return false
	if not __AnalyzePacket(Packet.HEADER_GC_PING, GC_PING_SIZE, __LoginState_RecvPing):
		return false
	return true


func __AnalyzePacket(uHeader: int, uPacketSize: int, cb: Callable) -> bool:
	var hdr: PackedByteArray = PeekBytes(1)
	if hdr.is_empty():
		return true
	if hdr[0] != uHeader:
		return true
	if not Peek(uPacketSize):
		return true
	return bool(cb.call())


# GuildMarkUploader.cpp:299 CGuildMarkUploader::__SendMarkPacket
func __SendMarkPacket() -> bool:
	return Send(EncodeMarkUpload(m_dwGuildID, m_kMark.m_apxBuf))


# GuildMarkUploader.cpp:314 CGuildMarkUploader::__SendSymbolPacket
func __SendSymbolPacket() -> bool:
	if m_pbySymbolBuf.is_empty():
		return false
	var pkt: PackedByteArray = EncodeSymbolUpload(m_dwGuildID, m_pbySymbolBuf)
	if not Send(pkt):
		return false
	__SendInternalBuffer()
	__CompleteState_Set()
	return true


# GuildMarkUploader.cpp:337 CGuildMarkUploader::__LoginState_RecvPhase
func __LoginState_RecvPhase() -> bool:
	var raw: PackedByteArray = RecvBytes(GC_PHASE_SIZE)
	if raw.size() != GC_PHASE_SIZE:
		return false
	if raw[1] == Packet.PHASE_LOGIN:
		if m_bEnableSecurityOnLogin and not IsSecurityMode():
			SetSecurityMode(true, "1234abcd5678efgh")
		if m_dwSendType == SEND_TYPE_MARK:
			return __SendMarkPacket()
		elif m_dwSendType == SEND_TYPE_SYMBOL:
			return __SendSymbolPacket()
	return true


# GuildMarkUploader.cpp:365 CGuildMarkUploader::__LoginState_RecvHandshake
func __LoginState_RecvHandshake() -> bool:
	if not Recv(GC_HANDSHAKE_SIZE):
		return false
	return Send(CGuildMarkDownloader.EncodeMarkLogin(m_dwHandle, m_dwRandomKey))


# GuildMarkUploader.cpp:384 CGuildMarkUploader::__LoginState_RecvPing
func __LoginState_RecvPing() -> bool:
	if not Recv(GC_PING_SIZE):
		return false
	if not Send(PackedByteArray([Packet.HEADER_CG_PONG])):
		return false
	if IsSecurityMode():
		return SendSequence()
	return true


# --- Wire Codec Helpers (matches crates/protocol/src/cg_mark.rs) ---

static func EncodeMarkUpload(guild_id: int, bgra_768: PackedByteArray) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(CG_MARK_UPLOAD_WIRE_SIZE)
	out[0] = Packet.HEADER_CG_MARK_UPLOAD
	out.encode_u32(1, guild_id & 0xFFFFFFFF)
	var copy_len: int = mini(bgra_768.size(), CGuildMarkImage.SGuildMark.BYTE_SIZE)
	for i in range(copy_len):
		out[5 + i] = bgra_768[i]
	return out


static func EncodeSymbolUpload(guild_id: int, raw_bytes: PackedByteArray) -> PackedByteArray:
	var total_size: int = CG_SYMBOL_UPLOAD_HEAD_SIZE + raw_bytes.size()
	var out := PackedByteArray()
	out.resize(CG_SYMBOL_UPLOAD_HEAD_SIZE)
	out[0] = Packet.HEADER_CG_GUILD_SYMBOL_UPLOAD
	out.encode_u16(1, total_size & 0xFFFF)
	out.encode_u32(3, guild_id & 0xFFFFFFFF)
	out.append_array(raw_bytes)
	return out


# --- Headless loopback test helpers ---

func StartLoopbackMarkUpload(dwHandle: int, dwRandomKey: int, dwGuildID: int, bgra_768: PackedByteArray) -> void:
	__OfflineState_Set()
	ClearRecvBuffer()
	m_sendBufOutputPos = 0
	m_sendBufInputPos = 0
	m_dwSendType = SEND_TYPE_MARK
	m_dwHandle = dwHandle & 0xFFFFFFFF
	m_dwRandomKey = dwRandomKey & 0xFFFFFFFF
	m_dwGuildID = dwGuildID & 0xFFFFFFFF
	m_kMark = CGuildMarkImage.SGuildMark.new()
	var copy_len: int = mini(bgra_768.size(), CGuildMarkImage.SGuildMark.BYTE_SIZE)
	for i in range(copy_len):
		m_kMark.m_apxBuf[i] = bgra_768[i]
	m_bEnableSecurityOnLogin = false
	__LoginState_Set()


func StartLoopbackSymbolUpload(dwHandle: int, dwRandomKey: int, dwGuildID: int, raw_bytes: PackedByteArray) -> void:
	__OfflineState_Set()
	ClearRecvBuffer()
	m_sendBufOutputPos = 0
	m_sendBufInputPos = 0
	m_dwSendType = SEND_TYPE_SYMBOL
	m_dwHandle = dwHandle & 0xFFFFFFFF
	m_dwRandomKey = dwRandomKey & 0xFFFFFFFF
	m_dwGuildID = dwGuildID & 0xFFFFFFFF
	m_pbySymbolBuf = raw_bytes.duplicate()
	m_dwSymbolBufSize = m_pbySymbolBuf.size()
	m_dwSymbolCRC32 = CGuildMarkImage.CalcCRC32(m_pbySymbolBuf)
	m_bEnableSecurityOnLogin = false
	__LoginState_Set()


func FeedRecvBytes(bytes: PackedByteArray) -> void:
	_RecvBufAppend(bytes)


func DrainSendBytes() -> PackedByteArray:
	var n: int = __GetSendBufferSize()
	if n <= 0:
		return PackedByteArray()
	var out: PackedByteArray = m_sendBuf.slice(m_sendBufOutputPos, m_sendBufInputPos)
	m_sendBufOutputPos = 0
	m_sendBufInputPos = 0
	return out
