class_name Metin2NetworkStream
extends RefCounted
## Real non-blocking StreamPeerTCP client for Metin2 Prodomo 5.3.
## Implements AccountConnector (Auth TCP -> Handshake -> XTEA static -> LOGIN3 -> AUTH_SUCCESS),
## GameStream (Game TCP -> Handshake -> XTEA static LOGIN2 -> asymmetric Myevan XTEA ->
## Select -> Loading -> Game -> Warp reconnect), and ServerStateChecker (206 -> 210).

signal phase_changed(new_phase: int)
signal login_failed(reason: String)
signal character_list_updated(characters: Array)
signal character_created(slot: int, info: Dictionary)
signal character_create_failed(reason: String)
signal warp_started()
signal loading_started(map_name: String, spawn_pos: Vector3)
signal actor_added(info: Dictionary)
signal actor_removed(vid: int)
signal actor_moved(vid: int, func_type: int, arg: int, rot_deg: float, dst_pos: Vector3, duration_ms: int)
signal actor_updated(vid: int, patch: Dictionary)
signal actor_died(vid: int)
signal damage_received(victim_vid: int, damage: int, flag: int, is_main_target: bool)
signal skill_cast_received(caster_vid: int, skill_vnum: int, target_vid: int, target_pos: Vector3)
signal ground_item_added(vid: int, vnum: int, count: int, pos: Vector3, owner_name: String)
signal ground_item_removed(vid: int)
signal effect_triggered(vid: int, effect_name: String, pos: Vector3)
signal refine_dialog_opened(inv_cell: int, item_vnum: int, next_vnum: int, cost: int, chance: int)
signal channel_status_updated(statuses: Dictionary)
signal server_command_received(cmd: String)
signal npc_positions_received(entries: Array)
signal quest_script_received(skin: int, script: String)

const CONNECT_TIMEOUT_SEC := 8.0
const PROBE_TIMEOUT_SEC := 4.0

# Client-side phase IDs matching NetClient.Phase
const PHASE_OFFLINE := 0
const PHASE_HANDSHAKE := 1
const PHASE_LOGIN := 2
const PHASE_SELECT := 3
const PHASE_CREATE := 4
const PHASE_LOADING := 5
const PHASE_GAME := 6


# =============================================================================
# Non-blocking XTEA-capable TCP Channel
# =============================================================================

