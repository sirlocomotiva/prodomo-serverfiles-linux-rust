class_name LoginScreen
extends Control
## Full-screen Metin2 Prodomo 5.3 Online Login UI:
## Real VFS backdrop, Server/Channel selector (prodomo_rust 127.0.0.1 default, prodomo_bsd, prodomo_win32),
## live TCP channel status probe, 4 Saved Accounts, 11-language bar, BGM.

const SERVERS: Array[Dictionary] = [
	{
		"id": "prodomo_rust",
		"label": "prodomo_rust (127.0.0.1)",
		"ip": "127.0.0.1",
		"auth_port": 30001,
		"channels": [
			{"name": "CH1 (30003)", "port": 30003},
			{"name": "CH1-C2 (30005)", "port": 30005},
			{"name": "CH99 (30019)", "port": 30019},
		],
	},
	{
		"id": "prodomo_bsd",
		"label": "prodomo_bsd (FreeBSD)",
		"ip": "192.168.0.92",
		"auth_port": 30001,
		"channels": [
			{"name": "CH1", "port": 30003},
			{"name": "CH2", "port": 30007},
			{"name": "CH3", "port": 30011},
			{"name": "CH4", "port": 30015},
		],
	},
	{
		"id": "prodomo_win32",
		"label": "prodomo_win32 (Win32)",
		"ip": "192.168.0.92",
		"auth_port": 30001,
		"channels": [
			{"name": "CH1", "port": 30003},
		],
	},
]

var _bg_rect: TextureRect = null
var _selected_server_idx: int = 0
var _selected_channel_idx: int = 0
var _channel_statuses: Dictionary = {}
var _probe_updates_status: bool = false
var _online_config_box: VBoxContainer = null
var _ip_input: LineEdit = null
var _auth_port_input: LineEdit = null
var _game_port_input: LineEdit = null
var _server_buttons: Array[Button] = []
var _channel_box: VBoxContainer = null
var _channel_buttons: Array[Button] = []

var _user_input: LineEdit = null
var _pass_input: LineEdit = null
var _connect_btn: Button = null
var _status_label: Label = null
var _status_panel: PanelContainer = null

var _saved_slot_btns: Array[Button] = []
var _saved_del_btns: Array[Button] = []
var _lang_buttons: Dictionary = {} # lang -> Button
var _title_sub_label: Label = null


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	theme = Metin2UITheme.get_theme()
	_build_ui()
	_connect_signals()
	_rebuild_channel_list()
	_refresh_saved_accounts()
	_refresh_language_highlight()
	on_screen_entered()


func on_screen_entered() -> void:
	visible = true
	if _bg_rect != null:
		_bg_rect.texture = Metin2UITheme.get_login_background()
	if SoundMgr != null:
		SoundMgr.fade_in_music("bgm/login_window.mp3", 0.85, 0.7)
	_on_probe_channels(false)
	var ip_txt := _ip_input.text.strip_edges() if _ip_input != null else "127.0.0.1"
	var port_txt := _auth_port_input.text.strip_edges() if _auth_port_input != null else "30001"
	set_status("Ready — Connect to Prodomo 5.3 Server (%s:%s)" % [ip_txt, port_txt], false)

func _connect_signals() -> void:
	if NetClient != null:
		if not NetClient.login_failed.is_connected(_on_login_failed):
			NetClient.login_failed.connect(_on_login_failed)
		if not NetClient.channel_status_updated.is_connected(_on_channel_status_updated):
			NetClient.channel_status_updated.connect(_on_channel_status_updated)
	if Locale != null and not Locale.language_changed.is_connected(_on_language_changed):
		Locale.language_changed.connect(_on_language_changed)


