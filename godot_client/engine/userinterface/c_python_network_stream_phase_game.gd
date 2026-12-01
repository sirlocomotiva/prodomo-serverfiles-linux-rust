## Port of PythonNetworkStreamPhaseGame.cpp: part of CPythonNetworkStream (see c_python_network_stream.gd).
extends "res://engine/userinterface/c_python_network_stream_phase_game_item.gd"

# PythonNetworkStreamPhaseGame.cpp:36 gs_bEmpireLanuageEnable.
static var gs_bEmpireLanuageEnable := true
static var s_nextRefreshTime := 0

var m_kQue_stHack: Array = []
var m_strLastCommand := ""
var m_isRefreshPrivateShopWindow := false

# Packet.h PVP_MODE_*.
const _PVP_MODE_NONE := 0
const _PVP_MODE_AGREE := 1
const _PVP_MODE_FIGHT := 2
const _PVP_MODE_REVENGE := 3

# Packet.h EChatType.
const _CHAT_TYPE_TALKING := 0
const _CHAT_TYPE_INFO := 1
const _CHAT_TYPE_NOTICE := 2
const _CHAT_TYPE_PARTY := 3
const _CHAT_TYPE_GUILD := 4
const _CHAT_TYPE_COMMAND := 5
const _CHAT_TYPE_SHOUT := 6
const _CHAT_TYPE_WHISPER := 7
const _CHAT_TYPE_BIG_NOTICE := 8
const _CHAT_TYPE_DICE_INFO := 9
const _CHAT_TYPE_MAX_NUM := 10

# PythonChat.h EWhisperType.
const _WHISPER_TYPE_CHAT := 0
const _WHISPER_TYPE_NOT_EXIST := 1
const _WHISPER_TYPE_TARGET_BLOCKED := 2
const _WHISPER_TYPE_SENDER_BLOCKED := 3
const _WHISPER_TYPE_ERROR := 4
const _WHISPER_TYPE_GM := 5
const _WHISPER_TYPE_SYSTEM := 0xFF
const _WHISPER_TYPE_OFFLINE := 6

# Packet.h EPointTypes (in addition to the ones in c_python_network_stream_base.gd).
const _POINT_SKILL := 26
const _POINT_SUB_SKILL := 27
const _POINT_PLAYTIME := 31
const _POINT_STAT_RESET_COUNT := 112
const _POINT_HORSE_SKILL := 113
const _POINT_ENERGY := 128
const _POINT_ENERGY_END_TIME := 129

# InstanceBase.h EDuelMode.
const _DUEL_NONE := 0
const _DUEL_CANNOTATTACK := 1
const _DUEL_START := 2

# Packet.h:87 / server/server/game/packet.h:88 ENVANTER_BLACK = 226 (0xE2).
const _ENVANTER_BLACK := Packet.ENVANTER_BLACK


# --- Refresh helpers --------------------------------------------------------------------------


# PythonNetworkStreamPhaseGame.cpp:38 CPythonNetworkStream::__RefreshAlignmentWindow
func __RefreshAlignmentWindow() -> void:
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshAlignment")


# PythonNetworkStreamPhaseGame.cpp:43 CPythonNetworkStream::__RefreshTargetBoardByVID
func __RefreshTargetBoardByVID(dwVID: int) -> void:
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshTargetBoardByVID", [dwVID])


# PythonNetworkStreamPhaseGame.cpp:48 CPythonNetworkStream::__RefreshTargetBoardByName
func __RefreshTargetBoardByName(c_szName: String) -> void:
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshTargetBoardByName", [c_szName])


# PythonNetworkStreamPhaseGame.cpp:53 CPythonNetworkStream::__RefreshTargetBoard
func __RefreshTargetBoard() -> void:
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshTargetBoard")


# PythonNetworkStreamPhaseGame.cpp:58 CPythonNetworkStream::__RefreshGuildWindowGradePage
func __RefreshGuildWindowGradePage() -> void:
	m_isRefreshGuildWndGradePage = true


# PythonNetworkStreamPhaseGame.cpp:63 CPythonNetworkStream::__RefreshGuildWindowSkillPage
func __RefreshGuildWindowSkillPage() -> void:
	m_isRefreshGuildWndSkillPage = true


# PythonNetworkStreamPhaseGame.cpp:68 CPythonNetworkStream::__RefreshGuildWindowMemberPageGradeComboBox
func __RefreshGuildWindowMemberPageGradeComboBox() -> void:
	m_isRefreshGuildWndMemberPageGradeComboBox = true


# PythonNetworkStreamPhaseGame.cpp:73 CPythonNetworkStream::__RefreshGuildWindowMemberPage
func __RefreshGuildWindowMemberPage() -> void:
	m_isRefreshGuildWndMemberPage = true


# PythonNetworkStreamPhaseGame.cpp:78 CPythonNetworkStream::__RefreshGuildWindowBoardPage
func __RefreshGuildWindowBoardPage() -> void:
	m_isRefreshGuildWndBoardPage = true


# PythonNetworkStreamPhaseGame.cpp:83 CPythonNetworkStream::__RefreshGuildWindowInfoPage
func __RefreshGuildWindowInfoPage() -> void:
	m_isRefreshGuildWndInfoPage = true


# PythonNetworkStreamPhaseGame.cpp:88 CPythonNetworkStream::__RefreshMessengerWindow
func __RefreshMessengerWindow() -> void:
	m_isRefreshMessengerWnd = true


# PythonNetworkStreamPhaseGame.cpp:93 CPythonNetworkStream::__RefreshSafeboxWindow
func __RefreshSafeboxWindow() -> void:
	m_isRefreshSafeboxWnd = true


# PythonNetworkStreamPhaseGame.cpp:98 CPythonNetworkStream::__RefreshMallWindow
func __RefreshMallWindow() -> void:
	m_isRefreshMallWnd = true


# PythonNetworkStreamPhaseGame.cpp:103 CPythonNetworkStream::__RefreshSkillWindow
func __RefreshSkillWindow() -> void:
	m_isRefreshSkillWnd = true


# PythonNetworkStreamPhaseGame.cpp:108 CPythonNetworkStream::__RefreshExchangeWindow
func __RefreshExchangeWindow() -> void:
	m_isRefreshExchangeWnd = true


# PythonNetworkStreamPhaseGame.cpp:118 CPythonNetworkStream::__RefreshCharacterWindow
func __RefreshCharacterWindow() -> void:
	m_isRefreshCharacterWnd = true


# PythonNetworkStreamPhaseGame.cpp:123 CPythonNetworkStream::__RefreshInventoryWindow
func __RefreshInventoryWindow() -> void:
	m_isRefreshInventoryWnd = true


# PythonNetworkStreamPhaseGame.cpp:128 CPythonNetworkStream::__RefreshEquipmentWindow
func __RefreshEquipmentWindow() -> void:
	m_isRefreshEquipmentWnd = true



# --- GamePhase dispatch -----------------------------------------------------------------------


# PythonNetworkStreamPhaseGame.cpp:197 CPythonNetworkStream::GamePhase
func GamePhase() -> void:
	if not m_kQue_stHack.is_empty():
		__SendHack(String(m_kQue_stHack.pop_front()))

	var header := 0
	var ret := true

	while ret:
		header = CheckPacket()
		if not header:
			break

		match header:
			Packet.HEADER_GC_OBSERVER_ADD:
				ret = RecvObserverAddPacket()
			Packet.HEADER_GC_OBSERVER_REMOVE:
				ret = RecvObserverRemovePacket()
			Packet.HEADER_GC_OBSERVER_MOVE:
				ret = RecvObserverMovePacket()
			Packet.HEADER_GC_WARP:
				ret = RecvWarpPacket()
			Packet.HEADER_GC_PHASE:
				ret = RecvPhasePacket()
				return
			Packet.HEADER_GC_PVP:
				ret = RecvPVPPacket()
			Packet.HEADER_GC_DUEL_START:
				ret = RecvDuelStartPacket()
			Packet.HEADER_GC_CHARACTER_ADD:
				ret = RecvCharacterAppendPacket()
			Packet.HEADER_GC_CHAR_ADDITIONAL_INFO:
				ret = RecvCharacterAdditionalInfo()
			Packet.HEADER_GC_CHARACTER_ADD2:
				ret = RecvCharacterAppendPacketNew()
			Packet.HEADER_GC_CHARACTER_UPDATE:
				ret = RecvCharacterUpdatePacket()
			Packet.HEADER_GC_PICKUP_ITEM_SC:
				ret = RecvPickupItemPacket()
			Packet.HEADER_GC_BIOLOGIST:
				ret = RecvBiologistPacket()
			Packet.HEADER_GC_CHARACTER_UPDATE2:
				ret = RecvCharacterUpdatePacketNew()
			Packet.HEADER_GC_CHARACTER_DEL:
				ret = RecvCharacterDeletePacket()
			Packet.HEADER_GC_CHAT:
				ret = RecvChatPacket()
			Packet.HEADER_GC_SYNC_POSITION:
				ret = RecvSyncPositionPacket()
			Packet.HEADER_GC_OWNERSHIP:
				ret = RecvOwnerShipPacket()
			Packet.HEADER_GC_WHISPER:
				ret = RecvWhisperPacket()
			Packet.HEADER_GC_CHARACTER_MOVE:
				ret = RecvCharacterMovePacket()
			Packet.HEADER_GC_CHARACTER_POSITION:
				ret = RecvCharacterPositionPacket()
			Packet.HEADER_GC_STUN:
				ret = RecvStunPacket()
			Packet.HEADER_GC_DEAD:
				ret = RecvDeadPacket()
			Packet.HEADER_GC_PLAYER_POINT_CHANGE:
				ret = RecvPointChange()
			Packet.HEADER_GC_CHARACTER_GOLD_CHANGE:
				ret = RecvGoldChange()
			Packet.HEADER_GC_CHARACTER_GOLD:
				ret = __RecvPlayerGold()
			Packet.HEADER_GC_AURA:
				ret = RecvAuraPacket()
			Packet.HEADER_GC_ITEM_SET:
				ret = RecvItemSetPacket()
			Packet.HEADER_GC_ITEM_SET2:
				ret = RecvItemSetPacket2()
			Packet.HEADER_GC_ITEM_USE:
				ret = RecvItemUsePacket()
			Packet.HEADER_GC_ITEM_UPDATE:
				ret = RecvItemUpdatePacket()
			Packet.HEADER_GC_ITEM_GROUND_ADD:
				ret = RecvItemGroundAddPacket()
			Packet.HEADER_GC_ITEM_GROUND_DEL:
				ret = RecvItemGroundDelPacket()
			Packet.HEADER_GC_ITEM_OWNERSHIP:
				ret = RecvItemOwnership()
			Packet.HEADER_GC_QUICKSLOT_ADD:
				ret = RecvQuickSlotAddPacket()
			Packet.HEADER_GC_QUICKSLOT_DEL:
				ret = RecvQuickSlotDelPacket()
			Packet.HEADER_GC_QUICKSLOT_SWAP:
				ret = RecvQuickSlotMovePacket()
			Packet.HEADER_GC_MOTION:
				ret = RecvMotionPacket()
			Packet.HEADER_GC_SHOP:
				ret = RecvShopPacket()
			Packet.HEADER_GC_SHOP_SIGN:
				ret = RecvShopSignPacket()
			Packet.HEADER_GC_EXCHANGE:
				ret = RecvExchangePacket()
			Packet.HEADER_GC_QUEST_INFO:
				ret = RecvQuestInfoPacket()
			Packet.HEADER_GC_REQUEST_MAKE_GUILD:
				ret = RecvRequestMakeGuild()
			Packet.HEADER_GC_PING:
				ret = RecvPingPacket()
			Packet.HEADER_GC_SCRIPT:
				ret = RecvScriptPacket()
			Packet.HEADER_GC_QUEST_CONFIRM:
				ret = RecvQuestConfirmPacket()
			Packet.HEADER_GC_TARGET:
				ret = RecvTargetPacket()
			Packet.HEADER_GC_TARGET_INFO:
				ret = RecvTargetInfoPacket()
			Packet.HEADER_GC_DAMAGE_INFO:
				ret = RecvDamageInfoPacket()
			Packet.HEADER_GC_MOUNT:
				ret = RecvMountPacket()
			Packet.HEADER_GC_CHANGE_SPEED:
				ret = RecvChangeSpeedPacket()
			Packet.HEADER_GC_PLAYER_POINTS:
				ret = __RecvPlayerPoints()
			Packet.HEADER_GC_CREATE_FLY:
				ret = RecvCreateFlyPacket()
			Packet.HEADER_GC_FLY_TARGETING:
				ret = RecvFlyTargetingPacket()
			Packet.HEADER_GC_ADD_FLY_TARGETING:
				ret = RecvAddFlyTargetingPacket()
			Packet.HEADER_GC_SKILL_LEVEL:
				ret = RecvSkillLevel()
			Packet.HEADER_GC_SKILL_LEVEL_NEW:
				ret = RecvSkillLevelNew()
			Packet.HEADER_GC_MESSENGER:
				ret = RecvMessenger()
			Packet.HEADER_GC_GUILD:
				ret = RecvGuild()
			Packet.HEADER_GC_PARTY_INVITE:
				ret = RecvPartyInvite()
			Packet.HEADER_GC_PARTY_ADD:
				ret = RecvPartyAdd()
			Packet.HEADER_GC_PARTY_UPDATE:
				ret = RecvPartyUpdate()
			Packet.HEADER_GC_PARTY_REMOVE:
				ret = RecvPartyRemove()
			Packet.HEADER_GC_PARTY_LINK:
				ret = RecvPartyLink()
			Packet.HEADER_GC_PARTY_UNLINK:
				ret = RecvPartyUnlink()
			Packet.HEADER_GC_PARTY_PARAMETER:
				ret = RecvPartyParameter()
			Packet.HEADER_GC_SAFEBOX_SET:
				ret = RecvSafeBoxSetPacket()
			Packet.HEADER_GC_SAFEBOX_DEL:
				ret = RecvSafeBoxDelPacket()
			Packet.HEADER_GC_SAFEBOX_WRONG_PASSWORD:
				ret = RecvSafeBoxWrongPasswordPacket()
			Packet.HEADER_GC_SAFEBOX_SIZE:
				ret = RecvSafeBoxSizePacket()
			Packet.HEADER_GC_SAFEBOX_MONEY_CHANGE:
				ret = RecvSafeBoxMoneyChangePacket()
			Packet.HEADER_GC_FISHING:
				ret = RecvFishing()
			Packet.HEADER_GC_DUNGEON:
				ret = RecvDungeon()
			Packet.HEADER_GC_TIME:
				ret = RecvTimePacket()
			Packet.HEADER_GC_WALK_MODE:
				ret = RecvWalkModePacket()
			Packet.HEADER_GC_CHANGE_SKILL_GROUP:
				ret = RecvChangeSkillGroupPacket()
			Packet.HEADER_GC_REFINE_INFORMATION:
				ret = RecvRefineInformationPacket()
			Packet.HEADER_GC_REFINE_INFORMATION_NEW:
				ret = RecvRefineInformationPacketNew()
			Packet.HEADER_GC_SEPCIAL_EFFECT:
				ret = RecvSpecialEffect()
			Packet.HEADER_GC_NPC_POSITION:
				ret = RecvNPCList()
			Packet.HEADER_GC_CHANNEL:
				ret = RecvChannelPacket()
			Packet.HEADER_GC_VIEW_EQUIP:
				ret = RecvViewEquipPacket()
			Packet.HEADER_GC_LAND_LIST:
				ret = RecvLandPacket()
			Packet.HEADER_GC_TARGET_CREATE_NEW:
				ret = RecvTargetCreatePacketNew()
			Packet.HEADER_GC_TARGET_UPDATE:
				ret = RecvTargetUpdatePacket()
			Packet.HEADER_GC_TARGET_DELETE:
				ret = RecvTargetDeletePacket()
			Packet.HEADER_GC_AFFECT_ADD:
				ret = RecvAffectAddPacket()
			Packet.HEADER_GC_AFFECT_REMOVE:
				ret = RecvAffectRemovePacket()
			Packet.HEADER_GC_MALL_OPEN:
				ret = RecvMallOpenPacket()
			Packet.HEADER_GC_MALL_SET:
				ret = RecvMallItemSetPacket()
			Packet.HEADER_GC_MALL_DEL:
				ret = RecvMallItemDelPacket()
			Packet.HEADER_GC_LOVER_INFO:
				ret = RecvLoverInfoPacket()
			Packet.HEADER_GC_LOVE_POINT_UPDATE:
				ret = RecvLovePointUpdatePacket()
			Packet.HEADER_GC_DIG_MOTION:
				ret = RecvDigMotionPacket()
			Packet.HEADER_GC_HANDSHAKE:
				RecvHandshakePacket()
				return
			Packet.HEADER_GC_HANDSHAKE_OK:
				RecvHandshakeOKPacket()
				return
			Packet.HEADER_GC_HYBRIDCRYPT_KEYS:
				RecvHybridCryptKeyPacket()
				return
			Packet.HEADER_GC_HYBRIDCRYPT_SDB:
				RecvHybridCryptSDBPacket()
				return
			Packet.HEADER_GC_SPECIFIC_EFFECT:
				ret = RecvSpecificEffect()
			Packet.HEADER_GC_DRAGON_SOUL_REFINE:
				ret = RecvDragonSoulRefine()
			Packet.HEADER_GC_AUTO_SHAMAN_SKILL:
				ret = RecvShamanUseSkill()
			Packet.HEADER_GC_EVENT_INFO:
				ret = RecvEventInformation()
			Packet.HEADER_GC_EVENT_RELOAD:
				ret = RecvEventReload()
			Packet.HEADER_GC_EVENT_KW_SCORE:
				ret = RecvEventKWScore()
			Packet.HEADER_GC_SWITCHBOT:
				ret = RecvSwitchbotPacket()
			Packet.HEADER_GC_REQUEST_CHANGE_LANGUAGE:
				ret = RecvRequestChangeLanguage()
			Packet.HEADER_GC_WORLD_BOSS:
				ret = RecvWorldBoss()
			Packet.HEADER_GC_WHISPER_DETAILS:
				ret = RecvWhisperDetails()
			Packet.HEADER_GC_DS_PLUS_CHANGE_ATTR_OPEN:
				ret = RecvOpenDragonSoulAttrChange()
			Packet.HEADER_GC_DS_PLUS_CHANGE_ATTR_RESULT:
				ret = RecvDragonSoulChangeAttrResult()
			Packet.HEADER_GC_PREMIUM_PLAYERS:
				ret = RecvPremiumPlayersPacket()
			Packet.HEADER_GC_FISH_EVENT_INFO:
				ret = RecvFishEventInfo()
			Packet.HEADER_GC_CUBE_RENEWAL:
				ret = RecvCubeRenewalPacket()
			Packet.HEADER_GC_REFINE_ELEMENT:
				ret = RecvRefineElementPacket()
			Packet.HEADER_GC_UNK_213:
				ret = RecvUnk213()
			Packet.HEADER_GC_BATTLE_PASS:
				ret = RecvBattlePass()
			Packet.HEADER_GC_SASH:
				ret = RecvSashPacket()
			Packet.HEADER_GC_CL:
				ret = RecvChangeLookPacket()
			Packet.HEADER_GC_DAILY_GIFT:
				ret = RecvDailyGift()
			Packet.HEADER_GC_PRIVATE_SHOP:
				ret = RecvPrivateShop()
			_:
				ret = RecvDefaultPacket(header)

	if not ret:
		RecvErrorPacket(header)

	__ProcessRefresh()


# PythonNetworkStreamPhaseGame.cpp:781 refresh flush at end of GamePhase.
func __ProcessRefresh() -> void:
	var curTime := ELTimer_GetMSec()
	if s_nextRefreshTime > curTime:
		return

	if m_isRefreshCharacterWnd:
		m_isRefreshCharacterWnd = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshCharacter")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshEquipmentWnd:
		m_isRefreshEquipmentWnd = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshEquipment")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshInventoryWnd:
		m_isRefreshInventoryWnd = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshInventory")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshExchangeWnd:
		m_isRefreshExchangeWnd = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshExchange")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshSkillWnd:
		m_isRefreshSkillWnd = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshSkill")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshSafeboxWnd:
		m_isRefreshSafeboxWnd = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshSafebox")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshMallWnd:
		m_isRefreshMallWnd = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshMall")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshStatus:
		m_isRefreshStatus = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshStatus")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshMessengerWnd:
		m_isRefreshMessengerWnd = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshMessenger")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshGuildWndInfoPage:
		m_isRefreshGuildWndInfoPage = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshGuildInfoPage")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshGuildWndBoardPage:
		m_isRefreshGuildWndBoardPage = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshGuildBoardPage")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshGuildWndMemberPage:
		m_isRefreshGuildWndMemberPage = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshGuildMemberPage")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshGuildWndMemberPageGradeComboBox:
		m_isRefreshGuildWndMemberPageGradeComboBox = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshGuildMemberPageGradeComboBox")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshGuildWndSkillPage:
		m_isRefreshGuildWndSkillPage = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshGuildSkillPage")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshGuildWndGradePage:
		m_isRefreshGuildWndGradePage = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshGuildGradePage")
		s_nextRefreshTime = curTime + 300
	if m_isRefreshPrivateShopWindow:
		m_isRefreshPrivateShopWindow = false
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshPrivateShopWindow")
		s_nextRefreshTime = curTime + 300


# PythonNetworkStreamPhaseGame.cpp:925 CPythonNetworkStream::Warp
func Warp(lGlobalX: int, lGlobalY: int) -> void:
	if GetLoadingState():
		_CallInstance("CPythonTextTail", "DestroyAllTextTails")
		_CallInstance("CPythonCharacterManager", "DeleteAllInstances")

	_CallInstance("CPythonBackground", "Destroy")
	_CallInstance("CPythonBackground", "Create")
	_CallInstance("CPythonBackground", "Warp", [lGlobalX, lGlobalY])
	_CallInstance("CPythonBackground", "RefreshShadowLevel")

	var pos := [lGlobalX, lGlobalY]
	__GlobalPositionToLocalPosition(pos)
	var lLocalX := int(pos[0])
	var lLocalY := int(pos[1])
	var fHeight := float(_CallInstance("CPythonBackground", "GetHeight", [float(lLocalX), float(lLocalY)], 0.0))

	_CallInstance("CPythonApplication", "SetCenterPosition", [float(lLocalX), float(lLocalY), fHeight])
	__ShowMapName(lLocalX, lLocalY)

	if GetLoadingState():
		_CallInstance("CPythonBackground", "SetViewDistanceSet", [0, 25600])
		_CallInstance("CPythonBackground", "SelectViewDistanceNum", [0])
		_CallInstance("CPythonApplication", "SetGlobalCenterPosition", [lGlobalX, lGlobalY])


