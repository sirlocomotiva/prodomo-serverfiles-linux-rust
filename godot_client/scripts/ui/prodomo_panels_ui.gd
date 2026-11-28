class_name ProdomoPanelsUI
extends PanelContainer
## Prodomo 5.3 v4/v5 Feature Hub (draggable tabbed PanelContainer).
## Tabs: Switchbot, Private Shop, Cube Renewal, Biologist, Dungeons,
## Battle Pass, and Events & Daily (7-Day Daily Gifts, Live Events,
## Kingdom War Scoreboard, World Boss Ranking).

signal closed()

const COL_BG := Color(0.075, 0.068, 0.062, 0.96)
const COL_BG_INNER := Color(0.05, 0.045, 0.042, 0.96)
const COL_CARD := Color(0.095, 0.085, 0.075, 0.96)
const COL_TITLE_BG := Color(0.14, 0.11, 0.08, 0.98)
const COL_BORDER := Color(0.54, 0.43, 0.27, 0.95)
const COL_BORDER_DIM := Color(0.32, 0.26, 0.18, 0.9)
const COL_BORDER_SEL := Color(1.0, 0.84, 0.34, 1.0)
const COL_GOLD := Color(1.0, 0.86, 0.42)
const COL_GREEN := Color(0.45, 0.95, 0.55)
const COL_RED := Color(0.95, 0.38, 0.34)

const SWITCHBOT_BONUS_POOL: Array[Dictionary] = [
	{"type": 1, "name": "Max HP", "max_val": 2000},
	{"type": 15, "name": "Critical Hit %", "max_val": 10},
	{"type": 16, "name": "Piercing Hit %", "max_val": 10},
	{"type": 17, "name": "Strong vs Half-Humans", "max_val": 10},
	{"type": 53, "name": "Attack Value", "max_val": 50},
	{"type": 63, "name": "Strong vs Monsters", "max_val": 20},
	{"type": 92, "name": "Strong vs Metins", "max_val": 15},
	{"type": 93, "name": "Strong vs Bosses", "max_val": 15},
]

const ELEMENT_COLORS: Dictionary = {
	"Fire": Color(1.0, 0.42, 0.22),
	"Ice": Color(0.42, 0.84, 1.0),
	"Darkness": Color(0.75, 0.45, 1.0),
	"Wind": Color(0.46, 0.96, 0.62),
	"Lightning": Color(1.0, 0.90, 0.32),
	"Earth": Color(0.84, 0.68, 0.42),
}

const EMPIRE_NAMES: Dictionary = {1: "Shinsoo", 2: "Chunjo", 3: "Jinno"}
const EMPIRE_COLORS: Dictionary = {
	1: Color(0.95, 0.34, 0.28),
	2: Color(0.96, 0.85, 0.32),
	3: Color(0.36, 0.68, 1.0),
}

var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO

var _tabs: TabContainer
var _multifarm_btn: Button

# Switchbot state & UI
var _sb_active_slot: int = 0
var _sb_slot_btns: Array[Button] = []
var _sb_inv_opt: OptionButton
var _sb_inv_cells: Array[int] = []
var _sb_item_icon: TextureRect
var _sb_item_title: Label
var _sb_status_lbl: Label
var _sb_bonuses_vbox: VBoxContainer
var _sb_targets_vbox: VBoxContainer
var _sb_toggle_btn: Button

# Private Shop state & UI
var _ps_search_edit: LineEdit
var _ps_results_vbox: VBoxContainer
var _ps_title_edit: LineEdit
var _ps_status_lbl: Label
var _ps_stash_lbl: Label
var _ps_toggle_btn: Button
var _ps_add_opt: OptionButton
var _ps_add_cells: Array[int] = []
var _ps_price_spin: SpinBox
var _ps_my_items_vbox: VBoxContainer

# Cube Renewal state & UI
var _cube_category: String = "All"
var _cube_selected_idx: int = 0
var _cube_cat_btns: Dictionary = {}
var _cube_list_vbox: VBoxContainer
var _cube_detail_vbox: VBoxContainer

# Biologist UI
var _bio_current_vbox: VBoxContainer
var _bio_chain_vbox: VBoxContainer

# Dungeons UI
var _dungeons_vbox: VBoxContainer

# Battle Pass UI
var _bp_header_lbl: Label
var _bp_list_vbox: VBoxContainer

# Events & Daily UI
var _daily_grid: GridContainer
var _events_vbox: VBoxContainer
var _kw_vbox: VBoxContainer
var _wb_vbox: VBoxContainer


func _ready() -> void:
	name = "ProdomoPanelsUI"
	visible = false
	custom_minimum_size = Vector2(680, 520)
	position = Vector2(210, 96)
	add_theme_stylebox_override("panel", _make_box(COL_BG, COL_BORDER, 2, 5))
	_build_ui()
	_connect_signals()
	refresh_all()


func _connect_signals() -> void:
	if ProdomoSystems != null:
		ProdomoSystems.switchbot_updated.connect(refresh_switchbot)
		ProdomoSystems.private_shop_updated.connect(refresh_private_shop)
		ProdomoSystems.biologist_updated.connect(refresh_biologist)
		ProdomoSystems.battle_pass_updated.connect(refresh_battle_pass)
		ProdomoSystems.dungeon_info_updated.connect(refresh_dungeons)
		ProdomoSystems.events_updated.connect(refresh_events_and_daily)
		ProdomoSystems.daily_gift_updated.connect(refresh_events_and_daily)
		ProdomoSystems.world_boss_updated.connect(refresh_events_and_daily)
		ProdomoSystems.multifarm_changed.connect(_on_multifarm_changed)
	if PlayerState != null:
		PlayerState.inventory_changed.connect(_on_inventory_or_stats_changed)
		PlayerState.stats_changed.connect(_on_inventory_or_stats_changed)


func _on_inventory_or_stats_changed() -> void:
	refresh_switchbot()
	refresh_private_shop()
	refresh_cube()


func open_tab(tab_name: String) -> void:
	if _tabs != null:
		var needle := tab_name.to_lower()
		for i in range(_tabs.get_tab_count()):
			var t := _tabs.get_tab_title(i).to_lower()
			if t == needle or t.contains(needle):
				_tabs.current_tab = i
				break
	refresh_all()
	show()


func refresh_all() -> void:
	_on_multifarm_changed(ProdomoSystems.multifarm_active if ProdomoSystems != null else true)
	refresh_switchbot()
	refresh_private_shop()
	refresh_cube()
	refresh_biologist()
	refresh_dungeons()
	refresh_battle_pass()
	refresh_events_and_daily()


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	add_child(root)

	# Draggable Title Bar
	var title_bar := PanelContainer.new()
	title_bar.add_theme_stylebox_override("panel", _make_box(COL_TITLE_BG, COL_BORDER, 1, 2))
	title_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	title_bar.gui_input.connect(_on_title_gui_input)
	root.add_child(title_bar)

	var title_hbox := HBoxContainer.new()
	title_hbox.add_theme_constant_override("separation", 8)
	title_bar.add_child(title_hbox)

	var title_lbl := Label.new()
	title_lbl.text = "Prodomo 5.3 — Feature Hub"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_color_override("font_color", COL_GOLD)
	title_lbl.add_theme_font_size_override("font_size", 14)
	title_hbox.add_child(title_lbl)

	_multifarm_btn = Button.new()
	_multifarm_btn.text = "MultiFarm: ON"
	_multifarm_btn.custom_minimum_size = Vector2(115, 22)
	_multifarm_btn.add_theme_font_size_override("font_size", 10)
	_multifarm_btn.pressed.connect(func() -> void:
		ProdomoSystems.toggle_multifarm()
	)
	title_hbox.add_child(_multifarm_btn)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(24, 22)
	close_btn.add_theme_font_size_override("font_size", 11)
	close_btn.add_theme_stylebox_override("normal", _make_box(Color(0.28, 0.09, 0.08, 0.95), COL_BORDER, 1, 2))
	close_btn.pressed.connect(func() -> void:
		hide()
		closed.emit()
	)
	title_hbox.add_child(close_btn)

	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tabs.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_DIM, 1, 3))
	root.add_child(_tabs)

	_build_switchbot_tab()
	_build_private_shop_tab()
	_build_cube_tab()
	_build_biologist_tab()
	_build_dungeons_tab()
	_build_battle_pass_tab()
	_build_events_daily_tab()


