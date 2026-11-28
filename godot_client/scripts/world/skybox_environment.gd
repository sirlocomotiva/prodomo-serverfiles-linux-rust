class_name SkyboxEnvironment
extends Node3D
## Metin2 Skybox, Directional Lighting, Fog, Night Mode, & Snow Particle System.
## Parses .msenv files via TextFileLoader and syncs live with GameSettings.

const SKY_SHADER_PATH := "res://shaders/skybox_gradient.gdshader"

var world_env: WorldEnvironment = null
var environment: Environment = null
var sky: Sky = null
var sky_material: ShaderMaterial = null
var sun_light: DirectionalLight3D = null
var char_light: DirectionalLight3D = null
var snow_particles: GPUParticles3D = null

var current_env_path: String = ""

# Parsed .msenv base state (preserved so GameSettings toggles layer cleanly on top)
var _sun_dir: Vector3 = Vector3(-0.35, -0.75, 0.55).normalized()
var _sun_enabled: bool = true
var _sun_color: Color = Color(0.95, 0.92, 0.85, 1.0)
var _ambient_color: Color = Color(0.48, 0.50, 0.56, 1.0)
var _char_enabled: bool = true
var _char_color: Color = Color(0.82, 0.82, 0.85, 1.0)

var _fog_enabled: bool = true
var _fog_near_m: float = 95.0
var _fog_far_m: float = 260.0
var _fog_color: Color = Color(0.74, 0.80, 0.87, 1.0)

var _sky_top: Color = Color(0.28, 0.47, 0.80, 1.0)
var _sky_mid: Color = Color(0.55, 0.70, 0.90, 1.0)
var _sky_horizon: Color = Color(0.76, 0.82, 0.90, 1.0)
var _ground_color: Color = Color(0.45, 0.48, 0.54, 1.0)
var _cloud_color: Color = Color(0.95, 0.96, 0.98, 1.0)
var _cloud_tex: Texture2D = null
var _cloud_speed: Vector2 = Vector2(0.008, 0.004)
var _cloud_scale: float = 0.35


func _ready() -> void:
	_setup_nodes()
	if GameSettings:
		if not GameSettings.settings_changed.is_connected(apply_settings):
			GameSettings.settings_changed.connect(apply_settings)
	apply_settings()


func _setup_nodes() -> void:
	if world_env != null:
		return

	sky_material = ShaderMaterial.new()
	var sky_shader: Shader = load(SKY_SHADER_PATH) as Shader
	if sky_shader != null:
		sky_material.shader = sky_shader

	sky = Sky.new()
	sky.sky_material = sky_material

	environment = Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = _ambient_color
	environment.ambient_light_energy = 0.75
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_depth_begin = _fog_near_m
	environment.fog_depth_end = _fog_far_m
	environment.fog_light_color = _fog_color
	environment.fog_sky_affect = 0.35

	world_env = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	world_env.environment = environment
	add_child(world_env)

	sun_light = DirectionalLight3D.new()
	sun_light.name = "SunLight"
	sun_light.light_color = _sun_color
	sun_light.light_energy = 1.15
	sun_light.shadow_enabled = true
	sun_light.shadow_bias = 0.06
	sun_light.shadow_normal_bias = 1.2
	add_child(sun_light)

	char_light = DirectionalLight3D.new()
	char_light.name = "CharacterFillLight"
	char_light.light_color = _char_color
	char_light.light_energy = 0.35
	char_light.shadow_enabled = false
	add_child(char_light)

	_setup_snow_particles()


