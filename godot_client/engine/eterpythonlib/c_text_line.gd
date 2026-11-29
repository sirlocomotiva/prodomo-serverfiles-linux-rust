# PythonWindow.cpp: UI::CTextLine, a window that draws one CGraphicTextInstance.
# ENABLE_MULTI_TEXTLINE is live.
class_name CTextLine
extends CWindow

# EterBase CP_ARABIC
const CP_ARABIC := 1256

var m_TextInstance: CGraphicTextInstance = CGraphicTextInstance.new()


# PythonWindow.cpp:1112 CTextLine::CTextLine
func _init(ppyObject: Object = null) -> void:
	super(ppyObject)
	m_TextInstance.SetColor(0.78, 0.78, 0.78)
	m_TextInstance.SetHorizonalAlign(CGraphicTextInstance.HORIZONTAL_ALIGN_LEFT)
	m_TextInstance.SetVerticalAlign(CGraphicTextInstance.VERTICAL_ALIGN_TOP)


# PythonWindow.cpp:1125 CTextLine::SetMax
func SetMax(iMax: int) -> void:
	m_TextInstance.SetMax(iMax)


# PythonWindow.cpp:1129 CTextLine::SetHorizontalAlign (the text's alignment, not the window's)
func SetHorizontalAlign(iType: int) -> void:
	m_TextInstance.SetHorizonalAlign(iType)


# PythonWindow.cpp:1133 CTextLine::SetVerticalAlign
func SetVerticalAlign(iType: int) -> void:
	m_TextInstance.SetVerticalAlign(iType)


# PythonWindow.cpp:1137 CTextLine::SetSecret
func SetSecret(bFlag: Variant) -> void:
	m_TextInstance.SetSecret(true if bFlag else false)


# PythonWindow.cpp:1141 CTextLine::SetOutline
func SetOutline(bFlag: Variant) -> void:
	m_TextInstance.SetOutline(true if bFlag else false)


# PythonWindow.cpp:1145 CTextLine::SetFeather
func SetFeather(bFlag: Variant) -> void:
	m_TextInstance.SetFeather(true if bFlag else false)


# PythonWindow.cpp:1149 CTextLine::SetMultiLine
func SetMultiLine(bFlag: Variant) -> void:
	m_TextInstance.SetMultiLine(true if bFlag else false)


# PythonWindow.cpp:1153 CTextLine::SetFontName
func SetFontName(c_szFontName: String) -> void:
	var stFontName: String = c_szFontName
	stFontName += ".fnt"
	var rkResMgr: CResourceManager = CResourceManager.Instance()
	var pkRes: Variant = rkResMgr.GetTypeResourcePointer(stFontName)
	var pkResFont: CGraphicText = pkRes as CGraphicText
	m_TextInstance.SetTextPointer(pkResFont)


# PythonWindow.cpp:1163 CTextLine::SetFontColor
func SetFontColor(dwColor: int) -> void:
	m_TextInstance.SetColor(dwColor)


# PythonWindow.cpp:1167 CTextLine::SetLimitWidth
func SetLimitWidth(fWidth: float) -> void:
	m_TextInstance.SetLimitWidth(fWidth)


# PythonWindow.cpp:1171 CTextLine::SetText
func SetText(c_szText: String) -> void:
	OnSetText(c_szText)


# PythonWindow.cpp:1175 CTextLine::GetTextSize, returning [width, height]
func GetTextSize() -> Array:
	return m_TextInstance.GetTextSize()


# PythonWindow.cpp:1180 CTextLine::GetTextLineCount (ENABLE_MULTI_TEXTLINE)
func GetTextLineCount() -> int:
	return m_TextInstance.GetTextLineCount()


# PythonWindow.cpp:1184 CTextLine::DisableEnterToken (ENABLE_MULTI_TEXTLINE)
func DisableEnterToken() -> void:
	m_TextInstance.DisableEnterToken()


# PythonWindow.cpp:1188 CTextLine::SetLineHeight (ENABLE_MULTI_TEXTLINE)
func SetLineHeight(iHeight: int) -> void:
	m_TextInstance.SetLineHeight(iHeight)


# PythonWindow.cpp:1192 CTextLine::GetLineHeight (ENABLE_MULTI_TEXTLINE)
func GetLineHeight() -> int:
	return m_TextInstance.GetLineHeight()


# PythonWindow.cpp:1197 CTextLine::GetText
func GetText() -> String:
	return m_TextInstance.GetValueStringReference()


# PythonWindow.cpp:1201 CTextLine::ShowCursor
func ShowCursor() -> void:
	m_TextInstance.ShowCursor()


# PythonWindow.cpp:1205 CTextLine::HideCursor
func HideCursor() -> void:
	m_TextInstance.HideCursor()


# PythonWindow.cpp:1212 CTextLine::GetCursorPosition
func GetCursorPosition() -> int:
	var kPos: Array = GetMouseLocalPosition()
	return m_TextInstance.PixelPositionToCharacterPosition(kPos[0])


# PythonWindow.cpp:1219 CTextLine::OnSetText
func OnSetText(c_szText: String) -> void:
	m_TextInstance.SetValue(c_szText)
	m_TextInstance.Update()


# PythonWindow.cpp:1229 CTextLine::OnUpdate (__BL_CLIP_MASK__). It does not call the Python
# OnUpdate, as in the original.
func OnUpdate() -> void:
	if not IsShow():
		return
	if m_bEnableMask and m_pMaskWindow:
		m_rMaskRect = m_pMaskWindow.GetRect()
	m_TextInstance.Update()


# PythonWindow.cpp:1239 CTextLine::OnRender (__BL_CLIP_MASK__)
func OnRender() -> void:
	if IsShow():
		m_TextInstance.Render(m_rMaskRect if m_bEnableMask else null)


# PythonWindow.cpp:1258 CTextLine::OnChangePosition
func OnChangePosition() -> void:
	if EterLibUtil.GetDefaultCodePage() == CP_ARABIC:
		m_TextInstance.SetPosition(m_rect.right, m_rect.top)
	else:
		m_TextInstance.SetPosition(m_rect.left, m_rect.top)
