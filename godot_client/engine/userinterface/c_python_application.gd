class_name CPythonApplication
extends RefCounted
## UserInterface/PythonApplication.cpp, PythonApplicationEvent.cpp, PythonApplicationCursor.cpp,
## PythonApplicationProcedure.cpp and the UI part of PythonApplicationCamera.cpp: the client's
## application (`CPythonApplication : CMSApplication, CInputKeyboard, IAbstractApplication`), a
## singleton the `app` module reaches through `CPythonApplication.Instance()`.
##
## The Win32 window is a Control (`m_hWnd`, the `_MSWindow` class below) that Create adds to the
## node `Initialize` was given (WinMain's HINSTANCE: the scene's root). Its input events are the
## window messages: `WindowProcedure` receives them as the original's window procedure does
## (WM_LBUTTONDOWN ... WM_MOUSEWHEEL, WM_KEYDOWN, WM_CHAR, WM_CLOSE, WM_ACTIVATEAPP, WM_SIZE).
## DirectInput's keyboard state is the key state those events leave (`ms_diks`), read once a
## frame by `UpdateKeyboard`, as `CInputKeyboard::UpdateKeyboard` reads the device.
##
## `Loop` is a coroutine: each turn awaits the engine's next frame, in which Godot has
## dispatched the window's pending messages (MessageProcess), then runs `Process`. The original
## dispatched one message per turn and ran `Process` only when the queue was empty; Godot
## dispatches every pending event before the frame, which is the same order for a frame's
## messages and its `Process`.
##
## The members the 3D engine owns (CPythonBackground, CCameraManager, the character, effect,
## item and flying managers, the light and sound managers, the guild mark uploader and
## downloader) are the 3D engine port's (G6) and not here: where `Process` or an event reaches
## one, a comment names the call, and the branch acts as the original does when the manager has
## nothing (no current camera, no map ready).

# PythonApplication.h:82 EDeviceState
const DEVICE_STATE_FALSE := 0
const DEVICE_STATE_SKIP := 1
const DEVICE_STATE_OK := 2

# PythonApplication.h:89 ECursorMode
const CURSOR_MODE_HARDWARE := 0
const CURSOR_MODE_SOFTWARE := 1

# PythonApplication.h:95 ECursorShape
const CURSOR_SHAPE_NORMAL := 0
const CURSOR_SHAPE_ATTACK := 1
const CURSOR_SHAPE_TARGET := 2
const CURSOR_SHAPE_TALK := 3
const CURSOR_SHAPE_CANT_GO := 4
const CURSOR_SHAPE_PICK := 5
const CURSOR_SHAPE_DOOR := 6
const CURSOR_SHAPE_CHAIR := 7
const CURSOR_SHAPE_MAGIC := 8
const CURSOR_SHAPE_BUY := 9
const CURSOR_SHAPE_SELL := 10
const CURSOR_SHAPE_CAMERA_ROTATE := 11
const CURSOR_SHAPE_HSIZE := 12
const CURSOR_SHAPE_VSIZE := 13
const CURSOR_SHAPE_HVSIZE := 14
const CURSOR_SHAPE_COUNT := 15
const NORMAL := CURSOR_SHAPE_NORMAL
const ATTACK := CURSOR_SHAPE_ATTACK
const TARGET := CURSOR_SHAPE_TARGET
const CAMERA_ROTATE := CURSOR_SHAPE_CAMERA_ROTATE
const CURSOR_COUNT := CURSOR_SHAPE_COUNT

# PythonApplication.h:139
const CAMERA_MODE_NORMAL := 0
const CAMERA_MODE_STAND := 1
const CAMERA_MODE_BLEND := 2
const EVENT_CAMERA_NUMBER := 101

# resource.h:14-27, the cursor resources of CreateCursors (PythonApplicationCursor.cpp:11).
const IDC_CURSOR_NORMAL := 102
const IDC_CURSOR_ATTACK := 104
const IDC_CURSOR_CHAIR := 105
const IDC_CURSOR_DOOR := 106
const IDC_CURSOR_NO := 107
const IDC_CURSOR_PICK := 108
const IDC_CURSOR_TALK := 109
const IDC_CURSOR_BUY := 110
const IDC_CURSOR_SELL := 111
const IDC_CURSOR_CAMERA_ROTATE := 139
const IDC_CURSOR_HSIZE := 140
const IDC_CURSOR_VSIZE := 141
const IDC_CURSOR_HVSIZE := 142

# PythonApplicationProcedure.cpp:51-52
const c_DoubleClickTime := 300
const c_DoubleClickBox := 5

# LOCALE_INC.H:4 APP_TITLE, the window's title (appCreate passes it, not its argument)
const APP_TITLE := "pdf-server-git"

# dinput.h DIK_ESCAPE
const DIK_ESCAPE := 0x01

# PythonApplication.cpp:22 MIN_FOG, g_specularSpd
static var MIN_FOG := 2400.0
static var g_specularSpd := 0.007
# PythonApplication.cpp:165
static var PERF_CHECKER_RENDER_GAME := false
# PythonApplicationModule.cpp:108-139: the globals appSetHairColorEnable,
# appSetArmorSpecularEnable and appSetWeaponSpecularEnable set (GameLib's HAIR_COLOR_ENABLE,
# USE_ARMOR_SPECULAR, USE_WEAPON_SPECULAR), read by the 3D engine port.
static var HAIR_COLOR_ENABLE := 0
static var USE_ARMOR_SPECULAR := 0
static var USE_WEAPON_SPECULAR := 0
static var SKILL_EFFECT_UPGRADE_ENABLE := 0
static var TWOHANDED_WEWAPON_ATT_SPEED_DECREASE_VALUE := 0
static var RIDE_HORSE_ENABLE := 0
static var g_fSpecularColor := Color(1.0, 1.0, 1.0, 1.0)
static var g_iAccumulationTime := 0
static var bVisibleNotice := true
static var bTestServerFlag := false
static var g_lTextTailLivingTime := 5000
static var ms_fCameraMaxDistance := 2500.0
# PythonApplication.h:67 EInfo
const INFO_ACTOR := 0
const INFO_EFFECT := 1
const INFO_ITEM := 2
const INFO_TEXTTAIL := 3


# PythonApplication.h:145 SCameraPos
class SCameraPos:
	extends RefCounted
	var m_fUpDir := 0.0
	var m_fViewDir := 0.0
	var m_fCrossDir := 0.0

	func Duplicate() -> SCameraPos:
		var p := SCameraPos.new()
		p.m_fUpDir = m_fUpDir
		p.m_fViewDir = m_fViewDir
		p.m_fCrossDir = m_fCrossDir
		return p


# PythonApplication.h:158 SCameraSetting
class SCameraSetting:
	extends RefCounted
	var v3CenterPosition := Vector3.ZERO
	var kCmrPos: SCameraPos = SCameraPos.new()
	var fRotation := 0.0
	var fPitch := 0.0
	var fZoom := 0.0

	func Duplicate() -> SCameraSetting:
		var s := SCameraSetting.new()
		s.v3CenterPosition = v3CenterPosition
		s.kCmrPos = kCmrPos.Duplicate()
		s.fRotation = fRotation
		s.fPitch = fPitch
		s.fZoom = fZoom
		return s

# PythonApplication.cpp:25 CPythonApplication::ms_pInstance
static var ms_pInstance: CPythonApplication = null
# PythonApplicationProcedure.cpp:8 gs_nMouseCaptureRef
static var gs_nMouseCaptureRef := 0
# EterLib/Input.cpp:6-7 CInputKeyboard::ms_bPressedKey, ms_diks
static var ms_bPressedKey := PackedByteArray()
static var ms_diks := PackedByteArray()
# EterLib/Input.cpp:5 ms_lpKeyboard: true once InitializeKeyboard acquired the device.
static var ms_lpKeyboard := false
# CMSApplication::ms_hInstance (MSApplication.cpp:16): the node the window is created in.
static var ms_hInstance: Node = null

# PythonApplication.cpp:31-45, the constructor's initialiser list
var m_bCursorVisible := true
var m_bLiarCursorOn := false
var m_iCursorMode := CURSOR_MODE_HARDWARE
var m_isWindowed := false
var m_isFrameSkipDisable := false
var m_poMouseHandler: WeakRef = null
var m_dwUpdateFPS := 0
var m_dwRenderFPS := 0
var m_fAveRenderTime := 0.0
var m_dwFaceCount := 0
var m_fGlobalTime := 0.0
var m_fGlobalElapsedTime := 0.0
var m_dwLButtonDownTime := 0
var m_dwLButtonUpTime := 0
var m_dwLastIdleTime := 0

var m_dwWidth := 800
var m_dwHeight := 600
var m_isWindowFullScreenEnable := false
var m_v3CenterPosition := Vector3.ZERO
var m_dwStartLocalTime := 0
var m_tServerTime := 0
var m_tLocalStartTime := 0
var m_strIP := ""
var m_iPort := 0
var m_iFPS := 60
var m_isActivateWnd := false
var m_isMinimizedWnd := true
var m_fRotationSpeed := 0.0
var m_fPitchSpeed := 0.0
var m_fZoomSpeed := 0.0
var m_fFaceSpd := 0.0
var m_dwFaceAccCount := 0
var m_dwFaceAccTime := 0
var m_dwFaceSpdSum := 0
var m_dwFaceSpdCount := 0
var m_iCursorNum := CURSOR_SHAPE_NORMAL
var m_iContinuousCursorNum := CURSOR_SHAPE_NORMAL
var m_isSpecialCameraMode := false
var m_fCameraRotateSpeed := 1.5
var m_fCameraPitchSpeed := 1.5
var m_fCameraZoomSpeed := 0.05
var m_iCameraMode := CAMERA_MODE_NORMAL
var m_fBlendCameraStartTime := 0.0
var m_fBlendCameraBlendTime := 0.0
var m_iForceSightRange := -1
var m_dwCurRenderTime := 0
var m_dwCurUpdateTime := 0
var m_dwLoad := 0
var m_dwBufSleepSkipTime := 0
var m_hCurrentCursor := 0
# CursorShape -> the cursor resource LoadImage returned (TCursorHandleMap).
var m_CursorHandleMap: Dictionary = {}

