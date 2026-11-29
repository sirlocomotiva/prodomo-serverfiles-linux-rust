# EterLib/Util.cpp: the code page and font face helpers (the free functions are static here).
class_name EterLibUtil
extends RefCounted

const CP_874 := 874
const CP_932 := 932
const CP_936 := 936
const CP_949 := 949
const CP_950 := 950
const CP_1250 := 1250
const CP_1251 := 1251
const CP_1252 := 1252
const CP_1253 := 1253
const CP_1254 := 1254
const CP_1255 := 1255
const CP_1256 := 1256
const CP_1257 := 1257
const CP_1258 := 1258
const CP_65001 := 65001
const CP_UTF8 := 65001
const CP_ARABIC := 1256

static var gs_fontFace: String = ""
static var gs_codePage: int = 0


# Util.cpp:150 GetCharsetFromCodePage (the GDI charset numbers)
static func GetCharsetFromCodePage(codePage: int) -> int:
	match codePage:
		CP_932: return 128  # SHIFTJIS_CHARSET
		CP_949: return 129  # HANGUL_CHARSET
		CP_936: return 134  # GB2312_CHARSET
		CP_950: return 136  # CHINESEBIG5_CHARSET
		CP_1253: return 161  # GREEK_CHARSET
		CP_1254: return 162  # TURKISH_CHARSET
		CP_1255: return 177  # HEBREW_CHARSET
		CP_1256: return 178  # ARABIC_CHARSET
		CP_1257: return 186  # BALTIC_CHARSET
		CP_1258: return 163  # VIETNAMESE_CHARSET
		CP_874: return 222  # THAI_CHARSET
		CP_1250: return 238  # EASTEUROPE_CHARSET
		CP_1251: return 204  # RUSSIAN_CHARSET
	return 1  # DEFAULT_CHARSET


# Util.cpp:186 GetFontFaceFromCodePageNT
static func GetFontFaceFromCodePageNT(codePage: int) -> String:
	match codePage:
		CP_932: return "MS PGothic"
		CP_949: return "GulimChe"
		CP_936: return "SimSun"
		CP_950: return "MingLiU"
		CP_874: return "Tahoma"
		CP_1252: return "Arial"
		CP_1256: return "Tahoma"
		CP_1258: return "Tahoma"
		CP_65001: return "Arial"
	return "Arial"


# Util.cpp:239 GetDefaultCodePage
static func GetDefaultCodePage() -> int:
	return gs_codePage


# Util.cpp:244 GetDefaultFontFace
static func GetDefaultFontFace() -> String:
	return gs_fontFace


# Util.cpp:249 GetFontFaceFromCodePage. The 9x names are code-page strings for faces macOS does
# not have; the europe code pages give the same face from both tables, so the NT table is used.
static func GetFontFaceFromCodePage(codePage: int) -> String:
	return GetFontFaceFromCodePageNT(codePage)


# Util.cpp:280 SetDefaultFontFace
static func SetDefaultFontFace(fontFace: String) -> void:
	gs_fontFace = fontFace


# Util.cpp:285 SetDefaultCodePage
static func SetDefaultCodePage(codePage: int) -> bool:
	gs_codePage = codePage
	var fontFace := GetFontFaceFromCodePage(codePage)
	if fontFace.is_empty():
		return false
	SetDefaultFontFace(fontFace)
	return true
