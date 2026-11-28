class_name TaskbarUI
extends Control
## Authentic Metin2 Prodomo 5.3 Bottom Taskbar (54px ornate bar + floating Stat/Skill notify buttons).
## Left: Level medallion + HP/SP/Stamina gauges + 4 sequential circular EXP orbs (0-25-50-75-100%).
## Center: LMB/RMB action buttons + 8 Quickslots (1-4, F1-F4) with real icons, counts, & live cooldowns.
## Right: Yang & Gaya badges + Character (C), Inventory (I), Skills (V), Prodomo Hub (F5), Atlas (M), System (Esc).

signal quickslot_clicked(idx: int)
signal toggle_character_requested(tab_idx: int)
signal toggle_inventory_requested()
signal toggle_prodomo_hub_requested(tab_idx: int)
signal toggle_atlas_requested()
signal toggle_system_menu_requested()

const BAR_HEIGHT := 54.0
const NOTIFY_AREA_HEIGHT := 70.0
const SLOT_LABELS: Array[String] = ["1", "2", "3", "4", "F1", "F2", "F3", "F4"]

var _actor_manager: Node = null

# Bottom bar widgets
var _bar_panel: PanelContainer = null
var _level_badge_label: Label = null
var _hp_bar: ProgressBar = null
var _sp_bar: ProgressBar = null
var _stamina_bar: ProgressBar = null
var _exp_orbs: Array[_ExpOrbControl] = []
var _lmb_btn: Button = null
var _rmb_btn: Button = null
var _lmb_mode: int = 0
var _rmb_mode: int = 0
var _quickslot_widgets: Array[_QuickSlotControl] = []
var _yang_label: Label = null
var _gaya_label: Label = null

# Floating notify buttons above taskbar corners
var _stat_notify_box: VBoxContainer = null
var _stat_notify_label: Label = null
var _skill_notify_box: VBoxContainer = null
var _skill_notify_label: Label = null

var _cooldown_accum: float = 0.0


func _ready() -> void:
	name = "TaskbarUI"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	offset_top = -(BAR_HEIGHT + NOTIFY_AREA_HEIGHT)
	offset_bottom = 0.0
	offset_left = 0.0
	offset_right = 0.0

	_build_ui()
	_connect_signals()
	refresh_all()


func bind_actor_manager(am: Node) -> void:
	_actor_manager = am


func _connect_signals() -> void:
	if PlayerState:
		if not PlayerState.stats_changed.is_connected(refresh_stats):
			PlayerState.stats_changed.connect(refresh_stats)
		if not PlayerState.inventory_changed.is_connected(refresh_quickslots):
			PlayerState.inventory_changed.connect(refresh_quickslots)
		if not PlayerState.quickslots_changed.is_connected(refresh_quickslots):
			PlayerState.quickslots_changed.connect(refresh_quickslots)
		if not PlayerState.skills_changed.is_connected(refresh_quickslots):
			PlayerState.skills_changed.connect(refresh_quickslots)
	if Locale:
		if not Locale.language_changed.is_connected(_on_language_changed):
			Locale.language_changed.connect(_on_language_changed)


func _on_language_changed(_lang: String) -> void:
	refresh_stats()


func _process(delta: float) -> void:
	_cooldown_accum += delta
	if _cooldown_accum >= 0.08:
		_cooldown_accum = 0.0
		_update_quickslot_cooldowns()


func refresh_all() -> void:
	refresh_stats()
	refresh_quickslots()


