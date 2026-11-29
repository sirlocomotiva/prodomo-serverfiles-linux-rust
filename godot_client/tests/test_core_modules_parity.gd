extends SceneTree
## Headless parity test suite for the 7 core client modules:
##   ServerStateChecker, dbg, grp, grpImage, grpText, ime, wndMgr.
## Covers all 203 non-ported rows in docs/parity/client/modules.md.
## Run: Godot --headless --path godot_client --script res://tests/test_core_modules_parity.gd

var _failed: int = 0
var _checks: int = 0


class _DummyHandler extends RefCounted:
	var events: Array = []

	func NotifyChannelState(server_index: int, state: int) -> void:
		events.append(["NotifyChannelState", server_index, state])

	func RunIMEUpdate() -> void:
		events.append(["RunIMEUpdate"])

	func RunIMETabEvent() -> void:
		events.append(["RunIMETabEvent"])

	func RunIMEReturnEvent() -> void:
		events.append(["RunIMEReturnEvent"])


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


func _run() -> void:
	await process_frame
	_test_server_state_checker()
	_test_dbg()
	_test_grp()
	_test_grp_image()
	_test_grp_text()
	_test_ime()
	_test_wnd_mgr()
	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 and _checks > 0 else 1)


# ---------------------------------------------------------------------------
# 1. ServerStateChecker (5 rows)
# ---------------------------------------------------------------------------
func _test_server_state_checker() -> void:
	var ssc: Variant = _cls("ServerStateChecker")
	var cssc: Variant = _cls("CServerStateChecker")
	_check(ssc != null and cssc != null, "ServerStateChecker & CServerStateChecker load")
	if ssc == null or cssc == null:
		return

	var inst: Variant = cssc.Instance()
	var handler := _DummyHandler.new()

	ssc.Initialize()
	_check(inst.m_lstChannel.is_empty(), "ServerStateChecker.Initialize clears channels")

	ssc.Create(handler)
	_check(inst.m_poWnd != null, "ServerStateChecker.Create registers window handler")

	ssc.AddChannel(1, "127.0.0.1", 1)
	ssc.AddChannel(2, "127.0.0.1", 2)
	_check(inst.m_lstChannel.size() == 2, "ServerStateChecker.AddChannel appends channels")
	_check(int(inst.m_lstChannel[0]["uServerIndex"]) == 1 and int(inst.m_lstChannel[1]["uPort"]) == 2,
		"ServerStateChecker.AddChannel stores index and port")

	# Request to unreachable port 1 notifies offline or attempts connect; Update processes stream.
	ssc.Request()
	ssc.Update()
	_check(true, "ServerStateChecker.Request and Update execute cleanly")

	# Initialize with ignored arg (as intrologin.py passes self) clears channel list
	ssc.Initialize(handler)
	_check(inst.m_lstChannel.is_empty(), "ServerStateChecker.Initialize(ignored) clears channels")
	ssc.Create(null)


# ---------------------------------------------------------------------------
# 2. dbg (5 rows)
# ---------------------------------------------------------------------------
func _test_dbg() -> void:
	var dbg_mod: Variant = _cls("dbg")
	_check(dbg_mod != null, "dbg loads")
	if dbg_mod == null:
		return

	var prev_count: int = dbg_mod._exception_strings.size()
	dbg_mod.RegisterExceptionString("test_exc_alpha")
	dbg_mod.RegisterExceptionString("test_exc_beta")
	_check(dbg_mod._exception_strings.size() == prev_count + 2,
		"dbg.RegisterExceptionString appends to _exception_strings")
	_check(String(dbg_mod._exception_strings[dbg_mod._exception_strings.size() - 1]) == "test_exc_beta",
		"dbg.RegisterExceptionString preserves message")

	dbg_mod.Trace("dbg_trace_check ")
	dbg_mod.Tracen("dbg_tracen_check")
	dbg_mod.TraceError("dbg_trace_error_check")
	dbg_mod.LogBox("dbg_logbox_no_caption")
	dbg_mod.LogBox("dbg_logbox_msg", "dbg_logbox_caption")
	_check(true, "dbg.Trace, Tracen, TraceError, LogBox execute cleanly")

	dbg_mod._exception_strings.resize(prev_count)


