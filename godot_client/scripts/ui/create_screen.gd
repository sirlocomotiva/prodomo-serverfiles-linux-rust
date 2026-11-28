class_name CreateScreen
extends Control
## Live 3D Character Creation UI:
## Renders real .gr2 preview of all 8 playable races (Warrior/Assassin/Sura/Shaman M/F),
## Style 1 / Style 2 armor shapes, Empire picker (Shinsoo/Chunjo/Jinno), base stats, Name input.

signal cancelled()

var _target_slot: int = 1
var _selected_job: int = 0        # 0=Warrior, 1=Assassin, 2=Sura, 3=Shaman
var _selected_female: bool = false
var _selected_shape: int = 0      # 0=Style 1, 1=Style 2
var _selected_empire: int = 3     # 1=Shinsoo, 2=Chunjo, 3=Jinno

var _bg_rect: TextureRect = null
var _viewport_container: SubViewportContainer = null
var _viewport: SubViewport = null
var _turntable: Node3D = null
var _preview_actor_root: Node3D = null
var _preview_spec: Array = []
var _preview_camera: Camera3D = null
var _dragging_turntable: bool = false
var _last_drag_x: float = 0.0

var _job_buttons: Array[Button] = []
var _btn_male: Button = null
var _btn_female: Button = null
var _btn_style1: Button = null
var _btn_style2: Button = null
var _empire_buttons: Dictionary = {} # empire_id -> Button

var _name_input: LineEdit = null
var _class_title_lbl: Label = null
var _class_desc_lbl: Label = null
var _stat_bars: Dictionary = {}
var _error_lbl: Label = null
var _race_mgr: RaceManager = RaceManager.new()


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Metin2UITheme.get_theme()
	_build_ui()
	_build_3d_stage()
	_connect_signals()
	_refresh_selection()


func _process(delta: float) -> void:
	if not visible:
		return
	if _turntable != null and not _dragging_turntable:
		_turntable.rotate_y(delta * 0.45)


func open_for_slot(slot_idx: int) -> void:
	_target_slot = clampi(slot_idx, 0, 3)
	visible = true
	if _bg_rect != null:
		_bg_rect.texture = Metin2UITheme.get_select_background()
	if _name_input != null:
		_name_input.text = ""
	if _error_lbl != null:
		_error_lbl.text = ""
	if SoundMgr != null:
		SoundMgr.fade_in_music("bgm/characterselect.mp3", 0.85, 0.7)
	_refresh_selection()


func _connect_signals() -> void:
	if NetClient != null:
		if not NetClient.character_create_failed.is_connected(_on_create_failed):
			NetClient.character_create_failed.connect(_on_create_failed)


