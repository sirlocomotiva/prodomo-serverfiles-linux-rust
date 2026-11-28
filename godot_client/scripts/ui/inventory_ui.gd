class_name InventoryUI
extends PanelContainer
## Prodomo 5.3 Inventory & Equipment Window (draggable right-docked panel).
## Features ornate 14-slot Equipment Doll, 4-page 5x9 Inventory Grid (180 cells),
## rich Metin2 item tooltips, Yang/Gaya display, and quick-access system buttons.

signal prodomo_tab_requested(tab_name: String)
signal refine_requested(inv_cell: int)
signal selected_cell_changed(inv_cell: int)
signal closed()

const PAGE_COUNT := 4
const PAGE_COLS := 5
const PAGE_ROWS := 9
const PAGE_SIZE := PAGE_COLS * PAGE_ROWS
const CELL_SIZE := 34

const COL_BG := Color(0.075, 0.068, 0.062, 0.95)
const COL_BG_INNER := Color(0.05, 0.045, 0.042, 0.96)
const COL_SLOT := Color(0.09, 0.082, 0.075, 0.96)
const COL_SLOT_HOVER := Color(0.18, 0.15, 0.10, 0.98)
const COL_BORDER := Color(0.54, 0.43, 0.27, 0.95)
const COL_BORDER_DIM := Color(0.32, 0.26, 0.18, 0.9)
const COL_BORDER_SEL := Color(1.0, 0.84, 0.34, 1.0)
const COL_TITLE_BG := Color(0.14, 0.11, 0.08, 0.98)
const COL_GOLD := Color(1.0, 0.86, 0.42)
const COL_GAYA := Color(0.38, 0.92, 0.96)

func _get_equip_layout() -> Array[Dictionary]:
	return [
		{"wear": ItemDB.WearPos.WEAPON, "label": "WPN", "title": "Weapon", "rect": Rect2(10, 8, 36, 92)},
		{"wear": ItemDB.WearPos.HEAD, "label": "HLM", "title": "Helmet", "rect": Rect2(62, 8, 36, 36)},
		{"wear": ItemDB.WearPos.BODY, "label": "ARM", "title": "Armor", "rect": Rect2(62, 48, 36, 68)},
		{"wear": ItemDB.WearPos.FOOTS, "label": "SHO", "title": "Shoes", "rect": Rect2(62, 120, 36, 36)},
		{"wear": ItemDB.WearPos.SHIELD, "label": "SHD", "title": "Shield", "rect": Rect2(114, 8, 36, 36)},
		{"wear": ItemDB.WearPos.WRIST, "label": "BRC", "title": "Bracelet", "rect": Rect2(114, 48, 36, 36)},
		{"wear": ItemDB.WearPos.NECK, "label": "NCK", "title": "Necklace", "rect": Rect2(114, 88, 36, 36)},
		{"wear": ItemDB.WearPos.EAR, "label": "EAR", "title": "Earrings", "rect": Rect2(114, 128, 36, 36)},
		{"wear": ItemDB.WearPos.BELT, "label": "BLT", "title": "Belt", "rect": Rect2(10, 106, 36, 36)},
		{"wear": ItemDB.WearPos.GLOVE, "label": "GLV", "title": "Glove", "rect": Rect2(10, 146, 36, 36)},
		{"wear": ItemDB.WearPos.COSTUME_SASH, "label": "SSH", "title": "Sash", "rect": Rect2(160, 8, 36, 36)},
		{"wear": ItemDB.WearPos.COSTUME_AURA, "label": "AUR", "title": "Aura", "rect": Rect2(160, 48, 36, 36)},
		{"wear": ItemDB.WearPos.COSTUME_BODY, "label": "CST", "title": "Costume", "rect": Rect2(160, 88, 36, 36)},
		{"wear": ItemDB.WearPos.COSTUME_PET, "label": "PET", "title": "Pet", "rect": Rect2(160, 128, 36, 36)},
	]

static var last_selected_cell: int = -1

var current_page: int = 0
var selected_inventory_cell: int = -1
var is_blacksmith_nearby: bool = false

var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _user_moved: bool = false

var _title_label: Label
var _equip_slot_nodes: Dictionary = {} # wear_slot -> Dictionary{panel, icon, badge, hover}
var _page_buttons: Array[Button] = []
var _grid_slots: Array[Dictionary] = [] # index 0..44 -> Dictionary{panel, icon, count_lbl, plus_lbl, cell_offset}
var _yang_label: Label
var _gaya_label: Label
var _tooltip_panel: PanelContainer
var _tooltip_vbox: VBoxContainer
var _sub_popup: PanelContainer
var _sub_popup_title: Label
var _sub_popup_body: VBoxContainer
var _sub_popup_mode: String = ""
var _custom_inv_cat: int = 0


