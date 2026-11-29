# Port of `client/root/ui.py` class `Window` (line 92).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `ui._py.div` / `ui._py.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends RefCounted

# The C++ modules, reached through PyModules at run time (ui/pyscript/py_modules.gd), so that
# a module or function another port has not written yet is a run-time error where Python
# would raise, not a compile error. The names are the modules' own.
@warning_ignore("shadowed_global_identifier")
static var app = PyModules.find("app")
@warning_ignore("shadowed_global_identifier")
static var chr = PyModules.find("chr")
@warning_ignore("shadowed_global_identifier")
static var dbg = PyModules.find("dbg")
@warning_ignore("shadowed_global_identifier")
static var grp = PyModules.find("grp")
@warning_ignore("shadowed_global_identifier")
static var guild = PyModules.find("guild")
@warning_ignore("shadowed_global_identifier")
static var ime = PyModules.find("ime")
@warning_ignore("shadowed_global_identifier")
static var item = PyModules.find("item")
@warning_ignore("shadowed_global_identifier")
static var player = PyModules.find("player")
@warning_ignore("shadowed_global_identifier")
static var privateShop = PyModules.find("privateShop")
@warning_ignore("shadowed_global_identifier")
static var skill = PyModules.find("skill")
@warning_ignore("shadowed_global_identifier")
static var snd = PyModules.find("snd")
@warning_ignore("shadowed_global_identifier")
static var wndMgr = PyModules.find("wndMgr")

var hWnd
var parentWindow
var onMouseLeftButtonUpEvent
var eventDict
var eventArgs
var argDict
var mouseRightButtonUpEvent
var mouseRightButtonUpArgs
var mouseLeftButtonUpEvent
var mouseLeftButtonUpArgs
var mouseOverInEvent
var mouseOverInArgs
var mouseOverOutEvent
var mouseOverOutArgs
var mouseLeftButtonDownEvent
var mouseLeftButtonDownArgs
var mouseLeftButtonDoubleClickEvent
var mouseRightButtonDownEvent
var mouseRightButtonDownArgs
var moveWindowEvent
var renderEvent
var renderArgs
var overInEvent
var overInArgs
var overOutEvent
var overOutArgs
var baseX
var baseY
var propertyList
var hidetooltipevent
var hidetooltiparg
var exPos
## The instance attributes Python code sets from outside the class (its `__dict__`).
var __dict__ := {}

# ui.py:93 Window.NoneMethod
static func NoneMethod():
	pass

# ui.py:98 Window.__init__
func _init(layer = "UI"):
	self.hWnd = null
	self.parentWindow = 0
	self.onMouseLeftButtonUpEvent = null
	self.RegisterWindow(layer)
	self.Hide()
	self.eventDict = {}
	self.eventArgs = {}
	self.argDict = {}
	self.mouseRightButtonUpEvent = null
	self.mouseRightButtonUpArgs = null
	self.mouseLeftButtonUpEvent = null
	self.mouseLeftButtonUpArgs = null
	self.mouseOverInEvent = null
	self.mouseOverInArgs = null
	self.mouseOverOutEvent = null
	self.mouseOverOutArgs = null
	if app.ENABLE_SEND_TARGET_INFO:
		self.mouseLeftButtonDownEvent = null
		self.mouseLeftButtonDownArgs = null
		self.mouseLeftButtonUpEvent = null
		self.mouseLeftButtonUpArgs = null
		self.mouseLeftButtonDoubleClickEvent = null
		self.mouseRightButtonDownEvent = null
		self.mouseRightButtonDownArgs = null
		self.moveWindowEvent = null
		self.renderEvent = null
		self.renderArgs = null
		self.overInEvent = null
		self.overInArgs = null
		self.overOutEvent = null
		self.overOutArgs = null
		self.baseX = 0
		self.baseY = 0
		self.SetWindowName("NONAME_Window")
	if app.ENABLE_QUEST_RENEWAL:
		self.propertyList = {}

# ui.py:147 Window.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	wndMgr.Destroy(hWnd)

# ui.py:150 Window.SetRenderingRect
func SetRenderingRect(left, top, right, bottom):
	wndMgr.SetRenderingRect(self.hWnd, left, top, right, bottom)

# ui.py:153 Window.SetHideToolTipEvent
func SetHideToolTipEvent(func_, ...args: Array):
	self.hidetooltipevent = func_
	self.hidetooltiparg = args

# ui.py:157 Window.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.Register(self, layer)

