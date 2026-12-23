## Ampliações da casa (Fase 7, Pacote R), montadas por código no mapa "house" conforme a melhoria
## "house": nível 2 põe o fogão a lenha (Usar abre a cozinha), nível 3 a cômoda do quarto novo.
## Bloqueiam as células na camada Obstacles; somem se um save mais antigo for carregado.
class_name HouseExtras
extends Node2D

## Dois pixels de arte por unidade do mundo, como no personagem.
const ART_SCALE := Vector2(0.5, 0.5)
## Cabana modular (Codex, 22/12): fundo "fundo_cabana_neutro" (FundoQuarto, offset (64,16) a 0,5) e as
## peças com a sombra de contato no PNG, postas pela origem na arte do fundo e pela base de cada uma.
const STOVE_TEXTURE := preload("res://assets/interior/fogao_cabana_apagado.png")
const SHELF_TEXTURE := preload("res://assets/interior/comoda_cabana.png")
const UTENSILS_TEXTURE := preload("res://assets/interior/utensilios_cabana.png")
## Canto da arte do fundo no mapa (offset (64,16) a 0,5).
const ART_ORIGIN := Vector2(32, 8)
## Tile qualquer da camada Obstacles (ela é invisível; só a célula ocupada importa).
const OBSTACLE_ATLAS := Vector2i(3, 2)

var map: GameMap
var stove: Interactable
var shelf: Sprite2D
## Utensílios na parede, acima do fogão (nível 3, com o quarto novo).
var utensils: Sprite2D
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
		utensils.queue_free()
		utensils = null


## Peça na arte do fundo: nó na base (ordem de profundidade), desenho a partir da origem do PNG.
static func place_art(sprite: Sprite2D, origin: Vector2, base_y: float) -> void:
	sprite.scale = ART_SCALE
	sprite.centered = false
	sprite.position = ART_ORIGIN + (origin + Vector2(0, base_y)) * ART_SCALE
	sprite.offset = Vector2(0, -base_y)


## TV da sala: começa desligada; Usar liga e abre a escolha de canal (main.watch_tv). A tela (TvSet)
## fica por cima da arte, no mesmo lugar e tamanho.
const TV_TEXTURE := preload("res://assets/interior/tv_cabana.png")
## A tela da TV da cabana fica 8 px à esquerda e 10 px acima da tela da TV antiga (a folha tv_tela).
const TV_SCREEN_SHIFT := Vector2(-8, -10)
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
	place_art(sprite, Vector2(199, 98), 80)
	tv.add_child(sprite)
	tv_set = TvSet.new()
	tv_set.name = "Tela"
	tv_set.scale = sprite.scale
	tv_set.centered = false
	tv_set.position = sprite.position
	tv_set.offset = sprite.offset + TV_SCREEN_SHIFT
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
	place_art(sprite, Vector2(250, 69), 108)
	# Fogo animado, luz da chama e halo (InteriorLights.MODULAR "fogao_cabana").
	sprite.set_meta("luz_modular", {"kind": "fogao_cabana"})
	stove.add_child(sprite)
	map.add_interactable(stove)
	_block(GameData.HOUSE_STOVE_CELL, true)


func _build_shelf() -> void:
	shelf = Sprite2D.new()
	shelf.name = "EstanteQuarto"
	shelf.texture = SHELF_TEXTURE
	place_art(shelf, Vector2(66, 114), 64)
	var props := map.get_node_or_null("Props")
	(props if props != null else map).add_child(shelf)
	# Utensílios pendurados acima do fogão: na camada dos tapetes (logo acima do fundo, atrás de tudo).
	utensils = Sprite2D.new()
	utensils.name = "Utensilios"
	utensils.texture = UTENSILS_TEXTURE
	place_art(utensils, Vector2(288, 31), 43)
	var wall := map.get_node_or_null("TapetesCabana")
	(wall if wall != null else map).add_child(utensils)
	for cell in GameData.HOUSE_SHELF_CELLS:
		_block(cell, true)


func _block(cell: Vector2i, blocked: bool) -> void:
	if blocked:
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
	else:
		map.obstacles.erase_cell(cell)
