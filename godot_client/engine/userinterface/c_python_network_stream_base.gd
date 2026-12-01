## Port of CPythonNetworkStream (source/UserInterface/PythonNetworkStream.cpp and .h), the base of
## the class: the phase machine, header table and record helpers, the intro phases
## (PythonNetworkStreamPhaseHandShake.cpp, PhaseLogin.cpp, PhaseSelect.cpp, PhaseLoading.cpp,
## PhaseOffline.cpp), PythonNetworkStreamEvent.cpp, and the parts of
## PythonNetworkStreamPhaseGame.cpp that the phase machine and the actor and item files need.
##
## The class is split by .cpp file into an inheritance chain whose leaf is `CPythonNetworkStream`
## (c_python_network_stream.gd): this base, then PhaseGameActor.cpp
## (c_python_network_stream_phase_game_actor.gd), PhaseGameItem.cpp
## (c_python_network_stream_phase_game_item.gd), PhaseGame.cpp
## (c_python_network_stream_phase_game.gd). A function of a later file that this base calls (the
## loading phase's game records, GamePhase, __LeaveGamePhase, Warp, SendChatPacket) goes through
## `_CallGame`, which finds it on the object at run time.
##
## Calls into classes other ports own (CPythonPlayer, CEterPackManager, CNetworkActorManager,
## CGuildMarkDownloader, ...) go through `_CallInstance` by their C++ names, which records a
## call whose port does not exist yet in `s_kMissingCalls` instead of failing. A C++ reference
## or pointer out-parameter is passed as an Array the callee writes into (`[x, y]` for
## `LONG& rX, LONG& rY`). A test registers a recording double for a class in
## `s_kInstanceDoubles`, which `_CallInstance`, `_CallFree` and `_NewObject` consult first.
extends CNetworkStream

# PythonNetworkStream.h:33 the ERROR_* enum.
const ERROR_NONE := 0
const ERROR_UNKNOWN := 1
const ERROR_CONNECT_MARK_SERVER := 2
const ERROR_LOAD_MARK := 3
const ERROR_MARK_WIDTH := 4
const ERROR_MARK_HEIGHT := 5
const ERROR_MARK_UPLOAD_NEED_RECONNECT := 6
const ERROR_MARK_CHECK_NEED_RECONNECT := 7

# PythonNetworkStream.h:48 ACCOUNT_CHARACTER_SLOT_*.
const ACCOUNT_CHARACTER_SLOT_ID := 0
const ACCOUNT_CHARACTER_SLOT_NAME := 1
const ACCOUNT_CHARACTER_SLOT_RACE := 2
const ACCOUNT_CHARACTER_SLOT_LEVEL := 3
const ACCOUNT_CHARACTER_SLOT_STR := 4
const ACCOUNT_CHARACTER_SLOT_DEX := 5
const ACCOUNT_CHARACTER_SLOT_HTH := 6
const ACCOUNT_CHARACTER_SLOT_INT := 7
const ACCOUNT_CHARACTER_SLOT_PLAYTIME := 8
const ACCOUNT_CHARACTER_SLOT_FORM := 9
const ACCOUNT_CHARACTER_SLOT_ADDR := 10
const ACCOUNT_CHARACTER_SLOT_PORT := 11
const ACCOUNT_CHARACTER_SLOT_GUILD_ID := 12
const ACCOUNT_CHARACTER_SLOT_GUILD_NAME := 13
const ACCOUNT_CHARACTER_SLOT_CHANGE_NAME_FLAG := 14
const ACCOUNT_CHARACTER_SLOT_HAIR := 15
const ACCOUNT_CHARACTER_SLOT_SASH := 16
const ACCOUNT_CHARACTER_SLOT_CONQUEROR_LEVEL := 17
const ACCOUNT_CHARACTER_SLOT_SUNGMA_STR := 18
const ACCOUNT_CHARACTER_SLOT_SUNGMA_HP := 19
const ACCOUNT_CHARACTER_SLOT_SUNGMA_MOVE := 20
const ACCOUNT_CHARACTER_SLOT_SUNGMA_IMMUNE := 21

# PythonNetworkStream.h:81 PHASE_WINDOW_*.
const PHASE_WINDOW_LOGO := 0
const PHASE_WINDOW_LOGIN := 1
const PHASE_WINDOW_SELECT := 2
const PHASE_WINDOW_CREATE := 3
const PHASE_WINDOW_LOAD := 4
const PHASE_WINDOW_GAME := 5
const PHASE_WINDOW_EMPIRE := 6
const PHASE_WINDOW_NUM := 7

# StdAfx.h EPointTypes, the ones the loading phase copies into the select slot.
const POINT_LEVEL := 1
const POINT_ST := 12
const POINT_HT := 13
const POINT_DX := 14
const POINT_IQ := 15
const POINT_SUNGMA_STR := 169
const POINT_SUNGMA_HP := 170
const POINT_SUNGMA_MOVE := 171
const POINT_SUNGMA_IMMUNE := 172
const POINT_CONQUEROR_LEVEL := 173

# GameType.h EChrEquipPart (ENABLE_SASH_SYSTEM, ENABLE_AURA_SYSTEM).
const CHR_EQUIPPART_ARMOR := 0
const CHR_EQUIPPART_WEAPON := 1
const CHR_EQUIPPART_HAIR := 3
const CHR_EQUIPPART_SASH := 4
const CHR_EQUIPPART_AURA := 5

# Locale.cpp:291 the europe Locale's __SECURITY_KEY_STRING__, which LocaleService_GetSecurityKey
# (Locale.cpp:184) returns; LocaleService has no port of that function yet.
const SECURITY_KEY_STRING_EUROPE := "1234abcd5678efgh"
# PythonNetworkStreamPhaseGame.cpp:4766 the timestamp the europe client version carries.
const CLIENT_VERSION_TIMESTAMP := "1215955205"