func _build_ui() -> void:
	# Floating Increase Status notify button (bottom-left above taskbar)
	_stat_notify_box = VBoxContainer.new()
	_stat_notify_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stat_notify_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_stat_notify_box.add_theme_constant_override("separation", 2)
	_stat_notify_box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_stat_notify_box.offset_left = 36.0
	_stat_notify_box.offset_right = 156.0
	_stat_notify_box.offset_top = -(BAR_HEIGHT + 58.0)
	_stat_notify_box.offset_bottom = -(BAR_HEIGHT + 4.0)
	add_child(_stat_notify_box)

	var stat_btn := _make_notify_button(Color(0.16, 0.34, 0.62, 0.94), Color(0.55, 0.78, 1.0), "ST+")
	stat_btn.tooltip_text = "Open Character Status (C)"
	stat_btn.pressed.connect(func() -> void: toggle_character_requested.emit(0))
	var stat_center := CenterContainer.new()
	stat_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stat_center.add_child(stat_btn)
	_stat_notify_box.add_child(stat_center)

	_stat_notify_label = _make_outlined_label("Increase Status", 11, Color(0.95, 0.94, 0.88))
	_stat_notify_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stat_notify_box.add_child(_stat_notify_label)
	_stat_notify_box.visible = false

	# Floating Increase Skills notify button (bottom-right above taskbar)
	_skill_notify_box = VBoxContainer.new()
	_skill_notify_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skill_notify_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_skill_notify_box.add_theme_constant_override("separation", 2)
	_skill_notify_box.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_skill_notify_box.offset_left = -156.0
	_skill_notify_box.offset_right = -32.0
	_skill_notify_box.offset_top = -(BAR_HEIGHT + 58.0)
	_skill_notify_box.offset_bottom = -(BAR_HEIGHT + 4.0)
	add_child(_skill_notify_box)

	var skill_btn := _make_notify_button(Color(0.56, 0.16, 0.18, 0.94), Color(1.0, 0.66, 0.52), "SK+")
	skill_btn.tooltip_text = "Open Skills Window (V)"
	skill_btn.pressed.connect(func() -> void: toggle_character_requested.emit(1))
	var skill_center := CenterContainer.new()
	skill_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	skill_center.add_child(skill_btn)
	_skill_notify_box.add_child(skill_center)

	_skill_notify_label = _make_outlined_label("Increase Skills", 11, Color(0.98, 0.9, 0.86))
	_skill_notify_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_skill_notify_box.add_child(_skill_notify_label)
	_skill_notify_box.visible = false

	# Main 54px ornate Metin2 taskbar docked at bottom
	_bar_panel = PanelContainer.new()
	_bar_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	_bar_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_bar_panel.offset_top = -BAR_HEIGHT
	_bar_panel.offset_bottom = 0.0
	_bar_panel.offset_left = 0.0
	_bar_panel.offset_right = 0.0
	var bar_style := StyleBoxFlat.new()
	bar_style.bg_color = Color(0.085, 0.075, 0.068, 0.95)
	bar_style.border_color = Color(0.55, 0.45, 0.28, 1.0)
	bar_style.border_width_top = 2
	bar_style.border_width_bottom = 1
	bar_style.border_width_left = 1
	bar_style.border_width_right = 1
	bar_style.content_margin_left = 8
	bar_style.content_margin_right = 8
	bar_style.content_margin_top = 4
	bar_style.content_margin_bottom = 4
	_bar_panel.add_theme_stylebox_override("panel", bar_style)
	add_child(_bar_panel)

	var main_row := HBoxContainer.new()
	main_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_row.add_theme_constant_override("separation", 10)
	_bar_panel.add_child(main_row)

	# --- LEFT CLUSTER: Level Medallion + HP/SP/Stamina Bars + 4 EXP Orbs ---
	var left_cluster := HBoxContainer.new()
	left_cluster.alignment = BoxContainer.ALIGNMENT_CENTER
	left_cluster.add_theme_constant_override("separation", 8)
	main_row.add_child(left_cluster)

	# Ornate level medallion
	var medallion := PanelContainer.new()
	medallion.custom_minimum_size = Vector2(40, 40)
	var med_style := StyleBoxFlat.new()
	med_style.bg_color = Color(0.14, 0.11, 0.09, 1.0)
	med_style.border_color = Color(0.76, 0.60, 0.32, 1.0)
	med_style.set_border_width_all(2)
	med_style.set_corner_radius_all(20)
	medallion.add_theme_stylebox_override("panel", med_style)
	left_cluster.add_child(medallion)

	_level_badge_label = _make_outlined_label("1", 13, Color(1.0, 0.88, 0.45))
	_level_badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_level_badge_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_level_badge_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_level_badge_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	medallion.add_child(_level_badge_label)

	# Stacked HP / SP / Stamina bars
	var bars_col := VBoxContainer.new()
	bars_col.alignment = BoxContainer.ALIGNMENT_CENTER
	bars_col.custom_minimum_size = Vector2(126, 42)
	bars_col.add_theme_constant_override("separation", 3)
	left_cluster.add_child(bars_col)

	_hp_bar = _make_gauge_bar(Color(0.78, 0.11, 0.11, 1.0), Color(0.24, 0.05, 0.05, 0.95), 12)
	_sp_bar = _make_gauge_bar(Color(0.12, 0.36, 0.86, 1.0), Color(0.05, 0.11, 0.26, 0.95), 11)
	_stamina_bar = _make_gauge_bar(Color(0.86, 0.72, 0.14, 1.0), Color(0.22, 0.18, 0.05, 0.95), 8)
	bars_col.add_child(_hp_bar)
	bars_col.add_child(_sp_bar)
	bars_col.add_child(_stamina_bar)

	# 4 Sequential Circular EXP Orbs (0..25%, 25..50%, 50..75%, 75..100%)
	var orbs_frame := PanelContainer.new()
	var orb_frame_style := StyleBoxFlat.new()
	orb_frame_style.bg_color = Color(0.06, 0.055, 0.05, 0.9)
	orb_frame_style.border_color = Color(0.45, 0.37, 0.24, 0.9)
	orb_frame_style.set_border_width_all(1)
	orb_frame_style.set_corner_radius_all(4)
	orb_frame_style.content_margin_left = 5
	orb_frame_style.content_margin_right = 5
	orb_frame_style.content_margin_top = 4
	orb_frame_style.content_margin_bottom = 4
	orbs_frame.add_theme_stylebox_override("panel", orb_frame_style)
	left_cluster.add_child(orbs_frame)

	var orbs_row := HBoxContainer.new()
	orbs_row.add_theme_constant_override("separation", 5)
	orbs_row.alignment = BoxContainer.ALIGNMENT_CENTER
	orbs_frame.add_child(orbs_row)

	_exp_orbs.clear()
	for i in range(4):
		var orb := _ExpOrbControl.new()
		orb.custom_minimum_size = Vector2(24, 24)
		orbs_row.add_child(orb)
		_exp_orbs.append(orb)

	# Left spacer
	var spacer_l := Control.new()
	spacer_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer_l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_row.add_child(spacer_l)

	# --- CENTER CLUSTER: LMB Action + 8 Quickslots (1-4 | F1-F4) + RMB Action ---
	var center_cluster := HBoxContainer.new()
	center_cluster.alignment = BoxContainer.ALIGNMENT_CENTER
	center_cluster.add_theme_constant_override("separation", 5)
	main_row.add_child(center_cluster)

	_lmb_btn = _make_action_button("ATK", "Left Mouse: Move & Auto-Attack (click to cycle)")
	_lmb_btn.pressed.connect(_cycle_lmb_mode)
	center_cluster.add_child(_lmb_btn)

	_quickslot_widgets.clear()
	for i in range(8):
		if i == 4:
			var sep := VSeparator.new()
			sep.custom_minimum_size = Vector2(6, 36)
			center_cluster.add_child(sep)
		var slot_w := _QuickSlotControl.new()
		slot_w.setup(i, SLOT_LABELS[i])
		slot_w.clicked.connect(_on_quickslot_clicked)
		center_cluster.add_child(slot_w)
		_quickslot_widgets.append(slot_w)

	_rmb_btn = _make_action_button("CAM", "Right Mouse: Orbit Camera (click to cycle)")
	_rmb_btn.pressed.connect(_cycle_rmb_mode)
	center_cluster.add_child(_rmb_btn)

	# Right spacer
	var spacer_r := Control.new()
	spacer_r.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	spacer_r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_row.add_child(spacer_r)

	# --- RIGHT CLUSTER: Yang/Gaya Badges + Menu Icon Buttons ---
	var right_cluster := HBoxContainer.new()
	right_cluster.alignment = BoxContainer.ALIGNMENT_CENTER
	right_cluster.add_theme_constant_override("separation", 6)
	main_row.add_child(right_cluster)

	# Currency badges stacked neatly
	var currency_col := VBoxContainer.new()
	currency_col.alignment = BoxContainer.ALIGNMENT_CENTER
	currency_col.add_theme_constant_override("separation", 2)
	right_cluster.add_child(currency_col)

	var yang_row := _make_currency_pill(Color(0.98, 0.82, 0.25), "0 Yang")
	_yang_label = yang_row.get_meta(&"value_label") as Label
	yang_row.tooltip_text = "Yang (Gold Currency)"
	currency_col.add_child(yang_row)

	var gaya_row := _make_currency_pill(Color(0.28, 0.88, 0.92), "0 Gaya")
	_gaya_label = gaya_row.get_meta(&"value_label") as Label
	gaya_row.tooltip_text = "Gaya (Gem Currency)"
	currency_col.add_child(gaya_row)

	# Menu Icon Buttons: Character (C), Inventory (I), Skills (V), Prodomo Hub (F5), Atlas (M), System (Esc)
	var btn_specs: Array[Dictionary] = [
		{"text": "C", "tip": "Character Status (C)", "accent": Color(0.88, 0.72, 0.36), "cb": func() -> void: toggle_character_requested.emit(0)},
		{"text": "I", "tip": "Inventory & Equipment (I)", "accent": Color(0.76, 0.62, 0.42), "cb": func() -> void: toggle_inventory_requested.emit()},
		{"text": "V", "tip": "Skills & Doctrines (V)", "accent": Color(0.85, 0.42, 0.38), "cb": func() -> void: toggle_character_requested.emit(1)},
		{"text": "F5", "tip": "Prodomo Feature Hub (F5)", "accent": Color(0.95, 0.78, 0.24), "cb": func() -> void: toggle_prodomo_hub_requested.emit(0)},
		{"text": "M", "tip": "World Atlas & Map Teleport (M)", "accent": Color(0.45, 0.82, 0.56), "cb": func() -> void: toggle_atlas_requested.emit()},
		{"text": "ESC", "tip": "System Menu & Options (Esc)", "accent": Color(0.72, 0.74, 0.78), "cb": func() -> void: toggle_system_menu_requested.emit()},
	]
	for spec in btn_specs:
		var b := _make_menu_icon_button(str(spec["text"]), str(spec["tip"]), spec["accent"] as Color)
		var cb: Callable = spec["cb"] as Callable
		b.pressed.connect(cb)
		right_cluster.add_child(b)


