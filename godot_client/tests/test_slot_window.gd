extends SceneTree
## The slot windows (EterPythonLib/PythonSlotWindow.cpp CSlotWindow, PythonGridSlotWindow.cpp
## CGridSlotWindow) and the item grid (grid.cpp CGrid), built through `wndMgr` as root/ui.py
## builds them and driven by mouse input through CWindowManager.
## Run: Godot --headless --path godot_client --script res://tests/test_slot_window.gd
##
## The grid is 5 x 9 cells of 32 x 32 at (100, 50), numbered row by row from 0, as the
## inventory's (uiscript/inventorywindow.py ArrangeSlot(0, 5, 9, 32, 32, 0, 0)). Every expected
## value is computed by hand from the source lines named beside it.

const GX := 100
const GY := 50
const ITEM_A := 27001
const ITEM_B := 27002

var _failed: int = 0
var _checks: int = 0
var _log: Array = []
## The window keeps its handler weakly (CWindow.m_poHandler), as the C++ keeps a borrowed
## PyObject *; the Python object owns the window, so the test holds the handlers.
var _handlers: Array = []


## A Python-side slot window (ui.SlotWindow / ui.GridSlotWindow): records each callback.
class Handler:
	extends RefCounted
	var log: Array

	func _init(l: Array) -> void:
		log = l

	func OnSelectEmptySlot(i: int) -> void: log.append(["OnSelectEmptySlot", i])
	func OnSelectItemSlot(i: int) -> void: log.append(["OnSelectItemSlot", i])
	func OnUnselectEmptySlot(i: int) -> void: log.append(["OnUnselectEmptySlot", i])
	func OnUnselectItemSlot(i: int) -> void: log.append(["OnUnselectItemSlot", i])
	func OnUseSlot(i: int) -> void: log.append(["OnUseSlot", i])
	func OnOverInItem(i: int, v: int, id: int) -> void: log.append(["OnOverInItem", i, v, id])
	func OnOverOutItem() -> void: log.append(["OnOverOutItem"])
	func OnOverInEmptySlot(i: int) -> void: log.append(["OnOverInEmptySlot", i])
	func OnOverOutEmptySlot() -> void: log.append(["OnOverOutEmptySlot"])
	func OnPressedSlotButton(i: int) -> void: log.append(["OnPressedSlotButton", i])


## CPythonGraphic recording what the slot windows draw.
class RecordingGraphic:
	extends CPythonGraphic
	var calls: Array = []

	func SetDiffuseColor(r: Variant, g: Variant = null, b: Variant = null, a: float = 1.0) -> void:
		calls.append(["SetDiffuseColor", r, g, b, a])

	func RenderBar2d(sx: float, sy: float, ex: float, ey: float, _z: float = 0.0) -> void:
		calls.append(["RenderBar2d", int(sx), int(sy), int(ex), int(ey)])

	func RenderCoolTimeBox(fx: float, fy: float, fr: float, ft: float) -> void:
		calls.append(["RenderCoolTimeBox", fx, fy, fr, ft])


var _gfx: RecordingGraphic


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


func _fresh() -> CWindowManager:
	if CWindowManager.ms_singleton != null:
		CWindowManager.ms_singleton.m_pRootWindow.Clear()
		CWindowManager.ms_singleton = null
	var mgr := CWindowManager.new()
	wndMgr.SetScreenSize(800, 600)
	mgr.SetResolution(800, 600)
	_log.clear()
	_handlers.clear()
	_gfx = RecordingGraphic.new()
	CPythonGraphic._instance = _gfx
	return mgr


func _calls(m: String) -> Array:
	var out: Array = []
	for e: Array in _log:
		if e[0] == m:
			out.append(e)
	return out


## The centre of grid cell (x, y) on the screen.
func _cell(x: int, y: int) -> Vector2i:
	return Vector2i(GX + 32 * x + 16, GY + 32 * y + 16)


func _move_cell(x: int, y: int) -> void:
	var p := _cell(x, y)
	CWindowManager.Instance().RunMouseMove(p.x, p.y)


func _click_cell(x: int, y: int) -> void:
	var p := _cell(x, y)
	var mgr := CWindowManager.Instance()
	mgr.RunMouseMove(p.x, p.y)
	mgr.RunMouseLeftButtonDown(p.x, p.y)
	mgr.RunMouseLeftButtonUp(p.x, p.y)


