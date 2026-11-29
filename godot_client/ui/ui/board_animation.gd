# Port of `client/root/ui.py` class `BoardAnimation` (line 7722).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/board.gd"

var mainBoardElement
var animation
var board

# ui.py:7723 BoardAnimation.__init__
func _init(mainBoardElement):
	var x
	var y
	super()
	self.mainBoardElement = mainBoardElement
	var _t1 = self.mainBoardElement.GetGlobalPosition()
	x = _t1[0]
	y = _t1[1]
	self.SetSize(self.mainBoardElement.GetWidth(), self.mainBoardElement.GetHeight())
	self.SetPosition(x, y)
	self.animation = ui.Animation_.new(self, mainBoardElement, 30, 0.01)

# ui.py:7731 BoardAnimation.__del__: Window's _notification already runs for every subclass.

# ui.py:7734 BoardAnimation.Enlarge
func Enlarge():
	self.animation.Enlarge(60, 60, self.mainBoardElement.Show)

# ui.py:7737 BoardAnimation.Shrink
func Shrink():
	self.mainBoardElement.Hide()
	self.animation.Shrink()

# ui.py:7741 BoardAnimation.Destroy
func Destroy():
	self.mainBoardElement = null
	self.board = null

# ui.py:7745 BoardAnimation.OnUpdate
func OnUpdate():
	self.animation.OnUpdate()
