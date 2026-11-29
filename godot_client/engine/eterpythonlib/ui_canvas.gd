## The UI canvas: the part of CPythonApplication (UserInterface/PythonApplication.cpp,
## PythonApplicationEvent.cpp, PythonApplicationProcedure.cpp) that drives the window system.
##
## Each frame (_process) does what CPythonApplication::Process does for the UI: it advances the
## frame timer (CTimer::Advance), moves the mouse (OnMouseMove: SetResolution, then RunMouseMove
## at the cursor) and updates the windows (OnUIUpdate). _draw renders them (OnUIRender) between
## CPythonGraphic.BeginUIRender and EndUIRender, after SetInterfaceRenderState.
##
## Input follows the original's two keyboard paths. DirectInput (CInputKeyboard::UpdateKeyboard)
## reports a key's change of state by its DIK scan code, with no autorepeat: OnKeyDown, OnKeyUp,
## and Escape runs RunPressEscapeKey before RunKeyDown. The window procedure's WM_KEYDOWN
## reports the virtual-key code, with autorepeat (OnIMEKeyDown), and WM_CHAR feeds the IME
## (ime.WMChar). The mouse follows the window procedure: the 300 ms and 5 pixel double-click rule
## on the left button, a double click that does not run the button-down first
## (__BL_MOUSE_WHEEL_TOP_WINDOW__), the counted capture that drops a button-up the window did not
## see go down, and the wheel (> 0 is OnMouseWheelButtonUp, else Down).
##
## The screen is the canvas: its size is the window manager's screen size and resolution.
class_name UICanvas
extends Control

# PythonApplicationProcedure.cpp:51
const c_DoubleClickTime := 300
# PythonApplicationProcedure.cpp:52
const c_DoubleClickBox := 5

# Godot physical key → DirectInput scan code (dinput.h), for keys with no left/right twin.
const DIK_BY_KEY := {
	KEY_ESCAPE: 0x01, KEY_1: 0x02, KEY_2: 0x03, KEY_3: 0x04, KEY_4: 0x05, KEY_5: 0x06,
	KEY_6: 0x07, KEY_7: 0x08, KEY_8: 0x09, KEY_9: 0x0A, KEY_0: 0x0B, KEY_MINUS: 0x0C,
	KEY_EQUAL: 0x0D, KEY_BACKSPACE: 0x0E, KEY_TAB: 0x0F, KEY_Q: 0x10, KEY_W: 0x11, KEY_E: 0x12,
	KEY_R: 0x13, KEY_T: 0x14, KEY_Y: 0x15, KEY_U: 0x16, KEY_I: 0x17, KEY_O: 0x18, KEY_P: 0x19,
	KEY_BRACKETLEFT: 0x1A, KEY_BRACKETRIGHT: 0x1B, KEY_ENTER: 0x1C, KEY_A: 0x1E, KEY_S: 0x1F,
	KEY_D: 0x20, KEY_F: 0x21, KEY_G: 0x22, KEY_H: 0x23, KEY_J: 0x24, KEY_K: 0x25, KEY_L: 0x26,
	KEY_SEMICOLON: 0x27, KEY_APOSTROPHE: 0x28, KEY_QUOTELEFT: 0x29, KEY_BACKSLASH: 0x2B,
	KEY_Z: 0x2C, KEY_X: 0x2D, KEY_C: 0x2E, KEY_V: 0x2F, KEY_B: 0x30, KEY_N: 0x31, KEY_M: 0x32,
	KEY_COMMA: 0x33, KEY_PERIOD: 0x34, KEY_SLASH: 0x35, KEY_KP_MULTIPLY: 0x37, KEY_SPACE: 0x39,
	KEY_CAPSLOCK: 0x3A, KEY_F1: 0x3B, KEY_F2: 0x3C, KEY_F3: 0x3D, KEY_F4: 0x3E, KEY_F5: 0x3F,
	KEY_F6: 0x40, KEY_F7: 0x41, KEY_F8: 0x42, KEY_F9: 0x43, KEY_F10: 0x44, KEY_NUMLOCK: 0x45,
	KEY_SCROLLLOCK: 0x46, KEY_KP_7: 0x47, KEY_KP_8: 0x48, KEY_KP_9: 0x49, KEY_KP_SUBTRACT: 0x4A,
	KEY_KP_4: 0x4B, KEY_KP_5: 0x4C, KEY_KP_6: 0x4D, KEY_KP_ADD: 0x4E, KEY_KP_1: 0x4F,
	KEY_KP_2: 0x50, KEY_KP_3: 0x51, KEY_KP_0: 0x52, KEY_KP_PERIOD: 0x53, KEY_SECTION: 0x56,
	KEY_F11: 0x57, KEY_F12: 0x58, KEY_KP_ENTER: 0x9C, KEY_KP_DIVIDE: 0xB5, KEY_PRINT: 0xB7,
	KEY_PAUSE: 0xC5, KEY_HOME: 0xC7, KEY_UP: 0xC8, KEY_PAGEUP: 0xC9, KEY_LEFT: 0xCB,
	KEY_RIGHT: 0xCD, KEY_END: 0xCF, KEY_DOWN: 0xD0, KEY_PAGEDOWN: 0xD1, KEY_INSERT: 0xD2,
	KEY_DELETE: 0xD3, KEY_MENU: 0xDD,
}
# The keys DirectInput tells left from right: [left, right].
const DIK_BY_SIDED_KEY := {
	KEY_CTRL: [0x1D, 0x9D], KEY_SHIFT: [0x2A, 0x36], KEY_ALT: [0x38, 0xB8], KEY_META: [0xDB, 0xDC],
}

