# PythonWindow.cpp: UI::CAniImageBox, a window that cycles through images.
class_name CAniImageBox
extends CWindow

var m_bycurDelay: int = 0
var m_byDelay: int = 4
var m_bycurIndex: int = 0
var m_ImageVector: Array = []
var m_fScaleX: float = 1.0
var m_fScaleY: float = 1.0


# PythonWindow.cpp:1715 CAniImageBox::Type
static func Type() -> int:
	return "CAniImageBox".hash()


# PythonWindow.cpp:1721 CAniImageBox::OnIsType (only its own type, as legacy)
func OnIsType(dwType: int) -> bool:
	if CAniImageBox.Type() == dwType:
		return true
	return false


# PythonWindow.cpp:1729 CAniImageBox::CAniImageBox
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	m_bycurDelay = 0
	m_byDelay = 4
	m_bycurIndex = 0
	m_fScaleX = 1.0
	m_fScaleY = 1.0
	m_ImageVector.clear()


# PythonWindow.cpp:1744 CAniImageBox::SetDelay. The member is a BYTE.
func SetDelay(iDelay: int) -> void:
	m_byDelay = iDelay & 0xff


# PythonWindow.cpp:1749 CAniImageBox::AppendImage. Defect fix (ADR-0008): legacy calls
# IsType on the resource pointer without checking it, and GetResourcePointer answers NULL for an
# empty file name, which crashed the client; here a missing resource is skipped.
func AppendImage(c_szFileName: String, r: float = 1.0, g: float = 1.0, b: float = 1.0,
		a: float = 1.0) -> void:
	var pResource: Variant = CResourceManager.Instance().GetResourcePointer(c_szFileName)
	if not pResource:
		return
	if not pResource.IsType(CGraphicImage.Type()):
		return
	var pImageInstance: CGraphicExpandedImageInstance = CGraphicExpandedImageInstance.New()
	pImageInstance.SetImagePointer(pResource)
	pImageInstance.SetDiffuseColor(r, g, b, a)
	if pImageInstance.IsEmpty():
		CGraphicExpandedImageInstance.Delete(pImageInstance)
		return
	pImageInstance.SetScale(m_fScaleX, m_fScaleY)
	m_ImageVector.push_back(pImageInstance)
	# BYTE m_bycurIndex = rand() % size
	m_bycurIndex = (randi() % m_ImageVector.size()) & 0xff


# PythonWindow.cpp:1784 CAniImageBox::SetRenderingRect
func SetRenderingRect(fLeft: float, fTop: float, fRight: float, fBottom: float) -> void:
	for pInstance: CGraphicExpandedImageInstance in m_ImageVector:
		pInstance.SetRenderingRect(fLeft, fTop, fRight, fBottom)


# PythonWindow.cpp:1802 CAniImageBox::SetRenderingMode
func SetRenderingMode(iMode: int) -> void:
	for pInstance: CGraphicExpandedImageInstance in m_ImageVector:
		pInstance.SetRenderingMode(iMode)


# PythonWindow.cpp:1817 CAniImageBox::SetAniImgScale
func SetAniImgScale(fScaleX: float, fScaleY: float) -> void:
	m_fScaleX = fScaleX
	m_fScaleY = fScaleY
	for pInstance: CGraphicExpandedImageInstance in m_ImageVector:
		pInstance.SetScale(m_fScaleX, m_fScaleY)


# PythonWindow.cpp:1829 CAniImageBox::ResetFrame
func ResetFrame() -> void:
	m_bycurIndex = 0


# PythonWindow.cpp:1834 CAniImageBox::OnUpdate. Both counters are BYTEs.
func OnUpdate() -> void:
	m_bycurDelay = (m_bycurDelay + 1) & 0xff
	if m_bycurDelay < m_byDelay:
		return
	m_bycurDelay = 0
	m_bycurIndex = (m_bycurIndex + 1) & 0xff
	if m_bycurIndex >= m_ImageVector.size():
		m_bycurIndex = 0
		OnEndFrame()


# PythonWindow.cpp:1850 CAniImageBox::OnRender
func OnRender() -> void:
	if m_bycurIndex < m_ImageVector.size():
		var pImage: CGraphicExpandedImageInstance = m_ImageVector[m_bycurIndex]
		pImage.Render()


# PythonWindow.cpp:1868 CAniImageBox::OnChangePosition
func OnChangePosition() -> void:
	for pInstance: CGraphicExpandedImageInstance in m_ImageVector:
		pInstance.SetPosition(float(m_rect.left), float(m_rect.top))


# PythonWindow.cpp:1876 CAniImageBox::OnEndFrame
func OnEndFrame() -> void:
	CallHandler(m_poHandler, "OnEndFrame")


# PythonWindow.h:471 CAniImageBox::GetImageVector (__BL_ENABLE_PICKUP_ITEM_EFFECT__)
func GetImageVector() -> Array:
	return m_ImageVector
