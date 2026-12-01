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


# PythonNetworkStreamModule.cpp:396 netSetUDPRecvBufferSize
static func SetUDPRecvBufferSize(bufSize: int) -> void:
	CPythonNetworkStream._CallInstance("CPythonNetworkDatagram", "SetRecvBufferSize", [bufSize])


# PythonNetworkStreamModule.cpp:406 netSetMarkServer
static func SetMarkServer(szAddr: String, port: int) -> void:
	CPythonNetworkStream.Instance().SetMarkServer(szAddr, port)


# PythonNetworkStreamModule.cpp:421 netConnectTCP
static func ConnectTCP(szAddr: String, port: int) -> void:
	CPythonNetworkStream.Instance().ConnectLoginServer(szAddr, port)


# PythonNetworkStreamModule.cpp:436 netConnectUDP
static func ConnectUDP(c_szIP: String, iPort: int) -> void:
	CPythonNetworkStream._CallInstance("CPythonNetworkDatagram", "SetConnection", [c_szIP, iPort])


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


# --- Game-phase functions (G4) ----------------------------------------------------------------

static func _ItemPos(a: Variant, b: Variant = null) -> Dictionary:
	if b == null:
		return {"window_type": 1, "cell": int(a)}
	return {"window_type": int(a), "cell": int(b)}


# PythonNetworkStreamModule.cpp netSendAuraRefineCheckIn
static func SendAuraRefineCheckIn(a: Variant, b: Variant, c: Variant, d: Variant = null, e: Variant = null) -> void:
	if d != null and e != null:
		CPythonNetworkStream.Instance().SendAuraRefineCheckIn(_ItemPos(a, b), _ItemPos(c, d), int(e))
		return
	var src: Dictionary = a if a is Dictionary else (_ItemPos(a[0], a[1]) if a is Array else _ItemPos(a))
	var dst: Dictionary = b if b is Dictionary else (_ItemPos(b[0], b[1]) if b is Array else {"window_type": GameType.AURA_REFINE, "cell": int(b)})
	CPythonNetworkStream.Instance().SendAuraRefineCheckIn(src, dst, int(c))


# PythonNetworkStreamModule.cpp netSendAuraRefineCheckOut
static func SendAuraRefineCheckOut(a: Variant, b: Variant, c: Variant = null) -> void:
	if c != null:
		CPythonNetworkStream.Instance().SendAuraRefineCheckOut(_ItemPos(a, b), int(c))
		return
	var dst: Dictionary = a if a is Dictionary else (_ItemPos(a[0], a[1]) if a is Array else {"window_type": GameType.AURA_REFINE, "cell": int(a)})
	CPythonNetworkStream.Instance().SendAuraRefineCheckOut(dst, int(b))


# PythonNetworkStreamModule.cpp netSendAuraRefineAccept
static func SendAuraRefineAccept(bType: int) -> void:
	CPythonNetworkStream.Instance().SendAuraRefineAccept(bType)


# PythonNetworkStreamModule.cpp netSendAuraRefineCancel
static func SendAuraRefineCancel() -> void:
	CPythonNetworkStream.Instance().SendAuraRefineCancel()


# PythonNetworkStreamModule.cpp netSendRequestEventQuest
static func SendRequestEventQuest(szString: String) -> void:
	CPythonNetworkStream.Instance().SendRequestEventQuest(szString)


# PythonNetworkStreamModule.cpp netSendRequestEventData
static func SendRequestEventData(iMonth: int) -> void:
	CPythonNetworkStream.Instance().SendRequestEventData(iMonth)


# PythonNetworkStreamModule.cpp netSendAttr67AddPacket
static func SendAttr67AddPacket(a: Variant = null, b: Variant = null, c: Variant = null, d: Variant = null, e: Variant = null, f: Variant = null) -> void:
	var data := {"wRegistItemPos": 0, "byMaterialCount": 0, "wSupportItemPos": 0, "bySupportItemCount": 0}
	var bAddPacket := false
	if e != null and f != null:
		data = {"wRegistItemPos": int(b), "byMaterialCount": int(c), "wSupportItemPos": int(f), "bySupportItemCount": int(d)}
		bAddPacket = true
	elif a != null and b != null and c != null and d != null:
		data = {"wRegistItemPos": int(a), "byMaterialCount": int(b), "wSupportItemPos": int(c), "bySupportItemCount": int(d)}
		bAddPacket = true
	CPythonNetworkStream.Instance().SendAttr67AddPacket(data, bAddPacket)


