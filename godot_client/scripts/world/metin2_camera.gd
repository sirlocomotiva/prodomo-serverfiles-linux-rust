class_name Metin2Camera
extends Node3D
## Metin2 Third-Person Orbit Camera (port of EterLib/Camera.cpp).
## Supports RMB drag orbit + scroll-wheel angular inertia, Q/E yaw (90 deg/s), T/G pitch (75 deg/s),
## R/F zoom (14 m/s), rigid horizontal follow with smooth vertical hill damping,
## dynamic target height interpolation (1.0..1.5m), multi-sample terrain anti-clipping, and hit screen shake.

const MIN_DISTANCE := 2.0
const MAX_DISTANCE := 25.0
const MIN_PITCH_DEG := -80.0
const MAX_PITCH_DEG := -5.0
const KEY_ROTATE_SPEED_DEG := 90.0
const KEY_PITCH_SPEED_DEG := 75.0
const KEY_ZOOM_SPEED_MPS := 14.0
const TERRAIN_CLEARANCE_M := 0.55
const INERTIA_DECAY_RATE := 24.0
const VERTICAL_FOLLOW_SMOOTH := 18.0
const TERRAIN_SAMPLE_FRACS: Array[float] = [0.35, 0.55, 0.75, 0.90, 1.0]
var camera: Camera3D = null
var map_outdoor: MapOutdoor = null
var follow_target: Node3D = null
var target_position: Vector3 = Vector3.ZERO

var yaw_deg: float = 0.0
var pitch_deg: float = -28.0
var distance: float = 11.0
var target_distance: float = 11.0

var mouse_sensitivity: float = 0.30
var zoom_step: float = 1.6
var zoom_smooth: float = 10.0
var follow_smooth: float = 16.0
var input_enabled: bool = true

var _is_dragging: bool = false
var _smoothed_target: Vector3 = Vector3.ZERO
var _has_smoothed_target: bool = false
var _yaw_vel: float = 0.0
var _pitch_vel: float = 0.0
var _zoom_vel: float = 0.0
var _anti_clip_dist_scale: float = 1.0
var _anti_clip_lift: float = 0.0

var _shake_intensity: float = 0.0
var _shake_duration: float = 0.0
var _shake_remaining: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_ensure_camera()
	if GameSettings:
		camera.fov = GameSettings.fov
		if not GameSettings.settings_changed.is_connected(_on_settings_changed):
			GameSettings.settings_changed.connect(_on_settings_changed)
	_update_camera_transform(0.0)


func _ensure_camera() -> void:
	if camera != null:
		return
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.near = 0.25
	camera.far = 450.0
	camera.fov = GameSettings.fov if GameSettings else 60.0
	camera.current = true
	add_child(camera)


func _on_settings_changed() -> void:
	if camera != null and GameSettings != null:
		camera.fov = GameSettings.fov


func set_map_outdoor(p_map: MapOutdoor) -> void:
	map_outdoor = p_map


func set_follow_target(node: Node3D) -> void:
	follow_target = node
	if follow_target != null:
		target_position = follow_target.global_position
		snap_to_target()


func set_target_position(pos: Vector3) -> void:
	target_position = pos


func snap_to_target() -> void:
	if follow_target != null and is_instance_valid(follow_target):
		target_position = follow_target.global_position
	_smoothed_target = target_position
	_has_smoothed_target = true
	_yaw_vel = 0.0
	_pitch_vel = 0.0
	_zoom_vel = 0.0
	_anti_clip_dist_scale = 1.0
	_anti_clip_lift = 0.0
	_update_camera_transform(0.0)

func get_camera() -> Camera3D:
	_ensure_camera()
	return camera


func get_yaw_rad() -> float:
	return deg_to_rad(yaw_deg)


func screen_to_ray(screen_pos: Vector2) -> Dictionary:
	_ensure_camera()
	return {
		"origin": camera.project_ray_origin(screen_pos),
		"dir": camera.project_ray_normal(screen_pos),
	}


func add_shake(intensity: float, duration: float) -> void:
	if intensity <= 0.0 or duration <= 0.0:
		return
	_shake_intensity = maxf(_shake_intensity, intensity)
	_shake_duration = maxf(_shake_duration, duration)
	_shake_remaining = maxf(_shake_remaining, duration)


func _input(event: InputEvent) -> void:
	# Always release drag even if cursor moved over UI
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_RIGHT and not mb.pressed:
			_is_dragging = false


func _can_read_camera_keys() -> bool:
	if not input_enabled:
		return false
	if Input.is_key_pressed(KEY_CTRL) or Input.is_key_pressed(KEY_META) or Input.is_key_pressed(KEY_ALT):
		return false
	var vp := get_viewport()
	if vp != null:
		var focus: Control = vp.gui_get_focus_owner()
		if focus is LineEdit or focus is TextEdit:
			return false
	return true


