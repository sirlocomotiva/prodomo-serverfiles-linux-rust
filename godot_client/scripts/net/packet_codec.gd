class_name PacketCodec
extends RefCounted
## Exact #pragma pack(1) little-endian packet serializer/deserializer for Metin2 Prodomo 5.3 TCP.
## Matches UserInterface/Packet.h + Locale_inc.h (PRODOMO_VERSION_4 + PRODOMO_VERSION_5 + PRODOMO_FIX).

# --- Client -> Server (CG) Packet Headers ---
const HEADER_CG_LOGIN := 1
const HEADER_CG_ATTACK := 2
const HEADER_CG_CHAT := 3
const HEADER_CG_PLAYER_CREATE := 4
const HEADER_CG_PLAYER_DESTROY := 5
const HEADER_CG_PLAYER_SELECT := 6
const HEADER_CG_CHARACTER_MOVE := 7
const HEADER_CG_SYNC_POSITION := 8
const HEADER_CG_DIRECT_ENTER := 9
const HEADER_CG_ENTERGAME := 10
const HEADER_CG_ITEM_USE := 11
const HEADER_CG_ITEM_DROP := 12
const HEADER_CG_ITEM_MOVE := 13
const HEADER_CG_ITEM_PICKUP := 15
const HEADER_CG_QUICKSLOT_ADD := 16
const HEADER_CG_QUICKSLOT_DEL := 17
const HEADER_CG_QUICKSLOT_SWAP := 18
const HEADER_CG_WHISPER := 19
const HEADER_CG_ITEM_DROP2 := 20
const HEADER_CG_ITEM_DESTROY := 21
const HEADER_CG_ON_CLICK := 26
const HEADER_CG_EXCHANGE := 27
const HEADER_CG_CHARACTER_POSITION := 28
const HEADER_CG_SCRIPT_ANSWER := 29
const HEADER_CG_QUEST_INPUT_STRING := 30
const HEADER_CG_QUEST_CONFIRM := 31
const HEADER_CG_PVP := 41
const HEADER_CG_SHOP := 50
const HEADER_CG_FLY_TARGETING := 51
const HEADER_CG_USE_SKILL := 52
const HEADER_CG_ADD_FLY_TARGETING := 53
const HEADER_CG_SHOOT := 54
const HEADER_CG_MYSHOP := 55
const HEADER_CG_TARGET_INFO_LOAD := 59
const HEADER_CG_ITEM_USE_TO_ITEM := 60
const HEADER_CG_TARGET := 61
const HEADER_CG_WARP := 65
const HEADER_CG_SCRIPT_BUTTON := 66
const HEADER_CG_MESSENGER := 67
const HEADER_CG_EMPIRE := 90
const HEADER_CG_REFINE := 96
const HEADER_CG_CHANGE_NAME := 106
const HEADER_CG_LOGIN2 := 109
const HEADER_CG_DUNGEON := 110
const HEADER_CG_LOGIN3 := 111
const HEADER_CG_SCRIPT_SELECT_ITEM := 114
const HEADER_CG_LOGIN4 := 115
const HEADER_CG_STATE_CHECKER := 206
const HEADER_CG_CHANGE_LANGUAGE := 245
const HEADER_CG_CLIENT_VERSION2 := 0xF1
const HEADER_CG_KEY_AGREEMENT := 0xFB
const PM2V1_MAGIC_BYTES := [0x50, 0x4D, 0x32, 0x56] # "PM2V"
const PM2V1_VERSION := 1
const PM2V1_HELLO_WIRE_SIZE := 42
const HEADER_CG_TIME_SYNC := 0xFC
const HEADER_CG_CLIENT_VERSION := 0xFD
const HEADER_CG_PONG := 0xFE
const HEADER_CG_HANDSHAKE := 0xFF

# --- Server -> Client (GC) Packet Headers ---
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
const HEADER_GC_PLAYER_POINT_CHANGE := 17       # NOTE: 4-byte int header!
const HEADER_GC_CHANGE_SPEED := 18
const HEADER_GC_CHARACTER_UPDATE := 19
const HEADER_GC_ITEM_SET := 20
const HEADER_GC_ITEM_SET2 := 21
const HEADER_GC_ITEM_USE := 22
const HEADER_GC_ITEM_DROP := 23
const HEADER_GC_ITEM_DEL := 24
const HEADER_GC_ITEM_UPDATE := 25
const HEADER_GC_ITEM_GROUND_ADD := 26
const HEADER_GC_ITEM_GROUND_DEL := 27
const HEADER_GC_QUICKSLOT_ADD := 28
const HEADER_GC_QUICKSLOT_DEL := 29
const HEADER_GC_QUICKSLOT_SWAP := 30
const HEADER_GC_ITEM_OWNERSHIP := 31
const HEADER_GC_LOGIN_SUCCESS4 := 32
const HEADER_GC_ITEM_UNBIND_TIME := 33
const HEADER_GC_WHISPER := 34
const HEADER_GC_ALERT := 35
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
const HEADER_GC_SPECIAL_EFFECT := 114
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
const HEADER_GC_RESPOND_CHANNELSTATUS := 210
const HEADER_GC_DS_PLUS_CHANGE_ATTR_OPEN := 211
const HEADER_GC_DS_PLUS_CHANGE_ATTR_RESULT := 212
const HEADER_GC_UNK_213 := 213
const HEADER_GC_AURA := 214
const HEADER_GC_CUBE_RENEWAL := 221
const HEADER_GC_FISH_EVENT_INFO := 223
const HEADER_GC_CHARACTER_GOLD := 224
const HEADER_GC_CHARACTER_GOLD_CHANGE := 225    # NOTE: 4-byte int header!
const HEADER_GC_REFINE_ELEMENT := 228
const HEADER_GC_SASH := 231
const HEADER_GC_CL := 234
const HEADER_GC_REQUEST_CHANGE_LANGUAGE := 245
const HEADER_GC_WHISPER_DETAILS := 246
const HEADER_GC_ENTITY := 249
const HEADER_GC_KEY_AGREEMENT_COMPLETED := 0xFA
const HEADER_GC_KEY_AGREEMENT := 0xFB
const HEADER_GC_HANDSHAKE_OK := 0xFC
const HEADER_GC_PHASE := 0xFD
const HEADER_GC_BINDUDP := 0xFE
const HEADER_GC_HANDSHAKE := 0xFF

# --- Protocol Constants (Prodomo 5.3 Locale_inc.h) ---
const STATIC_XTEA_KEY_STR := "1234abcd5678efgh"
const ID_MAX_NUM := 30
const PASS_MAX_NUM := 16
const CHARACTER_NAME_MAX_LEN := 24
const GUILD_NAME_MAX_LEN := 12
const LOGIN_STATUS_MAX_LEN := 8
const PRIVATE_CODE_LENGTH := 8
const MUSIC_NAME_MAX_LEN := 24
const SHOP_HOST_ITEM_MAX_NUM := 40
const SHOP_TAB_NAME_MAX := 32
const REFINE_MATERIAL_MAX_NUM := 5
const ITEM_SOCKET_SLOT_MAX_NUM := 6      # ENABLE_EXTENDED_SOCKETS
const ITEM_ATTRIBUTE_SLOT_MAX_NUM := 7   # 5 norm + 2 rare (ENABLE_ATTR_6TH_7TH)
const POINT_MAX_NUM := 255
const SKILL_MAX_NUM := 255
const PLAYER_PER_ACCOUNT3 := 3
const PLAYER_PER_ACCOUNT4 := 4
const CHR_EQUIPPART_NUM := 6             # ARMOR, WEAPON, HEAD, HAIR, SASH, AURA

enum WirePhase {
	CLOSE = 0,
	HANDSHAKE = 1,
	LOGIN = 2,
	SELECT = 3,
	LOADING = 4,
	GAME = 5,
	DEAD = 6,
	DBCLIENT_CONNECTING = 7,
	DBCLIENT = 8,
	P2P = 9,
	AUTH = 10,
}

enum MoveFunc {
	WAIT = 0,
	MOVE = 1,
	ATTACK = 2,
	COMBO = 3,
	MOB_SKILL = 4,
	SKILL = 6,
}

enum DamageFlag {
	NORMAL = 1,
	POISON = 2,
	DODGE = 4,
	BLOCK = 8,
	PENETRATE = 16,
	CRITICAL = 32,
	FIRE = 64,
}

