## Lenha e mato da fazenda (Pacote T): desenha cada um, bloqueia a célula (Obstacles) enquanto ele
## existe e conta os golpes do machado. O que nasce no dia vem do GameState.refresh_debris (uma vez
## por dia, ao abrir o mapa); os golpes num toco pela metade não são salvos.
## Mato: Usar com qualquer coisa na mão arranca (fibra). Galho e toco: só com o machado (madeira).
class_name DebrisLayer
extends Node2D

## Lenha, galho e mato em densidade 2x (30/11): quadros de 64x64, desenhados em escala 0,5.
const SHEET := preload("res://assets/farm/lenha_2x.png")
const SCALE := 0.5

enum Outcome { NONE, HIT, CLEARED, TIRED, FULL, NEED_AXE }

var map: GameMap
## Golpes já dados (Vector2i -> int).
var hits := {}
var _sprites := {}
var _blocked := {}
var _obstacle_tile := []


static func attach(game_map: GameMap) -> DebrisLayer:
	if not GameData.DEBRIS_MAPS.has(String(game_map.map_id)):
		return null
	var layer := DebrisLayer.new()
	layer.name = "Debris"
	layer.y_sort_enabled = true
	layer.map = game_map
	game_map.add_child(layer)
	return layer


func _ready() -> void:
	var used := map.obstacles.get_used_cells()
	if not used.is_empty():
		_obstacle_tile = [map.obstacles.get_cell_source_id(used[0]), map.obstacles.get_cell_atlas_coords(used[0]),
			map.obstacles.get_cell_alternative_tile(used[0])]
	GameState.debris_changed.connect(func(map_id: String) -> void:
		if map_id == String(map.map_id):
			_sync())
	GameState.state_replaced.connect(func() -> void:
		hits.clear() # carregar um save: tocos inteiros de novo (o load não cria lenha nova)
		_sync())
	GameState.refresh_debris(String(map.map_id), spawn_cells())
	_sync()


## Onde pode nascer: as células da coleta do mapa, fora da lavoura ampliada (mesmo antes da
## melhoria), da estrada, longe das entradas e de onde o jogador está.
func spawn_cells() -> Array[Vector2i]:
	var near := {}
	for entry in map._children_of("Entries"):
		var cell := map.world_to_cell((entry as Node2D).global_position)
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				near[cell + Vector2i(dx, dy)] = true
	if GameState.has_player_cell and GameState.player_map_id == String(map.map_id):
		for dx in [-1, 0, 1]:
			for dy in [-1, 0, 1]:
				near[GameState.player_cell + Vector2i(dx, dy)] = true
	var out: Array[Vector2i] = []
	for cell in map.forage_cells():
		if near.has(cell) or GameData.FIELD_EXPANSION.has_point(cell) or map.is_road(cell):
			continue
		out.append(cell)
	return out


func has_debris(cell: Vector2i) -> bool:
	return GameState.debris_at(String(map.map_id), cell) != ""


func _energy_cost(kind: String) -> int:
	return GameState.tool_cost(int(GameData.DEBRIS[kind]["energy"]))


## O que aconteceria com Usar nessa célula com o item na mão (sem mudar nada).
func check(cell: Vector2i, item_id: String) -> Outcome:
	var kind := GameState.debris_at(String(map.map_id), cell)
	if kind == "":
		return Outcome.NONE
	var d: Dictionary = GameData.DEBRIS[kind]
	if String(d["tool"]) != "" and item_id != d["tool"]:
		return Outcome.NEED_AXE
	if not GameState.has_room_for(GameState.debris_drop(kind, item_id)[0]):
		return Outcome.FULL
	return Outcome.HIT if GameState.has_energy(_energy_cost(kind)) else Outcome.TIRED


## Um golpe (ou puxão, no mato). Gasta energia; no último golpe some e dá o material.
## Retorna {outcome, item_id, amount}.
## from = célula de quem bateu (os efeitos saem para o lado dele).
func strike(cell: Vector2i, item_id: String, from: Variant = null) -> Dictionary:
	var allowed := check(cell, item_id)
	if allowed != Outcome.HIT:
		return {"outcome": allowed, "item_id": "", "amount": 0}
	var kind := GameState.debris_at(String(map.map_id), cell)
	GameState.spend_energy(_energy_cost(kind))
	hits[cell] = int(hits.get(cell, 0)) + 1
	var toward := Vector2(from - cell) if from is Vector2i and from != cell else Vector2.DOWN
	var at := to_local(map.cell_to_world(cell)) + Vector2(0, -6) + toward.normalized() * 4.0
	if int(hits[cell]) < int(GameData.DEBRIS[kind]["hits"]):
		_shake(cell)
		WoodFx.hit(self, at, toward, int(hits[cell]), kind)
		return {"outcome": Outcome.HIT, "item_id": "", "amount": 0, "hits": int(hits[cell])}
	hits.erase(cell)
	var drop := GameState.clear_debris(String(map.map_id), cell, item_id)
	var amount := int(drop.get("amount", 0))
	if String(GameData.DEBRIS[kind]["tool"]) == "":
		WoodFx.pull_weeds(self, at + Vector2(0, 4))
	else:
		var icon := GameData.item_icon(String(drop.get("item_id", ""))) if String(drop.get("item_id", "")) != "" else null
		WoodFx.split(self, at, toward, halves(kind) if kind == "stump" else [], icon, amount)
		if kind == "branch":
			WoodFx.leaves(self, at + Vector2(0, -2), 5)
	return {"outcome": Outcome.CLEARED, "item_id": drop.get("item_id", ""), "amount": amount}


