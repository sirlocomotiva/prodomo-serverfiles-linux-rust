class_name SystemMenuUI
extends PanelContainer
## Prodomo 5.3 System Menu & Game/Video Options Modal (centered on Esc).
## Includes main menu actions (Options, Select Character, Change Channel/Logout,
## Exit Game, Resume) and a complete live-synced GameSettings options panel.

signal select_character_requested()
signal logout_requested()
signal exit_requested()
signal resumed()

const COL_BG := Color(0.075, 0.068, 0.062, 0.97)
const COL_BG_INNER := Color(0.05, 0.045, 0.042, 0.96)
const COL_TITLE_BG := Color(0.14, 0.11, 0.08, 0.98)
const COL_BORDER := Color(0.54, 0.43, 0.27, 0.95)
const COL_BORDER_DIM := Color(0.32, 0.26, 0.18, 0.9)
const COL_BORDER_SEL := Color(1.0, 0.84, 0.34, 1.0)
const COL_GOLD := Color(1.0, 0.86, 0.42)

const LANG_LABELS: Dictionary = {
	"ro": "Romana (RO)",
	"en": "English (EN)",
	"de": "Deutsch (DE)",
	"es": "Espanol (ES)",
	"it": "Italiano (IT)",
	"fr": "Francais (FR)",
	"pt": "Portugues (PT)",
	"pl": "Polski (PL)",
	"tr": "Turkce (TR)",
	"cz": "Cestina (CZ)",
	"hu": "Magyar (HU)",
}

const SHADOW_LABELS: Array[String] = [
	"Off (0)", "Low (1)", "Medium (2)", "High (3)", "Very High (4)", "Ultra (5)"
]
const UI_SCALE_VALUES: Array[float] = [0.85, 1.0, 1.15, 1.25, 1.40]
const UI_SCALE_LABELS: Array[String] = ["85% (Compact)", "100% (Default)", "115% (Large)", "125% (Larger)", "140% (Extra Large)"]

var _syncing: bool = false
var _showing_options: bool = false

var _title_label: Label
var _main_menu_vbox: VBoxContainer
var _options_container: VBoxContainer

# Options controls
var _fov_slider: HSlider
var _fov_val_lbl: Label
var _music_slider: HSlider
var _music_val_lbl: Label
var _sfx_slider: HSlider
var _sfx_val_lbl: Label
var _shadow_opt: OptionButton
var _ui_scale_opt: OptionButton
var _fullscreen_chk: CheckBox
var _fog_chk: CheckBox
var _night_chk: CheckBox
var _snow_chk: CheckBox
var _mob_lvl_chk: CheckBox
var _mob_ai_chk: CheckBox
var _npc_name_chk: CheckBox
var _damage_chk: CheckBox
var _stone_slider: HSlider
var _stone_val_lbl: Label
var _boss_slider: HSlider
var _boss_val_lbl: Label
var _lang_opt: OptionButton


func _ready() -> void:
	name = "SystemMenuUI"
	visible = false
	z_index = 150
	custom_minimum_size = Vector2(300, 260)
	add_theme_stylebox_override("panel", _make_box(COL_BG, COL_BORDER, 2, 5))
	_build_ui()
	_sync_from_settings()
	if GameSettings != null:
		GameSettings.settings_changed.connect(_sync_from_settings)
	var vp := get_viewport()
	if vp != null:
		vp.size_changed.connect(_center_on_screen)
	call_deferred("_center_on_screen")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		var ke := event as InputEventKey
		if ke.pressed and not ke.echo and ke.keycode == KEY_ESCAPE:
			if NetClient != null and NetClient.phase == NetClient.Phase.GAME:
				toggle_menu()
				get_viewport().set_input_as_handled()


func toggle_menu() -> void:
	if visible:
		close_menu()
	else:
		open_menu(false)


func open_menu(start_in_options: bool = false) -> void:
	_set_options_visible(start_in_options)
	_sync_from_settings()
	show()
	_center_on_screen()


func close_menu() -> void:
	hide()
	resumed.emit()


