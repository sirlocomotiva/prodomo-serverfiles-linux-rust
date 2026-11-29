# PythonWindow.cpp, PythonWindow.h: UI::CWindow, the base of every window `wndMgr` registers.
#
# A C++ method that a subclass hides without `virtual` (`SetHorizontalAlign`, `SetVerticalAlign`,
# `SetScale`, `GetWidth`, `GetHeight`) is bound statically when it is called through a
# `CWindow *`. GDScript dispatches every call dynamically, so the CWindow body is also reachable
# as `_CWindow_<Name>`, and every call the C++ makes through a `CWindow *` calls that name.
#
# Switches (Locale_inc.h and the client headers): __BL_CLIP_MASK__ and
# __BL_MOUSE_WHEEL_TOP_WINDOW__ are live; _USE_CPP_RTL_FLIP and _DEBUG are not.
class_name CWindow
extends RefCounted


# Win32 RECT. `GetRect` hands out the window's own instance, as `RECT & GetRect()` does.
class RECT:
	var left: int = 0
	var top: int = 0
	var right: int = 0
	var bottom: int = 0

	func _init(l: int = 0, t: int = 0, r: int = 0, b: int = 0) -> void:
		left = l
		top = t
		right = r
		bottom = b

	func CopyFrom(rhs: RECT) -> void:
		left = rhs.left
		top = rhs.top
		right = rhs.right
		bottom = rhs.bottom


# tweeny 3.2.0 (`tweeny::from(a).to(b).during(d).via(tweeny::easing::circularIn).onStep(f)`),
# the subset CWindow::Show and CWindow::Hide use. The header is a third-party library that is not
# in client/source; its behaviour: `step(float dp)` adds dp to the progress clipped to [0, 1],
# renders the point `uint32_t(total * progress)` through the easing and calls each onStep
# callback, dropping a callback that returns true; `step(int dt)` is `step(dt / total)`.
class TweenyTween:
	var m_fFrom: float = 0.0
	var m_fTo: float = 0.0
	var m_uTotal: int = 1
	var m_fCurrentProgress: float = 0.0
	var m_fCurrent: float = 0.0
	var m_kOnStep: Array[Callable] = []

	func _init(fFrom: float, fTo: float, uDuration: int, kOnStep: Callable) -> void:
		m_fFrom = fFrom
		m_fTo = fTo
		m_uTotal = uDuration
		m_fCurrent = fFrom
		m_kOnStep.append(kOnStep)

	# tweeny::easing::circularIn
	static func circularIn(fPosition: float, fStart: float, fEnd: float) -> float:
		return -(fEnd - fStart) * (sqrt(1.0 - fPosition * fPosition) - 1.0) + fStart

	func progress() -> float:
		return m_fCurrentProgress

	# tween::step(float dp)
	func step_progress(dp: float) -> float:
		var p: float = clampf(m_fCurrentProgress + dp, 0.0, 1.0)
		m_fCurrentProgress = p
		var t: int = int(float(m_uTotal) * p)
		m_fCurrent = circularIn(float(t) / float(m_uTotal), m_fFrom, m_fTo)
		var kKeep: Array[Callable] = []
		for kCallback in m_kOnStep:
			if not kCallback.call(self, m_fCurrent):
				kKeep.append(kCallback)
		m_kOnStep = kKeep
		return m_fCurrent

	# tween::step(int32_t dt) / step(uint32_t dt)
	func step(dt: int) -> float:
		return step_progress(float(dt) / float(m_uTotal))


enum EHorizontalAlign {
	HORIZONTAL_ALIGN_LEFT = 0,
	HORIZONTAL_ALIGN_CENTER = 1,
	HORIZONTAL_ALIGN_RIGHT = 2,
}

enum EVerticalAlign {
	VERTICAL_ALIGN_TOP = 0,
	VERTICAL_ALIGN_CENTER = 1,
	VERTICAL_ALIGN_BOTTOM = 2,
}

const HORIZONTAL_ALIGN_LEFT := 0
const HORIZONTAL_ALIGN_CENTER := 1
const HORIZONTAL_ALIGN_RIGHT := 2
const VERTICAL_ALIGN_TOP := 0
const VERTICAL_ALIGN_CENTER := 1
const VERTICAL_ALIGN_BOTTOM := 2

