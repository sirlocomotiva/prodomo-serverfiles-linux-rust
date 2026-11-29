# PythonWindow.cpp: UI::CButton, a window drawn with an up, over, down and disable image.
class_name CButton
extends CWindow

var m_bEnable: bool = true
var m_isPressed: bool = false
var m_isFlash: bool = false
var m_pcurVisual: CGraphicImageInstance = null
var m_upVisual: CGraphicImageInstance = CGraphicImageInstance.new()
var m_overVisual: CGraphicImageInstance = CGraphicImageInstance.new()
var m_downVisual: CGraphicImageInstance = CGraphicImageInstance.new()
var m_disableVisual: CGraphicImageInstance = CGraphicImageInstance.new()


# PythonWindow.cpp:1885 CButton::CButton
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	m_pcurVisual = null
	m_bEnable = true
	m_isPressed = false
	m_isFlash = false
	AddFlag(CWindow.FLAG_NOT_CAPTURE)


# The shared body of the four Set*Visual functions: the resource lookup and type check.
# Defect fix (ADR-0008): legacy calls IsType on the pointer CResourceManager::GetResourcePointer
# returns without checking it, and that pointer is NULL for an empty file name, which crashed the
# client; here the setter answers FALSE.
static func _GetImageResource(c_szFileName: String) -> Variant:
	var pResource: Variant = CResourceManager.Instance().GetResourcePointer(c_szFileName)
	if not pResource:
		return null
	if not pResource.IsType(CGraphicImage.Type()):
		return null
	return pResource


# PythonWindow.cpp:1898 CButton::SetUpVisual
func SetUpVisual(c_szFileName: String) -> bool:
	var pResource: Variant = _GetImageResource(c_szFileName)
	if not pResource:
		return false
	m_upVisual.SetImagePointer(pResource)
	if m_upVisual.IsEmpty():
		return false
	SetSize(m_upVisual.GetWidth(), m_upVisual.GetHeight())
	SetCurrentVisual(m_upVisual)
	return true


# PythonWindow.cpp:1915 CButton::SetOverVisual
func SetOverVisual(c_szFileName: String) -> bool:
	var pResource: Variant = _GetImageResource(c_szFileName)
	if not pResource:
		return false
	m_overVisual.SetImagePointer(pResource)
	if m_overVisual.IsEmpty():
		return false
	SetSize(m_overVisual.GetWidth(), m_overVisual.GetHeight())
	return true


# PythonWindow.cpp:1929 CButton::SetDownVisual
func SetDownVisual(c_szFileName: String) -> bool:
	var pResource: Variant = _GetImageResource(c_szFileName)
	if not pResource:
		return false
	m_downVisual.SetImagePointer(pResource)
	if m_downVisual.IsEmpty():
		return false
	SetSize(m_downVisual.GetWidth(), m_downVisual.GetHeight())
	return true


# PythonWindow.cpp:1943 CButton::SetDisableVisual. Defect fix (ADR-0008): legacy tests
# `m_downVisual.IsEmpty()` after loading the disable image, so a broken disable image still sized
# the button, and a button with no down image answered FALSE although its disable image loaded.
# The test is on the disable image, as in the three setters above.
func SetDisableVisual(c_szFileName: String) -> bool:
	var pResource: Variant = _GetImageResource(c_szFileName)
	if not pResource:
		return false
	m_disableVisual.SetImagePointer(pResource)
	if m_disableVisual.IsEmpty():
		return false
	SetSize(m_disableVisual.GetWidth(), m_disableVisual.GetHeight())
	return true


# The shared body of the Get*VisualFileName functions. Defect fix (ADR-0008): legacy dereferences
# GetGraphicImagePointer() unchecked, which crashed the client for a visual never set; here it
# answers an empty name.
static func _GetVisualFileName(rVisual: CGraphicImageInstance) -> String:
	var pImage: Variant = rVisual.GetGraphicImagePointer()
	if not pImage:
		return ""
	return pImage.GetFileName()


# PythonWindow.cpp:1958 CButton::GetUpVisualFileName
func GetUpVisualFileName() -> String:
	return _GetVisualFileName(m_upVisual)


# PythonWindow.cpp:1962 CButton::GetOverVisualFileName
func GetOverVisualFileName() -> String:
	return _GetVisualFileName(m_overVisual)


# PythonWindow.cpp:1966 CButton::GetDownVisualFileName
func GetDownVisualFileName() -> String:
	return _GetVisualFileName(m_downVisual)


# PythonWindow.cpp:1971 CButton::Flash
func Flash() -> void:
	m_isFlash = true


# PythonWindow.cpp:1976 CButton::Enable
func Enable() -> void:
	SetUp()
	m_bEnable = true


# PythonWindow.cpp:1982 CButton::Disable
func Disable() -> void:
	m_bEnable = false
	if not m_disableVisual.IsEmpty():
		SetCurrentVisual(m_disableVisual)


