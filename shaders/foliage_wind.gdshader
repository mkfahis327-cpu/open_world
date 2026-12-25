shader_type spatial;
render_mode cull_disabled;

uniform vec4 leaf_tint : source_color = vec4(0.16, 0.38, 0.17, 1.0);
uniform float wind_strength = 0.075;
uniform float wind_speed = 1.6;
uniform float roughness_value = 0.88;

void vertex() {
    float height_mask = clamp(VERTEX.y + 0.5, 0.0, 2.0);
    float gust = sin(TIME * wind_speed + VERTEX.x * 1.7 + VERTEX.z * 1.2);
    float ripple = sin(TIME * 2.3 + VERTEX.y * 3.0);
    VERTEX.x += gust * wind_strength * height_mask;
    VERTEX.z += ripple * wind_strength * 0.35 * height_mask;
}

void fragment() {
    ALBEDO = leaf_tint.rgb;
    ROUGHNESS = roughness_value;
    SPECULAR = 0.18;
}
