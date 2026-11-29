class_name interfaceModule
## Port of `client/root/interfacemodule.py` (godot_client/PORTING.md).
## Holds the `Interface` class and module-level globals (`IsQBHide`, `open_status`, `_instance`,
## `GetInstance`, `SetInstance`).

const Interface = preload("res://ui/interfaceModule/interface.gd") # interfacemodule.py:76

static var IsQBHide = 0 # interfacemodule.py:73
static var open_status = 0 # interfacemodule.py:74
static var _instance = null # interfacemodule.py:2987


# interfacemodule.py:2990 GetInstance
static func GetInstance():
	return _instance


# interfacemodule.py:2994 SetInstance
static func SetInstance(instance):
	_instance = instance
