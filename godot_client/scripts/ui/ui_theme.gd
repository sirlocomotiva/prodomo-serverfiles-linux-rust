class_name Metin2UITheme
extends RefCounted
## Authentic Metin2 Prodomo 5.3 dark obsidian & antique bronze/gold UI theme builder,
## shared stylebox factories, and VFS texture/flag/emblem resolvers with procedural fallbacks.

# --- Prodomo 5.3 Obsidian / Antique Bronze Palette ---
const COLOR_BG_PANEL := Color(0.078, 0.071, 0.063, 0.90)       # #141210e6
const COLOR_BG_PANEL_DEEP := Color(0.055, 0.049, 0.043, 0.94)  # #0e0c0bf0
const COLOR_BG_SLOT := Color(0.059, 0.051, 0.043, 0.95)        # #0f0d0bf2
const COLOR_BG_SLOT_HOVER := Color(0.165, 0.133, 0.086, 0.96)
const COLOR_BG_TITLEBAR := Color(0.165, 0.133, 0.098, 0.96)    # #2a2219f5
const COLOR_BG_INPUT := Color(0.047, 0.043, 0.039, 0.96)

const COLOR_BORDER_GOLD := Color(0.549, 0.451, 0.282, 1.0)     # #8c7348
const COLOR_BORDER_GOLD_HI := Color(0.812, 0.686, 0.439, 1.0)  # #cfaf70
const COLOR_BORDER_BRONZE := Color(0.353, 0.282, 0.176, 1.0)   # #5a482d
const COLOR_BORDER_DARK := Color(0.212, 0.169, 0.114, 1.0)     # #362b1d

const COLOR_BTN_NORMAL := Color(0.141, 0.118, 0.094, 0.95)
const COLOR_BTN_HOVER := Color(0.275, 0.212, 0.133, 0.98)
const COLOR_BTN_PRESSED := Color(0.090, 0.075, 0.055, 0.98)
const COLOR_BTN_DISABLED := Color(0.094, 0.086, 0.078, 0.65)
const COLOR_BTN_ACCENT := Color(0.320, 0.225, 0.110, 0.98)
const COLOR_BTN_ACCENT_HOVER := Color(0.455, 0.325, 0.155, 1.0)

const COLOR_TEXT_GOLD := Color(0.925, 0.824, 0.588, 1.0)       # #ecd296
const COLOR_TEXT_BRIGHT := Color(0.965, 0.941, 0.882, 1.0)
const COLOR_TEXT_DIM := Color(0.675, 0.625, 0.540, 1.0)
const COLOR_TEXT_RED := Color(0.950, 0.340, 0.300, 1.0)
const COLOR_TEXT_GREEN := Color(0.420, 0.880, 0.460, 1.0)
const COLOR_TEXT_CYAN := Color(0.450, 0.820, 0.960, 1.0)

const COLOR_HP := Color(0.78, 0.14, 0.14, 1.0)
const COLOR_SP := Color(0.15, 0.40, 0.84, 1.0)
const COLOR_STAMINA := Color(0.86, 0.69, 0.16, 1.0)
const COLOR_EXP := Color(0.92, 0.75, 0.22, 1.0)

const COLOR_EMPIRE_SHINSOO := Color(0.86, 0.24, 0.22, 1.0)
const COLOR_EMPIRE_CHUNJO := Color(0.92, 0.74, 0.22, 1.0)
const COLOR_EMPIRE_JINNO := Color(0.28, 0.56, 0.94, 1.0)

const SUPPORTED_LANGUAGES: Array[String] = ["ro", "en", "de", "es", "it", "fr", "pt", "pl", "tr", "cz", "hu"]

static var _cached_theme: Theme = null
static var _cached_textures: Dictionary = {}
static var _msm_cache: Dictionary = {}


static func get_theme() -> Theme:
	if _cached_theme == null:
		_cached_theme = create_theme()
	return _cached_theme