func refresh_stats() -> void:
	if not PlayerState:
		return
	var lvl: int = PlayerState.get_point(PlayerState.Point.LEVEL, 1)
	var hp: int = PlayerState.get_point(PlayerState.Point.HP, 1000)
	var max_hp: int = maxi(1, PlayerState.get_point(PlayerState.Point.MAX_HP, 1000))
	var sp: int = PlayerState.get_point(PlayerState.Point.SP, 500)
	var max_sp: int = maxi(1, PlayerState.get_point(PlayerState.Point.MAX_SP, 500))
	var stam: int = PlayerState.get_point(PlayerState.Point.STAMINA, 1000)
	var max_stam: int = maxi(1, PlayerState.get_point(PlayerState.Point.MAX_STAMINA, 1000))
	var exp_cur: int = maxi(0, PlayerState.get_point(PlayerState.Point.EXP, 0))
	var exp_next: int = maxi(1, PlayerState.get_point(PlayerState.Point.NEXT_EXP, 1000))
	var stat_pts: int = PlayerState.get_point(PlayerState.Point.STAT, 0)
	var skill_pts: int = PlayerState.get_point(PlayerState.Point.SKILL, 0)

	if _level_badge_label:
		_level_badge_label.text = str(lvl)
		_level_badge_label.tooltip_text = "%s — Level %d" % [PlayerState.player_name, lvl]

	if _hp_bar:
		_hp_bar.max_value = float(max_hp)
		_hp_bar.value = clampf(float(hp), 0.0, float(max_hp))
		var hp_pct: float = float(hp) * 100.0 / float(max_hp)
		_hp_bar.tooltip_text = "HP: %s / %s (%.1f%%)" % [_format_number(hp), _format_number(max_hp), hp_pct]

	if _sp_bar:
		_sp_bar.max_value = float(max_sp)
		_sp_bar.value = clampf(float(sp), 0.0, float(max_sp))
		var sp_pct: float = float(sp) * 100.0 / float(max_sp)
		_sp_bar.tooltip_text = "SP: %s / %s (%.1f%%)" % [_format_number(sp), _format_number(max_sp), sp_pct]

	if _stamina_bar:
		_stamina_bar.max_value = float(max_stam)
		_stamina_bar.value = clampf(float(stam), 0.0, float(max_stam))
		_stamina_bar.tooltip_text = "Stamina: %d / %d" % [stam, max_stam]

	# Fill 4 circular EXP orbs sequentially: 0..25%, 25..50%, 50..75%, 75..100%
	var exp_ratio: float = clampf(float(exp_cur) / float(exp_next), 0.0, 1.0)
	var exp_tip := "EXP: %s / %s (%.2f%%)" % [_format_number(exp_cur), _format_number(exp_next), exp_ratio * 100.0]
	for i in range(_exp_orbs.size()):
		var seg_start: float = float(i) * 0.25
		var seg_fill: float = clampf((exp_ratio - seg_start) / 0.25, 0.0, 1.0)
		_exp_orbs[i].set_fill(seg_fill)
		_exp_orbs[i].tooltip_text = exp_tip

	if _yang_label:
		_yang_label.text = "%s Yang" % _format_number(PlayerState.gold)
	if _gaya_label:
		_gaya_label.text = "%s Gaya" % _format_number(PlayerState.gaya)

	# Floating corner notify buttons
	if _stat_notify_box:
		_stat_notify_box.visible = stat_pts > 0
		if stat_pts > 0 and _stat_notify_label:
			var tr_st: String = Locale.tr_ui("TASKBAR_STAT_PLUS", "Increase Status") if Locale else "Increase Status"
			_stat_notify_label.text = "%s (%d)" % [tr_st, stat_pts]
	if _skill_notify_box:
		_skill_notify_box.visible = skill_pts > 0
		if skill_pts > 0 and _skill_notify_label:
			var tr_sk: String = Locale.tr_ui("TASKBAR_SKILL_PLUS", "Increase Skills") if Locale else "Increase Skills"
			_skill_notify_label.text = "%s (%d)" % [tr_sk, skill_pts]


