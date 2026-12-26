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


## Grupos desenhados por profundidade junto com o jogador (y-sort): quem está mais abaixo na tela
## fica na frente. Assim o jogador some atrás de casas, troncos, copas, móveis e moradores.
const DEPTH_GROUPS := ["Props", "Interactables", "NPCs", "Copas", "CropsVisual", "Animals", "ForageLayer", "Mining", "Factory", "Golems", "NaturezaViva"]
## Prédios mais altos que isto (em células) só bloqueiam a linha da base: dá para passar atrás.
const TALL_BUILDING_TILES := 2.0


func _ready() -> void:
	# Diretriz de profundidade (23/12): todo grupo "em pé" entra na ordem por y, inclusive os criados
	# depois por código (NPCs do NpcDirector, Interactables de lugares em dados, animais...). Sem isso o
	# grupo inteiro vira um bloco só na altura 0 e fica sempre atrás do jogador.
	child_entered_tree.connect(_on_child_entered)
	_setup_depth()
	RiverBanks.apply(self)
	_add_place_entries()
	for child in _children_of("Interactables"):
		if child is Interactable:
			for cell: Vector2i in (child as Interactable).cells:
				_interactables[cell] = child
	for child in _children_of("Warps"):
		if child is Warp:
			for cell: Vector2i in (child as Warp).cells:
				_warps[cell] = child


## Entradas nomeadas dos lugares em dados (PlaceDefinition.entry_id): existem sempre, mesmo com o
## lugar fora do mapa, para a porta de dentro ter onde deixar o jogador.
func _add_place_entries() -> void:
	var holder := get_node_or_null("Entries")
	if holder == null:
		return
	for place: PlaceDefinition in GameData.PLACES.values():
		if place.map_id == String(map_id) and place.entry_id != "" and holder.get_node_or_null(place.entry_id) == null:
			var marker := Marker2D.new()
			marker.name = place.entry_id
			marker.position = ground.map_to_local(place.entry_cell)
			holder.add_child(marker)


## Objeto de Usar criado por código depois do _ready (ex.: fogão da casa, Pacote R).
func add_interactable(interactable: Interactable) -> void:
	var holder := get_node_or_null("Interactables")
	if holder == null:
		holder = Node2D.new()
		holder.name = "Interactables"
		add_child(holder)
	holder.add_child(interactable)
	interactable.y_sort_enabled = true
	for cell: Vector2i in interactable.cells:
		_interactables[cell] = interactable


func remove_interactable(interactable: Interactable) -> void:
	for cell: Vector2i in interactable.cells:
		if _interactables.get(cell) == interactable:
			_interactables.erase(cell)
	interactable.queue_free()


## Liga o y-sort do mapa e dos grupos de coisas "em pé" e libera a passagem atrás dos prédios.
func _setup_depth() -> void:
	y_sort_enabled = true
	for group: String in DEPTH_GROUPS:
		var node := get_node_or_null(group) as Node2D
		if node != null:
			enable_depth(node)
	for child in _children_of("Interactables"):
		if child is Node2D:
			(child as Node2D).y_sort_enabled = true
	var holder := get_node_or_null("Interactables")
	if holder != null and not holder.child_entered_tree.is_connected(_on_interactable_entered):
		holder.child_entered_tree.connect(_on_interactable_entered)
	_fix_canopies()
	_open_behind_buildings()


func _on_child_entered(node: Node) -> void:
	if node.get_parent() != self or not node is Node2D:
		return
	if DEPTH_GROUPS.has(String(node.name)):
		enable_depth(node as Node2D)
		if String(node.name) == "Interactables":
			node.child_entered_tree.connect(_on_interactable_entered)


## Cada prédio/objeto do grupo ordena os próprios filhos (o sprite pela base do nó).
func _on_interactable_entered(node: Node) -> void:
	if node is Node2D and node.get_parent() != null and String(node.get_parent().name) == "Interactables":
		(node as Node2D).y_sort_enabled = true


