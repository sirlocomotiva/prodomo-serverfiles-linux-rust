extends SceneTree
## Headless behavioral parity test suite for the 14 World, Actors & Data client modules:
##   background, chat, chr, chrmgr, effect, event, eventMgr, fly, item,
##   messenger, miniMap, nonplayer, quest, skill.
## Covers all 342 rows of wave1_m2_world_actors.md with non-tautological assertions.
## Run: Godot --headless --path godot_client --script res://tests/test_modules_world_actors_data_parity.gd

var _failed: int = 0
var _checks: int = 0


class _EventHandler extends RefCounted:
	var calls: Array = []

	func MakeNextButton(btn_type: int) -> void:
		calls.append(["MakeNextButton", btn_type])

	func DoneEvent() -> void:
		calls.append(["DoneEvent"])

	func MakeQuestion(count: int) -> void:
		calls.append(["MakeQuestion", count])

	func AppendQuestion(text: String, idx: int) -> void:
		calls.append(["AppendQuestion", text, idx])

	func FadeOut(speed: float) -> void:
		calls.append(["FadeOut", speed])

	func CloseSelf() -> void:
		calls.append(["CloseSelf"])


class _EventInterface extends RefCounted:
	var calls: Array = []

	func RecvQuest(idx: int, qname: String) -> void:
		calls.append(["RecvQuest", idx, qname])

	func BINARY_ClearQuest(idx: int) -> void:
		calls.append(["BINARY_ClearQuest", idx])


class _MessengerHandler extends RefCounted:
	var calls: Array = []

	func OnLogin(group: int, key: String) -> void:
		calls.append(["OnLogin", group, key])

	func OnLogout(group: int, key: String) -> void:
		calls.append(["OnLogout", group, key])

	func OnRemoveList(group: int, key: String) -> void:
		calls.append(["OnRemoveList", group, key])

	func OnRemoveAllList(group: int) -> void:
		calls.append(["OnRemoveAllList", group])


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	_checks += 1
	if not cond:
		_failed += 1
		printerr("FAIL: %s" % msg)


func _approx(a: float, b: float, eps: float = 0.01) -> bool:
	return absf(a - b) <= eps


func _mod(path: String) -> Variant:
	return load(path)


func _run() -> void:
	await process_frame

	test_background_parity()
	test_chat_parity()
	test_chr_parity()
	test_chrmgr_parity()
	test_effect_parity()
	test_event_parity()
	test_eventMgr_parity()
	test_fly_parity()
	test_item_parity()
	test_messenger_parity()
	test_miniMap_parity()
	test_nonplayer_parity()
	test_quest_parity()
	test_skill_parity()

	var snd_mgr: Node = root.get_node_or_null("SoundMgr")
	if snd_mgr != null and snd_mgr.has_method("_exit_tree"):
		snd_mgr.call("_exit_tree")

	print("test_modules_world_actors_data_parity: %d checks" % _checks)
	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 and _checks > 0 else 1)


# ---------------------------------------------------------------------------
# 1. background (44 rows)
# ---------------------------------------------------------------------------
func test_background_parity() -> void:
	var bg_mod: Variant = _mod("res://modules/background.gd")
	var bg_cls: Variant = _mod("res://engine/userinterface/c_python_background.gd")
	var sys_cls: Variant = _mod("res://engine/userinterface/c_python_system.gd")
	var bg: Variant = bg_cls.Instance()
	var sys_inst: Variant = sys_cls.Instance()
	var settings: Node = root.get_node_or_null("GameSettings")

	# Save external settings to restore after test
	var orig_snow: bool = bool(settings.get("snow_mode")) if settings != null else false
	var orig_shadow: int = int(settings.get("shadow_level")) if settings != null else 3
	var orig_sw_tiling: bool = bool(bg.IsSoftwareTilingEnable())
	var orig_sys_tiling: bool = bool(sys_inst.IsSoftwareTiling())

	# Constants (25 constants)
	_check(
		bg_mod.PART_TERRAIN == 0
		and bg_mod.PART_OBJECT == 1
		and bg_mod.PART_CLOUD == 2
		and bg_mod.PART_WATER == 3
		and bg_mod.PART_TREE == 4
		and bg_mod.PART_SKY == 5
		and bg_mod.SKY_RENDER_MODE_DEFAULT == 0
		and bg_mod.SKY_RENDER_MODE_MODULATE4X == 5
		and bg_mod.SHADOW_NONE == 0
		and bg_mod.SHADOW_ALL == 3
		and bg_mod.SHADOW_ALL_MAX == 5
		and bg_mod.DISTANCE0 == 0
		and bg_mod.DISTANCE4 == 4
		and bg_mod.DISTANCE_SORT == 0
		and bg_mod.TEXTURE_SORT == 1,
		"background.constants values match Reference client"
	)

	# Initialize & load real atlasinfo.txt from VFS
	bg_mod.Destroy()
	bg_mod.Initialize()
	_check(int(bg.GetMapInfoCount()) >= 5, "background loaded real atlasinfo.txt maps")

	# GlobalPositionToMapInfo & GlobalPositionToLocalPosition (real metin2_map_a1)
	var info_a1: Array = bg_mod.GlobalPositionToMapInfo(409600 + 5000, 896000 + 6000)
	_check(
		info_a1.size() == 3
		and String(info_a1[0]) == "metin2_map_a1"
		and int(info_a1[1]) == 409600
		and int(info_a1[2]) == 896000,
		"background.GlobalPositionToMapInfo resolves metin2_map_a1"
	)
	var info_bad: Array = bg_mod.GlobalPositionToMapInfo(99999999, 99999999)
	_check(
		String(info_bad[0]) == "" and int(info_bad[1]) == 0 and int(info_bad[2]) == 0,
		"background.GlobalPositionToMapInfo out-of-bounds returns empty"
	)
	var local_a1: Array = bg_mod.GlobalPositionToLocalPosition(409600 + 5000, 896000 + 6000)
	_check(
		local_a1.size() == 2 and int(local_a1[0]) == 5000 and int(local_a1[1]) == 6000,
		"background.GlobalPositionToLocalPosition returns exact offset"
	)

	# Software tiling
	bg_mod.EnableSoftwareTiling(1)
	_check(bg_mod.IsSoftwareTiling() == 1 and bool(sys_inst.IsSoftwareTiling()), "background.EnableSoftwareTiling(1)")
	bg_mod.EnableSoftwareTiling(0)
	_check(bg_mod.IsSoftwareTiling() == 0 and not bool(sys_inst.IsSoftwareTiling()), "background.EnableSoftwareTiling(0)")

	# Snow
	bg_mod.EnableSnow(1)
	_check(bool(bg.IsSnowEnabled()), "background.EnableSnow(1) enables snow")
	bg_mod.EnableSnow(0)
	_check(not bool(bg.IsSnowEnabled()), "background.EnableSnow(0) disables snow")

	# LoadMap
	bg_mod.LoadMap("metin2_map_a1", 1200.0, 2400.0, 50.0)
	_check(
		bg_mod.GetCurrentMapName() == "metin2_map_a1"
		and bool(bg.IsMapReady())
		and bg._camera_pos.is_equal_approx(Vector3(1200.0, 2400.0, 50.0)),
		"background.LoadMap sets map name, ready state, and camera position"
	)

	# Environment registration, selection, lighting brackets
	bg_mod.RegisterEnvironmentData(1, "d:/ymir work/environment/moonlight04.msenv")
	_check(bool(bg.HasEnvironmentData(1)), "background.RegisterEnvironmentData stores env index 1")
	bg_mod.SetEnvironmentData(1)
	_check(int(bg._current_env_index) == 1, "background.SetEnvironmentData selects env index 1")

	bg_mod.BeginEnvironment()
	bg_mod.SetCharacterDirLight()
	bg_mod.SetBackgroundDirLight()
	bg_mod.EndEnvironment()
	_check(int(bg._current_env_index) == 1 and bool(bg.IsMapReady()),
		"background.BeginEnvironment/SetCharacterDirLight/SetBackgroundDirLight/EndEnvironment preserve env state")

	# Update & render passes
	bg_mod.Update(3300.0, 4400.0, 120.0)
	_check(bg._camera_pos.is_equal_approx(Vector3(3300.0, 4400.0, 120.0)), "background.Update records camera position")

	bg_mod.SetShadowLevel(bg_mod.SHADOW_ALL_HIGH)
	_check(int(bg.GetShadowLevel()) == bg_mod.SHADOW_ALL_HIGH, "background.SetShadowLevel sets SHADOW_ALL_HIGH")
	bg_mod.Render()
	bg_mod.RenderPCBlocker()
	bg_mod.RenderCollision()
	bg_mod.RenderSky()
	bg_mod.RenderCloud()
	bg_mod.RenderWater()
	bg_mod.RenderEffect()
	bg_mod.RenderBeforeLensFlare()
	bg_mod.RenderAfterLensFlare()
	bg_mod.RenderCharacterShadowToTexture()
	_check(
		bool(bg.IsMapReady())
		and int(bg.GetShadowLevel()) == bg_mod.SHADOW_ALL_HIGH
		and bg_mod.GetRenderShadowTime() == int(bg.GetRenderShadowTime()),
		"background.Render* pipeline & GetRenderShadowTime match CPythonBackground state"
	)

	# Shadow map color
	_check(bg_mod.GetShadowMapColor(1200.0, 2400.0) == 0xFFFFFFFF, "background.GetShadowMapColor returns default color")

	# Visible parts
	bg_mod.SetVisiblePart(bg_mod.PART_TERRAIN, 0)
	_check(not bool(bg.IsVisiblePart(bg_mod.PART_TERRAIN)), "background.SetVisiblePart(PART_TERRAIN, 0)")
	bg_mod.SetVisiblePart(bg_mod.PART_TERRAIN, 1)
	_check(bool(bg.IsVisiblePart(bg_mod.PART_TERRAIN)), "background.SetVisiblePart(PART_TERRAIN, 1)")
	bg_mod.SetVisiblePart(bg_mod.PART_SKY, 0)
	_check(not bool(bg.IsVisiblePart(bg_mod.PART_SKY)), "background.SetVisiblePart(PART_SKY, 0)")
	bg_mod.SetVisiblePart(bg_mod.PART_SKY, 1)

	# Splat & GTI counters
	bg_mod.SetSplatLimit(32000)
	_check(int(bg.GetSplatLimit()) == 32000, "background.SetSplatLimit updates splat limit")
	var splat_info: Array = bg_mod.GetRenderedSplatNum()
	_check(splat_info.size() == 4 and int(splat_info[0]) == int(bg.GetRenderedSplatNum()[0]), "background.GetRenderedSplatNum returns 4-tuple matching engine")
	var gti_info: Array = bg_mod.GetRenderedGraphicThingInstanceNum()
	_check(gti_info.size() == 2 and int(gti_info[0]) == int(bg.GetRenderedGraphicThingInstanceNum()[0]), "background.GetRenderedGraphicThingInstanceNum returns 2-tuple matching engine")

	# View distance sets
	bg_mod.SetViewDistanceSet(bg_mod.DISTANCE2, 34500.0)
	bg_mod.SelectViewDistanceNum(bg_mod.DISTANCE2)
	_check(_approx(bg_mod.GetFarClip(), 34500.0), "background.SetViewDistanceSet/SelectViewDistanceNum/GetFarClip")
	var dist_info: Array = bg_mod.GetDistanceSetInfo()
	_check(
		dist_info.size() == 4
		and int(dist_info[0]) == bg_mod.DISTANCE2
		and float(dist_info[1]) < float(dist_info[2])
		and _approx(float(dist_info[3]), 34500.0),
		"background.GetDistanceSetInfo returns [num, start, end, far_clip]"
	)

	# BGLoading, RenderSort, TransparentTree, XMasTree, DungeonMap, GuildArea
	bg_mod.SetBGLoading(true)
	_check(bool(bg._bg_loading), "background.SetBGLoading(true)")
	bg_mod.SetBGLoading(false)
	_check(not bool(bg._bg_loading), "background.SetBGLoading(false)")

	bg_mod.SetRenderSort(bg_mod.TEXTURE_SORT)
	_check(int(bg._render_sort) == bg_mod.TEXTURE_SORT, "background.SetRenderSort(TEXTURE_SORT)")
	bg_mod.SetRenderSort(bg_mod.DISTANCE_SORT)
	_check(int(bg._render_sort) == bg_mod.DISTANCE_SORT, "background.SetRenderSort(DISTANCE_SORT)")

	bg_mod.SetTransparentTree(0)
	_check(not bool(bg._transparent_tree), "background.SetTransparentTree(0)")
	bg_mod.SetTransparentTree(1)
	_check(bool(bg._transparent_tree), "background.SetTransparentTree(1)")

	bg_mod.SetXMasTree(3)
	_check(int(bg._xmas_tree_grade) == 3, "background.SetXMasTree(3)")
	bg_mod.SetXMasTree(0)

	bg_mod.RegisterDungeonMapName("metin2_map_deviltower1")
	_check(
		bool(bg.IsDungeonMap("metin2_map_deviltower1")) and not bool(bg.IsDungeonMap("metin2_map_a1")),
		"background.RegisterDungeonMapName registers dungeon map name"
	)

	bg_mod.VisibleGuildArea()
	_check(bool(bg.IsGuildAreaVisible()), "background.VisibleGuildArea enables guild area")
	bg_mod.DisableGuildArea()
	_check(not bool(bg.IsGuildAreaVisible()), "background.DisableGuildArea disables guild area")

	# WarpTest (4100 * 100 = 410000, 9000 * 100 = 900000 -> inside metin2_map_a1)
	bg_mod.WarpTest(4100, 9000)
	_check(
		bg_mod.GetCurrentMapName() == "metin2_map_a1"
		and _approx(bg._camera_pos.x, 400.0)
		and _approx(bg._camera_pos.y, 4000.0),
		"background.WarpTest resolves map and local position"
	)

	# Destroy & restore settings
	bg_mod.Destroy()
	_check(
		bg_mod.GetCurrentMapName() == ""
		and not bool(bg.IsMapReady())
		and int(bg.GetShadowLevel()) == bg_mod.SHADOW_NONE,
		"background.Destroy clears map and resets shadow level"
	)

	bg.ReserveSoftwareTilingEnable(orig_sw_tiling)
	sys_inst.SetSoftwareTiling(orig_sys_tiling)
	if settings != null:
		settings.set("snow_mode", orig_snow)
		settings.set("shadow_level", orig_shadow)
	bg.SetShadowLevel(orig_shadow)


