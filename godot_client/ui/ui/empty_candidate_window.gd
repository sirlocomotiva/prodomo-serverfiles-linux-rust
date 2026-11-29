# Port of `client/root/ui.py` class `EmptyCandidateWindow` (line 1287).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"


# ui.py:1288 EmptyCandidateWindow.__init__
func _init():
	super()

# ui.py:1291 EmptyCandidateWindow.__del__ (Defect: its `Window.__init__(self)` re-registered a window while dying; dropped): Window's _notification already runs for every subclass.

# ui.py:1294 EmptyCandidateWindow.Load
func Load():
	pass

# ui.py:1297 EmptyCandidateWindow.SetCandidatePosition
func SetCandidatePosition(x, y, textCount):
	pass

# ui.py:1300 EmptyCandidateWindow.Clear
func Clear():
	pass

# ui.py:1303 EmptyCandidateWindow.Append
func Append(text):
	pass

# ui.py:1306 EmptyCandidateWindow.Refresh
func Refresh():
	pass

# ui.py:1309 EmptyCandidateWindow.Select
func Select():
	pass
