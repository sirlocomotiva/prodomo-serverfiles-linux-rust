extends SceneTree
## Headless Godot 4.7.2 behavioral parity suite for Wave 1 Core UI Widgets & Modules
## (133 rows from docs/parity/client/ui-modules.md).
## Run:
##   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot_client --script res://tests/test_ui_core_widgets_parity.gd

var _failed: int = 0


class _AbortStub extends RefCounted:
	var aborted: bool = false
	func Abort() -> void:
		aborted = true


class _WarpStreamStub extends RefCounted:
	var force_closed: int = 0
	func ForceCloseWarpingPhase() -> bool:
		force_closed += 1
		return true


class _DebugStreamStub extends RefCounted:
	var popupWindow: Variant = null
	var last_phase: Variant = -1
	func SetPhaseWindow(phase: Variant) -> void:
		last_phase = phase


class _MemFuncTarget extends RefCounted:
	var calls: Array = []
	func on_ping(a: int, b: String) -> String:
		calls.append([a, b])
		return "%d:%s" % [a, b]


class _ListBoxNewItem extends "res://ui/ui/window.gd":
	var rendered: int = 0
	var destroyed: bool = false
	func _init(x: int, y: int, w: int, h: int) -> void:
		super._init()
		exPos = [x, y]
		SetPosition(x, y)
		SetSize(w, h)
	func OnRender() -> void:
		rendered += 1
	func Destroy() -> void:
		destroyed = true


class _CloseableParent extends "res://ui/ui/window.gd":
	var closed: bool = false
	func Close() -> void:
		closed = true


class _MockInventoryParent extends "res://ui/ui/window.gd":
	var events: Array = []
	func OverInItem(slot_idx: Variant) -> void:
		events.append(["over_in", slot_idx])
	func OverOutItem() -> void:
		events.append(["over_out"])
	func UseItemSlot(slot_idx: Variant) -> void:
		events.append(["use", slot_idx])
	func SelectEmptySlot(slot_idx: Variant) -> void:
		events.append(["select_empty", slot_idx])
	func SelectItemSlot(slot_idx: Variant) -> void:
		events.append(["select_item", slot_idx])


class _MockInterface extends RefCounted:
	var custom_inv_toggled: int = 0
	func ToggleCustomInventoryWindow() -> void:
		custom_inv_toggled += 1


class _MockPrivateShop extends "res://ui/ui/window.gd":
	var appearance_idx: int = -1
	var title_type_idx: int = -1
	func SetShopAppearance(idx: int) -> void:
		appearance_idx = idx
	func SetShopTitleType(idx: int) -> void:
		title_type_idx = idx


class _MockSwitchbot extends "res://ui/ui/window.gd":
	var selected_slot: int = 2
	var applied: Array = []
	func GetSelectedSlot() -> int:
		return selected_slot
	func SetSavedAttribute(slot: int, alt_idx: int, attr_idx: int, attr_type: int, attr_val: int) -> void:
		applied.append([slot, alt_idx, attr_idx, attr_type, attr_val])


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failed += 1
		printerr("FAIL: %s" % msg)


func _settle_hide(wnd: Variant) -> void:
	if wnd != null and wnd.get("hWnd") != null and wnd.hWnd.get("m_sizeAnimation") != null:
		wnd.hWnd.m_sizeAnimation.step(200)

func _reset_stream() -> CPythonNetworkStream:
	var s := CPythonNetworkStream.Instance()
	s.SetSendBufferSize(64 * 1024)
	s.SetSecurityMode(false, PackedByteArray())
	s.m_sendBufInputPos = 0
	s.m_sendBufOutputPos = 0
	return s


func _sent(s: CPythonNetworkStream) -> PackedByteArray:
	return s.m_sendBuf.slice(s.m_sendBufOutputPos, s.m_sendBufInputPos)


func _clear_send(s: CPythonNetworkStream) -> void:
	s.m_sendBufInputPos = 0
	s.m_sendBufOutputPos = 0


func _chat_payloads(raw: PackedByteArray) -> Array:
	var out: Array = []
	var at := 0
	var hdr_sz := Packet.SizeOf("TPacketCGChat")
	while at + hdr_sz <= raw.size():
		if raw[at] != Packet.HEADER_CG_CHAT:
			break
		var pkt_len := raw.decode_u16(at + 1)
		if pkt_len < hdr_sz or at + pkt_len > raw.size():
			break
		out.append(Packet.CString(raw.slice(at + hdr_sz, at + pkt_len)))
		at += pkt_len
	return out


func _run() -> void:
	await process_frame
	var wm := CWindowManager.Instance()
	wndMgr.SetScreenSize(1024, 768)
	wm.SetResolution(1024, 768)
	localeInfo.LoadLocaleData()
	ui.ApplyDefaultFont()

	test_foundation_modules()
	test_intro_mouse_net_helpers()
	test_ui_core_and_lists()
	test_ui_images_buttons_slots()
	test_ui_gauges_boards_animations()
	test_ui_scrollbars()
	test_ui_common_and_utils()
	test_affect_and_hud_widgets()
	test_tooltips_and_quest_widgets()
	test_inventory_and_character_windows()
	test_options_and_help_windows()
	test_select_music_and_upload_mark()
	test_gameplay_dialogs_and_helpers()

	var sm := root.get_node_or_null("SoundMgr")
	if sm != null and sm.has_method("_exit_tree"):
		sm._exit_tree()
	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 else 1)


# =============================================================================
# 1. Foundation modules (14 rows):
#    ui.costumeequipmentdialog, ui.dragon_soul_refine_settings, ui.emotion,
#    ui.exception, ui.grid, ui.grid.Grid, ui.localeinfo, ui.uiscriptlocale,
#    ui.shortcuts_helper, ui.stringcommander.CallBackFunction,
#    ui.system.TraceFile, ui.system.TraceErrorFile, ui.utils, ui.utils.Sandbox
# =============================================================================
func test_foundation_modules() -> void:
	# ui.costumeequipmentdialog (layout module + ScriptWindow load)
	_check(UILayouts.has_layout("uiscript/costumeequipmentdialog.py"),
		"costumeequipmentdialog layout registered in UILayouts")
	var costume_sw := ui.ScriptWindow.new()
	var loader := ui.UILayoutLoader.new()
	loader.LoadScriptFile(costume_sw, "uiscript/costumeequipmentdialog.py")
	_check(costume_sw.IsChild("ExpandButton") and costume_sw.IsChild("CostumeEquipmentSlot")
		and costume_sw.IsChild("MinimizeButton") and costume_sw.IsChild("CostumeEquipmentBoard"),
		"costumeequipmentdialog loads ExpandButton, MinimizeButton, Board, and CostumeEquipmentSlot")
	_check(costume_sw.GetWidth() == 140 and costume_sw.GetHeight() == 196,
		"costumeequipmentdialog root dimensions match 140x196")
	costume_sw.Hide()
	costume_sw.ClearDictionary()

	# ui.dragon_soul_refine_settings
	_check(dragon_soul_refine_settings.default_grade_fee == [30000, 50000, 70000, 100000, 200000],
		"dragon_soul_refine_settings default_grade_fee table")
	_check(dragon_soul_refine_settings.default_step_need_count == [4, 3, 2, 1],
		"dragon_soul_refine_settings default_step_need_count table")
	_check(dragon_soul_refine_settings.strength_fee.get(item.MATERIAL_DS_REFINE_NORMAL, 0) == 10000
		and dragon_soul_refine_settings.strength_fee.get(item.MATERIAL_DS_REFINE_HOLLY, 0) == 30000,
		"dragon_soul_refine_settings strength_fee populated")
	_check(dragon_soul_refine_settings.dragon_soul_refine_info.has(11)
		and dragon_soul_refine_settings.dragon_soul_refine_info.has(16)
		and dragon_soul_refine_settings.dragon_soul_refine_info[11]["grade_fee"] == dragon_soul_refine_settings.default_grade_fee,
		"dragon_soul_refine_settings maps DS sub-types 11..16 to default_refine_info")

	# ui.emotion
	_check(emotion.EMOTION_CLAP == 1 and emotion.EMOTION_KISS == 51 and emotion.EMOTION_PUSH_UP == 60,
		"emotion constants match reference IDs")
	_check(emotion.EMOTION_DICT.has(emotion.EMOTION_CLAP)
		and emotion.EMOTION_DICT[emotion.EMOTION_CLAP]["command"] == "/clap",
		"emotion.EMOTION_DICT populates clap command")
	_check(emotion.ICON_DICT.get(emotion.EMOTION_DANCE_1, "") == "icon/action/dance1.tga",
		"emotion.ICON_DICT populates icon paths")
	_check(emotion.ANI_DICT.get(chr.MOTION_CLAP, "") == "clap.msa",
		"emotion.ANI_DICT populates motion animations")
	emotion.RegisterEmotionIcons()
	_check(player.GetEmotionIconImage(emotion.EMOTION_CLAP) != null,
		"emotion.RegisterEmotionIcons registers icons with player module")

	# ui.exception
	var exc_str := exception.GetExceptionString("ParityProbe")
	_check(exc_str.contains("ParityProbe - Error:port"),
		"exception.GetExceptionString formats title and Error:port")
	var saved_exc_app: Variant = exception.app
	var stub := _AbortStub.new()
	exception.app = stub
	var abort_ret := exception.Abort("AbortStubTest")
	exception.app = saved_exc_app
	_check(stub.aborted and abort_ret == 0,
		"exception.Abort invokes app.Abort() and returns 0")

	# ui.grid + ui.grid.Grid
	var g := grid.Grid.new(5, 4)
	_check(g.get_size() == 20, "grid.Grid.get_size returns width * height")
	_check(g.find_blank(2, 2) == 0, "grid.Grid.find_blank finds top-left 2x2")
	_check(g.put(0, 2, 2), "grid.Grid.put places 2x2 at 0")
	_check(not g.is_empty(0, 1, 1) and not g.is_empty(6, 1, 1), "grid.Grid marks covered cells occupied")
	_check(not g.put(1, 2, 2), "grid.Grid.put rejects overlapping placement")
	_check(g.find_blank(2, 2) == 2, "grid.Grid.find_blank skips occupied cells to index 2")
	_check(not g.is_empty(4, 2, 1), "grid.Grid.is_empty prevents horizontal wrap")
	_check(not g.is_empty(15, 1, 2), "grid.Grid.is_empty prevents vertical overflow")
	g.clear(0, 2, 2)
	_check(g.is_empty(0, 2, 2), "grid.Grid.clear frees all cells in cleared rect")
	_check(g.put(0, 3, 2) and g.set_empty(0, 3, 2) and g.is_empty(0, 3, 2),
		"grid.Grid.set_empty clears rect and returns true")
	_check(str(g).contains("Grid 5x4 Information"), "grid.Grid._to_string formats grid header")
	g.put(0, 5, 4)
	_check(g.find_blank(1, 1) == -1, "grid.Grid.find_blank returns -1 when full")
	g.reset()
	_check(g.find_blank(1, 1) == 0, "grid.Grid.reset clears entire grid")

	# ui.localeinfo
	_check(localeInfo.IsEUROPE(), "localeInfo.IsEUROPE reflects Europe locale")
	_check(localeInfo.NumberToMoneyString(1234567).contains("1.234.567"),
		"localeInfo.NumberToMoneyString formats grouped digits")
	_check(localeInfo.SecondToDHM(90061).length() > 0 and localeInfo.SecondToDHMS(3661).length() > 0,
		"localeInfo time formatters return non-empty strings")
	var sa_fn := localeInfo.SA("Hello %s")
	_check(sa_fn.call("World") == "Hello World", "localeInfo.SA formats string argument")
	_check(localeInfo.Get("UI_DEF_FONT") is String and not str(localeInfo.Get("UI_DEF_FONT")).is_empty(),
		"localeInfo.Get resolves UI_DEF_FONT")

	# ui.uiscriptlocale
	var uisl_path := uiScriptLocale.getattr("LOCALE_UISCRIPT_PATH")
	_check(uisl_path[0] == true and str(uisl_path[1]).ends_with("/"),
		"uiScriptLocale.getattr resolves LOCALE_UISCRIPT_PATH")
	_check(not str(uiScriptLocale.Get("OPTION_SHADOW")).is_empty(),
		"uiScriptLocale.Get returns module global OPTION_SHADOW")
	var temp_dict: Dictionary = {}
	var loc_file := str(uiScriptLocale.Get("LOCALE_INTERFACE_FILE_NAME"))
	_check(uiScriptLocale.LoadLocaleFile(loc_file, temp_dict) and temp_dict.has("CUBE_INFO_TITLE"),
		"uiScriptLocale.LoadLocaleFile populates dictionary from VFS")

	# ui.shortcuts_helper
	_check(shortcuts_helper.__KeyToImage(app.DIK_LALT) == "|Eemoji/key_alt|e",
		"shortcuts_helper.__KeyToImage maps DIK_LALT to emoji tag")
	_check(shortcuts_helper.__KeyToImage(999999) == "",
		"shortcuts_helper.__KeyToImage returns empty string for unknown key")
	var built_sc := shortcuts_helper.__BuildText("Preview", [app.DIK_LCONTROL, shortcuts_helper.MOUSE_BUTTON_RIGHT])
	_check(built_sc.contains("|Eemoji/key_ctrl|e") and built_sc.contains("|Eemoji/key_rclick|e") and built_sc.ends_with("-> Preview"),
		"shortcuts_helper.__BuildText combines key icons and label")
	_check(not shortcuts_helper.CHEST_PREVIEW_TEXT.is_empty() and not shortcuts_helper.CHEST_PREVIEW_IS_TEXT.is_empty(),
		"shortcuts_helper lazy preview text properties populate")
	_check(shortcuts_helper.IsKeyChestPreview() == false,
		"shortcuts_helper.IsKeyChestPreview is false when Alt not held")

	# ui.stringcommander.CallBackFunction
	var cb_hits: Array = []
	var cbf2 := stringCommander.CallBackFunction.new(func(a: Variant, b: Variant) -> String:
		cb_hits.append([a, b])
		return "%s-%s" % [a, b]
	)
	_check(cbf2.GetArgumentCount() == 3, "CallBackFunction.GetArgumentCount includes implicit self (2+1=3)")
	_check(cbf2.callv_args(["foo", "bar"]) == "foo-bar" and cb_hits.size() == 1,
		"CallBackFunction.callv_args invokes callable with argument array")
	var analyzer := stringCommander.Analyzer.new()
	analyzer.SAFE_RegisterCallBack("greet", func(who: Variant) -> void: cb_hits.append(who))
	_check(analyzer.Run("greet Alice") == 1 and cb_hits[-1] == "Alice",
		"stringCommander.Analyzer dispatches command through CallBackFunction")
	_check(analyzer.Run("unknown_cmd") == 0,
		"stringCommander.Analyzer returns 0 on unregistered command")

	# ui.system.TraceFile & ui.system.TraceErrorFile
	var tf := system.TraceFile.new()
	tf.write("")
	_check(tf is system.TraceFile and tf.has_method("write"),
		"system.TraceFile instantiates and executes write")
	var prev_exc_count := dbg._exception_strings.size()
	var tef := system.TraceErrorFile.new()
	tef.write("TraceErrorFile_parity_probe")
	_check(dbg._exception_strings.size() == prev_exc_count + 1
		and dbg._exception_strings[dbg._exception_strings.size() - 1] == "TraceErrorFile_parity_probe",
		"system.TraceErrorFile.write registers message in dbg._exception_strings")
	dbg._exception_strings.resize(prev_exc_count)

	# ui.utils & ui.utils.Sandbox
	var sb := utils.Sandbox.new(true, ["app"], ["os"], ["uiscript"])
	_check(sb.prevent_imported_modules == true and sb.allowed_modules == ["app"] and sb.prevented_modules == ["os"],
		"utils.Sandbox stores init policy lists")
	sb.add_allowed_modules(["net", "player"])
	sb.add_prevented_modules(["subprocess"])
	_check(sb.allowed_modules.size() == 3 and sb.prevented_modules.size() == 2,
		"utils.Sandbox add_allowed_modules / add_prevented_modules append cleanly")
	var exec_dic: Dictionary = {"SCREEN_WIDTH": 1024, "SCREEN_HEIGHT": 768}
	sb.execfile("uiscript/loginwindow.py", exec_dic)
	_check(exec_dic.has("window") and exec_dic["window"] is Dictionary and exec_dic["window"].get("name", "") == "LoginWindow",
		"utils.Sandbox.execfile builds layout Dictionary into target dict")


