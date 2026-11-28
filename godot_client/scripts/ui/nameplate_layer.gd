class_name NameplateLayer
extends Control
## Authentic Metin2 Prodomo 5.3 World Nameplates & Clickable Ground Item Tags.
## Projects every actor & ground item via Camera3D.unproject_position() every frame,
## culling behind camera or > 65m. Renders:
## - Players: [Language Flag] Lv X  Name + floating golden GM emblem above GM players
## - NPCs: bright green (Fierar, Magazinul General)
## - Monsters: light red Lv X Name (+ '*' if aggressive), gold for Bosses
## - Metin Stones: gold/magenta
## - Ground Items: clickable light-gold/white drop labels (click -> NetClient.send_pickup)

const MAX_ACTOR_DIST := 65.0
const MAX_ITEM_DIST := 50.0

var _actor_manager: Node = null
var _camera_ref: Node = null

var _actor_tags: Dictionary = {} # vid: int -> _ActorTag
var _item_tags: Dictionary = {}  # gvid: int -> Button
var _gm_bob_phase: float = 0.0


func _ready() -> void:
	name = "NameplateLayer"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func bind_world(actor_manager: Node, camera: Node) -> void:
	_actor_manager = actor_manager
	_camera_ref = camera


func clear_all() -> void:
	for k in _actor_tags.keys():
		var tag: Control = _actor_tags[k] as Control
		if is_instance_valid(tag):
			tag.queue_free()
	_actor_tags.clear()
	for k in _item_tags.keys():
		var btn: Control = _item_tags[k] as Control
		if is_instance_valid(btn):
			btn.queue_free()
	_item_tags.clear()


func _process(delta: float) -> void:
	_gm_bob_phase += delta * 2.6
	var cam := _resolve_camera3d()
	if cam == null or _actor_manager == null:
		return

	var vp_size := get_viewport_rect().size
	var cam_pos := cam.global_position

	_update_actor_tags(cam, cam_pos, vp_size)
	_update_ground_item_tags(cam, cam_pos, vp_size)


func _resolve_camera3d() -> Camera3D:
	if _camera_ref == null or not is_instance_valid(_camera_ref):
		return get_viewport().get_camera_3d()
	if _camera_ref is Camera3D:
		return _camera_ref as Camera3D
	if _camera_ref.has_method("get_camera"):
		var c: Variant = _camera_ref.call("get_camera")
		if c is Camera3D:
			return c as Camera3D
	var prop_cam: Variant = _camera_ref.get("camera")
	if prop_cam is Camera3D:
		return prop_cam as Camera3D
	return get_viewport().get_camera_3d()


