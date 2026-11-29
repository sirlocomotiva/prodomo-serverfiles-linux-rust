## Port of CGuildMarkDownloader (client/source/UserInterface/GuildMarkDownloader.h & .cpp).
## Connects to the mark server over CNetworkStream, exchanges HANDSHAKE/MARK_LOGIN/PHASE,
## downloads mark index lists and compressed mark blocks into CGuildMarkManager, and
## downloads guild symbol payloads. Wire layouts match crates/protocol/src/gc_mark.rs & cg_mark.rs.
class_name CGuildMarkDownloader
extends CNetworkStream

# GuildMarkDownloader.h:18
const STATE_OFFLINE := 0
const STATE_LOGIN := 1
const STATE_COMPLETE := 2

# GuildMarkDownloader.h:25
const TODO_RECV_NONE := 0
const TODO_RECV_MARK := 1
const TODO_RECV_SYMBOL := 2

# Wire header sizes (crates/protocol/src/gc_mark.rs & cg_mark.rs)
const GC_PHASE_SIZE := 2
const GC_HANDSHAKE_SIZE := 13
const GC_PING_SIZE := 1
const GC_MARK_IDXLIST_HEAD_SIZE := 7
const GC_MARK_BLOCK_HEAD_SIZE := 10
const GC_SYMBOL_DATA_HEAD_SIZE := 7

const CG_MARK_LOGIN_WIRE_SIZE := 9
const CG_MARK_IDXLIST_WIRE_SIZE := 1
const CG_MARK_CRCLIST_WIRE_SIZE := 322
const CG_SYMBOL_CRC_WIRE_SIZE := 13

static var _instance: CGuildMarkDownloader = null

var m_dwHandle: int = 0
var m_dwRandomKey: int = 0
var m_dwTodo: int = TODO_RECV_NONE
var m_kVec_dwGuildID: Array = []
var m_eState: int = STATE_OFFLINE
var m_currentRequestingImageIndex: int = 0
var m_bEnableSecurityOnLogin: bool = true
var m_bSaveToDiskOnRecv: bool = true


static func Instance() -> CGuildMarkDownloader:
	if _instance == null:
		_instance = CGuildMarkDownloader.new()
	return _instance


# GuildMarkDownloader.cpp:15 CGuildMarkDownloader::CGuildMarkDownloader
func _init() -> void:
	super()
	SetRecvBufferSize(640 * 1024)
	SetSendBufferSize(4096)
	__Initialize()


# GuildMarkDownloader.cpp:27 CGuildMarkDownloader::Connect (named ConnectMark to avoid GDScript overload clash)
func ConnectMark(c_rkNetAddr: Variant, dwHandle: int, dwRandomKey: int) -> bool:
	__OfflineState_Set()
	m_dwHandle = dwHandle & 0xFFFFFFFF
	m_dwRandomKey = dwRandomKey & 0xFFFFFFFF
	m_dwTodo = TODO_RECV_MARK
	var addr: Array = _ParseNetAddr(c_rkNetAddr)
	if str(addr[0]).is_empty() or int(addr[1]) <= 0:
		return false
	return super.Connect(str(addr[0]), int(addr[1]))


# GuildMarkDownloader.cpp:37 CGuildMarkDownloader::ConnectToRecvSymbol
func ConnectToRecvSymbol(c_rkNetAddr: Variant, dwHandle: int, dwRandomKey: int, c_rkVec_dwGuildID: Array) -> bool:
	__OfflineState_Set()
	m_dwHandle = dwHandle & 0xFFFFFFFF
	m_dwRandomKey = dwRandomKey & 0xFFFFFFFF
	m_dwTodo = TODO_RECV_SYMBOL
	m_kVec_dwGuildID = c_rkVec_dwGuildID.duplicate()
	var addr: Array = _ParseNetAddr(c_rkNetAddr)
	if str(addr[0]).is_empty() or int(addr[1]) <= 0:
		return false
	return super.Connect(str(addr[0]), int(addr[1]))