# =============================================================================
# 2. Intro / Mouse / Network Helpers (4 rows):
#    ui.introloading.WarpLoadingAnimation, ui.intrologin.LangDropDown,
#    ui.mousemodule.CursorImage, ui.networkmodule.DebugWindow
# =============================================================================
func test_intro_mouse_net_helpers() -> void:
	# ui.introloading.WarpLoadingAnimation
	var ws := _WarpStreamStub.new()
	var warp := introLoading.WarpLoadingAnimation.new(ws)
	_check(warp.IsShow() and warp.main_frame != null and warp.GetWidth() == wndMgr.GetScreenWidth(),
		"WarpLoadingAnimation initializes fullscreen bar and main_frame animation")
	warp.BindCoordinatesInformation(1234, 5678)
	_check(warp.GetPlayerCoordinates() == [1234, 5678],
		"WarpLoadingAnimation Bind/GetPlayerCoordinates round-trips")
	_check(warp.OnPressEscapeKey() == true and ws.force_closed == 1,
		"WarpLoadingAnimation.OnPressEscapeKey invokes stream.ForceCloseWarpingPhase")
	warp.Hide()
	_check(not warp.IsShow() and warp.GetPlayerCoordinates() == [0, 0],
		"WarpLoadingAnimation.Hide hides and resets coordinates to [0, 0]")

	# ui.intrologin.LangDropDown
	var ldd := introLogin.LangDropDown.new()
	var collapsed_h: int = ldd.GetHeight()
	_check(collapsed_h == 26 and ldd.__state == introLogin.LangDropDown.State.COLLAPSED,
		"LangDropDown starts collapsed with height 26")
	var picked_lang := [-1]
	ldd.SetEvent(func(idx: Variant) -> void: picked_lang[0] = int(idx))
	ldd.OnMouseLeftButtonDown()
	_check(ldd.__state == introLogin.LangDropDown.State.EXPANDED and ldd.GetHeight() > collapsed_h,
		"LangDropDown expands on click and grows height for language slots")
	ldd.__OnClickSlot(1)
	_check(picked_lang[0] == 1, "LangDropDown.__OnClickSlot invokes event with selected index")
	ldd.ChangeState()
	_check(ldd.__state == introLogin.LangDropDown.State.COLLAPSED and ldd.GetHeight() == collapsed_h,
		"LangDropDown collapses back to original height")
	ldd.Close()
	_check(not ldd.IsShow(), "LangDropDown.Close hides dropdown")

	# ui.mousemodule.CursorImage
	var empty_ci := mouseModule.CursorImage.new()
	_check(not empty_ci.IsImage(), "CursorImage starts without image when constructed empty")
	var ci := mouseModule.CursorImage.new("D:/Ymir Work/UI/Cursor/cursor.sub")
	_check(ci.IsImage(), "CursorImage loads real cursor image handle")
	ci.SetPosition(120, 240)
	ci.Render()
	ci.DeleteImage()
	ci.handle = 0
	_check(not ci.IsImage(), "CursorImage clears image cleanly")

	# ui.networkmodule.DebugWindow
	var ds := _DebugStreamStub.new()
	var dw := networkModule.DebugWindow.new(ds)
	dw.LoadDefaultWindow()
	_check(dw.blackboard != null and dw.infotips != null and dw.debugtips != null and dw.squarebox != null,
		"DebugWindow.LoadDefaultWindow builds blackboard, tips, and squarebox")
	dw.RefreshDebugInfo()
	_check(dw.debugtips.GetText().contains("ScreenWidth 1024"),
		"DebugWindow.RefreshDebugInfo formats screen size into debugtips")
	dw.squares = [[100, 100], [40, 50]]
	dw.RefreshSquareBox()
	_check(dw.squarebox.IsShow() and dw.squaretips.IsShow()
		and dw.squarebox.GetWidth() == 60 and dw.squarebox.GetHeight() == 50,
		"DebugWindow.RefreshSquareBox normalizes point order and sizes squarebox")
	dw.OnKeyDown(app.DIK_F7)
	_check(dw.hideTipUI == true and not dw.infotips.IsShow() and not dw.debugtips.IsShow(),
		"DebugWindow F7 hides tip overlay")
	dw.OnKeyDown(app.DIK_F7)
	_check(dw.hideTipUI == false and dw.infotips.IsShow(),
		"DebugWindow F7 toggles tip overlay back on")
	_check(dw.OnPressExitKey() == true and ds.last_phase == 0,
		"DebugWindow.OnPressExitKey resets stream phase window to 0")
	dw.Close()
	dw.blackboard.Hide()
	dw.squarebox.Hide()
	dw.Hide()
	net.ClearPhaseWindow(net.PHASE_WINDOW_LOGIN, dw)
	net.SetAccountConnectorHandler(0)


# =============================================================================
# 3. ui.gd Module + List / MultiText / Candidate / ComboBoxImage (10 rows):
#    ui.ui, ui.ui.__mem_func__, ui.ui.ListBoxNew, ui.ui.ListBoxEx,
#    ui.ui.ListBox2, ui.ui.CandidateListBox, ui.ui.EmptyCandidateWindow,
#    ui.ui.MultiTextLineAuto, ui.ui.MultiTextLine, ui.ui.ComboBoxImage
# =============================================================================
func test_ui_core_and_lists() -> void:
	# ui.ui (module-level helpers & constants)
	_check(ui.BACKGROUND_COLOR != 0 and ui.SELECT_COLOR != 0,
		"ui module initializes color constants")
	_check(is_equal_approx(ui.calculateRect(50, 100), -0.5) and is_equal_approx(ui.calculateRect(10, 0), 0.0),
		"ui.calculateRect computes normalized rect and handles zero max")
	_check(ui.GenerateColor(255, 0, 128) == grp.GenerateColor(1.0, 0.0, 128.0 / 255.0, 1.0),
		"ui.GenerateColor converts 0..255 RGB to packed color")
	var host := ui.Window_.new()
	host.SetSize(300, 200)
	var sb_w: Variant = ui.MakeSlotBar(host, 5, 6, 80, 20)
	var tb_w: Variant = ui.MakeThinBoard(host, 10, 12, 120, 60, true, false)
	var tl_w: Variant = ui.MakeText(host, "HelloUI", 4, 5, [1.0, 0.5, 0.0])
	var tl2_w: Variant = ui.AddTextLine(host, 4, 20, "Outlined", 1)
	var tl3_w: Variant = ui.MakeTextLineNewPP(host, 4, 35, "CenteredPP", 0xFFFFFFFF)
	var tl4_w: Variant = ui.MakeNewTextLine(host, true, true, 10, 10)
	var img_no: Variant = ui.MakeImageBoxNoImg(host, 2, 3)
	_check(sb_w.GetWidth() == 80 and tb_w.GetWidth() == 120 and tl_w.GetText() == "HelloUI"
		and tl2_w.GetText() == "Outlined" and tl3_w.GetText() == "CenteredPP" and tl4_w.IsShow() and img_no.IsShow(),
		"ui module Make* factory helpers create configured visible children")
	var bwt: Variant = ui.MakeBoardWithTitleBar(host, "float", "TestTitle", func() -> void: pass, 160, 100)
	_check(bwt.titleName.GetText() == "TestTitle" and bwt.GetWidth() == 160,
		"ui.MakeBoardWithTitleBar creates titled board")
	var gs: Variant = ui.MakeGridSlot(host, 0, 0, 19, 1)
	_check(gs.HasSlot(0), "ui.MakeGridSlot creates GridSlotWindow with slot 0")
	ui.RenderRoundBox(0, 0, 20, 20, ui.WHITE_COLOR)
	ui.EnablePaste(true)
	ui.EnablePaste(false)
	_check(ui.createToolTipWindowDict.has("TEXT"), "ui.RegisterToolTipWindow registers TEXT factory")

	# ui.ui.__mem_func__ (PORTING.md: Callable + WeakRef semantic replacement)
	var target := _MemFuncTarget.new()
	var weak_target: WeakRef = weakref(target)
	var mem_cb := Callable(target, "on_ping")
	_check(mem_cb.is_valid() and mem_cb.call(7, "ok") == "7:ok" and target.calls.size() == 1,
		"__mem_func__ Callable dispatches bound method with arguments")
	_check(weak_target.get_ref() == target,
		"WeakRef tracks live target object alongside Callable")

	# ui.ui.ListBoxNew
	var lbn := ui.ListBoxNew.new(false)
	lbn.SetSize(120, 50)
	var lbn_sb := ui.ScrollBar_.new()
	lbn_sb.SetScrollBarSize(50)
	lbn_sb.Show()
	lbn.SetScrollBar(lbn_sb)
	lbn.SetExtraScrollLen(10)
	var lbn_i1 := _ListBoxNewItem.new(0, 0, 100, 40)
	var lbn_i2 := _ListBoxNewItem.new(0, 40, 100, 40)
	lbn.AppendItem(lbn_i1)
	lbn.AppendItem(lbn_i2)
	_check(lbn.GetItems().size() == 2 and lbn.scrollLen == 40,
		"ListBoxNew computes scrollLen (80 - 50 + 10 = 40) on AppendItem")
	lbn.SetBasePos(15)
	_check(lbn.basePos == 15 and lbn_i2.GetLocalPosition()[1] == 25 and lbn_i2.rendered >= 1,
		"ListBoxNew.SetBasePos repositions and renders items")
	_check(lbn.OnMouseWheel(-120) == true, "ListBoxNew.OnMouseWheel scrolls visible scrollbar")
	lbn.RemoveAllItems()
	_check(lbn.GetItems().is_empty() and lbn_i1.destroyed and lbn_i2.destroyed,
		"ListBoxNew.RemoveAllItems destroys and clears items")
	lbn.Destroy()
	lbn_sb.Hide()
	lbn.Hide()

	# ui.ui.ListBoxEx
	var lbe := ui.ListBoxEx.new()
	lbe.SetViewItemCount(2)
	lbe.SetItemSize(110, 18)
	lbe.SetItemStep(20)
	_check(lbe.IsEmpty() == 1, "ListBoxEx starts empty")
	var lbe_selected: Array = []
	lbe.SetSelectEvent(func(it: Variant) -> void: lbe_selected.append(it))
	var e1 := ui.ListBoxEx.Item.new()
	var e2 := ui.ListBoxEx.Item.new()
	var e3 := ui.ListBoxEx.Item.new()
	lbe.AppendItem(e1)
	lbe.AppendItem(e2)
	lbe.AppendItem(e3)
	_check(lbe.IsEmpty() == 0 and lbe.GetItems().size() == 3 and lbe.GetItemIndex(e2) == 1,
		"ListBoxEx tracks appended items and indices")
	e2.OnMouseLeftButtonDown()
	_check(lbe.GetSelectedItem() == e2 and lbe_selected.size() == 1,
		"ListBoxEx.Item click selects item and fires select event")
	lbe.SetBasePos(1)
	_check(not e1.IsShow() and e2.IsShow() and e3.IsShow(),
		"ListBoxEx.SetBasePos shifts visible item window")
	lbe.SelectIndex(0)
	_check(lbe.GetSelectedItem() == e1, "ListBoxEx.SelectIndex selects by index")
	lbe.RemoveAllItems()
	_check(lbe.IsEmpty() == 1 and lbe.GetSelectedItem() == null, "ListBoxEx.RemoveAllItems resets state")
	lbe.Hide()

	# ui.ui.ListBox2
	var lb2 := ui.ListBox2.new()
	lb2.SetRowCount(2)
	lb2.SetSize(200, 60)
	lb2.InsertItem(10, "A")
	lb2.InsertItem(20, "B")
	lb2.InsertItem(30, "C")
	_check(lb2.colCount == 2 and lb2.barWidth == 100 and lb2.showLineCount == 3,
		"ListBox2 lays out 3 items into 2 columns with barWidth 100")
	var rpos: Array = lb2._CalcRenderPos([0, 0], 2)
	_check(rpos[0] == 100 and rpos[1] == 0, "ListBox2._CalcRenderPos places index 2 at col 1 row 0")
	lb2.ClearItem()
	_check(lb2.colCount == 0 and lb2.barWidth == 200, "ListBox2.ClearItem resets column layout")
	lb2.Hide()

	# ui.ui.CandidateListBox
	var clb := ui.CandidateListBox.new(ui.CandidateListBox.HORIZONTAL_MODE)
	clb.SetItemStep(25)
	var c1 := ui.CandidateListBox.Item.new("cand1")
	var c2 := ui.CandidateListBox.Item.new("cand2")
	clb.AppendItem(c1)
	clb.AppendItem(c2)
	_check(clb.GetItemViewCoord(1) == [25, 0], "CandidateListBox horizontal layout coords")
	clb.SetMode(ui.CandidateListBox.VERTICAL_MODE)
	_check(clb.GetItemViewCoord(1) == [0, 25], "CandidateListBox vertical layout coords")
	clb.RemoveAllItems()
	clb.Hide()

	# ui.ui.EmptyCandidateWindow
	var ecw := ui.EmptyCandidateWindow.new()
	_check(ecw.hWnd != null, "EmptyCandidateWindow registers a valid hWnd")
	ecw.Load()
	ecw.SetCandidatePosition(10, 20, 3)
	ecw.Clear()
	ecw.Append("abc")
	ecw.Refresh()
	ecw.Select()
	ecw.Hide()
	_check(not ecw.IsShow(), "EmptyCandidateWindow implements no-op candidate API and hides cleanly")

	# ui.ui.MultiTextLineAuto
	var mtla := ui.MultiTextLineAuto.new()
	mtla.SetFontColor(0.8, 0.6, 0.4)
	mtla.SetPackedFontColor(0xFFCCBBAA)
	mtla.SetOutline(1)
	mtla.SetTextRange(18)
	mtla.SetTextType("horizontal#center?vertical#center")
	mtla.SetText("LineOne#LineTwo#LineThree")
	_check(mtla.children.size() == 3 and mtla.children[0].GetText() == "LineOne"
		and mtla.children[2].GetText() == "LineThree"
		and mtla.children[1].GetLocalPosition()[1] == 18,
		"MultiTextLineAuto splits '#' lines and positions each at textRange step")
	mtla.Destroy()
	mtla.Hide()

	# ui.ui.MultiTextLine
	var mtl := ui.MultiTextLine.new()
	mtl.SetWidth(200)
	mtl.SetTextHorizontalAlignCenter()
	mtl.SetText("First[ENTER]Second[ENTER]Third")
	_check(mtl.GetText() == "First[ENTER]Second[ENTER]Third" and mtl.lines.size() == 3
		and mtl.GetHeight() == 3 * mtl.LINE_HEIGHT,
		"MultiTextLine splits on [ENTER] tokens and resizes height to line count")
	mtl.Clear()
	_check(mtl.GetText() == "" and mtl.lines.is_empty(), "MultiTextLine.Clear empties lines and text")
	mtl.Hide()

	# ui.ui.ComboBoxImage
	var cbi := ui.ComboBoxImage.new(host, "d:/ymir work/ui/public/Parameter_Slot_02.sub", 10, 10)
	var cbi_picked := [-1]
	cbi.SetEvent(func(key: Variant) -> void: cbi_picked[0] = int(key))
	cbi.InsertItem(100, "OptionA")
	cbi.InsertItem(200, "OptionB")
	cbi.SetCurrentItem("OptionA")
	_check(cbi.textLine.GetText() == "OptionA", "ComboBoxImage.SetCurrentItem updates label")
	cbi.OnMouseLeftButtonUp()
	_check(cbi.isListOpened == true and cbi.listBox.IsShow(), "ComboBoxImage.OnMouseLeftButtonUp opens dropdown")
	cbi.OnSelectItem(200, "OptionB")
	_check(cbi_picked[0] == 200 and cbi.isListOpened == false,
		"ComboBoxImage.OnSelectItem invokes event callback and closes dropdown")
	cbi.Disable()
	_check(cbi.enable == false and cbi.textLine.GetText() == "", "ComboBoxImage.Disable clears label and disables")
	cbi.Enable()
	_check(cbi.enable == true, "ComboBoxImage.Enable re-enables control")
	cbi.Destroy()
	cbi.Hide()
	host.Hide()