func _build_ui() -> void:
	# 1. Fullscreen background texture
	_bg_rect = TextureRect.new()
	_bg_rect.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture = Metin2UITheme.get_login_background()
	add_child(_bg_rect)

	# Subtle dark vignette tint so ornate UI panels pop cleanly over bright login art
	var tint := ColorRect.new()
	tint.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	tint.color = Color(0.03, 0.025, 0.02, 0.42)
	tint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tint)

	# Master layout
	var root_margin := MarginContainer.new()
	root_margin.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	root_margin.add_theme_constant_override("margin_left", 28)
	root_margin.add_theme_constant_override("margin_right", 28)
	root_margin.add_theme_constant_override("margin_top", 20)
	root_margin.add_theme_constant_override("margin_bottom", 18)
	add_child(root_margin)

	var main_vbox := VBoxContainer.new()
	main_vbox.add_theme_constant_override("separation", 14)
	root_margin.add_child(main_vbox)

	# --- Top Banner: Title + 11-Language Bar ---
	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 12)
	main_vbox.add_child(top_bar)

	var brand_vbox := VBoxContainer.new()
	brand_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(brand_vbox)

	var logo_lbl := Label.new()
	logo_lbl.text = "METIN2  PRODOMO 5.3"
	logo_lbl.add_theme_font_size_override("font_size", 28)
	logo_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	brand_vbox.add_child(logo_lbl)

	_title_sub_label = Label.new()
	_title_sub_label.text = "Godot 4.7 Native Client  |  Modern Asset Runtime"
	_title_sub_label.add_theme_font_size_override("font_size", 12)
	_title_sub_label.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_DIM)
	brand_vbox.add_child(_title_sub_label)

	# 11-language selector bar
	var lang_frame := PanelContainer.new()
	lang_frame.add_theme_stylebox_override("panel", Metin2UITheme.make_panel_style(Metin2UITheme.COLOR_BG_PANEL, Metin2UITheme.COLOR_BORDER_GOLD, 1, 3, 6))
	lang_frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	top_bar.add_child(lang_frame)

	var lang_hbox := HBoxContainer.new()
	lang_hbox.add_theme_constant_override("separation", 4)
	lang_frame.add_child(lang_hbox)

	for code in Metin2UITheme.SUPPORTED_LANGUAGES:
		var lb := Button.new()
		lb.text = code.to_upper()
		lb.icon = Metin2UITheme.get_language_flag(code)
		lb.custom_minimum_size = Vector2(52, 28)
		lb.add_theme_font_size_override("font_size", 11)
		lb.pressed.connect(_on_select_language.bind(code))
		lang_hbox.add_child(lb)
		_lang_buttons[code] = lb

	# --- Center Area: 3-column Prodomo Login Hub ---
	var center_align := CenterContainer.new()
	center_align.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(center_align)

	var cols := HBoxContainer.new()
	cols.add_theme_constant_override("separation", 20)
	cols.alignment = BoxContainer.ALIGNMENT_CENTER
	center_align.add_child(cols)

	# LEFT PANEL: Server & Channel Selection
	var left_frame := Metin2UITheme.build_ornate_frame(12)
	var left_outer: PanelContainer = left_frame["outer"]
	left_outer.custom_minimum_size = Vector2(310, 420)
	cols.add_child(left_outer)
	var left_vbox: VBoxContainer = left_frame["vbox"]
	left_vbox.add_child(Metin2UITheme.build_titlebar("SERVER & CHANNELS"))

	var srv_lbl := Label.new()
	srv_lbl.text = "Select Realm:"
	srv_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	left_vbox.add_child(srv_lbl)

	for i in range(SERVERS.size()):
		var srv: Dictionary = SERVERS[i]
		var sb := Button.new()
		sb.text = str(srv["label"])
		sb.custom_minimum_size = Vector2(0, 32)
		sb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		sb.pressed.connect(_on_select_server.bind(i))
		left_vbox.add_child(sb)
		_server_buttons.append(sb)

	left_vbox.add_child(HSeparator.new())

	var ch_hdr := HBoxContainer.new()
	left_vbox.add_child(ch_hdr)
	var ch_lbl := Label.new()
	ch_lbl.text = "Channels:"
	ch_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ch_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	ch_hdr.add_child(ch_lbl)

	var probe_btn := Button.new()
	probe_btn.text = "Refresh"
	probe_btn.custom_minimum_size = Vector2(74, 24)
	probe_btn.pressed.connect(_on_probe_channels.bind(true))
	ch_hdr.add_child(probe_btn)

	_channel_box = VBoxContainer.new()
	_channel_box.add_theme_constant_override("separation", 6)
	_channel_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_vbox.add_child(_channel_box)

	# CENTER PANEL: Server Endpoint + Credentials + Connect
	var mid_frame := Metin2UITheme.build_ornate_frame(14)
	var mid_outer: PanelContainer = mid_frame["outer"]
	mid_outer.custom_minimum_size = Vector2(400, 420)
	cols.add_child(mid_outer)
	var mid_vbox: VBoxContainer = mid_frame["vbox"]
	mid_vbox.add_child(Metin2UITheme.build_titlebar("ACCOUNT LOGIN"))

	var net_hdr := Label.new()
	net_hdr.text = "Online TCP Server Endpoint:"
	net_hdr.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	mid_vbox.add_child(net_hdr)

	# Always-visible editable Online TCP server settings
	_online_config_box = VBoxContainer.new()
	_online_config_box.add_theme_constant_override("separation", 6)
	mid_vbox.add_child(_online_config_box)

	var net_grid := GridContainer.new()
	net_grid.columns = 2
	net_grid.add_theme_constant_override("h_separation", 8)
	net_grid.add_theme_constant_override("v_separation", 6)
	_online_config_box.add_child(net_grid)

	var def_srv: Dictionary = SERVERS[0]
	var init_ip: String = str(def_srv["ip"])
	if GameSettings != null:
		var cfg_ip := GameSettings.server_ip.strip_edges()
		if not cfg_ip.is_empty() and cfg_ip != "192.168.0.92":
			init_ip = cfg_ip
	var init_auth_port: int = GameSettings.auth_port if GameSettings != null else int(def_srv["auth_port"])
	var def_chs: Array = def_srv["channels"]
	var init_game_port: int = int(def_chs[0]["port"]) if not def_chs.is_empty() else 30003

	var ip_lbl := Label.new()
	ip_lbl.text = "Server IP:"
	net_grid.add_child(ip_lbl)
	_ip_input = LineEdit.new()
	_ip_input.text = init_ip
	_ip_input.placeholder_text = "127.0.0.1"
	_ip_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	net_grid.add_child(_ip_input)

	var port_lbl := Label.new()
	port_lbl.text = "Auth / Game Port:"
	net_grid.add_child(port_lbl)
	var port_pair := HBoxContainer.new()
	port_pair.add_theme_constant_override("separation", 6)
	port_pair.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	net_grid.add_child(port_pair)

	_auth_port_input = LineEdit.new()
	_auth_port_input.text = str(init_auth_port)
	_auth_port_input.placeholder_text = "30001"
	_auth_port_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	port_pair.add_child(_auth_port_input)

	_game_port_input = LineEdit.new()
	_game_port_input.text = str(init_game_port)
	_game_port_input.placeholder_text = "30003"
	_game_port_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	port_pair.add_child(_game_port_input)
	mid_vbox.add_child(HSeparator.new())

	# Username & Password
	var cred_grid := GridContainer.new()
	cred_grid.columns = 2
	cred_grid.add_theme_constant_override("h_separation", 10)
	cred_grid.add_theme_constant_override("v_separation", 8)
	mid_vbox.add_child(cred_grid)

	var u_lbl := Label.new()
	u_lbl.text = "Username:"
	u_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	cred_grid.add_child(u_lbl)
	_user_input = LineEdit.new()
	_user_input.placeholder_text = "Account ID"
	_user_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_user_input.text_submitted.connect(func(_t: String) -> void: _on_connect_pressed())
	cred_grid.add_child(_user_input)

	var p_lbl := Label.new()
	p_lbl.text = "Password:"
	p_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_GOLD)
	cred_grid.add_child(p_lbl)
	_pass_input = LineEdit.new()
	_pass_input.placeholder_text = "Password"
	_pass_input.secret = true
	_pass_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_pass_input.text_submitted.connect(func(_t: String) -> void: _on_connect_pressed())
	cred_grid.add_child(_pass_input)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mid_vbox.add_child(spacer)

	# Connect & Exit buttons
	_connect_btn = Button.new()
	_connect_btn.text = "CONNECT & LOGIN"
	_connect_btn.custom_minimum_size = Vector2(0, 44)
	_connect_btn.add_theme_font_size_override("font_size", 16)
	Metin2UITheme.apply_accent_button(_connect_btn)
	_connect_btn.pressed.connect(_on_connect_pressed)
	mid_vbox.add_child(_connect_btn)

	var exit_btn := Button.new()
	exit_btn.text = "Exit Game"
	exit_btn.custom_minimum_size = Vector2(0, 30)
	exit_btn.pressed.connect(func() -> void: get_tree().quit())
	mid_vbox.add_child(exit_btn)

	# RIGHT PANEL: 4 Saved Account Slots
	var right_frame := Metin2UITheme.build_ornate_frame(12)
	var right_outer: PanelContainer = right_frame["outer"]
	right_outer.custom_minimum_size = Vector2(280, 420)
	cols.add_child(right_outer)
	var right_vbox: VBoxContainer = right_frame["vbox"]
	right_vbox.add_child(Metin2UITheme.build_titlebar("SAVED ACCOUNTS"))

	var save_hint := Label.new()
	save_hint.text = "Quick-login slots (click slot to fill & connect, or Save):"
	save_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	save_hint.add_theme_font_size_override("font_size", 11)
	save_hint.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_DIM)
	right_vbox.add_child(save_hint)

	for slot_i in range(4):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		right_vbox.add_child(row)

		var acc_btn := Button.new()
		acc_btn.text = "F%d  —  [Empty Slot]" % (slot_i + 1)
		acc_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		acc_btn.custom_minimum_size = Vector2(0, 44)
		acc_btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		acc_btn.pressed.connect(_on_saved_slot_pressed.bind(slot_i))
		row.add_child(acc_btn)
		_saved_slot_btns.append(acc_btn)

		var del_btn := Button.new()
		del_btn.text = "X"
		del_btn.tooltip_text = "Clear saved slot"
		del_btn.custom_minimum_size = Vector2(30, 44)
		del_btn.pressed.connect(_on_delete_saved_slot.bind(slot_i))
		row.add_child(del_btn)
		_saved_del_btns.append(del_btn)

	var right_spacer := Control.new()
	right_spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_vbox.add_child(right_spacer)

	var vfs_lbl := Label.new()
	var count_str := str(VFS.entry_count) if (VFS != null and VFS.is_ready) else "0"
	vfs_lbl.text = "Modern Assets: %s files indexed" % count_str
	vfs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vfs_lbl.add_theme_font_size_override("font_size", 11)
	vfs_lbl.add_theme_color_override("font_color", Metin2UITheme.COLOR_TEXT_DIM)
	right_vbox.add_child(vfs_lbl)

	# --- Bottom Status / Error Banner ---
	_status_panel = PanelContainer.new()
	_status_panel.add_theme_stylebox_override("panel", Metin2UITheme.make_panel_style(Metin2UITheme.COLOR_BG_PANEL_DEEP, Metin2UITheme.COLOR_BORDER_GOLD, 1, 3, 8))
	main_vbox.add_child(_status_panel)

	_status_label = Label.new()
	_status_label.text = "Ready."
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_panel.add_child(_status_label)


