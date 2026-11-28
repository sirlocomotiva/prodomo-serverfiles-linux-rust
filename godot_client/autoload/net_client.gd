extends Node
## Autoload NetClient: Unified online TCP networking facade for Metin2 Prodomo 5.3.
## Delegates strictly to Metin2NetworkStream (AccountConnector + GameStream + PM2V1/XTEA + ServerStateChecker).

enum Phase { OFFLINE, HANDSHAKE, LOGIN, SELECT, CREATE, LOADING, GAME }
enum Mode { ONLINE_TCP }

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
signal npc_positions_received(entries: Array)
signal quest_script_received(skin: int, script: String)

var mode: int = Mode.ONLINE_TCP
var phase: int = Phase.OFFLINE
var server_name: String = "prodomo_rust"
var channel_name: String = "CH1"
var account_characters: Array[Dictionary] = []
var selected_slot: int = 0
var online_connected: bool = false

var _stream: Metin2NetworkStream = null
var _world_height_provider: Callable = Callable()


func _ready() -> void:
	_stream = Metin2NetworkStream.new()
	_connect_stream_signals()


func _process(delta: float) -> void:
	if _stream != null:
		_stream.poll(delta)
func _connect_stream_signals() -> void:
	_stream.channel_status_updated.connect(func(statuses: Dictionary) -> void:
		channel_status_updated.emit(statuses)
	)
	_stream.phase_changed.connect(func(p: int) -> void:
		phase = p
		online_connected = _stream.online_connected
		phase_changed.emit(p)
	)
	_stream.login_failed.connect(func(reason: String) -> void:
		online_connected = false
		login_failed.emit(reason)
	)
	_stream.character_list_updated.connect(func(chars: Array) -> void:
		_sync_characters(chars)
		character_list_updated.emit(account_characters)
	)
	_stream.character_created.connect(func(slot: int, info: Dictionary) -> void:
		selected_slot = slot
		character_created.emit(slot, info)
	)
	_stream.character_create_failed.connect(func(reason: String) -> void:
		character_create_failed.emit(reason)
	)
	_stream.warp_started.connect(func() -> void:
		warp_started.emit()
	)
	_stream.loading_started.connect(func(m: String, sp: Vector3) -> void:
		loading_started.emit(m, sp)
	)
	_stream.actor_added.connect(func(info: Dictionary) -> void:
		actor_added.emit(info)
	)
	_stream.actor_removed.connect(func(vid: int) -> void:
		actor_removed.emit(vid)
	)
	_stream.actor_moved.connect(func(vid: int, ft: int, arg: int, rot: float, dst: Vector3, dur: int) -> void:
		actor_moved.emit(vid, ft, arg, rot, dst, dur)
	)
	_stream.actor_updated.connect(func(vid: int, patch: Dictionary) -> void:
		actor_updated.emit(vid, patch)
	)
	_stream.actor_died.connect(func(vid: int) -> void:
		actor_died.emit(vid)
	)
	_stream.damage_received.connect(func(vvid: int, dmg: int, fl: int, is_main_t: bool) -> void:
		damage_received.emit(vvid, dmg, fl, is_main_t)
	)
	_stream.skill_cast_received.connect(func(cvid: int, sv: int, tvid: int, tpos: Vector3) -> void:
		skill_cast_received.emit(cvid, sv, tvid, tpos)
	)
	_stream.ground_item_added.connect(func(vid: int, vnum: int, cnt: int, pos: Vector3, owner: String) -> void:
		ground_item_added.emit(vid, vnum, cnt, pos, owner)
	)
	_stream.ground_item_removed.connect(func(vid: int) -> void:
		ground_item_removed.emit(vid)
	)
	_stream.effect_triggered.connect(func(vid: int, eff: String, pos: Vector3) -> void:
		effect_triggered.emit(vid, eff, pos)
	)
	_stream.refine_dialog_opened.connect(func(cell: int, iv: int, nv: int, cost: int, ch: int) -> void:
		refine_dialog_opened.emit(cell, iv, nv, cost, ch)
	)
	_stream.npc_positions_received.connect(func(entries: Array) -> void:
		npc_positions_received.emit(entries)
	)
	_stream.quest_script_received.connect(func(skin: int, script: String) -> void:
		quest_script_received.emit(skin, script)
	)

func _sync_characters(chars: Array) -> void:
	account_characters.clear()
	for entry in chars:
		if entry is Dictionary:
			account_characters.append(entry)
		else:
			account_characters.append({})


# =============================================================================
# Public NetClient Contract Methods
# =============================================================================

func connect_login(ip: String, auth_port: int, game_port: int, username: String, password: String,
		srv_name: String = "prodomo_rust", ch_name: String = "CH1") -> void:
	var clean_ip := ip.strip_edges()
	if clean_ip.is_empty() or auth_port <= 0 or auth_port > 65535 or game_port <= 0 or game_port > 65535:
		if _stream != null:
			_stream.disconnect_all()
		online_connected = false
		phase = Phase.OFFLINE
		login_failed.emit("INVALID_SERVER_ADDRESS")
		return
	server_name = srv_name
	channel_name = ch_name
	mode = Mode.ONLINE_TCP
	online_connected = false
	if _stream != null:
		_stream.disconnect_all()
	if PlayerState and PlayerState.has_method(&"reset_for_online_session"):
		PlayerState.reset_for_online_session()
	if _stream != null:
		_stream.connect_login(clean_ip, auth_port, game_port, username, password)


func disconnect_to_login() -> void:
	if _stream != null:
		_stream.disconnect_all()
	online_connected = false
	phase = Phase.OFFLINE


