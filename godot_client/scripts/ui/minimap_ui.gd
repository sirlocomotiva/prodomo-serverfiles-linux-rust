class_name MiniMapUI
extends Control
## Authentic Metin2 Prodomo 5.3 Top-Right Minimap & World Atlas / Map Teleport Window.
## Features circular clipped 138x138 radar with live MapOutdoor minimap.dds tiles, directional
## player arrow, color-coded blips (NPC green, Monster red, Stone purple, Boss gold),
## +/- zoom, M Atlas button, golden ornate EVENT button, RFPS readout, server/channel,
## map name + coordinates, live clock, and searchable World Atlas Teleport popup!

signal event_button_pressed()
signal atlas_toggled(is_open: bool)

const RADAR_SIZE := 138
const ZOOM_SCALES: Array[float] = [0.45, 0.70, 1.0, 1.45, 2.0] # pixels-per-meter multiplier (base = 0.54 px/m)
const BASE_PX_PER_METER := 0.54

const FRIENDLY_MAP_NAMES: Dictionary = {
	"metin2_map_a1": "Shinsoo Village (Yongan)",
	"metin2_map_a3": "Shinsoo 2nd Village (Jayang)",
	"metin2_map_b1": "Chunjo Village (Joan)",
	"metin2_map_b3": "Chunjo 2nd Village (Bokjung)",
	"metin2_map_c1": "Jinno Village (Pyungmoo)",
	"metin2_map_c3": "Jinno 2nd Village (Bakra)",
	"map_a2": "Valley of Seungryong",
	"map_n_threeway": "Valley of Seungryong",
	"metin2_map_n_desert_01": "Yongbi Desert",
	"map_n_snowm_01": "Mount Sohan",
	"metin2_map_n_flame_01": "Doyyumhwan (Fireland)",
	"metin2_map_n_flame_02": "Red Dragon Fortress",
	"metin2_map_n_flame_dragon": "Meley's Lair",
	"metin2_map_deviltower1": "Demon Tower",
	"metin2_map_devilscatacomb": "Devil's Catacomb",
	"metin2_map_spiderdungeon": "Spider Dungeon 1",
	"metin2_map_spiderdungeon_02": "Spider Dungeon 2",
	"metin2_map_spiderdungeon_03": "Spider Baroness Lair",
	"metin2_map_skipia_dungeon_01": "Grotto of Exile 1",
	"metin2_map_skipia_dungeon_02": "Grotto of Exile 2",
	"metin2_map_skipia_dungeon_boss": "Beran-Setaou's Lair",
	"metin2_map_trent": "Ghost Forest (Lungsam)",
	"metin2_map_trent02": "Red Forest",
	"metin2_map_milgyo": "Hwang Temple",
	"metin2_map_wl_01": "Snakefield",
	"metin2_map_nusluck01": "Land of Giants",
	"metin2_map_bayblacksand": "Nephrite Bay",
	"metin2_map_capedragonhead": "Cape Dragon Fire",
	"metin2_map_dawnmistwood": "Gautama Cliff",
	"metin2_map_mt_thunder": "Thunder Mountains",
	"metin2_map_defensewave": "Ship Defense (Hydra)",
	"demon_dungeon": "Demon Dungeon",
	"metin2_map_oxevent": "OX Event Arena",
	"metin2_map_duel": "Duel Arena",
}

var _map_outdoor: Node = null
var _actor_manager: Node = null
var _camera: Node = null

var _zoom_idx: int = 2
var _radar_expanded: bool = true
var _ui_timer: float = 0.0

# Top-right HUD widgets
var _hud_corner: Control = null
var _fps_label: Label = null
var _event_btn: Button = null
var _radar_holder: Control = null
var _radar_canvas: _RadarCanvas = null
var _collapse_btn: Button = null
var _server_label: Label = null
var _map_coords_label: Label = null
var _clock_label: Label = null

# World Atlas / Map Teleport popup
var _atlas_window: PanelContainer = null
var _atlas_search: LineEdit = null
var _atlas_list: ItemList = null
var _atlas_preview: _AtlasPreviewCanvas = null
var _atlas_info_label: Label = null
var _atlas_warp_btn: Button = null
var _all_maps: Array[String] = []
var _filtered_maps: Array[String] = []
var _selected_map_name: String = ""
var _atlas_dragging: bool = false
var _atlas_drag_offset: Vector2 = Vector2.ZERO


func _ready() -> void:
	name = "MiniMapUI"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_build_corner_hud()
	_build_atlas_window()
	_refresh_info_labels()


func bind_world(map_outdoor: Node, actor_manager: Node, camera: Node) -> void:
	_map_outdoor = map_outdoor
	_actor_manager = actor_manager
	_camera = camera
	if _radar_canvas:
		_radar_canvas.bind_refs(map_outdoor, actor_manager, camera)
	if _atlas_preview:
		_atlas_preview.bind_refs(map_outdoor, actor_manager)
	_refresh_map_catalog()
	_refresh_info_labels()


func toggle_atlas() -> void:
	if _atlas_window == null:
		return
	if _atlas_window.visible:
		close_atlas()
	else:
		_refresh_map_catalog()
		_atlas_window.visible = true
		if _atlas_preview:
			_atlas_preview.queue_redraw()
		atlas_toggled.emit(true)


