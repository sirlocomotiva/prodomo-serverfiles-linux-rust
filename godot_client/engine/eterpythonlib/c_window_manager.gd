# PythonWindowManager.cpp, PythonWindowManager.h: UI::CWindowManager, the singleton that owns the
# window tree (a root window and five layers), routes mouse and keyboard input to it, and keeps
# the capture, lock, focus and attached-icon state.
#
# CSingleton: the constructor makes the new object the instance, so `CWindowManager.new()`
# replaces it (the tests do so for a fresh tree) and `Instance()` creates one when none exists.
#
# Switches: __BL_MOUSE_WHEEL_TOP_WINDOW__ and ENABLE_FISH_EVENT are live; __WINDOW_LEAK_CHECK__
# and _DEBUG are not.
class_name CWindowManager
extends RefCounted

enum {
	WT_NORMAL,
	WT_SLOT,
	WT_GRIDSLOT,
	WT_TEXTLINE,
	WT_MARKBOX,
	WT_IMAGEBOX,
	WT_EXP_IMAGEBOX,
	WT_ANI_IMAGEBOX,
	WT_BUTTON,
	WT_RATIOBUTTON,
	WT_TOGGLEBUTTON,
	WT_DRAGBUTTON,
	WT_BOX,
	WT_BAR,
	WT_LINE,
	WT_BAR3D,
	WT_NUMLINE,
}

static var ms_singleton: CWindowManager = null

# PythonWindowManager.cpp:9 g_bShowOverInWindowName
static var g_bShowOverInWindowName: bool = false

# Defect fix (ADR-0008): legacy leaves the screen size, the mouse, drag and pick positions, the
# ignore time and the attached icon's size uninitialised until first set; here they start at 0.
var m_lWidth: int = 0
var m_lHeight: int = 0
var m_iVres: int = 0
var m_iHres: int = 0
var m_lMouseX: int = 0
var m_lMouseY: int = 0
var m_lDragX: int = 0
var m_lDragY: int = 0
var m_lPickedX: int = 0
var m_lPickedY: int = 0
var m_bOnceIgnoreMouseLeftButtonUpEventFlag: bool = false
var m_iIgnoreEndTime: int = 0

var m_poMouseHandler: WeakRef = null
var m_bAttachingFlag: bool = false
var m_dwAttachingType: int = 0
var m_dwAttachingIndex: int = 0
var m_dwAttachingSlotNumber: int = 0
var m_byAttachingIconWidth: int = 0
var m_byAttachingIconHeight: int = 0
var m_bIsDisableDettach: bool = false

var m_pActiveWindow: CWindow = null
var m_ActiveWindowList: Array[CWindow] = []
var m_pLockWindow: CWindow = null
var m_pTopWindow: CWindow = null
var m_LockWindowList: Array[CWindow] = []
var m_pPointWindow: CWindow = null
var m_pLeftCaptureWindow: CWindow = null
var m_pRightCaptureWindow: CWindow = null
var m_pMiddleCaptureWindow: CWindow = null
# std::map<int32_t, CWindow*>: an insert never replaces a key already there.
var m_KeyCaptureWindowMap: Dictionary = {}
var m_ReserveDeleteWindowList: Array[CWindow] = []
var m_PickAlwaysWindowList: Array[CWindow] = []

var m_pRootWindow: CWindow = null
var m_LayerWindowList: Array[CWindow] = []
# std::map<std::string, CWindow*>; iterated in key order where the original iterates it.
var m_LayerWindowMap: Dictionary = {}


static func Instance() -> CWindowManager:
	if ms_singleton == null:
		CWindowManager.new()
	return ms_singleton


# PythonWindowManager.cpp:23 CWindowManager::CWindowManager
func _init() -> void:
	ms_singleton = self
	m_pRootWindow = CWindow.new(null)
	m_pRootWindow.SetName("root")
	m_pRootWindow.Show()
	var layerTbl: Array[String] = ["GAME", "UI_BOTTOM", "UI", "TOP_MOST", "CURTAIN"]
	for layer in range(layerTbl.size()):
		var pLayer: CWindow = CLayer.new(null)
		pLayer.SetName(layerTbl[layer])
		pLayer.Show()
		m_LayerWindowMap[layerTbl[layer]] = pLayer
		m_pRootWindow.AddChild(pLayer)
		m_LayerWindowList.push_back(pLayer)
	m_ActiveWindowList.clear()
	m_LockWindowList.clear()


# PythonWindowManager.cpp:81 CWindowManager::Destroy
func Destroy() -> void:
	__ClearReserveDeleteWindowList()


# std::list::remove: every element equal to the value.
static func _ListRemove(rList: Array[CWindow], pWin: CWindow) -> void:
	while rList.has(pWin):
		rList.erase(pWin)


# PythonWindowManager.h GetResolution, returning [hres, vres]
func GetResolution() -> Array:
	return [m_iHres, m_iVres]


