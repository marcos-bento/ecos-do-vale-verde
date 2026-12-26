## Mapa da fazenda: GameMap com lavoura. A área cultivável vem SOMENTE do custom data "plantable"
## dos tiles do Ground.
class_name FarmMap
extends GameMap

@onready var soil: TileMapLayer = $SoilVisual
@onready var player_spawn: Marker2D = $PlayerSpawn
@onready var farming: FarmingController = $FarmingController

## Pasto dos animais (Pacote G): área livre de gramado a leste do caminho, e o cocho logo acima dela.
## Criados por código (não estão no farm.tscn gerado por tools/build_farm.gd); se o mapa mudar,
## ajuste aqui e mantenha a área sem obstáculos (o teste de consistência confere).
@export var pasture := Rect2i(20, 6, 6, 6)
@export var trough_cell := Vector2i(23, 5)

## Cerca da divisa (atualização dos mapas): a fazenda é fechada em volta; a única passagem é a estrada
## de pedra no sul (ParaEstrada, que leva à Estrada do Vale). A cerca é só desenho: a borda já é
## bloqueada no Obstacles. Não cobre os troncos de árvore e as pedras que já estão na borda.
## As peças (reta, curva, "T", "X"...) vêm do FenceKit, que liga a cerca da divisa com as cercas que o
## jogador põe encostadas nela.

## Pacote Abrigos (19/12): o galinheiro e o curral da Aurora ficam no pasto (data/places). Células por
## baixo do desenho deles: o bicho não anda lá e não nasce árvore (a do canto saiu).
const SHELTER_ART := [Rect2i(20, 6, 3, 3), Rect2i(23, 9, 4, 3)]

var animals: AnimalController
var field_marks: Node2D
## Pacote V: os golens da fazenda (desenho).
var golem_layer: GolemLayer


func _ready() -> void:
	_build_pasture()
	_build_shelter_entries()
	_build_workbench()
	_build_border_fence()
	golem_layer = GolemLayer.new()
	golem_layer.name = "Golems"
	golem_layer.setup(ground)
	add_child(golem_layer)
	move_child(golem_layer, $CropsVisual.get_index() + 1)
	super._ready()
	_build_field_expansion()


## Cocho (Interactable bloqueado no Obstacles) e o controlador dos animais, antes do GameMap
## registrar os Interactables.
func _build_pasture() -> void:
	var trough := Interactable.new()
	trough.name = "Cocho"
	trough.display_name = "Cocho"
	trough.kind = Interactable.Kind.FEEDER
	trough.cells.assign([trough_cell])
	trough.position = ground.map_to_local(trough_cell)
	var sprite := Sprite2D.new()
	sprite.texture = preload("res://assets/animals/cocho.png")
	sprite.hframes = 2
	sprite.offset = Vector2(0, -8)
	trough.add_child(sprite)
	get_node("Interactables").add_child(trough)
	trough.y_sort_enabled = true
	var used := obstacles.get_used_cells()
	if not used.is_empty():
		obstacles.set_cell(trough_cell, obstacles.get_cell_source_id(used[0]), obstacles.get_cell_atlas_coords(used[0]), obstacles.get_cell_alternative_tile(used[0]))
	animals = AnimalController.new()
	animals.name = "Animals"
	animals.y_sort_enabled = true
	animals.setup(self, pasture, trough_cell, sprite)
	for rect: Rect2i in SHELTER_ART:
		for x in range(rect.position.x, rect.end.x):
			for y in range(rect.position.y, rect.end.y):
				animals.excluded.append(Vector2i(x, y))
	add_child(animals)
	move_child(animals, $CropsVisual.get_index() + 1)


## Entradas de quem sai do galinheiro e do curral (o MapPlaces também cria; aqui elas existem sempre,
## mesmo com o abrigo em ruína, para a porta de dentro ter para onde levar).
func _build_shelter_entries() -> void:
	var holder := get_node_or_null("Entries")
	for place_id: String in ["galinheiro", "curral"]:
		var place: PlaceDefinition = GameData.PLACES[place_id]
		if holder != null and holder.get_node_or_null(place.entry_id) == null:
			var marker := Marker2D.new()
			marker.name = place.entry_id
			marker.position = ground.map_to_local(place.entry_cell)
			holder.add_child(marker)