# ---------------------------------------------------------------------------
# 2. chat (19 rows)
# ---------------------------------------------------------------------------
func test_chat_parity() -> void:
	var chat_mod: Variant = _mod("res://modules/chat.gd")
	var chat_cls: Variant = _mod("res://engine/userinterface/c_python_chat.gd")
	var item_mod: Variant = _mod("res://modules/item.gd")
	var item_mgr_cls: Variant = _mod("res://engine/gamelib/c_item_manager.gd")
	var cchat: Variant = chat_cls.Instance()

	# Constants (18 constants)
	_check(
		chat_mod.CHAT_TYPE_TALKING == 0
		and chat_mod.CHAT_TYPE_INFO == 1
		and chat_mod.CHAT_TYPE_NOTICE == 2
		and chat_mod.CHAT_TYPE_PARTY == 3
		and chat_mod.CHAT_TYPE_GUILD == 4
		and chat_mod.CHAT_TYPE_COMMAND == 5
		and chat_mod.CHAT_TYPE_SHOUT == 6
		and chat_mod.CHAT_TYPE_WHISPER == 7
		and chat_mod.CHAT_TYPE_BIG_NOTICE == 8
		and chat_mod.CHAT_TYPE_MONARCH_NOTICE == 9
		and chat_mod.WHISPER_TYPE_CHAT == 0
		and chat_mod.WHISPER_TYPE_GM == 5
		and chat_mod.WHISPER_TYPE_SYSTEM == 255
		and chat_mod.BOARD_STATE_VIEW == 0
		and chat_mod.BOARD_STATE_EDIT == 1
		and chat_mod.BOARD_STATE_LOG == 2
		and chat_mod.CHAT_SET_CHAT_WINDOW == 0
		and chat_mod.CHAT_SET_LOG_WINDOW == 1,
		"chat.constants match Reference client"
	)

	# Clear & SetChatColor
	chat_mod.Clear()
	_check(cchat.m_ChatSetMap.is_empty() and cchat.m_ChatLineDeque.is_empty(), "chat.Clear resets state")

	chat_mod.SetChatColor(chat_mod.CHAT_TYPE_TALKING, 200, 100, 50)
	var clr: Color = cchat.GetChatColor(chat_mod.CHAT_TYPE_TALKING)
	_check(
		_approx(clr.r, 200.0 / 255.0) and _approx(clr.g, 100.0 / 255.0) and _approx(clr.b, 50.0 / 255.0),
		"chat.SetChatColor updates channel color"
	)

	# Chat set, AppendChatWithDelay, filtering modes, GetChatMode
	var sid: int = chat_mod.CreateChatSet(chat_mod.CHAT_SET_CHAT_WINDOW)
	chat_mod.SetPosition(sid, 10, 400)
	chat_mod.SetHeight(sid, 45)
	chat_mod.SetStep(sid, 15)
	chat_mod.SetBoardState(sid, chat_mod.BOARD_STATE_EDIT)

	chat_mod.AppendChat(chat_mod.CHAT_TYPE_TALKING, "Line 1 talk")
	chat_mod.AppendChat(chat_mod.CHAT_TYPE_INFO, "Line 2 info")
	chat_mod.AppendChatWithDelay(chat_mod.CHAT_TYPE_NOTICE, "Line 3 immediate", 0)
	chat_mod.AppendChatWithDelay(chat_mod.CHAT_TYPE_NOTICE, "Line 4 future", 60000)
	_check(cchat.m_WaitChatList.size() == 2, "chat.AppendChatWithDelay queues delayed entries")
	chat_mod.Update(sid)
	_check(
		chat_mod.GetLineCount(sid) == 3 and cchat.m_WaitChatList.size() == 1,
		"chat.AppendChatWithDelay flushes due lines on Update and keeps future ones"
	)

	# DisableChatMode / EnableChatMode / ToggleChatMode / GetChatMode
	var mode_all: Array = chat_mod.GetChatMode(sid)
	_check(
		mode_all.size() == 2
		and int(mode_all[0]) == 1
		and (int(mode_all[1]) & (1 << chat_mod.CHAT_TYPE_INFO)) != 0,
		"chat.GetChatMode reports active bitmask"
	)
	chat_mod.DisableChatMode(sid, chat_mod.CHAT_TYPE_INFO)
	var mode_no_info: Array = chat_mod.GetChatMode(sid)
	_check(
		chat_mod.GetLineCount(sid) == 2 and (int(mode_no_info[1]) & (1 << chat_mod.CHAT_TYPE_INFO)) == 0,
		"chat.DisableChatMode filters CHAT_TYPE_INFO"
	)
	chat_mod.EnableChatMode(sid, chat_mod.CHAT_TYPE_INFO)
	var mode_re_info: Array = chat_mod.GetChatMode(sid)
	_check(
		chat_mod.GetLineCount(sid) == 3 and (int(mode_re_info[1]) & (1 << chat_mod.CHAT_TYPE_INFO)) != 0,
		"chat.EnableChatMode restores CHAT_TYPE_INFO"
	)
	chat_mod.ToggleChatMode(sid, chat_mod.CHAT_TYPE_NOTICE)
	_check(chat_mod.GetLineCount(sid) == 2, "chat.ToggleChatMode disables CHAT_TYPE_NOTICE")
	chat_mod.ToggleChatMode(sid, chat_mod.CHAT_TYPE_NOTICE)
	_check(chat_mod.GetLineCount(sid) == 3, "chat.ToggleChatMode re-enables CHAT_TYPE_NOTICE")

	# SetEndPos & ArrangeShowingChat scrolling
	for i in range(8):
		chat_mod.AppendChat(chat_mod.CHAT_TYPE_TALKING, "Scroll line %d" % i)
	chat_mod.SetEndPos(sid, 0.0)
	chat_mod.ArrangeShowingChat(sid)
	var cset: Variant = cchat.GetChatSetPtr(sid)
	var top_first: String = String(cset.m_ShowingChatLineList[0].text) if not cset.m_ShowingChatLineList.is_empty() else ""
	_check(_approx(cset.m_fEndPos, 0.0) and not top_first.is_empty(), "chat.SetEndPos(0.0) scrolls to top")
	chat_mod.SetEndPos(sid, 1.0)
	chat_mod.ArrangeShowingChat(sid)
	var bot_first: String = String(cset.m_ShowingChatLineList[0].text) if not cset.m_ShowingChatLineList.is_empty() else ""
	_check(
		_approx(cset.m_fEndPos, 1.0) and bot_first != top_first,
		"chat.SetEndPos(1.0) & ArrangeShowingChat shift visible window"
	)

	# IgnoreCharacter / IsIgnoreCharacter
	_check(chat_mod.IsIgnoreCharacter("SpamBot") == 0, "chat.IsIgnoreCharacter initially 0")
	chat_mod.IgnoreCharacter("SpamBot")
	_check(chat_mod.IsIgnoreCharacter("SpamBot") == 1, "chat.IgnoreCharacter toggles ON")
	chat_mod.IgnoreCharacter("SpamBot")
	_check(chat_mod.IsIgnoreCharacter("SpamBot") == 0, "chat.IgnoreCharacter toggles OFF")

	# Whispers: CreateWhisper, SetWhisperBoxSize, SetWhisperPosition, AppendWhisper, RenderWhisper, ClearWhisper
	chat_mod.CreateWhisper("Alice")
	var w: Variant = cchat.GetWhisper("Alice")
	_check(w != null, "chat.CreateWhisper creates whisper instance")
	chat_mod.SetWhisperBoxSize("Alice", 240.0, 120.0)
	_check(_approx(w.m_fWidth, 240.0) and _approx(w.m_fHeight, 120.0), "chat.SetWhisperBoxSize updates dimensions")
	chat_mod.SetWhisperPosition("Alice", 0.5)
	_check(_approx(w.m_fcurPosition, 0.5), "chat.SetWhisperPosition updates scroll position")
	chat_mod.AppendWhisper(chat_mod.WHISPER_TYPE_CHAT, "Alice", "Hello Alice")
	chat_mod.AppendWhisper(chat_mod.WHISPER_TYPE_GM, "Alice", "GM notice")
	chat_mod.AppendWhisper(chat_mod.WHISPER_TYPE_SYSTEM, "Alice", "System msg")
	_check(int(w.GetLineCount()) == 3, "chat.AppendWhisper appends 3 whisper lines")
	chat_mod.RenderWhisper("Alice", 25.0, 40.0)
	_check(
		w._last_render_pos.is_equal_approx(Vector2(25.0, 40.0)) and w.m_ShowingChatLineList.size() == 3,
		"chat.RenderWhisper positions and populates showing lines"
	)
	chat_mod.ClearWhisper("Alice")
	_check(cchat.GetWhisper("Alice") == null, "chat.ClearWhisper removes whisper instance")

	# GetLinkFromHyperlink (both link: and real item: vnum 19 = 0x13)
	if item_mgr_cls.Instance().m_ItemMap.is_empty():
		item_mod.LoadItemTable("locale/item_proto/en")
	var expected_name19: String = String(item_mod.GetItemNameByVnum(19))
	var url_link: String = chat_mod.GetLinkFromHyperlink("link:example.com")
	_check(url_link == "|cffc9c0f1|H|hexample.com|h|r", "chat.GetLinkFromHyperlink formats web link")
	var item_link_plain: String = chat_mod.GetLinkFromHyperlink("item:13:0:0:0:0:0:0:0:0")
	_check(
		item_link_plain.begins_with("|cfff1e6c0|Hitem:13:") and item_link_plain.contains("[%s]" % expected_name19),
		"chat.GetLinkFromHyperlink formats plain item link from real proto"
	)
	var item_link_attr: String = chat_mod.GetLinkFromHyperlink("item:13:0:0:0:0:0:0:0:0:0:1:2000")
	_check(
		item_link_attr.begins_with("|cffffc700|Hitem:13:") and item_link_attr.ends_with(":1:2000|h[%s]|h|r" % expected_name19),
		"chat.GetLinkFromHyperlink formats bonus item link in gold"
	)

	chat_mod.Clear()