# PythonWindowManager.cpp:95 CWindowManager::SetMouseHandler (held weakly, as window handlers are)
func SetMouseHandler(poMouseHandler: Object) -> void:
	m_poMouseHandler = CWindow.MakeHandler(poMouseHandler)


# PythonWindowManager.h GetScreenWidth
func GetScreenWidth() -> int:
	return m_lWidth


# PythonWindowManager.h GetScreenHeight
func GetScreenHeight() -> int:
	return m_lHeight


# PythonWindowManager.h GetLockWindow
func GetLockWindow() -> CWindow:
	return m_pLockWindow


# PythonWindowManager.h GetPointWindow
func GetPointWindow() -> CWindow:
	return m_pPointWindow


# PythonWindowManager.h IsFocus
func IsFocus() -> bool:
	return m_pActiveWindow != null or m_pLockWindow != null


# PythonWindowManager.h IsFocusWindow
func IsFocusWindow(pWindow: CWindow) -> bool:
	return pWindow == m_pActiveWindow


# The layer a Register* call names. Defect fix (ADR-0008): legacy only asserts the layer exists
# (compiled out in release) and then `m_LayerWindowMap[c_szLayer]` inserts a NULL layer and
# dereferences it, crashing the client on a misspelt layer; here the call fails with an error.
func _GetLayer(c_szLayer: String) -> CWindow:
	if not m_LayerWindowMap.has(c_szLayer):
		push_error("CWindowManager: no layer named %s" % c_szLayer)
		return null
	return m_LayerWindowMap[c_szLayer]


# The shared body of every Register*: `pWin = new T(po); m_LayerWindowMap[layer]->AddChild(pWin)`.
func _Register(pWin: CWindow, c_szLayer: String) -> CWindow:
	var pLayer: CWindow = _GetLayer(c_szLayer)
	if not pLayer:
		return null
	pLayer.AddChild(pWin)
	return pWin


# PythonWindowManager.cpp:100 CWindowManager::RegisterWindow
func RegisterWindow(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CWindow.new(po), c_szLayer)


# The slot windows (PythonSlotWindow.cpp CSlotWindow, PythonGridSlotWindow.cpp CGridSlotWindow) are
# a later port. Their classes are looked up by name in the global class list, so this file
# compiles before they exist; until then registering one fails with an error.
static var _kGlobalClassCache: Dictionary = {}


static func GetGlobalClass(strName: String) -> Script:
	if _kGlobalClassCache.has(strName):
		return _kGlobalClassCache[strName]
	for kClass: Dictionary in ProjectSettings.get_global_class_list():
		if kClass["class"] == strName:
			var kScript: Script = load(kClass["path"])
			_kGlobalClassCache[strName] = kScript
			return kScript
	return null


static func _NewSlotClass(strName: String, po: Object) -> CWindow:
	var kScript: Script = GetGlobalClass(strName)
	if kScript == null:
		push_error("CWindowManager: %s is not ported yet" % strName)
		return null
	return kScript.new(po)


# PythonWindowManager.cpp:112 CWindowManager::__NewWindow. The slot windows are another port's
# classes (CSlotWindow, CGridSlotWindow) and are named here as the original names them.
func __NewWindow(po: Object, dwWndType: int) -> CWindow:
	match dwWndType:
		WT_SLOT:
			return _NewSlotClass("CSlotWindow", po)
		WT_GRIDSLOT:
			return _NewSlotClass("CGridSlotWindow", po)
		WT_TEXTLINE:
			return CTextLine.new(po)
		WT_MARKBOX:
			return CMarkBox.new(po)
		WT_IMAGEBOX:
			return CImageBox.new(po)
		WT_EXP_IMAGEBOX:
			return CExpandedImageBox.new(po)
		WT_ANI_IMAGEBOX:
			return CAniImageBox.new(po)
		WT_BUTTON:
			return CButton.new(po)
		WT_RATIOBUTTON:
			return CRadioButton.new(po)
		WT_TOGGLEBUTTON:
			return CToggleButton.new(po)
		WT_DRAGBUTTON:
			return CDragButton.new(po)
		WT_BOX:
			return CBox.new(po)
		WT_BAR:
			return CBar.new(po)
		WT_LINE:
			return CLine.new(po)
		WT_BAR3D:
			return CBar3D.new(po)
		WT_NUMLINE:
			return CNumberLine.new(po)
	return CWindow.new(po)


# PythonWindowManager.cpp:171 CWindowManager::RegisterTypeWindow
func RegisterTypeWindow(po: Object, dwWndType: int, c_szLayer: String) -> CWindow:
	if not _GetLayer(c_szLayer):
		return null
	var pWin: CWindow = __NewWindow(po, dwWndType)
	if not pWin:
		return null
	return _Register(pWin, c_szLayer)


# PythonWindowManager.cpp:184 CWindowManager::RegisterSlotWindow
func RegisterSlotWindow(po: Object, c_szLayer: String) -> CWindow:
	var pWin: CWindow = _NewSlotClass("CSlotWindow", po)
	if not pWin:
		return null
	return _Register(pWin, c_szLayer)