enum EquipPart {
	ARMOR = 0,
	WEAPON = 1,
	HEAD = 2,
	HAIR = 3,
	SASH = 4,
	AURA = 5,
}

enum ItemWindow {
	RESERVED = 0,
	INVENTORY = 1,
	EQUIPMENT = 2,
	SAFEBOX = 3,
	MALL = 4,
	DRAGON_SOUL_INVENTORY = 5,
	BELT_INVENTORY = 6,
}

enum ShopSubHeaderCG {
	END = 0,
	BUY = 1,
	SELL = 2,
	SELL2 = 3,
}

enum ShopSubHeaderGC {
	START = 0,
	END = 1,
	UPDATE_ITEM = 2,
	UPDATE_PRICE = 3,
	OK = 4,
	NOT_ENOUGH_MONEY = 5,
	SOLDOUT = 6,
	INVENTORY_FULL = 7,
	INVALID_POS = 8,
	SOLD_OUT = 9,
	START_EX = 10,
	NOT_ENOUGH_MONEY_EX = 11,
	NOT_ENOUGH_ITEM = 12,
	NOT_ENOUGH_EXP = 13,
}

# Struct byte sizes under #pragma pack(1) on 32-bit Windows (long = 4B)
const SIZE_SIMPLE_PLAYER := 70    # 4+25+1+1+4+4+2+1+2+2+4+8+4+2+1+5 = 70
const SIZE_ITEM_POS := 3          # BYTE window_type + WORD cell
const SIZE_ITEM_ATTR := 3         # BYTE bType + short sValue
const SIZE_SHOP_ITEM_EXACT := 73  # DWORD(4)+u64(8)+WORD(2)+BYTE(1)+DWORD(4)+long[6](24)+attr[7](21)+DWORD(4)+BYTE(1)+DWORD(4) = 73
const SIZE_REFINE_TABLE := 57     # DWORD(4)+DWORD(4)+BYTE(1)+int(4)+int(4)+5*(4+4)(40) = 57
const SIZE_SKILL_NEW := 6         # BYTE master + BYTE level + int32 time_t = 6 (1+255*6 = 1531)

# =============================================================================
# Little-endian PacketWriter & PacketReader helpers
# =============================================================================

class PacketWriter extends RefCounted:
	var _buf: PackedByteArray = PackedByteArray()

	func size() -> int:
		return _buf.size()

	func to_bytes() -> PackedByteArray:
		return _buf

	func write_u8(v: int) -> void:
		var p := _buf.size()
		_buf.resize(p + 1)
		_buf.encode_u8(p, v & 0xFF)

	func write_i8(v: int) -> void:
		var p := _buf.size()
		_buf.resize(p + 1)
		_buf.encode_s8(p, v)

	func write_bool(v: bool) -> void:
		write_u8(1 if v else 0)

	func write_u16(v: int) -> void:
		var p := _buf.size()
		_buf.resize(p + 2)
		_buf.encode_u16(p, v & 0xFFFF)

	func write_i16(v: int) -> void:
		var p := _buf.size()
		_buf.resize(p + 2)
		_buf.encode_s16(p, v)

	func write_u32(v: int) -> void:
		var p := _buf.size()
		_buf.resize(p + 4)
		_buf.encode_u32(p, v & 0xFFFFFFFF)

	func write_i32(v: int) -> void:
		var p := _buf.size()
		_buf.resize(p + 4)
		_buf.encode_s32(p, v)

	func write_u64(v: int) -> void:
		var p := _buf.size()
		_buf.resize(p + 8)
		_buf.encode_u64(p, v)

	func write_i64(v: int) -> void:
		var p := _buf.size()
		_buf.resize(p + 8)
		_buf.encode_s64(p, v)

	func write_f32(v: float) -> void:
		var p := _buf.size()
		_buf.resize(p + 4)
		_buf.encode_float(p, v)

	func write_bytes(raw: PackedByteArray) -> void:
		if raw.is_empty():
			return
		_buf.append_array(raw)

	func write_fixed_string(text: String, total_len: int) -> void:
		var p := _buf.size()
		_buf.resize(p + total_len)
		for i in range(total_len):
			_buf[p + i] = 0
		var raw := text.to_utf8_buffer()
		var max_copy := mini(raw.size(), maxi(0, total_len - 1))
		for i in range(max_copy):
			_buf[p + i] = raw[i]

	func write_cstr(text: String) -> void:
		var raw := text.to_utf8_buffer()
		_buf.append_array(raw)
		write_u8(0)

	func write_item_pos(window_type: int, cell: int) -> void:
		write_u8(window_type)
		write_u16(cell)


class PacketReader extends RefCounted:
	var _buf: PackedByteArray
	var offset: int = 0

	func _init(data: PackedByteArray, start_offset: int = 0) -> void:
		_buf = data
		offset = start_offset

	func remaining() -> int:
		return maxi(0, _buf.size() - offset)

	func can_read(n: int) -> bool:
		return offset + n <= _buf.size()

	func skip(n: int) -> void:
		offset = mini(_buf.size(), offset + n)

	func read_u8() -> int:
		if not can_read(1):
			return 0
		var v := _buf.decode_u8(offset)
		offset += 1
		return v

	func read_i8() -> int:
		if not can_read(1):
			return 0
		var v := _buf.decode_s8(offset)
		offset += 1
		return v

	func read_bool() -> bool:
		return read_u8() != 0

	func read_u16() -> int:
		if not can_read(2):
			return 0
		var v := _buf.decode_u16(offset)
		offset += 2
		return v

	func read_i16() -> int:
		if not can_read(2):
			return 0
		var v := _buf.decode_s16(offset)
		offset += 2
		return v

	func read_u32() -> int:
		if not can_read(4):
			return 0
		var v := _buf.decode_u32(offset)
		offset += 4
		return v

	func read_i32() -> int:
		if not can_read(4):
			return 0
		var v := _buf.decode_s32(offset)
		offset += 4
		return v

	func read_u64() -> int:
		if not can_read(8):
			return 0
		var v := _buf.decode_u64(offset)
		offset += 8
		return v

	func read_i64() -> int:
		if not can_read(8):
			return 0
		var v := _buf.decode_s64(offset)
		offset += 8
		return v

	func read_f32() -> float:
		if not can_read(4):
			return 0.0
		var v := _buf.decode_float(offset)
		offset += 4
		return v

	func read_bytes(n: int) -> PackedByteArray:
		var take := mini(n, remaining())
		var out := _buf.slice(offset, offset + take)
		offset += take
		return out

	func read_fixed_string(total_len: int) -> String:
		var raw := read_bytes(total_len)
		var zero_idx := raw.find(0)
		var trimmed := raw.slice(0, zero_idx) if zero_idx >= 0 else raw
		if trimmed.is_empty():
			return ""
		var ml := Engine.get_main_loop() as SceneTree
		if ml != null and ml.root != null:
			var vfs_node := ml.root.get_node_or_null("VFS")
			if vfs_node != null and vfs_node.has_method(&"decode_cp1250"):
				return str(vfs_node.call(&"decode_cp1250", trimmed))
		return trimmed.get_string_from_utf8()

	func read_string(byte_len: int) -> String:
		return read_fixed_string(byte_len)

	func read_item_pos() -> Dictionary:
		var win := read_u8()
		var cell := read_u16()
		return {"window_type": win, "cell": cell}

	func read_item_sockets() -> Array[int]:
		var sockets: Array[int] = []
		for _i in range(ITEM_SOCKET_SLOT_MAX_NUM):
			sockets.append(read_i32())
		return sockets

	func read_item_attrs() -> Array[Dictionary]:
		var attrs: Array[Dictionary] = []
		for _i in range(ITEM_ATTRIBUTE_SLOT_MAX_NUM):
			var t := read_u8()
			var v := read_i16()
			attrs.append({"type": t, "value": v})
		return attrs


# =============================================================================
# Utility Conversions
# =============================================================================

static func string_to_xtea_key(key_str: String) -> PackedInt32Array:
	var raw := key_str.to_ascii_buffer()
	raw.resize(16)
	var out := PackedInt32Array()
	out.resize(4)
	for i in range(4):
		out[i] = raw.decode_s32(i * 4)
	return out


static func generate_random_client_key() -> PackedInt32Array:
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var out := PackedInt32Array()
	out.resize(4)
	for i in range(4):
		out[i] = rng.randi()
	return out