# PythonNetworkStream.cpp:20 CMainPacketHeaderMap: [header, sizeof, isDynamicSizePacket].
# Sizes are the client's own (MSVC, pack(1)). `time_t` is 4 bytes: UserInterface/StdAfx.h:13
# defines _USE_32BIT_TIME_T for MSVC 2005 and later, so TPacketGCTime is 5, as the server sends it.
const MAIN_PACKET_HEADER_MAP := [
	[Packet.HEADER_GC_EMPIRE, 2, false], # PythonNetworkStream.cpp:34 TPacketGCEmpire
	[Packet.HEADER_GC_WARP, 15, false], # PythonNetworkStream.cpp:35 TPacketGCWarp
	[Packet.HEADER_GC_SKILL_COOLTIME_END, 2, false], # PythonNetworkStream.cpp:36 TPacketGCSkillCoolTimeEnd
	[Packet.HEADER_GC_QUEST_INFO, 8, true], # PythonNetworkStream.cpp:37 TPacketGCQuestInfo
	[Packet.HEADER_GC_REQUEST_MAKE_GUILD, 1, false], # PythonNetworkStream.cpp:38 TPacketGCBlank
	[Packet.HEADER_GC_PVP, 10, false], # PythonNetworkStream.cpp:39 TPacketGCPVP
	[Packet.HEADER_GC_DUEL_START, 3, true], # PythonNetworkStream.cpp:40 TPacketGCDuelStart
	[Packet.HEADER_GC_CHARACTER_ADD, 35, false], # PythonNetworkStream.cpp:41 TPacketGCCharacterAdd
	[Packet.HEADER_GC_CHAR_ADDITIONAL_INFO, 70, false], # PythonNetworkStream.cpp:42 TPacketGCCharacterAdditionalInfo
	[Packet.HEADER_GC_CHARACTER_ADD2, 85, false], # PythonNetworkStream.cpp:43 TPacketGCCharacterAdd2
	[Packet.HEADER_GC_CHARACTER_UPDATE, 55, false], # PythonNetworkStream.cpp:44 TPacketGCCharacterUpdate
	[Packet.HEADER_GC_CHARACTER_UPDATE2, 44, false], # PythonNetworkStream.cpp:45 TPacketGCCharacterUpdate2
	[Packet.HEADER_GC_CHARACTER_DEL, 5, false], # PythonNetworkStream.cpp:46 TPacketGCCharacterDelete
	[Packet.HEADER_GC_CHARACTER_MOVE, 24, false], # PythonNetworkStream.cpp:47 TPacketGCMove
	[Packet.HEADER_GC_CHAT, 10, true], # PythonNetworkStream.cpp:48 TPacketGCChat
	[Packet.HEADER_GC_SYNC_POSITION, 3, true], # PythonNetworkStream.cpp:49 TPacketGCC2C
	[Packet.HEADER_GC_LOGIN_SUCCESS3, 270, false], # PythonNetworkStream.cpp:50 TPacketGCLoginSuccess3
	[Packet.HEADER_GC_LOGIN_SUCCESS4, 357, false], # PythonNetworkStream.cpp:51 TPacketGCLoginSuccess4
	[Packet.HEADER_GC_LOGIN_FAILURE, 10, false], # PythonNetworkStream.cpp:52 TPacketGCLoginFailure
	[Packet.HEADER_GC_AURA, 4, true], # PythonNetworkStream.cpp:53 TPacketGCAura
	[Packet.HEADER_GC_PICKUP_ITEM_SC, 9, false], # PythonNetworkStream.cpp:54 TPacketGCPickupItemSC
	[Packet.HEADER_GC_PREMIUM_PLAYERS, 28, false], # PythonNetworkStream.cpp:55 TPacketGCPremiumPlayers
	[Packet.HEADER_GC_BIOLOGIST, 115, false], # PythonNetworkStream.cpp:56 TPacketGCBiologist
	[Packet.HEADER_GC_PRIVATE_SHOP, 4, true], # PythonNetworkStream.cpp:57 TPacketGCPrivateShop
	[Packet.HEADER_GC_PLAYER_CREATE_SUCCESS, 72, false], # PythonNetworkStream.cpp:59 TPacketGCPlayerCreateSuccess
	[Packet.HEADER_GC_PLAYER_CREATE_FAILURE, 2, false], # PythonNetworkStream.cpp:60 TPacketGCCreateFailure
	[Packet.HEADER_GC_PLAYER_DELETE_SUCCESS, 1, false], # PythonNetworkStream.cpp:61 TPacketGCBlank
	[Packet.HEADER_GC_PLAYER_DELETE_WRONG_SOCIAL_ID, 1, false], # PythonNetworkStream.cpp:62 TPacketGCBlank
	[Packet.HEADER_GC_STUN, 5, false], # PythonNetworkStream.cpp:63 TPacketGCStun
	[Packet.HEADER_GC_DEAD, 5, false], # PythonNetworkStream.cpp:64 TPacketGCDead
	[Packet.HEADER_GC_MAIN_CHARACTER, 45, false], # PythonNetworkStream.cpp:65 TPacketGCMainCharacter
	[Packet.HEADER_GC_MAIN_CHARACTER2_EMPIRE, 46, false], # PythonNetworkStream.cpp:66 TPacketGCMainCharacter2_EMPIRE
	[Packet.HEADER_GC_MAIN_CHARACTER3_BGM, 71, false], # PythonNetworkStream.cpp:67 TPacketGCMainCharacter3_BGM
	[Packet.HEADER_GC_MAIN_CHARACTER4_BGM_VOL, 75, false], # PythonNetworkStream.cpp:68 TPacketGCMainCharacter4_BGM_VOL
	[Packet.HEADER_GC_PLAYER_POINTS, 2041, false], # PythonNetworkStream.cpp:69 TPacketGCPoints
	[Packet.HEADER_GC_PLAYER_POINT_CHANGE, 25, false], # PythonNetworkStream.cpp:70 TPacketGCPointChange
	[Packet.HEADER_GC_ITEM_SET, 62, false], # PythonNetworkStream.cpp:71 TPacketGCItemSet
	[Packet.HEADER_GC_ITEM_SET2, 72, false], # PythonNetworkStream.cpp:72 TPacketGCItemSet2
	[Packet.HEADER_GC_ITEM_USE, 16, false], # PythonNetworkStream.cpp:73 TPacketGCItemUse
	[Packet.HEADER_GC_ITEM_UPDATE, 59, false], # PythonNetworkStream.cpp:74 TPacketGCItemUpdate
	[Packet.HEADER_GC_ITEM_GROUND_ADD, 21, false], # PythonNetworkStream.cpp:75 TPacketGCItemGroundAdd
	[Packet.HEADER_GC_ITEM_GROUND_DEL, 5, false], # PythonNetworkStream.cpp:76 TPacketGCItemGroundDel
	[Packet.HEADER_GC_ITEM_OWNERSHIP, 30, false], # PythonNetworkStream.cpp:77 TPacketGCItemOwnership
	[Packet.HEADER_GC_QUICKSLOT_ADD, 4, false], # PythonNetworkStream.cpp:78 TPacketGCQuickSlotAdd
	[Packet.HEADER_GC_QUICKSLOT_DEL, 2, false], # PythonNetworkStream.cpp:79 TPacketGCQuickSlotDel
	[Packet.HEADER_GC_QUICKSLOT_SWAP, 3, false], # PythonNetworkStream.cpp:80 TPacketGCQuickSlotSwap
	[Packet.HEADER_GC_WHISPER, 30, false], # PythonNetworkStream.cpp:81 TPacketGCWhisper
	[Packet.HEADER_GC_CHARACTER_POSITION, 6, false], # PythonNetworkStream.cpp:82 TPacketGCPosition
	[Packet.HEADER_GC_MOTION, 11, false], # PythonNetworkStream.cpp:83 TPacketGCMotion
	[Packet.HEADER_GC_SHOP, 4, true], # PythonNetworkStream.cpp:84 TPacketGCShop
	[Packet.HEADER_GC_SHOP_SIGN, 38, false], # PythonNetworkStream.cpp:85 TPacketGCShopSign
	[Packet.HEADER_GC_EXCHANGE, 74, false], # PythonNetworkStream.cpp:86 TPacketGCExchange
	[Packet.HEADER_GC_PING, 1, false], # PythonNetworkStream.cpp:87 TPacketGCPing
	[Packet.HEADER_GC_SCRIPT, 6, true], # PythonNetworkStream.cpp:88 TPacketGCScript
	[Packet.HEADER_GC_QUEST_CONFIRM, 74, false], # PythonNetworkStream.cpp:89 TPacketGCQuestConfirm
	[Packet.HEADER_GC_TARGET, 32, false], # PythonNetworkStream.cpp:90 TPacketGCTarget
	[Packet.HEADER_GC_TARGET_INFO, 19, false], # PythonNetworkStream.cpp:91 TPacketGCTargetInfo
	[Packet.HEADER_GC_DS_PLUS_CHANGE_ATTR_OPEN, 1, false], # PythonNetworkStream.cpp:92 TPacketGCOpenDragonSoulChangeAttr
	[Packet.HEADER_GC_DS_PLUS_CHANGE_ATTR_RESULT, 2, false], # PythonNetworkStream.cpp:93 TPacketGCDragonSoulChangeAttrResult
	[Packet.HEADER_GC_MOUNT, 18, false], # PythonNetworkStream.cpp:94 TPacketGCMount
	[Packet.HEADER_GC_CHANGE_SPEED, 7, false], # PythonNetworkStream.cpp:95 TPacketGCChangeSpeed
	[Packet.HEADER_GC_HANDSHAKE, 13, false], # PythonNetworkStream.cpp:96 TPacketGCHandshake
	[Packet.HEADER_GC_HANDSHAKE_OK, 1, false], # PythonNetworkStream.cpp:97 TPacketGCBlank
	[Packet.HEADER_GC_BINDUDP, 7, false], # PythonNetworkStream.cpp:98 TPacketGCBindUDP
	[Packet.HEADER_GC_OWNERSHIP, 9, false], # PythonNetworkStream.cpp:99 TPacketGCOwnership
	[Packet.HEADER_GC_CREATE_FLY, 10, false], # PythonNetworkStream.cpp:100 TPacketGCCreateFly
	[Packet.HEADER_GC_ADD_FLY_TARGETING, 17, false], # PythonNetworkStream.cpp:101 TPacketGCFlyTargeting
	[Packet.HEADER_GC_FLY_TARGETING, 17, false], # PythonNetworkStream.cpp:102 TPacketGCFlyTargeting
	[Packet.HEADER_GC_PHASE, 2, false], # PythonNetworkStream.cpp:103 TPacketGCPhase
	[Packet.HEADER_GC_SKILL_LEVEL, 256, false], # PythonNetworkStream.cpp:104 TPacketGCSkillLevel
	[Packet.HEADER_GC_SKILL_LEVEL_NEW, 1531, false], # PythonNetworkStream.cpp:105 TPacketGCSkillLevelNew (_USE_32BIT_TIME_T)
	[Packet.HEADER_GC_MESSENGER, 4, true], # PythonNetworkStream.cpp:106 TPacketGCMessenger
	[Packet.HEADER_GC_GUILD, 4, true], # PythonNetworkStream.cpp:107 TPacketGCGuild
	[Packet.HEADER_GC_PARTY_INVITE, 5, false], # PythonNetworkStream.cpp:108 TPacketGCPartyInvite
	[Packet.HEADER_GC_PARTY_ADD, 30, false], # PythonNetworkStream.cpp:109 TPacketGCPartyAdd
	[Packet.HEADER_GC_PARTY_UPDATE, 21, false], # PythonNetworkStream.cpp:110 TPacketGCPartyUpdate
	[Packet.HEADER_GC_PARTY_REMOVE, 5, false], # PythonNetworkStream.cpp:111 TPacketGCPartyRemove
	[Packet.HEADER_GC_PARTY_LINK, 9, false], # PythonNetworkStream.cpp:112 TPacketGCPartyLink
	[Packet.HEADER_GC_PARTY_UNLINK, 9, false], # PythonNetworkStream.cpp:113 TPacketGCPartyUnlink
	[Packet.HEADER_GC_PARTY_PARAMETER, 2, false], # PythonNetworkStream.cpp:114 TPacketGCPartyParameter
	[Packet.HEADER_GC_SAFEBOX_SET, 62, false], # PythonNetworkStream.cpp:115 TPacketGCItemSet
	[Packet.HEADER_GC_SAFEBOX_DEL, 5, false], # PythonNetworkStream.cpp:116 TPacketGCItemDel
	[Packet.HEADER_GC_SAFEBOX_WRONG_PASSWORD, 1, false], # PythonNetworkStream.cpp:117 TPacketGCSafeboxWrongPassword
	[Packet.HEADER_GC_SAFEBOX_SIZE, 2, false], # PythonNetworkStream.cpp:118 TPacketGCSafeboxSize
	[Packet.HEADER_GC_SAFEBOX_MONEY_CHANGE, 5, false], # PythonNetworkStream.cpp:119 TPacketGCSafeboxMoneyChange
	[Packet.HEADER_GC_FISHING, 7, false], # PythonNetworkStream.cpp:120 TPacketGCFishing
	[Packet.HEADER_GC_DUNGEON, 4, true], # PythonNetworkStream.cpp:121 TPacketGCDungeon
	[Packet.HEADER_GC_TIME, 5, false], # PythonNetworkStream.cpp:122 TPacketGCTime
	[Packet.HEADER_GC_WALK_MODE, 6, false], # PythonNetworkStream.cpp:123 TPacketGCWalkMode
	[Packet.HEADER_GC_CHANGE_SKILL_GROUP, 2, false], # PythonNetworkStream.cpp:124 TPacketGCChangeSkillGroup
	[Packet.HEADER_GC_REFINE_INFORMATION, 59, false], # PythonNetworkStream.cpp:125 TPacketGCRefineInformation
	[Packet.HEADER_GC_REFINE_INFORMATION_NEW, 60, false], # PythonNetworkStream.cpp:126 TPacketGCRefineInformationNew
	[Packet.HEADER_GC_SEPCIAL_EFFECT, 6, false], # PythonNetworkStream.cpp:127 TPacketGCSpecialEffect
	[Packet.HEADER_GC_NPC_POSITION, 5, true], # PythonNetworkStream.cpp:128 TPacketGCNPCPosition
	[Packet.HEADER_GC_CHANGE_NAME, 30, false], # PythonNetworkStream.cpp:129 TPacketGCChangeName
	[Packet.HEADER_GC_LOGIN_KEY, 5, false], # PythonNetworkStream.cpp:130 TPacketGCLoginKey
	[Packet.HEADER_GC_AUTH_SUCCESS, 6, false], # PythonNetworkStream.cpp:131 TPacketGCAuthSuccess
	[Packet.HEADER_GC_CHANNEL, 2, false], # PythonNetworkStream.cpp:132 TPacketGCChannel
	[Packet.HEADER_GC_VIEW_EQUIP, 1303, false], # PythonNetworkStream.cpp:133 TPacketGCViewEquip
	[Packet.HEADER_GC_LAND_LIST, 3, true], # PythonNetworkStream.cpp:134 TPacketGCLandList
	[Packet.HEADER_GC_TARGET_UPDATE, 13, false], # PythonNetworkStream.cpp:135 TPacketGCTargetUpdate
	[Packet.HEADER_GC_TARGET_DELETE, 5, false], # PythonNetworkStream.cpp:136 TPacketGCTargetDelete
	[Packet.HEADER_GC_TARGET_CREATE_NEW, 43, false], # PythonNetworkStream.cpp:137 TPacketGCTargetCreateNew
	[Packet.HEADER_GC_AFFECT_ADD, 22, false], # PythonNetworkStream.cpp:138 TPacketGCAffectAdd
	[Packet.HEADER_GC_AFFECT_REMOVE, 6, false], # PythonNetworkStream.cpp:139 TPacketGCAffectRemove
	[Packet.HEADER_GC_MALL_OPEN, 2, false], # PythonNetworkStream.cpp:140 TPacketGCMallOpen
	[Packet.HEADER_GC_MALL_SET, 62, false], # PythonNetworkStream.cpp:141 TPacketGCItemSet
	[Packet.HEADER_GC_MALL_DEL, 5, false], # PythonNetworkStream.cpp:142 TPacketGCItemDel
	[Packet.HEADER_GC_LOVER_INFO, 27, false], # PythonNetworkStream.cpp:143 TPacketGCLoverInfo
	[Packet.HEADER_GC_LOVE_POINT_UPDATE, 2, false], # PythonNetworkStream.cpp:144 TPacketGCLovePointUpdate
	[Packet.HEADER_GC_DIG_MOTION, 10, false], # PythonNetworkStream.cpp:145 TPacketGCDigMotion
	[Packet.HEADER_GC_DAMAGE_INFO, 10, false], # PythonNetworkStream.cpp:146 TPacketGCDamageInfo
	[Packet.HEADER_GC_HYBRIDCRYPT_KEYS, 11, true], # PythonNetworkStream.cpp:147 TPacketGCHybridCryptKeys
	[Packet.HEADER_GC_HYBRIDCRYPT_SDB, 11, true], # PythonNetworkStream.cpp:148 TPacketGCHybridSDB
	[Packet.HEADER_GC_SPECIFIC_EFFECT, 133, false], # PythonNetworkStream.cpp:149 TPacketGCSpecificEffect
	[Packet.HEADER_GC_DRAGON_SOUL_REFINE, 5, false], # PythonNetworkStream.cpp:150 TPacketGCDragonSoulRefine
	[Packet.HEADER_GC_AUTO_SHAMAN_SKILL, 10, false], # PythonNetworkStream.cpp:151 TPacketGCShamanUseSkill
	[Packet.HEADER_GC_EVENT_INFO, 3, true], # PythonNetworkStream.cpp:152 TPacketGCEventInfo
	[Packet.HEADER_GC_EVENT_RELOAD, 1, false], # PythonNetworkStream.cpp:153 TPacketGCEventReload
	[Packet.HEADER_GC_EVENT_KW_SCORE, 7, false], # PythonNetworkStream.cpp:154 TPacketGCEventKWScore
	[Packet.HEADER_GC_SWITCHBOT, 7, true], # PythonNetworkStream.cpp:155 TPacketGCSwitchbot
	[Packet.HEADER_GC_REQUEST_CHANGE_LANGUAGE, 2, false], # PythonNetworkStream.cpp:156 TPacketChangeLanguage
	[Packet.HEADER_GC_WHISPER_DETAILS, 27, false], # PythonNetworkStream.cpp:157 TPacketGCWhisperDetails
	[Packet.HEADER_GC_DAILY_GIFT, 111, false], # PythonNetworkStream.cpp:158 TPacketGCDailyGift
	[Packet.HEADER_GC_FISH_EVENT_INFO, 10, false], # PythonNetworkStream.cpp:159 TPacketGCFishEventInfo
	[Packet.HEADER_GC_UNK_213, 2, false], # PythonNetworkStream.cpp:160 TPacketGCUnk213
	[Packet.HEADER_GC_SASH, 23, false], # PythonNetworkStream.cpp:161 TPacketSash
	[Packet.HEADER_GC_CL, 10, false], # PythonNetworkStream.cpp:162 TPacketChangeLook
	[Packet.HEADER_GC_CUBE_RENEWAL, 171, false], # PythonNetworkStream.cpp:163 TPacketGCCubeRenewalReceive
	[Packet.HEADER_GC_CHARACTER_GOLD, 9, false], # PythonNetworkStream.cpp:164 TPacketGCGold
	[Packet.HEADER_GC_CHARACTER_GOLD_CHANGE, 24, false], # PythonNetworkStream.cpp:165 TPacketGCGoldChange
	[Packet.HEADER_GC_REFINE_ELEMENT, 6, false], # PythonNetworkStream.cpp:166 TPacketGCRefineElement
	[Packet.HEADER_GC_ENTITY, 3, true], # PythonNetworkStream.cpp:167 TPacketGCEntity
	[Packet.HEADER_GC_WORLD_BOSS, 4, true], # PythonNetworkStream.cpp:168 TPacketGCWorldBoss
	[Packet.HEADER_GC_BATTLE_PASS, 9, true], # PythonNetworkStream.cpp:58 TPacketBattlePass
]

## Calls into ports that do not exist yet, by C++ name, with their count.
static var s_kMissingCalls := {}
## PostQuitMessage(0) on an unknown header. A test replaces it to keep the tree running.
static var s_cbPostQuitMessage := Callable()

static var s_kGlobalClassPath := {}
## Test seam: a recording double per C++ class name, consulted before the class's port.
static var s_kInstanceDoubles := {}

