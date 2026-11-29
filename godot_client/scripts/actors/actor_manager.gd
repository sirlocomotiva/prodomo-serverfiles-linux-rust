class_name ActorManager
extends Node3D
## Manages all live ActorInstance entities (Main Player, NPCs, Monsters, Metin Stones, Remote PCs)
## and 3D GroundItem loot nodes, connects all NetClient world/combat signals, and drives local
## player controls (WASD/Arrows, click-to-move, click-to-target/interact, Spacebar combo attacks,
## Z/` pickup, 1-4/F1-F4 quickslots, and Ctrl+H mount toggle).

const MOVE_SEND_INTERVAL: float = 0.12
const PICKUP_RANGE_M: float = 5.5
const NPC_INTERACT_RANGE_M: float = 4.6
const MELEE_ATTACK_RANGE_M: float = 2.9
const QUICKSLOT_DEBOUNCE_SEC: float = 0.09
const MAX_VISUAL_BUILDS_PER_FRAME: int = 6

var race_manager: RaceManager = RaceManager.new()
var map_outdoor: Node3D = null
var collision_world: CollisionWorld = null
var effect_manager: EffectManager = null
var camera_rig: Node3D = null
var game_hud: Control = null

var actors: Dictionary = {}       # vid: int -> ActorInstance
var ground_items: Dictionary = {} # vid: int -> Dictionary {vid, vnum, count, pos, owner_name, item_name, node}
var main_vid: int = 0

var _actors_container: Node3D = null
var _ground_container: Node3D = null

# Local player action & movement state
var _click_move_active: bool = false
var _click_move_dst: Vector3 = Vector3.ZERO
var _pending_npc_vid: int = 0
var _pending_pickup_vid: int = 0
var _auto_attack_vid: int = 0
var _pending_skill_vnum: int = 0
var _pending_skill_target_vid: int = 0
var _pending_skill_range_m: float = 1.7
var _pending_skill_dashed: bool = false
var _pending_skill_hits: Array[Dictionary] = []
var _pending_melee_hits: Array[Dictionary] = []
var _next_melee_swing_id: int = 1
var _last_skill_cast_vfx: Dictionary = {} # vid: int -> {"vnum": int, "time": float}
var _attack_cooldown_left: float = 0.0
var _move_send_timer: float = 0.0
var _was_moving: bool = false
var _move_speed_factor: float = 0.0
var _last_quickslot_times: Dictionary = {} # idx: int -> float
var _highlighted_target_vid: int = 0
var _pending_visual_vids: Array[int] = []
var _pending_visual_set: Dictionary = {} # vid -> true


func _ready() -> void:
	_actors_container = Node3D.new()
	_actors_container.name = "Actors"
	add_child(_actors_container)

	_ground_container = Node3D.new()
	_ground_container.name = "GroundItems"
	add_child(_ground_container)

	_connect_signals()


func _connect_signals() -> void:
	if NetClient:
		if not NetClient.actor_added.is_connected(_on_actor_added):
			NetClient.actor_added.connect(_on_actor_added)
		if not NetClient.actor_removed.is_connected(_on_actor_removed):
			NetClient.actor_removed.connect(_on_actor_removed)
		if not NetClient.actor_moved.is_connected(_on_actor_moved):
			NetClient.actor_moved.connect(_on_actor_moved)
		if not NetClient.actor_updated.is_connected(_on_actor_updated):
			NetClient.actor_updated.connect(_on_actor_updated)
		if not NetClient.actor_died.is_connected(_on_actor_died):
			NetClient.actor_died.connect(_on_actor_died)
		if not NetClient.damage_received.is_connected(_on_damage_received):
			NetClient.damage_received.connect(_on_damage_received)
		if not NetClient.skill_cast_received.is_connected(_on_skill_cast_received):
			NetClient.skill_cast_received.connect(_on_skill_cast_received)
		if not NetClient.ground_item_added.is_connected(_on_ground_item_added):
			NetClient.ground_item_added.connect(_on_ground_item_added)
		if not NetClient.ground_item_removed.is_connected(_on_ground_item_removed):
			NetClient.ground_item_removed.connect(_on_ground_item_removed)
		if not NetClient.effect_triggered.is_connected(_on_effect_triggered):
			NetClient.effect_triggered.connect(_on_effect_triggered)
		if not NetClient.loading_started.is_connected(_on_loading_started):
			NetClient.loading_started.connect(_on_loading_started)
	if PlayerState:
		if not PlayerState.target_changed.is_connected(_on_target_changed):
			PlayerState.target_changed.connect(_on_target_changed)


func bind_world(p_map_outdoor: Node3D, p_collision_world: CollisionWorld, p_effect_manager: EffectManager,
		p_camera_rig: Node3D, p_game_hud: Control = null) -> void:
	map_outdoor = p_map_outdoor
	collision_world = p_collision_world
	effect_manager = p_effect_manager
	camera_rig = p_camera_rig
	game_hud = p_game_hud
	for vid_v in actors.keys():
		var a: ActorInstance = actors[vid_v]
		if is_instance_valid(a):
			if effect_manager != null:
				a.set_effect_manager(effect_manager)
			if collision_world != null:
				a.set_collision_world(collision_world)
			if map_outdoor != null:
				a.set_map_outdoor(map_outdoor)
# ==============================================================================
# Public Query & Control API
# ==============================================================================

func get_main_actor() -> ActorInstance:
	if main_vid > 0 and actors.has(main_vid):
		var a: ActorInstance = actors[main_vid]
		if is_instance_valid(a):
			return a
	return null


func get_actor(vid: int) -> ActorInstance:
	if actors.has(vid):
		var a: ActorInstance = actors[vid]
		if is_instance_valid(a):
			return a
	return null


func get_all_actors() -> Dictionary:
	return actors


func get_ground_items() -> Dictionary:
	return ground_items


func clear_all() -> void:
	for vid_v in actors.keys():
		var a: ActorInstance = actors[vid_v]
		if is_instance_valid(a):
			a.queue_free()
	actors.clear()

	for gvid_v in ground_items.keys():
		var g: Dictionary = ground_items[gvid_v]
		var n: Node = g.get("node", null)
		if is_instance_valid(n):
			n.queue_free()
	ground_items.clear()

	main_vid = 0
	_click_move_active = false
	_pending_npc_vid = 0
	_pending_pickup_vid = 0
	_auto_attack_vid = 0
	_clear_pending_skill()
	_pending_skill_hits.clear()
	_pending_melee_hits.clear()
	_last_skill_cast_vfx.clear()
	_highlighted_target_vid = 0
	_pending_visual_vids.clear()
	_pending_visual_set.clear()
	_was_moving = false
	_move_speed_factor = 0.0
	_attack_cooldown_left = 0.0
	_move_send_timer = 0.0

func trigger_quickslot(idx: int) -> void:
	if NetClient == null or NetClient.phase != NetClient.Phase.GAME:
		return
	if PlayerState == null or idx < 0 or idx >= PlayerState.quickslots.size():
		return
	var now: float = Time.get_ticks_msec() * 0.001
	var prev: float = float(_last_quickslot_times.get(idx, -99.0))
	if now - prev < QUICKSLOT_DEBOUNCE_SEC:
		return
	_last_quickslot_times[idx] = now

	var slot: Dictionary = PlayerState.quickslots[idx]
	var qtype: int = int(slot.get("type", PlayerState.QuickSlotType.NONE))
	var qpos: int = int(slot.get("pos", 0))
	if qtype == PlayerState.QuickSlotType.ITEM:
		NetClient.send_item_use(qpos)
	elif qtype == PlayerState.QuickSlotType.SKILL and qpos > 0:
		cast_skill(qpos)


func interact_with_actor(vid: int) -> void:
	var target: ActorInstance = get_actor(vid)
	var main_a: ActorInstance = get_main_actor()
	if target == null or main_a == null or target.is_main:
		return

	_select_target(target)
	if target.actor_type == ActorInstance.TYPE_NPC:
		_auto_attack_vid = 0
		_clear_pending_skill()
		var dist: float = _flat_dist(main_a.global_position, target.global_position)
		if dist <= NPC_INTERACT_RANGE_M:
			main_a.face_world_pos(target.global_position)
			NetClient.send_npc_click(target.vid)
		else:
			_pending_npc_vid = target.vid
			_click_move_active = true
			_click_move_dst = target.global_position
	elif not target.is_dead and (target.actor_type == ActorInstance.TYPE_MONSTER or target.actor_type == ActorInstance.TYPE_STONE):
		_pending_npc_vid = 0
		_pending_pickup_vid = 0
		_clear_pending_skill()
		_auto_attack_vid = target.vid


