## Port of CAccountConnector (source/UserInterface/AccountConnector.cpp and .h): the connection to
## the auth listener. It sends the account's login (TPacketCGLogin3) and, on TPacketGCAuthSuccess,
## hands the login key to CPythonNetworkStream and connects it to the Channel.
##
## The client key globals g_adwEncryptKey and g_adwDecryptKey and
## __BuildClientKey_20050304Myevan live in PythonPackModule.cpp:6-38 in the original; they are
## here, beside the class whose member the latter is.
class_name CAccountConnector
extends CNetworkStream

# AccountConnector.h:9 the state enum.
const STATE_OFFLINE := 0
const STATE_HANDSHAKE := 1
const STATE_AUTH := 2

# PythonPackModule.cpp:6 g_adwEncryptKey, :7 g_adwDecryptKey (CHINA_CRYPT_KEY).
static var g_adwEncryptKey: Array = [0, 0, 0, 0]
static var g_adwDecryptKey: Array = [0, 0, 0, 0]

static var ms_singleton: CAccountConnector = null

var m_eState := STATE_OFFLINE
var m_strID := ""
var m_strPassword := ""
var m_strAddr := ""
var m_iPort := 0
var m_isWaitKey := false
var m_poHandler: Variant = null


## CSingleton<CAccountConnector>::Instance.
static func Instance() -> CAccountConnector:
	if ms_singleton == null:
		CAccountConnector.new()
	return ms_singleton


# AccountConnector.cpp:507 CAccountConnector::CAccountConnector
func _init() -> void:
	super()
	ms_singleton = self
	m_poHandler = null
	m_strAddr = ""
	m_iPort = 0

	SetLoginInfo("", "")
	SetRecvBufferSize(1024 * 128)
	SetSendBufferSize(2048)
	__Inialize()


# AccountConnector.cpp:13 CAccountConnector::SetHandler. The handler is held weakly (a
# WeakRef), as every Python handler of the port is.
func SetHandler(poHandler: Variant) -> void:
	if poHandler == null or (poHandler is int and int(poHandler) == 0):
		m_poHandler = null
	elif poHandler is WeakRef:
		m_poHandler = poHandler
	elif poHandler is Object:
		m_poHandler = weakref(poHandler)
	else:
		m_poHandler = null


func __HasHandler() -> bool:
	return m_poHandler is WeakRef and (m_poHandler as WeakRef).get_ref() != null


# AccountConnector.cpp:18 CAccountConnector::SetLoginInfo
func SetLoginInfo(c_szName: String, c_szPwd: String) -> void:
	m_strID = c_szName
	m_strPassword = c_szPwd


# AccountConnector.cpp:25 CAccountConnector::ClearLoginInfo
func ClearLoginInfo() -> void:
	m_strPassword = ""


# AccountConnector.cpp:30 CAccountConnector::Connect(addr, port, accountAddr, accountPort), named
# ConnectAccount because GDScript cannot overload CNetworkStream::Connect. The europe locale is
# not YMIR, so the Myevan key replaces the one __BuildClientKey made.
func ConnectAccount(c_szAddr: String, iPort: int, c_szAccountAddr: String, iAccountPort: int) -> bool:
	__BuildClientKey()

	m_strAddr = c_szAddr
	m_iPort = iPort

	__OfflineState_Set()

	__BuildClientKey_20050304Myevan()

	return super.Connect(c_szAccountAddr, iAccountPort)


# AccountConnector.cpp:54 CAccountConnector::Disconnect
func Disconnect() -> void:
	super.Disconnect()
	__OfflineState_Set()


# AccountConnector.cpp:60 CAccountConnector::Process
func Process() -> void:
	super.Process()

	if not __StateProcess():
		__OfflineState_Set()
		Disconnect()


