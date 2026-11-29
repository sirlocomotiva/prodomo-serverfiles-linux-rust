class_name PyModules
## Finds the ported module a layout file, `uiScriptLocale` or `localeInfo` names (`app`, `item`,
## `player`, `chr`, `constInfo`, ...) by its `class_name` at run time, so that a module another
## port has not written yet is a run-time "not ported" error and not a compile error.
##
## A module is a `class_name` script (`godot_client/PORTING.md`): its constants, including those
## of the `<module>_constants` script it extends, and its static functions are its attributes.
## A module that keeps a namespace of its own (`uiScriptLocale`, `localeInfo`, whose attributes
## come from the locale files) answers through its own `static func getattr(name) -> Array`.
##
## `override` replaces a module with a `Dictionary` of attributes; tests use it for a module
## that is not ported yet.

static var _overrides: Dictionary = {}
static var _classes: Dictionary = {}


## Replaces `module_name` by `attributes` (attribute name -> value; a function is a
## `Callable`). `null` removes the replacement.
static func override(module_name: String, attributes: Variant) -> void:
	if attributes == null:
		_overrides.erase(module_name)
	else:
		_overrides[module_name] = attributes


## The module's script, its override `Dictionary`, or `null` when neither exists.
static func find(module_name: String) -> Variant:
	if _overrides.has(module_name):
		return _overrides[module_name]
	if _classes.is_empty():
		for entry: Dictionary in ProjectSettings.get_global_class_list():
			_classes[String(entry["class"])] = String(entry["path"])
	if not _classes.has(module_name):
		return null
	return load(_classes[module_name])


## `getattr(module, attr)`: `[true, value]` or `[false, message]`. An empty `attr` only asks
## whether the module exists.
static func getattr(module_name: String, attr: String) -> Array:
	var module: Variant = find(module_name)
	if module == null:
		return [false, "module '%s' is not ported" % module_name]
	if attr.is_empty():
		return [true, null]
	if typeof(module) == TYPE_DICTIONARY:
		var d: Dictionary = module
		if d.has(attr):
			return [true, d[attr]]
		return [false, "'module' object has no attribute '%s'" % attr]
	var script: Script = module
	if _has_function(script, "getattr"):
		return script.call("getattr", attr)
	var s: Script = script
	while s != null:
		var constants := s.get_script_constant_map()
		if constants.has(attr):
			return [true, constants[attr]]
		s = s.get_base_script()
	if _has_function(script, attr):
		return [true, Callable(script, attr)]
	return [false, "'module' object has no attribute '%s'" % attr]


## Calls `module.function(args...)`; `[true, result]` or `[false, message]`.
static func call_function(module_name: String, function: String, args: Array = []) -> Array:
	var found := getattr(module_name, function)
	if not found[0]:
		return found
	if typeof(found[1]) != TYPE_CALLABLE:
		return [false, "'%s.%s' is not callable" % [module_name, function]]
	return [true, (found[1] as Callable).callv(args)]


## `module.attr = value` on a module's static variable; false when the module or the variable
## does not exist.
static func setattr(module_name: String, attr: String, value: Variant) -> bool:
	var module: Variant = find(module_name)
	if typeof(module) == TYPE_DICTIONARY:
		(module as Dictionary)[attr] = value
		return true
	if module == null:
		return false
	var script: Script = module
	for property: Dictionary in script.get_script_property_list():
		if property["name"] == attr:
			script.set(attr, value)
			return true
	return false


static func _has_function(script: Script, name: String) -> bool:
	var s: Script = script
	while s != null:
		for method: Dictionary in s.get_script_method_list():
			if method["name"] == name:
				return true
		s = s.get_base_script()
	return false
