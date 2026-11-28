class_name AffectShowerUI
extends Control
## Authentic Metin2 Prodomo 5.3 Top-Left Affect / Buff Shower (anchored at 10, 10).
## Renders 32x32 dark bronze-framed icons (Set Bonus, clickable Multi-Farm Block, Skill Buffs, Potions)
## with the authentic Metin2 dark-translucent hover tooltip panel (matching 0817_194403 & 0817_194405).

const ICON_SIZE := 32
const MULTIFARM_AFFECT_ID := 99001
const SET_BONUS_AFFECT_ID := 99002

var _flow: HFlowContainer = null
var _tooltip_panel: PanelContainer = null
var _tooltip_vbox: VBoxContainer = null
var _hovered_entry: Dictionary = {}
var _hovered_slot: Control = null
var _refresh_timer: float = 0.0


func _ready() -> void:
	name = "AffectShowerUI"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_LEFT)
	offset_left = 10.0
	offset_top = 10.0
	offset_right = 460.0
	offset_bottom = 260.0

	_build_ui()
	_connect_signals()
	rebuild_affects()


func _connect_signals() -> void:
	if PlayerState and not PlayerState.affects_changed.is_connected(rebuild_affects):
		PlayerState.affects_changed.connect(rebuild_affects)
	if ProdomoSystems and not ProdomoSystems.multifarm_changed.is_connected(_on_multifarm_changed):
		ProdomoSystems.multifarm_changed.connect(_on_multifarm_changed)


func _on_multifarm_changed(_active: bool) -> void:
	rebuild_affects()


func _process(delta: float) -> void:
	_refresh_timer += delta
	if _refresh_timer >= 0.5:
		_refresh_timer = 0.0
		if _tooltip_panel and _tooltip_panel.visible and not _hovered_entry.is_empty():
			_populate_tooltip(_hovered_entry)


func _build_ui() -> void:
	_flow = HFlowContainer.new()
	_flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flow.position = Vector2.ZERO
	_flow.custom_minimum_size = Vector2(420, 36)
	_flow.add_theme_constant_override("h_separation", 4)
	_flow.add_theme_constant_override("v_separation", 4)
	add_child(_flow)

	# Authentic dark translucent Metin2 tooltip panel (matches 0817_194403.jpg & 0817_194405.jpg)
	_tooltip_panel = PanelContainer.new()
	_tooltip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip_panel.visible = false
	_tooltip_panel.z_index = 20
	var tip_style := StyleBoxFlat.new()
	tip_style.bg_color = Color(0.08, 0.09, 0.11, 0.86)
	tip_style.border_color = Color(0.58, 0.56, 0.52, 0.92)
	tip_style.set_border_width_all(2)
	tip_style.set_corner_radius_all(2)
	tip_style.content_margin_left = 12
	tip_style.content_margin_right = 12
	tip_style.content_margin_top = 8
	tip_style.content_margin_bottom = 10
	_tooltip_panel.add_theme_stylebox_override("panel", tip_style)
	add_child(_tooltip_panel)

	_tooltip_vbox = VBoxContainer.new()
	_tooltip_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip_vbox.add_theme_constant_override("separation", 3)
	_tooltip_panel.add_child(_tooltip_vbox)


func rebuild_affects() -> void:
	if _flow == null:
		return
	for ch in _flow.get_children():
		ch.queue_free()

	var entries: Array[Dictionary] = _collect_display_affects()
	for entry in entries:
		var slot := _AffectSlotControl.new()
		slot.setup(entry)
		slot.hovered.connect(_on_slot_hovered)
		slot.unhovered.connect(_on_slot_unhovered)
		slot.clicked.connect(_on_slot_clicked)
		_flow.add_child(slot)

	if _hovered_slot == null or not is_instance_valid(_hovered_slot):
		if _tooltip_panel:
			_tooltip_panel.visible = false


func _collect_display_affects() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var has_multifarm := false
	var has_set_bonus := false

	if PlayerState:
		for raw_aff in PlayerState.affects:
			if not (raw_aff is Dictionary):
				continue
			var aff: Dictionary = raw_aff
			var title: String = str(aff.get("title", ""))
			var icon_key: String = str(aff.get("icon_key", ""))
			if title.to_lower().contains("multi") or icon_key.to_lower().contains("multifarm"):
				has_multifarm = true
			if title.to_lower().contains("set bonus") or icon_key.to_lower().contains("set_bonus"):
				has_set_bonus = true
			result.append(aff)

	# Ensure Multi-Farm Block toggle icon is always accessible at top-left
	if not has_multifarm:
		var mf_on: bool = ProdomoSystems.multifarm_active if ProdomoSystems else true
		var pname: String = PlayerState.player_name if PlayerState else "Player"
		result.push_front({
			"type": MULTIFARM_AFFECT_ID,
			"title": "Multi Farm Block",
			"desc": "Click to activate/deactivate.\nStatus: %s\nCharacter: %s" % [
				"ACTIVE (Drops Enabled)" if mf_on else "DISABLED (Drops Blocked)",
				pname,
			],
			"icon_key": "multifarm",
			"clickable": true,
			"active": mf_on,
			"badge": "MF",
			"accent": Color(0.28, 0.85, 0.45) if mf_on else Color(0.85, 0.28, 0.28),
			"expire_time": 0.0,
		})

	# Ensure iconic Prodomo Set Bonus badge is shown (matching 0817_194403.jpg)
	if not has_set_bonus:
		result.push_front({
			"type": SET_BONUS_AFFECT_ID,
			"title": "Set Bonus",
			"desc": "Items active for Set Bonus:\nBracelet\nShield\n\nBonus:\nMax HP +3000",
			"icon_key": "set_bonus",
			"clickable": false,
			"active": true,
			"badge": "SET",
			"accent": Color(0.92, 0.76, 0.34),
			"expire_time": 0.0,
		})

	return result


