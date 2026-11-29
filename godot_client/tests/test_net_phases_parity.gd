extends SceneTree
## Headless parity tests for the non-game network phases (HandShake, Login, Select, Loading)
## and their remaining send/recv paths in CPythonNetworkStream.
##
## Closes all remaining non-game rows in docs/parity/client/net-recv.md and
## docs/parity/client/net-send.md.
##
## Run: Godot --headless --path godot_client --script res://tests/test_net_phases_parity.gd

var _failures := 0


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  [PASS] %s" % label)
	else:
		_failures += 1
		printerr("  [FAIL] %s" % label)


func _run() -> void:
	CPythonNetworkStream.s_cbPostQuitMessage = func(_code: int) -> void: pass
	for m: Dictionary in get_script().get_script_method_list():
		var n := String(m["name"])
		if n.begins_with("_test_"):
			print("== %s" % n.substr(6))
			_reset()
			call(n)
	_reset()
	CPythonNetworkStream.s_cbPostQuitMessage = Callable()
	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


func _reset() -> void:
	CPythonNetworkStream.s_kInstanceDoubles.clear()
	CPythonNetworkStream.s_kMissingCalls.clear()
	if CPythonNetworkStream.ms_singleton != null:
		CPythonNetworkStream.ms_singleton.Disconnect()
	CPythonNetworkStream.ms_singleton = null


func _make(methods: Array, returns: Dictionary = {}) -> Object:
	var src := "extends RefCounted\nvar calls: Array = []\nvar returns: Dictionary = {}\n"
	for m: String in methods:
		src += "func %s(...args: Array) -> Variant:\n\tcalls.append([\"%s\", args])\n" % [m, m]
		src += "\treturn returns.get(\"%s\")\n" % m
	var script := GDScript.new()
	script.source_code = src
	if script.reload() != OK:
		_check(false, "double script compiles for %s" % str(methods))
		return null
	var obj: Object = script.new()
	obj.set("returns", returns)
	return obj


func _double(cls: String, methods: Array, returns: Dictionary = {}) -> Object:
	var obj := _make(methods, returns)
	CPythonNetworkStream.s_kInstanceDoubles[cls] = obj
	return obj


func _stream() -> CPythonNetworkStream:
	var s := CPythonNetworkStream.Instance()
	s.SetRecvBufferSize(256 * 1024)
	s.SetSendBufferSize(64 * 1024)
	s.ClearRecvBuffer()
	s.SetSecurityMode(false, PackedByteArray())
	s.m_sendBufInputPos = 0
	s.m_sendBufOutputPos = 0
	return s


static func _sent(s: CNetworkStream) -> PackedByteArray:
	return s.m_sendBuf.slice(s.m_sendBufOutputPos, s.m_sendBufInputPos)


static func _clear_send(s: CNetworkStream) -> void:
	s.m_sendBufInputPos = 0
	s.m_sendBufOutputPos = 0


static func _calls(dbl: Object, name: String) -> Array:
	var out: Array = []
	if dbl == null:
		return out
	for c: Array in dbl.get("calls"):
		if c[0] == name:
			out.append(c[1])
	return out


func _hybrid_sdb(payload: PackedByteArray) -> PackedByteArray:
	var fixed := Packet.SizeOf("TPacketGCHybridSDB")
	var total := fixed + payload.size()
	var buf := Packet.Encode("TPacketGCHybridSDB", {
		"bHeader": Packet.HEADER_GC_HYBRIDCRYPT_SDB,
		"wDynamicPacketSize": total,
		"iKeyStreamLen": payload.size(),
	})
	buf.append_array(payload)
	return buf


