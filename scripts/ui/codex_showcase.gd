## Vitrine "Arte nova" da Debug Room (19/12): toda a entrega do Codex de 16 a 19/12 na escala do jogo,
## animada, com troca de estação e de dia/noite. Abre pela alavanca "Arte nova"; pausa o jogo.
## Moradores novos (caminhada nas 4 direções), retratos e expressões, ofícios, gestos sociais, ações do
## jogador (foice e pesca), casas, abrigos, caminhão, interiores e móveis, itens, Ecos, interface,
## ambiente (fumaça, sino, bandeira, fauna), luzes noturnas, festas e clima. Da 2ª entrega de 19/12:
## cuidados dos animais, rotina e roupa do protagonista, casamento, ferramenta nova e conquistas,
## medalhas, portas, vento nas copas e lavouras, caminho de pedra e vistas das janelas por estação.
## 20/12: iscas de minhoca e de cupim e a margem de pedra do lago da mina; corte de árvores, mineração,
## colheita, descanso dos animais, ovos nos ninhos e pelagens.
## Teclas: ←/→ página, ↑/↓ seção, 1–4 estação, N dia/noite, Esc/Usar fecha.
class_name CodexShowcase
extends CanvasLayer

const SEASONS := ["spring", "summer", "autumn", "winter"]
const SEASON_NAMES := {"spring": "Primavera", "summer": "Verão", "autumn": "Outono", "winter": "Inverno"}
const VIEW := Vector2(640, 360)
const TOP := 64.0
const GAP := 12.0
const NIGHT_TINT := Color(0.32, 0.36, 0.62)

const NEW_NPCS := ["dita", "elias", "rafa", "marina", "valter"]
const LATER_NPCS := ["bia", "nena", "visitante_casal_a", "visitante_casal_b", "visitante_familia_mae",
	"visitante_familia_pai", "visitante_familia_crianca", "visitante_mochileiro", "pai_lina", "mae_lina"]
const EXPRESSION_NPCS := ["bia", "cida", "dita", "elias", "helena", "joana", "juca", "lina", "marina", "nena", "rafa",
	"rosa", "tiao", "tonho", "valter", "zeca"]
const EXPRESSIONS := ["felicidade", "tristeza", "surpresa", "irritacao", "vergonha"]
const SOCIAL_NPCS := ["tiao", "cida", "helena", "joana", "juca", "lina", "zeca", "rosa", "rosa_praia", "tonho", "bia",
	"dita", "elias", "marina", "nena", "rafa", "valter", "visitante_casal_a", "visitante_casal_b",
	"visitante_familia_mae", "visitante_familia_pai", "visitante_familia_crianca", "visitante_mochileiro"]
const GESTURES := ["cumprimentar", "conversar", "rir", "acenar"]
const GESTURE_FPS := [10.0, 9.0, 12.0, 9.0]
## [arquivo, fps] dos ofícios (16 quadros de 128×96).
const OFICIOS := [["tiao_horta", 6], ["cida_atendimento", 6], ["joana_forja", 12], ["helena_cha", 6], ["juca_moeda", 7],
	["lina_desenho", 8], ["zeca_pesca", 5], ["rosa_correcao", 8], ["tonho_viola", 10], ["bia_frasco", 8], ["dita_plaina", 9],
	["elias_caixote", 7], ["marina_binoculo", 6], ["nena_massa", 8], ["rafa_foto", 9], ["valter_vistoria", 8]]
const HOUSES := ["carpintaria", "casa_marina", "casa_rafa", "casa_elias", "posto_saude", "casa_rosa", "casa_tonho_ruina",
	"casa_tonho", "escola", "pousada", "cooperativa"]
## Nome da camada noturna → fachada.
const NIGHT_BUILDINGS := {"casa_fazenda": "buildings/casa_fazenda_2x", "casa": "buildings/casa_2x", "emporio": "buildings/emporio_2x",
	"ferraria": "buildings/ferraria_2x", "estabulo": "buildings/estabulo_2x", "estufa": "buildings/estufa_2x",
	"rancho_pesca": "buildings/rancho_pesca_2x", "coreto": "village/coreto_2x", "galinheiro": "buildings/galinheiro_2x",
	"curral": "buildings/curral_2x", "carpintaria": "buildings/carpintaria_2x", "casa_marina": "buildings/casa_marina_2x",
	"casa_rafa": "buildings/casa_rafa_2x", "casa_elias": "buildings/casa_elias_2x", "casa_rosa": "buildings/casa_rosa_2x",
	"casa_tonho": "buildings/casa_tonho_2x", "posto_saude": "buildings/posto_saude_2x", "escola": "buildings/escola_2x",
	"pousada": "buildings/pousada_2x", "cooperativa": "buildings/cooperativa_2x"}
const INTERIORS := ["carpintaria", "casa_marina", "casa_rafa", "casa_elias", "galinheiro", "curral", "posto_saude",
	"escola", "casa_rosa", "casa_tonho", "pousada", "pousada_quartos", "cooperativa"]
const FURNITURE := ["bancada_marceneiro_dita", "cavaletes_tabua_dita", "pilha_tabuas_dita", "cadeira_inacabada_dita",
	"serrote_parede_dita", "ferramentas_parede_dita", "mesa_microscopio_marina", "prateleira_mudas_marina",
	"quadro_borboletas_marina", "mala_marina", "cama_marina", "tapete_marina", "varal_fotos_rafa", "camera_tripe_rafa",
	"mesa_revelacao_rafa", "estante_albuns_rafa", "poltrona_rafa", "cama_rafa", "bancada_ferramentas_elias", "pneu_elias",
	"mapa_rodoviario_elias", "rede_elias", "fogareiro_elias", "cama_elias", "ninhos_galinheiro", "poleiro_galinheiro",
	"comedouro_galinheiro", "bebedouro_galinheiro", "baia_feno_curral", "baia_vazia_curral", "cocho_feno_curral",
	"cocho_vazio_curral", "monte_feno_curral", "balde_leite_curral", "tosquiador_curral", "maca_posto",
	"armario_remedios_posto", "balanca_posto", "biombo_posto", "mesa_ervas_posto", "carteira_escola",
	"carteira_caderno_escola", "estante_livros_escola", "quadro_negro_escola", "mapa_brasil_escola",
	"mesa_professora_escola", "escrivaninha_rosa", "cama_rosa", "poltrona_rosa", "mural_alunos_rosa",
	"violas_parede_tonho", "rede_tonho", "fogao_lenha_tonho", "bau_partituras_tonho", "balcao_recepcao_pousada",
	"chaveiro_pousada", "forno_padaria_pousada", "prateleira_paes_pousada", "vitrine_padaria_pousada",
	"mesa_cafe_pousada", "cadeira_pousada", "cama_pousada", "criado_abajur_pousada", "mala_pousada",
	"balanca_industrial_cooperativa", "pilha_caixotes_cooperativa", "quadro_pedidos_cooperativa",
	"pilha_hortifruti_cooperativa", "sacos_graos_cooperativa", "mesa_registro_cooperativa"]
const ITEMS := ["piaba", "cascudo", "mandi", "jundia", "dourado", "pacu", "piau", "truta", "curimbata", "bagre_cego",
	"enguia_luminosa", "tucunare_velho", "dourado_rei", "carpa_de_pedra", "peixe_eco", "bota_velha",
	"garrafa_com_bilhete", "moeda_antiga_1965", "cha_do_luar", "feno", "cafe_coado", "doce_de_leite", "madeira_de_lei", "farinha",
	"laranja", "foice"]