# PythonNetworkStream.cpp:14 gs_nextDownloadMarkTime (MARK_BUG_FIX).
static var gs_nextDownloadMarkTime := 0
# PythonNetworkStream.cpp:172 g_iLastPacket.
static var g_iLastPacket := [0, 0]
# Test hook (not a port): every header CheckPacket has accepted since the last
# clear. g_iLastPacket's two slots race bursty followers (a death burst evicts
# GC_EVENT_KW_SCORE before a 350ms poll notices it); this list never evicts.
static var g_seenPackets: Array = []
# PythonNetworkStreamPhaseLoading.cpp:304 gs_fieldMusic_fileName, :305 gs_fieldMusic_volume.
static var gs_fieldMusic_fileName := ""
static var gs_fieldMusic_volume := 1.0 / 5.0 * 0.1

var m_rokNetActorMgr: Object = null
var m_akSimplePlayerInfo: Array = []
var m_adwGuildID: Array = [0, 0, 0, 0]
var m_astrGuildName: Array = ["", "", "", ""]
var m_kMarkAuth := {"m_kNetAddr": ["", 0], "m_dwHandle": 0, "m_dwRandomKey": 0}
var m_kDirectEnterMode := {"m_isSet": false, "m_dwChrSlotIndex": 0}
var m_kBettingGuildWar := {"m_dwBettingMoney": 0, "m_dwObserverCount": 0}
var m_kServerTimeSync := {"m_dwChangeServerTime": 0, "m_dwChangeClientTime": 0}
var m_HandshakeData := {}

var m_phaseProcessFunc := Callable()
var m_phaseLeaveFunc := Callable()
var m_strPhase := "OffLine"
var m_dwChangingPhaseTime := 0

var m_dwEmpireID := 0
var m_dwGuildID := 0
var m_dwMainActorVID := 0
var m_dwMainActorRace := 0
var m_dwMainActorEmpire := 0
var m_dwMainActorSkillGroup := 0
var m_poHandler: Variant = null
var m_apoPhaseWnd: Array = []
var m_poSerCommandParserWnd: Variant = null
var m_dwLastGamePingTime := 0
var m_dwLoginKey := 0
var m_isWaitLoginKey := false
var m_isStartGame := false
var m_isGameOnline := false
var m_isEnableChatInsultFilter := false
var m_bComboSkillFlag := false
var m_dwSelectedCharacterIndex := 0
var m_stID := ""
var m_stPassword := ""
var m_bLanguage := 0
var m_bChannelNumber := 0
var m_iMapIndex := 0
var m_bWorldBossRequestInfo := false
var m_bAlreadyLoaded := false
var m_kInsultChecker: Object = null
var m_aTextConvTable: Array = [{}, {}, {}]

# PythonNetworkStreamPhaseGame.cpp:900 the flags __InitializeGamePhase resets.
var m_isRefreshStatus := false
var m_isRefreshCharacterWnd := false
var m_isRefreshEquipmentWnd := false
var m_isRefreshInventoryWnd := false
var m_isRefreshExchangeWnd := false
var m_isRefreshSkillWnd := false
var m_isRefreshSafeboxWnd := false
var m_isRefreshMallWnd := false
var m_isRefreshMessengerWnd := false
var m_isRefreshGuildWndInfoPage := false
var m_isRefreshGuildWndBoardPage := false
var m_isRefreshGuildWndMemberPage := false
var m_isRefreshGuildWndMemberPageGradeComboBox := false
var m_isRefreshGuildWndSkillPage := false
var m_isRefreshGuildWndGradePage := false
var m_EmoticonStringVector: Array = []
var m_pInstTarget: Object = null

var s_packetHeaderMap := {}


static func _ZeroSimplePlayer() -> Dictionary:
	var zero := PackedByteArray()
	zero.resize(Packet.SizeOf("TSimplePlayerInformation"))
	return Packet.Decode("TSimplePlayerInformation", zero)


# --- Bridges to other ports -------------------------------------------------------------------


static func _GlobalClass(c_szClass: String) -> Script:
	if s_kGlobalClassPath.is_empty():
		for entry: Dictionary in ProjectSettings.get_global_class_list():
			s_kGlobalClassPath[String(entry["class"])] = String(entry["path"])
	if not s_kGlobalClassPath.has(c_szClass):
		return null
	return load(s_kGlobalClassPath[c_szClass]) as Script


static func _HasScriptMethod(script: Script, c_szMethod: String) -> bool:
	for method: Dictionary in script.get_script_method_list():
		if String(method["name"]) == c_szMethod:
			return true
	return false


static func _NoteMissing(c_szName: String) -> void:
	s_kMissingCalls[c_szName] = int(s_kMissingCalls.get(c_szName, 0)) + 1


## `c_szClass::Instance().c_szMethod(args)` when that port exists, else `iDefault`.
static func _CallInstance(c_szClass: String, c_szMethod: String, args: Array = [],
		iDefault: Variant = null) -> Variant:
	if s_kInstanceDoubles.has(c_szClass):
		var double: Object = s_kInstanceDoubles[c_szClass]
		if double.has_method(c_szMethod):
			var res: Variant = double.callv(c_szMethod, args)
			return iDefault if res == null else res
		_NoteMissing("%s::%s" % [c_szClass, c_szMethod])
		return iDefault
	var script := _GlobalClass(c_szClass)
	if script != null and _HasScriptMethod(script, "Instance"):
		var inst: Object = script.call("Instance")
		if inst != null and inst.has_method(c_szMethod):
			var res: Variant = inst.callv(c_szMethod, args)
			return iDefault if res == null else res
	return iDefault


## A free function of the original (`c_szFunc(args)`), ported as a static function of the
## class `c_szClass`, when that port exists, else `iDefault`.
static func _CallFree(c_szClass: String, c_szFunc: String, args: Array = [],
		iDefault: Variant = null) -> Variant:
	if s_kInstanceDoubles.has(c_szClass):
		var double: Object = s_kInstanceDoubles[c_szClass]
		if double.has_method(c_szFunc):
			var res: Variant = double.callv(c_szFunc, args)
			return iDefault if res == null else res
		_NoteMissing(c_szFunc)
		return iDefault
	var script := _GlobalClass(c_szClass)
	if script != null and _HasScriptMethod(script, c_szFunc):
		var res: Variant = script.callv(c_szFunc, args)
		return iDefault if res == null else res
	return iDefault


## `new c_szClass` when that port exists.
static func _NewObject(c_szClass: String) -> Object:
	if s_kInstanceDoubles.has(c_szClass):
		return s_kInstanceDoubles[c_szClass]
	var script := _GlobalClass(c_szClass)
	if script == null:
		_NoteMissing("new %s" % c_szClass)
		return null
	return script.new()


## A method of a member object (`m_rokNetActorMgr->Update()`), recorded when it is missing.
static func _CallMember(obj: Object, c_szClass: String, c_szMethod: String, args: Array = [],
		iDefault: Variant = null) -> Variant:
	if obj != null and obj.has_method(c_szMethod):
		var res: Variant = obj.callv(c_szMethod, args)
		return iDefault if res == null else res
	return iDefault


## A method of this class that the game-phase port provides. Without it the record at the head
## of the buffer is consumed at its header-table size, so the stream stays in step.
func _CallGame(c_szMethod: String, args: Array = []) -> Variant:
	if has_method(c_szMethod):
		return callv(c_szMethod, args)
	_NoteMissing("CPythonNetworkStream::%s" % c_szMethod)
	if c_szMethod.begins_with("Recv") or c_szMethod == "GamePhase":
		return __SkipRecordForMissingGamePort()
	return null


func __SkipRecordForMissingGamePort() -> bool:
	var header := PeekBytes(1)
	if header.is_empty():
		return false
	var packetType: Variant = s_packetHeaderMap.get(int(header[0]))
	if packetType == null:
		return false
	if bool(packetType[1]):
		var dyn := PeekPacket("TDynamicSizePacketHeader")
		if dyn.is_empty():
			return false
		return Recv(int(dyn["size"]))
	return Recv(int(packetType[0]))


# EterBase/Timer.cpp ELTimer_GetMSec: the port of EterBase's timer when it exists, else the
# engine's millisecond clock (timeGetTime's counterpart).
static func ELTimer_GetMSec() -> int:
	var script := _GlobalClass("ELTimer")
	if script != null and _HasScriptMethod(script, "ELTimer_GetMSec"):
		return int(script.call("ELTimer_GetMSec"))
	return Time.get_ticks_msec() & 0xFFFFFFFF


# EterBase/Timer.cpp ELTimer_SetServerMSec.
static func ELTimer_SetServerMSec(dwServerMSec: int) -> void:
	_CallFree("ELTimer", "ELTimer_SetServerMSec", [dwServerMSec & 0xFFFFFFFF])


# PostQuitMessage(0).
static func PostQuitMessage(iExitCode: int) -> void:
	if s_cbPostQuitMessage.is_valid():
		s_cbPostQuitMessage.call(iExitCode)
		return
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		tree.quit(iExitCode)


static func _Handler(poHandler: Variant) -> Variant:
	if poHandler == null or (poHandler is int and int(poHandler) == 0):
		return null
	if poHandler is WeakRef:
		return poHandler
	if poHandler is Object:
		return weakref(poHandler)
	return null


# PyCallClassMemberFunc(m_apoPhaseWnd[ePhaseWnd], ...).
func _CallPhaseWnd(ePhaseWnd: int, c_szFunc: String, args: Array = []) -> void:
	CWindow.CallHandler(m_apoPhaseWnd[ePhaseWnd], c_szFunc, args)


# --- PythonNetworkStream.cpp ------------------------------------------------------------------


# PythonNetworkStream.cpp:174 CPythonNetworkStream::ExitApplication
func ExitApplication() -> void:
	if __IsNotPing():
		AbsoluteExitApplication()
	else:
		_CallGame("SendChatPacket", ["/quit"])


# PythonNetworkStream.cpp:186 CPythonNetworkStream::ExitGame
func ExitGame() -> void:
	if __IsNotPing():
		LogOutGame()
	else:
		_CallGame("SendChatPacket", ["/phase_select"])


# PythonNetworkStream.cpp:199 CPythonNetworkStream::LogOutGame
func LogOutGame() -> void:
	if __IsNotPing():
		AbsoluteExitGame()
	else:
		_CallGame("SendChatPacket", ["/logout"])


# PythonNetworkStream.cpp:211 CPythonNetworkStream::AbsoluteExitGame
func AbsoluteExitGame() -> void:
	if not IsOnline():
		return
	OnRemoteDisconnect()
	Disconnect()


# PythonNetworkStream.cpp:220 CPythonNetworkStream::AbsoluteExitApplication
func AbsoluteExitApplication() -> void:
	PostQuitMessage(0)


# PythonNetworkStream.cpp:225 CPythonNetworkStream::__IsNotPing
func __IsNotPing() -> bool:
	return false


# PythonNetworkStream.cpp:231 CPythonNetworkStream::GetGuildID
func GetGuildID() -> int:
	return m_dwGuildID


# PythonNetworkStreamPhaseGame.cpp:133 CPythonNetworkStream::__SetGuildID
func __SetGuildID(id: int) -> void:
	if m_dwGuildID != id:
		m_dwGuildID = id
		var playerName := String(_CallInstance("CPythonPlayer", "GetName", [], ""))
		for i in Packet.PLAYER_PER_ACCOUNT4:
			if i >= m_akSimplePlayerInfo.size():
				break
			var slotName := Packet.CString(m_akSimplePlayerInfo[i]["szName"])
			if slotName == playerName:
				m_adwGuildID[i] = id
				var outGuildName: Array = [""]
				if bool(_CallInstance("CPythonGuild", "GetGuildName", [id, outGuildName], false)):
					m_astrGuildName[i] = String(outGuildName[0])
				else:
					m_astrGuildName[i] = ""

# PythonNetworkStream.cpp:236 CPythonNetworkStream::UploadMark (MARK_BUG_FIX)
func UploadMark(c_szImageFileName: String) -> int:
	if 0 == m_dwGuildID:
		return ERROR_MARK_UPLOAD_NEED_RECONNECT
	gs_nextDownloadMarkTime = 0

	var uError := [ERROR_UNKNOWN]
	var connected: bool = false
	if s_kInstanceDoubles.has("CGuildMarkUploader"):
		connected = bool(_CallInstance("CGuildMarkUploader", "Connect", [m_kMarkAuth["m_kNetAddr"],
			m_kMarkAuth["m_dwHandle"], m_kMarkAuth["m_dwRandomKey"], m_dwGuildID, c_szImageFileName, uError],
			false))
	else:
		connected = CGuildMarkUploader.Instance().ConnectMark(m_kMarkAuth["m_kNetAddr"],
			m_kMarkAuth["m_dwHandle"], m_kMarkAuth["m_dwRandomKey"], m_dwGuildID, c_szImageFileName, uError)
	if not connected:
		return __MarkUploadError(int(uError[0]))

	__DownloadMark()

	var markID: int = CGuildMarkManager.INVALID_MARK_ID
	if s_kInstanceDoubles.has("CGuildMarkManager"):
		markID = int(_CallInstance("CGuildMarkManager", "GetMarkID", [m_dwGuildID], CGuildMarkManager.INVALID_MARK_ID))
	else:
		markID = CGuildMarkManager.Instance().GetMarkID(m_dwGuildID)
	if markID == CGuildMarkManager.INVALID_MARK_ID:
		return ERROR_MARK_CHECK_NEED_RECONNECT
	return ERROR_NONE