func pickup_ground_item(ground_vid: int) -> void:
	if not ground_items.has(ground_vid):
		return
	var main_a: ActorInstance = get_main_actor()
	if main_a == null:
		return
	var g: Dictionary = ground_items[ground_vid]
	var gpos: Vector3 = g.get("pos", Vector3.ZERO)
	if _flat_dist(main_a.global_position, gpos) <= PICKUP_RANGE_M:
		NetClient.send_pickup(ground_vid)
		if effect_manager != null:
			effect_manager.spawn_named_effect("pickup", gpos)
	else:
		_pending_pickup_vid = ground_vid
		_click_move_active = true
		_click_move_dst = gpos


func play_main_emotion(emotion_name: String) -> void:
	var main_a: ActorInstance = get_main_actor()
	if main_a != null and not main_a.is_dead:
		main_a.play_emotion(emotion_name)


# ==============================================================================
# NetClient Signal Handlers
# ==============================================================================

func _on_loading_started(_map_name: String, _spawn_pos: Vector3) -> void:
	clear_all()


func _on_actor_added(info: Dictionary) -> void:
	var vid: int = int(info.get("vid", 0))
	if vid <= 0:
		return
	if actors.has(vid):
		var existing: ActorInstance = actors[vid]
		if is_instance_valid(existing):
			if _pending_visual_set.has(vid):
				# Still queued for first visual build; update metadata without building rig twice!
				existing.apply_patch(info, null)
			else:
				existing.apply_patch(info, race_manager)
			return
		actors.erase(vid)

	var actor := ActorInstance.new()
	_actors_container.add_child(actor)
	if effect_manager != null:
		actor.set_effect_manager(effect_manager)
	if collision_world != null:
		actor.set_collision_world(collision_world)
	if map_outdoor != null:
		actor.set_map_outdoor(map_outdoor)
	actor.motion_event_triggered.connect(_on_actor_motion_event.bind(actor))
	actor.init_from_info(info)
	var spawn_p: Vector3 = info.get("pos", Vector3.ZERO)
	if collision_world != null:
		spawn_p.y = collision_world.get_ground_height(spawn_p.x, spawn_p.z, spawn_p.y)
	elif map_outdoor != null and map_outdoor.has_method(&"get_height"):
		spawn_p.y = float(map_outdoor.call(&"get_height", spawn_p.x, spawn_p.z))
	actor.global_position = spawn_p

	actors[vid] = actor
	if actor.is_main:
		main_vid = vid
		actor.setup_visuals(race_manager)
		if PlayerState:
			PlayerState.main_vid = vid
			PlayerState.world_pos = spawn_p
		if SoundMgr:
			SoundMgr.set_listener_position(spawn_p)
		if map_outdoor != null and map_outdoor.has_method(&"update_streaming"):
			map_outdoor.call(&"update_streaming", spawn_p)
	else:
		# Queue remote actor for staggered nearest-first .gr2 rig construction (60 FPS enter-game)
		_pending_visual_set[vid] = true
		_pending_visual_vids.append(vid)


func _on_actor_removed(vid: int) -> void:
	if actors.has(vid):
		var a: ActorInstance = actors[vid]
		if is_instance_valid(a):
			a.queue_free()
		actors.erase(vid)
	_pending_visual_set.erase(vid)
	if vid == _auto_attack_vid:
		_auto_attack_vid = 0
	if vid == _pending_npc_vid:
		_pending_npc_vid = 0
	if vid == _pending_skill_target_vid:
		_clear_pending_skill()
	if vid == main_vid:
		main_vid = 0


func _on_actor_moved(vid: int, func_type: int, arg: int, rot_deg: float, dst_pos: Vector3, duration_ms: int) -> void:
	var actor: ActorInstance = get_actor(vid)
	if actor == null:
		return
	if actor.is_main:
		return
	var snapped := dst_pos
	if collision_world != null:
		snapped.y = collision_world.get_ground_height(dst_pos.x, dst_pos.z, actor.global_position.y)
	actor.start_remote_move(snapped, rot_deg, duration_ms)
	if (func_type & 0x80) != 0:
		var motion_idx: int = func_type & 0x7F
		var remote_grade: int = clampi(arg & 0x0F, 1, 4)
		var remote_skill_vnum: int = motion_idx
		if actor.is_pc and motion_idx >= 1 and motion_idx <= 25:
			var job: int = PlayerState.race_to_job(actor.race) if PlayerState else (actor.race % 4)
			remote_skill_vnum = job * 30 + motion_idx
		if remote_skill_vnum > 0:
			actor.play_skill(remote_skill_vnum, remote_grade)
			if effect_manager != null:
				effect_manager.spawn_skill_effect(
					remote_skill_vnum, snapped, deg_to_rad(rot_deg),
					snapped, actor, actor.race, remote_grade, race_manager
				)


func _on_actor_updated(vid: int, patch: Dictionary) -> void:
	var actor: ActorInstance = get_actor(vid)
	if actor == null:
		return
	var use_patch: Dictionary = patch
	var has_pos_teleport: bool = patch.has("pos") and (patch["pos"] is Vector3)
	if has_pos_teleport:
		var new_pos: Vector3 = patch["pos"]
		if collision_world != null:
			new_pos.y = collision_world.get_ground_height(new_pos.x, new_pos.z, new_pos.y)
		elif map_outdoor != null and map_outdoor.has_method(&"get_height"):
			new_pos.y = float(map_outdoor.call(&"get_height", new_pos.x, new_pos.z))
		use_patch = patch.duplicate()
		use_patch["pos"] = new_pos
	actor.apply_patch(use_patch, race_manager)
	if has_pos_teleport and actor.is_main:
		if PlayerState:
			PlayerState.world_pos = actor.global_position
		if SoundMgr:
			SoundMgr.set_listener_position(actor.global_position)
		if map_outdoor != null and map_outdoor.has_method(&"update_streaming"):
			map_outdoor.call(&"update_streaming", actor.global_position)
		if camera_rig != null and camera_rig.has_method(&"snap_to_target"):
			camera_rig.call(&"snap_to_target")
	if PlayerState and PlayerState.target_vid == vid:
		var use_hp: int = actor.hp if patch.has("hp") else PlayerState.target_hp
		var use_max_hp: int = actor.max_hp if patch.has("max_hp") else PlayerState.target_max_hp
		PlayerState.set_target(
			actor.vid, actor.actor_name, actor.level, use_hp, maxi(1, use_max_hp),
			actor.race, PlayerState.target_element, actor.is_pc
		)

func _on_actor_died(vid: int) -> void:
	var actor: ActorInstance = get_actor(vid)
	if actor == null:
		return
	actor.is_dead = true
	actor.hp = 0
	actor.is_moving_remote = false
	actor.set_anim_state(ActorInstance.AnimState.DEAD, true)
	if vid == _auto_attack_vid:
		_auto_attack_vid = 0
	if vid == main_vid:
		_clear_pending_skill()
		_pending_skill_hits.clear()
		_pending_melee_hits.clear()
	if vid == _pending_skill_target_vid:
		_clear_pending_skill()
	if PlayerState and PlayerState.target_vid == vid:
		PlayerState.set_target(
			actor.vid, actor.actor_name, actor.level, 0, actor.max_hp,
			actor.race, PlayerState.target_element, actor.is_pc
		)


