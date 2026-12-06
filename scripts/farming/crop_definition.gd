## Dados estáticos de uma cultura. O progresso de cada planta fica no GameState.
class_name CropDefinition
extends Resource

@export var id: String
@export var display_name: String
@export_range(1, 30) var growth_days_required: int = 2
@export var seed_item_id: String
@export var harvest_item_id: String
@export_range(1, 99) var harvest_quantity: int = 1
## Tira horizontal com um quadro de 32 px por estágio; o último é a planta madura (arte 1x).
@export var stages_texture: Texture2D
@export_range(2, 16) var stage_count: int = 3
## Arte em densidade 2x (opcional): mesma ordem de estágios, quadros de 64 px de largura, raiz na
## linha ROOT_LINE_2X e centro em x = 32; desenhada em escala 0.5. Sem ela, usa stages_texture.
@export var stages_texture_2x: Texture2D
## Estações em que cresce (Pacote I): "spring", "summer", "autumn", "winter". Fora delas não se planta,
## e o que estiver plantado morre na virada da estação.
@export var seasons: PackedStringArray = ["spring"]
## Volta a produzir: depois da colheita a planta fica e amadurece de novo em regrow_days dias regados
## (0 = colhe uma vez e sai).
@export_range(0, 30) var regrow_days: int = 0
## Lavoura nova: trepadeira (feijão-de-vara, maracujá). Cresce numa vara e bloqueia a passagem pela
## célula enquanto estiver plantada — o jogador precisa planejar os corredores.
@export var trellis := false
## Aguenta geada? Planta não resistente e sem palha, num dia de geada, fica marcada e a colheita sai
## sem qualidade (prata/ouro). As de inverno resistem; mandioca e morango-de-inverno não.
@export var frost_hardy := true


## Raiz da arte 2x (linha do quadro, em pixels da textura) e onde ela pousa na célula: 14 px de tela
## abaixo do centro, a mesma linha de chão das folhas 1x (raiz na linha 30 de 32).
const ROOT_LINE_2X := 94
const ROOT_BELOW_CENTER := 14.0
const SCALE_2X := 0.5


## Monta o desenho da planta numa célula (cell_center = centro da célula, no espaço do pai). A arte
## 2x fica com a origem na raiz: o pulinho e o balanço (FarmFx) giram a partir do chão.
func setup_sprite(sprite: Sprite2D, cell_center: Vector2) -> void:
	if stages_texture_2x != null:
		sprite.texture = stages_texture_2x
		sprite.hframes = stage_count
		sprite.scale = Vector2.ONE * SCALE_2X
		sprite.offset = Vector2(0, stages_texture_2x.get_height() / 2.0 - ROOT_LINE_2X)
		sprite.position = cell_center + Vector2(0, ROOT_BELOW_CENTER)
	else:
		sprite.texture = stages_texture
		sprite.hframes = stage_count
		sprite.scale = Vector2.ONE
		sprite.offset = Vector2.ZERO
		sprite.position = cell_center
	sprite.set_meta("fx_base_scale", sprite.scale)


## Tamanho de um estágio na tela (32x32 na arte 1x; 32x48 na 2x).
func stage_size() -> Vector2:
	var texture := stages_texture_2x if stages_texture_2x != null else stages_texture
	if texture == null:
		return Vector2.ZERO
	var scale := SCALE_2X if stages_texture_2x != null else 1.0
	return Vector2(texture.get_width() / float(stage_count), texture.get_height()) * scale


func grows_in(season: String) -> bool:
	return seasons.has(season)


func is_mature(growth_days: int) -> bool:
	return growth_days >= growth_days_required


## Estágio proporcional ao progresso; só a planta madura usa o último quadro.
func stage_for(growth_days: int) -> int:
	if is_mature(growth_days):
		return stage_count - 1
	return maxi(growth_days, 0) * (stage_count - 1) / growth_days_required