# PythonNetworkStream.cpp:250 and :285 the CGuildMarkUploader error switch.
static func __MarkUploadError(uError: int) -> int:
	if uError == CGuildMarkUploader.ERROR_CONNECT:
		return ERROR_CONNECT_MARK_SERVER
	if uError == CGuildMarkUploader.ERROR_LOAD:
		return ERROR_LOAD_MARK
	if uError == CGuildMarkUploader.ERROR_WIDTH:
		return ERROR_MARK_WIDTH
	if uError == CGuildMarkUploader.ERROR_HEIGHT:
		return ERROR_MARK_HEIGHT
	return ERROR_UNKNOWN


# PythonNetworkStream.cpp:279 CPythonNetworkStream::UploadSymbol
func UploadSymbol(c_szImageFileName: String) -> int:
	var uError := [ERROR_UNKNOWN]
	var connected: bool = false
	if s_kInstanceDoubles.has("CGuildMarkUploader"):
		connected = bool(_CallInstance("CGuildMarkUploader", "ConnectToSendSymbol",
			[m_kMarkAuth["m_kNetAddr"], m_kMarkAuth["m_dwHandle"], m_kMarkAuth["m_dwRandomKey"],
			m_dwGuildID, c_szImageFileName, uError], false))
	else:
		connected = CGuildMarkUploader.Instance().ConnectToSendSymbol(m_kMarkAuth["m_kNetAddr"],
			m_kMarkAuth["m_dwHandle"], m_kMarkAuth["m_dwRandomKey"], m_dwGuildID, c_szImageFileName, uError)
	if not connected:
		return __MarkUploadError(int(uError[0]))
	return ERROR_NONE


# PythonNetworkStream.cpp:307 CPythonNetworkStream::__DownloadMark
func __DownloadMark() -> void:
	var curTime := ELTimer_GetMSec()
	if curTime < gs_nextDownloadMarkTime:
		return
	gs_nextDownloadMarkTime = curTime + 60000 * 3
	if s_kInstanceDoubles.has("CGuildMarkDownloader"):
		_CallInstance("CGuildMarkDownloader", "Connect", [m_kMarkAuth["m_kNetAddr"],
			m_kMarkAuth["m_dwHandle"], m_kMarkAuth["m_dwRandomKey"]])
	else:
		CGuildMarkDownloader.Instance().ConnectMark(m_kMarkAuth["m_kNetAddr"],
			m_kMarkAuth["m_dwHandle"], m_kMarkAuth["m_dwRandomKey"])


# PythonNetworkStream.cpp:321 CPythonNetworkStream::__DownloadSymbol
func __DownloadSymbol(c_rkVec_dwGuildID: Array) -> void:
	if s_kInstanceDoubles.has("CGuildMarkDownloader"):
		_CallInstance("CGuildMarkDownloader", "ConnectToRecvSymbol", [m_kMarkAuth["m_kNetAddr"],
			m_kMarkAuth["m_dwHandle"], m_kMarkAuth["m_dwRandomKey"], c_rkVec_dwGuildID])
	else:
		CGuildMarkDownloader.Instance().ConnectToRecvSymbol(m_kMarkAuth["m_kNetAddr"],
			m_kMarkAuth["m_dwHandle"], m_kMarkAuth["m_dwRandomKey"], c_rkVec_dwGuildID)

# PythonNetworkStream.cpp:327 CPythonNetworkStream::SetPhaseWindow
func SetPhaseWindow(ePhaseWnd: int, poPhaseWnd: Variant) -> void:
	if ePhaseWnd < 0 or ePhaseWnd >= PHASE_WINDOW_NUM:
		return
	m_apoPhaseWnd[ePhaseWnd] = _Handler(poPhaseWnd)


# PythonNetworkStream.cpp:335 CPythonNetworkStream::ClearPhaseWindow: only the window set.
func ClearPhaseWindow(ePhaseWnd: int, poPhaseWnd: Variant) -> void:
	if ePhaseWnd < 0 or ePhaseWnd >= PHASE_WINDOW_NUM:
		return
	var current: Variant = m_apoPhaseWnd[ePhaseWnd]
	var currentObj: Variant = (current as WeakRef).get_ref() if current is WeakRef else null
	var givenObj: Variant = (poPhaseWnd as WeakRef).get_ref() if poPhaseWnd is WeakRef else poPhaseWnd
	if givenObj is int or currentObj != givenObj:
		return
	m_apoPhaseWnd[ePhaseWnd] = null


# PythonNetworkStream.cpp:346 CPythonNetworkStream::SetServerCommandParserWindow
func SetServerCommandParserWindow(poWnd: Variant) -> void:
	m_poSerCommandParserWnd = _Handler(poWnd)


# PythonNetworkStream.cpp:351 CPythonNetworkStream::IsSelectedEmpire
func IsSelectedEmpire() -> bool:
	if m_dwEmpireID:
		return true
	return false


# PythonNetworkStream.cpp:359 CPythonNetworkStream::GetAccountCharacterSlotDatau
func GetAccountCharacterSlotDatau(iSlot: int, eType: int) -> int:
	if iSlot < 0 or iSlot >= Packet.PLAYER_PER_ACCOUNT4:
		return 0
	var rkSimplePlayerInfo: Dictionary = m_akSimplePlayerInfo[iSlot]
	match eType:
		ACCOUNT_CHARACTER_SLOT_ID:
			return rkSimplePlayerInfo["dwID"]
		ACCOUNT_CHARACTER_SLOT_RACE:
			return rkSimplePlayerInfo["byJob"]
		ACCOUNT_CHARACTER_SLOT_LEVEL:
			return rkSimplePlayerInfo["byLevel"]
		ACCOUNT_CHARACTER_SLOT_STR:
			return rkSimplePlayerInfo["byST"]
		ACCOUNT_CHARACTER_SLOT_DEX:
			return rkSimplePlayerInfo["byDX"]
		ACCOUNT_CHARACTER_SLOT_HTH:
			return rkSimplePlayerInfo["byHT"]
		ACCOUNT_CHARACTER_SLOT_INT:
			return rkSimplePlayerInfo["byIQ"]
		ACCOUNT_CHARACTER_SLOT_PLAYTIME:
			return rkSimplePlayerInfo["dwPlayMinutes"]
		ACCOUNT_CHARACTER_SLOT_FORM:
			return rkSimplePlayerInfo["wMainPart"]
		ACCOUNT_CHARACTER_SLOT_PORT:
			return rkSimplePlayerInfo["wPort"]
		ACCOUNT_CHARACTER_SLOT_GUILD_ID:
			return m_adwGuildID[iSlot]
		ACCOUNT_CHARACTER_SLOT_CHANGE_NAME_FLAG:
			return rkSimplePlayerInfo["bChangeName"]
		ACCOUNT_CHARACTER_SLOT_HAIR:
			return rkSimplePlayerInfo["wHairPart"]
		ACCOUNT_CHARACTER_SLOT_SASH:
			return rkSimplePlayerInfo["wSashPart"]
		ACCOUNT_CHARACTER_SLOT_CONQUEROR_LEVEL:
			return rkSimplePlayerInfo["byConquerorLevel"]
		ACCOUNT_CHARACTER_SLOT_SUNGMA_STR:
			return rkSimplePlayerInfo["bySungmaStr"]
		ACCOUNT_CHARACTER_SLOT_SUNGMA_HP:
			return rkSimplePlayerInfo["bySungmaHp"]
		ACCOUNT_CHARACTER_SLOT_SUNGMA_MOVE:
			return rkSimplePlayerInfo["bySungmaMove"]
		ACCOUNT_CHARACTER_SLOT_SUNGMA_IMMUNE:
			return rkSimplePlayerInfo["bySungmaImmune"]
	return 0


# PythonNetworkStream.cpp:424 CPythonNetworkStream::GetAccountCharacterSlotDataz. The original
# shifts the slot's lAddr in place while formatting it, so a second ADDR read returns 0.0.0.0
# and ConnectGameServer afterwards connects to 0.0.0.0 (a Defect, fixed: a local copy shifts).
func GetAccountCharacterSlotDataz(iSlot: int, eType: int) -> String:
	if iSlot < 0 or iSlot >= Packet.PLAYER_PER_ACCOUNT4:
		return ""
	var rkSimplePlayerInfo: Dictionary = m_akSimplePlayerInfo[iSlot]
	match eType:
		ACCOUNT_CHARACTER_SLOT_ADDR:
			var lAddr := int(rkSimplePlayerInfo["lAddr"])
			var ip: Array = []
			for i in 4:
				ip.append(lAddr & 0xff)
				lAddr >>= 8
			return "%d.%d.%d.%d" % ip
		ACCOUNT_CHARACTER_SLOT_NAME:
			return Packet.CString(rkSimplePlayerInfo["szName"])
		ACCOUNT_CHARACTER_SLOT_GUILD_NAME:
			return m_astrGuildName[iSlot]
	return ""


# PythonNetworkStream.cpp:462 CPythonNetworkStream::ConnectLoginServer
func ConnectLoginServer(c_szAddr: String, uPort: int) -> void:
	Connect(c_szAddr, uPort)


# PythonNetworkStream.cpp:467 CPythonNetworkStream::SetMarkServer
func SetMarkServer(c_szAddr: String, uPort: int) -> void:
	m_kMarkAuth["m_kNetAddr"] = [c_szAddr, uPort]


# PythonNetworkStream.cpp:472 CPythonNetworkStream::ConnectGameServer
func ConnectGameServer(iChrSlot: int) -> void:
	if iChrSlot < 0 or iChrSlot >= Packet.PLAYER_PER_ACCOUNT4:
		return
	m_dwSelectedCharacterIndex = iChrSlot
	__DirectEnterMode_Set(iChrSlot)
	var rkSimplePlayerInfo: Dictionary = m_akSimplePlayerInfo[iChrSlot]
	Connect(int(rkSimplePlayerInfo["lAddr"]) & 0xFFFFFFFF, int(rkSimplePlayerInfo["wPort"]))


# PythonNetworkStream.cpp:485 CPythonNetworkStream::SetLoginInfo
func SetLoginInfo(c_szID: String, c_szPassword: String) -> void:
	m_stID = c_szID
	m_stPassword = c_szPassword


# PythonNetworkStream.cpp:491 CPythonNetworkStream::ClearLoginInfo
func ClearLoginInfo() -> void:
	m_stPassword = ""


# PythonNetworkStream.cpp:496 CPythonNetworkStream::SetLoginKey
func SetLoginKey(dwLoginKey: int) -> void:
	m_dwLoginKey = dwLoginKey


# PythonNetworkStream.cpp:501 CPythonNetworkStream::CheckPacket. Returns the header, or 0 when
# no complete record is buffered.
func CheckPacket() -> int:
	var head := PeekBytes(1)
	if head.is_empty():
		return 0
	var header := int(head[0])

	if 0 == header:
		if not Recv(1):
			return 0
		while Peek(1):
			header = int(PeekBytes(1)[0])
			if 0 == header:
				if not Recv(1):
					return 0
			else:
				break
		if 0 == header:
			return 0

	if not s_packetHeaderMap.has(header):
		push_error("Unknown packet header: %d, last: %d %d" % [header, g_iLastPacket[0], g_iLastPacket[1]])
		ClearRecvBuffer()
		PostQuitMessage(0)
		return 0

	var PacketType: Array = s_packetHeaderMap[header]
	if PacketType[1]:
		var DynamicSizePacketHeader := PeekPacket("TDynamicSizePacketHeader")
		if DynamicSizePacketHeader.is_empty():
			return 0
		if not Peek(int(DynamicSizePacketHeader["size"])):
			return 0
	else:
		if not Peek(int(PacketType[0])):
			return 0

	if not header:
		return 0

	g_iLastPacket[0] = g_iLastPacket[1]
	g_iLastPacket[1] = header
	g_seenPackets.append(header)
	return header


# PythonNetworkStream.cpp:586 CPythonNetworkStream::RecvErrorPacket
func RecvErrorPacket(header: int) -> bool:
	push_error("Phase %s does not handle this header (header: %d, last: %d, %d)" % [m_strPhase, header,
		g_iLastPacket[0], g_iLastPacket[1]])
	ClearRecvBuffer()
	return true


# PythonNetworkStream.cpp:595 CPythonNetworkStream::RecvPhasePacket
func RecvPhasePacket() -> bool:
	var packet_phase := RecvPacket("TPacketGCPhase")
	if packet_phase.is_empty():
		return false
	match int(packet_phase["phase"]):
		Packet.PHASE_CLOSE:
			ClosePhase()
		Packet.PHASE_HANDSHAKE:
			SetHandShakePhase()
		Packet.PHASE_LOGIN:
			SetLoginPhase()
			Discord_Update(true, false, false)
		Packet.PHASE_SELECT:
			SetSelectPhase()
			Discord_Update(false, true, false)
			_CallFree("ProcessCRC", "BuildProcessCRC")
			__DownloadMark()
		Packet.PHASE_LOADING:
			SetLoadingPhase()
			Discord_Update(false, false, true)
		Packet.PHASE_GAME:
			SetGamePhase()
			Discord_Update(false, false, false)
		Packet.PHASE_DEAD:
			pass
	return true


