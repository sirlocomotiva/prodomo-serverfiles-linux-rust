extends SceneTree
## The intro network port (G3): CNetworkStream, CPythonNetworkStream's phase machine and intro
## phases, CAccountConnector and the "net" module functions the intro windows call.
##
## Part 1 is offline: every ported record decodes to the fields and encodes to the bytes of
## tests/golden/net_records.json, which the server's Rust codecs wrote
## (crates/protocol/src/net_records_golden.rs); the handlers fed those bytes fill the slot data
## the net getters return; the send functions write the golden bytes; the Defect fixes hold.
##
## Part 2 is live, against a running Rust server, driven only through net.*: login, character
## list, create, select, enter, once over PM2V1 and once over legacy TEA. It runs when
## PRODOMO_NET_INTRO_HOST, _AUTH_PORT, _CHANNEL_PORT, _LOGIN and _PASSWORD are set (the password
## is never printed) and is reported as not run otherwise.
##
## Run: Godot --headless --path godot_client --script res://tests/test_net_intro.gd

const GOLDEN_PATH := "res://tests/golden/net_records.json"

var _failures := 0
var _golden: Dictionary = {}


## A stand-in for networkmodule.MainStream (the handler net.SetHandler is given).
class MainStreamDouble:
	extends RefCounted
	var calls: Array = []
	var loading_data: Array = []

	func SetLoginPhase() -> void:
		calls.append("SetLoginPhase")

	func SetSelectEmpirePhase() -> void:
		calls.append("SetSelectEmpirePhase")

	func SetSelectCharacterPhase() -> void:
		calls.append("SetSelectCharacterPhase")

	func CleanGamePhase() -> void:
		calls.append("CleanGamePhase")

	func HandleLoadingPhase() -> void:
		calls.append("HandleLoadingPhase")

	func HandleLoadingData(x: int, y: int) -> void:
		calls.append("HandleLoadingData")
		loading_data = [x, y]

	# networkmodule.SetGamePhase opens game.GameWindow, whose Open sends the enter (game.py:268).
	func SetGamePhase() -> void:
		calls.append("SetGamePhase")
		net.SendEnterGamePacket()


## A stand-in for a phase window or the account connector's handler: records every call.
class WindowDouble:
	extends RefCounted
	var calls: Array = []

	func _record(name: String, args: Array) -> void:
		calls.append([name, args])

	func OnHandShake() -> void:
		_record("OnHandShake", [])

	func OnLoginStart() -> void:
		_record("OnLoginStart", [])

	func OnLoginFailure(status: String) -> void:
		_record("OnLoginFailure", [status])

	func OnConnectFailure() -> void:
		_record("OnConnectFailure", [])

	func Refresh() -> void:
		_record("Refresh", [])

	func OnCreateSuccess() -> void:
		_record("OnCreateSuccess", [])

	func OnCreateFailure(t: int) -> void:
		_record("OnCreateFailure", [t])

	func OnDeleteSuccess(i: int) -> void:
		_record("OnDeleteSuccess", [i])

	func OnDeleteFailure() -> void:
		_record("OnDeleteFailure", [])

	func OnChangeName(i: int, name: String) -> void:
		_record("OnChangeName", [i, name])

	func RefreshStatus() -> void:
		_record("RefreshStatus", [])

	func OnPickMoney(amount: int) -> void:
		_record("OnPickMoney", [amount])

	func Has(name: String) -> bool:
		for c: Array in calls:
			if c[0] == name:
				return true
		return false

	func Last(name: String) -> Array:
		for i in range(calls.size() - 1, -1, -1):
			if calls[i][0] == name:
				return calls[i][1]
		return []


class _MainActorDouble:
	extends RefCounted
	var _vid := 0

	func _init(vid: int) -> void:
		_vid = vid

	func GetVirtualID() -> int:
		return _vid


class _CharMgrDouble:
	extends RefCounted
	var _main: _MainActorDouble = null

	func _init(vid: int) -> void:
		_main = _MainActorDouble.new(vid)

	func GetMainInstancePtr() -> Object:
		return _main

func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  [PASS] %s" % label)
	else:
		_failures += 1
		printerr("  [FAIL] %s" % label)


func _run() -> void:
	var vfs: Node = root.get_node_or_null("VFS")
	_check(vfs != null and vfs.get("native") != null, "VFS autoload with the native library")
	if vfs == null:
		_finish()
		return
	var quit_codes: Array = []
	CPythonNetworkStream.s_cbPostQuitMessage = func(code: int) -> void: quit_codes.append(code)

	print("== golden records")
	_test_golden_records()
	print("== u64 limb parse")
	_test_limbs()
	print("== handlers fed the golden records")
	_test_handlers(quit_codes)
	print("== send functions write the golden bytes")
	_test_sends()
	print("== the auth connector's TPacketCGLogin3 and the PM2V1 split")
	_test_login3(vfs)
	print("== the Myevan client key")
	_test_myevan(vfs)
	print("== Defects fixed")
	_test_defects()

	print("== live run against the Rust server")
	await _test_live()

	_finish()


func _finish() -> void:
	CPythonNetworkStream.s_cbPostQuitMessage = Callable()
	if CPythonNetworkStream.ms_singleton != null:
		CPythonNetworkStream.ms_singleton.Disconnect()
	if CAccountConnector.ms_singleton != null:
		CAccountConnector.ms_singleton.Disconnect()
	CPythonNetworkStream.ms_singleton = null
	CAccountConnector.ms_singleton = null
	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


# --- golden helpers ---------------------------------------------------------------------------


## "d:<decimal>" (a 64-bit value, which a JSON number cannot carry) as the int its eight bytes
## decode to, by 32-bit limbs.
static func _ParseDecimal64(text: String) -> int:
	if text.begins_with("-"):
		return -_ParseDecimal64(text.substr(1))
	var lo := 0
	var hi := 0
	for ch in text:
		var d := ch.unicode_at(0) - 48
		lo = lo * 10 + d
		var carry := lo >> 32
		lo &= 0xFFFFFFFF
		hi = (hi * 10 + carry) & 0xFFFFFFFF
	var raw := PackedByteArray()
	raw.resize(8)
	raw.encode_u32(0, lo)
	raw.encode_u32(4, hi)
	return raw.decode_s64(0)


