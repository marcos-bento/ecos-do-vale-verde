# Gera os assets PLACEHOLDER do Pacote A (arte própria, temporária).
#
# Etapa 1 (imagens):   godot --headless --path . --script res://tools/generate_placeholders.gd -- images
# Importar:            godot --headless --path . --editor --quit
# Etapa 2 (recursos):  godot --headless --path . --script res://tools/generate_placeholders.gd -- resources
#
# A etapa 2 sobrescreve o TileSet e a cena da fazenda. Depois que o mapa for
# editado à mão no editor, NÃO rode de novo sem "--force".
extends SceneTree

const TILE := 32
const TILES_PNG := "res://assets/tilesets/placeholder_tiles.png"
const PLAYER_PNG := "res://assets/characters/player_placeholder.png"
const TILESET_TRES := "res://assets/tilesets/farm_tileset.tres"
const FARM_TSCN := "res://scenes/maps/farm.tscn"

# Coordenadas no atlas (colunas x linhas de 32 px).
const GRASS := Vector2i(0, 0)
const GRASS_ALT := Vector2i(1, 0)
const FIELD := Vector2i(2, 0)
const PATH := Vector2i(3, 0)
const FENCE := Vector2i(0, 1)
const ROCK := Vector2i(1, 1)
const BUSH := Vector2i(2, 1)
const WATER := Vector2i(3, 1)
const TILLED := Vector2i(0, 2)

# Legenda: . grama  , grama2  F campo cultivável  = caminho
#          # cerca   R pedra   T arbusto           ~ água   P spawn (grama)
const FARM_LAYOUT := [
	"##############################",
	"#..,......====.......,.....TT#",
	"#.........====.........,....T#",
	"#..T......====...............#",
	"#.FFFFFFFFFFF=........~~~~...#",
	"#.FFFFFFFFFFF=.......~~~~~~..#",
	"#.FFFFFFFFFFF=...,...~~~~~~..#",
	"#.FFFFFRFFFFF=........~~~~...#",
	"#.FFFFFFFFFFF=...............#",
	"#.FFFFFFFFFFF=====P==========#",
	"#.FFFFFFFFFFF=...............#",
	"#.FFFFFFFFFFF=....,......R...#",
	"#.............=..............#",
	"#..,..R........=......T......#",
	"#...............=......,.....#",
	"#.....T..........=...........#",
	"#..,..............=.....R....#",
	"#...........,......=.......,.#",
	"#T..................=.......T#",
	"##############################",
]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var ok := false
	if args.has("images"):
		ok = _make_images()
	elif args.has("resources"):
		ok = _make_resources(args.has("--force"))
	else:
		push_error("Use '-- images' ou '-- resources'.")
	quit(0 if ok else 1)


# ---------------------------------------------------------------- imagens

func _make_images() -> bool:
	DirAccess.make_dir_recursive_absolute("res://assets/tilesets")
	DirAccess.make_dir_recursive_absolute("res://assets/characters")

	var tiles := Image.create(TILE * 4, TILE * 3, false, Image.FORMAT_RGBA8)
	_draw_grass(tiles, GRASS, Color("5a9a3c"), Color("4c8a33"), 11)
	_draw_grass(tiles, GRASS_ALT, Color("5f9f3f"), Color("74b04c"), 23)
	_draw_field(tiles, FIELD)
	_draw_path(tiles, PATH)
	_draw_fence(tiles, FENCE)
	_draw_rock(tiles, ROCK)
	_draw_bush(tiles, BUSH)
	_draw_water(tiles, WATER)
	_draw_tilled(tiles, TILLED)

	var player := _draw_player_sheet()
	return tiles.save_png(TILES_PNG) == OK and player.save_png(PLAYER_PNG) == OK


func _cell_rect(cell: Vector2i) -> Rect2i:
	return Rect2i(cell * TILE, Vector2i(TILE, TILE))


func _draw_grass(img: Image, cell: Vector2i, base: Color, blade: Color, seed_value: int) -> void:
	var r := _cell_rect(cell)
	img.fill_rect(r, base)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	for i in 14:
		var p := r.position + Vector2i(rng.randi_range(1, TILE - 2), rng.randi_range(2, TILE - 2))
		img.set_pixelv(p, blade)
		img.set_pixelv(p + Vector2i(0, -1), blade)


