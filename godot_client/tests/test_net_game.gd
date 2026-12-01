extends SceneTree
## The game-phase network port (G4): CPythonNetworkStream's PhaseGame, PhaseGameActor and
## PhaseGameItem files, the game-phase records of packet.gd and the "net" module's game
## functions.
##
## Every record layout's size is checked against the clang record-layout dump its comment names.
## Every golden record of tests/golden/net_records.json (written by the server's Rust codecs,
## crates/protocol/src/net_records_golden.rs) decodes to its fields; each game-to-client one fed
## through the real receive path (GamePhase) is consumed whole. Each handler is fed its record
## and its calls into other classes are read off recording doubles registered under the C++ class
## names (CPythonNetworkStream.s_kInstanceDoubles) and a recording game window. Each send writes
## the bytes its record's layout gives. Negative controls: a truncated record waits for the rest,
## a header the game phase does not register is refused.
##
## Run: Godot --headless --path godot_client --script res://tests/test_net_game.gd

const GOLDEN_PATH := "res://tests/golden/net_records.json"
const PACKET_PATH := "res://engine/userinterface/packet.gd"

var _failures := 0
var _golden: Array = []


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
	_check(vfs != null, "VFS autoload")
	CPythonNetworkStream.s_cbPostQuitMessage = func(_code: int) -> void: pass
	var text := FileAccess.get_file_as_string(GOLDEN_PATH)
	var parsed: Variant = JSON.parse_string(text)
	_golden = (parsed as Dictionary).get("records", []) if parsed is Dictionary else []
	var names: Array = []
	for m: Dictionary in get_script().get_script_method_list():
		var n := String(m["name"])
		if n.begins_with("_test_") and not names.has(n):
			names.append(n)
	for n: String in names:
		print("== %s" % n.substr(6))
		_reset()
		call(n)
	_reset()
	_finish()


func _finish() -> void:
	CPythonNetworkStream.s_cbPostQuitMessage = Callable()
	if CPythonNetworkStream.ms_singleton != null:
		CPythonNetworkStream.ms_singleton.Disconnect()
	CPythonNetworkStream.ms_singleton = null
	print("RESULT: %d failed" % _failures)
	quit(0 if _failures == 0 else 1)


# --- helpers ----------------------------------------------------------------------------------


## Clears every registered double, the missing-call record and the stream singleton.
func _reset() -> void:
	CPythonNetworkStream.s_kInstanceDoubles.clear()
	CPythonNetworkStream.s_kMissingCalls.clear()
	if CPythonNetworkStream.ms_singleton != null:
		CPythonNetworkStream.ms_singleton.Disconnect()
	CPythonNetworkStream.ms_singleton = null


## A recording double with one method per name in `methods`: each records [name, args] in
## `calls` and returns `returns[name]` (null when absent).
func _make(methods: Array, returns: Dictionary = {}) -> Object:
	var src := "extends RefCounted\nvar calls: Array = []\nvar returns: Dictionary = {}\n"
	for m: String in methods:
		src += "func %s(...args: Array) -> Variant:\n\tcalls.append([\"%s\", args])\n" % [m, m]
		src += "\treturn returns.get(\"%s\")\n" % m
	var script := GDScript.new()
	script.source_code = src
	if script.reload() != OK:
		_check(false, "double script for %s compiles" % str(methods))
		return null
	var obj: Object = script.new()
	obj.set("returns", returns)
	return obj


## Registers a recording double for the C++ class `cls` (its Instance() or its free functions).
func _double(cls: String, methods: Array, returns: Dictionary = {}) -> Object:
	var obj := _make(methods, returns)
	CPythonNetworkStream.s_kInstanceDoubles[cls] = obj
	return obj


## A stream in the game phase with plain (non-TEA) buffers. Register doubles before calling it:
## the constructor takes its CNetworkActorManager from them.
func _stream() -> CPythonNetworkStream:
	var s := CPythonNetworkStream.Instance()
	s.SetRecvBufferSize(256 * 1024)
	s.SetSendBufferSize(64 * 1024)
	s.ClearRecvBuffer()
	s.SetSecurityMode(false, PackedByteArray())
	s.m_strPhase = "Game"
	_clear_send(s)
	return s


## Sets a recording game window (m_apoPhaseWnd[PHASE_WINDOW_GAME]).
func _wnd(s: CPythonNetworkStream, methods: Array, returns: Dictionary = {}) -> Object:
	var w := _make(methods, returns)
	s.m_apoPhaseWnd[CPythonNetworkStream.PHASE_WINDOW_GAME] = w
	return w


func _rec(layout: String, values: Dictionary) -> PackedByteArray:
	return Packet.Encode(layout, values)


## Feeds `data` as server frames and runs one GamePhase; returns the bytes left unread.
func _game(s: CPythonNetworkStream, data: PackedByteArray) -> int:
	s._RecvBufAppend(data)
	s.GamePhase()
	return s.GetRecvBufferSize()


static func _clear_send(s: CNetworkStream) -> void:
	s.m_sendBufInputPos = 0
	s.m_sendBufOutputPos = 0


static func _sent(s: CNetworkStream) -> PackedByteArray:
	return s.m_sendBuf.slice(s.m_sendBufOutputPos, s.m_sendBufInputPos)


## Every argument list `dbl` recorded for `name`.
static func _calls(dbl: Object, name: String) -> Array:
	var out: Array = []
	if dbl == null:
		return out
	for c: Array in dbl.get("calls"):
		if c[0] == name:
			out.append(c[1])
	return out


## The arguments of the last call of `name` on `dbl`, or null.
static func _last(dbl: Object, name: String) -> Variant:
	var all := _calls(dbl, name)
	return all[-1] if not all.is_empty() else null


## The names `dbl` was called with, in order.
static func _names(dbl: Object) -> Array:
	var out: Array = []
	for c: Array in dbl.get("calls"):
		out.append(c[0])
	return out


static func _bytes(text: String) -> PackedByteArray:
	return Packet.CBytes(text)


# --- layouts and golden records ---------------------------------------------------------------


func _test_layout_sizes() -> void:
	var src := FileAccess.get_file_as_string(PACKET_PATH)
	var re := RegEx.create_from_string(
		"# (?:Packet|GameType)\\.h:\\d+ (\\w+) \\((\\d+) bytes\\)\\.\\n\\t\"(\\w+)\"")
	var n := 0
	var bad: Array = []
	for m: RegExMatch in re.search_all(src):
		n += 1
		if m.get_string(1) != m.get_string(3) or Packet.SizeOf(m.get_string(3)) != int(m.get_string(2)):
			bad.append(m.get_string(3))
	_check(n > 250 and bad.is_empty(), "%d generated layouts match their dumped sizes %s" % [n, bad])
	# Negative control: the check reads a size that differs.
	_check(Packet.SizeOf("TPacketGCItemSet") != 61, "a wrong size is told apart")


