shader_type canvas_item;
render_mode unshaded;

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform float edge_width : hint_range(0.001, 0.08) = 0.012;

void fragment() {
    float edge = progress - UV.x;
    float reveal = smoothstep(-edge_width, edge_width, edge);
    float glow = 1.0 - smoothstep(0.0, edge_width * 2.0, abs(edge));
    vec4 base = texture(TEXTURE, UV);
    vec3 energy = vec3(0.18, 0.72, 1.0) * glow * 0.22;
    COLOR = vec4(base.rgb + energy, base.a * reveal);
}