static func _ParseNetAddr(net_addr: Variant) -> Array:
	if net_addr is Array and (net_addr as Array).size() >= 2:
		return [str((net_addr as Array)[0]), int((net_addr as Array)[1])]
	if net_addr is Dictionary:
		var d: Dictionary = net_addr
		return [str(d.get("ip", d.get("addr", ""))), int(d.get("port", 0))]
	return ["", 0]


# GuildMarkDownloader.cpp:48 CGuildMarkDownloader::Process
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


# GuildMarkDownloader.cpp:79 CGuildMarkDownloader::__Initialize
func __Initialize() -> void:
	m_eState = STATE_OFFLINE
	m_currentRequestingImageIndex = 0
	m_dwHandle = 0
	m_dwRandomKey = 0
	m_dwTodo = TODO_RECV_NONE
	m_kVec_dwGuildID.clear()


func __StateProcess() -> bool:
	match m_eState:
		STATE_LOGIN:
			return __LoginState_Process()
		STATE_COMPLETE:
			return false
	return true


func __OfflineState_Set() -> void:
	__Initialize()


# GuildMarkDownloader.cpp:114 CGuildMarkDownloader::__CompleteState_Set
func __CompleteState_Set() -> void:
	m_eState = STATE_COMPLETE
	if CPythonCharacterManager.ms_singleton != null:
		CPythonCharacterManager.ms_singleton.RefreshAllGuildMark()


func __LoginState_Set() -> void:
	m_eState = STATE_LOGIN


# GuildMarkDownloader.cpp:125 CGuildMarkDownloader::__LoginState_Process
func __LoginState_Process() -> bool:
	var hdr_bytes: PackedByteArray = PeekBytes(1)
	if hdr_bytes.is_empty():
		return true
	var header: int = hdr_bytes[0]
	if IsSecurityMode() and header == 0:
		Recv(1)
		return true
	var needPacketSize: int = __GetPacketSize(header)
	if needPacketSize <= 0:
		return false
	if not Peek(needPacketSize):
		return true
	return __DispatchPacket(header)


# GuildMarkDownloader.cpp:154 CGuildMarkDownloader::__GetPacketSize
func __GetPacketSize(header: int) -> int:
	match header:
		Packet.HEADER_GC_PHASE:
			return GC_PHASE_SIZE
		Packet.HEADER_GC_HANDSHAKE:
			return GC_HANDSHAKE_SIZE
		Packet.HEADER_GC_PING:
			return GC_PING_SIZE
		Packet.HEADER_GC_MARK_IDXLIST:
			return GC_MARK_IDXLIST_HEAD_SIZE
		Packet.HEADER_GC_MARK_BLOCK:
			return GC_MARK_BLOCK_HEAD_SIZE
		Packet.HEADER_GC_GUILD_SYMBOL_DATA:
			return GC_SYMBOL_DATA_HEAD_SIZE
		Packet.HEADER_GC_MARK_DIFF_DATA:
			return 1
	return 0


# GuildMarkDownloader.cpp:181 CGuildMarkDownloader::__DispatchPacket
func __DispatchPacket(header: int) -> bool:
	match header:
		Packet.HEADER_GC_PHASE:
			return __LoginState_RecvPhase()
		Packet.HEADER_GC_HANDSHAKE:
			return __LoginState_RecvHandshake()
		Packet.HEADER_GC_PING:
			return __LoginState_RecvPing()
		Packet.HEADER_GC_MARK_IDXLIST:
			return __LoginState_RecvMarkIndex()
		Packet.HEADER_GC_MARK_BLOCK:
			return __LoginState_RecvMarkBlock()
		Packet.HEADER_GC_GUILD_SYMBOL_DATA:
			return __LoginState_RecvSymbolData()
		Packet.HEADER_GC_MARK_DIFF_DATA:
			return Recv(1)
	return false


