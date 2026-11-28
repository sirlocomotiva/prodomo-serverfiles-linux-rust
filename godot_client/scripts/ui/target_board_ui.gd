class_name TargetBoardUI
extends Control
## Authentic Metin2 Prodomo 5.3 Top-Center Target Board.
## Implements ENABLE_VIEW_TARGET_DECIMAL_HP (HP / MaxHP + XX.X%), Element Badge,
## ENABLE_SEND_TARGET_INFO (? expandable drop table popup with real item icons),
## and contextual actions (Attack, Talk/Shop, Whisper, Close). Auto-hides when target_vid == 0.

signal whisper_requested(target_name: String)

const ELEMENT_INFO: Dictionary = {
	1: {"name": "Lightning", "color": Color(0.95, 0.88, 0.25)},
	2: {"name": "Fire", "color": Color(1.0, 0.36, 0.18)},
	3: {"name": "Ice", "color": Color(0.42, 0.86, 1.0)},
	4: {"name": "Wind", "color": Color(0.45, 0.95, 0.65)},
	5: {"name": "Earth", "color": Color(0.76, 0.56, 0.32)},
	6: {"name": "Darkness", "color": Color(0.74, 0.44, 0.98)},
}

var _actor_manager: Node = null
var _board_panel: PanelContainer = null
var _name_label: Label = null
var _element_badge: PanelContainer = null
var _element_label: Label = null
var _drop_info_btn: Button = null
var _hp_container: Control = null
var _hp_bar: ProgressBar = null
var _hp_text: Label = null
var _action_row: HBoxContainer = null
var _attack_btn: Button = null
var _talk_btn: Button = null
var _whisper_btn: Button = null
var _close_action_btn: Button = null

# Expandable Target Drop Info Popup (ENABLE_SEND_TARGET_INFO)
var _drop_popup: PanelContainer = null
var _drop_title_label: Label = null
var _drop_stats_label: Label = null
var _drop_list_box: VBoxContainer = null
var _drop_popup_open: bool = false
var _last_vid: int = 0


func _ready() -> void:
	name = "TargetBoardUI"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_TOP)
	offset_left = -185.0
	offset_right = 185.0
	offset_top = 12.0
	offset_bottom = 360.0

	_build_ui()
	if PlayerState and not PlayerState.target_changed.is_connected(_on_target_changed):
		PlayerState.target_changed.connect(_on_target_changed)
	refresh_target()


func bind_actor_manager(am: Node) -> void:
	_actor_manager = am

func _on_target_changed(vid: int) -> void:
	if vid != _last_vid:
		_drop_popup_open = false
		_last_vid = vid
	refresh_target()


