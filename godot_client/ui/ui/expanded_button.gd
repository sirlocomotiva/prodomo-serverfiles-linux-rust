# Port of `client/root/ui.py` class `ExpandedButton` (line 7275).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/expanded_image_box.gd"

var images
var state
var xScale
var yScale
var isDown
var ButtonText
var argsDict

# ui.py:7276 ExpandedButton.__init__
func _init():
	super()
	self.images = {"UP": "", "OVER": "", "DOWN": ""}
	self.state = "NORMAL"
	self.xScale = 1.0
	self.yScale = 1.0
	self.isDown = false
	self.ButtonText = null
	self.eventDict = {}
	self.argsDict = {}

# ui.py:7292 ExpandedButton.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	eventDict = {}
	argsDict = {}

# ui.py:7298 ExpandedButton.SetScale
func SetScale(xScale, yScale):
	self.xScale = float(xScale)
	self.yScale = float(yScale)
	super.SetScale(xScale, yScale)

# ui.py:7303 ExpandedButton.LoadImage
func LoadImage(imgPath):
	super.LoadImage(imgPath)
	super.SetScale(self.xScale, self.yScale)

# ui.py:7307 ExpandedButton.SetUpVisual
func SetUpVisual(filename):
	self.images["UP"] = filename
	if (UiUtil.eq(self.state, "NORMAL")):
		self.LoadImage(filename)

# ui.py:7312 ExpandedButton.SetOverVisual
func SetOverVisual(filename):
	self.images["OVER"] = filename
	if (UiUtil.eq(self.state, "OVER")):
		self.LoadImage(filename)

# ui.py:7317 ExpandedButton.SetDownVisual
func SetDownVisual(filename):
	self.images["DOWN"] = filename
	if (UiUtil.eq(self.state, "DOWN")):
		self.LoadImage(filename)

# ui.py:7322 ExpandedButton.GetUpVisualFileName
func GetUpVisualFileName():
	return self.images["UP"]

# ui.py:7325 ExpandedButton.GetOverVisualFileName
func GetOverVisualFileName():
	return self.images["OVER"]

# ui.py:7328 ExpandedButton.GetDownVisualFileName
func GetDownVisualFileName():
	return self.images["DOWN"]

# ui.py:7331 ExpandedButton.SetTextColor
func SetTextColor(color):
	if not self.ButtonText:
		return null
	self.ButtonText.SetPackedFontColor(color)

# ui.py:7336 ExpandedButton.SetRGBTextColor
func SetRGBTextColor(r, g, b):
	if not self.ButtonText:
		return null
	self.ButtonText.SetFontColor(r, g, b)

# ui.py:7341 ExpandedButton.SetTextPosition
func SetTextPosition(x, y):
	if self.ButtonText:
		self.ButtonText.SetHorizontalAlignLeft()
		self.ButtonText.SetPosition(x, y)

# ui.py:7346 ExpandedButton.SetText
func SetText(text, height = 4):
	var textLine
	if not self.ButtonText:
		textLine = ui.TextLine_.new()
		textLine.SetParent(self)
		textLine.SetPosition(UiUtil.div(self.GetWidth(), 2), UiUtil.div(self.GetHeight(), 2))
		textLine.SetVerticalAlignCenter()
		textLine.SetHorizontalAlignCenter()
		textLine.Show()
		self.ButtonText = textLine
	self.ButtonText.SetText(text)

# ui.py:7359 ExpandedButton.GetText
func GetText():
	if self.ButtonText:
		return self.ButtonText.GetText()

# ui.py:7363 ExpandedButton.IsDown
func IsDown():
	return self.isDown

# ui.py:7366 ExpandedButton.Enable
func Enable():
	# try/except KeyError: the body runs only when every key it reads is present.
	if self.eventDict.has("ENABLE") and self.argsDict.has("ENABLE"):
		self.eventDict["ENABLE"].callv(self.argsDict["ENABLE"])
	wndMgr.Enable(self.hWnd)

# ui.py:7373 ExpandedButton.SetEnableEvent
func SetEnableEvent(func_, ...args: Array):
	self.eventDict["ENABLE"] = func_
	self.argsDict["ENABLE"] = args

