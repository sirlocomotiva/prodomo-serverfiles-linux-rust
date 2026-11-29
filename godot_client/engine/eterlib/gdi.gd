# The Win32 GDI calls EterLib makes to draw text (wingdi.h): CreateFontIndirect,
# GetTextExtentPoint32W, GetCharABCWidthsFloatW, GetTextMetrics, TextOutW. It is not a class of
# the Reference client; it stands for the platform the client ran on, so GrpFontTexture.cpp,
# GrpDIB.cpp and TextBar.cpp port line for line on top of it.
#
# How GDI is matched (measured in tests/test_grp_graphics.gd):
# - LOGFONT.lfHeight > 0 is a cell height. GDI picks the largest ppem whose VDMX yMax - yMin fits
#   the cell (Tahoma 12: 10 ppem, ascent 10, descent 2, tmHeight 12); without a VDMX table the
#   cell is scaled by usWinAscent + usWinDescent, as GDI does.
# - ANTIALIASED_QUALITY follows the font's gasp table: Tahoma asks for grid-fitting only from 9 to
#   16 ppem, so GDI draws it bi-level there. Mono glyphs come from FreeType's TrueType hinting at
#   the same ppem (Divergence: FreeType's interpreter, not GDI's rasteriser, so a glyph can differ
#   by a pixel; the test records the widths).
# - Advances: GDI takes a glyph's advance at a ppem from the font's hdmx table (the hinted device
#   widths, Tahoma 10 ppem: H 7, e 5, l 2, o 6) and hints it itself without one; FreeType's
#   hinted advance stands in for a font with no hdmx row for the ppem.
# - ABC widths: A is the ink's left bearing, B its width, C the rest of the hinted advance.
class_name Gdi
extends RefCounted

const FW_NORMAL := 400
const FW_BOLD := 700
const TRANSPARENT := 1
const OPAQUE := 2

const TAHOMA_PATH := "/System/Library/Fonts/Supplemental/Tahoma.ttf"

static var _ts: TextServer = null
static var _font_files: Dictionary = {}   # path -> FontFile
static var _font_tables: Dictionary = {}  # path -> Dictionary of parsed metrics


## HFONT: a font made by CreateFontIndirect.
class HFONT:
	extends RefCounted
	var lfHeight: int = 0
	var lfWeight: int = 400
	var lfItalic: bool = false
	var lfFaceName: String = ""
	var path: String = ""
	var font: Font = null
	var rid: RID
	var ppem: int = 0
	var tmAscent: int = 0
	var tmDescent: int = 0
	var tmHeight: int = 0
	var mono: bool = true
	var glyphs: Dictionary = {}  # wchar -> Glyph


## One rasterised character: its ABC widths and its coverage bitmap relative to the cell top.
class Glyph:
	extends RefCounted
	var abcfA: float = 0.0
	var abcfB: float = 0.0
	var abcfC: float = 0.0
	var advance: int = 0
	var left: int = 0  # ink left, relative to the pen
	var top: int = 0  # ink top, relative to the cell top
	var w: int = 0
	var h: int = 0
	var coverage: PackedByteArray = PackedByteArray()  # w*h, 0..255


static func _server() -> TextServer:
	if _ts == null:
		_ts = TextServerManager.get_primary_interface()
	return _ts


static func _u16(b: PackedByteArray, o: int) -> int:
	return (b[o] << 8) | b[o + 1]


static func _s16(b: PackedByteArray, o: int) -> int:
	var v := _u16(b, o)
	return v - 0x10000 if v >= 0x8000 else v


static func _u32(b: PackedByteArray, o: int) -> int:
	return (b[o] << 24) | (b[o + 1] << 16) | (b[o + 2] << 8) | b[o + 3]


