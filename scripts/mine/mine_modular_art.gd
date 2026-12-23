## Mina Velha modular (Codex, 23/12): o andar procedural desenhado com as peças 2x de assets/mine/modular/.
## Só desenho. As camadas de lógica (Ground, Rocha, Relevo, Obstacles) continuam com as mesmas células,
## colisões, escavação, minério, jazidas e save; ficam invisíveis enquanto esta arte está montada.
##
## - Piso: piso_2x inteiro sob o andar; sombras_2x nas células abertas (bits dos vizinhos sólidos).
## - Rocha: recorte de rocha_continua_2x (rocha_dura_2x na borda indestrutível) em cada célula sólida,
##   com a face de faces_2x pelos bits dos vizinhos abertos (norte 1, leste 2, sul 4, oeste 8; fora da
##   grade conta como sólido) e o bloco de variante pela coluna (x % 4). A cor da faixa de andares é a
##   mesma de antes (modulate da camada Rocha).
## - Veios e jazidas: veios_jazidas_2x nas mesmas coordenadas do atlas antigo (veio sobre a rocha, jazida
##   sobre o piso). Rachaduras e efeitos de quebra continuam por cima.
## - Cristais (jade, ametista, gelo): enfeite fixo em rocha comum com a face de baixo exposta, sorteado
##   pelo andar; somem com a rocha. Brilho animado por cima, com fase por célula. A escuridão da mina
##   (MineLighting) cobre tudo isso como antes: nada aparece onde o jogador não enxerga.
## - Lago (andar 15+): água, ondulações e margem nas medidas 4×3 ou 3×3, com meia célula de margem. A água
##   antiga (Agua/AguaFunda) fica só com os dados de pesca.
class_name MineModularArt
extends Node2D

const DIR := "res://assets/mine/modular/"
const CELL := 32.0
const PIECE := 64.0
const FPS := 10.0
const CRYSTALS := ["jade", "ametista", "gelo"]
## Uma em cada CRYSTAL_ODDS rochas comuns com a face de baixo à vista ganha cristal.
const CRYSTAL_ODDS := 23
const CRYSTAL_SHIFT := Vector2(-8, -14)

var map: MineMap
var floor_art: Node2D
var rock_art: Node2D
var crystal_art: Node2D
var lake_art: Node2D
var lake_ripples: Sprite2D
var _tex := {}
var _time := 0.0
var _frame := -1


static func attach(mine: MineMap) -> MineModularArt:
	for file in ["piso_2x", "rocha_continua_2x", "rocha_dura_2x", "faces_2x", "sombras_2x", "veios_jazidas_2x"]:
		if not ResourceLoader.exists(DIR + file + ".png"):
			return null
	var art := MineModularArt.new()
	art.name = "MinaModular"
	art.map = mine
	mine.add_child(art)
	art.build()
	return art


func _t(file: String) -> Texture2D:
	if not _tex.has(file):
		_tex[file] = load(DIR + file + ".png") if ResourceLoader.exists(DIR + file + ".png") else null
	return _tex[file]


## Monta as três passadas (piso, rocha, cristais) e o lago. O mapa da mina ordena por y: cada passada
## fica em y = 0, como as camadas que ela substitui, e vai logo depois delas na árvore.
func build() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	floor_art = _pass("PisoModular", _draw_floor, map.ground)
	floor_art.z_index = map.ground.z_index
	rock_art = _pass("RochaModular", _draw_rock, map.rock_layer)
	rock_art.modulate = map.rock_layer.modulate
	crystal_art = _pass("CristaisModulares", _draw_crystals, map.rock_layer)
	map.move_child(crystal_art, rock_art.get_index() + 1)
	_build_lake()
	for layer: CanvasItem in [map.ground, map.rock_layer, map.relief]:
		layer.visible = false
	refresh()


func _pass(pass_name: String, painter: Callable, after: Node) -> Node2D:
	var node := Node2D.new()
	node.name = pass_name
	node.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	node.draw.connect(painter)
	map.add_child(node)
	map.move_child(node, after.get_index() + 1)
	return node


## Redesenha depois de cavar, de restaurar o andar ou de carregar.
func refresh() -> void:
	for node: CanvasItem in [floor_art, rock_art, crystal_art]:
		if is_instance_valid(node):
			node.queue_redraw()


func _origin(cell: Vector2i) -> Vector2:
	return map.ground.position + Vector2(cell) * CELL


func _solid(cell: Vector2i) -> bool:
	if not Rect2i(Vector2i.ZERO, map.layout.size).has_point(cell):
		return true
	return map.is_rock(cell)


func _open_bits(cell: Vector2i) -> int:
	var bits := 0
	for i in 4:
		if not _solid(cell + [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT][i]):
			bits |= 1 << i
	return bits


func _piece(texture: Texture2D, src_cell: Vector2i, at: Vector2, target: CanvasItem) -> void:
	target.draw_texture_rect_region(texture, Rect2(at, Vector2(CELL, CELL)), Rect2(Vector2(src_cell) * PIECE, Vector2(PIECE, PIECE)))


