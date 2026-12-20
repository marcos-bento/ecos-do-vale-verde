## Casas dos moradores novos por dentro (História 3, 19/12; arte do Codex): Carpintaria da Dita,
## casa azul da Marina, casa amarela do Rafa e casa com garagem do Seu Elias. Sala montada em código
## como os abrigos: o fundo pintado (1024×704 a 0,5 = 16×11 células), os móveis por cima, a colisão nas
## paredes (as de fora, as divisórias pintadas e as bases dos móveis) e a porta ao sul, de volta para
## a vila ou a Estrada.
class_name ResidentHomeMap
extends GameMap

const SIZE := Vector2i(16, 11)
const INTERIOR_TILESET := preload("res://assets/tilesets/interior_tileset.tres")
const FLOOR := Vector2i(1, 0)
const COLLIDER := Vector2i(3, 2)
const ART := "res://assets/interior/"
const CELL_PX := 64.0
## Por casa: nome, fundo, saída (mapa e entrada), paredes de dentro (células) e móveis
## [png, canto em px da textura 2x, "parede" (pendurado, não bloqueia) ou "chao" (tapete, por baixo)].
## Móvel comum bloqueia as células da linha da base.
const LAYOUTS := {
	"carpintaria": {
		"name": "Carpintaria",
		"backdrop": "fundo_carpintaria_2x.png",
		"exit_map": "village", "exit_entry": "porta_carpintaria",
		"walls": [],
		"props": [["ferramentas_parede_dita.png", Vector2(120, 60), "parede"], ["serrote_parede_dita.png", Vector2(560, 92), "parede"],
			["bancada_marceneiro_dita.png", Vector2(96, 180)], ["pilha_tabuas_dita.png", Vector2(820, 190)],
			["cavaletes_tabua_dita.png", Vector2(420, 330)], ["cadeira_inacabada_dita.png", Vector2(700, 400)]],
	},
	"casa_marina": {
		"name": "Casa da Marina",
		"backdrop": "fundo_casa_marina_2x.png",
		"exit_map": "road", "exit_entry": "porta_casa_marina",
		"walls": [Vector2i(9, 3), Vector2i(9, 4), Vector2i(9, 7), Vector2i(9, 8), Vector2i(9, 9)],
		"props": [["tapete_marina.png", Vector2(130, 420), "chao"], ["quadro_borboletas_marina.png", Vector2(160, 40), "parede"],
			["prateleira_mudas_marina.png", Vector2(60, 110)], ["mesa_microscopio_marina.png", Vector2(300, 150)],
			["aquario_marina.png", Vector2(390, 420)], ["cama_marina.png", Vector2(760, 170)], ["mala_marina.png", Vector2(900, 420)]],
	},
	"casa_rafa": {
		"name": "Casa do Rafa",
		"backdrop": "fundo_casa_rafa_2x.png",
		"exit_map": "village", "exit_entry": "porta_casa_rafa",
		"walls": [Vector2i(9, 5), Vector2i(9, 6), Vector2i(9, 9), Vector2i(10, 6), Vector2i(11, 6), Vector2i(12, 6),
			Vector2i(13, 6), Vector2i(14, 6)],
		"props": [["varal_fotos_rafa.png", Vector2(120, 70), "parede"], ["estante_albuns_rafa.png", Vector2(380, 100)],
			["poltrona_rafa.png", Vector2(90, 300)], ["camera_tripe_rafa.png", Vector2(300, 330)],
			["mesa_revelacao_rafa.png", Vector2(700, 130)], ["cama_rafa.png", Vector2(860, 470)]],
	},
	"casa_elias": {
		"name": "Casa do Seu Elias",
		"backdrop": "fundo_casa_elias_2x.png",
		"exit_map": "village", "exit_entry": "porta_casa_elias",
		"walls": [Vector2i(9, 3), Vector2i(9, 8), Vector2i(9, 9)],
		"props": [["mapa_rodoviario_elias.png", Vector2(140, 50), "parede"], ["rede_elias.png", Vector2(100, 200)],
			["fogareiro_elias.png", Vector2(420, 170)], ["cama_elias.png", Vector2(440, 450)],
			["bancada_ferramentas_elias.png", Vector2(760, 140)], ["pneu_elias.png", Vector2(880, 500)]],
	},
}
const DOOR: Array[Vector2i] = [Vector2i(7, 10), Vector2i(8, 10)]
const ENTRY := Vector2i(7, 9)

