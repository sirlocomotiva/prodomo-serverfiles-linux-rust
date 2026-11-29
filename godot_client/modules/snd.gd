## Port of the "snd" module (source/UserInterface/PythonSoundManagerModule.cpp). Functions are ported by the ports that need them.
class_name snd
extends snd_constants

## PythonSoundManagerModule.cpp:4 sndPlaySound -> CSoundManager::PlaySound2D
## (MilesLib/SoundManager.cpp:322): nothing plays at a sound volume of 0; otherwise the file
## plays once at the sound volume, which SoundMgr.play_sound_2d applies.
## The GameSettings and SoundMgr autoloads are looked up at run time: a `--script` run compiles
## scripts before the autoloads exist. Without them (a headless test) nothing plays.
static func PlaySound(szFileName: String) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return
	var settings := tree.root.get_node_or_null("GameSettings")
	var sound_mgr := tree.root.get_node_or_null("SoundMgr")
	if settings == null or sound_mgr == null:
		return
	if float(settings.get("sound_volume")) == 0.0:
		return
	sound_mgr.call("play_sound_2d", szFileName)


# --- The intro port (G3): the music functions the intro windows call. --------------------------
# CSoundManager (MilesLib/SoundManager.cpp) is not ported yet; as PlaySound does, these hand the
# work to the SoundMgr and GameSettings autoloads, looked up at run time. Without them (a
# headless test) nothing plays.

static func _Autoload(name: String) -> Node:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null(name)


## The path SoundMgr keys a music stream by (sound_mgr.gd fade_in_music).
static func _MusicKey(szFileName: String) -> String:
	var norm := szFileName.replace("\\", "/").to_lower()
	if not norm.begins_with("bgm/") and not norm.contains("/"):
		norm = "bgm/" + norm
	return norm


# PythonSoundManagerModule.cpp:97 sndSetMusicVolume -> CSoundManager::SetMusicVolume
# (SoundManager.cpp:281): the volume every music stream plays at, which SoundMgr reads from
# GameSettings.music_volume each frame.
static func SetMusicVolume(fVolume: float) -> void:
	var settings := _Autoload("GameSettings")
	if settings != null:
		settings.set("music_volume", fVolume)


# PythonSoundManagerModule.cpp:120 sndSetSoundVolume -> CSoundManager::SetSoundVolumeGrade
# (SoundManager.cpp:263): a grade 0..5, kept as the ratio grade / 5 that PlaySound reads.
static func SetSoundVolume(iVolume: int) -> void:
	var settings := _Autoload("GameSettings")
	if settings != null:
		settings.set("sound_volume", clampf(iVolume / 5.0, 0.0, 1.0))


# PythonSoundManagerModule.cpp:46 sndFadeInMusic -> CSoundManager::FadeInMusic
# (SoundManager.cpp:456): a stream already playing the file fades in again; otherwise every
# other stream fades out and the file starts.
static func FadeInMusic(szFileName: String) -> void:
	var sound_mgr := _Autoload("SoundMgr")
	if sound_mgr != null:
		sound_mgr.call("fade_in_music", szFileName)


# PythonSoundManagerModule.cpp:57 sndFadeOutMusic -> CSoundManager::FadeOutMusic
# (SoundManager.cpp:514): only the stream playing that file fades out; none is an error trace.
static func FadeOutMusic(szFileName: String) -> void:
	var sound_mgr := _Autoload("SoundMgr")
	if sound_mgr == null:
		return
	if String(sound_mgr.get("_current_bgm_path")) != _MusicKey(szFileName):
		print("FadeOutMusic: %s - ERROR NOT EXIST" % szFileName)
		return
	sound_mgr.call("fade_out_all_music")


# PythonSoundManagerModule.cpp:75 sndFadeLimitOutMusic -> CSoundManager::FadeLimitOutMusic
# (SoundManager.cpp:489): the stream playing the file fades down to fLimitVolume and keeps
# playing. SoundMgr has no limited fade; the stream keeps its volume until the audio port
# (CSoundManager) provides one. A file not playing is the original's error trace.
static func FadeLimitOutMusic(szFileName: String, _fLimitVolume: float) -> void:
	var sound_mgr := _Autoload("SoundMgr")
	if sound_mgr == null:
		return
	if String(sound_mgr.get("_current_bgm_path")) != _MusicKey(szFileName):
		print("FadeOutMusic: %s - ERROR NOT EXIST" % szFileName)
