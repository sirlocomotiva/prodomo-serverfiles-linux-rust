class_name uiMapNameShower
## Port of `client/root/uimapnameshower.py` (godot_client/PORTING.md).

const MapNameShower = preload("res://ui/uiMapNameShower/map_name_shower.gd") # uimapnameshower.py:8

static var _locale_path: String = ""
static var LOCALE_PATH: String: # uimapnameshower.py:6
	get:
		if _locale_path.is_empty():
			var v: Variant = uiScriptLocale.Get("MAPNAME_PATH")
			if v is String:
				_locale_path = v
		return _locale_path
	set(v):
		_locale_path = v