# ui.py:160 Window.Destroy
func Destroy():
	pass

# ui.py:163 Window.GetWindowHandle
func GetWindowHandle():
	return self.hWnd

# ui.py:166 Window.AddFlag
func AddFlag(style):
	wndMgr.AddFlag(self.hWnd, style)

# ui.py:169 Window.IsRTL
func IsRTL():
	return wndMgr.IsRTL(self.hWnd)

# ui.py:172 Window.SetWindowName
func SetWindowName(Name):
	wndMgr.SetName(self.hWnd, Name)

# ui.py:499 Window.SetMouseLeftButtonUpEvent; redefines ui.py:175,383, which is dead
func SetMouseLeftButtonUpEvent(event, ...args: Array):
	self.mouseLeftButtonUpEvent = event
	self.mouseLeftButtonUpArgs = args

# ui.py:179 Window.SetMouseOverInEvent
func SetMouseOverInEvent(event, ...args: Array):
	self.mouseOverInEvent = event
	self.mouseOverInArgs = args

# ui.py:183 Window.SetMouseOverOutEvent
func SetMouseOverOutEvent(event, ...args: Array):
	self.mouseOverOutEvent = event
	self.mouseOverOutArgs = args

# ui.py:188 Window.GetWindowName
func GetWindowName():
	return wndMgr.GetName(self.hWnd)

# ui.py:192 Window.SetParent (app.ENABLE_SEND_TARGET_INFO)
func SetParent(parent):
	if parent:
		wndMgr.SetParent(self.hWnd, parent.hWnd)
	else:
		wndMgr.SetParent(self.hWnd, 0)

# ui.py:198 Window.SetAttachParent (app.ENABLE_SEND_TARGET_INFO)
func SetAttachParent(parent):
	# Defect (latent): `wndMgr.SetAttachParent` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	wndMgr.SetAttachParent(self.hWnd, parent.hWnd)

# ui.py:204 Window.SetParentProxy
func SetParentProxy(parent):
	self.parentWindow = parent
	wndMgr.SetParent(self.hWnd, parent.hWnd)

# ui.py:209 Window.GetParentProxy
func GetParentProxy():
	return self.parentWindow

# ui.py:212 Window.SetPickAlways
func SetPickAlways():
	wndMgr.SetPickAlways(self.hWnd)

# ui.py:215 Window.SetWindowHorizontalAlignLeft
func SetWindowHorizontalAlignLeft():
	wndMgr.SetWindowHorizontalAlign(self.hWnd, wndMgr.HORIZONTAL_ALIGN_LEFT)

# ui.py:218 Window.SetWindowHorizontalAlignCenter
func SetWindowHorizontalAlignCenter():
	wndMgr.SetWindowHorizontalAlign(self.hWnd, wndMgr.HORIZONTAL_ALIGN_CENTER)

# ui.py:221 Window.SetWindowHorizontalAlignRight
func SetWindowHorizontalAlignRight():
	wndMgr.SetWindowHorizontalAlign(self.hWnd, wndMgr.HORIZONTAL_ALIGN_RIGHT)

# ui.py:224 Window.SetWindowVerticalAlignTop
func SetWindowVerticalAlignTop():
	wndMgr.SetWindowVerticalAlign(self.hWnd, wndMgr.VERTICAL_ALIGN_TOP)

# ui.py:227 Window.SetWindowVerticalAlignCenter
func SetWindowVerticalAlignCenter():
	wndMgr.SetWindowVerticalAlign(self.hWnd, wndMgr.VERTICAL_ALIGN_CENTER)

# ui.py:230 Window.SetWindowVerticalAlignBottom
func SetWindowVerticalAlignBottom():
	wndMgr.SetWindowVerticalAlign(self.hWnd, wndMgr.VERTICAL_ALIGN_BOTTOM)

# ui.py:233 Window.SetTop
func SetTop():
	wndMgr.SetTop(self.hWnd)

# ui.py:236 Window.Show
func Show():
	wndMgr.Show(self.hWnd)

# ui.py:239 Window.Hide
func Hide():
	wndMgr.Hide(self.hWnd)

# ui.py:242 Window.SetClippingMaskRect
func SetClippingMaskRect(left, top, right, bottom):
	wndMgr.SetClippingMaskRect(self.hWnd, left, top, right, bottom)

# ui.py:245 Window.SetClippingMaskWindow
func SetClippingMaskWindow(clipping_mask_window):
	wndMgr.SetClippingMaskWindow(self.hWnd, clipping_mask_window.hWnd)