const FLAG_MOVABLE := (1 << 0)
const FLAG_LIMIT := (1 << 1)
const FLAG_SNAP := (1 << 2)
const FLAG_DRAGABLE := (1 << 3)
const FLAG_ATTACH := (1 << 4)
const FLAG_RESTRICT_X := (1 << 5)
const FLAG_RESTRICT_Y := (1 << 6)
const FLAG_NOT_CAPTURE := (1 << 7)
const FLAG_FLOAT := (1 << 8)
const FLAG_NOT_PICK := (1 << 9)
const FLAG_IGNORE_SIZE := (1 << 10)
const FLAG_RTL := (1 << 11)
const FLAG_IS_BOARD_WITHOUT_ALPHA := (1 << 12)
const FLAG_ANIMATED_BOARD := (1 << 13)

# What a PyCallClassMemberFunc overload converts the return value to.
const RET_OBJECT := 0 # PyCallClassMemberFunc(poClass, name, args): no value
const RET_LONG := 1 # (..., long * plRetValue): called only when the result is a number
const RET_BOOL := 2 # (..., bool * pisRet): a number is `!= 0`, anything else is true

# PythonWindow.cpp:10 g_bOutlineBoxEnable (wndMgr.SetOutlineFlag)
static var g_bOutlineBoxEnable: int = 0

# CTimer::instance().GetElapsedMilliecond() (EterBase/Timer.cpp:145): the milliseconds the
# last frame took. CTimer is not ported; UICanvas advances this once per frame, where the
# original's main loop calls CTimer::Advance.
static var ms_dwTimerElapsedMilliecond: int = 0

var m_strName: String = ""
var m_HorizontalAlign: int = HORIZONTAL_ALIGN_LEFT
var m_VerticalAlign: int = VERTICAL_ALIGN_TOP
var m_x: int = 0
var m_y: int = 0
var m_lWidth: int = 0
var m_lHeight: int = 0
var m_rect: RECT = RECT.new()
var m_limitBiasRect: RECT = RECT.new()
var m_bMovable: bool = false
var m_bShow: bool = false
var m_dwFlag: int = 0
var m_poHandler: WeakRef = null
var m_pParent: CWindow = null
var m_pChildList: Array = []
var m_isUpdatingChildren: bool = false
var m_pReserveChildList: Array = []
# __BL_CLIP_MASK__
var m_bEnableMask: bool = false
var m_pMaskWindow: CWindow = null
var m_rMaskRect: RECT = RECT.new()
var m_v2Scale: Vector2 = Vector2.ZERO
# D3DXMATRIX m_matScaling, as the 2D transform it is: XMMatrixTransformation2D with no
# rotation and no translation.
var m_matScaling: Transform2D = Transform2D.IDENTITY
var m_sizeAnimation: TweenyTween = null


# PythonWindow.cpp:15 CWindow::CWindow
func _init(ppyObject: Object = null) -> void:
	m_poHandler = MakeHandler(ppyObject)
	m_HorizontalAlign = HORIZONTAL_ALIGN_LEFT
	m_VerticalAlign = VERTICAL_ALIGN_TOP
	m_rect.bottom = 0
	m_rect.left = 0
	m_rect.right = 0
	m_rect.top = 0
	m_bEnableMask = false
	m_pMaskWindow = null
	m_rMaskRect = RECT.new()
	m_limitBiasRect = RECT.new()
	m_matScaling = Transform2D.IDENTITY


# The Python object a window calls back is held weakly (PORTING.md), so a window never keeps its
# Python-side owner alive.
static func MakeHandler(ppyObject: Object) -> WeakRef:
	if ppyObject == null:
		return null
	if ppyObject is WeakRef:
		return ppyObject as WeakRef
	return weakref(ppyObject)


# ScriptLib/PythonUtils.cpp:228-316 PyCallClassMemberFunc, for a handler held as a WeakRef.
# Returns [called, value]. A missing handler or method is "not called". `iRet` picks the
# overload's conversion: RET_LONG is called only when the method returned a number,
# RET_BOOL turns a non-number into true.
static func CallHandler(poHandler: Variant, c_szFunc: String, args: Array = [],
		iRet: int = RET_OBJECT) -> Array:
	if poHandler == null:
		return [false, null]
	var poClass: Variant = poHandler
	if poHandler is WeakRef:
		poClass = (poHandler as WeakRef).get_ref()
	if poClass == null or not is_instance_valid(poClass):
		return [false, null]
	if not (poClass as Object).has_method(c_szFunc):
		return [false, null]
	var poRet: Variant = (poClass as Object).callv(c_szFunc, args)
	match iRet:
		RET_LONG:
			if poRet is int or poRet is float or poRet is bool:
				return [true, int(poRet)]
			return [false, 0]
		RET_BOOL:
			if poRet is int or poRet is float or poRet is bool:
				return [true, int(poRet) != 0]
			return [true, true]
	return [true, poRet]


