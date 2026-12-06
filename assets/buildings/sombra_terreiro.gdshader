shader_type canvas_item;

// Sombra de contato (mancha no pé) e projetada (a silhueta "deitada" no chão, para baixo).
// O sol (SunShadow) move a sombra ao longo do dia: skew < 0 = sombra para a esquerda (sol a leste, de
// manhã), > 0 = para a direita (tarde); squash = comprimento (sol baixo = sombra longa). Os valores
// padrão são os de antes (luz fixa de cima-esquerda), usados quando o relógio está parado.
uniform float skew = 0.24;
uniform float squash = 0.17;
uniform float cast_strength = 1.0;
uniform float contact_strength = 1.0;
// Só a sombra (sem a arte): para desenhar a sombra de um sprite animado por baixo dele.
uniform bool shadow_only = false;
varying vec4 tint;
varying vec2 margin;

vec2 margin_for(vec2 size) {
    // Espaço em volta da arte para a sombra caber inteira (em pixels da textura).
    return vec2(abs(skew) * squash * size.y + 20.0, squash * size.y + 12.0);
}

void vertex() {
    margin = margin_for(1.0 / TEXTURE_PIXEL_SIZE);
    VERTEX += (UV * 2.0 - 1.0) * margin;
    tint = COLOR;
}

void fragment() {
    vec2 size = 1.0 / TEXTURE_PIXEL_SIZE;
    vec2 pixel = UV * (size + 2.0 * margin) - margin;
    vec2 uv = pixel / size;
    vec4 art = texture(TEXTURE, clamp(uv, vec2(0.0), vec2(1.0)));
    if (any(lessThan(uv, vec2(0.0))) || any(greaterThanEqual(uv, vec2(1.0)))) {
        art.a = 0.0;
    }
    float height = (pixel.y - size.y + 2.0) / max(squash, 0.01);
    vec2 projected = vec2(pixel.x - skew * height, size.y - height) / size;
    float cast = 0.0;
    if (all(greaterThanEqual(projected, vec2(0.0))) && all(lessThan(projected, vec2(1.0)))) {
        cast = texture(TEXTURE, projected).a * mix(0.30, 0.15, clamp(height / size.y, 0.0, 1.0)) * cast_strength;
    }
    vec2 foot = (pixel - vec2(size.x * 0.51, size.y - 1.5)) / vec2(size.x * 0.50, 4.0);
    float contact = 0.40 * contact_strength * (1.0 - smoothstep(0.36, 1.0, length(foot)));
    float shade = (cast + contact * (1.0 - cast)) * (1.0 - art.a);
    if (shadow_only) {
        art.a = 0.0;
    }
    float alpha = shade + art.a;
    vec3 mixed = art.rgb * art.a + vec3(0.16, 0.17, 0.09) * shade;
    COLOR = tint * vec4(mixed / max(alpha, 0.0001), alpha);
}
