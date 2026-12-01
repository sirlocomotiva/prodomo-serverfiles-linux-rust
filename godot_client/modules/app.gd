## Port of the "app" module (source/UserInterface/PythonApplicationModule.cpp). Functions are ported by the ports that need them.
class_name app
extends app_constants


# PythonApplicationModule.cpp:477 appAbort -> CPythonApplication::Abort (PythonApplication.cpp:152)
static func Abort() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.Abort()
		return
	# Outside the application (a test, check_scripts.gd) there is no message loop to end.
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
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.Exit()
		return
	if s_cbPostQuitMessage.is_valid():
		s_cbPostQuitMessage.call(0)
		return
	var tree := Engine.get_main_loop() as SceneTree
	if tree != null:
		tree.quit(0)


# PythonApplicationModule.cpp:742 appShowCursor -> CPythonApplication::SetCursorVisible(TRUE)
static func ShowCursor() -> void:
	m_bCursorVisible = true
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetCursorVisible(true)


# PythonApplicationModule.cpp:749 appHideCursor -> CPythonApplication::SetCursorVisible(FALSE)
static func HideCursor() -> void:
	m_bCursorVisible = false
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetCursorVisible(false)


# PythonApplicationModule.cpp:529 appGetTime -> CPythonApplication::GetGlobalTime, the timer's
# current second (PythonApplication.cpp:454 samples CTimer::GetCurrentSecond every frame).
static func GetTime() -> float:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		return rkApp.GetGlobalTime()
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
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetFrameSkip(bool(nFrameSkip))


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
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetCenterPosition(fx, fy_arg, fz)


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


# --- The application loop (G4): the app functions system.py and prototype.py call. ---------------
# Each reaches CPythonApplication::Instance(), which the original asserts exists. Outside the
# application (a test, check_scripts.gd) there is none, and the call does nothing.

# UserInterface.cpp:730 the builtin __COMMAND_LINE__, which system.py copies into the module.
@warning_ignore("unused_private_class_variable")
static var __COMMAND_LINE__ := ""


# PythonApplicationModule.cpp:108 appSetHairColorEnable
static func SetHairColorEnable(nEnable: int) -> void:
	CPythonApplication.HAIR_COLOR_ENABLE = nEnable


# PythonApplicationModule.cpp:119 appSetArmorSpecularEnable
static func SetArmorSpecularEnable(nEnable: int) -> void:
	CPythonApplication.USE_ARMOR_SPECULAR = nEnable


# PythonApplicationModule.cpp:130 appSetWeaponSpecularEnable
static func SetWeaponSpecularEnable(nEnable: int) -> void:
	CPythonApplication.USE_WEAPON_SPECULAR = nEnable


# PythonApplicationModule.cpp:201 appSetMinFog
static func SetMinFog(fMinFog: float) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetMinFog(fMinFog)


# PythonApplicationModule.cpp:418 appSetMouseHandler
static func SetMouseHandler(poHandler: Object) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetMouseHandler(poHandler)


# PythonApplicationModule.cpp:428 appCreate: the title argument is ignored; the window takes the
# executable's APP_TITLE (LOCALE_INC.H:4), not localeInfo.APP_TITLE.
# Returns "" on success, else the exception's message, which the Python caller sees raised as a
# RuntimeError (prototype.py catches it).
static func Create(_szName: String, width: int, height: int, Windowed: int) -> String:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return "CREATE_WINDOW"
	var err := rkApp.Create(null, CPythonApplication.APP_TITLE, width, height, Windowed)
	if err != "":
		push_error("RuntimeError: %s" % err)
	return err


# PythonApplicationModule.cpp:451 appLoop: returns when the message loop ends; a coroutine.
static func Loop() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		await rkApp.Loop()


# PythonApplicationModule.cpp:469 appProcess
static func Process() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null and rkApp.Process():
		return 1
	return 0


# PythonApplicationModule.cpp:489 appSetCamera
static func SetCamera(Distance: float, Pitch: float, Rotation: float, fDestinationHeight: float) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetCamera(Distance, Pitch, Rotation, fDestinationHeight)