## A shown 5 x 9 grid slot window with a 1 x 3 item (ITEM_A) at slot 7 (column 2, row 1).
func _grid(hd: Handler) -> Variant:
	_handlers.append(hd)
	var win: Variant = wndMgr.RegisterGridSlotWindow(hd, "UI")
	wndMgr.ArrangeSlot(win, 0, 5, 9, 32, 32, 0, 0)
	wndMgr.SetWindowPosition(win, GX, GY)
	wndMgr.Show(win)
	wndMgr.SetSlot(win, 7, ITEM_A, 1, 3, null)
	wndMgr.RefreshSlot(win)
	return win


func _run() -> void:
	test_types_and_arrange()
	test_item_occupies_cells()
	test_pick_answers_base_slot()
	test_select_handlers()
	test_attached_placement()
	test_grid_occupancy()
	test_cool_time()
	test_count_text()
	test_lock_unlock()
	test_selection()
	test_plain_slot_window()
	test_clear_all_slot()
	if CWindowManager.ms_singleton != null:
		CWindowManager.ms_singleton.m_pRootWindow.Clear()
		CWindowManager.ms_singleton = null
	CPythonGraphic._instance = null
	print("checks: %d" % _checks)
	print("RESULT: %d failed" % _failed)
	quit(0 if _failed == 0 else 1)


# Type and OnIsType chains; ArrangeGridSlot numbering and size (PythonGridSlotWindow.cpp:405).
func test_types_and_arrange() -> void:
	_fresh()
	var hd := Handler.new(_log)
	var grid: Variant = _grid(hd)
	var hs := Handler.new(_log)
	_handlers.append(hs)
	var slot: Variant = wndMgr.RegisterSlotWindow(hs, "UI")
	_check(grid.IsType(CGridSlotWindow.Type()), "grid is a CGridSlotWindow")
	_check(grid.IsType(CSlotWindow.Type()), "grid is a CSlotWindow")
	_check(grid.IsType(CWindow.Type()), "grid is a CWindow")
	_check(slot.IsType(CSlotWindow.Type()), "slot window is a CSlotWindow")
	_check(not slot.IsType(CGridSlotWindow.Type()), "slot window is not a grid")
	_eq(wndMgr.GetSlotCount(grid), 45, "5 x 9 slots")
	_eq(grid.GetWidth(), 160, "grid width")
	_eq(grid.GetHeight(), 288, "grid height")
	_eq(grid.GetGridSlotPointer(3, 2).dwSlotNumber, 13, "cell (3, 2) is slot 13")
	_eq(grid.GetGridSlotPointer(3, 2).ixPosition, 96, "cell (3, 2) x")
	_eq(grid.GetGridSlotPointer(3, 2).iyPosition, 64, "cell (3, 2) y")
	_check(grid.GetGridSlotPointer(0, 9) == null, "row 9 is outside the grid")
	_check(grid.GetGridSlotPointer(-1, 0) == null, "column -1 at row 0 wraps out (DWORD)")
	# negative control: ArrangeSlot is refused on a window that is not a grid
	_check(wndMgr.ArrangeSlot(slot, 0, 2, 2, 32, 32, 0, 0) == null, "ArrangeSlot on a slot window")
	_eq(wndMgr.GetSlotCount(slot), 0, "a plain slot window got no slots from ArrangeSlot")
	_check(wndMgr.HasSlot(grid, 44) == 1, "slot 44 exists")
	_check(wndMgr.HasSlot(grid, 45) == 0, "slot 45 does not")


