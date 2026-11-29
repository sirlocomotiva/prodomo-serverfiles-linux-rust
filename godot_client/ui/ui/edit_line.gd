# Port of `client/root/ui.py` class `EditLine` (line 1312).
# Generated from the frozen source by the `ui` port's translator and reviewed by hand; the
# conventions are godot_client/PORTING.md's: `__mem_func__(f)` and `proxy(o)` are a Callable and
# the object itself (a Callable keeps no object alive), `apply(f, a)` is `f.callv(a)`, Python 2's
# int `/` and `%` are `UiUtil.div` / `UiUtil.mod`, and `__del__` is NOTIFICATION_PREDELETE.
extends "res://ui/ui/text_line.gd"

static var candidateWindowClassDict = {} # ui.py:1313
var eventReturn
var eventEscape
var eventTab
var numberMode
var useIME
var inputMode
var bCodePage
var candidateWindowClass
var candidateWindow
var backText
var isNeedEmpty
var overLay
var backgroundText
var readingWnd
var eventUpdate
var eventUpdateArgs
var eventIMEUpdate = null
var CanClick
var userMax
var infoMsg

# ui.py:1315 EditLine.__init__
func _init():
	super()
	self.eventReturn = ui.Window_.NoneMethod
	self.eventEscape = ui.Window_.NoneMethod
	self.eventTab = null
	self.numberMode = false
	self.useIME = true
	self.inputMode = ime.MODE_STRING
	self.bCodePage = false
	self.candidateWindowClass = null
	self.candidateWindow = null
	self.backText = null
	self.isNeedEmpty = true
	self.overLay = ui.TextLine_.new()
	self.overLay.SetParent(self)
	self.overLay.SetPosition(0, 0)
	self.overLay.SetPackedFontColor(ui.WHITE_COLOR)
	self.overLay.Hide()
	self.SetCodePage(app.GetDefaultCodePage())
	self.backgroundText = ui.TextLine_.new()
	self.backgroundText.SetParent(self)
	self.backgroundText.SetPosition(0, 0)
	self.backgroundText.SetPackedFontColor(ui.WHITE_COLOR)
	self.backgroundText.Hide()
	self.readingWnd = ui.ReadingWnd.new()
	self.readingWnd.Hide()
	self.__RefreshOverlay()

# ui.py:1348 EditLine.__del__
func _notification(what: int) -> void:
	if what != NOTIFICATION_PREDELETE:
		return
	eventReturn = ui.Window_.NoneMethod
	eventEscape = ui.Window_.NoneMethod
	eventTab = null
	backgroundText = null

# ui.py:1357 EditLine.SetCodePage
func SetCodePage(codePage):
	var candidateWindowClass
	candidateWindowClass = ui.EditLine.candidateWindowClassDict.get(codePage, ui.EmptyCandidateWindow)
	self.__SetCandidateClass(candidateWindowClass)

# ui.py:1361 EditLine.__SetCandidateClass
func __SetCandidateClass(candidateWindowClass):
	if (UiUtil.eq(self.candidateWindowClass, candidateWindowClass)):
		return null
	self.candidateWindowClass = candidateWindowClass
	self.candidateWindow = UiUtil.call0(self.candidateWindowClass)
	self.candidateWindow.Load()
	self.candidateWindow.Hide()

# ui.py:1370 EditLine.RegisterWindow
func RegisterWindow(layer):
	self.hWnd = wndMgr.RegisterTextLine(self, layer)

# ui.py:1373 EditLine.SAFE_SetReturnEvent
func SAFE_SetReturnEvent(event):
	self.eventReturn = event

# ui.py:1376 EditLine.SetReturnEvent
func SetReturnEvent(event):
	self.eventReturn = event

# ui.py:1379 EditLine.SetEscapeEvent
func SetEscapeEvent(event):
	self.eventEscape = event

# ui.py:1382 EditLine.SAFE_SetUpdateEvent
func SAFE_SetUpdateEvent(event, ...args: Array):
	self.eventUpdate = event
	self.eventUpdateArgs = args

# ui.py:1386 EditLine.SetBackgroundText
func SetBackgroundText(text):
	self.backgroundText.SetPosition(0, 0)
	self.backgroundText.SetText(text)
	if not self.backgroundText.IsShow():
		self.backgroundText.Show()

# ui.py:1394 EditLine.SetTipText
func SetTipText(tipText):
	var input
	var widht
	var height
	var tip
	input = self.GetText()
	var _t1 = self.GetTextSize()
	widht = _t1[0]
	height = _t1[1]
	tip = UiUtil.slice(tipText, len(input), null)
	self.backgroundText.SetPosition(widht, 0)
	self.backgroundText.SetText(tip)
	if not self.backgroundText.IsShow():
		self.backgroundText.Show()

# ui.py:1406 EditLine.SetTabEvent
func SetTabEvent(event):
	self.eventTab = event

