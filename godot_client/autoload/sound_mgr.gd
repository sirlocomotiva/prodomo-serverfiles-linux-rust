extends Node
## Autoload SoundMgr: Port of MilesLib (CSoundManager, CSoundManagerStream, CSoundManager2D,
## CSoundManager3D, CSoundData). Handles 3-slot crossfading BGM, 2D UI SFX pool, 32-slot 3D
## positional SFX pool with 50m culling & 0.3s deduplication, and .mss sound scripts.
const _TFL = preload("res://scripts/graphics/text_file_loader.gd")

const MAX_BGM_SLOTS := 3
const MAX_2D_SLOTS := 8
const MAX_3D_SLOTS := 32
const SOUND_3D_MAX_DIST := 50.0 # 5000 Metin2 units = 50m
const DEDUP_WINDOW_SEC := 0.3

enum BgmState { OFF, PLAY, FADE_IN, FADE_OUT }

class BgmSlot:
	var player: AudioStreamPlayer
	var state: int = BgmState.OFF
	var path: String = ""
	var cur_vol: float = 0.0
	var target_vol: float = 1.0
	var speed: float = 0.6

var _bgm_slots: Array[BgmSlot] = []
var _sfx_2d_pool: Array[AudioStreamPlayer] = []
var _sfx_2d_cursor: int = 0
var _sfx_3d_pool: Array[AudioStreamPlayer3D] = []
var _sfx_3d_cursor: int = 0
var _stream_cache: Dictionary = {} # path -> AudioStream
var _play_history: Dictionary = {} # path -> last_time_sec
var _listener_pos: Vector3 = Vector3.ZERO
var _current_bgm_path: String = ""


func _ready() -> void:
	for i in range(MAX_BGM_SLOTS):
		var slot := BgmSlot.new()
		slot.player = AudioStreamPlayer.new()
		slot.player.name = "BgmSlot_%d" % i
		add_child(slot.player)
		_bgm_slots.append(slot)

	for i in range(MAX_2D_SLOTS):
		var p := AudioStreamPlayer.new()
		p.name = "Sfx2D_%d" % i
		add_child(p)
		_sfx_2d_pool.append(p)

	for i in range(MAX_3D_SLOTS):
		var p3 := AudioStreamPlayer3D.new()
		p3.name = "Sfx3D_%d" % i
		p3.max_distance = SOUND_3D_MAX_DIST
		p3.unit_size = 6.0
		add_child(p3)
		_sfx_3d_pool.append(p3)

	if GameSettings:
		GameSettings.settings_changed.connect(_refresh_volumes)


func _process(delta: float) -> void:
	var master_bgm := _miles_vol_curve(GameSettings.music_volume if GameSettings else 0.7)
	for slot in _bgm_slots:
		match slot.state:
			BgmState.FADE_IN:
				slot.cur_vol = minf(slot.target_vol, slot.cur_vol + slot.speed * delta)
				slot.player.volume_db = _linear_to_db(slot.cur_vol * master_bgm)
				if slot.cur_vol >= slot.target_vol:
					slot.state = BgmState.PLAY
			BgmState.FADE_OUT:
				slot.cur_vol = maxf(0.0, slot.cur_vol - slot.speed * delta)
				slot.player.volume_db = _linear_to_db(slot.cur_vol * master_bgm)
				if slot.cur_vol <= 0.001:
					slot.player.stop()
					slot.state = BgmState.OFF
					slot.path = ""
			BgmState.PLAY:
				slot.player.volume_db = _linear_to_db(slot.cur_vol * master_bgm)


func _refresh_volumes() -> void:
	var master_bgm := _miles_vol_curve(GameSettings.music_volume)
	for slot in _bgm_slots:
		if slot.state != BgmState.OFF:
			slot.player.volume_db = _linear_to_db(slot.cur_vol * master_bgm)


## MilesLib logarithmic volume curve: pow(10, -1 + ratio) for ratio >= 0.1
static func _miles_vol_curve(ratio: float) -> float:
	if ratio <= 0.001:
		return 0.0
	if ratio < 0.1:
		return ratio
	return pow(10.0, -1.0 + clampf(ratio, 0.0, 1.0))


static func _linear_to_db(lin: float) -> float:
	if lin <= 0.0001:
		return -80.0
	return linear_to_db(lin)


func set_listener_position(pos: Vector3) -> void:
	_listener_pos = pos


func fade_in_music(bgm_path: String, volume_scale: float = 1.0, fade_speed: float = 0.8) -> void:
	var norm := bgm_path.replace("\\", "/").to_lower()
	if not norm.begins_with("bgm/") and not norm.contains("/"):
		norm = "bgm/" + norm
	if norm == _current_bgm_path:
		return
	fade_out_all_music(0.6)
	var stream := _load_audio_stream(norm, true)
	if stream == null:
		return
	for slot in _bgm_slots:
		if slot.state == BgmState.OFF:
			slot.path = norm
			slot.cur_vol = 0.0
			slot.target_vol = clampf(volume_scale, 0.0, 1.0)
			slot.speed = fade_speed
			slot.state = BgmState.FADE_IN
			slot.player.stream = stream
			slot.player.volume_db = -80.0
			slot.player.play()
			_current_bgm_path = norm
			return


func fade_out_all_music(fade_speed: float = 0.6) -> void:
	_current_bgm_path = ""
	for slot in _bgm_slots:
		if slot.state != BgmState.OFF:
			slot.state = BgmState.FADE_OUT
			slot.speed = fade_speed