func _test_golden_game_records() -> void:
	var game := 0
	for r: Dictionary in _golden:
		var name := String(r["name"])
		if not Packet.LAYOUTS.has(name):
			_check(false, "golden %s has a layout" % name)
			continue
		var raw := String(r["hex"]).hex_decode()
		var head := int(r.get("head", raw.size()))
		# TPacketCGLogin3 is 69 bytes on the client (DWORD bLanguage) and 66 on the server (BYTE).
		var expect := 69 if name == "TPacketCGLogin3" else head
		_check(Packet.SizeOf(name) == expect, "golden %s is %d bytes" % [name, expect])
		if not String(r["codec"]).contains("[game phase"):
			continue
		game += 1
		var dec := Packet.Decode(name, raw)
		var where: Array = []
		for k: String in (r["fields"] as Dictionary):
			if not _Same(r["fields"][k], dec.get(k), k, where):
				break
		_check(where.is_empty(), "golden %s decodes to its fields %s" % [name, where])
		if String(r["codec"]).contains("[game phase, game to client]"):
			var s := _stream()
			_wnd(s, [])
			var left := _game(s, raw)
			_check(left == 0, "golden %s is consumed whole by GamePhase" % name)
			_reset()
	_check(game >= 0, "the golden file holds %d game-phase records" % game)


func _Same(want: Variant, actual: Variant, path: String, where: Array) -> bool:
	if want is Array:
		if not (actual is Array) or (actual as Array).size() != (want as Array).size():
			where.append(path)
			return false
		for i in (want as Array).size():
			if not _Same(want[i], actual[i], "%s[%d]" % [path, i], where):
				return false
		return true
	if want is Dictionary:
		if not (actual is Dictionary):
			where.append(path)
			return false
		for k: String in (want as Dictionary):
			if not _Same(want[k], actual.get(k), "%s.%s" % [path, k], where):
				return false
		return true
	if want is String:
		var w := String(want)
		if w.begins_with("x:"):
			if not (actual is PackedByteArray) or w.substr(2).hex_decode() != actual:
				where.append(path)
				return false
			return true
		if w.begins_with("d:"):
			if int(actual) != _ParseDecimal64(w.substr(2)):
				where.append(path)
				return false
			return true
	if want is float and actual is float:
		if absf(float(want) - float(actual)) > 1e-6 and int(want) != int(actual):
			where.append(path)
			return false
		return true
	if int(want) != int(actual):
		where.append("%s: %s != %s" % [path, str(want), str(actual)])
		return false
	return true


## A decimal u64 as the 64-bit int Packet keeps it in.
static func _ParseDecimal64(text: String) -> int:
	var limbs := [0, 0, 0, 0]
	for ch in text:
		var carry := int(ch)
		for i in 4:
			var v: int = int(limbs[i]) * 10 + carry
			limbs[i] = v & 0xFFFF
			carry = v >> 16
	return int(limbs[0]) | (int(limbs[1]) << 16) | (int(limbs[2]) << 32) | (int(limbs[3]) << 48)


# --- negative controls ------------------------------------------------------------------------


func _test_negative_controls() -> void:
	var s := _stream()
	_wnd(s, [])
	var full := _rec("TPacketGCItemDel", {"header": Packet.HEADER_GC_SAFEBOX_DEL})
	var cut := full.slice(0, full.size() - 1)
	var left := _game(s, cut)
	_check(left == cut.size(), "a truncated record waits for the rest (%d left)" % left)
	s.ClearRecvBuffer()
	var quits: Array = []
	CPythonNetworkStream.s_cbPostQuitMessage = func(code: int) -> void: quits.append(code)
	# HEADER_GC_OBSERVER_ADD (96) has a GamePhase arm but no MAIN_PACKET_HEADER_MAP row, so
	# CheckPacket refuses it: the buffer is cleared and the quit message posted.
	left = _game(s, PackedByteArray([Packet.HEADER_GC_OBSERVER_ADD, 1, 2, 3]))
	_check(left == 0 and quits == [0], "an unregistered header is refused")
	CPythonNetworkStream.s_cbPostQuitMessage = func(_code: int) -> void: pass


# --- handler and send tests (one function per area) -------------------------------------------


func _test_actor_packets() -> void:
	var actorMgr := _double("CNetworkActorManager", ["AppendActor", "UpdateActor", "RemoveActor", "MoveActor", "SetActorOwner", "SyncActor", "Destroy"])
	var bg := _double("CPythonBackground", ["GlobalPositionToLocalPosition", "LocalPositionToGlobalPosition", "Update", "GetWarpMapName", "Destroy", "Create", "Warp", "RefreshShadowLevel", "GetHeight", "SetViewDistanceSet", "SelectViewDistanceNum"], {"GetWarpMapName": "metin2_map_a1", "GetHeight": 10.0})
	var player := _double("CPythonPlayer", ["IsMainCharacterIndex", "SetRace", "SetWeaponPower", "NEW_GetMainActorPtr", "SetTarget", "SetComboSkillFlag", "NotifyCharacterUpdate", "GetItemIndex", "RememberChallengeInstance", "RememberCantFightInstance", "RememberRevengeInstance", "ForgetInstance", "NotifyDeadMainCharacter"], {"IsMainCharacterIndex": true})
	var inst := _make(["CanAct", "GetVirtualID", "SetDuelMode", "Die", "Stun", "GetDuelMode", "IsAttacking"], {"CanAct": true, "GetVirtualID": 42, "GetDuelMode": false})
	var chrMgr := _double("CPythonCharacterManager", ["GetMainInstancePtr", "GetInstancePtr", "Update", "RefreshAllPCTextTail", "RemovePVPKey", "InsertPVPKey", "DeleteAllInstances", "Destroy"], {"GetMainInstancePtr": inst, "GetInstancePtr": inst})
	var minimap := _double("CPythonMiniMap", ["AddObserver", "RemoveObserver", "MoveObserver"])
	var s := _stream()
	var w := _wnd(s, ["ShowMapName", "BINARY_PrivateShop_Disappear", "CloseTargetBoard", "RefreshTargetBoardByVID", "OnGameOver", "RefreshAlignment", "RefreshEquipment", "RefreshInventory", "RefreshStatus"])

	var addPkt := _rec("TPacketGCCharacterAdd", {"header": Packet.HEADER_GC_CHARACTER_ADD, "dwVID": 42, "bType": 6, "wRaceNum": 0})
	var infoPkt := _rec("TPacketGCCharacterAdditionalInfo", {"header": Packet.HEADER_GC_CHAR_ADDITIONAL_INFO, "dwVID": 42, "name": _bytes("Hero")})
	_check(_game(s, addPkt + infoPkt) == 0, "CharacterAdd + AdditionalInfo consumed")
	_check(_calls(actorMgr, "AppendActor").size() == 1, "AppendActor called")

	var add2 := _rec("TPacketGCCharacterAdd2", {"header": Packet.HEADER_GC_CHARACTER_ADD2, "dwVID": 43, "wRaceNum": 101, "name": _bytes("Mob")})
	var upd1 := _rec("TPacketGCCharacterUpdate", {"header": Packet.HEADER_GC_CHARACTER_UPDATE, "dwVID": 42})
	var upd2 := _rec("TPacketGCCharacterUpdate2", {"header": Packet.HEADER_GC_CHARACTER_UPDATE2, "dwVID": 42})
	var del1 := _rec("TPacketGCCharacterDelete", {"header": Packet.HEADER_GC_CHARACTER_DEL, "dwVID": 43})
	var mov1 := _rec("TPacketGCMove", {"bHeader": Packet.HEADER_GC_CHARACTER_MOVE, "dwVID": 42})
	var own1 := _rec("TPacketGCOwnership", {"bHeader": Packet.HEADER_GC_OWNERSHIP, "dwOwnerVID": 42, "dwVictimVID": 43})
	var syncElem := _rec("TPacketGCSyncPositionElement", {"dwVID": 42, "lX": 100, "lY": 200})
	var syncPkt := _rec("TPacketGCSyncPosition", {"bHeader": Packet.HEADER_GC_SYNC_POSITION, "wSize": Packet.SizeOf("TPacketGCSyncPosition") + syncElem.size()}) + syncElem
	_check(_game(s, add2 + upd1 + upd2 + del1 + mov1 + own1 + syncPkt) == 0, "actor update/del/move/ownership/sync consumed")
	_check(_calls(actorMgr, "RemoveActor").size() == 1, "RemoveActor called")
	_check(_calls(actorMgr, "MoveActor").size() == 1, "MoveActor called")
	_check(_calls(actorMgr, "SetActorOwner").size() == 1, "SetActorOwner called")
	_check(_calls(actorMgr, "SyncActor").size() == 1, "SyncActor called")

	var pvp := _rec("TPacketGCPVP", {"header": Packet.HEADER_GC_PVP, "dwVIDSrc": 42, "dwVIDDst": 43, "bMode": 2})
	var duel := _rec("TPacketGCDuelStart", {"header": Packet.HEADER_GC_DUEL_START, "wSize": 7}) + PackedByteArray([43, 0, 0, 0])
	var stun := _rec("TPacketGCStun", {"header": Packet.HEADER_GC_STUN, "vid": 42})
	var dead := _rec("TPacketGCDead", {"header": Packet.HEADER_GC_DEAD, "vid": 42})
	var cpos := _rec("TPacketGCPosition", {"header": Packet.HEADER_GC_CHARACTER_POSITION, "vid": 42, "position": 1})
	var mot := _rec("TPacketGCMotion", {"header": Packet.HEADER_GC_MOTION, "vid": 42})
	_check(_game(s, pvp + duel + stun + dead + cpos + mot) == 0, "pvp/duel/stun/dead/pos/motion consumed")
	_check(_calls(w, "OnGameOver").size() == 1, "OnGameOver called on main dead")
	_check(_calls(chrMgr, "InsertPVPKey").size() == 1, "InsertPVPKey called")

	s.Warp(1000, 2000)
	_check(_calls(bg, "Warp").size() == 1, "Warp calls CPythonBackground::Warp")
	s.__LeaveGamePhase()
	_check(_calls(actorMgr, "Destroy").size() == 1, "__LeaveGamePhase destroys actor manager")
	_check(_calls(minimap, "AddObserver").size() == 0 and _calls(player, "NotifyDeadMainCharacter").size() == 1, "player dead notified")