func _on_damage_received(victim_vid: int, damage: int, flag: int, is_main_target: bool) -> void:
	var victim: ActorInstance = get_actor(victim_vid)
	if victim == null:
		return
	var is_player_damage: bool = not victim.is_main
	if effect_manager != null:
		effect_manager.spawn_damage_popup(victim.global_position, damage, flag, is_player_damage)
		if (flag & EffectManager.DAMAGE_CRITICAL) != 0:
			effect_manager.spawn_named_effect("crit", victim.global_position)
		elif damage > 0:
			effect_manager.spawn_named_effect("hit", victim.global_position + Vector3(0.0, 1.0, 0.0))

	if damage > 0 and not victim.is_dead:
		victim.trigger_hit_flash(1.0)
		if victim.anim_state != ActorInstance.AnimState.ATTACK and victim.anim_state != ActorInstance.AnimState.SKILL:
			victim.set_anim_state(ActorInstance.AnimState.DAMAGE, true)
		var main_a: ActorInstance = get_main_actor()
		if is_player_damage and main_a != null and _can_knockback_victim(victim):
			var is_online: bool = (NetClient != null and NetClient.mode == NetClient.Mode.ONLINE_TCP)
			if is_online:
				if not victim.is_moving_remote:
					var stagger_imp: float = 1.35 if ((flag & EffectManager.DAMAGE_CRITICAL) != 0) else 0.70
					victim.apply_knockback(main_a.global_position, stagger_imp)
			else:
				var imp: float = 5.4 if ((flag & EffectManager.DAMAGE_CRITICAL) != 0) else 2.8
				victim.apply_knockback(main_a.global_position, imp)

	if is_main_target and camera_rig != null and camera_rig.has_method(&"add_shake"):
		var shake_amt: float = 0.24 if ((flag & EffectManager.DAMAGE_CRITICAL) != 0) else 0.10
		camera_rig.call(&"add_shake", shake_amt, 0.16)


func _on_skill_cast_received(caster_vid: int, skill_vnum: int, target_vid: int, target_pos: Vector3) -> void:
	var caster: ActorInstance = get_actor(caster_vid)
	var start_pos: Vector3 = caster.global_position if caster != null else target_pos
	var yaw: float = caster.current_yaw if caster != null else 0.0
	var hit_pos: Vector3 = target_pos
	var target_actor: ActorInstance = get_actor(target_vid)
	if target_actor != null:
		hit_pos = target_actor.global_position
		if caster != null and target_actor != caster:
			caster.face_world_pos(hit_pos)
			yaw = caster.target_yaw

	var grade: int = 1
	if caster != null and caster.is_main and PlayerState and SkillDB:
		var lvl: int = PlayerState.get_skill_level(skill_vnum)
		grade = SkillDB.get_skill_grade_from_level(lvl)

	if caster != null:
		caster.play_skill(skill_vnum, grade)

	_last_skill_cast_vfx[caster_vid] = {
		"vnum": skill_vnum,
		"time": Time.get_ticks_msec() * 0.001,
	}

	if effect_manager != null:
		var caster_race: int = caster.race if caster != null else 0
		effect_manager.spawn_skill_effect(
			skill_vnum, start_pos, yaw, hit_pos, caster, caster_race, grade, race_manager
		)

	if caster != null and caster.is_main and camera_rig != null and camera_rig.has_method(&"add_shake"):
		camera_rig.call(&"add_shake", 0.22, 0.22)


func _on_ground_item_added(vid: int, vnum: int, count: int, pos: Vector3, owner_name: String) -> void:
	if ground_items.has(vid):
		return
	var snapped := pos
	if collision_world != null:
		snapped.y = collision_world.get_ground_height(pos.x, pos.z, pos.y)
	elif map_outdoor != null and map_outdoor.has_method(&"get_height"):
		snapped.y = float(map_outdoor.call(&"get_height", pos.x, pos.z))

	var node := _build_ground_item_node(vid, vnum)
	_ground_container.add_child(node)
	node.global_position = snapped

	var item_name: String = "Yang (%d)" % count if vnum == 1 else (ItemDB.get_item_name(vnum) if ItemDB else ("Item #%d" % vnum))
	if vnum != 1 and count > 1:
		item_name += " x%d" % count

	ground_items[vid] = {
		"vid": vid,
		"vnum": vnum,
		"count": count,
		"pos": snapped,
		"owner_name": owner_name,
		"item_name": item_name,
		"node": node,
		"spin_phase": randf() * TAU,
	}


func _on_ground_item_removed(vid: int) -> void:
	if ground_items.has(vid):
		var g: Dictionary = ground_items[vid]
		var n: Node = g.get("node", null)
		if is_instance_valid(n):
			n.queue_free()
		ground_items.erase(vid)
	if _pending_pickup_vid == vid:
		_pending_pickup_vid = 0


func _on_effect_triggered(vid: int, effect_name: String, pos: Vector3) -> void:
	if effect_manager == null:
		return
	if effect_name.begins_with("skill_"):
		var sv: int = int(effect_name.substr(6))
		if sv > 0 and _last_skill_cast_vfx.has(vid):
			var rec: Dictionary = _last_skill_cast_vfx[vid]
			if int(rec.get("vnum", 0)) == sv and (Time.get_ticks_msec() * 0.001 - float(rec.get("time", -99.0))) < 0.25:
				return
	var actor: ActorInstance = get_actor(vid)
	var spawn_p: Vector3 = actor.global_position if actor != null else pos
	var yaw: float = actor.current_yaw if actor != null else 0.0
	effect_manager.spawn_named_effect(effect_name, spawn_p, yaw, Vector3.ZERO, actor)


func _on_target_changed(vid: int) -> void:
	if _highlighted_target_vid > 0 and actors.has(_highlighted_target_vid):
		var prev: ActorInstance = actors[_highlighted_target_vid]
		if is_instance_valid(prev):
			prev.set_targeted(false)
	_highlighted_target_vid = vid
	if vid > 0 and actors.has(vid):
		var cur: ActorInstance = actors[vid]
		if is_instance_valid(cur):
			cur.set_targeted(true)
			if PlayerState and PlayerState.target_vid == vid and PlayerState.target_max_hp > 0:
				cur.hp = PlayerState.target_hp
				cur.max_hp = PlayerState.target_max_hp


# ==============================================================================
# Main Loop: Local Player Movement, Auto-Attack, Ground Item Animation
# ==============================================================================

func flush_pending_visuals() -> void:
	## Synchronously finish building all pending remote actor .gr2 rigs (e.g. before screenshots).
	while not _pending_visual_vids.is_empty():
		_pump_visual_build_queue(64)


func _process(_delta: float) -> void:
	if not _pending_visual_vids.is_empty():
		_pump_visual_build_queue(MAX_VISUAL_BUILDS_PER_FRAME)


func _pump_visual_build_queue(budget: int) -> void:
	if _pending_visual_vids.is_empty():
		return
	var ref_pos: Vector3 = PlayerState.world_pos if PlayerState else Vector3.ZERO
	var ma := get_main_actor()
	if ma != null:
		ref_pos = ma.global_position
	var built := 0
	while built < budget and not _pending_visual_vids.is_empty():
		# Pick nearest valid pending actor so close NPCs/mobs stream in on the very first frame
		var best_idx := -1
		var best_d2 := INF
		var i := _pending_visual_vids.size() - 1
		while i >= 0:
			var v: int = _pending_visual_vids[i]
			if not _pending_visual_set.has(v) or not actors.has(v):
				_pending_visual_vids.remove_at(i)
				_pending_visual_set.erase(v)
				i -= 1
				continue
			var cand: ActorInstance = actors[v]
			if not is_instance_valid(cand):
				_pending_visual_vids.remove_at(i)
				_pending_visual_set.erase(v)
				i -= 1
				continue
			var dx: float = cand.global_position.x - ref_pos.x
			var dz: float = cand.global_position.z - ref_pos.z
			var d2: float = dx * dx + dz * dz
			if d2 < best_d2:
				best_d2 = d2
				best_idx = i
			i -= 1
		if best_idx < 0:
			break
		var chosen_vid: int = _pending_visual_vids[best_idx]
		_pending_visual_vids.remove_at(best_idx)
		_pending_visual_set.erase(chosen_vid)
		var chosen_actor: ActorInstance = actors.get(chosen_vid, null)
		if chosen_actor != null and is_instance_valid(chosen_actor):
			if effect_manager != null:
				chosen_actor.set_effect_manager(effect_manager)
			chosen_actor.setup_visuals(race_manager)
			built += 1

func _physics_process(delta: float) -> void:
	# Tick all actors (smooth yaw, remote move, knockback, hit flash)
	for vid_v in actors.keys():
		var a: ActorInstance = actors[vid_v]
		if is_instance_valid(a):
			a.tick_actor(delta, collision_world)

	# Animate ground item gentle spin & glow bob
	for gvid_v in ground_items.keys():
		var g: Dictionary = ground_items[gvid_v]
		var n: Node3D = g.get("node", null)
		if is_instance_valid(n):
			var phase: float = float(g.get("spin_phase", 0.0)) + delta * 2.2
			g["spin_phase"] = phase
			var visual: Node3D = n.get_node_or_null("Visual") as Node3D
			if visual != null:
				visual.rotate_y(delta * 1.6)
				visual.position.y = 0.28 + sin(phase) * 0.08

	if NetClient == null or NetClient.phase != NetClient.Phase.GAME:
		return

	var main_a: ActorInstance = get_main_actor()
	if main_a == null:
		return

	if _attack_cooldown_left > 0.0:
		_attack_cooldown_left = maxf(0.0, _attack_cooldown_left - delta)

	if not main_a.is_dead:
		_process_main_player_control(main_a, delta)


