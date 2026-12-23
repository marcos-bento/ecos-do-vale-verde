## Galinheiro e curral por dentro (Pacote Abrigos, 19/12, arte do Codex de 18/12). Sala montada em
## código como a estufa: o fundo pintado (1024×704 a 0,5 = 16×11 células), os móveis por cima, a
## colisão nas paredes e nas bases dos móveis, a porta ao sul e os bichos do abrigo andando no chão.
## Os bichos ficam aqui quando não estão no pasto (noite, chuva, inverno); o cocho de dentro alimenta
## só os bichos deste abrigo (feno primeiro, depois ração). Ovos, leite e lã: o balão em cima do bicho.
class_name ShelterMap
extends GameMap

const SIZE := Vector2i(16, 11)
const INTERIOR_TILESET := preload("res://assets/tilesets/interior_tileset.tres")
const FLOOR := Vector2i(1, 0)
const COLLIDER := Vector2i(3, 2)
const ART := "res://assets/interior/"
## Por abrigo: fundo, móveis [png, canto em px da textura 2x], células bloqueadas, cocho (células do
## Usar), chão dos bichos, porta e entrada.
## Interiores modulares do Codex (22/12): fundo "_neutro" (sol e luar pelas frestas em camadas do
## InteriorLights) e peças com a sombra no PNG, MARGIN px de cada lado e 10 embaixo. O canto da tabela é
## o da parte útil; o desenho começa MARGIN px à esquerda e a base de ordenação é a da parte útil.
const LAYOUTS := {
	"galinheiro": {
		"name": "Galinheiro",
		"backdrop": "fundo_galinheiro_neutro.png",
		# Sacos de milho e fardo de palha (novos) atrás da área dos bichos, na linha de cima.
		"props": [["galinheiro/ninhos_galinheiro.png", Vector2(372, 116), 1, 0.0, "ninhos_galinheiro"],
			["galinheiro/poleiro_galinheiro.png", Vector2(724, 150)],
			["galinheiro/sacos_milho.png", Vector2(75, 159)], ["galinheiro/fardo_palha.png", Vector2(206, 170)],
			["galinheiro/comedouro_galinheiro.png", Vector2(176, 359)], ["galinheiro/bebedouro_galinheiro_anim.png", Vector2(718, 398), 8, 6.0]],
		"blocked": [Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3), Vector2i(9, 3), Vector2i(11, 3), Vector2i(12, 3), Vector2i(13, 3),
			Vector2i(14, 3), Vector2i(11, 6), Vector2i(12, 6), Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3)],
		"trough": [Vector2i(3, 6), Vector2i(4, 6)],
		"floor": Rect2i(1, 4, 14, 6),
		"door": [Vector2i(7, 10), Vector2i(8, 10)],
		"entry": Vector2i(7, 9),
		"exit_entry": "porta_galinheiro",
	},
	"curral": {
		"name": "Curral",
		"backdrop": "fundo_curral_neutro.png",
		"props": [["curral/baia_feno_curral.png", Vector2(74, 136)], ["curral/baia_vazia_curral.png", Vector2(710, 136)],
			["curral/cocho_feno_curral.png", Vector2(140, 376), 1, 0.0, "CochoEsquerdo"],
			["curral/cocho_vazio_curral.png", Vector2(662, 406), 1, 0.0, "CochoDireito"],
			["curral/monte_feno_curral.png", Vector2(80, 474)], ["curral/balde_leite_curral.png", Vector2(354, 274)],
			["curral/tosquiador_curral.png", Vector2(514, 61)]],
		"blocked": [Vector2i(1, 3), Vector2i(2, 3), Vector2i(3, 3), Vector2i(4, 3), Vector2i(1, 4), Vector2i(4, 4),
			Vector2i(11, 3), Vector2i(12, 3), Vector2i(13, 3), Vector2i(14, 3), Vector2i(11, 4), Vector2i(14, 4),
			Vector2i(5, 6), Vector2i(10, 6), Vector2i(11, 6), Vector2i(12, 6), Vector2i(13, 6), Vector2i(1, 8), Vector2i(2, 8), Vector2i(5, 4)],
		"trough": [Vector2i(2, 6), Vector2i(3, 6), Vector2i(4, 6)],
		"floor": Rect2i(1, 4, 14, 6),
		"door": [Vector2i(7, 10), Vector2i(8, 10)],
		"entry": Vector2i(7, 9),
		"exit_entry": "porta_curral",
	},
}
const COCHO_FULL := preload("res://assets/interior/curral/cocho_feno_curral.png")
const COCHO_EMPTY := preload("res://assets/interior/curral/cocho_vazio_curral.png")
const MARGIN := 8.0
const SHADOW_BELOW := 10.0
## Ovos nos ninhos (Codex, 22/12): 4 colunas (um por ninho) × 2 linhas (egg, egg_large), quadros 64×64;
## canto de cada ninho em px do PNG dos ninhos (com a margem da sombra).
const NEST_EGGS := "res://assets/interior/galinheiro/ovos_ninhos_galinheiro_2x.png"
const NEST_SPOTS: Array[Vector2] = [Vector2(24, 21), Vector2(85, 21), Vector2(147, 21), Vector2(209, 21)]

