class_name CPythonSystem
extends RefCounted
## Port of CPythonSystem (client/source/UserInterface/PythonSystem.h, PythonSystem.cpp):
## client graphics, audio, UI flag, and window status configuration (`metin2.cfg` and
## `interface.cfg`). Release-build switches active per Locale_inc.h: ENABLE_FOV_OPTION,
## ENABLE_GRAPHIC_ON_OFF, WJ_SHOW_MOB_INFO, ENABLE_SHOW_MOBAIFLAG, ENABLE_SHOW_MOBLEVEL,
## RENEW_SCALE, ENABLE_PREMIUM_PRIVATE_SHOP.

# PythonSystem.h:6 EWindow
const WINDOW_STATUS := 0
const WINDOW_INVENTORY := 1
const WINDOW_ABILITY := 2
const WINDOW_SOCIETY := 3
const WINDOW_JOURNAL := 4
const WINDOW_COMMAND := 5
const WINDOW_QUICK := 6
const WINDOW_GAUGE := 7
const WINDOW_MINIMAP := 8
const WINDOW_CHAT := 9
const WINDOW_MAX_NUM := 10

# PythonSystem.h:23
const FREQUENCY_MAX_NUM := 30
const RESOLUTION_MAX_NUM := 100

# PythonSystem.cpp:5
const DEFAULT_VALUE_ALWAYS_SHOW_NAME := true

# PythonSystem.cpp:533 external g_iLoadingDelayTime (UserInterface.cpp default 20)
static var g_iLoadingDelayTime: int = 20

static var ms_singleton: CPythonSystem = null


# PythonSystem.h:29 SResolution
class SResolution:
	extends RefCounted
	var width: int = 0
	var height: int = 0
	var bpp: int = 0
	# Defect: PythonSystem.h:35 declared frequency[20] while PythonSystem.cpp:91 bounded
	# frequency_count by FREQUENCY_MAX_NUM (30), risking an out-of-bounds write.
	var frequency: PackedInt32Array = PackedInt32Array()
	var frequency_count: int = 0

	func _init() -> void:
		frequency.resize(FREQUENCY_MAX_NUM)
		frequency.fill(0)


# PythonSystem.h:39 SWindowStatus
class SWindowStatus:
	extends RefCounted
	var isVisible: int = 0
	var isMinimized: int = 0
	var ixPosition: int = 0
	var iyPosition: int = 0
	var iHeight: int = 0


# PythonSystem.h:49 SConfig
class SConfig:
	extends RefCounted
	var width: int = 1024
	var height: int = 768
	var bpp: int = 32
	var frequency: int = 0

	var is_software_cursor: bool = false
	var is_object_culling: bool = true
	var iDistance: int = 3
	var iShadowLevel: int = 3
	# ENABLE_FOV_OPTION
	var iFOVLevel: float = 30.0
	var music_volume: float = 1.0
	var voice_volume: int = 5

	var gamma: int = 3

	var isSaveID: int = 0
	var SaveID: String = ""

	var bWindowed: bool = false
	var bDecompressDDS: bool = false
	var bNoSoundCard: bool = false
	var bUseDefaultIME: bool = false
	var bSoftwareTiling: int = 0
	var bViewChat: bool = true
	var bAlwaysShowName: bool = DEFAULT_VALUE_ALWAYS_SHOW_NAME
	var bShowDamage: bool = true
	var bShowSalesText: bool = true
	# ENABLE_GRAPHIC_ON_OFF
	var iEffectLevel: int = 0
	var iDropItemLevel: int = 0
	var bNpcNameStatus: bool = false
	# WJ_SHOW_MOB_INFO && ENABLE_SHOW_MOBAIFLAG
	var bShowMobAIFlag: bool = true
	# WJ_SHOW_MOB_INFO && ENABLE_SHOW_MOBLEVEL
	var bShowMobLevel: bool = true
	# RENEW_SCALE
	var fStoneScale: float = 1.0
	var fBossScale: float = 1.0
	# ENABLE_PREMIUM_PRIVATE_SHOP
	var fPrivateShopViewDistance: float = 1.0
	var iAmbianceMode: int = 0

	func Duplicate() -> SConfig:
		var c := SConfig.new()
		c.width = width
		c.height = height
		c.bpp = bpp
		c.frequency = frequency
		c.is_software_cursor = is_software_cursor
		c.is_object_culling = is_object_culling
		c.iDistance = iDistance
		c.iShadowLevel = iShadowLevel
		c.iFOVLevel = iFOVLevel
		c.music_volume = music_volume
		c.voice_volume = voice_volume
		c.gamma = gamma
		c.isSaveID = isSaveID
		c.SaveID = SaveID
		c.bWindowed = bWindowed
		c.bDecompressDDS = bDecompressDDS
		c.bNoSoundCard = bNoSoundCard
		c.bUseDefaultIME = bUseDefaultIME
		c.bSoftwareTiling = bSoftwareTiling
		c.bViewChat = bViewChat
		c.bAlwaysShowName = bAlwaysShowName
		c.bShowDamage = bShowDamage
		c.bShowSalesText = bShowSalesText
		c.iEffectLevel = iEffectLevel
		c.iDropItemLevel = iDropItemLevel
		c.bNpcNameStatus = bNpcNameStatus
		c.bShowMobAIFlag = bShowMobAIFlag
		c.bShowMobLevel = bShowMobLevel
		c.fStoneScale = fStoneScale
		c.fBossScale = fBossScale
		c.fPrivateShopViewDistance = fPrivateShopViewDistance
		c.iAmbianceMode = iAmbianceMode
		return c