# OnRefreshSlot (PythonGridSlotWindow.cpp:432): a 1 x 3 item at slot 7 marks slots 7, 12, 17.
func test_item_occupies_cells() -> void:
	_fresh()
	var grid: Variant = _grid(Handler.new(_log))
	for y: int in [1, 2, 3]:
		var s: CSlotWindow.TSlot = grid.GetGridSlotPointer(2, y)
		_eq(s.dwCenterSlotNumber, 7, "cell (2, %d) belongs to slot 7" % y)
	# Quirk kept (PythonGridSlotWindow.cpp:446-469): the pass runs column by column, so a covered
	# cell below the base gets the item index and then has it zeroed as a non-item slot.
	_eq(grid.GetGridSlotPointer(2, 1).dwItemIndex, ITEM_A, "the base cell holds the item")
	_eq(grid.GetGridSlotPointer(2, 2).dwItemIndex, 0, "a covered cell's index is zeroed again")
	_check(grid.GetGridSlotPointer(2, 1).isItem, "slot 7 is the item's base slot")
	_check(not grid.GetGridSlotPointer(2, 2).isItem, "slot 12 is covered, not an item slot")
	# negative controls: the cells around it are free
	for c: Vector2i in [Vector2i(2, 0), Vector2i(2, 4), Vector2i(1, 2), Vector2i(3, 2)]:
		var s: CSlotWindow.TSlot = grid.GetGridSlotPointer(c.x, c.y)
		_eq(s.dwCenterSlotNumber, s.dwSlotNumber, "cell %s is its own" % str(c))
		_eq(s.dwItemIndex, 0, "cell %s is empty" % str(c))
	_eq(wndMgr.GetItemIndex(grid, 7), ITEM_A, "GetItemIndex(7)")


# CSlotWindow::GetPickedSlotPointer (PythonSlotWindow.cpp:1897): the base slot's area is the
# item's placed size, and it comes first in list order.
func test_pick_answers_base_slot() -> void:
	_fresh()
	var grid: Variant = _grid(Handler.new(_log))
	for y: int in [1, 2, 3]:
		_move_cell(2, y)
		var s: CSlotWindow.TSlot = grid.GetPickedSlotPointer()
		_check(s != null and s.dwSlotNumber == 7, "pick at (2, %d) answers slot 7" % y)
	_move_cell(2, 4)
	_eq(grid.GetPickedSlotPointer().dwSlotNumber, 22, "pick below the item answers slot 22")
	_move_cell(2, 0)
	_eq(grid.GetPickedSlotPointer().dwSlotNumber, 2, "pick above the item answers slot 2")
	CWindowManager.Instance().RunMouseMove(5, 5)
	_check(grid.GetPickedSlotPointer() == null, "pick outside the grid answers nothing")
	# tooltip: OnMouseOver over the item's lowest cell (PythonSlotWindow.cpp:1373)
	_log.clear()
	_move_cell(2, 3)
	_eq(_calls("OnOverInItem"), [["OnOverInItem", 7, ITEM_A, 0]], "over the item: OnOverInItem(7)")
	_move_cell(2, 2)
	_eq(_calls("OnOverInItem").size(), 1, "over the same item again: no second OnOverInItem")
	_move_cell(0, 0)
	_eq(_calls("OnOverInEmptySlot"), [["OnOverInEmptySlot", 0]], "over an empty slot")
	_eq(_calls("OnOverInItem").size(), 1, "no OnOverInItem for an empty slot")


# CSlotWindow::OnMouseLeftButtonDown (PythonSlotWindow.cpp:1237) and the right button and the
# double click.
func test_select_handlers() -> void:
	_fresh()
	var grid: Variant = _grid(Handler.new(_log))
	_click_cell(2, 2)
	_eq(_calls("OnSelectItemSlot"), [["OnSelectItemSlot", 7]], "click on the item's middle cell")
	_eq(_calls("OnSelectEmptySlot"), [], "no empty select for the item")
	_log.clear()
	_click_cell(4, 8)
	_eq(_calls("OnSelectEmptySlot"), [["OnSelectEmptySlot", 44]], "click on an empty slot")
	_eq(_calls("OnSelectItemSlot"), [], "no item select for an empty slot")
	_log.clear()
	var mgr := CWindowManager.Instance()
	var p := _cell(2, 3)
	mgr.RunMouseMove(p.x, p.y)
	mgr.RunMouseRightButtonDown(p.x, p.y)
	_eq(_calls("OnUnselectItemSlot"), [["OnUnselectItemSlot", 7]], "right click on the item")
	mgr.RunMouseLeftButtonDoubleClick(p.x, p.y)
	_eq(_calls("OnUseSlot"), [["OnUseSlot", 7]], "double click on the item uses it")
	p = _cell(0, 0)
	mgr.RunMouseMove(p.x, p.y)
	mgr.RunMouseLeftButtonDoubleClick(p.x, p.y)
	_eq(_calls("OnUseSlot").size(), 1, "double click on an empty slot uses nothing")
	# SLOT_STATE_CANT_MOUSE_EVENT (ENABLE_SLOT_WINDOW_EX): no select at all
	_log.clear()
	wndMgr.SetCantMouseEventSlot(grid, 7)
	_click_cell(2, 1)
	_eq(_log.filter(func(e: Array) -> bool: return str(e[0]).begins_with("OnSelect")), [],
			"a slot that takes no mouse event answers nothing")
	wndMgr.SetCanMouseEventSlot(grid, 7)
	_click_cell(2, 1)
	_eq(_calls("OnSelectItemSlot"), [["OnSelectItemSlot", 7]], "mouse events back on")


