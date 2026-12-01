extends SceneTree
## Headless parity test suite for the 12 gameplay-system client modules:
##   battlepass, biologist, changelook, cube_renewal, exchange, guild,
##   player, privateShop, safebox, sash, shop, switchbot.
## Covers all 328 partial rows in wave1_m3_gameplay_sys.
## Run: Godot --headless --path godot_client --script res://tests/test_modules_gameplay_systems_parity.gd

var _failed: int = 0
var _checks: int = 0


class _NetRecorder extends RefCounted:
	var calls: Array = []
	var m_strPhase: String = "Game"
	var online: bool = true

	func _rec(method_name: String, args: Array) -> void:
		calls.append({"method": method_name, "args": args})

	func clear() -> void:
		calls.clear()

	func IsGameOnline() -> bool:
		return online

	func SendBiologistOpenPacket() -> void:
		_rec("SendBiologistOpenPacket", [])

	func SendBiologistProvidesMaterialPacket(elixir: int, book: int) -> void:
		_rec("SendBiologistProvidesMaterialPacket", [elixir, book])

	func SendChosenAffectPacket(chosen: int) -> void:
		_rec("SendChosenAffectPacket", [chosen])

	func SendDecreaseTimePacket(idx: int) -> void:
		_rec("SendDecreaseTimePacket", [idx])

	func SendClClosePacket() -> void:
		_rec("SendClClosePacket", [])

	func SendClAddPacket(pos: Dictionary, bPos: int) -> void:
		_rec("SendClAddPacket", [pos, bPos])

	func SendClRemovePacket(bPos: int) -> void:
		_rec("SendClRemovePacket", [bPos])

	func SendClRefinePacket() -> void:
		_rec("SendClRefinePacket", [])

	func CubeRenewalMakeItem(index_craft: int, count_item: int, index_item_improve: int) -> void:
		_rec("CubeRenewalMakeItem", [index_craft, count_item, index_item_improve])

	func CubeRenewalClose() -> void:
		_rec("CubeRenewalClose", [])

	func SendSashClosePacket() -> void:
		_rec("SendSashClosePacket", [])

	func SendSashAddPacket(pos: Dictionary, bPos: int) -> void:
		_rec("SendSashAddPacket", [pos, bPos])

	func SendSashRemovePacket(bPos: int) -> void:
		_rec("SendSashRemovePacket", [bPos])

	func SendSashRefinePacket() -> void:
		_rec("SendSashRefinePacket", [])

	func SendSwitchbotStartPacket(bSlot: int, vec_alternatives: Array) -> void:
		_rec("SendSwitchbotStartPacket", [bSlot, vec_alternatives])

	func SendSwitchbotStopPacket(bSlot: int) -> void:
		_rec("SendSwitchbotStopPacket", [bSlot])

	func SendBuildPrivateShopPacketLegacy(szName: String, item_stock: Array) -> void:
		_rec("SendBuildPrivateShopPacketLegacy", [szName, item_stock])

	func SendBuildPrivateShopPacket(szName: String, dwPolyVnum: int, bTitleType: int, bPageCount: int, vec_itemStock: Array) -> void:
		_rec("SendBuildPrivateShopPacket", [szName, dwPolyVnum, bTitleType, bPageCount, vec_itemStock])

	func SendItemPickUpPacket(dwIID: int) -> void:
		_rec("SendItemPickUpPacket", [dwIID])

	func SendUseSkillPacket(dwSkillIndex: int, dwTargetVID: int) -> void:
		_rec("SendUseSkillPacket", [dwSkillIndex, dwTargetVID])

	func SendChatPacket(msg: String) -> void:
		_rec("SendChatPacket", [msg])

	func SendTargetPacket(dwVID: int) -> void:
		_rec("SendTargetPacket", [dwVID])

	func SendPremiumPlayersOpenRequest() -> void:
		_rec("SendPremiumPlayersOpenRequest", [])

	func SendPremiumPlayersListRequest() -> void:
		_rec("SendPremiumPlayersListRequest", [])

	func SendPremiumPlayersActivateRequest() -> void:
		_rec("SendPremiumPlayersActivateRequest", [])

	func SendQuickSlotAddPacket(g: int, wndType: int, pos: int) -> void:
		_rec("SendQuickSlotAddPacket", [g, wndType, pos])

	func SendQuickSlotDelPacket(g: int) -> void:
		_rec("SendQuickSlotDelPacket", [g])

	func SendQuickSlotMovePacket(src: int, dst: int) -> void:
		_rec("SendQuickSlotMovePacket", [src, dst])

	func SendItemUsePacket(pos: Dictionary) -> void:
		_rec("SendItemUsePacket", [pos])

	func SendDragonSoulRefinePacket(subHeader: int, poses: Array) -> void:
		_rec("SendDragonSoulRefinePacket", [subHeader, poses])


class _CubeHandler extends RefCounted:
	var loaded_count: int = 0

	func BINARY_CUBE_RENEWAL_LOADING() -> void:
		loaded_count += 1


class _FakeGameWindow extends RefCounted:
	var events: Array = []

	func SetPCTargetBoard(vid: int, actor_name: String) -> void:
		events.append(["SetPCTargetBoard", vid, actor_name])

	func OnCannotShotError(vid: int, reason: String) -> void:
		events.append(["OnCannotShotError", vid, reason])

	func BINARY_ActEmotion(emotion_id: int) -> void:
		events.append(["BINARY_ActEmotion", emotion_id])


class _FakeActor extends RefCounted:
	var vid: int = 0
	var actor_name: String = ""
	var empire: int = 1
	var pos: Vector3 = Vector3.ZERO
	var in_safe: bool = false
	var mounting_horse: bool = false
	var is_pc: bool = true
	var is_building: bool = false
	var is_dead: bool = false
	var is_sleep: bool = false
	var alignment: int = 0
	var alignment_grade: int = 4
	var move_calls: Array = []
	var stop_calls: int = 0
	var attack_calls: int = 0

	func GetVirtualID() -> int:
		return vid

	func GetNameString() -> String:
		return actor_name

	func IsPC() -> bool:
		return is_pc

	func IsBuilding() -> bool:
		return is_building

	func IsDead() -> bool:
		return is_dead

	func IsSleep() -> bool:
		return is_sleep

	func IsInSafe() -> bool:
		return in_safe

	func IsMountingHorse() -> bool:
		return mounting_horse

	func IsSameEmpire(other: Object) -> bool:
		if other == null:
			return false
		return empire == int(other.get("empire"))

	func GetDistance(other: Object) -> float:
		if other == null:
			return -1.0
		var op: Vector3 = other.get("pos")
		return Vector2(pos.x, pos.y).distance_to(Vector2(op.x, op.y))

	func NEW_GetPixelPosition() -> Vector3:
		return pos

	func GetAlignment() -> int:
		return alignment

	func GetAlignmentGrade() -> int:
		return alignment_grade

	func NEW_MoveToDirection(dir: float) -> void:
		move_calls.append(dir)

	func NEW_Stop() -> void:
		stop_calls += 1

	func NEW_Attack(_dir: Variant = null) -> void:
		attack_calls += 1

	func IsAttackableInstance(_other: Object) -> bool:
		return false


class _FakeCharMgr extends RefCounted:
	var main_actor: _FakeActor = null
	var actors: Dictionary = {}

	func GetMainInstancePtr() -> Variant:
		return main_actor

	func GetInstancePtr(dwVID: int) -> Variant:
		return actors.get(dwVID, null)


class _FakeGraphicProjector extends RefCounted:
	var behind: bool = false
	var last_args: Array = []

	func ProjectPosition(x: float, y: float, z: float) -> Array:
		last_args = [x, y, z]
		if behind:
			return [320, 240, 1]
		return [int(x) + 10, int(y) + 20, 0]


class _FakeMinimap extends RefCounted:
	var waypoints: Dictionary = {}

	func AddWayPoint(wtype: int, id: int, x: float, y: float, title: String, vid: int) -> void:
		waypoints[id] = {"type": wtype, "x": x, "y": y, "title": title, "vid": vid}

	func RemoveWayPoint(id: int) -> void:
		waypoints.erase(id)


class _FakeTextTail extends RefCounted:
	var registered: Dictionary = {}

	func RegisterPrivateShopTextTail(vid: int) -> void:
		registered[vid] = true

	func DeletePrivateShopTextTail(vid: int) -> void:
		registered.erase(vid)


func _init() -> void:
	call_deferred("_run")


func _check(ok: bool, what: String) -> void:
	_checks += 1
	if ok:
		print("ok   ", what)
	else:
		_failed += 1
		printerr("FAIL ", what)


func _cls(class_id: String) -> Variant:
	for c: Dictionary in ProjectSettings.get_global_class_list():
		if String(c["class"]) == class_id:
			return load(String(c["path"]))
	return null


func _register_test_item_protos(item_mgr: Object, c_item_data: Variant) -> Array[int]:
	var vnums: Array[int] = [990001, 990002, 990003, 990004, 990005, 990006, 990007, 990008, 990009, 990010]

	var t_weapon: Dictionary = c_item_data.MakeItemTable()
	t_weapon["dwVnum"] = 990001
	t_weapon["szName"] = "TestBlade+7"
	t_weapon["szLocaleName"] = "TestBlade+7"
	t_weapon["bType"] = c_item_data.ITEM_TYPE_WEAPON
	t_weapon["bSubType"] = c_item_data.WEAPON_SWORD
	t_weapon["dwAntiFlags"] = c_item_data.ITEM_ANTIFLAG_DROP
	t_weapon["dwFlags"] = c_item_data.ITEM_FLAG_REFINEABLE
	t_weapon["dwISellItemPrice"] = 2500
	t_weapon["dwRefinedVnum"] = 990002
	item_mgr.MakeItemData(990001).SetItemTableData(t_weapon)

	var t_armor: Dictionary = c_item_data.MakeItemTable()
	t_armor["dwVnum"] = 990002
	t_armor["szName"] = "TestArmor+3"
	t_armor["szLocaleName"] = "TestArmor+3"
	t_armor["bType"] = c_item_data.ITEM_TYPE_ARMOR
	t_armor["bSubType"] = c_item_data.ARMOR_BODY
	t_armor["dwFlags"] = c_item_data.ITEM_FLAG_COUNT_PER_1GOLD
	t_armor["dwISellItemPrice"] = 1000
	t_armor["dwRefinedVnum"] = 0
	item_mgr.MakeItemData(990002).SetItemTableData(t_armor)

	var t_scroll: Dictionary = c_item_data.MakeItemTable()
	t_scroll["dwVnum"] = 990003
	t_scroll["szName"] = "BlessingScroll"
	t_scroll["szLocaleName"] = "BlessingScroll"
	t_scroll["bType"] = c_item_data.ITEM_TYPE_USE
	t_scroll["bSubType"] = c_item_data.USE_TUNING
	item_mgr.MakeItemData(990003).SetItemTableData(t_scroll)

	var t_detach: Dictionary = c_item_data.MakeItemTable()
	t_detach["dwVnum"] = 990004
	t_detach["szName"] = "DetachScroll"
	t_detach["szLocaleName"] = "DetachScroll"
	t_detach["bType"] = c_item_data.ITEM_TYPE_USE
	t_detach["bSubType"] = c_item_data.USE_DETACHMENT
	item_mgr.MakeItemData(990004).SetItemTableData(t_detach)

	var t_metin: Dictionary = c_item_data.MakeItemTable()
	t_metin["dwVnum"] = 990005
	t_metin["szName"] = "WeaponStone"
	t_metin["szLocaleName"] = "WeaponStone"
	t_metin["bType"] = c_item_data.ITEM_TYPE_METIN
	t_metin["dwWearFlags"] = c_item_data.WEARABLE_WEAPON
	item_mgr.MakeItemData(990005).SetItemTableData(t_metin)

	var t_key: Dictionary = c_item_data.MakeItemTable()
	t_key["dwVnum"] = 990006
	t_key["szName"] = "GoldKey"
	t_key["szLocaleName"] = "GoldKey"
	t_key["bType"] = c_item_data.ITEM_TYPE_TREASURE_KEY
	item_mgr.MakeItemData(990006).SetItemTableData(t_key)

	var t_box: Dictionary = c_item_data.MakeItemTable()
	t_box["dwVnum"] = 990007
	t_box["szName"] = "GoldChest"
	t_box["szLocaleName"] = "GoldChest"
	t_box["bType"] = c_item_data.ITEM_TYPE_TREASURE_BOX
	item_mgr.MakeItemData(990007).SetItemTableData(t_box)

	var t_rod: Dictionary = c_item_data.MakeItemTable()
	t_rod["dwVnum"] = 990008
	t_rod["szName"] = "FishingRod"
	t_rod["szLocaleName"] = "FishingRod"
	t_rod["bType"] = c_item_data.ITEM_TYPE_ROD
	item_mgr.MakeItemData(990008).SetItemTableData(t_rod)

	var t_misc: Dictionary = c_item_data.MakeItemTable()
	t_misc["dwVnum"] = 990009
	t_misc["szName"] = "PlainPebble"
	t_misc["szLocaleName"] = "PlainPebble"
	t_misc["bType"] = c_item_data.ITEM_TYPE_NONE
	t_misc["bSubType"] = 0
	t_misc["dwISellItemPrice"] = 50
	item_mgr.MakeItemData(990009).SetItemTableData(t_misc)

	var t_max_grade: Dictionary = c_item_data.MakeItemTable()
	t_max_grade["dwVnum"] = 990010
	t_max_grade["szName"] = "BaseItem"
	t_max_grade["szLocaleName"] = "BaseItem"
	t_max_grade["bType"] = c_item_data.ITEM_TYPE_ARMOR
	t_max_grade["bSubType"] = c_item_data.ARMOR_BODY
	item_mgr.MakeItemData(990010).SetItemTableData(t_max_grade)

	return vnums


func _unregister_test_item_protos(item_mgr: Object, vnums: Array[int]) -> void:
	for vnum: int in vnums:
		item_mgr.m_ItemMap.erase(vnum)


func _run() -> void:
	await process_frame
	test_battlepass_parity()
	test_biologist_parity()
	test_changelook_parity()
	test_cube_renewal_parity()
	test_exchange_parity()
	test_guild_parity()
	test_player_parity()
	test_privateShop_parity()
	test_safebox_parity()
	test_sash_parity()
	test_shop_parity()
	test_switchbot_parity()

	var sm: Node = root.get_node_or_null("SoundMgr")
	if sm != null and sm.has_method("_exit_tree"):
		sm.call("_exit_tree")
	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 and _checks > 0 else 1)


