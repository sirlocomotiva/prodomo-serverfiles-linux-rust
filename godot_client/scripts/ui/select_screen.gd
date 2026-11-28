class_name SelectScreen
extends Control
## Full-screen 3D Character Select UI:
## Live SubViewportContainer + SubViewport with lit 3D stone pedestal rendering the
## selected character's actual .gr2 model (Gr2ModelLoader.build_model_node + wait.gr2)
## with gentle turntable rotation, 4 slot cards, stat gauges, Empire crest, and BGM.

signal create_requested(slot_idx: int)
signal back_to_login_requested()

var _bg_rect: TextureRect = null
var _viewport_container: SubViewportContainer = null
var _viewport: SubViewport = null
var _stage_root: Node3D = null
var _turntable: Node3D = null
var _preview_actor_root: Node3D = null
var _preview_anim_player: AnimationPlayer = null
var _preview_skeleton: Skeleton3D = null
var _preview_sash_bone_proxy: Node3D = null
var _preview_sash_spine_idx: int = -1
var _preview_sash_anim_player: AnimationPlayer = null
var _preview_camera: Camera3D = null
var _dragging_turntable: bool = false
var _last_drag_x: float = 0.0
var _preview_spec: Array = []

var _characters: Array[Dictionary] = []
var _selected_slot: int = 0
var _slot_cards: Array[Button] = []

var _btn_start: Button = null
var _btn_create: Button = null
var _btn_delete: Button = null
var _btn_back: Button = null

var _detail_name_lbl: Label = null
var _detail_class_lbl: Label = null
var _detail_meta_lbl: Label = null
var _empire_flag_rect: TextureRect = null
var _empire_name_lbl: Label = null
var _stat_bars: Dictionary = {} # key -> {bar: ProgressBar, val: Label}

var _delete_confirm_panel: PanelContainer = null
var _delete_code_input: LineEdit = null
var _status_label: Label = null
var _race_mgr: RaceManager = RaceManager.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Metin2UITheme.get_theme()
	_build_ui()
	_build_3d_stage()
	_connect_signals()
	on_screen_entered()


func _process(delta: float) -> void:
	if not visible:
		return
	if _turntable != null and not _dragging_turntable:
		_turntable.rotate_y(delta * 0.42)
	if is_instance_valid(_preview_sash_bone_proxy) and is_instance_valid(_preview_skeleton) and _preview_sash_spine_idx >= 0:
		_preview_sash_bone_proxy.transform = _preview_skeleton.get_bone_global_pose(_preview_sash_spine_idx)


func on_screen_entered() -> void:
	visible = true
	if _bg_rect != null:
		_bg_rect.texture = Metin2UITheme.get_select_background()
	if SoundMgr != null:
		SoundMgr.fade_in_music("bgm/characterselect.mp3", 0.85, 0.7)
	if NetClient != null:
		_update_character_list(NetClient.account_characters)
	else:
		_update_character_list([])


func _connect_signals() -> void:
	if NetClient != null:
		if not NetClient.character_list_updated.is_connected(_on_character_list_updated):
			NetClient.character_list_updated.connect(_on_character_list_updated)
		if not NetClient.character_created.is_connected(_on_character_created):
			NetClient.character_created.connect(_on_character_created)