static func create_theme() -> Theme:
	var t := Theme.new()
	t.default_font_size = 13

	# --- Panel / PanelContainer ---
	var panel_sb := make_ornate_panel_style()
	t.set_stylebox("panel", "Panel", panel_sb)
	t.set_stylebox("panel", "PanelContainer", panel_sb)

	# --- Button ---
	t.set_stylebox("normal", "Button", make_button_style("normal"))
	t.set_stylebox("hover", "Button", make_button_style("hover"))
	t.set_stylebox("pressed", "Button", make_button_style("pressed"))
	t.set_stylebox("disabled", "Button", make_button_style("disabled"))
	t.set_stylebox("focus", "Button", make_button_style("hover"))
	t.set_color("font_color", "Button", COLOR_TEXT_BRIGHT)
	t.set_color("font_hover_color", "Button", COLOR_TEXT_GOLD)
	t.set_color("font_pressed_color", "Button", COLOR_BORDER_GOLD_HI)
	t.set_color("font_disabled_color", "Button", COLOR_TEXT_DIM)
	t.set_color("font_focus_color", "Button", COLOR_TEXT_GOLD)

	# --- CheckBox / CheckButton ---
	t.set_color("font_color", "CheckBox", COLOR_TEXT_BRIGHT)
	t.set_color("font_hover_color", "CheckBox", COLOR_TEXT_GOLD)
	t.set_color("font_pressed_color", "CheckBox", COLOR_TEXT_GOLD)
	t.set_color("font_hover_pressed_color", "CheckBox", COLOR_TEXT_GOLD)
	t.set_color("font_color", "CheckButton", COLOR_TEXT_BRIGHT)
	t.set_color("font_hover_color", "CheckButton", COLOR_TEXT_GOLD)

	# --- Label & RichTextLabel ---
	t.set_color("font_color", "Label", COLOR_TEXT_BRIGHT)
	t.set_color("font_shadow_color", "Label", Color(0.0, 0.0, 0.0, 0.85))
	t.set_constant("shadow_offset_x", "Label", 1)
	t.set_constant("shadow_offset_y", "Label", 1)
	t.set_color("default_color", "RichTextLabel", COLOR_TEXT_BRIGHT)
	t.set_color("font_shadow_color", "RichTextLabel", Color(0.0, 0.0, 0.0, 0.8))

	# --- LineEdit / TextEdit ---
	var input_normal := make_panel_style(COLOR_BG_INPUT, COLOR_BORDER_BRONZE, 1, 2, 6)
	var input_focus := make_panel_style(Color(0.070, 0.060, 0.048, 0.98), COLOR_BORDER_GOLD_HI, 2, 2, 6)
	t.set_stylebox("normal", "LineEdit", input_normal)
	t.set_stylebox("focus", "LineEdit", input_focus)
	t.set_stylebox("read_only", "LineEdit", make_panel_style(COLOR_BTN_DISABLED, COLOR_BORDER_DARK, 1, 2, 6))
	t.set_color("font_color", "LineEdit", COLOR_TEXT_BRIGHT)
	t.set_color("font_placeholder_color", "LineEdit", Color(0.50, 0.46, 0.40, 0.85))
	t.set_color("caret_color", "LineEdit", COLOR_BORDER_GOLD_HI)
	t.set_color("selection_color", "LineEdit", Color(0.55, 0.42, 0.18, 0.55))

	# --- OptionButton / PopupMenu ---
	t.set_stylebox("normal", "OptionButton", make_button_style("normal"))
	t.set_stylebox("hover", "OptionButton", make_button_style("hover"))
	t.set_stylebox("pressed", "OptionButton", make_button_style("pressed"))
	t.set_stylebox("focus", "OptionButton", make_button_style("hover"))
	t.set_color("font_color", "OptionButton", COLOR_TEXT_BRIGHT)
	t.set_color("font_hover_color", "OptionButton", COLOR_TEXT_GOLD)

	var popup_sb := make_panel_style(COLOR_BG_PANEL_DEEP, COLOR_BORDER_GOLD, 2, 3, 6)
	var popup_hover := make_panel_style(COLOR_BTN_HOVER, COLOR_BORDER_GOLD_HI, 1, 2, 4)
	t.set_stylebox("panel", "PopupMenu", popup_sb)
	t.set_stylebox("hover", "PopupMenu", popup_hover)
	t.set_color("font_color", "PopupMenu", COLOR_TEXT_BRIGHT)
	t.set_color("font_hover_color", "PopupMenu", COLOR_TEXT_GOLD)

	# --- TabContainer / TabBar ---
	var tab_panel := make_panel_style(COLOR_BG_PANEL, COLOR_BORDER_GOLD, 2, 2, 8)
	var tab_sel := make_panel_style(COLOR_BG_TITLEBAR, COLOR_BORDER_GOLD_HI, 2, 2, 6)
	tab_sel.border_width_bottom = 0
	var tab_unsel := make_panel_style(COLOR_BTN_NORMAL, COLOR_BORDER_BRONZE, 1, 2, 6)
	var tab_hov := make_panel_style(COLOR_BTN_HOVER, COLOR_BORDER_GOLD, 1, 2, 6)
	t.set_stylebox("panel", "TabContainer", tab_panel)
	t.set_stylebox("tab_selected", "TabContainer", tab_sel)
	t.set_stylebox("tab_unselected", "TabContainer", tab_unsel)
	t.set_stylebox("tab_hovered", "TabContainer", tab_hov)
	t.set_color("font_selected_color", "TabContainer", COLOR_TEXT_GOLD)
	t.set_color("font_unselected_color", "TabContainer", COLOR_TEXT_DIM)
	t.set_color("font_hovered_color", "TabContainer", COLOR_TEXT_BRIGHT)
	t.set_stylebox("tab_selected", "TabBar", tab_sel)
	t.set_stylebox("tab_unselected", "TabBar", tab_unsel)
	t.set_stylebox("tab_hovered", "TabBar", tab_hov)

	# --- ProgressBar ---
	t.set_stylebox("background", "ProgressBar", make_gauge_bg_style())
	t.set_stylebox("fill", "ProgressBar", make_gauge_fill_style(COLOR_BORDER_GOLD_HI))
	t.set_color("font_color", "ProgressBar", COLOR_TEXT_BRIGHT)

	# --- HSlider / ScrollBars ---
	var slider_bg := make_panel_style(COLOR_BG_INPUT, COLOR_BORDER_BRONZE, 1, 3, 2)
	var slider_fill := make_panel_style(COLOR_BORDER_GOLD, COLOR_BORDER_GOLD_HI, 1, 3, 2)
	t.set_stylebox("slider", "HSlider", slider_bg)
	t.set_stylebox("grabber_area", "HSlider", slider_fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", make_panel_style(COLOR_BORDER_GOLD_HI, COLOR_TEXT_GOLD, 1, 3, 2))

	var scroll_bg := make_panel_style(Color(0.05, 0.045, 0.04, 0.8), COLOR_BORDER_DARK, 1, 2, 1)
	var scroll_grab := make_panel_style(COLOR_BORDER_BRONZE, COLOR_BORDER_GOLD, 1, 2, 2)
	var scroll_grab_hi := make_panel_style(COLOR_BORDER_GOLD, COLOR_BORDER_GOLD_HI, 1, 2, 2)
	for sb_type in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", sb_type, scroll_bg)
		t.set_stylebox("grabber", sb_type, scroll_grab)
		t.set_stylebox("grabber_highlight", sb_type, scroll_grab_hi)
		t.set_stylebox("grabber_pressed", sb_type, scroll_grab_hi)

	# --- TooltipPanel ---
	var tip_sb := make_panel_style(Color(0.045, 0.040, 0.035, 0.96), COLOR_BORDER_GOLD, 2, 3, 8)
	tip_sb.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	tip_sb.shadow_size = 6
	t.set_stylebox("panel", "TooltipPanel", tip_sb)
	t.set_color("font_color", "TooltipLabel", COLOR_TEXT_BRIGHT)

	# --- HSeparator / VSeparator ---
	var sep_sb := StyleBoxFlat.new()
	sep_sb.bg_color = COLOR_BORDER_BRONZE
	sep_sb.content_margin_top = 1
	sep_sb.content_margin_bottom = 1
	t.set_stylebox("separator", "HSeparator", sep_sb)
	t.set_stylebox("separator", "VSeparator", sep_sb)

	return t


static func make_panel_style(
	bg_color: Color = COLOR_BG_PANEL,
	border_color: Color = COLOR_BORDER_GOLD,
	border_w: int = 2,
	corner_r: int = 3,
	pad: int = 8
) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg_color
	sb.border_color = border_color
	sb.border_width_left = border_w
	sb.border_width_top = border_w
	sb.border_width_right = border_w
	sb.border_width_bottom = border_w
	sb.corner_radius_top_left = corner_r
	sb.corner_radius_top_right = corner_r
	sb.corner_radius_bottom_left = corner_r
	sb.corner_radius_bottom_right = corner_r
	sb.content_margin_left = float(pad)
	sb.content_margin_right = float(pad)
	sb.content_margin_top = float(pad)
	sb.content_margin_bottom = float(pad)
	return sb


static func make_ornate_panel_style(pad: int = 10) -> StyleBoxFlat:
	var sb := make_panel_style(COLOR_BG_PANEL, COLOR_BORDER_GOLD, 2, 3, pad)
	sb.border_blend = true
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.68)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0.0, 3.0)
	return sb


