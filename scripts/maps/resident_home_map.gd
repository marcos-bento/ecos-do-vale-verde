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
## Interiores modulares do Codex (22/12): fundo "_neutro" (vidros transparentes; a vista da estação, o
## sol e o luar vêm em camadas) e móveis em subpastas com a sombra de contato no PNG, 8 px de cada lado
## e 10 embaixo ("margin": 8). O canto da tabela é o da parte útil (sem a margem): a colisão e a ordem
## de profundidade usam a parte útil e o desenho começa 8 px à esquerda. Um dicionário no fim do móvel
## traz opções: "luz" (luz modular do InteriorLights, com "phase" e halo próprio), "sobre" (vai em cima
## de outro móvel).
const LAYOUTS := {
	"carpintaria": {
		"name": "Carpintaria",
		"backdrop": "fundo_carpintaria_neutro.png", "margin": 8,
		"exit_map": "village", "exit_entry": "porta_carpintaria",
		"walls": [],
		# As ferramentas foram 53 px para a esquerda para liberar a janela.
		"props": [["dita/ferramentas.png", Vector2(67, 60), "parede"], ["dita/serrote.png", Vector2(560, 92), "parede"],
			["dita/projeto.png", Vector2(862, 55), "parede"], ["dita/aparas.png", Vector2(122, 261), "chao"],
			["dita/aparas.png", Vector2(527, 397), "chao"], ["dita/capacho.png", Vector2(459, 599), "chao"],
			["dita/bancada.png", Vector2(96, 180)], ["dita/tabuas.png", Vector2(820, 190)],
			["dita/cavaletes.png", Vector2(420, 330)], ["dita/cadeira.png", Vector2(700, 400)]],
	},
	"casa_marina": {
		"name": "Casa da Marina",
		"backdrop": "fundo_casa_marina_neutro.png", "margin": 8,
		"exit_map": "road", "exit_entry": "porta_casa_marina",
		"walls": [Vector2i(9, 3), Vector2i(9, 4), Vector2i(9, 7), Vector2i(9, 8), Vector2i(9, 9)],
		"props": [["marina/tapete.png", Vector2(130, 420), "chao"], ["marina/quadro_borboletas.png", Vector2(260, 43), "parede"],
			["marina/ervas.png", Vector2(681, 56), "parede"],
			["marina/prateleira_mudas.png", Vector2(51, 110)], ["marina/mesa_microscopio.png", Vector2(300, 150)],
			["marina/samambaia.png", Vector2(557, 159)], ["marina/criado.png", Vector2(842, 206)],
			# O aquário anima o dia todo; à noite acende a luz dele e o halo por trás.
			["marina/aquario.png", Vector2(390, 420), "", {"luz": "aquario"}],
			["marina/cama.png", Vector2(760, 170)], ["marina/mala.png", Vector2(900, 420)]],
	},
	"casa_rafa": {
		"name": "Casa do Rafa",
		"backdrop": "fundo_casa_rafa_neutro.png", "margin": 8,
		"exit_map": "village", "exit_entry": "porta_casa_rafa",
		"walls": [Vector2i(9, 5), Vector2i(9, 6), Vector2i(9, 9), Vector2i(10, 6), Vector2i(11, 6), Vector2i(12, 6),
			Vector2i(13, 6), Vector2i(14, 6)],
		"props": [["rafa/tapete.png", Vector2(51, 350), "chao"], ["rafa/varal_fotos.png", Vector2(236, 62), "parede"],
			["rafa/luz_seguranca.png", Vector2(648, 64), "parede"],
			["rafa/estante_albuns.png", Vector2(488, 114)], ["rafa/poltrona.png", Vector2(90, 300)],
			["rafa/camera_tripe.png", Vector2(300, 330)], ["rafa/bolsa_filmes.png", Vector2(390, 167)],
			["rafa/mesa_revelacao.png", Vector2(700, 130)], ["rafa/cama.png", Vector2(860, 470)]],
		# Luz vermelha do laboratório (camada da sala inteira, por cima da noite): liga por set_darkroom.
		"darkroom": "rafa/luz_vermelha.png",
	},
	"casa_elias": {
		"name": "Casa do Seu Elias",
		"backdrop": "fundo_casa_elias_neutro.png", "margin": 8,
		"exit_map": "village", "exit_entry": "porta_casa_elias",
		"walls": [Vector2i(9, 3), Vector2i(9, 8), Vector2i(9, 9)],
		"props": [["elias/tapete.png", Vector2(304, 488), "chao"], ["elias/mapa_rodoviario.png", Vector2(257, 35), "parede"],
			["elias/rede.png", Vector2(70, 200)], ["elias/fogareiro.png", Vector2(420, 170)],
			["elias/caixa_ferramentas.png", Vector2(683, 224)], ["elias/bancada_ferramentas.png", Vector2(760, 140)],
			["elias/tambor_oleo.png", Vector2(902, 401)], ["elias/cama.png", Vector2(440, 450)], ["elias/pneu.png", Vector2(880, 500)]],
	},
	# Ano 2 (20/12): o Posto de Saúde da Bia. A mesa de ervas é o balcão dos remédios ("shop").
	"posto_saude": {
		"name": "Posto de Saúde",
		"backdrop": "fundo_posto_saude_neutro.png", "margin": 8,
		"exit_map": "village", "exit_entry": "porta_posto_saude",
		"walls": [],
		"props": [["posto_saude/ervas_suspensas.png", Vector2(79, 60), "parede"],
			["posto_saude/lampiao_posto_apagado.png", Vector2(349, 61), "parede", {"luz": "lampiao_posto", "phase": 0}],
			["posto_saude/lampiao_posto_apagado.png", Vector2(645, 61), "parede", {"luz": "lampiao_posto", "phase": 6}],
			["posto_saude/maca_posto.png", Vector2(186, 176)], ["posto_saude/armario_remedios_posto.png", Vector2(854, 96)],
			["posto_saude/balanca_posto.png", Vector2(380, 158)], ["posto_saude/banco_espera.png", Vector2(463, 165)],
			["posto_saude/vaso.png", Vector2(628, 168)], ["posto_saude/biombo_posto.png", Vector2(138, 338)],
			["posto_saude/mesa_ervas_posto.png", Vector2(716, 314)]],
		"shop": {"shop_id": "posto", "name": "Remédios caseiros", "cells": [Vector2i(11, 6), Vector2i(12, 6), Vector2i(13, 6)]},
	},
	# Ano 2 (21/12): a escola da Rosa, a casa da Rosa e a casa do Tonho (depois da reforma), nas
	# posições da prévia do Codex. "door"/"entry": saída fora do meio (casas com porta à esquerda).
	"escola": {
		"name": "Escola",
		"backdrop": "fundo_escola_neutro.png", "margin": 8,
		"exit_map": "village", "exit_entry": "porta_escola",
		"walls": [],
		"props": [["escola/quadro_negro_escola.png", Vector2(380, 39), "parede"], ["escola/mapa_brasil_escola.png", Vector2(870, 38), "parede"],
			["escola/lampiao_escola_apagado.png", Vector2(329, 61), "parede", {"luz": "lampiao_escola", "phase": 0}],
			["escola/lampiao_escola_apagado.png", Vector2(667, 61), "parede", {"luz": "lampiao_escola", "phase": 6}],
			["escola/estante_livros_escola.png", Vector2(48, 62)], ["escola/mesa_professora_escola.png", Vector2(651, 181)],
			["escola/carteira_caderno_escola.png", Vector2(184, 306)], ["escola/carteira_escola.png", Vector2(344, 306)],
			["escola/carteira_escola.png", Vector2(606, 306)], ["escola/carteira_caderno_escola.png", Vector2(766, 306)],
			["escola/carteira_escola.png", Vector2(184, 428)], ["escola/carteira_caderno_escola.png", Vector2(344, 428)],
			["escola/carteira_escola.png", Vector2(606, 428)], ["escola/carteira_escola.png", Vector2(766, 428)],
			["escola/carteira_caderno_escola.png", Vector2(184, 550)], ["escola/carteira_escola.png", Vector2(344, 550)],
			["escola/carteira_caderno_escola.png", Vector2(606, 550)], ["escola/carteira_escola.png", Vector2(766, 550)],
			["escola/vaso_escola.png", Vector2(58, 532)], ["escola/vaso_escola.png", Vector2(920, 180)]],
	},
	"casa_rosa": {
		"name": "Casa da Rosa",
		"backdrop": "fundo_casa_rosa_neutro.png", "margin": 8,
		"exit_map": "village", "exit_entry": "porta_casa_rosa",
		"door": [Vector2i(4, 10), Vector2i(5, 10)], "entry": Vector2i(4, 9),
		# Divisória da sala com o quarto (x≈640–654), com abertura nas linhas 5 e 6.
		"walls": [Vector2i(10, 3), Vector2i(10, 4), Vector2i(10, 7), Vector2i(10, 8), Vector2i(10, 9)],
		"props": [["casa_rosa/mural_alunos_rosa.png", Vector2(275, 45), "parede"], ["casa_rosa/tapete_trancado.png", Vector2(409, 498), "chao"],
			["casa_rosa/tapete_retalhos.png", Vector2(798, 286), "chao"],
			["casa_rosa/fogao_apagado.png", Vector2(43, 104), "", {"luz": "fogao_rosa"}], ["casa_rosa/pia.png", Vector2(110, 134)],
			["casa_rosa/cadeira.png", Vector2(128, 275)], ["casa_rosa/mesa_cozinha.png", Vector2(99, 305)], ["casa_rosa/estante.png", Vector2(506, 136)],
			["casa_rosa/escrivaninha_rosa.png", Vector2(338, 155), "", {"luz": "leitura_rosa"}], ["casa_rosa/poltrona_rosa.png", Vector2(443, 445)],
			["casa_rosa/mesa_centro.png", Vector2(538, 485)], ["casa_rosa/vaso_flores_rosas.png", Vector2(550, 447), "sobre", {"sobre": "mesa_centro"}],
			["casa_rosa/vaso.png", Vector2(44, 549)], ["casa_rosa/comoda.png", Vector2(683, 140)], ["casa_rosa/cama_rosa.png", Vector2(880, 154)],
			# O lampião do quarto usa as camadas do lampião do Tonho, com o halo próprio da Rosa.
			["casa_tonho/lampiao_banquinho_apagado.png", Vector2(838, 202), "",
				{"luz": "lampiao_banquinho", "phase": 4, "halo": "casa_rosa/halo_lampiao", "halo_center": Vector2(854, 222)}],
			["casa_rosa/cabideiro_chapeu.png", Vector2(691, 505)], ["casa_rosa/vaso.png", Vector2(927, 556)]],
	},
	"casa_tonho": {
		"name": "Casa do Tonho",
		"backdrop": "fundo_casa_tonho_neutro.png", "margin": 8,
		"exit_map": "village", "exit_entry": "porta_casa_tonho",
		"door": [Vector2i(4, 10), Vector2i(5, 10)], "entry": Vector2i(4, 9),
		# Divisória da sala com a cozinha (x≈592–621), com passagem das linhas 4 a 8.
		"walls": [Vector2i(9, 3), Vector2i(9, 9)],
		"props": [["casa_tonho/violas_parede_tonho.png", Vector2(277, 45), "parede"], ["casa_tonho/tapete_trancado.png", Vector2(76, 513), "chao"],
			["casa_tonho/comoda.png", Vector2(68, 148)], ["casa_tonho/cadeira.png", Vector2(230, 189)],
			["casa_tonho/bau_partituras_tonho.png", Vector2(350, 166)], ["casa_tonho/vaso.png", Vector2(530, 152)],
			["casa_tonho/rede_tonho.png", Vector2(76, 457)],
			["casa_tonho/lampiao_banquinho_apagado.png", Vector2(47, 489), "", {"luz": "lampiao_banquinho", "phase": 0}],
			["casa_tonho/cabideiro_chapeu.png", Vector2(520, 479)], ["casa_tonho/pia.png", Vector2(676, 148)],
			["casa_tonho/fogao_lenha_tonho.png", Vector2(841, 95), "", {"luz": "fogao_tonho", "phase": 5}],
			["casa_tonho/cadeira.png", Vector2(765, 336)], ["casa_tonho/mesa_cozinha.png", Vector2(736, 368)],
			["casa_tonho/vaso.png", Vector2(895, 544)]],
	},
	# Ano 3 (21/12): a Pousada da Praça (térreo com recepção, padaria e café; os quartos em cima, pela
	# escada) e a Cooperativa do Vale, nas posições da prévia do Codex. "links": escadas para outro mapa
	# (a chegada fica em "arrive_cell"); "notices": avisos de texto (o quadro de pedidos).
	"pousada": {
		"name": "Pousada da Praça",
		"backdrop": "fundo_pousada_neutro.png", "margin": 8,
		"exit_map": "village", "exit_entry": "porta_pousada",
		"walls": [],
		"props": [["pousada/chaveiro_pousada.png", Vector2(465, 54), "parede"],
			["pousada/arandela_pousada_apagada.png", Vector2(419, 70), "parede", {"luz": "arandela_pousada", "phase": 0}],
			["pousada/arandela_pousada_apagada.png", Vector2(572, 70), "parede", {"luz": "arandela_pousada", "phase": 0}],
			["pousada/tapete_trancado.png", Vector2(432, 553), "chao"],
			# O forno da padaria fica aceso o dia todo.
			["pousada/forno_padaria_apagado.png", Vector2(51, 72), "", {"luz": "forno_padaria"}],
			["pousada/prateleira_paes_pousada.png", Vector2(182, 82)],
			["pousada/balcao_recepcao_pousada.png", Vector2(422, 223)], ["pousada/vitrine_padaria_pousada.png", Vector2(104, 302)],
			["pousada/cabideiro_chapeu.png", Vector2(811, 140)], ["pousada/vaso.png", Vector2(638, 244)],
			["pousada/cadeira_pousada.png", Vector2(164, 453)], ["pousada/mesa_cafe_pousada.png", Vector2(133, 492)],
			["pousada/cadeira_pousada.png", Vector2(89, 510)], ["pousada/cadeira_pousada.png", Vector2(239, 510)],
			["pousada/cadeira_pousada.png", Vector2(740, 453)], ["pousada/mesa_cafe_pousada.png", Vector2(709, 492)],
			["pousada/cadeira_pousada.png", Vector2(665, 510)], ["pousada/cadeira_pousada.png", Vector2(815, 510)],
			["pousada/vaso.png", Vector2(936, 568)], ["pousada/vaso.png", Vector2(48, 569)]],
		"shop": {"shop_id": "padaria", "name": "Padaria da Dona Nena", "cells": [Vector2i(6, 4), Vector2i(7, 4), Vector2i(8, 4), Vector2i(9, 4)]},
		"links": [{"name": "Escada", "cells": [Vector2i(14, 4)], "map": "pousada_quartos", "entry": "porta",
			"arrive": "escada", "arrive_cell": Vector2i(14, 5)}],
	},
	"pousada_quartos": {
		"name": "Pousada da Praça · quartos",
		"backdrop": "fundo_pousada_quartos_neutro.png", "margin": 8,
		"exit_map": "pousada", "exit_entry": "escada",
		"door": [Vector2i(14, 9)], "entry": Vector2i(13, 9),
		# Divisórias dos quartos (x≈340–355 e 667–682) e a parede do corredor (y≈483–500), com as três
		# passagens para o corredor.
		"walls": [Vector2i(5, 3), Vector2i(5, 4), Vector2i(5, 5), Vector2i(5, 6), Vector2i(10, 3), Vector2i(10, 4),
			Vector2i(10, 5), Vector2i(10, 6), Vector2i(1, 7), Vector2i(4, 7), Vector2i(5, 7), Vector2i(6, 7),
			Vector2i(9, 7), Vector2i(10, 7), Vector2i(11, 7), Vector2i(14, 7)],
		# Um abajur por quarto, cada um com o seu interruptor (fase diferente só para não piscarem juntos).
		"props": [["pousada/tapete_trancado.png", Vector2(94, 309), "chao"], ["pousada/tapete_oval.png", Vector2(429, 311), "chao"],
			["pousada/tapete_retalhos.png", Vector2(761, 310), "chao"],
			["pousada/cama_pousada.png", Vector2(61, 158)],
			["pousada/criado_abajur_pousada_apagado.png", Vector2(138, 191), "", {"luz": "abajur_pousada"}],
			["pousada/comoda.png", Vector2(201, 161)], ["pousada/mala_pousada.png", Vector2(250, 258)],
			["pousada/cama_terracota.png", Vector2(376, 158)],
			["pousada/criado_abajur_pousada_apagado.png", Vector2(492, 191), "", {"luz": "abajur_pousada"}],
			["pousada/cama_terracota.png", Vector2(573, 158)], ["pousada/mala_pousada.png", Vector2(377, 387)],
			["pousada/cama_verde.png", Vector2(708, 158)], ["pousada/cama_verde.png", Vector2(790, 158)],
			["pousada/criado_abajur_pousada_apagado.png", Vector2(875, 191), "", {"luz": "abajur_pousada"}],
			["pousada/mala_pousada.png", Vector2(714, 391)], ["pousada/cabideiro_chapeu.png", Vector2(941, 297)],
			["pousada/vaso.png", Vector2(53, 534)], ["pousada/vaso.png", Vector2(627, 518)]],
	},
	"cooperativa": {
		"name": "Cooperativa do Vale",
		"backdrop": "fundo_cooperativa_neutro.png", "margin": 8,
		"exit_map": "village", "exit_entry": "porta_cooperativa",
		"walls": [],
		"props": [["cooperativa/quadro_pedidos_cooperativa.png", Vector2(435, 42), "parede"],
			["cooperativa/lampiao_cooperativa_apagado.png", Vector2(347, 61), "parede", {"luz": "lampiao_cooperativa", "phase": 0}],
			["cooperativa/lampiao_cooperativa_apagado.png", Vector2(641, 61), "parede", {"luz": "lampiao_cooperativa", "phase": 6}],
			["cooperativa/pilha_caixotes_cooperativa.png", Vector2(58, 132)], ["cooperativa/sacos_graos_cooperativa.png", Vector2(860, 164)],
			["cooperativa/caixotes_cooperativa_fechados.png", Vector2(212, 201)],
			["cooperativa/mesa_registro_cooperativa.png", Vector2(668, 266)], ["cooperativa/sacos_graos_cooperativa.png", Vector2(62, 288)],
			["cooperativa/balanca_industrial_cooperativa.png", Vector2(233, 291)], ["cooperativa/pilha_caixotes_cooperativa.png", Vector2(810, 429)],
			["cooperativa/pilha_hortifruti_cooperativa.png", Vector2(88, 473)], ["cooperativa/caixotes_cooperativa_fechados.png", Vector2(747, 499)],
			["cooperativa/caixotes_cooperativa_laranjas.png", Vector2(235, 541)], ["cooperativa/sacos_graos_cooperativa.png", Vector2(827, 553)]],
		"notices": [{"name": "QuadroCooperativa", "display": "Quadro de pedidos", "cells": [Vector2i(7, 2), Vector2i(8, 2)],
			"text": "Quadro de pedidos da Cooperativa do Vale."}],
	},
	# Oficina da Joana (Codex, 22/12): a ferraria por dentro, 640×496 px de arte (10×8 células, a última
	# linha meio fora). Peças com a sombra no PNG, sem margem lateral: o canto é o do PNG e "base_y" diz
	# onde fica o pé (o resto embaixo é sombra). A forja acende enquanto a Joana trabalha; o balcão da
	# ferraria (encomendas de ferramenta) fica na bancada.
	"oficina_joana": {
		"name": "Ferraria da Joana",
		"backdrop": "fundo_oficina_joana.png", "size": Vector2i(10, 8),
		"exit_map": "village", "exit_entry": "porta_ferraria",
		"door": [Vector2i(4, 7), Vector2i(5, 7)], "entry": Vector2i(4, 6),
		"walls": [],
		"props": [["painel_oficina_joana.png", Vector2(282, 42), "parede"], ["tapete_oficina_joana.png", Vector2(204, 347), "chao"],
			["forja_oficina_joana.png", Vector2(3, 0), "", {"base_y": 195, "luz": "forja_joana"}],
			["bancada_oficina_joana.png", Vector2(153, 116), "", {"base_y": 80}],
			["barril_oficina_joana.png", Vector2(397, 116), "", {"base_y": 79}],
			["armario_oficina_joana.png", Vector2(490, 26), "", {"base_y": 170}],
			["carvao_oficina_joana.png", Vector2(16, 316), "", {"base_y": 74}],
			["lenha_oficina_joana.png", Vector2(493, 312), "", {"base_y": 74}],
			# A bigorna fica à direita da Joana (que trabalha na célula (3, 4)); ordena com ela, sem bloquear.
			["res://assets/characters/oficios/bigorna_joana_2x.png", Vector2(247, 254), "", {"livre": true}]],
		"shop": {"shop_id": "ferraria", "name": "Balcão da ferraria", "cells": [Vector2i(2, 3), Vector2i(3, 3)]},
	},
}
const DOOR: Array[Vector2i] = [Vector2i(7, 10), Vector2i(8, 10)]
const ENTRY := Vector2i(7, 9)