## Qual casa esta cena é (chave de LAYOUTS); a sala se monta ao entrar na árvore.
@export var home := ""
var home_id := ""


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
	if home_id == "" and home != "":
		build(home)


## Células bloqueadas pela base de um móvel (a linha de baixo do desenho).
static func base_cells(corner: Vector2, size: Vector2) -> Array[Vector2i]:
	var out: Array[Vector2i] = []
	var row := int((corner.y + size.y - 1.0) / CELL_PX)
	for x in range(int(corner.x / CELL_PX), int((corner.x + size.x - 1.0) / CELL_PX) + 1):
		out.append(Vector2i(x, row))
	return out


## Monta a sala (antes do _ready do GameMap).
func build(id: String) -> void:
	home_id = id
	map_id = StringName(id)
	var layout: Dictionary = LAYOUTS[id]
	display_name = String(layout["name"])
	var ground_layer := get_node("Ground") as TileMapLayer
	var obstacle_layer := get_node("Obstacles") as TileMapLayer
	ground = ground_layer
	obstacles = obstacle_layer
	var blocked: Array = (layout["walls"] as Array).duplicate()
	var art := Sprite2D.new()
	art.name = "Fundo"
	art.texture = load(ART + String(layout["backdrop"]))
	art.centered = false
	art.scale = Vector2(0.5, 0.5)
	add_child(art)
	var rugs := Node2D.new()
	rugs.name = "TapetesEParede"
	add_child(rugs)
	var props := Node2D.new()
	props.name = "Props"
	add_child(props)
	for prop: Array in layout["props"]:
		var texture := load(ART + String(prop[0])) as Texture2D
		var corner: Vector2 = prop[1]
		var size := texture.get_size()
		var mode := String(prop[2]) if prop.size() > 2 else ""
		var sprite := Sprite2D.new()
		sprite.name = String(prop[0]).get_basename()
		sprite.texture = texture
		sprite.centered = false
		sprite.scale = Vector2(0.5, 0.5)
		# Nó na base (ordem de profundidade com o jogador); o desenho sobe pelo offset.
		sprite.position = (corner + Vector2(0, size.y)) * 0.5
		sprite.offset = Vector2(0, -size.y)
		# Tapete e coisa pendurada na parede: na camada logo acima do fundo, atrás de tudo que está no
		# chão, e sem bloquear.
		if mode == "chao" or mode == "parede":
			rugs.add_child(sprite)
			continue
		blocked.append_array(base_cells(corner, size))
		props.add_child(sprite)
	for x in SIZE.x:
		for y in SIZE.y:
			var cell := Vector2i(x, y)
			ground_layer.set_cell(cell, 0, FLOOR)
			var wall := x == 0 or y <= 2 or x == SIZE.x - 1 or y == SIZE.y - 1
			if (wall or blocked.has(cell)) and cell != ENTRY:
				obstacle_layer.set_cell(cell, 0, COLLIDER)
	ground_layer.visible = false
	var entries := Node2D.new()
	entries.name = "Entries"
	add_child(entries)
	var entry := Marker2D.new()
	entry.name = "porta"
	entry.position = Vector2(ENTRY) * 32.0 + Vector2(16, 16)
	entries.add_child(entry)
	var holder := Node2D.new()
	holder.name = "Interactables"
	add_child(holder)
	var door := Interactable.new()
	door.name = "Porta"
	door.kind = Interactable.Kind.DOOR
	door.display_name = "Porta"
	door.cells.assign(DOOR)
	door.target_map = String(layout["exit_map"])
	door.target_entry = String(layout["exit_entry"])
	door.position = Vector2(DOOR[0]) * 32.0 + Vector2(16, 16)
	holder.add_child(door)