## Bancada de trabalho (Pacote T), ao lado da caixa de envio: Usar abre o craft.
func _build_workbench() -> void:
	var bench := Interactable.new()
	bench.name = "Bancada"
	bench.display_name = "Bancada"
	bench.kind = Interactable.Kind.WORKBENCH
	bench.cells.assign([GameData.WORKBENCH_CELL])
	var texture: Texture2D = preload("res://assets/buildings/bancada.png")
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.material = preload("res://assets/buildings/sombra_terreiro.tres")
	sprite.scale = Vector2(0.5, 0.5)
	sprite.centered = false
	var tile := Vector2(ground.tile_set.tile_size)
	# O nó fica na base da célula (ordem de profundidade); o desenho sobe pelo offset.
	bench.position = ground.map_to_local(GameData.WORKBENCH_CELL) + Vector2(0, tile.y / 2)
	sprite.position = Vector2(-tile.x / 2, 0)
	sprite.offset = Vector2(0, -texture.get_height())
	bench.add_child(sprite)
	get_node("Interactables").add_child(bench)
	var used := obstacles.get_used_cells()
	if not used.is_empty():
		obstacles.set_cell(GameData.WORKBENCH_CELL, obstacles.get_cell_source_id(used[0]), obstacles.get_cell_atlas_coords(used[0]), obstacles.get_cell_alternative_tile(used[0]))


func is_plantable(cell: Vector2i) -> bool:
	if not is_inside(cell) or is_blocked(cell):
		return false
	if GameState.upgrade_level("field") >= 2 and GameData.FIELD_EXPANSION.has_point(cell):
		return not _is_path(cell) and not is_water(cell) # lavoura ampliada (Pacote H-06)
	var data := ground.get_cell_tile_data(cell)
	return data != null and bool(data.get_custom_data("plantable"))


## Estrada de pedra (desenhada, sem camada Caminho): as linhas do tools/build_farm.gd a partir de
## y = 4, com uma célula de folga de cada lado, e o terreiro da casa. Lenha e objetos não ficam aí.
const ROAD_ROWS := [[18, 20], [17, 18], [16, 17], [15, 16], [15, 16], [16, 17], [16, 17], [17, 18], [17, 18], [17, 18],
	[16, 17], [15, 16], [14, 15], [14, 15], [15, 16], [15, 16]]
const ROAD_TOP := 4
const YARD := Rect2i(18, 3, 7, 2)


func is_road(cell: Vector2i) -> bool:
	if super.is_road(cell) or YARD.has_point(cell):
		return true
	var row := cell.y - ROAD_TOP
	if row < 0 or row >= ROAD_ROWS.size():
		return false
	return cell.x >= int(ROAD_ROWS[row][0]) - 1 and cell.x <= int(ROAD_ROWS[row][1]) + 1


## Pontos ao longo da estrada de pedra (px do mapa), sem as pontas: onde as poças da chuva tentam cair.
func road_spots() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for row in range(1, ROAD_ROWS.size() - 1):
		var left := ground.map_to_local(Vector2i(int(ROAD_ROWS[row][0]), ROAD_TOP + row))
		var right := ground.map_to_local(Vector2i(int(ROAD_ROWS[row][1]), ROAD_TOP + row))
		for x in range(int(left.x) - 16, int(right.x) + 17, 8):
			out.append(Vector2(x, left.y))
	return out


func _is_path(cell: Vector2i) -> bool:
	var path := get_node_or_null("Caminho") as TileMapLayer
	return path != null and path.get_cell_source_id(cell) != -1


## Cerca nas bordas (menos nas saídas e onde já há pedra): peças de 32 com a base no fundo da célula,
## ordenadas por profundidade junto com o jogador. As árvores do desenho perto da divisa saem
## (fence_keepout), então a cerca passa inteira por onde elas estavam.
func _build_border_fence() -> void:
	var fence := Node2D.new()
	fence.name = "Cerca"
	fence.y_sort_enabled = true
	add_child(fence)
	var exits := {}
	for warp in _children_of("Warps"):
		if warp is Warp:
			for cell: Vector2i in (warp as Warp).cells:
				exits[cell] = true
	var solid := {}
	for prop in _children_of("Props"):
		var sprite := prop as Sprite2D
		if sprite != null and sprite.region_enabled and sprite.region_rect.size.y >= 20.0:
			var at := world_to_cell(sprite.position + Vector2(sprite.region_rect.size.x / 2.0, -4))
			if not fence_keepout(at):
				solid[at] = true
	var bounds := ground.get_used_rect()
	for y in range(bounds.position.y, bounds.end.y):
		for x in range(bounds.position.x, bounds.end.x):
			var cell := Vector2i(x, y)
			var side := x == bounds.position.x or x == bounds.end.x - 1
			var top_bottom := y == bounds.position.y or y == bounds.end.y - 1
			if not (side or top_bottom) or exits.has(cell) or solid.has(cell):
				continue
			var piece := Sprite2D.new()
			piece.centered = false
			piece.position = ground.map_to_local(cell) + Vector2(0, 14)
			fence.add_child(piece)
			fence_cells.append(cell)
			_fence_pieces[cell] = piece
	refresh_fence()
	GameState.placed_changed.connect(func(changed: String) -> void:
		if changed == String(map_id):
			refresh_fence())