func is_warping() -> bool:
	return _stream != null and _stream.is_warping


func select_character(slot: int) -> void:
	selected_slot = slot
	if _stream != null:
		_stream.selected_slot = slot


func create_character(slot: int, char_name: String, race_id: int, shape: int, empire_id: int) -> void:
	if _stream != null:
		_stream.send_create_character(slot, char_name, race_id, shape, empire_id)


func delete_character(slot: int, private_code: String) -> void:
	if _stream != null:
		_stream.send_delete_character(slot, private_code)


func enter_game() -> void:
	if _stream != null:
		_stream.send_select_character(selected_slot)


func send_move(func_type: int, arg: int, rot_deg: float, pos: Vector3) -> void:
	if _stream != null:
		_stream.send_move(func_type, arg, rot_deg, pos)


func send_attack(attack_type: int, victim_vid: int) -> void:
	if _stream != null:
		_stream.send_attack(attack_type, victim_vid)


func send_use_skill(skill_vnum: int, target_vid: int) -> void:
	if _stream != null:
		_stream.send_use_skill(skill_vnum, target_vid)


func send_fly_targeting(target_vid: int, world_pos: Vector3) -> void:
	if _stream != null:
		_stream.send_fly_targeting(target_vid, world_pos)


func send_shoot(shoot_type: int) -> void:
	if _stream != null:
		_stream.send_shoot(shoot_type)


func send_chat(msg: String, chat_type: int = 0) -> void:
	if _stream != null:
		_stream.send_chat(msg, chat_type)


func send_whisper(target_name: String, msg: String) -> void:
	if _stream != null:
		_stream.send_whisper(target_name, msg)


func send_item_use(inv_cell: int) -> void:
	if _stream != null:
		_stream.send_item_use(inv_cell)


func send_item_unequip(wear_slot: int) -> void:
	if _stream != null:
		_stream.send_item_unequip(wear_slot)


func send_item_move(src_cell: int, dst_cell: int) -> void:
	if _stream != null:
		_stream.send_item_move(src_cell, dst_cell)


func send_item_drop(inv_cell: int) -> void:
	if _stream != null:
		_stream.send_item_drop(inv_cell)


func send_pickup(ground_vid: int) -> void:
	if _stream != null:
		_stream.send_pickup(ground_vid)


func send_target(vid: int) -> void:
	if _stream != null:
		_stream.send_target(vid)


func send_npc_click(vid: int) -> void:
	if _stream != null:
		_stream.send_npc_click(vid)


func send_shop_buy(shop_slot: int) -> void:
	if _stream != null:
		_stream.send_shop_buy(shop_slot)


func send_shop_sell(inv_cell: int) -> void:
	if _stream != null:
		_stream.send_shop_sell(inv_cell)


func send_refine_item(inv_cell: int) -> void:
	if _stream != null:
		_stream.send_refine_item(inv_cell)


func send_stat_up(stat_point: int) -> void:
	if _stream == null:
		return
	var stat_key := ""
	match stat_point:
		PlayerState.Point.ST: stat_key = "st"
		PlayerState.Point.HT: stat_key = "ht"
		PlayerState.Point.DX: stat_key = "dx"
		PlayerState.Point.IQ: stat_key = "iq"
	if not stat_key.is_empty():
		_stream.send_chat("/stat " + stat_key, PlayerState.ChatType.TALKING)


func send_skill_up(skill_vnum: int) -> void:
	if _stream != null:
		_stream.send_chat("/skillup %d" % skill_vnum, PlayerState.ChatType.TALKING)


func send_toggle_mount() -> void:
	if _stream != null:
		_stream.send_chat("/ride", PlayerState.ChatType.TALKING)


func warp_to_map(map_name: String, pos: Vector3 = Vector3.ZERO) -> void:
	if not online_connected or phase != Phase.GAME or _stream == null:
		if PlayerState:
			PlayerState.push_chat(PlayerState.ChatType.INFO, "Cannot warp: not connected to live game server.")
		return
	if pos != Vector3.ZERO and PlayerState != null and map_name.to_lower() == PlayerState.map_name.to_lower():
		_stream.send_chat("/goto %d %d" % [int(pos.x), int(pos.z)], PlayerState.ChatType.TALKING)
		return
	var resolved: Dictionary = _stream.resolve_map_warp_coords(map_name)
	if bool(resolved.get("ok", false)):
		_stream.send_chat("/warp %d %d" % [int(resolved["gx_m"]), int(resolved["gy_m"])], PlayerState.ChatType.TALKING)
	elif PlayerState != null:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "Cannot resolve warp coordinates for map '%s'." % map_name)


func probe_channel_status(ip: String, ports: Array) -> void:
	if _stream != null:
		_stream.probe_channel_status(ip, ports)


func send_script_answer(answer: int) -> void:
	if _stream != null:
		_stream.send_script_answer(answer)


func send_quest_input_string(msg: String) -> void:
	if _stream != null:
		_stream.send_quest_input_string(msg)


func send_script_button(idx: int) -> void:
	if _stream != null:
		_stream.send_script_button(idx)


func set_prefer_modern_aead(enabled: bool) -> void:
	if _stream != null:
		_stream.prefer_modern_aead = enabled


func is_modern_aead() -> bool:
	return _stream != null and _stream.is_modern_aead()


func get_transport_stats() -> Dictionary:
	if _stream != null:
		return _stream.get_transport_stats()
	return {}


func set_world_height_provider(callable: Callable) -> void:
	_world_height_provider = callable
	if _stream != null:
		_stream.set_world_height_provider(callable)