func _draw_field(img: Image, cell: Vector2i) -> void:
	# Grama rala sobre terra: indica visualmente a área cultivável.
	var r := _cell_rect(cell)
	img.fill_rect(r, Color("7d9a45"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in 18:
		var p := r.position + Vector2i(rng.randi_range(0, TILE - 2), rng.randi_range(0, TILE - 2))
		img.fill_rect(Rect2i(p, Vector2i(2, 2)), Color("8a6d3f"))


func _draw_path(img: Image, cell: Vector2i) -> void:
	var r := _cell_rect(cell)
	img.fill_rect(r, Color("c2a46e"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	for i in 10:
		var p := r.position + Vector2i(rng.randi_range(1, TILE - 3), rng.randi_range(1, TILE - 3))
		img.fill_rect(Rect2i(p, Vector2i(2, 1)), Color("a88a57"))


func _draw_fence(img: Image, cell: Vector2i) -> void:
	_draw_grass(img, cell, Color("5a9a3c"), Color("4c8a33"), 11)
	var o := cell * TILE
	var wood := Color("8b5a2b")
	var dark := Color("5e3b1a")
	img.fill_rect(Rect2i(o + Vector2i(0, 10), Vector2i(TILE, 4)), wood)
	img.fill_rect(Rect2i(o + Vector2i(0, 20), Vector2i(TILE, 4)), wood)
	for x in [4, 24]:
		img.fill_rect(Rect2i(o + Vector2i(x, 4), Vector2i(5, 26)), wood)
		img.fill_rect(Rect2i(o + Vector2i(x, 4), Vector2i(5, 2)), dark)


func _draw_rock(img: Image, cell: Vector2i) -> void:
	_draw_field(img, cell)
	var c := cell * TILE + Vector2i(16, 18)
	_disc(img, c, 11, Color("6f6f6f"))
	_disc(img, c + Vector2i(-3, -3), 6, Color("9a9a9a"))


func _draw_bush(img: Image, cell: Vector2i) -> void:
	_draw_grass(img, cell, Color("5a9a3c"), Color("4c8a33"), 11)
	var c := cell * TILE + Vector2i(16, 17)
	_disc(img, c, 13, Color("2f6b2a"))
	_disc(img, c + Vector2i(-4, -4), 7, Color("3f8a36"))


func _draw_water(img: Image, cell: Vector2i) -> void:
	var r := _cell_rect(cell)
	img.fill_rect(r, Color("3b78b5"))
	for y in [6, 15, 24]:
		img.fill_rect(Rect2i(r.position + Vector2i(5 + y % 7, y), Vector2i(8, 1)), Color("7fb3e0"))


func _draw_tilled(img: Image, cell: Vector2i) -> void:
	# Terra arada: marrom com sulcos horizontais; desenhada sobre o Ground, cobre o tile inteiro.
	var r := _cell_rect(cell)
	img.fill_rect(r, Color("7a5230"))
	for y in [5, 13, 21, 29]:
		img.fill_rect(Rect2i(r.position + Vector2i(2, y), Vector2i(TILE - 4, 2)), Color("5c3b1f"))
	img.fill_rect(Rect2i(r.position, Vector2i(TILE, 1)), Color("8e6440"))


func _disc(img: Image, center: Vector2i, radius: int, color: Color) -> void:
	for y in range(-radius, radius + 1):
		for x in range(-radius, radius + 1):
			if x * x + y * y <= radius * radius:
				var p := center + Vector2i(x, y)
				if p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height():
					img.set_pixelv(p, color)


func _draw_player_sheet() -> Image:
	# 2 colunas (parado, passo) x 4 linhas (baixo, esquerda, direita, cima).
	var img := Image.create(TILE * 2, TILE * 4, false, Image.FORMAT_RGBA8)
	var skin := Color("f0c08a")
	var hair := Color("6b3f1d")
	var shirt := Color("d0453a")
	var pants := Color("34507a")
	var eye := Color("1c1c1c")
	for row in 4:
		for col in 2:
			var o := Vector2i(col * TILE, row * TILE)
			var step := 1 if col == 1 else 0
			# Pernas (alternam no quadro de passo).
			img.fill_rect(Rect2i(o + Vector2i(11, 24 - step), Vector2i(4, 6 + step)), pants)
			img.fill_rect(Rect2i(o + Vector2i(17, 24 + step), Vector2i(4, 6 - step)), pants)
			# Tronco e cabeça.
			img.fill_rect(Rect2i(o + Vector2i(9, 15), Vector2i(14, 10)), shirt)
			img.fill_rect(Rect2i(o + Vector2i(10, 4), Vector2i(12, 11)), skin)
			img.fill_rect(Rect2i(o + Vector2i(9, 2), Vector2i(14, 4)), hair)
			match row:
				0: # baixo
					img.fill_rect(Rect2i(o + Vector2i(12, 9), Vector2i(2, 2)), eye)
					img.fill_rect(Rect2i(o + Vector2i(18, 9), Vector2i(2, 2)), eye)
				1: # esquerda
					img.fill_rect(Rect2i(o + Vector2i(18, 4), Vector2i(4, 7)), hair)
					img.fill_rect(Rect2i(o + Vector2i(11, 9), Vector2i(2, 2)), eye)
				2: # direita
					img.fill_rect(Rect2i(o + Vector2i(10, 4), Vector2i(4, 7)), hair)
					img.fill_rect(Rect2i(o + Vector2i(19, 9), Vector2i(2, 2)), eye)
				3: # cima: só cabelo
					img.fill_rect(Rect2i(o + Vector2i(10, 4), Vector2i(12, 9)), hair)
	return img


# ---------------------------------------------------------------- recursos

func _make_resources(force: bool) -> bool:
	if FileAccess.file_exists(FARM_TSCN) and not force:
		push_error("%s já existe. Use '-- resources --force' para sobrescrever." % FARM_TSCN)
		return false
	var texture := load(TILES_PNG) as Texture2D
	if texture == null:
		push_error("Textura não importada. Rode 'godot --headless --path . --editor --quit' antes.")
		return false

	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE, TILE)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 0)
	# Fonte ÚNICA da área cultivável: custom data "plantable" nos tiles do Ground.
	tileset.add_custom_data_layer()
	tileset.set_custom_data_layer_name(0, "plantable")
	tileset.set_custom_data_layer_type(0, TYPE_BOOL)

	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE, TILE)
	tileset.add_source(source, 0)

	var half := TILE / 2.0
	var full_square := PackedVector2Array([
		Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)])
	for coords in [GRASS, GRASS_ALT, FIELD, PATH, FENCE, ROCK, BUSH, WATER, TILLED]:
		source.create_tile(coords)
		var data := source.get_tile_data(coords, 0)
		data.set_custom_data("plantable", coords == FIELD)
		if coords in [FENCE, ROCK, BUSH, WATER]:
			data.add_collision_polygon(0)
			data.set_collision_polygon_points(0, 0, full_square)

	if ResourceSaver.save(tileset, TILESET_TRES) != OK:
		return false
	tileset = load(TILESET_TRES)

	var farm := Node2D.new()
	farm.name = "Farm"
	farm.set_script(load("res://scripts/maps/farm_map.gd"))
	var ground := TileMapLayer.new()
	ground.name = "Ground"
	ground.tile_set = tileset
	ground.collision_enabled = false
	var soil := TileMapLayer.new()
	soil.name = "SoilVisual"
	soil.tile_set = tileset
	soil.collision_enabled = false
	var obstacles := TileMapLayer.new()
	obstacles.name = "Obstacles"
	obstacles.tile_set = tileset
	var spawn := Marker2D.new()
	spawn.name = "PlayerSpawn"
	var farming := Node.new()
	farming.name = "FarmingController"
	farming.set_script(load("res://scripts/farming/farming_controller.gd"))
	for node in [ground, soil, obstacles, spawn, farming]:
		farm.add_child(node)
		node.owner = farm

	for y in FARM_LAYOUT.size():
		var row: String = FARM_LAYOUT[y]
		for x in row.length():
			var cell := Vector2i(x, y)
			var ch := row[x]
			match ch:
				",": ground.set_cell(cell, 0, GRASS_ALT)
				"F": ground.set_cell(cell, 0, FIELD)
				"=": ground.set_cell(cell, 0, PATH)
				"R": ground.set_cell(cell, 0, FIELD if _neighbour_is_field(x, y) else GRASS)
				"P":
					ground.set_cell(cell, 0, PATH)
					spawn.position = ground.map_to_local(cell)
				_: ground.set_cell(cell, 0, GRASS)
			match ch:
				"#": obstacles.set_cell(cell, 0, FENCE)
				"R": obstacles.set_cell(cell, 0, ROCK)
				"T": obstacles.set_cell(cell, 0, BUSH)
				"~": obstacles.set_cell(cell, 0, WATER)

	DirAccess.make_dir_recursive_absolute("res://scenes/maps")
	var packed := PackedScene.new()
	if packed.pack(farm) != OK:
		return false
	var err := ResourceSaver.save(packed, FARM_TSCN)
	farm.free()
	return err == OK


func _neighbour_is_field(x: int, y: int) -> bool:
	# Pedra dentro do campo fica sobre terra cultivável (testa a regra "obstáculo bloqueia").
	var row: String = FARM_LAYOUT[y]
	return (x > 0 and row[x - 1] == "F") or (x + 1 < row.length() and row[x + 1] == "F")
