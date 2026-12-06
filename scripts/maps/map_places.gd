## Põe no mapa os lugares definidos em dados (GameData.PLACES, PlaceDefinition): cria o Interactable
## com o desenho e bloqueia as células. Roda ao abrir o mapa, antes dos moradores (o caminho deles
## já desvia) e de novo ao carregar um save (lugares que dependem de flag).
class_name MapPlaces
extends Node

var map: GameMap
var _nodes: Array[Interactable] = []
var _blocked: Array[Vector2i] = []
var _obstacle_tile := []
var _entries: Array[Marker2D] = []


static func attach(game_map: GameMap) -> MapPlaces:
	var node := MapPlaces.new()
	node.name = "MapPlaces"
	node.map = game_map
	game_map.add_child(node)
	node.build()
	return node


static func places_for(map_id: String) -> Array[PlaceDefinition]:
	var out: Array[PlaceDefinition] = []
	for place: PlaceDefinition in GameData.PLACES.values():
		if place.map_id == map_id and (place.needs_flag == "" or GameState.has_flag(place.needs_flag)) and _condition_ok(place.condition):
			out.append(place)
	return out


static func _condition_ok(condition: String) -> bool:
	match condition:
		"":
			return true
		"fair_day":
			return GameState.fair_day()
		"festival_day":
			return GameState.festival_today() != ""
	if condition.begins_with("upgrade:"):
		var parts := condition.split(":")
		return parts.size() == 3 and GameState.upgrade_level(parts[1]) >= int(parts[2])
	return false


func _ready() -> void:
	GameState.state_replaced.connect(build)
	GameState.places_changed.connect(build)
	GameState.restore_changed.connect(build)
	GameState.mail_changed.connect(_refresh_indicators)
	GameState.upgrades_changed.connect(build)


## Envelope do aviso de carta em densidade 2x (32x32), desenhado em 0.5 = 16 px lógicos.
const MAIL_FLAG := preload("res://assets/ui/aviso_carta_2x.png")
const MAIL_FLAG_SCALE := 0.5
var _time := 0.0


func _process(delta: float) -> void:
	_time += delta
	for node in _nodes:
		var flag := node.get_node_or_null("Aviso") as Sprite2D
		if flag != null and flag.visible:
			flag.position.y = flag.get_meta("base_y") + roundf(sin(_time * 4.0) * 2.0)


func _refresh_indicators() -> void:
	for node in _nodes:
		var flag := node.get_node_or_null("Aviso") as Sprite2D
		if flag != null:
			flag.visible = GameState.mail_unread() > 0


func build() -> void:
	if map == null:
		return
	for node in _nodes:
		if is_instance_valid(node):
			map.remove_interactable(node)
	_nodes.clear()
	for marker in _entries:
		if is_instance_valid(marker):
			marker.queue_free()
	_entries.clear()
	for cell in _blocked:
		map.obstacles.erase_cell(cell)
	_blocked.clear()
	var used := map.obstacles.get_used_cells()
	if _obstacle_tile.is_empty() and not used.is_empty():
		_obstacle_tile = [map.obstacles.get_cell_source_id(used[0]), map.obstacles.get_cell_atlas_coords(used[0]),
			map.obstacles.get_cell_alternative_tile(used[0])]
	for place in places_for(String(map.map_id)):
		_nodes.append(_make(place))


## Desenho do lugar com a base no pé (origem do nó pai = meio da base). Arte 2x: escala 0.5 e o
## offset em pixels da textura, para a base continuar 1 px abaixo do pé e o tamanho não dobrar.
static func make_art(place: PlaceDefinition) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = "Arte"
	sprite.texture = place.texture
	sprite.centered = false
	sprite.scale = Vector2.ONE * place.texture_scale
	sprite.offset = Vector2(-place.texture.get_width() / 2.0, -place.texture.get_height() + 1.0 / place.texture_scale)
	ContactShadow.apply(sprite)
	return sprite


func _make(place: PlaceDefinition) -> Interactable:
	var node := Interactable.new()
	node.name = place.id
	node.kind = place.kind
	node.display_name = place.display_name
	node.cells = place.cells.duplicate()
	node.target_map = place.target_map
	node.target_entry = place.target_entry
	if place.locked_message != "":
		node.locked_message = place.locked_message
	node.shop_id = place.shop_id
	var tile := Vector2(map.ground.tile_set.tile_size)
	# Pé do desenho: meio da base da célula `foot` (y-sort pela base, como os outros prédios).
	node.position = map.ground.map_to_local(place.foot) + Vector2(place.foot_offset_x, tile.y / 2.0 - 1.0)
	if place.texture != null:
		node.add_child(make_art(place))
	if place.entry_id != "":
		var holder := map.get_node_or_null("Entries")
		if holder != null and holder.get_node_or_null(place.entry_id) == null:
			var marker := Marker2D.new()
			marker.name = place.entry_id
			marker.position = map.ground.map_to_local(place.entry_cell)
			holder.add_child(marker)
			_entries.append(marker)
	if place.indicator == "mail":
		var flag := Sprite2D.new()
		flag.name = "Aviso"
		flag.texture = MAIL_FLAG
		flag.scale = Vector2.ONE * MAIL_FLAG_SCALE
		var top := -(place.art_size().y if place.texture != null else 32.0) - 6.0
		flag.position = Vector2(0, top)
		flag.set_meta("base_y", top)
		flag.visible = GameState.mail_unread() > 0
		node.add_child(flag)
	map.add_interactable(node)
	for cell: Vector2i in place.cells + place.blocked:
		if not _obstacle_tile.is_empty() and map.obstacles.get_cell_source_id(cell) == -1:
			map.obstacles.set_cell(cell, _obstacle_tile[0], _obstacle_tile[1], _obstacle_tile[2])
			_blocked.append(cell)
	return node