func _ready() -> void:
	name = "InventoryUI"
	custom_minimum_size = Vector2(224, 650)
	add_theme_stylebox_override("panel", _make_box(COL_BG, COL_BORDER, 2, 4))
	_build_ui()
	_build_tooltip()
	_build_sub_popup()
	_connect_signals()
	call_deferred("_dock_right")
	refresh_all()


func _process(_delta: float) -> void:
	if _tooltip_panel != null and _tooltip_panel.visible:
		_position_tooltip(get_viewport().get_mouse_position())


func _connect_signals() -> void:
	if PlayerState != null:
		PlayerState.inventory_changed.connect(refresh_inventory)
		PlayerState.equipment_changed.connect(refresh_equipment)
		PlayerState.stats_changed.connect(refresh_currency)
	if Locale != null:
		Locale.language_changed.connect(_on_language_changed)
	var vp := get_viewport()
	if vp != null:
		vp.size_changed.connect(_on_viewport_resized)


func _on_viewport_resized() -> void:
	if not _user_moved:
		_dock_right()


func _dock_right() -> void:
	var vp_size := get_viewport_rect().size
	if vp_size.x <= 0.0:
		return
	var panel_w := maxf(size.x, custom_minimum_size.x)
	position = Vector2(vp_size.x - panel_w - 10.0, maxf(10.0, (vp_size.y - maxf(size.y, custom_minimum_size.y)) * 0.5))


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 4)
	add_child(root)

	# Title bar (draggable)
	var title_bar := PanelContainer.new()
	title_bar.add_theme_stylebox_override("panel", _make_box(COL_TITLE_BG, COL_BORDER, 1, 2))
	title_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	title_bar.gui_input.connect(_on_title_gui_input)
	root.add_child(title_bar)

	var title_hbox := HBoxContainer.new()
	title_bar.add_child(title_hbox)

	_title_label = Label.new()
	_title_label.text = Locale.tr_ui("INVENTORY_TITLE", "Inventory") if Locale != null else "Inventory"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_color_override("font_color", COL_GOLD)
	_title_label.add_theme_font_size_override("font_size", 13)
	title_hbox.add_child(_title_label)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(22, 20)
	close_btn.add_theme_font_size_override("font_size", 11)
	close_btn.add_theme_stylebox_override("normal", _make_box(Color(0.28, 0.09, 0.08, 0.95), COL_BORDER, 1, 2))
	close_btn.add_theme_stylebox_override("hover", _make_box(Color(0.45, 0.14, 0.12, 0.98), COL_BORDER_SEL, 1, 2))
	close_btn.pressed.connect(func() -> void:
		hide()
		_hide_tooltip()
		if _sub_popup != null:
			_sub_popup.hide()
		closed.emit()
	)
	title_hbox.add_child(close_btn)

	# Top Section: Equipment Doll
	var doll_frame := PanelContainer.new()
	doll_frame.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_DIM, 1, 3))
	root.add_child(doll_frame)

	var doll_canvas := Control.new()
	doll_canvas.custom_minimum_size = Vector2(206, 188)
	doll_canvas.draw.connect(_on_doll_canvas_draw.bind(doll_canvas))
	doll_frame.add_child(doll_canvas)

	for spec in _get_equip_layout():
		var wear_slot: int = int(spec["wear"])
		var r: Rect2 = spec["rect"]
		var slot_panel := PanelContainer.new()
		slot_panel.position = r.position
		slot_panel.size = r.size
		slot_panel.custom_minimum_size = r.size
		slot_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		slot_panel.add_theme_stylebox_override("panel", _make_box(COL_SLOT, COL_BORDER_DIM, 1, 2))
		doll_canvas.add_child(slot_panel)

		var placeholder := Label.new()
		placeholder.text = str(spec["label"])
		placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		placeholder.add_theme_font_size_override("font_size", 9)
		placeholder.add_theme_color_override("font_color", Color(0.45, 0.39, 0.31, 0.7))
		placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_panel.add_child(placeholder)

		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_panel.add_child(icon)

		var plus_lbl := Label.new()
		plus_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		plus_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		plus_lbl.add_theme_font_size_override("font_size", 9)
		plus_lbl.add_theme_color_override("font_color", COL_GOLD)
		plus_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_panel.add_child(plus_lbl)

		slot_panel.mouse_entered.connect(_on_equip_mouse_entered.bind(wear_slot, str(spec["title"])))
		slot_panel.mouse_exited.connect(_on_equip_mouse_exited.bind(wear_slot))
		slot_panel.gui_input.connect(_on_equip_gui_input.bind(wear_slot))

		_equip_slot_nodes[wear_slot] = {
			"panel": slot_panel,
			"placeholder": placeholder,
			"icon": icon,
			"plus_lbl": plus_lbl,
			"title": str(spec["title"]),
		}

	# Middle Section: 4 Page Tabs (I, II, III, IV)
	var tabs_hbox := HBoxContainer.new()
	tabs_hbox.add_theme_constant_override("separation", 3)
	root.add_child(tabs_hbox)

	var roman: Array[String] = ["I", "II", "III", "IV"]
	for p in range(PAGE_COUNT):
		var btn := Button.new()
		btn.text = roman[p]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 22)
		btn.add_theme_font_size_override("font_size", 11)
		btn.pressed.connect(set_page.bind(p))
		tabs_hbox.add_child(btn)
		_page_buttons.append(btn)

	# 5 x 9 Inventory Grid (34x34px cells)
	var grid_center := CenterContainer.new()
	root.add_child(grid_center)

	var grid_frame := PanelContainer.new()
	grid_frame.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_DIM, 1, 2))
	grid_center.add_child(grid_frame)

	var grid := GridContainer.new()
	grid.columns = PAGE_COLS
	grid.add_theme_constant_override("h_separation", 2)
	grid.add_theme_constant_override("v_separation", 2)
	grid_frame.add_child(grid)

	for idx in range(PAGE_SIZE):
		var cell_panel := PanelContainer.new()
		cell_panel.custom_minimum_size = Vector2(CELL_SIZE, CELL_SIZE)
		cell_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		cell_panel.add_theme_stylebox_override("panel", _make_box(COL_SLOT, COL_BORDER_DIM, 1, 1))
		grid.add_child(cell_panel)

		var icon := TextureRect.new()
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell_panel.add_child(icon)

		var plus_lbl := Label.new()
		plus_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		plus_lbl.vertical_alignment = VERTICAL_ALIGNMENT_TOP
		plus_lbl.add_theme_font_size_override("font_size", 9)
		plus_lbl.add_theme_color_override("font_color", COL_GOLD)
		plus_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell_panel.add_child(plus_lbl)

		var count_lbl := Label.new()
		count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		count_lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
		count_lbl.add_theme_font_size_override("font_size", 10)
		count_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0))
		count_lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
		count_lbl.add_theme_constant_override("outline_size", 2)
		count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell_panel.add_child(count_lbl)

		cell_panel.mouse_entered.connect(_on_inv_mouse_entered.bind(idx))
		cell_panel.mouse_exited.connect(_on_inv_mouse_exited.bind(idx))
		cell_panel.gui_input.connect(_on_inv_gui_input.bind(idx))

		_grid_slots.append({
			"panel": cell_panel,
			"icon": icon,
			"count_lbl": count_lbl,
			"plus_lbl": plus_lbl,
		})

	# Bottom Section: Yang & Gaya displays
	var currency_box := PanelContainer.new()
	currency_box.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_DIM, 1, 2))
	root.add_child(currency_box)

	var curr_vbox := VBoxContainer.new()
	curr_vbox.add_theme_constant_override("separation", 2)
	currency_box.add_child(curr_vbox)

	var yang_row := HBoxContainer.new()
	curr_vbox.add_child(yang_row)
	var yang_tag := Label.new()
	yang_tag.text = "YANG"
	yang_tag.add_theme_font_size_override("font_size", 10)
	yang_tag.add_theme_color_override("font_color", COL_GOLD)
	yang_row.add_child(yang_tag)
	_yang_label = Label.new()
	_yang_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_yang_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_yang_label.add_theme_font_size_override("font_size", 11)
	_yang_label.add_theme_color_override("font_color", COL_GOLD)
	yang_row.add_child(_yang_label)

	var gaya_row := HBoxContainer.new()
	curr_vbox.add_child(gaya_row)
	var gaya_tag := Label.new()
	gaya_tag.text = "GAYA"
	gaya_tag.add_theme_font_size_override("font_size", 10)
	gaya_tag.add_theme_color_override("font_color", COL_GAYA)
	gaya_row.add_child(gaya_tag)
	_gaya_label = Label.new()
	_gaya_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_gaya_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_gaya_label.add_theme_font_size_override("font_size", 11)
	_gaya_label.add_theme_color_override("font_color", COL_GAYA)
	gaya_row.add_child(_gaya_label)

	# Quick Access Buttons (Switchbot, Private Shop, Dragon Soul, Custom Inv)
	var quick_grid := GridContainer.new()
	quick_grid.columns = 2
	quick_grid.add_theme_constant_override("h_separation", 4)
	quick_grid.add_theme_constant_override("v_separation", 3)
	root.add_child(quick_grid)

	_add_quick_btn(quick_grid, "Switchbot", func() -> void: prodomo_tab_requested.emit("Switchbot"))
	_add_quick_btn(quick_grid, "Private Shop", func() -> void: prodomo_tab_requested.emit("Private Shop"))
	_add_quick_btn(quick_grid, "Dragon Soul", func() -> void: _toggle_sub_popup("dragon_soul"))
	_add_quick_btn(quick_grid, "Custom Inv", func() -> void: _toggle_sub_popup("custom_inv"))


