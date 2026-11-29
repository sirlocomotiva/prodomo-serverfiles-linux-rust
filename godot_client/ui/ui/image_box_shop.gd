# Port of `client/root/ui.py` class `ImageBoxShop` (line 2076).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var name

# ui.py:2077 ImageBoxShop.__init__
func _init(layer = "UI"):
	super(layer)
	self.eventDict = {}
	self.argDict = {}

# ui.py:2082 ImageBoxShop.__del__: Window's _notification already runs for every subclass.

# ui.py:2085 ImageBoxShop.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterImageBox(self, layer)

# ui.py:2088 ImageBoxShop.LoadImage
func LoadImage(imageName):
	self.name = imageName
	wndMgr.LoadImage(self.hWnd, imageName)
	if (len(self.eventDict) != 0):
		print("LOAD IMAGE", " ", self, " ", self.eventDict)

# ui.py:2095 ImageBoxShop.SetToolTipThinText
func SetToolTipThinText(text, x = 0, y = -19):
	self.call("SetFormToolTipText", "TEXT", text, x, y)

# ui.py:2098 ImageBoxShop.SetAlpha
func SetAlpha(alpha):
	wndMgr.SetDiffuseColor(self.hWnd, 1.0, 1.0, 1.0, alpha)

# ui.py:2101 ImageBoxShop.GetWidth
func GetWidth():
	return wndMgr.GetWidth(self.hWnd)

# ui.py:2104 ImageBoxShop.GetHeight
func GetHeight():
	return wndMgr.GetHeight(self.hWnd)

# ui.py:2107 ImageBoxShop.OnMouseOverIn
func OnMouseOverIn():
	# try/except KeyError: the body runs only when every key it reads is present.
	if self.eventDict.has("MOUSE_OVER_IN"):
		self.eventDict["MOUSE_OVER_IN"].call()

# ui.py:2113 ImageBoxShop.OnMouseOverOut
func OnMouseOverOut():
	# try/except KeyError: the body runs only when every key it reads is present.
	if self.eventDict.has("MOUSE_OVER_OUT"):
		self.eventDict["MOUSE_OVER_OUT"].call()

# ui.py:2119 ImageBoxShop.SetStringEvent
func SetStringEvent(event, func_, ...args: Array):
	self.eventDict[event] = func_
	self.argDict[event] = args

# ui.py:2123 ImageBoxShop.SetStringEventIntro
func SetStringEventIntro(func_, event, ...args: Array):
	self.eventDict[event] = func_
	self.argDict[event] = args

# ui.py:2127 ImageBoxShop.SAFE_SetStringEvent
func SAFE_SetStringEvent(event, func_, isa = false, ..._extra_args: Array):
	if not isa:
		self.eventDict[event] = func_
	else:
		self.eventDict[event] = func_

# ui.py:2133 ImageBoxShop.SetEvent
func SetEvent(func_, ...args: Array):
	return null
