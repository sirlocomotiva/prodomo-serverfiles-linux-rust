shader_type sky;

uniform vec3 sky_top_color : source_color = vec3(0.28, 0.47, 0.80);
uniform vec3 sky_mid_color : source_color = vec3(0.55, 0.70, 0.90);
uniform vec3 sky_horizon_color : source_color = vec3(0.76, 0.82, 0.90);
uniform vec3 ground_color : source_color = vec3(0.45, 0.48, 0.54);
uniform vec3 cloud_color : source_color = vec3(0.95, 0.96, 0.98);
uniform sampler2D cloud_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform bool has_cloud_tex = false;
uniform vec2 cloud_speed = vec2(0.008, 0.004);
uniform float cloud_scale = 0.35;
uniform float night_factor = 0.0;

void sky() {
    float y = EYEDIR.y;
    vec3 col;
    if (y >= 0.0) {
        float t1 = smoothstep(0.0, 0.28, y);
        float t2 = smoothstep(0.22, 0.85, y);
        col = mix(sky_horizon_color, sky_mid_color, t1);
        col = mix(col, sky_top_color, t2);
        if (has_cloud_tex && y > 0.03) {
            vec2 cuv = (EYEDIR.xz / (y + 0.18)) * cloud_scale + TIME * cloud_speed;
            vec4 cl = texture(cloud_tex, cuv);
            float fade = smoothstep(0.03, 0.22, y);
            col = mix(col, col + cl.rgb * cloud_color * 0.65, cl.a * fade * (1.0 - night_factor * 0.6));
        }
    } else {
        col = mix(sky_horizon_color, ground_color, smoothstep(0.0, -0.35, y));
    }
    vec3 night_col = mix(vec3(0.03, 0.05, 0.12), vec3(0.08, 0.10, 0.18), clamp(1.0 - abs(y), 0.0, 1.0));
    COLOR = mix(col, night_col, night_factor);
}
