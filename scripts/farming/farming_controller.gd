## Valida ações de cultivo no grid, altera o GameState e mantém os visuais em dia.
## Não grava save: só o estado da sessão.
class_name FarmingController
extends Node

## Ação concluída (só sucessos), para efeitos visuais e sonoros. crop_id: a cultura envolvida, se houver
## (na colheita o tile já foi limpo quando o sinal sai).
signal action_performed(cell: Vector2i, outcome: Outcome, crop_id: String)

enum Outcome {
	TILLED, PLANTED, WATERED, HARVESTED,
	NOT_PLANTABLE, ALREADY_TILLED, NOT_TILLED, OCCUPIED, NO_SEED,
	ALREADY_WATERED, ALREADY_MATURE, NOT_MATURE, NO_CROP, NO_ENERGY, NOTHING_EQUIPPED,
	OUT_OF_SEASON, BACKPACK_FULL,
}
enum Action { NONE, TILL, PLANT, WATER, HARVEST }

const OUTCOME_MESSAGES := {
	Outcome.TILLED: "Terra arada.",
	Outcome.PLANTED: "Semente plantada.",
	Outcome.WATERED: "Terra regada.",
	Outcome.HARVESTED: "Colheita feita!",
	Outcome.NOT_PLANTABLE: "Só dá para arar a terra marrom do campo.",
	Outcome.ALREADY_TILLED: "Esta terra já está arada.",
	Outcome.NOT_TILLED: "Esta terra precisa ser arada.",
	Outcome.OCCUPIED: "Já tem uma planta aqui.",
	Outcome.NO_SEED: "Sem sementes. Compre no Empório, na vila.",
	Outcome.ALREADY_WATERED: "Já foi regada hoje.",
	Outcome.ALREADY_MATURE: "Está pronta para colher.",
	Outcome.NOT_MATURE: "Ainda não está madura.",
	Outcome.NO_CROP: "Não há nada para colher aqui.",
	Outcome.NO_ENERGY: "Sem energia. Durma na cama de casa para recuperar.",
	Outcome.NOTHING_EQUIPPED: "Escolha uma ferramenta ou semente.",
	Outcome.OUT_OF_SEASON: "Não é época desta semente.",
	Outcome.BACKPACK_FULL: GameData.FULL_BACKPACK,
}
const ACTION_NAMES := {
	Action.NONE: "-",
	Action.TILL: "arar",
	Action.PLANT: "plantar",
	Action.WATER: "regar",
	Action.HARVEST: "colher",
}

## Custos temporários (plano §3.1).
@export var till_energy_cost: int = 2
@export var plant_energy_cost: int = 1
@export var water_energy_cost: int = 1
@export var harvest_energy_cost: int = 1
## Tile do atlas usado para terra arada no SoilVisual.
@export var tilled_atlas_coords: Vector2i = Vector2i(2, 1)
## Tile alternativo (mais escuro) do mesmo atlas para terra regada.
@export var wet_alternative_tile: int = 1

## A fazenda ou a estufa (C2): qualquer GameMap com SoilVisual, CropsVisual e is_plantable().
@onready var farm: GameMap = get_parent()
# Referência direta: o _ready do FarmMap (pai) roda depois do nosso.
@onready var soil: TileMapLayer = farm.get_node("SoilVisual")
@onready var crops_visual: Node2D = farm.get_node("CropsVisual")

