class_name ShopUI
extends PanelContainer
## Prodomo 5.3 NPC Shop & Blacksmith Refine Dialog Window.
## Handles BOTH:
##  - NPC Shops (PlayerState.shop_opened / shop_closed): item grid, real icons,
##    rich hover tooltips, Buy on click, Sell Selected Inv Item button.
##  - Blacksmith Refine Dialog (NetClient.refine_dialog_opened): Current -> Next +1
##    preview, success %, Yang cost, and Refine button (NetClient.send_refine_item).

signal closed()

const COL_BG := Color(0.075, 0.068, 0.062, 0.96)
const COL_BG_INNER := Color(0.05, 0.045, 0.042, 0.96)
const COL_SLOT := Color(0.09, 0.082, 0.075, 0.96)
const COL_SLOT_HOVER := Color(0.20, 0.16, 0.10, 0.98)
const COL_TITLE_BG := Color(0.14, 0.11, 0.08, 0.98)
const COL_BORDER := Color(0.54, 0.43, 0.27, 0.95)
const COL_BORDER_DIM := Color(0.32, 0.26, 0.18, 0.9)
const COL_BORDER_SEL := Color(1.0, 0.84, 0.34, 1.0)
const COL_GOLD := Color(1.0, 0.86, 0.42)

enum Mode { NONE, SHOP, REFINE }

var current_mode: int = Mode.NONE
var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO

# Shop state
var _shop_name: String = "General Store"
var _shop_items: Array = []
var _selected_inv_cell: int = -1

# Refine state
var _refine_inv_cell: int = -1
var _refine_cur_vnum: int = 0
var _refine_next_vnum: int = 0
var _refine_cost: int = 0
var _refine_chance: int = 0

# UI nodes
var _title_label: Label
var _shop_section: VBoxContainer
var _shop_grid: GridContainer
var _shop_hover_label: Label
var _shop_yang_label: Label
var _sell_btn: Button
var _shop_status_label: Label

var _refine_section: VBoxContainer
var _refine_cur_icon: TextureRect
var _refine_cur_name: Label
var _refine_next_icon: TextureRect
var _refine_next_name: Label
var _refine_chance_bar: ProgressBar
var _refine_chance_lbl: Label
var _refine_cost_lbl: Label
var _refine_btn: Button
var _refine_cur_panel: PanelContainer
var _refine_next_panel: PanelContainer

var _tooltip_panel: PanelContainer
var _tooltip_vbox: VBoxContainer


func _ready() -> void:
	name = "ShopUI"
	visible = false
	custom_minimum_size = Vector2(310, 380)
	position = Vector2(420, 140)
	add_theme_stylebox_override("panel", _make_box(COL_BG, COL_BORDER, 2, 4))
	_build_ui()
	_build_tooltip()
	_connect_signals()


func _process(_delta: float) -> void:
	if _tooltip_panel != null and _tooltip_panel.visible:
		_position_tooltip(get_viewport().get_mouse_position())