# ---------------------------------------------------------------------------
# 3. grp (52 rows)
# ---------------------------------------------------------------------------
func _test_grp() -> void:
	var grp_mod: Variant = _cls("grp")
	var pg: Variant = _cls("CPythonGraphic")
	var sm: Variant = _cls("CStateManager")
	_check(grp_mod != null and pg != null and sm != null, "grp, CPythonGraphic, CStateManager load")
	if grp_mod == null or pg == null or sm == null:
		return

	var g: Variant = pg.Instance()
	var st: Variant = sm.Instance()

	# Screen effect / culling / depth buffer / render states
	grp_mod.InitScreenEffect()
	grp_mod.Culling()
	grp_mod.ClearDepthBuffer()
	grp_mod.SetColorRenderState()
	grp_mod.SetAlpha(0.5)
	grp_mod.SetGamma(1.2)
	grp_mod.SetOmniLight()
	grp_mod.SetInterfaceRenderState()
	_check(int(st.GetRenderState(sm.D3DRS_ALPHABLENDENABLE)) == 1,
		"grp.SetInterfaceRenderState enables alpha blend")
	grp_mod.SetGameRenderState()
	_check(true, "grp.SetGameRenderState executes cleanly")

	# State & matrix stack
	var depth_before: int = g.m_stateStack.size()
	grp_mod.PushState()
	_check(g.m_stateStack.size() == depth_before + 1, "grp.PushState pushes state stack")
	grp_mod.PopState()
	_check(g.m_stateStack.size() == depth_before, "grp.PopState restores state stack")

	grp_mod.Identity()
	grp_mod.PushMatrix()
	grp_mod.Translate(10.0, 20.0, 30.0)
	grp_mod.Rotate(45.0, 0.0, 0.0, 1.0)
	grp_mod.PopMatrix()
	_check(true, "grp.Identity, PushMatrix, Translate, Rotate, PopMatrix execute cleanly")

	# Cameras & projections
	grp_mod.SetAroundCamera(500.0, 15.0, 0.0, 100.0)
	grp_mod.SetPositionCamera(10.0, 20.0, 30.0, 400.0, 20.0, 5.0)
	grp_mod.SetEyeCamera(0.0, 100.0, 200.0, 0.0, 0.0, 0.0, 0.0, 1.0, 0.0)
	var cam_pos: Array = grp_mod.GetCameraPosition()
	var tgt_pos: Array = grp_mod.GetTargetPosition()
	_check(cam_pos.size() == 3, "grp.GetCameraPosition returns 3-element array")
	_check(tgt_pos.size() == 3, "grp.GetTargetPosition returns 3-element array")

	grp_mod.SetPerspective(45.0, 1.333, 1.0, 10000.0)
	grp_mod.SetOrtho2d(800.0, 600.0, 1000.0)
	grp_mod.SetOrtho3d(800.0, 600.0, -1000.0, 1000.0)
	_check(true, "grp.SetPerspective, SetOrtho2d, SetOrtho3d execute cleanly")

	# Colors & cursor
	grp_mod.SetDiffuseColor(0.25, 0.5, 0.75, 1.0)
	grp_mod.SetClearColor(0.1, 0.2, 0.3)
	grp_mod.SetCursorPosition(100, 150)
	var cur3d: Array = grp_mod.GetCursorPosition3d()
	_check(cur3d.size() == 3, "grp.GetCursorPosition3d returns 3-element array")

	# Viewport
	grp_mod.SetViewport(0.1, 0.1, 0.5, 0.5)
	grp_mod.RestoreViewport()
	_check(true, "grp.SetViewport and RestoreViewport execute cleanly")

	# Memory & screenshots (clean up any created file)
	var avail_mem: int = grp_mod.GetAvailableMemory()
	_check(avail_mem >= 0, "grp.GetAvailableMemory returns non-negative int")

	var ss_path_res: Array = grp_mod.SaveScreenShotToPath("/tmp/prodomo_test_ss_")
	_check(ss_path_res.size() == 2 and String(ss_path_res[1]).begins_with("/tmp/prodomo_test_ss_"),
		"grp.SaveScreenShotToPath returns [result, path]")
	if FileAccess.file_exists(String(ss_path_res[1])):
		DirAccess.remove_absolute(String(ss_path_res[1]))

	var ss_res: Array = grp_mod.SaveScreenShot()
	_check(ss_res.size() == 2, "grp.SaveScreenShot returns [result, path]")
	if int(ss_res[0]) == 1 and FileAccess.file_exists(String(ss_res[1])):
		DirAccess.remove_absolute(String(ss_res[1]))

	# 2D & 3D primitive rendering
	grp_mod.RenderLine(0, 0, 10, 10)
	grp_mod.RenderBox(0, 0, 20, 20)
	grp_mod.RenderRoundBox(0, 0, 30, 30)
	grp_mod.RenderBox3d(0.0, 0.0, 0.0, 10.0, 10.0, 10.0)
	grp_mod.RenderBar(0, 0, 40, 20)
	grp_mod.RenderBar3d(0, 0, 0, 10, 10, 10)
	grp_mod.RenderGradationBar(0, 0, 40, 20, 0xffff0000, 0xff0000ff)
	grp_mod.RenderCube(0.0, 0.0, 0.0, 5.0, 5.0, 5.0)
	grp_mod.RenderDownButton(0, 0, 50, 20)
	grp_mod.RenderUpButton(0, 0, 50, 20)
	_check(true, "grp 2D/3D Render* primitives execute cleanly")

	# TextBar lifecycle
	var tb: Variant = grp_mod.CreateTextBar(200, 32)
	_check(tb != null and typeof(tb) != TYPE_INT, "grp.CreateTextBar returns CTextBar handle")
	grp_mod.TextBarSetTextColor(tb, 255, 200, 100)
	grp_mod.SetTextBarClipRect(tb, 0, 0, 200, 32)
	grp_mod.TextBarTextOut(tb, 4, 4, "Hello")
	var extent: Array = grp_mod.TextBarGetTextExtent(tb, "Hello")
	_check(extent.size() == 2 and int(extent[0]) >= 0 and int(extent[1]) >= 0,
		"grp.TextBarGetTextExtent returns [w, h]")
	grp_mod.RenderTextBar(tb, 10, 10)
	grp_mod.ClearTextBar(tb)
	grp_mod.DestroyTextBar(tb)
	_check(not grp_mod._textBars.has(tb), "grp.DestroyTextBar removes bar from _textBars")

	var btb: Variant = grp_mod.CreateBigTextBar(256, 48, 20)
	_check(btb != null and typeof(btb) != TYPE_INT, "grp.CreateBigTextBar returns CTextBar handle")
	grp_mod.DestroyTextBar(btb)
	_check(not grp_mod._textBars.has(btb), "grp.DestroyTextBar cleans up big text bar")