func _build_ui() -> void:
	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture = Metin2UITheme.get_select_background()
	add_child(_bg_rect)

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

	# Title Header
	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", Metin2UITheme.make_panel_style(Metin2UITheme.COLOR_BG_PANEL, Metin2UITheme.COLOR_BORDER_GOLD, 2, 3, 10))
	header.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	header.custom_minimum_size = Vector2(460, 0)
	root_vbox.add_child(header)

	var h_lbl := Label.new()
	h_lbl.text = "CREATE NEW CHARACTER"
	h_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h_lbl.add_theme_font_size_override("font_size", 22)
	h_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	header.add_child(h_lbl)

	# Middle Row
	var mid_hbox := HBoxContainer.new()
	mid_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid_hbox.add_theme_constant_override("separation", 16)
	root_vbox.add_child(mid_hbox)

	# LEFT PANEL: Class, Gender, Shape, Empire, Name, Actions
	var left_frame := Metin2UITheme.build_ornate_frame(14)
	var left_outer: PanelContainer = left_frame["outer"]
	left_outer.custom_minimum_size = Vector2(360, 0)
	mid_hbox.add_child(left_outer)
	var left_vbox: VBoxContainer = left_frame["vbox"]
	left_vbox.add_child(Metin2UITheme.build_titlebar("HERO CUSTOMIZATION"))

	# Class Selector (4 doctrines)
	var cls_lbl := Label.new()
	cls_lbl.text = "Class:"
	cls_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	left_vbox.add_child(cls_lbl)

	var cls_grid := GridContainer.new()
	cls_grid.columns = 2
	cls_grid.add_theme_constant_override("h_separation", 8)
	cls_grid.add_theme_constant_override("v_separation", 8)
	left_vbox.add_child(cls_grid)

	var job_names: Array[String] = ["Warrior", "Assassin", "Sura", "Shaman"]
	for j in range(4):
		var jb := Button.new()
		jb.text = job_names[j]
		jb.icon = Metin2UITheme.get_class_face_icon(Metin2UITheme.get_race_id_from_job_gender(j, false))
		jb.custom_minimum_size = Vector2(0, 44)
		jb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		jb.pressed.connect(_on_select_job.bind(j))
		cls_grid.add_child(jb)
		_job_buttons.append(jb)

	# Gender Toggle
	var gen_lbl := Label.new()
	gen_lbl.text = "Gender:"
	gen_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	left_vbox.add_child(gen_lbl)

	var gen_row := HBoxContainer.new()
	gen_row.add_theme_constant_override("separation", 8)
	left_vbox.add_child(gen_row)

	_btn_male = Button.new()
	_btn_male.text = "Male"
	_btn_male.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_male.custom_minimum_size = Vector2(0, 34)
	_btn_male.pressed.connect(_on_select_gender.bind(false))
	gen_row.add_child(_btn_male)

	_btn_female = Button.new()
	_btn_female.text = "Female"
	_btn_female.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_female.custom_minimum_size = Vector2(0, 34)
	_btn_female.pressed.connect(_on_select_gender.bind(true))
	gen_row.add_child(_btn_female)

	# Armor Style Toggle
	var sh_lbl := Label.new()
	sh_lbl.text = "Novice Outfit:"
	sh_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	left_vbox.add_child(sh_lbl)

	var sh_row := HBoxContainer.new()
	sh_row.add_theme_constant_override("separation", 8)
	left_vbox.add_child(sh_row)

	_btn_style1 = Button.new()
	_btn_style1.text = "Style 1 (Crimson)"
	_btn_style1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_style1.custom_minimum_size = Vector2(0, 32)
	_btn_style1.pressed.connect(_on_select_shape.bind(0))
	sh_row.add_child(_btn_style1)

	_btn_style2 = Button.new()
	_btn_style2.text = "Style 2 (Azure)"
	_btn_style2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn_style2.custom_minimum_size = Vector2(0, 32)
	_btn_style2.pressed.connect(_on_select_shape.bind(1))
	sh_row.add_child(_btn_style2)

	# Empire Picker
	var emp_lbl := Label.new()
	emp_lbl.text = "Empire:"
	emp_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	left_vbox.add_child(emp_lbl)

	var emp_row := HBoxContainer.new()
	emp_row.add_theme_constant_override("separation", 6)
	left_vbox.add_child(emp_row)

	for emp_id in [1, 2, 3]:
		var eb := Button.new()
		eb.text = Metin2UITheme.get_empire_name(emp_id)
		eb.icon = Metin2UITheme.get_empire_flag(emp_id)
		eb.expand_icon = true
		eb.add_theme_constant_override("icon_max_width", 36)
		eb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		eb.custom_minimum_size = Vector2(0, 38)
		eb.pressed.connect(_on_select_empire.bind(emp_id))
		emp_row.add_child(eb)
		_empire_buttons[emp_id] = eb

	left_vbox.add_child(HSeparator.new())

	# Character Name Input
	var name_lbl := Label.new()
	name_lbl.text = "Character Name (3-16 chars):"
	name_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	left_vbox.add_child(name_lbl)

	_name_input = LineEdit.new()
	_name_input.placeholder_text = "Enter hero name..."
	_name_input.max_length = 16
	_name_input.custom_minimum_size = Vector2(0, 34)
	_name_input.text_submitted.connect(func(_t: String) -> void: _on_create_pressed())
	left_vbox.add_child(_name_input)

	_error_lbl = Label.new()
	_error_lbl.text = ""
	_error_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_RED)
	left_vbox.add_child(_error_lbl)

	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.add_child(sp)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	left_vbox.add_child(btn_row)

	var create_btn := Button.new()
	create_btn.text = "CREATE HERO"
	create_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	create_btn.custom_minimum_size = Vector2(0, 42)
	Metin2UITheme.apply_accent_button(create_btn)
	create_btn.pressed.connect(_on_create_pressed)
	btn_row.add_child(create_btn)

	var cancel_btn := Button.new()
	cancel_btn.text = "Cancel"
	cancel_btn.custom_minimum_size = Vector2(100, 42)
	cancel_btn.pressed.connect(_on_cancel_pressed)
	btn_row.add_child(cancel_btn)

	# Center 3D passthrough spacer
	var mid_sp := Control.new()
	mid_sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mid_sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mid_hbox.add_child(mid_sp)

	# RIGHT PANEL: Class Stat Preview & Lore
	var right_frame := Metin2UITheme.build_ornate_frame(14)
	var right_outer: PanelContainer = right_frame["outer"]
	right_outer.custom_minimum_size = Vector2(310, 0)
	right_outer.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mid_hbox.add_child(right_outer)
	var right_vbox: VBoxContainer = right_frame["vbox"]
	right_vbox.add_child(Metin2UITheme.build_titlebar("CLASS OVERVIEW"))

	_class_title_lbl = Label.new()
	_class_title_lbl.text = "Warrior (M)"
	_class_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_class_title_lbl.add_theme_font_size_override("font_size", 20)
	_class_title_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	right_vbox.add_child(_class_title_lbl)

	_class_desc_lbl = Label.new()
	_class_desc_lbl.text = ""
	_class_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_class_desc_lbl.add_theme_font_size_override("font_size", 12)
	_class_desc_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_BRIGHT)
	right_vbox.add_child(_class_desc_lbl)

	right_vbox.add_child(HSeparator.new())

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
		bar.max_value = 10.0
		bar.value = 0.0
		bar.show_percentage = false
		bar.custom_minimum_size = Vector2(0, 12)
		bar.add_theme_stylebox_override("background", Metin2UITheme.make_gauge_bg_style())
		bar.add_theme_stylebox_override("fill", Metin2UITheme.make_gauge_fill_style(sd["color"] as Color))
		s_row.add_child(bar)

		_stat_bars[str(sd["key"])] = {"bar": bar, "val": l_val}


