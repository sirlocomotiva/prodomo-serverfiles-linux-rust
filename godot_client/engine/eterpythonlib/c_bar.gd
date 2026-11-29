# PythonWindow.cpp: UI::CBar, a window drawn as a filled rectangle.
class_name CBar
extends CWindow

var m_dwColor: int = 0xff000000


# PythonWindow.cpp:1022 CBar::CBar
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	m_dwColor = 0xff000000


# PythonWindow.cpp:1029 CBar::SetColor
func SetColor(dwColor: int) -> void:
	m_dwColor = dwColor


# PythonWindow.cpp:1034 CBar::OnRender
func OnRender() -> void:
	CPythonGraphic.Instance().SetDiffuseColor(m_dwColor)
	CPythonGraphic.Instance().RenderBar2d(m_rect.left, m_rect.top, m_rect.right, m_rect.bottom)
