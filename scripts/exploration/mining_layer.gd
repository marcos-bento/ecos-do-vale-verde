## Pedras quebráveis de um mapa de mineração (Pacote L-08): desenha cada pedra, bloqueia a célula
## (Obstacles) enquanto ela existe e conta os golpes. As pedras do dia vêm do GameState.refresh_rocks;
## os golpes de uma pedra pela metade não são salvos (sair do mapa ou do jogo zera a pedra).
class_name MiningLayer
extends Node2D

## Rochas 2x (Codex, 29/11): quadros de 128 px, desenhados com metade da escala de antes.
const SHEET := preload("res://assets/mining/rochas_2x.png")
## Cor dos cacos que voam de cada pedra.
const CHIP_TINT := {"stone": Color8(158, 150, 142), "copper": Color8(196, 120, 72), "iron": Color8(112, 104, 108), "quartz": Color8(226, 214, 232)}
## Rachadura que cresce a cada golpe (em px do mapa, a partir do meio da pedra; cada golpe soma um galho).
const CRACK_STAGES := [
	[Vector2(0, -7), Vector2(-2, -3), Vector2(1, -1), Vector2(-1, 3)],
	[Vector2(1, -1), Vector2(4, 1), Vector2(3, 5)],
	[Vector2(-2, -3), Vector2(-6, -2), Vector2(-7, 2)],
]

enum Outcome { NONE, HIT, BROKEN, TIRED, FULL }

var map: QuarryMap
## Golpes já dados em cada pedra (Vector2i -> int).
var hits := {}
var _sprites := {}
var _blocked := {}
var _obstacle_tile := []


func _ready() -> void:
	var used := map.obstacles.get_used_cells()
	if not used.is_empty():
		_obstacle_tile = [map.obstacles.get_cell_source_id(used[0]), map.obstacles.get_cell_atlas_coords(used[0]),
			map.obstacles.get_cell_alternative_tile(used[0])]
	GameState.rocks_changed.connect(func(map_id: String) -> void:
		if map_id == String(map.map_id):
			_sync())
	GameState.state_replaced.connect(func() -> void:
		hits.clear() # carregar um save: pedras inteiras de novo
		_sync())
	GameState.refresh_rocks(String(map.map_id), map.rock_cells())
	_sync()


func has_rock(cell: Vector2i) -> bool:
	return GameState.rock_at(String(map.map_id), cell) != ""


func check_strike(cell: Vector2i) -> Outcome:
	var kind := GameState.rock_at(String(map.map_id), cell)
	if kind.is_empty():
		return Outcome.NONE
	if not GameState.has_room_for(GameData.ROCKS[kind]["drop"]):
		return Outcome.FULL
	return Outcome.HIT if GameState.has_energy(_energy_cost()) else Outcome.TIRED


func _energy_cost() -> int:
	return GameState.tool_cost(GameData.MINING_ENERGY)


## Um golpe de picareta na célula. Gasta energia (+1 na tempestade); a pedra quebra no último golpe.
## from = célula de quem bateu (faíscas e cacos saem para aquele lado). Retorna {outcome, item_id}.
func strike(cell: Vector2i, from: Variant = null) -> Dictionary:
	var allowed := check_strike(cell)
	if allowed != Outcome.HIT:
		return {"outcome": allowed, "item_id": ""}
	var kind := GameState.rock_at(String(map.map_id), cell)
	GameState.spend_energy(_energy_cost())
	hits[cell] = int(hits.get(cell, 0)) + 1
	var tint: Color = CHIP_TINT.get(kind, StrikeFx.CHIP_COLORS[1])
	var point := _impact_point(cell, from)
	# Pacote U: picareta melhor, um golpe a menos por nível.
	if int(hits[cell]) < total_hits(kind):
		_sync_crack(cell)
		_shake(cell, from)
		# Faíscas e fragmentos do Codex (20/12); sem a arte, as partículas antigas.
		if MiningFx.sparks(self, point, int(hits[cell]), MiningFx.QUARRY_SCALE) != null:
			MiningFx.fragments(self, point, kind, MiningFx.QUARRY_SCALE)
			StrikeFx.shake(self, 1.0 + 0.4 * int(hits[cell]), 0.12)
		else:
			StrikeFx.hit(self, point, _toward(cell, from), int(hits[cell]), tint)
		return {"outcome": Outcome.HIT, "item_id": ""}
	var strokes := int(hits[cell])
	hits.erase(cell)
	# A quebra desenhada sai da posição e da escala da pedra, pegas antes de ela sumir.
	var rock: Sprite2D = _sprites.get(cell)
	var broke: Sprite2D = null
	if rock != null:
		var size: Vector2 = rock.get_meta("base_scale", rock.scale)
		var base := to_local(map.cell_to_world(cell)) + Vector2(0, -4)
		broke = MiningFx.shatter(self, MiningFx.quarry_break_path(kind), base, size.x)
	if broke != null:
		MiningFx.sparks(self, point, strokes, MiningFx.QUARRY_SCALE)
		MiningFx.fragments(self, point, kind, MiningFx.QUARRY_SCALE)
		MiningFx.dust(self, to_local(map.cell_to_world(cell)) + Vector2(0, 6), MiningFx.QUARRY_SCALE)
		StrikeFx.shake(self, 3.0, 0.22)
	else:
		StrikeFx.shatter(self, point, _toward(cell, from), tint)
	var drop := GameState.break_rock(String(map.map_id), cell)
	return {"outcome": Outcome.BROKEN, "item_id": drop}