static func make_double_border_outer_style(pad: int = 3) -> StyleBoxFlat:
	var sb := make_panel_style(COLOR_BG_PANEL_DEEP, COLOR_BORDER_GOLD, 2, 4, pad)
	sb.shadow_color = Color(0.0, 0.0, 0.0, 0.75)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(0.0, 4.0)
	return sb


static func make_double_border_inner_style(pad: int = 10) -> StyleBoxFlat:
	var sb := make_panel_style(COLOR_BG_PANEL, COLOR_BORDER_BRONZE, 1, 2, pad)
	return sb


static func make_titlebar_style() -> StyleBoxFlat:
	var sb := make_panel_style(COLOR_BG_TITLEBAR, COLOR_BORDER_GOLD, 1, 2, 6)
	sb.border_width_bottom = 2
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 5.0
	sb.content_margin_bottom = 5.0
	return sb


static func make_slot_style(hovered: bool = false, selected: bool = false) -> StyleBoxFlat:
	var bg := COLOR_BG_SLOT_HOVER if (hovered or selected) else COLOR_BG_SLOT
	var border := COLOR_BORDER_GOLD_HI if selected else (COLOR_BORDER_GOLD if hovered else COLOR_BORDER_BRONZE)
	var sb := make_panel_style(bg, border, 2 if selected else 1, 2, 1)
	return sb


