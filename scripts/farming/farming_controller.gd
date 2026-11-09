## Valida ações de cultivo no grid, altera o GameState e mantém os visuais em dia.
## Não grava save: só o estado da sessão.
class_name FarmingController
extends Node

## Ação concluída (só sucessos), para efeitos visuais e sonoros. crop_id: a cultura envolvida, se houver
## (na colheita o tile já foi limpo quando o sinal sai).
signal action_performed(cell: Vector2i, outcome: Outcome, crop_id: String)

enum Outcome {
	TILLED, PLANTED, WATERED, HARVESTED,
	NOT_PLANTABLE, ALREADY_TILLED, NOT_TILLED, OCCUPIED, NO_SEED,
	ALREADY_WATERED, ALREADY_MATURE, NOT_MATURE, NO_CROP, NO_ENERGY, NOTHING_EQUIPPED,
}
enum Action { NONE, TILL, PLANT, WATER, HARVEST }

const OUTCOME_MESSAGES := {
	Outcome.TILLED: "Terra arada.",
	Outcome.PLANTED: "Semente plantada.",
	Outcome.WATERED: "Terra regada.",
	Outcome.HARVESTED: "Colheita feita!",
	Outcome.NOT_PLANTABLE: "Não dá para arar aqui.",
	Outcome.ALREADY_TILLED: "Esta terra já está arada.",
	Outcome.NOT_TILLED: "Esta terra precisa ser arada.",
	Outcome.OCCUPIED: "Já tem uma planta aqui.",
	Outcome.NO_SEED: "Sem sementes.",
	Outcome.ALREADY_WATERED: "Já foi regada hoje.",
	Outcome.ALREADY_MATURE: "Está pronta para colher.",
	Outcome.NOT_MATURE: "Ainda não está madura.",
	Outcome.NO_CROP: "Não há nada para colher aqui.",
	Outcome.NO_ENERGY: "Sem energia.",
	Outcome.NOTHING_EQUIPPED: "Escolha uma ferramenta ou semente.",
}
const ACTION_NAMES := {
	Action.NONE: "-",
	Action.TILL: "arar",
	Action.PLANT: "plantar",
	Action.WATER: "regar",
	Action.HARVEST: "colher",
}

## Custos temporários (plano §3.1).
@export var till_energy_cost: int = 2
@export var plant_energy_cost: int = 1
@export var water_energy_cost: int = 1
@export var harvest_energy_cost: int = 1
## Tile do atlas usado para terra arada no SoilVisual.
@export var tilled_atlas_coords: Vector2i = Vector2i(2, 1)
## Tile alternativo (mais escuro) do mesmo atlas para terra regada.
@export var wet_alternative_tile: int = 1

@onready var farm: FarmMap = get_parent()
# Referência direta: o _ready do FarmMap (pai) roda depois do nosso.
@onready var soil: TileMapLayer = farm.get_node("SoilVisual")
@onready var crops_visual: Node2D = farm.get_node("CropsVisual")

## Vector2i -> Sprite2D da planta. Só apresentação: é refeito a partir do GameState.
var _crop_sprites := {}


func _ready() -> void:
	GameState.farm_tile_changed.connect(_on_farm_tile_changed)
	GameState.state_replaced.connect(rebuild_visuals)
	rebuild_visuals()


## O que o botão Usar faria nesta célula com o item (padrão: o equipado). Planta madura sempre colhe;
## fora isso, só a ação do item, e NONE se ela seria recusada (energia não conta: é checada ao usar).
func get_action(cell: Vector2i, item_id: String = "") -> Action:
	if item_id == "":
		item_id = GameState.equipped
	var tile := GameState.get_tile(_map_id(), cell)
	if _is_mature(tile):
		return Action.HARVEST
	var tilled: bool = tile.get("tilled", false)
	match action_for_item(item_id):
		Action.TILL:
			return Action.TILL if not tilled and farm.is_plantable(cell) else Action.NONE
		Action.WATER:
			return Action.WATER if tilled and not tile["watered_today"] else Action.NONE
		Action.PLANT:
			var can_plant := tilled and not tile.has("crop_id") and GameState.item_count(item_id) > 0
			return Action.PLANT if can_plant else Action.NONE
	return Action.NONE


## Executa Usar com o item (padrão: o equipado); recusado, retorna o motivo.
func try_use(cell: Vector2i, item_id: String = "") -> Outcome:
	if item_id == "":
		item_id = GameState.equipped
	if _is_mature(GameState.get_tile(_map_id(), cell)):
		return try_harvest(cell)
	match action_for_item(item_id):
		Action.TILL:
			return try_till(cell)
		Action.WATER:
			return try_water(cell)
		Action.PLANT:
			return try_plant(cell, GameData.crop_for_seed(item_id))
	return Outcome.NOTHING_EQUIPPED


## Ação que o item faz: enxada ara, regador rega, semente planta.
static func action_for_item(item_id: String) -> Action:
	match item_id:
		"hoe":
			return Action.TILL
		"watering_can":
			return Action.WATER
	return Action.PLANT if GameData.crop_for_seed(item_id) != "" else Action.NONE


