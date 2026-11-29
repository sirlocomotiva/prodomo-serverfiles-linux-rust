## Port of the "systemSetting" module (source/UserInterface/PythonSystemModule.cpp).
## All 55 release-build functions + 10 constants (inherited from systemSetting_constants).
class_name systemSetting
extends systemSetting_constants


# PythonSystemModule.cpp:4 systemGetWidth
static func GetWidth() -> int:
	return CPythonSystem.Instance().GetWidth()


# PythonSystemModule.cpp:9 systemGetHeight
static func GetHeight() -> int:
	return CPythonSystem.Instance().GetHeight()


# PythonSystemModule.cpp:14 systemSetInterfaceHandler
static func SetInterfaceHandler(poHandler: Variant) -> void:
	CPythonSystem.Instance().SetInterfaceHandler(poHandler)


# PythonSystemModule.cpp:24 systemDestroyInterfaceHandler
static func DestroyInterfaceHandler() -> void:
	CPythonSystem.Instance().DestroyInterfaceHandler()


# PythonSystemModule.cpp:30 systemReserveResource
static func ReserveResource() -> void:
	# CResourceManager::Instance().PushBackgroundLoadingSet(empty set) — empty set is a no-op.
	pass


# PythonSystemModule.cpp:37 systemisInterfaceConfig
static func isInterfaceConfig() -> int:
	return 1 if CPythonSystem.Instance().isInterfaceConfig() else 0


# PythonSystemModule.cpp:43 systemSaveWindowStatus
static func SaveWindowStatus(iIndex: int, iVisible: int, iMinimized: int, ix: int, iy: int, iHeight: int) -> void:
	CPythonSystem.Instance().SaveWindowStatus(iIndex, iVisible, iMinimized, ix, iy, iHeight)


# PythonSystemModule.cpp:73 systemGetWindowStatus
static func GetWindowStatus(iIndex: int) -> Array:
	var st: CPythonSystem.SWindowStatus = CPythonSystem.Instance().GetWindowStatusReference(iIndex)
	return [st.isVisible, st.isMinimized, st.ixPosition, st.iyPosition, st.iHeight]


# PythonSystemModule.cpp:87 systemGetConfig
static func GetConfig() -> Array:
	var sys := CPythonSystem.Instance()
	var tmp: CPythonSystem.SConfig = sys.GetConfig()
	var iRes := sys.GetResolutionIndex(tmp.width, tmp.height, tmp.bpp)
	var iFrequency := sys.GetFrequencyIndex(iRes, tmp.frequency)
	# Defect: PythonSystemModule.cpp:94 passed float tmp->music_volume for Py_BuildValue format
	# "i" (UB in C variadics); here we return int(tmp.music_volume) cleanly.
	return [
		iRes,
		iFrequency,
		1 if tmp.is_software_cursor else 0,
		1 if tmp.is_object_culling else 0,
		int(tmp.music_volume),
		tmp.voice_volume,
		tmp.gamma,
		tmp.iDistance,
	]


# PythonSystemModule.cpp:104 systemSetSaveID
static func SetSaveID(iValue: int, szSaveID: String) -> void:
	CPythonSystem.Instance().SetSaveID(iValue, szSaveID)


# PythonSystemModule.cpp:118 systemisSaveID
static func isSaveID() -> int:
	return CPythonSystem.Instance().IsSaveID()


# PythonSystemModule.cpp:124 systemGetSaveID
static func GetSaveID() -> String:
	return CPythonSystem.Instance().GetSaveID()


# PythonSystemModule.cpp:131 systemGetMusicVolume
static func GetMusicVolume() -> float:
	return CPythonSystem.Instance().GetMusicVolume()


# PythonSystemModule.cpp:136 systemGetSoundVolume
static func GetSoundVolume() -> int:
	return CPythonSystem.Instance().GetSoundVolume()


# PythonSystemModule.cpp:141 systemSetMusicVolume
static func SetMusicVolume(fVolume: float) -> void:
	CPythonSystem.Instance().SetMusicVolume(fVolume)


# PythonSystemModule.cpp:152 systemSetFOVLevel (ENABLE_FOV_OPTION)
static func SetFOVLevel(fFOV: float) -> void:
	CPythonSystem.Instance().SetFOVLevel(fFOV)


# PythonSystemModule.cpp:160 systemGetFOVLevel (ENABLE_FOV_OPTION)
static func GetFOVLevel() -> float:
	return CPythonSystem.Instance().GetFOVLevel()


# PythonSystemModule.cpp:166 systemSetSoundVolumef
static func SetSoundVolumef(fVolume: float) -> void:
	CPythonSystem.Instance().SetSoundVolumef(fVolume)


# PythonSystemModule.cpp:176 systemIsSoftwareCursor
static func IsSoftwareCursor() -> int:
	return 1 if CPythonSystem.Instance().IsSoftwareCursor() else 0


