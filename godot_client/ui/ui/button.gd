# Port of `client/root/ui.py` class `Button` (line 2463).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/window.gd"

var overFunc
var overArgs
var overOutFunc
var eventFunc
var TextChild
var showtooltipevent
var showtooltiparg
var ButtonText
var ToolTipText

# ui.py:2464 Button.__init__
func _init(layer = "UI"):
	super(layer)
	self.overFunc = null
	self.overArgs = null
	self.overOutFunc = null
	self.overOutArgs = null
	self.eventFunc = null
	self.eventArgs = null
	self.TextChild = []
	self.showtooltipevent = null
	self.showtooltiparg = null
	self.hidetooltipevent = null
	self.hidetooltiparg = null
	self.ButtonText = null
	self.ToolTipText = null

# ui.py:2483 Button.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	overFunc = null
	overArgs = null
	overOutFunc = null
	overOutArgs = null
	eventFunc = null
	eventArgs = null

# ui.py:2492 Button.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterButton(self, layer)

# ui.py:2495 Button.SetUpVisual
func SetUpVisual(filename):
	wndMgr.SetUpVisual(self.hWnd, filename)

# ui.py:2499 Button.OnMouseOverIn (app.ENABLE_DETALII_RESCRISE)
func OnMouseOverIn():
	if self.overFunc:
		self.overFunc.callv(self.overArgs)

# ui.py:2502 Button.OnMouseOverOut (app.ENABLE_DETALII_RESCRISE)
func OnMouseOverOut():
	if self.overOutFunc:
		self.overOutFunc.callv(self.overOutArgs)

# ui.py:2505 Button.SetOverEvent (app.ENABLE_DETALII_RESCRISE)
func SetOverEvent(func_, ...args: Array):
	self.overFunc = func_
	self.overArgs = args

# ui.py:2508 Button.SetOverOutEvent (app.ENABLE_DETALII_RESCRISE)
func SetOverOutEvent(func_, ...args: Array):
	self.overOutFunc = func_
	self.overOutArgs = args

# ui.py:2512 Button.SetOverVisual
func SetOverVisual(filename):
	wndMgr.SetOverVisual(self.hWnd, filename)

# ui.py:2515 Button.SetDownVisual
func SetDownVisual(filename):
	wndMgr.SetDownVisual(self.hWnd, filename)

# ui.py:2518 Button.SetDisableVisual
func SetDisableVisual(filename):
	wndMgr.SetDisableVisual(self.hWnd, filename)

# ui.py:2521 Button.GetUpVisualFileName
func GetUpVisualFileName():
	return wndMgr.GetUpVisualFileName(self.hWnd)

# ui.py:2524 Button.GetOverVisualFileName
func GetOverVisualFileName():
	return wndMgr.GetOverVisualFileName(self.hWnd)

# ui.py:2527 Button.GetDownVisualFileName
func GetDownVisualFileName():
	return wndMgr.GetDownVisualFileName(self.hWnd)

# ui.py:2530 Button.SetRenderingRect
func SetRenderingRect(left, top, right, bottom):
	wndMgr.SetRenderingRect(self.hWnd, left, top, right, bottom)

# ui.py:2533 Button.Flash
func Flash():
	wndMgr.Flash(self.hWnd)

# ui.py:2536 Button.Enable
func Enable():
	wndMgr.Enable(self.hWnd)

# ui.py:2539 Button.Disable
func Disable():
	wndMgr.Disable(self.hWnd)

# ui.py:2542 Button.Down
func Down():
	wndMgr.Down(self.hWnd)

# ui.py:2545 Button.SetUp
func SetUp():
	wndMgr.SetUp(self.hWnd)

# ui.py:2548 Button.SAFE_SetEvent
func SAFE_SetEvent(func_, ...args: Array):
	self.eventFunc = func_
	self.eventArgs = args

# ui.py:2552 Button.SetEvent
func SetEvent(func_, ...args: Array):
	self.eventFunc = func_
	self.eventArgs = args

# ui.py:2556 Button.SetTextColor
func SetTextColor(color):
	if not self.ButtonText:
		return null
	self.ButtonText.SetPackedFontColor(color)

# ui.py:2561 Button.SetTextPosition
func SetTextPosition(x, y):
	self.ButtonText.SetPosition(x, y)
	self.ButtonText.SetWindowHorizontalAlignCenter()
	self.ButtonText.SetWindowVerticalAlignCenter()

# ui.py:2566 Button.SetText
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

# ui.py:2707 Button.GetText (app.ENABLE_QUEST_RENEWAL); redefines ui.py:2580,2635, which is dead
func GetText():
	if not self.ButtonText:
		return ""
	return self.ButtonText.GetText()

# ui.py:2585 Button.SetFormToolTipText
func SetFormToolTipText(type, text, x, y):
	var toolTip
	if not self.ToolTipText:
		toolTip = UiUtil.call0(ui.createToolTipWindowDict[type])
		if app.__DUNGEON_INFO__:
			toolTip.SetWindowName("not_render_tooltip")
		toolTip.SetParent(self)
		toolTip.SetSize(0, 0)
		toolTip.SetHorizontalAlignCenter()
		toolTip.SetOutline()
		toolTip.Hide()
		toolTip.SetPosition(x + (UiUtil.div(self.GetWidth(), 2)), y)
		self.ToolTipText = toolTip
	self.ToolTipText.SetText(text)

