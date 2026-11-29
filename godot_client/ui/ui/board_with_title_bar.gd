# Port of `client/root/ui.py` class `BoardWithTitleBar` (line 4900).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/board.gd"

var titleBar
var titleName
var featherParent

# ui.py:4901 BoardWithTitleBar.Close
func Close():
	pass

# ui.py:4904 BoardWithTitleBar.__init__
func _init():
	var titleBar
	var titleName
	super()
	titleBar = ui.TitleBar.new()
	titleBar.SetParent(self)
	titleBar.MakeTitleBar(0, "red")
	titleBar.SetPosition(8, 7)
	titleBar.Show()
	titleName = ui.TextLine_.new()
	titleName.SetParent(titleBar)
	titleName.SetPosition(0, 4)
	titleName.SetWindowHorizontalAlignCenter()
	titleName.SetHorizontalAlignCenter()
	titleName.Show()
	self.titleBar = titleBar
	self.titleName = titleName
	self.SetCloseEvent(self.Hide)
	self.featherParent = null

# ui.py:4926 BoardWithTitleBar.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	titleBar = null
	titleName = null

# ui.py:4931 BoardWithTitleBar.SetSize
func SetSize(width, height):
	self.titleBar.SetWidth(width - 15)
	super.SetSize(width, height)
	self.titleName.UpdateRect()

# ui.py:4937 BoardWithTitleBar.SetTitleColor
func SetTitleColor(color):
	self.titleName.SetPackedFontColor(color)

# ui.py:4940 BoardWithTitleBar.SetTitleName
func SetTitleName(name):
	self.titleName.SetText(name)

# ui.py:4943 BoardWithTitleBar.SetCloseEvent
func SetCloseEvent(event):
	self.titleBar.SetCloseEvent(event)

# ui.py:4946 BoardWithTitleBar.SetFeatherParent
func SetFeatherParent(parent):
	self.featherParent = parent

# ui.py:4949 BoardWithTitleBar.OnMoveWindow
func OnMoveWindow(x, y):
	if not self.featherParent:
		pass
	else:
		self.featherParent.SetPosition((x - self.GetWidth()) - 10, y)
		self.featherParent.SetTop()
