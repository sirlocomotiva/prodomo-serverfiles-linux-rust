extends Node
## Autoload PlayerState: Port of UserInterface/PythonPlayer + GameType.h (Prodomo 5.3).
## Tracks stats (POINT_MAX_NUM = 255), 4-page Inventory (180 cells), Equipment (64 slots),
## Custom Inventory, Dragon Soul, Safebox, Quickslots (8), Skills, Affects (64-bit + extended),
## Target, Party, Guild, Exchange, Shop, and Quests.

signal stats_changed()
signal inventory_changed()
signal equipment_changed()
signal quickslots_changed()
signal skills_changed()
signal affects_changed()
signal target_changed(vid: int)
signal chat_received(chat_type: int, text: String, sender: String)
signal whisper_received(sender: String, text: String, lang: String)
signal shop_opened(shop_name: String, items: Array)
signal shop_closed()
signal quest_updated()
signal party_updated()
signal guild_updated()
signal pickup_effect(vnum: int, count: int)

# Inventory geometry (ENABLE_EXTEND_INVEN_SYSTEM: 4 pages x 45 slots = 180)
const INV_PAGE_SIZE := 45
const INV_PAGE_COUNT := 4
const INV_TOTAL_SLOTS := INV_PAGE_SIZE * INV_PAGE_COUNT
const WEAR_MAX_NUM := 64
const QUICKSLOT_COUNT := 8

# EPointTypes (matching UserInterface/Packet.h)
enum Point {
	NONE = 0, LEVEL = 1, VOICE = 2, EXP = 3, NEXT_EXP = 4,
	HP = 5, MAX_HP = 6, SP = 7, MAX_SP = 8, STAMINA = 9, MAX_STAMINA = 10,
	GOLD = 11, ST = 12, HT = 13, DX = 14, IQ = 15,
	DEF_GRADE = 16, ATT_SPEED = 17, ATT_GRADE = 18, MOV_SPEED = 19,
	CLIENT_DEF_GRADE = 20, CASTING_SPEED = 21, MAGIC_ATT_GRADE = 22, MAGIC_DEF_GRADE = 23,
	EMPIRE_POINT = 24, LEVEL_STEP = 25, STAT = 26, SUB_SKILL = 27, SKILL = 28,
	MIN_ATK = 29, MAX_ATK = 30, PLAYTIME = 31, HP_REGEN = 32, SP_REGEN = 33,
	BOW_DISTANCE = 34, CRITICAL_PCT = 40, PENETRATE_PCT = 41,
	ALIGNMENT = 120, GAYA = 175, CONQUEROR_LEVEL = 210, CONQUEROR_EXP = 211, CONQUEROR_NEXT_EXP = 212,
	SUNGMA_STR = 219, SUNGMA_HP = 220, SUNGMA_MOVE = 221, SUNGMA_IMMUNE = 222,
}

# Quickslot types
enum QuickSlotType { NONE = 0, ITEM = 1, SKILL = 2 }

# Chat types
enum ChatType { TALKING = 0, INFO = 1, NOTICE = 2, PARTY = 3, GUILD = 4, COMMAND = 5, SHOUT = 6, WHISPER = 7, BIG_NOTICE = 8 }

# Main character identity
var main_vid: int = 1
var player_name: String = "xddddd"
var race: int = 0        # 0..7 (CRaceData::ERaces)
var job: int = 0         # 0=Warrior, 1=Assassin, 2=Sura, 3=Shaman
var empire: int = 3      # 1=Shinsoo, 2=Chunjo, 3=Jinno
var skill_group: int = 1
var is_gm: bool = true
var map_name: String = "metin2_map_c1"
var world_pos: Vector3 = Vector3(470.0, 175.0, 620.0) # Godot meters

# Points (uint64/int64 — ENABLE_REMOVE_LIMIT_GOLD)
var points: Dictionary = {} # Point -> int
var gold: int = 1250000
var gaya: int = 450
var unlocked_inv_slots: int = 180

# Item containers: cell -> {vnum, count, sockets: Array[int], attrs: Array[Dict], refine_elem: int, transmutation: int}
var inventory: Dictionary = {}
var equipment: Dictionary = {}
var custom_inventory: Dictionary = {} # category (0..3) -> {cell -> item}
var dragon_soul_inv: Dictionary = {}
var safebox: Dictionary = {}

