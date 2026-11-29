# Port of the DEFAULT_FONT part of `client/source/UserInterface/GameType.cpp` (lines 9-80).
# The rest of GameType.cpp (resource paths, guild symbol path, ...) is not ported here.
class_name GameType
extends RefCounted

# GameType.cpp:10-11. The compiled-in face is Korean "Gulimche" (CP949 bytes in the original).
static var gs_strDefaultFontName: String = "굴림체:12.fnt"
static var gs_strDefaultItalicFontName: String = "굴림체:12i.fnt"
static var gs_pkDefaultFont: CResource = null
static var gs_pkDefaultItalicFont: CResource = null

static var gs_isReloadDefaultFont: bool = false


# GameType.cpp:17 DefaultFont_Startup
static func DefaultFont_Startup() -> void:
	gs_pkDefaultFont = null


# GameType.cpp:22 DefaultFont_Cleanup
static func DefaultFont_Cleanup() -> void:
	if gs_pkDefaultFont:
		gs_pkDefaultFont.Release()


# GameType.cpp:28 ReloadDefaultFonts. The original dereferences a null pointer when the resource
# manager returns none (Defect); here a missing font keeps the previous one.
static func ReloadDefaultFonts() -> bool:
	var rkResMgr := CResourceManager.Instance()

	gs_isReloadDefaultFont = false

	var pkNewFont: CResource = rkResMgr.GetResourcePointer(gs_strDefaultFontName)
	if pkNewFont:
		pkNewFont.AddReference()
		if gs_pkDefaultFont:
			gs_pkDefaultFont.Release()
		gs_pkDefaultFont = pkNewFont

	var pkNewItalicFont: CResource = rkResMgr.GetResourcePointer(gs_strDefaultItalicFontName)
	if pkNewItalicFont:
		pkNewItalicFont.AddReference()
		if gs_pkDefaultItalicFont:
			gs_pkDefaultItalicFont.Release()
		gs_pkDefaultItalicFont = pkNewItalicFont

	return true


# GameType.cpp:51 DefaultFont_SetName
static func DefaultFont_SetName(c_szFontName: String) -> void:
	gs_strDefaultFontName = c_szFontName
	gs_strDefaultFontName += ".fnt"
	gs_strDefaultItalicFontName = c_szFontName

	if c_szFontName.contains(":"):
		gs_strDefaultItalicFontName += "i"

	gs_strDefaultItalicFontName += ".fnt"
	gs_isReloadDefaultFont = true


# GameType.cpp:65 DefaultFont_GetResource
static func DefaultFont_GetResource() -> CResource:
	if not gs_pkDefaultFont or gs_isReloadDefaultFont:
		ReloadDefaultFonts()
	return gs_pkDefaultFont


# GameType.cpp:72 DefaultItalicFont_GetResource
static func DefaultItalicFont_GetResource() -> CResource:
	if not gs_pkDefaultItalicFont or gs_isReloadDefaultFont:
		ReloadDefaultFonts()
	return gs_pkDefaultItalicFont


# GameType.cpp:7 g_strGuildSymbolPathName (the intro port, G3).
static var g_strGuildSymbolPathName: String = "mark/10/"


# GameType.cpp:79 SetGuildSymbolPath
static func SetGuildSymbolPath(c_szPathName: String) -> void:
	g_strGuildSymbolPathName = "mark/"
	g_strGuildSymbolPathName += c_szPathName
	g_strGuildSymbolPathName += "/"


# GameType.cpp:86 GetGuildSymbolFileName
static func GetGuildSymbolFileName(dwGuildID: int) -> String:
	return "%s%03d.jpg" % [g_strGuildSymbolPathName, dwGuildID]
