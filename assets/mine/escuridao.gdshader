// Escuridão da mina (multiplica a tela): só enxerga o que a lanterna alcança e o que está à vista
// do jogador. A visão (o que não está atrás de rocha) vem de uma textura por célula (vis_*), calculada
// em MineLighting; a luz fixa (Pedra Luminosa, geradores, lampiões) vem de light_tex. A lanterna é
// um círculo perto do jogador e um cone mais longo para onde ele olha, com tremor de chama e
// faixas suaves (cara de pixel art).
shader_type canvas_item;
render_mode blend_mul, unshaded;

uniform sampler2D vis_old : filter_linear, hint_default_black;
uniform sampler2D vis_new : filter_linear, hint_default_black;
uniform float vis_mix = 1.0;
uniform sampler2D light_tex : filter_linear, hint_default_black;
uniform vec2 map_px = vec2(960.0, 640.0);
uniform vec2 player_px = vec2(0.0);
uniform vec2 facing = vec2(0.0, 1.0);
uniform float flicker = 1.0;
uniform float near_cells = 2.6;
uniform float cone_cells = 7.5;
uniform vec3 lamp_color : source_color = vec3(1.0, 0.86, 0.66);
uniform vec3 ambient : source_color = vec3(0.045, 0.04, 0.07);
uniform vec3 memory : source_color = vec3(0.07, 0.065, 0.1);
uniform float bands = 9.0;

void fragment() {
	vec2 world = UV * map_px;
	vec2 to = world - player_px;
	float d = length(to) / 32.0;
	float near = 1.0 - smoothstep(0.4, near_cells * flicker, d);
	float along = dot(normalize(to + vec2(0.0001)), normalize(facing));
	float cone = smoothstep(0.62, 0.9, along) * (1.0 - smoothstep(1.5, cone_cells * flicker, d));
	float lamp = max(near, cone * 0.85);
	lamp = floor(lamp * bands + 0.5) / bands;
	vec4 vis = mix(texture(vis_old, UV), texture(vis_new, UV), vis_mix);
	float seen = vis.r;
	float remembered = vis.g;
	vec3 light = ambient + memory * remembered + lamp_color * lamp * seen + texture(light_tex, UV).rgb;
	COLOR = vec4(min(light, vec3(1.0)), 1.0);
}