# PythonNetworkStreamPhaseGame.cpp:955 CPythonNetworkStream::__ShowMapName
func __ShowMapName(lLocalX: int, lLocalY: int) -> void:
	var c_rstrMapFileName := String(_CallInstance("CPythonBackground", "GetWarpMapName", [], ""))
	_CallPhaseWnd(PHASE_WINDOW_GAME, "ShowMapName", [c_rstrMapFileName, lLocalX, lLocalY])


# PythonNetworkStreamPhaseGame.cpp:961 CPythonNetworkStream::__LeaveGamePhase
func __LeaveGamePhase() -> void:
	_CallFree("CInstanceBase", "ClearPVPKeySystem")
	__ClearNetworkActorManager()
	m_bComboSkillFlag = false
	_CallInstance("CPythonCharacterManager", "Destroy")
	_CallInstance("CPythonItem", "Destroy")


# --- Group 1: Observer, Warp, Duel, PVP, Hack, Messenger-Send, State, Chat, Whisper, Points ---


# PythonNetworkStreamPhaseGame.cpp:999 CPythonNetworkStream::RecvObserverAddPacket
func RecvObserverAddPacket() -> bool:
	var pkt := RecvPacket("TPacketGCObserverAdd")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonMiniMap", "AddObserver",
		[int(pkt["vid"]), float(int(pkt["x"])) * 100.0, float(int(pkt["y"])) * 100.0])
	return true


# PythonNetworkStreamPhaseGame.cpp:1014 CPythonNetworkStream::SendTargetInfoLoadPacket
func SendTargetInfoLoadPacket(dwVID: int) -> bool:
	if not SendPacket("TPacketCGTargetInfoLoad", {"header": Packet.HEADER_CG_TARGET_INFO_LOAD, "dwVID": dwVID}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:1027 CPythonNetworkStream::RecvUnk213
func RecvUnk213() -> bool:
	var pkt := RecvPacket("TPacketGCUnk213")
	return not pkt.is_empty()


# PythonNetworkStreamPhaseGame.cpp:1035 CPythonNetworkStream::RecvObserverRemovePacket
func RecvObserverRemovePacket() -> bool:
	var pkt := RecvPacket("TPacketGCObserverAdd")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonMiniMap", "RemoveObserver", [int(pkt["vid"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:1048 CPythonNetworkStream::RecvObserverMovePacket
func RecvObserverMovePacket() -> bool:
	var pkt := RecvPacket("TPacketGCObserverMove")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonMiniMap", "MoveObserver",
		[int(pkt["vid"]), float(int(pkt["x"])) * 100.0, float(int(pkt["y"])) * 100.0])
	return true


# PythonNetworkStreamPhaseGame.cpp:1063 CPythonNetworkStream::RecvWarpPacket
func RecvWarpPacket() -> bool:
	var pkt := RecvPacket("TPacketGCWarp")
	if pkt.is_empty():
		return false
	if GetLoadingState():
		CWindow.CallHandler(m_poHandler, "StartWarpingPhase", [int(pkt["lX"]), int(pkt["lY"])])
	__DirectEnterMode_Set(m_dwSelectedCharacterIndex)
	Connect(int(pkt["lAddr"]), int(pkt["wPort"]))
	return true


# PythonNetworkStreamPhaseGame.cpp:1080 CPythonNetworkStream::RecvDuelStartPacket
# Defect: unsigned `(wSize - sizeof(kDuelStartPacket)) / 4` underflows if wSize < 3; guarded here.
func RecvDuelStartPacket() -> bool:
	var pkt := RecvPacket("TPacketGCDuelStart")
	if pkt.is_empty():
		return false
	var rem := int(pkt["wSize"]) - Packet.SizeOf("TPacketGCDuelStart")
	if rem < 0:
		return false
	var count := rem / 4
	var pkInstMain: Variant = _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null)
	if pkInstMain == null:
		if rem > 0:
			Recv(rem)
		push_error("CPythonNetworkStream::RecvDuelStartPacket - MainCharacter is NULL")
		return false
	var dwVIDSrc := int(_CallMember(pkInstMain, "CInstanceBase", "GetVirtualID", [], 0))
	for _i in count:
		var raw := RecvBytes(4)
		if raw.size() < 4:
			return false
		var dwVIDDest := raw.decode_u32(0)
		_CallFree("CInstanceBase", "InsertDUELKey", [dwVIDSrc, dwVIDDest])
	var trailing := rem % 4
	if trailing > 0:
		Recv(trailing)
	if count == 0:
		_CallMember(pkInstMain, "CInstanceBase", "SetDuelMode", [_DUEL_CANNOTATTACK])
	else:
		_CallMember(pkInstMain, "CInstanceBase", "SetDuelMode", [_DUEL_START])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "CloseTargetBoard")
	_CallInstance("CPythonCharacterManager", "RefreshAllPCTextTail")
	return true


# PythonNetworkStreamPhaseGame.cpp:1117 CPythonNetworkStream::RecvPVPPacket
func RecvPVPPacket() -> bool:
	var pkt := RecvPacket("TPacketGCPVP")
	if pkt.is_empty():
		return false
	var dwVIDSrc := int(pkt["dwVIDSrc"])
	var dwVIDDst := int(pkt["dwVIDDst"])
	match int(pkt["bMode"]):
		_PVP_MODE_AGREE:
			_CallInstance("CPythonCharacterManager", "RemovePVPKey", [dwVIDSrc, dwVIDDst])
			if bool(_CallInstance("CPythonPlayer", "IsMainCharacterIndex", [dwVIDDst], false)):
				_CallInstance("CPythonPlayer", "RememberChallengeInstance", [dwVIDSrc])
			if bool(_CallInstance("CPythonPlayer", "IsMainCharacterIndex", [dwVIDSrc], false)):
				_CallInstance("CPythonPlayer", "RememberCantFightInstance", [dwVIDDst])
		_PVP_MODE_REVENGE:
			_CallInstance("CPythonCharacterManager", "RemovePVPKey", [dwVIDSrc, dwVIDDst])
			if bool(_CallInstance("CPythonPlayer", "IsMainCharacterIndex", [dwVIDDst], false)):
				_CallInstance("CPythonPlayer", "RememberRevengeInstance", [dwVIDSrc])
			if bool(_CallInstance("CPythonPlayer", "IsMainCharacterIndex", [dwVIDSrc], false)):
				_CallInstance("CPythonPlayer", "RememberCantFightInstance", [dwVIDDst])
		_PVP_MODE_FIGHT:
			_CallInstance("CPythonCharacterManager", "InsertPVPKey", [dwVIDSrc, dwVIDDst])
			_CallInstance("CPythonPlayer", "ForgetInstance", [dwVIDSrc])
			_CallInstance("CPythonPlayer", "ForgetInstance", [dwVIDDst])
		_PVP_MODE_NONE:
			_CallInstance("CPythonCharacterManager", "RemovePVPKey", [dwVIDSrc, dwVIDDst])
			_CallInstance("CPythonPlayer", "ForgetInstance", [dwVIDSrc])
			_CallInstance("CPythonPlayer", "ForgetInstance", [dwVIDDst])
	__RefreshTargetBoardByVID(dwVIDSrc)
	__RefreshTargetBoardByVID(dwVIDDst)
	return true


# PythonNetworkStreamPhaseGame.cpp:1177 CPythonNetworkStream::__SendWarpPacket
func __SendWarpPacket() -> void:
	SendPacket("TPacketCGWarp", {"bHeader": Packet.HEADER_GC_WARP})


# PythonNetworkStreamPhaseGame.cpp:1187 CPythonNetworkStream::NotifyHack
func NotifyHack(c_szMsg: String) -> void:
	m_kQue_stHack.append(c_szMsg)


# PythonNetworkStreamPhaseGame.cpp:1196 CPythonNetworkStream::__SendHack
func __SendHack(c_szMsg: String) -> bool:
	var pkt := {
		"bHeader": Packet.HEADER_CG_HACK,
		"szBuf": __StrNCpy(c_szMsg, 254),
	}
	if not SendPacket("TPacketCGHack", pkt):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:1210 CPythonNetworkStream::SendMessengerAddByVIDPacket
func SendMessengerAddByVIDPacket(vid: int) -> bool:
	if not SendPacket("TPacketCGMessenger", {"header": Packet.HEADER_CG_MESSENGER, "subheader": 0}):
		return false
	var payload := PackedByteArray()
	payload.resize(4)
	payload.encode_u32(0, vid & 0xFFFFFFFF)
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:1222 CPythonNetworkStream::SendMessengerAddByNamePacket
func SendMessengerAddByNamePacket(c_szName: String) -> bool:
	if not SendPacket("TPacketCGMessenger", {"header": Packet.HEADER_CG_MESSENGER, "subheader": 1}):
		return false
	var buf := PackedByteArray()
	buf.resize(Packet.CHARACTER_NAME_MAX_LEN)
	var src := __StrNCpy(c_szName, Packet.CHARACTER_NAME_MAX_LEN - 1)
	for i in mini(src.size(), Packet.CHARACTER_NAME_MAX_LEN - 1):
		buf[i] = src[i]
	if not Send(buf):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:1239 CPythonNetworkStream::SendMessengerRemovePacket
func SendMessengerRemovePacket(c_szKey: String, c_szName: String) -> bool:
	if not SendPacket("TPacketCGMessenger", {"header": Packet.HEADER_CG_MESSENGER, "subheader": 2}):
		return false
	var buf := PackedByteArray()
	buf.resize(Packet.CHARACTER_NAME_MAX_LEN)
	var src := __StrNCpy(c_szKey, Packet.CHARACTER_NAME_MAX_LEN - 1)
	for i in mini(src.size(), Packet.CHARACTER_NAME_MAX_LEN - 1):
		buf[i] = src[i]
	if not Send(buf):
		return false
	__RefreshTargetBoardByName(c_szName)
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:1254 CPythonNetworkStream::SendCharacterStatePacket
func SendCharacterStatePacket(c_rkPPosDst: Vector2, fDstRot: float, eFunc: int, uArg: int) -> bool:
	if not __CanActMainInstance():
		return true
	var rot := fDstRot
	if rot < 0.0:
		rot = 360.0 + rot
	elif rot > 360.0:
		rot = fmod(rot, 360.0)
	var pos := [int(c_rkPPosDst.x), int(c_rkPPosDst.y)]
	__LocalPositionToGlobalPosition(pos)
	var pkt := {
		"bHeader": Packet.HEADER_CG_CHARACTER_MOVE,
		"bFunc": eFunc & 0xFF,
		"bArg": uArg & 0xFF,
		"bRot": int(rot / 5.0) & 0xFF,
		"lX": int(pos[0]),
		"lY": int(pos[1]),
		"dwTime": int(_CallFree("ELTimer", "ELTimer_GetServerMSec", [], ELTimer_GetMSec())) & 0xFFFFFFFF,
	}
	if not SendPacket("TPacketCGMove", pkt):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:1295 CPythonNetworkStream::SendUseSkillPacket
func SendUseSkillPacket(dwSkillIndex: int, dwTargetVID: int = 0) -> bool:
	var pkt := {
		"bHeader": Packet.HEADER_CG_USE_SKILL,
		"dwVnum": dwSkillIndex,
		"dwTargetVID": dwTargetVID,
	}
	if not SendPacket("TPacketCGUseSkill", pkt):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:1310 CPythonNetworkStream::SendChatPacket
func SendChatPacket(c_szChat: String, byType: int = _CHAT_TYPE_TALKING) -> bool:
	if c_szChat.is_empty():
		return true
	var chat := c_szChat
	var raw := Packet.CBytes(chat)
	if raw.size() >= 512:
		return true
	if chat.begins_with("/"):
		if chat.length() == 1:
			if not m_strLastCommand.is_empty():
				chat = m_strLastCommand
				raw = Packet.CBytes(chat)
		else:
			m_strLastCommand = chat
	if ClientCommand(chat):
		return true
	var textBytes := raw.duplicate()
	textBytes.append(0)
	var pkt := {
		"header": Packet.HEADER_CG_CHAT,
		"length": Packet.SizeOf("TPacketCGChat") + textBytes.size(),
		"type": byType & 0xFF,
	}
	if not SendPacket("TPacketCGChat", pkt):
		return false
	if not Send(textBytes):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:1351 CPythonNetworkStream::RegisterEmoticonString
func RegisterEmoticonString(pcEmoticonString: String) -> void:
	if m_EmoticonStringVector.size() >= 256:
		return
	m_EmoticonStringVector.append(pcEmoticonString)


# PythonNetworkStreamPhaseGame.cpp:1361 CPythonNetworkStream::ParseEmoticon
func ParseEmoticon(pChatMsg: String, pdwEmoticon: Array) -> bool:
	for dwEmoticonIndex in m_EmoticonStringVector.size():
		var emo := String(m_EmoticonStringVector[dwEmoticonIndex])
		if not emo.is_empty() and pChatMsg.begins_with(emo):
			pdwEmoticon[0] = dwEmoticonIndex
			return true
	return false


# PythonNetworkStreamPhaseGame.cpp:1514 CPythonNetworkStream::RecvChatPacket
# Defect: unsigned `kChat.size - sizeof(kChat)` underflows if size < header; guarded here.
func RecvChatPacket() -> bool:
	var kChat := RecvPacket("TPacketGCChat")
	if kChat.is_empty():
		return false
	var uChatSize := int(kChat["size"]) - Packet.SizeOf("TPacketGCChat")
	if uChatSize < 0:
		return false
	var raw := RecvBytes(uChatSize) if uChatSize > 0 else PackedByteArray()
	if raw.size() < uChatSize:
		return false
	var buf := Packet.CString(raw)
	var chatType := int(kChat["type"])
	if chatType >= _CHAT_TYPE_MAX_NUM:
		return true
	if chatType == _CHAT_TYPE_COMMAND:
		ServerCommand(buf)
		return true
	var vid := int(kChat["dwVID"])
	var line := buf
	if vid != 0:
		var pkInstChatter: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [vid], null)
		if pkInstChatter == null:
			return true
		if chatType in [_CHAT_TYPE_TALKING, _CHAT_TYPE_PARTY, _CHAT_TYPE_GUILD, _CHAT_TYPE_SHOUT, _CHAT_TYPE_WHISPER]:
			var colon := buf.find(":")
			var p := buf.substr(colon + 2) if colon >= 0 and colon + 2 <= buf.length() else buf
			var outEmo := [0]
			if ParseEmoticon(p, outEmo):
				_CallMember(pkInstChatter, "CInstanceBase", "SetEmoticon", [outEmo[0]])
				return true
			line = p
		if chatType != _CHAT_TYPE_SHOUT:
			_CallInstance("CPythonTextTail", "RegisterChatTail", [vid, line])
		if chatType == _CHAT_TYPE_TALKING:
			_CallInstance("CPythonChat", "AppendChat", [chatType, buf])
		else:
			_CallInstance("CPythonChat", "AppendChat", [chatType, buf])
	else:
		if chatType == _CHAT_TYPE_NOTICE:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_SetTipMessage", [buf])
		elif chatType == _CHAT_TYPE_BIG_NOTICE:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_SetBigMessage", [buf])
		elif chatType == _CHAT_TYPE_SHOUT:
			var colon := buf.find(":")
			if colon >= 0:
				var p := buf.substr(colon + 2) if colon + 2 <= buf.length() else ""
				if m_isEnableChatInsultFilter:
					var _filtered := IsChatInsultIn(p)
		_CallInstance("CPythonChat", "AppendChat", [chatType, buf])
	return true


# PythonNetworkStreamPhaseGame.cpp:1700 CPythonNetworkStream::RecvWhisperPacket
# Defect: unsigned `wSize - sizeof(whisperPacket)` underflows if wSize < header; guarded here.
func RecvWhisperPacket() -> bool:
	var pkt := RecvPacket("TPacketGCWhisper")
	if pkt.is_empty():
		return false
	var bodySize := int(pkt["wSize"]) - Packet.SizeOf("TPacketGCWhisper")
	if bodySize < 0:
		return false
	var raw := RecvBytes(bodySize) if bodySize > 0 else PackedByteArray()
	if raw.size() < bodySize:
		return false
	var buf := Packet.CString(raw)
	var bType := int(pkt["bType"])
	var nameFrom := Packet.CString(pkt["szNameFrom"])
	if bType == _WHISPER_TYPE_CHAT or bType == _WHISPER_TYPE_GM or bType == _WHISPER_TYPE_OFFLINE:
		var line := "%s : %s" % [nameFrom, buf]
		_CallPhaseWnd(PHASE_WINDOW_GAME, "OnRecvWhisper", [bType, nameFrom, line])
	elif bType == _WHISPER_TYPE_SYSTEM or bType == _WHISPER_TYPE_ERROR:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "OnRecvWhisperSystemMessage", [bType, nameFrom, buf])
	else:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "OnRecvWhisperError", [bType, nameFrom, buf])
	return true


# PythonNetworkStreamPhaseGame.cpp:1745 CPythonNetworkStream::SendWhisperPacket
func SendWhisperPacket(name: String, c_szChat: String) -> bool:
	var raw := Packet.CBytes(c_szChat)
	if raw.size() >= 255:
		return true
	var textBytes := raw.duplicate()
	textBytes.append(0)
	var pkt := {
		"bHeader": Packet.HEADER_CG_WHISPER,
		"wSize": Packet.SizeOf("TPacketCGWhisper") + textBytes.size(),
		"szNameTo": __StrNCpy(name, Packet.CHARACTER_NAME_MAX_LEN),
	}
	if not SendPacket("TPacketCGWhisper", pkt):
		return false
	if not Send(textBytes):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:1766 CPythonNetworkStream::RecvPointChange
func RecvPointChange() -> bool:
	var pkt := RecvPacket("TPacketGCPointChange")
	if pkt.is_empty():
		return false
	var pType := int(pkt["Type"])
	var dwVID := int(pkt["dwVID"])
	var value := int(pkt["value"])
	_CallInstance("CPythonCharacterManager", "ShowPointEffect", [pType, dwVID])
	var pInstance: Variant = _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null)
	if pInstance != null and dwVID == int(_CallMember(pInstance, "CInstanceBase", "GetVirtualID", [], -1)):
		_CallInstance("CPythonPlayer", "SetStatus", [pType, value])
		var hasSlot := m_dwSelectedCharacterIndex >= 0 and m_dwSelectedCharacterIndex < m_akSimplePlayerInfo.size()
		match pType:
			_POINT_STAT_RESET_COUNT:
				__RefreshStatus()
			_POINT_PLAYTIME:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["dwPlayMinutes"] = value
			POINT_LEVEL:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["byLevel"] = value & 0xFF
				__RefreshStatus()
				__RefreshSkillWindow()
			POINT_ST:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["byST"] = value & 0xFF
				__RefreshStatus()
				__RefreshSkillWindow()
			POINT_DX:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["byDX"] = value & 0xFF
				__RefreshStatus()
				__RefreshSkillWindow()
			POINT_HT:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["byHT"] = value & 0xFF
				__RefreshStatus()
				__RefreshSkillWindow()
			POINT_IQ:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["byIQ"] = value & 0xFF
				__RefreshStatus()
				__RefreshSkillWindow()
			POINT_CONQUEROR_LEVEL:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["byConquerorLevel"] = value & 0xFF
				__RefreshStatus()
				__RefreshSkillWindow()
			POINT_SUNGMA_STR:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["bySungmaStr"] = value & 0xFF
				__RefreshStatus()
				__RefreshSkillWindow()
			POINT_SUNGMA_HP:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["bySungmaHp"] = value & 0xFF
				__RefreshStatus()
				__RefreshSkillWindow()
			POINT_SUNGMA_MOVE:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["bySungmaMove"] = value & 0xFF
				__RefreshStatus()
				__RefreshSkillWindow()
			POINT_SUNGMA_IMMUNE:
				if hasSlot:
					m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]["bySungmaImmune"] = value & 0xFF
				__RefreshStatus()
				__RefreshSkillWindow()
			_POINT_SKILL, _POINT_SUB_SKILL, _POINT_HORSE_SKILL:
				__RefreshSkillWindow()
			_POINT_ENERGY:
				if value == 0:
					_CallInstance("CPythonPlayer", "SetStatus", [_POINT_ENERGY_END_TIME, 0])
				__RefreshStatus()
			_:
				__RefreshStatus()
	return true


# PythonNetworkStreamPhaseGame.cpp:5703 CPythonNetworkStream::RecvGoldChange
func RecvGoldChange() -> bool:
	var pkt := RecvPacket("TPacketGCGoldChange")
	if pkt.is_empty():
		return false
	var pInstance: Variant = _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null)
	if pInstance != null and int(pkt["dwVID"]) == int(_CallMember(pInstance, "CInstanceBase", "GetVirtualID", [], -1)):
		_CallInstance("CPythonPlayer", "SetGold", [int(pkt["value"])])
		if int(pkt["amount"]) > 0:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "OnPickMoney", [int(pkt["amount"])])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshStatus")
	return true


# PythonNetworkStreamPhaseGame.cpp:1921 CPythonNetworkStream::RecvStunPacket
func RecvStunPacket() -> bool:
	var pkt := RecvPacket("TPacketGCStun")
	if pkt.is_empty():
		return false
	var pkInstSel: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["vid"])], null)
	if pkInstSel != null:
		if _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null) == pkInstSel:
			_CallMember(pkInstSel, "CInstanceBase", "Die")
		else:
			_CallMember(pkInstSel, "CInstanceBase", "Stun")
	return true


# PythonNetworkStreamPhaseGame.cpp:1947 CPythonNetworkStream::RecvDeadPacket
func RecvDeadPacket() -> bool:
	var pkt := RecvPacket("TPacketGCDead")
	if pkt.is_empty():
		return false
	var pkChrInstSel: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["vid"])], null)
	if pkChrInstSel != null:
		var pkInstMain: Variant = _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null)
		if pkInstMain == pkChrInstSel:
			if not bool(_CallMember(pkInstMain, "CInstanceBase", "GetDuelMode", [], false)):
				_CallPhaseWnd(PHASE_WINDOW_GAME, "OnGameOver")
			_CallInstance("CPythonPlayer", "NotifyDeadMainCharacter")
		_CallMember(pkChrInstSel, "CInstanceBase", "Die")
	return true


