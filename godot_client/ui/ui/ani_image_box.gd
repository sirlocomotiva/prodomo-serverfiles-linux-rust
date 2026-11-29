# Port of `client/root/ui.py` class `AniImageBox` (line 1951).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var endFrameEvent
var endFrameArgs
var eventFunc
var keyFrameEvent
var eventEndFrame
var end_frame_event

# ui.py:1952 AniImageBox.__init__
func _init(layer = "UI"):
	super(layer)
	self.endFrameEvent = null
	self.endFrameArgs = null
	self.eventFunc = {"mouse_click": null, "mouse_over_in": null, "mouse_over_out": null}
	self.eventArgs = {"mouse_click": null, "mouse_over_in": null, "mouse_over_out": null}
	self.keyFrameEvent = null
	self.eventEndFrame = null
	if app.ENABLE_FISH_EVENT:
		self.end_frame_event = null

# ui.py:1967 AniImageBox.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	endFrameEvent = null
	endFrameArgs = null
	eventFunc = null
	eventArgs = null
	keyFrameEvent = null
	eventEndFrame = null
	if app.ENABLE_FISH_EVENT:
		end_frame_event = null

# ui.py:1982 AniImageBox.SetEvent
func SetEvent(func_, ...args: Array):
	var result
	result = self.eventFunc.has(args[0])
	if result:
		self.eventFunc[args[0]] = func_
		self.eventArgs[args[0]] = args
	else:
		print("[ERROR] ui.py SetEvent, Can`t Find has_key : %s" % [args[0]])

# ui.py:1990 AniImageBox.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if self.eventFunc["mouse_click"]:
		self.eventFunc["mouse_click"].callv(self.eventArgs["mouse_click"])

# ui.py:1994 AniImageBox.OnMouseOverIn
func OnMouseOverIn():
	if self.eventFunc["mouse_over_in"]:
		self.eventFunc["mouse_over_in"].callv(self.eventArgs["mouse_over_in"])

# ui.py:1998 AniImageBox.OnMouseOverOut
func OnMouseOverOut():
	if self.eventFunc["mouse_over_out"]:
		self.eventFunc["mouse_over_out"].callv(self.eventArgs["mouse_over_out"])

# ui.py:2002 AniImageBox.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterAniImageBox(self, layer)

# ui.py:2005 AniImageBox.SetDelay
func SetDelay(delay):
	wndMgr.SetDelay(self.hWnd, delay)

# ui.py:2008 AniImageBox.GetDelay
func GetDelay():
	# Defect (latent): `wndMgr.GetDelay` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.GetDelay undefined in Reference client")
	return 0

# ui.py:2011 AniImageBox.AppendImage
func AppendImage(filename):
	wndMgr.AppendImage(self.hWnd, filename)

# ui.py:2014 AniImageBox.AppendImageScale
func AppendImageScale(_filename, _scale_x, _scale_y):
	# Defect (latent): `wndMgr.AppendImageScale` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.AppendImageScale undefined in Reference client")

# ui.py:2017 AniImageBox.SetPercentage
func SetPercentage(curValue, maxValue):
	wndMgr.SetRenderingRect(self.hWnd, 0.0, 0.0, (-1.0) + (float(curValue) / float(maxValue)), 0.0)

# ui.py:2020 AniImageBox.SetScale
func SetScale(xScale, yScale):
	wndMgr.SetAniImgScale(self.hWnd, xScale, yScale)

# ui.py:2023 AniImageBox.SetHorizontalAlignArabic
func SetHorizontalAlignArabic():
	# Defect (latent): `wndMgr.TEXT_HORIZONTAL_ALIGN_ARABIC` is undefined in Reference client.
	wndMgr.SetHorizontalAlign(self.hWnd, wndMgr.TEXT_HORIZONTAL_ALIGN_RIGHT)

# ui.py:2026 AniImageBox.SetHorizontalAlignLeft
func SetHorizontalAlignLeft():
	wndMgr.SetHorizontalAlign(self.hWnd, wndMgr.TEXT_HORIZONTAL_ALIGN_LEFT)

# ui.py:2029 AniImageBox.SetHorizontalAlignRight
func SetHorizontalAlignRight():
	wndMgr.SetHorizontalAlign(self.hWnd, wndMgr.TEXT_HORIZONTAL_ALIGN_RIGHT)

# ui.py:2032 AniImageBox.SetHorizontalAlignCenter
func SetHorizontalAlignCenter():
	wndMgr.SetHorizontalAlign(self.hWnd, wndMgr.TEXT_HORIZONTAL_ALIGN_CENTER)

# ui.py:2035 AniImageBox.SetVerticalAlignTop
func SetVerticalAlignTop():
	wndMgr.SetVerticalAlign(self.hWnd, wndMgr.TEXT_VERTICAL_ALIGN_TOP)

# ui.py:2038 AniImageBox.SetVerticalAlignBottom
func SetVerticalAlignBottom():
	wndMgr.SetVerticalAlign(self.hWnd, wndMgr.TEXT_VERTICAL_ALIGN_BOTTOM)

# ui.py:2041 AniImageBox.SetVerticalAlignCenter
func SetVerticalAlignCenter():
	wndMgr.SetVerticalAlign(self.hWnd, wndMgr.TEXT_VERTICAL_ALIGN_CENTER)

# ui.py:2044 AniImageBox.SetRenderingRect
func SetRenderingRect(left, top, right, bottom):
	wndMgr.SetRenderingRect(self.hWnd, left, top, right, bottom)

# ui.py:2047 AniImageBox.ResetFrame
func ResetFrame():
	wndMgr.ResetFrame(self.hWnd)

# ui.py:2050 AniImageBox.SetEndFrameEvent
func SetEndFrameEvent(event, ...args: Array):
	self.endFrameEvent = event
	self.end_frame_event = event
	self.endFrameArgs = args

# ui.py:2055 AniImageBox.SetOnEndFrame
func SetOnEndFrame(event):
	self.eventEndFrame = event

# ui.py:2058 AniImageBox.OnEndFrame
func OnEndFrame():
	if self.eventEndFrame:
		self.eventEndFrame.call()
	if self.end_frame_event:
		self.end_frame_event.call()

# ui.py:2064 AniImageBox.SetKeyFrameEvent
func SetKeyFrameEvent(event):
	self.keyFrameEvent = event

# ui.py:2067 AniImageBox.OnKeyFrame
func OnKeyFrame(curFrame):
	if self.keyFrameEvent:
		self.keyFrameEvent.call(curFrame)

# ui.py:2072 AniImageBox.SetPercentageWithScale
func SetPercentageWithScale(_curValue, _maxValue):
	# Defect (latent): `wndMgr.SetRenderingRectWithScale` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.SetRenderingRectWithScale undefined in Reference client")