# The `long lValue; if (PyCallClassMemberFunc(..., &lValue)) if (0 != lValue) return TRUE;
# return FALSE;` pattern of every CWindow::On... event.
func _CallLongTrue(c_szFunc: String, args: Array = []) -> bool:
	var kRet: Array = CallHandler(m_poHandler, c_szFunc, args, RET_LONG)
	if kRet[0]:
		if 0 != kRet[1]:
			return true
	return false


# PythonWindow.cpp:51 CWindow::Type. GetCRC32 of the class name; only distinctness matters.
static func Type() -> int:
	return "CWindow".hash()


# PythonWindow.cpp:57 CWindow::IsType
func IsType(dwType: int) -> bool:
	return OnIsType(dwType)


# PythonWindow.cpp:62 CWindow::OnIsType
func OnIsType(dwType: int) -> bool:
	if CWindow.Type() == dwType:
		return true
	return false


# PythonWindow.cpp:78 CWindow::Clear
func Clear() -> void:
	m_pMaskWindow = null
	for pWin: CWindow in m_pChildList:
		pWin.Clear()
	m_pChildList.clear()
	m_pParent = null
	DestroyHandle()
	Hide()


# PythonWindow.cpp:95 CWindow::DestroyHandle
func DestroyHandle() -> void:
	m_poHandler = null


# PythonWindow.cpp:100 CWindow::Show
func Show() -> void:
	if IsFlag(FLAG_ANIMATED_BOARD):
		m_bShow = true
		m_sizeAnimation = TweenyTween.new(0.0, 1.0, 310, func(t: TweenyTween, scale: float) -> bool:
			if t.progress() == 0.0:
				_CWindow_SetScale(0.0, 0.0)
			_CWindow_SetScale(scale, scale)
			if t.progress() == 1.0:
				_CWindow_SetScale(1.0, 1.0)
				return true
			return false)
		m_sizeAnimation.step_progress(0.0)
	else:
		m_bShow = true


# PythonWindow.cpp:140 CWindow::OnMouseWheelButtonUp (__BL_MOUSE_WHEEL_TOP_WINDOW__)
func OnMouseWheelButtonUp() -> bool:
	var kRet: Array = CallHandler(m_poHandler, "OnMouseWheelButtonUp", [], RET_BOOL)
	if kRet[0]:
		return kRet[1]
	return false


# PythonWindow.cpp:149 CWindow::OnMouseWheelButtonDown (__BL_MOUSE_WHEEL_TOP_WINDOW__)
func OnMouseWheelButtonDown() -> bool:
	var kRet: Array = CallHandler(m_poHandler, "OnMouseWheelButtonDown", [], RET_BOOL)
	if kRet[0]:
		return kRet[1]
	return false


# PythonWindow.cpp:159 CWindow::Hide
func Hide() -> void:
	if IsFlag(FLAG_ANIMATED_BOARD):
		m_sizeAnimation = TweenyTween.new(1.0, 0.0, 140, func(t: TweenyTween, scale: float) -> bool:
			if t.progress() == 0.0:
				_CWindow_SetScale(1.0, 1.0)
			_CWindow_SetScale(scale, scale)
			if t.progress() == 1.0:
				_CWindow_SetScale(0.0, 0.0)
				m_bShow = false
				return true
			return false)
		m_sizeAnimation.step_progress(0.0)
	else:
		m_bShow = false


# PythonWindow.h IsShow
func IsShow() -> bool:
	return m_bShow


# PythonWindow.cpp:195 CWindow::IsRendering
func IsRendering() -> bool:
	if not IsShow():
		return false
	if not m_pParent:
		return true
	return m_pParent.IsRendering()


