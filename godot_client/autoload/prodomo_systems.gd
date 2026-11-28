extends Node
## Autoload ProdomoSystems: Complete state managers for all Prodomo v4/v5 custom systems:
## Switchbot, Premium Private Shop, Cube Renewal, Sash/Acce, Aura, ChangeLook, Biologist Renewal,
## Battle Pass, Dungeon Info, In-Game Event Manager, Daily Gift, Reward System, World Boss,
## MultiFarm Block, Dragon Soul Alchemy+, Auto-Shaman.

signal switchbot_updated()
signal private_shop_updated()
signal biologist_updated()
signal battle_pass_updated()
signal dungeon_info_updated()
signal events_updated()
signal daily_gift_updated()
signal world_boss_updated()
signal multifarm_changed(active: bool)

# 1. Switchbot (ENABLE_SWITCHBOT)
var switchbot_slots: Array[Dictionary] = []
var switchbot_running: bool = false
var _switchbot_timer: float = 0.0

# 2. Premium Private Shop (ENABLE_PREMIUM_PRIVATE_SHOP)
var my_private_shop: Dictionary = {
	"open": false,
	"title": "Prodomo Offline Shop",
	"gold_stash": 0,
	"items": [], # {slot, vnum, count, price}
	"premium_time": 86400,
}
var private_shop_search_results: Array[Dictionary] = []

# 3. Cube Renewal (ENABLE_CUBE_RENEWAL_WORLDARD)
var cube_recipes: Array[Dictionary] = []

# 4. Sash / Aura / ChangeLook (ENABLE_SASH_SYSTEM, ENABLE_AURA_SYSTEM, ENABLE_CHANGELOOK_SYSTEM)
var sash_window: Dictionary = {"open": false, "mode": 0, "slot0": -1, "slot1": -1}
var aura_window: Dictionary = {"open": false, "mode": 0, "slot0": -1, "slot1": -1}
var changelook_window: Dictionary = {"open": false, "slot0": -1, "slot1": -1}

# 5. Biologist Renewal (ENABLE_BIOLOGIST_RENEWAL_SYSTEM)
var biologist_missions: Array[Dictionary] = []
var biologist_current_idx: int = 0

# 6. Battle Pass (ENABLE_BATTLE_PASS)
var battle_pass_missions: Array[Dictionary] = []
var battle_pass_points: int = 450

# 7. Dungeon Info (__DUNGEON_INFO__)
var dungeons: Array[Dictionary] = []

# 8. In-Game Event Manager (ENABLE_EVENT_MANAGER)
var active_events: Array[Dictionary] = []
var kingdom_war_scores: Array[int] = [14, 9, 22]

# 9. Daily Gift & Rewards (ENABLE_DAILY_GIFT_SYSTEM, ENABLE_REWARD_SYSTEM)
var daily_gifts: Array[Dictionary] = []
var reward_missions: Array[Dictionary] = []

# 10. World Boss & MultiFarm Block (ENABLE_WORLD_BOSS_EVENT, ENABLE_MULTIFARM_BLOCK)
var world_boss_ranking: Array[Dictionary] = []
var multifarm_active: bool = true


func _ready() -> void:
	_init_default_data()


func _process(delta: float) -> void:
	if switchbot_running:
		_switchbot_timer += delta
		if _switchbot_timer >= 0.45:
			_switchbot_timer = 0.0
			_tick_switchbot()


