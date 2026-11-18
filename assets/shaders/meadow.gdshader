shader_type canvas_item;
varying vec2 world;
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}
float seed(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}
float patch(vec2 p) {
	vec2 cell = floor(p);
	vec2 t = smoothstep(vec2(0.0), vec2(1.0), fract(p));
	return mix(mix(seed(cell), seed(cell + vec2(1, 0)), t.x),
		mix(seed(cell + vec2(0, 1)), seed(cell + vec2(1, 1)), t.x), t.y);
}
void fragment() {
	vec2 pos = floor(world);
	float tone = floor((0.74 * patch(pos / 85.0) + 0.26 * patch(pos / 24.0)) * 12.0) / 11.0;
	COLOR.rgb *= mix(vec3(0.78, 0.89, 0.86), vec3(1.13, 1.07, 0.94), tone);
}