# ---------------------------------------------------------------------------
# 1. battlepass (6 rows)
# ---------------------------------------------------------------------------
func test_battlepass_parity() -> void:
	var bp_mod: Variant = _cls("battlepass")
	var bp_cls: Variant = _cls("CPythonBattlePass")
	_check(bp_mod != null and bp_cls != null, "battlepass & CPythonBattlePass load")
	if bp_mod == null or bp_cls == null:
		return

	var inst: Object = bp_cls.Instance()
	inst.Destroy()
	inst.SetPoints(0)
	inst.SetPremium(false)

	var empty_info: Array = bp_mod.GetMissionInfo(0)
	_check(empty_info == [0, 0, "None"], "battlepass.GetMissionInfo returns fallback when empty")
	_check(bp_mod.GetMissions().is_empty(), "battlepass.GetMissions empty before update")
	_check(bp_mod.GetPlayerInfo() == [0, 0], "battlepass.GetPlayerInfo default [0, 0]")

	var json_str: String = JSON.stringify({
		"Settings": {
			"maxDailyMissions": 3,
			"maxWeeklyMissions": 5,
			"endTime": 1760000000,
			"rewardsFree": [[27003, 50], [71084, 5]],
			"rewardsPremium": [[71085, 10], [50513, 2]],
		},
		"missions": [
			{
				"missionType": "KILL",
				"missionSpecific": "GLOBAL",
				"maxProgress": 250,
				"timeInfo": "DAILY",
				"points": 120,
				"desc": "Defeat 250 monsters",
			},
			{
				"missionType": "CRAFT",
				"missionSpecific": "SPECIFIC",
				"maxProgress": 15,
				"timeInfo": "WEEKLY",
				"points": 300,
				"desc": "Craft 15 items",
			},
		],
	})
	_check(inst.InitializeFromJson(json_str), "CPythonBattlePass.InitializeFromJson parses valid JSON")

	var m0: Array = bp_mod.GetMissionInfo(0)
	var m1: Array = bp_mod.GetMissionInfo(1)
	_check(m0 == [250, 120, "Defeat 250 monsters"], "battlepass.GetMissionInfo(0) returns [maxProgress, points, desc]")
	_check(m1 == [15, 300, "Craft 15 items"], "battlepass.GetMissionInfo(1) returns second mission")
	_check(bp_mod.GetMissionInfo(99) == [0, 0, "None"], "battlepass.GetMissionInfo(99) handles missing index")

	var free_rewards: Array = bp_mod.GetRewardsFree()
	_check(free_rewards.size() == 2 and int(free_rewards[0]["vnum"]) == 27003 and int(free_rewards[0]["count"]) == 50
		and int(free_rewards[1]["vnum"]) == 71084 and int(free_rewards[1]["count"]) == 5,
		"battlepass.GetRewardsFree returns configured free reward dicts")

	var prem_rewards: Array = bp_mod.GetRewardsPremium()
	_check(prem_rewards.size() == 2 and int(prem_rewards[0]["vnum"]) == 71085 and int(prem_rewards[0]["count"]) == 10
		and int(prem_rewards[1]["vnum"]) == 50513 and int(prem_rewards[1]["count"]) == 2,
		"battlepass.GetRewardsPremium returns configured premium reward dicts")

	inst.UpdateBattlePass({"missionID": 0, "progress": 75, "endTime": 1760001234, "type": 0})
	inst.UpdateBattlePass({"missionID": 1, "progress": 15, "endTime": 1760086400, "type": 1})
	var missions: Array = bp_mod.GetMissions()
	_check(missions.size() == 2 and int(missions[0]["id"]) == 0 and int(missions[0]["type"]) == 0
		and int(missions[1]["id"]) == 1 and int(missions[1]["type"]) == 1,
		"battlepass.GetMissions returns updated player missions")

	_check(bp_mod.GetMissionProgress(0) == [75, 1760001234, 0],
		"battlepass.GetMissionProgress(0) returns [progress, endTime, type]")
	_check(bp_mod.GetMissionProgress(1) == [15, 1760086400, 1],
		"battlepass.GetMissionProgress(1) returns second mission progress")
	_check(bp_mod.GetMissionProgress(42) == [0, 0, 0],
		"battlepass.GetMissionProgress(42) returns zeros for unknown mission")

	inst.SetPoints(420)
	inst.SetPremium(true)
	_check(bp_mod.GetPlayerInfo() == [420, 1], "battlepass.GetPlayerInfo reflects points and premium=true")
	inst.SetPremium(false)
	_check(bp_mod.GetPlayerInfo(0) == [420, 0], "battlepass.GetPlayerInfo reflects premium=false")

	inst.Destroy()
	inst.SetPoints(0)
	inst.SetPremium(false)


# ---------------------------------------------------------------------------
# 2. biologist (9 rows)
# ---------------------------------------------------------------------------
func test_biologist_parity() -> void:
	var bio_mod: Variant = _cls("biologist")
	var bio_cls: Variant = _cls("CPythonBiologist")
	var plr_cls: Variant = _cls("CPythonPlayer")
	_check(bio_mod != null and bio_cls != null and plr_cls != null, "biologist & CPythonBiologist load")
	if bio_mod == null or bio_cls == null or plr_cls == null:
		return

	var inst: Object = bio_cls.Instance()
	var plr: Object = plr_cls.Instance()
	var rec := _NetRecorder.new()
	bio_cls._network_stream_override = rec
	inst.Clear()
	inst.SetWindowState(false)
	plr.Clear()

	bio_mod.SendOpenRequest()
	_check(rec.calls.size() == 1 and String(rec.calls[0]["method"]) == "SendBiologistOpenPacket",
		"biologist.SendOpenRequest dispatches SendBiologistOpenPacket")

	rec.clear()
	bio_mod.SendProvidesMaterialRequest(1, 0)
	bio_mod.SendProvidesMaterialRequest(0, 1)
	_check(rec.calls.size() == 2
		and String(rec.calls[0]["method"]) == "SendBiologistProvidesMaterialPacket"
		and rec.calls[0]["args"] == [1, 0]
		and rec.calls[1]["args"] == [0, 1],
		"biologist.SendProvidesMaterialRequest forwards elixir/book flags")

	rec.clear()
	bio_mod.SendChosenAffectPacket(2)
	_check(rec.calls.size() == 1 and String(rec.calls[0]["method"]) == "SendChosenAffectPacket"
		and rec.calls[0]["args"] == [2],
		"biologist.SendChosenAffectPacket forwards chosen affect index")

	rec.clear()
	bio_mod.SendDecreaseTimePacket(3)
	_check(rec.calls.size() == 1 and String(rec.calls[0]["method"]) == "SendDecreaseTimePacket"
		and rec.calls[0]["args"] == [3],
		"biologist.SendDecreaseTimePacket forwards decrease time index")

	_check(bio_mod.GetElements() == ["", 0, 0, 0, 0, 0], "biologist.GetElements defaults to cleared state")
	inst.SetElements("Orc Teeth", 30, 30006, 10, 71035, 71036)
	_check(bio_mod.GetElements() == ["Orc Teeth", 30, 30006, 10, 71035, 71036],
		"biologist.GetElements returns configured quest elements")

	_check(bio_mod.GetRewardPoints() == [0, 0, 0, 0, 0, 0], "biologist.GetRewardPoints defaults to zeros")
	inst.SetRewardPoints(1, 53, 54, 1000, 50, 60)
	_check(bio_mod.GetRewardPoints() == [1, 53, 54, 1000, 50, 60],
		"biologist.GetRewardPoints returns reward bonus vnums and values")

	inst.SetTime(1700000123)
	_check(bio_mod.GetTime() == 1700000123, "biologist.GetTime returns stored cooldown timestamp")

	plr.SetStatus(bio_cls.POINT_BIOLOGIST_ITEMS_TAKEN, 7)
	_check(bio_mod.GetItemsTaken() == 7, "biologist.GetItemsTaken reads POINT_BIOLOGIST_ITEMS_TAKEN from player")

	_check(bio_mod.IsWindowShow() == 0, "biologist.IsWindowShow initially 0")
	inst.SetWindowState(true)
	_check(bio_mod.IsWindowShow() == 1, "biologist.IsWindowShow returns 1 when shown")
	inst.SetWindowState(false)
	_check(bio_mod.IsWindowShow() == 0, "biologist.IsWindowShow returns 0 after hiding")

	inst.Clear()
	inst.SetWindowState(false)
	bio_cls._network_stream_override = null
	plr.Clear()


# ---------------------------------------------------------------------------
# 3. changelook (7 rows)
# ---------------------------------------------------------------------------
func test_changelook_parity() -> void:
	var cl_mod: Variant = _cls("changelook")
	var cl_cls: Variant = _cls("CPythonChangeLook")
	_check(cl_mod != null and cl_cls != null, "changelook & CPythonChangeLook load")
	if cl_mod == null or cl_cls == null:
		return

	var inst: Object = cl_cls.Instance()
	var rec := _NetRecorder.new()
	cl_cls._network_stream_override = rec
	inst.Clear()

	cl_mod.SendCloseRequest()
	_check(rec.calls.size() == 1 and String(rec.calls[0]["method"]) == "SendClClosePacket",
		"changelook.SendCloseRequest dispatches SendClClosePacket")

	rec.clear()
	cl_mod.Add(1, 14, 0)
	_check(rec.calls.size() == 1 and String(rec.calls[0]["method"]) == "SendClAddPacket"
		and rec.calls[0]["args"] == [{"window_type": 1, "cell": 14}, 0],
		"changelook.Add dispatches SendClAddPacket with item pos and slot")

	rec.clear()
	cl_mod.Remove(0)
	_check(rec.calls.size() == 1 and String(rec.calls[0]["method"]) == "SendClRemovePacket"
		and rec.calls[0]["args"] == [0],
		"changelook.Remove dispatches SendClRemovePacket")

	_check(cl_mod.GetCost() == 0, "changelook.GetCost initially 0")
	inst.SetCost(50000000)
	_check(cl_mod.GetCost() == 50000000, "changelook.GetCost returns updated transmutation cost")

	_check(cl_mod.GetAttachedItem(0) == [0, 0], "changelook.GetAttachedItem(0) initially empty")
	inst.AddMaterial(0, 14)
	_check(cl_mod.GetAttachedItem(0) == [1, 14], "changelook.GetAttachedItem(0) returns [1, cell] after AddMaterial")
	_check(cl_mod.GetAttachedItem(-1) == [0, 0] and cl_mod.GetAttachedItem(99) == [0, 0],
		"changelook.GetAttachedItem bounds-checks invalid slots")
	inst.RemoveMaterial(0)
	_check(cl_mod.GetAttachedItem(0) == [0, 0], "changelook.GetAttachedItem(0) clears after RemoveMaterial")

	# SendRefineRequest only sends when material slot 1 is attached
	rec.clear()
	cl_mod.SendRefineRequest()
	_check(rec.calls.is_empty(), "changelook.SendRefineRequest skips send when slot 1 is empty")
	inst.AddMaterial(1, 22)
	cl_mod.SendRefineRequest()
	_check(rec.calls.size() == 1 and String(rec.calls[0]["method"]) == "SendClRefinePacket",
		"changelook.SendRefineRequest dispatches SendClRefinePacket when slot 1 attached")

	_check(cl_mod.CLEAN_ATTR_VALUE0 == 8 and cl_mod.WINDOW_MAX_MATERIALS == 2
		and cl_mod.CLEAN_ATTR_VALUE_FIELD == 0 and cl_mod.LIMIT_RANGE == 1000,
		"changelook.constants match C++ definitions")

	inst.Clear()
	cl_cls._network_stream_override = null


# ---------------------------------------------------------------------------
# 4. cube_renewal (4 rows)
# ---------------------------------------------------------------------------
func test_cube_renewal_parity() -> void:
	var cr_mod: Variant = _cls("cube_renewal")
	var cr_cls: Variant = _cls("CPythonCubeRenewal")
	_check(cr_mod != null and cr_cls != null, "cube_renewal & CPythonCubeRenewal load")
	if cr_mod == null or cr_cls == null:
		return

	var inst: Object = cr_cls.Instance()
	var rec := _NetRecorder.new()
	var handler := _CubeHandler.new()
	cr_cls._network_stream_override = rec
	inst.ClearList()
	inst.SetCubeRenewalHandler(null)

	var missing: Array = cr_mod.GetDates(0)
	_check(missing.size() == 16 and int(missing[0]) == 0 and bool(missing[2]) == false and String(missing[15]) == "None",
		"cube_renewal.GetDates returns 16-element fallback on out-of-range index")

	inst.ReceiveList({
		"vnum_reward": 149,
		"count_reward": 1,
		"item_reward_stackable": true,
		"vnum_material_1": 30001,
		"count_material_1": 5,
		"vnum_material_2": 30002,
		"count_material_2": 3,
		"vnum_material_3": 30003,
		"count_material_3": 2,
		"vnum_material_4": 30004,
		"count_material_4": 1,
		"vnum_material_5": 30005,
		"count_material_5": 4,
		"gold": 250000,
		"percent": 80,
		"category": "WEAPON",
	})
	var row: Array = cr_mod.GetDates(0)
	_check(row == [149, 1, true, 30001, 5, 30002, 3, 30003, 2, 30004, 1, 30005, 4, 250000, 80, "WEAPON"],
		"cube_renewal.GetDates(0) returns all 16 recipe fields in order")

	cr_mod.SetCubeRenewalHandler(handler)
	inst.LoadingList()
	_check(handler.loaded_count == 1, "cube_renewal.SetCubeRenewalHandler binds BINARY_CUBE_RENEWAL_LOADING callback")
	cr_mod.SetCubeRenewalHandler(null)
	inst.LoadingList()
	_check(handler.loaded_count == 1, "cube_renewal.SetCubeRenewalHandler(null) unbinds callback")

	rec.clear()
	cr_mod.CubeRenewalMakeItem(3, 5, 1)
	_check(rec.calls.size() == 1 and String(rec.calls[0]["method"]) == "CubeRenewalMakeItem"
		and rec.calls[0]["args"] == [3, 5, 1],
		"cube_renewal.CubeRenewalMakeItem forwards craft args to network stream")

	rec.clear()
	cr_mod.CubeRenewalClose()
	_check(rec.calls.size() == 1 and String(rec.calls[0]["method"]) == "CubeRenewalClose",
		"cube_renewal.CubeRenewalClose dispatches close packet")

	inst.ClearList()
	inst.SetCubeRenewalHandler(null)
	cr_cls._network_stream_override = null


