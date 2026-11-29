extends SceneTree
## The intro windows (G3): networkModule.MainStream and its PopupDialog, introLogin, introEmpire,
## introSelect, introCreate and introLoading, driven the way a player drives them: mouse clicks
## through CWindowManager and keys through UICanvas and the IME.
##
## Part 1 is offline. The "net" module is a double that records each call and answers the
## character slots the test gives it; the C++ calls the server's answers make on the phase
## handler (SetSelectEmpirePhase, OnCreateSuccess, HandleLoadingPhase, ...) are made by the
## test. It proves that each window loads its layout and that its buttons and keys reach the
## right net.Send* call with the values typed, with negative controls: an empty ID, an empty
## password and an empty character name each pop the locale's message and send nothing.
##
## Part 2 is live, against a running Rust server, and runs only when PRODOMO_INTRO_HOST,
## _AUTH_PORT, _CHANNEL_PORT, _LOGIN and _PASSWORD are set (the password is typed, never
## printed). It goes through the whole intro with clicks and keys only (the test makes no net.*
## call): login, the empire choice when the server asks for one, the create, the select, the
## loading and the game phase.
##
## Both parts stand in for what the 3D engine port will provide (app.SetCamera,
## app.SetGlobalCenterPosition, chr.Refresh/Update/Deform/Render, background.*,
## loading.RegisterSkill), for app.LoadLocaleData (the game-data port's), and for game.GameWindow
## and chat (not ported); the doubles are listed below.
##
## Run: Godot --headless --path godot_client --script res://tests/test_intro.gd


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var failures := 0
	var vfs: Node = root.get_node_or_null("VFS")
	if vfs == null:
		printerr("  [FAIL] the VFS autoload is up")
		failures = 1
	else:
		print("  [PASS] the VFS autoload is up")
		var flow: RefCounted = (load("res://tests/intro_flow.gd") as GDScript).new()
		failures = await flow.run(self)
	print("RESULT: %d failed" % failures)
	quit(0 if failures == 0 else 1)
