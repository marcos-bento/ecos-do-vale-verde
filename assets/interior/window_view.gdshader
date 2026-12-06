shader_type canvas_item;

// Vista de fora pelas janelas dos interiores (WindowView). Desenhado por cima da arte da janela,
// só nos pixels de vidro da máscara (R = vidro, G = céu). A paisagem pintada é recolorida pela hora
// (mesma cor do mundo lá fora), pelo clima (céu cinza, chuva escorrendo, neve caindo, geada) e à
// noite fica escura, com estrelas quando o céu está limpo.

uniform sampler2D glass_mask : filter_nearest;
// Cor da luz lá fora agora (DayNight: amanhecer rosado, dia branco, fim de tarde dourado...).
uniform vec3 outside_tint = vec3(1.0);
// 0 de dia, 1 na noite fechada.
uniform float night : hint_range(0.0, 1.0) = 0.0;
// Céu encoberto (nublado, chuva, tempestade, neve).
uniform float overcast : hint_range(0.0, 1.0) = 0.0;
uniform float rain : hint_range(0.0, 1.0) = 0.0;
uniform float snow : hint_range(0.0, 1.0) = 0.0;
uniform float frost : hint_range(0.0, 1.0) = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec4 mask = texture(glass_mask, UV);
	// Só o vidro: fora dele (alfa 0) ou na madeira/cortina (R 0) não desenha nada.
	if (mask.a < 0.5 || mask.r < 0.5) {
		discard;
	}
	vec4 base = texture(TEXTURE, UV);
	vec3 c = base.rgb;
	float sky = mask.g;
	float lum = dot(c, vec3(0.299, 0.587, 0.114));
	vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);

	// Tempo fechado: céu cinza chapado, campo sem cor e mais escuro.
	vec3 grey_sky = vec3(0.64, 0.68, 0.74) * (0.82 + 0.3 * lum);
	vec3 dull_land = mix(c, vec3(lum), 0.6) * vec3(0.74, 0.78, 0.80);
	c = mix(c, mix(dull_land, grey_sky, sky), overcast);
	// Geada: manhã clara, mas tudo meio esbranquiçado e frio.
	c = mix(c, c * vec3(0.88, 0.96, 1.08) + 0.06, frost * 0.7);

	// Luz da hora (a mesma que pinta o mundo lá fora).
	c *= outside_tint;

	// Noite: vidro quase preto azulado, com o contorno da paisagem bem apagado.
	vec3 dark = vec3(0.04, 0.05, 0.11) + c * vec3(0.10, 0.12, 0.20);
	c = mix(c, dark, night);

	// Estrelas no céu limpo à noite (pisca devagar).
	float star = step(0.972, hash(px)) * sky * night * (1.0 - overcast);
	c += vec3(0.80, 0.84, 1.0) * star * (0.55 + 0.45 * sin(TIME * 1.7 + hash(px + 3.1) * 30.0));

	// Chuva: fios verticais descendo pelo vidro, cada coluna no seu ritmo.
	float lane = hash(vec2(px.x, 7.0));
	float drop = fract(px.y / 11.0 - TIME * (1.6 + lane * 1.4) + lane * 5.0);
	float streak = step(0.80, drop) * step(0.45, lane);
	c = mix(c, c + vec3(0.22, 0.25, 0.30) * (1.0 - 0.6 * night), streak * rain);

	// Neve: flocos que descem um pixel por vez.
	float flake = step(0.965, hash(vec2(px.x, floor(px.y - TIME * 5.0 + hash(vec2(px.x, 1.0)) * 40.0))));
	c = mix(c, vec3(0.94, 0.96, 1.0) * (1.0 - 0.65 * night), flake * snow);

	COLOR = vec4(c, base.a);
}
