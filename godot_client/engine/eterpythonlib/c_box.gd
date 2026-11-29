# PythonWindow.cpp: UI::CBox, a window drawn as an outlined rectangle.
class_name CBox
extends CWindow

var m_dwColor: int = 0xff000000


# PythonWindow.cpp:1000 CBox::CBox
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	m_dwColor = 0xff000000


# PythonWindow.cpp:1007 CBox::SetColor
func SetColor(dwColor: int) -> void:
	m_dwColor = dwColor


# PythonWindow.cpp:1012 CBox::OnRender
func OnRender() -> void:
	CPythonGraphic.Instance().SetDiffuseColor(m_dwColor)
	CPythonGraphic.Instance().RenderBox2d(m_rect.left, m_rect.top, m_rect.right, m_rect.bottom)