func _add_quick_btn(parent: Control, label_text: String, cb: Callable) -> void:
	var btn := Button.new()
	btn.text = label_text
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.custom_minimum_size = Vector2(0, 22)
	btn.add_theme_font_size_override("font_size", 10)
	btn.add_theme_color_override("font_color", Color(0.95, 0.89, 0.74))
	btn.add_theme_stylebox_override("normal", _make_box(Color(0.14, 0.12, 0.09, 0.96), COL_BORDER_DIM, 1, 2))
	btn.add_theme_stylebox_override("hover", _make_box(Color(0.24, 0.19, 0.13, 0.98), COL_BORDER_SEL, 1, 2))
	btn.pressed.connect(cb)
	parent.add_child(btn)


func _on_doll_canvas_draw(canvas: Control) -> void:
	# Subtle ornate silhouette lines connecting the central equipment doll
	var line_col := Color(0.45, 0.36, 0.24, 0.35)
	canvas.draw_rect(Rect2(54, 4, 52, 158), Color(0.12, 0.10, 0.08, 0.45), true)
	canvas.draw_rect(Rect2(54, 4, 52, 158), line_col, false, 1.0)
	canvas.draw_line(Vector2(46, 54), Vector2(62, 66), line_col, 1.5)
	canvas.draw_line(Vector2(98, 66), Vector2(114, 66), line_col, 1.5)
	canvas.draw_line(Vector2(80, 44), Vector2(80, 48), line_col, 1.5)
	canvas.draw_line(Vector2(80, 116), Vector2(80, 120), line_col, 1.5)
	# Divider before costume/pet column
	canvas.draw_line(Vector2(155, 6), Vector2(155, 178), Color(0.54, 0.43, 0.27, 0.4), 1.0)


