# Port of `client/root/ui.py` class `BoxedBoard` (line 4474).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

const BORDER_TOP = 0 # ui.py:4475
const BORDER_RIGHT = 1 # ui.py:4476
const BORDER_BOTTOM = 2 # ui.py:4477
const BORDER_LEFT = 3 # ui.py:4478
var DEFAULT_BORDER_COLOR = grp.GenerateColor(0.3, 0.3, 0.3, 0.8) # ui.py:4480
var DEFAULT_BASE_COLOR = grp.GenerateColor(0, 0, 0, 0.5) # ui.py:4481
var borderSize
var borders
var base

# ui.py:4483 BoxedBoard.__init__
func _init():
	var border
	super()
	self.borderSize = 1
	self.borders = [ui.Bar.new(), ui.Bar.new(), ui.Bar.new(), ui.Bar.new()]
	for _i1 in self.borders:
		border = _i1
		border.SetParent(self)
		border.AddFlag("not_pick")
		border.Show()
	self.base = ui.Bar.new()
	self.base.SetParent(self)
	self.base.AddFlag("not_pick")
	self.base.Show()
	self.SetBorderColor(self.DEFAULT_BORDER_COLOR)
	self.SetBaseColor(self.DEFAULT_BASE_COLOR)

# ui.py:4511 BoxedBoard.__del__: `self.Destroy()`. No subclass overrides Destroy, so its body
# (ui.py:4515, Window.Destroy is `pass`) is inlined: Godot refuses a method call on an object it
# is freeing.
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	borders.clear()
	base = null

# ui.py:4515 BoxedBoard.Destroy
func Destroy():
	self.borders.clear()
	self.base = null
	super.Destroy()

# ui.py:4521 BoxedBoard.SetBorderColor
func SetBorderColor(color):
	var border
	for _i1 in self.borders:
		border = _i1
		border.SetColor(color)

# ui.py:4525 BoxedBoard.SetBorderSize
func SetBorderSize(borderSize):
	self.borderSize = borderSize
	self.SetSize(self.GetWidth(), self.GetHeight())

# ui.py:4529 BoxedBoard.SetBaseColor
func SetBaseColor(color):
	self.base.SetColor(color)

# ui.py:4532 BoxedBoard.SetSize
func SetSize(width, height):
	width = max(width, (2 * self.borderSize) + 1)
	height = max(height, (2 * self.borderSize) + 1)
	super.SetSize(width, height)
	self.UpdateBoard()

# ui.py:4539 BoxedBoard.UpdateBoard
func UpdateBoard():
	var width
	var height
	var top
	var right
	var bottom
	var left
	width = self.GetWidth()
	height = self.GetHeight()
	var _t1 = self.borders
	top = _t1[0]
	right = _t1[1]
	bottom = _t1[2]
	left = _t1[3]
	top.SetSize(width - self.borderSize, self.borderSize)
	right.SetSize(self.borderSize, height - self.borderSize)
	right.SetPosition(width - self.borderSize, 0)
	bottom.SetSize(width - self.borderSize, self.borderSize)
	bottom.SetPosition(self.borderSize, height - self.borderSize)
	left.SetSize(self.borderSize, height - self.borderSize)
	left.SetPosition(0, self.borderSize)
	self.base.SetSize(width - (2 * self.borderSize), height - (2 * self.borderSize))
	self.base.SetPosition(self.borderSize, self.borderSize)
