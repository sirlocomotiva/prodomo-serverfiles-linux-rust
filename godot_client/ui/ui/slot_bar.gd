# Port of `client/root/ui.py` class `SlotBar` (line 2930).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"


# ui.py:2932 SlotBar.__init__
func _init():
	super()

# ui.py:2935 SlotBar.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterBar3D(self, layer)
