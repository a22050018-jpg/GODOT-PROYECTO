shader_type canvas_item;

// parámetros ajustables
uniform float seed : hint_range(0.0, 100.0) = 0.0;
uniform float flutter_amp : hint_range(0.0, 1.0) = 0.3;
uniform float flutter_freq : hint_range(0.1, 12.0) = 6.0;
uniform float spin : hint_range(-5.0, 5.0) = 0.8;
uniform float hue_shift : hint_range(-1.0, 1.0) = 0.0;

vec2 rotate_uv(vec2 uv, float angle) {
    vec2 c = vec2(0.5, 0.5);
    vec2 p = uv - c;
    float ca = cos(angle);
    float sa = sin(angle);
    p = vec2(p.x*ca - p.y*sa, p.x*sa + p.y*ca);
    return p + c;
}

vec3 rgb2hsv(vec3 c){
    vec4 K = vec4(0., -1./3., 2./3., -1.);
    vec4 p = mix(vec4(c.bg, K.wz), vec4(c.gb, K.xy), step(c.b, c.g));
    vec4 q = mix(vec4(p.xyw, c.r), vec4(c.r, p.yzx), step(p.x, c.r));
    float d = q.x - min(q.w, q.y);
    float e = 1e-10;
    return vec3(abs(q.z + (q.w - q.y) / (6. * d + e)), d / (q.x + e), q.x);
}
vec3 hsv2rgb(vec3 c){
    vec3 p = abs(fract(c.x + vec3(0., 2./3., 1./3.)) * 6. - 3.);
    return c.z * mix(vec3(1.), clamp(p - 1., 0., 1.), c.y);
}

void fragment() {
    float t = TIME + seed * 13.371;
    float flutter = sin(t * flutter_freq + seed*7.13) * flutter_amp;
    float global_spin = t * spin * 0.5;
    float angle = flutter + global_spin;
    vec2 uvr = rotate_uv(UV, angle);
    vec4 texcol = texture(TEXTURE, uvr) * COLOR;
    if (texcol.a < 0.01) {
        discard;
    }
    if (abs(hue_shift) > 0.001) {
        vec3 hsv = rgb2hsv(texcol.rgb);
        hsv.x = fract(hsv.x + hue_shift * (seed*0.123));
        texcol.rgb = hsv2rgb(hsv);
    }
    COLOR = texcol;
}