func refresh_quickslots() -> void:
	if not PlayerState:
		return
	for i in range(mini(_quickslot_widgets.size(), PlayerState.quickslots.size())):
		var qs: Dictionary = PlayerState.quickslots[i]
		var qtype: int = int(qs.get("type", PlayerState.QuickSlotType.NONE))
		var pos: int = int(qs.get("pos", 0))
		var w := _quickslot_widgets[i]

		if qtype == PlayerState.QuickSlotType.ITEM:
			var inv_item: Dictionary = PlayerState.inventory.get(pos, {})
			var vnum: int = int(inv_item.get("vnum", 0))
			if vnum > 0:
				var tex: Texture2D = ItemDB.get_item_icon(vnum) if ItemDB else null
				var cnt: int = int(inv_item.get("count", 1))
				var item_name: String = ItemDB.get_item_name(vnum) if ItemDB else ("Item #%d" % vnum)
				w.set_content(tex, str(cnt) if cnt > 1 else "", "[%s] %s" % [SLOT_LABELS[i], item_name], "ITM", Color(0.28, 0.56, 0.34))
			else:
				w.clear_content()
		elif qtype == PlayerState.QuickSlotType.SKILL:
			var skill_vnum: int = pos
			if skill_vnum > 0:
				var sinfo: Dictionary = PlayerState.skill_levels.get(skill_vnum, {})
				var slvl: int = int(sinfo.get("level", 1))
				var sgrade: int = int(sinfo.get("grade", 0))
				var tex: Texture2D = SkillDB.get_skill_icon(skill_vnum, sgrade) if SkillDB else null
				var sname: String = SkillDB.get_skill_name(skill_vnum) if SkillDB else ("Skill #%d" % skill_vnum)
				var sp_cost: int = SkillDB.compute_skill_sp_cost(skill_vnum, slvl) if SkillDB else 50
				var cd_max: float = SkillDB.compute_skill_cooldown(skill_vnum) if SkillDB else 10.0
				var grade_tag := "P" if sgrade >= 3 else ("G" if sgrade == 2 else ("M" if sgrade == 1 else ""))
				var tip := "[%s] %s (Lv.%d)\nSP Cost: %d | Cooldown: %.0fs" % [SLOT_LABELS[i], sname, slvl, sp_cost, cd_max]
				w.set_content(tex, grade_tag, tip, sname.left(3).to_upper(), Color(0.55, 0.24, 0.20))
			else:
				w.clear_content()
		else:
			w.clear_content()
	_update_quickslot_cooldowns()


