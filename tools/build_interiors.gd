# Monta interior_tileset.tres e as cenas de interior (casa; loja na etapa da vila) a partir dos
# placeholders de tools/generate_placeholders.gd (assets/interior/).
#
# Pré-requisito: projeto importado ('godot --headless --path . --editor --quit').
# godot --headless --path . --script res://tools/build_interiors.gd -- --force
# Só uma sala, sem refazer o tileset nem as outras cenas (ex.: a sala de debug):
# godot --headless --path . --script res://tools/build_interiors.gd -- --force --only=debug_room
#
# Cada interior: Ground (piso e paredes, visível), Tapete, Props (móveis sem Usar), Interactables (porta,
# cama, balcão...), Obstacles (invisível, colisão) e Entries (Marker2D por entrada).
extends SceneTree

const TILE := 32
const ATLAS := "res://assets/interior/interior_32.png"
const FURNITURE_DIR := "res://assets/interior/"
const TILESET_TRES := "res://assets/tilesets/interior_tileset.tres"

## Layout do atlas (ver _draw_interior_atlas em generate_placeholders.gd).
const FLOORS: Array[Vector2i] = [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0), Vector2i(3, 0)]
const WALL := Vector2i(0, 1)
const WINDOW := Vector2i(1, 1)
const CAP := Vector2i(2, 1)
const DOORMAT := Vector2i(3, 1)
const RUG_CORNER := Vector2i(0, 2)
const RUG_EDGE := Vector2i(1, 2)
const RUG_FILL := Vector2i(2, 2)
const COLLIDER := Vector2i(3, 2)

const FLIP_H := TileSetAtlasSource.TRANSFORM_FLIP_H
const FLIP_V := TileSetAtlasSource.TRANSFORM_FLIP_V
const TRANSPOSE := TileSetAtlasSource.TRANSFORM_TRANSPOSE

## Uma sala: tamanho em células (bordas são parede), janelas na parede de cima, tapete,
## móveis [nome do png, célula de base esquerda, largura em células, altura em células] (bloqueiam),
## interagíveis [nome, Kind, png ou "", células, destino, entrada de destino] e entradas.
const ROOMS := {
	"house": {
		"backdrop": "fundo_quarto",
		"backdrop_node": "FundoQuarto",
		"scene": "res://scenes/maps/house.tscn",
		"name": "Casa",
		"size": Vector2i(10, 8),
		"windows": [Vector2i(2, 1), Vector2i(7, 1)],
		"rug": Rect2i(3, 4, 4, 2),
		"furniture": [["mesa", Vector2i(6, 2), 2, 1], ["bau", Vector2i(8, 2), 1, 1],
			["vaso", Vector2i(1, 6), 1, 1], ["vaso", Vector2i(8, 6), 1, 1]],
		"interactables": [
			["Cama", Interactable.Kind.BED, "cama", [Vector2i(1, 2), Vector2i(1, 3)], "", ""],
			["Porta", Interactable.Kind.DOOR, "", [Vector2i(4, 7)], "farm", "porta_casa"],
		],
		"entries": {"porta": Vector2i(4, 6), "cama": Vector2i(2, 3)},
	},
	"shop": {
		"backdrop": "fundo_emporio",
		"backdrop_node": "FundoEmporio",
		"scene": "res://scenes/maps/shop.tscn",
		"name": "Empório",
		"size": Vector2i(10, 8),
		"windows": [Vector2i(4, 1), Vector2i(5, 1)],
		"rug": Rect2i(3, 5, 4, 2),
		"furniture": [["mercadorias", Vector2i(1, 2), 2, 1], ["estante", Vector2i(7, 2), 2, 1],
			["vaso", Vector2i(1, 6), 1, 1], ["vaso", Vector2i(8, 6), 1, 1]],
		"interactables": [
			["Balcão", Interactable.Kind.SHOP, "balcao", [Vector2i(3, 3), Vector2i(4, 3), Vector2i(5, 3)], "", ""],
			["Porta", Interactable.Kind.DOOR, "", [Vector2i(4, 7)], "village", "porta_loja"],
		],
		"entries": {"porta": Vector2i(4, 6)},
		"npcs": [["cida", Vector2i(4, 2), Vector2i.DOWN]],
	},
	# Sala de debug (só em builds de depuração): alçapão no canto da casa. O conteúdo (painel, baú
	# com todos os itens, culturas, moradores, animais, pedras, golem andando) é posto por código
	# (DebugRoom; alas leste com a arte 2x, a lavoura nova, os moradores e casas/vila/TV). Sem fundo desenhado: a sala é grande demais para a arte da oficina (26x14), então
	# o chão é de ladrilhos e o tapete aparece.
	"debug_room": {
		"scene": "res://scenes/maps/debug_room.tscn",
		"name": "Sala de debug",
		"size": Vector2i(148, 26),
		"windows": [Vector2i(5, 1), Vector2i(12, 1), Vector2i(20, 1), Vector2i(28, 1), Vector2i(35, 1), Vector2i(43, 1), Vector2i(50, 1), Vector2i(58, 1), Vector2i(66, 1), Vector2i(76, 1), Vector2i(83, 1), Vector2i(92, 1), Vector2i(100, 1), Vector2i(107, 1), Vector2i(114, 1), Vector2i(121, 1), Vector2i(129, 1), Vector2i(144, 1)],
		"rug": Rect2i(17, 22, 7, 2),
		"furniture": [],
		"interactables": [
			["Escada", Interactable.Kind.DOOR, "", [Vector2i(20, 25)], "house", "alcapao"],
		],
		"entries": {"escada": Vector2i(20, 24)},
	},
}
const NPC_SCENE := "res://scenes/npc/npc.tscn"
const UPPER_WALL := Vector2i(0, 3)
const UPPER_WINDOW := Vector2i(1, 3)
const WINDOW_LIGHT := Vector2i(2, 3)