func _build_ui() -> void:
	# Backdrop behind semi-transparent 3D stage
	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture = Metin2UITheme.get_select_background()
	add_child(_bg_rect)

	# Fullscreen Live 3D SubViewport in background-center
	_viewport_container = SubViewportContainer.new()
	_viewport_container.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_viewport_container.stretch = true
	_viewport_container.gui_input.connect(_on_stage_gui_input)
	add_child(_viewport_container)

	_viewport = SubViewport.new()
	_viewport.transparent_bg = true
	_viewport.own_world_3d = true
	_viewport.msaa_3d = Viewport.MSAA_4X
	_viewport.size = Vector2i(1366, 768)
	_viewport_container.add_child(_viewport)

	# Overlay UI layout
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_theme_constant_override("margin_left", 26)
	margin.add_theme_constant_override("margin_right", 26)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	add_child(margin)

	var root_vbox := VBoxContainer.new()
	root_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_vbox.add_theme_constant_override("separation", 12)
	margin.add_child(root_vbox)

	# Top Title Header
	var top_bar := PanelContainer.new()
	top_bar.add_theme_stylebox_override("panel", Metin2UITheme.make_panel_style(Metin2UITheme.COLOR_BG_PANEL, Metin2UITheme.COLOR_BORDER_GOLD, 2, 3, 10))
	top_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top_bar.custom_minimum_size = Vector2(460, 0)
	root_vbox.add_child(top_bar)

	var top_lbl := Label.new()
	top_lbl.text = "SELECT CHARACTER"
	top_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top_lbl.add_theme_font_size_override("font_size", 22)
	top_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	top_bar.add_child(top_lbl)

	# Middle row: Left Character Slots | Open 3D Stage | Right Stats & Empire
	var mid_hbox := HBoxContainer.new()
	mid_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid_hbox.add_theme_constant_override("separation", 16)
	root_vbox.add_child(mid_hbox)

	# --- LEFT PANEL: 4 Character Slot Cards + Action Buttons ---
	var left_frame := Metin2UITheme.build_ornate_frame(12)
	var left_outer: PanelContainer = left_frame["outer"]
	left_outer.custom_minimum_size = Vector2(330, 0)
	left_outer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_hbox.add_child(left_outer)
	var left_vbox: VBoxContainer = left_frame["vbox"]
	left_vbox.add_child(Metin2UITheme.build_titlebar("CHARACTER SLOTS (4)"))

	for i in range(4):
		var card := Button.new()
		card.custom_minimum_size = Vector2(0, 74)
		card.alignment = HORIZONTAL_ALIGNMENT_LEFT
		card.text = "Slot %d — [Empty]" % (i + 1)
		card.pressed.connect(_on_slot_clicked.bind(i))
		left_vbox.add_child(card)
		_slot_cards.append(card)

	var left_spacer := Control.new()
	left_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.add_child(left_spacer)

	_btn_start = Button.new()
	_btn_start.text = "START GAME"
	_btn_start.custom_minimum_size = Vector2(0, 44)
	_btn_start.add_theme_font_size_override("font_size", 16)
	Metin2UITheme.apply_accent_button(_btn_start)
	_btn_start.pressed.connect(_on_start_pressed)
	left_vbox.add_child(_btn_start)

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 8)
	left_vbox.add_child(action_row)

	_btn_create = Button.new()
	_btn_create.text = "Create Character"
	_btn_create.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_create.custom_minimum_size = Vector2(0, 34)
	_btn_create.pressed.connect(_on_create_pressed)
	action_row.add_child(_btn_create)

	_btn_delete = Button.new()
	_btn_delete.text = "Delete"
	_btn_delete.custom_minimum_size = Vector2(90, 34)
	_btn_delete.pressed.connect(_on_delete_pressed)
	action_row.add_child(_btn_delete)

	_btn_back = Button.new()
	_btn_back.text = "Back to Login"
	_btn_back.custom_minimum_size = Vector2(0, 32)
	_btn_back.pressed.connect(_on_back_pressed)
	left_vbox.add_child(_btn_back)

	# Center passthrough spacer so user can drag-rotate the 3D character
	var stage_spacer := Control.new()
	stage_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stage_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid_hbox.add_child(stage_spacer)

	# --- RIGHT PANEL: Character Stats & Empire Crest ---
	var right_frame := Metin2UITheme.build_ornate_frame(14)
	var right_outer: PanelContainer = right_frame["outer"]
	right_outer.custom_minimum_size = Vector2(310, 0)
	right_outer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mid_hbox.add_child(right_outer)
	var right_vbox: VBoxContainer = right_frame["vbox"]
	right_vbox.add_child(Metin2UITheme.build_titlebar("CHARACTER ATTRIBUTES"))

	_detail_name_lbl = Label.new()
	_detail_name_lbl.text = "—"
	_detail_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_name_lbl.add_theme_font_size_override("font_size", 20)
	_detail_name_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	right_vbox.add_child(_detail_name_lbl)

	_detail_class_lbl = Label.new()
	_detail_class_lbl.text = "Select or create a hero"
	_detail_class_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_class_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_BRIGHT)
	right_vbox.add_child(_detail_class_lbl)

	_detail_meta_lbl = Label.new()
	_detail_meta_lbl.text = ""
	_detail_meta_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_detail_meta_lbl.add_theme_font_size_override("font_size", 12)
	_detail_meta_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_DIM)
	right_vbox.add_child(_detail_meta_lbl)

	right_vbox.add_child(HSeparator.new())

	# Empire crest block
	var emp_row := HBoxContainer.new()
	emp_row.alignment = BoxContainer.ALIGNMENT_CENTER
	emp_row.add_theme_constant_override("separation", 12)
	right_vbox.add_child(emp_row)

	_empire_flag_rect = TextureRect.new()
	_empire_flag_rect.custom_minimum_size = Vector2(64, 44)
	_empire_flag_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_empire_flag_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	emp_row.add_child(_empire_flag_rect)

	_empire_name_lbl = Label.new()
	_empire_name_lbl.text = "Jinno Empire"
	_empire_name_lbl.add_theme_font_size_override("font_size", 16)
	emp_row.add_child(_empire_name_lbl)

	right_vbox.add_child(HSeparator.new())

	# Stat gauges (VIT / INT / STR / DEX)
	var stat_defs: Array[Dictionary] = [
		{"key": "vit", "label": "VIT (Vitality)", "color": Color(0.84, 0.25, 0.22)},
		{"key": "int", "label": "INT (Intelligence)", "color": Color(0.24, 0.50, 0.90)},
		{"key": "str", "label": "STR (Strength)", "color": Color(0.90, 0.56, 0.20)},
		{"key": "dex", "label": "DEX (Dexterity)", "color": Color(0.32, 0.80, 0.44)},
	]
	for sd in stat_defs:
		var s_row := VBoxContainer.new()
		s_row.add_theme_constant_override("separation", 2)
		right_vbox.add_child(s_row)

		var hdr := HBoxContainer.new()
		s_row.add_child(hdr)
		var l_name := Label.new()
		l_name.text = str(sd["label"])
		l_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l_name.add_theme_font_size_override("font_size", 12)
		hdr.add_child(l_name)

		var l_val := Label.new()
		l_val.text = "0"
		l_val.add_theme_font_size_override("font_size", 12)
		l_val.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
		hdr.add_child(l_val)

		var bar := ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 90.0
		bar.value = 0.0
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 12)
		bar.add_theme_stylebox_override("background", Metin2UITheme.make_gauge_bg_style())
		bar.add_theme_stylebox_override("fill", Metin2UITheme.make_gauge_fill_style(sd["color"] as Color))
		s_row.add_child(bar)

		_stat_bars[str(sd["key"])] = {"bar": bar, "val": l_val}

	var rotate_hint := Label.new()
	rotate_hint.text = "Drag character to rotate 3D preview"
	rotate_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotate_hint.add_theme_font_size_override("font_size", 11)
	rotate_hint.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_DIM)
	right_vbox.add_child(rotate_hint)

	# Bottom Status Bar
	_status_label = Label.new()
	_status_label.text = "Choose your character to enter the world."
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	root_vbox.add_child(_status_label)

	# Delete Confirmation Modal (hidden by default)
	var del_frame := Metin2UITheme.build_ornate_frame(14)
	_delete_confirm_panel = del_frame["outer"]
	_delete_confirm_panel.visible = false
	_delete_confirm_panel.custom_minimum_size = Vector2(360, 175)
	_delete_confirm_panel.set_anchors_and_offsets_preset(PRESET_CENTER)
	add_child(_delete_confirm_panel)
	var del_vbox: VBoxContainer = del_frame["vbox"]
	del_vbox.add_child(Metin2UITheme.build_titlebar("DELETE CHARACTER", func() -> void: _delete_confirm_panel.visible = false))

	var del_hint := Label.new()
	del_hint.text = "Enter deletion code (default: 1234567):"
	del_vbox.add_child(del_hint)

	_delete_code_input = LineEdit.new()
	_delete_code_input.text = "1234567"
	_delete_code_input.secret = true
	del_vbox.add_child(_delete_code_input)

	var del_btns := HBoxContainer.new()
	del_btns.add_theme_constant_override("separation", 8)
	del_vbox.add_child(del_btns)

	var confirm_del := Button.new()
	confirm_del.text = "Confirm Delete"
	confirm_del.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Metin2UITheme.apply_accent_button(confirm_del)
	confirm_del.pressed.connect(_on_confirm_delete)
	del_btns.add_child(confirm_del)

	var cancel_del := Button.new()
	cancel_del.text = "Cancel"
	cancel_del.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cancel_del.pressed.connect(func() -> void: _delete_confirm_panel.visible = false)
	del_btns.add_child(cancel_del)


