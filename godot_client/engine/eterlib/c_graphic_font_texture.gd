# EterLib/GrpFontTexture.cpp: CGraphicFontTexture, the glyph atlas of one font. Each new
# character is drawn by GDI (Gdi.TextOutW) into a DIB, thresholded to white or clear, and the DIB
# is copied into an A4R4G4B4 texture page; a full page starts a new one.
#
# The page holds RGBA8 instead of A4R4G4B4; a WORD 0xffff is opaque white and 0 is clear, as in
# the original, and any other WORD (ink outside a cell, which the original copies raw) is widened
# nibble by nibble. UpdateTexture copies only the rows changed since the last copy, which gives the
# same page as copying the whole DIB.
class_name CGraphicFontTexture
extends CGraphicTexture


## GrpFontTexture.h:13 TCharacterInfomation
class TCharacterInfomation:
	extends RefCounted
	var index: int = 0
	var width: int = 0
	var height: int = 0
	var left: float = 0.0
	var top: float = 0.0
	var right: float = 0.0
	var bottom: float = 0.0
	var advance: float = 0.0


var m_dib: CGraphicDib = CGraphicDib.new()
var m_hFontOld: Gdi.HFONT = null
var m_hFont: Gdi.HFONT = null
var m_pFontTextureVector: Array[CGraphicImageTexture] = []
var m_charInfoMap: Dictionary = {}  # codePage << 32 | wchar -> TCharacterInfomation
var m_fontMap: Dictionary = {}  # codePage -> Gdi.HFONT
var m_x: int = 0
var m_y: int = 0
var m_step: int = 0
var m_isDirty: bool = false
var m_fontName: String = ""
var m_fontSize: int = 0
var m_bItalic: bool = false
var m_bBold: bool = false

# The rows of the DIB changed since the last UpdateTexture, and the page's RGBA8 bytes.
var _dirtyTop: int = 0x7fffffff
var _dirtyBottom: int = -1
var _rgba: PackedByteArray = PackedByteArray()


# GrpFontTexture.cpp:7 CGraphicFontTexture::CGraphicFontTexture
func _init() -> void:
	Initialize()


# GrpFontTexture.cpp:17 CGraphicFontTexture::Initialize
func Initialize() -> void:
	super.Initialize()
	m_hFontOld = null
	m_hFont = null
	m_isDirty = false
	m_bItalic = false
	m_bBold = false


# GrpFontTexture.cpp:27 CGraphicFontTexture::IsEmpty
func IsEmpty() -> bool:
	return m_fontMap.size() == 0


# GrpFontTexture.cpp:32 CGraphicFontTexture::Destroy
func Destroy() -> void:
	var hDC := m_dib.GetDCHandle()
	if hDC:
		hDC.SelectObject(m_hFontOld)
	m_dib.Destroy()
	m_lpd3dTexture = null
	super.Destroy()
	m_pFontTextureVector.clear()
	m_charInfoMap.clear()
	m_fontMap.clear()
	Initialize()


# GrpFontTexture.cpp:62 CGraphicFontTexture::CreateDeviceObjects
func CreateDeviceObjects() -> bool:
	return true


# GrpFontTexture.cpp:67 CGraphicFontTexture::DestroyDeviceObjects
func DestroyDeviceObjects() -> void:
	pass


## D3DCAPS8 MaxTextureWidth/Height: every device Godot runs on exceeds 512.
static func GetMaxTextureWidth() -> int:
	return 16384


static func GetMaxTextureHeight() -> int:
	return 16384


# GrpFontTexture.cpp:71 CGraphicFontTexture::Create
func Create(c_szFontName: String, fontSize: int, bItalic: bool, bBold: bool) -> bool:
	Destroy()
	m_fontName = c_szFontName.substr(0, 31)  # LF_FACESIZE - 1
	m_fontSize = fontSize
	m_bItalic = bItalic
	m_bBold = bBold
	m_x = 0
	m_y = 0
	m_step = 0
	var width := 256
	var height := 256
	if GetMaxTextureWidth() > 512:
		width = 512
	if GetMaxTextureHeight() > 512:
		height = 512
	if not m_dib.Create(null, width, height):
		return false
	var hDC := m_dib.GetDCHandle()
	m_hFont = GetFont(EterLibUtil.GetDefaultCodePage())
	m_hFontOld = hDC.SelectObject(m_hFont)
	hDC.SetTextColor(0xffffff)
	hDC.SetBkColor(0)
	if not AppendTexture():
		return false
	return true


# GrpFontTexture.cpp:110 CGraphicFontTexture::GetFont. The face is m_fontName; lfCharSet (from
# the code page) only steers GDI's choice among faces, which the port's mapper does not have.
func GetFont(codePage: int) -> Gdi.HFONT:
	if m_fontMap.has(codePage):
		return m_fontMap[codePage]
	var hFont := Gdi.CreateFontIndirect(m_fontSize, Gdi.FW_BOLD if m_bBold else Gdi.FW_NORMAL,
			m_bItalic, m_fontName)
	m_fontMap[codePage] = hFont
	return hFont


# GrpFontTexture.cpp:149 CGraphicFontTexture::AppendTexture (D3DFMT_A4R4G4B4)
func AppendTexture() -> bool:
	var pNewTexture := CGraphicImageTexture.new()
	if not pNewTexture.Create(m_dib.GetWidth(), m_dib.GetHeight(), 26):
		return false
	m_pFontTextureVector.push_back(pNewTexture)
	_rgba = PackedByteArray()
	_rgba.resize(m_dib.GetWidth() * m_dib.GetHeight() * 4)
	_rgba.fill(0)
	_dirtyTop = 0
	_dirtyBottom = m_dib.GetHeight() - 1
	return true