## Grupo criado depois (camadas de coleta, pedras, animais...): entra na ordenação por profundidade.
func enable_depth(node: Node2D) -> void:
	node.y_sort_enabled = true
	if node.name == "Copas":
		node.z_index = 0 # antes ficava sempre por cima; agora entra na ordem


## A copa é desenhada a partir do topo do tronco; para ordenar pela base da árvore, a posição desce
## até a base do tronco (o desenho não muda de lugar).
func _fix_canopies() -> void:
	var canopies := get_node_or_null("Copas")
	var props := get_node_or_null("Props")
	if canopies == null or props == null:
		return
	var trunks: Array[Sprite2D] = []
	for prop in props.get_children():
		if prop is Sprite2D:
			trunks.append(prop)
	for canopy in canopies.get_children():
		if not (canopy is Sprite2D):
			continue
		var crown := canopy as Sprite2D
		for trunk in trunks:
			var drop := trunk.position.y - crown.position.y
			if is_equal_approx(trunk.position.x, crown.position.x) and drop > 0.0 and drop <= 64.0:
				crown.position.y += drop
				crown.offset.y -= drop
				break


## Ao ar livre, casas altas só bloqueiam a linha da base (porta e parede da frente): o telhado
## deixa passar por trás, e o y-sort esconde o jogador atrás do prédio.
func _open_behind_buildings() -> void:
	if not GameData.OUTDOOR_MUSIC.has(String(map_id)):
		return
	var tile := Vector2(ground.tile_set.tile_size)
	var bounds := ground.get_used_rect()
	for child in _children_of("Interactables"):
		if not (child is Interactable):
			continue
		var building := child as Interactable
		for sprite in building.get_children():
			if not (sprite is Sprite2D) or (sprite as Sprite2D).texture == null:
				continue
			var art := sprite as Sprite2D
			var height := art.texture.get_height()
			if height < tile.y * TALL_BUILDING_TILES:
				continue
			var base := art.global_position
			var left := base.x + art.offset.x
			var top := base.y + art.offset.y
			var base_row := world_to_cell(base - Vector2(0, 1)).y
			var first := world_to_cell(Vector2(left + 1, top + 1))
			var last := world_to_cell(Vector2(left + art.texture.get_width() - 1, base.y - 1))
			for y in range(first.y, base_row):
				for x in range(first.x, last.x + 1):
					var cell := Vector2i(x, y)
					var border := x <= bounds.position.x or y <= bounds.position.y or x >= bounds.end.x - 1 or y >= bounds.end.y - 1
					if not border and not building.cells.has(cell):
						obstacles.erase_cell(cell)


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


## Célula em cujo centro dá para ficar em pé, a partir desta posição global. Só muda na Estrada: na margem o
## jogador anda rente à água e a célula dele pode ter o centro dentro do rio; aí vale a mais próxima em terra.
func standing_cell(from: Vector2) -> Vector2i:
	var here := world_to_cell(from)
	var banks := RiverBanks.of(self)
	if banks == null or not banks.wets(to_local(cell_to_world(here))):
		return here
	var best := here
	var best_distance := INF
	for dy in range(-3, 4):
		for dx in range(-3, 4):
			var cell := here + Vector2i(dx, dy)
			var distance := from.distance_to(cell_to_world(cell))
			if distance < best_distance and is_inside(cell) and not is_blocked(cell) \
					and get_interactable(cell) == null and get_warp(cell) == null and not banks.wets(to_local(cell_to_world(cell))):
				best = cell
				best_distance = distance
	return best


## Só a fazenda tem solo cultivável (custom data "plantable" do TileSet).
## Células onde árvore não fica nem nasce por causa de uma cerca de divisa (a fazenda responde).
func fence_keepout(cell: Vector2i) -> bool:
	return keepout.any(func(area: Rect2i) -> bool: return area.has_point(cell))


## Terrenos onde árvore não fica nem nasce (casas novas da História 3; MapPlaces preenche).
var keepout: Array[Rect2i] = []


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
## Água de lagoa (camadas "Agua"/"AguaFunda" da arte do mapa), onde se pesca (Pacote L).
func is_water(cell: Vector2i) -> bool:
	for layer_name in ["Agua", "AguaFunda"]:
		var layer := get_node_or_null(layer_name) as TileMapLayer
		if layer != null and layer.get_cell_source_id(cell) != -1:
			return true
	return false


