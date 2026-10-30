## Estado autoritativo da sessão (Autoload "GameState").
## Cenas só exibem este estado; SaveManager só o serializa.
extends Node

## Novo Jogo ou carregamento: o estado inteiro foi substituído; cenas devem se reconstruir.
signal state_replaced
signal energy_changed(energy: int, max_energy: int)
signal farm_tile_changed(map_id: String, cell: Vector2i)

# Valores temporários de balanceamento (plano §3.1).
const START_DAY := 1
const START_MAX_ENERGY := 100
const START_WALLET := 200
const START_MAP_ID := "farm"

var day: int
var energy: int
var max_energy: int
var wallet: int
## item_id -> quantidade. Sem regras ainda (Pacote D).
var inventory: Dictionary
## [{item_id, quantity}]. Sem regras ainda (Pacote D).
var shipping_bin: Array

var player_map_id: String
## false em Novo Jogo: o mapa usa o próprio ponto de spawn.
var has_player_cell: bool
var player_cell: Vector2i
var player_facing: Vector2i

## map_id (String) -> { Vector2i: { "tilled": bool } }
var farms: Dictionary


func _init() -> void:
	_reset()


## Começa uma sessão limpa. Não apaga o save em disco.
func new_game() -> void:
	_reset()
	state_replaced.emit()
	energy_changed.emit(energy, max_energy)


func _reset() -> void:
	day = START_DAY
	max_energy = START_MAX_ENERGY
	energy = max_energy
	wallet = START_WALLET
	inventory = {}
	shipping_bin = []
	player_map_id = START_MAP_ID
	has_player_cell = false
	player_cell = Vector2i.ZERO
	player_facing = Vector2i.DOWN
	farms = {}


# ---------------------------------------------------------------- energia

func has_energy(amount: int) -> bool:
	return energy >= amount


## Gasta energia só se houver o suficiente. Retorna false sem alterar nada caso contrário.
func spend_energy(amount: int) -> bool:
	if amount < 0 or energy < amount:
		return false
	energy -= amount
	energy_changed.emit(energy, max_energy)
	return true


# ---------------------------------------------------------------- fazendas

func get_tile(map_id: String, cell: Vector2i) -> Dictionary:
	return farms.get(map_id, {}).get(cell, {}).duplicate()


func get_farm_cells(map_id: String) -> Array:
	return farms.get(map_id, {}).keys()


func is_tilled(map_id: String, cell: Vector2i) -> bool:
	return bool(get_tile(map_id, cell).get("tilled", false))


## Marca a célula como arada. A validação (máscara, energia) é do FarmingController.
func set_tilled(map_id: String, cell: Vector2i) -> void:
	if not farms.has(map_id):
		farms[map_id] = {}
	var tiles: Dictionary = farms[map_id]
	var tile: Dictionary = tiles.get(cell, {})
	tile["tilled"] = true
	tiles[cell] = tile
	farm_tile_changed.emit(map_id, cell)


# ---------------------------------------------------------------- jogador

func set_player_location(map_id: String, cell: Vector2i, facing: Vector2i) -> void:
	player_map_id = map_id
	player_cell = cell
	player_facing = facing
	has_player_cell = true


# ---------------------------------------------------------------- serialização

## Snapshot só com primitivos JSON. Vector2i vira {"x","y"} ou chave "x,y".
func to_dict() -> Dictionary:
	var farms_out := {}
	for map_id: String in farms:
		var tiles_out := {}
		var tiles: Dictionary = farms[map_id]
		for cell: Vector2i in tiles:
			tiles_out[cell_to_key(cell)] = (tiles[cell] as Dictionary).duplicate()
		farms_out[map_id] = tiles_out
	var player := {
		"map_id": player_map_id,
		"facing": facing_to_name(player_facing),
		"energy": energy,
		"max_energy": max_energy,
	}
	if has_player_cell:
		player["cell"] = {"x": player_cell.x, "y": player_cell.y}
	return {
		"day": day,
		"player": player,
		"wallet": wallet,
		"inventory": inventory.duplicate(),
		"farms": farms_out,
		"shipping_bin": shipping_bin.duplicate(true),
	}


## Substitui (não mescla) o estado. Espera dados já validados pelo SaveManager.
func apply_dict(data: Dictionary) -> void:
	_reset()
	day = int(data["day"])
	var player: Dictionary = data["player"]
	max_energy = int(player["max_energy"])
	energy = int(player["energy"])
	player_map_id = String(player["map_id"])
	player_facing = name_to_facing(String(player["facing"]))
	if player.has("cell"):
		player_cell = Vector2i(int(player["cell"]["x"]), int(player["cell"]["y"]))
		has_player_cell = true
	wallet = int(data["wallet"])
	for item_id: String in data["inventory"]:
		inventory[item_id] = int(data["inventory"][item_id])
	shipping_bin = (data["shipping_bin"] as Array).duplicate(true)
	for map_id: String in data["farms"]:
		var tiles := {}
		var tiles_in: Dictionary = data["farms"][map_id]
		for key: String in tiles_in:
			tiles[key_to_cell(key)] = {"tilled": bool(tiles_in[key]["tilled"])}
		farms[map_id] = tiles
	state_replaced.emit()
	energy_changed.emit(energy, max_energy)


static func cell_to_key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]


static func key_to_cell(key: String) -> Vector2i:
	var parts := key.split(",")
	return Vector2i(int(parts[0]), int(parts[1]))


static func is_valid_cell_key(key: String) -> bool:
	var parts := key.split(",")
	return parts.size() == 2 and parts[0].is_valid_int() and parts[1].is_valid_int()


const FACING_NAMES := {
	"up": Vector2i.UP,
	"down": Vector2i.DOWN,
	"left": Vector2i.LEFT,
	"right": Vector2i.RIGHT,
}


static func facing_to_name(facing: Vector2i) -> String:
	for facing_name: String in FACING_NAMES:
		if FACING_NAMES[facing_name] == facing:
			return facing_name
	return "down"


static func name_to_facing(facing_name: String) -> Vector2i:
	return FACING_NAMES.get(facing_name, Vector2i.DOWN)
