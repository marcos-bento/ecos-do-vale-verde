# Monta farm_tileset.tres e os mapas ao ar livre (farm.tscn e village.tscn) a partir dos atlas gerados por
# tools/arte/gerar_arte.py. Os interiores (casa, loja) são do tools/build_interiors.gd.
#
# Pré-requisito: projeto importado ('godot --headless --path . --editor --quit').
# godot --headless --path . --script res://tools/build_farm.gd -- --force
#
# Dual grid: as camadas de grama ficam meia tile deslocadas; cada peça é escolhida pelas 4 células lógicas
# nos seus cantos. Ground e Obstacles são lógicas e invisíveis.
# Coordenadas mantidas para os testes do jogo: 30x20, campo 2..12 x 4..11, pedra (7,7), spawn (18,9).
extends SceneTree

const TILE := 32
const DIR := "res://assets/tilesets/"
const TILESET_TRES := "res://assets/tilesets/farm_tileset.tres"
const FARM_TSCN := "res://scenes/maps/farm.tscn"
const VILLAGE_TSCN := "res://scenes/maps/village.tscn"

## A fonte 0 é a que o FarmingController usa para a terra arada.
const TILLED_SOURCE := 0
const GRASS := 1
const SOIL := 2
const GRASS2 := 3
## Caminho de pedra e água: atlas por posição como a grama, em camadas por cima dela. A água bloqueia.
const PATH := 4
const WATER := 5

const CENTER := Vector2i(2, 1)
## Peça para cada máscara de cantos: NO=1, NE=2, SO=4, SE=8. A máscara 0 é a peça vazia.
const PIECES := {
	1: Vector2i(3, 3), 2: Vector2i(0, 2), 3: Vector2i(1, 2), 4: Vector2i(0, 0), 5: Vector2i(3, 2),
	6: Vector2i(2, 3), 7: Vector2i(3, 1), 8: Vector2i(1, 3), 9: Vector2i(0, 1), 10: Vector2i(1, 0),
	11: Vector2i(2, 2), 12: Vector2i(3, 0), 13: Vector2i(2, 0), 14: Vector2i(1, 1), 15: CENTER,
}
## Atlas de grama antigo/nativo: miolo em 4..6, raros na 7, bordas extras a partir da 8 (máscara n na linha 7 + n).
## O atlas por posição (512 de largura) não usa essas linhas: ver _is_positional.
const CALM_ROWS := [4, 5, 6]
const RARE_ROW := 7
const BORDER_FIRST_ROW := 8
const COLUMNS := 4
const RARE_CHANCE := 0.05
const SEED := 2026
## Ainda não há arte de terra arada nem regada: o solo escurecido é provisório.
const TILLED_MODULATE := Color(0.72, 0.68, 0.68)
const WET_MODULATE := Color(0.48, 0.48, 0.6)

const MAP_SIZE := Vector2i(30, 20)
const FIELD := Rect2i(2, 4, 11, 8)
const BLOCK := Vector2i(7, 7)
const SPAWN := Vector2i(18, 9)

const PROPS_PNG := DIR + "props_32.png"
const PROPS_JSON := DIR + "props_32.json"
## Água animada: o shader redesenha o miolo da camada a partir do bloco contínuo (gerar_arte.py).
const WATER_SHADER := "res://assets/shaders/water.gdshader"
const WATER_FILL := DIR + "agua_miolo.png"
## Vento: um material por tipo de vegetação (uniforms do wind_sway.gdshader). Copa balança devagar.
const WIND_SHADER := "res://assets/shaders/wind_sway.gdshader"
const WIND := {
	"flor": {"sway_px": 1.0, "sway_speed": 2.4, "gust_px": 1.5},
	"folhagem": {"sway_px": 1.0, "sway_speed": 1.7, "gust_px": 1.0},
	"copa": {"sway_px": 1.0, "sway_speed": 0.9, "gust_px": 1.5},
}
## Sombras (geradas no props_32 pelo gerar_arte.py). Sol vindo do alto à esquerda: a sombra da copa
## fica centrada na base do tronco, puxada para a direita.
const CANOPY_SHADOW_SHIFT := 4
## Elipses de contato para pedras grandes, da menor para a maior.
const CONTACT_SHADOWS := ["sombra_p", "sombra_m", "sombra_g"]
## Vida no cenário (scripts/fx): folhas caindo das copas, sombras de nuvem, borboletas nas flores.
const FX_DIR := "res://assets/fx/"
## Folha fica visível na primeira parte da vida (cai e some ao chegar no chão); o resto da vida é só
## espaçamento, para cada árvore soltar uma folha de vez em quando sem usar timer.
const LEAF_LIFETIME := 10.0
const LEAF_VISIBLE := 0.3
const LEAVES_BIG := 3
const LEAVES_SMALL := 1
## Construções (placeholders de tools/generate_placeholders.gd): [nó, nome na tela, Interactable.Kind,
## textura, canto superior esquerdo da área ocupada, tamanho em células, células que respondem ao Usar,
## mapa e entrada de destino (portas; vazio = trancada), mensagem de porta trancada].
## A sprite apoia a base no fundo da área.
const BUILDINGS_DIR := "res://assets/buildings/"
const BUILDINGS := [
	["Casa", "Casa", Interactable.Kind.DOOR, "casa.png", Vector2i(20, 1), Vector2i(3, 3), [Vector2i(21, 3)], "house", "porta", ""],
	["CaixaDeEnvio", "Caixa de envio", Interactable.Kind.SHIPPING_BIN, "caixa_envio.png", Vector2i(22, 4), Vector2i(1, 1), [Vector2i(22, 4)], "", "", ""],
]
## Entradas nomeadas (Marker2D em Entries): onde o jogador aparece ao chegar de outro mapa.
const ENTRIES := {"inicio": SPAWN, "porta_casa": Vector2i(21, 4), "saida_vila": Vector2i(15, 18)}
## Saídas por onde se anda: [nó, células, mapa, entrada]. A estrada de pedra desce até a borda de baixo.
const WARPS := [["ParaVila", [Vector2i(15, 19), Vector2i(16, 19)], "village", "saida_fazenda"]]