# ---------------------------------------------------------------------------
# 5. exchange (22 rows)
# ---------------------------------------------------------------------------
func test_exchange_parity() -> void:
	var ex_mod: Variant = _cls("exchange")
	var ex_cls: Variant = _cls("CPythonExchange")
	_check(ex_mod != null and ex_cls != null, "exchange & CPythonExchange load")
	if ex_mod == null or ex_cls == null:
		return

	var inst: Object = ex_cls.Instance()
	inst.Clear()
	inst.End()
	inst.SetElkMode(false)

	_check(ex_mod.isTrading() == 0, "exchange.isTrading initially 0")
	inst.Start()
	_check(ex_mod.isTrading() == 1, "exchange.isTrading returns 1 after Start")
	ex_mod.InitTrading()
	_check(ex_mod.isTrading() == 0, "exchange.InitTrading ends active trade")

	inst.Start()
	inst.SetSelfName("Alice")
	inst.SetTargetName("Bob")
	_check(ex_mod.GetNameFromSelf() == "Alice", "exchange.GetNameFromSelf returns self name")
	_check(ex_mod.GetNameFromTarget() == "Bob", "exchange.GetNameFromTarget returns target name")

	inst.SetSelfRace(2)
	inst.SetTargetRace(5)
	_check(ex_mod.GetRaceFromSelf() == 2, "exchange.GetRaceFromSelf returns self race")
	_check(ex_mod.GetRaceFromTarget() == 5, "exchange.GetRaceFromTarget returns target race")

	inst.SetSelfLevel(95)
	inst.SetTargetLevel(105)
	_check(ex_mod.GetLevelFromSelf() == 95, "exchange.GetLevelFromSelf returns self level")
	_check(ex_mod.GetLevelFromTarget() == 105, "exchange.GetLevelFromTarget returns target level")

	inst.SetAcceptToSelf(true)
	inst.SetAcceptToTarget(false)
	_check(ex_mod.GetAcceptFromSelf() == 1 and ex_mod.GetAcceptFromTarget() == 0,
		"exchange.GetAcceptFromSelf/Target reflect accept flags")
	inst.SetAcceptToTarget(true)
	_check(ex_mod.GetAcceptFromTarget() == 1, "exchange.GetAcceptFromTarget reflects true")

	inst.SetItemToSelf(2, 19, 3)
	inst.SetItemToTarget(4, 299, 1)
	_check(ex_mod.GetItemCountFromSelf(2) == 3, "exchange.GetItemCountFromSelf returns item count")
	_check(ex_mod.GetItemCountFromTarget(4) == 1, "exchange.GetItemCountFromTarget returns item count")
	_check(ex_mod.GetItemCountFromSelf(99) == 0 and ex_mod.GetItemCountFromTarget(-1) == 0,
		"exchange.GetItemCountFromSelf/Target bounds-check invalid slots")

	inst.SetItemMetinSocketToSelf(2, 1, 28437)
	inst.SetItemMetinSocketToTarget(4, 0, 28430)
	_check(ex_mod.GetItemMetinSocketFromSelf(2, 1) == 28437, "exchange.GetItemMetinSocketFromSelf returns socket")
	_check(ex_mod.GetItemMetinSocketFromTarget(4, 0) == 28430, "exchange.GetItemMetinSocketFromTarget returns socket")
	_check(ex_mod.GetItemMetinSocketFromSelf(2, 99) == 0 and ex_mod.GetItemMetinSocketFromTarget(4, -1) == 0,
		"exchange.GetItemMetinSocketFromSelf/Target bounds-check invalid sockets")

	inst.SetItemAttributeToSelf(2, 0, 72, 42)
	inst.SetItemAttributeToTarget(4, 1, 71, 18)
	_check(ex_mod.GetItemAttributeFromSelf(2, 0) == [72, 42], "exchange.GetItemAttributeFromSelf returns [type, val]")
	_check(ex_mod.GetItemAttributeFromTarget(4, 1) == [71, 18], "exchange.GetItemAttributeFromTarget returns [type, val]")
	_check(ex_mod.GetItemAttributeFromSelf(2, 99) == [0, 0] and ex_mod.GetItemAttributeFromTarget(4, -1) == [0, 0],
		"exchange.GetItemAttributeFromSelf/Target bounds-check invalid attr indices")

	inst.SetItemTransmutation(2, 149, true)
	inst.SetItemTransmutation(4, 189, false)
	_check(ex_mod.GetItemTransmutation(2, true) == 149 and ex_mod.GetItemTransmutation(4, false) == 189
		and ex_mod.GetItemTransmutation(99, true) == 0,
		"exchange.GetItemTransmutation reads self & target transmutation vnums")

	inst.SetItemRefineElementToSelf(2, 301)
	inst.SetItemRefineElementToTarget(4, 405)
	_check(ex_mod.GetItemRefineElementFromSelf(2) == 301, "exchange.GetItemRefineElementFromSelf returns element")
	_check(ex_mod.GetItemRefineElementFromTarget(4) == 405, "exchange.GetItemRefineElementFromTarget returns element")

	_check(ex_mod.GetElkMode() == 0, "exchange.GetElkMode initially 0")
	ex_mod.SetElkMode(true)
	_check(ex_mod.GetElkMode() == 1, "exchange.SetElkMode(true) toggles GetElkMode to 1")
	ex_mod.SetElkMode(false)
	_check(ex_mod.GetElkMode() == 0, "exchange.SetElkMode(false) restores GetElkMode to 0")

	_check(ex_mod.EXCHANGE_ITEM_MAX_NUM == 24, "exchange.constants EXCHANGE_ITEM_MAX_NUM == 24")

	inst.Clear()
	inst.End()
	inst.SetElkMode(false)


# ---------------------------------------------------------------------------
# 6. guild (32 rows)
# ---------------------------------------------------------------------------
func test_guild_parity() -> void:
	var g_mod: Variant = _cls("guild")
	var g_cls: Variant = _cls("CPythonGuild")
	var plr_cls: Variant = _cls("CPythonPlayer")
	_check(g_mod != null and g_cls != null and plr_cls != null, "guild & CPythonGuild load")
	if g_mod == null or g_cls == null or plr_cls == null:
		return

	var inst: Object = g_cls.Instance()
	var plr: Object = plr_cls.Instance()
	g_mod.Destroy()
	inst.m_mapGID_MarkID.clear()
	inst.SetMarkPathPrefix("0")
	plr.Clear()

	_check(g_mod.IsGuildEnable() == 0, "guild.IsGuildEnable is 0 after Destroy")
	_check(g_mod.GetGuildID() == 0 and g_mod.HasGuildLand() == 0, "guild.GetGuildID and HasGuildLand default to 0")

	# Mark ID mapping
	inst.SetMarkPathPrefix("10")
	inst.RegisterMarkID(77, 1285)
	_check(g_mod.GuildIDToMarkID(77) == 1285, "guild.GuildIDToMarkID returns registered mark ID")
	_check(g_mod.GuildIDToMarkID(8888) == g_cls.INVALID_MARK_ID, "guild.GuildIDToMarkID returns INVALID_MARK_ID for unknown guild")
	_check(g_mod.GetMarkImageFilenameByMarkID(1285) == "mark/10_1.tga",
		"guild.GetMarkImageFilenameByMarkID formats mark/<prefix>_<page>.tga")
	_check(g_mod.GetMarkIndexByMarkID(1285) == 5, "guild.GetMarkIndexByMarkID returns mark_id % 1280")

	# Core guild info
	inst.SetGuildInfo({
		"guild_id": 77,
		"name": "IronOrder",
		"master_pid": 5001,
		"level": 5,
		"exp": 12000,
		"member_count": 2,
		"max_member_count": 32,
		"gold": 750000,
		"hasLand": 1,
	})
	_check(g_mod.IsGuildEnable() == 1, "guild.IsGuildEnable is 1 after SetGuildInfo")
	_check(g_mod.GetGuildID() == 77, "guild.GetGuildID returns guild_id")
	_check(g_mod.HasGuildLand() == 1, "guild.HasGuildLand returns 1 when hasLand=1")
	_check(g_mod.GetGuildMoney() == 750000, "guild.GetGuildMoney returns guild gold")
	_check(g_mod.GetGuildLevel() == 5, "guild.GetGuildLevel returns level")
	var expected_last_exp: int = g_cls.GetLastExp(5)
	_check(g_mod.GetGuildExperience() == [12000, expected_last_exp - 12000],
		"guild.GetGuildExperience returns [cur_exp, remaining_exp]")
	_check(g_mod.GetGuildMemberCount() == [2, 32], "guild.GetGuildMemberCount returns [current, max]")

	# Enemy guild war
	inst.RegisterGuildName(88, "RedFangs")
	inst.StartGuildWar(88)
	_check(g_mod.GetEnemyGuildName(0) == "RedFangs", "guild.GetEnemyGuildName returns active war opponent name")
	_check(g_mod.GetEnemyGuildName(1) == "", "guild.GetEnemyGuildName empty for unused war slot")

	# Board comments
	_check(g_mod.GetGuildBoardCommentCount() == 0, "guild.GetGuildBoardCommentCount initially 0")
	inst.RegisterComment(101, "Alice", "Welcome!")
	inst.RegisterComment(102, "Bob", "")  # empty ignored
	inst.RegisterComment(103, "Bob", "Raid at 20:00")
	_check(g_mod.GetGuildBoardCommentCount() == 2, "guild.GetGuildBoardCommentCount ignores empty and counts 2")
	_check(g_mod.GetGuildBoardCommentData(0) == [101, "Alice", "Welcome!"],
		"guild.GetGuildBoardCommentData(0) returns [id, author, text]")
	_check(g_mod.GetGuildBoardCommentData(99) == [0, "Noname", "Noname"],
		"guild.GetGuildBoardCommentData out-of-range returns fallback")

	# Grades & authority
	inst.SetGradeData(1, g_mod.AUTH_ADD_MEMBER | g_mod.AUTH_NOTICE, "Leader")
	inst.SetGradeData(2, g_mod.AUTH_SKILL, "Officer")
	_check(g_mod.GetGradeData(1) == ["Leader", g_mod.AUTH_ADD_MEMBER | g_mod.AUTH_NOTICE],
		"guild.GetGradeData returns [name, authorityFlag]")
	_check(g_mod.GetGradeName(2) == "Officer", "guild.GetGradeName returns grade name")
	_check(g_mod.GetGradeData(99) == ["?", 0] and g_mod.GetGradeName(99) == "?",
		"guild.GetGradeData/Name return fallback for missing grade")

	# Members, summary/average, master name, authority
	_check(g_mod.GetGuildMasterName() == "Noname", "guild.GetGuildMasterName returns Noname before master registered")
	inst.RegisterMember({"dwPID": 5002, "strName": "Bob", "byGrade": 2, "byJob": 1, "byLevel": 80, "dwOffer": 500, "byGeneralFlag": 0})
	inst.RegisterMember({"dwPID": 5001, "strName": "Alice", "byGrade": 1, "byJob": 0, "byLevel": 100, "dwOffer": 1500, "byGeneralFlag": 1})
	_check(g_mod.GetGuildMasterName() == "Alice", "guild.GetGuildMasterName resolves master PID name")
	_check(g_mod.GetMemberCount() == 2, "guild.GetMemberCount returns 2")
	# Sorted by grade ascending: Alice (grade 1) at index 0, Bob (grade 2) at index 1
	_check(g_mod.GetMemberData(0) == [5001, "Alice", 1, 0, 100, 1500, 1],
		"guild.GetMemberData(0) returns grade-sorted member tuple")
	_check(g_mod.GetMemberData(99) == [-1, "", 0, 0, 0, 0, 0],
		"guild.GetMemberData out-of-range returns sentinel tuple")
	_check(g_mod.MemberIndexToPID(0) == 5001 and g_mod.MemberIndexToPID(1) == 5002 and g_mod.MemberIndexToPID(9) == -1,
		"guild.MemberIndexToPID maps index to PID and -1 on invalid")
	_check(g_mod.IsMember(0) == 1 and g_mod.IsMember(1) == 1 and g_mod.IsMember(5) == 0,
		"guild.IsMember checks valid member index")
	_check(g_mod.GetGuildMemberLevelSummary() == 180, "guild.GetGuildMemberLevelSummary sums member levels")
	_check(g_mod.GetGuildMemberLevelAverage() == 90, "guild.GetGuildMemberLevelAverage averages member levels")
	_check(g_mod.GetGuildExperienceSummary() == 2000, "guild.GetGuildExperienceSummary sums member offers")

	plr.SetName("Alice")
	_check(g_mod.MainPlayerHasAuthority(g_mod.AUTH_ADD_MEMBER) == 1
		and g_mod.MainPlayerHasAuthority(g_mod.AUTH_NOTICE) == 1
		and g_mod.MainPlayerHasAuthority(g_mod.AUTH_SKILL) == 0,
		"guild.MainPlayerHasAuthority checks bitmask against main player's grade")

	# Guild skills & dragon power
	var skill_data: Dictionary = inst.GetGuildSkillDataRef()
	skill_data["bySkillPoint"] = 4
	skill_data["wGuildPoint"] = 350
	skill_data["wMaxGuildPoint"] = 1000
	var skill_levels: Array = skill_data["bySkillLevel"]
	skill_levels[2] = 6
	_check(g_mod.GetGuildSkillPoint() == 4, "guild.GetGuildSkillPoint returns skill points")
	_check(g_mod.GetDragonPowerPoint() == [350, 1000], "guild.GetDragonPowerPoint returns [cur, max]")
	g_mod.SetSkillIndex(10, 2)
	_check(g_mod.GetSkillIndex(10) == 2 and g_mod.GetSkillIndex(99) == 0,
		"guild.SetSkillIndex/GetSkillIndex maps slot to skill index")
	_check(g_mod.GetSkillLevel(10) == 6 and g_mod.GetSkillLevel(99) == 0,
		"guild.GetSkillLevel reads mapped skill index level")

	# Guild building list
	var buildings: Array = [{"vnum": 14010, "name": "Blacksmith"}]
	inst.SetGuildBuildingList(buildings)
	_check(g_mod.GetGuildBuildingList() == buildings, "guild.GetGuildBuildingList returns stored list")

	# Constants
	_check(g_mod.AUTH_ADD_MEMBER == 1 and g_mod.AUTH_REMOVE_MEMBER == 2 and g_mod.AUTH_NOTICE == 4
		and g_mod.AUTH_SKILL == 8 and g_mod.ENEMY_GUILD_SLOT_MAX_COUNT == 6,
		"guild.constants match C++ definitions")

	# Destroy resets everything
	g_mod.Destroy()
	_check(g_mod.IsGuildEnable() == 0 and g_mod.GetGuildID() == 0 and g_mod.GetMemberCount() == 0
		and g_mod.GetGuildBoardCommentCount() == 0 and g_mod.GetSkillIndex(10) == 0
		and g_mod.GetGuildBuildingList() == null,
		"guild.Destroy resets all guild state")

	inst.m_mapGID_MarkID.clear()
	inst.SetMarkPathPrefix("0")
	plr.Clear()


