# EterLib/GrpTextInstance.cpp: CGraphicTextInstance, one string laid out in a font: colour tags,
# hyperlinks, emoji, the secret mask, the limit width, line cuts, the outline and the IME cursor.
# ENABLE_MULTI_TEXTLINE (UserInterface/Locale_inc.h:119) and __BL_CLIP_MASK__ are live.
#
# The text is a String (the client's code-page bytes decoded by whoever sets it). Only the
# europe Locale is ported: the CP_ARABIC branches (right-to-left shaping and alignment) are not.
# An `@dddd` code-page token is removed and switches the code page the glyphs are keyed under,
# as in the original; the text after it is not decoded again, since it is already text
# (Divergence: the original decodes the bytes after the token in that code page).
#
# Defects fixed here (ADR-0008):
# - The line cuts are byte positions of the text, but the original compares them with indices
#   of the drawn characters, which skip the tags; a coloured line before a "\n" broke in the
#   wrong place or not at all. The cuts are mapped to drawn-character indices in Update.
# - The outline pass ignored the line cuts and never raised its line height on a wrap, so a
#   multi-line text's outline was drawn on the first line. Both passes now share one layout.
# - All the quads of a page were drawn as one triangle strip, which joins each character to
#   the next with two extra triangles. Each character is its own quad here.
# - m_dwTextColor was never initialised; it starts white.
class_name CGraphicTextInstance
extends RefCounted

# GrpTextInstance.h:14
const HORIZONTAL_ALIGN_LEFT := 0x01
const HORIZONTAL_ALIGN_CENTER := 0x02
const HORIZONTAL_ALIGN_RIGHT := 0x03
const VERTICAL_ALIGN_TOP := 0x10
const VERTICAL_ALIGN_CENTER := 0x20
const VERTICAL_ALIGN_BOTTOM := 0x30

# GrpTextInstance.cpp:15
const c_fFontFeather := 0.5

static var gs_mx: int = 0
static var gs_my: int = 0
static var gs_hyperlinkText: String = ""


## GrpTextInstance.h:94 SHyperlink
class SHyperlink:
	extends RefCounted
	var sx: int = 0
	var ex: int = 0
	var text: String = ""


## GrpTextInstance.h:102 SEmoji
class SEmoji:
	extends RefCounted
	var x: int = 0
	var pInstance: CGraphicImageInstance = null


var m_dwTextColor: int = 0xffffffff
var m_dwOutLineColor: int = 0xff000000
var m_textWidth: int = 0
var m_textHeight: int = 0
var m_hAlign: int = HORIZONTAL_ALIGN_LEFT
var m_vAlign: int = VERTICAL_ALIGN_TOP
var m_iMax: int = 0
var m_fLimitWidth: float = 1600.0
var m_isCursor: bool = false
var m_isSecret: bool = false
var m_isMultiLine: bool = false
var m_isEnterToken: bool = true
var m_iLineHeight: int = 12
## The line cuts as positions in m_stText (SetValueString), and as drawn-character indices.
var m_vLineCutPos: Array[int] = []
var m_vLineCutCharPos: Array[int] = []
var m_isOutline: bool = false
var m_fFontFeather: float = c_fFontFeather
var m_stText: String = ""
var m_v3Position: Vector3 = Vector3.ZERO
var m_isUpdate: bool = false
var m_isUpdateFontTexture: bool = false
## CGraphicText::TRef
var m_roText: CGraphicText = null
var m_pCharInfoVector: Array = []  # of CGraphicFontTexture.TCharacterInfomation
var m_dwColorInfoVector: Array[int] = []
var m_hyperlinkVector: Array[SHyperlink] = []
var m_emojiVector: Array[SEmoji] = []


# GrpTextInstance.cpp:1374 CGraphicTextInstance::CGraphicTextInstance
func _init() -> void:
	__Initialize()


# GrpTextInstance.cpp:23 CGraphicTextInstance::Hyperlink_UpdateMousePos
static func Hyperlink_UpdateMousePos(x: int, y: int) -> void:
	gs_mx = x
	gs_my = y
	gs_hyperlinkText = ""


# GrpTextInstance.cpp:30 CGraphicTextInstance::Hyperlink_GetText: the hyperlink under the mouse
# ("" when none); the original converts it to the default code page into the caller's buffer.
static func Hyperlink_GetText() -> String:
	return gs_hyperlinkText