# AccountConnector.cpp:71 CAccountConnector::__StateProcess
func __StateProcess() -> bool:
	match m_eState:
		STATE_HANDSHAKE:
			return __HandshakeState_Process()
		STATE_AUTH:
			return __AuthState_Process()
	return true


# AccountConnector.cpp:86 CAccountConnector::__HandshakeState_Process
func __HandshakeState_Process() -> bool:
	if not __AnalyzePacket(Packet.HEADER_GC_PHASE, Packet.SizeOf("TPacketGCPhase"), __AuthState_RecvPhase):
		return false

	if not __AnalyzePacket(Packet.HEADER_GC_HANDSHAKE, Packet.SizeOf("TPacketGCHandshake"),
			__AuthState_RecvHandshake):
		return false

	if not __AnalyzePacket(Packet.HEADER_GC_PING, Packet.SizeOf("TPacketGCPing"), __AuthState_RecvPing):
		return false

	if not __AnalyzeVarSizePacket(Packet.HEADER_GC_HYBRIDCRYPT_KEYS, __AuthState_RecvHybridCryptKeys):
		return false

	if not __AnalyzeVarSizePacket(Packet.HEADER_GC_HYBRIDCRYPT_SDB, __AuthState_RecvHybridCryptSDB):
		return false

	return true


# AccountConnector.cpp:115 CAccountConnector::__AuthState_Process. The LOGIN_FAILURE step peeks
# sizeof(TPacketGCAuthSuccess) (6) and receives 10, as the original does (a Quirk: Recv waits
# for the 10).
func __AuthState_Process() -> bool:
	if not __AnalyzePacket(0, 1, __AuthState_RecvEmpty):
		return true

	if not __AnalyzePacket(Packet.HEADER_GC_PHASE, Packet.SizeOf("TPacketGCPhase"), __AuthState_RecvPhase):
		return false

	if not __AnalyzePacket(Packet.HEADER_GC_PING, Packet.SizeOf("TPacketGCPing"), __AuthState_RecvPing):
		return false

	if not __AnalyzePacket(Packet.HEADER_GC_AUTH_SUCCESS, Packet.SizeOf("TPacketGCAuthSuccess"),
			__AuthState_RecvAuthSuccess):
		return true

	if not __AnalyzePacket(Packet.HEADER_GC_LOGIN_FAILURE, Packet.SizeOf("TPacketGCAuthSuccess"),
			__AuthState_RecvAuthFailure):
		return true

	if not __AnalyzePacket(Packet.HEADER_GC_HANDSHAKE, Packet.SizeOf("TPacketGCHandshake"),
			__AuthState_RecvHandshake):
		return false

	if not __AnalyzePacket(Packet.HEADER_GC_PANAMA_PACK, Packet.SizeOf("TPacketGCPanamaPack"),
			__AuthState_RecvPanamaPack):
		return false

	if not __AnalyzeVarSizePacket(Packet.HEADER_GC_HYBRIDCRYPT_KEYS, __AuthState_RecvHybridCryptKeys):
		return false

	if not __AnalyzeVarSizePacket(Packet.HEADER_GC_HYBRIDCRYPT_SDB, __AuthState_RecvHybridCryptSDB):
		return false

	return true


# AccountConnector.cpp:156 CAccountConnector::__AuthState_RecvEmpty
func __AuthState_RecvEmpty() -> bool:
	Recv(1)
	return true


