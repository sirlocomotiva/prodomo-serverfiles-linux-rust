extends SceneTree
## Compiles every GDScript file of the project and fails on any that does not compile.
## Run: Godot --headless --path godot_client --script res://tests/check_scripts.gd
##
## `Godot --headless --editor --quit` is not this check: the editor reports nothing for a script
## no scene or autoload references. `--check-only` is not either: it runs before the autoloads
## are registered, so every script that names one fails. This one loads each file after the
## autoloads are in the tree, so a name it reports as missing is really missing.

## Folders that hold no project scripts: converted assets, the editor cache, native build output.
const SKIP := ["res://assets", "res://.godot", "res://bin", "res://native"]

var _broken: PackedStringArray = []


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	# Controls: a broken source fails to compile, a sound one compiles, so a run that reports
	# nothing broken has looked.
	var broken_source := GDScript.new()
	broken_source.source_code = "extends Node\nfunc f():\n\tvar x = \n"
	var sound_source := GDScript.new()
	sound_source.source_code = "extends Node\nfunc f():\n\tpass\n"
	if broken_source.reload() == OK or sound_source.reload() != OK:
		printerr("control failed: the compiler does not tell a broken script from a sound one")
		quit(2)
		return

	var paths: PackedStringArray = []
	_collect("res://", paths)
	for path in paths:
		var script := ResourceLoader.load(path, "GDScript", ResourceLoader.CACHE_MODE_IGNORE) as GDScript
		if script == null or not script.can_instantiate():
			_broken.append(path)
	for path in _broken:
		printerr("BROKEN %s" % path)
	print("scripts: %d checked, %d broken" % [paths.size(), _broken.size()])
	quit(0 if _broken.is_empty() and paths.size() > 0 else 1)


func _collect(dir_path: String, out: PackedStringArray) -> void:
	if dir_path.trim_suffix("/") in SKIP:
		return
	var dir := DirAccess.open(dir_path)
	if dir == null:
		return
	for name in dir.get_files():
		# Reloading the running script replaces its bytecode under it; it compiled, or this
		# would not be running.
		if name.ends_with(".gd") and dir_path.path_join(name) != get_script().resource_path:
			out.append(dir_path.path_join(name))
	for name in dir.get_directories():
		_collect(dir_path.path_join(name), out)
