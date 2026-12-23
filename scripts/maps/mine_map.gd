## Um andar da mina (Pacote U). Uma cena só (mine.tscn): o andar vem de GameState.mine_floor e o
## desenho do MineFloor (semente da partida + andar). Rocha maciça em volta de um salão: cada rocha
## cavada (picareta) vira chão para sempre (GameState.mine). Veios dão minério, geodo, gema e Pedra
## Luminosa (que brilha no escuro); a escada para descer aparece quando se cava a rocha dela.
## Na chegada: escada para a Pedreira e o elevador. As máquinas do andar ficam na FactoryLayer.
class_name MineMap
extends GameMap

enum Outcome { NONE, HIT, CLEARED, TIRED, FULL, HARD }

const TILES := preload("res://assets/mine/mina_tiles.png")
## Escadas em densidade 2x (03/12): _add_station ajusta a escala pela largura (0,25), mesmo tamanho no mundo.
const LADDER_DOWN_TEXTURE := preload("res://assets/mine/escada_desce_2x.png")
const LADDER_UP_TEXTURE := preload("res://assets/mine/escada_sobe_2x.png")
## Elevador em densidade 2x (03/12, 128x256): _add_station ajusta a escala (0,25) e fica 32x64 no mundo.
const ELEVATOR_TEXTURE := preload("res://assets/mine/elevador_2x.png")
## Lampião do elevador 2x (centro da luz âmbar da arte, em px do mundo a partir da base da estação).
const ELEVATOR_LAMP := Vector2(12, -22)
const SOURCE := 0
const BEDROCK := Vector2i(4, 1)
const ORE_ROW := 2
const DEPOSIT_ROW := 3
const GLOW_COLOR := Color(0.45, 1.0, 0.92)

static var _tileset: TileSet
static var _light: GradientTexture2D

var floor_number := 1
var layout: MineFloor
var rock_layer: TileMapLayer
@onready var relief: TileMapLayer = $Relevo
## Golpes dados nas rochas (não salvos: sair do andar "cura" a rocha pela metade).
var hits := {}
var factory_layer: FactoryLayer
var _glows := {}
var _cracks: Node2D
## Rachaduras desenhadas pelo Codex (20/12) nas rochas golpeadas: Vector2i -> Sprite2D.
var _crack_sprites := {}
## Clima da mina: escuridão, névoa e a visão do jogador (MineLighting).
var lighting: MineLighting
## Mina Velha modular (Codex, 23/12): desenho novo do andar por cima das camadas de lógica.
var modular_art: MineModularArt
## História 5: o objeto da história neste andar (lampião, caderno ou Pedra-Mãe), ou null.
var relic: Interactable
## Objeto da história animado (a Pedra-Mãe) e o ritmo dele.
var relic_sprite: Sprite2D
var relic_fps := 0.0
var _relic_clock := 0.0


func _process(delta: float) -> void:
	if relic_sprite != null and is_instance_valid(relic_sprite):
		_relic_clock += delta
		relic_sprite.frame = int(_relic_clock * relic_fps) % (relic_sprite.hframes * relic_sprite.vframes)


func state_id() -> String:
	return "mine_%d" % floor_number