# PythonSystemModule.cpp:181 systemSetViewChatFlag
static func SetViewChatFlag(iFlag: int) -> void:
	CPythonSystem.Instance().SetViewChatFlag(iFlag)


# PythonSystemModule.cpp:192 systemIsViewChat
static func IsViewChat() -> int:
	return 1 if CPythonSystem.Instance().IsViewChat() else 0


# PythonSystemModule.cpp:197 systemSetAlwaysShowNameFlag
static func SetAlwaysShowNameFlag(iFlag: int) -> void:
	CPythonSystem.Instance().SetAlwaysShowNameFlag(iFlag)


# PythonSystemModule.cpp:208 systemSetShowDamageFlag
static func SetShowDamageFlag(iFlag: int) -> void:
	CPythonSystem.Instance().SetShowDamageFlag(iFlag)


# PythonSystemModule.cpp:219 systemSetShowSalesTextFlag
static func SetShowSalesTextFlag(iFlag: int) -> void:
	CPythonSystem.Instance().SetShowSalesTextFlag(iFlag)


# PythonSystemModule.cpp:235 systemIsShowMobAIFlag (WJ_SHOW_MOB_INFO && ENABLE_SHOW_MOBAIFLAG)
static func IsShowMobAIFlag() -> int:
	return 1 if CPythonSystem.Instance().IsShowMobAIFlag() else 0


# PythonSystemModule.cpp:239 systemSetShowMobAIFlag (WJ_SHOW_MOB_INFO && ENABLE_SHOW_MOBAIFLAG)
static func SetShowMobAIFlag(iFlag: int) -> void:
	CPythonSystem.Instance().SetShowMobAIFlagFlag(iFlag)
	var chr_mgr := CPythonCharacterManager.Instance()
	for pkInst: Variant in chr_mgr.m_kAliveInstMap.values():
		if pkInst != null and pkInst.has_method("IsEnemy") and pkInst.call("IsEnemy"):
			if pkInst.has_method("MobInfoAiFlagRefresh"):
				pkInst.call("MobInfoAiFlagRefresh")


# PythonSystemModule.cpp:259 systemIsShowMobLevel (WJ_SHOW_MOB_INFO && ENABLE_SHOW_MOBLEVEL)
static func IsShowMobLevel() -> int:
	return 1 if CPythonSystem.Instance().IsShowMobLevel() else 0


# PythonSystemModule.cpp:263 systemSetShowMobLevel (WJ_SHOW_MOB_INFO && ENABLE_SHOW_MOBLEVEL)
static func SetShowMobLevel(iFlag: int) -> void:
	CPythonSystem.Instance().SetShowMobLevelFlag(iFlag)
	var chr_mgr := CPythonCharacterManager.Instance()
	for pkInst: Variant in chr_mgr.m_kAliveInstMap.values():
		if pkInst != null and pkInst.has_method("IsEnemy") and pkInst.call("IsEnemy"):
			if pkInst.has_method("MobInfoLevelRefresh"):
				pkInst.call("MobInfoLevelRefresh")


# PythonSystemModule.cpp:284 systemIsAlwaysShowName
static func IsAlwaysShowName() -> int:
	return 1 if CPythonSystem.Instance().IsAlwaysShowName() else 0


# PythonSystemModule.cpp:289 systemIsShowDamage
static func IsShowDamage() -> int:
	return 1 if CPythonSystem.Instance().IsShowDamage() else 0


# PythonSystemModule.cpp:294 systemIsShowSalesText
static func IsShowSalesText() -> int:
	return 1 if CPythonSystem.Instance().IsShowSalesText() else 0


# PythonSystemModule.cpp:299 systemSetConfig
static func SetConfig(res_index: int, frequency_index: int, software_cursor: int, _shadow: int,
		object_culling: int, music_volume: int, voice_volume: int, gamma: int, distance: int) -> void:
	# Quirk: PythonSystemModule.cpp:324 parses `shadow` but never assigns it to `tmp`.
	var sys := CPythonSystem.Instance()
	var res := sys.GetResolution(res_index)
	if not bool(res[0]):
		return
	var freq := sys.GetFrequency(res_index, frequency_index)
	if not bool(freq[0]):
		return
	var tmp: CPythonSystem.SConfig = sys.GetConfig().Duplicate()
	tmp.width = int(res[1])
	tmp.height = int(res[2])
	tmp.bpp = int(res[3])
	tmp.frequency = int(freq[1])
	tmp.is_software_cursor = software_cursor != 0
	tmp.is_object_culling = object_culling != 0
	tmp.music_volume = float(((music_volume + 128) & 0xFF) - 128)
	tmp.voice_volume = voice_volume & 0xFF
	tmp.gamma = gamma
	tmp.iDistance = distance
	sys.SetConfig(tmp)


# PythonSystemModule.cpp:367 systemApplyConfig
static func ApplyConfig() -> void:
	CPythonSystem.Instance().ApplyConfig()


