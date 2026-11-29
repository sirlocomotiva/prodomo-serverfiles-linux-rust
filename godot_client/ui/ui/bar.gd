# Port of `client/root/ui.py` class `Bar` (line 2914).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"


# ui.py:2916 Bar.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterBar(self, layer)

# ui.py:2919 Bar.SetColor
func SetColor(color):
	wndMgr.SetColor(self.hWnd, color)