func _build_ui() -> void:
	var stack := VBoxContainer.new()
	stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stack.add_theme_constant_override("separation", 5)
	stack.set_anchors_preset(Control.PRESET_TOP_WIDE)
	add_child(stack)

	# Main Target Board Panel
	_board_panel = PanelContainer.new()
	_board_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.085, 0.078, 0.072, 0.93)
	st.border_color = Color(0.68, 0.55, 0.32, 1.0)
	st.set_border_width_all(2)
	st.set_corner_radius_all(4)
	st.content_margin_left = 10
	st.content_margin_right = 8
	st.content_margin_top = 6
	st.content_margin_bottom = 6
	_board_panel.add_theme_stylebox_override("panel", st)
	stack.add_child(_board_panel)

	var board_v := VBoxContainer.new()
	board_v.add_theme_constant_override("separation", 5)
	_board_panel.add_child(board_v)

	# Header Row: Lv.X Name + Element Badge + ? Drop Info + Close
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 6)
	hdr.alignment = BoxContainer.ALIGNMENT_CENTER
	board_v.add_child(hdr)

	_name_label = _make_outlined_label("Lv.1 Target", 13, Color(1.0, 0.92, 0.72))
	_name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	hdr.add_child(_name_label)

	_element_badge = PanelContainer.new()
	_element_badge.visible = false
	var eb_st := StyleBoxFlat.new()
	eb_st.bg_color = Color(0.22, 0.12, 0.08, 0.95)
	eb_st.border_color = Color(0.95, 0.55, 0.25, 0.95)
	eb_st.set_border_width_all(1)
	eb_st.set_corner_radius_all(3)
	eb_st.content_margin_left = 5
	eb_st.content_margin_right = 5
	eb_st.content_margin_top = 1
	eb_st.content_margin_bottom = 1
	_element_badge.add_theme_stylebox_override("panel", eb_st)
	hdr.add_child(_element_badge)

	_element_label = Label.new()
	_element_label.text = "Fire"
	_element_label.add_theme_font_size_override("font_size", 10)
	_element_label.add_theme_color_override("font_color", Color.WHITE)
	_element_badge.add_child(_element_label)

	_drop_info_btn = _make_small_btn("?", "Target Drop Info (ENABLE_SEND_TARGET_INFO)", Color(0.98, 0.85, 0.35))
	_drop_info_btn.custom_minimum_size = Vector2(24, 22)
	_drop_info_btn.pressed.connect(_toggle_drop_popup)
	hdr.add_child(_drop_info_btn)

	var x_btn := _make_small_btn("✕", "Close Target", Color(0.92, 0.62, 0.58))
	x_btn.custom_minimum_size = Vector2(24, 22)
	x_btn.pressed.connect(_close_target)
	hdr.add_child(x_btn)

	# HP Bar Row (ENABLE_VIEW_TARGET_DECIMAL_HP)
	_hp_container = Control.new()
	_hp_container.custom_minimum_size = Vector2(340, 18)
	board_v.add_child(_hp_container)

	_hp_bar = ProgressBar.new()
	_hp_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hp_bar.show_percentage = false
	var hp_bg := StyleBoxFlat.new()
	hp_bg.bg_color = Color(0.18, 0.04, 0.04, 0.95)
	hp_bg.border_color = Color(0.55, 0.44, 0.25, 0.95)
	hp_bg.set_border_width_all(1)
	hp_bg.set_corner_radius_all(2)
	var hp_fill := StyleBoxFlat.new()
	hp_fill.bg_color = Color(0.80, 0.12, 0.12, 1.0)
	hp_fill.set_corner_radius_all(1)
	_hp_bar.add_theme_stylebox_override("background", hp_bg)
	_hp_bar.add_theme_stylebox_override("fill", hp_fill)
	_hp_container.add_child(_hp_bar)

	_hp_text = _make_outlined_label("1,000 / 1,000 (100.0%)", 11, Color(1.0, 0.98, 0.95))
	_hp_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hp_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hp_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hp_container.add_child(_hp_text)

	# Action Buttons Row
	_action_row = HBoxContainer.new()
	_action_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_action_row.add_theme_constant_override("separation", 6)
	board_v.add_child(_action_row)

	_attack_btn = _make_small_btn("Attack", "Attack Target", Color(1.0, 0.65, 0.45))
	_attack_btn.pressed.connect(_on_attack_pressed)
	_action_row.add_child(_attack_btn)

	_talk_btn = _make_small_btn("Talk / Shop", "Interact with NPC", Color(0.55, 0.98, 0.62))
	_talk_btn.pressed.connect(_on_talk_pressed)
	_action_row.add_child(_talk_btn)

	_whisper_btn = _make_small_btn("Whisper", "Send Whisper to Player", Color(0.88, 0.68, 1.0))
	_whisper_btn.pressed.connect(_on_whisper_pressed)
	_action_row.add_child(_whisper_btn)

	_close_action_btn = _make_small_btn("Close", "Clear Target", Color(0.85, 0.82, 0.76))
	_close_action_btn.pressed.connect(_close_target)
	_action_row.add_child(_close_action_btn)

	# Expandable Drop Info Popup Panel
	_drop_popup = PanelContainer.new()
	_drop_popup.visible = false
	_drop_popup.mouse_filter = Control.MOUSE_FILTER_STOP
	var dp_st := StyleBoxFlat.new()
	dp_st.bg_color = Color(0.075, 0.08, 0.095, 0.95)
	dp_st.border_color = Color(0.72, 0.58, 0.34, 1.0)
	dp_st.set_border_width_all(2)
	dp_st.set_corner_radius_all(4)
	dp_st.content_margin_left = 10
	dp_st.content_margin_right = 10
	dp_st.content_margin_top = 8
	dp_st.content_margin_bottom = 8
	_drop_popup.add_theme_stylebox_override("panel", dp_st)
	stack.add_child(_drop_popup)

	var dp_v := VBoxContainer.new()
	dp_v.add_theme_constant_override("separation", 4)
	_drop_popup.add_child(dp_v)

	_drop_title_label = _make_outlined_label("Target Drop Info", 12, Color(1.0, 0.86, 0.42))
	_drop_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dp_v.add_child(_drop_title_label)

	_drop_stats_label = Label.new()
	_drop_stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_drop_stats_label.add_theme_font_size_override("font_size", 10)
	_drop_stats_label.add_theme_color_override("font_color", Color(0.78, 0.82, 0.88))
	dp_v.add_child(_drop_stats_label)

	dp_v.add_child(HSeparator.new())

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(320, 145)
	dp_v.add_child(scroll)

	_drop_list_box = VBoxContainer.new()
	_drop_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_drop_list_box.add_theme_constant_override("separation", 3)
	scroll.add_child(_drop_list_box)


