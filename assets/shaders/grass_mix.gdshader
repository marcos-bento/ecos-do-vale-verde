shader_type canvas_item;

// Grama mesclada: a grama clara (1x) desenhada em manchas por cima da grama 2x, mais escura.
// As manchas vêm de um ruído pela posição no mundo (iguais em toda visita) e a borda é pontilhada
// em pixel (matriz de Bayer 4x4), sem meio-tom borrado. Mantém o tom do prado (meadow.gdshader).

varying vec2 world;
// Quanto do chão fica com a grama clara (0 = nenhum, 1 = tudo).
uniform float coverage : hint_range(0.0, 1.0) = 0.45;
// Tamanho médio das manchas, em px do mundo.
uniform float patch_size = 150.0;
// Largura da borda pontilhada (em unidades do ruído).
uniform float edge = 0.08;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float seed(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float patch(vec2 p) {
	vec2 cell = floor(p);
	vec2 t = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(seed(cell), seed(cell + vec2(1, 0)), t.x),
		mix(seed(cell + vec2(0, 1)), seed(cell + vec2(1, 1)), t.x), t.y);
}

float bayer4(vec2 p) {
	ivec2 i = ivec2(mod(p, 4.0));
	int index = i.x + i.y * 4;
	int m[16] = int[](0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5);
	return (float(m[index]) + 0.5) / 16.0;
}

void fragment() {
	vec2 pos = floor(world);
	// Manchas: duas escalas, deslocadas do ruído do prado para não coincidirem com ele.
	float n = 0.7 * patch(pos / patch_size + vec2(37.0, 11.0)) + 0.3 * patch(pos / (patch_size * 0.4) + vec2(5.0, 71.0));
	float threshold = 1.0 - coverage;
	float a = clamp((n - threshold) / edge + 0.5, 0.0, 1.0);
	if (a < bayer4(pos)) {
		discard;
	}
	float tone = floor((0.74 * patch(pos / 85.0) + 0.26 * patch(pos / 24.0)) * 12.0) / 11.0;
	COLOR.rgb *= mix(vec3(0.78, 0.89, 0.86), vec3(1.13, 1.07, 0.94), tone);
}
