## Port of the Reference client's packet definitions (source/UserInterface/Packet.h), the part
## the network stream uses: the header values, the record layouts and a field-by-field codec.
## Every record is little-endian and packed (`#pragma pack(1)`), as the client's MSVC build lays
## it out. Each layout names its Packet.h line. A layout is a list of fields `[name, type, count]`
## (`count` 1 is a scalar, more is an array) or `[name, "c", bytes, count]` for `char[count][bytes]`.
## Types: u8 i8 u16 i16 u32 i32 i64 u64 f32, c (a raw char/BYTE array, kept as PackedByteArray, never
## decoded), or the name of a nested layout.
class_name Packet
extends RefCounted

# Packet.h:8-98 enum: the client-to-game headers the intro phases send.
const HEADER_CG_LOGIN := 1
const HEADER_CG_PLAYER_CREATE := 4
const HEADER_CG_PLAYER_DESTROY := 5
const HEADER_CG_PLAYER_SELECT := 6
const HEADER_CG_DIRECT_ENTER := 9
const HEADER_CG_ENTERGAME := 10
const HEADER_CG_EMPIRE := 90
const HEADER_CG_CHANGE_NAME := 106
const HEADER_CG_LOGIN2 := 109
const HEADER_CG_LOGIN3 := 111
const HEADER_CG_STATE_CHECKER := 206
const HEADER_CG_CLIENT_VERSION2 := 241
const HEADER_CG_TIME_SYNC := 252
const HEADER_CG_CLIENT_VERSION := 253
const HEADER_CG_PONG := 254
const HEADER_CG_HANDSHAKE := 255

# Packet.h:99-241 enum: every game-to-client header the client registers, and PANAMA_PACK.
const HEADER_GC_CHARACTER_ADD := 1
const HEADER_GC_CHARACTER_DEL := 2
const HEADER_GC_CHARACTER_MOVE := 3
const HEADER_GC_CHAT := 4
const HEADER_GC_SYNC_POSITION := 5
const HEADER_GC_LOGIN_SUCCESS3 := 6
const HEADER_GC_LOGIN_FAILURE := 7
const HEADER_GC_PLAYER_CREATE_SUCCESS := 8
const HEADER_GC_PLAYER_CREATE_FAILURE := 9
const HEADER_GC_PLAYER_DELETE_SUCCESS := 10
const HEADER_GC_PLAYER_DELETE_WRONG_SOCIAL_ID := 11
const HEADER_GC_STUN := 13
const HEADER_GC_DEAD := 14
const HEADER_GC_MAIN_CHARACTER := 15
const HEADER_GC_PLAYER_POINTS := 16
const HEADER_GC_PLAYER_POINT_CHANGE := 17
const HEADER_GC_CHANGE_SPEED := 18
const HEADER_GC_CHARACTER_UPDATE := 19
const HEADER_GC_ITEM_SET := 20
const HEADER_GC_ITEM_SET2 := 21
const HEADER_GC_ITEM_USE := 22
const HEADER_GC_ITEM_UPDATE := 25
const HEADER_GC_ITEM_GROUND_ADD := 26
const HEADER_GC_ITEM_GROUND_DEL := 27
const HEADER_GC_QUICKSLOT_ADD := 28
const HEADER_GC_QUICKSLOT_DEL := 29
const HEADER_GC_QUICKSLOT_SWAP := 30
const HEADER_GC_ITEM_OWNERSHIP := 31
const HEADER_GC_LOGIN_SUCCESS4 := 32
const HEADER_GC_WHISPER := 34
const HEADER_GC_MOTION := 36
const HEADER_GC_SHOP := 38
const HEADER_GC_SHOP_SIGN := 39
const HEADER_GC_DUEL_START := 40
const HEADER_GC_PVP := 41
const HEADER_GC_EXCHANGE := 42
const HEADER_GC_CHARACTER_POSITION := 43
const HEADER_GC_PING := 44
const HEADER_GC_SCRIPT := 45
const HEADER_GC_QUEST_CONFIRM := 46
const HEADER_GC_AUTO_SHAMAN_SKILL := 57
const HEADER_GC_TARGET_INFO := 58
const HEADER_GC_MOUNT := 61
const HEADER_GC_OWNERSHIP := 62
const HEADER_GC_TARGET := 63
const HEADER_GC_PICKUP_ITEM_SC := 64
const HEADER_GC_WARP := 65
const HEADER_GC_ADD_FLY_TARGETING := 69
const HEADER_GC_CREATE_FLY := 70
const HEADER_GC_FLY_TARGETING := 71
const HEADER_GC_SKILL_LEVEL := 72
const HEADER_GC_SKILL_COOLTIME_END := 73
const HEADER_GC_MESSENGER := 74
const HEADER_GC_GUILD := 75
const HEADER_GC_SKILL_LEVEL_NEW := 76
const HEADER_GC_PARTY_INVITE := 77
const HEADER_GC_PARTY_ADD := 78
const HEADER_GC_PARTY_UPDATE := 79
const HEADER_GC_PARTY_REMOVE := 80
const HEADER_GC_QUEST_INFO := 81
const HEADER_GC_REQUEST_MAKE_GUILD := 82
const HEADER_GC_PARTY_PARAMETER := 83
const HEADER_GC_SAFEBOX_MONEY_CHANGE := 84
const HEADER_GC_SAFEBOX_SET := 85
const HEADER_GC_SAFEBOX_DEL := 86
const HEADER_GC_SAFEBOX_WRONG_PASSWORD := 87
const HEADER_GC_SAFEBOX_SIZE := 88
const HEADER_GC_FISHING := 89
const HEADER_GC_EMPIRE := 90
const HEADER_GC_PARTY_LINK := 91
const HEADER_GC_PARTY_UNLINK := 92
const HEADER_GC_REFINE_INFORMATION := 95
const HEADER_GC_VIEW_EQUIP := 99
const HEADER_GC_TIME := 106
const HEADER_GC_CHANGE_NAME := 107
const HEADER_GC_DUNGEON := 110
const HEADER_GC_WALK_MODE := 111
const HEADER_GC_CHANGE_SKILL_GROUP := 112
const HEADER_GC_MAIN_CHARACTER2_EMPIRE := 113
const HEADER_GC_SEPCIAL_EFFECT := 114
const HEADER_GC_NPC_POSITION := 115
const HEADER_GC_CHARACTER_UPDATE2 := 117
const HEADER_GC_LOGIN_KEY := 118
const HEADER_GC_REFINE_INFORMATION_NEW := 119
const HEADER_GC_CHARACTER_ADD2 := 120
const HEADER_GC_CHANNEL := 121
const HEADER_GC_MALL_OPEN := 122
const HEADER_GC_TARGET_UPDATE := 123
const HEADER_GC_TARGET_DELETE := 124
const HEADER_GC_TARGET_CREATE_NEW := 125
const HEADER_GC_AFFECT_ADD := 126
const HEADER_GC_AFFECT_REMOVE := 127
const HEADER_GC_MALL_SET := 128
const HEADER_GC_MALL_DEL := 129
const HEADER_GC_LAND_LIST := 130
const HEADER_GC_LOVER_INFO := 131
const HEADER_GC_LOVE_POINT_UPDATE := 132
const HEADER_GC_DIG_MOTION := 134
const HEADER_GC_DAMAGE_INFO := 135
const HEADER_GC_CHAR_ADDITIONAL_INFO := 136
const HEADER_GC_MAIN_CHARACTER3_BGM := 137
const HEADER_GC_MAIN_CHARACTER4_BGM_VOL := 138
const HEADER_GC_BIOLOGIST := 140
const HEADER_GC_PREMIUM_PLAYERS := 141
const HEADER_GC_WORLD_BOSS := 148
const HEADER_GC_AUTH_SUCCESS := 150
const HEADER_GC_PANAMA_PACK := 151
const HEADER_GC_HYBRIDCRYPT_KEYS := 152
const HEADER_GC_HYBRIDCRYPT_SDB := 153
const HEADER_GC_EVENT_INFO := 155
const HEADER_GC_EVENT_RELOAD := 156
const HEADER_GC_EVENT_KW_SCORE := 157
const HEADER_GC_SWITCHBOT := 171
const HEADER_GC_PRIVATE_SHOP := 175
const HEADER_GC_DAILY_GIFT := 180
const HEADER_GC_SPECIFIC_EFFECT := 208
const HEADER_GC_DRAGON_SOUL_REFINE := 209
const HEADER_GC_DS_PLUS_CHANGE_ATTR_OPEN := 211
const HEADER_GC_DS_PLUS_CHANGE_ATTR_RESULT := 212
const HEADER_GC_UNK_213 := 213
const HEADER_GC_AURA := 214
const HEADER_GC_CUBE_RENEWAL := 221
const HEADER_GC_FISH_EVENT_INFO := 223
const HEADER_GC_CHARACTER_GOLD := 224
const HEADER_GC_CHARACTER_GOLD_CHANGE := 225
const HEADER_GC_REFINE_ELEMENT := 228
const HEADER_GC_SASH := 231
const HEADER_GC_CL := 234
const HEADER_GC_REQUEST_CHANGE_LANGUAGE := 245
const HEADER_GC_WHISPER_DETAILS := 246
const HEADER_GC_ENTITY := 249
const HEADER_GC_HANDSHAKE_OK := 252
const HEADER_GC_PHASE := 253
const HEADER_GC_BINDUDP := 254
const HEADER_GC_HANDSHAKE := 255

