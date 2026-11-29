# Port of `client/root/ui.py` class `RadioButton` (line 2729).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/button.gd"


# ui.py:2730 RadioButton.__init__
func _init():
	super()

# ui.py:2733 RadioButton.__del__: Window's _notification already runs for every subclass.

# ui.py:2736 RadioButton.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterRadioButton(self, layer)
