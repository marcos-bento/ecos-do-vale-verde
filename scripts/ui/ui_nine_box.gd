## Moldura 9-patch desenhada em escala (06/12): a arte da interface tradicional é 2x (painel 128x128,
## botões 128x40), e a tela lógica do jogo é 640x360. O StyleBoxTexture do Godot desenha as bordas no
## tamanho de origem (24 px de moldura seria pesado demais); aqui o recorte continua nas coordenadas da
## textura (margens do contrato do Codex) e o desenho sai em draw_scale (0,5), com a nitidez da arte 2x.
## Cantos fixos, bordas e centro esticados.
class_name UiNineBox
extends StyleBox

@export var texture: Texture2D
## Margens do recorte em px da textura: esquerda, cima, direita, baixo.
@export var source_margins := Vector4(24, 24, 24, 24)
@export var draw_scale := 0.5
@export var modulate := Color.WHITE


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	if texture == null:
		return
	var k := draw_scale
	RenderingServer.canvas_item_add_set_transform(to_canvas_item, Transform2D(0.0, Vector2(k, k), 0.0, rect.position))
	RenderingServer.canvas_item_add_nine_patch(to_canvas_item, Rect2(Vector2.ZERO, rect.size / k), Rect2(Vector2.ZERO, texture.get_size()),
			texture.get_rid(), Vector2(source_margins.x, source_margins.y), Vector2(source_margins.z, source_margins.w),
			RenderingServer.NINE_PATCH_STRETCH, RenderingServer.NINE_PATCH_STRETCH, true, modulate)
	RenderingServer.canvas_item_add_set_transform(to_canvas_item, Transform2D.IDENTITY)


## Tamanho mínimo desenhado: os dois cantos de cada eixo, na escala de desenho.
func corner_size() -> Vector2:
	return Vector2(source_margins.x + source_margins.z, source_margins.y + source_margins.w) * draw_scale