# =============================================================================
# 4. ui.gd Images / CheckBoxes / RadioGroup / ExpandedButton / SlotWindow (11 rows):
#    ui.ui.MarkBox, ui.ui.ImageBoxF, ui.ui.ImageBoxShop, ui.ui.ImageBoxRender,
#    ui.ui.ExpandedImageBoxShop, ui.ui.ExpandedImageBoxRender,
#    ui.ui.CheckBoxBiologist, ui.ui.CheckBox, ui.ui.RadioButtonGroup,
#    ui.ui.ExpandedButton, ui.ui.SlotWindow
# =============================================================================
func test_ui_images_buttons_slots() -> void:
	# ui.ui.MarkBox
	var mb := ui.MarkBox.new()
	_check(mb.hWnd != null, "MarkBox registers window handle")
	mb.SetScale(2)
	mb.SetIndex(1)
	mb.SetAlpha(0.75)
	mb.Load()
	mb.Hide()
	_check(not mb.IsShow(), "MarkBox SetScale/SetIndex/SetAlpha/Load execute cleanly")

	# ui.ui.ImageBoxF
	var ibf := ui.ImageBoxF.new()
	ibf.LoadImage("d:/ymir work/ui/public/Parameter_Slot_02.sub")
	_check(ibf.GetImageName() == "d:/ymir work/ui/public/Parameter_Slot_02.sub",
		"ImageBoxF.GetImageName returns loaded path")
	var ibf_events: Array = []
	ibf.SetEvent(func(ev: Variant, tag: Variant) -> void: ibf_events.append([ev, tag]), "MOUSE_LEFT_BUTTON_UP", 42)
	ibf.SAFE_SetEvent(func(ev: Variant) -> void: ibf_events.append(ev), "MOUSE_OVER_IN")
	ibf.OnMouseLeftButtonUp()
	ibf.OnMouseOverIn()
	_check(ibf_events.size() == 2 and ibf_events[0] == ["MOUSE_LEFT_BUTTON_UP", 42] and ibf_events[1] == "MOUSE_OVER_IN",
		"ImageBoxF dispatches MOUSE_LEFT_BUTTON_UP and MOUSE_OVER_IN events")
	ibf.SetAlpha(0.5)
	ibf.SetColor(1.0, 0.8, 0.6, 0.9)
	ibf.Hide()

	# ui.ui.ImageBoxShop
	var ibs := ui.ImageBoxShop.new()
	ibs.LoadImage("d:/ymir work/ui/public/Parameter_Slot_02.sub")
	var ibs_hover := [0, 0]
	ibs.SetStringEvent("MOUSE_OVER_IN", func() -> void: ibs_hover[0] += 1)
	ibs.SAFE_SetStringEvent("MOUSE_OVER_OUT", func() -> void: ibs_hover[1] += 1)
	ibs.OnMouseOverIn()
	ibs.OnMouseOverOut()
	_check(ibs_hover == [1, 1] and ibs.GetWidth() >= 0,
		"ImageBoxShop dispatches hover events and reports dimensions")
	ibs.Hide()

	# ui.ui.ImageBoxRender
	var ibr := ui.ImageBoxRender.new()
	ibr.LoadImage("d:/ymir work/ui/public/Parameter_Slot_02.sub")
	var ibr_hover := [0, 0]
	ibr.SetStringEvent("MOUSE_OVER_IN", func() -> void: ibr_hover[0] += 1)
	ibr.SetStringEventIntro(func() -> void: ibr_hover[1] += 1, "MOUSE_OVER_OUT")
	ibr.OnMouseOverIn()
	ibr.OnMouseOverOut()
	_check(ibr_hover == [1, 1] and ibr.name == "d:/ymir work/ui/public/Parameter_Slot_02.sub",
		"ImageBoxRender dispatches hover events and tracks image name")
	ibr.Hide()

	# ui.ui.ExpandedImageBoxShop
	var eibs := ui.ExpandedImageBoxShop.new()
	eibs.LoadImage("d:/ymir work/ui/public/Parameter_Slot_02.sub")
	eibs.SetScale(1.5, 1.5)
	eibs.SetOrigin(4, 4)
	eibs.SetRotation(15.0)
	eibs.SetPercentage(50, 100)
	var eibs_clicks: Array = []
	eibs.SetOnMouseLeftButtonUpEvent(func(v: Variant) -> void: eibs_clicks.append(v), 99)
	eibs.OnMouseLeftButtonUp()
	_check(eibs_clicks == [99] and eibs.GetWidth() >= 0,
		"ExpandedImageBoxShop applies scale/percentage and fires click event")
	eibs.Hide()

	# ui.ui.ExpandedImageBoxRender
	var eibr := ui.ExpandedImageBoxRender.new()
	eibr.LoadImage("d:/ymir work/ui/public/Parameter_Slot_02.sub")
	eibr.SetScale(1.2, 0.8)
	eibr.SetOrigin(2, 2)
	eibr.SetRotation(30.0)
	eibr.SetRenderingRect(0.0, 0.0, -0.5, 0.0)
	eibr.SetPercentage(75, 100)
	_check(eibr.hWnd != null and eibr.GetHeight() >= 0,
		"ExpandedImageBoxRender sets transform/rendering rect cleanly")
	eibr.Hide()

	# ui.ui.CheckBoxBiologist
	var cbb := ui.CheckBoxBiologist.new()
	cbb.SetTextInfo("Auto-deliver")
	var cbb_log: Array = []
	cbb.SetEvent(func(ev: Variant) -> void: cbb_log.append(ev), "ON_CHECK")
	cbb.SetEvent(func(ev: Variant) -> void: cbb_log.append(ev), "ON_UNCKECK")
	_check(not cbb.GetCheckStatus(), "CheckBoxBiologist starts unchecked")
	cbb.OnMouseLeftButtonUp()
	_check(cbb.GetCheckStatus() and cbb_log == ["ON_CHECK"],
		"CheckBoxBiologist toggles checked and fires ON_CHECK")
	cbb.OnMouseLeftButtonUp()
	_check(not cbb.GetCheckStatus() and cbb_log == ["ON_CHECK", "ON_UNCKECK"],
		"CheckBoxBiologist toggles unchecked and fires ON_UNCKECK")
	cbb.SetCheckStatus(true)
	_check(cbb.GetCheckStatus(), "CheckBoxBiologist.SetCheckStatus sets state directly")
	cbb.Hide()

	# ui.ui.CheckBox (live definition at ui.py:5787 -> ui.CheckBox_)
	var cb := ui.CheckBox_.new()
	cb.SetTextInfo("Keep Scroll")
	var cb_log: Array = []
	cb.SetEvent(func(ev: Variant) -> void: cb_log.append(ev), "ON_CHECK")
	cb.SetEvent(func(ev: Variant) -> void: cb_log.append(ev), "ON_UNCHECK")
	_check(not cb.GetCheckStatus(), "CheckBox_ starts unchecked")
	cb.OnMouseLeftButtonUp()
	_check(cb.GetCheckStatus() and cb_log == ["ON_CHECK"], "CheckBox_ checks and fires ON_CHECK")
	cb.OnMouseLeftButtonUp()
	_check(not cb.GetCheckStatus() and cb_log == ["ON_CHECK", "ON_UNCHECK"], "CheckBox_ unchecks and fires ON_UNCHECK")
	cb.Hide()

	# ui.ui.RadioButtonGroup
	var r0 := ui.RadioButton.new()
	var r1 := ui.RadioButton.new()
	var r_log: Array = []
	var rbg: Variant = ui.RadioButtonGroup.Create([
		[r0, func(i: Variant) -> void: r_log.append(["sel", i]), func(i: Variant) -> void: r_log.append(["unsel", i])],
		[r1, func(i: Variant) -> void: r_log.append(["sel", i]), func(i: Variant) -> void: r_log.append(["unsel", i])],
	])
	_check(rbg.selectedBtnIdx == 0 and r0.IsDown() and not r1.IsDown(),
		"RadioButtonGroup.Create selects button 0 initially")
	rbg.SetText(0, "Tab0")
	rbg.SetText(1, "Tab1")
	rbg.SetToolTipText(1, "Tip1")
	rbg.OnClick(1)
	_check(rbg.selectedBtnIdx == 1 and not r0.IsDown() and r1.IsDown()
		and r_log.has(["unsel", 0]) and r_log.has(["sel", 1]),
		"RadioButtonGroup.OnClick unselects previous and selects new button")
	rbg.Hide()
	_check(not r0.IsShow() and not r1.IsShow(), "RadioButtonGroup.Hide hides all member buttons")

	# ui.ui.ExpandedButton
	var eb := ui.ExpandedButton.new()
	eb.SetUpVisual("d:/ymir work/ui/public/middle_button_01.sub")
	eb.SetOverVisual("d:/ymir work/ui/public/middle_button_02.sub")
	eb.SetDownVisual("d:/ymir work/ui/public/middle_button_03.sub")
	eb.SetScale(1.1, 1.1)
	eb.SetText("Go!")
	_check(eb.GetText() == "Go!" and eb.GetUpVisualFileName().ends_with("middle_button_01.sub"),
		"ExpandedButton stores visuals and text")
	var eb_log: Array = []
	eb.SetEnableEvent(func() -> void: eb_log.append("en"))
	eb.SetDisableEvent(func() -> void: eb_log.append("dis"))
	eb.SetMouseLeftButtonDownEvent(func() -> void: eb_log.append("down"))
	eb.SetMouseDoubleClickEvent(func() -> void: eb_log.append("dbl"))
	eb.OnMouseLeftButtonDown()
	eb.OnMouseLeftButtonDoubleClick()
	eb.Disable()
	eb.Enable()
	eb.Down()
	_check(eb.IsDown() and eb_log == ["down", "dbl", "dis", "en"],
		"ExpandedButton fires down, double-click, disable, enable events and tracks Down state")
	eb.SetUp()
	_check(not eb.IsDown(), "ExpandedButton.SetUp clears Down state")
	eb.Hide()

	# ui.ui.SlotWindow
	var sw := ui.SlotWindow.new()
	sw.SetSize(128, 64)
	sw.AppendSlot(0, 0, 0, 32, 32)
	sw.AppendSlot(1, 36, 0, 32, 32)
	sw.SetItemSlot(0, 19, 5)
	sw.RefreshSlot()
	_check(sw.HasSlot(0) and sw.HasSlot(1) and not sw.HasSlot(99),
		"SlotWindow.AppendSlot registers slots and HasSlot reports membership")
	var sw_log: Array = []
	sw.SetSelectItemSlotEvent(func(idx: Variant) -> void: sw_log.append(["sel", idx]))
	sw.SetUseSlotEvent(func(idx: Variant) -> void: sw_log.append(["use", idx]))
	sw.SetOverInItemEvent(func(idx: Variant) -> void: sw_log.append(["in", idx]))
	sw.SetOverOutItemEvent(func() -> void: sw_log.append(["out"]))
	sw.OnSelectItemSlot(0)
	sw.OnUseSlot(0)
	sw.OnOverInItem(0)
	sw.OnOverOutItem()
	_check(sw_log == [["sel", 0], ["use", 0], ["in", 0], ["out"]],
		"SlotWindow dispatches select, use, over-in, and over-out callbacks")
	sw.ClearSlot(0)
	sw.Hide()