func _connect_signals() -> void:
	if PlayerState != null:
		PlayerState.shop_opened.connect(open_shop)
		PlayerState.shop_closed.connect(close_shop)
		PlayerState.stats_changed.connect(_refresh_currency_and_sell)
		PlayerState.inventory_changed.connect(_refresh_currency_and_sell)
	if NetClient != null:
		NetClient.refine_dialog_opened.connect(open_refine)


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	add_child(root)

	# Draggable title bar
	var title_bar := PanelContainer.new()
	title_bar.add_theme_stylebox_override("panel", _make_box(COL_TITLE_BG, COL_BORDER, 1, 2))
	title_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	title_bar.gui_input.connect(_on_title_gui_input)
	root.add_child(title_bar)

	var title_hbox := HBoxContainer.new()
	title_bar.add_child(title_hbox)

	_title_label = Label.new()
	_title_label.text = "Shop"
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
	close_btn.pressed.connect(_on_close_pressed)
	title_hbox.add_child(close_btn)

	# --- NPC SHOP SECTION ---
	_shop_section = VBoxContainer.new()
	_shop_section.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_shop_section.add_theme_constant_override("separation", 6)
	root.add_child(_shop_section)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(290, 230)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_shop_section.add_child(scroll)

	var grid_holder := PanelContainer.new()
	grid_holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_holder.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_DIM, 1, 2))
	scroll.add_child(grid_holder)

	_shop_grid = GridContainer.new()
	_shop_grid.columns = 5
	_shop_grid.add_theme_constant_override("h_separation", 4)
	_shop_grid.add_theme_constant_override("v_separation", 4)
	grid_holder.add_child(_shop_grid)

	_shop_hover_label = Label.new()
	_shop_hover_label.text = "Click any item to Buy"
	_shop_hover_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_hover_label.add_theme_font_size_override("font_size", 11)
	_shop_hover_label.add_theme_color_override("font_color", Color(0.86, 0.83, 0.74))
	_shop_section.add_child(_shop_hover_label)

	var yang_row := HBoxContainer.new()
	_shop_section.add_child(yang_row)
	var y_lbl := Label.new()
	y_lbl.text = "Your Yang:"
	y_lbl.add_theme_font_size_override("font_size", 11)
	y_lbl.add_theme_color_override("font_color", Color(0.8, 0.76, 0.68))
	yang_row.add_child(y_lbl)

	_shop_yang_label = Label.new()
	_shop_yang_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_shop_yang_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_shop_yang_label.add_theme_font_size_override("font_size", 12)
	_shop_yang_label.add_theme_color_override("font_color", COL_GOLD)
	yang_row.add_child(_shop_yang_label)

	_sell_btn = Button.new()
	_sell_btn.text = "Sell Selected Inv Item"
	_sell_btn.custom_minimum_size = Vector2(0, 28)
	_sell_btn.add_theme_font_size_override("font_size", 11)
	_sell_btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.72))
	_sell_btn.add_theme_stylebox_override("normal", _make_box(Color(0.20, 0.15, 0.08, 0.96), COL_BORDER, 1, 3))
	_sell_btn.add_theme_stylebox_override("hover", _make_box(Color(0.30, 0.22, 0.11, 0.98), COL_BORDER_SEL, 1, 3))
	_sell_btn.pressed.connect(_on_sell_selected_pressed)
	_shop_section.add_child(_sell_btn)

	_shop_status_label = Label.new()
	_shop_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_shop_status_label.add_theme_font_size_override("font_size", 10)
	_shop_status_label.add_theme_color_override("font_color", Color(0.55, 0.94, 0.60))
	_shop_section.add_child(_shop_status_label)

	# --- BLACKSMITH REFINE SECTION ---
	_refine_section = VBoxContainer.new()
	_refine_section.visible = false
	_refine_section.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_refine_section.add_theme_constant_override("separation", 8)
	root.add_child(_refine_section)

	var forge_intro := Label.new()
	forge_intro.text = "Blacksmith Upgrade Preview"
	forge_intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	forge_intro.add_theme_font_size_override("font_size", 12)
	forge_intro.add_theme_color_override("font_color", COL_GOLD)
	_refine_section.add_child(forge_intro)

	var compare_hbox := HBoxContainer.new()
	compare_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	compare_hbox.add_theme_constant_override("separation", 14)
	_refine_section.add_child(compare_hbox)

	# Current Item card
	var cur_col := VBoxContainer.new()
	cur_col.alignment = BoxContainer.ALIGNMENT_CENTER
	cur_col.custom_minimum_size = Vector2(110, 0)
	compare_hbox.add_child(cur_col)

	var cur_tag := Label.new()
	cur_tag.text = "Current Item"
	cur_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cur_tag.add_theme_font_size_override("font_size", 10)
	cur_tag.add_theme_color_override("font_color", Color(0.75, 0.72, 0.65))
	cur_col.add_child(cur_tag)

	var cur_center := CenterContainer.new()
	cur_col.add_child(cur_center)
	_refine_cur_panel = PanelContainer.new()
	_refine_cur_panel.custom_minimum_size = Vector2(56, 56)
	_refine_cur_panel.add_theme_stylebox_override("panel", _make_box(COL_SLOT, COL_BORDER, 1, 3))
	_refine_cur_panel.mouse_entered.connect(func() -> void:
		if _refine_cur_vnum > 0:
			var it: Dictionary = PlayerState.inventory.get(_refine_inv_cell, {"vnum": _refine_cur_vnum})
			var cur_attrs: Array = it.get("attrs", [])
			var cur_socks: Array = it.get("sockets", [])
			_show_item_tooltip(_refine_cur_vnum, cur_attrs, cur_socks, int(it.get("refine_elem", 0)), "Current equipment")
	)
	_refine_cur_panel.mouse_exited.connect(_hide_tooltip)
	cur_center.add_child(_refine_cur_panel)

	_refine_cur_icon = TextureRect.new()
	_refine_cur_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_refine_cur_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_refine_cur_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_refine_cur_panel.add_child(_refine_cur_icon)

	_refine_cur_name = Label.new()
	_refine_cur_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_refine_cur_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_refine_cur_name.add_theme_font_size_override("font_size", 11)
	cur_col.add_child(_refine_cur_name)

	# Arrow
	var arrow_lbl := Label.new()
	arrow_lbl.text = "==>"
	arrow_lbl.add_theme_font_size_override("font_size", 18)
	arrow_lbl.add_theme_color_override("font_color", COL_GOLD)
	compare_hbox.add_child(arrow_lbl)

	# Next +1 Item card
	var next_col := VBoxContainer.new()
	next_col.alignment = BoxContainer.ALIGNMENT_CENTER
	next_col.custom_minimum_size = Vector2(110, 0)
	compare_hbox.add_child(next_col)

	var next_tag := Label.new()
	next_tag.text = "Upgrade (+1)"
	next_tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	next_tag.add_theme_font_size_override("font_size", 10)
	next_tag.add_theme_color_override("font_color", Color(0.55, 0.95, 0.62))
	next_col.add_child(next_tag)

	var next_center := CenterContainer.new()
	next_col.add_child(next_center)
	_refine_next_panel = PanelContainer.new()
	_refine_next_panel.custom_minimum_size = Vector2(56, 56)
	_refine_next_panel.add_theme_stylebox_override("panel", _make_box(Color(0.14, 0.12, 0.08, 0.96), COL_BORDER_SEL, 2, 3))
	_refine_next_panel.mouse_entered.connect(func() -> void:
		if _refine_next_vnum > 0:
			var it: Dictionary = PlayerState.inventory.get(_refine_inv_cell, {})
			var next_attrs: Array = it.get("attrs", [])
			var next_socks: Array = it.get("sockets", [])
			_show_item_tooltip(_refine_next_vnum, next_attrs, next_socks, int(it.get("refine_elem", 0)), "Result on success")
	)
	_refine_next_panel.mouse_exited.connect(_hide_tooltip)
	next_center.add_child(_refine_next_panel)

	_refine_next_icon = TextureRect.new()
	_refine_next_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_refine_next_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_refine_next_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_refine_next_panel.add_child(_refine_next_icon)

	_refine_next_name = Label.new()
	_refine_next_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_refine_next_name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_refine_next_name.add_theme_font_size_override("font_size", 11)
	_refine_next_name.add_theme_color_override("font_color", COL_GOLD)
	next_col.add_child(_refine_next_name)

	# Success chance bar
	var chance_box := PanelContainer.new()
	chance_box.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_DIM, 1, 3))
	_refine_section.add_child(chance_box)
	var chance_vbox := VBoxContainer.new()
	chance_vbox.add_theme_constant_override("separation", 4)
	chance_box.add_child(chance_vbox)

	_refine_chance_lbl = Label.new()
	_refine_chance_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_refine_chance_lbl.add_theme_font_size_override("font_size", 12)
	chance_vbox.add_child(_refine_chance_lbl)

	_refine_chance_bar = ProgressBar.new()
	_refine_chance_bar.max_value = 100
	_refine_chance_bar.custom_minimum_size = Vector2(0, 14)
	_refine_chance_bar.show_percentage = false
	chance_vbox.add_child(_refine_chance_bar)

	_refine_cost_lbl = Label.new()
	_refine_cost_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_refine_cost_lbl.add_theme_font_size_override("font_size", 12)
	chance_vbox.add_child(_refine_cost_lbl)

	var warn_lbl := Label.new()
	warn_lbl.text = "Warning: Failure may downgrade or break the item."
	warn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	warn_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	warn_lbl.add_theme_font_size_override("font_size", 10)
	warn_lbl.add_theme_color_override("font_color", Color(0.95, 0.56, 0.45))
	_refine_section.add_child(warn_lbl)

	var btn_hbox := HBoxContainer.new()
	btn_hbox.add_theme_constant_override("separation", 8)
	_refine_section.add_child(btn_hbox)

	_refine_btn = Button.new()
	_refine_btn.text = "Refine"
	_refine_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_refine_btn.custom_minimum_size = Vector2(0, 32)
	_refine_btn.add_theme_font_size_override("font_size", 13)
	_refine_btn.add_theme_color_override("font_color", COL_GOLD)
	_refine_btn.add_theme_stylebox_override("normal", _make_box(Color(0.24, 0.19, 0.08, 0.98), COL_BORDER_SEL, 1, 3))
	_refine_btn.add_theme_stylebox_override("hover", _make_box(Color(0.36, 0.27, 0.11, 1.0), COL_BORDER_SEL, 1, 3))
	_refine_btn.pressed.connect(_on_refine_confirm_pressed)
	btn_hbox.add_child(_refine_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "Cancel"
	cancel_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_btn.custom_minimum_size = Vector2(0, 32)
	cancel_btn.add_theme_font_size_override("font_size", 12)
	cancel_btn.pressed.connect(close_refine)
	btn_hbox.add_child(cancel_btn)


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


func set_selected_inventory_cell(cell: int) -> void:
	_selected_inv_cell = cell
	_refresh_currency_and_sell()


func open_shop(shop_name: String, items: Array) -> void:
	current_mode = Mode.SHOP
	_shop_name = shop_name if not shop_name.is_empty() else "NPC Shop"
	_shop_items = items
	_title_label.text = _shop_name
	_shop_section.visible = true
	_refine_section.visible = false
	_shop_status_label.text = ""
	custom_minimum_size = Vector2(310, 385)
	_rebuild_shop_grid()
	_refresh_currency_and_sell()
	reset_size()
	show()


func close_shop() -> void:
	if current_mode == Mode.SHOP:
		current_mode = Mode.NONE
		_hide_tooltip()
		hide()
		closed.emit()


func open_refine(inv_cell: int, item_vnum: int, next_vnum: int, cost: int, chance: int) -> void:
	current_mode = Mode.REFINE
	_refine_inv_cell = inv_cell
	_refine_cur_vnum = item_vnum
	_refine_next_vnum = next_vnum
	_refine_cost = cost
	_refine_chance = clampi(chance, 0, 100)

	_title_label.text = "Blacksmith — Refine Item"
	_shop_section.visible = false
	_refine_section.visible = true
	custom_minimum_size = Vector2(330, 320)

	_refine_cur_icon.texture = ItemDB.get_item_icon(item_vnum)
	_refine_cur_name.text = ItemDB.get_item_name(item_vnum)
	_refine_next_icon.texture = ItemDB.get_item_icon(next_vnum)
	_refine_next_name.text = ItemDB.get_item_name(next_vnum)

	_refine_chance_bar.value = _refine_chance
	var ch_col := Color(0.42, 0.95, 0.48) if _refine_chance >= 70 else (COL_GOLD if _refine_chance >= 45 else Color(0.95, 0.35, 0.30))
	_refine_chance_lbl.text = "Success Rate: %d%%" % _refine_chance
	_refine_chance_lbl.add_theme_color_override("font_color", ch_col)
	var fill := StyleBoxFlat.new()
	fill.bg_color = ch_col
	fill.set_corner_radius_all(2)
	_refine_chance_bar.add_theme_stylebox_override("fill", fill)

	_refresh_currency_and_sell()
	reset_size()
	show()


func close_refine() -> void:
	if current_mode == Mode.REFINE:
		current_mode = Mode.NONE
		_hide_tooltip()
		hide()
		closed.emit()


func _rebuild_shop_grid() -> void:
	for ch in _shop_grid.get_children():
		ch.queue_free()

	for i in range(_shop_items.size()):
		var raw_entry = _shop_items[i]
		if not (raw_entry is Dictionary):
			continue
		var entry: Dictionary = raw_entry
		var slot_idx: int = int(entry.get("slot", i))
		var vnum: int = int(entry.get("vnum", 0))
		var count: int = maxi(1, int(entry.get("count", 1)))
		var price: int = int(entry.get("price", 0))
		if vnum <= 0:
			continue

		var slot_panel := PanelContainer.new()
		slot_panel.custom_minimum_size = Vector2(50, 50)
		slot_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		slot_panel.add_theme_stylebox_override("panel", _make_box(COL_SLOT, COL_BORDER_DIM, 1, 2))
		_shop_grid.add_child(slot_panel)

		var icon := TextureRect.new()
		icon.texture = ItemDB.get_item_icon(vnum)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
		slot_panel.add_child(icon)

		if count > 1:
			var cnt_lbl := Label.new()
			cnt_lbl.text = str(count)
			cnt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			cnt_lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			cnt_lbl.add_theme_font_size_override("font_size", 10)
			cnt_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
			cnt_lbl.add_theme_constant_override("outline_size", 2)
			cnt_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot_panel.add_child(cnt_lbl)

		slot_panel.mouse_entered.connect(func() -> void:
			slot_panel.add_theme_stylebox_override("panel", _make_box(COL_SLOT_HOVER, COL_BORDER_SEL, 1, 2))
			_shop_hover_label.text = "%s (%dx) — %s Yang" % [ItemDB.get_item_name(vnum), count, _format_number(price)]
			var sh_attrs: Array = entry.get("attrs", [])
			var sh_socks: Array = entry.get("sockets", [])
			_show_item_tooltip(vnum, sh_attrs, sh_socks, 0, "Shop Price: %s Yang | Click to Buy" % _format_number(price))
		)
		slot_panel.mouse_exited.connect(func() -> void:
			slot_panel.add_theme_stylebox_override("panel", _make_box(COL_SLOT, COL_BORDER_DIM, 1, 2))
			_hide_tooltip()
		)
		slot_panel.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton:
				var mb := ev as InputEventMouseButton
				if mb.pressed and (mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT):
					NetClient.send_shop_buy(slot_idx)
					_shop_status_label.text = "Purchased %s!" % ItemDB.get_item_name(vnum)
					slot_panel.accept_event()
		)


