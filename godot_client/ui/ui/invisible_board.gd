# Port of `client/root/ui.py` class `InvisibleBoard` (line 4723).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var CORNER_WIDTH = 32 # ui.py:4724
var CORNER_HEIGHT = 32 # ui.py:4725
var LINE_WIDTH = 128 # ui.py:4726
var LINE_HEIGHT = 128 # ui.py:4727
var LT = 0 # ui.py:4729
var LB = 1 # ui.py:4730
var RT = 2 # ui.py:4731
var RB = 3 # ui.py:4732
var L = 0 # ui.py:4733
var R = 1 # ui.py:4734
var T = 2 # ui.py:4735
var B = 3 # ui.py:4736
var skipMaxCheck
var Corners
var Lines
var Base

# ui.py:4739 InvisibleBoard.__init__
func _init(layer = "UI"):
	super(layer)
	self.skipMaxCheck = false
	self.MakeBoard()

# ui.py:4745 InvisibleBoard.MakeBoard
func MakeBoard():
	self.Corners = []
	self.Lines = []
	self.Base = null

# ui.py:4750 InvisibleBoard.__del__: Window's _notification already runs for every subclass.

# ui.py:4753 InvisibleBoard.SetSize
func SetSize(width, height):
	if not self.skipMaxCheck:
		width = max(self.CORNER_WIDTH * 2, width)
		height = max(self.CORNER_HEIGHT * 2, height)
	super.SetSize(width, height)
