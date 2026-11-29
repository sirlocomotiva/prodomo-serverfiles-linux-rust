## Port of the Reference client's packet definitions (source/UserInterface/Packet.h), the part
## the intro phases use: the header values, the record layouts and a field-by-field codec.
## Every record is little-endian and packed (`#pragma pack(1)`), as the client's MSVC build lays
## it out. Each layout names its Packet.h line. A layout is a list of fields `[name, type, count]`
## (`count` 1 is a scalar, more is an array) or `[name, "c", bytes, count]` for `char[count][bytes]`.
## Types: u8 u16 u32 i32 i64 u64 f32, c (a raw char/BYTE array, kept as PackedByteArray, never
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
}

const _SCALAR_SIZE := {"u8": 1, "u16": 2, "u32": 4, "i32": 4, "i64": 8, "u64": 8, "f32": 4}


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
		"u16":
			return data.decode_u16(at)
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
		"u8":
			out.encode_u8(0, int(value if value != null else 0) & 0xFF)
		"u16":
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