func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled:
		_is_dragging = false
		return

	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_is_dragging = mb.pressed
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			_zoom_vel -= zoom_step * INERTIA_DECAY_RATE
			target_distance = clampf(distance + _zoom_vel / INERTIA_DECAY_RATE, MIN_DISTANCE, MAX_DISTANCE)
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_zoom_vel += zoom_step * INERTIA_DECAY_RATE
			target_distance = clampf(distance + _zoom_vel / INERTIA_DECAY_RATE, MIN_DISTANCE, MAX_DISTANCE)
	elif event is InputEventMouseMotion and _is_dragging:
		var mm: InputEventMouseMotion = event
		var dx_deg: float = -mm.relative.x * mouse_sensitivity
		var dy_deg: float = -mm.relative.y * mouse_sensitivity
		# Immediate portion for zero-latency feel + weighted angular velocity inertia (EterLib/Camera.cpp)
		yaw_deg = wrapf(yaw_deg + dx_deg * 0.35, -180.0, 180.0)
		pitch_deg = clampf(pitch_deg + dy_deg * 0.35, MIN_PITCH_DEG, MAX_PITCH_DEG)
		_yaw_vel += dx_deg * 0.65 * INERTIA_DECAY_RATE
		_pitch_vel += dy_deg * 0.65 * INERTIA_DECAY_RATE


func _process(delta: float) -> void:
	if _can_read_camera_keys():
		# Q / E yaw orbit (90 deg/s)
		var rot_input: float = 0.0
		if Input.is_action_pressed(&"camera_rot_left"):
			rot_input += 1.0
		if Input.is_action_pressed(&"camera_rot_right"):
			rot_input -= 1.0
		if absf(rot_input) > 0.001:
			yaw_deg = wrapf(yaw_deg + rot_input * KEY_ROTATE_SPEED_DEG * delta, -180.0, 180.0)

		# T / G pitch up / down (75 deg/s)
		var pitch_input: float = 0.0
		if Input.is_key_pressed(KEY_T):
			pitch_input -= 1.0
		if Input.is_key_pressed(KEY_G):
			pitch_input += 1.0
		if absf(pitch_input) > 0.001:
			pitch_deg = clampf(pitch_deg + pitch_input * KEY_PITCH_SPEED_DEG * delta, MIN_PITCH_DEG, MAX_PITCH_DEG)

		# R / F zoom in / out (14 m/s)
		var zoom_input: float = 0.0
		if Input.is_key_pressed(KEY_R):
			zoom_input -= 1.0
		if Input.is_key_pressed(KEY_F):
			zoom_input += 1.0
		if absf(zoom_input) > 0.001:
			distance = clampf(distance + zoom_input * KEY_ZOOM_SPEED_MPS * delta, MIN_DISTANCE, MAX_DISTANCE)
			target_distance = distance
			_zoom_vel = 0.0

	# Integrate RMB drag & scroll-wheel angular/zoom inertia with framerate-independent exponential decay
	var inertia_decay: float = exp(-INERTIA_DECAY_RATE * delta)
	var int_factor: float = (1.0 - inertia_decay) / INERTIA_DECAY_RATE
	if absf(_yaw_vel) > 0.001:
		yaw_deg = wrapf(yaw_deg + _yaw_vel * int_factor, -180.0, 180.0)
		_yaw_vel *= inertia_decay
	else:
		_yaw_vel = 0.0

	if absf(_pitch_vel) > 0.001:
		var next_pitch: float = pitch_deg + _pitch_vel * int_factor
		if next_pitch <= MIN_PITCH_DEG or next_pitch >= MAX_PITCH_DEG:
			pitch_deg = clampf(next_pitch, MIN_PITCH_DEG, MAX_PITCH_DEG)
			_pitch_vel = 0.0
		else:
			pitch_deg = next_pitch
			_pitch_vel *= inertia_decay
	else:
		_pitch_vel = 0.0

	if absf(_zoom_vel) > 0.001:
		var next_dist: float = distance + _zoom_vel * int_factor
		if next_dist <= MIN_DISTANCE or next_dist >= MAX_DISTANCE:
			distance = clampf(next_dist, MIN_DISTANCE, MAX_DISTANCE)
			_zoom_vel = 0.0
		else:
			distance = next_dist
			_zoom_vel *= inertia_decay
		target_distance = distance
	else:
		_zoom_vel = 0.0
		if absf(distance - target_distance) > 0.001:
			distance = lerpf(distance, target_distance, 1.0 - exp(-zoom_smooth * delta))

	# Rigid horizontal target lock (matching C++ m_v3CenterPosition) with smooth vertical hill damping
	if follow_target != null and is_instance_valid(follow_target):
		target_position = follow_target.global_position
	if not _has_smoothed_target:
		_smoothed_target = target_position
		_has_smoothed_target = true
	else:
		_smoothed_target.x = target_position.x
		_smoothed_target.z = target_position.z
		_smoothed_target.y = lerpf(_smoothed_target.y, target_position.y, 1.0 - exp(-VERTICAL_FOLLOW_SMOOTH * delta))

	_update_camera_transform(delta)


