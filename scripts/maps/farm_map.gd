## Mapa da fazenda: consulta do grid (células, obstáculos e área cultivável).
## A área cultivável vem SOMENTE do custom data "plantable" dos tiles do Ground.
class_name FarmMap
extends Node2D

@export var map_id: StringName = &"farm"

@onready var ground: TileMapLayer = $Ground
@onready var soil: TileMapLayer = $SoilVisual
@onready var obstacles: TileMapLayer = $Obstacles
@onready var player_spawn: Marker2D = $PlayerSpawn
@onready var farming: FarmingController = $FarmingController


func world_to_cell(global_pos: Vector2) -> Vector2i:
	return ground.local_to_map(ground.to_local(global_pos))


func cell_to_world(cell: Vector2i) -> Vector2:
	return ground.to_global(ground.map_to_local(cell))


func is_inside(cell: Vector2i) -> bool:
	return ground.get_cell_source_id(cell) != -1


func is_blocked(cell: Vector2i) -> bool:
	return obstacles.get_cell_source_id(cell) != -1


func is_plantable(cell: Vector2i) -> bool:
	if not is_inside(cell) or is_blocked(cell):
		return false
	var data := ground.get_cell_tile_data(cell)
	return data != null and bool(data.get_custom_data("plantable"))


## Limites do mapa em coordenadas globais (para a câmera).
func get_world_rect() -> Rect2:
	var used := ground.get_used_rect()
	var tile_size := Vector2(ground.tile_set.tile_size)
	var top_left := ground.to_global(Vector2(used.position) * tile_size)
	return Rect2(top_left, Vector2(used.size) * tile_size)
