shader_type canvas_item;
render_mode unshaded, blend_add;

// Parámetros ajustables
uniform float glow_speed : hint_range(0.1, 10.0) = 3.0;
uniform float glow_intensity : hint_range(0.1, 3.0) = 1.8;
uniform float trail_strength : hint_range(0.0, 2.0) = 0.45;
uniform float min_glow : hint_range(0.0, 1.0) = 0.4;

// Suavidad del borde
float radial_mask(vec2 uv) {
    float d = length(uv - vec2(0.5));
    return smoothstep(0.6, 0.2, d);
}

void fragment() {
    // textura de la luciérnaga
    vec4 tex = texture(TEXTURE, UV);

    // máscara circular
    float mask = radial_mask(UV);

    // brillo pulsando
    float glow = min_glow + abs(sin(TIME * glow_speed)) * glow_intensity;

    // rastro suave (se distorsiona con el tiempo)
    float trail = sin(UV.y * 12.0 + TIME * 6.0) * trail_strength
                + sin(UV.x * 14.0 - TIME * 5.0) * trail_strength;

    // color base con el pulso + rastro
    vec3 color = tex.rgb * (glow + trail);

    COLOR = vec4(color, tex.a * mask * (glow + trail));
}