# PythonNetworkStreamPhaseGame.cpp:1977 CPythonNetworkStream::SendCharacterPositionPacket
func SendCharacterPositionPacket(iPosition: int) -> bool:
	if not SendPacket("TPacketCGPosition", {"header": Packet.HEADER_CG_CHARACTER_POSITION, "position": iPosition & 0xFF}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:1995 CPythonNetworkStream::Envanter_paketi
func Envanter_paketi() -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGEnvanter", {"header": _ENVANTER_BLACK}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2015 CPythonNetworkStream::SendOnClickPacket
func SendOnClickPacket(vid: int) -> bool:
	if not SendPacket("TPacketCGOnClick", {"header": Packet.HEADER_CG_ON_CLICK, "vid": vid}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2031 CPythonNetworkStream::RecvCharacterPositionPacket
func RecvCharacterPositionPacket() -> bool:
	var pkt := RecvPacket("TPacketGCPosition")
	if pkt.is_empty():
		return false
	var _pChrInstance: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["vid"])], null)
	return true


# PythonNetworkStreamPhaseGame.cpp:2048 CPythonNetworkStream::RecvMotionPacket
func RecvMotionPacket() -> bool:
	var pkt := RecvPacket("TPacketGCMotion")
	if pkt.is_empty():
		return false
	var pMainInstance: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["vid"])], null)
	if int(pkt["victim_vid"]) != 0:
		var _pVictim: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["victim_vid"])], null)
	if pMainInstance == null:
		return false
	return true


# --- Group 2: Shop, Exchange, Quest, Script, Skill, Damage, Target, Mount, Speed, Attack, Fly -

const _SHOP_SUBHEADER_GC_START := 0
const _SHOP_SUBHEADER_GC_END := 1
const _SHOP_SUBHEADER_GC_UPDATE_ITEM := 2
const _SHOP_SUBHEADER_GC_UPDATE_PRICE := 3
const _SHOP_SUBHEADER_GC_OK := 4
const _SHOP_SUBHEADER_GC_NOT_ENOUGH_MONEY := 5
const _SHOP_SUBHEADER_GC_SOLDOUT := 6
const _SHOP_SUBHEADER_GC_INVENTORY_FULL := 7
const _SHOP_SUBHEADER_GC_INVALID_POS := 8
const _SHOP_SUBHEADER_GC_SOLD_OUT := 9
const _SHOP_SUBHEADER_GC_START_EX := 10
const _SHOP_SUBHEADER_GC_NOT_ENOUGH_MONEY_EX := 11
const _SHOP_SUBHEADER_GC_NOT_ENOUGH_ITEM := 12
const _SHOP_SUBHEADER_GC_NOT_ENOUGH_EXP := 13

const _EXCHANGE_SUBHEADER_CG_START := 0
const _EXCHANGE_SUBHEADER_CG_ITEM_ADD := 1
const _EXCHANGE_SUBHEADER_CG_ITEM_DEL := 2
const _EXCHANGE_SUBHEADER_CG_ELK_ADD := 3
const _EXCHANGE_SUBHEADER_CG_ACCEPT := 4
const _EXCHANGE_SUBHEADER_CG_CANCEL := 5

const _EXCHANGE_SUBHEADER_GC_START := 0
const _EXCHANGE_SUBHEADER_GC_ITEM_ADD := 1
const _EXCHANGE_SUBHEADER_GC_ITEM_DEL := 2
const _EXCHANGE_SUBHEADER_GC_ELK_ADD := 3
const _EXCHANGE_SUBHEADER_GC_ACCEPT := 4
const _EXCHANGE_SUBHEADER_GC_END := 5
const _EXCHANGE_SUBHEADER_GC_ALREADY := 6
const _EXCHANGE_SUBHEADER_GC_LESS_GOLD := 7

const _QUEST_SEND_IS_BEGIN := 1 << 0
const _QUEST_SEND_TITLE := 1 << 1
const _QUEST_SEND_CLOCK_NAME := 1 << 2
const _QUEST_SEND_CLOCK_VALUE := 1 << 3
const _QUEST_SEND_COUNTER_NAME := 1 << 4
const _QUEST_SEND_COUNTER_VALUE := 1 << 5
const _QUEST_SEND_ICON_FILE := 1 << 6


# PythonNetworkStreamPhaseGame.cpp:2067 CPythonNetworkStream::RecvShopPacket
# Defect: unsigned `packet_shop.size - sizeof(packet_shop)` can underflow; guarded here.
func RecvShopPacket() -> bool:
	var pkt := RecvPacket("TPacketGCShop")
	if pkt.is_empty():
		return false
	var iSize := int(pkt["size"]) - Packet.SizeOf("TPacketGCShop")
	if iSize < 0:
		return false
	var vecBuffer := RecvBytes(iSize) if iSize > 0 else PackedByteArray()
	if vecBuffer.size() < iSize:
		return false

	match int(pkt["subheader"]):
		_SHOP_SUBHEADER_GC_START:
			_CallInstance("CPythonShop", "Clear")
			if vecBuffer.size() >= 4:
				var dwVID := vecBuffer.decode_u32(0)
				var startPkt := Packet.Decode("TPacketGCShopStart", vecBuffer.slice(4))
				if not startPkt.is_empty():
					var items: Array = startPkt["items"]
					for i in items.size():
						_CallInstance("CPythonShop", "SetItemData", [i, items[i]])
				_CallPhaseWnd(PHASE_WINDOW_GAME, "StartShop", [dwVID])
		_SHOP_SUBHEADER_GC_START_EX:
			_CallInstance("CPythonShop", "Clear")
			var startEx := Packet.Decode("TPacketGCShopStartEx", vecBuffer)
			if not startEx.is_empty():
				var readPoint := Packet.SizeOf("TPacketGCShopStartEx")
				var dwVID := int(startEx["owner_vid"])
				var tabCount := int(startEx["shop_tab_count"])
				_CallInstance("CPythonShop", "SetTabCount", [tabCount])
				var tabSize := Packet.SizeOf("TSubPacketShopTab")
				for i in tabCount:
					if readPoint + tabSize > vecBuffer.size():
						break
					var tab := Packet.Decode("TSubPacketShopTab", vecBuffer.slice(readPoint, readPoint + tabSize))
					readPoint += tabSize
					_CallInstance("CPythonShop", "SetTabCoinType", [i, int(tab["coin_type"])])
					_CallInstance("CPythonShop", "SetTabName", [i, Packet.CString(tab["name"])])
					var items: Array = tab["items"]
					for j in items.size():
						_CallInstance("CPythonShop", "SetItemData", [i, j, items[j]])
				_CallPhaseWnd(PHASE_WINDOW_GAME, "StartShop", [dwVID])
		_SHOP_SUBHEADER_GC_END:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "EndShop")
		_SHOP_SUBHEADER_GC_UPDATE_ITEM:
			var upd := Packet.Decode("TPacketGCShopUpdateItem", vecBuffer)
			if not upd.is_empty():
				_CallInstance("CPythonShop", "SetItemData", [int(upd["pos"]), upd["item"]])
				_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshShop")
		_SHOP_SUBHEADER_GC_UPDATE_PRICE:
			if vecBuffer.size() >= 8:
				_CallPhaseWnd(PHASE_WINDOW_GAME, "SetShopSellingPrice", [vecBuffer.decode_s64(0)])
		_SHOP_SUBHEADER_GC_NOT_ENOUGH_MONEY:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "OnShopError", ["NOT_ENOUGH_MONEY"])
		_SHOP_SUBHEADER_GC_NOT_ENOUGH_MONEY_EX:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "OnShopError", ["NOT_ENOUGH_MONEY_EX"])
		_SHOP_SUBHEADER_GC_SOLDOUT:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "OnShopError", ["SOLDOUT"])
		_SHOP_SUBHEADER_GC_INVENTORY_FULL:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "OnShopError", ["INVENTORY_FULL"])
		_SHOP_SUBHEADER_GC_INVALID_POS:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "OnShopError", ["INVALID_POS"])
		_SHOP_SUBHEADER_GC_NOT_ENOUGH_ITEM:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "OnShopError", ["NOT_ENOUGH_ITEM"])
		_SHOP_SUBHEADER_GC_NOT_ENOUGH_EXP:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "OnShopError", ["NOT_ENOUGH_EXP"])
	return true


# PythonNetworkStreamPhaseGame.cpp:2195 CPythonNetworkStream::RecvExchangePacket
func RecvExchangePacket() -> bool:
	var pkt := RecvPacket("TPacketGCExchange")
	if pkt.is_empty():
		return false
	var isMe := int(pkt["is_me"]) != 0
	match int(pkt["subheader"]):
		_EXCHANGE_SUBHEADER_GC_START:
			_CallInstance("CPythonExchange", "Clear")
			_CallInstance("CPythonExchange", "Start")
			_CallInstance("CPythonExchange", "SetSelfName", [_CallInstance("CPythonPlayer", "GetName", [], "")])
			_CallInstance("CPythonExchange", "SetSelfRace", [_CallInstance("CPythonPlayer", "GetRace", [], 0)])
			_CallInstance("CPythonExchange", "SetSelfLevel", [_CallInstance("CPythonPlayer", "GetStatus", [POINT_LEVEL], 0)])
			var pChr: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["arg1"])], null)
			if pChr != null:
				_CallInstance("CPythonExchange", "SetTargetName", [_CallMember(pChr, "CInstanceBase", "GetNameString", [], "")])
				_CallInstance("CPythonExchange", "SetTargetRace", [_CallMember(pChr, "CInstanceBase", "GetRace", [], 0)])
				_CallInstance("CPythonExchange", "SetTargetLevel", [_CallMember(pChr, "CInstanceBase", "GetLevel", [], 0)])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "StartExchange")
		_EXCHANGE_SUBHEADER_GC_ITEM_ADD:
			var arg2: Dictionary = pkt["arg2"]
			var iSlotIndex := int(arg2["cell"])
			var alValues: Array = pkt["alValues"]
			var aAttr: Array = pkt["aAttr"]
			if isMe:
				_CallInstance("CPythonExchange", "SetItemToSelf", [iSlotIndex, int(pkt["arg1"]), int(pkt["arg3"]) & 0xFFFF])
				for i in Packet.ITEM_SOCKET_SLOT_MAX_NUM:
					_CallInstance("CPythonExchange", "SetItemMetinSocketToSelf", [iSlotIndex, i, int(alValues[i])])
				for j in Packet.ITEM_ATTRIBUTE_SLOT_MAX_NUM:
					var attr: Dictionary = aAttr[j]
					_CallInstance("CPythonExchange", "SetItemAttributeToSelf", [iSlotIndex, j, int(attr["bType"]), int(attr["sValue"])])
				var arg4: Dictionary = pkt["arg4"]
				_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_AddItemToExchange",
					[int(arg4["window_type"]), int(arg4["cell"]), iSlotIndex])
				_CallInstance("CPythonExchange", "SetItemRefineElementToSelf", [iSlotIndex, int(pkt["dwRefineElement"])])
				_CallInstance("CPythonExchange", "SetItemTransmutation", [iSlotIndex, int(pkt["dwTransmutation"]), true])
			else:
				_CallInstance("CPythonExchange", "SetItemToTarget", [iSlotIndex, int(pkt["arg1"]), int(pkt["arg3"]) & 0xFFFF])
				for i in Packet.ITEM_SOCKET_SLOT_MAX_NUM:
					_CallInstance("CPythonExchange", "SetItemMetinSocketToTarget", [iSlotIndex, i, int(alValues[i])])
				for j in Packet.ITEM_ATTRIBUTE_SLOT_MAX_NUM:
					var attr: Dictionary = aAttr[j]
					_CallInstance("CPythonExchange", "SetItemAttributeToTarget", [iSlotIndex, j, int(attr["bType"]), int(attr["sValue"])])
				_CallInstance("CPythonExchange", "SetItemTransmutation", [iSlotIndex, int(pkt["dwTransmutation"]), false])
				_CallInstance("CPythonExchange", "SetItemRefineElementToTarget", [iSlotIndex, int(pkt["dwRefineElement"])])
			__RefreshExchangeWindow()
			__RefreshInventoryWindow()
		_EXCHANGE_SUBHEADER_GC_ITEM_DEL:
			if isMe:
				_CallInstance("CPythonExchange", "DelItemOfSelf", [int(pkt["arg1"]) & 0xFF])
			else:
				_CallInstance("CPythonExchange", "DelItemOfTarget", [int(pkt["arg1"]) & 0xFF])
			__RefreshExchangeWindow()
			__RefreshInventoryWindow()
		_EXCHANGE_SUBHEADER_GC_ELK_ADD:
			if isMe:
				_CallInstance("CPythonExchange", "SetElkToSelf", [int(pkt["arg1"])])
			else:
				_CallInstance("CPythonExchange", "SetElkToTarget", [int(pkt["arg1"])])
			__RefreshExchangeWindow()
		_EXCHANGE_SUBHEADER_GC_ACCEPT:
			if isMe:
				_CallInstance("CPythonExchange", "SetAcceptToSelf", [int(pkt["arg1"]) & 0xFF])
			else:
				_CallInstance("CPythonExchange", "SetAcceptToTarget", [int(pkt["arg1"]) & 0xFF])
			__RefreshExchangeWindow()
		_EXCHANGE_SUBHEADER_GC_END:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "EndExchange")
			__RefreshInventoryWindow()
			_CallInstance("CPythonExchange", "End")
	return true


# PythonNetworkStreamPhaseGame.cpp:2328 CPythonNetworkStream::RecvQuestInfoPacket
func RecvQuestInfoPacket() -> bool:
	var pkt := PeekPacket("TPacketGCQuestInfo")
	if pkt.is_empty():
		return false
	var totalSize := int(pkt["size"])
	if GetRecvBufferSize() < totalSize:
		return false
	Recv(Packet.SizeOf("TPacketGCQuestInfo"))

	var flag := int(pkt["flag"])
	var index := int(pkt["index"])
	var cIndex := int(pkt["c_index"])
	var qType := 2 # UPDATE
	if (flag & _QUEST_SEND_IS_BEGIN) != 0:
		var b := RecvBytes(1)
		if b.is_empty():
			return false
		qType = 1 if int(b[0]) != 0 else 3 # BEGIN / END

	var szTitle := ""
	var szClockName := ""
	var iClockValue := 0
	var szCounterName := ""
	var iCounterValue := 0
	var szIconFileName := ""
	if (flag & _QUEST_SEND_TITLE) != 0:
		szTitle = Packet.CString(RecvBytes(31))
	if (flag & _QUEST_SEND_CLOCK_NAME) != 0:
		szClockName = Packet.CString(RecvBytes(17))
	if (flag & _QUEST_SEND_CLOCK_VALUE) != 0:
		var b := RecvBytes(4)
		iClockValue = b.decode_s32(0) if b.size() == 4 else 0
	if (flag & _QUEST_SEND_COUNTER_NAME) != 0:
		szCounterName = Packet.CString(RecvBytes(17))
	if (flag & _QUEST_SEND_COUNTER_VALUE) != 0:
		var b := RecvBytes(4)
		iCounterValue = b.decode_s32(0) if b.size() == 4 else 0
	if (flag & _QUEST_SEND_ICON_FILE) != 0:
		szIconFileName = Packet.CString(RecvBytes(25))

	if qType == 3:
		_CallInstance("CPythonQuest", "DeleteQuestInstance", [index])
	else:
		if qType == 1 or not bool(_CallInstance("CPythonQuest", "IsQuest", [index], false)):
			_CallInstance("CPythonQuest", "MakeQuest", [index, cIndex])
		if (flag & _QUEST_SEND_TITLE) != 0:
			_CallInstance("CPythonQuest", "SetQuestTitle", [index, szTitle])
		if (flag & _QUEST_SEND_CLOCK_NAME) != 0:
			_CallInstance("CPythonQuest", "SetQuestClockName", [index, szClockName])
		if (flag & _QUEST_SEND_CLOCK_VALUE) != 0:
			_CallInstance("CPythonQuest", "SetQuestClockValue", [index, iClockValue])
		if (flag & _QUEST_SEND_COUNTER_NAME) != 0:
			_CallInstance("CPythonQuest", "SetQuestCounterName", [index, szCounterName])
		if (flag & _QUEST_SEND_COUNTER_VALUE) != 0:
			_CallInstance("CPythonQuest", "SetQuestCounterValue", [index, iCounterValue])
		if (flag & _QUEST_SEND_ICON_FILE) != 0:
			_CallInstance("CPythonQuest", "SetQuestIconFileName", [index, szIconFileName])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshQuest")
	return true


# PythonNetworkStreamPhaseGame.cpp:2481 CPythonNetworkStream::RecvQuestConfirmPacket
func RecvQuestConfirmPacket() -> bool:
	var pkt := RecvPacket("TPacketGCQuestConfirm")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_OnQuestConfirm",
		[Packet.CString(pkt["msg"]), int(pkt["timeout"]), int(pkt["requestPID"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:2499 CPythonNetworkStream::RecvRequestMakeGuild
func RecvRequestMakeGuild() -> bool:
	var pkt := RecvPacket("TPacketGCBlank")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "AskGuildName")
	return true


# PythonNetworkStreamPhaseGame.cpp:2513 CPythonNetworkStream::ToggleGameDebugInfo
func ToggleGameDebugInfo() -> void:
	_CallPhaseWnd(PHASE_WINDOW_GAME, "ToggleDebugInfo")


# PythonNetworkStreamPhaseGame.cpp:2518 CPythonNetworkStream::SendExchangeStartPacket
func SendExchangeStartPacket(vid: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGExchange", {
		"header": Packet.HEADER_CG_EXCHANGE,
		"subheader": _EXCHANGE_SUBHEADER_CG_START,
		"arg1": vid,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2540 CPythonNetworkStream::SendExchangeElkAddPacket
func SendExchangeElkAddPacket(elk: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGExchange", {
		"header": Packet.HEADER_CG_EXCHANGE,
		"subheader": _EXCHANGE_SUBHEADER_CG_ELK_ADD,
		"arg1": elk,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2563 CPythonNetworkStream::SendExchangeItemAddPacket
func SendExchangeItemAddPacket(ItemPos: Dictionary, byDisplayPos: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGExchange", {
		"header": Packet.HEADER_CG_EXCHANGE,
		"subheader": _EXCHANGE_SUBHEADER_CG_ITEM_ADD,
		"Pos": ItemPos,
		"arg2": byDisplayPos & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2584 CPythonNetworkStream::SendExchangeItemDelPacket
# Never sends: the Reference asserts and returns before its send, and no Python UI
# calls it, so the Reference client never emits EXCHANGE/ITEM_DEL on the wire.
func SendExchangeItemDelPacket(_pos: int) -> bool:
	push_error("Can't be called function - CPythonNetworkStream::SendExchangeItemDelPacket")
	return true


# PythonNetworkStreamPhaseGame.cpp:2607 CPythonNetworkStream::SendExchangeAcceptPacket
func SendExchangeAcceptPacket() -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGExchange", {
		"header": Packet.HEADER_CG_EXCHANGE,
		"subheader": _EXCHANGE_SUBHEADER_CG_ACCEPT,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2626 CPythonNetworkStream::SendExchangeExitPacket
func SendExchangeExitPacket() -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGExchange", {
		"header": Packet.HEADER_CG_EXCHANGE,
		"subheader": _EXCHANGE_SUBHEADER_CG_CANCEL,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2645 CPythonNetworkStream::SendPointResetPacket
func SendPointResetPacket() -> bool:
	_CallPhaseWnd(PHASE_WINDOW_GAME, "StartPointReset")
	return true


# PythonNetworkStreamPhaseGame.cpp:2651 CPythonNetworkStream::__IsPlayerAttacking
func __IsPlayerAttacking() -> bool:
	var pkInstMain: Variant = _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null)
	if pkInstMain == null:
		return false
	return bool(_CallMember(pkInstMain, "CInstanceBase", "IsAttacking", [], false))


# PythonNetworkStreamPhaseGame.cpp:2664 CPythonNetworkStream::RecvScriptPacket
func RecvScriptPacket() -> bool:
	var pkt := RecvPacket("TPacketGCScript")
	if pkt.is_empty():
		return false
	var bodySize := int(pkt["size"]) - Packet.SizeOf("TPacketGCScript")
	if bodySize < 0:
		return false
	var raw := RecvBytes(bodySize) if bodySize > 0 else PackedByteArray()
	if raw.size() < bodySize:
		return false
	var text := Packet.CString(raw)
	var iIndex := int(_CallInstance("CPythonEventManager", "RegisterEventSetFromString", [text], -1))
	if iIndex != -1:
		_CallInstance("CPythonEventManager", "SetVisibleLineCount", [iIndex, 30])
		OnScriptEventStart(int(pkt["skin"]), iIndex)
	return true


# PythonNetworkStreamPhaseGame.cpp:2705 CPythonNetworkStream::SendScriptAnswerPacket
func SendScriptAnswerPacket(iAnswer: int) -> bool:
	if not SendPacket("TPacketCGScriptAnswer", {"header": Packet.HEADER_CG_SCRIPT_ANSWER, "answer": iAnswer & 0xFF}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2720 CPythonNetworkStream::SendScriptButtonPacket
func SendScriptButtonPacket(iIndex: int) -> bool:
	if not SendPacket("TPacketCGScriptButton", {"header": Packet.HEADER_CG_SCRIPT_BUTTON, "idx": iIndex}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2735 CPythonNetworkStream::SendAnswerMakeGuildPacket
func SendAnswerMakeGuildPacket(c_szName: String) -> bool:
	if not SendPacket("TPacketCGAnswerMakeGuild", {
		"header": Packet.HEADER_CG_ANSWER_MAKE_GUILD,
		"guild_name": __StrNCpy(c_szName, Packet.GUILD_NAME_MAX_LEN),
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2753 CPythonNetworkStream::SendQuestInputStringPacket
func SendQuestInputStringPacket(c_szString: String) -> bool:
	if not SendPacket("TPacketCGQuestInputString", {
		"bHeader": Packet.HEADER_CG_QUEST_INPUT_STRING,
		"szString": __StrNCpy(c_szString, 64),
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2768 CPythonNetworkStream::SendQuestConfirmPacket
func SendQuestConfirmPacket(byAnswer: int, dwPID: int) -> bool:
	if not SendPacket("TPacketCGQuestConfirm", {
		"header": Packet.HEADER_CG_QUEST_CONFIRM,
		"answer": byAnswer & 0xFF,
		"requestPID": dwPID,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:2785 CPythonNetworkStream::RecvSkillCoolTimeEnd
func RecvSkillCoolTimeEnd() -> bool:
	var pkt := RecvPacket("TPacketGCSkillCoolTimeEnd")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonPlayer", "EndSkillCoolTime", [int(pkt["bSkill"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:2799 CPythonNetworkStream::RecvSkillLevel
func RecvSkillLevel() -> bool:
	var pkt := RecvPacket("TPacketGCSkillLevel")
	if pkt.is_empty():
		return false
	var levels: Array = pkt["abSkillLevels"]
	for i in mini(levels.size(), Packet.SKILL_MAX_NUM):
		var outSlot := [0]
		if bool(_CallInstance("CPythonPlayer", "GetSkillSlotIndex", [i, outSlot], false)):
			_CallInstance("CPythonPlayer", "SetSkillLevel", [int(outSlot[0]), int(levels[i])])
	__RefreshSkillWindow()
	__RefreshStatus()
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RefreshSkillLevelNew")
	return true


# PythonNetworkStreamPhaseGame.cpp:2827 CPythonNetworkStream::RecvSkillLevelNew (ENABLE_7AND8TH_SKILLS)
func RecvSkillLevelNew() -> bool:
	var pkt := RecvPacket("TPacketGCSkillLevelNew")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonPlayer", "SetSkill", [7, 0])
	_CallInstance("CPythonPlayer", "SetSkill", [8, 0])
	var skills: Array = pkt["skills"]
	for i in mini(skills.size(), Packet.SKILL_MAX_NUM):
		var sk: Dictionary = skills[i]
		var bMaster := int(sk["bMasterType"])
		var bLevel := int(sk["bLevel"])
		if i >= 221 and i <= 228:
			if bLevel >= 1:
				_CallInstance("CPythonPlayer", "SetSkill", [7, i])
				_CallInstance("CPythonPlayer", "SetSkillLevel_", [i, bMaster, bLevel])
		elif i >= 236 and i <= 243:
			if bLevel >= 1:
				_CallInstance("CPythonPlayer", "SetSkill", [8, i])
				_CallInstance("CPythonPlayer", "SetSkillLevel_", [i, bMaster, bLevel])
		else:
			_CallInstance("CPythonPlayer", "SetSkillLevel_", [i, bMaster, bLevel])
	__RefreshSkillWindow()
	__RefreshStatus()
	return true


# PythonNetworkStreamPhaseGame.cpp:2881 CPythonNetworkStream::RecvDamageInfoPacket
func RecvDamageInfoPacket() -> bool:
	var pkt := RecvPacket("TPacketGCDamageInfo")
	if pkt.is_empty():
		return false
	var pInstTarget: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["dwVID"])], null)
	var bSelf: bool = (pInstTarget == _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null))
	var bTarget: bool = (pInstTarget == m_pInstTarget)
	if pInstTarget != null and int(pkt["damage"]) >= 0:
		_CallMember(pInstTarget, "CInstanceBase", "AddDamageEffect",
			[int(pkt["damage"]), int(pkt["flag"]), bSelf, bTarget])
	return true


# PythonNetworkStreamPhaseGame.cpp:2904 CPythonNetworkStream::RecvTargetPacket
func RecvTargetPacket() -> bool:
	var pkt := RecvPacket("TPacketGCTarget")
	if pkt.is_empty():
		return false
	if int(pkt["bAlliance"]) != 0:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "SetHPAllianceTargetBoard",
			[int(pkt["dwVID"]), int(pkt["iAllianceMinHP"]), int(pkt["iAllianceMaxHP"])])
		return true
	var pInstPlayer: Variant = _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null)
	var pInstTarget: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["dwVID"])], null)
	if pInstPlayer != null and pInstTarget != null:
		if not bool(_CallMember(pInstTarget, "CInstanceBase", "IsDead", [], false)):
			if bool(_CallMember(pInstTarget, "CInstanceBase", "IsBuilding", [], false)):
				_CallPhaseWnd(PHASE_WINDOW_GAME, "CloseTargetBoardIfDifferent", [int(pkt["dwVID"])])
			elif bool(_CallMember(pInstPlayer, "CInstanceBase", "CanViewTargetHP", [pInstTarget], false)):
				_CallPhaseWnd(PHASE_WINDOW_GAME, "SetHPTargetBoard",
					[int(pkt["dwVID"]), int(pkt["bHPPercent"]), int(pkt["iMinHP"]), int(pkt["iMaxHP"]), int(pkt["bElement"])])
			else:
				_CallPhaseWnd(PHASE_WINDOW_GAME, "CloseTargetBoard")
			m_pInstTarget = pInstTarget
	else:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "CloseTargetBoard")
	return true


# PythonNetworkStreamPhaseGame.cpp:2954 CPythonNetworkStream::RecvTargetInfoPacket
func RecvTargetInfoPacket() -> bool:
	var pkt := RecvPacket("TPacketGCTargetInfo")
	if pkt.is_empty():
		return false
	var pInstPlayer: Variant = _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null)
	var pInstTarget: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["dwVID"])], null)
	if pInstPlayer != null and pInstTarget != null:
		if not bool(_CallMember(pInstTarget, "CInstanceBase", "IsDead", [], false)):
			if bool(_CallMember(pInstTarget, "CInstanceBase", "IsEnemy", [], false)) \
					or bool(_CallMember(pInstTarget, "CInstanceBase", "IsStone", [], false)):
				_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_AddTargetMonsterDropInfo",
					[int(pkt["race"]), int(pkt["dwVnum"]), int(pkt["count"]), int(pkt["rarity"])])
				_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RefreshTargetMonsterDropInfo", [int(pkt["race"])])
			else:
				_CallPhaseWnd(PHASE_WINDOW_GAME, "CloseTargetBoard")
	else:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "CloseTargetBoard")
	return true