func _process_main_player_control(main_a: ActorInstance, delta: float) -> void:
	# 0. Tick scheduled online skill hit deliveries (CG_ATTACK / CG_FLY_TARGETING + CG_SHOOT)
	if not _pending_skill_hits.is_empty():
		var is_online_hit: bool = (NetClient != null and NetClient.mode == NetClient.Mode.ONLINE_TCP)
		var hi: int = _pending_skill_hits.size() - 1
		while hi >= 0:
			var h: Dictionary = _pending_skill_hits[hi]
			var delay_left: float = float(h.get("delay", 0.0)) - delta
			h["delay"] = delay_left
			if delay_left <= 0.0:
				_pending_skill_hits.remove_at(hi)
				if is_online_hit:
					var kind: String = str(h.get("kind", "attack"))
					var sv: int = int(h.get("skill_vnum", 0))
					var tv: int = int(h.get("target_vid", 0))
					var ta: ActorInstance = get_actor(tv) if tv > 0 else null
					var tpos: Vector3 = ta.global_position if ta != null else (main_a.global_position + main_a.get_forward_dir() * 4.0)
					if kind == "shoot":
						NetClient.send_fly_targeting(tv, tpos)
						NetClient.send_shoot(sv)
					else:
						if tv <= 0:
							var near_e: ActorInstance = _find_nearest_enemy(main_a.global_position, 6.0)
							if near_e != null:
								tv = near_e.vid
						if tv > 0:
							NetClient.send_attack(sv, tv)
			hi -= 1

	# 0.5. Tick scheduled hit-frame melee attack windows (CG_ATTACK type=0 for all victims in arc)
	_tick_pending_melee_hits(main_a, delta)

	var typing: bool = _is_text_input_focused()
	var move_dir := Vector3.ZERO

	# 1. WASD / Arrow keys camera-relative movement
	if not typing:
		var ix: float = Input.get_axis(&"move_left", &"move_right")
		var iz: float = Input.get_axis(&"move_forward", &"move_backward")
		if absf(ix) > 0.05 or absf(iz) > 0.05:
			_click_move_active = false
			_pending_npc_vid = 0
			_pending_pickup_vid = 0
			_auto_attack_vid = 0
			_clear_pending_skill()
			move_dir = _camera_relative_dir(ix, iz)

	# 1.5. Pending Skill Pursuit (MODE_USE_SKILL auto-approach / charge dash into range)
	if move_dir == Vector3.ZERO and _pending_skill_vnum > 0:
		var starget: ActorInstance = get_actor(_pending_skill_target_vid)
		if starget == null or starget.is_dead:
			_clear_pending_skill()
		else:
			var eff_dist: float = maxf(0.0, _flat_dist(main_a.global_position, starget.global_position) - starget.collision_radius * 0.5)
			if eff_dist <= _pending_skill_range_m:
				var sv: int = _pending_skill_vnum
				var tv: int = _pending_skill_target_vid
				_clear_pending_skill()
				main_a.face_world_pos(starget.global_position)
				NetClient.send_move(0, 0, rad_to_deg(main_a.target_yaw), main_a.global_position)
				_was_moving = false
				_execute_skill_cast(main_a, sv, tv)
			else:
				var d: Vector3 = starget.global_position - main_a.global_position
				d.y = 0.0
				if d.length_squared() > 1e-4:
					move_dir = d.normalized()

	# 2. Auto-attack pursuit toward targeted Monster / Metin Stone
	if move_dir == Vector3.ZERO and _auto_attack_vid > 0:
		var enemy: ActorInstance = get_actor(_auto_attack_vid)
		if enemy == null or enemy.is_dead:
			_auto_attack_vid = 0
		else:
			var dist: float = _flat_dist(main_a.global_position, enemy.global_position)
			var engage_r: float = MELEE_ATTACK_RANGE_M + enemy.collision_radius * 0.5
			if dist > engage_r:
				var d: Vector3 = enemy.global_position - main_a.global_position
				d.y = 0.0
				move_dir = d.normalized()
			else:
				main_a.face_world_pos(enemy.global_position)
				if _attack_cooldown_left <= 0.0:
					_perform_main_melee_attack(main_a, enemy)

	# 3. Click-to-move / approach NPC / approach GroundItem
	if move_dir == Vector3.ZERO and _click_move_active:
		var dst: Vector3 = _click_move_dst
		var stop_dist: float = 0.45
		if _pending_npc_vid > 0:
			var npc: ActorInstance = get_actor(_pending_npc_vid)
			if npc == null:
				_pending_npc_vid = 0
				_click_move_active = false
			else:
				dst = npc.global_position
				stop_dist = NPC_INTERACT_RANGE_M - 0.6
		elif _pending_pickup_vid > 0:
			if not ground_items.has(_pending_pickup_vid):
				_pending_pickup_vid = 0
				_click_move_active = false
			else:
				dst = (ground_items[_pending_pickup_vid] as Dictionary)["pos"]
				stop_dist = PICKUP_RANGE_M - 1.0

		if _click_move_active:
			var d: Vector3 = dst - main_a.global_position
			d.y = 0.0
			var dist: float = d.length()
			if dist <= stop_dist:
				_click_move_active = false
				if _pending_npc_vid > 0:
					var nvid: int = _pending_npc_vid
					_pending_npc_vid = 0
					main_a.face_world_pos(dst)
					NetClient.send_npc_click(nvid)
				elif _pending_pickup_vid > 0:
					var gvid: int = _pending_pickup_vid
					_pending_pickup_vid = 0
					pickup_ground_item(gvid)
			else:
				move_dir = d / dist

	# 4. Spacebar continuous combo attacks
	if not typing and Input.is_action_pressed(&"attack") and _attack_cooldown_left <= 0.0:
		_click_move_active = false
		_perform_main_melee_attack(main_a, null)

	# 5. Apply movement + CollisionWorld resolution + MapOutdoor streaming
	var attack_locked: bool = main_a.is_attack_locked() or main_a.anim_state == ActorInstance.AnimState.SKILL
	var wants_move: bool = move_dir.length_squared() > 0.01
	var is_moving: bool = wants_move and not attack_locked

	if is_moving:
		_move_speed_factor = move_toward(_move_speed_factor, 1.0, delta * 14.0)
		var spd: float = main_a.get_move_speed_mps() * _move_speed_factor
		var desired: Vector3 = main_a.global_position + move_dir * spd * delta
		var next_pos: Vector3 = desired
		if collision_world != null:
			var dynamic_obstacles: Array = _collect_dynamic_obstacles(main_a)
			next_pos = collision_world.resolve_movement(
				main_a.global_position, desired, main_a.collision_radius, dynamic_obstacles
			)
		elif map_outdoor != null and map_outdoor.has_method(&"get_height"):
			next_pos.y = float(map_outdoor.call(&"get_height", next_pos.x, next_pos.z))

		main_a.global_position = next_pos
		main_a.target_yaw = atan2(move_dir.x, move_dir.z)
		if main_a.anim_state != ActorInstance.AnimState.ATTACK:
			main_a.set_anim_state(ActorInstance.AnimState.RUN)

		if PlayerState:
			PlayerState.world_pos = next_pos
		if SoundMgr:
			SoundMgr.set_listener_position(next_pos)
		if map_outdoor != null and map_outdoor.has_method(&"update_streaming"):
			map_outdoor.call(&"update_streaming", next_pos)

		_move_send_timer -= delta
		if _move_send_timer <= 0.0:
			_move_send_timer = MOVE_SEND_INTERVAL
			NetClient.send_move(1, 0, rad_to_deg(main_a.target_yaw), next_pos)
	else:
		_move_speed_factor = 0.0
		# Allow turning smoothly toward WASD input during melee swing for the next combo hit
		if wants_move and attack_locked and main_a.anim_state != ActorInstance.AnimState.SKILL:
			main_a.target_yaw = atan2(move_dir.x, move_dir.z)
		if _was_moving:
			if main_a.anim_state == ActorInstance.AnimState.RUN or main_a.anim_state == ActorInstance.AnimState.WALK:
				main_a.set_anim_state(ActorInstance.AnimState.WAIT)
			NetClient.send_move(0, 0, rad_to_deg(main_a.current_yaw), main_a.global_position)
		# Keep world_pos/streaming synced during attack lunge or knockback displacement
		if PlayerState and main_a.global_position.distance_squared_to(PlayerState.world_pos) > 1e-4:
			PlayerState.world_pos = main_a.global_position
			if SoundMgr:
				SoundMgr.set_listener_position(main_a.global_position)
			if map_outdoor != null and map_outdoor.has_method(&"update_streaming"):
				map_outdoor.call(&"update_streaming", main_a.global_position)
	_was_moving = is_moving