## Vila (mapa ao ar livre com o mesmo terreno): estrada vinda da fazenda pelo norte, praça de pedra,
## Empório (loja) e a casa do vizinho.
const VILLAGE_SIZE := Vector2i(26, 16)
const VILLAGE_SEED := 77
const VILLAGE_PATH: Array[Rect2i] = [Rect2i(12, 0, 2, 7), Rect2i(4, 7, 17, 3)]
const VILLAGE_MEADOWS := [[Vector2(4.0, 12.5), Vector2(3.5, 2.0)], [Vector2(21.5, 12.0), Vector2(3.0, 2.2)], [Vector2(20.5, 2.0), Vector2(3.0, 1.4)]]
const VILLAGE_BUILDINGS := [
	["Emporio", "Empório", Interactable.Kind.DOOR, "emporio.png", Vector2i(3, 4), Vector2i(4, 3), [Vector2i(4, 6)], "shop", "porta", ""],
	["CasaTiao", "Casa do Seu Tião", Interactable.Kind.DOOR, "casa.png", Vector2i(17, 4), Vector2i(3, 3), [Vector2i(18, 6)], "", "", "Ninguém atende. Seu Tião deve estar na praça."],
]
const VILLAGE_ENTRIES := {"saida_fazenda": Vector2i(12, 1), "porta_loja": Vector2i(4, 7)}
const VILLAGE_WARPS := [["ParaFazenda", [Vector2i(12, 0), Vector2i(13, 0)], "farm", "saida_vila"]]
const VILLAGE_TREES := [
	["grande", Vector2i(2, 13)], ["grande", Vector2i(23, 12)],
	["pequena", Vector2i(0, 3)], ["pequena", Vector2i(0, 9)], ["pequena", Vector2i(25, 4)],
	["pequena", Vector2i(25, 9)], ["pequena", Vector2i(8, 15)], ["pequena", Vector2i(16, 15)],
	["pequena", Vector2i(22, 1)], ["pequena", Vector2i(7, 1)],
]
const VILLAGE_ROCKS := [Vector2i(10, 12), Vector2i(19, 13)]
## Moradores: [id, célula, para onde olha]. A célula fica livre de decoração.
const NPC_SCENE := "res://scenes/npc/npc.tscn"
const VILLAGE_NPCS := [["tiao", Vector2i(10, 8), Vector2i.DOWN], ["lina", Vector2i(8, 11), Vector2i.RIGHT]]
## Árvores: [porte, célula do tronco]. Cada vaga sorteia entre as árvores do porte (altura >= TALL_TREE = grande).
## Copas fora do mapa são cortadas pela câmera.
const TALL_TREE := 80
const TREES := [
	["grande", Vector2i(27, 11)],
	["pequena", Vector2i(0, 13)], ["pequena", Vector2i(0, 17)],
	["pequena", Vector2i(3, 19)], ["pequena", Vector2i(8, 19)],
	["pequena", Vector2i(13, 19)], ["pequena", Vector2i(22, 19)],
	["pequena", Vector2i(27, 19)], ["pequena", Vector2i(29, 3)],
	["pequena", Vector2i(29, 7)], ["pequena", Vector2i(29, 16)],
]
## Pedras grandes (bloqueiam a célula). (7,7) é a pedra dentro do campo que os testes esperam.
const BIG_ROCKS := [BLOCK, Vector2i(19, 14), Vector2i(11, 16), Vector2i(24, 17), Vector2i(4, 2)]
const DECOR_CHANCE := 0.16


func _initialize() -> void:
	if not OS.get_cmdline_user_args().has("--force"):
		push_error("Sobrescreve %s e %s. Rode com '-- --force'." % [TILESET_TRES, FARM_TSCN])
		quit(1)
		return
	quit(0 if _build() else 1)