## A golden field as the value Packet.Encode takes.
static func _FromJson(v: Variant) -> Variant:
	if v is String:
		var s: String = v
		if s.begins_with("x:"):
			return s.substr(2).hex_decode()
		if s.begins_with("d:"):
			return _ParseDecimal64(s.substr(2))
		return s
	if v is float:
		var f: float = v
		return int(f) if f == floorf(f) else f
	if v is Array:
		var out: Array = []
		for e: Variant in v:
			out.append(_FromJson(e))
		return out
	if v is Dictionary:
		var out := {}
		for k: Variant in v:
			out[k] = _FromJson(v[k])
		return out
	return v


## Whether a decoded value equals its golden field; `where` names the first difference.
static func _Same(expected: Variant, actual: Variant, where: Array, path: String) -> bool:
	if expected is Dictionary:
		if not (actual is Dictionary):
			where.append(path)
			return false
		for k: Variant in expected:
			if not (actual as Dictionary).has(k):
				where.append("%s.%s missing" % [path, k])
				return false
			if not _Same(expected[k], actual[k], where, "%s.%s" % [path, k]):
				return false
		return true
	if expected is Array:
		if not (actual is Array) or (expected as Array).size() != (actual as Array).size():
			where.append(path)
			return false
		for i in (expected as Array).size():
			if not _Same(expected[i], actual[i], where, "%s[%d]" % [path, i]):
				return false
		return true
	var want: Variant = _FromJson(expected)
	if actual is float:
		if absf(float(want) - float(actual)) > 1e-6:
			where.append(path)
			return false
		return true
	if want is PackedByteArray:
		if not (actual is PackedByteArray) or want != actual:
			where.append(path)
			return false
		return true
	if int(want) != int(actual):
		where.append("%s: %s != %s" % [path, str(want), str(actual)])
		return false
	return true


func _load_golden() -> Array:
	var text := FileAccess.get_file_as_string(GOLDEN_PATH)
	var parsed: Variant = JSON.parse_string(text)
	if not (parsed is Dictionary):
		return []
	return (parsed as Dictionary).get("records", [])


func _golden_bytes(name: String, codec_part: String = "") -> PackedByteArray:
	for r: Dictionary in _golden.get("records", []):
		if r["name"] == name and (codec_part.is_empty() or String(r["codec"]).contains(codec_part)):
			return String(r["hex"]).hex_decode()
	return PackedByteArray()


func _golden_fields(name: String, codec_part: String = "") -> Dictionary:
	for r: Dictionary in _golden.get("records", []):
		if r["name"] == name and (codec_part.is_empty() or String(r["codec"]).contains(codec_part)):
			return _FromJson(r["fields"])
	return {}


# --- part 1 -----------------------------------------------------------------------------------


func _test_golden_records() -> void:
	var records := _load_golden()
	_golden = {"records": records}
	_check(records.size() == 58, "the golden file holds 58 records (%d)" % records.size())
	var login3_client := Packet.SizeOf("TPacketCGLogin3")
	for r: Dictionary in records:
		var name: String = r["name"]
		var label := "%s (%s)" % [name, r["codec"]]
		var bytes := String(r["hex"]).hex_decode()
		_check(bytes.size() == int(r["size"]), "%s: hex is %d bytes" % [label, int(r["size"])])
		if not Packet.LAYOUTS.has(name):
			_check(false, "%s: a layout exists" % label)
			continue
		if name == "TPacketCGLogin3":
			# The server's record is 66 bytes, the client's 69: the three high bytes of the
			# client's DWORD bLanguage are zero for any BYTE language.
			_check(login3_client == 69 and bytes.size() == 66, "%s: client 69, server 66" % label)
			var padded := bytes.duplicate()
			padded.append_array(PackedByteArray([0, 0, 0]))
			var where: Array = []
			_check(_Same(r["fields"], Packet.Decode(name, padded), where, name),
				"%s: decodes to the golden fields %s" % [label, str(where)])
			var enc := Packet.Encode(name, _FromJson(r["fields"]))
			_check(enc.size() == 69 and enc.slice(0, 66) == bytes
				and enc.slice(66) == PackedByteArray([0, 0, 0]),
				"%s: encodes to the 66 golden bytes and three zero bytes" % label)
			continue
		_check(Packet.SizeOf(name) == bytes.size(), "%s: sizeof %d" % [label, Packet.SizeOf(name)])
		var where: Array = []
		var decoded := Packet.Decode(name, bytes)
		_check(_Same(r["fields"], decoded, where, name), "%s: decodes to the golden fields %s" % [label, str(where)])
		var encoded := Packet.Encode(name, _FromJson(r["fields"]))
		_check(encoded == bytes, "%s: encodes to the golden bytes" % label)
		# Negative controls: a record one byte short does not decode, and a changed byte in a
		# field (the last one, never padding in these records' last fields) changes a field.
		_check(Packet.Decode(name, bytes.slice(0, bytes.size() - 1)).is_empty(),
			"%s: one byte short does not decode" % label)
	# Negative control for the comparison itself: a flipped byte in a record with a value in its
	# last byte is reported.
	var gold := _golden_bytes("TPacketGCGold")
	var flipped := gold.duplicate()
	flipped[gold.size() - 1] ^= 0x01
	var where2: Array = []
	_check(not _Same(_golden_fields_raw("TPacketGCGold"), Packet.Decode("TPacketGCGold", flipped), where2, "g"),
		"a flipped byte fails the field comparison")
	var enc2 := _golden_fields("TPacketGCHandshake")
	enc2["dwTime"] = int(enc2["dwTime"]) + 1
	_check(Packet.Encode("TPacketGCHandshake", enc2) != _golden_bytes("TPacketGCHandshake"),
		"a changed field fails the byte comparison")


func _golden_fields_raw(name: String) -> Dictionary:
	for r: Dictionary in _golden.get("records", []):
		if r["name"] == name:
			return r["fields"]
	return {}