# Quickslots: 0..3 = keys 1-4, 4..7 = keys F1-F4
var quickslots: Array[Dictionary] = []

# Skills: vnum -> {level: int, grade: int (0=normal,1=M,2=G,3=P), cooldown_end: float}
var skill_levels: Dictionary = {}

# Affects: 64-bit bitmask + list of {type, apply_on, value, flag, expire_time, icon_key, title, desc}
var affect_flags: int = 0
var affects: Array[Dictionary] = []

# Target
var target_vid: int = 0
var target_name: String = ""
var target_level: int = 0
var target_hp: int = 0
var target_max_hp: int = 0
var target_hp_pct: int = 0
var target_race: int = 0
var target_element: int = 0
var target_is_pc: bool = false
var target_drops: Array[Dictionary] = []

# Social / Misc
var party_members: Array[Dictionary] = []
var guild_info: Dictionary = {"id": 10, "name": "Prodomo", "level": 20, "members": []}
var friends: Array[Dictionary] = []
var quests: Array[Dictionary] = []
var map_npc_positions: Array[Dictionary] = []
signal npc_positions_changed()
var active_shop: Dictionary = {}
var exchange_state: Dictionary = {"open": false, "target_name": "", "my_items": {}, "their_items": {}, "my_gold": 0, "their_gold": 0, "my_accept": false, "their_accept": false}

# Riding / Horse
var is_mounted: bool = false
var mount_vnum: int = 0


func _ready() -> void:
	reset_defaults()


func reset_defaults() -> void:
	quickslots.clear()
	for i in range(QUICKSLOT_COUNT):
		quickslots.append({"type": QuickSlotType.NONE, "pos": 0})
	for cat in range(4):
		custom_inventory[cat] = {}
	points.clear()
	set_point(Point.LEVEL, 1)
	set_point(Point.HP, 1000)
	set_point(Point.MAX_HP, 1000)
	set_point(Point.SP, 500)
	set_point(Point.MAX_SP, 500)
	set_point(Point.STAMINA, 1000)
	set_point(Point.MAX_STAMINA, 1000)
	set_point(Point.EXP, 0)
	set_point(Point.NEXT_EXP, 1000)
	set_point(Point.ST, 10)
	set_point(Point.HT, 10)
	set_point(Point.DX, 10)
	set_point(Point.IQ, 10)
	set_point(Point.ATT_GRADE, 50)
	set_point(Point.DEF_GRADE, 30)
	set_point(Point.MOV_SPEED, 115)
	set_point(Point.ATT_SPEED, 110)
	set_point(Point.CASTING_SPEED, 100)
	set_point(Point.CRITICAL_PCT, 10)
	set_point(Point.PENETRATE_PCT, 10)
	set_point(Point.ALIGNMENT, 12000)
	set_point(Point.STAT, 0)
	set_point(Point.SKILL, 0)



func reset_for_online_session() -> void:
	## Clear all offline sandbox defaults (dummy guild, dummy affects, inventory, quests)
	## before hydrating live server packets so HUD shows 100% authentic server state.
	reset_defaults()
	inventory.clear()
	equipment.clear()
	safebox.clear()
	skill_levels.clear()
	affect_flags = 0
	affects.clear()
	party_members.clear()
	friends.clear()
	quests.clear()
	map_npc_positions.clear()
	active_shop.clear()
	guild_info = {"id": 0, "name": "", "level": 0, "members": []}
	clear_target()
	is_mounted = false
	mount_vnum = 0
	gold = 0
	gaya = 0
	inventory_changed.emit()
	equipment_changed.emit()
	affects_changed.emit()
	npc_positions_changed.emit()
	stats_changed.emit()


func set_map_npc_positions(entries: Array) -> void:
	map_npc_positions.clear()
	for e in entries:
		if e is Dictionary:
			map_npc_positions.append(e)
	npc_positions_changed.emit()

func get_point(pt: int, default_val: int = 0) -> int:
	if pt == Point.GOLD:
		return gold
	if pt == Point.GAYA:
		return gaya
	return int(points.get(pt, default_val))