func _build() -> bool:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE, TILE)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 0)
	tileset.add_custom_data_layer()
	tileset.set_custom_data_layer_name(0, "plantable")
	tileset.set_custom_data_layer_type(0, TYPE_BOOL)

	var tilled := _add_atlas(tileset, "solo_32.png", TILLED_SOURCE, false)
	var grass := _add_atlas(tileset, "grama_32.png", GRASS, true)
	var soil := _add_atlas(tileset, "solo_32.png", SOIL, false)
	var grass2 := _add_atlas(tileset, "grama2_32.png", GRASS2, true)
	var path := _add_atlas(tileset, "caminho_32.png", PATH, true)
	var water := _add_atlas(tileset, "agua_32.png", WATER, true)
	if tilled == null or grass == null or soil == null or grass2 == null or path == null or water == null:
		return false
	tilled.get_tile_data(CENTER, 0).modulate = TILLED_MODULATE
	var wet_id := tilled.create_alternative_tile(CENTER)
	tilled.get_tile_data(CENTER, wet_id).modulate = WET_MODULATE
	soil.get_tile_data(CENTER, 0).set_custom_data("plantable", true)
	var half := TILE / 2.0
	var wall := grass.get_tile_data(CENTER, 0)
	wall.add_collision_polygon(0)
	wall.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)]))

	if ResourceSaver.save(tileset, TILESET_TRES) != OK:
		return false
	tileset = load(TILESET_TRES)
	return _make_farm(tileset) and _make_village(tileset)


## Atlas de grama: todas as células do layout; atlas de solo: grade 4x4 inteira.
func _add_atlas(tileset: TileSet, file: String, source_id: int, grass_layout: bool) -> TileSetAtlasSource:
	var texture := load(DIR + file) as Texture2D
	if texture == null:
		push_error("Textura não importada: %s. Rode tools/arte/gerar_arte.py e importe o projeto." % file)
		return null
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE, TILE)
	tileset.add_source(source, source_id)
	var grid := Vector2i(texture.get_size()) / TILE
	var empty := Vector2i(0, 3)
	for y in grid.y:
		for x in grid.x:
			var coords := Vector2i(x, y)
			if grass_layout and (coords % 4 if _is_positional(texture) else coords) == empty:
				continue # peça vazia
			source.create_tile(coords)
	return source


## Células sem grama. O conjunto cobre as 16 combinações de canto.
func _holes() -> Dictionary:
	var holes := _rect(FIELD)
	holes.merge(_rect(Rect2i(20, 2, 7, 5))) # clareira com recorte e braço
	holes.erase(Vector2i(23, 2))
	holes.erase(Vector2i(23, 3))
	holes.merge(_rect(Rect2i(24, 7, 2, 2)))
	for cell: Vector2i in [Vector2i(20, 13), Vector2i(23, 13), Vector2i(24, 14), Vector2i(26, 14), Vector2i(25, 15)]:
		holes[cell] = true # buracos soltos e pares na diagonal
	return holes


## Caminho de pedra sobre a grama: estrada vertical até a borda de baixo (saída para a vila),
## braço em T até o spawn e ligação até a clareira da casa.
func _path_cells() -> Dictionary:
	var cells := _rect(Rect2i(15, 2, 2, 18))
	cells.merge(_rect(Rect2i(15, 9, 3, 2)))
	cells.merge(_rect(Rect2i(17, 4, 3, 2)))
	return cells


## Lagoa no gramado de baixo, com contorno irregular.
func _pond_cells() -> Dictionary:
	var cells := _rect(Rect2i(4, 14, 5, 2))
	cells.merge(_rect(Rect2i(5, 13, 4, 1)))
	cells.merge(_rect(Rect2i(6, 16, 3, 1)))
	cells[Vector2i(9, 15)] = true
	return cells


## Manchas da grama 2 sobre a grama 1, longe dos buracos para a borda não invadir o solo.
func _grass2_cells(holes: Dictionary, rng: RandomNumberGenerator, blobs: Array = FARM_MEADOWS) -> Dictionary:
	var cells := {}
	for blob: Array in blobs:
		var c: Vector2 = blob[0]
		var r: Vector2 = blob[1]
		for y in _size.y:
			for x in _size.x:
				var d := Vector2((x - c.x) / r.x, (y - c.y) / r.y).length()
				if d < 1.0 - rng.randf() * 0.35:
					cells[Vector2i(x, y)] = true
	for cell: Vector2i in cells.keys():
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				if holes.has(cell + Vector2i(dx, dy)):
					cells.erase(cell)
	return cells


func _rect(rect: Rect2i) -> Dictionary:
	var cells := {}
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			cells[Vector2i(x, y)] = true
	return cells


const FARM_MEADOWS := [[Vector2(5.5, 15.5), Vector2(4.2, 2.6)], [Vector2(21.5, 17.0), Vector2(3.6, 1.8)],
		[Vector2(9.0, 1.8), Vector2(3.5, 1.4)], [Vector2(26.5, 9.5), Vector2(2.0, 2.2)]]