# PythonWindowManager.cpp:197 CWindowManager::RegisterGridSlotWindow
func RegisterGridSlotWindow(po: Object, c_szLayer: String) -> CWindow:
	var pWin: CWindow = _NewSlotClass("CGridSlotWindow", po)
	if not pWin:
		return null
	return _Register(pWin, c_szLayer)


# PythonWindowManager.cpp:210 CWindowManager::RegisterTextLine
func RegisterTextLine(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CTextLine.new(po), c_szLayer)


# PythonWindowManager.cpp:223 CWindowManager::RegisterImageBox
func RegisterImageBox(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CImageBox.new(po), c_szLayer)


# PythonWindowManager.cpp:236 CWindowManager::RegisterMarkBox
func RegisterMarkBox(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CMarkBox.new(po), c_szLayer)


# PythonWindowManager.cpp:249 CWindowManager::RegisterExpandedImageBox
func RegisterExpandedImageBox(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CExpandedImageBox.new(po), c_szLayer)


# PythonWindowManager.cpp:262 CWindowManager::RegisterAniImageBox
func RegisterAniImageBox(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CAniImageBox.new(po), c_szLayer)


# PythonWindowManager.cpp:275 CWindowManager::RegisterButton
func RegisterButton(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CButton.new(po), c_szLayer)


# PythonWindowManager.cpp:288 CWindowManager::RegisterRadioButton
func RegisterRadioButton(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CRadioButton.new(po), c_szLayer)


# PythonWindowManager.cpp:301 CWindowManager::RegisterToggleButton
func RegisterToggleButton(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CToggleButton.new(po), c_szLayer)


# PythonWindowManager.cpp:314 CWindowManager::RegisterDragButton
func RegisterDragButton(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CDragButton.new(po), c_szLayer)


# PythonWindowManager.cpp:327 CWindowManager::RegisterBox
func RegisterBox(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CBox.new(po), c_szLayer)


# PythonWindowManager.cpp:338 CWindowManager::RegisterBar
func RegisterBar(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CBar.new(po), c_szLayer)


# PythonWindowManager.cpp:351 CWindowManager::RegisterLine
func RegisterLine(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CLine.new(po), c_szLayer)


# PythonWindowManager.cpp:364 CWindowManager::RegisterBar3D
func RegisterBar3D(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CBar3D.new(po), c_szLayer)


# PythonWindowManager.cpp:377 CWindowManager::RegisterNumberLine
func RegisterNumberLine(po: Object, c_szLayer: String) -> CWindow:
	return _Register(CNumberLine.new(po), c_szLayer)


# PythonWindowManager.cpp:390 CWindowManager::NotifyDestroyWindow
func NotifyDestroyWindow(pWindow: CWindow) -> void:
	if pWindow == m_pActiveWindow:
		m_pActiveWindow = null
	if pWindow == m_pPointWindow:
		m_pPointWindow = null
	if pWindow == m_pLeftCaptureWindow:
		m_pLeftCaptureWindow = null
	if pWindow == m_pMiddleCaptureWindow:
		m_pMiddleCaptureWindow = null
	if pWindow == m_pRightCaptureWindow:
		m_pRightCaptureWindow = null
	if pWindow == m_pLockWindow:
		m_pLockWindow = null
	if pWindow == m_pTopWindow:
		m_pTopWindow = null
	_ListRemove(m_LockWindowList, pWindow)
	_ListRemove(m_ActiveWindowList, pWindow)
	_ListRemove(m_PickAlwaysWindowList, pWindow)
	for vkey: int in m_KeyCaptureWindowMap.keys():
		if pWindow == m_KeyCaptureWindowMap[vkey]:
			m_KeyCaptureWindowMap.erase(vkey)


# PythonWindowManager.cpp:433 CWindowManager::DestroyWindow. The window is released at the next
# Update (__ClearReserveDeleteWindowList), not at once.
func DestroyWindow(pWin: CWindow) -> void:
	if pWin == null or not is_instance_valid(pWin) or not pWin.has_method("HasParent"):
		return
	NotifyDestroyWindow(pWin)
	if pWin.HasParent():
		var pParentWin: CWindow = pWin.GetParent()
		if pParentWin != null and is_instance_valid(pParentWin) and pParentWin.has_method("DeleteChild"):
			pParentWin.DeleteChild(pWin)
	pWin.Clear()
	m_ReserveDeleteWindowList.push_back(pWin)


# PythonWindowManager.cpp:445 CWindowManager::IsDragging
func IsDragging() -> bool:
	var ldx: int = absi(m_lMouseX - m_lPickedX)
	var ldy: int = absi(m_lMouseY - m_lPickedY)
	if ldx + ldy < 10:
		return false
	return true


# PythonWindowManager.cpp:455 CWindowManager::IsAttaching
func IsAttaching() -> bool:
	return m_bAttachingFlag


