// Nuvens do menu andando liso (06/12). O projeto prende tudo ao pixel lógico (snap_2d), e as nuvens andam
// só 1,75 a 3,5 px lógicos por segundo, então pulavam de pixel em pixel. O nó fica no pixel inteiro e a
// fração que falta é feita aqui, deslocando a leitura da textura (filtro linear): o movimento fica contínuo.
// A textura tem margem transparente nas laterais, então o deslocamento (< 1 px lógico) não corta a nuvem.
shader_type canvas_item;

// Fração do pixel lógico (0..1) que a nuvem já andou além da posição do nó, convertida em UV pelo script.
uniform float shift_uv = 0.0;

void fragment() {
	COLOR = texture(TEXTURE, vec2(UV.x - shift_uv, UV.y));
}
