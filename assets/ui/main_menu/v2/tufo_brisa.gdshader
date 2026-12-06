// Brisa nos tufos do menu (06/12): a base fica presa e só a parte de cima (60%) balança, deslocando a
// leitura da textura (UV), sem arredondar em pixels inteiros (nada de saltos) e com amostragem suave.
// sway: deslocamento máximo em UV (o script converte px de tela -> UV pelo tamanho do tufo).
shader_type canvas_item;

uniform float sway = 0.006;
uniform float period = 5.5;
uniform float phase = 0.0;
// Rajada rara: um pico curto a cada ~gust_period segundos, somando gust_boost ao balanço.
uniform float gust_period = 17.0;
uniform float gust_boost = 0.6;
// Linha da base na textura (252/256) e altura da parte que balança (60% de cima).
uniform float base_line = 0.984;
uniform float bend_part = 0.6;

void fragment() {
	float from_base = clamp((base_line - UV.y) / (base_line * bend_part), 0.0, 1.0);
	float weight = from_base * from_base;
	float t = TIME + phase;
	float gust = pow(max(0.0, sin(t * 6.2831853 / gust_period)), 24.0) * gust_boost;
	float offset = sin(t * 6.2831853 / period) * sway * (1.0 + gust) * weight;
	COLOR = texture(TEXTURE, vec2(UV.x - offset, UV.y));
}
