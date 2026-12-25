shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_disabled;

uniform sampler2D screen_texture : hint_screen_texture, filter_linear_mipmap;
uniform sampler2D noise_texture : repeat_enable, filter_linear;
uniform vec4 shallow_color : source_color = vec4(0.10, 0.43, 0.48, 0.78);
uniform vec4 deep_color : source_color = vec4(0.015, 0.12, 0.20, 0.92);
uniform float wave_strength = 0.035;
uniform float refraction_strength = 0.012;
uniform float wave_speed = 0.035;

void vertex() {
    float wave_a = sin(VERTEX.x * 0.075 + TIME * 1.3);
    float wave_b = cos(VERTEX.z * 0.11 + TIME * 0.9);
    VERTEX.y += (wave_a + wave_b) * wave_strength;
}

void fragment() {
    vec2 uv = UV * 7.0 + vec2(TIME * wave_speed, TIME * wave_speed * 0.65);
    float noise_value = texture(noise_texture, uv).r;
    vec2 screen_uv = SCREEN_UV + vec2(noise_value - 0.5, 0.5 - noise_value) * refraction_strength;
    vec3 refracted = textureLod(screen_texture, screen_uv, 1.0).rgb;
    float depth_mix = smoothstep(0.0, 1.0, UV.y);
    vec3 water_color = mix(shallow_color.rgb, deep_color.rgb, depth_mix);
    ALBEDO = mix(water_color, refracted, 0.22);
    ROUGHNESS = 0.16;
    METALLIC = 0.28;
    SPECULAR = 0.9;
    ALPHA = mix(shallow_color.a, deep_color.a, depth_mix);
}
