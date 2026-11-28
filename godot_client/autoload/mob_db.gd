extends Node
## Autoload MobDB: Port of UserInterface/PythonNonPlayer + npclist.txt + race_height.txt.
## Loads all 1,725 mobs & NPCs from locale/mob_proto/<lang> and resolves vnum -> folder/model.

enum MobType {
	MONSTER = 0, NPC = 1, STONE = 2, WARP = 3, DOOR = 4, BUILDING = 5,
	PC = 6, POLY = 7, HORSE = 8, GOTO = 9, PET = 10, PET_PAY = 11,
}

enum MobRank {
	PAWN = 0, S_PAWN = 1, KNIGHT = 2, S_KNIGHT = 3, BOSS = 4, KING = 5,
}

const AI_FLAG_AGGRESSIVE := 1 << 0

var mobs: Dictionary = {}          # vnum -> Dictionary (mob_proto)
var npc_folders: Dictionary = {}   # vnum -> folder name from npclist.txt
var race_heights: Dictionary = {}  # vnum -> float height (in Godot meters)
var is_loaded: bool = false


func _ready() -> void:
	if VFS.is_ready:
		reload()
	VFS.packs_initialized.connect(func(_n, _d): reload())
	if Locale:
		Locale.language_changed.connect(func(_l): _load_proto())


func reload() -> void:
	_load_proto()
	_load_npclist()
	_load_race_heights()
	is_loaded = not mobs.is_empty()


func _load_proto() -> void:
	var lang := Locale.current_lang if Locale else GameSettings.language
	var path := "locale/mob_proto/%s" % lang
	if not VFS.file_exists(path):
		path = "locale/mob_proto/ro"
	if not VFS.file_exists(path):
		path = "locale/mob_proto/en"
	var arr := VFS.load_mob_proto(path)
	mobs.clear()
	for entry in arr:
		var vnum: int = entry["vnum"]
		mobs[vnum] = entry
	print("[MobDB] Loaded %d mobs/NPCs from %s" % [mobs.size(), path])


func _load_npclist() -> void:
	npc_folders.clear()
	var txt := VFS.read_text("npclist.txt")
	if txt.is_empty():
		txt = VFS.read_text("locale/common/npclist.txt")
	if txt.is_empty():
		return
	var alias_map: Dictionary = {}
	for raw_line in txt.split("\n"):
		var parts := raw_line.strip_edges().split("\t", false)
		if parts.size() < 2:
			continue
		var vnum := int(parts[0])
		if vnum == 0 and parts.size() >= 3:
			alias_map[parts[1].strip_edges().to_lower()] = parts[2].strip_edges().to_lower()
		elif vnum > 0:
			var folder := parts[1].strip_edges().to_lower()
			if alias_map.has(folder):
				folder = alias_map[folder]
			npc_folders[vnum] = folder


func _load_race_heights() -> void:
	race_heights.clear()
	var txt := VFS.read_text("race_height.txt")
	if txt.is_empty():
		txt = VFS.read_text("locale/common/race_height.txt")
	if txt.is_empty():
		return
	for raw_line in txt.split("\n"):
		var parts := raw_line.strip_edges().split("\t", false)
		if parts.size() >= 2:
			var vnum := int(parts[0])
			var h := float(parts[1]) * 0.01
			if vnum > 0 and h > 0.1:
				race_heights[vnum] = h


func get_mob(vnum: int) -> Dictionary:
	return mobs.get(vnum, {})


func get_mob_name(vnum: int) -> String:
	var m: Dictionary = mobs.get(vnum, {})
	if m.is_empty():
		return "Entity #%d" % vnum
	## Proto `name` is an internal id with mangled encoding; never display it.
	var ln: String = m.get("locale_name", "")
	if not ln.is_empty():
		return ln
	return "Entity #%d" % vnum


func get_mob_level(vnum: int) -> int:
	return int(mobs.get(vnum, {}).get("level", 1))


func is_aggressive(vnum: int) -> bool:
	return (int(mobs.get(vnum, {}).get("ai_flag", 0)) & AI_FLAG_AGGRESSIVE) != 0


func get_mob_folder(vnum: int) -> String:
	if npc_folders.has(vnum):
		return npc_folders[vnum]
	var f: String = str(mobs.get(vnum, {}).get("folder", "")).strip_edges().to_lower()
	return f


func get_mob_height(vnum: int) -> float:
	if race_heights.has(vnum):
		return race_heights[vnum]
	return 2.0

## Locate the base .msm or .gr2 path for any mob/NPC vnum across monster/monster2/npc/npc2 roots
func resolve_mob_model_paths(vnum: int) -> Dictionary:
	var folder := get_mob_folder(vnum)
	if folder.is_empty():
		return {}
	var roots := [
		"d:/ymir work/monster/",
		"d:/ymir work/monster2/",
		"d:/ymir work/npc/",
		"d:/ymir work/npc2/",
		"d:/ymir work/npc_mount/",
		"d:/ymir work/npc_pet/",
	]
	for r in roots:
		var dir_path: String = r + folder + "/"
		var msm: String = dir_path + folder + ".msm"
		if VFS.file_exists(msm):
			return {"dir": dir_path, "msm": msm, "gr2": dir_path + folder + ".gr2"}
		var gr2: String = dir_path + folder + ".gr2"
		if VFS.file_exists(gr2):
			return {"dir": dir_path, "msm": "", "gr2": gr2}
		# Some folders have a differently named .gr2 inside
		var files := VFS.list_files(dir_path, ".gr2")
		if not files.is_empty():
			# Prefer non-motion mesh (root folder .gr2 without wait/run/attack)
			var chosen := files[0]
			for fp in files:
				var bn := fp.get_file().to_lower()
				if not bn.contains("wait") and not bn.contains("run") and not bn.contains("attack") and not bn.contains("dead") and not bn.contains("walk"):
					chosen = fp
					break
			return {"dir": dir_path, "msm": "", "gr2": chosen}
	return {}
