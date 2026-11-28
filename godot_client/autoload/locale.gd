extends Node
## Autoload Locale: Port of EterLocale + UserInterface/Locale.cpp + CPythonLocale (NEW_LOCALE /
## ENABLE_MULTI_LANGUAGE_SYSTEM / LOCALE_STRING_RENEWAL).

signal language_changed(lang: String)

const SUPPORTED_LANGUAGES: Array[String] = ["ro", "en", "de", "es", "it", "fr", "pt", "pl", "tr", "cz", "hu"]

var current_lang: String = "ro"
var game_strings: Dictionary = {}       # locale_game/<lang>.txt
var interface_strings: Dictionary = {}  # locale_interface/<lang>.txt
var locale_strings: Dictionary = {}     # locale_string/<lang>.txt
var item_descs: Dictionary = {}         # vnum -> {name, desc, summary}
var skill_descs: Dictionary = {}        # vnum -> {name, desc, standing, ...}


func _ready() -> void:
	if VFS.is_ready:
		load_language(GameSettings.language)
	VFS.packs_initialized.connect(func(_n, _d): load_language(GameSettings.language))


func load_language(lang: String) -> void:
	var target := lang.to_lower()
	if not VFS.file_exists("locale/locale_game/%s.txt" % target):
		if VFS.file_exists("locale/locale_game/ro.txt"):
			target = "ro"
		elif VFS.file_exists("locale/locale_game/en.txt"):
			target = "en"
	current_lang = target
	game_strings = _load_kv_table("locale/locale_game/%s.txt" % target)
	interface_strings = _load_kv_table("locale/locale_interface/%s.txt" % target)
	locale_strings = _load_kv_table("locale/locale_string/%s.txt" % target)
	_load_item_desc("locale/item_desc/%s" % target)
	_load_skill_desc("locale/skilldesc/%s.txt" % target)
	print("[Locale] Loaded '%s' (%d game, %d interface, %d item_desc, %d skill_desc)" % [
		target, game_strings.size(), interface_strings.size(), item_descs.size(), skill_descs.size()
	])
	language_changed.emit(target)


func _load_kv_table(path: String) -> Dictionary:
	var result: Dictionary = {}
	var txt := VFS.read_text(path)
	if txt.is_empty():
		return result
	for raw_line in txt.split("\n"):
		var line := raw_line.strip_edges(false, true)
		if line.is_empty() or line.begins_with("#") or line.begins_with("//"):
			continue
		var tab := line.find("\t")
		if tab <= 0:
			continue
		var key := line.substr(0, tab).strip_edges()
		var val := line.substr(tab + 1).strip_edges()
		val = val.replace("[ENTER]", "\n")
		result[key] = val
	return result


func _load_item_desc(path: String) -> void:
	item_descs.clear()
	var txt := VFS.read_text(path)
	if txt.is_empty():
		txt = VFS.read_text(path + ".txt")
	if txt.is_empty():
		return
	for raw_line in txt.split("\n"):
		var parts := raw_line.strip_edges(false, true).split("\t")
		if parts.size() >= 3:
			var vnum := int(parts[0])
			if vnum > 0:
				item_descs[vnum] = {
					"name": parts[1],
					"desc": parts[2].replace("[ENTER]", "\n"),
					"summary": parts[3] if parts.size() >= 4 else "",
				}


