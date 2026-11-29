## Port of the "app" module (source/UserInterface/PythonApplicationModule.cpp). Functions are ported by the ports that need them.
class_name app
extends app_constants


# PythonApplicationModule.cpp:477 appAbort -> CPythonApplication::Abort (PythonApplication.cpp:152)
static func Abort() -> void:
	push_error("============================================================================================================")
	push_error("Abort!!!!\n\n")
	# PostQuitMessage(0)
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		tree.quit(0)


# PythonApplicationModule.cpp:238 appGetLocaleServiceName
static func GetLocaleServiceName() -> String:
	return LocaleService.LocaleService_GetName()


# PythonApplicationModule.cpp:305 appGetLocaleName
static func GetLocaleName() -> String:
	return LocaleService.LocaleService_GetLocaleName()


# PythonApplicationModule.cpp:310 appGetLocalePath
static func GetLocalePath() -> String:
	return LocaleService.LocaleService_GetLocalePath()


# PythonApplicationModule.cpp:316 appGetDefaultCodePage
static func GetDefaultCodePage() -> int:
	return LocaleService.LocaleService_GetCodePage()


# PythonApplicationModule.cpp:858 appSetDefaultFontName
static func SetDefaultFontName(szFontName: String) -> void:
	GameType.DefaultFont_SetName(szFontName)


# --- The intro port (G3): the app functions the intro windows call. ---------------------------

## PostQuitMessage(0) for Exit. A test replaces it to keep the tree running.
static var s_cbPostQuitMessage := Callable()
# CPythonApplication::m_bCursorVisible (PythonApplicationCursor.cpp:61). The cursor itself is
# drawn by the engine's cursor port; ShowCursor and HideCursor keep the flag it reads.
static var m_bCursorVisible := true
# CPythonApplication::m_isFrameSkipDisable (PythonApplication.cpp:114).
static var m_isFrameSkipDisable := false
# CGuildMarkManager::m_pathPrefix (MarkManager.cpp:54), kept here until the guild mark manager is
# ported.
static var s_strGuildMarkPathPrefix := ""
# EterBase/Random.cpp:5 randseed, seeded as UserInterface.cpp:781 seeds it (time + process).
static var s_dwRandSeed := 0
# The open CTextLineLoader handles (the original's `new` until CloseTextFile).
static var s_kTextLineLoaders: Array = []


# PythonApplicationModule.cpp:483 appExit -> CPythonApplication::Exit (PythonApplication.cpp:160)
static func Exit() -> void:
	if s_cbPostQuitMessage.is_valid():
		s_cbPostQuitMessage.call(0)
		return
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		tree.quit(0)


# PythonApplicationModule.cpp:742 appShowCursor -> CPythonApplication::SetCursorVisible(TRUE)
static func ShowCursor() -> void:
	m_bCursorVisible = true


# PythonApplicationModule.cpp:749 appHideCursor -> CPythonApplication::SetCursorVisible(FALSE)
static func HideCursor() -> void:
	m_bCursorVisible = false


# PythonApplicationModule.cpp:529 appGetTime -> CPythonApplication::GetGlobalTime, the timer's
# current second (PythonApplication.cpp:454 samples CTimer::GetCurrentSecond every frame).
static func GetTime() -> float:
	return CTimer.Instance().GetCurrentSecond()


# EterBase/Random.cpp:17 random: Park and Miller's minimal standard generator.
static func _random() -> int:
	if s_dwRandSeed == 0:
		s_dwRandSeed = (int(Time.get_unix_time_from_system()) + OS.get_process_id()) & 0xFFFFFFFF
		if s_dwRandSeed == 0:
			s_dwRandSeed = 1
	var x := s_dwRandSeed
	var hi := x / 127773
	var lo := x % 127773
	var t := 16807 * lo - 2836 * hi
	if t <= 0:
		t += 0x7fffffff
	s_dwRandSeed = t
	return t


# PythonApplicationModule.cpp:803 appGetRandom -> random_range (EterBase/Random.cpp:44)
static func GetRandom(from: int, to: int) -> int:
	if from > to:
		var tmp := from
		from = to
		to = tmp
	return (_random() % (to - from + 1)) + from


# PythonApplicationModule.cpp:211 appSetFrameSkip -> CPythonApplication::SetFrameSkip
# (PythonApplication.cpp:114)
static func SetFrameSkip(nFrameSkip: int) -> void:
	m_isFrameSkipDisable = not bool(nFrameSkip)


# PythonApplicationModule.cpp:1106 appSetGuildMarkPath: the path up to ".tga" becomes the mark
# manager's path prefix.
static func SetGuildMarkPath(path: String) -> void:
	var extPos := path.find(".tga")
	var newPath := path.substr(0, extPos) if extPos >= 0 else path.substr(0, 255)
	s_strGuildMarkPathPrefix = newPath


