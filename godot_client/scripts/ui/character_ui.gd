class_name CharacterUI
extends PanelContainer
## Prodomo 5.3 Character Sheet Window (draggable tabbed window).
## Tabs: Status (with live stat '+' & expandable ENABLE_DETALII_RESCRISE bonus table),
## Skills (6 doctrine skills with icons, grade M/G/P, '+', Use, Assign 1-4),
## Emotions (interactive animation triggers), and Quests (Active quests + Biologist summary).

signal emotion_triggered(emotion_id: String, anim_name: String)
signal closed()

const COL_BG := Color(0.075, 0.068, 0.062, 0.95)
const COL_BG_INNER := Color(0.05, 0.045, 0.042, 0.96)
const COL_TITLE_BG := Color(0.14, 0.11, 0.08, 0.98)
const COL_BORDER := Color(0.54, 0.43, 0.27, 0.95)
const COL_BORDER_DIM := Color(0.32, 0.26, 0.18, 0.9)
const COL_BORDER_SEL := Color(1.0, 0.84, 0.34, 1.0)
const COL_GOLD := Color(1.0, 0.86, 0.42)

const JOB_NAMES: Array[String] = ["Warrior", "Assassin", "Sura", "Shaman"]
const EMPIRE_NAMES: Dictionary = {1: "Shinsoo", 2: "Chunjo", 3: "Jinno"}
const EMPIRE_COLORS: Dictionary = {
	1: Color(0.95, 0.32, 0.28),
	2: Color(0.96, 0.85, 0.32),
	3: Color(0.35, 0.65, 1.0),
}

const EMOTIONS: Array[Dictionary] = [
	{"id": "clap", "label": "Clap", "anim": "clap"},
	{"id": "dance_1", "label": "Dance 1", "anim": "dance_1"},
	{"id": "dance_2", "label": "Dance 2", "anim": "dance_2"},
	{"id": "dance_3", "label": "Dance 3", "anim": "dance_3"},
	{"id": "cheers", "label": "Cheers", "anim": "cheers_1"},
	{"id": "bow", "label": "Bow", "anim": "congratulation"},
	{"id": "pushup", "label": "Push-up", "anim": "pushup"},
	{"id": "angry", "label": "Angry", "anim": "angry"},
	{"id": "sad", "label": "Sad", "anim": "sad"},
	{"id": "wave", "label": "Wave", "anim": "french_kiss_with_warrior"},
]

func _get_detail_bonuses() -> Array[Dictionary]:
	return [
		{"id": 15, "name": "Critical Hit %", "suffix": "%", "pt": PlayerState.Point.CRITICAL_PCT},
		{"id": 16, "name": "Piercing Hit %", "suffix": "%", "pt": PlayerState.Point.PENETRATE_PCT},
		{"id": 72, "name": "Average Damage %", "suffix": "%", "pt": 0},
		{"id": 71, "name": "Skill Damage %", "suffix": "%", "pt": 0},
		{"id": 63, "name": "Strong vs Monsters", "suffix": "%", "pt": 0},
		{"id": 92, "name": "Strong vs Metins", "suffix": "%", "pt": 0},
		{"id": 93, "name": "Strong vs Bosses", "suffix": "%", "pt": 0},
		{"id": 17, "name": "Strong vs Half-Humans", "suffix": "%", "pt": 0},
		{"id": 21, "name": "Strong vs Undead", "suffix": "%", "pt": 0},
		{"id": 22, "name": "Strong vs Devils", "suffix": "%", "pt": 0},
		{"id": 19, "name": "Strong vs Orcs", "suffix": "%", "pt": 0},
		{"id": 29, "name": "Sword Defense", "suffix": "%", "pt": 0},
		{"id": 30, "name": "Two-Hand Defense", "suffix": "%", "pt": 0},
		{"id": 31, "name": "Dagger Defense", "suffix": "%", "pt": 0},
		{"id": 34, "name": "Arrow Resistance", "suffix": "%", "pt": 0},
		{"id": 35, "name": "Fire Resistance", "suffix": "%", "pt": 0},
		{"id": 36, "name": "Lightning Resistance", "suffix": "%", "pt": 0},
		{"id": 37, "name": "Magic Resistance", "suffix": "%", "pt": 0},
		{"id": 38, "name": "Wind Resistance", "suffix": "%", "pt": 0},
		{"id": 27, "name": "Block Melee %", "suffix": "%", "pt": 0},
		{"id": 23, "name": "HP Absorb %", "suffix": "%", "pt": 0},
		{"id": 43, "name": "Double EXP %", "suffix": "%", "pt": 0},
		{"id": 44, "name": "Double Yang %", "suffix": "%", "pt": 0},
		{"id": 45, "name": "Double Drop %", "suffix": "%", "pt": 0},
	]