func _ready() -> void:
	floor_number = maxi(1, GameState.mine_floor)
	display_name = "Mina · andar %d" % floor_number
	var tileset := mine_tileset()
	ground.tile_set = tileset
	obstacles.tile_set = tileset
	rock_layer = TileMapLayer.new()
	rock_layer.name = "Rocha"
	rock_layer.tile_set = tileset
	add_child(rock_layer)
	move_child(rock_layer, ground.get_index() + 1)
	var band := mini((floor_number - 1) / 10, GameData.MINE_ROCK_TINTS.size() - 1)
	rock_layer.modulate = GameData.MINE_ROCK_TINTS[band]
	relief.tile_set = tileset
	relief.modulate = rock_layer.modulate
	# Atlas 2x (Codex, 29/11): mesma grade, desenhado pela folha mina_tiles_2x.png.
	var hd := GroundArt.hd_atlas_material(TILES)
	if hd != null:
		for layer: TileMapLayer in [ground, rock_layer, relief]:
			layer.material = hd
	layout = MineFloor.generate(GameState.weather_seed, floor_number)
	_build()
	# Pacote Águas: lago subterrâneo (andar 15 em diante), onde se pesca o bagre-cego e a enguia.
	if not layout.lake.is_empty():
		# O mapa ordena por altura e a água (meia célula acima) cairia por baixo do piso: o piso desce
		# uma camada e a água fica por cima dele (e por baixo da rocha, que vem depois).
		ground.z_index = -1
		WaterPond.paint(self, layout.lake, ground, WaterPond.MINE_SHORE)
	var ascent := _add_station("Subir", Interactable.Kind.LADDER_UP, LADDER_UP_TEXTURE, GameData.MINE_LADDER_UP)
	if floor_number == 1:
		_station_light(ascent, Vector2(0, -58), Color("#ffd69b"), 0.32, Vector2(0.52, 0.31))
	var lift := _add_station("Elevador", Interactable.Kind.ELEVATOR, ELEVATOR_TEXTURE, GameData.MINE_ELEVATOR)
	_station_light(lift, ELEVATOR_LAMP, Color("#ffbf76"), 0.36, Vector2(0.24, 0.24))
	if GameState.is_dug(floor_number, layout.ladder):
		_add_ladder_down()
	_add_relic()
	_cracks = Node2D.new()
	_cracks.name = "Rachaduras"
	_cracks.draw.connect(_draw_cracks)
	add_child(_cracks)
	super._ready()
	factory_layer = FactoryLayer.attach(self)
	lighting = MineLighting.attach(self)
	modular_art = MineModularArt.attach(self)
	GameState.state_replaced.connect(func() -> void:
		hits.clear()
		_sync_crack_sprites()
		if modular_art != null:
			modular_art.refresh())


## Tileset da mina feito por código (um atlas só, mina_tiles.png); a rocha dura da borda tem colisão
## e é o tile da camada Obstacles.
static func mine_tileset() -> TileSet:
	if _tileset != null:
		return _tileset
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(32, 32)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 0)
	var source := TileSetAtlasSource.new()
	source.texture = TILES
	source.texture_region_size = Vector2i(32, 32)
	for x in 9:
		for y in 4:
			source.create_tile(Vector2i(x, y))
	tileset.add_source(source, SOURCE)
	var data := source.get_tile_data(BEDROCK, 0)
	data.add_collision_polygon(0)
	data.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-16, -16), Vector2(16, -16), Vector2(16, 16), Vector2(-16, 16)]))
	_tileset = tileset
	return tileset


static func light_texture() -> GradientTexture2D:
	if _light != null:
		return _light
	_light = GradientTexture2D.new()
	_light.width = 128
	_light.height = 128
	_light.fill = GradientTexture2D.FILL_RADIAL
	_light.fill_from = Vector2(0.5, 0.5)
	_light.fill_to = Vector2(1.0, 0.5)
	var gradient := Gradient.new()
	gradient.set_color(0, Color(1, 1, 1, 1))
	gradient.set_color(1, Color(1, 1, 1, 0))
	_light.gradient = gradient
	return _light


func _build() -> void:
	var size := layout.size
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			ground.set_cell(cell, SOURCE, Vector2i(hash(cell) % 4 if (x * 7 + y * 3) % 5 else 4, 0))
			if layout.bedrock.has(cell):
				rock_layer.set_cell(cell, SOURCE, BEDROCK)
				obstacles.set_cell(cell, SOURCE, BEDROCK)
			elif layout.rock.has(cell) and not GameState.is_dug(floor_number, cell):
				_set_rock(cell)
			elif layout.deposits.has(cell):
				var frame := int(GameData.MINE_DEPOSITS[layout.deposits[cell]]["frame"])
				ground.set_cell(cell, SOURCE, Vector2i(frame, DEPOSIT_ROW))
				obstacles.set_cell(cell, SOURCE, BEDROCK)
				if layout.deposits[cell] == "glow":
					_add_glow(cell, 0.5)


	for x in size.x:
		for y in size.y:
			_update_relief(Vector2i(x, y))


## Somente as faces expostas recebem bisel, estratos frontais e sombra no piso.
func _update_relief(cell: Vector2i) -> void:
	if not Rect2i(Vector2i.ZERO, layout.size).has_point(cell):
		return
	relief.erase_cell(cell)
	if is_rock(cell):
		if cell.y < layout.size.y - 1 and not is_rock(cell + Vector2i.DOWN):
			relief.set_cell(cell, SOURCE, Vector2i(4 + posmod(cell.x, 4), 3))
	elif is_rock(cell + Vector2i.UP):
		relief.set_cell(cell, SOURCE, Vector2i(8, 3))