# GrpFontTexture.cpp:163 CGraphicFontTexture::UpdateTexture
func UpdateTexture() -> bool:
	if not m_isDirty:
		return true
	m_isDirty = false
	if m_pFontTextureVector.is_empty():
		return false
	var pFontTexture: CGraphicImageTexture = m_pFontTextureVector.back()
	var img := pFontTexture.Lock()
	if img == null:
		return false
	var width := m_dib.GetWidth()
	var height := m_dib.GetHeight()
	var pdwSrc := m_dib.GetPointer()
	for y in range(maxi(_dirtyTop, 0), mini(_dirtyBottom + 1, height)):
		var row := y * width
		for x in width:
			var w := pdwSrc[row + x] & 0xffff  # pwDst[x] = pdwSrc[x] (WORD)
			var o := (row + x) * 4
			if w == 0xffff:
				_rgba[o] = 255
				_rgba[o + 1] = 255
				_rgba[o + 2] = 255
				_rgba[o + 3] = 255
			elif w == 0:
				_rgba[o] = 0
				_rgba[o + 1] = 0
				_rgba[o + 2] = 0
				_rgba[o + 3] = 0
			else:
				_rgba[o] = ((w >> 8) & 0xf) * 17
				_rgba[o + 1] = ((w >> 4) & 0xf) * 17
				_rgba[o + 2] = (w & 0xf) * 17
				_rgba[o + 3] = ((w >> 12) & 0xf) * 17
	_dirtyTop = 0x7fffffff
	_dirtyBottom = -1
	img.set_data(width, height, false, Image.FORMAT_RGBA8, _rgba)
	pFontTexture.Unlock()
	return true


# GrpFontTexture.cpp:195 CGraphicFontTexture::GetCharacterInfomation
func GetCharacterInfomation(codePage: int, keyValue: int) -> TCharacterInfomation:
	var code := (codePage << 32) | (keyValue & 0xffffffff)
	if m_charInfoMap.has(code):
		return m_charInfoMap[code]
	return UpdateCharacterInfomation(code)


# GrpFontTexture.cpp:211 CGraphicFontTexture::UpdateCharacterInfomation
## code is TCharacterKey (codePage, wchar) packed as codePage << 32 | wchar.
func UpdateCharacterInfomation(code: int) -> TCharacterInfomation:
	var hDC := m_dib.GetDCHandle()
	if hDC == null:
		return null
	var hFont := GetFont(code >> 32)
	hDC.SelectObject(hFont)
	var keyValue: int = code & 0xffffffff
	if keyValue == 0x08:
		keyValue = 0x20  # the Arabic tab marker draws as a space
	var ch := String.chr(keyValue)
	var size := Gdi.GetTextExtentPoint32W(hFont, ch)
	var stABC := Gdi.GetCharABCWidthsFloatW(hFont, keyValue)
	var cx := int(stABC[1])
	if float(stABC[0]) > 0.0:
		cx += int(ceilf(stABC[0]))
	if float(stABC[2]) > 0.0:
		cx += int(ceilf(stABC[2]))
	cx += 1
	var cy := size.y
	var lAdvance := int(ceilf(float(stABC[0]) + float(stABC[1]) + float(stABC[2])))
	var width := m_dib.GetWidth()
	var height := m_dib.GetHeight()
	if m_x + cx >= (width - 1):
		m_y += (m_step + 1)
		m_step = 0
		m_x = 0
		if m_y + cy >= (height - 1):
			if not UpdateTexture():
				return null
			if not AppendTexture():
				return null
			m_y = 0
	hDC.TextOutW(m_x, m_y, ch)
	var pdwDIBData := m_dib.GetPointer()
	for nChrY in cy:
		var row := (m_y + nChrY) * width + m_x
		for nChrX in cx:
			pdwDIBData[row + nChrX] = 0xffff if (pdwDIBData[row + nChrX] & 0xff) != 0 else 0
	# The ink may reach outside the cell; the rows it can touch are the cell's plus the glyph's.
	var g := Gdi._GetGlyph(hFont, keyValue)
	_dirtyTop = mini(_dirtyTop, m_y + mini(0, g.top))
	_dirtyBottom = maxi(_dirtyBottom, m_y + maxi(cy, g.top + g.h) - 1)
	var rhwidth := 1.0 / float(width)
	var rhheight := 1.0 / float(height)
	var rNewCharInfo := TCharacterInfomation.new()
	rNewCharInfo.index = m_pFontTextureVector.size() - 1
	rNewCharInfo.width = cx
	rNewCharInfo.height = cy
	rNewCharInfo.left = float(m_x) * rhwidth
	rNewCharInfo.top = float(m_y) * rhheight
	rNewCharInfo.right = float(m_x + cx) * rhwidth
	rNewCharInfo.bottom = float(m_y + cy) * rhheight
	rNewCharInfo.advance = float(lAdvance)
	m_charInfoMap[code] = rNewCharInfo
	m_x += cx
	if m_step < cy:
		m_step = cy
	m_isDirty = true
	return rNewCharInfo


# GrpFontTexture.cpp:306 CGraphicFontTexture::CheckTextureIndex
func CheckTextureIndex(dwTexture: int) -> bool:
	return dwTexture >= 0 and dwTexture < m_pFontTextureVector.size()


# GrpFontTexture.cpp:314 CGraphicFontTexture::SelectTexture
func SelectTexture(dwTexture: int) -> void:
	m_lpd3dTexture = m_pFontTextureVector[dwTexture].GetD3DTexture()


# GrpFontTexture.cpp:320 CGraphicFontTexture::GetTexture
func GetTexture(dwTexture: int) -> CGraphicImageTexture:
	return m_pFontTextureVector[dwTexture]