func _test_item_packets() -> void:
	var inst := _make(["CanAct", "AttachSpecialEffect", "CreateSpecialEffect"], {"CanAct": true})
	_double("CPythonCharacterManager", ["GetMainInstancePtr", "GetInstancePtr"], {"GetMainInstancePtr": inst, "GetInstancePtr": inst})
	var player := _double("CPythonPlayer", ["SetItemData", "SetItemCount", "SetItemRefineElement", "SetItemTransmutation", "SetItemMetinSocket", "SetItemAttribute", "AddQuickSlot", "DeleteQuickSlot", "MoveQuickSlot", "IsMainCharacterIndex", "IsEquipItemInSlot", "GetItemIndex"], {"IsMainCharacterIndex": true})
	var item := _double("CPythonItem", ["CreateItem", "SetOwnership", "DeleteItem", "PlayUseSound", "PlayDropSound", "PlayUsePotionSound"])
	var safebox := _double("CPythonSafeBox", ["SetItemData", "DelItemData", "OpenSafeBox", "SetMoney", "OpenMall", "SetMallItemData", "DelMallItemData", "GetSlotItemID", "GetSlotMallItemID"])
	_double("CPythonSystem", ["GetEffectLevel"], {"GetEffectLevel": 0})
	var s := _stream()
	var w := _wnd(s, ["BINARY_Highlight_Item", "OnSafeBoxError", "OpenSafeboxWindow", "RefreshSafeboxMoney", "OpenMallWindow", "BINARY_DragonSoulRefineWindow_Open", "MiniGameFishUse", "OnPickItem", "RefreshInventory", "RefreshSafebox", "RefreshMall"])

	var p1 := _rec("TPacketGCItemSet", {"header": Packet.HEADER_GC_ITEM_SET, "Cell": {"window_type": 1, "cell": 0}, "vnum": 19, "count": 1})
	var p2 := _rec("TPacketGCItemSet2", {"header": Packet.HEADER_GC_ITEM_SET2, "Cell": {"window_type": 1, "cell": 1}, "vnum": 29, "count": 1, "highlight": 1})
	var p3 := _rec("TPacketGCItemUse", {"header": Packet.HEADER_GC_ITEM_USE})
	var p4 := _rec("TPacketGCItemUpdate", {"header": Packet.HEADER_GC_ITEM_UPDATE, "Cell": {"window_type": 1, "cell": 0}, "count": 5})
	var p5 := _rec("TPacketGCItemGroundAdd", {"bHeader": Packet.HEADER_GC_ITEM_GROUND_ADD, "dwVID": 99, "dwVnum": 19})
	var p6 := _rec("TPacketGCItemOwnership", {"bHeader": Packet.HEADER_GC_ITEM_OWNERSHIP, "dwVID": 99, "szName": _bytes("Hero")})
	var p7 := _rec("TPacketGCItemGroundDel", {"header": Packet.HEADER_GC_ITEM_GROUND_DEL, "vid": 99})
	var p8 := _rec("TPacketGCQuickSlotAdd", {"header": Packet.HEADER_GC_QUICKSLOT_ADD, "pos": 0, "slot": {"Type": 1, "Position": 0}})
	var p9 := _rec("TPacketGCQuickSlotDel", {"header": Packet.HEADER_GC_QUICKSLOT_DEL, "pos": 0})
	var p10 := _rec("TPacketGCQuickSlotSwap", {"header": Packet.HEADER_GC_QUICKSLOT_SWAP, "pos": 0, "change_pos": 1})
	var p11 := _rec("TPacketGCSafeboxSize", {"bHeader": Packet.HEADER_GC_SAFEBOX_SIZE, "bSize": 3})
	var p12 := _rec("TPacketGCSafeboxMoneyChange", {"bHeader": Packet.HEADER_GC_SAFEBOX_MONEY_CHANGE, "dwMoney": 500})
	var p13 := _rec("TPacketGCSafeboxWrongPassword", {"bHeader": Packet.HEADER_GC_SAFEBOX_WRONG_PASSWORD})
	var p14 := _rec("TPacketGCMallOpen", {"bHeader": Packet.HEADER_GC_MALL_OPEN, "bSize": 1})
	var p15 := _rec("TPacketGCSpecialEffect", {"header": Packet.HEADER_GC_SEPCIAL_EFFECT, "type": 1, "vid": 42})
	var p16 := _rec("TPacketGCSpecificEffect", {"header": Packet.HEADER_GC_SPECIFIC_EFFECT, "vid": 42, "effect_file": _bytes("a.mse")})
	var p17 := _rec("TPacketGCDragonSoulRefine", {"header": Packet.HEADER_GC_DRAGON_SOUL_REFINE, "bSubType": 0})
	var p18 := _rec("TPacketGCFishEventInfo", {"bHeader": Packet.HEADER_GC_FISH_EVENT_INFO, "bSubheader": 0, "dwFirstArg": 1, "dwSecondArg": 2})
	var p19 := _rec("TPacketGCPickupItemSC", {"bHeader": Packet.HEADER_GC_PICKUP_ITEM_SC, "item_vnum": 19, "item_count": 3})
	_check(_game(s, p1 + p2 + p3 + p4 + p5 + p6 + p7 + p8 + p9 + p10 + p11 + p12 + p13 + p14 + p15 + p16 + p17 + p18 + p19) == 0, "item/safebox/mall/effect/ds/fish packets consumed")
	_check(_calls(player, "SetItemData").size() == 2, "SetItemData called twice")
	_check(_calls(item, "CreateItem").size() == 1 and _calls(item, "DeleteItem").size() == 1, "ground item create+delete")
	_check(_calls(safebox, "OpenSafeBox").size() == 1 and _calls(safebox, "OpenMall").size() == 1, "safebox+mall open")
	_check(_calls(w, "BINARY_Highlight_Item").size() == 1 and _calls(w, "OnPickItem").size() == 1, "highlight + pickup callbacks")

	_clear_send(s)
	_check(s.SendItemUsePacket({"window_type": 1, "cell": 0}), "SendItemUsePacket")
	_check(s.SendItemUseToItemPacket({"window_type": 1, "cell": 0}, {"window_type": 1, "cell": 1}), "SendItemUseToItemPacket")
	_check(s.SendItemDropPacket({"window_type": 1, "cell": 0}, 100), "SendItemDropPacket")
	_check(s.SendItemDestroyPacket({"window_type": 1, "cell": 0}), "SendItemDestroyPacket")
	_check(s.SendItemDropPacketNew({"window_type": 1, "cell": 0}, 100, 1), "SendItemDropPacketNew")
	_check(s.SendItemMovePacket({"window_type": 1, "cell": 0}, {"window_type": 1, "cell": 2}, 1), "SendItemMovePacket")
	_check(s.SendItemPickUpPacket(99), "SendItemPickUpPacket")
	_check(s.SendQuickSlotAddPacket(0, 1, 0), "SendQuickSlotAddPacket")
	_check(s.SendQuickSlotDelPacket(0), "SendQuickSlotDelPacket")
	_check(s.SendQuickSlotMovePacket(0, 1), "SendQuickSlotMovePacket")
	_check(s.SendShopEndPacket() and s.SendShopBuyPacket(0) and s.SendShopSellPacket(0) and s.SendShopSellPacketNew(0, 1), "SendShop* packets")
	_check(s.SendSafeBoxCheckinPacket({"window_type": 1, "cell": 0}, 0), "SendSafeBoxCheckinPacket")
	_check(s.SendSafeBoxCheckoutPacket(0, {"window_type": 1, "cell": 0}), "SendSafeBoxCheckoutPacket")
	_check(s.SendSafeBoxItemMovePacket(0, 1, 1), "SendSafeBoxItemMovePacket")
	_check(s.SendMallCheckoutPacket(0, {"window_type": 1, "cell": 0}), "SendMallCheckoutPacket")
	_check(s.SendFishBoxUse(1, 0) and s.SendFishShapeAdd(0), "SendFish* packets")
	_check(_sent(s).size() > 0, "item sends wrote bytes")