# The members the UI part reaches (PythonApplication.h:343-399).
var m_timer: CTimer = null
var m_pyGraphic: CPythonGraphic = null
var m_kWndMgr: CWindowManager = null
var m_pyNetworkStream: Object = null
var m_kAccountConnector: Object = null
var m_pySystem: CPythonSystem = null
# Camera state mirrors CCamera until CCameraManager (3D engine port) attaches a camera.
var m_fCameraDistance := 1500.0
var m_fCameraPitch := 30.0
var m_fCameraRotation := 0.0
var m_fCameraTargetHeight := 180.0
var m_fCameraResistance := 0.0
var m_bCameraLocked := false
var m_iCurrentCameraNum := 0
var m_kCmrPos: SCameraPos = SCameraPos.new()
var m_kCmrSpd: SCameraPos = SCameraPos.new()
var m_DefaultCameraSetting: SCameraSetting = SCameraSetting.new()
var m_kEventCameraSetting: SCameraSetting = SCameraSetting.new()
var m_kEndBlendCameraSetting: SCameraSetting = SCameraSetting.new()
var m_pActiveCamera: Object = null
# PythonApplicationWebPage.cpp state
var m_bWebPageVisible := false
var m_strWebPageURL := ""
var m_rcWebPage := Rect2i()
# ENABLE_MULTIFARM_BLOCK state
var m_iMultiFarmIconStatus := 0

# CMSWindow::m_hWnd: the window's Control, created by Create.
var m_hWnd: Control = null
# GetCursorPos + ScreenToClient: the cursor over the window's client area, as the window's
# mouse messages last reported it (a test's pushed events move it, as the real cursor does).
var m_kCursorPos := Vector2i.ZERO
# WM_QUIT: PostQuitMessage has been called and the message loop ends at its next turn.
var m_bQuitMessage := false
var m_iQuitCode := 0

# PythonApplication.cpp:430-443, Process's function statics.
var s_dwUpdateFrameCount := 0
var s_dwRenderFrameCount := 0
var s_dwFaceCount := 0
var s_uiLoad := 0
var s_dwCheckTime := 0
var s_bFrameSkip := false
var s_uiNextFrameTime := 0
var s_dwRenderCheckTime := -1
var s_dwRenderRangeTime := 0
var s_dwRenderRangeFrame := 0
var s_fBufRenderTime := 0.0
var s_fAveRenderTime := 16.0
# PythonApplicationProcedure.cpp:53-54
var s_xDownPosition := 0
var s_yDownPosition := 0


## The window: a Control the size of the back buffer, whose input events and notifications are
## the window messages CPythonApplication::WindowProcedure receives.
class _MSWindow:
	extends Control

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		focus_mode = Control.FOCUS_ALL

	func _gui_input(_event: InputEvent) -> void:
		accept_event()

	func _input(event: InputEvent) -> void:
		if CPythonApplication.ms_pInstance == null or not visible:
			return
		if event is InputEventKey:
			var kev := event as InputEventKey
			var is_fs_shortcut := kev.pressed and not kev.echo and (
				((kev.keycode == KEY_ENTER or kev.keycode == KEY_KP_ENTER) and kev.alt_pressed)
				or (kev.keycode == KEY_F and kev.ctrl_pressed and kev.meta_pressed)
			)
			if is_fs_shortcut:
				return
			CPythonApplication.ms_pInstance.WindowProcedure(event)
			var vp := get_viewport()
			if vp != null:
				vp.set_input_as_handled()
		elif event is InputEventMouse:
			CPythonApplication.ms_pInstance.WindowProcedure(event)

	func _notification(what: int) -> void:
		if CPythonApplication.ms_pInstance != null:
			CPythonApplication.ms_pInstance.WindowNotification(what)


## `CPythonApplication::Instance()` (PythonApplication.h:177), which asserts an application
## exists. A script loaded outside the application (a test, check_scripts.gd) has none: the
## `app` functions then do nothing.
static func Instance() -> CPythonApplication:
	return ms_pInstance


# PythonApplication.cpp:31 CPythonApplication::CPythonApplication
func _init() -> void:
	# SetEterExceptionHandler (not _DEBUG): the crash dump handler, Win32 only.
	m_timer = CTimer.Instance()
	CTimer.Instance().UseCustomTime()
	m_dwWidth = 800
	m_dwHeight = 600

	ms_pInstance = self
	m_isWindowFullScreenEnable = false

	m_v3CenterPosition = Vector3.ZERO
	m_dwStartLocalTime = CTimer.ELTimer_GetMSec()
	m_tServerTime = 0
	m_tLocalStartTime = 0

	m_iPort = 0
	m_iFPS = 60

	m_isActivateWnd = false
	m_isMinimizedWnd = true

	m_fRotationSpeed = 0.0
	m_fPitchSpeed = 0.0
	m_fZoomSpeed = 0.0

	m_fFaceSpd = 0.0

	m_dwFaceAccCount = 0
	m_dwFaceAccTime = 0

	m_dwFaceSpdSum = 0
	m_dwFaceSpdCount = 0

	# m_FlyingManager.SetMapManagerPtr(&m_pyBackground): the 3D engine port's.

	m_iCursorNum = CURSOR_SHAPE_NORMAL
	m_iContinuousCursorNum = CURSOR_SHAPE_NORMAL

	m_isSpecialCameraMode = false
	m_fCameraRotateSpeed = 1.5 # c_fDefaultCameraRotateSpeed
	m_fCameraPitchSpeed = 1.5 # c_fDefaultCameraPitchSpeed
	m_fCameraZoomSpeed = 0.05 # c_fDefaultCameraZoomSpeed

	m_iCameraMode = CAMERA_MODE_NORMAL
	m_fBlendCameraStartTime = 0.0
	m_fBlendCameraBlendTime = 0.0

	m_iForceSightRange = -1

	# CCameraManager::Instance().AddCamera(EVENT_CAMERA_NUMBER): the 3D engine port's.

	# CInputKeyboard::CInputKeyboard -> ResetKeyboard (Input.cpp:39)
	ResetKeyboard()
	# The members the constructor builds, in their declaration order (PythonApplication.h).
	m_kWndMgr = CWindowManager.Instance()
	m_pyGraphic = CPythonGraphic.Instance()
	m_pySystem = CPythonSystem.Instance()
	m_pyNetworkStream = CPythonNetworkStream.Instance()
	m_kAccountConnector = CAccountConnector.Instance()
	# CPythonIME's event sink is the application (IAbstractApplication, PythonIME.cpp:52-67).
	ime.ms_pEvent = self
	# The network stream's PostQuitMessage is the application's message queue.
	CPythonNetworkStream.s_cbPostQuitMessage = PostQuitMessage


# MSApplication.cpp:14 CMSApplication::Initialize
func Initialize(hInstance: Node) -> void:
	ms_hInstance = hInstance


# --- the message loop ---------------------------------------------------------------------------


## PostQuitMessage(iExitCode): the message loop ends at its next turn.
func PostQuitMessage(iExitCode: int) -> void:
	m_bQuitMessage = true
	m_iQuitCode = iExitCode


# PythonApplication.cpp:901 CPythonApplication::Loop
func Loop() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	while true:
		# IsMessage / MessageProcess: the engine dispatches the window's messages before the
		# frame; GetMessage returns 0 on WM_QUIT.
		await tree.process_frame
		if m_bQuitMessage:
			break
		if not Process():
			break
		m_dwLastIdleTime = CTimer.ELTimer_GetMSec()


# PythonApplication.cpp:152 CPythonApplication::Abort
func Abort() -> void:
	push_error("============================================================================================================")
	push_error("Abort!!!!\n\n")
	PostQuitMessage(0)


# PythonApplication.cpp:160 CPythonApplication::Exit
func Exit() -> void:
	PostQuitMessage(0)


# PythonApplication.cpp:413 CPythonApplication::SkipRenderBuffering
func SkipRenderBuffering(dwSleepMSec: int) -> void:
	m_dwBufSleepSkipTime = (CTimer.ELTimer_GetMSec() + dwSleepMSec) & 0xFFFFFFFF