# ui.py:2600 Button.SetToolTipWindow
func SetToolTipWindow(toolTip):
	self.ToolTipText = toolTip
	self.ToolTipText.SetParentProxy(self)

# ui.py:2604 Button.SetToolTipText
func SetToolTipText(text, x = 0, y = -19):
	self.SetFormToolTipText("TEXT", text, x, y)

# ui.py:2607 Button.CallEvent
func CallEvent():
	snd.PlaySound("sound/ui/click.wav")
	if self.eventFunc:
		self.eventFunc.callv(self.eventArgs)

# ui.py:2613 Button.ShowToolTip
func ShowToolTip():
	if self.ToolTipText:
		self.ToolTipText.Show()
	if self.showtooltipevent:
		self.showtooltipevent.callv(self.showtooltiparg)

# ui.py:2620 Button.HideToolTip
func HideToolTip():
	if self.ToolTipText:
		self.ToolTipText.Hide()
	if self.hidetooltipevent:
		self.hidetooltipevent.callv(self.hidetooltiparg)

# ui.py:2627 Button.IsDown
func IsDown():
	return wndMgr.IsDown(self.hWnd)

# ui.py:2632 Button.SetAlpha (app.ENABLE_PREMIUM_PRIVATE_SHOP)
func SetAlpha(alpha):
	wndMgr.SetButtonDiffuseColor(self.hWnd, 1.0, 1.0, 1.0, alpha)

# ui.py:2641 Button.IsDisable (app.ENABLE_PREMIUM_PRIVATE_SHOP)
func IsDisable():
	return wndMgr.IsDisable(self.hWnd)

# ui.py:2644 Button.SetScale (app.ENABLE_PREMIUM_PRIVATE_SHOP)
# Defect (latent): `wndMgr.SetButtonScale` is not in the wndMgr method table, so this raised
# AttributeError; the one call on a button, uiprivateshop.py:229, is commented out. Kept as
# written: the call fails at run time, as the original did.
func SetScale(_scale_x, _scale_y):
	dbg.TraceError("Defect (latent): wndMgr.SetButtonScale undefined in Reference client")

# ui.py:2647 Button.SetDiffuseColor (app.ENABLE_PREMIUM_PRIVATE_SHOP)
func SetDiffuseColor(r, g, b, a):
	wndMgr.SetButtonDiffuseColor(self.hWnd, r, g, b, a)

# ui.py:2650 Button.SetShowToolTipEvent
func SetShowToolTipEvent(func_, ...args: Array):
	self.showtooltipevent = func_
	self.showtooltiparg = args

# ui.py:2654 Button.SetHideToolTipEvent
func SetHideToolTipEvent(func_, ...args: Array):
	self.hidetooltipevent = func_
	self.hidetooltiparg = args

# ui.py:2658 Button.AppendTextLineAllClear
func AppendTextLineAllClear():
	self.TextChild = []

# ui.py:2661 Button.SetAppendTextChangeText
func SetAppendTextChangeText(idx, text):
	if not len(self.TextChild):
		return null
	self.TextChild[idx].SetText(text)

# ui.py:2667 Button.SetAppendTextColor
func SetAppendTextColor(idx, color):
	if not len(self.TextChild):
		return null
	self.TextChild[idx].SetPackedFontColor(color)

# ui.py:2673 Button.AppendTextLine
func AppendTextLine(text, font_size = localeInfo.Get("UI_DEF_FONT"), font_color = grp.GenerateColor(0.7607, 0.7607, 0.7607, 1.0), text_sort = "center", pos_x = null, pos_y = null):
	var textLine
	textLine = ui.TextLine_.new()
	textLine.SetParent(self)
	textLine.SetFontName(font_size)
	textLine.SetPackedFontColor(font_color)
	textLine.SetText(text)
	textLine.Show()
	if not pos_x and not pos_y:
		textLine.SetPosition(UiUtil.div(self.GetWidth(), 2), UiUtil.div(self.GetHeight(), 2))
	else:
		textLine.SetPosition(pos_x, pos_y)
	textLine.SetVerticalAlignCenter()
	if (UiUtil.eq("center", text_sort)):
		textLine.SetHorizontalAlignCenter()
	elif (UiUtil.eq("right", text_sort)):
		textLine.SetHorizontalAlignRight()
	elif (UiUtil.eq("left", text_sort)):
		textLine.SetHorizontalAlignLeft()
	self.TextChild.append(textLine)

# ui.py:2702 Button.SetOutline
func SetOutline():
	if self.ButtonText:
		self.ButtonText.SetOutline()

# ui.py:2713 Button.SetTextAlignLeft (app.ENABLE_QUEST_RENEWAL)
func SetTextAlignLeft(text, x = 27, height = 4):
	var textLine
	if not self.ButtonText:
		textLine = ui.TextLine_.new()
		textLine.SetParent(self)
		textLine.SetPosition(x, UiUtil.div(self.GetHeight(), 2))
		textLine.SetVerticalAlignCenter()
		textLine.SetHorizontalAlignLeft()
		textLine.Show()
		self.ButtonText = textLine
	self.ButtonText.SetText(text)
	self.ButtonText.SetPosition(x, UiUtil.div(self.GetHeight(), 2))
	self.ButtonText.SetVerticalAlignCenter()
	self.ButtonText.SetHorizontalAlignLeft()