# ---------------------------------------------------------------------------
# 3. chr (68 rows)
# ---------------------------------------------------------------------------
func test_chr_parity() -> void:
	var chr_mod: Variant = _mod("res://modules/chr.gd")
	var ib_cls: Variant = _mod("res://engine/userinterface/c_instance_base.gd")
	var cm_cls: Variant = _mod("res://engine/userinterface/c_python_character_manager.gd")
	var mgr: Variant = cm_cls.Instance()
	mgr.SetSceneRoot(null)
	chr_mod.Destroy()

	# Constants (194 constants)
	_check(
		chr_mod.PLAYER_NAME_MAX_LEN == 12
		and chr_mod.MOTION_WAIT == 1
		and chr_mod.MOTION_WALK == 2
		and chr_mod.MOTION_RUN == 3
		and chr_mod.MOTION_DEAD == 11
		and chr_mod.MOTION_MODE_GENERAL == 1
		and chr_mod.INSTANCE_TYPE_ENEMY == 0
		and chr_mod.INSTANCE_TYPE_NPC == 1
		and chr_mod.INSTANCE_TYPE_PLAYER == 6
		and chr_mod.DIR_NORTH == 0
		and chr_mod.DIR_EAST == 2
		and chr_mod.AFFECT_POISON == 3
		and chr_mod.AFFECT_STUN == 5
		and chr_mod.NEW_AFFECT_WORLD_BOSS_DAILY_REWARD == 610,
		"chr.constants match Reference client"
	)

	# RaceToJob & RaceToSex across all 8 player races
	_check(
		chr_mod.RaceToJob(0) == 0 and chr_mod.RaceToJob(1) == 1
		and chr_mod.RaceToJob(2) == 2 and chr_mod.RaceToJob(3) == 3
		and chr_mod.RaceToJob(4) == 0 and chr_mod.RaceToJob(7) == 3,
		"chr.RaceToJob maps all races to jobs"
	)
	_check(
		chr_mod.RaceToSex(0) == 1 and chr_mod.RaceToSex(1) == 0
		and chr_mod.RaceToSex(2) == 1 and chr_mod.RaceToSex(3) == 0
		and chr_mod.RaceToSex(4) == 0 and chr_mod.RaceToSex(5) == 1
		and chr_mod.RaceToSex(6) == 0 and chr_mod.RaceToSex(7) == 1,
		"chr.RaceToSex maps all races to sexes"
	)

	# No-selection behavior
	_check(chr_mod.GetName() == 0 and chr_mod.GetNameByVID(99999) == "None", "chr.GetName/GetNameByVID when missing")

	# Create PC instance (VID 1001)
	chr_mod.CreateInstance(1001)
	chr_mod.SelectInstance(1001)
	chr_mod.SetVirtualID(1001)
	chr_mod.SetNameString("Arthas")
	chr_mod.SetInstanceType(chr_mod.INSTANCE_TYPE_PLAYER)
	chr_mod.SetRace(0)
	var inst: Variant = mgr.GetInstancePtr(1001)
	mgr.SetMainInstance(1001)

	_check(
		String(chr_mod.GetName()) == "Arthas"
		and chr_mod.GetNameByVID(1001) == "Arthas"
		and chr_mod.GetRace() == 0
		and chr_mod.GetVirtualNumber(1001) == 0
		and chr_mod.GetInstanceType(1001) == chr_mod.INSTANCE_TYPE_PLAYER
		and chr_mod.GetGuildID(1001) == 0,
		"chr.SetVirtualID/SetNameString/SetInstanceType/GetName/GetNameByVID/GetRace/GetVirtualNumber/GetInstanceType/GetGuildID"
	)

	inst.ChangeGuild(55, 1)
	_check(chr_mod.GetGuildID(1001) == 55, "chr.GetGuildID reflects guild membership")

	# IsGameMaster, IsPartyMember, IsEnemy, IsNPC, IsStone
	_check(
		chr_mod.IsGameMaster(1001) == 0
		and chr_mod.IsPartyMember(1001) == 0
		and chr_mod.IsEnemy(1001) == 0
		and chr_mod.IsNPC(1001) == 0
		and chr_mod.IsStone(1001) == 0,
		"chr.IsGameMaster/IsPartyMember/IsEnemy/IsNPC/IsStone negative on plain PC"
	)
	inst.SCRIPT_SetAffect(ib_cls.AFFECT_YMIR, true)
	inst.SetPartyMemberFlag(true)
	_check(chr_mod.IsGameMaster(1001) == 1 and chr_mod.IsPartyMember(1001) == 1,
		"chr.IsGameMaster & IsPartyMember positive after flags")

	# Enemy (1002), NPC (1003), Stone (1004)
	chr_mod.CreateInstance(1002)
	chr_mod.SelectInstance(1002)
	chr_mod.SetInstanceType(chr_mod.INSTANCE_TYPE_ENEMY)
	chr_mod.SetRace(101)
	_check(chr_mod.IsEnemy(1002) == 1 and chr_mod.GetVirtualNumber(1002) == 101, "chr.IsEnemy & GetVirtualNumber for mob")

	chr_mod.CreateInstance(1003)
	chr_mod.SelectInstance(1003)
	chr_mod.SetInstanceType(chr_mod.INSTANCE_TYPE_NPC)
	chr_mod.SetRace(20001)
	_check(chr_mod.IsNPC(1003) == 1, "chr.IsNPC positive for NPC")

	chr_mod.CreateInstance(1004)
	var inst_stone: Variant = mgr.GetInstancePtr(1004)
	inst_stone.SetInstanceType(ib_cls.TYPE_STONE)
	_check(chr_mod.IsStone(1004) == 1, "chr.IsStone positive for TYPE_STONE")

	# Re-select PC 1001 for appearance, equipment, mount, life, effects, motion, transforms
	chr_mod.SelectInstance(1001)
	chr_mod.Hide()
	_check(not bool(inst.m_isShow), "chr.Hide sets m_isShow=false")
	chr_mod.Show()
	_check(bool(inst.m_isShow), "chr.Show sets m_isShow=true")

	chr_mod.SetWeapon(19)
	chr_mod.ChangeShape(11219)
	chr_mod.ChangeHair(1002)
	chr_mod.SetSash(85001)
	chr_mod.SetAura(49001)
	_check(
		int(inst.GetPartData(ib_cls.PART_WEAPON)) == 19
		and int(inst.m_dwArmor) == 11219
		and int(inst.m_dwHair) == 1002
		and int(inst.GetPartData(ib_cls.PART_SASH)) == 85001
		and int(inst.GetPartData(ib_cls.PART_AURA)) == 49001,
		"chr.SetWeapon/ChangeShape/ChangeHair/SetSash/SetAura update character parts"
	)

	# MountHorse / DismountHorse
	chr_mod.MountHorse()
	_check(bool(inst.IsMountingHorse()), "chr.MountHorse mounts horse")
	chr_mod.DismountHorse()
	_check(not bool(inst.IsMountingHorse()), "chr.DismountHorse dismounts horse")

	# Die / Revive
	chr_mod.Die()
	_check(bool(inst.IsDead()), "chr.Die marks character dead")
	chr_mod.Revive()
	_check(not bool(inst.IsDead()), "chr.Revive revives character")

	# AttachEffectByName & AttachEffectByID
	var eft_before: int = inst.m_kAttachedEffects.size()
	chr_mod.AttachEffectByName(0, "Bip01", "d:/ymir work/effect/test_name.mse", -1)
	chr_mod.AttachEffectByID(0, "Bip01", 7, 1000)
	_check(inst.m_kAttachedEffects.size() == eft_before + 2,
		"chr.AttachEffectByName & AttachEffectByID record attached effects")

	# Motions
	chr_mod.SetMotionMode(chr_mod.MOTION_MODE_GENERAL)
	chr_mod.SetLoopMotion(chr_mod.MOTION_INTRO_WAIT)
	_check(
		int(inst.m_iMotionMode) == chr_mod.MOTION_MODE_GENERAL
		and int(inst.m_wLoopMotion) == chr_mod.MOTION_INTRO_WAIT,
		"chr.SetMotionMode & SetLoopMotion"
	)
	chr_mod.BlendLoopMotion(chr_mod.MOTION_WAIT, 0.25)
	_check(int(inst.m_wLoopMotion) == chr_mod.MOTION_WAIT, "chr.BlendLoopMotion updates loop motion")
	chr_mod.PushOnceMotion(chr_mod.MOTION_CLAP, 0.15)
	_check(
		inst.m_kOnceMotions.size() >= 1 and int(inst.m_kOnceMotions[-1][0]) == chr_mod.MOTION_CLAP,
		"chr.PushOnceMotion queues once motion"
	)
	chr_mod.PushLoopMotion(chr_mod.MOTION_RUN, 0.2)
	_check(int(inst.m_wLoopMotion) == chr_mod.MOTION_RUN, "chr.PushLoopMotion updates loop motion")

	# Position & Rotation & Direction
	chr_mod.SetPixelPosition(400, 600)
	var pos2: Array = chr_mod.GetPixelPosition(1001)
	_check(_approx(float(pos2[0]), 400.0) and _approx(float(pos2[1]), 600.0), "chr.SetPixelPosition(x,y) & GetPixelPosition")
	chr_mod.SetPixelPosition(450, 650, 75)
	var pos3: Array = chr_mod.GetPixelPosition(1001)
	_check(
		_approx(float(pos3[0]), 450.0) and _approx(float(pos3[1]), 650.0) and _approx(float(pos3[2]), 75.0),
		"chr.SetPixelPosition(x,y,z) updates all 3 coordinates"
	)

	chr_mod.SetDirection(chr_mod.DIR_EAST)
	_check(_approx(float(inst.GetAdvancingRotation()), 90.0), "chr.SetDirection(DIR_EAST) sets advancing rotation")
	chr_mod.SetRotation(30.0)
	_check(_approx(float(inst.GetRotation()), 210.0) and _approx(chr_mod.GetRotation(), 150.0),
		"chr.SetRotation & GetRotation follow Reference angle convention")
	chr_mod.SetRotationAll(10.0, 20.0, 90.0)
	_check(
		_approx(float(inst.m_fRotX), 10.0)
		and _approx(float(inst.m_fRotY), 20.0)
		and _approx(float(inst.GetRotation()), 90.0),
		"chr.SetRotationAll sets X, Y, Z rotations"
	)
	chr_mod.BlendRotation(45.0, 0.2)
	_check(_approx(float(inst.m_fTargetRotation), 315.0), "chr.BlendRotation sets target rotation")

	# BoundBox & ProjectPosition
	var bb: Array = chr_mod.GetBoundBoxOnlyXY()
	_check(bb.size() == 4 and float(bb[2]) > float(bb[0]) and float(bb[3]) > float(bb[1]),
		"chr.GetBoundBoxOnlyXY returns valid [sx, sy, ex, ey]")
	var proj_ok: Array = chr_mod.GetProjectPosition(1001, 180)
	var proj_miss: Array = chr_mod.GetProjectPosition(99999, 100)
	_check(proj_ok.size() == 2 and proj_miss == [-100, -100], "chr.GetProjectPosition live & missing")

	# PK data & ComboType
	inst.SetAlignment(12000)
	var pk_data: Array = chr_mod.testGetPKData()
	_check(pk_data.size() == 2 and int(pk_data[0]) == 12000 and int(pk_data[1]) == 0,
		"chr.testGetPKData returns [alignment, grade]")
	chr_mod.testSetComboType(2)
	_check(int(inst.m_uComboType) == 2, "chr.testSetComboType sets combo type")

	# MoveSpeed / AttackSpeed (release-build no-ops preserve instance state)
	var spd_before: float = float(inst.m_fMoveSpeed)
	chr_mod.SetMoveSpeed(130)
	chr_mod.SetAttackSpeed(120)
	_check(_approx(float(inst.m_fMoveSpeed), spd_before) and int(inst.GetVirtualID()) == 1001,
		"chr.SetMoveSpeed & SetAttackSpeed execute cleanly as release no-ops")

	# Weapon trace (operates on main instance 1001)
	chr_mod.WeaponTraceSetTexture("d:/ymir work/pc/weapon_trace.dds")
	chr_mod.WeaponTraceUseTexture()
	_check(
		bool(inst.m_bWeaponTraceUseTexture) and String(inst.m_strWeaponTraceTexture).ends_with("weapon_trace.dds"),
		"chr.WeaponTraceSetTexture & WeaponTraceUseTexture"
	)
	chr_mod.WeaponTraceUseAlpha()
	_check(
		bool(inst.m_bWeaponTraceUseAlpha) and not bool(inst.m_bWeaponTraceUseTexture),
		"chr.WeaponTraceUseAlpha switches to alpha trace"
	)

	# Render modes on NPC 1003
	var npc_inst: Variant = mgr.GetInstancePtr(1003)
	chr_mod.Select(1003)
	_check(int(npc_inst.m_iRenderMode) == ib_cls.RENDER_MODE_ADD, "chr.Select highlights NPC in ADD mode")
	chr_mod.Unselect(1003)
	_check(int(npc_inst.m_iRenderMode) == ib_cls.RENDER_MODE_NORMAL, "chr.Unselect restores NORMAL mode")
	chr_mod.SetAddRenderMode(1003, 0.2, 0.4, 0.6)
	_check(int(npc_inst.m_iRenderMode) == ib_cls.RENDER_MODE_ADD, "chr.SetAddRenderMode sets ADD mode")
	chr_mod.SetBlendRenderMode(1003, 0.45)
	_check(_approx(float(npc_inst.m_fAlpha), 0.45), "chr.SetBlendRenderMode sets alpha")
	chr_mod.testSetAddRenderMode(1003, 0xFF0000)
	_check(int(npc_inst.m_iRenderMode) == ib_cls.RENDER_MODE_ADD, "chr.testSetAddRenderMode sets ADD mode")
	chr_mod.testSetModulateRenderMode(1003, 0x00FF00)
	_check(int(npc_inst.m_iRenderMode) == ib_cls.RENDER_MODE_MODULATE, "chr.testSetModulateRenderMode sets MODULATE mode")
	chr_mod.testSetAddRenderModeRGB(1003, 0.9, 0.1, 0.2)
	_check(int(npc_inst.m_iRenderMode) == ib_cls.RENDER_MODE_ADD, "chr.testSetAddRenderModeRGB sets ADD mode RGB")
	chr_mod.testSetModulateRenderModeRGB(1003, 0.1, 0.8, 0.3)
	_check(int(npc_inst.m_iRenderMode) == ib_cls.RENDER_MODE_MODULATE, "chr.testSetModulateRenderModeRGB sets MODULATE mode RGB")
	chr_mod.testSetSpecularRenderMode(1003, 0, 0.75)
	_check(npc_inst.m_kSpecularInfo.has(0), "chr.testSetSpecularRenderMode sets specular info")
	chr_mod.testRestoreRenderMode(1003)
	_check(int(npc_inst.m_iRenderMode) == ib_cls.RENDER_MODE_NORMAL, "chr.testRestoreRenderMode restores NORMAL mode")

	# PickAll, Deform, Render, RenderCollision
	inst.m_bPickHitTest = true
	_check(chr_mod.PickAll() == 1001, "chr.PickAll returns pickable instance VID")
	var deform_before: int = int(ib_cls.ms_dwDeformCounter)
	chr_mod.Deform()
	_check(int(ib_cls.ms_dwDeformCounter) > deform_before, "chr.Deform increments CInstanceBase deform counter")
	var render_before: int = int(ib_cls.ms_dwRenderCounter)
	chr_mod.Render()
	_check(int(ib_cls.ms_dwRenderCounter) > render_before, "chr.Render increments CInstanceBase render counter")
	chr_mod.RenderCollision()
	_check(chr_mod.HasInstance(1001) == 1, "chr.RenderCollision preserves alive instances")

	# DeleteInstanceByFade, DeleteInstance, Destroy
	chr_mod.DeleteInstanceByFade(1002)
	_check(chr_mod.HasInstance(1002) == 0 and bool(mgr.IsDeadVID(1002)),
		"chr.DeleteInstanceByFade moves VID to dead fade list")
	chr_mod.DeleteInstance(1003)
	_check(chr_mod.HasInstance(1003) == 0 and not bool(mgr.IsDeadVID(1003)),
		"chr.DeleteInstance removes VID immediately")
	chr_mod.Destroy()
	_check(mgr.m_kAliveInstMap.is_empty() and mgr.m_kDeadInstList.is_empty(),
		"chr.Destroy clears all alive and dead instances")