# PythonNetworkStreamPhaseGame.cpp:2995 CPythonNetworkStream::RecvMountPacket
func RecvMountPacket() -> bool:
	var pkt := RecvPacket("TPacketGCMount")
	return not pkt.is_empty()


# PythonNetworkStreamPhaseGame.cpp:3029 CPythonNetworkStream::RecvChangeSpeedPacket
func RecvChangeSpeedPacket() -> bool:
	var pkt := RecvPacket("TPacketGCChangeSpeed")
	return not pkt.is_empty()


var m_nAttackPacketsSent: int = 0

# PythonNetworkStreamPhaseGame.cpp:3052 CPythonNetworkStream::SendAttackPacket
func SendAttackPacket(uMotAttack: int, dwVIDVictim: int) -> bool:
	if not __CanActMainInstance():
		return true
	var buf := Packet.Encode("TPacketCGAttack", {
		"header": Packet.HEADER_CG_ATTACK,
		"bType": uMotAttack & 0xFF,
		"dwVictimVID": dwVIDVictim,
		"bCRCMagicCubeProcPiece": 0,
		"bCRCMagicCubeFilePiece": 0,
	})
	if not SendSpecial(buf.size(), buf):
		return false
	m_nAttackPacketsSent += 1
	return SendSequence()

# PythonNetworkStreamPhaseGame.cpp:3079 CPythonNetworkStream::SendSpecial
func SendSpecial(nLen: int, pvBuf: PackedByteArray) -> bool:
	if pvBuf.is_empty():
		return false
	var data := pvBuf.slice(0, nLen)
	if data[0] == Packet.HEADER_CG_ATTACK and data.size() >= 8:
		var piece := int(_CallFree("ProcessCRC", "GetProcessCRCMagicCubePiece", [], 0)) & 0xFF
		data[6] = piece
		data[7] = piece
	return Send(data)


# PythonNetworkStreamPhaseGame.cpp:3098 CPythonNetworkStream::RecvAddFlyTargetingPacket
func RecvAddFlyTargetingPacket() -> bool:
	var pkt := RecvPacket("TPacketGCFlyTargeting")
	if pkt.is_empty():
		return false
	var pos := [int(pkt["lX"]), int(pkt["lY"])]
	__GlobalPositionToLocalPosition(pos)
	var pShooter: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["dwShooterVID"])], null)
	if pShooter == null:
		return true
	var targetVID := int(pkt["dwTargetVID"])
	var pTarget: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [targetVID], null)
	var shooterGti: Variant = _CallMember(pShooter, "CInstanceBase", "GetGraphicThingInstancePtr", [], null)
	if targetVID != 0 and pTarget != null:
		var targetGti: Variant = _CallMember(pTarget, "CInstanceBase", "GetGraphicThingInstancePtr", [], null)
		_CallMember(shooterGti, "CActorInstance", "AddFlyTarget", [targetGti])
	else:
		var h := float(_CallInstance("CPythonBackground", "GetHeight", [float(pos[0]), float(pos[1])], 0.0)) + 60.0
		_CallMember(shooterGti, "CActorInstance", "AddFlyTarget", [Vector3(float(pos[0]), float(pos[1]), h)])
	return true


# PythonNetworkStreamPhaseGame.cpp:3136 CPythonNetworkStream::RecvFlyTargetingPacket
func RecvFlyTargetingPacket() -> bool:
	var pkt := RecvPacket("TPacketGCFlyTargeting")
	if pkt.is_empty():
		return false
	var pos := [int(pkt["lX"]), int(pkt["lY"])]
	__GlobalPositionToLocalPosition(pos)
	var pShooter: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["dwShooterVID"])], null)
	if pShooter == null:
		return true
	var targetVID := int(pkt["dwTargetVID"])
	var pTarget: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [targetVID], null)
	var shooterGti: Variant = _CallMember(pShooter, "CInstanceBase", "GetGraphicThingInstancePtr", [], null)
	if targetVID != 0 and pTarget != null:
		var targetGti: Variant = _CallMember(pTarget, "CInstanceBase", "GetGraphicThingInstancePtr", [], null)
		_CallMember(shooterGti, "CActorInstance", "SetFlyTarget", [targetGti])
	else:
		var h := float(_CallInstance("CPythonBackground", "GetHeight", [float(pos[0]), float(pos[1])], 0.0)) + 60.0
		_CallMember(shooterGti, "CActorInstance", "SetFlyTarget", [Vector3(float(pos[0]), float(pos[1]), h)])
	return true


# PythonNetworkStreamPhaseGame.cpp:3174 CPythonNetworkStream::SendShootPacket
func SendShootPacket(uSkill: int) -> bool:
	if not SendPacket("TPacketCGShoot", {"bHeader": Packet.HEADER_CG_SHOOT, "bType": uSkill & 0xFF}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3189 CPythonNetworkStream::SendAddFlyTargetingPacket
func SendAddFlyTargetingPacket(dwTargetVID: int, kPPosTarget: Vector2) -> bool:
	var pos := [int(kPPosTarget.x), int(kPPosTarget.y)]
	__LocalPositionToGlobalPosition(pos)
	if not SendPacket("TPacketCGFlyTargeting", {
		"bHeader": Packet.HEADER_CG_ADD_FLY_TARGETING,
		"dwTargetVID": dwTargetVID,
		"lX": int(pos[0]),
		"lY": int(pos[1]),
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3212 CPythonNetworkStream::SendFlyTargetingPacket
func SendFlyTargetingPacket(dwTargetVID: int, kPPosTarget: Vector2) -> bool:
	var pos := [int(kPPosTarget.x), int(kPPosTarget.y)]
	__LocalPositionToGlobalPosition(pos)
	if not SendPacket("TPacketCGFlyTargeting", {
		"bHeader": Packet.HEADER_CG_FLY_TARGETING,
		"dwTargetVID": dwTargetVID,
		"lX": int(pos[0]),
		"lY": int(pos[1]),
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3234 CPythonNetworkStream::RecvCreateFlyPacket
func RecvCreateFlyPacket() -> bool:
	var pkt := RecvPacket("TPacketGCCreateFly")
	if pkt.is_empty():
		return false
	var pkStart: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["dwStartVID"])], null)
	var pkEnd: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["dwEndVID"])], null)
	if pkStart == null or pkEnd == null:
		return true
	var startGti: Variant = _CallMember(pkStart, "CInstanceBase", "GetGraphicThingInstancePtr", [], null)
	var endGti: Variant = _CallMember(pkEnd, "CInstanceBase", "GetGraphicThingInstancePtr", [], null)
	_CallInstance("CFlyingManager", "CreateIndexedFly", [int(pkt["bType"]), startGti, endGti])
	return true