# ui.py:248 Window.SetMouseRightButtonUpEvent
func SetMouseRightButtonUpEvent(event, ...args: Array):
	self.mouseRightButtonUpEvent = event
	self.mouseRightButtonUpArgs = args

# ui.py:252 Window.OnMouseRightButtonUp
func OnMouseRightButtonUp():
	if self.mouseRightButtonUpEvent:
		self.mouseRightButtonUpEvent.callv(self.mouseRightButtonUpArgs)

# ui.py:257 Window.SetVisible (app.ENABLE_SEND_TARGET_INFO)
func SetVisible(is_show):
	if is_show:
		self.Show()
	else:
		self.Hide()

# ui.py:263 Window.Lock
func Lock():
	wndMgr.Lock(self.hWnd)

# ui.py:266 Window.Unlock
func Unlock():
	wndMgr.Unlock(self.hWnd)

# ui.py:269 Window.IsShow
func IsShow():
	return wndMgr.IsShow(self.hWnd)

# ui.py:272 Window.UpdateRect
func UpdateRect():
	wndMgr.UpdateRect(self.hWnd)

# ui.py:275 Window.SetSize
func SetSize(width, height):
	wndMgr.SetWindowSize(self.hWnd, width, height)

# ui.py:278 Window.GetWidth
func GetWidth():
	return wndMgr.GetWindowWidth(self.hWnd)

# ui.py:281 Window.GetHeight
func GetHeight():
	return wndMgr.GetWindowHeight(self.hWnd)

# ui.py:284 Window.GetLocalPosition
func GetLocalPosition():
	return wndMgr.GetWindowLocalPosition(self.hWnd)

# ui.py:288 Window.GetLeft (app.ENABLE_SEND_TARGET_INFO)
func GetLeft():
	var x
	var y
	var _t1 = self.GetLocalPosition()
	x = _t1[0]
	y = _t1[1]
	return x

# ui.py:292 Window.GetGlobalLeft (app.ENABLE_SEND_TARGET_INFO)
func GetGlobalLeft():
	var x
	var y
	var _t1 = self.GetGlobalPosition()
	x = _t1[0]
	y = _t1[1]
	return x

# ui.py:296 Window.GetTop (app.ENABLE_SEND_TARGET_INFO)
func GetTop():
	var x
	var y
	var _t1 = self.GetLocalPosition()
	x = _t1[0]
	y = _t1[1]
	return y

# ui.py:300 Window.GetGlobalTop (app.ENABLE_SEND_TARGET_INFO)
func GetGlobalTop():
	var x
	var y
	var _t1 = self.GetGlobalPosition()
	x = _t1[0]
	y = _t1[1]
	return y

# ui.py:304 Window.GetRight (app.ENABLE_SEND_TARGET_INFO)
func GetRight():
	return self.GetLeft() + self.GetWidth()

# ui.py:307 Window.GetBottom (app.ENABLE_SEND_TARGET_INFO)
func GetBottom():
	return self.GetTop() + self.GetHeight()

# ui.py:310 Window.GetGlobalPosition
func GetGlobalPosition():
	return wndMgr.GetWindowGlobalPosition(self.hWnd)

# ui.py:313 Window.GetMouseLocalPosition
func GetMouseLocalPosition():
	return wndMgr.GetMouseLocalPosition(self.hWnd)

# ui.py:316 Window.GetRect
func GetRect():
	return wndMgr.GetWindowRect(self.hWnd)

# ui.py:320 Window.SetLeft (app.ENABLE_SEND_TARGET_INFO)
func SetLeft(x):
	wndMgr.SetWindowPosition(self.hWnd, x, self.GetTop())

# ui.py:323 Window.SetPosition
func SetPosition(x, y, flag = false):
	if (ui._py.eq(flag, true)):
		self.exPos = [x, y]
	wndMgr.SetWindowPosition(self.hWnd, x, y)

# ui.py:328 Window.SetCenterPosition
func SetCenterPosition(x = 0, y = 0):
	self.SetPosition((ui._py.div(wndMgr.GetScreenWidth() - self.GetWidth(), 2)) + x, (ui._py.div(wndMgr.GetScreenHeight() - self.GetHeight(), 2)) + y)

# ui.py:332 Window.SavePosition (app.ENABLE_SEND_TARGET_INFO)
func SavePosition():
	self.baseX = self.GetLeft()
	self.baseY = self.GetTop()