var _actor_manager: Node = null
var _dragging: bool = false
var _drag_offset: Vector2 = Vector2.ZERO
var _details_expanded: bool = false

var _title_label: Label
var _tabs: TabContainer

# Status tab controls
var _name_lvl_label: Label
var _empire_guild_label: Label
var _align_label: Label
var _exp_bar: ProgressBar
var _exp_text: Label
var _hp_bar: ProgressBar
var _hp_text: Label
var _sp_bar: ProgressBar
var _sp_text: Label
var _stat_pts_label: Label
var _stat_val_labels: Dictionary = {} # Point -> Label
var _stat_plus_btns: Dictionary = {}  # Point -> Button
var _combat_labels: Dictionary = {}   # key -> Label
var _details_btn: Button
var _details_panel: PanelContainer
var _details_grid: GridContainer

# Skills tab controls
var _skills_header: Label
var _skills_list_vbox: VBoxContainer
var _skill_rows: Array[Dictionary] = []

# Quests tab controls
var _quests_vbox: VBoxContainer
var _bio_summary_vbox: VBoxContainer


func _ready() -> void:
	name = "CharacterUI"
	custom_minimum_size = Vector2(360, 520)
	position = Vector2(36, 72)
	add_theme_stylebox_override("panel", _make_box(COL_BG, COL_BORDER, 2, 4))
	_build_ui()
	_connect_signals()
	refresh_all()


func bind_actor_manager(am: Node) -> void:
	_actor_manager = am


func _process(_delta: float) -> void:
	if not visible or _tabs == null or _tabs.current_tab != 1:
		return
	for row in _skill_rows:
		var vnum: int = int(row["vnum"])
		var use_btn: Button = row["use_btn"]
		var rem := PlayerState.get_skill_cooldown_remaining(vnum)
		if rem > 0.05:
			use_btn.text = "%.1fs" % rem
			use_btn.disabled = true
		else:
			use_btn.text = "Use"
			use_btn.disabled = PlayerState.get_skill_level(vnum) <= 0


func _connect_signals() -> void:
	if PlayerState != null:
		PlayerState.stats_changed.connect(refresh_status)
		PlayerState.equipment_changed.connect(refresh_status)
		PlayerState.skills_changed.connect(refresh_skills)
		PlayerState.quickslots_changed.connect(refresh_skills)
		PlayerState.quest_updated.connect(refresh_quests)
	if ProdomoSystems != null:
		ProdomoSystems.biologist_updated.connect(refresh_quests)
	if Locale != null:
		Locale.language_changed.connect(func(_l: String) -> void: refresh_all())


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 5)
	add_child(root)

	# Title bar
	var title_bar := PanelContainer.new()
	title_bar.add_theme_stylebox_override("panel", _make_box(COL_TITLE_BG, COL_BORDER, 1, 2))
	title_bar.mouse_filter = Control.MOUSE_FILTER_STOP
	title_bar.gui_input.connect(_on_title_gui_input)
	root.add_child(title_bar)

	var title_hbox := HBoxContainer.new()
	title_bar.add_child(title_hbox)

	_title_label = Label.new()
	_title_label.text = Locale.tr_ui("CHARACTER_TITLE", "Character") if Locale != null else "Character"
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
	close_btn.pressed.connect(func() -> void:
		hide()
		closed.emit()
	)
	title_hbox.add_child(close_btn)

	_tabs = TabContainer.new()
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_tabs.add_theme_stylebox_override("panel", _make_box(COL_BG_INNER, COL_BORDER_DIM, 1, 2))
	root.add_child(_tabs)

	_build_status_tab()
	_build_skills_tab()
	_build_emotions_tab()
	_build_quests_tab()