# PythonNetworkStreamModule.cpp netSendAttr67ClosePacket
static func SendAttr67ClosePacket() -> void:
	CPythonNetworkStream.Instance().SendAttr67ClosePacket()


# PythonNetworkStreamModule.cpp netSendChangeLanguagePacket
static func SendChangeLanguagePacket(bLanguage: int) -> void:
	CPythonNetworkStream.Instance().SendChangeLanguagePacket(bLanguage)


# PythonNetworkStreamModule.cpp netSendWhisperDetails
static func SendWhisperDetails(szName: String) -> void:
	CPythonNetworkStream.Instance().SendWhisperDetails(szName)


# PythonNetworkStreamModule.cpp netWarp
static func Warp(iX: int, iY: int) -> void:
	CPythonNetworkStream.Instance().Warp(iX, iY)


# PythonNetworkStreamModule.cpp:173 netIsTest: __TEST__ undefined in release build.
static func IsTest() -> int:
	return 0


# PythonNetworkStreamModule.cpp netToggleGameDebugInfo
static func ToggleGameDebugInfo() -> void:
	CPythonNetworkStream.Instance().ToggleGameDebugInfo()


# PythonNetworkStreamModule.cpp netTargetInfoLoad
static func SendTargetInfoLoad(dwVID: int) -> void:
	CPythonNetworkStream.Instance().SendTargetInfoLoadPacket(dwVID)


# PythonNetworkStreamModule.cpp netSendWorldBossRequestInfo
static func SendWorldBossRequestInfo() -> void:
	CPythonNetworkStream.Instance().SendWorldBossRequestInfo()


# PythonNetworkStreamModule.cpp netSendWorldBossGetReward
static func SendWorldBossGetReward() -> void:
	CPythonNetworkStream.Instance().SendWorldBossGetReward()


# PythonNetworkStreamModule.cpp netSendWorldBossRanking
static func SendWorldBossRanking() -> void:
	CPythonNetworkStream.Instance().SendWorldBossRanking()


# PythonNetworkStreamModule.cpp netSendItemUsePacket
static func SendItemUsePacket(a: int, b: Variant = null) -> void:
	CPythonNetworkStream.Instance().SendItemUsePacket(_ItemPos(a, b))


# PythonNetworkStreamModule.cpp netSendItemUseToItemPacket
static func SendItemUseToItemPacket(a: int, b: int, c: Variant = null, d: Variant = null) -> void:
	if c == null:
		CPythonNetworkStream.Instance().SendItemUseToItemPacket(_ItemPos(a), _ItemPos(b))
	else:
		CPythonNetworkStream.Instance().SendItemUseToItemPacket(_ItemPos(a, b), _ItemPos(c, d))


# PythonNetworkStreamModule.cpp netEnvanterpaketi
static func Envanter_genislet() -> void:
	CPythonNetworkStream.Instance().Envanter_paketi()


# PythonNetworkStreamModule.cpp netSendItemDropPacket
static func SendItemDropPacket(a: int, b: Variant = null) -> void:
	CPythonNetworkStream.Instance().SendItemDropPacket(_ItemPos(a, b), 0)


# PythonNetworkStreamModule.cpp netSendItemDropPacketNew
static func SendItemDropPacketNew(a: int, b: int, c: Variant = null) -> void:
	if c == null:
		CPythonNetworkStream.Instance().SendItemDropPacketNew(_ItemPos(a), 0, b)
	else:
		CPythonNetworkStream.Instance().SendItemDropPacketNew(_ItemPos(a, b), 0, int(c))


# PythonNetworkStreamModule.cpp netSendClosePrivateShopPacket
static func SendClosePrivateShopPacket() -> void:
	CPythonNetworkStream.Instance().SendClosePrivateShopPacket()


# PythonNetworkStreamModule.cpp netSendClosePrivateShopPanelPacket
static func SendClosePrivateShopPanelPacket() -> void:
	CPythonNetworkStream.Instance().SendClosePrivateShopPanelPacket()


# PythonNetworkStreamModule.cpp netSendOpenPrivateShopPanelPacket
static func SendOpenPrivateShopPanelPacket() -> void:
	CPythonNetworkStream.Instance().SendOpenPrivateShopPanelPacket()


# PythonNetworkStreamModule.cpp netSendPrivateShopStartPacket
static func SendPrivateShopStartPacket(dwVID: int) -> void:
	CPythonNetworkStream.Instance().SendPrivateShopStartPacket(dwVID)