func _set_rock(cell: Vector2i) -> void:
	var ore := layout.ore_at(cell)
	if ore == "":
		rock_layer.set_cell(cell, SOURCE, Vector2i(posmod(hash([cell, floor_number]), 4), 1))
	else:
		var mineral: Dictionary = GameData.MINE_ORES[ore]
		var coords := Vector2i(mineral["frame"], mineral.get("row", ORE_ROW))
		if ore == "copper":
			var vein := posmod(hash([GameState.weather_seed, floor_number, cell]), 3)
			if vein > 0:
				coords = Vector2i(4 + vein, 0)
		rock_layer.set_cell(cell, SOURCE, coords)
		if ore == "glow":
			_add_glow(cell, 0.35)
	obstacles.set_cell(cell, SOURCE, BEDROCK)


func _add_glow(cell: Vector2i, strength: float) -> void:
	var light := PointLight2D.new()
	light.texture = light_texture()
	light.color = GLOW_COLOR
	light.energy = strength * 1.8
	light.texture_scale = 0.9
	light.position = cell_to_world(cell) - global_position
	add_child(light)
	_glows[cell] = light


func _add_station(title: String, kind: Interactable.Kind, texture: Texture2D, cell: Vector2i) -> Interactable:
	var station := Interactable.new()
	station.name = title
	station.display_name = title
	station.kind = kind
	station.cells.assign([cell])
	var tile := Vector2(ground.tile_set.tile_size)
	station.position = ground.map_to_local(cell) + Vector2(0, tile.y / 2)
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.scale = Vector2.ONE * (tile.x / texture.get_width())
	sprite.position = Vector2(-tile.x / 2, 0)
	sprite.offset = Vector2(0, -texture.get_height())
	station.add_child(sprite)
	get_node("Interactables").add_child(station)
	obstacles.set_cell(cell, SOURCE, BEDROCK)
	return station


func _station_light(station: Interactable, origin: Vector2, tint: Color, strength: float, extent: Vector2) -> void:
	var lamp := PointLight2D.new()
	lamp.texture = light_texture()
	lamp.position = origin
	lamp.color = tint
	lamp.energy = strength
	lamp.scale = extent
	station.add_child(lamp)


## História 5: põe no salão o objeto da história do andar (GameState.mine_relic), se houver.
func _add_relic() -> void:
	var relic_id := GameState.mine_relic(floor_number)
	var cell := layout.relic_cell()
	if relic_id == "" or cell.x < 0:
		return
	# Save antigo com máquina bem ali: o objeto vai para a célula livre de baixo.
	if not GameState.machine_at(floor_number, cell).is_empty():
		cell += Vector2i.DOWN
		if not GameState.machine_at(floor_number, cell).is_empty():
			return
	var spec: Dictionary = GameData.MINE_RELICS[relic_id]
	var station := Interactable.new()
	station.name = "Reliquia_" + relic_id
	station.display_name = String(spec["name"])
	station.kind = Interactable.Kind.NOTICE
	station.cells.assign([cell])
	var tile := Vector2(ground.tile_set.tile_size)
	station.position = ground.map_to_local(cell) + Vector2(0, tile.y / 2)
	var texture := load(String(spec["art"])) as Texture2D
	if texture != null:
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.scale = Vector2.ONE * 0.5 # arte em densidade 2x
		# Codex (21/12): a Pedra-Mãe pulsa (folha 8×4 a 12 fps); o offset é pela altura do quadro.
		if spec.has("anim") and ResourceLoader.exists(String(spec["anim"][0])):
			sprite.texture = load(String(spec["anim"][0]))
			sprite.hframes = int(spec["anim"][1])
			sprite.vframes = int(spec["anim"][2])
			relic_fps = float(spec["anim"][3])
			relic_sprite = sprite
		var frame_height := sprite.texture.get_height() / float(sprite.vframes)
		sprite.offset = Vector2(0, -frame_height / 2.0)
		station.add_child(sprite)
	var light: Array = spec["light"]
	_station_light(station, Vector2(0, -12), light[0], float(light[1]), Vector2(0.6, 0.6) if relic_id != "pedra_mae" else Vector2(1.6, 1.6))
	get_node("Interactables").add_child(station)
	obstacles.set_cell(cell, SOURCE, BEDROCK)
	relic = station
	if is_inside_tree():
		_interactables[cell] = station