## Qual abrigo esta cena é ("galinheiro" ou "curral"); a sala se monta ao entrar na árvore.
@export var shelter := ""
var shelter_id := ""
var animals: AnimalController
var _animated: Array[Sprite2D] = []
var _nest_eggs: Array[Sprite2D] = []
var _clock := 0.0


func _init() -> void:
	var ground_layer := TileMapLayer.new()
	ground_layer.name = "Ground"
	ground_layer.tile_set = INTERIOR_TILESET
	add_child(ground_layer)
	var obstacle_layer := TileMapLayer.new()
	obstacle_layer.name = "Obstacles"
	obstacle_layer.tile_set = INTERIOR_TILESET
	obstacle_layer.visible = false
	add_child(obstacle_layer)


func _enter_tree() -> void:
	if shelter_id == "" and shelter != "":
		build(shelter)


## Monta a sala do abrigo (antes do _ready do GameMap).
func build(id: String) -> void:
	shelter_id = id
	map_id = StringName(id)
	var layout: Dictionary = LAYOUTS[id]
	display_name = String(layout["name"])
	var ground_layer := get_node("Ground") as TileMapLayer
	var obstacle_layer := get_node("Obstacles") as TileMapLayer
	# Os bichos (filhos) ficam prontos antes do _ready do mapa: as camadas já valem desde agora.
	ground = ground_layer
	obstacles = obstacle_layer
	var doors: Array = layout["door"]
	var blocked: Array = layout["blocked"]
	for x in SIZE.x:
		for y in SIZE.y:
			var cell := Vector2i(x, y)
			ground_layer.set_cell(cell, 0, FLOOR)
			var wall := x == 0 or y <= 2 or x == SIZE.x - 1 or y == SIZE.y - 1
			if wall or blocked.has(cell):
				obstacle_layer.set_cell(cell, 0, COLLIDER)
	ground_layer.visible = false
	var art := Sprite2D.new()
	art.name = "Fundo"
	art.texture = load(ART + String(layout["backdrop"]))
	art.centered = false
	art.scale = Vector2(0.5, 0.5)
	add_child(art)
	var props := Node2D.new()
	props.name = "Props"
	add_child(props)
	for prop: Array in layout["props"]:
		var texture := load(ART + String(prop[0])) as Texture2D
		var frames := int(prop[2]) if prop.size() > 2 else 1
		var sprite := Sprite2D.new()
		sprite.name = String(prop[4]) if prop.size() > 4 else String(prop[0]).get_file().get_basename()
		sprite.texture = texture
		sprite.hframes = frames
		sprite.centered = false
		sprite.scale = Vector2(0.5, 0.5)
		var corner: Vector2 = prop[1]
		var useful_h := texture.get_height() - SHADOW_BELOW
		# Nó na base da parte útil (ordem de profundidade com os bichos e o jogador); o desenho sobe
		# pelo offset e começa MARGIN px à esquerda, na sombra.
		sprite.position = (corner + Vector2(0, useful_h)) * 0.5
		sprite.offset = Vector2(-MARGIN, -useful_h)
		if frames > 1:
			sprite.set_meta("fps", float(prop[3]))
			_animated.append(sprite)
		props.add_child(sprite)
	if id == "galinheiro":
		_add_nest_eggs(props.get_node_or_null("ninhos_galinheiro") as Sprite2D)
	var entries := Node2D.new()
	entries.name = "Entries"
	add_child(entries)
	var entry := Marker2D.new()
	entry.name = "porta"
	entry.position = Vector2(layout["entry"]) * 32.0 + Vector2(16, 16)
	entries.add_child(entry)
	var holder := Node2D.new()
	holder.name = "Interactables"
	add_child(holder)
	var door := Interactable.new()
	door.name = "Porta"
	door.kind = Interactable.Kind.DOOR
	door.display_name = "Porta"
	door.cells.assign(doors)
	door.target_map = "farm"
	door.target_entry = String(layout["exit_entry"])
	door.position = Vector2(doors[0]) * 32.0 + Vector2(16, 16)
	holder.add_child(door)
	var trough := Interactable.new()
	trough.name = "Cocho"
	trough.kind = Interactable.Kind.FEEDER
	trough.display_name = "Comedouro" if id == "galinheiro" else "Cocho"
	trough.cells.assign(layout["trough"])
	trough.position = Vector2(layout["trough"][0]) * 32.0 + Vector2(16, 16)
	holder.add_child(trough)
	for cell: Vector2i in layout["trough"]:
		obstacle_layer.set_cell(cell, 0, COLLIDER)
	animals = AnimalController.new()
	animals.name = "Animals"
	animals.y_sort_enabled = true
	animals.kinds = GameData.SHELTERS[id]["kinds"]
	animals.indoor = true
	animals.on_trough = _show_trough
	animals.setup(self, layout["floor"], Vector2i(-99, -99), null)
	add_child(animals)