## Pacote Águas: a célula é água funda (camada "AguaFunda"). A camada é de grade dupla (cada tile fica
## no canto entre 4 células): a célula c está pintada se o canto c + (1, 1) tem o pedaço com o canto de
## cima à esquerda cheio (bit 1 da máscara, ver terrain_corners.gd).
func is_deep(cell: Vector2i) -> bool:
	var layer := get_node_or_null("AguaFunda") as TileMapLayer
	if layer == null:
		return false
	var corner := cell + Vector2i(1, 1)
	if layer.get_cell_source_id(corner) == -1:
		return false
	var coords := layer.get_cell_atlas_coords(corner)
	return WaterPond.mask_of(Vector2i(posmod(coords.x, 4), posmod(coords.y, 4))) & 1 != 0


## Células onde a coleta pode nascer (Pacote L): chão livre, fora de caminho de pedra, água,
## terra de cultivo, portas, saídas e dos lugares da agenda dos moradores.
func forage_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var path := get_node_or_null("Caminho") as TileMapLayer
	var reserved := _reserved_cells(GameData.npc_schedules().values())
	var used := ground.get_used_rect()
	for x in range(used.position.x, used.end.x):
		for y in range(used.position.y, used.end.y):
			var cell := Vector2i(x, y)
			if not is_inside(cell) or is_blocked(cell) or is_water(cell) or is_plantable(cell) or reserved.has(cell):
				continue
			if get_interactable(cell) != null or get_warp(cell) != null or _next_to_interactable(cell):
				continue
			if path != null and path.get_cell_source_id(cell) != -1:
				continue
			out.append(cell)
	return out


## Chave do estado do mapa (objetos postos): o id do mapa; a mina usa "mine_<andar>" (MineMap).
func state_id() -> String:
	return String(map_id)


## Caminho por onde se anda (camada "Caminho"); a fazenda tem a estrada desenhada (ver FarmMap).
func is_road(cell: Vector2i) -> bool:
	var path := get_node_or_null("Caminho") as TileMapLayer
	return path != null and path.get_cell_source_id(cell) != -1


## Células onde os moradores param ou entram/saem (na agenda deles), neste mapa.
func _reserved_cells(schedules: Array) -> Dictionary:
	var reserved := {}
	for schedule: Dictionary in schedules:
		for key: String in schedule:
			if key == "doors":
				continue
			for row: Array in schedule[key]:
				if row.size() > 2 and String(row[1]) == String(map_id):
					reserved[row[2]] = true
		for door: Vector2i in schedule.get("doors", {}).get(String(map_id), {}).values():
			reserved[door] = true
	return reserved


## Dá para pôr um objeto (Pacote T) nesta célula: chão livre, fora de água, caminho de pedra,
## portas, saídas, entradas e dos lugares dos moradores (e de quem casou).
func can_place_at(cell: Vector2i) -> bool:
	if not is_inside(cell) or is_blocked(cell) or is_water(cell) or get_interactable(cell) != null or get_warp(cell) != null:
		return false
	if is_road(cell):
		return false
	for entry in _children_of("Entries"):
		if world_to_cell((entry as Node2D).global_position) == cell:
			return false
	var schedules: Array = GameData.npc_schedules().values()
	schedules.append(GameData.SPOUSE_SCHEDULE)
	if _reserved_cells(schedules).has(cell) or get_npc(cell) != null:
		return false
	if String(map_id) == "house" and (cell == GameData.HOUSE_STOVE_CELL or GameData.HOUSE_SHELF_CELLS.has(cell)):
		return false # lugares da cozinha e da estante (aparecem com as ampliações)
	return true


func _next_to_interactable(cell: Vector2i) -> bool:
	for d in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
		if get_interactable(cell + d) != null or get_warp(cell + d) != null:
			return true
	return false


func get_farming() -> FarmingController:
	return null


## Pasto com animais (só a fazenda tem).
func get_animals() -> AnimalController:
	return null