func _build_tooltip() -> void:
	_tooltip_panel = PanelContainer.new()
	_tooltip_panel.top_level = true
	_tooltip_panel.z_index = 200
	_tooltip_panel.visible = false
	_tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip_panel.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.045, 0.04, 0.97), COL_GOLD, 1, 3))
	add_child(_tooltip_panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 8)
	margin.add_theme_constant_override("margin_right", 8)
	margin.add_theme_constant_override("margin_top", 6)
	margin.add_theme_constant_override("margin_bottom", 6)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip_panel.add_child(margin)

	_tooltip_vbox = VBoxContainer.new()
	_tooltip_vbox.add_theme_constant_override("separation", 2)
	_tooltip_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(_tooltip_vbox)


func _build_sub_popup() -> void:
	_sub_popup = PanelContainer.new()
	_sub_popup.top_level = true
	_sub_popup.z_index = 120
	_sub_popup.visible = false
	_sub_popup.custom_minimum_size = Vector2(236, 260)
	_sub_popup.add_theme_stylebox_override("panel", _make_box(COL_BG, COL_BORDER, 2, 4))
	add_child(_sub_popup)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 4)
	_sub_popup.add_child(vbox)

	var hdr := HBoxContainer.new()
	vbox.add_child(hdr)
	_sub_popup_title = Label.new()
	_sub_popup_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sub_popup_title.add_theme_color_override("font_color", COL_GOLD)
	_sub_popup_title.add_theme_font_size_override("font_size", 12)
	hdr.add_child(_sub_popup_title)

	var xbtn := Button.new()
	xbtn.text = "X"
	xbtn.custom_minimum_size = Vector2(22, 20)
	xbtn.pressed.connect(func() -> void: _sub_popup.hide())
	hdr.add_child(xbtn)

	_sub_popup_body = VBoxContainer.new()
	_sub_popup_body.add_theme_constant_override("separation", 4)
	vbox.add_child(_sub_popup_body)


func _toggle_sub_popup(mode: String) -> void:
	if _sub_popup.visible and _sub_popup_mode == mode:
		_sub_popup.hide()
		return
	_sub_popup_mode = mode
	_rebuild_sub_popup()
	var px := maxf(10.0, global_position.x - _sub_popup.custom_minimum_size.x - 8.0)
	var py := clampf(global_position.y + 180.0, 10.0, maxf(10.0, get_viewport_rect().size.y - 280.0))
	_sub_popup.position = Vector2(px, py)
	_sub_popup.show()