func _update_actor_tags(cam: Camera3D, cam_pos: Vector3, vp_size: Vector2) -> void:
	if not _actor_manager.has_method("get_all_actors"):
		return
	var actors_dict: Dictionary = _actor_manager.call("get_all_actors")
	var seen_vids: Dictionary = {}
	var target_vid: int = PlayerState.target_vid if PlayerState else 0
	var show_npc: bool = GameSettings.show_npc_names if GameSettings else true
	var show_lvl: bool = GameSettings.show_mob_level if GameSettings else true
	var show_ai: bool = GameSettings.show_mob_ai_flag if GameSettings else true
	var lang_code: String = Locale.current_lang if Locale else "ro"

	for vid_key in actors_dict.keys():
		var vid: int = int(vid_key)
		var actor: Variant = actors_dict[vid_key]
		if actor == null or not is_instance_valid(actor) or not (actor is Node3D):
			continue
		seen_vids[vid] = true

		var is_dead: bool = bool(actor.get("is_dead"))
		var is_pc: bool = bool(actor.get("is_pc"))
		var atype: int = int(actor.get("actor_type"))
		var is_targeted: bool = (vid == target_vid and vid > 0)

		var tag: _ActorTag = _actor_tags.get(vid, null) as _ActorTag
		if tag == null or not is_instance_valid(tag):
			tag = _ActorTag.new()
			add_child(tag)
			_actor_tags[vid] = tag

		if is_dead and not is_pc:
			tag.visible = false
			continue
		if not is_pc and atype == 1 and not show_npc and not is_targeted:
			tag.visible = false
			continue

		var head_pos: Vector3 = (actor as Node3D).global_position + Vector3(0.0, 2.15, 0.0)
		if actor.has_method("get_head_world_pos"):
			var hp_v: Variant = actor.call("get_head_world_pos")
			if hp_v is Vector3:
				head_pos = hp_v as Vector3

		if cam.is_position_behind(head_pos) or cam_pos.distance_to(head_pos) > MAX_ACTOR_DIST:
			tag.visible = false
			continue

		var screen_pos := cam.unproject_position(head_pos)
		if screen_pos.x < -120.0 or screen_pos.x > vp_size.x + 120.0 or screen_pos.y < -80.0 or screen_pos.y > vp_size.y + 40.0:
			tag.visible = false
			continue

		var aname: String = str(actor.get("actor_name"))
		var alvl: int = int(actor.get("level"))
		var race_id: int = int(actor.get("race"))
		var is_gm: bool = bool(actor.get("is_gm"))
		var hp: int = int(actor.get("hp"))
		var max_hp: int = maxi(1, int(actor.get("max_hp")))
		var ai_flag: int = int(actor.get("ai_flag"))

		var is_aggro := (ai_flag & 1) != 0
		if not is_aggro and not is_pc and MobDB:
			is_aggro = MobDB.is_aggressive(race_id)

		var is_boss := false
		if not is_pc and atype == 0 and MobDB:
			var mproto: Dictionary = MobDB.get_mob(race_id)
			is_boss = int(mproto.get("rank", 0)) >= MobDB.MobRank.BOSS

		tag.update_actor(
			aname, alvl, atype, is_pc, is_gm, is_aggro, is_boss,
			hp, max_hp, is_targeted, show_lvl, show_ai, lang_code, _gm_bob_phase
		)
		tag.visible = true
		var tag_sz := tag.get_combined_minimum_size()
		tag.position = Vector2(
			roundf(screen_pos.x - tag_sz.x * 0.5),
			roundf(screen_pos.y - tag_sz.y)
		)

	# Remove stale tags
	var to_remove: Array[int] = []
	for vid_k in _actor_tags.keys():
		if not seen_vids.has(vid_k):
			to_remove.append(int(vid_k))
	for vid_r in to_remove:
		var old_tag: Control = _actor_tags[vid_r] as Control
		if is_instance_valid(old_tag):
			old_tag.queue_free()
		_actor_tags.erase(vid_r)


func _update_ground_item_tags(cam: Camera3D, cam_pos: Vector3, vp_size: Vector2) -> void:
	if not _actor_manager.has_method("get_ground_items"):
		return
	var items_dict: Dictionary = _actor_manager.call("get_ground_items")
	var seen_ids: Dictionary = {}

	for id_key in items_dict.keys():
		var gvid: int = int(id_key)
		var entry: Variant = items_dict[id_key]
		if entry == null:
			continue

		var pos := Vector3.ZERO
		var vnum: int = 0
		var count: int = 1
		var owner_name: String = ""

		if entry is Dictionary:
			var d: Dictionary = entry as Dictionary
			var n: Variant = d.get("node", null)
			if n is Node3D and is_instance_valid(n):
				pos = (n as Node3D).global_position
			elif d.get("pos") is Vector3:
				pos = d["pos"] as Vector3
			vnum = int(d.get("vnum", 0))
			count = maxi(1, int(d.get("count", 1)))
			owner_name = str(d.get("owner_name", ""))
		elif entry is Node3D and is_instance_valid(entry):
			var n3 := entry as Node3D
			pos = n3.global_position
			vnum = int(n3.get_meta(&"vnum", n3.get("vnum") if n3.get("vnum") != null else 0))
			count = maxi(1, int(n3.get_meta(&"count", n3.get("count") if n3.get("count") != null else 1)))
			owner_name = str(n3.get_meta(&"owner_name", n3.get("owner_name") if n3.get("owner_name") != null else ""))
		else:
			continue

		seen_ids[gvid] = true
		var btn: Button = _item_tags.get(gvid, null) as Button
		if btn == null or not is_instance_valid(btn):
			btn = _create_ground_item_button(gvid, vnum, count, owner_name)
			add_child(btn)
			_item_tags[gvid] = btn

		var label_pos := pos + Vector3(0.0, 0.55, 0.0)
		if cam.is_position_behind(label_pos) or cam_pos.distance_to(label_pos) > MAX_ITEM_DIST:
			btn.visible = false
			continue

		var sp := cam.unproject_position(label_pos)
		if sp.x < -100.0 or sp.x > vp_size.x + 100.0 or sp.y < -40.0 or sp.y > vp_size.y + 40.0:
			btn.visible = false
			continue

		btn.visible = true
		var bsz := btn.get_combined_minimum_size()
		btn.position = Vector2(roundf(sp.x - bsz.x * 0.5), roundf(sp.y - bsz.y))

	var stale_ids: Array[int] = []
	for g_k in _item_tags.keys():
		if not seen_ids.has(g_k):
			stale_ids.append(int(g_k))
	for g_r in stale_ids:
		var old_btn: Control = _item_tags[g_r] as Control
		if is_instance_valid(old_btn):
			old_btn.queue_free()
		_item_tags.erase(g_r)


