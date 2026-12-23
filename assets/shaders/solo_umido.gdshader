// Terra arada (23/12): manchas suaves de ruído no tom, em coordenadas do mundo, para a terra
// (seca ou molhada) não ficar lisa nem com blocos por célula. O tom de cada passada vem no COLOR.
shader_type canvas_item;

uniform sampler2D noise : repeat_enable, filter_linear;
uniform float noise_scale = 0.012;
uniform float amount = 0.14;

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec4 c = COLOR; // já vem com a textura e o tom da passada
	float n = texture(noise, world * noise_scale).r;
	float fine = texture(noise, world * noise_scale * 4.3 + vec2(0.37, 0.71)).r;
	c.rgb *= 1.0 + ((n - 0.5) * 2.0 * amount) + (fine - 0.5) * amount * 0.6;
	COLOR = c;
}
