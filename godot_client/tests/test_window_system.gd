extends SceneTree
## The window system (EterPythonLib: CWindow and its subclasses, CWindowManager) driven through
## the `wndMgr` module as root/ui.py drives it, with mouse and key input through the window
## manager's Run* entry points and the UI canvas.
## Run: Godot --headless --path godot_client --script res://tests/test_window_system.gd
##
## Every expected rectangle is computed by hand from PythonWindow.cpp:351 CWindow::UpdateRect.

var _failed: int = 0
var _checks: int = 0
var _log: Array = []
var _handlers: Array = []


## A Python-side window object: records each call and answers what `ret` says.
class Handler:
	extends RefCounted
	var name: String
	var log: Array
	var ret: Dictionary = {}
	var on_update: Callable = Callable()

	func _init(n: String, l: Array) -> void:
		name = n
		log = l

	func _r(m: String, args: Array = []) -> Variant:
		log.append([name, m] + args)
		return ret.get(m, null)

	func OnMouseLeftButtonDown() -> Variant: return _r("OnMouseLeftButtonDown")
	func OnMouseLeftButtonUp() -> Variant: return _r("OnMouseLeftButtonUp")
	func OnMouseLeftButtonDoubleClick() -> Variant: return _r("OnMouseLeftButtonDoubleClick")
	func OnMouseRightButtonDown() -> Variant: return _r("OnMouseRightButtonDown")
	func OnMouseRightButtonUp() -> Variant: return _r("OnMouseRightButtonUp")
	func OnMouseOverIn() -> Variant: return _r("OnMouseOverIn")
	func OnMouseOverOut() -> Variant: return _r("OnMouseOverOut")
	func OnMouseWheelButtonUp() -> Variant: return _r("OnMouseWheelButtonUp")
	func OnMouseWheelButtonDown() -> Variant: return _r("OnMouseWheelButtonDown")
	func OnMoveWindow(x: int, y: int) -> Variant: return _r("OnMoveWindow", [x, y])
	func OnTop() -> Variant: return _r("OnTop")
	func OnKeyDown(k: int) -> Variant: return _r("OnKeyDown", [k])
	func OnKeyUp(k: int) -> Variant: return _r("OnKeyUp", [k])
	func OnIMEKeyDown(k: int) -> Variant: return _r("OnIMEKeyDown", [k])
	func OnIMEReturn() -> Variant: return _r("OnIMEReturn")
	func OnPressEscapeKey() -> Variant: return _r("OnPressEscapeKey")
	func OnSetFocus() -> Variant: return _r("OnSetFocus")
	func OnKillFocus() -> Variant: return _r("OnKillFocus")
	func CallEvent() -> Variant: return _r("CallEvent")
	func DownEvent() -> Variant: return _r("DownEvent")
	func ShowToolTip() -> Variant: return _r("ShowToolTip")
	func HideToolTip() -> Variant: return _r("HideToolTip")

	func OnRender() -> Variant: return _r("OnRender")

	func OnUpdate() -> Variant:
		_r("OnUpdate")
		if on_update.is_valid():
			on_update.call()
		return null


func _init() -> void:
	call_deferred("_run")


func _check(cond: bool, what: String) -> void:
	_checks += 1
	if not cond:
		_failed += 1
		printerr("FAIL: %s" % what)


func _eq(got: Variant, want: Variant, what: String) -> void:
	_checks += 1
	if typeof(got) != typeof(want) or got != want:
		_failed += 1
		printerr("FAIL: %s: got %s, want %s" % [what, str(got), str(want)])


## A fresh window manager on an 800 x 600 screen, the mouse at the screen's scale.
func _fresh() -> CWindowManager:
	_teardown()
	var mgr := CWindowManager.new()
	wndMgr.SetScreenSize(800, 600)
	mgr.SetResolution(800, 600)
	_log.clear()
	_handlers.clear()
	CWindow.g_bOutlineBoxEnable = 0
	return mgr


## Breaks the parent and child references of the last tree (CWindow::Clear), so its windows
## are freed.
func _teardown() -> void:
	if CWindowManager.ms_singleton != null:
		CWindowManager.ms_singleton.m_pRootWindow.Clear()
		CWindowManager.ms_singleton = null


func _H(n: String) -> Handler:
	var h := Handler.new(n, _log)
	_handlers.append(h)
	return h


## Registers a shown window with a handler, as ui.Window.__init__ ... Show() does.
func _window(n: String, layer: String, x: int, y: int, w: int, h: int,
		parent: Variant = null) -> Array:
	var hd := _H(n)
	var win: Variant = wndMgr.Register(hd, layer)
	wndMgr.SetName(win, n)
	if parent != null:
		wndMgr.SetParent(win, parent)
	wndMgr.SetWindowSize(win, w, h)
	wndMgr.SetWindowPosition(win, x, y)
	wndMgr.Show(win)
	return [win, hd]


func _calls(n: String, m: String) -> int:
	var c := 0
	for e: Array in _log:
		if e[0] == n and e[1] == m:
			c += 1
	return c


func _move(x: int, y: int) -> void:
	CWindowManager.Instance().RunMouseMove(x, y)


func _click(x: int, y: int) -> void:
	var mgr := CWindowManager.Instance()
	mgr.RunMouseMove(x, y)
	mgr.RunMouseLeftButtonDown(x, y)
	mgr.RunMouseLeftButtonUp(x, y)


func _run() -> void:
	test_rects_by_alignment()
	test_rects_nested_and_moved()
	test_rects_negative_width()
	test_pick_by_mouse()
	test_mouse_over_in_and_out()
	test_left_up_handler_result()
	test_key_down_handler_result()
	test_capture_and_move()
	test_lock()
	test_set_top_float_windows()
	test_destroy_while_updating_children()
	test_button_states()
	test_type_checked_casts()
	test_flags()
	await test_canvas_mouse()
	test_canvas_keys()
	test_render_order()
	_teardown()
	print("window system: %d checks" % _checks)
	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 and _checks > 0 else 1)