func _create_ground_item_button(gvid: int, vnum: int, count: int, owner_name: String) -> Button:
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var is_yang := (vnum == 1)
	var item_title := ""
	if is_yang:
		item_title = "%s Yang" % TaskbarUI._format_number(count)
	else:
		var base_name: String = ItemDB.get_item_name(vnum) if ItemDB else ("Item #%d" % vnum)
		item_title = ("%s x%d" % [base_name, count]) if count > 1 else base_name

	if not owner_name.is_empty():
		btn.text = "%s's %s" % [owner_name, item_title]
	else:
		btn.text = item_title

	btn.tooltip_text = "Click to pick up %s (or press Z)" % item_title
	btn.add_theme_font_size_override("font_size", 11)
	var txt_col := Color(1.0, 0.88, 0.34) if is_yang else Color(0.98, 0.96, 0.88)
	btn.add_theme_color_override("font_color", txt_col)
	btn.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 0.65))
	btn.add_theme_color_override("font_outline_color", Color.BLACK)
	btn.add_theme_constant_override("outline_size", 2)

	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.06, 0.06, 0.07, 0.68)
	st.border_color = Color(0.75, 0.64, 0.34, 0.82) if is_yang else Color(0.58, 0.56, 0.50, 0.72)
	st.set_border_width_all(1)
	st.set_corner_radius_all(3)
	st.content_margin_left = 6
	st.content_margin_right = 6
	st.content_margin_top = 1
	st.content_margin_bottom = 1

	var hov := st.duplicate() as StyleBoxFlat
	hov.bg_color = Color(0.18, 0.14, 0.06, 0.88)
	hov.border_color = Color(1.0, 0.86, 0.38, 1.0)
	btn.add_theme_stylebox_override("normal", st)
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_stylebox_override("pressed", hov)

	btn.pressed.connect(func() -> void:
		if NetClient:
			NetClient.send_pickup(gvid)
	)
	return btn


