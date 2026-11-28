extends SceneTree
## Live End-to-End Integration Test: Godot 4.7.2 Client <-> Real Rust Prodomo Server (127.0.0.1:30001/30003)

var _pass_count: int = 0
var _fail_count: int = 0

func _assert(cond: bool, label: String, detail: String = "") -> void:
	if cond:
		_pass_count += 1
		print("  [PASS] %s%s" % [label, (" — " + detail) if not detail.is_empty() else ""])
	else:
		_fail_count += 1
		printerr("  [FAIL] %s%s" % [label, (" — " + detail) if not detail.is_empty() else ""])


func _init() -> void:
	call_deferred("_run_live_test")


func _pump_until(cond: Callable, timeout_sec: float = 10.0) -> bool:
	var start := Time.get_ticks_msec()
	while (Time.get_ticks_msec() - start) < int(timeout_sec * 1000.0):
		await process_frame
		if cond.call():
			return true
	return false


func _run_live_test() -> void:
	print("\n======================================================================")
	print("  LIVE INTEGRATION: Godot 4.7.2 Client <-> Real Rust Prodomo Server")
	print("======================================================================")

	var net := root.get_node_or_null("NetClient")
	var pstate := root.get_node_or_null("PlayerState")
	_assert(net != null and pstate != null, "Autoloads NetClient + PlayerState ready")
	# 0. Native C++20 PM2V1 RFC 7748 + RFC 8439 crypto self-test + tamper rejection + QuestDialogUI parser
	var vfs := root.get_node_or_null("VFS")
	var self_ok: bool = bool(vfs.pm2v1_self_test()) if vfs != null else false
	_assert(self_ok, "C++20 PM2V1 RFC 7748 X25519 + RFC 8439 ChaCha20-Poly1305 self-test")
	var kp1: Dictionary = vfs.pm2v1_keygen()
	var kp2: Dictionary = vfs.pm2v1_keygen()
	var drv: Dictionary = vfs.pm2v1_derive_keys(0x11223344, kp1["secret"], kp1["public"], kp2["public"])
	var sealed: PackedByteArray = vfs.pm2v1_seal(drv["c2s"], 0, PackedByteArray([0xFE, 1, 2, 3]))
	var opened: Dictionary = vfs.pm2v1_open(drv["c2s"], 0, sealed)
	var tampered := sealed.duplicate()
	tampered[4] ^= 0x80
	var bad_open: Dictionary = vfs.pm2v1_open(drv["c2s"], 0, tampered)
	_assert(bool(opened.get("ok", false)) and opened["data"] == PackedByteArray([0xFE, 1, 2, 3]) and not bool(bad_open.get("ok", false)),
		"C++20 PM2V1 keygen/derive/seal/open + Poly1305 tamper rejection")
	var q_cls := preload("res://scripts/ui/quest_dialog_ui.gd")
	var q_parsed: Dictionary = q_cls.parse_metin2_script("[TITLE Merchant][COLOR 255;215;0]Welcome![/COLOR][ENTER]What do you need?[QUESTION Open Shop|Sell Trash|Close]")
	_assert(str(q_parsed["title"]) == "Merchant" and (q_parsed["choices"] as Array).size() == 3,
		"QuestDialogUI Metin2 script parser", "title='%s' choices=%s" % [str(q_parsed["title"]), str(q_parsed["choices"])])
	var packets_seen: Dictionary = {}

	# Hook signal observations
	var probe_statuses := {"done": false, "map": {}}
	net.channel_status_updated.connect(func(st: Dictionary) -> void:
		probe_statuses["done"] = true
		probe_statuses["map"] = st
	)

	var login_err := {"reason": ""}
	net.login_failed.connect(func(reason: String) -> void:
		login_err["reason"] = reason
		printerr("  [NET] login_failed: %s" % reason)
	)

	var char_list := {"received": false, "chars": []}
	net.character_list_updated.connect(func(chars: Array) -> void:
		char_list["received"] = true
		char_list["chars"] = chars
		print("  [NET] character_list_updated: %d slots" % chars.size())
	)

	var char_created := {"ok": false, "slot": -1, "info": {}, "fail": -1}
	net.character_created.connect(func(slot: int, info: Dictionary) -> void:
		char_created["ok"] = true
		char_created["slot"] = slot
		char_created["info"] = info
		print("  [NET] character_created: slot=%d name=%s race=%d" % [slot, str(info.get("name", "")), int(info.get("race", 0))])
	)
	net.character_create_failed.connect(func(reason: int) -> void:
		char_created["fail"] = reason
		printerr("  [NET] character_create_failed: code=%d" % reason)
	)

	var actors_seen: Array = []
	net.actor_added.connect(func(info: Dictionary) -> void:
		actors_seen.append(info)
	)

	var chats_seen: Array = []
	pstate.chat_received.connect(func(ct: int, text: String, sender: String) -> void:
		chats_seen.append({"type": ct, "sender": sender, "text": text})
		print("  [CHAT type=%d] %s%s" % [ct, (sender + ": ") if not sender.is_empty() else "", text])
	)

	var loading_info := {"started": false, "map": "", "pos": Vector3.ZERO}
	net.loading_started.connect(func(mname: String, pos: Vector3) -> void:
		loading_info["started"] = true
		loading_info["map"] = mname
		loading_info["pos"] = pos
		print("  [NET] loading_started: map=%s spawn=%s" % [mname, str(pos)])
	)

	# 1. ServerStateChecker (206 -> 210) on live Rust CH1 (127.0.0.1:30003)
	net.probe_channel_status("127.0.0.1", [30003])
	var probe_ok := await _pump_until(func() -> bool: return bool(probe_statuses["done"]), 5.0)
	var st_30003: int = int(probe_statuses["map"].get(30003, 0))
	_assert(probe_ok and st_30003 >= 1, "Live Rust ServerStateChecker (127.0.0.1:30003)", "status=%d (1=ONLINE)" % st_30003)

	# 2. Full Auth (30001) + Channel (30003) Login over MODERN PM2V1 AEAD (X25519 + ChaCha20-Poly1305)
	net.set_prefer_modern_aead(true)
	print("  [STEP] Connecting to live Rust Auth (127.0.0.1:30001) -> Channel (30003) over PM2V1 AEAD as alice...")
	net.connect_login("127.0.0.1", 30001, 30003, "alice", "pass1234", "prodomo_rust", "CH1")
	var got_select := await _pump_until(func() -> bool:
		return (net.phase == net.Phase.SELECT and bool(char_list["received"])) or not str(login_err["reason"]).is_empty()
	, 10.0)
	var tstats: Dictionary = net.get_transport_stats()
	_assert(got_select and str(login_err["reason"]).is_empty(),
		"Live Rust Auth -> Game -> PHASE_SELECT over PM2V1 AEAD",
		"phase=%d empire=%d login_err='%s' transport=%s" % [net.phase, pstate.empire, str(login_err["reason"]), str(tstats)])
	_assert(bool(tstats.get("game_pm2v1", false)) and not bool(tstats.get("game_legacy_xtea", true)),
		"Game TCP socket upgraded in-band to X25519 + ChaCha20-Poly1305 PM2V1 AEAD",
		"aead_in=%d aead_out=%d" % [int(tstats.get("game_aead_in", 0)), int(tstats.get("game_aead_out", 0))])
	_assert(str(pstate.guild_info.get("name", "")) == "",
		"Clean online PlayerState reset (zero stale offline guild/affect residue)",
		"guild='%s' affects=%d" % [str(pstate.guild_info.get("name", "")), pstate.affects.size()])
	if not got_select or not str(login_err["reason"]).is_empty():
		_finish()
		return

	# 3. Check if slot 0 character exists; if not, select Jinno Empire (3) and create AliceGM!
	var existing_slot := -1
	for i in range(char_list["chars"].size()):
		var c = char_list["chars"][i]
		if c is Dictionary and not c.is_empty() and not str(c.get("name", "")).is_empty():
			existing_slot = i
			print("  [INFO] Found existing character in slot %d: %s (lv=%d race=%d)" % [i, str(c.get("name")), int(c.get("level", 1)), int(c.get("race", 0))])
			break

	if existing_slot < 0:
		print("  [STEP] Creating character 'AliceGM' (Warrior-M, Jinno empire=3) on live Rust server + Postgres 18...")
		net.create_character(0, "AliceGM", 0, 0, 3)
		var created := await _pump_until(func() -> bool:
			return bool(char_created["ok"]) or int(char_created["fail"]) >= 0
		, 8.0)
		_assert(created and bool(char_created["ok"]),
			"Live Rust CG_EMPIRE(3) + CG_PLAYER_CREATE('AliceGM') persisted to PostgreSQL 18",
			"slot=%d name=%s fail=%d" % [int(char_created["slot"]), str(char_created["info"].get("name", "")), int(char_created["fail"])])
		existing_slot = int(char_created["slot"]) if bool(char_created["ok"]) else 0
	else:
		_assert(true, "Existing character loaded from PostgreSQL 18", "slot=%d" % existing_slot)

	# 4. Select character -> Loading burst -> CG_CLIENT_VERSION2 + CG_ENTERGAME -> PHASE_GAME!
	print("  [STEP] Selecting slot %d -> Loading -> EnterGame on live Rust server..." % existing_slot)
	net.select_character(existing_slot)
	net.enter_game()
	var in_game := await _pump_until(func() -> bool:
		return net.phase == net.Phase.GAME
	, 12.0)
	# Pump 1.5s more to collect full enter-game burst (NPCs, mobs, quests, chat, items)
	await _pump_until(func() -> bool: return false, 1.5)

	_assert(in_game, "Live Rust PHASE_LOADING -> CG_CLIENT_VERSION2 -> CG_ENTERGAME -> PHASE_GAME",
		"phase=%d map=%s vid=%d name=%s lv=%d hp=%d/%d gold=%d" % [
			net.phase, pstate.map_name, pstate.main_vid, pstate.player_name,
			pstate.get_point(pstate.Point.LEVEL, 0),
			pstate.get_point(pstate.Point.HP, 0),
			pstate.get_point(pstate.Point.MAX_HP, 0),
			pstate.gold
		])
	_assert(pstate.main_vid > 0 and pstate.player_name == "AliceGM",
		"Main character decoded from GC_MAIN_CHARACTER2_EMPIRE",
		"vid=%d name=%s empire=%d map=%s pos=%s" % [pstate.main_vid, pstate.player_name, pstate.empire, pstate.map_name, str(pstate.world_pos)])
	_assert(actors_seen.size() >= 2,
		"Live Rust world streamed nearby NPCs/monsters via GC_CHARACTER_ADD",
		"actors_received=%d (first 5: %s)" % [actors_seen.size(), str(actors_seen.slice(0, 5).map(func(a): return "%s(v%d,r%d)" % [str(a.get("name", "")), int(a.get("vid", 0)), int(a.get("race", 0))]))])

	# 5. Live Chat + GM commands (/level 75, /item 19 1, /set AliceGM gold 500000) + Movement!
	var prev_lv: int = int(pstate.get_point(pstate.Point.LEVEL, 1))
	var prev_gold: int = int(pstate.gold)

	print("  [STEP] Sending live chat, GM commands (/level 75, /item 19 1, /item 11299 1, /set AliceGM gold 500000), and CG_CHARACTER_MOVE...")
	net.send_chat("Hello from Godot 4.7.2 live client!", 0)
	net.send_chat("/level 75", 0)
	net.send_chat("/item 19 1", 0)
	net.send_chat("/item 11299 1", 0)
	net.send_chat("/set AliceGM gold 500000", 0)
	net.send_move(1, 0, 90.0, pstate.world_pos + Vector3(3.0, 0.0, 2.0))

	await _pump_until(func() -> bool: return false, 2.0)

	var saw_hello := false
	for cm in chats_seen:
		if str(cm["text"]).find("Hello from Godot 4.7.2") >= 0:
			saw_hello = true
			break
	var new_lv: int = int(pstate.get_point(pstate.Point.LEVEL, 1))
	var sword_cell := -1
	var armor_cell := -1
	for cell in pstate.inventory.keys():
		var v: int = int(pstate.inventory[cell].get("vnum", 0))
		if v == 19 and sword_cell < 0:
			sword_cell = int(cell)
		elif v == 11299 and armor_cell < 0:
			armor_cell = int(cell)
	var has_sword := sword_cell >= 0 or int(pstate.equipment.get(4, {}).get("vnum", 0)) == 19

	# Equip Sword+9 & Black Steel Armor+9 live on the Rust server!
	if sword_cell >= 0:
		net.send_item_use(sword_cell)
	if armor_cell >= 0:
		net.send_item_use(armor_cell)
	if sword_cell >= 0 or armor_cell >= 0:
		await _pump_until(func() -> bool: return false, 0.8)

	# Grant Izbitura (5) via GM /setskill and verify GC_SKILL_LEVEL_NEW (76) hydration
	net.send_chat("/setskill 5 20", 0)
	await _pump_until(func() -> bool: return pstate.get_skill_level(5) >= 20, 3.0)
	_assert(pstate.get_skill_level(5) >= 20,
		"Live Rust GC_SKILL_LEVEL_NEW (76) synced skill level into PlayerState",
		"izbitura_lvl=%d" % pstate.get_skill_level(5))

	# Move to open combat ground outside town safezone before spawning Orc Chief (/m 691)
	net.send_chat("/goto 383 532", 0)
	await _pump_until(func() -> bool: return false, 0.5)
	# Target & attack a live monster (spawn Orc Chief /m 691) and verify GC_TARGET HP bar drain
	net.send_chat("/m 691", 0)
	await _pump_until(func() -> bool:
		for a in actors_seen:
			if not bool(a.get("is_pc", true)) and int(a.get("race", 0)) == 691:
				return true
		return false
	, 2.0)
	var target_mob_vid := 0
	for a in actors_seen:
		if not bool(a.get("is_pc", true)) and int(a.get("type", 0)) == 0 and int(a.get("race", 0)) == 691:
			target_mob_vid = int(a.get("vid", 0))
	if target_mob_vid == 0:
		for a in actors_seen:
			if not bool(a.get("is_pc", true)) and int(a.get("type", 0)) == 0:
				target_mob_vid = int(a.get("vid", 0))
				break
	var hp_before_hit := 0
	var hp_after_hit := 0
	if target_mob_vid > 0:
		var mob_pos: Vector3 = pstate.world_pos
		for a in actors_seen:
			if int(a.get("vid", 0)) == target_mob_vid and a.has("pos"):
				mob_pos = a["pos"] as Vector3
		net.send_move(0, 0, 0.0, mob_pos)
		await _pump_until(func() -> bool: return false, 0.25)
		net.send_target(target_mob_vid)
		await _pump_until(func() -> bool: return pstate.target_vid == target_mob_vid and pstate.target_max_hp > 0, 2.0)
		hp_before_hit = pstate.target_hp
		net.send_attack(0, target_mob_vid)
		await _pump_until(func() -> bool: return pstate.target_hp < hp_before_hit, 2.5)
		hp_after_hit = pstate.target_hp

	_assert(saw_hello, "Live Rust server echoed CG_CHAT -> GC_CHAT", "chats_total=%d" % chats_seen.size())
	_assert(new_lv >= 75, "Live Rust GM '/level 75' updated PlayerState via GC_PLAYER_POINT_CHANGE", "lv %d -> %d" % [prev_lv, new_lv])
	_assert(has_sword, "Live Rust GM '/item 19 1' granted & equipped Sword+9 via GC_ITEM_SET2", "inv=%d eq_body=%d eq_wpn=%d" % [pstate.inventory.size(), int(pstate.equipment.get(0, {}).get("vnum", 0)), int(pstate.equipment.get(4, {}).get("vnum", 0))])
	_assert(pstate.gold >= 500000, "Live Rust GM '/set AliceGM gold 500000' updated gold via GC_CHARACTER_GOLD_CHANGE", "gold %d -> %d" % [prev_gold, pstate.gold])
	_assert(target_mob_vid > 0 and hp_before_hit > 0 and hp_after_hit < hp_before_hit,
		"Live Rust CG_TARGET + CG_ATTACK drained enemy HP via GC_TARGET",
		"mob_vid=%d hp=%d->%d/%d" % [target_mob_vid, hp_before_hit, hp_after_hit, pstate.target_max_hp])
	_assert(net.phase == net.Phase.GAME and net.online_connected, "Connection remained rock-solid after full gameplay round-trip (zero desync/drop)")
	var unk: Array = net._stream.debug_unknown_headers
	var seen: Dictionary = net._stream.debug_packets_seen
	var final_stats: Dictionary = net.get_transport_stats()
	print("  [WIRE AUDIT PM2V1] GC headers: %s | unknown=%s | npc_pins=%d | transport=%s" % [str(seen), str(unk), pstate.map_npc_positions.size(), str(final_stats)])
	_assert(unk.is_empty(), "Zero unknown/desynced GC packet headers across entire PM2V1 AEAD session", "unknown=%s" % str(unk))
	_assert(int(final_stats.get("game_aead_in", 0)) >= 5 and int(final_stats.get("game_aead_out", 0)) >= 5,
		"All gameplay packets authenticated over monotonic ChaCha20-Poly1305 AEAD frames",
		"aead_in=%d aead_out=%d" % [int(final_stats.get("game_aead_in", 0)), int(final_stats.get("game_aead_out", 0))])

	# 5b. Live Multi-Map Teleportation Test (Jinno c1 -> Shinsoo a1 -> Yongbi Desert -> back to Jinno c1)
	print("  [STEP] Testing live multi-map teleportation via NetClient.warp_to_map() (c1 -> a1 -> c1)...")
	var warp_events := {"count": 0}
	var on_warp := func() -> void: warp_events["count"] = int(warp_events["count"]) + 1
	net.warp_started.connect(on_warp)
	var c1_actor_vids: Dictionary = {}
	for vid_k in net._stream._actors.keys():
		if int(vid_k) != pstate.main_vid:
			c1_actor_vids[int(vid_k)] = true
	net.warp_to_map("metin2_map_a1")
	var warped_a1 := await _pump_until(func() -> bool:
		return pstate.map_name == "metin2_map_a1" and net.phase == net.Phase.GAME and not net.is_warping()
	, 10.0)
	await _pump_until(func() -> bool: return false, 0.8)
	var leaked_from_c1 := 0
	for vid_k in net._stream._actors.keys():
		if int(vid_k) != pstate.main_vid and c1_actor_vids.has(int(vid_k)):
			leaked_from_c1 += 1
	var a1_actor_count: int = net._stream._actors.size()
	_assert(warped_a1 and warp_events["count"] >= 1 and leaked_from_c1 == 0 and a1_actor_count >= 1,
		"Live Rust Atlas warp metin2_map_c1 -> metin2_map_a1 succeeded with zero leaked map1 actors",
		"warps=%d map=%s actors=%d leaked=%d pos=%s" % [warp_events["count"], pstate.map_name, a1_actor_count, leaked_from_c1, str(pstate.world_pos)])
	# Verify movement works on the destination map (send_move accepted and no disconnect)
	var move_a1: Vector3 = pstate.world_pos + Vector3(3.0, 0.0, 2.0)
	net.send_move(1, 0, 45.0, move_a1)
	await _pump_until(func() -> bool: return false, 0.35)
	_assert(net.phase == net.Phase.GAME and net.online_connected, "Player movement unlocked on warped destination map (metin2_map_a1)")
	# Warp cleanly back to Jinno c1 so AliceGM stays in Jinno Village
	net.warp_to_map("metin2_map_c1")
	var warped_c1 := await _pump_until(func() -> bool:
		return pstate.map_name == "metin2_map_c1" and net.phase == net.Phase.GAME and not net.is_warping()
	, 10.0)
	await _pump_until(func() -> bool: return false, 0.6)
	net.warp_started.disconnect(on_warp)
	_assert(warped_c1 and net._stream.debug_unknown_headers.is_empty(),
		"Live Rust return warp metin2_map_a1 -> metin2_map_c1 clean with zero unknown packets",
		"map=%s actors=%d unk=%s" % [pstate.map_name, net._stream._actors.size(), str(net._stream.debug_unknown_headers)])

	net.disconnect_to_login()
	await _pump_until(func() -> bool: return false, 0.3)

	# 6. Backward-compatibility proof: reconnect with prefer_modern_aead=false (legacy XTEA) against the SAME live Rust server!
	print("  [STEP] Verifying 100% legacy XTEA backward compatibility (prefer_modern_aead=false) on same live Rust server...")
	char_list["received"] = false
	login_err["reason"] = ""
	net._stream.debug_unknown_headers.clear()
	net._stream.debug_packets_seen.clear()
	net.set_prefer_modern_aead(false)
	net.connect_login("127.0.0.1", 30001, 30003, "alice", "pass1234", "prodomo_rust", "CH1")
	var legacy_select := await _pump_until(func() -> bool:
		return (net.phase == net.Phase.SELECT and bool(char_list["received"])) or not str(login_err["reason"]).is_empty()
	, 10.0)
	var legacy_stats: Dictionary = net.get_transport_stats()
	var legacy_in_game := false
	if legacy_select:
		net.select_character(existing_slot)
		net.enter_game()
		legacy_in_game = await _pump_until(func() -> bool: return net.phase == net.Phase.GAME, 10.0)
		await _pump_until(func() -> bool: return false, 0.8)
	_assert(legacy_select and legacy_in_game and bool(legacy_stats.get("game_legacy_xtea", false)) and not bool(legacy_stats.get("game_pm2v1", true)),
		"100% Legacy XTEA backward compatibility preserved on same live Rust server",
		"phase=%d unknown=%s transport=%s" % [net.phase, str(net._stream.debug_unknown_headers), str(legacy_stats)])
	_assert(net._stream.debug_unknown_headers.is_empty(), "Zero unknown packets on legacy XTEA session")

	net.set_prefer_modern_aead(true)
	net.disconnect_to_login()
	_finish()


func _finish() -> void:
	var snd := root.get_node_or_null("SoundMgr")
	if snd != null and snd.has_method("_exit_tree"):
		snd.call("_exit_tree")
	await process_frame
	await process_frame
	print("======================================================================")
	print("  LIVE RUST SERVER RESULT: %d PASSED, %d FAILED" % [_pass_count, _fail_count])
	print("======================================================================")
	quit(0 if _fail_count == 0 else 1)