# CGridSlotWindow with an attached icon: GetPickedSlotList, GetPickedSlotPointer, CheckMoving and
# the picked-area render (PythonGridSlotWindow.cpp:7-247, 473).
func test_attached_placement() -> void:
	_fresh()
	var grid: Variant = _grid(Handler.new(_log))
	var mgr := CWindowManager.Instance()
	# another 1 x 3 item, picked up from slot 30
	mgr.AttachIcon(1, ITEM_B, 30, 1, 3)
	_move_cell(2, 2)
	var area: Array = []
	_check(grid.GetPickedSlotList(1, 3, area), "an area is picked over the item")
	_eq(area.map(func(s: CSlotWindow.TSlot) -> int: return s.dwSlotNumber), [7, 12, 17],
			"the area of a 1 x 3 icon centred on (2, 2)")
	_check(not grid.CheckMoving(30, ITEM_B, area), "placing onto another item is refused")
	_eq(grid.GetPickedSlotPointer().dwSlotNumber, 7, "the drop target is the item's base slot")
	# overlapping by one cell only: centred on (2, 4) the area is 17, 22, 27
	_move_cell(2, 4)
	grid.GetPickedSlotList(1, 3, area)
	_eq(area.map(func(s: CSlotWindow.TSlot) -> int: return s.dwSlotNumber), [17, 22, 27],
			"the area centred on (2, 4)")
	_check(not grid.CheckMoving(30, ITEM_B, area), "an area overlapping one cell is refused")
	# positive control: a free column
	_move_cell(0, 4)
	grid.GetPickedSlotList(1, 3, area)
	_eq(area.map(func(s: CSlotWindow.TSlot) -> int: return s.dwSlotNumber), [15, 20, 25],
			"the area centred on (0, 4)")
	_check(grid.CheckMoving(30, ITEM_B, area), "placing onto free cells is allowed")
	# at the bottom row the area is shifted back inside the grid (rows 6 to 8), not cut
	_move_cell(0, 8)
	grid.GetPickedSlotList(1, 3, area)
	_eq(area.map(func(s: CSlotWindow.TSlot) -> int: return s.dwSlotNumber), [30, 35, 40],
			"the area at the bottom row is shifted up")
	# the item may go back where it came from
	mgr.AttachIcon(1, ITEM_A, 7, 1, 3)
	_move_cell(2, 2)
	grid.GetPickedSlotList(1, 3, area)
	_check(grid.CheckMoving(7, ITEM_A, area), "an item may be dropped on its own cells")
	# the picked-area render: red over another item, white over free cells
	mgr.AttachIcon(1, ITEM_B, 30, 1, 3)
	_move_cell(2, 2)
	_gfx.calls.clear()
	grid.OnRenderPickingSlot()
	_eq(_gfx.calls, [["SetDiffuseColor", 1.0, 0.0, 0.0, 0.5],
			["RenderBar2d", GX + 64, GY + 32, GX + 96, GY + 128]], "red area over the item")
	_move_cell(0, 4)
	_gfx.calls.clear()
	grid.OnRenderPickingSlot()
	_eq(_gfx.calls, [["SetDiffuseColor", 1.0, 1.0, 1.0, 0.5],
			["RenderBar2d", GX, GY + 96, GX + 32, GY + 192]], "white area over free cells")
	wndMgr.SetPickedAreaRender(grid, 0)
	_gfx.calls.clear()
	grid.OnRenderPickingSlot()
	_eq(_gfx.calls, [], "SetPickedAreaRender(0) draws no area")
	mgr.DeattachIcon()
	_gfx.calls.clear()
	wndMgr.SetPickedAreaRender(grid, 1)
	grid.OnRenderPickingSlot()
	_eq(_gfx.calls, [], "no area without an attached icon")