# PythonSystem.h:206-214
var m_ResolutionList: Array[SResolution] = []
var m_ResolutionCount: int = 0

var m_Config: SConfig = SConfig.new()
var m_OldConfig: SConfig = SConfig.new()

var m_isInterfaceConfig: bool = false
var m_poInterfaceHandler: WeakRef = null
var m_WindowStatus: Array[SWindowStatus] = []

## Writable paths on macOS/Godot (macOS .app bundles cannot write to configs/ beside binary).
var m_strConfigPath: String = "user://metin2.cfg"
var m_strInterfaceConfigPath: String = "user://interface.cfg"


static func Instance() -> CPythonSystem:
	if ms_singleton == null:
		ms_singleton = CPythonSystem.new()
	return ms_singleton


# PythonSystem.cpp:840 CPythonSystem::CPythonSystem
func _init() -> void:
	m_ResolutionList.clear()
	for _i in RESOLUTION_MAX_NUM:
		m_ResolutionList.append(SResolution.new())
	m_ResolutionCount = 0

	m_WindowStatus.clear()
	for _i in WINDOW_MAX_NUM:
		m_WindowStatus.append(SWindowStatus.new())

	m_poInterfaceHandler = null

	SetDefaultConfig()
	LoadConfig()
	ChangeSystem()

	if LoadInterfaceStatus():
		m_isInterfaceConfig = true
	else:
		m_isInterfaceConfig = false


# PythonSystem.cpp:7 CPythonSystem::SetInterfaceHandler
func SetInterfaceHandler(poHandler: Variant) -> void:
	if poHandler == null or (typeof(poHandler) == TYPE_INT and int(poHandler) == 0):
		m_poInterfaceHandler = null
		return
	m_poInterfaceHandler = CWindow.MakeHandler(poHandler)


# PythonSystem.cpp:20 CPythonSystem::DestroyInterfaceHandler
func DestroyInterfaceHandler() -> void:
	m_poInterfaceHandler = null


# PythonSystem.cpp:25 CPythonSystem::SaveWindowStatus
func SaveWindowStatus(iIndex: int, iVisible: int, iMinimized: int, ix: int, iy: int, iHeight: int) -> void:
	# Defect: PythonSystem.cpp:25 wrote m_WindowStatus[iIndex] without bounds checking.
	if iIndex < 0 or iIndex >= WINDOW_MAX_NUM:
		return
	var st: SWindowStatus = m_WindowStatus[iIndex]
	st.isVisible = iVisible
	st.isMinimized = iMinimized
	st.ixPosition = ix
	st.iyPosition = iy
	st.iHeight = iHeight