## Golpes para quebrar a pedra (Pacote U: picareta melhor, um a menos por nível).
func total_hits(kind: String) -> int:
	return maxi(1, int(GameData.ROCKS[kind]["hits"]) - (GameState.upgrade_level("pickaxe") - 1))


## Direção do golpe (da pedra para quem bateu); sem saber, de baixo.
static func _toward(cell: Vector2i, from: Variant) -> Vector2:
	return Vector2(from - cell) if from is Vector2i and from != cell else Vector2.DOWN


## Onde a picareta acerta: na face da pedra virada para o jogador.
func _impact_point(cell: Vector2i, from: Variant) -> Vector2:
	var center := to_local(map.cell_to_world(cell)) + Vector2(0, -8)
	return center + _toward(cell, from).normalized() * 5.0


func _sync() -> void:
	var cells: Dictionary = GameState.rocks.get(String(map.map_id), {}).get("cells", {})
	for cell: Vector2i in _sprites.keys():
		if not cells.has(GameState.cell_to_key(cell)):
			(_sprites[cell] as Sprite2D).queue_free()
			_sprites.erase(cell)
			hits.erase(cell)
	for cell: Vector2i in _blocked.keys():
		if not cells.has(GameState.cell_to_key(cell)):
			map.obstacles.erase_cell(cell)
			_blocked.erase(cell)
	for key: String in cells:
		var cell := GameState.key_to_cell(key)
		if not _sprites.has(cell):
			var sprite := Sprite2D.new()
			sprite.texture = SHEET
			sprite.hframes = 4
			var variation := posmod(cell.x * 7 + cell.y * 11, 5)
			sprite.scale = Vector2.ONE * (0.22 + variation * 0.0125)
			sprite.frame = int(GameData.ROCKS[cells[key]]["frame"])
			sprite.position = to_local(map.cell_to_world(cell)) + Vector2(0, -4)
			add_child(sprite)
			_sprites[cell] = sprite
		_sync_crack(cell)
		if not _blocked.has(cell) and not _obstacle_tile.is_empty() and not map.obstacles.get_cell_source_id(cell) != -1:
			map.obstacles.set_cell(cell, _obstacle_tile[0], _obstacle_tile[1], _obstacle_tile[2])
			_blocked[cell] = true


func _sync_crack(cell: Vector2i) -> void:
	var sprite: Sprite2D = _sprites[cell]
	var holder := sprite.get_node_or_null("Crack") as Node2D
	if not hits.has(cell):
		if holder != null:
			holder.hide()
		if sprite.has_node("Rachadura"):
			sprite.get_node("Rachadura").hide()
		return
	# Rachaduras desenhadas pelo Codex (20/12): filha da pedra em escala 1 (acompanha a escala variável e
	# a sacudida), coluna pelo dano, linha fixa por célula. Sem a arte, os traços antigos.
	var kind := GameState.rock_at(String(map.map_id), cell)
	var column := MiningFx.crack_column(int(hits[cell]), total_hits(kind)) if kind != "" else -1
	var drawn := sprite.get_node_or_null("Rachadura") as Sprite2D
	var path := MiningFx.DIR + "rachaduras_pedreira_%s_2x.png" % kind
	if column >= 0 and ResourceLoader.exists(path):
		if drawn == null:
			drawn = MiningFx.crack_sprite(path, posmod(cell.x * 5 + cell.y * 3, 3), column, 1.0)
			sprite.add_child(drawn)
		drawn.frame = (drawn.frame / 4) * 4 + column
		drawn.show()
		if holder != null:
			holder.hide()
		return
	if holder == null:
		holder = Node2D.new()
		holder.name = "Crack"
		holder.scale = Vector2.ONE / sprite.scale # O traço usa unidades do mapa (a pedra é desenhada menor).
		sprite.add_child(holder)
	for child in holder.get_children():
		child.queue_free()
	for stage in mini(int(hits[cell]), CRACK_STAGES.size()):
		# Sombra escura e um fio claro ao lado: a rachadura parece funda.
		for layer in 2:
			var line := Line2D.new()
			line.width = 1.4 if layer == 0 else 0.7
			line.default_color = Color("#3d3332") if layer == 0 else Color(1, 1, 1, 0.35)
			var shift := Vector2.ZERO if layer == 0 else Vector2(0.8, 0.6)
			for point: Vector2 in CRACK_STAGES[stage]:
				line.add_point(point + shift)
			holder.add_child(line)
	holder.show()


## Pedra treme, achata um pouco e pisca clara no golpe (empurrada para longe de quem bateu).
func _shake(cell: Vector2i, from: Variant = null) -> void:
	var sprite: Sprite2D = _sprites.get(cell)
	if sprite == null:
		return
	if sprite.has_meta("base_scale"):
		sprite.scale = sprite.get_meta("base_scale")
	else:
		sprite.set_meta("base_scale", sprite.scale)
	var size: Vector2 = sprite.get_meta("base_scale")
	var base := to_local(map.cell_to_world(cell)) + Vector2(0, -4)
	var push := -_toward(cell, from).normalized() * 2.0
	sprite.position = base
	var tween := create_tween()
	tween.tween_property(sprite, "position", base + push, 0.03)
	tween.parallel().tween_property(sprite, "scale", size * Vector2(1.08, 0.9), 0.03)
	tween.tween_property(sprite, "position", base - push * 0.5, 0.05)
	tween.parallel().tween_property(sprite, "scale", size * Vector2(0.96, 1.04), 0.05)
	tween.tween_property(sprite, "position", base, 0.05)
	tween.parallel().tween_property(sprite, "scale", size, 0.05)
	sprite.self_modulate = Color(1.45, 1.4, 1.3)
	create_tween().tween_property(sprite, "self_modulate", Color.WHITE, 0.14)