## Liga as peças: cada uma olha as vizinhas (cerca da divisa e cercas postas pelo jogador).
func refresh_fence() -> void:
	var all := fence_set()
	for cell: Vector2i in _fence_pieces:
		var piece := _fence_pieces[cell] as Sprite2D
		if not is_instance_valid(piece):
			continue
		FenceKit.apply(piece, FenceKit.mask_of(cell, all))
		var size := FenceKit.piece_size(piece)
		piece.offset = Vector2(-size.x / 2.0, -size.y)


## Todas as células com cerca neste mapa: a da divisa e as postas pelo jogador.
func fence_set() -> Dictionary:
	var all := {}
	for cell: Vector2i in fence_cells:
		all[cell] = true
	var placed: Dictionary = GameState.placed.get(String(map_id), {})
	for key: String in placed:
		if String(placed[key]) == "fence":
			all[GameState.key_to_cell(key)] = true
	return all


## Árvore não fica (nem nasce) colada na cerca da divisa: na linha da cerca e na vizinha, e no
## norte duas linhas (a copa sobe por cima da cerca). Pedido do Marcos, 29/11.
func fence_keepout(cell: Vector2i) -> bool:
	if super.fence_keepout(cell):
		return true
	if SHELTER_ART.any(func(r: Rect2i) -> bool: return r.has_point(cell)):
		return true
	var bounds := ground.get_used_rect()
	return cell.x <= bounds.position.x + 1 or cell.x >= bounds.end.x - 2 \
		or cell.y <= bounds.position.y + 2 or cell.y >= bounds.end.y - 2


var _fence_pieces := {}


## Células da cerca (testes).
var fence_cells: Array[Vector2i] = []


## Terra marcada onde a lavoura cresce, depois da melhoria (só desenho; a regra é is_plantable).
func _build_field_expansion() -> void:
	field_marks = Node2D.new()
	field_marks.name = "LavouraAmpliada"
	field_marks.draw.connect(_draw_field_marks)
	add_child(field_marks)
	move_child(field_marks, $SoilVisual.get_index())
	GameState.upgrades_changed.connect(field_marks.queue_redraw)
	GameState.state_replaced.connect(field_marks.queue_redraw)


func _draw_field_marks() -> void:
	if GameState.upgrade_level("field") < 2:
		return
	var size := Vector2(ground.tile_set.tile_size)
	var rect := GameData.FIELD_EXPANSION
	var atlas := preload("res://assets/tilesets/terra_fertil_32.png")
	var corners := [Vector2i(-1, -1), Vector2i.UP, Vector2i.LEFT, Vector2i.ZERO]
	for x in range(rect.position.x, rect.end.x + 1):
		for y in range(rect.position.y, rect.end.y + 1):
			var cell := Vector2i(x, y)
			var mask := 0
			for i in corners.size():
				var neighbor: Vector2i = cell + corners[i]
				if rect.has_point(neighbor) and is_plantable(neighbor):
					mask |= 1 << i
			if mask != 0:
				var piece: Vector2i = preload("res://scripts/maps/terrain_corners.gd").PIECES[mask]
				var uv := Vector2(Vector2i(x % 4, y % 4) * 4 + piece) * size
				field_marks.draw_texture_rect_region(atlas, Rect2(ground.map_to_local(cell) - size, size), Rect2(uv, size))


## Fora do pasto (Pacote L: a coleta não nasce no meio dos animais).
func forage_cells() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for cell in super.forage_cells():
		if not pasture.grow(1).has_point(cell):
			out.append(cell)
	return out


func get_farming() -> FarmingController:
	return farming


func get_animals() -> AnimalController:
	return animals