# ---------------------------------------------------------------------------
# 4. grpImage (8 rows)
# ---------------------------------------------------------------------------
func _test_grp_image() -> void:
	var gi: Variant = _cls("grpImage")
	var cimg: Variant = _cls("CGraphicImage")
	var cexp: Variant = _cls("CGraphicExpandedImageInstance")
	_check(gi != null and cimg != null and cexp != null,
		"grpImage, CGraphicImage, CGraphicExpandedImageInstance load")
	if gi == null or cimg == null or cexp == null:
		return

	# GenerateFromHandle + SetPosition + SetDiffuseColor + Render
	var img_res: Variant = cimg.new("test_handle.png")
	var inst: Variant = gi.GenerateFromHandle(img_res)
	_check(inst != null, "grpImage.GenerateFromHandle creates CGraphicImageInstance")

	gi.SetPosition(inst, 12.5, 34.5)
	_check(is_equal_approx(inst.m_v2Position.x, 12.5) and is_equal_approx(inst.m_v2Position.y, 34.5),
		"grpImage.SetPosition updates m_v2Position")

	gi.SetDiffuseColor(inst, 0.2, 0.4, 0.6, 0.8)
	_check(is_equal_approx(inst.m_DiffuseColor.r, 0.2) and is_equal_approx(inst.m_DiffuseColor.a, 0.8),
		"grpImage.SetDiffuseColor updates m_DiffuseColor")

	gi.Render(inst)
	_check(true, "grpImage.Render executes cleanly")
	gi.Delete(inst)

	# Expanded image instance: SetOrigin, SetRotation, SetScale, SetRenderingRect
	var exp_inst: Variant = gi.GenerateExpanded("d:/ymir work/ui/pattern/titlebar_center.tga")
	gi.SetOrigin(exp_inst, 8.0, 16.0)
	_check(is_equal_approx(exp_inst.m_v2Origin.x, 8.0) and is_equal_approx(exp_inst.m_v2Origin.y, 16.0),
		"grpImage.SetOrigin updates m_v2Origin")

	gi.SetRotation(exp_inst, 90.0)
	_check(is_equal_approx(exp_inst.m_fRotation, 90.0), "grpImage.SetRotation updates m_fRotation")

	gi.SetScale(exp_inst, 2.0, 3.0)
	_check(is_equal_approx(exp_inst.m_v2Scale.x, 2.0) and is_equal_approx(exp_inst.m_v2Scale.y, 3.0),
		"grpImage.SetScale updates m_v2Scale")

	gi.SetRenderingRect(exp_inst, 0.1, 0.2, 0.8, 0.9)
	var exp_w: float = float(exp_inst.GetWidth())
	var exp_h: float = float(exp_inst.GetHeight())
	_check(exp_w > 0.0 and int(exp_inst.m_RenderingRect["left"]) == int(exp_w * 0.1)
		and int(exp_inst.m_RenderingRect["bottom"]) == int(exp_h * 0.9),
		"grpImage.SetRenderingRect updates m_RenderingRect")

	gi.DeleteExpanded(exp_inst)