# AccountConnector.cpp:163 CAccountConnector::__AuthState_RecvPhase
func __AuthState_RecvPhase() -> bool:
	var kPacketPhase := RecvPacket("TPacketGCPhase")
	if kPacketPhase.is_empty():
		return false

	if int(kPacketPhase["phase"]) == Packet.PHASE_HANDSHAKE:
		__HandshakeState_Set()
	elif int(kPacketPhase["phase"]) == Packet.PHASE_AUTH:
		var key: Variant = CPythonNetworkStream._CallFree("LocaleService", "LocaleService_GetSecurityKey",
			[], CPythonNetworkStream.SECURITY_KEY_STRING_EUROPE)
		SetSecurityMode(true, key)

		var LoginPacket := {
			"header": Packet.HEADER_CG_LOGIN3,
			"name": CPythonNetworkStream.__StrNCpy(m_strID, Packet.ID_MAX_NUM),
			"pwd": CPythonNetworkStream.__StrNCpy(m_strPassword, Packet.PASS_MAX_NUM),
		}

		ClearLoginInfo()
		var rkNetStream := CPythonNetworkStream.Instance()
		rkNetStream.ClearLoginInfo()

		m_strPassword = ""

		LoginPacket["adwClientKey"] = g_adwEncryptKey.duplicate()
		LoginPacket["bLanguage"] = rkNetStream.GetLanguage()

		var ok := SendPacket("TPacketCGLogin3", LoginPacket)
		var pwd: PackedByteArray = LoginPacket["pwd"]
		pwd.fill(0)
		if not ok:
			return false

		if not SendSequence():
			return false

		__AuthState_Set()

	return true


# AccountConnector.cpp:217 CAccountConnector::__AuthState_RecvHandshake. PM2V1 (ADR-0010): the
# hello goes in place of the echo; a server that does not answer with its own hello is sent the
# echo instead.
func __AuthState_RecvHandshake() -> bool:
	var kPacketHandshake := RecvPacket("TPacketGCHandshake")
	if kPacketHandshake.is_empty():
		return false

	var dwTime := int(kPacketHandshake["dwTime"])
	var lDelta := int(kPacketHandshake["lDelta"])
	CPythonNetworkStream.ELTimer_SetServerMSec(dwTime + lDelta)

	kPacketHandshake["dwTime"] = (dwTime + lDelta + lDelta) & 0xFFFFFFFF
	kPacketHandshake["lDelta"] = 0

	var echo := Packet.Encode("TPacketGCHandshake", kPacketHandshake)
	if __PM2V1_Begin(int(kPacketHandshake["dwHandshake"]), echo):
		return true
	if not Send(echo):
		push_error(" CAccountConnector::__AuthState_RecvHandshake - SendHandshake Error")
		return false
	return true


# AccountConnector.cpp:247 CAccountConnector::__AuthState_RecvPanamaPack
func __AuthState_RecvPanamaPack() -> bool:
	var kPacket := RecvPacket("TPacketGCPanamaPack")
	if kPacket.is_empty():
		return false
	CPythonNetworkStream._CallInstance("CEterPackManager", "RegisterPack",
		[Packet.CString(kPacket["szPackName"]), "*", kPacket["abIV"]])
	return true


# AccountConnector.cpp:258 CAccountConnector::__AuthState_RecvHybridCryptKeys. The original
# receives iKeyStreamLen bytes, a length read from the wire, into a stream allocated for
# iTotalSize - 7 (a buffer overflow, a Defect): the allocated length is received instead.
func __AuthState_RecvHybridCryptKeys(iTotalSize: int) -> bool:
	var iFixedHeaderSize := Packet.SizeOf("TPacketGCHybridCryptKeys")
	if iTotalSize < iFixedHeaderSize or not Recv(iFixedHeaderSize):
		return false
	var pStream := RecvBytes(iTotalSize - iFixedHeaderSize)
	CPythonNetworkStream._CallInstance("CEterPackManager", "RetrieveHybridCryptPackKeys", [pStream])
	return true


# AccountConnector.cpp:274 CAccountConnector::__AuthState_RecvHybridCryptSDB (the same Defect,
# fixed the same way).
func __AuthState_RecvHybridCryptSDB(iTotalSize: int) -> bool:
	var iFixedHeaderSize := Packet.SizeOf("TPacketGCHybridSDB")
	if iTotalSize < iFixedHeaderSize or not Recv(iFixedHeaderSize):
		return false
	var pStream := RecvBytes(iTotalSize - iFixedHeaderSize)
	CPythonNetworkStream._CallInstance("CEterPackManager", "RetrieveHybridCryptPackSDB", [pStream])
	return true


