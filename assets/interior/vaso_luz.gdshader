shader_type canvas_item;

// A margem acomoda a projeÃ§Ã£o no piso em pixels da textura de origem.
const vec2 MARGIN = vec2(12.0, 4.0);
instance uniform float window_side = -1.0;
varying vec4 tint;

void vertex() {
    VERTEX += (UV * 2.0 - 1.0) * MARGIN;
    tint = COLOR;
}

void fragment() {
    vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
    vec2 pixel = UV * (size + 2.0 * MARGIN) - MARGIN;
    vec2 uv = pixel / size;
    vec4 plant = texture(TEXTURE, clamp(uv, vec2(0.0), vec2(1.0)));
    if (any(lessThan(uv, vec2(0.0))) || any(greaterThanEqual(uv, vec2(1.0)))) {
        plant.a = 0.0;
    }

    // Luz difusa do quarto e reflexo quente das tÃ¡buas nas sombras da cerÃ¢mica.
    float value = dot(plant.rgb, vec3(0.30, 0.59, 0.11));
    float facing = clamp(0.5 + window_side * (uv.x - 0.5), 0.0, 1.0);
    vec3 surface = mix(vec3(value), plant.rgb, 0.83);
    surface *= 0.83 + 0.12 * facing;
    surface += vec3(0.065, 0.043, 0.025) * (1.0 - value);

    vec2 foot = pixel - vec2(size.x * 0.5, size.y - 0.8);
    vec2 cast = foot - vec2(-window_side * 5.0, -0.5);
    float diffuse = 0.28 * (1.0 - smoothstep(0.0, 1.0, length(cast / vec2(14.0, 3.6))));
    float contact = 0.47 * (1.0 - smoothstep(0.30, 1.0, length(foot / vec2(7.7, 1.9))));
    float shade = contact + diffuse * (1.0 - contact);
    float alpha = plant.a + shade * (1.0 - plant.a);
    vec3 premul = surface * plant.a + vec3(0.17, 0.11, 0.08) * shade * (1.0 - plant.a);
    COLOR = vec4(premul / max(alpha, 0.0001), alpha) * tint;
}