# PythonWindow.cpp:351 CWindow::UpdateRect for each alignment.
func test_rects_by_alignment() -> void:
	_fresh()
	var p: Variant = _window("P", "UI", 10, 20, 200, 100)[0]
	_eq(wndMgr.GetWindowRect(p), [10, 20, 200, 100], "top-level window rect")
	var lt: Variant = _window("LT", "UI", 5, 6, 50, 40, p)[0]
	_eq(wndMgr.GetWindowRect(lt), [15, 26, 50, 40], "left/top child")
	# center: 200 / 2 - 50 / 2 + 0 + 10 = 85; (100 - 40) / 2 + 0 + 20 = 50
	var cc: Variant = _window("CC", "UI", 0, 0, 50, 40, p)[0]
	wndMgr.SetWindowHorizontalAlign(cc, wndMgr.HORIZONTAL_ALIGN_CENTER)
	wndMgr.SetWindowVerticalAlign(cc, wndMgr.VERTICAL_ALIGN_CENTER)
	_eq(wndMgr.GetWindowRect(cc), [85, 50, 50, 40], "center/center child")
	# right: 200 - 60 + 10 = 150; bottom: 100 - 45 + 20 = 75 (the position is from the far edge)
	var rb: Variant = _window("RB", "UI", 60, 45, 50, 40, p)[0]
	wndMgr.SetWindowHorizontalAlign(rb, wndMgr.HORIZONTAL_ALIGN_RIGHT)
	wndMgr.SetWindowVerticalAlign(rb, wndMgr.VERTICAL_ALIGN_BOTTOM)
	_eq(wndMgr.GetWindowRect(rb), [150, 75, 50, 40], "right/bottom child")
	# center with an odd width: 200 / 2 - 51 / 2 = 100 - 25 = 75 (C truncation) + 10
	var odd: Variant = _window("ODD", "UI", 0, 0, 51, 41, p)[0]
	wndMgr.SetWindowHorizontalAlign(odd, wndMgr.HORIZONTAL_ALIGN_CENTER)
	wndMgr.SetWindowVerticalAlign(odd, wndMgr.VERTICAL_ALIGN_CENTER)
	_eq(wndMgr.GetWindowRect(odd), [85, 49, 51, 41], "center with odd size truncates")
	_eq(wndMgr.GetWindowLocalPosition(rb), [60, 45], "local position is the set position")
	_eq(wndMgr.GetWindowGlobalPosition(rb), [150, 75], "global position is the rect")
	_eq(wndMgr.GetWindowWidth(rb), 50, "width")
	_eq(wndMgr.GetWindowHeight(rb), 40, "height")
	_eq(wndMgr.GetChildCount(p), 4, "four children")
	# a top-level window centred on the layer, which has the screen's size
	var top: Variant = _window("TOP", "UI", 0, 0, 100, 50)[0]
	wndMgr.SetWindowHorizontalAlign(top, wndMgr.HORIZONTAL_ALIGN_CENTER)
	wndMgr.SetWindowVerticalAlign(top, wndMgr.VERTICAL_ALIGN_CENTER)
	_eq(wndMgr.GetWindowRect(top), [350, 275, 100, 50], "window centred on the screen")
	# negative control: a handle that is not a window
	_eq(wndMgr.GetWindowRect(null), null, "no rect for a null handle")
	_eq(wndMgr.GetWindowRect(42), null, "no rect for a number")


func test_rects_nested_and_moved() -> void:
	_fresh()
	var p: Variant = _window("P", "UI", 10, 20, 200, 100)[0]
	var c: Variant = _window("C", "UI", 5, 6, 50, 40, p)[0]
	var g: Variant = _window("G", "UI", 1, 2, 10, 10, c)[0]
	_eq(wndMgr.GetWindowRect(g), [16, 28, 10, 10], "grandchild rect")
	wndMgr.SetWindowPosition(p, 30, 40)
	_eq(wndMgr.GetWindowRect(c), [35, 46, 50, 40], "child follows its parent")
	_eq(wndMgr.GetWindowRect(g), [36, 48, 10, 10], "grandchild follows its grandparent")
	# moving to another parent recomputes on the next UpdateRect, not at SetParent
	var q: Variant = _window("Q", "UI", 300, 300, 100, 100)[0]
	wndMgr.SetParent(c, q)
	_eq(wndMgr.GetWindowRect(c), [35, 46, 50, 40], "SetParent alone keeps the rect")
	wndMgr.UpdateRect(c)
	_eq(wndMgr.GetWindowRect(c), [305, 306, 50, 40], "UpdateRect after SetParent")
	_eq(wndMgr.GetWindowRect(g), [306, 308, 10, 10], "UpdateRect reaches the children")
	_eq(wndMgr.GetChildCount(p), 0, "the old parent lost the child")
	_eq(wndMgr.GetChildCount(q), 1, "the new parent has it")


# A parent with a negative width counts its children from its right edge plus its width.
func test_rects_negative_width() -> void:
	_fresh()
	var p: Variant = _window("P", "UI", 300, 0, -100, 50)[0]
	_eq(wndMgr.GetWindowRect(p), [300, 0, -100, 50], "negative width rect")
	# left = 10 + right (200) + |-100| = 310
	var l: Variant = _window("L", "UI", 10, 0, 20, 10, p)[0]
	_eq(wndMgr.GetWindowRect(l), [310, 0, 20, 10], "left child of a negative-width parent")
	# right: |-100| - 30 = 70, + 200 + 100 = 370
	var r: Variant = _window("R", "UI", 30, 0, 20, 10, p)[0]
	wndMgr.SetWindowHorizontalAlign(r, wndMgr.HORIZONTAL_ALIGN_RIGHT)
	_eq(wndMgr.GetWindowRect(r), [370, 0, 20, 10], "right child of a negative-width parent")
	# PickWindow searches a negative-width child although the point is outside its rect
	_move(312, 5)
	_eq(wndMgr.IsIn(l), 1, "child of a negative-width window is picked")