func _rebuild_sub_popup() -> void:
	for ch in _sub_popup_body.get_children():
		ch.queue_free()

	if _sub_popup_mode == "dragon_soul":
		_sub_popup_title.text = "Dragon Soul Alchemy"
		var stones: Array[Dictionary] = [
			{"name": "Diamond", "color": Color(0.85, 0.92, 1.0), "bonus": "Skill Damage +8%"},
			{"name": "Ruby", "color": Color(1.0, 0.35, 0.32), "bonus": "Attack Value +150, Avg Dmg +8%"},
			{"name": "Jade", "color": Color(0.35, 0.92, 0.55), "bonus": "Max HP +1800, HP Absorb +6%"},
			{"name": "Sapphire", "color": Color(0.35, 0.55, 1.0), "bonus": "Strong vs Classes +8%"},
			{"name": "Garnet", "color": Color(0.96, 0.72, 0.28), "bonus": "Max SP +800, Lightning Res +6%"},
			{"name": "Onyx", "color": Color(0.68, 0.62, 0.78), "bonus": "Block Melee +6%, Crit Res +6%"},
		]
		var info := Label.new()
		info.text = "Equipped DS Stones: %d / 6" % PlayerState.dragon_soul_inv.size()
		info.add_theme_font_size_override("font_size", 11)
		info.add_theme_color_override("font_color", Color(0.82, 0.86, 0.92))
		_sub_popup_body.add_child(info)

		for i in range(stones.size()):
			var st: Dictionary = stones[i]
			var row := HBoxContainer.new()
			_sub_popup_body.add_child(row)
			var active: bool = PlayerState.dragon_soul_inv.has(i)
			var lbl := Label.new()
			lbl.text = "%s — %s" % [str(st["name"]), str(st["bonus"])]
			lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lbl.add_theme_font_size_override("font_size", 10)
			lbl.add_theme_color_override("font_color", st["color"] if active else Color(0.55, 0.55, 0.55))
			row.add_child(lbl)

			var tog := Button.new()
			tog.text = "OFF" if active else "ACTIVATE"
			tog.custom_minimum_size = Vector2(64, 20)
			tog.add_theme_font_size_override("font_size", 9)
			var idx_copy := i
			var st_name: String = str(st["name"])
			tog.pressed.connect(func() -> void:
				if PlayerState.dragon_soul_inv.has(idx_copy):
					PlayerState.dragon_soul_inv.erase(idx_copy)
					PlayerState.push_chat(PlayerState.ChatType.INFO, "[Dragon Soul] Deactivated %s." % st_name)
				else:
					PlayerState.dragon_soul_inv[idx_copy] = {"name": st_name, "active": true}
					PlayerState.push_chat(PlayerState.ChatType.INFO, "[Dragon Soul] Activated %s!" % st_name)
				_rebuild_sub_popup()
			)
			row.add_child(tog)
	else:
		_sub_popup_title.text = "Special / Custom Inventory"
		var cat_names: Array[String] = ["Upgrade", "Books", "Stones", "Chests"]
		var cat_bar := HBoxContainer.new()
		cat_bar.add_theme_constant_override("separation", 2)
		_sub_popup_body.add_child(cat_bar)
		for c in range(cat_names.size()):
			var b := Button.new()
			b.text = cat_names[c]
			b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			b.add_theme_font_size_override("font_size", 9)
			if c == _custom_inv_cat:
				b.add_theme_stylebox_override("normal", _make_box(Color(0.28, 0.22, 0.12, 0.98), COL_BORDER_SEL, 1, 2))
			var c_copy := c
			b.pressed.connect(func() -> void:
				_custom_inv_cat = c_copy
				_rebuild_sub_popup()
			)
			cat_bar.add_child(b)

		var bag: Dictionary = PlayerState.custom_inventory.get(_custom_inv_cat, {})
		var grid := GridContainer.new()
		grid.columns = 5
		grid.add_theme_constant_override("h_separation", 3)
		grid.add_theme_constant_override("v_separation", 3)
		_sub_popup_body.add_child(grid)
		for k in range(20):
			var sp := PanelContainer.new()
			sp.custom_minimum_size = Vector2(36, 36)
			sp.add_theme_stylebox_override("panel", _make_box(COL_SLOT, COL_BORDER_DIM, 1, 1))
			grid.add_child(sp)
			if bag.has(k):
				var it: Dictionary = bag[k]
				var vnum: int = int(it.get("vnum", 0))
				var tex := ItemDB.get_item_icon(vnum)
				var tr := TextureRect.new()
				tr.texture = tex
				tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				sp.add_child(tr)
				var cnt: int = int(it.get("count", 1))
				if cnt > 1:
					var cl := Label.new()
					cl.text = str(cnt)
					cl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
					cl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
					cl.add_theme_font_size_override("font_size", 9)
					sp.add_child(cl)
		var note := Label.new()
		note.text = "Category '%s': %d stored items" % [cat_names[_custom_inv_cat], bag.size()]
		note.add_theme_font_size_override("font_size", 10)
		note.add_theme_color_override("font_color", Color(0.75, 0.72, 0.65))
		_sub_popup_body.add_child(note)


func set_page(page_idx: int) -> void:
	current_page = clampi(page_idx, 0, PAGE_COUNT - 1)
	refresh_inventory()


func refresh_all() -> void:
	refresh_equipment()
	refresh_inventory()
	refresh_currency()


