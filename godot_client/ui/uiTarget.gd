class_name uiTarget
## Port of `client/root/uitarget.py` (godot_client/PORTING.md).

const TargetBoard = preload("res://ui/uiTarget/target_board.gd") # uitarget.py:25
const InfoBoard = preload("res://ui/uiTarget/info_board.gd") # uitarget.py:29
const AllianceTargetBoard = preload("res://ui/uiTarget/alliance_target_board.gd") # uitarget.py:1069

const ELEMENT_IMAGE_DIC = {1: "elect", 2: "fire", 3: "ice", 4: "wind", 5: "earth", 6: "dark"} # uitarget.py:17

static var MONSTER_INFO_DATA = {} # uitarget.py:23


# uitarget.py:20 HAS_FLAG
static func HAS_FLAG(value, flag):
	return (value & flag) == flag