# PythonNetworkStreamPhaseGame.cpp:3253 CPythonNetworkStream::SendTargetPacket
func SendTargetPacket(dwVID: int) -> bool:
	if not SendPacket("TPacketCGTarget", {"header": Packet.HEADER_CG_TARGET, "dwVID": dwVID}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3268 CPythonNetworkStream::SendSyncPositionElementPacket
func SendSyncPositionElementPacket(dwVictimVID: int, dwVictimX: int, dwVictimY: int) -> bool:
	var pos := [dwVictimX, dwVictimY]
	__LocalPositionToGlobalPosition(pos)
	return SendPacket("TPacketCGSyncPositionElement", {
		"dwVID": dwVictimVID,
		"lX": int(pos[0]),
		"lY": int(pos[1]),
	})


# --- Group 3: Messenger, Party, Guild ---------------------------------------------------------

const _MESSENGER_SUBHEADER_GC_TEAM_LIST := 0 # Packet.h:692 (ENABLE_MESSENGER_TEAM)
const _MESSENGER_SUBHEADER_GC_TEAM_LOGIN := 1
const _MESSENGER_SUBHEADER_GC_TEAM_LOGOUT := 2
const _MESSENGER_SUBHEADER_GC_LIST := 3
const _MESSENGER_SUBHEADER_GC_LOGIN := 4
const _MESSENGER_SUBHEADER_GC_LOGOUT := 5
const _MESSENGER_SUBHEADER_GC_INVITE := 6
const _MESSENGER_SUBHEADER_GC_REMOVE_FRIEND := 7
const _MESSENGER_CONNECTED_STATE_ONLINE := 1 # Packet.h:736

const _GUILD_SUBHEADER_CG_ADD_MEMBER := 0
const _GUILD_SUBHEADER_CG_REMOVE_MEMBER := 1
const _GUILD_SUBHEADER_CG_CHANGE_GRADE_NAME := 2
const _GUILD_SUBHEADER_CG_CHANGE_GRADE_AUTHORITY := 3
const _GUILD_SUBHEADER_CG_OFFER := 4
const _GUILD_SUBHEADER_CG_POST_COMMENT := 5
const _GUILD_SUBHEADER_CG_DELETE_COMMENT := 6
const _GUILD_SUBHEADER_CG_REFRESH_COMMENT := 7
const _GUILD_SUBHEADER_CG_CHANGE_MEMBER_GRADE := 8
const _GUILD_SUBHEADER_CG_USE_SKILL := 9
const _GUILD_SUBHEADER_CG_CHANGE_MEMBER_GENERAL := 10
const _GUILD_SUBHEADER_CG_GUILD_INVITE_ANSWER := 11
const _GUILD_SUBHEADER_CG_CHARGE_GSP := 12
const _GUILD_SUBHEADER_CG_DEPOSIT_MONEY := 13
const _GUILD_SUBHEADER_CG_WITHDRAW_MONEY := 14

const _GUILD_SUBHEADER_GC_LOGIN := 0
const _GUILD_SUBHEADER_GC_LOGOUT := 1
const _GUILD_SUBHEADER_GC_LIST := 2
const _GUILD_SUBHEADER_GC_GRADE := 3
const _GUILD_SUBHEADER_GC_ADD := 4
const _GUILD_SUBHEADER_GC_REMOVE := 5
const _GUILD_SUBHEADER_GC_GRADE_NAME := 6
const _GUILD_SUBHEADER_GC_GRADE_AUTH := 7
const _GUILD_SUBHEADER_GC_INFO := 8
const _GUILD_SUBHEADER_GC_COMMENTS := 9
const _GUILD_SUBHEADER_GC_CHANGE_EXP := 10
const _GUILD_SUBHEADER_GC_CHANGE_MEMBER_GRADE := 11
const _GUILD_SUBHEADER_GC_SKILL_INFO := 12
const _GUILD_SUBHEADER_GC_CHANGE_MEMBER_GENERAL := 13
const _GUILD_SUBHEADER_GC_GUILD_INVITE := 14
const _GUILD_SUBHEADER_GC_WAR := 15
const _GUILD_SUBHEADER_GC_GUILD_NAME := 16
const _GUILD_SUBHEADER_GC_GUILD_WAR_LIST := 17
const _GUILD_SUBHEADER_GC_GUILD_WAR_END_LIST := 18
const _GUILD_SUBHEADER_GC_WAR_POINT := 19
const _GUILD_SUBHEADER_GC_MONEY_CHANGE := 20


# PythonNetworkStreamPhaseGame.cpp:3286 CPythonNetworkStream::RecvMessenger
# Defect: unsigned `p.size - sizeof(p)` / `while (iSize)` can loop forever on corrupt length; guarded here.
func RecvMessenger() -> bool:
	var p := RecvPacket("TPacketGCMessenger")
	if p.is_empty():
		return false
	var iSize := int(p["size"]) - Packet.SizeOf("TPacketGCMessenger")
	if iSize < 0:
		return false
	var body := RecvBytes(iSize) if iSize > 0 else PackedByteArray()
	if body.size() < iSize:
		return false
	var off := 0

	match int(p["subheader"]):
		_MESSENGER_SUBHEADER_GC_LIST:
			while off + 2 <= body.size():
				var connected := int(body[off])
				var nameLen := int(body[off + 1])
				off += 2
				if off + nameLen > body.size():
					break
				var charName := Packet.CString(body.slice(off, off + nameLen))
				off += nameLen
				if (connected & _MESSENGER_CONNECTED_STATE_ONLINE) != 0:
					_CallInstance("CPythonMessenger", "OnFriendLogin", [charName])
				else:
					_CallInstance("CPythonMessenger", "OnFriendLogout", [charName])
		_MESSENGER_SUBHEADER_GC_LOGIN:
			if body.size() >= 1:
				var nameLen := int(body[0])
				var charName := Packet.CString(body.slice(1, mini(1 + nameLen, body.size())))
				_CallInstance("CPythonMessenger", "OnFriendLogin", [charName])
				__RefreshTargetBoardByName(charName)
		_MESSENGER_SUBHEADER_GC_LOGOUT:
			if body.size() >= 1:
				var nameLen := int(body[0])
				var charName := Packet.CString(body.slice(1, mini(1 + nameLen, body.size())))
				_CallInstance("CPythonMessenger", "OnFriendLogout", [charName])
		_MESSENGER_SUBHEADER_GC_REMOVE_FRIEND:
			if body.size() >= 1:
				var nameLen := int(body[0])
				var charName := Packet.CString(body.slice(1, mini(1 + nameLen, body.size())))
				_CallInstance("CPythonMessenger", "RemoveFriend", [charName])
		_MESSENGER_SUBHEADER_GC_TEAM_LIST:
			while off + 2 <= body.size():
				var connected := int(body[off])
				var nameLen := int(body[off + 1])
				off += 2
				if off + nameLen > body.size():
					break
				var charName := Packet.CString(body.slice(off, off + nameLen))
				off += nameLen
				if (connected & _MESSENGER_CONNECTED_STATE_ONLINE) != 0:
					_CallInstance("CPythonMessenger", "OnTeamLogin", [charName])
				else:
					_CallInstance("CPythonMessenger", "OnTeamLogout", [charName])
		_MESSENGER_SUBHEADER_GC_TEAM_LOGIN:
			if body.size() >= 1:
				var nameLen := int(body[0])
				var charName := Packet.CString(body.slice(1, mini(1 + nameLen, body.size())))
				_CallInstance("CPythonMessenger", "OnTeamLogin", [charName])
				__RefreshTargetBoardByName(charName)
		_MESSENGER_SUBHEADER_GC_TEAM_LOGOUT:
			if body.size() >= 1:
				var nameLen := int(body[0])
				var charName := Packet.CString(body.slice(1, mini(1 + nameLen, body.size())))
				_CallInstance("CPythonMessenger", "OnTeamLogout", [charName])
	return true


# PythonNetworkStreamPhaseGame.cpp:3420 CPythonNetworkStream::SendPartyInvitePacket
func SendPartyInvitePacket(dwVID: int) -> bool:
	if not SendPacket("TPacketCGPartyInvite", {"header": Packet.HEADER_CG_PARTY_INVITE, "vid": dwVID}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3436 CPythonNetworkStream::SendPartyInviteAnswerPacket
func SendPartyInviteAnswerPacket(dwLeaderVID: int, byAnswer: int) -> bool:
	if not SendPacket("TPacketCGPartyInviteAnswer", {
		"header": Packet.HEADER_CG_PARTY_INVITE_ANSWER,
		"leader_pid": dwLeaderVID,
		"accept": byAnswer & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3453 CPythonNetworkStream::SendPartyRemovePacket
func SendPartyRemovePacket(dwPID: int) -> bool:
	if not SendPacket("TPacketCGPartyRemove", {"header": Packet.HEADER_CG_PARTY_REMOVE, "pid": dwPID}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3469 CPythonNetworkStream::SendPartySetStatePacket
func SendPartySetStatePacket(dwVID: int, byState: int, byFlag: int) -> bool:
	if not SendPacket("TPacketCGPartySetState", {
		"byHeader": Packet.HEADER_CG_PARTY_SET_STATE,
		"dwVID": dwVID,
		"byState": byState & 0xFF,
		"byFlag": byFlag & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3487 CPythonNetworkStream::SendPartyUseSkillPacket
func SendPartyUseSkillPacket(bySkillIndex: int, dwVID: int) -> bool:
	if not SendPacket("TPacketCGPartyUseSkill", {
		"byHeader": Packet.HEADER_CG_PARTY_USE_SKILL,
		"bySkillIndex": bySkillIndex & 0xFF,
		"dwTargetVID": dwVID,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3504 CPythonNetworkStream::SendPartyParameterPacket
func SendPartyParameterPacket(byDistributeMode: int) -> bool:
	if not SendPacket("TPacketCGPartyParameter", {
		"bHeader": Packet.HEADER_CG_PARTY_PARAMETER,
		"bDistributeMode": byDistributeMode & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3520 CPythonNetworkStream::RecvPartyInvite
func RecvPartyInvite() -> bool:
	var pkt := RecvPacket("TPacketGCPartyInvite")
	if pkt.is_empty():
		return false
	var pInstance: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["leader_pid"])], null)
	if pInstance == null:
		return true
	var leaderName := String(_CallMember(pInstance, "CInstanceBase", "GetNameString", [], ""))
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RecvPartyInviteQuestion", [int(pkt["leader_pid"]), leaderName])
	return true


# PythonNetworkStreamPhaseGame.cpp:3539 CPythonNetworkStream::RecvPartyAdd
func RecvPartyAdd() -> bool:
	var pkt := RecvPacket("TPacketGCPartyAdd")
	if pkt.is_empty():
		return false
	var pid := int(pkt["pid"])
	var name := Packet.CString(pkt["name"])
	_CallInstance("CPythonPlayer", "AppendPartyMember", [pid, name])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "AddPartyMember", [pid, name])
	return true


# PythonNetworkStreamPhaseGame.cpp:3552 CPythonNetworkStream::RecvPartyUpdate
func RecvPartyUpdate() -> bool:
	var pkt := RecvPacket("TPacketGCPartyUpdate")
	if pkt.is_empty():
		return false
	var pid := int(pkt["pid"])
	var outInfo: Array = [null]
	if not bool(_CallInstance("CPythonPlayer", "GetPartyMemberPtr", [pid, outInfo], false)):
		return true
	var oldState := int(outInfo[0].get("byState", -1)) if outInfo[0] is Dictionary else -1
	_CallInstance("CPythonPlayer", "UpdatePartyMemberInfo", [pid, int(pkt["state"]), int(pkt["percent_hp"])])
	var affects: Array = pkt["affects"]
	for i in affects.size():
		_CallInstance("CPythonPlayer", "UpdatePartyMemberAffect", [pid, i, int(affects[i])])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "UpdatePartyMemberInfo", [pid])
	var outVID := [0]
	if bool(_CallInstance("CPythonPlayer", "PartyMemberPIDToVID", [pid, outVID], false)) and oldState != int(pkt["state"]):
		__RefreshTargetBoardByVID(int(outVID[0]))
	return true


# PythonNetworkStreamPhaseGame.cpp:3585 CPythonNetworkStream::RecvPartyRemove
func RecvPartyRemove() -> bool:
	var pkt := RecvPacket("TPacketGCPartyRemove")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RemovePartyMember", [int(pkt["pid"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:3597 CPythonNetworkStream::RecvPartyLink
func RecvPartyLink() -> bool:
	var pkt := RecvPacket("TPacketGCPartyLink")
	if pkt.is_empty():
		return false
	var pid := int(pkt["pid"])
	var vid := int(pkt["vid"])
	_CallInstance("CPythonPlayer", "LinkPartyMember", [pid, vid])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "LinkPartyMember", [pid, vid])
	return true


# PythonNetworkStreamPhaseGame.cpp:3610 CPythonNetworkStream::RecvPartyUnlink
func RecvPartyUnlink() -> bool:
	var pkt := RecvPacket("TPacketGCPartyUnlink")
	if pkt.is_empty():
		return false
	var pid := int(pkt["pid"])
	var vid := int(pkt["vid"])
	_CallInstance("CPythonPlayer", "UnlinkPartyMember", [pid])
	if bool(_CallInstance("CPythonPlayer", "IsMainCharacterIndex", [vid], false)):
		_CallPhaseWnd(PHASE_WINDOW_GAME, "UnlinkAllPartyMember")
	else:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "UnlinkPartyMember", [pid])
	return true


# PythonNetworkStreamPhaseGame.cpp:3632 CPythonNetworkStream::RecvPartyParameter
func RecvPartyParameter() -> bool:
	var pkt := RecvPacket("TPacketGCPartyParameter")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "ChangePartyParameter", [int(pkt["bDistributeMode"])])
	return true


# --- Guild Send & Recv ------------------------------------------------------------------------

func _SendGuildSubU32(sub: int, val: int) -> bool:
	if not SendPacket("TPacketCGGuild", {"byHeader": Packet.HEADER_CG_GUILD, "bySubHeader": sub}):
		return false
	var payload := PackedByteArray()
	payload.resize(4)
	payload.encode_u32(0, val & 0xFFFFFFFF)
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3651 CPythonNetworkStream::SendGuildAddMemberPacket
func SendGuildAddMemberPacket(dwVID: int) -> bool:
	return _SendGuildSubU32(_GUILD_SUBHEADER_CG_ADD_MEMBER, dwVID)


# PythonNetworkStreamPhaseGame.cpp:3665 CPythonNetworkStream::SendGuildRemoveMemberPacket
func SendGuildRemoveMemberPacket(dwPID: int) -> bool:
	return _SendGuildSubU32(_GUILD_SUBHEADER_CG_REMOVE_MEMBER, dwPID)


# PythonNetworkStreamPhaseGame.cpp:3679 CPythonNetworkStream::SendGuildChangeGradeNamePacket
func SendGuildChangeGradeNamePacket(byGradeNumber: int, c_szName: String) -> bool:
	if not SendPacket("TPacketCGGuild", {"byHeader": Packet.HEADER_CG_GUILD, "bySubHeader": _GUILD_SUBHEADER_CG_CHANGE_GRADE_NAME}):
		return false
	var payload := PackedByteArray()
	payload.resize(1 + 9) # BYTE + char[GUILD_GRADE_NAME_MAX_LEN + 1]
	payload[0] = byGradeNumber & 0xFF
	var src := __StrNCpy(c_szName, 8)
	for i in mini(src.size(), 8):
		payload[1 + i] = src[i]
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3700 CPythonNetworkStream::SendGuildChangeGradeAuthorityPacket
func SendGuildChangeGradeAuthorityPacket(byGradeNumber: int, byAuthority: int) -> bool:
	if not SendPacket("TPacketCGGuild", {"byHeader": Packet.HEADER_CG_GUILD, "bySubHeader": _GUILD_SUBHEADER_CG_CHANGE_GRADE_AUTHORITY}):
		return false
	if not Send(PackedByteArray([byGradeNumber & 0xFF, byAuthority & 0xFF])):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3716 CPythonNetworkStream::SendGuildOfferPacket
func SendGuildOfferPacket(dwExperience: int) -> bool:
	return _SendGuildSubU32(_GUILD_SUBHEADER_CG_OFFER, dwExperience)


# PythonNetworkStreamPhaseGame.cpp:3730 CPythonNetworkStream::SendGuildPostCommentPacket
func SendGuildPostCommentPacket(c_szMessage: String) -> bool:
	if not SendPacket("TPacketCGGuild", {"byHeader": Packet.HEADER_CG_GUILD, "bySubHeader": _GUILD_SUBHEADER_CG_POST_COMMENT}):
		return false
	var raw := Packet.CBytes(c_szMessage)
	if raw.size() > 50:
		raw = raw.slice(0, 50)
	var payload := PackedByteArray([raw.size() + 1])
	payload.append_array(raw)
	payload.append(0)
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3748 CPythonNetworkStream::SendGuildDeleteCommentPacket
func SendGuildDeleteCommentPacket(dwIndex: int) -> bool:
	return _SendGuildSubU32(_GUILD_SUBHEADER_CG_DELETE_COMMENT, dwIndex)


# PythonNetworkStreamPhaseGame.cpp:3763 CPythonNetworkStream::SendGuildRefreshCommentsPacket
func SendGuildRefreshCommentsPacket(dwHighestIndex: int) -> bool:
	return _SendGuildSubU32(_GUILD_SUBHEADER_CG_REFRESH_COMMENT, dwHighestIndex)


# PythonNetworkStreamPhaseGame.cpp:3781 CPythonNetworkStream::SendGuildChangeMemberGradePacket
func SendGuildChangeMemberGradePacket(dwPID: int, byGrade: int) -> bool:
	if not SendPacket("TPacketCGGuild", {"byHeader": Packet.HEADER_CG_GUILD, "bySubHeader": _GUILD_SUBHEADER_CG_CHANGE_MEMBER_GRADE}):
		return false
	var payload := PackedByteArray()
	payload.resize(5)
	payload.encode_u32(0, dwPID & 0xFFFFFFFF)
	payload[4] = byGrade & 0xFF
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3798 CPythonNetworkStream::SendGuildUseSkillPacket
func SendGuildUseSkillPacket(dwSkillID: int, dwTargetVID: int) -> bool:
	if not SendPacket("TPacketCGGuild", {"byHeader": Packet.HEADER_CG_GUILD, "bySubHeader": _GUILD_SUBHEADER_CG_USE_SKILL}):
		return false
	var payload := PackedByteArray()
	payload.resize(8)
	payload.encode_u32(0, dwSkillID & 0xFFFFFFFF)
	payload.encode_u32(4, dwTargetVID & 0xFFFFFFFF)
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3815 CPythonNetworkStream::SendGuildChangeMemberGeneralPacket
func SendGuildChangeMemberGeneralPacket(dwPID: int, byFlag: int) -> bool:
	if not SendPacket("TPacketCGGuild", {"byHeader": Packet.HEADER_CG_GUILD, "bySubHeader": _GUILD_SUBHEADER_CG_CHANGE_MEMBER_GENERAL}):
		return false
	var payload := PackedByteArray()
	payload.resize(5)
	payload.encode_u32(0, dwPID & 0xFFFFFFFF)
	payload[4] = byFlag & 0xFF
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3832 CPythonNetworkStream::SendGuildInviteAnswerPacket
func SendGuildInviteAnswerPacket(dwGuildID: int, byAnswer: int) -> bool:
	if not SendPacket("TPacketCGGuild", {"byHeader": Packet.HEADER_CG_GUILD, "bySubHeader": _GUILD_SUBHEADER_CG_GUILD_INVITE_ANSWER}):
		return false
	var payload := PackedByteArray()
	payload.resize(5)
	payload.encode_u32(0, dwGuildID & 0xFFFFFFFF)
	payload[4] = byAnswer & 0xFF
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:3849 CPythonNetworkStream::SendGuildChargeGSPPacket
func SendGuildChargeGSPPacket(dwMoney: int) -> bool:
	return _SendGuildSubU32(_GUILD_SUBHEADER_CG_CHARGE_GSP, dwMoney)


# PythonNetworkStreamPhaseGame.cpp:3864 CPythonNetworkStream::SendGuildDepositMoneyPacket
func SendGuildDepositMoneyPacket(dwMoney: int) -> bool:
	return _SendGuildSubU32(_GUILD_SUBHEADER_CG_DEPOSIT_MONEY, dwMoney)


# PythonNetworkStreamPhaseGame.cpp:3878 CPythonNetworkStream::SendGuildWithdrawMoneyPacket
func SendGuildWithdrawMoneyPacket(dwMoney: int) -> bool:
	return _SendGuildSubU32(_GUILD_SUBHEADER_CG_WITHDRAW_MONEY, dwMoney)


# PythonNetworkStreamPhaseGame.cpp:3892 CPythonNetworkStream::RecvGuild
# Defect: unsigned `GuildPacket.size - sizeof(GuildPacket)` can underflow; guarded here.
func RecvGuild() -> bool:
	var pkt := RecvPacket("TPacketGCGuild")
	if pkt.is_empty():
		return false
	var subheader := int(pkt["subheader"])
	# Legacy G/guild.cpp:1429 sets pack.size = 4 + 6 + 12 = 22 for SKILL_INFO while writing
	# only 4 + 1 + 12 + 2 + 2 = 21 bytes; Reference PythonNetworkStreamPhaseGame.cpp:4166
	# reads the exact 17 body bytes without consuming a byte of the next packet.
	var iSize := 17 if subheader == _GUILD_SUBHEADER_GC_SKILL_INFO else (int(pkt["size"]) - Packet.SizeOf("TPacketGCGuild"))
	if iSize < 0:
		return false
	var body := RecvBytes(iSize) if iSize > 0 else PackedByteArray()
	if body.size() < iSize:
		return false

	match subheader:
		_GUILD_SUBHEADER_GC_LOGIN:
			var off := 0
			while off + 4 <= body.size():
				var dwPID := body.decode_u32(off)
				off += 4
				_CallInstance("CPythonGuild", "ChangeGuildMemberOnline", [dwPID, 1])
			__RefreshGuildWindowMemberPage()
		_GUILD_SUBHEADER_GC_LOGOUT:
			var off := 0
			while off + 4 <= body.size():
				var dwPID := body.decode_u32(off)
				off += 4
				_CallInstance("CPythonGuild", "ChangeGuildMemberOnline", [dwPID, 0])
			__RefreshGuildWindowMemberPage()
		_GUILD_SUBHEADER_GC_REMOVE:
			if body.size() >= 4:
				var dwPID := body.decode_u32(0)
				_CallInstance("CPythonGuild", "RemoveMember", [dwPID])
				__RefreshGuildWindowMemberPage()
		_GUILD_SUBHEADER_GC_LIST:
			var subSize := Packet.SizeOf("TPacketGCGuildSubMember")
			var off := 0
			while off + subSize <= body.size():
				var m := Packet.Decode("TPacketGCGuildSubMember", body.slice(off, off + subSize))
				off += subSize
				var name := ""
				if int(m["byNameFlag"]) != 0 and off + Packet.CHARACTER_NAME_MAX_LEN <= body.size():
					name = Packet.CString(body.slice(off, off + Packet.CHARACTER_NAME_MAX_LEN))
					off += Packet.CHARACTER_NAME_MAX_LEN
				var member_dict := {
					"dwPID": int(m["pid"]),
					"strName": name,
					"byGrade": int(m["byGrade"]),
					"byJob": int(m["byJob"]),
					"byLevel": int(m["byLevel"]),
					"byGeneralFlag": int(m["byIsGeneral"]),
					"dwOffer": int(m["dwOffer"]),
				}
				_CallInstance("CPythonGuild", "RegisterMember", [member_dict])
			__RefreshGuildWindowMemberPage()
		_GUILD_SUBHEADER_GC_GRADE:
			if body.size() >= 1:
				var count := int(body[0])
				var gSize := Packet.SizeOf("TPacketGCGuildSubGrade")
				var off := 1
				for _i in count:
					if off + 1 + gSize > body.size():
						break
					var idx := int(body[off])
					off += 1
					var g := Packet.Decode("TPacketGCGuildSubGrade", body.slice(off, off + gSize))
					off += gSize
					_CallInstance("CPythonGuild", "SetGradeData", [idx, int(g["auth_flag"]), Packet.CString(g["grade_name"])])
				__RefreshGuildWindowGradePage()
				__RefreshGuildWindowMemberPageGradeComboBox()
		_GUILD_SUBHEADER_GC_GRADE_NAME:
			if body.size() >= 10:
				var idx := int(body[0])
				var gName := Packet.CString(body.slice(1, 10))
				_CallInstance("CPythonGuild", "SetGradeName", [idx, gName])
				__RefreshGuildWindowGradePage()
				__RefreshGuildWindowMemberPageGradeComboBox()
		_GUILD_SUBHEADER_GC_GRADE_AUTH:
			if body.size() >= 2:
				_CallInstance("CPythonGuild", "SetGradeAuthority", [int(body[0]), int(body[1])])
				__RefreshGuildWindowGradePage()
		_GUILD_SUBHEADER_GC_INFO:
			var info := Packet.Decode("TPacketGCGuildInfo", body)
			if not info.is_empty():
				_CallInstance("CPythonGuild", "SetGuildInfo", [info])
				var gid := int(info["guild_id"])
				var gname := Packet.CString(info["name"])
				__SetGuildID(gid)
				_CallInstance("CPythonPlayer", "SetGuildID", [gid])
				_CallInstance("CPythonPlayer", "SetGuildName", [gname])
				__RefreshGuildWindowInfoPage()
		_GUILD_SUBHEADER_GC_COMMENTS:
			if body.size() >= 1:
				var count := int(body[0])
				_CallInstance("CPythonGuild", "ClearComment")
				var off := 1
				for _i in count:
					# The row is 80 bytes: the id, `char[CHARACTER_NAME_MAX_LEN+1]` (25) and
					# `char[GULID_COMMENT_MAX_LEN+1]` (51) (`PhaseGame.cpp:4125-4130`, `Packet.h:271`).
					if off + 4 + Packet.CHARACTER_NAME_MAX_LEN + 1 + 51 > body.size():
						break
					var dwID := body.decode_u32(off)
					off += 4
					var cName := Packet.CString(body.slice(off, off + Packet.CHARACTER_NAME_MAX_LEN + 1))
					off += Packet.CHARACTER_NAME_MAX_LEN + 1
					var cMsg := Packet.CString(body.slice(off, off + 51))
					off += 51
					_CallInstance("CPythonGuild", "RegisterComment", [dwID, cName, cMsg])
				__RefreshGuildWindowBoardPage()
		_GUILD_SUBHEADER_GC_CHANGE_EXP:
			if body.size() >= 5:
				_CallInstance("CPythonGuild", "SetGuildEXP", [int(body[0]), body.decode_u32(1)])
				__RefreshGuildWindowInfoPage()
		_GUILD_SUBHEADER_GC_CHANGE_MEMBER_GRADE:
			if body.size() >= 5:
				_CallInstance("CPythonGuild", "ChangeGuildMemberGrade", [body.decode_u32(0), int(body[4])])
				__RefreshGuildWindowMemberPage()
		_GUILD_SUBHEADER_GC_SKILL_INFO:
			if body.size() >= 17:
				_CallInstance("CPythonGuild", "SetSkillInfo", [body])
				__RefreshGuildWindowSkillPage()
		_GUILD_SUBHEADER_GC_CHANGE_MEMBER_GENERAL:
			if body.size() >= 5:
				_CallInstance("CPythonGuild", "ChangeGuildMemberGeneralFlag", [body.decode_u32(0), int(body[4])])
				__RefreshGuildWindowMemberPage()
		_GUILD_SUBHEADER_GC_GUILD_INVITE:
			if body.size() >= 4 + Packet.GUILD_NAME_MAX_LEN + 1:
				var dwGuildID := body.decode_u32(0)
				var gName := Packet.CString(body.slice(4, 4 + Packet.GUILD_NAME_MAX_LEN + 1))
				_CallPhaseWnd(PHASE_WINDOW_GAME, "RecvGuildInviteQuestion", [dwGuildID, gName])
		_GUILD_SUBHEADER_GC_WAR:
			var war := Packet.Decode("TPacketGCGuildWar", body)
			if not war.is_empty():
				_CallInstance("CPythonGuild", "OnGuildWar", [war])
				_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_GuildWar_OnRecvDeclare", [int(war["dwGuildSelf"]), int(war["dwGuildOpp"])])
		_GUILD_SUBHEADER_GC_GUILD_NAME:
			var off := 0
			var entrySize := 4 + Packet.GUILD_NAME_MAX_LEN
			while off + entrySize <= body.size():
				var dwID := body.decode_u32(off)
				var gName := Packet.CString(body.slice(off + 4, off + entrySize))
				off += entrySize
				_CallInstance("CPythonGuild", "RegisterGuildName", [dwID, gName])
		_GUILD_SUBHEADER_GC_GUILD_WAR_LIST:
			var off := 0
			while off + 8 <= body.size():
				_CallInstance("CPythonGuild", "EnableGuildWar", [body.decode_u32(off), body.decode_u32(off + 4)])
				off += 8
		_GUILD_SUBHEADER_GC_GUILD_WAR_END_LIST:
			var off := 0
			while off + 8 <= body.size():
				_CallInstance("CPythonGuild", "DisableGuildWar", [body.decode_u32(off), body.decode_u32(off + 4)])
				off += 8
		_GUILD_SUBHEADER_GC_WAR_POINT:
			var wp := Packet.Decode("TPacketGuildWarPoint", body)
			if not wp.is_empty():
				_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_GuildWar_OnRecvPoint",
					[int(wp["dwGainGuildID"]), int(wp["dwOpponentGuildID"]), int(wp["lPoint"])])
		_GUILD_SUBHEADER_GC_MONEY_CHANGE:
			if body.size() >= 4:
				_CallInstance("CPythonGuild", "SetGuildMoney", [body.decode_u32(0)])
				__RefreshGuildWindowInfoPage()
	return true


# --- Group 4: Fishing, Dungeon, ShopSign, Time, WalkMode, Refine, NPCList, Affect, ViewEquip --

const _FISHING_SUBHEADER_GC_START := 0
const _FISHING_SUBHEADER_GC_STOP := 1
const _FISHING_SUBHEADER_GC_REACT := 2
const _FISHING_SUBHEADER_GC_SUCCESS := 3
const _FISHING_SUBHEADER_GC_FAIL := 4
const _FISHING_SUBHEADER_GC_FISH := 5

const _DUNGEON_SUBHEADER_GC_TIME_ATTACK_START := 0
const _DUNGEON_SUBHEADER_GC_DESTINATION_POSITION := 1


# PythonNetworkStreamPhaseGame.cpp:4366 CPythonNetworkStream::SendFishingPacket
func SendFishingPacket(iRotation: int) -> bool:
	var byDir := int(iRotation / 5) & 0xFF
	if not Send(PackedByteArray([Packet.HEADER_CG_FISHING, byDir])):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:4378 CPythonNetworkStream::SendGiveItemPacket
func SendGiveItemPacket(dwTargetVID: int, ItemPos: Dictionary, iItemCount: int) -> bool:
	if not SendPacket("TPacketCGGiveItem", {
		"byHeader": Packet.HEADER_CG_GIVE_ITEM,
		"dwTargetVID": dwTargetVID,
		"ItemPos": ItemPos,
		"byItemCount": iItemCount & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:4392 CPythonNetworkStream::RecvFishing
func RecvFishing() -> bool:
	var pkt := RecvPacket("TPacketGCFishing")
	if pkt.is_empty():
		return false
	var info := int(pkt["info"])
	var pInst: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [info], null)
	match int(pkt["subheader"]):
		_FISHING_SUBHEADER_GC_START:
			if pInst != null:
				_CallMember(pInst, "CInstanceBase", "StartFishing", [float(int(pkt["dir"])) * 5.0])
		_FISHING_SUBHEADER_GC_STOP:
			if pInst != null:
				_CallMember(pInst, "CInstanceBase", "StopFishing")
		_FISHING_SUBHEADER_GC_REACT:
			if pInst != null:
				_CallMember(pInst, "CInstanceBase", "ReactFishing")
		_FISHING_SUBHEADER_GC_SUCCESS:
			if pInst != null:
				_CallMember(pInst, "CInstanceBase", "CatchSuccess")
		_FISHING_SUBHEADER_GC_FAIL:
			if pInst != null:
				_CallMember(pInst, "CInstanceBase", "CatchFail")
				if pInst == _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null):
					_CallPhaseWnd(PHASE_WINDOW_GAME, "OnFishingFailure")
		_FISHING_SUBHEADER_GC_FISH:
			var pMain: Variant = _CallInstance("CPythonCharacterManager", "GetMainInstancePtr", [], null)
			if pMain != null:
				var pItem: Variant = _CallInstance("CItemManager", "GetItemDataPointer", [info], null)
				if pItem != null and pItem is Object:
					var itemName := String(_CallMember(pItem, "CItemData", "GetName", [], ""))
					_CallPhaseWnd(PHASE_WINDOW_GAME, "OnFishingNotify", [int(pkt["dir"]) != 0, itemName])
	return true


# PythonNetworkStreamPhaseGame.cpp:4469 CPythonNetworkStream::RecvDungeon
func RecvDungeon() -> bool:
	var pkt := RecvPacket("TPacketGCDungeon")
	if pkt.is_empty():
		return false
	var rem := int(pkt["size"]) - Packet.SizeOf("TPacketGCDungeon")
	if rem < 0:
		return false
	match int(pkt["subheader"]):
		_DUNGEON_SUBHEADER_GC_DESTINATION_POSITION:
			if rem == 8:
				var dest := RecvBytes(8)
				if dest.size() < 8:
					return false
				_CallInstance("CPythonMiniMap", "SetDungeonDestinationPosition", [dest.decode_s32(0), dest.decode_s32(4)])
			elif rem > 0:
				Recv(rem)
		_:
			if rem > 0:
				Recv(rem)
	return true


# PythonNetworkStreamPhaseGame.cpp:4501 CPythonNetworkStream::SendBuildPrivateShopPacket (legacy)
func SendBuildPrivateShopPacketLegacy(c_szName: String, c_rSellingItemStock: Array) -> bool:
	var pkt := {
		"bHeader": Packet.HEADER_CG_MYSHOP,
		"szSign": __StrNCpy(c_szName, 32),
		"bCount": c_rSellingItemStock.size() & 0xFF,
	}
	if not SendPacket("TPacketCGMyShop", pkt):
		return false
	for item: Dictionary in c_rSellingItemStock:
		if not SendPacket("TShopItemTable", item):
			return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:4520 CPythonNetworkStream::RecvShopSignPacket
func RecvShopSignPacket() -> bool:
	var pkt := RecvPacket("TPacketGCShopSign")
	if pkt.is_empty():
		return false
	var sign := Packet.CString(pkt["szSign"])
	if sign.is_empty():
		_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_PrivateShop_Disappear", [int(pkt["dwVID"])])
	else:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_PrivateShop_Appear", [int(pkt["dwVID"]), sign])
	return true


# PythonNetworkStreamPhaseGame.cpp:4553 CPythonNetworkStream::RecvTimePacket
func RecvTimePacket() -> bool:
	var pkt := RecvPacket("TPacketGCTime")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonApplication", "SetServerTime", [int(pkt["time"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:4565 CPythonNetworkStream::RecvWalkModePacket
func RecvWalkModePacket() -> bool:
	var pkt := RecvPacket("TPacketGCWalkMode")
	if pkt.is_empty():
		return false
	var pInst: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["vid"])], null)
	if pInst != null:
		if int(pkt["mode"]) == 0: # WALKMODE_RUN = 0, WALKMODE_WALK = 1 (PythonNetworkStreamPhaseGame.cpp:4574)
			_CallMember(pInst, "CInstanceBase", "SetRunMode")
		else:
			_CallMember(pInst, "CInstanceBase", "SetWalkMode")
	return true


