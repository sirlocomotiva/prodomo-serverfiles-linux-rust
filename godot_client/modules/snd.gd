## Port of the "snd" module (source/UserInterface/PythonSoundManagerModule.cpp).
class_name snd
extends snd_constants

static var _music_volume: float = 0.7
static var _sound_volume_ratio: float = 0.8
static var _sound_volume_grade: int = 4
static var _sound_scale: float = 200.0
static var _ambience_sound_scale: float = 1.0
static var _current_music: String = ""
static var _music_fade_limit: Dictionary = {} # music_key -> float
static var _last_played_2d: String = ""
static var _last_played_3d: Dictionary = {}


static func _Autoload(node_name: String) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null(node_name)


## The path SoundMgr keys a music stream by (sound_mgr.gd fade_in_music).
static func _MusicKey(szFileName: String) -> String:
	var norm := szFileName.replace("\\", "/").to_lower()
	if not norm.begins_with("bgm/") and not norm.contains("/"):
		norm = "bgm/" + norm
	return norm


# PythonSoundManagerModule.cpp:4 sndPlaySound -> CSoundManager::PlaySound2D
static func PlaySound(szFileName: String) -> void:
	_last_played_2d = szFileName
	var settings := _Autoload("GameSettings")
	var sound_mgr := _Autoload("SoundMgr")
	if settings != null and float(settings.get("sound_volume")) == 0.0:
		return
	if settings == null and _sound_volume_ratio <= 0.0:
		return
	if sound_mgr != null:
		sound_mgr.call("play_sound_2d", szFileName)


# PythonSoundManagerModule.cpp:15 sndPlaySound3D -> CSoundManager::PlaySound3D
static func PlaySound3D(fx: float, fy: float, fz: float, szFileName: String) -> void:
	_last_played_3d = {
		"x": fx,
		"y": fy,
		"z": fz,
		"file": szFileName,
	}
	var settings := _Autoload("GameSettings")
	if settings != null and float(settings.get("sound_volume")) == 0.0:
		return
	if settings == null and _sound_volume_ratio <= 0.0:
		return
	var sound_mgr := _Autoload("SoundMgr")
	if sound_mgr != null:
		# Metin2 (x, y, z) cm -> Godot (x, z, -y) meters
		var world_pos := Vector3(fx * 0.01, fz * 0.01, -fy * 0.01)
		sound_mgr.call("play_sound_3d", szFileName, world_pos)


# PythonSoundManagerModule.cpp:35 sndPlayMusic -> CSoundManager::PlayMusic
static func PlayMusic(szFileName: String) -> void:
	var key := _MusicKey(szFileName)
	_current_music = key
	_music_fade_limit.erase(key)
	var sound_mgr := _Autoload("SoundMgr")
	if sound_mgr != null:
		sound_mgr.call("fade_in_music", szFileName, 1.0, 100.0)


# PythonSoundManagerModule.cpp:46 sndFadeInMusic -> CSoundManager::FadeInMusic
static func FadeInMusic(szFileName: String) -> void:
	var key := _MusicKey(szFileName)
	_current_music = key
	_music_fade_limit.erase(key)
	var sound_mgr := _Autoload("SoundMgr")
	if sound_mgr != null:
		sound_mgr.call("fade_in_music", szFileName)


# PythonSoundManagerModule.cpp:57 sndFadeOutMusic -> CSoundManager::FadeOutMusic
static func FadeOutMusic(szFileName: String) -> void:
	var key := _MusicKey(szFileName)
	var sound_mgr := _Autoload("SoundMgr")
	if sound_mgr != null:
		var bgm_key := _MusicKey(String(sound_mgr.get("_current_bgm_path")))
		if _current_music != key and bgm_key != key:
			print("FadeOutMusic: %s - ERROR NOT EXIST" % szFileName)
			return
		sound_mgr.call("fade_out_all_music")
		_current_music = ""
		_music_fade_limit.erase(key)
		return
	if _current_music != key:
		print("FadeOutMusic: %s - ERROR NOT EXIST" % szFileName)
		return
	_current_music = ""
	_music_fade_limit.erase(key)