# Godot key → Windows virtual-key code (winuser.h), for WM_KEYDOWN. Letters and digits are
# their ASCII codes in both.
const VK_BY_KEY := {
	KEY_BACKSPACE: 0x08, KEY_TAB: 0x09, KEY_ENTER: 0x0D, KEY_KP_ENTER: 0x0D, KEY_SHIFT: 0x10,
	KEY_CTRL: 0x11, KEY_ALT: 0x12, KEY_PAUSE: 0x13, KEY_CAPSLOCK: 0x14, KEY_ESCAPE: 0x1B,
	KEY_SPACE: 0x20, KEY_PAGEUP: 0x21, KEY_PAGEDOWN: 0x22, KEY_END: 0x23, KEY_HOME: 0x24,
	KEY_LEFT: 0x25, KEY_UP: 0x26, KEY_RIGHT: 0x27, KEY_DOWN: 0x28, KEY_PRINT: 0x2C,
	KEY_INSERT: 0x2D, KEY_DELETE: 0x2E, KEY_META: 0x5B, KEY_MENU: 0x5D, KEY_KP_0: 0x60,
	KEY_KP_1: 0x61, KEY_KP_2: 0x62, KEY_KP_3: 0x63, KEY_KP_4: 0x64, KEY_KP_5: 0x65,
	KEY_KP_6: 0x66, KEY_KP_7: 0x67, KEY_KP_8: 0x68, KEY_KP_9: 0x69, KEY_KP_MULTIPLY: 0x6A,
	KEY_KP_ADD: 0x6B, KEY_KP_SUBTRACT: 0x6D, KEY_KP_PERIOD: 0x6E, KEY_KP_DIVIDE: 0x6F,
	KEY_F1: 0x70, KEY_F2: 0x71, KEY_F3: 0x72, KEY_F4: 0x73, KEY_F5: 0x74, KEY_F6: 0x75,
	KEY_F7: 0x76, KEY_F8: 0x77, KEY_F9: 0x78, KEY_F10: 0x79, KEY_F11: 0x7A, KEY_F12: 0x7B,
	KEY_NUMLOCK: 0x90, KEY_SCROLLLOCK: 0x91, KEY_SEMICOLON: 0xBA, KEY_EQUAL: 0xBB,
	KEY_COMMA: 0xBC, KEY_MINUS: 0xBD, KEY_PERIOD: 0xBE, KEY_SLASH: 0xBF, KEY_QUOTELEFT: 0xC0,
	KEY_BRACKETLEFT: 0xDB, KEY_BACKSLASH: 0xDC, KEY_BRACKETRIGHT: 0xDD, KEY_APOSTROPHE: 0xDE,
}

# WM_CHAR's control characters for keys Godot reports with no unicode.
const CHAR_BY_KEY := {
	KEY_BACKSPACE: 0x08, KEY_TAB: 0x09, KEY_ENTER: 0x0D, KEY_KP_ENTER: 0x0D, KEY_ESCAPE: 0x1B,
}

# CPythonApplication::m_dwLButtonDownTime, s_xDownPosition, s_yDownPosition
var m_dwLButtonDownTime: int = 0
var s_xDownPosition: int = 0
var s_yDownPosition: int = 0
# PythonApplicationProcedure.cpp:8 gs_nMouseCaptureRef
var gs_nMouseCaptureRef: int = 0
# CInputKeyboard's pressed state, by DIK code.
var m_abPressed: Dictionary = {}
# CTimer's last frame time.
# Key state changes since the last frame, [DIK, pressed]: DirectInput is read once a frame
# (UpdateKeyboard), after the window messages of that frame.
var m_akKeyChanges: Array = []


