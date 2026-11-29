## Port of CPythonNonPlayer (client/source/UserInterface/PythonNonPlayer.cpp).
## Loads real mob_proto entries via VFS (and bridges to MobDB autoload when present).
class_name CPythonNonPlayer
extends RefCounted

const ON_CLICK_EVENT_NONE := 0
const ON_CLICK_EVENT_BATTLE := 1
const ON_CLICK_EVENT_SHOP := 2
const ON_CLICK_EVENT_TALK := 3
const ON_CLICK_EVENT_VEHICLE := 4

const AIFLAG_AGGRESSIVE := 1 << 0
const MOB_RESISTS_MAX_NUM := 11

static var _instance: CPythonNonPlayer = null

var _non_player_data_map: Dictionary = {} # vnum (int) -> Dictionary


static func Instance() -> CPythonNonPlayer:
	if _instance == null:
		_instance = CPythonNonPlayer.new()
	return _instance


static func _Autoload(node_name: String) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null(node_name)


# PythonNonPlayer.cpp:7 CPythonNonPlayer::LoadNonPlayerData
func LoadNonPlayerData(c_szFileName: String) -> bool:
	var vfs := _Autoload("VFS")
	if vfs != null and vfs.has_method("load_mob_proto"):
		var entries: Array = vfs.call("load_mob_proto", c_szFileName)
		if not entries.is_empty():
			for entry_v in entries:
				if entry_v is Dictionary:
					var entry: Dictionary = entry_v
					var vnum: int = int(entry.get("vnum", 0))
					if vnum > 0:
						_non_player_data_map[vnum] = entry
			return true

	# Fallback: try direct JSON file read on disk (e.g. headless test with res:// path)
	if FileAccess.file_exists(c_szFileName):
		var raw := FileAccess.get_file_as_string(c_szFileName)
		var parser := JSON.new()
		if parser.parse(raw) == OK and parser.data is Dictionary:
			var root: Dictionary = parser.data
			var entries: Array = root.get("entries", [])
			for entry_v in entries:
				if entry_v is Dictionary:
					var entry: Dictionary = entry_v
					var vnum: int = int(entry.get("vnum", 0))
					if vnum > 0:
						_non_player_data_map[vnum] = entry
			return not entries.is_empty()

	# Bridge from MobDB autoload if already loaded
	var mob_db := _Autoload("MobDB")
	if mob_db != null:
		var mobs_v: Variant = mob_db.get("mobs")
		if mobs_v is Dictionary and not (mobs_v as Dictionary).is_empty():
			for k in (mobs_v as Dictionary).keys():
				_non_player_data_map[int(k)] = (mobs_v as Dictionary)[k]
			return true

	return false


func RegisterMobTable(entry: Dictionary) -> void:
	var vnum := int(entry.get("vnum", 0))
	if vnum > 0:
		_non_player_data_map[vnum] = entry


# PythonNonPlayer.cpp:106 CPythonNonPlayer::GetTable
func GetTable(dwVnum: int) -> Dictionary:
	if _non_player_data_map.has(dwVnum):
		return _non_player_data_map[dwVnum]
	var mob_db := _Autoload("MobDB")
	if mob_db != null and mob_db.has_method("get_mob"):
		var m: Dictionary = mob_db.call("get_mob", dwVnum)
		if not m.is_empty():
			return m
	return {}


# PythonNonPlayer.cpp:81 CPythonNonPlayer::GetName (both 1-arg String and 2-arg out-array bool forms)
func GetName(dwVnum: int, outName: Variant = null) -> Variant:
	var p := GetTable(dwVnum)
	if outName is Array:
		if p.is_empty():
			return false
		var arr := outName as Array
		if arr.is_empty():
			arr.append(str(p.get("locale_name", "")))
		else:
			arr[0] = str(p.get("locale_name", ""))
		return true
	if p.is_empty():
		return ""
	return str(p.get("locale_name", ""))