# GrpTextInstance.cpp:1014 CGraphicTextInstance::New (the CDynamicPool is the allocator)
static func New() -> CGraphicTextInstance:
	return CGraphicTextInstance.new()


# GrpTextInstance.cpp:1019 CGraphicTextInstance::Delete
static func Delete(pkInst: CGraphicTextInstance) -> void:
	pkInst.Destroy()


# GrpTextInstance.cpp:1004 CGraphicTextInstance::CreateSystem / DestroySystem: the pool.
static func CreateSystem(_uCapacity: int) -> void:
	pass


static func DestroySystem() -> void:
	pass


# GrpTextInstance.cpp:41 CGraphicTextInstance::__DrawCharacter
func __DrawCharacter(pFontTexture: CGraphicFontTexture, codePage: int, text: int, dwColor: int) -> int:
	var pInsCharInfo := pFontTexture.GetCharacterInfomation(codePage, text)
	if pInsCharInfo:
		m_dwColorInfoVector.push_back(dwColor)
		m_pCharInfoVector.push_back(pInsCharInfo)
		m_textWidth = (m_textWidth + int(pInsCharInfo.advance)) & 0xffff
		m_textHeight = maxi(pInsCharInfo.height, m_textHeight)
		return int(pInsCharInfo.advance)
	return 0


func _IsCut(i: int) -> bool:
	return m_vLineCutCharPos.has(i)


# GrpTextInstance.cpp:58 CGraphicTextInstance::__GetTextPos: [x, y]
func __GetTextPos(index: int) -> Array:
	index = mini(index, m_pCharInfoVector.size())
	var sx := 0.0
	var sy := 0.0
	var fFontMaxHeight := 0.0
	for i in index:
		var info: CGraphicFontTexture.TCharacterInfomation = m_pCharInfoVector[i]
		if sx + float(info.width) > m_fLimitWidth:
			sx = 0.0
			sy += fFontMaxHeight
		if m_isEnterToken and _IsCut(i):
			sx = 0.0
			sy += m_iLineHeight if i else 0
		sx += info.advance
		fFontMaxHeight = maxf(float(info.height), fFontMaxHeight)
	return [sx, sy]


static func _isNumberic(c: String) -> bool:
	return c >= "0" and c <= "9"


# GrpTextInstance.cpp:93 IsValidToken
static func IsValidToken(s: String, at: int) -> bool:
	return s[at] == "@" and _isNumberic(s[at + 1]) and _isNumberic(s[at + 2]) \
			and _isNumberic(s[at + 3]) and _isNumberic(s[at + 4])


# GrpTextInstance.cpp:102 FindToken(begin, end): the index of the next `@dddd`, or end.
static func FindToken(s: String, begin: int, end: int) -> int:
	while begin < end:
		var at := s.find("@", begin)
		if at < 0 or at >= end:
			return end
		begin = at
		if end - begin > 5 and IsValidToken(s, begin):
			return begin
		begin += 1
	return end


# GrpTextInstance.cpp:121 ReadToken
static func ReadToken(s: String, at: int) -> int:
	var nRet := s.substr(at + 1, 4).to_int()
	if nRet == 9999:
		return EterLibUtil.CP_UTF8
	return nRet


# EterBase/Utils.h:147 htoi(const wchar_t*, size): -1 on a character that is not hex.
static func htoi(s: String, size: int) -> int:
	var x := 0
	var y := 1
	var i := mini(size, s.length()) - 1
	while i >= 0:
		var c := s.unicode_at(i)
		if c >= 0x30 and c <= 0x39:
			x += y * (c - 0x30)
		elif c >= 0x61 and c <= 0x66:
			x += y * (c - 0x61 + 10)
		elif c >= 0x41 and c <= 0x46:
			x += y * (10 + c - 0x41)
		else:
			return -1
		y <<= 4
		i -= 1
	return x


func _ClearEmoji() -> void:
	for rEmo in m_emojiVector:
		if rEmo.pInstance:
			CGraphicImageInstance.Delete(rEmo.pInstance)
			rEmo.pInstance = null
	m_emojiVector.clear()