## Tamanho do mapa sendo montado (fazenda ou vila): usado pela pintura e pela decoração.
var _size := MAP_SIZE


func _make_farm(tileset: TileSet) -> bool:
	_size = MAP_SIZE
	_flower_spots = PackedVector2Array()
	var farm := Node2D.new()
	farm.name = "Farm"
	farm.set_script(load("res://scripts/maps/farm_map.gd"))
	farm.set("map_id", &"farm")
	farm.set("display_name", "Fazenda")
	var base := _layer("Base", tileset, false)
	var grass := _layer("Grama", tileset, false)
	grass.position = Vector2(-TILE / 2.0, -TILE / 2.0)
	var grass2 := _layer("Grama2", tileset, false)
	grass2.position = grass.position
	var path_layer := _layer("Caminho", tileset, false)
	path_layer.position = grass.position
	var water_layer := _layer("Agua", tileset, false)
	water_layer.position = grass.position
	var water_fill := load(WATER_FILL) as Texture2D
	if water_fill == null:
		push_error("Textura não importada: %s. Rode tools/arte/gerar_arte.py e importe o projeto." % WATER_FILL)
		farm.free()
		return false
	var water_material := ShaderMaterial.new()
	water_material.shader = load(WATER_SHADER)
	water_material.set_shader_parameter("water_tex", water_fill)
	water_layer.material = water_material
	var ground := _layer("Ground", tileset, false)
	ground.visible = false
	var soil := _layer("SoilVisual", tileset, false)
	var crops := Node2D.new()
	crops.name = "CropsVisual"
	var shadows := Node2D.new()
	shadows.name = "Sombras" # entre o chão e os props: tronco e pedra cobrem a própria sombra
	var props := Node2D.new()
	props.name = "Props"
	var buildings := Node2D.new()
	buildings.name = "Interactables"
	var entries := Node2D.new()
	entries.name = "Entries"
	var warps := Node2D.new()
	warps.name = "Warps"
	var canopies := Node2D.new()
	canopies.name = "Copas"
	canopies.z_index = 1 # acima do jogador, que fica fora desta cena
	var obstacles := _layer("Obstacles", tileset, true)
	obstacles.visible = false
	var spawn := Marker2D.new()
	spawn.name = "PlayerSpawn"
	var farming := Node.new()
	farming.name = "FarmingController"
	farming.set_script(load("res://scripts/farming/farming_controller.gd"))
	var effects := Node2D.new()
	effects.name = "Efeitos" # terra, respingo e colheita das ações (acima das plantas, abaixo das copas)
	effects.set_script(load("res://scripts/fx/farm_effects.gd"))
	var butterflies := Node2D.new()
	butterflies.name = "Borboletas"
	butterflies.z_index = 1
	butterflies.set_script(load("res://scripts/fx/butterflies.gd"))
	butterflies.set("texture", load(FX_DIR + "borboleta.png"))
	var clouds := Node2D.new()
	clouds.name = "Nuvens"
	clouds.z_index = 2 # por cima de copas e jogador
	clouds.set_script(load("res://scripts/fx/cloud_shadows.gd"))
	clouds.set("texture", load(FX_DIR + "nuvem.png"))
	clouds.set("area", Rect2(Vector2.ZERO, Vector2(MAP_SIZE * TILE)))
	for node in [base, grass, grass2, path_layer, water_layer, ground, soil, crops, shadows, props, buildings, effects,
			canopies, butterflies, clouds, obstacles, spawn, entries, warps, farming]:
		farm.add_child(node)
		node.owner = farm

	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var holes := _holes()
	holes[BLOCK] = true # a pedra do campo fica sobre a terra
	var field := _rect(FIELD)
	field.erase(BLOCK)
	var exits := _warp_cells(WARPS)
	for y in MAP_SIZE.y:
		for x in MAP_SIZE.x:
			var cell := Vector2i(x, y)
			# O solo é uma imagem contínua de 4x4 tiles: sortear quebraria a continuidade.
			base.set_cell(cell, SOIL, Vector2i(x % 4, y % 4))
			ground.set_cell(cell, SOIL if field.has(cell) else GRASS, CENTER)
			if (x == 0 or y == 0 or x == MAP_SIZE.x - 1 or y == MAP_SIZE.y - 1) and not exits.has(cell):
				obstacles.set_cell(cell, GRASS, CENTER)
	_paint(grass, GRASS, func(c: Vector2i) -> bool: return not holes.has(c), rng)
	var meadow := _grass2_cells(holes, rng)
	_paint(grass2, GRASS2, func(c: Vector2i) -> bool: return meadow.has(c), rng)
	var path_cells := _path_cells()
	_paint(path_layer, PATH, func(c: Vector2i) -> bool: return path_cells.has(c), rng)
	var pond := _pond_cells()
	_paint(water_layer, WATER, func(c: Vector2i) -> bool: return pond.has(c), rng)
	for cell: Vector2i in pond:
		obstacles.set_cell(cell, GRASS, CENTER)
	spawn.position = ground.map_to_local(SPAWN)
	_add_entries(entries, ground, ENTRIES)
	_add_warps(warps, WARPS)
	var building_cells := _place_buildings(buildings, obstacles, BUILDINGS)
	if building_cells.is_empty():
		farm.free()
		return false

	# Props não caem no caminho nem na água, nem encostados neles.
	var clear := holes.duplicate()
	clear.merge(path_cells)
	clear.merge(pond)
	clear.merge(building_cells)
	if not _place_props(props, canopies, shadows, obstacles, clear, rng, TREES, BIG_ROCKS, {SPAWN: true}):
		farm.free()
		return false
	butterflies.set("spots", _flower_spots)

	var packed := PackedScene.new()
	if packed.pack(farm) != OK:
		farm.free()
		return false
	var err := ResourceSaver.save(packed, FARM_TSCN)
	farm.free()
	return err == OK