# PythonNetworkStreamModule.cpp netSendPrivateShopEndPacket
static func SendPrivateShopEndPacket() -> void:
	CPythonNetworkStream.Instance().SendPrivateShopEndPacket()


# PythonNetworkStreamModule.cpp netSendPrivateShopBuyPacket
static func SendPrivateShopBuyPacket(wPos: int) -> void:
	CPythonNetworkStream.Instance().SendPrivateShopBuyPacket(wPos)


# PythonNetworkStreamModule.cpp netSendWithdrawPrivateShopPacket
static func SendWithdrawPrivateShopPacket() -> void:
	CPythonNetworkStream.Instance().SendWithdrawPrivateShopPacket()


# PythonNetworkStreamModule.cpp netSendModifyPrivateShopPacket
static func SendModifyPrivateShopPacket() -> void:
	CPythonNetworkStream.Instance().SendModifyPrivateShopPacket()


# PythonNetworkStreamModule.cpp netSendItemMovePrivateShopPacket
static func SendItemMovePrivateShopPacket(wPos: int, wChangePos: int) -> void:
	CPythonNetworkStream.Instance().SendItemMovePrivateShopPacket(wPos, wChangePos)


# PythonNetworkStreamModule.cpp netSendItemPriceChangePrivateShopPacket
static func SendItemPriceChangePrivateShopPacket(wPos: int, llGold: int, dwCheque: int = 0) -> void:
	CPythonNetworkStream.Instance().SendItemPriceChangePrivateShopPacket(wPos, llGold, dwCheque)


# PythonNetworkStreamModule.cpp netSendItemCheckinPrivateShopPacket
static func SendItemCheckinPrivateShopPacket(wSrcPos: int, wSrcWindow: int, llGold: int, dwCheque: int = 0, iDstPos: int = -1) -> void:
	CPythonNetworkStream.Instance().SendItemCheckinPrivateShopPacket(wSrcPos, wSrcWindow, llGold, dwCheque, iDstPos)


# PythonNetworkStreamModule.cpp netSendItemCheckoutPrivateShopPacket
static func SendItemCheckoutPrivateShopPacket(wSrcPos: int, iDstPos: int = -1) -> void:
	CPythonNetworkStream.Instance().SendItemCheckoutPrivateShopPacket(wSrcPos, iDstPos)


# PythonNetworkStreamModule.cpp netSendTitleChangePrivateShopPacket
static func SendTitleChangePrivateShopPacket(szTitle: String) -> void:
	CPythonNetworkStream.Instance().SendTitleChangePrivateShopPacket(szTitle)


# PythonNetworkStreamModule.cpp netSendPrivateShopWarpRequest
static func SendPrivateShopWarpRequest() -> void:
	CPythonNetworkStream.Instance().SendPrivateShopWarpRequest()


# PythonNetworkStreamModule.cpp netSendPrivateShopSlotUnlockRequest
static func SendPrivateShopSlotUnlockRequest(wSrcPos: int) -> void:
	CPythonNetworkStream.Instance().SendPrivateShopSlotUnlockRequest(wSrcPos)


# PythonNetworkStreamModule.cpp netSendClosePrivateShopSearchPacket
static func SendClosePrivateShopSearchPacket() -> void:
	CPythonNetworkStream.Instance().SendClosePrivateShopSearchPacket()


# PythonNetworkStreamModule.cpp netSendPrivateShopSearchPacket
static func SendPrivateShopSearchPacket(filterDict: Dictionary) -> void:
	if filterDict.has("Filter"):
		CPythonNetworkStream.Instance().SendPrivateShopSearchPacket(filterDict)
		return
	var attrs: Array = []
	for _i in 7:
		attrs.append({"bType": 0, "sValue": 0})
	var f := {
		"dwVnum": 0, "szOwnerName": "", "iItemType": 0, "iItemSubType": 0,
		"iJob": 0, "iGender": 0, "wMinStack": 0, "wMaxStack": 0,
		"bMinRefine": 0, "bMaxRefine": 0, "dwMinLevel": 0, "dwMaxLevel": 0,
		"aAttr": attrs, "wSashAbsorption": 0, "bAlchemyLevel": 0, "bAlchemyClarity": 0,
	}
	var use_filter := 0
	for key in filterDict.keys():
		var i := int(key)
		var val: Variant = filterDict[key]
		match i:
			0: f["dwVnum"] = int(val)
			1: f["szOwnerName"] = str(val)
			2: f["iItemType"] = int(val)
			3: f["iItemSubType"] = int(val)
			4: f["iJob"] = int(val); use_filter = 1
			5: f["iGender"] = int(val); use_filter = 1
			6: f["wMinStack"] = int(val); use_filter = 1
			7: f["wMaxStack"] = int(val); use_filter = 1
			8: f["bMinRefine"] = int(val); use_filter = 1
			9: f["bMaxRefine"] = int(val); use_filter = 1
			10: f["dwMinLevel"] = int(val); use_filter = 1
			11: f["dwMaxLevel"] = int(val); use_filter = 1
			12, 13, 14, 15, 16:
				if val is Array and val.size() >= 2 and int(val[0]) != 0:
					attrs[i - 12] = {"bType": int(val[0]), "sValue": int(val[1])}
					use_filter = 1
			17: f["wSashAbsorption"] = int(val); use_filter = 1
			18: f["bAlchemyLevel"] = int(val); use_filter = 1
			19: f["bAlchemyClarity"] = int(val); use_filter = 1
	CPythonNetworkStream.Instance().SendPrivateShopSearchPacket({"Filter": f, "bUseFilter": use_filter})