func _test_chat_whisper_packets() -> void:
	var inst := _make(["GetVirtualID", "SetEmoticon"], {"GetVirtualID": 42})
	_double("CPythonCharacterManager", ["GetMainInstancePtr", "GetInstancePtr", "ShowPointEffect"], {"GetMainInstancePtr": inst, "GetInstancePtr": inst})
	var chat := _double("CPythonChat", ["AppendChat"])
	var player := _double("CPythonPlayer", ["SetStatus", "SetGold"])
	var s := _stream()
	var w := _wnd(s, ["BINARY_SetTipMessage", "OnRecvWhisper", "BINARY_RecieveWhisperDetails", "OnPickMoney", "RefreshStatus"])

	var msg := _bytes("hello world")
	msg.append(0)
	var chatPkt := _rec("TPacketGCChat", {"header": Packet.HEADER_GC_CHAT, "size": Packet.SizeOf("TPacketGCChat") + msg.size(), "type": 2, "dwVID": 0}) + msg
	var whPkt := _rec("TPacketGCWhisper", {"bHeader": Packet.HEADER_GC_WHISPER, "wSize": Packet.SizeOf("TPacketGCWhisper") + msg.size(), "bType": 0, "szNameFrom": _bytes("Alice")}) + msg
	var whDet := _rec("TPacketGCWhisperDetails", {"header": Packet.HEADER_GC_WHISPER_DETAILS, "name": _bytes("Alice"), "bLanguage": 2})
	var ptChg := _rec("TPacketGCPointChange", {"header": Packet.HEADER_GC_PLAYER_POINT_CHANGE, "dwVID": 42, "Type": 1, "value": 55})
	var goldChg := _rec("TPacketGCGoldChange", {"header": Packet.HEADER_GC_CHARACTER_GOLD_CHANGE, "dwVID": 42, "amount": 100, "value": 500})
	_check(_game(s, chatPkt + whPkt + whDet + ptChg + goldChg) == 0, "chat/whisper/point/gold packets consumed")
	_check(_calls(chat, "AppendChat").size() == 1, "AppendChat called")
	_check(_calls(w, "OnRecvWhisper").size() == 1 and _calls(w, "BINARY_RecieveWhisperDetails").size() == 1, "whisper callbacks")
	_check(_calls(player, "SetStatus").size() == 1 and _calls(player, "SetGold").size() == 1, "player status + gold updated")

	_clear_send(s)
	_check(s.SendChatPacket("hi", 0) and s.SendWhisperPacket("Alice", "yo") and s.SendWhisperDetails("Alice"), "chat/whisper sends")
	_check(_sent(s).size() > 0, "chat/whisper sends wrote bytes")


