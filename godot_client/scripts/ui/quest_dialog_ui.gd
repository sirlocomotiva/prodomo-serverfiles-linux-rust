class_name QuestDialogUI
extends PanelContainer
## Authentic Metin2 Prodomo 5.3 Quest & NPC Script Dialog (HEADER_GC_SCRIPT -> HEADER_CG_SCRIPT_ANSWER).
## Parses real Metin2 Lua quest script commands ([ENTER], [COLOR r;g;b], [TITLE ...],
## [QUESTION ...], [SELECT ...], [NEXT], [WAIT], [DONE], [INPUT], [CLEAR], [DELAY ...])
## and sends real CG_SCRIPT_ANSWER / CG_QUEST_INPUT_STRING packets to the server.

signal dialog_closed()

const CANCEL_ANSWER := 254

var _title_label: Label = null
var _body_rtl: RichTextLabel = null
var _choices_box: VBoxContainer = null
var _input_row: HBoxContainer = null
var _input_edit: LineEdit = null
var _footer_row: HBoxContainer = null
var _ok_btn: Button = null
var _close_btn: Button = null

var _awaiting_input: bool = false
var _has_choices: bool = false
var _is_done_only: bool = false
var _accumulated_bbcode: String = ""


func _ready() -> void:
	name = "QuestDialogUI"
	visible = false
	custom_minimum_size = Vector2(460, 320)
	set_anchors_preset(Control.PRESET_CENTER)
	offset_left = -230.0
	offset_right = 230.0
	offset_top = -175.0
	offset_bottom = 175.0
	mouse_filter = Control.MOUSE_FILTER_STOP

	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.08, 0.065, 0.05, 0.96)
	bg.border_color = Color(0.78, 0.62, 0.30, 0.98)
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(6)
	bg.set_content_margin_all(14)
	bg.shadow_color = Color(0.0, 0.0, 0.0, 0.65)
	bg.shadow_size = 10
	add_theme_stylebox_override("panel", bg)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 10)
	add_child(vbox)

	# Ornate Header Bar
	var hdr := HBoxContainer.new()
	hdr.add_theme_constant_override("separation", 8)
	vbox.add_child(hdr)

	_title_label = Label.new()
	_title_label.text = "Quest"
	_title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_title_label.add_theme_font_size_override("font_size", 15)
	_title_label.add_theme_color_override("font_color", Color(1.0, 0.86, 0.45))
	hdr.add_child(_title_label)

	_close_btn = Button.new()
	_close_btn.text = "X"
	_close_btn.custom_minimum_size = Vector2(26, 24)
	_close_btn.focus_mode = Control.FOCUS_NONE
	_close_btn.pressed.connect(_on_cancel_pressed)
	hdr.add_child(_close_btn)

	var sep := HSeparator.new()
	vbox.add_child(sep)

	# Scrollable RichText body
	var body_panel := PanelContainer.new()
	body_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var inner_sb := StyleBoxFlat.new()
	inner_sb.bg_color = Color(0.04, 0.035, 0.03, 0.85)
	inner_sb.border_color = Color(0.36, 0.28, 0.16, 0.75)
	inner_sb.set_border_width_all(1)
	inner_sb.set_corner_radius_all(3)
	inner_sb.set_content_margin_all(10)
	body_panel.add_theme_stylebox_override("panel", inner_sb)
	vbox.add_child(body_panel)

	_body_rtl = RichTextLabel.new()
	_body_rtl.bbcode_enabled = true
	_body_rtl.scroll_following = false
	_body_rtl.fit_content = false
	_body_rtl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_body_rtl.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_body_rtl.add_theme_font_size_override("normal_font_size", 13)
	_body_rtl.add_theme_color_override("default_color", Color(0.95, 0.91, 0.82))
	body_panel.add_child(_body_rtl)

	# Dynamic quest choice buttons
	_choices_box = VBoxContainer.new()
	_choices_box.add_theme_constant_override("separation", 5)
	vbox.add_child(_choices_box)

	# Optional quest text input row ([INPUT])
	_input_row = HBoxContainer.new()
	_input_row.add_theme_constant_override("separation", 6)
	_input_row.visible = false
	vbox.add_child(_input_row)

	_input_edit = LineEdit.new()
	_input_edit.placeholder_text = "Enter response..."
	_input_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_input_edit.text_submitted.connect(func(_t: String) -> void: _on_submit_input())
	_input_row.add_child(_input_edit)

	var send_btn := Button.new()
	send_btn.text = "Confirm"
	send_btn.custom_minimum_size = Vector2(88, 28)
	send_btn.pressed.connect(_on_submit_input)
	_input_row.add_child(send_btn)

	# Footer OK / Continue / Close bar
	_footer_row = HBoxContainer.new()
	_footer_row.alignment = BoxContainer.ALIGNMENT_CENTER
	_footer_row.add_theme_constant_override("separation", 12)
	vbox.add_child(_footer_row)

	_ok_btn = Button.new()
	_ok_btn.text = "Continue"
	_ok_btn.custom_minimum_size = Vector2(120, 30)
	_ok_btn.focus_mode = Control.FOCUS_NONE
	_ok_btn.pressed.connect(_on_ok_pressed)
	_footer_row.add_child(_ok_btn)

	var nc := get_node_or_null("/root/NetClient")
	if nc != null and nc.has_signal(&"quest_script_received"):
		if not nc.is_connected(&"quest_script_received", open_script):
			nc.connect(&"quest_script_received", open_script)


