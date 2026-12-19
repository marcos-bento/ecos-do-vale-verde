## Pasto da fazenda (Pacote G): mostra os animais do GameState andando dentro do pasto, o cocho,
## e valida as ações do botão Usar (carinho, pegar produto, abastecer o cocho). Não grava save.
## Criado pelo FarmMap; o retângulo do pasto e a célula do cocho vêm dele.
class_name AnimalController
extends Node2D

## Uma ação concluída (para efeitos e sons): "carinho", "produto", "cocho".
signal acted(what: String)

const MOVE_MIN := 1.8
const MOVE_MAX := 4.5

## Custo de energia para abastecer o cocho (uma vez por dia, para todos).
@export var feed_energy_cost: int = 1

var farm: FarmMap
var pasture := Rect2i()
var trough_cell := Vector2i.ZERO
## Célula do jogador (o animal não pisa nela); a cena principal liga isto ao entrar no mapa.
var player_cell_provider: Callable

var _nodes := {} # animal_id -> FarmAnimal
var _timers := {} # animal_id -> segundos até o próximo passo
var _rng := RandomNumberGenerator.new()
var _trough_sprite: Sprite2D


func setup(farm_map: FarmMap, pasture_rect: Rect2i, trough: Vector2i, trough_sprite: Sprite2D) -> void:
	farm = farm_map
	pasture = pasture_rect
	trough_cell = trough
	_trough_sprite = trough_sprite


func _ready() -> void:
	_rng.seed = 1234
	GameState.animals_changed.connect(_sync)
	GameState.state_replaced.connect(rebuild)
	rebuild()


# ---------------------------------------------------------------- consulta

func is_pasture(cell: Vector2i) -> bool:
	return pasture.has_point(cell)


## Animal parado ou passando nesta célula, ou null.
func get_animal_at(cell: Vector2i) -> FarmAnimal:
	for node: FarmAnimal in _nodes.values():
		if node.cell == cell:
			return node
	return null


func get_animal_node(animal_id: int) -> FarmAnimal:
	return _nodes.get(animal_id)


func get_animal_count() -> int:
	return _nodes.size()


## Dica do Usar para o animal à frente.
func hint_for(node: FarmAnimal) -> String:
	var animal := GameState.get_animal(node.animal_id)
	if animal.is_empty():
		return ""
	if animal["product"] != "":
		return "%s: pegar %s" % [animal["name"], GameData.item_name(animal["product"]).to_lower()]
	if not animal["petted_today"]:
		return "%s: carinho" % animal["name"]
	return String(animal["name"])


# ---------------------------------------------------------------- Usar

## Usar no animal: pega o produto se houver; senão, carinho (uma vez por dia); senão, diz como ele está.
## Retorna a mensagem para o HUD.
func use_animal(node: FarmAnimal) -> String:
	var animal := GameState.get_animal(node.animal_id)
	if animal.is_empty():
		return ""
	if animal["product"] != "":
		if not GameState.has_room_for(animal["product"]):
			return GameData.FULL_BACKPACK
		var item_id := GameState.collect_product(node.animal_id)
		node.react(node.global_position.x)
		acted.emit("produto")
		var special := item_id == GameData.get_animal(animal["kind"]).special_product_item_id
		return "Pegou: %s%s" % [GameData.item_name(item_id), "!" if special else "."]
	if GameState.pet_animal(node.animal_id):
		node.pet(_player_x(node))
		acted.emit("carinho")
		var after := GameState.get_animal(node.animal_id)
		return "%s gostou do carinho! %s" % [after["name"], _hearts(after["affection"])]
	return "%s %s · %s" % [animal["name"], _hearts(animal["affection"]),
		"já comeu hoje" if animal["fed_today"] else "com fome: abasteça o cocho"]