func close_atlas() -> void:
	if _atlas_window and _atlas_window.visible:
		_atlas_window.visible = false
		atlas_toggled.emit(false)


func is_atlas_open() -> bool:
	return _atlas_window != null and _atlas_window.visible


func _process(delta: float) -> void:
	if _radar_canvas and _radar_expanded:
		_radar_canvas.set_zoom_scale(ZOOM_SCALES[_zoom_idx] * BASE_PX_PER_METER)
		_radar_canvas.queue_redraw()
	if _atlas_window and _atlas_window.visible and _atlas_preview:
		_atlas_preview.queue_redraw()

	_ui_timer += delta
	if _ui_timer >= 0.25:
		_ui_timer = 0.0
		_refresh_info_labels()


func _build_corner_hud() -> void:
	_hud_corner = Control.new()
	_hud_corner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_corner.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_hud_corner.offset_left = -280.0
	_hud_corner.offset_right = -6.0
	_hud_corner.offset_top = 4.0
	_hud_corner.offset_bottom = 260.0
	add_child(_hud_corner)

	# RFPS / UFPS readout (matching top-right of 0817_194403.jpg)
	_fps_label = _make_outlined_label("RFPS: 60  UFPS: 60", 11, Color(0.96, 0.96, 0.96))
	_fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_fps_label.position = Vector2(0, 0)
	_fps_label.size = Vector2(266, 18)
	_hud_corner.add_child(_fps_label)

	# Golden Ornate EVENT banner button to the left of the radar (matching 0817_194403.jpg)
	_event_btn = Button.new()
	_event_btn.text = "EVENT"
	_event_btn.tooltip_text = "Open In-Game Events & Daily Gifts (Prodomo Hub)"
	_event_btn.focus_mode = Control.FOCUS_NONE
	_event_btn.position = Vector2(18, 30)
	_event_btn.size = Vector2(96, 34)
	_event_btn.add_theme_font_size_override("font_size", 14)
	_event_btn.add_theme_color_override("font_color", Color(1.0, 0.89, 0.42))
	_event_btn.add_theme_color_override("font_hover_color", Color(1.0, 0.97, 0.72))
	_event_btn.add_theme_color_override("font_outline_color", Color(0.18, 0.09, 0.02, 1.0))
	_event_btn.add_theme_constant_override("outline_size", 3)

	var ev_norm := StyleBoxFlat.new()
	ev_norm.bg_color = Color(0.16, 0.11, 0.04, 0.94)
	ev_norm.border_color = Color(0.92, 0.72, 0.24, 1.0)
	ev_norm.set_border_width_all(2)
	ev_norm.set_corner_radius_all(12)
	var ev_hov := ev_norm.duplicate() as StyleBoxFlat
	ev_hov.bg_color = Color(0.28, 0.19, 0.06, 0.98)
	ev_hov.border_color = Color(1.0, 0.88, 0.42, 1.0)
	var ev_prs := ev_norm.duplicate() as StyleBoxFlat
	ev_prs.bg_color = Color(0.12, 0.08, 0.03, 0.98)
	_event_btn.add_theme_stylebox_override("normal", ev_norm)
	_event_btn.add_theme_stylebox_override("hover", ev_hov)
	_event_btn.add_theme_stylebox_override("pressed", ev_prs)
	_event_btn.pressed.connect(func() -> void: event_button_pressed.emit())
	_hud_corner.add_child(_event_btn)

	# Radar Holder (138x138 + ring buttons)
	_radar_holder = Control.new()
	_radar_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_radar_holder.position = Vector2(126, 18)
	_radar_holder.size = Vector2(RADAR_SIZE + 12, RADAR_SIZE + 12)
	_hud_corner.add_child(_radar_holder)

	# Hardware circular alpha mask clipping all tile/blip drawing cleanly to 138x138 circle
	var clip_mask := TextureRect.new()
	clip_mask.position = Vector2(6, 6)
	clip_mask.size = Vector2(RADAR_SIZE, RADAR_SIZE)
	clip_mask.texture = _create_circle_mask_texture(RADAR_SIZE)
	clip_mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	clip_mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_radar_holder.add_child(clip_mask)

	_radar_canvas = _RadarCanvas.new()
	_radar_canvas.position = Vector2.ZERO
	_radar_canvas.size = Vector2(RADAR_SIZE, RADAR_SIZE)
	clip_mask.add_child(_radar_canvas)

	# Ornate circular bronze/gold bezel frame drawn on top of the clipped radar
	var bezel := _RadarBezelOverlay.new()
	bezel.position = Vector2(6, 6)
	bezel.size = Vector2(RADAR_SIZE, RADAR_SIZE)
	bezel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_radar_holder.add_child(bezel)

	# Ring mini buttons matching Metin2 layout: M (Atlas), +/- (Zoom), Collapse
	var atlas_btn := _make_ring_button("M", "Open World Atlas & Map Teleport (M)")
	atlas_btn.position = Vector2(2, 16)
	atlas_btn.pressed.connect(toggle_atlas)
	_radar_holder.add_child(atlas_btn)

	_collapse_btn = _make_ring_button("×", "Hide / Show Minimap Radar")
	_collapse_btn.position = Vector2(RADAR_SIZE - 14, 4)
	_collapse_btn.pressed.connect(_toggle_radar_expanded)
	_radar_holder.add_child(_collapse_btn)

	var zoom_in_btn := _make_ring_button("+", "Zoom In Minimap")
	zoom_in_btn.position = Vector2(RADAR_SIZE - 14, RADAR_SIZE - 28)
	zoom_in_btn.pressed.connect(func() -> void:
		_zoom_idx = mini(ZOOM_SCALES.size() - 1, _zoom_idx + 1)
	)
	_radar_holder.add_child(zoom_in_btn)

	var zoom_out_btn := _make_ring_button("-", "Zoom Out Minimap")
	zoom_out_btn.position = Vector2(RADAR_SIZE - 34, RADAR_SIZE - 12)
	zoom_out_btn.pressed.connect(func() -> void:
		_zoom_idx = maxi(0, _zoom_idx - 1)
	)
	_radar_holder.add_child(zoom_out_btn)

	# Info readout below radar (centered under the 138x138 circle)
	var info_box := VBoxContainer.new()
	info_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_box.position = Vector2(12, 170)
	info_box.size = Vector2(256, 72)
	info_box.add_theme_constant_override("separation", 1)
	_hud_corner.add_child(info_box)

	_server_label = _make_outlined_label("prodomo_rust, CH1", 11, Color(0.95, 0.93, 0.85))
	_server_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	info_box.add_child(_server_label)

	_map_coords_label = _make_outlined_label("Jinno Village (470, 620)", 11, Color(0.98, 0.88, 0.56))
	_map_coords_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	info_box.add_child(_map_coords_label)

	_clock_label = _make_outlined_label("[00:00:00 - 01/01/26]", 10, Color(0.86, 0.88, 0.92))
	_clock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	info_box.add_child(_clock_label)