# ui.py:7377 ExpandedButton.Disable
func Disable():
	# try/except KeyError: the body runs only when every key it reads is present.
	if self.eventDict.has("DISABLE") and self.argsDict.has("DISABLE"):
		self.eventDict["DISABLE"].callv(self.argsDict["DISABLE"])
	wndMgr.Disable(self.hWnd)

# ui.py:7384 ExpandedButton.SetDisableEvent
func SetDisableEvent(func_, ...args: Array):
	self.eventDict["DISABLE"] = func_
	self.argsDict["DISABLE"] = args

# ui.py:7388 ExpandedButton.SetUp
func SetUp():
	self.isDown = false
	self.LoadImage(self.images["UP"])

# ui.py:7392 ExpandedButton.Down
func Down():
	self.isDown = true
	self.LoadImage(self.images["DOWN"])

# ui.py:7396 ExpandedButton.OnMouseLeftButtonUp
func OnMouseLeftButtonUp():
	if self.isDown:
		return null
	self.state = "NORMAL"
	if self.IsIn():
		self.LoadImage(self.images["OVER"])
		snd.PlaySound("sound/ui/click.wav")
		# try/except KeyError: the body runs only when every key it reads is present.
		if self.eventDict.has("MOUSE_CLICK") and self.argsDict.has("MOUSE_CLICK"):
			self.eventDict["MOUSE_CLICK"].callv(self.argsDict["MOUSE_CLICK"])
	else:
		self.LoadImage(self.images["UP"])

# ui.py:7410 ExpandedButton.SAFE_SetEvent
func SAFE_SetEvent(func_, ...args: Array):
	self.eventDict["MOUSE_CLICK"] = func_
	self.argsDict["MOUSE_CLICK"] = args

# ui.py:7414 ExpandedButton.SetEvent
func SetEvent(func_, ...args: Array):
	self.eventDict["MOUSE_CLICK"] = func_
	self.argsDict["MOUSE_CLICK"] = args

# ui.py:7418 ExpandedButton.SetMouseLeftButtonDownEvent
func SetMouseLeftButtonDownEvent(func_, ...args: Array):
	self.eventDict["MOUSE_DOWN"] = func_
	self.argsDict["MOUSE_DOWN"] = args

# ui.py:7422 ExpandedButton.GetEvent
func GetEvent():
	return [self.eventFunc, self.eventArgs]

# ui.py:7425 ExpandedButton.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	if self.isDown:
		return null
	self.state = "DOWN"
	self.LoadImage(self.images["DOWN"])
	# try/except KeyError: the body runs only when every key it reads is present.
	if self.eventDict.has("MOUSE_DOWN") and self.argsDict.has("MOUSE_DOWN"):
		self.eventDict["MOUSE_DOWN"].callv(self.argsDict["MOUSE_DOWN"])

# ui.py:7435 ExpandedButton.SetMouseDoubleClickEvent
func SetMouseDoubleClickEvent(func_, ...args: Array):
	if self.isDown:
		return null
	self.eventDict["MOUSE_DOUBLE_CLICK"] = func_
	self.argsDict["MOUSE_DOUBLE_CLICK"] = args

# ui.py:7441 ExpandedButton.OnMouseLeftButtonDoubleClick
func OnMouseLeftButtonDoubleClick():
	if self.isDown:
		return null
	# try/except KeyError: the body runs only when every key it reads is present.
	if self.eventDict.has("MOUSE_DOUBLE_CLICK") and self.argsDict.has("MOUSE_DOUBLE_CLICK"):
		self.eventDict["MOUSE_DOUBLE_CLICK"].callv(self.argsDict["MOUSE_DOUBLE_CLICK"])

# ui.py:7449 ExpandedButton.SetOutline
func SetOutline():
	if self.ButtonText:
		self.ButtonText.SetOutline()

# ui.py:7453 ExpandedButton.SetFontName
func SetFontName(fontName):
	if self.ButtonText:
		self.ButtonText.SetFontName(fontName)