func set_status(msg: String, is_error: bool = false) -> void:
	if _status_label == null:
		return
	_status_label.text = msg
	_status_label.add_theme_color_override(
		"font_color",
		Metin2UITheme.COLOR_TEXT_RED if is_error else Metin2UITheme.COLOR_TEXT_GOLD
	)


func _on_select_server(idx: int) -> void:
	_selected_server_idx = clampi(idx, 0, SERVERS.size() - 1)
	_selected_channel_idx = 0
	var srv: Dictionary = SERVERS[_selected_server_idx]
	_ip_input.text = str(srv["ip"])
	_auth_port_input.text = str(srv["auth_port"])
	var chs: Array = srv["channels"]
	if not chs.is_empty():
		_game_port_input.text = str(chs[0]["port"])
	_channel_statuses.clear()
	_rebuild_channel_list()
	_on_probe_channels(false)

func _rebuild_channel_list() -> void:
	for i in range(_server_buttons.size()):
		var sb := _server_buttons[i]
		if i == _selected_server_idx:
			Metin2UITheme.apply_accent_button(sb)
		else:
			sb.remove_theme_stylebox_override("normal")
			sb.remove_theme_stylebox_override("hover")
			sb.remove_theme_color_override("font_color")

	for child in _channel_box.get_children():
		child.queue_free()
	_channel_buttons.clear()

	var srv: Dictionary = SERVERS[_selected_server_idx]
	var chs: Array = srv["channels"]
	_selected_channel_idx = clampi(_selected_channel_idx, 0, maxi(0, chs.size() - 1))

	for i in range(chs.size()):
		var ch: Dictionary = chs[i]
		var port: int = int(ch["port"])
		var ch_name: String = str(ch["name"])
		var state_txt := _format_channel_state(_channel_statuses.get(port, -1))
		var cb := Button.new()
		cb.text = "%s   (Port %d)   —   %s" % [ch_name, port, state_txt]
		cb.custom_minimum_size = Vector2(0, 34)
		cb.alignment = HORIZONTAL_ALIGNMENT_LEFT
		if i == _selected_channel_idx:
			Metin2UITheme.apply_accent_button(cb)
		cb.pressed.connect(_on_select_channel.bind(i))
		_channel_box.add_child(cb)
		_channel_buttons.append(cb)