class TeaTcpChannel extends RefCounted:
	var peer: StreamPeerTCP = StreamPeerTCP.new()
	var is_open: bool = false
	var was_connected: bool = false
	var connect_elapsed: float = 0.0
	var security_enabled: bool = false
	var encrypt_key: PackedInt32Array = PackedInt32Array()
	var decrypt_key: PackedInt32Array = PackedInt32Array()

	# Modern PM2V1 AEAD framed transport (X25519 + ChaCha20-Poly1305 + SHA-256)
	var pm2v1_enabled: bool = false
	var pm2v1_pending: bool = false
	var pm2v1_failed: bool = false
	var pm2v1_handshake_token: int = 0
	var pm2v1_server_time_ms: int = 0
	var pm2v1_c2s_key: PackedByteArray = PackedByteArray()
	var pm2v1_s2c_key: PackedByteArray = PackedByteArray()
	var pm2v1_send_seq: int = 0
	var pm2v1_recv_seq: int = 0
	var pm2v1_frames_in: int = 0
	var pm2v1_frames_out: int = 0
	var _pm2v1_secret: PackedByteArray = PackedByteArray()
	var _pm2v1_client_pub: PackedByteArray = PackedByteArray()

	var _raw_recv: PackedByteArray = PackedByteArray()
	var _plain_recv: PackedByteArray = PackedByteArray()
	var _pending_wire_send: PackedByteArray = PackedByteArray()

	func connect_to(ip: String, port: int) -> Error:
		close()
		peer = StreamPeerTCP.new()
		var err := peer.connect_to_host(ip, port)
		if err == OK:
			is_open = true
			was_connected = false
			connect_elapsed = 0.0
		return err

	func close() -> void:
		if peer != null:
			peer.disconnect_from_host()
		is_open = false
		was_connected = false
		connect_elapsed = 0.0
		security_enabled = false
		encrypt_key = PackedInt32Array()
		decrypt_key = PackedInt32Array()
		pm2v1_enabled = false
		pm2v1_pending = false
		pm2v1_failed = false
		pm2v1_handshake_token = 0
		pm2v1_server_time_ms = 0
		pm2v1_c2s_key.clear()
		pm2v1_s2c_key.clear()
		pm2v1_send_seq = 0
		pm2v1_recv_seq = 0
		pm2v1_frames_in = 0
		pm2v1_frames_out = 0
		_pm2v1_secret.clear()
		_pm2v1_client_pub.clear()
		_raw_recv.clear()
		_plain_recv.clear()
		_pending_wire_send.clear()

	func start_pm2v1_upgrade(handshake_token: int) -> bool:
		if not is_open or pm2v1_enabled or pm2v1_pending or security_enabled:
			return false
		var kp: Dictionary = VFS.pm2v1_keygen()
		if not bool(kp.get("ok", false)):
			return false
		_pm2v1_secret = kp["secret"]
		_pm2v1_client_pub = kp["public"]
		pm2v1_handshake_token = handshake_token
		pm2v1_pending = true
		var hello := PacketCodec.encode_pm2v1_hello(handshake_token, _pm2v1_client_pub)
		_pending_wire_send.append_array(hello)
		flush_send()
		return true

	func set_security_mode(enabled: bool, enc_key: PackedInt32Array, dec_key: PackedInt32Array) -> void:
		if pm2v1_enabled:
			return
		flush_send()
		security_enabled = enabled
		encrypt_key = enc_key
		decrypt_key = dec_key
		# Decrypt any already-queued raw bytes in 8-byte blocks if security was just enabled
		if security_enabled and _raw_recv.size() >= 8:
			_decrypt_raw_blocks()

	func get_status() -> int:
		return peer.get_status() if peer != null else StreamPeerTCP.STATUS_NONE

	func is_connected_peer() -> bool:
		return is_open and get_status() == StreamPeerTCP.STATUS_CONNECTED

	func queue_packet(plain: PackedByteArray) -> void:
		if not is_open or plain.is_empty():
			return
		if pm2v1_enabled:
			var sealed := VFS.pm2v1_seal(pm2v1_c2s_key, pm2v1_send_seq, plain)
			if sealed.is_empty():
				pm2v1_failed = true
				return
			pm2v1_send_seq += 1
			pm2v1_frames_out += 1
			_pending_wire_send.append_array(sealed)
		elif security_enabled:
			var enc := VFS.tea_encrypt(plain, encrypt_key)
			_pending_wire_send.append_array(enc)
		else:
			_pending_wire_send.append_array(plain)
		flush_send()

	func flush_send() -> void:
		if not is_connected_peer() or _pending_wire_send.is_empty():
			return
		var res: Array = peer.put_partial_data(_pending_wire_send)
		var err: int = int(res[0])
		var sent: int = int(res[1])
		if err == OK and sent > 0:
			if sent >= _pending_wire_send.size():
				_pending_wire_send.clear()
			else:
				_pending_wire_send = _pending_wire_send.slice(sent)

	func poll(delta: float) -> int:
		if not is_open:
			return StreamPeerTCP.STATUS_NONE
		peer.poll()
		var st := peer.get_status()
		if st == StreamPeerTCP.STATUS_CONNECTING:
			connect_elapsed += delta
			return st
		if st == StreamPeerTCP.STATUS_CONNECTED:
			if not was_connected:
				was_connected = true
				peer.set_no_delay(true)
			flush_send()
			_pump_recv()
			if pm2v1_failed:
				return StreamPeerTCP.STATUS_ERROR
			return st
		return st

	func _pump_recv() -> void:
		var avail := peer.get_available_bytes()
		if avail <= 0:
			return
		var res: Array = peer.get_partial_data(avail)
		var err: int = int(res[0])
		if err != OK:
			return
		var chunk: PackedByteArray = res[1]
		if chunk.is_empty():
			return
		if pm2v1_enabled:
			_raw_recv.append_array(chunk)
			_drain_aead_frames()
		elif pm2v1_pending:
			_raw_recv.append_array(chunk)
			_try_complete_pm2v1_upgrade()
		elif security_enabled:
			_raw_recv.append_array(chunk)
			_decrypt_raw_blocks()
		else:
			_plain_recv.append_array(chunk)

	func _try_complete_pm2v1_upgrade() -> void:
		if not pm2v1_pending or _raw_recv.is_empty():
			return
		if _raw_recv[0] != PacketCodec.HEADER_CG_KEY_AGREEMENT:
			# Peer does not support PM2V1 (legacy server reply) — fall back transparently
			pm2v1_pending = false
			_pm2v1_secret.clear()
			_pm2v1_client_pub.clear()
			_plain_recv.append_array(_raw_recv)
			_raw_recv.clear()
			return
		if _raw_recv.size() < PacketCodec.PM2V1_HELLO_WIRE_SIZE:
			return
		var srv_hello_raw := _raw_recv.slice(0, PacketCodec.PM2V1_HELLO_WIRE_SIZE)
		var dec := PacketCodec.decode_pm2v1_hello(srv_hello_raw)
		if not bool(dec.get("ok", false)):
			pm2v1_failed = true
			return
		var derived: Dictionary = VFS.pm2v1_derive_keys(
			pm2v1_handshake_token,
			_pm2v1_secret,
			_pm2v1_client_pub,
			dec["public_key"]
		)
		# Immediately scrub ephemeral X25519 secret for forward secrecy
		_pm2v1_secret.fill(0)
		_pm2v1_secret.clear()
		_pm2v1_client_pub.clear()
		if not bool(derived.get("ok", false)):
			pm2v1_failed = true
			return
		pm2v1_c2s_key = derived["c2s"]
		pm2v1_s2c_key = derived["s2c"]
		pm2v1_server_time_ms = int(dec["token_or_time"])
		pm2v1_pending = false
		pm2v1_enabled = true
		pm2v1_send_seq = 0
		pm2v1_recv_seq = 0
		if _raw_recv.size() > PacketCodec.PM2V1_HELLO_WIRE_SIZE:
			_raw_recv = _raw_recv.slice(PacketCodec.PM2V1_HELLO_WIRE_SIZE)
			_drain_aead_frames()
		else:
			_raw_recv.clear()

	func _drain_aead_frames() -> void:
		while _raw_recv.size() >= 4:
			var pt_len: int = _raw_recv.decode_u32(0)
			if pt_len <= 0 or pt_len > 1048576:
				pm2v1_failed = true
				push_error("[PM2V1] Invalid AEAD frame length: %d" % pt_len)
				return
			var total_wire: int = 4 + pt_len + 16
			if _raw_recv.size() < total_wire:
				return
			var wire_frame := _raw_recv.slice(0, total_wire)
			var opened: Dictionary = VFS.pm2v1_open(pm2v1_s2c_key, pm2v1_recv_seq, wire_frame)
			if not bool(opened.get("ok", false)):
				pm2v1_failed = true
				push_error("[PM2V1] Poly1305 AEAD authentication failed at seq=%d" % pm2v1_recv_seq)
				return
			pm2v1_recv_seq += 1
			pm2v1_frames_in += 1
			_plain_recv.append_array(opened["data"])
			if total_wire >= _raw_recv.size():
				_raw_recv.clear()
			else:
				_raw_recv = _raw_recv.slice(total_wire)

	func _decrypt_raw_blocks() -> void:
		var aligned := _raw_recv.size() & ~7
		if aligned <= 0:
			return
		var to_dec := _raw_recv.slice(0, aligned)
		var dec := VFS.tea_decrypt(to_dec, decrypt_key)
		_plain_recv.append_array(dec)
		if aligned >= _raw_recv.size():
			_raw_recv.clear()
		else:
			_raw_recv = _raw_recv.slice(aligned)

	func strip_leading_zero_padding() -> void:
		if pm2v1_enabled:
			return # PM2V1 AEAD frames are exact-length; never zero-padded
		var idx := 0
		var sz := _plain_recv.size()
		while idx < sz and _plain_recv[idx] == 0:
			idx += 1
		if idx > 0:
			if idx >= sz:
				_plain_recv.clear()
			else:
				_plain_recv = _plain_recv.slice(idx)

	func plain_size() -> int:
		return _plain_recv.size()

	func peek_u8(offset: int = 0) -> int:
		if offset >= _plain_recv.size():
			return 0
		return _plain_recv[offset]

	func peek_u16(offset: int) -> int:
		if offset + 2 > _plain_recv.size():
			return 0
		return _plain_recv.decode_u16(offset)

	func pop_bytes(n: int) -> PackedByteArray:
		var take := mini(n, _plain_recv.size())
		var out := _plain_recv.slice(0, take)
		if take >= _plain_recv.size():
			_plain_recv.clear()
		else:
			_plain_recv = _plain_recv.slice(take)
		return out

	func try_pop_gc_packet() -> Dictionary:
		strip_leading_zero_padding()
		if _plain_recv.is_empty():
			return {"ok": false}
		var header := _plain_recv[0]
		var pkt_sz := PacketCodec.get_gc_packet_size(_plain_recv)
		if pkt_sz == 0:
			return {"ok": false}
		if pkt_sz < 0:
			pop_bytes(1)
			return {"ok": false, "unknown": header}
		if _plain_recv.size() < pkt_sz:
			return {"ok": false}
		return {"ok": true, "header": header, "payload": pop_bytes(pkt_sz)}
# =============================================================================
# Async TCP Channel Status Probe (ServerStateChecker: 206 -> 210)
# =============================================================================

class ChannelProbe extends RefCounted:
	var peer: StreamPeerTCP = StreamPeerTCP.new()
	var active: bool = false
	var sent_request: bool = false
	var elapsed: float = 0.0
	var ports: Array[int] = []
	var recv_buf: PackedByteArray = PackedByteArray()

	func start(ip: String, target_ports: Array) -> void:
		stop()
		ports.clear()
		for p in target_ports:
			ports.append(int(p))
		if ports.is_empty():
			return
		peer = StreamPeerTCP.new()
		var err := peer.connect_to_host(ip, ports[0])
		if err == OK:
			active = true
			sent_request = false
			elapsed = 0.0
			recv_buf.clear()

	func stop() -> void:
		if peer != null:
			peer.disconnect_from_host()
		active = false
		sent_request = false
		elapsed = 0.0
		recv_buf.clear()

	## Returns empty Dictionary while still in flight, or completed {port: status} when done.
	func poll(delta: float) -> Dictionary:
		if not active:
			return {}
		elapsed += delta
		peer.poll()
		var st := peer.get_status()
		if st == StreamPeerTCP.STATUS_ERROR or st == StreamPeerTCP.STATUS_NONE or elapsed >= PROBE_TIMEOUT_SEC:
			var fallback: Dictionary = {}
			for p in ports:
				fallback[p] = 0
			stop()
			return fallback
		if st == StreamPeerTCP.STATUS_CONNECTED:
			if not sent_request:
				sent_request = true
				peer.set_no_delay(true)
				peer.put_data(PacketCodec.encode_state_checker())
			var avail := peer.get_available_bytes()
			if avail > 0:
				var res: Array = peer.get_partial_data(avail)
				if int(res[0]) == OK:
					var chunk: PackedByteArray = res[1]
					recv_buf.append_array(chunk)
			# Skip leading GC_PHASE (2B), GC_HANDSHAKE (13B), GC_HANDSHAKE_OK (1B), or 0-byte keepalives
			# sent immediately by real Metin2/Prodomo channel listeners on connect.
			while not recv_buf.is_empty():
				var b0 := recv_buf[0]
				if b0 == 0 or b0 == PacketCodec.HEADER_GC_HANDSHAKE_OK:
					recv_buf = recv_buf.slice(1)
				elif b0 == PacketCodec.HEADER_GC_PHASE:
					if recv_buf.size() < 2:
						break
					recv_buf = recv_buf.slice(2)
				elif b0 == PacketCodec.HEADER_GC_HANDSHAKE:
					if recv_buf.size() < 13:
						break
					recv_buf = recv_buf.slice(13)
				else:
					break
			# Header(1) + int32 count(4) + count * (short port(2) + byte status(1))
			if recv_buf.size() >= 5 and recv_buf[0] == PacketCodec.HEADER_GC_RESPOND_CHANNELSTATUS:
				var count := recv_buf.decode_s32(1)
				var expected := 5 + maxi(0, count) * 3
				if recv_buf.size() >= expected:
					var decoded := PacketCodec.decode_gc_packet(
						PacketCodec.HEADER_GC_RESPOND_CHANNELSTATUS,
						recv_buf.slice(0, expected)
					)
					var statuses: Dictionary = {}
					for p in ports:
						statuses[p] = 0
					var wire_map: Dictionary = decoded.get("statuses", {})
					for p_key in wire_map.keys():
						statuses[int(p_key)] = int(wire_map[p_key])
					stop()
					return statuses
		return {}


