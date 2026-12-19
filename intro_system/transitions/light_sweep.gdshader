shader_type canvas_item;
render_mode unshaded;

uniform float sweep_position : hint_range(-1.0, 2.0) = -0.5;
uniform float width : hint_range(0.01, 1.0) = 0.12;
uniform float intensity : hint_range(0.0, 0.4) = 0.12;

void fragment() {
    vec2 p = UV;
    float diagonal = p.x * 0.72 + p.y * 0.28;
    float band = 1.0 - smoothstep(width * 0.25, width, abs(diagonal - sweep_position));
    COLOR = vec4(vec3(0.35, 0.82, 1.0), band * intensity);
}