const FESTAS := ["barraca_primavera", "arco_flores", "quermesse_pescaria", "barraca_lagoa", "trofeu_pesca",
	"regata_canoas", "barraca_colheita", "arranjo_colheita", "festa_milho", "barraca_pinhao", "tacho_pinhao",
	"arraia_argolas"]
const EVENTOS := ["mutirao", "revoada", "estrelas_cadentes", "banho_rio", "pamonhada", "dia_aurora", "primeira_geada",
	"noite_causo"]

## Seções: [título, escala, entradas]. Entrada: {"p": caminho, "h"/"v": quadros, "rows": linhas mostradas lado a
## lado (cada uma anima as colunas), "fps", "label", "layers": camadas noturnas}.
var sections: Array = []
## Páginas montadas: [índice da seção, primeira entrada, última entrada + 1].
var pages: Array = []
var page := 0
var season := "spring"
var night := false
var stage: Node2D
var title_label: Label
var hint_label: Label
var animated: Array = []
var bases: Array[Sprite2D] = []
var overlays: Array[Sprite2D] = []
var _clock := 0.0


func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	var back := ColorRect.new()
	back.color = Color("#3d5a35")
	back.size = VIEW
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(back)
	stage = Node2D.new()
	stage.name = "Vitrine"
	add_child(stage)
	var ui := Control.new()
	ui.theme = UiFont.theme()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui)
	var bar := PanelContainer.new()
	bar.position = Vector2(8, 6)
	ui.add_child(bar)
	UiSkin.dress_panel(bar, true)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 0)
	bar.add_child(box)
	title_label = Label.new()
	title_label.add_theme_font_size_override("font_size", 11)
	title_label.add_theme_color_override("font_color", UiSkin.INK_TITLE)
	box.add_child(title_label)
	hint_label = Label.new()
	hint_label.text = "←/→ página · ↑/↓ seção · 1–4 estação · N dia/noite · A abertura · Esc fecha"
	hint_label.add_theme_font_size_override("font_size", 9)
	hint_label.add_theme_color_override("font_color", UiSkin.INK_SOFT)
	box.add_child(hint_label)
	sections = build_sections()
	pages = paginate()
	show_page(0)


func _exit_tree() -> void:
	if get_tree() != null:
		get_tree().paused = false


func open() -> void:
	visible = true
	get_tree().paused = true


## Toca a abertura (assinatura + Vale Verde) por cima da vitrine, sem ir para o menu.
func replay_opening() -> void:
	if get_node_or_null("Abertura") != null:
		return
	var holder := CanvasLayer.new()
	holder.name = "Abertura"
	holder.layer = 60
	holder.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(holder)
	var opening: Abertura = (load("res://scenes/ui/abertura.tscn") as PackedScene).instantiate()
	opening.go_to_menu = false
	opening.size = VIEW
	holder.add_child(opening)
	opening.finished.connect(holder.queue_free)


func close() -> void:
	get_tree().paused = false
	queue_free()


static func _path(rel: String) -> String:
	return "res://assets/%s.png" % rel


## Interiores modulares do Codex (22/12): fundos "_neutro" (o luar aparece com N) e as peças novas.
const MODULAR_ROOMS := ["cabana", "emporio", "casa_tiao", "casa_cida", "carpintaria", "casa_marina", "casa_rafa",
	"casa_elias", "posto_saude", "escola", "casa_rosa", "casa_tonho", "pousada", "pousada_quartos", "cooperativa",
	"galinheiro", "curral", "estufa"]
const MODULAR_PIECES := ["cama_cabana", "comoda_cabana", "fogao_cabana_apagado", "mesa_cabana", "bau_cabana",
	"tv_cabana", "utensilios_cabana", "vaso_esq_cabana", "vaso_dir_cabana", "tapete_cabana", "capacho_cabana",
	"balcao_emporio", "mercadorias_emporio", "estante_emporio", "vaso_esq_emporio", "vaso_dir_emporio",
	"tapete_emporio", "capacho_emporio", "forja_oficina_joana", "bancada_oficina_joana", "barril_oficina_joana",
	"armario_oficina_joana", "carvao_oficina_joana", "lenha_oficina_joana", "painel_oficina_joana",
	"tapete_oficina_joana"]


