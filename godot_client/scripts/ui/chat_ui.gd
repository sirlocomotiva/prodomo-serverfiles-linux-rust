class_name ChatUI
extends Control
## Authentic Metin2 Prodomo 5.3 Bottom-Left Chat Box (anchored directly above Taskbar).
## Semi-transparent RichTextLabel with BBCode (Locale.format_metin2_bbcode), clean idle fade,
## Enter-activated LineEdit with Up/Down command history, and full slash command support:
## /help, /warp, /m, /i, /level, /horse, /night, /day, /snow, /gold, /heal, /w.

signal input_focus_changed(is_focused: bool)
signal command_executed(cmd: String, args: PackedStringArray)

const MAX_LINES := 120
const MAX_HISTORY := 50
const IDLE_FADE_DELAY := 9.0

const CHAT_MODE_LABELS: Array[String] = ["Normal", "Shout (!)", "Guild (%)", "Party (#)"]
const CHAT_MODE_TYPES: Array[int] = [0, 6, 4, 3] # TALKING, SHOUT, GUILD, PARTY

var _map_outdoor: Node = null
var _actor_manager: Node = null
var _skybox: Node = null

var _log_panel: PanelContainer = null
var _log_rtl: RichTextLabel = null
var _input_row: PanelContainer = null
var _mode_btn: Button = null
var _input_edit: LineEdit = null

var _chat_mode_idx: int = 0
var _lines: Array[String] = []
var _history: Array[String] = []
var _history_idx: int = -1
var _idle_timer: float = 0.0
var _hovered: bool = false
var _input_open: bool = false


func _ready() -> void:
	name = "ChatUI"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	offset_left = 10.0
	offset_right = 478.0
	offset_top = -318.0
	offset_bottom = -114.0

	_build_ui()
	_connect_signals()
	append_message(
		PlayerState.ChatType.INFO if PlayerState else 1,
		"Welcome to Metin2 Prodomo 5.3! Press [color=#ffdd66]Enter[/color] to chat or type [color=#88eeff]/help[/color] for GM & gameplay commands."
	)


func bind_world(map_outdoor: Node, actor_manager: Node, skybox: Node) -> void:
	_map_outdoor = map_outdoor
	_actor_manager = actor_manager
	_skybox = skybox


func _connect_signals() -> void:
	if PlayerState:
		if not PlayerState.chat_received.is_connected(append_message):
			PlayerState.chat_received.connect(append_message)
		if not PlayerState.whisper_received.is_connected(_on_whisper_received):
			PlayerState.whisper_received.connect(_on_whisper_received)


func _on_whisper_received(sender: String, text: String, lang: String) -> void:
	var prefix := ("[%s] %s" % [lang.to_upper(), sender]) if not lang.is_empty() else sender
	append_message(PlayerState.ChatType.WHISPER if PlayerState else 7, text, prefix)