## Qual casa esta cena é (chave de LAYOUTS); a sala se monta ao entrar na árvore.
@export var home := ""
var home_id := ""
## Casa do Rafa: a luz vermelha da revelação (null nas outras casas).
var darkroom: Sprite2D
## Noites de revelação do Rafa (dias da semana de GameData.weekday) e o horário, em minutos.
const DARKROOM_WEEKDAYS := [2, 5]
const DARKROOM_HOURS := [1140, 1320]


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


## Meta "luz_modular" do InteriorLights para o móvel: o halo próprio ("halo_center", em px do fundo)
## vira posição a partir do canto do PNG (`png_corner`, também em px do fundo).
static func _light_spec(options: Dictionary, png_corner: Vector2) -> Dictionary:
	var spec := {"kind": String(options["luz"]), "phase": int(options.get("phase", 0))}
	if options.has("halo"):
		spec["halo"] = String(options["halo"])
		var halo_size := (load(ART + String(options["halo"]) + ".png") as Texture2D).get_size()
		spec["halo_at"] = Vector2(options["halo_center"]) - png_corner - halo_size / 2.0
	return spec


## Noite de revelação (23/12): nas noites de DARKROOM_WEEKDAYS, das 19h às 22h, o Rafa revela os filmes
## da semana e a luz vermelha do laboratório fica acesa.
static func darkroom_lit(day: int, minutes: int) -> bool:
	return GameData.weekday(day) in DARKROOM_WEEKDAYS and minutes >= DARKROOM_HOURS[0] and minutes < DARKROOM_HOURS[1]