func _on_multifarm_changed(active: bool) -> void:
	if _multifarm_btn == null:
		return
	_multifarm_btn.text = "MultiFarm: ON" if active else "MultiFarm: OFF"
	_multifarm_btn.add_theme_color_override("font_color", COL_GREEN if active else COL_RED)


# ==============================================================================
# TAB 1: SWITCHBOT
# ==============================================================================
func _build_switchbot_tab() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Switchbot"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(vbox)

	# 5 Slot Selector Tabs
	var slot_bar := HBoxContainer.new()
	slot_bar.add_theme_constant_override("separation", 5)
	vbox.add_child(slot_bar)
	for i in range(5):
		var btn := Button.new()
		btn.text = "Slot %d" % (i + 1)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 28)
		btn.add_theme_font_size_override("font_size", 11)
		var idx_copy := i
		btn.pressed.connect(func() -> void:
			_sb_active_slot = idx_copy
			refresh_switchbot()
		)
		slot_bar.add_child(btn)
		_sb_slot_btns.append(btn)

	# Assign Inventory Equipment row
	var assign_row := HBoxContainer.new()
	assign_row.add_theme_constant_override("separation", 6)
	vbox.add_child(assign_row)

	var pick_lbl := Label.new()
	pick_lbl.text = "Equipment Item:"
	pick_lbl.add_theme_font_size_override("font_size", 11)
	assign_row.add_child(pick_lbl)

	_sb_inv_opt = OptionButton.new()
	_sb_inv_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	assign_row.add_child(_sb_inv_opt)

	var assign_btn := Button.new()
	assign_btn.text = "Bind Slot"
	assign_btn.custom_minimum_size = Vector2(82, 26)
	assign_btn.pressed.connect(_on_sb_bind_pressed)
	assign_row.add_child(assign_btn)

	var clear_btn := Button.new()
	clear_btn.text = "Clear"
	clear_btn.custom_minimum_size = Vector2(58, 26)
	clear_btn.pressed.connect(func() -> void:
		if _sb_active_slot < ProdomoSystems.switchbot_slots.size():
			ProdomoSystems.switchbot_slots[_sb_active_slot]["active"] = false
			ProdomoSystems.assign_switchbot_slot(_sb_active_slot, -1)
	)
	assign_row.add_child(clear_btn)

	# Current Item + Current Bonuses vs Target Bonuses split
	var split := HBoxContainer.new()
	split.add_theme_constant_override("separation", 10)
	vbox.add_child(split)

	# Left card: Bound Item & Live 5 Bonuses
	var left_card := PanelContainer.new()
	left_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_card.add_theme_stylebox_override("panel", _make_box(COL_CARD, COL_BORDER_DIM, 1, 3))
	split.add_child(left_card)
	var left_v := VBoxContainer.new()
	left_v.add_theme_constant_override("separation", 5)
	left_card.add_child(left_v)

	var item_hdr := HBoxContainer.new()
	item_hdr.add_theme_constant_override("separation", 8)
	left_v.add_child(item_hdr)

	var icon_box := PanelContainer.new()
	icon_box.custom_minimum_size = Vector2(44, 44)
	icon_box.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER, 1, 2))
	item_hdr.add_child(icon_box)
	_sb_item_icon = TextureRect.new()
	_sb_item_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sb_item_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_box.add_child(_sb_item_icon)

	var item_meta := VBoxContainer.new()
	item_meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	item_hdr.add_child(item_meta)
	_sb_item_title = Label.new()
	_sb_item_title.add_theme_color_override("font_color", COL_GOLD)
	_sb_item_title.add_theme_font_size_override("font_size", 12)
	item_meta.add_child(_sb_item_title)
	_sb_status_lbl = Label.new()
	_sb_status_lbl.add_theme_font_size_override("font_size", 11)
	item_meta.add_child(_sb_status_lbl)

	var cur_b_hdr := Label.new()
	cur_b_hdr.text = "Current Item Bonuses (1-5):"
	cur_b_hdr.add_theme_font_size_override("font_size", 11)
	cur_b_hdr.add_theme_color_override("font_color", Color(0.80, 0.78, 0.70))
	left_v.add_child(cur_b_hdr)

	_sb_bonuses_vbox = VBoxContainer.new()
	_sb_bonuses_vbox.add_theme_constant_override("separation", 3)
	left_v.add_child(_sb_bonuses_vbox)

	# Right card: Target Bonuses Config
	var right_card := PanelContainer.new()
	right_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_card.add_theme_stylebox_override("panel", _make_box(COL_CARD, COL_BORDER_DIM, 1, 3))
	split.add_child(right_card)
	var right_v := VBoxContainer.new()
	right_v.add_theme_constant_override("separation", 5)
	right_card.add_child(right_v)

	var tgt_hdr := Label.new()
	tgt_hdr.text = "Target Bonuses (Stops when matched)"
	tgt_hdr.add_theme_color_override("font_color", COL_GOLD)
	tgt_hdr.add_theme_font_size_override("font_size", 12)
	right_v.add_child(tgt_hdr)

	_sb_targets_vbox = VBoxContainer.new()
	_sb_targets_vbox.add_theme_constant_override("separation", 5)
	right_v.add_child(_sb_targets_vbox)

	# Start/Stop button
	_sb_toggle_btn = Button.new()
	_sb_toggle_btn.text = "Start Switchbot"
	_sb_toggle_btn.custom_minimum_size = Vector2(0, 34)
	_sb_toggle_btn.add_theme_font_size_override("font_size", 13)
	_sb_toggle_btn.add_theme_color_override("font_color", COL_GOLD)
	_sb_toggle_btn.add_theme_stylebox_override("normal", _make_box(Color(0.22, 0.17, 0.08, 0.98), COL_BORDER_SEL, 1, 3))
	_sb_toggle_btn.pressed.connect(func() -> void:
		ProdomoSystems.toggle_switchbot(_sb_active_slot)
	)
	vbox.add_child(_sb_toggle_btn)


func _on_sb_bind_pressed() -> void:
	var sel := _sb_inv_opt.selected
	if sel < 0 or sel >= _sb_inv_cells.size():
		return
	var cell := _sb_inv_cells[sel]
	ProdomoSystems.assign_switchbot_slot(_sb_active_slot, cell)