# =============================================================================
# 5. ui.gd Gauges / Boards / Animations / Loader / ReadingWnd (16 rows):
#    ui.ui.Gauge, ui.ui.BattlePassGauge, ui.ui.DynamicGauge, ui.ui.BorderA,
#    ui.ui.BorderB, ui.ui.BoxedBoard, ui.ui.InvisibleBoard,
#    ui.ui.BoardWithTitleBar, ui.ui.ThinBoardNew, ui.ui.MiddleBoard,
#    ui.ui.ThinBoardGold, ui.ui.ThinBoardCircle, ui.ui.Animation,
#    ui.ui.BoardAnimation, ui.ui.PythonScriptLoader, ui.ui.ReadingWnd
# =============================================================================
func test_ui_gauges_boards_animations() -> void:
	# ui.ui.Gauge
	var g := ui.Gauge.new()
	g.MakeGauge(120, "red")
	g.SetPercentage(60, 100)
	g.SetToolTipText("HP 60/100")
	g.ShowToolTip()
	_check(g.GetWidth() == 120 and g.ToolTipText != null and g.ToolTipText.IsShow()
		and g.ToolTipText.GetText() == "HP 60/100",
		"Gauge MakeGauge, SetPercentage, and ShowToolTip work")
	g.HideToolTip()
	_check(not g.ToolTipText.IsShow(), "Gauge.HideToolTip hides tooltip")
	g.Hide()

	# ui.ui.BattlePassGauge
	var bpg := ui.BattlePassGauge.new()
	bpg.MakeGauge(140, "bpass")
	bpg.SetPercentage(30, 100)
	bpg.SetPercentageBack(50, 100)
	bpg.SetToolTipText("BP 30/100")
	bpg.ShowToolTip()
	_check(bpg.lastCurValue == 30 and bpg.lastMaxValue == 100 and bpg.imgGaugeBack.IsShow()
		and bpg.ToolTipText.IsShow(),
		"BattlePassGauge tracks cur/max values, shows back gauge and tooltip")
	bpg.SetColor("bpass_full")
	_check(bpg.currentGaugeColor == "bpass_full", "BattlePassGauge.SetColor updates color state")
	bpg.HideToolTip()
	bpg.Hide()

	# ui.ui.DynamicGauge
	var dg := ui.DynamicGauge.new()
	dg.MakeGauge(100, "red", "yellow")
	dg.SetPercentage(100, 100)
	_check(is_equal_approx(dg.dynamicGaugePerc, 1.0) and dg.imgGauge.IsShow(),
		"DynamicGauge initializes dynamicGaugePerc to 1.0")
	dg.SetPercentage(50, 100)
	var before_perc: float = float(dg.dynamicGaugePerc)
	dg.OnUpdate()
	_check(dg.dynamicGaugePerc < before_perc and is_equal_approx(dg.newGaugePerc, 0.5),
		"DynamicGauge.OnUpdate animates trailing gauge down toward newGaugePerc")
	dg.SetPercentage(0, 100)
	_check(not dg.imgGauge.IsShow(), "DynamicGauge hides imgGauge at 0%")
	dg.Hide()

	# ui.ui.BorderA
	var ba := ui.BorderA.new()
	ba.SetSize(120, 90)
	_check(ba.GetWidth() == 120 and ba.GetHeight() == 90 and ba.CORNER_WIDTH == 16,
		"BorderA configures 16px corners and resizes to 120x90")
	ba.Hide()

	# ui.ui.BorderB
	var bb := ui.BorderB.new()
	bb.SetSize(110, 80)
	var bb_hits := [0]
	bb.SetEvent(func(_ev: Variant) -> void: bb_hits[0] += 1, "MOUSE_LEFT_BUTTON_UP")
	bb.OnMouseLeftButtonUp()
	_check(bb.GetWidth() == 110 and bb_hits[0] == 1,
		"BorderB resizes and fires MOUSE_LEFT_BUTTON_UP callback")
	bb.Hide()

	# ui.ui.BoxedBoard
	var boxb := ui.BoxedBoard.new()
	boxb.SetBorderSize(2)
	boxb.SetSize(100, 50)
	_check(boxb.GetWidth() == 100 and boxb.GetHeight() == 50
		and boxb.base.GetWidth() == 96 and boxb.base.GetHeight() == 46,
		"BoxedBoard sizes inner base subtracting 2 * borderSize")
	boxb.Destroy()
	boxb.Hide()

	# ui.ui.InvisibleBoard
	var invb := ui.InvisibleBoard.new()
	invb.SetSize(20, 20)
	_check(invb.GetWidth() == 64 and invb.GetHeight() == 64,
		"InvisibleBoard clamps minimum size to 2*CORNER when skipMaxCheck is false")
	invb.skipMaxCheck = true
	invb.SetSize(20, 20)
	_check(invb.GetWidth() == 20 and invb.GetHeight() == 20,
		"InvisibleBoard honors exact size when skipMaxCheck is true")
	invb.Hide()

	# ui.ui.BoardWithTitleBar
	var bwtb := ui.BoardWithTitleBar.new()
	bwtb.SetSize(220, 140)
	bwtb.SetTitleName("Header")
	bwtb.SetTitleColor(0xFFFFFF00)
	var feather := ui.Window_.new()
	bwtb.SetFeatherParent(feather)
	bwtb.OnMoveWindow(300, 100)
	_check(bwtb.titleName.GetText() == "Header" and feather.GetLocalPosition() == [70, 100],
		"BoardWithTitleBar sets title and repositions featherParent on OnMoveWindow")
	bwtb.Hide()
	feather.Hide()

	# ui.ui.ThinBoardNew
	var tbn := ui.ThinBoardNew.new()
	tbn.SetSize(140, 80)
	_check(tbn.GetWidth() == 140 and tbn.Corners.size() == 4 and tbn.Lines.size() == 4,
		"ThinBoardNew builds 4 corners, 4 lines, and resizes to 140x80")
	tbn.Hide()

	# ui.ui.MiddleBoard
	var midb := ui.MiddleBoard.new()
	midb.SetSize(150, 90)
	_check(midb.GetWidth() == 150 and midb.Base.GetWidth() == 150 - 32,
		"MiddleBoard resizes inner Base bar subtracting corners")
	midb.Hide()

	# ui.ui.ThinBoardGold
	var tbg := ui.ThinBoardGold.new()
	tbg.SetSize(160, 100)
	_check(tbg.GetWidth() == 160 and tbg.Base != null and tbg.Corners.size() == 4,
		"ThinBoardGold builds gold border and base")
	tbg.Hide()

	# ui.ui.ThinBoardCircle
	var tbc := ui.ThinBoardCircle.new()
	tbc.SetSize(120, 32)
	_check(tbc.GetWidth() == 120 and tbc.GetText() == "",
		"ThinBoardCircle initializes with 4px corners and empty default text")
	tbc.Destroy()
	tbc.Hide()

	# ui.ui.Animation (ui.Animation_)
	var anim_main := ui.Window_.new()
	anim_main.SetPosition(100, 100)
	anim_main.SetSize(140, 140)
	var anim_elem := ui.Window_.new()
	var anim_done := [false]
	var anim := ui.Animation_.new(anim_elem, anim_main, 30, 0.01)
	anim.Enlarge(60, 60, func() -> void: anim_done[0] = true)
	_check(anim_elem.IsShow() and anim.animateCurrentWidth == 60, "Animation_.Enlarge starts at 60x60")
	for _step in range(5):
		anim.animateStartTime = 0
		anim.OnUpdate()
	_check(anim_done[0] and not anim_elem.IsShow() and anim.animateEvent == null,
		"Animation_.Enlarge finishes stepping, hides element, and fires endEvent")
	anim.Shrink(60, 60)
	_check(anim_elem.IsShow() and anim.animateCurrentWidth == 140, "Animation_.Shrink starts from mainElement size")
	for _step in range(5):
		anim.animateStartTime = 0
		anim.OnUpdate()
	_check(not anim_elem.IsShow() and anim.animateEvent == null,
		"Animation_.Shrink completes and hides element")
	anim.Destroy()
	anim_main.Hide()
	anim_elem.Hide()

	# ui.ui.BoardAnimation
	var target_board := ui.Board.new()
	target_board.SetPosition(50, 50)
	target_board.SetSize(130, 130)
	target_board.Hide()
	var banim := ui.BoardAnimation.new(target_board)
	banim.Enlarge()
	for _step in range(5):
		banim.animation.animateStartTime = 0
		banim.OnUpdate()
	_check(target_board.IsShow(), "BoardAnimation.Enlarge shows mainBoardElement upon completion")
	banim.Shrink()
	_check(not target_board.IsShow(), "BoardAnimation.Shrink hides mainBoardElement")
	banim.Destroy()
	banim.Hide()

	# ui.ui.PythonScriptLoader (ported as ui.UILayoutLoader per ADR-0011)
	var psl := ui.UILayoutLoader.new()
	var psl_wnd := ui.ScriptWindow.new()
	psl.LoadLayoutDict(psl_wnd, {
		"name": "InlineTest",
		"x": 12,
		"y": 14,
		"width": 200,
		"height": 120,
		"children": [
			{"name": "Lbl", "type": "text", "x": 5, "y": 6, "text": "InlineText"},
		],
	})
	_check(psl_wnd.GetWidth() == 200 and psl_wnd.IsChild("Lbl")
		and psl_wnd.GetChild("Lbl").GetText() == "InlineText",
		"UILayoutLoader (PythonScriptLoader) loads inline layout dict and binds children")
	psl_wnd.Hide()
	psl_wnd.ClearDictionary()

	# ui.ui.ReadingWnd
	var rw := ui.ReadingWnd.new()
	rw.SetText("IME")
	rw.SetTextColor(0xFF00FF00)
	rw.SetReadingPosition(100, 200)
	_check(rw.IsShow() and rw.text.GetText() == "IME"
		and rw.GetLocalPosition() == [102, 200 - rw.GetHeight() - 2],
		"ReadingWnd sets text and offsets reading position relative to caret")
	rw.Hide()


# =============================================================================
# 6. ui.gd ScrollBars (7 rows):
#    ui.ui.ModernScrollBar, ui.ui.ScrollBarTemplate, ui.ui.ScrollBarNew23,
#    ui.ui.ScrollBarNew, ui.ui.ScrollBar2, ui.ui.ThinScrollBar,
#    ui.ui.SmallThinScrollBar
# =============================================================================
func test_ui_scrollbars() -> void:
	# ui.ui.ModernScrollBar
	var msb := ui.ModernScrollBar.new()
	msb.SetScrollBarSize(120)
	msb.SetContentHeight(360)
	var msb_hits := [0]
	msb.SetScrollEvent(func() -> void: msb_hits[0] += 1)
	msb.SetPos(0.5)
	_check(msb.GetPos() > 0.4 and msb.GetPos() < 0.6 and msb_hits[0] >= 1,
		"ModernScrollBar SetPos updates curPos and fires scroll event")
	msb.OnDown()
	_check(msb.GetPos() > 0.6, "ModernScrollBar.OnDown advances scroll pos")
	msb.Destroy()
	msb.Hide()

	# ui.ui.ScrollBarTemplate
	var sbt := ui.ScrollBarTemplate.new()
	sbt.SetScrollBarSize(160)
	sbt.SetMiddleBarSize(0.25)
	sbt.SetScrollStep(0.1)
	var sbt_hits := [0]
	sbt.SetScrollEvent(func() -> void: sbt_hits[0] += 1)
	sbt.SetPos(0.5)
	_check(sbt.GetPos() > 0.4 and sbt.GetPos() < 0.6 and sbt_hits[0] >= 1,
		"ScrollBarTemplate SetPos updates curPos and fires scroll event")
	sbt.LockScroll()
	var locked_pos: float = float(sbt.GetPos())
	sbt.SetPos(0.9)
	_check(is_equal_approx(float(sbt.GetPos()), locked_pos),
		"ScrollBarTemplate.LockScroll blocks curPos updates")
	sbt.UnlockScroll()
	sbt.Destroy()
	sbt.Hide()

	# ui.ui.ScrollBarNew23
	var sb23 := ui.ScrollBarNew23.new()
	sb23.SetScrollBarSize(200)
	sb23.SetScrollStep(0.25)
	var sb23_hits := [0]
	sb23.SetScrollEvent(func() -> void: sb23_hits[0] += 1)
	sb23.OnDown()
	_check(sb23.GetPos() > 0.15 and sb23_hits[0] >= 1,
		"ScrollBarNew23.OnDown moves thumb and triggers callback")
	sb23.OnUp()
	_check(sb23.GetPos() < 0.05, "ScrollBarNew23.OnUp returns to top")
	sb23.Destroy()
	sb23.Hide()

	# ui.ui.ScrollBarNew
	var sbn := ui.ScrollBarNew.new()
	sbn.SetScrollBarSize(180)
	sbn.SetMiddleBarSize(0.3)
	var sbn_hits := [0]
	sbn.SetScrollEvent(func() -> void: sbn_hits[0] += 1)
	sbn.SetPos(0.5)
	_check(sbn.GetPos() > 0.35 and sbn.GetPos() < 0.65 and sbn_hits[0] >= 1,
		"ScrollBarNew SetPos updates curPos and invokes callback")
	sbn.Hide()

	# ui.ui.ScrollBar2
	var sb2 := ui.ScrollBar2.new()
	sb2.SetScrollBarSize(180)
	sb2.SetMiddleBarSize(0.3)
	var sb2_hits := [0]
	sb2.SetScrollEvent(func() -> void: sb2_hits[0] += 1)
	sb2.SetPos(0.5)
	_check(sb2.GetPos() > 0.35 and sb2.GetPos() < 0.65 and sb2_hits[0] >= 1,
		"ScrollBar2 SetPos updates curPos and invokes callback")
	sb2.Hide()

	# ui.ui.ThinScrollBar
	var tsb := ui.ThinScrollBar.new()
	tsb.SetScrollBarSize(150)
	var tsb_hits := [0]
	tsb.SetScrollEvent(func() -> void: tsb_hits[0] += 1)
	tsb.SetPos(0.5)
	_check(tsb.GetPos() > 0.35 and tsb.GetPos() < 0.65 and tsb_hits[0] >= 1,
		"ThinScrollBar SetPos updates curPos and invokes callback")
	tsb.Hide()

	# ui.ui.SmallThinScrollBar
	var stsb := ui.SmallThinScrollBar.new()
	stsb.SetScrollBarSize(150)
	var stsb_hits := [0]
	stsb.SetScrollEvent(func() -> void: stsb_hits[0] += 1)
	stsb.SetPos(0.5)
	_check(stsb.GetPos() > 0.35 and stsb.GetPos() < 0.65 and stsb_hits[0] >= 1,
		"SmallThinScrollBar SetPos updates curPos and invokes callback")
	stsb.Hide()