func refresh_target() -> void:
	if not PlayerState or PlayerState.target_vid == 0:
		visible = false
		if _drop_popup:
			_drop_popup.visible = false
		return

	visible = true
	var vid: int = PlayerState.target_vid
	var tname: String = PlayerState.target_name
	var tlvl: int = PlayerState.target_level
	var thp: int = PlayerState.target_hp
	var tmax: int = maxi(1, PlayerState.target_max_hp)
	var trace: int = PlayerState.target_race
	var telem: int = PlayerState.target_element
	var is_pc: bool = PlayerState.target_is_pc

	var actor_type: int = 0
	if _actor_manager and _actor_manager.has_method("get_actor"):
		var a: Variant = _actor_manager.call("get_actor", vid)
		if a != null and is_instance_valid(a):
			actor_type = int(a.get("actor_type"))
			if tname.is_empty():
				tname = str(a.get("actor_name"))
			if trace == 0:
				trace = int(a.get("race"))
	elif not is_pc and MobDB:
		var mproto: Dictionary = MobDB.get_mob(trace)
		actor_type = int(mproto.get("type", 0))

	var is_npc := (not is_pc) and (actor_type == 1)
	var is_stone := (not is_pc) and (actor_type == 2)

	# Name & color coding
	var name_col := Color(1.0, 0.56, 0.52)
	if is_pc:
		name_col = Color(1.0, 0.96, 0.84)
	elif is_npc:
		name_col = Color(0.45, 0.98, 0.48)
	elif is_stone:
		name_col = Color(0.95, 0.62, 1.0)
	elif MobDB and int(MobDB.get_mob(trace).get("rank", 0)) >= MobDB.MobRank.BOSS:
		name_col = Color(1.0, 0.84, 0.25)

	_name_label.text = ("Lv.%d  %s" % [tlvl, tname]) if tlvl > 0 and not is_npc else tname
	_name_label.add_theme_color_override("font_color", name_col)

	# Element badge
	if telem > 0 and ELEMENT_INFO.has(telem):
		var ei: Dictionary = ELEMENT_INFO[telem]
		var ecol: Color = ei["color"] as Color
		_element_label.text = str(ei["name"])
		_element_label.add_theme_color_override("font_color", ecol)
		var eb_st := _element_badge.get_theme_stylebox("panel") as StyleBoxFlat
		if eb_st:
			eb_st.border_color = ecol
		_element_badge.visible = true
	else:
		_element_badge.visible = false

	# HP bar & buttons visibility by target type
	_hp_container.visible = not is_npc
	if not is_npc:
		_update_hp_display(thp, tmax)

	_drop_info_btn.visible = (not is_pc) and (not is_npc)
	_attack_btn.visible = (not is_npc)
	_talk_btn.visible = is_npc
	_whisper_btn.visible = is_pc

	if _drop_popup_open and _drop_info_btn.visible:
		_rebuild_drop_popup(trace, tlvl, tmax, is_stone)
		_drop_popup.visible = true
	else:
		_drop_popup.visible = false


func _update_hp_display(hp: int, max_hp: int) -> void:
	var m: int = maxi(1, max_hp)
	var h: int = 0 if hp <= 0 else clampi(hp, 0, m)
	var pct: float = 0.0 if h <= 0 else (float(h) * 100.0 / float(m))
	_hp_bar.min_value = 0.0
	_hp_bar.max_value = float(m)
	_hp_bar.value = float(h)
	_hp_text.text = "%s / %s  (%.1f%%)" % [
		TaskbarUI._format_number(h),
		TaskbarUI._format_number(m),
		pct,
	]


func _toggle_drop_popup() -> void:
	_drop_popup_open = not _drop_popup_open
	if _drop_popup_open:
		var trace: int = PlayerState.target_race if PlayerState else 0
		var tlvl: int = PlayerState.target_level if PlayerState else 1
		var tmax: int = PlayerState.target_max_hp if PlayerState else 1000
		var is_stone := (MobDB != null and int(MobDB.get_mob(trace).get("type", 0)) == MobDB.MobType.STONE)
		_rebuild_drop_popup(trace, tlvl, tmax, is_stone)
	_drop_popup.visible = _drop_popup_open