# Packet.h: the game-phase headers (the client-to-game and game-to-client enums and the later
# feature enums), each with its line.
const HEADER_CG_ATTACK := 2 # Packet.h:12
const HEADER_CG_CHAT := 3 # Packet.h:13
const HEADER_CG_CHARACTER_MOVE := 7 # Packet.h:17
const HEADER_CG_SYNC_POSITION := 8 # Packet.h:18
const HEADER_CG_ITEM_USE := 11 # Packet.h:21
const HEADER_CG_ITEM_DROP := 12 # Packet.h:22
const HEADER_CG_ITEM_MOVE := 13 # Packet.h:23
const HEADER_CG_ITEM_PICKUP := 15 # Packet.h:24
const HEADER_CG_QUICKSLOT_ADD := 16 # Packet.h:25
const HEADER_CG_QUICKSLOT_DEL := 17 # Packet.h:26
const HEADER_CG_QUICKSLOT_SWAP := 18 # Packet.h:27
const HEADER_CG_WHISPER := 19 # Packet.h:28
const HEADER_CG_ITEM_DROP2 := 20 # Packet.h:29
const HEADER_CG_ITEM_DESTROY := 21 # Packet.h:30
const HEADER_CG_ON_CLICK := 26 # Packet.h:31
const HEADER_CG_EXCHANGE := 27 # Packet.h:32
const HEADER_CG_CHARACTER_POSITION := 28 # Packet.h:33
const HEADER_CG_SCRIPT_ANSWER := 29 # Packet.h:34
const HEADER_CG_QUEST_INPUT_STRING := 30 # Packet.h:35
const HEADER_CG_QUEST_CONFIRM := 31 # Packet.h:36
const HEADER_CG_REQUEST_EVENT_QUEST := 32 # Packet.h:37
const HEADER_CG_PVP := 41 # Packet.h:38
const HEADER_CG_SHOP := 50 # Packet.h:39
const HEADER_CG_FLY_TARGETING := 51 # Packet.h:40
const HEADER_CG_USE_SKILL := 52 # Packet.h:41
const HEADER_CG_ADD_FLY_TARGETING := 53 # Packet.h:42
const HEADER_CG_SHOOT := 54 # Packet.h:43
const HEADER_CG_MYSHOP := 55 # Packet.h:44
const HEADER_CG_ITEM_USE_TO_ITEM := 60 # Packet.h:45
const HEADER_CG_TARGET := 61 # Packet.h:46
const HEADER_CG_WARP := 65 # Packet.h:47
const HEADER_CG_SCRIPT_BUTTON := 66 # Packet.h:48
const HEADER_CG_MESSENGER := 67 # Packet.h:49
const HEADER_CG_MALL_CHECKOUT := 69 # Packet.h:50
const HEADER_CG_SAFEBOX_CHECKIN := 70 # Packet.h:51
const HEADER_CG_SAFEBOX_CHECKOUT := 71 # Packet.h:52
const HEADER_CG_PARTY_INVITE := 72 # Packet.h:53
const HEADER_CG_PARTY_INVITE_ANSWER := 73 # Packet.h:54
const HEADER_CG_PARTY_REMOVE := 74 # Packet.h:55
const HEADER_CG_PARTY_SET_STATE := 75 # Packet.h:56
const HEADER_CG_PARTY_USE_SKILL := 76 # Packet.h:57
const HEADER_CG_SAFEBOX_ITEM_MOVE := 77 # Packet.h:58
const HEADER_CG_PARTY_PARAMETER := 78 # Packet.h:59
const HEADER_CG_GUILD := 80 # Packet.h:60
const HEADER_CG_ANSWER_MAKE_GUILD := 81 # Packet.h:61
const HEADER_CG_FISHING := 82 # Packet.h:62
const HEADER_CG_GIVE_ITEM := 83 # Packet.h:63
const HEADER_CG_REFINE := 96 # Packet.h:65
const HEADER_CG_MARK_LOGIN := 100 # Packet.h:66
const HEADER_CG_MARK_CRCLIST := 101 # Packet.h:67
const HEADER_CG_MARK_UPLOAD := 102 # Packet.h:68
const HEADER_CG_MARK_IDXLIST := 104 # Packet.h:69
const HEADER_CG_CRC_REPORT := 103 # Packet.h:70
const HEADER_CG_HACK := 105 # Packet.h:71
const HEADER_CG_DUNGEON := 110 # Packet.h:74
const HEADER_CG_GUILD_SYMBOL_UPLOAD := 112 # Packet.h:76
const HEADER_CG_GUILD_SYMBOL_CRC := 113 # Packet.h:77
const HEADER_CG_SCRIPT_SELECT_ITEM := 114 # Packet.h:78
const HEADER_CG_LOGIN4 := 115 # Packet.h:79
const HEADER_CG_REQUEST_EVENT_DATA := 117 # Packet.h:80
const HEADER_CG_SWITCHBOT := 171 # Packet.h:81
const HEADER_CG_AURA := 172 # Packet.h:82
const HEADER_CG_DAILY_GIFT := 180 # Packet.h:83
const HEADER_CG_DRAGON_SOUL_REFINE := 205 # Packet.h:84
const HEADER_CG_CUBE_RENEWAL := 220 # Packet.h:86
const ENVANTER_BLACK := 226 # Packet.h:87
const HEADER_CG_PRIVATE_SHOP := 236 # Packet.h:88
const HEADER_CG_WHISPER_DETAILS := 239 # Packet.h:89
const HEADER_CG_GAYA_SYSTEM := 241 # Packet.h:90
# The Reference value (Packet.h:91). The legacy server listens on 238 instead
# (server/server/game/packet.h:90), so a Reference language change never reached it;
# the Rewrite accepts both bytes (ledger 754, docs/PROTOCOL_NOTES.md).
const HEADER_CG_CHANGE_LANGUAGE := 245
const HEADER_CG_KEY_AGREEMENT := 251 # Packet.h:92
const HEADER_GC_ITEM_DROP := 23 # Packet.h:119
const HEADER_GC_ITEM_UNBIND_TIME := 33 # Packet.h:128
const HEADER_GC_ALERT := 35 # Packet.h:130
const HEADER_CG_TARGET_INFO_LOAD := 59 # Packet.h:148
const HEADER_GC_OBSERVER_ADD := 96 # Packet.h:178
const HEADER_GC_OBSERVER_REMOVE := 97 # Packet.h:179
const HEADER_GC_OBSERVER_MOVE := 98 # Packet.h:180
const HEADER_GC_MARK_BLOCK := 100 # Packet.h:182
const HEADER_GC_MARK_DIFF_DATA := 101 # Packet.h:183
const HEADER_GC_MARK_IDXLIST := 102 # Packet.h:184
const HEADER_GC_GUILD_SYMBOL_DATA := 133 # Packet.h:209
const HEADER_GC_RESPOND_CHANNELSTATUS := 210 # Packet.h:227
const HEADER_GC_KEY_AGREEMENT_COMPLETED := 250 # Packet.h:235
const HEADER_GC_KEY_AGREEMENT := 251 # Packet.h:236
const HEADER_CG_SASH := 230 # Packet.h:2869
const HEADER_CG_CL := 233 # Packet.h:2919
const HEADER_CG_FISH_EVENT_SEND := 219 # Packet.h:2954
const HEADER_CG_REFINE_ELEMENT := 227 # Packet.h:3147
const HEADER_CG_ATTR67_ADD := 169 # Packet.h:3168
const HEADER_CG_BIOLOGIST := 175 # Packet.h:3210
const HEADER_CG_PREMIUM_PLAYERS := 176 # Packet.h:3285
const HEADER_CG_INVENTORY_PROTECTED := 144 # Packet.h:3391
const HEADER_GC_BATTLE_PASS := 238 # Packet.h:3814
const HEADER_CG_WORLD_BOSS := 148 # Packet.h:3864

# Packet.h:243-256 and length.h: the lengths the intro records use.
const ID_MAX_NUM := 30
const PASS_MAX_NUM := 16
const CHARACTER_NAME_MAX_LEN := 24
const GUILD_NAME_MAX_LEN := 12
const PRIVATE_CODE_LENGTH := 8
const PLAYER_PER_ACCOUNT3 := 3
const PLAYER_PER_ACCOUNT4 := 4
const LOGIN_STATUS_MAX_LEN := 8
# StdAfx.h:42 POINT_MAX_NUM.
const POINT_MAX_NUM := 255
const ITEM_SOCKET_SLOT_MAX_NUM := 6 # GameType.h / ItemData.h:16
const ITEM_ATTRIBUTE_SLOT_MAX_NUM := 7 # GameType.h / ItemData.h:17
const SKILL_MAX_NUM := 255 # Packet.h:256

# Packet.h:1032 EPhase.
const PHASE_CLOSE := 0
const PHASE_HANDSHAKE := 1
const PHASE_LOGIN := 2
const PHASE_SELECT := 3
const PHASE_LOADING := 4
const PHASE_GAME := 5
const PHASE_DEAD := 6
const PHASE_AUTH := 10