## Cocho: alimenta quem ainda não comeu com a ração do inventário. Retorna a mensagem para o HUD.
func use_trough() -> String:
	if GameState.animals.is_empty():
		return "O cocho espera os bichos. Galinhas e vacas se compram no Empório."
	if GameState.hungry_count() == 0:
		return "Todos já comeram hoje."
	if GameState.item_count("feed") == 0:
		return "Sem ração. Compre no Empório, na vila."
	if not GameState.has_energy(feed_energy_cost):
		return FarmingController.message_for(FarmingController.Outcome.NO_ENERGY)
	var hungry_before := GameState.animals.filter(func(a: Dictionary) -> bool: return not a["fed_today"]).map(func(a: Dictionary) -> int: return int(a["id"]))
	var result := GameState.feed_animals()
	if result["fed"] == 0:
		return "A ração não dá para ninguém: a vaca come %d por dia." % GameData.get_animal("cow").feed_per_day
	GameState.spend_energy(feed_energy_cost)
	acted.emit("cocho")
	_update_trough()
	# Quem acabou de comer abaixa a cabeça e mastiga (arte do Codex, 19/12).
	for animal_id: int in hungry_before:
		if bool(GameState.get_animal(animal_id).get("fed_today", false)) and _nodes.has(animal_id):
			(_nodes[animal_id] as FarmAnimal).eat()
	var text := "Cocho abastecido: %d %s (%d %s)." % [result["fed"], "animal comeu" if result["fed"] == 1 else "animais comeram",
		result["used"], "ração" if result["used"] == 1 else "rações"]
	if result["hungry"] > 0:
		text += " Falta ração para %d." % result["hungry"]
	return text


## x do jogador (para o bicho virar para ele); sem jogador, o lado de quem está ao lado.
func _player_x(node: FarmAnimal) -> float:
	var main := get_tree().current_scene
	if main != null and "player" in main and main.player != null:
		return (main.player as Node2D).global_position.x
	return node.global_position.x


static func _hearts(affection: int) -> String:
	return "(carinho %d/%d)" % [affection, GameData.MAX_AFFECTION]


# ---------------------------------------------------------------- visual

## Refaz todos os animais a partir do GameState (entrar no mapa, Novo Jogo, load).
func rebuild() -> void:
	for node: FarmAnimal in _nodes.values():
		node.free()
	_nodes.clear()
	_timers.clear()
	_sync()


## Acrescenta quem chegou, tira quem saiu e atualiza os balões.
func _sync() -> void:
	var alive := {}
	for animal: Dictionary in GameState.animals:
		alive[animal["id"]] = true
		var node: FarmAnimal = _nodes.get(animal["id"])
		if node == null:
			var cell := _spawn_cell(animal["id"])
			node = FarmAnimal.new()
			node.name = "%s_%d" % [animal["kind"], animal["id"]]
			add_child(node)
			node.setup(animal, cell, farm.cell_to_world(cell))
			_nodes[animal["id"]] = node
			_timers[animal["id"]] = _rng.randf_range(0.3, MOVE_MAX)
		else:
			node.refresh(animal)
	for animal_id: int in _nodes.keys():
		if not alive.has(animal_id):
			(_nodes[animal_id] as FarmAnimal).free()
			_nodes.erase(animal_id)
			_timers.erase(animal_id)
	_update_trough()


func _update_trough() -> void:
	if _trough_sprite != null:
		var any_fed := GameState.animals.any(func(a: Dictionary) -> bool: return a["fed_today"])
		_trough_sprite.frame = 0 if any_fed else 1


## Primeira célula livre do pasto, num embaralhamento fixo pelo ID (o mesmo animal aparece no mesmo canto).
func _spawn_cell(animal_id: int) -> Vector2i:
	var cells := _pasture_cells()
	var rng := RandomNumberGenerator.new()
	rng.seed = animal_id * 7919
	for i in range(cells.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Vector2i = cells[i]
		cells[i] = cells[j]
		cells[j] = tmp
	for cell: Vector2i in cells:
		if _is_free(cell):
			return cell
	return pasture.position


func _pasture_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for y in range(pasture.position.y, pasture.end.y):
		for x in range(pasture.position.x, pasture.end.x):
			out.append(Vector2i(x, y))
	return out


func _is_free(cell: Vector2i) -> bool:
	if not is_pasture(cell) or cell == trough_cell or farm.is_blocked(cell) or not farm.is_inside(cell):
		return false
	if player_cell_provider.is_valid() and player_cell_provider.call() == cell:
		return false
	return get_animal_at(cell) == null


func _process(delta: float) -> void:
	for animal_id: int in _timers:
		var node: FarmAnimal = _nodes[animal_id]
		if node.is_walking():
			continue
		_timers[animal_id] -= delta
		if _timers[animal_id] > 0.0:
			continue
		_timers[animal_id] = _rng.randf_range(MOVE_MIN, MOVE_MAX)
		var options: Array[Vector2i] = []
		for dir: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if _is_free(node.cell + dir):
				options.append(node.cell + dir)
		if not options.is_empty():
			var target := options[_rng.randi_range(0, options.size() - 1)]
			node.walk_to(target, farm.cell_to_world(target))