func _toggle_radar_expanded() -> void:
	_radar_expanded = not _radar_expanded
	for ch in _radar_holder.get_children():
		if ch != _collapse_btn:
			(ch as CanvasItem).visible = _radar_expanded
	_collapse_btn.text = "×" if _radar_expanded else "O"


func _refresh_info_labels() -> void:
	if _fps_label:
		var fps: int = int(Engine.get_frames_per_second())
		_fps_label.text = "RFPS: %d  UFPS: %d" % [fps, fps]

	if _server_label:
		var srv: String = "prodomo_rust"
		var ch_name: String = "CH1"
		var sec_tag: String = ""
		if NetClient:
			if not str(NetClient.server_name).is_empty():
				srv = str(NetClient.server_name)
			if not str(NetClient.channel_name).is_empty():
				ch_name = str(NetClient.channel_name)
			if NetClient.mode == NetClient.Mode.ONLINE_TCP:
				sec_tag = " [PM2V1]" if NetClient.is_modern_aead() else " [XTEA]"
		_server_label.text = "%s, %s%s" % [srv, ch_name, sec_tag]
	if _map_coords_label:
		var map_id: String = PlayerState.map_name if PlayerState else "metin2_map_c1"
		var pos: Vector3 = _get_player_pos()
		var display_name: String = _get_friendly_map_name(map_id)
		_map_coords_label.text = "%s (%d, %d)" % [display_name, int(pos.x), int(pos.z)]

	if _clock_label:
		var dt: Dictionary = Time.get_datetime_dict_from_system()
		var hh: int = int(dt.get("hour", 0))
		var mm: int = int(dt.get("minute", 0))
		var ss: int = int(dt.get("second", 0))
		var mo: int = int(dt.get("month", 1))
		var dy: int = int(dt.get("day", 1))
		var yr: int = int(dt.get("year", 2026)) % 100
		_clock_label.text = "[%02d:%02d:%02d - %02d/%02d/%02d]" % [hh, mm, ss, mo, dy, yr]


func _get_player_pos() -> Vector3:
	if _actor_manager and _actor_manager.has_method("get_main_actor"):
		var main_actor: Variant = _actor_manager.call("get_main_actor")
		if main_actor != null and main_actor is Node3D:
			return (main_actor as Node3D).global_position
	if PlayerState:
		return PlayerState.world_pos
	return Vector3.ZERO