# ui.py:336 Window.UpdatePositionByScale (app.ENABLE_SEND_TARGET_INFO)
func UpdatePositionByScale(scale):
	self.SetPosition(self.baseX * scale, self.baseY * scale)

# ui.py:339 Window.IsFocus
func IsFocus():
	return wndMgr.IsFocus(self.hWnd)

# ui.py:342 Window.SetFocus
func SetFocus():
	wndMgr.SetFocus(self.hWnd)

# ui.py:345 Window.KillFocus
func KillFocus():
	wndMgr.KillFocus(self.hWnd)

# ui.py:348 Window.GetChildCount
func GetChildCount():
	return wndMgr.GetChildCount(self.hWnd)

# ui.py:352 Window.IsIn
func IsIn(checkChilds = false):
	return wndMgr.IsIn(self.hWnd, checkChilds)

# ui.py:355 Window.GetRenderBox
func GetRenderBox():
	# Defect (latent): `wndMgr.GetRenderBox` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	return wndMgr.GetRenderBox(self.hWnd)

# ui.py:358 Window.SetInsideRender
func SetInsideRender(val):
	# Defect (latent): `wndMgr.SetInsideRender` is not in the C++ method table (PythonWindowManagerModule.cpp:2925-3166); Python raised AttributeError here.
	wndMgr.SetInsideRender(self.hWnd, val)

# ui.py:361 Window.AdjustSize
func AdjustSize():
	var x
	var y
	var _t1 = self.call("GetTextSize")
	x = _t1[0]
	y = _t1[1]
	wndMgr.SetWindowSize(self.hWnd, x, y)

# ui.py:366 Window.IsInPosition (app.ENABLE_SEND_TARGET_INFO)
func IsInPosition():
	var xMouse
	var yMouse
	var x
	var y
	var _t1 = wndMgr.GetMousePosition()
	xMouse = _t1[0]
	yMouse = _t1[1]
	var _t2 = self.GetGlobalPosition()
	x = _t2[0]
	y = _t2[1]
	return ((((yMouse < (y + self.GetHeight())) if (yMouse >= y) else (yMouse >= y)) if (xMouse < (x + self.GetWidth())) else (xMouse < (x + self.GetWidth()))) if (xMouse >= x) else (xMouse >= x))

# ui.py:371 Window.SetMouseLeftButtonDownEvent (app.ENABLE_SEND_TARGET_INFO)
func SetMouseLeftButtonDownEvent(event, ...args: Array):
	self.mouseLeftButtonDownEvent = event
	self.mouseLeftButtonDownArgs = args

# ui.py:375 Window.OnMouseLeftButtonDown (app.ENABLE_SEND_TARGET_INFO)
func OnMouseLeftButtonDown():
	if self.mouseLeftButtonDownEvent:
		self.mouseLeftButtonDownEvent.callv(self.mouseLeftButtonDownArgs)

# ui.py:379 Window.SetOnMouseLeftButtonUpEvent
func SetOnMouseLeftButtonUpEvent(event):
	self.onMouseLeftButtonUpEvent = event

# ui.py:391 Window.SetMouseLeftButtonDoubleClickEvent (app.ENABLE_SEND_TARGET_INFO)
func SetMouseLeftButtonDoubleClickEvent(event):
	self.mouseLeftButtonDoubleClickEvent = event

# ui.py:394 Window.OnMouseLeftButtonDoubleClick (app.ENABLE_SEND_TARGET_INFO)
func OnMouseLeftButtonDoubleClick():
	if self.mouseLeftButtonDoubleClickEvent:
		self.mouseLeftButtonDoubleClickEvent.call()

# ui.py:398 Window.SetMouseRightButtonDownEvent (app.ENABLE_SEND_TARGET_INFO)
func SetMouseRightButtonDownEvent(event, ...args: Array):
	self.mouseRightButtonDownEvent = event
	self.mouseRightButtonDownArgs = args

# ui.py:402 Window.OnMouseRightButtonDown (app.ENABLE_SEND_TARGET_INFO)
func OnMouseRightButtonDown():
	if self.mouseRightButtonDownEvent:
		self.mouseRightButtonDownEvent.callv(self.mouseRightButtonDownArgs)

# ui.py:406 Window.SetMoveWindowEvent (app.ENABLE_SEND_TARGET_INFO)
func SetMoveWindowEvent(event):
	self.moveWindowEvent = event

