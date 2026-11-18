## Objetos que o jogador pôs no chão (Pacote T): cerca, espantalho, irrigador, móveis e o baú de
## madeira (e as máquinas de produtos). Desenha cada um com a base no fundo da célula (ordem de profundidade) e bloqueia a
## célula na camada Obstacles enquanto ele está lá. O estado é do GameState.placed.
class_name PlacedLayer
extends Node2D

var map: GameMap
var _sprites := {}
var _blocked := {}
var _obstacle_tile := []


static func attach(game_map: GameMap) -> PlacedLayer:
	var layer := PlacedLayer.new()
	layer.name = "Placed"
	layer.y_sort_enabled = true
	layer.map = game_map
	game_map.add_child(layer)
	return layer


func _ready() -> void:
	var used := map.obstacles.get_used_cells()
	_obstacle_tile = [map.obstacles.get_cell_source_id(used[0]), map.obstacles.get_cell_atlas_coords(used[0]),
		map.obstacles.get_cell_alternative_tile(used[0])] if not used.is_empty() else [0, Vector2i(3, 2), 0]
	GameState.placed_changed.connect(func(map_id: String) -> void:
		if map_id == String(map.map_id):
			_sync())
	GameState.state_replaced.connect(_sync)
	GameState.artisan_changed.connect(func(map_id: String) -> void:
		if map_id == String(map.map_id):
			_sync_artisan())
	GameState.time_changed.connect(func(_m: int) -> void: _sync_artisan())
	_sync()


func sprite_at(cell: Vector2i) -> Sprite2D:
	return _sprites.get(cell)


func _sync() -> void:
	var cells: Dictionary = GameState.placed.get(String(map.map_id), {})
	for cell: Vector2i in _sprites.keys():
		var key := GameState.cell_to_key(cell)
		if not cells.has(key) or (_sprites[cell] as Sprite2D).get_meta("item_id") != cells[key]:
			(_sprites[cell] as Sprite2D).queue_free()
			_sprites.erase(cell)
	for cell: Vector2i in _blocked.keys():
		if not cells.has(GameState.cell_to_key(cell)):
			map.obstacles.erase_cell(cell)
			_blocked.erase(cell)
	var tile := Vector2(map.ground.tile_set.tile_size)
	for key: String in cells:
		var cell := GameState.key_to_cell(key)
		if not _sprites.has(cell):
			var texture: Texture2D = GameData.PLACED_TEXTURES.get(cells[key])
			var sprite := Sprite2D.new()
			sprite.texture = texture
			sprite.centered = false
			if cells[key] == "wooden_chest":
				sprite.scale = Vector2(0.5, 0.5)
			sprite.position = to_local(map.cell_to_world(cell)) + Vector2(-tile.x / 2, tile.y / 2)
			sprite.offset = Vector2((tile.x / sprite.scale.x - texture.get_width()) / 2.0, -texture.get_height())
			sprite.set_meta("item_id", cells[key])
			add_child(sprite)
			_sprites[cell] = sprite
		if not _blocked.has(cell) and map.obstacles.get_cell_source_id(cell) == -1:
			map.obstacles.set_cell(cell, _obstacle_tile[0], _obstacle_tile[1], _obstacle_tile[2])
			_blocked[cell] = true
	_sync_artisan()


## Máquinas de produtos: o produto aparece em cima, apagado enquanto trabalha e balançando quando
## fica pronto.
func _sync_artisan() -> void:
	var map_id := String(map.map_id)
	for cell: Vector2i in _sprites:
		var sprite := _sprites[cell] as Sprite2D
		var work := GameState.artisan_at(map_id, cell)
		var bubble := sprite.get_node_or_null("Produto") as Sprite2D
		if work.is_empty():
			if bubble != null:
				bubble.queue_free()
			continue
		if bubble == null:
			bubble = Sprite2D.new()
			bubble.name = "Produto"
			bubble.scale = Vector2(0.5, 0.5)
			sprite.add_child(bubble)
		bubble.texture = GameData.get_item(work["output"]).icon
		var top := Vector2(sprite.offset.x + sprite.texture.get_width() / 2.0, sprite.offset.y - 8)
		var ready := GameState.artisan_ready(map_id, cell)
		bubble.set_meta("ready", ready)
		bubble.modulate = Color(1, 1, 1, 1.0 if ready else 0.4)
		bubble.position = top
		bubble.set_meta("top", top)
	set_process(_sprites.values().any(func(s: Sprite2D) -> bool:
		var b := s.get_node_or_null("Produto")
		return b != null and not b.is_queued_for_deletion() and b.get_meta("ready", false)))


func _process(_delta: float) -> void:
	var bob := sin(Time.get_ticks_msec() / 220.0) * 2.0
	for sprite: Sprite2D in _sprites.values():
		var bubble := sprite.get_node_or_null("Produto") as Sprite2D
		if bubble != null and bubble.get_meta("ready", false):
			bubble.position = bubble.get_meta("top") + Vector2(0, bob)


## Produto em cima da máquina (para os testes): null se ela está parada.
func artisan_bubble(cell: Vector2i) -> Sprite2D:
	var sprite := sprite_at(cell)
	return null if sprite == null else sprite.get_node_or_null("Produto") as Sprite2D
