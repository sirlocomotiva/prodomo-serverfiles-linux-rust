# Port of `client/root/ui.py` class `ScriptWindow` (line 7619).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var Children
var ElementDictionary

# ui.py:7620 ScriptWindow.__init__
func _init(layer = "UI"):
	super(layer)
	self.Children = []
	self.ElementDictionary = {}

# ui.py:7624 ScriptWindow.__del__: Window's _notification already runs for every subclass.

# ui.py:7627 ScriptWindow.ClearDictionary
func ClearDictionary():
	self.Children = []
	self.ElementDictionary = {}

# ui.py:7630 ScriptWindow.InsertChild
func InsertChild(name, child):
	self.ElementDictionary[name] = child

# ui.py:7633 ScriptWindow.IsChild
func IsChild(name):
	return self.ElementDictionary.has(name)

# ui.py:7635 ScriptWindow.GetChild
func GetChild(name):
	return self.ElementDictionary[name]

# ui.py:7638 ScriptWindow.GetChild2
func GetChild2(name):
	return self.ElementDictionary.get(name, null)