# PythonNetworkStreamModule.cpp netSendPrivateShopSearchBuyPacket
static func SendPrivateShopSearchBuyPacket(selectedItem: Variant) -> void:
	var payload: Dictionary
	if selectedItem is Dictionary and selectedItem.has("aSelectedItems"):
		payload = selectedItem
	else:
		var items: Array = []
		var ps := CPythonPrivateShop.Instance()
		if selectedItem is Array:
			for v in selectedItem:
				if items.size() >= 15:
					break
				var d: Variant = ps.GetSearchItemData(int(v)) if ps != null else null
				if d is Dictionary:
					var pr: Dictionary = d.get("TPrice", {})
					items.append({
						"dwShopID": int(d.get("dwShopID", 0)),
						"wPos": int(d.get("wPos", 0)),
						"TPrice": {"llGold": int(pr.get("llGold", 0)), "dwCheque": int(pr.get("dwCheque", 0))},
					})
		while items.size() < 15:
			items.append({"dwShopID": 0, "wPos": 0, "TPrice": {"llGold": 0, "dwCheque": 0}})
		payload = {"aSelectedItems": items}
	CPythonNetworkStream.Instance().SendPrivateShopSearchBuyPacket(payload)


# PythonNetworkStreamModule.cpp netSendPrivateShopMarketItemPriceDataReq
static func SendPrivateShopMarketItemPriceDataReq() -> void:
	CPythonNetworkStream.Instance().SendPrivateShopMarketItemPriceDataReqPacket()


# PythonNetworkStreamModule.cpp netSendPrivateShopMarketItemPriceReq
static func SendPrivateShopMarketItemPriceReq(dwVnum: int) -> void:
	CPythonNetworkStream.Instance().SendPrivateShopMarketItemPriceReqPacket(dwVnum)


# PythonNetworkStreamModule.cpp netSendItemDestroyPacket
static func SendItemDestroyPacket(a: int, b: Variant = null) -> void:
	CPythonNetworkStream.Instance().SendItemDestroyPacket(_ItemPos(a, b))


# PythonNetworkStreamModule.cpp netSendElkDropPacket
static func SendElkDropPacket(elk: int) -> void:
	CPythonNetworkStream.Instance().SendItemDropPacket({"window_type": 0, "cell": 0}, elk)


# PythonNetworkStreamModule.cpp netSendGoldDropPacketNew
static func SendGoldDropPacketNew(elk: int) -> void:
	CPythonNetworkStream.Instance().SendItemDropPacketNew({"window_type": 0, "cell": 0}, elk, 0)


# PythonNetworkStreamModule.cpp netSendItemMovePacket
static func SendItemMovePacket(a: int, b: int, c: int, d: Variant = null, e: Variant = null) -> void:
	if d == null:
		CPythonNetworkStream.Instance().SendItemMovePacket(_ItemPos(a), _ItemPos(b), c)
	else:
		CPythonNetworkStream.Instance().SendItemMovePacket(_ItemPos(a, b), _ItemPos(c, d), int(e))


# PythonNetworkStreamModule.cpp netSendItemPickUpPacket
static func SendItemPickUpPacket(vid: int) -> void:
	CPythonNetworkStream.Instance().SendItemPickUpPacket(vid)