func _test_limbs() -> void:
	var raw := PackedByteArray([0x08, 0x07, 0x06, 0x05, 0x04, 0x03, 0x02, 0xF1])
	_check(_ParseDecimal64("17366446428893087496") == raw.decode_s64(0),
		"a u64 above 2^63 parses to its eight bytes")
	_check(_ParseDecimal64("1") == 1 and _ParseDecimal64("4294967296") == 0x100000000,
		"small values and the limb carry")
	_check(_ParseDecimal64("17366446428893087497") != raw.decode_s64(0), "a different value differs")


func _stream() -> CPythonNetworkStream:
	var s := CPythonNetworkStream.Instance()
	s.SetRecvBufferSize(128 * 1024)
	s.SetSendBufferSize(4096)
	s.ClearRecvBuffer()
	# SetLoginPhase turns TEA on (PythonNetworkStreamPhaseLogin.cpp); without a socket, a send in
	# security mode leaves the plain send buffer, so these checks read it in plain mode.
	s.SetSecurityMode(false, PackedByteArray())
	_clear_send(s)
	return s


static func _clear_send(s: CNetworkStream) -> void:
	s.m_sendBufInputPos = 0
	s.m_sendBufOutputPos = 0


static func _sent(s: CNetworkStream) -> PackedByteArray:
	return s.m_sendBuf.slice(s.m_sendBufOutputPos, s.m_sendBufInputPos)


func _feed(s: CNetworkStream, data: PackedByteArray) -> void:
	s._RecvBufAppend(data)