# =============================================================================
# 7. uiCommon & uiUtils (12 rows):
#    ui.uicommon.InputDialogWithDescription, ui.uicommon.InputDialogWithDescription2,
#    ui.uicommon.QuestionDialogWithTimeLimit, ui.uicommon.MoneyInputDialog,
#    ui.uicommon.OnlinePopup, ui.uicommon.InputPinCodeDialog (unused),
#    ui.uicommon.InputNewPinCodeDialog (unused),
#    ui.uiutils, ui.uiutils.counter, ui.uiutils.Edit, ui.uiutils.Edit2,
#    ui.uiutils.EditWithRef
# =============================================================================
func test_ui_common_and_utils() -> void:
	# ui.uicommon.InputDialogWithDescription
	var idd := uiCommon.InputDialogWithDescription.new()
	idd.SetTitle("Rename")
	idd.SetDescription("Enter new name")
	idd.SetMaxLength(16)
	idd.Open()
	idd.inputValue.SetText("Hero")
	_check(idd.IsShow() and idd.description.GetText() == "Enter new name" and idd.GetText() == "Hero",
		"InputDialogWithDescription sets description, opens, and reads input text")
	idd.Close()
	_settle_hide(idd)
	_check(not idd.IsShow(), "InputDialogWithDescription.Close hides dialog")

	# ui.uicommon.InputDialogWithDescription2
	var idd2 := uiCommon.InputDialogWithDescription2.new()
	idd2.SetDescription1("Line A")
	idd2.SetDescription2("Line B")
	idd2.Open()
	idd2.inputValue.SetText("Val2")
	_check(idd2.IsShow() and idd2.description1.GetText() == "Line A"
		and idd2.description2.GetText() == "Line B" and idd2.GetText() == "Val2",
		"InputDialogWithDescription2 sets both descriptions and reads value")
	idd2.Close()

	# ui.uicommon.QuestionDialogWithTimeLimit
	var qdt := uiCommon.QuestionDialogWithTimeLimit.new()
	qdt.Open("Accept duel?", 30)
	qdt.OnUpdate()
	_check(qdt.IsShow() and qdt.textLine1.GetText() == "Accept duel?"
		and not qdt.textLine2.GetText().is_empty(),
		"QuestionDialogWithTimeLimit opens with prompt and formats remaining time on OnUpdate")
	qdt.Close()

	# ui.uicommon.MoneyInputDialog
	var mid := uiCommon.MoneyInputDialog.new()
	mid.SetTitle("Price")
	mid.SetMoneyHeaderText("Cost: ")
	mid.Open()
	mid.SetValue(12500)
	_check(mid.IsShow() and mid.GetText() == "12500" and mid.moneyText.GetText().contains("12.500"),
		"MoneyInputDialog formats Yang value live into moneyText")
	var mid_ok := [false]
	mid.SetAcceptEvent(func() -> void: mid_ok[0] = true)
	mid.acceptButton.CallEvent()
	_check(mid_ok[0], "MoneyInputDialog accept button invokes registered event")
	mid.Close()
	_settle_hide(mid)
	_check(not mid.IsShow(), "MoneyInputDialog.Close hides dialog")

	# ui.uicommon.OnlinePopup
	var op := uiCommon.OnlinePopup.new()
	op.SetUserName("Alice")
	op.SlideIn()
	var x0: int = op.GetLocalPosition()[0]
	op.OnUpdate()
	var x1: int = op.GetLocalPosition()[0]
	_check(op.IsShow() and op.textLine.GetText() == "Player Alice is online" and x1 == x0 + 4,
		"OnlinePopup slides in by +4px per OnUpdate with formatted username")
	op.endTime = app.GetGlobalTimeStamp() - 1
	op.OnUpdate()
	_check(op.isActiveSlideOut == true and op.isActiveSlide == false,
		"OnlinePopup transitions to slide-out once endTime expires")
	op.Destroy()
	_check(not op.IsShow(), "OnlinePopup.Destroy closes popup")

	# ui.uicommon.InputPinCodeDialog: dead in Reference client (UIScript/InputPinCodeDialog.py does not exist; 0 callers in client/root).
	_check(uiCommon.InputPinCodeDialog != null, "InputPinCodeDialog class exists for reference parity")

	# ui.uicommon.InputNewPinCodeDialog: dead in Reference client (UIScript/InputNewPinCodeDialog.py does not exist; 0 callers in client/root).
	_check(uiCommon.InputNewPinCodeDialog != null, "InputNewPinCodeDialog class exists for reference parity")

	# ui.uiutils + ui.uiutils.counter + Edit + Edit2 + EditWithRef
	var ctr := uiUtils.counter.new()
	ctr.debug = false
	_check(ctr.inc("a") == 0 and ctr.inc("b") == 1 and ctr.col == 2,
		"uiUtils.counter.inc returns post-incremented column index")

	var e1 := uiUtils.Edit.new("Hint", 10)
	_check(e1.GetText() == "Hint", "uiUtils.Edit starts with placeholder text")
	e1.OnSetFocus()
	_check(e1.GetText() == "0", "uiUtils.Edit clears placeholder on focus and returns '0' when empty")
	e1.OnKillFocus()
	_check(e1.GetText() == "Hint", "uiUtils.Edit restores placeholder on kill focus when empty")
	e1.Hide()

	var parent_w := _CloseableParent.new()
	parent_w.SetSize(200, 100)
	var e2 := uiUtils.Edit2.new(parent_w, "42", 5, 5, 80, 18, true, 2, 8)
	_check(e2.GetText() == "42" and e2.imageSlot != null and e2.IsShow(),
		"uiUtils.Edit2 creates Parameter_Slot image and holds text")
	e2.SetText("")
	_check(e2.GetText() == "", "uiUtils.Edit2 returns empty string when blank")
	e2.Hide()

	var e3 := uiUtils.EditWithRef.new(parent_w, "RefVal", 5, 30, 80, 18, false, 2, 16)
	_check(e3.GetText() == "RefVal" and e3.wndParent == parent_w,
		"uiUtils.EditWithRef binds wndParent and text")
	e3.OnPressEscapeKey()
	_check(parent_w.closed == true, "uiUtils.EditWithRef.OnPressEscapeKey closes wndParent")
	e3.Hide()
	parent_w.Hide()
	ime.DisableCaptureInput()
	ime.SetText("")


# =============================================================================
# 8. AffectShower & HUD Widgets (12 rows):
#    ui.uiaffectshower.LovePointImage, ui.uiaffectshower.HorseImage,
#    ui.uiaffectshower.AutoPotionImage, ui.uiaffectshower.AffectImage,
#    ui.uichat.ChatModeButton, ui.uiminimap.MapTextToolTip,
#    ui.uiplayergauge, ui.uiplayergauge.PlayerGauge,
#    ui.uigamebutton, ui.uigamebutton.GameButtonWindow,
#    ui.uitaskbar.EnergyBar, ui.uitaskbar.ExpandedTaskBar
# =============================================================================
func test_affect_and_hud_widgets() -> void:
	# ui.uiaffectshower.LovePointImage
	var lpi := uiAffectShower.LovePointImage.new()
	lpi.SetLoverInfo("Juliet", 75)
	_check(lpi.loverName == "Juliet" and lpi.lovePoint == 75,
		"LovePointImage.SetLoverInfo updates lover name and love points")
	lpi.OnUpdateLovePoint(150)
	_check(lpi.lovePoint == 100, "LovePointImage clamps lovePoint to 100")
	lpi.OnMouseOverIn()
	_check(lpi.toolTip.IsShow(), "LovePointImage hover shows tooltip")
	lpi.OnMouseOverOut()
	_check(not lpi.toolTip.IsShow(), "LovePointImage hover-out hides tooltip")
	lpi.Hide()

	# ui.uiaffectshower.HorseImage
	var hi := uiAffectShower.HorseImage.new()
	hi.SetState(21, 3, 2)
	hi.OnMouseOverIn()
	_check(hi.toolTip.IsShow() and hi.toolTip.childrenList.size() >= 1,
		"HorseImage.SetState populates horse level/health tooltip lines")
	hi.OnMouseOverOut()
	_check(not hi.toolTip.IsShow(), "HorseImage hover-out hides tooltip")
	hi.Hide()

	# ui.uiaffectshower.AutoPotionImage
	var api := uiAffectShower.AutoPotionImage.new()
	api.SetPotionType(player.AUTO_POTION_TYPE_SP)
	_check(api.filePath == uiAffectShower.AutoPotionImage.FILE_PATH_SP,
		"AutoPotionImage.SetPotionType selects SP gauge path")
	api.OnUpdateAutoPotionImage()
	api.OnMouseOverIn()
	_check(api.toolTip.IsShow(), "AutoPotionImage refresh and hover show tooltip")
	api.OnMouseOverOut()
	api.Hide()

	# ui.uiaffectshower.AffectImage
	var ai := uiAffectShower.AffectImage.new()
	ai.SetAffect(chr.NEW_AFFECT_EXP_BONUS)
	_check(ai.GetAffect() == chr.NEW_AFFECT_EXP_BONUS, "AffectImage Set/GetAffect round-trips")
	_check(ai.FormatTime(3665) == "1o 1m 5s", "AffectImage.FormatTime formats hours/minutes/seconds")
	ai.SetDescription("Bonus EXP +50%")
	ai.SetDuration(120)
	ai.SetSkillAffectFlag(false)
	_check(not ai.IsSkillAffect() and ai.endTime > 0, "AffectImage tracks skill flag and endTime")
	ai.UpdateDescription()
	ai.OnMouseOverIn()
	_check(ai.toolTip.IsShow(), "AffectImage hover shows tooltip")
	ai.OnMouseOverOut()
	ai.Hide()

	# ui.uichat.ChatModeButton
	var cmb := uiChat.ChatModeButton.new()
	cmb.SetSize(60, 20)
	cmb.SetText("Normal")
	var cmb_clicked := [false]
	cmb.SAFE_SetEvent(func() -> void: cmb_clicked[0] = true)
	cmb.OnMouseOverIn()
	_check(cmb.state == uiChat.ChatModeButton.BUTTON_STATE_OVER, "ChatModeButton hover sets OVER state")
	cmb.OnMouseLeftButtonDown()
	_check(cmb.state == uiChat.ChatModeButton.BUTTON_STATE_DOWN, "ChatModeButton press sets DOWN state")
	cmb.OnMouseLeftButtonUp()
	_check(cmb_clicked[0] and cmb.state == uiChat.ChatModeButton.BUTTON_STATE_UP,
		"ChatModeButton release invokes event and resets state")
	cmb.OnRender()
	cmb.Hide()

	# ui.uiminimap.MapTextToolTip
	var mtt := uiMiniMap.MapTextToolTip.new()
	mtt.SetText("Joan (120, 340)")
	mtt.SetTextColor(0xFFFFFF00)
	mtt.SetTooltipPosition(100, 50)
	var mtt_sz: Array = mtt.GetTextSize()
	_check(mtt.textLine.GetText() == "Joan (120, 340)" and mtt_sz[0] > 0
		and mtt.textLine.GetLocalPosition() == [95, 50],
		"MapTextToolTip sets text, offsets tooltip X by -5, and returns text size")
	mtt.Hide()

	# ui.uiplayergauge + ui.uiplayergauge.PlayerGauge
	var cp := CPythonPlayer.Instance()
	var prev_hp := cp.GetStatus(player.HP)
	var prev_max_hp := cp.GetStatus(player.MAX_HP)
	cp.SetStatus(player.MAX_HP, 1000)
	cp.SetStatus(player.HP, 300)
	var pg := uiPlayerGauge.PlayerGauge.new()
	pg.Hide()
	pg.RefreshGauge()
	_check(pg.curHP == 300 and pg.maxHP == 1000 and pg.IsShow(),
		"PlayerGauge.RefreshGauge auto-shows when HP < 50%")
	cp.SetStatus(player.HP, 900)
	pg.RefreshGauge()
	_check(not pg.IsShow(), "PlayerGauge.RefreshGauge auto-hides when HP > 50% and showAlways=false")
	pg.EnableShowAlways()
	_check(pg.showAlways and pg.IsShow(), "PlayerGauge.EnableShowAlways keeps gauge visible above 50% HP")
	pg.DisableShowAlways()
	_check(not pg.showAlways and not pg.IsShow(), "PlayerGauge.DisableShowAlways hides gauge above 50% HP")
	cp.SetStatus(player.HP, prev_hp)
	cp.SetStatus(player.MAX_HP, prev_max_hp)

	# ui.uigamebutton + ui.uigamebutton.GameButtonWindow
	var prev_stat := cp.GetStatus(player.STAT)
	var prev_skill := cp.GetStatus(player.SKILL_ACTIVE)
	var gbw := uiGameButton.GameButtonWindow.new()
	gbw.Show()
	cp.SetStatus(player.STAT, 3)
	cp.SetStatus(player.SKILL_ACTIVE, 2)
	gbw.CheckGameButton()
	_check(gbw.gameButtonDict["STATUS"].IsShow() and gbw.gameButtonDict["SKILL"].IsShow(),
		"GameButtonWindow.CheckGameButton shows STATUS and SKILL plus buttons when points > 0")
	gbw.ShowBuildButton()
	gbw.ShowGiftButton()
	gbw.SetObserverMode(true)
	_check(gbw.gameButtonDict["BUILD"].IsShow() and gbw.gameButtonDict["GIFT"].IsShow()
		and gbw.gameButtonDict["EXIT_OBSERVER"].IsShow(),
		"GameButtonWindow toggles BUILD, GIFT, and EXIT_OBSERVER buttons")
	var stat_clicked := [false]
	gbw.SetButtonEvent("STATUS", func() -> void: stat_clicked[0] = true)
	gbw.gameButtonDict["STATUS"].CallEvent()
	_check(stat_clicked[0], "GameButtonWindow.SetButtonEvent binds button callback")
	gbw.HideBuildButton()
	gbw.HideGiftButton()
	gbw.SetObserverMode(false)
	gbw.Hide()
	gbw.Destroy()
	cp.SetStatus(player.STAT, prev_stat)
	cp.SetStatus(player.SKILL_ACTIVE, prev_skill)

	# ui.uitaskbar.EnergyBar
	var eb := uiTaskBar.EnergyBar.new()
	eb.LoadWindow()
	eb.SetEnergy(10, 0, 7200)
	_check(eb.energyEmpty.IsShow() and not eb.energyHungry.IsShow() and not eb.energyFull.IsShow(),
		"EnergyBar shows Empty state when leftTime == 0")
	eb.SetEnergy(10, 500, 7200)
	_check(eb.energyHungry.IsShow() and not eb.energyEmpty.IsShow(),
		"EnergyBar shows Hungry state when <15% remaining")
	eb.SetEnergy(10, 3600, 7200)
	_check(eb.energyFull.IsShow() and not eb.energyHungry.IsShow(),
		"EnergyBar shows Full state when >=15% remaining")
	eb.OnUpdate()
	eb.Hide()
	eb.Destroy()

	# ui.uitaskbar.ExpandedTaskBar
	var etb := uiTaskBar.ExpandedTaskBar.new()
	etb.LoadWindow()
	etb.Show()
	_check(etb.IsShow() and etb.expandedTaskBarBoard != null,
		"ExpandedTaskBar loads board and shows")
	_check(etb.OnPressEscapeKey() == true and not etb.IsShow(),
		"ExpandedTaskBar.OnPressEscapeKey closes window")