func _collect_dynamic_obstacles(main_a: ActorInstance) -> Array:
	if main_a.anim_state == ActorInstance.AnimState.ATTACK or main_a.anim_state == ActorInstance.AnimState.SKILL:
		return []
	var obstacles: Array = []
	var origin: Vector3 = main_a.global_position
	for vid_v in actors.keys():
		var a: ActorInstance = actors[vid_v]
		if not is_instance_valid(a) or a.is_main or a.is_dead:
			continue
		var dx: float = a.global_position.x - origin.x
		var dz: float = a.global_position.z - origin.z
		if dx * dx + dz * dz > 12.25:
			continue
		var is_hard: bool = (a.actor_type == ActorInstance.TYPE_STONE or a.actor_type == ActorInstance.TYPE_BUILDING)
		obstacles.append({
			"pos": a.global_position,
			"radius": a.collision_radius,
			"hard": is_hard,
		})
	return obstacles


func _can_knockback_victim(victim: ActorInstance) -> bool:
	if victim == null or victim.is_pc or victim.is_dead:
		return false
	if victim.actor_type != ActorInstance.TYPE_MONSTER:
		return false
	if MobDB != null:
		var m: Dictionary = MobDB.get_mob(victim.race)
		if int(m.get("rank", 0)) >= MobDB.MobRank.BOSS:
			return false
	return true

# ==============================================================================
# Input Handling (Mouse Raycast Picking, Pickup, Quickslots, Mount Toggle)
# ==============================================================================

func _unhandled_input(event: InputEvent) -> void:
	if NetClient == null or NetClient.phase != NetClient.Phase.GAME:
		return

	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if not kev.pressed or kev.echo:
			return
		if _is_text_input_focused():
			return

		# Ctrl+H toggles mount
		if kev.ctrl_pressed and kev.keycode == KEY_H:
			NetClient.send_toggle_mount()
			get_viewport().set_input_as_handled()
			return

		# Z / ` picks up nearest ground item
		if kev.is_action_pressed(&"pickup") or kev.keycode == KEY_Z or kev.keycode == KEY_QUOTELEFT:
			_pickup_nearest_ground_item()
			get_viewport().set_input_as_handled()
			return

		# Quickslots 1-4 and F1-F4
		match kev.keycode:
			KEY_1:
				trigger_quickslot(0)
				get_viewport().set_input_as_handled()
			KEY_2:
				trigger_quickslot(1)
				get_viewport().set_input_as_handled()
			KEY_3:
				trigger_quickslot(2)
				get_viewport().set_input_as_handled()
			KEY_4:
				trigger_quickslot(3)
				get_viewport().set_input_as_handled()
			KEY_F1:
				trigger_quickslot(4)
				get_viewport().set_input_as_handled()
			KEY_F2:
				trigger_quickslot(5)
				get_viewport().set_input_as_handled()
			KEY_F3:
				trigger_quickslot(6)
				get_viewport().set_input_as_handled()
			KEY_F4:
				trigger_quickslot(7)
				get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_handle_world_left_click(mb.position)


func _handle_world_left_click(screen_pos: Vector2) -> void:
	var main_a: ActorInstance = get_main_actor()
	if main_a == null or main_a.is_dead:
		return
	var cam: Camera3D = _get_active_camera()
	if cam == null:
		return

	var origin: Vector3 = cam.project_ray_origin(screen_pos)
	var dir: Vector3 = cam.project_ray_normal(screen_pos)
	var space: PhysicsDirectSpaceState3D = get_world_3d().direct_space_state

	# 1. Raycast against Actors (layer 2) and Ground Items (layer 4)
	var query := PhysicsRayQueryParameters3D.create(origin, origin + dir * 95.0, 2 | 4)
	query.collide_with_bodies = true
	query.collide_with_areas = false
	var hit: Dictionary = space.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider", null)
		if collider != null:
			if collider.has_meta(&"ground_vid"):
				var gvid: int = int(collider.get_meta(&"ground_vid"))
				pickup_ground_item(gvid)
				return
			if collider.has_meta(&"actor_vid"):
				var avid: int = int(collider.get_meta(&"actor_vid"))
				if avid != main_vid:
					interact_with_actor(avid)
					return

	# 2. Raycast against MapOutdoor terrain for click-to-move
	if map_outdoor != null and map_outdoor.has_method(&"raycast_terrain"):
		var thit: Dictionary = map_outdoor.call(&"raycast_terrain", origin, dir, 120.0)
		if bool(thit.get("hit", false)):
			var hit_pos: Vector3 = thit.get("pos", thit.get("position", Vector3.ZERO))
			_pending_npc_vid = 0
			_pending_pickup_vid = 0
			_auto_attack_vid = 0
			_clear_pending_skill()
			_click_move_active = true
			_click_move_dst = hit_pos
			if effect_manager != null:
				effect_manager.spawn_named_effect("click", hit_pos)


# ==============================================================================
# Combat Helpers (Combo Melee, Skills, Nearest Pickup)
# ==============================================================================