func _build_status_tab() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Status"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(vbox)

	# Identity card
	var id_card := PanelContainer.new()
	id_card.add_theme_stylebox_override("panel", _make_box(Color(0.10, 0.085, 0.072, 0.95), COL_BORDER_DIM, 1, 3))
	vbox.add_child(id_card)
	var id_vbox := VBoxContainer.new()
	id_vbox.add_theme_constant_override("separation", 2)
	id_card.add_child(id_vbox)

	_name_lvl_label = Label.new()
	_name_lvl_label.add_theme_color_override("font_color", COL_GOLD)
	_name_lvl_label.add_theme_font_size_override("font_size", 14)
	id_vbox.add_child(_name_lvl_label)

	_empire_guild_label = Label.new()
	_empire_guild_label.add_theme_font_size_override("font_size", 11)
	id_vbox.add_child(_empire_guild_label)

	_align_label = Label.new()
	_align_label.add_theme_font_size_override("font_size", 11)
	_align_label.add_theme_color_override("font_color", Color(0.52, 0.86, 1.0))
	id_vbox.add_child(_align_label)

	# Bars: EXP, HP, SP
	var bars_vbox := VBoxContainer.new()
	bars_vbox.add_theme_constant_override("separation", 4)
	vbox.add_child(bars_vbox)

	var exp_pair := _make_stat_bar(bars_vbox, "EXP", Color(0.85, 0.68, 0.16))
	_exp_bar = exp_pair["bar"]
	_exp_text = exp_pair["label"]

	var hp_pair := _make_stat_bar(bars_vbox, "HP", Color(0.76, 0.16, 0.16))
	_hp_bar = hp_pair["bar"]
	_hp_text = hp_pair["label"]

	var sp_pair := _make_stat_bar(bars_vbox, "SP", Color(0.16, 0.42, 0.82))
	_sp_bar = sp_pair["bar"]
	_sp_text = sp_pair["label"]

	# Core attributes (VIT/INT/STR/DEX) + '+' buttons
	var attr_card := PanelContainer.new()
	attr_card.add_theme_stylebox_override("panel", _make_box(Color(0.09, 0.08, 0.07, 0.95), COL_BORDER_DIM, 1, 3))
	vbox.add_child(attr_card)

	var attr_vbox := VBoxContainer.new()
	attr_vbox.add_theme_constant_override("separation", 4)
	attr_card.add_child(attr_vbox)

	var attr_hdr := HBoxContainer.new()
	attr_vbox.add_child(attr_hdr)
	var attr_title := Label.new()
	attr_title.text = "Core Attributes"
	attr_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	attr_title.add_theme_color_override("font_color", COL_GOLD)
	attr_title.add_theme_font_size_override("font_size", 12)
	attr_hdr.add_child(attr_title)

	_stat_pts_label = Label.new()
	_stat_pts_label.add_theme_font_size_override("font_size", 11)
	_stat_pts_label.add_theme_color_override("font_color", Color(0.52, 0.95, 0.56))
	attr_hdr.add_child(_stat_pts_label)

	var stats_spec: Array[Dictionary] = [
		{"pt": PlayerState.Point.HT, "name": "VIT (Vitality)", "desc": "Max HP & Defense"},
		{"pt": PlayerState.Point.IQ, "name": "INT (Intelligence)", "desc": "Max SP & Magic"},
		{"pt": PlayerState.Point.ST, "name": "STR (Strength)", "desc": "Attack Power"},
		{"pt": PlayerState.Point.DX, "name": "DEX (Dexterity)", "desc": "Evasion & Crit"},
	]
	for sp in stats_spec:
		var pt: int = int(sp["pt"])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		attr_vbox.add_child(row)

		var name_lbl := Label.new()
		name_lbl.text = str(sp["name"])
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.add_theme_font_size_override("font_size", 11)
		name_lbl.tooltip_text = str(sp["desc"])
		row.add_child(name_lbl)

		var val_lbl := Label.new()
		val_lbl.custom_minimum_size = Vector2(46, 0)
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val_lbl.add_theme_font_size_override("font_size", 12)
		val_lbl.add_theme_color_override("font_color", COL_GOLD)
		row.add_child(val_lbl)
		_stat_val_labels[pt] = val_lbl

		var plus_btn := Button.new()
		plus_btn.text = "+"
		plus_btn.custom_minimum_size = Vector2(26, 20)
		plus_btn.add_theme_font_size_override("font_size", 12)
		plus_btn.add_theme_stylebox_override("normal", _make_box(Color(0.24, 0.20, 0.08, 0.96), COL_BORDER_SEL, 1, 2))
		plus_btn.add_theme_stylebox_override("hover", _make_box(Color(0.38, 0.30, 0.12, 0.98), COL_BORDER_SEL, 1, 2))
		plus_btn.pressed.connect(func() -> void:
			NetClient.send_stat_up(pt)
		)
		row.add_child(plus_btn)
		_stat_plus_btns[pt] = plus_btn

	# Combat Stats grid
	var combat_card := PanelContainer.new()
	combat_card.add_theme_stylebox_override("panel", _make_box(Color(0.09, 0.08, 0.07, 0.95), COL_BORDER_DIM, 1, 3))
	vbox.add_child(combat_card)

	var combat_grid := GridContainer.new()
	combat_grid.columns = 2
	combat_grid.add_theme_constant_override("h_separation", 12)
	combat_grid.add_theme_constant_override("v_separation", 3)
	combat_card.add_child(combat_grid)

	var combat_keys: Array[Dictionary] = [
		{"key": "atk", "label": "Attack Value"},
		{"key": "def", "label": "Defense"},
		{"key": "mov", "label": "Move Speed"},
		{"key": "aspd", "label": "Attack Speed"},
		{"key": "cspd", "label": "Cast Speed"},
		{"key": "crit", "label": "Crit / Penetrate"},
	]
	for ck in combat_keys:
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		combat_grid.add_child(row)
		var l := Label.new()
		l.text = str(ck["label"]) + ":"
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.add_theme_font_size_override("font_size", 10)
		l.add_theme_color_override("font_color", Color(0.76, 0.72, 0.65))
		row.add_child(l)
		var v := Label.new()
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		v.add_theme_font_size_override("font_size", 11)
		v.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88))
		row.add_child(v)
		_combat_labels[str(ck["key"])] = v

	# Expandable Details Bonus Table (ENABLE_DETALII_RESCRISE)
	_details_btn = Button.new()
	_details_btn.text = "Details (Bonus Table)  v"
	_details_btn.custom_minimum_size = Vector2(0, 26)
	_details_btn.add_theme_font_size_override("font_size", 11)
	_details_btn.add_theme_color_override("font_color", COL_GOLD)
	_details_btn.add_theme_stylebox_override("normal", _make_box(Color(0.16, 0.13, 0.09, 0.96), COL_BORDER, 1, 2))
	_details_btn.pressed.connect(_toggle_details_table)
	vbox.add_child(_details_btn)

	_details_panel = PanelContainer.new()
	_details_panel.visible = false
	_details_panel.add_theme_stylebox_override("panel", _make_box(Color(0.06, 0.055, 0.05, 0.96), COL_BORDER_DIM, 1, 2))
	vbox.add_child(_details_panel)

	_details_grid = GridContainer.new()
	_details_grid.columns = 2
	_details_grid.add_theme_constant_override("h_separation", 8)
	_details_grid.add_theme_constant_override("v_separation", 2)
	_details_panel.add_child(_details_grid)


