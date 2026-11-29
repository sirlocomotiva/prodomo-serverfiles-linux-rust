# Port of `client/root/networkmodule.py` class `DebugWindow` (line 443): the layout debug window
# MainStream.SetLoginPhase opens instead of the login window when
# `constInfo.ENABLE_UI_DEBUG_WINDOW` is set (it is not: constinfo.py:27). It reloads
# `DebugWindow.py` from the client's working folder every second and shows the mouse position
# and a measured rectangle.
#
# Differences the port cannot avoid:
# - `open("DebugWindow.py", "rb")` read the file from the client's working folder; the port reads
#   it from the project folder in the editor and from the executable's folder in an export.
# - `child.OnMouseLeftButtonDown = f` replaced the handler on each instance. The port sets the
#   window's mouse-down and mouse-up events (ui.py:371, :454), which Window's own handlers call;
#   a class that defines its own handler (Button) keeps it.
extends "res://ui/ui/script_window.gd"

@warning_ignore("shadowed_global_identifier")
static var net = PyModules.find("net")

var stream
var autoUpdate
var lastUpdate
var debugUpdate
var hideTipUI
var squares
var mousePress
var blackboard
var infotips
var updatetips
var debugtips
var squaretips
var squarebox


# networkmodule.py:444 DebugWindow.__init__
func _init(stream_):
	super()
	net.SetPhaseWindow(net.PHASE_WINDOW_LOGIN, self)
	net.SetAccountConnectorHandler(self)
	self.stream = stream_
	# extra
	self.autoUpdate = true
	self.lastUpdate = 0
	self.debugUpdate = 0
	self.hideTipUI = false
	self.squares = [[0, 0], [0, 0]]
	self.mousePress = false


# networkmodule.py:457 DebugWindow.__del__
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE:
		net.ClearPhaseWindow(net.PHASE_WINDOW_LOGIN, self)
		net.SetAccountConnectorHandler(0)


# networkmodule.py:462 DebugWindow.LoadDefaultWindow
func LoadDefaultWindow():
	self.blackboard = ui.Bar.new("GAME") #bottom ui
	self.blackboard.AddFlag("attach")
	self.blackboard.SetPosition(0, 0)
	self.blackboard.SetSize(wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight())
	self.blackboard.SetColor(0xFF7f7f7f) #0xFF000000)
	self.blackboard.Show()
	self.infotips = ui.TextLine_.new()
	self.infotips.SetParent(self.blackboard)
	self.infotips.SetPackedFontColor(0xFFffaaaa)
	self.infotips.SetOutline()
	self.infotips.SetFontName("Arial:24")
	self.infotips.SetText("F5 MANUAL-REFRESH - F6 AUTOMATIC-REFRESH - F7 HIDE TIPS")
	self.infotips.SetPosition(ui._py.div(wndMgr.GetScreenWidth(), 2) - ui._py.div(self.infotips.GetTextSize()[0], 2), 20)
	self.infotips.Show()
	self.updatetips = ui.TextLine_.new()
	self.updatetips.SetParent(self.blackboard)
	self.updatetips.SetPackedFontColor(0xFFff6666)
	self.updatetips.SetOutline()
	self.updatetips.SetFontName("Arial:20")
	self.updatetips.SetText("AUTOREFRESH STATUS: %s" % ("ON" if self.autoUpdate else "OFF"))
	self.updatetips.SetPosition(ui._py.div(wndMgr.GetScreenWidth(), 2) - ui._py.div(self.updatetips.GetTextSize()[0], 2), 40)
	self.updatetips.Show()
	self.debugtips = ui.TextLine_.new()
	self.debugtips.SetParent(self.blackboard)
	self.debugtips.SetPackedFontColor(0xFF66ff66)
	self.debugtips.SetOutline()
	self.debugtips.SetFontName("Arial:20")
	self.debugtips.SetText("ScreenWidth {}, ScreenHeight {}, MouseX {}, MouseY {}")
	self.debugtips.SetPosition(ui._py.div(wndMgr.GetScreenWidth(), 2) - ui._py.div(self.debugtips.GetTextSize()[0], 2), 60)
	self.debugtips.Show()
	self.squaretips = ui.TextLine_.new()
	self.squaretips.SetParent(self.blackboard)
	self.squaretips.SetPackedFontColor(0xFF6666ff)
	self.squaretips.SetOutline()
	self.squaretips.SetFontName("Arial:20")
	self.squaretips.SetText("Selected Box: Pos [xxx,xxx],[xxx,xxx] Size [xxx,xxx]")
	self.squaretips.SetPosition(ui._py.div(wndMgr.GetScreenWidth(), 2) - ui._py.div(self.squaretips.GetTextSize()[0], 2), 80)
	self.squaretips.Hide()
	self.squarebox = ui.Box.new("CURTAIN") #top ui
	self.squarebox.AddFlag("attach")
	self.squarebox.SetPosition(0, 0)
	self.squarebox.SetSize(10, 10)
	self.squarebox.SetColor(0xFF6666ff)
	self.squarebox.Hide()
	self.blackboard.SetMouseLeftButtonDownEvent(self.OnMouseLeftButtonDown)
	self.blackboard.SetMouseLeftButtonUpEvent(self.OnMouseLeftButtonUp)


