class_name uiMiniGameFishEvent
## Port of `client/root/uiminigamefishevent.py` (godot_client/PORTING.md).

const SPECIAL_TYPE = 1 # uiminigamefishevent.py:3
const NORMAL_TYPE = 2 # uiminigamefishevent.py:4
const FISH_EVENT_TYPE_MAX = 3 # uiminigamefishevent.py:5

const ITEM_FISH_EVENT_BOX = 25106 # uiminigamefishevent.py:7
const ITEM_FISH_EVENT_BOX_SPECIAL = 25107 # uiminigamefishevent.py:8

const SHOW_LINE_COUNT_MAX = 8 # uiminigamefishevent.py:10
const SHOW_LINE_HEIGHT = 12 # uiminigamefishevent.py:11
const SHOW_LINE_GAP = 4 # uiminigamefishevent.py:12

const FishEventGameWaitingPage = preload("res://ui/uiMiniGameFishEvent/fish_event_game_waiting_page.gd") # uiminigamefishevent.py:22
const FishEventGamePage = preload("res://ui/uiMiniGameFishEvent/fish_event_game_page.gd") # uiminigamefishevent.py:145
const MiniGameFish = preload("res://ui/uiMiniGameFishEvent/mini_game_fish.gd") # uiminigamefishevent.py:706


# uiminigamefishevent.py:14 LoadScript
static func LoadScript(target, fileName):
	var pyScrLoader = ui.UILayoutLoader.new()
	pyScrLoader.LoadScriptFile(target, fileName)