# =============================================================================
# Metin2NetworkStream State
# =============================================================================

var phase: int = PHASE_OFFLINE
var online_connected: bool = false
var is_warping: bool = false
var account_characters: Array[Dictionary] = []
var selected_slot: int = 0

var _auth_channel: TeaTcpChannel = TeaTcpChannel.new()
var _game_channel: TeaTcpChannel = TeaTcpChannel.new()
var _probe: ChannelProbe = ChannelProbe.new()
var debug_packets_seen: Dictionary = {}
var debug_unknown_headers: Array[int] = []

var _server_ip: String = ""
var _auth_port: int = 30001
var _game_port: int = 30003
var _username: String = ""
var _password: String = ""
var _login_key: int = 0
var _client_key: PackedInt32Array = PackedInt32Array()
var _direct_enter_slot: int = -1

var _server_time_offset_ms: int = 0
var _current_map_name: String = "metin2_map_c1"
var _map_base_x: int = 921600
var _map_base_y: int = 204800

var _atlas_entries: Array[Dictionary] = []
var _atlas_loaded: bool = false
var _world_height_provider: Callable = Callable()

# Pending actor data keyed by VID so CharAdd + CharAdditionalInfo merge smoothly
var _actors: Dictionary = {} # vid -> Dictionary
var _ground_items: Dictionary = {} # vid -> Dictionary
var _active_shop_name: String = "Shop"
var prefer_modern_aead: bool = true

func is_modern_aead() -> bool:
	return _game_channel.pm2v1_enabled or _auth_channel.pm2v1_enabled

func get_transport_stats() -> Dictionary:
	return {
		"prefer_modern_aead": prefer_modern_aead,
		"auth_pm2v1": _auth_channel.pm2v1_enabled,
		"game_pm2v1": _game_channel.pm2v1_enabled,
		"game_aead_in": _game_channel.pm2v1_frames_in,
		"game_aead_out": _game_channel.pm2v1_frames_out,
		"game_legacy_xtea": _game_channel.security_enabled and not _game_channel.pm2v1_enabled,
	}


func set_world_height_provider(provider: Callable) -> void:
	_world_height_provider = provider


func connect_login(ip: String, auth_port: int, game_port: int, username: String, password: String) -> void:
	disconnect_all()
	_ensure_atlas_loaded()
	_server_ip = ip
	_auth_port = auth_port
	_game_port = game_port
	_username = username
	_password = password
	_login_key = 0
	_direct_enter_slot = -1
	_client_key = PacketCodec.generate_random_client_key()

	_set_phase(PHASE_HANDSHAKE)
	var err := _auth_channel.connect_to(_server_ip, _auth_port)
	if err != OK:
		_set_phase(PHASE_OFFLINE)
		login_failed.emit("CONNECT_FAILED")


func disconnect_all() -> void:
	_auth_channel.close()
	_game_channel.close()
	online_connected = false
	is_warping = false
	_login_key = 0
	_direct_enter_slot = -1
	_actors.clear()
	_ground_items.clear()
	_set_phase(PHASE_OFFLINE)

func probe_channel_status(ip: String, ports: Array) -> void:
	_probe.start(ip, ports)


func poll(delta: float) -> void:
	# 1. Poll async channel status probe
	if _probe.active:
		var statuses := _probe.poll(delta)
		if not statuses.is_empty():
			channel_status_updated.emit(statuses)

	# 2. Poll Auth socket (AccountConnector)
	if _auth_channel.is_open:
		var st := _auth_channel.poll(delta)
		if st == StreamPeerTCP.STATUS_CONNECTING and _auth_channel.connect_elapsed >= CONNECT_TIMEOUT_SEC:
			_auth_channel.close()
			is_warping = false
			_set_phase(PHASE_OFFLINE)
			login_failed.emit("AUTH_TIMEOUT")
		elif st == StreamPeerTCP.STATUS_ERROR or (st == StreamPeerTCP.STATUS_NONE and _auth_channel.was_connected):
			_auth_channel.close()
			if _login_key == 0:
				is_warping = false
				_set_phase(PHASE_OFFLINE)
				login_failed.emit("AUTH_DISCONNECTED")
		elif st == StreamPeerTCP.STATUS_CONNECTED:
			_pump_auth_packets()

	# 3. Poll Game socket (GameStream)
	if _game_channel.is_open:
		var st := _game_channel.poll(delta)
		if st == StreamPeerTCP.STATUS_CONNECTING and _game_channel.connect_elapsed >= CONNECT_TIMEOUT_SEC:
			_game_channel.close()
			online_connected = false
			is_warping = false
			_set_phase(PHASE_OFFLINE)
			login_failed.emit("GAME_TIMEOUT")
		elif st == StreamPeerTCP.STATUS_ERROR or (st == StreamPeerTCP.STATUS_NONE and _game_channel.was_connected):
			_game_channel.close()
			online_connected = false
			is_warping = false
			_set_phase(PHASE_OFFLINE)
			login_failed.emit("DISCONNECTED")
		elif st == StreamPeerTCP.STATUS_CONNECTED:
			_pump_game_packets()


# =============================================================================
# AccountConnector Packet Loop (Auth Server)
# =============================================================================

func _pump_auth_packets() -> void:
	var guard := 0
	while _auth_channel.is_open and guard < 64:
		guard += 1
		var pkt := _auth_channel.try_pop_gc_packet()
		if not bool(pkt.get("ok", false)):
			if pkt.has("unknown"):
				push_warning("[AuthTCP] Unknown GC header: %d" % int(pkt["unknown"]))
			break
		var header: int = int(pkt["header"])
		var decoded := PacketCodec.decode_gc_packet(header, pkt["payload"])
		_handle_auth_packet(header, decoded)