static func make_button_style(state: String = "normal") -> StyleBoxFlat:
	match state:
		"hover":
			var sb := make_panel_style(COLOR_BTN_HOVER, COLOR_BORDER_GOLD_HI, 2, 3, 6)
			sb.content_margin_left = 10.0
			sb.content_margin_right = 10.0
			return sb
		"pressed":
			var sb := make_panel_style(COLOR_BTN_PRESSED, COLOR_BORDER_GOLD, 2, 3, 6)
			sb.content_margin_left = 10.0
			sb.content_margin_right = 10.0
			return sb
		"disabled":
			var sb := make_panel_style(COLOR_BTN_DISABLED, COLOR_BORDER_DARK, 1, 3, 6)
			sb.content_margin_left = 10.0
			sb.content_margin_right = 10.0
			return sb
		"accent":
			var sb := make_panel_style(COLOR_BTN_ACCENT, COLOR_BORDER_GOLD_HI, 2, 3, 7)
			sb.content_margin_left = 14.0
			sb.content_margin_right = 14.0
			return sb
		"accent_hover":
			var sb := make_panel_style(COLOR_BTN_ACCENT_HOVER, COLOR_TEXT_GOLD, 2, 3, 7)
			sb.content_margin_left = 14.0
			sb.content_margin_right = 14.0
			return sb
		_:
			var sb := make_panel_style(COLOR_BTN_NORMAL, COLOR_BORDER_GOLD, 1, 3, 6)
			sb.content_margin_left = 10.0
			sb.content_margin_right = 10.0
			return sb


static func apply_accent_button(btn: Button) -> void:
	btn.add_theme_stylebox_override("normal", make_button_style("accent"))
	btn.add_theme_stylebox_override("hover", make_button_style("accent_hover"))
	btn.add_theme_stylebox_override("pressed", make_button_style("pressed"))
	btn.add_theme_stylebox_override("focus", make_button_style("accent_hover"))
	btn.add_theme_color_override("font_color", COLOR_TEXT_GOLD)
	btn.add_theme_color_override("font_hover_color", Color.WHITE)


static func make_gauge_bg_style() -> StyleBoxFlat:
	return make_panel_style(COLOR_BG_INPUT, COLOR_BORDER_BRONZE, 1, 2, 1)


static func make_gauge_fill_style(fill_color: Color) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = fill_color
	sb.corner_radius_top_left = 2
	sb.corner_radius_top_right = 2
	sb.corner_radius_bottom_left = 2
	sb.corner_radius_bottom_right = 2
	return sb


static func build_ornate_frame(inner_pad: int = 12) -> Dictionary:
	## Creates a double-bordered Metin2 panel (`outer` -> `inner` -> `vbox`).
	var outer := PanelContainer.new()
	outer.add_theme_stylebox_override("panel", make_double_border_outer_style(3))

	var inner := PanelContainer.new()
	inner.add_theme_stylebox_override("panel", make_double_border_inner_style(inner_pad))
	outer.add_child(inner)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	inner.add_child(vbox)

	return {"outer": outer, "inner": inner, "vbox": vbox}


static func build_titlebar(title_text: String, on_close: Callable = Callable()) -> PanelContainer:
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", make_titlebar_style())

	var hbox := HBoxContainer.new()
	hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	bar.add_child(hbox)

	var lbl := Label.new()
	lbl.text = title_text
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_color_override("font_color", COLOR_TEXT_GOLD)
	lbl.add_theme_font_size_override("font_size", 15)
	hbox.add_child(lbl)

	if on_close.is_valid():
		var close_btn := Button.new()
		close_btn.text = "X"
		close_btn.custom_minimum_size = Vector2(24, 22)
		close_btn.pressed.connect(on_close)
		hbox.add_child(close_btn)

	return bar


# --- VFS Texture Resolvers with Procedural Fallbacks ---

static func load_vfs_texture(candidates: PackedStringArray, color_key: bool = false, mipmaps: bool = false) -> Texture2D:
	if AssetCache == null:
		return null
	for p in candidates:
		if p.is_empty():
			continue
		if VFS != null and VFS.is_ready and not VFS.file_exists(p):
			continue
		var tex: Texture2D = AssetCache.load_texture(p, color_key, mipmaps)
		if tex != null:
			return tex
	return null


static func find_vfs_texture(
	prefixes: PackedStringArray,
	keywords: PackedStringArray,
	exts: PackedStringArray
) -> Texture2D:
	if VFS == null or not VFS.is_ready or AssetCache == null:
		return null
	for prefix in prefixes:
		for ext in exts:
			var files: PackedStringArray = VFS.list_files(prefix, ext)
			for f in files:
				var low := f.to_lower()
				var matched := keywords.is_empty()
				for kw in keywords:
					if low.contains(kw):
						matched = true
						break
				if matched:
					var tex: Texture2D = AssetCache.load_texture(f, false, false)
					if tex != null:
						return tex
	return null


static func get_login_background() -> Texture2D:
	if _cached_textures.has("login_bg"):
		return _cached_textures["login_bg"]

	var direct := PackedStringArray([
		"d:/ymir work/ui/login/background.tga",
		"d:/ymir work/ui/login/background.jpg",
		"d:/ymir work/ui/login/login_background.tga",
		"d:/ymir work/ui/intro/login/background.tga",
		"d:/ymir work/ui/intro/login/bg_login.tga",
	])
	var tex := load_vfs_texture(direct)
	if tex == null:
		tex = find_vfs_texture(
			PackedStringArray(["d:/ymir work/ui/login", "d:/ymir work/ui/intro", "locale/"]),
			PackedStringArray(["login", "background", "bg"]),
			PackedStringArray(["jpg", "tga", "png", "dds"])
		)
	if tex == null:
		tex = _generate_medieval_backdrop(Color(0.06, 0.05, 0.045), Color(0.32, 0.21, 0.10), Color(0.14, 0.09, 0.06))
	_cached_textures["login_bg"] = tex
	return tex