func _build_3d_stage() -> void:
	_stage_root = Node3D.new()
	_stage_root.name = "SelectStage3D"
	_viewport.add_child(_stage_root)

	# Environment with warm torchlit rim atmosphere
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.48, 0.42)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	_stage_root.add_child(world_env)

	# Key light (warm sun/torch)
	var key_light := DirectionalLight3D.new()
	key_light.light_color = Color(1.0, 0.90, 0.74)
	key_light.light_energy = 1.65
	key_light.shadow_enabled = true
	key_light.rotation_degrees = Vector3(-36.0, 32.0, 0.0)
	_stage_root.add_child(key_light)

	# Cool fill/rim light
	var rim_light := OmniLight3D.new()
	rim_light.light_color = Color(0.50, 0.68, 1.0)
	rim_light.light_energy = 2.0
	rim_light.omni_range = 8.0
	rim_light.position = Vector3(-2.1, 2.3, -2.0)
	_stage_root.add_child(rim_light)

	# Warm pedestal under-glow
	var gold_light := OmniLight3D.new()
	gold_light.light_color = Color(1.0, 0.72, 0.34)
	gold_light.light_energy = 1.4
	gold_light.omni_range = 5.0
	gold_light.position = Vector3(1.4, 0.9, 1.8)
	_stage_root.add_child(gold_light)

	# Camera framing character + pedestal nicely in center
	_preview_camera = Camera3D.new()
	_preview_camera.fov = 34.0
	_preview_camera.look_at_from_position(Vector3(0.0, 1.38, 4.15), Vector3(0.0, 0.96, 0.0), Vector3.UP)
	_stage_root.add_child(_preview_camera)

	# Turntable pivot holding carved stone pedestal + character
	_turntable = Node3D.new()
	_turntable.name = "Turntable"
	_stage_root.add_child(_turntable)

	_build_stone_pedestal(_turntable)