func _load_skill_desc(path: String) -> void:
	skill_descs.clear()
	## Manifest carries only locale/skilldesc/ro.txt; fall back to it.
	var txt: String = VFS.read_text(path)
	if txt.is_empty() and path != "locale/skilldesc/ro.txt":
		txt = VFS.read_text("locale/skilldesc/ro.txt")
	if txt.is_empty():
		return
	for raw_line in txt.split("\n"):
		var line: String = raw_line.rstrip("\r\n")
		if line.is_empty():
			continue
		var parts: PackedStringArray = line.split("\t")
		if parts.size() >= 4:
			var vnum_str: String = parts[0].strip_edges()
			var vnum: int = int(vnum_str) if vnum_str.is_valid_int() else 0
			if vnum > 0:
				var attr_raw: String = parts[10].strip_edges() if parts.size() > 10 else ""
				var attrs: Array[String] = []
				if not attr_raw.is_empty():
					for tok in attr_raw.split("|"):
						var clean: String = tok.strip_edges().to_upper()
						if not clean.is_empty():
							attrs.append(clean)
				var motion_idx: int = 0
				if parts.size() > 13:
					var m_str: String = parts[13].strip_edges()
					if m_str.is_valid_int():
						motion_idx = int(m_str)
				skill_descs[vnum] = {
					"job": parts[1],
					"name": parts[2],
					"name_m": parts[3] if parts.size() > 3 else parts[2],
					"name_g": parts[4] if parts.size() > 4 else parts[2],
					"desc": parts[5] if parts.size() > 5 else "",
					"standing": parts[6] if parts.size() > 6 else "",
					"attributes": attrs,
					"attributes_raw": attr_raw,
					"motion_index": motion_idx,
				}

func tr_game(key: String, fallback: String = "") -> String:
	if game_strings.has(key):
		return str(game_strings[key])
	return fallback if not fallback.is_empty() else key


func tr_ui(key: String, fallback: String = "") -> String:
	if interface_strings.has(key):
		return str(interface_strings[key])
	return fallback if not fallback.is_empty() else key


func get_item_desc(vnum: int) -> Dictionary:
	return item_descs.get(vnum, {})


func get_skill_desc(vnum: int) -> Dictionary:
	return skill_descs.get(vnum, {})


## Format Prodomo LOCALE_STRING_RENEWAL tokens ([LS;...], [IN;vnum], [MN;vnum], [SN;vnum])
## and convert Metin2 color escapes (|cFFrrggbb...|r) into BBCode for RichTextLabel.
func format_metin2_bbcode(raw_text: String) -> String:
	var s := raw_text.replace("[ENTER]", "\n")
	# Resolve [IN;vnum] item names, [MN;vnum] mob names, [SN;vnum] skill names
	var regex := RegEx.new()
	regex.compile("\\[(IN|MN|SN|LS);([^\\]]+)\\]")
	var m := regex.search(s)
	var guard := 0
	while m != null and guard < 32:
		guard += 1
		var tag := m.get_string(1)
		var payload := m.get_string(2)
		var repl := payload
		match tag:
			"IN":
				var v := int(payload)
				repl = ItemDB.get_item_name(v) if ItemDB else ("Item #%d" % v)
			"MN":
				var v := int(payload)
				repl = MobDB.get_mob_name(v) if MobDB else ("Mob #%d" % v)
			"SN":
				var v := int(payload)
				var sd := get_skill_desc(v)
				repl = str(sd.get("name", "Skill #%d" % v))
			"LS":
				var parts := payload.split(";")
				var k := parts[0]
				repl = str(locale_strings.get(k, game_strings.get(k, k)))
		s = s.substr(0, m.get_start()) + repl + s.substr(m.get_end())
		m = regex.search(s)

	# Convert Metin2 |cAARRGGBB ... |r color codes to BBCode [color=#RRGGBB]...[/color]
	var out := ""
	var i := 0
	var open_colors := 0
	var n := s.length()
	while i < n:
		if s[i] == "|" and i + 1 < n:
			var code := s[i + 1]
			if (code == "c" or code == "C") and i + 10 <= n:
				var hex := s.substr(i + 4, 6) # skip AA
				out += "[color=#%s]" % hex
				open_colors += 1
				i += 10
				continue
			elif code == "r" or code == "R":
				if open_colors > 0:
					out += "[/color]"
					open_colors -= 1
				i += 2
				continue
			elif code == "h" or code == "H":
				i += 2
				continue
		out += s[i]
		i += 1
	while open_colors > 0:
		out += "[/color]"
		open_colors -= 1
	return out