func test_pick_by_mouse() -> void:
	_fresh()
	var a: Variant = _window("A", "UI", 100, 100, 100, 100)[0]
	var b: Variant = _window("B", "UI", 150, 150, 100, 100)[0]
	var g: Variant = _window("G", "GAME", 0, 0, 800, 600)[0]
	_move(120, 120)
	_eq(wndMgr.IsIn(a), 1, "A under the mouse")
	_eq(wndMgr.IsIn(b), 0, "B not under the mouse")
	_move(175, 175)
	_eq(wndMgr.IsIn(b), 1, "the later window is on top")
	_eq(wndMgr.IsPickedWindow(b), 1, "IsPickedWindow agrees")
	_eq(wndMgr.IsIn(a), 0, "the earlier window is under it")
	# the right and bottom edges are inside
	_move(200, 200)
	_eq(wndMgr.IsIn(b), 1, "inside B at A's corner")
	_move(250, 250)
	_eq(wndMgr.IsIn(b), 1, "right-bottom edge is inside")
	_move(251, 250)
	_eq(wndMgr.IsIn(b), 0, "one past the right edge is outside")
	_eq(wndMgr.IsIn(g), 1, "the GAME layer window is under the UI layer")
	wndMgr.Hide(b)
	_move(175, 175)
	_eq(wndMgr.IsIn(a), 1, "a hidden window is not picked")
	_eq(wndMgr.IsShow(b), 0, "IsShow after Hide")
	wndMgr.Show(b)
	wndMgr.AddFlag(b, "not_pick")
	_move(175, 175)
	_eq(wndMgr.IsIn(a), 1, "a not_pick window passes the mouse through")
	wndMgr.RemoveFlag(b, "not_pick")
	_move(175, 175)
	_eq(wndMgr.IsIn(b), 1, "picked again without not_pick")
	wndMgr.Hide(g)
	_move(700, 500)
	_eq(CWindowManager.Instance().GetPointWindow(), null, "nothing under an empty point")
	_eq(wndMgr.GetMousePosition(), [700, 500], "mouse position")
	_eq(wndMgr.GetMouseLocalPosition(a), [600, 400], "mouse position local to A")


func test_mouse_over_in_and_out() -> void:
	_fresh()
	_window("A", "UI", 0, 0, 100, 100)
	_window("B", "UI", 200, 0, 100, 100)
	_move(50, 50)
	_eq(_calls("A", "OnMouseOverIn"), 1, "over in A")
	_move(60, 50)
	_eq(_calls("A", "OnMouseOverIn"), 1, "no second over-in inside A")
	_move(250, 50)
	_eq(_calls("A", "OnMouseOverOut"), 1, "over out of A")
	_eq(_calls("B", "OnMouseOverIn"), 1, "over in B")
	_move(500, 500)
	_eq(_calls("B", "OnMouseOverOut"), 1, "over out of B to nothing")
	_eq(_calls("A", "OnMouseOverIn"), 1, "A not entered again")


# CWindowManager::RunMouseLeftButtonUp: a capture window that answers non-zero takes the release
# alone; one that answers 0 lets the window under the mouse have it too. CWindow's own
# OnMouseLeftButtonUp always answers TRUE, so a plain window takes it alone either way; the
# answer matters for windows whose class overrides it (the button returns TRUE as well).
func test_left_up_handler_result() -> void:
	_fresh()
	var ra: Array = _window("A", "UI", 0, 0, 100, 100)
	_window("B", "UI", 200, 0, 100, 100)
	(ra[1] as Handler).ret["OnMouseLeftButtonDown"] = 1
	_move(50, 50)
	CWindowManager.Instance().RunMouseLeftButtonDown(50, 50)
	_eq(_calls("A", "OnMouseLeftButtonDown"), 1, "left down reaches A")
	_move(250, 50)
	CWindowManager.Instance().RunMouseLeftButtonUp(250, 50)
	_eq(_calls("A", "OnMouseLeftButtonUp"), 1, "the capture window gets the release")
	_eq(_calls("B", "OnMouseLeftButtonUp"), 0, "CWindow::OnMouseLeftButtonUp answers TRUE")
	# no capture: the release goes to the window under the mouse
	CWindowManager.Instance().RunMouseLeftButtonUp(250, 50)
	_eq(_calls("B", "OnMouseLeftButtonUp"), 1, "with no capture, the window under the mouse")
	# the right button: CWindow::OnMouseRightButtonUp answers the handler's value
	var rc: Array = _window("C", "UI", 400, 0, 100, 100)
	var rd: Array = _window("D", "UI", 600, 0, 100, 100)
	(rc[1] as Handler).ret["OnMouseRightButtonUp"] = 0
	_move(450, 50)
	CWindowManager.Instance().RunMouseRightButtonDown(450, 50)
	_move(650, 50)
	CWindowManager.Instance().RunMouseRightButtonUp(650, 50)
	_eq(_calls("C", "OnMouseRightButtonUp"), 1, "capture gets the right release")
	_eq(_calls("D", "OnMouseRightButtonUp"), 1, "answer 0: the window under the mouse too")
	(rc[1] as Handler).ret["OnMouseRightButtonUp"] = 1
	_move(450, 50)
	CWindowManager.Instance().RunMouseRightButtonDown(450, 50)
	_move(650, 50)
	CWindowManager.Instance().RunMouseRightButtonUp(650, 50)
	_eq(_calls("C", "OnMouseRightButtonUp"), 2, "capture gets the second right release")
	_eq(_calls("D", "OnMouseRightButtonUp"), 1, "answer 1: the capture takes it alone")
	_check(rd.size() == 2, "D registered")