## Vector2i -> Sprite2D da planta. Só apresentação: é refeito a partir do GameState.
var _crop_sprites := {}
## Lavoura nova: células bloqueadas por trepadeiras e as palhas desenhadas.
## Tom da planta queimada pela geada (FarmingController e amostra da Debug Room).
const FROST_TINT := Color(0.72, 0.84, 1.0)
var _trellis := {}
var _mulch_sprites := {}
const MULCH_TEXTURE := preload("res://assets/farm/palha_2x.png")
## Terra arada desenhada (23/12): em vez do ladrilho quadrado do SoilVisual (que continua com os
## dados, invisível), a terra fértil em peças de canto (grade dupla, como a lavoura ampliada): canteiros
## vizinhos se juntam e as bordas ficam irregulares. O molhado é uma segunda passada mais escura só nas
## células regadas, com a mesma borda orgânica.
const SOIL_SHEET := preload("res://assets/tilesets/terra_fertil_32_2x.png")
const SOIL_CORNERS := preload("res://scripts/maps/terrain_corners.gd")
const SOIL_DRY := Color(0.8, 0.68, 0.62)
const SOIL_WET := Color(0.6, 0.51, 0.52)
## Manchas suaves no tom (ruído em coordenadas do mundo), para a terra não ficar lisa.
const SOIL_SHADER := preload("res://assets/shaders/solo_umido.gdshader")
## Chão sem arar da lavoura num dia de chuva (encharcado, um pouco mais escuro).
const RAIN_GROUND := Color(0.8, 0.76, 0.76)
const RAIN_GROUND_LAYERS := ["TerraFertil", "LavouraAmpliada"]
const RAIN_GROUND_SPRING := ["LavouraBordas", "LavouraSulcos", "LavouraAmpliadaBordas", "LavouraAmpliadaSulcos"]
var soil_art: Node2D
## Quantas células o último uso bem-sucedido atingiu (ferramentas melhoradas atingem várias).
var last_count := 0
## O que a última colheita deu (com a qualidade: "turnip", "turnip@ouro"...).
var last_harvest := ""


func _ready() -> void:
	soil_art = Node2D.new()
	soil_art.name = "SoloArado"
	soil_art.position = soil.position
	soil_art.draw.connect(_draw_soil)
	soil_art.material = _soil_material()
	farm.add_child.call_deferred(soil_art)
	_place_soil_art.call_deferred()
	soil.visible = false
	GameState.farm_tile_changed.connect(_on_farm_tile_changed)
	GameState.state_replaced.connect(rebuild_visuals)
	GameState.weather_changed.connect(_apply_rain_ground)
	rebuild_visuals()
	_apply_rain_ground.call_deferred()


static var _soil_mat: ShaderMaterial


static func _soil_material() -> ShaderMaterial:
	if _soil_mat == null:
		var noise := FastNoiseLite.new()
		noise.seed = 23
		noise.frequency = 0.02
		noise.fractal_octaves = 3
		var texture := NoiseTexture2D.new()
		texture.noise = noise
		texture.seamless = true
		texture.width = 256
		texture.height = 256
		_soil_mat = ShaderMaterial.new()
		_soil_mat.shader = SOIL_SHADER
		_soil_mat.set_shader_parameter("noise", texture)
	return _soil_mat


## Logo acima do SoilVisual (abaixo das plantações).
func _place_soil_art() -> void:
	if is_instance_valid(soil_art) and soil_art.get_parent() == farm:
		farm.move_child(soil_art, soil.get_index() + 1)


## Desenha a terra arada (e, por cima, a molhada) em peças de canto.
func _draw_soil() -> void:
	var tilled := {}
	var wet := {}
	for cell: Vector2i in GameState.get_farm_cells(_map_id()):
		var tile := GameState.get_tile(_map_id(), cell)
		if tile.get("tilled", false):
			tilled[cell] = true
			if tile.get("watered_today", false):
				wet[cell] = true
	_draw_corners(tilled, SOIL_DRY)
	_draw_corners(wet, SOIL_WET)


func _draw_corners(cells: Dictionary, tint: Color) -> void:
	if cells.is_empty():
		return
	var size := Vector2(soil.tile_set.tile_size)
	var piece_px := Vector2(SOIL_SHEET.get_size()) / 16.0
	var corners := [Vector2i(-1, -1), Vector2i.UP, Vector2i.LEFT, Vector2i.ZERO]
	var done := {}
	for cell: Vector2i in cells:
		for offset: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.ONE]:
			var vertex: Vector2i = cell + offset
			if done.has(vertex):
				continue
			done[vertex] = true
			var mask := 0
			for i in corners.size():
				if cells.has(vertex + corners[i]):
					mask |= 1 << i
			if mask == 0:
				continue
			var piece: Vector2i = SOIL_CORNERS.PIECES[mask]
			var variant := Vector2i(posmod(vertex.x, 4), posmod(vertex.y, 4))
			var src := Rect2(Vector2(variant * 4 + piece) * piece_px, piece_px)
			soil_art.draw_texture_rect_region(SOIL_SHEET, Rect2(soil.map_to_local(vertex) - size, size), src, tint)