## Todas as seções da vitrine, na ordem em que aparecem.
static func build_sections() -> Array:
	var out: Array = []
	var walk := func(ids: Array) -> Array:
		return ids.map(func(id: String) -> Dictionary:
			return {"p": _path("characters/npc_" + id), "h": 2, "v": 4, "rows": [0, 1, 2, 3], "fps": 4.0, "label": id})
	out.append(["Moradores novos do Ano 1 (caminhada)", 0.5, walk.call(NEW_NPCS)])
	out.append(["Ano 2, Ano 3 e visitantes (caminhada)", 0.5, walk.call(LATER_NPCS)])
	var portraits: Array = []
	for id: String in NEW_NPCS + LATER_NPCS + ["aurora", "aurora_jovem", "bastiao"]:
		portraits.append({"p": _path("ui/retrato_" + id), "label": id.replace("visitante_", "")})
	out.append(["Retratos novos (48 px, como na ficha)", 1.5, portraits])
	# 21/12: o aceno dos pais da Lina (Festa da Colheita) e a turma da Rosa (Aula de campo).
	var guests: Array = [{"p": _path("characters/npc_pai_lina_aceno"), "label": "pai da Lina: aceno"},
		{"p": _path("characters/npc_mae_lina_aceno"), "label": "mãe da Lina: aceno"}]
	for i in range(1, 5):
		guests.append({"p": _path("characters/npc_turma_rosa_0%d" % i), "label": "turma da Rosa %d" % i})
	out.append(["Pais da Lina e turma da Rosa", 0.5, guests])
	# 22/12: a assinatura pessoal (independente do jogo) e a abertura do Vale Verde. A tecla A toca as
	# duas de novo, por cima da vitrine.
	out.append(["Assinatura Marcos Bento (A: rever a abertura)", 0.5, [
		{"p": "res://assets/marca_pessoal/mb_simbolo_anim.png", "label": "MB se desenhando (8 quadros)"},
		{"p": "res://assets/marca_pessoal/mb_simbolo.png", "label": "MB parado"},
		{"p": "res://assets/marca_pessoal/marcos_bento_apresenta.png", "label": "apresenta"},
		{"p": "res://assets/marca_pessoal/marcos_bento.png", "label": "créditos"}]])
	out.append(["Abertura do Vale Verde e título (A: rever)", 0.5, [
		{"p": "res://assets/ui/abertura/muda_anim.png", "label": "muda brotando (8 quadros)"},
		{"p": "res://assets/ui/logo_titulo.png", "label": "título (no menu, 240×80)"}]])
	var expressions: Array = []
	for id: String in EXPRESSION_NPCS:
		var faces: Array = [_path("ui/retrato_" + id)]
		for e: String in EXPRESSIONS:
			faces.append(_path("ui/expressoes/retrato_%s_%s" % [id, e]))
		expressions.append({"strip": faces, "label": "%s: neutro, felicidade, tristeza, surpresa, irritação, vergonha" % id})
	out.append(["Retratos emocionais", 1.0, expressions])
	out.append(["Ofícios da vila", 0.5, OFICIOS.map(func(o: Array) -> Dictionary:
		return {"p": _path("characters/oficios/%s_2x" % o[0]), "h": 16, "v": 1, "rows": [0], "fps": float(o[1]), "label": o[0]})
		+ [{"p": _path("characters/oficios/bigorna_joana_2x"), "label": "bigorna_joana"}]])
	var socials: Array = []
	for id: String in SOCIAL_NPCS:
		socials.append({"p": _path("characters/sociais/social_" + id), "h": 12, "v": 16, "rows": [0, 4, 8, 12], "fps": 10.0,
			"label": "%s: cumprimentar, conversar, rir, acenar" % id.replace("visitante_", "")})
	out.append(["Gestos sociais (de frente)", 0.5, socials])
	var actions: Array = [{"p": _path("characters/acoes/foice"), "h": 4, "v": 12, "rows": [0, 1, 2, 3], "fps": 8.0, "label": "foice: 4 direções"},
		{"p": _path("characters/acoes/foice"), "h": 4, "v": 12, "rows": [0, 4, 8], "fps": 8.0, "label": "foice: comum, azulada, dourada"}]
	for sheet: Array in [["pesca_lancamento", 12.0], ["pesca_espera", 5.0], ["pesca_fisgada", 15.0], ["pesca_recolhimento", 10.0]]:
		actions.append({"p": _path("characters/acoes/" + sheet[0]), "h": 8, "v": 16, "rows": [0, 1, 2, 3], "fps": sheet[1], "label": sheet[0] + ": 4 direções"})
		actions.append({"p": _path("characters/acoes/" + sheet[0]), "h": 8, "v": 16, "rows": [0, 4, 8, 12], "fps": sheet[1], "label": sheet[0] + ": comum, bambu, fibra, mestre"})
	out.append(["Ações do jogador: foice e pesca", 0.5, actions])
	var houses: Array = HOUSES.map(func(h: String) -> Dictionary: return {"p": _path("buildings/%s_2x" % h), "label": h})
	houses += [{"p": _path("buildings/patio_escola_2x"), "label": "patio_escola"},
		{"p": _path("buildings/escola_base_anim_2x"), "label": "escola_base_anim"},
		{"p": _path("buildings/placa_vila_2x"), "label": "placa_vila"},
		{"p": _path("buildings/mesa_pousada_cafe"), "label": "mesa_cafe"}, {"p": _path("buildings/mesa_pousada_flores"), "label": "mesa_flores"},
		{"p": _path("buildings/caixotes_cooperativa_fechados"), "label": "caixotes"}, {"p": _path("buildings/caixotes_cooperativa_laranjas"), "label": "laranjas"}]
	out.append(["Casas e prédios novos (1–4 troca a estação)", 0.5, houses])
	out.append(["Abrigos e o caminhão do Elias", 0.5, ["galinheiro_ruina", "galinheiro", "curral_ruina", "curral",
		"caminhao_elias", "caminhao_elias_lado", "caminhao_elias_garagem"].map(func(h: String) -> Dictionary:
			return {"p": _path("buildings/%s_2x" % h), "label": h})])
	out.append(["Interiores (fundos reduzidos)", 0.16, INTERIORS.map(func(i: String) -> Dictionary:
		return {"p": _path("interior/fundo_%s_2x" % i), "label": i})])
	var furniture: Array = FURNITURE.map(func(f: String) -> Dictionary: return {"p": _path("interior/" + f), "label": f})
	furniture.append({"p": _path("interior/aquario_marina_anim"), "h": 8, "v": 6, "frames": 48, "fps": 12.5, "label": "aquario_marina_anim"})
	furniture.append({"p": _path("interior/bebedouro_galinheiro_anim"), "h": 8, "v": 1, "rows": [0], "fps": 6.0, "label": "bebedouro_anim"})
	out.append(["Móveis dos interiores", 0.5, furniture])
	out.append(["Itens novos (48 px)", 1.5, ITEMS.map(func(i: String) -> Dictionary: return {"p": _path("items/" + i), "label": i})])
	out.append(["Cenas de Eco (1280×720 reduzidas)", 0.22, ["chafariz", "semente", "livro", "banco", "lampiao", "mapa", "caderno",
		"pedra_mae"].map(func(e: String) -> Dictionary: return {"p": _path("ecos/eco_" + e), "label": e})])
	out.append(["Interface do Diário e moldura do Eco", 1.0, [{"p": _path("ui/aba_jornal"), "label": "aba_jornal"},
		{"p": _path("ui/aba_moradores"), "label": "aba_moradores"}, {"p": _path("ui/aba_ecos"), "label": "aba_ecos"},
		{"p": _path("ui/selo_candidato"), "label": "selo"}, {"p": _path("ui/icone_alergia"), "label": "alergia"},
		{"p": _path("ui/moldura_eco"), "k": 0.25, "label": "moldura_eco"}]])
	out.append(["Ambiente: chaminés, fachadas e fauna", 0.5, [
		{"p": _path("fx/fumaca_chamine_anim_2x"), "h": 32, "v": 1, "rows": [0], "fps": 10.0, "label": "fumaça"},
		{"p": _path("fx/fumaca_ferraria_anim_2x"), "h": 32, "v": 1, "rows": [0], "fps": 10.0, "label": "fumaça ferraria"},
		{"p": _path("fx/brasa_ferraria_anim_2x"), "h": 16, "v": 1, "rows": [0], "fps": 10.0, "label": "brasa"},
		{"p": _path("fx/lanterna_cooperativa_anim_2x"), "h": 16, "v": 1, "rows": [0], "fps": 10.0, "label": "lanterna"},
		{"p": _path("fx/bandeira_escola_anim_2x"), "h": 16, "v": 1, "rows": [0], "fps": 10.0, "label": "bandeira"},
		{"p": _path("fx/sino_escola_anim_2x"), "h": 16, "v": 1, "rows": [0], "fps": 10.0, "label": "sino"},
		{"p": _path("fx/noturno/cintilacao_lanterna_anim_2x"), "h": 16, "v": 1, "rows": [0], "fps": 8.0, "label": "cintilação"},
		{"p": _path("fx/noturno/lanterna_parede_2x"), "label": "lanterna_parede"}, {"p": _path("fx/noturno/luz_soleira_2x"), "label": "luz_soleira"},
		{"p": _path("fx/passaro_azul_anim_2x"), "h": 4, "v": 4, "rows": [0, 1, 2, 3], "fps": 8.0, "label": "pássaro azul: voo, pouso, passo, decolagem"},
		{"p": _path("fx/pardal_anim_2x"), "h": 4, "v": 4, "rows": [0, 1, 2, 3], "fps": 8.0, "label": "pardal"},
		{"p": _path("fx/esquilo_anim_2x"), "h": 4, "v": 4, "rows": [0, 1, 2, 3], "fps": 6.0, "label": "esquilo: descanso, corrida, come, fareja"},
		{"p": _path("fx/vaga_lume_anim_2x"), "h": 4, "v": 4, "frames": 16, "fps": 6.0, "label": "vaga-lume"}]])
	var lit: Array = []
	for id: String in NIGHT_BUILDINGS:
		var layers: Array = []
		if ResourceLoader.exists(_path("fx/noturno/janelas_%s_2x" % id)):
			layers.append(_path("fx/noturno/janelas_%s_2x" % id))
		layers.append(_path("fx/noturno/entrada_%s_2x" % id))
		lit.append({"p": _path(NIGHT_BUILDINGS[id]), "layers": layers, "label": id})
	out.append(["Luzes noturnas (N liga a noite)", 0.5, lit])
	var festas: Array = FESTAS.map(func(f: String) -> Dictionary: return {"p": _path("village/festas/%s_2x" % f), "label": f})
	for season_id: String in ["primavera", "lagoa", "colheita", "pinhao"]:
		festas.append({"p": _path("village/festas/varal_%s_anim_2x" % season_id), "h": 4, "v": 1, "rows": [0], "fps": 5.0, "label": "varal " + season_id})
	festas += EVENTOS.map(func(e: String) -> Dictionary: return {"p": _path("village/festas/%s_2x" % e), "label": e})
	out.append(["Festas da vila e eventos menores", 0.5, festas])
	var clima: Array = []
	for poca: Array in [["poca_larga_anim", 12], ["poca_trilha_anim", 12], ["poca_curva_anim", 12], ["poca_folha_anim", 12],
			["respingo_chuva_anim", 5], ["respingo_tempestade_anim", 5], ["folha_ouro_anim", 12], ["folha_cobre_anim", 12],
			["folha_verde_anim", 12], ["petala_rosa_anim", 12]]:
		clima.append({"p": _path("fx/clima/%s_2x" % poca[0]), "h": poca[1], "v": 1, "rows": [0], "fps": 10.0, "label": poca[0]})
	clima += ["neve_muro", "neve_capim", "neve_pedras", "neve_degelo"].map(func(n: String) -> Dictionary:
		return {"p": _path("fx/clima/%s_2x" % n), "label": n})
	out.append(["Clima: poças, respingos, folhas e neve", 0.5, clima])
	# ---- 2ª entrega de 19/12 ----
	var care: Array = []
	for kind: String in AnimalVisual.CARE_NAMES:
		var animal: String = AnimalVisual.CARE_NAMES[kind]
		for action: String in ["alimentacao", "carinho"]:
			care.append({"p": _path("animals/cuidados/%s_%s" % [animal, action]), "h": 16, "v": 1, "rows": [0], "fps": 10.0, "label": "%s %s" % [animal, action]})
		care.append({"p": _path("animals/cuidados/%s_alimento" % animal), "label": animal + " alimento"})
	care.append({"p": _path("animals/cuidados/coracao_carinho"), "h": 16, "v": 1, "rows": [0], "fps": 10.0, "label": "coração"})
	out.append(["Cuidados dos animais (comer e carinho)", 0.5, care])
	var routine: Array = []
	for sheet: Array in [["dormir", 24, 1], ["acordar", 32, 1]]:
		routine.append({"p": _path("characters/acoes/" + sheet[0]), "h": sheet[1], "v": 1, "rows": [0], "fps": 10.0, "label": sheet[0] + " (1–4 estação)"})
	for sheet: String in ["comer", "beber"]:
		routine.append({"p": _path("characters/acoes/" + sheet), "h": 24, "v": 4, "rows": [0, 1, 2, 3], "fps": 10.0, "label": sheet + ": 4 direções"})
	routine.append({"p": _path("characters/jogador"), "h": 6, "v": 4, "rows": [0, 1, 2, 3], "fps": 6.0, "label": "jogador (1–4 troca a roupa)"})
	out.append(["Rotina e roupa do protagonista", 0.5, routine])
	var couples: Array = []
	for partner: String in ["helena", "joana", "elias", "rafa", "marina"]:
		couples.append({"p": _path("characters/romance/casal_" + partner), "h": 20, "v": 5, "rows": [0, 1, 2], "fps": 10.0, "label": partner + ": flores, abraço, pedido"})
		couples.append({"p": _path("characters/romance/casal_" + partner), "h": 20, "v": 5, "rows": [3, 4], "fps": 10.0, "label": partner + ": cerimônia, beijo"})
	for extra: Array in [["tiao_celebrante", 20], ["lina_petalas", 20], ["cida_lenco", 20], ["chuva_petalas", 20], ["chuva_arroz", 20]]:
		couples.append({"p": _path("characters/romance/" + extra[0]), "h": extra[1], "v": 1, "rows": [0], "fps": 10.0, "label": extra[0]})
	out.append(["Casamento e romance", 0.5, couples])
	var progress: Array = []
	for upgrade: String in ["hoe_2", "hoe_3", "watering_can_2", "watering_can_3", "pickaxe_2", "pickaxe_3", "fishing_rod_2", "fishing_rod_3", "fishing_rod_4"]:
		progress.append({"p": _path("fx/progresso/evolucao_" + upgrade), "h": 24, "v": 1, "rows": [0], "fps": 15.0, "label": upgrade})
	for achievement_id: String in GameData.ACHIEVEMENTS:
		progress.append({"p": _path("fx/progresso/conquista_" + achievement_id), "h": 24, "v": 1, "rows": [0], "fps": 15.0, "label": achievement_id})
	out.append(["Ferramenta nova e conquistas", 0.5, progress])
	out.append(["Medalhas do Diário", 0.5, GameData.ACHIEVEMENTS.keys().map(func(a: String) -> Dictionary:
		return {"p": _path("fx/progresso/medalha_" + a), "label": a})])
	var doors: Array = []
	for door: String in BuildingFx.DOORS.keys() + ["ferraria", "lavrada"]:
		doors.append({"p": _path("buildings/portas/porta_%s_2x" % door), "h": 12, "v": 2, "rows": [0, 1], "fps": 16.0, "k": 0.25 if door == "lavrada" else 0.5, "label": door + ": abre, fecha"})
	out.append(["Portas (abre e fecha)", 0.5, doors])
	var wind: Array = []
	for kind: String in ["g1", "g2", "m", "p", "broto"]:
		for season_id: String in ["", "_inverno"]:
			wind.append({"p": _path("farm/vento/copa_%s_2x%s_vento" % [kind, season_id]), "h": 8, "v": 6, "frames": 48, "fps": 8.0, "label": kind + season_id + ": brisa e rajada"})
	for crop_id: String in ["carrot", "corn", "tomato", "sunflower", "pumpkin", "strawberry", "potato", "chili"]:
		var stages := GameData.get_crop(crop_id).stage_count if GameData.get_crop(crop_id) != null else 4
		wind.append({"p": _path("crops/vento/%s_stages_2x_vento" % crop_id), "h": 24, "v": stages * 2, "rows": [stages - 1, stages * 2 - 1], "fps": 8.0, "label": crop_id + ": madura, brisa e rajada"})
	out.append(["Vento nas copas e lavouras", 0.5, wind])
	out.append(["Caminho de pedra por estação", 0.25, [{"p": _path("tilesets/caminho_32_2x"), "label": "primavera e verão"},
		{"p": _path("tilesets/caminho_32_2x_outono"), "label": "outono"}, {"p": _path("tilesets/caminho_32_2x_inverno"), "label": "inverno"}]])
	var views: Array = []
	for base: String in ["fundo_quarto", "fundo_emporio", "fundo_casa_tiao_v3_2x", "fundo_casa_marina_2x", "fundo_escola_2x"]:
		for season_id: String in ["_verao", "_outono", "_inverno"]:
			views.append({"p": _path("interior/vistas/%s%s" % [base, season_id]), "k": 0.18 if base.ends_with("_2x") else 0.36, "label": base.trim_prefix("fundo_") + season_id})
	out.append(["Vistas das janelas por estação", 0.36, views])
	# 20/12: pedido do Pacote Águas (iscas da lagoa e da pedreira e margem de pedra do lago da mina).
	out.append(["Águas: iscas e lago da mina (20/12)", 1.5, [{"p": _path("items/isca_minhoca"), "label": "isca_minhoca (lagoa)"},
		{"p": _path("items/isca_cupim"), "label": "isca_cupim (pedreira)"}, {"p": _path("items/bait"), "label": "bait (todas)"},
		{"p": _path("items/isca_riacho"), "label": "isca_riacho"}, {"p": _path("items/isca_rara"), "label": "isca_rara"}]])
	out.append(["Margem da água: lagoa e lago da mina (20/12)", 0.25, [{"p": _path("tilesets/agua_rasa_32_2x"), "label": "agua_rasa_32 (lagoa, poço)"},
		{"p": _path("tilesets/agua_mina_32_2x"), "label": "agua_mina_32 (lago subterrâneo, andar 15+)"}]])
	# 20/12 (2ª instalação): corte de árvores, mineração, colheita, descanso, ninhos e pelagens.
	var falls: Array = []
	for kind: String in ["g1", "g2", "m", "p"]:
		for season_id: String in ["primavera", "verao", "outono", "inverno"]:
			for side: String in ["dir", "esq"]:
				falls.append({"p": _path("fx/corte_arvores/queda_%s_%s_%s_2x" % [kind, season_id, side]), "h": 5, "v": 4, "frames": 20, "fps": 25.0,
					"label": "%s %s %s" % [kind, season_id, side]})
	out.append(["Corte de árvores: queda (4 tipos, 4 estações, 2 lados)", 0.5, falls])
	var chop: Array = []
	for i in range(1, 4):
		chop.append({"p": _path("fx/corte_arvores/lascas_%d_2x" % i), "h": 4, "v": 4, "frames": 16, "fps": 25.0, "label": "lascas %d" % i})
	for season_id: String in ["primavera", "verao", "outono", "inverno"]:
		chop.append({"p": _path("fx/corte_arvores/copa_%s_2x" % season_id), "h": 6, "v": 5, "frames": 30, "fps": 25.0, "label": "copa " + season_id})
	for ground_id: String in ["terra", "neve"]:
		chop.append({"p": _path("fx/corte_arvores/impacto_%s_2x" % ground_id), "h": 4, "v": 4, "frames": 16, "fps": 25.0, "label": "impacto " + ground_id})
	out.append(["Corte de árvores: lascas, copa e impacto", 0.5, chop])
	var mining: Array = []
	for i in range(1, 4):
		mining.append({"p": _path("fx/mineracao/faiscas_%d_2x" % i), "h": 4, "v": 2, "frames": 8, "fps": 20.0, "label": "faíscas %d" % i})
	for material: String in MiningFx.FRAGMENTS:
		mining.append({"p": _path("fx/mineracao/fragmentos_%s_2x" % material), "h": 4, "v": 4, "frames": 16, "fps": 20.0, "label": "fragmentos " + material})
	mining.append({"p": _path("fx/mineracao/poeira_2x"), "h": 4, "v": 4, "frames": 16, "fps": 20.0, "label": "poeira"})
	for rock: String in ["stone", "copper", "iron", "quartz"]:
		mining.append({"p": _path("fx/mineracao/rachaduras_pedreira_%s_2x" % rock), "h": 4, "v": 3, "rows": [0, 1, 2], "fps": 2.0, "label": "rachaduras " + rock + " (3 formas)"})
	mining.append({"p": _path("fx/mineracao/rachaduras_mina_2x"), "h": 4, "v": 3, "rows": [0, 1, 2], "fps": 2.0, "k": 1.0, "label": "rachaduras da mina"})
	out.append(["Mineração: golpe, rachaduras e poeira", 0.5, mining])
	var breaks: Array = []
	for rock: String in ["stone", "copper", "iron", "quartz"]:
		breaks.append({"p": _path("fx/mineracao/quebra_pedreira_%s_2x" % rock), "h": 4, "v": 4, "frames": 16, "fps": 20.0, "k": 0.22, "label": "pedreira " + rock})
	for rock: String in ["stone_1", "stone_2", "stone_3", "stone_4", "copper", "copper_2", "copper_3", "iron", "gold", "geode",
			"amethyst", "emerald", "ruby", "glow", "diamond"]:
		breaks.append({"p": _path("fx/mineracao/quebra_mina_%s_2x" % rock), "h": 4, "v": 4, "frames": 16, "fps": 20.0, "label": "mina " + rock})
	out.append(["Mineração: as 19 quebras", 0.5, breaks])
	var harvest: Array = []
	for crop_id: String in ["carrot", "cassava", "garlic", "peanut", "potato", "sweet_potato", "turnip", "broccoli", "cauliflower", "kale",
			"lettuce", "spinach", "pumpkin", "watermelon", "tomato", "pineapple", "carnation", "daisy", "sunflower", "corn",
			"passion_fruit", "winter_strawberry", "chili", "green_bean", "okra", "strawberry"]:
		harvest.append({"p": _path("fx/colheita/retirada_%s_2x" % crop_id), "h": 4, "v": 4, "frames": 16, "fps": 20.0, "label": crop_id})
		harvest.append({"p": _path("fx/colheita/particulas_%s_2x" % crop_id), "h": 4, "v": 4, "frames": 16, "fps": 20.0, "label": "partículas"})
	for extra: String in ["torroes_1", "torroes_2", "torroes_3", "folhas_1", "folhas_2", "folhas_3"]:
		harvest.append({"p": _path("fx/colheita/%s_2x" % extra), "h": 4, "v": 4, "frames": 16, "fps": 20.0, "label": extra})
	out.append(["Colheita das 26 culturas", 0.5, harvest])
	var rest: Array = []
	for kind: String in AnimalVisual.CARE_NAMES:
		var animal: String = AnimalVisual.CARE_NAMES[kind]
		rest.append({"p": _path("animals/descanso/%s_deitar" % animal), "h": 12, "v": 1, "rows": [0], "fps": 9.0, "label": animal + " deitar"})
		rest.append({"p": _path("animals/descanso/%s_dormir" % animal), "h": 16, "v": 1, "rows": [0], "fps": 6.0, "label": "dormir"})
		rest.append({"p": _path("animals/descanso/%s_despertar" % animal), "h": 12, "v": 1, "rows": [0], "fps": 9.0, "label": "despertar"})
	rest.append({"p": _path("interior/ovos_ninhos_galinheiro_2x"), "h": 4, "v": 2, "frames": 8, "fps": 1.5, "label": "ovos nos ninhos (egg, egg_large)"})
	out.append(["Descanso dos animais e ovos nos ninhos", 0.5, rest])
	var coats: Array = []
	for kind: String in GameData.ANIMAL_COATS:
		var animal: String = AnimalVisual.CARE_NAMES[kind]
		coats.append({"p": _path("animals/" + animal), "h": 4, "v": 1, "rows": [0], "fps": 6.0, "label": animal + " (de sempre)"})
		for coat: String in GameData.ANIMAL_COATS[kind]:
			coats.append({"p": _path("animals/pelagens/%s/%s" % [coat, animal]), "h": 4, "v": 1, "rows": [0], "fps": 6.0, "label": coat})
	out.append(["Pelagens e plumagens (sorteadas ao chegar)", 0.5, coats])
	# 20/12 (3ª instalação): ilustrações 1280×720 em miniatura (no jogo, tela cheia).
	var loading: Array = []
	for file: String in ["farm", "house", "road", "village_inicial", "village_chafariz", "village", "shop", "quarry_fechada", "quarry", "mine"]:
		loading.append({"p": _path("ui/carregamento/" + file), "k": 0.25, "label": file})
	out.append(["Telas de carregamento (e fotos do Rafa)", 0.5, loading])
	var seasons_art: Array = []
	for file: String in ["vale_primavera", "vale_verao", "vale_outono", "vale_inverno"]:
		seasons_art.append({"p": _path("ui/transicoes/" + file), "k": 0.25, "label": file})
	for festival_id: String in GameData.FESTIVAL_PICTURES:
		for file: String in GameData.FESTIVAL_PICTURES[festival_id]:
			seasons_art.append({"p": _path("ui/festivais/" + file), "k": 0.25, "label": "festa: " + file})
	out.append(["Viradas de estação e festas", 0.5, seasons_art])
	var romance: Array = []
	for npc_id: String in GameData.MARRIAGE_CANDIDATES:
		for hearts: int in [2, 4, 6, 8]:
			romance.append({"p": _path("ui/romance/%s_%d" % [npc_id, hearts]), "k": 0.25, "label": "%s %d♥" % [npc_id, hearts]})
	out.append(["Cenas de romance (antes da fala de coração)", 0.5, romance])
	# Retratos HD 96×96 (busto no diálogo; 48 px no Diário).
	var hd_ids := ["tiao", "lina", "cida", "helena", "zeca", "joana", "juca", "rosa", "tonho", "dita", "marina", "elias", "rafa",
		"bia", "nena", "valter", "jogador"]
	var seasonal: Array = []
	for id: String in hd_ids:
		for suffix: String in ["", "_verao", "_outono", "_inverno"]:
			seasonal.append({"p": _path("ui/retratos_hd/retrato_%s%s" % [id, suffix]), "label": id + suffix})
	out.append(["Retratos HD nas 4 estações", 0.5, seasonal])
	var expressions_hd: Array = []
	for id: String in hd_ids:
		for emotion: String in ["felicidade", "tristeza", "surpresa", "irritacao", "vergonha"]:
			expressions_hd.append({"p": _path("ui/expressoes_hd/retrato_%s_%s" % [id, emotion]), "label": "%s %s" % [id, emotion]})
	for suffix: String in ["_verao", "_outono", "_inverno"]:
		for emotion: String in ["felicidade", "tristeza", "surpresa", "irritacao", "vergonha"]:
			expressions_hd.append({"p": _path("ui/expressoes_hd/retrato_jogador%s_%s" % [suffix, emotion]), "label": "jogador%s %s" % [suffix, emotion]})
	out.append(["Expressões HD", 0.5, expressions_hd])
	var extra_hd: Array = []
	for id: String in ["aurora_jovem", "aurora", "bastiao", "visitante_casal_a", "visitante_casal_b", "visitante_familia_mae",
			"visitante_familia_pai", "visitante_familia_crianca", "visitante_mochileiro"]:
		extra_hd.append({"p": _path("ui/retratos_hd/retrato_" + id), "label": id})
	for npc_id: String in GameData.MARRIAGE_CANDIDATES:
		for mood: String in GameData.WEDDING_MOODS:
			extra_hd.append({"p": _path("ui/casamento/hd/retrato_%s_%s" % [npc_id, mood]), "label": "%s %s" % [npc_id, mood]})
			extra_hd.append({"p": _path("ui/casamento/retrato_%s_%s" % [npc_id, mood]), "k": 1.0, "label": "32px"})
	out.append(["Ecos, visitantes e cerimônia (HD e 32px)", 0.5, extra_hd])
	# 20/12 (5ª instalação): pegadas, silo, caderno da Marina e luz da noite.
	var prints: Array = []
	for kind: String in ["bota", "cavalo", "vaca", "porco", "ovelha", "cao", "gato", "galinha", "esquilo", "passaro"]:
		for surface: String in ["neve", "lama", "areia"]:
			var tex_path := _path("fx/pegadas/pegada_%s_%s_2x" % [kind, surface])
			var rows := 8 if kind in ["bota", "galinha", "passaro"] else 16
			prints.append({"p": tex_path, "h": 16, "v": rows, "rows": [0], "fps": 12.0, "label": "%s %s" % [kind, surface]})
	out.append(["Pegadas (neve, lama, areia)", 0.5, prints])
	out.append(["Silo do curral (vazio, pouco, médio, cheio)", 0.5, [
		{"p": _path("buildings/silo_curral_escotilha_2x"), "h": 8, "v": 4, "rows": [0, 1, 2, 3], "fps": 6.0, "label": "escotilha do curral"},
		{"p": _path("buildings/silo_feno_escotilha_2x"), "h": 8, "v": 4, "rows": [0, 3], "fps": 6.0, "label": "silo avulso"},
		{"p": _path("buildings/silo_feno_2x"), "label": "silo"}, {"p": _path("buildings/silo_feno_2x_inverno"), "label": "inverno"}]])
	var notebook: Array = [{"p": _path("ui/caderno_marina/caderno"), "k": 0.25, "label": "caderno (no jogo: Diário › Coleções ou conversa com a Marina)"}]
	for fish_id: String in GameData.FISH:
		notebook.append({"p": _path("ui/caderno_marina/peixes/" + fish_id), "k": 0.2, "label": fish_id})
	for b: Dictionary in GameData.CADERNO_BUTTERFLIES:
		notebook.append({"p": _path("ui/caderno_marina/borboletas/" + String(b["id"])), "k": 0.2, "label": b["id"]})
	out.append(["Caderno da Marina", 0.5, notebook])
	var flames: Array = []
	for kind: String in InteriorLights.SOURCES:
		flames.append({"p": _path("interior/iluminacao/acesos/%s_2x" % kind), "h": 4, "v": 4, "frames": 16, "fps": 10.0, "label": kind + " aceso"})
		if ResourceLoader.exists(_path("interior/iluminacao/apagados/%s_2x" % kind)):
			flames.append({"p": _path("interior/iluminacao/apagados/%s_2x" % kind), "label": "apagado"})
	out.append(["Luz da noite: chamas acesas e apagadas", 1.0, flames])
	var moonlit: Array = []
	for base: String in ["fundo_quarto", "fundo_emporio", "fundo_casa_cida_v3_2x", "fundo_casa_tonho_2x", "fundo_curral_2x", "fundo_escola_2x"]:
		moonlit.append({"p": _path("interior/" + base), "k": 0.25, "layers": [_path("interior/iluminacao/janelas/" + base)], "label": base + " (luar à noite: N)"})
	out.append(["Luar pelas janelas (aperte N)", 0.5, moonlit])
	# 20/12 (6ª instalação): reações, capítulos, ícones da reprodução e expressões por estação.
	var bubbles: Array = []
	for kind: String in ReactionBubble.KINDS:
		bubbles.append({"p": _path("fx/reacoes/" + kind), "h": 16, "v": 1, "frames": 16, "fps": 10.0, "label": kind})
	out.append(["Balões de reação (a 0,5 sobre o morador)", 1.0, bubbles])
	var chapters: Array = []
	for chapter: Dictionary in GameData.CHAPTERS:
		chapters.append({"p": _path("ui/capitulos/" + String(chapter["id"])), "k": 0.2, "label": chapter["title"]})
	out.append(["Encerramentos de capítulo", 0.5, chapters])
	var icons: Array = []
	for icon: String in ["items/maca", "items/acucar", "items/erva_do_amor", "items/maca_do_amor", "ui/sexo_macho", "ui/sexo_femea"]:
		icons.append({"p": _path(icon), "k": 1.0, "label": icon.get_file()})
	out.append(["Reprodução: ícones (escala nativa)", 1.0, icons])
	var seasonal_faces: Array = []
	for season: String in ["verao", "outono", "inverno"]:
		for emotion: String in ["felicidade", "tristeza", "surpresa", "irritacao", "vergonha"]:
			seasonal_faces.append({"p": _path("ui/expressoes_hd/retrato_tiao_%s_%s" % [season, emotion]), "k": 0.5, "label": "%s %s" % [season, emotion]})
	out.append(["Expressões HD por estação (Seu Tião; os 16 têm)", 0.5, seasonal_faces])
	out.append(["Quadro de campeões do Empório (escala nativa)", 1.0, [{"p": _path("interior/quadro_campeoes_emporio"), "k": 1.0, "label": "quadro_campeoes_emporio"}]])
	var hist: Array = []
	for rel: String in ["road/fazendinha_juca_2x", "village/horta_escola_flores_2x", "village/horta_escola_verduras_2x",
			"craft/scarecrow_aurora_2x", "items/scarecrow_aurora", "village/festas/faixa_assembleia_2x", "mine/caderno_bastiao",
			"mine/lampiao_dito", "mine/pedra_mae", "fx/noturno/lampiao_dito_rancho_2x", "fx/noturno/lampiao_dito_halo_2x", "road/ponte_cheia_2x"]:
		hist.append({"p": _path(rel), "k": 1.0 if rel.begins_with("items/") else 0.5, "label": rel.get_file()})
	out.append(["História 4, 5 e Ano 2 (Codex, 21/12)", 0.5, hist])
	var rooms: Array = []
	for room: String in MODULAR_ROOMS:
		var base := "fundo_%s_neutro" % room
		var layers: Array = []
		if ResourceLoader.exists(_path("interior/iluminacao/janelas/" + base)):
			layers.append(_path("interior/iluminacao/janelas/" + base))
		rooms.append({"p": _path("interior/" + base), "k": 0.25, "layers": layers, "label": room})
	rooms.append({"p": _path("interior/fundo_oficina_joana"), "k": 0.25, "label": "oficina da Joana (mapa novo)"})
	out.append(["Interiores modulares: fundos neutros (luar com N)", 0.5, rooms])
	out.append(["Cabana, Empório e oficina da Joana: peças (Codex, 22/12)", 0.5,
		MODULAR_PIECES.map(func(f: String) -> Dictionary: return {"p": _path("interior/" + f), "label": f})])
	out.append(["Luzes modulares animadas", 0.5, [
		{"p": _path("interior/fogao_cabana_anim"), "h": 4, "v": 4, "frames": 16, "fps": 10.0, "label": "fogão da cabana"},
		{"p": _path("interior/luz_fogao_cabana_anim"), "h": 4, "v": 4, "frames": 16, "fps": 10.0, "label": "luz do fogão"},
		{"p": _path("interior/halo_fogao_cabana"), "label": "halo do fogão"},
		{"p": _path("interior/brasas_oficina_joana_anim"), "h": 8, "v": 1, "frames": 8, "fps": 9.0, "label": "brasas da forja"},
		{"p": _path("interior/halo_forja_oficina_joana"), "label": "halo da forja"},
		{"p": _path("interior/rafa/luz_vermelha"), "k": 0.25, "label": "luz vermelha do Rafa (ter e sex, 19h-22h)"}]])
	# 23/12: fazenda modular da primavera (camadas 2x do Codex, montadas no mapa só na primavera).
	var farm_layers: Array = []
	for rel: String in ["primavera/relva_fazenda_2x", "terreiro/relva_terreiro_2x", "terreiro/piso_terreiro_2x",
			"terreiro/luz_soleira_2x", "primavera/lavoura_bordas_2x", "primavera/lavoura_sulcos_2x", "primavera/lagoa_agua_2x",
			"primavera/lagoa_margem_2x", "primavera/estrada_sul_bordas_2x", "primavera/estrada_sul_pedras_2x",
			"primavera/estrada_sul_bordas_ampliada_2x", "primavera/estrada_sul_ampliada_2x",
			"primavera/lavoura_ampliada_bordas_2x", "primavera/lavoura_ampliada_sulcos_2x", "primavera/mascara_expansao_2x"]:
		farm_layers.append({"p": _path("farm/modular/" + rel), "k": 0.1 if rel.contains("relva_fazenda") else 0.2, "label": rel.get_file()})
	farm_layers.append({"p": _path("farm/modular/primavera/lagoa_ondulacoes_anim_2x"), "k": 0.2, "h": 4, "v": 4, "frames": 16, "fps": 10.0,
		"label": "ondulações da lagoa (16 quadros)"})
	out.append(["Fazenda modular da primavera (Codex, 23/12)", 1.0, farm_layers])
	# Fazenda nas outras estações e os chãos modulares da Vila, Estrada, Pedreira e Mina (Codex, 23/12).
	var seasons_farm: Array = []
	for suffix in ["_verao", "_outono", "_inverno"]:
		for rel in ["primavera/relva_fazenda_2x", "terreiro/piso_terreiro_2x", "primavera/lavoura_sulcos_2x", "primavera/lagoa_margem_2x"]:
			seasons_farm.append({"p": _path("farm/modular/" + rel + suffix), "k": 0.1 if rel.contains("relva") else 0.2, "label": rel.get_file() + suffix})
	out.append(["Fazenda modular: verão, outono e inverno (Codex, 23/12)", 1.0, seasons_farm])
	var modular_maps := {
		"Praça da Vila modular (Codex, 23/12)": ["village/modular/", ["relva_2x", "relva_2x_inverno", "entrada_2x", "rua_2x", "passagem_2x",
			"largo_2x", "mosaico_2x", "bordas_2x", "bordas_2x_inverno", "soleira_2x", "contato_128_2x"]],
		"Estrada do Vale modular (Codex, 23/12)": ["road/modular/", ["relva_2x", "relva_2x_inverno", "recantos_2x", "bordas_2x", "caminhos_2x",
			"riacho_2x", "riacho_2x_inverno", "margens_2x", "ponte_2x", "ponte_2x_outono", "ponte_2x_inverno"]],
		"Pedreira modular (Codex, 23/12)": ["mining/modular/", ["relva_2x", "relva_2x_inverno", "afloramento_2x", "trilhas_2x", "bordas_2x",
			"poco_agua_2x", "poco_margem_2x", "sombra_paredao_2x", "paredao_norte_2x", "paredao_norte_2x_inverno", "borda_pedreira_2x"]],
		"Mina Velha modular (Codex, 23/12)": ["mine/modular/", ["piso_2x", "rocha_continua_2x", "rocha_dura_2x", "faces_2x", "sombras_2x",
			"veios_jazidas_2x", "cristal_jade_2x", "cristal_ametista_2x", "cristal_gelo_2x", "cristal_jade_halo_2x", "lampiao_halo_2x",
			"lago_4x3_agua_2x", "lago_4x3_margem_2x", "lago_3x3_agua_2x", "lago_3x3_margem_2x"]],
	}
	for title: String in modular_maps:
		var entries: Array = []
		for file: String in modular_maps[title][1]:
			var texture := load(_path(String(modular_maps[title][0]) + file)) as Texture2D
			var widest := maxf(texture.get_width(), texture.get_height()) if texture != null else 256.0
			entries.append({"p": _path(String(modular_maps[title][0]) + file), "k": clampf(240.0 / widest, 0.05, 1.0), "label": file})
		out.append([title, 1.0, entries])
	var anims: Array = [
		{"p": _path("road/modular/ondulacoes_oeste_anim_2x"), "k": 0.12, "h": 2, "v": 8, "frames": 16, "fps": 10.0, "label": "riacho oeste (16)"},
		{"p": _path("road/modular/ondulacoes_leste_anim_2x"), "k": 0.12, "h": 2, "v": 8, "frames": 16, "fps": 10.0, "label": "riacho leste (16)"},
		{"p": _path("mining/modular/poco_ondulacoes_anim_2x"), "k": 0.4, "h": 4, "v": 4, "frames": 16, "fps": 10.0, "label": "poço da pedreira (16)"},
		{"p": _path("mine/modular/lago_4x3_ondulacoes_anim_2x"), "k": 0.4, "h": 4, "v": 4, "frames": 16, "fps": 10.0, "label": "lago 4×3 (16)"},
		{"p": _path("mine/modular/lago_3x3_ondulacoes_anim_2x"), "k": 0.4, "h": 4, "v": 4, "frames": 16, "fps": 10.0, "label": "lago 3×3 (16)"},
	]
	for kind in ["jade", "ametista", "gelo"]:
		anims.append({"p": _path("mine/modular/cristal_%s_brilho_anim_2x" % kind), "k": 0.8, "h": 4, "v": 4, "frames": 16, "fps": 10.0,
			"label": "brilho %s (16)" % kind})
	out.append(["Águas e brilhos animados dos mapas modulares (Codex, 23/12)", 1.0, anims])
	var natureza: Array = []
	for file in ["relva_2x", "riacho_2x", "bosque_duplo_2x", "arvore_mata_2x", "moita_alta_2x", "moita_florida_2x", "arbusto_2x",
			"arbusto_rosa_2x", "samambaia_2x", "lupinos_2x", "margaridas_2x", "amarelas_2x", "flor_rosa_2x", "capim_2x", "pedras_2x",
			"galho_2x", "clareira_2x", "pedras_floridas_2x", "afloramento_musgo_2x", "tronco_clareira_2x", "tronco_fungos_2x",
			"canteiro_lilas_2x", "flores_barranco_2x", "erva_silvestre_2x", "jardim_marina_2x", "soleira_marina_2x", "praia_2x",
			"juncos_2x", "taboas_2x", "nenufares_2x", "rocha_rio_2x", "seixos_2x", "cascalho_2x",
			"contato_grande_2x", "contato_media_2x", "contato_pequena_2x", "folhas_base_2x"]:
		var texture := load(_path("road/modular/natureza_viva/" + file)) as Texture2D
		var widest := maxf(texture.get_width(), texture.get_height()) if texture != null else 256.0
		natureza.append({"p": _path("road/modular/natureza_viva/" + file), "k": clampf(200.0 / widest, 0.05, 0.6), "label": file})
	out.append(["Estrada do Vale — Natureza Viva da primavera (Codex, 23/12)", 1.0, natureza])
	out.append(["Eco final (1280×720 reduzido)", 0.22, [{"p": _path("ecos/eco_final"), "label": "eco_final"}]])
	return out