## O objeto da história foi levado (lampião, caderno): some do chão.
func take_relic() -> void:
	if relic == null:
		return
	for cell: Vector2i in relic.cells:
		obstacles.erase_cell(cell)
		_interactables.erase(cell)
	relic.queue_free()
	relic = null


func _add_ladder_down() -> void:
	var station := _add_station("Descer", Interactable.Kind.LADDER_DOWN, LADDER_DOWN_TEXTURE, layout.ladder)
	station.display_name = "Descer ao andar %d" % (floor_number + 1)
	if is_inside_tree():
		_interactables[layout.ladder] = station


# ---------------------------------------------------------------- cavar

func is_rock(cell: Vector2i) -> bool:
	return layout.bedrock.has(cell) or (layout.rock.has(cell) and not GameState.is_dug(floor_number, cell))


func is_deposit(cell: Vector2i) -> bool:
	return layout.deposits.has(cell)


func rock_hits(cell: Vector2i) -> int:
	return GameData.mine_rock_hits(floor_number, layout.ore_at(cell) != "", GameState.upgrade_level("pickaxe"))


func _energy(cell: Vector2i) -> int:
	return GameState.tool_cost(GameData.MINING_ENERGY if layout.ore_at(cell) != "" else 1)


## O que aconteceria com um golpe de picareta (sem mudar nada).
func check_dig(cell: Vector2i) -> Outcome:
	if layout.bedrock.has(cell):
		return Outcome.HARD
	if not is_rock(cell):
		return Outcome.NONE
	var ore := layout.ore_at(cell)
	if ore != "" and not GameState.has_room_for(GameData.MINE_ORES[ore]["drop"]):
		return Outcome.FULL
	return Outcome.HIT if GameState.has_energy(_energy(cell)) else Outcome.TIRED


## Um golpe. No último a rocha some: {outcome, item_id, amount, ladder}.
func dig(cell: Vector2i) -> Dictionary:
	var allowed := check_dig(cell)
	if allowed == Outcome.HARD:
		# Rocha impenetrável: só o contato (faíscas), sem fragmentos.
		if MiningFx.sparks(self, ground.map_to_local(cell), int(Time.get_ticks_msec() / 250), MiningFx.MINE_SCALE) == null:
			_impact(cell, false, true)
	if allowed != Outcome.HIT:
		return {"outcome": allowed, "item_id": "", "amount": 0, "ladder": false}
	GameState.spend_energy(_energy(cell))
	hits[cell] = int(hits.get(cell, 0)) + 1
	var breaking := int(hits[cell]) >= rock_hits(cell)
	var strokes := int(hits[cell])
	if not breaking:
		_impact(cell, false, layout.ore_at(cell) != "", strokes)
		_sync_crack_sprites()
		_cracks.queue_redraw()
		return {"outcome": Outcome.HIT, "item_id": "", "amount": 0, "ladder": false}
	hits.erase(cell)
	var ore := layout.ore_at(cell)
	# Quebra do Codex: desenho do atlas e cor do andar pegos antes de apagar a rocha.
	if not _break_fx(cell, ore, rock_layer.get_cell_atlas_coords(cell), strokes):
		_impact(cell, true, ore != "", strokes)
	var item_id := ""
	var amount := 0
	if ore != "":
		item_id = GameData.MINE_ORES[ore]["drop"]
		amount = 1 + (1 if GameState.luck_roll() else 0)
	else:
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([GameState.weather_seed, floor_number, cell])
		if rng.randf() < GameData.MINE_STONE_CHANCE and GameState.has_room_for("stone"):
			item_id = "stone"
			amount = 1
	if item_id != "":
		GameState.add_item(item_id, amount)
		GameState.record("mined", item_id)
	rock_layer.erase_cell(cell)
	obstacles.erase_cell(cell)
	_sync_crack_sprites()
	if _glows.has(cell):
		(_glows[cell] as Node).queue_free()
		_glows.erase(cell)
	GameState.mark_dug(floor_number, cell)
	if lighting != null:
		lighting.refresh()
	for offset: Vector2i in [Vector2i.UP, Vector2i.ZERO, Vector2i.DOWN]:
		_update_relief(cell + offset)
	if modular_art != null:
		modular_art.refresh()
	_cracks.queue_redraw()
	var ladder := cell == layout.ladder
	if ladder:
		_add_ladder_down()
		_settling_dust(cell)
	return {"outcome": Outcome.CLEARED, "item_id": item_id, "amount": amount, "ladder": ladder}