func _build_skills_tab() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Skills"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(vbox)

	_skills_header = Label.new()
	_skills_header.add_theme_color_override("font_color", COL_GOLD)
	_skills_header.add_theme_font_size_override("font_size", 12)
	vbox.add_child(_skills_header)

	_skills_list_vbox = VBoxContainer.new()
	_skills_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_skills_list_vbox.add_theme_constant_override("separation", 5)
	vbox.add_child(_skills_list_vbox)


func _build_emotions_tab() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Emotions"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(vbox)

	var intro := Label.new()
	intro.text = "Select an emotion to trigger character animation:"
	intro.add_theme_font_size_override("font_size", 11)
	intro.add_theme_color_override("font_color", Color(0.82, 0.78, 0.70))
	vbox.add_child(intro)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	vbox.add_child(grid)

	for em in EMOTIONS:
		var em_id: String = str(em["id"])
		var em_label: String = str(em["label"])
		var em_anim: String = str(em["anim"])
		var btn := Button.new()
		btn.text = em_label
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size = Vector2(0, 32)
		btn.add_theme_font_size_override("font_size", 12)
		btn.add_theme_color_override("font_color", Color(0.96, 0.90, 0.76))
		btn.add_theme_stylebox_override("normal", _make_box(Color(0.14, 0.12, 0.09, 0.96), COL_BORDER, 1, 3))
		btn.add_theme_stylebox_override("hover", _make_box(Color(0.26, 0.20, 0.12, 0.98), COL_BORDER_SEL, 1, 3))
		btn.pressed.connect(func() -> void:
			emotion_triggered.emit(em_id, em_anim)
			PlayerState.push_chat(PlayerState.ChatType.INFO, "%s performs emotion: %s" % [PlayerState.player_name, em_label])
		)
		grid.add_child(btn)