func _update_camera_transform(delta: float) -> void:
	_ensure_camera()

	# Target height interpolates smoothly between 1.5m (close-up) and 1.0m (far), matching Camera.h
	var zoom_t: float = clampf((distance - MIN_DISTANCE) / (MAX_DISTANCE - MIN_DISTANCE), 0.0, 1.0)
	var target_height: float = lerpf(1.5, 1.0, zoom_t)
	var pivot: Vector3 = _smoothed_target + Vector3(0.0, target_height, 0.0)

	# Compute spherical orbit offset (negative pitch_deg -> elevated camera looking downward)
	var elev_rad: float = deg_to_rad(-pitch_deg)
	var yaw_rad: float = deg_to_rad(yaw_deg)
	var horiz: float = distance * cos(elev_rad)
	var vert: float = distance * sin(elev_rad)

	var offset := Vector3(sin(yaw_rad) * horiz, vert, cos(yaw_rad) * horiz)
	var raw_cam_pos: Vector3 = pivot + offset
	var cam_pos: Vector3 = raw_cam_pos

	# Multi-sample terrain ray anti-clipping (5 fractions along pivot -> cam_pos)
	if map_outdoor != null:
		var min_scale: float = clampf(MIN_DISTANCE / maxf(distance, MIN_DISTANCE), 0.15, 1.0)
		var desired_dist_scale: float = 1.0
		var desired_lift: float = 0.0

		for frac in TERRAIN_SAMPLE_FRACS:
			var sample_pt: Vector3 = pivot.lerp(raw_cam_pos, frac)
			var terrain_h: float = map_outdoor.get_height(sample_pt.x, sample_pt.z)
			var min_y: float = terrain_h + TERRAIN_CLEARANCE_M
			if sample_pt.y < min_y:
				var needed_cam_y: float = pivot.y + (min_y - pivot.y) / frac
				var extra_lift: float = needed_cam_y - raw_cam_pos.y
				if frac < 0.95 and extra_lift > 2.8:
					# Steep intervening hill/ridge: pull camera forward in front of obstruction
					desired_dist_scale = minf(desired_dist_scale, maxf(min_scale, frac - 0.06))
				else:
					desired_lift = maxf(desired_lift, extra_lift)

		if delta > 0.0:
			var dist_rate: float = 22.0 if desired_dist_scale < _anti_clip_dist_scale else 8.0
			var lift_rate: float = 22.0 if desired_lift > _anti_clip_lift else 8.0
			_anti_clip_dist_scale = lerpf(_anti_clip_dist_scale, desired_dist_scale, 1.0 - exp(-dist_rate * delta))
			_anti_clip_lift = lerpf(_anti_clip_lift, desired_lift, 1.0 - exp(-lift_rate * delta))
		else:
			_anti_clip_dist_scale = desired_dist_scale
			_anti_clip_lift = desired_lift

		cam_pos = pivot + offset * _anti_clip_dist_scale
		cam_pos.y += _anti_clip_lift

		var final_terrain_h: float = map_outdoor.get_height(cam_pos.x, cam_pos.z)
		var final_min_y: float = final_terrain_h + TERRAIN_CLEARANCE_M
		if cam_pos.y < final_min_y:
			cam_pos.y = final_min_y
	var shake_offset := Vector3.ZERO
	if _shake_remaining > 0.0:
		_shake_remaining = maxf(0.0, _shake_remaining - delta)
		var decay: float = _shake_remaining / maxf(_shake_duration, 0.001)
		var amp: float = _shake_intensity * decay
		shake_offset = Vector3(
			_rng.randf_range(-amp, amp),
			_rng.randf_range(-amp, amp),
			_rng.randf_range(-amp, amp)
		)
		if _shake_remaining <= 0.0:
			_shake_intensity = 0.0
			_shake_duration = 0.0

	var final_cam_pos: Vector3 = cam_pos + shake_offset
	var final_pivot: Vector3 = pivot + shake_offset * 0.4
	var look_dir: Vector3 = final_pivot - final_cam_pos
	if look_dir.length_squared() > 0.0001:
		var norm_dir: Vector3 = look_dir.normalized()
		var up_vec: Vector3 = Vector3.UP if absf(norm_dir.dot(Vector3.UP)) < 0.99 else Vector3.FORWARD
		camera.transform = Transform3D(Basis.looking_at(norm_dir, up_vec), final_cam_pos)
	else:
		camera.position = final_cam_pos