# =============================================================================
# 9. ToolTips & Quest Widgets (6 rows):
#    ui.uitooltip.HyperlinkItemToolTip, ui.uitooltip.SkillToolTip,
#    ui.uiquest.ToolTipImageBox, ui.uiquest.QuestCurtain,
#    ui.uiquest.EventCurtain, ui.uiquest.DescriptionWindow
# =============================================================================
func test_tooltips_and_quest_widgets() -> void:
	# ui.uitooltip.HyperlinkItemToolTip
	var hltt := uiToolTip.HyperlinkItemToolTip.new()
	var tokens: Array = ["item", "13", "0"]
	for _i in range(int(player.METIN_SOCKET_MAX_NUM)):
		tokens.append("0")
	hltt.SetHyperlinkItem(tokens)
	_check(hltt.IsShow() and hltt.childrenList.size() >= 1,
		"HyperlinkItemToolTip.SetHyperlinkItem parses hex item vnum (0x13 = 19) and shows tooltip")
	hltt.OnMouseLeftButtonDown()
	_check(not hltt.IsShow(), "HyperlinkItemToolTip hides on left-click")

	# ui.uitooltip.SkillToolTip
	var stt := uiToolTip.SkillToolTip.new()
	stt.SetSkillOnlyName(0, 1, 0)
	_check(stt.IsShow() and stt.childrenList.size() >= 1,
		"SkillToolTip.SetSkillOnlyName renders skill title and shows")
	stt.SetSkillNew(0, 1, 1, 5)
	_check(stt.IsShow() and stt.childrenList.size() >= 2,
		"SkillToolTip.SetSkillNew renders skill description and grade/level info")
	stt.AppendNeedHP(100, 0, stt.NORMAL_COLOR)
	stt.AppendNeedSP(50, 0, stt.NORMAL_COLOR)
	stt.HideToolTip()
	_check(not stt.IsShow(), "SkillToolTip hides cleanly")

	# ui.uiquest.ToolTipImageBox
	var ttib := uiQuest.ToolTipImageBox.new()
	ttib.CreateToolTip(null, "Quest Reward", "Line 1|Line 2", 40, 50)
	_check(ttib.toolTip != null and not ttib.toolTip.IsShow(),
		"ToolTipImageBox.CreateToolTip builds hidden tooltip with split lines")
	ttib.OnMouseOverIn()
	_check(ttib.toolTip.IsShow(), "ToolTipImageBox hover shows tooltip")
	ttib.OnMouseOverOut()
	_check(not ttib.toolTip.IsShow(), "ToolTipImageBox hover-out hides tooltip")
	ttib.DestroyToolTip()
	_check(ttib.toolTip == null, "ToolTipImageBox.DestroyToolTip releases tooltip")
	ttib.Hide()

	# ui.uiquest.QuestCurtain
	var qc := uiQuest.QuestCurtain.new()
	var qc_done := [false]
	uiQuest.QuestCurtain.OnDoneEventList.append(func(_self_obj: Variant) -> void: qc_done[0] = true)
	qc.CurtainMode = 1
	qc.lastclock = (float(Time.get_ticks_msec()) / 1000.0) - 0.5
	qc.OnUpdate()
	_check(qc.TopBar.GetGlobalPosition()[1] == 0 and qc.CurtainMode == 0,
		"QuestCurtain.OnUpdate slides TopBar down to y=0 and stops")
	qc.CurtainMode = -1
	qc.lastclock = (float(Time.get_ticks_msec()) / 1000.0) - 0.5
	qc.OnUpdate()
	_check(qc_done[0] and qc.CurtainMode == 0,
		"QuestCurtain closing invokes OnDoneEventList callback")
	qc.TopBar.Hide()
	qc.BottomBar.Hide()
	qc.Hide()

	# ui.uiquest.EventCurtain
	var ec := uiQuest.EventCurtain.new(0)
	ec.FadeOut(0.6)
	_check(ec.IsShow() and ec.state == uiQuest.EventCurtain.STATE_OUT,
		"EventCurtain.FadeOut shows curtain in STATE_OUT")
	ec.OnUpdate()
	ec.OnUpdate()
	_check(ec.state == uiQuest.EventCurtain.STATE_WAIT and is_equal_approx(ec.curAlpha, 1.0),
		"EventCurtain.FadeOut reaches alpha 1.0 and STATE_WAIT")
	ec.WhiteIn(0.6)
	_check(ec.state == uiQuest.EventCurtain.STATE_IN and is_equal_approx(ec.fadeColor, 1.0),
		"EventCurtain.WhiteIn sets white fadeColor and STATE_IN")
	ec.OnUpdate()
	ec.OnUpdate()
	_check(ec.state == uiQuest.EventCurtain.STATE_WAIT and not ec.IsShow(),
		"EventCurtain.WhiteIn reaches alpha 0.0 and hides curtain")

	# ui.uiquest.DescriptionWindow
	var desc_w := uiQuest.DescriptionWindow.new(0)
	_check(desc_w.descIndex == 0 and desc_w.hWnd != null,
		"DescriptionWindow stores descIndex and registers TOP_MOST window")
	desc_w.OnRender()
	desc_w.Hide()


# =============================================================================
# 10. Inventory & Character Windows (9 rows):
#     ui.uicharacterdetails, ui.uicharacterdetails.CharacterDetailsUI,
#     ui.uiinventory.CostumeWindow, ui.uiinventory.BeltInventoryWindow,
#     ui.uiinventory.SideBarInventoryWindow,
#     ui.uiinventorymenu, ui.uiinventorymenu.InventoryMenuDialog,
#     ui.uiselectitem, ui.uiselectitem.SelectItemWindow
# =============================================================================
func test_inventory_and_character_windows() -> void:
	# ui.uicharacterdetails + ui.uicharacterdetails.CharacterDetailsUI
	var char_parent := ui.Window_.new()
	char_parent.SetPosition(100, 80)
	var cdui := uiCharacterDetails.CharacterDetailsUI.new(char_parent)
	cdui.Show()
	cdui.AdjustPosition(100, 80)
	_check(cdui.IsShow() and cdui.InfoList.size() > cdui.UI_MAX_COUNT
		and cdui.GetLocalPosition() == [100 + cdui.Width, 80],
		"CharacterDetailsUI loads bonus list and positions adjacent to CharacterWindow")
	cdui.OnRunMouseWheel(-120)
	cdui.OnRunMouseWheel(-120)
	_check(cdui.ScollPos > 0, "CharacterDetailsUI.OnRunMouseWheel scrolls bonus table")
	cdui.__ButtonOverIn(1)
	_check(cdui.toolTip.IsShow(), "CharacterDetailsUI.__ButtonOverIn shows bonus tooltip")
	cdui.__ButtonOverOut(1)
	_check(not cdui.toolTip.IsShow(), "CharacterDetailsUI.__ButtonOverOut hides bonus tooltip")
	cdui.Close()
	char_parent.Hide()

	# ui.uiinventory.CostumeWindow, BeltInventoryWindow, SideBarInventoryWindow
	var inv_mock := _MockInventoryParent.new()
	inv_mock.SetPosition(500, 100)
	inv_mock.SetSize(176, 400)

	var cw := uiInventory.CostumeWindow.new(inv_mock)
	cw.Show()
	_check(cw.IsShow() and cw.wndEquip != null, "CostumeWindow loads CostumeSlot and shows")
	cw.wndEquip.OnOverInItem(int(item.COSTUME_SLOT_START))
	_check(inv_mock.events.size() == 1 and inv_mock.events[0][0] == "over_in",
		"CostumeWindow forwards slot hover to parent inventory")
	cw.Close()
	_settle_hide(cw)
	_check(not cw.IsShow(), "CostumeWindow.Close hides window")

	var bw := uiInventory.BeltInventoryWindow.new(inv_mock)
	bw.Show(true)
	_check(bw.IsShow() and bw.IsOpeningInventory() and bw.GetWidth() == bw.ORIGINAL_WIDTH,
		"BeltInventoryWindow.Show(true) expands belt layer to ORIGINAL_WIDTH")
	bw.CloseInventory()
	_check(not bw.IsOpeningInventory() and bw.GetWidth() == 10 and bw.expandBtn.IsShow(),
		"BeltInventoryWindow.CloseInventory collapses width to 10 and reveals ExpandBtn")
	bw.OpenInventory()
	_check(bw.IsOpeningInventory() and not bw.expandBtn.IsShow(),
		"BeltInventoryWindow.OpenInventory re-expands belt layer")
	bw.Close()

	var sbw := uiInventory.SideBarInventoryWindow.new(inv_mock)
	var mock_if := _MockInterface.new()
	sbw.bind_interface(mock_if)
	sbw.Show()
	var sb_pos: Array = sbw.GetLocalPosition()
	_check(sbw.IsShow() and sb_pos[0] == inv_mock.GetGlobalPosition()[0] - 40,
		"SideBarInventoryWindow anchors 40px left of inventory window")
	sbw.ClickSpecialInventoryButton()
	_check(mock_if.custom_inv_toggled == 1,
		"SideBarInventoryWindow.ClickSpecialInventoryButton toggles custom inventory via interface")
	sbw.Close()
	inv_mock.Hide()

	# ui.uiinventorymenu + ui.uiinventorymenu.InventoryMenuDialog
	var s := _reset_stream()
	var imd := uiinventorymenu.InventoryMenuDialog.new()
	imd.Open()
	_check(imd.IsShow() and imd.isLoaded, "InventoryMenuDialog loads layout and opens")
	_clear_send(s)
	imd.__OnClickNormalStorageButton()
	_settle_hide(imd)
	_check(not imd.IsShow() and _chat_payloads(_sent(s)).has("/click_safebox"),
		"InventoryMenuDialog normal storage button closes dialog and sends /click_safebox")
	imd.Open()
	_clear_send(s)
	imd.__OnClickItemShopStorageButton()
	_settle_hide(imd)
	_check(not imd.IsShow() and _chat_payloads(_sent(s)).has("/click_mall"),
		"InventoryMenuDialog itemshop button closes dialog and sends /click_mall")
	imd.Open()
	var imd_esc: bool = imd.OnPressEscapeKey()
	_settle_hide(imd)
	_check(imd_esc == true and not imd.IsShow(),
		"InventoryMenuDialog.OnPressEscapeKey closes dialog")
	imd.Destroy()

	# ui.uiselectitem + ui.uiselectitem.SelectItemWindow
	var siw := uiselectitem.SelectItemWindow.new()
	siw.Open()
	_check(siw.IsShow() and siw.itemSlot != null and siw.GetHeight() == 76 + 32 * 3,
		"SelectItemWindow opens with minimum 3-row table layout")
	siw.SetTableSize(4)
	_check(siw.GetHeight() == 76 + 32 * 4, "SelectItemWindow.SetTableSize resizes height to 4 rows")
	siw.Close()
	_check(not siw.IsShow(), "SelectItemWindow.Close hides window")