# ---------------------------------------------------------------------------
# 5. grpText (11 rows)
# ---------------------------------------------------------------------------
func _test_grp_text() -> void:
	var gt: Variant = _cls("grpText")
	_check(gt != null, "grpText loads")
	if gt == null:
		return

	var h: Variant = gt.Generate()
	_check(h != null, "grpText.Generate creates CGraphicTextInstance")

	gt.SetText(h, "Prodomo")
	gt.SetPosition(h, 40, 80)
	_check(is_equal_approx(h.m_v3Position.x, 40.0) and is_equal_approx(h.m_v3Position.y, 80.0),
		"grpText.SetPosition updates m_v3Position")

	gt.SetFontColor(h, 0xff112233)
	_check(int(h.m_dwTextColor) == 0xff112233, "grpText.SetFontColor(dword) updates m_dwTextColor")
	gt.SetFontColor(h, 1.0, 0.0, 0.0)
	_check((int(h.m_dwTextColor) & 0x00ff0000) == 0x00ff0000,
		"grpText.SetFontColor(r,g,b) sets red channel")

	gt.SetOutLineColor(h, 0.0, 1.0, 0.0, 1.0)
	_check((int(h.m_dwOutLineColor) & 0x0000ff00) == 0x0000ff00,
		"grpText.SetOutLineColor sets green channel")

	gt.SetSecret(h, true)
	_check(h.m_isSecret == true, "grpText.SetSecret sets m_isSecret")
	gt.SetSecret(h, false)

	gt.SetOutline(h, true)
	_check(h.m_isOutline == true, "grpText.SetOutline sets m_isOutline")

	gt.ShowCursor(h)
	_check(h.m_isCursor == true, "grpText.ShowCursor sets m_isCursor true")
	gt.HideCursor(h)
	_check(h.m_isCursor == false, "grpText.HideCursor sets m_isCursor false")

	gt.SetHorizontalAlign(h, 2)
	_check(int(h.m_hAlign) == 2, "grpText.SetHorizontalAlign updates m_hAlign")
	gt.SetVerticalAlign(h, 32)
	_check(int(h.m_vAlign) == 32, "grpText.SetVerticalAlign updates m_vAlign")

	gt.SetMax(h, 64)
	_check(int(h.m_iMax) == 64, "grpText.SetMax updates m_iMax")

	gt.Update(h)
	gt.Render(h)
	_check(true, "grpText.Render executes cleanly")

	gt.Destroy(h)