func _settling_dust(cell: Vector2i) -> void:
	var motion := ParticleProcessMaterial.new()
	motion.particle_flag_disable_z = true
	motion.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	motion.emission_box_extents = Vector3(10, 3, 0)
	motion.direction = Vector3.UP
	motion.direction = Vector3(0, -1, 0)
	motion.spread = 72
	motion.initial_velocity_min = 7
	motion.initial_velocity_max = 18
	motion.gravity = Vector3(0, 41, 0)
	motion.scale_min = 1.2
	motion.scale_max = 2.6
	var fade := GradientTexture1D.new()
	fade.gradient = Gradient.new()
	fade.gradient.colors = PackedColorArray([Color("#baa798bc"), Color("#73645c00")])
	motion.color_ramp = fade
	var dust := GPUParticles2D.new()
	dust.emitting = false
	dust.name = "PoeiraDaDescida"
	dust.one_shot = true
	dust.amount = 20
	dust.lifetime = 0.56
	dust.explosiveness = 0.92
	dust.process_material = motion
	dust.position = ground.map_to_local(cell)
	dust.z_index = 2
	add_child(dust)
	dust.finished.connect(dust.queue_free)
	dust.emitting = true


## Golpe com a arte do Codex: faíscas (alternando) e fragmentos do material; sem a arte, as partículas
## antigas. Faíscas sem a cor da parede.
func _impact(cell: Vector2i, breaking: bool, sparks: bool, strokes := 1) -> void:
	var at := ground.map_to_local(cell)
	if MiningFx.sparks(self, at, strokes, MiningFx.MINE_SCALE) != null:
		var ore := layout.ore_at(cell)
		var fragments := MiningFx.fragments(self, at, ore if ore != "" else "stone", MiningFx.MINE_SCALE)
		if fragments != null:
			fragments.modulate = rock_layer.modulate if ore == "" else Color.WHITE
		return
	_old_impact(cell, breaking, sparks)


## Quebra final desenhada (quadro 0 = o bloco intacto), fragmentos e poeira. false = sem a arte.
func _break_fx(cell: Vector2i, ore: String, coords: Vector2i, strokes: int) -> bool:
	var at := ground.map_to_local(cell)
	var broke := MiningFx.shatter(self, MiningFx.mine_break_path(ore, coords), at, MiningFx.MINE_SCALE, rock_layer.modulate)
	if broke == null:
		return false
	_impact(cell, true, ore != "", strokes)
	MiningFx.dust(self, at + Vector2(0, 10), MiningFx.MINE_SCALE)
	return true


## Uma rachadura por rocha golpeada: coluna pelo dano, linha fixa por célula e andar.
func _sync_crack_sprites() -> void:
	for cell: Vector2i in _crack_sprites.keys():
		if not hits.has(cell) or not is_rock(cell):
			(_crack_sprites[cell] as Node).queue_free()
			_crack_sprites.erase(cell)
	var path := MiningFx.DIR + "rachaduras_mina_2x.png"
	for cell: Vector2i in hits:
		var column := MiningFx.crack_column(int(hits[cell]), rock_hits(cell))
		if column < 0 or not ResourceLoader.exists(path):
			continue
		var sprite: Sprite2D = _crack_sprites.get(cell)
		if sprite == null:
			sprite = MiningFx.crack_sprite(path, posmod(hash([cell, floor_number]), 3), column, MiningFx.MINE_SCALE)
			sprite.position = ground.map_to_local(cell)
			sprite.modulate = rock_layer.modulate
			_cracks.add_child(sprite)
			_crack_sprites[cell] = sprite
		sprite.frame = (sprite.frame / 4) * 4 + column


func _old_impact(cell: Vector2i, breaking: bool, sparks: bool) -> void:
	var pieces := 8 if breaking else 3
	_emit_burst(cell, pieces, Color("#b9a897"), 0.35, 2.0)
	if sparks:
		_emit_burst(cell, 4, Color("#ffd498"), 0.19, 1.0)


func _emit_burst(cell: Vector2i, count: int, tone: Color, duration: float, pixel_size: float) -> void:
	var burst := CPUParticles2D.new()
	burst.emitting = false
	burst.one_shot = true
	burst.amount = count
	burst.lifetime = duration
	burst.explosiveness = 1.0
	burst.direction = Vector2.UP
	burst.spread = 63.0
	burst.initial_velocity_min = 28.0
	burst.initial_velocity_max = 63.0
	burst.gravity = Vector2(0, 230)
	burst.scale_amount_min = pixel_size
	burst.scale_amount_max = pixel_size
	burst.color = tone
	burst.position = ground.map_to_local(cell)
	burst.z_index = 2
	add_child(burst)
	burst.finished.connect(burst.queue_free)
	burst.emitting = true


