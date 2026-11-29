## Port of the "systemSetting" module (source/UserInterface/PythonSystemModule.cpp). Functions are ported by the ports that need them.
class_name systemSetting
extends systemSetting_constants


# The CPythonSystem configuration (PythonSystem.cpp) is kept by the GameSettings autoload, which
# reads metin2.cfg; it is looked up at run time, as snd.PlaySound looks it up, because a
# `--script` run compiles scripts before the autoloads exist. Without it the defaults of
# PythonSystem.cpp's SetDefaultConfig hold (music 1.0, sound grade 5).
static func _Settings() -> Object:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("GameSettings")


# PythonSystemModule.cpp:131 systemGetMusicVolume -> CPythonSystem::GetMusicVolume
# (PythonSystem.cpp:211, m_Config.music_volume)
static func GetMusicVolume() -> float:
	var settings := _Settings()
	if settings == null:
		return 1.0
	return float(settings.get("music_volume"))


# PythonSystemModule.cpp:136 systemGetSoundVolume -> CPythonSystem::GetSoundVolume
# (PythonSystem.cpp:216, m_Config.voice_volume, the grade 0..5 SetSoundVolumef writes as
# int(5 * ratio), PythonSystem.cpp:228)
static func GetSoundVolume() -> int:
	var settings := _Settings()
	if settings == null:
		return 5
	return int(5 * float(settings.get("sound_volume")))