func _update_quickslot_cooldowns() -> void:
	if not PlayerState:
		return
	for i in range(mini(_quickslot_widgets.size(), PlayerState.quickslots.size())):
		var qs: Dictionary = PlayerState.quickslots[i]
		var qtype: int = int(qs.get("type", PlayerState.QuickSlotType.NONE))
		var pos: int = int(qs.get("pos", 0))
		if qtype == PlayerState.QuickSlotType.SKILL and pos > 0:
			var rem: float = PlayerState.get_skill_cooldown_remaining(pos)
			var total: float = SkillDB.compute_skill_cooldown(pos) if SkillDB else 10.0
			_quickslot_widgets[i].set_cooldown(rem, maxf(0.1, total))
		else:
			_quickslot_widgets[i].set_cooldown(0.0, 1.0)


func _on_quickslot_clicked(idx: int) -> void:
	if _actor_manager and _actor_manager.has_method("trigger_quickslot"):
		_actor_manager.call("trigger_quickslot", idx)
	quickslot_clicked.emit(idx)


func _cycle_lmb_mode() -> void:
	_lmb_mode = (_lmb_mode + 1) % 3
	match _lmb_mode:
		0:
			_lmb_btn.text = "ATK"
			_lmb_btn.tooltip_text = "Left Mouse: Move & Auto-Attack"
		1:
			_lmb_btn.text = "MOV"
			_lmb_btn.tooltip_text = "Left Mouse: Walk Only"
		2:
			_lmb_btn.text = "SKL"
			_lmb_btn.tooltip_text = "Left Mouse: Cast Primary Skill"