# CWindow::RunKeyDownEvent: the first window whose OnKeyDown answers non-zero takes the key and
# its release; 0 or a non-number passes it on.
func test_key_down_handler_result() -> void:
	_fresh()
	var ra: Array = _window("A", "UI", 0, 0, 100, 100)
	var rb: Array = _window("B", "UI", 200, 0, 100, 100)
	var ha: Handler = ra[1]
	var hb: Handler = rb[1]
	ha.ret["OnKeyDown"] = 1
	hb.ret["OnKeyDown"] = 0
	var mgr := CWindowManager.Instance()
	mgr.RunKeyDown(app.DIK_A)
	_eq(_calls("B", "OnKeyDown"), 1, "the later window is asked first")
	_eq(_calls("A", "OnKeyDown"), 1, "B answered 0, so A is asked")
	mgr.RunKeyUp(app.DIK_A)
	_eq(_calls("A", "OnKeyUp"), 1, "the release goes to the window that took the key")
	_eq(_calls("B", "OnKeyUp"), 0, "not to the one that passed")
	hb.ret["OnKeyDown"] = 1
	mgr.RunKeyDown(app.DIK_S)
	_eq(_calls("B", "OnKeyDown"), 2, "B asked again")
	_eq(_calls("A", "OnKeyDown"), 1, "B answered 1, so A is not asked")
	hb.ret["OnKeyDown"] = "yes"
	mgr.RunKeyDown(app.DIK_D)
	_eq(_calls("A", "OnKeyDown"), 2, "a non-number answer passes the key on")
	# the focused window is asked before the tree
	wndMgr.SetFocus(ra[0])
	_eq(wndMgr.IsFocus(ra[0]), 1, "A has the focus")
	_eq(_calls("A", "OnSetFocus"), 1, "OnSetFocus")
	mgr.RunKeyDown(app.DIK_F)
	_eq(_calls("B", "OnKeyDown"), 3, "focused A took the key before B")
	wndMgr.KillFocus(rb[0])
	_eq(wndMgr.IsFocus(ra[0]), 1, "KillFocus of another window keeps A's focus")
	wndMgr.KillFocus()
	_eq(wndMgr.IsFocus(ra[0]), 0, "KillFocus with no window drops it")
	_eq(_calls("A", "OnKillFocus"), 1, "OnKillFocus")


func test_capture_and_move() -> void:
	_fresh()
	var ra: Array = _window("A", "UI", 100, 100, 100, 50)
	var a: Variant = ra[0]
	wndMgr.AddFlag(a, "movable")
	_move(110, 110)
	CWindowManager.Instance().RunMouseLeftButtonDown(110, 110)
	_move(140, 130)
	_eq(wndMgr.GetWindowRect(a), [130, 120, 100, 50], "a movable window follows the drag")
	_eq(_calls("A", "OnMoveWindow"), 1, "OnMoveWindow")
	_check(_log.has(["A", "OnMoveWindow", 130, 120]), "OnMoveWindow with the new position")
	# FIX_SCREEN_WINDOW: not past the screen's edges
	_move(0, 0)
	_eq(wndMgr.GetWindowRect(a), [0, 0, 100, 50], "clamped at the top-left")
	_move(799, 599)
	_eq(wndMgr.GetWindowRect(a), [700, 550, 100, 50], "clamped at the bottom-right")
	CWindowManager.Instance().RunMouseLeftButtonUp(799, 599)
	_move(10, 10)
	_eq(wndMgr.GetWindowRect(a), [700, 550, 100, 50], "no drag after the release")
	# restrict_y keeps the y position
	wndMgr.SetWindowPosition(a, 100, 100)
	wndMgr.AddFlag(a, "restrict_y")
	_move(110, 110)
	CWindowManager.Instance().RunMouseLeftButtonDown(110, 110)
	_move(160, 300)
	_eq(wndMgr.GetWindowRect(a), [150, 100, 100, 50], "restrict_y")
	CWindowManager.Instance().RunMouseLeftButtonUp(160, 300)
	_check(wndMgr.IsDragging() == 1, "IsDragging after a long move from the pick")
	# negative control: a window without movable does not move
	var b: Variant = _window("B", "UI", 400, 400, 50, 50)[0]
	_move(410, 410)
	CWindowManager.Instance().RunMouseLeftButtonDown(410, 410)
	_move(450, 450)
	_eq(wndMgr.GetWindowRect(b), [400, 400, 50, 50], "a plain window stays")
	CWindowManager.Instance().RunMouseLeftButtonUp(450, 450)


func test_lock() -> void:
	_fresh()
	var a: Variant = _window("A", "UI", 0, 0, 100, 100)[0]
	var b: Variant = _window("B", "UI", 300, 300, 100, 100)[0]
	var bc: Variant = _window("BC", "UI", 10, 10, 20, 20, b)[0]
	wndMgr.Lock(b)
	_move(50, 50)
	_eq(wndMgr.IsIn(a), 0, "a locked manager does not pick outside the lock window")
	# CWindow::PickWindow answers the window itself wherever the point is
	_eq(wndMgr.IsIn(b), 1, "the lock window is picked wherever the mouse is")
	_move(315, 315)
	_eq(wndMgr.IsIn(bc), 1, "the lock window's child is picked")
	CWindowManager.Instance().RunKeyDown(app.DIK_Q)
	_eq(_calls("B", "OnKeyDown"), 1, "the lock window takes the keys")
	_eq(_calls("A", "OnKeyDown"), 0, "others do not")
	wndMgr.Unlock()
	_move(50, 50)
	_eq(wndMgr.IsIn(a), 1, "unlocked: A picked again")
	# a nested lock returns to the previous lock
	wndMgr.Lock(b)
	wndMgr.Lock(a)
	_move(350, 350)
	_eq(wndMgr.IsIn(a), 1, "the second lock")
	wndMgr.Unlock()
	_move(50, 50)
	_eq(wndMgr.IsIn(b), 1, "back to the first lock")
	wndMgr.Unlock()
	_move(50, 50)
	_eq(wndMgr.IsIn(a), 1, "no lock")