func _build_3d_stage() -> void:
	var stage := Node3D.new()
	stage.name = "CreateStage3D"
	_viewport.add_child(stage)

	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.48, 0.42)
	env.ambient_light_energy = 0.65
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world_env.environment = env
	stage.add_child(world_env)

	var key_light := DirectionalLight3D.new()
	key_light.light_color = Color(1.0, 0.90, 0.74)
	key_light.light_energy = 1.65
	key_light.shadow_enabled = true
	key_light.rotation_degrees = Vector3(-35.0, 30.0, 0.0)
	stage.add_child(key_light)

	var rim_light := OmniLight3D.new()
	rim_light.light_color = Color(0.50, 0.68, 1.0)
	rim_light.light_energy = 2.0
	rim_light.omni_range = 8.0
	rim_light.position = Vector3(-2.0, 2.2, -2.0)
	stage.add_child(rim_light)

	_preview_camera = Camera3D.new()
	_preview_camera.fov = 34.0
	_preview_camera.look_at_from_position(Vector3(0.0, 1.38, 4.15), Vector3(0.0, 0.96, 0.0), Vector3.UP)
	stage.add_child(_preview_camera)

	_turntable = Node3D.new()
	_turntable.name = "Turntable"
	stage.add_child(_turntable)

	# Carved stone pedestal
	var stone_mat := StandardMaterial3D.new()
	stone_mat.albedo_color = Color(0.24, 0.21, 0.18, 1.0)
	stone_mat.roughness = 0.85
	var gold_mat := StandardMaterial3D.new()
	gold_mat.albedo_color = Color(0.68, 0.54, 0.28, 1.0)
	gold_mat.roughness = 0.32
	gold_mat.metallic = 0.78

	var cyl := CylinderMesh.new()
	cyl.top_radius = 1.0
	cyl.bottom_radius = 1.2
	cyl.height = 0.24
	cyl.radial_segments = 24
	var ped := MeshInstance3D.new()
	ped.mesh = cyl
	ped.material_override = stone_mat
	ped.position = Vector3(0.0, -0.12, 0.0)
	_turntable.add_child(ped)

	var ring := TorusMesh.new()
	ring.inner_radius = 0.94
	ring.outer_radius = 1.01
	var ring_mi := MeshInstance3D.new()
	ring_mi.mesh = ring
	ring_mi.material_override = gold_mat
	ring_mi.position = Vector3(0.0, -0.01, 0.0)
	_turntable.add_child(ring_mi)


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


func _on_select_job(job: int) -> void:
	_selected_job = clampi(job, 0, 3)
	_refresh_selection()


func _on_select_gender(female: bool) -> void:
	_selected_female = female
	_refresh_selection()


func _on_select_shape(shape: int) -> void:
	_selected_shape = clampi(shape, 0, 1)
	_refresh_selection()


func _on_select_empire(emp_id: int) -> void:
	_selected_empire = clampi(emp_id, 1, 3)
	_refresh_selection()