## Inner class: Reusable lightweight floating Actor Nameplate (+ GM emblem + Flag + Micro HP bar)
class _ActorTag extends VBoxContainer:
	var _gm_label: Label = null
	var _row: HBoxContainer = null
	var _flag_widget: _MiniFlagControl = null
	var _level_label: Label = null
	var _name_label: Label = null
	var _hp_bar: ProgressBar = null

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		alignment = BoxContainer.ALIGNMENT_END
		add_theme_constant_override("separation", 1)

		# Floating golden GM emblem (matches 0817_194437.jpg!)
		_gm_label = Label.new()
		_gm_label.text = "GM"
		_gm_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_gm_label.add_theme_font_size_override("font_size", 18)
		_gm_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.18))
		_gm_label.add_theme_color_override("font_outline_color", Color(0.38, 0.16, 0.02, 0.98))
		_gm_label.add_theme_constant_override("outline_size", 5)
		_gm_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_gm_label.visible = false
		add_child(_gm_label)

		_row = HBoxContainer.new()
		_row.alignment = BoxContainer.ALIGNMENT_CENTER
		_row.add_theme_constant_override("separation", 4)
		_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_row)

		_flag_widget = _MiniFlagControl.new()
		_flag_widget.custom_minimum_size = Vector2(18, 12)
		_flag_widget.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_flag_widget.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_flag_widget.visible = false
		_row.add_child(_flag_widget)

		_level_label = Label.new()
		_level_label.add_theme_font_size_override("font_size", 12)
		_level_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
		_level_label.add_theme_constant_override("outline_size", 3)
		_level_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_row.add_child(_level_label)

		_name_label = Label.new()
		_name_label.add_theme_font_size_override("font_size", 12)
		_name_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.96))
		_name_label.add_theme_constant_override("outline_size", 3)
		_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_row.add_child(_name_label)

		_hp_bar = ProgressBar.new()
		_hp_bar.custom_minimum_size = Vector2(66, 5)
		_hp_bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		_hp_bar.show_percentage = false
		_hp_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var bg := StyleBoxFlat.new()
		bg.bg_color = Color(0.12, 0.03, 0.03, 0.85)
		bg.border_color = Color(0.0, 0.0, 0.0, 0.9)
		bg.set_border_width_all(1)
		var fill := StyleBoxFlat.new()
		fill.bg_color = Color(0.88, 0.14, 0.14, 1.0)
		_hp_bar.add_theme_stylebox_override("background", bg)
		_hp_bar.add_theme_stylebox_override("fill", fill)
		_hp_bar.visible = false
		add_child(_hp_bar)

	func update_actor(
		aname: String, alvl: int, atype: int, is_pc: bool, is_gm: bool,
		is_aggro: bool, is_boss: bool, hp: int, max_hp: int, is_targeted: bool,
		show_lvl: bool, show_ai: bool, lang_code: String, bob_phase: float
	) -> void:
		if is_pc:
			_gm_label.visible = is_gm
			if is_gm:
				var glow := 0.90 + 0.10 * sin(bob_phase)
				_gm_label.add_theme_color_override("font_color", Color(1.0, 0.84 * glow + 0.08, 0.16))
			_flag_widget.visible = true
			_flag_widget.set_lang(lang_code)
			_level_label.visible = true
			_level_label.text = "Lv %d" % alvl
			_level_label.add_theme_color_override("font_color", Color(0.86, 0.94, 0.36))
			_name_label.text = ("[%s]" % aname) if is_targeted else aname
			_name_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.84))
			_hp_bar.visible = is_targeted or (hp < max_hp and hp > 0)
		elif atype == 1:
			# NPC: bright Metin2 green
			_gm_label.visible = false
			_flag_widget.visible = false
			_level_label.visible = false
			_name_label.text = ("» %s «" % aname) if is_targeted else aname
			_name_label.add_theme_color_override("font_color", Color(0.42, 0.98, 0.44))
			_hp_bar.visible = false
		elif atype == 2:
			# Metin Stone: gold / magenta
			_gm_label.visible = false
			_flag_widget.visible = false
			_level_label.visible = show_lvl and alvl > 0
			_level_label.text = "Lv %d" % alvl
			_level_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.32))
			_name_label.text = ("[%s]" % aname) if is_targeted else aname
			_name_label.add_theme_color_override("font_color", Color(0.95, 0.55, 1.0))
			_hp_bar.visible = is_targeted or (hp < max_hp)
		else:
			# Monster / Boss
			_gm_label.visible = false
			_flag_widget.visible = false
			_level_label.visible = show_lvl and alvl > 0
			_level_label.text = "Lv %d" % alvl
			_level_label.add_theme_color_override("font_color", Color(1.0, 0.82, 0.32) if is_boss else Color(1.0, 0.62, 0.42))
			var suffix := "*" if (show_ai and is_aggro) else ""
			var full_name := "%s%s" % [aname, suffix]
			_name_label.text = ("[%s]" % full_name) if is_targeted else full_name
			_name_label.add_theme_color_override("font_color", Color(1.0, 0.80, 0.24) if is_boss else Color(1.0, 0.46, 0.46))
			_hp_bar.visible = is_targeted or (hp < max_hp)

		if _hp_bar.visible:
			_hp_bar.max_value = float(max_hp)
			_hp_bar.value = clampf(float(hp), 0.0, float(max_hp))