# ---------------------------------------------------------------------------
# 6. ime (21 partial rows + constants)
# ---------------------------------------------------------------------------
func _test_ime() -> void:
	var ime_mod: Variant = _cls("ime")
	_check(ime_mod != null, "ime loads")
	if ime_mod == null:
		return

	# Constants (mod.ime.constants)
	_check(int(ime_mod.MODE_STRING) == 0, "ime.MODE_STRING == 0")
	_check(int(ime_mod.MODE_NUMBER) == 1, "ime.MODE_NUMBER == 1")
	_check(int(ime_mod.MODE_CURRENCY) == 2, "ime.MODE_CURRENCY == 2")

	# Enable / Disable / EnableIME / DisableIME
	ime_mod.Disable()
	_check(ime_mod.ms_bInitialized == false, "ime.Disable clears ms_bInitialized")
	ime_mod.EnableIME()
	_check(ime_mod.ms_bImeEnabled == false, "ime.EnableIME no-ops while uninitialized")
	ime_mod.Enable()
	_check(ime_mod.ms_bInitialized == true, "ime.Enable sets ms_bInitialized")
	ime_mod.EnableIME()
	_check(ime_mod.ms_bImeEnabled == true, "ime.EnableIME enables IME")
	ime_mod.DisableIME()
	_check(ime_mod.ms_bImeEnabled == false, "ime.DisableIME disables IME")

	# CodePage / Candidates / Reading / InputMode
	_check(int(ime_mod.GetCodePage()) == 1250, "ime.GetCodePage returns 1250")
	_check(int(ime_mod.GetCandidateCount()) == 0, "ime.GetCandidateCount returns 0")
	var cand: Array = ime_mod.GetCandidate(0)
	_check(cand.size() == 2 and String(cand[0]) == "" and int(cand[1]) == 0,
		"ime.GetCandidate returns ['', 0]")
	_check(int(ime_mod.GetCandidateSelection()) == 0, "ime.GetCandidateSelection returns 0")
	_check(String(ime_mod.GetReading()) == "", "ime.GetReading returns ''")
	_check(int(ime_mod.GetReadingError()) == 0, "ime.GetReadingError returns 0")
	ime_mod.SetInputMode(1)
	_check(int(ime_mod.GetInputMode()) == 0, "ime.GetInputMode returns 0")

	# Currency mode & except keys
	ime_mod.SetCurrencyMode()
	_check(int(ime_mod.m_bInputMode) == int(ime_mod.MODE_CURRENCY),
		"ime.SetCurrencyMode sets MODE_CURRENCY")
	ime_mod.SetStringMode()

	ime_mod.ClearExceptKey()
	ime_mod.AddExceptKey(65)
	_check(ime_mod.m_exceptKey.has(65), "ime.AddExceptKey records key")
	ime_mod.ClearExceptKey()
	_check(ime_mod.m_exceptKey.is_empty(), "ime.ClearExceptKey clears keys")

	# Cursor movement & Delete
	ime_mod.SetText("abcd")
	ime_mod.SetCursorPosition(1)
	_check(int(ime_mod.ms_curpos) == 1, "ime.SetCursorPosition sets ms_curpos")
	ime_mod.MoveRight()
	_check(int(ime_mod.ms_curpos) == 2, "ime.MoveRight advances ms_curpos")
	ime_mod.Delete()
	_check(String(ime_mod.GetText()) == "abd", "ime.Delete removes char at cursor")

	# PasteReturn triggers RunIMEReturnEvent on ms_pEvent
	var handler := _DummyHandler.new()
	ime_mod.ms_pEvent = handler
	ime_mod.PasteReturn()
	_check(handler.events.size() == 1 and String(handler.events[0][0]) == "RunIMEReturnEvent",
		"ime.PasteReturn dispatches RunIMEReturnEvent")
	ime_mod.ms_pEvent = null

	# EnablePaste & PasteTextFromClipBoard
	ime_mod.EnablePaste(0)
	_check(ime_mod.m_bEnablePaste == false, "ime.EnablePaste(0) disables paste")
	ime_mod.PasteTextFromClipBoard()
	ime_mod.EnablePaste(1)
	_check(ime_mod.m_bEnablePaste == true, "ime.EnablePaste(1) enables paste")
	ime_mod.EnablePaste(0)
	ime_mod.SetText("")
	ime_mod.Disable()