func _center_on_screen() -> void:
	var vp_size := get_viewport_rect().size
	if vp_size.x <= 0.0:
		return
	reset_size()
	var sz := get_combined_minimum_size()
	sz.x = maxf(sz.x, size.x)
	sz.y = maxf(sz.y, size.y)
	position = Vector2(
		maxf(8.0, (vp_size.x - sz.x) * 0.5),
		maxf(8.0, (vp_size.y - sz.y) * 0.5)
	)


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 8)
	add_child(root)

	# Title bar
	var title_bar := PanelContainer.new()
	title_bar.add_theme_stylebox_override("panel", _make_box(COL_TITLE_BG, COL_BORDER, 1, 2))
	root.add_child(title_bar)

	var title_hbox := HBoxContainer.new()
	title_bar.add_child(title_hbox)

	_title_label = Label.new()
	_title_label.text = "System Menu"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title_label.add_theme_color_override("font_color", COL_GOLD)
	_title_label.add_theme_font_size_override("font_size", 14)
	title_hbox.add_child(_title_label)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(22, 20)
	close_btn.add_theme_font_size_override("font_size", 11)
	close_btn.add_theme_stylebox_override("normal", _make_box(Color(0.28, 0.09, 0.08, 0.95), COL_BORDER, 1, 2))
	close_btn.pressed.connect(close_menu)
	title_hbox.add_child(close_btn)

	# --- MAIN SYSTEM MENU BUTTONS ---
	_main_menu_vbox = VBoxContainer.new()
	_main_menu_vbox.add_theme_constant_override("separation", 7)
	root.add_child(_main_menu_vbox)

	_add_menu_button(_main_menu_vbox, "Game & Video Options", func() -> void: _set_options_visible(true))
	_add_menu_button(_main_menu_vbox, "Select Character", _on_select_character_pressed)
	_add_menu_button(_main_menu_vbox, "Change Channel / Logout", _on_logout_pressed)
	_add_menu_button(_main_menu_vbox, "Exit Game", _on_exit_pressed)

	var sep := HSeparator.new()
	_main_menu_vbox.add_child(sep)

	_add_menu_button(_main_menu_vbox, "Resume", close_menu, true)

	# --- OPTIONS PANEL ---
	_options_container = VBoxContainer.new()
	_options_container.visible = false
	_options_container.add_theme_constant_override("separation", 6)
	root.add_child(_options_container)

	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(440, 440)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_options_container.add_child(scroll)

	var opt_vbox := VBoxContainer.new()
	opt_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt_vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(opt_vbox)

	# Video & Environment
	_add_section_header(opt_vbox, "Video & Environment")
	var scale_row := HBoxContainer.new()
	opt_vbox.add_child(scale_row)
	var sc_lbl := Label.new()
	sc_lbl.text = "UI Scale"
	sc_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sc_lbl.add_theme_font_size_override("font_size", 11)
	scale_row.add_child(sc_lbl)

	_ui_scale_opt = OptionButton.new()
	_ui_scale_opt.custom_minimum_size = Vector2(180, 24)
	for lbl in UI_SCALE_LABELS:
		_ui_scale_opt.add_item(lbl)
	_ui_scale_opt.item_selected.connect(func(idx: int) -> void:
		if not _syncing and idx >= 0 and idx < UI_SCALE_VALUES.size():
			GameSettings.ui_scale = UI_SCALE_VALUES[idx]
			GameSettings.save()
			call_deferred("_center_on_screen")
	)
	scale_row.add_child(_ui_scale_opt)

	_fullscreen_chk = _add_checkbox(opt_vbox, "Fullscreen Mode (Alt+Enter / Ctrl+Cmd+F)", func(on: bool) -> void:
		GameSettings.set_fullscreen(on)
		call_deferred("_center_on_screen")
	)

	var fov_row := _add_slider_row(opt_vbox, "Field of View (FOV)", 30.0, 100.0, 1.0)
	_fov_slider = fov_row["slider"]
	_fov_val_lbl = fov_row["label"]
	_fov_slider.value_changed.connect(func(v: float) -> void:
		_fov_val_lbl.text = "%d deg" % int(round(v))
		if not _syncing:
			GameSettings.fov = v
			GameSettings.save()
	)

	var shadow_row := HBoxContainer.new()
	opt_vbox.add_child(shadow_row)
	var sh_lbl := Label.new()
	sh_lbl.text = "Shadow Quality"
	sh_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sh_lbl.add_theme_font_size_override("font_size", 11)
	shadow_row.add_child(sh_lbl)

	_shadow_opt = OptionButton.new()
	_shadow_opt.custom_minimum_size = Vector2(180, 24)
	for lbl in SHADOW_LABELS:
		_shadow_opt.add_item(lbl)
	_shadow_opt.item_selected.connect(func(idx: int) -> void:
		if not _syncing:
			GameSettings.shadow_level = idx
			GameSettings.save()
	)
	shadow_row.add_child(_shadow_opt)

	var env_checks := GridContainer.new()
	env_checks.columns = 3
	env_checks.add_theme_constant_override("h_separation", 8)
	opt_vbox.add_child(env_checks)

	_fog_chk = _add_checkbox(env_checks, "Fog Mode", func(on: bool) -> void:
		GameSettings.fog_mode = on
		GameSettings.save()
	)
	_night_chk = _add_checkbox(env_checks, "Night Mode", func(on: bool) -> void:
		GameSettings.night_mode = on
		GameSettings.save()
	)
	_snow_chk = _add_checkbox(env_checks, "Snow Mode", func(on: bool) -> void:
		GameSettings.snow_mode = on
		GameSettings.save()
	)

	# Audio
	_add_section_header(opt_vbox, "Audio")

	var mus_row := _add_slider_row(opt_vbox, "Music Volume", 0.0, 1.0, 0.02)
	_music_slider = mus_row["slider"]
	_music_val_lbl = mus_row["label"]
	_music_slider.value_changed.connect(func(v: float) -> void:
		_music_val_lbl.text = "%d%%" % int(round(v * 100.0))
		if not _syncing:
			GameSettings.music_volume = v
			GameSettings.save()
	)

	var sfx_row := _add_slider_row(opt_vbox, "SFX Volume", 0.0, 1.0, 0.02)
	_sfx_slider = sfx_row["slider"]
	_sfx_val_lbl = sfx_row["label"]
	_sfx_slider.value_changed.connect(func(v: float) -> void:
		_sfx_val_lbl.text = "%d%%" % int(round(v * 100.0))
		if not _syncing:
			GameSettings.sound_volume = v
			GameSettings.save()
	)

	# Gameplay & Labels
	_add_section_header(opt_vbox, "Gameplay & Display")

	var game_checks := GridContainer.new()
	game_checks.columns = 2
	game_checks.add_theme_constant_override("h_separation", 8)
	game_checks.add_theme_constant_override("v_separation", 4)
	opt_vbox.add_child(game_checks)

	_mob_lvl_chk = _add_checkbox(game_checks, "Show Mob Level", func(on: bool) -> void:
		GameSettings.show_mob_level = on
		GameSettings.save()
	)
	_mob_ai_chk = _add_checkbox(game_checks, "Show Mob AI Flag", func(on: bool) -> void:
		GameSettings.show_mob_ai_flag = on
		GameSettings.save()
	)
	_npc_name_chk = _add_checkbox(game_checks, "Show NPC Names", func(on: bool) -> void:
		GameSettings.show_npc_names = on
		GameSettings.save()
	)
	_damage_chk = _add_checkbox(game_checks, "Show Damage Popups", func(on: bool) -> void:
		GameSettings.show_damage_flag = on
		GameSettings.save()
	)

	var stone_row := _add_slider_row(opt_vbox, "Metin Stone Scale", 0.5, 2.0, 0.05)
	_stone_slider = stone_row["slider"]
	_stone_val_lbl = stone_row["label"]
	_stone_slider.value_changed.connect(func(v: float) -> void:
		_stone_val_lbl.text = "%.2fx" % v
		if not _syncing:
			GameSettings.stone_scale = v
			GameSettings.save()
	)

	var boss_row := _add_slider_row(opt_vbox, "Boss Scale", 0.5, 2.0, 0.05)
	_boss_slider = boss_row["slider"]
	_boss_val_lbl = boss_row["label"]
	_boss_slider.value_changed.connect(func(v: float) -> void:
		_boss_val_lbl.text = "%.2fx" % v
		if not _syncing:
			GameSettings.boss_scale = v
			GameSettings.save()
	)

	# Language (11 Languages)
	_add_section_header(opt_vbox, "Language (Multi-Language)")

	var lang_row := HBoxContainer.new()
	opt_vbox.add_child(lang_row)
	var lang_lbl := Label.new()
	lang_lbl.text = "Client Language"
	lang_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lang_lbl.add_theme_font_size_override("font_size", 11)
	lang_row.add_child(lang_lbl)

	_lang_opt = OptionButton.new()
	_lang_opt.custom_minimum_size = Vector2(180, 24)
	for code in Locale.SUPPORTED_LANGUAGES:
		_lang_opt.add_item(str(LANG_LABELS.get(code, code.to_upper())))
	_lang_opt.item_selected.connect(func(idx: int) -> void:
		if not _syncing and idx >= 0 and idx < Locale.SUPPORTED_LANGUAGES.size():
			GameSettings.set_language(Locale.SUPPORTED_LANGUAGES[idx])
	)
	lang_row.add_child(_lang_opt)

	# Options Footer buttons
	var opt_footer := HBoxContainer.new()
	opt_footer.add_theme_constant_override("separation", 8)
	_options_container.add_child(opt_footer)

	var back_btn := Button.new()
	back_btn.text = "Back to Menu"
	back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	back_btn.custom_minimum_size = Vector2(0, 28)
	back_btn.pressed.connect(func() -> void: _set_options_visible(false))
	opt_footer.add_child(back_btn)

	var done_btn := Button.new()
	done_btn.text = "Close"
	done_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	done_btn.custom_minimum_size = Vector2(0, 28)
	done_btn.add_theme_color_override("font_color", COL_GOLD)
	done_btn.add_theme_stylebox_override("normal", _make_box(Color(0.22, 0.17, 0.08, 0.96), COL_BORDER_SEL, 1, 3))
	done_btn.pressed.connect(close_menu)
	opt_footer.add_child(done_btn)


