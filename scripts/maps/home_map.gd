## Casa de morador por dentro (E1): sala montada em código a partir de GameData.HOMES (tamanho,
## móveis com as células que bloqueiam, porta e entrada). Usa o piso e a parede do tileset dos
## interiores e os móveis de assets/interior/. Os moradores entram e saem pela agenda (NpcDirector).
class_name HomeMap
extends GameMap

const INTERIOR_TILESET := preload("res://assets/tilesets/interior_tileset.tres")
const FLOOR := Vector2i(0, 0)
const WALL := Vector2i(0, 1)
const WINDOW := Vector2i(1, 1)
const DOORMAT := Vector2i(3, 1)
const COLLIDER := Vector2i(3, 2)
## Fundo pintado de cada casa (arte 2× do Codex, desenhada a 0,5 a partir da origem). Com fundo, o
## piso e a parede do tileset ficam só como mapa lógico (invisíveis).
## Casas v3 (27/11) têm cômodos com paredes finas: o spec traz "walls" (retângulos de colisão em
## pixels do jogo, exatos como na arte), "floors" e "passages" (onde se pisa). Os móveis continuam
## bloqueando células; as paredes finas bloqueiam com física para o jogador e, para os moradores
## (que andam de célula em célula), viram células bloqueadas pelo critério de _walkable_cell.
const BACKDROP_WALL_ROWS := 2
## Distância mínima (px) do centro de uma célula até uma parede para um morador poder parar ali.
const WALL_CLEARANCE := 16.0
## Móveis desenhados com o dobro de detalhe: na escala do jogo ficam com metade do tamanho, na
## proporção do morador (cama um pouco maior que a pessoa, estante pouco acima da cabeça).
const FURNITURE_SCALE := 0.5


## Cria a casa pelo id ("casa_tiao", "casa_cida"); a cena .tscn só diz qual.
@export var home_id := ""