# PythonApplicationModule.cpp:867 appSetGuildSymbolPath -> SetGuildSymbolPath (GameType.cpp:79)
static func SetGuildSymbolPath(szPathName: String) -> void:
	GameType.SetGuildSymbolPath(szPathName)


# PythonApplicationModule.cpp:1211 appGetLoca -> LocaleService_GetLoca (Locale.cpp:261), which
# returns MULTI_LOCALE_NAME as LocaleService_GetLocaleName does.
static func GetLoca() -> String:
	return LocaleService.LocaleService_GetLocaleName()


## PythonApplicationModule.cpp:1030 CTextLineLoader: a pack file's lines, split as
## CMemoryTextFileLoader::Bind (EterBase/FileLoader.cpp:146) splits them: a CR or LF ends a
## line and one CR or LF right after it is skipped with it; the last line is kept even when
## empty. A file the pack lacks has no lines.
class CTextLineLoader:
	extends RefCounted
	var m_stLineVector: PackedStringArray = []

	func _init(c_szFileName: String) -> void:
		var tree := Engine.get_main_loop() as SceneTree
		var vfs: Object = tree.root.get_node_or_null("VFS") if tree != null and tree.root != null else null
		if vfs == null or not vfs.call("file_exists", c_szFileName):
			return
		var data: PackedByteArray = vfs.call("read_bytes", c_szFileName)
		var bufSize := data.size()
		var pos := 0
		var start := 0
		while pos < bufSize:
			var c := data[pos]
			pos += 1
			if c == 0x0A or c == 0x0D:
				var stLine := data.slice(start, pos - 1).get_string_from_utf8()
				if pos < bufSize and (data[pos] == 0x0A or data[pos] == 0x0D):
					pos += 1
				m_stLineVector.append(stLine)
				start = pos
		m_stLineVector.append(data.slice(start, bufSize).get_string_from_utf8())

	func GetLineCount() -> int:
		return m_stLineVector.size()

	func GetLine(dwIndex: int) -> String:
		if dwIndex < 0 or dwIndex >= GetLineCount():
			return ""
		return m_stLineVector[dwIndex]


# PythonApplicationModule.cpp:1060 appOpenTextFile: the handle is the loader object (the
# original returns the pointer as an int).
static func OpenTextFile(szFileName: String) -> Variant:
	var pTextLineLoader := CTextLineLoader.new(szFileName)
	s_kTextLineLoaders.append(pTextLineLoader)
	return pTextLineLoader


# PythonApplicationModule.cpp:1071 appCloseTextFile
static func CloseTextFile(iHandle: Variant) -> void:
	s_kTextLineLoaders.erase(iHandle)


# PythonApplicationModule.cpp:1083 appGetTextFileLineCount
static func GetTextFileLineCount(iHandle: Variant) -> int:
	return (iHandle as CTextLineLoader).GetLineCount()


# PythonApplicationModule.cpp:1093 appGetTextFileLine
static func GetTextFileLine(iHandle: Variant, iLineIndex: int) -> String:
	return (iHandle as CTextLineLoader).GetLine(iLineIndex)


# PythonApplicationModule.cpp:689 appGetCursorPosition: the window manager's mouse position.
static func GetCursorPosition() -> Array:
	return CWindowManager.Instance().GetMousePosition()


# PythonApplication.cpp:1324 CPythonApplication::SetCenterPosition keeps the centre with y
# negated; GetCenterPosition (:1331) negates it back. The camera and the terrain that read it
# are the 3D engine port's.
static var m_v3CenterPosition := Vector3.ZERO


# PythonApplicationModule.cpp:671 appSetCenterPosition: CPythonApplication::SetCenterPosition(fx,
# -fy, fz), which stores y negated again (PythonApplication.cpp:1324).
static func SetCenterPosition(fx: float, fy: float, fz: float) -> void:
	var fy_arg := -fy
	m_v3CenterPosition = Vector3(fx, -fy_arg, fz)


# PythonApplicationModule.cpp:1155 appLogoOpen: success is always 1 (the call to
# CPythonApplication::OnLogoOpen is commented out). CMovieMan::PlayLogo (MovieMan.cpp:101) plays
# the file through DirectShow before it returns; movie playback is the engine audit's (G6), and
# until then the port plays nothing, as PlayMovie does when the file cannot be opened.
static func OnLogoOpen(_szName: String) -> int:
	return 1


# PythonApplicationModule.cpp:1167 appLogoUpdate: always 0, the video is never running.
static func OnLogoUpdate() -> int:
	return 0


# PythonApplicationModule.cpp:1173 appLogoRender: does nothing.
static func OnLogoRender() -> void:
	pass


# PythonApplicationModule.cpp:1179 appLogoClose: does nothing.
static func OnLogoClose() -> void:
	pass