func _format_channel_state(state_code: Variant) -> String:
	var st := int(state_code)
	match st:
		1: return "ONLINE"
		2: return "BUSY"
		3: return "FULL"
		0: return "OFFLINE"
		_: return "UNCHECKED"


func _on_select_channel(idx: int) -> void:
	_selected_channel_idx = idx
	var srv: Dictionary = SERVERS[_selected_server_idx]
	var chs: Array = srv["channels"]
	if idx >= 0 and idx < chs.size():
		_game_port_input.text = str(chs[idx]["port"])
	_rebuild_channel_list()


func _on_probe_channels(update_status: bool = true) -> void:
	_probe_updates_status = update_status
	var srv: Dictionary = SERVERS[_selected_server_idx]
	var ip := _ip_input.text.strip_edges() if _ip_input != null else str(srv["ip"])
	if ip.is_empty():
		if update_status:
			set_status("Enter a Server IP before probing channels.", true)
		return
	var ports: Array = []
	for ch in srv["channels"]:
		ports.append(int(ch["port"]))
	if update_status:
		set_status("Probing channel status on %s..." % ip, false)
	if NetClient != null:
		NetClient.probe_channel_status(ip, ports)


func _on_channel_status_updated(statuses: Dictionary) -> void:
	for k in statuses.keys():
		_channel_statuses[int(k)] = statuses[k]
	_rebuild_channel_list()
	if not _probe_updates_status:
		return
	_probe_updates_status = false
	var online_count := 0
	for v in statuses.values():
		if int(v) > 0:
			online_count += 1
	var ip := _ip_input.text.strip_edges() if _ip_input != null else "127.0.0.1"
	if online_count > 0:
		set_status("Server %s online (%d/%d channels reachable)." % [ip, online_count, statuses.size()], false)
	else:
		set_status("No live channels reachable on %s — start prodomo-rust-srv container." % ip, true)

