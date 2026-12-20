## Pacote Águas (19/12): pinta uma água nova num mapa já pronto (Poço da Pedreira, lago subterrâneo da
## mina), com a mesma arte e o mesmo jeito das lagoas do tools/build_farm.gd: camadas "Agua" (rasa) e
## "AguaFunda" (funda) em grade dupla, com o shader da água. As células da água ficam bloqueadas (não se
## anda nelas) e a funda é o miolo: célula com as 8 vizinhas também na água.
class_name WaterPond
extends RefCounted

const PIECES := preload("res://scripts/maps/terrain_corners.gd").PIECES
const TILESET := "res://assets/tilesets/farm_tileset.tres"
const SHADER := "res://assets/shaders/water.gdshader"
const SHALLOW := {"layer": "Agua", "source": 5, "fill": "res://assets/tilesets/agua_rasa_miolo.png", "params": {}}
const DEEP := {"layer": "AguaFunda", "source": 6, "fill": "res://assets/tilesets/agua_profunda_miolo.png",
	"params": {"drift": Vector2(0.8, 0.3), "wave_speed": 1.0}}

## Margem de pedra do lago da mina (Codex, 20/12): mesmo layout do atlas da água rasa; a versão 2x
## (agua_mina_32_2x.png) o GroundArt acha pelo nome.
const MINE_SHORE := "res://assets/tilesets/agua_mina_32.png"

static var _masks := {}


## Pedaço do atlas (0..3, 0..3) -> máscara dos 4 cantos (1 = cima esq., 2 = cima dir., 4 = baixo esq., 8 = baixo dir.).
static func mask_of(piece: Vector2i) -> int:
	if _masks.is_empty():
		for mask: int in PIECES:
			_masks[PIECES[mask]] = mask
	return int(_masks.get(piece, 0))


## Miolo da água: as células com as 8 vizinhas também nela.
static func deep_cells(cells: Dictionary) -> Dictionary:
	var out := {}
	for cell: Vector2i in cells:
		var inner := true
		for dy in range(-1, 2):
			for dx in range(-1, 2):
				inner = inner and cells.has(cell + Vector2i(dx, dy))
		if inner:
			out[cell] = true
	return out


## Pinta a água (cells: Vector2i -> true) logo acima de `below` (a camada de chão sobre a qual a água fica).
## shore: atlas da margem da água rasa no lugar do de sempre (lago da mina: MINE_SHORE); vai numa cópia
## do TileSet só desta camada, sem mexer no compartilhado nem na água funda.
static func paint(map: GameMap, cells: Dictionary, below: Node, shore: String = "") -> void:
	if cells.is_empty():
		return
	var tileset := load(TILESET) as TileSet
	var shallow_set := tileset
	if shore != "" and ResourceLoader.exists(shore):
		shallow_set = tileset.duplicate(true) as TileSet
		(shallow_set.get_source(int(SHALLOW["source"])) as TileSetAtlasSource).texture = load(shore)
	var deep := deep_cells(cells)
	var index := below.get_index() + 1
	for spec: Dictionary in [SHALLOW, DEEP]:
		var layer := map.get_node_or_null(String(spec["layer"])) as TileMapLayer
		if layer == null:
			layer = TileMapLayer.new()
			layer.name = String(spec["layer"])
			layer.tile_set = shallow_set if spec == SHALLOW else tileset
			layer.position = Vector2(-16, -16)
			layer.collision_enabled = false
			var material := ShaderMaterial.new()
			material.shader = load(SHADER)
			material.set_shader_parameter("water_tex", load(String(spec["fill"])))
			for param: String in spec["params"]:
				material.set_shader_parameter(param, spec["params"][param])
			layer.material = material
			map.add_child(layer)
			map.move_child(layer, index)
		index = layer.get_index() + 1
		_paint_layer(layer, int(spec["source"]), cells if spec == SHALLOW else deep)
	# Não se anda na água.
	var tile := _obstacle_tile(map.obstacles)
	for cell: Vector2i in cells:
		map.obstacles.set_cell(cell, tile[0], tile[1], tile[2])


static func _paint_layer(layer: TileMapLayer, source: int, cells: Dictionary) -> void:
	if cells.is_empty():
		return
	var corners := {}
	for cell: Vector2i in cells:
		for d: Vector2i in [Vector2i.ZERO, Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
			corners[cell + d] = true
	for v: Vector2i in corners:
		var mask := 0
		if cells.has(v + Vector2i(-1, -1)): mask |= 1
		if cells.has(v + Vector2i(0, -1)): mask |= 2
		if cells.has(v + Vector2i(-1, 0)): mask |= 4
		if cells.has(v): mask |= 8
		if mask != 0:
			layer.set_cell(v, source, Vector2i(posmod(v.x, 4), posmod(v.y, 4)) * 4 + PIECES[mask])


static func _obstacle_tile(obstacles: TileMapLayer) -> Array:
	var used := obstacles.get_used_cells()
	if used.is_empty():
		return [0, Vector2i.ZERO, 0]
	return [obstacles.get_cell_source_id(used[0]), obstacles.get_cell_atlas_coords(used[0]), obstacles.get_cell_alternative_tile(used[0])]
