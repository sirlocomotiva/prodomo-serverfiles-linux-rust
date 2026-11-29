# EterLib/GrpDIB.cpp: CGraphicDib, a 32-bit top-down DIB section with a memory DC. The pixels
# are a PackedInt32Array of 0x00RRGGBB (Packed arrays are shared by reference when passed, so
# Gdi.TextOutW writes into this buffer). The DC's state is the selected font, the text colour,
# the background mode and the background colour.
class_name CGraphicDib
extends RefCounted

var m_width: int = 0
var m_height: int = 0
var m_pvBuf: PackedInt32Array = PackedInt32Array()
var m_bCreated: bool = false

# The DC (CreateCompatibleDC): what SelectObject, SetTextColor, SetBkMode, SetBkColor set.
var m_hFont: Gdi.HFONT = null
var m_textColor: int = 0
var m_bkMode: int = Gdi.OPAQUE
var m_bkColor: int = 0xffffff


# GrpDIB.cpp:4 CGraphicDib::CGraphicDib
func _init() -> void:
	Initialize()


# GrpDIB.cpp:14 CGraphicDib::Initialize
func Initialize() -> void:
	m_pvBuf = PackedInt32Array()
	m_width = 0
	m_height = 0
	m_bCreated = false
	m_hFont = null
	m_textColor = 0
	m_bkMode = Gdi.OPAQUE
	m_bkColor = 0xffffff


# GrpDIB.cpp:23 CGraphicDib::Destroy
func Destroy() -> void:
	Initialize()


# GrpDIB.cpp:31 CGraphicDib::Create: a zeroed DIB section; the DC's text colour is white.
func Create(_hDC: Variant, width: int, height: int) -> bool:
	Destroy()
	m_width = width
	m_height = height
	m_pvBuf.resize(width * height)
	m_pvBuf.fill(0)
	m_bCreated = true
	m_textColor = 0xffffff  # ::SetTextColor(m_hDC, RGB(255, 255, 255))
	return true


# GrpDIB.cpp:66 CGraphicDib::GetDCHandle: the DIB stands for its DC (null before Create).
func GetDCHandle() -> CGraphicDib:
	return self if m_bCreated else null


# GrpDIB.cpp:71 CGraphicDib::SetBkMode
func SetBkMode(iBkMode: int) -> void:
	m_bkMode = iBkMode


## SelectObject(hDC, hFont): returns the font that was selected.
func SelectObject(hFont: Gdi.HFONT) -> Gdi.HFONT:
	var old := m_hFont
	m_hFont = hFont
	return old


## SetTextColor(hDC, COLORREF)
func SetTextColor(color: int) -> void:
	m_textColor = color


## SetBkColor(hDC, COLORREF)
func SetBkColor(color: int) -> void:
	m_bkColor = color


## TextOutW(hDC, ix, iy, text, n) with the DC's font and colours.
func TextOutW(ix: int, iy: int, text: String) -> void:
	if m_hFont == null:
		return
	Gdi.TextOutW(m_pvBuf, m_width, m_height, ix, iy, text, m_hFont, m_textColor, m_bkMode, m_bkColor)


# GrpDIB.cpp:76 CGraphicDib::TextOut (black background). The ANSI string is already text here.
func TextOut(ix: int, iy: int, c_szText: String) -> void:
	SetBkColor(0)
	TextOutW(ix, iy, c_szText)


# GrpDIB.cpp:100 CGraphicDib::GetPointer
func GetPointer() -> PackedInt32Array:
	return m_pvBuf


# GrpDIB.cpp:105 CGraphicDib::GetWidth
func GetWidth() -> int:
	return m_width


# GrpDIB.cpp:110 CGraphicDib::GetHeight
func GetHeight() -> int:
	return m_height
