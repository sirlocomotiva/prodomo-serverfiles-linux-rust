# PythonWindow.cpp: UI::CNumberLine, a number drawn with one image per character.
class_name CNumberLine
extends CWindow

var m_strPath: String = ""
var m_strNumber: String = ""
var m_ImageInstanceVector: Array = []
var m_iHorizontalAlign: int = HORIZONTAL_ALIGN_LEFT
var m_dwWidthSummary: int = 0


# PythonWindow.cpp:1276 CNumberLine::CNumberLine(PyObject *), and :1282 the CNumberLine(CWindow *)
# overload, which sets the parent and no handler (pass `pParent`).
func _init(ppyObject: Object = null, pParent: CWindow = null) -> void:
	super(ppyObject)
	m_strPath = "d:/ymir work/ui/game/taskbar/"
	m_iHorizontalAlign = HORIZONTAL_ALIGN_LEFT
	m_dwWidthSummary = 0
	if pParent:
		m_pParent = pParent


# PythonWindow.cpp:1295 CNumberLine::SetPath
func SetPath(c_szPath: String) -> void:
	m_strPath = c_szPath


# PythonWindow.cpp:1299 CNumberLine::SetHorizontalAlign (the digits' alignment)
func SetHorizontalAlign(iType: int) -> void:
	m_iHorizontalAlign = iType


# PythonWindow.h CNumberLine::GetImageVector (__BL_ENABLE_PICKUP_ITEM_EFFECT__)
func GetImageVector() -> Array:
	return m_ImageInstanceVector


# PythonWindow.cpp:1303 CNumberLine::SetNumber
func SetNumber(c_szNumber: String) -> void:
	if m_strNumber == c_szNumber:
		return
	ClearNumber()
	m_strNumber = c_szNumber
	for i in range(m_strNumber.length()):
		var cChar: String = m_strNumber[i]
		var strImageFileName: String
		if ":" == cChar:
			strImageFileName = m_strPath + "colon.sub"
		elif "?" == cChar:
			strImageFileName = m_strPath + "questionmark.sub"
		elif "/" == cChar:
			strImageFileName = m_strPath + "slash.sub"
		elif "%" == cChar:
			strImageFileName = m_strPath + "percent.sub"
		elif "+" == cChar:
			strImageFileName = m_strPath + "plus.sub"
		elif "m" == cChar:
			strImageFileName = m_strPath + "m.sub"
		elif "g" == cChar:
			strImageFileName = m_strPath + "g.sub"
		elif "p" == cChar:
			strImageFileName = m_strPath + "p.sub"
		elif cChar >= "0" and cChar <= "9":
			strImageFileName = m_strPath
			strImageFileName += cChar
			strImageFileName += ".sub"
		else:
			continue
		if not CResourceManager.Instance().IsFileExist(strImageFileName):
			continue
		var pImage: Variant = CResourceManager.Instance().GetResourcePointer(strImageFileName)
		var pInstance: CGraphicImageInstance = CGraphicImageInstance.New()
		pInstance.SetImagePointer(pImage)
		m_ImageInstanceVector.push_back(pInstance)
		m_dwWidthSummary += pInstance.GetWidth()


# PythonWindow.cpp:1371 CNumberLine::ClearNumber
func ClearNumber() -> void:
	m_ImageInstanceVector.clear()
	m_dwWidthSummary = 0
	m_strNumber = ""


# PythonWindow.cpp:1378 CNumberLine::OnRender
func OnRender() -> void:
	for pInstance: CGraphicImageInstance in m_ImageInstanceVector:
		pInstance.Render()


# PythonWindow.cpp:1386 CNumberLine::OnChangePosition
func OnChangePosition() -> void:
	var ix: int = m_x
	var iy: int = m_y
	if m_pParent:
		ix = m_rect.left
		iy = m_rect.top
	match m_iHorizontalAlign:
		HORIZONTAL_ALIGN_LEFT:
			pass
		HORIZONTAL_ALIGN_CENTER:
			ix -= m_dwWidthSummary / 2
		HORIZONTAL_ALIGN_RIGHT:
			ix -= m_dwWidthSummary
	for pInstance: CGraphicImageInstance in m_ImageInstanceVector:
		pInstance.SetPosition(ix, iy)
		ix += pInstance.GetWidth()