# AccountConnector.cpp:291 CAccountConnector::__AuthState_RecvPing
func __AuthState_RecvPing() -> bool:
	if RecvPacket("TPacketGCPing").is_empty():
		return false
	__AuthState_SendPong()
	return true


# AccountConnector.cpp:302 CAccountConnector::__AuthState_SendPong
func __AuthState_SendPong() -> bool:
	if not SendPacket("TPacketCGPong", {"bHeader": Packet.HEADER_CG_PONG}):
		return false
	if IsSecurityMode():
		return SendSequence()
	return true


# AccountConnector.cpp:315 CAccountConnector::__AuthState_RecvAuthSuccess
func __AuthState_RecvAuthSuccess() -> bool:
	var kAuthSuccessPacket := RecvPacket("TPacketGCAuthSuccess")
	if kAuthSuccessPacket.is_empty():
		return false

	if not int(kAuthSuccessPacket["bResult"]):
		if __HasHandler():
			CWindow.CallHandler(m_poHandler, "OnLoginFailure", ["BESAMEKEY"])
	else:
		var dwLoginKey := int(kAuthSuccessPacket["dwLoginKey"])
		var dwPanamaKey := dwLoginKey ^ int(g_adwEncryptKey[0]) ^ int(g_adwEncryptKey[1]) \
			^ int(g_adwEncryptKey[2]) ^ int(g_adwEncryptKey[3])
		CPythonNetworkStream._CallInstance("CEterPackManager", "DecryptPackIV", [dwPanamaKey & 0xFFFFFFFF])

		var rkNet := CPythonNetworkStream.Instance()
		rkNet.SetLoginKey(dwLoginKey)
		rkNet.Connect(m_strAddr, m_iPort)

	Disconnect()
	__OfflineState_Set()
	return true


# AccountConnector.cpp:342 CAccountConnector::__AuthState_RecvAuthFailure
func __AuthState_RecvAuthFailure() -> bool:
	var packet_failure := RecvPacket("TPacketGCLoginFailure")
	if packet_failure.is_empty():
		return false
	if __HasHandler():
		CWindow.CallHandler(m_poHandler, "OnLoginFailure", [Packet.CString(packet_failure["szStatus"])])
	return true


# AccountConnector.cpp:417 CAccountConnector::__AnalyzePacket
func __AnalyzePacket(uHeader: int, uPacketSize: int, pfnDispatchPacket: Callable) -> bool:
	var bHeader := PeekBytes(1)
	if bHeader.is_empty():
		return true
	if int(bHeader[0]) != uHeader:
		return true
	if not Peek(uPacketSize):
		return true
	return pfnDispatchPacket.call()


# AccountConnector.cpp:432 CAccountConnector::__AnalyzeVarSizePacket
func __AnalyzeVarSizePacket(uHeader: int, pfnDispatchPacket: Callable) -> bool:
	var bHeader := PeekBytes(1)
	if bHeader.is_empty():
		return true
	if int(bHeader[0]) != uHeader:
		return true
	var dynamicHeader := PeekPacket("TDynamicSizePacketHeader")
	if dynamicHeader.is_empty():
		return true
	if not Peek(int(dynamicHeader["size"])):
		return true
	return pfnDispatchPacket.call(int(dynamicHeader["size"]))


# AccountConnector.cpp:453 CAccountConnector::__OfflineState_Set
func __OfflineState_Set() -> void:
	__Inialize()


# AccountConnector.cpp:458 CAccountConnector::__HandshakeState_Set
func __HandshakeState_Set() -> void:
	m_eState = STATE_HANDSHAKE


# AccountConnector.cpp:463 CAccountConnector::__AuthState_Set
func __AuthState_Set() -> void:
	m_eState = STATE_AUTH