func _test_handlers(quit_codes: Array) -> void:
	var s := _stream()
	var main := MainStreamDouble.new()
	var select := WindowDouble.new()
	var create := WindowDouble.new()
	var login := WindowDouble.new()
	var game := WindowDouble.new()
	net.SetHandler(main)
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_SELECT, select)
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_CREATE, create)
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_LOGIN, login)
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_GAME, game)

	# CheckPacket: a partial record waits; the rest completes it.
	var hs := _golden_bytes("TPacketGCHandshake")
	_feed(s, hs.slice(0, 5))
	_check(s.CheckPacket() == 0 and s.GetRecvBufferSize() == 5, "CheckPacket waits for a partial record")
	_feed(s, hs.slice(5))
	_check(s.CheckPacket() == Packet.HEADER_GC_HANDSHAKE, "CheckPacket returns the completed header")
	s.ClearRecvBuffer()

	# CheckPacket skips zero bytes (keepalives) before a header.
	_feed(s, PackedByteArray([0, 0]))
	_feed(s, _golden_bytes("TPacketGCPhase"))
	_check(s.CheckPacket() == Packet.HEADER_GC_PHASE and s.GetRecvBufferSize() == 2,
		"CheckPacket skips zero headers")
	s.ClearRecvBuffer()

	# CheckPacket: an unknown header clears the buffer and posts the quit; a known one does not.
	var unknown := -1
	for h in range(1, 256):
		if not s.s_packetHeaderMap.has(h):
			unknown = h
			break
	_check(unknown > 0, "an unknown header exists (%d)" % unknown)
	_feed(s, _golden_bytes("TPacketGCPhase"))
	s.CheckPacket()
	_check(quit_codes.is_empty(), "a known header posts no quit (control)")
	s.ClearRecvBuffer()
	_feed(s, PackedByteArray([unknown, 1, 2, 3]))
	_check(s.CheckPacket() == 0 and s.GetRecvBufferSize() == 0 and quit_codes == [0],
		"an unknown header clears the buffer and posts PostQuitMessage(0)")
	quit_codes.clear()

	# Login success fills the slots the net getters read.
	s.SetLoginPhase()
	_clear_send(s)
	s.m_dwEmpireID = 0
	_feed(s, _golden_bytes("TPacketGCLoginSuccess4"))
	s.SelectPhase()
	_check(select.Has("Refresh"), "LOGIN_SUCCESS4 calls the select window's Refresh")
	var ls := _golden_fields("TPacketGCLoginSuccess4")
	var p0: Dictionary = ls["akSimplePlayerInformation"][0]
	_check(net.GetAccountCharacterSlotDataString(0, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_NAME) == "Alpha",
		"slot 0 Name")
	_check(net.GetAccountCharacterSlotDataInteger(0, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_ID) == int(p0["dwID"]),
		"slot 0 ID")
	_check(net.GetAccountCharacterSlotDataInteger(1, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_PORT) == 30004,
		"slot 1 port")
	_check(net.GetAccountCharacterSlotDataInteger(3, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_GUILD_ID) == 0x7FFFFFFF,
		"slot 3 guild ID")
	_check(net.GetAccountCharacterSlotDataString(2, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_GUILD_NAME) == "ABCDEFGHIJKL",
		"slot 2 guild name")
	var addr1 := net.GetAccountCharacterSlotDataString(0, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_ADDR)
	var addr2 := net.GetAccountCharacterSlotDataString(0, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_ADDR)
	_check(addr1 == "127.0.0.1" and addr2 == addr1, "the slot address reads the same twice (%s, %s)" % [addr1, addr2])
	_check(net.GetAccountCharacterSlotDataInteger(9, 0) == 0 and net.GetAccountCharacterSlotDataString(-1, 1) == "",
		"a slot out of range reads 0 and an empty string")
	_check(s.m_kMarkAuth["m_dwHandle"] == int(ls["handle"]), "the mark handle")

	# Player create success.
	_feed(s, _golden_bytes("TPacketGCPlayerCreateSuccess"))
	s.SelectPhase()
	_check(create.Has("OnCreateSuccess")
		and net.GetAccountCharacterSlotDataString(2, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_NAME) == "NewHero",
		"PLAYER_CREATE_SUCCESS fills slot 2 and calls OnCreateSuccess")

	# Change name: the pid of slot 1.
	_feed(s, _golden_bytes("TPacketGCChangeName"))
	s.SelectPhase()
	_check(select.Last("OnChangeName") == [1, "Renamed"]
		and net.GetAccountCharacterSlotDataString(1, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_NAME) == "Renamed"
		and net.GetAccountCharacterSlotDataInteger(1, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_CHANGE_NAME_FLAG) == 0,
		"CHANGE_NAME renames slot 1")

	# Delete success (slot 3).
	_feed(s, _golden_bytes("TPacketGCDestroyCharacterSuccess"))
	s.SelectPhase()
	_check(select.Last("OnDeleteSuccess") == [3]
		and net.GetAccountCharacterSlotDataInteger(3, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_ID) == 0,
		"PLAYER_DELETE_SUCCESS clears slot 3")

	# Create failure reaches both windows.
	_feed(s, _golden_bytes("TPacketGCCreateFailure"))
	s.SelectPhase()
	var bType := int(_golden_fields("TPacketGCCreateFailure")["bType"])
	_check(create.Last("OnCreateFailure") == [bType] and select.Last("OnCreateFailure") == [bType],
		"PLAYER_CREATE_FAILURE reaches the create and select windows")

	# Empire.
	_feed(s, _golden_bytes("TPacketGCEmpire"))
	s.SelectPhase()
	_check(net.GetEmpireID() == int(_golden_fields("TPacketGCEmpire")["bEmpire"]), "EMPIRE sets the empire")

	# Select swallows GOLD_CHANGE and POINT_CHANGE inline, then reads the next record.
	var gc := Packet.Encode("TPacketGCGoldChange", {
		"header": Packet.HEADER_GC_CHARACTER_GOLD_CHANGE,
		"dwVID": 42, "amount": 500, "value": 1500,
	})
	_feed(s, gc)
	_feed(s, _golden_bytes("TPacketGCEmpire"))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 2 and quit_codes.is_empty() and not game.Has("RefreshStatus"),
		"SELECT swallows GOLD_CHANGE whole without mutating game window")
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0, "SELECT reads trailing EMPIRE after GOLD_CHANGE")

	var pc := Packet.Encode("TPacketGCPointChange", {
		"header": Packet.HEADER_GC_PLAYER_POINT_CHANGE,
		"dwVID": 42, "Type": 1, "amount": 5, "value": 10,
	})
	_feed(s, pc)
	_feed(s, _golden_bytes("TPacketGCEmpire"))
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 2 and quit_codes.is_empty() and not game.Has("RefreshStatus"),
		"SELECT swallows POINT_CHANGE whole without mutating game window")
	s.SelectPhase()
	_check(s.GetRecvBufferSize() == 0, "SELECT reads trailing EMPIRE after POINT_CHANGE")

	# Phase to Loading, then the main character with BGM and volume.
	_feed(s, PackedByteArray([Packet.HEADER_GC_PHASE, Packet.PHASE_LOADING]))
	s.SelectPhase()
	_check(s.m_strPhase == "Loading", "PHASE(LOADING) enters the loading phase")
	_clear_send(s)
	_feed(s, _golden_bytes("TPacketGCMainCharacter4_BGM_VOL"))
	s.LoadingPhase()
	var mc := _golden_fields("TPacketGCMainCharacter4_BGM_VOL")
	_check(net.GetMainActorVID() == int(mc["dwVID"]) and net.GetMainActorRace() == int(mc["wRaceNum"])
		and net.GetMainActorEmpire() == int(mc["byEmpire"]) and net.GetMainActorSkillGroup() == int(mc["bySkillGroup"]),
		"MAIN_CHARACTER4_BGM_VOL sets the main actor")
	_check(net.GetFieldMusicFileName() == "field.mp3" and is_equal_approx(net.GetFieldMusicVolume(), 0.75),
		"MAIN_CHARACTER4_BGM_VOL sets the field music")
	_check(main.loading_data == [int(mc["lX"]), int(mc["lY"])], "HandleLoadingData gets the position")
	var cv := _sent(s)
	var gold_cv := _golden_fields("TPacketCGClientVersion2")
	_check(cv.size() == 67 and cv[0] == Packet.HEADER_CG_CLIENT_VERSION2
		and Packet.Decode("TPacketCGClientVersion2", cv)["timestamp"] == gold_cv["timestamp"],
		"the main character answers with CLIENT_VERSION2 and the golden timestamp")

	_feed(s, _golden_bytes("TPacketGCMainCharacter2_EMPIRE"))
	s.LoadingPhase()
	_check(net.GetMainActorVID() == int(_golden_fields("TPacketGCMainCharacter2_EMPIRE")["dwVID"]),
		"MAIN_CHARACTER2_EMPIRE sets the main actor")
	_feed(s, _golden_bytes("TPacketGCMainCharacter3_BGM"))
	s.LoadingPhase()
	_check(net.GetFieldMusicFileName() == Packet.CString(_golden_fields("TPacketGCMainCharacter3_BGM")["szBGMName"]),
		"MAIN_CHARACTER3_BGM sets the field music")

	# Points: the level of the selected slot (m_dwSelectedCharacterIndex, 0).
	_feed(s, _golden_bytes("TPacketGCPoints"))
	s.LoadingPhase()
	var pts: Array = _golden_fields("TPacketGCPoints")["points"]
	_check(game.Has("RefreshStatus")
		and net.GetAccountCharacterSlotDataInteger(0, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_LEVEL) == (int(pts[1]) & 0xFF),
		"POINTS updates the selected slot's level and refreshes the status")


	# LoadingPhase dispatches CHARACTER_GOLD_CHANGE -> RecvGoldChange.
	var prev_char_mgr: Variant = CPythonNetworkStream.s_kInstanceDoubles.get("CPythonCharacterManager", null)
	CPythonNetworkStream.s_kInstanceDoubles["CPythonCharacterManager"] = _CharMgrDouble.new(9001)
	CPythonPlayer.Instance().SetGold(0)
	game.calls.clear()
	var load_gc := Packet.Encode("TPacketGCGoldChange", {
		"header": Packet.HEADER_GC_CHARACTER_GOLD_CHANGE,
		"dwVID": 9001, "amount": 250, "value": 123456,
	})
	_feed(s, load_gc)
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and quit_codes.is_empty()
		and CPythonPlayer.Instance().GetGold() == 123456
		and game.Last("OnPickMoney") == [250] and game.Has("RefreshStatus"),
		"LOADING dispatches CHARACTER_GOLD_CHANGE to RecvGoldChange (gold=123456, OnPickMoney=250)")
	if prev_char_mgr == null:
		CPythonNetworkStream.s_kInstanceDoubles.erase("CPythonCharacterManager")
	else:
		CPythonNetworkStream.s_kInstanceDoubles["CPythonCharacterManager"] = prev_char_mgr
	CPythonPlayer.Instance().SetGold(0)

	# LoadingPhase dispatches ITEM_SET -> RecvItemSetPacket.
	var item_cell := {"window_type": 1, "cell": 7}
	var attrs: Array = []
	for _ai in 7:
		attrs.append({"bType": 0, "sValue": 0})
	var load_item := Packet.Encode("TPacketGCItemSet", {
		"header": Packet.HEADER_GC_ITEM_SET,
		"Cell": item_cell,
		"vnum": 27001,
		"count": 12,
		"dwRefineElement": 3,
		"transmutation": 4001,
		"alSockets": [10, 20, 30, 0, 0, 0],
		"aAttr": attrs,
	})
	s.m_isRefreshInventoryWnd = false
	_feed(s, load_item)
	s.LoadingPhase()
	_check(s.GetRecvBufferSize() == 0 and quit_codes.is_empty()
		and s.m_isRefreshInventoryWnd
		and CPythonPlayer.Instance().GetItemIndex(item_cell) == 27001
		and CPythonPlayer.Instance().GetItemCount(item_cell) == 12
		and CPythonPlayer.Instance().GetItemMetinSocket(item_cell, 1) == 20
		and CPythonPlayer.Instance().GetItemTransmutation(item_cell) == 4001,
		"LOADING dispatches ITEM_SET to RecvItemSetPacket (vnum=27001 count=12 socket1=20 trans=4001)")
	CPythonPlayer.Instance().SetItemData(item_cell, {"vnum": 0})
	s.m_isRefreshInventoryWnd = false
	# StartGame calls the handler's SetGamePhase on the next OnProcess.
	net.StartGame()
	_check(net.GameAlreadyLoaded() == 1, "StartGame sets the loading state")
	_check(s.IsSecurityMode(), "the login phase turned TEA on")
	s.SetSecurityMode(false, PackedByteArray())
	_clear_send(s)
	s.OnProcess()
	_check(main.calls.has("SetGamePhase") and _sent(s) == _golden_bytes("TPacketCGEnterFrontGame"),
		"OnProcess after StartGame calls SetGamePhase, which sends the enter")

	# PHASE(GAME) enters the game phase; the game-phase handler consumes TPacketGCGold whole.
	_feed(s, PackedByteArray([Packet.HEADER_GC_PHASE, Packet.PHASE_GAME]))
	s.LoadingPhase()
	_check(s.m_strPhase == "Game" and s.m_isRefreshStatus, "PHASE(GAME) enters the game phase")
	_feed(s, _golden_bytes("TPacketGCGold"))
	s.OnProcess()
	_check(s.GetRecvBufferSize() == 0 and s.m_strPhase == "Game",
		"GamePhase consumes a game record whole")
	# The offline phase reads a PHASE record and nothing else.
	net.SetOfflinePhase()
	_check(s.m_strPhase == "OffLine", "SetOfflinePhase")

	# ClearPhaseWindow clears only the window that is set.
	net.ClearPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_SELECT, create)
	_check(s.m_apoPhaseWnd[CPythonNetworkStream.PHASE_WINDOW_SELECT] != null, "ClearPhaseWindow keeps another window")
	net.ClearPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_SELECT, select)
	_check(s.m_apoPhaseWnd[CPythonNetworkStream.PHASE_WINDOW_SELECT] == null, "ClearPhaseWindow clears its own")
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_CREATE, 0)
	_check(s.m_apoPhaseWnd[CPythonNetworkStream.PHASE_WINDOW_CREATE] == null, "SetPhaseWindow(.., 0) clears")
	for w in [CPythonNetworkStream.PHASE_WINDOW_LOGIN, CPythonNetworkStream.PHASE_WINDOW_GAME]:
		net.SetPhaseWindow(w, 0)
	net.SetHandler(0)
	s.ClearRecvBuffer()
	_clear_send(s)

	# The module's small state.
	net.PreserveServerCommand("a")
	net.PreserveServerCommand("b")
	_check(net.GetPreservedServerCommand() == "a" and net.GetPreservedServerCommand() == "b"
		and net.GetPreservedServerCommand() == "", "Preserve/GetPreservedServerCommand is a queue")
	net.SetServerInfo("Prodomo, CH1")
	_check(net.GetServerInfo() == "Prodomo, CH1", "SetServerInfo/GetServerInfo")
	net.SetLanguage(0x102)
	_check(net.GetLanguage() == 2, "SetLanguage keeps a BYTE")