func refresh_equipment() -> void:
	for wear_slot in _equip_slot_nodes.keys():
		var ui: Dictionary = _equip_slot_nodes[wear_slot]
		var panel: PanelContainer = ui["panel"]
		var placeholder: Label = ui["placeholder"]
		var icon: TextureRect = ui["icon"]
		var plus_lbl: Label = ui["plus_lbl"]

		var item: Dictionary = PlayerState.equipment.get(wear_slot, {})
		var vnum: int = int(item.get("vnum", 0))
		if vnum > 0:
			icon.texture = ItemDB.get_item_icon(vnum)
			icon.visible = true
			placeholder.visible = false
			plus_lbl.text = _extract_plus_tag(ItemDB.get_item_name(vnum))
			panel.add_theme_stylebox_override("panel", _make_box(Color(0.12, 0.10, 0.08, 0.96), COL_BORDER, 1, 2))
		else:
			icon.texture = null
			icon.visible = false
			placeholder.visible = true
			plus_lbl.text = ""
			panel.add_theme_stylebox_override("panel", _make_box(COL_SLOT, COL_BORDER_DIM, 1, 2))


func refresh_inventory() -> void:
	for p in range(_page_buttons.size()):
		var btn := _page_buttons[p]
		if p == current_page:
			btn.add_theme_stylebox_override("normal", _make_box(Color(0.30, 0.23, 0.13, 0.98), COL_BORDER_SEL, 1, 2))
			btn.add_theme_color_override("font_color", COL_GOLD)
		else:
			btn.add_theme_stylebox_override("normal", _make_box(Color(0.11, 0.10, 0.08, 0.94), COL_BORDER_DIM, 1, 2))
			btn.add_theme_color_override("font_color", Color(0.75, 0.70, 0.60))

	var base_cell := current_page * PAGE_SIZE
	var occupied_by := _build_occupied_map(base_cell)

	for idx in range(PAGE_SIZE):
		var cell := base_cell + idx
		var ui: Dictionary = _grid_slots[idx]
		var panel: PanelContainer = ui["panel"]
		var icon: TextureRect = ui["icon"]
		var count_lbl: Label = ui["count_lbl"]
		var plus_lbl: Label = ui["plus_lbl"]

		var item: Dictionary = PlayerState.inventory.get(cell, {})
		var vnum: int = int(item.get("vnum", 0))
		var anchor_cell: int = int(occupied_by.get(cell, -1))
		var is_selected := (selected_inventory_cell == cell) or (anchor_cell >= 0 and selected_inventory_cell == anchor_cell)

		if vnum > 0:
			icon.texture = ItemDB.get_item_icon(vnum)
			icon.visible = true
			icon.modulate = Color.WHITE
			var cnt: int = int(item.get("count", 1))
			count_lbl.text = str(cnt) if cnt > 1 else ""
			plus_lbl.text = _extract_plus_tag(ItemDB.get_item_name(vnum))
			panel.add_theme_stylebox_override("panel", _make_box(
				Color(0.14, 0.12, 0.09, 0.96),
				COL_BORDER_SEL if is_selected else COL_BORDER,
				1, 1
			))
		elif anchor_cell >= 0:
			# Continuation cell of a 2-slot or 3-slot tall item
			icon.texture = null
			icon.visible = false
			count_lbl.text = ""
			plus_lbl.text = ""
			panel.add_theme_stylebox_override("panel", _make_box(
				Color(0.11, 0.095, 0.075, 0.95),
				COL_BORDER_SEL if is_selected else Color(0.42, 0.34, 0.22, 0.75),
				1, 1
			))
		else:
			icon.texture = null
			icon.visible = false
			count_lbl.text = ""
			plus_lbl.text = ""
			panel.add_theme_stylebox_override("panel", _make_box(
				COL_SLOT,
				COL_BORDER_SEL if is_selected else COL_BORDER_DIM,
				1, 1
			))


func refresh_currency() -> void:
	if _yang_label != null:
		_yang_label.text = "%s Yang" % _format_number(PlayerState.gold)
	if _gaya_label != null:
		_gaya_label.text = "%s Gaya" % _format_number(PlayerState.gaya)


func _build_occupied_map(base_cell: int) -> Dictionary:
	var occ: Dictionary = {}
	for raw_cell in PlayerState.inventory.keys():
		var c: int = int(raw_cell)
		if c < base_cell or c >= base_cell + PAGE_SIZE:
			continue
		var item: Dictionary = PlayerState.inventory[c]
		var sz := ItemDB.get_item_size(int(item.get("vnum", 0)))
		for r in range(sz):
			var target_c := c + r * PAGE_COLS
			if target_c < base_cell + PAGE_SIZE:
				occ[target_c] = c
	return occ


func _resolve_anchor_cell(cell: int) -> int:
	if PlayerState.inventory.has(cell):
		return cell
	var page_base: int = int(floor(float(cell) / float(PAGE_SIZE))) * PAGE_SIZE
	var occ := _build_occupied_map(page_base)
	return int(occ.get(cell, cell))