static func get_select_background() -> Texture2D:
	if _cached_textures.has("select_bg"):
		return _cached_textures["select_bg"]

	var direct := PackedStringArray([
		"d:/ymir work/ui/character_select/background.tga",
		"d:/ymir work/ui/character_select/background.jpg",
		"d:/ymir work/ui/empire_select/background.tga",
		"d:/ymir work/ui/empire_select/background.jpg",
		"d:/ymir work/ui/intro/empire/background/empire_select.jpg",
	])
	var tex := load_vfs_texture(direct)
	if tex == null:
		tex = find_vfs_texture(
			PackedStringArray(["d:/ymir work/ui/character_select", "d:/ymir work/ui/intro/select"]),
			PackedStringArray(["bg", "background", "select"]),
			PackedStringArray(["jpg", "tga", "png", "dds"])
		)
	if tex == null:
		tex = _generate_medieval_backdrop(Color(0.045, 0.045, 0.055), Color(0.24, 0.17, 0.09), Color(0.09, 0.08, 0.10))
	_cached_textures["select_bg"] = tex
	return tex


static func get_loading_background(map_name: String = "") -> Texture2D:
	var cache_key := "loading_bg_" + map_name.to_lower()
	if _cached_textures.has(cache_key):
		return _cached_textures[cache_key]

	var candidates: Array[String] = []
	if VFS != null and VFS.is_ready:
		for prefix in ["d:/ymir work/ui/intro/loading", "d:/ymir work/ui/loading", "scripts/prodomo_loading", "locale/common/ui", "d:/ymir work/ui/interface/intro_design/loading"]:
			for ext in ["jpg", "png", "tga", "dds"]:
				var files: PackedStringArray = VFS.list_files(prefix, ext)
				for f in files:
					var low := f.to_lower()
					if low.contains("loading") and not low.contains("gauge") and not low.contains("bar") and not low.contains("tip"):
						candidates.append(f)

	var tex: Texture2D = null
	if not candidates.is_empty():
		# Deterministic selection based on map name hash so different maps show varied loading art
		var idx: int = absi(map_name.hash()) % candidates.size()
		for step in range(mini(candidates.size(), 8)):
			var pick: String = candidates[(idx + step) % candidates.size()]
			var t: Texture2D = AssetCache.load_texture(pick, false, false)
			if t != null and t.get_width() >= 400 and t.get_height() >= 300:
				tex = t
				break

	if tex == null:
		tex = load_vfs_texture(PackedStringArray([
			"d:/ymir work/ui/interface/intro_design/loading/loading0.png",
			"d:/ymir work/ui/interface/intro_design/loading/loading1.png",
			"d:/ymir work/ui/interface/intro_design/loading/background.jpg",
		]))

	if tex == null:
		tex = _generate_medieval_backdrop(Color(0.04, 0.045, 0.06), Color(0.36, 0.24, 0.11), Color(0.11, 0.09, 0.08))
	_cached_textures[cache_key] = tex
	return tex


static func get_empire_flag(empire_id: int) -> Texture2D:
	var key := "empire_flag_%d" % empire_id
	if _cached_textures.has(key):
		return _cached_textures[key]

	var letter := "a" if empire_id == 1 else ("b" if empire_id == 2 else "c")
	var direct := PackedStringArray(["d:/ymir work/ui/intro/empire/empireflag_%s.sub" % letter])
	match empire_id:
		1:
			direct.append("d:/ymir work/ui/empire_select/shinsoo_flag.tga")
			direct.append("d:/ymir work/ui/intro/empire/background/empire_sinsu.jpg")
		2:
			direct.append("d:/ymir work/ui/intro/empire/background/empire_chunjo.jpg")
		_:
			direct.append("d:/ymir work/ui/empire_select/jinno_flag.tga")
			direct.append("d:/ymir work/ui/intro/empire/background/empire_jinno.jpg")
	var tex := load_vfs_texture(direct)
	if tex == null:
		tex = _generate_empire_crest(empire_id)
	_cached_textures[key] = tex
	return tex


static func get_language_flag(lang: String) -> Texture2D:
	var code := lang.to_lower()
	var key := "lang_flag_" + code
	if _cached_textures.has(key):
		return _cached_textures[key]

	var direct := PackedStringArray([
		"d:/ymir work/ui/intro/login/server_flag_%s.sub" % code,
		"d:/ymir work/ui/intro/login/server_flag_eu.sub",
	])
	var tex := load_vfs_texture(direct)
	if tex == null:
		tex = _generate_lang_flag(code)
	_cached_textures[key] = tex
	return tex