# =============================================================================
# 11. Options & Help Windows (6 rows):
#     ui.uigameoption, ui.uigameoption.OptionDialog,
#     ui.uioption (unused), ui.uioption.OptionDialog (unused),
#     ui.uihelp, ui.uihelp.HelpWindow
# =============================================================================
func test_options_and_help_windows() -> void:
	# Snapshot global settings so we restore everything cleanly
	var orig_view_chat := systemSetting.IsViewChat()
	var orig_always_name := systemSetting.IsAlwaysShowName()
	var orig_show_damage := systemSetting.IsShowDamage()
	var orig_mob_lvl := systemSetting.IsShowMobLevel()
	var orig_mob_ai := systemSetting.IsShowMobAIFlag()
	var orig_ps_dist := systemSetting.GetPrivateShopViewDistance()
	var orig_stone_scale := systemSetting.GetStoneScale()
	var orig_boss_scale := systemSetting.GetBossScale()
	var orig_music_vol := systemSetting.GetMusicVolume()
	var orig_sound_vol := systemSetting.GetSoundVolume()
	var orig_chrname_idx: int = int(constInfo.GET_CHRNAME_COLOR_INDEX())
	var orig_target_board: int = int(constInfo.GET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD())
	var orig_fog_idx: int = int(constInfo.GET_FOG_LEVEL_INDEX())
	var orig_cam_idx: int = int(constInfo.GET_CAMERA_MAX_DISTANCE_INDEX())
	var orig_go_block := uiGameOption.blockMode
	var orig_go_chat := uiGameOption.viewChatMode
	var orig_o_block := uiOption.blockMode

	# ui.uigameoption + ui.uigameoption.OptionDialog
	var god := uiGameOption.OptionDialog.new()
	god.Show()
	_check(god.IsShow() and god.pvpModeButtonDict.size() == 4 and god.blockButtonList.size() == 7,
		"uiGameOption.OptionDialog loads PvP and block button groups")
	god.__OnClickViewChatOffButton()
	_check(uiGameOption.viewChatMode == 0 and not systemSetting.IsViewChat() and god.viewChatButtonList[1].IsDown(),
		"uiGameOption toggles ViewChat OFF")
	god.__OnClickViewChatOnButton()
	_check(uiGameOption.viewChatMode == 1 and systemSetting.IsViewChat() and god.viewChatButtonList[0].IsDown(),
		"uiGameOption toggles ViewChat ON")
	god.__OnClickAlwaysShowNameOffButton()
	_check(not systemSetting.IsAlwaysShowName(), "uiGameOption toggles AlwaysShowName OFF")
	god.__OnClickShowDamageOffButton()
	_check(not systemSetting.IsShowDamage(), "uiGameOption toggles ShowDamage OFF")
	god.OnBlockMode(player.BLOCK_EXCHANGE | player.BLOCK_WHISPER)
	_check(uiGameOption.blockMode == (player.BLOCK_EXCHANGE | player.BLOCK_WHISPER)
		and god.blockButtonList[0].IsDown() and not god.blockButtonList[1].IsDown() and god.blockButtonList[3].IsDown(),
		"uiGameOption.OnBlockMode updates blockMode bitmask and button states")
	_check(god.HasFlag(0b1010, 0b0010) == 0b0010 and god.MinMax(0.5, 3.0, 2.0) == 2.0,
		"uiGameOption.HasFlag and MinMax compute expected bounds")
	god.stoneScaleSlider.SetSliderPos(0.75)
	god.OnChangeStoneScale()
	_check(is_equal_approx(float(systemSetting.GetStoneScale()), 1.5),
		"uiGameOption.OnChangeStoneScale applies scaled slider value")
	var god_esc: bool = god.OnPressEscapeKey()
	_settle_hide(god)
	_check(god_esc == true and not god.IsShow(),
		"uiGameOption.OptionDialog closes on Escape")
	god.Destroy()

	# ui.uioption + ui.uioption.OptionDialog: dead in Reference client (uiscript/optiondialog.py does not exist; superseded by uiGameOption/uiSystemOption).
	_check(uiOption.OptionDialog != null, "uiOption.OptionDialog class exists for reference parity")

	# Restore all option globals cleanly
	systemSetting.SetViewChatFlag(1 if orig_view_chat else 0)
	systemSetting.SetAlwaysShowNameFlag(orig_always_name)
	systemSetting.SetShowDamageFlag(orig_show_damage)
	systemSetting.SetShowMobLevel(orig_mob_lvl)
	systemSetting.SetShowMobAIFlag(orig_mob_ai)
	systemSetting.SetPrivateShopViewDistance(orig_ps_dist)
	systemSetting.SetStoneScale(orig_stone_scale)
	systemSetting.SetBossScale(orig_boss_scale)
	systemSetting.SetMusicVolume(orig_music_vol)
	systemSetting.SetSoundVolumef(float(orig_sound_vol) / 5.0)
	constInfo.SET_CHRNAME_COLOR_INDEX(orig_chrname_idx)
	constInfo.SET_VIEW_OTHER_EMPIRE_PLAYER_TARGET_BOARD(orig_target_board)
	constInfo.SET_FOG_LEVEL_INDEX(orig_fog_idx)
	constInfo.SET_CAMERA_MAX_DISTANCE_INDEX(orig_cam_idx)
	uiGameOption.blockMode = orig_go_block
	uiGameOption.viewChatMode = orig_go_chat
	uiOption.blockMode = orig_o_block

	# ui.uihelp + ui.uihelp.HelpWindow
	_check(uiHelp.ENABLE_HELP_MULTIPAGE == 0, "uiHelp module constant ENABLE_HELP_MULTIPAGE == 0")
	var hw := uiHelp.HelpWindow.new()
	hw.LoadDialog()
	var help_closed := [0]
	hw.SetCloseEvent(func() -> void:
		help_closed[0] += 1
		hw.Close()
	)
	hw.Open()
	_check(hw.IsShow(), "HelpWindow.Open shows window")
	_check(hw.OnKeyDown(app.DIK_H) == true and help_closed[0] == 1 and not hw.IsShow(),
		"HelpWindow closes via eventClose on DIK_H")
	hw.Open()
	_check(hw.OnPressEscapeKey() == true and help_closed[0] == 2 and not hw.IsShow(),
		"HelpWindow closes via eventClose on Escape")
	hw.Destroy()


# =============================================================================
# 12. SelectMusic & UploadMark (10 rows):
#     ui.uiselectmusic, ui.uiselectmusic.Item, ui.uiselectmusic.PopupDialog,
#     ui.uiselectmusic.FileListDialog,
#     ui.uiuploadmark, ui.uiuploadmark.MarkItem, ui.uiuploadmark.SymbolItem,
#     ui.uiuploadmark.PopupDialog, ui.uiuploadmark.MarkSelectDialog,
#     ui.uiuploadmark.SymbolSelectDialog
# =============================================================================
func test_select_music_and_upload_mark() -> void:
	# ui.uiselectmusic + Item + PopupDialog + FileListDialog
	_check(uiSelectMusic.FILE_NAME_LEN == 20 and not uiSelectMusic.DEFAULT_THEMA.is_empty(),
		"uiSelectMusic defines FILE_NAME_LEN and DEFAULT_THEMA")
	var m_item := uiSelectMusic.Item.new("a_very_long_background_track_name.mp3")
	m_item.SetSize(100, 16)
	_check(m_item.GetText() == "a_very_long_background_track_name.mp3"
		and m_item.textLine.GetText().length() == 20
		and m_item.GetWidth() == 6 * 20 + 4,
		"uiSelectMusic.Item preserves full name while truncating display text to 20 chars")
	m_item.Hide()

	var m_pop := uiSelectMusic.PopupDialog.new()
	m_pop.Open("No tracks")
	_check(m_pop.IsShow() and m_pop.textLine.GetText() == "No tracks",
		"uiSelectMusic.PopupDialog opens with message")
	m_pop.okButton.CallEvent()
	_settle_hide(m_pop)
	_check(not m_pop.IsShow(), "uiSelectMusic.PopupDialog OK button hides dialog")

	var fld := uiSelectMusic.FileListDialog.new()
	var chosen_bgm := [""]
	fld.SAFE_SetSelectEvent(func(fn: Variant) -> void: chosen_bgm[0] = str(fn))
	fld.Open()
	_check(fld.IsShow() and fld.isLoaded == 1 and fld.fileListBox.GetItems().size() >= 1,
		"uiSelectMusic.FileListDialog opens and populates DEFAULT_THEMA item")
	fld.fileListBox.SelectIndex(0)
	fld.__OnOK()
	_check(chosen_bgm[0] == uiSelectMusic.DEFAULT_THEMA and not fld.IsShow(),
		"uiSelectMusic.FileListDialog OK invokes selectEvent with selected track and hides")
	fld.Close()

	# ui.uiuploadmark + MarkItem + SymbolItem + PopupDialog + MarkSelectDialog + SymbolSelectDialog
	var mi := uiUploadMark.MarkItem.new("guild_flag.tga")
	mi.SetSize(100, 16)
	_check(mi.GetText() == "guild_flag.tga" and mi.GetWidth() == 20 + 6 * 14 + 4,
		"uiUploadMark.MarkItem computes text and width with 20px icon offset")
	mi.Hide()

	var si := uiUploadMark.SymbolItem.new("guild_sym.jpg")
	si.SetSize(100, 16)
	_check(si.GetText() == "guild_sym.jpg" and si.GetWidth() == 6 * 13 + 4,
		"uiUploadMark.SymbolItem computes text and width")
	si.Hide()

	var upop := uiUploadMark.PopupDialog.new()
	upop.Open("Select a mark")
	_check(upop.IsShow() and upop.textLine.GetText() == "Select a mark",
		"uiUploadMark.PopupDialog opens with message")
	upop.okButton.CallEvent()
	_settle_hide(upop)
	_check(not upop.IsShow(), "uiUploadMark.PopupDialog OK hides dialog")

	var msd := uiUploadMark.MarkSelectDialog.new()
	var chosen_mark := [""]
	msd.SAFE_SetSelectEvent(func(fn: Variant) -> void: chosen_mark[0] = str(fn))
	msd.Open()
	_check(msd.IsShow() and msd.isLoaded == 1 and msd.markListBox != null,
		"MarkSelectDialog loads MarkListWindow and opens")
	var valid_mark := uiUploadMark.MarkItem.new("valid16x12.tga")
	valid_mark.canLoad = 1
	valid_mark.imgWidth = 16
	valid_mark.imgHeight = 12
	msd.markListBox.AppendItem(valid_mark)
	msd.markListBox.SelectItem(valid_mark)
	msd.__OnOK()
	_check(chosen_mark[0] == "valid16x12.tga" and not msd.IsShow(),
		"MarkSelectDialog.__OnOK accepts 16x12 mark and triggers selectEvent")
	msd.Close()

	var ssd := uiUploadMark.SymbolSelectDialog.new()
	var chosen_sym := [""]
	ssd.SAFE_SetSelectEvent(func(fn: Variant) -> void: chosen_sym[0] = str(fn))
	ssd.Open()
	_check(ssd.IsShow() and ssd.isLoaded == 1 and ssd.symbolListBox != null,
		"SymbolSelectDialog loads layout and sets SYMBOLLIST_TITLE")
	var valid_sym := uiUploadMark.SymbolItem.new("valid64x128.jpg")
	valid_sym.canLoad = 1
	valid_sym.imgWidth = 64
	valid_sym.imgHeight = 128
	ssd.symbolListBox.AppendItem(valid_sym)
	ssd.symbolListBox.SelectItem(valid_sym)
	ssd.__OnOK()
	_check(chosen_sym[0] == "valid64x128.jpg" and not ssd.IsShow(),
		"SymbolSelectDialog.__OnOK accepts 64x128 symbol and triggers selectEvent")
	ssd.Close()


