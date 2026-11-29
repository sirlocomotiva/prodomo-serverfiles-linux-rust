# PythonWindow.cpp: UI::CLine, a window drawn as a line from its top-left to its bottom-right.
class_name CLine
extends CWindow

var m_dwColor: int = 0xff000000


# PythonWindow.cpp:1046 CLine::CLine
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	m_dwColor = 0xff000000


# PythonWindow.cpp:1053 CLine::SetColor
func SetColor(dwColor: int) -> void:
	m_dwColor = dwColor


# PythonWindow.cpp:1058 CLine::OnRender
func OnRender() -> void:
	var rkpyGraphic: CPythonGraphic = CPythonGraphic.Instance()
	rkpyGraphic.SetDiffuseColor(m_dwColor)
	rkpyGraphic.RenderLine2d(m_rect.left, m_rect.top, m_rect.right, m_rect.bottom)