static func get_class_face_icon(race_id: int) -> Texture2D:
	var key := "class_face_%d" % race_id
	if _cached_textures.has(key):
		return _cached_textures[key]

	var icon_name := ""
	match race_id:
		0: icon_name = "icon_warrior_m.tga"
		1: icon_name = "icon_ninja_w.tga"
		2: icon_name = "icon_sura_m.tga"
		3: icon_name = "icon_shaman_w.tga"
		4: icon_name = "icon_warrior_w.tga"
		5: icon_name = "icon_ninja_m.tga"
		6: icon_name = "icon_sura_w.tga"
		7: icon_name = "icon_shaman_m.tga"
		_: icon_name = "icon_warrior_m.tga"

	var job_slugs := PackedStringArray(["warrior", "assassin", "sura", "shaman"])
	var job_slug: String = job_slugs[get_job_for_race(race_id)]
	var direct := PackedStringArray([
		"d:/ymir work/ui/character_select/" + icon_name,
		"d:/ymir work/ui/game/windows/face_%s.sub" % job_slug,
		"d:/ymir work/ui/game/taskbar/char_%s.sub" % job_slug,
	])
	var tex := load_vfs_texture(direct)
	if tex == null:
		tex = _generate_class_badge(get_job_for_race(race_id))
	_cached_textures[key] = tex
	return tex


# --- Procedural Medieval Fallback Generators ---

static func _generate_medieval_backdrop(outer_c: Color, glow_c: Color, mid_c: Color) -> ImageTexture:
	var w := 640
	var h := 360
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var cx := float(w) * 0.5
	var cy := float(h) * 0.42
	for y in range(h):
		var dy := (float(y) - cy) / (float(h) * 0.65)
		var horiz_band := exp(-pow((float(y) / float(h) - 0.62) * 5.0, 2.0)) * 0.25
		for x in range(w):
			var dx := (float(x) - cx) / (float(w) * 0.58)
			var dist := sqrt(dx * dx + dy * dy)
			var glow := clampf(1.0 - dist * 0.95, 0.0, 1.0)
			glow = glow * glow
			var edge := clampf(dist * 0.85, 0.0, 1.0)
			# Subtle diagonal damask/stone shimmer
			var grain := sin(float(x) * 0.09 + float(y) * 0.05) * cos(float(y) * 0.08 - float(x) * 0.04) * 0.025
			var col := mid_c.lerp(outer_c, edge)
			col = col.lerp(glow_c, clampf(glow * 0.72 + horiz_band, 0.0, 1.0))
			col.r = clampf(col.r + grain, 0.0, 1.0)
			col.g = clampf(col.g + grain * 0.85, 0.0, 1.0)
			col.b = clampf(col.b + grain * 0.6, 0.0, 1.0)
			col.a = 1.0
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func _generate_empire_crest(empire_id: int) -> ImageTexture:
	var w := 64
	var h := 44
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var base_c := get_empire_color(empire_id)
	var dark_c := base_c * Color(0.45, 0.45, 0.45, 1.0)
	for y in range(h):
		for x in range(w):
			var border := x < 3 or x >= w - 3 or y < 3 or y >= h - 3
			if border:
				img.set_pixel(x, y, COLOR_BORDER_GOLD_HI)
			else:
				var nx := (float(x) / float(w) - 0.5) * 2.0
				var ny := (float(y) / float(h) - 0.5) * 2.0
				var r := sqrt(nx * nx + ny * ny)
				var c := base_c.lerp(dark_c, clampf(r * 0.75, 0.0, 1.0))
				# Golden diamond emblem in center
				if absf(nx) + absf(ny) < 0.42:
					c = COLOR_TEXT_GOLD if (absf(nx) + absf(ny) > 0.28) else COLOR_BORDER_GOLD
				img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


static func _generate_lang_flag(code: String) -> ImageTexture:
	var w := 24
	var h := 16
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	# Vertical tricolors: ro, it, fr; horizontal: de, es, hu, pl; special: en, pt, tr, cz
	for y in range(h):
		for x in range(w):
			var col := Color(0.3, 0.3, 0.35, 1.0)
			match code:
				"ro":
					col = Color(0.0, 0.17, 0.50) if x < 8 else (Color(0.98, 0.82, 0.09) if x < 16 else Color(0.81, 0.07, 0.15))
				"it":
					col = Color(0.0, 0.57, 0.27) if x < 8 else (Color(0.95, 0.95, 0.95) if x < 16 else Color(0.81, 0.17, 0.21))
				"fr":
					col = Color(0.0, 0.14, 0.58) if x < 8 else (Color(0.95, 0.95, 0.95) if x < 16 else Color(0.93, 0.16, 0.22))
				"de":
					col = Color(0.08, 0.08, 0.08) if y < 5 else (Color(0.86, 0.0, 0.0) if y < 11 else Color(1.0, 0.80, 0.0))
				"es":
					col = Color(0.67, 0.08, 0.11) if (y < 4 or y >= 12) else Color(0.95, 0.75, 0.0)
				"hu":
					col = Color(0.80, 0.16, 0.24) if y < 5 else (Color(0.95, 0.95, 0.95) if y < 11 else Color(0.26, 0.43, 0.30))
				"pl":
					col = Color(0.95, 0.95, 0.95) if y < 8 else Color(0.86, 0.08, 0.24)
				"pt":
					col = Color(0.0, 0.40, 0.0) if x < 10 else Color(0.85, 0.05, 0.05)
				"tr":
					var d := Vector2(float(x) - 9.0, float(y) - 8.0).length()
					col = Color(0.95, 0.95, 0.95) if (d < 4.2 and Vector2(float(x) - 10.6, float(y) - 8.0).length() > 3.2) else Color(0.89, 0.04, 0.09)
				"cz":
					if x < 10 and absf(float(y) - 8.0) <= float(x) * 0.8:
						col = Color(0.07, 0.27, 0.49)
					else:
						col = Color(0.95, 0.95, 0.95) if y < 8 else Color(0.84, 0.08, 0.11)
				"en":
					if absf(float(x) - 12.0) < 2.2 or absf(float(y) - 8.0) < 2.2:
						col = Color(0.80, 0.08, 0.17)
					elif absf(float(x) - 12.0) < 3.4 or absf(float(y) - 8.0) < 3.4:
						col = Color(0.95, 0.95, 0.95)
					else:
						col = Color(0.0, 0.14, 0.49)
			if x == 0 or y == 0 or x == w - 1 or y == h - 1:
				col = col.lerp(COLOR_BORDER_GOLD, 0.55)
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


