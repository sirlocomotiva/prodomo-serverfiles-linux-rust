extends Node
## Autoload GameSettings: Port of CPythonSystem (metin2.cfg) + CPythonConfig (configs/config.cfg)
## + LocaleService config (loca.cfg / locale.cfg).

signal settings_changed()

var width: int = 1366
var height: int = 768
var windowed: bool = true
var ui_scale: float = 1.0
var _initial_window_sized: bool = false
var music_volume: float = 0.7
var sound_volume: float = 0.8
var gamma: int = 3
var fov: float = 60.0 # ENABLE_FOV_OPTION (metin2.cfg FIELD_OF_VIEW; default 60-75)
var shadow_level: int = 2
var fog_mode: bool = true
var night_mode: bool = false
var snow_mode: bool = false
var snow_texture_mode: bool = false
var show_mob_level: bool = true
var show_mob_ai_flag: bool = true
var show_npc_names: bool = true
var show_pet_status: bool = true
var show_damage_flag: bool = true
var show_sales_text: bool = true
var stone_scale: float = 1.0
var boss_scale: float = 1.0
var effect_level: int = 4
var drop_item_level: int = 4
var private_shop_level: int = 4
var private_shop_view_distance: float = 0.5
var view_distance_level: int = 3
var costume_hide_flags: int = 0
var language: String = "ro"
var codepage: int = 1250
var server_ip: String = "127.0.0.1"
var auth_port: int = 30001
var channel_ports: Array[int] = [30003, 30005, 30019]
var saved_accounts: Array[Dictionary] = []

const USER_CFG_PATH := "user://metin2_godot.cfg"


func _ready() -> void:
	load_all()


func load_all() -> void:
	_load_locale_cfg()
	_load_metin2_cfg()
	_load_user_overrides()
	_apply_audio_and_display()


func _load_locale_cfg() -> void:
	var txt := VFS.read_client_file_text("loca.cfg")
	if not txt.strip_edges().is_empty():
		var parts := txt.strip_edges().split(" ", false)
		if parts.size() >= 2:
			codepage = int(parts[0])
			language = parts[1].to_lower()
			return
	txt = VFS.read_client_file_text("locale.cfg")
	if not txt.strip_edges().is_empty():
		var parts := txt.strip_edges().split(" ", false)
		if parts.size() >= 3:
			codepage = int(parts[1])
			language = parts[2].to_lower()


func _load_metin2_cfg() -> void:
	var txt := VFS.read_client_file_text("configs/metin2.cfg")
	if txt.is_empty():
		txt = VFS.read_client_file_text("metin2.cfg")
	if txt.is_empty():
		return
	for raw_line in txt.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty() or line.begins_with("#") or line.begins_with(";"):
			continue
		var parts := line.replace("\t", " ").split(" ", false)
		if parts.size() < 2:
			continue
		var k := parts[0].to_upper()
		var v := parts[1]
		match k:
			"WIDTH": width = clampi(int(v), 800, 3840)
			"HEIGHT": height = clampi(int(v), 600, 2160)
			"WINDOWED": windowed = int(v) != 0
			"MUSIC_VOLUME": music_volume = clampf(float(v), 0.0, 1.0)
			"VOICE_VOLUME": sound_volume = clampf(float(v) / 5.0, 0.0, 1.0)
			"GAMMA": gamma = clampi(int(v), 1, 5)
			"FIELD_OF_VIEW": fov = clampf(float(v), 30.0, 100.0)
			"SHADOW_LEVEL": shadow_level = clampi(int(v), 0, 5)
			"FOG_MODE_ON": fog_mode = int(v) != 0
			"NIGHT_MODE_ON": night_mode = int(v) != 0
			"SNOW_MODE_ON": snow_mode = int(v) != 0
			"SNOW_TEXTURE_MODE": snow_texture_mode = int(v) != 0
			"SHOW_MOBLEVEL": show_mob_level = int(v) != 0
			"SHOW_MOBAIFLAG": show_mob_ai_flag = int(v) != 0
			"NPC_NAME_STATUS": show_npc_names = int(v) != 0
			"PET_STATUS": show_pet_status = int(v) != 0
			"STONE_SCALE": stone_scale = clampf(float(v), 0.5, 2.0)
			"BOSS_SCALE": boss_scale = clampf(float(v), 0.5, 2.0)
			"EFFECT_LEVEL": effect_level = clampi(int(v), 0, 4)
			"DROP_ITEM_LEVEL": drop_item_level = clampi(int(v), 0, 4)
			"PRIVATE_SHOP_LEVEL": private_shop_level = clampi(int(v), 0, 4)
			"PRIVATE_SHOP_VIEW_DISTANCE": private_shop_view_distance = clampf(float(v), 0.1, 1.0)
			"VISIBILITY": view_distance_level = clampi(int(v), 1, 3)