# PythonSystem.cpp:34 CPythonSystem::GetDisplaySettings
# Enumerates standard 800x600+ 32bpp modes plus the active DisplayServer mode when not headless.
func GetDisplaySettings() -> void:
	for i in RESOLUTION_MAX_NUM:
		m_ResolutionList[i] = SResolution.new()
	m_ResolutionCount = 0

	var modes: Array = [
		[800, 600, 32, 60],
		[1024, 768, 32, 60],
		[1280, 720, 32, 60],
		[1280, 800, 32, 60],
		[1280, 1024, 32, 60],
		[1366, 768, 32, 60],
		[1600, 900, 32, 60],
		[1920, 1080, 32, 60],
	]
	if DisplayServer.get_name() != "headless":
		var scr := DisplayServer.window_get_current_screen()
		var sz := DisplayServer.screen_get_size(scr)
		var hz := int(round(DisplayServer.screen_get_refresh_rate(scr)))
		if hz <= 0:
			hz = 60
		if sz.x >= 800 and sz.y >= 600:
			modes.append([sz.x, sz.y, 32, hz])
	if m_Config.width >= 800 and m_Config.height >= 600:
		var cfg_bpp := m_Config.bpp if m_Config.bpp == 16 or m_Config.bpp == 32 else 32
		var cfg_hz := m_Config.frequency if m_Config.frequency > 0 else 60
		modes.append([m_Config.width, m_Config.height, cfg_bpp, cfg_hz])

	for mode: Array in modes:
		var w := int(mode[0])
		var h := int(mode[1])
		var bpp := int(mode[2])
		var hz := int(mode[3])
		if w < 800 or h < 600:
			continue
		if bpp != 16 and bpp != 32:
			continue
		var found_res := false
		for i in m_ResolutionCount:
			var r: SResolution = m_ResolutionList[i]
			if r.bpp != bpp or r.width != w or r.height != h:
				continue
			var found_freq := false
			for j in r.frequency_count:
				if r.frequency[j] == hz:
					found_freq = true
					break
			if not found_freq and r.frequency_count < FREQUENCY_MAX_NUM:
				r.frequency[r.frequency_count] = hz
				r.frequency_count += 1
			found_res = true
			break
		if not found_res and m_ResolutionCount < RESOLUTION_MAX_NUM:
			var r: SResolution = m_ResolutionList[m_ResolutionCount]
			r.width = w
			r.height = h
			r.bpp = bpp
			r.frequency[0] = hz
			r.frequency_count = 1
			m_ResolutionCount += 1


# PythonSystem.cpp:114 CPythonSystem::GetResolutionCount
func GetResolutionCount() -> int:
	return m_ResolutionCount


# PythonSystem.cpp:119 CPythonSystem::GetFrequencyCount
func GetFrequencyCount(index: int) -> int:
	# Defect: PythonSystem.cpp:121 did not guard against negative index.
	if index < 0 or index >= m_ResolutionCount:
		return 0
	return m_ResolutionList[index].frequency_count


# PythonSystem.cpp:127 CPythonSystem::GetResolution -> [ok, width, height, bpp]
func GetResolution(index: int) -> Array:
	# Defect: PythonSystem.cpp:129 did not guard against negative index.
	if index < 0 or index >= m_ResolutionCount:
		return [false, 0, 0, 0]
	var r: SResolution = m_ResolutionList[index]
	return [true, r.width, r.height, r.bpp]


# PythonSystem.cpp:138 CPythonSystem::GetFrequency -> [ok, frequency]
func GetFrequency(index: int, freq_index: int) -> Array:
	# Defect: PythonSystem.cpp:140,143 did not guard against negative indices.
	if index < 0 or index >= m_ResolutionCount:
		return [false, 0]
	var r: SResolution = m_ResolutionList[index]
	if freq_index < 0 or freq_index >= r.frequency_count:
		return [false, 0]
	return [true, r.frequency[freq_index]]


# PythonSystem.cpp:150 CPythonSystem::GetResolutionIndex
func GetResolutionIndex(width: int, height: int, bit: int) -> int:
	var i := 0
	while i < m_ResolutionCount:
		var r: SResolution = m_ResolutionList[i]
		if r.width == width and r.height == height and r.bpp == bit:
			return i
		i += 1
	return 0


# PythonSystem.cpp:167 CPythonSystem::GetFrequencyIndex
func GetFrequencyIndex(res_index: int, frequency: int) -> int:
	var i := 0
	while true:
		var res := GetFrequency(res_index, i)
		if not bool(res[0]):
			break
		if int(res[1]) == frequency:
			return i
		i += 1
	return 0


# PythonSystem.cpp:183 CPythonSystem::GetWidth
func GetWidth() -> int:
	return m_Config.width


# PythonSystem.cpp:188 CPythonSystem::GetHeight
func GetHeight() -> int:
	return m_Config.height


# PythonSystem.cpp:192 CPythonSystem::GetBPP
func GetBPP() -> int:
	return m_Config.bpp


# PythonSystem.cpp:196 CPythonSystem::GetFrequency() (0-arg overload; GDScript disallows overloads)
func GetConfigFrequency() -> int:
	return m_Config.frequency

# PythonSystem.cpp:201 CPythonSystem::IsNoSoundCard
func IsNoSoundCard() -> bool:
	return m_Config.bNoSoundCard


# PythonSystem.cpp:206 CPythonSystem::IsSoftwareCursor
func IsSoftwareCursor() -> bool:
	return m_Config.is_software_cursor


# PythonSystem.cpp:211 CPythonSystem::GetMusicVolume
func GetMusicVolume() -> float:
	return m_Config.music_volume


# PythonSystem.cpp:216 CPythonSystem::GetSoundVolume
func GetSoundVolume() -> int:
	return m_Config.voice_volume


# PythonSystem.cpp:221 CPythonSystem::SetMusicVolume
func SetMusicVolume(fVolume: float) -> void:
	m_Config.music_volume = fVolume


