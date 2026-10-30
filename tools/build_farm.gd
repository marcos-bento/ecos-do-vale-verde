# Monta o TileSet (a partir dos atlas de 32 px) e a cena da fazenda (a partir de FARM_LAYOUT).
#
# Pré-requisitos: tools/import_tileset.gd já rodou e o projeto foi importado
#                 (godot --headless --path . --editor --quit).
# godot --headless --path . --script res://tools/build_farm.gd -- --force
#
# Sobrescreve farm_tileset.tres e farm.tscn. Depois que o mapa for editado à mão
# no editor, NÃO rode de novo (por isso exige "--force").
extends SceneTree

const TILE := 32
const TERRAIN_PNG := "res://assets/tilesets/terrain_32.png"
const OBJECTS_PNG := "res://assets/tilesets/objects_32.png"
const TILESET_TRES := "res://assets/tilesets/farm_tileset.tres"
const FARM_TSCN := "res://scenes/maps/farm.tscn"

const TERRAIN := 0
const OBJECTS := 1

# --- Terreno (terrain_32.png)
const GRASS := [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0),
	Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1),
	Vector2i(0, 2), Vector2i(1, 2), Vector2i(2, 2), Vector2i(3, 2),
	Vector2i(0, 3), Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3),
]
## Terra lisa: única fonte da área cultivável (custom data "plantable").
const DIRT := [Vector2i(6, 0), Vector2i(4, 1), Vector2i(7, 1), Vector2i(5, 2), Vector2i(6, 3)]
## Terra arada (usada pelo FarmingController no SoilVisual).
const TILLED := Vector2i(4, 0)
## Caminho: máscara de vizinhos N=1 L=2 S=4 O=8 → (m % 8, 8 + m / 8).
const PATH_ROW := 8

# --- Objetos (objects_32.png)
const ROCKS := [
	Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0), Vector2i(4, 0), Vector2i(5, 0), Vector2i(6, 0), Vector2i(7, 0),
	Vector2i(0, 1), Vector2i(1, 1), Vector2i(2, 1), Vector2i(3, 1), Vector2i(4, 1), Vector2i(5, 1), Vector2i(6, 1), Vector2i(7, 1),
]
const FENCE_H := Vector2i(0, 2)
const FENCE_POST := Vector2i(7, 2)
const BUSHES := [Vector2i(0, 5), Vector2i(1, 5), Vector2i(2, 5)]
const FLOWERS := [Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5), Vector2i(7, 6)]
const STUMP := Vector2i(0, 4)
const LOG := Vector2i(1, 4)
const BARREL := Vector2i(3, 4)
const WOODPILE := Vector2i(7, 4)
const TWIGS := Vector2i(2, 6)
const PEBBLES := Vector2i(4, 6)
## Objetos sem colisão (vão na camada Decor): flores, plantinhas, folhas, manchas de chão.
const DECOR_ONLY := [
	Vector2i(5, 5), Vector2i(6, 5), Vector2i(7, 5), Vector2i(7, 6), Vector2i(0, 6), Vector2i(1, 6), Vector2i(3, 6),
	Vector2i(5, 6), Vector2i(6, 6), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7),
]

# Legenda:  . grama      F terra cultivável   = caminho   P caminho + spawn
#           # cerca      R pedra              T arbusto   * flores (decoração)
#           S toco       B barril             W lenha     L tronco   x gravetos   o pedrinhas
# O campo, a pedra (7,7), o spawn (18,9) e as cercas ficam nas mesmas células do mapa
# anterior: saves antigos e testes continuam válidos.
const FARM_LAYOUT := [
	"##############################",
	"#..*.........=.......*.....TT#",
	"#.......x....=...........*..T#",
	"#..T.........=......*.S......#",
	"#.FFFFFFFFFFF=.....T*...o....#",
	"#.FFFFFFFFFFF=......B.W*.....#",
	"#.FFFFFFFFFFF=...*.......T...#",
	"#.FFFFFRFFFFF=.....*...*.....#",
	"#.FFFFFFFFFFF=...............#",
	"#.FFFFFFFFFFF=====P=========.#",
	"#.FFFFFFFFFFF=...............#",
	"#.FFFFFFFFFFF=...........R...#",
	"#.*..........=...............#",
	"#.....R......=........T......#",
	"#..*.........=..*.........*..#",
	"#.....T......=.....L.........#",
	"#..*.........=..........R....#",
	"#.........*..=..x.........*..#",
	"#T...........=..............T#",
	"##############################",
]

const SINGLE_OBJECTS := {"S": STUMP, "B": BARREL, "W": WOODPILE, "L": LOG, "x": TWIGS, "o": PEBBLES}


func _initialize() -> void:
	if not OS.get_cmdline_user_args().has("--force"):
		push_error("Sobrescreve %s e %s. Rode com '-- --force'." % [TILESET_TRES, FARM_TSCN])
		quit(1)
		return
	quit(0 if _build() else 1)


func _build() -> bool:
	var terrain_tex := load(TERRAIN_PNG) as Texture2D
	var objects_tex := load(OBJECTS_PNG) as Texture2D
	if terrain_tex == null or objects_tex == null:
		push_error("Atlas não importados. Rode tools/import_tileset.gd e depois 'godot --headless --path . --editor --quit'.")
		return false
	var tileset := _make_tileset(terrain_tex, objects_tex)
	if ResourceSaver.save(tileset, TILESET_TRES) != OK:
		return false
	return _make_farm(load(TILESET_TRES))