## Vila: grama inteira, estrada e praça de pedra, construções, árvores e flores; sem lavoura.
func _make_village(tileset: TileSet) -> bool:
	_size = VILLAGE_SIZE
	_flower_spots = PackedVector2Array()
	var village := Node2D.new()
	village.name = "Village"
	village.set_script(load("res://scripts/maps/game_map.gd"))
	village.set("map_id", &"village")
	village.set("display_name", "Vale Verde")
	var base := _layer("Base", tileset, false)
	var grass := _layer("Grama", tileset, false)
	grass.position = Vector2(-TILE / 2.0, -TILE / 2.0)
	var grass2 := _layer("Grama2", tileset, false)
	grass2.position = grass.position
	var path_layer := _layer("Caminho", tileset, false)
	path_layer.position = grass.position
	var ground := _layer("Ground", tileset, false)
	ground.visible = false
	var shadows := Node2D.new()
	shadows.name = "Sombras"
	var props := Node2D.new()
	props.name = "Props"
	var buildings := Node2D.new()
	buildings.name = "Interactables"
	var canopies := Node2D.new()
	canopies.name = "Copas"
	canopies.z_index = 1
	var butterflies := Node2D.new()
	butterflies.name = "Borboletas"
	butterflies.z_index = 1
	butterflies.set_script(load("res://scripts/fx/butterflies.gd"))
	butterflies.set("texture", load(FX_DIR + "borboleta.png"))
	var clouds := Node2D.new()
	clouds.name = "Nuvens"
	clouds.z_index = 2
	clouds.set_script(load("res://scripts/fx/cloud_shadows.gd"))
	clouds.set("texture", load(FX_DIR + "nuvem.png"))
	clouds.set("area", Rect2(Vector2.ZERO, Vector2(VILLAGE_SIZE * TILE)))
	var obstacles := _layer("Obstacles", tileset, true)
	obstacles.visible = false
	var entries := Node2D.new()
	entries.name = "Entries"
	var warps := Node2D.new()
	warps.name = "Warps"
	var npcs := Node2D.new()
	npcs.name = "NPCs"
	for node in [base, grass, grass2, path_layer, ground, shadows, props, buildings, npcs, canopies, butterflies, clouds,
			obstacles, entries, warps]:
		village.add_child(node)
		node.owner = village

	var rng := RandomNumberGenerator.new()
	rng.seed = VILLAGE_SEED
	var exits := _warp_cells(VILLAGE_WARPS)
	for y in VILLAGE_SIZE.y:
		for x in VILLAGE_SIZE.x:
			var cell := Vector2i(x, y)
			base.set_cell(cell, SOIL, Vector2i(x % 4, y % 4))
			ground.set_cell(cell, GRASS, CENTER)
			if (x == 0 or y == 0 or x == VILLAGE_SIZE.x - 1 or y == VILLAGE_SIZE.y - 1) and not exits.has(cell):
				obstacles.set_cell(cell, GRASS, CENTER)
	_paint(grass, GRASS, func(_c: Vector2i) -> bool: return true, rng)
	var path_cells := {}
	for rect in VILLAGE_PATH:
		path_cells.merge(_rect(rect))
	var meadow := _grass2_cells(path_cells, rng, VILLAGE_MEADOWS)
	_paint(grass2, GRASS2, func(c: Vector2i) -> bool: return meadow.has(c), rng)
	_paint(path_layer, PATH, func(c: Vector2i) -> bool: return path_cells.has(c), rng)
	_add_entries(entries, ground, VILLAGE_ENTRIES)
	_add_warps(warps, VILLAGE_WARPS)
	var building_cells := _place_buildings(buildings, obstacles, VILLAGE_BUILDINGS)
	if building_cells.is_empty():
		village.free()
		return false
	var clear := path_cells.duplicate()
	clear.merge(building_cells)
	var reserved := {}
	for entry_id: String in VILLAGE_ENTRIES:
		reserved[VILLAGE_ENTRIES[entry_id]] = true
	for spec: Array in VILLAGE_NPCS:
		reserved[spec[1]] = true
		var npc := (load(NPC_SCENE) as PackedScene).instantiate()
		npc.name = String(spec[0]).capitalize()
		npc.set("npc_id", spec[0])
		npc.set("facing", spec[2])
		npc.position = ground.map_to_local(spec[1])
		npcs.add_child(npc)
		npc.owner = village
	if not _place_props(props, canopies, shadows, obstacles, clear, rng, VILLAGE_TREES, VILLAGE_ROCKS, reserved):
		village.free()
		return false
	butterflies.set("spots", _flower_spots)

	var packed := PackedScene.new()
	var ok := packed.pack(village) == OK and ResourceSaver.save(packed, VILLAGE_TSCN) == OK
	village.free()
	return ok