# PythonSystem.cpp:226 CPythonSystem::SetSoundVolumef
func SetSoundVolumef(fVolume: float) -> void:
	m_Config.voice_volume = int(5.0 * fVolume) & 0xFF


# PythonSystem.cpp:232 CPythonSystem::SetFOVLevel (ENABLE_FOV_OPTION)
func SetFOVLevel(fFOV: float) -> void:
	m_Config.iFOVLevel = clampf(fFOV, 30.0, 120.0)


# PythonSystem.cpp:237 CPythonSystem::GetFOVLevel (ENABLE_FOV_OPTION)
func GetFOVLevel() -> float:
	return m_Config.iFOVLevel


# PythonSystem.cpp:243 CPythonSystem::GetDistance
func GetDistance() -> int:
	return m_Config.iDistance


# PythonSystem.cpp:248 CPythonSystem::GetShadowLevel
func GetShadowLevel() -> int:
	return m_Config.iShadowLevel


# PythonSystem.cpp:253 CPythonSystem::SetShadowLevel
func SetShadowLevel(level: int) -> void:
	m_Config.iShadowLevel = mini(maxi(0, level), 5)
	# CPythonBackground::instance().RefreshShadowLevel(): delegated when 3D background port loads.


# PythonSystem.cpp:259 CPythonSystem::IsSaveID
func IsSaveID() -> int:
	return m_Config.isSaveID


# PythonSystem.cpp:264 CPythonSystem::GetSaveID
func GetSaveID() -> String:
	return m_Config.SaveID


# PythonSystem.cpp:269 CPythonSystem::isViewCulling
func isViewCulling() -> bool:
	return m_Config.is_object_culling


# PythonSystem.cpp:274 CPythonSystem::SetSaveID
func SetSaveID(iValue: int, c_szSaveID: String) -> void:
	if iValue != 1:
		return
	m_Config.isSaveID = iValue
	m_Config.SaveID = c_szSaveID.substr(0, 19)


# PythonSystem.cpp:284 CPythonSystem::GetConfig
func GetConfig() -> SConfig:
	return m_Config


# PythonSystem.cpp:289 CPythonSystem::SetConfig
func SetConfig(pNewConfig: SConfig) -> void:
	m_Config = pNewConfig.Duplicate()


# PythonSystem.cpp:294 CPythonSystem::SetDefaultConfig
func SetDefaultConfig() -> void:
	m_Config = SConfig.new()
	m_Config.width = 1024
	m_Config.height = 768
	m_Config.bpp = 32
	m_Config.frequency = 0
	m_Config.bWindowed = false
	m_Config.is_software_cursor = false
	m_Config.is_object_culling = true
	m_Config.iDistance = 3
	m_Config.gamma = 3
	m_Config.music_volume = 1.0
	m_Config.voice_volume = 5
	m_Config.isSaveID = 0
	m_Config.SaveID = ""
	m_Config.bDecompressDDS = false
	m_Config.bNoSoundCard = false
	m_Config.bUseDefaultIME = false
	m_Config.bSoftwareTiling = 0
	m_Config.iShadowLevel = 3
	# ENABLE_FOV_OPTION
	m_Config.iFOVLevel = 30.0
	m_Config.bViewChat = true
	m_Config.bAlwaysShowName = DEFAULT_VALUE_ALWAYS_SHOW_NAME
	m_Config.bShowDamage = true
	m_Config.bShowSalesText = true
	# WJ_SHOW_MOB_INFO && ENABLE_SHOW_MOBAIFLAG
	m_Config.bShowMobAIFlag = true
	# WJ_SHOW_MOB_INFO && ENABLE_SHOW_MOBLEVEL
	m_Config.bShowMobLevel = true
	# RENEW_SCALE
	m_Config.fStoneScale = 1.0
	m_Config.fBossScale = 1.0
	# ENABLE_GRAPHIC_ON_OFF
	m_Config.iEffectLevel = 0
	m_Config.iDropItemLevel = 0
	m_Config.bNpcNameStatus = false
	# ENABLE_PREMIUM_PRIVATE_SHOP
	m_Config.fPrivateShopViewDistance = 1.0
	m_Config.iAmbianceMode = 0
	m_OldConfig = m_Config.Duplicate()


# PythonSystem.cpp:351 CPythonSystem::IsWindowed
func IsWindowed() -> bool:
	return m_Config.bWindowed


# PythonSystem.cpp:356 CPythonSystem::IsViewChat
func IsViewChat() -> bool:
	return m_Config.bViewChat


# PythonSystem.cpp:361 CPythonSystem::GetAmbianceMode
func GetAmbianceMode() -> int:
	return m_Config.iAmbianceMode