func refresh_switchbot() -> void:
	if _sb_inv_opt == null or ProdomoSystems == null:
		return
	# Refresh slot buttons
	for i in range(mini(_sb_slot_btns.size(), ProdomoSystems.switchbot_slots.size())):
		var sl: Dictionary = ProdomoSystems.switchbot_slots[i]
		var cell: int = int(sl.get("inv_cell", -1))
		var active: bool = bool(sl.get("active", false))
		var matched: bool = bool(sl.get("matched", false))
		var tag := "RUN" if active else ("OK" if matched else ("SET" if cell >= 0 else "-"))
		var btn := _sb_slot_btns[i]
		btn.text = "Slot %d [%s]" % [i + 1, tag]
		if i == _sb_active_slot:
			btn.add_theme_stylebox_override("normal", _make_box(Color(0.28, 0.21, 0.10, 0.98), COL_BORDER_SEL, 1, 2))
			btn.add_theme_color_override("font_color", COL_GOLD)
		else:
			btn.add_theme_stylebox_override("normal", _make_box(COL_CARD, COL_BORDER_DIM, 1, 2))
			btn.add_theme_color_override("font_color", COL_GREEN if active else Color(0.82, 0.78, 0.70))

	# Populate equippable inventory items dropdown
	var prev_cell := _sb_inv_cells[_sb_inv_opt.selected] if (_sb_inv_opt.selected >= 0 and _sb_inv_opt.selected < _sb_inv_cells.size()) else -1
	_sb_inv_opt.clear()
	_sb_inv_cells.clear()
	var keys := PlayerState.inventory.keys()
	keys.sort()
	var restore_idx := 0
	for raw_c in keys:
		var c: int = int(raw_c)
		var it: Dictionary = PlayerState.inventory[c]
		var vnum: int = int(it.get("vnum", 0))
		if ItemDB.get_wear_slot_for_item(vnum) < 0:
			continue
		if c == prev_cell:
			restore_idx = _sb_inv_cells.size()
		_sb_inv_cells.append(c)
		_sb_inv_opt.add_item("[%d] %s" % [c, ItemDB.get_item_name(vnum)])
	if _sb_inv_cells.is_empty():
		_sb_inv_opt.add_item("(No equippable items in Inventory)")
	else:
		_sb_inv_opt.selected = restore_idx

	# Active slot details
	var sl: Dictionary = ProdomoSystems.switchbot_slots[_sb_active_slot]
	var bound_cell: int = int(sl.get("inv_cell", -1))
	var is_active: bool = bool(sl.get("active", false))
	var is_matched: bool = bool(sl.get("matched", false))
	var rolls: int = int(sl.get("rolls", 0))

	for ch in _sb_bonuses_vbox.get_children():
		ch.queue_free()

	if bound_cell >= 0 and PlayerState.inventory.has(bound_cell):
		var item: Dictionary = PlayerState.inventory[bound_cell]
		var vnum: int = int(item.get("vnum", 0))
		_sb_item_icon.texture = ItemDB.get_item_icon(vnum)
		_sb_item_title.text = "%s (Cell %d)" % [ItemDB.get_item_name(vnum), bound_cell]
		if is_active:
			_sb_status_lbl.text = "ROLLING... (Rolls: %d)" % rolls
			_sb_status_lbl.add_theme_color_override("font_color", COL_GOLD)
		elif is_matched:
			_sb_status_lbl.text = "TARGET MATCHED! (Rolls: %d)" % rolls
			_sb_status_lbl.add_theme_color_override("font_color", COL_GREEN)
		else:
			_sb_status_lbl.text = "IDLE (Rolls: %d)" % rolls
			_sb_status_lbl.add_theme_color_override("font_color", Color(0.76, 0.74, 0.68))

		var attrs: Array = item.get("attrs", [])
		for b_idx in range(5):
			var bl := Label.new()
			bl.add_theme_font_size_override("font_size", 11)
			if b_idx < attrs.size() and attrs[b_idx] is Dictionary:
				var a: Dictionary = attrs[b_idx]
				var at: int = int(a.get("type", 0))
				var av: int = int(a.get("value", 0))
				bl.text = "%d. %s +%d" % [b_idx + 1, ItemDB.get_apply_name(at), av]
				bl.add_theme_color_override("font_color", Color(0.55, 0.85, 1.0))
			else:
				bl.text = "%d. (Empty bonus slot)" % (b_idx + 1)
				bl.add_theme_color_override("font_color", Color(0.48, 0.46, 0.42))
			_sb_bonuses_vbox.add_child(bl)
		_sb_toggle_btn.disabled = false
		_sb_toggle_btn.text = "Stop Switchbot (Slot %d)" % (_sb_active_slot + 1) if is_active else "Start Switchbot (Slot %d)" % (_sb_active_slot + 1)
	else:
		_sb_item_icon.texture = null
		_sb_item_title.text = "No Item Assigned to Slot %d" % (_sb_active_slot + 1)
		_sb_status_lbl.text = "Pick an equipment item above or Alt+Click in Inventory"
		_sb_status_lbl.add_theme_color_override("font_color", Color(0.68, 0.65, 0.58))
		_sb_toggle_btn.disabled = true
		_sb_toggle_btn.text = "Assign an Item First"

	# Target bonuses editor
	for ch in _sb_targets_vbox.get_children():
		ch.queue_free()
	var targets: Array = sl.get("target_bonuses", [])
	for t_idx in range(targets.size()):
		var tb: Dictionary = targets[t_idx]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		_sb_targets_vbox.add_child(row)

		var opt := OptionButton.new()
		opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cur_type: int = int(tb.get("type", 1))
		var sel_i := 0
		for p_i in range(SWITCHBOT_BONUS_POOL.size()):
			var bp: Dictionary = SWITCHBOT_BONUS_POOL[p_i]
			opt.add_item(str(bp["name"]))
			if int(bp["type"]) == cur_type:
				sel_i = p_i
		opt.selected = sel_i
		var ti := t_idx
		var slot_ref := _sb_active_slot
		opt.item_selected.connect(func(new_i: int) -> void:
			var picked: Dictionary = SWITCHBOT_BONUS_POOL[new_i]
			ProdomoSystems.switchbot_slots[slot_ref]["target_bonuses"][ti]["type"] = int(picked["type"])
		)
		row.add_child(opt)

		var spin := SpinBox.new()
		spin.min_value = 1
		spin.max_value = 3000
		spin.step = 1
		spin.value = int(tb.get("min_val", 10))
		spin.custom_minimum_size = Vector2(78, 0)
		spin.value_changed.connect(func(v: float) -> void:
			ProdomoSystems.switchbot_slots[slot_ref]["target_bonuses"][ti]["min_val"] = int(v)
		)
		row.add_child(spin)


# ==============================================================================
# TAB 2: PRIVATE SHOP (Offline Market Search + My Offline Shop)
# ==============================================================================
func _build_private_shop_tab() -> void:
	var hbox := HBoxContainer.new()
	hbox.name = "Private Shop"
	hbox.add_theme_constant_override("separation", 8)
	_tabs.add_child(hbox)

	# Left: Market Search
	var left_panel := PanelContainer.new()
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.25
	left_panel.add_theme_stylebox_override("panel", _make_box(COL_CARD, COL_BORDER_DIM, 1, 3))
	hbox.add_child(left_panel)

	var left_v := VBoxContainer.new()
	left_v.add_theme_constant_override("separation", 6)
	left_panel.add_child(left_v)

	var sh_hdr := Label.new()
	sh_hdr.text = "Offline Market Search"
	sh_hdr.add_theme_color_override("font_color", COL_GOLD)
	sh_hdr.add_theme_font_size_override("font_size", 12)
	left_v.add_child(sh_hdr)

	var search_bar := HBoxContainer.new()
	search_bar.add_theme_constant_override("separation", 4)
	left_v.add_child(search_bar)

	_ps_search_edit = LineEdit.new()
	_ps_search_edit.placeholder_text = "Search item name or seller..."
	_ps_search_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ps_search_edit.text_changed.connect(func(_t: String) -> void: _refresh_private_shop_search())
	search_bar.add_child(_ps_search_edit)

	var reset_btn := Button.new()
	reset_btn.text = "Clear"
	reset_btn.pressed.connect(func() -> void:
		_ps_search_edit.text = ""
		_refresh_private_shop_search()
	)
	search_bar.add_child(reset_btn)

	var res_scroll := ScrollContainer.new()
	res_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	res_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	left_v.add_child(res_scroll)

	_ps_results_vbox = VBoxContainer.new()
	_ps_results_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ps_results_vbox.add_theme_constant_override("separation", 4)
	res_scroll.add_child(_ps_results_vbox)

	# Right: My Offline Shop
	var right_panel := PanelContainer.new()
	right_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_panel.add_theme_stylebox_override("panel", _make_box(COL_CARD, COL_BORDER_DIM, 1, 3))
	hbox.add_child(right_panel)

	var right_v := VBoxContainer.new()
	right_v.add_theme_constant_override("separation", 6)
	right_panel.add_child(right_v)

	var my_hdr := Label.new()
	my_hdr.text = "My Offline Private Shop"
	my_hdr.add_theme_color_override("font_color", COL_GOLD)
	my_hdr.add_theme_font_size_override("font_size", 12)
	right_v.add_child(my_hdr)

	_ps_title_edit = LineEdit.new()
	_ps_title_edit.placeholder_text = "Shop Title..."
	_ps_title_edit.text_changed.connect(func(t: String) -> void:
		ProdomoSystems.my_private_shop["title"] = t
	)
	right_v.add_child(_ps_title_edit)

	var stat_row := HBoxContainer.new()
	right_v.add_child(stat_row)
	_ps_status_lbl = Label.new()
	_ps_status_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ps_status_lbl.add_theme_font_size_override("font_size", 11)
	stat_row.add_child(_ps_status_lbl)

	_ps_toggle_btn = Button.new()
	_ps_toggle_btn.text = "Open Shop"
	_ps_toggle_btn.pressed.connect(func() -> void:
		var is_open: bool = bool(ProdomoSystems.my_private_shop.get("open", false))
		ProdomoSystems.my_private_shop["open"] = not is_open
		PlayerState.push_chat(PlayerState.ChatType.INFO, "[Private Shop] '%s' is now %s." % [
			str(ProdomoSystems.my_private_shop.get("title", "Shop")),
			"OPEN" if not is_open else "CLOSED"
		])
		ProdomoSystems.private_shop_updated.emit()
	)
	stat_row.add_child(_ps_toggle_btn)

	var stash_row := HBoxContainer.new()
	right_v.add_child(stash_row)
	_ps_stash_lbl = Label.new()
	_ps_stash_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ps_stash_lbl.add_theme_font_size_override("font_size", 11)
	_ps_stash_lbl.add_theme_color_override("font_color", COL_GOLD)
	stash_row.add_child(_ps_stash_lbl)

	var wd_btn := Button.new()
	wd_btn.text = "Withdraw"
	wd_btn.pressed.connect(func() -> void:
		var stash: int = int(ProdomoSystems.my_private_shop.get("gold_stash", 0))
		if stash > 0:
			PlayerState.set_gold(PlayerState.gold + stash)
			ProdomoSystems.my_private_shop["gold_stash"] = 0
			PlayerState.push_chat(PlayerState.ChatType.INFO, "[Private Shop] Withdrew %s Yang." % _format_number(stash))
			ProdomoSystems.private_shop_updated.emit()
	)
	stash_row.add_child(wd_btn)

	# Add item from inventory to own shop
	var add_lbl := Label.new()
	add_lbl.text = "List Item From Inventory:"
	add_lbl.add_theme_font_size_override("font_size", 10)
	add_lbl.add_theme_color_override("font_color", Color(0.76, 0.74, 0.68))
	right_v.add_child(add_lbl)

	_ps_add_opt = OptionButton.new()
	right_v.add_child(_ps_add_opt)

	var price_row := HBoxContainer.new()
	price_row.add_theme_constant_override("separation", 4)
	right_v.add_child(price_row)

	_ps_price_spin = SpinBox.new()
	_ps_price_spin.min_value = 100
	_ps_price_spin.max_value = 999999999
	_ps_price_spin.step = 1000
	_ps_price_spin.value = 50000
	_ps_price_spin.suffix = " Yang"
	_ps_price_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	price_row.add_child(_ps_price_spin)

	var list_btn := Button.new()
	list_btn.text = "List"
	list_btn.custom_minimum_size = Vector2(56, 0)
	list_btn.pressed.connect(_on_ps_list_item_pressed)
	price_row.add_child(list_btn)

	var my_scroll := ScrollContainer.new()
	my_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	my_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	right_v.add_child(my_scroll)

	_ps_my_items_vbox = VBoxContainer.new()
	_ps_my_items_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ps_my_items_vbox.add_theme_constant_override("separation", 3)
	my_scroll.add_child(_ps_my_items_vbox)


