class_name uiTaskBar
## Port of `client/root/uitaskbar.py` (godot_client/PORTING.md).

const ExpandedMoneyTaskBar = preload("res://ui/uiTaskBar/expanded_money_task_bar.gd") # uitaskbar.py:46
const EnergyBar = preload("res://ui/uiTaskBar/energy_bar.gd") # uitaskbar.py:136
const ExpandedTaskBar = preload("res://ui/uiTaskBar/expanded_task_bar.gd") # uitaskbar.py:229
const TaskBar = preload("res://ui/uiTaskBar/task_bar.gd") # uitaskbar.py:267

static var MOUSE_SETTINGS = [0, 0] # uitaskbar.py:13


# uitaskbar.py:15 InitMouseButtonSettings
static func InitMouseButtonSettings(left, right):
	# Defect: uitaskbar.py:16 had typo `global MOUSE_SETTING` instead of `MOUSE_SETTINGS`
	MOUSE_SETTINGS = [left, right]


# uitaskbar.py:19 SetMouseButtonSetting
static func SetMouseButtonSetting(pDir, ev):
	MOUSE_SETTINGS[pDir] = ev


# uitaskbar.py:23 GetMouseButtonSettings
static func GetMouseButtonSettings():
	return MOUSE_SETTINGS


# uitaskbar.py:27 SaveMouseButtonSettings
static func SaveMouseButtonSettings():
	DirAccess.make_dir_recursive_absolute("user://configs")
	var f = FileAccess.open("user://configs/mouse.cfg", FileAccess.WRITE)
	if f != null:
		f.store_string("%s\t%s" % [MOUSE_SETTINGS[0], MOUSE_SETTINGS[1]])
		f.close()


# uitaskbar.py:31 LoadMouseButtonSettings
static func LoadMouseButtonSettings() -> bool:
	var f = FileAccess.open("user://configs/mouse.cfg", FileAccess.READ)
	if f == null:
		return false
	var text = f.get_as_text().strip_edges()
	f.close()
	var tokens = text.split("\t", false)
	if len(tokens) != 2:
		tokens = text.split(" ", false)
	if len(tokens) != 2:
		return false
	MOUSE_SETTINGS[0] = int(tokens[0])
	MOUSE_SETTINGS[1] = int(tokens[1])
	return true


# uitaskbar.py:41 unsigned32
static func unsigned32(n):
	return int(n) & 0xFFFFFFFF
