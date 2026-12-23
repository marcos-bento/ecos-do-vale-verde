## Estufa por dentro (C2): sala de vidro com canteiros. Planta-se qualquer semente em qualquer estação
## e nada morre na virada; a chuva de fora não rega (a rega é sempre manual aqui dentro).
## A sala é montada em código (piso, paredes, colisão, canteiros, porta e entrada), sem tileset novo:
## usa o tileset dos interiores para o piso e o da fazenda para a terra arada.
class_name GreenhouseMap
extends GameMap

const SIZE := Vector2i(12, 9)
## Canteiros: onde a enxada ara.
const BEDS := Rect2i(2, 2, 8, 4)
const DOOR_CELL := Vector2i(6, 8)
const ENTRY_CELL := Vector2i(6, 7)
const INTERIOR_TILESET := preload("res://assets/tilesets/interior_tileset.tres")
const FARM_TILESET := preload("res://assets/tilesets/farm_tileset.tres")
const FLOOR := Vector2i(1, 0)
const BED_FLOOR := Vector2i(3, 0)
const WALL := Vector2i(1, 1)
const DOORMAT := Vector2i(3, 1)
const COLLIDER := Vector2i(3, 2)
## Fundo pintado da estufa (arte 2× do Codex, a 0,5 a partir da origem): estrutura de madeira, vidro
## verde, piso de pedra e o canteiro contínuo alinhado a BEDS. O piso do tileset fica só como mapa
## lógico (invisível); terra arada e plantas continuam por cima (SoilVisual e CropsVisual).
## Interior modular do Codex (22/12): fundo "_neutro" com os vidros transparentes (a vista da estação
## vem do WindowView, o sol e o luar do InteriorLights), o reflexo dos vidros por cima do fundo e as peças
## com a sombra no PNG (8 px de cada lado, 10 embaixo; canto da parte útil, em px 2×).
const BACKDROP := preload("res://assets/interior/fundo_estufa_neutro.png")
const ART := "res://assets/interior/estufa/"
const MARGIN := 8.0
## Penduradas na parede ou em suporte (sem colisão, atrás de tudo): [png, canto útil].
const WALL_PIECES := [["prateleira_flores", Vector2(66, 6)], ["cesto_pendente", Vector2(243, 3)],
	["prateleira_flores", Vector2(618, 6)], ["cesto_pendente", Vector2(582, 3)],
	["girassois", Vector2(14, 332)], ["manjericao", Vector2(710, 324)], ["manjericao", Vector2(14, 117)], ["girassois", Vector2(706, 109)]]
## Suportes dos vasos laterais (canto do PNG inteiro), por baixo dos vasos.
const VASE_STANDS: Array[Vector2] = [Vector2(9, 386), Vector2(701, 367), Vector2(5, 160), Vector2(701, 163)]
## No chão, na faixa de baixo (já bloqueada pela borda): ordenam com o jogador e as plantas.
const FLOOR_PIECES := [["bancada_plantio", Vector2(118, 434)], ["bancada_mudas", Vector2(528, 444)],
	["sacos_adubo", Vector2(42, 481)], ["caixa_ferramentas", Vector2(269, 493)]]
## Três lampiões independentes: canto útil, halo recortado na parede (canto em px 2× do fundo) e fase.
const LAMPS := [[Vector2(368, 13), "halo_lampiao_estufa_central", Vector2(275, 0), 0],
	[Vector2(18, 202), "halo_lampiao_estufa_esquerdo", Vector2(0, 151), 5],
	[Vector2(718, 202), "halo_lampiao_estufa_direito", Vector2(625, 151), 10]]

var farming_controller: FarmingController


