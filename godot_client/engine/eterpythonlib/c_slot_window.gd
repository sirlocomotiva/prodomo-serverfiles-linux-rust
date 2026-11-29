# PythonSlotWindow.cpp, PythonSlotWindow.h: UI::CSlotWindow, a window of item, skill and
# quick slots, with its nested classes CSlotButton, CCoverButton, CHighLightImage and
# CCoolTimeFinishEffect (inner classes below).
#
# Switches (Locale_inc.h and the client headers), all live in the release build:
# ENABLE_SLOT_WINDOW_EX (the CANT_MOUSE_EVENT and UNUSABLE states), ENABLE_DELETE_COVER_BUTTON,
# __BL_ENABLE_PICKUP_ITEM_EFFECT__ (the new slot effects, the flash), the highlight images
# (ENABLE_ACCE_COSTUME_SYSTEM / ENABLE_CHANGE_LOOK_SYSTEM: CHighLightImage), and the
# per-size active slot effect (ActivateEffect). `__RENDER_SLOT_AREA__` is commented out.
#
# C++ `BOOL GetSlotPointer(DWORD, TSlot **)` and the other out-parameter lookups answer the
# TSlot or null here. `ClearSlot(TSlot *)`, the overload of `ClearSlot(DWORD)`, is
# `_ClearSlot(pSlot)`, since GDScript has no overloads.
#
# A DWORD stays an `int`; a value the original compares as a DWORD is masked to 32 bits where a
# negative int from Python could reach it.
class_name CSlotWindow
extends CWindow

# PythonSlotWindow.h:10
const ITEM_WIDTH := 32
const ITEM_HEIGHT := 32
const SLOT_NUMBER_NONE := 0xffffffff

# PythonSlotWindow.h:18 ESlotStyle
const SLOT_STYLE_NONE := 0
const SLOT_STYLE_PICK_UP := 1
const SLOT_STYLE_SELECT := 2

# PythonSlotWindow.h:26 ESlotColor
const COLOR_TYPE_ORANGE := 0
const COLOR_TYPE_WHITE := 1
const COLOR_TYPE_RED := 2
const COLOR_TYPE_GREEN := 3
const COLOR_TYPE_YELLOW := 4
const COLOR_TYPE_SKY := 5
const COLOR_TYPE_PINK := 6
const COLOR_TYPE_BLUE := 7
const COLOR_TYPE_DARK_BLUE := 8
const COLOR_TYPE_PURPLE := 9
const COLOR_TYPE_GRAY := 10
const COLOR_TYPE_SILVER := 11
const COLOR_TYPE_MAX := 12

# PythonSlotWindow.h:44 ESlotHilight
const HILIGHTSLOT_ACCE := 0
const HILIGHTSLOT_CHANGE_LOOK := 1
const HILIGHTSLOT_AURA := 2
const HILIGHTSLOT_CUBE := 3
const HILIGHTSLOT_MAX := 4

# PythonSlotWindow.h:55 ESlotState
const SLOT_STATE_LOCK := (1 << 0)
const SLOT_STATE_CANT_USE := (1 << 1)
const SLOT_STATE_DISABLE := (1 << 2)
const SLOT_STATE_ALWAYS_RENDER_COVER := (1 << 3)
const SLOT_STATE_CANT_MOUSE_EVENT := (1 << 4)
const SLOT_STATE_UNUSABLE := (1 << 5)


# PythonSlotWindow.h:84 SSlot (TSlot). A reference type, as the grid keeps pointers to the
# list's elements (m_SlotVector).
class TSlot:
	extends RefCounted
	var dwState: int = 0
	var dwSlotNumber: int = 0
	var dwCenterSlotNumber: int = 0
	var dwItemIndex: int = 0
	var isItem: bool = false
	var dwItemID: int = 0
	# CoolTime
	var fCoolTime: float = 0.0
	var fStartCoolTime: float = 0.0
	# Toggle
	var bActive: bool = false
	var ixPosition: int = 0
	var iyPosition: int = 0
	var ixCellSize: int = 0
	var iyCellSize: int = 0
	var byxPlacedItemSize: int = 1
	var byyPlacedItemSize: int = 1
	var pInstance: CGraphicImageInstance = null
	var pNumberLine: CNumberLine = null
	var bRenderBaseSlotImage: bool = true
	var pCoverButton: CCoverButton = null
	var pSlotButton: CSlotButton = null
	var pSignImage: CImageBox = null
	var pFinishCoolTimeEffect: CAniImageBox = null
	# std::array<std::shared_ptr<CAniImageBox>, 3> (__BL_ENABLE_PICKUP_ITEM_EFFECT__)
	var pNewSlotEffect: Array = [null, null, null]
	var bFlashEffect: bool = false
	# CAniImageBox * pActiveSlotEffect[3]
	var pActiveSlotEffect: Array = [null, null, null]
	var bEnableHighLight: bool = false
	var pHighLightImage: CHighLightImage = null


# PythonSlotWindow.cpp:11 CSlotWindow::CSlotButton. C++ declares its own `m_pParent`, hiding
# CWindow's; GDScript cannot redeclare a member, so it is `m_pSlotWindow`, held weakly.
class CSlotButton:
	extends CButton

	# ESlotButtonType
	const SLOT_BUTTON_TYPE_PLUS := 0
	const SLOT_BUTTON_TYPE_COVER := 1

	var m_dwSlotButtonType: int = SLOT_BUTTON_TYPE_PLUS
	var m_dwSlotNumber: int = 0
	var m_pSlotWindow: WeakRef = null

	# PythonSlotWindow.cpp:21 CSlotButton::CSlotButton
	func _init(dwType: int = SLOT_BUTTON_TYPE_PLUS, dwSlotNumber: int = 0,
			pParent: CWindow = null) -> void:
		super(null)
		m_dwSlotButtonType = dwType
		m_dwSlotNumber = dwSlotNumber
		m_pSlotWindow = weakref(pParent) if pParent else null

	func _Parent() -> CSlotWindow:
		if m_pSlotWindow == null:
			return null
		return m_pSlotWindow.get_ref() as CSlotWindow

	# `CButton::OnMouseLeftButtonDown()` called by name from this class and its subclass.
	func _CButton_OnMouseLeftButtonDown() -> bool:
		return super.OnMouseLeftButtonDown()

	# `CButton::OnMouseLeftButtonUp()` called by name from the subclass.
	func _CButton_OnMouseLeftButtonUp() -> bool:
		return super.OnMouseLeftButtonUp()

	# PythonSlotWindow.cpp:31 CSlotButton::OnMouseLeftButtonDown
	func OnMouseLeftButtonDown() -> bool:
		if not IsEnable():
			return true
		if CWindowManager.Instance().IsAttaching():
			return true
		m_isPressed = true
		Down()
		return true

	# PythonSlotWindow.cpp:43 CSlotButton::OnMouseLeftButtonUp. It leaves m_isPressed set, as
	# the original does.
	func OnMouseLeftButtonUp() -> bool:
		if not IsEnable():
			return true
		if not IsPressed():
			return true
		if IsIn():
			SetCurrentVisual(m_overVisual)
		else:
			SetCurrentVisual(m_upVisual)
		var pParent: CSlotWindow = _Parent()
		if pParent:
			pParent.OnPressedSlotButton(m_dwSlotButtonType, m_dwSlotNumber)
		return true

	# PythonSlotWindow.cpp:60 CSlotButton::OnMouseOverIn
	func OnMouseOverIn() -> void:
		if IsEnable():
			SetCurrentVisual(m_overVisual)
		var pParent: CSlotWindow = _Parent()
		if not pParent:
			return
		if pParent.OnOverInItem(m_dwSlotNumber) == false:
			pParent.OnOverInEmptySlot(m_dwSlotNumber)

	# PythonSlotWindow.cpp:74 CSlotButton::OnMouseOverOut
	func OnMouseOverOut() -> void:
		if IsEnable():
			SetUp()
			SetCurrentVisual(m_upVisual)
		var pParent: CSlotWindow = _Parent()
		if not pParent:
			return
		pParent.OnOverOutItem()
		pParent.OnOverOutEmptySlot()


