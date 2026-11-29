# Port of `client/root/ui.py` class `ToggleButton` (line 2806).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/button.gd"

var eventUp
var eventDown
var eventUpArgs
var eventDownArgs

# ui.py:2807 ToggleButton.__init__
func _init():
	super()
	self.eventUp = null
	self.eventDown = null
	self.eventUpArgs = null
	self.eventDownArgs = null

# ui.py:2816 ToggleButton.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	eventUp = null
	eventDown = null

# ui.py:2822 ToggleButton.SetToggleUpEvent
func SetToggleUpEvent(event, ...args: Array):
	self.eventUp = event
	self.eventUpArgs = args

# ui.py:2826 ToggleButton.SetToggleDownEvent
func SetToggleDownEvent(event, ...args: Array):
	self.eventDown = event
	self.eventDownArgs = args

# ui.py:2830 ToggleButton.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterToggleButton(self, layer)

# ui.py:2833 ToggleButton.OnToggleUp
func OnToggleUp():
	if self.eventUp:
		if self.eventUpArgs:
			self.eventUp.callv(self.eventUpArgs)
		else:
			self.eventUp.call()

# ui.py:2840 ToggleButton.OnToggleDown
func OnToggleDown():
	if self.eventDown:
		if self.eventDownArgs:
			self.eventDown.callv(self.eventDownArgs)
		else:
			self.eventDown.call()