func _test_sends() -> void:
	var s := _stream()
	var f := _golden_fields("TPacketCGCreateCharacter")
	net.SendCreateCharacterPacket(f["index"], "NewHero", f["job"], f["shape"], f["CON"], f["INT"], f["STR"], f["DEX"])
	_check(_sent(s) == _golden_bytes("TPacketCGCreateCharacter"), "SendCreateCharacterPacket")
	_clear_send(s)
	for bad in [4, -1, 256]:
		net.SendCreateCharacterPacket(bad, "NewHero", 0, 0, 0, 0, 0, 0)
	_check(_sent(s).is_empty(), "SendCreateCharacterPacket refuses a slot outside 0..3")
	net.SendDestroyCharacterPacket(4, "1234567")
	_check(_sent(s).is_empty(), "SendDestroyCharacterPacket refuses a slot outside 0..3")
	net.SendDestroyCharacterPacket(1, "12345678")
	_check(_sent(s) == _golden_bytes("TPacketCGDestroyCharacter"),
		"SendDestroyCharacterPacket (the code is cut to 7 bytes)")
	_clear_send(s)
	net.SendSelectCharacterPacket(2)
	_check(_sent(s) == _golden_bytes("TPacketCGSelectCharacter"), "SendSelectCharacterPacket")
	_clear_send(s)
	net.SendSelectEmpirePacket(3)
	_check(_sent(s) == _golden_bytes("TPacketCGEmpire") and net.GetEmpireID() == 3, "SendSelectEmpirePacket")
	_clear_send(s)
	net.SendChangeNamePacket(1, "Renamed")
	_check(_sent(s) == _golden_bytes("TPacketCGChangeName"), "SendChangeNamePacket")
	_clear_send(s)
	net.SendLoginPacket("plainlogin", "secret!")
	_check(_sent(s) == _golden_bytes("TPacketCGLogin"), "SendLoginPacket")
	_clear_send(s)
	net.SendEnterGamePacket()
	_check(_sent(s) == _golden_bytes("TPacketCGEnterFrontGame"), "SendEnterGamePacket")
	_clear_send(s)
	# SendLoginPacketNew: the golden key as g_adwEncryptKey.
	var l2 := _golden_fields("TPacketCGLogin2")
	var saved_enc: Array = CAccountConnector.g_adwEncryptKey.duplicate()
	CAccountConnector.g_adwEncryptKey = (l2["adwClientKey"] as Array).duplicate()
	s.SetLoginKey(l2["login_key"])
	s.SendLoginPacketNew("loginname", "")
	_check(_sent(s) == _golden_bytes("TPacketCGLogin2") and s.IsSecurityMode(), "SendLoginPacketNew, then TEA")
	CAccountConnector.g_adwEncryptKey = saved_enc
	s.SetSecurityMode(false, PackedByteArray())
	s.SetLoginKey(0)
	_clear_send(s)
	# The handshake echo (PM2V1 off, no socket): the time doubled by the delta, the delta zero.
	CNetworkStream.s_bPM2V1Enabled = false
	var hs := _golden_fields("TPacketGCHandshake")
	_feed(s, _golden_bytes("TPacketGCHandshake"))
	s.HandShakePhase()
	var echo := Packet.Decode("TPacketCGHandshake", _sent(s))
	_check(not echo.is_empty() and echo["header"] == Packet.HEADER_CG_HANDSHAKE
		and echo["dwHandshake"] == hs["dwHandshake"]
		and echo["dwTime"] == (int(hs["dwTime"]) + 2 * int(hs["lDelta"])) & 0xFFFFFFFF and echo["lDelta"] == 0,
		"HandShakePhase echoes the handshake")
	CNetworkStream.s_bPM2V1Enabled = true
	_clear_send(s)
	s.ClearRecvBuffer()