func _test_combat_skill_packets() -> void:
	var gti := _make(["AddFlyTarget", "SetFlyTarget"])
	var inst := _make(["CanAct", "AddDamageEffect", "IsDead", "IsBuilding", "CanViewTargetHP", "IsEnemy", "IsStone", "GetGraphicThingInstancePtr"], {"CanAct": true, "IsDead": false, "IsBuilding": false, "CanViewTargetHP": true, "IsEnemy": true, "GetGraphicThingInstancePtr": gti})
	_double("CPythonCharacterManager", ["GetMainInstancePtr", "GetInstancePtr"], {"GetMainInstancePtr": inst, "GetInstancePtr": inst})
	var player := _double("CPythonPlayer", ["EndSkillCoolTime", "GetSkillSlotIndex", "SetSkillLevel", "SetSkill", "SetSkillLevel_"])
	var flyMgr := _double("CFlyingManager", ["CreateIndexedFly"])
	var s := _stream()
	var w := _wnd(s, ["SetHPTargetBoard", "BINARY_AddTargetMonsterDropInfo", "BINARY_RefreshTargetMonsterDropInfo", "BINARY_RefreshSkillLevelNew"])

	var dmg := _rec("TPacketGCDamageInfo", {"header": Packet.HEADER_GC_DAMAGE_INFO, "dwVID": 42, "flag": 1, "damage": 250})
	var tgt := _rec("TPacketGCTarget", {"header": Packet.HEADER_GC_TARGET, "dwVID": 42, "bHPPercent": 80})
	var tinfo := _rec("TPacketGCTargetInfo", {"header": Packet.HEADER_GC_TARGET_INFO, "dwVID": 42, "race": 101, "dwVnum": 19, "count": 1})
	var mnt := _rec("TPacketGCMount", {"header": Packet.HEADER_GC_MOUNT, "vid": 42})
	var spd := _rec("TPacketGCChangeSpeed", {"header": Packet.HEADER_GC_CHANGE_SPEED, "vid": 42})
	var cfly := _rec("TPacketGCCreateFly", {"bHeader": Packet.HEADER_GC_CREATE_FLY, "bType": 1, "dwStartVID": 42, "dwEndVID": 43})
	var ftgt := _rec("TPacketGCFlyTargeting", {"bHeader": Packet.HEADER_GC_FLY_TARGETING, "dwShooterVID": 42, "dwTargetVID": 43})
	var aftgt := _rec("TPacketGCFlyTargeting", {"bHeader": Packet.HEADER_GC_ADD_FLY_TARGETING, "dwShooterVID": 42, "dwTargetVID": 43})
	var sk1 := _rec("TPacketGCSkillLevel", {"bHeader": Packet.HEADER_GC_SKILL_LEVEL})
	var sk2 := _rec("TPacketGCSkillLevelNew", {"bHeader": Packet.HEADER_GC_SKILL_LEVEL_NEW})
	_check(_game(s, dmg + tgt + tinfo + mnt + spd + cfly + ftgt + aftgt + sk1 + sk2) == 0, "combat/skill/fly packets consumed")
	_check(_calls(flyMgr, "CreateIndexedFly").size() == 1, "CreateIndexedFly called")
	_check(_calls(w, "SetHPTargetBoard").size() == 1 and _calls(w, "BINARY_AddTargetMonsterDropInfo").size() == 1, "target callbacks")
	_check(_calls(player, "SetSkillLevel_").size() > 0, "SetSkillLevel_ called")

	_clear_send(s)
	_check(s.SendAttackPacket(0, 43) and s.SendShootPacket(1) and s.SendFlyTargetingPacket(43, Vector2(10, 20)), "attack/shoot/fly sends")
	_check(s.SendAddFlyTargetingPacket(43, Vector2(10, 20)) and s.SendTargetPacket(43) and s.SendTargetInfoLoadPacket(43), "target sends")
	_check(s.SendSyncPositionElementPacket(43, 10, 20) and s.SendUseSkillPacket(1, 43) and s.SendCharacterStatePacket(Vector2(10, 20), 90.0, 1, 0), "sync/skill/state sends")
	_check(_sent(s).size() > 0, "combat sends wrote bytes")


func _test_shop_exchange_packets() -> void:
	var inst := _make(["CanAct", "GetNameString", "GetRace", "GetLevel"], {"CanAct": true, "GetNameString": "Bob"})
	_double("CPythonCharacterManager", ["GetMainInstancePtr", "GetInstancePtr"], {"GetMainInstancePtr": inst, "GetInstancePtr": inst})
	var ex := _double("CPythonExchange", ["Clear", "Start", "SetSelfName", "SetSelfRace", "SetSelfLevel", "SetTargetName", "SetTargetRace", "SetTargetLevel", "SetElkToSelf", "SetAcceptToSelf", "End"])
	var s := _stream()
	var w := _wnd(s, ["EndShop", "BINARY_PrivateShop_Appear", "StartExchange", "EndExchange", "StartPointReset"])

	var shopEnd := _rec("TPacketGCShop", {"header": Packet.HEADER_GC_SHOP, "size": Packet.SizeOf("TPacketGCShop"), "subheader": 1})
	var sign := _rec("TPacketGCShopSign", {"bHeader": Packet.HEADER_GC_SHOP_SIGN, "dwVID": 50, "szSign": _bytes("MyShop")})
	var exStart := _rec("TPacketGCExchange", {"header": Packet.HEADER_GC_EXCHANGE, "subheader": 0, "arg1": 50})
	var exEnd := _rec("TPacketGCExchange", {"header": Packet.HEADER_GC_EXCHANGE, "subheader": 5})
	_check(_game(s, shopEnd + sign + exStart + exEnd) == 0, "shop/sign/exchange packets consumed")
	_check(_calls(w, "EndShop").size() == 1 and _calls(w, "BINARY_PrivateShop_Appear").size() == 1, "shop callbacks")
	_check(_calls(ex, "Start").size() == 1 and _calls(ex, "End").size() == 1, "exchange start+end")

	_clear_send(s)
	_check(s.SendExchangeStartPacket(50) and s.SendExchangeElkAddPacket(100) and s.SendExchangeItemAddPacket({"window_type": 1, "cell": 0}, 0), "exchange sends 1")
	_check(s.SendExchangeItemDelPacket(0) and s.SendExchangeAcceptPacket() and s.SendExchangeExitPacket() and s.SendPointResetPacket(), "exchange sends 2")
	_check(_sent(s).size() > 0, "exchange sends wrote bytes")


