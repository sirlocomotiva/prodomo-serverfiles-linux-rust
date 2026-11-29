# Port of `client/root/ui.py` class `ImageBoxRender` (line 2136).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var name

# ui.py:2137 ImageBoxRender.__init__
func _init(layer = "UI"):
	super(layer)
	self.eventDict = {}
	self.argDict = {}
	self.onMouseLeftButtonUpEvent = null

# ui.py:2144 ImageBoxRender.__del__: Window's _notification already runs for every subclass.

# ui.py:2147 ImageBoxRender.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterImageBox(self, layer)

# ui.py:2150 ImageBoxRender.LoadImage
func LoadImage(imageName):
	self.name = imageName
	wndMgr.LoadImage(self.hWnd, imageName)
	if (len(self.eventDict) != 0):
		print("LOAD IMAGE", " ", self, " ", self.eventDict)

# ui.py:2159 ImageBoxRender.SetToolTipThinText
func SetToolTipThinText(text, x = 0, y = -19):
	self.call("SetFormToolTipText", "TEXT", text, x, y)

# ui.py:2162 ImageBoxRender.SetAlpha
func SetAlpha(alpha):
	wndMgr.SetDiffuseColor(self.hWnd, 1.0, 1.0, 1.0, alpha)

# ui.py:2165 ImageBoxRender.GetWidth
func GetWidth():
	return wndMgr.GetWidth(self.hWnd)

# ui.py:2168 ImageBoxRender.GetHeight
func GetHeight():
	return wndMgr.GetHeight(self.hWnd)

# ui.py:2172 ImageBoxRender.OnMouseOverIn
func OnMouseOverIn():
	# try/except KeyError: the body runs only when every key it reads is present.
	if self.eventDict.has("MOUSE_OVER_IN"):
		self.eventDict["MOUSE_OVER_IN"].call()

# ui.py:2178 ImageBoxRender.OnMouseOverOut
func OnMouseOverOut():
	# try/except KeyError: the body runs only when every key it reads is present.
	if self.eventDict.has("MOUSE_OVER_OUT"):
		self.eventDict["MOUSE_OVER_OUT"].call()

# ui.py:2184 ImageBoxRender.SetStringEvent
func SetStringEvent(event, func_, ...args: Array):
	self.eventDict[event] = func_
	self.argDict[event] = args

# ui.py:2188 ImageBoxRender.SetStringEventIntro
func SetStringEventIntro(func_, event, ...args: Array):
	self.eventDict[event] = func_
	self.argDict[event] = args

# ui.py:2192 ImageBoxRender.SetEvent
func SetEvent(func_, ...args: Array):
	return null