func open_script(skin: int, raw_script: String) -> void:
	## Parse and render an incoming Metin2 HEADER_GC_SCRIPT payload.
	var parsed := parse_metin2_script(raw_script)
	var qbuttons: Array = parsed.get("quest_buttons", [])
	if not qbuttons.is_empty():
		var ps := get_node_or_null("/root/PlayerState")
		if ps != null:
			var existing: Array = ps.get("quests")
			for qb in qbuttons:
				var qidx: int = int(qb.get("idx", 0))
				var qname: String = str(qb.get("name", "Quest"))
				var found := false
				for e in existing:
					if e is Dictionary and int(e.get("idx", -1)) == qidx:
						e["title"] = qname
						found = true
						break
				if not found:
					existing.append({"idx": qidx, "title": qname, "status": "Active", "desc": "Click to open quest letter #%d" % qidx})
	# QUEST_SKIN_NOWINDOW (0) or pure [QUESTBUTTON ...] registration sends never open a modal popup
	var body_chunk := str(parsed["bbcode"])
	var choices: Array = parsed["choices"]
	var has_input: bool = bool(parsed["has_input"])
	if (skin == 0 or not qbuttons.is_empty()) and body_chunk.is_empty() and choices.is_empty() and not has_input:
		return
	if skin == 0 and raw_script.strip_edges().is_empty():
		close_dialog(false)
		return

	if bool(parsed["clear"]) or not visible:
		_accumulated_bbcode = ""
	if not str(parsed["title"]).is_empty():
		_title_label.text = str(parsed["title"])
	elif _title_label.text.is_empty():
		_title_label.text = "Quest"

	if not body_chunk.is_empty():
		if not _accumulated_bbcode.is_empty():
			_accumulated_bbcode += "\n"
		_accumulated_bbcode += body_chunk
	_body_rtl.text = _accumulated_bbcode

	# Rebuild choice buttons
	for child in _choices_box.get_children():
		child.queue_free()

	_has_choices = not choices.is_empty()
	_awaiting_input = has_input
	_is_done_only = bool(parsed["is_done"]) and not _has_choices and not _awaiting_input and not bool(parsed["has_next"])

	for i in range(choices.size()):
		var choice_idx: int = i + 1
		var btn := Button.new()
		btn.text = "%d. %s" % [choice_idx, str(choices[i])]
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 28)
		btn.focus_mode = Control.FOCUS_NONE
		btn.add_theme_font_size_override("font_size", 13)
		btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.68))
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.16, 0.12, 0.08, 0.95)
		sb.border_color = Color(0.68, 0.52, 0.24, 0.9)
		sb.set_border_width_all(1)
		sb.set_corner_radius_all(3)
		sb.set_content_margin_all(5)
		var hov := sb.duplicate() as StyleBoxFlat
		hov.bg_color = Color(0.28, 0.21, 0.12, 1.0)
		hov.border_color = Color(1.0, 0.84, 0.42, 1.0)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", hov)
		btn.add_theme_stylebox_override("pressed", hov)
		btn.pressed.connect(func() -> void: _on_choice_selected(choice_idx))
		_choices_box.add_child(btn)

	_input_row.visible = _awaiting_input
	if _awaiting_input:
		_input_edit.text = ""
		_input_edit.grab_focus()

	_footer_row.visible = not _has_choices and not _awaiting_input
	_ok_btn.text = "Close" if _is_done_only else "Continue"

	visible = true
	move_to_front()


func close_dialog(send_cancel: bool = false) -> void:
	if not visible:
		return
	visible = false
	_accumulated_bbcode = ""
	var nc := get_node_or_null("/root/NetClient")
	if send_cancel and not _is_done_only and nc != null:
		nc.call(&"send_script_answer", CANCEL_ANSWER)
	dialog_closed.emit()


func _on_choice_selected(choice_idx: int) -> void:
	visible = false
	_accumulated_bbcode = ""
	var nc := get_node_or_null("/root/NetClient")
	if nc != null:
		nc.call(&"send_script_answer", choice_idx)


