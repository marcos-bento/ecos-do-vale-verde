## Agenda dos moradores num mapa (Pacote K). A cada mudança de hora confere onde cada morador
## deve estar (GameData.NPC_SCHEDULES): quem chega aparece na porta e anda até o lugar; quem
## sai anda até a porta e some; quem muda de canto no mesmo mapa anda até lá. Ao abrir o mapa
## (ou carregar um save) todo mundo já aparece no lugar, sem andar.
## Com o relógio desligado (suítes antigas) não mexe em nada: valem as posições da cena.
class_name NpcDirector
extends Node

const NPC_SCENE := preload("res://scenes/npc/npc.tscn")

var map: GameMap
## Retorna a célula do jogador (a cena principal liga); sem isso ninguém espera o jogador.
var player_cell_provider: Callable
var _astar := AStarGrid2D.new()


static func attach(game_map: GameMap) -> NpcDirector:
	var director := NpcDirector.new()
	director.name = "NpcDirector"
	director.map = game_map
	game_map.add_child(director)
	return director


func _ready() -> void:
	_build_grid()
	GameState.time_changed.connect(func(_m: int) -> void: refresh(false))
	GameState.state_replaced.connect(func() -> void: refresh(true))
	GameState.weather_changed.connect(func() -> void: refresh(true))
	refresh(true)


func _build_grid() -> void:
	var used := map.ground.get_used_rect()
	_astar.region = used
	_astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	_astar.update()
	for x in range(used.position.x, used.end.x):
		for y in range(used.position.y, used.end.y):
			var cell := Vector2i(x, y)
			if map.is_blocked(cell) or not map.is_inside(cell) or map.get_interactable(cell) != null:
				_astar.set_point_solid(cell, true)


## Célula que passou a ter (ou deixou de ter) obstáculo depois de montar o mapa (Pacote T).
func set_solid(cell: Vector2i, solid: bool) -> void:
	if _astar.is_in_boundsv(cell):
		_astar.set_point_solid(cell, solid)


## instant: põe cada um direto no lugar (mapa recém-aberto); senão anda.
func refresh(instant: bool) -> void:
	if not GameState.clock_enabled or not is_inside_tree():
		return
	var map_id := String(map.map_id)
	var wet := GameState.is_wet_today()
	var festival := GameState.festival_today() != ""
	for npc_id: String in GameData.npc_schedules():
		var slot := GameData.npc_slot(npc_id, GameState.minutes, wet, festival)
		var node := map.find_npc(npc_id)
		if node != null and node.is_queued_for_deletion():
			node = null
		# Moradores fixos da sala de debug: ficam onde foram postos.
		if node != null and node.has_meta("fixo"):
			continue
		if slot["map"] == map_id:
			var target: Vector2i = slot["cell"]
			if node == null:
				var start := target
				if not instant:
					var came_from := String(GameData.npc_previous_slot(npc_id, GameState.minutes, wet, festival)["map"])
					var door := GameData.npc_door(npc_id, map_id, came_from)
					if door != Vector2i(-1, -1):
						start = door
				node = _spawn(npc_id, start, slot["facing"])
			_wire(node)
			if node.target_cell == target and not instant:
				continue
			node.target_cell = target
			if instant:
				node.stop()
				node.global_position = map.cell_to_world(target)
				node.face(slot["facing"])
			else:
				_send(node, target, false, slot["facing"])
		elif node != null:
			var door := GameData.npc_door(npc_id, map_id, String(slot["map"]))
			if instant or door == Vector2i(-1, -1):
				node.queue_free()
			elif node.target_cell != door:
				node.target_cell = door
				_send(node, door, true, node.facing)


func _spawn(npc_id: String, cell: Vector2i, facing: Vector2i) -> Npc:
	var holder := map.get_node_or_null("NPCs")
	if holder == null:
		holder = Node2D.new()
		holder.name = "NPCs"
		map.add_child(holder)
	var npc := NPC_SCENE.instantiate() as Npc
	npc.npc_id = npc_id
	npc.facing = facing
	npc.name = npc_id.capitalize()
	holder.add_child(npc)
	npc.global_position = map.cell_to_world(cell)
	npc.target_cell = cell
	_wire(npc)
	return npc


func _wire(npc: Npc) -> void:
	if npc.arrived.is_connected(_on_arrived):
		return
	npc.arrived.connect(_on_arrived.bind(npc))
	npc.is_occupied = func(point: Vector2) -> bool:
		return player_cell_provider.is_valid() and map.world_to_cell(point) == player_cell_provider.call()


func _send(npc: Npc, target: Vector2i, leaving: bool, final_facing: Vector2i) -> void:
	_wire(npc)
	npc.set_meta(&"final_facing", final_facing)
	var from := map.world_to_cell(npc.global_position)
	var cells := find_path(from, target)
	if cells.is_empty() and from != target:
		# Sem caminho (mapa mudou, alguém trancou a passagem): vai direto.
		npc.global_position = map.cell_to_world(target)
		_on_arrived(leaving, npc)
		return
	var points: Array[Vector2] = []
	for cell in cells.slice(1):
		points.append(map.cell_to_world(cell))
	npc.walk(points, leaving)


## Caminho em 4 direções entre células livres (inclui as pontas), ou [] se não houver.
func find_path(from: Vector2i, to: Vector2i) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	if not _astar.is_in_boundsv(from) or not _astar.is_in_boundsv(to):
		return out
	# Pontas podem estar em célula "sólida" (porta encostada na parede): libera só para a busca.
	var restore := []
	for cell in [from, to]:
		if _astar.is_point_solid(cell):
			_astar.set_point_solid(cell, false)
			restore.append(cell)
	for cell in _astar.get_id_path(from, to):
		out.append(cell)
	for cell in restore:
		_astar.set_point_solid(cell, true)
	return out


func _on_arrived(leaving: bool, npc: Npc) -> void:
	if leaving:
		npc.queue_free()
		return
	if npc.has_meta(&"final_facing"):
		npc.face(npc.get_meta(&"final_facing"))
