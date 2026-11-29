# Port of `client/root/ui.py` class `DragButton` (line 2847).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/button.gd"

var callbackEnable
var eventMove

# ui.py:2848 DragButton.__init__
func _init():
	super()
	self.AddFlag("movable")
	self.callbackEnable = true
	self.eventMove = func(): return null

# ui.py:2855 DragButton.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	eventMove = func(): return null

# ui.py:2860 DragButton.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterDragButton(self, layer)

# ui.py:2863 DragButton.SetMoveEvent
func SetMoveEvent(event):
	self.eventMove = event

# ui.py:2866 DragButton.SetRestrictMovementArea
func SetRestrictMovementArea(x, y, width, height):
	wndMgr.SetRestrictMovementArea(self.hWnd, x, y, width, height)

# ui.py:2869 DragButton.TurnOnCallBack
func TurnOnCallBack():
	self.callbackEnable = true

# ui.py:2872 DragButton.TurnOffCallBack
func TurnOffCallBack():
	self.callbackEnable = false

# ui.py:2875 DragButton.OnMove
func OnMove():
	if self.callbackEnable:
		self.eventMove.call()
