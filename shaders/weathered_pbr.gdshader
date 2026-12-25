shader_type spatial;

uniform vec4 base_tint : source_color = vec4(0.55, 0.57, 0.59, 1.0);
uniform vec4 weather_tint : source_color = vec4(0.34, 0.32, 0.28, 1.0);
uniform float weather_strength = 0.22;
uniform float roughness_value = 0.82;

float hash_value(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise_value(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash_value(i);
    float b = hash_value(i + vec2(1.0, 0.0));
    float c = hash_value(i + vec2(0.0, 1.0));
    float d = hash_value(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
    float broad = noise_value(UV * 5.0);
    float fine = noise_value(UV * 38.0);
    float dirt_mask = clamp((1.0 - UV.y) * 0.55 + broad * 0.35 + fine * 0.10, 0.0, 1.0);
    ALBEDO = mix(base_tint.rgb, weather_tint.rgb, dirt_mask * weather_strength);
    ROUGHNESS = clamp(roughness_value + (fine - 0.5) * 0.12, 0.55, 1.0);
    METALLIC = 0.04;
}