# PythonApplication.cpp:418 CPythonApplication::Process
func Process() -> bool:
	CTimer.ELTimer_SetFrameMSec()

	var dwStart := CTimer.ELTimer_GetMSec()
	if s_dwCheckTime == 0:
		s_dwCheckTime = CTimer.ELTimer_GetMSec()
		s_uiNextFrameTime = CTimer.ELTimer_GetMSec()

	if CTimer.ELTimer_GetMSec() - s_dwCheckTime > 1000:
		m_dwUpdateFPS = s_dwUpdateFrameCount
		m_dwRenderFPS = s_dwRenderFrameCount
		m_dwLoad = s_uiLoad

		m_dwFaceCount = s_dwFaceCount / maxi(1, s_dwRenderFrameCount)

		s_dwCheckTime = CTimer.ELTimer_GetMSec()

		s_uiLoad = 0
		s_dwFaceCount = 0
		s_dwUpdateFrameCount = 0
		s_dwRenderFrameCount = 0

	# Update Time
	var rkTimer := CTimer.Instance()
	rkTimer.Advance()

	m_fGlobalTime = rkTimer.GetCurrentSecond()
	m_fGlobalElapsedTime = rkTimer.GetElapsedSecond()
	# CWindow::Update reads CTimer::GetElapsedMilliecond (PythonWindow.cpp:229) through this.
	CWindow.ms_dwTimerElapsedMilliecond = rkTimer.GetElapsedMilliecond()

	var uiFrameTime := rkTimer.GetElapsedMilliecond()
	s_uiNextFrameTime = (s_uiNextFrameTime + uiFrameTime) & 0xFFFFFFFF

	var updatestart := CTimer.ELTimer_GetMSec()
	# Network I/O
	m_pyNetworkStream.Process()
	if CGuildMarkUploader._instance != null:
		CGuildMarkUploader._instance.Process()
	if CGuildMarkDownloader._instance != null:
		CGuildMarkDownloader._instance.Process()
	m_kAccountConnector.Process()

	# Input Process: Keyboard
	UpdateKeyboard()
	# Mouse: GetCursorPos, ScreenToClient
	OnMouseMove(m_kCursorPos.x, m_kCursorPos.y)

	__UpdateCamera()
	# Update Game Playing
	var res_mgr := CResourceManager.Instance()
	if res_mgr != null and res_mgr.has_method("Update"):
		res_mgr.Update()
	if CEffectManager._instance != null:
		CEffectManager._instance.Update()
	if CFlyingManager._instance != null:
		CFlyingManager._instance.Update(m_fGlobalElapsedTime if m_fGlobalElapsedTime > 0.0 else 0.016)
	var chrmgr_inst: CPythonCharacterManager = CPythonCharacterManager.Instance()
	var main_inst_ev: CInstanceBase = chrmgr_inst.GetMainInstancePtr() if chrmgr_inst != null else null
	if main_inst_ev != null:
		var mp_ev: Vector3 = main_inst_ev.NEW_GetPixelPosition()
		CGameEventManager.Instance().SetCenterPosition(mp_ev.x, mp_ev.y, mp_ev.z)
	CGameEventManager.Instance().Update()
	OnCameraUpdate()
	OnMouseUpdate()
	OnUIUpdate()

	m_dwCurUpdateTime = (CTimer.ELTimer_GetMSec() - updatestart) & 0xFFFFFFFF

	var dwCurrentTime := CTimer.ELTimer_GetMSec()
	var bCurrentLateUpdate := false

	s_bFrameSkip = false

	if dwCurrentTime > s_uiNextFrameTime:
		var dt := dwCurrentTime - s_uiNextFrameTime
		var nAdjustTime := int((float(dt) / float(maxi(1, uiFrameTime))) * uiFrameTime)

		if dt >= 500:
			s_uiNextFrameTime = (s_uiNextFrameTime + nAdjustTime) & 0xFFFFFFFF
			print("FrameSkip Adjusting... %d" % nAdjustTime)
			CTimer.Instance().Adjust(nAdjustTime)

		s_bFrameSkip = true
		bCurrentLateUpdate = true

	if m_isFrameSkipDisable:
		s_bFrameSkip = false

	if not s_bFrameSkip:
		# CGrannyMaterial::TranslateSpecularMatrix(g_specularSpd, ...): the 3D engine port's.
		var dwRenderStartTime := CTimer.ELTimer_GetMSec()

		var canRender := true

		if m_isMinimizedWnd:
			canRender = false
		elif DEVICE_STATE_OK != CheckDeviceState():
			canRender = false

		if not IsActive():
			SkipRenderBuffering(3000)

		if not canRender:
			SkipRenderBuffering(3000)
		else:
			# CCullingManager::Instance().Update(): the 3D engine port's.
			# m_pyGraphic.Begin(): the window is the canvas the UI draws on.
			m_pyGraphic.BeginUIRender(m_hWnd)
			# m_pyGraphic.ClearDepthBuffer(): the UI canvas has no depth buffer.

			# Interface
			m_pyGraphic.SetInterfaceRenderState()

			OnUIRender()
			OnMouseRender()

			m_pyGraphic.EndUIRender()
			# m_pyGraphic.Show(): the engine presents the frame after Process.

			var dwRenderEndTime := CTimer.ELTimer_GetMSec()
			if s_dwRenderCheckTime < 0:
				s_dwRenderCheckTime = dwRenderEndTime

			m_dwCurRenderTime = (dwRenderEndTime - dwRenderStartTime) & 0xFFFFFFFF
			s_dwRenderRangeTime += m_dwCurRenderTime
			s_dwRenderRangeFrame += 1

			if dwRenderEndTime - s_dwRenderCheckTime > 1000:
				m_fAveRenderTime = float(s_dwRenderRangeTime) / float(s_dwRenderRangeFrame)

				s_dwRenderCheckTime = CTimer.ELTimer_GetMSec()
				s_dwRenderRangeTime = 0
				s_dwRenderRangeFrame = 0

			# m_pyGraphic.GetFaceCount(): the faces the 3D scene drew; the UI draws none, so
			# the face count stays 0 and the "> 5000" branch (the render-time based view
			# distance) is not taken. Its else branch is
			# m_pyBackground.SetViewDistanceSet(0, 25600.0f), the 3D engine port's (G6).
			var dwCurFaceCount := 0
			s_dwFaceCount += dwCurFaceCount

			s_dwRenderFrameCount += 1

	var rest := s_uiNextFrameTime - CTimer.ELTimer_GetMSec()

	if rest > 0 and not bCurrentLateUpdate:
		s_uiLoad -= rest
		# Sleep(rest): the frame pacing. The window has no vertical sync (Create), as the
		# original's windowed Direct3D device, so this sleep holds the client at the timer's
		# 16 and 17 ms frames.
		OS.delay_msec(rest)

	s_dwUpdateFrameCount += 1

	s_uiLoad += CTimer.ELTimer_GetMSec() - dwStart
	return true


# CMSApplication::IsActive (MSWindow.cpp): the window is the foreground window.
func IsActive() -> bool:
	return m_isActivateWnd


# PythonApplication.cpp:790 CPythonApplication::CheckDeviceState: the engine's rendering device
# is never lost or reset (DEVICESTATE_OK).
func CheckDeviceState() -> int:
	return DEVICE_STATE_OK


# PythonApplication.cpp:785 CPythonApplication::SetMouseHandler
func SetMouseHandler(poMouseHandler: Object) -> void:
	m_poMouseHandler = CWindow.MakeHandler(poMouseHandler)


# PythonApplication.cpp:1135 CPythonApplication::Create. Returns "" on success, else the
# exception's name (SET_EXCEPTION), which appCreate raises as a RuntimeError.
func Create(_poSelf: Variant, c_szName: String, width: int, height: int, Windowed: int) -> String:
	Windowed = 1 if _IsWindowed() else 0

	m_dwWidth = width
	m_dwHeight = height

	# Window: CMSWindow::Create, the window and its class.
	if ms_hInstance == null:
		push_error("CMSWindow::Create failed")
		return "CREATE_WINDOW"
	m_hWnd = _MSWindow.new()
	m_hWnd.name = "CPythonApplication"
	m_hWnd.position = Vector2.ZERO
	m_hWnd.size = Vector2(width, height)
	ms_hInstance.add_child(m_hWnd)
	var tree := ms_hInstance.get_tree()
	# WM_CLOSE reaches the window procedure instead of closing the application.
	tree.set_auto_accept_quit(false)
	# The back buffer is width x height (CreateDevice); the window shows it scaled.
	tree.root.content_scale_mode = Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	tree.root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_KEEP
	tree.root.content_scale_size = Vector2i(width, height)
	if not _IsHeadless():
		DisplayServer.window_set_title(c_szName)

	# m_pySystem.IsUseDefaultIME(): CPythonIME::UseDefaultIME has no macOS counterpart.

	if not _IsWindowed() and LocaleService.LocaleService_GetName() != "":
		# LocaleService_IsEUROPE(): the only ported locale (AGENTS.md).
		m_isWindowed = false
		m_isWindowFullScreenEnable = true
		__SetFullScreenWindow(width, height)
		Windowed = 1
	else:
		if Windowed:
			m_isWindowed = true
			# AdjustSize, then SetPosition centring the window 80 pixels above the middle.
			_AdjustSize.call_deferred(width, height)
		else:
			m_isWindowed = false

	# Cursor
	if not CreateCursors():
		push_error("CMSWindow::Cursors Create Error")
		return "CREATE_CURSOR"

	# m_SoundManager.Create(): the snd module's port plays through the engine.
	# CreateDevice: the engine's rendering device. GrannyCreateSharedDeformBuffer and
	# ReserveSoftwareTilingEnable are the 3D engine port's.
	if not _IsHeadless():
		# The windowed Direct3D device presents without waiting for the vertical blank; Process
		# paces the frames with its own sleep.
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0

	SetVisibleMode(true)

	if not InitializeKeyboard():
		return "CREATE_KEYBOARD"

	# m_pySystem.GetDisplaySettings(): the display mode list, Win32 only.
	if m_pySystem != null:
		m_pySystem.GetDisplaySettings()

	# Mouse
	if _IsSoftwareCursor():
		SetCursorMode(CURSOR_MODE_SOFTWARE)
	else:
		SetCursorMode(CURSOR_MODE_HARDWARE)

	# Network: m_netDevice.Create() starts WinSock; the engine's sockets need nothing.
	# CGrannyLODController::SetMinLODMode, m_pyItem.Create(): the 3D engine port's.

	# Other Modules
	GameType.DefaultFont_Startup()

	# CPythonIME::Instance().Create(GetWindowHandle()), then SetText("", 0)
	ime.SetText("")
	# CPythonTextTail::Initialize, m_LightManager.Initialize, CGraphicImageInstance::CreateSystem,
	# the sphere maps: the 3D engine port's. The sticky keys switch is Win32 only.
	# m_pyLoading.BeginThreadLoading(): the game data loader is the game-data port's.
	return ""


# PythonApplicationProcedure.cpp:23 CPythonApplication::__SetFullScreenWindow
func __SetFullScreenWindow(_dwWidth: int, _dwHeight: int) -> void:
	if _IsHeadless():
		return
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)


# CMSWindow::AdjustSize (MSWindow.cpp) and the centring of Create: the client area becomes
# width x height (in the screen's points), the window sits (screen - window - 80) / 2 down.
func _AdjustSize(width: int, height: int) -> void:
	if _IsHeadless():
		return
	var scr := DisplayServer.window_get_current_screen()
	var scale := DisplayServer.screen_get_scale(scr)
	var kSize := Vector2i(int(round(width * scale)), int(round(height * scale)))
	DisplayServer.window_set_size(kSize)
	var usable := DisplayServer.screen_get_usable_rect(scr)
	DisplayServer.window_set_position(usable.position
		+ Vector2i((usable.size.x - kSize.x) / 2, maxi(0, (usable.size.y - kSize.y - 80) / 2)))


# CMSWindow::SetVisibleMode: shows the window, which sends WM_SIZE (restored) and
# WM_ACTIVATEAPP.
func SetVisibleMode(bVisible: bool) -> void:
	m_hWnd.visible = bVisible
	__OnSize()
	m_isActivateWnd = true
	if not _IsHeadless():
		m_hWnd.grab_focus()


# PythonApplicationProcedure.cpp:194 WM_SIZE: a minimised window renders nothing.
func __OnSize() -> void:
	if _IsHeadless():
		m_isMinimizedWnd = false
	else:
		m_isMinimizedWnd = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_MINIMIZED
	OnSizeChange(m_dwWidth, m_dwHeight)


static func _IsHeadless() -> bool:
	return DisplayServer.get_name() == "headless"


# CPythonSystem::IsWindowed (PythonSystem.cpp:351), m_Config.bWindowed from metin2.cfg.
static func _IsWindowed() -> bool:
	return CPythonSystem.Instance().IsWindowed()


# CPythonSystem::IsSoftwareCursor (PythonSystem.cpp:206); SetDefaultConfig's false.
static func _IsSoftwareCursor() -> bool:
	return CPythonSystem.Instance().IsSoftwareCursor()