# PythonWindow.cpp:206 CWindow::__RemoveReserveChildren
func __RemoveReserveChildren() -> void:
	if m_pReserveChildList.is_empty():
		return
	for pWin: CWindow in m_pReserveChildList:
		# std::list::remove removes every equal element
		while m_pChildList.has(pWin):
			m_pChildList.erase(pWin)
	m_pReserveChildList.clear()


# PythonWindow.cpp:219 CWindow::Update
func Update() -> void:
	if not IsShow():
		return
	__RemoveReserveChildren()
	OnUpdate()
	if m_sizeAnimation:
		m_sizeAnimation.step(ms_dwTimerElapsedMilliecond)
	m_isUpdatingChildren = true
	# std::list iteration with `it_next` taken before each child's Update: a child that removes
	# itself is only reserved (DeleteChild), and a child appended while the last one updates is
	# not visited, as in the original.
	var pCur: CWindow = m_pChildList[0] if not m_pChildList.is_empty() else null
	while pCur != null:
		var iIndex: int = m_pChildList.find(pCur)
		var pNext: CWindow = null
		if iIndex >= 0 and iIndex + 1 < m_pChildList.size():
			pNext = m_pChildList[iIndex + 1]
		pCur.Update()
		pCur = pNext
	m_isUpdatingChildren = false


# PythonWindow.cpp:245 CWindow::Render. OnRender runs before this window's own scaling is
# applied, so the scaling reaches the children only, as in the original.
func Render() -> void:
	if not IsShow():
		return
	OnRender()
	var rkState: CStateManager = CStateManager.Instance()
	var currentMat: Transform2D = rkState.GetTransform(CStateManager.D3DTS_WORLD)
	# D3DXMatrixMultiply(&newMat, &currentMat, &m_matScaling): row vectors, so the current
	# world transform applies first and this window's scaling after it.
	var newMat: Transform2D = m_matScaling * currentMat
	rkState.SetTransform(CStateManager.D3DTS_WORLD, newMat)
	if g_bOutlineBoxEnable:
		CPythonGraphic.Instance().SetDiffuseColor(1.0, 1.0, 1.0)
		CPythonGraphic.Instance().RenderBox2d(m_rect.left, m_rect.top, m_rect.right, m_rect.bottom)
	for pChild: CWindow in m_pChildList.duplicate():
		pChild.Render()
	rkState.SetTransform(CStateManager.D3DTS_WORLD, currentMat)


# PythonWindow.cpp:270 CWindow::SetScale
func SetScale(fx: float, fy: float) -> void:
	_CWindow_SetScale(fx, fy)


func _CWindow_SetScale(fx: float, fy: float) -> void:
	m_v2Scale.x = fx
	m_v2Scale.y = fy
	UpdateRect()
	# XMFLOAT2 vCenter(m_x + (m_lWidth / 2), m_y + (m_lHeight / 2)): the local position, not
	# the rect, as in the original.
	var vCenter := Vector2(float(m_x + (m_lWidth / 2)), float(m_y + (m_lHeight / 2)))
	# XMMatrixTransformation2D(center, 0, scale, center, 0, 0): p' = center + scale * (p - center)
	m_matScaling = Transform2D(Vector2(m_v2Scale.x, 0.0), Vector2(0.0, m_v2Scale.y),
			vCenter - vCenter * m_v2Scale)


# PythonWindow.cpp:282 CWindow::OnUpdate
func OnUpdate() -> void:
	if not m_poHandler:
		return
	if not IsShow():
		return
	CallHandler(m_poHandler, "OnUpdate")


# PythonWindow.cpp:297 CWindow::OnRender
func OnRender() -> void:
	if not m_poHandler:
		return
	if not IsShow():
		return
	CallHandler(m_poHandler, "OnRender")


# PythonWindow.cpp:309 CWindow::SetName
func SetName(c_szName: String) -> void:
	m_strName = c_szName


# PythonWindow.h GetName
func GetName() -> String:
	return m_strName


# PythonWindow.cpp:314 CWindow::SetSize
func SetSize(width: int, height: int) -> void:
	m_lWidth = width
	m_lHeight = height
	m_rect.right = m_rect.left + m_lWidth
	m_rect.bottom = m_rect.top + m_lHeight


# PythonWindow.h GetWidth (not virtual; CImageBox hides it)
func GetWidth() -> int:
	return m_lWidth