func _init() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_ALL


func _ready() -> void:
	# CPythonIME::Instance().SetInputEventSink: the application receives the IME's return, tab
	# and update events, and passes them on to the window manager.
	if ime.ms_pEvent == null:
		ime.ms_pEvent = CWindowManager.Instance()
	resized.connect(_OnResized)
	_OnResized()


func _OnResized() -> void:
	CWindowManager.Instance().SetScreenSize(int(size.x), int(size.y))


# PythonApplication.cpp:450 CPythonApplication::Process, the UI part of it.
func _process(_delta: float) -> void:
	# PythonApplication.cpp: CTimer::Advance, then the milliseconds since the last frame
	CTimer.Instance().Advance()
	CWindow.ms_dwTimerElapsedMilliecond = CTimer.Instance().GetElapsedMilliecond()
	# PythonApplication.cpp:484 UpdateKeyboard
	UpdateKeyboard()
	# PythonApplication.cpp:489 GetCursorPos, then OnMouseMove
	var kPos: Vector2 = get_local_mouse_position()
	OnMouseMove(int(kPos.x), int(kPos.y))
	# PythonApplication.cpp:518
	OnUIUpdate()
	queue_redraw()


func _draw() -> void:
	# PythonApplication.cpp:638 m_pyGraphic.Begin ... SetInterfaceRenderState, OnUIRender, End
	var rkGrp: CPythonGraphic = CPythonGraphic.Instance()
	rkGrp.BeginUIRender(self)
	rkGrp.SetInterfaceRenderState()
	OnUIRender()
	rkGrp.EndUIRender()


# PythonApplicationEvent.cpp:15 CPythonApplication::OnUIUpdate
func OnUIUpdate() -> void:
	CWindowManager.Instance().Update()


# PythonApplicationEvent.cpp:21 CPythonApplication::OnUIRender
func OnUIRender() -> void:
	CWindowManager.Instance().Render()


# PythonApplicationEvent.cpp:85 CPythonApplication::OnMouseMove, the UI part (the camera drag
# belongs to the game view).
func OnMouseMove(x: int, y: int) -> void:
	var rkWndMgr: CWindowManager = CWindowManager.Instance()
	rkWndMgr.SetResolution(int(size.x), int(size.y))
	rkWndMgr.RunMouseMove(x, y)


# PythonApplicationEvent.cpp:61 CPythonApplication::OnMouseWheel (__BL_MOUSE_WHEEL_TOP_WINDOW__).
# The camera wheel, when no window takes it, belongs to the game view.
func OnMouseWheel(nLen: int) -> bool:
	if nLen > 0:
		return CWindowManager.Instance().OnMouseWheelButtonUp()
	return CWindowManager.Instance().OnMouseWheelButtonDown()


# PythonApplicationEvent.cpp:150 CPythonApplication::OnKeyDown
func OnKeyDown(iIndex: int) -> void:
	var rkWndMgr: CWindowManager = CWindowManager.Instance()
	if iIndex == app.DIK_ESCAPE:
		rkWndMgr.RunPressEscapeKey()
	rkWndMgr.RunKeyDown(iIndex)


# PythonApplicationEvent.cpp:161 CPythonApplication::OnKeyUp
func OnKeyUp(iIndex: int) -> void:
	CWindowManager.Instance().RunKeyUp(iIndex)


# PythonApplicationEvent.cpp:182 CPythonApplication::OnIMEKeyDown
func OnIMEKeyDown(iIndex: int) -> void:
	CWindowManager.Instance().RunIMEKeyDown(iIndex)


# PythonApplicationProcedure.cpp:10 CPythonApplication::SafeSetCapture
func SafeSetCapture() -> void:
	gs_nMouseCaptureRef += 1


# PythonApplicationProcedure.cpp:16 CPythonApplication::SafeReleaseCapture
func SafeReleaseCapture() -> void:
	gs_nMouseCaptureRef -= 1


# GetCapture() == hWnd
func _HasCapture() -> bool:
	return gs_nMouseCaptureRef > 0


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		_MouseButton(event as InputEventMouseButton)
		accept_event()


func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		_Key(event as InputEventKey)