## Tamanho de uma entrada na tela (desenhos lado a lado + rótulo).
func _entry_size(entry: Dictionary, k: float) -> Vector2:
	k = float(entry.get("k", k))
	if entry.has("strip"):
		return Vector2((32.0 * k + 4.0) * (entry["strip"] as Array).size(), 32.0 * k)
	var texture := load(entry["p"]) as Texture2D
	var frame := texture.get_size() / Vector2(int(entry.get("h", 1)), int(entry.get("v", 1))) * k
	var count := (entry["rows"] as Array).size() if entry.has("rows") else 1
	return Vector2(frame.x * count + 4.0 * (count - 1), frame.y)


## Divide cada seção em páginas que cabem na tela.
func paginate() -> Array:
	var out: Array = []
	for s in sections.size():
		var k: float = sections[s][1]
		var entries: Array = sections[s][2]
		var start := 0
		var x := 16.0
		var row_bottom := TOP
		var row_height := 0.0
		for i in entries.size():
			var size := _entry_size(entries[i], k)
			if x + size.x > VIEW.x - 12.0 and x > 16.0:
				row_bottom += row_height + GAP + 12.0
				x = 16.0
				row_height = 0.0
			if row_bottom + size.y > VIEW.y - 4.0 and i > start:
				out.append([s, start, i])
				start = i
				row_bottom = TOP
				x = 16.0
				row_height = 0.0
			row_height = maxf(row_height, size.y)
			x += size.x + GAP
		out.append([s, start, entries.size()])
	return out