## Dia de chuva: a terra da lavoura que não foi arada também fica encharcada (mais escura).
func _apply_rain_ground() -> void:
	if not is_instance_valid(farm) or GameData.INDOOR_FIELDS.has(_map_id()):
		return
	var tint := RAIN_GROUND if GameState.is_wet_today() else Color.WHITE
	for layer_name: String in RAIN_GROUND_LAYERS:
		var layer := farm.get_node_or_null(layer_name) as CanvasItem
		if layer != null:
			layer.self_modulate = tint
	var spring := farm.get_node_or_null("ChaoPrimavera")
	if spring != null:
		for sprite_name: String in RAIN_GROUND_SPRING:
			var sprite := spring.get_node_or_null(sprite_name) as CanvasItem
			if sprite != null:
				sprite.self_modulate = tint


## O que o botão Usar faria nesta célula com o item (padrão: o equipado). Planta madura sempre colhe;
## fora isso, só a ação do item, e NONE se ela seria recusada (energia não conta: é checada ao usar).
func get_action(cell: Vector2i, item_id: String = "") -> Action:
	if item_id == "":
		item_id = GameState.equipped
	var tile := GameState.get_tile(_map_id(), cell)
	if _is_mature(tile):
		return Action.HARVEST
	var tilled: bool = tile.get("tilled", false)
	match action_for_item(item_id):
		Action.TILL:
			return Action.TILL if not tilled and farm.is_plantable(cell) else Action.NONE
		Action.WATER:
			return Action.WATER if tilled and not tile["watered_today"] else Action.NONE
		Action.PLANT:
			var can_plant := tilled and not tile.has("crop_id") and GameState.item_count(item_id) > 0 \
				and GameState.crop_in_season(GameData.crop_for_seed(item_id), _map_id())
			return Action.PLANT if can_plant else Action.NONE
	return Action.NONE


## Executa Usar com o item (padrão: o equipado); recusado, retorna o motivo.
## direction: para onde o jogador olha; enxada e regador melhorados (Pacote H) agem nas células em
## linha a partir de cell, gastando a energia de um uso só.
func try_use(cell: Vector2i, item_id: String = "", direction: Vector2i = Vector2i.ZERO) -> Outcome:
	if item_id == "":
		item_id = GameState.equipped
	last_count = 0
	if _is_mature(GameState.get_tile(_map_id(), cell)):
		return _counted(try_harvest(cell))
	var reach := GameState.tool_reach(item_id) if direction != Vector2i.ZERO else 1
	match action_for_item(item_id):
		Action.TILL:
			return try_till_line(cell, direction, reach) if reach > 1 else _counted(try_till(cell))
		Action.WATER:
			return try_water_line(cell, direction, reach) if reach > 1 else _counted(try_water(cell))
		Action.PLANT:
			return _counted(try_plant(cell, GameData.crop_for_seed(item_id)))
	return Outcome.NOTHING_EQUIPPED


func _counted(outcome: Outcome) -> Outcome:
	last_count = 1 if is_success(outcome) else 0
	return outcome