func _handle_auth_packet(header: int, d: Dictionary) -> void:
	match header:
		PacketCodec.HEADER_GC_HANDSHAKE:
			var t: int = int(d["time"])
			var dl: int = int(d["delta"])
			var tok: int = int(d["handshake"])
			_server_time_offset_ms = (t + dl) - Time.get_ticks_msec()
			if prefer_modern_aead and not _auth_channel.pm2v1_enabled and not _auth_channel.pm2v1_pending:
				if _auth_channel.start_pm2v1_upgrade(tok):
					return
			_auth_channel.queue_packet(PacketCodec.encode_handshake(tok, t + dl + dl, 0))

		PacketCodec.HEADER_GC_PHASE:
			var wp: int = int(d["phase"])
			if wp == PacketCodec.WirePhase.HANDSHAKE:
				_set_phase(PHASE_HANDSHAKE)
			elif wp == PacketCodec.WirePhase.AUTH:
				_set_phase(PHASE_LOGIN)
				if _auth_channel.pm2v1_enabled:
					_server_time_offset_ms = _auth_channel.pm2v1_server_time_ms - Time.get_ticks_msec()
				else:
					var static_key := PacketCodec.string_to_xtea_key(PacketCodec.STATIC_XTEA_KEY_STR)
					_auth_channel.set_security_mode(true, static_key, static_key)
				var lang_id := _get_language_id()
				_auth_channel.queue_packet(PacketCodec.encode_login3(_username, _password, _client_key, lang_id))
				_password = "" # Scrub password from memory after sending
		PacketCodec.HEADER_GC_PING:
			_auth_channel.queue_packet(PacketCodec.encode_pong())

		PacketCodec.HEADER_GC_AUTH_SUCCESS:
			var result: int = int(d["result"])
			if result == 0:
				_auth_channel.close()
				_set_phase(PHASE_OFFLINE)
				login_failed.emit("BESAMEKEY")
			else:
				_login_key = int(d["login_key"])
				_auth_channel.close()
				_connect_game_socket(_server_ip, _game_port)

		PacketCodec.HEADER_GC_LOGIN_FAILURE:
			var reason := str(d.get("status", "WRONGPWD"))
			_auth_channel.close()
			_set_phase(PHASE_OFFLINE)
			login_failed.emit(reason)


# =============================================================================
# GameStream Packet Loop (Game Core)
# =============================================================================

func _connect_game_socket(ip: String, port: int) -> void:
	_game_channel.close()
	_actors.clear()
	_ground_items.clear()
	var err := _game_channel.connect_to(ip, port)
	if err != OK:
		online_connected = false
		is_warping = false
		_set_phase(PHASE_OFFLINE)
		login_failed.emit("GAME_CONNECT_FAILED")

func _pump_game_packets() -> void:
	var guard := 0
	while _game_channel.is_open and guard < 128:
		guard += 1
		var pkt := _game_channel.try_pop_gc_packet()
		if not bool(pkt.get("ok", false)):
			if pkt.has("unknown"):
				var u: int = int(pkt["unknown"])
				debug_unknown_headers.append(u)
				push_warning("[GameTCP] Unknown GC header: %d (0x%02X)" % [u, u])
			break
		var header: int = int(pkt["header"])
		debug_packets_seen[header] = int(debug_packets_seen.get(header, 0)) + 1
		var decoded := PacketCodec.decode_gc_packet(header, pkt["payload"])
		_handle_game_packet(header, decoded)