func _build_quests_tab() -> void:
	var scroll := ScrollContainer.new()
	scroll.name = "Quests"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_tabs.add_child(scroll)

	var vbox := VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_theme_constant_override("separation", 8)
	scroll.add_child(vbox)

	var bio_hdr := Label.new()
	bio_hdr.text = "Biologist Research Progress"
	bio_hdr.add_theme_color_override("font_color", COL_GOLD)
	bio_hdr.add_theme_font_size_override("font_size", 12)
	vbox.add_child(bio_hdr)

	var bio_card := PanelContainer.new()
	bio_card.add_theme_stylebox_override("panel", _make_box(Color(0.09, 0.08, 0.07, 0.95), COL_BORDER_DIM, 1, 3))
	vbox.add_child(bio_card)
	_bio_summary_vbox = VBoxContainer.new()
	_bio_summary_vbox.add_theme_constant_override("separation", 4)
	bio_card.add_child(_bio_summary_vbox)

	var q_hdr := Label.new()
	q_hdr.text = "Active Quests"
	q_hdr.add_theme_color_override("font_color", COL_GOLD)
	q_hdr.add_theme_font_size_override("font_size", 12)
	vbox.add_child(q_hdr)

	_quests_vbox = VBoxContainer.new()
	_quests_vbox.add_theme_constant_override("separation", 4)
	vbox.add_child(_quests_vbox)


func _make_stat_bar(parent: Control, tag: String, fill_col: Color) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = tag
	lbl.custom_minimum_size = Vector2(30, 0)
	lbl.add_theme_font_size_override("font_size", 10)
	lbl.add_theme_color_override("font_color", COL_GOLD)
	row.add_child(lbl)

	var bar := ProgressBar.new()
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.custom_minimum_size = Vector2(0, 16)
	bar.show_percentage = false
	bar.add_theme_stylebox_override("background", _make_box(Color(0.05, 0.045, 0.04, 0.98), COL_BORDER_DIM, 1, 2))
	var fill := StyleBoxFlat.new()
	fill.bg_color = fill_col
	fill.set_corner_radius_all(2)
	bar.add_theme_stylebox_override("fill", fill)
	row.add_child(bar)

	var val_lbl := Label.new()
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	val_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	val_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
	val_lbl.add_theme_font_size_override("font_size", 10)
	val_lbl.add_theme_color_override("font_color", Color.WHITE)
	bar.add_child(val_lbl)

	return {"bar": bar, "label": val_lbl}


func _toggle_details_table() -> void:
	_details_expanded = not _details_expanded
	_details_panel.visible = _details_expanded
	_details_btn.text = "Details (Bonus Table)  ^" if _details_expanded else "Details (Bonus Table)  v"
	if _details_expanded:
		_refresh_details_table()


func refresh_all() -> void:
	refresh_status()
	refresh_skills()
	refresh_quests()


func refresh_status() -> void:
	var lvl := PlayerState.get_point(PlayerState.Point.LEVEL, 1)
	var job_name := JOB_NAMES[clampi(PlayerState.job, 0, JOB_NAMES.size() - 1)]
	_name_lvl_label.text = "%s   [Lv. %d %s]" % [PlayerState.player_name, lvl, job_name]

	var emp_name: String = str(EMPIRE_NAMES.get(PlayerState.empire, "Jinno"))
	var guild_name: String = str(PlayerState.guild_info.get("name", "None"))
	_empire_guild_label.text = "Empire: %s   |   Guild: %s" % [emp_name, guild_name]
	_empire_guild_label.add_theme_color_override("font_color", EMPIRE_COLORS.get(PlayerState.empire, Color.WHITE))

	var align := PlayerState.get_point(PlayerState.Point.ALIGNMENT, 0)
	_align_label.text = "Alignment: %s (%d)" % [_alignment_title(align), align]

	var exp_val := PlayerState.get_point(PlayerState.Point.EXP, 0)
	var next_exp := maxi(1, PlayerState.get_point(PlayerState.Point.NEXT_EXP, 1000))
	_exp_bar.max_value = next_exp
	_exp_bar.value = clampi(exp_val, 0, next_exp)
	_exp_text.text = "%d / %d (%.1f%%)" % [exp_val, next_exp, float(exp_val) * 100.0 / float(next_exp)]

	var hp := PlayerState.get_point(PlayerState.Point.HP, 1000)
	var max_hp := maxi(1, PlayerState.get_point(PlayerState.Point.MAX_HP, 1000))
	_hp_bar.max_value = max_hp
	_hp_bar.value = clampi(hp, 0, max_hp)
	_hp_text.text = "%d / %d" % [hp, max_hp]

	var sp := PlayerState.get_point(PlayerState.Point.SP, 500)
	var max_sp := maxi(1, PlayerState.get_point(PlayerState.Point.MAX_SP, 500))
	_sp_bar.max_value = max_sp
	_sp_bar.value = clampi(sp, 0, max_sp)
	_sp_text.text = "%d / %d" % [sp, max_sp]

	var stat_pts := PlayerState.get_point(PlayerState.Point.STAT, 0)
	_stat_pts_label.text = "Available Pts: %d" % stat_pts
	for pt in _stat_val_labels.keys():
		var val_lbl: Label = _stat_val_labels[pt]
		val_lbl.text = str(PlayerState.get_point(int(pt), 10))
		var pbtn: Button = _stat_plus_btns[pt]
		pbtn.disabled = stat_pts <= 0
		pbtn.modulate = Color.WHITE if stat_pts > 0 else Color(0.55, 0.55, 0.55, 0.65)

	var atk := PlayerState.get_point(PlayerState.Point.ATT_GRADE, 50)
	var def_g := PlayerState.get_point(PlayerState.Point.DEF_GRADE, 30)
	var mov := PlayerState.get_point(PlayerState.Point.MOV_SPEED, 110)
	var aspd := PlayerState.get_point(PlayerState.Point.ATT_SPEED, 105)
	var cspd := PlayerState.get_point(PlayerState.Point.CASTING_SPEED, 100)
	var crit := PlayerState.get_point(PlayerState.Point.CRITICAL_PCT, 5)
	var pen := PlayerState.get_point(PlayerState.Point.PENETRATE_PCT, 5)

	(_combat_labels["atk"] as Label).text = str(atk)
	(_combat_labels["def"] as Label).text = str(def_g)
	(_combat_labels["mov"] as Label).text = "%d%%" % mov
	(_combat_labels["aspd"] as Label).text = "%d%%" % aspd
	(_combat_labels["cspd"] as Label).text = "%d%%" % cspd
	(_combat_labels["crit"] as Label).text = "%d%% / %d%%" % [crit, pen]

	if _details_expanded:
		_refresh_details_table()