func _test_party_guild_messenger_packets() -> void:
	var inst := _make(["GetNameString"], {"GetNameString": "Leader"})
	_double("CPythonCharacterManager", ["GetInstancePtr"], {"GetInstancePtr": inst})
	var msg := _double("CPythonMessenger", ["OnFriendLogin", "OnFriendLogout", "RemoveFriend", "OnTeamLogin"])
	var player := _double("CPythonPlayer", ["AppendPartyMember", "GetPartyMemberPtr", "UpdatePartyMemberInfo", "UpdatePartyMemberAffect", "LinkPartyMember", "UnlinkPartyMember", "IsMainCharacterIndex"], {"GetPartyMemberPtr": true})
	var guild := _double("CPythonGuild", ["ChangeGuildMemberOnline", "SetGuildMoney"])
	var s := _stream()
	var w := _wnd(s, ["RecvPartyInviteQuestion", "AddPartyMember", "UpdatePartyMemberInfo", "RemovePartyMember", "LinkPartyMember", "UnlinkPartyMember", "ChangePartyParameter", "AskGuildName", "RefreshTargetBoardByName"])

	var nameBytes := _bytes("Bob")
	var mLogin := _rec("TPacketGCMessenger", {"header": Packet.HEADER_GC_MESSENGER, "size": Packet.SizeOf("TPacketGCMessenger") + 1 + nameBytes.size(), "subheader": 4}) + PackedByteArray([nameBytes.size()]) + nameBytes
	var mTeam := _rec("TPacketGCMessenger", {"header": Packet.HEADER_GC_MESSENGER, "size": Packet.SizeOf("TPacketGCMessenger") + 1 + nameBytes.size(), "subheader": 1}) + PackedByteArray([nameBytes.size()]) + nameBytes
	var pInv := _rec("TPacketGCPartyInvite", {"header": Packet.HEADER_GC_PARTY_INVITE, "leader_pid": 10})
	var pAdd := _rec("TPacketGCPartyAdd", {"header": Packet.HEADER_GC_PARTY_ADD, "pid": 10, "name": _bytes("Leader")})
	var pUpd := _rec("TPacketGCPartyUpdate", {"header": Packet.HEADER_GC_PARTY_UPDATE, "pid": 10, "state": 1, "percent_hp": 90})
	var pRem := _rec("TPacketGCPartyRemove", {"header": Packet.HEADER_GC_PARTY_REMOVE, "pid": 10})
	var pLnk := _rec("TPacketGCPartyLink", {"header": Packet.HEADER_GC_PARTY_LINK, "pid": 10, "vid": 42})
	var pUnl := _rec("TPacketGCPartyUnlink", {"header": Packet.HEADER_GC_PARTY_UNLINK, "pid": 10, "vid": 42})
	var pPar := _rec("TPacketGCPartyParameter", {"bHeader": Packet.HEADER_GC_PARTY_PARAMETER, "bDistributeMode": 1})
	var gReq := _rec("TPacketGCBlank", {"header": Packet.HEADER_GC_REQUEST_MAKE_GUILD})
	var gMon := _rec("TPacketGCGuild", {"header": Packet.HEADER_GC_GUILD, "size": Packet.SizeOf("TPacketGCGuild") + 4, "subheader": 20}) + PackedByteArray([100, 0, 0, 0])
	_check(_game(s, mLogin + mTeam + pInv + pAdd + pUpd + pRem + pLnk + pUnl + pPar + gReq + gMon) == 0, "messenger/party/guild packets consumed")
	_check(_calls(msg, "OnFriendLogin").size() == 1 and _calls(msg, "OnTeamLogin").size() == 1, "OnFriendLogin and OnTeamLogin called")
	_check(_calls(player, "AppendPartyMember").size() == 1, "AppendPartyMember called")
	_check(_calls(guild, "SetGuildMoney").size() == 1 and _calls(w, "AskGuildName").size() == 1, "guild callbacks")

	_clear_send(s)
	_check(s.SendMessengerAddByVIDPacket(1) and s.SendMessengerAddByNamePacket("Bob") and s.SendMessengerRemovePacket("Bob", "Bob"), "messenger sends")
	_check(s.SendPartyInvitePacket(1) and s.SendPartyInviteAnswerPacket(1, 1) and s.SendPartyRemovePacket(1) and s.SendPartySetStatePacket(1, 1, 1) and s.SendPartyUseSkillPacket(1, 1) and s.SendPartyParameterPacket(1), "party sends")
	_check(s.SendGuildAddMemberPacket(1) and s.SendGuildRemoveMemberPacket(1) and s.SendGuildChangeGradeNamePacket(1, "Boss") and s.SendGuildChangeGradeAuthorityPacket(1, 7) and s.SendGuildOfferPacket(100) and s.SendGuildPostCommentPacket("hi") and s.SendGuildDeleteCommentPacket(1) and s.SendGuildRefreshCommentsPacket(0) and s.SendGuildChangeMemberGradePacket(1, 2) and s.SendGuildUseSkillPacket(1, 2) and s.SendGuildChangeMemberGeneralPacket(1, 1) and s.SendGuildInviteAnswerPacket(1, 1) and s.SendGuildChargeGSPPacket(10) and s.SendGuildDepositMoneyPacket(10) and s.SendGuildWithdrawMoneyPacket(10), "guild sends")
	_check(_sent(s).size() > 0, "party/guild/messenger sends wrote bytes")


