class_name introLogo
## Port of `client/root/intrologo.py`: the logo window `MainStream.SetLogoPhase` opens when the
## client starts (`prototype.py:52`). Its videos never run in the Reference client
## (`app.OnLogoUpdate` is always 0), so its first update moves on to the login phase.

@warning_ignore("shadowed_global_identifier")
static var app = PyModules.find("app")

const LogoWindow = preload("res://ui/introLogo/logo_window.gd") # intrologo.py:13

# intrologo.py:11, run when the module is first imported.
static var _imported := _module_level()


static func _module_level() -> bool:
	app.SetGuildMarkPath("test")
	return true