func _build_atlas_window() -> void:
	_atlas_window = PanelContainer.new()
	_atlas_window.visible = false
	_atlas_window.mouse_filter = Control.MOUSE_FILTER_STOP
	_atlas_window.set_anchors_preset(Control.PRESET_CENTER)
	_atlas_window.offset_left = -360.0
	_atlas_window.offset_right = 360.0
	_atlas_window.offset_top = -245.0
	_atlas_window.offset_bottom = 245.0

	var win_style := StyleBoxFlat.new()
	win_style.bg_color = Color(0.08, 0.072, 0.065, 0.95)
	win_style.border_color = Color(0.68, 0.54, 0.30, 1.0)
	win_style.set_border_width_all(2)
	win_style.set_corner_radius_all(4)
	win_style.content_margin_left = 10
	win_style.content_margin_right = 10
	win_style.content_margin_top = 8
	win_style.content_margin_bottom = 10
	_atlas_window.add_theme_stylebox_override("panel", win_style)
	add_child(_atlas_window)

	var root_v := VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 8)
	_atlas_window.add_child(root_v)

	# Draggable Titlebar
	var title_bar := PanelContainer.new()
	title_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	var tb_style := StyleBoxFlat.new()
	tb_style.bg_color = Color(0.16, 0.13, 0.09, 0.96)
	tb_style.border_color = Color(0.56, 0.44, 0.25, 0.9)
	tb_style.set_border_width_all(1)
	tb_style.content_margin_left = 10
	tb_style.content_margin_right = 6
	tb_style.content_margin_top = 4
	tb_style.content_margin_bottom = 4
	title_bar.add_theme_stylebox_override("panel", tb_style)
	title_bar.gui_input.connect(_on_atlas_title_input)
	root_v.add_child(title_bar)

	var tb_row := HBoxContainer.new()
	title_bar.add_child(tb_row)

	var title_lbl := _make_outlined_label("World Atlas & Map Teleport (M)", 14, Color(0.98, 0.86, 0.48))
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tb_row.add_child(title_lbl)

	var close_btn := Button.new()
	close_btn.text = "✕"
	close_btn.custom_minimum_size = Vector2(26, 24)
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(close_atlas)
	tb_row.add_child(close_btn)

	# Main split: Left = Current Map Tile Atlas Preview, Right = Searchable Map Catalog + Warp
	var split := HBoxContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_theme_constant_override("separation", 12)
	root_v.add_child(split)

	# Left column: Current Map Overview
	var left_v := VBoxContainer.new()
	left_v.custom_minimum_size = Vector2(320, 0)
	left_v.add_theme_constant_override("separation", 6)
	split.add_child(left_v)

	var map_hdr := _make_outlined_label("Current Map Overview (Click map to warp locally)", 11, Color(0.86, 0.82, 0.72))
	left_v.add_child(map_hdr)

	var preview_frame := PanelContainer.new()
	preview_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var pf_style := StyleBoxFlat.new()
	pf_style.bg_color = Color(0.05, 0.05, 0.04, 1.0)
	pf_style.border_color = Color(0.55, 0.45, 0.28, 0.9)
	pf_style.set_border_width_all(1)
	preview_frame.add_theme_stylebox_override("panel", pf_style)
	left_v.add_child(preview_frame)

	_atlas_preview = _AtlasPreviewCanvas.new()
	_atlas_preview.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_atlas_preview.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_atlas_preview.local_warp_requested.connect(_on_atlas_local_warp)
	preview_frame.add_child(_atlas_preview)

	# Right column: World Map List & Instant Teleport
	var right_v := VBoxContainer.new()
	right_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_v.add_theme_constant_override("separation", 6)
	split.add_child(right_v)

	_atlas_search = LineEdit.new()
	_atlas_search.placeholder_text = "Filter maps (e.g. Jinno, Desert, Tower, c1)..."
	_atlas_search.clear_button_enabled = true
	_atlas_search.text_changed.connect(_on_atlas_search_changed)
	right_v.add_child(_atlas_search)

	_atlas_list = ItemList.new()
	_atlas_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_atlas_list.allow_reselect = true
	_atlas_list.item_selected.connect(_on_atlas_map_selected)
	_atlas_list.item_activated.connect(func(_idx: int) -> void: _warp_to_selected_map())
	var list_style := StyleBoxFlat.new()
	list_style.bg_color = Color(0.05, 0.048, 0.045, 0.95)
	list_style.border_color = Color(0.45, 0.37, 0.24, 0.9)
	list_style.set_border_width_all(1)
	_atlas_list.add_theme_stylebox_override("panel", list_style)
	_atlas_list.add_theme_color_override("font_color", Color(0.92, 0.88, 0.78))
	_atlas_list.add_theme_color_override("font_selected_color", Color(1.0, 0.92, 0.45))
	right_v.add_child(_atlas_list)

	_atlas_info_label = _make_outlined_label("Select any map to view info and teleport.", 11, Color(0.84, 0.86, 0.90))
	right_v.add_child(_atlas_info_label)

	var warp_row := HBoxContainer.new()
	warp_row.alignment = BoxContainer.ALIGNMENT_END
	warp_row.add_theme_constant_override("separation", 8)
	right_v.add_child(warp_row)

	_atlas_warp_btn = Button.new()
	_atlas_warp_btn.text = "Warp Here"
	_atlas_warp_btn.custom_minimum_size = Vector2(130, 32)
	_atlas_warp_btn.focus_mode = Control.FOCUS_NONE
	_atlas_warp_btn.add_theme_font_size_override("font_size", 13)
	_atlas_warp_btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
	var wb_style := StyleBoxFlat.new()
	wb_style.bg_color = Color(0.24, 0.17, 0.07, 0.98)
	wb_style.border_color = Color(0.88, 0.70, 0.30, 1.0)
	wb_style.set_border_width_all(2)
	wb_style.set_corner_radius_all(3)
	var wb_hov := wb_style.duplicate() as StyleBoxFlat
	wb_hov.bg_color = Color(0.36, 0.25, 0.09, 1.0)
	_atlas_warp_btn.add_theme_stylebox_override("normal", wb_style)
	_atlas_warp_btn.add_theme_stylebox_override("hover", wb_hov)
	_atlas_warp_btn.pressed.connect(_warp_to_selected_map)
	warp_row.add_child(_atlas_warp_btn)


