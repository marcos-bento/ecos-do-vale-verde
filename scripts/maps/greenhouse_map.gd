## Estufa por dentro (C2): sala de vidro com canteiros. Planta-se qualquer semente em qualquer estação
## e nada morre na virada; a chuva de fora não rega (a rega é sempre manual aqui dentro).
## A sala é montada em código (piso, paredes, colisão, canteiros, porta e entrada), sem tileset novo:
## usa o tileset dos interiores para o piso e o da fazenda para a terra arada.
class_name GreenhouseMap
extends GameMap

const SIZE := Vector2i(12, 9)
## Canteiros: onde a enxada ara.
const BEDS := Rect2i(2, 2, 8, 4)
const DOOR_CELL := Vector2i(6, 8)
const ENTRY_CELL := Vector2i(6, 7)
const INTERIOR_TILESET := preload("res://assets/tilesets/interior_tileset.tres")
const FARM_TILESET := preload("res://assets/tilesets/farm_tileset.tres")
const FLOOR := Vector2i(1, 0)
const BED_FLOOR := Vector2i(3, 0)
const WALL := Vector2i(1, 1)
const DOORMAT := Vector2i(3, 1)
const COLLIDER := Vector2i(3, 2)
## Fundo pintado da estufa (arte 2× do Codex, a 0,5 a partir da origem): estrutura de madeira, vidro
## verde, piso de pedra e o canteiro contínuo alinhado a BEDS. O piso do tileset fica só como mapa
## lógico (invisível); terra arada e plantas continuam por cima (SoilVisual e CropsVisual).
const BACKDROP := preload("res://assets/interior/estufa_fundo_2x.png")

var farming_controller: FarmingController


func _init() -> void:
	map_id = &"greenhouse"
	display_name = "Estufa"
	var ground_layer := TileMapLayer.new()
	ground_layer.name = "Ground"
	ground_layer.tile_set = INTERIOR_TILESET
	add_child(ground_layer)
	var obstacle_layer := TileMapLayer.new()
	obstacle_layer.name = "Obstacles"
	obstacle_layer.tile_set = INTERIOR_TILESET
	obstacle_layer.visible = false
	add_child(obstacle_layer)
	for x in SIZE.x:
		for y in SIZE.y:
			var cell := Vector2i(x, y)
			var border := x == 0 or y == 0 or x == SIZE.x - 1 or y == SIZE.y - 1
			var tile := WALL if y == 0 else (BED_FLOOR if BEDS.has_point(cell) else FLOOR)
			if cell == DOOR_CELL:
				tile = DOORMAT
			ground_layer.set_cell(cell, 0, tile)
			if border:
				obstacle_layer.set_cell(cell, 0, COLLIDER)
	ground_layer.visible = false
	var art := Sprite2D.new()
	art.name = "FundoEstufa"
	art.texture = BACKDROP
	art.centered = false
	art.scale = Vector2(0.5, 0.5)
	add_child(art)
	var soil_layer := TileMapLayer.new()
	soil_layer.name = "SoilVisual"
	soil_layer.tile_set = FARM_TILESET
	soil_layer.collision_enabled = false
	add_child(soil_layer)
	var crops := Node2D.new()
	crops.name = "CropsVisual"
	add_child(crops)
	var entries := Node2D.new()
	entries.name = "Entries"
	add_child(entries)
	var entry := Marker2D.new()
	entry.name = "porta"
	entry.position = Vector2(ENTRY_CELL) * 32.0 + Vector2(16, 16)
	entries.add_child(entry)
	var holder := Node2D.new()
	holder.name = "Interactables"
	add_child(holder)
	var door := Interactable.new()
	door.name = "Porta"
	door.kind = Interactable.Kind.DOOR
	door.display_name = "Porta"
	door.cells.assign([DOOR_CELL])
	door.target_map = "farm"
	door.target_entry = "porta_estufa"
	door.position = Vector2(DOOR_CELL) * 32.0 + Vector2(16, 16)
	holder.add_child(door)
	farming_controller = FarmingController.new()
	farming_controller.name = "FarmingController"
	add_child(farming_controller)


func is_plantable(cell: Vector2i) -> bool:
	return BEDS.has_point(cell)


func get_farming() -> FarmingController:
	return farming_controller
