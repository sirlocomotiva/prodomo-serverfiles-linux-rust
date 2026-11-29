class_name exception
## Port of `client/root/exception.py`. Python's `sys.exc_info()` traceback has no GDScript
## counterpart: the text carries the GDScript call stack (empty in a release export) and the
## title. GDScript has no `try`, so a ported `except: exception.Abort(...)` is reached only where
## the port can detect the failure itself (a layout that did not load, a child it lacks).

# Test seam swapped by intro_flow.gd (ADR-0011: direct compiled preload, no PyModules).
@warning_ignore("shadowed_global_identifier")
static var app: Variant = preload("res://modules/app.gd")


# exception.py:1 GetExceptionString
static func GetExceptionString(excTitle: String) -> String:
	var excText := ""
	excText += char(10)
	for traceLine: Dictionary in get_stack():
		excText += "%s(line:%d) %s" % [traceLine.get("source", ""), int(traceLine.get("line", 0)),
			traceLine.get("function", "")]
		excText += char(10)
	excText += char(10)
	excText += "%s - %s:%s" % [excTitle, "Error", "port"]
	excText += char(10)
	return excText


# exception.py:26 Abort: the trace, app.Abort (which quits) and sys.exit.
static func Abort(excTitle: String) -> int:
	var excText := GetExceptionString(excTitle)
	dbg.TraceError(excText)
	app.Abort()
	return 0