func _test_handshake_phase_recv() -> void:
	var timer := _double("CTimer", ["SetBaseTime"])
	var pack_mgr := _double("CEterPackManager", ["RetrieveHybridCryptPackSDB"])
	var s := _stream()
	s.m_strPhase = "HandShake"

	# recv.handshake.bindudp
	var bindudp := Packet.Encode("TPacketGCBindUDP", {
		"header": Packet.HEADER_GC_BINDUDP,
		"addr": 0x0100007F,
		"port": 13001,
	})
	s._RecvBufAppend(bindudp)
	s.HandShakePhase()
	_check(s.GetRecvBufferSize() == 0, "HandShakePhase consumes HEADER_GC_BINDUDP")

	# recv.handshake.handshake (legacy path with PM2V1 disabled)
	var prev_pm2v1 := CNetworkStream.s_bPM2V1Enabled
	CNetworkStream.s_bPM2V1Enabled = false
	_clear_send(s)
	var hs := Packet.Encode("TPacketGCHandshake", {
		"header": Packet.HEADER_GC_HANDSHAKE,
		"dwHandshake": 0x11223344,
		"dwTime": 1000,
		"lDelta": 25,
	})
	s._RecvBufAppend(hs)
	s.HandShakePhase()
	CNetworkStream.s_bPM2V1Enabled = prev_pm2v1
	_check(s.GetRecvBufferSize() == 0, "HandShakePhase consumes HEADER_GC_HANDSHAKE")
	_check(_calls(timer, "SetBaseTime").size() == 1, "HandShakePhase calls CTimer.SetBaseTime")
	_check(_sent(s).size() == Packet.SizeOf("TPacketGCHandshake"), "HandShakePhase echoes handshake")
	_clear_send(s)
	s._RecvBufAppend(Packet.Encode("TPacketGCPing", {"header": Packet.HEADER_GC_PING}))
	s.HandShakePhase()
	_check(s.GetRecvBufferSize() == 0, "HandShakePhase consumes HEADER_GC_PING")
	_check(_sent(s).size() >= 1 and _sent(s)[0] == Packet.HEADER_CG_PONG, "HandShakePhase replies CG_PONG")

	# recv.handshake.hybridcrypt_sdb
	var payload := PackedByteArray([0x10, 0x20, 0x30, 0x40])
	s._RecvBufAppend(_hybrid_sdb(payload))
	s.HandShakePhase()
	_check(s.GetRecvBufferSize() == 0, "HandShakePhase consumes HEADER_GC_HYBRIDCRYPT_SDB")
	var sdb_calls := _calls(pack_mgr, "RetrieveHybridCryptPackSDB")
	_check(sdb_calls.size() == 1 and sdb_calls[0][0] == payload, "HandShakePhase forwards SDB stream")


