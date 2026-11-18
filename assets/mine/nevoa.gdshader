// Névoa da mina: duas camadas de ruído (fbm) em coordenadas do mundo, andando devagar em direções
// diferentes. Fica por baixo da escuridão, então só aparece onde há luz (perto da lanterna e da
// Pedra Luminosa), como poeira suspensa no ar.
shader_type canvas_item;

uniform vec2 map_px = vec2(960.0, 640.0);
uniform vec4 tint : source_color = vec4(0.78, 0.76, 0.82, 1.0);
uniform float density = 0.42;
uniform float speed = 1.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise(p);
		p = p * 2.03 + vec2(17.0, 9.0);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 world = UV * map_px / 96.0;
	float t = TIME * speed;
	float a = fbm(world + vec2(t * 0.11, t * 0.04));
	float b = fbm(world * 1.7 - vec2(t * 0.07, -t * 0.09) + vec2(5.2, 1.3));
	float fog = smoothstep(0.38, 0.72, a * 0.6 + b * 0.5);
	// Faixas: a névoa em degraus, como o resto da pixel art.
	fog = floor(fog * 6.0 + 0.5) / 6.0;
	COLOR = vec4(tint.rgb, fog * density);
}