# PythonApplicationProcedure.cpp:121-185 WM_LBUTTONDOWN ... WM_RBUTTONUP, WM_MOUSEWHEEL
func _MouseButton(event: InputEventMouseButton) -> void:
	var x: int = int(event.position.x)
	var y: int = int(event.position.y)
	var rkWndMgr: CWindowManager = CWindowManager.Instance()
	match event.button_index:
		MOUSE_BUTTON_LEFT:
			if event.pressed:
				SafeSetCapture()
				if (Time.get_ticks_msec() - m_dwLButtonDownTime < c_DoubleClickTime
						and absi(x - s_xDownPosition) < c_DoubleClickBox
						and absi(y - s_yDownPosition) < c_DoubleClickBox):
					m_dwLButtonDownTime = 0
					# PythonApplicationEvent.cpp:126 OnMouseLeftButtonDoubleClick: with
					# __BL_MOUSE_WHEEL_TOP_WINDOW__ it does not run the button-down first.
					rkWndMgr.RunMouseLeftButtonDoubleClick(x, y)
				else:
					m_dwLButtonDownTime = Time.get_ticks_msec()
					rkWndMgr.RunMouseLeftButtonDown(x, y)
				s_xDownPosition = x
				s_yDownPosition = y
			elif _HasCapture():
				SafeReleaseCapture()
				rkWndMgr.RunMouseLeftButtonUp(x, y)
		MOUSE_BUTTON_MIDDLE:
			if event.pressed:
				SafeSetCapture()
				rkWndMgr.RunMouseMiddleButtonDown(x, y)
			elif _HasCapture():
				SafeReleaseCapture()
				rkWndMgr.RunMouseMiddleButtonUp(x, y)
		MOUSE_BUTTON_RIGHT:
			if event.pressed:
				SafeSetCapture()
				rkWndMgr.RunMouseRightButtonDown(x, y)
			elif _HasCapture():
				SafeReleaseCapture()
				rkWndMgr.RunMouseRightButtonUp(x, y)
		MOUSE_BUTTON_WHEEL_UP:
			# WM_MOUSEWHEEL with a positive delta (120 a notch)
			if event.pressed:
				OnMouseWheel(120)
		MOUSE_BUTTON_WHEEL_DOWN:
			if event.pressed:
				OnMouseWheel(-120)


# The DIK scan code of a key, or 0 for a key DirectInput has no code for.
static func GetDIK(event: InputEventKey) -> int:
	var key: int = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
	if DIK_BY_SIDED_KEY.has(key):
		var pair: Array = DIK_BY_SIDED_KEY[key]
		return pair[1] if event.location == KEY_LOCATION_RIGHT else pair[0]
	return DIK_BY_KEY.get(key, 0)


# The virtual-key code WM_KEYDOWN carries, or 0.
static func GetVK(event: InputEventKey) -> int:
	var key: int = event.keycode if event.keycode != KEY_NONE else event.physical_keycode
	if (key >= KEY_A and key <= KEY_Z) or (key >= KEY_0 and key <= KEY_9):
		return key
	return VK_BY_KEY.get(key, 0)


# The character WM_CHAR carries for a key press, or 0 for none. Ctrl with a letter is the
# letter's control character, as TranslateMessage makes it.
static func GetChar(event: InputEventKey) -> int:
	if event.ctrl_pressed and not event.alt_pressed and event.keycode >= KEY_A \
			and event.keycode <= KEY_Z:
		return event.keycode - KEY_A + 1
	if event.unicode != 0:
		return event.unicode
	return CHAR_BY_KEY.get(event.keycode, 0)


# EterLib/Input.cpp:104 CInputKeyboard::UpdateKeyboard: each key whose state changed, by its
# DIK code; a key held down reports one OnKeyDown (no autorepeat).
func UpdateKeyboard() -> void:
	var akChanges: Array = m_akKeyChanges
	m_akKeyChanges = []
	for kChange: Array in akChanges:
		var iDIK: int = kChange[0]
		if kChange[1]:
			if not m_abPressed.get(iDIK, false):
				m_abPressed[iDIK] = true
				OnKeyDown(iDIK)
		elif m_abPressed.get(iDIK, false):
			m_abPressed[iDIK] = false
			OnKeyUp(iDIK)


func _Key(event: InputEventKey) -> void:
	var iDIK: int = GetDIK(event)
	if iDIK != 0 and not event.echo:
		m_akKeyChanges.append([iDIK, event.pressed])
	if not event.pressed:
		return
	# PythonApplicationProcedure.cpp:117 WM_KEYDOWN, autorepeated
	var iVK: int = GetVK(event)
	if iVK != 0:
		OnIMEKeyDown(iVK)
	# PythonApplicationProcedure.cpp:113 WM_CHAR
	var c: int = GetChar(event)
	if c != 0:
		ime.WMChar(c)
