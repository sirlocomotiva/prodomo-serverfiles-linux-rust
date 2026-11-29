## Port of the "net" module (source/UserInterface/PythonNetworkStreamModule.cpp). Functions are ported by the ports that need them.
class_name net
extends net_constants

# --- Ported with the intro (net-core, G3) -----------------------------------------------------
# A call whose arguments the original refuses (Py_BuildException, Py_BadArgument) reports the
# error with push_error and returns null. Python handler objects are held as WeakRefs.

# PythonNetworkStreamModule.cpp:9 gs_stServerInfo, :11 g_kList_strCommand.
static var gs_stServerInfo := ""
static var g_kList_strCommand: Array = []


static func __BuildException(c_szFunc: String) -> Variant:
	push_error("net.%s: bad arguments" % c_szFunc)
	return null


# PythonNetworkStreamModule.cpp:13 netGetBettingGuildWarValue
static func GetBettingGuildWarValue(szName: String) -> int:
	return CPythonNetworkStream.Instance().EXPORT_GetBettingGuildWarValue(szName)


# PythonNetworkStreamModule.cpp:24 netSetServerInfo
static func SetServerInfo(szFileName: String) -> void:
	gs_stServerInfo = szFileName


# PythonNetworkStreamModule.cpp:34 netGetServerInfo
static func GetServerInfo() -> String:
	return gs_stServerInfo


# PythonNetworkStreamModule.cpp:128 netPreserveServerCommand
static func PreserveServerCommand(szLine: String) -> void:
	g_kList_strCommand.push_back(szLine)


# PythonNetworkStreamModule.cpp:139 netGetPreservedServerCommand
static func GetPreservedServerCommand() -> String:
	if g_kList_strCommand.is_empty():
		return ""
	return String(g_kList_strCommand.pop_front())


# PythonNetworkStreamModule.cpp:150 netStartGame
static func StartGame() -> void:
	var rkNetStream := CPythonNetworkStream.Instance()
	rkNetStream.StartGame()
	rkNetStream.SetLoadingState(true)


# PythonNetworkStreamModule.cpp:180 netLoadInsultList
static func LoadInsultList(szFileName: String) -> int:
	return int(CPythonNetworkStream.Instance().LoadInsultList(szFileName))


# PythonNetworkStreamModule.cpp:190 netUploadMark
static func UploadMark(szFileName: String) -> int:
	return CPythonNetworkStream.Instance().UploadMark(szFileName)


# PythonNetworkStreamModule.cpp:200 netUploadSymbol
static func UploadSymbol(szFileName: String) -> int:
	return CPythonNetworkStream.Instance().UploadSymbol(szFileName)


# PythonNetworkStreamModule.cpp:210 netGetLoginID
static func GetLoginID() -> String:
	return CPythonNetworkStream.Instance().GetLoginId()


# PythonNetworkStreamModule.cpp:216 netGetGuildID
static func GetGuildID() -> int:
	return CPythonNetworkStream.Instance().GetGuildID()


# PythonNetworkStreamModule.cpp:222 netGetEmpireID
static func GetEmpireID() -> int:
	return CPythonNetworkStream.Instance().GetEmpireID()


# PythonNetworkStreamModule.cpp:228 netGetMainActorVID
static func GetMainActorVID() -> int:
	return CPythonNetworkStream.Instance().GetMainActorVID()


# PythonNetworkStreamModule.cpp:243 netGetMainActorRace
static func GetMainActorRace() -> int:
	return CPythonNetworkStream.Instance().GetMainActorRace()


# PythonNetworkStreamModule.cpp:249 netGetMainActorEmpire
static func GetMainActorEmpire() -> int:
	return CPythonNetworkStream.Instance().GetMainActorEmpire()


# PythonNetworkStreamModule.cpp:255 netGetMainActorSkillGroup
static func GetMainActorSkillGroup() -> int:
	return CPythonNetworkStream.Instance().GetMainActorSkillGroup()


# PythonNetworkStreamModule.cpp:261 netIsSelectedEmpire
static func IsSelectedEmpire() -> int:
	return int(CPythonNetworkStream.Instance().IsSelectedEmpire())


# PythonNetworkStreamModule.cpp:268 netGetAccountCharacterSlotDataInteger. UINT is returned
# through "i", so a value above 2^31 - 1 reaches Python negative.
static func GetAccountCharacterSlotDataInteger(nIndex: int, nType: int) -> int:
	var uResult := CPythonNetworkStream.Instance().GetAccountCharacterSlotDatau(nIndex, nType) & 0xFFFFFFFF
	return uResult - 0x100000000 if uResult >= 0x80000000 else uResult


# PythonNetworkStreamModule.cpp:283 netGetAccountCharacterSlotDataString
static func GetAccountCharacterSlotDataString(nIndex: int, nType: int) -> String:
	return CPythonNetworkStream.Instance().GetAccountCharacterSlotDataz(nIndex, nType)


# PythonNetworkStreamModule.cpp:298 netGetFieldMusicFileName
static func GetFieldMusicFileName() -> String:
	return CPythonNetworkStream.Instance().GetFieldMusicFileName()