# PythonSoundManagerModule.cpp:68 sndFadeOutAllMusic -> CSoundManager::FadeOutAllMusic
static func FadeOutAllMusic() -> void:
	_current_music = ""
	_music_fade_limit.clear()
	var sound_mgr := _Autoload("SoundMgr")
	if sound_mgr != null:
		sound_mgr.call("fade_out_all_music")


# PythonSoundManagerModule.cpp:75 sndFadeLimitOutMusic -> CSoundManager::FadeLimitOutMusic
static func FadeLimitOutMusic(szFileName: String, fLimitVolume: float) -> void:
	var key := _MusicKey(szFileName)
	var clamped := clampf(fLimitVolume, 0.0, 1.0)
	var sound_mgr := _Autoload("SoundMgr")
	if sound_mgr != null:
		var bgm_key := _MusicKey(String(sound_mgr.get("_current_bgm_path")))
		if _current_music != key and bgm_key != key:
			print("FadeOutMusic: %s - ERROR NOT EXIST" % szFileName)
			return
		_music_fade_limit[key] = clamped
		return
	if _current_music != key:
		print("FadeOutMusic: %s - ERROR NOT EXIST" % szFileName)
		return
	_music_fade_limit[key] = clamped


# PythonSoundManagerModule.cpp:90 sndStopAllSound -> CSoundManager::StopAllSound3D
static func StopAllSound() -> void:
	var sound_mgr := _Autoload("SoundMgr")
	if sound_mgr != null:
		var pool: Variant = sound_mgr.get("_sfx_3d_pool")
		if pool is Array:
			for p3 in pool:
				if p3 is Node and is_instance_valid(p3) and p3.has_method("stop"):
					p3.call("stop")


# PythonSoundManagerModule.cpp:97 sndSetMusicVolume (exported as both SetMusicVolume & SetMusicVolumef)
static func SetMusicVolumef(fVolume: float) -> void:
	SetMusicVolume(fVolume)


# PythonSoundManagerModule.cpp:97 sndSetMusicVolume -> CSoundManager::SetMusicVolume
static func SetMusicVolume(fVolume: float) -> void:
	_music_volume = clampf(fVolume, 0.0, 1.0)
	var settings := _Autoload("GameSettings")
	if settings != null:
		settings.set("music_volume", _music_volume)


# PythonSoundManagerModule.cpp:108 sndSetSoundVolumef -> CSoundManager::SetSoundVolumeRatio
static func SetSoundVolumef(fVolume: float) -> void:
	_sound_volume_ratio = clampf(fVolume, 0.0, 1.0)
	_sound_volume_grade = clampi(int(round(_sound_volume_ratio * 5.0)), 0, 5)
	var settings := _Autoload("GameSettings")
	if settings != null:
		settings.set("sound_volume", _sound_volume_ratio)


# PythonSoundManagerModule.cpp:120 sndSetSoundVolume -> CSoundManager::SetSoundVolumeGrade
static func SetSoundVolume(iVolume: int) -> void:
	_sound_volume_grade = clampi(iVolume, 0, 5)
	_sound_volume_ratio = clampf(float(_sound_volume_grade) / 5.0, 0.0, 1.0)
	var settings := _Autoload("GameSettings")
	if settings != null:
		settings.set("sound_volume", _sound_volume_ratio)


# PythonSoundManagerModule.cpp:131 sndSetSoundScale -> CSoundManager::SetSoundScale
static func SetSoundScale(fScale: float) -> void:
	_sound_scale = fScale


# PythonSoundManagerModule.cpp:142 sndSetAmbienceSoundScale -> CSoundManager::SetAmbienceSoundScale
static func SetAmbienceSoundScale(fScale: float) -> void:
	_ambience_sound_scale = fScale