# networkmodule.py:514 DebugWindow.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var mouse = wndMgr.GetMousePosition()
	var board = self.blackboard.GetGlobalPosition()
	var realX = mouse[0] - board[0]
	var realY = mouse[1] - board[1]
	if realX < 0 or realX > wndMgr.GetScreenWidth():
		return false
	if realY < 0 or realY > wndMgr.GetScreenHeight():
		return false
	self.squares[0] = [realX, realY]
	self.squares[1] = [0, 0]
	self.mousePress = true


# networkmodule.py:526 DebugWindow.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	var run = func():
		var mouse = wndMgr.GetMousePosition()
		var board = self.blackboard.GetGlobalPosition()
		var realX = mouse[0] - board[0]
		var realY = mouse[1] - board[1]
		if realX < 0 or realX > wndMgr.GetScreenWidth():
			self.squares[1] = [0, 0]
			return false
		if realY < 0 or realY > wndMgr.GetScreenHeight():
			self.squares[1] = [0, 0]
			return false
		self.squares[1] = [realX, realY]
		if self.squares[0] == self.squares[1]:
			self.squares[1] = [0, 0]
	run.call()
	self.mousePress = false
	self.RefreshSquareBox()


# networkmodule.py:545 DebugWindow.RefreshDebugInfo
func RefreshDebugInfo():
	var mouse = wndMgr.GetMousePosition()
	var board = self.blackboard.GetGlobalPosition()
	self.debugtips.SetText("ScreenWidth %d, ScreenHeight %d, X %d, Y %d" % [
		wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight(), mouse[0] - board[0], mouse[1] - board[1]
	])


# networkmodule.py:552 DebugWindow.RefreshSquareBox. Python compares the two points as lists
# (x first, then y) to order them.
func RefreshSquareBox():
	var squares_ = [self.squares[0].duplicate(), self.squares[1].duplicate()]
	if squares_[0] != [0, 0] and squares_[1] != [0, 0]:
		if squares_[0][0] > squares_[1][0] or (squares_[0][0] == squares_[1][0] and squares_[0][1] > squares_[1][1]):
			var t = squares_[0]
			squares_[0] = squares_[1]
			squares_[1] = t
		var sizes = []
		for i in range(len(squares_[0])):
			sizes.append(squares_[1][i] - squares_[0][i])
		self.squarebox.SetPosition(squares_[0][0], squares_[0][1])
		self.squarebox.SetSize(sizes[0], sizes[1])
		self.squarebox.Show()
		self.squaretips.SetText("Selected Box: Pos %s Des %s Size %s" % [_PyList(squares_[0]), _PyList(squares_[1]), _PyList(sizes)])
		self.squaretips.Show()
	else:
		self.squarebox.Hide()
		self.squaretips.Hide()