## Um ovo por ninho para cada galinha com produto do dia (a mesma fonte da coleta: pegar o ovo da
## galinha esvazia o ninho). Até quatro, pela ordem das galinhas.
func _add_nest_eggs(nest: Sprite2D) -> void:
	if nest == null or not ResourceLoader.exists(NEST_EGGS):
		return
	var texture := load(NEST_EGGS) as Texture2D
	for i in NEST_SPOTS.size():
		var egg := Sprite2D.new()
		egg.name = "Ovo%d" % (i + 1)
		egg.texture = texture
		egg.hframes = 4
		egg.vframes = 2
		egg.centered = false
		egg.position = NEST_SPOTS[i] + nest.offset
		egg.visible = false
		nest.add_child(egg)
		_nest_eggs.append(egg)
	GameState.animals_changed.connect(_show_nest_eggs)
	GameState.state_replaced.connect(_show_nest_eggs)
	_show_nest_eggs()


## Galinhas com ovo hoje, pela ordem de chegada (no máximo uma por ninho).
static func nest_layers() -> Array:
	var out := []
	for animal: Dictionary in GameState.animals:
		if String(animal["kind"]) == "chicken" and String(animal["product"]) != "":
			out.append(animal)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["id"]) < int(b["id"]))
	return out.slice(0, NEST_SPOTS.size())


func _show_nest_eggs() -> void:
	var layers := nest_layers()
	for i in _nest_eggs.size():
		var egg: Sprite2D = _nest_eggs[i]
		if not is_instance_valid(egg):
			continue
		egg.visible = i < layers.size()
		if egg.visible:
			var row := 0 if String(layers[i]["product"]) == "egg" else 1
			egg.frame = row * 4 + i


## Curral: os dois cochos aparecem cheios de feno quando alguém comeu hoje (sem mexer nas bases).
func _show_trough(fed: bool) -> void:
	for node_name in ["CochoEsquerdo", "CochoDireito"]:
		var sprite := get_node_or_null("Props/" + node_name) as Sprite2D
		if sprite == null:
			continue
		var texture := COCHO_FULL if fed else COCHO_EMPTY
		var bottom := sprite.position.y
		sprite.texture = texture
		sprite.offset = Vector2(-MARGIN, SHADOW_BELOW - texture.get_height())
		sprite.position.y = bottom


func _exit_tree() -> void:
	if GameState.animals_changed.is_connected(_show_nest_eggs):
		GameState.animals_changed.disconnect(_show_nest_eggs)
		GameState.state_replaced.disconnect(_show_nest_eggs)


func _process(delta: float) -> void:
	_clock += delta
	for sprite in _animated:
		sprite.frame = int(_clock * float(sprite.get_meta("fps"))) % sprite.hframes


func get_animals() -> AnimalController:
	return animals