# GrpTextInstance.cpp:136 CGraphicTextInstance::Update
func Update() -> void:
	if m_isUpdate:
		return
	if m_roText == null:
		print("CGraphicTextInstance::Update - Font has not been set")
		return
	if m_roText.IsEmpty():
		return
	var pFontTexture := m_roText.GetFontTexturePointer()
	if pFontTexture == null:
		return
	var defCodePage := EterLibUtil.GetDefaultCodePage()
	var dataCodePage := defCodePage
	var pSpaceInfo := pFontTexture.GetCharacterInfomation(dataCodePage, 0x20)
	var spaceHeight := pSpaceInfo.height if pSpaceInfo else 12
	m_pCharInfoVector.clear()
	m_dwColorInfoVector.clear()
	m_hyperlinkVector.clear()
	_ClearEmoji()
	m_textWidth = 0
	m_textHeight = spaceHeight
	var dwColor := m_dwTextColor
	var begin := 0
	var end := m_stText.length()
	# drawnAt[p]: how many characters were drawn before text position p (the line-cut map).
	var drawnAt := PackedInt32Array()
	drawnAt.resize(end + 1)
	while begin < end:
		var token := FindToken(m_stText, begin, end)
		var wText := m_stText.substr(begin, token - begin)
		var wTextLen := wText.length()
		if m_isSecret:
			for i in wTextLen:
				drawnAt[begin + i] = m_pCharInfoVector.size()
				__DrawCharacter(pFontTexture, dataCodePage, 0x2a, dwColor)
		elif defCodePage == EterLibUtil.CP_ARABIC:
			push_error("CGraphicTextInstance::Update: the CP_ARABIC layout is not ported")
		else:
			var x := 0
			var hyperlinkStep := 0
			var kHyperlink := SHyperlink.new()
			var hyperlinkBuffer := ""
			var kEmoji := SEmoji.new()
			var emojiStep := 0
			var emojiBuffer := ""
			var i := 0
			while i < wTextLen:
				var r := TextTag.GetTextTag(wText, i, wTextLen - i)
				var ret: int = r[0]
				var length: int = r[1]
				for k in length:
					if begin + i + k <= end:
						drawnAt[begin + i + k] = m_pCharInfoVector.size()
				if ret == TextTag.TEXT_TAG_PLAIN or ret == TextTag.TEXT_TAG_TAG:
					if hyperlinkStep == 1:
						hyperlinkBuffer += wText[i]
					elif emojiStep == 1:
						emojiBuffer += wText[i]
					else:
						var charWidth := __DrawCharacter(pFontTexture, dataCodePage, wText.unicode_at(i), dwColor)
						kHyperlink.ex += charWidth
						x += charWidth
				else:
					if ret == TextTag.TEXT_TAG_COLOR:
						hyperlinkBuffer = r[2]
						dwColor = htoi(hyperlinkBuffer, 8) & 0xffffffff
					elif ret == TextTag.TEXT_TAG_RESTORE_COLOR:
						dwColor = m_dwTextColor
					elif ret == TextTag.TEXT_TAG_HYPERLINK_START:
						hyperlinkStep = 1
						hyperlinkBuffer = ""
					elif ret == TextTag.TEXT_TAG_HYPERLINK_END:
						if hyperlinkStep == 1:
							hyperlinkStep += 1
							kHyperlink.sx = x
							kHyperlink.ex = x
						else:
							var link := SHyperlink.new()
							link.sx = kHyperlink.sx
							link.ex = kHyperlink.ex
							link.text = hyperlinkBuffer
							kHyperlink.text = hyperlinkBuffer
							m_hyperlinkVector.push_back(link)
							hyperlinkStep = 0
							hyperlinkBuffer = ""
					elif ret == TextTag.TEXT_TAG_EMOJI_START:
						emojiStep = 1
						emojiBuffer = ""
					elif ret == TextTag.TEXT_TAG_EMOJI_END:
						kEmoji.x = x
						var szPath := "icon/%s.tga" % emojiBuffer
						if CResourceManager.Instance().IsFileExist(szPath):
							var pImage := CResourceManager.Instance().GetResourcePointer(szPath) as CGraphicImage
							kEmoji.pInstance = CGraphicImageInstance.New()
							kEmoji.pInstance.SetImagePointer(pImage)
							m_emojiVector.push_back(kEmoji)
							kEmoji = SEmoji.new()
							# The emoji's room is spaces of (space width - 1) pixels each, plus one
							# more when more than a pixel is left over (a Quirk of the original).
							var cell := (pSpaceInfo.width - 1) if pSpaceInfo else 0
							if pImage and cell > 0:
								for _n in pImage.GetWidth() / cell:
									x += __DrawCharacter(pFontTexture, dataCodePage, 0x20, dwColor)
								if pImage.GetWidth() % cell > 1:
									x += __DrawCharacter(pFontTexture, dataCodePage, 0x20, dwColor)
						emojiStep = 0
						emojiBuffer = ""
				i += length
		if token < end:
			for k in 5:
				drawnAt[token + k] = m_pCharInfoVector.size()
			dataCodePage = ReadToken(m_stText, token)
			begin = token + 5
		else:
			begin = token
	drawnAt[end] = m_pCharInfoVector.size()
	m_vLineCutCharPos.clear()
	for p in m_vLineCutPos:
		m_vLineCutCharPos.push_back(drawnAt[clampi(p, 0, end)])
	pFontTexture.UpdateTexture()
	m_isUpdate = true