func _test_login3(vfs: Node) -> void:
	var f := _golden_fields("TPacketCGLogin3")
	var ac := CAccountConnector.Instance()
	_clear_send(ac)
	ac.ClearRecvBuffer()
	var saved_enc: Array = CAccountConnector.g_adwEncryptKey.duplicate()
	CAccountConnector.g_adwEncryptKey = (f["adwClientKey"] as Array).duplicate()
	net.SetLanguage(f["bLanguage"])
	net.SetLoginInfo("loginname", "pass\u0001word")
	_feed(ac, PackedByteArray([Packet.HEADER_GC_PHASE, Packet.PHASE_AUTH]))
	ac.__AuthState_RecvPhase()
	var sent := _sent(ac)
	var gold := _golden_bytes("TPacketCGLogin3")
	_check(sent.size() == 69 and sent.slice(0, 66) == gold and sent.slice(66) == PackedByteArray([0, 0, 0]),
		"the auth phase sends TPacketCGLogin3: the 66 golden bytes and three zero bytes")
	_check(ac.m_eState == CAccountConnector.STATE_AUTH and ac.m_strPassword == ""
		and CPythonNetworkStream.Instance().m_stPassword == "", "the passwords are cleared and the state is AUTH")

	# Under PM2V1 the 69 bytes are sealed as the 66-byte record and three 1-byte frames.
	var a: Dictionary = vfs.pm2v1_keygen()
	var b: Dictionary = vfs.pm2v1_keygen()
	var keys: Dictionary = vfs.pm2v1_derive_keys(7, a["secret"], a["public"], b["public"])
	ac.m_ePM2V1 = CNetworkStream.PM2V1_ACTIVE
	ac.m_abPM2V1C2S = keys["c2s"]
	ac.m_iPM2V1SendSeq = 0
	ac.m_abPM2V1Wire = PackedByteArray()
	ac.SendSequence()
	var wire := ac.m_abPM2V1Wire
	var sizes: Array = []
	var datas: Array = []
	var seq := 0
	while wire.size() >= 4:
		var n := wire.decode_u32(0)
		var frame := wire.slice(0, 4 + n + 16)
		var opened: Dictionary = vfs.pm2v1_open(keys["c2s"], seq, frame)
		sizes.append(n)
		datas.append(opened.get("data", PackedByteArray()))
		wire = wire.slice(4 + n + 16)
		seq += 1
	_check(sizes == [66, 1, 1, 1] and datas[0] == gold and datas[1] == PackedByteArray([0]),
		"PM2V1 seals LOGIN3 as 66 + 1 + 1 + 1 (%s)" % str(sizes))
	# Control: another record is one frame.
	ac.SendPacket("TPacketCGPong", {"bHeader": Packet.HEADER_CG_PONG})
	ac.m_abPM2V1Wire = PackedByteArray()
	ac.SendSequence()
	_check(ac.m_abPM2V1Wire.decode_u32(0) == 1 and ac.m_abPM2V1Wire.size() == 4 + 1 + 16,
		"PM2V1 seals another record as one frame")
	ac.__PM2V1_Clear()
	ac.SetSecurityMode(false, PackedByteArray())
	ac.__OfflineState_Set()
	_clear_send(ac)
	CAccountConnector.g_adwEncryptKey = saved_enc
	net.SetLanguage(0)