func _warp_cells(specs: Array) -> Dictionary:
	var cells := {}
	for spec: Array in specs:
		for cell: Vector2i in spec[1]:
			cells[cell] = true
	return cells


func _add_entries(holder: Node2D, ground: TileMapLayer, specs: Dictionary) -> void:
	for entry_id: String in specs:
		var marker := Marker2D.new()
		marker.name = entry_id
		marker.position = ground.map_to_local(specs[entry_id])
		holder.add_child(marker)
		marker.owner = holder.owner


func _add_warps(holder: Node2D, specs: Array) -> void:
	for spec: Array in specs:
		var warp := Warp.new()
		warp.name = spec[0]
		warp.cells.assign(spec[1])
		warp.target_map = spec[2]
		warp.target_entry = spec[3]
		holder.add_child(warp)
		warp.owner = holder.owner


## A peça (x,y) tem nos cantos as células lógicas (x-1,y-1), (x,y-1), (x-1,y) e (x,y). Fora do mapa repete a borda.
func _paint(layer: TileMapLayer, source: int, has: Callable, rng: RandomNumberGenerator) -> void:
	var texture := (layer.tile_set.get_source(source) as TileSetAtlasSource).texture
	var positional := _is_positional(texture)
	_layer_images[layer.get_instance_id()] = texture.get_image()
	var calm := _calm_variants()
	calm.append(CENTER)
	var rare := _rare_variants()
	for y in _size.y + 1:
		for x in _size.x + 1:
			var mask := 0
			if has.call(_clamp(Vector2i(x - 1, y - 1))): mask |= 1
			if has.call(_clamp(Vector2i(x, y - 1))): mask |= 2
			if has.call(_clamp(Vector2i(x - 1, y))): mask |= 4
			if has.call(_clamp(Vector2i(x, y))): mask |= 8
			var cell := Vector2i(x, y)
			if positional:
				# Sem sorteio: a peça precisa ser a do bloco da sua posição para emendar com a vizinha.
				if mask != 0:
					layer.set_cell(cell, source, Vector2i(x % 4, y % 4) * 4 + PIECES[mask])
			elif mask == 15:
				layer.set_cell(cell, source, _pick_from(layer, cell, rng, rare if rng.randf() < RARE_CHANCE else calm))
			elif mask != 0:
				layer.set_cell(cell, source, _pick_from(layer, cell, rng, _border_variants(mask)))


## Atlas "por posição" (gerar_arte.py, chão do GPT): 512x512, 16 blocos de 4x4 peças, um por (x%4, y%4).
## O atlas antigo/nativo tem 128 de largura.
func _is_positional(texture: Texture2D) -> bool:
	return texture.get_width() == 16 * TILE


func _clamp(cell: Vector2i) -> Vector2i:
	return Vector2i(clampi(cell.x, 0, _size.x - 1), clampi(cell.y, 0, _size.y - 1))


## Sorteia sem repetir a peça da esquerda nem a de cima. Só usa células desenhadas do atlas,
## então um atlas nativo pode ter só as 16 peças básicas (as variações são opcionais).
func _pick_from(layer: TileMapLayer, cell: Vector2i, rng: RandomNumberGenerator, all: Array[Vector2i]) -> Vector2i:
	var pool: Array[Vector2i] = []
	for coords in all:
		if _drawn(layer, coords):
			pool.append(coords)
	if pool.is_empty():
		pool.append(all[0])
	var left := layer.get_cell_atlas_coords(cell + Vector2i.LEFT)
	var up := layer.get_cell_atlas_coords(cell + Vector2i.UP)
	var choice := pool[rng.randi_range(0, pool.size() - 1)]
	while pool.size() > 2 and (choice == left or choice == up):
		choice = pool[rng.randi_range(0, pool.size() - 1)]
	return choice


var _drawn_cache := {}


## A célula existe no atlas da camada e tem algum pixel visível.
func _drawn(layer: TileMapLayer, coords: Vector2i) -> bool:
	var key := [layer.get_instance_id(), coords]
	if not _drawn_cache.has(key):
		var image: Image = _layer_images.get(layer.get_instance_id())
		var rect := Rect2i(coords * TILE, Vector2i(TILE, TILE))
		_drawn_cache[key] = image != null and Rect2i(Vector2i.ZERO, image.get_size()).encloses(rect) \
				and not image.get_region(rect).is_invisible()
	return _drawn_cache[key]