## The position of each drawn character, as the main pass of Render lays them out:
## [[index, x, y], ...]. Both passes of Render use it (see the Defects above).
func _Layout(fStanX: float, fStanY: float, pClipRect: Variant) -> Array:
	var out := []
	var fCurX := fStanX
	var fCurY := fStanY
	var fFontMaxHeight := 0.0
	for i in m_pCharInfoVector.size():
		var info: CGraphicFontTexture.TCharacterInfomation = m_pCharInfoVector[i]
		var fFontWidth := float(info.width)
		var fFontHeight := float(info.height)
		fFontMaxHeight = maxf(fFontHeight, info.height)
		var fFontAdvance := info.advance
		if (fCurX + fFontWidth) - m_v3Position.x > m_fLimitWidth:
			if m_isMultiLine:
				fCurX = fStanX
				fCurY += fFontMaxHeight
			else:
				break
		if m_isEnterToken and _IsCut(i):
			match m_hAlign:
				HORIZONTAL_ALIGN_LEFT:
					fCurX = fStanX
				HORIZONTAL_ALIGN_CENTER:
					fCurX = fStanX + float(m_textWidth - GetTextWidth(i)) / 2.0
				HORIZONTAL_ALIGN_RIGHT:
					fCurX = fStanX + float(m_textWidth - GetTextWidth(i))
			# The first line moves down one line height too (the cut at 0): a Quirk kept, since
			# every multi-line text in the UI is placed with it.
			fCurY += m_iLineHeight
		if pClipRect != null and fCurY <= float(pClipRect.top):
			fCurX += fFontAdvance
			continue
		out.append([i, fCurX, fCurY])
		fCurX += fFontAdvance
	return out