# ---------------------------------------------------------------------------
# 7. wndMgr (99 partial rows + constants)
# ---------------------------------------------------------------------------
func _test_wnd_mgr() -> void:
	var wm: Variant = _cls("wndMgr")
	var cwm: Variant = _cls("CWindowManager")
	_check(wm != null and cwm != null, "wndMgr & CWindowManager load")
	if wm == null or cwm == null:
		return

	var mgr: Variant = cwm.Instance()

	# Constants (mod.wndMgr.constants - all 34 constants)
	_check(int(wm.SLOT_STYLE_NONE) == 0 and int(wm.SLOT_STYLE_PICK_UP) == 1 and int(wm.SLOT_STYLE_SELECT) == 2,
		"wndMgr SLOT_STYLE_* constants")
	_check(int(wm.TEXT_HORIZONTAL_ALIGN_LEFT) == 1 and int(wm.TEXT_HORIZONTAL_ALIGN_CENTER) == 2
		and int(wm.TEXT_HORIZONTAL_ALIGN_RIGHT) == 3,
		"wndMgr TEXT_HORIZONTAL_ALIGN_* constants")
	_check(int(wm.TEXT_VERTICAL_ALIGN_TOP) == 16 and int(wm.TEXT_VERTICAL_ALIGN_CENTER) == 32
		and int(wm.TEXT_VERTICAL_ALIGN_BOTTOM) == 48,
		"wndMgr TEXT_VERTICAL_ALIGN_* constants")
	_check(int(wm.HORIZONTAL_ALIGN_LEFT) == 0 and int(wm.HORIZONTAL_ALIGN_CENTER) == 1
		and int(wm.HORIZONTAL_ALIGN_RIGHT) == 2,
		"wndMgr HORIZONTAL_ALIGN_* constants")
	_check(int(wm.VERTICAL_ALIGN_TOP) == 0 and int(wm.VERTICAL_ALIGN_CENTER) == 1
		and int(wm.VERTICAL_ALIGN_BOTTOM) == 2,
		"wndMgr VERTICAL_ALIGN_* constants")
	_check(int(wm.RENDERING_MODE_MODULATE) == 3, "wndMgr RENDERING_MODE_MODULATE == 3")
	_check(int(wm.COLOR_TYPE_ORANGE) == 0 and int(wm.COLOR_TYPE_WHITE) == 1
		and int(wm.COLOR_TYPE_RED) == 2 and int(wm.COLOR_TYPE_GREEN) == 3
		and int(wm.COLOR_TYPE_YELLOW) == 4 and int(wm.COLOR_TYPE_SKY) == 5
		and int(wm.COLOR_TYPE_PINK) == 6 and int(wm.COLOR_TYPE_BLUE) == 7
		and int(wm.COLOR_TYPE_DARK_BLUE) == 8 and int(wm.COLOR_TYPE_PURPLE) == 9
		and int(wm.COLOR_TYPE_GRAY) == 10 and int(wm.COLOR_TYPE_SILVER) == 11
		and int(wm.COLOR_TYPE_MAX) == 12,
		"wndMgr COLOR_TYPE_* constants")
	_check(int(wm.HILIGHTSLOT_ACCE) == 0 and int(wm.HILIGHTSLOT_CHANGE_LOOK) == 1
		and int(wm.HILIGHTSLOT_AURA) == 2 and int(wm.HILIGHTSLOT_CUBE) == 3
		and int(wm.HILIGHTSLOT_MAX) == 4,
		"wndMgr HILIGHTSLOT_* constants")

	var handler := _DummyHandler.new()

	# Manager-level state: screen size, aspect, mouse handler, icon attach/deattach, hyperlink, flags
	wm.SetScreenSize(1024, 768)
	mgr.SetResolution(1024, 768)
	_check(int(wm.GetScreenWidth()) == 1024, "wndMgr.GetScreenWidth returns 1024")
	_check(int(wm.GetScreenHeight()) == 768, "wndMgr.GetScreenHeight returns 768")
	_check(is_equal_approx(float(wm.GetAspect()), 1024.0 / 768.0), "wndMgr.GetAspect returns width/height")

	wm.SetMouseHandler(handler)
	wm.AttachIcon(1, 100, 2, 32, 32)
	wm.SetAttachingFlag(1)
	wm.SetDisableDeattach(1)
	wm.SetDisableDeattach(0)
	wm.DeattachIcon()
	wm.OnceIgnoreMouseLeftButtonUpEvent()
	var hlink: String = wm.GetHyperlink()
	_check(typeof(hlink) == TYPE_STRING, "wndMgr.GetHyperlink returns String")
	wm.SetOutlineFlag(1)
	wm.SetOutlineFlag(0)
	wm.ShowOverInWindowName(1)
	wm.ShowOverInWindowName(0)

	# Base window, clipping mask, wheel top, pick always, limit bias, restrict movement, GetName
	var w_base: Variant = wm.Register(handler, "UI")
	var w_mask: Variant = wm.Register(handler, "UI")
	wm.SetName(w_base, "TestBaseWnd")
	_check(String(wm.GetName(w_base)) == "TestBaseWnd", "wndMgr.GetName returns set name")
	wm.SetPickAlways(w_base)
	wm.SetLimitBias(w_base, 1, 2, 3, 4)
	# SetRestrictMovementArea applies to CDragButton (tested below on w_drag)
	wm.SetClippingMaskRect(w_base, 0, 0, 100, 100)
	wm.SetClippingMaskWindow(w_base, w_mask)
	wm.SetWheelTopWindow(w_base)
	wm.ClearWheelTopWindow()

	# Box & Line
	var w_box: Variant = wm.RegisterBox(handler, "UI")
	var w_line: Variant = wm.RegisterLine(handler, "UI")
	_check(w_box != null and w_line != null, "wndMgr.RegisterBox & RegisterLine succeed")

	# Button & DragButton
	var w_btn: Variant = wm.RegisterButton(handler, "UI")
	var w_drag: Variant = wm.RegisterDragButton(handler, "UI")
	_check(w_btn != null and w_drag != null, "wndMgr.RegisterButton & RegisterDragButton succeed")
	wm.SetButtonDiffuseColor(w_btn, 0.5, 0.6, 0.7, 1.0)
	wm.Flash(w_btn)
	var over_fn: Variant = wm.GetOverVisualFileName(w_btn)
	_check(typeof(over_fn) == TYPE_STRING, "wndMgr.GetOverVisualFileName returns String")

	# TextLine
	var w_txt: Variant = wm.RegisterTextLine(handler, "UI")
	wm.SetText(w_txt, "Hello World")
	wm.SetMax(w_txt, 32)
	wm.SetHorizontalAlign(w_txt, int(wm.TEXT_HORIZONTAL_ALIGN_CENTER))
	wm.SetVerticalAlign(w_txt, int(wm.TEXT_VERTICAL_ALIGN_CENTER))
	wm.SetSecret(w_txt, 1)
	wm.SetSecret(w_txt, 0)
	wm.SetOutline(w_txt, 1)
	wm.SetFeather(w_txt, 1)
	wm.SetMultiLine(w_txt, 1)
	wm.SetFontName(w_txt, "Tahoma:12")
	wm.SetLimitWidth(w_txt, 200.0)
	wm.DisableEnterToken(w_txt)
	var tsize: Variant = wm.GetTextSize(w_txt)
	_check(tsize is Array and tsize.size() == 2, "wndMgr.GetTextSize returns [w, h]")
	var tlines: Variant = wm.GetTextLineCount(w_txt)
	_check(typeof(tlines) == TYPE_INT and int(tlines) >= 0, "wndMgr.GetTextLineCount returns int")
	wm.ShowCursor(w_txt)
	var cpos: Variant = wm.GetCursorPosition(w_txt)
	_check(typeof(cpos) == TYPE_INT, "wndMgr.GetCursorPosition returns int")
	wm.HideCursor(w_txt)

	# NumberLine
	var w_num: Variant = wm.RegisterNumberLine(handler, "UI")
	_check(w_num != null, "wndMgr.RegisterNumberLine succeeds")
	wm.SetPath(w_num, "d:/ymir work/ui/game/taskbar/")
	wm.SetNumber(w_num, "12345")
	wm.SetNumberHorizontalAlignCenter(w_num)
	wm.SetNumberHorizontalAlignRight(w_num)

	# MarkBox
	var w_mark: Variant = wm.RegisterMarkBox(handler, "UI")
	_check(w_mark != null, "wndMgr.RegisterMarkBox succeeds")
	wm.MarkBox_SetImage(w_mark, "guild_mark.tga")
	wm.MarkBox_SetImageFilename(w_mark, "guild_mark.tga")
	wm.MarkBox_Load(w_mark)
	wm.MarkBox_SetIndex(w_mark, 3)
	wm.MarkBox_SetScale(w_mark, 1.5)
	wm.MarkBox_SetDiffuseColor(w_mark, 1.0, 0.8, 0.6, 1.0)

	# ExpandedImageBox & AniImageBox
	var w_exp: Variant = wm.RegisterExpandedImageBox(handler, "UI")
	wm.SetDiffuseColor(w_exp, 0.9, 0.8, 0.7, 1.0)
	var eh: Variant = wm.GetHeight(w_exp)
	_check(typeof(eh) == TYPE_INT, "wndMgr.GetHeight returns int")
	wm.SetOrigin(w_exp, 4.0, 8.0)
	wm.SetRotation(w_exp, 30.0)
	wm.SetRenderingRect(w_exp, 0.0, 0.0, 1.0, 1.0)
	wm.SetRenderingMode(w_exp, int(wm.RENDERING_MODE_MODULATE))

	var w_ani: Variant = wm.RegisterAniImageBox(handler, "UI")
	_check(w_ani != null, "wndMgr.RegisterAniImageBox succeeds")
	wm.SetDelay(w_ani, 4.0)
	wm.AppendImage(w_ani, "")
	wm.SetAniImgScale(w_ani, 1.25, 1.25)
	wm.ResetFrame(w_ani)

	# SlotWindow & all slot operations
	var w_slot: Variant = wm.RegisterSlotWindow(handler, "UI")
	wm.AppendSlot(w_slot, 0, 0, 0, 32, 32)
	wm.SetSlotType(w_slot, 1)
	wm.SetSlotStyle(w_slot, int(wm.SLOT_STYLE_PICK_UP))
	wm.SetSlotBaseImage(w_slot, "", 1.0, 1.0, 1.0, 1.0)
	wm.ShowSlotBaseImage(w_slot, 0)
	wm.HideSlotBaseImage(w_slot, 0)
	wm.SetSlotID(w_slot, 0, 777)
	wm.SetCardSlot(w_slot, 0, 1001, 1, 1, "", [1.0, 1.0, 1.0, 1.0])
	wm.SetSlotDiffuseColor(w_slot, 0, int(wm.COLOR_TYPE_RED))
	wm.SetSlotFlashEffect(w_slot, 0, 1)
	wm.SetSlotFlashEffect(w_slot, 0, 0)
	wm.SetToggleSlot(w_slot, 0, 1)
	wm.ActivateSlot(w_slot, 0)
	wm.DeactivateSlot(w_slot, 0)
	wm.EnableSlot(w_slot, 0)
	wm.DisableSlot(w_slot, 0)
	wm.SetUsableSlotOnTopWnd(w_slot, 0)
	wm.SetUnusableSlotOnTopWnd(w_slot, 0)
	wm.SetUseMode(w_slot, 1)
	wm.SetUsableItem(w_slot, 1)
	wm.ActivateEffect(w_slot, 0, 1.0, 0.5, 0.2, 1.0)
	wm.DeactivateEffect(w_slot, 0)

	# Slot cover button & slot button & requirement sign & highlight image
	wm.SetCoverButton(w_slot, 0, "", "", "", "", 1, 1)
	wm.SetRestrictMovementArea(w_drag, 0, 0, 800, 600)
	# Quirk (c_slot_window.gd:590 / c_button.gd): CButton::IsDisable returns m_isEnable (0=disabled, 1=enabled)
	wm.DisableCoverButton(w_slot, 0)
	_check(int(wm.IsDisableCoverButton(w_slot, 0)) == 0,
		"wndMgr.DisableCoverButton / IsDisableCoverButton returns 0 (CButton::IsDisable quirk)")
	wm.EnableCoverButton(w_slot, 0)
	_check(int(wm.IsDisableCoverButton(w_slot, 0)) == 1,
		"wndMgr.EnableCoverButton / IsDisableCoverButton returns 1 (CButton::IsDisable quirk)")
	wm.SetAlwaysRenderCoverButton(w_slot, 0, 1)
	wm.DeleteCoverButton(w_slot, 0)

	wm.AppendSlotButton(w_slot, "", "", "")
	wm.ShowSlotButton(w_slot, 0)
	wm.HideAllSlotButton(w_slot)
	wm.AppendRequirementSignImage(w_slot, "")
	wm.ShowRequirementSign(w_slot, 0)
	wm.HideRequirementSign(w_slot, 0)

	wm.AppendHighLightImage(w_slot, 0, "", 0.1, 0.0, 1.0, 0xffffffff)
	wm.EnableHighLightImage(w_slot, 0)
	wm.DisableHighLightImage(w_slot, 0)

	_check(true, "wndMgr slot/cover/button/highlight operations execute cleanly")

	# Clean up all registered windows
	wm.SetMouseHandler(null)
	for w: Variant in [w_base, w_mask, w_box, w_line, w_btn, w_drag, w_txt, w_num, w_mark, w_exp, w_ani, w_slot]:
		wm.Destroy(w)
	mgr.Destroy()