# PythonWindow.h GetHeight (not virtual; CImageBox hides it)
func GetHeight() -> int:
	return m_lHeight


func _CWindow_GetWidth() -> int:
	return m_lWidth


func _CWindow_GetHeight() -> int:
	return m_lHeight


# PythonWindow.cpp:324 CWindow::SetHorizontalAlign
func SetHorizontalAlign(dwAlign: int) -> void:
	_CWindow_SetHorizontalAlign(dwAlign)


func _CWindow_SetHorizontalAlign(dwAlign: int) -> void:
	m_HorizontalAlign = dwAlign
	UpdateRect()


# PythonWindow.cpp:330 CWindow::SetVerticalAlign
func SetVerticalAlign(dwAlign: int) -> void:
	_CWindow_SetVerticalAlign(dwAlign)


func _CWindow_SetVerticalAlign(dwAlign: int) -> void:
	m_VerticalAlign = dwAlign
	UpdateRect()


# PythonWindow.cpp:336 CWindow::SetPosition
func SetPosition(x: int, y: int) -> void:
	m_x = x
	m_y = y
	UpdateRect()


# PythonWindow.cpp:345 CWindow::GetPosition, returning [x, y]
func GetPosition() -> Array:
	return [m_x, m_y]


func GetPositionX() -> int:
	return m_x


func GetPositionY() -> int:
	return m_y


func GetRect() -> RECT:
	return m_rect


# PythonWindow.cpp:351 CWindow::UpdateRect (the branch without _USE_CPP_RTL_FLIP). The
# parent's width and height are read through `CWindow *`, so an image box's own GetWidth is
# never used here. Integer division truncates as in C.
func UpdateRect() -> int:
	m_rect.top = m_y
	if m_pParent:
		match m_VerticalAlign:
			VERTICAL_ALIGN_BOTTOM:
				m_rect.top = m_pParent.m_lHeight - m_rect.top
			VERTICAL_ALIGN_CENTER:
				m_rect.top = (m_pParent.m_lHeight - m_lHeight) / 2 + m_rect.top
		m_rect.top += m_pParent.m_rect.top
	m_rect.bottom = m_rect.top + m_lHeight

	m_rect.left = m_x
	if m_pParent:
		match m_HorizontalAlign:
			HORIZONTAL_ALIGN_RIGHT:
				m_rect.left = absi(m_pParent.m_lWidth) - m_rect.left
			HORIZONTAL_ALIGN_CENTER:
				m_rect.left = m_pParent.m_lWidth / 2 - m_lWidth / 2 + m_rect.left
		if 0 < m_pParent.m_lWidth:
			m_rect.left += m_pParent.m_rect.left
		else:
			m_rect.left += m_pParent.m_rect.right + absi(m_pParent.m_lWidth)
	m_rect.right = m_rect.left + m_lWidth

	for pChild: CWindow in m_pChildList.duplicate():
		pChild.UpdateRect()

	OnChangePosition()
	return 1


# PythonWindow.cpp:426 CWindow::GetLocalPosition: [rlx - left, rly - top]
func GetLocalPosition(rlx: int, rly: int) -> Array:
	return [rlx - m_rect.left, rly - m_rect.top]


# PythonWindow.cpp:432 CWindow::GetMouseLocalPosition, returning [x, y]
func GetMouseLocalPosition() -> Array:
	var kPos: Array = CWindowManager.Instance().GetMousePosition()
	return [kPos[0] - m_rect.left, kPos[1] - m_rect.top]


# PythonWindow.h GetLimitBias
func GetLimitBias() -> RECT:
	return m_limitBiasRect


# PythonWindow.h SetLimitBias
func SetLimitBias(l: int, r: int, t: int, b: int) -> void:
	m_limitBiasRect.left = l
	m_limitBiasRect.right = r
	m_limitBiasRect.top = t
	m_limitBiasRect.bottom = b


# PythonWindow.cpp:439 CWindow::AddChild
func AddChild(pWin: CWindow) -> void:
	m_pChildList.push_back(pWin)
	pWin.m_pParent = self


# PythonWindow.cpp:449 CWindow::GetRoot
func GetRoot() -> CWindow:
	if m_pParent:
		if m_pParent.IsWindow():
			return m_pParent.GetRoot()
	return self


# PythonWindow.cpp:458 CWindow::GetParent
func GetParent() -> CWindow:
	return m_pParent