# ---------------------------------------------------------------------------
# 4. chrmgr (30 rows)
# ---------------------------------------------------------------------------
func test_chrmgr_parity() -> void:
	var chr_mod: Variant = _mod("res://modules/chr.gd")
	var chrmgr_mod: Variant = _mod("res://modules/chrmgr.gd")
	var ib_cls: Variant = _mod("res://engine/userinterface/c_instance_base.gd")
	var cm_cls: Variant = _mod("res://engine/userinterface/c_python_character_manager.gd")
	var mgr: Variant = cm_cls.Instance()
	chr_mod.Destroy()

	# Constants (82 constants)
	_check(
		chrmgr_mod.NAMECOLOR_MOB == 7
		and chrmgr_mod.NAMECOLOR_NPC == 8
		and chrmgr_mod.NAMECOLOR_PC == 9
		and chrmgr_mod.EFFECT_DUST == 0
		and chrmgr_mod.EFFECT_LEVELUP == 11
		and chrmgr_mod.EFFECT_SASH_EQUIP == 279
		and chrmgr_mod.EFFECT_SELECT_PRIVATE_SHOP == 280,
		"chrmgr.constants match Reference client"
	)

	# SetEmpireNameMode
	chrmgr_mod.SetEmpireNameMode(1)
	_check(bool(ib_cls.g_isEmpireNameMode), "chrmgr.SetEmpireNameMode(1) enables empire name mode")
	chrmgr_mod.SetEmpireNameMode(0)
	_check(not bool(ib_cls.g_isEmpireNameMode), "chrmgr.SetEmpireNameMode(0) disables empire name mode")

	# SetPathName, CreateRace/SelectRace, LoadRaceData, LoadLocalRaceData
	chrmgr_mod.SetPathName("d:/ymir work/pc/warrior/")
	_check(
		String(mgr.GetFullPathFileName("warrior_m.msm")) == "d:/ymir work/pc/warrior/warrior_m.msm",
		"chrmgr.SetPathName sets race asset prefix"
	)
	chrmgr_mod.CreateRace(0)
	chrmgr_mod.SelectRace(0)
	chrmgr_mod.LoadRaceData("warrior_m.msm")
	var rd: Variant = mgr.GetSelectedRaceDataPointer()
	_check(rd != null and String(rd.m_strLoadedFileName) == "d:/ymir work/pc/warrior/warrior_m.msm",
		"chrmgr.LoadRaceData loads prefixed race file")
	chrmgr_mod.LoadLocalRaceData("local_warrior.msm")
	_check(String(rd.m_strLoadedFileName) == "local_warrior.msm",
		"chrmgr.LoadLocalRaceData loads local race file")

	# Shape model & skin
	chrmgr_mod.SetShapeModel(2, "warrior_novice.gr2")
	chrmgr_mod.AppendShapeSkin(2, 0, "warrior_red.dds", "warrior_blue.dds")
	_check(
		String(rd.m_kShapeMap[2]["model"]) == "warrior_novice.gr2"
		and (rd.m_kShapeMap[2]["skins"] as Array).size() >= 1
		and String((rd.m_kShapeMap[2]["skins"] as Array)[-1]["dst"]) == "warrior_blue.dds",
		"chrmgr.SetShapeModel & AppendShapeSkin record shape and skin remap"
	)

	# Attaching bone name
	chrmgr_mod.RegisterAttachingBoneName(1, "equip_right")
	_check(String(rd.GetAttachingBoneName(1)) == "equip_right", "chrmgr.RegisterAttachingBoneName")

	# Motions & random weight
	chrmgr_mod.RegisterMotionMode(chr_mod.MOTION_MODE_GENERAL)
	chrmgr_mod.RegisterMotionData(chr_mod.MOTION_MODE_GENERAL, chr_mod.MOTION_WAIT, "wait.msa", 50)
	chrmgr_mod.RegisterCacheMotionData(chr_mod.MOTION_MODE_GENERAL, chr_mod.MOTION_WAIT, "wait_1.msa", 40)
	var wait_list: Array = rd.m_kMotionModeMap[chr_mod.MOTION_MODE_GENERAL][chr_mod.MOTION_WAIT]
	var sub_idx: int = wait_list.size() - 1
	chrmgr_mod.SetMotionRandomWeight(chr_mod.MOTION_MODE_GENERAL, chr_mod.MOTION_WAIT, sub_idx, 75)
	_check(
		wait_list.size() >= 2
		and bool(wait_list[sub_idx]["cached"])
		and int(wait_list[sub_idx]["weight"]) == 75,
		"chrmgr.RegisterMotionMode/RegisterMotionData/RegisterCacheMotionData/SetMotionRandomWeight"
	)

	# Normal attack & combo attack tables (legacy & new)
	chrmgr_mod.RegisterNormalAttack(chr_mod.MOTION_MODE_GENERAL, chr_mod.MOTION_NORMAL_ATTACK)
	_check(
		int(rd.m_kNormalAttackMap[chr_mod.MOTION_MODE_GENERAL]) == chr_mod.MOTION_NORMAL_ATTACK,
		"chrmgr.RegisterNormalAttack"
	)
	chrmgr_mod.ReserveComboAttack(chr_mod.MOTION_MODE_GENERAL, 4)
	chrmgr_mod.RegisterComboAttack(chr_mod.MOTION_MODE_GENERAL, 0, chr_mod.MOTION_COMBO_ATTACK_1)
	var combo_key_old: int = cm_cls.SRaceData.MakeComboKey(chr_mod.MOTION_MODE_GENERAL, 0)
	_check(
		(rd.m_kComboAttackMap[combo_key_old] as Array).size() == 4
		and int(rd.m_kComboAttackMap[combo_key_old][0]) == chr_mod.MOTION_COMBO_ATTACK_1,
		"chrmgr.ReserveComboAttack & RegisterComboAttack"
	)
	chrmgr_mod.ReserveComboAttackNew(chr_mod.MOTION_MODE_ONEHAND_SWORD, 1, 3)
	chrmgr_mod.RegisterComboAttackNew(chr_mod.MOTION_MODE_ONEHAND_SWORD, 1, 2, chr_mod.MOTION_COMBO_ATTACK_3)
	var combo_key_new: int = cm_cls.SRaceData.MakeComboKey(chr_mod.MOTION_MODE_ONEHAND_SWORD, 1)
	_check(
		(rd.m_kComboAttackMap[combo_key_new] as Array).size() == 3
		and int(rd.m_kComboAttackMap[combo_key_new][2]) == chr_mod.MOTION_COMBO_ATTACK_3,
		"chrmgr.ReserveComboAttackNew & RegisterComboAttackNew"
	)

	# Race name & race src name
	chrmgr_mod.RegisterRaceName(101, "stray_dog")
	chrmgr_mod.RegisterRaceSrcName("wild_dog", "stray_dog")
	_check(
		String(mgr.GetRaceName(101)) == "stray_dog" and String(mgr.GetRaceSrcName("wild_dog")) == "stray_dog",
		"chrmgr.RegisterRaceName & RegisterRaceSrcName"
	)

	# Dust gaps, direction line, moving speed
	chrmgr_mod.SetDustGap(260)
	chrmgr_mod.SetHorseDustGap(520)
	_check(
		_approx(float(ib_cls.ms_fDustGap), 260.0) and _approx(float(ib_cls.ms_fHorseDustGap), 520.0),
		"chrmgr.SetDustGap & SetHorseDustGap"
	)
	var dir_before: bool = bool(ib_cls.ms_isDirLine)
	chrmgr_mod.ToggleDirectionLine()
	var dir_mid: bool = bool(ib_cls.ms_isDirLine)
	chrmgr_mod.ToggleDirectionLine()
	_check(dir_mid != bool(ib_cls.ms_isDirLine), "chrmgr.ToggleDirectionLine toggles ms_isDirLine")
	ib_cls.ms_isDirLine = dir_before

	# Live instance: GetVIDInfo, GetPickedVID, SetAffect, SetEmoticon, IsPossibleEmoticon, PointEffect
	chr_mod.CreateInstance(77)
	chr_mod.SelectInstance(77)
	chr_mod.SetInstanceType(chr_mod.INSTANCE_TYPE_PLAYER)
	chr_mod.SetPixelPosition(123, 456)
	var inst77: Variant = mgr.GetInstancePtr(77)

	chrmgr_mod.SetMovingSpeed(110)
	_check(mgr.GetInstancePtr(77) == inst77, "chrmgr.SetMovingSpeed safe release no-op")

	var vid_info: String = chrmgr_mod.GetVIDInfo(77)
	_check(
		vid_info.contains("VID 77") and vid_info.contains("isAlive=1") and vid_info.contains("pos=(123, 456)"),
		"chrmgr.GetVIDInfo reports live position and alive state"
	)
	_check(chrmgr_mod.GetPickedVID() == -1, "chrmgr.GetPickedVID == -1 before picking")
	inst77.m_bPickHitTest = true
	chr_mod.Update()
	_check(chrmgr_mod.GetPickedVID() == 77, "chrmgr.GetPickedVID == 77 after picking")

	chrmgr_mod.SetAffect(77, chr_mod.AFFECT_STUN, 1)
	_check(bool(inst77.IsStun()), "chrmgr.SetAffect(77, AFFECT_STUN, 1) sets stun")
	chrmgr_mod.SetAffect(77, chr_mod.AFFECT_STUN, 0)
	_check(not bool(inst77.IsStun()), "chrmgr.SetAffect(77, AFFECT_STUN, 0) clears stun")

	_check(chrmgr_mod.IsPossibleEmoticon(77) == 1, "chrmgr.IsPossibleEmoticon == 1 before emoticon")
	chrmgr_mod.SetEmoticon(77, 3)
	_check(
		int(inst77.m_dwLastEmoticon) == 3 and chrmgr_mod.IsPossibleEmoticon(77) == 0,
		"chrmgr.SetEmoticon sets emoticon and starts cooldown"
	)

	chrmgr_mod.RegisterPointEffect(cm_cls.POINT_LEVEL, "d:/ymir work/effect/etc/levelup_1/level_up.mse")
	_check(
		String(mgr.m_adwPointEffect.get(cm_cls.POINT_LEVEL, "")) == "d:/ymir work/effect/etc/levelup_1/level_up.mse",
		"chrmgr.RegisterPointEffect registers point effect"
	)
	var pe_before: int = inst77.m_kAttachedEffects.size()
	chrmgr_mod.ShowPointEffect(77, cm_cls.POINT_LEVEL)
	_check(inst77.m_kAttachedEffects.size() > pe_before, "chrmgr.ShowPointEffect attaches levelup effect")

	chr_mod.Destroy()