# ui.py:1409 EditLine.SetOverlayText
func SetOverlayText(text):
	self.overLay.SetText(text)
	self.__RefreshOverlay()

# ui.py:1413 EditLine.GetOverlayText
func GetOverlayText():
	return self.overLay.GetText()

# ui.py:1416 EditLine.SetUpdateEvent
func SetUpdateEvent(event):
	self.eventUpdate = event

# ui.py:1419 EditLine.GetDisplayText
func GetDisplayText():
	if len(self.GetText()):
		return self.GetText()
	else:
		return self.overLay.GetText()

# ui.py:1425 EditLine.__RefreshOverlay
func __RefreshOverlay():
	if len(self.GetText()):
		self.overLay.Hide()
	else:
		self.overLay.Show()

# ui.py:1431 EditLine.IsShowCursor
# Defect (latent): `wndMgr.IsShowCursor` is not in the wndMgr method table, so this raised
# AttributeError; no client code calls EditLine.IsShowCursor (mousemodule.py calls
# app.IsShowCursor). Kept as written: the call fails at run time, as the original did.
func IsShowCursor():
	dbg.TraceError("Defect (latent): wndMgr.IsShowCursor undefined in Reference client")
	return false

# ui.py:1477 EditLine.CanEdit; redefines ui.py:1434, which is dead
func CanEdit(flag):
	self.CanClick = flag

# ui.py:1437 EditLine.SetMax
func SetMax(max_):
	self.max = max_
	wndMgr.SetMax(self.hWnd, self.max)
	ime.SetMax(self.max)
	self.SetUserMax(self.max)

# ui.py:1443 EditLine.SetUserMax
func SetUserMax(max_):
	self.userMax = max_
	ime.SetUserMax(self.userMax)

# ui.py:1448 EditLine.SetInfoMessage
func SetInfoMessage(msg):
	self.infoMsg = msg
	if (self.backText == null):
		self.backText = ui.TextLine_.new()
		self.backText.SetParent(self)
		self.backText.SetPosition(0, 0)
		self.backText.SetFontColor(128, 128, 128)
	self.backText.SetText(msg)
	if self.isNeedEmpty:
		if (len(self.GetText()) > 0):
			self.backText.Hide()
		else:
			self.backText.Show()
	else:
		self.backText.Show()

# ui.py:1467 EditLine.SetNumberMode
func SetNumberMode():
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		self.inputMode = ime.MODE_NUMBER
	else:
		self.numberMode = true

# ui.py:1474 EditLine.SetCurrencyMode (app.ENABLE_PREMIUM_PRIVATE_SHOP)
func SetCurrencyMode():
	self.inputMode = ime.MODE_CURRENCY

# ui.py:1486 EditLine.SetIMEFlag
func SetIMEFlag(flag):
	self.useIME = flag

# ui.py:1489 EditLine.SetText
func SetText(text):
	wndMgr.SetText(self.hWnd, text)
	if self.IsFocus():
		ime.SetText(text)

# ui.py:1497 EditLine.Enable
func Enable():
	wndMgr.ShowCursor(self.hWnd)

# ui.py:1500 EditLine.Disable
func Disable():
	wndMgr.HideCursor(self.hWnd)

# ui.py:1503 EditLine.SetEndPosition
func SetEndPosition():
	ime.MoveEnd()

# ui.py:1506 EditLine.OnSetFocus
func OnSetFocus():
	var Text
	Text = self.GetText()
	ime.SetText(Text)
	ime.SetMax(self.max)
	ime.SetUserMax(self.userMax)
	ime.SetCursorPosition(-1)
	if app.ENABLE_PREMIUM_PRIVATE_SHOP:
		if (UiUtil.eq(self.inputMode, ime.MODE_STRING)):
			ime.SetStringMode()
		elif (UiUtil.eq(self.inputMode, ime.MODE_NUMBER)):
			ime.SetNumberMode()
		elif (UiUtil.eq(self.inputMode, ime.MODE_CURRENCY)):
			ime.SetCurrencyMode()
	elif self.numberMode:
		ime.SetNumberMode()
	else:
		ime.SetStringMode()
	ime.EnableCaptureInput()
	if self.useIME:
		ime.EnableIME()
	else:
		ime.DisableIME()
	wndMgr.ShowCursor(self.hWnd, true)

# ui.py:1533 EditLine.OnKillFocus
func OnKillFocus():
	self.SetText(ime.GetText(self.bCodePage))
	self.OnIMECloseCandidateList()
	self.OnIMECloseReadingWnd()
	ime.DisableIME()
	ime.DisableCaptureInput()
	wndMgr.HideCursor(self.hWnd)

# ui.py:1541 EditLine.OnIMEChangeCodePage
func OnIMEChangeCodePage():
	self.SetCodePage(ime.GetCodePage())