func test_set_top_float_windows() -> void:
	_fresh()
	var a: Variant = _window("A", "UI", 100, 100, 100, 100)[0]
	var b: Variant = _window("B", "UI", 150, 150, 100, 100)[0]
	var c: Variant = _window("C", "UI", 500, 500, 10, 10)[0]
	_move(175, 175)
	_eq(wndMgr.IsIn(b), 1, "B on top before SetTop")
	# negative control: SetTop of a window without the float flag does nothing
	wndMgr.SetTop(a)
	_move(175, 175)
	_eq(wndMgr.IsIn(b), 1, "SetTop ignores a non-float window")
	_eq(_calls("A", "OnTop"), 0, "no OnTop for a non-float window")
	wndMgr.AddFlag(a, "float")
	wndMgr.SetTop(a)
	_move(175, 175)
	_eq(wndMgr.IsIn(a), 1, "a float window comes to the top")
	_eq(_calls("A", "OnTop"), 1, "OnTop")
	var layer: CWindow = (a as CWindow).GetParent()
	_eq(layer.m_pChildList, [b, c, a], "the list order after SetTop")
	# a click on a float window under another brings it up (SetTopUIWindow)
	wndMgr.AddFlag(b, "float")
	_click(230, 230)
	_eq(layer.m_pChildList, [c, a, b], "the clicked float window is on top")
	_move(175, 175)
	_eq(wndMgr.IsIn(b), 1, "B picked on top again")
	# a window in the GAME layer is not brought up by a click
	var g: Variant = _window("G", "GAME", 0, 0, 50, 50)[0]
	var g2: Variant = _window("G2", "GAME", 0, 0, 50, 50)[0]
	wndMgr.AddFlag(g, "float")
	_click(10, 10)
	_eq((g as CWindow).GetParent().m_pChildList, [g, g2], "only the UI layer comes to the top")
	_eq(wndMgr.IsIn(g2), 1, "G2 still on top")


# CWindow::Update keeps going through the children when one of them destroys another: the
# destroyed one is hidden at once and leaves the list at the parent's next Update.
func test_destroy_while_updating_children() -> void:
	_fresh()
	var p: Variant = _window("P", "UI", 0, 0, 300, 300)[0]
	var r1: Array = _window("C1", "UI", 0, 0, 10, 10, p)
	var r2: Array = _window("C2", "UI", 20, 0, 10, 10, p)
	var r3: Array = _window("C3", "UI", 40, 0, 10, 10, p)
	var c2: Variant = r2[0]
	_move(25, 5)
	_eq(wndMgr.IsIn(c2), 1, "C2 under the mouse")
	(r1[1] as Handler).on_update = func() -> void: wndMgr.Destroy(c2)
	CWindowManager.Instance().Update()
	_eq(_calls("C1", "OnUpdate"), 1, "C1 updated")
	_eq(_calls("C2", "OnUpdate"), 0, "the destroyed C2 is not updated")
	_eq(_calls("C3", "OnUpdate"), 1, "C3 after it is still updated")
	_eq(wndMgr.GetChildCount(p), 3, "C2 is reserved, not yet removed")
	_eq(CWindowManager.Instance().GetPointWindow(), null, "the destroyed window is no longer pointed")
	_eq(wndMgr.IsShow(c2), 0, "the destroyed window is hidden")
	(r1[1] as Handler).on_update = Callable()
	CWindowManager.Instance().Update()
	_eq(wndMgr.GetChildCount(p), 2, "C2 removed at the next Update")
	_eq(_calls("C3", "OnUpdate"), 2, "C3 updated again")
	# destroying outside an update removes at once
	wndMgr.Destroy(r3[0])
	_eq(wndMgr.GetChildCount(p), 1, "destroy outside Update removes at once")
	# a destroyed window's handler is no longer called
	_move(25, 5)
	_eq(_calls("C2", "OnMouseOverIn"), 1, "only the over-in before the destroy")
	_eq(wndMgr.Destroy(null), null, "Destroy of a null handle is an error")


# Real UI images the VFS serves (15x15 each); MISSING_SUB names no file.
const UP_SUB := "d:/ymir work/ui/public/close_button_01.sub"
const OVER_SUB := "d:/ymir work/ui/public/close_button_02.sub"
const DOWN_SUB := "d:/ymir work/ui/public/close_button_03.sub"
const DISABLE_SUB := "d:/ymir work/ui/public/close_button_01.sub"
const MISSING_SUB := "d:/ymir work/ui/public/no_such_button.sub"


# The name a resource keeps: CResourceManager::__GetFileCRC's form.
static func _ResName(c_szFileName: String) -> String:
	return CResourceManager.__GetFileCRC(c_szFileName)