var _layer_images := {}


func _calm_variants() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for row: int in CALM_ROWS:
		for col in COLUMNS:
			out.append(Vector2i(col, row))
	return out


func _rare_variants() -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	for col in COLUMNS:
		out.append(Vector2i(col, RARE_ROW))
	return out


func _border_variants(mask: int) -> Array[Vector2i]:
	var out: Array[Vector2i] = [PIECES[mask]]
	for col in COLUMNS:
		out.append(Vector2i(col, BORDER_FIRST_ROW + mask - 1))
	return out


func _place_props(props: Node2D, canopies: Node2D, shadows: Node2D, obstacles: TileMapLayer, holes: Dictionary,
		rng: RandomNumberGenerator, trees: Array, rocks_at: Array, reserved: Dictionary) -> bool:
	var defs: Array = JSON.parse_string(FileAccess.get_file_as_string(PROPS_JSON))
	var texture := load(PROPS_PNG) as Texture2D
	if defs == null or texture == null:
		push_error("props_32.png/json ausentes. Rode tools/arte/gerar_arte.py e importe o projeto.")
		return false
	var by_kind := {}
	var by_name := {}
	for d: Dictionary in defs:
		by_name[d["name"]] = d
		var key: String = d["kind"]
		if key == "arvore":
			key += "_grande" if int(d["rect"][3]) >= TALL_TREE else "_pequena"
		elif d["solid"]:
			key += "_solida"
		if not by_kind.has(key):
			by_kind[key] = []
		by_kind[key].append(d)
	for key in ["arvore_grande", "arvore_pequena", "pedra_solida", "flor", "folhagem", "pedra"]:
		if not by_kind.has(key):
			push_error("Nenhum prop do tipo '%s' em props_32.json." % key)
			return false

	var wind := {}
	for kind: String in WIND:
		var material := ShaderMaterial.new()
		material.shader = load(WIND_SHADER)
		for param: String in WIND[kind]:
			material.set_shader_parameter(param, WIND[kind][param])
		wind[kind] = material

	var taken := reserved.duplicate()
	for entry: Array in trees:
		var cell: Vector2i = entry[1]
		var pool_trees: Array = by_kind["arvore_" + entry[0]]
		var d: Dictionary = pool_trees[rng.randi_range(0, pool_trees.size() - 1)]
		var r: Array = d["rect"]
		var split: int = d["canopy_bottom"]
		# Tronco por baixo do jogador, copa por cima.
		_sprite(props, texture, Rect2(r[0], r[1] + split, r[2], r[3] - split), cell, Vector2.ZERO)
		_sprite(canopies, texture, Rect2(r[0], r[1], r[2], split), cell, Vector2(0, -(r[3] - split)), wind["copa"])
		_leaves(canopies, cell, Vector2(r[2], split), r[3] - split, entry[0] == "grande")
		if d.has("shadow") and by_name.has(d["shadow"]):
			var shadow := _rect2(by_name[d["shadow"]])
			_sprite(shadows, texture, shadow, cell, Vector2(CANOPY_SHADOW_SHIFT, round(shadow.size.y / 2.0)))
		obstacles.set_cell(cell, GRASS, CENTER)
		taken[cell] = true
	var rocks: Array = by_kind["pedra_solida"]
	for cell: Vector2i in rocks_at:
		if cell != BLOCK and holes.has(cell):
			push_error("Pedra grande em %s cairia no solo." % cell)
			return false
		var rock := _rect2(rocks[rng.randi_range(0, rocks.size() - 1)])
		_sprite(props, texture, rock, cell, Vector2.ZERO)
		var contact := _contact_shadow(by_name, rock.size.x)
		if contact != Rect2():
			_sprite(shadows, texture, contact, cell, Vector2(1, round(contact.size.y / 2.0)))
		obstacles.set_cell(cell, GRASS, CENTER)
		taken[cell] = true

	# Detalhes sem colisão: só na grama, sem encostar no solo.
	var kinds := [["flor", 0.4], ["folhagem", 0.45], ["pedra", 0.15]]
	for y in range(1, _size.y - 1):
		for x in range(1, _size.x - 1):
			var cell := Vector2i(x, y)
			if taken.has(cell) or rng.randf() >= DECOR_CHANCE or _near_hole(cell, holes):
				continue
			var roll := rng.randf()
			var kind := "flor"
			for k: Array in kinds:
				roll -= k[1]
				if roll < 0.0:
					kind = k[0]
					break
			var pool: Array = by_kind[kind]
			var offset := Vector2(rng.randi_range(-8, 8), rng.randi_range(-6, 4))
			var region := _rect2(pool[rng.randi_range(0, pool.size() - 1)])
			var placed := _sprite(props, texture, region, cell, offset, wind.get(kind))
			if kind == "flor":
				_flower_spots.append(placed.position + Vector2(round(region.size.x / 2.0), -region.size.y))
			taken[cell] = true
	return true