func _rebuild_drop_popup(race_id: int, lvl: int, max_hp: int, is_stone: bool) -> void:
	for ch in _drop_list_box.get_children():
		ch.queue_free()

	var tname: String = PlayerState.target_name if PlayerState else "Target"
	_drop_title_label.text = "%s — Drop Table" % tname
	var rank_names: Array[String] = ["Pawn", "S-Pawn", "Knight", "S-Knight", "Boss", "King"]
	var rank_idx: int = 0
	if MobDB:
		rank_idx = clampi(int(MobDB.get_mob(race_id).get("rank", 0)), 0, rank_names.size() - 1)
	_drop_stats_label.text = "Lv.%d  |  Rank: %s  |  Max HP: %s  |  Vnum: %d" % [
		lvl, rank_names[rank_idx], TaskbarUI._format_number(max_hp), race_id
	]

	var drops: Array[Dictionary] = []
	if PlayerState and not PlayerState.target_drops.is_empty():
		drops = PlayerState.target_drops
	else:
		# Synthesize realistic Prodomo drops when server didn't push custom list yet
		drops = [
			{"vnum": 27003, "count": 5, "chance": 65},
			{"vnum": 27006, "count": 5, "chance": 55},
		]
		if is_stone:
			drops.append({"vnum": 50300, "count": 1, "chance": 100})
			drops.append({"vnum": 28430, "count": 1, "chance": 75})
			drops.append({"vnum": 71084, "count": 3, "chance": 45})
			drops.append({"vnum": 25040, "count": 1, "chance": 30})
		elif rank_idx >= MobDB.MobRank.BOSS:
			drops.append({"vnum": 50082, "count": 1, "chance": 100})
			drops.append({"vnum": 27992, "count": 1, "chance": 40})
			drops.append({"vnum": 25040, "count": 2, "chance": 60})
			drops.append({"vnum": 71084, "count": 10, "chance": 85})
		else:
			drops.append({"vnum": 19, "count": 1, "chance": 18})
			drops.append({"vnum": 71084, "count": 1, "chance": 20})

	for d in drops:
		var vnum: int = int(d.get("vnum", 0))
		var cnt: int = maxi(1, int(d.get("count", 1)))
		var chance: int = int(d.get("chance", 0))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)

		var icon_tr := TextureRect.new()
		icon_tr.custom_minimum_size = Vector2(24, 24)
		icon_tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var tex: Texture2D = ItemDB.get_item_icon(vnum) if ItemDB else null
		icon_tr.texture = tex if tex != null else (AssetCache.get_fallback_texture() if AssetCache else null)
		row.add_child(icon_tr)

		var item_name: String = ItemDB.get_item_name(vnum) if ItemDB else ("Item #%d" % vnum)
		var lbl := Label.new()
		lbl.text = "%s x%d" % [item_name, cnt] if cnt > 1 else item_name
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color(0.95, 0.91, 0.78))
		row.add_child(lbl)

		if chance > 0:
			var ch_lbl := Label.new()
			ch_lbl.text = "%d%%" % chance
			ch_lbl.add_theme_font_size_override("font_size", 10)
			ch_lbl.add_theme_color_override("font_color", Color(0.58, 0.94, 0.62))
			row.add_child(ch_lbl)

		_drop_list_box.add_child(row)


func _on_attack_pressed() -> void:
	if PlayerState and PlayerState.target_vid > 0 and NetClient:
		NetClient.send_attack(0, PlayerState.target_vid)


func _on_talk_pressed() -> void:
	if PlayerState and PlayerState.target_vid > 0 and NetClient:
		NetClient.send_npc_click(PlayerState.target_vid)


func _on_whisper_pressed() -> void:
	if PlayerState and not PlayerState.target_name.is_empty():
		whisper_requested.emit(PlayerState.target_name)


func _close_target() -> void:
	_drop_popup_open = false
	if PlayerState:
		PlayerState.clear_target()
	if NetClient:
		NetClient.send_target(0)


func _make_small_btn(txt: String, tip: String, col: Color) -> Button:
	var b := Button.new()
	b.text = txt
	b.tooltip_text = tip
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 11)
	b.add_theme_color_override("font_color", col)
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.14, 0.12, 0.10, 0.95)
	st.border_color = Color(0.55, 0.45, 0.28, 0.95)
	st.set_border_width_all(1)
	st.set_corner_radius_all(3)
	st.content_margin_left = 8
	st.content_margin_right = 8
	st.content_margin_top = 2
	st.content_margin_bottom = 2
	var hov := st.duplicate() as StyleBoxFlat
	hov.bg_color = Color(0.24, 0.20, 0.14, 1.0)
	hov.border_color = Color(0.95, 0.80, 0.42, 1.0)
	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", hov)
	b.add_theme_stylebox_override("pressed", st)
	return b


func _make_outlined_label(txt: String, font_sz: int, col: Color) -> Label:
	var lbl := Label.new()
	lbl.text = txt
	lbl.add_theme_font_size_override("font_size", font_sz)
	lbl.add_theme_color_override("font_color", col)
	lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.94))
	lbl.add_theme_constant_override("outline_size", 3)
	return lbl