func _initialize() -> void:
	if not OS.get_cmdline_user_args().has("--force"):
		push_error("Sobrescreve %s e as cenas de interior. Rode com '-- --force'." % TILESET_TRES)
		quit(1)
		return
	quit(0 if _build() else 1)


func _build() -> bool:
	if not _only().is_empty():
		var existing := load(TILESET_TRES) as TileSet
		for map_id: String in _only():
			if not ROOMS.has(map_id) or not _make_room(map_id, ROOMS[map_id], existing):
				return false
		return true
	var texture := load(ATLAS) as Texture2D
	if texture == null:
		push_error("Placeholder ausente: %s. Rode tools/generate_placeholders.gd e importe o projeto." % ATLAS)
		return false
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(TILE, TILE)
	tileset.add_physics_layer()
	tileset.set_physics_layer_collision_layer(0, 1)
	tileset.set_physics_layer_collision_mask(0, 0)
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(TILE, TILE)
	tileset.add_source(source, 0)
	for y in 4:
		for x in 4:
			source.create_tile(Vector2i(x, y))
	var half := TILE / 2.0
	var solid := source.get_tile_data(COLLIDER, 0)
	solid.add_collision_polygon(0)
	solid.set_collision_polygon_points(0, 0, PackedVector2Array([Vector2(-half, -half), Vector2(half, -half), Vector2(half, half), Vector2(-half, half)]))
	if ResourceSaver.save(tileset, TILESET_TRES) != OK:
		return false
	tileset = load(TILESET_TRES)
	for map_id: String in ROOMS:
		if not _only().is_empty() and not _only().has(map_id):
			continue
		if not _make_room(map_id, ROOMS[map_id], tileset):
			return false
	return true


## Salas pedidas com --only=a,b (vazio = todas, refazendo o tileset).
func _only() -> PackedStringArray:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			return arg.trim_prefix("--only=").split(",", false)
	return PackedStringArray()


