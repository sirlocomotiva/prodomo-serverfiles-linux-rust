class_name utils
## Port of `client/root/utils.py` (godot_client/PORTING.md).


# utils.py:1 Sandbox
class Sandbox extends RefCounted:
	const WHITE_LIST = ["__builtin__", "types", "utils", "__main__", "sys"]

	var prevent_imported_modules: bool = false
	var allowed_modules: Array = []
	var prevented_modules: Array = []
	var allowed_paths: Array = []

	# utils.py:6 Sandbox.__init__
	func _init(p_prevent_imported_modules: bool = false, p_allowed_modules: Array = [], p_prevented_modules: Array = [], p_allowed_paths: Array = []) -> void:
		self.prevent_imported_modules = p_prevent_imported_modules
		self.allowed_modules = p_allowed_modules.duplicate()
		self.prevented_modules = p_prevented_modules.duplicate()
		self.allowed_paths = p_allowed_paths.duplicate()

	# utils.py:12 Sandbox.add_allowed_modules
	func add_allowed_modules(p_allowed_modules: Array) -> void:
		self.allowed_modules = self.allowed_modules + p_allowed_modules

	# utils.py:15 Sandbox.add_prevented_modules
	func add_prevented_modules(p_prevented_modules: Array) -> void:
		self.prevented_modules = self.prevented_modules + p_prevented_modules

	# utils.py:18 Sandbox.execfile (ADR-0011: loads compiled GDScript layouts from UILayouts)
	func execfile(filename: String, dic: Dictionary) -> void:
		var sw: int = int(dic.get("SCREEN_WIDTH", wndMgr.GetScreenWidth()))
		var sh: int = int(dic.get("SCREEN_HEIGHT", wndMgr.GetScreenHeight()))
		var name_max: int = int(dic.get("PLAYER_NAME_MAX_LEN", chr.PLAYER_NAME_MAX_LEN))
		var ds_start: int = int(dic.get("DRAGON_SOUL_EQUIPMENT_SLOT_START", player.DRAGON_SOUL_EQUIPMENT_SLOT_START))
		var loc_path: String = str(dic.get("LOCALE_PATH", app.GetLocalePath()))
		if not UILayouts.has_layout(filename):
			push_error("UISCRIPT_LOAD_ERROR: Layout not found: %s" % filename)
			return
		dic["window"] = UILayouts.build(filename, sw, sh, name_max, ds_start, loc_path)
