class_name uiSwitchbot
## Port of `client/root/uiswitchbot.py` (godot_client/PORTING.md).

const SKILL_DAMAGE_BONUS_MAX: int = 20 # uiswitchbot.py:22
const NORMAL_HIT_DAMAGE_BONUS_MAX: int = 50 # uiswitchbot.py:23

const BOARD_WIDTH: int = 400 # uiswitchbot.py:26
const INPUT_HEIGHT: int = 27 # uiswitchbot.py:27

const BORDER_SPACE: int = 8 # uiswitchbot.py:29
const BORDER_SPACE_TOP: int = 30 # uiswitchbot.py:30

const ITEM_TAB_NAME_BOX_HEIGHT: int = 20 # uiswitchbot.py:32
const ITEM_TAB_SPACE: int = 2 # uiswitchbot.py:33

const TOP_PANEL_HEIGHT: int = (BORDER_SPACE * 2) + (3 * 32) + ITEM_TAB_NAME_BOX_HEIGHT # uiswitchbot.py:36
const TOP_PANEL_WIDTH: int = BOARD_WIDTH - (BORDER_SPACE * 2) # uiswitchbot.py:37

const MAIN_PANEL_WIDTH: int = BOARD_WIDTH - BORDER_SPACE * 2 # uiswitchbot.py:39
const MAIN_PANEL_HEIGHT: int = INPUT_HEIGHT * 6 # uiswitchbot.py:40

const BOT_PANEL_HEIGHT: int = 40 # uiswitchbot.py:42
const BOT_PANEL_WIDTH: int = BOARD_WIDTH - BORDER_SPACE * 2 # uiswitchbot.py:43

const ATTR_SLOT_COUNT: int = 5 # uiswitchbot.py:45
const BOARD_HEIGHT: int = BORDER_SPACE_TOP + TOP_PANEL_HEIGHT + MAIN_PANEL_HEIGHT + BOT_PANEL_HEIGHT + BORDER_SPACE # uiswitchbot.py:47

const SwitchbotItemTab = preload("res://ui/uiSwitchbot/switchbot_item_tab.gd")
const SwitchbotAttribute = preload("res://ui/uiSwitchbot/switchbot_attribute.gd")
const SwitchbotWindow = preload("res://ui/uiSwitchbot/switchbot_window.gd")
const SearchListWindow = preload("res://ui/uiSwitchbot/search_list_window.gd")
const ConfigurationWindow = preload("res://ui/uiSwitchbot/configuration_window.gd")


static func GetColorInactive() -> int:
	return int(grp.GenerateColor(1.0, 0.0, 0.0, 0.2))


static func GetColorActive() -> int:
	return int(grp.GenerateColor(1.0, 0.6, 0.1, 0.2))


static func GetColorFinished() -> int:
	return int(grp.GenerateColor(0.0, 1.0, 0.0, 0.2))


static func GetColorSelected() -> int:
	return int(grp.GenerateColor(1.0, 1.0, 1.0, 1.0))


static func GetAddonTypes() -> Dictionary:
	return {
		item.APPLY_SKILL_DAMAGE_BONUS: SKILL_DAMAGE_BONUS_MAX,
		item.APPLY_NORMAL_HIT_DAMAGE_BONUS: NORMAL_HIT_DAMAGE_BONUS_MAX,
	}


static func GetItemTabWidth() -> int:
	var slotCount: int = maxi(1, int(switchbot.SLOT_COUNT))
	return int((BOARD_WIDTH - BORDER_SPACE * 2) / slotCount) + 1 - ITEM_TAB_SPACE


# uiswitchbot.py:49 GetAffectString
static func GetAffectString(affectType: int, affectValue):
	if not affectType:
		return null
	var tip = uiToolTip.ItemToolTip.new()
	var affectDict = tip.AFFECT_DICT
	if affectDict is Dictionary and affectDict.has(affectType):
			var fn = affectDict[affectType]
			if fn is Callable:
				return fn.call(affectValue)
			return str(fn) % [affectValue]
	return "UNKNOWN_TYPE[%d] %s" % [affectType, str(affectValue)]