func _setup_snow_particles() -> void:
	snow_particles = GPUParticles3D.new()
	snow_particles.name = "SnowParticles"
	snow_particles.amount = 900
	snow_particles.lifetime = 6.5
	snow_particles.preprocess = 2.0
	snow_particles.visibility_aabb = AABB(Vector3(-40.0, -35.0, -40.0), Vector3(80.0, 45.0, 80.0))
	snow_particles.emitting = false
	snow_particles.visible = false

	var pmat := ParticleProcessMaterial.new()
	pmat.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pmat.emission_box_extents = Vector3(28.0, 2.0, 28.0)
	pmat.direction = Vector3(0.15, -1.0, 0.08)
	pmat.spread = 18.0
	pmat.initial_velocity_min = 2.8
	pmat.initial_velocity_max = 4.6
	pmat.gravity = Vector3(0.2, -0.4, 0.1)
	pmat.scale_min = 0.65
	pmat.scale_max = 1.35
	pmat.turbulence_enabled = true
	pmat.turbulence_noise_strength = 0.6
	pmat.turbulence_noise_scale = 3.5
	snow_particles.process_material = pmat

	var flake_mesh := QuadMesh.new()
	flake_mesh.size = Vector2(0.14, 0.14)
	var flake_mat := StandardMaterial3D.new()
	flake_mat.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	flake_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flake_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flake_mat.albedo_color = Color(0.95, 0.98, 1.0, 0.85)
	flake_mat.albedo_texture = _create_snowflake_texture()
	flake_mesh.material = flake_mat
	snow_particles.draw_pass_1 = flake_mesh

	add_child(snow_particles)


static func _create_snowflake_texture() -> ImageTexture:
	const SZ := 16
	var img: Image = Image.create(SZ, SZ, false, Image.FORMAT_RGBA8)
	var half: float = float(SZ) * 0.5 - 0.5
	for y in range(SZ):
		for x in range(SZ):
			var dx: float = (float(x) - half) / half
			var dy: float = (float(y) - half) / half
			var d: float = sqrt(dx * dx + dy * dy)
			var alpha: float = clampf(1.0 - smoothstep(0.25, 1.0, d), 0.0, 1.0)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	return ImageTexture.create_from_image(img)


func set_snow_focus(world_pos: Vector3) -> void:
	if snow_particles != null:
		snow_particles.position = world_pos + Vector3(0.0, 18.0, 0.0)