# PythonWindow.cpp:1989 CButton::IsDisable. Quirk kept: it answers m_bEnable, so it is TRUE for an
# enabled button. root/uiprivateshopsearch.py reads it with that meaning.
func IsDisable() -> bool:
	return m_bEnable


# PythonWindow.cpp:1994 CButton::SetUp
func SetUp() -> void:
	SetCurrentVisual(m_upVisual)
	m_isPressed = false


# PythonWindow.cpp:1999 CButton::Up
func Up() -> void:
	if IsIn():
		SetCurrentVisual(m_overVisual)
	else:
		SetCurrentVisual(m_upVisual)
	CallHandler(m_poHandler, "CallEvent")


# PythonWindow.cpp:2008 CButton::Over
func Over() -> void:
	SetCurrentVisual(m_overVisual)


# PythonWindow.cpp:2012 CButton::Down
func Down() -> void:
	m_isPressed = true
	SetCurrentVisual(m_downVisual)
	CallHandler(m_poHandler, "DownEvent")


# PythonWindow.cpp:2020 CButton::OnUpdate (__BL_CLIP_MASK__)
func OnUpdate() -> void:
	if not m_bEnableMask:
		return
	if not m_pMaskWindow:
		return
	m_rMaskRect = m_pMaskWindow.GetRect()


# PythonWindow.cpp:2030 CButton::OnRender. A flashing button blinks at 500 ms while the mouse is
# not on it (timeGetTime is the millisecond clock).
func OnRender() -> void:
	if not IsShow():
		return
	if m_pcurVisual:
		if m_isFlash:
			if not IsIn():
				if int(Time.get_ticks_msec() / 500) % 2:
					return
		m_pcurVisual.Render(m_rMaskRect if m_bEnableMask else null)
	CallHandler(m_poHandler, "OnRender")


# PythonWindow.cpp:2072 CButton::OnChangePosition
func OnChangePosition() -> void:
	if m_pcurVisual:
		m_pcurVisual.SetPosition(m_rect.left, m_rect.top)


# PythonWindow.cpp:2078 CButton::OnMouseLeftButtonDown
func OnMouseLeftButtonDown() -> bool:
	if not IsEnable():
		return true
	m_isPressed = true
	Down()
	return true


# PythonWindow.cpp:2088 CButton::OnMouseLeftButtonDoubleClick
func OnMouseLeftButtonDoubleClick() -> bool:
	if not IsEnable():
		return true
	OnMouseLeftButtonDown()
	return true


# PythonWindow.cpp:2097 CButton::OnMouseLeftButtonUp
func OnMouseLeftButtonUp() -> bool:
	if not IsEnable():
		return true
	if not IsPressed():
		return true
	m_isPressed = false
	Up()
	return true


# PythonWindow.cpp:2109 CButton::OnMouseOverIn. Quirk kept: with DETALII_RESCRISE off it does not
# call the handler's OnMouseOverIn, while OnMouseOverOut (ENABLE_DETALII_RESCRISE, live) calls the
# handler's OnMouseOverOut.
func OnMouseOverIn() -> void:
	if not IsEnable():
		return
	Over()
	CallHandler(m_poHandler, "ShowToolTip")


# PythonWindow.cpp:2120 CButton::OnMouseOverOut (ENABLE_DETALII_RESCRISE)
func OnMouseOverOut() -> void:
	if not IsEnable():
		return
	SetUp()
	CallHandler(m_poHandler, "HideToolTip")
	CallHandler(m_poHandler, "OnMouseOverOut")


# PythonWindow.cpp:2133 CButton::SetCurrentVisual
func SetCurrentVisual(pVisual: CGraphicImageInstance) -> void:
	m_pcurVisual = pVisual
	m_pcurVisual.SetPosition(m_rect.left, m_rect.top)


# PythonWindow.cpp:2140 CButton::IsEnable
func IsEnable() -> bool:
	return m_bEnable


# PythonWindow.cpp:2145 CButton::IsPressed
func IsPressed() -> bool:
	return m_isPressed


# PythonWindow.cpp:2150 CButton::SetDiffuseColor
func SetDiffuseColor(fr: float, fg: float, fb: float, fa: float) -> void:
	if m_pcurVisual:
		m_pcurVisual.SetDiffuseColor(fr, fg, fb, fa)
	if not m_upVisual.IsEmpty():
		m_upVisual.SetDiffuseColor(fr, fg, fb, fa)
	if not m_overVisual.IsEmpty():
		m_overVisual.SetDiffuseColor(fr, fg, fb, fa)
	if not m_downVisual.IsEmpty():
		m_downVisual.SetDiffuseColor(fr, fg, fb, fa)
	if not m_disableVisual.IsEmpty():
		m_disableVisual.SetDiffuseColor(fr, fg, fb, fa)