func _on_slot_hovered(slot: Control, entry: Dictionary) -> void:
	_hovered_slot = slot
	_hovered_entry = entry
	_populate_tooltip(entry)
	_tooltip_panel.visible = true
	var slot_bottom: float = slot.position.y + slot.size.y + 8.0
	var tip_x: float = clampf(slot.position.x, 0.0, 260.0)
	_tooltip_panel.position = Vector2(tip_x, maxf(44.0, slot_bottom))


func _on_slot_unhovered(slot: Control) -> void:
	if _hovered_slot == slot:
		_hovered_slot = null
		_hovered_entry = {}
		if _tooltip_panel:
			_tooltip_panel.visible = false


func _on_slot_clicked(entry: Dictionary) -> void:
	var icon_key: String = str(entry.get("icon_key", "")).to_lower()
	var title: String = str(entry.get("title", "")).to_lower()
	var aff_type: int = int(entry.get("type", 0))
	if aff_type == MULTIFARM_AFFECT_ID or icon_key.contains("multifarm") or title.contains("multi"):
		if ProdomoSystems:
			ProdomoSystems.toggle_multifarm()


func _populate_tooltip(entry: Dictionary) -> void:
	for ch in _tooltip_vbox.get_children():
		ch.queue_free()

	var title_txt: String = str(entry.get("title", "Active Effect"))
	var desc_txt: String = str(entry.get("desc", ""))
	var apply_on: int = int(entry.get("apply_on", 0))
	var value: int = int(entry.get("value", 0))
	var expire_time: float = float(entry.get("expire_time", 0.0))

	var title_lbl := Label.new()
	title_lbl.text = title_txt
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_font_size_override("font_size", 13)
	title_lbl.add_theme_color_override("font_color", Color(0.98, 0.88, 0.56))
	title_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	title_lbl.add_theme_constant_override("outline_size", 2)
	_tooltip_vbox.add_child(title_lbl)

	var div := HSeparator.new()
	div.modulate = Color(0.65, 0.62, 0.55, 0.55)
	_tooltip_vbox.add_child(div)

	if not desc_txt.is_empty():
		var desc_lbl := Label.new()
		desc_lbl.text = desc_txt
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.custom_minimum_size = Vector2(215, 0)
		desc_lbl.add_theme_font_size_override("font_size", 11)
		desc_lbl.add_theme_color_override("font_color", Color(0.88, 0.90, 0.92))
		_tooltip_vbox.add_child(desc_lbl)

	if apply_on > 0 and value != 0:
		var bname: String = ItemDB.get_apply_name(apply_on) if ItemDB else ("Bonus #%d" % apply_on)
		var bonus_lbl := Label.new()
		bonus_lbl.text = "%s +%d" % [bname, value]
		bonus_lbl.add_theme_font_size_override("font_size", 11)
		bonus_lbl.add_theme_color_override("font_color", Color(0.55, 0.95, 0.62))
		_tooltip_vbox.add_child(bonus_lbl)

	if expire_time > 0.0:
		var now_s: float = Time.get_ticks_msec() * 0.001
		var rem: float = maxf(0.0, expire_time - now_s)
		if rem > 0.0:
			var mins: int = int(rem) / 60
			var secs: int = int(rem) % 60
			var time_lbl := Label.new()
			time_lbl.text = "Remaining: %02d:%02d" % [mins, secs]
			time_lbl.add_theme_font_size_override("font_size", 11)
			time_lbl.add_theme_color_override("font_color", Color(0.76, 0.86, 1.0))
			_tooltip_vbox.add_child(time_lbl)

	var icon_key: String = str(entry.get("icon_key", "")).to_lower()
	if bool(entry.get("clickable", false)) or icon_key.contains("multifarm"):
		var hint_lbl := Label.new()
		hint_lbl.text = "[Left-Click to Toggle]"
		hint_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint_lbl.add_theme_font_size_override("font_size", 10)
		hint_lbl.add_theme_color_override("font_color", Color(1.0, 0.82, 0.42))
		_tooltip_vbox.add_child(hint_lbl)