func _on_ok_pressed() -> void:
	var done_only := _is_done_only
	visible = false
	_accumulated_bbcode = ""
	var nc := get_node_or_null("/root/NetClient")
	if not done_only and nc != null:
		nc.call(&"send_script_answer", 0)
	dialog_closed.emit()


func _on_cancel_pressed() -> void:
	close_dialog(true)


func _on_submit_input() -> void:
	var txt := _input_edit.text.strip_edges()
	visible = false
	_accumulated_bbcode = ""
	var nc := get_node_or_null("/root/NetClient")
	if nc != null:
		nc.call(&"send_quest_input_string", txt)

static func parse_metin2_script(raw: String) -> Dictionary:
	## Parses Metin2 quest script markup tokens into clean BBCode + choice list + control flags.
	var title := ""
	var choices: Array[String] = []
	var has_next := false
	var quest_buttons: Array[Dictionary] = []
	var is_done := false
	var has_input := false
	var clear_flag := false
	var color_open := false
	var out := ""
	var i := 0
	var n := raw.length()

	while i < n:
		if raw[i] == "[":
			var close_idx := raw.find("]", i + 1)
			if close_idx != -1:
				var token := raw.substr(i + 1, close_idx - i - 1).strip_edges()
				var upper := token.to_upper()
				if upper == "ENTER":
					out += "\n"
				elif upper == "CLEAR":
					clear_flag = true
				elif upper == "NEXT" or upper == "WAIT":
					has_next = true
				elif upper == "DONE":
					is_done = true
				elif upper == "INPUT":
					has_input = true
				elif upper.begins_with("COLOR "):
					if color_open:
						out += "[/color]"
					var rgb := token.substr(6).strip_edges().split(";")
					if rgb.size() >= 3:
						var r := clampi(int(rgb[0]), 0, 255)
						var g := clampi(int(rgb[1]), 0, 255)
						var b := clampi(int(rgb[2]), 0, 255)
						out += "[color=#%02x%02x%02x]" % [r, g, b]
						color_open = true
				elif upper.begins_with("COLOR256 "):
					if color_open:
						out += "[/color]"
					var rgb2 := token.substr(9).strip_edges().split(";")
					if rgb2.size() >= 3:
						var r2 := clampi(int(rgb2[0]), 0, 255)
						var g2 := clampi(int(rgb2[1]), 0, 255)
						var b2 := clampi(int(rgb2[2]), 0, 255)
						out += "[color=#%02x%02x%02x]" % [r2, g2, b2]
						color_open = true
				elif upper == "/COLOR":
					if color_open:
						out += "[/color]"
						color_open = false
				elif upper.begins_with("TITLE "):
					title = token.substr(6).strip_edges()
				elif upper.begins_with("QUESTION ") or upper.begins_with("SELECT "):
					var arg_str := token.substr(token.find(" ") + 1)
					for part in arg_str.split("|", false):
						var cleaned := part.strip_edges()
						if not cleaned.is_empty():
							choices.append(cleaned)
				elif upper.begins_with("QUESTBUTTON "):
					var qb_args := token.substr(12).strip_edges()
					var qb_idx := 0
					var qb_name := ""
					for seg in qb_args.split("|", false):
						var kv := seg.strip_edges().split(";", false, 1)
						if kv.size() == 2:
							var k := kv[0].strip_edges().to_lower()
							var v := kv[1].strip_edges()
							if k == "idx":
								qb_idx = int(v)
							elif k == "name":
								qb_name = v
					if qb_idx > 0 or not qb_name.is_empty():
						quest_buttons.append({"idx": qb_idx, "name": qb_name})
				elif upper.begins_with("DELAY ") or upper.begins_with("WINDOW_SIZE ") or upper.begins_with("IMAGE ") or upper.begins_with("ITEM "):
					pass # Non-text layout/timing directives
				else:
					out += "[" + token + "]"
				i = close_idx + 1
				continue
		out += raw[i]
		i += 1

	if color_open:
		out += "[/color]"

	# Convert inline Metin2 |cRRGGBB...|r color tags into BBCode cleanly
	var rx := RegEx.new()
	rx.compile("\\|c(?:ff|FF)?([0-9a-fA-F]{6})")
	out = rx.sub(out, "[color=#$1]", true)
	out = out.replace("|r", "[/color]").replace("|R", "[/color]")
	return {
		"title": title,
		"bbcode": out.strip_edges(),
		"quest_buttons": quest_buttons,
		"choices": choices,
		"has_next": has_next,
		"is_done": is_done,
		"has_input": has_input,
		"clear": clear_flag,
	}
