shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_lambert, specular_disabled;

uniform sampler2DArray terrain_textures : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D splat_indices : filter_nearest, repeat_disable;
uniform sampler2D splat_weights : filter_linear, repeat_disable;
uniform sampler2D shadow_map : source_color, filter_linear, repeat_disable;
uniform bool has_shadow_map = false;
uniform vec4 tex_uv_scales[64]; // xy = scale (uScale, vScale) / 32.0, zw = offset
uniform int layer_count = 1;
uniform float chunk_origin_x = 0.0;
uniform float chunk_origin_z = 0.0;
uniform float ambient_boost = 0.18;

varying vec3 v_world_pos;

vec3 sample_layer(int layer_idx, vec2 world_xz) {
    int idx = clamp(layer_idx, 0, max(layer_count - 1, 0));
    vec4 params = tex_uv_scales[clamp(idx, 0, 63)];
    // Metin2: m_fTerrainTexCoordBase = 1 / 3200 units = 1 / 32m
    vec2 uv = world_xz * (params.xy / 32.0) + params.zw;
    return texture(terrain_textures, vec3(uv, float(idx))).rgb;
}

void vertex() {
    v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
    vec4 idx_raw = texture(splat_indices, UV);
    vec4 w = texture(splat_weights, UV);

    int i0 = int(round(idx_raw.r * 255.0));
    int i1 = int(round(idx_raw.g * 255.0));
    int i2 = int(round(idx_raw.b * 255.0));
    int i3 = int(round(idx_raw.a * 255.0));

    float wsum = w.r + w.g + w.b + w.a;
    vec3 col = vec3(0.35, 0.45, 0.25);
    if (wsum > 0.001) {
        vec4 wn = w / wsum;
        col = vec3(0.0);
        if (wn.r > 0.001) col += sample_layer(i0, v_world_pos.xz) * wn.r;
        if (wn.g > 0.001) col += sample_layer(i1, v_world_pos.xz) * wn.g;
        if (wn.b > 0.001) col += sample_layer(i2, v_world_pos.xz) * wn.b;
        if (wn.a > 0.001) col += sample_layer(i3, v_world_pos.xz) * wn.a;
    } else if (layer_count > 0) {
        col = sample_layer(0, v_world_pos.xz);
    }

    if (has_shadow_map) {
        vec3 sh = texture(shadow_map, UV).rgb;
        col *= mix(vec3(1.0), sh, 0.72);
    }

    ALBEDO = col;
    EMISSION = col * ambient_boost;
    ROUGHNESS = 0.95;
    METALLIC = 0.0;
}