static func _generate_class_badge(job: int) -> ImageTexture:
	var w := 40
	var h := 40
	var img := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var accent := Color(0.85, 0.35, 0.22)
	match job:
		0: accent = Color(0.85, 0.30, 0.20) # Warrior crimson-steel
		1: accent = Color(0.28, 0.72, 0.48) # Assassin emerald
		2: accent = Color(0.58, 0.32, 0.84) # Sura shadow-violet
		3: accent = Color(0.90, 0.70, 0.25) # Shaman solar gold
	for y in range(h):
		for x in range(w):
			var nx := (float(x) / float(w) - 0.5) * 2.0
			var ny := (float(y) / float(h) - 0.5) * 2.0
			var d := sqrt(nx * nx + ny * ny)
			if d > 0.96:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
			elif d > 0.84:
				img.set_pixel(x, y, COLOR_BORDER_GOLD_HI)
			else:
				var c := accent.lerp(Color(0.08, 0.07, 0.06, 1.0), clampf(d * 0.85, 0.0, 1.0))
				if absf(nx) < 0.14 or absf(ny) < 0.14:
					c = c.lerp(COLOR_TEXT_GOLD, 0.35)
				img.set_pixel(x, y, c)
	return ImageTexture.create_from_image(img)


# --- Metin2 Race, Empire & MSM Model Metadata ---

static func get_job_for_race(race_id: int) -> int:
	match race_id:
		0, 4: return 0
		1, 5: return 1
		2, 6: return 2
		3, 7: return 3
	return 0


static func get_empire_name(empire_id: int) -> String:
	match empire_id:
		1: return "Shinsoo"
		2: return "Chunjo"
		3: return "Jinno"
	return "Jinno"


static func get_empire_color(empire_id: int) -> Color:
	match empire_id:
		1: return COLOR_EMPIRE_SHINSOO
		2: return COLOR_EMPIRE_CHUNJO
		3: return COLOR_EMPIRE_JINNO
	return COLOR_EMPIRE_JINNO


static func get_race_name(race_id: int) -> String:
	match race_id:
		0: return "Warrior (M)"
		1: return "Assassin (F)"
		2: return "Sura (M)"
		3: return "Shaman (F)"
		4: return "Warrior (F)"
		5: return "Assassin (M)"
		6: return "Sura (F)"
		7: return "Shaman (M)"
	return "Warrior (M)"


static func get_race_class_name(race_id: int) -> String:
	match get_job_for_race(race_id):
		0: return "Warrior"
		1: return "Assassin"
		2: return "Sura"
		3: return "Shaman"
	return "Warrior"


static func get_race_id_from_job_gender(job: int, is_female: bool) -> int:
	match job:
		0: return 4 if is_female else 0 # Warrior M=0, F=4
		1: return 1 if is_female else 5 # Assassin F=1, M=5
		2: return 6 if is_female else 2 # Sura M=2, F=6
		3: return 3 if is_female else 7 # Shaman F=3, M=7
	return 0


static func get_race_base_stats(race_id: int) -> Dictionary:
	match get_job_for_race(race_id):
		0:
			return {
				"vit": 4, "int": 3, "str": 6, "dex": 3,
				"desc": "Master of heavy armor, two-handed blades, and relentless melee power. Excels in Body Force (Aura of the Sword) or Mental Combat (Strong Body).",
			}
		1:
			return {
				"vit": 4, "int": 3, "str": 4, "dex": 6,
				"desc": "Swift shadow striker specializing in dual daggers, stealth ambushes, poison, and long-range archery.",
			}
		2:
			return {
				"vit": 3, "int": 5, "str": 5, "dex": 3,
				"desc": "Cursed demon-arm swordsman channeling dark enchantments, Enchanted Blade life-steal, and devastating Black Magic.",
			}
		3:
			return {
				"vit": 4, "int": 6, "str": 3, "dex": 3,
				"desc": "Mystic channeler of Dragon Fire and Lightning, commanding critical buffs, healing blessings, and radiant spells.",
			}
	return {"vit": 4, "int": 3, "str": 6, "dex": 3, "desc": ""}