func test_button_states() -> void:
	_fresh()
	var hd := _H("BTN")
	var btn: Variant = wndMgr.RegisterButton(hd, "UI")
	_check(btn is CButton, "RegisterButton makes a CButton")
	wndMgr.SetUpVisual(btn, UP_SUB)
	wndMgr.SetOverVisual(btn, OVER_SUB)
	wndMgr.SetDownVisual(btn, DOWN_SUB)
	wndMgr.SetDisableVisual(btn, DISABLE_SUB)
	wndMgr.SetWindowPosition(btn, 100, 100)
	wndMgr.Show(btn)
	var b: CButton = btn
	_eq(wndMgr.GetWindowRect(btn), [100, 100, 15, 15], "the button takes its image's size")
	_eq(wndMgr.GetUpVisualFileName(btn), _ResName(UP_SUB), "up visual name")
	_eq(wndMgr.GetDownVisualFileName(btn), _ResName(DOWN_SUB), "down visual name")
	_check(b.m_pcurVisual == b.m_upVisual, "up at first")
	_move(105, 105)
	_check(b.m_pcurVisual == b.m_overVisual, "over when the mouse is on it")
	_eq(_calls("BTN", "ShowToolTip"), 1, "ShowToolTip on over-in")
	_eq(_calls("BTN", "OnMouseOverIn"), 0, "no handler OnMouseOverIn (Quirk)")
	CWindowManager.Instance().RunMouseLeftButtonDown(105, 105)
	_check(b.m_pcurVisual == b.m_downVisual, "down on press")
	_eq(wndMgr.IsDown(btn), 1, "IsDown while pressed")
	_eq(_calls("BTN", "DownEvent"), 1, "DownEvent")
	CWindowManager.Instance().RunMouseLeftButtonUp(105, 105)
	_check(b.m_pcurVisual == b.m_overVisual, "over after release on it")
	_eq(wndMgr.IsDown(btn), 0, "not down after release")
	_eq(_calls("BTN", "CallEvent"), 1, "CallEvent on release")
	_move(300, 300)
	_check(b.m_pcurVisual == b.m_upVisual, "up when the mouse leaves")
	_eq(_calls("BTN", "HideToolTip"), 1, "HideToolTip")
	_eq(_calls("BTN", "OnMouseOverOut"), 1, "OnMouseOverOut")
	wndMgr.Disable(btn)
	_check(b.m_pcurVisual == b.m_disableVisual, "disable visual")
	_eq(wndMgr.IsDisable(btn), 0, "IsDisable answers 0 for a disabled button (Quirk)")
	_click(105, 105)
	_eq(_calls("BTN", "DownEvent"), 1, "a disabled button takes no press")
	_eq(_calls("BTN", "CallEvent"), 1, "a disabled button sends no event")
	_check(b.m_pcurVisual == b.m_disableVisual, "a disabled button keeps its visual")
	wndMgr.Enable(btn)
	_check(b.m_pcurVisual == b.m_upVisual, "up after Enable")
	_eq(wndMgr.IsDisable(btn), 1, "IsDisable answers 1 for an enabled button (Quirk)")
	_click(105, 105)
	_eq(_calls("BTN", "CallEvent"), 2, "enabled again: the click sends its event")
	wndMgr.Down(btn)
	_check(b.m_pcurVisual == b.m_downVisual and wndMgr.IsDown(btn) == 1, "Down() from Python")
	wndMgr.SetUp(btn)
	_check(b.m_pcurVisual == b.m_upVisual and wndMgr.IsDown(btn) == 0, "SetUp() from Python")
	# a missing image is still set, as CButton::SetUpVisual sets the pointer before its
	# IsEmpty check, but the size stays; a visual never set has no name
	wndMgr.SetUpVisual(btn, MISSING_SUB)
	_eq(wndMgr.GetUpVisualFileName(btn), _ResName(MISSING_SUB), "a missing image is still named")
	_eq(wndMgr.GetWindowRect(btn), [100, 100, 15, 15], "a missing image keeps the size")
	var hd2 := _H("BTN2")
	var btn2: Variant = wndMgr.RegisterButton(hd2, "UI")
	_eq(wndMgr.GetDownVisualFileName(btn2), "", "a visual never set has no name")
	# the radio button stays down after the release; the toggle button toggles
	var rd: Variant = wndMgr.RegisterRadioButton(_H("RADIO"), "UI")
	wndMgr.SetUpVisual(rd, UP_SUB)
	wndMgr.SetDownVisual(rd, DOWN_SUB)
	wndMgr.SetWindowPosition(rd, 400, 100)
	wndMgr.Show(rd)
	_click(405, 105)
	_eq(wndMgr.IsDown(rd), 1, "a radio button stays down")
	var tg: Variant = wndMgr.RegisterToggleButton(_H("TOGGLE"), "UI")
	wndMgr.SetUpVisual(tg, UP_SUB)
	wndMgr.SetDownVisual(tg, DOWN_SUB)
	wndMgr.SetWindowPosition(tg, 500, 100)
	wndMgr.Show(tg)
	_click(505, 105)
	_eq(wndMgr.IsDown(tg), 1, "a toggle button goes down on the first click")
	_click(505, 105)
	_eq(wndMgr.IsDown(tg), 0, "and up on the second")


