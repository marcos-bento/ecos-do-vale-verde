## Pedreira (Pacote L-08): mapa ao ar livre a leste da fazenda, com chão de terra batida onde nascem
## pedras quebráveis todo dia. O desenho vem do tools/build_farm.gd (-- --force --only=quarry); as
## pedras são do código (MiningLayer).
class_name QuarryMap
extends GameMap

## Onde as pedras podem nascer (chão de terra da pedreira).
@export var mine_area := Rect2i(6, 3, 15, 10)

var mining: MiningLayer
var gate := Sprite2D.new()
var locked_door: Interactable


## Boca da mina (Pacote U), no paredão norte: pisar entra no 1º andar.
const MINE_ENTRANCE: Array[Vector2i] = [Vector2i(14, 1), Vector2i(15, 1)]
const MINE_ENTRY := Vector2i(14, 2)
## Poço da Pedreira (Pacote Águas): água de mina, funda e fria, no gramado de baixo à esquerda.
## As 6 células do miolo são o fundo (lançar longe, vara 2+).
const POND := Rect2i(1, 10, 4, 5)


func _ready() -> void:
	_build_mine_entrance()
	_build_pond()
	super._ready()
	_sync_gate()
	GameState.inventory_changed.connect(_sync_gate)
	GameState.state_replaced.connect(_sync_gate)
	GameState.journal_changed.connect(_sync_gate)
	_refine_border()
	mining = MiningLayer.new()
	mining.name = "Mining"
	mining.y_sort_enabled = true
	mining.map = self
	add_child(mining)
	move_child(mining, get_node("Props").get_index() + 1)


func _build_pond() -> void:
	# O que estava desenhado ali (árvore, pedra, moitas, sombras e folhas) sai para a água entrar.
	for group in ["Props", "Sombras", "Copas"]:
		var holder := get_node_or_null(group)
		if holder == null:
			continue
		for child in holder.get_children():
			if child is Node2D and POND.has_point(world_to_cell((child as Node2D).global_position)):
				child.free()
	var cells := {}
	for x in range(POND.position.x, POND.end.x):
		for y in range(POND.position.y, POND.end.y):
			cells[Vector2i(x, y)] = true
	WaterPond.paint(self, cells, get_node("Caminho"))


## Árvore não nasce nem fica no poço.
func fence_keepout(cell: Vector2i) -> bool:
	return POND.has_point(cell) or super.fence_keepout(cell)