func _on_equip_mouse_entered(wear_slot: int, slot_title: String) -> void:
	var ui: Dictionary = _equip_slot_nodes.get(wear_slot, {})
	if not ui.is_empty():
		var panel: PanelContainer = ui["panel"]
		panel.add_theme_stylebox_override("panel", _make_box(COL_SLOT_HOVER, COL_BORDER_SEL, 1, 2))
	var item: Dictionary = PlayerState.equipment.get(wear_slot, {})
	var vnum: int = int(item.get("vnum", 0))
	if vnum > 0:
		_show_item_tooltip(item, "Right-Click / Double-Click: Unequip")
	else:
		_show_simple_tooltip(slot_title, "Empty equipment slot")


func _on_equip_mouse_exited(wear_slot: int) -> void:
	_hide_tooltip()
	refresh_equipment()
	var _unused := wear_slot


func _on_equip_gui_input(event: InputEvent, wear_slot: int) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if not mb.pressed:
			return
		if not PlayerState.equipment.has(wear_slot):
			return
		if mb.button_index == MOUSE_BUTTON_RIGHT or (mb.button_index == MOUSE_BUTTON_LEFT and mb.double_click):
			NetClient.send_item_unequip(wear_slot)
			_hide_tooltip()
			accept_event()


func _on_inv_mouse_entered(slot_idx: int) -> void:
	var cell := _resolve_anchor_cell(current_page * PAGE_SIZE + slot_idx)
	var ui: Dictionary = _grid_slots[slot_idx]
	var panel: PanelContainer = ui["panel"]
	panel.add_theme_stylebox_override("panel", _make_box(COL_SLOT_HOVER, COL_BORDER_SEL, 1, 1))
	var item: Dictionary = PlayerState.inventory.get(cell, {})
	if int(item.get("vnum", 0)) > 0:
		_show_item_tooltip(item, "R-Click/Dbl-Click: Use | Shift+R-Click: Drop | Alt+Click: Refine/Switchbot")


func _on_inv_mouse_exited(_slot_idx: int) -> void:
	_hide_tooltip()
	refresh_inventory()


func _on_inv_gui_input(event: InputEvent, slot_idx: int) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb := event as InputEventMouseButton
	if not mb.pressed:
		return

	var raw_cell := current_page * PAGE_SIZE + slot_idx
	var cell := _resolve_anchor_cell(raw_cell)
	var has_item := PlayerState.inventory.has(cell)

	if mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.alt_pressed and has_item:
			_handle_alt_click_item(cell)
			accept_event()
			return
		if mb.double_click and has_item:
			NetClient.send_item_use(cell)
			_hide_tooltip()
			accept_event()
			return
		# If clicking an empty cell while holding Ctrl with another item selected -> move item
		if not has_item and mb.ctrl_pressed and selected_inventory_cell >= 0 and PlayerState.inventory.has(selected_inventory_cell):
			NetClient.send_item_move(selected_inventory_cell, raw_cell)
			selected_inventory_cell = raw_cell
			last_selected_cell = raw_cell
			selected_cell_changed.emit(raw_cell)
			refresh_inventory()
			accept_event()
			return
		selected_inventory_cell = cell if has_item else -1
		last_selected_cell = selected_inventory_cell
		selected_cell_changed.emit(selected_inventory_cell)
		refresh_inventory()
		accept_event()
	elif mb.button_index == MOUSE_BUTTON_RIGHT and has_item:
		if mb.shift_pressed:
			NetClient.send_item_drop(cell)
			if selected_inventory_cell == cell:
				selected_inventory_cell = -1
				last_selected_cell = -1
				selected_cell_changed.emit(-1)
		else:
			NetClient.send_item_use(cell)
		_hide_tooltip()
		accept_event()


func _handle_alt_click_item(cell: int) -> void:
	var item: Dictionary = PlayerState.inventory.get(cell, {})
	var vnum: int = int(item.get("vnum", 0))
	if vnum <= 0:
		return

	var near_blacksmith := is_blacksmith_nearby or _is_target_blacksmith()
	if near_blacksmith:
		refine_requested.emit(cell)
		var next_vnum := vnum + 1
		var plus_lvl := vnum % 10
		if plus_lvl < 9 and not ItemDB.get_item(next_vnum).is_empty():
			var cost := (plus_lvl + 1) * 15000
			var chance := clampi(95 - plus_lvl * 8, 25, 95)
			NetClient.refine_dialog_opened.emit(cell, vnum, next_vnum, cost, chance)
		else:
			PlayerState.push_chat(PlayerState.ChatType.INFO, "%s is already at maximum refine level." % ItemDB.get_item_name(vnum))
		return

	# Otherwise bind equippable item to Switchbot!
	var wear := ItemDB.get_wear_slot_for_item(vnum)
	if wear < 0:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "[Switchbot] Only equippable items can be bound to Switchbot.")
		return
	var target_slot := 0
	for i in range(ProdomoSystems.switchbot_slots.size()):
		if int(ProdomoSystems.switchbot_slots[i].get("inv_cell", -1)) < 0:
			target_slot = i
			break
	ProdomoSystems.assign_switchbot_slot(target_slot, cell)
	PlayerState.push_chat(PlayerState.ChatType.INFO, "[Switchbot] Bound %s to Slot %d." % [ItemDB.get_item_name(vnum), target_slot + 1])
	prodomo_tab_requested.emit("Switchbot")


