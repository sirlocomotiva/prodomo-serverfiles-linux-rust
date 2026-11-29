# Port of `client/root/ui.py` class `NumberLine` (line 2879).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"


# ui.py:2881 NumberLine.__init__
func _init(layer = "UI"):
	super(layer)

# ui.py:2884 NumberLine.__del__: Window's _notification already runs for every subclass.

# ui.py:2887 NumberLine.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterNumberLine(self, layer)

# ui.py:2890 NumberLine.SetHorizontalAlignCenter
func SetHorizontalAlignCenter():
	wndMgr.SetNumberHorizontalAlignCenter(self.hWnd)

# ui.py:2893 NumberLine.SetHorizontalAlignRight
func SetHorizontalAlignRight():
	wndMgr.SetNumberHorizontalAlignRight(self.hWnd)

# ui.py:2896 NumberLine.SetPath
func SetPath(path):
	wndMgr.SetPath(self.hWnd, path)

# ui.py:2899 NumberLine.SetNumber
func SetNumber(number):
	wndMgr.SetNumber(self.hWnd, number)
