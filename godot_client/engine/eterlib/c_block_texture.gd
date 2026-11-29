# EterLib/BlockTexture.cpp: CBlockTexture, one power-of-two A8R8G8B8 texture showing a rectangle
# of a CDibBar's DIB.
class_name CBlockTexture
extends CGraphicBase

var m_pDIB: CGraphicDib = null
var m_rect: Rect2i = Rect2i()  # position = left/top, end = right/bottom
var m_clipRect: Rect2i = Rect2i()
var m_bClipEnable: bool = false
var m_dwWidth: int = 0
var m_dwHeight: int = 0
var m_lpd3dTexture: ImageTexture = null
var _image: Image = null


# BlockTexture.cpp:8 CBlockTexture::SetClipRect (c_rRect: left, top, right, bottom as a Rect2i
# whose end is right/bottom)
func SetClipRect(c_rRect: Rect2i) -> void:
	m_bClipEnable = true
	m_clipRect = c_rRect


# BlockTexture.cpp:14 CBlockTexture::Render
func Render(ix: int, iy: int) -> void:
	var isx := ix + m_rect.position.x
	var isy := iy + m_rect.position.y
	var iex := ix + m_rect.position.x + m_dwWidth
	var iey := iy + m_rect.position.y + m_dwHeight
	var su := 0.0
	var sv := 0.0
	var eu := 1.0
	var ev := 1.0
	if m_bClipEnable:
		var cl := m_clipRect.position.x
		var ct := m_clipRect.position.y
		var cr := m_clipRect.end.x
		var cb := m_clipRect.end.y
		if isx > cr:
			return
		if iex < cl:
			return
		if isy > cb:
			return
		if iey < ct:
			return
		if cl > isx:
			var idx := cl - isx
			isx += idx
			su += float(idx) / float(m_dwWidth)
		if iex > cr:
			var idx := iex - cr
			iex -= idx
			eu -= float(idx) / float(m_dwWidth)
		if ct > isy:
			var idy := ct - isy
			isy += idy
			sv += float(idy) / float(m_dwHeight)
		if iey > cb:
			var idy := iey - cb
			iey -= idy
			ev -= float(idy) / float(m_dwHeight)
	var st := CStateManager.Instance()
	st.SetTexture(0, m_lpd3dTexture)
	st.SetTexture(1, null)
	st.DrawIndexedPrimitive(CStateManager.D3DPT_TRIANGLELIST, GetDefaultIndexBuffer(DEFAULT_IB_FILL_RECT),
			PackedVector3Array([Vector3(isx - 0.5, isy - 0.5, 0), Vector3(iex - 0.5, isy - 0.5, 0),
				Vector3(isx - 0.5, iey - 0.5, 0), Vector3(iex - 0.5, iey - 0.5, 0)]),
			PackedInt64Array([0xffffffff, 0xffffffff, 0xffffffff, 0xffffffff]),
			PackedVector2Array([Vector2(su, sv), Vector2(eu, sv), Vector2(su, ev), Vector2(eu, ev)]))


# BlockTexture.cpp:98 CBlockTexture::InvalidateRect: copies the DIB's rectangle into the
# texture; a pixel that is not 0 becomes opaque.
func InvalidateRect(c_rsrcRect: Rect2i) -> void:
	var dl := m_rect.position.x
	var dt := m_rect.position.y
	var dr := m_rect.end.x
	var db := m_rect.end.y
	if c_rsrcRect.end.x < dl or c_rsrcRect.position.x > dr or c_rsrcRect.end.y < dt or c_rsrcRect.position.y > db:
		print("InvalidateRect() - Strange rect")
		return
	var cl := maxi(c_rsrcRect.position.x - dl, 0)
	var ct := maxi(c_rsrcRect.position.y - dt, 0)
	var cr := mini(c_rsrcRect.end.x - dl, dr - dl)
	var cb := mini(c_rsrcRect.end.y - dt, db - dt)
	if _image == null:
		return
	var src := m_pDIB.GetPointer()
	var srcWidth := m_pDIB.GetWidth()
	var data := _image.get_data()
	# The original reads the source from the rectangle's corner whatever the clip's corner is;
	# Invalidate always passes the whole bar, so the clip's corner is 0, 0.
	for i in cb - ct:
		for j in cr - cl:
			var s: int = src[(dt + i) * srcWidth + dl + j]
			var o := ((ct + i) * m_dwWidth + cl + j) * 4
			if s != 0:
				data[o] = (s >> 16) & 0xff
				data[o + 1] = (s >> 8) & 0xff
				data[o + 2] = s & 0xff
				data[o + 3] = 0xff
			else:
				data[o] = 0
				data[o + 1] = 0
				data[o + 2] = 0
				data[o + 3] = 0
	_image.set_data(m_dwWidth, m_dwHeight, false, Image.FORMAT_RGBA8, data)
	m_lpd3dTexture.update(_image)


# BlockTexture.cpp:147 CBlockTexture::Create
func Create(pDIB: CGraphicDib, c_rRect: Rect2i, dwWidth: int, dwHeight: int) -> bool:
	if dwWidth <= 0 or dwHeight <= 0:
		print("Failed to create block texture %d, %d" % [dwWidth, dwHeight])
		return false
	_image = Image.create_empty(dwWidth, dwHeight, false, Image.FORMAT_RGBA8)
	m_lpd3dTexture = ImageTexture.create_from_image(_image)
	m_pDIB = pDIB
	m_rect = c_rRect
	m_dwWidth = dwWidth
	m_dwHeight = dwHeight
	m_bClipEnable = false
	return true
