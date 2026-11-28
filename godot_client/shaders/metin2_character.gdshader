shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_lambert, specular_schlick_ggx;

uniform sampler2D albedo_tex : source_color, filter_linear_mipmap, repeat_enable;
uniform sampler2D opacity_tex : filter_linear_mipmap, repeat_enable;
uniform bool has_albedo_tex = false;
uniform bool has_opacity_tex = false;
uniform bool use_alpha_scissor = false;
uniform float alpha_scissor_threshold = 0.30;
uniform vec4 albedo_color : source_color = vec4(1.0);
uniform float specular_power = 0.0; // Metin2 item +7/+8/+9 metallic sheen
uniform vec3 specular_tint : source_color = vec3(0.85, 0.90, 1.0);
uniform float hit_flash = 0.0;
uniform float ambient_boost = 0.14;

void fragment() {
    vec4 tex = has_albedo_tex ? texture(albedo_tex, UV) : vec4(0.75, 0.72, 0.68, 1.0);
    float alpha = tex.a * albedo_color.a;
    if (has_opacity_tex) {
        vec4 op = texture(opacity_tex, UV);
        alpha *= (op.a < 0.99) ? op.a : op.r;
    }
    if (use_alpha_scissor && alpha < alpha_scissor_threshold) {
        discard;
    }

    vec3 col = tex.rgb * albedo_color.rgb;
    vec3 emission = col * ambient_boost;

    // Metin2 scrolling sphere-map specular reflection (CGrannyMaterial).
    // On opaque TYPE_DIFFUSE_PNT textures (use_alpha_scissor == false), diffuse.a stores the specular mask!
    float spec_mask = (has_albedo_tex && !use_alpha_scissor) ? tex.a : 1.0;
    if (specular_power > 0.01 && spec_mask > 0.01) {
        vec3 refl = reflect(-VIEW, NORMAL);
        float glint = pow(clamp(sin(refl.x * 4.5 + TIME * 1.3) * 0.5 + 0.5, 0.0, 1.0), 3.0)
                    * pow(clamp(1.0 - abs(dot(NORMAL, VIEW)), 0.0, 1.0), 1.5);
        emission += specular_tint * glint * specular_power * spec_mask * 0.9;
    }
    if (hit_flash > 0.01) {
        col = mix(col, vec3(1.0, 0.35, 0.25), hit_flash * 0.7);
        emission += vec3(0.6, 0.15, 0.1) * hit_flash;
    }

    ALBEDO = col;
    EMISSION = emission;
    ROUGHNESS = mix(0.85, 0.25, clamp(specular_power * spec_mask, 0.0, 1.0));
    METALLIC = clamp(specular_power * spec_mask * 0.5, 0.0, 0.6);
}