func _refresh_details_table() -> void:
	for ch in _details_grid.get_children():
		ch.queue_free()

	var totals := _collect_equipment_bonuses()
	for entry in _get_detail_bonuses():
		var bid: int = int(entry["id"])
		var pt: int = int(entry["pt"])
		var val: int = int(totals.get(bid, 0))
		if pt > 0:
			val = maxi(val, PlayerState.get_point(pt, 0))

		var name_lbl := Label.new()
		name_lbl.text = str(entry["name"])
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.add_theme_font_size_override("font_size", 10)
		name_lbl.add_theme_color_override("font_color", Color(0.78, 0.75, 0.68))
		_details_grid.add_child(name_lbl)

		var val_lbl := Label.new()
		val_lbl.text = "+%d%s" % [val, str(entry["suffix"])]
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		val_lbl.add_theme_font_size_override("font_size", 10)
		val_lbl.add_theme_color_override("font_color", Color(0.55, 0.95, 0.58) if val > 0 else Color(0.55, 0.55, 0.55))
		_details_grid.add_child(val_lbl)


func _collect_equipment_bonuses() -> Dictionary:
	var totals: Dictionary = {}
	for wear_slot in PlayerState.equipment.keys():
		var item: Dictionary = PlayerState.equipment[wear_slot]
		var vnum: int = int(item.get("vnum", 0))
		var proto := ItemDB.get_item(vnum)
		var applies: PackedInt32Array = proto.get("applies", PackedInt32Array())
		for i in range(0, mini(applies.size(), 6), 2):
			var at: int = applies[i]
			var av: int = applies[i + 1]
			if at > 0 and av != 0:
				totals[at] = int(totals.get(at, 0)) + av
		var attrs: Array = item.get("attrs", [])
		for a in attrs:
			if a is Dictionary:
				var at: int = int(a.get("type", 0))
				var av: int = int(a.get("value", 0))
				if at > 0 and av != 0:
					totals[at] = int(totals.get(at, 0)) + av
	return totals