func refresh_private_shop() -> void:
	if _ps_results_vbox == null or ProdomoSystems == null:
		return
	_refresh_private_shop_search()

	var shop: Dictionary = ProdomoSystems.my_private_shop
	if _ps_title_edit.text.is_empty():
		_ps_title_edit.text = str(shop.get("title", "Prodomo Offline Shop"))
	var is_open: bool = bool(shop.get("open", false))
	_ps_status_lbl.text = "Status: OPEN" if is_open else "Status: CLOSED"
	_ps_status_lbl.add_theme_color_override("font_color", COL_GREEN if is_open else Color(0.75, 0.72, 0.65))
	_ps_toggle_btn.text = "Close Shop" if is_open else "Open Shop"
	_ps_stash_lbl.text = "Stash: %s Yang" % _format_number(int(shop.get("gold_stash", 0)))

	# Populate inventory dropdown
	_ps_add_opt.clear()
	_ps_add_cells.clear()
	var keys := PlayerState.inventory.keys()
	keys.sort()
	for raw_c in keys:
		var c: int = int(raw_c)
		var it: Dictionary = PlayerState.inventory[c]
		var vnum: int = int(it.get("vnum", 0))
		_ps_add_cells.append(c)
		_ps_add_opt.add_item("[%d] %s x%d" % [c, ItemDB.get_item_name(vnum), int(it.get("count", 1))])
	if _ps_add_cells.is_empty():
		_ps_add_opt.add_item("(Inventory empty)")

	for ch in _ps_my_items_vbox.get_children():
		ch.queue_free()
	var my_items: Array = shop.get("items", [])
	for i in range(my_items.size()):
		var entry: Dictionary = my_items[i]
		var vnum: int = int(entry.get("vnum", 0))
		var cnt: int = int(entry.get("count", 1))
		var price: int = int(entry.get("price", 0))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		_ps_my_items_vbox.add_child(row)

		var icon := TextureRect.new()
		icon.texture = ItemDB.get_item_icon(vnum)
		icon.custom_minimum_size = Vector2(24, 24)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)

		var lbl := Label.new()
		lbl.text = "%s x%d (%s Y)" % [ItemDB.get_item_name(vnum), cnt, _format_number(price)]
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 10)
		row.add_child(lbl)

		var rem := Button.new()
		rem.text = "Remove"
		rem.add_theme_font_size_override("font_size", 9)
		var idx_copy := i
		rem.pressed.connect(func() -> void:
			var arr: Array = ProdomoSystems.my_private_shop["items"]
			if idx_copy < arr.size():
				var removed: Dictionary = arr[idx_copy]
				var slot := PlayerState.find_empty_inventory_slot(ItemDB.get_item_size(int(removed["vnum"])))
				if slot < 0:
					PlayerState.push_chat(PlayerState.ChatType.INFO, "Inventory full!")
					return
				arr.remove_at(idx_copy)
				PlayerState.set_inventory_item(slot, removed.get("raw_item", {
					"vnum": int(removed["vnum"]), "count": int(removed["count"]),
					"sockets": [0, 0, 0, 0, 0, 0], "attrs": [], "refine_elem": 0, "transmutation": 0
				}))
				ProdomoSystems.private_shop_updated.emit()
		)
		row.add_child(rem)


func _refresh_private_shop_search() -> void:
	for ch in _ps_results_vbox.get_children():
		ch.queue_free()

	var q := _ps_search_edit.text.strip_edges().to_lower()
	var results := ProdomoSystems.private_shop_search_results
	var shown := 0
	for i in range(results.size()):
		var listing: Dictionary = results[i]
		var vnum: int = int(listing.get("vnum", 0))
		var iname := ItemDB.get_item_name(vnum)
		var seller: String = str(listing.get("seller", "Shop"))
		if not q.is_empty() and not iname.to_lower().contains(q) and not seller.to_lower().contains(q):
			continue
		shown += 1

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_DIM, 1, 2))
		_ps_results_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)

		var icon := TextureRect.new()
		icon.texture = ItemDB.get_item_icon(vnum)
		icon.custom_minimum_size = Vector2(30, 30)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)

		var meta := VBoxContainer.new()
		meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(meta)

		var top := Label.new()
		var cnt: int = int(listing.get("count", 1))
		top.text = "%s x%d" % [iname, cnt]
		top.add_theme_font_size_override("font_size", 11)
		top.add_theme_color_override("font_color", COL_GOLD)
		meta.add_child(top)

		var price: int = int(listing.get("price", 0))
		var sub := Label.new()
		sub.text = "Seller: %s | %s Yang" % [seller, _format_number(price)]
		sub.add_theme_font_size_override("font_size", 10)
		sub.add_theme_color_override("font_color", Color(0.76, 0.74, 0.68))
		meta.add_child(sub)

		var buy_btn := Button.new()
		buy_btn.text = "Buy"
		buy_btn.custom_minimum_size = Vector2(54, 24)
		buy_btn.disabled = PlayerState.gold < price
		var list_idx := i
		buy_btn.pressed.connect(func() -> void:
			_buy_private_shop_listing(list_idx)
		)
		row.add_child(buy_btn)

	if shown == 0:
		var empty := Label.new()
		empty.text = "No matching offline shop listings."
		empty.add_theme_font_size_override("font_size", 11)
		empty.add_theme_color_override("font_color", Color(0.65, 0.62, 0.56))
		_ps_results_vbox.add_child(empty)


func _buy_private_shop_listing(list_idx: int) -> void:
	if list_idx < 0 or list_idx >= ProdomoSystems.private_shop_search_results.size():
		return
	var listing: Dictionary = ProdomoSystems.private_shop_search_results[list_idx]
	var vnum: int = int(listing.get("vnum", 0))
	var cnt: int = maxi(1, int(listing.get("count", 1)))
	var price: int = int(listing.get("price", 0))
	if PlayerState.gold < price:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "Not enough Yang!")
		return
	var slot := PlayerState.find_empty_inventory_slot(ItemDB.get_item_size(vnum))
	if slot < 0:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "Inventory is full!")
		return
	PlayerState.set_gold(PlayerState.gold - price)
	PlayerState.set_inventory_item(slot, {
		"vnum": vnum, "count": cnt, "sockets": [0, 0, 0, 0, 0, 0], "attrs": [], "refine_elem": 0, "transmutation": 0
	})
	ProdomoSystems.private_shop_search_results.remove_at(list_idx)
	PlayerState.push_chat(PlayerState.ChatType.INFO, "[Private Shop] Bought %dx %s for %s Yang!" % [
		cnt, ItemDB.get_item_name(vnum), _format_number(price)
	])
	ProdomoSystems.private_shop_updated.emit()