func _build_ui() -> void:
	var root_v := VBoxContainer.new()
	root_v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root_v.alignment = BoxContainer.ALIGNMENT_END
	root_v.add_theme_constant_override("separation", 4)
	add_child(root_v)

	# Chat log panel (fades cleanly when idle)
	_log_panel = PanelContainer.new()
	_log_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	var lp_style := StyleBoxFlat.new()
	lp_style.bg_color = Color(0.05, 0.05, 0.06, 0.56)
	lp_style.border_color = Color(0.45, 0.38, 0.25, 0.45)
	lp_style.set_border_width_all(1)
	lp_style.set_corner_radius_all(3)
	lp_style.content_margin_left = 8
	lp_style.content_margin_right = 8
	lp_style.content_margin_top = 5
	lp_style.content_margin_bottom = 5
	_log_panel.add_theme_stylebox_override("panel", lp_style)
	_log_panel.mouse_entered.connect(func() -> void: _hovered = true)
	_log_panel.mouse_exited.connect(func() -> void: _hovered = false)
	root_v.add_child(_log_panel)

	_log_rtl = RichTextLabel.new()
	_log_rtl.bbcode_enabled = true
	_log_rtl.scroll_following = true
	_log_rtl.selection_enabled = false
	_log_rtl.fit_content = false
	_log_rtl.mouse_filter = Control.MOUSE_FILTER_PASS
	_log_rtl.add_theme_font_size_override("normal_font_size", 12)
	_log_rtl.add_theme_color_override("default_color", Color(0.95, 0.94, 0.90))
	_log_rtl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.92))
	_log_rtl.add_theme_constant_override("outline_size", 2)
	_log_panel.add_child(_log_rtl)

	# Enter-activated chat input bar
	_input_row = PanelContainer.new()
	_input_row.visible = false
	_input_row.mouse_filter = Control.MOUSE_FILTER_STOP
	var ir_style := StyleBoxFlat.new()
	ir_style.bg_color = Color(0.08, 0.075, 0.07, 0.94)
	ir_style.border_color = Color(0.75, 0.60, 0.34, 1.0)
	ir_style.set_border_width_all(1)
	ir_style.set_corner_radius_all(3)
	ir_style.content_margin_left = 4
	ir_style.content_margin_right = 4
	ir_style.content_margin_top = 3
	ir_style.content_margin_bottom = 3
	_input_row.add_theme_stylebox_override("panel", ir_style)
	root_v.add_child(_input_row)

	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	_input_row.add_child(h)

	_mode_btn = Button.new()
	_mode_btn.text = CHAT_MODE_LABELS[0]
	_mode_btn.custom_minimum_size = Vector2(74, 24)
	_mode_btn.focus_mode = Control.FOCUS_NONE
	_mode_btn.add_theme_font_size_override("font_size", 11)
	_mode_btn.add_theme_color_override("font_color", Color(0.98, 0.88, 0.56))
	_mode_btn.pressed.connect(_cycle_chat_mode)
	h.add_child(_mode_btn)

	_input_edit = LineEdit.new()
	_input_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_input_edit.placeholder_text = "Type message or /help, /warp, /m, /i, /level, /horse, /night, /day, /snow..."
	_input_edit.add_theme_font_size_override("font_size", 12)
	_input_edit.text_submitted.connect(_on_text_submitted)
	_input_edit.gui_input.connect(_on_input_gui_input)
	_input_edit.focus_exited.connect(_on_input_focus_exited)
	h.add_child(_input_edit)


func _process(delta: float) -> void:
	if _input_open or _hovered:
		_idle_timer = 0.0
	else:
		_idle_timer += delta

	var target_alpha := 1.0
	if not _input_open and not _hovered and _idle_timer > IDLE_FADE_DELAY:
		target_alpha = 0.28
	if _log_panel:
		_log_panel.modulate.a = lerpf(_log_panel.modulate.a, target_alpha, clampf(delta * 4.5, 0.0, 1.0))


func open_chat(prefill: String = "") -> void:
	_input_open = true
	_idle_timer = 0.0
	_input_row.visible = true
	if not prefill.is_empty():
		_input_edit.text = prefill
		_input_edit.caret_column = prefill.length()
	_input_edit.grab_focus()
	input_focus_changed.emit(true)


func close_chat() -> void:
	_input_open = false
	if _input_edit:
		_input_edit.release_focus()
	if _input_row:
		_input_row.visible = false
	input_focus_changed.emit(false)


func is_chat_focused() -> bool:
	return _input_open and _input_edit != null and _input_edit.has_focus()


func _on_input_focus_exited() -> void:
	if _input_open:
		_input_open = false
		if _input_row:
			_input_row.visible = false
		input_focus_changed.emit(false)


func _cycle_chat_mode() -> void:
	_chat_mode_idx = (_chat_mode_idx + 1) % CHAT_MODE_LABELS.size()
	_mode_btn.text = CHAT_MODE_LABELS[_chat_mode_idx]