func _enter_tree() -> void:
	if get_node_or_null("Ground") != null or home_id == "":
		return
	var spec: Dictionary = GameData.HOMES[home_id]
	map_id = StringName(home_id)
	display_name = String(spec["name"])
	var size: Vector2i = spec["size"]
	var door_cell: Vector2i = spec["door"]
	var ground_layer := TileMapLayer.new()
	ground_layer.name = "Ground"
	ground_layer.tile_set = INTERIOR_TILESET
	add_child(ground_layer)
	var backdrop: Texture2D = load(String(spec["backdrop"])) if spec.has("backdrop") else null
	var rooms := spec.has("walls")
	if backdrop != null:
		ground_layer.visible = false
		var art := Sprite2D.new()
		art.name = "FundoCasa"
		art.texture = backdrop
		art.centered = false
		art.scale = Vector2(0.5, 0.5)
		add_child(art)
		if not rooms:
			var mat := TileMapLayer.new()
			mat.name = "Tapete"
			mat.tile_set = INTERIOR_TILESET
			mat.set_cell(door_cell, 0, DOORMAT)
			add_child(mat)
	var obstacle_layer := TileMapLayer.new()
	obstacle_layer.name = "Obstacles"
	obstacle_layer.tile_set = INTERIOR_TILESET
	obstacle_layer.visible = false
	add_child(obstacle_layer)
	for x in size.x:
		for y in size.y:
			var cell := Vector2i(x, y)
			var tile := FLOOR
			if y == 0:
				tile = WINDOW if x % 3 == 1 else WALL
			if cell == door_cell:
				tile = DOORMAT
			ground_layer.set_cell(cell, 0, tile)
			if rooms:
				continue
			var wall_rows := BACKDROP_WALL_ROWS if backdrop != null else 1
			if x == 0 or y < wall_rows or x == size.x - 1 or y == size.y - 1:
				obstacle_layer.set_cell(cell, 0, COLLIDER)
	if rooms:
		_build_rooms(spec, size)
	# Tapetes: no chão, por baixo de móveis e pessoas, sem colisão (vêm logo depois do fundo).
	var rugs := Node2D.new()
	rugs.name = "Tapetes"
	add_child(rugs)
	var props := Node2D.new()
	props.name = "Props"
	add_child(props)
	for piece: Array in spec["furniture"]:
		# [png, célula de base esquerda, largura em células, células bloqueadas, {opções}]
		# Opções: "floor" (tapete: vai para o chão, sem bloquear), "flip" (espelhado), "dx" e "dy" (desloca N px),
		# "sort_dy" (desce só a base da ordenação: peça em cima de outro móvel), "luz" e "phase" (luz modular
		# do InteriorLights). "shadow_px" na casa: o PNG tem tantos px de sombra abaixo da base.
		var texture: Texture2D = load("res://assets/interior/%s.png" % piece[0])
		var base: Vector2i = piece[1]
		var width: int = piece[2]
		var options: Dictionary = piece[4] if piece.size() > 4 else {}
		var sprite := Sprite2D.new()
		sprite.name = String(piece[0]).get_file().to_pascal_case()
		sprite.texture = texture
		sprite.centered = false
		sprite.position = Vector2(base.x * 32 + width * 16 + float(options.get("dx", 0)), (base.y + 1) * 32 + float(options.get("dy", 0)))
		var shadow := float(spec.get("shadow_px", 0))
		sprite.offset = Vector2(-texture.get_width() / 2.0, shadow - texture.get_height())
		var sort_dy := float(options.get("sort_dy", 0))
		sprite.position.y += sort_dy
		sprite.offset.y -= sort_dy / FURNITURE_SCALE
		if options.has("luz"):
			sprite.set_meta("luz_modular", {"kind": String(options["luz"]), "phase": int(options.get("phase", 0))})
		sprite.scale = Vector2(FURNITURE_SCALE, FURNITURE_SCALE)
		sprite.flip_h = bool(options.get("flip", false))
		if options.get("floor", false):
			rugs.add_child(sprite)
			continue
		props.add_child(sprite)
		for cell: Vector2i in piece[3]:
			obstacle_layer.set_cell(cell, 0, COLLIDER)
	var entries := Node2D.new()
	entries.name = "Entries"
	add_child(entries)
	var entry := Marker2D.new()
	entry.name = "porta"
	entry.position = Vector2(spec["entry"]) * 32.0 + Vector2(16, 16)
	entries.add_child(entry)
	var holder := Node2D.new()
	holder.name = "Interactables"
	add_child(holder)
	var door := Interactable.new()
	door.name = "Porta"
	door.kind = Interactable.Kind.DOOR
	door.display_name = "Porta"
	var door_cells: Array[Vector2i] = []
	door_cells.assign(spec.get("door_cells", [door_cell]))
	# Casas v3: a parede da frente é fina e o jogador consegue pisar na linha da soleira. Parado ali
	# e olhando para baixo, o alvo cai uma linha abaixo: essa linha também abre a porta (sem isso
	# ficava preso dentro da casa; relato do Marcos, 28/11).
	if spec.has("walls"):
		for cell: Vector2i in door_cells.duplicate():
			door_cells.append(cell + Vector2i.DOWN)
	door.cells.assign(door_cells)
	door.target_map = "village"
	door.target_entry = String(spec["village_entry"])
	door.position = Vector2(door_cell) * 32.0 + Vector2(16, 16)
	holder.add_child(door)


## Células onde não se pisa (paredes finas, cantos encostados nelas, fora dos cômodos).
var _wall_cells: Dictionary = {}


func is_blocked(cell: Vector2i) -> bool:
	return super(cell) or _wall_cells.has(cell)


## Paredes da casa com cômodos: um corpo estático com um retângulo por trecho de parede (exato como
## a arte) e as células bloqueadas para a agenda dos moradores.
func _build_rooms(spec: Dictionary, size: Vector2i) -> void:
	var body := StaticBody2D.new()
	body.name = "Paredes"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	for rect: Rect2 in spec["walls"]:
		var shape := CollisionShape2D.new()
		var box := RectangleShape2D.new()
		box.size = rect.size
		shape.shape = box
		shape.position = rect.get_center()
		body.add_child(shape)
	for x in size.x:
		for y in size.y:
			var cell := Vector2i(x, y)
			if not walkable_cell(spec, cell):
				_wall_cells[cell] = true


## Um morador pode parar na célula se o centro dela cai num vão de porta, ou dentro de um cômodo
## (com folga de 4 px) e longe o bastante de qualquer parede.
static func walkable_cell(spec: Dictionary, cell: Vector2i) -> bool:
	var center := Vector2(cell) * 32.0 + Vector2(16, 16)
	for rect: Rect2 in spec["passages"]:
		if rect.has_point(center):
			return true
	var on_floor := false
	for rect: Rect2 in spec["floors"]:
		on_floor = on_floor or rect.grow(-4.0).has_point(center)
	if not on_floor:
		return false
	for rect: Rect2 in spec["walls"]:
		var nearest := center.clamp(rect.position, rect.end)
		if nearest.distance_to(center) < WALL_CLEARANCE:
			return false
	return true