# ENABLE_DISCORD_RPC: Discord_Update (UserInterface/Discord.h), owned by another port.
static func Discord_Update(bLogin: bool, bSelect: bool, bLoading: bool) -> void:
	_CallFree("Discord", "Discord_Update", [bLogin, bSelect, bLoading])


# PythonNetworkStream.cpp:654 CPythonNetworkStream::RecvPingPacket
func RecvPingPacket() -> bool:
	if RecvPacket("TPacketGCPing").is_empty():
		return false
	m_dwLastGamePingTime = ELTimer_GetMSec()
	if not SendPacket("TPacketCGPong", {"bHeader": Packet.HEADER_CG_PONG}):
		return false
	if IsSecurityMode():
		return SendSequence()
	return true


# PythonNetworkStream.cpp:677 CPythonNetworkStream::RecvDefaultPacket
func RecvDefaultPacket(header: int) -> bool:
	if not header:
		return true
	push_error("Unprocessed packet header %d, state %s" % [header, m_strPhase])
	ClearRecvBuffer()
	return true


# PythonNetworkStream.cpp:687 CPythonNetworkStream::OnProcess
func OnProcess() -> bool:
	if m_isStartGame:
		m_isStartGame = false
		CWindow.CallHandler(m_poHandler, "SetGamePhase", [])

	_CallMember(m_rokNetActorMgr, "CNetworkActorManager", "Update")

	if not m_phaseProcessFunc.is_valid():
		return true
	m_phaseProcessFunc.call()
	return true


# PythonNetworkStream.cpp:713 CPythonNetworkStream::SetOffLinePhase
func SetOffLinePhase() -> void:
	if "OffLine" != m_strPhase:
		_RunLeave()
	m_strPhase = "OffLine"
	Discord_Update(true, false, false)

	m_dwChangingPhaseTime = ELTimer_GetMSec()
	m_phaseProcessFunc = OffLinePhase
	m_phaseLeaveFunc = __LeaveOfflinePhase

	SetGameOffline()
	m_dwSelectedCharacterIndex = 0

	__DirectEnterMode_Initialize()
	__BettingGuildWar_Initialize()


# m_phaseLeaveFunc.Run(): the game phase's leave function comes from the game port.
func _RunLeave() -> void:
	if m_phaseLeaveFunc.is_valid():
		m_phaseLeaveFunc.call()


# PythonNetworkStream.cpp:740 CPythonNetworkStream::ClosePhase
func ClosePhase() -> void:
	CWindow.CallHandler(m_poHandler, "SetLoginPhase", [])


# PythonNetworkStream.cpp:746 CPythonNetworkStream::SetGameOnline
func SetGameOnline() -> void:
	m_isGameOnline = true


# PythonNetworkStream.cpp:751 CPythonNetworkStream::SetGameOffline
func SetGameOffline() -> void:
	m_isGameOnline = false


# PythonNetworkStream.cpp:756 CPythonNetworkStream::IsGameOnline
func IsGameOnline() -> bool:
	return m_isGameOnline


# PythonNetworkStream.cpp:762 CPythonNetworkStream::SetHandler
func SetHandler(poHandler: Variant) -> void:
	m_poHandler = _Handler(poHandler)


# PythonNetworkStream.cpp:768 CPythonNetworkStream::GetMainActorVID
func GetMainActorVID() -> int:
	return m_dwMainActorVID


# PythonNetworkStream.cpp:773 CPythonNetworkStream::GetMainActorRace
func GetMainActorRace() -> int:
	return m_dwMainActorRace


# PythonNetworkStream.cpp:778 CPythonNetworkStream::GetMainActorEmpire
func GetMainActorEmpire() -> int:
	return m_dwMainActorEmpire


# PythonNetworkStream.cpp:783 CPythonNetworkStream::GetMainActorSkillGroup
func GetMainActorSkillGroup() -> int:
	return m_dwMainActorSkillGroup


# PythonNetworkStream.cpp:788 CPythonNetworkStream::SetEmpireID
func SetEmpireID(dwEmpireID: int) -> void:
	m_dwEmpireID = dwEmpireID


# PythonNetworkStream.cpp:793 CPythonNetworkStream::GetEmpireID
func GetEmpireID() -> int:
	return m_dwEmpireID


# PythonNetworkStream.cpp:799 CPythonNetworkStream::SetMapIndex
func SetMapIndex(iMapIndex: int) -> void:
	m_iMapIndex = iMapIndex


# PythonNetworkStream.cpp:804 CPythonNetworkStream::GetMapIndex
func GetMapIndex() -> int:
	return m_iMapIndex


# PythonNetworkStream.cpp:809 CPythonNetworkStream::SetChannelNumber
func SetChannelNumber(bChannelNumber: int) -> void:
	m_bChannelNumber = bChannelNumber & 0xFF


# PythonNetworkStream.cpp:814 CPythonNetworkStream::GetChannelNumber
func GetChannelNumber() -> int:
	return m_bChannelNumber


# PythonNetworkStream.cpp:820 CPythonNetworkStream::__ClearSelectCharacterData
func __ClearSelectCharacterData() -> void:
	for i in Packet.PLAYER_PER_ACCOUNT4:
		m_akSimplePlayerInfo[i] = _ZeroSimplePlayer()
		m_adwGuildID[i] = 0
		m_astrGuildName[i] = ""


# PythonNetworkStream.cpp:833 CPythonNetworkStream::__DirectEnterMode_Initialize
func __DirectEnterMode_Initialize() -> void:
	m_kDirectEnterMode["m_isSet"] = false
	m_kDirectEnterMode["m_dwChrSlotIndex"] = 0


# PythonNetworkStream.cpp:839 CPythonNetworkStream::__DirectEnterMode_Set
func __DirectEnterMode_Set(uChrSlotIndex: int) -> void:
	m_kDirectEnterMode["m_isSet"] = true
	m_kDirectEnterMode["m_dwChrSlotIndex"] = uChrSlotIndex


# PythonNetworkStream.cpp:845 CPythonNetworkStream::__DirectEnterMode_IsSet
func __DirectEnterMode_IsSet() -> bool:
	return m_kDirectEnterMode["m_isSet"]


# PythonNetworkStream.cpp:850 CPythonNetworkStream::__InitializeMarkAuth
func __InitializeMarkAuth() -> void:
	m_kMarkAuth["m_dwHandle"] = 0
	m_kMarkAuth["m_dwRandomKey"] = 0


# PythonNetworkStream.cpp:856 CPythonNetworkStream::__BettingGuildWar_Initialize
func __BettingGuildWar_Initialize() -> void:
	m_kBettingGuildWar["m_dwBettingMoney"] = 0
	m_kBettingGuildWar["m_dwObserverCount"] = 0


# PythonNetworkStream.cpp:862 CPythonNetworkStream::__BettingGuildWar_SetObserverCount
func __BettingGuildWar_SetObserverCount(uObserverCount: int) -> void:
	m_kBettingGuildWar["m_dwObserverCount"] = uObserverCount


# PythonNetworkStream.cpp:867 CPythonNetworkStream::__BettingGuildWar_SetBettingMoney
func __BettingGuildWar_SetBettingMoney(uBettingMoney: int) -> void:
	m_kBettingGuildWar["m_dwBettingMoney"] = uBettingMoney


# PythonNetworkStream.cpp:872 CPythonNetworkStream::EXPORT_GetBettingGuildWarValue
func EXPORT_GetBettingGuildWarValue(c_szValueName: String) -> int:
	if c_szValueName.nocasecmp_to("OBSERVER_COUNT") == 0:
		return m_kBettingGuildWar["m_dwObserverCount"]
	if c_szValueName.nocasecmp_to("BETTING_MONEY") == 0:
		return m_kBettingGuildWar["m_dwBettingMoney"]
	return 0


# PythonNetworkStream.cpp:884 CPythonNetworkStream::__ServerTimeSync_Initialize
func __ServerTimeSync_Initialize() -> void:
	m_kServerTimeSync["m_dwChangeClientTime"] = 0
	m_kServerTimeSync["m_dwChangeServerTime"] = 0


# PythonNetworkStream.cpp:890 CPythonNetworkStream::SetWaitFlag
func SetWaitFlag() -> void:
	m_isWaitLoginKey = true


# PythonNetworkStream.cpp:953 CPythonNetworkStream::GetLoginId
func GetLoginId() -> String:
	return m_stID


# PythonNetworkStream.h:339 SetLanguage, :340 GetLanguage.
func SetLanguage(bLanguage: int) -> void:
	m_bLanguage = bLanguage & 0xFF


func GetLanguage() -> int:
	return m_bLanguage


# PythonNetworkStream.h:1005 SetLoadingState, :1006 GetLoadingState.
func SetLoadingState(state: bool) -> void:
	m_bAlreadyLoaded = state


func GetLoadingState() -> bool:
	return m_bAlreadyLoaded


# PythonNetworkStream.h:806-810 the empty __Leave*Phase functions (__LeaveGamePhase is the game
# port's).
func __LeaveOfflinePhase() -> void:
	pass


func __LeaveHandshakePhase() -> void:
	pass


func __LeaveLoginPhase() -> void:
	pass


func __LeaveSelectPhase() -> void:
	pass


func __LeaveLoadingPhase() -> void:
	pass


func _LeaveGamePhase() -> void:
	_CallGame("__LeaveGamePhase")


# --- PythonNetworkStreamPhaseHandShake.cpp ----------------------------------------------------


# PythonNetworkStreamPhaseHandShake.cpp:8 CPythonNetworkStream::HandShakePhase
func HandShakePhase() -> void:
	var header := CheckPacket()
	if not header:
		return

	match header:
		Packet.HEADER_GC_PHASE:
			if RecvPhasePacket():
				return
		Packet.HEADER_GC_BINDUDP:
			RecvPacket("TPacketGCBindUDP")
			return
		Packet.HEADER_GC_HANDSHAKE:
			m_HandshakeData = RecvPacket("TPacketGCHandshake")
			if m_HandshakeData.is_empty():
				return
			var dwTime := int(m_HandshakeData["dwTime"])
			var lDelta := int(m_HandshakeData["lDelta"])
			ELTimer_SetServerMSec(dwTime + lDelta)

			m_HandshakeData["dwTime"] = (dwTime + lDelta + lDelta) & 0xFFFFFFFF
			m_HandshakeData["lDelta"] = 0

			# PM2V1 (ADR-0010): the hello goes in place of the echo; a server that does not
			# answer with its own hello is sent the echo instead.
			var echo := Packet.Encode("TPacketGCHandshake", m_HandshakeData)
			if not __PM2V1_Begin(int(m_HandshakeData["dwHandshake"]), echo):
				if not Send(echo):
					push_error("Failed Sending Handshake")
					return

			_CallInstance("CTimer", "SetBaseTime")
			return
		Packet.HEADER_GC_PING:
			RecvPingPacket()
			return
		Packet.HEADER_GC_HYBRIDCRYPT_KEYS:
			RecvHybridCryptKeyPacket()
			return
		Packet.HEADER_GC_HYBRIDCRYPT_SDB:
			RecvHybridCryptSDBPacket()
			return

	RecvErrorPacket(header)


# PythonNetworkStreamPhaseHandShake.cpp:91 CPythonNetworkStream::SetHandShakePhase
func SetHandShakePhase() -> void:
	if "HandShake" != m_strPhase:
		_RunLeave()

	m_strPhase = "HandShake"

	m_dwChangingPhaseTime = ELTimer_GetMSec()
	m_phaseProcessFunc = HandShakePhase
	m_phaseLeaveFunc = __LeaveHandshakePhase

	SetGameOnline()

	if __DirectEnterMode_IsSet():
		pass
	else:
		_CallPhaseWnd(PHASE_WINDOW_LOGIN, "OnHandShake")


# PythonNetworkStreamPhaseHandShake.cpp:118 CPythonNetworkStream::RecvHandshakePacket
func RecvHandshakePacket() -> bool:
	var kHandshakeData := RecvPacket("TPacketGCHandshake")
	if kHandshakeData.is_empty():
		return false
	var dwTime := int(kHandshakeData["dwTime"])
	var lDelta := int(kHandshakeData["lDelta"])

	m_kServerTimeSync["m_dwChangeServerTime"] = (dwTime + lDelta) & 0xFFFFFFFF
	m_kServerTimeSync["m_dwChangeClientTime"] = ELTimer_GetMSec()

	kHandshakeData["dwTime"] = (dwTime + lDelta + lDelta) & 0xFFFFFFFF
	kHandshakeData["lDelta"] = 0

	kHandshakeData["header"] = Packet.HEADER_CG_TIME_SYNC
	if not SendPacket("TPacketGCHandshake", kHandshakeData):
		push_error("Failed Sending Handshake")
		return false

	SendSequence()
	return true


# PythonNetworkStreamPhaseHandShake.cpp:146 CPythonNetworkStream::RecvHandshakeOKPacket
func RecvHandshakeOKPacket() -> bool:
	if RecvPacket("TPacketGCBlank").is_empty():
		return false
	var dwDelta := (ELTimer_GetMSec() - int(m_kServerTimeSync["m_dwChangeClientTime"])) & 0xFFFFFFFF
	ELTimer_SetServerMSec(int(m_kServerTimeSync["m_dwChangeServerTime"]) + dwDelta)
	return true


