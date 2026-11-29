class_name game
## Port of `client/root/game.py` (godot_client/PORTING.md).
## Holds the `GameWindow` class and module-level camera/screenshot/pickup globals.

const GameWindow = preload("res://ui/game/game_window.gd") # game.py:74

static var SCREENSHOT_CWDSAVE = false # game.py:56
static var SCREENSHOT_DIR = null # game.py:57

static var cameraDistance = 1550.0 # game.py:66
static var cameraPitch = 27.0 # game.py:67
static var cameraRotation = 0.0 # game.py:68
static var cameraHeight = 100.0 # game.py:69

static var testAlignment = 0 # game.py:71
static var CHECK_ACTIVE_PICKUP = 0 # game.py:72


# game.py:59-64 module-level locale checks
static func _static_init() -> void:
	if localeInfo.IsEUROPE():
		SCREENSHOT_CWDSAVE = true
	if localeInfo.IsCIBN10():
		SCREENSHOT_CWDSAVE = false
		SCREENSHOT_DIR = "YT2W"