func _set_options_visible(show_opts: bool) -> void:
	_showing_options = show_opts
	_main_menu_vbox.visible = not show_opts
	_options_container.visible = show_opts
	_title_label.text = "Game & Video Options" if show_opts else "System Menu"
	custom_minimum_size = Vector2(464, 520) if show_opts else Vector2(290, 250)
	_center_on_screen()


func _sync_from_settings() -> void:
	if GameSettings == null or _fov_slider == null:
		return
	_syncing = true
	_fov_slider.value = GameSettings.fov
	_fov_val_lbl.text = "%d deg" % int(round(GameSettings.fov))
	_music_slider.value = GameSettings.music_volume
	_music_val_lbl.text = "%d%%" % int(round(GameSettings.music_volume * 100.0))
	_sfx_slider.value = GameSettings.sound_volume
	_sfx_val_lbl.text = "%d%%" % int(round(GameSettings.sound_volume * 100.0))
	_shadow_opt.selected = clampi(GameSettings.shadow_level, 0, SHADOW_LABELS.size() - 1)
	if _ui_scale_opt != null:
		var best_idx := 1
		var best_diff := 999.0
		for i in range(UI_SCALE_VALUES.size()):
			var d := absf(UI_SCALE_VALUES[i] - GameSettings.ui_scale)
			if d < best_diff:
				best_diff = d
				best_idx = i
		_ui_scale_opt.selected = best_idx
	if _fullscreen_chk != null:
		_fullscreen_chk.button_pressed = GameSettings.is_fullscreen()
	_fog_chk.button_pressed = GameSettings.fog_mode
	_night_chk.button_pressed = GameSettings.night_mode
	_snow_chk.button_pressed = GameSettings.snow_mode
	_mob_lvl_chk.button_pressed = GameSettings.show_mob_level
	_mob_ai_chk.button_pressed = GameSettings.show_mob_ai_flag
	_npc_name_chk.button_pressed = GameSettings.show_npc_names
	_damage_chk.button_pressed = GameSettings.show_damage_flag
	_stone_slider.value = GameSettings.stone_scale
	_stone_val_lbl.text = "%.2fx" % GameSettings.stone_scale
	_boss_slider.value = GameSettings.boss_scale
	_boss_val_lbl.text = "%.2fx" % GameSettings.boss_scale

	var lang_idx := Locale.SUPPORTED_LANGUAGES.find(GameSettings.language.to_lower())
	if lang_idx >= 0:
		_lang_opt.selected = lang_idx
	_syncing = false