func _cycle_rmb_mode() -> void:
	_rmb_mode = (_rmb_mode + 1) % 2
	if _rmb_mode == 0:
		_rmb_btn.text = "CAM"
		_rmb_btn.tooltip_text = "Right Mouse: Orbit Camera"
	else:
		_rmb_btn.text = "USE"
		_rmb_btn.tooltip_text = "Right Mouse: Quick Skill / Camera"


func _make_gauge_bar(fill_col: Color, bg_col: Color, height_px: int) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.custom_minimum_size = Vector2(124, height_px)
	bar.show_percentage = false
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	var bg := StyleBoxFlat.new()
	bg.bg_color = bg_col
	bg.border_color = Color(0.45, 0.37, 0.24, 0.9)
	bg.set_border_width_all(1)
	bg.set_corner_radius_all(2)
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_col
	fill.set_corner_radius_all(1)
	bar.add_theme_stylebox_override("background", bg)
	bar.add_theme_stylebox_override("fill", fill)
	return bar


func _make_currency_pill(dot_col: Color, initial_text: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(118, 20)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.05, 0.045, 0.04, 0.92)
	st.border_color = Color(0.44, 0.36, 0.23, 0.9)
	st.set_border_width_all(1)
	st.set_corner_radius_all(2)
	st.content_margin_left = 5
	st.content_margin_right = 6
	st.content_margin_top = 1
	st.content_margin_bottom = 1
	panel.add_theme_stylebox_override("panel", st)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 5)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(h)

	var dot := ColorRect.new()
	dot.color = dot_col
	dot.custom_minimum_size = Vector2(8, 8)
	dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(dot)

	var lbl := Label.new()
	lbl.text = initial_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl.add_theme_font_size_override("font_size", 11)
	lbl.add_theme_color_override("font_color", Color(0.95, 0.91, 0.78))
	h.add_child(lbl)

	panel.set_meta(&"value_label", lbl)
	return panel


func _make_action_button(label_txt: String, tip: String) -> Button:
	var btn := Button.new()
	btn.text = label_txt
	btn.tooltip_text = tip
	btn.custom_minimum_size = Vector2(36, 36)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 10)
	btn.add_theme_color_override("font_color", Color(0.92, 0.84, 0.62))
	_style_bronze_button(btn, Color(0.15, 0.13, 0.10, 0.96), Color(0.60, 0.48, 0.28))
	return btn


func _make_menu_icon_button(label_txt: String, tip: String, accent: Color) -> Button:
	var btn := Button.new()
	btn.text = label_txt
	btn.tooltip_text = tip
	btn.custom_minimum_size = Vector2(34, 34)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", accent)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 0.95, 0.78))
	_style_bronze_button(btn, Color(0.13, 0.11, 0.09, 0.98), Color(0.58, 0.46, 0.27))
	return btn


func _make_notify_button(bg_col: Color, text_col: Color, label_txt: String) -> Button:
	var btn := Button.new()
	btn.text = label_txt
	btn.custom_minimum_size = Vector2(34, 34)
	btn.focus_mode = Control.FOCUS_NONE
	btn.add_theme_font_size_override("font_size", 11)
	btn.add_theme_color_override("font_color", text_col)
	_style_bronze_button(btn, bg_col, Color(0.86, 0.72, 0.36))
	return btn