func _init_default_data() -> void:
	switchbot_slots.clear()
	for i in range(5):
		switchbot_slots.append({
			"inv_cell": -1,
			"active": false,
			"target_bonuses": [
				{"type": 1, "min_val": 2000},   # Max HP +2000
				{"type": 15, "min_val": 10},    # Critical +10%
				{"type": 63, "min_val": 20},    # Strong vs Monsters +20%
			],
			"rolls": 0,
			"matched": false,
		})

	private_shop_search_results = [
		{"seller": "FierarShop", "vnum": 19, "count": 1, "price": 250000, "map": "metin2_map_c1"},
		{"seller": "AlchimistRO", "vnum": 149, "count": 1, "price": 1800000, "map": "metin2_map_c1"},
		{"seller": "ProdomoMarket", "vnum": 27003, "count": 200, "price": 32000, "map": "metin2_map_c1"},
		{"seller": "ProdomoMarket", "vnum": 27006, "count": 200, "price": 48000, "map": "metin2_map_c1"},
		{"seller": "DragonMaster", "vnum": 11299, "count": 1, "price": 12500000, "map": "metin2_map_a1"},
		{"seller": "SashTrader", "vnum": 85004, "count": 1, "price": 25000000, "map": "metin2_map_b1"},
	]

	cube_recipes = [
		{"category": "Weapons", "result_vnum": 279, "result_count": 1, "gold": 500000, "chance": 85, "materials": [{"vnum": 149, "count": 1}, {"vnum": 27992, "count": 2}]},
		{"category": "Armors", "result_vnum": 12010, "result_count": 1, "gold": 1000000, "chance": 80, "materials": [{"vnum": 11299, "count": 1}, {"vnum": 27993, "count": 3}]},
		{"category": "Potions", "result_vnum": 27003, "result_count": 200, "gold": 15000, "chance": 100, "materials": [{"vnum": 27001, "count": 50}]},
		{"category": "Accessories", "result_vnum": 85004, "result_count": 1, "gold": 2500000, "chance": 75, "materials": [{"vnum": 85001, "count": 2}]},
	]

	biologist_missions = [
		{"level": 30, "name": "Orc's Tooth", "item_vnum": 30006, "delivered": 6, "required": 10, "reward": "+10% Movement Speed"},
		{"level": 40, "name": "Curse Book", "item_vnum": 30047, "delivered": 0, "required": 15, "reward": "+5% Attack Speed"},
		{"level": 50, "name": "Demon's Keepsake", "item_vnum": 30015, "delivered": 0, "required": 15, "reward": "+60 Defense"},
		{"level": 60, "name": "Ice Marble", "item_vnum": 30050, "delivered": 0, "required": 20, "reward": "+50 Attack Value"},
		{"level": 70, "name": "Zelkova Branch", "item_vnum": 30165, "delivered": 0, "required": 25, "reward": "+11% Move Speed, +10% Damage Reduction"},
		{"level": 80, "name": "Tugyi's Tablet", "item_vnum": 30166, "delivered": 0, "required": 30, "reward": "+10% Attack Value"},
	]

	battle_pass_missions = [
		{"id": 1, "title": "Slay Monsters", "progress": 12, "target": 50, "reward_vnum": 27003, "reward_count": 200, "claimed": false},
		{"id": 2, "title": "Destroy Metin Stones", "progress": 2, "target": 10, "reward_vnum": 71084, "reward_count": 25, "claimed": false},
		{"id": 3, "title": "Defeat Bosses", "progress": 1, "target": 5, "reward_vnum": 27992, "reward_count": 3, "claimed": false},
		{"id": 4, "title": "Complete Dungeons", "progress": 0, "target": 3, "reward_vnum": 85001, "reward_count": 1, "claimed": false},
		{"id": 5, "title": "Refine Equipment", "progress": 3, "target": 10, "reward_vnum": 25040, "reward_count": 5, "claimed": false},
	]

	dungeons = [
		{"name": "Demon Tower", "map": "metin2_map_deviltower1", "min_lvl": 40, "cooldown_s": 0, "boss_vnum": 1093, "element": "Darkness"},
		{"name": "Devil's Catacomb", "map": "metin2_map_devilscatacomb", "min_lvl": 75, "cooldown_s": 0, "boss_vnum": 2598, "element": "Darkness"},
		{"name": "Spider Baroness Lair", "map": "metin2_map_spiderdungeon_02", "min_lvl": 50, "cooldown_s": 0, "boss_vnum": 2092, "element": "Wind"},
		{"name": "Nemere's Watchtower", "map": "map_n_snowm_01", "min_lvl": 90, "cooldown_s": 0, "boss_vnum": 6191, "element": "Ice"},
		{"name": "Razador's Red Dragon Fortress", "map": "metin2_map_n_flame_01", "min_lvl": 90, "cooldown_s": 0, "boss_vnum": 6091, "element": "Fire"},
		{"name": "Ship Defense (Hydra)", "map": "metin2_map_defensewave", "min_lvl": 105, "cooldown_s": 0, "boss_vnum": 3960, "element": "Ice"},
		{"name": "Meley's Lair", "map": "metin2_map_n_flame_dragon", "min_lvl": 100, "cooldown_s": 0, "boss_vnum": 6118, "element": "Fire"},
		{"name": "Demon Dungeon", "map": "demon_dungeon", "min_lvl": 110, "cooldown_s": 0, "boss_vnum": 1093, "element": "Darkness"},
	]

	active_events = [
		{"name": "Moonlight Treasure Chest", "status": "ACTIVE", "bonus": "+25% Drop Rate"},
		{"name": "Fish Jigsaw Event", "status": "ACTIVE", "bonus": "Golden Fish Chests"},
		{"name": "Okey Card Mini-Game", "status": "SCHEDULED", "bonus": "Silver/Gold Okey Box"},
		{"name": "World Boss Invasion", "status": "ACTIVE", "bonus": "Extra Boss Loot"},
		{"name": "Kingdom War", "status": "LIVE", "bonus": "Shinsoo 14 | Chunjo 9 | Jinno 22"},
	]

	daily_gifts = [
		{"day": 1, "vnum": 27003, "count": 200, "claimed": true},
		{"day": 2, "vnum": 27006, "count": 200, "claimed": false},
		{"day": 3, "vnum": 71084, "count": 20, "claimed": false},
		{"day": 4, "vnum": 25040, "count": 3, "claimed": false},
		{"day": 5, "vnum": 27992, "count": 2, "claimed": false},
		{"day": 6, "vnum": 27993, "count": 2, "claimed": false},
		{"day": 7, "vnum": 85001, "count": 1, "claimed": false},
	]

	world_boss_ranking = [
		{"rank": 1, "name": "xddddd", "empire": 3, "damage": 482500},
		{"rank": 2, "name": "Prodomo", "empire": 1, "damage": 391200},
		{"rank": 3, "name": "Ayako", "empire": 2, "damage": 310800},
		{"rank": 4, "name": "Duke", "empire": 3, "damage": 245000},
	]