func _add_menu_button(parent: Control, text: String, cb: Callable, highlight: bool = false) -> void:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(0, 34)
	btn.add_theme_font_size_override("font_size", 13)
	btn.add_theme_color_override("font_color", COL_GOLD if highlight else Color(0.95, 0.90, 0.78))
	btn.add_theme_stylebox_override("normal", _make_box(
		Color(0.20, 0.16, 0.09, 0.96) if highlight else Color(0.13, 0.11, 0.09, 0.96),
		COL_BORDER_SEL if highlight else COL_BORDER, 1, 3
	))
	btn.add_theme_stylebox_override("hover", _make_box(Color(0.28, 0.22, 0.12, 0.98), COL_BORDER_SEL, 1, 3))
	btn.pressed.connect(cb)
	parent.add_child(btn)


func _add_section_header(parent: Control, title_str: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _make_box(Color(0.12, 0.10, 0.075, 0.95), COL_BORDER_DIM, 1, 2))
	parent.add_child(panel)
	var lbl := Label.new()
	lbl.text = title_str
	lbl.add_theme_color_override("font_color", COL_GOLD)
	lbl.add_theme_font_size_override("font_size", 12)
	panel.add_child(lbl)


func _add_slider_row(parent: Control, label_text: String, min_v: float, max_v: float, step_v: float) -> Dictionary:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	parent.add_child(row)

	var lbl := Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size = Vector2(145, 0)
	lbl.add_theme_font_size_override("font_size", 11)
	row.add_child(lbl)

	var slider := HSlider.new()
	slider.min_value = min_v
	slider.max_value = max_v
	slider.step = step_v
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(slider)

	var val_lbl := Label.new()
	val_lbl.custom_minimum_size = Vector2(56, 0)
	val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	val_lbl.add_theme_font_size_override("font_size", 11)
	val_lbl.add_theme_color_override("font_color", COL_GOLD)
	row.add_child(val_lbl)

	return {"slider": slider, "label": val_lbl}


func _add_checkbox(parent: Control, text: String, on_toggle: Callable) -> CheckBox:
	var chk := CheckBox.new()
	chk.text = text
	chk.add_theme_font_size_override("font_size", 11)
	chk.toggled.connect(func(pressed: bool) -> void:
		if not _syncing:
			on_toggle.call(pressed)
	)
	parent.add_child(chk)
	return chk


func _on_select_character_pressed() -> void:
	hide()
	select_character_requested.emit()
	if NetClient != null:
		if not NetClient.account_characters.is_empty():
			NetClient.phase = NetClient.Phase.SELECT
			NetClient.phase_changed.emit(NetClient.Phase.SELECT)
		else:
			NetClient.disconnect_to_login()


func _on_logout_pressed() -> void:
	hide()
	logout_requested.emit()
	if NetClient != null:
		NetClient.disconnect_to_login()


func _on_exit_pressed() -> void:
	hide()
	exit_requested.emit()
	get_tree().quit()


static func _make_box(bg: Color, border: Color, bw: int = 1, radius: int = 2) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(bw)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 6
	sb.content_margin_right = 6
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	return sb