# PythonApplication.cpp:1410 CPythonApplication::Clear -> CPythonSystem::Clear
func Clear() -> void:
	if m_pySystem != null:
		m_pySystem.Clear()

# PythonApplication.cpp:1416 CPythonApplication::MultiFarmBlockIcon (ENABLE_MULTIFARM_BLOCK)
func MultiFarmBlockIcon(bStatus: int) -> void:
	m_iMultiFarmIconStatus = bStatus

# PythonApplication.cpp:1423 CPythonApplication::Destroy, the UI part: the window manager and
# the default fonts; the rest are the 3D engine's managers.
func Destroy() -> void:
	m_kWndMgr.Destroy()
	# CPythonSystem::SaveConfig, SaveInterfaceStatus: GameSettings saves its own file.
	GameType.DefaultFont_Cleanup()
	m_pyGraphic.Destroy()
	DestroyCursors()
	if m_hWnd != null and is_instance_valid(m_hWnd):
		m_hWnd.queue_free()
	m_hWnd = null
	if ime.ms_pEvent == self:
		ime.ms_pEvent = null
	if CPythonNetworkStream.s_cbPostQuitMessage == Callable(self, "PostQuitMessage"):
		CPythonNetworkStream.s_cbPostQuitMessage = Callable()
	if ms_pInstance == self:
		ms_pInstance = null


# --- time, position, connection ----------------------------------------------------------------


# PythonApplication.cpp:109 CPythonApplication::SetMinFog
func SetMinFog(fMinFog: float) -> void:
	MIN_FOG = fMinFog


# PythonApplication.cpp:114 CPythonApplication::SetFrameSkip
func SetFrameSkip(isEnable: bool) -> void:
	if isEnable:
		m_isFrameSkipDisable = false
	else:
		m_isFrameSkipDisable = true


# PythonApplication.cpp:1324 CPythonApplication::SetCenterPosition
func SetCenterPosition(fx: float, fy: float, fz: float) -> void:
	m_v3CenterPosition.x = +fx
	m_v3CenterPosition.y = -fy
	m_v3CenterPosition.z = +fz


# PythonApplication.cpp:1331 CPythonApplication::GetCenterPosition, as [x, y, z]
func GetCenterPosition() -> Array:
	return [+m_v3CenterPosition.x, -m_v3CenterPosition.y, +m_v3CenterPosition.z]


# PythonApplication.cpp:1339 CPythonApplication::SetServerTime
func SetServerTime(tTime: int) -> void:
	m_dwStartLocalTime = CTimer.ELTimer_GetMSec()
	m_tServerTime = tTime & 0xFFFFFFFF
	m_tLocalStartTime = int(Time.get_unix_time_from_system()) & 0xFFFFFFFF


# PythonApplication.cpp:1346 CPythonApplication::GetServerTime
func GetServerTime() -> int:
	return ((CTimer.ELTimer_GetMSec() - m_dwStartLocalTime) + m_tServerTime) & 0xFFFFFFFF


# PythonApplication.cpp:1351 CPythonApplication::GetServerTimeStamp
func GetServerTimeStamp() -> int:
	return ((int(Time.get_unix_time_from_system()) - m_tLocalStartTime) + m_tServerTime) & 0xFFFFFFFF


# PythonApplication.cpp:1356 CPythonApplication::GetGlobalTime
func GetGlobalTime() -> float:
	return m_fGlobalTime


# PythonApplication.cpp:1361 CPythonApplication::GetGlobalElapsedTime
func GetGlobalElapsedTime() -> float:
	return m_fGlobalElapsedTime


# PythonApplication.cpp:1366 CPythonApplication::SetFPS
func SetFPS(iFPS: int) -> void:
	m_iFPS = iFPS


# PythonApplication.cpp:1371 CPythonApplication::GetWidth
func GetWidth() -> int:
	return m_dwWidth


# PythonApplication.cpp:1376 CPythonApplication::GetHeight
func GetHeight() -> int:
	return m_dwHeight


# PythonApplication.cpp:1381 CPythonApplication::SetConnectData
func SetConnectData(c_szIP: String, iPort: int) -> void:
	m_strIP = c_szIP
	m_iPort = iPort


# PythonApplication.cpp:1387 CPythonApplication::GetConnectData, as [ip, port]
func GetConnectData() -> Array:
	return [m_strIP, m_iPort]


# PythonApplication.cpp:1405 CPythonApplication::SetForceSightRange
func SetForceSightRange(iRange: int) -> void:
	m_iForceSightRange = iRange



# PythonApplication.cpp:133 CPythonApplication::GetInfo
func GetInfo(eInfo: int) -> String:
	match eInfo:
		INFO_ACTOR:
			return CPythonCharacterManager.Instance().GetInfo()
		INFO_EFFECT:
			return "Effect: Inst 0, Pool 0"
		INFO_ITEM:
			var out: Array = []
			CPythonItem.Instance().GetInfo(out)
			return String(out[0]) if not out.is_empty() else ""
		INFO_TEXTTAIL:
			return "TextTail: Inst 0"
	return ""


# PythonApplication.h:192-198 performance stat accessors
func GetUpdateFPS() -> int:
	return m_dwUpdateFPS


func GetRenderFPS() -> int:
	return m_dwRenderFPS


func GetAveRenderTime() -> float:
	return m_fAveRenderTime


func GetCurRenderTime() -> int:
	return m_dwCurRenderTime


func GetCurUpdateTime() -> int:
	return m_dwCurUpdateTime


func GetLoad() -> int:
	return m_dwLoad


func GetFaceSpeed() -> float:
	return m_fFaceSpd


func GetFaceCount() -> int:
	return m_dwFaceCount


# PythonApplication.cpp:1314 CPythonApplication::SetGlobalCenterPosition
func SetGlobalCenterPosition(x: int, y: int) -> void:
	var bg := CPythonBackground.Instance()
	var local := bg.GlobalPositionToLocalPosition(x, y) if bg != null else Vector2i(x, y)
	var fz := bg.GetHeight(float(local.x), float(local.y)) if bg != null else 0.0
	SetCenterPosition(float(local.x), float(local.y), fz)


# PythonApplication.cpp:332 CPythonApplication::UpdateGame
func UpdateGame() -> void:
	var ptMouse := Vector2i(m_kCursorPos.x, m_kCursorPos.y)
	var fAspect := m_kWndMgr.GetAspect() if m_kWndMgr != null else 4.0 / 3.0
	var fFOV := m_pySystem.GetFOVLevel() if m_pySystem != null else 30.0
	if m_pyGraphic != null:
		m_pyGraphic.SetPerspective(fFOV, fAspect, 100.0, 25600.0)
	CPythonCharacterManager.Instance().Update()
	CFlyingManager.Instance().Update(m_fGlobalElapsedTime if m_fGlobalElapsedTime > 0.0 else 0.016)
	CPythonItem.Instance().Update(ptMouse)
	CPythonPlayer.Instance().Update()
	var kPPosMainActor: Vector3 = CPythonPlayer.Instance().GetMainCharacterPosition()
	# PythonApplication.cpp:362 Update background in pixel space (+y), then store D3D render-space center (-y).
	if CPythonBackground._instance != null and CPythonBackground._instance.IsMapReady():
		CPythonBackground._instance.Update(kPPosMainActor.x, kPPosMainActor.y, kPPosMainActor.z)
	SetCenterPosition(kPPosMainActor.x, kPPosMainActor.y, kPPosMainActor.z)


# PythonApplication.cpp:167-231 CPythonApplication::RenderGame
func RenderGame() -> void:
	var fAspect := m_kWndMgr.GetAspect() if m_kWndMgr != null else 4.0 / 3.0
	var bg := CPythonBackground.Instance()
	var fFarClip := bg.GetFarClip() if bg != null else 25600.0
	var fFOV := m_pySystem.GetFOVLevel() if m_pySystem != null else 30.0
	if m_pyGraphic != null:
		m_pyGraphic.SetPerspective(fFOV, fAspect, 100.0, fFarClip)
	CPythonCharacterManager.Instance().Deform()
	if bg != null:
		bg.RenderCharacterShadowToTexture()
	if m_pyGraphic != null:
		m_pyGraphic.SetGameRenderState()
		m_pyGraphic.PushState()
		var pos := m_kWndMgr.GetMousePosition() if m_kWndMgr != null else [0, 0]
		m_pyGraphic.SetCursorPosition(int(pos[0]), int(pos[1]))
	CPythonCharacterManager.Instance().Render()
	if CEffectManager._instance != null:
		CEffectManager._instance.Render()
	CPythonItem.Instance().Render()
	CFlyingManager.Instance().Render()

# PythonApplication.cpp:921 LoadLocaleData (NEW_LOCALE release build)
static func LoadLocaleData(localePath: String) -> bool:
	var loc := LocaleService.LocaleService_GetLocaleName()
	var szInsultList := "locale/insult/%s.txt" % loc
	var szItemDesc := "locale/item_desc/%s" % loc
	var szItemProto := "locale/item_proto/%s" % loc
	var szSkillDescFileName := "locale/skilldesc/%s.txt" % loc
	var szItemStackAttrPath := "locale/common/item_stack_attribute.txt"
	var szSkillTableFileName := "locale/common/SkillTable.txt"
	var szShiningTable := "locale/common/shiningtable.txt"
	var szItemList := "locale/common/item_list.txt"
	var szAuraScale := "locale/common/aura_scale.txt"
	var szDecorationPath := "locale/common/shop_deco.txt"
	var szItemScale := "locale/common/item_scale.txt"
	# Fallback to localePath if explicit non-NEW_LOCALE path given and NEW_LOCALE file absent.
	var tree := Engine.get_main_loop() as SceneTree
	var vfs: Object = tree.root.get_node_or_null("VFS") if tree != null and tree.root != null else null
	if vfs != null and not localePath.is_empty() and not vfs.call("file_exists", szItemProto):
		szItemProto = "%s/item_proto" % localePath
		szItemDesc = "%s/itemdesc.txt" % localePath
		szSkillDescFileName = "%s/SkillDesc.txt" % localePath
		szInsultList = "%s/insult.txt" % localePath

	var rkItemMgr := CItemManager.Instance()
	var rkSkillMgr := CPythonSkill.Instance()
	var rkNetStream := CPythonNetworkStream.Instance()
	var rkPrivateShop := CPythonPrivateShop.Instance()

	rkItemMgr.Destroy()
	rkSkillMgr.Destroy()

	if not rkItemMgr.LoadAuraScale(szAuraScale):
		push_warning("LoadLocaleData - LoadAuraScale(%s) Error" % szAuraScale)
	if not rkItemMgr.LoadItemList(szItemList):
		push_warning("LoadLocaleData - LoadItemList(%s) Error" % szItemList)
	if not rkItemMgr.LoadItemTable(szItemProto):
		push_error("LoadLocaleData - LoadItemProto(%s) Error" % szItemProto)
		return false
	rkItemMgr.LoadShiningTable(szShiningTable)
	rkItemMgr.LoadItemDesc(szItemDesc)
	if not rkSkillMgr.RegisterSkillDesc(szSkillDescFileName):
		push_error("LoadLocaleData - RegisterSkillDesc(%s) Error" % szSkillDescFileName)
		return false
	if not rkSkillMgr.RegisterSkillTable(szSkillTableFileName):
		push_error("LoadLocaleData - RegisterSkillTable(%s) Error" % szSkillTableFileName)
		return false
	rkNetStream.LoadInsultList(szInsultList)
	rkItemMgr.LoadItemStackAttrFile(szItemStackAttrPath)
	if not rkPrivateShop.LoadDecoration(szDecorationPath):
		push_error("LoadLocaleData - LoadDecoration(%s) Error" % szDecorationPath)
		return false
	rkItemMgr.LoadItemScale(szItemScale)
	return true