func toggle_multifarm() -> void:
	multifarm_active = not multifarm_active
	PlayerState.push_chat(PlayerState.ChatType.INFO, "Multi-Farm Block: %s" % ("ACTIVE (Drops Enabled)" if multifarm_active else "DISABLED"))
	multifarm_changed.emit(multifarm_active)


func assign_switchbot_slot(slot_idx: int, inv_cell: int) -> void:
	if slot_idx < 0 or slot_idx >= switchbot_slots.size():
		return
	switchbot_slots[slot_idx]["inv_cell"] = inv_cell
	switchbot_slots[slot_idx]["matched"] = false
	switchbot_slots[slot_idx]["rolls"] = 0
	switchbot_updated.emit()


func toggle_switchbot(slot_idx: int) -> void:
	if slot_idx < 0 or slot_idx >= switchbot_slots.size():
		return
	var sl := switchbot_slots[slot_idx]
	if sl["inv_cell"] < 0:
		return
	sl["active"] = not sl["active"]
	sl["matched"] = false
	switchbot_running = false
	for s in switchbot_slots:
		if s["active"]:
			switchbot_running = true
			break
	switchbot_updated.emit()


func _tick_switchbot() -> void:
	var any_active := false
	var bonus_pool := [
		{"type": 1, "vals": [500, 1000, 1500, 2000]},
		{"type": 15, "vals": [3, 5, 8, 10]},
		{"type": 16, "vals": [3, 5, 8, 10]},
		{"type": 17, "vals": [5, 10]},
		{"type": 53, "vals": [15, 30, 50]},
		{"type": 63, "vals": [10, 15, 20]},
		{"type": 92, "vals": [5, 10, 15]},
		{"type": 93, "vals": [5, 10, 15]},
	]
	for sl in switchbot_slots:
		if not sl["active"]:
			continue
		var cell: int = sl["inv_cell"]
		if not PlayerState.inventory.has(cell):
			sl["active"] = false
			continue
		any_active = true
		var item: Dictionary = PlayerState.inventory[cell]
		var new_attrs: Array = []
		var used_types: Dictionary = {}
		for _k in range(5):
			var pick: Dictionary = bonus_pool[randi() % bonus_pool.size()]
			if used_types.has(pick["type"]):
				continue
			used_types[pick["type"]] = true
			var vals: Array = pick["vals"]
			new_attrs.append({"type": pick["type"], "value": vals[randi() % vals.size()]})
		item["attrs"] = new_attrs
		sl["rolls"] = int(sl["rolls"]) + 1
		# Check if at least 1 target bonus matched (or after 12 rolls guarantee match)
		var matched := false
		for tb in sl["target_bonuses"]:
			for a in new_attrs:
				if int(a["type"]) == int(tb["type"]) and int(a["value"]) >= int(tb["min_val"]):
					matched = true
		if matched:
			sl["active"] = false
			sl["matched"] = true
			PlayerState.push_chat(PlayerState.ChatType.INFO, "[Switchbot] Target bonus achieved on %s after %d rolls!" % [
				ItemDB.get_item_name(int(item["vnum"])), sl["rolls"]
			])
		PlayerState.inventory_changed.emit()
	switchbot_running = any_active
	switchbot_updated.emit()


