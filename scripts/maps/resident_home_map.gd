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
	# Ano 2 (20/12): o Posto de Saúde da Bia. A mesa de ervas é o balcão dos remédios ("shop").
	"posto_saude": {
		"name": "Posto de Saúde",
		"backdrop": "fundo_posto_saude_2x.png",
		"exit_map": "village", "exit_entry": "porta_posto_saude",
		"walls": [],
		"props": [["maca_posto.png", Vector2(186, 176)], ["armario_remedios_posto.png", Vector2(854, 96)],
			["balanca_posto.png", Vector2(380, 158)], ["biombo_posto.png", Vector2(138, 338)], ["mesa_ervas_posto.png", Vector2(716, 314)]],
		"shop": {"shop_id": "posto", "name": "Remédios caseiros", "cells": [Vector2i(11, 6), Vector2i(12, 6), Vector2i(13, 6)]},
	},
	# Ano 2 (21/12): a escola da Rosa, a casa da Rosa e a casa do Tonho (depois da reforma), nas
	# posições da prévia do Codex. "door"/"entry": saída fora do meio (casas com porta à esquerda).
	"escola": {
		"name": "Escola",
		"backdrop": "fundo_escola_2x.png",
		"exit_map": "village", "exit_entry": "porta_escola",
		"walls": [],
		"props": [["quadro_negro_escola.png", Vector2(380, 39), "parede"], ["mapa_brasil_escola.png", Vector2(870, 38), "parede"],
			["estante_livros_escola.png", Vector2(48, 62)], ["mesa_professora_escola.png", Vector2(651, 181)],
			["carteira_caderno_escola.png", Vector2(184, 306)], ["carteira_escola.png", Vector2(344, 306)],
			["carteira_escola.png", Vector2(606, 306)], ["carteira_caderno_escola.png", Vector2(766, 306)],
			["carteira_escola.png", Vector2(184, 428)], ["carteira_caderno_escola.png", Vector2(344, 428)],
			["carteira_escola.png", Vector2(606, 428)], ["carteira_escola.png", Vector2(766, 428)],
			["carteira_caderno_escola.png", Vector2(184, 550)], ["carteira_escola.png", Vector2(344, 550)],
			["carteira_caderno_escola.png", Vector2(606, 550)], ["carteira_escola.png", Vector2(766, 550)],
			["vaso.png", Vector2(58, 532)], ["vaso.png", Vector2(920, 180)]],
	},
	"casa_rosa": {
		"name": "Casa da Rosa",
		"backdrop": "fundo_casa_rosa_2x.png",
		"exit_map": "village", "exit_entry": "porta_casa_rosa",
		"door": [Vector2i(4, 10), Vector2i(5, 10)], "entry": Vector2i(4, 9),
		# Divisória da sala com o quarto (x≈640–654), com abertura nas linhas 5 e 6.
		"walls": [Vector2i(10, 3), Vector2i(10, 4), Vector2i(10, 7), Vector2i(10, 8), Vector2i(10, 9)],
		"props": [["mural_alunos_rosa.png", Vector2(275, 45), "parede"], ["tapete_trancado.png", Vector2(409, 498), "chao"],
			["tapete_retalhos_cida.png", Vector2(798, 286), "chao"],
			["fogao.png", Vector2(43, 104)], ["pia_bancada_cida_frente.png", Vector2(110, 134)],
			["cadeira_simples.png", Vector2(128, 275)], ["mesa_cozinha_cida.png", Vector2(99, 305)], ["estante.png", Vector2(506, 136)],
			["escrivaninha_rosa.png", Vector2(338, 155)], ["poltrona_rosa.png", Vector2(443, 445)],
			["mesa_centro_cida.png", Vector2(538, 485)], ["vaso_flores_rosas.png", Vector2(550, 447), "sobre", "mesa_centro_cida"],
			["vaso.png", Vector2(44, 549)], ["comoda.png", Vector2(683, 140)], ["cama_rosa.png", Vector2(880, 154)],
			["lampiao_banquinho.png", Vector2(838, 202)], ["cabideiro_chapeu.png", Vector2(691, 505)], ["vaso.png", Vector2(927, 556)]],
	},
	"casa_tonho": {
		"name": "Casa do Tonho",
		"backdrop": "fundo_casa_tonho_2x.png",
		"exit_map": "village", "exit_entry": "porta_casa_tonho",
		"door": [Vector2i(4, 10), Vector2i(5, 10)], "entry": Vector2i(4, 9),
		# Divisória da sala com a cozinha (x≈592–621), com passagem das linhas 4 a 8.
		"walls": [Vector2i(9, 3), Vector2i(9, 9)],
		"props": [["violas_parede_tonho.png", Vector2(277, 45), "parede"], ["tapete_trancado.png", Vector2(76, 513), "chao"],
			["comoda.png", Vector2(68, 148)], ["cadeira_simples.png", Vector2(230, 189)], ["bau_partituras_tonho.png", Vector2(350, 166)],
			["vaso.png", Vector2(530, 152)], ["rede_tonho.png", Vector2(76, 457)], ["lampiao_banquinho.png", Vector2(47, 489)],
			["cabideiro_chapeu.png", Vector2(520, 479)], ["pia_bancada_cida_frente.png", Vector2(676, 148)],
			["fogao_lenha_tonho.png", Vector2(841, 95)], ["cadeira_simples.png", Vector2(765, 336)],
			["mesa_cozinha_cida.png", Vector2(736, 368)], ["vaso.png", Vector2(895, 544)]],
	},
	# Ano 3 (21/12): a Pousada da Praça (térreo com recepção, padaria e café; os quartos em cima, pela
	# escada) e a Cooperativa do Vale, nas posições da prévia do Codex. "links": escadas para outro mapa
	# (a chegada fica em "arrive_cell"); "notices": avisos de texto (o quadro de pedidos). Peça com
	# caminho "res://" vem de fora de assets/interior (os caixotes da fachada da Cooperativa).
	"pousada": {
		"name": "Pousada da Praça",
		"backdrop": "fundo_pousada_2x.png",
		"exit_map": "village", "exit_entry": "porta_pousada",
		"walls": [],
		"props": [["chaveiro_pousada.png", Vector2(465, 54), "parede"], ["tapete_trancado.png", Vector2(432, 553), "chao"],
			["forno_padaria_pousada.png", Vector2(51, 72)], ["prateleira_paes_pousada.png", Vector2(182, 82)],
			["balcao_recepcao_pousada.png", Vector2(422, 223)], ["vitrine_padaria_pousada.png", Vector2(104, 302)],
			["cabideiro_chapeu.png", Vector2(811, 140)], ["vaso.png", Vector2(638, 244)],
			["cadeira_pousada.png", Vector2(164, 453)], ["mesa_cafe_pousada.png", Vector2(133, 492)],
			["cadeira_pousada.png", Vector2(89, 510)], ["cadeira_pousada.png", Vector2(239, 510)],
			["cadeira_pousada.png", Vector2(740, 453)], ["mesa_cafe_pousada.png", Vector2(709, 492)],
			["cadeira_pousada.png", Vector2(665, 510)], ["cadeira_pousada.png", Vector2(815, 510)],
			["vaso.png", Vector2(936, 568)], ["vaso.png", Vector2(48, 569)]],
		"shop": {"shop_id": "padaria", "name": "Padaria da Dona Nena", "cells": [Vector2i(6, 4), Vector2i(7, 4), Vector2i(8, 4), Vector2i(9, 4)]},
		"links": [{"name": "Escada", "cells": [Vector2i(14, 4)], "map": "pousada_quartos", "entry": "porta",
			"arrive": "escada", "arrive_cell": Vector2i(14, 5)}],
	},
	"pousada_quartos": {
		"name": "Pousada da Praça · quartos",
		"backdrop": "fundo_pousada_quartos_2x.png",
		"exit_map": "pousada", "exit_entry": "escada",
		"door": [Vector2i(14, 9)], "entry": Vector2i(13, 9),
		# Divisórias dos quartos (x≈340–355 e 667–682) e a parede do corredor (y≈483–500), com as três
		# passagens para o corredor.
		"walls": [Vector2i(5, 3), Vector2i(5, 4), Vector2i(5, 5), Vector2i(5, 6), Vector2i(10, 3), Vector2i(10, 4),
			Vector2i(10, 5), Vector2i(10, 6), Vector2i(1, 7), Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7),
			Vector2i(9, 7), Vector2i(10, 7), Vector2i(11, 7), Vector2i(14, 7)],
		"props": [["tapete_trancado.png", Vector2(94, 309), "chao"], ["tapete_marina.png", Vector2(429, 311), "chao"],
			["tapete_retalhos_cida.png", Vector2(761, 310), "chao"],
			["cama_pousada.png", Vector2(61, 158)], ["criado_abajur_pousada.png", Vector2(138, 191)], ["comoda.png", Vector2(201, 161)],
			["mala_pousada.png", Vector2(250, 258)],
			["cama_pousada.png", Vector2(376, 158)], ["criado_abajur_pousada.png", Vector2(492, 191)], ["cama_pousada.png", Vector2(573, 158)],
			["mala_pousada.png", Vector2(377, 387)],
			["cama_pousada.png", Vector2(708, 158)], ["cama_pousada.png", Vector2(790, 158)], ["criado_abajur_pousada.png", Vector2(875, 191)],
			["mala_pousada.png", Vector2(714, 391)], ["cabideiro_chapeu.png", Vector2(941, 297)],
			["vaso.png", Vector2(53, 534)], ["vaso.png", Vector2(627, 518)]],
	},
	"cooperativa": {
		"name": "Cooperativa do Vale",
		"backdrop": "fundo_cooperativa_2x.png",
		"exit_map": "village", "exit_entry": "porta_cooperativa",
		"walls": [],
		"props": [["quadro_pedidos_cooperativa.png", Vector2(435, 42), "parede"],
			["pilha_caixotes_cooperativa.png", Vector2(58, 132)], ["sacos_graos_cooperativa.png", Vector2(860, 164)],
			["res://assets/buildings/caixotes_cooperativa_fechados.png", Vector2(212, 201)],
			["mesa_registro_cooperativa.png", Vector2(668, 266)], ["sacos_graos_cooperativa.png", Vector2(62, 288)],
			["balanca_industrial_cooperativa.png", Vector2(233, 291)], ["pilha_caixotes_cooperativa.png", Vector2(810, 429)],
			["pilha_hortifruti_cooperativa.png", Vector2(88, 473)], ["res://assets/buildings/caixotes_cooperativa_fechados.png", Vector2(747, 499)],
			["res://assets/buildings/caixotes_cooperativa_laranjas.png", Vector2(235, 541)], ["sacos_graos_cooperativa.png", Vector2(827, 553)]],
		"notices": [{"name": "QuadroCooperativa", "display": "Quadro de pedidos", "cells": [Vector2i(7, 2), Vector2i(8, 2)],
			"text": "Quadro de pedidos da Cooperativa do Vale."}],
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
		var path := String(prop[0])
		var texture := load(path if path.begins_with("res://") else ART + path) as Texture2D
		var corner: Vector2 = prop[1]
		var size := texture.get_size()
		var mode := String(prop[2]) if prop.size() > 2 else ""
		# "sobre": peça em cima de outro móvel (o vaso de rosas na mesinha); vai na base desse móvel,
		# logo depois dele, e não bloqueia nada a mais.
		if mode == "sobre":
			var under := props.get_node_or_null(String(prop[3]))
			var holder_sprite := Sprite2D.new()
			holder_sprite.name = path.get_file().get_basename()
			holder_sprite.texture = texture
			holder_sprite.centered = false
			holder_sprite.scale = Vector2(0.5, 0.5)
			var base_y: float = (under as Sprite2D).position.y if under != null else (corner.y + size.y) * 0.5
			holder_sprite.position = Vector2(corner.x * 0.5, base_y + 0.1)
			holder_sprite.offset = Vector2(0, corner.y - base_y * 2.0)
			props.add_child(holder_sprite)
			continue
		var sprite := Sprite2D.new()
		sprite.name = path.get_file().get_basename()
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
	var door_cells: Array = layout.get("door", DOOR)
	var entry_cell: Vector2i = layout.get("entry", ENTRY)
	var arrivals: Array[Vector2i] = [entry_cell]
	for link: Dictionary in layout.get("links", []):
		arrivals.append(link["arrive_cell"])
	for x in SIZE.x:
		for y in SIZE.y:
			var cell := Vector2i(x, y)
			ground_layer.set_cell(cell, 0, FLOOR)
			var wall := x == 0 or y <= 2 or x == SIZE.x - 1 or y == SIZE.y - 1
			if (wall or blocked.has(cell)) and not arrivals.has(cell):
				obstacle_layer.set_cell(cell, 0, COLLIDER)
	ground_layer.visible = false
	var entries := Node2D.new()
	entries.name = "Entries"
	add_child(entries)
	var entry := Marker2D.new()
	entry.name = "porta"
	entry.position = Vector2(entry_cell) * 32.0 + Vector2(16, 16)
	entries.add_child(entry)
	for link: Dictionary in layout.get("links", []):
		var arrive := Marker2D.new()
		arrive.name = String(link["arrive"])
		arrive.position = Vector2(link["arrive_cell"]) * 32.0 + Vector2(16, 16)
		entries.add_child(arrive)
	var holder := Node2D.new()
	holder.name = "Interactables"
	add_child(holder)
	var door := Interactable.new()
	door.name = "Porta"
	door.kind = Interactable.Kind.DOOR
	door.display_name = "Porta"
	door.cells.assign(door_cells)
	door.target_map = String(layout["exit_map"])
	door.target_entry = String(layout["exit_entry"])
	door.position = Vector2(door_cells[0]) * 32.0 + Vector2(16, 16)
	holder.add_child(door)
	# Balcão de loja de morador dentro de casa (Ano 2: os remédios da Bia na mesa de ervas).
	if layout.has("shop"):
		var spec: Dictionary = layout["shop"]
		var counter := Interactable.new()
		counter.name = "Balcao"
		counter.kind = Interactable.Kind.NPC_SHOP
		counter.display_name = String(spec["name"])
		counter.shop_id = String(spec["shop_id"])
		counter.cells.assign(spec["cells"])
		counter.position = Vector2(spec["cells"][0]) * 32.0 + Vector2(16, 16)
		holder.add_child(counter)
	# Ano 3: escadas para outro andar e avisos de texto.
	for link: Dictionary in layout.get("links", []):
		var stairs := Interactable.new()
		stairs.name = String(link["name"])
		stairs.kind = Interactable.Kind.DOOR
		stairs.display_name = String(link["name"])
		stairs.cells.assign(link["cells"])
		stairs.target_map = String(link["map"])
		stairs.target_entry = String(link["entry"])
		stairs.position = Vector2(link["cells"][0]) * 32.0 + Vector2(16, 16)
		holder.add_child(stairs)
	for spec: Dictionary in layout.get("notices", []):
		var notice := Interactable.new()
		notice.name = String(spec["name"])
		notice.kind = Interactable.Kind.NOTICE
		notice.display_name = String(spec["display"])
		notice.locked_message = String(spec["text"])
		notice.cells.assign(spec["cells"])
		notice.position = Vector2(spec["cells"][0]) * 32.0 + Vector2(16, 16)
		holder.add_child(notice)
