shader_type canvas_item;

uniform float float_speed : hint_range(0.1, 5.0) = 2;
uniform float float_amplitude : hint_range(0.0, 20.0) = 1.0;

void vertex() {
    // Movimiento lento y suave
    float offset = sin(TIME * float_speed) * float_amplitude;

    // Se aplica solo en vertical
    VERTEX.y += offset;
}

void fragment() {
    COLOR = texture(TEXTURE, UV);
}
