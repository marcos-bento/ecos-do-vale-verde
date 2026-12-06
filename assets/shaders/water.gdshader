// Água viva nas camadas "Agua" e "AguaFunda" (atlas por posição; um material por camada, cada um com o seu miolo).
// Pixels de alfa 255 são miolo: redesenhados a partir do bloco contínuo da água, lido em coordenada de mundo,
// então emendam entre as peças em qualquer deslocamento. Pixels de alfa menor (252: margem) ficam parados.
// Todo deslocamento é em texel inteiro, para não borrar a pixel art.
// Arte 2x (28/11): texel = 2 (dois texels por px do mundo) e water_tex com "frames" quadros lado a lado,
// trocados a "fps" quadros por segundo (0→1→2→3→0). Com texel = 1 e frames = 1 é a água 1x de antes.
shader_type canvas_item;

uniform sampler2D water_tex : repeat_enable, filter_nearest;
uniform float texel = 1.0;
uniform int frames = 1;
uniform float fps = 4.0;
// Deriva da textura principal, em px do mundo por segundo.
uniform vec2 drift = vec2(1.5, 0.5);
// Ondulação horizontal de cada linha: amplitude (px), comprimento (px) e velocidade.
uniform float wave_amp = 1.0;
uniform float wave_length = 18.0;
uniform float wave_speed = 1.6;
// Segunda camada, só com os reflexos claros, andando em outra direção: cria o cintilado ao cruzar a primeira.
uniform vec2 glint_drift = vec2(-2.5, 1.0);
uniform float glint_threshold = 0.06;

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float luma(vec3 c) {
	return dot(c, vec3(0.3, 0.55, 0.15));
}

// p em texels da arte. Repete dentro do quadro atual (cada quadro é um bloco contínuo sem emenda).
vec3 water_at(vec2 p, float frame) {
	vec2 size = vec2(textureSize(water_tex, 0));
	vec2 cell = vec2(size.x / float(frames), size.y);
	vec2 local = mod(p, cell);
	return texture(water_tex, (local + vec2(frame * cell.x, 0.0) + 0.5) / size).rgb;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a > 0.998) {
		vec2 p = floor(world * texel);
		float frame = frames > 1 ? mod(floor(TIME * fps), float(frames)) : 0.0;
		float wave = floor(sin(floor(world.y) * 6.2832 / wave_length + TIME * wave_speed) * wave_amp + 0.5) * texel;
		vec3 base = water_at(p + floor(TIME * drift) * texel + vec2(wave, 0.0), frame);
		// Deslocamento fixo grande para os reflexos das duas camadas não coincidirem.
		vec3 glint = water_at(p + floor(TIME * glint_drift) * texel + vec2(61.0, 37.0) * texel - vec2(wave, 0.0), frame);
		COLOR.rgb = luma(glint) > luma(base) + glint_threshold ? glint : base;
	}
}