func HasParent() -> bool:
	return m_pParent != null


func HasChild() -> bool:
	return not m_pChildList.is_empty()


func GetChildCount() -> int:
	return m_pChildList.size()


# PythonWindow.cpp:465 CWindow::IsChild
func IsChild(pWin: CWindow) -> bool:
	for pChild: CWindow in m_pChildList:
		if pChild == pWin:
			return true
	return false


# PythonWindow.cpp:482 CWindow::DeleteChild
func DeleteChild(pWin: CWindow) -> void:
	if m_isUpdatingChildren:
		m_pReserveChildList.push_back(pWin)
	else:
		while m_pChildList.has(pWin):
			m_pChildList.erase(pWin)


# PythonWindow.cpp:494 CWindow::SetTop
func SetTop(pWin: CWindow) -> void:
	if not pWin.IsFlag(FLAG_FLOAT):
		return
	var itor: int = m_pChildList.find(pWin)
	if -1 != itor:
		m_pChildList.push_back(pWin)
		m_pChildList.remove_at(itor)
		pWin.OnTop()
	else:
		push_error(" CWindow::SetTop - Failed to find child window")


# PythonWindow.cpp:513 CWindow::OnMouseDrag
func OnMouseDrag(lx: int, ly: int) -> void:
	CallHandler(m_poHandler, "OnMouseDrag", [lx, ly])


# PythonWindow.cpp:518 CWindow::OnMoveWindow
func OnMoveWindow(lx: int, ly: int) -> void:
	CallHandler(m_poHandler, "OnMoveWindow", [lx, ly])


# PythonWindow.cpp:523 CWindow::OnSetFocus
func OnSetFocus() -> void:
	CallHandler(m_poHandler, "OnSetFocus")


# PythonWindow.cpp:529 CWindow::OnKillFocus
func OnKillFocus() -> void:
	CallHandler(m_poHandler, "OnKillFocus")


# PythonWindow.cpp:534 CWindow::OnMouseOverIn
func OnMouseOverIn() -> void:
	CallHandler(m_poHandler, "OnMouseOverIn")


# PythonWindow.cpp:539 CWindow::OnMouseOverOut
func OnMouseOverOut() -> void:
	CallHandler(m_poHandler, "OnMouseOverOut")


# PythonWindow.cpp:544 CWindow::OnMouseOver
func OnMouseOver() -> void:
	pass


# PythonWindow.cpp:548 CWindow::OnDrop
func OnDrop() -> void:
	CallHandler(m_poHandler, "OnDrop")


# PythonWindow.cpp:553 CWindow::OnTop
func OnTop() -> void:
	CallHandler(m_poHandler, "OnTop")


# PythonWindow.cpp:558 CWindow::OnIMEUpdate
func OnIMEUpdate() -> void:
	CallHandler(m_poHandler, "OnIMEUpdate")


# PythonWindow.h OnChangePosition
func OnChangePosition() -> void:
	pass


# PythonWindow.cpp:564 CWindow::SetClippingMaskRect (__BL_CLIP_MASK__)
func SetClippingMaskRect(rMask: RECT) -> void:
	m_bEnableMask = true
	m_rMaskRect = RECT.new(rMask.left, rMask.top, rMask.right, rMask.bottom)
	var kChildren: Array = m_pChildList.duplicate()
	kChildren.reverse()
	for pWindow: CWindow in kChildren:
		if pWindow:
			pWindow.SetClippingMaskRect(rMask)


# PythonWindow.cpp:579 CWindow::SetClippingMaskWindow (__BL_CLIP_MASK__)
func SetClippingMaskWindow(pMaskWindow: CWindow) -> void:
	if not pMaskWindow:
		return
	m_bEnableMask = true
	m_pMaskWindow = pMaskWindow
	var kChildren: Array = m_pChildList.duplicate()
	kChildren.reverse()
	for pWindow: CWindow in kChildren:
		if pWindow:
			pWindow.SetClippingMaskWindow(pMaskWindow)


func _ReversedChildren() -> Array:
	var kChildren: Array = m_pChildList.duplicate()
	kChildren.reverse()
	return kChildren