# PythonSlotWindow.cpp:96 CSlotWindow::CCoverButton
class CCoverButton:
	extends CSlotButton

	var m_bLeftButtonEnable: bool = true
	var m_bRightButtonEnable: bool = true

	# PythonSlotWindow.cpp:99 CCoverButton::CCoverButton
	func _init(dwType: int = SLOT_BUTTON_TYPE_COVER, dwSlotNumber: int = 0,
			pParent: CWindow = null) -> void:
		super(dwType, dwSlotNumber, pParent)
		m_bLeftButtonEnable = true
		m_bRightButtonEnable = true

	# PythonSlotWindow.cpp:108 CCoverButton::SetLeftButtonEnable
	func SetLeftButtonEnable(bEnable: bool) -> void:
		m_bLeftButtonEnable = bEnable

	# PythonSlotWindow.cpp:112 CCoverButton::SetRightButtonEnable
	func SetRightButtonEnable(bEnable: bool) -> void:
		m_bRightButtonEnable = bEnable

	# PythonSlotWindow.cpp:117 CCoverButton::OnRender: drawn by the slot window (RenderButton)
	func OnRender() -> void:
		pass

	# PythonSlotWindow.cpp:121 CCoverButton::RenderButton: CButton::OnRender
	func RenderButton() -> void:
		super.OnRender()

	# PythonSlotWindow.cpp:126 CCoverButton::OnMouseLeftButtonDown
	func OnMouseLeftButtonDown() -> bool:
		if not IsEnable():
			return true
		if m_bLeftButtonEnable:
			_CButton_OnMouseLeftButtonDown()
		else:
			var pParent: CSlotWindow = _Parent()
			if pParent:
				pParent.OnMouseLeftButtonDown()
		return true

	# PythonSlotWindow.cpp:140 CCoverButton::OnMouseLeftButtonUp
	func OnMouseLeftButtonUp() -> bool:
		if not IsEnable():
			return true
		var pParent: CSlotWindow = _Parent()
		if m_bLeftButtonEnable:
			_CButton_OnMouseLeftButtonUp()
			if pParent:
				pParent.OnMouseLeftButtonDown()
		else:
			if pParent:
				pParent.OnMouseLeftButtonUp()
		return true

	# PythonSlotWindow.cpp:156 CCoverButton::OnMouseRightButtonDown
	func OnMouseRightButtonDown() -> bool:
		if not IsEnable():
			return true
		if m_bRightButtonEnable:
			_CButton_OnMouseLeftButtonDown()
		return true

	# PythonSlotWindow.cpp:164 CCoverButton::OnMouseRightButtonUp
	func OnMouseRightButtonUp() -> bool:
		if not IsEnable():
			return true
		var pParent: CSlotWindow = _Parent()
		if pParent:
			pParent.OnMouseRightButtonDown()
		if m_bRightButtonEnable:
			_CButton_OnMouseLeftButtonUp()
		return true


# PythonSlotWindow.cpp:184 CSlotWindow::CHighLightImage. Its own `m_pParent` is
# `m_pSlotWindow`, as in CSlotButton.
class CHighLightImage:
	extends CExpandedImageBox

	var m_pSlotWindow: WeakRef = null
	var m_dwSlotNumber: int = 0
	var m_Color: Color = Color(1.0, 1.0, 1.0, 1.0)
	var m_bAlphaGlow: bool = false
	var m_fCurAlpha: float = 1.0
	var m_fCurRot: float = 0.0
	var m_fRotSpeed: float = 0.0
	var m_fAlphaSpeed: float = 0.0

	# PythonSlotWindow.cpp:187 CHighLightImage::CHighLightImage
	func _init(pParent: CWindow = null, dwSlotNumber: int = 0) -> void:
		super(null)
		m_pSlotWindow = weakref(pParent) if pParent else null
		m_dwSlotNumber = dwSlotNumber
		m_bAlphaGlow = false
		m_fCurAlpha = 1.0
		m_fCurRot = 0.0
		m_fRotSpeed = 0.0
		m_fAlphaSpeed = 0.0

	func _Parent() -> CSlotWindow:
		if m_pSlotWindow == null:
			return null
		return m_pSlotWindow.get_ref() as CSlotWindow

	# PythonSlotWindow.cpp:200 CHighLightImage::SetColor: the RGB of a DWORD and the given alpha
	func SetColor(dwColor: int, fCurAlpha: float = 1.0) -> void:
		var f: float = 1.0 / 255.0
		var r: float = f * float((dwColor >> 16) & 0xff)
		var g: float = f * float((dwColor >> 8) & 0xff)
		var b: float = f * float((dwColor >> 0) & 0xff)
		var a: float = fCurAlpha
		m_Color = Color(r, g, b, a)
		SetDiffuseColor(m_Color.r, m_Color.g, m_Color.b, m_Color.a)

	# PythonSlotWindow.cpp:211 CHighLightImage::SetRotationSpeed
	func SetRotationSpeed(fSpeed: float) -> void:
		m_fRotSpeed = fSpeed

	# PythonSlotWindow.cpp:215 CHighLightImage::SetAlphaSpeed
	func SetAlphaSpeed(fSpeed: float, fCurAlpha: float = 1.0) -> void:
		m_fCurAlpha = fCurAlpha
		if fSpeed > 0.0 and fSpeed < 1.0:
			m_bAlphaGlow = true
			m_fAlphaSpeed = fSpeed

	# PythonSlotWindow.cpp:224 CHighLightImage::OnMouseLeftButtonDown
	func OnMouseLeftButtonDown() -> bool:
		var pParent: CSlotWindow = _Parent()
		if pParent:
			pParent.OnMouseLeftButtonDown()
		return true

	# PythonSlotWindow.cpp:229 CHighLightImage::OnMouseLeftButtonUp
	func OnMouseLeftButtonUp() -> bool:
		var pParent: CSlotWindow = _Parent()
		if pParent:
			pParent.OnMouseLeftButtonUp()
		return true

	# PythonSlotWindow.cpp:234 CHighLightImage::OnMouseRightButtonDown
	func OnMouseRightButtonDown() -> bool:
		var pParent: CSlotWindow = _Parent()
		if pParent:
			pParent.OnMouseRightButtonDown()
		return true

	# PythonSlotWindow.cpp:239 CHighLightImage::OnMouseLeftButtonDoubleClick
	func OnMouseLeftButtonDoubleClick() -> bool:
		var pParent: CSlotWindow = _Parent()
		if pParent:
			pParent.OnMouseLeftButtonDoubleClick()
		return true

	# PythonSlotWindow.cpp:244 CHighLightImage::OnMouseOverIn
	func OnMouseOverIn() -> void:
		var pParent: CSlotWindow = _Parent()
		if not pParent:
			return
		var pSlot: TSlot = pParent.GetSlotPointer(m_dwSlotNumber)
		if pSlot:
			if pSlot.isItem:
				pParent.OnOverInItem(m_dwSlotNumber)
			else:
				pParent.OnOverIn(m_dwSlotNumber)

	# PythonSlotWindow.cpp:255 CHighLightImage::OnMouseOverOut
	func OnMouseOverOut() -> void:
		var pParent: CSlotWindow = _Parent()
		if not pParent:
			return
		var pSlot: TSlot = pParent.GetSlotPointer(m_dwSlotNumber)
		if pSlot:
			if pSlot.isItem:
				pParent.OnOverOutItem()
			else:
				pParent.OnOverOut()

	# PythonSlotWindow.cpp:266 CHighLightImage::OnUpdate. It replaces CExpandedImageBox's.
	func OnUpdate() -> void:
		if IsShow():
			if m_bAlphaGlow and m_fAlphaSpeed != 0.0:
				if m_fCurAlpha < 0.0 or m_fCurAlpha >= 1.0:
					m_fAlphaSpeed = -m_fAlphaSpeed
				m_fCurAlpha += m_fAlphaSpeed
				SetDiffuseColor(m_Color.r, m_Color.g, m_Color.b, m_fCurAlpha)
			if m_fRotSpeed != 0.0:
				if m_fCurRot == 360.0:
					m_fCurRot = 0.0
				else:
					m_fCurRot += m_fRotSpeed
				SetRotation(m_fCurRot)


# PythonSlotWindow.cpp:304 CSlotWindow::CCoolTimeFinishEffect. Its constructor sets CWindow's
# m_pParent to the slot window without adding it as a child: the slot window draws it.
class CCoolTimeFinishEffect:
	extends CAniImageBox

	var m_dwSlotIndex: int = 0

	# PythonSlotWindow.cpp:307 CCoolTimeFinishEffect::CCoolTimeFinishEffect
	func _init(pParent: CWindow = null, dwSlotIndex: int = 0) -> void:
		super(null)
		m_pParent = pParent
		m_dwSlotIndex = dwSlotIndex

	# PythonSlotWindow.cpp:316 CCoolTimeFinishEffect::OnEndFrame
	func OnEndFrame() -> void:
		if m_pParent:
			(m_pParent as CSlotWindow).ReserveDestroyCoolTimeFinishEffect(m_dwSlotIndex)


# OnRender's function statics (__BL_ENABLE_PICKUP_ITEM_EFFECT__): one flash alpha shared by every
# slot of every slot window, stepped once per slot drawn.
static var s_bGrowing: bool = false
static var s_fAlpha: float = 1.0

var m_dwSlotType: int = 0
var m_dwSlotStyle: int = SLOT_STYLE_PICK_UP
var m_dwSelectedSlotIndexList: Array[int] = []
var m_SlotList: Array[TSlot] = []
var m_dwToolTipSlotNumber: int = SLOT_NUMBER_NONE
var m_isUseMode: bool = false
var m_isUsableItem: bool = false
var m_pBaseImageInstance: CGraphicImageInstance = null
var m_pToggleSlotImage: CImageBox = null
var m_pSlotActiveEffect: CAniImageBox = null
var m_ReserveDestroyEffectDeque: Array[int] = []


# PythonSlotWindow.cpp:2209 CSlotWindow::CSlotWindow
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	__Initialize()


# PythonSlotWindow.cpp:2214 CSlotWindow::~CSlotWindow runs Destroy when the window is deleted.
# CWindowManager::DestroyWindow's Clear is the last call a window gets here (a RefCounted has no
# destructor that runs while its children and count lines still point back at it), so Destroy
# runs there.
func Clear() -> void:
	super.Clear()
	Destroy()


# PythonSlotWindow.cpp:1995 CSlotWindow::Type
static func Type() -> int:
	return "CSlotWindow".hash()


# PythonSlotWindow.cpp:2001 CSlotWindow::OnIsType
func OnIsType(dwType: int) -> bool:
	if CSlotWindow.Type() == dwType:
		return true
	return super.OnIsType(dwType)


