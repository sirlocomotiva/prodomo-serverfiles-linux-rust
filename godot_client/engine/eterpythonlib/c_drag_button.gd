# PythonWindow.cpp: UI::CDragButton, a button the mouse drags inside a restricted area.
class_name CDragButton
extends CButton

var m_restrictArea: CWindow.RECT = CWindow.RECT.new()


# PythonWindow.cpp:2289 CDragButton::CDragButton. The default area is the whole screen.
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	RemoveFlag(CWindow.FLAG_NOT_CAPTURE)
	m_restrictArea.left = 0
	m_restrictArea.top = 0
	m_restrictArea.right = CWindowManager.Instance().GetScreenWidth()
	m_restrictArea.bottom = CWindowManager.Instance().GetScreenHeight()


# PythonWindow.cpp:2301 CDragButton::SetRestrictMovementArea
func SetRestrictMovementArea(ix: int, iy: int, iwidth: int, iheight: int) -> void:
	m_restrictArea.left = ix
	m_restrictArea.top = iy
	m_restrictArea.right = ix + iwidth
	m_restrictArea.bottom = iy + iheight


# PythonWindow.cpp:2309 CDragButton::OnChangePosition: clamps the position into the area, then
# recomputes the rect as UpdateRect would for a left/top aligned window.
func OnChangePosition() -> void:
	m_x = maxi(m_x, m_restrictArea.left)
	m_y = maxi(m_y, m_restrictArea.top)
	m_x = mini(m_x, maxi(0, m_restrictArea.right - m_lWidth))
	m_y = mini(m_y, maxi(0, m_restrictArea.bottom - m_lHeight))
	m_rect.left = m_x
	m_rect.top = m_y
	if m_pParent:
		var c_rRect: CWindow.RECT = m_pParent.GetRect()
		m_rect.left += c_rRect.left
		m_rect.top += c_rRect.top
	m_rect.right = m_rect.left + m_lWidth
	m_rect.bottom = m_rect.top + m_lHeight
	for pChild: CWindow in m_pChildList.duplicate():
		pChild.UpdateRect()
	if m_pcurVisual:
		m_pcurVisual.SetPosition(m_rect.left, m_rect.top)
	if IsPressed():
		CallHandler(m_poHandler, "OnMove")


# PythonWindow.cpp:2338 CDragButton::OnMouseOverIn
func OnMouseOverIn() -> void:
	if not IsEnable():
		return
	super.OnMouseOverIn()
	CallHandler(m_poHandler, "OnMouseOverIn")


# PythonWindow.cpp:2348 CDragButton::OnMouseOverOut. Defect fix (ADR-0008): legacy calls
# CButton::OnMouseOverIn here, so leaving a drag button (a scroll bar's middle bar) showed its
# over image and its tool tip as the mouse left. It calls CButton::OnMouseOverOut, the mirror of
# OnMouseOverIn above; the handler's OnMouseOverOut is then called twice (once by
# CButton::OnMouseOverOut under ENABLE_DETALII_RESCRISE, once here), which ui.py's handlers
# (a colour change) bear.
func OnMouseOverOut() -> void:
	if not IsEnable():
		return
	super.OnMouseOverOut()
	CallHandler(m_poHandler, "OnMouseOverOut")