# PythonWindowManager.cpp:460 CWindowManager::GetAttachingType
func GetAttachingType() -> int:
	return m_dwAttachingType


# PythonWindowManager.cpp:465 CWindowManager::GetAttachingIndex
func GetAttachingIndex() -> int:
	return m_dwAttachingIndex


# PythonWindowManager.cpp:470 CWindowManager::GetAttachingSlotNumber
func GetAttachingSlotNumber() -> int:
	return m_dwAttachingSlotNumber


# PythonWindowManager.cpp:475 CWindowManager::GetAttachingIconSize, returning [width, height]
func GetAttachingIconSize() -> Array:
	return [m_byAttachingIconWidth, m_byAttachingIconHeight]


# PythonWindowManager.cpp:481 CWindowManager::AttachIcon. The sizes are BYTEs.
func AttachIcon(dwType: int, dwIndex: int, dwSlotNumber: int, byWidth: int,
		byHeight: int) -> void:
	m_bAttachingFlag = true
	m_dwAttachingType = dwType & 0xffffffff
	m_dwAttachingIndex = dwIndex & 0xffffffff
	m_dwAttachingSlotNumber = dwSlotNumber & 0xffffffff
	m_byAttachingIconWidth = byWidth & 0xff
	m_byAttachingIconHeight = byHeight & 0xff


# PythonWindowManager.cpp:492 CWindowManager::SetAttachingFlag
func SetAttachingFlag(bFlag: bool) -> void:
	m_bAttachingFlag = bFlag


# PythonWindowManager.h SetDisableDeattach (ENABLE_FISH_EVENT)
func SetDisableDeattach(bFlag: bool) -> void:
	m_bIsDisableDettach = bFlag


# PythonWindowManager.h IsDisableDeattach (ENABLE_FISH_EVENT)
func IsDisableDeattach() -> bool:
	return m_bIsDisableDettach


# PythonWindowManager.cpp:497 CWindowManager::DeattachIcon (ENABLE_FISH_EVENT)
func DeattachIcon() -> void:
	if IsDisableDeattach():
		return
	SetAttachingFlag(false)
	if m_poMouseHandler:
		CWindow.CallHandler(m_poMouseHandler, "DeattachObject")


# PythonWindowManager.cpp:508 CWindowManager::SetParent
func SetParent(pWindow: CWindow, pParentWindow: CWindow) -> void:
	if not pWindow:
		return
	if not pParentWindow:
		return
	if pWindow.HasParent():
		var pOldParentWindow: CWindow = pWindow.GetParent()
		if pParentWindow == pOldParentWindow:
			return
		pOldParentWindow.DeleteChild(pWindow)
	pParentWindow.AddChild(pWindow)


# PythonWindowManager.cpp:534 CWindowManager::SetPickAlways
func SetPickAlways(pWindow: CWindow) -> void:
	m_PickAlwaysWindowList.push_back(pWindow)


# PythonWindowManager.cpp:539 CWindowManager::OnceIgnoreMouseLeftButtonUpEvent
func OnceIgnoreMouseLeftButtonUpEvent() -> void:
	m_bOnceIgnoreMouseLeftButtonUpEventFlag = true
	m_iIgnoreEndTime = Time.get_ticks_msec() + 500


# PythonWindowManager.cpp:546 CWindowManager::OnMouseWheelButtonUp (__BL_MOUSE_WHEEL_TOP_WINDOW__)
func OnMouseWheelButtonUp() -> bool:
	if m_pTopWindow:
		return m_pTopWindow.OnMouseWheelButtonUp()
	return false


# PythonWindowManager.cpp:554 CWindowManager::OnMouseWheelButtonDown
func OnMouseWheelButtonDown() -> bool:
	if m_pTopWindow:
		return m_pTopWindow.OnMouseWheelButtonDown()
	return false


# PythonWindowManager.cpp:562 CWindowManager::SetWheelTopWindow
func SetWheelTopWindow(pWindow: CWindow) -> void:
	m_pTopWindow = pWindow


# PythonWindowManager.cpp:567 CWindowManager::ClearWheelTopWindow
func ClearWheelTopWindow() -> void:
	m_pTopWindow = null


# PythonWindowManager.cpp:573 CWindowManager::LockWindow
func LockWindow(pWin: CWindow) -> void:
	if m_pActiveWindow:
		m_pActiveWindow.OnKillFocus()
	_ListRemove(m_LockWindowList, pWin)
	if m_pLockWindow:
		if m_pLockWindow == pWin:
			return
		m_LockWindowList.push_back(m_pLockWindow)
	m_pLockWindow = pWin


# PythonWindowManager.cpp:592 CWindowManager::UnlockWindow
func UnlockWindow() -> void:
	if m_pLockWindow:
		if m_LockWindowList.is_empty():
			m_pLockWindow = null
			if m_pActiveWindow:
				m_pActiveWindow.OnSetFocus()
		else:
			m_pLockWindow = m_LockWindowList.back()
			m_LockWindowList.pop_back()