## Parses the sfnt tables GDI's font mapper reads: head, OS/2, gasp, VDMX, hdmx.
static func _tables(path: String) -> Dictionary:
	if _font_tables.has(path):
		return _font_tables[path]
	var out := {"upem": 2048, "winAscent": 0, "winDescent": 0, "gasp": [], "vdmx": [], "hdmx": {}}
	var b := FileAccess.get_file_as_bytes(path)
	if b.size() >= 12:
		var base := 0
		if b.slice(0, 4).get_string_from_ascii() == "ttcf":
			base = _u32(b, 12)
		var n := _u16(b, base + 4)
		var dir := {}
		for i in n:
			var e := base + 12 + 16 * i
			if e + 16 > b.size():
				break
			dir[b.slice(e, e + 4).get_string_from_ascii()] = _u32(b, e + 8)
		if dir.has("head"):
			out["upem"] = _u16(b, dir["head"] + 18)
		if dir.has("OS/2"):
			out["winAscent"] = _u16(b, dir["OS/2"] + 74)
			out["winDescent"] = _u16(b, dir["OS/2"] + 76)
		if dir.has("gasp"):
			var o: int = dir["gasp"]
			var gasp := []
			for i in _u16(b, o + 2):
				gasp.append([_u16(b, o + 4 + 4 * i), _u16(b, o + 6 + 4 * i)])
			out["gasp"] = gasp
		if dir.has("hdmx") and dir.has("maxp"):
			# hdmx: per ppem, one hinted advance byte per glyph (numGlyphs from maxp).
			var o: int = dir["hdmx"]
			var num_glyphs := _u16(b, dir["maxp"] + 4)
			var size_rec := _u32(b, o + 4)
			var hdmx := {}
			for i in _s16(b, o + 2):
				var ro := o + 8 + size_rec * i
				if ro + 2 + num_glyphs > b.size():
					break
				hdmx[int(b[ro])] = b.slice(ro + 2, ro + 2 + num_glyphs)
			out["hdmx"] = hdmx
		if dir.has("VDMX"):
			var o: int = dir["VDMX"]
			var num_ratios := _u16(b, o + 4)
			# The first ratio that covers 1:1 (bCharSet 0 means "any" when its ranges are 0).
			for r in num_ratios:
				var ro := o + 6 + 4 * r
				var x_ratio: int = b[ro + 1]
				var y_start: int = b[ro + 2]
				var y_end: int = b[ro + 3]
				if (x_ratio == 0 and y_start == 0 and y_end == 0) or (x_ratio == 1 and y_start <= 1 and y_end >= 1):
					var g := o + _u16(b, o + 6 + 4 * num_ratios + 2 * r)
					var recs := _u16(b, g)
					var rows := []
					for i in recs:
						rows.append([_u16(b, g + 4 + 6 * i), _s16(b, g + 6 + 6 * i), _s16(b, g + 8 + 6 * i)])
					out["vdmx"] = rows
					break
	_font_tables[path] = out
	return out


## wingdi.h CreateFontIndirect: the face is looked up by family, weight and italic.
static func CreateFontIndirect(lfHeight: int, lfWeight: int, lfItalic: bool, lfFaceName: String) -> HFONT:
	var hFont := HFONT.new()
	hFont.lfHeight = lfHeight
	hFont.lfWeight = lfWeight
	hFont.lfItalic = lfItalic
	hFont.lfFaceName = lfFaceName
	var path := OS.get_system_font_path(lfFaceName, lfWeight, 100, false)
	if path.is_empty():
		# GDI substitutes a missing face; Tahoma is the face the client's locale names.
		path = OS.get_system_font_path("Tahoma", lfWeight, 100, false)
	if path.is_empty():
		path = TAHOMA_PATH
	hFont.path = path
	var ff: FontFile = _font_files.get(path)
	var t := _tables(path)
	if ff == null:
		ff = FontFile.new()
		if ff.load_dynamic_font(path) != OK:
			push_error("Gdi.CreateFontIndirect: cannot load %s" % path)
		ff.hinting = TextServer.HINTING_NORMAL
		ff.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		ff.force_autohinter = false
		ff.generate_mipmaps = false
		if "oversampling" in ff:
			ff.set("oversampling", 1.0)
		_font_files[path] = ff
	# Map the cell height to a ppem.
	var cell: int = absi(lfHeight) if lfHeight != 0 else 12
	var ppem := 0
	var asc := 0
	var desc := 0
	if lfHeight > 0 and not (t["vdmx"] as Array).is_empty():
		for row: Array in t["vdmx"]:
			if int(row[1]) - int(row[2]) <= cell and int(row[0]) > ppem:
				ppem = row[0]
				asc = row[1]
				desc = -int(row[2])
	if ppem == 0:
		var win: int = int(t["winAscent"]) + int(t["winDescent"])
		if lfHeight > 0 and win > 0:
			ppem = int(round(float(cell) * float(t["upem"]) / float(win)))
		else:
			ppem = cell
		asc = int(round(float(t["winAscent"]) * ppem / float(t["upem"])))
		desc = int(round(float(t["winDescent"]) * ppem / float(t["upem"])))
	hFont.ppem = maxi(ppem, 1)
	hFont.tmAscent = asc
	hFont.tmDescent = desc
	hFont.tmHeight = asc + desc
	# gasp: GASP_DOGRAY (2) asks for grey levels at this ppem; otherwise GDI draws bi-level.
	var gray := true
	for range_: Array in t["gasp"]:
		if hFont.ppem <= int(range_[0]):
			gray = (int(range_[1]) & 2) != 0
			break
	hFont.mono = not gray
	if lfItalic:
		var fv := FontVariation.new()
		fv.base_font = ff
		fv.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.2, 1), Vector2.ZERO)
		hFont.font = fv
	else:
		hFont.font = ff
	hFont.rid = hFont.font.get_rids()[0]
	return hFont


