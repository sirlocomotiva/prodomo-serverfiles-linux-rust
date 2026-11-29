# Port of `client/root/ui.py` class `BorderB` (line 4761).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/board.gd"

var eventFunc

# ui.py:4785 BorderB.__init__
func _init():
	CORNER_WIDTH = 16 # ui.py:4762: BorderB redefines the class attribute; set before the base __init__ reads it
	CORNER_HEIGHT = 16 # ui.py:4763: BorderB redefines the class attribute; set before the base __init__ reads it
	LINE_WIDTH = 16 # ui.py:4764: BorderB redefines the class attribute; set before the base __init__ reads it
	LINE_HEIGHT = 16 # ui.py:4765: BorderB redefines the class attribute; set before the base __init__ reads it
	BASE_PATH = "d:/ymir work/ui/pattern" # ui.py:4767: BorderB redefines the class attribute; set before the base __init__ reads it
	IMAGES = {"CORNER": {0: "border_b_left_top", 1: "border_b_left_bottom", 2: "border_b_right_top", 3: "border_b_right_bottom"}, "BAR": {0: "border_b_left", 1: "border_b_right", 2: "border_b_top", 3: "border_b_bottom"}, "FILL": "border_b_center"} # ui.py:4769: BorderB redefines the class attribute; set before the base __init__ reads it
	super()
	self.eventFunc = {"MOUSE_LEFT_BUTTON_UP": null}
	self.eventArgs = {"MOUSE_LEFT_BUTTON_UP": null}

# ui.py:4795 BorderB.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	eventFunc = null
	eventArgs = null

# ui.py:4800 BorderB.SetSize
func SetSize(width, height):
	super.SetSize(width, height)

# ui.py:4803 BorderB.SetEvent
func SetEvent(func_, ...args: Array):
	var result
	result = self.eventFunc.has(args[0])
	if result:
		self.eventFunc[args[0]] = func_
		self.eventArgs[args[0]] = args
	else:
		print("[ERROR] ui.py SetEvent, Can`t Find has_key : %s" % [args[0]])

# ui.py:4811 BorderB.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if self.eventFunc["MOUSE_LEFT_BUTTON_UP"]:
		self.eventFunc["MOUSE_LEFT_BUTTON_UP"].callv(self.eventArgs["MOUSE_LEFT_BUTTON_UP"])