# GrpTextInstance.cpp:540 CGraphicTextInstance::Render(RECT* pClipRect)
func Render(pClipRect: Variant = null) -> void:
	if not m_isUpdate:
		return
	var pkText := m_roText
	if pkText == null:
		return
	var pFontTexture := pkText.GetFontTexturePointer()
	if pFontTexture == null:
		return
	var fStanX := m_v3Position.x
	var fStanY := m_v3Position.y + 1.0
	match m_hAlign:
		HORIZONTAL_ALIGN_RIGHT:
			fStanX -= m_textWidth
		HORIZONTAL_ALIGN_CENTER:
			fStanX -= float(m_textWidth / 2)
	match m_vAlign:
		VERTICAL_ALIGN_BOTTOM:
			fStanY -= m_textHeight
		VERTICAL_ALIGN_CENTER:
			fStanY -= float(m_textHeight) / 2.0
	var st := CStateManager.Instance()
	st.SaveRenderState(CStateManager.D3DRS_SRCBLEND, CStateManager.D3DBLEND_SRCALPHA)
	st.SaveRenderState(CStateManager.D3DRS_DESTBLEND, CStateManager.D3DBLEND_INVSRCALPHA)
	var dwFogEnable := st.GetRenderState(CStateManager.D3DRS_FOGENABLE)
	var dwLighting := st.GetRenderState(CStateManager.D3DRS_LIGHTING)
	st.SetRenderState(CStateManager.D3DRS_FOGENABLE, 0)
	st.SetRenderState(CStateManager.D3DRS_LIGHTING, 0)

	# verticesMap: per font page, the quads (outline first, then the text).
	var verticesMap := {}
	var layout := _Layout(fStanX, fStanY, pClipRect)
	var z := m_v3Position.z
	const fFontHalfWeight := 1.0
	if m_isOutline:
		var feather := 0.0  # m_fFontFeather is not applied by the original
		for e: Array in layout:
			var info: CGraphicFontTexture.TCharacterInfomation = m_pCharInfoVector[e[0]]
			var fFontSx: float = float(e[1]) - 0.5
			var fFontSy: float = float(e[2]) - 0.5
			var fFontEx := fFontSx + float(info.width)
			var fFontEy := fFontSy + float(info.height)
			var c := m_dwOutLineColor
			_Quad(verticesMap, info, c, fFontSx - fFontHalfWeight - feather, fFontSy - feather,
					fFontEx - fFontHalfWeight + feather, fFontEy + feather, z)
			_Quad(verticesMap, info, c, fFontSx + fFontHalfWeight - feather, fFontSy - feather,
					fFontEx + fFontHalfWeight + feather, fFontEy + feather, z)
			_Quad(verticesMap, info, c, fFontSx - feather, fFontSy - fFontHalfWeight - feather,
					fFontEx + feather, fFontEy - fFontHalfWeight + feather, z)
			_Quad(verticesMap, info, c, fFontSx - feather, fFontSy + fFontHalfWeight - feather,
					fFontEx + feather, fFontEy + fFontHalfWeight + feather, z)
	for e: Array in layout:
		var info: CGraphicFontTexture.TCharacterInfomation = m_pCharInfoVector[e[0]]
		var fFontSx: float = float(e[1]) - 0.5
		var fFontSy: float = float(e[2]) - 0.5
		_Quad(verticesMap, info, m_dwColorInfoVector[e[0]], fFontSx, fFontSy,
				fFontSx + float(info.width), fFontSy + float(info.height), z)
	var pages := verticesMap.keys()
	pages.sort()
	for page: int in pages:
		var batch: Array = verticesMap[page]
		st.SetTexture(0, pFontTexture.GetTexture(page).GetD3DTexture())
		st.DrawIndexedPrimitive(CStateManager.D3DPT_TRIANGLELIST, batch[3], batch[0], batch[1], batch[2])

	if m_isCursor:
		var curpos := CIME_GetCurPos()
		var compend := curpos + CIME_GetCompLen()
		var s := __GetTextPos(curpos)
		var sx: float = s[0]
		var sy: float = s[1]
		var ex: float
		var diffuse: int
		if curpos < compend:
			diffuse = 0x7fffffff
			ex = __GetTextPos(compend)[0]
		else:
			diffuse = 0xffffffff
			ex = sx + 2
		sx += m_v3Position.x
		sy += m_v3Position.y
		ex += m_v3Position.x
		var ey := sy + m_textHeight
		match m_vAlign:
			VERTICAL_ALIGN_BOTTOM:
				sy -= m_textHeight
			VERTICAL_ALIGN_CENTER:
				sy -= float(m_textHeight) / 2.0
		st.SetTexture(0, null)
		st.DrawIndexedPrimitive(CStateManager.D3DPT_TRIANGLELIST, CGraphicBase.GetDefaultIndexBuffer(CGraphicBase.DEFAULT_IB_FILL_RECT),
				PackedVector3Array([Vector3(sx, sy, 0), Vector3(ex, sy, 0), Vector3(sx, ey, 0), Vector3(ex, ey, 0)]),
				PackedInt64Array([diffuse, diffuse, diffuse, diffuse]))
		var ulbegin := CIME_GetULBegin()
		var ulend := CIME_GetULEnd()
		if ulbegin < ulend:
			sx = __GetTextPos(curpos + ulbegin)[0]
			var u := __GetTextPos(curpos + ulend)
			ex = u[0]
			sy = u[1]
			sx += m_v3Position.x
			sy += m_v3Position.y + m_textHeight
			ex += m_v3Position.x
			ey = sy + 2
			st.DrawIndexedPrimitive(CStateManager.D3DPT_TRIANGLELIST, CGraphicImageInstance.FILL_RECT_INDICES,
					PackedVector3Array([Vector3(sx, sy, 0), Vector3(ex, sy, 0), Vector3(sx, ey, 0), Vector3(ex, ey, 0)]),
					PackedInt64Array([0xFFFF0000, 0xFFFF0000, 0xFFFF0000, 0xFFFF0000]))

	st.RestoreRenderState(CStateManager.D3DRS_SRCBLEND)
	st.RestoreRenderState(CStateManager.D3DRS_DESTBLEND)
	st.SetRenderState(CStateManager.D3DRS_FOGENABLE, dwFogEnable)
	st.SetRenderState(CStateManager.D3DRS_LIGHTING, dwLighting)

	if m_hyperlinkVector.size() != 0:
		var lx := int(gs_mx - m_v3Position.x)
		var ly := int(gs_my - m_v3Position.y)
		if lx >= 0 and ly >= 0 and lx < m_textWidth and ly < m_textHeight:
			for link in m_hyperlinkVector:
				if lx >= link.sx and lx < link.ex:
					gs_hyperlinkText = link.text
					break

	for rEmo in m_emojiVector:
		if rEmo.pInstance:
			rEmo.pInstance.SetPosition(fStanX + rEmo.x, (fStanY + 7.0) - (rEmo.pInstance.GetHeight() / 2))
			rEmo.pInstance.Render()