# GuildMarkDownloader.cpp:209 CGuildMarkDownloader::__LoginState_RecvHandshake
func __LoginState_RecvHandshake() -> bool:
	var raw: PackedByteArray = RecvBytes(GC_HANDSHAKE_SIZE)
	if raw.size() != GC_HANDSHAKE_SIZE:
		return false
	return Send(EncodeMarkLogin(m_dwHandle, m_dwRandomKey))


# GuildMarkDownloader.cpp:226 CGuildMarkDownloader::__LoginState_RecvPing
func __LoginState_RecvPing() -> bool:
	if not Recv(GC_PING_SIZE):
		return false
	var pong := PackedByteArray([Packet.HEADER_CG_PONG])
	if not Send(pong):
		return false
	if IsSecurityMode():
		return SendSequence()
	return true


# GuildMarkDownloader.cpp:244 CGuildMarkDownloader::__LoginState_RecvPhase
func __LoginState_RecvPhase() -> bool:
	var raw: PackedByteArray = RecvBytes(GC_PHASE_SIZE)
	if raw.size() != GC_PHASE_SIZE:
		return false
	var phase: int = raw[1]
	if phase == Packet.PHASE_LOGIN:
		if m_bEnableSecurityOnLogin and not IsSecurityMode():
			SetSecurityMode(true, "1234abcd5678efgh")
		match m_dwTodo:
			TODO_RECV_MARK:
				return __SendMarkIDXList()
			TODO_RECV_SYMBOL:
				return __SendSymbolCRCList()
	return true


# GuildMarkDownloader.cpp:283 CGuildMarkDownloader::__SendMarkIDXList
func __SendMarkIDXList() -> bool:
	return Send(EncodeMarkIdxList())


# GuildMarkDownloader.cpp:293 CGuildMarkDownloader::__LoginState_RecvMarkIndex
func __LoginState_RecvMarkIndex() -> bool:
	var head: PackedByteArray = PeekBytes(GC_MARK_IDXLIST_HEAD_SIZE)
	if head.size() < GC_MARK_IDXLIST_HEAD_SIZE:
		return false
	var bufSize: int = head.decode_u32(1)
	if bufSize < GC_MARK_IDXLIST_HEAD_SIZE:
		return false
	if not Peek(bufSize):
		return true
	var full: PackedByteArray = RecvBytes(bufSize)
	var decoded: Dictionary = DecodeMarkIdxList(full)
	var mgr: CGuildMarkManager = CGuildMarkManager.Instance()
	var pairs: Array = decoded.get("pairs", [])
	for pair_v in pairs:
		var pair: Array = pair_v
		mgr.AddMarkIDByGuildID(int(pair[0]), int(pair[1]))
	mgr.LoadMarkImages()
	m_currentRequestingImageIndex = 0
	return __SendMarkCRCList()


# GuildMarkDownloader.cpp:324 CGuildMarkDownloader::__SendMarkCRCList
func __SendMarkCRCList() -> bool:
	var mgr: CGuildMarkManager = CGuildMarkManager.Instance()
	var crc_list: Array = mgr.GetBlockCRCList(m_currentRequestingImageIndex)
	if crc_list.size() != CGuildMarkImage.BLOCK_TOTAL_COUNT:
		__CompleteState_Set()
		return true
	var pkt: PackedByteArray = EncodeMarkCrcList(m_currentRequestingImageIndex, crc_list)
	m_currentRequestingImageIndex += 1
	return Send(pkt)


