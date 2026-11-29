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
var _pending_mss_sounds: Array[Dictionary] = []
var _mss_cache: Dictionary = {} # norm_path -> Array[Dictionary]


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
	tick_pending_mss_sounds(delta)


func tick_pending_mss_sounds(delta: float) -> Array[String]:
	var fired: Array[String] = []
	if _pending_mss_sounds.is_empty():
		return fired
	var i: int = _pending_mss_sounds.size() - 1
	while i >= 0:
		var entry: Dictionary = _pending_mss_sounds[i]
		var rem: float = float(entry.get("delay", 0.0)) - delta
		entry["delay"] = rem
		if rem <= 0.0:
			_pending_mss_sounds.remove_at(i)
			var sf: String = str(entry.get("path", ""))
			if not sf.is_empty():
				if bool(entry.get("is_3d", false)):
					play_sound_3d(sf, entry.get("world_pos", Vector3.ZERO) as Vector3, true)
				else:
					play_sound_2d(sf)
				fired.append(sf)
		i -= 1
	return fired


func clear_pending_mss_sounds() -> void:
	_pending_mss_sounds.clear()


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
	if _sfx_2d_pool.is_empty():
		return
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
	if _sfx_3d_pool.is_empty():
		return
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
	if p3.is_inside_tree():
		p3.global_position = world_pos
	else:
		p3.position = world_pos
	var vol := _miles_vol_curve(GameSettings.sound_volume if GameSettings else 0.8) * volume_scale
	p3.volume_db = _linear_to_db(vol)
	p3.play()


func play_3d_sfx(path: String, world_pos: Vector3, check_freq: bool = true, volume_scale: float = 1.0) -> void:
	play_sound_3d(path, world_pos, check_freq, volume_scale)


# MilesLib/Type.cpp:17 NSound::LoadSoundInformationPiece
## Parses a Metin2 .mss sound script into an Array of {time: float, path: String, file: String}.
func parse_mss_text(text: String, base_dir: String = "") -> Array:
	var result: Array = []
	var stripped: String = text.strip_edges()
	if stripped.is_empty():
		return result
	var norm_base: String = base_dir.replace("\\", "/")

	# 1) Modern JSON shim (if a converted .mss JSON is ever passed)
	if stripped.begins_with("{"):
		var jparser := JSON.new()
		if jparser.parse(stripped) == OK and jparser.data is Dictionary:
			var jdict: Dictionary = jparser.data as Dictionary
			if jdict.has("sounds") and jdict["sounds"] is Array:
				for sv in (jdict["sounds"] as Array):
					if sv is Dictionary:
						var sd: Dictionary = sv as Dictionary
						var raw_f: String = str(sd.get("file", sd.get("path", "")))
						var sf_j: String = _resolve_mss_sound_path(raw_f, norm_base)
						if not sf_j.is_empty():
							var ft_j: float = maxf(0.0, float(sd.get("time", 0.0)))
							result.append({"time": ft_j, "path": sf_j, "file": sf_j})
				return result
			if jdict.has("tree") and jdict["tree"] is Dictionary:
				var tree_d: Dictionary = jdict["tree"] as Dictionary
				var props_v: Variant = tree_d.get("props", {})
				if props_v is Dictionary:
					return _extract_mss_entries_from_props(props_v as Dictionary, norm_base)

	# 2) Standard Metin2 .mss via TextFileLoader tokenization (handles quotes, tabs/spaces, // # ; comments)
	var props: Dictionary = {}
	for raw_line in text.split("\n"):
		var trimmed: String = raw_line.strip_edges()
		if trimmed.is_empty() or trimmed.begins_with("#") or trimmed.begins_with(";"):
			continue
		var tokens: Array[String] = _TFL.tokenize_line(raw_line)
		if tokens.size() < 2:
			continue
		var key: String = tokens[0].to_lower()
		props[key] = tokens.slice(1)

	return _extract_mss_entries_from_props(props, norm_base)