const LAYOUTS := {
	# Packet.h:1109 TSimplePlayerInformation (70 bytes; ENABLE_SASH_SYSTEM, ENABLE_CONQUEROR_LEVEL).
	"TSimplePlayerInformation": [
		["dwID", "u32", 1], ["szName", "c", 25], ["byJob", "u8", 1], ["byLevel", "u8", 1],
		["dwPlayMinutes", "u32", 1], ["byST", "u8", 1], ["byHT", "u8", 1], ["byDX", "u8", 1],
		["byIQ", "u8", 1], ["wMainPart", "u16", 1], ["bChangeName", "u8", 1],
		["wHairPart", "u16", 1], ["wSashPart", "u16", 1], ["bDummy", "c", 4], ["x", "i32", 1],
		["y", "i32", 1], ["lAddr", "i32", 1], ["wPort", "u16", 1], ["bySkillGroup", "u8", 1],
		["byConquerorLevel", "u8", 1], ["bySungmaStr", "u8", 1], ["bySungmaHp", "u8", 1],
		["bySungmaMove", "u8", 1], ["bySungmaImmune", "u8", 1],
	],
	# Packet.h:425 TPacketCGLogin.
	"TPacketCGLogin": [["header", "u8", 1], ["name", "c", 31], ["pwd", "c", 17]],
	# Packet.h:434 TPacketCGLogin2.
	"TPacketCGLogin2": [
		["header", "u8", 1], ["name", "c", 31], ["login_key", "u32", 1],
		["adwClientKey", "u32", 4],
	],
	# Packet.h:445 TPacketCGLogin3 (69 bytes: DWORD bLanguage; the server reads 66).
	"TPacketCGLogin3": [
		["header", "u8", 1], ["name", "c", 31], ["pwd", "c", 17], ["adwClientKey", "u32", 4],
		["bLanguage", "u32", 1],
	],
	# Packet.h:453 TPacketCGDirectEnter.
	"TPacketCGDirectEnter": [
		["bHeader", "u8", 1], ["login", "c", 31], ["passwd", "c", 17], ["index", "u8", 1],
	],
	# Packet.h:459 TPacketCGSelectCharacter.
	"TPacketCGSelectCharacter": [["header", "u8", 1], ["player_index", "u8", 1]],
	# Packet.h:493 TPacketCGEnterFrontGame.
	"TPacketCGEnterFrontGame": [["header", "u8", 1]],
	# Packet.h:974 TPacketCGChangeName.
	"TPacketCGChangeName": [["header", "u8", 1], ["index", "u8", 1], ["name", "c", 25]],
	# Packet.h:988 TPacketCGClientVersion2.
	"TPacketCGClientVersion2": [
		["header", "u8", 1], ["filename", "c", 33], ["timestamp", "c", 33],
	],
	# Packet.h:1052 TPacketGCPhase.
	"TPacketGCPhase": [["header", "u8", 1], ["phase", "u8", 1]],
	# Packet.h:1057 TPacketGCBlank.
	"TPacketGCBlank": [["header", "u8", 1]],
	# Packet.h:1071 TPacketGCHandshake; the client echoes it as its own handshake and time sync.
	"TPacketGCHandshake": [
		["header", "u8", 1], ["dwHandshake", "u32", 1], ["dwTime", "u32", 1], ["lDelta", "i32", 1],
	],
	"TPacketCGHandshake": [
		["header", "u8", 1], ["dwHandshake", "u32", 1], ["dwTime", "u32", 1], ["lDelta", "i32", 1],
	],
	# Packet.h:1078 TPacketGCBindUDP.
	"TPacketGCBindUDP": [["header", "u8", 1], ["addr", "u32", 1], ["port", "u16", 1]],
	# Packet.h:1084 TDynamicSizePacketHeader.
	"TDynamicSizePacketHeader": [["header", "u8", 1], ["size", "u16", 1]],
	# Packet.h:1119 TPacketGCLoginSuccess3.
	"TPacketGCLoginSuccess3": [
		["header", "u8", 1], ["akSimplePlayerInformation", "TSimplePlayerInformation", 3],
		["guild_id", "u32", 3], ["guild_name", "c", 13, 3], ["handle", "u32", 1],
		["random_key", "u32", 1],
	],
	# Packet.h:1129 TPacketGCLoginSuccess4.
	"TPacketGCLoginSuccess4": [
		["header", "u8", 1], ["akSimplePlayerInformation", "TSimplePlayerInformation", 4],
		["guild_id", "u32", 4], ["guild_name", "c", 13, 4], ["handle", "u32", 1],
		["random_key", "u32", 1],
	],
	# Packet.h:1136 TPacketGCLoginFailure.
	"TPacketGCLoginFailure": [["header", "u8", 1], ["szStatus", "c", 9]],
	# Packet.h:1149 TPacketCGCreateCharacter.
	"TPacketCGCreateCharacter": [
		["header", "u8", 1], ["index", "u8", 1], ["name", "c", 25], ["job", "u16", 1],
		["shape", "u8", 1], ["CON", "u8", 1], ["INT", "u8", 1], ["STR", "u8", 1],
		["DEX", "u8", 1],
	],
	# Packet.h:1156 TPacketGCPlayerCreateSuccess.
	"TPacketGCPlayerCreateSuccess": [
		["header", "u8", 1], ["bAccountCharacterSlot", "u8", 1],
		["kSimplePlayerInfomation", "TSimplePlayerInformation", 1],
	],
	# Packet.h:1162 TPacketGCCreateFailure.
	"TPacketGCCreateFailure": [["header", "u8", 1], ["bType", "u8", 1]],
	# Packet.h:1169 TPacketCGDestroyCharacter.
	"TPacketCGDestroyCharacter": [
		["header", "u8", 1], ["index", "u8", 1], ["szPrivateCode", "c", 8],
	],
	# Packet.h:1175 TPacketGCDestroyCharacterSuccess.
	"TPacketGCDestroyCharacterSuccess": [["header", "u8", 1], ["account_index", "u8", 1]],
	# Packet.h:1437 TPacketGCMainCharacter (45 bytes; the server's header 15 record is 46).
	"TPacketGCMainCharacter": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["wRaceNum", "u16", 1], ["szName", "c", 25],
		["lX", "i32", 1], ["lY", "i32", 1], ["lZ", "i32", 1], ["bySkillGroup", "u8", 1],
	],
	# Packet.h:1449 TPacketGCMainCharacter2_EMPIRE.
	"TPacketGCMainCharacter2_EMPIRE": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["wRaceNum", "u16", 1], ["szName", "c", 25],
		["lX", "i32", 1], ["lY", "i32", 1], ["lZ", "i32", 1], ["byEmpire", "u8", 1],
		["bySkillGroup", "u8", 1],
	],
	# Packet.h:1465 TPacketGCMainCharacter3_BGM.
	"TPacketGCMainCharacter3_BGM": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["wRaceNum", "u16", 1],
		["szUserName", "c", 25], ["szBGMName", "c", 25], ["lX", "i32", 1], ["lY", "i32", 1],
		["lZ", "i32", 1], ["byEmpire", "u8", 1], ["bySkillGroup", "u8", 1],
	],
	# Packet.h:1482 TPacketGCMainCharacter4_BGM_VOL.
	"TPacketGCMainCharacter4_BGM_VOL": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["wRaceNum", "u16", 1],
		["szUserName", "c", 25], ["szBGMName", "c", 25], ["fBGMVol", "f32", 1],
		["lX", "i32", 1], ["lY", "i32", 1], ["lZ", "i32", 1], ["byEmpire", "u8", 1],
		["bySkillGroup", "u8", 1],
	],
	# Packet.h:1738 TPacketGCPoints.
	"TPacketGCPoints": [["header", "u8", 1], ["points", "i64", 255]],
	# Packet.h:1749 TPacketGCPointChange (`int header`: 25 bytes).
	"TPacketGCPointChange": [
		["header", "i32", 1], ["dwVID", "u32", 1], ["Type", "u8", 1], ["amount", "i64", 1],
		["value", "i64", 1],
	],
	# Packet.h:1982 TPacketGCPing.
	"TPacketGCPing": [["header", "u8", 1]],
	# Packet.h:1987 TPacketCGPong.
	"TPacketCGPong": [["bHeader", "u8", 1]],
	# Packet.h:2255 TPacketCGEmpire.
	"TPacketCGEmpire": [["bHeader", "u8", 1], ["bEmpire", "u8", 1]],
	# Packet.h:2261 TPacketGCEmpire.
	"TPacketGCEmpire": [["bHeader", "u8", 1], ["bEmpire", "u8", 1]],
	# Packet.h:2533 TPacketGCChangeName.
	"TPacketGCChangeName": [["header", "u8", 1], ["pid", "u32", 1], ["name", "c", 25]],
	# Packet.h:2550 TPacketGCLoginKey.
	"TPacketGCLoginKey": [["bHeader", "u8", 1], ["dwLoginKey", "u32", 1]],
	# Packet.h:2557 TPacketGCAuthSuccess.
	"TPacketGCAuthSuccess": [
		["bHeader", "u8", 1], ["dwLoginKey", "u32", 1], ["bResult", "u8", 1],
	],
	# Packet.h:2702 TPacketGCPanamaPack.
	"TPacketGCPanamaPack": [["bHeader", "u8", 1], ["szPackName", "c", 256], ["abIV", "c", 32]],
	# Packet.h:2717 and :2735 the fixed head of TPacketGCHybridCryptKeys and TPacketGCHybridSDB
	# (GetFixedHeaderSize: BYTE + WORD + int).
	"TPacketGCHybridCryptKeys": [
		["bHeader", "u8", 1], ["wDynamicPacketSize", "u16", 1], ["iKeyStreamLen", "i32", 1],
	],
	"TPacketGCHybridSDB": [
		["bHeader", "u8", 1], ["wDynamicPacketSize", "u16", 1], ["iSDBStreamLen", "i32", 1],
	],
	# Packet.h:3056 TPacketGCGold.
	"TPacketGCGold": [["header", "u8", 1], ["gold", "u64", 1]],
	# Packet.h:3064 TPacketGCGoldChange (`int header`: 24 bytes).
	"TPacketGCGoldChange": [
		["header", "i32", 1], ["dwVID", "u32", 1], ["amount", "i64", 1], ["value", "u64", 1],
	],
	# Packet.h:3374 TPacketGCEntity.
	"TPacketGCEntity": [["bHeader", "u8", 1], ["wSize", "u16", 1]],
	# Packet.h:3379 TPacketEntityInfo (CHR_EQUIPPART_NUM 6 with ENABLE_SASH_SYSTEM and
	# ENABLE_AURA_SYSTEM).
	"TPacketEntityInfo": [
		["dwVID", "u32", 1], ["dwRaceVNum", "u32", 1], ["wPart", "u16", 6], ["xPos", "i32", 1],
		["yPos", "i32", 1],
	],
	# The game-phase records and the GameType.h records they nest, generated from a clang
	# i686-pc-windows-msvc record-layout dump of Packet.h under the release switches; each size is
	# that dump's sizeof.
	# GameType.h:422 TItemPos (3 bytes).
	"TItemPos": [["window_type", "u8", 1], ["cell", "u16", 1]],
	# GameType.h:575 TAttr67AddData (6 bytes).
	"TAttr67AddData": [
		["wRegistItemPos", "u16", 1], ["byMaterialCount", "u8", 1], ["wSupportItemPos", "u16", 1],
		["bySupportItemCount", "u8", 1],
	],
	# GameType.h:585 TQuickSlot (2 bytes).
	"TQuickSlot": [["Type", "u8", 1], ["Position", "u8", 1]],
	# GameType.h:591 TPlayerItemAttribute (3 bytes).
	"TPlayerItemAttribute": [["bType", "u8", 1], ["sValue", "i16", 1]],
	# GameType.h:597 TItemData (67 bytes).
	"TItemData": [
		["vnum", "u32", 1], ["count", "u16", 1], ["dwRefineElement", "u32", 1],
		["transmutation", "u32", 1], ["flags", "u32", 1], ["anti_flags", "u32", 1],
		["alSockets", "i32", 6], ["aAttr", "TPlayerItemAttribute", 7],
	],
	# GameType.h:613 TShopItemData (73 bytes).
	"TShopItemData": [
		["vnum", "u32", 1], ["price", "u64", 1], ["count", "u16", 1], ["display_pos", "u8", 1],
		["dwRefineElement", "u32", 1], ["alSockets", "i32", 6],
		["aAttr", "TPlayerItemAttribute", 7], ["transmutation", "u32", 1], ["price_type", "u8", 1],
		["price_vnum", "u32", 1],
	],
	# Packet.h:305 TPacketCGMarkLogin (9 bytes).
	"TPacketCGMarkLogin": [["header", "u8", 1], ["handle", "u32", 1], ["random_key", "u32", 1]],
	# Packet.h:312 TPacketCGMarkUpload (773 bytes).
	"TPacketCGMarkUpload": [["header", "u8", 1], ["gid", "u32", 1], ["image", "u8", 768]],
	# Packet.h:319 TPacketCGMarkIDXList (1 bytes).
	"TPacketCGMarkIDXList": [["header", "u8", 1]],
	# Packet.h:324 TPacketCGMarkCRCList (322 bytes).
	"TPacketCGMarkCRCList": [["header", "u8", 1], ["imgIdx", "u8", 1], ["crclist", "u32", 80]],
	# Packet.h:332 TPacketGCOpenDragonSoulChangeAttr (1 bytes).
	"TPacketGCOpenDragonSoulChangeAttr": [["header", "u8", 1]],
	# Packet.h:337 TPacketGCDragonSoulChangeAttrResult (2 bytes).
	"TPacketGCDragonSoulChangeAttrResult": [["header", "u8", 1], ["result", "u8", 1]],
	# Packet.h:344 TPacketGCMarkIDXList (7 bytes).
	"TPacketGCMarkIDXList": [["header", "u8", 1], ["bufSize", "u32", 1], ["count", "u16", 1]],
	# Packet.h:352 TPacketGCMarkBlock (10 bytes).
	"TPacketGCMarkBlock": [
		["header", "u8", 1], ["bufSize", "u32", 1], ["imgIdx", "u8", 1], ["count", "u32", 1],
	],
	# Packet.h:361 TPacketCGSymbolUpload (7 bytes).
	"TPacketCGSymbolUpload": [["header", "u8", 1], ["size", "u16", 1], ["handle", "u32", 1]],
	# Packet.h:368 TPacketCGSymbolCRC (13 bytes).
	"TPacketCGSymbolCRC": [
		["header", "u8", 1], ["dwGuildID", "u32", 1], ["dwCRC", "u32", 1], ["dwSize", "u32", 1],
	],
	# Packet.h:376 TPacketGCGuildSymbolData (7 bytes).
	"TPacketGCGuildSymbolData": [["header", "u8", 1], ["size", "u16", 1], ["guild_id", "u32", 1]],
	# Packet.h:386 TPacketGCObserverAdd (9 bytes).
	"TPacketGCObserverAdd": [
		["header", "u8", 1], ["vid", "u32", 1], ["x", "u16", 1], ["y", "u16", 1],
	],
	# Packet.h:394 TPacketGCObserverMove (9 bytes).
	"TPacketGCObserverMove": [
		["header", "u8", 1], ["vid", "u32", 1], ["x", "u16", 1], ["y", "u16", 1],
	],
	# Packet.h:403 TPacketGCObserverRemove (5 bytes).
	"TPacketGCObserverRemove": [["header", "u8", 1], ["vid", "u32", 1]],
	# Packet.h:413 TPacketCGCheckin (49 bytes).
	"TPacketCGCheckin": [["header", "u8", 1], ["name", "c", 31], ["pwd", "c", 17]],
	# Packet.h:461 TPacketCGAttack (8 bytes).
	"TPacketCGAttack": [
		["header", "u8", 1], ["bType", "u8", 1], ["dwVictimVID", "u32", 1],
		["bCRCMagicCubeProcPiece", "u8", 1], ["bCRCMagicCubeFilePiece", "u8", 1],
	],
	# Packet.h:470 TPacketCGChat (4 bytes).
	"TPacketCGChat": [["header", "u8", 1], ["length", "u16", 1], ["type", "u8", 1]],
	# Packet.h:477 TPacketCGWhisper (28 bytes).
	"TPacketCGWhisper": [["bHeader", "u8", 1], ["wSize", "u16", 1], ["szNameTo", "c", 25]],
	# Packet.h:495 TPacketCGItemUse (4 bytes).
	"TPacketCGItemUse": [["header", "u8", 1], ["pos", "TItemPos", 1]],
	# Packet.h:501 TPacketCGItemUseToItem (7 bytes).
	"TPacketCGItemUseToItem": [
		["header", "u8", 1], ["source_pos", "TItemPos", 1], ["target_pos", "TItemPos", 1],
	],
	# Packet.h:508 TPacketCGItemDrop (8 bytes).
	"TPacketCGItemDrop": [["header", "u8", 1], ["pos", "TItemPos", 1], ["elk", "u32", 1]],
	# Packet.h:515 TPacketCGItemDrop2 (10 bytes).
	"TPacketCGItemDrop2": [
		["header", "u8", 1], ["pos", "TItemPos", 1], ["gold", "u32", 1], ["count", "u16", 1],
	],
	# Packet.h:523 TPacketCGItemDestroy (4 bytes).
	"TPacketCGItemDestroy": [["header", "u8", 1], ["pos", "TItemPos", 1]],
	# Packet.h:529 TPacketCGItemMove (9 bytes).
	"TPacketCGItemMove": [
		["header", "u8", 1], ["pos", "TItemPos", 1], ["change_pos", "TItemPos", 1],
		["num", "u16", 1],
	],
	# Packet.h:538 TPacketCGEnvanter (1 bytes).
	"TPacketCGEnvanter": [["header", "u8", 1]],
	# Packet.h:543 TPacketCGItemPickUp (5 bytes).
	"TPacketCGItemPickUp": [["header", "u8", 1], ["vid", "u32", 1]],
	# Packet.h:549 TPacketCGQuickSlotAdd (4 bytes).
	"TPacketCGQuickSlotAdd": [["header", "u8", 1], ["pos", "u8", 1], ["slot", "TQuickSlot", 1]],
	# Packet.h:556 TPacketCGQuickSlotDel (2 bytes).
	"TPacketCGQuickSlotDel": [["header", "u8", 1], ["pos", "u8", 1]],
	# Packet.h:562 TPacketCGQuickSlotSwap (3 bytes).
	"TPacketCGQuickSlotSwap": [["header", "u8", 1], ["pos", "u8", 1], ["change_pos", "u8", 1]],
	# Packet.h:569 TPacketCGOnClick (5 bytes).
	"TPacketCGOnClick": [["header", "u8", 1], ["vid", "u32", 1]],
	# Packet.h:584 TPacketCGShop (2 bytes).
	"TPacketCGShop": [["header", "u8", 1], ["subheader", "u8", 1]],
	# Packet.h:600 TPacketCGExchange (14 bytes).
	"TPacketCGExchange": [
		["header", "u8", 1], ["subheader", "u8", 1], ["arg1", "u64", 1], ["arg2", "u8", 1],
		["Pos", "TItemPos", 1],
	],
	# Packet.h:613 TPacketCGPosition (2 bytes).
	"TPacketCGPosition": [["header", "u8", 1], ["position", "u8", 1]],
	# Packet.h:619 TPacketCGScriptAnswer (2 bytes).
	"TPacketCGScriptAnswer": [["header", "u8", 1], ["answer", "u8", 1]],
	# Packet.h:625 TPacketCGScriptButton (5 bytes).
	"TPacketCGScriptButton": [["header", "u8", 1], ["idx", "u32", 1]],
	# Packet.h:631 TPacketCGTarget (5 bytes).
	"TPacketCGTarget": [["header", "u8", 1], ["dwVID", "u32", 1]],
	# Packet.h:637 TPacketCGMove (16 bytes).
	"TPacketCGMove": [
		["bHeader", "u8", 1], ["bFunc", "u8", 1], ["bArg", "u8", 1], ["bRot", "u8", 1],
		["lX", "i32", 1], ["lY", "i32", 1], ["dwTime", "u32", 1],
	],
	# Packet.h:648 TPacketCGSyncPositionElement (12 bytes).
	"TPacketCGSyncPositionElement": [["dwVID", "u32", 1], ["lX", "i32", 1], ["lY", "i32", 1]],
	# Packet.h:655 TPacketCGSyncPosition (3 bytes).
	"TPacketCGSyncPosition": [["bHeader", "u8", 1], ["wSize", "u16", 1]],
	# Packet.h:661 TPacketCGFlyTargeting (13 bytes).
	"TPacketCGFlyTargeting": [
		["bHeader", "u8", 1], ["dwTargetVID", "u32", 1], ["lX", "i32", 1], ["lY", "i32", 1],
	],
	# Packet.h:669 TPacketGCFlyTargeting (17 bytes).
	"TPacketGCFlyTargeting": [
		["bHeader", "u8", 1], ["dwShooterVID", "u32", 1], ["dwTargetVID", "u32", 1],
		["lX", "i32", 1], ["lY", "i32", 1],
	],
	# Packet.h:678 TPacketCGShoot (2 bytes).
	"TPacketCGShoot": [["bHeader", "u8", 1], ["bType", "u8", 1]],
	# Packet.h:684 TPacketCGWarp (1 bytes).
	"TPacketCGWarp": [["bHeader", "u8", 1]],
	# Packet.h:705 TPacketGCMessenger (4 bytes).
	"TPacketGCMessenger": [["header", "u8", 1], ["size", "u16", 1], ["subheader", "u8", 1]],
	# Packet.h:713 TPacketGCMessengerTeamListOffline (2 bytes).
	"TPacketGCMessengerTeamListOffline": [["connected", "u8", 1], ["length", "u8", 1]],
	# Packet.h:719 TPacketGCMessengerTeamListOnline (2 bytes).
	"TPacketGCMessengerTeamListOnline": [["connected", "u8", 1], ["length", "u8", 1]],
	# Packet.h:727 TPacketGCMessengerListOffline (2 bytes).
	"TPacketGCMessengerListOffline": [["connected", "u8", 1], ["length", "u8", 1]],
	# Packet.h:739 TPacketGCMessengerListOnline (2 bytes).
	"TPacketGCMessengerListOnline": [["connected", "u8", 1], ["length", "u8", 1]],
	# Packet.h:746 TPacketGCMessengerLogin (1 bytes).
	"TPacketGCMessengerLogin": [["length", "u8", 1]],
	# Packet.h:753 TPacketGCMessengerLogout (1 bytes).
	"TPacketGCMessengerLogout": [["length", "u8", 1]],
	# Packet.h:765 TPacketCGMessenger (2 bytes).
	"TPacketCGMessenger": [["header", "u8", 1], ["subheader", "u8", 1]],
	# Packet.h:771 TPacketCGMessengerRemove (1 bytes).
	"TPacketCGMessengerRemove": [["length", "u8", 1]],
	# Packet.h:782 TPacketCGSafeboxMoney (6 bytes).
	"TPacketCGSafeboxMoney": [["bHeader", "u8", 1], ["bState", "u8", 1], ["dwMoney", "u32", 1]],
	# Packet.h:789 TPacketCGSafeboxCheckout (8 bytes).
	"TPacketCGSafeboxCheckout": [
		["bHeader", "u8", 1], ["bSafePos", "u32", 1], ["ItemPos", "TItemPos", 1],
	],
	# Packet.h:800 TPacketCGSafeboxCheckin (8 bytes).
	"TPacketCGSafeboxCheckin": [
		["bHeader", "u8", 1], ["bSafePos", "u32", 1], ["ItemPos", "TItemPos", 1],
	],
	# Packet.h:811 TPacketCGMallCheckout (8 bytes).
	"TPacketCGMallCheckout": [
		["bHeader", "u8", 1], ["bMallPos", "u32", 1], ["ItemPos", "TItemPos", 1],
	],
	# Packet.h:825 TPacketCGUseSkill (9 bytes).
	"TPacketCGUseSkill": [["bHeader", "u8", 1], ["dwVnum", "u32", 1], ["dwTargetVID", "u32", 1]],
	# Packet.h:832 TPacketCGPartyInvite (5 bytes).
	"TPacketCGPartyInvite": [["header", "u8", 1], ["vid", "u32", 1]],
	# Packet.h:838 TPacketCGPartyInviteAnswer (6 bytes).
	"TPacketCGPartyInviteAnswer": [
		["header", "u8", 1], ["leader_pid", "u32", 1], ["accept", "u8", 1],
	],
	# Packet.h:845 TPacketCGPartyRemove (5 bytes).
	"TPacketCGPartyRemove": [["header", "u8", 1], ["pid", "u32", 1]],
	# Packet.h:851 TPacketCGPartySetState (7 bytes).
	"TPacketCGPartySetState": [
		["byHeader", "u8", 1], ["dwVID", "u32", 1], ["byState", "u8", 1], ["byFlag", "u8", 1],
	],
	# Packet.h:859 TPacketGCPartyLink (9 bytes).
	"TPacketGCPartyLink": [["header", "u8", 1], ["pid", "u32", 1], ["vid", "u32", 1]],
	# Packet.h:866 TPacketGCPartyUnlink (9 bytes).
	"TPacketGCPartyUnlink": [["header", "u8", 1], ["pid", "u32", 1], ["vid", "u32", 1]],
	# Packet.h:873 TPacketCGPartyUseSkill (6 bytes).
	"TPacketCGPartyUseSkill": [
		["byHeader", "u8", 1], ["bySkillIndex", "u8", 1], ["dwTargetVID", "u32", 1],
	],
	# Packet.h:899 TPacketCGGuild (2 bytes).
	"TPacketCGGuild": [["byHeader", "u8", 1], ["bySubHeader", "u8", 1]],
	# Packet.h:905 TPacketCGAnswerMakeGuild (14 bytes).
	"TPacketCGAnswerMakeGuild": [["header", "u8", 1], ["guild_name", "c", 13]],
	# Packet.h:911 TPacketCGGiveItem (9 bytes).
	"TPacketCGGiveItem": [
		["byHeader", "u8", 1], ["dwTargetVID", "u32", 1], ["ItemPos", "TItemPos", 1],
		["byItemCount", "u8", 1],
	],
	# Packet.h:919 TPacketCGHack (257 bytes).
	"TPacketCGHack": [["bHeader", "u8", 1], ["szBuf", "c", 256]],
	# Packet.h:925 TPacketCGDungeon (3 bytes).
	"TPacketCGDungeon": [["bHeader", "u8", 1], ["size", "u16", 1]],
	# Packet.h:932 TShopItemTable (68 bytes).
	"TShopItemTable": [
		["vnum", "u32", 1], ["count", "u16", 1], ["pos", "TItemPos", 1], ["price", "u64", 1],
		["display_pos", "u8", 1], ["alSockets", "i32", 6], ["aAttr", "TPlayerItemAttribute", 7],
		["price_type", "u8", 1], ["price_vnum", "u32", 1],
	],
	# Packet.h:956 TPacketCGMyShop (35 bytes).
	"TPacketCGMyShop": [["bHeader", "u8", 1], ["szSign", "c", 33], ["bCount", "u8", 1]],
	# Packet.h:963 TPacketCGRefine (3 bytes).
	"TPacketCGRefine": [["header", "u8", 1], ["pos", "u8", 1], ["type", "u8", 1]],
	# Packet.h:976 TPacketCGClientVersion (67 bytes).
	"TPacketCGClientVersion": [["header", "u8", 1], ["filename", "c", 33], ["timestamp", "c", 33]],
	# Packet.h:990 TPacketCGCRCReport (14 bytes).
	"TPacketCGCRCReport": [
		["header", "u8", 1], ["byPackMode", "u8", 1], ["dwBinaryCRC32", "u32", 1],
		["dwProcessCRC32", "u32", 1], ["dwRootPackCRC32", "u32", 1],
	],
	# Packet.h:1005 TPacketCGPartyParameter (2 bytes).
	"TPacketCGPartyParameter": [["bHeader", "u8", 1], ["bDistributeMode", "u8", 1]],
	# Packet.h:1011 TPacketCGQuestInputString (66 bytes).
	"TPacketCGQuestInputString": [["bHeader", "u8", 1], ["szString", "c", 65]],
	# Packet.h:1017 TPacketCGQuestConfirm (6 bytes).
	"TPacketCGQuestConfirm": [["header", "u8", 1], ["answer", "u8", 1], ["requestPID", "u32", 1]],
	# Packet.h:1024 TPacketCGScriptSelectItem (5 bytes).
	"TPacketCGScriptSelectItem": [["header", "u8", 1], ["selection", "u32", 1]],
	# Packet.h:1059 TPacketGCBlankDynamic (3 bytes).
	"TPacketGCBlankDynamic": [["header", "u8", 1], ["size", "u16", 1]],
	# Packet.h:1213 TPacketGCCharacterAdditionalInfo (70 bytes).
	"TPacketGCCharacterAdditionalInfo": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["name", "c", 25], ["awPart", "u16", 6],
		["bEmpire", "u8", 1], ["dwGuildID", "u32", 1], ["dwLevel", "u32", 1],
		["dwConquerorLevel", "u32", 1], ["sAlignment", "i16", 1], ["bPKMode", "u8", 1],
		["dwMountVnum", "u32", 1], ["bRefineElementType", "u8", 1], ["dwNewIsGuildName", "u8", 1],
		["byPremium", "u8", 1], ["iPremiumTime", "i32", 1], ["bLanguage", "u8", 1],
	],
	# Packet.h:1243 TPacketGCCharacterAdd (35 bytes).
	"TPacketGCCharacterAdd": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["angle", "f32", 1], ["x", "i32", 1],
		["y", "i32", 1], ["z", "i32", 1], ["bType", "u8", 1], ["wRaceNum", "u16", 1],
		["bMovingSpeed", "u8", 1], ["bAttackSpeed", "u8", 1], ["bStateFlag", "u8", 1],
		["dwAffectFlag", "u32", 2],
	],
	# Packet.h:1271 TPacketGCCharacterAdd2 (85 bytes).
	"TPacketGCCharacterAdd2": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["name", "c", 25], ["angle", "f32", 1],
		["x", "i32", 1], ["y", "i32", 1], ["z", "i32", 1], ["bType", "u8", 1],
		["wRaceNum", "u16", 1], ["awPart", "u16", 6], ["bMovingSpeed", "u8", 1],
		["bAttackSpeed", "u8", 1], ["bStateFlag", "u8", 1], ["dwAffectFlag", "u32", 2],
		["bEmpire", "u8", 1], ["dwGuild", "u32", 1], ["sAlignment", "i16", 1], ["bPKMode", "u8", 1],
		["dwMountVnum", "u32", 1], ["dwNewIsGuildName", "u8", 1],
	],
	# Packet.h:1303 TPacketGCCharacterUpdate (55 bytes).
	"TPacketGCCharacterUpdate": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["awPart", "u16", 6], ["bMovingSpeed", "u8", 1],
		["bAttackSpeed", "u8", 1], ["bStateFlag", "u8", 1], ["dwAffectFlag", "u32", 2],
		["dwGuildID", "u32", 1], ["sAlignment", "i16", 1], ["dwLevel", "u32", 1],
		["dwConquerorLevel", "u32", 1], ["bPKMode", "u8", 1], ["dwMountVnum", "u32", 1],
		["bRefineElementType", "u8", 1], ["dwNewIsGuildName", "u8", 1], ["byPremium", "u8", 1],
		["iPremiumTime", "i32", 1], ["bLanguage", "u8", 1],
	],
	# Packet.h:1340 TPacketGCCharacterUpdate2 (44 bytes).
	"TPacketGCCharacterUpdate2": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["awPart", "u16", 6], ["bMovingSpeed", "u8", 1],
		["bAttackSpeed", "u8", 1], ["bStateFlag", "u8", 1], ["dwAffectFlag", "u32", 2],
		["dwGuildID", "u32", 1], ["sAlignment", "i16", 1], ["dwLevel", "u32", 1],
		["bPKMode", "u8", 1], ["dwMountVnum", "u32", 1], ["dwNewIsGuildName", "u8", 1],
	],
	# Packet.h:1364 TPacketGCCharacterDelete (5 bytes).
	"TPacketGCCharacterDelete": [["header", "u8", 1], ["dwVID", "u32", 1]],
	# Packet.h:1370 TPacketGCGlobalTime (5 bytes).
	"TPacketGCGlobalTime": [["header", "u8", 1], ["GlobalTime", "f32", 1]],
	# Packet.h:1394 TPacketGCChat (10 bytes).
	"TPacketGCChat": [
		["header", "u8", 1], ["size", "u16", 1], ["type", "u8", 1], ["dwVID", "u32", 1],
		["bEmpire", "u8", 1], ["bCanFormat", "u8", 1],
	],
	# Packet.h:1406 TPacketGCWhisper (30 bytes).
	"TPacketGCWhisper": [
		["bHeader", "u8", 1], ["wSize", "u16", 1], ["bType", "u8", 1], ["szNameFrom", "c", 25],
		["bCanFormat", "u8", 1],
	],
	# Packet.h:1417 TPacketGCStun (5 bytes).
	"TPacketGCStun": [["header", "u8", 1], ["vid", "u32", 1]],
	# Packet.h:1423 TPacketGCDead (5 bytes).
	"TPacketGCDead": [["header", "u8", 1], ["vid", "u32", 1]],
	# Packet.h:1751 TPacketGCMotion (11 bytes).
	"TPacketGCMotion": [
		["header", "u8", 1], ["vid", "u32", 1], ["victim_vid", "u32", 1], ["motion", "u16", 1],
	],
	# Packet.h:1759 TPacketGCItemSet (62 bytes).
	"TPacketGCItemSet": [
		["header", "u8", 1], ["Cell", "TItemPos", 1], ["vnum", "u32", 1], ["count", "u8", 1],
		["dwRefineElement", "u32", 1], ["transmutation", "u32", 1], ["alSockets", "i32", 6],
		["aAttr", "TPlayerItemAttribute", 7],
	],
	# Packet.h:1776 TPacketGCItemSet2 (72 bytes).
	"TPacketGCItemSet2": [
		["header", "u8", 1], ["Cell", "TItemPos", 1], ["vnum", "u32", 1], ["count", "u16", 1],
		["dwRefineElement", "u32", 1], ["transmutation", "u32", 1], ["flags", "u32", 1],
		["anti_flags", "u32", 1], ["highlight", "u8", 1], ["alSockets", "i32", 6],
		["aAttr", "TPlayerItemAttribute", 7],
	],
	# Packet.h:1795 TPacketGCItemDel (5 bytes).
	"TPacketGCItemDel": [["header", "u8", 1], ["pos", "u32", 1]],
	# Packet.h:1805 TPacketGCItemUse (16 bytes).
	"TPacketGCItemUse": [
		["header", "u8", 1], ["Cell", "TItemPos", 1], ["ch_vid", "u32", 1],
		["victim_vid", "u32", 1], ["vnum", "u32", 1],
	],
	# Packet.h:1815 TPacketGCItemUpdate (59 bytes).
	"TPacketGCItemUpdate": [
		["header", "u8", 1], ["Cell", "TItemPos", 1], ["count", "u16", 1],
		["dwRefineElement", "u32", 1], ["transmutation", "u32", 1], ["alSockets", "i32", 6],
		["aAttr", "TPlayerItemAttribute", 7],
	],
	# Packet.h:1830 TPacketGCItemGroundAdd (21 bytes).
	"TPacketGCItemGroundAdd": [
		["bHeader", "u8", 1], ["lX", "i32", 1], ["lY", "i32", 1], ["lZ", "i32", 1],
		["dwVID", "u32", 1], ["dwVnum", "u32", 1],
	],
	# Packet.h:1841 TPacketGCItemGroundDel (5 bytes).
	"TPacketGCItemGroundDel": [["header", "u8", 1], ["vid", "u32", 1]],
	# Packet.h:1847 TPacketGCItemOwnership (30 bytes).
	"TPacketGCItemOwnership": [["bHeader", "u8", 1], ["dwVID", "u32", 1], ["szName", "c", 25]],
	# Packet.h:1854 TPacketGCQuickSlotAdd (4 bytes).
	"TPacketGCQuickSlotAdd": [["header", "u8", 1], ["pos", "u8", 1], ["slot", "TQuickSlot", 1]],
	# Packet.h:1861 TPacketGCQuickSlotDel (2 bytes).
	"TPacketGCQuickSlotDel": [["header", "u8", 1], ["pos", "u8", 1]],
	# Packet.h:1867 TPacketGCQuickSlotSwap (3 bytes).
	"TPacketGCQuickSlotSwap": [["header", "u8", 1], ["pos", "u8", 1], ["change_pos", "u8", 1]],
	# Packet.h:1874 TPacketGCShopStart (2920 bytes).
	"TPacketGCShopStart": [["items", "TShopItemData", 40]],
	# Packet.h:1880 TPacketGCShopStartEx (5 bytes).
	"TPacketGCShopStartEx": [["owner_vid", "u32", 1], ["shop_tab_count", "u8", 1]],
	# Packet.h:1882 TSubPacketShopTab (2953 bytes).
	"TSubPacketShopTab": [
		["name", "c", 32], ["coin_type", "u8", 1], ["items", "TShopItemData", 40],
	],
	# Packet.h:1893 TPacketGCShopUpdateItem (74 bytes).
	"TPacketGCShopUpdateItem": [["pos", "u8", 1], ["item", "TShopItemData", 1]],
	# Packet.h:1899 TPacketGCShopUpdatePrice (8 bytes).
	"TPacketGCShopUpdatePrice": [["iElkAmount", "u64", 1]],
	# Packet.h:1928 TPacketGCShop (4 bytes).
	"TPacketGCShop": [["header", "u8", 1], ["size", "u16", 1], ["subheader", "u8", 1]],
	# Packet.h:1935 TPacketGCExchange (74 bytes).
	"TPacketGCExchange": [
		["header", "u8", 1], ["subheader", "u8", 1], ["is_me", "u8", 1], ["arg1", "u64", 1],
		["arg2", "TItemPos", 1], ["arg3", "u32", 1], ["arg4", "TItemPos", 1],
		["alValues", "i32", 6], ["aAttr", "TPlayerItemAttribute", 7], ["dwTransmutation", "u32", 1],
		["dwRefineElement", "u32", 1],
	],
	# Packet.h:1972 TPacketGCPosition (6 bytes).
	"TPacketGCPosition": [["header", "u8", 1], ["vid", "u32", 1], ["position", "u8", 1]],
	# Packet.h:1989 TPacketGCScript (6 bytes).
	"TPacketGCScript": [
		["header", "u8", 1], ["size", "u16", 1], ["skin", "u8", 1], ["src_size", "u16", 1],
	],
	# Packet.h:1997 TPacketGCTarget (32 bytes).
	"TPacketGCTarget": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["bHPPercent", "u8", 1], ["iMinHP", "i32", 1],
		["iMaxHP", "i32", 1], ["bAlliance", "u8", 1], ["iAllianceMinHP", "i64", 1],
		["iAllianceMaxHP", "i64", 1], ["bElement", "u8", 1],
	],
	# Packet.h:2016 TPacketGCTargetInfo (19 bytes).
	"TPacketGCTargetInfo": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["race", "u32", 1], ["dwVnum", "u32", 1],
		["count", "u16", 1], ["rarity", "u32", 1],
	],
	# Packet.h:2028 TPacketCGTargetInfoLoad (5 bytes).
	"TPacketCGTargetInfoLoad": [["header", "u8", 1], ["dwVID", "u32", 1]],
	# Packet.h:2035 TPacketGCDamageInfo (10 bytes).
	"TPacketGCDamageInfo": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["flag", "u8", 1], ["damage", "i32", 1],
	],
	# Packet.h:2043 TPacketGCMount (18 bytes).
	"TPacketGCMount": [
		["header", "u8", 1], ["vid", "u32", 1], ["mount_vid", "u32", 1], ["pos", "u8", 1],
		["_x", "u32", 1], ["_y", "u32", 1],
	],
	# Packet.h:2052 TPacketGCChangeSpeed (7 bytes).
	"TPacketGCChangeSpeed": [["header", "u8", 1], ["vid", "u32", 1], ["moving_speed", "u16", 1]],
	# Packet.h:2059 TPacketGCMove (24 bytes).
	"TPacketGCMove": [
		["bHeader", "u8", 1], ["bFunc", "u8", 1], ["bArg", "u8", 1], ["bRot", "u8", 1],
		["dwVID", "u32", 1], ["lX", "i32", 1], ["lY", "i32", 1], ["dwTime", "u32", 1],
		["dwDuration", "u32", 1],
	],
	# Packet.h:2083 TPacketGCQuestInfo (8 bytes).
	"TPacketGCQuestInfo": [
		["header", "u8", 1], ["size", "u16", 1], ["index", "u16", 1], ["c_index", "u16", 1],
		["flag", "u8", 1],
	],
	# Packet.h:2094 TPacketGCQuestConfirm (74 bytes).
	"TPacketGCQuestConfirm": [
		["header", "u8", 1], ["msg", "c", 65], ["timeout", "i32", 1], ["requestPID", "u32", 1],
	],
	# Packet.h:2102 TPacketGCAttack (10 bytes).
	"TPacketGCAttack": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["dwVictimVID", "u32", 1], ["bType", "u8", 1],
	],
	# Packet.h:2110 TPacketGCC2C (3 bytes).
	"TPacketGCC2C": [["header", "u8", 1], ["wSize", "u16", 1]],
	# Packet.h:2116 TPacketGCSyncPositionElement (12 bytes).
	"TPacketGCSyncPositionElement": [["dwVID", "u32", 1], ["lX", "i32", 1], ["lY", "i32", 1]],
	# Packet.h:2123 TPacketGCSyncPosition (3 bytes).
	"TPacketGCSyncPosition": [["bHeader", "u8", 1], ["wSize", "u16", 1]],
	# Packet.h:2129 TPacketGCOwnership (9 bytes).
	"TPacketGCOwnership": [
		["bHeader", "u8", 1], ["dwOwnerVID", "u32", 1], ["dwVictimVID", "u32", 1],
	],
	# Packet.h:2138 TPacketGCSkillLevel (256 bytes).
	"TPacketGCSkillLevel": [["bHeader", "u8", 1], ["abSkillLevels", "u8", 255]],
	# Packet.h:2144 TPlayerSkill (6 bytes).
	"TPlayerSkill": [["bMasterType", "u8", 1], ["bLevel", "u8", 1], ["tNextRead", "i32", 1]],
	# Packet.h:2151 TPacketGCSkillLevelNew (1531 bytes).
	"TPacketGCSkillLevelNew": [["bHeader", "u8", 1], ["skills", "TPlayerSkill", 255]],
	# Packet.h:2158 TPacketGCCreateFly (10 bytes).
	"TPacketGCCreateFly": [
		["bHeader", "u8", 1], ["bType", "u8", 1], ["dwStartVID", "u32", 1], ["dwEndVID", "u32", 1],
	],
	# Packet.h:2174 TPacketGCDuelStart (3 bytes).
	"TPacketGCDuelStart": [["header", "u8", 1], ["wSize", "u16", 1]],
	# Packet.h:2180 TPacketGCPVP (10 bytes).
	"TPacketGCPVP": [
		["header", "u8", 1], ["dwVIDSrc", "u32", 1], ["dwVIDDst", "u32", 1], ["bMode", "u8", 1],
	],
	# Packet.h:2188 TPacketGCSkillCoolTimeEnd (2 bytes).
	"TPacketGCSkillCoolTimeEnd": [["header", "u8", 1], ["bSkill", "u8", 1]],
	# Packet.h:2194 TPacketGCWarp (15 bytes).
	"TPacketGCWarp": [
		["bHeader", "u8", 1], ["lX", "i32", 1], ["lY", "i32", 1], ["lAddr", "i32", 1],
		["wPort", "u16", 1],
	],
	# Packet.h:2203 TPacketGCPartyInvite (5 bytes).
	"TPacketGCPartyInvite": [["header", "u8", 1], ["leader_pid", "u32", 1]],
	# Packet.h:2209 TPacketGCPartyAdd (30 bytes).
	"TPacketGCPartyAdd": [["header", "u8", 1], ["pid", "u32", 1], ["name", "c", 25]],
	# Packet.h:2216 TPacketGCPartyUpdate (21 bytes).
	"TPacketGCPartyUpdate": [
		["header", "u8", 1], ["pid", "u32", 1], ["state", "u8", 1], ["percent_hp", "u8", 1],
		["affects", "i16", 7],
	],
	# Packet.h:2225 TPacketGCPartyRemove (5 bytes).
	"TPacketGCPartyRemove": [["header", "u8", 1], ["pid", "u32", 1]],
	# Packet.h:2234 TPacketGCSafeboxWrongPassword (1 bytes).
	"TPacketGCSafeboxWrongPassword": [["bHeader", "u8", 1]],
	# Packet.h:2239 TPacketGCSafeboxSize (2 bytes).
	"TPacketGCSafeboxSize": [["bHeader", "u8", 1], ["bSize", "u8", 1]],
	# Packet.h:2245 TPacketGCSafeboxMoneyChange (5 bytes).
	"TPacketGCSafeboxMoneyChange": [["bHeader", "u8", 1], ["dwMoney", "u32", 1]],
	# Packet.h:2273 TPacketGCFishing (7 bytes).
	"TPacketGCFishing": [
		["header", "u8", 1], ["subheader", "u8", 1], ["info", "u32", 1], ["dir", "u8", 1],
	],
	# Packet.h:2281 TPacketGCPartyParameter (2 bytes).
	"TPacketGCPartyParameter": [["bHeader", "u8", 1], ["bDistributeMode", "u8", 1]],
	# Packet.h:2315 TPacketGCGuild (4 bytes).
	"TPacketGCGuild": [["header", "u8", 1], ["size", "u16", 1], ["subheader", "u8", 1]],
	# Packet.h:2331 TPacketGCGuildSubGrade (10 bytes).
	"TPacketGCGuildSubGrade": [["grade_name", "c", 9], ["auth_flag", "u8", 1]],
	# Packet.h:2337 TPacketGCGuildSubMember (13 bytes).
	"TPacketGCGuildSubMember": [
		["pid", "u32", 1], ["byGrade", "u8", 1], ["byIsGeneral", "u8", 1], ["byJob", "u8", 1],
		["byLevel", "u8", 1], ["dwOffer", "u32", 1], ["byNameFlag", "u8", 1],
	],
	# Packet.h:2350 TPacketGCGuildInfo (35 bytes).
	"TPacketGCGuildInfo": [
		["member_count", "u16", 1], ["max_member_count", "u16", 1], ["guild_id", "u32", 1],
		["master_pid", "u32", 1], ["exp", "u32", 1], ["level", "u8", 1], ["name", "c", 13],
		["gold", "u32", 1], ["hasLand", "u8", 1],
	],
	# Packet.h:2377 TPacketGCGuildWar (10 bytes).
	"TPacketGCGuildWar": [
		["dwGuildSelf", "u32", 1], ["dwGuildOpp", "u32", 1], ["bType", "u8", 1],
		["bWarState", "u8", 1],
	],
	# Packet.h:2385 TPacketGuildWarPoint (12 bytes).
	"TPacketGuildWarPoint": [
		["dwGainGuildID", "u32", 1], ["dwOpponentGuildID", "u32", 1], ["lPoint", "i32", 1],
	],
	# Packet.h:2399 TPacketGCDungeon (4 bytes).
	"TPacketGCDungeon": [["bHeader", "u8", 1], ["size", "u16", 1], ["subheader", "u8", 1]],
	# Packet.h:2407 TPacketGCShopSign (38 bytes).
	"TPacketGCShopSign": [["bHeader", "u8", 1], ["dwVID", "u32", 1], ["szSign", "c", 33]],
	# Packet.h:2414 TPacketGCTime (5 bytes).
	"TPacketGCTime": [["bHeader", "u8", 1], ["time", "i32", 1]],
	# Packet.h:2426 TPacketGCWalkMode (6 bytes).
	"TPacketGCWalkMode": [["header", "u8", 1], ["vid", "u32", 1], ["mode", "u8", 1]],
	# Packet.h:2433 TPacketGCChangeSkillGroup (2 bytes).
	"TPacketGCChangeSkillGroup": [["header", "u8", 1], ["skill_group", "u8", 1]],
	# Packet.h:2439 TMaterial (8 bytes).
	"TMaterial": [["vnum", "u32", 1], ["count", "u32", 1]],
	# Packet.h:2445 TRefineTable (57 bytes).
	"TRefineTable": [
		["src_vnum", "u32", 1], ["result_vnum", "u32", 1], ["material_count", "u8", 1],
		["cost", "i32", 1], ["prob", "i32", 1], ["materials", "TMaterial", 5],
	],
	# Packet.h:2455 TPacketGCRefineInformation (59 bytes).
	"TPacketGCRefineInformation": [
		["header", "u8", 1], ["pos", "u8", 1], ["refine_table", "TRefineTable", 1],
	],
	# Packet.h:2462 TPacketGCRefineInformationNew (60 bytes).
	"TPacketGCRefineInformationNew": [
		["header", "u8", 1], ["type", "u8", 1], ["pos", "u8", 1],
		["refine_table", "TRefineTable", 1],
	],
	# Packet.h:2506 TPacketGCSpecialEffect (6 bytes).
	"TPacketGCSpecialEffect": [["header", "u8", 1], ["type", "u8", 1], ["vid", "u32", 1]],
	# Packet.h:2513 TPacketGCNPCPosition (5 bytes).
	"TPacketGCNPCPosition": [["header", "u8", 1], ["size", "u16", 1], ["count", "u16", 1]],
	# Packet.h:2520 TNPCPosition (34 bytes).
	"TNPCPosition": [["bType", "u8", 1], ["name", "c", 25], ["x", "i32", 1], ["y", "i32", 1]],
	# Packet.h:2559 TPacketGCChannel (2 bytes).
	"TPacketGCChannel": [["header", "u8", 1], ["channel", "u8", 1]],
	# Packet.h:2565 TEquipmentItemSet (59 bytes).
	"TEquipmentItemSet": [
		["vnum", "u32", 1], ["count", "u16", 1], ["transmutation", "u32", 1],
		["dwRefineElement", "u32", 1], ["alSockets", "i32", 6],
		["aAttr", "TPlayerItemAttribute", 7],
	],
	# Packet.h:2579 TPacketGCViewEquip (1303 bytes).
	"TPacketGCViewEquip": [
		["header", "u8", 1], ["dwVID", "u32", 1], ["equips", "TEquipmentItemSet", 22],
	],
	# Packet.h:2586 TLandPacketElement (24 bytes).
	"TLandPacketElement": [
		["dwID", "u32", 1], ["x", "i32", 1], ["y", "i32", 1], ["width", "i32", 1],
		["height", "i32", 1], ["dwGuildID", "u32", 1],
	],
	# Packet.h:2594 TPacketGCLandList (3 bytes).
	"TPacketGCLandList": [["header", "u8", 1], ["size", "u16", 1]],
	# Packet.h:2600 TPacketGCTargetCreate (38 bytes).
	"TPacketGCTargetCreate": [["bHeader", "u8", 1], ["lID", "i32", 1], ["szTargetName", "c", 33]],
	# Packet.h:2614 TPacketGCTargetCreateNew (43 bytes).
	"TPacketGCTargetCreateNew": [
		["bHeader", "u8", 1], ["lID", "i32", 1], ["szTargetName", "c", 33], ["dwVID", "u32", 1],
		["byType", "u8", 1],
	],
	# Packet.h:2623 TPacketGCTargetUpdate (13 bytes).
	"TPacketGCTargetUpdate": [
		["bHeader", "u8", 1], ["lID", "i32", 1], ["lX", "i32", 1], ["lY", "i32", 1],
	],
	# Packet.h:2630 TPacketGCTargetDelete (5 bytes).
	"TPacketGCTargetDelete": [["bHeader", "u8", 1], ["lID", "i32", 1]],
	# Packet.h:2636 TPacketAffectElement (21 bytes).
	"TPacketAffectElement": [
		["dwType", "u32", 1], ["bPointIdxApplyOn", "u8", 1], ["lApplyValue", "i32", 1],
		["dwFlag", "u32", 1], ["lDuration", "i32", 1], ["lSPCost", "i32", 1],
	],
	# Packet.h:2646 TPacketGCAffectAdd (22 bytes).
	"TPacketGCAffectAdd": [["bHeader", "u8", 1], ["elem", "TPacketAffectElement", 1]],
	# Packet.h:2652 TPacketGCAffectRemove (6 bytes).
	"TPacketGCAffectRemove": [["bHeader", "u8", 1], ["dwType", "u32", 1], ["bApplyOn", "u8", 1]],
	# Packet.h:2659 TPacketGCMallOpen (2 bytes).
	"TPacketGCMallOpen": [["bHeader", "u8", 1], ["bSize", "u8", 1]],
	# Packet.h:2665 TPacketGCLoverInfo (27 bytes).
	"TPacketGCLoverInfo": [["bHeader", "u8", 1], ["szName", "c", 25], ["byLovePoint", "u8", 1]],
	# Packet.h:2672 TPacketGCLovePointUpdate (2 bytes).
	"TPacketGCLovePointUpdate": [["bHeader", "u8", 1], ["byLovePoint", "u8", 1]],
	# Packet.h:2678 TPacketGCDigMotion (10 bytes).
	"TPacketGCDigMotion": [
		["header", "u8", 1], ["vid", "u32", 1], ["target_vid", "u32", 1], ["count", "u8", 1],
	],
	# Packet.h:2686 TPacketGCOnTime (5 bytes).
	"TPacketGCOnTime": [["header", "u8", 1], ["ontime", "i32", 1]],
	# Packet.h:2692 TPacketGCResetOnTime (1 bytes).
	"TPacketGCResetOnTime": [["header", "u8", 1]],
	# Packet.h:2776 TPacketGCAutoBanQuiz (2306 bytes).
	"TPacketGCAutoBanQuiz": [
		["bHeader", "u8", 1], ["bDuration", "u8", 1], ["bCaptcha", "u8", 2048],
		["szQuiz", "c", 256],
	],
	# Packet.h:2802 TPacketGCSpecificEffect (133 bytes).
	"TPacketGCSpecificEffect": [["header", "u8", 1], ["vid", "u32", 1], ["effect_file", "c", 128]],
	# Packet.h:2834 TPacketCGDragonSoulRefine (47 bytes).
	"TPacketCGDragonSoulRefine": [
		["header", "u8", 1], ["bSubType", "u8", 1], ["ItemGrid", "TItemPos", 15],
	],
	# Packet.h:2843 TPacketGCDragonSoulRefine (5 bytes).
	"TPacketGCDragonSoulRefine": [
		["header", "u8", 1], ["bSubType", "u8", 1], ["Pos", "TItemPos", 1],
	],
	# Packet.h:2852 TChannelStatus (3 bytes).
	"TChannelStatus": [["nPort", "i16", 1], ["bStatus", "u8", 1]],
	# Packet.h:2882 TPacketSash (23 bytes).
	"TPacketSash": [
		["header", "u8", 1], ["subheader", "u8", 1], ["bWindow", "u8", 1], ["dwPrice", "u32", 1],
		["bPos", "u8", 1], ["tPos", "TItemPos", 1], ["dwItemVnum", "u32", 1],
		["dwMinAbs", "u32", 1], ["dwMaxAbs", "u32", 1],
	],
	# Packet.h:2895 TSashMaterial (3 bytes).
	"TSashMaterial": [["bHere", "u8", 1], ["wCell", "u16", 1]],
	# Packet.h:2901 TSashResult (12 bytes).
	"TSashResult": [["dwItemVnum", "u32", 1], ["dwMinAbs", "u32", 1], ["dwMaxAbs", "u32", 1]],
	# Packet.h:2928 TPacketChangeLook (10 bytes).
	"TPacketChangeLook": [
		["header", "u8", 1], ["subheader", "u8", 1], ["dwCost", "u32", 1], ["bPos", "u8", 1],
		["tPos", "TItemPos", 1],
	],
	# Packet.h:2937 TChangeLookMaterial (3 bytes).
	"TChangeLookMaterial": [["bHere", "u8", 1], ["wCell", "u16", 1]],
	# Packet.h:2945 TPacketGCUnk213 (2 bytes).
	"TPacketGCUnk213": [["bHeader", "u8", 1], ["bUnk2", "u8", 1]],
	# Packet.h:2966 TPacketCGFishEvent (2 bytes).
	"TPacketCGFishEvent": [["bHeader", "u8", 1], ["bSubheader", "u8", 1]],
	# Packet.h:2971 TPacketGCFishEventInfo (10 bytes).
	"TPacketGCFishEventInfo": [
		["bHeader", "u8", 1], ["bSubheader", "u8", 1], ["dwFirstArg", "u32", 1],
		["dwSecondArg", "u32", 1],
	],
	# Packet.h:2993 TPacketCGCubeRenewalSend (14 bytes).
	"TPacketCGCubeRenewalSend": [
		["header", "u8", 1], ["subheader", "u8", 1], ["index_item", "u32", 1],
		["count_item", "u32", 1], ["index_item_improve", "u32", 1],
	],
	# Packet.h:3004 TInfoDateCubeRenewal (169 bytes).
	"TInfoDateCubeRenewal": [
		["npc_vnum", "u32", 1], ["index", "u32", 1], ["vnum_reward", "u32", 1],
		["count_reward", "i32", 1], ["item_reward_stackable", "u8", 1],
		["vnum_material_1", "u32", 1], ["count_material_1", "i32", 1],
		["vnum_material_2", "u32", 1], ["count_material_2", "i32", 1],
		["vnum_material_3", "u32", 1], ["count_material_3", "i32", 1],
		["vnum_material_4", "u32", 1], ["count_material_4", "i32", 1],
		["vnum_material_5", "u32", 1], ["count_material_5", "i32", 1], ["gold", "u64", 1],
		["percent", "i32", 1], ["category", "c", 100],
	],
	# Packet.h:3035 TPacketGCCubeRenewalReceive (171 bytes).
	"TPacketGCCubeRenewalReceive": [
		["header", "u8", 1], ["subheader", "u8", 1],
		["date_cube_renewal", "TInfoDateCubeRenewal", 1],
	],
	# Packet.h:3078 TSubPacketGCAuraOpenClose (1 bytes).
	"TSubPacketGCAuraOpenClose": [["bAuraWindowType", "u8", 1]],
	# Packet.h:3083 TSubPacketGCAuraSetItem (73 bytes).
	"TSubPacketGCAuraSetItem": [
		["Cell", "TItemPos", 1], ["AuraCell", "TItemPos", 1], ["pItem", "TItemData", 1],
	],
	# Packet.h:3090 TSubPacketGCAuraClearSlot (1 bytes).
	"TSubPacketGCAuraClearSlot": [["bAuraSlotPos", "u8", 1]],
	# Packet.h:3095 TSubPacketGCAuraRefineInfo (3 bytes).
	"TSubPacketGCAuraRefineInfo": [
		["bAuraRefineInfoType", "u8", 1], ["bAuraRefineInfoLevel", "u8", 1],
		["bAuraRefineInfoExpPercent", "u8", 1],
	],
	# Packet.h:3110 TSubPacketCGAuraRefineCheckIn (7 bytes).
	"TSubPacketCGAuraRefineCheckIn": [
		["ItemCell", "TItemPos", 1], ["AuraCell", "TItemPos", 1],
		["byAuraRefineWindowType", "u8", 1],
	],
	# Packet.h:3117 TSubPacketCGAuraRefineCheckOut (4 bytes).
	"TSubPacketCGAuraRefineCheckOut": [
		["AuraCell", "TItemPos", 1], ["byAuraRefineWindowType", "u8", 1],
	],
	# Packet.h:3123 TSubPacketCGAuraRefineAccept (1 bytes).
	"TSubPacketCGAuraRefineAccept": [["byAuraRefineWindowType", "u8", 1]],
	# Packet.h:3128 TPacketGCAura (4 bytes).
	"TPacketGCAura": [["bHeader", "u8", 1], ["wSize", "u16", 1], ["bSubHeader", "u8", 1]],
	# Packet.h:3136 TPacketCGAura (4 bytes).
	"TPacketCGAura": [["bHeader", "u8", 1], ["wSize", "u16", 1], ["bSubHeader", "u8", 1]],
	# Packet.h:3151 TPacketCGRefineElement (2 bytes).
	"TPacketCGRefineElement": [["bHeader", "u8", 1], ["bArg", "u8", 1]],
	# Packet.h:3157 TPacketGCRefineElement (6 bytes).
	"TPacketGCRefineElement": [
		["bHeader", "u8", 1], ["wSrcCell", "u16", 1], ["wDstCell", "u16", 1], ["bType", "u8", 1],
	],
	# Packet.h:3178 TPacketCGAttr67Add (8 bytes).
	"TPacketCGAttr67Add": [
		["byHeader", "u8", 1], ["bySubHeader", "u8", 1], ["Attr67AddData", "TAttr67AddData", 1],
	],
	# Packet.h:3186 TPacketGCDailyGift (111 bytes).
	"TPacketGCDailyGift": [
		["bHeader", "u8", 1], ["dwCash", "u32", 1], ["bWeek", "u8", 1], ["dwVnum", "u32", 7],
		["dwCount", "u32", 7], ["dwCollectTime", "u32", 7], ["wCost", "u16", 7],
		["bStatus", "u8", 7],
	],
	# Packet.h:3200 TPacketCGDailyGift (3 bytes).
	"TPacketCGDailyGift": [["bHeader", "u8", 1], ["bAction", "u8", 1], ["bSlotIndex", "u8", 1]],
	# Packet.h:3226 TPacketCGBiologist (6 bytes).
	"TPacketCGBiologist": [
		["byHeader", "u8", 1], ["bySubHeader", "u8", 1], ["byChosenAffect", "u8", 1],
		["byDecreaseTimeIndex", "u8", 1], ["byIsElixirUse", "u8", 1], ["byIsBookTimeUse", "u8", 1],
	],
	# Packet.h:3239 TPacketGCBiologist (115 bytes).
	"TPacketGCBiologist": [
		["byHeader", "u8", 1], ["bySubHeader", "u8", 1], ["bIsSelective", "u8", 1],
		["szTitle", "c", 64], ["dwLevelLimit", "u32", 1], ["dwItemReq", "u32", 1],
		["dwItemReqCount", "u32", 1], ["dwItemIncreaseRate", "u32", 1],
		["dwItemForgetTime", "u32", 1], ["dwRewardBonusVnum", "u32", 3],
		["dwRewardBonusValue", "u32", 3], ["iTime", "i32", 1],
	],
	# Packet.h:3259 TPacketBiologistElements (84 bytes).
	"TPacketBiologistElements": [
		["szTitle", "c", 64], ["dwLevelLimit", "u32", 1], ["dwItemReq", "u32", 1],
		["dwItemReqCount", "u32", 1], ["dwItemIncreaseRate", "u32", 1],
		["dwItemForgetTime", "u32", 1],
	],
	# Packet.h:3269 TPacketBiologistRewardPoints (24 bytes).
	"TPacketBiologistRewardPoints": [
		["dwRewardBonusVnum", "u32", 3], ["dwRewardBonusValue", "u32", 3],
	],
	# Packet.h:3275 TPacketBiologistTime (4 bytes).
	"TPacketBiologistTime": [["iTime", "i32", 1]],
	# Packet.h:3297 TPacketCGPremiumPlayers (2 bytes).
	"TPacketCGPremiumPlayers": [["byHeader", "u8", 1], ["bySubHeader", "u8", 1]],
	# Packet.h:3306 TPacketGCPremiumPlayers (28 bytes).
	"TPacketGCPremiumPlayers": [
		["byHeader", "u8", 1], ["bySubHeader", "u8", 1], ["byPos", "u8", 1], ["szName", "c", 25],
	],
	# Packet.h:3319 TPacketChangeLanguage (2 bytes).
	"TPacketChangeLanguage": [["bHeader", "u8", 1], ["bLanguage", "u8", 1]],
	# Packet.h:3327 TPacketCGWhisperDetails (26 bytes).
	"TPacketCGWhisperDetails": [["header", "u8", 1], ["name", "c", 25]],
	# Packet.h:3333 TPacketGCWhisperDetails (27 bytes).
	"TPacketGCWhisperDetails": [["header", "u8", 1], ["name", "c", 25], ["bLanguage", "u8", 1]],
	# Packet.h:3351 TPacketCGGayaSystem (6 bytes).
	"TPacketCGGayaSystem": [["header", "u8", 1], ["subheader", "u8", 1], ["pos", "i32", 1]],
	# Packet.h:3361 TPacketGCPickupItemSC (9 bytes).
	"TPacketGCPickupItemSC": [
		["bHeader", "u8", 1], ["item_vnum", "i32", 1], ["item_count", "i32", 1],
	],
	# Packet.h:3397 TPacketCGInventoryProtected (17 bytes).
	"TPacketCGInventoryProtected": [
		["byHeader", "u8", 1], ["bySubHeader", "u8", 1], ["szPasswordNow", "c", 7],
		["szPasswordNew", "c", 7], ["bActivated", "u8", 1],
	],
	# Packet.h:3474 TItemPrice (12 bytes).
	"TItemPrice": [["llGold", "i64", 1], ["dwCheque", "u32", 1]],
	# Packet.h:3480 TMarketItemPrice (16 bytes).
	"TMarketItemPrice": [["dwVnum", "u32", 1], ["TPrice", "TItemPrice", 1]],
	# Packet.h:3486 TPrivateShopItem (17 bytes).
	"TPrivateShopItem": [
		["TPos", "TItemPos", 1], ["llGold", "i64", 1], ["dwCheque", "u32", 1],
		["wDisplayPos", "u16", 1],
	],
	# Packet.h:3494 TPrivateShopItemData (71 bytes).
	"TPrivateShopItemData": [
		["dwVnum", "u32", 1], ["TPrice", "TItemPrice", 1], ["tCheckin", "i32", 1],
		["dwCount", "u32", 1], ["wPos", "u16", 1], ["alSockets", "i32", 6],
		["aAttr", "TPlayerItemAttribute", 7],
	],
	# Packet.h:3517 TPrivateShopSaleData (100 bytes).
	"TPrivateShopSaleData": [
		["szCustomer", "c", 25], ["tTime", "i32", 1], ["TItem", "TPrivateShopItemData", 1],
	],
	# Packet.h:3524 TPrivateShopSearchData (101 bytes).
	"TPrivateShopSearchData": [
		["dwShopID", "u32", 1], ["szOwnerName", "c", 25], ["dwVnum", "u32", 1],
		["TPrice", "TItemPrice", 1], ["dwCount", "u32", 1], ["wPos", "u16", 1],
		["alSockets", "i32", 6], ["aAttr", "TPlayerItemAttribute", 7], ["tCheckin", "i32", 1],
		["bState", "u8", 1],
	],
	# Packet.h:3550 TPacketCGPrivateShop (2 bytes).
	"TPacketCGPrivateShop": [["bHeader", "u8", 1], ["bSubHeader", "u8", 1]],
	# Packet.h:3556 TPacketGCPrivateShopAddEntity (79 bytes).
	"TPacketGCPrivateShopAddEntity": [
		["lX", "i32", 1], ["lY", "i32", 1], ["lZ", "i32", 1], ["dwVID", "u32", 1],
		["dwVnum", "u32", 1], ["szName", "c", 25], ["bTitleType", "u8", 1], ["szTitle", "c", 33],
	],
	# Packet.h:3568 TPacketGCPrivateShopDelEntity (4 bytes).
	"TPacketGCPrivateShopDelEntity": [["dwVID", "u32", 1]],
	# Packet.h:3573 TPacketGCPrivateShopTitle (38 bytes).
	"TPacketGCPrivateShopTitle": [
		["dwVID", "u32", 1], ["szTitle", "c", 33], ["bTitleType", "u8", 1],
	],
	# Packet.h:3580 TPacketCGPrivateShopBuild (41 bytes).
	"TPacketCGPrivateShopBuild": [
		["szTitle", "c", 33], ["dwPolyVnum", "u32", 1], ["bTitleType", "u8", 1],
		["bPageCount", "u8", 1], ["wItemCount", "u16", 1],
	],
	# Packet.h:3589 TPacketCGPrivateShopItemPriceChange (14 bytes).
	"TPacketCGPrivateShopItemPriceChange": [["wPos", "u16", 1], ["TPrice", "TItemPrice", 1]],
	# Packet.h:3595 TPacketCGPrivateShopItemMove (4 bytes).
	"TPacketCGPrivateShopItemMove": [["wPos", "u16", 1], ["wChangePos", "u16", 1]],
	# Packet.h:3601 TPacketCGPrivateShopItemCheckin (19 bytes).
	"TPacketCGPrivateShopItemCheckin": [
		["TSrcPos", "TItemPos", 1], ["TPrice", "TItemPrice", 1], ["iDstPos", "i32", 1],
	],
	# Packet.h:3608 TPacketCGPrivateShopItemCheckout (6 bytes).
	"TPacketCGPrivateShopItemCheckout": [["wSrcPos", "u16", 1], ["iDstPos", "i32", 1]],
	# Packet.h:3614 TPrivateShopSearchFilter (84 bytes).
	"TPrivateShopSearchFilter": [
		["dwVnum", "u32", 1], ["szOwnerName", "c", 25], ["iItemType", "i32", 1],
		["iItemSubType", "i32", 1], ["iJob", "i32", 1], ["iGender", "i32", 1],
		["wMinStack", "u16", 1], ["wMaxStack", "u16", 1], ["bMinRefine", "u8", 1],
		["bMaxRefine", "u8", 1], ["dwMinLevel", "u32", 1], ["dwMaxLevel", "u32", 1],
		["aAttr", "TPlayerItemAttribute", 7], ["wSashAbsorption", "u16", 1],
		["bAlchemyLevel", "u8", 1], ["bAlchemyClarity", "u8", 1],
	],
	# Packet.h:3640 TPacketCGPrivateShopSearch (85 bytes).
	"TPacketCGPrivateShopSearch": [
		["Filter", "TPrivateShopSearchFilter", 1], ["bUseFilter", "u8", 1],
	],
	# Packet.h:3646 SPrivateShopSearchSelectedItem (18 bytes).
	"SPrivateShopSearchSelectedItem": [
		["dwShopID", "u32", 1], ["wPos", "u16", 1], ["TPrice", "TItemPrice", 1],
	],
	# Packet.h:3653 TPacketCGPrivateShopSearchBuy (270 bytes).
	"TPacketCGPrivateShopSearchBuy": [["aSelectedItems", "SPrivateShopSearchSelectedItem", 15]],
	# Packet.h:3658 TPacketGCPrivateShop (4 bytes).
	"TPacketGCPrivateShop": [["bHeader", "u8", 1], ["wSize", "u16", 1], ["bSubHeader", "u8", 1]],
	# Packet.h:3665 TPacketGCPrivateShopLoad (56 bytes).
	"TPacketGCPrivateShopLoad": [
		["szTitle", "c", 33], ["llGold", "i64", 1], ["dwCheque", "u32", 1], ["lX", "i32", 1],
		["lY", "i32", 1], ["bChannel", "u8", 1], ["bState", "u8", 1], ["bPageCount", "u8", 1],
	],
	# Packet.h:3677 TPacketGCPrivateShopOpen (9129 bytes).
	"TPacketGCPrivateShopOpen": [
		["szTitle", "c", 33], ["bState", "u8", 1], ["bPageCount", "u8", 1],
		["wUnlockedSlots", "u16", 1], ["dwVID", "u32", 1], ["aItems", "TPrivateShopItemData", 128],
	],
	# Packet.h:3687 TPacketGCPrivateStateUpdate (2 bytes).
	"TPacketGCPrivateStateUpdate": [["bState", "u8", 1], ["bIsMainPlayerPrivateShop", "u8", 1]],
	# Packet.h:3693 TPacketGCPrivateShopBalanceUpdate (12 bytes).
	"TPacketGCPrivateShopBalanceUpdate": [["TPrice", "TItemPrice", 1]],
	# Packet.h:3698 TPacketGCPrivateShopItemPriceChange (14 bytes).
	"TPacketGCPrivateShopItemPriceChange": [["wPos", "u16", 1], ["TPrice", "TItemPrice", 1]],
	# Packet.h:3704 TPacketGCPrivateShopItemMove (4 bytes).
	"TPacketGCPrivateShopItemMove": [["wPos", "u16", 1], ["wChangePos", "u16", 1]],
	# Packet.h:3710 TPacketGCPrivateShopSearchUpdate (9 bytes).
	"TPacketGCPrivateShopSearchUpdate": [
		["dwShopID", "u32", 1], ["iSpecificItemPos", "i32", 1], ["bState", "u8", 1],
	],
	# Packet.h:3725 TPacketCGSwitchbot (7 bytes).
	"TPacketCGSwitchbot": [
		["header", "u8", 1], ["size", "i32", 1], ["subheader", "u8", 1], ["slot", "u8", 1],
	],
	# Packet.h:3740 TPacketGCSwitchbot (7 bytes).
	"TPacketGCSwitchbot": [
		["header", "u8", 1], ["size", "i32", 1], ["subheader", "u8", 1], ["slot", "u8", 1],
	],
	# Packet.h:3748 TSwitchbotUpdateItem (48 bytes).
	"TSwitchbotUpdateItem": [
		["slot", "u8", 1], ["vnum", "u8", 1], ["count", "u8", 1], ["alSockets", "i32", 6],
		["aAttr", "TPlayerItemAttribute", 7],
	],
	# Packet.h:3760 TPacketCGRequestEventData (2 bytes).
	"TPacketCGRequestEventData": [["bHeader", "u8", 1], ["bMonth", "u8", 1]],
	# Packet.h:3766 TPacketGCEventInfo (3 bytes).
	"TPacketGCEventInfo": [["bHeader", "u8", 1], ["wSize", "u16", 1]],
	# Packet.h:3772 TPacketGCEventReload (1 bytes).
	"TPacketGCEventReload": [["bHeader", "u8", 1]],
	# Packet.h:3777 TPacketGCEventKWScore (7 bytes).
	"TPacketGCEventKWScore": [["bHeader", "u8", 1], ["wKingdomScores", "u16", 3]],
	# Packet.h:3783 TPacketEventData (22 bytes).
	"TPacketEventData": [
		["dwID", "u32", 1], ["bType", "u8", 1], ["startTime", "i32", 1], ["endTime", "i32", 1],
		["iValue0", "i32", 1], ["iValue1", "i32", 1], ["bCompleted", "u8", 1],
	],
	# Packet.h:3796 TPacketCGRequestEventQuest (66 bytes).
	"TPacketCGRequestEventQuest": [["bHeader", "u8", 1], ["szName", "c", 65]],
	# Packet.h:3803 TPacketGCShamanUseSkill (10 bytes).
	"TPacketGCShamanUseSkill": [
		["bHeader", "u8", 1], ["dwVnum", "u32", 1], ["dwVid", "u32", 1], ["dwLevel", "u8", 1],
	],
	# Packet.h:3815 TPacketBattlePass (9 bytes).
	"TPacketBattlePass": [
		["bHeader", "u8", 1], ["wSize", "u16", 1], ["bSubHeader", "u8", 1], ["isPremium", "u8", 1],
		["points", "i32", 1],
	],
	# Packet.h:3824 TPacketSubBattlePassUpdate (10 bytes).
	"TPacketSubBattlePassUpdate": [
		["type", "u8", 1], ["missionVnum", "u8", 1], ["progress", "u32", 1], ["endTime", "u32", 1],
	],
	# Packet.h:3878 TPacketGCWorldBoss (4 bytes).
	"TPacketGCWorldBoss": [["bHeader", "u8", 1], ["wSize", "u16", 1], ["bSubHeader", "u8", 1]],
	# Packet.h:3885 TPacketGCWorldBossProcess (20 bytes).
	"TPacketGCWorldBossProcess": [
		["bState", "u32", 1], ["dwRunTimeLeft", "u32", 1], ["dwCooldownTimeLeft", "u32", 1],
		["dwTotalDamage", "u32", 1], ["dwMinDamage", "u32", 1],
	],
	# Packet.h:3890 TPacketWorldBossRanking (43 bytes).
	"TPacketWorldBossRanking": [
		["szPlayerName", "c", 25], ["szGuildName", "c", 13], ["bEmpire", "u8", 1],
		["dwRecord", "u32", 1],
	],
	# Packet.h:3898 TPacketCGWorldBoss (2 bytes).
	"TPacketCGWorldBoss": [["bHeader", "u8", 1], ["bSubHeader", "u8", 1]],
}