# ui.py:1544 EditLine.OnIMEOpenCandidateList
func OnIMEOpenCandidateList():
	var gx
	var gy
	self.candidateWindow.Show()
	self.candidateWindow.Clear()
	self.candidateWindow.Refresh()
	var _t1 = self.GetGlobalPosition()
	gx = _t1[0]
	gy = _t1[1]
	self.candidateWindow.SetCandidatePosition(gx, gy, len(self.GetText()))
	return true

# ui.py:1554 EditLine.OnIMECloseCandidateList
func OnIMECloseCandidateList():
	self.candidateWindow.Hide()
	return true

# ui.py:1558 EditLine.OnIMEOpenReadingWnd
func OnIMEOpenReadingWnd():
	var gx
	var gy
	var textlen
	var reading
	var readinglen
	var _t1 = self.GetGlobalPosition()
	gx = _t1[0]
	gy = _t1[1]
	textlen = len(self.GetText()) - 2
	reading = ime.GetReading()
	readinglen = len(reading)
	self.readingWnd.SetReadingPosition(((gx + (textlen * 6)) - 24) - (readinglen * 6), gy)
	self.readingWnd.SetText(reading)
	if (UiUtil.eq(ime.GetReadingError(), 0)):
		self.readingWnd.SetTextColor(4294967295)
	else:
		self.readingWnd.SetTextColor(4294901760)
	self.readingWnd.SetSize((readinglen * 6) + 4, 19)
	self.readingWnd.Show()
	return true

# ui.py:1573 EditLine.OnIMECloseReadingWnd
func OnIMECloseReadingWnd():
	self.readingWnd.Hide()
	return true

# ui.py / uicommon.py EditLine IME update callback hook
func SetIMEUpdateEvent(event):
	self.eventIMEUpdate = event

# ui.py:1577 EditLine.OnIMEUpdate
func OnIMEUpdate():
	snd.PlaySound("sound/ui/type.wav")
	super.SetText(ime.GetText(self.bCodePage))
	if self.eventIMEUpdate:
		self.eventIMEUpdate.call()
# ui.py:1582 EditLine.OnIMETab
func OnIMETab():
	if self.eventTab:
		self.eventTab.call()
		return true
	return false

# ui.py:1589 EditLine.OnIMEReturn
func OnIMEReturn():
	snd.PlaySound("sound/ui/click.wav")
	self.eventReturn.call()
	return true

# ui.py:1595 EditLine.OnPressEscapeKey
func OnPressEscapeKey():
	self.eventEscape.call()
	return true

# ui.py:1599 EditLine.OnKeyDown
func OnKeyDown(key):
	if (UiUtil.eq(app.DIK_F1, key)):
		return false
	if (UiUtil.eq(app.DIK_F2, key)):
		return false
	if (UiUtil.eq(app.DIK_F3, key)):
		return false
	if (UiUtil.eq(app.DIK_F4, key)):
		return false
	if (UiUtil.eq(app.DIK_F5, key)):
		return false
	if (UiUtil.eq(app.DIK_LALT, key)):
		return false
	if (UiUtil.eq(app.DIK_SYSRQ, key)):
		return false
	if (UiUtil.eq(app.DIK_LCONTROL, key)):
		return false
	if (UiUtil.eq(app.DIK_V, key)):
		if app.IsPressed(app.DIK_LCONTROL):
			ime.PasteTextFromClipBoard()
	return true

# ui.py:1622 EditLine.OnKeyUp
func OnKeyUp(key):
	if (UiUtil.eq(app.DIK_F1, key)):
		return false
	if (UiUtil.eq(app.DIK_F2, key)):
		return false
	if (UiUtil.eq(app.DIK_F3, key)):
		return false
	if (UiUtil.eq(app.DIK_F4, key)):
		return false
	if (UiUtil.eq(app.DIK_F5, key)):
		return false
	if (UiUtil.eq(app.DIK_LALT, key)):
		return false
	if (UiUtil.eq(app.DIK_SYSRQ, key)):
		return false
	if (UiUtil.eq(app.DIK_LCONTROL, key)):
		return false
	return true

# ui.py:1642 EditLine.OnIMEKeyDown
func OnIMEKeyDown(key):
	if (UiUtil.eq(app.VK_LEFT, key)):
		ime.MoveLeft()
		return true
	if (UiUtil.eq(app.VK_RIGHT, key)):
		ime.MoveRight()
		return true
	if (UiUtil.eq(app.VK_HOME, key)):
		ime.MoveHome()
		return true
	if (UiUtil.eq(app.VK_END, key)):
		ime.MoveEnd()
		return true
	if (UiUtil.eq(app.VK_DELETE, key)):
		ime.Delete()
		super.SetText(ime.GetText(self.bCodePage))
		return true
	return true

# ui.py:1671 EditLine.OnMouseLeftButtonDown
func OnMouseLeftButtonDown():
	var PixelPosition
	if (UiUtil.eq(false, self.IsIn())):
		return false
	self.SetFocus()
	PixelPosition = wndMgr.GetCursorPosition(self.hWnd)
	ime.SetCursorPosition(PixelPosition)
