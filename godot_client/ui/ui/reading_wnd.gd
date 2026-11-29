# Port of `client/root/ui.py` class `ReadingWnd` (line 9503).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/bar.gd"

var text

# ui.py:9505 ReadingWnd.__init__
func _init():
	super("TOP_MOST")
	self.__BuildText()
	self.SetSize(80, 19)
	self.Show()

# ui.py:9512 ReadingWnd.__del__: Window's _notification already runs for every subclass.

# ui.py:9515 ReadingWnd.__BuildText
func __BuildText():
	self.text = ui.TextLine_.new()
	self.text.SetParent(self)
	self.text.SetPosition(4, 3)
	self.text.Show()

# ui.py:9521 ReadingWnd.SetText
func SetText(text):
	self.text.SetText(text)

# ui.py:9524 ReadingWnd.SetReadingPosition
func SetReadingPosition(x, y):
	var xPos
	var yPos
	xPos = x + 2
	yPos = (y - self.GetHeight()) - 2
	self.SetPosition(xPos, yPos)

# ui.py:9529 ReadingWnd.SetTextColor
func SetTextColor(color):
	self.text.SetPackedFontColor(color)