func _on_ps_list_item_pressed() -> void:
	var sel := _ps_add_opt.selected
	if sel < 0 or sel >= _ps_add_cells.size():
		return
	var cell := _ps_add_cells[sel]
	if not PlayerState.inventory.has(cell):
		return
	var raw_item: Dictionary = PlayerState.inventory[cell].duplicate(true)
	var vnum: int = int(raw_item.get("vnum", 0))
	var cnt: int = maxi(1, int(raw_item.get("count", 1)))
	var price := int(_ps_price_spin.value)
	var my_items: Array = ProdomoSystems.my_private_shop["items"]
	my_items.append({
		"slot": my_items.size(),
		"vnum": vnum,
		"count": cnt,
		"price": price,
		"raw_item": raw_item,
	})
	PlayerState.set_inventory_item(cell, {})
	ProdomoSystems.my_private_shop["open"] = true
	PlayerState.push_chat(PlayerState.ChatType.INFO, "[Private Shop] Listed %dx %s for %s Yang." % [
		cnt, ItemDB.get_item_name(vnum), _format_number(price)
	])
	ProdomoSystems.private_shop_updated.emit()


# ==============================================================================
# TAB 3: CUBE RENEWAL
# ==============================================================================
func _build_cube_tab() -> void:
	var vbox := VBoxContainer.new()
	vbox.name = "Cube Renewal"
	vbox.add_theme_constant_override("separation", 6)
	_tabs.add_child(vbox)

	# Category Filter row
	var cat_bar := HBoxContainer.new()
	cat_bar.add_theme_constant_override("separation", 4)
	vbox.add_child(cat_bar)
	for cat in ["All", "Weapons", "Armors", "Potions", "Accessories"]:
		var btn := Button.new()
		btn.text = cat
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.add_theme_font_size_override("font_size", 11)
		var cat_copy: String = cat
		btn.pressed.connect(func() -> void:
			_cube_category = cat_copy
			refresh_cube()
		)
		cat_bar.add_child(btn)
		_cube_cat_btns[cat] = btn

	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 8)
	vbox.add_child(split)

	var list_scroll := ScrollContainer.new()
	list_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	split.add_child(list_scroll)

	_cube_list_vbox = VBoxContainer.new()
	_cube_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cube_list_vbox.add_theme_constant_override("separation", 4)
	list_scroll.add_child(_cube_list_vbox)

	var detail_card := PanelContainer.new()
	detail_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_card.add_theme_stylebox_override("panel", _make_box(COL_CARD, COL_BORDER_DIM, 1, 3))
	split.add_child(detail_card)

	_cube_detail_vbox = VBoxContainer.new()
	_cube_detail_vbox.add_theme_constant_override("separation", 6)
	detail_card.add_child(_cube_detail_vbox)


func refresh_cube() -> void:
	if _cube_list_vbox == null or ProdomoSystems == null:
		return
	for cat in _cube_cat_btns.keys():
		var b: Button = _cube_cat_btns[cat]
		if str(cat) == _cube_category:
			b.add_theme_stylebox_override("normal", _make_box(Color(0.28, 0.21, 0.10, 0.98), COL_BORDER_SEL, 1, 2))
			b.add_theme_color_override("font_color", COL_GOLD)
		else:
			b.add_theme_stylebox_override("normal", _make_box(COL_CARD, COL_BORDER_DIM, 1, 2))
			b.add_theme_color_override("font_color", Color(0.8, 0.76, 0.68))

	for ch in _cube_list_vbox.get_children():
		ch.queue_free()

	var recipes := ProdomoSystems.cube_recipes
	var filtered_indices: Array[int] = []
	for i in range(recipes.size()):
		var r: Dictionary = recipes[i]
		if _cube_category != "All" and str(r.get("category", "")) != _cube_category:
			continue
		filtered_indices.append(i)

	if not filtered_indices.is_empty() and not (_cube_selected_idx in filtered_indices):
		_cube_selected_idx = filtered_indices[0]

	for i in filtered_indices:
		var r: Dictionary = recipes[i]
		var res_vnum: int = int(r.get("result_vnum", 0))
		var res_cnt: int = int(r.get("result_count", 1))
		var chance: int = int(r.get("chance", 100))

		var card := PanelContainer.new()
		var is_sel := i == _cube_selected_idx
		card.add_theme_stylebox_override("panel", _make_box(
			Color(0.18, 0.14, 0.09, 0.98) if is_sel else COL_BG_INNER,
			COL_BORDER_SEL if is_sel else COL_BORDER_DIM, 1, 2
		))
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		var idx_copy := i
		card.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed:
				_cube_selected_idx = idx_copy
				refresh_cube()
		)
		_cube_list_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)

		var icon := TextureRect.new()
		icon.texture = ItemDB.get_item_icon(res_vnum)
		icon.custom_minimum_size = Vector2(30, 30)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(icon)

		var meta := VBoxContainer.new()
		meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		meta.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(meta)

		var nl := Label.new()
		nl.text = "%s x%d" % [ItemDB.get_item_name(res_vnum), res_cnt]
		nl.add_theme_font_size_override("font_size", 11)
		nl.add_theme_color_override("font_color", COL_GOLD)
		nl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		meta.add_child(nl)

		var sl := Label.new()
		sl.text = "[%s] Chance: %d%% | %s Yang" % [str(r.get("category", "")), chance, _format_number(int(r.get("gold", 0)))]
		sl.add_theme_font_size_override("font_size", 10)
		sl.add_theme_color_override("font_color", Color(0.75, 0.72, 0.65))
		sl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		meta.add_child(sl)

	# Detail panel for selected recipe
	for ch in _cube_detail_vbox.get_children():
		ch.queue_free()

	if _cube_selected_idx < 0 or _cube_selected_idx >= recipes.size():
		return
	var rec: Dictionary = recipes[_cube_selected_idx]
	var rv: int = int(rec.get("result_vnum", 0))
	var rc: int = int(rec.get("result_count", 1))
	var gold_cost: int = int(rec.get("gold", 0))
	var chance_pct: int = int(rec.get("chance", 100))

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	_cube_detail_vbox.add_child(hdr)

	var r_icon := TextureRect.new()
	r_icon.texture = ItemDB.get_item_icon(rv)
	r_icon.custom_minimum_size = Vector2(44, 44)
	r_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr.add_child(r_icon)

	var r_meta := VBoxContainer.new()
	r_meta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(r_meta)
	var r_name := Label.new()
	r_name.text = "%s x%d" % [ItemDB.get_item_name(rv), rc]
	r_name.add_theme_font_size_override("font_size", 13)
	r_name.add_theme_color_override("font_color", COL_GOLD)
	r_meta.add_child(r_name)
	var r_sub := Label.new()
	r_sub.text = "Success Rate: %d%%   |   Cost: %s Yang" % [chance_pct, _format_number(gold_cost)]
	r_sub.add_theme_font_size_override("font_size", 11)
	r_sub.add_theme_color_override("font_color", COL_GREEN if PlayerState.gold >= gold_cost else COL_RED)
	r_meta.add_child(r_sub)

	var mat_hdr := Label.new()
	mat_hdr.text = "Required Materials:"
	mat_hdr.add_theme_font_size_override("font_size", 11)
	mat_hdr.add_theme_color_override("font_color", Color(0.82, 0.78, 0.70))
	_cube_detail_vbox.add_child(mat_hdr)

	var mats: Array = rec.get("materials", [])
	var has_all_mats := PlayerState.gold >= gold_cost
	for raw_m in mats:
		var mat: Dictionary = raw_m
		var mv: int = int(mat.get("vnum", 0))
		var mreq: int = int(mat.get("count", 1))
		var mhave := _count_inventory_vnum(mv)
		if mhave < mreq:
			has_all_mats = false

		var mrow := HBoxContainer.new()
		mrow.add_theme_constant_override("separation", 6)
		_cube_detail_vbox.add_child(mrow)

		var micon := TextureRect.new()
		micon.texture = ItemDB.get_item_icon(mv)
		micon.custom_minimum_size = Vector2(26, 26)
		micon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		micon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mrow.add_child(micon)

		var mname := Label.new()
		mname.text = ItemDB.get_item_name(mv)
		mname.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mname.add_theme_font_size_override("font_size", 11)
		mrow.add_child(mname)

		var mcnt := Label.new()
		mcnt.text = "%d / %d" % [mhave, mreq]
		mcnt.add_theme_font_size_override("font_size", 11)
		mcnt.add_theme_color_override("font_color", COL_GREEN if mhave >= mreq else COL_RED)
		mrow.add_child(mcnt)

	var craft_btn := Button.new()
	craft_btn.text = "Craft %s" % ItemDB.get_item_name(rv)
	craft_btn.custom_minimum_size = Vector2(0, 32)
	craft_btn.disabled = not has_all_mats
	craft_btn.add_theme_font_size_override("font_size", 12)
	craft_btn.add_theme_color_override("font_color", COL_GOLD)
	craft_btn.add_theme_stylebox_override("normal", _make_box(Color(0.22, 0.18, 0.08, 0.98), COL_BORDER_SEL, 1, 3))
	var rec_idx := _cube_selected_idx
	craft_btn.pressed.connect(func() -> void:
		_execute_cube_craft(rec_idx)
	)
	_cube_detail_vbox.add_child(craft_btn)