# GameLib/ActorInstanceCollisionDetection.cpp:355 + UserInterface/PythonPlayerEventHandler.cpp:135
func _perform_main_melee_attack(main_a: ActorInstance, explicit_target: ActorInstance) -> void:
	if main_a._race_mgr == null:
		main_a._race_mgr = race_manager
	var used_combo: int = main_a.play_attack()
	_attack_cooldown_left = main_a.get_attack_cooldown()

	# Gather alive hostile candidates (monsters & metin stones) for initial facing/selection
	var candidates: Array = _gather_melee_candidates()
	var melee_range: float = MELEE_ATTACK_RANGE_M + 0.45
	var hits: Array = _intersect_melee_arc(main_a.global_position, main_a.get_forward_dir(), melee_range, 78.0, candidates)

	var victim: ActorInstance = explicit_target
	if victim == null and not hits.is_empty():
		victim = hits[0] as ActorInstance
	if victim == null and PlayerState and PlayerState.target_vid > 0:
		var t_actor: ActorInstance = get_actor(PlayerState.target_vid)
		if t_actor != null and not t_actor.is_dead and _is_melee_attackable(t_actor):
			if _flat_dist(main_a.global_position, t_actor.global_position) <= MELEE_ATTACK_RANGE_M + t_actor.collision_radius + 0.6:
				victim = t_actor

	if victim != null:
		main_a.face_world_pos(victim.global_position)
		_select_target(victim)

	# Authentic Metin2 melee forward lunge when not already pressed right against the target
	var should_lunge: bool = true
	if victim != null and _flat_dist(main_a.global_position, victim.global_position) <= 1.0:
		should_lunge = false
	if should_lunge:
		var lunge_dir: Vector3 = Vector3(sin(main_a.target_yaw), 0.0, cos(main_a.target_yaw))
		if lunge_dir.length_squared() < 1e-4:
			lunge_dir = main_a.get_forward_dir()
		else:
			lunge_dir = lunge_dir.normalized()
		main_a.apply_attack_lunge(lunge_dir, 2.2, 0.14)

	if effect_manager != null:
		effect_manager.spawn_weapon_slash(main_a.global_position, main_a.target_yaw, used_combo, used_combo == 4)

	# Schedule hit-frame CG_ATTACK(0, victim.vid) delivery from .msa AttackingStartTime..AttackingEndTime
	# scaled by attack_speed (ActorInstanceCollisionDetection.cpp:355-465).
	var mdata: Dictionary = main_a.get_current_motion_data()
	if mdata.is_empty() and race_manager != null:
		mdata = race_manager.resolve_melee_motion_data(main_a.race, used_combo, main_a.weapon_vnum, main_a.mount_vnum > 0)

	var speed_scale: float = clampf(float(main_a.attack_speed) / 100.0, 0.8, 2.4)
	var hit_limit: int = int(mdata.get("hit_limit_count", 0))
	var windows: Array[Dictionary] = []

	var hit_data_v: Variant = mdata.get("hit_data", null)
	if hit_data_v is Array:
		for hd_v in (hit_data_v as Array):
			if hd_v is Dictionary:
				var hd: Dictionary = hd_v as Dictionary
				var hs: float = float(hd.get("attacking_start_time", 0.0))
				var he: float = float(hd.get("attacking_end_time", hs))
				if hs > 0.0 or he > 0.0:
					windows.append({"start": hs, "end": maxf(hs, he), "hit_limit": hit_limit})

	if windows.is_empty():
		var events_v: Variant = mdata.get("motion_events", null)
		if events_v is Array:
			for ev_v in (events_v as Array):
				if ev_v is Dictionary:
					var ev: Dictionary = ev_v as Dictionary
					if int(ev.get("event_type", 0)) == RaceManager.MOTION_EVENT_TYPE_SPECIAL_ATTACKING:
						var est: float = float(ev.get("start_time", 0.0))
						var edur: float = maxf(0.0, float(ev.get("duration", 0.0)))
						var elimit: int = int(ev.get("hit_limit_count", hit_limit))
						windows.append({"start": est, "end": est + edur, "hit_limit": elimit})

	if windows.is_empty():
		if bool(mdata.get("has_msa", false)):
			var ast: float = float(mdata.get("attacking_start_time", 0.0))
			var aet: float = float(mdata.get("attacking_end_time", ast))
			windows.append({"start": ast, "end": maxf(ast, aet), "hit_limit": hit_limit})
		else:
			# Clean fallback hit-frame delay when no .msa exists
			windows.append({"start": 0.16, "end": 0.30, "hit_limit": hit_limit})

	var swing_id: int = _next_melee_swing_id
	_next_melee_swing_id += 1
	var swing_hit_vids: Dictionary = {}
	var explicit_vid: int = explicit_target.vid if (explicit_target != null and is_instance_valid(explicit_target)) else 0
	var has_immediate: bool = false

	for win in windows:
		var raw_start: float = float(win["start"])
		var raw_end: float = maxf(raw_start, float(win["end"]))
		var start_delay: float = maxf(0.0, raw_start / speed_scale)
		var end_delay: float = maxf(start_delay, raw_end / speed_scale)
		if start_delay <= 0.0:
			has_immediate = true
		_pending_melee_hits.append({
			"swing_id": swing_id,
			"combo": used_combo,
			"start_delay": start_delay,
			"end_delay": end_delay,
			"elapsed": 0.0,
			"hit_limit": int(win["hit_limit"]),
			"range_m": melee_range,
			"half_angle_deg": 78.0,
			"explicit_target_vid": explicit_vid,
			"hit_vids": swing_hit_vids,
		})

	if has_immediate:
		_tick_pending_melee_hits(main_a, 0.0)


## Deterministic test helper to schedule a pending melee hit window directly.
func schedule_melee_hit_for_test(start_delay: float, end_delay: float = -1.0, hit_limit: int = 0,
		range_m: float = -1.0, half_angle_deg: float = 78.0, explicit_target_vid: int = 0) -> Dictionary:
	var swing_id: int = _next_melee_swing_id
	_next_melee_swing_id += 1
	var sd: float = maxf(0.0, start_delay)
	var ed: float = sd if end_delay < 0.0 else maxf(sd, end_delay)
	var rng: float = (MELEE_ATTACK_RANGE_M + 0.45) if range_m <= 0.0 else range_m
	var entry: Dictionary = {
		"swing_id": swing_id,
		"combo": 1,
		"start_delay": sd,
		"end_delay": ed,
		"elapsed": 0.0,
		"hit_limit": hit_limit,
		"range_m": rng,
		"half_angle_deg": half_angle_deg,
		"explicit_target_vid": explicit_target_vid,
		"hit_vids": {},
	}
	_pending_melee_hits.append(entry)
	if sd <= 0.0:
		var main_a: ActorInstance = get_main_actor()
		if main_a != null and not main_a.is_dead:
			_tick_pending_melee_hits(main_a, 0.0)
	return entry


## Advances pending melee hit windows and returns victim VIDs that received CG_ATTACK(0, vid).
func tick_pending_melee_hits(delta: float) -> Array[int]:
	return _tick_pending_melee_hits(get_main_actor(), delta)


func _tick_pending_melee_hits(main_a: ActorInstance, delta: float) -> Array[int]:
	var sent_vids: Array[int] = []
	if _pending_melee_hits.is_empty():
		return sent_vids
	if main_a == null or not is_instance_valid(main_a) or main_a.is_dead:
		_pending_melee_hits.clear()
		return sent_vids

	var candidates: Array = _gather_melee_candidates()
	var attacker_pos: Vector3 = main_a.global_position if main_a.is_inside_tree() else main_a.position
	var fwd_dir: Vector3 = main_a.get_forward_dir()

	var i: int = _pending_melee_hits.size() - 1
	while i >= 0:
		var entry: Dictionary = _pending_melee_hits[i]
		var elapsed: float = float(entry.get("elapsed", 0.0)) + delta
		entry["elapsed"] = elapsed
		var start_d: float = float(entry.get("start_delay", 0.0))
		var end_d: float = float(entry.get("end_delay", start_d))
		var hit_limit: int = int(entry.get("hit_limit", 0))
		var max_hits: int = hit_limit if hit_limit > 0 else 32
		var hit_vids: Dictionary = entry.get("hit_vids", {}) as Dictionary

		if elapsed >= start_d and hit_vids.size() < max_hits:
			var rng: float = float(entry.get("range_m", MELEE_ATTACK_RANGE_M + 0.45))
			var half_ang: float = float(entry.get("half_angle_deg", 78.0))
			var hits: Array = _intersect_melee_arc(attacker_pos, fwd_dir, rng, half_ang, candidates)

			var exp_vid: int = int(entry.get("explicit_target_vid", 0))
			if exp_vid > 0:
				var exp_actor: ActorInstance = get_actor(exp_vid)
				if exp_actor != null and _is_melee_attackable(exp_actor) and not hits.has(exp_actor):
					var epos: Vector3 = exp_actor.global_position if exp_actor.is_inside_tree() else exp_actor.position
					if _flat_dist(attacker_pos, epos) <= rng + exp_actor.collision_radius + 0.6:
						hits.append(exp_actor)

			# CG_ATTACK's type byte is the skill vnum; 0 is a plain melee hit (input_main.cpp:1931).
			# Send for EVERY intersected victim in the arc, respecting HitLimitCount and deduping per swing.
			for v_obj in hits:
				if hit_vids.size() >= max_hits:
					break
				var victim: ActorInstance = v_obj as ActorInstance
				if victim == null or not is_instance_valid(victim) or victim.is_dead or victim.is_main:
					continue
				if not _is_melee_attackable(victim):
					continue
				if hit_vids.has(victim.vid):
					continue
				hit_vids[victim.vid] = true
				if NetClient != null:
					NetClient.send_attack(0, victim.vid)
				sent_vids.append(victim.vid)

		if elapsed >= end_d or hit_vids.size() >= max_hits:
			_pending_melee_hits.remove_at(i)
		i -= 1
	return sent_vids


func _is_melee_attackable(a: ActorInstance) -> bool:
	if a == null or not is_instance_valid(a) or a.is_main or a.is_dead:
		return false
	return a.actor_type == ActorInstance.TYPE_MONSTER or a.actor_type == ActorInstance.TYPE_STONE or _is_attackable_actor(a)


func _gather_melee_candidates() -> Array:
	var candidates: Array = []
	for vid_v in actors.keys():
		var a: ActorInstance = actors[vid_v]
		if _is_melee_attackable(a):
			candidates.append(a)
	return candidates


func _intersect_melee_arc(attacker_pos: Vector3, forward_dir: Vector3, range_m: float, half_angle_deg: float, candidates: Array) -> Array:
	if collision_world != null and is_instance_valid(collision_world):
		return collision_world.check_melee_arc(attacker_pos, forward_dir, range_m, half_angle_deg, candidates)
	return _check_melee_arc_fallback(attacker_pos, forward_dir, range_m, half_angle_deg, candidates)