func _handle_game_packet(header: int, d: Dictionary) -> void:
	match header:
		PacketCodec.HEADER_GC_HANDSHAKE:
			var t: int = int(d["time"])
			var dl: int = int(d["delta"])
			var tok: int = int(d["handshake"])
			_server_time_offset_ms = (t + dl) - Time.get_ticks_msec()
			if phase == PHASE_GAME or phase == PHASE_LOADING:
				_game_channel.queue_packet(PacketCodec.encode_time_sync(tok, t + dl + dl, 0))
			elif prefer_modern_aead and not _game_channel.pm2v1_enabled and not _game_channel.pm2v1_pending:
				if not _game_channel.start_pm2v1_upgrade(tok):
					_game_channel.queue_packet(PacketCodec.encode_handshake(tok, t + dl + dl, 0))
			else:
				_game_channel.queue_packet(PacketCodec.encode_handshake(tok, t + dl + dl, 0))
		PacketCodec.HEADER_GC_HANDSHAKE_OK, PacketCodec.HEADER_GC_BINDUDP:
			pass

		PacketCodec.HEADER_GC_PING:
			_game_channel.queue_packet(PacketCodec.encode_pong())

		PacketCodec.HEADER_GC_PHASE:
			_handle_wire_phase(int(d["phase"]))

		PacketCodec.HEADER_GC_LOGIN_KEY:
			_login_key = int(d["login_key"])

		PacketCodec.HEADER_GC_EMPIRE:
			PlayerState.empire = int(d["empire"])

		PacketCodec.HEADER_GC_LOGIN_SUCCESS3, PacketCodec.HEADER_GC_LOGIN_SUCCESS4:
			account_characters.clear()
			for ch in d.get("characters", []):
				if ch is Dictionary:
					account_characters.append(ch)
			character_list_updated.emit(account_characters)

		PacketCodec.HEADER_GC_LOGIN_FAILURE:
			var reason := str(d.get("status", "LOGIN_FAIL"))
			_game_channel.close()
			online_connected = false
			is_warping = false
			_set_phase(PHASE_OFFLINE)
			login_failed.emit(reason)
		PacketCodec.HEADER_GC_PLAYER_CREATE_SUCCESS:
			var slot: int = int(d["slot"])
			var info: Dictionary = d["info"]
			while account_characters.size() <= slot:
				account_characters.append({})
			account_characters[slot] = info
			character_created.emit(slot, info)
			character_list_updated.emit(account_characters)

		PacketCodec.HEADER_GC_PLAYER_CREATE_FAILURE:
			var code: int = int(d.get("type", 0))
			character_create_failed.emit("CREATE_FAILED_%d" % code)

		PacketCodec.HEADER_GC_PLAYER_DELETE_SUCCESS:
			var slot: int = int(d["slot"])
			if slot >= 0 and slot < account_characters.size():
				account_characters[slot] = {}
			character_list_updated.emit(account_characters)

		PacketCodec.HEADER_GC_MAIN_CHARACTER, PacketCodec.HEADER_GC_MAIN_CHARACTER2_EMPIRE, \
		PacketCodec.HEADER_GC_MAIN_CHARACTER3_BGM, PacketCodec.HEADER_GC_MAIN_CHARACTER4_BGM_VOL:
			_handle_main_character(d)

		PacketCodec.HEADER_GC_CHARACTER_ADD:
			_handle_char_add(d)

		PacketCodec.HEADER_GC_CHARACTER_ADD2:
			_handle_char_add2(d)

		PacketCodec.HEADER_GC_CHAR_ADDITIONAL_INFO:
			_handle_char_additional_info(d)

		PacketCodec.HEADER_GC_CHARACTER_DEL:
			var vid: int = int(d["vid"])
			_actors.erase(vid)
			actor_removed.emit(vid)

		PacketCodec.HEADER_GC_CHARACTER_UPDATE, PacketCodec.HEADER_GC_CHARACTER_UPDATE2:
			var vid: int = int(d["vid"])
			if _actors.has(vid):
				var existing: Dictionary = _actors[vid]
				for k in d.keys():
					if k != "header":
						existing[k] = d[k]
			actor_updated.emit(vid, d)

		PacketCodec.HEADER_GC_CHARACTER_MOVE:
			var vid: int = int(d["vid"])
			var pos := _global_to_local_vec3(int(d["gx"]), int(d["gy"]))
			if _actors.has(vid):
				_actors[vid]["pos"] = pos
				_actors[vid]["rot_deg"] = float(d["rot_deg"])
			actor_moved.emit(vid, int(d["func"]), int(d["arg"]), float(d["rot_deg"]), pos, int(d["duration"]))

		PacketCodec.HEADER_GC_DEAD:
			actor_died.emit(int(d["vid"]))

		PacketCodec.HEADER_GC_DAMAGE_INFO:
			var vvid: int = int(d["vid"])
			damage_received.emit(vvid, int(d["damage"]), int(d["flag"]), vvid == PlayerState.target_vid)

		PacketCodec.HEADER_GC_PLAYER_POINTS:
			var pts: Array = d.get("points", [])
			for i in range(pts.size()):
				PlayerState.set_point(i, int(pts[i]), false)
			PlayerState.stats_changed.emit()

		PacketCodec.HEADER_GC_PLAYER_POINT_CHANGE:
			var vid: int = int(d["vid"])
			if vid == PlayerState.main_vid or vid == 0:
				PlayerState.set_point(int(d["type"]), int(d["value"]), true)

		PacketCodec.HEADER_GC_CHARACTER_GOLD:
			PlayerState.set_gold(int(d["gold"]))

		PacketCodec.HEADER_GC_CHARACTER_GOLD_CHANGE:
			var vid: int = int(d["vid"])
			if vid == PlayerState.main_vid or vid == 0:
				PlayerState.set_gold(int(d["value"]))

		PacketCodec.HEADER_GC_CHAT:
			var chat_type: int = int(d["type"])
			var chat_text: String = str(d["text"])
			if chat_type == 5: # CHAT_TYPE_COMMAND (invisible server->client UI command)
				server_command_received.emit(chat_text)
			else:
				var sender_vid: int = int(d.get("vid", 0))
				var sender_name := str(_actors.get(sender_vid, {}).get("name", ""))
				PlayerState.push_chat(chat_type, chat_text, sender_name)
		PacketCodec.HEADER_GC_WHISPER:
			PlayerState.whisper_received.emit(str(d["sender"]), str(d["text"]), "")

		PacketCodec.HEADER_GC_ITEM_SET, PacketCodec.HEADER_GC_ITEM_SET2:
			_handle_item_set(d)

		PacketCodec.HEADER_GC_ITEM_UPDATE:
			_handle_item_update(d)

		PacketCodec.HEADER_GC_ITEM_DEL:
			var cell: int = int(d["pos"])
			if cell >= 0 and cell < PlayerState.INV_TOTAL_SLOTS:
				PlayerState.set_inventory_item(cell, {})
			elif cell >= PlayerState.INV_TOTAL_SLOTS:
				PlayerState.set_equipment_item(cell - PlayerState.INV_TOTAL_SLOTS, {})

		PacketCodec.HEADER_GC_ITEM_GROUND_ADD:
			var vid: int = int(d["vid"])
			var pos := _global_to_local_vec3(int(d["gx"]), int(d["gy"]))
			var item_info := {"vid": vid, "vnum": int(d["vnum"]), "count": 1, "pos": pos, "owner_name": ""}
			_ground_items[vid] = item_info
			ground_item_added.emit(vid, int(d["vnum"]), 1, pos, "")

		PacketCodec.HEADER_GC_ITEM_OWNERSHIP:
			var vid: int = int(d["vid"])
			if _ground_items.has(vid):
				_ground_items[vid]["owner_name"] = str(d["owner_name"])

		PacketCodec.HEADER_GC_ITEM_GROUND_DEL:
			var vid: int = int(d["vid"])
			_ground_items.erase(vid)
			ground_item_removed.emit(vid)

		PacketCodec.HEADER_GC_TARGET:
			var tvid: int = int(d["vid"])
			var thp_pct: int = int(d["hp_pct"])
			var thp: int = int(d["hp"])
			var tmax_hp: int = int(d["max_hp"])
			if tvid == 0 or (thp == 0 and tmax_hp == 0 and thp_pct == 0 and not _actors.has(tvid)):
				PlayerState.clear_target()
			elif _actors.has(tvid):
				var a: Dictionary = _actors[tvid]
				var eff_max_hp: int = tmax_hp
				if eff_max_hp <= 0:
					eff_max_hp = maxi(1, int(a.get("max_hp", 1)))
				var eff_hp: int = thp
				if tmax_hp <= 0 and thp_pct > 0:
					eff_hp = int(round(float(eff_max_hp) * float(thp_pct) / 100.0))
				a["hp"] = eff_hp
				if tmax_hp > 0:
					a["max_hp"] = tmax_hp
				var elem: int = int(d.get("element", 0))
				if elem == 0 and tvid == PlayerState.target_vid:
					elem = PlayerState.target_element
				var race: int = int(a.get("race", 0))
				var tname: String = str(a.get("name", MobDB.get_mob_name(race)))
				var lvl: int = int(a.get("level", MobDB.get_mob_level(race)))
				var is_pc: bool = bool(a.get("is_pc", false))
				PlayerState.set_target(
					tvid,
					tname,
					lvl,
					eff_hp,
					maxi(1, eff_max_hp),
					race,
					elem,
					is_pc
				)

		PacketCodec.HEADER_GC_SKILL_LEVEL:
			var lvls: Array = d.get("levels", [])
			for vnum in range(lvls.size()):
				var lvl: int = int(lvls[vnum])
				if lvl > 0 or PlayerState.skill_levels.has(vnum):
					var prev_cd: float = float(PlayerState.skill_levels.get(vnum, {}).get("cooldown_end", 0.0))
					var grade: int = 3 if lvl >= 40 else (2 if lvl >= 30 else (1 if lvl >= 20 else 0))
					PlayerState.skill_levels[vnum] = {
						"level": lvl,
						"grade": grade,
						"cooldown_end": prev_cd,
					}
			PlayerState.skills_changed.emit()

		PacketCodec.HEADER_GC_SKILL_LEVEL_NEW:
			var skills_arr: Array = d.get("skills", [])
			for vnum in range(skills_arr.size()):
				var entry: Variant = skills_arr[vnum]
				if not (entry is Dictionary):
					continue
				var sd: Dictionary = entry as Dictionary
				var lvl: int = int(sd.get("level", 0))
				var master_type: int = int(sd.get("master_type", 0))
				if lvl > 0 or PlayerState.skill_levels.has(vnum):
					var prev_cd: float = float(PlayerState.skill_levels.get(vnum, {}).get("cooldown_end", 0.0))
					PlayerState.skill_levels[vnum] = {
						"level": lvl,
						"grade": master_type,
						"cooldown_end": prev_cd,
					}
			PlayerState.skills_changed.emit()
		PacketCodec.HEADER_GC_TARGET_INFO:
			if int(d["vid"]) == PlayerState.target_vid and int(d["vnum"]) > 0:
				PlayerState.target_drops.append({"vnum": int(d["vnum"]), "count": int(d["count"]), "rarity": int(d.get("rarity", 0))})
				PlayerState.target_changed.emit(PlayerState.target_vid)

		PacketCodec.HEADER_GC_AFFECT_ADD:
			var dur: int = int(d["duration"])
			PlayerState.add_affect({
				"type": int(d["type"]),
				"apply_on": int(d["apply_on"]),
				"value": int(d["value"]),
				"flag": int(d["flag"]),
				"expire_time": (Time.get_ticks_msec() * 0.001 + float(dur)) if dur > 0 else 0.0,
				"icon_key": "aff_%d" % int(d["type"]),
				"title": "Effect #%d" % int(d["type"]),
				"desc": "+%d" % int(d["value"]),
			})

		PacketCodec.HEADER_GC_AFFECT_REMOVE:
			PlayerState.remove_affect(int(d["type"]))

		PacketCodec.HEADER_GC_SHOP:
			var sub: int = int(d["subheader"])
			if sub == PacketCodec.ShopSubHeaderGC.START or sub == PacketCodec.ShopSubHeaderGC.START_EX:
				_active_shop_name = str(d.get("shop_name", "Merchant Shop"))
				PlayerState.active_shop = {"name": _active_shop_name, "items": d.get("items", [])}
				PlayerState.shop_opened.emit(_active_shop_name, d.get("items", []))
			elif sub == PacketCodec.ShopSubHeaderGC.END:
				PlayerState.active_shop = {}
				PlayerState.shop_closed.emit()

		PacketCodec.HEADER_GC_REFINE_INFORMATION, PacketCodec.HEADER_GC_REFINE_INFORMATION_NEW:
			var tbl: Dictionary = d.get("table", {})
			refine_dialog_opened.emit(
				int(d["pos"]),
				int(tbl.get("src_vnum", 0)),
				int(tbl.get("result_vnum", 0)),
				int(tbl.get("cost", 0)),
				int(tbl.get("prob", 0))
			)

		PacketCodec.HEADER_GC_SPECIAL_EFFECT:
			var vid: int = int(d["vid"])
			var pos: Vector3 = _actors.get(vid, {}).get("pos", PlayerState.world_pos)
			effect_triggered.emit(vid, "se_%d" % int(d["type"]), pos)

		PacketCodec.HEADER_GC_QUICKSLOT_ADD:
			var qpos: int = int(d["pos"])
			if qpos >= 0 and qpos < PlayerState.QUICKSLOT_COUNT:
				PlayerState.set_quickslot(qpos, int(d["type"]), int(d["slot_pos"]))

		PacketCodec.HEADER_GC_QUICKSLOT_DEL:
			var qpos: int = int(d["pos"])
			if qpos >= 0 and qpos < PlayerState.QUICKSLOT_COUNT:
				PlayerState.set_quickslot(qpos, PlayerState.QuickSlotType.NONE, 0)

		PacketCodec.HEADER_GC_WARP:
			var raw_addr: int = int(d["addr"])
			var target_ip := PacketCodec.ip_u32_to_string(raw_addr)
			if raw_addr == 0 or target_ip == "0.0.0.0":
				target_ip = _server_ip
			var target_port: int = int(d["port"])
			if target_port <= 0:
				target_port = _game_port
			is_warping = true
			_direct_enter_slot = selected_slot
			_server_ip = target_ip
			_game_port = target_port
			_actors.clear()
			_ground_items.clear()
			if PlayerState:
				PlayerState.clear_target()
				PlayerState.set_map_npc_positions([])
			warp_started.emit()
			_connect_game_socket(target_ip, target_port)
		PacketCodec.HEADER_GC_NPC_POSITION:
			var raw_entries: Array = d.get("entries", [])
			var converted: Array[Dictionary] = []
			for e in raw_entries:
				if e is Dictionary:
					var npos := Vector3(float(int(e["x"])) * 0.01, 0.0, float(int(e["y"])) * 0.01)
					converted.append({
						"type": int(e["type"]),
						"name": str(e["name"]),
						"pos": npos,
					})
			if PlayerState:
				PlayerState.set_map_npc_positions(converted)
			npc_positions_received.emit(converted)

		PacketCodec.HEADER_GC_SCRIPT:
			quest_script_received.emit(int(d.get("skin", 1)), str(d.get("script", "")))


