## Fonte da interface com letras bem espaçadas em tamanho pequeno.
## A tela do jogo é 640x360 esticada (stretch "canvas_items"), então um texto de 7 px vira 11, 15 ou 16 px
## de verdade conforme o tamanho da janela. Com o ajuste fino de contorno (hinting) e posição em pixel
## inteiro, o espaço entre letras arredonda errado e aparecem buracos como "A no 1" (testado: nem tirar o
## hinting nem posicionar em quartos de pixel resolve). Esta cópia da fonte padrão usa campo de distância
## multicanal (MSDF): as letras são desenhadas a partir de um molde grande e escaladas na hora, então o
## espaçamento é o da fonte, igual em qualquer tamanho de janela.
class_name UiFont
extends RefCounted

static var _font: FontFile
static var _theme: Theme


static func font() -> FontFile:
	if _font == null:
		_font = (ThemeDB.fallback_font as FontFile).duplicate() as FontFile
		_font.multichannel_signed_distance_field = true
		_font.msdf_pixel_range = 8
		_font.msdf_size = 48
	return _font


## Tema só com a fonte; posto num Control, vale para ele e tudo dentro dele.
static func theme() -> Theme:
	if _theme == null:
		_theme = Theme.new()
		_theme.default_font = font()
	return _theme


## Aplica o tema em cada Control filho direto de um CanvasLayer (que não tem tema próprio).
static func apply_to_layer(layer: CanvasLayer) -> void:
	for child in layer.get_children():
		if child is Control and (child as Control).theme == null:
			(child as Control).theme = theme()