# PythonNetworkStreamPhaseHandShake.cpp:160 CPythonNetworkStream::RecvHybridCryptKeyPacket. The
# original receives kPacket.iKeyStreamLen bytes, a length read from the wire, into a stream
# allocated for header.size - 7 (a buffer overflow, a Defect): the allocated length is
# received instead, which is the whole record.
func RecvHybridCryptKeyPacket() -> bool:
	var pStream: Variant = __RecvHybridCryptStream("TPacketGCHybridCryptKeys")
	if pStream == null:
		return false
	_CallInstance("CEterPackManager", "RetrieveHybridCryptPackKeys", [pStream])
	return true


# PythonNetworkStreamPhaseHandShake.cpp:180 CPythonNetworkStream::RecvHybridCryptSDBPacket (the
# same Defect, fixed the same way).
func RecvHybridCryptSDBPacket() -> bool:
	var pStream: Variant = __RecvHybridCryptStream("TPacketGCHybridSDB")
	if pStream == null:
		return false
	_CallInstance("CEterPackManager", "RetrieveHybridCryptPackSDB", [pStream])
	return true


func __RecvHybridCryptStream(layout: String) -> Variant:
	var iFixedHeaderSize := Packet.SizeOf(layout)
	var header := PeekPacket("TDynamicSizePacketHeader")
	if header.is_empty():
		return null
	var iStreamSize := int(header["size"]) - iFixedHeaderSize
	if iStreamSize < 0 or not Peek(int(header["size"])):
		return null
	if not Recv(iFixedHeaderSize):
		return null
	return RecvBytes(iStreamSize)


# --- PythonNetworkStreamPhaseLogin.cpp --------------------------------------------------------


# PythonNetworkStreamPhaseLogin.cpp:8 CPythonNetworkStream::LoginPhase
func LoginPhase() -> void:
	var header := CheckPacket()
	if not header:
		return

	match header:
		Packet.HEADER_GC_PHASE:
			if RecvPhasePacket():
				return
		Packet.HEADER_GC_LOGIN_SUCCESS3:
			if __RecvLoginSuccessPacket3():
				return
		Packet.HEADER_GC_LOGIN_SUCCESS4:
			if __RecvLoginSuccessPacket4():
				return
		Packet.HEADER_GC_LOGIN_FAILURE:
			if __RecvLoginFailurePacket():
				return
		Packet.HEADER_GC_EMPIRE:
			if __RecvEmpirePacket():
				return
		Packet.HEADER_GC_LOGIN_KEY:
			if __RecvLoginKeyPacket():
				return
		Packet.HEADER_GC_PING:
			if RecvPingPacket():
				return
		Packet.HEADER_GC_HYBRIDCRYPT_KEYS:
			RecvHybridCryptKeyPacket()
			return
		Packet.HEADER_GC_HYBRIDCRYPT_SDB:
			RecvHybridCryptSDBPacket()
			return
		_:
			if RecvDefaultPacket(header):
				return

	RecvErrorPacket(header)


# PythonNetworkStreamPhaseLogin.cpp:73 CPythonNetworkStream::SetLoginPhase.
# LocaleService_GetSecurityKey (Locale.cpp:184) returns the europe key (Locale.cpp:291).
func SetLoginPhase() -> void:
	var key: Variant = _CallFree("LocaleService", "LocaleService_GetSecurityKey", [],
		SECURITY_KEY_STRING_EUROPE)
	SetSecurityMode(true, key)

	if "Login" != m_strPhase:
		_RunLeave()

	m_strPhase = "Login"

	m_phaseProcessFunc = LoginPhase
	m_phaseLeaveFunc = __LeaveLoginPhase

	m_dwChangingPhaseTime = ELTimer_GetMSec()

	if __DirectEnterMode_IsSet():
		if 0 != m_dwLoginKey:
			SendLoginPacketNew(m_stID, m_stPassword)
		else:
			SendLoginPacket(m_stID, m_stPassword)

		ClearLoginInfo()
		CAccountConnector.Instance().ClearLoginInfo()
	else:
		if 0 != m_dwLoginKey:
			SendLoginPacketNew(m_stID, m_stPassword)
		else:
			SendLoginPacket(m_stID, m_stPassword)

		ClearLoginInfo()
		CAccountConnector.Instance().ClearLoginInfo()

		_CallPhaseWnd(PHASE_WINDOW_LOGIN, "OnLoginStart")
		__ClearSelectCharacterData()


# PythonNetworkStreamPhaseLogin.cpp:123 CPythonNetworkStream::__RecvEmpirePacket
func __RecvEmpirePacket() -> bool:
	var kPacketEmpire := RecvPacket("TPacketGCEmpire")
	if kPacketEmpire.is_empty():
		return false
	m_dwEmpireID = kPacketEmpire["bEmpire"]
	return true


# PythonNetworkStreamPhaseLogin.cpp:133 CPythonNetworkStream::__RecvLoginSuccessPacket3
func __RecvLoginSuccessPacket3() -> bool:
	return __RecvLoginSuccess("TPacketGCLoginSuccess3", Packet.PLAYER_PER_ACCOUNT3)


# PythonNetworkStreamPhaseLogin.cpp:161 CPythonNetworkStream::__RecvLoginSuccessPacket4
func __RecvLoginSuccessPacket4() -> bool:
	return __RecvLoginSuccess("TPacketGCLoginSuccess4", Packet.PLAYER_PER_ACCOUNT4)


# The shared body of the two (Login.cpp:135-158 and :163-186).
func __RecvLoginSuccess(layout: String, iCount: int) -> bool:
	var kPacketLoginSuccess := RecvPacket(layout)
	if kPacketLoginSuccess.is_empty():
		return false

	for i in iCount:
		m_akSimplePlayerInfo[i] = kPacketLoginSuccess["akSimplePlayerInformation"][i]
		m_adwGuildID[i] = kPacketLoginSuccess["guild_id"][i]
		m_astrGuildName[i] = Packet.CString(kPacketLoginSuccess["guild_name"][i])

	m_kMarkAuth["m_dwHandle"] = kPacketLoginSuccess["handle"]
	m_kMarkAuth["m_dwRandomKey"] = kPacketLoginSuccess["random_key"]

	if __DirectEnterMode_IsSet():
		pass
	else:
		_CallPhaseWnd(PHASE_WINDOW_SELECT, "Refresh")
	return true


# PythonNetworkStreamPhaseLogin.cpp:190 CPythonNetworkStream::OnConnectFailure
func OnConnectFailure() -> void:
	if __DirectEnterMode_IsSet():
		ClosePhase()
	else:
		_CallPhaseWnd(PHASE_WINDOW_LOGIN, "OnConnectFailure")


# PythonNetworkStreamPhaseLogin.cpp:203 CPythonNetworkStream::__RecvLoginFailurePacket
func __RecvLoginFailurePacket() -> bool:
	var packet_failure := RecvPacket("TPacketGCLoginFailure")
	if packet_failure.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_LOGIN, "OnLoginFailure", [Packet.CString(packet_failure["szStatus"])])
	return true


# PythonNetworkStreamPhaseLogin.cpp:216 CPythonNetworkStream::SendDirectEnterPacket
func SendDirectEnterPacket(c_szID: String, c_szPassword: String, uChrSlot: int) -> bool:
	var kPacketDirectEnter := {
		"bHeader": Packet.HEADER_CG_DIRECT_ENTER,
		"index": uChrSlot,
		"login": __StrNCpy(c_szID, Packet.ID_MAX_NUM),
		"passwd": __StrNCpy(c_szPassword, Packet.PASS_MAX_NUM),
	}
	if not SendPacket("TPacketCGDirectEnter", kPacketDirectEnter):
		return false
	return SendSequence()


# strncpy(dst, src, n): at most n bytes of the cp1250 text; Encode zero-fills the rest.
static func __StrNCpy(text: String, n: int) -> PackedByteArray:
	var raw := Packet.CBytes(text)
	var end := raw.find(0)
	if end >= 0:
		raw = raw.slice(0, end)
	return raw.slice(0, n)


# PythonNetworkStreamPhaseLogin.cpp:233 CPythonNetworkStream::SendLoginPacket
func SendLoginPacket(c_szName: String, c_szPassword: String) -> bool:
	var LoginPacket := {
		"header": Packet.HEADER_CG_LOGIN,
		"name": __StrNCpy(c_szName, Packet.ID_MAX_NUM),
		"pwd": __StrNCpy(c_szPassword, Packet.PASS_MAX_NUM),
	}
	if not SendPacket("TPacketCGLogin", LoginPacket):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseLogin.cpp:253 CPythonNetworkStream::SendLoginPacketNew
func SendLoginPacketNew(c_szName: String, _c_szPassword: String) -> bool:
	var LoginPacket := {
		"header": Packet.HEADER_CG_LOGIN2,
		"login_key": m_dwLoginKey,
		"name": __StrNCpy(c_szName, Packet.ID_MAX_NUM),
		"adwClientKey": CAccountConnector.g_adwEncryptKey.duplicate(),
	}
	if not SendPacket("TPacketCGLogin2", LoginPacket):
		return false

	if not SendSequence():
		return false

	__SendInternalBuffer()

	SetSecurityMode(true, CAccountConnector.g_adwEncryptKey, CAccountConnector.g_adwDecryptKey)
	return true


# PythonNetworkStreamPhaseLogin.cpp:287 CPythonNetworkStream::__RecvLoginKeyPacket
func __RecvLoginKeyPacket() -> bool:
	var kLoginKeyPacket := RecvPacket("TPacketGCLoginKey")
	if kLoginKeyPacket.is_empty():
		return false
	m_dwLoginKey = kLoginKeyPacket["dwLoginKey"]
	m_isWaitLoginKey = false
	return true


# PythonNetworkStreamPhaseLogin.cpp:299 CPythonNetworkStream::SendPythonData
func SendPythonData(obj: Variant, funcname: String) -> void:
	_CallPhaseWnd(PHASE_WINDOW_LOGIN, funcname, [obj])


# --- PythonNetworkStreamPhaseSelect.cpp -------------------------------------------------------


# PythonNetworkStreamPhaseSelect.cpp:12 CPythonNetworkStream::SetSelectPhase
func SetSelectPhase() -> void:
	_CallInstance("CPythonLoading", "JoinThreadLoading")

	if "Select" != m_strPhase:
		_RunLeave()

	m_strPhase = "Select"

	SetSecurityMode(true, CAccountConnector.g_adwEncryptKey, CAccountConnector.g_adwDecryptKey)

	m_dwChangingPhaseTime = ELTimer_GetMSec()
	m_phaseProcessFunc = SelectPhase
	m_phaseLeaveFunc = __LeaveSelectPhase

	if __DirectEnterMode_IsSet():
		CWindow.CallHandler(m_poHandler, "HandleLoadingPhase", [])
	else:
		CWindow.CallHandler(m_poHandler, "CleanGamePhase", [])

		if IsSelectedEmpire():
			CWindow.CallHandler(m_poHandler, "SetSelectCharacterPhase", [])
		else:
			CWindow.CallHandler(m_poHandler, "SetSelectEmpirePhase", [])


# PythonNetworkStreamPhaseSelect.cpp:48 CPythonNetworkStream::SelectPhase
func SelectPhase() -> void:
	var header := CheckPacket()
	if not header:
		return

	match header:
		Packet.HEADER_GC_PHASE:
			if RecvPhasePacket():
				return
		Packet.HEADER_GC_EMPIRE:
			if __RecvEmpirePacket():
				return
		Packet.HEADER_GC_LOGIN_SUCCESS3:
			if __RecvLoginSuccessPacket3():
				return
		Packet.HEADER_GC_LOGIN_SUCCESS4:
			if __RecvLoginSuccessPacket4():
				return
		Packet.HEADER_GC_PLAYER_CREATE_SUCCESS:
			if __RecvPlayerCreateSuccessPacket():
				return
		Packet.HEADER_GC_PLAYER_CREATE_FAILURE:
			if __RecvPlayerCreateFailurePacket():
				return
		Packet.HEADER_GC_PLAYER_DELETE_WRONG_SOCIAL_ID:
			if __RecvPlayerDestroyFailurePacket():
				return
		Packet.HEADER_GC_PLAYER_DELETE_SUCCESS:
			if __RecvPlayerDestroySuccessPacket():
				return
		Packet.HEADER_GC_CHANGE_NAME:
			if __RecvChangeName():
				return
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
		Packet.HEADER_GC_CHARACTER_GOLD_CHANGE:
			RecvPacket("TPacketGCGoldChange")
			return
		Packet.HEADER_GC_PLAYER_POINT_CHANGE:
			RecvPacket("TPacketGCPointChange")
			return
		Packet.HEADER_GC_PING:
			if RecvPingPacket():
				return

	RecvErrorPacket(header)


# PythonNetworkStreamPhaseSelect.cpp:161 CPythonNetworkStream::SendSelectEmpirePacket
func SendSelectEmpirePacket(dwEmpireID: int) -> bool:
	if not SendPacket("TPacketCGEmpire", {"bHeader": Packet.HEADER_CG_EMPIRE, "bEmpire": dwEmpireID & 0xFF}):
		return false
	SetEmpireID(dwEmpireID)
	return SendSequence()


# PythonNetworkStreamPhaseSelect.cpp:177 CPythonNetworkStream::SendSelectCharacterPacket
func SendSelectCharacterPacket(Index: int) -> bool:
	var SelectCharacterPacket := {"header": Packet.HEADER_CG_PLAYER_SELECT, "player_index": Index & 0xFF}
	if not SendPacket("TPacketCGSelectCharacter", SelectCharacterPacket):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseSelect.cpp:193 CPythonNetworkStream::SendDestroyCharacterPacket