# CGrid (grid.cpp): FindBlank, Put, IsEmpty, Get.
func test_grid_occupancy() -> void:
	var g := CGrid.new(5, 9)
	_eq(g.GetSize(), 45, "CGrid size")
	_check(g.Put(7, 1, 3), "a 1 x 3 item at 7")
	for i: int in [7, 12, 17]:
		_check(not g.IsEmpty(i, 1, 1), "cell %d taken" % i)
	for i: int in [2, 22, 6, 8]:
		_check(g.IsEmpty(i, 1, 1), "cell %d free" % i)
	_check(not g.Put(12, 1, 1), "a put on a taken cell is refused")
	_check(not g.Put(2, 1, 3), "a put overlapping the item's top is refused")
	_check(not g.Put(40, 1, 3), "a put running off the bottom (row 8 + 3) is refused")
	_check(not g.Put(4, 2, 1), "a put running off the right edge is refused")
	_check(not g.Put(-1, 1, 1), "a negative position is refused")
	_check(g.Put(30, 1, 3), "a 1 x 3 at row 6 fits exactly (positive control)")
	_eq(g.FindBlank(1, 3), 0, "the first blank for 1 x 3")
	_eq(g.FindBlank(6, 1), -1, "nothing wider than the grid")
	g.Get(7, 1, 3)
	_check(g.IsEmpty(7, 1, 3), "Get frees the item's cells")
	_check(not g.IsEmpty(30, 1, 3), "the other item stays")
	g.Get(40, 1, 3)  # runs past the last row: the cells inside are freed, nothing outside
	_check(g.IsEmpty(40, 1, 1), "Get past the bottom freed the cell inside")
	g.Clear()
	_eq(g.FindBlank(5, 9), 0, "Clear empties the grid")


# SetSlotCoolTime (PythonSlotWindow.cpp:876) and its render (:1663).
func test_cool_time() -> void:
	_fresh()
	var grid: Variant = _grid(Handler.new(_log))
	wndMgr.SetSlot(grid, 0, ITEM_B, 1, 1, null)
	CTimer.Instance().UseCustomTime()
	CTimer.Instance().m_fCurrentTime = 100.0
	wndMgr.SetSlotCoolTime(grid, 7, 10.0, 2.0)
	wndMgr.SetSlotCoolTime(grid, 0, 4.0)
	wndMgr.SetSlotCoolTime(grid, 44, 10.0)  # an empty slot: its cool time is not drawn
	var s7: CSlotWindow.TSlot = grid.GetSlotPointer(7)
	_eq(s7.fStartCoolTime, 98.0, "start = now - elapsed")
	_gfx.calls.clear()
	grid.OnRender()
	var boxes: Array = _gfx.calls.filter(func(e: Array) -> bool: return e[0] == "RenderCoolTimeBox")
	_eq(boxes.size(), 2, "two cool time boxes (none for the empty slot)")
	_eq(boxes[0], ["RenderCoolTimeBox", float(GX + 16), float(GY + 16), 16.0, 0.0], "slot 0 box")
	_eq(boxes[1], ["RenderCoolTimeBox", float(GX + 64 + 16), float(GY + 32 + 16), 16.0, 0.2],
			"slot 7 box at 2 of 10 seconds")
	# slot 7 ends 0.5 s ago: the finish effect; slot 0 ended 4.5 s ago: none
	CTimer.Instance().m_fCurrentTime = 108.5
	grid.OnRender()
	_eq(s7.fCoolTime, 0.0, "slot 7's cool time ended")
	_check(s7.pFinishCoolTimeEffect != null, "the finish effect starts within a second")
	var s0: CSlotWindow.TSlot = grid.GetSlotPointer(0)
	_eq(s0.fCoolTime, 0.0, "slot 0's cool time ended")
	_check(s0.pFinishCoolTimeEffect == null, "no finish effect a second late")
	_gfx.calls.clear()
	grid.OnRender()
	_eq(_gfx.calls.filter(func(e: Array) -> bool: return e[0] == "RenderCoolTimeBox"), [],
			"no box once ended")
	# the effect's last frame reserves it; the next update frees it
	grid.ReserveDestroyCoolTimeFinishEffect(7)
	grid.OnUpdate()
	_check(s7.pFinishCoolTimeEffect == null, "the reserved finish effect is freed")


