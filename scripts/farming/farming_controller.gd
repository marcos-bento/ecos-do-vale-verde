## Valida ações de cultivo no grid, altera o GameState e mantém o SoilVisual em dia.
## Não grava save: só o estado da sessão.
class_name FarmingController
extends Node

enum Outcome { OK, NOT_PLANTABLE, ALREADY_TILLED, NO_ENERGY }

const OUTCOME_MESSAGES := {
	Outcome.OK: "Terra arada.",
	Outcome.NOT_PLANTABLE: "Não dá para arar aqui.",
	Outcome.ALREADY_TILLED: "Esta terra já está arada.",
	Outcome.NO_ENERGY: "Sem energia para arar.",
}

## Custo temporário (plano §3.1).
@export var till_energy_cost: int = 2
## Tile do atlas usado para terra arada no SoilVisual.
@export var tilled_atlas_coords: Vector2i = Vector2i(0, 2)

@onready var farm: FarmMap = get_parent()
# Referência direta: o _ready do FarmMap (pai) roda depois do nosso.
@onready var soil: TileMapLayer = farm.get_node("SoilVisual")


func _ready() -> void:
	GameState.farm_tile_changed.connect(_on_farm_tile_changed)
	GameState.state_replaced.connect(rebuild_visuals)
	rebuild_visuals()


## Enxada: valida tudo antes de gastar energia.
func try_till(cell: Vector2i) -> Outcome:
	if not farm.is_plantable(cell):
		return Outcome.NOT_PLANTABLE
	if GameState.is_tilled(_map_id(), cell):
		return Outcome.ALREADY_TILLED
	if not GameState.spend_energy(till_energy_cost):
		return Outcome.NO_ENERGY
	GameState.set_tilled(_map_id(), cell)
	return Outcome.OK


static func message_for(outcome: Outcome) -> String:
	return OUTCOME_MESSAGES.get(outcome, "")


## Reconstrói o visual inteiro a partir do GameState (ao entrar no mapa, Novo Jogo e load).
func rebuild_visuals() -> void:
	soil.clear()
	for cell: Vector2i in GameState.get_farm_cells(_map_id()):
		_update_cell(cell)


func _on_farm_tile_changed(map_id: String, cell: Vector2i) -> void:
	if map_id == _map_id():
		_update_cell(cell)


func _update_cell(cell: Vector2i) -> void:
	if GameState.is_tilled(_map_id(), cell):
		soil.set_cell(cell, 0, tilled_atlas_coords)
	else:
		soil.erase_cell(cell)


func _map_id() -> String:
	return String(farm.map_id)