func set_point(pt: int, val: int, emit_sig: bool = false) -> void:
	if pt == Point.GOLD:
		gold = maxi(0, val)
	elif pt == Point.GAYA:
		gaya = maxi(0, val)
	else:
		points[pt] = val
	if emit_sig:
		stats_changed.emit()


func set_gold(val: int) -> void:
	gold = maxi(0, val)
	stats_changed.emit()


func race_to_job(r: int) -> int:
	match r:
		0, 4: return 0 # Warrior
		1, 5: return 1 # Assassin
		2, 6: return 2 # Sura
		3, 7: return 3 # Shaman
	return 0


func set_inventory_item(cell: int, item_data: Dictionary) -> void:
	if item_data.is_empty() or int(item_data.get("vnum", 0)) == 0:
		inventory.erase(cell)
	else:
		inventory[cell] = item_data
	inventory_changed.emit()


func set_equipment_item(wear_slot: int, item_data: Dictionary) -> void:
	if item_data.is_empty() or int(item_data.get("vnum", 0)) == 0:
		equipment.erase(wear_slot)
	else:
		equipment[wear_slot] = item_data
	recalculate_derived_stats()
	equipment_changed.emit()


func find_empty_inventory_slot(item_size: int = 1) -> int:
	# 5 columns x 9 rows per page
	var occupied: Dictionary = {}
	for cell in inventory.keys():
		var it: Dictionary = inventory[cell]
		var sz := ItemDB.get_item_size(int(it.get("vnum", 0))) if ItemDB else 1
		for r in range(sz):
			occupied[int(cell) + r * 5] = true

	for page in range(INV_PAGE_COUNT):
		var base := page * INV_PAGE_SIZE
		for row in range(9 - item_size + 1):
			for col in range(5):
				var c := base + row * 5 + col
				if c >= unlocked_inv_slots:
					continue
				var fits := true
				for r in range(item_size):
					if occupied.has(c + r * 5):
						fits = false
						break
				if fits:
					return c
	return -1


func set_quickslot(idx: int, qtype: int, pos: int) -> void:
	if idx < 0 or idx >= QUICKSLOT_COUNT:
		return
	quickslots[idx] = {"type": qtype, "pos": pos}
	quickslots_changed.emit()


func set_skill_level(vnum: int, level: int, grade: int = -1) -> void:
	var g := grade
	if g < 0:
		g = 3 if level >= 40 else (2 if level >= 30 else (1 if level >= 20 else 0))
	var existing: Dictionary = skill_levels.get(vnum, {"level": 0, "grade": 0, "cooldown_end": 0.0})
	existing["level"] = level
	existing["grade"] = g
	skill_levels[vnum] = existing
	skills_changed.emit()


func get_skill_level(vnum: int) -> int:
	return int(skill_levels.get(vnum, {}).get("level", 0))


func get_skill_cooldown_remaining(vnum: int) -> float:
	var end_t: float = float(skill_levels.get(vnum, {}).get("cooldown_end", 0.0))
	return maxf(0.0, end_t - Time.get_ticks_msec() * 0.001)


func start_skill_cooldown(vnum: int, duration: float) -> void:
	if not skill_levels.has(vnum):
		skill_levels[vnum] = {"level": 1, "grade": 0, "cooldown_end": 0.0}
	skill_levels[vnum]["cooldown_end"] = Time.get_ticks_msec() * 0.001 + duration
	skills_changed.emit()


func add_affect(aff: Dictionary) -> void:
	var t: int = int(aff.get("type", 0))
	for i in range(affects.size()):
		if int(affects[i].get("type", 0)) == t:
			affects[i] = aff
			affects_changed.emit()
			return
	affects.append(aff)
	var fl: int = int(aff.get("flag", 0))
	if fl > 0 and fl < 63:
		affect_flags |= (1 << fl)
	affects_changed.emit()


func remove_affect(aff_type: int) -> void:
	for i in range(affects.size() - 1, -1, -1):
		if int(affects[i].get("type", 0)) == aff_type:
			var fl: int = int(affects[i].get("flag", 0))
			if fl > 0 and fl < 63:
				affect_flags &= ~(1 << fl)
			affects.remove_at(i)
	affects_changed.emit()