# PythonNetworkStreamModule.cpp netSendGiveItemPacket
static func SendGiveItemPacket(dwTargetVID: int, a: int, b: int, c: Variant = null) -> void:
	if c == null:
		CPythonNetworkStream.Instance().SendGiveItemPacket(dwTargetVID, _ItemPos(a), b)
	else:
		CPythonNetworkStream.Instance().SendGiveItemPacket(dwTargetVID, _ItemPos(a, b), int(c))


# PythonNetworkStreamModule.cpp netSendChatPacket
static func SendChatPacket(szLine: String, iType: int = 0) -> void:
	CPythonNetworkStream.Instance().SendChatPacket(szLine, iType)


# PythonNetworkStreamModule.cpp netSendEmoticon
static func SendEmoticon(eEmoticon: int) -> void:
	CPythonNetworkStream.Instance().SendChatPacket("(emoticon_%d)" % eEmoticon, 0)


# PythonNetworkStreamModule.cpp netSendWhisperPacket
static func SendWhisperPacket(szName: String, szLine: String) -> void:
	CPythonNetworkStream.Instance().SendWhisperPacket(szName, szLine)


# PythonNetworkStreamModule.cpp netSendCharacterPositionPacket
static func SendCharacterPositionPacket(iPosition: int) -> void:
	CPythonNetworkStream.Instance().SendCharacterPositionPacket(iPosition)


# PythonNetworkStreamModule.cpp netSendShopEndPacket
static func SendShopEndPacket() -> void:
	CPythonNetworkStream.Instance().SendShopEndPacket()


# PythonNetworkStreamModule.cpp netSendShopBuyPacket
static func SendShopBuyPacket(iCount: int) -> void:
	CPythonNetworkStream.Instance().SendShopBuyPacket(iCount)


# PythonNetworkStreamModule.cpp netSendShopSellPacket
static func SendShopSellPacket(iSlotNumber: int) -> void:
	CPythonNetworkStream.Instance().SendShopSellPacket(iSlotNumber)


# PythonNetworkStreamModule.cpp netSendShopSellPacketNew
static func SendShopSellPacketNew(iSlotNumber: int, iCount: int, _iType: int = 1) -> void:
	CPythonNetworkStream.Instance().SendShopSellPacketNew(iSlotNumber, iCount)


# PythonNetworkStreamModule.cpp netSendExchangeStartPacket
static func SendExchangeStartPacket(vid: int) -> void:
	CPythonNetworkStream.Instance().SendExchangeStartPacket(vid)


# PythonNetworkStreamModule.cpp netSendExchangeItemAddPacket
static func SendExchangeItemAddPacket(a: int, b: int, c: Variant = null) -> void:
	if c == null:
		CPythonNetworkStream.Instance().SendExchangeItemAddPacket(_ItemPos(a), b)
	else:
		CPythonNetworkStream.Instance().SendExchangeItemAddPacket(_ItemPos(a, b), int(c))


# PythonNetworkStreamModule.cpp netSendExchangeItemDelPacket
static func SendExchangeItemDelPacket(pos: int) -> void:
	CPythonNetworkStream.Instance().SendExchangeItemDelPacket(pos)


# PythonNetworkStreamModule.cpp netSendExchangeElkAddPacket
static func SendExchangeElkAddPacket(elk: int) -> void:
	CPythonNetworkStream.Instance().SendExchangeElkAddPacket(elk)


# PythonNetworkStreamModule.cpp netSendExchangeAcceptPacket
static func SendExchangeAcceptPacket() -> void:
	CPythonNetworkStream.Instance().SendExchangeAcceptPacket()


# PythonNetworkStreamModule.cpp netSendExchangeExitPacket
static func SendExchangeExitPacket() -> void:
	CPythonNetworkStream.Instance().SendExchangeExitPacket()


# PythonNetworkStreamModule.cpp netOnClickPacket
static func SendOnClickPacket(vid: int) -> void:
	CPythonNetworkStream.Instance().SendOnClickPacket(vid)


# PythonNetworkStreamModule.cpp netRegisterEmoticonString
static func RegisterEmoticonString(pcEmoticonString: String) -> void:
	CPythonNetworkStream.Instance().RegisterEmoticonString(pcEmoticonString)


# PythonNetworkStreamModule.cpp netSendMessengerAddByVIDPacket
static func SendMessengerAddByVIDPacket(vid: int) -> void:
	CPythonNetworkStream.Instance().SendMessengerAddByVIDPacket(vid)


# PythonNetworkStreamModule.cpp netSendMessengerAddByNamePacket
static func SendMessengerAddByNamePacket(szName: String) -> void:
	CPythonNetworkStream.Instance().SendMessengerAddByNamePacket(szName)