# AccountConnector.cpp:468 CAccountConnector::OnConnectFailure
func OnConnectFailure() -> void:
	if __HasHandler():
		CWindow.CallHandler(m_poHandler, "OnConnectFailure", [])
	__OfflineState_Set()


# AccountConnector.cpp:476 CAccountConnector::OnConnectSuccess
func OnConnectSuccess() -> void:
	m_eState = STATE_HANDSHAKE


# AccountConnector.cpp:481 CAccountConnector::OnRemoteDisconnect
func OnRemoteDisconnect() -> void:
	__OfflineState_Set()


# AccountConnector.cpp:486 CAccountConnector::OnDisconnect
func OnDisconnect() -> void:
	__OfflineState_Set()


# AccountConnector.cpp:492 CAccountConnector::__BuildClientKey. The original draws the client key
# from random(), which is unseeded and predictable (a Defect: the key that wraps the Channel's
# TEA keys and the pack IV can be guessed); it is drawn from the platform's secure generator.
func __BuildClientKey() -> void:
	var drawn := Crypto.new().generate_random_bytes(16)
	for i in 4:
		g_adwEncryptKey[i] = drawn.decode_u32(i * 4)

	var c_pszKey := "JyTxtHljHJlVJHorRM301vf@4fvj10-v".to_ascii_buffer().slice(0, 16)
	g_adwDecryptKey = __TeaEncryptKey(g_adwEncryptKey, c_pszKey)


# AccountConnector.cpp:502 CAccountConnector::__Inialize
func __Inialize() -> void:
	m_eState = STATE_OFFLINE


# PythonPackModule.cpp:11 GetKey_20050304Myevan: the 1938-DWORD table as bytes. The loop bound
# BYTE(seed) is read again after each step, as the original's is.
static func GetKey_20050304Myevan() -> PackedByteArray:
	var s_adwKey := PackedByteArray()
	s_adwKey.resize(1938 * 4)
	var seed := 1491971513
	var i := 0
	while i < (seed & 0xFF):
		seed = (seed ^ 2148941891) & 0xFFFFFFFF
		seed = (seed + 3592385981) & 0xFFFFFFFF
		s_adwKey.encode_u32(i * 4, seed)
		i += 1
	return s_adwKey


# PythonPackModule.cpp:28 CAccountConnector::__BuildClientKey_20050304Myevan. The encrypt key is
# drawn from the secure generator in place of random() (the Defect __BuildClientKey records);
# the decrypt key is the encrypt key TEA-encrypted under bytes 37 to 52 of the Myevan table.
func __BuildClientKey_20050304Myevan() -> void:
	var c_pszKey := GetKey_20050304Myevan()
	for i in 4:
		g_adwEncryptKey[i] = c_pszKey.decode_u32(157 + i * 4)

	var drawn := Crypto.new().generate_random_bytes(16)
	for i in 4:
		g_adwEncryptKey[i] = drawn.decode_u32(i * 4)

	g_adwDecryptKey = __TeaEncryptKey(g_adwEncryptKey, c_pszKey.slice(37, 37 + 16))


# EterBase tea_encrypt(dst, src, key, 16) over a four-DWORD key.
static func __TeaEncryptKey(adwSrc: Array, abKey: PackedByteArray) -> Array:
	var src := PackedByteArray()
	src.resize(16)
	for i in 4:
		src.encode_u32(i * 4, int(adwSrc[i]) & 0xFFFFFFFF)
	var vfs := _VFS()
	var out: Array = [0, 0, 0, 0]
	if vfs == null:
		push_error("CAccountConnector: the VFS native helpers are missing")
		return out
	var dst: PackedByteArray = vfs.tea_encrypt(src, abKey.to_int32_array())
	if dst.size() < 16:
		return out
	for i in 4:
		out[i] = dst.decode_u32(i * 4)
	return out