# PythonWindowManager.cpp:610 CWindowManager::ActivateWindow
func ActivateWindow(pWin: CWindow) -> void:
	_ListRemove(m_ActiveWindowList, pWin)
	if pWin == m_pActiveWindow:
		return
	if m_pActiveWindow:
		m_ActiveWindowList.push_back(m_pActiveWindow)
		m_pActiveWindow.OnKillFocus()
	m_pActiveWindow = pWin
	if m_pActiveWindow:
		m_pActiveWindow.OnSetFocus()


# PythonWindowManager.cpp:633 CWindowManager::DeactivateWindow
func DeactivateWindow() -> void:
	if m_pActiveWindow:
		if m_ActiveWindowList.is_empty():
			m_pActiveWindow.OnKillFocus()
			m_pActiveWindow = null
		else:
			m_pActiveWindow.OnKillFocus()
			m_pActiveWindow = m_ActiveWindowList.back()
			m_ActiveWindowList.pop_back()
			m_pActiveWindow.OnSetFocus()


# PythonWindowManager.cpp:654 CWindowManager::SetTop
func SetTop(pWin: CWindow) -> void:
	if not pWin.HasParent():
		return
	var pParentWindow: CWindow = pWin.GetParent()
	pParentWindow.SetTop(pWin)


# PythonWindowManager.cpp:667 CWindowManager::SetTopUIWindow. The window it brings to the top of
# the UI layer also becomes the wheel's top window (__BL_MOUSE_WHEEL_TOP_WINDOW__).
func SetTopUIWindow() -> void:
	if m_pLockWindow:
		return
	if not m_LayerWindowMap.has("UI"):
		return
	var pGameLayer: CWindow = m_LayerWindowMap["UI"]
	var pTopWindow: CWindow = pGameLayer.PickTopWindow(m_lMouseX, m_lMouseY)
	if pTopWindow:
		SetTop(pTopWindow)
	m_pTopWindow = pTopWindow


# PythonWindowManager.cpp:687 CWindowManager::GetActivateWindow
func GetActivateWindow() -> CWindow:
	return m_pActiveWindow


# PythonWindowManager.cpp:692 CWindowManager::ResetCapture
func ResetCapture() -> void:
	m_pLeftCaptureWindow = null
	m_pMiddleCaptureWindow = null
	m_pRightCaptureWindow = null


# PythonWindowManager.cpp:699 CWindowManager::SetResolution
func SetResolution(hres: int, vres: int) -> void:
	if hres <= 0 or vres <= 0:
		return
	m_iHres = hres
	m_iVres = vres


# PythonWindowManager.cpp:708 CWindowManager::GetAspect
func GetAspect() -> float:
	return m_iHres / float(m_iVres)


# PythonWindowManager.cpp:713 CWindowManager::SetScreenSize: every layer takes the screen size.
func SetScreenSize(lWidth: int, lHeight: int) -> void:
	m_lWidth = lWidth
	m_lHeight = lHeight
	var kKeys: Array = m_LayerWindowMap.keys()
	kKeys.sort()
	for strKey: String in kKeys:
		(m_LayerWindowMap[strKey] as CWindow).SetSize(lWidth, lHeight)


# PythonWindowManager.cpp:724 CWindowManager::__ClearReserveDeleteWindowList
func __ClearReserveDeleteWindowList() -> void:
	m_ReserveDeleteWindowList.clear()


# PythonWindowManager.cpp:738 CWindowManager::Update
func Update() -> void:
	__ClearReserveDeleteWindowList()
	m_pRootWindow.Update()


# PythonWindowManager.cpp:745 CWindowManager::Render
func Render() -> void:
	m_pRootWindow.Render()


# PythonWindowManager.cpp:750 CWindowManager::__PickWindow
func __PickWindow(x: int, y: int) -> CWindow:
	if m_pLockWindow:
		return m_pLockWindow.PickWindow(x, y)
	for pWindow: CWindow in m_PickAlwaysWindowList:
		if pWindow.IsRendering():
			if pWindow.IsIn(x, y):
				return pWindow
	for i in range(m_LayerWindowList.size() - 1, -1, -1):
		var pLayer: CWindow = m_LayerWindowList[i]
		var pPickedWindow: CWindow = pLayer.PickWindow(x, y)
		if pPickedWindow != pLayer:
			return pPickedWindow
	return null


# PythonWindowManager.cpp:777 CWindowManager::SetMousePosition: scales the window's client
# coordinates to the screen size (C `long` division truncates toward zero).
func SetMousePosition(x: int, y: int) -> void:
	if m_iHres == 0:
		return
	if m_iVres == 0:
		return
	m_lMouseX = m_lWidth * x / m_iHres
	m_lMouseY = m_lHeight * y / m_iVres


# PythonWindowManager.cpp:789 CWindowManager::GetMousePosition, returning [x, y]
func GetMousePosition() -> Array:
	return [m_lMouseX, m_lMouseY]