func _make_tileset(terrain_tex: Texture2D, objects_tex: Texture2D) -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE, TILE)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 0)
	# Fonte ÚNICA da área cultivável: custom data "plantable" nos tiles do Ground.
	tileset.add_custom_data_layer()
	tileset.set_custom_data_layer_name(0, "plantable")
	tileset.set_custom_data_layer_type(0, TYPE_BOOL)

	var terrain := _add_atlas(tileset, terrain_tex, TERRAIN)
	for coords: Vector2i in _all_cells(terrain):
		terrain.get_tile_data(coords, 0).set_custom_data("plantable", coords in DIRT)

	var objects := _add_atlas(tileset, objects_tex, OBJECTS)
	var half := TILE / 2.0
	var square := PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)])
	for coords: Vector2i in _all_cells(objects):
		var data := objects.get_tile_data(coords, 0)
		data.set_custom_data("plantable", false)
		if coords not in DECOR_ONLY:
			data.add_collision_polygon(0)
			data.set_collision_polygon_points(0, 0, square)
	return tileset


func _add_atlas(tileset: TileSet, texture: Texture2D, source_id: int) -> TileSetAtlasSource:
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE, TILE)
	tileset.add_source(source, source_id)
	var grid := Vector2i(texture.get_size()) / TILE
	var image := texture.get_image()
	for y in grid.y:
		for x in grid.x:
			# Pula células totalmente vazias (ex.: máscara 0 do caminho).
			if not image.get_region(Rect2i(Vector2i(x, y) * TILE, Vector2i(TILE, TILE))).is_invisible():
				source.create_tile(Vector2i(x, y))
	return source


func _all_cells(source: TileSetAtlasSource) -> Array:
	var cells := []
	for i in source.get_tiles_count():
		cells.append(source.get_tile_id(i))
	return cells


func _make_farm(tileset: TileSet) -> bool:
	var farm := Node2D.new()
	farm.name = "Farm"
	farm.set_script(load("res://scripts/maps/farm_map.gd"))
	var ground := _layer("Ground", tileset, false)
	var soil := _layer("SoilVisual", tileset, false)
	var decor := _layer("Decor", tileset, false)
	var obstacles := _layer("Obstacles", tileset, true)
	var spawn := Marker2D.new()
	spawn.name = "PlayerSpawn"
	var farming := Node.new()
	farming.name = "FarmingController"
	farming.set_script(load("res://scripts/farming/farming_controller.gd"))
	for node in [ground, soil, decor, obstacles, spawn, farming]:
		farm.add_child(node)
		node.owner = farm

	# Sorteio determinístico: rodar de novo gera o mesmo mapa.
	var rng := RandomNumberGenerator.new()
	rng.seed = 2026
	var height := FARM_LAYOUT.size()
	for y in height:
		var row: String = FARM_LAYOUT[y]
		for x in row.length():
			var cell := Vector2i(x, y)
			var ch := row[x]
			match ch:
				"F":
					ground.set_cell(cell, TERRAIN, _pick(rng, DIRT))
				"=", "P":
					ground.set_cell(cell, TERRAIN, _path_tile(x, y))
					if ch == "P":
						spawn.position = ground.map_to_local(cell)
				"R":
					ground.set_cell(cell, TERRAIN, _pick(rng, DIRT) if _next_to_field(x, y) else _pick(rng, GRASS))
					obstacles.set_cell(cell, OBJECTS, _pick(rng, ROCKS))
				_:
					ground.set_cell(cell, TERRAIN, _pick(rng, GRASS))
			match ch:
				"#":
					var is_edge_row := y == 0 or y == height - 1
					var is_corner := x == 0 or x == row.length() - 1
					obstacles.set_cell(cell, OBJECTS, FENCE_H if is_edge_row and not is_corner else FENCE_POST)
				"T":
					obstacles.set_cell(cell, OBJECTS, _pick(rng, BUSHES))
				"*":
					decor.set_cell(cell, OBJECTS, _pick(rng, FLOWERS))
				_:
					if SINGLE_OBJECTS.has(ch):
						obstacles.set_cell(cell, OBJECTS, SINGLE_OBJECTS[ch])

	DirAccess.make_dir_recursive_absolute("res://scenes/maps")
	var packed := PackedScene.new()
	if packed.pack(farm) != OK:
		return false
	var err := ResourceSaver.save(packed, FARM_TSCN)
	farm.free()
	return err == OK


func _layer(layer_name: String, tileset: TileSet, collision: bool) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = tileset
	layer.collision_enabled = collision
	return layer


func _pick(rng: RandomNumberGenerator, options: Array) -> Vector2i:
	return options[rng.randi_range(0, options.size() - 1)]


func _is_path(x: int, y: int) -> bool:
	if y < 0 or y >= FARM_LAYOUT.size():
		return false
	var row: String = FARM_LAYOUT[y]
	return x >= 0 and x < row.length() and row[x] in ["=", "P"]


func _path_tile(x: int, y: int) -> Vector2i:
	var mask := 0
	if _is_path(x, y - 1): mask |= 1
	if _is_path(x + 1, y): mask |= 2
	if _is_path(x, y + 1): mask |= 4
	if _is_path(x - 1, y): mask |= 8
	if mask == 0:
		push_error("Caminho isolado em (%d,%d)" % [x, y])
		mask = 15
	return Vector2i(mask % 8, PATH_ROW + mask / 8)


func _next_to_field(x: int, y: int) -> bool:
	# Pedra dentro do campo fica sobre terra (testa a regra "obstáculo bloqueia o cultivo").
	var row: String = FARM_LAYOUT[y]
	return (x > 0 and row[x - 1] == "F") or (x + 1 < row.length() and row[x + 1] == "F")
