## Base de todo mapa (fazenda, casa, vila, loja): consulta do grid, entradas nomeadas e objetos de Usar.
## Cada mapa tem uma camada Ground (define onde é "dentro") e uma Obstacles (colisão),
## um nó Entries com Marker2D por entrada (ex.: "porta", "cama") e, opcionalmente, Interactables e Warps.
class_name GameMap
extends Node2D

@export var map_id: StringName = &""
## Nome para mensagens (ex.: "Casa").
@export var display_name: String = ""

@onready var ground: TileMapLayer = $Ground
@onready var obstacles: TileMapLayer = $Obstacles

## Vector2i -> Interactable; Vector2i -> Warp.
var _interactables := {}
var _warps := {}


func _ready() -> void:
	for child in _children_of("Interactables"):
		if child is Interactable:
			for cell: Vector2i in (child as Interactable).cells:
				_interactables[cell] = child
	for child in _children_of("Warps"):
		if child is Warp:
			for cell: Vector2i in (child as Warp).cells:
				_warps[cell] = child


func _children_of(holder_name: String) -> Array[Node]:
	var holder := get_node_or_null(holder_name)
	return holder.get_children() if holder != null else ([] as Array[Node])


func world_to_cell(global_pos: Vector2) -> Vector2i:
	return ground.local_to_map(ground.to_local(global_pos))


func cell_to_world(cell: Vector2i) -> Vector2:
	return ground.to_global(ground.map_to_local(cell))


func is_inside(cell: Vector2i) -> bool:
	return ground.get_cell_source_id(cell) != -1


func is_blocked(cell: Vector2i) -> bool:
	return obstacles.get_cell_source_id(cell) != -1


## Só a fazenda tem solo cultivável (custom data "plantable" do TileSet).
func is_plantable(_cell: Vector2i) -> bool:
	return false


## Limites do mapa em coordenadas globais (para a câmera).
func get_world_rect() -> Rect2:
	var used := ground.get_used_rect()
	var tile_size := Vector2(ground.tile_set.tile_size)
	var top_left := ground.to_global(Vector2(used.position) * tile_size)
	return Rect2(top_left, Vector2(used.size) * tile_size)


## Entrada nomeada (Marker2D em Entries), ou null.
func get_entry(entry_id: String) -> Marker2D:
	var holder := get_node_or_null("Entries")
	return holder.get_node_or_null(entry_id) as Marker2D if holder != null else null


## Objeto que responde ao Usar nesta célula, ou null.
func get_interactable(cell: Vector2i) -> Interactable:
	return _interactables.get(cell)


func get_interactable_of_kind(kind: Interactable.Kind) -> Interactable:
	for it: Interactable in _interactables.values():
		if it.kind == kind:
			return it
	return null


## Saída por onde se anda (borda do mapa), ou null.
func get_warp(cell: Vector2i) -> Warp:
	return _warps.get(cell)


## Morador parado nesta célula, ou null.
func get_npc(cell: Vector2i) -> Npc:
	for npc in _children_of("NPCs"):
		if npc is Npc and world_to_cell(npc.global_position) == cell:
			return npc
	return null


func find_npc(npc_id: String) -> Npc:
	for npc in _children_of("NPCs"):
		if npc is Npc and npc.npc_id == npc_id:
			return npc
	return null


## Lavoura do mapa (só a fazenda tem).
func get_farming() -> FarmingController:
	return null