## Rasterises one character of hFont (cached).
static func _GetGlyph(hFont: HFONT, keyValue: int) -> Glyph:
	if hFont.glyphs.has(keyValue):
		return hFont.glyphs[keyValue]
	var ts := _server()
	var ff: FontFile = hFont.font as FontFile
	if ff == null:
		ff = (hFont.font as FontVariation).base_font as FontFile
	ff.antialiasing = TextServer.FONT_ANTIALIASING_NONE if hFont.mono else TextServer.FONT_ANTIALIASING_GRAY
	var g := Glyph.new()
	var sz := Vector2i(hFont.ppem, 0)
	var gl := ts.font_get_glyph_index(hFont.rid, hFont.ppem, keyValue, 0)
	ts.font_render_glyph(hFont.rid, sz, gl)
	var adv := ts.font_get_glyph_advance(hFont.rid, hFont.ppem, gl)
	g.advance = int(round(adv.x))
	var hdmx: Dictionary = _tables(hFont.path)["hdmx"]
	if hdmx.has(hFont.ppem) and gl >= 0 and gl < (hdmx[hFont.ppem] as PackedByteArray).size():
		g.advance = (hdmx[hFont.ppem] as PackedByteArray)[gl]
	var ti := ts.font_get_glyph_texture_idx(hFont.rid, sz, gl)
	if ti >= 0:
		var uv := ts.font_get_glyph_uv_rect(hFont.rid, sz, gl)
		var off := ts.font_get_glyph_offset(hFont.rid, sz, gl)
		var img := ts.font_get_texture_image(hFont.rid, sz, ti)
		var x0 := int(uv.position.x)
		var y0 := int(uv.position.y)
		var x1 := int(uv.end.x)
		var y1 := int(uv.end.y)
		var minx := x1
		var maxx := x0 - 1
		var miny := y1
		var maxy := y0 - 1
		for y in range(y0, y1):
			for x in range(x0, x1):
				if img.get_pixel(x, y).a > 0.0:
					minx = mini(minx, x)
					maxx = maxi(maxx, x)
					miny = mini(miny, y)
					maxy = maxi(maxy, y)
		if maxx >= minx:
			g.w = maxx - minx + 1
			g.h = maxy - miny + 1
			g.left = int(off.x) + (minx - x0)
			g.top = hFont.tmAscent + int(off.y) + (miny - y0)
			g.coverage.resize(g.w * g.h)
			for y in g.h:
				for x in g.w:
					g.coverage[y * g.w + x] = int(round(img.get_pixel(minx + x, miny + y).a * 255.0))
	g.abcfA = float(g.left) if g.w > 0 else 0.0
	g.abcfB = float(g.w)
	g.abcfC = float(g.advance) - g.abcfA - g.abcfB
	hFont.glyphs[keyValue] = g
	return g


## wingdi.h GetCharABCWidthsFloatW for one character: [A, B, C].
static func GetCharABCWidthsFloatW(hFont: HFONT, keyValue: int) -> Array:
	var g := _GetGlyph(hFont, keyValue)
	return [g.abcfA, g.abcfB, g.abcfC]


## wingdi.h GetTextExtentPoint32W: the summed advances and the cell height.
static func GetTextExtentPoint32W(hFont: HFONT, text: String) -> Vector2i:
	var cx := 0
	for i in text.length():
		cx += _GetGlyph(hFont, text.unicode_at(i)).advance
	return Vector2i(cx, hFont.tmHeight)


## wingdi.h TextOutW with TA_TOP|TA_LEFT into a 32-bit top-down DIB (0x00RRGGBB per pixel, as
## a DIB section holds it). Coverage scales the text colour, as ClearType-free AA does over a
## black background; bi-level glyphs write the colour. With OPAQUE the advance box is filled
## with bkColor first.
static func TextOutW(dib: PackedInt32Array, dibWidth: int, dibHeight: int, ix: int, iy: int, text: String,
		hFont: HFONT, textColor: int, bkMode: int, bkColor: int) -> void:
	var pen := ix
	for i in text.length():
		var g := _GetGlyph(hFont, text.unicode_at(i))
		if bkMode == OPAQUE:
			for y in range(maxi(iy, 0), mini(iy + hFont.tmHeight, dibHeight)):
				for x in range(maxi(pen, 0), mini(pen + g.advance, dibWidth)):
					dib[y * dibWidth + x] = bkColor
		for y in g.h:
			var dy := iy + g.top + y
			if dy < 0 or dy >= dibHeight:
				continue
			for x in g.w:
				var dx := pen + g.left + x
				if dx < 0 or dx >= dibWidth:
					continue
				var c := g.coverage[y * g.w + x]
				if c == 0:
					continue
				var r := (textColor & 0xff) * c / 255
				var gg := ((textColor >> 8) & 0xff) * c / 255
				var b := ((textColor >> 16) & 0xff) * c / 255
				# COLORREF is 0x00BBGGRR; a DIB pixel is 0x00RRGGBB.
				dib[dy * dibWidth + dx] = (r << 16) | (gg << 8) | b
		pen += g.advance