func show_page(index: int) -> void:
	page = posmod(index, pages.size())
	for child in stage.get_children():
		child.free()
	animated.clear()
	bases.clear()
	overlays.clear()
	var s: int = pages[page][0]
	var k: float = sections[s][1]
	var entries: Array = sections[s][2]
	var x := 16.0
	var row_bottom := TOP
	var row_height := 0.0
	for i in range(pages[page][1], pages[page][2]):
		var entry: Dictionary = entries[i]
		var size := _entry_size(entry, k)
		if x + size.x > VIEW.x - 12.0 and x > 16.0:
			row_bottom += row_height + GAP + 12.0
			x = 16.0
			row_height = 0.0
		_place(entry, float(entry.get("k", k)), Vector2(x, row_bottom))
		row_height = maxf(row_height, size.y)
		x += size.x + GAP
	_apply_season_and_light()


func _place(entry: Dictionary, k: float, at: Vector2) -> void:
	var label := Label.new()
	label.text = String(entry.get("label", ""))
	label.add_theme_font_size_override("font_size", 7)
	label.add_theme_color_override("font_color", Color("#fff7dc"))
	label.add_theme_color_override("font_outline_color", Color("#2b2113"))
	label.add_theme_constant_override("outline_size", 3)
	label.position = at - Vector2(0, 11)
	stage.add_child(label)
	if entry.has("strip"):
		var px := at.x
		for path: String in entry["strip"]:
			var face := _sprite(load(path), k, Vector2(px, at.y))
			bases.append(face)
			px += 32.0 * k + 4.0
		return
	var texture := load(entry["p"]) as Texture2D
	var h := int(entry.get("h", 1))
	var v := int(entry.get("v", 1))
	var frame_w := texture.get_size().x / h * k
	var rows: Array = entry.get("rows", [-1])
	var px := at.x
	for row: int in rows:
		var sprite := _sprite(texture, k, Vector2(px, at.y))
		sprite.hframes = h
		sprite.vframes = v
		if h * v > 1:
			var first := maxi(row, 0) * h
			var count := int(entry.get("frames", h)) if row < 0 else h
			sprite.frame = first
			animated.append({"sprite": sprite, "first": first, "count": count, "fps": float(entry.get("fps", 8.0))})
		bases.append(sprite)
		for layer_path: String in entry.get("layers", []):
			var light := _sprite(load(layer_path), k, Vector2(px, at.y))
			overlays.append(light)
		px += frame_w + 4.0