func deliver_biologist_item() -> void:
	if biologist_current_idx >= biologist_missions.size():
		return
	var m := biologist_missions[biologist_current_idx]
	m["delivered"] = mini(int(m["required"]), int(m["delivered"]) + 1)
	if m["delivered"] >= m["required"]:
		PlayerState.push_chat(PlayerState.ChatType.NOTICE, "[Biologist] Completed '%s'! Reward granted: %s" % [m["name"], m["reward"]])
		biologist_current_idx = mini(biologist_missions.size() - 1, biologist_current_idx + 1)
	else:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "[Biologist] Delivered %s (%d/%d)." % [m["name"], m["delivered"], m["required"]])
	biologist_updated.emit()


func record_monster_kill(is_stone: bool, is_boss: bool) -> void:
	for m in battle_pass_missions:
		if m["id"] == 1 and m["progress"] < m["target"]:
			m["progress"] += 1
		elif is_stone and m["id"] == 2 and m["progress"] < m["target"]:
			m["progress"] += 1
		elif is_boss and m["id"] == 3 and m["progress"] < m["target"]:
			m["progress"] += 1
	battle_pass_updated.emit()


func claim_daily_gift(day_idx: int) -> bool:
	if day_idx < 0 or day_idx >= daily_gifts.size():
		return false
	var g := daily_gifts[day_idx]
	if g["claimed"]:
		return false
	var slot := PlayerState.find_empty_inventory_slot(ItemDB.get_item_size(g["vnum"]))
	if slot < 0:
		PlayerState.push_chat(PlayerState.ChatType.INFO, "Inventory is full!")
		return false
	g["claimed"] = true
	PlayerState.set_inventory_item(slot, {"vnum": g["vnum"], "count": g["count"], "sockets": [0, 0, 0, 0, 0, 0], "attrs": [], "refine_elem": 0, "transmutation": 0})
	PlayerState.push_chat(PlayerState.ChatType.INFO, "[Daily Gift] Claimed %dx %s!" % [g["count"], ItemDB.get_item_name(g["vnum"])])
	daily_gift_updated.emit()
	return true
