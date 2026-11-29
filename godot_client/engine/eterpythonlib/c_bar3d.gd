# PythonWindow.cpp: UI::CBar3D, a filled rectangle with a light and a dark edge.
class_name CBar3D
extends CWindow

var m_dwLeftColor: int = 0
var m_dwRightColor: int = 0
var m_dwCenterColor: int = 0


# PythonWindow.cpp:1069 CBar3D::Type
static func Type() -> int:
	return "CBar3D".hash()


# Defect fix (ADR-0008): legacy CBar3D has a Type() but no OnIsType, so
# `pWindow->IsType(UI::CBar3D::Type())` in wndBarSetColor (PythonWindowManagerModule.cpp:1798) is
# never true and `ui.Bar3D.SetColor(left, right, center)` falls through to the empty virtual
# CWindow::SetColor: a Bar3D always keeps its default colours. This override, written like the
# other classes' OnIsType (PythonWindow.cpp:1631), makes the colours apply.
func OnIsType(dwType: int) -> bool:
	if CBar3D.Type() == dwType:
		return true
	return false


# D3DXCOLOR(r, g, b, a) converted to a DWORD: each channel `(DWORD)(c * 255 + 0.5)`.
static func _D3DXCOLOR(r: float, g: float, b: float, a: float) -> int:
	var dwR: int = int(r * 255.0 + 0.5) if r < 1.0 else 0xff
	var dwG: int = int(g * 255.0 + 0.5) if g < 1.0 else 0xff
	var dwB: int = int(b * 255.0 + 0.5) if b < 1.0 else 0xff
	var dwA: int = int(a * 255.0 + 0.5) if a < 1.0 else 0xff
	return (dwA << 24) | (dwR << 16) | (dwG << 8) | dwB


# PythonWindow.cpp:1075 CBar3D::CBar3D
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	m_dwLeftColor = _D3DXCOLOR(0.2, 0.2, 0.2, 1.0)
	m_dwRightColor = _D3DXCOLOR(0.7, 0.7, 0.7, 1.0)
	m_dwCenterColor = _D3DXCOLOR(0.0, 0.0, 0.0, 1.0)


# PythonWindow.cpp:1085 CBar3D::SetColor(DWORD, DWORD, DWORD). It hides the virtual
# CWindow::SetColor(DWORD) without overriding it, so a one-argument call (wndMgr.SetColor never
# makes one for a Bar3D) does nothing, as CWindow::SetColor does.
func SetColor(dwLeft: int, dwRight: int = -1, dwCenter: int = -1) -> void:
	if dwRight == -1 and dwCenter == -1:
		return
	m_dwLeftColor = dwLeft
	m_dwRightColor = dwRight
	m_dwCenterColor = dwCenter


# PythonWindow.cpp:1092 CBar3D::OnRender
func OnRender() -> void:
	var rkpyGraphic: CPythonGraphic = CPythonGraphic.Instance()
	rkpyGraphic.SetDiffuseColor(m_dwCenterColor)
	rkpyGraphic.RenderBar2d(m_rect.left, m_rect.top, m_rect.right, m_rect.bottom)
	rkpyGraphic.SetDiffuseColor(m_dwLeftColor)
	rkpyGraphic.RenderLine2d(m_rect.left, m_rect.top, m_rect.right, m_rect.top)
	rkpyGraphic.RenderLine2d(m_rect.left, m_rect.top, m_rect.left, m_rect.bottom)
	rkpyGraphic.SetDiffuseColor(m_dwRightColor)
	rkpyGraphic.RenderLine2d(m_rect.left, m_rect.bottom, m_rect.right, m_rect.bottom)
	rkpyGraphic.RenderLine2d(m_rect.right, m_rect.top, m_rect.right, m_rect.bottom)
