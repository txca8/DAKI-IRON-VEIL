shader_type canvas_item;
render_mode unshaded;

uniform float phase : hint_range(0.0, 1.0) = 0.0;
uniform float strength : hint_range(0.0, 0.25) = 0.08;

void fragment() {
    float line = UV.x + UV.y * 0.22 - phase;
    float sheen = exp(-pow(line * 34.0, 2.0));
    vec4 source = texture(TEXTURE, UV);
    COLOR = vec4(source.rgb + vec3(0.55, 0.82, 0.95) * sheen * strength, source.a);
}