func _test_myevan(vfs: Node) -> void:
	var table := CAccountConnector.GetKey_20050304Myevan()
	_check(table.size() == 1938 * 4, "the Myevan table is 1938 DWORDs")
	var ac := CAccountConnector.Instance()
	ac.__BuildClientKey_20050304Myevan()
	var enc1: Array = CAccountConnector.g_adwEncryptKey.duplicate()
	var dec1: Array = CAccountConnector.g_adwDecryptKey.duplicate()
	var native: PackedInt32Array = vfs.build_myevan_decrypt_key(PackedInt32Array(enc1))
	var native_u: Array = []
	for v in native:
		native_u.append(v & 0xFFFFFFFF)
	_check(native.size() == 4 and native_u == dec1, "the decrypt key matches VFS.build_myevan_decrypt_key")
	var wrong := CAccountConnector.__TeaEncryptKey(enc1, table.slice(36, 52))
	_check(wrong != native_u, "a key from byte 36 does not match (control)")
	ac.__BuildClientKey_20050304Myevan()
	_check(CAccountConnector.g_adwEncryptKey != enc1, "two builds draw different encrypt keys")
	var native2: PackedInt32Array = vfs.build_myevan_decrypt_key(PackedInt32Array(CAccountConnector.g_adwEncryptKey))
	var native2_u: Array = []
	for v in native2:
		native2_u.append(v & 0xFFFFFFFF)
	_check(native2_u == CAccountConnector.g_adwDecryptKey, "the second decrypt key matches too")


func _test_defects() -> void:
	var s := _stream()
	var select := WindowDouble.new()
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_SELECT, select)

	# __RecvPlayerDestroySuccessPacket: a slot out of range is refused; in range is cleared.
	s.m_akSimplePlayerInfo[1]["dwID"] = 77
	_feed(s, PackedByteArray([Packet.HEADER_GC_PLAYER_DELETE_SUCCESS, 4]))
	s.SelectPhase()
	_check(not select.Has("OnDeleteSuccess") and s.GetRecvBufferSize() == 0,
		"DELETE_SUCCESS for slot 4 is consumed and refused")
	_feed(s, PackedByteArray([Packet.HEADER_GC_PLAYER_DELETE_SUCCESS, 1]))
	s.SelectPhase()
	_check(select.Last("OnDeleteSuccess") == [1] and int(s.m_akSimplePlayerInfo[1]["dwID"]) == 0,
		"DELETE_SUCCESS for slot 1 clears it (control)")

	# RecvEntity: a body that is not a multiple of 28 ends; the next record is intact.
	var ent := PackedByteArray([Packet.HEADER_GC_ENTITY, 0, 0])
	ent.encode_u16(1, 3 + 28 + 5)
	var body := PackedByteArray()
	body.resize(28 + 5)
	ent.append_array(body)
	_feed(s, ent)
	_feed(s, _golden_bytes("TPacketGCPhase"))
	_check(s.CheckPacket() == Packet.HEADER_GC_ENTITY and s.RecvEntity()
		and s.PeekBytes(2) == _golden_bytes("TPacketGCPhase"),
		"ENTITY with a 5-byte remainder is read whole and stops")
	s.ClearRecvBuffer()
	var ent2 := PackedByteArray([Packet.HEADER_GC_ENTITY, 0, 0])
	ent2.encode_u16(1, 3 + 56)
	body.resize(56)
	ent2.append_array(body)
	_feed(s, ent2)
	_feed(s, _golden_bytes("TPacketGCPhase"))
	_check(s.RecvEntity() and s.PeekBytes(2) == _golden_bytes("TPacketGCPhase"),
		"ENTITY with two entries (control)")
	s.ClearRecvBuffer()

	# HybridCrypt keys: a stream length on the wire larger than the record is not trusted.
	var hk := PackedByteArray([Packet.HEADER_GC_HYBRIDCRYPT_KEYS, 0, 0, 0, 0, 0, 0])
	hk.encode_u16(1, 7 + 4)
	hk.encode_s32(3, 100000)
	hk.append_array(PackedByteArray([1, 2, 3, 4]))
	_feed(s, hk)
	_feed(s, _golden_bytes("TPacketGCPhase"))
	_check(s.RecvHybridCryptKeyPacket() and s.PeekBytes(2) == _golden_bytes("TPacketGCPhase"),
		"HYBRIDCRYPT_KEYS reads its own size, not the wire's stream length")
	s.ClearRecvBuffer()

	# GetAccountCharacterSlotDataz ADDR does not shift the slot's address.
	s.m_akSimplePlayerInfo[0]["lAddr"] = 0x0100007F
	s.GetAccountCharacterSlotDataz(0, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_ADDR)
	_check(int(s.m_akSimplePlayerInfo[0]["lAddr"]) == 0x0100007F, "reading ADDR keeps lAddr")
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_SELECT, 0)
	s.__ClearSelectCharacterData()


# --- part 2 -----------------------------------------------------------------------------------


func _pump_until(cond: Callable, timeout_msec: int) -> bool:
	var start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - start < timeout_msec:
		CAccountConnector.Instance().Process()
		CPythonNetworkStream.Instance().Process()
		if cond.call():
			return true
		await process_frame
	return false


func _test_live() -> void:
	var host := OS.get_environment("PRODOMO_NET_INTRO_HOST")
	var auth_port := OS.get_environment("PRODOMO_NET_INTRO_AUTH_PORT").to_int()
	var channel_port := OS.get_environment("PRODOMO_NET_INTRO_CHANNEL_PORT").to_int()
	var login_id := OS.get_environment("PRODOMO_NET_INTRO_LOGIN")
	var password := OS.get_environment("PRODOMO_NET_INTRO_PASSWORD")
	if host.is_empty() or auth_port <= 0 or channel_port <= 0 or login_id.is_empty() or password.is_empty():
		print("  [NOT RUN] the live run needs PRODOMO_NET_INTRO_HOST, _AUTH_PORT, _CHANNEL_PORT, _LOGIN and _PASSWORD")
		return

	# networkmodule.py:85-88.
	net.SetTCPRecvBufferSize(128 * 1024)
	net.SetTCPSendBufferSize(4096)
	net.SetUDPRecvBufferSize(4096)
	# intrologin.py:469-474 (__Connect) sets the language of the "en" locale, app.LOCALE_EN
	# (PythonApplication.h:144, 1); the auth server refuses 0 with NOLANG.
	const LOCALE_EN := 1
	net.SetLanguage(LOCALE_EN)

	var suffix := str(randi() % 900000 + 100000)
	await _live_once(host, auth_port, channel_port, login_id, password, true, "Gdpm" + suffix)
	await _live_once(host, auth_port, channel_port, login_id, password, false, "Gdtea" + suffix)
	CNetworkStream.s_bPM2V1Enabled = true