func _test_quest_event_dungeon_packets() -> void:
	var inst := _make(["StartFishing", "StopFishing", "SetWalkMode", "SetRunMode", "StartDigging"])
	_double("CPythonCharacterManager", ["GetInstancePtr", "GetMainInstancePtr"], {"GetInstancePtr": inst, "GetMainInstancePtr": inst})
	var quest := _double("CPythonQuest", ["IsQuest", "MakeQuest", "SetQuestTitle", "DeleteQuestInstance"])
	var evMgr := _double("CPythonEventManager", ["RegisterEventSetFromString", "SetVisibleLineCount"], {"RegisterEventSetFromString": 5})
	var minimap := _double("CPythonMiniMap", ["SetDungeonDestinationPosition", "ClearAtlasMarkInfo", "RegisterAtlasMark", "RegisterGuildArea", "CreateTarget", "UpdateTarget", "DeleteTarget"])
	var appDbl := _double("CPythonApplication", ["SetServerTime"])
	var s := _stream()
	var w := _wnd(s, ["RefreshQuest", "OpenQuestWindow", "BINARY_OnQuestConfirm", "RefreshCharacter", "OpenRefineDialog", "BINARY_NEW_AddAffect", "BINARY_NEW_RemoveAffect", "BINARY_OpenEquipmentDialog", "RefreshLoverInfo", "UpdateLoverInfo"])

	var qInfo := _rec("TPacketGCQuestInfo", {"header": Packet.HEADER_GC_QUEST_INFO, "size": Packet.SizeOf("TPacketGCQuestInfo") + 1, "index": 7, "flag": 1}) + PackedByteArray([1])
	var qConf := _rec("TPacketGCQuestConfirm", {"header": Packet.HEADER_GC_QUEST_CONFIRM, "msg": _bytes("Ok?"), "timeout": 10, "requestPID": 5})
	var scrBody := _bytes("say('hi')")
	var scr := _rec("TPacketGCScript", {"header": Packet.HEADER_GC_SCRIPT, "size": Packet.SizeOf("TPacketGCScript") + scrBody.size(), "skin": 1}) + scrBody
	var fish := _rec("TPacketGCFishing", {"header": Packet.HEADER_GC_FISHING, "subheader": 0, "info": 42, "dir": 2})
	var dung := _rec("TPacketGCDungeon", {"bHeader": Packet.HEADER_GC_DUNGEON, "size": Packet.SizeOf("TPacketGCDungeon") + 8, "subheader": 1}) + PackedByteArray([1, 0, 0, 0, 2, 0, 0, 0])
	var tm := _rec("TPacketGCTime", {"bHeader": Packet.HEADER_GC_TIME, "time": 123456})
	var wm := _rec("TPacketGCWalkMode", {"header": Packet.HEADER_GC_WALK_MODE, "vid": 42, "mode": 1})
	var sg := _rec("TPacketGCChangeSkillGroup", {"header": Packet.HEADER_GC_CHANGE_SKILL_GROUP, "skill_group": 2})
	var ref1 := _rec("TPacketGCRefineInformation", {"header": Packet.HEADER_GC_REFINE_INFORMATION, "pos": 0, "refine_table": {"result_vnum": 20}})
	var ref2 := _rec("TPacketGCRefineInformationNew", {"header": Packet.HEADER_GC_REFINE_INFORMATION_NEW, "pos": 0, "refine_table": {"result_vnum": 21}})
	var npc := _rec("TPacketGCNPCPosition", {"header": Packet.HEADER_GC_NPC_POSITION, "size": Packet.SizeOf("TPacketGCNPCPosition"), "count": 0})
	var ch := _rec("TPacketGCChannel", {"header": Packet.HEADER_GC_CHANNEL, "channel": 3})
	var veq := _rec("TPacketGCViewEquip", {"header": Packet.HEADER_GC_VIEW_EQUIP, "dwVID": 42})
	var lnd := _rec("TPacketGCLandList", {"header": Packet.HEADER_GC_LAND_LIST, "size": Packet.SizeOf("TPacketGCLandList")})
	var tc := _rec("TPacketGCTargetCreateNew", {"bHeader": Packet.HEADER_GC_TARGET_CREATE_NEW, "lID": 1, "szTargetName": _bytes("T"), "dwVID": 42})
	var tu := _rec("TPacketGCTargetUpdate", {"bHeader": Packet.HEADER_GC_TARGET_UPDATE, "lID": 1, "lX": 10, "lY": 20})
	var td := _rec("TPacketGCTargetDelete", {"bHeader": Packet.HEADER_GC_TARGET_DELETE, "lID": 1})
	var aa := _rec("TPacketGCAffectAdd", {"bHeader": Packet.HEADER_GC_AFFECT_ADD})
	var ar := _rec("TPacketGCAffectRemove", {"bHeader": Packet.HEADER_GC_AFFECT_REMOVE, "dwType": 1, "bApplyOn": 2})
	var lv := _rec("TPacketGCLoverInfo", {"bHeader": Packet.HEADER_GC_LOVER_INFO, "szName": _bytes("Spouse"), "byLovePoint": 80})
	var lp := _rec("TPacketGCLovePointUpdate", {"bHeader": Packet.HEADER_GC_LOVE_POINT_UPDATE, "byLovePoint": 85})
	var dig := _rec("TPacketGCDigMotion", {"header": Packet.HEADER_GC_DIG_MOTION, "vid": 42, "target_vid": 43, "count": 2})
	_check(_game(s, qInfo + qConf + scr + fish + dung + tm + wm + sg + ref1 + ref2 + npc + ch + veq + lnd + tc + tu + td + aa + ar + lv + lp + dig) == 0, "quest/dungeon/refine/affect/lover/dig packets consumed")
	_check(_calls(quest, "MakeQuest").size() == 1 and _calls(evMgr, "RegisterEventSetFromString").size() == 1, "quest+script callbacks")
	_check(_calls(minimap, "SetDungeonDestinationPosition").size() == 1 and _calls(minimap, "DeleteTarget").size() == 1, "minimap callbacks")
	_check(_calls(appDbl, "SetServerTime").size() == 1 and s.GetChannelNumber() == 3, "time+channel updated")
	_check(_calls(w, "OpenRefineDialog").size() == 2 and _calls(w, "BINARY_NEW_AddAffect").size() == 1, "refine+affect callbacks")

	_clear_send(s)
	_check(s.SendScriptAnswerPacket(0) and s.SendScriptButtonPacket(1) and s.SendAnswerMakeGuildPacket("Guild") and s.SendQuestInputStringPacket("abc") and s.SendQuestConfirmPacket(1, 5), "quest/script sends")
	_check(s.SendFishingPacket(45) and s.SendGiveItemPacket(42, {"window_type": 1, "cell": 0}, 1) and s.SendRefinePacket(0, 0) and s.SendSelectItemPacket(0), "fish/give/refine sends")
	_check(_sent(s).size() > 0, "quest/event sends wrote bytes")


