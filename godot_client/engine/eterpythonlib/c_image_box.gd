# PythonWindow.cpp: UI::CImageBox, a window that draws one image.
class_name CImageBox
extends CWindow

var m_pImageInstance: CGraphicImageInstance = null


# PythonWindow.cpp:1420 CImageBox::CImageBox
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	m_pImageInstance = null


# PythonWindow.cpp:1429 CImageBox::OnCreateInstance
func OnCreateInstance() -> void:
	OnDestroyInstance()
	m_pImageInstance = CGraphicImageInstance.New()


# PythonWindow.cpp:1435 CImageBox::OnDestroyInstance
func OnDestroyInstance() -> void:
	if m_pImageInstance:
		CGraphicImageInstance.Delete(m_pImageInstance)
		m_pImageInstance = null


# PythonWindow.cpp:1444 CImageBox::LoadImage
func LoadImage(c_szFileName: String) -> bool:
	if c_szFileName.is_empty():
		return false
	OnCreateInstance()
	var pResource: Variant = CResourceManager.Instance().GetResourcePointer(c_szFileName)
	if not pResource:
		return false
	if not pResource.IsType(CGraphicImage.Type()):
		return false
	m_pImageInstance.SetImagePointer(pResource)
	if m_pImageInstance.IsEmpty():
		return false
	SetSize(m_pImageInstance.GetWidth(), m_pImageInstance.GetHeight())
	UpdateRect()
	return true


# PythonWindow.cpp:1467 CImageBox::SetDiffuseColor
func SetDiffuseColor(fr: float, fg: float, fb: float, fa: float) -> void:
	if not m_pImageInstance:
		return
	m_pImageInstance.SetDiffuseColor(fr, fg, fb, fa)


# PythonWindow.cpp:1475 CImageBox::GetWidth: the image's width. It hides the non-virtual
# CWindow::GetWidth; code that calls through a CWindow uses CWindow._CWindow_GetWidth.
func GetWidth() -> int:
	if not m_pImageInstance:
		return 0
	return m_pImageInstance.GetWidth()


# PythonWindow.cpp:1483 CImageBox::GetHeight
func GetHeight() -> int:
	if not m_pImageInstance:
		return 0
	return m_pImageInstance.GetHeight()


# PythonWindow.cpp:1492 CImageBox::OnUpdate (__BL_CLIP_MASK__)
func OnUpdate() -> void:
	if not m_pImageInstance:
		return
	if not IsShow():
		return
	if not m_bEnableMask:
		return
	if not m_pMaskWindow:
		return
	m_rMaskRect = m_pMaskWindow.GetRect()


# PythonWindow.cpp:1508 CImageBox::OnRender (__BL_CLIP_MASK__)
func OnRender() -> void:
	if not m_pImageInstance:
		return
	if IsShow():
		m_pImageInstance.Render(m_rMaskRect if m_bEnableMask else null)


# PythonWindow.cpp:1529 CImageBox::OnChangePosition
func OnChangePosition() -> void:
	if not m_pImageInstance:
		return
	m_pImageInstance.SetPosition(m_rect.left, m_rect.top)
