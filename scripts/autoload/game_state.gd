## Estado autoritativo da sessão (Autoload "GameState").
## Cenas só exibem este estado; SaveManager só o serializa.
extends Node

## Novo Jogo ou carregamento: o estado inteiro foi substituído; cenas devem se reconstruir.
signal state_replaced
signal energy_changed(energy: int, max_energy: int)
signal farm_tile_changed(map_id: String, cell: Vector2i)
signal inventory_changed
signal wallet_changed(wallet: int)
signal equipped_changed(item_id: String)
signal shipping_changed

# Valores temporários de balanceamento (plano §3.1).
const START_DAY := 1
const START_MAX_ENERGY := 100
const START_WALLET := 200
const START_MAP_ID := "farm"

var day: int
var energy: int
var max_energy: int
var wallet: int
## item_id -> quantidade. Só itens guardáveis (ferramentas não entram).
var inventory: Dictionary
## Item da hotbar em uso: ferramenta ou semente.
var equipped: String
## Caixa de envio: [{item_id, quantity}], uma entrada por item. Paga uma única vez, ao dormir.
var shipping_bin: Array

var player_map_id: String
## false em Novo Jogo: o mapa usa o próprio ponto de spawn.
var has_player_cell: bool
var player_cell: Vector2i
var player_facing: Vector2i

## npc_id -> quantas vezes o jogador já conversou (escolhe a fala).
var npc_talks: Dictionary
## Marcas de progresso (tutorial etc.): nome -> true.
var flags: Dictionary
## Pedido do menu principal para a cena do jogo: "continue", "new" ou "" (automático: continua se houver save).
## Não vai para o save e não é limpo pelo Novo Jogo.
var boot_request := ""

## map_id (String) -> { Vector2i: { "tilled": bool, "watered_today": bool,
##   e, com planta: "crop_id": String, "growth_days": int, "planted_on_day": int } }
var farms: Dictionary


func _init() -> void:
	_reset()


## Começa uma sessão limpa. Não apaga o save em disco.
func new_game() -> void:
	_reset()
	_emit_all()


func _emit_all() -> void:
	state_replaced.emit()
	energy_changed.emit(energy, max_energy)
	inventory_changed.emit()
	wallet_changed.emit(wallet)
	equipped_changed.emit(equipped)
	shipping_changed.emit()


func _reset() -> void:
	day = START_DAY
	max_energy = START_MAX_ENERGY
	energy = max_energy
	wallet = START_WALLET
	inventory = GameData.STARTER_INVENTORY.duplicate()
	equipped = GameData.STARTER_EQUIPPED
	shipping_bin = []
	npc_talks = {}
	flags = {}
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


# ---------------------------------------------------------------- inventário

func item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))


## Recusa item desconhecido, ferramenta ou quantidade negativa (retorna false sem alterar nada).
func add_item(item_id: String, quantity: int) -> bool:
	if quantity < 0 or not GameData.is_storable(item_id):
		return false
	if quantity == 0:
		return true
	inventory[item_id] = item_count(item_id) + quantity
	inventory_changed.emit()
	return true


## Remove só se houver o suficiente. Retorna false sem alterar nada caso contrário.
func remove_item(item_id: String, quantity: int) -> bool:
	if quantity < 0 or item_count(item_id) < quantity:
		return false
	if quantity == 0:
		return true
	inventory[item_id] = item_count(item_id) - quantity
	if inventory[item_id] == 0:
		inventory.erase(item_id)
	inventory_changed.emit()
	return true


# ---------------------------------------------------------------- dinheiro

## Gasta só se houver o suficiente. Retorna false sem alterar nada caso contrário.
func spend_money(amount: int) -> bool:
	if amount < 0 or wallet < amount:
		return false
	wallet -= amount
	wallet_changed.emit(wallet)
	return true


func earn_money(amount: int) -> void:
	if amount <= 0:
		return
	wallet += amount
	wallet_changed.emit(wallet)


## Compra na barraca: só item à venda, com dinheiro suficiente. Retorna false sem alterar nada caso contrário.
func buy_item(item_id: String, quantity: int) -> bool:
	var item := GameData.get_item(item_id)
	if quantity <= 0 or item == null or item.buy_price <= 0 or not GameData.is_storable(item_id):
		return false
	if not spend_money(item.buy_price * quantity):
		return false
	add_item(item_id, quantity)
	return true


# ---------------------------------------------------------------- caixa de envio

## Só vai para a caixa item vendável que o jogador tem. Retorna false sem alterar nada caso contrário.
func ship_item(item_id: String, quantity: int) -> bool:
	var item := GameData.get_item(item_id)
	if quantity <= 0 or item == null or item.sell_price <= 0 or not remove_item(item_id, quantity):
		return false
	for entry: Dictionary in shipping_bin:
		if entry["item_id"] == item_id:
			entry["quantity"] += quantity
			shipping_changed.emit()
			return true
	shipping_bin.append({"item_id": item_id, "quantity": quantity})
	shipping_changed.emit()
	return true


## Antes de dormir dá para desfazer: devolve ao inventário tudo deste item que está na caixa.
func unship_item(item_id: String) -> int:
	for i in shipping_bin.size():
		var entry: Dictionary = shipping_bin[i]
		if entry["item_id"] == item_id:
			shipping_bin.remove_at(i)
			add_item(item_id, entry["quantity"])
			shipping_changed.emit()
			return entry["quantity"]
	return 0


func shipped_count(item_id: String) -> int:
	for entry: Dictionary in shipping_bin:
		if entry["item_id"] == item_id:
			return entry["quantity"]
	return 0


