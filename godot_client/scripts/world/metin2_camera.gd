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
const OBSTACLE_CLEARANCE_M := 0.35
var camera: Camera3D = null
var map_outdoor: MapOutdoor = null
var collision_world: CollisionWorld = null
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

var _locked: bool = false
var _resistance: float = 0.0
var _custom_target_height_cm: float = -1.0
var _shake_intensity: float = 0.0
var _shake_duration: float = 0.0
var _shake_remaining: float = 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.randomize()
	_ensure_camera()
	if collision_world == null and get_parent() != null:
		var sibling_cw: Node = get_parent().get_node_or_null("CollisionWorld")
		if sibling_cw is CollisionWorld:
			collision_world = sibling_cw as CollisionWorld
	if CPythonApplication.Instance() != null:
		CPythonApplication.Instance().RegisterCamera(self)
	var gs: Node = _get_game_settings()
	if gs != null:
		camera.fov = float(gs.get(&"fov"))
		var sig: Variant = gs.get(&"settings_changed")
		if sig is Signal and not (sig as Signal).is_connected(_on_settings_changed):
			(sig as Signal).connect(_on_settings_changed)
	_update_camera_transform(0.0)


func _exit_tree() -> void:
	if CPythonApplication.Instance() != null and CPythonApplication.Instance()._GetCurrentCamera() == self:
		CPythonApplication.Instance().UnregisterCamera(self)


static func _get_game_settings() -> Node:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	if tree == null or tree.root == null:
		return null
	return tree.root.get_node_or_null("GameSettings")


func _ensure_camera() -> void:
	if camera != null:
		return
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.near = 0.25
	camera.far = 450.0
	var gs: Node = _get_game_settings()
	camera.fov = float(gs.get(&"fov")) if gs != null else 60.0
	camera.current = true
	add_child(camera)


func _on_settings_changed() -> void:
	var gs: Node = _get_game_settings()
	if camera != null and gs != null:
		camera.fov = float(gs.get(&"fov"))

func set_map_outdoor(p_map: MapOutdoor) -> void:
	map_outdoor = p_map



func set_collision_world(p_collision_world: CollisionWorld) -> void:
	collision_world = p_collision_world


# --- CCamera bridge for CPythonApplication (EterLib/Camera.cpp) ---

func SetCameraState(dist_cm: float, pitch_cc: float, rot_deg: float, dest_height_cm: float = -1.0) -> void:
	var max_dist_m: float = maxf(MAX_DISTANCE, CPythonApplication.ms_fCameraMaxDistance * 0.01)
	distance = clampf(dist_cm * 0.01, MIN_DISTANCE, max_dist_m)
	target_distance = distance
	pitch_deg = clampf(-pitch_cc, MIN_PITCH_DEG, MAX_PITCH_DEG)
	yaw_deg = wrapf(rot_deg, -180.0, 180.0)
	if dest_height_cm >= 0.0:
		_custom_target_height_cm = dest_height_cm
	_yaw_vel = 0.0
	_pitch_vel = 0.0
	_zoom_vel = 0.0
	_update_camera_transform(0.0)


func SetCenterPositionMetin2(v3_cm: Vector3) -> void:
	# CPythonApplication::m_v3CenterPosition is D3D render space (+px, -py, +pz); undo -py -> Godot +Z (+py * 0.01).
	target_position = Vector3(v3_cm.x * 0.01, v3_cm.z * 0.01, -v3_cm.y * 0.01)
	_smoothed_target = target_position
	_has_smoothed_target = true

func GetDistance() -> float:
	return distance * 100.0


func GetPitch() -> float:
	return -pitch_deg


func GetRoll() -> float:
	return yaw_deg


func GetTargetHeight() -> float:
	if _custom_target_height_cm >= 0.0:
		return _custom_target_height_cm
	var zoom_t: float = clampf((distance - MIN_DISTANCE) / (MAX_DISTANCE - MIN_DISTANCE), 0.0, 1.0)
	return lerpf(1.5, 1.0, zoom_t) * 100.0


func SetTargetHeight(h_cm: float) -> void:
	_custom_target_height_cm = h_cm


func GetTarget() -> Vector3:
	return Vector3(target_position.x * 100.0, -target_position.z * 100.0, GetTargetHeight())

func Lock() -> void:
	_locked = true


func Unlock() -> void:
	_locked = false


func IsLock() -> bool:
	return _locked


func SetResistance(r: float) -> void:
	_resistance = r


func IsDraging() -> bool:
	return _is_dragging


func Update() -> void:
	_update_camera_transform(0.0)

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
	var target_height: float = _custom_target_height_cm * 0.01 if _custom_target_height_cm >= 0.0 else lerpf(1.5, 1.0, zoom_t)
	var pivot: Vector3 = _smoothed_target + Vector3(0.0, target_height, 0.0)

	# Compute spherical orbit offset (negative pitch_deg -> elevated camera looking downward)
	var elev_rad: float = deg_to_rad(-pitch_deg)
	var yaw_rad: float = deg_to_rad(yaw_deg)
	var horiz: float = distance * cos(elev_rad)
	var vert: float = distance * sin(elev_rad)

	var offset := Vector3(sin(yaw_rad) * horiz, vert, cos(yaw_rad) * horiz)
	var raw_cam_pos: Vector3 = pivot + offset
	var cam_pos: Vector3 = raw_cam_pos

	# Multi-sample terrain ray + building/collider obstacle anti-clipping
	if map_outdoor != null or collision_world != null:
		var min_scale: float = clampf(MIN_DISTANCE / maxf(distance, MIN_DISTANCE), 0.15, 1.0)
		var desired_dist_scale: float = 1.0
		var desired_lift: float = 0.0

		if map_outdoor != null:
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

		if collision_world != null and is_instance_valid(collision_world):
			var obs_scale: float = compute_obstacle_clip_scale(pivot, raw_cam_pos, min_scale)
			desired_dist_scale = minf(desired_dist_scale, obs_scale)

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

		if map_outdoor != null:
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


