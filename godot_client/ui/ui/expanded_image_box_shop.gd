# Port of `client/root/ui.py` class `ExpandedImageBoxShop` (line 2195).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/image_box_shop.gd"

var eventFunc

# ui.py:2196 ExpandedImageBoxShop.__init__
func _init(layer = "UI"):
	super(layer)
	self.eventFunc = null
	self.eventArgs = null

# ui.py:2201 ExpandedImageBoxShop.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	eventFunc = null
	eventArgs = null

# ui.py:2206 ExpandedImageBoxShop.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if self.eventFunc:
		self.eventFunc.callv(self.eventArgs)

# ui.py:2210 ExpandedImageBoxShop.SAFE_SetEvent
func SAFE_SetEvent(func_, ...args: Array):
	self.eventFunc = func_
	self.eventArgs = args

# ui.py:2214 ExpandedImageBoxShop.SetEvent
func SetEvent(func_, ...args: Array):
	self.eventFunc = func_
	self.eventArgs = args

# ui.py:2218 ExpandedImageBoxShop.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterExpandedImageBox(self, layer)

# ui.py:2221 ExpandedImageBoxShop.SetScale
func SetScale(xScale, yScale):
	wndMgr.SetScale(self.hWnd, xScale, yScale)

# ui.py:2224 ExpandedImageBoxShop.SetOrigin
func SetOrigin(x, y):
	wndMgr.SetOrigin(self.hWnd, x, y)

# ui.py:2227 ExpandedImageBoxShop.SetRotation
func SetRotation(rotation):
	wndMgr.SetRotation(self.hWnd, rotation)

# ui.py:2230 ExpandedImageBoxShop.SetRenderingMode
func SetRenderingMode(mode):
	wndMgr.SetRenderingMode(self.hWnd, mode)

# ui.py:2236 ExpandedImageBoxShop.SetRenderingRect; redefines ui.py:2233, which is dead
func SetRenderingRect(left, top, right, bottom):
	wndMgr.SetRenderingRect(self.hWnd, left, top, right, bottom)

# ui.py:2239 ExpandedImageBoxShop.SetClipRect
func SetClipRect(_left, _top, _right, _bottom, _isVertical = false):
	# Defect (latent): `wndMgr.SetClipRect` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.SetClipRect undefined in Reference client")

# ui.py:2242 ExpandedImageBoxShop.SetPercentage
func SetPercentage(curValue, maxValue):
	if maxValue:
		self.SetRenderingRect(0.0, 0.0, (-1.0) + (float(curValue) / float(maxValue)), 0.0)
	else:
		self.SetRenderingRect(0.0, 0.0, 0.0, 0.0)

# ui.py:2248 ExpandedImageBoxShop.GetWidth
func GetWidth():
	return wndMgr.GetWindowWidth(self.hWnd)

# ui.py:2251 ExpandedImageBoxShop.GetHeight
func GetHeight():
	return wndMgr.GetWindowHeight(self.hWnd)

# ui.py:2254 ExpandedImageBoxShop.SetOnMouseLeftButtonUpEvent
func SetOnMouseLeftButtonUpEvent(event, ...args: Array):
	self.eventFunc = event
	self.eventArgs = args