func _on_connect_pressed() -> void:
	var username := _user_input.text.strip_edges()
	var password := _pass_input.text
	if username.is_empty():
		set_status("Please enter a username.", true)
		return
	if password.is_empty():
		set_status("Please enter a password.", true)
		return

	var srv: Dictionary = SERVERS[_selected_server_idx]
	var chs: Array = srv["channels"]
	var ch: Dictionary = chs[clampi(_selected_channel_idx, 0, chs.size() - 1)]
	var srv_id: String = str(srv["id"])
	var ch_name: String = str(ch["name"])
	var ip := _ip_input.text.strip_edges()
	var auth_port := int(_auth_port_input.text)
	var game_port := int(_game_port_input.text)
	if ip.is_empty() or auth_port <= 0 or auth_port > 65535 or game_port <= 0 or game_port > 65535:
		set_status("Invalid Server IP or Auth/Game port.", true)
		return

	if GameSettings != null:
		GameSettings.server_ip = ip
		GameSettings.auth_port = auth_port
		GameSettings.save()

	set_status("Connecting to %s:%d (%s %s)..." % [ip, auth_port, srv_id, ch_name], false)
	if NetClient != null:
		NetClient.connect_login(ip, auth_port, game_port, username, password, srv_id, ch_name)


func _on_login_failed(reason: String) -> void:
	var ip := _ip_input.text.strip_edges() if _ip_input != null else "127.0.0.1"
	var auth_port := int(_auth_port_input.text) if _auth_port_input != null else 30001
	var game_port := int(_game_port_input.text) if _game_port_input != null else 30003
	match reason:
		"CONNECT_FAILED", "AUTH_TIMEOUT", "AUTH_DISCONNECTED":
			set_status("Server unreachable (%s) — ensure prodomo-rust-srv container is running on %s:%d" % [reason, ip, auth_port], true)
		"GAME_CONNECT_FAILED", "GAME_TIMEOUT", "DISCONNECTED":
			set_status("Game channel unreachable (%s) — ensure prodomo-rust-srv container is running on %s:%d" % [reason, ip, game_port], true)
		"INVALID_SERVER_ADDRESS":
			set_status("Invalid server address or port (%s:%d / %d)." % [ip, auth_port, game_port], true)
		"WRONGPWD":
			set_status("Login failed (WRONGPWD) — incorrect username or password.", true)
		"NOID":
			set_status("Login failed (NOID) — account does not exist on server.", true)
		"ALREADY":
			set_status("Login failed (ALREADY) — account is already logged in.", true)
		_:
			set_status("Login failed: %s" % reason, true)