# PythonWindowManager.cpp:795 CWindowManager::RunMouseMove
func RunMouseMove(x: int, y: int) -> void:
	if IsAttaching():
		if x > m_lWidth:
			x = m_lWidth
		if y > m_lHeight:
			y = m_lHeight
	SetMousePosition(x, y)
	var pPointWindow: CWindow = __PickWindow(m_lMouseX, m_lMouseY)
	if g_bShowOverInWindowName:
		if pPointWindow:
			if _strPickWindowName != pPointWindow.GetName():
				print(" OverInWindowName [%s]" % pPointWindow.GetName())
				_strPickWindowName = pPointWindow.GetName()
	if m_pLeftCaptureWindow:
		var pWin: CWindow = m_pLeftCaptureWindow
		if pWin.IsFlag(CWindow.FLAG_MOVABLE):
			var lx2: int = m_lMouseX - m_lDragX
			var ly2: int = m_lMouseY - m_lDragY
			if pWin.HasParent():
				lx2 -= pWin.GetParent().GetRect().left
				ly2 -= pWin.GetParent().GetRect().top
			var kPos: Array = pWin.GetPosition()
			if pWin.IsFlag(CWindow.FLAG_RESTRICT_X):
				lx2 = kPos[0]
			if pWin.IsFlag(CWindow.FLAG_RESTRICT_Y):
				ly2 = kPos[1]
			# CWindow::GetWidth and GetHeight through a CWindow *: the non-virtual base bodies.
			var lWidth: int = pWin._CWindow_GetWidth()
			var lHeight: int = pWin._CWindow_GetHeight()
			if pWin.IsFlag(CWindow.FLAG_LIMIT):
				var limitRect: CWindow.RECT = CWindow.RECT.new()
				limitRect.CopyFrom(pWin.GetLimitBias())
				limitRect.right = m_lWidth - limitRect.right
				limitRect.bottom = m_lHeight - limitRect.bottom
				if lx2 < limitRect.left:
					lx2 = limitRect.left
				elif lx2 + lWidth >= limitRect.right:
					lx2 = limitRect.right - lWidth
				if ly2 < limitRect.top:
					ly2 = limitRect.top
				elif ly2 + lHeight >= limitRect.bottom:
					ly2 = limitRect.bottom - lHeight
			# FIX_SCREEN_WINDOW
			if lx2 + lWidth > CWindowManager.Instance().GetScreenWidth():
				lx2 = CWindowManager.Instance().GetScreenWidth() - lWidth
			elif lx2 < 0:
				lx2 = 0
			if ly2 + lHeight > CWindowManager.Instance().GetScreenHeight():
				ly2 = CWindowManager.Instance().GetScreenHeight() - lHeight
			elif ly2 < 0:
				ly2 = 0
			# END_OF_FIX_SCREEN_WINDOW
			pWin.SetPosition(lx2, ly2)
			pWin.OnMoveWindow(lx2, ly2)
		elif m_pLeftCaptureWindow.IsFlag(CWindow.FLAG_DRAGABLE):
			var lx3: int = m_lMouseX - m_lDragX
			var ly3: int = m_lMouseY - m_lDragY
			m_pLeftCaptureWindow.OnMouseDrag(lx3, ly3)
	if m_pPointWindow != pPointWindow:
		if m_pPointWindow:
			m_pPointWindow.OnMouseOverOut()
		m_pPointWindow = pPointWindow
		if m_pPointWindow:
			m_pPointWindow.OnMouseOverIn()
	if m_pPointWindow:
		m_pPointWindow.OnMouseOver()


# RunMouseMove's function-static `strPickWindowName`.
var _strPickWindowName: String = ""


# PythonWindowManager.cpp:916 CWindowManager::RunMouseLeftButtonDown. It acts on the window the
# last RunMouseMove picked, not on one picked at (x, y).
func RunMouseLeftButtonDown(x: int, y: int) -> void:
	SetTopUIWindow()
	SetMousePosition(x, y)
	var pWin: CWindow = GetPointWindow()
	if not pWin:
		return
	if pWin.IsFlag(CWindow.FLAG_ATTACH):
		pWin = pWin.GetRoot()
	if not pWin.IsFlag(CWindow.FLAG_NOT_CAPTURE):
		m_pLeftCaptureWindow = pWin
	m_lDragX = m_lMouseX - pWin.GetRect().left
	m_lDragY = m_lMouseY - pWin.GetRect().top
	m_lPickedX = m_lMouseX
	m_lPickedY = m_lMouseY
	pWin.OnMouseLeftButtonDown()


# PythonWindowManager.cpp:945 CWindowManager::RunMouseLeftButtonUp
func RunMouseLeftButtonUp(x: int, y: int) -> void:
	if m_bOnceIgnoreMouseLeftButtonUpEventFlag:
		m_bOnceIgnoreMouseLeftButtonUpEventFlag = false
		if Time.get_ticks_msec() < m_iIgnoreEndTime:
			return
	SetMousePosition(x, y)
	if m_pLeftCaptureWindow:
		if m_pLeftCaptureWindow.OnMouseLeftButtonUp():
			m_pLeftCaptureWindow = null
			return
	var pWin: CWindow = GetPointWindow()
	if pWin:
		pWin.OnMouseLeftButtonUp()
	m_pLeftCaptureWindow = null