func SendDestroyCharacterPacket(index: int, szPrivateCode: String) -> bool:
	var DestroyCharacterPacket := {
		"header": Packet.HEADER_CG_PLAYER_DESTROY,
		"index": index & 0xFF,
		"szPrivateCode": __StrNCpy(szPrivateCode, Packet.PRIVATE_CODE_LENGTH - 1),
	}
	if not SendPacket("TPacketCGDestroyCharacter", DestroyCharacterPacket):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseSelect.cpp:210 CPythonNetworkStream::SendCreateCharacterPacket
func SendCreateCharacterPacket(index: int, name: String, job: int, shape: int, byCON: int,
		byINT: int, bySTR: int, byDEX: int) -> bool:
	var createCharacterPacket := {
		"header": Packet.HEADER_CG_PLAYER_CREATE,
		"index": index & 0xFF,
		"name": __StrNCpy(name, Packet.CHARACTER_NAME_MAX_LEN),
		"job": job & 0xFF,
		"shape": shape & 0xFF,
		"CON": byCON & 0xFF,
		"INT": byINT & 0xFF,
		"STR": bySTR & 0xFF,
		"DEX": byDEX & 0xFF,
	}
	if not SendPacket("TPacketCGCreateCharacter", createCharacterPacket):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseSelect.cpp:233 CPythonNetworkStream::SendChangeNamePacket
func SendChangeNamePacket(index: int, name: String) -> bool:
	var ChangeNamePacket := {
		"header": Packet.HEADER_CG_CHANGE_NAME,
		"index": index & 0xFF,
		"name": __StrNCpy(name, Packet.CHARACTER_NAME_MAX_LEN),
	}
	if not SendPacket("TPacketCGChangeName", ChangeNamePacket):
		return false
	return SendSequence()


# PythonNetworkStreamPhaseSelect.cpp:249 CPythonNetworkStream::__RecvPlayerCreateSuccessPacket
func __RecvPlayerCreateSuccessPacket() -> bool:
	var kCreateSuccessPacket := RecvPacket("TPacketGCPlayerCreateSuccess")
	if kCreateSuccessPacket.is_empty():
		return false

	var slot := int(kCreateSuccessPacket["bAccountCharacterSlot"])
	if slot >= Packet.PLAYER_PER_ACCOUNT4:
		push_error("CPythonNetworkStream::RecvPlayerCreateSuccessPacket - OUT OF RANGE SLOT(%d) > PLATER_PER_ACCOUNT(%d)" % [slot, Packet.PLAYER_PER_ACCOUNT4])
		return true

	m_akSimplePlayerInfo[slot] = kCreateSuccessPacket["kSimplePlayerInfomation"]
	_CallPhaseWnd(PHASE_WINDOW_CREATE, "OnCreateSuccess")
	return true


# PythonNetworkStreamPhaseSelect.cpp:268 CPythonNetworkStream::__RecvPlayerCreateFailurePacket
func __RecvPlayerCreateFailurePacket() -> bool:
	var packet := RecvPacket("TPacketGCCreateFailure")
	if packet.is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_CREATE, "OnCreateFailure", [packet["bType"]])
	_CallPhaseWnd(PHASE_WINDOW_SELECT, "OnCreateFailure", [packet["bType"]])
	return true


# PythonNetworkStreamPhaseSelect.cpp:280 CPythonNetworkStream::__RecvPlayerDestroySuccessPacket.
# The original indexes its slot arrays with account_index unchecked (a Defect: a byte past
# PLAYER_PER_ACCOUNT4 writes outside them); a slot out of range is refused as the create
# success refuses one.
func __RecvPlayerDestroySuccessPacket() -> bool:
	var packet := RecvPacket("TPacketGCDestroyCharacterSuccess")
	if packet.is_empty():
		return false

	var account_index := int(packet["account_index"])
	if account_index >= Packet.PLAYER_PER_ACCOUNT4:
		push_error("CPythonNetworkStream::__RecvPlayerDestroySuccessPacket - OUT OF RANGE SLOT(%d)" % account_index)
		return true

	m_akSimplePlayerInfo[account_index] = _ZeroSimplePlayer()
	m_adwGuildID[account_index] = 0
	m_astrGuildName[account_index] = ""

	_CallPhaseWnd(PHASE_WINDOW_SELECT, "OnDeleteSuccess", [account_index])
	return true


# PythonNetworkStreamPhaseSelect.cpp:294 CPythonNetworkStream::__RecvPlayerDestroyFailurePacket
func __RecvPlayerDestroyFailurePacket() -> bool:
	if RecvPacket("TPacketGCBlank").is_empty():
		return false
	_CallPhaseWnd(PHASE_WINDOW_SELECT, "OnDeleteFailure")
	return true


# PythonNetworkStreamPhaseSelect.cpp:304 CPythonNetworkStream::__RecvChangeName
func __RecvChangeName() -> bool:
	var ChangeNamePacket := RecvPacket("TPacketGCChangeName")
	if ChangeNamePacket.is_empty():
		return false

	for i in Packet.PLAYER_PER_ACCOUNT4:
		if int(ChangeNamePacket["pid"]) == int(m_akSimplePlayerInfo[i]["dwID"]):
			m_akSimplePlayerInfo[i]["bChangeName"] = 0
			var name: PackedByteArray = (ChangeNamePacket["name"] as PackedByteArray).slice(0,
				Packet.CHARACTER_NAME_MAX_LEN)
			var szName: PackedByteArray = m_akSimplePlayerInfo[i]["szName"]
			szName = szName.duplicate()
			var end := name.find(0)
			for j in Packet.CHARACTER_NAME_MAX_LEN:
				szName[j] = 0 if (end >= 0 and j >= end) else name[j]
			m_akSimplePlayerInfo[i]["szName"] = szName
			_CallPhaseWnd(PHASE_WINDOW_SELECT, "OnChangeName", [i, Packet.CString(ChangeNamePacket["name"])])
			return true

	_CallPhaseWnd(PHASE_WINDOW_SELECT, "OnCreateFailure", [100])
	return true


# --- PythonNetworkStreamPhaseLoading.cpp ------------------------------------------------------


# PythonNetworkStreamPhaseLoading.cpp:11 CPythonNetworkStream::EnableChatInsultFilter
func EnableChatInsultFilter(isEnable: bool) -> void:
	m_isEnableChatInsultFilter = isEnable


# PythonNetworkStreamPhaseLoading.cpp:16 CPythonNetworkStream::__FilterInsult
func __FilterInsult(szLine: PackedByteArray) -> Variant:
	return _CallMember(m_kInsultChecker, "CInsultChecker", "FilterInsult", [szLine, szLine.size()])


# PythonNetworkStreamPhaseLoading.cpp:21 CPythonNetworkStream::IsChatInsultIn (the inverted
# test is the original's).
func IsChatInsultIn(c_szMsg: String) -> bool:
	if m_isEnableChatInsultFilter:
		return false
	return IsInsultIn(c_szMsg)


# PythonNetworkStreamPhaseLoading.cpp:29 CPythonNetworkStream::IsInsultIn
func IsInsultIn(c_szMsg: String) -> bool:
	var raw := Packet.CBytes(c_szMsg)
	# While CInsultChecker is not ported, _CallMember answers null: no insult list, so no insult
	# (the C++ checker with an empty list answers false). bool(null) would raise.
	var bInsult: Variant = _CallMember(m_kInsultChecker, "CInsultChecker", "IsInsultIn", [c_szMsg, raw.size()])
	return bInsult != null and bool(bInsult)


# PythonNetworkStreamPhaseLoading.cpp:34 CPythonNetworkStream::LoadInsultList
func LoadInsultList(c_szInsultListFileName: String) -> bool:
	var data: Variant = _CallInstance("CEterPackManager", "Get", [c_szInsultListFileName], null)
	if data == null or not (data is PackedByteArray):
		var tree := Engine.get_main_loop() as SceneTree
		var vfs: Node = tree.root.get_node_or_null("VFS") if tree != null and tree.root != null else null
		if vfs != null:
			var path := c_szInsultListFileName
			if not bool(vfs.call("file_exists", path)):
				var base := path.get_file()
				if bool(vfs.call("file_exists", "locale/insult/" + base)):
					path = "locale/insult/" + base
				elif bool(vfs.call("file_exists", "locale/insult/en.txt")):
					path = "locale/insult/en.txt"
			if bool(vfs.call("file_exists", path)):
				data = vfs.call("read_bytes", path)
	if data == null or not (data is PackedByteArray) or (data as PackedByteArray).is_empty():
		return false
	var kMemTextFileLoader: Object = _NewObject("CMemoryTextFileLoader")
	if kMemTextFileLoader != null:
		kMemTextFileLoader.call("Bind", (data as PackedByteArray).size(), data)
		_CallMember(m_kInsultChecker, "CInsultChecker", "Clear")
		for dwLineIndex in int(kMemTextFileLoader.call("GetLineCount")):
			var c_rstLine: Variant = kMemTextFileLoader.call("GetLineString", dwLineIndex)
			_CallMember(m_kInsultChecker, "CInsultChecker", "AppendInsult", [c_rstLine])
		return true
	var lines := (data as PackedByteArray).get_string_from_utf8().split("\n")
	_CallMember(m_kInsultChecker, "CInsultChecker", "Clear")
	for ln in lines:
		var clean := ln.strip_edges()
		if not clean.is_empty():
			_CallMember(m_kInsultChecker, "CInsultChecker", "AppendInsult", [clean])
	return true


# PythonNetworkStreamPhaseLoading.cpp:53 CPythonNetworkStream::LoadConvertTable
func LoadConvertTable(dwEmpireID: int, c_szFileName: String) -> bool:
	if dwEmpireID < 1 or dwEmpireID >= 4:
		return false

	var data: Variant = _CallInstance("CEterPackManager", "Get", [c_szFileName], null)
	if data == null or not (data is PackedByteArray):
		return false
	var pcData: PackedByteArray = data

	var dwEngCount := 26
	var dwHanCount := (0xc8 - 0xb0 + 1) * (0xfe - 0xa1 + 1)
	var dwHanSize := dwHanCount * 2
	var dwFileSize := dwEngCount * 2 + dwHanSize

	if pcData.size() < dwFileSize:
		return false

	m_aTextConvTable[dwEmpireID - 1] = {
		"acUpper": pcData.slice(0, dwEngCount),
		"acLower": pcData.slice(dwEngCount, dwEngCount * 2),
		"aacHan": pcData.slice(dwEngCount * 2, dwEngCount * 2 + dwHanSize),
	}
	return true


# PythonNetworkStreamPhaseLoading.cpp:82 CPythonNetworkStream::LoadingPhase
func LoadingPhase() -> void:
	var header := CheckPacket()
	if not header:
		return

	match header:
		Packet.HEADER_GC_PHASE:
			if RecvPhasePacket():
				return
		Packet.HEADER_GC_MAIN_CHARACTER:
			if RecvMainCharacter():
				return
		Packet.HEADER_GC_MAIN_CHARACTER2_EMPIRE:
			if RecvMainCharacter2_EMPIRE():
				return
		Packet.HEADER_GC_MAIN_CHARACTER3_BGM:
			if RecvMainCharacter3_BGM():
				return
		Packet.HEADER_GC_MAIN_CHARACTER4_BGM_VOL:
			if RecvMainCharacter4_BGM_VOL():
				return
		Packet.HEADER_GC_CHARACTER_UPDATE:
			if _CallGame("RecvCharacterUpdatePacket"):
				return
		Packet.HEADER_GC_PLAYER_POINTS:
			if __RecvPlayerPoints():
				return
		Packet.HEADER_GC_PLAYER_POINT_CHANGE:
			if _CallGame("RecvPointChange"):
				return
		Packet.HEADER_GC_CHARACTER_GOLD:
			if __RecvPlayerGold():
				return
		Packet.HEADER_GC_CHARACTER_GOLD_CHANGE:
			if _CallGame("RecvGoldChange"):
				return
		Packet.HEADER_GC_ITEM_SET:
			if _CallGame("RecvItemSetPacket"):
				return
		Packet.HEADER_GC_PING:
			if RecvPingPacket():
				return
		Packet.HEADER_GC_QUICKSLOT_ADD:
			if _CallGame("RecvQuickSlotAddPacket"):
				return
		Packet.HEADER_GC_HYBRIDCRYPT_KEYS:
			RecvHybridCryptKeyPacket()
			return
		Packet.HEADER_GC_HYBRIDCRYPT_SDB:
			RecvHybridCryptSDBPacket()
			return
		Packet.HEADER_GC_ENTITY:
			if RecvEntity():
				return
		_:
			_CallGame("GamePhase")
			return

	RecvErrorPacket(header)


# PythonNetworkStreamPhaseLoading.cpp:184 CPythonNetworkStream::SetLoadingPhase
func SetLoadingPhase() -> void:
	if "Loading" != m_strPhase:
		_RunLeave()

	m_strPhase = "Loading"

	m_dwChangingPhaseTime = ELTimer_GetMSec()
	m_phaseProcessFunc = LoadingPhase
	m_phaseLeaveFunc = __LeaveLoadingPhase

	_CallInstance("CPythonPlayer", "Clear")
	_CallInstance("CPythonPrivateShop", "Destroy")
	_CallInstance("CFlyingManager", "DeleteAllInstances")
	_CallInstance("CEffectManager", "DeleteAllInstances")

	__DirectEnterMode_Initialize()


