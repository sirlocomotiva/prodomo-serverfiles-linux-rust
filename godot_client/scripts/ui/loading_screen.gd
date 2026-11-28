class_name LoadingScreen
extends Control
## Metin2 Prodomo 5.3 Loading Screen:
## Real VFS loading backdrop, map title header, animated golden progress gauge, and gameplay tips.

const GAMEPLAY_TIPS: Array[String] = [
	"Controls: WASD / Arrows to move, Right-Click Drag or Q/E to orbit camera, Mouse Wheel to zoom.",
	"Combat: Press Spacebar for 4-hit combo attacks, or Left-Click monsters & Metin stones to target.",
	"Quickslots: Press 1-4 and F1-F4 to unleash Skills and drink Red/Blue Potions in combat.",
	"Shortcuts: [I] Inventory & Equipment, [C]/[V] Character & Skills, [M] World Atlas & Teleport, [F5] Prodomo Hub.",
	"Loot & Mounts: Press [Z] or [`] to pick up nearby Yang & items, and [Ctrl+H] to summon your mount.",
	"Village NPCs: Click Fierar (Blacksmith) to refine +0..+9 gear, or Magazinul General for potions & supplies.",
	"GM & Chat Commands: Press [Enter] and type /help, /warp <map>, /m <vnum>, /i <vnum>, /night, /day, or /snow.",
]

const MAP_DISPLAY_NAMES: Dictionary = {
	"metin2_map_a1": "Yongan Area — Shinsoo Village",
	"metin2_map_a3": "Yayang Area — Shinsoo Second Town",
	"metin2_map_b1": "Joan Area — Chunjo Village",
	"metin2_map_b3": "Bokjung Area — Chunjo Second Town",
	"metin2_map_c1": "Pyungmoo Area — Jinno Village",
	"metin2_map_c3": "Bakra Area — Jinno Second Town",
	"map_a2": "Valley of Seungryong",
	"map_n_snowm_01": "Mount Sohan",
	"metin2_map_n_desert_01": "Yongbi Desert",
	"metin2_map_n_flame_01": "Doyyumhwan (Fireland)",
	"metin2_map_deviltower1": "Demon Tower",
	"metin2_map_devilsCatacomb": "Devil's Catacomb",
	"metin2_map_spiderdungeon": "Spider Dungeon",
	"metin2_map_trent": "Ghost Forest",
	"metin2_map_trent02": "Red Forest",
}

var _bg_rect: TextureRect = null
var _map_title_label: Label = null
var _map_sub_label: Label = null
var _progress_bar: ProgressBar = null
var _status_label: Label = null
var _tip_label: Label = null

var _target_progress: float = 0.0
var _display_progress: float = 0.0
var _tip_timer: float = 0.0
var _tip_index: int = 0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Metin2UITheme.get_theme()
	_build_ui()


func _process(delta: float) -> void:
	if not visible:
		return
	_display_progress = lerpf(_display_progress, _target_progress, clampf(delta * 8.0, 0.0, 1.0))
	if absf(_target_progress - _display_progress) < 0.005:
		_display_progress = _target_progress
	if _progress_bar != null:
		_progress_bar.value = _display_progress * 100.0
	_tip_timer += delta
	if _tip_timer >= 4.5:
		_tip_timer = 0.0
		_tip_index = (_tip_index + 1) % GAMEPLAY_TIPS.size()
		if _tip_label != null:
			_tip_label.text = GAMEPLAY_TIPS[_tip_index]


func open_for_map(map_name: String, spawn_pos: Vector3 = Vector3.ZERO) -> void:
	visible = true
	_target_progress = 0.12
	_display_progress = 0.05
	_tip_timer = 0.0
	_tip_index = absi(map_name.hash()) % GAMEPLAY_TIPS.size()

	if _bg_rect != null:
		_bg_rect.texture = Metin2UITheme.get_loading_background(map_name)
	var pretty: String = str(MAP_DISPLAY_NAMES.get(map_name, map_name.replace("_", " ").capitalize()))
	if _map_title_label != null:
		_map_title_label.text = pretty
	if _map_sub_label != null:
		_map_sub_label.text = "Map: %s   |   Coordinates: (%d, %d)" % [map_name, int(spawn_pos.x), int(spawn_pos.z)]
	if _tip_label != null:
		_tip_label.text = GAMEPLAY_TIPS[_tip_index]
	set_progress(0.15, "Loading map terrain, buildings, and textures...")


func set_progress(ratio: float, status_text: String = "") -> void:
	_target_progress = clampf(ratio, 0.0, 1.0)
	if not status_text.is_empty() and _status_label != null:
		_status_label.text = status_text


func _build_ui() -> void:
	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture = Metin2UITheme.get_loading_background("")
	add_child(_bg_rect)

	var vignette := ColorRect.new()
	vignette.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	vignette.color = Color(0.02, 0.02, 0.025, 0.38)
	vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vignette)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 60)
	margin.add_theme_constant_override("margin_right", 60)
	margin.add_theme_constant_override("margin_top", 34)
	margin.add_theme_constant_override("margin_bottom", 34)
	add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 12)
	margin.add_child(vbox)

	# Top Map Name Header
	var header_frame := Metin2UITheme.build_ornate_frame(12)
	var header_outer: PanelContainer = header_frame["outer"]
	header_outer.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	header_outer.custom_minimum_size = Vector2(540, 0)
	vbox.add_child(header_outer)
	var header_vbox: VBoxContainer = header_frame["vbox"]

	_map_title_label = Label.new()
	_map_title_label.text = "Pyungmoo Area — Jinno Village"
	_map_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_map_title_label.add_theme_font_size_override("font_size", 24)
	_map_title_label.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	header_vbox.add_child(_map_title_label)

	_map_sub_label = Label.new()
	_map_sub_label.text = "Map: metin2_map_c1"
	_map_sub_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_map_sub_label.add_theme_font_size_override("font_size", 12)
	_map_sub_label.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_DIM)
	header_vbox.add_child(_map_sub_label)

	# Middle open space to admire loading art
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(spacer)

	# Bottom Progress Bar & Tips Panel
	var bottom_frame := Metin2UITheme.build_ornate_frame(14)
	var bottom_outer: PanelContainer = bottom_frame["outer"]
	vbox.add_child(bottom_outer)
	var bottom_vbox: VBoxContainer = bottom_frame["vbox"]

	_status_label = Label.new()
	_status_label.text = "Preparing world..."
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	bottom_vbox.add_child(_status_label)

	_progress_bar = ProgressBar.new()
	_progress_bar.min_value = 0.0
	_progress_bar.max_value = 100.0
	_progress_bar.value = 10.0
	_progress_bar.custom_minimum_size = Vector2(0, 22)
	_progress_bar.add_theme_stylebox_override("background", Metin2UITheme.make_gauge_bg_style())
	_progress_bar.add_theme_stylebox_override("fill", Metin2UITheme.make_gauge_fill_style(Metin2UITheme.COLOR_BORDER_GOLD_HI))
	bottom_vbox.add_child(_progress_bar)

	_tip_label = Label.new()
	_tip_label.text = GAMEPLAY_TIPS[0]
	_tip_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_tip_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_tip_label.add_theme_font_size_override("font_size", 12)
	_tip_label.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_BRIGHT)
	bottom_vbox.add_child(_tip_label)
