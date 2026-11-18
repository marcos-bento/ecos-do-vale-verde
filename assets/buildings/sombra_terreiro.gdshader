shader_type canvas_item;

// A silhueta se projeta para a direita e para baixo, seguindo a luz das copas.
const vec2 MARGIN = vec2(20.0, 12.0);
varying vec4 tint;

void vertex() {
    VERTEX += (UV * 2.0 - 1.0) * MARGIN;
    tint = COLOR;
}

void fragment() {
    vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
    vec2 pixel = UV * (size + 2.0 * MARGIN) - MARGIN;
    vec2 uv = pixel / size;
    vec4 art = texture(TEXTURE, clamp(uv, vec2(0.0), vec2(1.0)));
    if (any(lessThan(uv, vec2(0.0))) || any(greaterThanEqual(uv, vec2(1.0)))) {
        art.a = 0.0;
    }
    float height = (pixel.y - size.y + 2.0) / 0.17;
    vec2 projected = vec2(pixel.x - 0.24 * height, size.y - height) / size;
    float cast = 0.0;
    if (all(greaterThanEqual(projected, vec2(0.0))) && all(lessThan(projected, vec2(1.0)))) {
        cast = texture(TEXTURE, projected).a * mix(0.30, 0.15, clamp(height / size.y, 0.0, 1.0));
    }
    vec2 foot = (pixel - vec2(size.x * 0.51, size.y - 1.5)) / vec2(size.x * 0.50, 4.0);
    float contact = 0.40 * (1.0 - smoothstep(0.36, 1.0, length(foot)));
    float shade = (cast + contact * (1.0 - cast)) * (1.0 - art.a);
    float alpha = shade + art.a;
    vec3 mixed = art.rgb * art.a + vec3(0.16, 0.17, 0.09) * shade;
    COLOR = tint * vec4(mixed / max(alpha, 0.0001), alpha);
}