func _sync() -> void:
	var cells: Dictionary = GameState.debris.get(String(map.map_id), {}).get("cells", {})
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
			# Arte da estação (11/12): usa a variante da lenha/mato quando o Codex entregar.
			sprite.texture = SeasonArt.texture_for(SHEET, GameState.season()) if SeasonArt.is_outdoor(map) else SHEET
			sprite.hframes = 3
			sprite.frame = int(GameData.DEBRIS[cells[key]]["frame"])
			sprite.scale = Vector2.ONE * SCALE
			# Posição na base da célula (ordem de profundidade); o desenho sobe pelo offset.
			sprite.position = to_local(map.cell_to_world(cell)) + Vector2(0, 12)
			sprite.offset = Vector2(0, -14) / SCALE
			sprite.set_meta("debris", cells[key])
			add_child(sprite)
			_sprites[cell] = sprite
		if not _blocked.has(cell) and not _obstacle_tile.is_empty() and map.obstacles.get_cell_source_id(cell) == -1:
			map.obstacles.set_cell(cell, _obstacle_tile[0], _obstacle_tile[1], _obstacle_tile[2])
			_blocked[cell] = true


## Golpe que não derrubou: o toco achata e balança (como quem leva a pancada) e ganha mais uma
## rachadura (desenhada por cima, uma a mais por golpe).
func _shake(cell: Vector2i) -> void:
	var sprite: Sprite2D = _sprites.get(cell)
	if sprite == null:
		return
	var base := sprite.position
	sprite.scale = Vector2(1.12, 0.88) * SCALE
	var tween := create_tween()
	tween.tween_property(sprite, "scale", Vector2(0.95, 1.06) * SCALE, 0.06)
	tween.parallel().tween_property(sprite, "position", base + Vector2(2, 0), 0.04)
	tween.tween_property(sprite, "scale", Vector2.ONE * SCALE, 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(sprite, "position", base - Vector2(1, 0), 0.05)
	tween.tween_property(sprite, "position", base, 0.04)
	_crack(sprite, int(hits.get(cell, 0)))


func _crack(sprite: Sprite2D, count: int) -> void:
	var cracks: Node2D = sprite.get_node_or_null("Rachaduras")
	if cracks == null:
		cracks = Node2D.new()
		cracks.name = "Rachaduras"
		cracks.position = sprite.offset
		cracks.scale = Vector2.ONE / SCALE # as rachaduras são desenhadas em px do mundo
		sprite.add_child(cracks)
		cracks.draw.connect(func() -> void:
			var dark := Color8(58, 34, 18)
			var light := Color8(240, 200, 140)
			var lines := [[Vector2(0, -9), Vector2(-2, -6), Vector2(-1, -3), Vector2(-4, 1)],
				[Vector2(1, -9), Vector2(3, -5), Vector2(2, -2), Vector2(5, 3)],
				[Vector2(-1, -6), Vector2(-5, -5)]]
			for i in mini(int(cracks.get_meta("count", 0)), lines.size()):
				var points: Array = lines[i]
				for k in points.size() - 1:
					cracks.draw_line((points[k] as Vector2).floor(), (points[k + 1] as Vector2).floor(), dark, 1.0)
					cracks.draw_rect(Rect2((points[k] as Vector2).floor() + Vector2(1, 0), Vector2.ONE), light))
	cracks.set_meta("count", count)
	cracks.queue_redraw()


## As duas metades do desenho (esquerda e direita), para o efeito do toco se partindo.
func halves(kind: String) -> Array:
	var frame := int(GameData.DEBRIS[kind]["frame"])
	var size := SHEET.get_height()
	var out := []
	for side in 2:
		var atlas := AtlasTexture.new()
		atlas.atlas = SHEET
		atlas.region = Rect2(frame * size + side * size / 2, 0, size / 2, size)
		atlas.set_meta("draw_scale", SCALE) # folha 2x: o efeito desenha na metade
		out.append(atlas)
	return out
