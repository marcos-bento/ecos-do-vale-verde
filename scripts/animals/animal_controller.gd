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

var farm: GameMap
var pasture := Rect2i()
## Pacote Abrigos (19/12): quem aparece aqui. indoor = dentro de um abrigo (só os bichos dele, e só
## quando estão dentro); fora = o pasto (os que estão fora agora). kinds vazio = todos.
var kinds: Array = []
var indoor := false
## Células do pasto que ficam por baixo do desenho dos abrigos (o bicho não entra).
var excluded: Array[Vector2i] = []
## Cocho cheio/vazio de dentro do abrigo (o da fazenda usa o quadro do sprite).
var on_trough := Callable()
var _was_outside := false
var _was_night := false
var trough_cell := Vector2i.ZERO
## Célula do jogador (o animal não pisa nela); a cena principal liga isto ao entrar no mapa.
var player_cell_provider: Callable

var _nodes := {} # animal_id -> FarmAnimal
var _timers := {} # animal_id -> segundos até o próximo passo
var _rng := RandomNumberGenerator.new()
var _trough_sprite: Sprite2D


func setup(farm_map: GameMap, pasture_rect: Rect2i, trough: Vector2i, trough_sprite: Sprite2D) -> void:
	farm = farm_map
	pasture = pasture_rect
	trough_cell = trough
	_trough_sprite = trough_sprite


func _ready() -> void:
	_rng.seed = 1234
	_was_outside = GameState.animals_outside()
	_was_night = night()
	GameState.animals_changed.connect(_sync)
	GameState.state_replaced.connect(rebuild)
	rebuild()


# ---------------------------------------------------------------- consulta

## Descanso do Codex (20/12): de noite, dentro do abrigo, os bichos deitam e dormem.
func night() -> bool:
	return indoor and GameState.animals_sleeping()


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
	var who := "%s (%s)" % [animal["name"], label_of(animal)]
	if GameState.equipped == GameData.LOVE_APPLE and not GameState.is_young(animal):
		return "%s: dar a maçã do amor" % who
	if animal["product"] != "":
		return "%s: pegar %s" % [who, GameData.item_name(animal["product"]).to_lower()]
	if not animal["petted_today"]:
		return "%s: carinho" % who
	return who


## "fêmea", "macho, filhote 2/4", "fêmea, cria em 2 dias".
static func label_of(animal: Dictionary) -> String:
	var parts := PackedStringArray([String(GameData.SEX_NAMES.get(String(animal.get("sex", "")), ""))])
	if GameState.is_young(animal):
		parts.append("%s %d/%d" % [GameData.BABY_NAMES.get(animal["kind"], "filhote"), int(animal.get("care", 0)), GameData.YOUNG_CARE_DAYS])
	var due := int(animal.get("due", 0))
	if due > 0:
		var left := due - GameState.day
		parts.append("cria %s" % ("amanhã" if left <= 1 else "em %d dias" % left))
	return ", ".join(Array(parts).filter(func(p: String) -> bool: return p != ""))


# ---------------------------------------------------------------- Usar

## Usar no animal: pega o produto se houver; senão, carinho (uma vez por dia); senão, diz como ele está.
## Retorna a mensagem para o HUD.
func use_animal(node: FarmAnimal) -> String:
	var animal := GameState.get_animal(node.animal_id)
	if animal.is_empty():
		return ""
	# Maçã do amor (20/12): na mão, oferecida a um adulto que tem par do outro sexo.
	if GameState.equipped == GameData.LOVE_APPLE and not GameState.is_young(animal):
		return use_love_apple(node)
	if animal["product"] != "":
		if not GameState.has_room_for(animal["product"]):
			return GameData.FULL_BACKPACK
		var item_id := GameState.collect_product(node.animal_id)
		if is_instance_valid(node):
			node.react(node.global_position.x)
		acted.emit("produto")
		var special := item_id == GameData.get_animal(animal["kind"]).special_product_item_id
		return "Pegou: %s%s" % [GameData.item_name(item_id), "!" if special else "."]
	if GameState.pet_animal(node.animal_id):
		if is_instance_valid(node):
			node.pet(_player_x(node))
		acted.emit("carinho")
		var after := GameState.get_animal(node.animal_id)
		if GameState.is_young(after):
			return "%s gostou do carinho! %s" % [after["name"], _young_need(after)]
		return "%s gostou do carinho! %s" % [after["name"], _hearts(after["affection"])]
	if is_instance_valid(node):
		node.show_sex()
	if GameState.is_young(animal):
		return "%s (%s) · %s" % [animal["name"], label_of(animal), _young_need(animal)]
	return "%s (%s) %s · %s" % [animal["name"], label_of(animal), _hearts(animal["affection"]),
		"já comeu hoje" if animal["fed_today"] else "com fome: abasteça o cocho"]


## O que falta hoje para o filhote contar um dia de cuidado.
static func _young_need(animal: Dictionary) -> String:
	if animal["fed_today"] and animal["petted_today"]:
		return "Hoje está bem cuidado: cresce %d/%d." % [int(animal.get("care", 0)) + 1, GameData.YOUNG_CARE_DAYS]
	if not animal["fed_today"]:
		return "Filhote precisa de comida no cocho e de carinho para crescer."
	return "Filhote precisa de carinho para crescer."


