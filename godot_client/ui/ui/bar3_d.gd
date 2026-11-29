# Port of `client/root/ui.py` class `Bar3D` (line 2939).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"


# ui.py:2941 Bar3D.__init__
func _init():
	super()

# ui.py:2944 Bar3D.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterBar3D(self, layer)

# ui.py:2947 Bar3D.SetColor
func SetColor(left, right, center):
	wndMgr.SetColor(self.hWnd, left, right, center)