# ---------------------------------------------------------------------------
# 7. player (141 rows)
# ---------------------------------------------------------------------------
func test_player_parity() -> void:
	var p_mod: Variant = _cls("player")
	var p_cls: Variant = _cls("CPythonPlayer")
	var gt_cls: Variant = _cls("GameType")
	var im_cls: Variant = _cls("CItemManager")
	var id_cls: Variant = _cls("CItemData")
	var pi_cls: Variant = _cls("CPythonItem")
	var g_cls: Variant = _cls("CPythonGuild")
	var gimg_cls: Variant = _cls("CGraphicImage")
	_check(p_mod != null and p_cls != null and gt_cls != null and im_cls != null and id_cls != null,
		"player & engine dependencies load")
	if p_mod == null or p_cls == null or gt_cls == null or im_cls == null or id_cls == null:
		return

	var inst: Object = p_cls.Instance()
	var item_mgr: Object = im_cls.Instance()
	var py_item: Object = pi_cls.Instance()
	var rec := _NetRecorder.new()
	var game_wnd := _FakeGameWindow.new()
	var cm := _FakeCharMgr.new()

	var main_actor := _FakeActor.new()
	main_actor.vid = 1001
	main_actor.actor_name = "Hero"
	main_actor.empire = 1
	main_actor.pos = Vector3(100.0, 100.0, 0.0)
	main_actor.in_safe = true
	main_actor.mounting_horse = true
	main_actor.alignment = 1500
	main_actor.alignment_grade = 2

	var ally_actor := _FakeActor.new()
	ally_actor.vid = 2002
	ally_actor.actor_name = "AllyPC"
	ally_actor.empire = 1
	ally_actor.pos = Vector3(400.0, 500.0, 0.0)
	ally_actor.is_pc = true

	var enemy_actor := _FakeActor.new()
	enemy_actor.vid = 2003
	enemy_actor.actor_name = "EnemyPC"
	enemy_actor.empire = 2
	enemy_actor.pos = Vector3(100.0, 200.0, 0.0)

	cm.main_actor = main_actor
	cm.actors[1001] = main_actor
	cm.actors[2002] = ally_actor
	cm.actors[2003] = enemy_actor

	p_cls._net_stream_override = rec
	p_cls._char_mgr_override = cm
	p_mod.Clear()
	var test_vnums: Array[int] = _register_test_item_protos(item_mgr, id_cls)

	# --- AutoPotion & Affect ---
	_check(p_mod.GetAutoPotionInfo(0) == [false, 0, 0, 0], "player.GetAutoPotionInfo(0) defaults to inactive")
	p_mod.SetAutoPotionInfo(0, true, 4500, 10000, 12)
	_check(p_mod.GetAutoPotionInfo(0) == [true, 4500, 10000, 12],
		"player.SetAutoPotionInfo/GetAutoPotionInfo stores and reads HP auto-potion")
	_check(p_mod.GetAutoPotionInfo(99) == [false, 0, 0, 0], "player.GetAutoPotionInfo handles out-of-range type")

	_check(p_mod.CheckAffect(200, 1) == 0, "player.CheckAffect returns 0 when unset")
	inst.SetAffect(200, 1, true)
	_check(p_mod.CheckAffect(200, 1) == 1, "player.CheckAffect returns 1 when active")
	inst.ClearAffects()
	_check(p_mod.CheckAffect(200, 1) == 0, "player.CheckAffect returns 0 after ClearAffects")

	# --- Aura Refine (15 rows) ---
	_check(p_mod.IsAuraRefineWindowEmpty() == 1, "player.IsAuraRefineWindowEmpty is 1 initially")
	_check(p_mod.GetAuraCurrentItemSlotCount() == 0, "player.GetAuraCurrentItemSlotCount is 0 initially")
	_check(p_mod.IsAuraRefineWindowOpen() == 0, "player.IsAuraRefineWindowOpen is 0 initially")
	_check(p_mod.GetAuraRefineWindowType() == 0, "player.GetAuraRefineWindowType is 0 initially")
	_check(p_mod.FineMoveAuraItemSlot() == 0, "player.FineMoveAuraItemSlot finds slot 0 when empty")

	inst.m_bAuraRefineWindowOpen = true
	inst.m_bAuraRefineWindowType = 2
	inst.m_aAuraItems[0]["vnum"] = 49001
	inst.m_aAuraItems[0]["count"] = 2
	inst.m_aAuraItems[0]["alSockets"][1] = 777
	inst.m_aAuraItems[0]["aAttr"][0] = {"bType": 1, "sValue": 500}
	inst.m_aAuraRefineInfoLevel = [1, 50]
	inst.m_aAuraRefineInfoExpPct = [25, 80]

	_check(p_mod.GetAuraItemID(0) == 49001 and p_mod.GetAuraItemID(9) == 0, "player.GetAuraItemID reads aura slot vnum")
	_check(p_mod.GetAuraItemCount(0) == 2 and p_mod.GetAuraItemCount(9) == 0, "player.GetAuraItemCount reads aura slot count")
	_check(p_mod.GetAuraItemMetinSocket(0, 1) == 777 and p_mod.GetAuraItemMetinSocket(0, 99) == 0,
		"player.GetAuraItemMetinSocket reads aura socket")
	_check(p_mod.GetAuraItemAttribute(0, 0) == [1, 500] and p_mod.GetAuraItemAttribute(0, 99) == [0, 0],
		"player.GetAuraItemAttribute reads aura attribute")
	_check(p_mod.IsAuraRefineWindowEmpty() == 0, "player.IsAuraRefineWindowEmpty is 0 with item present")
	_check(p_mod.GetAuraCurrentItemSlotCount() == 1, "player.GetAuraCurrentItemSlotCount is 1")
	_check(p_mod.IsAuraRefineWindowOpen() == 1, "player.IsAuraRefineWindowOpen is 1 when open")
	_check(p_mod.GetAuraRefineWindowType() == 2, "player.GetAuraRefineWindowType returns window type")
	_check(p_mod.FineMoveAuraItemSlot() == 1, "player.FineMoveAuraItemSlot finds next free slot 1")

	p_mod.SetAuraActivatedItemSlot(0, gt_cls.INVENTORY, 15)
	_check(p_mod.FindActivatedAuraSlot(gt_cls.INVENTORY, 15) == 0,
		"player.SetAuraActivatedItemSlot & FindActivatedAuraSlot find activated slot")
	_check(p_mod.FindUsingAuraSlot(0) == [gt_cls.INVENTORY, 15],
		"player.FindUsingAuraSlot returns [window_type, cell]")
	_check(p_mod.GetAuraRefineInfo(1, 0) == 1 and p_mod.GetAuraRefineInfo(50, 3) == 2000
		and p_mod.GetAuraRefineInfo(251, 0) == 0,
		"player.GetAuraRefineInfo looks up level table and bounds-checks")
	_check(p_mod.GetAuraRefineInfoExpPer(0) == 25 and p_mod.GetAuraRefineInfoExpPer(1) == 80,
		"player.GetAuraRefineInfoExpPer returns exp percentage")
	_check(p_mod.GetAuraRefineInfoLevel(0) == 1 and p_mod.GetAuraRefineInfoLevel(1) == 50,
		"player.GetAuraRefineInfoLevel returns aura level")

	# --- Inventory, Equipment, Slots, Refine & Item Checks ---
	_check(p_mod.NPOS() == [gt_cls.RESERVED_WINDOW, gt_cls.WORD_MAX], "player.NPOS returns [RESERVED_WINDOW, 0xFFFF]")

	p_mod.SetItemData(0, 990001, 2)
	p_mod.SetItemData(1, 990001, 3)
	p_mod.SetItemData(2, 990002, 5)
	p_mod.SetItemData(3, 990003, 1)
	p_mod.SetItemData(4, 990007, 1)
	p_mod.SetItemData(5, 990008, 1)
	p_mod.SetItemData(6, 990009, 1)
	inst.SetItemData(gt_cls.TItemPos(gt_cls.INVENTORY, 0), {
		"vnum": 990001,
		"count": 2,
		"flags": 0x15,
		"alSockets": [1, 28430, 0, 0, 0, 0],
		"aAttr": [{"bType": 72, "sValue": 35}],
		"transmutation": 149,
		"refine_element": 203,
	})
	_check(p_mod.GetItemSlotIndex(990002) == 2 and p_mod.GetItemSlotIndex(888888) == -1,
		"player.GetItemSlotIndex finds item slot or -1")
	_check(p_mod.GetItemFlags(0) == 0x15, "player.GetItemFlags reads item flags")
	_check(p_mod.GetItemCountByVnum(990001) == 5, "player.GetItemCountByVnum sums stacks across inventory")
	_check(p_mod.IsAntiFlagBySlot(0, id_cls.ITEM_ANTIFLAG_DROP) == 1
		and p_mod.IsAntiFlagBySlot(gt_cls.INVENTORY, 0, id_cls.ITEM_ANTIFLAG_SELL) == 0,
		"player.IsAntiFlagBySlot checks proto anti-flags in 2-arg and 3-arg forms")
	_check(p_mod.GetItemTypeBySlot(0) == id_cls.ITEM_TYPE_WEAPON
		and p_mod.GetItemSubTypeBySlot(0) == id_cls.WEAPON_SWORD,
		"player.GetItemTypeBySlot & GetItemSubTypeBySlot read proto type/subtype")
	_check(p_mod.GetISellItemPrice(0) == 5000 and p_mod.GetISellItemPrice(2) == 1000,
		"player.GetISellItemPrice multiplies by count unless COUNT_PER_1GOLD")
	_check(p_mod.GetItemTransmutation(0) == 149, "player.GetItemTransmutation returns transmutation vnum")
	_check(p_mod.GetItemRefineElement(0) == 203, "player.GetItemRefineElement returns refine element")

	# Item setters (SetItemData, SetItemMetinSocket, SetItemAttribute, SetItemCount, MoveItem, GetItemLink)
	p_mod.SetItemMetinSocket(2, 0, 1)
	p_mod.SetItemMetinSocket(gt_cls.INVENTORY, 2, 1, 28435)
	_check(p_mod.GetItemMetinSocket(2, 0) == 1 and p_mod.GetItemMetinSocket(2, 1) == 28435,
		"player.SetItemMetinSocket updates sockets in 3-arg and 4-arg forms")
	p_mod.SetItemAttribute(6, 0, 1, 1500)
	p_mod.SetItemAttribute(gt_cls.INVENTORY, 6, 1, 17, 10)
	_check(p_mod.GetItemAttribute(6, 0) == [1, 1500] and p_mod.GetItemAttribute(6, 1) == [17, 10],
		"player.SetItemAttribute updates attrs in 4-arg and 5-arg forms")
	p_mod.SetItemCount(1, 7)
	_check(p_mod.GetItemCount(1) == 7, "player.SetItemCount updates item stack count")
	p_mod.SetItemCount(gt_cls.INVENTORY, 1, 0)
	_check(p_mod.GetItemCount(1) == 0 and p_mod.isItem(1) == 1 and p_mod.GetItemIndex(1) == 990001,
		"player.SetItemCount(0) keeps the slot: count reads 0, vnum stays (PythonPlayer.cpp:769)")
	p_mod.SetItemCount(gt_cls.INVENTORY, 1, 5)
	_check(p_mod.GetItemCount(1) == 5 and p_mod.GetItemIndex(1) == 990001,
		"player.SetItemCount after a zero restores the count (the old erase dropped later updates)")

	var link: String = p_mod.GetItemLink(0)
	_check(link.contains("Hitem:") and link.contains("[TestBlade+7]"),
		"player.GetItemLink formats hyperlink with vnum and item name")

	p_mod.MoveItem(gt_cls.TItemPos(gt_cls.INVENTORY, 0), gt_cls.TItemPos(gt_cls.INVENTORY, 10))
	_check(p_mod.isItem(0) == 0 and p_mod.GetItemIndex(10) == 990001 and p_mod.GetItemTransmutation(10) == 149,
		"player.MoveItem moves item data between slots")
	p_mod.MoveItem(gt_cls.TItemPos(gt_cls.INVENTORY, 10), gt_cls.TItemPos(gt_cls.INVENTORY, 0))

	# Slot range predicates
	_check(p_mod.IsEquipmentSlot(gt_cls.c_Equipment_Start) == 1 and p_mod.IsEquipmentSlot(0) == 0,
		"player.IsEquipmentSlot checks equipment cell range")
	_check(p_mod.IsDSEquipmentSlot(gt_cls.c_DragonSoul_Equip_Start) == 1 and p_mod.IsDSEquipmentSlot(0) == 0,
		"player.IsDSEquipmentSlot checks dragon soul equip range")
	_check(p_mod.IsCostumeSlot(gt_cls.c_Costume_Slot_Start) == 1 and p_mod.IsCostumeSlot(0) == 0,
		"player.IsCostumeSlot checks costume slot range")
	_check(p_mod.IsValuableItem(0) == 1 and p_mod.IsValuableItem(6) == 1,
		"player.IsValuableItem returns 1 for weapon and attributed item")
	p_mod.SetItemData(7, 990009, 1)
	_check(p_mod.IsValuableItem(7) == 0, "player.IsValuableItem returns 0 for plain unattributed misc item")

	_check(p_mod.IsBeltInventorySlot(gt_cls.c_Belt_Inventory_Slot_Start) == 1 and p_mod.IsBeltInventorySlot(0) == 0,
		"player.IsBeltInventorySlot checks belt inventory range")
	_check(p_mod.IsEquippingBelt() == 0 and p_mod.IsAvailableBeltInventoryCell(gt_cls.c_Belt_Inventory_Slot_Start) == 0,
		"player.IsEquippingBelt & IsAvailableBeltInventoryCell are 0 without belt")
	p_mod.SetItemData(gt_cls.c_Equipment_Start + 10, 990002, 1)
	_check(p_mod.IsEquippingBelt() == 1 and p_mod.IsAvailableBeltInventoryCell(gt_cls.c_Belt_Inventory_Slot_Start) == 1,
		"player.IsEquippingBelt & IsAvailableBeltInventoryCell are 1 with belt equipped")

	_check(p_mod.IsOpenPrivateShop() == 0, "player.IsOpenPrivateShop defaults to 0")
	inst.m_isOpenPrivateShop = true
	_check(p_mod.IsOpenPrivateShop() == 1, "player.IsOpenPrivateShop returns 1 when open")
	inst.m_isOpenPrivateShop = false

	# Grade, Refine, Detach, Unlock, AttachMetin, RefineGradeScroll
	_check(p_mod.GetItemGrade(990001) == 7 and p_mod.GetItemGrade(990009) == 0,
		"player.GetItemGrade parses +grade suffix from item name")
	_check(p_mod.IsRefineGradeScroll(3) == 1 and p_mod.IsRefineGradeScroll(0) == 0,
		"player.IsRefineGradeScroll detects USE_TUNING scroll")
	p_mod.SetItemData(8, 990010, 1)
	_check(p_mod.CanRefine(990003, 0) == p_cls.REFINE_OK
		and p_mod.CanRefine(990003, 8) == p_cls.REFINE_NOT_NEXT_GRADE_ITEM
		and p_mod.CanRefine(990003, 5) == p_cls.REFINE_CANT_REFINE_ROD
		and p_mod.CanRefine(990009, 0) == p_cls.REFINE_CANT,
		"player.CanRefine checks scroll, rod, and refine grade")
	_check(p_mod.CanDetach(990004, 0) == p_cls.DETACH_METIN_OK
		and p_mod.CanDetach(990004, 7) == p_cls.DETACH_METIN_CANT,
		"player.CanDetach returns OK when metin socket > 1")
	_check(p_mod.CanUnlock(990006, 4) == 1 and p_mod.CanUnlock(990006, 0) == 0,
		"player.CanUnlock matches treasure key to treasure box")
	_check(p_mod.CanAttachMetin(990005, 0) == p_cls.ATTACH_METIN_OK
		and p_mod.CanAttachMetin(990005, 2) == p_cls.ATTACH_METIN_NOT_MATCHABLE_ITEM
		and p_mod.CanAttachMetin(990005, gt_cls.c_Equipment_Start) == p_cls.ATTACH_METIN_CANT_ATTACH_TO_EQUIPMENT,
		"player.CanAttachMetin validates wear flags, empty socket, and equipment guard")

	_check(p_mod.SlotTypeToInvenType(gt_cls.SLOT_TYPE_INVENTORY) == gt_cls.INVENTORY
		and p_mod.SlotTypeToInvenType(gt_cls.SLOT_TYPE_DRAGON_SOUL_INVENTORY) == gt_cls.DRAGON_SOUL_INVENTORY
		and p_mod.SlotTypeToInvenType(gt_cls.SLOT_TYPE_AURA) == gt_cls.AURA_REFINE
		and p_mod.SlotTypeToInvenType(gt_cls.SLOT_TYPE_SWITCHBOT) == gt_cls.SWITCHBOT,
		"player.SlotTypeToInvenType maps slot types to inventory windows")

	rec.clear()
	p_mod.SendDragonSoulRefine(1, {0: [gt_cls.DRAGON_SOUL_INVENTORY, 4], 1: [gt_cls.DRAGON_SOUL_INVENTORY, 5]})
	_check(rec.calls.size() == 1 and String(rec.calls[0]["method"]) == "SendDragonSoulRefinePacket"
		and int(rec.calls[0]["args"][0]) == 1
		and rec.calls[0]["args"][1][0] == gt_cls.TItemPos(gt_cls.DRAGON_SOUL_INVENTORY, 4),
		"player.SendDragonSoulRefine builds 15-slot TItemPos array and dispatches packet")

	# --- Ground Picking ---
	rec.clear()
	inst.SetMainCharacterPosition(Vector3(100.0, 100.0, 0.0))
	py_item.CreateItem(77701, 990001, 110.0, 100.0, 0.0)
	p_mod.PickCloseItem()
	p_mod.PickCloseItemVector()
	p_mod.SendClickItemPacket(77702)
	_check(rec.calls.size() == 3
		and rec.calls[0]["method"] == "SendItemPickUpPacket" and rec.calls[0]["args"] == [77701]
		and rec.calls[1]["method"] == "SendItemPickUpPacket" and rec.calls[1]["args"] == [77701]
		and rec.calls[2]["method"] == "SendItemPickUpPacket" and rec.calls[2]["args"] == [77702],
		"player.PickCloseItem, PickCloseItemVector, SendClickItemPacket dispatch item pickup")
	py_item.DeleteItem(77701)

	# --- Game Window, Effects, Mouse, Camera, Input ---
	p_mod.SetGameWindow(game_wnd)
	_check(inst.m_ppyGameWindow == game_wnd, "player.SetGameWindow stores window handler")
	p_mod.RegisterEffect(901, "d:/ymir work/effect/etc/levelup_1/level_up.mse")
	_check(inst.m_RegisteredEffects.has(901) and String(inst.m_RegisteredEffects[901]["file"]).ends_with("level_up.mse"),
		"player.RegisterEffect registers effect path")

	p_mod.SetMouseFunc(p_cls.MB_LEFT, p_cls.MBF_MOVE)
	_check(p_mod.GetMouseFunc(p_cls.MB_LEFT) == p_cls.MBF_MOVE, "player.SetMouseFunc/GetMouseFunc updates button binding")
	p_mod.SetMouseState(p_cls.MB_LEFT, p_cls.MBS_PRESS)
	_check(inst.m_aeMBSButton[p_cls.MB_LEFT] == p_cls.MBS_PRESS and inst.m_isDirMov,
		"player.SetMouseState(MB_LEFT, MBS_PRESS) sets press state and directional move")
	p_mod.SetMouseState(p_cls.MB_LEFT, p_cls.MBS_CLICK)
	_check(not inst.m_isDirMov and main_actor.stop_calls >= 1,
		"player.SetMouseState(MB_LEFT, MBS_CLICK) stops directional move")
	p_mod.SetMouseMiddleButtonState(1)
	_check(inst.m_iMouseMiddleButtonState == 1, "player.SetMouseMiddleButtonState updates middle button state")

	p_mod.SetAutoCameraRotationSpeed(45.0)
	_check(is_equal_approx(inst.m_fAutoCameraRotationSpeed, 45.0), "player.SetAutoCameraRotationSpeed updates speed")
	inst.m_fCameraRotation = 90.0
	p_mod.ResetCameraRotation()
	_check(is_equal_approx(inst.m_fCameraRotation, 0.0) and is_equal_approx(inst.m_fAutoCameraRotationSpeed, 0.0),
		"player.ResetCameraRotation zeros camera rotation and auto speed")
	p_mod.SetQuickCameraMode(true)
	_check(inst.m_isQuickCameraMode, "player.SetQuickCameraMode enables quick camera mode")
	p_mod.SetQuickCameraMode(false)

	p_mod.SetAttackKeyState(true)
	_check(inst.m_isAttackKeyDown, "player.SetAttackKeyState(true) sets attack key down")
	p_mod.SetAttackKeyState(false)
	_check(not inst.m_isAttackKeyDown, "player.SetAttackKeyState(false) releases attack key")

	p_mod.SetSingleDIKKeyState(p_cls.DIK_UP, true)
	_check(inst.m_isUp and inst.m_isDirKey and inst.m_isMoving,
		"player.SetSingleDIKKeyState(DIK_UP, true) activates directional walking")
	p_mod.EndKeyWalkingImmediately()
	_check(not inst.m_isUp and not inst.m_isDirKey and not inst.m_isMoving,
		"player.EndKeyWalkingImmediately stops key walking")

	p_mod.StartMouseWalking()
	_check(inst.m_isMouseWalking, "player.StartMouseWalking sets mouse walking")
	p_mod.EndMouseWalking()
	_check(not inst.m_isMouseWalking, "player.EndMouseWalking clears mouse walking")

	# --- Main Character, Actor Relations, Emotions, Target, Update/Render ---
	p_mod.SetMainCharacterIndex(1001)
	_check(p_mod.IsMainCharacterIndex(1001) == 1 and p_mod.IsMainCharacterIndex(2002) == 0,
		"player.SetMainCharacterIndex & IsMainCharacterIndex match main VID")
	_check(p_mod.IsSameEmpire(2002) == 1 and p_mod.IsSameEmpire(2003) == 0,
		"player.IsSameEmpire compares main actor empire with target")
	inst.AddRevengeInstance(2003)
	_check(p_mod.IsRevengeInstance(2003) == 1 and p_mod.IsRevengeInstance(2002) == 0,
		"player.IsRevengeInstance tracks revenge VID set")
	inst.AddCantFightInstance(2003)
	_check(p_mod.IsCantFightInstance(2003) == 1 and p_mod.IsCantFightInstance(2002) == 0,
		"player.IsCantFightInstance tracks cant-fight VID set")
	_check(is_equal_approx(p_mod.GetCharacterDistance(2002), 500.0) and is_equal_approx(p_mod.GetCharacterDistance(9999), -1.0),
		"player.GetCharacterDistance computes 2D distance to target actor")
	_check(p_mod.IsInSafeArea() == 1, "player.IsInSafeArea reads main actor safezone flag")
	main_actor.in_safe = false
	_check(p_mod.IsInSafeArea() == 0, "player.IsInSafeArea reflects safezone change")
	_check(p_mod.IsMountingHorse() == 1, "player.IsMountingHorse reads main actor mount state")
	main_actor.mounting_horse = false
	_check(p_mod.IsMountingHorse() == 0, "player.IsMountingHorse reflects dismount")
	_check(p_mod.GetAlignmentData() == [1500, 2], "player.GetAlignmentData returns [alignment, grade]")

	# ActEmotion without target vs with target
	game_wnd.events.clear()
	rec.clear()
	p_mod.ActEmotion(1)
	_check(p_mod.IsActingEmotion() == 0 and game_wnd.events.size() == 1 and game_wnd.events[0][0] == "OnCannotShotError",
		"player.ActEmotion without target triggers OnCannotShotError")
	p_mod.SetTarget(2002)
	_check(p_mod.GetTargetVID() == 2002, "player.SetTarget & GetTargetVID update target VID")
	p_mod.ActEmotion(1)
	_check(p_mod.IsActingEmotion() == 1 and rec.calls.size() >= 1 and String(rec.calls[rec.calls.size() - 1]["method"]) == "SendChatPacket",
		"player.ActEmotion with target sets IsActingEmotion and sends emotion command")
	inst.m_isActingEmotion = false

	p_mod.RegisterEmotionIcon(1, "d:/ymir work/ui/emotion/clap.tga")
	var emo_img: Variant = p_mod.GetEmotionIconImage(1)
	_check(emo_img != null and is_instance_of(emo_img, gimg_cls) and p_mod.GetEmotionIconImage(999) == null,
		"player.RegisterEmotionIcon & GetEmotionIconImage store and retrieve CGraphicImage")

	game_wnd.events.clear()
	p_mod.OpenCharacterMenu(2002)
	_check(game_wnd.events.size() == 1 and game_wnd.events[0] == ["SetPCTargetBoard", 2002, "AllyPC"],
		"player.OpenCharacterMenu triggers SetPCTargetBoard on game window")

	# Update & Render
	p_mod.Render()
	_check(inst.m_bTargetEffectRendered, "player.Render marks target effect rendered for alive target")
	p_mod.SetSkill(1, 3)
	inst.m_aSkillInst[1]["isCoolTime"] = true
	inst.m_aSkillInst[1]["fCoolTime"] = 0.001
	inst.m_aSkillInst[1]["fLastUsedTime"] = 0.0
	p_mod.Update()
	_check(not bool(inst.m_aSkillInst[1]["isCoolTime"]), "player.Update expires elapsed skill cooldowns")

	# --- Skills & Cooldowns & Debug Toggles ---
	p_mod.SetSkill(2, 4)
	_check(p_mod.GetSkillSlotIndex(4) == 2 and p_mod.GetSkillSlotIndex(999) == -1,
		"player.SetSkill & GetSkillSlotIndex map skill index to slot")
	inst.m_aSkillInst[2]["fcurEfficientPercentage"] = 0.45
	inst.m_aSkillInst[2]["fnextEfficientPercentage"] = 0.55
	_check(is_equal_approx(p_mod.GetSkillCurrentEfficientPercentage(2), 0.45),
		"player.GetSkillCurrentEfficientPercentage returns current percentage")
	_check(is_equal_approx(p_mod.GetSkillNextEfficientPercentage(2), 0.55),
		"player.GetSkillNextEfficientPercentage returns next percentage")

	rec.clear()
	p_mod.ClickSkillSlot(2)
	_check(inst.m_dwCurrentSkillIndex == 4 and rec.calls.size() == 1
		and rec.calls[0]["method"] == "SendUseSkillPacket" and rec.calls[0]["args"] == [4, 2002],
		"player.ClickSkillSlot selects skill and sends SendUseSkillPacket")
	p_mod.ChangeCurrentSkillNumberOnly(1)
	_check(inst.m_dwCurrentSkillIndex == 3, "player.ChangeCurrentSkillNumberOnly changes current skill without sending")

	inst.SetSkillCoolTime(4, 30.0)
	_check(p_mod.IsSkillCoolTime(2) == 1, "player.IsSkillCoolTime returns 1 during active cooldown")
	var ct: Array = p_mod.GetSkillCoolTime(2)
	_check(ct.size() == 2 and float(ct[0]) > 0.0 and is_equal_approx(float(ct[1]), 30.0),
		"player.GetSkillCoolTime returns [remaining, total]")

	inst.SetSkillActive(2, true)
	_check(p_mod.IsSkillActive(2) == 1 and p_mod.IsSkillActive(1) == 0, "player.IsSkillActive reflects active flag")

	rec.clear()
	p_mod.UseGuildSkill(2)
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendUseSkillPacket",
		"player.UseGuildSkill invokes guild skill slot")
	_check(p_mod.AffectIndexToSkillIndex(151) == 151, "player.AffectIndexToSkillIndex maps affect index")

	p_mod.SetWeaponAttackBonusFlag(1)
	_check(inst.m_isWeaponAttackBonusFlag, "player.SetWeaponAttackBonusFlag(1) sets flag")
	p_mod.SetWeaponAttackBonusFlag(0)
	_check(not inst.m_isWeaponAttackBonusFlag, "player.SetWeaponAttackBonusFlag(0) clears flag")

	_check(p_mod.ToggleCoolTime() == 0 and p_mod.IsSkillCoolTime(2) == 0 and p_mod.ToggleCoolTime() == 1,
		"player.ToggleCoolTime toggles cooldown enforcement")
	_check(p_mod.ToggleLevelLimit() == 0 and p_mod.ToggleLevelLimit() == 1,
		"player.ToggleLevelLimit toggles level limit flag")

	p_mod.ClearSkillDict()
	_check(p_mod.GetSkillSlotIndex(4) == -1 and p_mod.IsSkillActive(2) == 0,
		"player.ClearSkillDict wipes all skill slots")

	# --- Identity, Status, Currencies, Premium, Protected, ExtendInven, WorldBoss, Guild ---
	inst.SetRace(5)
	_check(p_mod.GetRace() == 5 and p_mod.GetJob() == 1, "player.GetRace & GetJob return race and race%4")
	p_mod.SetPlayTime(12345)
	_check(p_mod.GetPlayTime() == 12345, "player.SetPlayTime & GetPlayTime store play time")

	rec.clear()
	p_mod.SendPremiumPlayersOpenRequest()
	p_mod.SendPremiumPlayersListRequest()
	p_mod.SendPremiumPlayersActivateRequest()
	_check(rec.calls.size() == 3
		and rec.calls[0]["method"] == "SendPremiumPlayersOpenRequest"
		and rec.calls[1]["method"] == "SendPremiumPlayersListRequest"
		and rec.calls[2]["method"] == "SendPremiumPlayersActivateRequest",
		"player.SendPremiumPlayers*Request dispatch premium requests")
	inst.SetPremium(true)
	inst.SetPremiumTime(3600)
	_check(p_mod.IsPremium() == 1 and p_mod.GetPremiumTime() == 3600,
		"player.IsPremium & GetPremiumTime return premium state")

	p_mod.ActivateProtectedSystem("sec123", true)
	_check(p_mod.IsSecured() == true and inst.m_strProtectedPassword == "sec123",
		"player.ActivateProtectedSystem & IsSecured enable security lock")
	p_mod.ChangeProtectedSystemPassword("wrong", "nope")
	_check(inst.m_strProtectedPassword == "sec123",
		"player.ChangeProtectedSystemPassword rejects wrong current password")
	p_mod.ChangeProtectedSystemPassword("sec123", "new456")
	_check(inst.m_strProtectedPassword == "new456",
		"player.ChangeProtectedSystemPassword updates password on match")
	p_mod.ActivateProtectedSystem("new456", false)
	_check(p_mod.IsSecured() == false, "player.IsSecured false after deactivation")

	p_mod.SetStatus(p_mod.LEVEL, 99)
	p_mod.SetStatus(p_mod.ELK, 5000000)
	p_mod.SetStatus(p_cls.POINT_GAYA, 320)
	p_mod.SetStatus(p_cls.POINT_BLACK, 3)
	_check(p_mod.GetLevel() == 99, "player.SetStatus & GetLevel reflect LEVEL point")
	_check(p_mod.GetMoney() == 5000000, "player.GetMoney returns ELK status")
	_check(p_mod.GetGaya() == 320, "player.GetGaya returns POINT_GAYA status")
	_check(p_mod.GetExtendInvenStage() == 3, "player.GetExtendInvenStage returns POINT_BLACK stage")
	_check(p_mod.IsExtendInvenKey(p_cls.INVENTORY_OPEN_KEY_VNUM) == 1
		and p_mod.IsExtendInvenKey(p_cls.INVENTORY_OPEN_KEY_VNUM2) == 1
		and p_mod.IsExtendInvenKey(19) == 0,
		"player.IsExtendInvenKey matches inventory expansion key vnums")

	p_mod.SetWorldBossEnable(true)
	_check(inst.GetWorldBossEnable() == true, "player.SetWorldBossEnable toggles world boss enable")
	inst.SetName("Hero")
	inst.m_vecWorldBossRanking = [
		{"szPlayerName": "Alpha", "szGuildName": "Vanguard", "bEmpire": 2},
		{"szPlayerName": "Hero", "szGuildName": "Knights", "bEmpire": 1},
	]
	_check(p_mod.GetWorldBossRankingSize() == 2, "player.GetWorldBossRankingSize returns ranking size")
	_check(p_mod.GetWorldBossRanking(0) == ["Alpha", "Vanguard", 2] and p_mod.GetWorldBossRanking(9) == ["", "", 0],
		"player.GetWorldBossRanking returns row or fallback")
	_check(p_mod.GetMyWorldBossRanking() == [2, "Hero", "Knights", 1],
		"player.GetMyWorldBossRanking returns 1-based rank for main player")

	inst.SetGuildID(55)
	g_cls.Instance().RegisterGuildName(55, "Knights")
	_check(p_mod.GetGuildName() == "Knights", "player.GetGuildName resolves guild name via CPythonGuild")
	g_cls.Instance().Destroy()

	# --- QuickSlots ---
	p_mod.SetQuickPage(2)
	_check(p_mod.LocalQuickSlotIndexToGlobalQuickSlotIndex(3) == 27,
		"player.SetQuickPage & LocalQuickSlotIndexToGlobalQuickSlotIndex compute global slot")
	rec.clear()
	p_mod.RequestAddLocalQuickSlot(3, gt_cls.SLOT_TYPE_INVENTORY, 5)
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendQuickSlotAddPacket"
		and rec.calls[0]["args"] == [27, gt_cls.SLOT_TYPE_INVENTORY, 5],
		"player.RequestAddLocalQuickSlot sends add packet for global slot")

	inst.AddQuickSlot(24, gt_cls.SLOT_TYPE_INVENTORY, 1)
	rec.clear()
	p_mod.RequestAddToEmptyLocalQuickSlot(gt_cls.SLOT_TYPE_INVENTORY, 9)
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendQuickSlotAddPacket"
		and rec.calls[0]["args"] == [25, gt_cls.SLOT_TYPE_INVENTORY, 9],
		"player.RequestAddToEmptyLocalQuickSlot picks first empty slot on page")

	rec.clear()
	p_mod.RequestDeleteGlobalQuickSlot(24)
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendQuickSlotDelPacket"
		and rec.calls[0]["args"] == [24],
		"player.RequestDeleteGlobalQuickSlot sends delete packet")

	rec.clear()
	p_mod.RequestMoveGlobalQuickSlotToLocalQuickSlot(24, 5)
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendQuickSlotMovePacket"
		and rec.calls[0]["args"] == [24, 29],
		"player.RequestMoveGlobalQuickSlotToLocalQuickSlot sends move packet")

	# RequestUseLocalQuickSlot for inventory, skill, emotion
	p_mod.SetSkill(1, 3)
	inst.AddQuickSlot(24, gt_cls.SLOT_TYPE_INVENTORY, 4)
	inst.AddQuickSlot(25, gt_cls.SLOT_TYPE_SKILL, 1)
	inst.AddQuickSlot(26, gt_cls.SLOT_TYPE_EMOTION, 7)
	rec.clear()
	game_wnd.events.clear()
	p_mod.RequestUseLocalQuickSlot(0)
	p_mod.RequestUseLocalQuickSlot(1)
	p_mod.RequestUseLocalQuickSlot(2)
	_check(rec.calls.size() == 2
		and rec.calls[0]["method"] == "SendItemUsePacket" and rec.calls[0]["args"] == [{"window_type": gt_cls.INVENTORY, "cell": 4}]
		and rec.calls[1]["method"] == "SendUseSkillPacket" and rec.calls[1]["args"][0] == 3
		and game_wnd.events.size() == 1 and game_wnd.events[0] == ["BINARY_ActEmotion", 7],
		"player.RequestUseLocalQuickSlot handles inventory, skill, and emotion slots")

	p_mod.RemoveQuickSlotByValue(gt_cls.SLOT_TYPE_INVENTORY, 4)
	_check(inst.GetGlobalQuickSlot(24) == [0, 0] and inst.GetGlobalQuickSlot(25) == [gt_cls.SLOT_TYPE_SKILL, 1],
		"player.RemoveQuickSlotByValue clears matching slots only")

	# --- Party ---
	inst.AppendPartyMember(701, "LeaderPC")
	inst.LinkPartyMember(701, 3001)
	inst.UpdatePartyMemberInfo(701, p_cls.PARTY_ROLE_LEADER, 85)
	inst.UpdatePartyMemberAffect(701, 2, 15)
	inst.AppendPartyMember(702, "MemberPC")
	inst.LinkPartyMember(702, 3002)
	inst.UpdatePartyMemberInfo(702, 0, 60)

	_check(p_mod.IsPartyLeader(3001) == 1 and p_mod.IsPartyLeader(3002) == 0,
		"player.IsPartyLeader checks leader role by VID")
	_check(p_mod.IsPartyLeaderByPID(701) == 1 and p_mod.IsPartyLeaderByPID(702) == 0,
		"player.IsPartyLeaderByPID checks leader role by PID")
	_check(p_mod.GetPartyMemberHPPercentage(701) == 85 and p_mod.GetPartyMemberHPPercentage(702) == 60,
		"player.GetPartyMemberHPPercentage returns member HP pct")
	_check(p_mod.GetPartyMemberState(701) == p_cls.PARTY_ROLE_LEADER and p_mod.GetPartyMemberState(702) == 0,
		"player.GetPartyMemberState returns member state")
	var affects: Array = p_mod.GetPartyMemberAffects(701)
	_check(affects.size() == 7 and int(affects[2]) == 15,
		"player.GetPartyMemberAffects returns 7-element affect array")

	p_mod.RemovePartyMember(702)
	_check(p_mod.GetPartyMemberHPPercentage(702) == 0 and p_mod.IsPartyLeaderByPID(701) == 1,
		"player.RemovePartyMember erases single member")
	p_mod.ExitParty()
	_check(p_mod.IsPartyLeaderByPID(701) == 0 and p_mod.GetPartyMemberHPPercentage(701) == 0,
		"player.ExitParty clears entire party")

	# --- Constants (314 constants) ---
	_check(p_mod.LEVEL == 1 and p_mod.EXP == 3 and p_mod.HP == 5 and p_mod.ELK == 11
		and p_mod.MAX_NUM == 255 and p_mod.INVENTORY == 1 and p_mod.EQUIPMENT == 2
		and p_mod.DRAGON_SOUL_INVENTORY == 5 and p_mod.AURA_REFINE == 7 and p_mod.SWITCHBOT == 8
		and p_mod.EQUIPMENT_SLOT_START == 180 and p_mod.INVENTORY_SLOT_COUNT == 1370
		and p_mod.AURA_SLOT_MAX == 3 and p_mod.DRAGON_SOUL_GRADE_MAX == 6
		and p_mod.WORLD_BOSS_SUBHEADER_GC_RANKING == 2,
		"player.constants match C++ definitions")

	# --- Clear ---
	p_mod.Clear()
	_check(p_mod.GetLevel() == 0 and p_mod.GetTargetVID() == 0 and p_mod.GetItemIndex(0) == 0
		and p_mod.IsAuraRefineWindowOpen() == 0 and p_mod.GetWorldBossRankingSize() == 0,
		"player.Clear resets all player state cleanly")

	# Cleanup
	inst.m_mapEmotionIcon.clear()
	inst.m_RegisteredEffects.clear()
	inst.SetGameWindow(null)
	p_cls._net_stream_override = null
	p_cls._char_mgr_override = null
	_unregister_test_item_protos(item_mgr, test_vnums)