# --- WebPage (PythonApplicationWebPage.cpp) -----------------------------------------------------


# PythonApplicationWebPage.cpp:5 CPythonApplication::IsWebPageMode
func IsWebPageMode() -> bool:
	return m_bWebPageVisible


# PythonApplicationWebPage.cpp:10 CPythonApplication::ShowWebPage
func ShowWebPage(c_szURL: String, c_rcWebPage: Array) -> void:
	if c_rcWebPage.size() >= 4:
		var l := int(c_rcWebPage[0])
		var t := int(c_rcWebPage[1])
		var r := int(c_rcWebPage[2])
		var b := int(c_rcWebPage[3])
		m_rcWebPage = Rect2i(l, t, r - l, b - t)
	m_strWebPageURL = c_szURL
	m_bWebPageVisible = true
	SetCursorMode(CURSOR_MODE_HARDWARE)


# PythonApplicationWebPage.cpp:24 CPythonApplication::MoveWebPage
func MoveWebPage(c_rcWebPage: Array) -> void:
	if not m_bWebPageVisible:
		return
	if c_rcWebPage.size() >= 4:
		var l := int(c_rcWebPage[0])
		var t := int(c_rcWebPage[1])
		var r := int(c_rcWebPage[2])
		var b := int(c_rcWebPage[3])
		m_rcWebPage = Rect2i(l, t, r - l, b - t)


# PythonApplicationWebPage.cpp:35 CPythonApplication::HideWebPage
func HideWebPage() -> void:
	if not m_bWebPageVisible:
		return
	m_bWebPageVisible = false
	if m_pySystem != null and m_pySystem.IsSoftwareCursor():
		SetCursorMode(CURSOR_MODE_SOFTWARE)
	else:
		SetCursorMode(CURSOR_MODE_HARDWARE)

# PythonApplication.cpp:104 CPythonApplication::GetMousePosition -> GetCursorPos in the client
# area, as [x, y].
func GetMousePosition() -> Array:
	return [m_kCursorPos.x, m_kCursorPos.y]


# --- camera (PythonApplicationCamera.cpp) -----------------------------------------------------
# CCameraManager (EterLib/Camera.cpp) is the 3D engine port's (G6). Until it exists there is no
# current camera, and these functions take the original's branch for that case.


## Registers the active 3D camera (Metin2Camera / CCamera bridge) with CPythonApplication.
func RegisterCamera(pCamera: Object) -> void:
	m_pActiveCamera = pCamera


func UnregisterCamera(pCamera: Object = null) -> void:
	if pCamera == null or m_pActiveCamera == pCamera:
		m_pActiveCamera = null


# CCameraManager::Instance().GetCurrentCamera()
func _GetCurrentCamera() -> Object:
	if m_pActiveCamera != null and is_instance_valid(m_pActiveCamera):
		return m_pActiveCamera
	m_pActiveCamera = null
	return null


# CPythonBackground::Instance().IsMapReady()
func _IsMapReady() -> bool:
	return bool(CPythonNetworkStream._CallInstance("CPythonBackground", "IsMapReady", [], false))


# PythonApplicationCamera.cpp:5 CPythonApplication::BlendValueByLinear
static func _BlendValueByLinear(fElapsedTime: float, fDuration: float, fBeginValue: float, fEndValue: float) -> float:
	if fElapsedTime >= fDuration or fDuration <= 0.0:
		return fEndValue
	return (fEndValue - fBeginValue) * (fElapsedTime / fDuration) + fBeginValue


# PythonApplicationCamera.cpp:15 CPythonApplication::__UpdateCamera
func __UpdateCamera() -> void:
	if m_iCameraMode == CAMERA_MODE_BLEND:
		var fCurTime := CTimer.Instance().GetCurrentSecond()
		var fElapsedTime := fCurTime - m_fBlendCameraStartTime
		var cx := _BlendValueByLinear(fElapsedTime, m_fBlendCameraBlendTime,
			m_kEventCameraSetting.v3CenterPosition.x, m_kEndBlendCameraSetting.v3CenterPosition.x)
		var cy := _BlendValueByLinear(fElapsedTime, m_fBlendCameraBlendTime,
			m_kEventCameraSetting.v3CenterPosition.y, m_kEndBlendCameraSetting.v3CenterPosition.y)
		var cz := _BlendValueByLinear(fElapsedTime, m_fBlendCameraBlendTime,
			m_kEventCameraSetting.v3CenterPosition.z, m_kEndBlendCameraSetting.v3CenterPosition.z)
		m_v3CenterPosition = Vector3(cx, cy, cz)
		m_fCameraDistance = _BlendValueByLinear(fElapsedTime, m_fBlendCameraBlendTime,
			m_kEventCameraSetting.fZoom, m_kEndBlendCameraSetting.fZoom)
		m_fCameraPitch = _BlendValueByLinear(fElapsedTime, m_fBlendCameraBlendTime,
			m_kEventCameraSetting.fPitch, m_kEndBlendCameraSetting.fPitch)
		m_fCameraRotation = _BlendValueByLinear(fElapsedTime, m_fBlendCameraBlendTime,
			m_kEventCameraSetting.fRotation, m_kEndBlendCameraSetting.fRotation)
		m_kCmrPos.m_fUpDir = _BlendValueByLinear(fElapsedTime, m_fBlendCameraBlendTime,
			m_kEventCameraSetting.kCmrPos.m_fUpDir, m_kEndBlendCameraSetting.kCmrPos.m_fUpDir)
		m_kCmrPos.m_fViewDir = _BlendValueByLinear(fElapsedTime, m_fBlendCameraBlendTime,
			m_kEventCameraSetting.kCmrPos.m_fViewDir, m_kEndBlendCameraSetting.kCmrPos.m_fViewDir)
		m_kCmrPos.m_fCrossDir = _BlendValueByLinear(fElapsedTime, m_fBlendCameraBlendTime,
			m_kEventCameraSetting.kCmrPos.m_fCrossDir, m_kEndBlendCameraSetting.kCmrPos.m_fCrossDir)
		var pBlendCam := _GetCurrentCamera()
		if pBlendCam != null:
			var was_locked: bool = bool(pBlendCam.call("IsLock")) if pBlendCam.has_method("IsLock") else false
			if was_locked and pBlendCam.has_method("Unlock"):
				pBlendCam.call("Unlock")
			if pBlendCam.has_method("SetCenterPositionMetin2"):
				pBlendCam.call("SetCenterPositionMetin2", m_v3CenterPosition)
			if pBlendCam.has_method("SetCameraState"):
				pBlendCam.call("SetCameraState", m_fCameraDistance, m_fCameraPitch, m_fCameraRotation, m_fCameraTargetHeight)
			if was_locked and pBlendCam.has_method("Lock"):
				pBlendCam.call("Lock")
		return
	elif m_iCameraMode == CAMERA_MODE_STAND:
		var pStandCam := _GetCurrentCamera()
		if pStandCam != null:
			if pStandCam.has_method("SetCenterPositionMetin2"):
				pStandCam.call("SetCenterPositionMetin2", m_kEventCameraSetting.v3CenterPosition)
			if pStandCam.has_method("SetCameraState"):
				pStandCam.call("SetCameraState", m_fCameraDistance, m_fCameraPitch, m_fCameraRotation, m_fCameraTargetHeight)
		return
	elif m_iCameraMode == CAMERA_MODE_NORMAL:
		var moved := false
		if m_fRotationSpeed != 0.0:
			m_fCameraRotation += m_fRotationSpeed
			moved = true
		if m_fPitchSpeed != 0.0:
			m_fCameraPitch += m_fPitchSpeed
			moved = true
		if m_fZoomSpeed != 0.0:
			m_fCameraDistance = clampf(m_fCameraDistance * m_fZoomSpeed, 100.0, ms_fCameraMaxDistance)
			moved = true
		m_kCmrPos.m_fViewDir += m_kCmrSpd.m_fViewDir
		m_kCmrPos.m_fCrossDir += m_kCmrSpd.m_fCrossDir
		m_kCmrPos.m_fUpDir += m_kCmrSpd.m_fUpDir
		var pMainCamera := _GetCurrentCamera()
		if pMainCamera != null:
			if pMainCamera.has_method("SetCenterPositionMetin2"):
				pMainCamera.call("SetCenterPositionMetin2", m_v3CenterPosition)
			if moved and pMainCamera.has_method("SetCameraState"):
				pMainCamera.call("SetCameraState", m_fCameraDistance, m_fCameraPitch, m_fCameraRotation, m_fCameraTargetHeight)
			if pMainCamera.has_method("IsDraging") and bool(pMainCamera.call("IsDraging")):
				SkipRenderBuffering(3000)

# PythonApplicationCamera.cpp:100-122
func SetViewDirCameraSpeed(fSpeed: float) -> void:
	if IsLockCurrentCamera():
		return
	m_kCmrSpd.m_fViewDir = fSpeed


func SetCrossDirCameraSpeed(fSpeed: float) -> void:
	if IsLockCurrentCamera():
		return
	m_kCmrSpd.m_fCrossDir = fSpeed