func _test_login_phase_recv_and_send() -> void:
	var pack_mgr := _double("CEterPackManager", ["RetrieveHybridCryptPackSDB"])
	var s := _stream()
	s.m_strPhase = "Login"
	var login_wnd := _make(["OnLoginFailure", "SameLogin_SetLoginPhase"])
	s.m_apoPhaseWnd[CPythonNetworkStream.PHASE_WINDOW_LOGIN] = login_wnd

	# recv.login.empire
	s._RecvBufAppend(Packet.Encode("TPacketGCEmpire", {
		"bHeader": Packet.HEADER_GC_EMPIRE,
		"bEmpire": 2,
	}))
	s.LoginPhase()
	_check(s.GetRecvBufferSize() == 0 and s.GetEmpireID() == 2, "LoginPhase consumes HEADER_GC_EMPIRE")

	# recv.login.login_key
	s._RecvBufAppend(Packet.Encode("TPacketGCLoginKey", {
		"bHeader": Packet.HEADER_GC_LOGIN_KEY,
		"dwLoginKey": 0xCAFEBABE,
	}))
	s.LoginPhase()
	_check(s.GetRecvBufferSize() == 0 and s.m_dwLoginKey == 0xCAFEBABE, "LoginPhase consumes HEADER_GC_LOGIN_KEY")

	# recv.login.login_failure
	s._RecvBufAppend(Packet.Encode("TPacketGCLoginFailure", {
		"header": Packet.HEADER_GC_LOGIN_FAILURE,
		"szStatus": Packet.CBytes("WRONGPWD"),
	}))
	s.LoginPhase()
	_check(s.GetRecvBufferSize() == 0, "LoginPhase consumes HEADER_GC_LOGIN_FAILURE")
	_check(_calls(login_wnd, "OnLoginFailure").size() == 1, "LoginPhase notifies OnLoginFailure")

	# recv.login.login_success3
	var p3 := Packet.Encode("TPacketGCLoginSuccess3", {
		"header": Packet.HEADER_GC_LOGIN_SUCCESS3,
		"akSimplePlayerInformation": [],
		"guild_id": [0, 0, 0, 0],
		"guild_name": [],
		"handle": 101,
		"random_key": 202,
	})
	s._RecvBufAppend(p3)
	s.LoginPhase()
	_check(s.GetRecvBufferSize() == 0, "LoginPhase consumes HEADER_GC_LOGIN_SUCCESS3")

	# recv.login.login_success4
	var p4 := Packet.Encode("TPacketGCLoginSuccess4", {
		"header": Packet.HEADER_GC_LOGIN_SUCCESS4,
		"akSimplePlayerInformation": [],
		"guild_id": [0, 0, 0, 0, 0],
		"guild_name": [],
		"handle": 303,
		"random_key": 404,
	})
	s._RecvBufAppend(p4)
	s.LoginPhase()
	_check(s.GetRecvBufferSize() == 0, "LoginPhase consumes HEADER_GC_LOGIN_SUCCESS4")

	# recv.login.ping
	_clear_send(s)
	s._RecvBufAppend(Packet.Encode("TPacketGCPing", {"header": Packet.HEADER_GC_PING}))
	s.LoginPhase()
	_check(s.GetRecvBufferSize() == 0 and _sent(s)[0] == Packet.HEADER_CG_PONG, "LoginPhase consumes HEADER_GC_PING")

	# recv.login.hybridcrypt_sdb
	s._RecvBufAppend(_hybrid_sdb(PackedByteArray([1, 2, 3])))
	s.LoginPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(pack_mgr, "RetrieveHybridCryptPackSDB").size() == 1,
		"LoginPhase consumes HEADER_GC_HYBRIDCRYPT_SDB")

	# send.SendDirectEnterPacket
	_clear_send(s)
	var ok_direct := s.SendDirectEnterPacket("alice", "pw", 1)
	var sent_direct := _sent(s)
	_check(ok_direct and sent_direct.size() == Packet.SizeOf("TPacketCGDirectEnter") and sent_direct[0] == Packet.HEADER_CG_DIRECT_ENTER,
		"SendDirectEnterPacket emits TPacketCGDirectEnter")