## One character's quad (the original's vertex order: (sx,sy) (sx,ey) (ex,sy) (ex,ey)), added to
## its page's batch [positions, colours, uvs, indices].
static func _Quad(verticesMap: Dictionary, info: CGraphicFontTexture.TCharacterInfomation, color: int,
		sx: float, sy: float, ex: float, ey: float, z: float) -> void:
	if not verticesMap.has(info.index):
		verticesMap[info.index] = [PackedVector3Array(), PackedInt64Array(), PackedVector2Array(), PackedInt32Array()]
	var b: Array = verticesMap[info.index]
	# A packed array read out of an Array is a copy: append to locals and store them back.
	var verts: PackedVector3Array = b[0]
	var colors: PackedInt64Array = b[1]
	var uvs: PackedVector2Array = b[2]
	var indices: PackedInt32Array = b[3]
	var base: int = verts.size()
	verts.append_array([Vector3(sx, sy, z), Vector3(sx, ey, z), Vector3(ex, sy, z), Vector3(ex, ey, z)])
	colors.append_array([color, color, color, color])
	uvs.append_array([Vector2(info.left, info.top), Vector2(info.left, info.bottom),
		Vector2(info.right, info.top), Vector2(info.right, info.bottom)])
	indices.append_array([base, base + 1, base + 2, base + 2, base + 1, base + 3])
	b[0] = verts
	b[1] = colors
	b[2] = uvs
	b[3] = indices


## IME.cpp:831 CIME::GetCurPos (CIME's state is the ime module's statics)
static func CIME_GetCurPos() -> int:
	return TextTag.GetTextTagOutputLen(ime.m_wText, ime.ms_curpos)


## IME.cpp:726 CIME::GetCompLen
static func CIME_GetCompLen() -> int:
	return ime.ms_compLen


## IME.cpp:731 CIME::GetULBegin
static func CIME_GetULBegin() -> int:
	return ime.ms_ulbegin


## IME.cpp:736 CIME::GetULEnd
static func CIME_GetULEnd() -> int:
	return ime.ms_ulend


# GrpTextInstance.cpp:1025 CGraphicTextInstance::ShowCursor
func ShowCursor() -> void:
	m_isCursor = true


# GrpTextInstance.cpp:1030 CGraphicTextInstance::HideCursor
func HideCursor() -> void:
	m_isCursor = false


# GrpTextInstance.cpp:1035 CGraphicTextInstance::ShowOutLine
func ShowOutLine() -> void:
	m_isOutline = true


# GrpTextInstance.cpp:1040 CGraphicTextInstance::HideOutLine
func HideOutLine() -> void:
	m_isOutline = false


# GrpTextInstance.cpp:1045/1057 CGraphicTextInstance::SetColor(DWORD) and (r, g, b, a = 1):
# the characters still in the old colour take the new one.
func SetColor(r: Variant, g: Variant = null, b: Variant = null, a: float = 1.0) -> void:
	var color: int
	if g == null:
		color = int(r) & 0xffffffff
	else:
		color = CGraphicBase.D3DXColorToDword(Color(float(r), float(g), float(b), a))
	if m_dwTextColor != color:
		for i in m_pCharInfoVector.size():
			if m_dwColorInfoVector[i] == m_dwTextColor:
				m_dwColorInfoVector[i] = color
		m_dwTextColor = color


