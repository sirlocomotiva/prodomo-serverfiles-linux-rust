# Port of `client/root/ui.py` class `ImageBox` (line 1703).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var eventFunc
var name

# ui.py:1705 ImageBox.__init__
func _init(layer = "UI"):
	super(layer)
	self.eventDict = {}
	self.eventFunc = {"mouse_click": null, "mouse_over_in": null, "mouse_over_out": null}
	self.eventArgs = {"mouse_click": null, "mouse_over_in": null, "mouse_over_out": null}

# ui.py:1712 ImageBox.__del__: Window's _notification already runs for every subclass.

# ui.py:1715 ImageBox.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterImageBox(self, layer)

# ui.py:1718 ImageBox.ImageClear
func ImageClear():
	# Defect (latent): `wndMgr.ImageClear` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.ImageClear undefined in Reference client")

# ui.py:1721 ImageBox.LoadImageInstance
func LoadImageInstance(_image):
	# Defect (latent): `wndMgr.LoadImageInstance` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	dbg.TraceError("Defect (latent): wndMgr.LoadImageInstance undefined in Reference client")

# ui.py:1724 ImageBox.LoadImage
func LoadImage(imageName):
	self.name = imageName
	wndMgr.LoadImage(self.hWnd, imageName)
	if (len(self.eventDict) != 0):
		print("LOAD IMAGE", " ", self, " ", self.eventDict)

# ui.py:1732 ImageBox.SetDiffuseColor
func SetDiffuseColor(r, g, b, a):
	wndMgr.SetDiffuseColor(self.hWnd, r, g, b, a)

# ui.py:1735 ImageBox.SetAlpha
func SetAlpha(alpha):
	wndMgr.SetDiffuseColor(self.hWnd, 1.0, 1.0, 1.0, alpha)

# ui.py:1738 ImageBox.SetColor
func SetColor(r, g, b, a):
	wndMgr.SetDiffuseColor(self.hWnd, r, g, b, a)

# ui.py:1741 ImageBox.GetWidth
func GetWidth():
	return wndMgr.GetWidth(self.hWnd)

# ui.py:1744 ImageBox.GetHeight
func GetHeight():
	return wndMgr.GetHeight(self.hWnd)

# ui.py:1747 ImageBox.SAFE_SetStringEvent
func SAFE_SetStringEvent(event, func_, ...args: Array):
	self.eventDict[event] = func_
	self.eventArgs[event] = args

# ui.py:1751 ImageBox.SetMouseOverInEvent
func SetMouseOverInEvent(func_, ...args: Array):
	self.eventDict["MOUSE_OVER_IN"] = func_
	self.eventArgs["MOUSE_OVER_IN"] = args

# ui.py:1755 ImageBox.SetMouseOverOutEvent
func SetMouseOverOutEvent(func_, ...args: Array):
	self.eventDict["MOUSE_OVER_OUT"] = func_
	self.eventArgs["MOUSE_OVER_OUT"] = args

# ui.py:1759 ImageBox.SetEvent
func SetEvent(func_, ...args: Array):
	var result
	result = self.eventFunc.has(args[0])
	if result:
		self.eventFunc[args[0]] = func_
		self.eventArgs[args[0]] = args
	else:
		print("[ERROR] ui.py SetEvent, Can`t Find has_key : %s" % [args[0]])

# ui.py:1767 ImageBox.SAFE_SetEvent
func SAFE_SetEvent(func_, ...args: Array):
	var result
	result = self.eventFunc.has(args[0])
	if result:
		self.eventFunc[args[0]] = func_
		self.eventArgs[args[0]] = args
	else:
		print("[ERROR] ui.py SAFE_SetEvent, Can`t Find has_key : %s" % [args[0]])

# ui.py:1775 ImageBox.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if self.eventFunc["mouse_click"]:
		self.eventFunc["mouse_click"].callv(self.eventArgs["mouse_click"])
	super.OnMouseLeftButtonUp()

# ui.py:1780 ImageBox.OnMouseOverIn
func OnMouseOverIn():
	if self.eventFunc["mouse_over_in"]:
		self.eventFunc["mouse_over_in"].callv(self.eventArgs["mouse_over_in"])
	if self.eventDict.has("MOUSE_OVER_IN"):
		if self.eventArgs["MOUSE_OVER_IN"]:
			self.eventDict["MOUSE_OVER_IN"].callv(self.eventArgs["MOUSE_OVER_IN"])
		else:
			self.eventDict["MOUSE_OVER_IN"].call()

# ui.py:1791 ImageBox.OnMouseOverOut
func OnMouseOverOut():
	if self.eventFunc["mouse_over_out"]:
		self.eventFunc["mouse_over_out"].callv(self.eventArgs["mouse_over_out"])
	if self.eventDict.has("MOUSE_OVER_OUT"):
		if self.eventArgs["MOUSE_OVER_OUT"]:
			self.eventDict["MOUSE_OVER_OUT"].callv(self.eventArgs["MOUSE_OVER_OUT"])
		else:
			self.eventDict["MOUSE_OVER_OUT"].call()