func _execute_cube_craft(rec_idx: int) -> void:
	var rec: Dictionary = ProdomoSystems.cube_recipes[rec_idx]
	var gold_cost: int = int(rec.get("gold", 0))
	if PlayerState.gold < gold_cost:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "[Cube] Not enough Yang!")
		return
	var mats: Array = rec.get("materials", [])
	for raw_m in mats:
		var mat: Dictionary = raw_m
		if _count_inventory_vnum(int(mat["vnum"])) < int(mat["count"]):
			PlayerState.push_chat(PlayerState.ChatType.INFO, "[Cube] Missing required materials!")
			return
	var res_vnum: int = int(rec.get("result_vnum", 0))
	var res_cnt: int = int(rec.get("result_count", 1))
	var slot := PlayerState.find_empty_inventory_slot(ItemDB.get_item_size(res_vnum))
	if slot < 0:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "[Cube] Inventory is full!")
		return

	PlayerState.set_gold(PlayerState.gold - gold_cost)
	for raw_m in mats:
		var mat: Dictionary = raw_m
		_consume_inventory_vnum(int(mat["vnum"]), int(mat["count"]))

	var chance: int = int(rec.get("chance", 100))
	if randi() % 100 < chance:
		var dst := PlayerState.find_empty_inventory_slot(ItemDB.get_item_size(res_vnum))
		if dst >= 0:
			PlayerState.set_inventory_item(dst, {
				"vnum": res_vnum, "count": res_cnt, "sockets": [0, 0, 0, 0, 0, 0], "attrs": [], "refine_elem": 0, "transmutation": 0
			})
		PlayerState.push_chat(PlayerState.ChatType.NOTICE, "[Cube] Crafting succeeded! Received %dx %s." % [res_cnt, ItemDB.get_item_name(res_vnum)])
	else:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "[Cube] Crafting failed for %s." % ItemDB.get_item_name(res_vnum))
	refresh_cube()


# ==============================================================================
# TAB 4: BIOLOGIST
# ==============================================================================
func _build_biologist_tab() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Biologist"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(vbox)

	var cur_card := PanelContainer.new()
	cur_card.add_theme_stylebox_override("panel", _make_box(COL_CARD, COL_BORDER, 1, 3))
	vbox.add_child(cur_card)

	_bio_current_vbox = VBoxContainer.new()
	_bio_current_vbox.add_theme_constant_override("separation", 6)
	cur_card.add_child(_bio_current_vbox)

	var chain_hdr := Label.new()
	chain_hdr.text = "Biologist Research Chain (Lv.30 - Lv.80)"
	chain_hdr.add_theme_color_override("font_color", COL_GOLD)
	chain_hdr.add_theme_font_size_override("font_size", 12)
	vbox.add_child(chain_hdr)

	_bio_chain_vbox = VBoxContainer.new()
	_bio_chain_vbox.add_theme_constant_override("separation", 4)
	vbox.add_child(_bio_chain_vbox)


func refresh_biologist() -> void:
	if _bio_current_vbox == null or ProdomoSystems == null:
		return
	for ch in _bio_current_vbox.get_children():
		ch.queue_free()
	for ch in _bio_chain_vbox.get_children():
		ch.queue_free()

	var missions := ProdomoSystems.biologist_missions
	if missions.is_empty():
		return
	var cur_idx := clampi(ProdomoSystems.biologist_current_idx, 0, missions.size() - 1)
	var cur: Dictionary = missions[cur_idx]
	var ivnum: int = int(cur.get("item_vnum", 0))
	var deliv: int = int(cur.get("delivered", 0))
	var req: int = maxi(1, int(cur.get("required", 10)))

	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 10)
	_bio_current_vbox.add_child(hdr)

	var icon_frame := PanelContainer.new()
	icon_frame.custom_minimum_size = Vector2(48, 48)
	icon_frame.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_SEL, 1, 3))
	hdr.add_child(icon_frame)

	var icon := TextureRect.new()
	icon.texture = ItemDB.get_item_icon(ivnum)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_frame.add_child(icon)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hdr.add_child(info)

	var title := Label.new()
	title.text = "Active Research: [Lv.%d] %s" % [int(cur.get("level", 30)), str(cur.get("name", ""))]
	title.add_theme_color_override("font_color", COL_GOLD)
	title.add_theme_font_size_override("font_size", 13)
	info.add_child(title)

	var rew := Label.new()
	rew.text = "Permanent Reward: %s" % str(cur.get("reward", ""))
	rew.add_theme_color_override("font_color", COL_GREEN)
	rew.add_theme_font_size_override("font_size", 11)
	info.add_child(rew)

	var bar := ProgressBar.new()
	bar.max_value = req
	bar.value = deliv
	bar.custom_minimum_size = Vector2(0, 18)
	_bio_current_vbox.add_child(bar)

	var deliver_btn := Button.new()
	deliver_btn.text = "Deliver %s (%d / %d)" % [ItemDB.get_item_name(ivnum), deliv, req]
	deliver_btn.custom_minimum_size = Vector2(0, 32)
	deliver_btn.disabled = deliv >= req and cur_idx >= missions.size() - 1
	deliver_btn.add_theme_font_size_override("font_size", 12)
	deliver_btn.add_theme_color_override("font_color", COL_GOLD)
	deliver_btn.add_theme_stylebox_override("normal", _make_box(Color(0.22, 0.17, 0.08, 0.98), COL_BORDER_SEL, 1, 3))
	deliver_btn.pressed.connect(func() -> void:
		ProdomoSystems.deliver_biologist_item()
	)
	_bio_current_vbox.add_child(deliver_btn)

	# Full chain list
	for i in range(missions.size()):
		var m: Dictionary = missions[i]
		var md: int = int(m.get("delivered", 0))
		var mr: int = int(m.get("required", 10))
		var status := "COMPLETED" if (i < cur_idx or md >= mr) else ("IN PROGRESS" if i == cur_idx else "LOCKED")
		var scol := COL_GREEN if status == "COMPLETED" else (COL_GOLD if status == "IN PROGRESS" else Color(0.55, 0.55, 0.55))

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_SEL if i == cur_idx else COL_BORDER_DIM, 1, 2))
		_bio_chain_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)

		var l1 := Label.new()
		l1.text = "Lv.%d %s" % [int(m.get("level", 30)), str(m.get("name", ""))]
		l1.custom_minimum_size = Vector2(165, 0)
		l1.add_theme_font_size_override("font_size", 11)
		l1.add_theme_color_override("font_color", scol)
		row.add_child(l1)

		var l2 := Label.new()
		l2.text = str(m.get("reward", ""))
		l2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l2.add_theme_font_size_override("font_size", 10)
		l2.add_theme_color_override("font_color", Color(0.82, 0.80, 0.74))
		row.add_child(l2)

		var l3 := Label.new()
		l3.text = "%d/%d [%s]" % [md, mr, status]
		l3.add_theme_font_size_override("font_size", 10)
		l3.add_theme_color_override("font_color", scol)
		row.add_child(l3)


# ==============================================================================
# TAB 5: DUNGEONS
# ==============================================================================
func _build_dungeons_tab() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Dungeons"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)

	_dungeons_vbox = VBoxContainer.new()
	_dungeons_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_dungeons_vbox.add_theme_constant_override("separation", 5)
	scroll.add_child(_dungeons_vbox)