func test_type_checked_casts() -> void:
	_fresh()
	var w: Variant = _window("W", "UI", 0, 0, 10, 10)[0]
	var t: Variant = wndMgr.RegisterTextLine(_H("T"), "UI")
	wndMgr.SetText(t, "hello")
	_eq(wndMgr.GetText(t), "hello", "a text line keeps its text")
	_eq(wndMgr.SetText(w, "x"), null, "SetText on a plain window is refused")
	_eq(wndMgr.GetText(w), null, "GetText on a plain window is refused")
	_eq(wndMgr.GetLineHeight(t), [12], "GetLineHeight is a one-element tuple (default 12)")
	wndMgr.SetLineHeight(t, 20)
	_eq(wndMgr.GetLineHeight(t), [20], "GetLineHeight after SetLineHeight")
	_eq(wndMgr.IsDown(w), null, "IsDown on a plain window is refused")
	_eq(wndMgr.SetSlot(w, 0, 1, 1, 1, null), null, "a slot function on a plain window is refused")
	_eq(wndMgr.ArrangeSlot(w, 0, 1, 1, 32, 32, 0, 0), null, "ArrangeSlot on a plain window")
	_eq(wndMgr.LoadImage(w, UP_SUB), null, "LoadImage on a plain window is refused")
	var img: Variant = wndMgr.RegisterImageBox(_H("I"), "UI")
	wndMgr.LoadImage(img, UP_SUB)
	_eq(wndMgr.GetWidth(img), 15, "an image box has its image's width")
	_eq(wndMgr.GetWindowWidth(img), 15, "and the window too")
	_eq(wndMgr.LoadImage(img, MISSING_SUB), null, "a missing image raises")
	# an expanded image box is also an image box for the C++ casts
	var ex: Variant = wndMgr.RegisterExpandedImageBox(_H("E"), "UI")
	wndMgr.LoadImage(ex, UP_SUB)
	_eq(wndMgr.GetWidth(ex), 15, "GetWidth on an expanded image box")
	_eq(wndMgr.SetScale(img, 2.0, 2.0), null, "SetScale on a plain image box is refused")
	# SetColor: a Bar3D takes three colours (Defect fix: its type check works)
	var b3: Variant = wndMgr.RegisterBar3D(_H("B3"), "UI")
	wndMgr.SetColor(b3, 0x11223344, 0x55667788, 0x0A0B0C0D)
	var kBar3D: CBar3D = b3
	_eq([kBar3D.m_dwLeftColor, kBar3D.m_dwRightColor, kBar3D.m_dwCenterColor],
			[0x11223344, 0x55667788, 0x0A0B0C0D], "Bar3D colours")
	_eq(wndMgr.SetColor(b3, 1), null, "a Bar3D needs three colours")
	var bar: Variant = wndMgr.RegisterBar(_H("BAR"), "UI")
	wndMgr.SetColor(bar, 0x7f102030)
	_eq((bar as CBar).m_dwColor, 0x7f102030, "Bar colour")
	# SetFontColor with three floats packs A=255, R, G, B
	wndMgr.SetFontColor(t, 1.0, 0.5, 0.0)
	_eq((t as CTextLine).m_TextInstance.m_dwTextColor, 0xFFFF7F00, "SetFontColor(r, g, b)")
	_eq(wndMgr.SetFontColor(t, 1.0, 0.5), null, "SetFontColor with two numbers is refused")
	# Register on a layer that does not exist is refused (Defect fix)
	_eq(wndMgr.Register(_H("X"), "NO_SUCH_LAYER"), null, "unknown layer")


func test_flags() -> void:
	_fresh()
	var w: Variant = _window("W", "UI", 0, 0, 10, 10)[0]
	var win: CWindow = w
	wndMgr.AddFlag(w, "MOVABLE")
	_check(win.IsFlag(CWindow.FLAG_MOVABLE), "AddFlag ignores case")
	# Defect fix: RemoveFlag spells the flag as AddFlag does
	wndMgr.RemoveFlag(w, "movable")
	_check(not win.IsFlag(CWindow.FLAG_MOVABLE), "RemoveFlag movable")
	wndMgr.AddFlag(w, "rtl")
	_eq(wndMgr.IsRTL(w), 1, "rtl")
	wndMgr.AddFlag(w, "ltr")
	_eq(wndMgr.IsRTL(w), 0, "ltr removes rtl")
	var before: int = win.m_dwFlag
	wndMgr.AddFlag(w, "no_such_flag")
	_eq(win.m_dwFlag, before, "an unknown flag changes nothing")


# UICanvas: the window procedure's mouse rules and the two keyboard paths.
func test_canvas_mouse() -> void:
	# ELTimer_GetMSec - m_dwLButtonDownTime < 300 with the time at 0: in the first 300 ms of the
	# clock any press near (0, 0) would be a double click, in the original as here.
	while Time.get_ticks_msec() < UICanvas.c_DoubleClickTime + 100:
		await create_timer(0.1).timeout
	_fresh()
	var ra: Array = _window("A", "UI", 100, 100, 100, 100)
	var canvas := UICanvas.new()
	canvas.OnMouseMove(150, 150)
	_eq(wndMgr.IsIn(ra[0]), 1, "the canvas moves the mouse")
	canvas._MouseButton(_mb(MOUSE_BUTTON_LEFT, true, 150, 150))
	canvas._MouseButton(_mb(MOUSE_BUTTON_LEFT, false, 150, 150))
	canvas._MouseButton(_mb(MOUSE_BUTTON_LEFT, true, 154, 146))
	canvas._MouseButton(_mb(MOUSE_BUTTON_LEFT, false, 154, 146))
	_eq(_calls("A", "OnMouseLeftButtonDown"), 1, "the double click does not run a down first")
	_eq(_calls("A", "OnMouseLeftButtonDoubleClick"), 1, "a second press within 4 px is a double click")
	_eq(_calls("A", "OnMouseLeftButtonUp"), 2, "both releases")
	# a third press is a plain down again (the double click reset the time)
	canvas._MouseButton(_mb(MOUSE_BUTTON_LEFT, true, 154, 146))
	canvas._MouseButton(_mb(MOUSE_BUTTON_LEFT, false, 154, 146))
	_eq(_calls("A", "OnMouseLeftButtonDown"), 2, "the third press is a down")
	# 5 px away is not a double click (abs < 5)
	canvas._MouseButton(_mb(MOUSE_BUTTON_LEFT, true, 159, 146))
	canvas._MouseButton(_mb(MOUSE_BUTTON_LEFT, false, 159, 146))
	_eq(_calls("A", "OnMouseLeftButtonDown"), 3, "5 px away is a new down")
	_eq(_calls("A", "OnMouseLeftButtonDoubleClick"), 1, "no second double click")
	# a release the canvas did not see go down is dropped
	canvas._MouseButton(_mb(MOUSE_BUTTON_LEFT, false, 150, 150))
	_eq(_calls("A", "OnMouseLeftButtonUp"), 4, "a release with no capture is dropped")
	# the wheel goes to the top window of the UI layer
	(ra[1] as Handler).ret["OnMouseWheelButtonUp"] = 1
	canvas._MouseButton(_mb(MOUSE_BUTTON_WHEEL_UP, true, 150, 150))
	canvas._MouseButton(_mb(MOUSE_BUTTON_WHEEL_DOWN, true, 150, 150))
	_eq(_calls("A", "OnMouseWheelButtonUp"), 1, "wheel up")
	_eq(_calls("A", "OnMouseWheelButtonDown"), 1, "wheel down")
	_check(canvas.OnMouseWheel(120), "the window took the wheel")
	# the bool overload of PyCallClassMemberFunc counts a non-number answer as true (Quirk):
	# a handler that answers None still takes the wheel from the camera
	_check(canvas.OnMouseWheel(-120), "OnMouseWheelButtonDown answered None: taken")
	ra[1] = null
	_teardown()
	_fresh()
	_check(not canvas.OnMouseWheel(-120), "no top window: the camera takes the wheel")
	canvas.free()