const _SCALAR_SIZE := {
	"u8": 1, "i8": 1, "u16": 2, "i16": 2, "u32": 4, "i32": 4, "i64": 8, "u64": 8, "f32": 4
}


## sizeof(layout).
static func SizeOf(layout: String) -> int:
	var total := 0
	for field: Array in LAYOUTS[layout]:
		total += _FieldSize(field)
	return total


static func _FieldSize(field: Array) -> int:
	var type: String = field[1]
	if type == "c":
		return int(field[2]) * (int(field[3]) if field.size() > 3 else 1)
	if _SCALAR_SIZE.has(type):
		return int(_SCALAR_SIZE[type]) * int(field[2])
	return SizeOf(type) * int(field[2])


## Reads the record `layout` from `data` at `offset`, field by field. Returns an empty
## Dictionary when `data` is shorter than the record.
static func Decode(layout: String, data: PackedByteArray, offset: int = 0) -> Dictionary:
	if data.size() - offset < SizeOf(layout):
		return {}
	var out := {}
	var at := offset
	for field: Array in LAYOUTS[layout]:
		var name: String = field[0]
		var type: String = field[1]
		if type == "c":
			var width := int(field[2])
			if field.size() > 3:
				var rows: Array = []
				for i in int(field[3]):
					rows.append(data.slice(at, at + width))
					at += width
				out[name] = rows
			else:
				out[name] = data.slice(at, at + width)
				at += width
			continue
		var count := int(field[2])
		var values: Array = []
		for i in count:
			if _SCALAR_SIZE.has(type):
				values.append(_ReadScalar(type, data, at))
				at += int(_SCALAR_SIZE[type])
			else:
				values.append(Decode(type, data, at))
				at += SizeOf(type)
		out[name] = values[0] if count == 1 else values
	return out