# ---------------------------------------------------------------------------
# 8. privateShop (53 rows)
# ---------------------------------------------------------------------------
func test_privateShop_parity() -> void:
	var ps_mod: Variant = _cls("privateShop")
	var ps_cls: Variant = _cls("CPythonPrivateShop")
	var psm_cls: Variant = _cls("CPythonPrivateShopManager")
	var plr_cls: Variant = _cls("CPythonPlayer")
	var im_cls: Variant = _cls("CItemManager")
	var id_cls: Variant = _cls("CItemData")
	_check(ps_mod != null and ps_cls != null and psm_cls != null, "privateShop & managers load")
	if ps_mod == null or ps_cls == null or psm_cls == null:
		return

	var inst: Object = ps_cls.Instance()
	var mgr: Object = psm_cls.Instance()
	var plr: Object = plr_cls.Instance()
	var item_mgr: Object = im_cls.Instance()
	var rec := _NetRecorder.new()
	var proj := _FakeGraphicProjector.new()
	var mm := _FakeMinimap.new()
	var tt := _FakeTextTail.new()

	ps_cls._network_stream_override = rec
	psm_cls._graphic_override = proj
	psm_cls._minimap_override = mm
	psm_cls._text_tail_override = tt
	inst.Destroy()
	plr.Clear()
	var test_vnums: Array[int] = _register_test_item_protos(item_mgr, id_cls)

	# --- Stock building (8 rows) ---
	ps_mod.AddItemStock(1, 5, 10, 250000, 2)
	ps_mod.AddItemStock(1, 6, 3, 100000, 1)
	_check(ps_mod.GetStockItemPrice(1, 5) == 250000 and ps_mod.GetStockItemPrice(1, 99) == 0,
		"privateShop.AddItemStock & GetStockItemPrice track stock gold price")
	_check(ps_mod.GetStockChequeItemPrice(1, 5) == 2 and ps_mod.GetStockChequeItemPrice(1, 6) == 1,
		"privateShop.GetStockChequeItemPrice tracks stock cheque price")
	_check(ps_mod.GetTotalStockGold() == 350000, "privateShop.GetTotalStockGold sums stock gold")
	_check(ps_mod.GetTotalStockCheque() == 3, "privateShop.GetTotalStockCheque sums stock cheque")

	rec.clear()
	ps_mod.BuildPrivateShop("BestDeals", 30000, 1, 2)
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendBuildPrivateShopPacket"
		and String(rec.calls[0]["args"][0]) == "BestDeals"
		and int(rec.calls[0]["args"][1]) == 30000
		and int(rec.calls[0]["args"][2]) == 1
		and int(rec.calls[0]["args"][3]) == 2
		and int(rec.calls[0]["args"][4][0]["wDisplayPos"]) == 3
		and int(rec.calls[0]["args"][4][1]["wDisplayPos"]) == 10,
		"privateShop.BuildPrivateShop sorts stock by wDisplayPos and dispatches packet")

	ps_mod.DeleteItemStock(1, 5)
	_check(ps_mod.GetStockItemPrice(1, 5) == 0 and ps_mod.GetTotalStockGold() == 100000,
		"privateShop.DeleteItemStock removes single item from stock")
	ps_mod.ClearPrivateShopStock()
	_check(ps_mod.GetTotalStockGold() == 0 and ps_mod.GetTotalStockCheque() == 0,
		"privateShop.ClearPrivateShopStock empties stock")

	# --- Shop metadata & viewed vs my shop (12 rows) ---
	inst.SetLocation(45000, 62000, 1)
	_check(ps_mod.GetLocation() == [45000, 62000, 1], "privateShop.GetLocation returns [x, y, channel]")
	inst.SetMyTitle("MyOwnShop")
	inst.SetTitle("OtherShop")
	_check(ps_mod.GetMyTitle() == "MyOwnShop", "privateShop.GetMyTitle returns my title")
	_check(ps_mod.GetTitle() == "OtherShop", "privateShop.GetTitle returns viewed shop title")
	inst.SetGold(500000)
	inst.SetCheque(4)
	_check(ps_mod.GetCheque() == 4, "privateShop.GetCheque returns cheque balance")
	inst.SetPremiumTime(7200)
	_check(ps_mod.GetPremiumTime() == 7200, "privateShop.GetPremiumTime returns premium time")
	inst.SetMyState(ps_mod.STATE_OPEN)
	inst.SetState(ps_mod.STATE_MODIFY)
	_check(ps_mod.GetMyState() == ps_mod.STATE_OPEN, "privateShop.GetMyState returns my state")
	_check(ps_mod.GetState() == ps_mod.STATE_MODIFY, "privateShop.GetState returns viewed state")
	inst.SetPageCount(2)
	_check(ps_mod.GetPageCount() == 2, "privateShop.GetPageCount returns page count")
	inst.SetActiveVID(8801)
	_check(ps_mod.GetActiveVID() == 8801, "privateShop.GetActiveVID returns active VID")

	inst.SetUnlockedSlots(12)
	inst.SetMainPlayerPrivateShop(false)
	_check(ps_mod.GetUnlockedSlots() == 12, "privateShop.GetUnlockedSlots returns viewed shop slots")
	plr.SetStatus(ps_cls.POINT_PRIVATE_SHOP_UNLOCKED_SLOT, 24)
	inst.SetMainPlayerPrivateShop(true)
	_check(ps_mod.GetUnlockedSlots() == 24, "privateShop.GetUnlockedSlots reads player status for main shop")

	# --- Shop items & totals (7 rows) ---
	inst.SetItemData({
		"wPos": 3,
		"dwVnum": 990001,
		"dwCount": 5,
		"TPrice": {"llGold": 150000, "dwCheque": 2},
		"alSockets": [28430, 1, 0, 0, 0, 0],
		"aAttr": [{"bType": 72, "sValue": 40}, {"bType": 1, "sValue": 1000}],
	}, true)
	_check(ps_mod.GetTotalGold() == 650000, "privateShop.GetTotalGold sums shop gold + listed item prices")
	_check(ps_mod.GetTotalCheque() == 6, "privateShop.GetTotalCheque sums shop cheque + listed item cheques")
	_check(ps_mod.GetItemCount(3) == 5 and ps_mod.GetItemCount(99) == 0,
		"privateShop.GetItemCount returns item count")
	_check(ps_mod.GetItemPrice(3) == 150000, "privateShop.GetItemPrice returns item gold price")
	_check(ps_mod.GetChequeItemPrice(3) == 2, "privateShop.GetChequeItemPrice returns item cheque price")
	_check(ps_mod.GetItemMetinSocket(3, 0) == 28430 and ps_mod.GetItemMetinSocket(3, 99) == 0,
		"privateShop.GetItemMetinSocket returns socket value")
	_check(ps_mod.GetItemAttribute(3, 0) == [72, 40] and ps_mod.GetItemAttribute(3, 99) == [0, 0],
		"privateShop.GetItemAttribute returns [bType, sValue]")

	# --- Search results (8 rows) ---
	inst.SetSearchItemData({
		"dwShopID": 4401,
		"wPos": 7,
		"dwVnum": 990001,
		"szOwnerName": "MerchantA",
		"dwCount": 2,
		"TPrice": {"llGold": 90000, "dwCheque": 1},
		"bState": ps_mod.STATE_AVAILABLE,
		"alSockets": [28437, 0, 0, 0, 0, 0],
		"aAttr": [{"bType": 17, "sValue": 10}],
	})
	_check(ps_mod.GetSearchResultMaxCount() == 1, "privateShop.GetSearchResultMaxCount returns count")
	ps_mod.SetSearchResultPage(3)
	_check(ps_mod.GetSearchResultPage() == 3, "privateShop.SetSearchResultPage & GetSearchResultPage track page")
	_check(ps_mod.GetSearchResult(0) == [990001, "MerchantA", 2, 90000, 1, ps_mod.STATE_AVAILABLE],
		"privateShop.GetSearchResult returns 6-element summary")
	_check(ps_mod.GetSearchItemVnum(0) == 990001 and ps_mod.GetSearchItemVnum(9) == 0,
		"privateShop.GetSearchItemVnum returns vnum")
	_check(ps_mod.GetSearchItemMetinSocket(0, 0) == 28437 and ps_mod.GetSearchItemMetinSocket(0, 99) == 0,
		"privateShop.GetSearchItemMetinSocket returns socket")
	_check(ps_mod.GetSearchItemAttribute(0, 0) == [17, 10] and ps_mod.GetSearchItemAttribute(0, 99) == [0, 0],
		"privateShop.GetSearchItemAttribute returns [bType, sValue]")
	ps_mod.ClearSearchResult()
	_check(ps_mod.GetSearchResultMaxCount() == 0 and ps_mod.GetSearchResultPage() == 0,
		"privateShop.ClearSearchResult clears results and resets page")

	# --- Sale history (9 rows) ---
	inst.SetSaleItemData({
		"szCustomer": "BuyerOne",
		"tTime": 1700005000,
		"TItem": {
			"dwVnum": 990001,
			"dwCount": 1,
			"TPrice": {"llGold": 120000, "dwCheque": 3},
			"alSockets": [28430, 0, 0, 0, 0, 0],
			"aAttr": [{"bType": 71, "sValue": 22}],
		},
	})
	_check(ps_mod.GetSaleItemMaxCount() == 1, "privateShop.GetSaleItemMaxCount returns count")
	_check(ps_mod.GetSaleItem(0) == ["TestBlade+7", 1700005000],
		"privateShop.GetSaleItem resolves item name via CItemManager and returns [name, time]")
	_check(ps_mod.GetSaleCustomerName(0) == "BuyerOne", "privateShop.GetSaleCustomerName returns customer")
	_check(ps_mod.GetSaleTime(0) == 1700005000, "privateShop.GetSaleTime returns timestamp")
	_check(ps_mod.GetSaleItemVnum(0) == 990001, "privateShop.GetSaleItemVnum returns sold vnum")
	_check(ps_mod.GetSaleItemPrice(0) == 120000, "privateShop.GetSaleItemPrice returns sold gold price")
	_check(ps_mod.GetSaleChequeItemPrice(0) == 3, "privateShop.GetSaleChequeItemPrice returns sold cheque price")
	_check(ps_mod.GetSaleItemMetinSocket(0, 0) == 28430 and ps_mod.GetSaleItemMetinSocket(0, 99) == 0,
		"privateShop.GetSaleItemMetinSocket returns sold item socket")
	_check(ps_mod.GetSaleItemAttribute(0, 0) == [71, 22] and ps_mod.GetSaleItemAttribute(0, 99) == [0, 0],
		"privateShop.GetSaleItemAttribute returns sold item attribute")

	# --- Market price (2 rows) ---
	_check(ps_mod.IsMarketItemPriceDataLoaded() == 0, "privateShop.IsMarketItemPriceDataLoaded initially 0")
	inst.SetMarketItemPriceDataLoaded(true)
	inst.SetMarketItemPrice(990001, 200000, 5)
	_check(ps_mod.IsMarketItemPriceDataLoaded() == 1, "privateShop.IsMarketItemPriceDataLoaded returns 1 when loaded")
	_check(ps_mod.GetMarketItemPrice(990001) == [200000, 5] and ps_mod.GetMarketItemPrice(777777) == [-1, -1],
		"privateShop.GetMarketItemPrice returns [gold, cheque] or [-1, -1]")

	# --- World instances (5 rows) ---
	mgr.CreatePrivateShopInstance(6001, 30000, "ShopAlpha", 400.0, 500.0, 0.0)
	_check(ps_mod.GetName(6001) == "ShopAlpha" and ps_mod.GetName(9999) == "",
		"privateShop.GetName returns world shop owner name")

	proj.behind = false
	var pp: Array = ps_mod.GetProjectPosition(6001, 150)
	_check(pp == [410, -480] and ps_mod.GetProjectPosition(9999, 150) == [-100, -100],
		"privateShop.GetProjectPosition projects visible shop and returns [-100, -100] when missing")
	proj.behind = true
	_check(ps_mod.GetProjectPosition(6001, 150) == [-100, -100],
		"privateShop.GetProjectPosition clips shops behind camera")

	plr.SetMainCharacterPosition(Vector3(100.0, 100.0, 0.0))
	_check(is_equal_approx(ps_mod.GetMainCharacterDistance(6001), 500.0)
		and is_equal_approx(ps_mod.GetMainCharacterDistance(9999), -1.0),
		"privateShop.GetMainCharacterDistance computes 2D distance to shop instance")

	ps_mod.CreatePrivateShopSearchPos("ShopAlpha")
	_check(mgr.m_map_selectedPrivateShop.has(6001) and mm.waypoints.has(6001),
		"privateShop.CreatePrivateShopSearchPos selects shop and adds minimap waypoint")
	ps_mod.DeletePrivateShopSearchPos("ShopAlpha")
	_check(not mgr.m_map_selectedPrivateShop.has(6001) and not mm.waypoints.has(6001),
		"privateShop.DeletePrivateShopSearchPos(name) unselects shop and removes waypoint")
	ps_mod.CreatePrivateShopSearchPos("ShopAlpha")
	ps_mod.DeletePrivateShopSearchPos()
	_check(mgr.m_map_selectedPrivateShop.is_empty(),
		"privateShop.DeletePrivateShopSearchPos() clears all selected search shops")

	# --- Decorations (3 rows) ---
	inst.m_vec_appearanceDeco = [
		{"stName": "Default", "dwVnum": 30000},
		{"stName": "Fireworks", "dwVnum": 30002},
	]
	inst.m_vec_titleDeco = [
		{"stName": "Classic", "stPath": "d:/ymir work/ui/shop/classic.tga", "stTextColor": "0xffffffff"},
	]
	_check(ps_mod.GetAppearanceDecoMaxCount() == 2, "privateShop.GetAppearanceDecoMaxCount returns count")
	_check(ps_mod.GetTitleDecoMaxCount() == 1, "privateShop.GetTitleDecoMaxCount returns count")
	_check(ps_mod.GetAppearanceDeco(1) == ["Fireworks", 30002] and ps_mod.GetAppearanceDeco(99) == ["", 0],
		"privateShop.GetAppearanceDeco returns [name, vnum] or fallback")

	# --- Constants (42 constants) ---
	_check(ps_mod.PRIVATE_SHOP_PAGE_MAX_NUM == 2 and ps_mod.PRIVATE_SHOP_WIDTH == 8
		and ps_mod.PRIVATE_SHOP_HEIGHT == 8 and ps_mod.PRIVATE_SHOP_HOST_ITEM_MAX_NUM == 128
		and ps_mod.STATE_CLOSED == 1 and ps_mod.STATE_OPEN == 2 and ps_mod.STATE_MODIFY == 3
		and ps_mod.RESULT_MAX_NUM == 15 and ps_mod.MAX_VIEW_DISTANCE == 10000
		and ps_mod.FILTER_TYPE_ITEM_VNUM == 0 and ps_mod.FILTER_TYPE_MAX_NUM == 20,
		"privateShop.constants match C++ definitions")

	# Cleanup
	inst.m_vec_appearanceDeco.clear()
	inst.m_vec_titleDeco.clear()
	inst.Destroy()
	ps_cls._network_stream_override = null
	psm_cls._graphic_override = null
	psm_cls._minimap_override = null
	psm_cls._text_tail_override = null
	plr.Clear()
	_unregister_test_item_protos(item_mgr, test_vnums)