func _refresh_saved_accounts() -> void:
	var accs: Array[Dictionary] = GameSettings.saved_accounts if GameSettings != null else []
	for i in range(4):
		var btn := _saved_slot_btns[i]
		var del := _saved_del_btns[i]
		var entry: Dictionary = accs[i] if i < accs.size() else {}
		var uid := str(entry.get("id", ""))
		if uid.is_empty():
			btn.text = "F%d  —  [Save Current Account]" % (i + 1)
			del.disabled = true
		else:
			btn.text = "F%d  —  %s" % [i + 1, uid]
			del.disabled = false


func _on_saved_slot_pressed(slot_idx: int) -> void:
	if GameSettings == null:
		return
	var accs := GameSettings.saved_accounts
	var entry: Dictionary = accs[slot_idx] if slot_idx < accs.size() else {}
	var uid := str(entry.get("id", ""))
	if uid.is_empty():
		var cur_u := _user_input.text.strip_edges()
		if cur_u.is_empty():
			set_status("Enter a username first to save into slot F%d." % (slot_idx + 1), true)
			return
		GameSettings.save_account(slot_idx, cur_u, _pass_input.text)
		_refresh_saved_accounts()
		set_status("Saved account '%s' into slot F%d." % [cur_u, slot_idx + 1], false)
	else:
		_user_input.text = uid
		_pass_input.text = str(entry.get("pwd", ""))
		_on_connect_pressed()


func _on_delete_saved_slot(slot_idx: int) -> void:
	if GameSettings != null:
		GameSettings.delete_account(slot_idx)
		_refresh_saved_accounts()
		set_status("Cleared saved account slot F%d." % (slot_idx + 1), false)


func _on_select_language(code: String) -> void:
	if GameSettings != null:
		GameSettings.set_language(code)
	_refresh_language_highlight()
	set_status("Language switched to %s." % code.to_upper(), false)


func _on_language_changed(_lang: String) -> void:
	_refresh_language_highlight()


func _refresh_language_highlight() -> void:
	var cur := Locale.current_lang if Locale != null else "ro"
	for code in _lang_buttons.keys():
		var btn: Button = _lang_buttons[code]
		if str(code) == cur:
			Metin2UITheme.apply_accent_button(btn)
		else:
			btn.remove_theme_stylebox_override("normal")
			btn.remove_theme_stylebox_override("hover")
			btn.remove_theme_color_override("font_color")