func _build_stone_pedestal(parent: Node3D) -> void:
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.24, 0.21, 0.18, 1.0)
	stone_mat.roughness = 0.85
	stone_mat.metallic = 0.08

	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.68, 0.54, 0.28, 1.0)
	gold_mat.roughness = 0.32
	gold_mat.metallic = 0.78

	# Lower tiered stone octagon
	var base_cyl := CylinderMesh.new()
	base_cyl.top_radius = 1.18
	base_cyl.bottom_radius = 1.36
	base_cyl.height = 0.22
	base_cyl.radial_segments = 16
	var base_mi := MeshInstance3D.new()
	base_mi.mesh = base_cyl
	base_mi.material_override = stone_mat
	base_mi.position = Vector3(0.0, -0.22, 0.0)
	parent.add_child(base_mi)

	# Upper stone platform (top at Y = 0.0)
	var top_cyl := CylinderMesh.new()
	top_cyl.top_radius = 0.96
	top_cyl.bottom_radius = 1.06
	top_cyl.height = 0.14
	top_cyl.radial_segments = 24
	var top_mi := MeshInstance3D.new()
	top_mi.mesh = top_cyl
	top_mi.material_override = stone_mat
	top_mi.position = Vector3(0.0, -0.07, 0.0)
	parent.add_child(top_mi)

	# Ornate bronze/gold rim ring
	var ring := TorusMesh.new()
	ring.inner_radius = 0.92
	ring.outer_radius = 0.99
	ring.rings = 24
	ring.ring_segments = 12
	var ring_mi := MeshInstance3D.new()
	ring_mi.mesh = ring
	ring_mi.material_override = gold_mat
	ring_mi.position = Vector3(0.0, -0.01, 0.0)
	parent.add_child(ring_mi)


func _on_stage_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT or mb.button_index == MOUSE_BUTTON_RIGHT:
			_dragging_turntable = mb.pressed
			_last_drag_x = mb.position.x
	elif event is InputEventMouseMotion and _dragging_turntable and _turntable != null:
		var mm := event as InputEventMouseMotion
		var dx := mm.position.x - _last_drag_x
		_last_drag_x = mm.position.x
		_turntable.rotate_y(dx * 0.012)


func _on_character_list_updated(chars: Array) -> void:
	_update_character_list(chars)