# PythonSystem.cpp:366 CPythonSystem::SetAmbianceMode
func SetAmbianceMode(iFlag: int) -> void:
	m_Config.iAmbianceMode = iFlag


# PythonSystem.cpp:371 CPythonSystem::SetViewChatFlag
func SetViewChatFlag(iFlag: int) -> void:
	m_Config.bViewChat = (iFlag == 1)


# PythonSystem.cpp:376 CPythonSystem::IsAlwaysShowName
func IsAlwaysShowName() -> bool:
	return m_Config.bAlwaysShowName


# PythonSystem.cpp:381 CPythonSystem::SetAlwaysShowNameFlag
func SetAlwaysShowNameFlag(iFlag: int) -> void:
	m_Config.bAlwaysShowName = (iFlag == 1)


# PythonSystem.cpp:386 CPythonSystem::IsShowDamage
func IsShowDamage() -> bool:
	return m_Config.bShowDamage


# PythonSystem.cpp:391 CPythonSystem::SetShowDamageFlag
func SetShowDamageFlag(iFlag: int) -> void:
	m_Config.bShowDamage = (iFlag == 1)


# PythonSystem.cpp:396 CPythonSystem::IsShowSalesText
func IsShowSalesText() -> bool:
	return m_Config.bShowSalesText


# PythonSystem.cpp:401 CPythonSystem::SetShowSalesTextFlag
func SetShowSalesTextFlag(iFlag: int) -> void:
	m_Config.bShowSalesText = (iFlag == 1)


# PythonSystem.cpp:407 CPythonSystem::IsShowMobAIFlag (WJ_SHOW_MOB_INFO && ENABLE_SHOW_MOBAIFLAG)
func IsShowMobAIFlag() -> bool:
	return m_Config.bShowMobAIFlag


# PythonSystem.cpp:412 CPythonSystem::SetShowMobAIFlagFlag
func SetShowMobAIFlagFlag(iFlag: int) -> void:
	m_Config.bShowMobAIFlag = (iFlag == 1)


# PythonSystem.cpp:418 CPythonSystem::IsShowMobLevel (WJ_SHOW_MOB_INFO && ENABLE_SHOW_MOBLEVEL)
func IsShowMobLevel() -> bool:
	return m_Config.bShowMobLevel


# PythonSystem.cpp:423 CPythonSystem::SetShowMobLevelFlag
func SetShowMobLevelFlag(iFlag: int) -> void:
	m_Config.bShowMobLevel = (iFlag == 1)


# PythonSystem.cpp:429 CPythonSystem::IsAutoTiling
func IsAutoTiling() -> bool:
	return m_Config.bSoftwareTiling == 0


# PythonSystem.cpp:438 CPythonSystem::GetEffectLevel (ENABLE_GRAPHIC_ON_OFF)
func GetEffectLevel() -> int:
	return m_Config.iEffectLevel


# PythonSystem.cpp:442 CPythonSystem::SetEffectLevel
func SetEffectLevel(level: int) -> void:
	m_Config.iEffectLevel = mini(maxi(0, level), 5)


# PythonSystem.cpp:447 CPythonSystem::GetDropItemLevel (ENABLE_GRAPHIC_ON_OFF)
func GetDropItemLevel() -> int:
	return m_Config.iDropItemLevel


# PythonSystem.cpp:451 CPythonSystem::SetDropItemLevel
func SetDropItemLevel(level: int) -> void:
	m_Config.iDropItemLevel = mini(maxi(0, level), 5)


# PythonSystem.cpp:456 CPythonSystem::IsNpcNameStatus (ENABLE_GRAPHIC_ON_OFF)
func IsNpcNameStatus() -> bool:
	return m_Config.bNpcNameStatus


# PythonSystem.cpp:460 CPythonSystem::SetNpcNameStatusFlag
func SetNpcNameStatusFlag(iFlag: int) -> void:
	m_Config.bNpcNameStatus = (iFlag == 1)


# PythonSystem.cpp:466 CPythonSystem::SetSoftwareTiling
func SetSoftwareTiling(isEnable: bool) -> void:
	m_Config.bSoftwareTiling = 1 if isEnable else 2


# PythonSystem.cpp:474 CPythonSystem::IsSoftwareTiling
func IsSoftwareTiling() -> bool:
	return m_Config.bSoftwareTiling == 1


# PythonSystem.cpp:482 CPythonSystem::IsUseDefaultIME
func IsUseDefaultIME() -> bool:
	return m_Config.bUseDefaultIME


# PythonSystem.h:200 CPythonSystem::GetPrivateShopViewDistance (ENABLE_PREMIUM_PRIVATE_SHOP)
func GetPrivateShopViewDistance() -> float:
	return m_Config.fPrivateShopViewDistance