# PythonWindow.cpp:598 CWindow::RunIMETabEvent
func RunIMETabEvent() -> bool:
	if not IsRendering():
		return false
	if OnIMETabEvent():
		return true
	for pWindow: CWindow in _ReversedChildren():
		if pWindow.RunIMETabEvent():
			return true
	return false


# PythonWindow.cpp:618 CWindow::RunIMEReturnEvent
func RunIMEReturnEvent() -> bool:
	if not IsRendering():
		return false
	if OnIMEReturnEvent():
		return true
	for pWindow: CWindow in _ReversedChildren():
		if pWindow.RunIMEReturnEvent():
			return true
	return false


# PythonWindow.cpp:638 CWindow::RunIMEKeyDownEvent
func RunIMEKeyDownEvent(ikey: int) -> bool:
	if not IsRendering():
		return false
	if OnIMEKeyDownEvent(ikey):
		return true
	for pWindow: CWindow in _ReversedChildren():
		if pWindow.RunIMEKeyDownEvent(ikey):
			return true
	return false


# PythonWindow.cpp:658 CWindow::RunKeyDownEvent
func RunKeyDownEvent(ikey: int) -> CWindow:
	if OnKeyDown(ikey):
		return self
	for pWindow: CWindow in _ReversedChildren():
		if pWindow.IsShow():
			var pProcessedWindow: CWindow = pWindow.RunKeyDownEvent(ikey)
			if null != pProcessedWindow:
				return pProcessedWindow
	return null


# PythonWindow.cpp:681 CWindow::RunKeyUpEvent
func RunKeyUpEvent(ikey: int) -> bool:
	if OnKeyUp(ikey):
		return true
	for pWindow: CWindow in _ReversedChildren():
		if pWindow.IsShow():
			if pWindow.RunKeyUpEvent(ikey):
				return true
	return false


# PythonWindow.cpp:699 CWindow::RunPressEscapeKeyEvent: children first, then this window
func RunPressEscapeKeyEvent() -> bool:
	for pWindow: CWindow in _ReversedChildren():
		if pWindow.IsShow():
			if pWindow.RunPressEscapeKeyEvent():
				return true
	if OnPressEscapeKey():
		return true
	return false


# PythonWindow.cpp:717 CWindow::RunPressExitKeyEvent: a hidden child's subtree is still asked
func RunPressExitKeyEvent() -> bool:
	for pWindow: CWindow in _ReversedChildren():
		if pWindow.RunPressExitKeyEvent():
			return true
		if pWindow.IsShow():
			if pWindow.OnPressExitKey():
				return true
	return false


# PythonWindow.cpp:735 CWindow::OnMouseLeftButtonDown
func OnMouseLeftButtonDown() -> bool:
	return _CallLongTrue("OnMouseLeftButtonDown")


# PythonWindow.cpp:745 CWindow::OnMouseLeftButtonUp: always handled
func OnMouseLeftButtonUp() -> bool:
	CallHandler(m_poHandler, "OnMouseLeftButtonUp")
	return true


# PythonWindow.cpp:751 CWindow::OnMouseLeftButtonDoubleClick
func OnMouseLeftButtonDoubleClick() -> bool:
	return _CallLongTrue("OnMouseLeftButtonDoubleClick")


# PythonWindow.cpp:761 CWindow::OnMouseRightButtonDown
func OnMouseRightButtonDown() -> bool:
	return _CallLongTrue("OnMouseRightButtonDown")


# PythonWindow.cpp:771 CWindow::OnMouseRightButtonUp
func OnMouseRightButtonUp() -> bool:
	return _CallLongTrue("OnMouseRightButtonUp")


# PythonWindow.cpp:781 CWindow::OnMouseRightButtonDoubleClick
func OnMouseRightButtonDoubleClick() -> bool:
	return _CallLongTrue("OnMouseRightButtonDoubleClick")


# PythonWindow.cpp:791 CWindow::OnMouseMiddleButtonDown
func OnMouseMiddleButtonDown() -> bool:
	return _CallLongTrue("OnMouseMiddleButtonDown")


# PythonWindow.cpp:801 CWindow::OnMouseMiddleButtonUp
func OnMouseMiddleButtonUp() -> bool:
	return _CallLongTrue("OnMouseMiddleButtonUp")


# PythonWindow.cpp:812 CWindow::OnIMETabEvent
func OnIMETabEvent() -> bool:
	return _CallLongTrue("OnIMETab")