# ui.py:409 Window.OnMoveWindow (app.ENABLE_SEND_TARGET_INFO)
func OnMoveWindow(x, y):
	if self.moveWindowEvent:
		self.moveWindowEvent.call(x, y)

# ui.py:413 Window.SAFE_SetOverInEvent (app.ENABLE_SEND_TARGET_INFO)
func SAFE_SetOverInEvent(func_, ...args: Array):
	self.overInEvent = func_
	self.overInArgs = args

# ui.py:417 Window.SetOverInEvent (app.ENABLE_SEND_TARGET_INFO)
func SetOverInEvent(func_, ...args: Array):
	self.overInEvent = func_
	self.overInArgs = args

# ui.py:421 Window.SAFE_SetOverOutEvent (app.ENABLE_SEND_TARGET_INFO)
func SAFE_SetOverOutEvent(func_, ...args: Array):
	self.overOutEvent = func_
	self.overOutArgs = args

# ui.py:425 Window.SetOverOutEvent (app.ENABLE_SEND_TARGET_INFO)
func SetOverOutEvent(func_, ...args: Array):
	self.overOutEvent = func_
	self.overOutArgs = args

# ui.py:479 Window.OnMouseOverIn; redefines ui.py:429, which is dead
func OnMouseOverIn():
	# try/except KeyError: every read of a missing key ends the handler.
	if self.eventDict.has("MOUSE_OVER_IN"):
		if self.eventDict["MOUSE_OVER_IN"]:
			if self.eventArgs:
				if self.eventArgs.has("MOUSE_OVER_IN"):
					self.eventDict["MOUSE_OVER_IN"].callv(self.eventArgs["MOUSE_OVER_IN"])
			else:
				self.eventDict["MOUSE_OVER_IN"].call()

# ui.py:489 Window.OnMouseOverOut; redefines ui.py:433, which is dead
func OnMouseOverOut():
	# try/except KeyError: every read of a missing key ends the handler.
	if self.eventDict.has("MOUSE_OVER_OUT"):
		if self.eventDict["MOUSE_OVER_OUT"]:
			if self.eventArgs:
				if self.eventArgs.has("MOUSE_OVER_OUT"):
					self.eventDict["MOUSE_OVER_OUT"].callv(self.eventArgs["MOUSE_OVER_OUT"])
			else:
				self.eventDict["MOUSE_OVER_OUT"].call()

# ui.py:475 Window.SAFE_SetStringEvent; redefines ui.py:437, which is dead
func SAFE_SetStringEvent(event, func_, ...args: Array):
	self.eventDict[event] = func_
	self.eventArgs[event] = args

# ui.py:444 Window.SetStringEvent (app.ENABLE_SEND_TARGET_INFO)
func SetStringEvent(event, func_, ...args: Array):
	self.eventDict[event] = func_
	self.argDict[event] = args

# ui.py:449 Window.SAFE_SetRenderEvent (app.ENABLE_SEND_TARGET_INFO)
func SAFE_SetRenderEvent(event, ...args: Array):
	self.renderEvent = event
	self.renderArgs = args

# ui.py:453 Window.ClearRenderEvent (app.ENABLE_SEND_TARGET_INFO)
func ClearRenderEvent():
	self.renderEvent = null
	self.renderArgs = null

# ui.py:457 Window.OnRender (app.ENABLE_SEND_TARGET_INFO)
func OnRender():
	if self.renderEvent:
		self.renderEvent.callv(self.renderArgs)

# ui.py:462 Window.SetProperty (app.ENABLE_QUEST_RENEWAL)
func SetProperty(propName, propValue):
	self.propertyList[propName] = propValue

# ui.py:465 Window.GetProperty (app.ENABLE_QUEST_RENEWAL)
func GetProperty(propName):
	if (propName in self.propertyList):
		return self.propertyList[propName]
	return null

# ui.py:503 Window.OnMouseLeftButtonUp; redefines ui.py:471, which is dead
func OnMouseLeftButtonUp():
	if self.mouseLeftButtonUpEvent:
		self.mouseLeftButtonUpEvent.callv(self.mouseLeftButtonUpArgs)

# Python lets any code set an attribute on any object (`button.someName = x`); a GDScript
# object refuses a property its class does not declare. Window keeps those in `__dict__`.
func _set(property: StringName, value: Variant) -> bool:
	if property == &"script":
		return false
	__dict__[property] = value
	return true


func _get(property: StringName) -> Variant:
	return __dict__.get(property)
