shader_type canvas_item;
render_mode unshaded;

void fragment() {
    vec2 border = abs(SCREEN_UV * 2.0 - 1.0);
    float radius = dot(border, border * vec2(0.68, 0.82));
    float band = floor(clamp((radius - 0.42) * 1.35, 0.0, 1.0) * 6.0) / 6.0;
    COLOR = vec4(0.09, 0.075, 0.12, band * 0.15);
}