func refresh_skills() -> void:
	for ch in _skills_list_vbox.get_children():
		ch.queue_free()
	_skill_rows.clear()

	var key := "%d_%d" % [PlayerState.job, maxi(1, PlayerState.skill_group)]
	var doctrine_name: String = str(SkillDB.DOCTRINE_NAMES.get(key, "Combat Doctrine"))
	var skill_pts := PlayerState.get_point(PlayerState.Point.SKILL, 0)
	_skills_header.text = "Doctrine: %s   |   Skill Pts: %d" % [doctrine_name, skill_pts]

	var skill_vnums: Array = SkillDB.get_skills_for_job(PlayerState.job, PlayerState.skill_group)
	for raw_v in skill_vnums:
		var vnum: int = int(raw_v)
		var lvl := PlayerState.get_skill_level(vnum)
		var grade := 3 if lvl >= 40 else (2 if lvl >= 30 else (1 if lvl >= 20 else 0))

		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(Color(0.095, 0.085, 0.075, 0.96), COL_BORDER_DIM, 1, 3))
		_skills_list_vbox.add_child(card)

		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		card.add_child(row)

		var icon_frame := PanelContainer.new()
		icon_frame.custom_minimum_size = Vector2(36, 36)
		icon_frame.add_theme_stylebox_override("panel", _make_box(Color(0.05, 0.045, 0.04, 1.0), COL_BORDER, 1, 2))
		row.add_child(icon_frame)

		var icon := TextureRect.new()
		icon.texture = SkillDB.get_skill_icon(vnum, maxi(1, grade))
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon_frame.add_child(icon)

		var info_vbox := VBoxContainer.new()
		info_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vbox.add_theme_constant_override("separation", 2)
		row.add_child(info_vbox)

		var top_line := HBoxContainer.new()
		info_vbox.add_child(top_line)

		var sname := Label.new()
		sname.text = SkillDB.get_skill_name(vnum)
		sname.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sname.add_theme_font_size_override("font_size", 11)
		sname.add_theme_color_override("font_color", COL_GOLD if lvl > 0 else Color(0.65, 0.65, 0.65))
		top_line.add_child(sname)

		var grade_lbl := Label.new()
		grade_lbl.text = _format_skill_grade(lvl)
		grade_lbl.add_theme_font_size_override("font_size", 11)
		grade_lbl.add_theme_color_override("font_color", _skill_grade_color(grade))
		top_line.add_child(grade_lbl)

		var sp_cost := SkillDB.compute_skill_sp_cost(vnum, lvl)
		var cd := SkillDB.compute_skill_cooldown(vnum)
		var desc_text := SkillDB.get_skill_desc_text(vnum)
		card.tooltip_text = "%s (%s)\nSP Cost: %d | Cooldown: %.0fs\n%s" % [
			SkillDB.get_skill_name(vnum), _format_skill_grade(lvl), sp_cost, cd, desc_text
		]

		# Action row: '+', 'Use', and 'Assign 1..4'
		var act_row := HBoxContainer.new()
		act_row.add_theme_constant_override("separation", 3)
		info_vbox.add_child(act_row)

		var up_btn := Button.new()
		up_btn.text = "+"
		up_btn.custom_minimum_size = Vector2(24, 20)
		up_btn.disabled = skill_pts <= 0 or lvl >= 40
		up_btn.add_theme_font_size_override("font_size", 11)
		up_btn.add_theme_stylebox_override("normal", _make_box(Color(0.24, 0.20, 0.08, 0.96), COL_BORDER_SEL, 1, 2))
		up_btn.pressed.connect(func() -> void:
			NetClient.send_skill_up(vnum)
		)
		act_row.add_child(up_btn)

		var use_btn := Button.new()
		use_btn.text = "Use"
		use_btn.custom_minimum_size = Vector2(44, 20)
		use_btn.disabled = lvl <= 0
		use_btn.add_theme_font_size_override("font_size", 10)
		use_btn.pressed.connect(func() -> void:
			if _actor_manager != null and _actor_manager.has_method(&"cast_skill"):
				_actor_manager.call(&"cast_skill", vnum)
			else:
				NetClient.send_use_skill(vnum, PlayerState.target_vid)
		)
		act_row.add_child(use_btn)

		var assign_lbl := Label.new()
		assign_lbl.text = "Slot:"
		assign_lbl.add_theme_font_size_override("font_size", 9)
		assign_lbl.add_theme_color_override("font_color", Color(0.7, 0.67, 0.6))
		act_row.add_child(assign_lbl)

		for q in range(4):
			var qb := Button.new()
			qb.text = str(q + 1)
			qb.custom_minimum_size = Vector2(22, 20)
			qb.add_theme_font_size_override("font_size", 10)
			var assigned := false
			if q < PlayerState.quickslots.size():
				var qs: Dictionary = PlayerState.quickslots[q]
				assigned = int(qs.get("type", 0)) == PlayerState.QuickSlotType.SKILL and int(qs.get("pos", 0)) == vnum
			if assigned:
				qb.add_theme_stylebox_override("normal", _make_box(Color(0.32, 0.24, 0.10, 0.98), COL_BORDER_SEL, 1, 2))
				qb.add_theme_color_override("font_color", COL_GOLD)
			var q_idx := q
			qb.pressed.connect(func() -> void:
				PlayerState.set_quickslot(q_idx, PlayerState.QuickSlotType.SKILL, vnum)
				PlayerState.push_chat(PlayerState.ChatType.INFO, "Assigned %s to Quickslot %d." % [SkillDB.get_skill_name(vnum), q_idx + 1])
			)
			act_row.add_child(qb)

		_skill_rows.append({"vnum": vnum, "use_btn": use_btn})