# PythonWindowManager.cpp:976 CWindowManager::RunMouseLeftButtonDoubleClick
func RunMouseLeftButtonDoubleClick(x: int, y: int) -> void:
	SetMousePosition(x, y)
	var pWin: CWindow = GetPointWindow()
	if not pWin:
		return
	pWin.OnMouseLeftButtonDoubleClick()


# PythonWindowManager.cpp:987 CWindowManager::RunMouseRightButtonDown
func RunMouseRightButtonDown(x: int, y: int) -> void:
	SetTopUIWindow()
	SetMousePosition(x, y)
	var pWin: CWindow = GetPointWindow()
	if not pWin:
		return
	if pWin.IsFlag(CWindow.FLAG_ATTACH):
		pWin = pWin.GetRoot()
	if not pWin.IsFlag(CWindow.FLAG_NOT_CAPTURE):
		m_pRightCaptureWindow = pWin
	pWin.OnMouseRightButtonDown()


# PythonWindowManager.cpp:1009 CWindowManager::RunMouseRightButtonUp. Quirk kept: it does not
# update the mouse position, and a right release that no captured window takes drops the
# attached icon.
func RunMouseRightButtonUp(_x: int, _y: int) -> void:
	if m_pRightCaptureWindow:
		if m_pRightCaptureWindow.OnMouseRightButtonUp():
			m_pRightCaptureWindow = null
			return
	var pWin: CWindow = GetPointWindow()
	if pWin:
		pWin.OnMouseRightButtonUp()
	m_pRightCaptureWindow = null
	DeattachIcon()


# PythonWindowManager.cpp:1028 CWindowManager::RunMouseRightButtonDoubleClick
func RunMouseRightButtonDoubleClick(x: int, y: int) -> void:
	SetMousePosition(x, y)
	var pWin: CWindow = GetPointWindow()
	if pWin:
		pWin.OnMouseRightButtonDoubleClick()


# PythonWindowManager.cpp:1039 CWindowManager::RunMouseMiddleButtonDown
func RunMouseMiddleButtonDown(x: int, y: int) -> void:
	SetMousePosition(x, y)
	var pWin: CWindow = GetPointWindow()
	if not pWin:
		return
	m_pMiddleCaptureWindow = pWin
	pWin.OnMouseMiddleButtonDown()


# PythonWindowManager.cpp:1052 CWindowManager::RunMouseMiddleButtonUp. Quirk kept: with no window
# under the mouse the middle capture stays set.
func RunMouseMiddleButtonUp(x: int, y: int) -> void:
	SetMousePosition(x, y)
	if m_pMiddleCaptureWindow:
		if m_pMiddleCaptureWindow.OnMouseMiddleButtonUp():
			m_pMiddleCaptureWindow = null
			return
	var pWin: CWindow = GetPointWindow()
	if not pWin:
		return
	pWin.OnMouseMiddleButtonUp()
	m_pMiddleCaptureWindow = null


# PythonWindowManager.cpp:1074 CWindowManager::RunIMEUpdate
func RunIMEUpdate() -> void:
	if m_pLockWindow:
		m_pLockWindow.OnIMEUpdate()
		return
	if not m_pActiveWindow:
		return
	if not m_pActiveWindow.IsRendering():
		return
	m_pActiveWindow.OnIMEUpdate()


# PythonWindowManager.cpp:1090 CWindowManager::RunIMETabEvent
func RunIMETabEvent() -> void:
	if m_pLockWindow:
		m_pLockWindow.OnIMETabEvent()
		return
	if m_pActiveWindow:
		if m_pActiveWindow.IsRendering():
			if m_pActiveWindow.OnIMETabEvent():
				return
	if not m_pRootWindow.RunIMETabEvent():
		if not m_ActiveWindowList.is_empty():
			var pWindow: CWindow = m_ActiveWindowList[0]
			ActivateWindow(pWindow)
			var pParentWindow: CWindow = pWindow
			var pCurrentWindow: CWindow = pWindow.GetParent()
			var dwMaxLoopCount: int = 20
			for i in range(dwMaxLoopCount):
				if not pParentWindow:
					break
				if pParentWindow == m_LayerWindowMap["GAME"]:
					SetTop(pCurrentWindow)
					break
				pCurrentWindow = pParentWindow
				pParentWindow = pCurrentWindow.GetParent()


# PythonWindowManager.cpp:1135 CWindowManager::RunIMEReturnEvent
func RunIMEReturnEvent() -> void:
	if m_pLockWindow:
		m_pLockWindow.OnIMEReturnEvent()
		return
	if m_pActiveWindow:
		if m_pActiveWindow.IsRendering():
			if m_pActiveWindow.OnIMEReturnEvent():
				return
	m_pRootWindow.RunIMEReturnEvent()


