// Vento no gramado do menu: entorta só a parte de cima da textura (a base fica presa no chão).
// Cada linha de pixels da grama é lida um pouco deslocada para o lado; o deslocamento cresce para
// o topo (1.0 - UV.y) e é arredondado para pixels inteiros da textura, então continua pixel art.
// Duas senoides combinadas dão o balanço; uma "rajada" passa pelo campo de tempos em tempos.
// A camada precisa de texture_repeat ligado (a grama emenda dos lados).
shader_type canvas_item;

// Balanço máximo em pixels da textura, no topo da camada.
uniform float amplitude : hint_range(0.0, 12.0) = 3.0;
// Velocidade do balanço.
uniform float speed : hint_range(0.0, 8.0) = 1.6;
// Quantas ondas cabem por pixel na horizontal (ondas mais curtas = moitas balançando separadas).
uniform float frequency : hint_range(0.0, 0.5) = 0.045;
// Defasagem entre camadas, para não balançarem juntas.
uniform float phase = 0.0;
// Curvatura: 1 = deslocamento linear; 2 = só as pontas mexem bastante.
uniform float bend : hint_range(0.5, 4.0) = 1.8;
// Rajada: uma faixa de vento mais forte atravessando da esquerda para a direita.
uniform float gust_strength : hint_range(0.0, 12.0) = 2.5;
uniform float gust_speed : hint_range(0.0, 2.0) = 0.35;
uniform float gust_width : hint_range(0.001, 0.1) = 0.012;
// Largura do campo em pixels da textura que a rajada atravessa antes de recomeçar.
uniform float field_width = 700.0;
// Até que altura (0 = topo, 1 = base) o vento chega; abaixo disso nada mexe.
uniform float root_line : hint_range(0.0, 1.0) = 1.0;

// A cor de "modulate" do nó (no fragment, COLOR já vem multiplicado pela textura).
varying vec4 tint;

void vertex() {
	tint = COLOR;
}

float wind(float px, float row) {
	float t = TIME * speed + phase;
	float sway = sin(t + px * frequency) * 0.65 + sin(t * 0.47 + px * frequency * 0.53 + phase * 1.7) * 0.35;
	// A rajada anda pelo campo; a grama "deita" para a direita quando ela passa.
	float front = fract(TIME * gust_speed * 0.1 + phase * 0.05) * (field_width + 400.0) - 200.0;
	float gust = exp(-pow((px - front) * gust_width, 2.0) * 6.0);
	float height = pow(clamp((root_line - row) / max(root_line, 0.001), 0.0, 1.0), bend);
	return (sway * amplitude + gust * gust_strength) * height;
}

void fragment() {
	vec2 texel = TEXTURE_PIXEL_SIZE;
	// Linha e coluna do pixel da textura (UV.x passa de 1 quando a camada repete na horizontal).
	vec2 pixel = floor(UV / texel);
	float row = (pixel.y + 0.5) * texel.y;
	float offset = floor(wind(pixel.x, row) + 0.5);
	vec2 uv = (pixel + vec2(-offset, 0.0) + 0.5) * texel;
	COLOR = texture(TEXTURE, uv) * tint;
}