func _on_input_gui_input(event: InputEvent) -> void:
	if not (event is InputEventKey):
		return
	var k := event as InputEventKey
	if not k.pressed:
		return
	if k.keycode == KEY_ESCAPE:
		_input_edit.clear()
		close_chat()
		get_viewport().set_input_as_handled()
	elif k.keycode == KEY_UP:
		if not _history.is_empty():
			if _history_idx < 0:
				_history_idx = _history.size() - 1
			else:
				_history_idx = maxi(0, _history_idx - 1)
			_input_edit.text = _history[_history_idx]
			_input_edit.caret_column = _input_edit.text.length()
			get_viewport().set_input_as_handled()
	elif k.keycode == KEY_DOWN:
		if not _history.is_empty() and _history_idx >= 0:
			_history_idx += 1
			if _history_idx >= _history.size():
				_history_idx = -1
				_input_edit.text = ""
			else:
				_input_edit.text = _history[_history_idx]
				_input_edit.caret_column = _input_edit.text.length()
			get_viewport().set_input_as_handled()


func _on_text_submitted(raw_text: String) -> void:
	var msg := raw_text.strip_edges()
	_input_edit.clear()
	_history_idx = -1
	close_chat()
	if msg.is_empty():
		return

	# Push to history
	if _history.is_empty() or _history[_history.size() - 1] != msg:
		_history.append(msg)
		if _history.size() > MAX_HISTORY:
			_history.pop_front()

	if msg.begins_with("/"):
		_execute_slash_command(msg)
	elif msg.begins_with("!"):
		var shout_body := msg.substr(1).strip_edges()
		if not shout_body.is_empty() and NetClient:
			NetClient.send_chat(shout_body, PlayerState.ChatType.SHOUT if PlayerState else 6)
	elif msg.begins_with("%"):
		var g_body := msg.substr(1).strip_edges()
		if not g_body.is_empty() and NetClient:
			NetClient.send_chat(g_body, PlayerState.ChatType.GUILD if PlayerState else 4)
	elif msg.begins_with("#"):
		var p_body := msg.substr(1).strip_edges()
		if not p_body.is_empty() and NetClient:
			NetClient.send_chat(p_body, PlayerState.ChatType.PARTY if PlayerState else 3)
	else:
		var ctype: int = CHAT_MODE_TYPES[_chat_mode_idx]
		if NetClient:
			NetClient.send_chat(msg, ctype)
		elif PlayerState:
			PlayerState.push_chat(ctype, msg, PlayerState.player_name)