func _load_user_overrides() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(USER_CFG_PATH) != OK:
		return
	ui_scale = clampf(float(cfg.get_value("video", "ui_scale", ui_scale)), 0.75, 1.75)
	fov = cfg.get_value("video", "fov", fov)
	fog_mode = cfg.get_value("video", "fog_mode", fog_mode)
	night_mode = cfg.get_value("video", "night_mode", night_mode)
	snow_mode = cfg.get_value("video", "snow_mode", snow_mode)
	shadow_level = cfg.get_value("video", "shadow_level", shadow_level)
	music_volume = cfg.get_value("audio", "music_volume", music_volume)
	sound_volume = cfg.get_value("audio", "sound_volume", sound_volume)
	show_mob_level = cfg.get_value("game", "show_mob_level", show_mob_level)
	show_mob_ai_flag = cfg.get_value("game", "show_mob_ai_flag", show_mob_ai_flag)
	show_npc_names = cfg.get_value("game", "show_npc_names", show_npc_names)
	show_damage_flag = cfg.get_value("game", "show_damage_flag", show_damage_flag)
	stone_scale = cfg.get_value("game", "stone_scale", stone_scale)
	boss_scale = cfg.get_value("game", "boss_scale", boss_scale)
	language = cfg.get_value("locale", "language", language)
	server_ip = cfg.get_value("net", "server_ip", server_ip)
	auth_port = cfg.get_value("net", "auth_port", auth_port)
	var accs = cfg.get_value("accounts", "list", [])
	if accs is Array:
		saved_accounts.clear()
		for a in accs:
			if a is Dictionary:
				saved_accounts.append(a)


func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("video", "ui_scale", ui_scale)
	cfg.set_value("video", "fov", fov)
	cfg.set_value("video", "fog_mode", fog_mode)
	cfg.set_value("video", "night_mode", night_mode)
	cfg.set_value("video", "snow_mode", snow_mode)
	cfg.set_value("video", "shadow_level", shadow_level)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "sound_volume", sound_volume)
	cfg.set_value("game", "show_mob_level", show_mob_level)
	cfg.set_value("game", "show_mob_ai_flag", show_mob_ai_flag)
	cfg.set_value("game", "show_npc_names", show_npc_names)
	cfg.set_value("game", "show_damage_flag", show_damage_flag)
	cfg.set_value("game", "stone_scale", stone_scale)
	cfg.set_value("game", "boss_scale", boss_scale)
	cfg.set_value("locale", "language", language)
	cfg.set_value("net", "server_ip", server_ip)
	cfg.set_value("net", "auth_port", auth_port)
	cfg.set_value("accounts", "list", saved_accounts)
	cfg.save(USER_CFG_PATH)
	_apply_audio_and_display()
	settings_changed.emit()


func _apply_audio_and_display() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var tree := get_tree()
	if tree == null or tree.root == null:
		return
	tree.root.content_scale_factor = clampf(ui_scale, 0.75, 1.75)
	if not _initial_window_sized:
		_initial_window_sized = true
		var has_screenshot_flag := false
		for a in OS.get_cmdline_args():
			if a.begins_with("--screenshot"):
				has_screenshot_flag = true
				break
		for a in OS.get_cmdline_user_args():
			if a.begins_with("--screenshot"):
				has_screenshot_flag = true
				break
		if not has_screenshot_flag:
			call_deferred("_apply_initial_hidpi_window")


func _apply_initial_hidpi_window() -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.window_get_mode()
	if mode != DisplayServer.WINDOW_MODE_WINDOWED:
		return
	var scr := DisplayServer.window_get_current_screen()
	var scale := DisplayServer.screen_get_scale(scr)
	if scale <= 1.05:
		return
	var usable := DisplayServer.screen_get_usable_rect(scr)
	if usable.size.x <= 0 or usable.size.y <= 0:
		return
	var target_w := mini(int(round(1366.0 * scale)), int(round(float(usable.size.x) * 0.90)))
	var target_h := mini(int(round(768.0 * scale)), int(round(float(usable.size.y) * 0.90)))
	var cur := DisplayServer.window_get_size()
	if cur.x < target_w or cur.y < target_h:
		DisplayServer.window_set_size(Vector2i(target_w, target_h))
		var pos := usable.position + (usable.size - Vector2i(target_w, target_h)) / 2
		DisplayServer.window_set_position(pos)


func is_fullscreen() -> bool:
	if DisplayServer.get_name() == "headless":
		return false
	var m := DisplayServer.window_get_mode()
	return m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN


func set_fullscreen(enabled: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	windowed = not enabled
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED
	)


func toggle_fullscreen() -> void:
	set_fullscreen(not is_fullscreen())

func set_language(lang: String) -> void:
	language = lang.to_lower()
	save()
	if Locale:
		Locale.load_language(language)


func save_account(slot_idx: int, user_id: String, password: String) -> void:
	while saved_accounts.size() <= slot_idx:
		saved_accounts.append({})
	saved_accounts[slot_idx] = {"id": user_id, "pwd": password}
	save()


func delete_account(slot_idx: int) -> void:
	if slot_idx >= 0 and slot_idx < saved_accounts.size():
		saved_accounts[slot_idx] = {}
		save()