func _mb(button: MouseButton, pressed: bool, x: int, y: int) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.button_index = button
	e.pressed = pressed
	e.position = Vector2(x, y)
	return e


func _key(key: Key, pressed: bool, echo: bool = false, unicode: int = 0) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = key
	e.physical_keycode = key
	e.pressed = pressed
	e.echo = echo
	e.unicode = unicode
	return e


func test_canvas_keys() -> void:
	_fresh()
	var ra: Array = _window("A", "UI", 0, 0, 100, 100)
	(ra[1] as Handler).ret["OnKeyDown"] = 1
	(ra[1] as Handler).ret["OnPressEscapeKey"] = 1
	var canvas := UICanvas.new()
	ime.ms_pEvent = CWindowManager.Instance()
	wndMgr.SetFocus(ra[0])
	canvas._Key(_key(KEY_ESCAPE, true))
	_eq(_calls("A", "OnPressEscapeKey"), 0, "DirectInput keys wait for the frame")
	_eq(_calls("A", "OnIMEKeyDown"), 1, "WM_KEYDOWN at once")
	_check(_log.has(["A", "OnIMEKeyDown", 0x1B]), "VK_ESCAPE")
	canvas.UpdateKeyboard()
	_eq(_calls("A", "OnPressEscapeKey"), 1, "Escape runs RunPressEscapeKey")
	_check(_log.has(["A", "OnKeyDown", app.DIK_ESCAPE]), "then RunKeyDown with DIK_ESCAPE")
	var iEsc: int = _log.find(["A", "OnPressEscapeKey"])
	var iKey: int = _log.find(["A", "OnKeyDown", app.DIK_ESCAPE])
	_check(iEsc >= 0 and iEsc < iKey, "escape before key down")
	# an autorepeat is a WM_KEYDOWN, not a DirectInput key down
	canvas._Key(_key(KEY_ESCAPE, true, true))
	canvas.UpdateKeyboard()
	_eq(_calls("A", "OnKeyDown"), 1, "no key down for an autorepeat")
	_eq(_calls("A", "OnIMEKeyDown"), 2, "an IME key down for it")
	canvas._Key(_key(KEY_ESCAPE, false))
	canvas.UpdateKeyboard()
	_check(_log.has(["A", "OnKeyUp", app.DIK_ESCAPE]), "key up to the window that took the key")
	# letters: DIK by position, VK by ASCII
	canvas._Key(_key(KEY_A, true, false, 0x61))
	canvas.UpdateKeyboard()
	_check(_log.has(["A", "OnKeyDown", app.DIK_A]), "DIK_A")
	_check(_log.has(["A", "OnIMEKeyDown", 0x41]), "VK 'A'")
	# Enter reaches the IME as WM_CHAR 13, which runs the return event on the focused window
	(ra[1] as Handler).ret["OnIMEReturn"] = 1
	canvas._Key(_key(KEY_ENTER, true))
	_eq(_calls("A", "OnIMEReturn"), 1, "Enter: the IME return event")
	# a right-hand modifier has its own DIK code
	var rctrl := _key(KEY_CTRL, true)
	rctrl.location = KEY_LOCATION_RIGHT
	_eq(UICanvas.GetDIK(rctrl), 0x9D, "DIK_RCONTROL")
	_eq(UICanvas.GetDIK(_key(KEY_CTRL, true)), app.DIK_LCONTROL, "DIK_LCONTROL")
	_eq(UICanvas.GetDIK(_key(KEY_UP, true)), app.DIK_UP, "DIK_UP")
	_eq(UICanvas.GetDIK(_key(KEY_F1, true)), app.DIK_F1, "DIK_F1")
	_eq(UICanvas.GetVK(_key(KEY_LEFT, true)), app.VK_LEFT, "VK_LEFT")
	var ctrlv := _key(KEY_V, true)
	ctrlv.ctrl_pressed = true
	_eq(UICanvas.GetChar(ctrlv), 0x16, "Ctrl+V is WM_CHAR 0x16")
	canvas.free()


# CWindow::Render: layers in order, children in list order, a hidden window and its children
# skipped; the handler's OnRender runs before the window's own scaling is applied.
func test_render_order() -> void:
	_fresh()
	_window("G", "GAME", 0, 0, 10, 10)
	var u1: Variant = _window("U1", "UI", 0, 0, 10, 10)[0]
	var u2: Variant = _window("U2", "UI", 0, 0, 10, 10)[0]
	_window("U2C", "UI", 0, 0, 5, 5, u2)
	var hidden: Variant = _window("H", "UI", 0, 0, 10, 10)[0]
	_window("HC", "UI", 0, 0, 5, 5, hidden)
	_window("T", "TOP_MOST", 0, 0, 10, 10)
	wndMgr.Hide(hidden)
	wndMgr.AddFlag(u1, "float")
	wndMgr.SetTop(u1)
	_log.clear()
	CWindowManager.Instance().Render()
	var order: Array = []
	for e: Array in _log:
		if e[1] == "OnRender":
			order.append(e[0])
	_eq(order, ["G", "U2", "U2C", "U1", "T"], "render order")