static func ip_u32_to_string(ip_u32: int) -> String:
	return "%d.%d.%d.%d" % [
		ip_u32 & 0xFF,
		(ip_u32 >> 8) & 0xFF,
		(ip_u32 >> 16) & 0xFF,
		(ip_u32 >> 24) & 0xFF,
	]


# =============================================================================
# Client -> Server (CG) Packet Encoders
# =============================================================================

static func encode_handshake(handshake_id: int, time_ms: int, delta_ms: int = 0) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_HANDSHAKE)
	w.write_u32(handshake_id)
	w.write_u32(time_ms)
	w.write_i32(delta_ms)
	return w.to_bytes()


static func encode_time_sync(handshake_id: int, time_ms: int, delta_ms: int = 0) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_TIME_SYNC)
	w.write_u32(handshake_id)
	w.write_u32(time_ms)
	w.write_i32(delta_ms)
	return w.to_bytes()


static func encode_pong() -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_PONG)
	return w.to_bytes()


static func encode_state_checker() -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_STATE_CHECKER)
	return w.to_bytes()


static func encode_login3(username: String, password: String, client_key: PackedInt32Array, language_id: int = 0) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_LOGIN3)
	w.write_fixed_string(username, ID_MAX_NUM + 1)
	w.write_fixed_string(password, PASS_MAX_NUM + 1)
	for i in range(4):
		w.write_i32(client_key[i] if i < client_key.size() else 0)
	w.write_u8(language_id) # Exact 66-byte server TPacketCGLogin3 (BYTE bLanguage)
	return w.to_bytes()


static func encode_login2(username: String, login_key: int, client_key: PackedInt32Array) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_LOGIN2)
	w.write_fixed_string(username, ID_MAX_NUM + 1)
	w.write_u32(login_key)
	for i in range(4):
		w.write_i32(client_key[i] if i < client_key.size() else 0)
	return w.to_bytes()


static func encode_login(username: String, password: String) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_LOGIN)
	w.write_fixed_string(username, ID_MAX_NUM + 1)
	w.write_fixed_string(password, PASS_MAX_NUM + 1)
	return w.to_bytes()


static func encode_empire(empire_id: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_EMPIRE)
	w.write_u8(empire_id)
	return w.to_bytes()


static func encode_player_select(slot: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_PLAYER_SELECT)
	w.write_u8(slot)
	return w.to_bytes()


static func encode_player_create(slot: int, char_name: String, job_race: int, shape: int,
		con_v: int = 0, int_v: int = 0, str_v: int = 0, dex_v: int = 0) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_PLAYER_CREATE)
	w.write_u8(slot)
	w.write_fixed_string(char_name, CHARACTER_NAME_MAX_LEN + 1)
	w.write_u16(job_race)
	w.write_u8(shape)
	w.write_u8(con_v)
	w.write_u8(int_v)
	w.write_u8(str_v)
	w.write_u8(dex_v)
	return w.to_bytes()


static func encode_player_destroy(slot: int, private_code: String) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_PLAYER_DESTROY)
	w.write_u8(slot)
	var raw := private_code.to_ascii_buffer()
	raw.resize(PRIVATE_CODE_LENGTH)
	w.write_bytes(raw)
	return w.to_bytes()


static func encode_enter_game() -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_ENTERGAME)
	return w.to_bytes()


static func encode_client_version2(filename: String = "metin2client.bin", timestamp: String = "1215955205") -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_CLIENT_VERSION2)
	w.write_fixed_string(filename, 33)
	w.write_fixed_string(timestamp, 33)
	return w.to_bytes()

static func encode_move(func_type: int, arg: int, rot_deg: float, gx: int, gy: int, time_ms: int) -> PackedByteArray:
	var w := PacketWriter.new()
	var norm_rot := fposmod(rot_deg, 360.0)
	w.write_u8(HEADER_CG_CHARACTER_MOVE)
	w.write_u8(func_type)
	w.write_u8(arg)
	w.write_u8(int(norm_rot / 5.0) & 0xFF)
	w.write_i32(gx)
	w.write_i32(gy)
	w.write_u32(time_ms)
	return w.to_bytes()


static func encode_attack(attack_type: int, victim_vid: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_ATTACK)
	w.write_u8(attack_type)
	w.write_u32(victim_vid)
	w.write_u8(0) # bCRCMagicCubeProcPiece
	w.write_u8(0) # bCRCMagicCubeFilePiece
	return w.to_bytes()


static func encode_use_skill(skill_vnum: int, target_vid: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_USE_SKILL)
	w.write_u32(skill_vnum)
	w.write_u32(target_vid)
	return w.to_bytes()


static func encode_fly_targeting(target_vid: int, gx: int, gy: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_FLY_TARGETING)
	w.write_u32(target_vid)
	w.write_i32(gx)
	w.write_i32(gy)
	return w.to_bytes()


static func encode_shoot(shoot_type: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_SHOOT)
	w.write_u8(shoot_type & 0xFF)
	return w.to_bytes()


static func encode_chat(msg: String, chat_type: int = 0) -> PackedByteArray:
	var text_bytes := msg.to_utf8_buffer()
	var total_len := 4 + text_bytes.size() + 1 # sizeof(TPacketCGChat) = 4
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_CHAT)
	w.write_u16(total_len)
	w.write_u8(chat_type)
	w.write_bytes(text_bytes)
	w.write_u8(0)
	return w.to_bytes()


static func encode_whisper(target_name: String, msg: String) -> PackedByteArray:
	var text_bytes := msg.to_utf8_buffer()
	var header_size := 1 + 2 + (CHARACTER_NAME_MAX_LEN + 1) # 28
	var total_len := header_size + text_bytes.size() + 1
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_WHISPER)
	w.write_u16(total_len)
	w.write_fixed_string(target_name, CHARACTER_NAME_MAX_LEN + 1)
	w.write_bytes(text_bytes)
	w.write_u8(0)
	return w.to_bytes()


static func encode_item_use(window_type: int, cell: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_ITEM_USE)
	w.write_item_pos(window_type, cell)
	return w.to_bytes()


static func encode_item_move(src_win: int, src_cell: int, dst_win: int, dst_cell: int, count: int = 0) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_ITEM_MOVE)
	w.write_item_pos(src_win, src_cell)
	w.write_item_pos(dst_win, dst_cell)
	w.write_u16(count)
	return w.to_bytes()


static func encode_item_drop(window_type: int, cell: int, elk: int = 0) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_ITEM_DROP)
	w.write_item_pos(window_type, cell)
	w.write_u32(elk)
	return w.to_bytes()


static func encode_item_drop2(window_type: int, cell: int, gold: int = 0, count: int = 1) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_ITEM_DROP2)
	w.write_item_pos(window_type, cell)
	w.write_u32(gold)
	w.write_u16(count)
	return w.to_bytes()


static func encode_item_pickup(ground_vid: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_ITEM_PICKUP)
	w.write_u32(ground_vid)
	return w.to_bytes()


static func encode_target(vid: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_TARGET)
	w.write_u32(vid)
	return w.to_bytes()


static func encode_on_click(vid: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_ON_CLICK)
	w.write_u32(vid)
	return w.to_bytes()


static func encode_pm2v1_hello(handshake_token: int, public_key: PackedByteArray) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_KEY_AGREEMENT)
	w.write_bytes(PackedByteArray(PM2V1_MAGIC_BYTES))
	w.write_u8(PM2V1_VERSION)
	w.write_u32(handshake_token)
	if public_key.size() == 32:
		w.write_bytes(public_key)
	else:
		var z := PackedByteArray()
		z.resize(32)
		w.write_bytes(z)
	return w.to_bytes()


static func decode_pm2v1_hello(payload: PackedByteArray) -> Dictionary:
	if payload.size() < PM2V1_HELLO_WIRE_SIZE:
		return {"ok": false}
	if payload[0] != HEADER_CG_KEY_AGREEMENT:
		return {"ok": false}
	if payload[1] != 0x50 or payload[2] != 0x4D or payload[3] != 0x32 or payload[4] != 0x56:
		return {"ok": false}
	if payload[5] != PM2V1_VERSION:
		return {"ok": false}
	var r := PacketReader.new(payload)
	r.skip(6)
	var tok_or_time := r.read_u32()
	var pub := r.read_bytes(32)
	return {"ok": true, "token_or_time": tok_or_time, "public_key": pub}


static func encode_script_answer(answer: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_SCRIPT_ANSWER)
	w.write_u8(answer & 0xFF)
	return w.to_bytes()


static func encode_quest_input_string(msg: String) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_QUEST_INPUT_STRING)
	w.write_fixed_string(msg, 65)
	return w.to_bytes()


static func encode_script_button(idx: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_SCRIPT_BUTTON)
	w.write_u32(idx)
	return w.to_bytes()


static func encode_shop_end() -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_SHOP)
	w.write_u8(ShopSubHeaderCG.END)
	return w.to_bytes()


static func encode_shop_buy(shop_slot: int, count: int = 1) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_SHOP)
	w.write_u8(ShopSubHeaderCG.BUY)
	w.write_u8(count)
	w.write_u8(shop_slot)
	return w.to_bytes()


static func encode_shop_sell(inv_slot: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_SHOP)
	w.write_u8(ShopSubHeaderCG.SELL)
	w.write_u8(inv_slot)
	return w.to_bytes()


static func encode_shop_sell2(inv_slot: int, count: int = 1) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_SHOP)
	w.write_u8(ShopSubHeaderCG.SELL2)
	w.write_u8(inv_slot)
	w.write_u16(count)
	return w.to_bytes()


static func encode_refine(pos: int, refine_type: int = 0) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_REFINE)
	w.write_u8(pos)
	w.write_u8(refine_type)
	return w.to_bytes()


static func encode_warp() -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_WARP)
	return w.to_bytes()


static func encode_quickslot_add(pos: int, qtype: int, qpos: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_QUICKSLOT_ADD)
	w.write_u8(pos)
	w.write_u8(qtype)
	w.write_u8(qpos)
	return w.to_bytes()


static func encode_quickslot_del(pos: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_QUICKSLOT_DEL)
	w.write_u8(pos)
	return w.to_bytes()


static func encode_quickslot_swap(pos: int, change_pos: int) -> PackedByteArray:
	var w := PacketWriter.new()
	w.write_u8(HEADER_CG_QUICKSLOT_SWAP)
	w.write_u8(pos)
	w.write_u8(change_pos)
	return w.to_bytes()


# =============================================================================
# Server -> Client (GC) Packet Size Table & Decoders
# =============================================================================

static func is_gc_dynamic_size(header: int) -> bool:
	match header:
		HEADER_GC_CHAT, HEADER_GC_SYNC_POSITION, HEADER_GC_WHISPER, HEADER_GC_SHOP, \
		HEADER_GC_DUEL_START, HEADER_GC_SCRIPT, HEADER_GC_MESSENGER, HEADER_GC_GUILD, \
		HEADER_GC_DUNGEON, HEADER_GC_NPC_POSITION, HEADER_GC_LAND_LIST, \
		HEADER_GC_WORLD_BOSS, HEADER_GC_EVENT_INFO, HEADER_GC_PRIVATE_SHOP, \
		HEADER_GC_HYBRIDCRYPT_KEYS, HEADER_GC_HYBRIDCRYPT_SDB, HEADER_GC_AURA, \
		HEADER_GC_ENTITY:
			return true
	return false


## Returns exact byte size of the next GC packet at buf[0..], or 0 if more bytes needed, or -1 if unknown/desync.
## Supports standard 2-byte u16 dynamic packets, 4-byte u32 GC_SWITCHBOT(171), bitmask-driven GC_QUEST_INFO(81),
## and all fixed-width Prodomo 5.3 GC packets.
static func get_gc_packet_size(buf: PackedByteArray) -> int:
	if buf.is_empty():
		return 0
	var header := buf[0]
	if header == HEADER_GC_SWITCHBOT:
		if buf.size() < 5:
			return 0
		var sz32 := buf.decode_u32(1)
		return sz32 if sz32 >= 7 and sz32 <= 65536 else -1
	if header == HEADER_GC_QUEST_INFO:
		if buf.size() < 8:
			return 0
		var flag := buf[7]
		var qsz := 8
		if (flag & 1) != 0:
			qsz += 1 # is_begin
		if (flag & 2) != 0:
			qsz += 31 # title[30+1]
		if (flag & 4) != 0:
			qsz += 17 # clock_name[16+1]
		if (flag & 8) != 0:
			qsz += 4 # clock_value (i32)
		if (flag & 16) != 0:
			qsz += 17 # counter_name[16+1]
		if (flag & 32) != 0:
			qsz += 4 # counter_value (i32)
		if (flag & 64) != 0:
			qsz += 25 # icon_file[24+1]
		return qsz
	if is_gc_dynamic_size(header):
		if buf.size() < 3:
			return 0
		var sz16 := buf.decode_u16(1)
		return sz16 if sz16 >= 3 else -1
	var fixed_sz := get_gc_fixed_size(header)
	return fixed_sz if fixed_sz > 0 else -1