func refresh_dungeons() -> void:
	if _dungeons_vbox == null or ProdomoSystems == null:
		return
	for ch in _dungeons_vbox.get_children():
		ch.queue_free()

	for d in ProdomoSystems.dungeons:
		var dname: String = str(d.get("name", "Dungeon"))
		var map_name: String = str(d.get("map", "metin2_map_c1"))
		var min_lvl: int = int(d.get("min_lvl", 1))
		var boss_vnum: int = int(d.get("boss_vnum", 0))
		var elem: String = str(d.get("element", "Darkness"))
		var boss_name := MobDB.get_mob_name(boss_vnum) if boss_vnum > 0 else "Dungeon Boss"

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(COL_CARD, COL_BORDER_DIM, 1, 3))
		_dungeons_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)

		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(info)

		var top := Label.new()
		top.text = "%s   (Min Lv. %d)" % [dname, min_lvl]
		top.add_theme_font_size_override("font_size", 12)
		top.add_theme_color_override("font_color", COL_GOLD)
		info.add_child(top)

		var sub := Label.new()
		sub.text = "Boss: %s   |   Map: %s" % [boss_name, map_name]
		sub.add_theme_font_size_override("font_size", 10)
		sub.add_theme_color_override("font_color", Color(0.78, 0.76, 0.70))
		info.add_child(sub)

		var elem_lbl := Label.new()
		elem_lbl.text = "[%s]" % elem
		elem_lbl.custom_minimum_size = Vector2(78, 0)
		elem_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		elem_lbl.add_theme_font_size_override("font_size", 11)
		elem_lbl.add_theme_color_override("font_color", ELEMENT_COLORS.get(elem, Color.WHITE))
		row.add_child(elem_lbl)

		var tp_btn := Button.new()
		tp_btn.text = "Teleport"
		tp_btn.custom_minimum_size = Vector2(82, 28)
		tp_btn.add_theme_font_size_override("font_size", 11)
		tp_btn.add_theme_color_override("font_color", COL_GOLD)
		tp_btn.add_theme_stylebox_override("normal", _make_box(Color(0.20, 0.16, 0.08, 0.96), COL_BORDER, 1, 2))
		tp_btn.pressed.connect(func() -> void:
			PlayerState.push_chat(PlayerState.ChatType.INFO, "[Dungeon] Teleporting to %s (%s)..." % [dname, map_name])
			NetClient.warp_to_map(map_name)
			hide()
		)
		row.add_child(tp_btn)


# ==============================================================================
# TAB 6: BATTLE PASS
# ==============================================================================
func _build_battle_pass_tab() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Battle Pass"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(vbox)

	_bp_header_lbl = Label.new()
	_bp_header_lbl.add_theme_color_override("font_color", COL_GOLD)
	_bp_header_lbl.add_theme_font_size_override("font_size", 13)
	vbox.add_child(_bp_header_lbl)

	_bp_list_vbox = VBoxContainer.new()
	_bp_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_bp_list_vbox.add_theme_constant_override("separation", 5)
	vbox.add_child(_bp_list_vbox)


func refresh_battle_pass() -> void:
	if _bp_list_vbox == null or ProdomoSystems == null:
		return
	for ch in _bp_list_vbox.get_children():
		ch.queue_free()

	var completed := 0
	for m in ProdomoSystems.battle_pass_missions:
		if int(m.get("progress", 0)) >= int(m.get("target", 1)):
			completed += 1
	_bp_header_lbl.text = "Battle Pass Season   |   Points: %d   |   Completed: %d / %d" % [
		ProdomoSystems.battle_pass_points, completed, ProdomoSystems.battle_pass_missions.size()
	]

	for i in range(ProdomoSystems.battle_pass_missions.size()):
		var m: Dictionary = ProdomoSystems.battle_pass_missions[i]
		var prog: int = int(m.get("progress", 0))
		var tgt: int = maxi(1, int(m.get("target", 1)))
		var rvnum: int = int(m.get("reward_vnum", 27003))
		var rcnt: int = int(m.get("reward_count", 1))
		var claimed: bool = bool(m.get("claimed", false))
		var ready := prog >= tgt and not claimed

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(COL_CARD, COL_BORDER_SEL if ready else COL_BORDER_DIM, 1, 3))
		_bp_list_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)

		var icon := TextureRect.new()
		icon.texture = ItemDB.get_item_icon(rvnum)
		icon.custom_minimum_size = Vector2(36, 36)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)

		var mid := VBoxContainer.new()
		mid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(mid)

		var t_lbl := Label.new()
		t_lbl.text = "%s   (Reward: %dx %s)" % [str(m.get("title", "Mission")), rcnt, ItemDB.get_item_name(rvnum)]
		t_lbl.add_theme_font_size_override("font_size", 11)
		t_lbl.add_theme_color_override("font_color", COL_GOLD)
		mid.add_child(t_lbl)

		var bar := ProgressBar.new()
		bar.max_value = tgt
		bar.value = mini(prog, tgt)
		bar.custom_minimum_size = Vector2(0, 16)
		mid.add_child(bar)

		var claim_btn := Button.new()
		claim_btn.text = "Claimed" if claimed else ("Claim" if ready else "%d/%d" % [prog, tgt])
		claim_btn.custom_minimum_size = Vector2(78, 28)
		claim_btn.disabled = not ready
		var idx_copy := i
		claim_btn.pressed.connect(func() -> void:
			_claim_battle_pass(idx_copy)
		)
		row.add_child(claim_btn)


func _claim_battle_pass(idx: int) -> void:
	if idx < 0 or idx >= ProdomoSystems.battle_pass_missions.size():
		return
	var m: Dictionary = ProdomoSystems.battle_pass_missions[idx]
	if bool(m.get("claimed", false)) or int(m.get("progress", 0)) < int(m.get("target", 1)):
		return
	var rvnum: int = int(m.get("reward_vnum", 27003))
	var rcnt: int = int(m.get("reward_count", 1))
	var slot := PlayerState.find_empty_inventory_slot(ItemDB.get_item_size(rvnum))
	if slot < 0:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "Inventory is full!")
		return
	m["claimed"] = true
	ProdomoSystems.battle_pass_points += 150
	PlayerState.set_inventory_item(slot, {
		"vnum": rvnum, "count": rcnt, "sockets": [0, 0, 0, 0, 0, 0], "attrs": [], "refine_elem": 0, "transmutation": 0
	})
	PlayerState.push_chat(PlayerState.ChatType.NOTICE, "[Battle Pass] Claimed %dx %s (+150 BP Points)!" % [rcnt, ItemDB.get_item_name(rvnum)])
	ProdomoSystems.battle_pass_updated.emit()


# ==============================================================================
# TAB 7: EVENTS & DAILY (7-Day Daily Gifts, Live Events, Kingdom War, World Boss)
# ==============================================================================
func _build_events_daily_tab() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Events & Daily"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(vbox)

	# 7-Day Daily Gift Grid
	var dg_hdr := Label.new()
	dg_hdr.text = "7-Day Daily Login Gifts"
	dg_hdr.add_theme_color_override("font_color", COL_GOLD)
	dg_hdr.add_theme_font_size_override("font_size", 12)
	vbox.add_child(dg_hdr)

	_daily_grid = GridContainer.new()
	_daily_grid.columns = 7
	_daily_grid.add_theme_constant_override("h_separation", 4)
	_daily_grid.add_theme_constant_override("v_separation", 4)
	vbox.add_child(_daily_grid)

	# Live Events List
	var ev_hdr := Label.new()
	ev_hdr.text = "Live Server Events"
	ev_hdr.add_theme_color_override("font_color", COL_GOLD)
	ev_hdr.add_theme_font_size_override("font_size", 12)
	vbox.add_child(ev_hdr)

	_events_vbox = VBoxContainer.new()
	_events_vbox.add_theme_constant_override("separation", 3)
	vbox.add_child(_events_vbox)

	# Bottom split: Kingdom War Scoreboard + World Boss Damage Ranking
	var bot_split := HBoxContainer.new()
	bot_split.add_theme_constant_override("separation", 8)
	vbox.add_child(bot_split)

	var kw_card := PanelContainer.new()
	kw_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kw_card.add_theme_stylebox_override("panel", _make_box(COL_CARD, COL_BORDER_DIM, 1, 3))
	bot_split.add_child(kw_card)
	_kw_vbox = VBoxContainer.new()
	_kw_vbox.add_theme_constant_override("separation", 4)
	kw_card.add_child(_kw_vbox)

	var wb_card := PanelContainer.new()
	wb_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	wb_card.add_theme_stylebox_override("panel", _make_box(COL_CARD, COL_BORDER_DIM, 1, 3))
	bot_split.add_child(wb_card)
	_wb_vbox = VBoxContainer.new()
	_wb_vbox.add_theme_constant_override("separation", 4)
	wb_card.add_child(_wb_vbox)