func _handle_wire_phase(wp: int) -> void:
	match wp:
		PacketCodec.WirePhase.CLOSE:
			disconnect_all()
		PacketCodec.WirePhase.HANDSHAKE:
			_set_phase(PHASE_HANDSHAKE)
		PacketCodec.WirePhase.LOGIN:
			_set_phase(PHASE_LOGIN)
			if _game_channel.pm2v1_enabled:
				_server_time_offset_ms = _game_channel.pm2v1_server_time_ms - Time.get_ticks_msec()
				if _login_key != 0:
					_game_channel.queue_packet(PacketCodec.encode_login2(_username, _login_key, _client_key))
				else:
					_game_channel.queue_packet(PacketCodec.encode_login(_username, _password))
			else:
				# Legacy XTEA fallback: static XTEA key for LOGIN2, flush immediately, then switch to asymmetric Myevan key
				var static_key := PacketCodec.string_to_xtea_key(PacketCodec.STATIC_XTEA_KEY_STR)
				_game_channel.set_security_mode(true, static_key, static_key)
				if _login_key != 0:
					_game_channel.queue_packet(PacketCodec.encode_login2(_username, _login_key, _client_key))
				else:
					_game_channel.queue_packet(PacketCodec.encode_login(_username, _password))
				_game_channel.flush_send()
				var decrypt_key := VFS.build_myevan_decrypt_key(_client_key)
				_game_channel.set_security_mode(true, _client_key, decrypt_key)
		PacketCodec.WirePhase.SELECT:
			online_connected = true
			_set_phase(PHASE_SELECT)
			if _direct_enter_slot >= 0:
				var slot_to_enter := _direct_enter_slot
				_direct_enter_slot = -1
				send_select_character(slot_to_enter)
		PacketCodec.WirePhase.LOADING:
			_set_phase(PHASE_LOADING)
		PacketCodec.WirePhase.GAME:
			online_connected = true
			is_warping = false
			_set_phase(PHASE_GAME)

func _handle_main_character(d: Dictionary) -> void:
	var vid: int = int(d["vid"])
	var race: int = int(d["race"])
	var cname: String = str(d["name"])
	var emp: int = int(d.get("empire", PlayerState.empire))
	var sg: int = int(d.get("skill_group", 1))
	var gx: int = int(d["gx"])
	var gy: int = int(d["gy"])

	var map_info := _resolve_map_for_global(gx, gy)
	_current_map_name = str(map_info["name"])
	_map_base_x = int(map_info["base_x"])
	_map_base_y = int(map_info["base_y"])

	var spawn_pos := _global_to_local_vec3(gx, gy)
	PlayerState.main_vid = vid
	PlayerState.player_name = cname
	PlayerState.race = race
	PlayerState.job = PlayerState.race_to_job(race)
	if emp > 0:
		PlayerState.empire = emp
	PlayerState.skill_group = sg
	PlayerState.map_name = _current_map_name
	PlayerState.world_pos = spawn_pos

	var bgm: String = str(d.get("bgm", ""))
	if not bgm.is_empty() and SoundMgr:
		SoundMgr.fade_in_music(bgm, float(d.get("bgm_vol", 1.0)))

	_actors.clear()
	_ground_items.clear()
	if PlayerState:
		PlayerState.clear_target()
	loading_started.emit(_current_map_name, spawn_pos)
	# Re-query terrain height now that loading_started loaded MapOutdoor
	spawn_pos = _global_to_local_vec3(gx, gy)
	PlayerState.world_pos = spawn_pos
	var main_actor: Dictionary = {
		"vid": vid,
		"race": race,
		"name": cname,
		"type": MobDB.MobType.PC,
		"level": PlayerState.get_point(PlayerState.Point.LEVEL, 1),
		"empire": PlayerState.empire,
		"is_pc": true,
		"is_gm": PlayerState.is_gm,
		"is_main": true,
		"pos": spawn_pos,
		"rot_deg": 0.0,
		"hp": PlayerState.get_point(PlayerState.Point.HP, 1000),
		"max_hp": PlayerState.get_point(PlayerState.Point.MAX_HP, 1000),
		"armor_vnum": 0,
		"weapon_vnum": 0,
		"hair_idx": 0,
		"sash_vnum": 0,
		"aura_vnum": 0,
		"mount_vnum": 0,
		"move_speed": 115,
		"attack_speed": 110,
		"ai_flag": 0,
	}
	_actors[vid] = main_actor
	actor_added.emit(main_actor)
	send_enter_game()


func _handle_char_add(d: Dictionary) -> void:
	var vid: int = int(d["vid"])
	var race: int = int(d["race"])
	var btype: int = int(d["type"])
	var pos := _global_to_local_vec3(int(d["gx"]), int(d["gy"]))
	var is_pc := btype == MobDB.MobType.PC
	if _actors.has(vid):
		var patch: Dictionary = {
			"pos": pos,
			"rot_deg": float(d["angle"]),
			"move_speed": int(d["move_speed"]),
			"attack_speed": int(d["attack_speed"]),
		}
		for k in patch.keys():
			_actors[vid][k] = patch[k]
		if PlayerState != null and vid == PlayerState.main_vid:
			PlayerState.world_pos = pos
		actor_updated.emit(vid, patch)
		return
	var mproto := MobDB.get_mob(race) if not is_pc else {}
	var info: Dictionary = {
		"vid": vid,
		"race": race,
		"name": "" if is_pc else MobDB.get_mob_name(race),
		"type": btype,
		"level": 1 if is_pc else int(mproto.get("level", 1)),
		"empire": int(mproto.get("empire", 0)),
		"is_pc": is_pc,
		"is_gm": false,
		"is_main": vid == PlayerState.main_vid,
		"pos": pos,
		"rot_deg": float(d["angle"]),
		"hp": int(mproto.get("max_hp", 1000)),
		"max_hp": maxi(1, int(mproto.get("max_hp", 1000))),
		"armor_vnum": 0,
		"weapon_vnum": 0,
		"hair_idx": 0,
		"sash_vnum": 0,
		"aura_vnum": 0,
		"mount_vnum": 0,
		"move_speed": int(d["move_speed"]),
		"attack_speed": int(d["attack_speed"]),
		"ai_flag": int(mproto.get("ai_flag", 0)),
	}
	_actors[vid] = info
	actor_added.emit(info)


