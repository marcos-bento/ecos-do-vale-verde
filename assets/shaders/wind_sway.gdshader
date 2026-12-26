// Vento na vegetação (flores, folhagens, copas). O sprite tem a origem na base (ver _sprite no build_farm.gd):
// a base fica presa e o topo se inclina. Deslocamento do topo arredondado para pixel inteiro.
// Fase vinda da posição no mundo, para plantas vizinhas não balançarem juntas.
shader_type canvas_item;

// Balanço contínuo: amplitude do topo (px) e velocidade.
uniform float sway_px = 1.0;
uniform float sway_speed = 2.0;
// Rajada: uma frente que atravessa o mapa da esquerda para a direita a cada gust_period segundos,
// inclinando a vegetação para a direita por onde passa.
uniform float gust_px = 1.5;
uniform float gust_period = 12.0;
uniform float gust_speed = 140.0;
// Largura da rajada (px de mundo).
uniform float gust_width = 180.0;
// Empurrão de quem passa encostado (px de mundo; FoliageFx anima e volta a 0).
uniform float push_px = 0.0;

void vertex() {
	if (VERTEX.y < 0.0) { // só os vértices de cima; os da base (y = 0) ficam presos
		vec2 base = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;
		float phase = base.x * 0.071 + base.y * 0.137;
		float sway = sin(TIME * sway_speed + phase) * sway_px;
		float behind = mod(TIME * gust_speed - base.x, gust_period * gust_speed);
		float gust = behind < gust_width ? sin(behind / gust_width * PI) * gust_px : 0.0;
		// Em px do mundo: a copa 2x (escala 0,5) balança o mesmo tanto que a 1x.
		float k = max(length(MODEL_MATRIX[0].xy), 0.001);
		VERTEX.x += floor(sway + gust + push_px + 0.5) / k;
	}
}