func SetUpDirCameraSpeed(fSpeed: float) -> void:
	if IsLockCurrentCamera():
		return
	m_kCmrSpd.m_fUpDir = fSpeed


# PythonApplicationCamera.cpp:124 CPythonApplication::SetCamera
func SetCamera(Distance: float, Pitch: float, Rotation: float, fDestinationHeight: float) -> void:
	if IsLockCurrentCamera():
		return
	m_fCameraDistance = Distance
	m_fCameraPitch = Pitch
	m_fCameraRotation = Rotation
	m_fCameraTargetHeight = fDestinationHeight
	var pCurrentCamera := _GetCurrentCamera()
	if pCurrentCamera == null:
		return
	if pCurrentCamera.has_method("SetCameraState"):
		pCurrentCamera.call("SetCameraState", Distance, Pitch, Rotation, fDestinationHeight)
	elif pCurrentCamera.has_method("SetTargetHeight"):
		pCurrentCamera.call("SetTargetHeight", fDestinationHeight)

# PythonApplicationCamera.cpp:141 CPythonApplication::GetCamera -> [Distance, Pitch, Rotation, DestinationHeight]
func GetCamera() -> Array:
	# Defect: PythonApplicationCamera.cpp:144 dereferenced GetCurrentCamera() without null check.
	var pCurrentCamera := _GetCurrentCamera()
	if pCurrentCamera != null:
		return [
			float(pCurrentCamera.call("GetDistance")),
			float(pCurrentCamera.call("GetPitch")),
			float(pCurrentCamera.call("GetRoll")),
			float(pCurrentCamera.call("GetTarget").z),
		]
	return [m_fCameraDistance, m_fCameraPitch, m_fCameraRotation, m_fCameraTargetHeight]


# PythonApplicationCamera.cpp:150 CPythonApplication::RotateCamera
func RotateCamera(iDirection: int) -> void:
	if IsLockCurrentCamera():
		return
	m_fRotationSpeed = m_fCameraRotateSpeed * float(iDirection)


# PythonApplicationCamera.cpp:159 CPythonApplication::PitchCamera
func PitchCamera(iDirection: int) -> void:
	if IsLockCurrentCamera():
		return
	m_fPitchSpeed = m_fCameraPitchSpeed * float(iDirection)


# PythonApplicationCamera.cpp:168 CPythonApplication::ZoomCamera
func ZoomCamera(iDirection: int) -> void:
	if IsLockCurrentCamera():
		return
	m_fZoomSpeed = 1.0 + m_fCameraZoomSpeed * float(iDirection)


# PythonApplicationCamera.cpp:177 CPythonApplication::MovieRotateCamera
func MovieRotateCamera(iDirection: int) -> void:
	if IsLockCurrentCamera():
		return
	var fDegree := m_fCameraRotateSpeed * float(iDirection)
	if m_isSpecialCameraMode and Input.is_key_pressed(KEY_SCROLLLOCK):
		SetCrossDirCameraSpeed(-fDegree * 6.0)
		return
	m_fRotationSpeed = fDegree


# PythonApplicationCamera.cpp:194 CPythonApplication::MoviePitchCamera
func MoviePitchCamera(iDirection: int) -> void:
	if IsLockCurrentCamera():
		return
	var fDegree := m_fCameraPitchSpeed * float(iDirection)
	if m_isSpecialCameraMode and Input.is_key_pressed(KEY_SCROLLLOCK):
		SetViewDirCameraSpeed(-fDegree * 6.0)
		return
	m_fPitchSpeed = fDegree


# PythonApplicationCamera.cpp:211 CPythonApplication::MovieZoomCamera
func MovieZoomCamera(iDirection: int) -> void:
	if IsLockCurrentCamera():
		return
	var fRatio := 1.0 + m_fCameraZoomSpeed * float(iDirection)
	if m_isSpecialCameraMode and Input.is_key_pressed(KEY_SCROLLLOCK):
		SetUpDirCameraSpeed((1.0 - fRatio) * 200.0)
		return
	m_fZoomSpeed = fRatio


# PythonApplicationCamera.cpp:228 CPythonApplication::MovieResetCamera
func MovieResetCamera() -> void:
	if IsLockCurrentCamera():
		return
	if m_isSpecialCameraMode:
		SetCrossDirCameraSpeed(0.0)
		SetViewDirCameraSpeed(0.0)
		SetUpDirCameraSpeed(0.0)
		m_kCmrPos.m_fViewDir = 0.0
		m_kCmrPos.m_fCrossDir = 0.0
		m_kCmrPos.m_fUpDir = 0.0


# PythonApplicationCamera.cpp:245 CPythonApplication::GetRotation
func GetRotation() -> float:
	# Defect: PythonApplicationCamera.cpp:247 dereferenced GetCurrentCamera() without null check.
	var pCurrentCamera := _GetCurrentCamera()
	if pCurrentCamera != null:
		return float(pCurrentCamera.call("GetRoll"))
	return m_fCameraRotation


# PythonApplicationCamera.cpp:250 CPythonApplication::GetPitch
func GetPitch() -> float:
	# Defect: PythonApplicationCamera.cpp:252 dereferenced GetCurrentCamera() without null check.
	var pCurrentCamera := _GetCurrentCamera()
	if pCurrentCamera != null:
		return float(pCurrentCamera.call("GetPitch"))
	return m_fCameraPitch


# PythonApplicationCamera.cpp:255 CPythonApplication::IsLockCurrentCamera
func IsLockCurrentCamera() -> bool:
	var pCamera := _GetCurrentCamera()
	if pCamera != null:
		return bool(pCamera.call("IsLock"))
	return m_bCameraLocked


# PythonApplication.cpp:1393 CPythonApplication::EnableSpecialCameraMode
func EnableSpecialCameraMode() -> void:
	m_isSpecialCameraMode = true


# PythonApplication.cpp:1398 CPythonApplication::SetCameraSpeed
func SetCameraSpeed(iPercentage: int) -> void:
	m_fCameraRotateSpeed = 1.5 * float(iPercentage) / 100.0
	m_fCameraPitchSpeed = 1.5 * float(iPercentage) / 100.0
	m_fCameraZoomSpeed = 0.05 * float(iPercentage) / 100.0
	m_fCameraResistance = float(iPercentage) / 100.0
	var pCamera := _GetCurrentCamera()
	if pCamera != null:
		pCamera.call("SetResistance", m_fCameraResistance)


# PythonApplicationCamera.cpp:264 CPythonApplication::SetEventCamera
func SetEventCamera(c_rCameraSetting: SCameraSetting) -> void:
	if m_iCurrentCameraNum == 0:
		m_DefaultCameraSetting = GetCameraSetting()
	m_iCurrentCameraNum = EVENT_CAMERA_NUMBER
	SetCameraSetting(c_rCameraSetting)
	m_kEventCameraSetting = c_rCameraSetting.Duplicate()
	m_iCameraMode = CAMERA_MODE_STAND


# PythonApplicationCamera.cpp:283 CPythonApplication::BlendEventCamera
func BlendEventCamera(c_rCameraSetting: SCameraSetting, fBlendTime: float) -> void:
	m_iCameraMode = CAMERA_MODE_BLEND
	m_fBlendCameraStartTime = CTimer.Instance().GetCurrentSecond()
	m_fBlendCameraBlendTime = fBlendTime
	m_kEndBlendCameraSetting = c_rCameraSetting.Duplicate()
	m_bCameraLocked = true
	var pCamera := _GetCurrentCamera()
	if pCamera != null:
		pCamera.call("Lock")


# PythonApplicationCamera.cpp:295 CPythonApplication::SetDefaultCamera
func SetDefaultCamera() -> void:
	m_iCameraMode = CAMERA_MODE_NORMAL
	m_fBlendCameraStartTime = 0.0
	m_fBlendCameraBlendTime = 0.0
	m_bCameraLocked = false
	var pCamera := _GetCurrentCamera()
	if pCamera != null:
		pCamera.call("Unlock")
	if m_iCurrentCameraNum != 0:
		m_iCurrentCameraNum = 0
		SetCameraSetting(m_DefaultCameraSetting)


# PythonApplicationCamera.cpp:314 CPythonApplication::SetCameraSetting
func SetCameraSetting(c_rCameraSetting: SCameraSetting) -> void:
	m_v3CenterPosition = c_rCameraSetting.v3CenterPosition
	m_fCameraDistance = c_rCameraSetting.fZoom
	m_fCameraPitch = c_rCameraSetting.fPitch
	m_fCameraRotation = c_rCameraSetting.fRotation
	m_kCmrPos.m_fUpDir = 0.0
	m_kCmrPos.m_fViewDir = 0.0
	m_kCmrPos.m_fCrossDir = 0.0
	m_kCmrSpd.m_fUpDir = 0.0
	m_kCmrSpd.m_fViewDir = 0.0
	m_kCmrSpd.m_fCrossDir = 0.0
	m_fZoomSpeed = 0.0
	m_fPitchSpeed = 0.0
	m_fRotationSpeed = 0.0
	var pCurrentCamera := _GetCurrentCamera()
	if pCurrentCamera != null:
		if pCurrentCamera.has_method("SetCenterPositionMetin2"):
			pCurrentCamera.call("SetCenterPositionMetin2", m_v3CenterPosition)
		if pCurrentCamera.has_method("SetCameraState"):
			pCurrentCamera.call("SetCameraState", m_fCameraDistance, m_fCameraPitch, m_fCameraRotation, m_fCameraTargetHeight)

# PythonApplicationCamera.cpp:345 CPythonApplication::GetCameraSetting
func GetCameraSetting() -> SCameraSetting:
	var s := SCameraSetting.new()
	s.v3CenterPosition = m_v3CenterPosition
	s.kCmrPos = m_kCmrPos.Duplicate()
	s.v3CenterPosition.z += m_fCameraTargetHeight
	var cam := GetCamera()
	s.fZoom = float(cam[0])
	s.fPitch = float(cam[1])
	s.fRotation = float(cam[2])
	return s