# PythonWindow.cpp:822 CWindow::OnIMEReturnEvent
func OnIMEReturnEvent() -> bool:
	return _CallLongTrue("OnIMEReturn")


# PythonWindow.cpp:832 CWindow::OnIMEKeyDownEvent
func OnIMEKeyDownEvent(ikey: int) -> bool:
	return _CallLongTrue("OnIMEKeyDown", [ikey])


# PythonWindow.cpp:842 CWindow::OnIMEChangeCodePage
func OnIMEChangeCodePage() -> bool:
	return _CallLongTrue("OnIMEChangeCodePage")


# PythonWindow.cpp:852 CWindow::OnIMEOpenCandidateListEvent
func OnIMEOpenCandidateListEvent() -> bool:
	return _CallLongTrue("OnIMEOpenCandidateList")


# PythonWindow.cpp:862 CWindow::OnIMECloseCandidateListEvent
func OnIMECloseCandidateListEvent() -> bool:
	return _CallLongTrue("OnIMECloseCandidateList")


# PythonWindow.cpp:872 CWindow::OnIMEOpenReadingWndEvent
func OnIMEOpenReadingWndEvent() -> bool:
	return _CallLongTrue("OnIMEOpenReadingWnd")


# PythonWindow.cpp:882 CWindow::OnIMECloseReadingWndEvent
func OnIMECloseReadingWndEvent() -> bool:
	return _CallLongTrue("OnIMECloseReadingWnd")


# PythonWindow.cpp:892 CWindow::OnKeyDown
func OnKeyDown(ikey: int) -> bool:
	return _CallLongTrue("OnKeyDown", [ikey])


# PythonWindow.cpp:902 CWindow::OnKeyUp
func OnKeyUp(ikey: int) -> bool:
	return _CallLongTrue("OnKeyUp", [ikey])


# PythonWindow.cpp:912 CWindow::OnPressEscapeKey
func OnPressEscapeKey() -> bool:
	return _CallLongTrue("OnPressEscapeKey")


# PythonWindow.cpp:922 CWindow::OnPressExitKey
func OnPressExitKey() -> bool:
	return _CallLongTrue("OnPressExitKey")


# PythonWindow.h SetColor (virtual, empty)
func SetColor(_dwColor: int) -> void:
	pass


# PythonWindow.h IsWindow
func IsWindow() -> bool:
	return true


# PythonWindow.cpp:934 CWindow::IsIn(long x, long y): the right and bottom edges are inside.
# PythonWindow.cpp:943 CWindow::IsIn(): with no arguments, at the mouse position.
func IsIn(x: Variant = null, y: Variant = null) -> bool:
	if x == null:
		var kPos: Array = CWindowManager.Instance().GetMousePosition()
		return IsIn(kPos[0], kPos[1])
	if x >= m_rect.left and x <= m_rect.right:
		if y >= m_rect.top and y <= m_rect.bottom:
			return true
	return false


# PythonWindow.cpp:951 CWindow::PickWindow. A child with a negative width is searched even when
# the point is outside its rect.
func PickWindow(x: int, y: int) -> CWindow:
	for pWin: CWindow in _ReversedChildren():
		if pWin.IsShow():
			if not pWin.IsFlag(FLAG_IGNORE_SIZE):
				if not pWin.IsIn(x, y):
					if 0 <= pWin.m_lWidth:
						continue
			var pResult: CWindow = pWin.PickWindow(x, y)
			if pResult:
				return pResult
	if IsFlag(FLAG_NOT_PICK):
		return null
	if IsFlag(FLAG_IS_BOARD_WITHOUT_ALPHA):
		return null
	return self


# PythonWindow.cpp:985 CWindow::PickTopWindow
func PickTopWindow(x: int, y: int) -> CWindow:
	for pWin: CWindow in _ReversedChildren():
		if pWin.IsShow():
			if pWin.IsIn(x, y):
				if not pWin.IsFlag(FLAG_NOT_PICK):
					return pWin
	return null


# PythonWindow.h AddFlag
func AddFlag(flag: int) -> void:
	m_dwFlag |= flag


# PythonWindow.h RemoveFlag
func RemoveFlag(flag: int) -> void:
	m_dwFlag &= ~flag


# PythonWindow.h IsFlag
func IsFlag(flag: int) -> bool:
	return (m_dwFlag & flag) != 0
