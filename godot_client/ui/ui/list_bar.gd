# Port of `client/root/ui.py` class `ListBar` (line 3661), defined under `app.ENABLE_QUEST_RENEWAL`.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/button.gd"

var checkbox
var isChecked

# ui.py:3662 ListBar.__init__
func _init():
	super()

# ui.py:3665 ListBar.__del__: Window's _notification already runs for every subclass.

# ui.py:3668 ListBar.MakeListBar
func MakeListBar(width, color):
	var checkbox
	width = max(64, width)
	self.SetWidth(width)
	self.Show()
	checkbox = ui.ImageBox.new()
	checkbox.SetParent(self)
	checkbox.LoadImage("d:/ymir work/ui/quest_re/quest_new.tga")
	checkbox.SetPosition(10, 7)
	checkbox.AddFlag("not_pick")
	checkbox.Show()
	self.checkbox = checkbox
	self.isChecked = false

# ui.py:3682 ListBar.SetWidth
func SetWidth(width):
	self.SetPosition(32, 0)
	self.SetSize(width, 23)

# ui.py:3686 ListBar.CallEvent
func CallEvent():
	self.OnClickEvent()
	super.CallEvent()

# ui.py:3690 ListBar.OnClickEvent
func OnClickEvent():
	self.checkbox.Hide()
	self.isChecked = true

# ui.py:3694 ListBar.SetSlot
func SetSlot(slotIndex, itemIndex, width, height, icon, diffuseColor = [1.0, 1.0, 1.0, 1.0]):
	wndMgr.SetSlot(self.hWnd, slotIndex, itemIndex, width, height, icon, diffuseColor)