# ---------------------------------------------------------------------------
# 5. effect (7 rows)
# ---------------------------------------------------------------------------
func test_effect_parity() -> void:
	var eft_mod: Variant = _mod("res://modules/effect.gd")
	var em_cls: Variant = _mod("res://engine/effectlib/c_effect_manager.gd")
	var fm_cls: Variant = _mod("res://engine/gamelib/c_flying_manager.gd")
	var em: Variant = em_cls.Instance()
	var fm: Variant = fm_cls.Instance()
	em.Destroy()
	fm.Destroy()

	# Constants (21 constants)
	_check(
		eft_mod.INDEX_FLY_TYPE_NORMAL == 0
		and eft_mod.INDEX_FLY_TYPE_FIRE_CRACKER == 1
		and eft_mod.INDEX_FLY_TYPE_AUTO_FIRE == 2
		and eft_mod.FLY_NONE == 0
		and eft_mod.FLY_EXP == 1
		and eft_mod.FLY_CONQUEROR_EXP == 17,
		"effect.constants match Reference client"
	)

	var mse_path: String = "d:/ymir work/effect/etc/levelup_1/level_up.mse"
	eft_mod.RegisterEffect(mse_path)
	_check(bool(em.IsRegistered(mse_path)), "effect.RegisterEffect registers effect path")

	var idx1: int = eft_mod.CreateEffect(mse_path)
	_check(idx1 > 0 and int(em.GetEffectInstanceCount()) == 1, "effect.CreateEffect spawns effect instance")

	eft_mod.SetPosition(idx1, 15.0, 25.0, 35.0)
	var pos1: Vector3 = em.GetEffectInstancePosition(idx1)
	_check(pos1.is_equal_approx(Vector3(15.0, 25.0, 35.0)), "effect.SetPosition updates effect coordinates")

	# Update reaps dead instances while keeping alive ones
	var idx2: int = eft_mod.CreateEffect(mse_path)
	em._effect_instance_map[idx2]["alive"] = false
	eft_mod.Update()
	_check(
		int(em.GetEffectInstanceCount()) == 1 and not em._effect_instance_map.has(idx2),
		"effect.Update reaps dead instances and retains live ones"
	)

	eft_mod.Render()
	_check(
		int(em.GetEffectInstanceCount()) == 1 and em.GetEffectInstancePosition(idx1).is_equal_approx(Vector3(15.0, 25.0, 35.0)),
		"effect.Render preserves live effect state"
	)

	eft_mod.RegisterIndexedFlyData(
		eft_mod.FLY_EXP,
		eft_mod.INDEX_FLY_TYPE_NORMAL,
		"d:/ymir work/effect/etc/gathering/ga_piece_yellow_small2.msf"
	)
	var fly_info: Dictionary = fm.GetIndexedFlyData(eft_mod.FLY_EXP)
	_check(
		bool(fm.HasIndexedFlyData(eft_mod.FLY_EXP)) and int(fly_info.get("type", -1)) == eft_mod.INDEX_FLY_TYPE_NORMAL,
		"effect.RegisterIndexedFlyData registers fly data in CFlyingManager"
	)

	eft_mod.DeleteEffect(idx1)
	em.Destroy()
	fm.Destroy()


# ---------------------------------------------------------------------------
# 6. event (27 rows)
# ---------------------------------------------------------------------------
func test_event_parity() -> void:
	var ev_mod: Variant = _mod("res://modules/event.gd")
	var ev_cls: Variant = _mod("res://engine/userinterface/c_python_event_manager.gd")
	var mgr: Variant = ev_cls.Instance()
	ev_mod.Destroy()

	# Constants (4 constants)
	_check(
		ev_mod.BOX_VISIBLE_LINE_COUNT == 14
		and ev_mod.BUTTON_TYPE_NEXT == 0
		and ev_mod.BUTTON_TYPE_DONE == 1
		and ev_mod.BUTTON_TYPE_CANCEL == 2,
		"event.constants match Reference client"
	)

	# RegisterEventSet from real VFS script file + missing negative control
	var file_idx: int = ev_mod.RegisterEventSet("locale/jobdesc_warrior/en.txt")
	var bad_file_idx: int = ev_mod.RegisterEventSet("locale/nonexistent_event_xyz.txt")
	_check(
		file_idx >= 0
		and String(mgr._get_event_set(file_idx).szFileName) == "locale/jobdesc_warrior/en.txt"
		and bad_file_idx == -1,
		"event.RegisterEventSet loads real VFS script and returns -1 for missing file"
	)

	# Interface window & LeftTimeString
	var iface := _EventInterface.new()
	var handler := _EventHandler.new()
	ev_mod.SetInterfaceWindow(iface)
	ev_mod.SetLeftTimeString("Remain: %d s")
	_check(
		mgr.m_poInterface == iface and String(mgr.m_strLeftTimeString) == "Remain: %d s",
		"event.SetInterfaceWindow & SetLeftTimeString store global config"
	)

	# RegisterEventSetFromString with full directive flow
	var script_str: String = "[COLOR256 r;255|g;0|b;0]Hello[ENTER][/COLOR256][QUESTBUTTON idx;9|name;TestQ][QUESTION Yes|No][WAIT][FADE_OUT speed;1.0][NEXT][DONE]"
	var idx: int = ev_mod.RegisterEventSetFromString(script_str)
	_check(idx >= 0 and idx != file_idx, "event.RegisterEventSetFromString allocates event set")
	var pset: Variant = mgr._get_event_set(idx)

	ev_mod.SetEventHandler(idx, handler)
	ev_mod.SetEventSetWidth(idx, 320)
	ev_mod.SetRestrictedCount(idx, 25)
	ev_mod.SetVisibleLineCount(idx, 10)
	ev_mod.SetFontColor(idx, 0.2, 0.4, 0.6, 0.8)
	_check(
		pset.poEventHandler == handler
		and int(pset.iWidth) == 320
		and int(pset.iRestrictedCharacterCount) == 25
		and int(pset.iVisibleLineCount) == 10
		and _approx(pset.DiffuseColor.r, 0.2) and _approx(pset.DiffuseColor.a, 0.8),
		"event.SetEventHandler/SetEventSetWidth/SetRestrictedCount/SetVisibleLineCount/SetFontColor"
	)

	# Advance to [WAIT] via UpdateEventSet
	for _i in range(30):
		ev_mod.UpdateEventSet(idx, 15, 25)
	_check(
		int(pset.ix) == 15
		and int(pset.iy) == -25
		and ev_mod.IsWait(idx) == 1
		and ev_mod.GetLineCount(idx) >= 1
		and ev_mod.GetTotalLineCount(idx) >= 1,
		"event.UpdateEventSet advances script to [WAIT] and updates line counts"
	)

	var saw_q: bool = false
	for c in handler.calls:
		if String(c[0]) == "MakeQuestion" and int(c[1]) == 2:
			saw_q = true
	var saw_quest_btn: bool = false
	for c in iface.calls:
		if String(c[0]) == "RecvQuest" and int(c[1]) == 9 and String(c[2]) == "TestQ":
			saw_quest_btn = true
	_check(saw_q and saw_quest_btn, "event script directives invoke handler MakeQuestion & interface RecvQuest")

	# Skip unlocks [WAIT], advances to [FADE_OUT] setting isWaitFlag=true, then EndEventProcess clears it
	ev_mod.Skip(idx)
	_check(ev_mod.IsWait(idx) == 0, "event.Skip clears [WAIT] lock")
	for _i in range(5):
		ev_mod.UpdateEventSet(idx, 15, 25)
	_check(bool(pset.isWaitFlag), "event [FADE_OUT] sets isWaitFlag=true")
	ev_mod.EndEventProcess(idx)
	_check(not bool(pset.isWaitFlag), "event.EndEventProcess clears isWaitFlag")

	# Finish through [NEXT] and [DONE]
	for _i in range(10):
		ev_mod.UpdateEventSet(idx, 15, 25)
	var saw_done: bool = false
	for c in handler.calls:
		if String(c[0]) == "DoneEvent":
			saw_done = true
	_check(saw_done, "event script reaches [DONE] after EndEventProcess")

	# InsertText & InsertTextInline
	var total_before: int = ev_mod.GetTotalLineCount(idx)
	ev_mod.InsertText(idx, "Inserted Line")
	ev_mod.InsertTextInline(idx, "Inline Text", 60)
	_check(
		ev_mod.GetTotalLineCount(idx) == total_before + 2
		and String(pset.ScriptTextLineList[-1].text) == "Inline Text"
		and int(pset.ScriptTextLineList[-1].ixLocal) == 40,
		"event.InsertText & InsertTextInline append lines with local X offset"
	)

	# Local Y position
	var y_before: int = ev_mod.GetEventSetLocalYPosition(idx)
	ev_mod.AddEventSetLocalYPosition(idx, 32)
	_check(
		ev_mod.GetEventSetLocalYPosition(idx) == y_before + 32,
		"event.GetEventSetLocalYPosition & AddEventSetLocalYPosition"
	)

	# Visible start line
	ev_mod.SetVisibleStartLine(idx, 1)
	_check(ev_mod.GetVisibleStartLine(idx) == 1, "event.SetVisibleStartLine & GetVisibleStartLine")

	# RenderEventSet, SelectAnswer, QuestButtonClick
	var lines_before_render: int = ev_mod.GetLineCount(idx)
	ev_mod.RenderEventSet(idx)
	ev_mod.SelectAnswer(idx, 1)
	ev_mod.QuestButtonClick(9)
	_check(
		ev_mod.GetLineCount(idx) == lines_before_render and mgr._get_event_set(idx) == pset,
		"event.RenderEventSet/SelectAnswer/QuestButtonClick preserve event set integrity"
	)

	# ClearEventSet & Destroy
	ev_mod.ClearEventSet(file_idx)
	_check(mgr._get_event_set(file_idx) == null and mgr._get_event_set(idx) != null,
		"event.ClearEventSet clears only target slot")
	ev_mod.SetInterfaceWindow(null)
	ev_mod.Destroy()
	_check(mgr.m_EventSetVector.is_empty(), "event.Destroy clears all event sets")


# ---------------------------------------------------------------------------
# 7. eventMgr (7 rows)
# ---------------------------------------------------------------------------
func test_eventMgr_parity() -> void:
	var em_mod: Variant = _mod("res://modules/eventMgr.gd")
	var em_cls: Variant = _mod("res://engine/userinterface/c_python_game_event_manager.gd")
	var mgr: Variant = em_cls.Instance()
	mgr.Clear()

	# Constants (18 constants)
	_check(
		em_mod.EVENT_TYPE_NONE == 0
		and em_mod.EVENT_TYPE_EXPERIENCE == 1
		and em_mod.EVENT_TYPE_KINGDOM_WAR == 14
		and em_mod.EVENT_MAX_NUM == 15
		and em_mod.DAY_MAX_NUM == 31
		and em_mod.REWARD_MAX_NUM == 3,
		"eventMgr.constants match Reference client"
	)

	em_mod.Update(123.0, 456.0, 78.0)
	_check(mgr._center_pos.is_equal_approx(Vector3(123.0, 456.0, 78.0)), "eventMgr.Update updates center position")

	em_mod.SetRequestEventData(true)
	_check(em_mod.GetRequestEventData() == true, "eventMgr.SetRequestEventData(true) & GetRequestEventData")
	em_mod.SetRequestEventData(false)
	_check(em_mod.GetRequestEventData() == false, "eventMgr.SetRequestEventData(false) & GetRequestEventData")

	var t: Variant = em_cls.TEventTable.new()
	t.dwID = 7
	t.bType = em_mod.EVENT_TYPE_EXPERIENCE
	t.startTime = 1704412800 # 2024-01-05 00:00:00 UTC -> day 5
	t.endTime = 1704499200
	t.iValue0 = 50
	t.iValue1 = 100
	t.bCompleted = true
	mgr.AddEventData([t])

	_check(
		em_mod.GetDayEventCount(5) == 1 and em_mod.GetDayEventCount(6) == 0 and em_mod.GetDayEventCount(0) == 0,
		"eventMgr.GetDayEventCount counts events per day and guards invalid day 0"
	)
	var ev_data: Array = em_mod.GetEventData(0, 5)
	_check(
		ev_data == [7, em_mod.EVENT_TYPE_EXPERIENCE, 1704412800, 1704499200, 50, 100, 1],
		"eventMgr.GetEventData returns exact 7-tuple"
	)

	mgr.AddEventReward(em_mod.EVENT_TYPE_EXPERIENCE, 50011, 3)
	var rew_ok: Array = em_mod.GetEventRewardData(em_mod.EVENT_TYPE_EXPERIENCE, 0)
	var rew_oob: Array = em_mod.GetEventRewardData(em_mod.EVENT_TYPE_EXPERIENCE, 9)
	_check(
		rew_ok == [50011, 3] and rew_oob == [0, 0],
		"eventMgr.GetEventRewardData returns [vnum, count] and [0, 0] out-of-bounds"
	)

	mgr.Clear()