# SetSlotCount and SetSlotCountNew (PythonSlotWindow.cpp:680, :711).
func test_count_text() -> void:
	_fresh()
	var grid: Variant = _grid(Handler.new(_log))
	var s7: CSlotWindow.TSlot = grid.GetSlotPointer(7)
	_check(s7.pNumberLine == null, "no count line before a count")
	wndMgr.SetSlotCount(grid, 7, 5)
	_eq(s7.pNumberLine.m_strNumber, "5", "count 5")
	_eq(s7.pNumberLine.m_iHorizontalAlign, CWindow.HORIZONTAL_ALIGN_RIGHT, "right-aligned")
	_check(s7.pNumberLine.GetParent() == grid, "the count line's parent is the slot window")
	_check(not grid.IsChild(s7.pNumberLine), "but it is not one of its children")
	wndMgr.SetSlotCount(grid, 7, 200)
	_eq(s7.pNumberLine.m_strNumber, "200", "count 200")
	wndMgr.SetSlotCount(grid, 7, 0)
	_check(s7.pNumberLine == null, "count 0 removes the line")
	wndMgr.SetSlotCountNew(grid, 7, 0, 7)
	_eq(s7.pNumberLine.m_strNumber, "7", "grade 0")
	wndMgr.SetSlotCountNew(grid, 7, 1, 20)
	_eq(s7.pNumberLine.m_strNumber, "m20", "grade 1 is m")
	wndMgr.SetSlotCountNew(grid, 7, 2, 3)
	_eq(s7.pNumberLine.m_strNumber, "g3", "grade 2 is g")
	wndMgr.SetSlotCountNew(grid, 7, 3, 1)
	_eq(s7.pNumberLine.m_strNumber, "p", "grade 3 is p")
	wndMgr.SetSlotCountNew(grid, 7, 9, 1)
	_eq(s7.pNumberLine.m_strNumber, "", "an unknown grade draws nothing (defect fix)")
	wndMgr.SetSlotCountNew(grid, 7, 1, 0)
	_check(s7.pNumberLine == null, "count 0 removes the line")
	wndMgr.SetSlotCount(grid, 99, 5)  # no slot 99: nothing happens
	_check(grid.GetSlotPointer(99) == null, "no slot 99")


# LockSlot, UnlockSlot (PythonSlotWindow.cpp:1068) and RenderLockedSlot (:1837).
func test_lock_unlock() -> void:
	_fresh()
	var grid: Variant = _grid(Handler.new(_log))
	var s7: CSlotWindow.TSlot = grid.GetSlotPointer(7)
	wndMgr.LockSlot(grid, 7)
	wndMgr.LockSlot(grid, 44)  # an empty slot: locked, but not drawn
	_check(s7.dwState & CSlotWindow.SLOT_STATE_LOCK != 0, "slot 7 locked")
	_click_cell(2, 1)
	# the `else` binds to the inner `if`: a locked item answers OnSelectEmptySlot
	_eq(_calls("OnSelectEmptySlot"), [["OnSelectEmptySlot", 7]], "a locked item selects as empty")
	_eq(_calls("OnSelectItemSlot"), [], "a locked item is not selected as an item")
	_gfx.calls.clear()
	grid.RenderLockedSlot()
	_eq(_gfx.calls, [["SetDiffuseColor", 0.0, 0.0, 0.0, 0.5],
			["RenderBar2d", GX + 64, GY + 32, GX + 96, GY + 64]],
			"one dark bar over slot 7's own cell")
	wndMgr.UnlockSlot(grid, 7)
	_check(s7.dwState & CSlotWindow.SLOT_STATE_LOCK == 0, "slot 7 unlocked")
	_log.clear()
	_click_cell(2, 1)
	_eq(_calls("OnSelectItemSlot"), [["OnSelectItemSlot", 7]], "unlocked: selected as an item")
	_gfx.calls.clear()
	grid.RenderLockedSlot()
	_eq(_gfx.calls, [["SetDiffuseColor", 0.0, 0.0, 0.0, 0.5]], "no locked bar after unlock")
	# defect fix: legacy toggles the bit, so a second unlock locked the slot again
	wndMgr.UnlockSlot(grid, 7)
	_check(s7.dwState & CSlotWindow.SLOT_STATE_LOCK == 0, "a second unlock leaves it unlocked")
	# SetSlot of the same item resets the state (PythonSlotWindow.cpp:590)
	wndMgr.LockSlot(grid, 7)
	wndMgr.SetSlot(grid, 7, ITEM_A, 1, 3, null)
	_eq(s7.dwState, 0, "SetSlot clears the lock")