## A maior elipse de contato que não passa da largura do objeto (ou a menor, se todas passarem).
func _contact_shadow(by_name: Dictionary, width: float) -> Rect2:
	var best := Rect2()
	for shadow_name: String in CONTACT_SHADOWS:
		if not by_name.has(shadow_name):
			continue
		var r := _rect2(by_name[shadow_name])
		if best == Rect2() or r.size.x <= width:
			best = r
	return best


var _flower_spots := PackedVector2Array()


## Folhas caindo da beirada de baixo da copa (no meio dela, verde sobre verde, não se veriam):
## partículas com 2 quadros (verde-clara/amarelada) sorteados por folha.
func _leaves(parent: Node2D, cell: Vector2i, canopy: Vector2, trunk_height: float, big: bool) -> void:
	var p := CPUParticles2D.new()
	p.name = "Folhas_%d_%d" % [cell.x, cell.y]
	p.texture = load(FX_DIR + "folhas.png")
	var material := CanvasItemMaterial.new()
	material.particles_animation = true
	material.particles_anim_h_frames = 2
	material.particles_anim_v_frames = 1
	p.material = material
	p.anim_offset_max = 0.99
	p.position = Vector2(cell.x * TILE + TILE / 2.0, (cell.y + 1) * TILE - 2 - trunk_height - canopy.y * 0.2).round()
	p.amount = LEAVES_BIG if big else LEAVES_SMALL
	p.lifetime = LEAF_LIFETIME
	p.preprocess = LEAF_LIFETIME
	p.randomness = 0.8
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = (canopy * Vector2(0.4, 0.12)).round()
	p.direction = Vector2(1, 0.4)
	p.spread = 45.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 8.0
	p.gravity = Vector2(3, 9)
	p.angle_min = -180.0
	p.angle_max = 180.0
	p.angular_velocity_min = -120.0
	p.angular_velocity_max = 120.0
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.03, LEAF_VISIBLE - 0.06, LEAF_VISIBLE, 1.0])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0), Color(1, 1, 1, 0)])
	p.color_ramp = fade
	parent.add_child(p)
	p.owner = parent.owner


## Casa, caixa de envio e barraca: Interactable com a sprite (origem na base) e as células bloqueadas.
## Retorna as células ocupadas (vazio se faltar textura).
func _place_buildings(parent: Node2D, obstacles: TileMapLayer, specs: Array) -> Dictionary:
	var used := {}
	for b: Array in specs:
		var texture := load(BUILDINGS_DIR + b[3]) as Texture2D
		if texture == null:
			push_error("Placeholder ausente: %s. Rode tools/generate_placeholders.gd e importe o projeto." % b[3])
			return {}
		var top_left: Vector2i = b[4]
		var size: Vector2i = b[5]
		var it := Interactable.new()
		it.name = b[0]
		it.display_name = b[1]
		it.kind = b[2]
		it.cells.assign(b[6])
		it.target_map = b[7]
		it.target_entry = b[8]
		if b[9] != "":
			it.locked_message = b[9]
		# Base: fundo da área ocupada, centro na horizontal.
		it.position = Vector2((top_left.x + size.x / 2.0) * TILE, (top_left.y + size.y) * TILE).round()
		parent.add_child(it)
		it.owner = parent.owner
		var sprite := Sprite2D.new()
		sprite.texture = texture
		sprite.centered = false
		sprite.offset = (Vector2(-texture.get_width() / 2.0, -texture.get_height())).round()
		it.add_child(sprite)
		sprite.owner = parent.owner
		for y in size.y:
			for x in size.x:
				var cell := top_left + Vector2i(x, y)
				obstacles.set_cell(cell, GRASS, CENTER)
				used[cell] = true
	return used


func _near_hole(cell: Vector2i, holes: Dictionary) -> bool:
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if holes.has(cell + Vector2i(dx, dy)):
				return true
	return false


func _rect2(d: Dictionary) -> Rect2:
	var r: Array = d["rect"]
	return Rect2(r[0], r[1], r[2], r[3])


## Sprite com a base apoiada no fundo da célula (2 px acima), centralizado na horizontal.
## A origem do nó fica na base (canto inferior esquerdo): o shader de vento prende os vértices de y = 0.
func _sprite(parent: Node2D, texture: Texture2D, region: Rect2, cell: Vector2i, offset: Vector2,
		material: Material = null) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = texture
	s.region_enabled = true
	s.region_rect = region
	s.centered = false
	s.offset = Vector2(0, -region.size.y)
	s.position = Vector2(cell.x * TILE + (TILE - region.size.x) / 2.0, (cell.y + 1) * TILE - 2) + offset
	s.position = s.position.round()
	s.material = material
	parent.add_child(s)
	s.owner = parent.owner if parent.owner != null else parent.get_parent()
	return s


func _layer(layer_name: String, tileset: TileSet, collision: bool) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = tileset
	layer.collision_enabled = collision
	return layer