# PythonSystem.h:201 CPythonSystem::SetPrivateShopViewDistance (ENABLE_PREMIUM_PRIVATE_SHOP)
func SetPrivateShopViewDistance(fDistance: float) -> void:
	m_Config.fPrivateShopViewDistance = fDistance


# PythonSystem.cpp:859 CPythonSystem::GetStoneScale (RENEW_SCALE)
func GetStoneScale() -> float:
	return m_Config.fStoneScale


# PythonSystem.cpp:864 CPythonSystem::SetStoneScale (RENEW_SCALE)
func SetStoneScale(fScaleVal: float) -> void:
	m_Config.fStoneScale = fScaleVal


# PythonSystem.cpp:869 CPythonSystem::GetBossScale (RENEW_SCALE)
func GetBossScale() -> float:
	return m_Config.fBossScale


# PythonSystem.cpp:874 CPythonSystem::SetBossScale (RENEW_SCALE)
func SetBossScale(fScaleVal: float) -> void:
	m_Config.fBossScale = fScaleVal


static func _ParseLegacyLogScale(val_str: String) -> float:
	if val_str.find(".") == -1:
		var iv := int(val_str)
		if iv == 0:
			return 0.0
		return pow(10.0, -1.0 + (float(iv) / 5.0))
	return float(val_str)


static func _ReadVfsConfig() -> String:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return ""
	var vfs: Object = tree.root.get_node_or_null("VFS")
	if vfs == null:
		return ""
	if vfs.call("file_exists", "configs/metin2.cfg"):
		return String(vfs.call("read_text", "configs/metin2.cfg"))
	if vfs.call("file_exists", "metin2.cfg"):
		return String(vfs.call("read_text", "metin2.cfg"))
	return ""


# PythonSystem.cpp:487 CPythonSystem::LoadConfig
func LoadConfig() -> bool:
	var text := ""
	if not m_strConfigPath.is_empty() and FileAccess.file_exists(m_strConfigPath):
		text = FileAccess.get_file_as_string(m_strConfigPath)
	else:
		text = _ReadVfsConfig()
		if text.is_empty():
			return false

	for raw_line in text.split("\n"):
		var line := raw_line.strip_edges()
		if line.is_empty():
			continue
		var tokens: PackedStringArray = []
		for part in line.replace("\t", " ").split(" ", false):
			tokens.append(part)
		if tokens.size() < 2:
			continue
		var command := tokens[0].to_upper()
		var value := tokens[1]
		match command:
			"WIDTH":
				m_Config.width = int(value)
			"HEIGHT":
				m_Config.height = int(value)
			"BPP":
				m_Config.bpp = int(value)
			"FREQUENCY":
				m_Config.frequency = int(value)
			"SOFTWARE_CURSOR":
				m_Config.is_software_cursor = int(value) != 0
			"OBJECT_CULLING":
				m_Config.is_object_culling = int(value) != 0
			"VISIBILITY":
				m_Config.iDistance = int(value)
			"MUSIC_VOLUME":
				m_Config.music_volume = _ParseLegacyLogScale(value)
			"VOICE_VOLUME":
				m_Config.voice_volume = int(value) & 0xFF
			"GAMMA":
				m_Config.gamma = int(value)
			"IS_SAVE_ID":
				m_Config.isSaveID = int(value)
			"SAVE_ID":
				# Defect: PythonSystem.cpp:531 strncpy(m_Config.SaveID, value, 20) could drop NUL.
				m_Config.SaveID = value.substr(0, 19)
			"PRE_LOADING_DELAY_TIME":
				g_iLoadingDelayTime = int(value)
			"WINDOWED":
				m_Config.bWindowed = (int(value) == 1)
			"USE_DEFAULT_IME":
				m_Config.bUseDefaultIME = (int(value) == 1)
			"SOFTWARE_TILING":
				m_Config.bSoftwareTiling = int(value) & 0xFF
			"SHADOW_LEVEL":
				m_Config.iShadowLevel = int(value)
			"DECOMPRESSED_TEXTURE":
				m_Config.bDecompressDDS = (int(value) == 1)
			"NO_SOUND_CARD":
				m_Config.bNoSoundCard = (int(value) == 1)
			"VIEW_CHAT":
				m_Config.bViewChat = (int(value) == 1)
			"ALWAYS_VIEW_NAME":
				m_Config.bAlwaysShowName = (int(value) == 1)
			"SHOW_DAMAGE":
				m_Config.bShowDamage = (int(value) == 1)
			"SHOW_SALESTEXT":
				m_Config.bShowSalesText = (int(value) == 1)
			"FIELD_OF_VIEW":
				# Defect: PythonSystem.cpp:558 used atoi(value) even though SaveConfig writes %.1f.
				m_Config.iFOVLevel = float(value)
			"EFFECT_LEVEL":
				m_Config.iEffectLevel = int(value)
			"DROP_ITEM_LEVEL":
				m_Config.iDropItemLevel = int(value)
			"NPC_NAME_STATUS":
				m_Config.bNpcNameStatus = (int(value) == 1)
			"SHOW_MOBAIFLAG":
				m_Config.bShowMobAIFlag = (int(value) == 1)
			"SHOW_MOBLEVEL":
				m_Config.bShowMobLevel = (int(value) == 1)
			"AMBIANCE_MODE":
				m_Config.iAmbianceMode = int(value)
			"STONE_SCALE":
				m_Config.fStoneScale = _ParseLegacyLogScale(value)
			"BOSS_SCALE":
				m_Config.fBossScale = _ParseLegacyLogScale(value)
			"PRIVATE_SHOP_VIEW_DISTANCE":
				m_Config.fPrivateShopViewDistance = float(value)

	if m_Config.bWindowed and DisplayServer.get_name() != "headless":
		var scr := DisplayServer.window_get_current_screen()
		var usable := DisplayServer.screen_get_usable_rect(scr)
		if usable.size.x > 0 and m_Config.width >= usable.size.x:
			m_Config.width = usable.size.x
		if usable.size.y > 0 and m_Config.height >= usable.size.y:
			var difference := (m_Config.height - usable.size.y) + 7
			m_Config.height = m_Config.height - difference

	m_OldConfig = m_Config.Duplicate()
	return true