static func _check_melee_arc_fallback(attacker_pos: Vector3, forward_dir: Vector3, range_m: float, half_angle_deg: float, candidates: Array) -> Array:
	var fwd := Vector2(forward_dir.x, forward_dir.z)
	if fwd.length_squared() < 1e-6:
		fwd = Vector2(0.0, 1.0)
	else:
		fwd = fwd.normalized()
	var cos_half: float = cos(deg_to_rad(clampf(half_angle_deg, 1.0, 180.0)))
	var scored: Array[Dictionary] = []
	for cand in candidates:
		var a: ActorInstance = cand as ActorInstance
		if a == null or not is_instance_valid(a) or a.is_dead:
			continue
		var cpos: Vector3 = a.global_position if a.is_inside_tree() else a.position
		if absf(cpos.y - attacker_pos.y) > 2.8:
			continue
		var delta_2d := Vector2(cpos.x - attacker_pos.x, cpos.z - attacker_pos.z)
		var dist: float = delta_2d.length()
		if dist > range_m + a.collision_radius:
			continue
		if dist > maxf(0.35, a.collision_radius * 0.8):
			var dir_2d: Vector2 = delta_2d / dist
			if dir_2d.dot(fwd) < cos_half:
				continue
		scored.append({"cand": a, "dist": dist})
	scored.sort_custom(func(x: Dictionary, y: Dictionary) -> bool: return float(x["dist"]) < float(y["dist"]))
	var res: Array = []
	for s_entry in scored:
		res.append(s_entry["cand"])
	return res


# GameLib/GameEventManager.cpp:15 CGameEventManager::ProcessEventScreenWaving
func _on_actor_motion_event(motion_event: Dictionary, actor: ActorInstance) -> void:
	if actor == null or not is_instance_valid(actor):
		return
	var etype: int = int(motion_event.get("event_type", 0))
	if etype == RaceManager.MOTION_EVENT_TYPE_SCREEN_WAVING:
		if camera_rig == null or not camera_rig.has_method(&"add_shake"):
			return
		var main_a: ActorInstance = get_main_actor()
		var range_cm: float = float(motion_event.get("affecting_range", 0))
		if range_cm > 0.0 and main_a != null and actor != main_a:
			var range_m: float = range_cm * 0.01
			var main_p: Vector3 = main_a.global_position if main_a.is_inside_tree() else main_a.position
			var act_p: Vector3 = actor.global_position if actor.is_inside_tree() else actor.position
			if main_p.distance_squared_to(act_p) > range_m * range_m:
				return
		var power: float = float(motion_event.get("power", 100))
		var dur: float = clampf(float(motion_event.get("duration", 0.2)), 0.05, 1.5)
		var shake_amt: float = clampf(power / 1000.0, 0.05, 0.45)
		camera_rig.call(&"add_shake", shake_amt, dur)
func _clear_pending_skill() -> void:
	_pending_skill_vnum = 0
	_pending_skill_target_vid = 0
	_pending_skill_dashed = false
	var main_a: ActorInstance = get_main_actor()
	if main_a != null:
		main_a.dash_speed_mult = 1.0


func _is_attackable_actor(a: ActorInstance) -> bool:
	if a == null or not is_instance_valid(a) or a.is_main or a.is_dead:
		return false
	if a.actor_type == ActorInstance.TYPE_MONSTER or a.actor_type == ActorInstance.TYPE_STONE:
		return true
	if a.is_pc and PlayerState and a.empire != 0 and PlayerState.empire != 0 and a.empire != PlayerState.empire:
		return true
	return false


func cast_skill(skill_vnum: int) -> void:
	if NetClient == null or NetClient.phase != NetClient.Phase.GAME:
		return
	var main_a: ActorInstance = get_main_actor()
	if main_a == null or main_a.is_dead or skill_vnum <= 0:
		return

	var is_online_cast: bool = (NetClient != null and NetClient.mode == NetClient.Mode.ONLINE_TCP)
	var already_dashing_same: bool = (_pending_skill_vnum == skill_vnum and _pending_skill_dashed)
	if is_online_cast and PlayerState and PlayerState.get_skill_level(skill_vnum) <= 0:
		var unlearned_name: String = SkillDB.get_skill_name(skill_vnum) if SkillDB else ("Skill #%d" % skill_vnum)
		PlayerState.push_chat(PlayerState.ChatType.INFO, "%s is not learned yet." % unlearned_name)
		return
	if PlayerState and not already_dashing_same:
		var rem_cd: float = PlayerState.get_skill_cooldown_remaining(skill_vnum)
		if rem_cd > 0.05:
			var sname: String = SkillDB.get_skill_name(skill_vnum) if SkillDB else ("Skill #%d" % skill_vnum)
			PlayerState.push_chat(PlayerState.ChatType.INFO, "%s is on cooldown (%.1fs)." % [sname, rem_cd])
			return
	if SkillDB and SkillDB.is_standing_skill(skill_vnum):
		_clear_pending_skill()
		_execute_skill_cast(main_a, skill_vnum, main_a.vid)
		return

	var target: ActorInstance = null
	if PlayerState and PlayerState.target_vid > 0:
		var cur_t: ActorInstance = get_actor(PlayerState.target_vid)
		if _is_attackable_actor(cur_t):
			target = cur_t
	if target == null:
		var nearest: ActorInstance = _find_nearest_enemy(main_a.global_position, 18.0)
		if nearest != null:
			target = nearest
			_select_target(nearest)

	if SkillDB and SkillDB.needs_target(skill_vnum):
		if target == null:
			if PlayerState:
				var need_name: String = SkillDB.get_skill_name(skill_vnum)
				PlayerState.push_chat(PlayerState.ChatType.INFO, "Select a target for %s." % need_name)
			return
		var cast_range: float = SkillDB.get_target_range_m(skill_vnum)
		var eff_dist: float = maxf(0.0, _flat_dist(main_a.global_position, target.global_position) - target.collision_radius * 0.5)
		if eff_dist >= cast_range:
			if SkillDB.is_charge_skill(skill_vnum) and not already_dashing_same:
				NetClient.send_use_skill(skill_vnum, main_a.vid)
				_pending_skill_dashed = true
				main_a.dash_speed_mult = 1.85
			elif not already_dashing_same:
				_pending_skill_dashed = false
				main_a.dash_speed_mult = 1.0
			_pending_skill_vnum = skill_vnum
			_pending_skill_target_vid = target.vid
			_pending_skill_range_m = maxf(1.25, cast_range - 0.10)
			_click_move_active = false
			_pending_npc_vid = 0
			_pending_pickup_vid = 0
			_auto_attack_vid = 0
			main_a.face_world_pos(target.global_position)
			return

	_clear_pending_skill()
	_execute_skill_cast(main_a, skill_vnum, target.vid if target != null else 0)


func _execute_skill_cast(main_a: ActorInstance, skill_vnum: int, target_vid: int) -> void:
	var t_actor: ActorInstance = get_actor(target_vid) if target_vid > 0 else null
	var tpos: Vector3 = main_a.global_position
	if t_actor != null:
		tpos = t_actor.global_position
		if not t_actor.is_main:
			main_a.face_world_pos(tpos)
	else:
		tpos = main_a.global_position + main_a.get_forward_dir() * 3.0

	var lvl: int = PlayerState.get_skill_level(skill_vnum) if PlayerState else 1
	var grade: int = SkillDB.get_skill_grade_from_level(lvl) if SkillDB else 1
	var is_online: bool = (NetClient != null and NetClient.mode == NetClient.Mode.ONLINE_TCP)

	if is_online:
		var motion_idx: int = SkillDB.get_motion_index(skill_vnum) if SkillDB else 1
		var func_skill: int = 0x80 | (motion_idx & 0x7F)
		NetClient.send_move(func_skill, clampi(grade, 1, 4), rad_to_deg(main_a.target_yaw), main_a.global_position)
		NetClient.send_use_skill(skill_vnum, target_vid)
		_was_moving = false

		main_a.play_skill(skill_vnum, grade)
		_last_skill_cast_vfx[main_a.vid] = {
			"vnum": skill_vnum,
			"time": Time.get_ticks_msec() * 0.001,
		}
		if effect_manager != null:
			effect_manager.spawn_skill_effect(
				skill_vnum, main_a.global_position, main_a.target_yaw,
				tpos, main_a, main_a.race, grade, race_manager
			)
		if camera_rig != null and camera_rig.has_method(&"add_shake"):
			camera_rig.call(&"add_shake", 0.22, 0.22)

		if PlayerState and SkillDB:
			PlayerState.start_skill_cooldown(skill_vnum, SkillDB.compute_skill_cooldown(skill_vnum))

		if SkillDB and not SkillDB.is_charge_skill(skill_vnum):
			var hit_time: float = 0.20
			if race_manager != null:
				var mdata: Dictionary = race_manager.resolve_pc_skill_motion_data(main_a.race, skill_vnum, grade)
				hit_time = clampf(float(mdata.get("hit_time", 0.20)), 0.05, 0.55)
			if SkillDB.is_shoot_skill(skill_vnum):
				_pending_skill_hits.append({
					"kind": "shoot",
					"skill_vnum": skill_vnum,
					"target_vid": target_vid,
					"delay": hit_time,
				})
			elif bool(SkillDB.get_skill(skill_vnum).get("is_attack", false)):
				_pending_skill_hits.append({
					"kind": "attack",
					"skill_vnum": skill_vnum,
					"target_vid": target_vid,
					"delay": hit_time,
				})
	else:
		NetClient.send_use_skill(skill_vnum, target_vid)