## Inner class: Crisp 18x12 Miniature Country/Language Flag (RO tricolor by default)
class _MiniFlagControl extends Control:
	var _lang: String = "ro"

	func set_lang(code: String) -> void:
		var c := code.to_lower()
		if _lang != c:
			_lang = c
			queue_redraw()

	func _draw() -> void:
		var w := size.x
		var h := size.y
		match _lang:
			"ro":
				draw_rect(Rect2(0, 0, w / 3.0, h), Color(0.0, 0.17, 0.50))
				draw_rect(Rect2(w / 3.0, 0, w / 3.0, h), Color(0.99, 0.82, 0.09))
				draw_rect(Rect2(w * 2.0 / 3.0, 0, w / 3.0, h), Color(0.81, 0.07, 0.15))
			"de":
				draw_rect(Rect2(0, 0, w, h / 3.0), Color(0.06, 0.06, 0.06))
				draw_rect(Rect2(0, h / 3.0, w, h / 3.0), Color(0.86, 0.08, 0.08))
				draw_rect(Rect2(0, h * 2.0 / 3.0, w, h / 3.0), Color(1.0, 0.81, 0.0))
			"it":
				draw_rect(Rect2(0, 0, w / 3.0, h), Color(0.0, 0.57, 0.27))
				draw_rect(Rect2(w / 3.0, 0, w / 3.0, h), Color(0.96, 0.96, 0.96))
				draw_rect(Rect2(w * 2.0 / 3.0, 0, w / 3.0, h), Color(0.81, 0.17, 0.21))
			"fr":
				draw_rect(Rect2(0, 0, w / 3.0, h), Color(0.0, 0.14, 0.58))
				draw_rect(Rect2(w / 3.0, 0, w / 3.0, h), Color(0.96, 0.96, 0.96))
				draw_rect(Rect2(w * 2.0 / 3.0, 0, w / 3.0, h), Color(0.93, 0.16, 0.22))
			"es":
				draw_rect(Rect2(0, 0, w, h * 0.25), Color(0.76, 0.09, 0.12))
				draw_rect(Rect2(0, h * 0.25, w, h * 0.5), Color(0.98, 0.78, 0.05))
				draw_rect(Rect2(0, h * 0.75, w, h * 0.25), Color(0.76, 0.09, 0.12))
			"pl":
				draw_rect(Rect2(0, 0, w, h * 0.5), Color(0.96, 0.96, 0.96))
				draw_rect(Rect2(0, h * 0.5, w, h * 0.5), Color(0.86, 0.08, 0.24))
			"hu":
				draw_rect(Rect2(0, 0, w, h / 3.0), Color(0.80, 0.17, 0.22))
				draw_rect(Rect2(0, h / 3.0, w, h / 3.0), Color(0.96, 0.96, 0.96))
				draw_rect(Rect2(0, h * 2.0 / 3.0, w, h / 3.0), Color(0.26, 0.44, 0.30))
			"tr":
				draw_rect(Rect2(0, 0, w, h), Color(0.89, 0.04, 0.09))
				draw_circle(Vector2(w * 0.42, h * 0.5), h * 0.26, Color.WHITE)
				draw_circle(Vector2(w * 0.47, h * 0.5), h * 0.20, Color(0.89, 0.04, 0.09))
			_:
				# EN / default Union-style blue with red/white cross
				draw_rect(Rect2(0, 0, w, h), Color(0.0, 0.14, 0.49))
				draw_rect(Rect2(w * 0.40, 0, w * 0.20, h), Color.WHITE)
				draw_rect(Rect2(0, h * 0.35, w, h * 0.30), Color.WHITE)
				draw_rect(Rect2(w * 0.44, 0, w * 0.12, h), Color(0.81, 0.07, 0.15))
				draw_rect(Rect2(0, h * 0.42, w, h * 0.16), Color(0.81, 0.07, 0.15))
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.0, 0.0, 0.0, 0.85), false, 1.0)