static func get_race_model_info(race_id: int, shape: int = 0) -> Dictionary:
	## Resolves the authentic PC .gr2 model, wait.gr2 motion, and skin overrides
	## for any of the 8 playable races (0..7) and shape style (0/1 or armor shape_index).
	var msm_name := ""
	var folder := ""
	var base_fallback := ""
	match race_id:
		0:
			msm_name = "warrior_m.msm"
			folder = "d:/ymir work/pc/warrior/"
			base_fallback = "warrior_novice.gr2"
		1:
			msm_name = "assassin_w.msm"
			folder = "d:/ymir work/pc/assassin/"
			base_fallback = "assassin_novice.gr2"
		2:
			msm_name = "sura_m.msm"
			folder = "d:/ymir work/pc/sura/"
			base_fallback = "sura_novice.gr2"
		3:
			msm_name = "shaman_w.msm"
			folder = "d:/ymir work/pc/shaman/"
			base_fallback = "shaman_novice.gr2"
		4:
			msm_name = "warrior_w.msm"
			folder = "d:/ymir work/pc2/warrior/"
			base_fallback = "warrior_novice.gr2"
		5:
			msm_name = "assassin_m.msm"
			folder = "d:/ymir work/pc2/assassin/"
			base_fallback = "assassin_novice.gr2"
		6:
			msm_name = "sura_w.msm"
			folder = "d:/ymir work/pc2/sura/"
			base_fallback = "sura_novice.gr2"
		7:
			msm_name = "shaman_m.msm"
			folder = "d:/ymir work/pc2/shaman/"
			base_fallback = "shaman_novice.gr2"
		_:
			msm_name = "warrior_m.msm"
			folder = "d:/ymir work/pc/warrior/"
			base_fallback = "warrior_novice.gr2"

	var msm := _load_msm_info(msm_name, folder)
	var model_path: String = str(msm.get("base_model", folder + base_fallback))
	var skin_overrides: Dictionary = {}
	var shapes: Dictionary = msm.get("shapes", {})
	if shapes.has(shape):
		var sh: Dictionary = shapes[shape]
		if not str(sh.get("model", "")).is_empty():
			model_path = str(sh["model"])
		skin_overrides = sh.get("skins", {}).duplicate()
	elif shape == 1 and shapes.has(1):
		var sh1: Dictionary = shapes[1]
		if not str(sh1.get("model", "")).is_empty():
			model_path = str(sh1["model"])
		skin_overrides = sh1.get("skins", {}).duplicate()

	if VFS != null and VFS.is_ready and not VFS.file_exists(model_path):
		var fallbacks := PackedStringArray([
			folder + base_fallback,
			folder + base_fallback.replace("novice", "4-1"),
			folder + "warrior_novice.gr2",
		])
		for fb in fallbacks:
			if VFS.file_exists(fb):
				model_path = fb
				break

	var wait_anim := folder + "general/wait.gr2"
	if VFS != null and VFS.is_ready and not VFS.file_exists(wait_anim):
		wait_anim = folder + "intro/wait.gr2"

	return {
		"model_path": model_path,
		"wait_anim": wait_anim,
		"skin_overrides": skin_overrides,
		"folder": folder,
	}


static func _load_msm_info(msm_name: String, default_folder: String) -> Dictionary:
	if _msm_cache.has(msm_name):
		return _msm_cache[msm_name]

	var res := {"base_model": default_folder, "shapes": {}}
	if VFS == null or not VFS.is_ready:
		return res

	var loader := TextFileLoader.load_from_vfs(msm_name)
	if loader == null:
		loader = TextFileLoader.load_from_vfs("root/" + msm_name)
	if loader == null:
		_msm_cache[msm_name] = res
		return res

	var base_model := loader.root.get_string("basemodelfilename", "").replace("\\", "/")
	if not base_model.is_empty():
		res["base_model"] = base_model if base_model.contains(":") else (default_folder + base_model)

	var shape_group := loader.root.get_child("shapedata")
	if shape_group != null:
		var path_name := shape_group.get_string("pathname", default_folder).replace("\\", "/")
		if not path_name.is_empty() and not path_name.ends_with("/"):
			path_name += "/"
		var shapes: Dictionary = {}
		for child in shape_group.children:
			var idx := child.get_int("shapeindex", -1)
			if idx < 0:
				continue
			var m_file := child.get_string("model", "").replace("\\", "/")
			if not m_file.is_empty() and not m_file.contains(":"):
				m_file = path_name + m_file
			var skins: Dictionary = {}
			var src_s := child.get_string("sourceskin", "").replace("\\", "/").get_file().to_lower()
			var dst_s := child.get_string("targetskin", "").replace("\\", "/")
			if not src_s.is_empty() and not dst_s.is_empty():
				skins[src_s] = dst_s if dst_s.contains(":") else (path_name + dst_s)
			var src_s2 := child.get_string("sourceskin2", "").replace("\\", "/").get_file().to_lower()
			var dst_s2 := child.get_string("targetskin2", "").replace("\\", "/")
			if not src_s2.is_empty() and not dst_s2.is_empty():
				skins[src_s2] = dst_s2 if dst_s2.contains(":") else (path_name + dst_s2)
			shapes[idx] = {"model": m_file, "skins": skins}
		res["shapes"] = shapes

	_msm_cache[msm_name] = res
	return res
