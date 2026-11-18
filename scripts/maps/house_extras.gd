## Ampliações da casa (Fase 7, Pacote R), montadas por código no mapa "house" conforme a melhoria
## "house": nível 2 põe o fogão a lenha (Usar abre a cozinha), nível 3 a cômoda do quarto novo.
## Bloqueiam as células na camada Obstacles; somem se um save mais antigo for carregado.
class_name HouseExtras
extends Node2D

## Dois pixels de arte por unidade do mundo, como no personagem.
const ART_SCALE := Vector2(0.5, 0.5)
const ROOM_FINISH := preload("res://assets/interior/moveis_quarto.tres")
const STOVE_TEXTURE := preload("res://assets/interior/fogao.png")
const SHELF_TEXTURE := preload("res://assets/interior/comoda.png")
## Tile qualquer da camada Obstacles (ela é invisível; só a célula ocupada importa).
const OBSTACLE_ATLAS := Vector2i(3, 2)

var map: GameMap
var stove: Interactable
var shelf: Sprite2D
## Baú de casa (mochila limitada): o sprite já existe no house.tscn; aqui ele vira objeto de Usar.
var chest: Interactable


static func attach(target: GameMap) -> HouseExtras:
	if String(target.map_id) != "house":
		return null
	var extras := HouseExtras.new()
	extras.name = "HouseExtras"
	extras.map = target
	target.add_child(extras)
	return extras


func _ready() -> void:
	_build_tv()
	if DebugTools.enabled():
		_build_trapdoor()
	chest = Interactable.new()
	chest.name = "Bau"
	chest.kind = Interactable.Kind.CHEST
	chest.display_name = "Baú"
	chest.cells.assign([GameData.HOUSE_CHEST_CELL])
	map.add_interactable(chest)
	GameState.upgrades_changed.connect(refresh)
	GameState.state_replaced.connect(refresh)
	refresh()


func refresh() -> void:
	var level := GameState.upgrade_level("house")
	if level >= 2 and stove == null:
		_build_stove()
	elif level < 2 and stove != null:
		_block(GameData.HOUSE_STOVE_CELL, false)
		map.remove_interactable(stove)
		stove = null
	if level >= 3 and shelf == null:
		_build_shelf()
	elif level < 3 and shelf != null:
		for cell in GameData.HOUSE_SHELF_CELLS:
			_block(cell, false)
		shelf.queue_free()
		shelf = null


## TV da sala: começa desligada; Usar liga e abre a escolha de canal (main.watch_tv). A tela (TvSet)
## fica por cima da arte, no mesmo lugar e tamanho.
const TV_TEXTURE := preload("res://assets/interior/tv.png")
var tv: Interactable
var tv_set: TvSet


func _build_tv() -> void:
	tv = Interactable.new()
	tv.name = "TV"
	tv.kind = Interactable.Kind.TV
	tv.display_name = "TV"
	tv.cells.assign([GameData.TV_CELL])
	var sprite := Sprite2D.new()
	sprite.texture = TV_TEXTURE
	sprite.material = ROOM_FINISH
	sprite.set_instance_shader_parameter("saturation", 0.59)
	sprite.set_instance_shader_parameter("foot_width", 0.65)
	sprite.scale = ART_SCALE
	sprite.centered = false
	var tile := Vector2(map.ground.tile_set.tile_size)
	sprite.position = map.ground.map_to_local(GameData.TV_CELL) + Vector2(-tile.x / 2, tile.y / 2)
	sprite.offset = Vector2(0, -TV_TEXTURE.get_height())
	tv.add_child(sprite)
	tv_set = TvSet.new()
	tv_set.name = "Tela"
	tv_set.scale = sprite.scale
	tv_set.centered = false
	tv_set.position = sprite.position
	tv_set.offset = sprite.offset
	tv.add_child(tv_set)
	map.add_interactable(tv)
	_block(GameData.TV_CELL, true)


## Alçapão para a sala de debug (só em builds de depuração): canto da casa, ao lado do baú.
const TRAPDOOR_CELL := Vector2i(8, 4)
var trapdoor: Interactable


func _build_trapdoor() -> void:
	trapdoor = Interactable.new()
	trapdoor.name = "Alcapao"
	trapdoor.kind = Interactable.Kind.DOOR
	trapdoor.display_name = "Sala de debug"
	trapdoor.target_map = "debug_room"
	trapdoor.target_entry = "escada"
	trapdoor.cells.assign([TRAPDOOR_CELL])
	var hatch := Sprite2D.new()
	hatch.texture = preload("res://assets/interior/alcapao.png")
	hatch.scale = ART_SCALE
	hatch.position = map.cell_to_world(TRAPDOOR_CELL) - map.global_position
	trapdoor.add_child(hatch)
	map.add_interactable(trapdoor)
	_block(TRAPDOOR_CELL, true)


func has_stove() -> bool:
	return stove != null


func has_shelf() -> bool:
	return shelf != null


func _build_stove() -> void:
	stove = Interactable.new()
	stove.name = "Fogao"
	stove.kind = Interactable.Kind.STOVE
	stove.display_name = "Fogão a lenha"
	stove.cells.assign([GameData.HOUSE_STOVE_CELL])
	var sprite := Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = STOVE_TEXTURE
	sprite.material = ROOM_FINISH
	sprite.set_instance_shader_parameter("saturation", 0.67)
	sprite.scale = ART_SCALE
	sprite.centered = false
	# Pé do fogão no fundo da célula, como a cama e os móveis do build_interiors.
	var tile := Vector2(map.ground.tile_set.tile_size)
	# Posição na base (para a ordem de profundidade); o desenho sobe pelo offset.
	sprite.position = map.ground.map_to_local(GameData.HOUSE_STOVE_CELL) + Vector2(-tile.x / 2, tile.y / 2)
	sprite.offset = Vector2(0, -STOVE_TEXTURE.get_height())
	stove.add_child(sprite)
	var utensils := Sprite2D.new()
	utensils.texture = preload("res://assets/interior/utensilios.png")
	utensils.scale = ART_SCALE
	utensils.position = sprite.position + Vector2(32, -STOVE_TEXTURE.get_height() * ART_SCALE.y - 10)
	stove.add_child(utensils)
	map.add_interactable(stove)
	_block(GameData.HOUSE_STOVE_CELL, true)


func _build_shelf() -> void:
	shelf = Sprite2D.new()
	shelf.name = "EstanteQuarto"
	shelf.texture = SHELF_TEXTURE
	shelf.material = ROOM_FINISH
	shelf.set_instance_shader_parameter("shadow_shift", -2.0)
	shelf.scale = ART_SCALE
	shelf.centered = false
	var tile := Vector2(map.ground.tile_set.tile_size)
	var first: Vector2i = GameData.HOUSE_SHELF_CELLS[0]
	shelf.position = map.ground.map_to_local(first) + Vector2(-tile.x / 2, tile.y / 2)
	shelf.offset = Vector2(0, -SHELF_TEXTURE.get_height())
	var props := map.get_node_or_null("Props")
	(props if props != null else map).add_child(shelf)
	for cell in GameData.HOUSE_SHELF_CELLS:
		_block(cell, true)


func _block(cell: Vector2i, blocked: bool) -> void:
	if blocked:
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
	else:
		map.obstacles.erase_cell(cell)