func _is_target_blacksmith() -> bool:
	if PlayerState.target_vid <= 0:
		return false
	if PlayerState.target_race in [20016, 20044, 20045, 20046]:
		return true
	var tname := PlayerState.target_name.to_lower()
	return tname.contains("blacksmith") or tname.contains("fierar") or tname.contains("schmied")


func _show_item_tooltip(item: Dictionary, hint_text: String) -> void:
	for ch in _tooltip_vbox.get_children():
		ch.queue_free()
	var vnum: int = int(item.get("vnum", 0))
	var attrs: Array = item.get("attrs", [])
	var sockets: Array = item.get("sockets", [])
	var refine_elem: int = int(item.get("refine_elem", 0))
	var lines := ItemDB.format_tooltip_lines(vnum, attrs, sockets, refine_elem)
	for i in range(lines.size()):
		var entry: Dictionary = lines[i]
		var lbl := Label.new()
		lbl.text = str(entry.get("text", ""))
		lbl.add_theme_color_override("font_color", entry.get("color", Color.WHITE))
		lbl.add_theme_font_size_override("font_size", 12 if i == 0 else 11)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tooltip_vbox.add_child(lbl)

	if not hint_text.is_empty():
		var sep := HSeparator.new()
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tooltip_vbox.add_child(sep)
		var hint := Label.new()
		hint.text = hint_text
		hint.add_theme_color_override("font_color", Color(0.68, 0.64, 0.54))
		hint.add_theme_font_size_override("font_size", 9)
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tooltip_vbox.add_child(hint)

	_tooltip_panel.reset_size()
	_tooltip_panel.visible = true
	_position_tooltip(get_viewport().get_mouse_position())


func _show_simple_tooltip(title_str: String, sub_str: String) -> void:
	for ch in _tooltip_vbox.get_children():
		ch.queue_free()
	var t := Label.new()
	t.text = title_str
	t.add_theme_color_override("font_color", COL_GOLD)
	t.add_theme_font_size_override("font_size", 12)
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip_vbox.add_child(t)
	var s := Label.new()
	s.text = sub_str
	s.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	s.add_theme_font_size_override("font_size", 10)
	s.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip_vbox.add_child(s)
	_tooltip_panel.reset_size()
	_tooltip_panel.visible = true
	_position_tooltip(get_viewport().get_mouse_position())


func _hide_tooltip() -> void:
	if _tooltip_panel != null:
		_tooltip_panel.visible = false


func _position_tooltip(mouse_pos: Vector2) -> void:
	var vp_size := get_viewport_rect().size
	var tip_size := _tooltip_panel.get_combined_minimum_size()
	var x := mouse_pos.x - tip_size.x - 14.0
	if x < 8.0:
		x = mouse_pos.x + 16.0
	var y := clampf(mouse_pos.y - tip_size.y * 0.35, 8.0, maxf(8.0, vp_size.y - tip_size.y - 8.0))
	_tooltip_panel.position = Vector2(x, y)


func _on_title_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_dragging = mb.pressed
			if _dragging:
				_drag_offset = get_global_mouse_position() - global_position
				_user_moved = true
	elif event is InputEventMouseMotion and _dragging:
		var vp := get_viewport_rect().size
		var target := get_global_mouse_position() - _drag_offset
		position = Vector2(
			clampf(target.x, 0.0, maxf(0.0, vp.x - size.x)),
			clampf(target.y, 0.0, maxf(0.0, vp.y - size.y))
		)


func _on_language_changed(_lang: String) -> void:
	if _title_label != null and Locale != null:
		_title_label.text = Locale.tr_ui("INVENTORY_TITLE", "Inventory")
	refresh_all()


static func _extract_plus_tag(item_name: String) -> String:
	var idx := item_name.rfind("+")
	if idx >= 0 and idx < item_name.length() - 1:
		var tail := item_name.substr(idx)
		if tail.length() <= 3 and tail.substr(1).is_valid_int():
			return tail
	return ""


static func _format_number(val: int) -> String:
	var s := str(val)
	var neg := s.begins_with("-")
	if neg:
		s = s.substr(1)
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "." + out
		out = s[i] + out
		count += 1
	return ("-" + out) if neg else out


static func _make_box(bg: Color, border: Color, bw: int = 1, radius: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 4
	sb.content_margin_right = 4
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb
