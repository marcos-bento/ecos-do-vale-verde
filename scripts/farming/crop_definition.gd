## Dados estáticos de uma cultura. O progresso de cada planta fica no GameState.
class_name CropDefinition
extends Resource

@export var id: String
@export var display_name: String
@export_range(1, 30) var growth_days_required: int = 2
@export var seed_item_id: String
@export var harvest_item_id: String
@export_range(1, 99) var harvest_quantity: int = 1
## Tira horizontal com um quadro de 32 px por estágio; o último é a planta madura.
@export var stages_texture: Texture2D
@export_range(2, 16) var stage_count: int = 3
## Estações em que cresce (Pacote I): "spring", "summer", "autumn", "winter". Fora delas não se planta,
## e o que estiver plantado morre na virada da estação.
@export var seasons: PackedStringArray = ["spring"]
## Volta a produzir: depois da colheita a planta fica e amadurece de novo em regrow_days dias regados
## (0 = colhe uma vez e sai).
@export_range(0, 30) var regrow_days: int = 0


func grows_in(season: String) -> bool:
	return seasons.has(season)


func is_mature(growth_days: int) -> bool:
	return growth_days >= growth_days_required


## Estágio proporcional ao progresso; só a planta madura usa o último quadro.
func stage_for(growth_days: int) -> int:
	if is_mature(growth_days):
		return stage_count - 1
	return maxi(growth_days, 0) * (stage_count - 1) / growth_days_required
