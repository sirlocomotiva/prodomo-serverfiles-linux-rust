# Port of `client/root/ui.py` class `ExpandedImageBox` (line 1900).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/image_box.gd"


# ui.py:1901 ExpandedImageBox.__init__
func _init(layer = "UI"):
	super(layer)

# ui.py:1904 ExpandedImageBox.__del__: Window's _notification already runs for every subclass.

# ui.py:1907 ExpandedImageBox.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterExpandedImageBox(self, layer)

# ui.py:1910 ExpandedImageBox.SetScale
func SetScale(xScale, yScale):
	wndMgr.SetScale(self.hWnd, xScale, yScale)

# ui.py:1913 ExpandedImageBox.SetOrigin
func SetOrigin(x, y):
	wndMgr.SetOrigin(self.hWnd, x, y)

# ui.py:1916 ExpandedImageBox.SetRotation
func SetRotation(rotation):
	wndMgr.SetRotation(self.hWnd, rotation)

# ui.py:1919 ExpandedImageBox.SetRenderingMode
func SetRenderingMode(mode):
	wndMgr.SetRenderingMode(self.hWnd, mode)

# ui.py:1926 ExpandedImageBox.SetRenderingRect; redefines ui.py:1922, which is dead
func SetRenderingRect(left, top, right, bottom):
	wndMgr.SetRenderingRect(self.hWnd, left, top, right, bottom)

# ui.py:1930 ExpandedImageBox.SetClipRect
func SetClipRect(_left, _top, _right, _bottom, _isVertical = false):
	# Defect (latent): `wndMgr.SetClipRect` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.SetClipRect undefined in Reference client")

# ui.py:1933 ExpandedImageBox.SetPercentage
func SetPercentage(curValue, maxValue):
	if maxValue:
		self.SetRenderingRect(0.0, 0.0, (-1.0) + (float(curValue) / float(maxValue)), 0.0)
	else:
		self.SetRenderingRect(0.0, 0.0, 0.0, 0.0)

# ui.py:1939 ExpandedImageBox.GetWidth
func GetWidth():
	return wndMgr.GetWindowWidth(self.hWnd)

# ui.py:1942 ExpandedImageBox.GetHeight
func GetHeight():
	return wndMgr.GetWindowHeight(self.hWnd)