# PythonNetworkStreamModule.cpp netSendMessengerRemovePacket
static func SendMessengerRemovePacket(szKey: String, szName: String) -> void:
	CPythonNetworkStream.Instance().SendMessengerRemovePacket(szKey, szName)


# PythonNetworkStreamModule.cpp netSendPartyInvitePacket
static func SendPartyInvitePacket(vid: int) -> void:
	CPythonNetworkStream.Instance().SendPartyInvitePacket(vid)


# PythonNetworkStreamModule.cpp netSendPartyInviteAnswerPacket
static func SendPartyInviteAnswerPacket(vid: int, answer: int) -> void:
	CPythonNetworkStream.Instance().SendPartyInviteAnswerPacket(vid, answer)


# PythonNetworkStreamModule.cpp netSendPartyExitPacket
static func SendPartyExitPacket(pid: int = -1) -> void:
	if pid >= 0:
		CPythonNetworkStream.Instance().SendPartyRemovePacket(pid)
		return
	var dwVID := CPythonPlayer.Instance().GetMainCharacterIndex()
	var outPID := [0]
	if CPythonPlayer.Instance().PartyMemberVIDToPID(dwVID, outPID):
		CPythonNetworkStream.Instance().SendPartyRemovePacket(int(outPID[0]))


# PythonNetworkStreamModule.cpp netSendPartyRemovePacketPID
static func SendPartyRemovePacket(pid: int) -> void:
	CPythonNetworkStream.Instance().SendPartyRemovePacket(pid)


# PythonNetworkStreamModule.cpp netSendPartyRemovePacketPID
static func SendPartyRemovePacketPID(pid: int) -> void:
	CPythonNetworkStream.Instance().SendPartyRemovePacket(pid)


# PythonNetworkStreamModule.cpp netSendPartyRemovePacketVID
static func SendPartyRemovePacketVID(vid: int) -> void:
	var outPID := [0]
	if bool(CPythonNetworkStream._CallInstance("CPythonPlayer", "PartyMemberVIDToPID", [vid, outPID], false)):
		CPythonNetworkStream.Instance().SendPartyRemovePacket(int(outPID[0]))


# PythonNetworkStreamModule.cpp netSendPartySetStatePacket
static func SendPartySetStatePacket(pid: int, state: int, flag: int) -> void:
	CPythonNetworkStream.Instance().SendPartySetStatePacket(pid, state, flag)


# PythonNetworkStreamModule.cpp netSendPartyUseSkillPacket
static func SendPartyUseSkillPacket(skillIndex: int, vid: int) -> void:
	CPythonNetworkStream.Instance().SendPartyUseSkillPacket(skillIndex, vid)


# PythonNetworkStreamModule.cpp netSendPartyParameterPacket
static func SendPartyParameterPacket(mode: int) -> void:
	CPythonNetworkStream.Instance().SendPartyParameterPacket(mode)


# PythonNetworkStreamModule.cpp netSendSafeboxSaveMoneyPacket
static func SendSafeboxSaveMoneyPacket(money: int) -> void:
	CPythonNetworkStream.Instance().SendSafeBoxMoneyPacket(0, money)


# PythonNetworkStreamModule.cpp netSendSafeboxWithdrawMoneyPacket
static func SendSafeboxWithdrawMoneyPacket(money: int) -> void:
	CPythonNetworkStream.Instance().SendSafeBoxMoneyPacket(1, money)


# PythonNetworkStreamModule.cpp netSendSafeboxCheckinPacket
static func SendSafeboxCheckinPacket(a: int, b: int, c: Variant = null) -> void:
	if c == null:
		CPythonNetworkStream.Instance().SendSafeBoxCheckinPacket(_ItemPos(a), b)
	else:
		CPythonNetworkStream.Instance().SendSafeBoxCheckinPacket(_ItemPos(a, b), int(c))


# PythonNetworkStreamModule.cpp netSendSafeboxCheckoutPacket
static func SendSafeboxCheckoutPacket(safePos: int, a: int, b: Variant = null) -> void:
	CPythonNetworkStream.Instance().SendSafeBoxCheckoutPacket(safePos, _ItemPos(a, b))


# PythonNetworkStreamModule.cpp netSendSafeboxItemMovePacket
static func SendSafeboxItemMovePacket(srcPos: int, dstPos: int, count: int) -> void:
	CPythonNetworkStream.Instance().SendSafeBoxItemMovePacket(srcPos, dstPos, count)


