# Port of `client/root/ui.py` class `Animation` (line 7643).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends RefCounted

# The C++ modules, reached through PyModules at run time (ui/pyscript/py_modules.gd), so that
# a module or function another port has not written yet is a run-time error where Python
# would raise, not a compile error. The names are the modules' own.
@warning_ignore("shadowed_global_identifier")
static var app = PyModules.find("app")
@warning_ignore("shadowed_global_identifier")
static var chr = PyModules.find("chr")
@warning_ignore("shadowed_global_identifier")
static var dbg = PyModules.find("dbg")
@warning_ignore("shadowed_global_identifier")
static var grp = PyModules.find("grp")
@warning_ignore("shadowed_global_identifier")
static var guild = PyModules.find("guild")
@warning_ignore("shadowed_global_identifier")
static var ime = PyModules.find("ime")
@warning_ignore("shadowed_global_identifier")
static var item = PyModules.find("item")
@warning_ignore("shadowed_global_identifier")
static var player = PyModules.find("player")
@warning_ignore("shadowed_global_identifier")
static var privateShop = PyModules.find("privateShop")
@warning_ignore("shadowed_global_identifier")
static var skill = PyModules.find("skill")
@warning_ignore("shadowed_global_identifier")
static var snd = PyModules.find("snd")
@warning_ignore("shadowed_global_identifier")
static var wndMgr = PyModules.find("wndMgr")

var element
var mainElement
var animateTime
var animateSteps
var animateEvent
var animateWidth
var animateCurrentWidth
var animateHeight
var animateCurrentHeight
var animateStartTime
var animateEndEvent

# ui.py:7644 Animation.__init__
func _init(element, mainElement, animateSteps = 20, animateTime = 0.01):
	self.element = element
	self.mainElement = mainElement
	self.animateTime = animateTime
	self.animateSteps = animateSteps
	self.animateEvent = null
	self.animateWidth = 0
	self.animateCurrentWidth = 0
	self.animateHeight = 0
	self.animateCurrentHeight = 0
	self.animateStartTime = 0
	self.animateEndEvent = null

# ui.py:7658 Animation.Destroy
func Destroy():
	self.element = null

# ui.py:7661 Animation.Enlarge
func Enlarge(startWidth = 60, startHeight = 60, endEvent = null):
	self.animateWidth = self.mainElement.GetWidth()
	self.animateCurrentWidth = startWidth
	self.animateHeight = self.mainElement.GetHeight()
	self.animateCurrentHeight = startHeight
	self.animateStartTime = 0
	self.animateEndEvent = endEvent
	self.animateEvent = self.EnlargeEvent
	self.element.SetSize(0, 0)
	self.element.Show()

# ui.py:7675 Animation.Shrink
func Shrink(endWidth = 60, endHeight = 60):
	self.animateWidth = endWidth
	self.animateCurrentWidth = self.mainElement.GetWidth()
	self.animateHeight = endHeight
	self.animateCurrentHeight = self.mainElement.GetHeight()
	self.animateStartTime = 0
	self.animateEvent = self.ShrinkEvent
	self.element.SetSize(self.mainElement.GetWidth(), self.mainElement.GetHeight())
	self.element.Show()

# ui.py:7687 Animation.EnlargeEvent
func EnlargeEvent():
	var x
	var y
	if ((self.animateCurrentWidth + self.animateSteps) < self.animateWidth) and ((self.animateCurrentHeight + self.animateSteps) < self.animateHeight):
		self.animateCurrentWidth += self.animateSteps
		self.animateCurrentHeight += self.animateSteps
		var _t1 = self.mainElement.GetGlobalPosition()
		x = _t1[0]
		y = _t1[1]
		self.element.SetPosition(x + (ui._py.div(self.animateWidth - self.animateCurrentWidth, 2)), y + (ui._py.div(self.animateHeight - self.animateCurrentHeight, 2)))
		self.element.SetSize(self.animateCurrentWidth, self.animateCurrentHeight)
	else:
		self.animateEvent = null
		self.element.Hide()
		if self.animateEndEvent:
			self.animateEndEvent.call()

# ui.py:7703 Animation.ShrinkEvent
func ShrinkEvent():
	var x
	var y
	if ((self.animateCurrentWidth - self.animateSteps) > self.animateWidth) and ((self.animateCurrentHeight - self.animateSteps) > self.animateHeight):
		self.animateCurrentWidth -= self.animateSteps
		self.animateCurrentHeight -= self.animateSteps
		var _t1 = self.mainElement.GetGlobalPosition()
		x = _t1[0]
		y = _t1[1]
		self.element.SetPosition(x + (ui._py.div(self.mainElement.GetWidth() - self.animateCurrentWidth, 2)), y + (ui._py.div(self.mainElement.GetHeight() - self.animateCurrentHeight, 2)))
		self.element.SetSize(self.animateCurrentWidth, self.animateCurrentHeight)
	else:
		self.animateEvent = null
		self.element.Hide()

# ui.py:7716 Animation.OnUpdate
func OnUpdate():
	if self.animateEvent:
		if (self.animateStartTime < ui._py.clock()):
			self.animateStartTime = ui._py.clock() + self.animateTime
			self.animateEvent.call()
