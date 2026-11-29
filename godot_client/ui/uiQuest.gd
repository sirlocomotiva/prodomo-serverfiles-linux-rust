class_name uiQuest
## Port of `client/root/uiquest.py` (godot_client/PORTING.md).

const QUEST_BOARD_IMAGE_DIR = "d:/ymir work/ui/game/questboard/" # uiquest.py:14

static var cur_questpage_number: int = 1 # uiquest.py:16
static var entire_questbutton_number: int = 0 # uiquest.py:17
static var entire_questpage_number: int = 1 # uiquest.py:18

const ToolTipImageBox = preload("res://ui/uiQuest/tool_tip_image_box.gd") # uiquest.py:21
const QuestCurtain = preload("res://ui/uiQuest/quest_curtain.gd") # uiquest.py:56
const EventCurtain = preload("res://ui/uiQuest/event_curtain.gd") # uiquest.py:110
const BarButton = preload("res://ui/uiQuest/bar_button.gd") # uiquest.py:197
const DescriptionWindow = preload("res://ui/uiQuest/description_window.gd") # uiquest.py:232
const QuestDialog = preload("res://ui/uiQuest/quest_dialog.gd") # uiquest.py:241
