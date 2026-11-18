// Água viva nas camadas "Agua" e "AguaFunda" (atlas por posição; um material por camada, cada um com o seu miolo).
// Pixels de alfa 255 são miolo: redesenhados a partir do bloco contínuo da água, lido em coordenada de mundo,
// então emendam entre as peças em qualquer deslocamento. Pixels de alfa menor (252: margem) ficam parados.
// Todo deslocamento é em pixel inteiro, para não borrar a pixel art.
shader_type canvas_item;

uniform sampler2D water_tex : repeat_enable, filter_nearest;
// Deriva da textura principal, em px por segundo.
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

vec3 water_at(vec2 p) {
	return texture(water_tex, (p + 0.5) / vec2(textureSize(water_tex, 0))).rgb;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a > 0.998) {
		vec2 p = floor(world);
		float wave = floor(sin(p.y * 6.2832 / wave_length + TIME * wave_speed) * wave_amp + 0.5);
		vec3 base = water_at(p + floor(TIME * drift) + vec2(wave, 0.0));
		// Deslocamento fixo grande para os reflexos das duas camadas não coincidirem.
		vec3 glint = water_at(p + floor(TIME * glint_drift) + vec2(61.0, 37.0) - vec2(wave, 0.0));
		COLOR.rgb = luma(glint) > luma(base) + glint_threshold ? glint : base;
	}
}