func load_msenv(env_path: String) -> bool:
	_setup_nodes()
	_reset_defaults()
	current_env_path = env_path

	if env_path.is_empty():
		apply_settings()
		return false

	var loader: TextFileLoader = TextFileLoader.load_from_vfs(env_path)
	if loader == null:
		apply_settings()
		return false

	var root_node: TextFileLoader.GroupNode = loader.root

	# 1. DirectionalLight (Background sun + Character fill)
	var dir_light_grp: TextFileLoader.GroupNode = root_node.get_child("directionallight")
	if dir_light_grp != null:
		var m2_dir: Vector3 = dir_light_grp.get_vec3("direction", Vector3(-0.35, -0.55, -0.75))
		# Metin2 Z-up (dx, dy, dz) -> Godot Y-up (dx, dz, -dy)
		var g_dir := Vector3(m2_dir.x, m2_dir.z, -m2_dir.y)
		if g_dir.length_squared() > 0.0001:
			_sun_dir = g_dir.normalized()
			if _sun_dir.y > -0.08:
				_sun_dir.y = -0.35
				_sun_dir = _sun_dir.normalized()

		var bg_grp: TextFileLoader.GroupNode = dir_light_grp.get_child("background")
		if bg_grp != null:
			_sun_enabled = bg_grp.get_bool("enable", true)
			_sun_color = bg_grp.get_color("diffuse", _sun_color)
			_ambient_color = bg_grp.get_color("ambient", _ambient_color)

		var ch_grp: TextFileLoader.GroupNode = dir_light_grp.get_child("character")
		if ch_grp != null:
			_char_enabled = ch_grp.get_bool("enable", true)
			_char_color = ch_grp.get_color("diffuse", _char_color)

	# 2. Fog
	var fog_grp: TextFileLoader.GroupNode = root_node.get_child("fog")
	if fog_grp != null:
		_fog_enabled = fog_grp.get_bool("enable", true)
		var near_cm: float = fog_grp.get_float("neardistance", 12800.0)
		var far_cm: float = fog_grp.get_float("fardistance", 28000.0)
		_fog_near_m = clampf(near_cm * 0.01, 25.0, 260.0)
		_fog_far_m = clampf(far_cm * 0.01, _fog_near_m + 35.0, 420.0)
		_fog_color = fog_grp.get_color("color", _fog_color)

	# 3. SkyBox (gradient colors & clouds)
	var sky_grp: TextFileLoader.GroupNode = root_node.get_child("skybox")
	if sky_grp != null:
		var upper_count: int = sky_grp.get_int("gradientlevelupper", 0)
		var lower_count: int = sky_grp.get_int("gradientlevellower", 0)

		var grad_floats: Array[float] = _extract_group_floats(sky_grp, "gradient")
		var num_colors: int = grad_floats.size() >> 2
		if num_colors >= 2:
			var colors: Array[Color] = []
			for i in range(num_colors):
				var off: int = i * 4
				colors.append(Color(
					clampf(grad_floats[off + 0], 0.0, 1.0),
					clampf(grad_floats[off + 1], 0.0, 1.0),
					clampf(grad_floats[off + 2], 0.0, 1.0),
					1.0
				))
			# Each gradient band has (FirstColor, SecondColor); upper bands go horizon -> zenith
			var upper_colors_count: int = mini(upper_count * 2, colors.size())
			if upper_colors_count >= 2:
				_sky_horizon = colors[0]
				_sky_mid = colors[upper_colors_count >> 1]
				_sky_top = colors[upper_colors_count - 1]
			else:
				_sky_horizon = colors[0]
				_sky_mid = colors[mini(1, colors.size() - 1)]
				_sky_top = colors[colors.size() - 1]

			if lower_count > 0 and upper_colors_count < colors.size():
				_ground_color = colors[colors.size() - 1]
			else:
				_ground_color = _sky_horizon.darkened(0.35)

		var cloud_floats: Array[float] = _extract_group_floats(sky_grp, "cloudcolor")
		if cloud_floats.size() >= 3:
			_cloud_color = Color(
				clampf(cloud_floats[0], 0.0, 1.0),
				clampf(cloud_floats[1], 0.0, 1.0),
				clampf(cloud_floats[2], 0.0, 1.0),
				1.0
			)

		var c_speed: Vector2 = sky_grp.get_vec2("cloudspeed", Vector2(0.008, 0.004))
		_cloud_speed = Vector2(
			clampf(c_speed.x * 2.0, -0.05, 0.05),
			clampf(c_speed.y * 2.0, -0.05, 0.05)
		)
		var c_tex_scale: Vector2 = sky_grp.get_vec2("cloudtexturescale", Vector2(4.0, 4.0))
		_cloud_scale = clampf(c_tex_scale.x * 0.08, 0.12, 1.5)

		var cloud_path: String = sky_grp.get_string("cloudtexturefilename", "")
		if not cloud_path.is_empty():
			_cloud_tex = AssetCache.load_texture(cloud_path, false, true)
			if _cloud_tex == null and not cloud_path.contains("/"):
				_cloud_tex = AssetCache.load_texture("d:/ymir work/environment/" + cloud_path, false, true)

	apply_settings()
	return true