func set_target(vid: int, tname: String, lvl: int, hp: int, max_hp: int, t_race: int = 0, elem: int = 0, is_pc: bool = false) -> void:
	target_vid = vid
	target_name = tname
	target_level = lvl
	target_hp = hp
	target_max_hp = maxi(1, max_hp)
	target_hp_pct = clampi(int(round(float(hp) * 100.0 / float(target_max_hp))), 0, 100)
	target_race = t_race
	target_element = elem
	target_is_pc = is_pc
	target_changed.emit(vid)


func clear_target() -> void:
	target_vid = 0
	target_name = ""
	target_drops.clear()
	target_changed.emit(0)


func push_chat(chat_type: int, text: String, sender: String = "") -> void:
	chat_received.emit(chat_type, text, sender)


func recalculate_derived_stats() -> void:
	var lvl := get_point(Point.LEVEL, 1)
	var st := get_point(Point.ST, 10)
	var ht := get_point(Point.HT, 10)
	var dx := get_point(Point.DX, 10)
	var iq := get_point(Point.IQ, 10)

	var bonus_hp := 0
	var bonus_sp := 0
	var bonus_atk := 0
	var bonus_def := 0
	var bonus_crit := 0
	var bonus_pen := 0
	var bonus_mov := 0
	var bonus_att_spd := 0

	for wear_slot in equipment.keys():
		var item: Dictionary = equipment[wear_slot]
		var vnum: int = int(item.get("vnum", 0))
		var proto := ItemDB.get_item(vnum) if ItemDB else {}
		if proto.is_empty():
			continue
		var itype: int = int(proto.get("type", 0))
		var vals: PackedInt32Array = proto.get("values", PackedInt32Array())
		if itype == ItemDB.ItemType.WEAPON and vals.size() >= 6:
			bonus_atk += (vals[3] + vals[4]) / 2 + vals[5]
		elif itype == ItemDB.ItemType.ARMOR and vals.size() >= 6:
			bonus_def += vals[1] + vals[5] * 2
		var applies: PackedInt32Array = proto.get("applies", PackedInt32Array())
		for i in range(0, mini(applies.size(), 6), 2):
			match applies[i]:
				1: bonus_hp += applies[i + 1]
				2: bonus_sp += applies[i + 1]
				7: bonus_att_spd += applies[i + 1]
				8: bonus_mov += applies[i + 1]
				15: bonus_crit += applies[i + 1]
				16: bonus_pen += applies[i + 1]
				53: bonus_atk += applies[i + 1]
				54: bonus_def += applies[i + 1]
		for a in item.get("attrs", []):
			if a is Dictionary:
				match int(a.get("type", 0)):
					1: bonus_hp += int(a.get("value", 0))
					2: bonus_sp += int(a.get("value", 0))
					15: bonus_crit += int(a.get("value", 0))
					16: bonus_pen += int(a.get("value", 0))
					53: bonus_atk += int(a.get("value", 0))
					54: bonus_def += int(a.get("value", 0))

	var max_hp := 800 + lvl * 40 + ht * 40 + bonus_hp
	var max_sp := 300 + lvl * 20 + iq * 20 + bonus_sp
	var atk := 35 + lvl * 2 + st * 2 + bonus_atk
	var def_g := 15 + lvl + ht + bonus_def
	set_point(Point.MAX_HP, max_hp)
	set_point(Point.MAX_SP, max_sp)
	set_point(Point.HP, mini(get_point(Point.HP, max_hp), max_hp))
	set_point(Point.SP, mini(get_point(Point.SP, max_sp), max_sp))
	set_point(Point.ATT_GRADE, atk)
	set_point(Point.DEF_GRADE, def_g)
	set_point(Point.CRITICAL_PCT, 5 + dx / 5 + bonus_crit)
	set_point(Point.PENETRATE_PCT, 5 + bonus_pen)
	set_point(Point.MOV_SPEED, clampi(110 + bonus_mov, 80, 200))
	set_point(Point.ATT_SPEED, clampi(105 + bonus_att_spd, 80, 200))
	stats_changed.emit()