# ---------------------------------------------------------------------------
# 9. safebox (16 rows)
# ---------------------------------------------------------------------------
func test_safebox_parity() -> void:
	var sb_mod: Variant = _cls("safebox")
	var sb_cls: Variant = _cls("CPythonSafeBox")
	_check(sb_mod != null and sb_cls != null, "safebox & CPythonSafeBox load")
	if sb_mod == null or sb_cls == null:
		return

	var inst: Object = sb_cls.Instance()
	inst.OpenSafeBox(0)
	inst.OpenMall(0)
	inst.SetMoney(0)

	inst.OpenSafeBox(3)
	_check(sb_mod.GetCurrentSafeboxSize() == 15, "safebox.GetCurrentSafeboxSize returns 5 * pages")

	inst.SetItemData(2, {
		"vnum": 149,
		"count": 4,
		"flags": 0x0C,
		"transmutation": 189,
		"dwRefineElement": 502,
		"alSockets": [28430, 28437, 1, 0, 0, 0],
		"aAttr": [{"bType": 72, "sValue": 48}, {"bType": 1, "sValue": 2000}],
	})
	_check(sb_mod.GetItemCount(2) == 4, "safebox.GetItemCount returns safebox slot count")
	_check(sb_mod.GetItemFlags(2) == 0x0C, "safebox.GetItemFlags returns safebox slot flags")
	_check(sb_mod.GetItemMetinSocket(2, 1) == 28437 and sb_mod.GetItemMetinSocket(2, 99) == 0,
		"safebox.GetItemMetinSocket returns socket and bounds-checks")
	_check(sb_mod.GetItemAttribute(2, 0) == [72, 48] and sb_mod.GetItemAttribute(2, 99) == [0, 0],
		"safebox.GetItemAttribute returns [bType, sValue] and bounds-checks")
	_check(sb_mod.GetItemTransmutation(2) == 189, "safebox.GetItemTransmutation returns transmutation vnum")
	_check(sb_mod.GetItemRefineElement(2) == 502, "safebox.GetItemRefineElement returns refine element")

	inst.SetMoney(987654321)
	_check(sb_mod.GetMoney() == 987654321, "safebox.GetMoney returns stored gold")

	inst.OpenMall(2)
	_check(sb_mod.GetMallSize() == 10, "safebox.GetMallSize returns 5 * mall pages")

	inst.SetMallItemData(1, {
		"vnum": 71084,
		"count": 12,
		"transmutation": 279,
		"dwRefineElement": 604,
		"alSockets": [111, 222, 0, 0, 0, 0],
		"aAttr": [{"bType": 17, "sValue": 10}],
	})
	_check(sb_mod.GetMallItemID(1) == 71084, "safebox.GetMallItemID returns mall vnum")
	_check(sb_mod.GetMallItemCount(1) == 12, "safebox.GetMallItemCount returns mall count")
	_check(sb_mod.GetMallItemMetinSocket(1, 1) == 222 and sb_mod.GetMallItemMetinSocket(1, -1) == 0,
		"safebox.GetMallItemMetinSocket returns mall socket and bounds-checks")
	_check(sb_mod.GetMallItemAttribute(1, 0) == [17, 10] and sb_mod.GetMallItemAttribute(1, 99) == [0, 0],
		"safebox.GetMallItemAttribute returns mall [bType, sValue]")
	_check(sb_mod.GetMallItemTransmutation(1) == 279, "safebox.GetMallItemTransmutation returns mall transmutation")
	_check(sb_mod.GetMallItemRefineElement(1) == 604, "safebox.GetMallItemRefineElement returns mall refine element")

	_check(sb_mod.SAFEBOX_SLOT_X_COUNT == 5 and sb_mod.SAFEBOX_SLOT_Y_COUNT == 9 and sb_mod.SAFEBOX_PAGE_SIZE == 45,
		"safebox.constants match C++ definitions")

	inst.OpenSafeBox(0)
	inst.OpenMall(0)
	inst.SetMoney(0)


