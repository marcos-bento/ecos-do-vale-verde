## Mapa da fazenda: GameMap com lavoura. A área cultivável vem SOMENTE do custom data "plantable"
## dos tiles do Ground.
class_name FarmMap
extends GameMap

@onready var soil: TileMapLayer = $SoilVisual
@onready var player_spawn: Marker2D = $PlayerSpawn
@onready var farming: FarmingController = $FarmingController


func is_plantable(cell: Vector2i) -> bool:
	if not is_inside(cell) or is_blocked(cell):
		return false
	var data := ground.get_cell_tile_data(cell)
	return data != null and bool(data.get_custom_data("plantable"))


func get_farming() -> FarmingController:
	return farming
