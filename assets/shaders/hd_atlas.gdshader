// Atlas 2x sem mudar a grade: a camada continua com o TileSet 1x (células de 32 px, colisão, coordenadas
// e map_to_local iguais), mas cada peça é desenhada lendo a mesma posição (UV) da folha 2x, que tem o
// mesmo layout com o dobro do tamanho. Como a tela é ampliada 2x, os texels a mais aparecem.
// A cor do vértice (modulate da camada) é mantida; a luz 2D continua funcionando normalmente.
shader_type canvas_item;

uniform sampler2D hd_tex : filter_nearest;

varying vec4 tint;

void vertex() {
	tint = COLOR;
}

void fragment() {
	COLOR = texture(hd_tex, UV) * tint;
}