# ---------------------------------------------------------------------------
# 10. sash (8 rows)
# ---------------------------------------------------------------------------
func test_sash_parity() -> void:
	var s_mod: Variant = _cls("sash")
	var s_cls: Variant = _cls("CPythonSash")
	_check(s_mod != null and s_cls != null, "sash & CPythonSash load")
	if s_mod == null or s_cls == null:
		return

	var inst: Object = s_cls.Instance()
	var rec := _NetRecorder.new()
	s_cls._network_stream_override = rec
	inst.Clear()

	s_mod.SendCloseRequest()
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendSashClosePacket",
		"sash.SendCloseRequest dispatches SendSashClosePacket")

	rec.clear()
	s_mod.Add(1, 7, 0)
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendSashAddPacket"
		and rec.calls[0]["args"] == [{"window_type": 1, "cell": 7}, 0],
		"sash.Add dispatches SendSashAddPacket")

	rec.clear()
	s_mod.Remove(0)
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendSashRemovePacket"
		and rec.calls[0]["args"] == [0],
		"sash.Remove dispatches SendSashRemovePacket")

	_check(s_mod.GetPrice() == 0 and s_mod.GetAttachedItem(0) == [0, 0],
		"sash.GetPrice and GetAttachedItem default to zero")
	inst.AddMaterial(100000, 0, 7)
	_check(s_mod.GetPrice() == 100000, "sash.GetPrice returns refine cost")
	_check(s_mod.GetAttachedItem(0) == [1, 7] and s_mod.GetAttachedItem(9) == [0, 0],
		"sash.GetAttachedItem returns [1, cell] and bounds-checks")

	inst.AddResult(85004, 11, 19)
	_check(s_mod.GetResultItem() == [85004, 11, 19],
		"sash.GetResultItem returns [vnum, minAbs, maxAbs]")

	# SendRefineRequest only sends when slot 1 attached
	rec.clear()
	s_mod.SendRefineRequest()
	_check(rec.calls.is_empty(), "sash.SendRefineRequest skips send when slot 1 empty")
	inst.AddMaterial(0, 1, 8)
	s_mod.SendRefineRequest()
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendSashRefinePacket",
		"sash.SendRefineRequest dispatches SendSashRefinePacket when slot 1 attached")

	_check(s_mod.ABSORPTION_SOCKET == 0 and s_mod.ABSORBED_SOCKET == 1
		and s_mod.CLEAN_ATTR_VALUE0 == 7 and s_mod.WINDOW_MAX_MATERIALS == 2
		and s_mod.CLEAN_ATTR_VALUE_FIELD == 0 and s_mod.LIMIT_RANGE == 1000,
		"sash.constants match C++ definitions")

	inst.Clear()
	s_cls._network_stream_override = null