# PythonNetworkStreamPhaseGame.cpp:4587 CPythonNetworkStream::RecvChangeSkillGroupPacket
func RecvChangeSkillGroupPacket() -> bool:
	var pkt := RecvPacket("TPacketGCChangeSkillGroup")
	if pkt.is_empty():
		return false
	m_dwMainActorSkillGroup = int(pkt["skill_group"])
	_CallInstance("CPythonPlayer", "NEW_ClearSkillData")
	__RefreshCharacterWindow()
	return true


# PythonNetworkStreamPhaseGame.cpp:4600 CPythonNetworkStream::__TEST_SetSkillGroupFake
func __TEST_SetSkillGroupFake(iIndex: int) -> void:
	m_dwMainActorSkillGroup = iIndex
	_CallInstance("CPythonPlayer", "NEW_ClearSkillData")
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshCharacter")

# PythonNetworkStreamPhaseGame.cpp:4609 CPythonNetworkStream::SendRefinePacket
func SendRefinePacket(byPos: int, byType: int) -> bool:
	if not SendPacket("TPacketCGRefine", {
		"header": Packet.HEADER_CG_REFINE,
		"pos": byPos & 0xFFFF,
		"type": byType & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:4625 CPythonNetworkStream::SendSelectItemPacket
func SendSelectItemPacket(dwItemPos: int) -> bool:
	if not SendPacket("TPacketCGScriptSelectItem", {
		"header": Packet.HEADER_CG_SCRIPT_SELECT_ITEM,
		"selection": dwItemPos,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:4636 CPythonNetworkStream::RecvRefineInformationPacket
func RecvRefineInformationPacket() -> bool:
	var pkt := RecvPacket("TPacketGCRefineInformation")
	if pkt.is_empty():
		return false
	var tbl: Dictionary = pkt["refine_table"]
	_CallPhaseWnd(PHASE_WINDOW_GAME, "OpenRefineDialog", [int(pkt["pos"]), int(tbl["result_vnum"]), int(tbl["cost"]), int(tbl["prob"]), 0])
	var mats: Array = tbl["materials"]
	for i in mini(int(tbl["material_count"]), mats.size()):
		var m: Dictionary = mats[i]
		_CallPhaseWnd(PHASE_WINDOW_GAME, "AppendMaterialToRefineDialog", [int(m["vnum"]), int(m["count"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:4667 CPythonNetworkStream::RecvRefineInformationPacketNew
func RecvRefineInformationPacketNew() -> bool:
	var pkt := RecvPacket("TPacketGCRefineInformationNew")
	if pkt.is_empty():
		return false
	var tbl: Dictionary = pkt["refine_table"]
	_CallPhaseWnd(PHASE_WINDOW_GAME, "OpenRefineDialog", [int(pkt["pos"]), int(tbl["result_vnum"]), int(tbl["cost"]), int(tbl["prob"]), int(pkt["type"])])
	var mats: Array = tbl["materials"]
	for i in mini(int(tbl["material_count"]), mats.size()):
		var m: Dictionary = mats[i]
		_CallPhaseWnd(PHASE_WINDOW_GAME, "AppendMaterialToRefineDialog", [int(m["vnum"]), int(m["count"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:4701 CPythonNetworkStream::RecvNPCList
# Defect: unsigned `size - sizeof(TPacketGCNPCPosition)` can underflow; guarded here.
func RecvNPCList() -> bool:
	var pkt := RecvPacket("TPacketGCNPCPosition")
	if pkt.is_empty():
		return false
	var count := int(pkt["count"])
	var rem := int(pkt["size"]) - Packet.SizeOf("TPacketGCNPCPosition")
	if rem < 0:
		return false
	_CallInstance("CPythonMiniMap", "ClearAtlasMarkInfo", [])
	var entrySize := Packet.SizeOf("TNPCPosition")
	var readable := mini(count, rem / entrySize)
	for _i in readable:
		var npc := RecvPacket("TNPCPosition")
		if npc.is_empty():
			return false
		_CallInstance("CPythonMiniMap", "RegisterAtlasMark",
			[int(npc["bType"]), Packet.CString(npc["name"]), int(npc["x"]), int(npc["y"])])
	var left := rem - readable * entrySize
	if left > 0:
		Recv(left)
	return true


# PythonNetworkStreamPhaseGame.cpp:4723 CPythonNetworkStream::__SendCRCReportPacket
func __SendCRCReportPacket() -> bool:
	return true


# PythonNetworkStreamPhaseGame.cpp:4787 CPythonNetworkStream::RecvAffectAddPacket
func RecvAffectAddPacket() -> bool:
	var pkt := RecvPacket("TPacketGCAffectAdd")
	if pkt.is_empty():
		return false
	var elem: Dictionary = pkt["elem"]
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_NEW_AddAffect", [
		int(elem["dwType"]), int(elem["bPointIdxApplyOn"]), int(elem["lApplyValue"]),
		int(elem["lDuration"]),
	])
	return true


# PythonNetworkStreamPhaseGame.cpp:4816 CPythonNetworkStream::RecvAffectRemovePacket
func RecvAffectRemovePacket() -> bool:
	var pkt := RecvPacket("TPacketGCAffectRemove")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_NEW_RemoveAffect", [int(pkt["dwType"]), int(pkt["bApplyOn"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:4828 CPythonNetworkStream::RecvChannelPacket
func RecvChannelPacket() -> bool:
	var pkt := RecvPacket("TPacketGCChannel")
	if pkt.is_empty():
		return false
	m_bChannelNumber = int(pkt["channel"])
	return true


# PythonNetworkStreamPhaseGame.cpp:4838 CPythonNetworkStream::RecvViewEquipPacket
func RecvViewEquipPacket() -> bool:
	var pkt := RecvPacket("TPacketGCViewEquip")
	if pkt.is_empty():
		return false
	var vid := int(pkt["dwVID"])
	var equips: Array = pkt["equips"]
	for i in equips.size():
		var eq: Dictionary = equips[i]
		_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_AddEquipItem", [vid, i, int(eq["vnum"]), int(eq["count"])])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_OpenEquipmentDialog", [vid])
	return true


# PythonNetworkStreamPhaseGame.cpp:4864 CPythonNetworkStream::RecvLandPacket
# Defect: unsigned `size - sizeof(TPacketGCLandList)` can underflow; guarded here.
func RecvLandPacket() -> bool:
	var pkt := RecvPacket("TPacketGCLandList")
	if pkt.is_empty():
		return false
	var rem := int(pkt["size"]) - Packet.SizeOf("TPacketGCLandList")
	if rem < 0:
		return false
	var elemSize := Packet.SizeOf("TLandPacketElement")
	var count := rem / elemSize
	for _i in count:
		var elem := RecvPacket("TLandPacketElement")
		if elem.is_empty():
			return false
		_CallInstance("CPythonMiniMap", "RegisterGuildArea", [
			int(elem["dwID"]), int(elem["dwGuildID"]),
			int(elem["x"]), int(elem["y"]), int(elem["width"]), int(elem["height"]),
		])
	var trailing := rem % elemSize
	if trailing > 0:
		Recv(trailing)
	return true


# PythonNetworkStreamPhaseGame.cpp:4930 CPythonNetworkStream::RecvTargetCreatePacketNew
func RecvTargetCreatePacketNew() -> bool:
	var pkt := RecvPacket("TPacketGCTargetCreateNew")
	if pkt.is_empty():
		return false
	var lID := int(pkt["lID"])
	var szName := Packet.CString(pkt["szTargetName"])
	if int(pkt["byType"]) == 1: # CREATE_TARGET_TYPE_LOCATION
		_CallInstance("CPythonMiniMap", "CreateTarget", [lID, szName])
	else:
		var dwVID := int(pkt["dwVID"])
		_CallInstance("CPythonMiniMap", "CreateTarget", [lID, szName, dwVID])
		_CallInstance("CPythonBackground", "CreateTargetEffect", [lID, dwVID])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_OpenAtlasWindow")
	return true

# PythonNetworkStreamPhaseGame.cpp:4953 CPythonNetworkStream::RecvTargetUpdatePacket
func RecvTargetUpdatePacket() -> bool:
	var pkt := RecvPacket("TPacketGCTargetUpdate")
	if pkt.is_empty():
		return false
	var pos := [int(pkt["lX"]), int(pkt["lY"])]
	__GlobalPositionToLocalPosition(pos)
	_CallInstance("CPythonMiniMap", "UpdateTarget", [int(pkt["lID"]), int(pos[0]), int(pos[1])])
	return true


# PythonNetworkStreamPhaseGame.cpp:4975 CPythonNetworkStream::RecvTargetDeletePacket
func RecvTargetDeletePacket() -> bool:
	var pkt := RecvPacket("TPacketGCTargetDelete")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonMiniMap", "DeleteTarget", [int(pkt["lID"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:4994 CPythonNetworkStream::RecvLoverInfoPacket
func RecvLoverInfoPacket() -> bool:
	var pkt := RecvPacket("TPacketGCLoverInfo")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshLoverInfo", [Packet.CString(pkt["szName"]), int(pkt["byLovePoint"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:5007 CPythonNetworkStream::RecvLovePointUpdatePacket
func RecvLovePointUpdatePacket() -> bool:
	var pkt := RecvPacket("TPacketGCLovePointUpdate")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "UpdateLoverInfo", [int(pkt["byLovePoint"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:5020 CPythonNetworkStream::RecvDigMotionPacket
func RecvDigMotionPacket() -> bool:
	var pkt := RecvPacket("TPacketGCDigMotion")
	if pkt.is_empty():
		return false
	var pMain: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["vid"])], null)
	var pTarget: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [int(pkt["target_vid"])], null)
	if pMain != null and pTarget != null:
		_CallMember(pMain, "CInstanceBase", "StartDigging", [pTarget, int(pkt["count"])])
	return true


# --- Group 5: Gaya, DragonSoul, Sash, CubeRenewal, ChangeLook, Aura, RefineElement, Attr67, ---
# ---          DailyGift, Biologist, PremiumPlayers, Pickup, Protected, Language, BattlePass ---

# PythonNetworkStreamPhaseGame.cpp:5047 CPythonNetworkStream::SendGayaCraft
func SendGayaCraft(pos: int) -> bool:
	if not SendPacket("TPacketCGGayaSystem", {"header": Packet.HEADER_CG_GAYA_SYSTEM, "subheader": 0, "pos": pos}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5067 CPythonNetworkStream::SendGayaMarket
func SendGayaMarket(pos: int) -> bool:
	if not SendPacket("TPacketCGGayaSystem", {"header": Packet.HEADER_CG_GAYA_SYSTEM, "subheader": 1, "pos": pos}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5087 CPythonNetworkStream::SendGayaRefresh
func SendGayaRefresh() -> bool:
	if not SendPacket("TPacketCGGayaSystem", {"header": Packet.HEADER_CG_GAYA_SYSTEM, "subheader": 2, "pos": 0}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5110 CPythonNetworkStream::SendDragonSoulRefinePacket
func SendDragonSoulRefinePacket(bRefineType: int, pos: Array) -> bool:
	var grid: Array = []
	for i in 15:
		if i < pos.size() and pos[i] is Dictionary:
			grid.append(pos[i])
		else:
			grid.append({"window_type": 0, "cell": 0})
	if not SendPacket("TPacketCGDragonSoulRefine", {
		"header": Packet.HEADER_CG_DRAGON_SOUL_REFINE,
		"bSubType": bRefineType & 0xFF,
		"ItemGrid": grid,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5124 CPythonNetworkStream::RecvSashPacket
func RecvSashPacket() -> bool:
	var pkt := RecvPacket("TPacketSash")
	if pkt.is_empty():
		return false
	var b_win: bool = int(pkt["bWindow"]) != 0
	var b_pos: int = int(pkt["bPos"])
	var dw_price: int = int(pkt["dwPrice"])
	match int(pkt["subheader"]):
		0: # SASH_SUBHEADER_GC_OPEN
			_CallInstance("CPythonSash", "Clear")
			_CallPhaseWnd(PHASE_WINDOW_GAME, "ActSash", [1, b_win])
		1: # SASH_SUBHEADER_GC_CLOSE
			_CallInstance("CPythonSash", "Clear")
			_CallPhaseWnd(PHASE_WINDOW_GAME, "ActSash", [2, b_win])
		2: # SASH_SUBHEADER_GC_ADDED
			var t_pos: Dictionary = pkt["tPos"] if pkt["tPos"] is Dictionary else {}
			_CallInstance("CPythonSash", "AddMaterial", [dw_price, b_pos, int(t_pos.get("cell", 0))])
			if b_pos == 1:
				_CallInstance("CPythonSash", "AddResult", [int(pkt["dwItemVnum"]), int(pkt["dwMinAbs"]), int(pkt["dwMaxAbs"])])
				_CallPhaseWnd(PHASE_WINDOW_GAME, "AlertSash", [b_win])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "ActSash", [3, b_win])
		3: # SASH_SUBHEADER_GC_REMOVED
			_CallInstance("CPythonSash", "RemoveMaterial", [dw_price, b_pos])
			if b_pos == 0:
				_CallInstance("CPythonSash", "RemoveMaterial", [dw_price, 1])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "ActSash", [4, b_win])
		4: # SASH_SUBHEADER_CG_REFINED
			if int(pkt["dwMaxAbs"]) == 0:
				_CallInstance("CPythonSash", "RemoveMaterial", [dw_price, 1])
			else:
				_CallInstance("CPythonSash", "RemoveMaterial", [dw_price, 0])
				_CallInstance("CPythonSash", "RemoveMaterial", [dw_price, 1])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "ActSash", [4, b_win])
	return true


# PythonNetworkStreamPhaseGame.cpp:5187 CPythonNetworkStream::SendSashClosePacket
func SendSashClosePacket() -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketSash", {"header": Packet.HEADER_CG_SASH, "subheader": 0}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5211 CPythonNetworkStream::SendSashAddPacket
func SendSashAddPacket(tPos: Dictionary, bPos: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketSash", {"header": Packet.HEADER_CG_SASH, "subheader": 1, "bPos": bPos & 0xFF, "tPos": tPos}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5231 CPythonNetworkStream::SendSashRemovePacket
func SendSashRemovePacket(bPos: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketSash", {"header": Packet.HEADER_CG_SASH, "subheader": 2, "bPos": bPos & 0xFF}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5255 CPythonNetworkStream::SendSashRefinePacket
func SendSashRefinePacket() -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketSash", {"header": Packet.HEADER_CG_SASH, "subheader": 3}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5282 CPythonNetworkStream::CubeRenewalMakeItem
func CubeRenewalMakeItem(index_item: int, count_item: int, index_item_improve: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGCubeRenewalSend", {
		"header": Packet.HEADER_CG_CUBE_RENEWAL,
		"subheader": 4, # CUBE_RENEWAL_SUB_HEADER_MAKE_ITEM
		"index_item": index_item,
		"count_item": count_item,
		"index_item_improve": index_item_improve,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5303 CPythonNetworkStream::CubeRenewalClose
func CubeRenewalClose() -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGCubeRenewalSend", {"header": Packet.HEADER_CG_CUBE_RENEWAL, "subheader": 5}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5322 CPythonNetworkStream::RecvCubeRenewalPacket
func RecvCubeRenewalPacket() -> bool:
	var pkt := RecvPacket("TPacketGCCubeRenewalReceive")
	if pkt.is_empty():
		return false
	# Packet.h:2983-2986 & PythonNetworkStreamPhaseGame.cpp:5330-5356
	match int(pkt["subheader"]):
		0: # CUBE_RENEWAL_SUB_HEADER_OPEN_RECEIVE
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_CUBE_RENEWAL_OPEN")
		1: # CUBE_RENEWAL_SUB_HEADER_CLEAR_DATES_RECEIVE
			_CallInstance("CPythonCubeRenewal", "ClearList")
		2: # CUBE_RENEWAL_SUB_HEADER_DATES_RECEIVE
			_CallInstance("CPythonCubeRenewal", "ReceiveList", [pkt["date_cube_renewal"]])
		3: # CUBE_RENEWAL_SUB_HEADER_DATES_LOADING
			_CallInstance("CPythonCubeRenewal", "LoadingList")
	return true


# PythonNetworkStreamPhaseGame.cpp:5364 CPythonNetworkStream::RecvChangeLookPacket
func RecvChangeLookPacket() -> bool:
	var pkt := RecvPacket("TPacketChangeLook")
	if pkt.is_empty():
		return false
	var b_pos: int = int(pkt["bPos"])
	match int(pkt["subheader"]):
		0: # CL_SUBHEADER_OPEN
			_CallInstance("CPythonChangeLook", "Clear")
			_CallInstance("CPythonChangeLook", "SetCost", [int(pkt["dwCost"])])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "ActChangeLook", [1])
		1: # CL_SUBHEADER_CLOSE
			_CallInstance("CPythonChangeLook", "Clear")
			_CallPhaseWnd(PHASE_WINDOW_GAME, "ActChangeLook", [2])
		2: # CL_SUBHEADER_ADD
			var t_pos: Dictionary = pkt["tPos"] if pkt["tPos"] is Dictionary else {}
			_CallInstance("CPythonChangeLook", "AddMaterial", [b_pos, int(t_pos.get("cell", 0))])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "ActChangeLook", [3])
			if b_pos == 1:
				_CallPhaseWnd(PHASE_WINDOW_GAME, "AlertChangeLook")
		3: # CL_SUBHEADER_REMOVE
			if b_pos == 1:
				_CallInstance("CPythonChangeLook", "RemoveMaterial", [b_pos])
			else:
				_CallInstance("CPythonChangeLook", "RemoveAllMaterials")
			_CallPhaseWnd(PHASE_WINDOW_GAME, "ActChangeLook", [4])
		4: # CL_SUBHEADER_REFINE
			_CallInstance("CPythonChangeLook", "RemoveAllMaterials")
			_CallPhaseWnd(PHASE_WINDOW_GAME, "ActChangeLook", [4])
	return true


# PythonNetworkStreamPhaseGame.cpp:5417 CPythonNetworkStream::SendClClosePacket
func SendClClosePacket() -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketChangeLook", {"header": Packet.HEADER_CG_CL, "subheader": 1}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5438 CPythonNetworkStream::SendClAddPacket
func SendClAddPacket(tPos: Dictionary, bPos: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketChangeLook", {"header": Packet.HEADER_CG_CL, "subheader": 2, "bPos": bPos & 0xFF, "tPos": tPos}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5455 CPythonNetworkStream::SendClRemovePacket
func SendClRemovePacket(bPos: int) -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketChangeLook", {"header": Packet.HEADER_CG_CL, "subheader": 3, "bPos": bPos & 0xFF}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5476 CPythonNetworkStream::SendClRefinePacket
func SendClRefinePacket() -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketChangeLook", {"header": Packet.HEADER_CG_CL, "subheader": 4}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5737 CPythonNetworkStream::RecvOpenDragonSoulAttrChange
func RecvOpenDragonSoulAttrChange() -> bool:
	var pkt := RecvPacket("TPacketGCOpenDragonSoulChangeAttr")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "OpenDragonSoulAttrChange")
	return true


# PythonNetworkStreamPhaseGame.cpp:5752 CPythonNetworkStream::RecvDragonSoulChangeAttrResult
func RecvDragonSoulChangeAttrResult() -> bool:
	var pkt := RecvPacket("TPacketGCDragonSoulChangeAttrResult")
	if pkt.is_empty():
		return false
	if int(pkt["result"]) != 0:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "DS_PLUS_ChangeAttr_Success")
	else:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "DS_PLUS_ChangeAttr_Fail")
	return true


# PythonNetworkStreamPhaseGame.cpp:5772 CPythonNetworkStream::RecvAuraPacket
func RecvAuraPacket() -> bool:
	var pkt := RecvPacket("TPacketGCAura")
	if pkt.is_empty():
		return false
	var rem := int(pkt["wSize"]) - Packet.SizeOf("TPacketGCAura")
	if rem < 0:
		return false
	var body := RecvBytes(rem) if rem > 0 else PackedByteArray()
	if body.size() < rem:
		return false
	match int(pkt["bSubHeader"]):
		0: # AURA_SUBHEADER_GC_OPEN
			if body.size() >= 1:
				var wt := int(body[0])
				_CallPhaseWnd(PHASE_WINDOW_GAME, "AuraWindowOpen", [wt])
				_CallInstance("CPythonPlayer", "SetAuraRefineWindowOpen", [wt])
		1: # AURA_SUBHEADER_GC_CLOSE
			var wt := int(body[0]) if body.size() >= 1 else 3
			_CallPhaseWnd(PHASE_WINDOW_GAME, "AuraWindowClose")
			_CallInstance("CPythonPlayer", "DelAuraItemData", [0])
			_CallInstance("CPythonPlayer", "DelAuraItemData", [1])
			_CallInstance("CPythonPlayer", "DelAuraItemData", [2])
			_CallInstance("CPythonPlayer", "SetAuraRefineWindowOpen", [wt])
		2: # AURA_SUBHEADER_GC_SET_ITEM
			if body.size() >= Packet.SizeOf("TSubPacketGCAuraSetItem"):
				var sub := Packet.Decode("TSubPacketGCAuraSetItem", body, 0)
				var cell_d: Dictionary = sub["Cell"]
				var aura_d: Dictionary = sub["AuraCell"]
				var aura_slot := int(aura_d.get("cell", 0))
				if int(cell_d.get("window_type", 0)) != 0 and int(cell_d.get("window_type", 0)) != GameType.EQUIPMENT:
					_CallInstance("CPythonPlayer", "SetAuraActivatedItemSlot", [aura_slot, cell_d])
				_CallInstance("CPythonPlayer", "SetAuraItemData", [aura_slot, sub["pItem"]])
		3: # AURA_SUBHEADER_GC_CLEAR_SLOT
			if body.size() >= 1:
				_CallInstance("CPythonPlayer", "DelAuraItemData", [int(body[0])])
		4: # AURA_SUBHEADER_GC_CLEAR_ALL
			_CallInstance("CPythonPlayer", "DelAuraItemData", [0])
			_CallInstance("CPythonPlayer", "DelAuraItemData", [1])
			_CallInstance("CPythonPlayer", "DelAuraItemData", [2])
		5: # AURA_SUBHEADER_GC_CLEAR_RIGHT
			_CallInstance("CPythonPlayer", "DelAuraItemData", [1])
		6: # AURA_SUBHEADER_GC_REFINE_INFO
			var stride := Packet.SizeOf("TSubPacketGCAuraRefineInfo")
			var off := 0
			while off + stride <= body.size():
				var sub := Packet.Decode("TSubPacketGCAuraRefineInfo", body, off)
				_CallInstance("CPythonPlayer", "SetAuraRefineInfo", [int(sub["bAuraRefineInfoType"]), int(sub["bAuraRefineInfoLevel"]), int(sub["bAuraRefineInfoExpPercent"])])
				off += stride
	__RefreshInventoryWindow()
	return true


# PythonNetworkStreamPhaseGame.cpp:5899 CPythonNetworkStream::SendAuraRefineCheckIn
func SendAuraRefineCheckIn(InventoryCell: Dictionary, AuraCell: Dictionary, byAuraRefineWindowType: int) -> bool:
	if not __CanActMainInstance():
		return true
	var sub := Packet.Encode("TSubPacketCGAuraRefineCheckIn", {
		"ItemCell": InventoryCell,
		"AuraCell": AuraCell,
		"byAuraRefineWindowType": byAuraRefineWindowType & 0xFF,
	})
	if not SendPacket("TPacketCGAura", {
		"bHeader": Packet.HEADER_CG_AURA,
		"wSize": Packet.SizeOf("TPacketCGAura") + sub.size(),
		"bSubHeader": 0,
	}):
		return false
	if not Send(sub):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5921 CPythonNetworkStream::SendAuraRefineCheckOut
func SendAuraRefineCheckOut(AuraCell: Dictionary, byAuraRefineWindowType: int) -> bool:
	if not __CanActMainInstance():
		return true
	var sub := Packet.Encode("TSubPacketCGAuraRefineCheckOut", {
		"AuraCell": AuraCell,
		"byAuraRefineWindowType": byAuraRefineWindowType & 0xFF,
	})
	if not SendPacket("TPacketCGAura", {
		"bHeader": Packet.HEADER_CG_AURA,
		"wSize": Packet.SizeOf("TPacketCGAura") + sub.size(),
		"bSubHeader": 1,
	}):
		return false
	if not Send(sub):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5940 CPythonNetworkStream::SendAuraRefineAccept
func SendAuraRefineAccept(byAuraRefineWindowType: int) -> bool:
	if not __CanActMainInstance():
		return true
	var sub := PackedByteArray([byAuraRefineWindowType & 0xFF])
	if not SendPacket("TPacketCGAura", {
		"bHeader": Packet.HEADER_CG_AURA,
		"wSize": Packet.SizeOf("TPacketCGAura") + sub.size(),
		"bSubHeader": 2,
	}):
		return false
	if not Send(sub):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5958 CPythonNetworkStream::SendAuraRefineCancel
func SendAuraRefineCancel() -> bool:
	if not __CanActMainInstance():
		return true
	if not SendPacket("TPacketCGAura", {
		"bHeader": Packet.HEADER_CG_AURA,
		"wSize": Packet.SizeOf("TPacketCGAura"),
		"bSubHeader": 3,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:5972 CPythonNetworkStream::RecvRefineElementPacket
func RecvRefineElementPacket() -> bool:
	var pkt := RecvPacket("TPacketGCRefineElement")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RefineElementProcess", [int(pkt["bType"]), int(pkt["wSrcCell"]), int(pkt["wDstCell"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:5986 CPythonNetworkStream::SendRefineElementPacket
func SendRefineElementPacket(bArg: int) -> bool:
	if not SendPacket("TPacketCGRefineElement", {"bHeader": Packet.HEADER_CG_REFINE_ELEMENT, "bArg": bArg & 0xFF}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6005 CPythonNetworkStream::SendAttr67AddPacket
func SendAttr67AddPacket(pkAttr67AddData: Dictionary, bAddPacket: bool) -> bool:
	if not SendPacket("TPacketCGAttr67Add", {
		"byHeader": Packet.HEADER_CG_ATTR67_ADD,
		"bySubHeader": 2 if bAddPacket else 1,
		"Attr67AddData": pkAttr67AddData,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6026 CPythonNetworkStream::SendAttr67ClosePacket
func SendAttr67ClosePacket() -> bool:
	if not SendPacket("TPacketCGAttr67Add", {"byHeader": Packet.HEADER_CG_ATTR67_ADD, "bySubHeader": 0}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6040 CPythonNetworkStream::SendDailyGift
func SendDailyGift(bAction: int, bSlotIndex: int) -> bool:
	if not SendPacket("TPacketCGDailyGift", {
		"bHeader": Packet.HEADER_CG_DAILY_GIFT,
		"bAction": bAction & 0xFF,
		"bSlotIndex": bSlotIndex & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6052 CPythonNetworkStream::RecvDailyGift
func RecvDailyGift() -> bool:
	var pkt := RecvPacket("TPacketGCDailyGift")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_ClearDailyGift")
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_DailyGiftCash", [int(pkt["dwCash"])])
	var vnums: Array = pkt["dwVnum"]
	var counts: Array = pkt["dwCount"]
	var times: Array = pkt["dwCollectTime"]
	var costs: Array = pkt["wCost"]
	var statuses: Array = pkt["bStatus"]
	var week := int(pkt["bWeek"])
	for b_day in 7:
		_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecieveDailyGift", [
			b_day + 1, week, int(vnums[b_day]), int(counts[b_day]),
			int(times[b_day]), int(costs[b_day]), int(statuses[b_day]),
		])
	return true


# PythonNetworkStreamPhaseGame.cpp:6071 CPythonNetworkStream::SendBiologistOpenPacket
func SendBiologistOpenPacket() -> bool:
	if not SendPacket("TPacketCGBiologist", {"byHeader": Packet.HEADER_CG_BIOLOGIST, "bySubHeader": 0}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6082 CPythonNetworkStream::SendBiologistProvidesMaterialPacket
func SendBiologistProvidesMaterialPacket(byIsElixirUse: int, byIsBookTimeUse: int) -> bool:
	if not SendPacket("TPacketCGBiologist", {
		"byHeader": Packet.HEADER_CG_BIOLOGIST,
		"bySubHeader": 2, # BIOLOGIST_SUBHEADER_CG_PROVIDES
		"byIsElixirUse": byIsElixirUse & 0xFF,
		"byIsBookTimeUse": byIsBookTimeUse & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6095 CPythonNetworkStream::SendChosenAffectPacket
func SendChosenAffectPacket(byChosenAffect: int) -> bool:
	if not SendPacket("TPacketCGBiologist", {
		"byHeader": Packet.HEADER_CG_BIOLOGIST,
		"bySubHeader": 3, # BIOLOGIST_SUBHEADER_CG_SELECTIVE
		"byChosenAffect": byChosenAffect & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6106 CPythonNetworkStream::SendDecreaseTimePacket
func SendDecreaseTimePacket(byDecreaseTimeIndex: int) -> bool:
	if not SendPacket("TPacketCGBiologist", {
		"byHeader": Packet.HEADER_CG_BIOLOGIST,
		"bySubHeader": 4, # BIOLOGIST_SUBHEADER_CG_TIME
		"byDecreaseTimeIndex": byDecreaseTimeIndex & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6117 CPythonNetworkStream::RecvBiologistPacket
func RecvBiologistPacket() -> bool:
	var pkt := RecvPacket("TPacketGCBiologist")
	if pkt.is_empty():
		return false
	var sub := int(pkt["bySubHeader"])
	var vnums: Array = pkt["dwRewardBonusVnum"]
	var vals: Array = pkt["dwRewardBonusValue"]
	match sub:
		0: # BIOLOGIST_SUBHEADER_GC_OPEN
			_CallInstance("CPythonBiologist", "SetElements", [
				Packet.CString(pkt["szTitle"]), int(pkt["dwLevelLimit"]), int(pkt["dwItemReq"]),
				int(pkt["dwItemReqCount"]), int(pkt["dwItemIncreaseRate"]), int(pkt["dwItemForgetTime"]),
			])
			_CallInstance("CPythonBiologist", "SetRewardPoints", [
				int(vnums[0]), int(vnums[1]), int(vnums[2]), int(vals[0]), int(vals[1]), int(vals[2]),
			])
			_CallInstance("CPythonBiologist", "SetTime", [int(pkt["iTime"])])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecvBiologistOpenPacket")
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecvBiologistSelectivePacket", [1 if int(pkt["bIsSelective"]) != 0 else 0])
		1: # BIOLOGIST_SUBHEADER_GC_CLOSE
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecvBiologistClosePacket")
		2: # BIOLOGIST_SUBHEADER_GC_PROVIDES
			_CallInstance("CPythonBiologist", "SetElements", [
				Packet.CString(pkt["szTitle"]), int(pkt["dwLevelLimit"]), int(pkt["dwItemReq"]),
				int(pkt["dwItemReqCount"]), int(pkt["dwItemIncreaseRate"]), int(pkt["dwItemForgetTime"]),
			])
			_CallInstance("CPythonBiologist", "SetRewardPoints", [
				int(vnums[0]), int(vnums[1]), int(vnums[2]), int(vals[0]), int(vals[1]), int(vals[2]),
			])
			_CallInstance("CPythonBiologist", "SetTime", [int(pkt["iTime"])])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecvBiologistRefreshPacket")
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecvBiologistSelectivePacket", [1 if int(pkt["bIsSelective"]) != 0 else 0])
		4: # BIOLOGIST_SUBHEADER_GC_TIME
			_CallInstance("CPythonBiologist", "SetTime", [int(pkt["iTime"])])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecvBiologistRefreshPacket")
	return true


# PythonNetworkStreamPhaseGame.cpp:6180 CPythonNetworkStream::SendPremiumPlayersOpenRequest
func SendPremiumPlayersOpenRequest() -> bool:
	if not SendPacket("TPacketCGPremiumPlayers", {"byHeader": Packet.HEADER_CG_PREMIUM_PLAYERS, "bySubHeader": 0}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6191 CPythonNetworkStream::SendPremiumPlayersListRequest
func SendPremiumPlayersListRequest() -> bool:
	if not SendPacket("TPacketCGPremiumPlayers", {"byHeader": Packet.HEADER_CG_PREMIUM_PLAYERS, "bySubHeader": 1}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6202 CPythonNetworkStream::SendPremiumPlayersActivateRequest
func SendPremiumPlayersActivateRequest() -> bool:
	if not SendPacket("TPacketCGPremiumPlayers", {"byHeader": Packet.HEADER_CG_PREMIUM_PLAYERS, "bySubHeader": 2}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6213 CPythonNetworkStream::RecvPremiumPlayersPacket
func RecvPremiumPlayersPacket() -> bool:
	var pkt := RecvPacket("TPacketGCPremiumPlayers")
	if pkt.is_empty():
		return false
	match int(pkt["bySubHeader"]):
		0: # PREMIUM_PLAYERS_SUBHEADER_GC_OPEN
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecvPremiumPlayersOpenPacket")
		1: # PREMIUM_PLAYERS_SUBHEADER_GC_LIST
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecvPremiumPlayersListPacket", [int(pkt["byPos"]), Packet.CString(pkt["szName"])])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecvPremiumPlayersListOpenPacket")
		2: # PREMIUM_PLAYERS_SUBHEADER_GC_ACTIVATE
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecvPremiumPlayersActivatePacket")
	return true


# PythonNetworkStreamPhaseGame.cpp:6244 CPythonNetworkStream::RecvPickupItemPacket
func RecvPickupItemPacket() -> bool:
	var pkt := RecvPacket("TPacketGCPickupItemSC")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "OnPickItem", [int(pkt["item_vnum"]), int(pkt["item_count"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:6261 CPythonNetworkStream::SendActivateProtectedSystem
func SendActivateProtectedSystem(szPassword: String, bActivated: bool) -> bool:
	if not SendPacket("TPacketCGInventoryProtected", {
		"byHeader": Packet.HEADER_CG_INVENTORY_PROTECTED,
		"bySubHeader": 0,
		"szPasswordNow": __StrNCpy(szPassword, 6),
		"bActivated": 1 if bActivated else 0,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6274 CPythonNetworkStream::SendChangeProtectedSystemPassword
func SendChangeProtectedSystemPassword(szPasswordNow: String, szPasswordNew: String) -> bool:
	if not SendPacket("TPacketCGInventoryProtected", {
		"byHeader": Packet.HEADER_CG_INVENTORY_PROTECTED,
		"bySubHeader": 1,
		"szPasswordNow": __StrNCpy(szPasswordNow, 6),
		"szPasswordNew": __StrNCpy(szPasswordNew, 6),
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6292 CPythonNetworkStream::SendChangeLanguagePacket
func SendChangeLanguagePacket(bLanguage: int) -> bool:
	if not SendPacket("TPacketChangeLanguage", {
		"bHeader": Packet.HEADER_CG_CHANGE_LANGUAGE,
		"bLanguage": bLanguage & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6304 CPythonNetworkStream::RecvRequestChangeLanguage
func RecvRequestChangeLanguage() -> bool:
	var pkt := RecvPacket("TPacketChangeLanguage")
	if pkt.is_empty():
		return false
	SetLanguage(int(pkt["bLanguage"]))
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_ReloadLanguage")
	return true


# PythonNetworkStreamPhaseGame.cpp:6329 CPythonNetworkStream::SendWhisperDetails
func SendWhisperDetails(name: String) -> bool:
	if not SendPacket("TPacketCGWhisperDetails", {
		"header": Packet.HEADER_CG_WHISPER_DETAILS,
		"name": __StrNCpy(name, Packet.CHARACTER_NAME_MAX_LEN),
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6340 CPythonNetworkStream::RecvWhisperDetails
func RecvWhisperDetails() -> bool:
	var pkt := RecvPacket("TPacketGCWhisperDetails")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_RecieveWhisperDetails", [Packet.CString(pkt["name"]), int(pkt["bLanguage"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:6357 CPythonNetworkStream::RecvBattlePass
func RecvBattlePass() -> bool:
	var pkt := RecvPacket("TPacketBattlePass")
	if pkt.is_empty():
		return false
	var rem := int(pkt["wSize"]) - Packet.SizeOf("TPacketBattlePass")
	if rem < 0:
		return false
	var body := RecvBytes(rem) if rem > 0 else PackedByteArray()
	if body.size() < rem:
		return false
	var sub := int(pkt["bSubHeader"])
	if sub == 0 or sub == 1:
		_CallInstance("CPythonBattlePass", "ClearPlayerBattlePass")
		var off := 0
		while off + 11 <= body.size():
			_CallInstance("CPythonBattlePass", "UpdateBattlePass", [{
				"missionID": body.decode_u16(off),
				"progress": body.decode_u32(off + 2),
				"type": int(body[off + 6]),
				"endTime": body.decode_u32(off + 7),
			}])
			off += 11
		_CallInstance("CPythonBattlePass", "SetPoints", [int(pkt["points"])])
		_CallInstance("CPythonBattlePass", "SetPremium", [int(pkt["isPremium"]) != 0])
		_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_BattlePassInit" if sub == 0 else "BINARY_BattlePassUpdate")
	return true


# --- Group 6: PrivateShop, Switchbot, Event, ShamanSkill, WorldBoss ---------------------------

# PythonNetworkStreamPhaseGame.cpp:6396 CPythonNetworkStream::SendBuildPrivateShopPacket
func SendBuildPrivateShopPacket(c_szTitle: String, dwPolyVnum: int, bTitleType: int, bPageCount: int, c_vec_itemStock: Array) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 0}):
		return false
	if not SendPacket("TPacketCGPrivateShopBuild", {
		"szTitle": __StrNCpy(c_szTitle, 32),
		"dwPolyVnum": dwPolyVnum,
		"bTitleType": bTitleType & 0xFF,
		"bPageCount": bPageCount & 0xFF,
		"wItemCount": c_vec_itemStock.size() & 0xFFFF,
	}):
		return false
	for item: Dictionary in c_vec_itemStock:
		if not SendPacket("TPrivateShopItem", item):
			return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6424 CPythonNetworkStream::SendClosePrivateShopPacket
func SendClosePrivateShopPacket() -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 1}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6436 CPythonNetworkStream::SendOpenPrivateShopPanelPacket
func SendOpenPrivateShopPanelPacket() -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 2}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6448 CPythonNetworkStream::SendClosePrivateShopPanelPacket
func SendClosePrivateShopPanelPacket() -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 3}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6460 CPythonNetworkStream::SendPrivateShopStartPacket
func SendPrivateShopStartPacket(dwVID: int) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 4}):
		return false
	var payload := PackedByteArray()
	payload.resize(4)
	payload.encode_u32(0, dwVID & 0xFFFFFFFF)
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6475 CPythonNetworkStream::SendPrivateShopEndPacket
func SendPrivateShopEndPacket() -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 5}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6487 CPythonNetworkStream::SendPrivateShopBuyPacket
func SendPrivateShopBuyPacket(wPos: int) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 6}):
		return false
	var payload := PackedByteArray()
	payload.resize(2)
	payload.encode_u16(0, wPos & 0xFFFF)
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6502 CPythonNetworkStream::SendWithdrawPrivateShopPacket
func SendWithdrawPrivateShopPacket() -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 7}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6514 CPythonNetworkStream::SendModifyPrivateShopPacket
func SendModifyPrivateShopPacket() -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 8}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6526 CPythonNetworkStream::SendItemPriceChangePrivateShopPacket
func SendItemPriceChangePrivateShopPacket(wPos: int, llGold: int, dwCheque: int) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 10}):
		return false
	if not SendPacket("TPacketCGPrivateShopItemPriceChange", {"wPos": wPos & 0xFFFF, "TPrice": {"llGold": llGold, "dwCheque": dwCheque}}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6546 CPythonNetworkStream::SendItemMovePrivateShopPacket
func SendItemMovePrivateShopPacket(wPos: int, wChangePos: int) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 11}):
		return false
	if not SendPacket("TPacketCGPrivateShopItemMove", {"wPos": wPos & 0xFFFF, "wChangePos": wChangePos & 0xFFFF}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6565 CPythonNetworkStream::SendItemCheckinPrivateShopPacket
func SendItemCheckinPrivateShopPacket(wSrcPos: int, wSrcWindow: int, llGold: int, dwCheque: int, iDstPos: int = -1) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 12}):
		return false
	if not SendPacket("TPacketCGPrivateShopItemCheckin", {
		"TSrcPos": {"window_type": wSrcWindow & 0xFF, "cell": wSrcPos & 0xFFFF},
		"TPrice": {"llGold": llGold, "dwCheque": dwCheque},
		"iDstPos": iDstPos,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6587 CPythonNetworkStream::SendItemCheckoutPrivateShopPacket
func SendItemCheckoutPrivateShopPacket(wSrcPos: int, iDstPos: int = -1) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 13}):
		return false
	if not SendPacket("TPacketCGPrivateShopItemCheckout", {"wSrcPos": wSrcPos & 0xFFFF, "iDstPos": iDstPos}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6606 CPythonNetworkStream::SendTitleChangePrivateShopPacket
func SendTitleChangePrivateShopPacket(c_szTitle: String) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 14}):
		return false
	var buf := PackedByteArray()
	buf.resize(33)
	var src := __StrNCpy(c_szTitle, 32)
	for i in mini(src.size(), 32):
		buf[i] = src[i]
	if not Send(buf):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6624 CPythonNetworkStream::SendPrivateShopWarpRequest
func SendPrivateShopWarpRequest() -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 15}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6636 CPythonNetworkStream::SendClosePrivateShopSearchPacket
func SendClosePrivateShopSearchPacket() -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 17}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6648 CPythonNetworkStream::SendPrivateShopSearchPacket
func SendPrivateShopSearchPacket(pPacket: Dictionary) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 18}):
		return false
	if not SendPacket("TPacketCGPrivateShopSearch", pPacket):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6663 CPythonNetworkStream::SendPrivateShopSearchBuyPacket
func SendPrivateShopSearchBuyPacket(pSelectedItem: Dictionary) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 19}):
		return false
	if not SendPacket("TPacketCGPrivateShopSearchBuy", pSelectedItem):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6695 CPythonNetworkStream::SendPrivateShopMarketItemPriceDataReqPacket
func SendPrivateShopMarketItemPriceDataReqPacket() -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 20}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6707 CPythonNetworkStream::SendPrivateShopMarketItemPriceReqPacket
func SendPrivateShopMarketItemPriceReqPacket(dwVnum: int) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 21}):
		return false
	var payload := PackedByteArray()
	payload.resize(4)
	payload.encode_u32(0, dwVnum & 0xFFFFFFFF)
	if not Send(payload):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:6724 CPythonNetworkStream::SendPrivateShopSlotUnlockRequest
func SendPrivateShopSlotUnlockRequest(wSrcPos: int) -> bool:
	if not SendPacket("TPacketCGPrivateShop", {"bHeader": Packet.HEADER_CG_PRIVATE_SHOP, "bSubHeader": 16}):
		return false
	var payload := PackedByteArray()
	payload.resize(2)
	payload.encode_u16(0, wSrcPos & 0xFFFF)
	if not Send(payload):
		return false
	return SendSequence()

# PythonNetworkStreamPhaseGame.cpp:6739 CPythonNetworkStream::RecvPrivateShop
func RecvPrivateShop() -> bool:
	var pkt := RecvPacket("TPacketGCPrivateShop")
	if pkt.is_empty():
		return false
	var rem := int(pkt["wSize"]) - Packet.SizeOf("TPacketGCPrivateShop")
	if rem < 0:
		return false
	var body := RecvBytes(rem) if rem > 0 else PackedByteArray()
	if body.size() < rem:
		return false
	_CallInstance("CPythonPrivateShop", "RecvPrivateShop", [int(pkt["bSubHeader"]), body])
	m_isRefreshPrivateShopWindow = true
	return true


# PythonNetworkStreamPhaseGame.cpp:7112 CPythonNetworkStream::RecvSwitchbotPacket
func RecvSwitchbotPacket() -> bool:
	var pkt := RecvPacket("TPacketGCSwitchbot")
	if pkt.is_empty():
		return false
	var rem := int(pkt["size"]) - Packet.SizeOf("TPacketGCSwitchbot")
	if rem < 0:
		return false
	var body := RecvBytes(rem) if rem > 0 else PackedByteArray()
	if body.size() < rem:
		return false
	var sub := int(pkt["subheader"])
	if sub == 0: # SUBHEADER_GC_SWITCHBOT_UPDATE (TSwitchbotTable = 184 bytes)
		if body.size() != 184:
			return false
		var off := 0
		var player_id := body.decode_u32(off); off += 4
		var active: Array = []
		for _i in 5:
			active.append(body[off] != 0); off += 1
		var finished: Array = []
		for _i in 5:
			finished.append(body[off] != 0); off += 1
		var items: Array = []
		for _i in 5:
			items.append(body.decode_u32(off)); off += 4
		var alternatives: Array = []
		for _s in 5:
			var slot_alts: Array = []
			for _a in 2:
				var attrs: Array = []
				for _k in 5:
					var bType := int(body[off]); off += 1
					var sValue := body.decode_s16(off); off += 2
					attrs.append({"bType": bType, "sValue": sValue})
				slot_alts.append(attrs)
			alternatives.append(slot_alts)
		var table := {
			"player_id": player_id,
			"active": active,
			"finished": finished,
			"items": items,
			"alternatives": alternatives,
		}
		_CallInstance("CPythonSwitchbot", "Update", [table])
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshSwitchbotWindow")
	elif sub == 1: # SUBHEADER_GC_SWITCHBOT_UPDATE_ITEM (TSwitchbotUpdateItem = 48 bytes)
		if body.size() != 48:
			return false
		var off := 0
		var slot := int(body[off]); off += 1
		var _vnum := int(body[off]); off += 1
		var count := int(body[off]); off += 1
		var cell := GameType.TItemPos(GameType.SWITCHBOT, slot)
		_CallInstance("CPythonPlayer", "SetItemCount", [cell, count])
		for i in 6:
			var sock := body.decode_s32(off); off += 4
			_CallInstance("CPythonPlayer", "SetItemMetinSocket", [cell, i, sock])
		for j in 7:
			var bType := int(body[off]); off += 1
			var sValue := body.decode_s16(off); off += 2
			_CallInstance("CPythonPlayer", "SetItemAttribute", [cell, j, bType, sValue])
		_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshSwitchbotItem", [slot])
	elif sub == 2: # SUBHEADER_GC_SWITCHBOT_SEND_ATTRIBUTE_INFORMATION (N * 9 bytes)
		_CallInstance("CPythonSwitchbot", "ClearAttributeMap")
		var off := 0
		while off + 9 <= body.size():
			var attr_set := int(body[off]); off += 1
			var apply_num := body.decode_s32(off); off += 4
			var max_value := body.decode_s32(off); off += 4
			_CallInstance("CPythonSwitchbot", "AddAttributeToMap", [attr_set, apply_num, max_value])
	return true


# PythonNetworkStreamPhaseGame.cpp:7191 CPythonNetworkStream::SendSwitchbotStartPacket
func SendSwitchbotStartPacket(slot: int, alternatives: Array) -> bool:
	var body := PackedByteArray()
	for a_idx in 2:
		var attrs: Array = []
		if a_idx < alternatives.size():
			var alt: Variant = alternatives[a_idx]
			if alt is Array:
				attrs = alt
			elif alt is Dictionary:
				attrs = alt.get("attributes", [])
		for i in 5:
			var a: Dictionary = attrs[i] if i < attrs.size() and attrs[i] is Dictionary else {"bType": 0, "sValue": 0}
			body.append_array(Packet.Encode("TPlayerItemAttribute", a))
	if not SendPacket("TPacketCGSwitchbot", {
		"header": Packet.HEADER_CG_SWITCHBOT,
		"size": Packet.SizeOf("TPacketCGSwitchbot") + body.size(),
		"subheader": 0,
		"slot": slot & 0xFF,
	}):
		return false
	if not body.is_empty() and not Send(body):
		return false
	return SendSequence()

# PythonNetworkStreamPhaseGame.cpp:7215 CPythonNetworkStream::SendSwitchbotStopPacket
func SendSwitchbotStopPacket(slot: int) -> bool:
	if not SendPacket("TPacketCGSwitchbot", {
		"header": Packet.HEADER_CG_SWITCHBOT,
		"size": Packet.SizeOf("TPacketCGSwitchbot"),
		"subheader": 1,
		"slot": slot & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:7232 CPythonNetworkStream::SendRequestEventData
func SendRequestEventData(iMonth: int) -> bool:
	if not SendPacket("TPacketCGRequestEventData", {
		"bHeader": Packet.HEADER_CG_REQUEST_EVENT_DATA,
		"bMonth": iMonth & 0xFF,
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:7252 CPythonNetworkStream::RecvEventInformation
func RecvEventInformation() -> bool:
	var pkt := RecvPacket("TPacketGCEventInfo")
	if pkt.is_empty():
		return false
	var rem := int(pkt["wSize"]) - Packet.SizeOf("TPacketGCEventInfo")
	if rem < 0:
		return false
	var server_ts: int = int(_CallInstance("CPythonApplication", "GetServerTimeStamp", [], 0))
	var client_ts: int = int(Time.get_unix_time_from_system())
	var delta_ts: int = (client_ts - server_ts) if server_ts > 0 else 0
	var entrySize := Packet.SizeOf("TPacketEventData")
	var count := rem / entrySize
	var event_vec: Array = []
	for _i in count:
		var ev := RecvPacket("TPacketEventData")
		if ev.is_empty():
			return false
		var table := CPythonGameEventManager.TEventTable.new()
		table.dwID = int(ev.get("dwID", 0))
		table.bType = int(ev.get("bType", 0))
		table.startTime = int(ev.get("startTime", 0)) + delta_ts
		table.endTime = int(ev.get("endTime", 0)) + delta_ts
		table.iValue0 = int(ev.get("iValue0", 0))
		table.iValue1 = int(ev.get("iValue1", 0))
		table.bCompleted = int(ev.get("bCompleted", 0)) != 0
		event_vec.append(table)
	var trailing := rem % entrySize
	if trailing > 0:
		Recv(trailing)
	_CallInstance("CPythonGameEventManager", "SetRequestEventData", [true])
	_CallInstance("CPythonGameEventManager", "AddEventData", [event_vec])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_OpenInGameEvent")
	return true

# PythonNetworkStreamPhaseGame.cpp:7298 CPythonNetworkStream::RecvEventReload
func RecvEventReload() -> bool:
	var pkt := RecvPacket("TPacketGCEventReload")
	if pkt.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_EventReload")
	return true


# PythonNetworkStreamPhaseGame.cpp:7313 CPythonNetworkStream::RecvEventKWScore
func RecvEventKWScore() -> bool:
	var pkt := RecvPacket("TPacketGCEventKWScore")
	if pkt.is_empty():
		return false
	var scores: Array = pkt["wKingdomScores"]
	_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_KingdomWarScore", [int(scores[0]), int(scores[1]), int(scores[2])])
	return true


# PythonNetworkStreamPhaseGame.cpp:7328 CPythonNetworkStream::SendRequestEventQuest
func SendRequestEventQuest(c_szString: String) -> bool:
	if not SendPacket("TPacketCGRequestEventQuest", {
		"bHeader": Packet.HEADER_CG_REQUEST_EVENT_QUEST,
		"szName": __StrNCpy(c_szString, 64),
	}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:7344 CPythonNetworkStream::RecvShamanUseSkill
func RecvShamanUseSkill() -> bool:
	var pkt := RecvPacket("TPacketGCShamanUseSkill")
	if pkt.is_empty():
		return false
	_CallInstance("CPythonPlayer", "UseShamanSkill", [int(pkt["dwVnum"]), int(pkt["dwVid"]), int(pkt["dwLevel"])])
	return true


# PythonNetworkStreamPhaseGame.cpp:7380 CPythonNetworkStream::RecvWorldBoss
func RecvWorldBoss() -> bool:
	var pkt := RecvPacket("TPacketGCWorldBoss")
	if pkt.is_empty():
		return false
	var rem := int(pkt["wSize"]) - Packet.SizeOf("TPacketGCWorldBoss")
	if rem < 0:
		return false
	var body := RecvBytes(rem) if rem > 0 else PackedByteArray()
	if body.size() < rem:
		return false
	var sub := int(pkt["bSubHeader"])
	match sub:
		0: # WORLD_BOSS_SUBHEADER_GC_INFO
			var stride := Packet.SizeOf("TPacketGCWorldBossProcess")
			var off := 0
			while off + stride <= body.size():
				var p := Packet.Decode("TPacketGCWorldBossProcess", body, off)
				_CallPhaseWnd(PHASE_WINDOW_GAME, "WorldBossProcess", [sub, [
					int(p["bState"]), int(p["dwRunTimeLeft"]), int(p["dwCooldownTimeLeft"]),
					int(p["dwTotalDamage"]), int(p["dwMinDamage"]),
				]])
				off += stride
		1: # WORLD_BOSS_SUBHEADER_GC_DAMAGE
			var off := 0
			while off + 4 <= body.size():
				_CallPhaseWnd(PHASE_WINDOW_GAME, "WorldBossProcess", [sub, body.decode_u32(off)])
				off += 4
		2: # WORLD_BOSS_SUBHEADER_GC_RANKING
			_CallInstance("CPythonPlayer", "ClearWorldBossRanking")
			var stride := Packet.SizeOf("TPacketWorldBossRanking")
			var off := 0
			while off + stride <= body.size():
				var r := Packet.Decode("TPacketWorldBossRanking", body, off)
				_CallInstance("CPythonPlayer", "AddWorldBossRanking", [{
					"szPlayerName": Packet.CString(r["szPlayerName"]),
					"szGuildName": Packet.CString(r["szGuildName"]),
					"bEmpire": int(r["bEmpire"]),
					"dwRecord": int(r["dwRecord"]),
				}])
				off += stride
			_CallPhaseWnd(PHASE_WINDOW_GAME, "WorldBossProcess", [sub])
	m_bWorldBossRequestInfo = false
	return true


# PythonNetworkStreamPhaseGame.cpp:7439 CPythonNetworkStream::SendWorldBossRequestInfo
func SendWorldBossRequestInfo() -> bool:
	m_bWorldBossRequestInfo = true
	if not SendPacket("TPacketCGWorldBoss", {"bHeader": Packet.HEADER_CG_WORLD_BOSS, "bSubHeader": 0}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:7455 CPythonNetworkStream::SendWorldBossGetReward
func SendWorldBossGetReward() -> bool:
	if not SendPacket("TPacketCGWorldBoss", {"bHeader": Packet.HEADER_CG_WORLD_BOSS, "bSubHeader": 1}):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseGame.cpp:7467 CPythonNetworkStream::SendWorldBossRanking
func SendWorldBossRanking() -> bool:
	if not SendPacket("TPacketCGWorldBoss", {"bHeader": Packet.HEADER_CG_WORLD_BOSS, "bSubHeader": 2}):
		return false
	return SendSequence()


# --- PythonNetworkStreamCommand.cpp -----------------------------------------------------------


# PythonNetworkStreamCommand.cpp:83 CPythonNetworkStream::ClientCommand
func ClientCommand(_c_szCommand: String) -> bool:
	return false


# PythonNetworkStreamCommand.cpp:88 SplitToken
static func _SplitCommandTokens(line: String) -> PackedStringArray:
	var out := PackedStringArray()
	var n := line.length()
	var i := 0
	while i < n:
		while i < n and line[i] == " ":
			i += 1
		if i >= n:
			break
		if line[i] == "\"":
			i += 1
			var end := line.find("\"", i)
			if end < 0:
				return PackedStringArray()
			out.append(line.substr(i, end - i))
			i = end + 1
		else:
			var end := line.find(" ", i)
			if end < 0:
				out.append(line.substr(i))
				break
			out.append(line.substr(i, end - i))
			i = end + 1
	return out


const _EMOTION_COMMANDS := {
	"clap": 58, "cheer1": 59, "cheer2": 60, "dance1": 61, "dance2": 62,
	"dance3": 63, "dance4": 64, "dance5": 65, "dance6": 66,
	"congratulation": 67, "forgive": 68, "angry": 69, "attractive": 70,
	"sad": 71, "shy": 72, "cheerup": 73, "banter": 74, "joy": 75,
	"dig_motion": 57,
	"pushup": 100, "dance7": 101, "exercise": 102, "doze": 103, "selfie": 104,
	"cherging": 105, "nosay": 106, "weather_1": 107, "weather_2": 108,
	"weather_3": 109, "hungry": 110, "siren": 111, "letter": 112, "call": 113,
	"celebration": 114, "alcohol": 115, "busy": 116, "whirl": 117,
}


# PythonNetworkStreamCommand.cpp:132 CPythonNetworkStream::ServerCommand
# Defect fixes (ADR-0008): guard TokenVector bounds for SungMaAttr (<5), BINARY_PopupMessage (<2),
# messenger_auth (<2), combo (<2), setblockmode (<2), cards open (<3), and emotions (<2/<3).
func ServerCommand(c_szCommand: String) -> void:
	if c_szCommand.to_lower() == "consoleenable":
		return
	if m_apoPhaseWnd[PHASE_WINDOW_GAME] != null:
		var handled: Variant = _CallPhaseWndObj(m_apoPhaseWnd[PHASE_WINDOW_GAME], "BINARY_ServerCommand_Run", [c_szCommand])
		if handled:
			return
	elif m_poSerCommandParserWnd != null:
		var handled: Variant = _CallPhaseWndObj(m_poSerCommandParserWnd, "BINARY_ServerCommand_Run", [c_szCommand])
		if handled:
			return
	var tokens := _SplitCommandTokens(c_szCommand)
	if tokens.is_empty():
		return
	var cmd := tokens[0].to_lower()
	if cmd == "quit":
		PostQuitMessage(0)
	elif cmd == "bettingmoney":
		pass
	elif cmd == "gift":
		_CallPhaseWnd(PHASE_WINDOW_GAME, "Gift_Show")
	elif cmd == "binary_popupmessage":
		if tokens.size() >= 2:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_PopupMessage", [tokens[1]])
	elif cmd == "binary_biologistprovidesmaterialsuccesfully":
		_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_BiologistProvidesMaterialSuccesfully")
	elif cmd == "binary_biologistprovidesmaterialfailed":
		_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_BiologistProvidesMaterialFailed")
	elif cmd == "sungmaattr":
		if tokens.size() >= 5:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_SungMaAttr", [
				tokens[1].to_int() & 0xFF, tokens[2].to_int() & 0xFF,
				tokens[3].to_int() & 0xFF, tokens[4].to_int() & 0xFF])
	elif cmd == "cube":
		if tokens.size() < 2:
			return
		match tokens[1]:
			"open":
				if tokens.size() >= 3:
					_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cube_Open", [tokens[2].to_int()])
			"close":
				_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cube_Close")
			"info":
				if tokens.size() == 5:
					_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cube_UpdateInfo",
						[tokens[2].to_int(), tokens[3].to_int(), tokens[4].to_int()])
			"success":
				if tokens.size() == 4:
					_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cube_Succeed",
						[tokens[2].to_int(), tokens[3].to_int()])
			"fail":
				_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cube_Failed")
			"r_list":
				if tokens.size() == 5:
					_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cube_ResultList",
						[tokens[2].to_int(), tokens[4]])
			"m_info":
				if tokens.size() == 5:
					_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cube_MaterialInfo",
						[tokens[2].to_int(), tokens[3].to_int(), tokens[4]])
	elif cmd == "observercount":
		if tokens.size() == 2:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_BettingGuildWar_UpdateObserverCount", [tokens[1].to_int()])
	elif cmd == "observermode":
		if tokens.size() == 2:
			var mode := tokens[1].to_int()
			_CallInstance("CPythonPlayer", "SetObserverMode", [mode != 0])
			_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_BettingGuildWar_SetObserverMode", [mode])
	elif cmd == "observerteaminfo":
		pass
	elif cmd == "cards":
		if tokens.size() < 2:
			return
		match tokens[1]:
			"open":
				if tokens.size() >= 3:
					_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cards_Open", [tokens[2].to_int()])
			"info":
				if tokens.size() == 14:
					var args: Array = []
					for idx in range(2, 14):
						args.append(tokens[idx].to_int())
					_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cards_UpdateInfo", args)
			"finfo":
				if tokens.size() == 9:
					var args: Array = []
					for idx in range(2, 9):
						args.append(tokens[idx].to_int())
					_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cards_FieldUpdateInfo", args)
			"reward":
				if tokens.size() == 9:
					var args: Array = []
					for idx in range(2, 9):
						args.append(tokens[idx].to_int())
					_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cards_PutReward", args)
			"icon":
				if tokens.size() == 2:
					_CallPhaseWnd(PHASE_WINDOW_GAME, "BINARY_Cards_ShowIcon")
	elif cmd == "stonedetect":
		if tokens.size() != 4:
			return
		var vid := tokens[1].to_int()
		var dist := tokens[2].to_int() & 0xFF
		var angle := fmod(540.0 - tokens[3].to_float(), 360.0)
		var inst: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [vid], null)
		if inst == null:
			return
		var pos := Vector3.ZERO
		if inst.has_method("NEW_GetPixelPosition"):
			var out := [Vector3.ZERO]
			inst.call("NEW_GetPixelPosition", out)
			pos = out[0]
		pos.y *= -1.0
		var rot := Vector3(0.0, 0.0, angle)
		var eff_map := {
			0: "d:/ymir work/effect/etc/firecracker/find_out.mse",
			1: "d:/ymir work/effect/etc/compass/appear_small.mse",
			2: "d:/ymir work/effect/etc/compass/appear_middle.mse",
			3: "d:/ymir work/effect/etc/compass/appear_large.mse",
		}
		if eff_map.has(dist):
			var path: String = eff_map[dist]
			_CallInstance("CEffectManager", "RegisterEffect", [path])
			_CallInstance("CEffectManager", "CreateEffect", [path, pos, rot])
	elif cmd == "startstaminaconsume":
		if tokens.size() == 3:
			_CallInstance("CPythonPlayer", "StartStaminaConsume", [tokens[1].to_int(), tokens[2].to_int()])
	elif cmd == "stopstaminaconsume":
		if tokens.size() == 2:
			_CallInstance("CPythonPlayer", "StopStaminaConsume", [tokens[1].to_int()])
	elif cmd == "messenger_auth":
		if tokens.size() >= 2:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "OnMessengerAddFriendQuestion", [tokens[1]])
	elif cmd == "combo":
		if tokens.size() >= 2:
			var flag := tokens[1].to_int()
			_CallInstance("CPythonPlayer", "SetComboSkillFlag", [flag])
			m_bComboSkillFlag = flag != 0
	elif cmd == "setblockmode":
		if tokens.size() >= 2:
			_CallPhaseWnd(PHASE_WINDOW_GAME, "OnBlockMode", [tokens[1].to_int()])
	elif cmd in ["french_kiss", "kiss", "slap"]:
		if tokens.size() < 3:
			return
		var p1: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [tokens[1].to_int()], null)
		var p2: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [tokens[2].to_int()], null)
		if p1 != null and p2 != null:
			var m1 := 52 if cmd == "french_kiss" else (51 if cmd == "kiss" else 53)
			var m2 := 54 if cmd == "slap" else m1
			_CallMember(p1, "CInstanceBase", "ActDualEmotion", [p2, m1, m2])
	elif _EMOTION_COMMANDS.has(cmd):
		if tokens.size() >= 2:
			var inst: Variant = _CallInstance("CPythonCharacterManager", "GetInstancePtr", [tokens[1].to_int()], null)
			if inst != null:
				_CallMember(inst, "CInstanceBase", "ActEmotion", [_EMOTION_COMMANDS[cmd]])


func _CallPhaseWndObj(wnd: Variant, method: String, args: Array = []) -> Variant:
	if wnd is WeakRef:
		wnd = (wnd as WeakRef).get_ref()
	if wnd == null:
		return null
	if wnd is Object and (wnd as Object).has_method(method):
		return (wnd as Object).callv(method, args)
	return null
