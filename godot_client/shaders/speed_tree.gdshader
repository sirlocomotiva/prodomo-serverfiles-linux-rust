shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled, diffuse_lambert, specular_disabled;

uniform sampler2D leaf_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_tex = false;
uniform vec4 tint : source_color = vec4(1.0, 1.0, 1.0, 1.0);
uniform float wind_strength = 0.08;
uniform float wind_speed = 1.6;
uniform float alpha_cutoff = 0.33;

void vertex() {
    float height_mask = clamp(VERTEX.y / 6.0, 0.0, 1.0);
    vec3 world_origin = MODEL_MATRIX[3].xyz;
    float phase = world_origin.x * 0.37 + world_origin.z * 0.53 + VERTEX.y * 0.4;
    VERTEX.x += sin(TIME * wind_speed + phase) * wind_strength * height_mask;
    VERTEX.z += cos(TIME * wind_speed * 0.8 + phase) * wind_strength * 0.7 * height_mask;
}

void fragment() {
    vec4 t = has_tex ? texture(leaf_tex, UV) : vec4(0.22, 0.44, 0.18, 1.0);
    if (t.a < alpha_cutoff) {
        discard;
    }
    ALBEDO = t.rgb * tint.rgb;
    EMISSION = ALBEDO * 0.15;
    ROUGHNESS = 0.9;
}