func _sprite(texture: Texture2D, k: float, at: Vector2) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.scale = Vector2.ONE * k
	sprite.position = at
	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stage.add_child(sprite)
	return sprite


func _process(delta: float) -> void:
	_clock += delta
	for a: Dictionary in animated:
		var sprite: Sprite2D = a["sprite"]
		if is_instance_valid(sprite):
			sprite.frame = int(a["first"]) + int(_clock * float(a["fps"])) % int(a["count"])


func set_season(new_season: String) -> void:
	season = new_season
	_apply_season_and_light()


func toggle_night() -> void:
	night = not night
	_apply_season_and_light()


func _apply_season_and_light() -> void:
	SeasonArt.apply_tree(stage, season)
	for sprite in bases:
		sprite.modulate = NIGHT_TINT if night else Color.WHITE
	for light in overlays:
		light.visible = night
	title_label.text = "Arte nova — %s · %s · %s (%d/%d)" % [sections[pages[page][0]][0], SEASON_NAMES[season],
		"noite" if night else "dia", page + 1, pages.size()]


## Primeira página da seção seguinte (ou anterior).
func jump_section(step: int) -> void:
	var current: int = pages[page][0]
	var target := posmod(current + step, sections.size())
	for i in pages.size():
		if pages[i][0] == target:
			show_page(i)
			return


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event.is_action("ui_cancel") or event.is_action("interact") or event.is_action("pause"):
		close()
	elif event.is_action("ui_right") or event.is_action("move_right"):
		show_page(page + 1)
	elif event.is_action("ui_left") or event.is_action("move_left"):
		show_page(page - 1)
	elif event.is_action("ui_down") or event.is_action("move_down"):
		jump_section(1)
	elif event.is_action("ui_up") or event.is_action("move_up"):
		jump_section(-1)
	elif event is InputEventKey and event.keycode >= KEY_1 and event.keycode <= KEY_4:
		set_season(SEASONS[event.keycode - KEY_1])
	elif event is InputEventKey and event.keycode == KEY_N:
		toggle_night()
	elif event is InputEventKey and event.keycode == KEY_A:
		replay_opening()
	else:
		return
	get_viewport().set_input_as_handled()