## Writes the record `layout` from `values`, field by field; a missing field is zero and a
## char array is cut or zero-padded to its width, as strncpy into a zeroed struct leaves it.
static func Encode(layout: String, values: Dictionary) -> PackedByteArray:
	var out := PackedByteArray()
	for field: Array in LAYOUTS[layout]:
		var name: String = field[0]
		var type: String = field[1]
		var value: Variant = values.get(name)
		if type == "c":
			var width := int(field[2])
			if field.size() > 3:
				for i in int(field[3]):
					var rows: Array = value if value is Array else []
					out.append_array(_Fixed(rows[i] if i < rows.size() else null, width))
			else:
				out.append_array(_Fixed(value, width))
			continue
		var count := int(field[2])
		for i in count:
			var item: Variant = value
			if count > 1:
				item = (value as Array)[i] if value is Array and i < (value as Array).size() else null
			if _SCALAR_SIZE.has(type):
				out.append_array(_WriteScalar(type, item))
			else:
				out.append_array(Encode(type, item if item is Dictionary else {}))
	return out


## The bytes of a char array field: a PackedByteArray or a String (its ASCII/code-page bytes
## as given), cut or zero-padded to `width`.
static func _Fixed(value: Variant, width: int) -> PackedByteArray:
	var bytes := PackedByteArray()
	if value is PackedByteArray:
		bytes = value
	elif value is String:
		bytes = (value as String).to_utf8_buffer()
	if bytes.size() > width:
		bytes = bytes.slice(0, width)
	var out := bytes.duplicate()
	out.resize(width)
	for i in range(bytes.size(), width):
		out[i] = 0
	return out


