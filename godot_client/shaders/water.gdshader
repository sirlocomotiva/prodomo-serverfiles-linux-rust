shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, diffuse_lambert, specular_schlick_ggx;

uniform sampler2D water_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform vec4 water_tint : source_color = vec4(0.75, 0.88, 0.96, 1.0);
uniform float bob_amplitude = 0.06;
uniform float bob_speed = 1.2;
uniform float uv_scroll_speed = 0.03;

varying vec3 v_world_pos;
varying float v_shore_alpha;

void vertex() {
    v_shore_alpha = COLOR.a;
    float wave = sin(TIME * bob_speed + VERTEX.x * 0.25 + VERTEX.z * 0.25) * bob_amplitude;
    VERTEX.y += wave;
    v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    // Metin2: m_fWaterTexCoordBase = 1 / 800 units = 1 / 8m
    vec2 uv1 = v_world_pos.xz / 8.0 + vec2(TIME * uv_scroll_speed, TIME * uv_scroll_speed * 0.6);
    vec2 uv2 = v_world_pos.xz / 11.0 - vec2(TIME * uv_scroll_speed * 0.5, -TIME * uv_scroll_speed * 0.4);
    vec3 c1 = texture(water_tex, uv1).rgb;
    vec3 c2 = texture(water_tex, uv2).rgb;
    vec3 col = mix(c1, c2, 0.35) * water_tint.rgb;

    float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
    ALBEDO = mix(col, vec3(0.85, 0.93, 1.0), fresnel * 0.35);
    ROUGHNESS = 0.15;
    METALLIC = 0.1;
    ALPHA = clamp(v_shore_alpha * (0.78 + fresnel * 0.22), 0.0, 0.92);
}