func _execute_slash_command(raw_cmd: String) -> void:
	var parts := raw_cmd.substr(1).split(" ", false)
	if parts.is_empty():
		return
	var cmd := parts[0].to_lower()
	var args := parts.slice(1)

	match cmd:
		"help":
			append_message(1, "[color=#ffd966]--- Prodomo 5.3 Commands ---[/color]")
			append_message(1, "[color=#88eeff]/warp <map>[/color] — Teleport to any map (e.g. metin2_map_c1, metin2_map_a1, metin2_map_n_desert_01, metin2_map_deviltower1)")
			append_message(1, "[color=#88eeff]/m <vnum>[/color] — Spawn monster/NPC nearby (e.g. /m 101, /m 8001, /m 1093)")
			append_message(1, "[color=#88eeff]/i <vnum> [count][/color] — Give item to inventory (e.g. /i 149, /i 27003 200)")
			append_message(1, "[color=#88eeff]/level <1-120>[/color] — Set character level | [color=#88eeff]/gold <amount>[/color] — Add Yang | [color=#88eeff]/heal[/color] — Full HP/SP")
			append_message(1, "[color=#88eeff]/horse[/color] — Toggle mount | [color=#88eeff]/night[/color] / [color=#88eeff]/day[/color] / [color=#88eeff]/snow[/color] — Atmosphere | [color=#88eeff]/w <name> <msg>[/color] — Whisper")
			append_message(1, "Hotkeys: [color=#ffdd66]I[/color] Inv | [color=#ffdd66]C[/color] Char | [color=#ffdd66]V[/color] Skills | [color=#ffdd66]M[/color] Atlas | [color=#ffdd66]F5[/color] Prodomo Hub | [color=#ffdd66]1-4/F1-F4[/color] Quickslots | [color=#ffdd66]Space[/color] Attack | [color=#ffdd66]Z[/color] Pickup")
		"warp":
			if args.is_empty():
				append_message(1, "Usage: /warp <map_name> (press M for full World Atlas)")
			else:
				var target_map := args[0]
				if NetClient:
					NetClient.warp_to_map(target_map, Vector3.ZERO)
		"night":
			if GameSettings:
				GameSettings.night_mode = true
				GameSettings.save()
			_notify_skybox_refresh()
			append_message(1, "Night mode enabled.")
			if NetClient:
				NetClient.send_chat(raw_cmd, PlayerState.ChatType.COMMAND if PlayerState else 5)
		"day":
			if GameSettings:
				GameSettings.night_mode = false
				GameSettings.save()
			_notify_skybox_refresh()
			append_message(1, "Daylight mode restored.")
			if NetClient:
				NetClient.send_chat(raw_cmd, PlayerState.ChatType.COMMAND if PlayerState else 5)
		"snow":
			if GameSettings:
				GameSettings.snow_mode = not GameSettings.snow_mode
				GameSettings.save()
			_notify_skybox_refresh()
			append_message(1, "Snow mode: %s." % ("ON" if (GameSettings and GameSettings.snow_mode) else "OFF"))
			if NetClient:
				NetClient.send_chat(raw_cmd, PlayerState.ChatType.COMMAND if PlayerState else 5)
		"horse":
			if NetClient:
				NetClient.send_toggle_mount()
		"w", "whisper":
			if args.size() >= 2:
				var target := args[0]
				var wmsg := " ".join(args.slice(1))
				if NetClient:
					NetClient.send_whisper(target, wmsg)
				append_message(7, "-> %s: %s" % [target, wmsg])
			else:
				append_message(1, "Usage: /w <player_name> <message>")
		_:
			# Forward /m, /i, /level, /gold, /heal, and any server GM command to NetClient
			if NetClient:
				NetClient.send_chat(raw_cmd, PlayerState.ChatType.COMMAND if PlayerState else 5)
			else:
				append_message(1, "Command sent: %s" % raw_cmd)

	command_executed.emit(cmd, args)


func _notify_skybox_refresh() -> void:
	if _skybox == null or not is_instance_valid(_skybox):
		return
	if _skybox.has_method("apply_settings"):
		_skybox.call("apply_settings")
	elif _skybox.has_method("refresh_settings"):
		_skybox.call("refresh_settings")


func append_message(chat_type: int, raw_text: String, sender: String = "") -> void:
	var formatted: String = Locale.format_metin2_bbcode(raw_text) if Locale else raw_text
	var color_hex := "#f2f0ea"
	var prefix := ""

	match chat_type:
		0: # TALKING
			color_hex = "#f4f2ec"
			if not sender.is_empty():
				prefix = "[b]%s:[/b] " % sender
		1: # INFO
			color_hex = "#ffd966"
		2, 8: # NOTICE / BIG_NOTICE
			color_hex = "#ff9f43"
			prefix = "[b][Notice][/b] "
		3: # PARTY
			color_hex = "#74d4ff"
			prefix = "[Party] %s: " % sender if not sender.is_empty() else "[Party] "
		4: # GUILD
			color_hex = "#7cf08b"
			prefix = "[Guild] %s: " % sender if not sender.is_empty() else "[Guild] "
		5: # COMMAND
			color_hex = "#b0c6ff"
		6: # SHOUT
			color_hex = "#66ff99"
			prefix = "[Shout] %s: " % sender if not sender.is_empty() else "[Shout] "
		7: # WHISPER
			color_hex = "#f59bff"
			prefix = "[Whisper] %s: " % sender if not sender.is_empty() else "[Whisper] "

	var line := "[color=%s]%s%s[/color]" % [color_hex, prefix, formatted]
	_lines.append(line)
	if _lines.size() > MAX_LINES:
		_lines.pop_front()

	if _log_rtl:
		_log_rtl.text = "\n".join(_lines)

	_idle_timer = 0.0
	if _log_panel:
		_log_panel.modulate.a = 1.0