# PythonNetworkStreamModule.cpp netSendMallCheckoutPacket
static func SendMallCheckoutPacket(mallPos: int, a: int, b: Variant = null) -> void:
	CPythonNetworkStream.Instance().SendMallCheckoutPacket(mallPos, _ItemPos(a, b))


# PythonNetworkStreamModule.cpp netSendAnswerMakeGuildPacket
static func SendAnswerMakeGuildPacket(szName: String) -> void:
	CPythonNetworkStream.Instance().SendAnswerMakeGuildPacket(szName)


# PythonNetworkStreamModule.cpp netSendQuestInputStringPacket
static func SendQuestInputStringPacket(szString: String) -> void:
	CPythonNetworkStream.Instance().SendQuestInputStringPacket(szString)


# PythonNetworkStreamModule.cpp netSendQuestConfirmPacket
static func SendQuestConfirmPacket(byAnswer: int, dwPID: int) -> void:
	CPythonNetworkStream.Instance().SendQuestConfirmPacket(byAnswer, dwPID)


# PythonNetworkStreamModule.cpp netSendGuildAddMemberPacket
static func SendGuildAddMemberPacket(dwVID: int) -> void:
	CPythonNetworkStream.Instance().SendGuildAddMemberPacket(dwVID)


# PythonNetworkStreamModule.cpp netSendGuildRemoveMemberPacket
static func SendGuildRemoveMemberPacket(dwPID: int) -> void:
	CPythonNetworkStream.Instance().SendGuildRemoveMemberPacket(dwPID)


# PythonNetworkStreamModule.cpp netSendGuildChangeGradeNamePacket
static func SendGuildChangeGradeNamePacket(byGradeNumber: int, szName: String) -> void:
	CPythonNetworkStream.Instance().SendGuildChangeGradeNamePacket(byGradeNumber, szName)


# PythonNetworkStreamModule.cpp netSendGuildChangeGradeAuthorityPacket
static func SendGuildChangeGradeAuthorityPacket(byGradeNumber: int, byAuthority: int) -> void:
	CPythonNetworkStream.Instance().SendGuildChangeGradeAuthorityPacket(byGradeNumber, byAuthority)


# PythonNetworkStreamModule.cpp netSendGuildOfferPacket
static func SendGuildOfferPacket(dwExperience: int) -> void:
	CPythonNetworkStream.Instance().SendGuildOfferPacket(dwExperience)


# PythonNetworkStreamModule.cpp netSnedGuildPostCommentPacket
static func SendGuildPostCommentPacket(szMessage: String) -> void:
	CPythonNetworkStream.Instance().SendGuildPostCommentPacket(szMessage)


# PythonNetworkStreamModule.cpp netSnedGuildDeleteCommentPacket
static func SendGuildDeleteCommentPacket(dwIndex: int) -> void:
	CPythonNetworkStream.Instance().SendGuildDeleteCommentPacket(dwIndex)


# PythonNetworkStreamModule.cpp netSendGuildRefreshCommentsPacket
static func SendGuildRefreshCommentsPacket(dwHighestIndex: int) -> void:
	CPythonNetworkStream.Instance().SendGuildRefreshCommentsPacket(dwHighestIndex)


# PythonNetworkStreamModule.cpp netSendGuildChangeMemberGradePacket
static func SendGuildChangeMemberGradePacket(dwPID: int, byGrade: int) -> void:
	CPythonNetworkStream.Instance().SendGuildChangeMemberGradePacket(dwPID, byGrade)


# PythonNetworkStreamModule.cpp netSendGuildUseSkillPacket
static func SendGuildUseSkillPacket(dwSkillID: int, dwTargetVID: int) -> void:
	CPythonNetworkStream.Instance().SendGuildUseSkillPacket(dwSkillID, dwTargetVID)


# PythonNetworkStreamModule.cpp netSendGuildChangeMemberGeneralPacket
static func SendGuildChangeMemberGeneralPacket(dwPID: int, byFlag: int) -> void:
	CPythonNetworkStream.Instance().SendGuildChangeMemberGeneralPacket(dwPID, byFlag)


# PythonNetworkStreamModule.cpp netSendGuildInviteAnswerPacket
static func SendGuildInviteAnswerPacket(dwGuildID: int, byAnswer: int) -> void:
	CPythonNetworkStream.Instance().SendGuildInviteAnswerPacket(dwGuildID, byAnswer)