func _refresh_currency_and_sell() -> void:
	if _shop_yang_label != null:
		_shop_yang_label.text = "%s Yang" % _format_number(PlayerState.gold)

	var active_cell := _selected_inv_cell if _selected_inv_cell >= 0 else InventoryUI.last_selected_cell
	if _sell_btn != null:
		if active_cell >= 0 and PlayerState.inventory.has(active_cell):
			var it: Dictionary = PlayerState.inventory[active_cell]
			var vnum: int = int(it.get("vnum", 0))
			var proto := ItemDB.get_item(vnum)
			var sell_price: int = maxi(100, int(proto.get("sell_price", 500)))
			_sell_btn.text = "Sell %s (+%s Yang)" % [ItemDB.get_item_name(vnum), _format_number(sell_price)]
			_sell_btn.disabled = false
		else:
			_sell_btn.text = "Sell Selected Inv Item (Select in Inventory)"
			_sell_btn.disabled = true

	if current_mode == Mode.REFINE and _refine_cost_lbl != null:
		var enough := PlayerState.gold >= _refine_cost
		_refine_cost_lbl.text = "Cost: %s Yang   (You have: %s)" % [_format_number(_refine_cost), _format_number(PlayerState.gold)]
		_refine_cost_lbl.add_theme_color_override("font_color", COL_GOLD if enough else Color(0.95, 0.35, 0.30))
		_refine_btn.disabled = not enough or not PlayerState.inventory.has(_refine_inv_cell)