func _on_character_created(slot: int, _info: Dictionary) -> void:
	_selected_slot = clampi(slot, 0, 3)
	if NetClient != null:
		_update_character_list(NetClient.account_characters)


func _update_character_list(chars: Array) -> void:
	_characters.clear()
	for i in range(4):
		if i < chars.size() and chars[i] is Dictionary:
			_characters.append(chars[i])
		else:
			_characters.append({})

	# Auto-select first occupied slot if current is empty
	if _is_slot_empty(_selected_slot):
		for i in range(4):
			if not _is_slot_empty(i):
				_selected_slot = i
				break

	_refresh_slot_cards()
	_select_slot(_selected_slot)


func _is_slot_empty(slot_idx: int) -> bool:
	if slot_idx < 0 or slot_idx >= _characters.size():
		return true
	var c: Dictionary = _characters[slot_idx]
	return c.is_empty() or str(c.get("name", "")).is_empty()


func _refresh_slot_cards() -> void:
	for i in range(4):
		var btn := _slot_cards[i]
		var c: Dictionary = _characters[i] if i < _characters.size() else {}
		if _is_slot_empty(i):
			btn.icon = null
			btn.text = "Slot %d\n  [ Empty — Click Create Character ]" % (i + 1)
		else:
			var cname := str(c.get("name", "Hero"))
			var lvl := int(c.get("level", 1))
			var race_id := int(c.get("race", c.get("job", 0)))
			var emp := int(c.get("empire", 3))
			var map_n := str(c.get("map_name", "metin2_map_c1"))
			var play_min := int(c.get("playtime", 0))
			btn.icon = Metin2UITheme.get_class_face_icon(race_id)
			btn.text = "Lv.%d  %s   [%s]\n%s  |  %s  |  %dm" % [
				lvl, cname, Metin2UITheme.get_empire_name(emp),
				Metin2UITheme.get_race_name(race_id), map_n, play_min,
			]

		if i == _selected_slot:
			Metin2UITheme.apply_accent_button(btn)
		else:
			btn.remove_theme_stylebox_override("normal")
			btn.remove_theme_stylebox_override("hover")
			btn.remove_theme_color_override("font_color")


func _on_slot_clicked(slot_idx: int) -> void:
	_select_slot(slot_idx)


func _select_slot(slot_idx: int) -> void:
	_selected_slot = clampi(slot_idx, 0, 3)
	_refresh_slot_cards()
	if NetClient != null:
		NetClient.select_character(_selected_slot)

	var empty := _is_slot_empty(_selected_slot)
	_btn_start.disabled = empty
	_btn_delete.disabled = empty
	_btn_create.disabled = not _has_any_empty_slot()

	if empty:
		_detail_name_lbl.text = "Empty Slot %d" % (_selected_slot + 1)
		_detail_class_lbl.text = "Click 'Create Character' to forge a new hero."
		_detail_meta_lbl.text = ""
		_empire_flag_rect.texture = Metin2UITheme.get_empire_flag(3)
		_empire_name_lbl.text = "No Empire"
		_empire_name_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_DIM)
		_set_stat_gauges(0, 0, 0, 0)
		_clear_preview_model()
		return

	var c: Dictionary = _characters[_selected_slot]
	var cname := str(c.get("name", "Hero"))
	var lvl := int(c.get("level", 1))
	var race_id := int(c.get("race", c.get("job", 0)))
	var emp := int(c.get("empire", 3))
	var map_n := str(c.get("map_name", "metin2_map_c1"))
	var play_min := int(c.get("playtime", 0))
	var shape := int(c.get("shape", 0))
	var weapon_vnum := int(c.get("weapon_vnum", 0))
	var hair_idx: int = int(c.get("hair_idx", c.get("hair", 0)))
	var sash_vnum: int = int(c.get("sash_vnum", c.get("sash", 0)))

	_detail_name_lbl.text = cname
	_detail_class_lbl.text = "Level %d  %s" % [lvl, Metin2UITheme.get_race_name(race_id)]
	_detail_meta_lbl.text = "Map: %s   |   Playtime: %d min" % [map_n, play_min]

	_empire_flag_rect.texture = Metin2UITheme.get_empire_flag(emp)
	_empire_name_lbl.text = "%s Empire" % Metin2UITheme.get_empire_name(emp)
	_empire_name_lbl.add_theme_color_override("font_color", Metin2UITheme.get_empire_color(emp))

	var base_stats := Metin2UITheme.get_race_base_stats(race_id)
	var vit := int(c.get("ht", c.get("vit", base_stats["vit"])))
	var iq := int(c.get("iq", c.get("int", base_stats["int"])))
	var st := int(c.get("st", c.get("str", base_stats["str"])))
	var dx := int(c.get("dx", c.get("dex", base_stats["dex"])))
	_set_stat_gauges(vit, iq, st, dx)

	_load_preview_model(race_id, shape, weapon_vnum, hair_idx, sash_vnum)