# `str(list)` of a list of ints: "[1, 2]".
static func _PyList(values: Array) -> String:
	var parts := PackedStringArray()
	for v in values:
		parts.append(str(v))
	return "[" + ", ".join(parts) + "]"


# The folder `open("DebugWindow.py")` read from (see the file comment).
static func _ClientDir() -> String:
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path("res://")
	return OS.get_executable_path().get_base_dir()


# networkmodule.py:568 DebugWindow.LoadWindow: any error is written, not raised.
func LoadWindow():
	var path := _ClientDir().path_join("DebugWindow.py")
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		dbg.TraceError("MakeWindow::LoadWindow Error: [Errno 2] No such file or directory: 'DebugWindow.py'")
		return
	var pyScrLoader = ui.PythonScriptLoader.new()
	pyScrLoader.LoadScriptData(self, f.get_buffer(f.get_length()).get_string_from_utf8())


# networkmodule.py:575 DebugWindow.Open
func Open():
	self.SetSize(wndMgr.GetScreenWidth(), wndMgr.GetScreenHeight())
	self.SetWindowName("MakeWindow")
	# load default ui
	self.LoadDefaultWindow()
	self.LoadWindow()
	self.Show()
	app.ShowCursor()


# networkmodule.py:584 DebugWindow.Close
func Close():
	ime.ClearExceptKey()
	app.HideCursor()


# networkmodule.py:588 DebugWindow.OnPressExitKey
func OnPressExitKey():
	if self.stream.popupWindow:
		self.stream.popupWindow.Close()
	self.stream.SetPhaseWindow(0)
	return true


# networkmodule.py:594 DebugWindow.Refresh
func Refresh():
	self.ClearDictionary()
	self.Children = []
	self.LoadWindow()

	var SetOnMouseChildren := func(child, recurse: Callable):
		if child is Object and child.has_method("SetMouseLeftButtonDownEvent"):
			child.SetMouseLeftButtonDownEvent(self.OnMouseLeftButtonDown)
			child.SetMouseLeftButtonUpEvent(self.OnMouseLeftButtonUp)
		var children = child.get("Children") if child is Object else null
		if typeof(children) == TYPE_ARRAY:
			for child2 in children:
				recurse.call(child2, recurse)
	SetOnMouseChildren.call(self, SetOnMouseChildren)


# networkmodule.py:606 DebugWindow.OnKeyDown
func OnKeyDown(key):
	if ui._py.eq(app.DIK_F5, key):
		self.Refresh()
	elif ui._py.eq(app.DIK_F6, key):
		self.autoUpdate = not self.autoUpdate
		self.updatetips.SetText("AUTOREFRESH STATUS: %s" % ("ON" if self.autoUpdate else "OFF"))
		dbg.LogBox("AutoUpdate %s" % ("activated" if self.autoUpdate else "disabled"))
	elif ui._py.eq(app.DIK_F7, key):
		self.hideTipUI = not self.hideTipUI
		if self.hideTipUI:
			self.infotips.Hide()
			self.updatetips.Hide()
			self.debugtips.Hide()
			self.squaretips.Hide()
			self.squaretips.Hide()
		else:
			self.infotips.Show()
			self.updatetips.Show()
			self.debugtips.Show()
			self.squaretips.Show()
	return true


# networkmodule.py:626 DebugWindow.OnUpdate
func OnUpdate():
	if self.autoUpdate:
		if self.lastUpdate < ui._py.clock():
			self.Refresh()
			self.lastUpdate = ui._py.clock() + 1
	if self.debugUpdate < ui._py.clock():
		self.debugUpdate = ui._py.clock() + 0.05
		self.RefreshDebugInfo()
		if self.mousePress:
			var mouse = wndMgr.GetMousePosition()
			var board = self.blackboard.GetGlobalPosition()
			var realX = mouse[0] - board[0]
			var realY = mouse[1] - board[1]
			self.squares[1] = [realX, realY]
			self.RefreshSquareBox()
	return true