func _init() -> void:
	map_id = &"greenhouse"
	display_name = "Estufa"
	var ground_layer := TileMapLayer.new()
	ground_layer.name = "Ground"
	ground_layer.tile_set = INTERIOR_TILESET
	add_child(ground_layer)
	var obstacle_layer := TileMapLayer.new()
	obstacle_layer.name = "Obstacles"
	obstacle_layer.tile_set = INTERIOR_TILESET
	obstacle_layer.visible = false
	add_child(obstacle_layer)
	for x in SIZE.x:
		for y in SIZE.y:
			var cell := Vector2i(x, y)
			var border := x == 0 or y == 0 or x == SIZE.x - 1 or y == SIZE.y - 1
			var tile := WALL if y == 0 else (BED_FLOOR if BEDS.has_point(cell) else FLOOR)
			if cell == DOOR_CELL:
				tile = DOORMAT
			ground_layer.set_cell(cell, 0, tile)
			if border:
				obstacle_layer.set_cell(cell, 0, COLLIDER)
	ground_layer.visible = false
	var art := Sprite2D.new()
	art.name = "FundoEstufa"
	art.texture = BACKDROP
	art.centered = false
	art.scale = Vector2(0.5, 0.5)
	add_child(art)
	var glare := Sprite2D.new()
	glare.name = "ReflexoVidros"
	glare.texture = load(ART + "reflexo_vidros.png")
	glare.centered = false
	art.add_child(glare)
	var wall := Node2D.new()
	wall.name = "Parede"
	add_child(wall)
	for corner: Vector2 in VASE_STANDS:
		var stand := _piece("suporte_vaso", corner + Vector2(MARGIN, 0))
		wall.add_child(stand)
	for spec: Array in WALL_PIECES:
		wall.add_child(_piece(String(spec[0]), spec[1]))
	for spec: Array in LAMPS:
		var lamp := _piece("lampiao_estufa_apagado", spec[0])
		lamp.set_meta("luz_modular", {"kind": "lampiao_estufa", "phase": int(spec[3]), "halo": "estufa/" + String(spec[1]),
			"halo_at": Vector2(spec[2]) - (Vector2(spec[0]) - Vector2(MARGIN, 0))})
		wall.add_child(lamp)
	var props := Node2D.new()
	props.name = "Props"
	add_child(props)
	for spec: Array in FLOOR_PIECES:
		props.add_child(_piece(String(spec[0]), spec[1]))
	var soil_layer := TileMapLayer.new()
	soil_layer.name = "SoilVisual"
	soil_layer.tile_set = FARM_TILESET
	soil_layer.collision_enabled = false
	add_child(soil_layer)
	var crops := Node2D.new()
	crops.name = "CropsVisual"
	add_child(crops)
	var entries := Node2D.new()
	entries.name = "Entries"
	add_child(entries)
	var entry := Marker2D.new()
	entry.name = "porta"
	entry.position = Vector2(ENTRY_CELL) * 32.0 + Vector2(16, 16)
	entries.add_child(entry)
	var holder := Node2D.new()
	holder.name = "Interactables"
	add_child(holder)
	var door := Interactable.new()
	door.name = "Porta"
	door.kind = Interactable.Kind.DOOR
	door.display_name = "Porta"
	door.cells.assign([DOOR_CELL])
	door.target_map = "farm"
	door.target_entry = "porta_estufa"
	door.position = Vector2(DOOR_CELL) * 32.0 + Vector2(16, 16)
	holder.add_child(door)
	farming_controller = FarmingController.new()
	farming_controller.name = "FarmingController"
	add_child(farming_controller)


## Peça da estufa com o nó na base da parte útil e o desenho a partir do canto do PNG (com a margem).
static func _piece(file: String, corner: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.name = file
	sprite.texture = load(ART + file + ".png")
	sprite.centered = false
	sprite.scale = Vector2(0.5, 0.5)
	var useful_h := sprite.texture.get_height() - 10.0
	sprite.position = (corner + Vector2(0, useful_h)) * 0.5
	sprite.offset = Vector2(-MARGIN, -useful_h)
	return sprite


func is_plantable(cell: Vector2i) -> bool:
	return BEDS.has_point(cell)


func get_farming() -> FarmingController:
	return farming_controller