func _on_atlas_title_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			_atlas_dragging = mb.pressed
			if _atlas_dragging:
				_atlas_drag_offset = _atlas_window.global_position - mb.global_position
	elif event is InputEventMouseMotion and _atlas_dragging:
		var mm := event as InputEventMouseMotion
		_atlas_window.global_position = mm.global_position + _atlas_drag_offset


func _refresh_map_catalog() -> void:
	_all_maps.clear()
	if _map_outdoor and _map_outdoor.has_method("get_all_map_names"):
		var names: PackedStringArray = _map_outdoor.call("get_all_map_names")
		for m in names:
			if not str(m).is_empty():
				_all_maps.append(str(m))
	if _all_maps.is_empty():
		for k in FRIENDLY_MAP_NAMES.keys():
			_all_maps.append(str(k))
	_all_maps.sort()
	_apply_atlas_filter(_atlas_search.text if _atlas_search else "")


func _on_atlas_search_changed(new_text: String) -> void:
	_apply_atlas_filter(new_text)


func _apply_atlas_filter(query: String) -> void:
	if _atlas_list == null:
		return
	_atlas_list.clear()
	_filtered_maps.clear()
	var q := query.strip_edges().to_lower()
	var current_map: String = PlayerState.map_name if PlayerState else ""

	for map_id in _all_maps:
		var friendly := _get_friendly_map_name(map_id)
		if not q.is_empty():
			if not map_id.to_lower().contains(q) and not friendly.to_lower().contains(q):
				continue
		_filtered_maps.append(map_id)
		var label := "%s  [%s]" % [friendly, map_id] if friendly != map_id else map_id
		if map_id == current_map:
			label = "★ " + label
		_atlas_list.add_item(label)

	if not _filtered_maps.is_empty():
		var sel := 0
		for i in range(_filtered_maps.size()):
			if _filtered_maps[i] == _selected_map_name or (_selected_map_name.is_empty() and _filtered_maps[i] == current_map):
				sel = i
				break
		_atlas_list.select(sel)
		_on_atlas_map_selected(sel)


func _on_atlas_map_selected(idx: int) -> void:
	if idx < 0 or idx >= _filtered_maps.size():
		return
	_selected_map_name = _filtered_maps[idx]
	if _atlas_info_label:
		_atlas_info_label.text = "Destination: %s (%s)" % [_get_friendly_map_name(_selected_map_name), _selected_map_name]


func _warp_to_selected_map() -> void:
	if _selected_map_name.is_empty():
		return
	if NetClient:
		NetClient.warp_to_map(_selected_map_name, Vector3.ZERO)
	close_atlas()


func _on_atlas_local_warp(world_pos: Vector3) -> void:
	var map_id: String = PlayerState.map_name if PlayerState else "metin2_map_c1"
	if NetClient:
		NetClient.warp_to_map(map_id, world_pos)
	close_atlas()


static func _get_friendly_map_name(map_id: String) -> String:
	var key := map_id.to_lower()
	if FRIENDLY_MAP_NAMES.has(key):
		return str(FRIENDLY_MAP_NAMES[key])
	return map_id


func _make_ring_button(txt: String, tip: String) -> Button:
	var b := Button.new()
	b.text = txt
	b.tooltip_text = tip
	b.custom_minimum_size = Vector2(22, 22)
	b.size = Vector2(22, 22)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 11)
	b.add_theme_color_override("font_color", Color(0.98, 0.88, 0.56))
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.14, 0.11, 0.08, 0.96)
	st.border_color = Color(0.76, 0.62, 0.34, 1.0)
	st.set_border_width_all(1)
	st.set_corner_radius_all(11)
	var hov := st.duplicate() as StyleBoxFlat
	hov.bg_color = Color(0.26, 0.20, 0.12, 1.0)
	hov.border_color = Color(1.0, 0.86, 0.48, 1.0)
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