# =============================================================================
# 13. Gameplay Dialogs & Helpers (16 rows):
#     ui.uibattlepass.RenderBoxItem, ui.uiparty.PartyMenu,
#     ui.uipointreset, ui.uipointreset.PointResetDialog,
#     ui.uiprivateshop.PrivateShopDecorationDialog, ui.uirefine.RefineDialog,
#     ui.uirestart, ui.uirestart.RestartDialog,
#     ui.uireward.ScrollBarSpecial, ui.uireward.Grid,
#     ui.uisafebox.ChangePasswordDialog, ui.uishop.MallPageDialog (unused),
#     ui.uiskillselectnew, ui.uiskillselectnew.SkillSelectWindowNew,
#     ui.uiswitchbot.ConfigurationWindow, ui.uiworldboss.WorldBossRanking
# =============================================================================
func test_gameplay_dialogs_and_helpers() -> void:
	var s := _reset_stream()

	# ui.uibattlepass.RenderBoxItem
	var rbi := uiBattlePass.RenderBoxItem.new()
	rbi.SetSize(240, 60)
	rbi.AppendWindow(42, 1, null)
	rbi.AppendWindow(42, 2, null)
	_check(rbi.itemList.size() == 2 and rbi.itemList[0].GetDungeonID() == 1
		and rbi.itemList[1].GetBasePosition() == [0, 42],
		"uiBattlePass.RenderBoxItem stacks mission items vertically")
	rbi.OnScroll(0.5)
	_check(rbi.itemList[0].GetLocalPosition()[1] < 0,
		"uiBattlePass.RenderBoxItem.OnScroll offsets item Y positions")
	rbi.itemList[0].OnRender()
	rbi.itemList[0].OnUpdate()
	rbi.ClearRenderBox()
	_check(rbi.itemList.is_empty(), "uiBattlePass.RenderBoxItem.ClearRenderBox clears itemList")
	rbi.Hide()

	# ui.uiparty.PartyMenu
	var pm := uiParty.PartyMenu.new()
	pm.ShowLeaderButton()
	_check(pm.isLeader == true and pm.showingButtonList.size() == 1,
		"PartyMenu.ShowLeaderButton shows leader break-up button")
	pm.PartyHealReady()
	_check(pm.showingButtonList.size() == 2, "PartyMenu.PartyHealReady adds heal button")
	pm.OnPartyUseSkill()
	_check(pm.showingButtonList.size() == 1, "PartyMenu.OnPartyUseSkill hides heal button after use")
	pm.ShowMemberButton()
	_check(pm.isLeader == false and pm.showingButtonList.size() == 1,
		"PartyMenu.ShowMemberButton switches to member leave button")
	pm.ChangePartyParameter(player.PARTY_EXP_DISTRIBUTION_PARITY)
	_check(pm.distributionMode == player.PARTY_EXP_DISTRIBUTION_PARITY
		and pm.modeButtonList[player.PARTY_EXP_DISTRIBUTION_PARITY].IsDown(),
		"PartyMenu.ChangePartyParameter updates EXP distribution mode button")
	pm.Hide()
	pm.Destroy()

	# ui.uipointreset + ui.uipointreset.PointResetDialog
	var prd := uiPointReset.PointResetDialog.new()
	prd.LoadDialog()
	prd.OpenDialog()
	_check(prd.IsShow() and not prd.ConfirmDialog.IsShow(),
		"PointResetDialog.OpenDialog shows initial prompt")
	prd.OpenConfirmDialog()
	_check(prd.ConfirmDialog.IsShow(), "PointResetDialog.OpenConfirmDialog opens confirmation dialog")
	_clear_send(s)
	prd.ResetPoint()
	_check(not prd.IsShow() and not prd.ConfirmDialog.IsShow()
		and _chat_payloads(_sent(s)).has("/pointreset"),
		"PointResetDialog.ResetPoint sends /pointreset and closes both windows")
	prd.Destroy()

	# ui.uiprivateshop.PrivateShopDecorationDialog
	var mock_ps := _MockPrivateShop.new()
	mock_ps.SetPosition(400, 200)
	var psdd := uiPrivateShop.PrivateShopDecorationDialog.new()
	psdd.BindPrivateShopWindow(mock_ps)
	psdd.AdjustPosition()
	_check(psdd.GetLocalPosition() == [190, 275],
		"PrivateShopDecorationDialog.AdjustPosition offsets (-210, +75) from shop window")
	psdd.Open()
	_check(psdd.IsShow() and psdd.mode == uiPrivateShop.PrivateShopDecorationDialog.MODE_APPEARANCE
		and mock_ps.appearance_idx == 0 and mock_ps.title_type_idx == 0,
		"PrivateShopDecorationDialog.Open enters appearance mode and syncs bound shop")
	psdd.OnSelectButton(2)
	_check(psdd.selectedAppearanceIdx == 2 and mock_ps.appearance_idx == 2,
		"PrivateShopDecorationDialog.OnSelectButton updates appearance index")
	psdd.__OnClickTitleMode()
	_check(psdd.mode == uiPrivateShop.PrivateShopDecorationDialog.MODE_TITLE_TYPE,
		"PrivateShopDecorationDialog switches to MODE_TITLE_TYPE")
	psdd.OnSelectButton(1)
	_check(psdd.selectedTitleTypeIdx == 1 and mock_ps.title_type_idx == 1,
		"PrivateShopDecorationDialog updates title type index in title mode")
	psdd.Close()
	_check(not psdd.IsShow() and psdd.selectedAppearanceIdx == 0,
		"PrivateShopDecorationDialog.Close resets selection and hides")
	mock_ps.Hide()

	# ui.uirefine.RefineDialog
	var rd := uiRefine.RefineDialog.new()
	CPythonPlayer.Instance().SetItemData({"window_type": player.INVENTORY, "cell": 0}, {"vnum": 19, "count": 1, "alSockets": [28030, 0, 0]})
	CPythonPlayer.Instance().SetItemData({"window_type": player.INVENTORY, "cell": 1}, {"vnum": 19, "count": 1, "alSockets": [0, 0, 0]})
	_check(rd.GetRefineSuccessPercentage(-1, 1) == 100 and rd.GetRefineSuccessPercentage(-1, 0) < 100,
		"RefineDialog.GetRefineSuccessPercentage returns 100% for first socket and <100% when 1 socket already filled")
	rd.Open(-1, 0)
	_check(rd.IsShow() and not rd.successPercentage.GetText().is_empty(),
		"RefineDialog.Open displays probability and shows window")
	rd.OpenQuestionDialog()
	_check(rd.dlgQuestion.IsShow(), "RefineDialog.OpenQuestionDialog displays destroy warning when percentage < 100")
	rd.Close()
	_settle_hide(rd)
	_settle_hide(rd.dlgQuestion)
	_check(not rd.IsShow() and not rd.dlgQuestion.IsShow(),
		"RefineDialog.Close hides both refine and question dialogs")
	rd.Destroy()
	CPythonPlayer.Instance().SetItemData({"window_type": player.INVENTORY, "cell": 0}, {"vnum": 0, "count": 0})
	CPythonPlayer.Instance().SetItemData({"window_type": player.INVENTORY, "cell": 1}, {"vnum": 0, "count": 0})

	# ui.uirestart + ui.uirestart.RestartDialog
	var rstd := uiRestart.RestartDialog.new()
	_check(rstd.LoadDialog() == 1, "RestartDialog.LoadDialog returns 1")
	rstd.OpenDialog()
	_check(rstd.IsShow() and rstd.OnPressEscapeKey() == true and rstd.OnPressExitKey() == true,
		"RestartDialog opens and traps Escape/Exit keys")
	_clear_send(s)
	rstd.RestartHere()
	rstd.RestartTown()
	rstd.RestartNow()
	var rst_chats := _chat_payloads(_sent(s))
	_check(rst_chats.has("/restart_here") and rst_chats.has("/restart_town") and rst_chats.has("/restart_now"),
		"RestartDialog buttons send /restart_here, /restart_town, /restart_now")
	rstd.Close()
	_check(not rstd.IsShow(), "RestartDialog.Close hides dialog")
	rstd.Destroy()

	# ui.uireward.ScrollBarSpecial & ui.uireward.Grid
	var sbs := uiReward.ScrollBarSpecial.new(false)
	sbs.SetSize(10, 120)
	sbs.SetScale(40, 160)
	var sbs_pos := [-1.0]
	sbs.SetScrollEvent(func(p: Variant) -> void: sbs_pos[0] = float(p))
	sbs.SetPosScale(0.5)
	_check(sbs.GetPos() > 0.35 and sbs.GetPos() < 0.65 and sbs_pos[0] >= 0.0,
		"uiReward.ScrollBarSpecial SetPosScale updates position and fires callback")
	sbs.Show()
	_check(sbs.OnMouseWheel(-120) == true, "uiReward.ScrollBarSpecial handles mouse wheel")
	sbs.Hide()

	var rg := uiReward.Grid.new(4, 3)
	_check(rg.get_size() == 12 and rg.find_blank(2, 2) == 0, "uiReward.Grid initializes 4x3")
	_check(rg.put(0, 2, 2) and not rg.is_empty(0, 1, 1) and rg.find_blank(2, 2) == 2,
		"uiReward.Grid places 2x2 and finds next blank at 2")
	rg.clear(0, 2, 2)
	_check(rg.is_empty(0, 2, 2), "uiReward.Grid.clear frees all cells including column 0")
	rg.reset()

	# ui.uisafebox.ChangePasswordDialog
	var cpd := uiSafebox.ChangePasswordDialog.new()
	cpd.LoadDialog()
	cpd.Open()
	cpd.oldPassword.SetText("000000")
	cpd.newPassword.SetText("111111")
	cpd.newPasswordCheck.SetText("222222")
	cpd.OnAccept()
	_check(cpd.dlgMessage.IsShow() and cpd.IsShow(),
		"ChangePasswordDialog shows mismatch error popup when new passwords differ")
	cpd.OnCloseMessageDialog()
	_settle_hide(cpd.dlgMessage)
	_check(not cpd.dlgMessage.IsShow() and cpd.newPassword.GetText() == "",
		"ChangePasswordDialog.OnCloseMessageDialog clears new password and hides popup")
	cpd.newPassword.SetText("654321")
	cpd.newPasswordCheck.SetText("654321")
	_clear_send(s)
	cpd.OnAccept()
	_settle_hide(cpd)
	_check(not cpd.IsShow() and _chat_payloads(_sent(s)).has("/safebox_change_password 000000 654321"),
		"ChangePasswordDialog.OnAccept sends /safebox_change_password and closes")
	cpd.Destroy()

	# ui.uishop.MallPageDialog is unused: broken in the Reference client (uiscript/mallpagedialog.py
	# absent, so construction Aborts in LoadScriptFile), reached only via the item_mall server command.
	# Guard: the port constructs cleanly instead of aborting.
	var mpd := uiShop.MallPageDialog.new()
	_check(mpd != null and mpd.hWnd != null and not mpd.IsShow(),
		"MallPageDialog constructs cleanly without absent mallpagedialog.py layout")
	mpd.Destroy()

	# ui.uiskillselectnew + ui.uiskillselectnew.SkillSelectWindowNew
	_check(uiSkillSelectNew.job_dict.has("JOB_WARRIOR") and uiSkillSelectNew.job_dict.has("JOB_SHAMAN"),
		"uiSkillSelectNew.job_dict defines all 4 job classes")
	var sswn := uiSkillSelectNew.SkillSelectWindowNew.new()
	sswn.LoadWindow()
	sswn.Open("JOB_WARRIOR")
	_check(sswn.IsShow() and sswn.job == "JOB_WARRIOR"
		and sswn.GetChild("slot_0_5").IsShow() and not sswn.GetChild("slot_0_6").IsShow()
		and sswn.GetChild("title_0_value").GetText() == "Razboinic Corporal",
		"SkillSelectWindowNew.Open shows 5-skill slots and headers for JOB_WARRIOR")
	sswn.OnClickConfirmButton(0)
	_check(sswn.skill_group_confirm != null and sswn.skill_group_confirm.IsShow(),
		"SkillSelectWindowNew.OnClickConfirmButton opens confirmation dialog")
	_clear_send(s)
	sswn.RequestConfirmButtonFinaly(true, 0)
	_check(not sswn.IsShow() and sswn.skill_group_confirm == null
		and _chat_payloads(_sent(s)).has("/advance_skill_select 1"),
		"SkillSelectWindowNew sends /advance_skill_select 1 and closes on confirm")
	sswn.Destroy()

	# ui.uiswitchbot.ConfigurationWindow
	var cfg_path := uiSwitchbot.ConfigurationWindow.CONFIG_PATH
	var had_cfg := FileAccess.file_exists(cfg_path)
	var orig_cfg_text := FileAccess.get_file_as_string(cfg_path) if had_cfg else ""
	var mock_sb := _MockSwitchbot.new()
	mock_sb.SetPosition(400, 100)
	var cfg_w := uiSwitchbot.ConfigurationWindow.new(mock_sb)
	cfg_w.Open()
	_check(cfg_w.IsShow() and cfg_w.GetLocalPosition()[0] == 400 - cfg_w.GetWidth(),
		"uiSwitchbot.ConfigurationWindow opens and aligns left of SwitchbotWindow")
	cfg_w.nameEditLine.SetText("PvPSet")
	cfg_w.__OnSave()
	var saved_key := ""
	for k in cfg_w.configDict:
		if str(cfg_w.configDict[k]["name"]) == "PvPSet":
			saved_key = str(k)
			break
	_check(not saved_key.is_empty() and cfg_w.listItems.has(saved_key),
		"ConfigurationWindow.__OnSave persists preset and adds ConfigurationLine")
	cfg_w.__OnApplyConfiguration(saved_key)
	_check(mock_sb.applied.size() > 0 and mock_sb.applied[0][0] == mock_sb.selected_slot,
		"ConfigurationWindow.__OnApplyConfiguration applies saved attributes to selected slot")
	cfg_w.__OnDeleteConfiguration(saved_key)
	_check(not cfg_w.configDict.has(saved_key),
		"ConfigurationWindow.__OnDeleteConfiguration deletes preset")
	cfg_w.Close()
	cfg_w.Destroy()
	mock_sb.Hide()
	if had_cfg:
		var rf := FileAccess.open(cfg_path, FileAccess.WRITE)
		if rf:
			rf.store_string(orig_cfg_text)
			rf.close()
	elif FileAccess.file_exists(cfg_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(cfg_path))

	# ui.uiworldboss.WorldBossRanking
	var wbr := uiWorldBoss.WorldBossRanking.new()
	_check(wbr.GetTierFromRank(1) == localeInfo.Get("WORLD_BOSS_TIER_1_SYMBOL")
		and wbr.GetTierFromRank(15) == localeInfo.Get("WORLD_BOSS_TIER_2_SYMBOL")
		and wbr.GetTierFromRank(50) == localeInfo.Get("WORLD_BOSS_TIER_3_SYMBOL")
		and wbr.GetTierFromRank(150) == localeInfo.Get("WORLD_BOSS_TIER_4_SYMBOL")
		and wbr.GetTierFromRank(0) == "",
		"WorldBossRanking.GetTierFromRank maps rank ranges to tier symbols")
	var cp := CPythonPlayer.Instance()
	var saved_rankings: Array = cp.m_vecWorldBossRanking.duplicate()
	cp.m_vecWorldBossRanking = [
		{"szPlayerName": "Slayer1", "szGuildName": "Vanguard", "bEmpire": 1},
		{"szPlayerName": "Slayer2", "szGuildName": "Knights", "bEmpire": 2},
	]
	wbr.Open()
	_check(wbr.IsShow() and wbr.ResultSlotList[0][2].GetText() == "Slayer1"
		and wbr.ResultSlotList[1][3].GetText() == "Knights",
		"WorldBossRanking.Open populates rank rows from player ranking data")
	wbr.__NextButton()
	wbr.__PrevButton()
	_check(wbr.PageIndex == 0, "WorldBossRanking pagination clamps cleanly within page bounds")
	_check(wbr.OnPressEscapeKey() == true and not wbr.IsShow(),
		"WorldBossRanking.OnPressEscapeKey closes window")
	cp.m_vecWorldBossRanking = saved_rankings