func stop_all_music() -> void:
	_current_bgm_path = ""
	for slot in _bgm_slots:
		slot.player.stop()
		slot.state = BgmState.OFF
		slot.path = ""


func play_sound_2d(path: String, volume_scale: float = 1.0) -> void:
	var stream := _load_audio_stream(path, false)
	if stream == null:
		return
	var p := _sfx_2d_pool[_sfx_2d_cursor]
	_sfx_2d_cursor = (_sfx_2d_cursor + 1) % MAX_2D_SLOTS
	p.stream = stream
	var vol := _miles_vol_curve(GameSettings.sound_volume if GameSettings else 0.8) * volume_scale
	p.volume_db = _linear_to_db(vol)
	p.play()


func play_sound_3d(path: String, world_pos: Vector3, check_freq: bool = true, volume_scale: float = 1.0) -> void:
	if world_pos.distance_squared_to(_listener_pos) > SOUND_3D_MAX_DIST * SOUND_3D_MAX_DIST:
		return
	var norm := path.replace("\\", "/").to_lower()
	if check_freq:
		var now := Time.get_ticks_msec() * 0.001
		var prev: float = _play_history.get(norm, -999.0)
		if now - prev < DEDUP_WINDOW_SEC:
			return
		_play_history[norm] = now

	var stream := _load_audio_stream(norm, false)
	if stream == null:
		return
	var p3 := _sfx_3d_pool[_sfx_3d_cursor]
	_sfx_3d_cursor = (_sfx_3d_cursor + 1) % MAX_3D_SLOTS
	p3.stream = stream
	p3.global_position = world_pos
	var vol := _miles_vol_curve(GameSettings.sound_volume if GameSettings else 0.8) * volume_scale
	p3.volume_db = _linear_to_db(vol)
	p3.play()


## Parse & play Metin2 .mss sound script (e.g., sound/pc/warrior/skill/...)
func play_mss_script(mss_path: String, world_pos: Vector3) -> void:
	var txt := VFS.read_text(mss_path)
	if txt.is_empty():
		return
	var base_dir := mss_path.replace("\\", "/").get_base_dir()
	for raw_line in txt.split("\n"):
		var tokens: PackedStringArray = _TFL.tokenize_line(raw_line)
		if tokens.size() >= 2 and tokens[0].to_lower() == "soundfilename":
			var sf := tokens[1].replace("\\", "/")
			if not sf.begins_with("sound/") and not sf.begins_with("d:/"):
				sf = base_dir.path_join(sf)
			play_sound_3d(sf, world_pos, true)
			return


func _load_audio_stream(path: String, loop: bool) -> AudioStream:
	var norm := path.replace("\\", "/").to_lower()
	if _stream_cache.has(norm):
		return _stream_cache[norm]
	var bytes := VFS.read_bytes(norm)
	if bytes.is_empty():
		_stream_cache[norm] = null
		return null

	var ext := norm.get_extension()
	var stream: AudioStream = null
	if ext == "mp3":
		var mp3 := AudioStreamMP3.new()
		mp3.data = bytes
		mp3.loop = loop
		stream = mp3
	elif ext == "wav":
		stream = _parse_pcm_wav(bytes, loop)

	_stream_cache[norm] = stream
	return stream


func _parse_pcm_wav(bytes: PackedByteArray, loop: bool) -> AudioStreamWAV:
	if bytes.size() < 44:
		return null
	if bytes.slice(0, 4).get_string_from_ascii() != "RIFF" or bytes.slice(8, 12).get_string_from_ascii() != "WAVE":
		return null
	var channels := 1
	var sample_rate := 22050
	var bits_per_sample := 16
	var audio_format := 1
	var pcm_data := PackedByteArray()

	var off := 12
	while off + 8 <= bytes.size():
		var cid := bytes.slice(off, off + 4).get_string_from_ascii()
		var csz := bytes.decode_u32(off + 4)
		off += 8
		if off + csz > bytes.size():
			break
		if cid == "fmt " and csz >= 16:
			audio_format = bytes.decode_u16(off)
			channels = bytes.decode_u16(off + 2)
			sample_rate = bytes.decode_u32(off + 4)
			bits_per_sample = bytes.decode_u16(off + 14)
		elif cid == "data":
			pcm_data = bytes.slice(off, off + csz)
		off += csz + (csz & 1)

	if pcm_data.is_empty():
		return null

	var wav := AudioStreamWAV.new()
	wav.mix_rate = sample_rate
	wav.stereo = channels >= 2
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD if loop else AudioStreamWAV.LOOP_DISABLED
	if audio_format == 1:
		wav.format = AudioStreamWAV.FORMAT_16_BITS if bits_per_sample >= 16 else AudioStreamWAV.FORMAT_8_BITS
		if bits_per_sample == 8:
			# Metin2 8-bit WAVs are unsigned [0..255], Godot expects signed [-128..127]
			for i in range(pcm_data.size()):
				pcm_data[i] = (pcm_data[i] - 128) & 0xFF
		wav.data = pcm_data
	elif audio_format == 17:
		wav.format = AudioStreamWAV.FORMAT_IMA_ADPCM
		wav.data = pcm_data
	else:
		return null
	return wav


func _exit_tree() -> void:
	for s in _bgm_slots:
		if s.player != null and is_instance_valid(s.player):
			s.player.stop()
			s.player.stream = null
	for p2 in _sfx_2d_pool:
		if p2 != null and is_instance_valid(p2):
			p2.stop()
			p2.stream = null
	for p3 in _sfx_3d_pool:
		if p3 != null and is_instance_valid(p3):
			p3.stop()
			p3.stream = null
	_stream_cache.clear()