## Quanto a caixa vai render ao dormir.
func shipping_value() -> int:
	var total := 0
	for entry: Dictionary in shipping_bin:
		total += GameData.get_item(entry["item_id"]).sell_price * int(entry["quantity"])
	return total


# ---------------------------------------------------------------- hotbar

## Slots da hotbar, na ordem do catálogo: ferramentas, depois as sementes que o jogador tem.
## A semente equipada continua no slot mesmo zerada (mostra 0), para não trocar o item sozinha.
func hotbar_items() -> Array[String]:
	var out: Array[String] = GameData.TOOLS.duplicate()
	for item_id: String in GameData.ITEMS:
		if GameData.crop_for_seed(item_id) != "" and (item_count(item_id) > 0 or item_id == equipped):
			out.append(item_id)
	return out


## Equipa um item que esteja na hotbar. Retorna false (sem mudar nada) se não estiver.
func equip(item_id: String) -> bool:
	if not hotbar_items().has(item_id):
		return false
	if item_id != equipped:
		equipped = item_id
		equipped_changed.emit(equipped)
	return true


## Próximo (+1) ou anterior (-1) slot da hotbar, dando a volta.
func cycle_equipped(step: int) -> void:
	var slots := hotbar_items()
	var index := maxi(slots.find(equipped), 0)
	equip(slots[posmod(index + step, slots.size())])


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
	tiles[cell] = {"tilled": true, "watered_today": false}
	farm_tile_changed.emit(map_id, cell)


## Validação (solo arado, semente, energia) é do FarmingController, como em set_tilled.
func plant_crop(map_id: String, cell: Vector2i, crop_id: String) -> void:
	var tile: Dictionary = farms[map_id][cell]
	tile["crop_id"] = crop_id
	tile["growth_days"] = 0
	tile["planted_on_day"] = day
	farm_tile_changed.emit(map_id, cell)


func set_watered(map_id: String, cell: Vector2i) -> void:
	farms[map_id][cell]["watered_today"] = true
	farm_tile_changed.emit(map_id, cell)


## Remove a planta; o solo continua arado.
func clear_crop(map_id: String, cell: Vector2i) -> void:
	var tile: Dictionary = farms[map_id][cell]
	tile.erase("crop_id")
	tile.erase("growth_days")
	tile.erase("planted_on_day")
	farm_tile_changed.emit(map_id, cell)


# ---------------------------------------------------------------- fim do dia

## Ordem do plano §4.7: crescer o que foi regado, pagar a caixa de envio (uma vez, esvaziando-a),
## limpar rega, recuperar energia e só então avançar o dia. Quem salva é quem chamou.
## Retorna o resumo da noite: {"day": novo dia, "sold": [{item_id, quantity, earned}], "earned": total}.
func end_day() -> Dictionary:
	for map_id: String in farms:
		var tiles: Dictionary = farms[map_id]
		for cell: Vector2i in tiles:
			var tile: Dictionary = tiles[cell]
			if tile["watered_today"] and tile.has("crop_id") \
					and not GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"]):
				tile["growth_days"] += 1
			tile["watered_today"] = false
			farm_tile_changed.emit(map_id, cell)
	var sold: Array = []
	var earned := 0
	for entry: Dictionary in shipping_bin:
		var value: int = GameData.get_item(entry["item_id"]).sell_price * int(entry["quantity"])
		sold.append({"item_id": entry["item_id"], "quantity": entry["quantity"], "earned": value})
		earned += value
	shipping_bin = []
	if earned > 0:
		wallet += earned
		wallet_changed.emit(wallet)
	shipping_changed.emit()
	energy = max_energy
	day += 1
	energy_changed.emit(energy, max_energy)
	return {"day": day, "sold": sold, "earned": earned}


# ---------------------------------------------------------------- moradores e marcas

## Conta uma conversa e retorna o número dela (1 = primeira).
func register_talk(npc_id: String) -> int:
	npc_talks[npc_id] = int(npc_talks.get(npc_id, 0)) + 1
	return npc_talks[npc_id]


func talk_count(npc_id: String) -> int:
	return int(npc_talks.get(npc_id, 0))


func has_flag(flag: String) -> bool:
	return flags.get(flag, false)


func set_flag(flag: String) -> void:
	flags[flag] = true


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
		"equipped": equipped,
		"npc_talks": npc_talks.duplicate(),
		"flags": flags.duplicate(),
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
	inventory = {}
	for item_id: String in data["inventory"]:
		if int(data["inventory"][item_id]) > 0:
			inventory[item_id] = int(data["inventory"][item_id])
	equipped = String(data["equipped"])
	for npc_id: String in data["npc_talks"]:
		npc_talks[npc_id] = int(data["npc_talks"][npc_id])
	for flag: String in data["flags"]:
		flags[flag] = bool(data["flags"][flag])
	shipping_bin = []
	for entry: Dictionary in data["shipping_bin"]:
		shipping_bin.append({"item_id": String(entry["item_id"]), "quantity": int(entry["quantity"])})
	for map_id: String in data["farms"]:
		var tiles := {}
		var tiles_in: Dictionary = data["farms"][map_id]
		for key: String in tiles_in:
			var tile_in: Dictionary = tiles_in[key]
			var tile := {"tilled": bool(tile_in["tilled"]), "watered_today": bool(tile_in["watered_today"])}
			if tile_in.has("crop_id"):
				tile["crop_id"] = String(tile_in["crop_id"])
				tile["growth_days"] = int(tile_in["growth_days"])
				tile["planted_on_day"] = int(tile_in["planted_on_day"])
			tiles[key_to_cell(key)] = tile
		farms[map_id] = tiles
	_emit_all()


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