# Set & Append

# PythonSlotWindow.cpp:331 CSlotWindow::SetSlotType
func SetSlotType(dwType: int) -> void:
	m_dwSlotType = dwType


# PythonSlotWindow.cpp:336 CSlotWindow::SetSlotStyle
func SetSlotStyle(dwStyle: int) -> void:
	m_dwSlotStyle = dwStyle


# PythonSlotWindow.cpp:341 CSlotWindow::AppendSlot
func AppendSlot(dwIndex: int, ixPosition: int, iyPosition: int, ixCellSize: int,
		iyCellSize: int) -> void:
	var Slot := TSlot.new()
	Slot.pInstance = null
	Slot.pNumberLine = null
	Slot.pCoverButton = null
	Slot.pSlotButton = null
	Slot.pSignImage = null
	Slot.pHighLightImage = null
	Slot.pFinishCoolTimeEffect = null
	Slot.pNewSlotEffect = [null, null, null]
	Slot.bFlashEffect = false
	Slot.pActiveSlotEffect = [null, null, null]
	_ClearSlot(Slot)
	Slot.dwSlotNumber = dwIndex
	Slot.dwCenterSlotNumber = dwIndex
	Slot.ixPosition = ixPosition
	Slot.iyPosition = iyPosition
	Slot.ixCellSize = ixCellSize
	Slot.iyCellSize = iyCellSize
	m_SlotList.push_back(Slot)


# PythonSlotWindow.cpp:374 CSlotWindow::SetCoverButton
func SetCoverButton(dwIndex: int, c_szUpImageName: String, c_szOverImageName: String,
		c_szDownImageName: String, c_szDisableImageName: String, bLeftButtonEnable: bool,
		bRightButtonEnable: bool) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if not pSlot.pCoverButton:
		pSlot.pCoverButton = CCoverButton.new(CSlotButton.SLOT_BUTTON_TYPE_COVER,
				pSlot.dwSlotNumber, self)
		CWindowManager.Instance().SetParent(pSlot.pCoverButton, self)
	var rpCoverButton: CCoverButton = pSlot.pCoverButton
	rpCoverButton.SetLeftButtonEnable(bLeftButtonEnable)
	rpCoverButton.SetRightButtonEnable(bRightButtonEnable)
	rpCoverButton.SetUpVisual(c_szUpImageName)
	rpCoverButton.SetOverVisual(c_szOverImageName)
	rpCoverButton.SetDownVisual(c_szDownImageName)
	rpCoverButton.SetDisableVisual(c_szDisableImageName)
	rpCoverButton.Enable()
	rpCoverButton.Show()
	# NOTE: the cover button must not hide the plus button.
	if pSlot.pSlotButton:
		SetTop(pSlot.pSlotButton)