static func _create_circle_mask_texture(diameter: int) -> ImageTexture:
	var img := Image.create(diameter, diameter, false, Image.FORMAT_RGBA8)
	var half := float(diameter) * 0.5
	var r := half - 2.0
	for y in range(diameter):
		for x in range(diameter):
			var dx := float(x) + 0.5 - half
			var dy := float(y) + 0.5 - half
			var dist := sqrt(dx * dx + dy * dy)
			var alpha := clampf((r - dist) * 1.5 + 0.5, 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	return ImageTexture.create_from_image(img)


## Inner class: Circular Radar Canvas drawing live MapOutdoor minimap.dds tiles + entity blips + player arrow
class _RadarCanvas extends Control:
	var _map_outdoor: Node = null
	var _actor_manager: Node = null
	var _camera: Node = null
	var _px_per_m: float = BASE_PX_PER_METER

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func bind_refs(map_outdoor: Node, actor_manager: Node, camera: Node) -> void:
		_map_outdoor = map_outdoor
		_actor_manager = actor_manager
		_camera = camera

	func set_zoom_scale(px_per_meter: float) -> void:
		_px_per_m = px_per_meter

	func _draw() -> void:
		var center := size * 0.5
		# Dark earthy map backdrop
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.11, 0.14, 0.09, 1.0))

		var player_pos := _get_player_pos()
		var player_yaw := _get_player_yaw()
		var pcx: int = int(floor(player_pos.x / 256.0))
		var pcy: int = int(floor(player_pos.z / 256.0))
		var tile_px: float = 256.0 * _px_per_m

		# Draw live MapOutdoor minimap.dds tiles around player
		var any_tile := false
		if _map_outdoor and _map_outdoor.has_method("get_minimap_tile"):
			for dy in range(-1, 2):
				for dx in range(-1, 2):
					var cx: int = pcx + dx
					var cy: int = pcy + dy
					if cx < 0 or cy < 0:
						continue
					var tile_tex: Variant = _map_outdoor.call("get_minimap_tile", cx, cy)
					if tile_tex is Texture2D and tile_tex != null:
						var wx0: float = float(cx) * 256.0
						var wz0: float = float(cy) * 256.0
						var sx: float = center.x + (wx0 - player_pos.x) * _px_per_m
						var sy: float = center.y + (wz0 - player_pos.z) * _px_per_m
						draw_texture_rect(tile_tex as Texture2D, Rect2(Vector2(sx, sy), Vector2(tile_px, tile_px)), false)
						any_tile = true

		# Subtle tactical grid overlay if tiles haven't loaded yet
		if not any_tile:
			draw_arc(center, size.x * 0.24, 0.0, TAU, 36, Color(0.32, 0.38, 0.28, 0.4), 1.0, true)
			draw_arc(center, size.x * 0.42, 0.0, TAU, 48, Color(0.32, 0.38, 0.28, 0.35), 1.0, true)
			draw_line(Vector2(center.x, 4), Vector2(center.x, size.y - 4), Color(0.32, 0.38, 0.28, 0.3), 1.0)
			draw_line(Vector2(4, center.y), Vector2(size.x - 4, center.y), Color(0.32, 0.38, 0.28, 0.3), 1.0)

		# Draw color-coded actor blips
		var max_r := size.x * 0.47
		# Draw static map NPC / portal pins received via HEADER_GC_NPC_POSITION (115)
		if PlayerState and not PlayerState.map_npc_positions.is_empty():
			for entry in PlayerState.map_npc_positions:
				var npos: Vector3 = entry.get("pos", Vector3.ZERO)
				var nrel := Vector2((npos.x - player_pos.x) * _px_per_m, (npos.z - player_pos.z) * _px_per_m)
				if nrel.length() > max_r:
					continue
				var np := center + nrel
				var ntype: int = int(entry.get("type", 0))
				if ntype == 3: # Warp / Portal gate -> bright gold/cyan ring
					draw_circle(np, 3.8, Color(0.08, 0.14, 0.18, 0.9))
					draw_circle(np, 2.5, Color(0.32, 0.92, 1.0))
				else:
					draw_circle(np, 3.0, Color(0.04, 0.14, 0.05, 0.85))
					draw_circle(np, 2.0, Color(0.32, 0.94, 0.44))
		if _actor_manager and _actor_manager.has_method("get_all_actors"):
			var actors_dict: Dictionary = _actor_manager.call("get_all_actors")
			for vid_key in actors_dict.keys():
				var actor: Variant = actors_dict[vid_key]
				if actor == null or not is_instance_valid(actor) or not (actor is Node3D):
					continue
				if bool(actor.get("is_main")) or bool(actor.get("is_dead")):
					continue
				var apos: Vector3 = (actor as Node3D).global_position
				var rel := Vector2((apos.x - player_pos.x) * _px_per_m, (apos.z - player_pos.z) * _px_per_m)
				if rel.length() > max_r:
					continue
				var p := center + rel
				var atype: int = int(actor.get("actor_type"))
				var is_pc: bool = bool(actor.get("is_pc"))
				var race_id: int = int(actor.get("race"))

				if is_pc:
					draw_circle(p, 3.0, Color(0.35, 0.78, 1.0))
				elif atype == 1:
					# NPC = green dot
					draw_circle(p, 3.6, Color(0.04, 0.14, 0.05, 0.9))
					draw_circle(p, 2.7, Color(0.24, 0.98, 0.36))
				elif atype == 2:
					# Metin Stone = purple diamond
					var d := 3.8
					var diamond := PackedVector2Array([
						p + Vector2(0, -d), p + Vector2(d, 0),
						p + Vector2(0, d), p + Vector2(-d, 0),
					])
					draw_colored_polygon(diamond, Color(0.82, 0.34, 1.0))
				else:
					# Monster vs Boss
					var is_boss := false
					if MobDB:
						var mproto: Dictionary = MobDB.get_mob(race_id)
						if int(mproto.get("rank", 0)) >= MobDB.MobRank.BOSS:
							is_boss = true
					if int(actor.get("max_hp")) >= 40000:
						is_boss = true
					if is_boss:
						draw_circle(p, 4.6, Color(0.25, 0.12, 0.0, 0.95))
						draw_circle(p, 3.5, Color(1.0, 0.84, 0.16))
					else:
						draw_circle(p, 2.6, Color(0.96, 0.24, 0.24))

		# Draw translucent golden-white camera FOV cone behind the player arrow
		if _camera != null and is_instance_valid(_camera) and _camera.has_method("get_yaw_rad"):
			var cam_yaw: float = float(_camera.call("get_yaw_rad"))
			var cam_look := Vector2(-sin(cam_yaw), -cos(cam_yaw)).normalized()
			var base_angle := atan2(cam_look.y, cam_look.x)
			var half_fov := deg_to_rad(30.0)
			var cone_radius := 26.0
			var cone_pts := PackedVector2Array()
			cone_pts.append(center)
			var cone_steps := 10
			for i in range(cone_steps + 1):
				var ang := base_angle - half_fov + (2.0 * half_fov) * (float(i) / float(cone_steps))
				cone_pts.append(center + Vector2(cos(ang), sin(ang)) * cone_radius)
			draw_colored_polygon(cone_pts, Color(1.0, 0.92, 0.62, 0.22))

		# Draw directional player arrow at radar center
		# ActorInstance.get_forward_dir() = (sin(current_yaw), 0, cos(current_yaw)); radar maps +X->right, +Z->down.
		var dir := Vector2(sin(player_yaw), cos(player_yaw)).normalized()
		var right_v := Vector2(-dir.y, dir.x)
		var tip := center + dir * 7.5
		var tail_l := center - dir * 5.0 + right_v * 4.5
		var tail_r := center - dir * 5.0 - right_v * 4.5
		var notch := center - dir * 2.2
		var arrow_outline := PackedVector2Array([
			center + dir * 9.0,
			center - dir * 6.0 + right_v * 5.6,
			center - dir * 2.8,
			center - dir * 6.0 - right_v * 5.6,
		])
		draw_colored_polygon(arrow_outline, Color(0.08, 0.06, 0.02, 0.95))
		draw_colored_polygon(PackedVector2Array([tip, tail_l, notch, tail_r]), Color(1.0, 0.95, 0.72, 1.0))

	func _get_player_pos() -> Vector3:
		if _actor_manager and _actor_manager.has_method("get_main_actor"):
			var ma: Variant = _actor_manager.call("get_main_actor")
			if ma != null and ma is Node3D:
				return (ma as Node3D).global_position
		return PlayerState.world_pos if PlayerState else Vector3.ZERO

	func _get_player_yaw() -> float:
		if _actor_manager and _actor_manager.has_method("get_main_actor"):
			var ma: Variant = _actor_manager.call("get_main_actor")
			if ma != null and is_instance_valid(ma):
				var cy: Variant = ma.get("current_yaw")
				if cy != null:
					return float(cy)
				if ma is Node3D:
					return (ma as Node3D).rotation.y
		if _camera != null and is_instance_valid(_camera) and _camera.has_method("get_yaw_rad"):
			return float(_camera.call("get_yaw_rad")) + PI
		return 0.0

