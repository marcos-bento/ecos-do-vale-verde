// Brisa do menu: sementes de dente-de-leão e folhinhas atravessando a tela devagar da esquerda para a
// direita, subindo e descendo de leve (duas senoides por partícula). Nascem numa faixa vertical na
// borda esquerda (o emissor fica fora da tela). A textura tem 2 quadros (semente, folha): o quadro sai
// de CUSTOM.z, que o CanvasItemMaterial lê com particles_animation ligado.
shader_type particles;

// Meia altura da faixa onde nascem (px).
uniform float band = 70.0;
uniform float speed_min = 16.0;
uniform float speed_max = 32.0;
// Oscilação vertical (px) e quão rápido ela vai e volta.
uniform float bob = 6.0;
uniform float bob_speed = 1.2;
// Escala inteira, para o pixel da semente bater com o da arte (2x).
uniform float pixel_scale = 2.0;
// Fração de sementes (o resto são folhinhas).
uniform float seed_ratio = 0.65;

uint hash(uint x) {
	x = ((x >> uint(16)) ^ x) * uint(73244475);
	x = ((x >> uint(16)) ^ x) * uint(73244475);
	return (x >> uint(16)) ^ x;
}

float rnd(inout uint state) {
	state = hash(state);
	return float(state) / 4294967295.0;
}

void start() {
	uint state = hash(NUMBER + hash(RANDOM_SEED));
	if (RESTART_POSITION) {
		TRANSFORM = EMISSION_TRANSFORM;
		TRANSFORM[3].y += (rnd(state) * 2.0 - 1.0) * band;
	}
	if (RESTART_VELOCITY) {
		VELOCITY = vec3(mix(speed_min, speed_max, rnd(state)), 0.0, 0.0);
	}
	TRANSFORM[0].xyz = vec3(pixel_scale, 0.0, 0.0);
	TRANSFORM[1].xyz = vec3(0.0, pixel_scale, 0.0);
	CUSTOM.x = 0.0;                                   // idade (s)
	CUSTOM.y = rnd(state) * 6.2831;                   // fase do sobe e desce
	CUSTOM.z = rnd(state) < seed_ratio ? 0.0 : 0.5;   // quadro: semente ou folha
	CUSTOM.w = TRANSFORM[3].y;                        // altura de origem
	float warm = rnd(state);
	COLOR = mix(vec4(1.0, 0.98, 0.9, 1.0), vec4(1.0, 0.9, 0.62, 1.0), warm);
}

void process() {
	CUSTOM.x += DELTA;
	float t = clamp(CUSTOM.x / LIFETIME, 0.0, 1.0);
	float wave = sin(CUSTOM.x * bob_speed + CUSTOM.y) + 0.5 * sin(CUSTOM.x * bob_speed * 0.43 + CUSTOM.y * 2.0);
	TRANSFORM[3].x += VELOCITY.x * DELTA;
	TRANSFORM[3].y = CUSTOM.w + floor(wave * bob + 0.5);
	COLOR.a = smoothstep(0.0, 0.06, t) * (1.0 - smoothstep(0.88, 1.0, t)) * 0.95;
}