## Células em linha a partir de cell (cell incluída).
static func line_cells(cell: Vector2i, direction: Vector2i, reach: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for i in reach:
		out.append(cell + direction * i)
	return out


## Enxada melhorada: ara as células aráveis da linha por um custo só. Sem nenhuma arável, o motivo é o da primeira.
func try_till_line(cell: Vector2i, direction: Vector2i, reach: int) -> Outcome:
	var cells := line_cells(cell, direction, reach).filter(func(c: Vector2i) -> bool:
		return farm.is_plantable(c) and not GameState.is_tilled(_map_id(), c))
	if cells.is_empty():
		return try_till(cell)
	if not GameState.spend_energy(_cost(till_energy_cost)):
		return Outcome.NO_ENERGY
	for c: Vector2i in cells:
		GameState.set_tilled(_map_id(), c)
		action_performed.emit(c, Outcome.TILLED, "")
	last_count = cells.size()
	return Outcome.TILLED


## Regador melhorado: rega as células da linha que aceitam rega por um custo só.
func try_water_line(cell: Vector2i, direction: Vector2i, reach: int) -> Outcome:
	var cells := line_cells(cell, direction, reach).filter(func(c: Vector2i) -> bool:
		var tile := GameState.get_tile(_map_id(), c)
		return tile.get("tilled", false) and not tile["watered_today"] and not _is_mature(tile))
	if cells.is_empty():
		return try_water(cell)
	if not GameState.spend_energy(_cost(water_energy_cost)):
		return Outcome.NO_ENERGY
	for c: Vector2i in cells:
		GameState.set_watered(_map_id(), c)
		action_performed.emit(c, Outcome.WATERED, String(GameState.get_tile(_map_id(), c).get("crop_id", "")))
	last_count = cells.size()
	return Outcome.WATERED


## Ação que o item faz: enxada ara, regador rega, semente planta.
static func action_for_item(item_id: String) -> Action:
	match item_id:
		"hoe":
			return Action.TILL
		"watering_can":
			return Action.WATER
	return Action.PLANT if GameData.crop_for_seed(item_id) != "" else Action.NONE


## Custo de energia da ação; na tempestade, trabalhar ao ar livre cansa mais (+1).
## Tempestade +1, comida e anel (Pacote T) descontam: ver GameState.tool_cost.
func _cost(base: int) -> int:
	return GameState.tool_cost(base)


static func _is_mature(tile: Dictionary) -> bool:
	return tile.has("crop_id") and GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"])


## Enxada: valida tudo antes de gastar energia.
func try_till(cell: Vector2i) -> Outcome:
	if not farm.is_plantable(cell):
		return Outcome.NOT_PLANTABLE
	if GameState.is_tilled(_map_id(), cell):
		return Outcome.ALREADY_TILLED
	if not GameState.spend_energy(_cost(till_energy_cost)):
		return Outcome.NO_ENERGY
	GameState.set_tilled(_map_id(), cell)
	action_performed.emit(cell, Outcome.TILLED, "")
	return Outcome.TILLED


func try_plant(cell: Vector2i, crop_id: String) -> Outcome:
	var tile := GameState.get_tile(_map_id(), cell)
	if not tile.get("tilled", false):
		return Outcome.NOT_TILLED
	if tile.has("crop_id"):
		return Outcome.OCCUPIED
	var crop := GameData.get_crop(crop_id)
	if crop == null or GameState.item_count(crop.seed_item_id) < 1:
		return Outcome.NO_SEED
	if not GameState.crop_in_season(crop_id, _map_id()): # C2: na estufa, qualquer estação
		return Outcome.OUT_OF_SEASON
	if not GameState.spend_energy(_cost(plant_energy_cost)):
		return Outcome.NO_ENERGY
	GameState.remove_item(crop.seed_item_id, 1)
	GameState.plant_crop(_map_id(), cell, crop_id)
	action_performed.emit(cell, Outcome.PLANTED, crop_id)
	return Outcome.PLANTED


func try_water(cell: Vector2i) -> Outcome:
	var tile := GameState.get_tile(_map_id(), cell)
	if not tile.get("tilled", false):
		return Outcome.NOT_TILLED
	if tile["watered_today"]:
		return Outcome.ALREADY_WATERED
	if tile.has("crop_id") and GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"]):
		return Outcome.ALREADY_MATURE
	if not GameState.spend_energy(_cost(water_energy_cost)):
		return Outcome.NO_ENERGY
	GameState.set_watered(_map_id(), cell)
	action_performed.emit(cell, Outcome.WATERED, String(tile.get("crop_id", "")))
	return Outcome.WATERED


func try_harvest(cell: Vector2i) -> Outcome:
	var tile := GameState.get_tile(_map_id(), cell)
	if not tile.has("crop_id"):
		return Outcome.NO_CROP
	var crop := GameData.get_crop(tile["crop_id"])
	if not crop.is_mature(tile["growth_days"]):
		return Outcome.NOT_MATURE
	# Qualidade (prata, ouro): sorteada na hora, melhor com adubo.
	var produce := GameData.with_quality(crop.harvest_item_id, GameState.roll_crop_quality(_map_id(), cell))
	if not GameState.has_room_for(produce):
		return Outcome.BACKPACK_FULL
	if not GameState.spend_energy(_cost(harvest_energy_cost)):
		return Outcome.NO_ENERGY
	GameState.add_item(produce, crop.harvest_quantity)
	last_harvest = produce
	GameState.record("harvested", crop.harvest_item_id, crop.harvest_quantity)
	if crop.regrow_days > 0:
		GameState.regrow_crop(_map_id(), cell)
	else:
		GameState.clear_crop(_map_id(), cell)
	action_performed.emit(cell, Outcome.HARVESTED, crop.id)
	return Outcome.HARVESTED


static func is_success(outcome: Outcome) -> bool:
	return outcome in [Outcome.TILLED, Outcome.PLANTED, Outcome.WATERED, Outcome.HARVESTED]


static func message_for(outcome: Outcome) -> String:
	return OUTCOME_MESSAGES.get(outcome, "")


## Mensagem para o jogador, com o contexto da célula (F5-03): numa planta crescendo, diz quantos
## dias regados faltam; em terra não arada, se é campo (use a enxada) ou não é lugar de cultivo.
func message_at(cell: Vector2i, outcome: Outcome) -> String:
	var tile := GameState.get_tile(_map_id(), cell)
	if tile.has("crop_id") and outcome in [Outcome.ALREADY_TILLED, Outcome.OCCUPIED, Outcome.ALREADY_WATERED, Outcome.NOT_MATURE]:
		var crop := GameData.get_crop(tile["crop_id"])
		var left: int = crop.growth_days_required - int(tile["growth_days"])
		if left > 0:
			var when := "regada hoje" if tile["watered_today"] else "regue hoje"
			return "%s crescendo: falta%s %d dia%s regado%s (%s)." % [
				crop.display_name, "" if left == 1 else "m", left, "" if left == 1 else "s", "" if left == 1 else "s", when]
	if outcome == Outcome.OUT_OF_SEASON:
		var seed_crop := GameData.get_crop(GameData.crop_for_seed(GameState.equipped))
		if seed_crop != null:
			return "%s só cresce %s." % [seed_crop.display_name, GameData.seasons_text(seed_crop.seasons)]
	if outcome == Outcome.NOT_TILLED:
		return "Use a enxada aqui antes." if farm.is_plantable(cell) else "Aqui não é terra de cultivo."
	if outcome == Outcome.HARVESTED and GameData.quality_of(last_harvest) != "":
		return "Colheita %s: %s!" % ["de ouro" if GameData.quality_of(last_harvest) == "ouro" else "de prata", GameData.item_name(last_harvest)]
	if last_count > 1 and outcome in [Outcome.TILLED, Outcome.WATERED]:
		return "%s (%d células)" % [message_for(outcome).trim_suffix("."), last_count]
	return message_for(outcome)


func get_crop_sprite(cell: Vector2i) -> Sprite2D:
	return _crop_sprites.get(cell)


func get_crop_sprite_count() -> int:
	return _crop_sprites.size()


## Reconstrói o visual inteiro a partir do GameState (ao entrar no mapa, Novo Jogo e load).
func rebuild_visuals() -> void:
	soil.clear()
	for cell: Vector2i in _crop_sprites:
		(_crop_sprites[cell] as Sprite2D).free()
	_crop_sprites.clear()
	for cell: Vector2i in _trellis:
		farm.obstacles.erase_cell(cell)
	_trellis.clear()
	for cell: Vector2i in _mulch_sprites:
		(_mulch_sprites[cell] as Sprite2D).free()
	_mulch_sprites.clear()
	for cell: Vector2i in GameState.get_farm_cells(_map_id()):
		_update_cell(cell)


func _on_farm_tile_changed(map_id: String, cell: Vector2i) -> void:
	if map_id == _map_id():
		_update_cell(cell)


func _exit_tree() -> void:
	if GameState.weather_changed.is_connected(_apply_rain_ground):
		GameState.weather_changed.disconnect(_apply_rain_ground)


func _update_cell(cell: Vector2i) -> void:
	var tile := GameState.get_tile(_map_id(), cell)
	if tile.get("tilled", false):
		soil.set_cell(cell, 0, tilled_atlas_coords, wet_alternative_tile if tile["watered_today"] else 0)
	else:
		soil.erase_cell(cell)
	if is_instance_valid(soil_art):
		soil_art.queue_redraw()
	_update_crop_sprite(cell, tile)
	_update_trellis(cell, tile)
	_update_mulch(cell, tile)


## Trepadeira plantada bloqueia a célula (colisão e caminho), como um objeto posto; sai ao colher.
func _update_trellis(cell: Vector2i, tile: Dictionary) -> void:
	var wants := tile.has("crop_id") and GameData.get_crop(tile["crop_id"]).trellis
	if wants and not _trellis.has(cell):
		var obstacles: TileMapLayer = farm.obstacles
		if obstacles.get_cell_source_id(cell) == -1:
			var tile_spec := _obstacle_tile(obstacles)
			obstacles.set_cell(cell, tile_spec[0], tile_spec[1], tile_spec[2])
			_trellis[cell] = true
	elif not wants and _trellis.has(cell):
		farm.obstacles.erase_cell(cell)
		_trellis.erase(cell)


func _obstacle_tile(obstacles: TileMapLayer) -> Array:
	var used := obstacles.get_used_cells()
	for cell in used:
		if not _trellis.has(cell):
			return [obstacles.get_cell_source_id(cell), obstacles.get_cell_atlas_coords(cell), obstacles.get_cell_alternative_tile(cell)]
	return [0, Vector2i(3, 2), 0]


## Palha (2x, em escala 0.5) sobre a terra coberta; some na colheita.
func _update_mulch(cell: Vector2i, tile: Dictionary) -> void:
	var sprite: Sprite2D = _mulch_sprites.get(cell)
	if not tile.get("mulched", false):
		if sprite != null:
			sprite.free()
			_mulch_sprites.erase(cell)
		return
	if sprite == null:
		sprite = Sprite2D.new()
		sprite.name = "Palha_%d_%d" % [cell.x, cell.y]
		sprite.texture = MULCH_TEXTURE
		sprite.scale = Vector2(0.5, 0.5)
		sprite.position = soil.map_to_local(cell)
		soil.add_child(sprite)
		_mulch_sprites[cell] = sprite


## Há palha desenhada nesta célula? (testes)
func has_mulch_sprite(cell: Vector2i) -> bool:
	return _mulch_sprites.has(cell)


## A trepadeira desta célula está bloqueando a passagem? (testes)
func is_trellis_blocking(cell: Vector2i) -> bool:
	return _trellis.has(cell)


func _update_crop_sprite(cell: Vector2i, tile: Dictionary) -> void:
	var sprite: Sprite2D = _crop_sprites.get(cell)
	if not tile.has("crop_id"):
		if sprite != null:
			sprite.free()
			_crop_sprites.erase(cell)
		return
	var crop := GameData.get_crop(tile["crop_id"])
	var previous_frame := -1
	if sprite == null:
		sprite = Sprite2D.new()
		crops_visual.add_child(sprite)
		_crop_sprites[cell] = sprite
	else:
		previous_frame = sprite.frame
	crop.setup_sprite(sprite, soil.map_to_local(cell))
	sprite.frame = crop.stage_for(tile["growth_days"])
	# Vento do Codex (19/12): o WindFx do mapa põe a folha animada por cima (o estágio continua aqui).
	if crop.stages_texture_2x != null:
		sprite.set_meta("wind_crop", crop.id)
	# Geada: a planta fica azulada (não morre, mas a colheita sai sem qualidade).
	sprite.self_modulate = FROST_TINT if tile.get("frosted", false) else Color.WHITE
	if previous_frame >= 0 and sprite.frame != previous_frame:
		FarmFx.pop(sprite) # cresceu: muda de estágio com um pulinho


func _map_id() -> String:
	return String(farm.map_id)