func _set_stat_gauges(vit: int, iq: int, st: int, dx: int) -> void:
	var vals := {"vit": vit, "int": iq, "str": st, "dex": dx}
	for k in vals.keys():
		if _stat_bars.has(k):
			var entry: Dictionary = _stat_bars[k]
			var bar: ProgressBar = entry["bar"]
			var lbl: Label = entry["val"]
			var v: int = int(vals[k])
			bar.max_value = float(maxi(90, v))
			bar.value = float(v)
			lbl.text = str(v)


func _has_any_empty_slot() -> bool:
	for i in range(4):
		if _is_slot_empty(i):
			return true
	return false


func _first_empty_slot() -> int:
	if _is_slot_empty(_selected_slot):
		return _selected_slot
	for i in range(4):
		if _is_slot_empty(i):
			return i
	return -1


func _clear_preview_model() -> void:
	# Free immediately (not queue_free): queue_free + same-frame rebuild leaves a
	# half-registered skinned instance in the renderer and emits null-material errors.
	# Safe: the preview actor is passive (no _process/signal callbacks into it).
	if _preview_actor_root != null and is_instance_valid(_preview_actor_root):
		if _preview_actor_root.get_parent() != null:
			_preview_actor_root.get_parent().remove_child(_preview_actor_root)
		_preview_actor_root.free()
	_preview_actor_root = null
	_preview_anim_player = null
	_preview_skeleton = null
	_preview_sash_bone_proxy = null
	_preview_sash_spine_idx = -1
	_preview_sash_anim_player = null


func _load_preview_model(race_id: int, shape: int, weapon_vnum: int = 0, hair_idx: int = 0, sash_vnum: int = 0) -> void:
	# Skip redundant rebuilds: char-list refresh + auto-select request the same
	# spec twice in one frame, and same-frame rebuilds upset the renderer.
	var spec := [race_id, shape, weapon_vnum, hair_idx, sash_vnum]
	if _preview_spec == spec and _preview_actor_root != null and is_instance_valid(_preview_actor_root):
		return
	_preview_spec = spec
	_clear_preview_model()
	if _turntable == null:
		return

	var info := Metin2UITheme.get_race_model_info(race_id, shape)
	var model_path: String = str(info["model_path"])
	var wait_anim: String = str(info["wait_anim"])
	var skin_overrides: Dictionary = info["skin_overrides"]

	var built: Dictionary = {}
	if ResourceLoader.exists("res://scripts/graphics/gr2_model_loader.gd"):
		built = Gr2ModelLoader.build_model_node(model_path, skin_overrides, 0.35)

	if built.get("ok", false) and built.get("root", null) != null:
		var root_node: Node3D = built["root"]
		_preview_actor_root = root_node
		_turntable.add_child(root_node)

		# Ground model cleanly onto pedestal (Y = 0)
		var bounds: AABB = built.get("bounds", AABB())
		if bounds.size.length() > 0.05:
			root_node.position.y = -bounds.position.y
			var height := bounds.size.y
			if height > 0.4 and height < 4.5 and _preview_camera != null:
				_preview_camera.position = Vector3(0.0, height * 0.72, clampf(height * 2.2, 3.2, 5.2))
				_preview_camera.look_at(Vector3(0.0, height * 0.52, 0.0), Vector3.UP)

		# Play authentic wait.gr2 looping animation on skeleton
		var skel: Skeleton3D = built.get("skeleton", null)
		_preview_skeleton = skel
		if skel != null:
			_attach_preview_hair(skel, race_id, hair_idx)
		if skel != null and not wait_anim.is_empty():
			var anim: Animation = Gr2ModelLoader.load_gr2_animation(wait_anim, skel, true)
			if anim != null:
				var ap := AnimationPlayer.new()
				ap.name = "PreviewAnimPlayer"
				root_node.add_child(ap)
				var lib := AnimationLibrary.new()
				lib.add_animation(&"wait", anim)
				ap.add_animation_library(&"", lib)
				ap.play(&"wait")
				_preview_anim_player = ap

		# Optional weapon preview attachment on right hand bone
		if weapon_vnum > 0 and skel != null and ItemDB != null:
			var wp_path: String = ItemDB.get_item_model_path(weapon_vnum)
			if not wp_path.is_empty() and VFS != null and VFS.file_exists(wp_path):
				var wp_built: Dictionary = Gr2ModelLoader.build_model_node(wp_path)
				if wp_built.get("ok", false) and wp_built.get("root", null) != null:
					var bone_idx := _find_weapon_bone(skel)
					if bone_idx >= 0:
						var ba := BoneAttachment3D.new()
						ba.bone_idx = bone_idx
						skel.add_child(ba)
						ba.add_child(wp_built["root"])

		# Optional sash/acce preview with authentic item_scale + independent Spine2 pose
		if sash_vnum > 0 and skel != null and ItemDB != null:
			_attach_preview_sash(root_node, skel, race_id, sash_vnum)
	else:
		# Clean stylized fallback hero silhouette if VFS/GR2 unavailable
		_preview_actor_root = _build_fallback_hero(race_id)
		_turntable.add_child(_preview_actor_root)