func _pickup_nearest_ground_item() -> void:
	var main_a: ActorInstance = get_main_actor()
	if main_a == null or ground_items.is_empty():
		return
	var best_vid: int = 0
	var best_d2: float = PICKUP_RANGE_M * PICKUP_RANGE_M
	for gvid_v in ground_items.keys():
		var g: Dictionary = ground_items[gvid_v]
		var gp: Vector3 = g.get("pos", Vector3.ZERO)
		var dx: float = gp.x - main_a.global_position.x
		var dz: float = gp.z - main_a.global_position.z
		var d2: float = dx * dx + dz * dz
		if d2 <= best_d2:
			best_d2 = d2
			best_vid = int(gvid_v)
	if best_vid > 0:
		pickup_ground_item(best_vid)


func _select_target(actor: ActorInstance) -> void:
	if actor == null:
		return
	NetClient.send_target(actor.vid)
	if PlayerState:
		var elem: int = PlayerState.target_element if PlayerState.target_vid == actor.vid else 0
		PlayerState.set_target(
			actor.vid, actor.actor_name, actor.level, actor.hp, actor.max_hp,
			actor.race, elem, actor.is_pc
		)


func _find_nearest_enemy(origin: Vector3, max_dist: float) -> ActorInstance:
	var best: ActorInstance = null
	var best_d2: float = max_dist * max_dist
	for vid_v in actors.keys():
		var a: ActorInstance = actors[vid_v]
		if not is_instance_valid(a) or a.is_main or a.is_dead:
			continue
		if a.actor_type != ActorInstance.TYPE_MONSTER and a.actor_type != ActorInstance.TYPE_STONE:
			continue
		var dx: float = a.global_position.x - origin.x
		var dz: float = a.global_position.z - origin.z
		var d2: float = dx * dx + dz * dz
		if d2 < best_d2:
			best_d2 = d2
			best = a
	return best


# ==============================================================================
# 3D Ground Item Builder & Camera Helpers
# ==============================================================================

func _build_ground_item_node(ground_vid: int, vnum: int) -> Node3D:
	var root := Node3D.new()
	root.name = "GroundItem_%d" % ground_vid

	var visual := Node3D.new()
	visual.name = "Visual"
	visual.position = Vector3(0.0, 0.28, 0.0)
	root.add_child(visual)

	var built_gr2: bool = false
	var mpath: String = ItemDB.get_item_model_path(vnum) if (ItemDB and vnum > 1) else ""
	if not mpath.is_empty():
		var b: Dictionary = Gr2ModelLoader.build_model_node(mpath, {}, 0.45)
		if bool(b.get("ok", false)):
			var mroot: Node3D = b["root"] as Node3D
			var bounds: AABB = b.get("bounds", AABB(Vector3(-0.2, 0.0, -0.2), Vector3(0.4, 0.4, 0.4)))
			var max_dim: float = maxf(0.25, maxf(bounds.size.x, maxf(bounds.size.y, bounds.size.z)))
			var fit_scale: float = clampf(0.55 / max_dim, 0.25, 1.4)
			mroot.scale = Vector3.ONE * fit_scale
			visual.add_child(mroot)
			built_gr2 = true

	if not built_gr2:
		var mi := MeshInstance3D.new()
		var mat := StandardMaterial3D.new()
		if vnum == 1:
			# Yang gold pouch / coin stack
			var cyl := CylinderMesh.new()
			cyl.top_radius = 0.16
			cyl.bottom_radius = 0.20
			cyl.height = 0.22
			mi.mesh = cyl
			mat.albedo_color = Color(1.0, 0.84, 0.24)
			mat.metallic = 0.78
			mat.roughness = 0.25
			mat.emission_enabled = true
			mat.emission = Color(0.85, 0.65, 0.12)
			mat.emission_energy_multiplier = 0.45
		else:
			# Ornate glowing loot chest / drop box
			var box := BoxMesh.new()
			box.size = Vector3(0.36, 0.26, 0.28)
			mi.mesh = box
			mat.albedo_color = Color(0.76, 0.54, 0.22)
			mat.metallic = 0.45
			mat.roughness = 0.35
			mat.emission_enabled = true
			mat.emission = Color(0.95, 0.78, 0.32)
			mat.emission_energy_multiplier = 0.4
		mi.material_override = mat
		visual.add_child(mi)

	# Glowing pulsing ground ring beneath the drop
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 0.28
	torus.outer_radius = 0.36
	ring.mesh = torus
	ring.scale = Vector3(1.0, 0.14, 1.0)
	ring.position = Vector3(0.0, 0.06, 0.0)
	var rmat := StandardMaterial3D.new()
	rmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	rmat.albedo_color = Color(1.0, 0.86, 0.34, 0.78) if vnum == 1 else Color(0.92, 0.82, 1.0, 0.75)
	ring.material_override = rmat
	root.add_child(ring)

	# Clickable pickup body on layer 4
	var body := StaticBody3D.new()
	body.collision_layer = 4
	body.collision_mask = 0
	body.set_meta(&"ground_vid", ground_vid)
	var cs := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.55
	cs.shape = sph
	cs.position = Vector3(0.0, 0.35, 0.0)
	body.add_child(cs)
	root.add_child(body)
	return root


func _get_active_camera() -> Camera3D:
	if camera_rig != null and camera_rig.has_method(&"get_camera"):
		return camera_rig.call(&"get_camera") as Camera3D
	var vp := get_viewport()
	return vp.get_camera_3d() if vp != null else null


func _camera_relative_dir(ix: float, iz: float) -> Vector3:
	var cam: Camera3D = _get_active_camera()
	var fwd := Vector3.FORWARD
	var right := Vector3.RIGHT
	if cam != null:
		fwd = -cam.global_transform.basis.z
		fwd.y = 0.0
		if fwd.length_squared() > 1e-4:
			fwd = fwd.normalized()
		else:
			fwd = Vector3.FORWARD
		right = cam.global_transform.basis.x
		right.y = 0.0
		if right.length_squared() > 1e-4:
			right = right.normalized()
		else:
			right = Vector3.RIGHT
	elif camera_rig != null and camera_rig.has_method(&"get_yaw_rad"):
		var yaw: float = float(camera_rig.call(&"get_yaw_rad"))
		fwd = Vector3(-sin(yaw), 0.0, -cos(yaw))
		right = Vector3(cos(yaw), 0.0, -sin(yaw))

	# iz = Input.get_axis(move_forward, move_backward): -1 = forward, +1 = backward
	var dir: Vector3 = right * ix - fwd * iz
	dir.y = 0.0
	return dir.normalized() if dir.length_squared() > 1e-5 else Vector3.ZERO


func _is_text_input_focused() -> bool:
	if game_hud != null and game_hud.has_method(&"is_text_input_focused"):
		if bool(game_hud.call(&"is_text_input_focused")):
			return true
	var vp := get_viewport()
	if vp != null:
		var focus: Control = vp.gui_get_focus_owner()
		if focus is LineEdit or focus is TextEdit:
			return true
	return false


static func _flat_dist(a: Vector3, b: Vector3) -> float:
	var dx: float = a.x - b.x
	var dz: float = a.z - b.z
	return sqrt(dx * dx + dz * dz)