# PythonSystemModule.cpp:373 systemSaveConfig
static func SaveConfig() -> int:
	return 1 if CPythonSystem.Instance().SaveConfig() else 0


# PythonSystemModule.cpp:379 systemGetResolutionCount
static func GetResolutionCount() -> int:
	return CPythonSystem.Instance().GetResolutionCount()


# PythonSystemModule.cpp:384 systemGetFrequencyCount
static func GetFrequencyCount(index: int) -> int:
	return CPythonSystem.Instance().GetFrequencyCount(index)


# PythonSystemModule.cpp:394 systemGetResolution
static func GetResolution(index: int) -> Array:
	var res := CPythonSystem.Instance().GetResolution(index)
	return [int(res[1]), int(res[2]), int(res[3])]


# PythonSystemModule.cpp:406 systemGetCurrentResolution
static func GetCurrentResolution() -> Array:
	var tmp: CPythonSystem.SConfig = CPythonSystem.Instance().GetConfig()
	return [tmp.width, tmp.height, tmp.bpp]


# PythonSystemModule.cpp:412 systemGetFrequency
static func GetFrequency(index: int, frequency_index: int) -> int:
	var res := CPythonSystem.Instance().GetFrequency(index, frequency_index)
	return int(res[1])


# PythonSystemModule.cpp:427 systemGetShadowLevel
static func GetShadowLevel() -> int:
	return CPythonSystem.Instance().GetShadowLevel()


# PythonSystemModule.cpp:432 systemSetShadowLevel
static func SetShadowLevel(level: int) -> void:
	# Quirk: PythonSystemModule.cpp:439 guards `if (level > 0)`, ignoring 0.
	if level > 0:
		CPythonSystem.Instance().SetShadowLevel(level)


# PythonSystemModule.cpp:447 systemGetEffectLevel (ENABLE_GRAPHIC_ON_OFF)
static func GetEffectLevel() -> int:
	return CPythonSystem.Instance().GetEffectLevel()


# PythonSystemModule.cpp:452 systemSetEffectLevel (ENABLE_GRAPHIC_ON_OFF)
static func SetEffectLevel(level: int) -> void:
	if level >= 0:
		CPythonSystem.Instance().SetEffectLevel(level)


# PythonSystemModule.cpp:466 systemGetDropItemLevel (ENABLE_GRAPHIC_ON_OFF)
static func GetDropItemLevel() -> int:
	return CPythonSystem.Instance().GetDropItemLevel()


# PythonSystemModule.cpp:471 systemSetDropItemLevel (ENABLE_GRAPHIC_ON_OFF)
static func SetDropItemLevel(level: int) -> void:
	if level >= 0:
		CPythonSystem.Instance().SetDropItemLevel(level)


# PythonSystemModule.cpp:485 systemSetNpcNameStatusFlag (ENABLE_GRAPHIC_ON_OFF)
static func SetNpcNameStatusFlag(iFlag: int) -> void:
	CPythonSystem.Instance().SetNpcNameStatusFlag(iFlag)


# PythonSystemModule.cpp:494 systemIsNpcNameStatus (ENABLE_GRAPHIC_ON_OFF)
static func IsNpcNameStatus() -> int:
	return 1 if CPythonSystem.Instance().IsNpcNameStatus() else 0


# PythonSystemModule.cpp:504 systemGetScaleStone (RENEW_SCALE)
static func GetStoneScale() -> float:
	return CPythonSystem.Instance().GetStoneScale()


# PythonSystemModule.cpp:509 systemSetScaleStone (RENEW_SCALE)
static func SetStoneScale(fScale: float) -> void:
	CPythonSystem.Instance().SetStoneScale(fScale)


# PythonSystemModule.cpp:518 systemGetScaleBoss (RENEW_SCALE)
static func GetBossScale() -> float:
	return CPythonSystem.Instance().GetBossScale()


# PythonSystemModule.cpp:523 systemSetScaleBoss (RENEW_SCALE)
static func SetBossScale(fScale: float) -> void:
	CPythonSystem.Instance().SetBossScale(fScale)


# PythonSystemModule.cpp:534 systemGetAmbianceMode
static func GetAmbianceMode() -> int:
	return CPythonSystem.Instance().GetAmbianceMode()


# PythonSystemModule.cpp:539 systemSetAmbianceMode
static func SetAmbianceMode(iFlag: int) -> void:
	CPythonSystem.Instance().SetAmbianceMode(iFlag)


# PythonSystemModule.cpp:551 systemGetPrivateShopViewDistance (ENABLE_PREMIUM_PRIVATE_SHOP)
static func GetPrivateShopViewDistance() -> float:
	return CPythonSystem.Instance().GetPrivateShopViewDistance()


# PythonSystemModule.cpp:556 systemSetPrivateShopViewDistance (ENABLE_PREMIUM_PRIVATE_SHOP)
static func SetPrivateShopViewDistance(fDistance: float) -> void:
	CPythonSystem.Instance().SetPrivateShopViewDistance(fDistance)
