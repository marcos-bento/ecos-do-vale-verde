## Conteúdo da sala de debug (só em builds de depuração), montado por código a partir dos catálogos
## do GameData — o que entrar no jogo aparece aqui sozinho:
## - fileira de cima: Painel de debug, Baú com todos os itens, fogão, baú da casa, caixa de envio,
##   cama, cocho e balcão do Empório (todos funcionam);
## - meio: cada cultura em todos os estágios, com o nome;
## - embaixo: todos os moradores (conversam e recebem presente), os animais, as pedras da Pedreira,
##   o que nasce no mato, a lenha e o mato da fazenda e os objetos da bancada (Pacote T).
class_name DebugRoom
extends Node2D

const MAP_ID := "debug_room"
const OBSTACLE_ATLAS := Vector2i(3, 2)
const NPC_SCENE := preload("res://scenes/npc/npc.tscn")
const ROCKS_SHEET := preload("res://assets/mining/rochas.png")
## [nome, Kind, png, células]. Base esquerda = menor x, maior y.
const STATIONS := [
	["Painel de debug", Interactable.Kind.DEBUG_PANEL, "res://assets/interior/painel_oficina.png", [Vector2i(2, 2)]],
	["Baú de tudo", Interactable.Kind.DEBUG_ITEMS, "res://assets/interior/bau.png", [Vector2i(4, 2)]],
	["Fogão a lenha", Interactable.Kind.STOVE, "res://assets/interior/fogao.png", [Vector2i(6, 2)]],
	["Baú", Interactable.Kind.CHEST, "res://assets/interior/bau.png", [Vector2i(8, 2)]],
	["Caixa de envio", Interactable.Kind.SHIPPING_BIN, "res://assets/buildings/caixa_envio.png", [Vector2i(10, 2)]],
	["Bancada", Interactable.Kind.WORKBENCH, "res://assets/buildings/bancada.png", [Vector2i(12, 2)]],
	["Cama", Interactable.Kind.BED, "res://assets/interior/cama.png", [Vector2i(14, 2), Vector2i(14, 3)]],
	["Cocho", Interactable.Kind.FEEDER, "res://assets/animals/cocho.png", [Vector2i(17, 2)]],
	["Balcão", Interactable.Kind.SHOP, "res://assets/interior/balcao.png", [Vector2i(20, 2), Vector2i(21, 2), Vector2i(22, 2)]],
]
const CROPS_ORIGIN := Vector2i(2, 5)
const CROPS_STEP := 2
const NPCS_ROW := 12
const NPCS_FROM := 2
const ANIMALS_AT := [Vector2i(17, 12), Vector2i(19, 12)]
const ROCKS_FROM := Vector2i(21, 12)
const FORAGE_FROM := Vector2i(17, 10)
## Pacote T: lenha e mato (amostra) e os objetos que se põem no chão.
const DEBRIS_FROM := Vector2i(14, 12)
const PLACEABLES_FROM := Vector2i(2, 10)
const MACHINES_FROM := Vector2i(2, 9)

var map: GameMap


static func attach(target: GameMap) -> DebugRoom:
	if String(target.map_id) != MAP_ID:
		return null
	var room := DebugRoom.new()
	room.name = "DebugRoom"
	room.map = target
	target.add_child(room)
	return room


func _ready() -> void:
	_build_stations()
	_build_crops()
	_build_people_and_things()


## Sprite com a base no fundo da célula de baixo à esquerda (como os móveis do build_interiors).
func _place(texture: Texture2D, bottom_left: Vector2i, parent: Node) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	var tile := Vector2(map.ground.tile_set.tile_size)
	sprite.position = map.ground.map_to_local(bottom_left) + Vector2(-tile.x / 2, tile.y / 2)
	sprite.offset = Vector2(0, -texture.get_height())
	parent.add_child(sprite)
	return sprite


func _label(text: String, cell: Vector2i, offset := Vector2(0, -26)) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 7)
	label.add_theme_constant_override("outline_size", 3)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0))
	label.position = map.cell_to_world(cell) - global_position + offset - Vector2(30, 0)
	label.size = Vector2(60, 10)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.z_index = 30
	add_child(label)
	return label


func _build_stations() -> void:
	for spec: Array in STATIONS:
		var it := Interactable.new()
		it.name = String(spec[0]).replace(" ", "")
		it.kind = spec[1]
		it.display_name = spec[0]
		it.cells.assign(spec[3])
		var cells: Array = spec[3]
		var bottom_left := Vector2i(cells.map(func(c: Vector2i) -> int: return c.x).min(), cells.map(func(c: Vector2i) -> int: return c.y).max())
		var sprite := _place(load(spec[2]) as Texture2D, bottom_left, it)
		if it.kind in [Interactable.Kind.STOVE, Interactable.Kind.SHOP, Interactable.Kind.CHEST, Interactable.Kind.DEBUG_ITEMS, Interactable.Kind.BED, Interactable.Kind.WORKBENCH]:
			sprite.scale = HouseExtras.ART_SCALE
		elif it.kind == Interactable.Kind.FEEDER:
			sprite.hframes = 2
		map.add_interactable(it)
		for cell: Vector2i in cells:
			map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
		_label(spec[0], cells[0], Vector2(0, 8))