func _set_btn_accent(btn: Button, active: bool) -> void:
	if active:
		Metin2UITheme.apply_accent_button(btn)
	else:
		btn.remove_theme_stylebox_override("normal")
		btn.remove_theme_stylebox_override("hover")
		btn.remove_theme_color_override("font_color")


func _refresh_selection() -> void:
	var race_id := Metin2UITheme.get_race_id_from_job_gender(_selected_job, _selected_female)

	for j in range(_job_buttons.size()):
		_job_buttons[j].icon = Metin2UITheme.get_class_face_icon(Metin2UITheme.get_race_id_from_job_gender(j, _selected_female))
		_set_btn_accent(_job_buttons[j], j == _selected_job)

	_set_btn_accent(_btn_male, not _selected_female)
	_set_btn_accent(_btn_female, _selected_female)
	_set_btn_accent(_btn_style1, _selected_shape == 0)
	_set_btn_accent(_btn_style2, _selected_shape == 1)

	for emp_id in _empire_buttons.keys():
		var eb: Button = _empire_buttons[emp_id]
		_set_btn_accent(eb, int(emp_id) == _selected_empire)

	var stats := Metin2UITheme.get_race_base_stats(race_id)
	_class_title_lbl.text = "%s — %s" % [Metin2UITheme.get_race_name(race_id), Metin2UITheme.get_empire_name(_selected_empire)]
	_class_desc_lbl.text = str(stats["desc"])
	for k in ["vit", "int", "str", "dex"]:
		if _stat_bars.has(k):
			var entry: Dictionary = _stat_bars[k]
			var bar: ProgressBar = entry["bar"]
			var lbl: Label = entry["val"]
			var v := int(stats[k])
			bar.value = float(v)
			lbl.text = str(v)

	_load_preview_model(race_id, _selected_shape)


func _load_preview_model(race_id: int, shape: int) -> void:
	# Skip redundant rebuilds and free immediately: queue_free + same-frame
	# rebuild leaves a half-registered skinned instance (null-material errors).
	var spec := [race_id, shape]
	if _preview_spec == spec and _preview_actor_root != null and is_instance_valid(_preview_actor_root):
		return
	_preview_spec = spec
	if _preview_actor_root != null and is_instance_valid(_preview_actor_root):
		if _preview_actor_root.get_parent() != null:
			_preview_actor_root.get_parent().remove_child(_preview_actor_root)
		_preview_actor_root.free()
	_preview_actor_root = null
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

		var bounds: AABB = built.get("bounds", AABB())
		if bounds.size.length() > 0.05:
			root_node.position.y = -bounds.position.y
			var h := bounds.size.y
			if h > 0.4 and h < 4.5 and _preview_camera != null:
				_preview_camera.position = Vector3(0.0, h * 0.72, clampf(h * 2.2, 3.2, 5.2))
				_preview_camera.look_at(Vector3(0.0, h * 0.52, 0.0), Vector3.UP)

		var skel: Skeleton3D = built.get("skeleton", null)
		if skel != null:
			_attach_preview_hair(skel, race_id, 0)
		if skel != null and not wait_anim.is_empty():
			var anim: Animation = Gr2ModelLoader.load_gr2_animation(wait_anim, skel, true)
			if anim != null:
				var ap := AnimationPlayer.new()
				ap.name = "CreatePreviewAnim"
				root_node.add_child(ap)
				var lib := AnimationLibrary.new()
				lib.add_animation(&"wait", anim)
				ap.add_animation_library(&"", lib)
				ap.play(&"wait")
	else:
		_preview_actor_root = SelectScreen._build_fallback_hero(race_id)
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

func _on_create_pressed() -> void:
	var char_name := _name_input.text.strip_edges()
	if char_name.length() < 3 or char_name.length() > 16:
		_error_lbl.text = "Name must be 3 to 16 characters."
		return
	for idx in range(char_name.length()):
		var ch := char_name[idx]
		if ch == " " or ch == "/" or ch == "\\" or ch == "|":
			_error_lbl.text = "Name cannot contain spaces or special symbols."
			return
	_error_lbl.text = ""
	var race_id := Metin2UITheme.get_race_id_from_job_gender(_selected_job, _selected_female)
	if NetClient != null:
		NetClient.create_character(_target_slot, char_name, race_id, _selected_shape, _selected_empire)


func _on_create_failed(reason: String) -> void:
	_error_lbl.text = reason


func _on_cancel_pressed() -> void:
	cancelled.emit()