func _style_bronze_button(btn: Button, bg: Color, border: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = border
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(3)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg.lightened(0.16)
	hover.border_color = Color(0.95, 0.80, 0.42)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.darkened(0.2)
	pressed.border_color = Color(1.0, 0.86, 0.48)

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)


func _make_outlined_label(txt: String, font_sz: int, col: Color) -> Label:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.92))
	lbl.add_theme_constant_override("outline_size", 3)
	return lbl


static func _format_number(val: int) -> String:
	var neg := val < 0
	var s := str(absi(val))
	var out := ""
	var count := 0
	for i in range(s.length() - 1, -1, -1):
		if count > 0 and count % 3 == 0:
			out = "," + out
		out = s[i] + out
		count += 1
	return ("-" + out) if neg else out


## Inner class: Circular EXP Orb filling smoothly bottom-to-top from 0.0 to 1.0
class _ExpOrbControl extends Control:
	var _fill: float = 0.0

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func set_fill(ratio: float) -> void:
		var clamped := clampf(ratio, 0.0, 1.0)
		if not is_equal_approx(_fill, clamped):
			_fill = clamped
			queue_redraw()

	func _draw() -> void:
		var center := size * 0.5
		var radius := minf(size.x, size.y) * 0.5 - 1.5
		# Dark recessed glass sphere
		draw_circle(center, radius, Color(0.08, 0.07, 0.06, 1.0))

		# Golden liquid fill bottom-to-top clipped to circle chord
		if _fill > 0.005:
			var fill_y := center.y + radius - (_fill * radius * 2.0)
			# Compute exact chord intersection points for crisp horizontal liquid meniscus
			var dy := fill_y - center.y
			var r_inner := radius - 1.0
			if absf(dy) < r_inner:
				var half_chord := sqrt(maxf(0.0, r_inner * r_inner - dy * dy))
				var poly := PackedVector2Array()
				var left_a := atan2(dy, -half_chord)
				var right_a := atan2(dy, half_chord)
				# Arc along bottom from right_a to left_a (increasing angle in screen Y-down coords)
				if left_a < right_a:
					left_a += TAU
				poly.append(Vector2(center.x - half_chord, fill_y))
				poly.append(Vector2(center.x + half_chord, fill_y))
				var arc_steps := 20
				for s in range(arc_steps + 1):
					var a := lerpf(right_a, left_a, float(s) / float(arc_steps))
					poly.append(center + Vector2(cos(a), sin(a)) * r_inner)
				var liquid_col := Color(0.95, 0.76, 0.18, 0.96) if _fill < 0.999 else Color(1.0, 0.88, 0.34, 1.0)
				draw_colored_polygon(poly, liquid_col)
			elif _fill >= 0.995:
				draw_circle(center, r_inner, Color(1.0, 0.86, 0.28, 1.0))

		# Specular glass highlight
		draw_circle(center + Vector2(-radius * 0.32, -radius * 0.32), radius * 0.22, Color(1.0, 1.0, 1.0, 0.28))
		# Antique bronze rim
		draw_arc(center, radius, 0.0, TAU, 32, Color(0.68, 0.55, 0.30, 1.0), 1.6, true)