# PythonNonPlayer.cpp:93 CPythonNonPlayer::GetInstanceType
func GetInstanceType(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return -1
	return int(p.get("type", 0))


# PythonNonPlayer.cpp:116 CPythonNonPlayer::GetEventType
func GetEventType(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return ON_CLICK_EVENT_NONE
	return int(p.get("on_click", ON_CLICK_EVENT_NONE))


# PythonNonPlayer.cpp:141 CPythonNonPlayer::IsAggressive
func IsAggressive(dwVnum: int) -> bool:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return false
	return (int(p.get("ai_flag", 0)) & AIFLAG_AGGRESSIVE) != 0


func _GetVnumByVID(dwVID: int) -> int:
	var chrmgr_cls: Variant = load("res://engine/userinterface/c_python_character_manager.gd")
	if chrmgr_cls == null or not chrmgr_cls.has_method("Instance"):
		return -1
	var mgr: Variant = chrmgr_cls.call("Instance")
	if mgr == null or not mgr.has_method("GetInstancePtr"):
		return -1
	var pInstance: Variant = mgr.call("GetInstancePtr", dwVID)
	if pInstance == null or not pInstance.has_method("GetVirtualNumber"):
		return -1
	return int(pInstance.call("GetVirtualNumber"))


# PythonNonPlayer.cpp:151 CPythonNonPlayer::GetEventTypeByVID
func GetEventTypeByVID(dwVID: int) -> int:
	var vnum := _GetVnumByVID(dwVID)
	if vnum < 0:
		return ON_CLICK_EVENT_NONE
	return GetEventType(vnum)


# PythonNonPlayer.cpp:165 CPythonNonPlayer::GetMonsterName
func GetMonsterName(dwVnum: int) -> String:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return ""
	return str(p.get("locale_name", ""))


# PythonNonPlayer.cpp:177 CPythonNonPlayer::GetMonsterColor
func GetMonsterColor(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("monster_color", 0))


# PythonNonPlayer.cpp:209 CPythonNonPlayer::GetMonsterMaxHP
func GetMonsterMaxHP(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("max_hp", 0))


# PythonNonPlayer.cpp:221 CPythonNonPlayer::GetMonsterRaceFlag
func GetMonsterRaceFlag(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("race_flag", 0))


# PythonNonPlayer.cpp:233 CPythonNonPlayer::GetMonsterLevel
func GetMonsterLevel(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("level", 0))


# PythonNonPlayer.cpp:245 CPythonNonPlayer::GetMonsterDamage1
func GetMonsterDamage1(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("damage_min", 0))


# PythonNonPlayer.cpp:257 CPythonNonPlayer::GetMonsterDamage2
func GetMonsterDamage2(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("damage_max", 0))


# PythonNonPlayer.cpp:269 CPythonNonPlayer::GetMonsterExp
func GetMonsterExp(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("exp", 0))


# PythonNonPlayer.cpp:281 CPythonNonPlayer::GetMonsterGoldMin
func GetMonsterGoldMin(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("gold_min", 0))


# PythonNonPlayer.cpp:293 CPythonNonPlayer::GetMonsterGoldMax
func GetMonsterGoldMax(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("gold_max", 0))


# PythonNonPlayer.cpp:305 CPythonNonPlayer::GetMonsterRegenCycle
func GetMonsterRegenCycle(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("regen_cycle", 0))


# PythonNonPlayer.cpp:317 CPythonNonPlayer::GetMonsterRegenPercent
func GetMonsterRegenPercent(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("regen_percent", 0))


# PythonNonPlayer.cpp:329 CPythonNonPlayer::GetMonsterResistsValues
func GetMonsterResistsValues(dwVnum: int, pos: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	var resists_v: Variant = p.get("resists", null)
	if not (resists_v is Array):
		return 0
	var resists: Array = resists_v
	if resists.is_empty():
		return 0
	# Defect: PythonNonPlayer.cpp:336 checks `pos <= MOB_RESISTS_MAX_NUM`, causing OOB read at MOB_RESISTS_MAX_NUM.
	var idx := pos if (pos >= 0 and pos < resists.size() and pos < MOB_RESISTS_MAX_NUM) else 0
	return int(resists[idx])


# PythonNonPlayer.cpp:339 CPythonNonPlayer::GetMonsterDamageMultiply
func GetMonsterDamageMultiply(dwVnum: int) -> float:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0.0
	return float(p.get("dam_multiply", 0.0))


# PythonNonPlayer.cpp:351 CPythonNonPlayer::GetMonsterST
func GetMonsterST(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("st", 0))


# PythonNonPlayer.cpp:363 CPythonNonPlayer::GetMonsterDX
func GetMonsterDX(dwVnum: int) -> int:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return 0
	return int(p.get("dx", 0))


# PythonNonPlayer.cpp:375 CPythonNonPlayer::IsMonsterStone
func IsMonsterStone(dwVnum: int) -> bool:
	var p := GetTable(dwVnum)
	if p.is_empty():
		return false
	return int(p.get("type", 0)) == 2


# PythonNonPlayer.cpp:392 CPythonNonPlayer::Destroy
func Destroy() -> void:
	_non_player_data_map.clear()


func GetEntryCount() -> int:
	return _non_player_data_map.size()