func apply_settings() -> void:
	_setup_nodes()

	var is_night: bool = GameSettings.night_mode if GameSettings else false
	var is_fog: bool = GameSettings.fog_mode if GameSettings else true
	var is_snow: bool = GameSettings.snow_mode if GameSettings else false
	var shadow_lvl: int = GameSettings.shadow_level if GameSettings else 2
	var vis_lvl: int = GameSettings.view_distance_level if GameSettings else 3

	# Skybox shader uniforms
	if sky_material != null:
		sky_material.set_shader_parameter(&"sky_top_color", _sky_top)
		sky_material.set_shader_parameter(&"sky_mid_color", _sky_mid)
		sky_material.set_shader_parameter(&"sky_horizon_color", _sky_horizon)
		sky_material.set_shader_parameter(&"ground_color", _ground_color)
		sky_material.set_shader_parameter(&"cloud_color", _cloud_color)
		sky_material.set_shader_parameter(&"cloud_speed", _cloud_speed)
		sky_material.set_shader_parameter(&"cloud_scale", _cloud_scale)
		sky_material.set_shader_parameter(&"night_factor", 1.0 if is_night else 0.0)
		if _cloud_tex != null:
			sky_material.set_shader_parameter(&"cloud_tex", _cloud_tex)
			sky_material.set_shader_parameter(&"has_cloud_tex", true)
		else:
			sky_material.set_shader_parameter(&"has_cloud_tex", false)

	# Directional lights
	if sun_light != null:
		var up_vec: Vector3 = Vector3.UP if absf(_sun_dir.dot(Vector3.UP)) < 0.98 else Vector3.FORWARD
		sun_light.basis = Basis.looking_at(_sun_dir, up_vec)
		sun_light.visible = _sun_enabled
		if is_night:
			sun_light.light_color = Color(0.35, 0.45, 0.72, 1.0)
			sun_light.light_energy = 0.45
		else:
			sun_light.light_color = _sun_color
			sun_light.light_energy = 1.15

		if shadow_lvl <= 0:
			sun_light.shadow_enabled = false
		elif shadow_lvl == 1:
			sun_light.shadow_enabled = true
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
			sun_light.directional_shadow_max_distance = 55.0
		elif shadow_lvl <= 3:
			sun_light.shadow_enabled = true
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
			sun_light.directional_shadow_max_distance = 95.0
		else:
			sun_light.shadow_enabled = true
			sun_light.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
			sun_light.directional_shadow_max_distance = 145.0

	if char_light != null:
		var fill_dir: Vector3 = Vector3(-_sun_dir.x, -0.45, -_sun_dir.z).normalized()
		var fill_up: Vector3 = Vector3.UP if absf(fill_dir.dot(Vector3.UP)) < 0.98 else Vector3.FORWARD
		char_light.basis = Basis.looking_at(fill_dir, fill_up)
		char_light.visible = _char_enabled
		char_light.light_color = Color(0.28, 0.34, 0.55, 1.0) if is_night else _char_color
		char_light.light_energy = 0.18 if is_night else 0.32

	# Environment ambient & fog
	if environment != null:
		if is_night:
			environment.ambient_light_color = Color(0.12, 0.16, 0.28, 1.0)
			environment.ambient_light_energy = 0.55
		else:
			environment.ambient_light_color = _ambient_color
			environment.ambient_light_energy = 0.80

		var vis_mult: float = 0.65 if vis_lvl <= 1 else (0.85 if vis_lvl == 2 else 1.0)
		environment.fog_enabled = is_fog and _fog_enabled
		environment.fog_mode = Environment.FOG_MODE_DEPTH
		environment.fog_depth_begin = _fog_near_m * vis_mult
		environment.fog_depth_end = maxf(_fog_far_m * vis_mult, environment.fog_depth_begin + 30.0)
		environment.fog_light_color = Color(0.06, 0.09, 0.16, 1.0) if is_night else _fog_color

	# Snow particles
	if snow_particles != null:
		snow_particles.visible = is_snow
		snow_particles.emitting = is_snow


func _reset_defaults() -> void:
	_sun_dir = Vector3(-0.35, -0.75, 0.55).normalized()
	_sun_enabled = true
	_sun_color = Color(0.95, 0.92, 0.85, 1.0)
	_ambient_color = Color(0.48, 0.50, 0.56, 1.0)
	_char_enabled = true
	_char_color = Color(0.82, 0.82, 0.85, 1.0)
	_fog_enabled = true
	_fog_near_m = 95.0
	_fog_far_m = 260.0
	_fog_color = Color(0.74, 0.80, 0.87, 1.0)
	_sky_top = Color(0.28, 0.47, 0.80, 1.0)
	_sky_mid = Color(0.55, 0.70, 0.90, 1.0)
	_sky_horizon = Color(0.76, 0.82, 0.90, 1.0)
	_ground_color = Color(0.45, 0.48, 0.54, 1.0)
	_cloud_color = Color(0.95, 0.96, 0.98, 1.0)
	_cloud_tex = null
	_cloud_speed = Vector2(0.008, 0.004)
	_cloud_scale = 0.35


static func _extract_group_floats(parent: TextFileLoader.GroupNode, child_name: String) -> Array[float]:
	var floats: Array[float] = []
	var child: TextFileLoader.GroupNode = parent.get_child(child_name)
	if child != null:
		var lines: Array = child.props.get("__lines__", [])
		for line_v in lines:
			if line_v is Array:
				for tok in line_v:
					floats.append(float(str(tok)))
	if floats.is_empty():
		var inline_toks: Array = parent.get_tokens(child_name)
		for tok in inline_toks:
			floats.append(float(str(tok)))
	return floats