func _make_room(map_id: String, room: Dictionary, tileset: TileSet) -> bool:
	var root := Node2D.new()
	root.name = map_id.capitalize().replace(" ", "")
	root.set_script(load("res://scripts/maps/game_map.gd"))
	root.set("map_id", StringName(map_id))
	root.set("display_name", room["name"])
	var ground := _layer("Ground", tileset, false)
	var rug := _layer("Tapete", tileset, false)
	var daylight := _layer("LuzDasJanelas", tileset, false)
	var shadows := Node2D.new()
	shadows.name = "SombrasDosMoveis"
	var props := Node2D.new()
	props.name = "Props"
	var interactables := Node2D.new()
	interactables.name = "Interactables"
	var obstacles := _layer("Obstacles", tileset, true)
	obstacles.visible = false
	var entries := Node2D.new()
	entries.name = "Entries"
	var npcs := Node2D.new()
	npcs.name = "NPCs"
	for node in [ground, rug, daylight, shadows, props, npcs, interactables, obstacles, entries]:
		root.add_child(node)
		node.owner = root

	if room.has("backdrop"):
		var backdrop := Sprite2D.new()
		backdrop.name = room["backdrop_node"]
		backdrop.texture = load(FURNITURE_DIR + room["backdrop"] + ".png")
		backdrop.centered = false
		backdrop.offset = Vector2(64, 16) # Mantém o fundo na origem da ordenação por Y.
		backdrop.scale = Vector2(0.5, 0.5)
		root.add_child(backdrop)
		root.move_child(backdrop, rug.get_index())
		backdrop.owner = root
		rug.hide() # O desenho do fundo inclui o tapete.

	var size: Vector2i = room["size"]
	var doors := {}
	for it: Array in room["interactables"]:
		if it[1] == Interactable.Kind.DOOR:
			for cell: Vector2i in it[3]:
				doors[cell] = true
	for y in size.y:
		for x in size.x:
			var cell := Vector2i(x, y)
			var border := x == 0 or y == 0 or x == size.x - 1 or y == size.y - 1
			if doors.has(cell):
				ground.set_cell(cell, 0, DOORMAT)
			elif y == 0 and x > 0 and x < size.x - 1:
				ground.set_cell(cell, 0, UPPER_WINDOW if cell + Vector2i.DOWN in room["windows"] else UPPER_WALL)
			elif y == 1 and not border:
				ground.set_cell(cell, 0, WINDOW if (room["windows"] as Array).has(cell) else WALL)
			elif border:
				ground.set_cell(cell, 0, CAP)
			else:
				ground.set_cell(cell, 0, FLOORS[(x + 3 * y) % FLOORS.size()])
			if border or y == 1:
				obstacles.set_cell(cell, 0, COLLIDER)
	_paint_rug(rug, room["rug"])
	for window: Vector2i in room["windows"]:
		daylight.set_cell(window + Vector2i.DOWN, 0, WINDOW_LIGHT)
		if map_id in ["house", "shop"]:
			var light := preload("res://assets/interior/luz_janela.tscn").instantiate() as PointLight2D
			light.name = "Janela%d" % window.x
			light.position = Vector2((window.x + 0.5) * TILE, 74)
			daylight.add_child(light)
			light.owner = root

	for f: Array in room["furniture"]:
		var sprite := _furniture_sprite(f[0], f[1], f[2], f[3])
		if sprite == null:
			return false
		props.add_child(sprite)
		sprite.owner = root
		if f[0] == "vaso":
			sprite.material = preload("res://assets/interior/vaso_luz.tres")
			var side := 1.0 if sprite.position.x < size.x * TILE * 0.5 else -1.0
			sprite.set_instance_shader_parameter("window_side", side)
		else:
			_add_contact_shadow(sprite, shadows, root)
		for dx in f[2]:
			for dy in f[3]:
				obstacles.set_cell(f[1] + Vector2i(dx, -dy), 0, COLLIDER)
	for spec: Array in room["interactables"]:
		var it := Interactable.new()
		it.name = spec[0]
		it.kind = spec[1]
		it.display_name = spec[0]
		it.cells.assign(spec[3])
		it.target_map = spec[4]
		it.target_entry = spec[5]
		interactables.add_child(it)
		it.owner = root
		if spec[2] != "":
			var cells: Array = spec[3]
			var bottom_left := Vector2i(cells.map(func(c: Vector2i) -> int: return c.x).min(), cells.map(func(c: Vector2i) -> int: return c.y).max())
			var width: int = cells.map(func(c: Vector2i) -> int: return c.x).max() - bottom_left.x + 1
			var sprite := _furniture_sprite(spec[2], bottom_left, width, 1)
			if sprite == null:
				return false
			it.add_child(sprite)
			sprite.owner = root
			_add_contact_shadow(sprite, shadows, root)
		for cell: Vector2i in spec[3]:
			obstacles.set_cell(cell, 0, COLLIDER)
	for spec: Array in room.get("npcs", []):
		var npc := (load(NPC_SCENE) as PackedScene).instantiate()
		npc.name = String(spec[0]).capitalize()
		npc.set("npc_id", spec[0])
		npc.set("facing", spec[2])
		npc.position = ground.map_to_local(spec[1])
		npcs.add_child(npc)
		npc.owner = root
	var entry_map: Dictionary = room["entries"]
	for entry_id: String in entry_map:
		var marker := Marker2D.new()
		marker.name = entry_id
		marker.position = ground.map_to_local(entry_map[entry_id])
		entries.add_child(marker)
		marker.owner = root

	var packed := PackedScene.new()
	var ok := packed.pack(root) == OK and ResourceSaver.save(packed, room["scene"]) == OK
	root.free()
	return ok