# PythonNetworkStreamModule.cpp:304 netGetFieldMusicVolume
static func GetFieldMusicVolume() -> float:
	return CPythonNetworkStream.Instance().GetFieldMusicVolume()


# PythonNetworkStreamModule.cpp:311 netSetPhaseWindow
static func SetPhaseWindow(ePhaseWnd: int, poPhaseWnd: Variant) -> void:
	CPythonNetworkStream.Instance().SetPhaseWindow(ePhaseWnd, poPhaseWnd)


# PythonNetworkStreamModule.cpp:326 netClearPhaseWindow
static func ClearPhaseWindow(ePhaseWnd: int, poPhaseWnd: Variant) -> void:
	CPythonNetworkStream.Instance().ClearPhaseWindow(ePhaseWnd, poPhaseWnd)


# PythonNetworkStreamModule.cpp:341 netSetServerCommandParserWindow
static func SetServerCommandParserWindow(poPhaseWnd: Variant) -> void:
	CPythonNetworkStream.Instance().SetServerCommandParserWindow(poPhaseWnd)


# PythonNetworkStreamModule.cpp:352 netSetAccountConnectorHandler
static func SetAccountConnectorHandler(poPhaseWnd: Variant) -> void:
	CAccountConnector.Instance().SetHandler(poPhaseWnd)


# PythonNetworkStreamModule.cpp:363 netSetHandler
static func SetHandler(poHandler: Variant) -> void:
	CPythonNetworkStream.Instance().SetHandler(poHandler)


# PythonNetworkStreamModule.cpp:375 netSetTCPRecvBufferSize
static func SetTCPRecvBufferSize(bufSize: int) -> void:
	CPythonNetworkStream.Instance().SetRecvBufferSize(bufSize)


# PythonNetworkStreamModule.cpp:385 netSetTCPSendBufferSize
static func SetTCPSendBufferSize(bufSize: int) -> void:
	CPythonNetworkStream.Instance().SetSendBufferSize(bufSize)


# PythonNetworkStreamModule.cpp:396 netSetUDPRecvBufferSize (its body is commented out).
static func SetUDPRecvBufferSize(_bufSize: int) -> void:
	pass


# PythonNetworkStreamModule.cpp:406 netSetMarkServer
static func SetMarkServer(szAddr: String, port: int) -> void:
	CPythonNetworkStream.Instance().SetMarkServer(szAddr, port)


# PythonNetworkStreamModule.cpp:421 netConnectTCP
static func ConnectTCP(szAddr: String, port: int) -> void:
	CPythonNetworkStream.Instance().ConnectLoginServer(szAddr, port)


# PythonNetworkStreamModule.cpp:436 netConnectUDP (its body is commented out).
static func ConnectUDP(_c_szIP: String, _iPort: int) -> void:
	pass


# PythonNetworkStreamModule.cpp:449 netConnectToAccountServer
static func ConnectToAccountServer(addr: String, port: int, account_addr: String, account_port: int) -> void:
	CAccountConnector.Instance().ConnectAccount(addr, port, account_addr, account_port)


# PythonNetworkStreamModule.cpp:495 netSetLoginInfo
static func SetLoginInfo(szName: String, szPwd: String) -> void:
	CPythonNetworkStream.Instance().SetLoginInfo(szName, szPwd)
	CAccountConnector.Instance().SetLoginInfo(szName, szPwd)


# PythonNetworkStreamModule.cpp:512 netSetOfflinePhase
static func SetOfflinePhase() -> void:
	CPythonNetworkStream.Instance().SetOffLinePhase()


# PythonNetworkStreamModule.cpp:519 netSendSelectEmpirePacket
static func SendSelectEmpirePacket(iEmpireIndex: int) -> void:
	CPythonNetworkStream.Instance().SendSelectEmpirePacket(iEmpireIndex)


# PythonNetworkStreamModule.cpp:530 netSendLoginPacket
static func SendLoginPacket(szName: String, szPwd: String) -> void:
	CPythonNetworkStream.Instance().SendLoginPacket(szName, szPwd)


# PythonNetworkStreamModule.cpp:545 netDirectEnter
static func DirectEnter(nChrSlot: int) -> void:
	CPythonNetworkStream.Instance().ConnectGameServer(nChrSlot)


# PythonNetworkStreamModule.cpp:556 netSendSelectCharacterPacket
static func SendSelectCharacterPacket(Index: int) -> void:
	CPythonNetworkStream.Instance().SendSelectCharacterPacket(Index & 0xFF)


# PythonNetworkStreamModule.cpp:567 netSendChangeNamePacket
static func SendChangeNamePacket(iIndex: int, szName: String) -> void:
	CPythonNetworkStream.Instance().SendChangeNamePacket(iIndex & 0xFF, szName)


# PythonNetworkStreamModule.cpp:581 netEnableChatInsultFilter
static func EnableChatInsultFilter(nEnable: int) -> void:
	CPythonNetworkStream.Instance().EnableChatInsultFilter(nEnable != 0)