func _attach_preview_hair(skel: Skeleton3D, race_id: int, hair_idx: int) -> void:
	if skel == null or _race_mgr == null:
		return
	var hair: Dictionary = _race_mgr.get_pc_hair(race_id, hair_idx)
	var hair_model: String = str(hair.get("model", ""))
	if hair_model.is_empty():
		return
	var hair_skins: Dictionary = hair.get("skins", {})
	var parts: Array[MeshInstance3D] = Gr2ModelLoader.build_attached_part_mesh(hair_model, skel, hair_skins, 0.0)
	if parts.is_empty():
		return
	var head_attach: BoneAttachment3D = null
	for mi in parts:
		if mi.skin != null:
			skel.add_child(mi)
			mi.skeleton = NodePath("..")
		else:
			if head_attach == null:
				var head_idx: int = _find_head_bone(skel)
				if head_idx >= 0:
					head_attach = BoneAttachment3D.new()
					head_attach.name = "HeadHairAttach"
					head_attach.bone_idx = head_idx
					skel.add_child(head_attach)
			if head_attach != null:
				head_attach.add_child(mi)
			else:
				skel.add_child(mi)


func _attach_preview_sash(root_node: Node3D, skel: Skeleton3D, race_id: int, sash_vnum: int) -> void:
	if root_node == null or skel == null or ItemDB == null or sash_vnum <= 0:
		return
	var eff_vnum: int = sash_vnum
	if eff_vnum > 0 and eff_vnum < 10000:
		eff_vnum += 85000
	var spec: float = 0.35
	if eff_vnum > 87000:
		eff_vnum -= 2000
		spec = 0.70

	var spath: String = ItemDB.get_item_model_path(eff_vnum)
	if spath.is_empty():
		return
	var sash_built: Dictionary = Gr2ModelLoader.build_model_node(spath, {}, spec)
	if not bool(sash_built.get("ok", false)) or sash_built.get("root", null) == null:
		return

	var scale_info: Dictionary = ItemDB.get_item_scale(eff_vnum, race_id)
	var sc: Vector3 = Vector3(0.78, 0.78, 0.80)
	var off: Vector3 = Vector3(0.0, 0.28, 0.0)
	if bool(scale_info.get("found", false)):
		sc = scale_info.get("scale", sc) as Vector3
		off = scale_info.get("pos", off) as Vector3

	var scale_holder := Node3D.new()
	scale_holder.name = "PreviewSashScaleHolder"
	scale_holder.scale = sc
	scale_holder.position = off
	root_node.add_child(scale_holder)

	_preview_sash_bone_proxy = Node3D.new()
	_preview_sash_bone_proxy.name = "PreviewSashBoneProxy"
	scale_holder.add_child(_preview_sash_bone_proxy)

	var sash_root: Node3D = sash_built["root"] as Node3D
	_preview_sash_bone_proxy.add_child(sash_root)

	var sash_skel: Skeleton3D = sash_built.get("skeleton", null) as Skeleton3D
	if sash_skel != null:
		var sash_anim: Animation = Gr2ModelLoader.load_gr2_animation(spath, sash_skel, true)
		if sash_anim != null:
			_preview_sash_anim_player = AnimationPlayer.new()
			_preview_sash_anim_player.name = "PreviewSashAnimPlayer"
			sash_root.add_child(_preview_sash_anim_player)
			var slib := AnimationLibrary.new()
			slib.add_animation(&"sash_idle", sash_anim)
			_preview_sash_anim_player.add_animation_library(&"", slib)
			_preview_sash_anim_player.play(&"sash_idle")

	_preview_sash_spine_idx = _find_spine2_bone(skel)
	if _preview_sash_spine_idx >= 0:
		_preview_sash_bone_proxy.transform = skel.get_bone_global_pose(_preview_sash_spine_idx)


