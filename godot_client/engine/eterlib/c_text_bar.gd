# EterLib/TextBar.cpp: CTextBar, a CDibBar that GDI writes text into (grp.CreateTextBar).
class_name CTextBar
extends CDibBar

var m_hFont: Gdi.HFONT = null
var m_hOldFont: Gdi.HFONT = null
var m_fontSize: int = 12
var m_isBold: bool = false

static var _tagRegex: RegEx = null


# TextBar.cpp:84 CTextBar::CTextBar
func _init(fontSize: int = 12, isBold: bool = false) -> void:
	m_hOldFont = null
	m_fontSize = fontSize
	m_isBold = isBold


# TextBar.cpp:5 CTextBar::__SetFont: the code page's face (Arial for the europe code pages).
func __SetFont(fontSize: int, isBold: bool) -> void:
	var iCodePage := EterLibUtil.GetDefaultCodePage()
	m_hFont = Gdi.CreateFontIndirect(fontSize, Gdi.FW_BOLD if isBold else Gdi.FW_NORMAL, false,
			EterLibUtil.GetFontFaceFromCodePage(iCodePage))
	var hdc := m_dib.GetDCHandle()
	m_hOldFont = hdc.SelectObject(m_hFont)


# TextBar.cpp:38 CTextBar::SetTextColor (RGB(r, g, b) is 0x00BBGGRR)
func SetTextColor(r: int, g: int, b: int) -> void:
	m_dib.GetDCHandle().SetTextColor((r & 0xff) | ((g & 0xff) << 8) | ((b & 0xff) << 16))


# TextBar.cpp:44 CTextBar::GetTextExtent: [cx, cy]
func GetTextExtent(c_szText: String) -> Array:
	var hdc := m_dib.GetDCHandle()
	if hdc == null or hdc.m_hFont == null:
		return [0, 0]
	var size := Gdi.GetTextExtentPoint32W(hdc.m_hFont, c_szText)
	return [size.x, size.y]


# TextBar.cpp:51 CTextBar::TextOut. The tags are removed first. The original's pattern
# `\|c[a-zA-Z0-9]+` also ate the letters and digits after a colour tag's eight hex digits, so
# the first word of coloured text vanished; the port removes the tag's eight characters only
# (Defect). A bold bar centres the text in 500 pixels whatever its width (a Quirk).
func TextOut(ix: int, iy: int, c_szText: String) -> void:
	if _tagRegex == null:
		_tagRegex = RegEx.create_from_string("\\|c[a-zA-Z0-9]{1,8}|\\|[r|R|H|h]")
	var x := _tagRegex.sub(c_szText, "", true)
	if m_isBold:
		var size := GetTextExtent(x)
		ix = (500 - int(size[0])) / 2
	m_dib.TextOut(ix, iy, x)
	Invalidate()


# TextBar.cpp:67 CTextBar::OnCreate
func OnCreate() -> void:
	m_dib.SetBkMode(Gdi.TRANSPARENT)
	__SetFont(m_fontSize, m_isBold)
