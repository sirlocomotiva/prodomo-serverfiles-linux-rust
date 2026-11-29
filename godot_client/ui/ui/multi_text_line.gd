# Port of `client/root/ui.py` class `MultiTextLine` (line 1210).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

const RETURN_STRING = "[ENTER]" # ui.py:1212
var LINE_HEIGHT = 12 # ui.py:1213
var lines
var alignCenter
var text

# ui.py:1215 MultiTextLine.__init__
func _init():
	super()
	self.lines = []
	self.alignCenter = false
	self.text = ""

# ui.py:1221 MultiTextLine.__del__ (Defect: its `Window.__init__(self)` re-registered a window while dying; dropped): Window's _notification already runs for every subclass.

# ui.py:1224 MultiTextLine.SetWidth
func SetWidth(width):
	self.SetSize(width, self.GetHeight())
	self.SetText(self.GetText())

# ui.py:1228 MultiTextLine.NewTextLine
func NewTextLine():
	var line
	line = ui.TextLine_.new()
	line.SetParent(self)
	line.SetPosition(0, len(self.lines) * self.LINE_HEIGHT)
	if (ui._py.eq(self.alignCenter, true)):
		line.SetWindowHorizontalAlignCenter()
		line.SetHorizontalAlignCenter()
	line.Show()
	self.lines.append(line)
	return self.lines[len(self.lines) - 1]

# ui.py:1240 MultiTextLine.Clear
func Clear():
	self.text = ""
	self.lines = []

# ui.py:1244 MultiTextLine.SetTextHorizontalAlignCenter
func SetTextHorizontalAlignCenter():
	self.alignCenter = true
	self.SetText(self.GetText())

# ui.py:1248 MultiTextLine.SetText
func SetText(text):
	var line
	var pos
	var newStartPos
	var newLine
	self.Clear()
	self.text = text
	line = self.NewTextLine()
	pos = 0
	newStartPos = 0
	while (pos < len(text)):
		line.SetText(ui._py.slice(text, 0, pos + 1))
		newLine = false
		if (len(text) >= (pos + len(self.RETURN_STRING))):
			if (ui._py.eq(ui._py.slice(text, pos, pos + len(self.RETURN_STRING)), self.RETURN_STRING)):
				newLine = true
				newStartPos = pos + len(self.RETURN_STRING)
		if (ui._py.eq(newLine, false)) and (pos > 0):
			if (line.GetTextWidth() > self.GetWidth()):
				newLine = true
				newStartPos = pos
		if (ui._py.eq(newLine, true)):
			line.SetText(ui._py.slice(text, 0, pos))
			line = self.NewTextLine()
			text = ui._py.slice(text, newStartPos, null)
			if (ui._py.eq(ui._py.slice(text, 0, 1), " ")):
				text = ui._py.slice(text, 1, null)
			pos = 0
		else:
			pos += 1
	self.SetSize(self.GetWidth(), len(self.lines) * self.LINE_HEIGHT)

# ui.py:1282 MultiTextLine.GetText
func GetText():
	return self.text