## Tapete com borda: cantos e bordas são a mesma peça girada pelas flags de transformação do tile.
func _paint_rug(layer: TileMapLayer, rect: Rect2i) -> void:
	for y in range(rect.position.y, rect.end.y):
		for x in range(rect.position.x, rect.end.x):
			var left := x == rect.position.x
			var right := x == rect.end.x - 1
			var top := y == rect.position.y
			var bottom := y == rect.end.y - 1
			var coords := RUG_FILL
			var flags := 0
			if (left or right) and (top or bottom):
				coords = RUG_CORNER
				flags = (FLIP_H if right else 0) | (FLIP_V if bottom else 0)
			elif top or bottom:
				coords = RUG_EDGE
				flags = FLIP_V if bottom else 0
			elif left or right:
				coords = RUG_EDGE
				flags = TRANSPOSE | (FLIP_H if right else 0)
			layer.set_cell(Vector2i(x, y), 0, coords, flags)


## Sprite de móvel com a base apoiada no fundo da célula base_cell, centrada na largura (em células).
func _furniture_sprite(png: String, base_cell: Vector2i, width: int, _height: int) -> Sprite2D:
	var texture := load(FURNITURE_DIR + png + ".png") as Texture2D
	if texture == null:
		push_error("Placeholder ausente: %s.png. Rode tools/generate_placeholders.gd e importe o projeto." % png)
		return null
	var sprite := Sprite2D.new()
	sprite.name = png.capitalize()
	if png in ["balcao", "estante", "mercadorias", "vaso", "cama", "mesa", "bau"]:
		sprite.scale = Vector2(0.5, 0.5)
	sprite.texture = texture
	sprite.centered = false
	sprite.position = Vector2((base_cell.x + width / 2.0) * TILE, (base_cell.y + 1) * TILE - 2).round()
	sprite.offset = Vector2(-texture.get_width() / 2.0, -texture.get_height()).round()
	return sprite


## Projeta os últimos seis pixels do móvel sobre o piso, incluindo o vão entre os pés.
func _add_contact_shadow(sprite: Sprite2D, shadows: Node2D, room: Node2D) -> void:
	var texture := sprite.texture
	var strip_height := mini(roundi(6 / sprite.scale.y), texture.get_height())
	var shadow := Sprite2D.new()
	shadow.texture = texture
	shadow.centered = false
	shadow.region_enabled = true
	shadow.region_rect = Rect2(0, texture.get_height() - strip_height, texture.get_width(), strip_height)
	shadow.position = sprite.position + Vector2(sprite.offset.x * sprite.scale.x + 1, -1)
	shadow.scale = sprite.scale * Vector2(1, 0.5)
	shadow.modulate = Color(0.23, 0.19, 0.18, 0.38)
	shadows.add_child(shadow)
	shadow.owner = room


func _layer(layer_name: String, tileset: TileSet, collision: bool) -> TileMapLayer:
	var layer := TileMapLayer.new()
	layer.name = layer_name
	layer.tile_set = tileset
	layer.collision_enabled = collision
	return layer