# GuildMarkDownloader.cpp:341 CGuildMarkDownloader::__LoginState_RecvMarkBlock
func __LoginState_RecvMarkBlock() -> bool:
	var head: PackedByteArray = PeekBytes(GC_MARK_BLOCK_HEAD_SIZE)
	if head.size() < GC_MARK_BLOCK_HEAD_SIZE:
		return false
	var bufSize: int = head.decode_u32(1)
	if bufSize < GC_MARK_BLOCK_HEAD_SIZE:
		return false
	if not Peek(bufSize):
		return true
	var full: PackedByteArray = RecvBytes(bufSize)
	var decoded: Dictionary = DecodeMarkBlock(full)
	var imgIdx: int = int(decoded.get("img_idx", 0))
	var blocks: Array = decoded.get("blocks", [])
	var mgr: CGuildMarkManager = CGuildMarkManager.Instance()
	for blk_v in blocks:
		var blk: Dictionary = blk_v
		var posBlock: int = int(blk["pos_block"])
		var comp: PackedByteArray = blk["comp_buf"]
		if comp.size() <= CGuildMarkImage.SGuildMarkBlock.MAX_COMP_SIZE:
			mgr.SaveBlockFromCompressedData(imgIdx, posBlock, comp, comp.size())

	if blocks.size() > 0 and m_bSaveToDiskOnRecv:
		mgr.SaveMarkImage(imgIdx)
		var imagePath: String = mgr.GetMarkImageFilename(imgIdx)
		if not imagePath.is_empty():
			var res_mgr := CResourceManager.Instance()
			if res_mgr != null and res_mgr.has_method("GetResourcePointer"):
				var pRes: Variant = res_mgr.GetResourcePointer(imagePath)
				if pRes != null and pRes is CGraphicImage:
					(pRes as CGraphicImage).Reload()

	if m_currentRequestingImageIndex < mgr.GetMarkImageCount():
		return __SendMarkCRCList()
	__CompleteState_Set()
	return true


# GuildMarkDownloader.cpp:474 CGuildMarkDownloader::__SendSymbolCRCList
func __SendSymbolCRCList() -> bool:
	var mgr: CGuildMarkManager = CGuildMarkManager.Instance()
	for gid_v in m_kVec_dwGuildID:
		var gid: int = int(gid_v)
		var sym: Dictionary = mgr.GetGuildSymbol(gid)
		var raw: PackedByteArray = sym.get("raw", PackedByteArray())
		var crc: int = int(sym.get("crc", 0))
		if not Send(EncodeSymbolCrc(gid, crc, raw.size())):
			return false
	return true


# GuildMarkDownloader.cpp:498 CGuildMarkDownloader::__LoginState_RecvSymbolData
func __LoginState_RecvSymbolData() -> bool:
	var head: PackedByteArray = PeekBytes(GC_SYMBOL_DATA_HEAD_SIZE)
	if head.size() < GC_SYMBOL_DATA_HEAD_SIZE:
		return true
	var pktSize: int = head.decode_u16(1)
	if pktSize < GC_SYMBOL_DATA_HEAD_SIZE:
		return false
	if pktSize > GetRecvBufferSize():
		return true
	var full: PackedByteArray = RecvBytes(pktSize)
	var decoded: Dictionary = DecodeSymbolData(full)
	var dwGuildID: int = int(decoded["guild_id"])
	var payload: PackedByteArray = decoded["data"]
	CGuildMarkManager.Instance().UploadSymbol(dwGuildID, payload)
	if m_bSaveToDiskOnRecv:
		var sym_dir: String = CGuildMarkManager.Instance().m_baseDir
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(sym_dir))
		var f: FileAccess = FileAccess.open("%s/guild_symbol_%d.bin" % [sym_dir, dwGuildID], FileAccess.WRITE)
		if f != null:
			f.store_buffer(payload)
			f.close()
	return true


# --- Wire Codec Helpers (exact match to crates/protocol/src/cg_mark.rs & gc_mark.rs) ---

