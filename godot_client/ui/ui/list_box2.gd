# Port of `client/root/ui.py` class `ListBox2` (line 7184).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/list_box.gd"

var rowCount
var barWidth
var colCount

# ui.py:7185 ListBox2.__init__
func _init(...args: Array):
	# **kwargs: ui.py passes no keyword through it
	# super(args): GDScript cannot spread an Array into super, so the arity is dispatched.
	match args.size():
		0: super()
		1: super(args[0])
		_: push_error("TypeError: super takes 0 to 1 arguments (%d given)" % (args.size() + 0))
	self.rowCount = 10
	self.barWidth = 0
	self.colCount = 0

# ui.py:7191 ListBox2.SetRowCount
func SetRowCount(rowCount):
	self.rowCount = rowCount

# ui.py:7194 ListBox2.SetSize
func SetSize(width, height):
	super.SetSize(width, height)
	self._RefreshForm()

# ui.py:7198 ListBox2.ClearItem
func ClearItem():
	super.ClearItem()
	self._RefreshForm()

# ui.py:7202 ListBox2.InsertItem
func InsertItem(number, text, ...args: Array):
	# **kwargs: ui.py passes no keyword through it
	# The parent names these parameters; ui.py received them in *args.
	args = [number, text] + args
	# super.InsertItem(args): GDScript cannot spread an Array into super, so the arity is dispatched.
	match args.size():
		2: super.InsertItem(args[0], args[1])
		_: push_error("TypeError: super.InsertItem takes 2 to 2 arguments (%d given)" % (args.size() + 0))
	self._RefreshForm()

# ui.py:7206 ListBox2.OnUpdate
func OnUpdate():
	var mpos
	mpos = wndMgr.GetMousePosition()
	self.overLine = self._CalcPointIndex(mpos)

# ui.py:7210 ListBox2.OnRender
func OnRender():
	var x
	var y
	var pos
	var _t1 = self.GetGlobalPosition()
	x = _t1[0]
	y = _t1[1]
	pos = [x + 2, y]
	if (not ui._py.eq(-1, self.overLine)):
		grp.SetColor(ui.HALF_WHITE_COLOR)
		self._RenderBar(pos, self.overLine)
	if (not ui._py.eq(-1, self.selectedLine)):
		if (self.selectedLine >= self.basePos):
			if ((self.selectedLine - self.basePos) < self.showLineCount):
				grp.SetColor(ui.SELECT_COLOR)
				self._RenderBar(pos, self.selectedLine - self.basePos)

# ui.py:7226 ListBox2._CalcPointIndex
func _CalcPointIndex(mpos):
	var px
	var py
	var gx
	var gy
	var lx
	var ly
	var col
	var row
	var idx
	if self.IsIn():
		var _t1 = mpos
		px = _t1[0]
		py = _t1[1]
		var _t2 = self.GetGlobalPosition()
		gx = _t2[0]
		gy = _t2[1]
		var _t3 = [px - gx, py - gy]
		lx = _t3[0]
		ly = _t3[1]
		col = ui._py.div(lx, self.barWidth)
		row = ui._py.div(ly, self.stepSize)
		idx = (col * self.rowCount) + row
		if (col >= 0) and (col < self.colCount):
			if (row >= 0) and (row < self.rowCount):
				if (idx >= 0) and (idx < len(self.itemList)):
					return idx
	return -1

# ui.py:7242 ListBox2._CalcRenderPos
func _CalcRenderPos(pos, idx):
	var x
	var y
	var row
	var col
	var _t1 = pos
	x = _t1[0]
	y = _t1[1]
	row = ui._py.mod(idx, self.rowCount)
	col = ui._py.div(idx, self.rowCount)
	return [x + (col * self.barWidth), y + (row * self.stepSize)]

# ui.py:7248 ListBox2._RenderBar
func _RenderBar(basePos, idx):
	var x
	var y
	var _t1 = self._CalcRenderPos(basePos, idx)
	x = _t1[0]
	y = _t1[1]
	grp.RenderBar(x, y, self.barWidth - 3, self.stepSize)

# ui.py:7252 ListBox2._LocateItem
func _LocateItem():
	var pos
	var textLine
	var x
	var y
	pos = [0, self.TEMPORARY_PLACE]
	self.showLineCount = 0
	for _i1 in self.itemList:
		textLine = _i1
		var _t2 = self._CalcRenderPos(pos, self.showLineCount)
		x = _t2[0]
		y = _t2[1]
		textLine.SetPosition(x, y)
		textLine.Show()
		self.showLineCount += 1

# ui.py:7263 ListBox2._RefreshForm
func _RefreshForm():
	if ui._py.mod(len(self.itemList), self.rowCount):
		self.colCount = (ui._py.div(len(self.itemList), self.rowCount)) + 1
	else:
		self.colCount = ui._py.div(len(self.itemList), self.rowCount)
	if self.colCount:
		self.barWidth = ui._py.div(self.width, self.colCount)
	else:
		self.barWidth = self.width