func _on_sell_selected_pressed() -> void:
	var active_cell := _selected_inv_cell if _selected_inv_cell >= 0 else InventoryUI.last_selected_cell
	if active_cell < 0 or not PlayerState.inventory.has(active_cell):
		_shop_status_label.text = "Select an item in Inventory first."
		return
	var vnum: int = int(PlayerState.inventory[active_cell].get("vnum", 0))
	NetClient.send_shop_sell(active_cell)
	_shop_status_label.text = "Sold %s." % ItemDB.get_item_name(vnum)
	_refresh_currency_and_sell()


func _on_refine_confirm_pressed() -> void:
	if _refine_inv_cell < 0:
		return
	NetClient.send_refine_item(_refine_inv_cell)
	close_refine()


func _on_close_pressed() -> void:
	if current_mode == Mode.SHOP:
		current_mode = Mode.NONE
		_hide_tooltip()
		hide()
		if PlayerState != null:
			PlayerState.shop_closed.emit()
		closed.emit()
	else:
		close_refine()


func _show_item_tooltip(vnum: int, attrs: Array, sockets: Array, refine_elem: int, footer_hint: String) -> void:
	for ch in _tooltip_vbox.get_children():
		ch.queue_free()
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

	if not footer_hint.is_empty():
		var sep := HSeparator.new()
		sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tooltip_vbox.add_child(sep)
		var hint := Label.new()
		hint.text = footer_hint
		hint.add_theme_color_override("font_color", COL_GOLD)
		hint.add_theme_font_size_override("font_size", 10)
		hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_tooltip_vbox.add_child(hint)

	_tooltip_panel.reset_size()
	_tooltip_panel.visible = true
	_position_tooltip(get_viewport().get_mouse_position())


func _hide_tooltip() -> void:
	if _tooltip_panel != null:
		_tooltip_panel.visible = false


func _position_tooltip(mouse_pos: Vector2) -> void:
	var vp_size := get_viewport_rect().size
	var tip_size := _tooltip_panel.get_combined_minimum_size()
	var x := mouse_pos.x + 16.0
	if x + tip_size.x > vp_size.x - 8.0:
		x = maxf(8.0, mouse_pos.x - tip_size.x - 14.0)
	var y := clampf(mouse_pos.y - tip_size.y * 0.25, 8.0, maxf(8.0, vp_size.y - tip_size.y - 8.0))
	_tooltip_panel.position = Vector2(x, y)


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
	sb.content_margin_left = 5
	sb.content_margin_right = 5
	sb.content_margin_top = 4
	sb.content_margin_bottom = 4
	return sb