## Returns exact fixed byte size of a GC packet (including header), or -1 if dynamic/variable/unknown.
static func get_gc_fixed_size(header: int) -> int:
	match header:
		HEADER_GC_PHASE: return 2
		HEADER_GC_HANDSHAKE: return 13
		HEADER_GC_HANDSHAKE_OK: return 1
		HEADER_GC_BINDUDP: return 7
		HEADER_GC_PING: return 1
		HEADER_GC_AUTH_SUCCESS: return 6
		HEADER_GC_LOGIN_KEY: return 5
		HEADER_GC_LOGIN_FAILURE: return 1 + LOGIN_STATUS_MAX_LEN + 1 # 10
		HEADER_GC_LOGIN_SUCCESS3:
			return 1 + PLAYER_PER_ACCOUNT3 * (SIZE_SIMPLE_PLAYER + 4 + (GUILD_NAME_MAX_LEN + 1)) + 8
		HEADER_GC_LOGIN_SUCCESS4:
			return 1 + PLAYER_PER_ACCOUNT4 * (SIZE_SIMPLE_PLAYER + 4 + (GUILD_NAME_MAX_LEN + 1)) + 8
		HEADER_GC_PLAYER_CREATE_SUCCESS: return 2 + SIZE_SIMPLE_PLAYER # 72
		HEADER_GC_PLAYER_CREATE_FAILURE: return 2
		HEADER_GC_PLAYER_DELETE_SUCCESS: return 2
		HEADER_GC_PLAYER_DELETE_WRONG_SOCIAL_ID: return 1
		HEADER_GC_EMPIRE: return 2
		HEADER_GC_CHANNEL: return 2
		HEADER_GC_TIME: return 5
		HEADER_GC_WALK_MODE: return 6
		HEADER_GC_CHANGE_SKILL_GROUP: return 2
		HEADER_GC_MAIN_CHARACTER: return 1 + 4 + 2 + (CHARACTER_NAME_MAX_LEN + 1) + 12 + 1 # 45
		HEADER_GC_MAIN_CHARACTER2_EMPIRE: return 1 + 4 + 2 + (CHARACTER_NAME_MAX_LEN + 1) + 12 + 2 # 46
		HEADER_GC_MAIN_CHARACTER3_BGM:
			return 1 + 4 + 2 + (CHARACTER_NAME_MAX_LEN + 1) + (MUSIC_NAME_MAX_LEN + 1) + 12 + 2 # 71
		HEADER_GC_MAIN_CHARACTER4_BGM_VOL:
			return 1 + 4 + 2 + (CHARACTER_NAME_MAX_LEN + 1) + (MUSIC_NAME_MAX_LEN + 1) + 4 + 12 + 2 # 75
		HEADER_GC_CHARACTER_ADD: return 1 + 4 + 4 + 12 + 1 + 2 + 1 + 1 + 1 + 8 # 35
		HEADER_GC_CHARACTER_ADD2:
			return 1 + 4 + (CHARACTER_NAME_MAX_LEN + 1) + 4 + 12 + 1 + 2 + (CHR_EQUIPPART_NUM * 2) + 1 + 1 + 1 + 8 + 1 + 4 + 2 + 1 + 4 + 1 # 85
		HEADER_GC_CHAR_ADDITIONAL_INFO:
			# 1+4+25+(6*2)+1+4+4+4+2+1+4+1+1+1+4+1 = 70
			return 1 + 4 + (CHARACTER_NAME_MAX_LEN + 1) + (CHR_EQUIPPART_NUM * 2) + 1 + 4 + 4 + 4 + 2 + 1 + 4 + 1 + 1 + 1 + 4 + 1
		HEADER_GC_CHARACTER_DEL: return 5
		HEADER_GC_CHARACTER_UPDATE:
			# 1+4+(6*2)+1+1+1+8+4+2+4+4+1+4+1+1+1+4+1 = 55
			return 1 + 4 + (CHR_EQUIPPART_NUM * 2) + 1 + 1 + 1 + 8 + 4 + 2 + 4 + 4 + 1 + 4 + 1 + 1 + 1 + 4 + 1
		HEADER_GC_CHARACTER_UPDATE2:
			return 1 + 4 + (CHR_EQUIPPART_NUM * 2) + 1 + 1 + 1 + 8 + 4 + 2 + 4 + 1 + 4 + 1 # 44
		HEADER_GC_CHARACTER_MOVE: return 1 + 1 + 1 + 1 + 4 + 4 + 4 + 4 + 4 # 24
		HEADER_GC_STUN: return 5
		HEADER_GC_DEAD: return 5
		HEADER_GC_CHANGE_SPEED: return 7
		HEADER_GC_MOTION: return 11
		HEADER_GC_DAMAGE_INFO: return 10
		HEADER_GC_PLAYER_POINTS: return 1 + POINT_MAX_NUM * 8 # 2041
		HEADER_GC_PLAYER_POINT_CHANGE: return 4 + 4 + 1 + 8 + 8 # 25 (4-byte int header!)
		HEADER_GC_CHARACTER_GOLD: return 9 # 1 + 8
		HEADER_GC_CHARACTER_GOLD_CHANGE: return 4 + 4 + 8 + 8 # 24 (4-byte int header!)
		HEADER_GC_ITEM_SET:
			return 1 + SIZE_ITEM_POS + 4 + 1 + 4 + 4 + (ITEM_SOCKET_SLOT_MAX_NUM * 4) + (ITEM_ATTRIBUTE_SLOT_MAX_NUM * SIZE_ITEM_ATTR) # 62
		HEADER_GC_ITEM_SET2:
			return 1 + SIZE_ITEM_POS + 4 + 2 + 4 + 4 + 4 + 4 + 1 + (ITEM_SOCKET_SLOT_MAX_NUM * 4) + (ITEM_ATTRIBUTE_SLOT_MAX_NUM * SIZE_ITEM_ATTR) # 72
		HEADER_GC_ITEM_UPDATE:
			return 1 + SIZE_ITEM_POS + 2 + 4 + 4 + (ITEM_SOCKET_SLOT_MAX_NUM * 4) + (ITEM_ATTRIBUTE_SLOT_MAX_NUM * SIZE_ITEM_ATTR) # 59
		HEADER_GC_ITEM_DEL: return 5 # BYTE header + DWORD pos (__EXTENDED_SAFEBOX__)
		HEADER_GC_ITEM_USE: return 1 + SIZE_ITEM_POS + 12 # 16
		HEADER_GC_ITEM_GROUND_ADD: return 1 + 12 + 4 + 4 # 21
		HEADER_GC_ITEM_GROUND_DEL: return 5
		HEADER_GC_ITEM_OWNERSHIP: return 1 + 4 + (CHARACTER_NAME_MAX_LEN + 1) # 30
		HEADER_GC_QUICKSLOT_ADD: return 4
		HEADER_GC_QUICKSLOT_DEL: return 2
		HEADER_GC_QUICKSLOT_SWAP: return 3
		HEADER_GC_TARGET:
			# 1+4+1+4+4+1+8+8+1 = 32 (DECIMAL_HP + SHIP_DEFENSE + ELEMENT_TARGET)
			return 32
		HEADER_GC_TARGET_INFO: return 1 + 4 + 4 + 4 + 2 + 4 # 19 (EXTENDED)
		HEADER_GC_AFFECT_ADD: return 1 + 4 + 1 + 4 + 4 + 4 + 4 # 22
		HEADER_GC_AFFECT_REMOVE: return 1 + 4 + 1 # 6
		HEADER_GC_WARP: return 1 + 4 + 4 + 4 + 2 # 15
		HEADER_GC_SPECIAL_EFFECT: return 6
		HEADER_GC_REFINE_INFORMATION: return 2 + SIZE_REFINE_TABLE # 59
		HEADER_GC_REFINE_INFORMATION_NEW: return 3 + SIZE_REFINE_TABLE # 60
		HEADER_GC_SKILL_LEVEL: return 1 + SKILL_MAX_NUM
		HEADER_GC_SKILL_LEVEL_NEW: return 1 + SKILL_MAX_NUM * SIZE_SKILL_NEW
		HEADER_GC_SKILL_COOLTIME_END: return 2
		HEADER_GC_OWNERSHIP: return 9
		HEADER_GC_MOUNT: return 18
		HEADER_GC_CHARACTER_POSITION: return 6
		HEADER_GC_PVP: return 10
		HEADER_GC_CREATE_FLY: return 10
		HEADER_GC_FLY_TARGETING: return 17
		HEADER_GC_ADD_FLY_TARGETING: return 17
		HEADER_GC_PANAMA_PACK: return 1 + 256 + 32
		HEADER_GC_SPECIFIC_EFFECT: return 1 + 4 + 128
		HEADER_GC_SHOP_SIGN: return 38
		HEADER_GC_EXCHANGE: return 74
		HEADER_GC_QUEST_CONFIRM: return 74
		HEADER_GC_AUTO_SHAMAN_SKILL: return 10
		HEADER_GC_PICKUP_ITEM_SC: return 9
		HEADER_GC_PARTY_INVITE: return 5
		HEADER_GC_PARTY_ADD: return 30
		HEADER_GC_PARTY_UPDATE: return 21
		HEADER_GC_PARTY_REMOVE: return 5
		HEADER_GC_REQUEST_MAKE_GUILD: return 1
		HEADER_GC_PARTY_PARAMETER: return 2
		HEADER_GC_SAFEBOX_MONEY_CHANGE: return 5
		HEADER_GC_SAFEBOX_SET: return 72
		HEADER_GC_SAFEBOX_DEL: return 5
		HEADER_GC_SAFEBOX_WRONG_PASSWORD: return 1
		HEADER_GC_SAFEBOX_SIZE: return 2
		HEADER_GC_FISHING: return 7
		HEADER_GC_PARTY_LINK: return 9
		HEADER_GC_PARTY_UNLINK: return 9
		HEADER_GC_VIEW_EQUIP: return 1303
		HEADER_GC_CHANGE_NAME: return 30
		HEADER_GC_MALL_OPEN: return 2
		HEADER_GC_TARGET_UPDATE: return 13
		HEADER_GC_TARGET_DELETE: return 5
		HEADER_GC_TARGET_CREATE_NEW: return 43
		HEADER_GC_MALL_SET: return 72
		HEADER_GC_MALL_DEL: return 5
		HEADER_GC_LOVER_INFO: return 27
		HEADER_GC_LOVE_POINT_UPDATE: return 2
		HEADER_GC_DIG_MOTION: return 10
		HEADER_GC_BIOLOGIST: return 115
		HEADER_GC_PREMIUM_PLAYERS: return 28
		HEADER_GC_EVENT_RELOAD: return 1
		HEADER_GC_EVENT_KW_SCORE: return 7
		HEADER_GC_DAILY_GIFT: return 111
		HEADER_GC_DRAGON_SOUL_REFINE: return 5
		HEADER_GC_DS_PLUS_CHANGE_ATTR_OPEN: return 1
		HEADER_GC_DS_PLUS_CHANGE_ATTR_RESULT: return 2
		HEADER_GC_UNK_213: return 2
		HEADER_GC_CUBE_RENEWAL: return 171
		HEADER_GC_FISH_EVENT_INFO: return 10
		HEADER_GC_REFINE_ELEMENT: return 6
		HEADER_GC_SASH: return 23
		HEADER_GC_CL: return 10
		HEADER_GC_REQUEST_CHANGE_LANGUAGE: return 2
		HEADER_GC_WHISPER_DETAILS: return 27
	return -1


static func _read_simple_player(r: PacketReader) -> Dictionary:
	var id := r.read_u32()
	var char_name := r.read_fixed_string(CHARACTER_NAME_MAX_LEN + 1)
	var job_race := r.read_u8()
	var lvl := r.read_u8()
	var play_min := r.read_u32()
	var st := r.read_u8()
	var ht := r.read_u8()
	var dx := r.read_u8()
	var iq := r.read_u8()
	var main_part := r.read_u16()
	var change_name := r.read_u8()
	var hair_part := r.read_u16()
	var sash_part := r.read_u16() # ENABLE_SASH_SYSTEM
	r.skip(4) # bDummy[4]
	var gx := r.read_i32()
	var gy := r.read_i32()
	var addr := r.read_i32()
	var port := r.read_u16()
	var skill_group := r.read_u8()
	var conq_lvl := r.read_u8() # ENABLE_CONQUEROR_LEVEL
	var sm_str := r.read_u8()
	var sm_hp := r.read_u8()
	var sm_move := r.read_u8()
	var sm_imm := r.read_u8()
	if id == 0 and char_name.is_empty():
		return {}
	return {
		"id": id,
		"name": char_name,
		"race": job_race,
		"job": job_race % 4,
		"level": lvl,
		"play_minutes": play_min,
		"st": st,
		"ht": ht,
		"dx": dx,
		"iq": iq,
		"armor_vnum": main_part,
		"hair_idx": hair_part,
		"sash_vnum": sash_part,
		"change_name": change_name != 0,
		"gx": gx,
		"gy": gy,
		"addr": addr,
		"port": port,
		"skill_group": skill_group,
		"conqueror_level": conq_lvl,
		"sungma": [sm_str, sm_hp, sm_move, sm_imm],
	}


static func _read_shop_item(r: PacketReader) -> Dictionary:
	var vnum := r.read_u32()
	var price := r.read_u64()
	var count := r.read_u16()
	var display_pos := r.read_u8()
	var refine_elem := r.read_u32()
	var sockets := r.read_item_sockets()
	var attrs := r.read_item_attrs()
	var transmutation := r.read_u32()
	var price_type := r.read_u8()
	var price_vnum := r.read_u32()
	return {
		"vnum": vnum,
		"price": price,
		"count": count,
		"slot": display_pos,
		"refine_elem": refine_elem,
		"sockets": sockets,
		"attrs": attrs,
		"transmutation": transmutation,
		"price_type": price_type,
		"price_vnum": price_vnum,
	}


static func _read_refine_table(r: PacketReader) -> Dictionary:
	var src_vnum := r.read_u32()
	var result_vnum := r.read_u32()
	var mat_count := r.read_u8()
	var cost := r.read_i32()
	var prob := r.read_i32()
	var mats: Array[Dictionary] = []
	for i in range(REFINE_MATERIAL_MAX_NUM):
		var mv := r.read_u32()
		var mc := r.read_u32()
		if i < mat_count and mv > 0:
			mats.append({"vnum": mv, "count": mc})
	return {
		"src_vnum": src_vnum,
		"result_vnum": result_vnum,
		"cost": cost,
		"prob": prob,
		"materials": mats,
	}


## Decodes a complete GC packet (payload includes the leading header byte(s)).
static func decode_gc_packet(header: int, payload: PackedByteArray) -> Dictionary:
	var r := PacketReader.new(payload, 0)
	match header:
		HEADER_GC_PHASE:
			r.read_u8()
			return {"header": header, "phase": r.read_u8()}

		HEADER_GC_HANDSHAKE:
			r.read_u8()
			return {
				"header": header,
				"handshake": r.read_u32(),
				"time": r.read_u32(),
				"delta": r.read_i32(),
			}

		HEADER_GC_HANDSHAKE_OK, HEADER_GC_PING:
			return {"header": header}

		HEADER_GC_BINDUDP:
			r.read_u8()
			return {"header": header, "addr": r.read_u32(), "port": r.read_u16()}

		HEADER_GC_AUTH_SUCCESS:
			r.read_u8()
			return {
				"header": header,
				"login_key": r.read_u32(),
				"result": r.read_u8(),
			}

		HEADER_GC_LOGIN_KEY:
			r.read_u8()
			return {"header": header, "login_key": r.read_u32()}

		HEADER_GC_LOGIN_FAILURE:
			r.read_u8()
			return {"header": header, "status": r.read_fixed_string(LOGIN_STATUS_MAX_LEN + 1)}

		HEADER_GC_LOGIN_SUCCESS3, HEADER_GC_LOGIN_SUCCESS4:
			r.read_u8()
			var count := PLAYER_PER_ACCOUNT4 if header == HEADER_GC_LOGIN_SUCCESS4 else PLAYER_PER_ACCOUNT3
			var chars: Array[Dictionary] = []
			for i in range(count):
				var ch := _read_simple_player(r)
				if not ch.is_empty():
					ch["slot"] = i
				chars.append(ch)
			var gids: Array[int] = []
			for _i in range(count):
				gids.append(r.read_u32())
			for i in range(count):
				var gname := r.read_fixed_string(GUILD_NAME_MAX_LEN + 1)
				if not chars[i].is_empty():
					chars[i]["guild_id"] = gids[i]
					chars[i]["guild_name"] = gname
			return {
				"header": header,
				"characters": chars,
				"handle": r.read_u32(),
				"random_key": r.read_u32(),
			}

		HEADER_GC_PLAYER_CREATE_SUCCESS:
			r.read_u8()
			var slot := r.read_u8()
			var info := _read_simple_player(r)
			info["slot"] = slot
			return {"header": header, "slot": slot, "info": info}

		HEADER_GC_PLAYER_CREATE_FAILURE:
			r.read_u8()
			return {"header": header, "type": r.read_u8()}

		HEADER_GC_PLAYER_DELETE_SUCCESS:
			r.read_u8()
			return {"header": header, "slot": r.read_u8()}

		HEADER_GC_PLAYER_DELETE_WRONG_SOCIAL_ID:
			return {"header": header}

		HEADER_GC_EMPIRE:
			r.read_u8()
			return {"header": header, "empire": r.read_u8()}

		HEADER_GC_CHANNEL:
			r.read_u8()
			return {"header": header, "channel": r.read_u8()}

		HEADER_GC_MAIN_CHARACTER:
			r.read_u8()
			return {
				"header": header,
				"vid": r.read_u32(),
				"race": r.read_u16(),
				"name": r.read_fixed_string(CHARACTER_NAME_MAX_LEN + 1),
				"gx": r.read_i32(),
				"gy": r.read_i32(),
				"gz": r.read_i32(),
				"empire": 0,
				"skill_group": r.read_u8(),
				"bgm": "",
				"bgm_vol": 1.0,
			}

		HEADER_GC_MAIN_CHARACTER2_EMPIRE:
			r.read_u8()
			return {
				"header": header,
				"vid": r.read_u32(),
				"race": r.read_u16(),
				"name": r.read_fixed_string(CHARACTER_NAME_MAX_LEN + 1),
				"gx": r.read_i32(),
				"gy": r.read_i32(),
				"gz": r.read_i32(),
				"empire": r.read_u8(),
				"skill_group": r.read_u8(),
				"bgm": "",
				"bgm_vol": 1.0,
			}

		HEADER_GC_MAIN_CHARACTER3_BGM:
			r.read_u8()
			return {
				"header": header,
				"vid": r.read_u32(),
				"race": r.read_u16(),
				"name": r.read_fixed_string(CHARACTER_NAME_MAX_LEN + 1),
				"bgm": r.read_fixed_string(MUSIC_NAME_MAX_LEN + 1),
				"gx": r.read_i32(),
				"gy": r.read_i32(),
				"gz": r.read_i32(),
				"empire": r.read_u8(),
				"skill_group": r.read_u8(),
				"bgm_vol": 1.0,
			}

		HEADER_GC_MAIN_CHARACTER4_BGM_VOL:
			r.read_u8()
			return {
				"header": header,
				"vid": r.read_u32(),
				"race": r.read_u16(),
				"name": r.read_fixed_string(CHARACTER_NAME_MAX_LEN + 1),
				"bgm": r.read_fixed_string(MUSIC_NAME_MAX_LEN + 1),
				"bgm_vol": r.read_f32(),
				"gx": r.read_i32(),
				"gy": r.read_i32(),
				"gz": r.read_i32(),
				"empire": r.read_u8(),
				"skill_group": r.read_u8(),
			}

		HEADER_GC_CHARACTER_ADD:
			r.read_u8()
			return {
				"header": header,
				"vid": r.read_u32(),
				"angle": r.read_f32(),
				"gx": r.read_i32(),
				"gy": r.read_i32(),
				"gz": r.read_i32(),
				"type": r.read_u8(),
				"race": r.read_u16(),
				"move_speed": r.read_u8(),
				"attack_speed": r.read_u8(),
				"state_flag": r.read_u8(),
				"affect_flag0": r.read_u32(),
				"affect_flag1": r.read_u32(),
			}

		HEADER_GC_CHARACTER_ADD2:
			r.read_u8()
			var vid := r.read_u32()
			var cname := r.read_fixed_string(CHARACTER_NAME_MAX_LEN + 1)
			var angle := r.read_f32()
			var gx := r.read_i32()
			var gy := r.read_i32()
			var gz := r.read_i32()
			var btype := r.read_u8()
			var race := r.read_u16()
			var parts: Array[int] = []
			for _i in range(CHR_EQUIPPART_NUM):
				parts.append(r.read_u16())
			var mspd := r.read_u8()
			var aspd := r.read_u8()
			var sflag := r.read_u8()
			var af0 := r.read_u32()
			var af1 := r.read_u32()
			var emp := r.read_u8()
			var gid := r.read_u32()
			var align := r.read_i16()
			var pk := r.read_u8()
			var mount_vnum := r.read_u32()
			var guild_rank := r.read_u8()
			return {
				"header": header, "vid": vid, "name": cname, "angle": angle,
				"gx": gx, "gy": gy, "gz": gz, "type": btype, "race": race,
				"armor_vnum": parts[EquipPart.ARMOR], "weapon_vnum": parts[EquipPart.WEAPON],
				"hair_idx": parts[EquipPart.HAIR], "sash_vnum": parts[EquipPart.SASH],
				"aura_vnum": parts[EquipPart.AURA], "move_speed": mspd, "attack_speed": aspd,
				"state_flag": sflag, "affect_flag0": af0, "affect_flag1": af1,
				"empire": emp, "guild_id": gid, "alignment": align, "pk_mode": pk,
				"mount_vnum": mount_vnum, "guild_rank": guild_rank,
			}

		HEADER_GC_CHAR_ADDITIONAL_INFO:
			r.read_u8()
			var vid := r.read_u32()
			var cname := r.read_fixed_string(CHARACTER_NAME_MAX_LEN + 1)
			var parts: Array[int] = []
			for _i in range(CHR_EQUIPPART_NUM):
				parts.append(r.read_u16())
			var emp := r.read_u8()
			var gid := r.read_u32()
			var lvl := r.read_u32()
			var conq_lvl := r.read_u32()
			var align := r.read_i16()
			var pk := r.read_u8()
			var mount_vnum := r.read_u32()
			var refine_elem := r.read_u8()
			var guild_rank := r.read_u8()
			var premium := r.read_u8()
			var prem_time := r.read_i32()
			var lang := r.read_u8()
			return {
				"header": header, "vid": vid, "name": cname,
				"armor_vnum": parts[EquipPart.ARMOR], "weapon_vnum": parts[EquipPart.WEAPON],
				"hair_idx": parts[EquipPart.HAIR], "sash_vnum": parts[EquipPart.SASH],
				"aura_vnum": parts[EquipPart.AURA], "empire": emp, "guild_id": gid,
				"level": lvl, "conqueror_level": conq_lvl, "alignment": align,
				"pk_mode": pk, "mount_vnum": mount_vnum, "refine_elem": refine_elem,
				"guild_rank": guild_rank, "premium": premium, "premium_time": prem_time,
				"language": lang,
			}

		HEADER_GC_CHARACTER_DEL:
			r.read_u8()
			return {"header": header, "vid": r.read_u32()}

		HEADER_GC_CHARACTER_UPDATE:
			r.read_u8()
			var vid := r.read_u32()
			var parts: Array[int] = []
			for _i in range(CHR_EQUIPPART_NUM):
				parts.append(r.read_u16())
			var mspd := r.read_u8()
			var aspd := r.read_u8()
			var sflag := r.read_u8()
			var af0 := r.read_u32()
			var af1 := r.read_u32()
			var gid := r.read_u32()
			var align := r.read_i16()
			var lvl := r.read_u32()
			var conq_lvl := r.read_u32()
			var pk := r.read_u8()
			var mount_vnum := r.read_u32()
			var refine_elem := r.read_u8()
			var guild_rank := r.read_u8()
			var premium := r.read_u8()
			var prem_time := r.read_i32()
			var lang := r.read_u8()
			return {
				"header": header, "vid": vid,
				"armor_vnum": parts[EquipPart.ARMOR], "weapon_vnum": parts[EquipPart.WEAPON],
				"hair_idx": parts[EquipPart.HAIR], "sash_vnum": parts[EquipPart.SASH],
				"aura_vnum": parts[EquipPart.AURA], "move_speed": mspd, "attack_speed": aspd,
				"state_flag": sflag, "affect_flag0": af0, "affect_flag1": af1,
				"guild_id": gid, "alignment": align, "level": lvl, "conqueror_level": conq_lvl,
				"pk_mode": pk, "mount_vnum": mount_vnum, "refine_elem": refine_elem,
				"guild_rank": guild_rank, "premium": premium, "premium_time": prem_time,
				"language": lang,
			}

		HEADER_GC_CHARACTER_UPDATE2:
			r.read_u8()
			var vid := r.read_u32()
			var parts: Array[int] = []
			for _i in range(CHR_EQUIPPART_NUM):
				parts.append(r.read_u16())
			return {
				"header": header, "vid": vid,
				"armor_vnum": parts[EquipPart.ARMOR], "weapon_vnum": parts[EquipPart.WEAPON],
				"hair_idx": parts[EquipPart.HAIR], "sash_vnum": parts[EquipPart.SASH],
				"aura_vnum": parts[EquipPart.AURA],
				"move_speed": r.read_u8(), "attack_speed": r.read_u8(),
				"state_flag": r.read_u8(), "affect_flag0": r.read_u32(), "affect_flag1": r.read_u32(),
				"guild_id": r.read_u32(), "alignment": r.read_i16(), "level": r.read_u32(),
				"pk_mode": r.read_u8(), "mount_vnum": r.read_u32(), "guild_rank": r.read_u8(),
			}

		HEADER_GC_CHARACTER_MOVE:
			r.read_u8()
			return {
				"header": header,
				"func": r.read_u8(),
				"arg": r.read_u8(),
				"rot_deg": float(r.read_u8()) * 5.0,
				"vid": r.read_u32(),
				"gx": r.read_i32(),
				"gy": r.read_i32(),
				"time": r.read_u32(),
				"duration": r.read_u32(),
			}

		HEADER_GC_DEAD, HEADER_GC_STUN:
			r.read_u8()
			return {"header": header, "vid": r.read_u32()}

		HEADER_GC_DAMAGE_INFO:
			r.read_u8()
			return {
				"header": header,
				"vid": r.read_u32(),
				"flag": r.read_u8(),
				"damage": r.read_i32(),
			}

		HEADER_GC_PLAYER_POINTS:
			r.read_u8()
			var pts: Array[int] = []
			pts.resize(POINT_MAX_NUM)
			for i in range(POINT_MAX_NUM):
				pts[i] = r.read_i64()
			return {"header": header, "points": pts}

		HEADER_GC_PLAYER_POINT_CHANGE:
			r.read_i32() # 4-byte int header!
			return {
				"header": header,
				"vid": r.read_u32(),
				"type": r.read_u8(),
				"amount": r.read_i64(),
				"value": r.read_i64(),
			}

		HEADER_GC_CHARACTER_GOLD:
			r.read_u8()
			return {"header": header, "gold": r.read_u64()}

		HEADER_GC_CHARACTER_GOLD_CHANGE:
			r.read_i32() # 4-byte int header!
			return {
				"header": header,
				"vid": r.read_u32(),
				"amount": r.read_i64(),
				"value": r.read_u64(),
			}

		HEADER_GC_CHAT:
			r.read_u8()
			var total_sz := r.read_u16()
			var chat_type := r.read_u8()
			var vid := r.read_u32()
			var emp := r.read_u8()
			var can_fmt := r.read_bool() # LOCALE_STRING_RENEWAL
			var msg_len := maxi(0, total_sz - 10)
			var text := r.read_string(msg_len)
			return {
				"header": header, "type": chat_type, "vid": vid,
				"empire": emp, "can_format": can_fmt, "text": text,
			}

		HEADER_GC_WHISPER:
			r.read_u8()
			var total_sz := r.read_u16()
			var wtype := r.read_u8()
			var sender := r.read_fixed_string(CHARACTER_NAME_MAX_LEN + 1)
			var can_fmt := r.read_bool() # LOCALE_STRING_RENEWAL
			var msg_len := maxi(0, total_sz - (4 + CHARACTER_NAME_MAX_LEN + 1 + 1))
			var text := r.read_string(msg_len)
			return {
				"header": header, "type": wtype, "sender": sender,
				"can_format": can_fmt, "text": text,
			}

		HEADER_GC_ITEM_SET:
			r.read_u8()
			var pos := r.read_item_pos()
			return {
				"header": header, "pos": pos, "vnum": r.read_u32(),
				"count": r.read_u8(), "refine_elem": r.read_u32(),
				"transmutation": r.read_u32(),
				"sockets": r.read_item_sockets(), "attrs": r.read_item_attrs(),
			}

		HEADER_GC_ITEM_SET2:
			r.read_u8()
			var pos := r.read_item_pos()
			return {
				"header": header, "pos": pos, "vnum": r.read_u32(),
				"count": r.read_u16(), "refine_elem": r.read_u32(),
				"transmutation": r.read_u32(), "flags": r.read_u32(),
				"anti_flags": r.read_u32(), "highlight": r.read_bool(),
				"sockets": r.read_item_sockets(), "attrs": r.read_item_attrs(),
			}

		HEADER_GC_ITEM_UPDATE:
			r.read_u8()
			var pos := r.read_item_pos()
			return {
				"header": header, "pos": pos, "count": r.read_u16(),
				"refine_elem": r.read_u32(), "transmutation": r.read_u32(),
				"sockets": r.read_item_sockets(), "attrs": r.read_item_attrs(),
			}

		HEADER_GC_ITEM_DEL:
			r.read_u8()
			return {"header": header, "pos": r.read_u32()}

		HEADER_GC_ITEM_USE:
			r.read_u8()
			return {
				"header": header, "pos": r.read_item_pos(),
				"ch_vid": r.read_u32(), "victim_vid": r.read_u32(), "vnum": r.read_u32(),
			}

		HEADER_GC_ITEM_GROUND_ADD:
			r.read_u8()
			return {
				"header": header, "gx": r.read_i32(), "gy": r.read_i32(),
				"gz": r.read_i32(), "vid": r.read_u32(), "vnum": r.read_u32(),
			}

		HEADER_GC_ITEM_GROUND_DEL:
			r.read_u8()
			return {"header": header, "vid": r.read_u32()}

		HEADER_GC_ITEM_OWNERSHIP:
			r.read_u8()
			return {
				"header": header, "vid": r.read_u32(),
				"owner_name": r.read_fixed_string(CHARACTER_NAME_MAX_LEN + 1),
			}

		HEADER_GC_QUICKSLOT_ADD:
			r.read_u8()
			return {"header": header, "pos": r.read_u8(), "type": r.read_u8(), "slot_pos": r.read_u8()}

		HEADER_GC_QUICKSLOT_DEL:
			r.read_u8()
			return {"header": header, "pos": r.read_u8()}

		HEADER_GC_QUICKSLOT_SWAP:
			r.read_u8()
			return {"header": header, "pos": r.read_u8(), "change_pos": r.read_u8()}

		HEADER_GC_TARGET:
			r.read_u8()
			return {
				"header": header,
				"vid": r.read_u32(),
				"hp_pct": r.read_u8(),
				"hp": r.read_i32(),
				"max_hp": r.read_i32(),
				"alliance": r.read_bool(),
				"alliance_hp": r.read_i64(),
				"alliance_max_hp": r.read_i64(),
				"element": r.read_u8(),
			}

		HEADER_GC_TARGET_INFO:
			r.read_u8()
			return {
				"header": header, "vid": r.read_u32(), "race": r.read_u32(),
				"vnum": r.read_u32(), "count": r.read_u16(), "rarity": r.read_u32(),
			}

		HEADER_GC_AFFECT_ADD:
			r.read_u8()
			return {
				"header": header,
				"type": r.read_u32(),
				"apply_on": r.read_u8(),
				"value": r.read_i32(),
				"flag": r.read_u32(),
				"duration": r.read_i32(),
				"sp_cost": r.read_i32(),
			}

		HEADER_GC_AFFECT_REMOVE:
			r.read_u8()
			return {"header": header, "type": r.read_u32(), "apply_on": r.read_u8()}

		HEADER_GC_SHOP:
			r.read_u8()
			var _sz := r.read_u16()
			var sub := r.read_u8()
			var res: Dictionary = {"header": header, "subheader": sub, "items": []}
			if sub == ShopSubHeaderGC.START:
				var items: Array[Dictionary] = []
				for _i in range(SHOP_HOST_ITEM_MAX_NUM):
					if not r.can_read(SIZE_SHOP_ITEM_EXACT):
						break
					var it := _read_shop_item(r)
					if int(it["vnum"]) > 0:
						items.append(it)
				res["items"] = items
			elif sub == ShopSubHeaderGC.START_EX:
				res["owner_vid"] = r.read_u32()
				var tab_count := r.read_u8()
				var items: Array[Dictionary] = []
				for t_idx in range(tab_count):
					if not r.can_read(SHOP_TAB_NAME_MAX + 1):
						break
					var tab_name := r.read_fixed_string(SHOP_TAB_NAME_MAX)
					var _coin := r.read_u8()
					if t_idx == 0:
						res["shop_name"] = tab_name
					for _i in range(SHOP_HOST_ITEM_MAX_NUM):
						if not r.can_read(SIZE_SHOP_ITEM_EXACT):
							break
						var it := _read_shop_item(r)
						if int(it["vnum"]) > 0:
							items.append(it)
				res["items"] = items
			return res

		HEADER_GC_WARP:
			r.read_u8()
			return {
				"header": header,
				"gx": r.read_i32(),
				"gy": r.read_i32(),
				"addr": r.read_u32(),
				"port": r.read_u16(),
			}

		HEADER_GC_SPECIAL_EFFECT:
			r.read_u8()
			return {"header": header, "type": r.read_u8(), "vid": r.read_u32()}

		HEADER_GC_REFINE_INFORMATION:
			r.read_u8()
			var pos := r.read_u8()
			return {"header": header, "type": 0, "pos": pos, "table": _read_refine_table(r)}

		HEADER_GC_REFINE_INFORMATION_NEW:
			r.read_u8()
			var rtype := r.read_u8()
			var pos := r.read_u8()
			return {"header": header, "type": rtype, "pos": pos, "table": _read_refine_table(r)}

		HEADER_GC_CHANGE_SPEED:
			r.read_u8()
			return {"header": header, "vid": r.read_u32(), "moving_speed": r.read_u16()}

		HEADER_GC_SKILL_LEVEL:
			r.read_u8()
			var lvls: Array[int] = []
			for _i in range(SKILL_MAX_NUM):
				lvls.append(r.read_u8())
			return {"header": header, "levels": lvls}

		HEADER_GC_SKILL_LEVEL_NEW:
			r.read_u8()
			var skills_arr: Array[Dictionary] = []
			for _i in range(SKILL_MAX_NUM):
				var master_type: int = r.read_u8()
				var level: int = r.read_u8()
				var next_read_time: int = r.read_i32()
				skills_arr.append({
					"master_type": master_type,
					"level": level,
					"next_read_time": next_read_time,
				})
			return {"header": header, "skills": skills_arr}

		HEADER_GC_SCRIPT:
			r.read_u8()
			var _sz := r.read_u16()
			var skin := r.read_u8()
			var src_sz := r.read_u16()
			var script_txt := r.read_string(src_sz)
			return {"header": header, "skin": skin, "script": script_txt}

		HEADER_GC_NPC_POSITION:
			r.read_u8()
			var _sz := r.read_u16()
			var cnt := r.read_u16()
			var entries: Array[Dictionary] = []
			for _i in range(cnt):
				if not r.can_read(1 + CHARACTER_NAME_MAX_LEN + 1 + 8):
					break
				var ntype := r.read_u8()
				var nname := r.read_fixed_string(CHARACTER_NAME_MAX_LEN + 1)
				var nx := r.read_i32()
				var ny := r.read_i32()
				entries.append({"type": ntype, "name": nname, "x": nx, "y": ny})
			return {"header": header, "entries": entries}

		HEADER_GC_RESPOND_CHANNELSTATUS:
			r.read_u8()
			var count := r.read_i32()
			var statuses: Dictionary = {}
			for _i in range(maxi(0, count)):
				if not r.can_read(3):
					break
				var p := r.read_u16()
				var st := r.read_u8()
				statuses[p] = st
			return {"header": header, "statuses": statuses}

	return {"header": header, "raw_size": payload.size()}