# GrpTextInstance.cpp:1062/1067 CGraphicTextInstance::SetOutLineColor
func SetOutLineColor(r: Variant, g: Variant = null, b: Variant = null, a: float = 1.0) -> void:
	if g == null:
		m_dwOutLineColor = int(r) & 0xffffffff
	else:
		m_dwOutLineColor = CGraphicBase.D3DXColorToDword(Color(float(r), float(g), float(b), a))


# GrpTextInstance.cpp:1072 CGraphicTextInstance::SetSecret
func SetSecret(Value: bool) -> void:
	m_isSecret = Value


# GrpTextInstance.cpp:1077 CGraphicTextInstance::SetOutline
func SetOutline(Value: bool) -> void:
	m_isOutline = Value


# GrpTextInstance.cpp:1082 CGraphicTextInstance::SetFeather
func SetFeather(Value: bool) -> void:
	m_fFontFeather = c_fFontFeather if Value else 0.0


# GrpTextInstance.cpp:1094 CGraphicTextInstance::SetMultiLine
func SetMultiLine(Value: bool) -> void:
	m_isMultiLine = Value


# GrpTextInstance.cpp:1099 CGraphicTextInstance::SetHorizonalAlign (the original's spelling)
func SetHorizonalAlign(hAlign: int) -> void:
	m_hAlign = hAlign & 0xff


# GrpTextInstance.cpp:1104 CGraphicTextInstance::SetVerticalAlign
func SetVerticalAlign(vAlign: int) -> void:
	m_vAlign = vAlign & 0xff


# GrpTextInstance.cpp:1109 CGraphicTextInstance::SetMax
func SetMax(iMax: int) -> void:
	m_iMax = iMax & 0xffff


# GrpTextInstance.cpp:1114 CGraphicTextInstance::SetLimitWidth
func SetLimitWidth(fWidth: float) -> void:
	m_fLimitWidth = fWidth


# GrpTextInstance.cpp:1119 CGraphicTextInstance::SetValueString: each "\n" is removed and its
# position kept as a line cut; a text with cuts also has a cut at 0.
func SetValueString(c_stValue: String) -> void:
	if m_stText == c_stValue:
		return
	m_stText = c_stValue
	m_vLineCutPos.clear()
	var findN := m_stText.find("\n")
	while findN != -1:
		m_vLineCutPos.push_back(findN)
		m_stText = m_stText.substr(0, findN) + m_stText.substr(findN + 1)
		findN = m_stText.find("\n")
	if m_vLineCutPos.size():
		m_vLineCutPos.push_back(0)
	m_isUpdate = false


# GrpTextInstance.cpp:1143 CGraphicTextInstance::SetValue
func SetValue(c_szText: String, _len: int = -1) -> void:
	if m_stText == c_szText:
		return
	m_stText = c_szText
	m_isUpdate = false


# GrpTextInstance.cpp:1152 CGraphicTextInstance::SetPosition
func SetPosition(fx: float, fy: float, fz: float = 0.0) -> void:
	m_v3Position = Vector3(fx, fy, fz)


# GrpTextInstance.cpp:1159 CGraphicTextInstance::SetTextPointer (CRef: references the new font,
# which loads it, then releases the old one)
func SetTextPointer(pText: CGraphicText) -> void:
	var pOld := m_roText
	m_roText = pText
	if m_roText:
		m_roText.AddReference()
	if pOld:
		pOld.Release()


# GrpTextInstance.cpp:1164 CGraphicTextInstance::GetValueStringReference
func GetValueStringReference() -> String:
	return m_stText


# GrpTextInstance.cpp:1169 CGraphicTextInstance::GetTextLineCount
func GetTextLineCount() -> int:
	var fx := 0.0
	var wLineCount := 1
	for info: CGraphicFontTexture.TCharacterInfomation in m_pCharInfoVector:
		if fx + float(info.width) > m_fLimitWidth:
			fx = 0.0
			wLineCount += 1
		fx += info.advance
	if m_isEnterToken and m_vLineCutPos.size():
		return m_vLineCutPos.size()
	return wLineCount