func _live_once(host: String, auth_port: int, channel_port: int, login_id: String, password: String,
		pm2v1: bool, chr_name: String) -> void:
	var transport := "PM2V1" if pm2v1 else "TEA"
	CNetworkStream.s_bPM2V1Enabled = pm2v1
	var main := MainStreamDouble.new()
	var login := WindowDouble.new()
	var select := WindowDouble.new()
	var create := WindowDouble.new()
	var empire := WindowDouble.new()
	net.SetHandler(main)
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_LOGIN, login)
	net.SetAccountConnectorHandler(login)
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_SELECT, select)
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_CREATE, create)
	net.SetPhaseWindow(CPythonNetworkStream.PHASE_WINDOW_EMPIRE, empire)
	var s := CPythonNetworkStream.Instance()

	# Login; a relogin answers ALREADY until the last session's save lands, so it is retried.
	var selected := false
	for attempt in 10:
		login.calls.clear()
		main.calls.clear()
		net.SetLoginInfo(login_id, password)
		net.ConnectToAccountServer(host, channel_port, host, auth_port)
		var at_select := func() -> bool:
			var listed_phase: bool = s.m_strPhase == "Select" and (
				main.calls.has("SetSelectEmpirePhase") or main.calls.has("SetSelectCharacterPhase"))
			return listed_phase or login.Has("OnLoginFailure") or login.Has("OnConnectFailure")
		selected = await _pump_until(at_select, 15000)
		if selected and login.Has("OnLoginFailure") and login.Last("OnLoginFailure") == ["ALREADY"]:
			net.Disconnect()
			await _pump_until(func() -> bool: return false, 1000)
			continue
		break
	_check(selected and s.m_strPhase == "Select" and not login.Has("OnLoginFailure"),
		"%s: login reaches the select phase %s" % [transport, str(login.calls)])
	if s.m_strPhase != "Select":
		net.Disconnect()
		return
	_check(login.Has("OnHandShake") and login.Has("OnLoginStart"), "%s: the login window saw the handshake and the login" % transport)
	_check(s.IsPM2V1() == pm2v1, "%s: the Channel stream's transport" % transport)
	_check(CNetworkStream.s_bPM2V1Enabled or s.IsSecurityMode(), "%s: TEA is on" % transport)
	var listed := await _pump_until(func() -> bool: return select.Has("Refresh"), 5000)
	_check(listed, "%s: the character list arrived" % transport)

	if main.calls.has("SetSelectEmpirePhase"):
		net.SendSelectEmpirePacket(1)
		_check(net.GetEmpireID() == 1, "%s: the empire is chosen" % transport)

	var slot := -1
	for i in 4:
		if net.GetAccountCharacterSlotDataInteger(i, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_ID) == 0:
			slot = i
			break
	_check(slot >= 0, "%s: a free slot (%d)" % [transport, slot])
	if slot < 0:
		net.Disconnect()
		return

	# The server refuses a second create on one account within 30 seconds (the DB server's
	# per-account create cooldown), which the run before this one set off; a refusal is tried
	# again every 5 seconds for 40.
	var create_answered := func() -> bool:
		return create.Has("OnCreateSuccess") or create.Has("OnCreateFailure")
	var created := false
	var create_start := Time.get_ticks_msec()
	while Time.get_ticks_msec() - create_start < 40000:
		create.calls.clear()
		net.SendCreateCharacterPacket(slot, chr_name, 0, 0, 0, 0, 0, 0)
		created = await _pump_until(create_answered, 10000)
		if not created or create.Has("OnCreateSuccess") or create.Last("OnCreateFailure") != [0]:
			break
		await _pump_until(func() -> bool: return false, 5000)
	_check(created and create.Has("OnCreateSuccess")
		and net.GetAccountCharacterSlotDataString(slot, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_NAME) == chr_name
		and net.GetAccountCharacterSlotDataInteger(slot, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_ID) != 0,
		"%s: the character is created in slot %d %s" % [transport, slot, str(create.calls)])
	_check(net.GetAccountCharacterSlotDataInteger(slot, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_LEVEL) == 1
		and net.GetAccountCharacterSlotDataInteger(slot, CPythonNetworkStream.ACCOUNT_CHARACTER_SLOT_RACE) == 0,
		"%s: the new slot is a level 1 warrior" % transport)
	if not create.Has("OnCreateSuccess"):
		net.Disconnect()
		return

	# introloading.py:27 sends the select; the loading phase follows.
	net.SendSelectCharacterPacket(slot)
	var loading := await _pump_until(func() -> bool: return main.calls.has("HandleLoadingData"), 15000)
	_check(loading and s.m_strPhase == "Loading" and net.GetMainActorVID() != 0
		and net.GetMainActorRace() == 0 and net.GetMainActorEmpire() == net.GetEmpireID(),
		"%s: the loading phase brings the main character (VID %d)" % [transport, net.GetMainActorVID()])

	# The loading window ends with net.StartGame (introloading.py); the game window sends the enter.
	net.StartGame()
	var entered := await _pump_until(func() -> bool: return s.m_strPhase == "Game", 15000)
	_check(entered and main.calls.has("SetGamePhase"), "%s: the enter reaches the game phase" % transport)
	_check(net.IsConnect() == 1 and s.IsPM2V1() == pm2v1, "%s: still connected on the same transport" % transport)

	net.Disconnect()
	_check(net.IsConnect() == 0 and s.m_strPhase == "OffLine", "%s: Disconnect leaves the stream offline" % transport)
	for w in [CPythonNetworkStream.PHASE_WINDOW_LOGIN, CPythonNetworkStream.PHASE_WINDOW_SELECT,
			CPythonNetworkStream.PHASE_WINDOW_CREATE, CPythonNetworkStream.PHASE_WINDOW_EMPIRE]:
		net.SetPhaseWindow(w, 0)
	net.SetAccountConnectorHandler(0)
	net.SetHandler(0)
	s.SetLoadingState(false)