# ---------------------------------------------------------------------------
# 8. fly (2 rows)
# ---------------------------------------------------------------------------
func test_fly_parity() -> void:
	var fly_mod: Variant = _mod("res://modules/fly.gd")
	var eft_mod: Variant = _mod("res://modules/effect.gd")
	var fm_cls: Variant = _mod("res://engine/gamelib/c_flying_manager.gd")
	var fm: Variant = fm_cls.Instance()
	fm.Destroy()

	eft_mod.RegisterIndexedFlyData(
		eft_mod.FLY_EXP,
		eft_mod.INDEX_FLY_TYPE_NORMAL,
		"d:/ymir work/effect/etc/gathering/ga_piece_yellow_small2.msf"
	)
	var fid: int = int(fm.CreateIndexedFly(eft_mod.FLY_EXP, Vector3.ZERO, Vector3(100.0, 0.0, 0.0), 200.0))
	_check(fid > 0 and int(fm.GetInstanceCount()) == 1, "fly projectile spawned")

	fly_mod.Update()
	var info: Dictionary = fm.GetInstanceInfo(fid)
	var pos: Vector3 = info.get("pos", Vector3.ZERO)
	_check(
		float(info.get("elapsed", 0.0)) > 0.0 and pos.x > 0.0,
		"fly.Update advances projectile elapsed time and position"
	)

	fly_mod.Render()
	_check(int(fm.GetInstanceCount()) == 1, "fly.Render preserves active projectile")

	for _tick in range(40):
		fly_mod.Update()
	_check(int(fm.GetInstanceCount()) == 0, "fly.Update completes and removes arrived projectile")

	fm.Destroy()


# ---------------------------------------------------------------------------
# 9. item (47 rows)
# ---------------------------------------------------------------------------
func test_item_parity() -> void:
	var item_mod: Variant = _mod("res://modules/item.gd")
	var item_cls: Variant = _mod("res://engine/userinterface/c_python_item.gd")
	var imgr_cls: Variant = _mod("res://engine/gamelib/c_item_manager.gd")
	var idata_cls: Variant = _mod("res://engine/gamelib/c_item_data.gd")
	var app_cls: Variant = _mod("res://engine/userinterface/c_python_application.gd")
	var imgr: Variant = imgr_cls.Instance()
	var pitem: Variant = item_cls.Instance()

	# Constants (386 constants)
	_check(
		item_mod.USESOUND_ACCESSORY == 5
		and item_mod.DROPSOUND_WEAPON == 2
		and item_mod.EQUIPMENT_COUNT == 12
		and item_mod.ITEM_TYPE_WEAPON == 1
		and item_mod.ITEM_TYPE_ARMOR == 2
		and item_mod.ITEM_TYPE_METIN == 10
		and item_mod.ITEM_TYPE_TREASURE_KEY == 21
		and item_mod.WEAPON_SWORD == 0
		and item_mod.WEAPON_TWO_HANDED == 3
		and item_mod.USE_TUNING == 2
		and item_mod.USE_DETACHMENT == 14
		and item_mod.APPLY_MAX_HP == 1
		and item_mod.ITEM_NAME_MAX_LEN == 36,
		"item.constants match Reference client"
	)

	# LoadItemTable + auxiliary real VFS tables
	imgr.Destroy()
	item_mod.LoadItemTable("locale/item_proto/en")
	_check(imgr.m_ItemMap.size() > 1000, "item.LoadItemTable loads real item_proto/en")
	_check(bool(imgr.LoadItemList("locale/common/item_list.txt")), "CItemManager loads item_list.txt")
	_check(bool(imgr.LoadItemDesc("locale/item_desc/en.txt")), "CItemManager loads item_desc/en.txt")
	_check(bool(imgr.LoadItemStackAttrFile("locale/common/item_stack_attribute.txt")),
		"CItemManager loads item_stack_attribute.txt")

	# Sword+9 (vnum 19) queries
	var name19: String = item_mod.GetItemNameByVnum(19)
	_check(name19 == "Sabie+9" and String(item_mod.GetItemName()) == "Sabie+9",
		"item.GetItemNameByVnum & GetItemName return Sabie+9")
	_check(
		int(item_mod.GetItemType()) == item_mod.ITEM_TYPE_WEAPON
		and int(item_mod.GetItemSubType()) == item_mod.WEAPON_SWORD
		and int(item_mod.GetIBuyItemPrice()) == 100
		and int(item_mod.GetISellItemPrice()) == 750
		and int(item_mod.GetRefineLevel()) == 9,
		"item.GetItemType/GetItemSubType/GetIBuyItemPrice/GetISellItemPrice/GetRefineLevel on Sword+9"
	)
	_check(
		int(item_mod.IsFlag(1)) == 1
		and int(item_mod.IsFlag(4)) == 0
		and int(item_mod.IsAntiFlag(32)) == 1
		and int(item_mod.IsAntiFlag(1)) == 0
		and int(item_mod.IsWearableFlag(16)) == 1
		and int(item_mod.IsWearableFlag(1)) == 0,
		"item.IsFlag/IsAntiFlag/IsWearableFlag match Sword+9 bitfields"
	)
	var lim0: Array = item_mod.GetLimit(0)
	var aff0: Array = item_mod.GetAffect(0)
	_check(
		lim0 == [1, 0]
		and aff0 == [7, 22]
		and int(item_mod.GetValue(1)) == 15
		and int(item_mod.GetValue(2)) == 19
		and int(item_mod.GetSocket(0)) == 0
		and int(item_mod.GetAttr67MaterialVnum()) == 39070,
		"item.GetLimit/GetAffect/GetValue/GetSocket/GetAttr67MaterialVnum on Sword+9"
	)

	# Icon image & icon instance lifecycle
	var icon_img: Variant = item_mod.GetIconImage()
	var icon_fname: String = String(item_mod.GetIconImageFileName())
	var icon_inst: Variant = item_mod.GetIconInstance()
	_check(
		icon_img != null
		and icon_fname.ends_with(".tga")
		and icon_inst != null,
		"item.GetIconImage/GetIconImageFileName/GetIconInstance resolve icon for Sword+9"
	)
	item_mod.DeleteIconInstance(icon_inst)

	# Description & Summary (vnum 30179 has both)
	item_mod.SelectItem(30179)
	_check(
		String(item_mod.GetItemDescription()) == "Cheie"
		and String(item_mod.GetItemSummary()).length() > 10,
		"item.GetItemDescription & GetItemSummary return real text"
	)

	# Is1GoldItem (vnum 8000 vs 19)
	item_mod.SelectItem(8000)
	var is_1g_yes: int = int(item_mod.Is1GoldItem())
	item_mod.SelectItem(19)
	var is_1g_no: int = int(item_mod.Is1GoldItem())
	_check(is_1g_yes == 1 and is_1g_no == 0, "item.Is1GoldItem true on 8000, false on 19")

	# IsWeddingItem (1-arg and 0-arg selected)
	_check(item_mod.IsWeddingItem(11901) == 1 and item_mod.IsWeddingItem(19) == 0,
		"item.IsWeddingItem(vnum) true for 11901, false for 19")
	item_mod.SelectItem(11901)
	_check(item_mod.IsWeddingItem() == 1, "item.IsWeddingItem() reads selected wedding item")

	# Item classification predicates & UseType & ApplyPoint
	_check(
		int(item_mod.IsEquipmentVID(19)) == 1 and int(item_mod.IsEquipmentVID(27001)) == 0,
		"item.IsEquipmentVID distinguishes weapon vs potion"
	)
	_check(String(item_mod.GetUseType(25040)) == "USE_TUNING" and String(item_mod.GetUseType(27001)) == "USE_UNKNOWN_TYPE" and String(item_mod.GetUseType(19)) == "NOT_USE_TYPE", "item.GetUseType returns USE_TUNING for 25040, USE_UNKNOWN_TYPE for 27001, and NOT_USE_TYPE for 19")
	_check(
		int(item_mod.IsRefineScroll(25040)) == 1 and int(item_mod.IsRefineScroll(19)) == 0,
		"item.IsRefineScroll true on 25040, false on 19"
	)
	_check(
		int(item_mod.IsDetachScroll(25100)) == 1 and int(item_mod.IsDetachScroll(19)) == 0,
		"item.IsDetachScroll true on 25100, false on 19"
	)
	_check(
		int(item_mod.IsKey(50008)) == 1 and int(item_mod.IsKey(19)) == 0,
		"item.IsKey true on 50008, false on 19"
	)
	_check(
		int(item_mod.IsMetin(28030)) == 1 and int(item_mod.IsMetin(19)) == 0,
		"item.IsMetin true on 28030, false on 19"
	)
	_check(
		int(item_mod.CanAddToQuickSlotItem(27001)) == 1 and int(item_mod.CanAddToQuickSlotItem(19)) == 0,
		"item.CanAddToQuickSlotItem true on potion, false on weapon"
	)
	_check(
		item_mod.GetApplyPoint(item_mod.APPLY_MAX_HP) == 6
		and item_mod.GetApplyPoint(item_mod.APPLY_MAX_SP) == 8
		and item_mod.GetApplyPoint(0) == 0,
		"item.GetApplyPoint maps apply types to point types"
	)

	# Stack attr bonuses from real item_stack_attribute.txt (vnum 40130)
	item_mod.SelectItem(40130)
	_check(
		int(item_mod.GetBonusVnum(0)) == 0
		and int(item_mod.GetTypeBonus(0)) == 0
		and int(item_mod.GetBonusType(0)) == 63
		and int(item_mod.GetRewardPrg(0)) == 25
		and int(item_mod.GetBonusMaxStack(0)) == 2500
		and int(item_mod.GetBonusVnum(2)) == 591
		and int(item_mod.GetTypeBonus(2)) == 2
		and int(item_mod.GetBonusType(2)) == 62
		and int(item_mod.GetRewardPrg(2)) == 15
		and int(item_mod.GetBonusMaxStack(2)) == 1500
		and int(item_mod.GetTypeBonus(-1)) == 0
		and int(item_mod.GetBonusMaxStack(99)) == 0,
		"item.GetTypeBonus/GetBonusType/GetRewardPrg/GetBonusMaxStack/GetBonusVnum match item_stack_attribute.txt"
	)

	# Name search (GetItemByName & GetItemListByName)
	var by_name: Array = item_mod.GetItemByName("Sabie+9")
	var by_name_miss: Array = item_mod.GetItemByName("__NoSuchItemXYZ__")
	var list_by_name: Variant = item_mod.GetItemListByName("Sabie+")
	_check(
		by_name == [19, "Sabie+9"]
		and by_name_miss == [-1, ""]
		and list_by_name is Array
		and (list_by_name as Array).size() >= 5,
		"item.GetItemByName & GetItemListByName search real proto"
	)

	# Sound filenames
	item_mod.SetUseSoundFileName(item_mod.USESOUND_WEAPON, "sound/ui/equip_metal_weapon.wav")
	item_mod.SetDropSoundFileName(item_mod.DROPSOUND_WEAPON, "sound/ui/drop_metal_weapon.wav")
	_check(
		String(pitem.PlayUseSound(19)) == "sound/ui/equip_metal_weapon.wav"
		and String(pitem.PlayDropSound(19)) == "sound/ui/drop_metal_weapon.wav",
		"item.SetUseSoundFileName & SetDropSoundFileName register weapon sounds"
	)

	# Ground item lifecycle: CreateItem, Update, Render, Pick, DeleteItem
	pitem.DeleteAllItems()
	item_mod.CreateItem(9501, 19, 100.0, 200.0, 0.0, false)
	_check(pitem.GetCloseItem(Vector3(100.0, 200.0, 0.0), 50) == 9501, "item.CreateItem spawns ground item 9501")

	var app_inst: Variant = app_cls.Instance()
	if app_inst == null:
		app_inst = app_cls.new()
	app_inst.m_kCursorPos = Vector2i(123, 456)
	item_mod.Update()
	_check(
		int(pitem.m_nMouseX) == 123 and int(pitem.m_nMouseY) == 456,
		"item.Update syncs exact cursor coordinates (123, 456) from CPythonApplication"
	)
	_check(item_mod.Pick() == -1, "item.Pick returns -1 when nothing picked")
	pitem.m_dwPickedItemID = 9501
	_check(item_mod.Pick() == 9501, "item.Pick returns picked VID")
	pitem.m_dwPickedItemID = item_cls.INVALID_ID

	item_mod.Render()
	_check(pitem.m_GroundItemInstanceMap.has(9501), "item.Render preserves ground item map")

	item_mod.DeleteItem(9501)
	_check(
		pitem.GetCloseItem(Vector3(100.0, 200.0, 0.0), 50) == null and pitem.m_GroundItemInstanceMap.is_empty(),
		"item.DeleteItem removes ground item 9501"
	)
	# Also verify idata_cls is clean (no modified statics)
	_check(idata_cls.ITEM_TYPE_WEAPON == 1, "CItemData constants consistent")


