shader_type canvas_item;

// Os pontos de apoio usam o mesmo eixo dos pés do sprite, inclusive no y-sort.
const vec2 MARGIN = vec2(8.0, 5.0);
instance uniform float saturation : hint_range(0.0, 1.0) = 0.72;
instance uniform float foot_width : hint_range(0.1, 1.0) = 0.9;
instance uniform float shadow_shift = 2.0;
varying vec4 tint;

void vertex() {
    VERTEX += (UV * 2.0 - 1.0) * MARGIN;
    tint = COLOR;
}

void fragment() {
    vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
    vec2 pixel = UV * (size + 2.0 * MARGIN) - MARGIN;
    vec2 uv = pixel / size;
    vec4 texel = texture(TEXTURE, clamp(uv, vec2(0.0), vec2(1.0)));
    if (any(lessThan(uv, vec2(0.0))) || any(greaterThanEqual(uv, vec2(1.0)))) {
        texel.a = 0.0;
    }

    // Comprime os reflexos e aquece os tons escuros com a cor ambiente das tábuas.
    float value = dot(texel.rgb, vec3(0.30, 0.59, 0.11));
    vec3 surface = mix(vec3(value), texel.rgb, saturation) * 0.82;
    surface += vec3(0.114, 0.080, 0.054) * (1.0 - value);

    float radius = size.x * foot_width * 0.5;
    vec2 foot = pixel - vec2(size.x * 0.5, size.y - 1.5);
    vec2 cast = (foot - vec2(shadow_shift, 0.2)) / vec2(radius + 5.0, 5.0);
    float penumbra = 0.25 * (1.0 - smoothstep(0.18, 1.0, length(cast)));
    float contact = 0.32 * (1.0 - smoothstep(0.4, 1.0, length(foot / vec2(radius, 2.4))));
    float shadow = penumbra + contact * (1.0 - penumbra);
    float exposed = shadow * (1.0 - texel.a);
    float alpha = texel.a + exposed;
    vec3 rgb = surface * texel.a + vec3(0.18, 0.12, 0.085) * exposed;
    COLOR = vec4(rgb / max(alpha, 0.0001), alpha) * tint;
}