# PythonApplicationModule.cpp:534 appGetGlobalTime -> CPythonApplication::GetServerTime
static func GetGlobalTime() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return rkApp.GetServerTime()


# PythonApplicationModule.cpp:539 appGetGlobalTimeStamp -> CPythonApplication::GetServerTimeStamp
static func GetGlobalTimeStamp() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return rkApp.GetServerTimeStamp()


# PythonApplicationModule.cpp:708 appIsPressed
static func IsPressed(iKey: int) -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return 1 if rkApp.IsPressed(iKey) else 0


# PythonApplicationModule.cpp:717 appSetCursor: an unknown number raises "Wrong Cursor Name".
static func SetCursor(iCursorNum: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return
	if not rkApp.SetCursorNum(iCursorNum):
		push_error("Wrong Cursor Name [%d]" % iCursorNum)


# PythonApplicationModule.cpp:737 appGetCursor
static func GetCursor() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return NORMAL
	return rkApp.GetCursorNum()


# PythonApplicationModule.cpp:756 appIsShowCursor
static func IsShowCursor() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 1 if m_bCursorVisible else 0
	return 1 if rkApp.GetCursorVisible() else 0


# PythonApplicationModule.cpp:761 appIsLiarCursorOn
static func IsLiarCursorOn() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return 1 if rkApp.GetLiarCursorOn() else 0


# PythonApplicationModule.cpp:766 appSetSoftwareCursor
static func SetSoftwareCursor() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetCursorMode(CPythonApplication.CURSOR_MODE_SOFTWARE)


# PythonApplicationModule.cpp:772 appSetHardwareCursor
static func SetHardwareCursor() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetCursorMode(CPythonApplication.CURSOR_MODE_HARDWARE)


# --- Complete PythonApplicationModule.cpp release-build surface ---------------------------------


# PythonApplicationModule.cpp:15 appShowWebPage
static func ShowWebPage(szWebPage: String, poRect: Array) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.ShowWebPage(szWebPage, poRect)


# PythonApplicationModule.cpp:38 appMoveWebPage
static func MoveWebPage(poRect: Array) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.MoveWebPage(poRect)


# PythonApplicationModule.cpp:54 appHideWebPage
static func HideWebPage() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.HideWebPage()


# PythonApplicationModule.cpp:61 appIsWebPageMode
static func IsWebPageMode() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return 1 if rkApp.IsWebPageMode() else 0


# PythonApplicationModule.cpp:66 appEnablePerformanceTime
static func EnablePerformanceTime(szMode: String, nEnable: int) -> void:
	if szMode == "RENDER_GAME":
		CPythonApplication.PERF_CHECKER_RENDER_GAME = (nEnable != 0)


# PythonApplicationModule.cpp:96 appSetTextTailLivingTime
static func SetTextTailLivingTime(livingTime: float) -> void:
	CPythonApplication.g_lTextTailLivingTime = int(livingTime * 1000.0)


# PythonApplicationModule.cpp:141 appSetSkillEffectUpgradeEnable
static func SetSkillEffectUpgradeEnable(nEnable: int) -> void:
	CPythonApplication.SKILL_EFFECT_UPGRADE_ENABLE = nEnable


# PythonApplicationModule.cpp:152 SetTwoHandedWeaponAttSpeedDecreaseValue
static func SetTwoHandedWeaponAttSpeedDecreaseValue(iValue: int) -> void:
	CPythonApplication.TWOHANDED_WEWAPON_ATT_SPEED_DECREASE_VALUE = iValue


# PythonApplicationModule.cpp:163 appSetRideHorseEnable
static func SetRideHorseEnable(nEnable: int) -> void:
	CPythonApplication.RIDE_HORSE_ENABLE = nEnable


# PythonApplicationModule.cpp:174 appSetCameraMaxDistance
static func SetCameraMaxDistance(fMax: float) -> void:
	CPythonApplication.ms_fCameraMaxDistance = fMax


# PythonApplicationModule.cpp:184 appSetControlFP
# Win32 x87 FPU 24-bit precision control (_controlfp(_PC_24, _MCW_PC)) has no ARM64/Godot equivalent.
static func SetControlFP() -> void:
	pass


# PythonApplicationModule.cpp:190 appSetSpecularSpeed
static func SetSpecularSpeed(fSpeed: float) -> void:
	CPythonApplication.g_specularSpd = fSpeed


# PythonApplicationModule.cpp:223 appForceSetLocale
static func ForceSetLocale(szName: String, szLocalePath: String) -> void:
	LocaleService.LocaleService_ForceSetLocale(szName, szLocalePath)


# PythonApplicationModule.cpp:246 appSetCHEONMA
static func SetCHEONMA(enable: int) -> void:
	LocaleService.LocaleService_SetCHEONMA(enable != 0)


# PythonApplicationModule.cpp:256 appIsCHEONMA
static func IsCHEONMA() -> int:
	return 1 if LocaleService.LocaleService_IsCHEONMA() else 0


# PythonApplicationModule.cpp:263 appLoadLocaleAddr
# TEA-decrypts a locale addr file using the fixed 16-byte key from PythonApplicationModule.cpp:281.
static func LoadLocaleAddr(addrPath: String) -> PackedByteArray:
	var enc := PackedByteArray()
	if FileAccess.file_exists(addrPath):
		enc = FileAccess.get_file_as_bytes(addrPath)
	else:
		var tree := Engine.get_main_loop() as SceneTree
		var vfs: Object = tree.root.get_node_or_null("VFS") if tree != null and tree.root != null else null
		if vfs != null and vfs.call("file_exists", addrPath):
			enc = vfs.call("read_bytes", addrPath)
	# Defect: PythonApplicationModule.cpp:276,288 used _alloca(size) without checking size >= 4
	# or bounding retSize against the decrypted buffer length.
	if enc.size() < 4:
		return PackedByteArray()
	var tree := Engine.get_main_loop() as SceneTree
	var vfs: Object = tree.root.get_node_or_null("VFS") if tree != null and tree.root != null else null
	if vfs == null:
		return PackedByteArray()
	# Bytes {0x82,0x1b,0x34,0xae, 0x12,0x3b,0xfb,0x17, 0xd7,0x2c,0x39,0xae, 0x41,0x98,0xf1,0x63} as LE u32s.
	var key := PackedInt32Array([
		-1372316798, # 0xae341b82
		0x17fb3b12,
		-1371984681, # 0xae392cd7
		0x63f19841,
	])
	var dec: PackedByteArray = vfs.call("tea_decrypt", enc, key)
	if dec.size() < 4:
		return PackedByteArray()
	var ret_size: int = dec.decode_u32(0)
	if ret_size > dec.size() - 4:
		ret_size = dec.size() - 4
	return dec.slice(4, 4 + ret_size)


# PythonApplicationModule.cpp:296 appLoadLocaleData
static func LoadLocaleData(localePath: String) -> int:
	return 1 if CPythonApplication.LoadLocaleData(localePath) else 0


# PythonApplicationModule.cpp:336 appGetImageInfo -> [canLoad, width, height]
static func GetImageInfo(szFileName: String) -> Array:
	var img: Image = null
	if FileAccess.file_exists(szFileName):
		var candidate := Image.new()
		if candidate.load(szFileName) == OK:
			img = candidate
	if img == null:
		var tree := Engine.get_main_loop() as SceneTree
		var vfs: Object = tree.root.get_node_or_null("VFS") if tree != null and tree.root != null else null
		if vfs != null and vfs.call("file_exists", szFileName):
			var raw: PackedByteArray = vfs.call("read_bytes", szFileName)
			if raw.size() >= 4:
				var ext := szFileName.get_extension().to_lower()
				if raw[0] == 0x89 and raw[1] == 0x50 and raw[2] == 0x4E and raw[3] == 0x47:
					ext = "png"
				elif raw[0] == 0xFF and raw[1] == 0xD8:
					ext = "jpg"
				var decoded: Dictionary = vfs.call("decode_image_rgba", raw, ext, false)
				var dw := int(decoded.get("width", 0))
				var dh := int(decoded.get("height", 0))
				if dw > 0 and dh > 0:
					return [1, dw, dh]
		return [0, 0, 0]
	return [1, img.get_width(), img.get_height()]


# PythonApplicationModule.cpp:364 appIsExistFile (CEterPackManager::isExist)
static func IsExistFile(szFileName: String) -> int:
	var tree := Engine.get_main_loop() as SceneTree
	var vfs: Object = tree.root.get_node_or_null("VFS") if tree != null and tree.root != null else null
	if vfs != null and bool(vfs.call("file_exists", szFileName)):
		return 1
	if FileAccess.file_exists(szFileName):
		return 1
	return 0


# PythonApplicationModule.cpp:375 appGetFileList (FindFirstFile wildcard match)
static func GetFileList(szFilter: String) -> Array:
	var normalized := szFilter.replace("\\", "/")
	var slash := normalized.rfind("/")
	var dir_path := "."
	var pattern := normalized
	if slash >= 0:
		dir_path = normalized.substr(0, slash)
		if dir_path.is_empty():
			dir_path = "/"
		elif dir_path.ends_with(":/"):
			dir_path += "/"
		pattern = normalized.substr(slash + 1)
	if pattern.is_empty():
		pattern = "*"
	var out: Array = []
	var da := DirAccess.open(dir_path)
	if da == null:
		return out
	da.list_dir_begin()
	while true:
		var fname := da.get_next()
		if fname.is_empty():
			break
		if fname == "." or fname == "..":
			continue
		if fname.matchn(pattern):
			out.append(fname)
	da.list_dir_end()
	out.sort()
	return out


# PythonApplicationModule.cpp:404 appUpdateGame
static func UpdateGame() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.UpdateGame()


# PythonApplicationModule.cpp:410 appRenderGame
static func RenderGame() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.RenderGame()


# PythonApplicationModule.cpp:458 appGetInfo
static func GetInfo(nInfo: int) -> String:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		return rkApp.GetInfo(nInfo)
	match nInfo:
		INFO_ACTOR:
			return CPythonCharacterManager.Instance().GetInfo()
		INFO_EFFECT:
			return "Effect: Inst 0, Pool 0"
		INFO_ITEM:
			var out: Array = []
			CPythonItem.Instance().GetInfo(out)
			return String(out[0]) if not out.is_empty() else ""
		INFO_TEXTTAIL:
			return "TextTail: Inst 0"
	return ""


# PythonApplicationModule.cpp:511 appGetCamera -> [Distance, Pitch, Rotation, DestinationHeight]
static func GetCamera() -> Array:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return [0.0, 0.0, 0.0, 0.0]
	return rkApp.GetCamera()


# PythonApplicationModule.cpp:519 appGetCameraPitch
static func GetCameraPitch() -> float:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0.0
	return rkApp.GetPitch()


# PythonApplicationModule.cpp:524 appGetCameraRotation
static func GetCameraRotation() -> float:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0.0
	return rkApp.GetRotation()


# PythonApplicationModule.cpp:544 appGetUpdateFPS
static func GetUpdateFPS() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return rkApp.GetUpdateFPS()


# PythonApplicationModule.cpp:549 appGetRenderFPS
static func GetRenderFPS() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return rkApp.GetRenderFPS()


# PythonApplicationModule.cpp:554 appRotateCamera
static func RotateCamera(iDirection: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.RotateCamera(iDirection)


# PythonApplicationModule.cpp:563 appPitchCamera
static func PitchCamera(iDirection: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.PitchCamera(iDirection)


# PythonApplicationModule.cpp:572 appZoomCamera
static func ZoomCamera(iDirection: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.ZoomCamera(iDirection)


# PythonApplicationModule.cpp:581 appMovieRotateCamera
static func MovieRotateCamera(iDirection: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.MovieRotateCamera(iDirection)


# PythonApplicationModule.cpp:590 appMoviePitchCamera
static func MoviePitchCamera(iDirection: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.MoviePitchCamera(iDirection)


# PythonApplicationModule.cpp:599 appMovieZoomCamera
static func MovieZoomCamera(iDirection: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.MovieZoomCamera(iDirection)


# PythonApplicationModule.cpp:608 appMovieResetCamera
static func MovieResetCamera() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.MovieResetCamera()


# PythonApplicationModule.cpp:614 appGetFaceSpeed
static func GetFaceSpeed() -> float:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0.0
	return rkApp.GetFaceSpeed()


# PythonApplicationModule.cpp:619 appGetRenderTime -> [aveRenderTime, curRenderTime]
static func GetRenderTime() -> Array:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return [0.0, 0]
	return [rkApp.GetAveRenderTime(), rkApp.GetCurRenderTime()]


# PythonApplicationModule.cpp:626 appGetUpdateTime
static func GetUpdateTime() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return rkApp.GetCurUpdateTime()


# PythonApplicationModule.cpp:631 appGetLoad
static func GetLoad() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return rkApp.GetLoad()


# PythonApplicationModule.cpp:635 appGetFaceCount
static func GetFaceCount() -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return rkApp.GetFaceCount()


# PythonApplicationModule.cpp:640 appGetAvaiableTextureMememory (spelling matches Reference client)
static func GetAvailableTextureMemory() -> int:
	var used := int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED))
	var budget := 512 * 1024 * 1024
	return maxi(0, budget - used)


# PythonApplicationModule.cpp:645 appSetFPS
static func SetFPS(iFPS: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetFPS(iFPS)


# PythonApplicationModule.cpp:656 appSetGlobalCenterPosition
static func SetGlobalCenterPosition(x: int, y: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetGlobalCenterPosition(x, y)
	else:
		m_v3CenterPosition = Vector3(float(x), -float(y), 0.0)


# PythonApplicationModule.cpp:698 appRunPythonFile -> CPythonLauncher::RunFile
static func RunPythonFile(szFileName: String) -> int:
	var stem := szFileName.get_file().get_basename()
	if stem.is_empty():
		return 0
	var gd_path := "res://ui/%s.gd" % stem
	if ResourceLoader.exists(gd_path):
		var scr: Variant = load(gd_path)
		if scr != null:
			if scr is Script and (scr as Script).has_method("RunApp"):
				scr.call("RunApp")
			return 1
	return 0


# PythonApplicationModule.cpp:778 appSetConnectData
static func SetConnectData(szIP: String, iPort: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetConnectData(szIP, iPort)


# PythonApplicationModule.cpp:793 appGetConnectData -> [ip, port]
static func GetConnectData() -> Array:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return ["", 0]
	return rkApp.GetConnectData()


# PythonApplicationModule.cpp:823 appGetRotatingDirection -> GameUtil.cpp:364 GetRotatingDirection
static func GetRotatingDirection(fSource: float, fTarget: float) -> int:
	fSource = fposmod(fSource, 360.0)
	fTarget = fposmod(fTarget, 360.0)
	if absf(fSource - fTarget) < 2.0:
		return DEGREE_DIRECTION_SAME
	if fSource < 180.0:
		if fTarget < fSource:
			return DEGREE_DIRECTION_RIGHT
		if fTarget > fSource + 180.0:
			return DEGREE_DIRECTION_RIGHT
		return DEGREE_DIRECTION_LEFT
	else:
		if fTarget > fSource:
			return DEGREE_DIRECTION_LEFT
		if fTarget < fSource - 180.0:
			return DEGREE_DIRECTION_LEFT
		return DEGREE_DIRECTION_RIGHT


# PythonApplicationModule.cpp:835 appGetDegreeDifference -> GameUtil.cpp:339 GetDegreeDifference
static func GetDegreeDifference(fSource: float, fTarget: float) -> float:
	fSource = fposmod(fSource, 360.0)
	fTarget = fposmod(fTarget, 360.0)
	if fSource < 180.0:
		if fTarget < fSource:
			return fSource - fTarget
		if fTarget > fSource + 180.0:
			return (360.0 - fTarget) + fSource
		return fTarget - fSource
	else:
		if fTarget > fSource:
			return fTarget - fSource
		if fTarget < fSource - 180.0:
			return (360.0 - fSource) + fTarget
		return fSource - fTarget


# PythonApplicationModule.cpp:847 appSleep
static func Sleep(iTime: int) -> void:
	if iTime > 0:
		OS.delay_msec(iTime)


# PythonApplicationModule.cpp:878 appEnableSpecialCameraMode
static func EnableSpecialCameraMode() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.EnableSpecialCameraMode()


# PythonApplicationModule.cpp:884 appSetCameraSpeed
static func SetCameraSpeed(iPercentage: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetCameraSpeed(iPercentage)


# PythonApplicationModule.cpp:898 appIsFileExist (_access(szFileName, 0) != -1)
static func IsFileExist(szFileName: String) -> int:
	return 1 if FileAccess.file_exists(szFileName) else 0


# PythonApplicationModule.cpp:907 appSetCameraSetting
static func SetCameraSetting(ix: int, iy: int, iz: int, iZoom: int, iRotation: int, iPitch: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return
	var cs := CPythonApplication.SCameraSetting.new()
	cs.v3CenterPosition = Vector3(float(ix), float(iy), float(iz))
	cs.fZoom = float(iZoom)
	cs.fRotation = float(iRotation)
	cs.fPitch = float(iPitch)
	rkApp.SetEventCamera(cs)


# PythonApplicationModule.cpp:941 appSaveCameraSetting
static func SaveCameraSetting(szFileName: String) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SaveCameraSetting(szFileName)


# PythonApplicationModule.cpp:951 appLoadCameraSetting
static func LoadCameraSetting(szFileName: String) -> int:
	var rkApp := CPythonApplication.Instance()
	if rkApp == null:
		return 0
	return 1 if rkApp.LoadCameraSetting(szFileName) else 0


# PythonApplicationModule.cpp:961 appSetDefaultCamera
static func SetDefaultCamera() -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetDefaultCamera()


# PythonApplicationModule.cpp:967 appSetSightRange
static func SetSightRange(iRange: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.SetForceSightRange(iRange)


# PythonApplicationModule.cpp:979 apptestGetAccumulationTime
static func testGetAccumulationTime() -> int:
	return CPythonApplication.g_iAccumulationTime


# PythonApplicationModule.cpp:984 apptestResetAccumulationTime
static func testResetAccumulationTime() -> void:
	CPythonApplication.g_iAccumulationTime = 0


# PythonApplicationModule.cpp:990 apptestSetSpecularColor
static func testSetSpecularColor(fr: float, fg: float, fb: float) -> void:
	CPythonApplication.g_fSpecularColor = Color(fr, fg, fb, 1.0)


# PythonApplicationModule.cpp:1005 appSetVisibleNotice
static func SetVisibleNotice(iFlag: int) -> void:
	CPythonApplication.bVisibleNotice = (iFlag != 0)


# PythonApplicationModule.cpp:1014 appIsVisibleNotice
static func IsVisibleNotice() -> int:
	return 1 if CPythonApplication.bVisibleNotice else 0


# PythonApplicationModule.cpp:1019 appEnableTestServerFlag
static func EnableTestServerFlag() -> void:
	CPythonApplication.bTestServerFlag = true


# PythonApplicationModule.cpp:1025 appIsEnableTestServerFlag
static func IsEnableTestServerFlag() -> int:
	return 1 if CPythonApplication.bTestServerFlag else 0


# PythonApplicationModule.cpp:1128 appIsDevStage
static func IsDevStage() -> int:
	return 0


# PythonApplicationModule.cpp:1137 appIsTestStage
static func IsTestStage() -> int:
	return 0


# PythonApplicationModule.cpp:1146 appIsLiveStage
static func IsLiveStage() -> int:
	return 1


# PythonApplicationModule.cpp:1186 appSetMultiFarmExeIcon (ENABLE_MULTIFARM_BLOCK)
static func SetMultiFarmExeIcon(iStatus: int) -> void:
	var rkApp := CPythonApplication.Instance()
	if rkApp != null:
		rkApp.MultiFarmBlockIcon(iStatus)


# PythonApplicationModule.cpp:1198 appSetLoca (ENABLE_MULTI_LANGUAGE_SYSTEM)
static func SetLoca(iCodePage: int, szLocale: String) -> int:
	return 1 if LocaleService.LocaleService_SaveLoca(iCodePage, szLocale) else 0