# ---------------------------------------------------------------------------
# 11. shop (22 rows)
# ---------------------------------------------------------------------------
func test_shop_parity() -> void:
	var sh_mod: Variant = _cls("shop")
	var sh_cls: Variant = _cls("CPythonShop")
	_check(sh_mod != null and sh_cls != null, "shop & CPythonShop load")
	if sh_mod == null or sh_cls == null:
		return

	var inst: Object = sh_cls.Instance()
	var rec := _NetRecorder.new()
	sh_cls._network_stream_override = rec
	inst.Clear()

	_check(sh_mod.IsOpen() == 0 and sh_mod.IsPrivateShop() == 0 and sh_mod.IsMainPlayerPrivateShop() == 0,
		"shop.IsOpen/IsPrivateShop/IsMainPlayerPrivateShop default to 0")
	sh_mod.Open(false, false)
	_check(sh_mod.IsOpen() == 1 and sh_mod.IsPrivateShop() == 0 and sh_mod.IsMainPlayerPrivateShop() == 0,
		"shop.Open(false, false) opens NPC shop")
	sh_mod.Open(true, true)
	_check(sh_mod.IsOpen() == 1 and sh_mod.IsPrivateShop() == 1 and sh_mod.IsMainPlayerPrivateShop() == 1,
		"shop.Open(true, true) opens main player private shop")
	sh_mod.Close()
	_check(sh_mod.IsOpen() == 0 and sh_mod.IsPrivateShop() == 0 and sh_mod.IsMainPlayerPrivateShop() == 0,
		"shop.Close closes shop and clears flags")

	# Tabs
	inst.SetTabCount(3)
	inst.SetTabName(0, "Potions")
	inst.SetTabName(1, "Weapons")
	inst.SetTabCoinType(0, sh_mod.SHOP_COIN_TYPE_GOLD)
	inst.SetTabCoinType(1, sh_mod.SHOP_COIN_TYPE_SECONDARY_COIN)
	_check(sh_mod.GetTabCount() == 3, "shop.GetTabCount returns tab count")
	_check(sh_mod.GetTabName(0) == "Potions" and sh_mod.GetTabName(1) == "Weapons",
		"shop.GetTabName returns tab names")
	_check(sh_mod.GetTabCoinType(0) == sh_mod.SHOP_COIN_TYPE_GOLD
		and sh_mod.GetTabCoinType(1) == sh_mod.SHOP_COIN_TYPE_SECONDARY_COIN,
		"shop.GetTabCoinType returns tab coin types")

	# Item slots (tab 1 slot 2 = flat index 42)
	inst.SetItemData(42, {
		"vnum": 19,
		"count": 20,
		"price": 75000,
		"price_type": sh_mod.SHOPEX_ITEM,
		"price_vnum": 50513,
		"transmutation": 149,
		"dwRefineElement": 304,
		"alSockets": [28430, 1, 0, 0, 0, 0],
		"aAttr": [{"bType": 72, "sValue": 33}],
	})
	_check(sh_mod.GetItemCount(42) == 20, "shop.GetItemCount returns item count across tabs")
	_check(sh_mod.GetItemPrice(42) == 75000, "shop.GetItemPrice returns item price")
	_check(sh_mod.GetItemMetinSocket(42, 0) == 28430 and sh_mod.GetItemMetinSocket(42, 99) == 0,
		"shop.GetItemMetinSocket returns socket and bounds-checks")
	_check(sh_mod.GetItemAttribute(42, 0) == [72, 33] and sh_mod.GetItemAttribute(42, 99) == [0, 0],
		"shop.GetItemAttribute returns [bType, sValue] and bounds-checks")
	_check(sh_mod.GetItemTransmutation(42) == 149, "shop.GetItemTransmutation returns transmutation vnum")
	_check(sh_mod.GetItemPriceType(42) == sh_mod.SHOPEX_ITEM, "shop.GetItemPriceType returns SHOPEX price type")
	_check(sh_mod.GetItemPriceVnum(42) == 50513, "shop.GetItemPriceVnum returns SHOPEX price vnum")
	_check(sh_mod.GetItemRefineElement(42) == 304, "shop.GetItemRefineElement returns refine element")

	# Legacy private shop stock
	sh_mod.AddPrivateShopItemStock(1, 4, 8, 99000)
	sh_mod.AddPrivateShopItemStock(1, 5, 2, 44000)
	_check(sh_mod.GetPrivateShopItemPrice(1, 4) == 99000 and sh_mod.GetPrivateShopItemPrice(1, 99) == 0,
		"shop.AddPrivateShopItemStock & GetPrivateShopItemPrice store and query price")

	rec.clear()
	sh_mod.BuildPrivateShop("LegacyStall")
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendBuildPrivateShopPacketLegacy"
		and String(rec.calls[0]["args"][0]) == "LegacyStall"
		and int(rec.calls[0]["args"][1][0]["display_pos"]) == 2
		and int(rec.calls[0]["args"][1][1]["display_pos"]) == 8,
		"shop.BuildPrivateShop sorts stock by display_pos and sends legacy build packet")

	sh_mod.DelPrivateShopItemStock(1, 4)
	_check(sh_mod.GetPrivateShopItemPrice(1, 4) == 0 and sh_mod.GetPrivateShopItemPrice(1, 5) == 44000,
		"shop.DelPrivateShopItemStock removes single stock entry")
	sh_mod.ClearPrivateShopStock()
	_check(sh_mod.GetPrivateShopItemPrice(1, 5) == 0,
		"shop.ClearPrivateShopStock clears all stock entries")

	_check(sh_mod.SHOP_SLOT_COUNT == 40 and sh_mod.SHOP_COIN_TYPE_GOLD == 0
		and sh_mod.SHOP_COIN_TYPE_SECONDARY_COIN == 1 and sh_mod.SHOPEX_GOLD == 1
		and sh_mod.SHOPEX_SECONDCOIN == 2 and sh_mod.SHOPEX_ITEM == 3
		and sh_mod.SHOPEX_EXP == 4 and sh_mod.SHOPEX_MAX == 5,
		"shop.constants match C++ definitions")

	inst.Clear()
	sh_cls._network_stream_override = null


# ---------------------------------------------------------------------------
# 12. switchbot (8 rows)
# ---------------------------------------------------------------------------
func test_switchbot_parity() -> void:
	var sw_mod: Variant = _cls("switchbot")
	var sw_cls: Variant = _cls("CPythonSwitchbot")
	var plr_cls: Variant = _cls("CPythonPlayer")
	var gt_cls: Variant = _cls("GameType")
	var im_cls: Variant = _cls("CItemManager")
	var id_cls: Variant = _cls("CItemData")
	_check(sw_mod != null and sw_cls != null and plr_cls != null, "switchbot & CPythonSwitchbot load")
	if sw_mod == null or sw_cls == null or plr_cls == null:
		return

	var inst: Object = sw_cls.Instance()
	var plr: Object = plr_cls.Instance()
	var item_mgr: Object = im_cls.Instance()
	var rec := _NetRecorder.new()
	sw_cls._network_stream_override = rec
	inst.Initialize()
	plr.Clear()
	var test_vnums: Array[int] = _register_test_item_protos(item_mgr, id_cls)

	# SetAttribute / GetAttribute
	sw_mod.SetAttribute(0, 0, 2, 72, 45)
	sw_mod.SetAttribute(0, 1, 0, 17, 10)
	_check(sw_mod.GetAttribute(0, 0, 2) == [72, 45] and sw_mod.GetAttribute(0, 1, 0) == [17, 10]
		and sw_mod.GetAttribute(9, 0, 0) == [0, 0],
		"switchbot.SetAttribute & GetAttribute store, retrieve, and bounds-check")

	# GetAttributesForSet / GetAttributeMaxValue via real player switchbot window + CItemManager
	plr.SetItemData(gt_cls.TItemPos(gt_cls.SWITCHBOT, 0), {"vnum": 990001, "count": 1})
	plr.SetItemData(gt_cls.TItemPos(gt_cls.SWITCHBOT, 1), {"vnum": 990002, "count": 1})
	inst.AddAttributeToMap(sw_cls.ATTRIBUTE_SET_WEAPON, 72, 60)
	inst.AddAttributeToMap(sw_cls.ATTRIBUTE_SET_WEAPON, 17, 10)
	inst.AddAttributeToMap(sw_cls.ATTRIBUTE_SET_BODY, 1, 2000)

	var weapon_attrs: Array = sw_mod.GetAttributesForSet(0)
	_check(weapon_attrs == [[17, 10], [72, 60]],
		"switchbot.GetAttributesForSet resolves item attribute set and sorts by bType")
	_check(sw_mod.GetAttributesForSet(1) == [[1, 2000]] and sw_mod.GetAttributesForSet(2).is_empty(),
		"switchbot.GetAttributesForSet returns body set and [] for empty slot")
	_check(sw_mod.GetAttributeMaxValue(0, 72) == 60 and sw_mod.GetAttributeMaxValue(1, 1) == 2000
		and sw_mod.GetAttributeMaxValue(0, 99) == 0 and sw_mod.GetAttributeMaxValue(2, 72) == 0,
		"switchbot.GetAttributeMaxValue returns max value for item's attribute set")

	# Start / Stop (including out-of-bounds guard)
	rec.clear()
	sw_mod.Start(0)
	sw_mod.Start(99)
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendSwitchbotStartPacket"
		and int(rec.calls[0]["args"][0]) == 0
		and int(rec.calls[0]["args"][1][0][2]["bType"]) == 72,
		"switchbot.Start sends alternatives for valid slot and ignores out-of-bounds")

	rec.clear()
	sw_mod.Stop(0)
	sw_mod.Stop(-1)
	_check(rec.calls.size() == 1 and rec.calls[0]["method"] == "SendSwitchbotStopPacket"
		and rec.calls[0]["args"] == [0],
		"switchbot.Stop sends stop packet for valid slot and ignores out-of-bounds")

	# ClearSlot
	sw_mod.ClearSlot(0)
	_check(sw_mod.GetAttribute(0, 0, 2) == [0, 0] and sw_mod.GetAttribute(0, 1, 0) == [0, 0],
		"switchbot.ClearSlot resets slot alternatives")

	_check(sw_mod.SLOT_COUNT == 5 and sw_mod.ALTERNATIVE_COUNT == 2,
		"switchbot.constants match C++ definitions")

	inst.Initialize()
	sw_cls._network_stream_override = null
	plr.Clear()
	_unregister_test_item_protos(item_mgr, test_vnums)