# SelectSlot and its queries (PythonSlotWindow.cpp:1120-1184).
func test_selection() -> void:
	_fresh()
	var grid: Variant = _grid(Handler.new(_log))
	wndMgr.SelectSlot(grid, 0)
	_eq(wndMgr.GetSelectedSlotCount(grid), 0, "an empty slot is not selected")
	wndMgr.SelectSlot(grid, 7)
	_eq(wndMgr.GetSelectedSlotCount(grid), 1, "the item slot is selected")
	_eq(wndMgr.IsSelectedSlot(grid, 7), 1, "isSelectedSlot(7)")
	_eq(wndMgr.GetSelectedSlotNumber(grid, 0), 7, "the first selected is 7")
	_eq(wndMgr.GetSelectedSlotNumber(grid, 1), 0xffffffff, "past the end: DWORD(-1)")
	wndMgr.SelectSlot(grid, 7)
	_eq(wndMgr.GetSelectedSlotCount(grid), 0, "a second select unselects")
	wndMgr.SelectSlot(grid, 7)
	wndMgr.ClearSelected(grid)
	_eq(wndMgr.IsSelectedSlot(grid, 7), 0, "ClearSelected")


# A plain CSlotWindow built with AppendSlot, as the quickslot and skill pages are.
func test_plain_slot_window() -> void:
	_fresh()
	var hs := Handler.new(_log)
	_handlers.append(hs)
	var win: Variant = wndMgr.RegisterSlotWindow(hs, "UI")
	wndMgr.SetWindowSize(win, 64, 96)
	wndMgr.SetWindowPosition(win, 300, 300)
	wndMgr.AppendSlot(win, 0, 0, 0, 32, 32)
	wndMgr.AppendSlot(win, 1, 32, 0, 32, 32)
	wndMgr.AppendSlot(win, 2, 32, 32, 32, 32)
	wndMgr.Show(win)
	wndMgr.SetSlot(win, 0, ITEM_B, 1, 2, null)
	# the item in slot 0 is two cells tall: its area reaches y 64
	CWindowManager.Instance().RunMouseMove(316, 350)
	_eq(win.GetPickedSlotPointer().dwSlotNumber, 0, "the tall item's area")
	CWindowManager.Instance().RunMouseMove(348, 350)
	_eq(win.GetPickedSlotPointer().dwSlotNumber, 2, "the slot beside it")
	CWindowManager.Instance().RunMouseMove(316, 380)
	_check(win.GetPickedSlotPointer() == null, "below the item's area: no slot")
	# OnMouseLeftButtonDown on no slot drops the attached icon (PythonSlotWindow.cpp:1242)
	CWindowManager.Instance().AttachIcon(1, ITEM_B, 0, 1, 1)
	CWindowManager.Instance().RunMouseLeftButtonDown(316, 380)
	_check(not CWindowManager.Instance().IsAttaching(), "a click on no slot drops the icon")
	# ClearSlot and the empty pick
	wndMgr.ClearSlot(win, 0)
	CWindowManager.Instance().RunMouseMove(316, 350)
	_check(win.GetPickedSlotPointer() == null, "a cleared slot's area is its cell again")
	_eq(wndMgr.GetItemIndex(win, 0), 0, "cleared")


# ClearAllSlot on a grid (defect fix): the grid's cells go with the slots.
func test_clear_all_slot() -> void:
	_fresh()
	var grid: Variant = _grid(Handler.new(_log))
	wndMgr.ClearAllSlot(grid)
	_eq(wndMgr.GetSlotCount(grid), 0, "no slots")
	_check(grid.GetGridSlotPointer(2, 1) == null, "no grid cell is left pointing at a slot")
	_eq(grid.m_dwxCount, 0, "the grid is empty")
	wndMgr.ArrangeSlot(grid, 0, 1, 3, 32, 32, 0, 0)
	_eq(wndMgr.GetSlotCount(grid), 3, "the grid can be arranged again")
