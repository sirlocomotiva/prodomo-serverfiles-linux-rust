# Port of `client/root/ui.py` class `GridSlotWindow` (line 3402).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/slot_window.gd"

var startIndex

# ui.py:3404 GridSlotWindow.__init__
func _init():
	super()
	self.startIndex = 0

# ui.py:3409 GridSlotWindow.__del__: Window's _notification already runs for every subclass.

# ui.py:3412 GridSlotWindow.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterGridSlotWindow(self, layer)

# ui.py:3415 GridSlotWindow.ArrangeSlot
func ArrangeSlot(StartIndex, xCount, yCount, xSize, ySize, xBlank, yBlank):
	self.startIndex = StartIndex
	wndMgr.ArrangeSlot(self.hWnd, StartIndex, xCount, yCount, xSize, ySize, xBlank, yBlank)
	self.startIndex = StartIndex

# ui.py:3422 GridSlotWindow.GetStartIndex
func GetStartIndex():
	return self.startIndex