## Ray/segment obstacle check between pivot and raw camera position against CollisionWorld
## static building colliders. Returns pull-in scale factor in [min_scale, 1.0].
func compute_obstacle_clip_scale(pivot: Vector3, raw_cam_pos: Vector3, min_scale: float = 0.15) -> float:
	if collision_world == null or not is_instance_valid(collision_world):
		return 1.0
	var seg: Vector3 = raw_cam_pos - pivot
	var seg_len: float = seg.length()
	if seg_len < 0.05:
		return 1.0

	var best_t: float = 1.0
	var clearance_t: float = OBSTACLE_CLEARANCE_M / seg_len
	var colliders_v: Variant = collision_world.get(&"_colliders")
	if colliders_v is Dictionary and not (colliders_v as Dictionary).is_empty():
		var colliders: Dictionary = colliders_v
		for col_v in colliders.values():
			if not (col_v is Dictionary):
				continue
			var hit_t: float = _ray_segment_collider_hit_t(pivot, raw_cam_pos, OBSTACLE_CLEARANCE_M, col_v as Dictionary)
			if hit_t > 0.02 and hit_t < best_t:
				best_t = hit_t
		if best_t < 1.0:
			return clampf(best_t - clearance_t, min_scale, 1.0)
	return 1.0


static func _ray_segment_collider_hit_t(seg_start: Vector3, seg_end: Vector3, pad: float, col: Dictionary) -> float:
	var ctype: int = int(col.get("type", CollisionWorld.COLLISION_TYPE_SPHERE))
	var cpos: Vector3 = col.get("pos", Vector3.ZERO)
	var d: Vector3 = seg_end - seg_start

	match ctype:
		CollisionWorld.COLLISION_TYPE_SPHERE:
			var r: float = float(col.get("radius", 0.5)) + pad
			var m: Vector3 = seg_start - cpos
			var a: float = d.dot(d)
			if a < 1e-8:
				return -1.0
			var b: float = m.dot(d)
			var c: float = m.dot(m) - r * r
			var disc: float = b * b - a * c
			if disc < 0.0:
				return -1.0
			var sqrt_disc: float = sqrt(disc)
			var t0: float = (-b - sqrt_disc) / a
			if t0 >= 0.0 and t0 <= 1.0:
				return t0
			return -1.0

		CollisionWorld.COLLISION_TYPE_CYLINDER:
			var r: float = float(col.get("radius", 0.5)) + pad
			var h: float = float(col.get("height", 2.0))
			var y_min: float = cpos.y - pad
			var y_max: float = cpos.y + h + pad
			var dx: float = d.x
			var dz: float = d.z
			var mx: float = seg_start.x - cpos.x
			var mz: float = seg_start.z - cpos.z
			var a: float = dx * dx + dz * dz
			if a < 1e-8:
				return -1.0
			var b: float = mx * dx + mz * dz
			var c: float = mx * mx + mz * mz - r * r
			var disc: float = b * b - a * c
			if disc < 0.0:
				return -1.0
			var t0: float = (-b - sqrt(disc)) / a
			if t0 >= 0.0 and t0 <= 1.0:
				var hit_y: float = seg_start.y + d.y * t0
				if hit_y >= y_min and hit_y <= y_max:
					return t0
			return -1.0

		CollisionWorld.COLLISION_TYPE_BOX, CollisionWorld.COLLISION_TYPE_AABB, CollisionWorld.COLLISION_TYPE_OBB, CollisionWorld.COLLISION_TYPE_PLANE:
			var inv_rot: Quaternion = col.get("inv_rot", Quaternion.IDENTITY)
			var half_ext: Vector3 = col.get("half_ext", Vector3.ONE) + Vector3(pad, pad, pad)
			var p0: Vector3 = inv_rot * (seg_start - cpos)
			var dir: Vector3 = inv_rot * d
			var tmin: float = 0.0
			var tmax: float = 1.0
			for axis in range(3):
				var o_a: float = p0[axis]
				var d_a: float = dir[axis]
				var e_a: float = half_ext[axis]
				if absf(d_a) < 1e-7:
					if o_a < -e_a or o_a > e_a:
						return -1.0
				else:
					var inv_d: float = 1.0 / d_a
					var t1: float = (-e_a - o_a) * inv_d
					var t2: float = (e_a - o_a) * inv_d
					if t1 > t2:
						var tmp: float = t1
						t1 = t2
						t2 = tmp
					tmin = maxf(tmin, t1)
					tmax = minf(tmax, t2)
					if tmin > tmax:
						return -1.0
			if tmin >= 0.0 and tmin <= 1.0:
				return tmin
			return -1.0
	return -1.0