## Inner class: Interactive Quickslot Box (36x36) with real icon, stack count, key label & live cooldown
class _QuickSlotControl extends Control:
	signal clicked(slot_idx: int)

	var _slot_idx: int = 0
	var _key_label: String = ""
	var _icon_rect: TextureRect = null
	var _fallback_bg: ColorRect = null
	var _fallback_lbl: Label = null
	var _key_lbl: Label = null
	var _count_lbl: Label = null
	var _cd_overlay: ColorRect = null
	var _cd_lbl: Label = null
	var _hovered: bool = false

	func setup(idx: int, key_txt: String) -> void:
		_slot_idx = idx
		_key_label = key_txt
		custom_minimum_size = Vector2(38, 38)
		mouse_filter = Control.MOUSE_FILTER_STOP

		var frame := Panel.new()
		frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.07, 0.065, 0.06, 0.96)
		st.border_color = Color(0.46, 0.38, 0.24, 0.95)
		st.set_border_width_all(1)
		st.set_corner_radius_all(2)
		frame.add_theme_stylebox_override("panel", st)
		add_child(frame)

		_fallback_bg = ColorRect.new()
		_fallback_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
		_fallback_bg.offset_left = 2
		_fallback_bg.offset_top = 2
		_fallback_bg.offset_right = -2
		_fallback_bg.offset_bottom = -2
		_fallback_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fallback_bg.visible = false
		add_child(_fallback_bg)

		_fallback_lbl = Label.new()
		_fallback_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_fallback_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_fallback_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_fallback_lbl.add_theme_font_size_override("font_size", 10)
		_fallback_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8))
		_fallback_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_fallback_lbl.visible = false
		add_child(_fallback_lbl)

		_icon_rect = TextureRect.new()
		_icon_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
		_icon_rect.offset_left = 3
		_icon_rect.offset_top = 3
		_icon_rect.offset_right = -3
		_icon_rect.offset_bottom = -3
		_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_icon_rect)

		_cd_overlay = ColorRect.new()
		_cd_overlay.color = Color(0.02, 0.02, 0.04, 0.68)
		_cd_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cd_overlay.visible = false
		add_child(_cd_overlay)

		_cd_lbl = Label.new()
		_cd_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_cd_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_cd_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_cd_lbl.add_theme_font_size_override("font_size", 12)
		_cd_lbl.add_theme_color_override("font_color", Color(1.0, 0.85, 0.35))
		_cd_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		_cd_lbl.add_theme_constant_override("outline_size", 3)
		_cd_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cd_lbl.visible = false
		add_child(_cd_lbl)

		_key_lbl = Label.new()
		_key_lbl.text = _key_label
		_key_lbl.position = Vector2(3, 1)
		_key_lbl.add_theme_font_size_override("font_size", 9)
		_key_lbl.add_theme_color_override("font_color", Color(0.86, 0.82, 0.72, 0.95))
		_key_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		_key_lbl.add_theme_constant_override("outline_size", 2)
		_key_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_key_lbl)

		_count_lbl = Label.new()
		_count_lbl.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
		_count_lbl.offset_left = -30
		_count_lbl.offset_right = -2
		_count_lbl.offset_top = -15
		_count_lbl.offset_bottom = -1
		_count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		_count_lbl.add_theme_font_size_override("font_size", 10)
		_count_lbl.add_theme_color_override("font_color", Color(1.0, 0.96, 0.78))
		_count_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		_count_lbl.add_theme_constant_override("outline_size", 2)
		_count_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_count_lbl)

		mouse_entered.connect(func() -> void:
			_hovered = true
			queue_redraw()
		)
		mouse_exited.connect(func() -> void:
			_hovered = false
			queue_redraw()
		)

	func set_content(tex: Texture2D, badge_txt: String, tip: String, fallback_txt: String, fallback_col: Color) -> void:
		tooltip_text = tip
		_count_lbl.text = badge_txt
		if tex != null:
			_icon_rect.texture = tex
			_icon_rect.visible = true
			_fallback_bg.visible = false
			_fallback_lbl.visible = false
		else:
			_icon_rect.texture = null
			_icon_rect.visible = false
			_fallback_bg.color = fallback_col
			_fallback_bg.visible = true
			_fallback_lbl.text = fallback_txt
			_fallback_lbl.visible = true

	func clear_content() -> void:
		_icon_rect.texture = null
		_icon_rect.visible = false
		_fallback_bg.visible = false
		_fallback_lbl.visible = false
		_count_lbl.text = ""
		tooltip_text = "Quickslot [%s] (Empty)" % _key_label

	func set_cooldown(remaining: float, total: float) -> void:
		if remaining > 0.05:
			var frac := clampf(remaining / maxf(0.1, total), 0.0, 1.0)
			var h := (size.y - 4.0) * frac
			_cd_overlay.position = Vector2(2.0, 2.0 + (size.y - 4.0 - h))
			_cd_overlay.size = Vector2(size.x - 4.0, h)
			_cd_overlay.visible = true
			_cd_lbl.text = "%.0f" % ceilf(remaining) if remaining >= 1.0 else "%.1f" % remaining
			_cd_lbl.visible = true
		else:
			_cd_overlay.visible = false
			_cd_lbl.visible = false

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				clicked.emit(_slot_idx)
				accept_event()

	func _draw() -> void:
		if _hovered:
			draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), Color(0.95, 0.80, 0.42, 0.85), false, 1.5)
