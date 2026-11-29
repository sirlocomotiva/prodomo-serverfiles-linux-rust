# Port of `client/root/ui.py` class `ImageBoxF` (line 1801).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var eventFunc
var name

# ui.py:1802 ImageBoxF.__init__
func _init(layer = "UI"):
	super(layer)
	self.eventDict = {}
	self.eventFunc = {"MOUSE_LEFT_BUTTON_UP": null, "MOUSE_LEFT_BUTTON_DOWN": null, "MOUSE_RIGHT_BUTTON_UP": null, "MOUSE_RIGHT_BUTTON_DOWN": null, "MOUSE_OVER_IN": null, "MOUSE_OVER_OUT": null}
	self.eventArgs = {"MOUSE_LEFT_BUTTON_UP": null, "MOUSE_LEFT_BUTTON_DOWN": null, "MOUSE_RIGHT_BUTTON_UP": null, "MOUSE_RIGHT_BUTTON_DOWN": null, "MOUSE_OVER_IN": null, "MOUSE_OVER_OUT": null}

# ui.py:1823 ImageBoxF.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	eventFunc = null
	eventArgs = null

# ui.py:1828 ImageBoxF.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterImageBox(self, layer)

# ui.py:1831 ImageBoxF.LoadImage
func LoadImage(imageName):
	self.name = imageName
	wndMgr.LoadImage(self.hWnd, imageName)

# ui.py:1835 ImageBoxF.GetImageName
func GetImageName():
	return self.name

# ui.py:1838 ImageBoxF.SetAlpha
func SetAlpha(alpha):
	wndMgr.SetDiffuseColor(self.hWnd, 1.0, 1.0, 1.0, alpha)

# ui.py:1841 ImageBoxF.SetColor
func SetColor(r, g, b, a):
	wndMgr.SetDiffuseColor(self.hWnd, r, g, b, a)

# ui.py:1844 ImageBoxF.GetWidth
func GetWidth():
	return wndMgr.GetWidth(self.hWnd)

# ui.py:1847 ImageBoxF.GetHeight
func GetHeight():
	return wndMgr.GetHeight(self.hWnd)

# ui.py:1850 ImageBoxF.SetEvent
func SetEvent(func_, ...args: Array):
	var result
	result = self.eventFunc.has(args[0])
	if result:
		self.eventFunc[args[0]] = func_
		self.eventArgs[args[0]] = args
	else:
		print("[ERROR] ui.py SetEvent, Can`t Find has_key : %s" % [args[0]])

# ui.py:1858 ImageBoxF.SAFE_SetEvent
func SAFE_SetEvent(func_, ...args: Array):
	var result
	result = self.eventFunc.has(args[0])
	if result:
		self.eventFunc[args[0]] = func_
		self.eventArgs[args[0]] = args
	else:
		print("[ERROR] ui.py SAFE_SetEvent, Can`t Find has_key : %s" % [args[0]])

# ui.py:1866 ImageBoxF.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if self.eventFunc["MOUSE_LEFT_BUTTON_UP"]:
		self.eventFunc["MOUSE_LEFT_BUTTON_UP"].callv(self.eventArgs["MOUSE_LEFT_BUTTON_UP"])

# ui.py:1870 ImageBoxF.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	if self.eventFunc["MOUSE_LEFT_BUTTON_DOWN"]:
		self.eventFunc["MOUSE_LEFT_BUTTON_DOWN"].callv(self.eventArgs["MOUSE_LEFT_BUTTON_DOWN"])

# ui.py:1874 ImageBoxF.OnMouseRightButtonUp
func OnMouseRightButtonUp():
	if self.eventFunc["MOUSE_RIGHT_BUTTON_UP"]:
		self.eventFunc["MOUSE_RIGHT_BUTTON_UP"].callv(self.eventArgs["MOUSE_RIGHT_BUTTON_UP"])

# ui.py:1878 ImageBoxF.OnMouseRightButtonDown
func OnMouseRightButtonDown():
	if self.eventFunc["MOUSE_RIGHT_BUTTON_DOWN"]:
		self.eventFunc["MOUSE_RIGHT_BUTTON_DOWN"].callv(self.eventArgs["MOUSE_RIGHT_BUTTON_DOWN"])

# ui.py:1882 ImageBoxF.OnMouseOverIn
func OnMouseOverIn():
	if self.eventFunc["MOUSE_OVER_IN"]:
		self.eventFunc["MOUSE_OVER_IN"].callv(self.eventArgs["MOUSE_OVER_IN"])

# ui.py:1886 ImageBoxF.OnMouseOverOut
func OnMouseOverOut():
	if self.eventFunc["MOUSE_OVER_OUT"]:
		self.eventFunc["MOUSE_OVER_OUT"].callv(self.eventArgs["MOUSE_OVER_OUT"])

# ui.py:1890 ImageBoxF.SAFE_SetStringEvent
func SAFE_SetStringEvent(event, func_, isa = false, ..._extra_args: Array):
	if not isa:
		self.eventDict[event] = func_
	else:
		self.eventDict[event] = func_

# ui.py:1896 ImageBoxF.LeftRightReverse
func LeftRightReverse():
	# Defect (latent): `wndMgr.LeftRightReverseImageBox` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.LeftRightReverseImageBox undefined in Reference client")