# PythonApplicationCamera.cpp:357 CPythonApplication::SaveCameraSetting
func SaveCameraSetting(c_szFileName: String) -> void:
	var cs := GetCameraSetting()
	var dir_path := c_szFileName.get_base_dir()
	if not dir_path.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))
	var f := FileAccess.open(c_szFileName, FileAccess.WRITE)
	# Defect: PythonApplicationCamera.cpp:363 did not check fopen() for null before writing/closing.
	if f == null:
		return
	var out := ""
	out += "CenterPos %f %f %f\n" % [cs.v3CenterPosition.x, cs.v3CenterPosition.y, cs.v3CenterPosition.z]
	out += "CameraSetting %f %f %f\n" % [cs.fZoom, cs.fPitch, cs.fRotation]
	out += "CmrPos %f %f %f\n" % [cs.kCmrPos.m_fUpDir, cs.kCmrPos.m_fViewDir, cs.kCmrPos.m_fCrossDir]
	out += "Line \"x;%d|y;%d|z;%d|distance;%d|pitch;%d|rot;%d|up;%d|view;%d|cross;%d\"\n" % [
		int(cs.v3CenterPosition.x), int(cs.v3CenterPosition.y), int(cs.v3CenterPosition.z),
		int(cs.fZoom), int(cs.fPitch), int(cs.fRotation),
		int(cs.kCmrPos.m_fUpDir), int(cs.kCmrPos.m_fViewDir), int(cs.kCmrPos.m_fCrossDir),
	]
	f.store_string(out)
	f.close()


# PythonApplicationCamera.cpp:382 CPythonApplication::LoadCameraSetting
func LoadCameraSetting(c_szFileName: String) -> bool:
	var text := ""
	if FileAccess.file_exists(c_szFileName):
		text = FileAccess.get_file_as_string(c_szFileName)
	else:
		var tree := Engine.get_main_loop() as SceneTree
		var vfs: Object = tree.root.get_node_or_null("VFS") if tree != null and tree.root != null else null
		if vfs != null and vfs.call("file_exists", c_szFileName):
			text = String(vfs.call("read_text", c_szFileName))
		else:
			return false
	var has_center := false
	var has_setting := false
	var has_cmrpos := false
	var cs := SCameraSetting.new()
	for raw_line in text.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty():
			continue
		var parts := line.replace("\t", " ").split(" ", false)
		if parts.size() < 4:
			continue
		var key := parts[0].to_lower()
		if key == "centerpos":
			cs.v3CenterPosition = Vector3(float(parts[1]), float(parts[2]), float(parts[3]))
			has_center = true
		elif key == "camerasetting":
			cs.fZoom = float(parts[1])
			cs.fPitch = float(parts[2])
			cs.fRotation = float(parts[3])
			has_setting = true
		elif key == "cmrpos":
			cs.kCmrPos.m_fUpDir = float(parts[1])
			cs.kCmrPos.m_fViewDir = float(parts[2])
			cs.kCmrPos.m_fCrossDir = float(parts[3])
			has_cmrpos = true
	if has_center and has_setting and has_cmrpos:
		SetEventCamera(cs)
		return true
	return false
# PythonApplicationEvent.cpp:5 CPythonApplication::OnCameraUpdate
func OnCameraUpdate() -> void:
	if _IsMapReady():
		var pkCameraMgr := _GetCurrentCamera()
		if pkCameraMgr != null:
			pkCameraMgr.call("Update")


# --- events (PythonApplicationEvent.cpp) --------------------------------------------------------


# PythonApplicationEvent.cpp:15 CPythonApplication::OnUIUpdate
func OnUIUpdate() -> void:
	var rkUIMgr := CWindowManager.Instance()
	rkUIMgr.Update()


# PythonApplicationEvent.cpp:21 CPythonApplication::OnUIRender
func OnUIRender() -> void:
	var rkUIMgr := CWindowManager.Instance()
	rkUIMgr.Render()


# PythonApplicationEvent.cpp:27 CPythonApplication::OnSizeChange
func OnSizeChange(_width: int, _height: int) -> void:
	pass


# PythonApplicationEvent.cpp:31 CPythonApplication::OnMouseMiddleButtonDown (the window
# procedure calls the window manager directly; WM_ACTIVATEAPP calls the button-up).
func OnMouseMiddleButtonDown(x: int, y: int) -> void:
	var pkCmrCur := _GetCurrentCamera()
	if pkCmrCur != null:
		pkCmrCur.call("BeginDrag", x, y)

	if not _IsMapReady():
		return

	SetCursorNum(CAMERA_ROTATE)
	if CURSOR_MODE_HARDWARE == GetCursorMode():
		SetCursorVisible(false, true)


# PythonApplicationEvent.cpp:46 CPythonApplication::OnMouseMiddleButtonUp
func OnMouseMiddleButtonUp(_x: int, _y: int) -> void:
	var pkCmrCur := _GetCurrentCamera()
	if pkCmrCur != null:
		pkCmrCur.call("EndDrag")

	if not _IsMapReady():
		return

	SetCursorNum(NORMAL)
	if CURSOR_MODE_HARDWARE == GetCursorMode():
		SetCursorVisible(true)


# PythonApplicationEvent.cpp:61 CPythonApplication::OnMouseWheel (__BL_MOUSE_WHEEL_TOP_WINDOW__)
func OnMouseWheel(nLen: int) -> void:
	var bUIWheel := false

	if nLen > 0:
		bUIWheel = CWindowManager.Instance().OnMouseWheelButtonUp()
	else:
		bUIWheel = CWindowManager.Instance().OnMouseWheelButtonDown()

	if not bUIWheel:
		var pkCmrCur := _GetCurrentCamera()
		if pkCmrCur != null:
			pkCmrCur.call("Wheel", nLen)


# PythonApplicationEvent.cpp:85 CPythonApplication::OnMouseMove. The camera drag needs a
# current camera and a ready map.
func OnMouseMove(x: int, y: int) -> void:
	var rkWndMgr := CWindowManager.Instance()
	# GetClientRect: the back buffer the window shows.
	rkWndMgr.SetResolution(m_dwWidth, m_dwHeight)

	rkWndMgr.RunMouseMove(x, y)


# PythonApplicationEvent.cpp:110 CPythonApplication::OnMouseLeftButtonDown
func OnMouseLeftButtonDown(x: int, y: int) -> void:
	CWindowManager.Instance().RunMouseLeftButtonDown(x, y)


# PythonApplicationEvent.cpp:116 CPythonApplication::OnMouseLeftButtonUp
func OnMouseLeftButtonUp(x: int, y: int) -> void:
	CWindowManager.Instance().RunMouseLeftButtonUp(x, y)


# PythonApplicationEvent.cpp:122 CPythonApplication::OnMouseLeftButtonDoubleClick
# (__BL_MOUSE_WHEEL_TOP_WINDOW__: no button-down first)
func OnMouseLeftButtonDoubleClick(x: int, y: int) -> void:
	CWindowManager.Instance().RunMouseLeftButtonDoubleClick(x, y)


# PythonApplicationEvent.cpp:131 CPythonApplication::OnMouseRightButtonDown
func OnMouseRightButtonDown(x: int, y: int) -> void:
	CWindowManager.Instance().RunMouseRightButtonDown(x, y)


# PythonApplicationEvent.cpp:137 CPythonApplication::OnMouseRightButtonUp
func OnMouseRightButtonUp(x: int, y: int) -> void:
	CWindowManager.Instance().RunMouseRightButtonUp(x, y)


# PythonApplicationEvent.cpp:143 CPythonApplication::OnKeyDown
func OnKeyDown(iIndex: int) -> void:
	var rkWndMgr := CWindowManager.Instance()

	if DIK_ESCAPE == iIndex:
		rkWndMgr.RunPressEscapeKey()

	rkWndMgr.RunKeyDown(iIndex)


# PythonApplicationEvent.cpp:155 CPythonApplication::OnKeyUp
func OnKeyUp(iIndex: int) -> void:
	CWindowManager.Instance().RunKeyUp(iIndex)


# PythonApplicationEvent.cpp:161 CPythonApplication::RunIMEUpdate
func RunIMEUpdate() -> void:
	CWindowManager.Instance().RunIMEUpdate()


# PythonApplicationEvent.cpp:166 CPythonApplication::RunIMETabEvent
func RunIMETabEvent() -> void:
	CWindowManager.Instance().RunIMETabEvent()


# PythonApplicationEvent.cpp:171 CPythonApplication::RunIMEReturnEvent
func RunIMEReturnEvent() -> void:
	CWindowManager.Instance().RunIMEReturnEvent()


# PythonApplicationEvent.cpp:176 CPythonApplication::OnIMEKeyDown
func OnIMEKeyDown(iIndex: int) -> void:
	CWindowManager.Instance().RunIMEKeyDown(iIndex)


# PythonApplicationEvent.cpp:183 CPythonApplication::RunIMEChangeCodePage
func RunIMEChangeCodePage() -> void:
	CWindowManager.Instance().RunChangeCodePage()


# PythonApplicationEvent.cpp:188 CPythonApplication::RunIMEOpenCandidateListEvent
func RunIMEOpenCandidateListEvent() -> void:
	CWindowManager.Instance().RunOpenCandidate()


# PythonApplicationEvent.cpp:193 CPythonApplication::RunIMECloseCandidateListEvent
func RunIMECloseCandidateListEvent() -> void:
	CWindowManager.Instance().RunCloseCandidate()


# PythonApplicationEvent.cpp:198 CPythonApplication::RunIMEOpenReadingWndEvent
func RunIMEOpenReadingWndEvent() -> void:
	CWindowManager.Instance().RunOpenReading()


# PythonApplicationEvent.cpp:203 CPythonApplication::RunIMECloseReadingWndEvent
func RunIMECloseReadingWndEvent() -> void:
	CWindowManager.Instance().RunCloseReading()


# PythonApplicationEvent.cpp:210 CPythonApplication::RunPressExitKey
func RunPressExitKey() -> void:
	CWindowManager.Instance().RunPressExitKey()


# PythonApplicationEvent.cpp:217 CPythonApplication::OnMouseUpdate (release build: no handler
# check)
func OnMouseUpdate() -> void:
	var kPos: Array = CWindowManager.Instance().GetMousePosition()
	CWindow.CallHandler(m_poMouseHandler, "Update", [int(kPos[0]), int(kPos[1])])


# PythonApplicationEvent.cpp:233 CPythonApplication::OnMouseRender
func OnMouseRender() -> void:
	CWindow.CallHandler(m_poMouseHandler, "Render", [])


# --- the keyboard (EterLib/Input.cpp CInputKeyboard) --------------------------------------------


# Input.cpp:44 CInputKeyboard::ResetKeyboard
func ResetKeyboard() -> void:
	ms_diks.resize(256)
	ms_diks.fill(0)
	ms_bPressedKey.resize(256)
	ms_bPressedKey.fill(0)