func _test_select_phase_recv() -> void:
	var pack_mgr := _double("CEterPackManager", ["RetrieveHybridCryptPackSDB"])
	var s := _stream()
	s.m_strPhase = "Select"
	var select_wnd := _make(["OnCreateFailure", "OnDeleteFailure", "OnChangeName", "Refresh"])
	var create_wnd := _make(["OnCreateSuccess", "OnCreateFailure"])
	s.m_apoPhaseWnd[CPythonNetworkStream.PHASE_WINDOW_SELECT] = select_wnd
	s.m_apoPhaseWnd[CPythonNetworkStream.PHASE_WINDOW_CREATE] = create_wnd

	# recv.select.empire
	s._RecvBufAppend(Packet.Encode("TPacketGCEmpire", {"bHeader": Packet.HEADER_GC_EMPIRE, "bEmpire": 3}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0 and s.GetEmpireID() == 3, "SelectPhase consumes HEADER_GC_EMPIRE")

	# recv.select.login_success3 & login_success4
	s._RecvBufAppend(Packet.Encode("TPacketGCLoginSuccess3", {
		"header": Packet.HEADER_GC_LOGIN_SUCCESS3,
		"akSimplePlayerInformation": [], "guild_id": [], "guild_name": [], "handle": 1, "random_key": 2,
	}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0, "SelectPhase consumes HEADER_GC_LOGIN_SUCCESS3")

	s._RecvBufAppend(Packet.Encode("TPacketGCLoginSuccess4", {
		"header": Packet.HEADER_GC_LOGIN_SUCCESS4,
		"akSimplePlayerInformation": [], "guild_id": [], "guild_name": [], "handle": 3, "random_key": 4,
	}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0, "SelectPhase consumes HEADER_GC_LOGIN_SUCCESS4")

	# recv.select.player_create_success
	s._RecvBufAppend(Packet.Encode("TPacketGCPlayerCreateSuccess", {
		"header": Packet.HEADER_GC_PLAYER_CREATE_SUCCESS,
		"bAccountCharacterSlot": 0,
		"kSimplePlayerInfomation": {"dwID": 77, "szName": Packet.CBytes("Hero"), "byJob": 0, "byLevel": 1},
	}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(create_wnd, "OnCreateSuccess").size() == 1,
		"SelectPhase consumes HEADER_GC_PLAYER_CREATE_SUCCESS")

	# recv.select.player_create_failure
	s._RecvBufAppend(Packet.Encode("TPacketGCCreateFailure", {
		"header": Packet.HEADER_GC_PLAYER_CREATE_FAILURE,
		"bType": 1,
	}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(create_wnd, "OnCreateFailure").size() == 1,
		"SelectPhase consumes HEADER_GC_PLAYER_CREATE_FAILURE")

	# recv.select.player_delete_wrong_social_id
	s._RecvBufAppend(Packet.Encode("TPacketGCBlank", {"header": Packet.HEADER_GC_PLAYER_DELETE_WRONG_SOCIAL_ID}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(select_wnd, "OnDeleteFailure").size() == 1,
		"SelectPhase consumes HEADER_GC_PLAYER_DELETE_WRONG_SOCIAL_ID")

	# recv.select.change_name
	s._RecvBufAppend(Packet.Encode("TPacketGCChangeName", {
		"header": Packet.HEADER_GC_CHANGE_NAME,
		"pid": 77,
		"name": Packet.CBytes("Renamed"),
	}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(select_wnd, "OnChangeName").size() == 1,
		"SelectPhase consumes HEADER_GC_CHANGE_NAME")

	# recv.select.handshake_ok
	s._RecvBufAppend(Packet.Encode("TPacketGCBlank", {"header": Packet.HEADER_GC_HANDSHAKE_OK}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0, "SelectPhase consumes HEADER_GC_HANDSHAKE_OK")

	# recv.select.hybridcrypt_sdb
	s._RecvBufAppend(_hybrid_sdb(PackedByteArray([9, 8])))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(pack_mgr, "RetrieveHybridCryptPackSDB").size() == 1,
		"SelectPhase consumes HEADER_GC_HYBRIDCRYPT_SDB")

	# recv.select.character_gold_change & player_point_change
	s._RecvBufAppend(Packet.Encode("TPacketGCGoldChange", {
		"header": Packet.HEADER_GC_CHARACTER_GOLD_CHANGE,
		"dwVID": 1, "amount": 10, "value": 100,
	}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0, "SelectPhase consumes HEADER_GC_CHARACTER_GOLD_CHANGE")

	s._RecvBufAppend(Packet.Encode("TPacketGCPointChange", {
		"header": Packet.HEADER_GC_PLAYER_POINT_CHANGE,
		"dwVID": 1, "Type": 1, "amount": 1, "value": 2,
	}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0, "SelectPhase consumes HEADER_GC_PLAYER_POINT_CHANGE")

	# recv.select.ping
	_clear_send(s)
	s._RecvBufAppend(Packet.Encode("TPacketGCPing", {"header": Packet.HEADER_GC_PING}))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0 and _sent(s)[0] == Packet.HEADER_CG_PONG, "SelectPhase consumes HEADER_GC_PING")


func _test_loading_phase_recv_and_send() -> void:
	var player_dbl := _double("CPythonPlayer", [
		"SetName", "SetMainCharacterIndex", "SetStatus", "SetGold", "SetItemData",
		"AddQuickSlot", "SetSkill", "NEW_Stop",
	], {"GetMainCharacterIndex": 500, "GetStatus": 0})
	var bg_dbl := _double("CPythonBackground", ["Warp", "RegisterMapName", "GlobalPositionToMapInfo", "SetXMasTree"])
	var snd_dbl := _double("CSoundManager", ["FadeOutAllMusic", "FadeInMusic"])
	var pack_mgr := _double("CEterPackManager", ["RetrieveHybridCryptPackSDB"])
	var actor_mgr := _double("CNetworkActorManager", ["UpdateActor", "MoveActor", "AppendActor"])
	var chrmgr_dbl := _double("CPythonCharacterManager", ["GetInstancePtr", "GetMainInstancePtr"])
	var s := _stream()
	s.m_strPhase = "Loading"
	var game_wnd := _make(["RefreshStatus", "RefreshInventory", "RefreshCharacter", "BINARY_Update_Job"])
	s.m_apoPhaseWnd[CPythonNetworkStream.PHASE_WINDOW_GAME] = game_wnd

	# recv.loading.main_character
	s._RecvBufAppend(Packet.Encode("TPacketGCMainCharacter", {
		"header": Packet.HEADER_GC_MAIN_CHARACTER,
		"dwVID": 500, "wRaceNum": 0, "szName": Packet.CBytes("Knight"),
		"lX": 409600, "lY": 896000, "lZ": 0, "bySkillGroup": 1,
	}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and s.m_dwMainActorVID == 500, "LoadingPhase consumes HEADER_GC_MAIN_CHARACTER")

	# recv.loading.main_character2_empire
	s._RecvBufAppend(Packet.Encode("TPacketGCMainCharacter2_EMPIRE", {
		"header": Packet.HEADER_GC_MAIN_CHARACTER2_EMPIRE,
		"dwVID": 501, "wRaceNum": 1, "szName": Packet.CBytes("Assassin"),
		"lX": 409600, "lY": 896000, "lZ": 0, "byEmpire": 2, "bySkillGroup": 2,
	}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and s.m_dwMainActorEmpire == 2,
		"LoadingPhase consumes HEADER_GC_MAIN_CHARACTER2_EMPIRE")

	# recv.loading.main_character3_bgm
	s._RecvBufAppend(Packet.Encode("TPacketGCMainCharacter3_BGM", {
		"header": Packet.HEADER_GC_MAIN_CHARACTER3_BGM,
		"dwVID": 502, "wRaceNum": 2, "szUserName": Packet.CBytes("Sura"),
		"szBGMName": Packet.CBytes("bgm/town.mp3"), "fBGMVol": 0.5,
		"lX": 409600, "lY": 896000, "lZ": 0, "byEmpire": 1, "bySkillGroup": 1,
	}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and s.m_dwMainActorVID == 502,
		"LoadingPhase consumes HEADER_GC_MAIN_CHARACTER3_BGM")

	# recv.loading.main_character4_bgm_vol
	s._RecvBufAppend(Packet.Encode("TPacketGCMainCharacter4_BGM_VOL", {
		"header": Packet.HEADER_GC_MAIN_CHARACTER4_BGM_VOL,
		"dwVID": 503, "wRaceNum": 3, "szUserName": Packet.CBytes("Shaman"),
		"szBGMName": Packet.CBytes("bgm/town.mp3"), "fBGMVol": 0.8,
		"lX": 409600, "lY": 896000, "lZ": 0, "byEmpire": 3, "bySkillGroup": 2,
	}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and s.m_dwMainActorVID == 503,
		"LoadingPhase consumes HEADER_GC_MAIN_CHARACTER4_BGM_VOL")

	# recv.loading.character_update
	s._RecvBufAppend(Packet.Encode("TPacketGCCharacterUpdate", {
		"header": Packet.HEADER_GC_CHARACTER_UPDATE,
		"dwVID": 503, "awPart": [10, 0, 0, 0, 0, 0, 0], "bMovingSpeed": 100, "bAttackSpeed": 100,
		"bStateFlag": 0, "dwAffectFlag": [0, 0], "dwGuildID": 0, "sAlignment": 0,
		"bPKMode": 0, "dwMountVnum": 0, "dwLevel": 5, "dwConquerorLevel": 0,
		"bGuildLeader": 0, "bLanguage": 0,
	}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(actor_mgr, "UpdateActor").size() >= 1,
		"LoadingPhase consumes HEADER_GC_CHARACTER_UPDATE")

	# recv.loading.player_points
	var pts: Array = []
	pts.resize(255)
	pts.fill(0)
	pts[1] = 42
	s._RecvBufAppend(Packet.Encode("TPacketGCPoints", {
		"header": Packet.HEADER_GC_PLAYER_POINTS,
		"points": pts,
	}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(player_dbl, "SetStatus").size() > 0,
		"LoadingPhase consumes HEADER_GC_PLAYER_POINTS")

	# recv.loading.player_point_change
	s._RecvBufAppend(Packet.Encode("TPacketGCPointChange", {
		"header": Packet.HEADER_GC_PLAYER_POINT_CHANGE,
		"dwVID": 503, "Type": 1, "amount": 1, "value": 43,
	}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0, "LoadingPhase consumes HEADER_GC_PLAYER_POINT_CHANGE")

	# recv.loading.character_gold_change
	s._RecvBufAppend(Packet.Encode("TPacketGCGoldChange", {
		"header": Packet.HEADER_GC_CHARACTER_GOLD_CHANGE,
		"dwVID": 503, "amount": 50, "value": 550,
	}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0, "LoadingPhase consumes HEADER_GC_CHARACTER_GOLD_CHANGE")

	# recv.loading.item_set
	s._RecvBufAppend(Packet.Encode("TPacketGCItemSet", {
		"header": Packet.HEADER_GC_ITEM_SET,
		"Cell": {"window_type": 1, "cell": 0},
		"vnum": 19, "count": 1, "flags": 0, "anti_flags": 0, "highlight": 0,
		"alSockets": [0, 0, 0, 0, 0, 0],
		"aAttr": [],
		"transmutation": 0,
	}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(player_dbl, "SetItemData").size() >= 1,
		"LoadingPhase consumes HEADER_GC_ITEM_SET")

	# recv.loading.quickslot_add
	s._RecvBufAppend(Packet.Encode("TPacketGCQuickSlotAdd", {
		"header": Packet.HEADER_GC_QUICKSLOT_ADD,
		"pos": 0,
		"slot": {"Type": 1, "Position": 0},
	}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(player_dbl, "AddQuickSlot").size() >= 1,
		"LoadingPhase consumes HEADER_GC_QUICKSLOT_ADD")

	# recv.loading.ping
	_clear_send(s)
	s._RecvBufAppend(Packet.Encode("TPacketGCPing", {"header": Packet.HEADER_GC_PING}))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and _sent(s)[0] == Packet.HEADER_CG_PONG, "LoadingPhase consumes HEADER_GC_PING")

	# recv.loading.hybridcrypt_sdb
	s._RecvBufAppend(_hybrid_sdb(PackedByteArray([7, 7, 7])))
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and _calls(pack_mgr, "RetrieveHybridCryptPackSDB").size() == 1,
		"LoadingPhase consumes HEADER_GC_HYBRIDCRYPT_SDB")

	# send.SendEnterGame
	_clear_send(s)
	var ok_enter := s.SendEnterGame()
	var sent_enter := _sent(s)
	_check(ok_enter and sent_enter.size() == Packet.SizeOf("TPacketCGEnterFrontGame") and sent_enter[0] == Packet.HEADER_CG_ENTERGAME,
		"SendEnterGame emits TPacketCGEnterFrontGame")

	# send.SendClientVersionPacket
	_clear_send(s)
	var ok_ver := s.SendClientVersionPacket()
	var sent_ver := _sent(s)
	_check(ok_ver and sent_ver.size() == Packet.SizeOf("TPacketCGClientVersion2") and sent_ver[0] == Packet.HEADER_CG_CLIENT_VERSION2,
		"SendClientVersionPacket emits TPacketCGClientVersion2")

	# Keep references alive for lint clarity
	_check(bg_dbl != null and snd_dbl != null and chrmgr_dbl != null, "phase doubles intact")
