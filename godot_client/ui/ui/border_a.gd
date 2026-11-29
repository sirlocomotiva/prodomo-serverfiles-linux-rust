# Port of `client/root/ui.py` class `BorderA` (line 4441), the live definition: ui.py also defines it at line(s) 4344, which the later definition replaces.
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/board.gd"


# ui.py:4464 BorderA.__init__
func _init(layer = "UI"):
	CORNER_WIDTH = 16 # ui.py:4442: BorderA redefines the class attribute; set before the base __init__ reads it
	CORNER_HEIGHT = 16 # ui.py:4443: BorderA redefines the class attribute; set before the base __init__ reads it
	LINE_WIDTH = 16 # ui.py:4444: BorderA redefines the class attribute; set before the base __init__ reads it
	LINE_HEIGHT = 16 # ui.py:4445: BorderA redefines the class attribute; set before the base __init__ reads it
	BASE_PATH = "d:/ymir work/ui/pattern" # ui.py:4447: BorderA redefines the class attribute; set before the base __init__ reads it
	IMAGES = {"CORNER": {0: "border_a_left_top", 1: "border_a_left_bottom", 2: "border_a_right_top", 3: "border_a_right_bottom"}, "BAR": {0: "border_a_left", 1: "border_a_right", 2: "border_a_top", 3: "border_a_bottom"}, "FILL": "border_a_center"} # ui.py:4448: BorderA redefines the class attribute; set before the base __init__ reads it
	super(layer)

# ui.py:4467 BorderA.__del__: Window's _notification already runs for every subclass.

# ui.py:4470 BorderA.SetSize
func SetSize(width, height):
	super.SetSize(width, height)