## Oferece a maçã do amor. Retorna a mensagem.
func use_love_apple(node: FarmAnimal) -> String:
	var result := GameState.give_love_apple(node.animal_id)
	var animal := GameState.get_animal(node.animal_id)
	if not result["ok"]:
		match String(result["reason"]):
			"kind":
				return "Maçã do amor é para galinhas, vacas, ovelhas e porcos."
			"young":
				return "%s ainda é filhote." % animal["name"]
			"partner":
				return "%s precisa de um par adulto da mesma espécie e do outro sexo." % animal["name"]
			"due":
				return "Já tem uma cria a caminho nesse casal."
			"room":
				return "Não há lugar no abrigo para mais um filhote. Amplie o abrigo antes."
		return "Sem maçã do amor na mão."
	if is_instance_valid(node):
		node.pet(_player_x(node))
	acted.emit("carinho")
	Sfx.play("toque")
	return "%s e %s dividiram a maçã do amor! Um filhote deve nascer em %d dias." % [result["mother"], result["father"], GameData.BIRTH_DAYS]


## Cocho: alimenta quem ainda não comeu com a ração do inventário. Retorna a mensagem para o HUD.
func use_trough() -> String:
	if GameState.animals.is_empty():
		return "O cocho espera os bichos. Galinhas e vacas se compram no Empório."
	if GameState.hungry_count(kinds) == 0:
		return "Todos já comeram hoje."
	if GameState.food_count() == 0:
		return "Sem feno nem ração. Corte capim com a foice (Joana) ou compre ração no Empório."
	if not GameState.has_energy(feed_energy_cost):
		return FarmingController.message_for(FarmingController.Outcome.NO_ENERGY)
	var hungry_before := GameState.animals.filter(func(a: Dictionary) -> bool: return not a["fed_today"]).map(func(a: Dictionary) -> int: return int(a["id"]))
	var result := GameState.feed_animals(kinds)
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


## Este bicho aparece aqui agora? (pasto: quem está fora; abrigo: os dele que estão dentro)
func shows(animal: Dictionary) -> bool:
	if not kinds.is_empty() and not kinds.has(animal["kind"]):
		return false
	return GameState.animal_outside(animal) != indoor


## Acrescenta quem chegou, tira quem saiu e atualiza os balões.
func _sync() -> void:
	var alive := {}
	for animal: Dictionary in GameState.animals:
		if not shows(animal):
			continue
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
			if night():
				node.sleep(true) # entrando no abrigo de noite: já dormindo
		else:
			node.refresh(animal)
	# Galinheiro com os ovos nos ninhos (Codex, 20/12): o ovo aparece no ninho, não no balão (sem
	# indicador duplicado). A coleta continua pela galinha.
	if indoor and ResourceLoader.exists(ShelterMap.NEST_EGGS):
		for nested: Dictionary in ShelterMap.nest_layers():
			if _nodes.has(nested["id"]):
				(_nodes[nested["id"]] as FarmAnimal).bubble.visible = false
	for animal_id: int in _nodes.keys():
		if not alive.has(animal_id):
			(_nodes[animal_id] as FarmAnimal).free()
			_nodes.erase(animal_id)
			_timers.erase(animal_id)
	_update_trough()


func _update_trough() -> void:
	var any_fed := GameState.animals.any(func(a: Dictionary) -> bool: return a["fed_today"] and (kinds.is_empty() or kinds.has(a["kind"])))
	if _trough_sprite != null:
		_trough_sprite.frame = 0 if any_fed else 1
	if on_trough.is_valid():
		on_trough.call(any_fed)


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
	if not is_pasture(cell) or cell == trough_cell or farm.is_blocked(cell) or not farm.is_inside(cell) or excluded.has(cell):
		return false
	if player_cell_provider.is_valid() and player_cell_provider.call() == cell:
		return false
	return get_animal_at(cell) == null


func _process(delta: float) -> void:
	# 7h e 18h, chuva começando: os bichos saem para o pasto ou voltam para o abrigo.
	var outside := GameState.animals_outside()
	if outside != _was_outside:
		_was_outside = outside
		_sync()
	var is_night := night()
	if is_night != _was_night:
		_was_night = is_night
		for node: FarmAnimal in _nodes.values():
			if is_night:
				node.sleep()
			else:
				node.wake()
	for animal_id: int in _timers:
		var node: FarmAnimal = _nodes[animal_id]
		if node.is_walking():
			continue
		_timers[animal_id] -= delta
		if _timers[animal_id] > 0.0:
			continue
		_timers[animal_id] = _rng.randf_range(MOVE_MIN, MOVE_MAX)
		if is_night:
			node.sleep() # acordou com o carinho: volta a deitar
			continue
		var options: Array[Vector2i] = []
		for dir: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			if _is_free(node.cell + dir):
				options.append(node.cell + dir)
		if not options.is_empty():
			var target := options[_rng.randi_range(0, options.size() - 1)]
			node.walk_to(target, farm.cell_to_world(target))