# PythonSystem.cpp:650 CPythonSystem::SaveConfig
func SaveConfig() -> bool:
	if m_strConfigPath.is_empty():
		return false
	var dir_path := m_strConfigPath.get_base_dir()
	if not dir_path.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))
	var f := FileAccess.open(m_strConfigPath, FileAccess.WRITE)
	if f == null:
		return false

	var lines: PackedStringArray = [
		"WIDTH\t\t\t\t\t\t%d" % m_Config.width,
		"HEIGHT\t\t\t\t\t\t%d" % m_Config.height,
		"BPP\t\t\t\t\t\t%d" % m_Config.bpp,
		"FREQUENCY\t\t\t\t\t%d" % m_Config.frequency,
		"SOFTWARE_CURSOR\t\t\t%d" % (1 if m_Config.is_software_cursor else 0),
		"OBJECT_CULLING\t\t\t\t%d" % (1 if m_Config.is_object_culling else 0),
		"VISIBILITY\t\t\t\t\t%d" % m_Config.iDistance,
		"MUSIC_VOLUME\t\t\t\t%.3f" % m_Config.music_volume,
		"VOICE_VOLUME\t\t\t\t%d" % m_Config.voice_volume,
		"GAMMA\t\t\t\t\t\t%d" % m_Config.gamma,
		"IS_SAVE_ID\t\t\t\t\t%d" % m_Config.isSaveID,
		"SAVE_ID\t\t\t\t\t%s" % m_Config.SaveID,
		"PRE_LOADING_DELAY_TIME\t\t%d" % g_iLoadingDelayTime,
		"DECOMPRESSED_TEXTURE\t\t%d" % (1 if m_Config.bDecompressDDS else 0),
	]
	if m_Config.bWindowed:
		lines.append("WINDOWED\t\t\t\t1")
	if not m_Config.bViewChat:
		lines.append("VIEW_CHAT\t\t\t\t0")
	if m_Config.bAlwaysShowName != DEFAULT_VALUE_ALWAYS_SHOW_NAME:
		lines.append("ALWAYS_VIEW_NAME\t\t%d" % (1 if m_Config.bAlwaysShowName else 0))
	if not m_Config.bShowDamage:
		lines.append("SHOW_DAMAGE\t\t0")
	if not m_Config.bShowSalesText:
		lines.append("SHOW_SALESTEXT\t\t0")
	if not m_Config.bShowMobAIFlag:
		lines.append("SHOW_MOBAIFLAG\t\t0")
	if not m_Config.bShowMobLevel:
		lines.append("SHOW_MOBLEVEL\t\t0")
	lines.append("USE_DEFAULT_IME\t\t%d" % (1 if m_Config.bUseDefaultIME else 0))
	lines.append("SOFTWARE_TILING\t\t%d" % m_Config.bSoftwareTiling)
	lines.append("SHADOW_LEVEL\t\t\t%d" % m_Config.iShadowLevel)
	lines.append("FIELD_OF_VIEW %.1f" % m_Config.iFOVLevel)
	lines.append("STONE_SCALE\t\t\t\t%.3f" % m_Config.fStoneScale)
	lines.append("BOSS_SCALE\t\t\t\t%.3f" % m_Config.fBossScale)
	lines.append("EFFECT_LEVEL\t\t\t\t%d" % m_Config.iEffectLevel)
	lines.append("DROP_ITEM_LEVEL\t\t\t%d" % m_Config.iDropItemLevel)
	lines.append("NPC_NAME_STATUS\t\t\t%d" % (1 if m_Config.bNpcNameStatus else 0))
	lines.append("PRIVATE_SHOP_VIEW_DISTANCE\t\t\t%.3f" % m_Config.fPrivateShopViewDistance)
	lines.append("AMBIANCE_MODE\t\t\t\t%d" % m_Config.iAmbianceMode)
	lines.append("")

	f.store_string("\n".join(lines) + "\n")
	f.close()
	return true


