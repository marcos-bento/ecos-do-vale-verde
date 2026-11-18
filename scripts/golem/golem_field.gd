## A lavoura da fazenda vista pelo Golem (Pacote V): onde dá para arar, mesmo com o jogador longe
## da fazenda (o mapa não está carregado). Lê o farm.tscn uma vez (tiles "plantable" do Ground,
## Obstacles e o Caminho) e guarda; a lavoura ampliada (melhoria "field") vale a partir do nível 2,
## como em FarmMap.is_plantable.
class_name GolemField
extends RefCounted

const FARM_SCENE := "res://scenes/maps/farm.tscn"

## Vector2i -> true: terra de cultivo de sempre. _expansion: a área ampliada (sem caminho nem água).
static var _base: Dictionary = {}
static var _expansion: Dictionary = {}
static var _loaded := false


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var farm := (load(FARM_SCENE) as PackedScene).instantiate()
	var ground := farm.get_node("Ground") as TileMapLayer
	var obstacles := farm.get_node("Obstacles") as TileMapLayer
	var blocked := func(cell: Vector2i) -> bool:
		if obstacles.get_cell_source_id(cell) != -1:
			return true
		for layer_name in ["Caminho", "Agua", "AguaFunda"]:
			var layer := farm.get_node_or_null(layer_name) as TileMapLayer
			if layer != null and layer.get_cell_source_id(cell) != -1:
				return true
		return false
	var used := ground.get_used_rect()
	for x in range(used.position.x, used.end.x):
		for y in range(used.position.y, used.end.y):
			var cell := Vector2i(x, y)
			if ground.get_cell_source_id(cell) == -1:
				continue
			var data := ground.get_cell_tile_data(cell)
			if data != null and bool(data.get_custom_data("plantable")) and obstacles.get_cell_source_id(cell) == -1:
				_base[cell] = true
			elif GameData.FIELD_EXPANSION.has_point(cell) and not blocked.call(cell):
				_expansion[cell] = true
	farm.free()


## Dá para arar aqui hoje (sem contar objeto posto, que o golem confere à parte)?
static func is_plantable(cell: Vector2i) -> bool:
	_load()
	if _base.has(cell):
		return true
	return GameState.upgrade_level("field") >= 2 and _expansion.has(cell)


## Toda a terra de cultivo de hoje (para o mapa do editor).
static func plantable_cells() -> Array[Vector2i]:
	_load()
	var out: Array[Vector2i] = []
	out.assign(_base.keys())
	if GameState.upgrade_level("field") >= 2:
		out.append_array(_expansion.keys())
	return out


## Retângulo da lavoura de sempre: a área padrão de um bloco "Na área" novo.
static func main_field() -> Rect2i:
	_load()
	if _base.is_empty():
		return Rect2i(0, 0, 1, 1)
	var lo := Vector2i(1 << 20, 1 << 20)
	var hi := -lo
	for cell: Vector2i in _base:
		lo = lo.min(cell)
		hi = hi.max(cell)
	return Rect2i(lo, hi - lo + Vector2i.ONE)