static func _find_spine2_bone(skel: Skeleton3D) -> int:
	for candidate in ["Bip01 Spine2", "bip01 spine2", "Bip01 Spine1", "Spine2"]:
		var idx: int = skel.find_bone(candidate)
		if idx >= 0:
			return idx
	for i in range(skel.get_bone_count()):
		var bname: String = skel.get_bone_name(i).to_lower()
		if bname.contains("spine2") or bname.contains("spine1"):
			return i
	return -1

static func _find_head_bone(skel: Skeleton3D) -> int:
	for candidate in ["Bip01 Head", "bip01 head", "Head", "head"]:
		var idx: int = skel.find_bone(candidate)
		if idx >= 0:
			return idx
	for i in range(skel.get_bone_count()):
		var bname: String = skel.get_bone_name(i).to_lower()
		if bname.contains("head"):
			return i
	return -1

static func _find_weapon_bone(skel: Skeleton3D) -> int:
	for candidate in ["equip_right_hand", "Bip01 R Hand", "equip_right", "Bip01 R Forearm"]:
		var idx := skel.find_bone(candidate)
		if idx >= 0:
			return idx
	for i in range(skel.get_bone_count()):
		var bname := skel.get_bone_name(i).to_lower()
		if bname.contains("right_hand") or bname.contains("r hand"):
			return i
	return -1


static func _build_fallback_hero(race_id: int) -> Node3D:
	var n := Node3D.new()
	var mat := StandardMaterial3D.new()
	var job := Metin2UITheme.get_job_for_race(race_id)
	match job:
		0: mat.albedo_color = Color(0.62, 0.22, 0.18)
		1: mat.albedo_color = Color(0.20, 0.50, 0.36)
		2: mat.albedo_color = Color(0.40, 0.22, 0.58)
		3: mat.albedo_color = Color(0.75, 0.58, 0.22)
	mat.metallic = 0.35
	mat.roughness = 0.45

	var body := MeshInstance3D.new()
	var cap := CapsuleMesh.new()
	cap.radius = 0.28
	cap.height = 1.25
	body.mesh = cap
	body.material_override = mat
	body.position = Vector3(0.0, 0.85, 0.0)
	n.add_child(body)

	var head := MeshInstance3D.new()
	var sph := SphereMesh.new()
	sph.radius = 0.17
	sph.height = 0.34
	head.mesh = sph
	head.position = Vector3(0.0, 1.65, 0.0)
	n.add_child(head)
	return n


func _on_start_pressed() -> void:
	if _is_slot_empty(_selected_slot):
		_status_label.text = "Select an occupied character slot first."
		return
	_status_label.text = "Entering game world..."
	if NetClient != null:
		NetClient.select_character(_selected_slot)
		NetClient.enter_game()


func _on_create_pressed() -> void:
	var target := _first_empty_slot()
	if target < 0:
		_status_label.text = "All 4 character slots are full."
		return
	create_requested.emit(target)


func _on_delete_pressed() -> void:
	if _is_slot_empty(_selected_slot):
		return
	_delete_confirm_panel.visible = true


func _on_confirm_delete() -> void:
	_delete_confirm_panel.visible = false
	if NetClient != null:
		NetClient.delete_character(_selected_slot, _delete_code_input.text)
	_status_label.text = "Character deleted."


func _on_back_pressed() -> void:
	if NetClient != null:
		NetClient.disconnect_to_login()
	back_to_login_requested.emit()