# PythonSystem.cpp:731 CPythonSystem::LoadInterfaceStatus
func LoadInterfaceStatus() -> bool:
	if m_strInterfaceConfigPath.is_empty() or not FileAccess.file_exists(m_strInterfaceConfigPath):
		return false
	var raw := FileAccess.get_file_as_bytes(m_strInterfaceConfigPath)
	var needed := WINDOW_MAX_NUM * 5 * 4
	if raw.size() < needed:
		return false
	for i in WINDOW_MAX_NUM:
		var base := i * 20
		var st: SWindowStatus = m_WindowStatus[i]
		st.isVisible = raw.decode_s32(base)
		st.isMinimized = raw.decode_s32(base + 4)
		st.ixPosition = raw.decode_s32(base + 8)
		st.iyPosition = raw.decode_s32(base + 12)
		st.iHeight = raw.decode_s32(base + 16)
	return true


# PythonSystem.cpp:744 CPythonSystem::SaveInterfaceStatus
func SaveInterfaceStatus() -> void:
	if m_poInterfaceHandler == null or m_poInterfaceHandler.get_ref() == null:
		return
	CWindow.CallHandler(m_poInterfaceHandler, "OnSaveInterfaceStatus", [])
	if m_strInterfaceConfigPath.is_empty():
		return
	var dir_path := m_strInterfaceConfigPath.get_base_dir()
	if not dir_path.is_empty():
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir_path))
	var f := FileAccess.open(m_strInterfaceConfigPath, FileAccess.WRITE)
	if f == null:
		push_error("Cannot open interface.cfg")
		return
	var buf := PackedByteArray()
	buf.resize(WINDOW_MAX_NUM * 20)
	for i in WINDOW_MAX_NUM:
		var base := i * 20
		var st: SWindowStatus = m_WindowStatus[i]
		buf.encode_s32(base, st.isVisible)
		buf.encode_s32(base + 4, st.isMinimized)
		buf.encode_s32(base + 8, st.ixPosition)
		buf.encode_s32(base + 12, st.iyPosition)
		buf.encode_s32(base + 16, st.iHeight)
	f.store_buffer(buf)
	f.close()


# PythonSystem.cpp:765 CPythonSystem::isInterfaceConfig
func isInterfaceConfig() -> bool:
	return m_isInterfaceConfig


# PythonSystem.cpp:770 CPythonSystem::GetWindowStatusReference
func GetWindowStatusReference(iIndex: int) -> SWindowStatus:
	# Defect: PythonSystem.cpp:770 indexed m_WindowStatus[iIndex] without bounds checking.
	if iIndex < 0 or iIndex >= WINDOW_MAX_NUM:
		return SWindowStatus.new()
	return m_WindowStatus[iIndex]


# PythonSystem.cpp:775 CPythonSystem::ApplyConfig
func ApplyConfig() -> void:
	if m_OldConfig.gamma != m_Config.gamma:
		var val := 1.0
		match m_Config.gamma:
			0: val = 0.4
			1: val = 0.7
			2: val = 1.0
			3: val = 1.2
			4: val = 1.4
		CPythonGraphic.Instance().SetGamma(val)

	if m_OldConfig.is_software_cursor != m_Config.is_software_cursor:
		var rkApp := CPythonApplication.Instance()
		if rkApp != null:
			if m_Config.is_software_cursor:
				rkApp.SetCursorMode(CPythonApplication.CURSOR_MODE_SOFTWARE)
			else:
				rkApp.SetCursorMode(CPythonApplication.CURSOR_MODE_HARDWARE)

	m_OldConfig = m_Config.Duplicate()
	ChangeSystem()


# PythonSystem.cpp:806 CPythonSystem::ChangeSystem
func ChangeSystem() -> void:
	snd.SetMusicVolume(m_Config.music_volume)
	snd.SetSoundVolume(m_Config.voice_volume)


# PythonSystem.cpp:835 CPythonSystem::Clear
func Clear() -> void:
	SetInterfaceHandler(null)