func _draw_floor() -> void:
	var size := Vector2(map.layout.size) * CELL
	floor_art.draw_texture_rect(_t("piso_2x"), Rect2(map.ground.position, size), false)
	var shadows := _t("sombras_2x")
	var ores := _t("veios_jazidas_2x")
	for y in map.layout.size.y:
		for x in map.layout.size.x:
			var cell := Vector2i(x, y)
			if map.is_rock(cell):
				continue
			# Jazida (sobre o piso), nas coordenadas do atlas antigo.
			if map.layout.deposits.has(cell):
				var frame := int(GameData.MINE_DEPOSITS[map.layout.deposits[cell]]["frame"])
				_piece(ores, Vector2i(frame, MineMap.DEPOSIT_ROW), _origin(cell), floor_art)
			var solid := 0
			for i in 4:
				if _solid(cell + [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT][i]):
					solid |= 1 << i
			if solid != 0:
				_piece(shadows, Vector2i(solid % 4, solid / 4), _origin(cell), floor_art)


func _draw_rock() -> void:
	var soft := _t("rocha_continua_2x")
	var hard := _t("rocha_dura_2x")
	var faces := _t("faces_2x")
	var ores := _t("veios_jazidas_2x")
	for y in map.layout.size.y:
		for x in map.layout.size.x:
			var cell := Vector2i(x, y)
			if not map.is_rock(cell):
				continue
			var at := _origin(cell)
			_piece(hard if map.layout.bedrock.has(cell) else soft, cell, at, rock_art)
			var open := _open_bits(cell)
			if open != 0:
				_piece(faces, Vector2i(open % 4, open / 4 + 4 * posmod(x, 4)), at, rock_art)
			# Veio do minério sobre a rocha (mesmas coordenadas que a camada Rocha usaria).
			if map.layout.ore_at(cell) != "" and map.rock_layer.get_cell_source_id(cell) != -1:
				_piece(ores, map.rock_layer.get_cell_atlas_coords(cell), at, rock_art)


## Cristal fixo pelo andar: rocha comum (sem minério), não da borda, com a face de baixo à vista.
func crystal_at(cell: Vector2i) -> String:
	if not map.layout.rock.has(cell) or map.layout.bedrock.has(cell) or map.layout.ore_at(cell) != "":
		return ""
	if not map.is_rock(cell) or _solid(cell + Vector2i.DOWN) or cell == map.layout.ladder:
		return ""
	var roll := posmod(hash([GameState.weather_seed, map.floor_number, cell, "cristal"]), CRYSTAL_ODDS * CRYSTALS.size())
	if roll >= CRYSTALS.size():
		return ""
	var kind: String = CRYSTALS[roll]
	return kind if _t("cristal_%s_2x" % kind) != null else ""


func _draw_crystals() -> void:
	for y in map.layout.size.y:
		for x in map.layout.size.x:
			var cell := Vector2i(x, y)
			var kind := crystal_at(cell)
			if kind == "":
				continue
			var at := _origin(cell) + CRYSTAL_SHIFT
			crystal_art.draw_texture_rect(_t("cristal_%s_2x" % kind), Rect2(at, Vector2(48, 48)), false)
			var glow := _t("cristal_%s_brilho_anim_2x" % kind)
			if glow != null:
				var frame := posmod(_frame + hash(cell), 16)
				crystal_art.draw_texture_rect_region(glow, Rect2(at, Vector2(48, 48)),
					Rect2(Vector2(frame % 4, frame / 4) * 96.0, Vector2(96, 96)))


## Lago subterrâneo (4×3 ou 3×3): água, ondulações (4×4 quadros) e margem, meia célula para fora.
func _build_lake() -> void:
	var cells: Dictionary = map.layout.lake
	if cells.is_empty():
		return
	var low := Vector2i(1 << 20, 1 << 20)
	var high := Vector2i(-1, -1)
	for cell: Vector2i in cells:
		low = Vector2i(mini(low.x, cell.x), mini(low.y, cell.y))
		high = Vector2i(maxi(high.x, cell.x), maxi(high.y, cell.y))
	var lake_size := high - low + Vector2i.ONE
	var prefix := "lago_%dx%d" % [lake_size.x, lake_size.y]
	for part in ["_agua_2x", "_ondulacoes_anim_2x", "_margem_2x"]:
		if _t(prefix + part) == null:
			return
	# Contêiner em y = 0: as peças não entram na ordem por altura (ficariam por cima da rocha).
	lake_art = Node2D.new()
	lake_art.name = "LagoModular"
	map.add_child(lake_art)
	map.move_child(lake_art, floor_art.get_index() + 1)
	var corner := _origin(low) - Vector2(CELL, CELL) / 2.0
	for part in ["_agua_2x", "_ondulacoes_anim_2x", "_margem_2x"]:
		var sprite := Sprite2D.new()
		sprite.name = (prefix + part).to_pascal_case()
		sprite.texture = _t(prefix + part)
		sprite.centered = false
		sprite.scale = Vector2(0.5, 0.5)
		sprite.position = corner
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		if part == "_ondulacoes_anim_2x":
			sprite.hframes = 4
			sprite.vframes = 4
			lake_ripples = sprite
		lake_art.add_child(sprite)
	lake_art.z_index = floor_art.z_index
	for old_name in ["Agua", "AguaFunda"]:
		var old := map.get_node_or_null(old_name) as CanvasItem
		if old != null:
			old.visible = false


func _process(delta: float) -> void:
	_time += delta
	var frame := int(_time * FPS) % 16
	if frame == _frame:
		return
	_frame = frame
	if is_instance_valid(lake_ripples):
		lake_ripples.frame = frame
	if is_instance_valid(crystal_art):
		crystal_art.queue_redraw()