# PythonNetworkStreamModule.cpp netSendGuildChargeGSPPacket
static func SendGuildChargeGSPPacket(dwMoney: int) -> void:
	CPythonNetworkStream.Instance().SendGuildChargeGSPPacket(dwMoney)


# PythonNetworkStreamModule.cpp netSendGuildDepositMoneyPacket
static func SendGuildDepositMoneyPacket(dwMoney: int) -> void:
	CPythonNetworkStream.Instance().SendGuildDepositMoneyPacket(dwMoney)


# PythonNetworkStreamModule.cpp netSendGuildWithdrawMoneyPacket
static func SendGuildWithdrawMoneyPacket(dwMoney: int) -> void:
	CPythonNetworkStream.Instance().SendGuildWithdrawMoneyPacket(dwMoney)


# PythonNetworkStreamModule.cpp:1678 netSendRequestRefineInfoPacket: unused in Reference client.
static func SendRequestRefineInfoPacket(_iSlotIndex: int) -> void:
	return


# PythonNetworkStreamModule.cpp netSendRefinePacket
static func SendRefinePacket(iSlotIndex: int, iType: int) -> void:
	CPythonNetworkStream.Instance().SendRefinePacket(iSlotIndex, iType)


# PythonNetworkStreamModule.cpp netSendSelectItemPacket
static func SendSelectItemPacket(iItemPos: int) -> void:
	CPythonNetworkStream.Instance().SendSelectItemPacket(iItemPos)


# PythonNetworkStreamModule.cpp netSetEmpireLanguageMode
static func SetEmpireLanguageMode(iMode: int) -> void:
	CPythonNetworkStream.gs_bEmpireLanuageEnable = iMode != 0


# PythonNetworkStreamModule.cpp netSetSkillGroupFake
static func SetSkillGroupFake(iIndex: int) -> void:
	CPythonNetworkStream.Instance().__TEST_SetSkillGroupFake(iIndex)


# PythonNetworkStreamModule.cpp:1745 netSendGuildSymbol
static func SendGuildSymbol(szIP: String, iPort: int, szFileName: String, iGuildID: int) -> void:
	var uiError := [0]
	CPythonNetworkStream._CallInstance("CGuildMarkUploader", "ConnectToSendSymbol",
		[[szIP, iPort], 0, 0, iGuildID, szFileName, uiError])


# PythonNetworkStreamModule.cpp:1774 netDisconnectUploader
static func DisconnectUploader() -> void:
	CPythonNetworkStream._CallInstance("CGuildMarkUploader", "Disconnect")


# PythonNetworkStreamModule.cpp:1781 netRecvGuildSymbol
static func RecvGuildSymbol(szIP: String, iPort: int, iGuildID: int) -> void:
	CPythonNetworkStream._CallInstance("CGuildMarkDownloader", "ConnectToRecvSymbol",
		[[szIP, iPort], 0, 0, [iGuildID]])


# PythonNetworkStreamModule.cpp netRegisterErrorLog
static func RegisterErrorLog(szLog: String) -> void:
	push_error(szLog)


# PythonNetworkStreamModule.cpp netSendGayaCraft
static func GayaCraft(pos: int) -> void:
	CPythonNetworkStream.Instance().SendGayaCraft(pos)


# PythonNetworkStreamModule.cpp netSendGayaMarket
static func GayaMarket(pos: int) -> void:
	CPythonNetworkStream.Instance().SendGayaMarket(pos)


# PythonNetworkStreamModule.cpp netSendGayaRefresh
static func GayaRefresh() -> void:
	CPythonNetworkStream.Instance().SendGayaRefresh()


# PythonNetworkStreamModule.cpp netSendFishBoxUse
static func SendUseFishBox(bWindow: int, wCell: int) -> void:
	CPythonNetworkStream.Instance().SendFishBoxUse(bWindow, wCell)


# PythonNetworkStreamModule.cpp netSendFishShapeAdd
static func SendAddFishBox(bPos: int) -> void:
	CPythonNetworkStream.Instance().SendFishShapeAdd(bPos)


# PythonNetworkStreamModule.cpp netSendRefineElementPacket
static func SendRefineElementPacket(bArg: int) -> void:
	CPythonNetworkStream.Instance().SendRefineElementPacket(bArg)


# PythonNetworkStreamModule.cpp netSendDailyGift
static func SendDailyGift(bAction: int, bSlotIndex: int = 0) -> void:
	CPythonNetworkStream.Instance().SendDailyGift(bAction, bSlotIndex)