static func _is_mature(tile: Dictionary) -> bool:
	return tile.has("crop_id") and GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"])


## Enxada: valida tudo antes de gastar energia.
func try_till(cell: Vector2i) -> Outcome:
	if not farm.is_plantable(cell):
		return Outcome.NOT_PLANTABLE
	if GameState.is_tilled(_map_id(), cell):
		return Outcome.ALREADY_TILLED
	if not GameState.spend_energy(till_energy_cost):
		return Outcome.NO_ENERGY
	GameState.set_tilled(_map_id(), cell)
	action_performed.emit(cell, Outcome.TILLED, "")
	return Outcome.TILLED


func try_plant(cell: Vector2i, crop_id: String) -> Outcome:
	var tile := GameState.get_tile(_map_id(), cell)
	if not tile.get("tilled", false):
		return Outcome.NOT_TILLED
	if tile.has("crop_id"):
		return Outcome.OCCUPIED
	var crop := GameData.get_crop(crop_id)
	if crop == null or GameState.item_count(crop.seed_item_id) < 1:
		return Outcome.NO_SEED
	if not GameState.spend_energy(plant_energy_cost):
		return Outcome.NO_ENERGY
	GameState.remove_item(crop.seed_item_id, 1)
	GameState.plant_crop(_map_id(), cell, crop_id)
	action_performed.emit(cell, Outcome.PLANTED, crop_id)
	return Outcome.PLANTED


func try_water(cell: Vector2i) -> Outcome:
	var tile := GameState.get_tile(_map_id(), cell)
	if not tile.get("tilled", false):
		return Outcome.NOT_TILLED
	if tile["watered_today"]:
		return Outcome.ALREADY_WATERED
	if tile.has("crop_id") and GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"]):
		return Outcome.ALREADY_MATURE
	if not GameState.spend_energy(water_energy_cost):
		return Outcome.NO_ENERGY
	GameState.set_watered(_map_id(), cell)
	action_performed.emit(cell, Outcome.WATERED, String(tile.get("crop_id", "")))
	return Outcome.WATERED


func try_harvest(cell: Vector2i) -> Outcome:
	var tile := GameState.get_tile(_map_id(), cell)
	if not tile.has("crop_id"):
		return Outcome.NO_CROP
	var crop := GameData.get_crop(tile["crop_id"])
	if not crop.is_mature(tile["growth_days"]):
		return Outcome.NOT_MATURE
	if not GameState.spend_energy(harvest_energy_cost):
		return Outcome.NO_ENERGY
	GameState.add_item(crop.harvest_item_id, crop.harvest_quantity)
	GameState.clear_crop(_map_id(), cell)
	action_performed.emit(cell, Outcome.HARVESTED, crop.id)
	return Outcome.HARVESTED


static func is_success(outcome: Outcome) -> bool:
	return outcome in [Outcome.TILLED, Outcome.PLANTED, Outcome.WATERED, Outcome.HARVESTED]


static func message_for(outcome: Outcome) -> String:
	return OUTCOME_MESSAGES.get(outcome, "")


func get_crop_sprite(cell: Vector2i) -> Sprite2D:
	return _crop_sprites.get(cell)


func get_crop_sprite_count() -> int:
	return _crop_sprites.size()


## Reconstrói o visual inteiro a partir do GameState (ao entrar no mapa, Novo Jogo e load).
func rebuild_visuals() -> void:
	soil.clear()
	for cell: Vector2i in _crop_sprites:
		(_crop_sprites[cell] as Sprite2D).free()
	_crop_sprites.clear()
	for cell: Vector2i in GameState.get_farm_cells(_map_id()):
		_update_cell(cell)


func _on_farm_tile_changed(map_id: String, cell: Vector2i) -> void:
	if map_id == _map_id():
		_update_cell(cell)


func _update_cell(cell: Vector2i) -> void:
	var tile := GameState.get_tile(_map_id(), cell)
	if tile.get("tilled", false):
		soil.set_cell(cell, 0, tilled_atlas_coords, wet_alternative_tile if tile["watered_today"] else 0)
	else:
		soil.erase_cell(cell)
	_update_crop_sprite(cell, tile)


func _update_crop_sprite(cell: Vector2i, tile: Dictionary) -> void:
	var sprite: Sprite2D = _crop_sprites.get(cell)
	if not tile.has("crop_id"):
		if sprite != null:
			sprite.free()
			_crop_sprites.erase(cell)
		return
	var crop := GameData.get_crop(tile["crop_id"])
	var previous_frame := -1
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.position = soil.map_to_local(cell)
		crops_visual.add_child(sprite)
		_crop_sprites[cell] = sprite
	else:
		previous_frame = sprite.frame
	sprite.texture = crop.stages_texture
	sprite.hframes = crop.stage_count
	sprite.frame = crop.stage_for(tile["growth_days"])
	if previous_frame >= 0 and sprite.frame != previous_frame:
		FarmFx.pop(sprite) # cresceu: muda de estágio com um pulinho


func _map_id() -> String:
	return String(farm.map_id)