func _on_time_for_darkroom(minutes: int) -> void:
	set_darkroom(darkroom_lit(GameState.day, minutes))


## Liga ou desliga a luz vermelha da revelação (Casa do Rafa), independente da hora e do clima.
func set_darkroom(on: bool) -> void:
	if darkroom != null:
		darkroom.visible = on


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
	var margin := float(layout.get("margin", 0))
	for prop: Array in layout["props"]:
		var path := String(prop[0])
		var texture := load(path if path.begins_with("res://") else ART + path) as Texture2D
		var corner: Vector2 = prop[1]
		var mode := String(prop[2]) if prop.size() > 2 else ""
		var options: Dictionary = prop[-1] if prop[-1] is Dictionary else {}
		# Parte útil do desenho (sem a sombra de contato da margem); é ela que bloqueia e ordena.
		var size := texture.get_size() - (Vector2(margin * 2.0, 10.0) if margin > 0.0 else Vector2.ZERO)
		if options.has("base_y"):
			size.y = float(options["base_y"])
		var sprite := Sprite2D.new()
		sprite.name = path.get_file().get_basename()
		sprite.texture = texture
		sprite.centered = false
		sprite.scale = Vector2(0.5, 0.5)
		if options.has("luz"):
			sprite.set_meta("luz_modular", _light_spec(options, corner - Vector2(margin, 0)))
		# "sobre": peça em cima de outro móvel (o vaso de rosas na mesinha); vai na base desse móvel,
		# logo depois dele, e não bloqueia nada a mais.
		if mode == "sobre":
			var under := props.get_node_or_null(String(options.get("sobre", "")))
			var base_y: float = (under as Sprite2D).position.y if under != null else (corner.y + size.y) * 0.5
			sprite.position = Vector2(corner.x * 0.5, base_y + 0.1)
			sprite.offset = Vector2(-margin, corner.y - base_y * 2.0)
			props.add_child(sprite)
			continue
		# Nó na base (ordem de profundidade com o jogador); o desenho sobe pelo offset.
		sprite.position = (corner + Vector2(0, size.y)) * 0.5
		sprite.offset = Vector2(-margin, -size.y)
		# Tapete e coisa pendurada na parede: na camada logo acima do fundo, atrás de tudo que está no
		# chão, e sem bloquear.
		if mode == "chao" or mode == "parede":
			rugs.add_child(sprite)
			continue
		if not options.get("livre", false):
			blocked.append_array(base_cells(corner, size))
		props.add_child(sprite)
	if layout.has("darkroom"):
		darkroom = Sprite2D.new()
		darkroom.name = "LuzVermelha"
		darkroom.texture = load(ART + String(layout["darkroom"]))
		darkroom.centered = false
		darkroom.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		var unshaded := CanvasItemMaterial.new()
		unshaded.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
		darkroom.material = unshaded
		darkroom.visible = false
		darkroom.z_index = 5
		art.add_child(darkroom)
		GameState.time_changed.connect(_on_time_for_darkroom)
		_on_time_for_darkroom(GameState.minutes)
	var door_cells: Array = layout.get("door", DOOR)
	var entry_cell: Vector2i = layout.get("entry", ENTRY)
	var arrivals: Array[Vector2i] = [entry_cell]
	for link: Dictionary in layout.get("links", []):
		arrivals.append(link["arrive_cell"])
	var room: Vector2i = layout.get("size", SIZE)
	for x in room.x:
		for y in room.y:
			var cell := Vector2i(x, y)
			ground_layer.set_cell(cell, 0, FLOOR)
			var wall := x == 0 or y <= 2 or x == room.x - 1 or y == room.y - 1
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