static func _ReadScalar(type: String, data: PackedByteArray, at: int) -> Variant:
	match type:
		"u8":
			return data.decode_u8(at)
		"i8":
			return data.decode_s8(at)
		"u16":
			return data.decode_u16(at)
		"i16":
			return data.decode_s16(at)
		"u32":
			return data.decode_u32(at)
		"i32":
			return data.decode_s32(at)
		"i64", "u64":
			# A u64 keeps its 64 bits in a GDScript int (two's complement above 2^63 - 1).
			return data.decode_s64(at)
		"f32":
			return data.decode_float(at)
	return 0


static func _WriteScalar(type: String, value: Variant) -> PackedByteArray:
	var out := PackedByteArray()
	out.resize(int(_SCALAR_SIZE[type]))
	match type:
		"u8", "i8":
			out.encode_u8(0, int(value if value != null else 0) & 0xFF)
		"u16", "i16":
			out.encode_u16(0, int(value if value != null else 0) & 0xFFFF)
		"u32", "i32":
			out.encode_u32(0, int(value if value != null else 0) & 0xFFFFFFFF)
		"i64", "u64":
			out.encode_s64(0, int(value if value != null else 0))
		"f32":
			out.encode_float(0, float(value if value != null else 0.0))
	return out


## A char array field as text: the bytes up to the first NUL, decoded with the client's code
## page (the europe Locale's cp1250, `VFS.decode_cp1250`), as the Python side receives a `char*`.
static func CString(bytes: PackedByteArray) -> String:
	var end := bytes.find(0)
	var raw := bytes if end < 0 else bytes.slice(0, end)
	var vfs := _VFS()
	if vfs != null:
		return vfs.decode_cp1250(raw)
	return raw.get_string_from_ascii()


## The bytes a Python `str` argument carries into a `char*`: the text in the client's code page
## (cp1250, the inverse of `VFS.decode_cp1250`); a character cp1250 cannot hold becomes '?'.
static func CBytes(text: String) -> PackedByteArray:
	var high: PackedInt32Array = PackedInt32Array()
	var vfs := _VFS()
	if vfs != null:
		high = vfs.get_script().get_script_constant_map().get("CP1250_HIGH", PackedInt32Array())
	var out := PackedByteArray()
	for i in text.length():
		var code := text.unicode_at(i)
		if code < 0x80:
			out.append(code)
			continue
		var at := high.find(code)
		out.append(0x80 + at if at >= 0 else 0x3F)
	return out


static func _VFS() -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("VFS")