# ---------------------------------------------------------------------------
# 10. messenger (4 rows)
# ---------------------------------------------------------------------------
func test_messenger_parity() -> void:
	var msg_mod: Variant = _mod("res://modules/messenger.gd")
	var msg_cls: Variant = _mod("res://engine/userinterface/c_python_messenger.gd")
	var mgr: Variant = msg_cls.Instance()
	msg_mod.Destroy()

	var handler := _MessengerHandler.new()
	msg_mod.SetMessengerHandler(handler)
	_check(mgr.m_poMessengerHandler == handler, "messenger.SetMessengerHandler registers handler")

	mgr.OnFriendLogin("Bob")
	_check(msg_mod.IsFriendByName("Bob") == 1, "CPythonMessenger.OnFriendLogin registers friend")
	handler.calls.clear()
	msg_mod.RemoveFriend("Bob")
	_check(
		msg_mod.IsFriendByName("Bob") == 0
		and handler.calls.size() == 1
		and handler.calls[0] == [ "OnRemoveList", msg_cls.MESSENGER_GRUOP_INDEX_FRIEND, "Bob" ],
		"messenger.RemoveFriend removes friend and notifies handler"
	)

	mgr.LoginGuildMember("KnightA")
	mgr.LogoutGuildMember("KnightB")
	handler.calls.clear()
	msg_mod.RefreshGuildMember()
	var saw_login: bool = false
	var saw_logout: bool = false
	for c in handler.calls:
		if c == ["OnLogin", msg_cls.MESSENGER_GRUOP_INDEX_GUILD, "KnightA"]:
			saw_login = true
		if c == ["OnLogout", msg_cls.MESSENGER_GRUOP_INDEX_GUILD, "KnightB"]:
			saw_logout = true
	_check(saw_login and saw_logout, "messenger.RefreshGuildMember dispatches OnLogin & OnLogout")

	msg_mod.Destroy()
	_check(
		mgr.m_FriendNameMap.is_empty() and mgr.m_GuildMemberStateMap.is_empty(),
		"messenger.Destroy clears friend and guild maps"
	)
	msg_mod.SetMessengerHandler(null)


# ---------------------------------------------------------------------------
# 11. miniMap (21 rows)
# ---------------------------------------------------------------------------
func test_miniMap_parity() -> void:
	var mm_mod: Variant = _mod("res://modules/miniMap.gd")
	var mm_cls: Variant = _mod("res://engine/userinterface/c_python_minimap.gd")
	var mm: Variant = mm_cls.Instance()
	mm_mod.Destroy()

	# Constants (9 constants)
	_check(
		mm_mod.TYPE_OPC == 0
		and mm_mod.TYPE_OPCPVP == 1
		and mm_mod.TYPE_OPCPVPSELF == 2
		and mm_mod.TYPE_NPC == 3
		and mm_mod.TYPE_MONSTER == 4
		and mm_mod.TYPE_WARP == 5
		and mm_mod.TYPE_WAYPOINT == 6
		and mm_mod.TYPE_PARTY == 7
		and mm_mod.TYPE_EMPIRE == 8,
		"miniMap.constants match Reference client"
	)

	_check(not mm_mod.isShow(), "miniMap.Destroy hides minimap")
	mm_mod.Create()
	_check(mm_mod.isShow(), "miniMap.Create shows minimap")
	mm_mod.Hide()
	_check(not mm_mod.isShow(), "miniMap.Hide updates isShow=false")
	mm_mod.Show()
	_check(mm_mod.isShow(), "miniMap.Show updates isShow=true")

	# ScaleUp / ScaleDown with clamping
	mm_mod.SetScale(1.0)
	mm_mod.ScaleUp()
	_check(_approx(float(mm.GetScale()), 2.0), "miniMap.ScaleUp doubles scale to 2.0")
	mm_mod.ScaleUp()
	_check(_approx(float(mm.GetScale()), 2.0), "miniMap.ScaleUp clamps at MAX_SCALE 2.0")
	mm_mod.ScaleDown()
	_check(_approx(float(mm.GetScale()), 1.0), "miniMap.ScaleDown halves scale to 1.0")
	mm_mod.ScaleDown()
	_check(_approx(float(mm.GetScale()), 0.5), "miniMap.ScaleDown halves scale to 0.5")

	# Size & CenterPosition
	mm_mod.SetMiniMapSize(160.0, 144.0)
	_check(_approx(float(mm._width), 160.0) and _approx(float(mm._height), 144.0), "miniMap.SetMiniMapSize")
	mm_mod.SetCenterPosition(1200.0, 3400.0)
	_check(_approx(float(mm._center_x), 1200.0) and _approx(float(mm._center_y), 3400.0), "miniMap.SetCenterPosition")

	# GetInfo mark picking
	mm.AddMiniMapMark(mm_mod.TYPE_NPC, "Blacksmith", 12300.0, 45600.0, 50.0, 60.0, 0xFF00FF00)
	var hit_info: Array = mm_mod.GetInfo(51.0, 59.0)
	var miss_info: Array = mm_mod.GetInfo(999.0, 999.0)
	_check(
		hit_info == [1, "Blacksmith", 123, 456, 0xFF00FF00] and int(miss_info[0]) == 0,
		"miniMap.GetInfo finds nearby mark and misses far coords"
	)

	# Atlas lifecycle
	mm_mod.LoadAtlas()
	_check(mm_mod.IsAtlas(), "miniMap.LoadAtlas & IsAtlas")
	mm_mod.ShowAtlas()
	_check(mm_mod.isShowAtlas(), "miniMap.ShowAtlas")
	mm_mod.HideAtlas()
	_check(not mm_mod.isShowAtlas(), "miniMap.HideAtlas")
	mm_mod.UpdateAtlas()
	mm_mod.RenderAtlas(10.0, 20.0)
	_check(_approx(float(mm._atlas_screen_x), 10.0) and _approx(float(mm._atlas_screen_y), 20.0),
		"miniMap.UpdateAtlas & RenderAtlas record atlas screen origin")

	var asz: Array = mm_mod.GetAtlasSize()
	_check(asz.size() == 3 and bool(asz[0]) and int(asz[1]) >= 256 and int(asz[2]) >= 256,
		"miniMap.GetAtlasSize returns [true, w, h]")

	# Waypoints & GetAtlasInfo
	mm_mod.AddWayPoint(42, 80.0, 90.0, "QuestPin")
	var ainfo_hit: Array = mm_mod.GetAtlasInfo(10.0 + 81.0, 20.0 + 89.0)
	var ainfo_miss: Array = mm_mod.GetAtlasInfo(-50.0, -50.0)
	_check(
		ainfo_hit == [1, "QuestPin", 80, 90, 0xFFFFFF00, 0] and int(ainfo_miss[0]) == 0,
		"miniMap.AddWayPoint & GetAtlasInfo resolve waypoint relative to atlas origin"
	)
	mm_mod.RemoveWayPoint(42)
	_check(not bool(mm.HasWayPoint(42)), "miniMap.RemoveWayPoint removes waypoint")

	# Atlas window registration
	var dummy := RefCounted.new()
	mm_mod.RegisterAtlasWindow(dummy)
	_check(mm.GetAtlasWindow() == dummy, "miniMap.RegisterAtlasWindow stores handler")
	mm_mod.UnregisterAtlasWindow()
	_check(mm.GetAtlasWindow() == null, "miniMap.UnregisterAtlasWindow clears handler")

	# Guild area lookup
	mm.RegisterGuildArea(77, 10.0, 10.0, 50.0, 50.0)
	_check(
		mm_mod.GetGuildAreaID(25.0, 25.0) == 77 and mm_mod.GetGuildAreaID(200.0, 200.0) == 0xFFFFFFFF,
		"miniMap.GetGuildAreaID resolves guild area hit & miss"
	)

	mm_mod.Destroy()
	_check(not mm_mod.IsAtlas() and not mm_mod.isShow(), "miniMap.Destroy resets atlas and visibility")


# ---------------------------------------------------------------------------
# 12. nonplayer (22 rows)
# ---------------------------------------------------------------------------
func test_nonplayer_parity() -> void:
	var np_mod: Variant = _mod("res://modules/nonplayer.gd")
	var np_cls: Variant = _mod("res://engine/userinterface/c_python_non_player.gd")
	var chr_mod: Variant = _mod("res://modules/chr.gd")
	var np: Variant = np_cls.Instance()

	# Constants (11 constants)
	_check(
		np_mod.ON_CLICK_EVENT_NONE == 0
		and np_mod.ON_CLICK_EVENT_BATTLE == 1
		and np_mod.ON_CLICK_EVENT_SHOP == 2
		and np_mod.ON_CLICK_EVENT_TALK == 3
		and np_mod.ON_CLICK_EVENT_VEHICLE == 4
		and np_mod.PAWN == 0
		and np_mod.S_PAWN == 1
		and np_mod.KNIGHT == 2
		and np_mod.S_KNIGHT == 3
		and np_mod.BOSS == 4
		and np_mod.KING == 5,
		"nonplayer.constants match Reference client"
	)

	# Load real mob_proto from VFS
	np.Destroy()
	np_mod.LoadNonPlayerData("locale/mob_proto/en")
	_check(int(np.GetEntryCount()) > 100, "nonplayer.LoadNonPlayerData loads real mob_proto/en")

	# Wild Dog (101), Alchemist (20001), Metin of Sorrow (8001)
	_check(
		not np_mod.GetMonsterName(101).is_empty()
		and not np_mod.GetMonsterName(20001).is_empty()
		and np_mod.GetMonsterName(9999999) == "",
		"nonplayer.GetMonsterName resolves real mobs and returns empty for unknown"
	)
	_check(
		np_mod.GetEventType(101) == np_mod.ON_CLICK_EVENT_NONE
		and np_mod.GetEventType(20001) == np_mod.ON_CLICK_EVENT_SHOP,
		"nonplayer.GetEventType distinguishes Wild Dog vs Alchemist"
	)
	_check(
		np_mod.GetMonsterMaxHP(101) == 126
		and np_mod.GetMonsterMaxHP(8001) == 14550
		and np_mod.GetMonsterLevel(101) == 1
		and np_mod.GetMonsterLevel(8001) == 5
		and np_mod.GetMonsterExp(101) == 15,
		"nonplayer.GetMonsterMaxHP/GetMonsterLevel/GetMonsterExp match real mob_proto"
	)
	var dmg101: Array = np_mod.GetMonsterDamage(101)
	_check(
		dmg101 == [20, 24],
		"nonplayer.GetMonsterDamage(101) == [20, 24] from real mob_proto"
	)
	_check(
		np_mod.GetMonsterRaceFlag(101) == 1
		and np_mod.GetMonsterGoldMin(101) == 757
		and np_mod.GetMonsterGoldMax(101) == 1385
		and np_mod.GetMonsterRegenCycle(101) == 0
		and np_mod.GetMonsterRegenPercent(101) == 0
		and _approx(np_mod.GetMonsterDamageMultiply(101), 1.0)
		and np_mod.GetMonsterST(101) == 3
		and np_mod.GetMonsterDX(101) == 6,
		"nonplayer Wild Dog (101) stats match exact mob_proto values"
	)
	_check(
		np_mod.IsMonsterStone(8001) == 1
		and np_mod.IsMonsterStone(101) == 0
		and np_mod.IsMonsterStone(20001) == 0,
		"nonplayer.IsMonsterStone identifies real Metin stone 8001"
	)

	# Resists valid & OOB safety
	np.RegisterMobTable({"vnum": 99998, "locale_name": "TempMob", "type": 0, "resists": [11, 22, 33]})
	_check(
		np_mod.GetMonsterResistsPercent(99998, 1) == 22
		and np_mod.GetMonsterResistsPercent(99998, 11) == 11,
		"nonplayer.GetMonsterResistsPercent handles valid index and OOB fallback"
	)
	np._non_player_data_map.erase(99998)

	# VID lookups backed by live CInstanceBase instances
	chr_mod.Destroy()
	chr_mod.CreateInstance(5101)
	chr_mod.SelectInstance(5101)
	chr_mod.SetInstanceType(chr_mod.INSTANCE_TYPE_ENEMY)
	chr_mod.SetRace(101)

	chr_mod.CreateInstance(5201)
	chr_mod.SelectInstance(5201)
	chr_mod.SetInstanceType(chr_mod.INSTANCE_TYPE_NPC)
	chr_mod.SetRace(20001)

	_check(
		np_mod.GetEventTypeByVID(5101) == np_mod.ON_CLICK_EVENT_NONE
		and np_mod.GetEventTypeByVID(5201) == np_mod.ON_CLICK_EVENT_SHOP
		and np_mod.GetEventTypeByVID(999999) == np_mod.ON_CLICK_EVENT_NONE,
		"nonplayer.GetEventTypeByVID resolves live VIDs and missing VID"
	)
	_check(
		np_mod.GetLevelByVID(5101) == 1
		and np_mod.GetLevelByVID(999999) == -1,
		"nonplayer.GetLevelByVID resolves live VID and returns -1 when missing"
	)
	_check(
		np_mod.GetGradeByVID(5101) == np_mod.PAWN
		and np_mod.GetGradeByVID(5201) == np_mod.KING
		and np_mod.GetGradeByVID(999999) == -1,
		"nonplayer.GetGradeByVID resolves rank for Wild Dog and Alchemist"
	)
	_check(
		np_mod.GetRaceNumByVID(5101) == 101
		and np_mod.GetRaceNumByVID(5201) == 20001
		and np_mod.GetRaceNumByVID(999999) == -1,
		"nonplayer.GetRaceNumByVID resolves vnum for live VIDs"
	)

	chr_mod.Destroy()