# The body RecvMainCharacter, RecvMainCharacter2_EMPIRE, 3_BGM and 4_BGM_VOL share
# (Loading.cpp:216-229, :239-252, :261-276, :285-300).
func __SetMainCharacter(mainChrPacket: Dictionary, dwEmpire: int, c_szNameField: String) -> void:
	m_dwMainActorVID = mainChrPacket["dwVID"]
	m_dwMainActorRace = mainChrPacket["wRaceNum"]
	m_dwMainActorEmpire = dwEmpire
	m_dwMainActorSkillGroup = mainChrPacket["bySkillGroup"]

	_CallMember(m_rokNetActorMgr, "CNetworkActorManager", "SetMainActorVID", [m_dwMainActorVID])

	_CallInstance("CPythonPlayer", "SetName", [Packet.CString(mainChrPacket[c_szNameField])])
	_CallInstance("CPythonPlayer", "SetMainCharacterIndex", [GetMainActorVID()])


# PythonNetworkStreamPhaseLoading.cpp:210 CPythonNetworkStream::RecvMainCharacter
func RecvMainCharacter() -> bool:
	var MainChrPacket := RecvPacket("TPacketGCMainCharacter")
	if MainChrPacket.is_empty():
		return false
	__SetMainCharacter(MainChrPacket, 0, "szName")
	CWindow.CallHandler(m_poHandler, "HandleLoadingData", [MainChrPacket["lX"], MainChrPacket["lY"]])
	SendClientVersionPacket()
	return true


# PythonNetworkStreamPhaseLoading.cpp:233 CPythonNetworkStream::RecvMainCharacter2_EMPIRE
func RecvMainCharacter2_EMPIRE() -> bool:
	var mainChrPacket := RecvPacket("TPacketGCMainCharacter2_EMPIRE")
	if mainChrPacket.is_empty():
		return false
	__SetMainCharacter(mainChrPacket, mainChrPacket["byEmpire"], "szName")
	CWindow.CallHandler(m_poHandler, "HandleLoadingData", [mainChrPacket["lX"], mainChrPacket["lY"]])
	SendClientVersionPacket()
	return true


# PythonNetworkStreamPhaseLoading.cpp:255 CPythonNetworkStream::RecvMainCharacter3_BGM
func RecvMainCharacter3_BGM() -> bool:
	var mainChrPacket := RecvPacket("TPacketGCMainCharacter3_BGM")
	if mainChrPacket.is_empty():
		return false
	__SetMainCharacter(mainChrPacket, mainChrPacket["byEmpire"], "szUserName")
	__SetFieldMusicFileName(Packet.CString(mainChrPacket["szBGMName"]))
	CWindow.CallHandler(m_poHandler, "HandleLoadingData", [mainChrPacket["lX"], mainChrPacket["lY"]])
	SendClientVersionPacket()
	return true


# PythonNetworkStreamPhaseLoading.cpp:279 CPythonNetworkStream::RecvMainCharacter4_BGM_VOL
func RecvMainCharacter4_BGM_VOL() -> bool:
	var mainChrPacket := RecvPacket("TPacketGCMainCharacter4_BGM_VOL")
	if mainChrPacket.is_empty():
		return false
	__SetMainCharacter(mainChrPacket, mainChrPacket["byEmpire"], "szUserName")
	__SetFieldMusicFileInfo(Packet.CString(mainChrPacket["szBGMName"]), mainChrPacket["fBGMVol"])
	CWindow.CallHandler(m_poHandler, "HandleLoadingData", [mainChrPacket["lX"], mainChrPacket["lY"]])
	SendClientVersionPacket()
	return true


# PythonNetworkStreamPhaseLoading.cpp:307 CPythonNetworkStream::__SetFieldMusicFileName
func __SetFieldMusicFileName(musicName: String) -> void:
	gs_fieldMusic_fileName = musicName


# PythonNetworkStreamPhaseLoading.cpp:312 CPythonNetworkStream::__SetFieldMusicFileInfo
func __SetFieldMusicFileInfo(musicName: String, vol: float) -> void:
	gs_fieldMusic_fileName = musicName
	gs_fieldMusic_volume = vol


# PythonNetworkStreamPhaseLoading.cpp:318 CPythonNetworkStream::GetFieldMusicFileName
func GetFieldMusicFileName() -> String:
	return gs_fieldMusic_fileName


# PythonNetworkStreamPhaseLoading.cpp:323 CPythonNetworkStream::GetFieldMusicVolume
func GetFieldMusicVolume() -> float:
	return gs_fieldMusic_volume


# PythonNetworkStreamPhaseLoading.cpp:329 CPythonNetworkStream::__RecvPlayerPoints. The slot it
# writes is m_dwSelectedCharacterIndex, which only ConnectGameServer sets (a Quirk kept).
func __RecvPlayerPoints() -> bool:
	var PointsPacket := RecvPacket("TPacketGCPoints")
	if PointsPacket.is_empty():
		return false

	var points: Array = PointsPacket["points"]
	var info: Dictionary = m_akSimplePlayerInfo[m_dwSelectedCharacterIndex]
	for i in Packet.POINT_MAX_NUM:
		_CallInstance("CPythonPlayer", "SetStatus", [i, points[i]])
		var byValue := int(points[i]) & 0xFF
		if i == POINT_LEVEL:
			info["byLevel"] = byValue
		elif i == POINT_ST:
			info["byST"] = byValue
		elif i == POINT_HT:
			info["byHT"] = byValue
		elif i == POINT_DX:
			info["byDX"] = byValue
		elif i == POINT_IQ:
			info["byIQ"] = byValue

		if i == POINT_CONQUEROR_LEVEL:
			info["byConquerorLevel"] = byValue
		elif i == POINT_SUNGMA_STR:
			info["bySungmaStr"] = byValue
		elif i == POINT_SUNGMA_HP:
			info["bySungmaHp"] = byValue
		elif i == POINT_SUNGMA_MOVE:
			info["bySungmaMove"] = byValue
		elif i == POINT_SUNGMA_IMMUNE:
			info["bySungmaImmune"] = byValue

	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshStatus")
	return true


# PythonNetworkStreamPhaseLoading.cpp:372 CPythonNetworkStream::__RecvPlayerGold
func __RecvPlayerGold() -> bool:
	var GoldPacket := RecvPacket("TPacketGCGold")
	if GoldPacket.is_empty():
		return false
	_CallInstance("CPythonPlayer", "SetGold", [GoldPacket["gold"]])
	_CallPhaseWnd(PHASE_WINDOW_GAME, "RefreshStatus")
	return true


# PythonNetworkStreamPhaseLoading.cpp:386 CPythonNetworkStream::StartGame
func StartGame() -> void:
	m_isStartGame = true


# PythonNetworkStreamPhaseLoading.cpp:392 CPythonNetworkStream::SendEnterGame
func SendEnterGame() -> bool:
	if not SendPacket("TPacketCGEnterFrontGame", {"header": Packet.HEADER_CG_ENTERGAME}):
		return false
	if not SendSequence():
		return false
	__SendInternalBuffer()
	return true


# PythonNetworkStreamPhaseLoading.cpp:411 CPythonNetworkStream::RecvEntity. The original counts
# down an unsigned remainder by 28 until it is 0, so a wSize whose body is not a multiple of 28
# wraps it and reads the stream as entities until the buffer runs out (a Defect). Whole entries
# are read while they fit, and a remainder is skipped.
func RecvEntity() -> bool:
	var rkPacket := RecvPacket("TPacketGCEntity")
	if rkPacket.is_empty():
		return false

	var iEntrySize := Packet.SizeOf("TPacketEntityInfo")
	var iPacketSize := int(rkPacket["wSize"]) - Packet.SizeOf("TPacketGCEntity")
	while iPacketSize >= iEntrySize:
		var rkEntityInfo := RecvPacket("TPacketEntityInfo")
		if rkEntityInfo.is_empty():
			return false
		iPacketSize -= iEntrySize

		var wPart: Array = rkEntityInfo["wPart"]
		var rkCreateData := {
			"m_dwVID": rkEntityInfo["dwVID"],
			"m_dwRace": rkEntityInfo["dwRaceVNum"],
			"m_dwArmor": wPart[CHR_EQUIPPART_ARMOR],
			"m_dwWeapon": wPart[CHR_EQUIPPART_WEAPON],
			"m_dwHair": wPart[CHR_EQUIPPART_HAIR],
			"m_dwSash": wPart[CHR_EQUIPPART_SASH],
			"m_dwAura": wPart[CHR_EQUIPPART_AURA],
			"m_lPosX": rkEntityInfo["xPos"],
			"m_lPosY": rkEntityInfo["yPos"],
		}
		_CallInstance("CPythonCharacterManager", "CreateEntity", [rkEntityInfo["dwVID"], rkCreateData])
	if iPacketSize > 0:
		push_error("CPythonNetworkStream::RecvEntity - %d trailing bytes" % iPacketSize)
		Recv(iPacketSize)
	return true


# --- PythonNetworkStreamPhaseOffline.cpp ------------------------------------------------------


# PythonNetworkStreamPhaseOffline.cpp:6 CPythonNetworkStream::OffLinePhase
func OffLinePhase() -> void:
	var header := CheckPacket()
	if not header:
		return

	match header:
		Packet.HEADER_GC_PHASE:
			if RecvPhasePacket():
				return

	RecvErrorPacket(header)


# --- PythonNetworkStreamEvent.cpp -------------------------------------------------------------


# PythonNetworkStreamEvent.cpp:4 CPythonNetworkStream::OnRemoteDisconnect
func OnRemoteDisconnect() -> void:
	CWindow.CallHandler(m_poHandler, "SetLoginPhase", [])


# PythonNetworkStreamEvent.cpp:9 CPythonNetworkStream::OnDisconnect
func OnDisconnect() -> void:
	pass


# PythonNetworkStreamEvent.cpp:15 CPythonNetworkStream::OnScriptEventStart
func OnScriptEventStart(iSkin: int, iIndex: int) -> void:
	_CallPhaseWnd(PHASE_WINDOW_GAME, "OpenQuestWindow", [iSkin, iIndex])


# --- PythonNetworkStreamPhaseGame.cpp: the parts the phase machine needs ----------------------


# PythonNetworkStreamPhaseGame.cpp:113 CPythonNetworkStream::__RefreshStatus
func __RefreshStatus() -> void:
	m_isRefreshStatus = true


# PythonNetworkStreamPhaseGame.cpp:900 CPythonNetworkStream::__InitializeGamePhase
func __InitializeGamePhase() -> void:
	__ServerTimeSync_Initialize()

	m_isRefreshStatus = false
	m_isRefreshCharacterWnd = false
	m_isRefreshEquipmentWnd = false
	m_isRefreshInventoryWnd = false
	m_isRefreshExchangeWnd = false
	m_isRefreshSkillWnd = false
	m_isRefreshSafeboxWnd = false
	m_isRefreshMallWnd = false
	m_isRefreshMessengerWnd = false
	m_isRefreshGuildWndInfoPage = false
	m_isRefreshGuildWndBoardPage = false
	m_isRefreshGuildWndMemberPage = false
	m_isRefreshGuildWndMemberPageGradeComboBox = false
	m_isRefreshGuildWndSkillPage = false
	m_isRefreshGuildWndGradePage = false

	m_EmoticonStringVector.clear()

	m_pInstTarget = null


# PythonNetworkStreamPhaseGame.cpp:976 CPythonNetworkStream::SetGamePhase. GamePhase and
# __LeaveGamePhase are the game port's; IAbstractPlayer is CPythonPlayer.
func SetGamePhase() -> void:
	if "Game" != m_strPhase:
		_RunLeave()

	m_strPhase = "Game"

	m_dwChangingPhaseTime = ELTimer_GetMSec()
	m_phaseProcessFunc = _GamePhase
	m_phaseLeaveFunc = _LeaveGamePhase

	_CallInstance("CPythonPlayer", "SetMainCharacterIndex", [GetMainActorVID()])

	__RefreshStatus()


func _GamePhase() -> void:
	_CallGame("GamePhase")


# PythonNetworkStreamPhaseGame.cpp:4752 CPythonNetworkStream::SendClientVersionPacket (the europe
# branch: LocaleService_IsEUROPE and not LocaleService_IsYMIR).
func SendClientVersionPacket() -> bool:
	var filename := GetExcutedFileName()
	filename = filename.replace("\\", "/").get_file() # CFileNameHelper::NoPath
	filename = filename.replace("/", "\\") # CFileNameHelper::ChangeDosPath

	var kVersionPacket := {
		"header": Packet.HEADER_CG_CLIENT_VERSION2,
		"filename": __StrNCpy(filename, 32),
		"timestamp": __StrNCpy(CLIENT_VERSION_TIMESTAMP, 32),
	}
	if not SendPacket("TPacketCGClientVersion2", kVersionPacket):
		push_warning("SendClientReportPacket Error")
	return SendSequence()


# EterBase/Utils.cpp:576 GetExcutedFileName: GetModuleFileName(NULL) is the running executable.
static func GetExcutedFileName() -> String:
	return OS.get_executable_path()