static func EncodeMarkLogin(handle: int, random_key: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(CG_MARK_LOGIN_WIRE_SIZE)
	out[0] = Packet.HEADER_CG_MARK_LOGIN
	out.encode_u32(1, handle & 0xFFFFFFFF)
	out.encode_u32(5, random_key & 0xFFFFFFFF)
	return out


static func EncodeMarkIdxList() -> PackedByteArray:
	return PackedByteArray([Packet.HEADER_CG_MARK_IDXLIST])


static func EncodeMarkCrcList(img_idx: int, crc_list: Array) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(CG_MARK_CRCLIST_WIRE_SIZE)
	out[0] = Packet.HEADER_CG_MARK_CRCLIST
	out[1] = img_idx & 0xFF
	for i in range(CGuildMarkImage.BLOCK_TOTAL_COUNT):
		var c: int = int(crc_list[i]) & 0xFFFFFFFF if i < crc_list.size() else 0
		out.encode_u32(2 + i * 4, c)
	return out


static func EncodeSymbolCrc(guild_id: int, crc: int, byte_size: int) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(CG_SYMBOL_CRC_WIRE_SIZE)
	out[0] = Packet.HEADER_CG_GUILD_SYMBOL_CRC
	out.encode_u32(1, guild_id & 0xFFFFFFFF)
	out.encode_u32(5, crc & 0xFFFFFFFF)
	out.encode_u32(9, byte_size & 0xFFFFFFFF)
	return out


static func DecodeMarkIdxList(raw: PackedByteArray) -> Dictionary:
	if raw.size() < GC_MARK_IDXLIST_HEAD_SIZE or raw[0] != Packet.HEADER_GC_MARK_IDXLIST:
		return {}
	var buf_size: int = raw.decode_u32(1)
	var count: int = raw.decode_u16(5)
	var pairs: Array = []
	var at: int = GC_MARK_IDXLIST_HEAD_SIZE
	for _i in range(count):
		if at + 4 > raw.size():
			break
		pairs.append([raw.decode_u16(at), raw.decode_u16(at + 2)])
		at += 4
	return {"buf_size": buf_size, "count": count, "pairs": pairs}


static func DecodeMarkBlock(raw: PackedByteArray) -> Dictionary:
	if raw.size() < GC_MARK_BLOCK_HEAD_SIZE or raw[0] != Packet.HEADER_GC_MARK_BLOCK:
		return {}
	var buf_size: int = raw.decode_u32(1)
	var img_idx: int = raw[5]
	var count: int = raw.decode_u32(6)
	var blocks: Array = []
	var at: int = GC_MARK_BLOCK_HEAD_SIZE
	for _i in range(count):
		if at + 5 > raw.size():
			break
		var pos_block: int = raw[at]
		var comp_size: int = raw.decode_u32(at + 1)
		at += 5
		if at + comp_size > raw.size():
			break
		blocks.append({
			"pos_block": pos_block,
			"comp_size": comp_size,
			"comp_buf": raw.slice(at, at + comp_size),
		})
		at += comp_size
	return {"buf_size": buf_size, "img_idx": img_idx, "count": count, "blocks": blocks}


static func DecodeSymbolData(raw: PackedByteArray) -> Dictionary:
	if raw.size() < GC_SYMBOL_DATA_HEAD_SIZE or raw[0] != Packet.HEADER_GC_GUILD_SYMBOL_DATA:
		return {}
	var pkt_size: int = raw.decode_u16(1)
	var guild_id: int = raw.decode_u32(3)
	var data_end: int = mini(raw.size(), pkt_size)
	return {
		"size": pkt_size,
		"guild_id": guild_id,
		"data": raw.slice(GC_SYMBOL_DATA_HEAD_SIZE, data_end),
	}


# --- Headless loopback test helpers ---

func StartLoopbackSession(todo: int, dwHandle: int, dwRandomKey: int, guild_ids: Array = []) -> void:
	__OfflineState_Set()
	ClearRecvBuffer()
	m_sendBufOutputPos = 0
	m_sendBufInputPos = 0
	m_dwHandle = dwHandle & 0xFFFFFFFF
	m_dwRandomKey = dwRandomKey & 0xFFFFFFFF
	m_dwTodo = todo
	m_kVec_dwGuildID = guild_ids.duplicate()
	m_bEnableSecurityOnLogin = false
	m_bSaveToDiskOnRecv = false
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
