# Port of `client/root/ui.py` class `ExpandedImageBoxRender` (line 2258).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/image_box_render.gd"


# ui.py:2259 ExpandedImageBoxRender.__init__
func _init(layer = "UI"):
	super(layer)

# ui.py:2262 ExpandedImageBoxRender.__del__: Window's _notification already runs for every subclass.

# ui.py:2265 ExpandedImageBoxRender.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterExpandedImageBox(self, layer)

# ui.py:2268 ExpandedImageBoxRender.SetScale
func SetScale(xScale, yScale):
	wndMgr.SetScale(self.hWnd, xScale, yScale)

# ui.py:2271 ExpandedImageBoxRender.SetOrigin
func SetOrigin(x, y):
	wndMgr.SetOrigin(self.hWnd, x, y)

# ui.py:2274 ExpandedImageBoxRender.SetRotation
func SetRotation(rotation):
	wndMgr.SetRotation(self.hWnd, rotation)

# ui.py:2277 ExpandedImageBoxRender.SetRenderingMode
func SetRenderingMode(mode):
	wndMgr.SetRenderingMode(self.hWnd, mode)

# ui.py:2280 ExpandedImageBoxRender.SetRenderingRect
func SetRenderingRect(left, top, right, bottom):
	wndMgr.SetRenderingRect(self.hWnd, left, top, right, bottom)

# ui.py:2283 ExpandedImageBoxRender.SetClipRect
func SetClipRect(_left, _top, _right, _bottom, _isVertical = false):
	# Defect (latent): `wndMgr.SetClipRect` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.SetClipRect undefined in Reference client")

# ui.py:2286 ExpandedImageBoxRender.SetPercentage
func SetPercentage(curValue, maxValue):
	if maxValue:
		self.SetRenderingRect(0.0, 0.0, (-1.0) + (float(curValue) / float(maxValue)), 0.0)
	else:
		self.SetRenderingRect(0.0, 0.0, 0.0, 0.0)

# ui.py:2292 ExpandedImageBoxRender.GetWidth
func GetWidth():
	return wndMgr.GetWindowWidth(self.hWnd)

# ui.py:2295 ExpandedImageBoxRender.GetHeight
func GetHeight():
	return wndMgr.GetWindowHeight(self.hWnd)
