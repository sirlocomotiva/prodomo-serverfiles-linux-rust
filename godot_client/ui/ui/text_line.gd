# Port of `client/root/ui.py` class `TextLine` (line 1019).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var max

# ui.py:1020 TextLine.__init__
func _init():
	super()
	self.max = 0
	self.SetFontName(localeInfo.Get("UI_DEF_FONT"))
	self.SetOutline(true)

# ui.py:1026 TextLine.__del__: Window's _notification already runs for every subclass.

# ui.py:1029 TextLine.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterTextLine(self, layer)

# ui.py:1032 TextLine.SetMax
func SetMax(max_):
	wndMgr.SetMax(self.hWnd, max_)

# ui.py:1035 TextLine.SetLimitWidth
func SetLimitWidth(width):
	wndMgr.SetLimitWidth(self.hWnd, width)

# ui.py:1038 TextLine.SetMultiLine
func SetMultiLine():
	wndMgr.SetMultiLine(self.hWnd, true)

# ui.py:1041 TextLine.SetHorizontalAlignArabic
func SetHorizontalAlignArabic():
	# Defect (latent): `wndMgr.TEXT_HORIZONTAL_ALIGN_ARABIC` is undefined in Reference client.
	wndMgr.SetHorizontalAlign(self.hWnd, wndMgr.TEXT_HORIZONTAL_ALIGN_RIGHT)

# ui.py:1044 TextLine.SetHorizontalAlignLeft
func SetHorizontalAlignLeft():
	wndMgr.SetHorizontalAlign(self.hWnd, wndMgr.TEXT_HORIZONTAL_ALIGN_LEFT)

# ui.py:1047 TextLine.SetHorizontalAlignRight
func SetHorizontalAlignRight():
	wndMgr.SetHorizontalAlign(self.hWnd, wndMgr.TEXT_HORIZONTAL_ALIGN_RIGHT)

# ui.py:1050 TextLine.SetHorizontalAlignCenter
func SetHorizontalAlignCenter():
	wndMgr.SetHorizontalAlign(self.hWnd, wndMgr.TEXT_HORIZONTAL_ALIGN_CENTER)

# ui.py:1053 TextLine.SetVerticalAlignTop
func SetVerticalAlignTop():
	wndMgr.SetVerticalAlign(self.hWnd, wndMgr.TEXT_VERTICAL_ALIGN_TOP)

# ui.py:1056 TextLine.SetVerticalAlignBottom
func SetVerticalAlignBottom():
	wndMgr.SetVerticalAlign(self.hWnd, wndMgr.TEXT_VERTICAL_ALIGN_BOTTOM)

# ui.py:1059 TextLine.SetVerticalAlignCenter
func SetVerticalAlignCenter():
	wndMgr.SetVerticalAlign(self.hWnd, wndMgr.TEXT_VERTICAL_ALIGN_CENTER)

# ui.py:1062 TextLine.SetSecret
func SetSecret(Value = true):
	wndMgr.SetSecret(self.hWnd, Value)

# ui.py:1065 TextLine.SetOutline
func SetOutline(Value = true):
	wndMgr.SetOutline(self.hWnd, Value)

# ui.py:1068 TextLine.SetFeather
func SetFeather(value = true):
	wndMgr.SetFeather(self.hWnd, value)

# ui.py:1071 TextLine.SetFontName
func SetFontName(fontName):
	wndMgr.SetFontName(self.hWnd, fontName)

# ui.py:1074 TextLine.SetDefaultFontName
func SetDefaultFontName():
	wndMgr.SetFontName(self.hWnd, localeInfo.Get("UI_DEF_FONT"))

# ui.py:1077 TextLine.SetFontColor
func SetFontColor(red, green, blue):
	wndMgr.SetFontColor(self.hWnd, red, green, blue)

# ui.py:1080 TextLine.SetTextColor
func SetTextColor(color):
	self.SetPackedFontColor(color)

# ui.py:1083 TextLine.SetPackedFontColor
func SetPackedFontColor(color):
	wndMgr.SetFontColor(self.hWnd, color)

# ui.py:1086 TextLine.SetText
func SetText(text):
	wndMgr.SetText(self.hWnd, "" if text == null else str(text))

# ui.py:1089 TextLine.GetText
func GetText():
	return wndMgr.GetText(self.hWnd)

# ui.py:1092 TextLine.GetTextSize
func GetTextSize():
	return wndMgr.GetTextSize(self.hWnd)

# ui.py:1095 TextLine.GetTextHeight
func GetTextHeight():
	var w
	var h
	var _t1 = self.GetTextSize()
	w = _t1[0]
	h = _t1[1]
	return h

# ui.py:1101 TextLine.GetTextWidth
func GetTextWidth():
	var w
	var h
	var _t1 = self.GetTextSize()
	w = _t1[0]
	h = _t1[1]
	return w