func refresh_quests() -> void:
	for ch in _bio_summary_vbox.get_children():
		ch.queue_free()
	for ch in _quests_vbox.get_children():
		ch.queue_free()

	# Biologist Summary
	if ProdomoSystems != null and not ProdomoSystems.biologist_missions.is_empty():
		var idx := clampi(ProdomoSystems.biologist_current_idx, 0, ProdomoSystems.biologist_missions.size() - 1)
		var m: Dictionary = ProdomoSystems.biologist_missions[idx]
		var deliv: int = int(m.get("delivered", 0))
		var req: int = maxi(1, int(m.get("required", 10)))

		var title := Label.new()
		title.text = "[Lv.%d] %s (%d/%d)" % [int(m.get("level", 30)), str(m.get("name", "")), deliv, req]
		title.add_theme_font_size_override("font_size", 11)
		title.add_theme_color_override("font_color", COL_GOLD)
		_bio_summary_vbox.add_child(title)

		var bar := ProgressBar.new()
		bar.max_value = req
		bar.value = deliv
		bar.custom_minimum_size = Vector2(0, 14)
		_bio_summary_vbox.add_child(bar)

		var rew := Label.new()
		rew.text = "Reward: %s" % str(m.get("reward", ""))
		rew.add_theme_font_size_override("font_size", 10)
		rew.add_theme_color_override("font_color", Color(0.55, 0.94, 0.62))
		_bio_summary_vbox.add_child(rew)

		var deliver_btn := Button.new()
		deliver_btn.text = "Deliver Biologist Item"
		deliver_btn.custom_minimum_size = Vector2(0, 22)
		deliver_btn.add_theme_font_size_override("font_size", 10)
		deliver_btn.pressed.connect(func() -> void:
			ProdomoSystems.deliver_biologist_item()
		)
		_bio_summary_vbox.add_child(deliver_btn)

	# Active Quests
	var quests_list: Array = PlayerState.quests
	if quests_list.is_empty():
		quests_list = [
			{"title": "Welcome to Prodomo 5.3", "desc": "Explore the village, visit the Blacksmith, and test your skills against nearby Metin stones."},
			{"title": "Biologist Chaegirab's Research", "desc": "Collect Orc's Teeth and deliver them via the Biologist panel for permanent bonuses."},
			{"title": "Battle Pass Season", "desc": "Slay monsters, destroy Metin stones, and defeat bosses to claim seasonal rewards."},
		]
	for raw_q in quests_list:
		if not (raw_q is Dictionary):
			continue
		var q: Dictionary = raw_q
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _make_box(Color(0.09, 0.08, 0.07, 0.95), COL_BORDER_DIM, 1, 3))
		_quests_vbox.add_child(card)

		var qv := VBoxContainer.new()
		qv.add_theme_constant_override("separation", 2)
		card.add_child(qv)

		var qt := Label.new()
		qt.text = str(q.get("title", "Quest"))
		qt.add_theme_font_size_override("font_size", 11)
		qt.add_theme_color_override("font_color", COL_GOLD)
		qv.add_child(qt)

		var qd := Label.new()
		qd.text = str(q.get("desc", ""))
		qd.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		qd.add_theme_font_size_override("font_size", 10)
		qd.add_theme_color_override("font_color", Color(0.80, 0.78, 0.72))
		qv.add_child(qd)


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


static func _alignment_title(score: int) -> String:
	if score >= 12000: return "Chivalric"
	if score >= 8000: return "Noble"
	if score >= 4000: return "Good"
	if score >= 1000: return "Friendly"
	if score >= 0: return "Neutral"
	if score >= -4000: return "Aggressive"
	if score >= -8000: return "Fraudulent"
	if score >= -12000: return "Malicious"
	return "Cruel"


static func _format_skill_grade(lvl: int) -> String:
	if lvl >= 40: return "P"
	if lvl >= 30: return "G%d" % (lvl - 29)
	if lvl >= 20: return "M%d" % (lvl - 19)
	return "Lv.%d" % lvl


static func _skill_grade_color(grade: int) -> Color:
	match grade:
		3: return Color(1.0, 0.42, 0.32)
		2: return Color(1.0, 0.78, 0.25)
		1: return Color(0.45, 0.90, 1.0)
		_: return Color(0.82, 0.82, 0.82)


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