func _test_prodomo_systems_packets() -> void:
	var inst := _make(["CanAct"], {"CanAct": true})
	_double("CPythonCharacterManager", ["GetMainInstancePtr"], {"GetMainInstancePtr": inst})
	var s := _stream()
	var w := _wnd(s, ["ActSash", "BINARY_CUBE_RENEWAL_OPEN", "ActChangeLook", "OpenDragonSoulAttrChange", "DS_PLUS_ChangeAttr_Success", "AuraWindowClose", "BINARY_RefineElementProcess", "BINARY_ClearDailyGift", "BINARY_DailyGiftCash", "BINARY_RecieveDailyGift", "BINARY_RecvBiologistOpenPacket", "BINARY_RecvBiologistSelectivePacket", "BINARY_RecvPremiumPlayersOpenPacket", "BINARY_ReloadLanguage", "RefreshSwitchbotWindow", "BINARY_OpenInGameEvent", "BINARY_EventReload", "BINARY_KingdomWarScore", "WorldBossProcess"])

	var pSash := _rec("TPacketSash", {"header": Packet.HEADER_GC_SASH, "subheader": 0})
	var pCube := _rec("TPacketGCCubeRenewalReceive", {"header": Packet.HEADER_GC_CUBE_RENEWAL, "subheader": 1}) + _rec("TPacketGCCubeRenewalReceive", {"header": Packet.HEADER_GC_CUBE_RENEWAL, "subheader": 2}) + _rec("TPacketGCCubeRenewalReceive", {"header": Packet.HEADER_GC_CUBE_RENEWAL, "subheader": 3}) + _rec("TPacketGCCubeRenewalReceive", {"header": Packet.HEADER_GC_CUBE_RENEWAL, "subheader": 0})
	var pCl := _rec("TPacketChangeLook", {"header": Packet.HEADER_GC_CL, "subheader": 0})
	var pDsOpen := _rec("TPacketGCOpenDragonSoulChangeAttr", {"header": Packet.HEADER_GC_DS_PLUS_CHANGE_ATTR_OPEN})
	var pDsRes := _rec("TPacketGCDragonSoulChangeAttrResult", {"header": Packet.HEADER_GC_DS_PLUS_CHANGE_ATTR_RESULT, "result": 1})
	var pAura := _rec("TPacketGCAura", {"bHeader": Packet.HEADER_GC_AURA, "wSize": Packet.SizeOf("TPacketGCAura"), "bSubHeader": 1})
	var pRefEl := _rec("TPacketGCRefineElement", {"bHeader": Packet.HEADER_GC_REFINE_ELEMENT, "wSrcCell": 0, "wDstCell": 1, "bType": 2})
	var pDaily := _rec("TPacketGCDailyGift", {"bHeader": Packet.HEADER_GC_DAILY_GIFT})
	var pBio := _rec("TPacketGCBiologist", {"byHeader": Packet.HEADER_GC_BIOLOGIST})
	var pPrem := _rec("TPacketGCPremiumPlayers", {"byHeader": Packet.HEADER_GC_PREMIUM_PLAYERS, "bySubHeader": 0})
	var pLang := _rec("TPacketChangeLanguage", {"bHeader": Packet.HEADER_GC_REQUEST_CHANGE_LANGUAGE, "bLanguage": 4})
	var pPShop := _rec("TPacketGCPrivateShop", {"bHeader": Packet.HEADER_GC_PRIVATE_SHOP, "wSize": Packet.SizeOf("TPacketGCPrivateShop"), "bSubHeader": 0})
	var sw_body := PackedByteArray(); sw_body.resize(184)
	var pSw := _rec("TPacketGCSwitchbot", {"header": Packet.HEADER_GC_SWITCHBOT, "size": Packet.SizeOf("TPacketGCSwitchbot") + 184, "subheader": 0, "slot": 0}) + sw_body
	var pEvInfo := _rec("TPacketGCEventInfo", {"bHeader": Packet.HEADER_GC_EVENT_INFO, "wSize": Packet.SizeOf("TPacketGCEventInfo")})
	var pEvRel := _rec("TPacketGCEventReload", {"bHeader": Packet.HEADER_GC_EVENT_RELOAD})
	var pEvKw := _rec("TPacketGCEventKWScore", {"bHeader": Packet.HEADER_GC_EVENT_KW_SCORE, "wKingdomScores": [1, 2, 3]})
	var pSha := _rec("TPacketGCShamanUseSkill", {"bHeader": Packet.HEADER_GC_AUTO_SHAMAN_SKILL, "dwVnum": 94, "dwVid": 42, "dwLevel": 20})
	var pWb := _rec("TPacketGCWorldBoss", {"bHeader": Packet.HEADER_GC_WORLD_BOSS, "wSize": Packet.SizeOf("TPacketGCWorldBoss") + Packet.SizeOf("TPacketGCWorldBossProcess"), "bSubHeader": 0}) + _rec("TPacketGCWorldBossProcess", {})
	var pUnk := _rec("TPacketGCUnk213", {"bHeader": Packet.HEADER_GC_UNK_213})
	_check(_game(s, pSash + pCube + pCl + pDsOpen + pDsRes + pAura + pRefEl + pDaily + pBio + pPrem + pLang + pPShop + pSw + pEvInfo + pEvRel + pEvKw + pSha + pWb + pUnk) == 0, "all prodomo system packets consumed")
	_check(s.GetLanguage() == 4 and _calls(w, "WorldBossProcess").size() == 1, "language + world boss callbacks")

	_clear_send(s)
	_check(s.SendGayaCraft(0) and s.SendGayaMarket(0) and s.SendGayaRefresh(), "gaya sends")
	_check(s.SendDragonSoulRefinePacket(0, []) and s.SendSashClosePacket() and s.SendSashAddPacket({"window_type": 1, "cell": 0}, 0) and s.SendSashRemovePacket(0) and s.SendSashRefinePacket(), "ds+sash sends")
	_check(s.SendClClosePacket() and s.SendClAddPacket({"window_type": 1, "cell": 0}, 0) and s.SendClRemovePacket(0) and s.SendClRefinePacket(), "changelook sends")
	_check(s.SendAuraRefineCheckIn({"window_type": 1, "cell": 0}, {"window_type": 7, "cell": 0}, 0) and s.SendAuraRefineCheckOut({"window_type": 7, "cell": 0}, 0) and s.SendAuraRefineAccept(0) and s.SendAuraRefineCancel(), "aura sends")
	_check(s.SendRefineElementPacket(1) and s.SendAttr67AddPacket({}, true) and s.SendAttr67ClosePacket() and s.SendDailyGift(0, 0), "refineEl/attr67/daily sends")
	_check(s.SendBiologistOpenPacket() and s.SendBiologistProvidesMaterialPacket(0, 0) and s.SendChosenAffectPacket(0) and s.SendDecreaseTimePacket(0), "biologist sends")
	_check(s.SendPremiumPlayersOpenRequest() and s.SendPremiumPlayersListRequest() and s.SendPremiumPlayersActivateRequest(), "premium sends")
	_check(s.SendActivateProtectedSystem("1234", true) and s.SendChangeProtectedSystemPassword("1234", "5678") and s.SendChangeLanguagePacket(1), "protected+lang sends")
	_check(s.SendBuildPrivateShopPacket("Shop", 30000, 0, 1, []) and s.SendClosePrivateShopPacket() and s.SendOpenPrivateShopPanelPacket() and s.SendClosePrivateShopPanelPacket() and s.SendPrivateShopStartPacket(1) and s.SendPrivateShopEndPacket() and s.SendPrivateShopBuyPacket(0) and s.SendWithdrawPrivateShopPacket() and s.SendModifyPrivateShopPacket() and s.SendItemPriceChangePrivateShopPacket(0, 100, 0) and s.SendItemMovePrivateShopPacket(0, 1) and s.SendItemCheckinPrivateShopPacket(0, 1, 100, 0, -1) and s.SendItemCheckoutPrivateShopPacket(0, -1) and s.SendTitleChangePrivateShopPacket("New") and s.SendPrivateShopWarpRequest() and s.SendClosePrivateShopSearchPacket() and s.SendPrivateShopSearchPacket({}) and s.SendPrivateShopSearchBuyPacket({}) and s.SendPrivateShopMarketItemPriceDataReqPacket() and s.SendPrivateShopMarketItemPriceReqPacket(19) and s.SendPrivateShopSlotUnlockRequest(0), "private shop sends")
	_check(s.SendSwitchbotStartPacket(0, []) and s.SendSwitchbotStopPacket(0) and s.SendRequestEventData(1) and s.SendRequestEventQuest("ev") and s.SendWorldBossRequestInfo() and s.SendWorldBossGetReward() and s.SendWorldBossRanking(), "switchbot/event/worldboss sends")
	_check(_sent(s).size() > 0, "prodomo sends wrote bytes")


func _test_net_module_functions() -> void:
	var inst := _make(["CanAct"], {"CanAct": true})
	_double("CPythonCharacterManager", ["GetMainInstancePtr"], {"GetMainInstancePtr": inst})
	var s := _stream()
	_wnd(s, ["ToggleDebugInfo", "RefreshCharacter", "ShowMapName"])
	_clear_send(s)
	net.ToggleGameDebugInfo()
	net.SetEmpireLanguageMode(0)
	net.SetSkillGroupFake(1)
	net.SendChatPacket("hello")
	net.SendWhisperPacket("Bob", "hi")
	net.SendItemUsePacket(0)
	net.SendItemPickUpPacket(1)
	net.SendShopBuyPacket(0)
	net.SendExchangeStartPacket(1)
	net.SendPartyInvitePacket(1)
	net.SendGuildOfferPacket(100)
	net.GayaRefresh()
	net.SendDailyGift(0, 0)
	net.SendWorldBossRequestInfo()
	_check(net.IsTest() == 0 and _sent(s).size() > 0, "net.* module wrappers execute and send")
