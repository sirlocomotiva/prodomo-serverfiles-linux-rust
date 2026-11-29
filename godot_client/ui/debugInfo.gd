class_name debugInfo
## Port of `client/root/debuginfo.py` (godot_client/PORTING.md).

static var g_isDebugMode: int = 0 # debuginfo.py:1


# debuginfo.py:3 SetDebugMode
static func SetDebugMode(isDebugMode) -> void:
	g_isDebugMode = int(isDebugMode)


# debuginfo.py:7 IsDebugMode
static func IsDebugMode() -> int:
	return g_isDebugMode