# PythonWindowManager.cpp:1152 CWindowManager::RunIMEKeyDown. Quirk kept: a lock window gets
# OnKeyDown (the handler's OnKeyDown) with the virtual-key code, not OnIMEKeyDown.
func RunIMEKeyDown(vkey: int) -> void:
	if m_pLockWindow:
		m_pLockWindow.OnKeyDown(vkey)
		return
	if m_pActiveWindow:
		if m_pActiveWindow.IsRendering():
			if m_pActiveWindow.OnIMEKeyDownEvent(vkey):
				return


# PythonWindowManager.cpp:1169 CWindowManager::RunChangeCodePage
func RunChangeCodePage() -> void:
	if m_pActiveWindow:
		if m_pActiveWindow.IsRendering():
			if m_pActiveWindow.OnIMEChangeCodePage():
				return


# PythonWindowManager.cpp:1178 CWindowManager::RunOpenCandidate
func RunOpenCandidate() -> void:
	if m_pLockWindow:
		m_pLockWindow.OnIMEOpenCandidateListEvent()
		return
	if m_pActiveWindow:
		if m_pActiveWindow.IsRendering():
			if m_pActiveWindow.OnIMEOpenCandidateListEvent():
				return


# PythonWindowManager.cpp:1193 CWindowManager::RunCloseCandidate
func RunCloseCandidate() -> void:
	if m_pLockWindow:
		m_pLockWindow.OnIMECloseCandidateListEvent()
		return
	if m_pActiveWindow:
		if m_pActiveWindow.IsRendering():
			if m_pActiveWindow.OnIMECloseCandidateListEvent():
				return


# PythonWindowManager.cpp:1208 CWindowManager::RunOpenReading
func RunOpenReading() -> void:
	if m_pLockWindow:
		m_pLockWindow.OnIMEOpenReadingWndEvent()
		return
	if m_pActiveWindow:
		if m_pActiveWindow.IsRendering():
			if m_pActiveWindow.OnIMEOpenReadingWndEvent():
				return


# PythonWindowManager.cpp:1223 CWindowManager::RunCloseReading
func RunCloseReading() -> void:
	if m_pLockWindow:
		m_pLockWindow.OnIMECloseReadingWndEvent()
		return
	if m_pActiveWindow:
		if m_pActiveWindow.IsRendering():
			if m_pActiveWindow.OnIMECloseReadingWndEvent():
				return


# std::map::insert: keeps the window already captured for the key.
func _InsertKeyCapture(vkey: int, pWin: CWindow) -> void:
	if not m_KeyCaptureWindowMap.has(vkey):
		m_KeyCaptureWindowMap[vkey] = pWin


# PythonWindowManager.cpp:1239 CWindowManager::RunKeyDown. `vkey` is the DirectInput key code.
func RunKeyDown(vkey: int) -> void:
	if m_pLockWindow:
		m_pLockWindow.OnKeyDown(vkey)
		_InsertKeyCapture(vkey, m_pLockWindow)
		return
	if m_pActiveWindow:
		if m_pActiveWindow.IsShow():
			if m_pActiveWindow.OnKeyDown(vkey):
				_InsertKeyCapture(vkey, m_pActiveWindow)
				return
	var pKeyCaptureWindow: CWindow = m_pRootWindow.RunKeyDownEvent(vkey)
	if pKeyCaptureWindow:
		if not m_ReserveDeleteWindowList.has(pKeyCaptureWindow):
			_InsertKeyCapture(vkey, pKeyCaptureWindow)


# PythonWindowManager.cpp:1265 CWindowManager::RunKeyUp: the release goes to the window that took
# the press.
func RunKeyUp(vkey: int) -> void:
	if m_KeyCaptureWindowMap.has(vkey):
		var pKeyCaptureWindow: CWindow = m_KeyCaptureWindowMap[vkey]
		if pKeyCaptureWindow:
			pKeyCaptureWindow.OnKeyUp(vkey)
		m_KeyCaptureWindowMap.erase(vkey)
		return
	if m_pLockWindow:
		m_pLockWindow.OnKeyUp(vkey)
		return
	if m_pActiveWindow:
		if m_pActiveWindow.OnKeyUp(vkey):
			return
	m_pRootWindow.RunKeyUpEvent(vkey)


# PythonWindowManager.cpp:1293 CWindowManager::RunPressEscapeKey
func RunPressEscapeKey() -> void:
	if m_pLockWindow:
		m_pLockWindow.OnPressEscapeKey()
		return
	m_pRootWindow.RunPressEscapeKeyEvent()


# PythonWindowManager.cpp:1304 CWindowManager::RunPressExitKey
func RunPressExitKey() -> void:
	if m_pLockWindow:
		m_pLockWindow.OnPressExitKey()
		return
	if m_pActiveWindow:
		if m_pActiveWindow.OnPressExitKey():
			return
	m_pRootWindow.RunPressExitKeyEvent()