# ---------------------------------------------------------------------------
# 13. quest (7 rows)
# ---------------------------------------------------------------------------
func test_quest_parity() -> void:
	var q_mod: Variant = _mod("res://modules/quest.gd")

	# Constants (2 constants)
	_check(q_mod.QUEST_MAX_NUM == 5 and q_mod.QUEST_CATEGORY_MAX_NUM == 8,
		"quest.constants match Reference client")

	q_mod.Clear()
	_check(q_mod.GetQuestCount() == 0, "quest.Clear empties quest list")

	q_mod.Add(42, 99, "Slay Wolves", "Remaining", 120, "Wolves", 5, "wolf.tga")
	q_mod.Add(43, 1, "Default Icon Quest", "", -1, "", 0, "")
	_check(
		q_mod.GetQuestCount() == 2
		and q_mod.GetQuestIndex(0) == 42
		and q_mod.GetQuestIndex(1) == 43,
		"quest.Add/GetQuestCount/GetQuestIndex register and query quests"
	)

	var d0: Array = q_mod.GetQuestData(0)
	var d1: Array = q_mod.GetQuestData(1)
	_check(
		d0 == [42, "Slay Wolves", 6, "d:/ymir work/ui/game/quest/questicon/wolf.tga", "Wolves", 5]
		and d1 == [43, "Default Icon Quest", 1, "season1/icon/scroll_open.tga", "", 0],
		"quest.GetQuestData formats category remap (99->6), icons, and counters"
	)

	var t0: Array = q_mod.GetQuestLastTime(0)
	var t1: Array = q_mod.GetQuestLastTime(1)
	_check(
		t0.size() == 2 and String(t0[0]) == "Remaining" and int(t0[1]) >= 115 and int(t0[1]) <= 121
		and t1 == ["", 0],
		"quest.GetQuestLastTime computes remaining clock time and handles disabled clock"
	)

	q_mod.Clear()
	_check(q_mod.GetQuestCount() == 0, "quest.Clear restores empty state")


# ---------------------------------------------------------------------------
# 14. skill (37 rows)
# ---------------------------------------------------------------------------
func test_skill_parity() -> void:
	var sk_mod: Variant = _mod("res://modules/skill.gd")
	var sk_cls: Variant = _mod("res://engine/userinterface/c_python_skill.gd")
	var pl_mod: Variant = _mod("res://modules/player.gd")
	var pl_cls: Variant = _mod("res://engine/userinterface/c_python_player.gd")
	var sk: Variant = sk_cls.Instance()

	# Constants (10 constants)
	_check(
		sk_mod.SKILL_TYPE_NONE == 0
		and sk_mod.SKILL_TYPE_ACTIVE == 1
		and sk_mod.SKILL_TYPE_SUPPORT == 2
		and sk_mod.SKILL_TYPE_GUILD == 3
		and sk_mod.SKILL_TYPE_HORSE == 4
		and sk_mod.SKILL_TYPE_MAX_NUM == 5
		and sk_mod.SKILL_GRADE_COUNT == 3
		and sk_mod.SKILL_GRADE_STEP_COUNT == 20
		and sk_mod.SKILL_GRADEGAP == 25
		and sk_mod.SKILL_EFFECT_COUNT == 4,
		"skill.constants match Reference client"
	)

	# ClearSkillData, SetPathName, RegisterSkill
	sk_mod.ClearSkillData()
	_check(sk.GetSkillData(1) == null, "skill.ClearSkillData clears loaded skills")

	sk_mod.SetPathName("locale/common/")
	_check(String(sk.GetPathName()) == "locale/common/", "skill.SetPathName updates path prefix")
	sk_mod.RegisterSkill(999, "skilltable.txt")
	sk_mod.RegisterSkill(998, "nonexistent_skill_xyz.msk")
	_check(
		sk.GetSkillData(999) != null and sk.GetSkillData(998) == null,
		"skill.RegisterSkill registers existing VFS file and rejects missing file"
	)
	sk_mod.ClearSkillData()

	# Load real converted skilldesc/ro.txt & SkillTable.txt from VFS
	_check(bool(sk.RegisterSkillDesc("locale/skilldesc/ro.txt")), "CPythonSkill loads real skilldesc/ro.txt")
	_check(bool(sk.RegisterSkillTable("locale/common/SkillTable.txt")), "CPythonSkill loads real SkillTable.txt")

	# Three-Way Cut (skill 1), Aura of the Sword (skill 4), Spirit of Flame (skill 78), Combo (skill 122)
	var name1: String = String(sk_mod.GetSkillName(1))
	_check(
		name1 == "Incizie Tripla"
		and not String(sk_mod.GetSkillName(1, 0)).is_empty()
		and not String(sk_mod.GetSkillName(1, 1)).is_empty()
		and not String(sk_mod.GetSkillName(1, 2)).is_empty(),
		"skill.GetSkillName resolves base and grade names for skill 1"
	)
	_check(not String(sk_mod.GetSkillDescription(1)).is_empty(), "skill.GetSkillDescription non-empty for skill 1")
	_check(
		int(sk_mod.GetSkillType(1)) == sk_mod.SKILL_TYPE_ACTIVE
		and int(sk_mod.GetSkillType(122)) == sk_mod.SKILL_TYPE_SUPPORT,
		"skill.GetSkillType distinguishes active vs support skills"
	)

	# Condition descriptions
	var cond_cnt: int = int(sk_mod.GetSkillConditionDescriptionCount(1))
	_check(
		cond_cnt >= 2
		and not String(sk_mod.GetSkillConditionDescription(1, 0)).is_empty()
		and String(sk_mod.GetSkillConditionDescription(1, 99)) == "",
		"skill.GetSkillConditionDescriptionCount & GetSkillConditionDescription"
	)

	# Affect descriptions
	var aff_cnt: int = int(sk_mod.GetSkillAffectDescriptionCount(1))
	_check(
		aff_cnt >= 1 and not String(sk_mod.GetSkillAffectDescription(1, 0, 0.5)).is_empty(),
		"skill.GetSkillAffectDescriptionCount & GetSkillAffectDescription"
	)

	# Formulas: CoolTime, NeedSP, ContinuationSP, Duration
	_check(
		int(sk_mod.GetSkillCoolTime(1, 0.5)) == 12
		and int(sk_mod.GetSkillNeedSP(1, 0.5)) == 90
		and int(sk_mod.GetSkillContinuationSP(78, 0.5)) == 25
		and int(sk_mod.GetDuration(4, 0.5)) == 1498
		and int(sk_mod.GetDuration(1, 0.5)) == 0,
		"skill.GetSkillCoolTime(1)=12, NeedSP(1)=90, ContinuationSP(78)=25, Duration(4)=1498, Duration(1)=0 match exact SkillTable.txt formulas"
	)

	# MaxLevel, LevelUpPoint, LevelLimit
	_check(
		int(sk_mod.GetSkillMaxLevel(1)) == 20
		and int(sk_mod.GetSkillLevelUpPoint(1)) == 1
		and int(sk_mod.GetSkillLevelLimit(1)) == 0,
		"skill.GetSkillMaxLevel(1)=20, LevelUpPoint(1)=1, LevelLimit(1)=0 match exact SkillDesc/SkillTable"
	)

	# The 27-column table's bMaxLevel (column 4, not bLevelStep): combo caps at 2,
	# leadership at 40.
	_check(
		int(sk_mod.GetSkillMaxLevel(122)) == 2
		and int(sk_mod.GetSkillMaxLevel(121)) == 40,
		"skill.GetSkillMaxLevel(122)=2, (121)=40 match SkillTable.txt bMaxLevel"
	)

	# Predicates: IsToggleSkill, IsStandingSkill, CanUseSkill, IsUseHPSkill
	_check(
		int(sk_mod.IsToggleSkill(1)) == 0 and int(sk_mod.IsToggleSkill(4)) == 1
		and int(sk_mod.IsStandingSkill(1)) == 0 and int(sk_mod.IsStandingSkill(4)) == 1
		and int(sk_mod.CanUseSkill(1)) == 1 and int(sk_mod.CanUseSkill(4)) == 1
		and int(sk_mod.IsUseHPSkill(1)) == 0,
		"skill.IsToggleSkill/IsStandingSkill/CanUseSkill/IsUseHPSkill on real skills"
	)

	# Requirements, RequireStat, CanLevelUpSkill, CheckRequirementSueccess, NewAffectData
	_check(
		int(sk_mod.IsSkillRequirement(1)) == 0
		and sk_mod.GetSkillRequirementData(1) == [0, "", 0]
		and int(sk_mod.CheckRequirementSueccess(1)) == 1
		and int(sk_mod.GetSkillRequireStatCount(1)) == 0
		and sk_mod.GetSkillRequireStatData(1, 0) == [0, 0]
		and int(sk_mod.CanLevelUpSkill(1, 5)) == 1
		and int(sk_mod.CanLevelUpSkill(1, 40)) == 0
		and int(sk_mod.CanLevelUpSkill(122, 0)) == 0
		and int(sk_mod.GetNewAffectDataCount(1)) == 0
		and sk_mod.GetNewAffectData(1, 0, 0.5) == ["", 0.0, 0.0],
		"skill requirement/stat/levelup/newAffect baseline checks"
	)

	# Exercise positive branches for IsUseHPSkill, requirements, require stats, and new affect data
	pl_mod.Clear()
	var custom_sd: Variant = sk_cls.SSkillData.new()
	custom_sd.dwSkillIndex = 997
	custom_sd.strName = "TestReqSkill"
	custom_sd.byMaxLevel = 20
	custom_sd.dwSkillAttribute = sk_cls.SKILL_ATTRIBUTE_USE_HP
	custom_sd.isRequirement = true
	custom_sd.strRequireSkillName = name1
	custom_sd.byRequireSkillLevel = 5
	custom_sd.RequireStatDataVector.append({"byPoint": pl_mod.LEVEL, "byLevel": 30})
	custom_sd.AffectDataNewVector.append({"strPointType": "ATT_GRADE", "strPointPoly": "10 + 20 * k"})
	sk.m_SkillDataMap[997] = custom_sd

	pl_mod.SetSkill(0, 1)
	pl_cls.Instance().SetSkillLevel(0, 2)
	pl_mod.SetStatus(pl_mod.LEVEL, 20)
	_check(
		int(sk_mod.IsUseHPSkill(997)) == 1
		and int(sk_mod.IsSkillRequirement(997)) == 1
		and int(sk_mod.CheckRequirementSueccess(997)) == 0
		and sk_mod.GetSkillRequirementData(997) == [1, name1, 5]
		and int(sk_mod.GetSkillRequireStatCount(997)) == 1
		and sk_mod.GetSkillRequireStatData(997, 0) == [pl_mod.LEVEL, 30]
		and int(sk_mod.CanLevelUpSkill(997, 0)) == 0,
		"skill requirement unmet blocks level up and reports requirement/stat data"
	)

	pl_cls.Instance().SetSkillLevel(0, 5)
	pl_mod.SetStatus(pl_mod.LEVEL, 35)
	_check(
		int(sk_mod.IsSkillRequirement(997)) == 0
		and int(sk_mod.CheckRequirementSueccess(997)) == 1
		and int(sk_mod.CanLevelUpSkill(997, 0)) == 1,
		"skill requirement met allows level up"
	)

	var new_aff: Array = sk_mod.GetNewAffectData(997, 0, 0.5)
	_check(
		int(sk_mod.GetNewAffectDataCount(997)) == 1
		and new_aff.size() == 3
		and String(new_aff[0]) == "ATT_GRADE"
		and _approx(float(new_aff[1]), 20.0)
		and _approx(float(new_aff[2]), 20.0),
		"skill.GetNewAffectDataCount & GetNewAffectData evaluate CPoly formula"
	)
	sk.m_SkillDataMap.erase(997)
	pl_mod.Clear()

	# GradeData & Icon images / instances / deletion
	_check(
		not String(sk_mod.GetGradeData(1, 0)).is_empty()
		and not String(sk_mod.GetGradeData(1, 1)).is_empty()
		and not String(sk_mod.GetGradeData(1, 2)).is_empty(),
		"skill.GetGradeData returns grade names for grades 0..2"
	)

	var img_new: Variant = sk_mod.GetIconImageNew(1, 0)
	var inst_new: Variant = sk_mod.GetIconInstanceNew(1, 0)
	_check(
		img_new != null and not (img_new is int)
		and inst_new != null
		and sk_mod.GetIconImageNew(1, 99) == 0,
		"skill.GetIconImageNew & GetIconInstanceNew return valid icon for active skill 1"
	)
	sk_mod.DeleteIconInstance(inst_new)

	var img_sup: Variant = sk_mod.GetIconImage(122)
	var inst_sup: Variant = sk_mod.GetIconInstance(122)
	_check(
		img_sup != null and not (img_sup is int)
		and inst_sup != null
		and sk_mod.GetIconImage(99999) == 0,
		"skill.GetIconImage & GetIconInstance return valid icon for support skill 122"
	)
	sk_mod.DeleteIconInstance(inst_sup)

	# TEST hook preserves loaded data
	sk_mod.TEST()
	_check(String(sk_mod.GetSkillName(1)) == name1, "skill.TEST preserves loaded skill table")

	sk_mod.ClearSkillData()
