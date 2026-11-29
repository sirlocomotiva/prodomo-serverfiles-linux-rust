# PythonWindow.cpp: UI::CMarkBox, a window that draws one guild mark.
class_name CMarkBox
extends CWindow

var m_pMarkInstance: CGraphicMarkInstance = null


# PythonWindow.cpp:1540 CMarkBox::CMarkBox
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	m_pMarkInstance = null


# PythonWindow.cpp:1550 CMarkBox::OnCreateInstance
func OnCreateInstance() -> void:
	OnDestroyInstance()
	m_pMarkInstance = CGraphicMarkInstance.New()


# PythonWindow.cpp:1556 CMarkBox::OnDestroyInstance
func OnDestroyInstance() -> void:
	if m_pMarkInstance:
		CGraphicMarkInstance.Delete(m_pMarkInstance)
		m_pMarkInstance = null


# PythonWindow.cpp:1565 CMarkBox::LoadImage
func LoadImage(c_szFilename: String) -> void:
	OnCreateInstance()
	m_pMarkInstance.SetImageFileName(c_szFilename)
	m_pMarkInstance.Load()
	SetSize(m_pMarkInstance.GetWidth(), m_pMarkInstance.GetHeight())
	UpdateRect()


# PythonWindow.cpp:1576 CMarkBox::SetScale(FLOAT). It takes one scale; the second parameter only
# keeps the override compatible with CWindow.SetScale and is unused.
func SetScale(fScale: float, _fUnused: float = 0.0) -> void:
	if not m_pMarkInstance:
		return
	m_pMarkInstance.SetScale(fScale)


# PythonWindow.cpp:1584 CMarkBox::SetIndex
func SetIndex(uIndex: int) -> void:
	if not m_pMarkInstance:
		return
	m_pMarkInstance.SetIndex(uIndex)


# PythonWindow.cpp:1592 CMarkBox::SetDiffuseColor
func SetDiffuseColor(fr: float, fg: float, fb: float, fa: float) -> void:
	if not m_pMarkInstance:
		return
	m_pMarkInstance.SetDiffuseColor(fr, fg, fb, fa)


# PythonWindow.cpp:1600 CMarkBox::OnUpdate
func OnUpdate() -> void:
	pass


# PythonWindow.cpp:1604 CMarkBox::OnRender
func OnRender() -> void:
	if not m_pMarkInstance:
		return
	if IsShow():
		m_pMarkInstance.Render()


# PythonWindow.cpp:1613 CMarkBox::OnChangePosition
func OnChangePosition() -> void:
	if not m_pMarkInstance:
		return
	m_pMarkInstance.SetPosition(m_rect.left, m_rect.top)