# PythonSlotWindow.cpp:404 CSlotWindow::EnableCoverButton
func EnableCoverButton(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if not pSlot.pCoverButton:
		return
	pSlot.pCoverButton.Enable()


# PythonSlotWindow.cpp:416 CSlotWindow::DisableCoverButton
func DisableCoverButton(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if not pSlot.pCoverButton:
		return
	pSlot.pCoverButton.Disable()


# PythonSlotWindow.cpp:429 CSlotWindow::SetCanMouseEventSlot (ENABLE_SLOT_WINDOW_EX)
func SetCanMouseEventSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.dwState &= ~SLOT_STATE_CANT_MOUSE_EVENT


# PythonSlotWindow.cpp:439 CSlotWindow::SetCantMouseEventSlot (ENABLE_SLOT_WINDOW_EX)
func SetCantMouseEventSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.dwState |= SLOT_STATE_CANT_MOUSE_EVENT


# PythonSlotWindow.cpp:449 CSlotWindow::SetUsableSlotOnTopWnd (ENABLE_SLOT_WINDOW_EX)
func SetUsableSlotOnTopWnd(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.dwState &= ~SLOT_STATE_UNUSABLE


# PythonSlotWindow.cpp:459 CSlotWindow::SetUnusableSlotOnTopWnd (ENABLE_SLOT_WINDOW_EX)
func SetUnusableSlotOnTopWnd(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.dwState |= SLOT_STATE_UNUSABLE


# PythonSlotWindow.cpp:471 CSlotWindow::DeleteCoverButton (ENABLE_DELETE_COVER_BUTTON)
func DeleteCoverButton(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if not pSlot.pCoverButton:
		return
	CWindowManager.Instance().DestroyWindow(pSlot.pCoverButton)
	pSlot.pCoverButton = null


# PythonSlotWindow.cpp:485 CSlotWindow::SetAlwaysRenderCoverButton
func SetAlwaysRenderCoverButton(dwIndex: int, bAlwaysRender: bool = false) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if bAlwaysRender:
		pSlot.dwState |= SLOT_STATE_ALWAYS_RENDER_COVER
	else:
		pSlot.dwState &= ~SLOT_STATE_ALWAYS_RENDER_COVER


# PythonSlotWindow.cpp:497 CSlotWindow::ShowSlotBaseImage
func ShowSlotBaseImage(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.bRenderBaseSlotImage = true


# PythonSlotWindow.cpp:506 CSlotWindow::HideSlotBaseImage
func HideSlotBaseImage(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.bRenderBaseSlotImage = false


# PythonSlotWindow.cpp:515 CSlotWindow::IsDisableCoverButton. It answers CButton::IsDisable,
# which is TRUE for an enabled button (the Quirk recorded in c_button.gd).
func IsDisableCoverButton(dwIndex: int) -> bool:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return false
	if not pSlot.pCoverButton:
		return false
	return pSlot.pCoverButton.IsDisable()


# PythonSlotWindow.cpp:527 CSlotWindow::SetSlotBaseImage
func SetSlotBaseImage(c_szFileName: String, fr: float, fg: float, fb: float, fa: float) -> void:
	__CreateBaseImage(c_szFileName, fr, fg, fb, fa)


# PythonSlotWindow.cpp:532 CSlotWindow::AppendSlotButton
func AppendSlotButton(c_szUpImageName: String, c_szOverImageName: String,
		c_szDownImageName: String) -> void:
	for rSlot: TSlot in m_SlotList:
		if not rSlot.pSlotButton:
			rSlot.pSlotButton = CSlotButton.new(CSlotButton.SLOT_BUTTON_TYPE_PLUS,
					rSlot.dwSlotNumber, self)
			rSlot.pSlotButton.AddFlag(FLAG_FLOAT)
			CWindowManager.Instance().SetParent(rSlot.pSlotButton, self)
		var rpSlotButton: CSlotButton = rSlot.pSlotButton
		rpSlotButton.SetUpVisual(c_szUpImageName)
		rpSlotButton.SetOverVisual(c_szOverImageName)
		rpSlotButton.SetDownVisual(c_szDownImageName)
		rpSlotButton.SetPosition(rSlot.ixPosition + 1, rSlot.iyPosition + 19)
		rpSlotButton.Hide()


# PythonSlotWindow.cpp:553 CSlotWindow::AppendRequirementSignImage
func AppendRequirementSignImage(c_szImageName: String) -> void:
	for rSlot: TSlot in m_SlotList:
		if not rSlot.pSignImage:
			rSlot.pSignImage = CImageBox.new(null)
			CWindowManager.Instance().SetParent(rSlot.pSignImage, self)
		rSlot.pSignImage.LoadImage(c_szImageName)
		rSlot.pSignImage.Hide()


# PythonSlotWindow.cpp:571 CSlotWindow::HasSlot
func HasSlot(dwIndex: int) -> bool:
	return GetSlotPointer(dwIndex) != null


# PythonSlotWindow.cpp:580 CSlotWindow::SetSlot. `pImage` is the CGraphicImage the item module
# hands out (may be null); `diffuseColor` is the D3DXCOLOR wndMgr built.
func SetSlot(dwIndex: int, dwVirtualNumber: int, byWidth: int, byHeight: int, pImage: Variant,
		diffuseColor: Color) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if pSlot.isItem:
		if pSlot.dwItemIndex == dwVirtualNumber:
			pSlot.dwState = 0
			pSlot.isItem = true
			if pSlot.pHighLightImage and pSlot.bEnableHighLight:
				pSlot.pHighLightImage.Show()
			if pImage and pSlot.pInstance:
				pSlot.pInstance.SetImagePointer(pImage)
			return
	_ClearSlot(pSlot)
	pSlot.dwState = 0
	pSlot.isItem = true
	pSlot.dwItemIndex = dwVirtualNumber
	if pImage:
		pSlot.pInstance = CGraphicImageInstance.New()
		pSlot.pInstance.SetDiffuseColor(diffuseColor.r, diffuseColor.g, diffuseColor.b,
				diffuseColor.a)
		pSlot.pInstance.SetImagePointer(pImage)
	# BYTE byWidth, byHeight
	pSlot.byxPlacedItemSize = byWidth & 0xff
	pSlot.byyPlacedItemSize = byHeight & 0xff
	if pSlot.pCoverButton:
		pSlot.pCoverButton.Show()
	if pSlot.pHighLightImage and pSlot.bEnableHighLight:
		pSlot.pHighLightImage.Show()


# PythonSlotWindow.cpp:634 CSlotWindow::SetCardSlot
func SetCardSlot(dwIndex: int, dwVirtualNumber: int, byWidth: int, byHeight: int,
		c_szFileName: String, diffuseColor: Color) -> void:
	var pImage: Variant = CResourceManager.Instance().GetResourcePointer(c_szFileName)
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if pSlot.isItem:
		if pSlot.dwItemIndex == dwVirtualNumber:
			pSlot.dwState = 0
			pSlot.isItem = true
			if pImage and pSlot.pInstance:
				pSlot.pInstance.SetImagePointer(pImage)
			return
	_ClearSlot(pSlot)
	pSlot.dwState = 0
	pSlot.isItem = true
	pSlot.dwItemIndex = dwVirtualNumber
	if pImage:
		pSlot.pInstance = CGraphicImageInstance.New()
		pSlot.pInstance.SetImagePointer(pImage)
		pSlot.pInstance.SetDiffuseColor(diffuseColor.r, diffuseColor.g, diffuseColor.b,
				diffuseColor.a)
	pSlot.byxPlacedItemSize = byWidth & 0xff
	pSlot.byyPlacedItemSize = byHeight & 0xff


# `_snprintf("%d", DWORD)`: the DWORD printed as a signed 32-bit int.
static func _FormatDword(dwValue: int) -> String:
	var iValue: int = dwValue & 0xffffffff
	if iValue >= 0x80000000:
		iValue -= 0x100000000
	return "%d" % iValue


# The CNumberLine a count is drawn with (PythonSlotWindow.cpp:699-705, :745-751): the
# CNumberLine(CWindow *) overload, parented but not a child.
func _GetNumberLine(pSlot: TSlot) -> CNumberLine:
	if not pSlot.pNumberLine:
		var pNumberLine := CNumberLine.new(null, self)
		pNumberLine.SetHorizontalAlign(CNumberLine.HORIZONTAL_ALIGN_RIGHT)
		pNumberLine.Show()
		pSlot.pNumberLine = pNumberLine
	return pSlot.pNumberLine


# PythonSlotWindow.cpp:680 CSlotWindow::SetSlotCount. `dwCount <= 0` on a DWORD is `== 0`.
func SetSlotCount(dwIndex: int, dwCount: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if (dwCount & 0xffffffff) == 0:
		if pSlot.pNumberLine:
			pSlot.pNumberLine = null
	else:
		var szCount: String = _FormatDword(dwCount)
		_GetNumberLine(pSlot).SetNumber(szCount)


# PythonSlotWindow.cpp:711 CSlotWindow::SetSlotCountNew: grade 1 is "m<count>", grade 2
# "g<count>", grade 3 "p".
# Defect fix (ADR-0008): legacy leaves `szCount` uninitialised for any other grade and draws
# whatever the stack held; here such a grade draws the empty string.
func SetSlotCountNew(dwIndex: int, dwGrade: int, dwCount: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if (dwCount & 0xffffffff) == 0:
		if pSlot.pNumberLine:
			pSlot.pNumberLine = null
	else:
		var szCount: String = ""
		match dwGrade & 0xffffffff:
			0:
				szCount = _FormatDword(dwCount)
			1:
				szCount = "m" + _FormatDword(dwCount)
			2:
				szCount = "g" + _FormatDword(dwCount)
			3:
				szCount = "p"
		_GetNumberLine(pSlot).SetNumber(szCount)


# PythonSlotWindow.cpp:758 CSlotWindow::GetNewSlotColor. `D3DXCOLOR(DWORD)` takes the alpha
# from the top byte, which these constants leave 0; the effect is drawn in screen mode, which
# does not read the alpha. Quirk kept.
# Defect fix (ADR-0008): legacy answers 0x800080 (purple) for COLOR_TYPE_GRAY, a copy of the
# purple line; gray is 0x808080 here.
func GetNewSlotColor(blType: int) -> Color:
	match blType:
		COLOR_TYPE_ORANGE:
			return _D3DXCOLOR(0xFFA500)
		COLOR_TYPE_WHITE:
			return _D3DXCOLOR(0xFFFFFF)
		COLOR_TYPE_RED:
			return _D3DXCOLOR(0xFF0000)
		COLOR_TYPE_GREEN:
			return _D3DXCOLOR(0x008000)
		COLOR_TYPE_YELLOW:
			return _D3DXCOLOR(0xFFFF00)
		COLOR_TYPE_SKY:
			return _D3DXCOLOR(0x87CEFA)
		COLOR_TYPE_PINK:
			return _D3DXCOLOR(0xFFC0CB)
		COLOR_TYPE_BLUE:
			return _D3DXCOLOR(0x0000FF)
		COLOR_TYPE_DARK_BLUE:
			return _D3DXCOLOR(0x00008B)
		COLOR_TYPE_PURPLE:
			return _D3DXCOLOR(0x800080)
		COLOR_TYPE_GRAY:
			return _D3DXCOLOR(0x808080)
		COLOR_TYPE_SILVER:
			return _D3DXCOLOR(0xC0C0C0)
	return Color(1.0, 1.0, 1.0, 1.0)


# D3DXCOLOR(DWORD argb)
static func _D3DXCOLOR(dw: int) -> Color:
	var f: float = 1.0 / 255.0
	return Color(f * float((dw >> 16) & 0xff), f * float((dw >> 8) & 0xff),
			f * float(dw & 0xff), f * float((dw >> 24) & 0xff))


# PythonSlotWindow.cpp:791 CSlotWindow::SetNewSlotDiffuseColor
func SetNewSlotDiffuseColor(dwIndex: int, blType: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	var color: Color = GetNewSlotColor(blType)
	for NewSlotEffect: Variant in pSlot.pNewSlotEffect:
		if NewSlotEffect == null:
			continue
		var vecImage: Array = NewSlotEffect.GetImageVector()
		if vecImage.is_empty():
			continue
		for SlotImage: Variant in vecImage:
			if SlotImage == null or SlotImage.IsEmpty():
				continue
			SlotImage.SetDiffuseColor(color.r, color.g, color.b, color.a)


# PythonSlotWindow.cpp:817 CSlotWindow::ActivateNewSlot: one effect per item height, the one
# for this item's height shown.
func ActivateNewSlot(dwSlotIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwSlotIndex)
	if not pSlot:
		return
	for i in range(pSlot.pNewSlotEffect.size()):
		if pSlot.pNewSlotEffect[i] == null:
			var NewSlotEffect := CAniImageBox.new(null)
			for j in range(13):
				var buf: String
				if i == 0:
					buf = "d:/ymir work/ui/public/slotactiveeffect/%02d.sub" % j
				else:
					buf = "d:/ymir work/ui/public/slotactiveeffect/slot%d/%02d.sub" % [i + 1, j]
				NewSlotEffect.AppendImage(buf)
				NewSlotEffect.SetRenderingMode(
						CGraphicExpandedImageInstance.RENDERING_MODE_SCREEN)
			pSlot.pNewSlotEffect[i] = NewSlotEffect
		if i == (pSlot.byyPlacedItemSize - 1):
			pSlot.pNewSlotEffect[i].Show()
		else:
			pSlot.pNewSlotEffect[i].Hide()


# PythonSlotWindow.cpp:850 CSlotWindow::DeactivateNewSlot
func DeactivateNewSlot(dwSlotIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwSlotIndex)
	if not pSlot:
		return
	for NewSlotEffect: Variant in pSlot.pNewSlotEffect:
		if NewSlotEffect:
			NewSlotEffect.Hide()
	# Clear
	SetNewSlotDiffuseColor(dwSlotIndex, COLOR_TYPE_MAX)
	SetNewSlotFlashEffect(dwSlotIndex, false)


# PythonSlotWindow.cpp:865 CSlotWindow::SetNewSlotFlashEffect
func SetNewSlotFlashEffect(dwSlotIndex: int, bActive: bool) -> void:
	var pSlot: TSlot = GetSlotPointer(dwSlotIndex)
	if not pSlot:
		return
	pSlot.bFlashEffect = bActive


# PythonSlotWindow.cpp:876 CSlotWindow::SetSlotCoolTime
func SetSlotCoolTime(dwIndex: int, fCoolTime: float, fElapsedTime: float = 0.0) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.fCoolTime = fCoolTime
	pSlot.fStartCoolTime = CTimer.Instance().GetCurrentSecond() - fElapsedTime


# PythonSlotWindow.cpp:888 CSlotWindow::AppendHighLightImage
func AppendHighLightImage(dwIndex: int, c_sImageName: String, fAlphaSpeed: float = 0.0,
		fRotationSpeed: float = 0.0, fCurAlpha: float = 1.0, dwDiffuse: int = 0xffffffff) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if not pSlot.pHighLightImage:
		pSlot.pHighLightImage = CHighLightImage.new(self, pSlot.dwSlotNumber)
		CWindowManager.Instance().SetParent(pSlot.pHighLightImage, self)
	var rpHighLightImage: CHighLightImage = pSlot.pHighLightImage
	rpHighLightImage.LoadImage(c_sImageName)
	rpHighLightImage.SetColor(dwDiffuse, fCurAlpha)
	rpHighLightImage.SetAlphaSpeed(fAlphaSpeed, fCurAlpha)
	rpHighLightImage.SetRotationSpeed(fRotationSpeed)
	rpHighLightImage.SetRenderingMode(CGraphicExpandedImageInstance.RENDERING_MODE_NORMAL)
	rpHighLightImage.Hide()


# PythonSlotWindow.cpp:910 CSlotWindow::EnableHighLightImage
func EnableHighLightImage(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if not pSlot.pHighLightImage:
		return
	pSlot.bEnableHighLight = true
	pSlot.pHighLightImage.Show()


# PythonSlotWindow.cpp:923 CSlotWindow::DisableHighLightImage
func DisableHighLightImage(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if not pSlot.pHighLightImage:
		return
	pSlot.bEnableHighLight = false
	pSlot.pHighLightImage.Hide()


# PythonSlotWindow.cpp:939 CSlotWindow::ActivateSlot
func ActivateSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.bActive = true
	if not m_pSlotActiveEffect:
		__CreateSlotEnableEffect()


# PythonSlotWindow.cpp:957 CSlotWindow::DeactivateSlot
func DeactivateSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.bActive = false


# PythonSlotWindow.cpp:966 CSlotWindow::ClearSlot(DWORD)
func ClearSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	_ClearSlot(pSlot)


# PythonSlotWindow.cpp:975 CSlotWindow::ClearSlot(TSlot *)
func _ClearSlot(pSlot: TSlot) -> void:
	pSlot.bActive = false
	pSlot.byxPlacedItemSize = 1
	pSlot.byyPlacedItemSize = 1
	pSlot.isItem = false
	pSlot.dwState = 0
	pSlot.fCoolTime = 0.0
	pSlot.fStartCoolTime = 0.0
	pSlot.dwCenterSlotNumber = 0xffffffff
	pSlot.dwItemIndex = 0
	pSlot.bRenderBaseSlotImage = true
	if pSlot.pInstance:
		CGraphicImageInstance.Delete(pSlot.pInstance)
		pSlot.pInstance = null
	if pSlot.pCoverButton:
		pSlot.pCoverButton.Hide()
	if pSlot.pSlotButton:
		pSlot.pSlotButton.Hide()
	if pSlot.pSignImage:
		pSlot.pSignImage.Hide()
	pSlot.bEnableHighLight = false
	for NewSlotEffect: Variant in pSlot.pNewSlotEffect:
		if NewSlotEffect:
			NewSlotEffect.Hide()
	pSlot.bFlashEffect = false
	if pSlot.pFinishCoolTimeEffect:
		pSlot.pFinishCoolTimeEffect.Hide()
	pSlot.bEnableHighLight = false
	if pSlot.pHighLightImage:
		pSlot.pHighLightImage.Hide()
	for i in range(3):
		if pSlot.pActiveSlotEffect[i]:
			pSlot.pActiveSlotEffect[i].Hide()


# PythonSlotWindow.cpp:1038 CSlotWindow::ClearAllSlot.
# Defect fix (ADR-0008): CWindow::Destroy is not virtual, so on a CGridSlotWindow legacy runs only
# CSlotWindow::Destroy and leaves the grid's m_SlotVector pointing at the freed slots (a
# use-after-free on the next pick or refresh). Here the call dispatches to the grid's Destroy,
# which also clears the grid; root/uiprivateshopsearch.py rearranges the grid right after.
func ClearAllSlot() -> void:
	Destroy()


# PythonSlotWindow.cpp:1043 CSlotWindow::RefreshSlot: refreshes, then the tooltip of the slot
# under the mouse.
func RefreshSlot() -> void:
	OnRefreshSlot()
	if IsRendering():
		var pSlot: TSlot = GetPickedSlotPointer()
		if pSlot:
			OnOverOutItem()
			OnOverInItem(pSlot.dwSlotNumber)


# PythonSlotWindow.cpp:1059 CSlotWindow::OnRefreshSlot
func OnRefreshSlot() -> void:
	pass


# PythonSlotWindow.cpp:1063 CSlotWindow::GetSlotCount
func GetSlotCount() -> int:
	return m_SlotList.size()


# PythonSlotWindow.cpp:1068 CSlotWindow::LockSlot
func LockSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.dwState |= SLOT_STATE_LOCK


# PythonSlotWindow.cpp:1076 CSlotWindow::UnlockSlot.
# Defect fix (ADR-0008): legacy toggles the bit (`dwState ^= SLOT_STATE_LOCK`), so unlocking a
# slot that is not locked locks it (root/uishamansystem.py unlocks every freshly cleared slot).
# Here the bit is cleared.
func UnlockSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.dwState &= ~SLOT_STATE_LOCK


# PythonSlotWindow.h:190 CSlotWindow::IsLockSlot (declared, no body in the original)
func IsLockSlot(dwIndex: int) -> bool:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return false
	return (pSlot.dwState & SLOT_STATE_LOCK) != 0


# PythonSlotWindow.cpp:1084 CSlotWindow::SetCantUseSlot
func SetCantUseSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.dwState |= SLOT_STATE_CANT_USE


# PythonSlotWindow.cpp:1092 CSlotWindow::SetUseSlot.
# Defect fix (ADR-0008): legacy toggles the bit, as UnlockSlot does; here it is cleared.
func SetUseSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.dwState &= ~SLOT_STATE_CANT_USE


# PythonSlotWindow.cpp:1100 CSlotWindow::EnableSlot
func EnableSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.dwState &= ~SLOT_STATE_DISABLE


# PythonSlotWindow.cpp:1109 CSlotWindow::DisableSlot
func DisableSlot(dwIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	pSlot.dwState |= SLOT_STATE_DISABLE


# Select

# PythonSlotWindow.cpp:1120 CSlotWindow::SelectSlot: a selected slot is unselected; an empty
# slot is never selected.
func SelectSlot(dwSelectingIndex: int) -> void:
	var itor: int = m_dwSelectedSlotIndexList.find(dwSelectingIndex)
	if itor != -1:
		m_dwSelectedSlotIndexList.remove_at(itor)
		return
	var pSlot: TSlot = GetSlotPointer(dwSelectingIndex)
	if pSlot:
		if not pSlot.isItem:
			return
		m_dwSelectedSlotIndexList.push_back(dwSelectingIndex)


# PythonSlotWindow.cpp:1146 CSlotWindow::isSelectedSlot
func isSelectedSlot(dwIndex: int) -> bool:
	return m_dwSelectedSlotIndexList.has(dwIndex)


# PythonSlotWindow.cpp:1158 CSlotWindow::ClearSelected
func ClearSelected() -> void:
	m_dwSelectedSlotIndexList.clear()


# PythonSlotWindow.cpp:1163 CSlotWindow::GetSelectedSlotCount
func GetSelectedSlotCount() -> int:
	return m_dwSelectedSlotIndexList.size()


# PythonSlotWindow.cpp:1168 CSlotWindow::GetSelectedSlotNumber: DWORD(-1) past the end.
func GetSelectedSlotNumber(dwIndex: int) -> int:
	if (dwIndex & 0xffffffff) >= m_dwSelectedSlotIndexList.size():
		return 0xffffffff
	return m_dwSelectedSlotIndexList[dwIndex]


# PythonSlotWindow.cpp:1186 CSlotWindow::ShowSlotButton
func ShowSlotButton(dwSlotNumber: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwSlotNumber)
	if not pSlot:
		return
	if pSlot.pSlotButton:
		pSlot.pSlotButton.Show()


# PythonSlotWindow.cpp:1198 CSlotWindow::HideAllSlotButton
func HideAllSlotButton() -> void:
	for rSlot: TSlot in m_SlotList:
		if rSlot.pSlotButton:
			rSlot.pSlotButton.Hide()


# PythonSlotWindow.cpp:1211 CSlotWindow::ShowRequirementSign
func ShowRequirementSign(dwSlotNumber: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwSlotNumber)
	if not pSlot:
		return
	if not pSlot.pSignImage:
		return
	pSlot.pSignImage.Show()


# PythonSlotWindow.cpp:1223 CSlotWindow::HideRequirementSign
func HideRequirementSign(dwSlotNumber: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwSlotNumber)
	if not pSlot:
		return
	if not pSlot.pSignImage:
		return
	pSlot.pSignImage.Hide()


# Event

# PythonSlotWindow.cpp:1237 CSlotWindow::OnMouseLeftButtonDown (ENABLE_SLOT_WINDOW_EX). The `else`
# binds to the inner `if`: a locked item slot answers OnSelectEmptySlot, as in the original.
func OnMouseLeftButtonDown() -> bool:
	var pSlot: TSlot = GetPickedSlotPointer()
	if not pSlot:
		CWindowManager.Instance().DeattachIcon()
		return true
	if not (pSlot.dwState & SLOT_STATE_CANT_MOUSE_EVENT):
		if pSlot.isItem and not (pSlot.dwState & SLOT_STATE_LOCK):
			OnSelectItemSlot(pSlot.dwSlotNumber)
		else:
			OnSelectEmptySlot(pSlot.dwSlotNumber)
	return true


# PythonSlotWindow.cpp:1262 CSlotWindow::SetSlotID
func SetSlotID(dwIndex: int, dwID: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return
	if (dwID & 0xffffffff) == 0:
		return
	pSlot.dwItemID = dwID


# PythonSlotWindow.cpp:1279 CSlotWindow::OnMouseLeftButtonUp: a drag that ends on a slot window
# drops the attached icon on the slot under the mouse.
func OnMouseLeftButtonUp() -> bool:
	if CWindowManager.Instance().IsAttaching():
		if CWindowManager.Instance().IsDragging():
			if IsIn():
				var pWin: CWindow = CWindowManager.Instance().GetPointWindow()
				if pWin:
					if pWin.IsType(CSlotWindow.Type()):
						var pSlotWin: CSlotWindow = pWin as CSlotWindow
						var pSlot: TSlot = pSlotWin.GetPickedSlotPointer()
						if not pSlot:
							CWindowManager.Instance().DeattachIcon()
							return true
						if not (pSlot.dwState & SLOT_STATE_CANT_MOUSE_EVENT):
							if pSlot.isItem:
								pSlotWin.OnSelectItemSlot(pSlot.dwSlotNumber)
							else:
								pSlotWin.OnSelectEmptySlot(pSlot.dwSlotNumber)
						return true
				return false
	return false


# PythonSlotWindow.cpp:1321 CSlotWindow::OnMouseRightButtonDown (ENABLE_SLOT_WINDOW_EX)
func OnMouseRightButtonDown() -> bool:
	var pSlot: TSlot = GetPickedSlotPointer()
	if not pSlot:
		return true
	if not (pSlot.dwState & SLOT_STATE_CANT_MOUSE_EVENT):
		if pSlot.isItem:
			OnUnselectItemSlot(pSlot.dwSlotNumber)
		else:
			OnUnselectEmptySlot(pSlot.dwSlotNumber)
	return true


# PythonSlotWindow.cpp:1343 CSlotWindow::OnMouseLeftButtonDoubleClick (ENABLE_SLOT_WINDOW_EX)
func OnMouseLeftButtonDoubleClick() -> bool:
	var pSlot: TSlot = GetPickedSlotPointer()
	if pSlot:
		if not (pSlot.dwState & SLOT_STATE_CANT_MOUSE_EVENT):
			OnUseSlot()
	return true


# PythonSlotWindow.cpp:1358 CSlotWindow::GetItemIndex
func GetItemIndex(dwIndex: int) -> int:
	var pSlot: TSlot = GetSlotPointer(dwIndex)
	if not pSlot:
		return 0
	return pSlot.dwItemIndex


# PythonSlotWindow.cpp:1368 CSlotWindow::OnMouseOverOut
func OnMouseOverOut() -> void:
	OnOverOutItem()


# PythonSlotWindow.cpp:1373 CSlotWindow::OnMouseOver
func OnMouseOver() -> void:
	var pPointWindow: CWindow = CWindowManager.Instance().GetPointWindow()
	if self == pPointWindow:
		var pSlot: TSlot = GetPickedSlotPointer()
		if pSlot:
			if pSlot.isItem:
				if OnOverInItem(pSlot.dwSlotNumber):
					return
			else:
				if OnOverInEmptySlot(pSlot.dwSlotNumber):
					return
	OnOverOutItem()
	OnOverOutEmptySlot()


# PythonSlotWindow.cpp:1398 CSlotWindow::OnSelectEmptySlot
func OnSelectEmptySlot(iSlotNumber: int) -> void:
	CallHandler(m_poHandler, "OnSelectEmptySlot", [iSlotNumber])


# PythonSlotWindow.cpp:1402 CSlotWindow::OnSelectItemSlot
func OnSelectItemSlot(iSlotNumber: int) -> void:
	CallHandler(m_poHandler, "OnSelectItemSlot", [iSlotNumber])
	if CWindowManager.Instance().IsAttaching():
		OnOverOutItem()


# PythonSlotWindow.cpp:1410 CSlotWindow::OnUnselectEmptySlot
func OnUnselectEmptySlot(iSlotNumber: int) -> void:
	CallHandler(m_poHandler, "OnUnselectEmptySlot", [iSlotNumber])


# PythonSlotWindow.cpp:1414 CSlotWindow::OnUnselectItemSlot
func OnUnselectItemSlot(iSlotNumber: int) -> void:
	CallHandler(m_poHandler, "OnUnselectItemSlot", [iSlotNumber])


# PythonSlotWindow.cpp:1418 CSlotWindow::OnUseSlot
func OnUseSlot() -> void:
	var pSlot: TSlot = GetPickedSlotPointer()
	if pSlot:
		if pSlot.isItem:
			CallHandler(m_poHandler, "OnUseSlot", [pSlot.dwSlotNumber])


# PythonSlotWindow.cpp:1428 CSlotWindow::OnOverInItem: once per slot until the mouse leaves it.
func OnOverInItem(dwSlotNumber: int) -> bool:
	var pSlot: TSlot = GetSlotPointer(dwSlotNumber)
	if not pSlot:
		return false
	if not pSlot.isItem:
		return false
	if pSlot.dwSlotNumber == m_dwToolTipSlotNumber:
		return true
	m_dwToolTipSlotNumber = dwSlotNumber
	CallHandler(m_poHandler, "OnOverInItem", [dwSlotNumber, pSlot.dwItemIndex, pSlot.dwItemID])
	return true


# PythonSlotWindow.cpp:1446 CSlotWindow::OnOverIn
func OnOverIn(dwSlotNumber: int) -> bool:
	var pSlot: TSlot = GetSlotPointer(dwSlotNumber)
	if not pSlot:
		return false
	if not pSlot.isItem:
		return false
	if pSlot.dwSlotNumber == m_dwToolTipSlotNumber:
		return true
	m_dwToolTipSlotNumber = dwSlotNumber
	CallHandler(m_poHandler, "OnOverIn", [dwSlotNumber])
	return true


# PythonSlotWindow.cpp:1463 CSlotWindow::OnOverOut
func OnOverOut() -> void:
	if SLOT_NUMBER_NONE == m_dwToolTipSlotNumber:
		return
	m_dwToolTipSlotNumber = SLOT_NUMBER_NONE
	CallHandler(m_poHandler, "OnOverOut")


# PythonSlotWindow.cpp:1472 CSlotWindow::OnOverOutItem
func OnOverOutItem() -> void:
	if SLOT_NUMBER_NONE == m_dwToolTipSlotNumber:
		return
	m_dwToolTipSlotNumber = SLOT_NUMBER_NONE
	CallHandler(m_poHandler, "OnOverOutItem")


# PythonSlotWindow.cpp:1482 CSlotWindow::OnOverOutEmptySlot
func OnOverOutEmptySlot() -> void:
	if SLOT_NUMBER_NONE == m_dwToolTipSlotNumber:
		return
	m_dwToolTipSlotNumber = SLOT_NUMBER_NONE
	CallHandler(m_poHandler, "OnOverOutEmptySlot")


# PythonSlotWindow.cpp:1491 CSlotWindow::OnOverInEmptySlot
func OnOverInEmptySlot(dwSlotNumber: int) -> bool:
	var pSlot: TSlot = GetSlotPointer(dwSlotNumber)
	if not pSlot:
		return false
	if pSlot.dwSlotNumber == m_dwToolTipSlotNumber:
		return true
	m_dwToolTipSlotNumber = dwSlotNumber
	CallHandler(m_poHandler, "OnOverInEmptySlot", [dwSlotNumber])
	return true


# PythonSlotWindow.cpp:1507 CSlotWindow::OnPressedSlotButton
func OnPressedSlotButton(dwType: int, dwSlotNumber: int, isLeft: bool = true) -> void:
	if CSlotButton.SLOT_BUTTON_TYPE_PLUS == dwType:
		CallHandler(m_poHandler, "OnPressedSlotButton", [dwSlotNumber])
	elif CSlotButton.SLOT_BUTTON_TYPE_COVER == dwType:
		if isLeft:
			OnMouseLeftButtonDown()


# PythonSlotWindow.cpp:1522 CSlotWindow::OnUpdate: frees the cool time effects that ended.
func OnUpdate() -> void:
	for dwSlotIndex: int in m_ReserveDestroyEffectDeque:
		var pSlot: TSlot = GetSlotPointer(dwSlotIndex)
		if not pSlot:
			continue
		__DestroyFinishCoolTimeEffect(pSlot)
		for i in range(3):
			if pSlot.pActiveSlotEffect[i]:
				pSlot.pActiveSlotEffect[i] = null
	m_ReserveDestroyEffectDeque.clear()
	if m_pSlotActiveEffect:
		m_pSlotActiveEffect.Update()


# PythonSlotWindow.cpp:1558 CSlotWindow::OnRender. The children's OnRender runs here, and the
# children render again through CWindow::Render after it, as in the original.
func OnRender() -> void:
	RenderSlotBaseImage()

	match m_dwSlotStyle:
		SLOT_STYLE_PICK_UP:
			OnRenderPickingSlot()
		SLOT_STYLE_SELECT:
			OnRenderSelectedSlot()

	for pChild: CWindow in m_pChildList.duplicate():
		pChild.OnRender()

	var rkGraphic: Variant = CPythonGraphic.Instance()
	for rSlot: TSlot in m_SlotList:
		if rSlot.pSlotButton:
			rSlot.pSlotButton.SetPosition(rSlot.ixPosition + 1, rSlot.iyPosition + 19)
		if rSlot.pSignImage:
			rSlot.pSignImage.SetPosition(rSlot.ixPosition - 7, rSlot.iyPosition + 10)

		# __BL_ENABLE_PICKUP_ITEM_EFFECT__: the function-static flash alpha
		s_fAlpha += 0.0003 * (1.0 if s_bGrowing else -1.0)
		if s_fAlpha >= 1.0 or s_fAlpha <= 0.0:
			s_bGrowing = not s_bGrowing

		if rSlot.pInstance:
			rSlot.pInstance.SetPosition(m_rect.left + rSlot.ixPosition,
					m_rect.top + rSlot.iyPosition)
			# GetDiffuseColor().a = ...: the alpha written into the instance's colour
			var kColor: Color = rSlot.pInstance.GetDiffuseColor()
			rSlot.pInstance.SetDiffuseColor(kColor.r, kColor.g, kColor.b,
					s_fAlpha if rSlot.bFlashEffect else 1.0)
			rSlot.pInstance.Render()

		if not rSlot.isItem:
			# Defect fix (ADR-0008): legacy dereferences pCoverButton without checking it, so
			# SetAlwaysRenderCoverButton on a slot with no cover button crashed the client at the
			# next frame; here such a slot draws nothing.
			if rSlot.dwState & SLOT_STATE_ALWAYS_RENDER_COVER and rSlot.pCoverButton:
				rSlot.pCoverButton.Show()
				rSlot.pCoverButton.SetPosition(rSlot.ixPosition, rSlot.iyPosition)
				rSlot.pCoverButton.RenderButton()
			continue

		if rSlot.dwState & SLOT_STATE_DISABLE:
			rkGraphic.SetDiffuseColor(1.0, 0.0, 0.0, 0.3)
			rkGraphic.RenderBar2d(m_rect.left + rSlot.ixPosition,
					m_rect.top + rSlot.iyPosition,
					m_rect.left + rSlot.ixPosition + rSlot.ixCellSize,
					m_rect.top + rSlot.iyPosition + rSlot.iyCellSize)

		# ENABLE_SLOT_WINDOW_EX
		if rSlot.dwState & SLOT_STATE_CANT_MOUSE_EVENT:
			rkGraphic.SetDiffuseColor(1.0, 0.0, 0.0, 0.3)
			rkGraphic.RenderBar2d(m_rect.left + rSlot.ixPosition,
					m_rect.top + rSlot.iyPosition,
					m_rect.left + rSlot.ixPosition + rSlot.byxPlacedItemSize * ITEM_WIDTH,
					m_rect.top + rSlot.iyPosition + rSlot.byyPlacedItemSize * ITEM_HEIGHT)

		if rSlot.dwState & SLOT_STATE_UNUSABLE:
			rkGraphic.SetDiffuseColor(1.0, 1.0, 1.0, 0.3)
			rkGraphic.RenderBar2d(m_rect.left + rSlot.ixPosition,
					m_rect.top + rSlot.iyPosition,
					m_rect.left + rSlot.ixPosition + rSlot.byxPlacedItemSize * ITEM_WIDTH,
					m_rect.top + rSlot.iyPosition + rSlot.byyPlacedItemSize * ITEM_HEIGHT)

		if rSlot.fCoolTime != 0.0:
			var fcurTime: float = CTimer.Instance().GetCurrentSecond()
			var fPercentage: float = (fcurTime - rSlot.fStartCoolTime) / rSlot.fCoolTime
			rkGraphic.RenderCoolTimeBox(m_rect.left + rSlot.ixPosition + 16.0,
					m_rect.top + rSlot.iyPosition + 16.0, 16.0, fPercentage)
			if fcurTime - rSlot.fStartCoolTime >= rSlot.fCoolTime:
				# the effect only when the cool time ended less than a second ago
				if (fcurTime - rSlot.fStartCoolTime) - rSlot.fCoolTime < 1.0:
					__CreateFinishCoolTimeEffect(rSlot)
				rSlot.fCoolTime = 0.0
				rSlot.fStartCoolTime = 0.0

		if rSlot.pCoverButton:
			rSlot.pCoverButton.SetPosition(rSlot.ixPosition, rSlot.iyPosition)
			rSlot.pCoverButton.RenderButton()

		if rSlot.pNumberLine:
			var ix: int = rSlot.byxPlacedItemSize * ITEM_WIDTH + rSlot.ixPosition - 4
			var iy: int = rSlot.iyPosition + rSlot.byyPlacedItemSize * ITEM_HEIGHT - 12 + 2
			# __BL_ENABLE_PICKUP_ITEM_EFFECT__
			for NumberImage: Variant in rSlot.pNumberLine.GetImageVector():
				if NumberImage:
					var kNumColor: Color = NumberImage.GetDiffuseColor()
					NumberImage.SetDiffuseColor(kNumColor.r, kNumColor.g, kNumColor.b,
							s_fAlpha if rSlot.bFlashEffect else 1.0)
			rSlot.pNumberLine.SetPosition(ix, iy)
			rSlot.pNumberLine.Update()
			rSlot.pNumberLine.Render()

		if rSlot.pFinishCoolTimeEffect:
			rSlot.pFinishCoolTimeEffect.SetPosition(rSlot.ixPosition, rSlot.iyPosition)
			rSlot.pFinishCoolTimeEffect.Update()
			# Update may have ended the animation and reserved, not freed, the effect.
			if rSlot.pFinishCoolTimeEffect:
				rSlot.pFinishCoolTimeEffect.Render()

		# ActivateEffect: the effect for this item's height
		var iX: int = m_rect.left + rSlot.ixPosition
		var iY: int = m_rect.top + rSlot.iyPosition
		var iItemYSize: int = rSlot.byyPlacedItemSize
		for i in range(3):
			if rSlot.pActiveSlotEffect[i] and iItemYSize == i + 1:
				var pEff: CAniImageBox = rSlot.pActiveSlotEffect[i]
				pEff.Show()
				pEff.SetPosition(iX, iY)
				pEff.Update()
				pEff.Render()

		if rSlot.bActive:
			var ixActive: int = m_rect.left + rSlot.ixPosition
			var iyActive: int = m_rect.top + rSlot.iyPosition
			if m_pSlotActiveEffect:
				m_pSlotActiveEffect.SetPosition(ixActive, iyActive)
				m_pSlotActiveEffect.Render()

		# __BL_ENABLE_PICKUP_ITEM_EFFECT__
		for NewSlotEffect: Variant in rSlot.pNewSlotEffect:
			if NewSlotEffect == null or NewSlotEffect.IsShow() == false:
				continue
			NewSlotEffect.SetPosition(m_rect.left + rSlot.ixPosition,
					m_rect.top + rSlot.iyPosition)
			NewSlotEffect.Update()
			NewSlotEffect.Render()

		if rSlot.pHighLightImage and rSlot.bEnableHighLight:
			rSlot.pHighLightImage.SetPosition(
					rSlot.ixPosition + rSlot.byxPlacedItemSize * rSlot.ixCellSize / 2
							- rSlot.pHighLightImage.GetWidth() / 2,
					rSlot.iyPosition + rSlot.iyCellSize / 2
							- rSlot.pHighLightImage.GetHeight() / 2)

	RenderLockedSlot()


# PythonSlotWindow.cpp:1787 CSlotWindow::RenderSlotBaseImage
func RenderSlotBaseImage() -> void:
	if not m_pBaseImageInstance:
		return
	for rSlot: TSlot in m_SlotList:
		if not rSlot.bRenderBaseSlotImage:
			continue
		m_pBaseImageInstance.SetPosition(m_rect.left + rSlot.ixPosition,
				m_rect.top + rSlot.iyPosition)
		m_pBaseImageInstance.Render()


# PythonSlotWindow.cpp:1804 CSlotWindow::OnRenderPickingSlot
func OnRenderPickingSlot() -> void:
	if not CWindowManager.Instance().IsAttaching():
		return
	var pSlot: TSlot = GetSelectedSlotPointer()
	if not pSlot:
		return
	CPythonGraphic.Instance().SetDiffuseColor(1.0, 1.0, 1.0, 0.5)
	CPythonGraphic.Instance().RenderBar2d(m_rect.left + pSlot.ixPosition,
			m_rect.top + pSlot.iyPosition,
			m_rect.left + pSlot.ixPosition + pSlot.ixCellSize,
			m_rect.top + pSlot.iyPosition + pSlot.iyCellSize)


# PythonSlotWindow.cpp:1820 CSlotWindow::OnRenderSelectedSlot
func OnRenderSelectedSlot() -> void:
	for dwIndex: int in m_dwSelectedSlotIndexList:
		var pSlot: TSlot = GetSlotPointer(dwIndex)
		if not pSlot:
			continue
		CPythonGraphic.Instance().SetDiffuseColor(1.0, 1.0, 1.0, 0.5)
		CPythonGraphic.Instance().RenderBar2d(m_rect.left + pSlot.ixPosition,
				m_rect.top + pSlot.iyPosition,
				m_rect.left + pSlot.ixPosition + pSlot.ixCellSize,
				m_rect.top + pSlot.iyPosition + pSlot.iyCellSize)


# PythonSlotWindow.cpp:1837 CSlotWindow::RenderLockedSlot
func RenderLockedSlot() -> void:
	CPythonGraphic.Instance().SetDiffuseColor(0.0, 0.0, 0.0, 0.5)
	for rSlot: TSlot in m_SlotList:
		if not rSlot.isItem:
			continue
		if rSlot.dwState & SLOT_STATE_LOCK:
			CPythonGraphic.Instance().RenderBar2d(m_rect.left + rSlot.ixPosition,
					m_rect.top + rSlot.iyPosition,
					m_rect.left + rSlot.ixPosition + rSlot.ixCellSize,
					m_rect.top + rSlot.iyPosition + rSlot.iyCellSize)


# Check Slot

# PythonSlotWindow.cpp:1859 CSlotWindow::GetSlotPointer: the slot numbered dwIndex, or null.
func GetSlotPointer(dwIndex: int) -> TSlot:
	for rSlot: TSlot in m_SlotList:
		if dwIndex == rSlot.dwSlotNumber:
			return rSlot
	return null


# PythonSlotWindow.cpp:1875 CSlotWindow::GetSelectedSlotPointer: the slot under the mouse, by
# cell size only.
func GetSelectedSlotPointer() -> TSlot:
	var kPos: Array = GetMouseLocalPosition()
	var lx: int = kPos[0]
	var ly: int = kPos[1]
	for rSlot: TSlot in m_SlotList:
		if lx >= rSlot.ixPosition:
			if ly >= rSlot.iyPosition:
				if lx <= rSlot.ixPosition + rSlot.ixCellSize:
					if ly <= rSlot.iyPosition + rSlot.iyCellSize:
						return rSlot
	return null


# PythonSlotWindow.cpp:1897 CSlotWindow::GetPickedSlotPointer: the first slot in list order whose
# area holds the mouse; an item's area is at least its placed size, so a tall item hides the
# slots under it.
func GetPickedSlotPointer() -> TSlot:
	var kPos: Array = CWindowManager.Instance().GetMousePosition()
	var ixLocal: int = kPos[0] - m_rect.left
	var iyLocal: int = kPos[1] - m_rect.top
	for rSlot: TSlot in m_SlotList:
		var ixCellSize: int = rSlot.ixCellSize
		var iyCellSize: int = rSlot.iyCellSize
		if rSlot.isItem:
			ixCellSize = maxi(rSlot.ixCellSize, rSlot.byxPlacedItemSize * ITEM_WIDTH)
			iyCellSize = maxi(rSlot.iyCellSize, rSlot.byyPlacedItemSize * ITEM_HEIGHT)
		if ixLocal >= rSlot.ixPosition:
			if iyLocal >= rSlot.iyPosition:
				if ixLocal <= rSlot.ixPosition + ixCellSize:
					if iyLocal <= rSlot.iyPosition + iyCellSize:
						return rSlot
	return null


# PythonSlotWindow.cpp:1934 CSlotWindow::SetUseMode
func SetUseMode(bFlag: Variant) -> void:
	m_isUseMode = true if bFlag else false


# PythonSlotWindow.cpp:1939 CSlotWindow::SetUsableItem
func SetUsableItem(bFlag: Variant) -> void:
	m_isUsableItem = true if bFlag else false


# PythonSlotWindow.cpp:1944 CSlotWindow::ReserveDestroyCoolTimeFinishEffect
func ReserveDestroyCoolTimeFinishEffect(dwSlotIndex: int) -> void:
	m_ReserveDestroyEffectDeque.push_back(dwSlotIndex)


# PythonSlotWindow.cpp:1951 CSlotWindow::ActivateEffect: one effect per item height (1 to 3),
# tinted r, g, b, a.
func ActivateEffect(dwSlotIndex: int, r: float, g: float, b: float, a: float) -> void:
	var pSlot: TSlot = GetSlotPointer(dwSlotIndex)
	if not pSlot:
		return
	for i in range(3):
		if pSlot.pActiveSlotEffect[i]:
			pSlot.pActiveSlotEffect[i] = null
		var pEff := CAniImageBox.new(null)
		for j in range(13):
			var cBuf: String = "d:/ymir work/ui/public/slotactiveeffect/slot%d/%02d.sub" % [i + 1, j]
			pEff.AppendImage(cBuf, r, g, b, a)
		pEff.SetRenderingMode(CGraphicExpandedImageInstance.RENDERING_MODE_SCREEN)
		pSlot.pActiveSlotEffect[i] = pEff


# PythonSlotWindow.cpp:1978 CSlotWindow::DeactivateEffect
func DeactivateEffect(dwSlotIndex: int) -> void:
	var pSlot: TSlot = GetSlotPointer(dwSlotIndex)
	if not pSlot:
		return
	for i in range(3):
		if pSlot.pActiveSlotEffect[i]:
			pSlot.pActiveSlotEffect[i] = null


# PythonSlotWindow.cpp:2009 CSlotWindow::__CreateToggleSlotImage
func __CreateToggleSlotImage() -> void:
	__DestroyToggleSlotImage()
	m_pToggleSlotImage = CImageBox.new(null)
	m_pToggleSlotImage.LoadImage("d:/ymir work/ui/public/slot_toggle.sub")
	m_pToggleSlotImage.Show()


# PythonSlotWindow.cpp:2017 CSlotWindow::__CreateSlotEnableEffect
func __CreateSlotEnableEffect() -> void:
	__DestroySlotEnableEffect()
	m_pSlotActiveEffect = CAniImageBox.new(null)
	for j in range(13):
		m_pSlotActiveEffect.AppendImage("d:/ymir work/ui/public/slotactiveeffect/%02d.sub" % j)
	m_pSlotActiveEffect.SetRenderingMode(CGraphicExpandedImageInstance.RENDERING_MODE_SCREEN)
	m_pSlotActiveEffect.Show()


# PythonSlotWindow.cpp:2054 CSlotWindow::__CreateFinishCoolTimeEffect
func __CreateFinishCoolTimeEffect(pSlot: TSlot) -> void:
	__DestroyFinishCoolTimeEffect(pSlot)
	var pFinishCoolTimeEffect := CCoolTimeFinishEffect.new(self, pSlot.dwSlotNumber)
	for j in range(11):
		pFinishCoolTimeEffect.AppendImage(
				"d:/ymir work/ui/public/slotfinishcooltimeeffect/%02d.sub" % j)
	pFinishCoolTimeEffect.SetRenderingMode(CGraphicExpandedImageInstance.RENDERING_MODE_SCREEN)
	pFinishCoolTimeEffect.ResetFrame()
	pFinishCoolTimeEffect.SetDelay(2)
	pFinishCoolTimeEffect.Show()
	pSlot.pFinishCoolTimeEffect = pFinishCoolTimeEffect


# PythonSlotWindow.cpp:2078 CSlotWindow::__CreateBaseImage
func __CreateBaseImage(c_szFileName: String, fr: float, fg: float, fb: float, fa: float) -> void:
	__DestroyBaseImage()
	var pImage: Variant = CResourceManager.Instance().GetResourcePointer(c_szFileName)
	m_pBaseImageInstance = CGraphicImageInstance.New()
	m_pBaseImageInstance.SetImagePointer(pImage)
	m_pBaseImageInstance.SetDiffuseColor(fr, fg, fb, fa)


# PythonSlotWindow.cpp:2088 CSlotWindow::__DestroyToggleSlotImage
func __DestroyToggleSlotImage() -> void:
	m_pToggleSlotImage = null


# PythonSlotWindow.cpp:2097 CSlotWindow::__DestroySlotEnableEffect
func __DestroySlotEnableEffect() -> void:
	m_pSlotActiveEffect = null


# PythonSlotWindow.cpp:2117 CSlotWindow::__DestroyFinishCoolTimeEffect. The effect's m_pParent
# points back at this window; it is cut so the two do not hold each other.
func __DestroyFinishCoolTimeEffect(pSlot: TSlot) -> void:
	if pSlot.pFinishCoolTimeEffect:
		pSlot.pFinishCoolTimeEffect.m_pParent = null
		pSlot.pFinishCoolTimeEffect = null


# PythonSlotWindow.cpp:2126 CSlotWindow::__DestroyBaseImage
func __DestroyBaseImage() -> void:
	if m_pBaseImageInstance:
		CGraphicImageInstance.Delete(m_pBaseImageInstance)
		m_pBaseImageInstance = null


# PythonSlotWindow.cpp:2135 CSlotWindow::__Initialize
func __Initialize() -> void:
	m_dwSlotType = 0
	m_dwSlotStyle = SLOT_STYLE_PICK_UP
	m_dwToolTipSlotNumber = SLOT_NUMBER_NONE
	m_isUseMode = false
	m_isUsableItem = false
	m_pToggleSlotImage = null
	m_pSlotActiveEffect = null
	m_pBaseImageInstance = null


# PythonSlotWindow.cpp:2156 CSlotWindow::Destroy
func Destroy() -> void:
	_CSlotWindow_Destroy()


# The CSlotWindow::Destroy body, for CGridSlotWindow::Destroy's `CSlotWindow::Destroy()`.
func _CSlotWindow_Destroy() -> void:
	for rSlot: TSlot in m_SlotList:
		_ClearSlot(rSlot)
		if rSlot.pNumberLine:
			rSlot.pNumberLine = null
		if rSlot.pCoverButton:
			CWindowManager.Instance().DestroyWindow(rSlot.pCoverButton)
		if rSlot.pSlotButton:
			CWindowManager.Instance().DestroyWindow(rSlot.pSlotButton)
		if rSlot.pSignImage:
			CWindowManager.Instance().DestroyWindow(rSlot.pSignImage)
		if rSlot.pFinishCoolTimeEffect:
			CWindowManager.Instance().DestroyWindow(rSlot.pFinishCoolTimeEffect)
		for i in range(3):
			if rSlot.pActiveSlotEffect[i]:
				CWindowManager.Instance().DestroyWindow(rSlot.pActiveSlotEffect[i])
		if rSlot.pHighLightImage:
			CWindowManager.Instance().DestroyWindow(rSlot.pHighLightImage)
	m_SlotList.clear()
	__DestroyToggleSlotImage()
	__DestroySlotEnableEffect()
	__DestroyBaseImage()
	__Initialize()
