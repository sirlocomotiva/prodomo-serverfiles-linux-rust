extends SceneTree
## Comprehensive Headless Engine Parity Suite (ADR-0009, docs/parity/client/engine.md).
## Defers loading engine_parity_runner.gd until SceneTree autoloads (VFS, ItemDB, AssetCache,
## GameSettings, NetClient) are mounted so autoload-referencing 3D engine scripts compile cleanly.
##
## Run: Godot --headless --path godot_client --script res://tests/test_engine_parity.gd


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var runner_scr: GDScript = load("res://tests/engine_parity_runner.gd") as GDScript
	if runner_scr == null:
		printerr("FAIL: failed to load engine_parity_runner.gd")
		print("RESULT: 1 failed")
		quit(1)
		return
	var runner: Object = runner_scr.new()
	var failed: int = await runner.run(self)
	quit(0 if failed == 0 else 1)