# Input.cpp:50 CInputKeyboard::InitializeKeyboard: the device is the window's key events.
func InitializeKeyboard() -> bool:
	if ms_lpKeyboard:
		return true
	ms_lpKeyboard = true
	return true


# Input.cpp:84 CInputKeyboard::UpdateKeyboard: the device state against the pressed state.
func UpdateKeyboard() -> void:
	if not ms_lpKeyboard:
		return

	for i in 256:
		if ms_diks[i] & 0x80:
			if not IsPressed(i):
				KeyDown(i)
		elif IsPressed(i):
			KeyUp(i)


# Input.cpp:105 CInputKeyboard::KeyDown
func KeyDown(iIndex: int) -> void:
	ms_bPressedKey[iIndex] = 1
	OnKeyDown(iIndex)


# Input.cpp:111 CInputKeyboard::KeyUp
func KeyUp(iIndex: int) -> void:
	ms_bPressedKey[iIndex] = 0
	OnKeyUp(iIndex)


# Input.cpp:117 CInputKeyboard::IsPressed
func IsPressed(iIndex: int) -> bool:
	if iIndex < 0 or iIndex >= 256:
		return false
	return ms_bPressedKey[iIndex] != 0


# --- the cursor (PythonApplicationCursor.cpp) ---------------------------------------------------


# PythonApplicationCursor.cpp:5 CPythonApplication::CreateCursors. The cursors are the
# executable's resources (UserInterface.rc), which the frozen source does not carry; each shape
# keeps its resource ID, and the system arrow stands in for all of them.
func CreateCursors() -> bool:
	m_bCursorVisible = true
	m_bLiarCursorOn = false

	var ResourceID := [
		IDC_CURSOR_NORMAL,
		IDC_CURSOR_ATTACK,
		IDC_CURSOR_ATTACK,
		IDC_CURSOR_TALK,
		IDC_CURSOR_NO,
		IDC_CURSOR_PICK,

		IDC_CURSOR_DOOR,
		IDC_CURSOR_CHAIR,
		IDC_CURSOR_CHAIR, # Magic
		IDC_CURSOR_BUY, # Buy
		IDC_CURSOR_SELL, # Sell

		IDC_CURSOR_CAMERA_ROTATE, # Camera Rotate
		IDC_CURSOR_HSIZE, # Horizontal Size
		IDC_CURSOR_VSIZE, # Vertical Size
		IDC_CURSOR_HVSIZE, # Horizontal & Vertical Size
	]

	m_CursorHandleMap.clear()

	for i in CURSOR_COUNT:
		m_CursorHandleMap[i] = ResourceID[i]

	return true


# PythonApplicationCursor.cpp:50 CPythonApplication::DestroyCursors
func DestroyCursors() -> void:
	m_CursorHandleMap.clear()


# PythonApplicationCursor.cpp:61 CPythonApplication::SetCursorVisible. In hardware mode the
# system cursor is shown or hidden; ShowCursor's display counter is the mouse mode here.
func SetCursorVisible(bFlag: bool, bLiarCursorOn: bool = false) -> void:
	m_bCursorVisible = bFlag
	m_bLiarCursorOn = bLiarCursorOn

	if CURSOR_MODE_HARDWARE == m_iCursorMode:
		_ShowCursor(m_bCursorVisible)


# PythonApplicationCursor.cpp:86 CPythonApplication::GetCursorVisible
func GetCursorVisible() -> bool:
	return m_bCursorVisible


# PythonApplicationCursor.cpp:91 CPythonApplication::GetLiarCursorOn
func GetLiarCursorOn() -> bool:
	return m_bLiarCursorOn


# PythonApplicationCursor.cpp:96 CPythonApplication::GetCursorMode
func GetCursorMode() -> int:
	return m_iCursorMode


# PythonApplication.h:208 CPythonApplication::GetCursorNum
func GetCursorNum() -> int:
	return m_iCursorNum


# PythonApplicationCursor.cpp:101 CPythonApplication::__IsContinuousChangeTypeCursor
func __IsContinuousChangeTypeCursor(iCursorNum: int) -> bool:
	match iCursorNum:
		CURSOR_SHAPE_NORMAL, CURSOR_SHAPE_ATTACK, CURSOR_SHAPE_TARGET, CURSOR_SHAPE_MAGIC, \
				CURSOR_SHAPE_BUY, CURSOR_SHAPE_SELL:
			return true
	return false


# PythonApplicationCursor.cpp:118 CPythonApplication::SetCursorNum
func SetCursorNum(iCursorNum: int) -> bool:
	if CURSOR_SHAPE_NORMAL == iCursorNum:
		if not __IsContinuousChangeTypeCursor(m_iCursorNum):
			iCursorNum = m_iContinuousCursorNum
	else:
		if __IsContinuousChangeTypeCursor(m_iCursorNum):
			m_iContinuousCursorNum = m_iCursorNum

	if CURSOR_MODE_HARDWARE == m_iCursorMode:
		if not m_CursorHandleMap.has(iCursorNum):
			return false

		# SetCursor(hCursor): the system arrow (see CreateCursors).
		m_hCurrentCursor = int(m_CursorHandleMap[iCursorNum])

	m_iCursorNum = iCursorNum

	CWindow.CallHandler(m_poMouseHandler, "ChangeCursor", [m_iCursorNum])

	return true


# PythonApplicationCursor.cpp:150 CPythonApplication::SetCursorMode
func SetCursorMode(iMode: int) -> void:
	match iMode:
		CURSOR_MODE_HARDWARE:
			m_iCursorMode = CURSOR_MODE_HARDWARE
			_ShowCursor(true)
		CURSOR_MODE_SOFTWARE:
			m_iCursorMode = CURSOR_MODE_SOFTWARE
			_ShowCursor(false)


# ShowCursor(bShow) until the display counter crosses 0: the system cursor's visibility.
func _ShowCursor(bShow: bool) -> void:
	if _IsHeadless():
		return
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if bShow else Input.MOUSE_MODE_HIDDEN


# --- the window procedure (PythonApplicationProcedure.cpp) --------------------------------------


# PythonApplicationProcedure.cpp:10 CPythonApplication::SafeSetCapture
func SafeSetCapture() -> void:
	gs_nMouseCaptureRef += 1


# PythonApplicationProcedure.cpp:16 CPythonApplication::SafeReleaseCapture
func SafeReleaseCapture() -> void:
	gs_nMouseCaptureRef -= 1


# GetCapture() == hWnd: the button-downs the window saw outnumber the button-ups.
func _HasCapture() -> bool:
	return gs_nMouseCaptureRef > 0


# PythonApplicationProcedure.cpp:49 CPythonApplication::WindowProcedure, for the window's input
# events. The positions are the client area's (LOWORD/HIWORD of lParam).
func WindowProcedure(event: InputEvent) -> void:
	if event is InputEventMouse:
		var kPos: Vector2 = (event as InputEventMouse).position
		m_kCursorPos = Vector2i(int(kPos.x), int(kPos.y))
	if event is InputEventMouseButton:
		var e := event as InputEventMouseButton
		var x := m_kCursorPos.x
		var y := m_kCursorPos.y
		match e.button_index:
			MOUSE_BUTTON_LEFT:
				if e.pressed:
					# WM_LBUTTONDOWN
					SafeSetCapture()

					if (CTimer.ELTimer_GetMSec() - m_dwLButtonDownTime < c_DoubleClickTime
							and absi(x - s_xDownPosition) < c_DoubleClickBox
							and absi(y - s_yDownPosition) < c_DoubleClickBox):
						m_dwLButtonDownTime = 0

						OnMouseLeftButtonDoubleClick(x, y)
					else:
						m_dwLButtonDownTime = CTimer.ELTimer_GetMSec()

						OnMouseLeftButtonDown(x, y)

					s_xDownPosition = x
					s_yDownPosition = y
				else:
					# WM_LBUTTONUP
					m_dwLButtonUpTime = CTimer.ELTimer_GetMSec()

					if _HasCapture():
						SafeReleaseCapture()
						OnMouseLeftButtonUp(x, y)
			MOUSE_BUTTON_MIDDLE:
				if e.pressed:
					# WM_MBUTTONDOWN
					SafeSetCapture()
					CWindowManager.Instance().RunMouseMiddleButtonDown(x, y)
				elif _HasCapture():
					# WM_MBUTTONUP
					SafeReleaseCapture()
					CWindowManager.Instance().RunMouseMiddleButtonUp(x, y)
			MOUSE_BUTTON_RIGHT:
				if e.pressed:
					# WM_RBUTTONDOWN
					SafeSetCapture()
					OnMouseRightButtonDown(x, y)
				elif _HasCapture():
					# WM_RBUTTONUP
					SafeReleaseCapture()
					OnMouseRightButtonUp(x, y)
			MOUSE_BUTTON_WHEEL_UP:
				# WM_MOUSEWHEEL (0x20a), 120 a notch; the web browser is not ported.
				if e.pressed:
					OnMouseWheel(120)
			MOUSE_BUTTON_WHEEL_DOWN:
				if e.pressed:
					OnMouseWheel(-120)
	elif event is InputEventKey:
		var k := event as InputEventKey
		# The DirectInput device state UpdateKeyboard reads.
		var iDIK := UICanvas.GetDIK(k)
		if iDIK != 0:
			ms_diks[iDIK] = 0x80 if k.pressed else 0
		if not k.pressed:
			return
		# WM_KEYDOWN, autorepeated
		var iVK := UICanvas.GetVK(k)
		if iVK != 0:
			OnIMEKeyDown(iVK)
		# WM_CHAR (TranslateMessage)
		var c := UICanvas.GetChar(k)
		if c != 0:
			ime.WMChar(c)


# The window's notifications: WM_CLOSE, WM_ACTIVATEAPP, WM_SIZE.
func WindowNotification(what: int) -> void:
	match what:
		Node.NOTIFICATION_WM_CLOSE_REQUEST:
			# WM_CLOSE (release build): RunPressExitKey, and the window stays.
			RunPressExitKey()
		Node.NOTIFICATION_APPLICATION_FOCUS_IN:
			# WM_ACTIVATEAPP active (the full-screen mode is restored by the engine)
			m_isActivateWnd = true
		Node.NOTIFICATION_APPLICATION_FOCUS_OUT:
			# WM_ACTIVATEAPP inactive
			m_isActivateWnd = false
			OnMouseMiddleButtonUp(0, 0)
		Node.NOTIFICATION_WM_SIZE_CHANGED, Control.NOTIFICATION_RESIZED:
			__OnSize()