## Inner class: Ornate Bronze/Gold Bezel drawn around the 138x138 radar
class _RadarBezelOverlay extends Control:
	func _draw() -> void:
		var c := size * 0.5
		var r := size.x * 0.5 - 1.5
		draw_arc(c, r, 0.0, TAU, 64, Color(0.22, 0.16, 0.09, 0.98), 4.5, true)
		draw_arc(c, r - 1.5, 0.0, TAU, 64, Color(0.80, 0.65, 0.34, 1.0), 1.8, true)
		draw_arc(c, r - 4.0, 0.0, TAU, 64, Color(0.45, 0.36, 0.20, 0.9), 1.0, true)
		# Cardinal N indicator at top
		var font := ThemeDB.fallback_font
		if font:
			draw_string(font, Vector2(c.x - 4, 13), "N", HORIZONTAL_ALIGNMENT_CENTER, -1, 10, Color(1.0, 0.88, 0.45))


## Inner class: Composite Map Overview canvas inside the World Atlas popup
class _AtlasPreviewCanvas extends Control:
	signal local_warp_requested(world_pos: Vector3)

	var _map_outdoor: Node = null
	var _actor_manager: Node = null
	var _grid_x: int = 4
	var _grid_y: int = 5

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP

	func bind_refs(map_outdoor: Node, actor_manager: Node) -> void:
		_map_outdoor = map_outdoor
		_actor_manager = actor_manager

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.07, 0.08, 0.06, 1.0))
		_detect_grid_size()

		var pad := 10.0
		var avail := size - Vector2(pad * 2.0, pad * 2.0)
		if avail.x <= 4.0 or avail.y <= 4.0:
			return
		var tile_s := minf(avail.x / float(_grid_x), avail.y / float(_grid_y))
		var total_w := tile_s * float(_grid_x)
		var total_h := tile_s * float(_grid_y)
		var origin := Vector2((size.x - total_w) * 0.5, (size.y - total_h) * 0.5)

		for cy in range(_grid_y):
			for cx in range(_grid_x):
				var rect := Rect2(origin + Vector2(float(cx) * tile_s, float(cy) * tile_s), Vector2(tile_s, tile_s))
				var drew := false
				if _map_outdoor and _map_outdoor.has_method("get_minimap_tile"):
					var tex: Variant = _map_outdoor.call("get_minimap_tile", cx, cy)
					if tex is Texture2D and tex != null:
						draw_texture_rect(tex as Texture2D, rect, false)
						drew = true
				if not drew:
					draw_rect(rect, Color(0.14, 0.17, 0.12, 0.9))
				draw_rect(rect, Color(0.45, 0.40, 0.28, 0.35), false, 1.0)

		var map_w := float(_grid_x) * 256.0
		var map_h := float(_grid_y) * 256.0

		# NPC & Boss blips on Atlas overview
		if _actor_manager and _actor_manager.has_method("get_all_actors"):
			var actors_dict: Dictionary = _actor_manager.call("get_all_actors")
			for vid_key in actors_dict.keys():
				var a: Variant = actors_dict[vid_key]
				if a == null or not is_instance_valid(a) or not (a is Node3D):
					continue
				if bool(a.get("is_main")) or bool(a.get("is_dead")):
					continue
				var atype: int = int(a.get("actor_type"))
				if atype != 1 and atype != 2:
					continue
				var ap: Vector3 = (a as Node3D).global_position
				var px := origin.x + clampf(ap.x / map_w, 0.0, 1.0) * total_w
				var py := origin.y + clampf(ap.z / map_h, 0.0, 1.0) * total_h
				var col := Color(0.24, 0.98, 0.36) if atype == 1 else Color(0.85, 0.38, 1.0)
				draw_circle(Vector2(px, py), 3.0, col)

		# Directional player marker on Atlas overview
		var ppos := PlayerState.world_pos if PlayerState else Vector3.ZERO
		var pyaw: float = 0.0
		if _actor_manager and _actor_manager.has_method("get_main_actor"):
			var ma: Variant = _actor_manager.call("get_main_actor")
			if ma != null and is_instance_valid(ma):
				if ma is Node3D:
					ppos = (ma as Node3D).global_position
				var cy: Variant = ma.get("current_yaw")
				if cy != null:
					pyaw = float(cy)
				elif ma is Node3D:
					pyaw = (ma as Node3D).rotation.y
		var ppx := origin.x + clampf(ppos.x / map_w, 0.0, 1.0) * total_w
		var ppy := origin.y + clampf(ppos.z / map_h, 0.0, 1.0) * total_h
		var pcenter := Vector2(ppx, ppy)
		draw_arc(pcenter, 7.5, 0.0, TAU, 24, Color(1.0, 0.88, 0.25, 0.85), 1.5, true)
		var pdir := Vector2(sin(pyaw), cos(pyaw)).normalized()
		var pright := Vector2(-pdir.y, pdir.x)
		var poutline := PackedVector2Array([
			pcenter + pdir * 8.0,
			pcenter - pdir * 5.2 + pright * 4.8,
			pcenter - pdir * 2.4,
			pcenter - pdir * 5.2 - pright * 4.8,
		])
		var parrow := PackedVector2Array([
			pcenter + pdir * 6.5,
			pcenter - pdir * 4.2 + pright * 3.8,
			pcenter - pdir * 1.8,
			pcenter - pdir * 4.2 - pright * 3.8,
		])
		draw_colored_polygon(poutline, Color(0.08, 0.06, 0.02, 0.95))
		draw_colored_polygon(parrow, Color(1.0, 0.96, 0.76, 1.0))
	func _detect_grid_size() -> void:
		_grid_x = 4
		_grid_y = 5
		if _map_outdoor != null:
			var sx: Variant = _map_outdoor.get("map_size_x")
			var sy: Variant = _map_outdoor.get("map_size_y")
			if sx is int and int(sx) > 0:
				_grid_x = clampi(int(sx), 1, 16)
			if sy is int and int(sy) > 0:
				_grid_y = clampi(int(sy), 1, 16)

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				_detect_grid_size()
				var pad := 10.0
				var avail := size - Vector2(pad * 2.0, pad * 2.0)
				var tile_s := minf(avail.x / float(_grid_x), avail.y / float(_grid_y))
				var total_w := tile_s * float(_grid_x)
				var total_h := tile_s * float(_grid_y)
				var origin := Vector2((size.x - total_w) * 0.5, (size.y - total_h) * 0.5)
				var u := clampf((mb.position.x - origin.x) / maxf(1.0, total_w), 0.02, 0.98)
				var v := clampf((mb.position.y - origin.y) / maxf(1.0, total_h), 0.02, 0.98)
				var wx := u * float(_grid_x) * 256.0
				var wz := v * float(_grid_y) * 256.0
				var wy := 0.0
				if _map_outdoor and _map_outdoor.has_method("get_height"):
					wy = float(_map_outdoor.call("get_height", wx, wz))
				local_warp_requested.emit(Vector3(wx, wy, wz))
				accept_event()