## Cada desenho começa em uma fissura curta. O segundo trecho prolonga a mesma
## fratura, e o terceiro abre uma ramificação quando a pedra está mais danificada.
const FRACTURES := [
	[[Vector2i(7, 22), Vector2i(11, 20), Vector2i(12, 18), Vector2i(16, 17)],
	 [Vector2i(16, 17), Vector2i(18, 14), Vector2i(22, 13), Vector2i(23, 10), Vector2i(26, 8)],
	 [Vector2i(12, 18), Vector2i(11, 15), Vector2i(12, 12), Vector2i(10, 10)]],
	[[Vector2i(11, 5), Vector2i(14, 8), Vector2i(14, 12), Vector2i(16, 15)],
	 [Vector2i(16, 15), Vector2i(15, 19), Vector2i(17, 22), Vector2i(17, 26)],
	 [Vector2i(16, 15), Vector2i(20, 14), Vector2i(22, 11), Vector2i(25, 10)]],
	[[Vector2i(4, 14), Vector2i(9, 14), Vector2i(12, 12), Vector2i(15, 13)],
	 [Vector2i(15, 13), Vector2i(18, 12), Vector2i(21, 13), Vector2i(24, 11), Vector2i(28, 11)],
	 [Vector2i(18, 12), Vector2i(19, 16), Vector2i(22, 18), Vector2i(22, 21)]],
]


func _draw_fracture(cell: Vector2i, strokes: int, damaged: bool) -> void:
	var seed_value := hash([GameState.weather_seed, floor_number, cell, "fissura"])
	var pattern: Array = FRACTURES[seed_value % FRACTURES.size()]
	var origin := Vector2(cell * 32)
	var ink := Color(0.21, 0.18, 0.19, 0.72 if damaged else 0.33)
	for stroke_index in strokes:
		var stroke: Array = pattern[stroke_index]
		for i in range(1, stroke.size()):
			var a: Vector2 = stroke[i - 1]
			var b: Vector2 = stroke[i]
			if seed_value & 16:
				a.x = 31 - a.x
				b.x = 31 - b.x
			var tone := ink
			if i == stroke.size() - 1:
				tone.a *= 0.62
			_cracks.draw_line(origin + a, origin + b, tone, -1.0, false)


func _draw_cracks() -> void:
	for cell in rock_layer.get_used_cells():
		var corner := Vector2(cell * 32)
		if not is_rock(cell + Vector2i.LEFT):
			_cracks.draw_polyline(PackedVector2Array([corner + Vector2(1,0), corner + Vector2(1,9), corner + Vector2(2,10), corner + Vector2(2,17), corner + Vector2(0,19), corner + Vector2(0,32)]), Color("#a59d91"), 1.0, false)
		if not is_rock(cell + Vector2i.RIGHT):
			_cracks.draw_polyline(PackedVector2Array([corner + Vector2(31,0), corner + Vector2(31,14), corner + Vector2(29,16), corner + Vector2(29,20), corner + Vector2(31,22), corner + Vector2(31,32)]), Color("#686061"), 1.0, false)
		# Fissuras naturais esparsas deixam o calcário respirar entre os veios.
		if not hits.has(cell) and rock_layer.get_cell_atlas_coords(cell).y == 1 and layout.ore_at(cell) == "" and posmod(hash([cell, floor_number, GameState.weather_seed]), 5) == 0:
			_draw_fracture(cell, 1, false)
	for cell: Vector2i in hits:
		if _crack_sprites.has(cell):
			continue # rachadura desenhada pelo Codex
		var stage := float(hits[cell]) / float(rock_hits(cell))
		_draw_fracture(cell, 3 if stage >= 0.5 else 2, true)


## Chão livre para máquina: cavado ou do salão, sem rocha, jazida, escada, elevador nem a chegada.
func can_build_at(cell: Vector2i) -> bool:
	if not is_inside(cell) or is_rock(cell) or is_deposit(cell) or is_blocked(cell) or get_interactable(cell) != null:
		return false
	return cell != GameData.MINE_ARRIVAL