func _extract_mss_entries_from_props(props: Dictionary, norm_base: String) -> Array:
	var result: Array = []
	if props.has("sounddatacount"):
		var cnt_toks: Variant = props["sounddatacount"]
		var count: int = 0
		if cnt_toks is Array and not (cnt_toks as Array).is_empty():
			count = int((cnt_toks as Array)[0])
		else:
			count = int(cnt_toks)
		for i in range(maxi(0, count)):
			var key_padded: String = "sounddata%02d" % i
			var key_plain: String = "sounddata%d" % i
			var entry_v: Variant = props.get(key_padded, props.get(key_plain, null))
			if entry_v is Array and (entry_v as Array).size() >= 2:
				var arr: Array = entry_v as Array
				var f_time: float = maxf(0.0, float(arr[0]))
				var sf: String = _resolve_mss_sound_path(str(arr[1]), norm_base)
				if not sf.is_empty():
					result.append({"time": f_time, "path": sf, "file": sf})
		if not result.is_empty() or count == 0:
			return result

	# Scan uncounted SoundDataNN entries if SoundDataCount was omitted
	var sd_keys: Array[String] = []
	for k_v in props.keys():
		var ks: String = str(k_v).to_lower()
		if ks.begins_with("sounddata") and ks != "sounddatacount":
			sd_keys.append(ks)
	sd_keys.sort()
	for ks in sd_keys:
		var ev: Variant = props[ks]
		if ev is Array and (ev as Array).size() >= 2:
			var arr2: Array = ev as Array
			var f_time2: float = maxf(0.0, float(arr2[0]))
			var sf2: String = _resolve_mss_sound_path(str(arr2[1]), norm_base)
			if not sf2.is_empty():
				result.append({"time": f_time2, "path": sf2, "file": sf2})
	if not result.is_empty():
		return result

	# 3) Legacy single-line SoundFileName fallback
	if props.has("soundfilename"):
		var sf_v: Variant = props["soundfilename"]
		var raw_sf: String = ""
		if sf_v is Array and not (sf_v as Array).is_empty():
			raw_sf = str((sf_v as Array)[0])
		elif sf_v is String:
			raw_sf = sf_v as String
		var sf3: String = _resolve_mss_sound_path(raw_sf, norm_base)
		if not sf3.is_empty():
			result.append({"time": 0.0, "path": sf3, "file": sf3})
	return result


static func _resolve_mss_sound_path(raw_path: String, norm_base: String) -> String:
	var sf: String = raw_path.strip_edges().replace("\\", "/")
	if sf.is_empty():
		return ""
	var low: String = sf.to_lower()
	if not norm_base.is_empty() and not low.begins_with("sound/") and not low.begins_with("bgm/") and not low.begins_with("d:/") and not low.begins_with("ymir work/"):
		sf = norm_base.path_join(sf)
	return sf


## Parse & schedule Metin2 .mss sound script (e.g., sound/pc/warrior/onehand_sword/combo_01.mss).
## Fires fTime <= 0.0 entries immediately and queues timed entries in _pending_mss_sounds.
func play_mss_script(mss_path: String, world_pos: Variant = null, speed_scale: float = 1.0) -> void:
	var norm_key: String = mss_path.strip_edges().replace("\\", "/").to_lower()
	if norm_key.is_empty():
		return
	var entries: Array = []
	if _mss_cache.has(norm_key):
		entries = _mss_cache[norm_key]
	else:
		var txt: String = VFS.read_text(mss_path) if VFS != null else ""
		if txt.is_empty():
			return
		var base_dir: String = mss_path.replace("\\", "/").get_base_dir()
		entries = parse_mss_text(txt, base_dir)
		_mss_cache[norm_key] = entries
	if entries.is_empty():
		return

	var spd: float = maxf(0.25, speed_scale)
	var is_3d: bool = (world_pos is Vector3)
	for ev in entries:
		var entry: Dictionary = ev as Dictionary
		var sf: String = str(entry.get("path", entry.get("file", "")))
		if sf.is_empty():
			continue
		var delay: float = float(entry.get("time", 0.0)) / spd
		if delay <= 0.0:
			if is_3d:
				play_sound_3d(sf, world_pos as Vector3, true)
			else:
				play_sound_2d(sf)
		else:
			_pending_mss_sounds.append({
				"delay": delay,
				"path": sf,
				"world_pos": world_pos,
				"is_3d": is_3d,
			})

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
	_pending_mss_sounds.clear()
	_mss_cache.clear()
	_stream_cache.clear()