## Células livres da área de mineração (sem obstáculo fixo, entrada ou saída, nem colada nelas).
func rock_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var reserved := {}
	for entry in _children_of("Entries"):
		var cell := world_to_cell((entry as Node2D).global_position)
		for d in [Vector2i.ZERO, Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			reserved[cell + d] = true
	for x in range(mine_area.position.x, mine_area.end.x):
		for y in range(mine_area.position.y, mine_area.end.y):
			var cell := Vector2i(x, y)
			if is_inside(cell) and not mining_blocked(cell) and not reserved.has(cell) and get_warp(cell) == null:
				out.append(cell)
	return out


## Obstáculo fixo do mapa (as pedras quebráveis também ocupam o Obstacles, mas não contam aqui).
func mining_blocked(cell: Vector2i) -> bool:
	if mining != null and mining.has_rock(cell):
		return false
	return is_blocked(cell)


## O paredão ocupa espaço acima da grade jogável. A câmera pode mostrar o topo
## sem deslocar a chegada, a lavoura de pedras ou as posições dos saves.
const CLIFF_TOP := 128.0

func get_world_rect() -> Rect2:
	return super.get_world_rect().grow_side(SIDE_TOP, CLIFF_TOP)


func _build_mine_entrance() -> void:
	var cliff := Sprite2D.new()
	cliff.name = "ParedaoNorte"
	cliff.texture = preload("res://assets/mining/paredao_norte.png")
	cliff.centered = false
	cliff.scale = Vector2(0.5, 0.5)
	# A soleira pintada fica sobre as duas células da passagem.
	cliff.position = Vector2(0, (MINE_ENTRANCE[0].y + 1) * ground.tile_set.tile_size.y)
	cliff.offset = Vector2(0, -cliff.texture.get_height())
	get_node("Props").add_child(cliff)
	gate.name = "PortaFechada"
	gate.texture = preload("res://assets/mining/porta_lavrada.png") # a 2x entra no upgrade abaixo
	gate.centered = false
	gate.position = cliff.offset + Vector2(885, 188)
	cliff.add_child(gate)
	GroundArt.upgrade(cliff) # paredao_norte_2x.png (29/11): a porta filha é compensada
	GroundArt.upgrade(gate) # porta_lavrada_2x.png (03/12): mesmo lugar e tamanho no mundo
	_use_modular(cliff, MODULAR_CLIFF) # Pedreira modular (Codex, 23/12): o paredão das quatro estações
	var bounds := ground.get_used_rect()
	var solid := obstacles.get_used_cells()[0]
	for x in range(bounds.position.x, bounds.end.x):
		var cell := Vector2i(x, MINE_ENTRANCE[0].y)
		obstacles.set_cell(cell, obstacles.get_cell_source_id(solid), obstacles.get_cell_atlas_coords(solid), obstacles.get_cell_alternative_tile(solid))
	for cell in MINE_ENTRANCE:
		obstacles.erase_cell(cell)
	var warp := Warp.new()
	warp.name = "ParaMina"
	warp.cells.assign(MINE_ENTRANCE)
	warp.target_map = "mine"
	warp.target_entry = "chegada"
	get_node("Warps").add_child(warp)
	var entry := Marker2D.new()
	entry.name = "mina"
	entry.position = ground.map_to_local(MINE_ENTRY)
	get_node("Entries").add_child(entry)

## História 2 (16/12): a Mina Velha abre quando a Joana escora a entrada com o mapa do pai (quest
## "O mapa do pai", que pede a picareta). Quem já desceu num save anterior conserva a passagem.
func _sync_gate() -> void:
	var locked := not GameState.mine_open()
	# Portão lavrado do Codex (19/12): se a mina abre com o jogador aqui, a trava sai e o portão abre.
	if not locked and gate.visible and is_inside_tree() and BedRoutine.animate and ResourceLoader.exists(OPEN_GATE):
		_open_gate()
	else:
		gate.visible = locked
	if locked and locked_door == null:
		locked_door = Interactable.new()
		locked_door.kind = Interactable.Kind.DOOR
		locked_door.display_name = "Portão da mina"
		locked_door.locked_message = _locked_message()
		locked_door.cells.assign(MINE_ENTRANCE)
		add_interactable(locked_door)
		var wall := MINE_ENTRANCE[0] + Vector2i.LEFT
		for cell in MINE_ENTRANCE:
			obstacles.set_cell(cell, obstacles.get_cell_source_id(wall), obstacles.get_cell_atlas_coords(wall), obstacles.get_cell_alternative_tile(wall))
	elif locked:
		locked_door.locked_message = _locked_message()
	elif not locked and locked_door != null:
		remove_interactable(locked_door)
		locked_door = null
		for cell in MINE_ENTRANCE:
			obstacles.erase_cell(cell)


const OPEN_GATE := "res://assets/buildings/portas/porta_lavrada_2x.png"


## Abre o portão uma vez (12 quadros a 12 fps: a trava sai nos 4 primeiros) e some no fim.
func _open_gate() -> void:
	var still := gate.texture
	gate.texture = load(OPEN_GATE)
	gate.hframes = 12
	gate.vframes = 2
	var tween := create_tween()
	tween.tween_method(func(f: float) -> void: gate.frame_coords = Vector2i(int(f), 0), 0.0, 11.99, 1.0)
	tween.tween_callback(func() -> void:
		gate.visible = false
		gate.texture = still
		gate.hframes = 1
		gate.vframes = 1)


## O que o portão fechado diz: o caminho até a Joana abrir a mina.
func _locked_message() -> String:
	if not GameState.has_shop_tool(GameData.PICKAXE):
		return "O portão da Mina Velha está fechado desde o desabamento. Sem picareta, nem adianta chegar perto."
	if GameState.quest_status("mapa_do_pai") == "active":
		return "O portão continua fechado. A Joana espera as pedras e o cobre para escorar a entrada."
	return "O portão da Mina Velha está fechado e a escora está podre. A Joana, a ferreira, conhece essas galerias."


func get_warp(cell: Vector2i) -> Warp:
	if gate.visible and cell in MINE_ENTRANCE:
		return null
	return super.get_warp(cell)


## O atlas local segue o layout dos props comuns em densidade dupla. A copa já tem
## o pivô de profundidade corrigido pelo GameMap antes desta troca.
func _refine_border() -> void:
	for group in [$Props, $Copas]:
		for node in group.get_children():
			var sprite := node as Sprite2D
			if sprite == null or sprite.texture != preload("res://assets/tilesets/props_32.png"):
				continue
			sprite.texture = preload("res://assets/mining/borda_pedreira.png")
			sprite.region_rect = Rect2(sprite.region_rect.position * 2, sprite.region_rect.size * 2)
			sprite.offset *= 2
			sprite.scale *= 0.5
			GroundArt.upgrade(sprite) # borda_pedreira_2x.png (29/11), se houver
			_use_modular(sprite, MODULAR_BORDER)


## Pedreira modular (Codex, 23/12): mesma folha 2x (tamanho igual), redesenhada e com as variantes da
## estação ao lado, que o SeasonArt troca. Só a textura muda: posição, escala, offset, recorte e a porta
## filha ficam como o GroundArt deixou.
const MODULAR_CLIFF := "res://assets/mining/modular/paredao_norte_2x.png"
const MODULAR_BORDER := "res://assets/mining/modular/borda_pedreira_2x.png"


static func _use_modular(sprite: Sprite2D, path: String) -> void:
	if sprite.texture == null or not ResourceLoader.exists(path):
		return
	var modular := load(path) as Texture2D
	if modular != null and modular.get_size() == sprite.texture.get_size():
		sprite.texture = modular
