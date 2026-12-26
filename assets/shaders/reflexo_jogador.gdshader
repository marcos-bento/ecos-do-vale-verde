// Reflexo do jogador (scripts/fx/player_reflection.gd): o mesmo quadro que está na tela, já invertido pelo nó,
// recortado pela água de verdade (máscara), ondulando de leve e sumindo com a distância dos pés.
shader_type canvas_item;

// Máscara: textura da água (o riacho) ou o quadro atual da poça, no retângulo que ela ocupa no mundo.
uniform sampler2D mask_tex : filter_nearest, repeat_disable;
uniform bool mask_on = false;
uniform vec4 mask_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 mask_grid = vec2(1.0, 1.0);
uniform vec2 mask_cell = vec2(0.0, 0.0);
uniform bool mask_flip = false;
// Alfa mínimo da parte molhada: na poça, a borda seca, a sombra e as folhas ficam abaixo de 0,8.
uniform float mask_min = 0.5;
// Quanto o reflexo cede nos brilhos e respingos claros da máscara.
uniform float keep_glints = 0.0;

// Folha do personagem: grade de quadros e quanto vale 1 px do mundo em UV.
uniform vec2 sheet_grid = vec2(1.0, 1.0);
uniform float uv_per_px = 0.01;

uniform float feet_y = 0.0;
uniform float fade_px = 40.0;
uniform float strength = 0.5;
uniform float wave_px = 1.0;
uniform vec3 tint = vec3(0.62, 0.82, 0.9);

varying vec2 world;

void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	float far = max(world.y - feet_y, 0.0);
	float wet = 1.0;
	vec2 m = (world - mask_rect.xy) / mask_rect.zw;
	if (m.x < 0.0 || m.y < 0.0 || m.x >= 1.0 || m.y >= 1.0) {
		wet = 0.0;
	} else if (mask_on) {
		if (mask_flip) {
			m.x = 1.0 - m.x;
		}
		vec4 water = texture(mask_tex, (mask_cell + m) / mask_grid);
		wet = step(mask_min, water.a);
		wet *= 1.0 - keep_glints * smoothstep(0.5, 0.75, dot(water.rgb, vec3(0.299, 0.587, 0.114)));
	}
	// Ondulação em faixas de meio pixel (a arte é 2x), mais forte longe dos pés.
	float row = floor(world.y * 2.0) / 2.0;
	float amount = wave_px * clamp(far / 12.0, 0.25, 1.0);
	float shift = floor(sin(row * 0.6 - TIME * 2.6) * amount * 2.0 + 0.5) / 2.0;
	vec2 uv = UV + vec2(shift * uv_per_px, 0.0);
	if (floor(uv.x * sheet_grid.x) != floor(UV.x * sheet_grid.x)) {
		wet = 0.0; // não puxa o quadro vizinho da folha
	}
	vec4 art = texture(TEXTURE, uv);
	float fade = 1.0 - smoothstep(fade_px * 0.25, fade_px, far);
	COLOR = vec4(art.rgb * tint, art.a * wet * fade * strength);
}