# PythonNetworkStreamModule.cpp:592 netIsChatInsultIn
static func IsChatInsultIn(szMsg: String) -> int:
	return int(CPythonNetworkStream.Instance().IsChatInsultIn(szMsg))


# PythonNetworkStreamModule.cpp:603 netIsInsultIn
static func IsInsultIn(szMsg: String) -> int:
	return int(CPythonNetworkStream.Instance().IsInsultIn(szMsg))


# PythonNetworkStreamModule.cpp:667 netSendCreateCharacterPacket. The original refuses a slot
# with `index<0 && index>3`, which is never true, so any int reaches the record as a BYTE (a
# Defect): the slot is refused outside 0..3.
static func SendCreateCharacterPacket(index: int, name: String, job: int, shape: int, stat1: int,
		stat2: int, stat3: int, stat4: int) -> Variant:
	if index < 0 or index > 3:
		return __BuildException("SendCreateCharacterPacket")
	CPythonNetworkStream.Instance().SendCreateCharacterPacket(index, name, job & 0xFF, shape & 0xFF,
		stat1, stat2, stat3, stat4)
	return null


# PythonNetworkStreamModule.cpp:707 netSendDestroyCharacterPacket (the same Defect, fixed the
# same way).
static func SendDestroyCharacterPacket(index: int, szPrivateCode: String) -> Variant:
	if index < 0 or index > 3:
		return __BuildException("SendDestroyCharacterPacket")
	CPythonNetworkStream.Instance().SendDestroyCharacterPacket(index, szPrivateCode)
	return null


# PythonNetworkStreamModule.cpp:725 netSendEnterGamePacket
static func SendEnterGamePacket() -> void:
	CPythonNetworkStream.Instance().SendEnterGame()


# PythonNetworkStreamModule.cpp:1094 netExitApplication
static func ExitApplication() -> void:
	CPythonNetworkStream.Instance().ExitApplication()


# PythonNetworkStreamModule.cpp:1101 netExitGame
static func ExitGame() -> void:
	CPythonNetworkStream.Instance().ExitGame()


# PythonNetworkStreamModule.cpp:1108 netLogOutGame
static func LogOutGame() -> void:
	CPythonNetworkStream.Instance().LogOutGame()


# PythonNetworkStreamModule.cpp:1115 netDisconnect
static func Disconnect() -> void:
	var rkNetStream := CPythonNetworkStream.Instance()
	rkNetStream.SetOffLinePhase()
	rkNetStream.Disconnect()


# PythonNetworkStreamModule.cpp:1124 netIsConnect
static func IsConnect() -> int:
	return int(CPythonNetworkStream.Instance().IsOnline())


# PythonNetworkStreamModule.cpp:1879 netSetMapIndex
static func SetMapIndex(iMapIndex: int) -> void:
	CPythonNetworkStream.Instance().SetMapIndex(iMapIndex)


# PythonNetworkStreamModule.cpp:1891 netGetMapIndex
static func GetMapIndex() -> int:
	return CPythonNetworkStream.Instance().GetMapIndex()


# PythonNetworkStreamModule.cpp:1897 netSetChannelNumber
static func SetChannelNumber(bChannelNumber: int) -> void:
	CPythonNetworkStream.Instance().SetChannelNumber(bChannelNumber & 0xFF)


# PythonNetworkStreamModule.cpp:1909 netGetChannelNumber
static func GetChannelNumber() -> int:
	return CPythonNetworkStream.Instance().GetChannelNumber()


# PythonNetworkStreamModule.cpp:1963 netGameAlreadyLoaded
static func GameAlreadyLoaded() -> int:
	return int(CPythonNetworkStream.Instance().GetLoadingState())


# PythonNetworkStreamModule.cpp:1968 netStartingLoadingWarpingPhase. Warp is the game port's.
static func StartingLoadingWarpingPhase(bCharacterSlot: int, _bRaceIndex: int, _bSkillGroupIndex: int,
		_bEmpireIndex: int, iPlayerX: int, iPlayerY: int) -> void:
	var rkNetStream := CPythonNetworkStream.Instance()
	rkNetStream._CallGame("Warp", [iPlayerX, iPlayerY])
	rkNetStream.SendSelectCharacterPacket(bCharacterSlot & 0xFF)


# PythonNetworkStreamModule.cpp:1987 netLoadFinishWarpingPlayer
static func LoadFinishWarpingPlayer(iPlayerX: int, iPlayerY: int) -> void:
	CPythonNetworkStream.Instance()._CallGame("Warp", [iPlayerX, iPlayerY])


# PythonNetworkStreamModule.cpp:2056 netGetLanguage
static func GetLanguage() -> int:
	return CPythonNetworkStream.Instance().GetLanguage()


# PythonNetworkStreamModule.cpp:2062 netSetLanguage
static func SetLanguage(bLanguage: int) -> void:
	CPythonNetworkStream.Instance().SetLanguage(bLanguage & 0xFF)