func _handle_char_add2(d: Dictionary) -> void:
	var vid: int = int(d["vid"])
	var race: int = int(d["race"])
	var btype: int = int(d["type"])
	var pos := _global_to_local_vec3(int(d["gx"]), int(d["gy"]))
	var is_pc := btype == MobDB.MobType.PC
	var mproto := MobDB.get_mob(race) if not is_pc else {}
	var info: Dictionary = {
		"vid": vid,
		"race": race,
		"name": str(d["name"]),
		"type": btype,
		"level": 1 if is_pc else int(mproto.get("level", 1)),
		"empire": int(d["empire"]),
		"is_pc": is_pc,
		"is_gm": false,
		"is_main": vid == PlayerState.main_vid,
		"pos": pos,
		"rot_deg": float(d["angle"]),
		"hp": int(mproto.get("max_hp", 1000)),
		"max_hp": maxi(1, int(mproto.get("max_hp", 1000))),
		"armor_vnum": int(d["armor_vnum"]),
		"weapon_vnum": int(d["weapon_vnum"]),
		"hair_idx": int(d["hair_idx"]),
		"sash_vnum": int(d["sash_vnum"]),
		"aura_vnum": int(d["aura_vnum"]),
		"mount_vnum": int(d["mount_vnum"]),
		"move_speed": int(d["move_speed"]),
		"attack_speed": int(d["attack_speed"]),
		"ai_flag": int(mproto.get("ai_flag", 0)),
	}
	_actors[vid] = info
	if PlayerState != null and vid == PlayerState.main_vid:
		PlayerState.world_pos = pos
	actor_added.emit(info)

func _handle_char_additional_info(d: Dictionary) -> void:
	var vid: int = int(d["vid"])
	var patch: Dictionary = {
		"name": str(d["name"]),
		"armor_vnum": int(d["armor_vnum"]),
		"weapon_vnum": int(d["weapon_vnum"]),
		"hair_idx": int(d["hair_idx"]),
		"sash_vnum": int(d["sash_vnum"]),
		"aura_vnum": int(d["aura_vnum"]),
		"empire": int(d["empire"]),
		"level": int(d["level"]),
		"mount_vnum": int(d["mount_vnum"]),
	}
	if _actors.has(vid):
		for k in patch.keys():
			_actors[vid][k] = patch[k]
	actor_updated.emit(vid, patch)


func _handle_item_set(d: Dictionary) -> void:
	var pos: Dictionary = d["pos"]
	var win: int = int(pos["window_type"])
	var cell: int = int(pos["cell"])
	var item_data: Dictionary = {
		"vnum": int(d["vnum"]),
		"count": int(d["count"]),
		"sockets": d["sockets"],
		"attrs": d["attrs"],
		"refine_elem": int(d["refine_elem"]),
		"transmutation": int(d["transmutation"]),
	}
	if win == PacketCodec.ItemWindow.EQUIPMENT or (win == PacketCodec.ItemWindow.INVENTORY and cell >= PlayerState.INV_TOTAL_SLOTS):
		var wear := (cell - PlayerState.INV_TOTAL_SLOTS) if cell >= PlayerState.INV_TOTAL_SLOTS else cell
		PlayerState.set_equipment_item(wear, item_data)
	elif win == PacketCodec.ItemWindow.INVENTORY:
		PlayerState.set_inventory_item(cell, item_data)


func _handle_item_update(d: Dictionary) -> void:
	var pos: Dictionary = d["pos"]
	var win: int = int(pos["window_type"])
	var cell: int = int(pos["cell"])
	var is_equip := win == PacketCodec.ItemWindow.EQUIPMENT or (win == PacketCodec.ItemWindow.INVENTORY and cell >= PlayerState.INV_TOTAL_SLOTS)
	var wear := (cell - PlayerState.INV_TOTAL_SLOTS) if cell >= PlayerState.INV_TOTAL_SLOTS else cell
	var cur: Dictionary = PlayerState.equipment.get(wear, {}) if is_equip else PlayerState.inventory.get(cell, {})
	if cur.is_empty():
		return
	var updated := cur.duplicate(true)
	updated["count"] = int(d["count"])
	updated["sockets"] = d["sockets"]
	updated["attrs"] = d["attrs"]
	updated["refine_elem"] = int(d["refine_elem"])
	updated["transmutation"] = int(d["transmutation"])
	if is_equip:
		PlayerState.set_equipment_item(wear, updated)
	else:
		PlayerState.set_inventory_item(cell, updated)


# =============================================================================
# Outbound CG Packet Senders
# =============================================================================

func send_select_character(slot: int) -> void:
	selected_slot = slot
	_game_channel.queue_packet(PacketCodec.encode_player_select(slot))


func send_create_character(slot: int, char_name: String, race_id: int, shape: int, empire_id: int) -> void:
	if PlayerState.empire == 0 and empire_id > 0:
		_game_channel.queue_packet(PacketCodec.encode_empire(empire_id))
	_game_channel.queue_packet(PacketCodec.encode_player_create(slot, char_name, race_id, shape))


func send_delete_character(slot: int, private_code: String) -> void:
	_game_channel.queue_packet(PacketCodec.encode_player_destroy(slot, private_code))


func send_enter_game() -> void:
	_game_channel.queue_packet(PacketCodec.encode_client_version2("metin2client.bin", "1215955205"))
	_game_channel.queue_packet(PacketCodec.encode_enter_game())

func send_move(func_type: int, arg: int, rot_deg: float, pos: Vector3) -> void:
	var gx := _map_base_x + int(round(pos.x * 100.0))
	var gy := _map_base_y + int(round(pos.z * 100.0))
	var srv_time := Time.get_ticks_msec() + _server_time_offset_ms
	_game_channel.queue_packet(PacketCodec.encode_move(func_type, arg, rot_deg, gx, gy, srv_time))


func send_attack(attack_type: int, victim_vid: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_attack(attack_type, victim_vid))


func send_use_skill(skill_vnum: int, target_vid: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_use_skill(skill_vnum, target_vid))


func send_fly_targeting(target_vid: int, world_pos: Vector3) -> void:
	var gx: int = _map_base_x + int(round(world_pos.x * 100.0))
	var gy: int = _map_base_y + int(round(world_pos.z * 100.0))
	_game_channel.queue_packet(PacketCodec.encode_fly_targeting(target_vid, gx, gy))


func send_shoot(shoot_type: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_shoot(shoot_type))


func send_chat(msg: String, chat_type: int = 0) -> void:
	_game_channel.queue_packet(PacketCodec.encode_chat(msg, chat_type))


func send_whisper(target_name: String, msg: String) -> void:
	_game_channel.queue_packet(PacketCodec.encode_whisper(target_name, msg))


func send_item_use(inv_cell: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_item_use(PacketCodec.ItemWindow.INVENTORY, inv_cell))


func send_item_unequip(wear_slot: int) -> void:
	var dst := PlayerState.find_empty_inventory_slot(1)
	if dst < 0:
		return
	_game_channel.queue_packet(PacketCodec.encode_item_move(
		PacketCodec.ItemWindow.EQUIPMENT, wear_slot, PacketCodec.ItemWindow.INVENTORY, dst, 1
	))


func send_item_move(src_cell: int, dst_cell: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_item_move(
		PacketCodec.ItemWindow.INVENTORY, src_cell, PacketCodec.ItemWindow.INVENTORY, dst_cell, 0
	))


func send_item_drop(inv_cell: int) -> void:
	var count: int = int(PlayerState.inventory.get(inv_cell, {}).get("count", 1))
	_game_channel.queue_packet(PacketCodec.encode_item_drop2(PacketCodec.ItemWindow.INVENTORY, inv_cell, 0, count))