# GrpTextInstance.cpp:1204 CGraphicTextInstance::GetTextSize: [width, height]
func GetTextSize() -> Array:
	if m_isEnterToken and m_vLineCutPos.size():
		return GetMultiTextSize()
	return [m_textWidth, m_textHeight]


# GrpTextInstance.cpp:1218 CGraphicTextInstance::PixelPositionToCharacterPosition
func PixelPositionToCharacterPosition(iPixelPosition: int) -> int:
	var icurPosition := 0
	for i in m_pCharInfoVector.size():
		icurPosition += (m_pCharInfoVector[i] as CGraphicFontTexture.TCharacterInfomation).width
		if iPixelPosition < icurPosition:
			return i
	return -1


# GrpTextInstance.cpp:1233 CGraphicTextInstance::GetHorizontalAlign
func GetHorizontalAlign() -> int:
	return m_hAlign


# GrpTextInstance.cpp:1238 CGraphicTextInstance::__Initialize
func __Initialize() -> void:
	SetTextPointer(null)
	m_hAlign = HORIZONTAL_ALIGN_LEFT
	m_vAlign = VERTICAL_ALIGN_TOP
	m_isEnterToken = true
	m_iLineHeight = 12
	m_vLineCutPos.clear()
	m_vLineCutCharPos.clear()
	m_iMax = 0
	m_fLimitWidth = 1600.0
	m_isCursor = false
	m_isSecret = false
	m_isMultiLine = false
	m_isOutline = false
	m_fFontFeather = c_fFontFeather
	m_isUpdate = false
	m_textWidth = 0
	m_textHeight = 0
	m_v3Position = Vector3.ZERO
	m_dwOutLineColor = 0xff000000


# GrpTextInstance.cpp:1273 CGraphicTextInstance::DisableEnterToken
func DisableEnterToken() -> void:
	m_isEnterToken = false


# GrpTextInstance.cpp:1278 CGraphicTextInstance::SetLineHeight
func SetLineHeight(iHeight: int) -> void:
	m_iLineHeight = iHeight


# GrpTextInstance.cpp:1283 CGraphicTextInstance::GetLineHeight
func GetLineHeight() -> int:
	return m_iLineHeight


# GrpTextInstance.cpp:1288 CGraphicTextInstance::GetMultiTextSize: [width, height]; it also
# stores them as the text's size, as the original does.
func GetMultiTextSize() -> Array:
	var iMaxWidth := 0
	var iMaxHeigh := 0
	var iWidth := 0
	var n := m_pCharInfoVector.size()
	for i in n:
		var fFontAdvance: float = (m_pCharInfoVector[i] as CGraphicFontTexture.TCharacterInfomation).advance
		if _IsCut(i):
			if iMaxWidth < iWidth:
				iMaxWidth = iWidth
			iWidth = 0
			iMaxHeigh += m_iLineHeight if i else 0
		elif i == n - 1:
			if iMaxWidth < iWidth + fFontAdvance:
				iMaxWidth = int(iWidth + fFontAdvance)
			iWidth = 0
			iMaxHeigh += m_iLineHeight if i else 0
		iWidth = int(iWidth + fFontAdvance)
	m_textWidth = iMaxWidth & 0xffff
	m_textHeight = iMaxHeigh & 0xffff
	return [iMaxWidth, iMaxHeigh]


# GrpTextInstance.cpp:1327 CGraphicTextInstance::GetTextWidth
func GetTextWidth(iStart: int) -> float:
	var iWidth := 0.0
	var n := m_pCharInfoVector.size()
	for i in range(iStart, n):
		var fFontAdvance: float = (m_pCharInfoVector[i] as CGraphicFontTexture.TCharacterInfomation).advance
		if i != iStart and _IsCut(i):
			return iWidth
		elif i == n - 1:
			return iWidth + fFontAdvance
		iWidth += fFontAdvance
	return iWidth


# GrpTextInstance.cpp:1350 CGraphicTextInstance::Destroy
func Destroy() -> void:
	m_stText = ""
	m_pCharInfoVector.clear()
	m_dwColorInfoVector.clear()
	m_hyperlinkVector.clear()
	_ClearEmoji()
	__Initialize()