## Inner class: 32x32 dark bronze-framed Affect Slot
class _AffectSlotControl extends Control:
	signal hovered(slot: Control, entry: Dictionary)
	signal unhovered(slot: Control)
	signal clicked(entry: Dictionary)

	var _entry: Dictionary = {}
	var _is_hovered: bool = false

	func setup(entry: Dictionary) -> void:
		_entry = entry
		custom_minimum_size = Vector2(ICON_SIZE, ICON_SIZE)
		mouse_filter = Control.MOUSE_FILTER_STOP

		var is_active: bool = bool(entry.get("active", true))
		var icon_key: String = str(entry.get("icon_key", ""))
		var title: String = str(entry.get("title", ""))
		var aff_type: int = int(entry.get("type", 0))

		# Dark ornate frame
		var bg := Panel.new()
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0.10, 0.09, 0.08, 0.94) if is_active else Color(0.16, 0.07, 0.07, 0.90)
		st.border_color = Color(0.68, 0.56, 0.34, 1.0) if is_active else Color(0.55, 0.25, 0.25, 0.95)
		st.set_border_width_all(2)
		st.set_corner_radius_all(3)
		bg.add_theme_stylebox_override("panel", st)
		add_child(bg)

		var tex: Texture2D = _resolve_affect_texture(icon_key, aff_type)
		if tex != null:
			var tr := TextureRect.new()
			tr.set_anchors_preset(Control.PRESET_FULL_RECT)
			tr.offset_left = 2
			tr.offset_top = 2
			tr.offset_right = -2
			tr.offset_bottom = -2
			tr.texture = tex
			tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
			if not is_active:
				tr.modulate = Color(0.6, 0.4, 0.4, 0.85)
			add_child(tr)
		else:
			var accent: Color = entry.get("accent", Color(0.86, 0.74, 0.38)) as Color
			var inner := ColorRect.new()
			inner.set_anchors_preset(Control.PRESET_FULL_RECT)
			inner.offset_left = 3
			inner.offset_top = 3
			inner.offset_right = -3
			inner.offset_bottom = -3
			inner.color = Color(accent.r * 0.35, accent.g * 0.35, accent.b * 0.35, 0.95)
			inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(inner)

			var badge_txt: String = str(entry.get("badge", ""))
			if badge_txt.is_empty():
				badge_txt = title.left(3).to_upper() if not title.is_empty() else "BUF"
			var lbl := Label.new()
			lbl.text = badge_txt
			lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			lbl.add_theme_font_size_override("font_size", 9)
			lbl.add_theme_color_override("font_color", accent)
			lbl.add_theme_color_override("font_outline_color", Color.BLACK)
			lbl.add_theme_constant_override("outline_size", 2)
			lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			add_child(lbl)

		mouse_entered.connect(func() -> void:
			_is_hovered = true
			queue_redraw()
			hovered.emit(self, _entry)
		)
		mouse_exited.connect(func() -> void:
			_is_hovered = false
			queue_redraw()
			unhovered.emit(self)
		)

	func _resolve_affect_texture(icon_key: String, aff_type: int) -> Texture2D:
		if not AssetCache:
			return null
		if not icon_key.is_empty():
			if icon_key.contains("/") or icon_key.ends_with(".sub") or icon_key.ends_with(".tga") or icon_key.ends_with(".dds") or icon_key.ends_with(".png"):
				var direct := AssetCache.load_texture(icon_key, false, false)
				if direct != null:
					return direct
			var known_paths: Dictionary = {
				"set_bonus": "d:/ymir work/ui/skill/common/affect/sungma_buff.sub",
				"multifarm": "d:/ymir work/ui/skill/common/affect/auto_drop.sub",
				"aura": "d:/ymir work/ui/skill/warrior/geomgyeong_01.sub",
				"berserk": "d:/ymir work/ui/skill/warrior/jeongwi_01.sub",
				"strong_body": "d:/ymir work/ui/skill/warrior/cheongeun_01.sub",
				"potion_hp": "icon/item/27003.tga",
				"potion_sp": "icon/item/27006.tga",
				"potion_spd": "icon/item/27105.tga",
			}
			var lk := icon_key.to_lower()
			if known_paths.has(lk):
				var t := AssetCache.load_texture(str(known_paths[lk]), false, false)
				if t != null:
					return t
		# Try skill icon if aff_type corresponds to a class skill (1..111)
		if aff_type > 0 and aff_type <= 111 and SkillDB:
			var stex := SkillDB.get_skill_icon(aff_type, 1)
			if stex != null:
				return stex
		return null

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton:
			var mb := event as InputEventMouseButton
			if mb.pressed and mb.button_index == MOUSE_BUTTON_LEFT:
				clicked.emit(_entry)
				accept_event()

	func _draw() -> void:
		if _is_hovered:
			draw_rect(Rect2(Vector2(1, 1), size - Vector2(2, 2)), Color(1.0, 0.88, 0.45, 0.9), false, 1.5)