## Cada cultura numa coluna: do estágio 0 (em cima) ao maduro (embaixo), com o nome no topo.
func _build_crops() -> void:
	var column := 0
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		var x := CROPS_ORIGIN.x + column * CROPS_STEP
		_label(crop.display_name, Vector2i(x, CROPS_ORIGIN.y), Vector2(0, -22))
		for stage in crop.stage_count:
			var sprite := Sprite2D.new()
			sprite.texture = crop.stages_texture
			sprite.hframes = crop.stage_count
			sprite.frame = stage
			sprite.position = map.cell_to_world(Vector2i(x, CROPS_ORIGIN.y)) - global_position + Vector2(0, stage * 18)
			sprite.set_meta("crop_id", crop_id)
			add_child(sprite)
		column += 1


func _build_people_and_things() -> void:
	var holder := map.get_node_or_null("NPCs")
	var x := NPCS_FROM
	for npc_id: String in GameData.NPCS:
		var npc := NPC_SCENE.instantiate() as Npc
		npc.npc_id = npc_id
		npc.facing = Vector2i.DOWN
		npc.name = "Fixo" + npc_id.capitalize()
		# NpcDirector deixa em paz: aqui eles ficam parados, só para conversar e testar presentes.
		npc.set_meta("fixo", true)
		holder.add_child(npc)
		npc.global_position = map.cell_to_world(Vector2i(x, NPCS_ROW))
		npc.target_cell = Vector2i(x, NPCS_ROW)
		x += 2
	var i := 0
	for kind: String in GameData.ANIMALS:
		var definition := GameData.get_animal(kind)
		var sprite := Sprite2D.new()
		sprite.texture = definition.sheet
		sprite.hframes = 2
		sprite.offset = Vector2(0, -8)
		sprite.position = map.cell_to_world(ANIMALS_AT[i % ANIMALS_AT.size()]) - global_position
		sprite.set_meta("animal", kind)
		add_child(sprite)
		_label(definition.display_name, ANIMALS_AT[i % ANIMALS_AT.size()], Vector2(0, 8))
		map.obstacles.set_cell(ANIMALS_AT[i % ANIMALS_AT.size()], 0, OBSTACLE_ATLAS)
		i += 1
	i = 0
	for kind: String in GameData.ROCKS:
		var cell := ROCKS_FROM + Vector2i(i, 0)
		var rock := Sprite2D.new()
		rock.texture = ROCKS_SHEET
		rock.scale = Vector2(0.5, 0.5)
		rock.hframes = 4
		rock.frame = int(GameData.ROCKS[kind]["frame"])
		rock.position = map.cell_to_world(cell) - global_position + Vector2(0, -4)
		rock.set_meta("rock", kind)
		add_child(rock)
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
		i += 1
	i = 0
	for item_id in GameData.journal_items("foraged"):
		var cell := FORAGE_FROM + Vector2i(i, 0)
		var icon := Sprite2D.new()
		icon.texture = GameData.get_item(item_id).icon
		icon.scale = Vector2(0.6, 0.6)
		icon.position = map.cell_to_world(cell) - global_position
		icon.set_meta("forage", item_id)
		add_child(icon)
		i += 1
	i = 0
	for kind: String in GameData.DEBRIS:
		var cell := DEBRIS_FROM + Vector2i(i, 0)
		var piece := Sprite2D.new()
		piece.texture = DebrisLayer.SHEET
		piece.hframes = 3
		piece.frame = int(GameData.DEBRIS[kind]["frame"])
		piece.position = map.cell_to_world(cell) - global_position + Vector2(0, -2)
		piece.set_meta("debris", kind)
		add_child(piece)
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
		i += 1
	i = 0
	for item_id: String in GameData.PLACEABLES:
		var cell := PLACEABLES_FROM + Vector2i(i * 2, 0)
		if not map.is_inside(cell):
			break
		var thing := _place(GameData.PLACED_TEXTURES[item_id], cell, self)
		if item_id == "wooden_chest":
			thing.scale = Vector2(0.5, 0.5)
		thing.set_meta("placeable", item_id)
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
		i += 1
	# Pacote U: as máquinas da mina (amostra; funcionam só na mina).
	i = 0
	for kind: String in GameData.MACHINES:
		var cell := MACHINES_FROM + Vector2i(i * 2, 0)
		var sheet: Texture2D = FactoryLayer.SHEETS[kind]
		var machine := Sprite2D.new()
		machine.texture = sheet
		machine.hframes = int(FactoryLayer.FRAMES[kind])
		machine.position = map.cell_to_world(cell) - global_position + Vector2(0, 16 - sheet.get_height() / 2.0)
		machine.set_meta("machine", kind)
		add_child(machine)
		map.obstacles.set_cell(cell, 0, OBSTACLE_ATLAS)
		i += 1
	_label("Máquinas da mina", MACHINES_FROM + Vector2i(5, 0), Vector2(0, 8))
	_label("Lenha e mato", DEBRIS_FROM + Vector2i(1, 0), Vector2(0, 8))
	_label("Bancada: objetos", PLACEABLES_FROM + Vector2i(6, 0), Vector2(0, 8))
	_label("Moradores", Vector2i(NPCS_FROM + 3, NPCS_ROW), Vector2(0, -40))
	_label("Mato", FORAGE_FROM + Vector2i(3, 0), Vector2(0, -20))
	_label("Pedras", ROCKS_FROM + Vector2i(1, 0), Vector2(0, 8))