func send_pickup(ground_vid: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_item_pickup(ground_vid))


func send_target(vid: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_target(vid))


func send_npc_click(vid: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_on_click(vid))


func send_shop_buy(shop_slot: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_shop_buy(shop_slot, 1))


func send_shop_sell(inv_cell: int) -> void:
	var count: int = int(PlayerState.inventory.get(inv_cell, {}).get("count", 1))
	_game_channel.queue_packet(PacketCodec.encode_shop_sell2(inv_cell, count))


func send_refine_item(inv_cell: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_refine(inv_cell, 0))


func send_script_answer(answer: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_script_answer(answer))


func send_quest_input_string(msg: String) -> void:
	_game_channel.queue_packet(PacketCodec.encode_quest_input_string(msg))


func send_script_button(idx: int) -> void:
	_game_channel.queue_packet(PacketCodec.encode_script_button(idx))


# =============================================================================
# Atlas & Coordinate Helpers
# =============================================================================

func _set_phase(new_phase: int) -> void:
	if phase == new_phase:
		return
	phase = new_phase
	phase_changed.emit(phase)


func _get_language_id() -> int:
	var lang := Locale.current_lang if Locale else "ro"
	var idx := Locale.SUPPORTED_LANGUAGES.find(lang) if Locale else 0
	return clampi(idx + 1, 1, 11)

const MAP_SPAWN_OFFSETS_M: Dictionary = {
	"metin2_map_a1": Vector2i(597, 682),
	"metin2_map_b1": Vector2i(557, 157),
	"metin2_map_c1": Vector2i(480, 736),
	"metin2_map_a3": Vector2i(355, 420),
	"metin2_map_b3": Vector2i(290, 410),
	"metin2_map_c3": Vector2i(400, 380),
	"map_a2": Vector2i(332, 742),
	"map_n_threeway": Vector2i(332, 742),
	"metin2_map_n_desert_01": Vector2i(296, 547),
	"map_n_snowm_01": Vector2i(434, 215),
	"metin2_map_n_flame_01": Vector2i(604, 685),
	"metin2_map_deviltower1": Vector2i(216, 727),
	"metin2_map_devilscatacomb": Vector2i(74, 1104),
	"metin2_map_spiderdungeon": Vector2i(60, 140),
	"metin2_map_spiderdungeon_02": Vector2i(704, 464),
	"metin2_map_spiderdungeon_03": Vector2i(97, 140),
	"metin2_map_skipia_dungeon_01": Vector2i(181, 1221),
	"metin2_map_skipia_dungeon_02": Vector2i(241, 1274),
	"metin2_map_trent": Vector2i(289, 57),
	"metin2_map_trent02": Vector2i(1119, 70),
	"metin2_map_milgyo": Vector2i(553, 144),
	"metin2_map_wl_01": Vector2i(105, 115),
	"metin2_map_nusluck01": Vector2i(82, 46),
	"metin2_map_bayblacksand": Vector2i(682, 1234),
	"metin2_map_capedragonhead": Vector2i(682, 1234),
	"metin2_map_dawnmistwood": Vector2i(682, 1234),
	"metin2_map_mt_thunder": Vector2i(107, 1029),
	"metin2_map_oxevent": Vector2i(264, 245),
	"metin2_map_wedding_01": Vector2i(82, 100),
}


func _ensure_atlas_loaded() -> void:
	if _atlas_loaded:
		return
	_atlas_loaded = true
	_atlas_entries.clear()
	var seen: Dictionary = {}
	var atlas_candidates: Array[String] = [
		"atlasinfo.txt",
		"locale/common/atlasinfo.txt",
		"locale/ro/atlasinfo.txt",
		"locale/en/atlasinfo.txt",
	]
	if VFS:
		for ap in atlas_candidates:
			var txt: String = VFS.read_text(ap)
			if txt.is_empty():
				continue
			for raw_line in txt.split("\n"):
				var line := raw_line.strip_edges()
				if line.is_empty() or line.begins_with("#") or line.begins_with("//"):
					continue
				var parts: PackedStringArray = line.replace("\t", " ").split(" ", false)
				if parts.size() >= 5:
					var mname := parts[0].strip_edges()
					var key := mname.to_lower()
					if seen.has(key):
						continue
					seen[key] = true
					var bx := int(parts[1])
					var by := int(parts[2])
					var wc := maxi(1, int(parts[3]))
					var hc := maxi(1, int(parts[4]))
					_atlas_entries.append({
						"name": mname,
						"base_x": bx,
						"base_y": by,
						"width": wc * 25600,
						"height": hc * 25600,
					})
	if _atlas_entries.is_empty():
		_atlas_entries = [
			{"name": "metin2_map_c1", "base_x": 921600, "base_y": 204800, "width": 102400, "height": 128000},
			{"name": "metin2_map_a1", "base_x": 409600, "base_y": 896000, "width": 102400, "height": 128000},
			{"name": "metin2_map_b1", "base_x": 0, "base_y": 102400, "width": 102400, "height": 128000},
			{"name": "metin2_map_n_desert_01", "base_x": 204800, "base_y": 486400, "width": 153600, "height": 153600},
			{"name": "map_n_snowm_01", "base_x": 358400, "base_y": 153600, "width": 153600, "height": 153600},
			{"name": "metin2_map_n_flame_01", "base_x": 588800, "base_y": 614400, "width": 153600, "height": 153600},
		]


func resolve_map_warp_coords(map_name: String) -> Dictionary:
	_ensure_atlas_loaded()
	var query := map_name.strip_edges().to_lower()
	if query.is_empty():
		return {"ok": false, "gx_m": 0, "gy_m": 0, "map_name": map_name}
	var matched: Dictionary = {}
	for entry in _atlas_entries:
		var ename := str(entry["name"]).to_lower()
		if ename == query or ename.get_file() == query:
			matched = entry
			break
	if matched.is_empty():
		return {"ok": false, "gx_m": 0, "gy_m": 0, "map_name": map_name}
	var resolved_name: String = str(matched["name"])
	var key := resolved_name.get_file().to_lower()
	var base_x_m: int = int(matched["base_x"]) / 100
	var base_y_m: int = int(matched["base_y"]) / 100
	var width_m: int = maxi(1, int(matched["width"]) / 100)
	var height_m: int = maxi(1, int(matched["height"]) / 100)
	var offset_m := Vector2i(width_m / 2, height_m / 2)
	if MAP_SPAWN_OFFSETS_M.has(key):
		offset_m = MAP_SPAWN_OFFSETS_M[key]
	elif MAP_SPAWN_OFFSETS_M.has(query):
		offset_m = MAP_SPAWN_OFFSETS_M[query]
	offset_m.x = clampi(offset_m.x, 1, maxi(1, width_m - 1))
	offset_m.y = clampi(offset_m.y, 1, maxi(1, height_m - 1))
	return {
		"ok": true,
		"gx_m": base_x_m + offset_m.x,
		"gy_m": base_y_m + offset_m.y,
		"map_name": resolved_name,
	}

func _resolve_map_for_global(gx: int, gy: int) -> Dictionary:
	_ensure_atlas_loaded()
	for entry in _atlas_entries:
		var bx: int = int(entry["base_x"])
		var by: int = int(entry["base_y"])
		var w: int = int(entry["width"])
		var h: int = int(entry["height"])
		if gx >= bx and gx < bx + w and gy >= by and gy < by + h:
			return entry
	return {"name": "metin2_map_c1", "base_x": 921600, "base_y": 204800, "width": 102400, "height": 128000}


func _global_to_local_vec3(gx: int, gy: int) -> Vector3:
	var lx := float(gx - _map_base_x) * 0.01
	var lz := float(gy - _map_base_y) * 0.01
	if lx < 0.0 or lz < 0.0:
		lx = float(gx) * 0.01
		lz = float(gy) * 0.01
	var ly := 0.0
	if _world_height_provider.is_valid():
		ly = float(_world_height_provider.call(lx, lz))
	return Vector3(lx, ly, lz)