func refresh_events_and_daily() -> void:
	if _daily_grid == null or ProdomoSystems == null:
		return

	# 7-Day Daily Gifts
	for ch in _daily_grid.get_children():
		ch.queue_free()
	for i in range(ProdomoSystems.daily_gifts.size()):
		var g: Dictionary = ProdomoSystems.daily_gifts[i]
		var day_num: int = int(g.get("day", i + 1))
		var vnum: int = int(g.get("vnum", 27003))
		var cnt: int = int(g.get("count", 1))
		var claimed: bool = bool(g.get("claimed", false))

		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _make_box(
			Color(0.08, 0.10, 0.08, 0.95) if claimed else COL_CARD,
			COL_GREEN if claimed else COL_BORDER, 1, 3
		))
		_daily_grid.add_child(card)

		var cv := VBoxContainer.new()
		cv.alignment = BoxContainer.ALIGNMENT_CENTER
		cv.add_theme_constant_override("separation", 3)
		card.add_child(cv)

		var dl := Label.new()
		dl.text = "Day %d" % day_num
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		dl.add_theme_font_size_override("font_size", 10)
		dl.add_theme_color_override("font_color", COL_GOLD)
		cv.add_child(dl)

		var ic_c := CenterContainer.new()
		cv.add_child(ic_c)
		var ic := TextureRect.new()
		ic.texture = ItemDB.get_item_icon(vnum)
		ic.custom_minimum_size = Vector2(30, 30)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.tooltip_text = "%dx %s" % [cnt, ItemDB.get_item_name(vnum)]
		ic_c.add_child(ic)

		var cl := Label.new()
		cl.text = "x%d" % cnt
		cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cl.add_theme_font_size_override("font_size", 9)
		cv.add_child(cl)

		var cbtn := Button.new()
		cbtn.text = "Done" if claimed else "Claim"
		cbtn.disabled = claimed
		cbtn.add_theme_font_size_override("font_size", 9)
		var d_idx := i
		cbtn.pressed.connect(func() -> void:
			ProdomoSystems.claim_daily_gift(d_idx)
		)
		cv.add_child(cbtn)

	# Live Events
	for ch in _events_vbox.get_children():
		ch.queue_free()
	for ev in ProdomoSystems.active_events:
		var status: String = str(ev.get("status", "ACTIVE"))
		var scol := COL_GREEN if (status == "ACTIVE" or status == "LIVE") else COL_GOLD
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_DIM, 1, 2))
		_events_vbox.add_child(card)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		card.add_child(row)

		var sl := Label.new()
		sl.text = "[%s]" % status
		sl.custom_minimum_size = Vector2(84, 0)
		sl.add_theme_font_size_override("font_size", 10)
		sl.add_theme_color_override("font_color", scol)
		row.add_child(sl)

		var nl := Label.new()
		nl.text = str(ev.get("name", "Event"))
		nl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nl.add_theme_font_size_override("font_size", 11)
		nl.add_theme_color_override("font_color", COL_GOLD)
		row.add_child(nl)

		var bl := Label.new()
		bl.text = str(ev.get("bonus", ""))
		bl.add_theme_font_size_override("font_size", 10)
		bl.add_theme_color_override("font_color", Color(0.80, 0.85, 0.90))
		row.add_child(bl)

	# Kingdom War Scoreboard
	for ch in _kw_vbox.get_children():
		ch.queue_free()
	var kw_hdr := Label.new()
	kw_hdr.text = "Kingdom War Scoreboard"
	kw_hdr.add_theme_color_override("font_color", COL_GOLD)
	kw_hdr.add_theme_font_size_override("font_size", 12)
	_kw_vbox.add_child(kw_hdr)

	var scores := ProdomoSystems.kingdom_war_scores
	var max_score := 1
	for sc in scores:
		max_score = maxi(max_score, sc)
	for e_i in range(mini(3, scores.size())):
		var emp_id := e_i + 1
		var sc: int = scores[e_i]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		_kw_vbox.add_child(row)
		var el := Label.new()
		el.text = str(EMPIRE_NAMES.get(emp_id, "Empire"))
		el.custom_minimum_size = Vector2(64, 0)
		el.add_theme_font_size_override("font_size", 11)
		el.add_theme_color_override("font_color", EMPIRE_COLORS.get(emp_id, Color.WHITE))
		row.add_child(el)
		var bar := ProgressBar.new()
		bar.max_value = max_score
		bar.value = sc
		bar.show_percentage = false
		bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bar.custom_minimum_size = Vector2(0, 14)
		var fill := StyleBoxFlat.new()
		fill.bg_color = EMPIRE_COLORS.get(emp_id, COL_GOLD)
		bar.add_theme_stylebox_override("fill", fill)
		row.add_child(bar)
		var vl := Label.new()
		vl.text = "%d pts" % sc
		vl.custom_minimum_size = Vector2(46, 0)
		vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		vl.add_theme_font_size_override("font_size", 11)
		row.add_child(vl)

	# World Boss Damage Ranking
	for ch in _wb_vbox.get_children():
		ch.queue_free()
	var wb_hdr := Label.new()
	wb_hdr.text = "World Boss Damage Ranking"
	wb_hdr.add_theme_color_override("font_color", COL_GOLD)
	wb_hdr.add_theme_font_size_override("font_size", 12)
	_wb_vbox.add_child(wb_hdr)

	for r in ProdomoSystems.world_boss_ranking:
		var emp: int = int(r.get("empire", 3))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		_wb_vbox.add_child(row)
		var rl := Label.new()
		rl.text = "#%d %s" % [int(r.get("rank", 1)), str(r.get("name", "Player"))]
		rl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rl.add_theme_font_size_override("font_size", 11)
		rl.add_theme_color_override("font_color", EMPIRE_COLORS.get(emp, Color.WHITE))
		row.add_child(rl)
		var dl := Label.new()
		dl.text = "%s DMG" % _format_number(int(r.get("damage", 0)))
		dl.add_theme_font_size_override("font_size", 11)
		dl.add_theme_color_override("font_color", COL_GOLD)
		row.add_child(dl)


# ==============================================================================
# HELPERS
# ==============================================================================
func _count_inventory_vnum(vnum: int) -> int:
	var total := 0
	for raw_c in PlayerState.inventory.keys():
		var it: Dictionary = PlayerState.inventory[raw_c]
		if int(it.get("vnum", 0)) == vnum:
			total += maxi(1, int(it.get("count", 1)))
	return total


func _consume_inventory_vnum(vnum: int, qty: int) -> void:
	var remaining := qty
	var keys := PlayerState.inventory.keys()
	keys.sort()
	for raw_c in keys:
		if remaining <= 0:
			break
		var c: int = int(raw_c)
		var it: Dictionary = PlayerState.inventory[c]
		if int(it.get("vnum", 0)) != vnum:
			continue
		var cnt := maxi(1, int(it.get("count", 1)))
		if cnt <= remaining:
			remaining -= cnt
			PlayerState.set_inventory_item(c, {})
		else:
			it["count"] = cnt - remaining
			remaining = 0
			PlayerState.set_inventory_item(c, it)


func _on_title_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
			if _dragging:
				_drag_offset = get_global_mouse_position() - global_position
	elif event is InputEventMouseMotion and _dragging:
		var vp := get_viewport_rect().size
		var target := get_global_mouse_position() - _drag_offset
		position = Vector2(
			clampf(target.x, 0.0, maxf(0.0, vp.x - size.x)),
			clampf(target.y, 0.0, maxf(0.0, vp.y - size.y))
		)


static func _format_number(val: int) -> String:
	var s := str(val)
	var out := ""
	var cnt := 0
	for i in range(s.length() - 1, -1, -1):
		if cnt > 0 and cnt % 3 == 0:
			out = "." + out
		out = s[i] + out
		cnt += 1
	return out


static func _make_box(bg: Color, border: Color, bw: int = 1, radius: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb
