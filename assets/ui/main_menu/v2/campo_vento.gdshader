// Vento na grama rasteira da paisagem do menu (06/12). Só mexe onde a máscara do campo é clara: abaixo
// da linha das árvores, com transição suave e mais força perto da câmera (perspectiva).
// Dois efeitos, os dois discretos:
//  1. as linhas da grama ondulam na horizontal (a amostra fica na mesma linha, então árvore e céu
//     nunca escorrem para o campo);
//  2. faixas de luz atravessam o campo da esquerda para a direita, como o vento deitando o capim.
shader_type canvas_item;

uniform sampler2D field_mask : filter_linear, hint_default_black;
// 0 = parado (movimento reduzido), 1 = brisa normal.
uniform float strength = 1.0;
// Ondulação máxima, em fração da largura da textura (0,0032 ≈ 6 px na paisagem de 1920).
uniform float sway = 0.0032;
// Brilho máximo das faixas de vento.
uniform float sheen = 0.18;
uniform vec3 sheen_color : source_color = vec3(1.0, 0.93, 0.55);
// Velocidade das faixas (UV por segundo).
uniform float gust_speed = 0.075;

void fragment() {
	float m = texture(field_mask, UV).r * strength;
	vec2 uv = UV;
	vec4 base;
	if (m > 0.001) {
		float t = TIME;
		// Ondas que andam com o vento; a fase muda com a altura para não balançar tudo junto.
		float w = sin(UV.x * 38.0 - t * 2.6 + UV.y * 55.0) * 0.6 + sin(UV.x * 17.0 - t * 1.5 + UV.y * 23.0 + 1.3) * 0.4;
		// Rajada: uma faixa larga e lenta que reforça a ondulação por onde passa.
		float band_pos = fract(UV.x * 0.8 - t * gust_speed + UV.y * 0.9);
		float band = smoothstep(0.0, 0.18, band_pos) * (1.0 - smoothstep(0.18, 0.42, band_pos));
		uv.x += w * sway * m * (0.35 + 0.65 * band);
		base = texture(TEXTURE, uv);
		// Brilho do capim deitado: segue a rajada, com um pouco de textura das ondas.
		float glow = band * (0.75 + 0.25 * w) * sheen * m;
		base.rgb = mix(base.rgb, base.rgb * sheen_color * 1.25, glow);
	} else {
		base = texture(TEXTURE, uv);
	}
	COLOR = base;
}
