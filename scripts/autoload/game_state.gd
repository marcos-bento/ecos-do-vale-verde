## Estado autoritativo da sessão (Autoload "GameState").
## Cenas só exibem este estado; SaveManager só o serializa.
extends Node

## Silo de feno mudou (20/12).
signal silo_changed
## Novo Jogo ou carregamento: o estado inteiro foi substituído; cenas devem se reconstruir.
signal state_replaced
## Roupa de evento de um morador mudou ("" = a de sempre).
signal npc_outfit_changed(npc_id: String)
signal energy_changed(energy: int, max_energy: int)
signal farm_tile_changed(map_id: String, cell: Vector2i)
signal inventory_changed
## Item que entrou na mochila vindo de fora (colheita, compra, presente, mina...): o "Item Up" mostra
## o item sobre a cabeça e o aviso no canto. Tirar do baú, desfazer envio ou recolher um objeto
## posto não conta.
signal item_gained(item_id: String, quantity: int)
signal wallet_changed(wallet: int)
signal equipped_changed(item_id: String)
signal shipping_changed
## Animal comprado, alimentado, com carinho ou produto coletado (Pacote G).
signal animals_changed
## Melhoria comprada (Pacote H).
signal upgrades_changed
## Clima do dia mudou (Pacote I).
signal weather_changed
## A hora andou (Pacote K): minutos desde a meia-noite do dia atual.
signal time_changed(minutes: int)
## Amizade ou pedido de um morador mudou (Pacote K).
signal friendship_changed(npc_id: String)
## O que há para coletar no chão de um mapa mudou (Pacote L).
signal forage_changed(map_id: String)
## As pedras da Pedreira mudaram (Pacote L-08).
signal rocks_changed(map_id: String)
signal festival_changed
signal chest_changed
signal relationship_changed
## A energia zerou numa ação: o personagem desmaia (a cena principal cuida da noite).
signal exhausted
signal journal_changed
signal achievement_unlocked(achievement_id: String)
## Pacote T: receita aprendida (fogão ou bancada), efeitos das comidas, objetos postos no chão e
## a lenha/mato da fazenda.
signal recipe_learned(recipe_id: String)
signal buffs_changed
signal placed_changed(map_id: String)
## Máquina de produtos recebeu insumo ou entregou o produto.
signal artisan_changed(map_id: String)
## Doação no livro do coreto ou lugar restaurado.
signal restore_changed
signal debris_changed(map_id: String)
## Árvores de um mapa mudaram (plantou, cresceu, cortou, pegou a bolota).
signal trees_changed(map_id: String)
## Pacote U: mina (andar cavado, mais fundo) e máquinas (por andar).
signal mine_changed(floor_number: int)
signal factory_changed(floor_number: int)
## Pacote V: golens postos, tirados, reprogramados ou com estado novo; e o que um golem fez agora
## (event: {"kind": "move"|"act"|"stop"|"home", "op", "cell"}), para o desenho na fazenda.
signal golems_changed
## B1: lugares de MapPlaces que dependem de flag mudaram (prédio construído...).
signal places_changed
## B1: a ferraria recebeu ou entregou uma encomenda.
signal forge_changed
## B3: chegou, foi lida ou teve o anexo retirado uma carta.
signal mail_changed
## C3: pet adotado, com carinho ou com a tigela cheia.
signal pet_changed
## D2: cavalo ganho, montado/desmontado ou mudou de lugar.
signal horse_changed
signal golem_acted(golem_id: int, event: Dictionary)

# Valores temporários de balanceamento (plano §3.1).
const START_DAY := 1
const START_MAX_ENERGY := 100
const START_WALLET := 200
const START_MAP_ID := "farm"
## A1: nome padrão da fazenda (saves antigos e quem deixar em branco).
const DEFAULT_FARM_NAME := "Sítio Vale Verde"
const NAME_MAX_LENGTH := 18

var day: int
## A1: perfil do jogo salvo (aparece na tela de jogos salvos).
var farm_name := DEFAULT_FARM_NAME
var player_name := ""
var play_seconds := 0.0
var energy: int
var max_energy: int
var wallet: int
## item_id -> quantidade. Só itens guardáveis (ferramentas não entram).
var inventory: Dictionary
## Item da hotbar em uso: ferramenta ou semente.
var equipped: String
## Caixa de envio: [{item_id, quantity}], uma entrada por item. Paga uma única vez, ao dormir.
var shipping_bin: Array

var player_map_id: String
## false em Novo Jogo: o mapa usa o próprio ponto de spawn.
var has_player_cell: bool
var player_cell: Vector2i
var player_facing: Vector2i

## npc_id -> quantas vezes o jogador já conversou (escolhe a fala).
var npc_talks: Dictionary
## Marcas de progresso (tutorial etc.): nome -> true.
var flags: Dictionary
## Pedido do menu principal para a cena do jogo: "continue", "new" ou "" (automático: continua se houver save).
## Não vai para o save e não é limpo pelo Novo Jogo.
var boot_request := ""
## A1: nomes do Novo jogo ({"farm", "player"}), usados uma vez pela cena principal.
var boot_names: Dictionary = {}

## Animais do pasto: [{id, kind, name, affection, fed_today, petted_today, product}], na ordem da compra.
## product: item_id esperando para ser pego ("" se nada).
var animals: Array
var next_animal_id: int
## Clima (Pacote I): o de hoje e a previsão de amanhã (GameData.WEATHER_NAMES). weather_seed muda
## a sequência de partida para partida; o clima de cada dia é sorteado a partir dela.
var weather_today: String
var weather_tomorrow: String
var weather_seed: int
## Gripado hoje (dormiu esgotado): acorda com metade da energia.
var sick_today: bool
## Clima e saúde ligados. As suítes antigas desligam (test_runner) para não depender do sorteio.
var climate_enabled := true

## Amizade (Pacote K): npc_id -> {"points": 0–1000, "talk_day": dia da última conversa que contou,
## "gift_day": dia do último presente, "met_day": dia da primeira conversa}. Pedidos: request_id -> {"done": bool, "asked_day": int}.
var friendship: Dictionary
var requests: Dictionary
## Coleta (Pacote L): map_id -> {"day": último dia em que nasceram itens, "items": {"x,y": item_id}}.
var forage: Dictionary
## Mineração (Pacote L-08): map_id -> {"day": dia em que nasceram, "cells": {"x,y": tipo de pedra}}.
var rocks: Dictionary
## Festivais (Fase 7, Pacote P): "festival_id:ano" -> {"item": inscrito, "place": 1–3}.
var festivals: Dictionary
## D1: brincadeira da barraca já jogada em cada festa ("festa:ano" -> acertos).
var festival_games: Dictionary = {}
## D2: cavalo. "owned" (já veio), "name", "mounted", e onde fica parado ("map", "cell").
var horse: Dictionary = {}
## Diário (Fase 7, Pacote Q): {"harvested"/"caught"/"foraged"/"mined": {item: quantas vezes},
## "earned": moedas da caixa de envio}. Conquistas: id -> dia em que conseguiu.
var journal: Dictionary
var achievements: Dictionary
## Baú de casa (mochila limitada): item -> quantidade, sem limite de espaços.
var chest: Dictionary
## Preços de venda já descobertos (item -> true): o valor de um item fica "??" até ele ser vendido
## na caixa de envio pela primeira vez (o pagamento ao dormir revela).
var known_prices: Dictionary = {}
## TV, canal 3: o dia da última "cotação do dia" e o item revelado (uma por dia).
var tv_price_day := 0
var tv_price_item := ""
## Quadro de avisos da vila: {"week": semana dos pedidos, "requests": [{"id", "npc", "item", "quantity",
## "reward", "note", "done"}], "done_total": pedidos entregues no jogo todo}.
var board: Dictionary = {}
## Restaurar o vale: "donated" {coleção: {chave: quantos}}, "done" {coleção: dia}, "restored"
## {projeto: dia}, "pending" [projetos que ficam prontos amanhã], "fair_week" e "fair_bought" {item: quantos}.
var restore: Dictionary = {}
## Relacionamento (Fase 7, Pacote S): com quem casou ("" = solteiro), noivado (casa na manhã
## seguinte), dia do casamento, falas de coração já vistas (npc -> [2, 4...]) e o dia da última
## marmita.
var spouse := ""
var engaged := ""
var married_day := 0
var heart_events: Dictionary = {}
var spouse_gift_day := 0
## Diário (12/12): gostos descobertos ({"tastes": {npc: {item: reação}}}, ao dar o presente ou por
## dica) e Ecos vistos ({"ecos": {eco_id: dia em que viu}}).
var diary: Dictionary = {"tastes": {}, "ecos": {}}
## Quests do roteiro (Pacote História 1, 14/12): {quest_id: {"step": n, "started": dia, "done": dia
## (0 = em andamento), "base": contador no começo do passo, "events": [...]}}. Dados: QuestBook.
var quests: Dictionary = {}
## Falas por contexto (Pacote Falas, 14/12): {"heard": {npc: [hash da fala, ...]}, "day": {npc: dia da
## última fala do dia}}. O morador não repete fala até esgotar as que valem; a 2ª conversa do dia é despedida.
var falas: Dictionary = {"heard": {}, "day": {}}
## Colheitas (itens de lavoura) vendidas pela caixa de envio, no jogo todo (História 2: com 30, o
## Seu Tião dá a galinha Pipoca).
var crops_shipped := 0
## Pacote Abrigos (19/12): bichos grandes encomendados com a Dona Cida ([{"kind": id}]); chegam no
## sábado seguinte, na porteira (já pagos).
var animal_orders: Array = []
## Pacote T: receitas que já sabe (id -> dia em que aprendeu), efeitos de hoje (buff -> true),
## objetos postos no chão (mapa -> {"x,y": item}) e lenha/mato ({mapa: {"day", "cells": {"x,y": tipo}}}).
var known_recipes: Dictionary = {}
var buffs: Dictionary = {}
var placed: Dictionary = {}
## Máquinas de produtos trabalhando: map_id -> "x,y" -> {"input": insumo, "amount": quantos,
## "output": produto (com a qualidade), "ready_at": minuto absoluto (dia * 1440 + minutos)}.
var artisan: Dictionary = {}
var debris: Dictionary = {}
## Árvores: map_id -> {"cells": {"x,y": {"age", "look", "scene", "wild"}}, "spots": ["x,y", ...]}.
## "scene" = árvore do desenho do mapa ("g1", "g2", "m", "p": não cresce); "" = plantada ou nascida
## sozinha ("wild"), cresce pela idade. "spots": onde a bolota pode cair sozinha (o mapa informa).
var trees: Dictionary = {}
## Corvos à noite (testes antigos desligam, como o clima).
var crows_enabled := true
## Pacote U: mina ({"deepest": andar mais fundo, "floors": {"N": {"x,y": true}}} com as células
## cavadas), andar onde o jogador está/vai e máquinas ({"N": {"x,y": máquina}}).
var mine: Dictionary = {}
var mine_floor := 1
var factory: Dictionary = {}
var _factory_accum := 0
## Produzido pelas máquinas desde a última noite (item -> quantidade), para o resumo.
var factory_made: Dictionary = {}
## Pacote V: golens da fazenda (ver GolemBrain para o formato) e o próximo id.
var golems: Array = []
var next_golem_id := 1
var _golem_accum := 0.0
## Pesca: maior peixe de cada espécie, em cm (recorde do HUD da pesca).
var fish_records: Dictionary = {}
## B1: encomenda na ferraria ({"upgrade": id, "ready_day": dia} ou upgrade "" = nenhuma).
var forge: Dictionary = {"upgrade": "", "ready_day": 0}
## História 3 (v40): obra da Carpintaria da Dita, no mesmo formato da forja (uma por vez).
var works: Dictionary = {"upgrade": "", "ready_day": 0}
## Bicho comprado ou encomendado chega filhote (20/12). As suítes antigas desligam para testar a
## produção direto (não é salvo).
var buy_young := true
## Feno no silo do curral (v44).
var silo_hay := 0
## Caderno da Marina (v45): peixes fisgados que escaparam (id -> dia) e borboletas observadas (cor -> dia).
var fish_seen: Dictionary = {}
## Cenas de passagem já vistas (v47; id -> dia), para repetir só uma vez por estação.
var scenes_seen: Dictionary = {}
## Acontecimentos do dia (v47): contadores e dias marcados (tempestades seguidas, correio atrasado,
## noite dos corvos). Inteiros, à parte das marcas (flags, que são sim/não).
var happenings: Dictionary = {}
## Encerramentos de capítulo já mostrados (v46; ids de GameData.CHAPTERS).
var chapters_seen: Array[String] = []
var butterflies_seen: Dictionary = {}
## Fotos do Rafa no álbum (v42): id -> dia em que chegou.
var photos: Dictionary = {}
## B3: correio. "inbox": cartas recebidas, da mais antiga à mais nova ({key, letter, day, arg, read,
## taken}); "seen": chaves já entregues (carta única "id"; repetidas "id:semana", "id:morador:ano"...).
var mail: Dictionary = {"inbox": [], "seen": {}}
## C3: pet da fazenda. kind "" = ainda não escolheu (o evento de escolha aparece na fazenda);
## "petted_day"/"bowl_day": dia do último carinho e da última água; "asked_day": "Depois" nesse dia.
var pet: Dictionary = {}
var _luck_count := 0

## Relógio (Pacote K): minutos desde a meia-noite do dia atual (6h = 360; passa de 1440 depois
## da meia-noite, até GameData.DAY_END_MINUTES, quando o personagem desmaia).
var minutes: int
## Relógio ligado. As suítes antigas desligam (test_runner) para não desmaiar no meio do teste.
var clock_enabled := true
var _clock_accum := 0.0

## Nível das melhorias (Pacote H): "hoe" e "watering_can" 1–3, "pasture" 1–2.
var upgrades: Dictionary

## map_id (String) -> { Vector2i: { "tilled": bool, "watered_today": bool,
##   e, com planta: "crop_id": String, "growth_days": int, "planted_on_day": int } }
var farms: Dictionary


func _init() -> void:
	_reset()
	weather_changed.connect(soak_rain)


## Chuva (23/12): com o dia molhado, toda a terra arada de fora fica regada na hora, não só na virada
## do dia (vale para o clima trocado no meio do dia e para o save carregado). A estufa não pega chuva.
func soak_rain() -> void:
	if not is_wet_today():
		return
	for map_id: String in farms:
		if GameData.INDOOR_FIELDS.has(map_id):
			continue
		var tiles: Dictionary = farms[map_id]
		for cell: Vector2i in tiles:
			if tiles[cell]["tilled"] and not tiles[cell]["watered_today"]:
				tiles[cell]["watered_today"] = true
				farm_tile_changed.emit(map_id, cell)


## Começa uma sessão limpa. Não apaga o save em disco. Nomes em branco ficam com o padrão.
## Roupa de evento por morador (npc_id -> nome em NpcDefinition.outfits, ex.: "praia"). Só dura o
## evento: não vai para o save, e jogo novo ou carregar volta todo mundo à roupa de sempre.
var npc_outfits := {}


## Veste um morador com uma roupa de evento ("" ou desconhecida = a de sempre).
func set_npc_outfit(npc_id: String, outfit: String) -> void:
	var definition := GameData.get_npc(npc_id)
	if definition == null:
		return
	if outfit == "" or not definition.outfits.has(outfit):
		if not npc_outfits.has(npc_id):
			return
		npc_outfits.erase(npc_id)
	else:
		npc_outfits[npc_id] = outfit
	npc_outfit_changed.emit(npc_id)


func new_game(new_farm_name: String = "", new_player_name: String = "") -> void:
	_reset()
	farm_name = clean_name(new_farm_name, DEFAULT_FARM_NAME)
	player_name = clean_name(new_player_name, "")
	refresh_board()
	_emit_all()


## Nome digitado: sem espaços nas pontas, sem quebras de linha e no máximo NAME_MAX_LENGTH letras.
static func clean_name(text: String, fallback: String) -> String:
	var out := text.replace("\n", " ").replace("\t", " ").strip_edges().left(NAME_MAX_LENGTH).strip_edges()
	return out if out != "" else fallback


func _emit_all() -> void:
	state_replaced.emit()
	energy_changed.emit(energy, max_energy)
	inventory_changed.emit()
	wallet_changed.emit(wallet)
	equipped_changed.emit(equipped)
	shipping_changed.emit()
	animals_changed.emit()
	upgrades_changed.emit()
	weather_changed.emit()
	time_changed.emit(minutes)
	buffs_changed.emit()
	golems_changed.emit()


func _reset() -> void:
	for npc_id: String in npc_outfits.keys():
		npc_outfits.erase(npc_id)
		npc_outfit_changed.emit(npc_id)
	day = START_DAY
	farm_name = DEFAULT_FARM_NAME
	player_name = ""
	play_seconds = 0.0
	max_energy = START_MAX_ENERGY
	energy = max_energy
	wallet = START_WALLET
	inventory = GameData.STARTER_INVENTORY.duplicate()
	equipped = GameData.STARTER_EQUIPPED
	shipping_bin = []
	npc_talks = {}
	flags = {}
	player_map_id = START_MAP_ID
	has_player_cell = false
	player_cell = Vector2i.ZERO
	player_facing = Vector2i.DOWN
	farms = {}
	animals = []
	next_animal_id = 1
	upgrades = {}
	for target: String in GameData.UPGRADE_MAX:
		upgrades[target] = 1
	chest = {}
	known_prices = {}
	tv_price_day = 0
	tv_price_item = ""
	board = {"week": -1, "requests": [], "done_total": 0}
	restore = _empty_restore()
	spouse = ""
	engaged = ""
	married_day = 0
	heart_events = {}
	spouse_gift_day = 0
	diary = {"tastes": {}, "ecos": {}}
	quests = {}
	falas = {"heard": {}, "day": {}}
	crops_shipped = 0
	animal_orders = []
	weather_seed = randi() % 1000000 + 1
	weather_today = "sol"
	weather_tomorrow = roll_weather(START_DAY + 1)
	sick_today = false
	minutes = GameData.DAY_START_MINUTES
	_clock_accum = 0.0
	friendship = {}
	requests = {}
	forage = {}
	rocks = {}
	festivals = {}
	journal = empty_journal()
	achievements = {}
	known_recipes = {}
	for recipe_id: String in GameData.RECIPE_SOURCES:
		if String(GameData.RECIPE_SOURCES[recipe_id]["type"]) == "start":
			known_recipes[recipe_id] = START_DAY
	buffs = {}
	placed = {}
	artisan = {}
	debris = {}
	trees = {}
	_luck_count = 0
	mine = {"deepest": 0, "floors": {}}
	mine_floor = 1
	factory = {}
	_factory_accum = 0
	factory_made = {}
	golems = []
	next_golem_id = 1
	_golem_accum = 0.0
	fish_records = {}
	forge = {"upgrade": "", "ready_day": 0}
	works = {"upgrade": "", "ready_day": 0}
	photos = {}
	silo_hay = 0
	fish_seen = {}
	butterflies_seen = {}
	chapters_seen = []
	scenes_seen = {}
	happenings = {}
	mail = {"inbox": [], "seen": {}}
	pet = empty_pet()
	festival_games = {}
	horse = empty_horse()


# ---------------------------------------------------------------- relógio (Pacote K)

## Passa o tempo de jogo (chamado pela cena principal só quando nada está pausado).
## Retorna true quando chegou a hora de desmaiar.
func advance_clock(delta: float) -> bool:
	if not clock_enabled or minutes >= GameData.DAY_END_MINUTES:
		return minutes >= GameData.DAY_END_MINUTES and clock_enabled
	_clock_accum += delta
	while _clock_accum >= GameData.CLOCK_SECONDS_PER_STEP and minutes < GameData.DAY_END_MINUTES:
		_clock_accum -= GameData.CLOCK_SECONDS_PER_STEP
		set_minutes(minutes + GameData.CLOCK_STEP_MINUTES)
		factory_tick(GameData.CLOCK_STEP_MINUTES) # Pacote U: as máquinas andam com o relógio
	# Pacote V: os golens andam com o relógio, em passos de meio minuto (suave na tela).
	if not golems.is_empty() and minutes < GameData.DAY_END_MINUTES:
		_golem_accum += delta
		var tick_seconds := golem_tick_seconds()
		while _golem_accum >= tick_seconds:
			_golem_accum -= tick_seconds
			golems_tick(1, minutes)
	return minutes >= GameData.DAY_END_MINUTES


func set_minutes(value: int) -> void:
	value = clampi(value, GameData.DAY_START_MINUTES, GameData.DAY_END_MINUTES)
	if value == minutes:
		return
	minutes = value
	time_changed.emit(minutes)


func clock_text() -> String:
	return GameData.clock_text(minutes)


## E1: a casa do morador abre agora? Das 8h às 20h; fora disso, só com HOME_FRIEND_HEARTS corações
## com quem mora lá. Sem relógio, sempre.
func home_open(home_id: String) -> bool:
	if not clock_enabled or not GameData.HOMES.has(home_id):
		return true
	if minutes >= GameData.HOME_OPEN and minutes < GameData.HOME_CLOSE:
		return true
	for npc_id: String in GameData.HOMES[home_id]["residents"]:
		if hearts(npc_id) >= GameData.HOME_FRIEND_HEARTS:
			return true
	return false


## Empório aberto: a Dona Cida está no balcão (agenda do Pacote K). Sem relógio, sempre aberto.
func shop_open() -> bool:
	if not clock_enabled:
		return true
	return GameData.npc_slot("cida", minutes, is_wet_today(), festival_today() != "")["map"] == "shop"


# ---------------------------------------------------------------- festivais (Pacote P)

## ID do festival de hoje, ou "".
func festival_today() -> String:
	return GameData.festival_on(day)


## A festa está acontecendo agora (na praça, das 10h às 18h). Sem relógio: o dia todo.
func festival_now() -> String:
	var festival_id := festival_today()
	if festival_id == "" or not clock_enabled:
		return festival_id
	return festival_id if minutes >= GameData.FESTIVAL_START_MINUTES and minutes < GameData.FESTIVAL_END_MINUTES else ""


## D1: a brincadeira da festa de agora já foi jogada este ano?
func festival_game_played() -> bool:
	var festival_id := festival_now()
	return festival_id != "" and festival_games.has(festival_key(festival_id, year()))


## Guarda o resultado da brincadeira e entrega a prenda. Retorna o texto da prenda ("" = nenhuma).
func play_festival_game(hits: int) -> String:
	var festival_id := festival_now()
	if festival_id == "" or festival_game_played():
		return ""
	festival_games[festival_key(festival_id, year())] = hits
	var spec: Dictionary = GameData.FESTIVAL_BOOK.activities.get(GameData.festival(festival_id)["activity"], {})
	var prize: Array = spec.get("prizes", {}).get(str(clampi(hits, 0, 3)), [])
	festival_changed.emit()
	if prize.is_empty():
		return ""
	if String(prize[0]) == "coins":
		earn_money(int(prize[1]))
		return "%d moedas" % int(prize[1])
	if not add_item(String(prize[0]), int(prize[1])):
		_chest_add(String(prize[0]), int(prize[1]))
	return "%d× %s" % [int(prize[1]), GameData.item_name(String(prize[0]))]


static func festival_key(festival_id: String, year: int) -> String:
	return "%s:%d" % [festival_id, year]


## Inscrição deste ano no festival ({} se ainda não participou).
func contest_entry(festival_id: String) -> Dictionary:
	return festivals.get(festival_key(festival_id, GameData.year_of(day)), {})


## Inscreve um item no concurso da festa que está acontecendo: tira 1 da mochila, julga e paga o
## prêmio. {"ok": bool, "reason": "no_festival"/"already"/"kind"/"missing", "place", "prize"}.
func enter_contest(item_id: String) -> Dictionary:
	var festival_id := festival_now()
	if festival_id == "":
		return {"ok": false, "reason": "no_festival"}
	if not contest_entry(festival_id).is_empty():
		return {"ok": false, "reason": "already"}
	if not GameData.contest_accepts(festival_id, item_id):
		return {"ok": false, "reason": "kind"}
	if item_count(item_id) <= 0:
		return {"ok": false, "reason": "missing"}
	remove_item(item_id, 1)
	var place := GameData.contest_place(festival_id, item_id)
	var prize := int(GameData.FESTIVAL_PRIZES[place])
	festivals[festival_key(festival_id, GameData.year_of(day))] = {"item": item_id, "place": place}
	earn_money(prize)
	festival_changed.emit()
	check_achievements()
	return {"ok": true, "place": place, "prize": prize}


# ---------------------------------------------------------------- diário e conquistas (Pacote Q)

static func empty_journal() -> Dictionary:
	var out := {"earned": 0}
	for category: String in GameData.JOURNAL_CATEGORIES:
		out[category] = {}
	return out


## Anota no diário (colheu, pescou, coletou, minerou) e confere as conquistas.
func record(category: String, item_id: String, quantity: int = 1) -> void:
	if not journal.has(category) or quantity <= 0:
		return
	item_id = GameData.base_of(item_id)
	journal[category][item_id] = int(journal[category].get(item_id, 0)) + quantity
	journal_changed.emit()
	check_achievements()
	check_recipe_milestones()


func journal_count(category: String, item_id: String = "") -> int:
	var entries: Dictionary = journal.get(category, {})
	if item_id != "":
		return int(entries.get(item_id, 0))
	var total := 0
	for key: String in entries:
		total += int(entries[key])
	return total


func has_achievement(achievement_id: String) -> bool:
	return achievements.has(achievement_id)


## Quanto falta: [atual, alvo] (atual não passa do alvo).
func achievement_progress(achievement_id: String) -> Array[int]:
	var a: Dictionary = GameData.ACHIEVEMENTS[achievement_id]
	var current := 0
	var target := int(a.get("target", 1))
	match String(a["type"]):
		"count":
			current = journal_count(a["category"], String(a.get("item", "")))
		"collection":
			var items := GameData.journal_items(a["category"])
			target = items.size()
			for item_id in items:
				if journal_count(a["category"], item_id) > 0:
					current += 1
		"earned":
			current = int(journal.get("earned", 0))
		"hearts":
			if int(a["npcs"]) == 0:
				target = GameData.present_npcs().size()
				for npc_id: String in GameData.present_npcs():
					if hearts(npc_id) >= int(a["target"]):
						current += 1
			else:
				for npc_id: String in GameData.present_npcs():
					current = maxi(current, hearts(npc_id))
		"board":
			current = int(board.get("done_total", 0))
		"restore":
			current = restore.get("restored", {}).size()
		"festival_win":
			for entry: Dictionary in festivals.values():
				if int(entry["place"]) == 1:
					current += 1
		"animals":
			current = animals.size()
		"married":
			current = 1 if spouse != "" else 0
		"upgrades_max":
			target = GameData.UPGRADE_MAX.size()
			for upgrade_target: String in GameData.UPGRADE_MAX:
				if upgrade_level(upgrade_target) >= int(GameData.UPGRADE_MAX[upgrade_target]):
					current += 1
	return [mini(current, target), target]


## Libera o que já foi cumprido; retorna as novas (e avisa uma a uma).
func check_achievements() -> Array[String]:
	var unlocked: Array[String] = []
	for achievement_id: String in GameData.ACHIEVEMENTS:
		if achievements.has(achievement_id):
			continue
		var progress := achievement_progress(achievement_id)
		if progress[0] >= progress[1]:
			achievements[achievement_id] = day
			unlocked.append(achievement_id)
	for achievement_id in unlocked:
		achievement_unlocked.emit(achievement_id)
	return unlocked


## Já passou da meia-noite.
func is_late() -> bool:
	return minutes >= GameData.MIDNIGHT_MINUTES


# ---------------------------------------------------------------- energia

## Dá para agir enquanto sobrar alguma energia (a última ação pode zerar a barra).
func has_energy(amount: int) -> bool:
	return amount >= 0 and (energy > 0 or amount == 0)


## Gasta energia; com pouca, a ação acontece e a barra zera. Zerou: o personagem desmaia de cansaço
## (sinal exhausted; a cena principal faz cair, dormir e acordar no dia seguinte). Sem energia
## nenhuma, recusa sem mudar nada.
func spend_energy(amount: int) -> bool:
	if amount < 0 or (energy <= 0 and amount > 0):
		return false
	energy = maxi(0, energy - amount)
	energy_changed.emit(energy, max_energy)
	if energy == 0 and amount > 0:
		exhausted.emit()
	return true


## Energia de uma ferramenta (enxada, regador, picareta, machado, vara): +1 na tempestade; o
## Braço forte (comida) corta pela metade e o anel de cobre tira 1. Nunca menos que 1.
func tool_cost(base: int) -> int:
	if base <= 0:
		return 0
	var cost := base + (1 if is_storm() else 0)
	if has_buff("tool"):
		cost = ceili(cost / 2.0)
	if item_count(GameData.RING) > 0:
		cost -= 1
	return maxi(1, cost)


# ---------------------------------------------------------------- inventário

func item_count(item_id: String) -> int:
	return int(inventory.get(item_id, 0))


## Quantos do item em qualquer qualidade (normal, prata e ouro).
func count_any(item_id: String) -> int:
	var total := 0
	for variant: String in GameData.quality_variants(item_id):
		total += item_count(variant)
	return total


## Tira a quantidade em qualquer qualidade, a pior primeiro. false sem mudar nada se não houver.
func remove_any(item_id: String, quantity: int) -> bool:
	if quantity < 0 or count_any(item_id) < quantity:
		return false
	var left := quantity
	for variant: String in GameData.quality_variants(item_id):
		var take := mini(left, item_count(variant))
		if take > 0:
			remove_item(variant, take)
			left -= take
	return true


## Qualidade da colheita (sorteio): "", "prata" ou "ouro". Adubo e o efeito Sortudo melhoram as chances.
## quality_override (testes) força o resultado.
var quality_override := "-"


func roll_crop_quality(map_id: String, cell: Vector2i) -> String:
	if quality_override != "-":
		return quality_override
	# Lavoura nova: planta castigada pela geada (sem palha) sai sem qualidade.
	if get_tile(map_id, cell).get("frosted", false):
		return ""
	var odds: Array = GameData.QUALITY_CHANCE["fertilized" if get_tile(map_id, cell).get("fertilized", false) else "plain"]
	var luck := GameData.QUALITY_LUCK if has_buff("luck") else 0.0
	var roll := randf()
	if roll < float(odds[1]) + luck / 2.0:
		return "ouro"
	if roll < float(odds[1]) + float(odds[0]) + luck:
		return "prata"
	return ""


# Mochila limitada: cada tipo de item ocupa um espaço; ferramentas ficam de fora.
func backpack_slots() -> int:
	return int(GameData.BACKPACK_SLOTS[upgrade_level("backpack")])


func used_slots() -> int:
	return inventory.size()


func free_slots() -> int:
	return maxi(0, backpack_slots() - used_slots())


## Cabe na mochila: já tem esse item (empilha) ou sobra um espaço.
func has_room_for(item_id: String) -> bool:
	return item_count(item_id) > 0 or used_slots() < backpack_slots()


## Recusa item desconhecido, ferramenta, quantidade negativa ou mochila cheia (retorna false sem
## alterar nada).
## announce = false para mover itens que já eram do jogador (baú, caixa de envio, objeto recolhido).
func add_item(item_id: String, quantity: int, announce := true) -> bool:
	if quantity < 0 or not GameData.is_storable(item_id):
		return false
	if quantity == 0:
		return true
	if not has_room_for(item_id):
		return false
	inventory[item_id] = item_count(item_id) + quantity
	inventory_changed.emit()
	if announce:
		item_gained.emit(item_id, quantity)
	return true


## Remove só se houver o suficiente. Retorna false sem alterar nada caso contrário.
func remove_item(item_id: String, quantity: int) -> bool:
	if quantity < 0 or item_count(item_id) < quantity:
		return false
	if quantity == 0:
		return true
	inventory[item_id] = item_count(item_id) - quantity
	if inventory[item_id] == 0:
		inventory.erase(item_id)
	inventory_changed.emit()
	return true


# ---------------------------------------------------------------- dinheiro

## Gasta só se houver o suficiente. Retorna false sem alterar nada caso contrário.
func spend_money(amount: int) -> bool:
	if amount < 0 or wallet < amount:
		return false
	wallet -= amount
	wallet_changed.emit(wallet)
	return true


func earn_money(amount: int) -> void:
	if amount <= 0:
		return
	wallet += amount
	wallet_changed.emit(wallet)


## Compra na barraca: só item à venda, com dinheiro suficiente. Retorna false sem alterar nada caso contrário.
func buy_item(item_id: String, quantity: int) -> bool:
	var item := GameData.get_item(item_id)
	if quantity <= 0 or item == null or item.buy_price <= 0 or not GameData.is_storable(item_id):
		return false
	if not has_room_for(item_id) or not spend_money(price(item.buy_price) * quantity):
		return false
	add_item(item_id, quantity)
	return true


# ---------------------------------------------------------------- caixa de envio

## Só vai para a caixa item vendável que o jogador tem. Retorna false sem alterar nada caso contrário.
func ship_item(item_id: String, quantity: int) -> bool:
	var item := GameData.get_item(item_id)
	if quantity <= 0 or item == null or item.sell_price <= 0 or not remove_item(item_id, quantity):
		return false
	for entry: Dictionary in shipping_bin:
		if entry["item_id"] == item_id:
			entry["quantity"] += quantity
			shipping_changed.emit()
			return true
	shipping_bin.append({"item_id": item_id, "quantity": quantity})
	shipping_changed.emit()
	return true


## Antes de dormir dá para desfazer: devolve ao inventário deste item que está na caixa (quantity
## 0 = tudo). Retorna quantos voltaram (0 se não havia ou não cabe na mochila).
func unship_item(item_id: String, quantity: int = 0) -> int:
	for i in shipping_bin.size():
		var entry: Dictionary = shipping_bin[i]
		if entry["item_id"] == item_id:
			if not has_room_for(item_id):
				return 0
			var amount := int(entry["quantity"]) if quantity <= 0 else mini(quantity, int(entry["quantity"]))
			entry["quantity"] = int(entry["quantity"]) - amount
			if int(entry["quantity"]) <= 0:
				shipping_bin.remove_at(i)
			add_item(item_id, amount, false)
			shipping_changed.emit()
			return amount
	return 0


## O preço de venda do item já foi descoberto (vendeu ao menos uma vez)?
func price_known(item_id: String) -> bool:
	return known_prices.has(GameData.base_of(item_id))


## Preço de venda para mostrar: o número, ou "??" se ainda não vendeu nenhum.
func price_text(item_id: String) -> String:
	return str(GameData.get_item(item_id).sell_price) if price_known(item_id) else "??"


## Valor do que está na caixa só com os preços conhecidos, e se há algum ainda desconhecido.
func shipping_value_known() -> Dictionary:
	var total := 0
	var unknown := false
	for entry: Dictionary in shipping_bin:
		if price_known(entry["item_id"]):
			total += GameData.get_item(entry["item_id"]).sell_price * int(entry["quantity"])
		else:
			unknown = true
	return {"value": total, "unknown": unknown}


func shipped_count(item_id: String) -> int:
	for entry: Dictionary in shipping_bin:
		if entry["item_id"] == item_id:
			return entry["quantity"]
	return 0


## Quanto a caixa vai render ao dormir.
func shipping_value() -> int:
	var total := 0
	for entry: Dictionary in shipping_bin:
		total += GameData.get_item(entry["item_id"]).sell_price * int(entry["quantity"])
	return total


# ---------------------------------------------------------------- hotbar

## Slots da hotbar, na ordem do catálogo: ferramentas, depois as sementes que o jogador tem.
## A semente equipada continua no slot mesmo zerada (mostra 0), para não trocar o item sozinha.
func hotbar_items() -> Array[String]:
	var out: Array[String] = GameData.TOOLS.duplicate()
	for item_id: String in GameData.ITEMS:
		if GameData.is_hand_item(item_id) and (item_count(item_id) > 0 or item_id == equipped):
			out.append(item_id)
	var index := GameData.TOOLS.size()
	for tool_id: String in GameData.SHOP_TOOLS:
		if has_shop_tool(tool_id):
			out.insert(index, tool_id)
			index += 1
	return out


## Equipa um item que esteja na hotbar. Retorna false (sem mudar nada) se não estiver.
func equip(item_id: String) -> bool:
	if not hotbar_items().has(item_id):
		return false
	if item_id != equipped:
		equipped = item_id
		equipped_changed.emit(equipped)
	return true


## Próximo (+1) ou anterior (-1) slot da hotbar, dando a volta.
func cycle_equipped(step: int) -> void:
	var slots := hotbar_items()
	var index := maxi(slots.find(equipped), 0)
	equip(slots[posmod(index + step, slots.size())])


# ---------------------------------------------------------------- fazendas

func get_tile(map_id: String, cell: Vector2i) -> Dictionary:
	return farms.get(map_id, {}).get(cell, {}).duplicate()


func get_farm_cells(map_id: String) -> Array:
	return farms.get(map_id, {}).keys()


func is_tilled(map_id: String, cell: Vector2i) -> bool:
	return bool(get_tile(map_id, cell).get("tilled", false))


## Marca a célula como arada. A validação (máscara, energia) é do FarmingController.
func set_tilled(map_id: String, cell: Vector2i) -> void:
	if not farms.has(map_id):
		farms[map_id] = {}
	var tiles: Dictionary = farms[map_id]
	# Em dia de chuva a terra já nasce molhada.
	tiles[cell] = {"tilled": true, "watered_today": is_wet_today() and not GameData.INDOOR_FIELDS.has(map_id)}
	farm_tile_changed.emit(map_id, cell)


## Validação (solo arado, semente, energia) é do FarmingController, como em set_tilled.
func plant_crop(map_id: String, cell: Vector2i, crop_id: String) -> void:
	var tile: Dictionary = farms[map_id][cell]
	tile["crop_id"] = crop_id
	tile["growth_days"] = 0
	tile["planted_on_day"] = day
	farm_tile_changed.emit(map_id, cell)


func set_watered(map_id: String, cell: Vector2i) -> void:
	farms[map_id][cell]["watered_today"] = true
	farm_tile_changed.emit(map_id, cell)


## Remove a planta; o solo continua arado.
func clear_crop(map_id: String, cell: Vector2i) -> void:
	var tile: Dictionary = farms[map_id][cell]
	tile.erase("crop_id")
	tile.erase("growth_days")
	tile.erase("planted_on_day")
	tile.erase("fertilized")
	tile.erase("fert_nights")
	# A palha vale até a colheita; a marca da geada vai junto com a planta.
	tile.erase("mulched")
	tile.erase("frosted")
	farm_tile_changed.emit(map_id, cell)


# ---------------------------------------------------------------- animais (Pacote G)

## Bichos que cabem em cada abrigo (galinheiro ou curral) no nível da ampliação.
func pasture_capacity() -> int:
	return GameData.PASTURE_CAPACITY_BY_LEVEL[upgrade_level("pasture")]


## Algum abrigo ainda tem lugar (para avisos gerais; a compra confere o abrigo do bicho).
func pasture_has_room() -> bool:
	return GameData.SHELTERS.keys().any(func(id: String) -> bool: return shelter_count(id) < pasture_capacity())


# ---------------------------------------------------------------- abrigos (Pacote Abrigos, 19/12)

## Abrigo de cada espécie ("galinheiro" ou "curral"; "" se não tiver).
static func shelter_of(kind: String) -> String:
	for shelter_id: String in GameData.SHELTERS:
		if (GameData.SHELTERS[shelter_id]["kinds"] as Array).has(kind):
			return shelter_id
	return ""


## Galinheiro: reformado com o Seu Tião quando ele dá a Pipoca. Curral: com a reforma (obra no
## Empório). Save antigo com bicho daquele abrigo: já está de pé.
func shelter_open(shelter_id: String) -> bool:
	var kinds: Array = GameData.SHELTERS.get(shelter_id, {}).get("kinds", [])
	if animals.any(func(a: Dictionary) -> bool: return kinds.has(a["kind"])):
		return true
	match shelter_id:
		"galinheiro":
			return quest_status("pipoca") != ""
		"curral":
			return upgrade_level("barn") >= 2
	return false


## Bichos do abrigo, contando as encomendas que ainda vão chegar.
func shelter_count(shelter_id: String) -> int:
	var kinds: Array = GameData.SHELTERS.get(shelter_id, {}).get("kinds", [])
	return animals.filter(func(a: Dictionary) -> bool: return kinds.has(a["kind"])).size() \
		+ animal_orders.filter(func(o: Dictionary) -> bool: return kinds.has(o["kind"])).size()


func has_room_for_animal(kind: String) -> bool:
	var shelter_id := shelter_of(kind)
	return shelter_id != "" and shelter_count(shelter_id) < pasture_capacity()


## Os bichos estão no pasto agora? Dia seco, fora do inverno, das 6h às 18h. Quem não tem abrigo
## de pé fica no pasto de qualquer jeito (como era antes).
func animals_outside() -> bool:
	return not is_wet_today() and season() != "winter" and minutes >= GameData.ANIMALS_OUT_FROM and minutes < GameData.ANIMALS_OUT_TO


# ---------------------------------------------------------------- fotos do Rafa e telas de carregamento

## A foto já pode existir: o Rafa mora no vale e o lugar (ou a festa) já aconteceu.
func photo_available(photo_id: String, on_day := -1) -> bool:
	var entry := GameData.photo(photo_id)
	if entry.is_empty():
		return false
	var when := day if on_day < 0 else on_day
	if not GameData.npc_arrived_by(GameData.PHOTOGRAPHER, when):
		return false
	var need := String(entry["need"])
	if need == "":
		return true
	if need == "mine_open":
		return mine_open()
	if need.begins_with("restored:"):
		return is_restored(need.trim_prefix("restored:"))
	if need.begins_with("festa:"):
		var parts := need.split(":")
		var festival_id := parts[1]
		if parts[2] == "1":
			return GameData.festival_day(festival_id, 1) < when
		for year in range(2, GameData.year_of(when) + 1):
			if GameData.festival_day(festival_id, year) < when:
				return true
	return false


func has_photo(photo_id: String) -> bool:
	return photos.has(photo_id)


## De manhã, o Rafa deixa no álbum as fotos que ficaram possíveis. Devolve as novas (em ordem).
func photos_new_day() -> Array:
	var added := []
	for entry: Dictionary in GameData.PHOTOS:
		if not photos.has(entry["id"]) and photo_available(entry["id"]):
			photos[entry["id"]] = day
			added.append(entry["id"])
	return added


## Tela de carregamento do mapa, pelo progresso: a vila seca, com chafariz ou com coreto; a pedreira
## fechada ou aberta.
func loading_art(map_id: String) -> String:
	var region := String(GameData.LOADING_REGION.get(map_id, "farm"))
	var file := region
	match region:
		"village":
			file = "village" if is_restored("coreto") else ("village_chafariz" if is_restored("chafariz") else "village_inicial")
		"quarry":
			file = "quarry" if mine_open() else "quarry_fechada"
	return GameData.LOADING_DIR + file + ".png"


## Hora de dormir dos bichos no abrigo (descanso do Codex, 20/12).
func animals_sleeping() -> bool:
	return minutes >= GameData.ANIMALS_SLEEP_FROM or minutes < GameData.ANIMALS_SLEEP_TO


func animal_outside(animal: Dictionary) -> bool:
	return animals_outside() or not shelter_open(shelter_of(String(animal["kind"])))


## Encomenda de bicho grande (paga agora; chega no sábado seguinte). Retorna false sem mudar nada.
func order_animal(kind: String) -> bool:
	var definition := GameData.get_animal(kind)
	var shelter_id := shelter_of(kind)
	if definition == null or not shelter_open(shelter_id) or not has_room_for_animal(kind):
		return false
	if not spend_money(price(definition.buy_price)):
		return false
	animal_orders.append({"kind": kind})
	animals_changed.emit()
	return true


## Dia em que a próxima encomenda chega (o sábado seguinte; num sábado, o da semana que vem).
func animal_order_day() -> int:
	var d := day + 1
	while GameData.weekday(d) != GameData.ANIMAL_ORDER_WEEKDAY:
		d += 1
	return d


## Manhã de sábado: as encomendas chegam. Retorna os bichos novos.
func _deliver_animal_orders() -> Array:
	if animal_orders.is_empty() or GameData.weekday(day) != GameData.ANIMAL_ORDER_WEEKDAY:
		return []
	var arrived: Array = []
	for order: Dictionary in animal_orders:
		var animal := give_animal(String(order["kind"]), "", true, buy_young) # encomenda chega filhote (20/12)
		if not animal.is_empty():
			arrived.append(animal)
	animal_orders = []
	return arrived


# ---------------------------------------------------------------- melhorias (Pacote H)

func upgrade_level(target: String) -> int:
	return int(upgrades.get(target, 1))


## Células em linha que a ferramenta alcança (1 para o que não é ferramenta melhorável).
func tool_reach(tool_id: String) -> int:
	return GameData.TOOL_REACH.get(upgrade_level(tool_id), 1) if GameData.UPGRADE_MAX.has(tool_id) else 1


## Nome da ferramenta no nível atual (Enxada → Enxada de ferro → Enxada de ouro).
func tool_name(item_id: String) -> String:
	var level := upgrade_level(item_id) if GameData.UPGRADE_MAX.has(item_id) else 1
	for upgrade_id: String in GameData.UPGRADES:
		var u: Dictionary = GameData.UPGRADES[upgrade_id]
		if u["target"] == item_id and int(u["level"]) == level:
			return u["name"]
	return GameData.item_name(item_id)


## Tem na mochila os minérios que a melhoria pede (Fase 7, Pacote O).
func has_materials(upgrade_id: String) -> bool:
	var materials := GameData.upgrade_materials(upgrade_id)
	for item_id: String in materials:
		if item_count(item_id) < int(materials[item_id]):
			return false
	return true


## Compra no Empório: só o próximo nível, com dinheiro e os minérios pedidos. Retorna false sem mudar nada caso contrário.
func buy_upgrade(upgrade_id: String) -> bool:
	if not GameData.UPGRADES.has(upgrade_id):
		return false
	var u: Dictionary = GameData.UPGRADES[upgrade_id]
	if upgrade_level(u["target"]) != int(u["level"]) - 1 or wallet < price(int(u["price"])) or not has_materials(upgrade_id):
		return false
	if GameData.UPGRADE_NEEDS_FLAG.has(u["target"]) and not has_flag(GameData.UPGRADE_NEEDS_FLAG[u["target"]]):
		return false
	spend_money(price(int(u["price"])))
	var materials := GameData.upgrade_materials(upgrade_id)
	for item_id: String in materials:
		remove_item(item_id, int(materials[item_id]))
	upgrades[u["target"]] = int(u["level"])
	# Quarto ampliado (Pacote R): descansa melhor, energia máxima maior (e já ganha a diferença).
	if u["target"] == "house" and int(u["level"]) == 3:
		max_energy += GameData.HOUSE_ENERGY_BONUS
		energy += GameData.HOUSE_ENERGY_BONUS
		energy_changed.emit(energy, max_energy)
	upgrades_changed.emit()
	if u["target"] == "pasture":
		animals_changed.emit()
	check_achievements()
	return true


# ---------------------------------------------------------------- cavalo (D2)

static func empty_horse() -> Dictionary:
	return {"owned": false, "name": "", "mounted": false, "map": "farm", "cell": GameData.STABLE_HOME, "coat": ""}


## Ganha o cavalo (só com o estábulo pronto). Ele fica na frente do estábulo.
func get_horse(horse_name: String) -> bool:
	if horse["owned"] or upgrade_level("stable") < 2:
		return false
	horse = {"owned": true, "name": clean_name(horse_name, GameData.HORSE_DEFAULT_NAME), "mounted": false, "map": "farm", "cell": GameData.STABLE_HOME,
		"coat": roll_coat("horse")}
	horse_changed.emit()
	return true


func is_mounted() -> bool:
	return bool(horse.get("mounted", false))


## Cavalo parado (não montado) neste mapa?
func horse_on_map(map_id: String) -> bool:
	return bool(horse["owned"]) and not is_mounted() and String(horse["map"]) == map_id


func horse_cell() -> Vector2i:
	return horse["cell"]


## Monta, se o cavalo estiver neste mapa, na célula ou ao lado da do jogador.
func mount_horse(map_id: String, player_at: Vector2i) -> bool:
	if not horse_on_map(map_id) or absi(horse_cell().x - player_at.x) + absi(horse_cell().y - player_at.y) > 1:
		return false
	horse["mounted"] = true
	horse_changed.emit()
	return true


## Desce e deixa o cavalo nesta célula do mapa.
func dismount_horse(map_id: String, at: Vector2i) -> bool:
	if not is_mounted():
		return false
	horse["mounted"] = false
	horse["map"] = map_id
	horse["cell"] = at
	horse_changed.emit()
	return true


## Quanto mais rápido o jogador anda agora (1 = a pé).
func ride_multiplier(map_id: String) -> float:
	if not is_mounted():
		return 1.0
	return GameData.HORSE_ROAD_SPEED if GameData.HORSE_ROAD_MAPS.has(map_id) else GameData.HORSE_SPEED


## Noite: o cavalo volta ao estábulo (e o jogador acorda a pé).
func _horse_end_day() -> void:
	if not horse["owned"]:
		return
	horse["mounted"] = false
	horse["map"] = "farm"
	horse["cell"] = GameData.STABLE_HOME
	horse_changed.emit()


# ---------------------------------------------------------------- pet (C3)

static func empty_pet() -> Dictionary:
	return {"kind": "", "name": "", "affection": 0, "petted_day": 0, "bowl_day": 0, "asked_day": 0, "coat": ""}


## Pelagem de um bicho que chega (Codex, 20/12): a de sempre ("") ou uma das três de
## GameData.ANIMAL_COATS, sorteada uma vez e guardada nele (não muda ao trocar de mapa nem crescer).
func roll_coat(kind: String) -> String:
	var options: Array = GameData.ANIMAL_COATS.get(kind, [])
	if options.is_empty():
		return ""
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([weather_seed, day, next_animal_id, kind, "pelagem"])
	var pick := rng.randi_range(0, options.size())
	return "" if pick == 0 else String(options[pick - 1])


## Mostrar a escolha do pet agora? (sem pet e sem ter dito "Depois" hoje)
func pet_choice_pending() -> bool:
	return String(pet["kind"]) == "" and int(pet["asked_day"]) != day


func adopt_pet(kind: String, pet_name: String) -> bool:
	if not ["dog", "cat"].has(kind) or String(pet["kind"]) != "":
		return false
	pet["kind"] = kind
	pet["name"] = clean_name(pet_name, "Bolinha" if kind == "dog" else "Mingau")
	pet["coat"] = roll_coat(kind)
	pet_changed.emit()
	return true


func pet_petted_today() -> bool:
	return int(pet["petted_day"]) == day


func pet_bowl_full() -> bool:
	return int(pet["bowl_day"]) == day


## Carinho uma vez por dia. Retorna false se já ganhou hoje (ou não há pet).
func pet_the_pet() -> bool:
	if String(pet["kind"]) == "" or pet_petted_today():
		return false
	pet["petted_day"] = day
	pet_changed.emit()
	return true


## Enche a tigela (uma vez por dia).
func fill_pet_bowl() -> bool:
	if String(pet["kind"]) == "" or pet_bowl_full():
		return false
	pet["bowl_day"] = day
	pet_changed.emit()
	return true


## Noite: com carinho e água no dia, o pet fica mais apegado (até 5); esquecido, perde um.
func _pet_end_day() -> void:
	if String(pet["kind"]) == "":
		return
	if pet_petted_today() and pet_bowl_full():
		pet["affection"] = mini(int(pet["affection"]) + 1, GameData.MAX_AFFECTION)
	elif not pet_petted_today() and not pet_bowl_full():
		pet["affection"] = maxi(int(pet["affection"]) - 1, 0)


# ---------------------------------------------------------------- correio (B3)

## Cartas ainda não lidas.
func mail_unread() -> int:
	return (mail["inbox"] as Array).filter(func(e: Dictionary) -> bool: return not e["read"]).size()


func mail_entry(key: String) -> Dictionary:
	for entry: Dictionary in mail["inbox"]:
		if entry["key"] == key:
			return entry
	return {}


## De manhã: entrega as cartas cujo gatilho aconteceu (cada chave uma vez só). Retorna quantas chegaram.
func mail_new_day(today_weather := "") -> int:
	var arrived := 0
	# Correio atrasado (Pacote História 4): tempestade numa quarta, as cartas ficam para quinta.
	if mail_late_on(day, today_weather if today_weather != "" else weather_today):
		happenings["correio_atrasado"] = day
		return 0
	if int(happenings.get("correio_atrasado", -1)) == day - 1:
		# As de ontem chegam junto com as de hoje (os gatilhos de um dia só olham para ontem).
		day -= 1
		arrived += _deliver_letters()
		day += 1
	arrived += _deliver_letters()
	if arrived > 0:
		mail_changed.emit()
	return arrived


func _deliver_letters() -> int:
	var arrived := 0
	for letter: Dictionary in GameData.LETTERS.letters:
		for pair: Array in _letter_matches(letter):
			var key: String = pair[0]
			if mail["seen"].has(key):
				continue
			mail["seen"][key] = day
			mail["inbox"].append({"key": key, "letter": String(letter["id"]), "day": day, "arg": String(pair[1]), "read": false, "taken": false})
			arrived += 1
	return arrived


## Gatilhos que valem hoje: [[chave, argumento], ...] (argumento = morador, coleção...).
func _letter_matches(letter: Dictionary) -> Array:
	var id := String(letter["id"])
	var trigger: Dictionary = letter.get("trigger", {})
	match String(trigger.get("type", "")):
		"day":
			return [[id, ""]] if day >= int(trigger.get("day", 1)) else []
		"date":
			if season() != String(trigger.get("season", season())) or day_of_season() != int(trigger.get("day", 1)):
				return []
			if trigger.has("year"):
				return [[id, ""]] if year() == int(trigger["year"]) else []
			return [["%s:%d" % [id, year()], ""]]
		"hearts":
			var npc := String(trigger.get("npc", ""))
			return [[id, npc]] if GameData.npc_present(npc) and hearts(npc) >= int(trigger.get("hearts", 1)) else []
		"fair_eve":
			var tomorrow := day + 1
			if is_restored("feira") and GameData.weekday(tomorrow) == GameData.FAIR_WEEKDAY and GameData.festival_on(tomorrow) == "":
				return [["%s:%d" % [id, GameData.board_week(tomorrow)], ""]]
		"birthday_eve":
			var npc := GameData.birthday_on(day + 1)
			if npc != "":
				return [["%s:%s:%d" % [id, npc, GameData.year_of(day + 1)], npc]]
		"collection_done":
			var out := []
			for collection_id: String in restore["done"]:
				if int(restore["done"][collection_id]) >= day - 1:
					out.append(["%s:%s" % [id, collection_id], collection_id])
			return out
		"restored":
			var project := String(trigger.get("project", ""))
			return [[id, project]] if int(restore["restored"].get(project, -1)) == day else []
		"quest":
			return [[id, ""]] if quest_status(String(trigger.get("quest", ""))) == "done" else []
		"npc_arrived":
			var npc := String(trigger.get("npc", ""))
			var definition := GameData.get_npc(npc)
			return [[id, npc]] if definition != null and GameData.npc_present(npc) else []
		# Pacote História 4: acontecimentos e marcos da vila.
		# Ano 2: marcas da história (votação, Dia da Aurora).
		"flag":
			return [[id, ""]] if has_flag(String(trigger.get("flag", ""))) else []
		"mail_late":
			return [["%s:%d" % [id, day], ""]] if int(happenings.get("correio_atrasado", -1)) == day - 1 else []
		"population":
			return [[id, ""]] if population() >= int(trigger.get("count", 10)) else []
		"champion":
			for key: String in festivals:
				if int(festivals[key].get("place", 0)) == 1:
					return [[id, ""]]
		"married":
			return [[id, spouse]] if spouse != "" else []
	return []


## Abre a carta (marca como lida).
func mail_read(key: String) -> void:
	var entry := mail_entry(key)
	if not entry.is_empty() and not entry["read"]:
		entry["read"] = true
		mail_changed.emit()


## Pega o anexo (uma vez só). Retorna {ok, reason: ""|"none"|"taken"|"full", text}.
func mail_take(key: String) -> Dictionary:
	var entry := mail_entry(key)
	var letter := GameData.letter(String(entry.get("letter", "")))
	var attach: Dictionary = letter.get("attach", {})
	if entry.is_empty() or attach.is_empty():
		return {"ok": false, "reason": "none"}
	if entry["taken"]:
		return {"ok": false, "reason": "taken"}
	if attach.has("coins"):
		earn_money(int(attach["coins"]))
	elif not add_item(String(attach["item"]), int(attach.get("qty", 1))):
		return {"ok": false, "reason": "full"}
	entry["taken"] = true
	entry["read"] = true
	mail_changed.emit()
	return {"ok": true, "reason": "", "text": GameData.attach_text(attach)}


# ---------------------------------------------------------------- lojas dos moradores (B1)

## A loja está aberta: quem atende está no lugar dela agora (sem relógio, sempre aberta).
func shop_is_open(shop_id: String) -> bool:
	var shop: ShopDefinition = GameData.SHOPS.get(shop_id)
	if shop == null:
		return false
	if not clock_enabled:
		return true
	var slot := GameData.npc_slot(shop.keeper, minutes, is_wet_today(), festival_today() != "")
	return not slot.is_empty() and slot["map"] == shop.keeper_map and slot["cell"] == shop.keeper_cell


## Compra de uma loja de morador (preço normal do item, com desconto da lábia).
func buy_from_shop(shop_id: String, item_id: String, quantity: int) -> bool:
	var shop: ShopDefinition = GameData.SHOPS.get(shop_id)
	if shop == null or not shop.goods.has(item_id) or quantity <= 0:
		return false
	var cost := price(GameData.shop_price(shop, item_id)) * quantity
	if cost <= 0 or wallet < cost or not has_room_for(item_id):
		return false
	spend_money(cost)
	add_item(item_id, quantity)
	return true


## Encomenda na ferraria: paga moedas e minérios agora; a ferramenta fica pronta em N dias (de
## manhã). Enquanto isso continua usando a ferramenta antiga. Uma encomenda por vez.
## Retorna {ok, reason: "busy"|"money"|"materials"|"invalid", days}.
func forge_order(upgrade_id: String) -> Dictionary:
	if not GameData.UPGRADES.has(upgrade_id):
		return {"ok": false, "reason": "invalid"}
	var u: Dictionary = GameData.UPGRADES[upgrade_id]
	var shop := GameData.forge_shop_for(String(u["target"]))
	if shop == null or upgrade_level(u["target"]) != int(u["level"]) - 1:
		return {"ok": false, "reason": "invalid"}
	if GameData.UPGRADE_NEEDS_FLAG.has(u["target"]) and not has_flag(GameData.UPGRADE_NEEDS_FLAG[u["target"]]):
		return {"ok": false, "reason": "invalid"}
	var job := job_of(shop)
	if String(job.get("upgrade", "")) != "":
		return {"ok": false, "reason": "busy"}
	var cost := order_price(upgrade_id)
	if wallet < cost:
		return {"ok": false, "reason": "money"}
	if not has_materials(upgrade_id):
		return {"ok": false, "reason": "materials"}
	spend_money(cost)
	if cost < price(int(u["price"])):
		set_flag("viga_usada") # a primeira obra pela metade do preço já foi
	var materials := GameData.upgrade_materials(upgrade_id)
	for item_id: String in materials:
		remove_item(item_id, int(materials[item_id]))
	var days := int(shop.forge_days.get(int(u["level"]), 1))
	job["upgrade"] = upgrade_id
	job["ready_day"] = day + days
	forge_changed.emit()
	places_changed.emit()
	return {"ok": true, "reason": "", "days": days}


## Preço da encomenda: a primeira obra da Carpintaria sai pela metade depois de "A viga mestra".
func order_price(upgrade_id: String) -> int:
	var u: Dictionary = GameData.UPGRADES[upgrade_id]
	var full := price(int(u["price"]))
	var shop := GameData.forge_shop_for(String(u["target"]))
	if shop != null and shop.job_slot == "works" and has_flag("viga_mestra") and not has_flag("viga_usada"):
		return full / 2
	return full


## Encomenda em andamento da loja (a forja da Joana ou a obra da Carpintaria).
func job_of(shop: ShopDefinition) -> Dictionary:
	return works if shop != null and shop.job_slot == "works" else forge


## Obra da Carpintaria em andamento (a Dita trabalha na fazenda).
func works_pending() -> bool:
	return String(works.get("upgrade", "")) != ""


## De manhã: a encomenda pronta vira o nível novo da ferramenta. Retorna o id ou "".
func _forge_new_day() -> String:
	return _finish_job(forge)


## De manhã: a obra pronta vira o nível novo (casa, pasto, estufa...). Retorna o id ou "".
func _works_new_day() -> String:
	return _finish_job(works)


func _finish_job(job: Dictionary) -> String:
	var upgrade_id := String(job.get("upgrade", ""))
	if upgrade_id == "" or day < int(job.get("ready_day", 0)):
		return ""
	var u: Dictionary = GameData.UPGRADES[upgrade_id]
	upgrades[u["target"]] = int(u["level"])
	job["upgrade"] = ""
	job["ready_day"] = 0
	upgrades_changed.emit()
	forge_changed.emit()
	places_changed.emit()
	check_achievements()
	return upgrade_id


## Compra na hora (pintinho no Empório, e a Debug): só com lugar no abrigo e dinheiro. Retorna o
## animal novo ou {} (sem mudar nada). Bicho grande no Empório é encomenda (order_animal).
func buy_animal(kind: String) -> Dictionary:
	var definition := GameData.get_animal(kind)
	if definition == null or not has_room_for_animal(kind) or not spend_money(price(definition.buy_price)):
		return {}
	var animal := _new_animal(kind, _free_name(definition), buy_young)
	animals.append(animal)
	animals_changed.emit()
	check_achievements()
	return animal.duplicate()


## Bicho dado por morador (a Pipoca do Seu Tião): de graça, com nome, se houver lugar no abrigo.
## ordered: encomenda que chega (o lugar já estava reservado).
func give_animal(kind: String, animal_name: String = "", ordered := false, young := false) -> Dictionary:
	var definition := GameData.get_animal(kind)
	if definition == null or (not ordered and not has_room_for_animal(kind)):
		return {}
	var animal := _new_animal(kind, animal_name if animal_name != "" else _free_name(definition), young)
	animals.append(animal)
	animals_changed.emit()
	check_achievements()
	return animal.duplicate()


## Bicho novo (20/12): sexo sorteado, pelagem sorteada; young = chega filhote.
func _new_animal(kind: String, animal_name: String, young: bool, sex := "", coat := "") -> Dictionary:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([weather_seed, day, next_animal_id, kind, "sexo"])
	var animal := {"id": next_animal_id, "kind": kind, "name": animal_name,
		"affection": 0, "fed_today": false, "petted_today": false, "product": "", "days": 0,
		"coat": coat if coat != "" or sex != "" else roll_coat(kind),
		"sex": sex if sex != "" else ("f" if rng.randi_range(0, 1) == 0 else "m"),
		"young": young, "care": 0, "due": 0, "born": 0, "grew": 0}
	next_animal_id += 1
	return animal


static func is_young(animal: Dictionary) -> bool:
	return bool(animal.get("young", false))


## Par para a maçã do amor: adulto da mesma espécie e do outro sexo, sem cria a caminho. {} se não há.
func love_partner(animal_id: int) -> Dictionary:
	var animal := _animal_ref(animal_id)
	if animal.is_empty():
		return {}
	for other: Dictionary in animals:
		if other["id"] != animal_id and other["kind"] == animal["kind"] and not is_young(other) \
				and String(other.get("sex", "")) != String(animal.get("sex", "")) and String(other.get("sex", "")) != "":
			return other.duplicate()
	return {}


## Dá a maçã do amor: {"ok", "reason" ("missing"/"young"/"kind"/"partner"/"due"/"room"), "mother", "father", "due"}.
func give_love_apple(animal_id: int) -> Dictionary:
	var animal := _animal_ref(animal_id)
	if animal.is_empty() or item_count(GameData.LOVE_APPLE) <= 0:
		return {"ok": false, "reason": "missing"}
	if not GameData.BREEDS.has(animal["kind"]):
		return {"ok": false, "reason": "kind"}
	if is_young(animal):
		return {"ok": false, "reason": "young"}
	var partner := love_partner(animal_id)
	if partner.is_empty():
		return {"ok": false, "reason": "partner"}
	var mother: Dictionary = animal if String(animal.get("sex", "")) == "f" else _animal_ref(int(partner["id"]))
	if int(mother.get("due", 0)) > 0:
		return {"ok": false, "reason": "due"}
	if not has_room_for_animal(animal["kind"]):
		return {"ok": false, "reason": "room"}
	remove_item(GameData.LOVE_APPLE, 1)
	mother["due"] = day + GameData.BIRTH_DAYS
	mother["father"] = int((partner if mother == animal else animal)["id"])
	animal["affection"] = mini(int(animal["affection"]) + 1, GameData.MAX_AFFECTION)
	animals_changed.emit()
	return {"ok": true, "mother": mother["name"], "father": String((partner if mother == animal else animal)["name"]), "due": mother["due"]}


## Manhã: filhotes que já tiveram os dias de cuidado crescem; crias que chegaram na hora nascem
## (com lugar no abrigo; senão esperam). {"grew": [nomes], "born": [descrição]}.
func _young_new_day() -> Dictionary:
	var grew: Array = []
	var born: Array = []
	for animal: Dictionary in animals.duplicate():
		if is_young(animal) and int(animal.get("care", 0)) >= GameData.YOUNG_CARE_DAYS:
			animal["young"] = false
			animal["grew"] = day
			grew.append(animal["name"])
		var due := int(animal.get("due", 0))
		if due > 0 and day >= due and has_room_for_animal(animal["kind"]):
			animal["due"] = 0
			var father := _animal_ref(int(animal.get("father", -1)))
			var coats := [String(animal.get("coat", ""))]
			if not father.is_empty():
				coats.append(String(father.get("coat", "")))
			var rng := RandomNumberGenerator.new()
			rng.seed = hash([weather_seed, day, next_animal_id, "cria"])
			var baby := _new_animal(animal["kind"], _free_name(GameData.get_animal(animal["kind"])), true,
				"f" if rng.randi_range(0, 1) == 0 else "m", coats[rng.randi_range(0, coats.size() - 1)])
			baby["born"] = day
			animal.erase("father")
			animals.append(baby)
			born.append("%s (%s de %s)" % [baby["name"], GameData.BABY_NAMES.get(animal["kind"], "filhote"), animal["name"]])
	if not grew.is_empty() or not born.is_empty():
		animals_changed.emit()
	return {"grew": grew, "born": born}


## O Empório vende bicho depois que o Seu Tião dá a Pipoca (ou se a fazenda já tem algum).
func animals_unlocked() -> bool:
	return quest_status("pipoca") != "" or not animals.is_empty()


## A Mina Velha abre com o mapa do pai da Joana (ou para quem já desceu num save antigo).
func mine_open() -> bool:
	return quest_status("mapa_do_pai") == "done" or mine_deepest() > 0


func _free_name(definition: AnimalDefinition) -> String:
	var used := animals.map(func(a: Dictionary) -> String: return a["name"])
	for candidate: String in definition.names:
		if not used.has(candidate):
			return candidate
	return "%s %d" % [definition.display_name, next_animal_id]


func get_animal(animal_id: int) -> Dictionary:
	for animal: Dictionary in animals:
		if animal["id"] == animal_id:
			return animal.duplicate()
	return {}


func animal_count(kind: String) -> int:
	return animals.filter(func(a: Dictionary) -> bool: return a["kind"] == kind).size()


## Carinho uma vez por dia: +1 coração (até o máximo). Retorna false se já ganhou hoje.
func pet_animal(animal_id: int) -> bool:
	var animal := _animal_ref(animal_id)
	if animal.is_empty() or animal["petted_today"]:
		return false
	animal["petted_today"] = true
	animal["affection"] = mini(int(animal["affection"]) + 1, GameData.MAX_AFFECTION)
	animals_changed.emit()
	if animal["name"] == "Pipoca":
		quest_event("pipoca", "carinho")
	return true


## Pega o produto que o animal deixou ("" se não havia nada).
func collect_product(animal_id: int) -> String:
	var animal := _animal_ref(animal_id)
	if animal.is_empty() or animal["product"] == "":
		return ""
	var item_id: String = animal["product"]
	if not has_room_for(item_id):
		return ""
	animal["product"] = ""
	add_item(item_id, 1)
	animals_changed.emit()
	return item_id


## Cocho: alimenta, na ordem da compra, quem ainda não comeu, enquanto houver ração para o animal inteiro.
## Quem valida energia é o AnimalController. Retorna {"fed": n, "used": rações, "hungry": quem ficou sem}.
## Pacote Abrigos: feno primeiro (é de graça, do capim), depois a ração. kinds: só esses bichos (o
## cocho de dentro de um abrigo); vazio = todos.
func feed_animals(kinds: Array = []) -> Dictionary:
	var fed := 0
	var used := 0
	var hungry := 0
	for animal: Dictionary in animals:
		if animal["fed_today"] or (not kinds.is_empty() and not kinds.has(animal["kind"])):
			continue
		var need := GameData.get_animal(animal["kind"]).feed_per_day
		# Silo (20/12) primeiro, depois o feno da mochila, depois a ração.
		if silo_hay >= need:
			silo_hay -= need
			silo_changed.emit()
			animal["fed_today"] = true
			fed += 1
			used += need
			continue
		var food := GameData.HAY if item_count(GameData.HAY) >= need else "feed"
		if item_count(food) >= need:
			remove_item(food, need)
			animal["fed_today"] = true
			fed += 1
			used += need
		else:
			hungry += 1
	if fed > 0:
		animals_changed.emit()
	return {"fed": fed, "used": used, "hungry": hungry}


func hungry_count(kinds: Array = []) -> int:
	return animals.filter(func(a: Dictionary) -> bool: return not a["fed_today"] and (kinds.is_empty() or kinds.has(a["kind"]))).size()


## Rações e feno somados (o cocho aceita os dois; o silo também).
func food_count() -> int:
	return item_count("feed") + item_count(GameData.HAY) + silo_hay


## O silo existe com o curral reformado.
func has_silo() -> bool:
	return shelter_open("curral")


func silo_capacity() -> int:
	return GameData.SILO_PER_LEVEL * maxi(1, upgrade_level("barn") - 1) if has_silo() else 0


## Nível do desenho da escotilha: 0 vazio, 1 baixo, 2 médio, 3 cheio.
func silo_level() -> int:
	if silo_hay <= 0 or silo_capacity() <= 0:
		return 0
	var fill := float(silo_hay) / float(silo_capacity())
	return 3 if fill > 0.66 else (2 if fill > 0.33 else 1)


# ---------------------------------------------------------------- acontecimentos do dia (História 4)

## Nevasca: 1 ou 2 dias por inverno, sorteados pelo ano (sempre neve; ninguém sai de casa).
func is_blizzard_day(for_day: int) -> bool:
	if GameData.season_of(for_day) != "winter":
		return false
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([weather_seed, GameData.year_of(for_day), "nevasca"])
	var first := rng.randi_range(4, 13)
	var second := rng.randi_range(15, 26) if rng.randf() < 0.5 else -1
	var at := GameData.day_of_season(for_day)
	return at == first or at == second


func blizzard_today() -> bool:
	return climate_enabled and is_blizzard_day(day)


## Apagão: tempestade no inverno, com o Projeto Luz feito. Postes e coreto não acendem.
func blackout_today() -> bool:
	return climate_enabled and season() == "winter" and weather_today == "tempestade" and is_restored("luz")


## Cheia do riacho: no verão, depois de 2 dias de tempestade. A ponte da Estrada fecha até o jogador
## levar 10 de madeira para a Dita; enquanto isso, peixe raro sobe o riacho.
func flood_active() -> bool:
	return has_flag("cheia_riacho")


## Correio atrasado: tempestade numa quarta.
func mail_late_on(for_day: int, weather: String) -> bool:
	return climate_enabled and GameData.weekday(for_day) == 3 and weather == "tempestade"


## Dá madeira para a Dita consertar a ponte. true se a cheia acabou.
func fix_flooded_bridge() -> bool:
	if not flood_active() or count_any("wood") < GameData.FLOOD_WOOD:
		return false
	remove_any("wood", GameData.FLOOD_WOOD)
	flags.erase("cheia_riacho")
	add_friendship("dita", GameData.TALK_POINTS)
	return true


func _happenings_new_day(crow: String) -> void:
	var streak := int(happenings.get("tempestades_seguidas", 0))
	streak = streak + 1 if weather_today == "tempestade" else 0
	happenings["tempestades_seguidas"] = streak
	if climate_enabled and season() == "summer" and streak >= 2 and not flood_active():
		set_flag("cheia_riacho")
	if season() != "summer" and flood_active():
		flags.erase("cheia_riacho") # a água baixa sozinha com o fim do verão
	if crow != "":
		happenings["corvos_dia"] = day


## Avisos da TV para amanhã (Pacote História 4).
func _tv_happenings(tomorrow_weather: String) -> Array[String]:
	var out: Array[String] = []
	if not climate_enabled:
		return out
	if is_blizzard_day(day + 1):
		out.append("Alerta de nevasca para amanhã! Ninguém vai sair de casa. Boa hora para visitar os vizinhos.")
	elif GameData.season_of(day + 1) == "winter" and tomorrow_weather == "tempestade" and is_restored("luz"):
		out.append("Com a tempestade de amanhã, a companhia de luz avisa: pode faltar energia nos postes da vila.")
	if mail_late_on(day + 1, tomorrow_weather):
		out.append("E com a tempestade, o caminhão do correio não deve conseguir descer amanhã.")
	if GameData.season_of(day + 1) == "summer" and weather_today == "tempestade" and tomorrow_weather == "tempestade" and not flood_active():
		out.append("Atenção, pescadores: dois dias de tempestade enchem o riacho. Cuidado com a ponte da Estrada.")
	return out


## O que muda hoje, para o aviso da manhã (vazio se nada).
func happenings_text() -> String:
	var parts: Array[String] = []
	if blizzard_today():
		parts.append("Nevasca: todo mundo ficou em casa. Visitar alguém hoje vale o dobro.")
	if blackout_today():
		parts.append("Apagão: com a tempestade, postes e coreto ficam apagados esta noite.")
	if flood_active():
		parts.append("Cheia do riacho: a ponte da Estrada fechou. A Dita conserta com %d de madeira." % GameData.FLOOD_WOOD)
	if int(happenings.get("correio_atrasado", -1)) == day:
		parts.append("Correio atrasado: com a tempestade, as cartas de hoje chegam amanhã.")
	if int(happenings.get("juca_mudou", -1)) == day:
		parts.append("O Juca chegou com a mochila, o estilingue e um sapo numa caixa de sapato: agora mora na fazenda, no quarto das crianças.")
	if int(happenings.get("juca_galinhas", -1)) == day:
		parts.append("O Juca passou o dia no galinheiro: duas galinhas dormiram no telhado e uma foi parar na horta. Vale ouvir o que ele tem a dizer.")
	# (O save só guarda números em happenings: o dia e a quantidade vão em chaves separadas.)
	if int(happenings.get("juca_ovos_dia", -1)) == day:
		var eggs := int(happenings.get("juca_ovos", 0))
		parts.append("Domingo: o Juca recolheu %d ovo%s e guardou no baú de casa." % [eggs, "" if eggs == 1 else "s"])
	if int(happenings.get("escola_flores_dia", -1)) == day:
		var pay := int(happenings.get("escola_flores", 0))
		parts.append(("Encomenda da escola: 3 flores entregues, %d moedas." % pay) if pay > 0
			else "A escola esperava 3 flores iguais (girassol, cravo ou margarida). Fica para segunda que vem.")
	parts.append_array(_year3_happenings())
	return " ".join(parts)


## Encerramento de capítulo pronto para mostrar: a fase da história aconteceu e ainda não foi vista.
## "" se nenhum (vai na ordem; os que dependem de história ainda não feita ficam de fora).
func next_chapter() -> String:
	for chapter: Dictionary in GameData.CHAPTERS:
		var id := String(chapter["id"])
		if not chapters_seen.has(id) and chapter_reached(id):
			return id
	return ""


func chapter_reached(id: String) -> bool:
	match id:
		"01_chegada":
			return quest_status("pipoca") != "" # o Seu Tião já deu a Pipoca
		"02_o_vale_acorda":
			return quest_status("mapa_do_pai") == "done" # a Joana abriu a Mina Velha
		"03_fartura_e_ameaca":
			# O Dr. Valter apareceu na praça (ou foi o dia dele, e a vila só fala disso por um mês).
			return int(happenings.get("valter_visitou", 0)) > 0 \
				or (day >= GameData.VALTER_VISIT_DAY and day < GameData.VALTER_VISIT_DAY + GameData.DAYS_PER_SEASON)
		"04_as_luzes":
			return season() == "winter" and is_restored("coreto") and is_restored("luz")
		"05_a_vila_cresce":
			return has_flag("votacao_feita") # a Associação votou
		"06_o_vale_que_fica":
			return has_flag("epilogo") # o Seu Tião falou na praça (Ano 3)
	return false


## População do vale para a placa do epílogo: quem já mora aqui, mais o jogador.
func population(skip: Array = []) -> int:
	var count := 1
	for npc_id: String in GameData.NPCS:
		if skip.has(npc_id) or GameData.VISITORS.has(npc_id):
			continue
		if GameData.npc_present(npc_id):
			count += 1
	return count


## Caderno da Marina: o peixe fisgou (mesmo que escape) fica "avistado". true se é novidade.
func see_fish(fish_id: String) -> bool:
	if not GameData.FISH.has(fish_id) or fish_seen.has(fish_id):
		return false
	fish_seen[fish_id] = day
	return true


## Caderno da Marina: chegou perto de uma borboleta (amarela, lilas ou branca). true se é novidade.
func see_butterfly(color_id: String) -> bool:
	if butterflies_seen.has(color_id) or not GameData.CADERNO_BUTTERFLIES.any(func(b: Dictionary) -> bool: return b["id"] == color_id):
		return false
	butterflies_seen[color_id] = day
	return true


## Guarda o feno da mochila no silo (até encher). Devolve quanto guardou.
func store_hay() -> int:
	if not has_silo():
		return 0
	var amount := mini(item_count(GameData.HAY), silo_capacity() - silo_hay)
	if amount <= 0:
		return 0
	remove_item(GameData.HAY, amount)
	silo_hay += amount
	silo_changed.emit()
	return amount


func _animal_ref(animal_id: int) -> Dictionary:
	for animal: Dictionary in animals:
		if animal["id"] == animal_id:
			return animal
	return {}


## Noite no pasto: quem comeu deixa um produto (o especial com carinho no máximo; não acumula),
## quem não comeu perde um coração. Retorna {"produced": n, "hungry": [nomes]}.
func _end_day_animals() -> Dictionary:
	var produced := 0
	var hungry: Array = []
	for animal: Dictionary in animals:
		var definition := GameData.get_animal(animal["kind"])
		if is_young(animal):
			# Filhote (20/12): cresce com comida E carinho no mesmo dia; não produz.
			if animal["fed_today"] and animal["petted_today"]:
				animal["care"] = int(animal.get("care", 0)) + 1
			if not animal["fed_today"]:
				animal["affection"] = maxi(int(animal["affection"]) - 1, 0)
				hungry.append(animal["name"])
			animal["fed_today"] = false
			animal["petted_today"] = false
			continue
		if animal["fed_today"]:
			# C3: a ovelha leva alguns dias para a lã; o porco não acha trufa no inverno.
			animal["days"] = int(animal.get("days", 0)) + 1
			var resting := definition.rests_in_winter and GameData.season_of(day) == "winter"
			if animal["product"] == "" and int(animal["days"]) >= definition.product_every and not resting:
				animal["product"] = definition.special_product_item_id if int(animal["affection"]) >= GameData.MAX_AFFECTION else definition.product_item_id
				animal["days"] = 0
				produced += 1
		else:
			animal["affection"] = maxi(int(animal["affection"]) - 1, 0)
			hungry.append(animal["name"])
		animal["fed_today"] = false
		animal["petted_today"] = false
	if not animals.is_empty():
		animals_changed.emit()
	return {"produced": produced, "hungry": hungry}


# ---------------------------------------------------------------- calendário e clima (Pacote I)

func season() -> String:
	return GameData.season_of(day)


func day_of_season() -> int:
	return GameData.day_of_season(day)


func year() -> int:
	return GameData.year_of(day)


## "Primavera, dia 3" (com o ano a partir do segundo).
func calendar_text() -> String:
	return GameData.calendar_text(day)


func is_wet_today() -> bool:
	return climate_enabled and GameData.WET_WEATHER.has(weather_today)


func is_storm() -> bool:
	return climate_enabled and weather_today == "tempestade"


## Clima de um dia: sorteio estável (mesma partida, mesmo dia, mesmo clima). O dia 1 é sempre de sol.
func roll_weather(for_day: int) -> String:
	if for_day <= 1:
		return "sol"
	if is_blizzard_day(for_day):
		return "neve"
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([weather_seed, for_day])
	var roll := rng.randf()
	var odds: Dictionary = GameData.WEATHER_ODDS[GameData.season_of(for_day)]
	for kind: String in odds:
		roll -= float(odds[kind])
		if roll < 0.0:
			return kind
	return "sol"


## Planta pode ser semeada hoje?
## Dá para plantar agora? Na estufa (C2), qualquer estação.
func crop_in_season(crop_id: String, map_id: String = "") -> bool:
	var crop := GameData.get_crop(crop_id)
	return crop != null and (GameData.INDOOR_FIELDS.has(map_id) or crop.grows_in(season()))


## Colheita de planta que rebrota: fica no lugar, voltando ao ponto de amadurecer de novo em regrow_days.
func regrow_crop(map_id: String, cell: Vector2i) -> void:
	var tile: Dictionary = farms[map_id][cell]
	var crop := GameData.get_crop(tile["crop_id"])
	tile["growth_days"] = maxi(crop.growth_days_required - crop.regrow_days, 0)
	farm_tile_changed.emit(map_id, cell)


# ---------------------------------------------------------------- fim do dia

## Ordem do plano §4.7: crescer o que foi regado, pagar a caixa de envio (uma vez, esvaziando-a),
## limpar rega, recuperar energia e só então avançar o dia. Quem salva é quem chamou.
## Retorna o resumo da noite: {"day": novo dia, "sold": [{item_id, quantity, earned}], "earned": total}.
## fainted: desmaiou (2h acordado, Pacote K; ou energia zerada) — acorda com metade da energia.
## faint_reason: "clock" (2h) ou "energy" (zerou a energia), só para o texto do resumo.
func end_day(fainted: bool = false, faint_reason: String = "clock") -> Dictionary:
	# Pacote V: os golens terminam o dia (do agora até as 2h) antes da noite fazer crescer a lavoura.
	var golem_work := _golems_end_day()
	# Corvos (Pacote T): antes de crescer, um pode comer uma planta longe dos espantalhos.
	var crow := _crows_at_night()
	for map_id: String in farms:
		var tiles: Dictionary = farms[map_id]
		for cell: Vector2i in tiles:
			var tile: Dictionary = tiles[cell]
			if tile["watered_today"] and tile.has("crop_id") \
					and not GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"]):
				tile["growth_days"] += 1
				# Adubo (Pacote T): uma noite regada a mais a cada duas (cresce ~50% mais rápido).
				if tile.get("fertilized", false):
					tile["fert_nights"] = int(tile.get("fert_nights", 0)) + 1
					if int(tile["fert_nights"]) % 2 == 0 and not GameData.get_crop(tile["crop_id"]).is_mature(tile["growth_days"]):
						tile["growth_days"] += 1
			tile["watered_today"] = false
			farm_tile_changed.emit(map_id, cell)
	var sold: Array = []
	var earned := 0
	# Ano 3: com a Cooperativa do Vale, a caixa rende 10% a mais (e o produto da semana, 50%).
	var coop := has_flag("cooperativa")
	var coop_item := GameData.coop_week_item(day) if coop else ""
	var coop_extra := 0
	var count := 0
	for entry: Dictionary in shipping_bin:
		var value: int = GameData.get_item(entry["item_id"]).sell_price * int(entry["quantity"])
		count += int(entry["quantity"])
		if coop:
			var rate := GameData.COOP_BONUS + (GameData.COOP_WEEK_BONUS if GameData.base_of(String(entry["item_id"])) == coop_item else 0.0)
			coop_extra += roundi(value * rate)
		# Primeira venda: o preço passa a aparecer (o resumo da manhã avisa).
		var discovered := not price_known(entry["item_id"])
		known_prices[GameData.base_of(String(entry["item_id"]))] = true
		if GameData.get_item(entry["item_id"]).kind == ItemDefinition.Kind.CROP:
			crops_shipped += int(entry["quantity"])
		sold.append({"item_id": entry["item_id"], "quantity": entry["quantity"], "earned": value,
			"price": GameData.get_item(entry["item_id"]).sell_price, "discovered": discovered})
		earned += value
	shipping_bin = []
	# Ano 3: o total vendido (Cooperativa) e o que a semana rendeu (feira boa, Pousada).
	if count > 0:
		happenings["itens_vendidos"] = items_sold() + count
	earned += coop_extra
	happenings["semana_vendas"] = int(happenings.get("semana_vendas", 0)) + earned
	if earned > 0:
		wallet += earned
		wallet_changed.emit(wallet)
		journal["earned"] = int(journal["earned"]) + earned
	shipping_changed.emit()
	var pasture := _end_day_animals()
	_pet_end_day()
	_horse_end_day()
	# Pacote U: a noite inteira das máquinas (de agora até as 6h), e o que fizeram desde ontem.
	factory_tick(GameData.DAY_START_MINUTES + 24 * 60 - minutes)
	var made := factory_made.duplicate()
	factory_made = {}
	# Efeitos das comidas (Pacote T) acabam ao dormir; a energia máxima extra sai antes da conta.
	if buffs.has("max_energy"):
		max_energy -= GameData.BUFF_MAX_ENERGY
		energy = mini(energy, max_energy)
	buffs = {}
	buffs_changed.emit()
	# Dormir esgotado (energia zerada) gripa: o dia seguinte começa com metade da energia.
	sick_today = climate_enabled and energy <= 0
	energy = max_energy / 2 if sick_today or fainted else max_energy
	# Ano 2: com a Bia no vale, desmaiar custa menos (ela cuida).
	var bia_cared := fainted and not sick_today and GameData.npc_present("bia")
	if bia_cared:
		energy = roundi(max_energy * GameData.FAINT_ENERGY_BIA)
	# Ano 2: quem não foi à assembleia fica sabendo pela carta.
	if day == GameData.VOTE_DAY and not has_flag("votacao_feita"):
		run_vote()
	day += 1
	minutes = GameData.DAY_START_MINUTES
	_clock_accum = 0.0
	time_changed.emit(minutes)
	var report := {"day": day, "sold": sold, "earned": earned, "animals": pasture, "sick": sick_today, "fainted": fainted,
		"faint_reason": faint_reason if fainted else "", "bia_cuidou": bia_cared, "coop_bonus": coop_extra}
	var arrived := _deliver_animal_orders()
	if not arrived.is_empty():
		report["animal_orders"] = arrived.map(func(a: Dictionary) -> String: return "%s (%s)" % [a["name"], GameData.get_animal(a["kind"]).display_name.to_lower()])
	if refresh_board():
		report["board_new"] = true
	var forged := _forge_new_day()
	if forged != "":
		report["forge_done"] = forged
	var built := _works_new_day()
	if built != "":
		report["works_done"] = built
	var restored_now := _restore_new_day()
	if not restored_now.is_empty():
		report["restored"] = restored_now
	# Ano 3: a semana da feira, a Pousada, a Cooperativa, a padaria e o epílogo (antes do correio, para
	# a carta de quem chegou vir na mesma manhã).
	_year3_new_day()
	var letters := mail_new_day(weather_tomorrow if climate_enabled else "sol") # (o tempo de hoje ainda é o de amanhã)
	if letters > 0:
		report["mail"] = letters
	var young_news := _young_new_day()
	if not young_news["grew"].is_empty():
		report["grew"] = young_news["grew"]
	if not young_news["born"].is_empty():
		report["born"] = young_news["born"]
	var new_photos := photos_new_day()
	if not new_photos.is_empty():
		report["photos"] = new_photos
	if GameData.birthday_on(day) != "":
		report["birthday"] = GameData.birthday_on(day)
	# Virada de estação: o que não cresce na estação nova morre (o solo continua arado).
	if GameData.day_of_season(day) == 1:
		var died := 0
		for map_id: String in farms:
			if GameData.INDOOR_FIELDS.has(map_id):
				continue # C2: na estufa nada morre na virada
			var tiles: Dictionary = farms[map_id]
			for cell: Vector2i in tiles:
				var tile: Dictionary = tiles[cell]
				if tile.has("crop_id") and not GameData.get_crop(tile["crop_id"]).grows_in(season()):
					clear_crop(map_id, cell)
					died += 1
		report["season"] = {"name": GameData.SEASON_NAMES[season()], "died": died}
	# Clima do dia novo: chuva, tempestade e neve regam tudo o que está arado.
	weather_today = weather_tomorrow
	weather_tomorrow = roll_weather(day + 1)
	_happenings_new_day(crow)
	_year2_new_day()
	_stories_new_day()
	var frost := _frost_night()
	if not frost.is_empty():
		report["frost"] = frost
	if is_wet_today():
		for map_id: String in farms:
			if GameData.INDOOR_FIELDS.has(map_id):
				continue # C2: a chuva de fora não rega a estufa
			var tiles: Dictionary = farms[map_id]
			for cell: Vector2i in tiles:
				if tiles[cell]["tilled"]:
					tiles[cell]["watered_today"] = true
					farm_tile_changed.emit(map_id, cell)
	report["sprinkled"] = _run_sprinklers()
	report["hives"] = _hives_new_day()
	report["trees"] = _trees_new_day()
	report["factory"] = made
	report["golems"] = golem_work
	report["crow"] = crow
	report["weather"] = weather_today if climate_enabled else "sol"
	report["forecast"] = weather_tomorrow if climate_enabled else "sol"
	report["festival"] = festival_today()
	report["festival_tomorrow"] = GameData.festival_on(day + 1)
	energy_changed.emit(energy, max_energy)
	weather_changed.emit()
	# Casamento (Pacote S): o noivado vira casamento na manhã seguinte ao pedido.
	if engaged != "":
		spouse = engaged
		engaged = ""
		married_day = day
		report["wedding"] = spouse
		relationship_changed.emit()
	report["achievements"] = check_achievements()
	report["recipes"] = check_recipe_milestones()
	return report


# ---------------------------------------------------------------- moradores e marcas

## Conta uma conversa e retorna o número dela (1 = primeira).
func register_talk(npc_id: String) -> int:
	npc_talks[npc_id] = int(npc_talks.get(npc_id, 0)) + 1
	# Amizade (Pacote K): a primeira conversa do dia conta pontos.
	var f := _friend(npc_id)
	if int(f["met_day"]) == 0:
		f["met_day"] = day
	if int(f["talk_day"]) != day:
		f["talk_day"] = day
		# Dia de festa (Pacote P): conversar na praça vale mais.
		var bonus := GameData.FESTIVAL_TALK_BONUS if festival_now() != "" else 0
		# Nevasca (Pacote História 4): todo mundo em casa, e quem visita vale o dobro.
		var points := (GameData.TALK_POINTS + bonus) * (2 if blizzard_today() else 1)
		add_friendship(npc_id, points)
	return npc_talks[npc_id]



# ---------------------------------------------------------------- falas por contexto (Pacote Falas)

## A fala da conversa de hoje com `npc_id` em `map_id`: {"pages": [...], "kind": "fala" | "despedida"}.
## Vazio quando o morador não tem falas de contexto (o jogo usa as falas antigas). Marca a fala como
## ouvida, e uma fala com "taste" ensina o gosto ao Diário.
func fala_for(npc_id: String, map_id: String) -> Dictionary:
	var lines := Falas.lines_of(npc_id)
	if lines.is_empty():
		return {}
	if int(falas["day"].get(npc_id, 0)) == day:
		var byes := Falas.farewells_of(npc_id)
		if byes.is_empty():
			return {}
		var bye_index := int(falas_rng(npc_id).randi() % byes.size())
		return {"pages": Falas.pages(String(byes[bye_index])), "kind": "despedida"}
	var valid: Array = []
	for entry: Array in lines:
		if Falas.matches(npc_id, entry[1], map_id):
			valid.append(entry)
	if valid.is_empty():
		return {}
	var heard: Array = falas["heard"].get(npc_id, [])
	var fresh := valid.filter(func(e: Array) -> bool: return not heard.has(String(e[0]).hash()))
	if fresh.is_empty():
		# Esgotou o grupo que vale agora: ele volta a valer (as outras falas continuam ouvidas).
		for entry: Array in valid:
			heard.erase(String(entry[0]).hash())
		fresh = valid
	var total := 0
	for entry: Array in fresh:
		total += Falas.weight(entry[1])
	var roll := int(falas_rng(npc_id).randi() % total)
	var chosen: Array = fresh[0]
	for entry: Array in fresh:
		roll -= Falas.weight(entry[1])
		if roll < 0:
			chosen = entry
			break
	heard.append(String(chosen[0]).hash())
	falas["heard"][npc_id] = heard
	falas["day"][npc_id] = day
	var taste: Array = chosen[1].get("taste", [])
	if taste.size() == 2:
		learn_taste(npc_id, String(taste[0]), String(taste[1]))
	return {"pages": Falas.pages(String(chosen[0])), "kind": "fala"}


## Sorteio estável por save, dia e morador (recarregar o jogo não troca a fala).
func falas_rng(npc_id: String) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("%d:%d:%s:%d" % [weather_seed, day, npc_id, (falas["heard"].get(npc_id, []) as Array).size()])
	return rng


## Quantas falas diferentes o morador já disse.
func falas_heard_count(npc_id: String) -> int:
	return (falas["heard"].get(npc_id, []) as Array).size()

# ---------------------------------------------------------------- amizade e pedidos (Pacote K)

func _friend(npc_id: String) -> Dictionary:
	if not friendship.has(npc_id):
		friendship[npc_id] = {"points": 0, "talk_day": 0, "gift_day": 0, "met_day": 0}
	return friendship[npc_id]


func friendship_points(npc_id: String) -> int:
	return int(friendship.get(npc_id, {}).get("points", 0))


func hearts(npc_id: String) -> int:
	return friendship_points(npc_id) / GameData.POINTS_PER_HEART


func add_friendship(npc_id: String, amount: int) -> void:
	if amount > 0 and has_buff("affinity"):
		amount = roundi(amount * GameData.BUFF_AFFINITY)
	var f := _friend(npc_id)
	f["points"] = clampi(int(f["points"]) + amount, 0, GameData.FRIENDSHIP_MAX)
	friendship_changed.emit(npc_id)
	check_achievements()


func gifted_today(npc_id: String) -> bool:
	return int(friendship.get(npc_id, {}).get("gift_day", 0)) == day


## Dá 1 do item ao morador. Retorna {ok, reason ("not_giftable", "already", "missing"), reaction, points}.
## Recusas não mudam nada.
func give_gift(npc_id: String, item_id: String) -> Dictionary:
	var definition := GameData.get_npc(npc_id)
	if definition == null or not GameData.is_giftable(item_id):
		return {"ok": false, "reason": "not_giftable"}
	if gifted_today(npc_id):
		return {"ok": false, "reason": "already"}
	if not remove_item(item_id, 1):
		return {"ok": false, "reason": "missing"}
	var reaction := definition.reaction_to(GameData.base_of(item_id))
	var points: int = GameData.GIFT_POINTS[reaction]
	# Qualidade (prata, ouro): o presente bom vale mais.
	var quality := GameData.quality_of(item_id)
	if quality != "" and points > 0:
		points = int(round(points * float(GameData.QUALITY_GIFT[quality])))
	var birthday := GameData.birthday_on(day) == npc_id
	if birthday:
		points *= GameData.BIRTHDAY_MULTIPLIER
	_friend(npc_id)["gift_day"] = day
	learn_taste(npc_id, GameData.base_of(item_id), reaction)
	add_friendship(npc_id, points)
	return {"ok": true, "reaction": reaction, "points": points, "birthday": birthday}


# ---------------------------------------------------------------- Diário: gostos e Ecos (12/12)

## Anota o que o morador acha de um item (a ficha do Diário só mostra o que já foi descoberto).
## "neutral" não entra na ficha; descobrir de novo não muda nada.
func learn_taste(npc_id: String, item_id: String, reaction: String) -> void:
	if reaction == "neutral" or not GameData.GIFT_POINTS.has(reaction) or GameData.get_npc(npc_id) == null:
		return
	var tastes: Dictionary = diary["tastes"].get(npc_id, {})
	if tastes.get(item_id, "") == reaction:
		return
	tastes[item_id] = reaction
	diary["tastes"][npc_id] = tastes
	journal_changed.emit()


## Gostos já descobertos: item -> reação.
func known_tastes(npc_id: String) -> Dictionary:
	return diary["tastes"].get(npc_id, {})


func eco_seen(eco_id: String) -> bool:
	return diary["ecos"].has(eco_id)


func eco_seen_day(eco_id: String) -> int:
	return int(diary["ecos"].get(eco_id, 0))


## Marca o Eco como visto (a primeira vez guarda o dia). false se o Eco não existe.
func see_eco(eco_id: String) -> bool:
	if not GameData.ECOS.has(eco_id):
		return false
	if not diary["ecos"].has(eco_id):
		diary["ecos"][eco_id] = day
		journal_changed.emit()
	return true


func ecos_seen_count() -> int:
	return GameData.ECO_ORDER.filter(eco_seen).size()


# ---------------------------------------------------------------- quests do roteiro (14/12)

## "" (não começou), "active" ou "done".
func quest_status(quest_id: String) -> String:
	if not quests.has(quest_id):
		return ""
	return "done" if int(quests[quest_id]["done"]) > 0 else "active"


## O passo atual (Dictionary do QuestBook) de uma quest em andamento; {} se não houver.
func quest_step(quest_id: String) -> Dictionary:
	if quest_status(quest_id) != "active":
		return {}
	var steps: Array = QuestBook.QUESTS[quest_id]["steps"]
	return steps[int(quests[quest_id]["step"])]


## Pode mostrar a pista no Jornal: conheceu o morador, tem os corações da pista e as condições.
func quest_hint_visible(quest_id: String) -> bool:
	if quest_status(quest_id) != "":
		return false
	var q: Dictionary = QuestBook.QUESTS[quest_id]
	var npc_id: String = q["npc"]
	if int(friendship.get(npc_id, {}).get("met_day", 0)) <= 0 or not GameData.npc_present(npc_id):
		return false
	return hearts(npc_id) >= int(q["hint"].get("hearts", 0)) and QuestBook.needs_met(q["hint"].get("needs", []))


## A quest do morador começa agora (conversando com ele em `map_id`)? Uma por morador por vez.
func quest_can_start(quest_id: String, map_id: String) -> bool:
	if quest_status(quest_id) != "":
		return false
	var q: Dictionary = QuestBook.QUESTS[quest_id]
	var npc_id: String = q["npc"]
	var start: Dictionary = q["start"]
	if not GameData.npc_present(npc_id) or hearts(npc_id) < int(start.get("hearts", 0)):
		return false
	if int(friendship.get(npc_id, {}).get("met_day", 0)) >= day:
		return false
	for other: String in QuestBook.ORDER:
		if other != quest_id and quest_status(other) == "active" and QuestBook.QUESTS[other]["npc"] == npc_id:
			return false
	return QuestBook.needs_met(start.get("needs", [])) and QuestBook.window_ok(start, map_id)


## Começa a quest (dá o que o morador entrega). Devolve o Eco a tocar quando o 1º passo é só uma
## cena (sem objetivo nem conversa) e termina na hora; "" no resto.
func start_quest(quest_id: String) -> String:
	if quest_status(quest_id) != "":
		return ""
	quests[quest_id] = {"step": 0, "started": day, "done": 0, "base": 0, "events": []}
	_begin_step(quest_id)
	var q: Dictionary = QuestBook.QUESTS[quest_id]
	var gifts: Dictionary = q.get("start_items", {})
	for item_id: String in gifts:
		add_item(item_id, int(gifts[item_id]))
	if q.has("start_animal"):
		give_animal(String(q["start_animal"]["kind"]), String(q["start_animal"].get("name", "")))
	journal_changed.emit()
	var step := quest_step(quest_id)
	if not step.has("goal") and not step.has("talk"):
		return advance_quest(quest_id)
	return ""


func _begin_step(quest_id: String) -> void:
	var step := quest_step(quest_id)
	quests[quest_id]["base"] = QuestBook.goal_base(step.get("goal", {}))


## Objetivo do passo atual: {"done", "have", "need", "missing"}.
func quest_goal_progress(quest_id: String) -> Dictionary:
	var step := quest_step(quest_id)
	if step.is_empty():
		return {"done": false, "have": 0, "need": 0, "missing": ""}
	return QuestBook.goal_progress(quest_id, step.get("goal", {}))


## Algo aconteceu no mapa para a quest (o chafariz à noite...). Passos sem conversa avançam sozinhos.
func quest_event(quest_id: String, event: String) -> bool:
	if quest_status(quest_id) != "active":
		return false
	var step := quest_step(quest_id)
	if String(step.get("goal", {}).get("event", "")) != event:
		return false
	(quests[quest_id]["events"] as Array).append(event)
	_auto_advance(quest_id)
	journal_changed.emit()
	return true


## Passo sem "talk" com o objetivo cumprido: segue para o próximo.
func _auto_advance(quest_id: String) -> void:
	var step := quest_step(quest_id)
	if not step.is_empty() and not step.has("talk") and quest_goal_progress(quest_id)["done"]:
		advance_quest(quest_id)


## Termina o passo atual (entregando os itens, se o objetivo for entrega) e segue; no último, conclui
## e dá a recompensa. Devolve o Eco a tocar ("" = nenhum).
func advance_quest(quest_id: String) -> String:
	var step := quest_step(quest_id)
	if step.is_empty():
		return ""
	var goal: Dictionary = step.get("goal", {})
	if String(goal.get("type", "")) == "items":
		for item_id: String in goal["items"]:
			remove_item(item_id, int(goal["items"][item_id]))
	elif String(goal.get("type", "")) == "variety":
		for item_id: String in QuestBook.variety_items(int(goal["count"])):
			remove_item(item_id, 1)
	var eco := String(step.get("eco", ""))
	var q: Dictionary = quests[quest_id]
	q["step"] = int(q["step"]) + 1
	if int(q["step"]) >= (QuestBook.QUESTS[quest_id]["steps"] as Array).size():
		q["step"] = (QuestBook.QUESTS[quest_id]["steps"] as Array).size() - 1
		q["done"] = day
		_quest_reward(quest_id)
	else:
		_begin_step(quest_id)
		_auto_advance(quest_id)
	journal_changed.emit()
	return eco


func _quest_reward(quest_id: String) -> void:
	var q: Dictionary = QuestBook.QUESTS[quest_id]
	var reward: Dictionary = q.get("reward", {})
	if int(reward.get("money", 0)) > 0:
		earn_money(int(reward["money"]))
	var items: Dictionary = reward.get("items", {})
	for item_id: String in items:
		add_item(item_id, int(items[item_id]))
	if int(reward.get("friendship", 0)) > 0:
		add_friendship(q["npc"], int(reward["friendship"]))
	if reward.has("flag"):
		set_flag(String(reward["flag"]))
	if reward.has("recipe"):
		learn_recipe(String(reward["recipe"]))
	if reward.has("clear_flag"):
		flags.erase(String(reward["clear_flag"]))


# ---------------------------------------------------------------- a mina na história (História 5)

## O objeto da história que está no chão deste andar agora ("" = nenhum): o lampião do Dito no andar 7
## (enquanto o Zeca espera por ele), o caderno do Bastião no 12 (até ser lido) e a Pedra-Mãe no 25
## (fica para sempre).
func mine_relic(floor_number: int) -> String:
	for relic_id: String in GameData.MINE_RELICS:
		if int(GameData.MINE_RELICS[relic_id]["floor"]) != floor_number:
			continue
		match relic_id:
			"lampiao":
				if quest_status("irmao_dito") == "active" and int(quests["irmao_dito"]["step"]) == 0:
					return relic_id
			"caderno":
				if not has_flag("caderno_bastiao"):
					return relic_id
			_:
				return relic_id
	return ""


## Usa o objeto da mina: {"message": texto, "eco": Eco a tocar ("" = nenhum), "taken": some do chão}.
func use_mine_relic(relic_id: String) -> Dictionary:
	match relic_id:
		"lampiao":
			if quest_event("irmao_dito", "lampiao"):
				return {"message": "Um lampião de ferro, frio e coberto de pó. No vidro, um D riscado de prego. É o do Dito: vale levar ao Seu Zeca.",
					"eco": "", "taken": true}
		"caderno":
			if not has_flag("caderno_bastiao"):
				set_flag("caderno_bastiao")
				journal_changed.emit()
				return {"message": "Um caderno de capa dura, embrulhado em lona: \"Projeto do ajudante de pedra, Eng. Bastião\". A Joana vai querer ver isso.",
					"eco": "caderno", "taken": true}
		"pedra_mae":
			if quest_event("pedra_mae", "pedra_mae"):
				return {"message": "A pedra é morna, feito bicho dormindo. A luz dela pulsa devagar, no ritmo da sua mão.",
					"eco": "pedra_mae", "taken": false}
			if eco_seen("pedra_mae"):
				return {"message": "A Pedra-Mãe brilha devagar, como quem respira. Daqui, as Pedras Luminosas do golem parecem render mais.",
					"eco": "", "taken": false}
			return {"message": "Uma Pedra Luminosa do tamanho de uma casa, brilhando devagar, como quem respira. A Joana precisa saber disso.",
				"eco": "", "taken": false}
	return {"message": "", "eco": "", "taken": false}


## Quadro de campeões do Empório: o nome do jogador depois do primeiro 1º lugar numa festa ("" antes).
func champion_name() -> String:
	for key: String in festivals:
		if int(festivals[key].get("place", 0)) == 1:
			return player_name if player_name != "" else "Fazenda do Alto"
	return ""


# ---------------------------------------------------------------- Ano 2 (20/12)

## Dia da Aurora (28 de outono, do Ano 2 em diante).
func aurora_day_today() -> bool:
	return year() >= 2 and season() == GameData.AURORA_SEASON and day_of_season() == GameData.AURORA_DAY


## Reunião na praça hoje: {"from", "to", "kind"} (assembleia da votação ou Dia da Aurora) ou {}.
func gathering_today() -> Dictionary:
	if day == GameData.VOTE_DAY and not has_flag("votacao_feita"):
		return {"from": GameData.VOTE_FROM, "to": GameData.VOTE_TO, "kind": "votacao"}
	if aurora_day_today():
		return {"from": GameData.AURORA_FROM, "to": GameData.AURORA_TO, "kind": "aurora"}
	if epilogue_due():
		return {"from": GameData.EPILOGUE_FROM, "to": GameData.EPILOGUE_TO, "kind": "epilogo"}
	return {}


## A reunião está acontecendo agora (no horário)?
func gathering_now() -> String:
	var g := gathering_today()
	if g.is_empty() or minutes < int(g["from"]) or minutes >= int(g["to"]):
		return ""
	return String(g["kind"])


## Os sinais de "vale vivo" para a votação (cada um vale um voto a mais pela vila).
func vote_signs() -> Array[String]:
	var out: Array[String] = []
	for project: String in ["chafariz", "feira", "luz", "coreto"]:
		if is_restored(project):
			out.append(project)
	if population() >= GameData.VOTE_POPULATION:
		out.append("populacao")
	if fish_seen.size() >= GameData.VOTE_FISH_REPORT and GameData.npc_present("marina"):
		out.append("relatorio_marina")
	if ecos_seen_count() >= GameData.VOTE_ECOS:
		out.append("ecos")
	if quest_status("moda_do_vale") == "done":
		out.append("moda_do_vale")
	return out


## A Associação vota (uma vez): {"vila": votos pelo riacho, "total": votantes, "signs": [...]}. Sem
## derrota: com a vila perdendo, a mineradora leva só uma licença pequena e o epílogo muda de tom.
func run_vote() -> Dictionary:
	if has_flag("votacao_feita"):
		return {"vila": int(happenings.get("votacao_vila", 0)), "total": int(happenings.get("votacao_total", 0)), "signs": vote_signs()}
	var signs := vote_signs()
	var total := population() - 1
	var vila := clampi(roundi(total * (0.3 + 0.7 * float(signs.size()) / GameData.VOTE_SIGNS)), 1, total)
	happenings["votacao_vila"] = vila
	happenings["votacao_total"] = total
	set_flag("votacao_feita")
	set_flag("riacho_salvo" if vila * 2 > total else "licenca_mineradora")
	journal_changed.emit()
	return {"vila": vila, "total": total, "signs": signs}


## O que o Dr. Valter diz hoje (e a visita conta para o capítulo 3).
func valter_lines() -> Array[String]:
	var out: Array[String] = []
	if day == GameData.VALTER_VISIT_DAY:
		if int(happenings.get("valter_visitou", 0)) <= 0:
			happenings["valter_visitou"] = day
		out.assign(GameData.VALTER_VISIT_LINES)
	elif has_flag("votacao_feita"):
		out.assign(GameData.VALTER_AFTER_LINES)
	else:
		out.assign(GameData.VALTER_VOTE_LINES)
	return out


## A carta que a Helena não mandou: inverno, dias 1 a 3, das 9h às 13h, com 5 corações (uma vez).
func helena_letter_now() -> bool:
	return season() == "winter" and day_of_season() <= GameData.HELENA_LETTER_DAYS and minutes >= 540 and minutes < 780 \
		and hearts("helena") >= GameData.HELENA_LETTER_HEARTS and not has_flag("carta_helena") and spouse != "helena"


## Manhã: o que as histórias de morador deixaram (21/12): o Juca no galinheiro, os ovos de domingo e
## a encomenda de flores da escola.
func _stories_new_day() -> void:
	# Cem galinhas: o dia do Juca no galinheiro passou (e ele errou tudo).
	if quest_status("cem_galinhas") == "active" and int(quests["cem_galinhas"]["step"]) == 0 and int(quests["cem_galinhas"]["started"]) < day:
		quest_event("cem_galinhas", "dia_do_juca")
		happenings["juca_galinhas"] = day
	# Casou com a Joana: o Juca muda junto para a fazenda (uma vez, com aviso).
	if spouse == "joana" and not has_flag("juca_na_fazenda"):
		set_flag("juca_na_fazenda")
		happenings["juca_mudou"] = day
	# Juca ajudante: aos domingos recolhe os ovos (vão para o baú de casa).
	if has_flag("juca_ajudante") and GameData.weekday(day) == GameData.JUCA_EGG_WEEKDAY:
		var eggs := 0
		for animal: Dictionary in animals:
			if String(animal["kind"]) == "chicken" and String(animal["product"]) != "":
				_chest_add(String(animal["product"]), 1)
				animal["product"] = ""
				eggs += 1
		if eggs > 0:
			happenings["juca_ovos_dia"] = day
			happenings["juca_ovos"] = eggs
			animals_changed.emit()
	# Encomenda de flores da escola: toda segunda, 3 flores iguais por um valor fixo.
	if has_flag("escola_flores") and GameData.weekday(day) == 1:
		happenings["escola_flores_dia"] = day
		happenings["escola_flores"] = 0
		for flower: String in GameData.SCHOOL_FLOWERS:
			if count_any(flower) >= GameData.SCHOOL_FLOWER_COUNT:
				remove_any(flower, GameData.SCHOOL_FLOWER_COUNT)
				earn_money(GameData.SCHOOL_FLOWER_PAY)
				happenings["escola_flores"] = GameData.SCHOOL_FLOWER_PAY
				break


# ---------------------------------------------------------------- Ano 3 (21/12)

## Itens vendidos pela caixa de envio no jogo todo (Cooperativa). Saves de antes contam pelo menos as
## colheitas vendidas.
func items_sold() -> int:
	return maxi(int(happenings.get("itens_vendidos", 0)), crops_shipped)


## Feiras boas seguidas (Pousada da Praça): semanas com feira em que a caixa rendeu FAIR_GOOD_EARNED.
func good_fairs() -> int:
	return int(happenings.get("feiras_boas", 0))


## A vila se reúne hoje para o epílogo (marcado e ainda não ouvido; em dia de festa, fica para depois).
func epilogue_due() -> bool:
	return has_flag("epilogo_marcado") and not has_flag("epilogo") and festival_today() == ""


## Manhã: fecha a semana da feira (domingo), traz a Pousada e a Cooperativa no Ano 3 (uma por semana),
## faz a compra da padaria (sexta) e marca o epílogo.
func _year3_new_day() -> void:
	if GameData.weekday(day) == 0:
		var saturday := day - 1
		if saturday >= 1 and is_restored("feira") and GameData.festival_on(saturday) == "":
			var good := int(happenings.get("semana_vendas", 0)) >= GameData.FAIR_GOOD_EARNED
			happenings["feiras_boas"] = good_fairs() + 1 if good else 0
			happenings["feira_semana_dia"] = day
		happenings["semana_vendas"] = 0
	if day < GameData.YEAR3_FIRST_DAY:
		return
	var last := int(happenings.get("ano3_chegada", 0))
	var free := last == 0 or day >= last + GameData.YEAR3_UNLOCK_GAP
	if free and not has_flag("pousada") and (good_fairs() >= GameData.POUSADA_FAIRS or day >= GameData.POUSADA_LATE_DAY):
		set_flag("pousada")
		happenings["pousada_dia"] = day
		happenings["ano3_chegada"] = day
		free = false
	if free and not has_flag("cooperativa") and GameData.npc_present(GameData.CITY_TRADER) \
			and (items_sold() >= GameData.COOP_ITEMS or day >= GameData.COOP_LATE_DAY):
		set_flag("cooperativa")
		happenings["cooperativa_dia"] = day
		happenings["ano3_chegada"] = day
	if has_flag("pousada") and has_flag("cooperativa") and int(happenings.get("epilogo_dia", 0)) == 0:
		happenings["epilogo_dia"] = int(happenings.get("ano3_chegada", day)) + GameData.EPILOGUE_GAP
	var epilogue := int(happenings.get("epilogo_dia", 0))
	if epilogue > 0 and day >= epilogue and not has_flag("epilogo_marcado") and festival_today() == "":
		set_flag("epilogo_marcado")
		happenings["epilogo_convite"] = day
	if has_flag("pousada") and GameData.weekday(day) == GameData.BAKERY_WEEKDAY:
		_bakery_order()


## Sexta: a padaria da Dona Nena leva do baú ovo, leite e farinha (até BAKERY_ORDER) e paga 25% a mais.
func _bakery_order() -> void:
	var value := 0
	var taken := 0
	for line: Array in GameData.BAKERY_ORDER:
		var left := int(line[1])
		for item_id: String in line[0]:
			for variant: String in GameData.quality_variants(item_id):
				var take := mini(left, chest_count(variant))
				if take <= 0:
					continue
				chest[variant] = chest_count(variant) - take
				if int(chest[variant]) <= 0:
					chest.erase(variant)
				value += GameData.get_item(variant).sell_price * take
				taken += take
				left -= take
	var pay := roundi(value * GameData.BAKERY_PAY)
	happenings["padaria_dia"] = day
	happenings["padaria"] = pay
	happenings["padaria_itens"] = taken
	if taken > 0:
		chest_changed.emit()
		earn_money(pay)


## Hóspede compra a lembrança do dia (uma vez por dia cada). false sem mudar nada se já comprou, se não
## é dia de visita dele ou se falta o item.
func sell_to_visitor(visitor_id: String) -> bool:
	var wish := GameData.visitor_wish(visitor_id, day)
	if wish == "" or visitor_bought(visitor_id) or not GameData.visitors_on(day).has(visitor_id) or count_any(wish) <= 0:
		return false
	var variant := ""
	for each: String in GameData.quality_variants(wish):
		if item_count(each) > 0:
			variant = each # a melhor que tiver (as variantes vêm da comum para a de ouro)
	remove_item(variant, 1)
	earn_money(GameData.visitor_price(variant))
	happenings["visita_" + visitor_id] = day
	happenings["visitas_vendas"] = int(happenings.get("visitas_vendas", 0)) + 1
	return true


func visitor_bought(visitor_id: String) -> bool:
	return int(happenings.get("visita_" + visitor_id, 0)) == day


## Quadro da Cooperativa (o produto da semana e o que o vale já vendeu).
func coop_board_text() -> String:
	var item := GameData.coop_week_item(day)
	var text := "Cooperativa do Vale. "
	if item != "":
		text += "Produto da semana: %s, pagando 50%% a mais na caixa de envio. " % GameData.item_name(item).to_lower()
	text += "Todo o resto rende 10%% a mais. O vale já mandou %d itens para fora." % items_sold()
	return text


## Avisos da manhã do Ano 3.
func _year3_happenings() -> Array[String]:
	var parts: Array[String] = []
	if int(happenings.get("pousada_dia", 0)) == day:
		parts.append("A Pousada da Praça abriu, a oeste da praça! A Dona Nena chegou. Nos fins de semana, hóspedes da cidade passeiam pela vila e compram lembranças.")
	if int(happenings.get("cooperativa_dia", 0)) == day:
		parts.append("A Cooperativa do Vale abriu no alto da vila. A caixa de envio rende 10% a mais, e o produto da semana, 50%.")
	elif has_flag("cooperativa") and GameData.weekday(day) == 1:
		parts.append("Cooperativa: o produto da semana é %s (paga 50%% a mais)." % GameData.item_name(GameData.coop_week_item(day)).to_lower())
	if int(happenings.get("padaria_dia", 0)) == day:
		var taken := int(happenings.get("padaria_itens", 0))
		parts.append(("Sexta de fornada: a padaria da Dona Nena levou %d ite%s do seu baú (ovo, leite e farinha) e pagou %d moedas." % [taken, "m" if taken == 1 else "ns", int(happenings.get("padaria", 0))])
			if taken > 0 else "Sexta de fornada: a Dona Nena procurou ovo, leite e farinha no baú de casa, mas não achou nada.")
	if int(happenings.get("feira_semana_dia", 0)) == day and not has_flag("pousada") and year() >= 2:
		var streak := good_fairs()
		parts.append(("A feira de ontem rendeu bem: %d semana%s seguida%s de feira boa." % [streak, "" if streak == 1 else "s", "" if streak == 1 else "s"])
			if streak > 0 else "A semana da feira foi fraca: a caixa de envio rendeu menos de %d moedas." % GameData.FAIR_GOOD_EARNED)
	if not GameData.visitors_on(day).is_empty():
		parts.append("Fim de semana: hóspedes da pousada passeiam pela %s. Eles compram lembranças do vale." % ("feira" if GameData.weekday(day) == GameData.FAIR_WEEKDAY else "praça"))
	if int(happenings.get("epilogo_convite", 0)) == day:
		parts.append("Hoje às 17h a vila se reúne na praça. O Seu Tião pediu que você fosse.")
	return parts


## Manhã do Ano 2: o Seu Zeca adoece no inverno (quest "Coração de pescador").
func _year2_new_day() -> void:
	if year() >= 2 and season() == "winter" and day_of_season() >= GameData.ZECA_SICK_FROM_DAY \
			and GameData.npc_present("bia") and quest_status("coracao_pescador") == "" and not has_flag("zeca_doente") \
			and not has_flag("pesca_inverno"):
		set_flag("zeca_doente")
		happenings["zeca_doente_desde"] = day


## Mascate fora de época: hoje é o dia extra da estação (Ano 2 em diante).
func mascate_extra_today() -> bool:
	return year() >= 2 and day_of_season() == GameData.mascate_extra_day(day) and festival_today() == ""


## A barraca do Mascate está aberta agora (no sábado da feira ou no dia extra, das 9h às 18h).
func mascate_open() -> bool:
	if fair_open():
		return true
	return mascate_extra_today() and (not clock_enabled or (minutes >= GameData.SHOP_OPEN_MINUTES and minutes < 1080))


## O que a barraca vende hoje: as raridades da feira (sábado) ou 1 só no dia extra.
func stall_stock(stall: String) -> Array:
	var stock := GameData.fair_stock(day, stall)
	if stall == "mascate" and not fair_day() and mascate_extra_today():
		return stock.slice(0, GameData.MASCATE_EXTRA_ITEMS)
	return stock


## Carga que cada Pedra Luminosa dá ao golem (mais depois da Pedra-Mãe).
func golem_stone_charge() -> int:
	return GameData.GOLEM_STONE_CHARGE_MAE if has_flag("pedra_mae") else GameData.GOLEM_STONE_CHARGE


## O que a conversa com o morador faz pelas quests, agora, em `map_id`:
## {"kind": "start"|"report"|"remind", "quest": id, "lines": [...]} ou {} (nada de quest).
func quest_talk(npc_id: String, map_id: String) -> Dictionary:
	for quest_id: String in QuestBook.ORDER:
		if quest_status(quest_id) != "active":
			continue
		var step := quest_step(quest_id)
		var talk: Dictionary = step.get("talk", {})
		if talk.is_empty() or String(talk["npc"]) != npc_id:
			continue
		var progress := quest_goal_progress(quest_id)
		if progress["done"] and QuestBook.window_ok(talk, map_id):
			return {"kind": "report", "quest": quest_id, "lines": step.get("lines", [])}
		if step.has("remind") and not progress["done"]:
			var remind := String(step["remind"])
			return {"kind": "remind", "quest": quest_id, "lines": [remind % progress["missing"] if remind.contains("%s") else remind]}
	for quest_id: String in QuestBook.ORDER:
		if QuestBook.QUESTS[quest_id]["npc"] == npc_id and quest_can_start(quest_id, map_id):
			return {"kind": "start", "quest": quest_id, "lines": QuestBook.QUESTS[quest_id]["start_lines"]}
	return {}


## Moradores que o jogador já conheceu, na ordem em que conheceu (empate: ordem do jogo).
func met_npcs() -> Array[String]:
	var out: Array[String] = []
	for npc_id: String in GameData.NPCS:
		if int(friendship.get(npc_id, {}).get("met_day", 0)) > 0:
			out.append(npc_id)
	var order: Array = GameData.NPCS.keys()
	out.sort_custom(func(a: String, b: String) -> bool:
		var da := int(friendship[a]["met_day"])
		var db := int(friendship[b]["met_day"])
		return da < db or (da == db and order.find(a) < order.find(b)))
	return out


# ---------------------------------------------------------------- restaurar o vale

static func _empty_restore() -> Dictionary:
	return {"donated": {}, "done": {}, "restored": {}, "pending": [], "fair_week": -1, "fair_bought": {}}


func is_restored(project_id: String) -> bool:
	return restore.get("restored", {}).has(project_id)


func restore_given(collection_id: String, key: String) -> int:
	return int(restore["donated"].get(collection_id, {}).get(key, 0))


func restore_collection_done(collection_id: String) -> bool:
	return restore["done"].has(collection_id)


## Coleções completas do projeto (0 a 3).
func restore_project_progress(project_id: String) -> int:
	var count := 0
	for collection_id: String in GameData.RESTORE_PROJECTS[project_id]["collections"]:
		if restore_collection_done(collection_id):
			count += 1
	return count


## Projeto com as coleções completas, esperando a manhã para ficar pronto.
func restore_pending(project_id: String) -> bool:
	return (restore["pending"] as Array).has(project_id)


## Itens da mochila (variantes exatas) que servem para a chave da coleção.
func restore_candidates(key: String) -> Array[String]:
	var out: Array[String] = []
	for item_id: String in GameData.all_item_ids():
		if item_count(item_id) > 0 and GameData.restore_accepts(key, item_id):
			out.append(item_id)
	# A pior qualidade primeiro (a de ouro fica para vender).
	out.sort_custom(func(a: String, b: String) -> bool:
		return GameData.QUALITIES.find(GameData.quality_of(a)) < GameData.QUALITIES.find(GameData.quality_of(b)))
	return out


## Doa o que falta da chave (até o que tem na mochila, pior qualidade primeiro). Retorna
## {"given": quantos, "collection_done": bool, "project_done": bool, "reward": [item, qtd] ou []}.
func restore_donate(collection_id: String, key: String) -> Dictionary:
	var out := {"given": 0, "collection_done": false, "project_done": false, "reward": []}
	var spec := GameData.restore_collection(collection_id)
	if spec.is_empty() or not spec["items"].has(key) or restore_collection_done(collection_id):
		return out
	var missing := int(spec["items"][key]) - restore_given(collection_id, key)
	for item_id: String in restore_candidates(key):
		if missing <= 0:
			break
		var amount := mini(missing, item_count(item_id))
		remove_item(item_id, amount)
		missing -= amount
		out["given"] = int(out["given"]) + amount
	if int(out["given"]) == 0:
		return out
	if not restore["donated"].has(collection_id):
		restore["donated"][collection_id] = {}
	restore["donated"][collection_id][key] = restore_given(collection_id, key) + int(out["given"])
	var complete := true
	for k: String in spec["items"]:
		if restore_given(collection_id, k) < int(spec["items"][k]):
			complete = false
	if complete:
		restore["done"][collection_id] = day
		var reward: Array = spec["reward"]
		if String(reward[0]) == "coins":
			earn_money(int(reward[1]))
		elif not add_item(reward[0], int(reward[1])):
			_chest_add(reward[0], int(reward[1]))
		out["collection_done"] = true
		out["reward"] = reward
		var project_id := GameData.restore_project_of(collection_id)
		if restore_project_progress(project_id) == GameData.RESTORE_PROJECTS[project_id]["collections"].size():
			restore["pending"].append(project_id)
			out["project_done"] = true
	restore_changed.emit()
	return out


## Manhã: os projetos completos ficam prontos; com os três, o coreto também. Retorna os ids.
func _restore_new_day() -> Array[String]:
	var done: Array[String] = []
	for project_id: String in restore["pending"]:
		restore["restored"][project_id] = day
		done.append(project_id)
	restore["pending"] = []
	if not is_restored(GameData.RESTORE_FINAL) and GameData.RESTORE_PROJECTS.keys().all(is_restored):
		restore["restored"][GameData.RESTORE_FINAL] = day
		earn_money(GameData.RESTORE_FINAL_REWARD)
		done.append(GameData.RESTORE_FINAL)
	if not done.is_empty():
		restore_changed.emit()
		check_achievements()
	return done


## A feira está aberta agora? (feira restaurada, sábado, sem festa, das 9h às 18h)
func fair_open() -> bool:
	if not is_restored("feira") or GameData.weekday(day) != GameData.FAIR_WEEKDAY or festival_today() != "":
		return false
	return not clock_enabled or (minutes >= GameData.SHOP_OPEN_MINUTES and minutes < 1080)


## Hoje é dia de feira (com a feira restaurada), a qualquer hora: as barracas ficam montadas.
func fair_day() -> bool:
	return is_restored("feira") and GameData.weekday(day) == GameData.FAIR_WEEKDAY and festival_today() == ""


## Quantos deste item ainda dá para comprar nesta feira (receita: 1, e 0 se já sabe).
func fair_left(item_id: String) -> int:
	var limit := GameData.FAIR_LIMIT
	if item_id.begins_with(GameData.FAIR_RECIPE):
		limit = 0 if knows_recipe(item_id.trim_prefix(GameData.FAIR_RECIPE)) else 1
	if int(restore.get("fair_week", -1)) != GameData.board_week(day):
		return limit
	return maxi(0, limit - int(restore["fair_bought"].get(item_id, 0)))


## Compra 1 raridade da feira. false sem mudar nada se não está à venda, acabou, falta dinheiro ou espaço.
func fair_buy(item_id: String) -> bool:
	var price := -1
	var stock: Array = GameData.fair_stock(day) if fair_open() else (stall_stock("mascate") if mascate_open() else [])
	for entry: Array in stock:
		if entry[0] == item_id:
			price = int(entry[1])
	var recipe := item_id.begins_with(GameData.FAIR_RECIPE)
	if price < 0 or fair_left(item_id) <= 0 or (not recipe and not has_room_for(item_id)) or not spend_money(price):
		return false
	if int(restore.get("fair_week", -1)) != GameData.board_week(day):
		restore["fair_week"] = GameData.board_week(day)
		restore["fair_bought"] = {}
	restore["fair_bought"][item_id] = int(restore["fair_bought"].get(item_id, 0)) + 1
	if recipe:
		learn_recipe(item_id.trim_prefix(GameData.FAIR_RECIPE))
	else:
		add_item(item_id, 1)
	return true


# ---------------------------------------------------------------- quadro de avisos

## Pedidos da semana do quadro. Na virada da semana, os da semana passada saem (sem multa) e entram
## BOARD_PER_WEEK novos, sorteados com semente fixa pela semana. Retorna true se trocou.
func refresh_board() -> bool:
	var week := GameData.board_week(day)
	if int(board.get("week", -1)) == week:
		return false
	board["week"] = week
	board["requests"] = _make_board_requests(week)
	return true


## O que pode ser pedido agora: colheitas e coleta da estação; peixe com a vara; ovo e leite com os
## animais; pedra, minério, madeira e fibra com as ferramentas. [item, mínimo, máximo].
func _board_pool() -> Array:
	var season_id := season()
	var pool: Array = []
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		if crop.grows_in(season_id):
			pool.append([crop.harvest_item_id, 3, 6])
	for item_id: String in GameData.FORAGE[season_id]:
		pool.append([item_id, 1, 3])
	if has_flag("fishing_rod"):
		for fish_id: String in GameData.FISH:
			var f: Dictionary = GameData.FISH[fish_id]
			if (f["seasons"] as Array).has(season_id) and int(f["rarity"]) < 2 and String(f.get("zone", "")) != "fundo" \
					and (not (f.get("waters", []) as Array).has("lago_subterraneo") or mine_deepest() >= GameData.MINE_LAKE_FROM):
				pool.append([fish_id, 1, 2])
	if animal_count("chicken") > 0:
		pool.append(["egg", 2, 5])
	if animal_count("cow") > 0:
		pool.append(["milk", 1, 3])
	if has_flag("pickaxe"):
		pool.append_array([["stone", 8, 15], ["copper_ore", 3, 6]])
	if has_flag("axe"):
		pool.append_array([["wood", 10, 20], ["fiber", 5, 10]])
	# D1: pedidos extras em dados (a partir do ano 2), só do que o jogador já consegue.
	for extra: Dictionary in GameData.BOARD_EXTRAS.entries:
		if int(extra.get("year", 1)) > year():
			continue
		if extra.has("animal") and animal_count(String(extra["animal"])) == 0:
			continue
		if extra.has("flag") and not has_flag(String(extra["flag"])):
			continue
		if extra.has("placed") and placed_count("farm", String(extra["placed"])) == 0:
			continue
		pool.append([String(extra["item"]), int(extra["min"]), int(extra["max"])])
	return pool


func _make_board_requests(week: int) -> Array:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash("quadro_%d" % week)
	# B1: quem já mora no vale e prega recados (a ordem do catálogo mantém o sorteio estável).
	var npcs: Array = GameData.present_npcs().filter(func(n: String) -> bool: return not GameData.board_notes(n).is_empty() and n != GameData.CITY_TRADER)
	var pool := _board_pool()
	var out: Array = []
	for i in mini(GameData.BOARD_PER_WEEK, npcs.size()):
		if pool.is_empty():
			break
		var npc_id: String = npcs.pop_at(rng.randi_range(0, npcs.size() - 1))
		var pick: Array = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		var item_id: String = pick[0]
		var quantity := rng.randi_range(int(pick[1]), int(pick[2]))
		if GameData.get_npc(npc_id).simple_requests:
			quantity = maxi(1, quantity / 2) # criança pede pouquinho
		var price := GameData.get_item(item_id).sell_price
		var reward := int(round((price * quantity * GameData.BOARD_PAY + GameData.BOARD_BONUS) / 10.0)) * 10
		var notes: Array = GameData.board_notes(npc_id)
		var note := String(notes[rng.randi_range(0, notes.size() - 1)]) % board_amount_text(item_id, quantity)
		out.append({"id": "w%d_%d" % [week, i], "npc": npc_id, "item": item_id, "quantity": quantity,
			"reward": reward, "note": note, "done": false})
	# História 3: o pedido da cidade do Seu Elias, toda semana, pagando a mais.
	if GameData.npc_present(GameData.CITY_TRADER) and not pool.is_empty():
		var pick: Array = pool.pop_at(rng.randi_range(0, pool.size() - 1))
		var item_id: String = pick[0]
		var quantity := rng.randi_range(int(pick[1]), int(pick[2])) * 2
		var price := GameData.get_item(item_id).sell_price
		var reward := int(round((price * quantity * GameData.BOARD_PAY * GameData.CITY_ORDER_BONUS + GameData.BOARD_BONUS) / 10.0)) * 10
		var notes: Array = GameData.board_notes(GameData.CITY_TRADER)
		out.append({"id": "c%d" % week, "npc": GameData.CITY_TRADER, "item": item_id, "quantity": quantity, "reward": reward,
			"note": String(notes[rng.randi_range(0, notes.size() - 1)]) % board_amount_text(item_id, quantity), "done": false})
	return out


## "5× Nabo".
static func board_amount_text(item_id: String, quantity: int) -> String:
	return "%d× %s" % [quantity, GameData.item_name(item_id).to_lower()]


func board_requests() -> Array:
	return board.get("requests", [])


## Pedido do quadro ainda aberto de quem pediu ({} se não tiver).
func board_request_for(npc_id: String) -> Dictionary:
	for r: Dictionary in board_requests():
		if r["npc"] == npc_id and not r["done"]:
			return r
	return {}


func board_request(request_id: String) -> Dictionary:
	for r: Dictionary in board_requests():
		if r["id"] == request_id:
			return r
	return {}


## Entrega um pedido do quadro: tira os itens, paga, dá amizade. false sem mudar nada se já entregou
## ou se falta item.
func deliver_board(request_id: String) -> bool:
	var r := board_request(request_id)
	if r.is_empty() or r["done"] or not remove_any(r["item"], int(r["quantity"])):
		return false
	r["done"] = true
	board["done_total"] = int(board.get("done_total", 0)) + 1
	earn_money(int(r["reward"]))
	add_friendship(r["npc"], GameData.BOARD_POINTS)
	check_achievements()
	return true


## Pedido aberto do morador ("" se não houver, se ainda não abriu ou se já foi entregue).
## Abre a partir do dia seguinte ao que se conheceram, com os corações pedidos.
func open_request(npc_id: String) -> String:
	var request_id := GameData.request_for(npc_id)
	if request_id == "" or is_request_done(request_id):
		return ""
	var request: Dictionary = GameData.REQUESTS[request_id]
	var met := int(friendship.get(npc_id, {}).get("met_day", 0))
	if met == 0 or met >= day or hearts(npc_id) < int(request["hearts"]):
		return ""
	return request_id


func is_request_done(request_id: String) -> bool:
	return bool(requests.get(request_id, {}).get("done", false))


## O morador pede (uma vez por dia, na conversa). Retorna true se deve dizer o pedido hoje.
func should_ask_request(request_id: String) -> bool:
	return int(requests.get(request_id, {}).get("asked_day", 0)) != day


func mark_request_asked(request_id: String) -> void:
	if not requests.has(request_id):
		requests[request_id] = {"done": false, "asked_day": 0}
	requests[request_id]["asked_day"] = day


## Entrega o pedido: tira os itens, paga e soma amizade. false (sem mudar nada) se faltar item.
func deliver_request(request_id: String) -> bool:
	if not GameData.REQUESTS.has(request_id) or is_request_done(request_id):
		return false
	var request: Dictionary = GameData.REQUESTS[request_id]
	if open_request(request["npc"]) != request_id:
		return false
	if not remove_any(request["item"], int(request["quantity"])):
		return false
	if not requests.has(request_id):
		requests[request_id] = {"done": false, "asked_day": day}
	requests[request_id]["done"] = true
	earn_money(int(request["reward"]))
	add_friendship(request["npc"], GameData.REQUEST_POINTS)
	return true


# ---------------------------------------------------------------- pesca e coleta (Pacote L)

func has_fishing_rod() -> bool:
	return has_shop_tool(GameData.FISHING_ROD)


func buy_fishing_rod() -> bool:
	return buy_shop_tool(GameData.FISHING_ROD)


## Ferramentas extras do Empório (vara, picareta): uma de cada, guardadas como flag.
func has_shop_tool(tool_id: String) -> bool:
	return GameData.SHOP_TOOLS.has(tool_id) and has_flag(tool_id)


## Compra no Empório. false sem mudar nada se já tiver ou faltar dinheiro.
func buy_shop_tool(tool_id: String) -> bool:
	if not GameData.SHOP_TOOLS.has(tool_id) or has_shop_tool(tool_id):
		return false
	if not spend_money(price(int(GameData.SHOP_TOOLS[tool_id]["price"]))):
		return false
	set_flag(tool_id)
	inventory_changed.emit()
	return true


## Pedras do dia num mapa de mineração (uma vez por dia, quando o mapa abre): as que sobraram de
## ontem somem e nascem ROCKS_PER_DAY novas nas células livres informadas. Sorteio fixo pelo dia.
func refresh_rocks(map_id: String, free_cells: Array[Vector2i]) -> void:
	var entry: Dictionary = rocks.get(map_id, {})
	if not entry.is_empty() and int(entry["day"]) == day:
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([weather_seed, day, map_id, "rocks"])
	var options := free_cells.duplicate()
	for i in range(options.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Vector2i = options[i]
		options[i] = options[j]
		options[j] = tmp
	var total := 0
	for kind: String in GameData.ROCKS:
		total += int(GameData.ROCKS[kind]["weight"])
	var cells := {}
	for cell: Vector2i in options.slice(0, GameData.ROCKS_PER_DAY):
		var pick := rng.randi_range(1, total)
		for kind: String in GameData.ROCKS:
			pick -= int(GameData.ROCKS[kind]["weight"])
			if pick <= 0:
				cells[cell_to_key(cell)] = kind
				break
	rocks[map_id] = {"day": day, "cells": cells}
	rocks_changed.emit(map_id)


func rock_at(map_id: String, cell: Vector2i) -> String:
	return String(rocks.get(map_id, {}).get("cells", {}).get(cell_to_key(cell), ""))


## Pedra quebrada: some do chão e o minério vai para a mochila. Retorna o item ("" se não havia pedra).
func break_rock(map_id: String, cell: Vector2i) -> String:
	var kind := rock_at(map_id, cell)
	if kind == "":
		return ""
	var drop: String = GameData.ROCKS[kind]["drop"]
	if not has_room_for(drop):
		return ""
	rocks[map_id]["cells"].erase(cell_to_key(cell))
	add_item(drop, 1 + (1 if luck_roll() else 0))
	rocks_changed.emit(map_id)
	record("mined", drop)
	return drop


## Sorteia o peixe que mordeu, pela estação, hora e clima de agora.
## C4: isca que vale agora neste mapa ("" = nenhuma: sem isca, ou vara de nível 1).
func active_bait(map_id: String) -> String:
	if not bool(GameData.ROD_LEVELS[upgrade_level("fishing_rod")]["bait"]):
		return ""
	for bait_id: String in GameData.BAITS:
		var maps: Array = GameData.BAITS[bait_id]["maps"]
		if item_count(bait_id) > 0 and (maps.is_empty() or maps.has(map_id)):
			return bait_id
	return ""


## Pacote Águas: deep = a boia caiu no fundo (lançada longe). Cada água tem a sua lista; de vez em
## quando sai um achado (GameData.FISH_FINDS) em vez de peixe.
func roll_fish(rng: RandomNumberGenerator, bait_id: String = "", map_id: String = "", deep: bool = false) -> String:
	# Quest "O Tucunaré Velho" (14/12): na janela certa, metade das mordidas na lagoa da fazenda é dele.
	if map_id == "farm" and quest_status("tucunare_velho") == "active" and not quest_goal_progress("tucunare_velho")["done"] \
			and season() == "summer" and is_wet_today() and minutes >= 1080 and minutes < 1200 and rng.randf() < 0.5:
		return "tucunare_velho"
	# História 5, "A Pedra-Mãe": no lago subterrâneo, enquanto a Joana espera, um terço das mordidas é do Peixe-Eco.
	if map_id.begins_with("mine") and quest_status("pedra_mae") == "active" and int(quests["pedra_mae"]["step"]) == 0 \
			and not quest_goal_progress("pedra_mae")["done"] and rng.randf() < 0.35:
		return "peixe_eco"
	# Lendários (21/12): o Dourado-Rei no riacho (verão, das 6h às 9h, ou na cheia) e a Carpa de Pedra
	# no Poço da Pedreira (inverno, das 12h às 14h), com a quest ativa: 40% das mordidas.
	if map_id == "road" and _legend_on("dourado_rei") and season() == "summer" \
			and ((minutes >= 360 and minutes < 540) or flood_active()) and rng.randf() < 0.4:
		return "dourado_rei"
	if map_id == "quarry" and _legend_on("carpa_de_pedra") and season() == "winter" \
			and minutes >= 720 and minutes < 840 and rng.randf() < 0.4:
		return "carpa_de_pedra"
	# Achado no anzol: nunca no primeiro peixe da vida (a primeira fisgada é sempre peixe).
	if map_id != "" and journal_count("caught") > 0 and rng.randf() < GameData.FISH_FIND_CHANCE:
		return _pick_weighted(rng, GameData.FISH_FINDS, "bota_velha")
	var water := GameData.water_of(map_id)
	var weights := GameData.fish_weights(season(), minutes, is_wet_today(), water, deep)
	weights.erase("tucunare_velho")
	weights.erase("peixe_eco")
	weights.erase("dourado_rei")
	weights.erase("carpa_de_pedra")
	# Sorte e isca (Pacote T; C4: cada isca dobra os raros quantas vezes diz GameData.BAITS).
	var boosts := (1 if has_luck() else 0) + (int(GameData.BAITS[bait_id]["rare"]) if GameData.BAITS.has(bait_id) else 0) \
		+ (1 if has_flag("vara_dito") else 0) \
		+ (1 if has_flag("pesca_inverno") and season() == "winter" else 0) # a vara do Dito e a pesca de inverno do Zeca
	if map_id == "road" and flood_active():
		boosts += 1 # cheia: peixe raro sobe o riacho
	for fish_id: String in weights:
		if GameData.FISH.has(fish_id) and int(GameData.FISH[fish_id]["weight"]) <= GameData.RARE_FISH_WEIGHT:
			weights[fish_id] = int(weights[fish_id]) * (1 << boosts) * (GameData.DEEP_RARE_MULT if deep else 1)
	return _pick_weighted(rng, weights, "lambari")


## A quest do lendário está ativa e o peixe ainda não foi pescado.
func _legend_on(quest_id: String) -> bool:
	return quest_status(quest_id) == "active" and not quest_goal_progress(quest_id)["done"]


func _pick_weighted(rng: RandomNumberGenerator, weights: Dictionary, fallback: String) -> String:
	var total := 0
	for key: String in weights:
		total += int(weights[key])
	if total <= 0:
		return fallback
	var pick := rng.randi_range(1, total)
	for key: String in weights:
		pick -= int(weights[key])
		if pick <= 0:
			return key
	return fallback


## Tamanho (cm) do peixe fisgado: os grandes são mais raros (a curva puxa para o mínimo); com sorte,
## um pouco maiores.
func roll_fish_size(fish_id: String, rng: RandomNumberGenerator, deep: bool = false) -> int:
	var size: Array = GameData.FISH[fish_id]["size"]
	var curve := 1.7 if not has_luck() else 1.3
	if deep:
		curve = minf(curve, GameData.DEEP_SIZE_CURVE)
	var t := pow(rng.randf(), curve)
	return int(roundf(lerpf(float(size[0]), float(size[1]), t)))


## Maior já pescado da espécie (0 = nunca pescou).
func fish_record(fish_id: String) -> int:
	return int(fish_records.get(fish_id, 0))


## Anota o peixe pescado; true se bateu o recorde da espécie (o primeiro de cada uma também conta).
func record_fish_size(fish_id: String, cm: int) -> bool:
	if cm <= fish_record(fish_id):
		return false
	fish_records[fish_id] = cm
	return true


## Faz nascer a coleta do dia num mapa (uma vez por dia; o mapa chama ao abrir), escolhendo
## entre as células livres que ele informa. O que não é da estação murcha. Sorteio fixo pelo
## dia e mapa: abrir o mapa de novo não muda nada.
func refresh_forage(map_id: String, free_cells: Array[Vector2i]) -> void:
	var entry: Dictionary = forage.get(map_id, {})
	if not entry.is_empty() and int(entry["day"]) == day:
		return
	var items: Dictionary = entry.get("items", {})
	var in_season: Array = GameData.FORAGE.get(season(), [])
	for key: String in items.keys():
		if not in_season.has(items[key]):
			items.erase(key)
	var spawn := GameData.FORAGE_FIRST_DAY if entry.is_empty() else GameData.FORAGE_PER_DAY
	# Chafariz restaurado: a nascente traz mais coleta.
	if is_restored("chafariz"):
		spawn += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([weather_seed, day, map_id])
	var options := free_cells.duplicate()
	for i in range(options.size() - 1, 0, -1): # embaralha com o sorteio fixo do dia
		var j := rng.randi_range(0, i)
		var tmp: Vector2i = options[i]
		options[i] = options[j]
		options[j] = tmp
	for cell: Vector2i in options:
		if spawn <= 0 or items.size() >= GameData.FORAGE_MAX or in_season.is_empty():
			break
		var key := cell_to_key(cell)
		if items.has(key) or debris_at(map_id, cell) != "" or placed_at(map_id, cell) != "" or has_tree(map_id, cell):
			continue
		items[key] = in_season[rng.randi_range(0, in_season.size() - 1)]
		spawn -= 1
	forage[map_id] = {"day": day, "items": items}
	forage_changed.emit(map_id)


func forage_at(map_id: String, cell: Vector2i) -> String:
	return String(forage.get(map_id, {}).get("items", {}).get(cell_to_key(cell), ""))


## Pega o item do chão para a mochila. "" se não houver nada ali.
func pick_forage(map_id: String, cell: Vector2i) -> String:
	var item_id := forage_at(map_id, cell)
	if item_id == "" or not has_room_for(item_id):
		return ""
	forage[map_id]["items"].erase(cell_to_key(cell))
	add_item(item_id, 1 + (1 if luck_roll() else 0))
	forage_changed.emit(map_id)
	record("foraged", item_id)
	return item_id


# ---------------------------------------------------------------- cozinha (Pacote R)

func has_kitchen() -> bool:
	return upgrade_level("house") >= 2


## Tem os ingredientes da receita na mochila e o prato cabe (os ingredientes gastos liberam espaço).
func can_cook(dish_id: String) -> bool:
	if not GameData.RECIPES.has(dish_id) or not knows_recipe(dish_id):
		return false
	return _fits_after(GameData.RECIPES[dish_id]["ingredients"], dish_id)


## Tem tudo de materials e o resultado cabe depois de gastá-los (os que zeram liberam espaço).
func _fits_after(materials: Dictionary, result_id: String) -> bool:
	var freed := 0
	for item_id: String in materials:
		if count_any(item_id) < int(materials[item_id]):
			return false
		# Qualidades que acabam (gasta-se a pior primeiro) liberam espaço.
		var left := int(materials[item_id])
		for variant: String in GameData.quality_variants(item_id):
			var have := item_count(variant)
			if have > 0 and left >= have:
				freed += 1
			left = maxi(0, left - have)
	return item_count(result_id) > 0 or used_slots() - freed < backpack_slots()


## Só os ingredientes (para a tela dizer se falta ingrediente ou espaço).
func has_ingredients(dish_id: String) -> bool:
	var ingredients: Dictionary = GameData.RECIPES.get(dish_id, {}).get("ingredients", {})
	for item_id: String in ingredients:
		if count_any(item_id) < int(ingredients[item_id]):
			return false
	return not ingredients.is_empty()


# ---------------------------------------------------------------- relacionamento (Pacote S)

func is_married() -> bool:
	return spouse != ""


## Pedido de casamento com o pingente: {"ok": bool, "reason": "accept"/"hearts"/"house"/"married"/
## "not_candidate"/"no_pendant"}. Aceito: o pingente vai com ela e o casamento é na manhã seguinte.
func propose(npc_id: String) -> Dictionary:
	if not GameData.MARRIAGE_CANDIDATES.has(npc_id):
		return {"ok": false, "reason": "not_candidate"}
	if spouse != "" or engaged != "":
		return {"ok": false, "reason": "married"}
	if item_count(GameData.PENDANT) <= 0:
		return {"ok": false, "reason": "no_pendant"}
	if hearts(npc_id) < GameData.PROPOSAL_HEARTS:
		return {"ok": false, "reason": "hearts"}
	if upgrade_level("house") < GameData.PROPOSAL_HOUSE_LEVEL:
		return {"ok": false, "reason": "house"}
	remove_item(GameData.PENDANT, 1)
	if equipped == GameData.PENDANT:
		equip("hoe")
	engaged = npc_id
	add_friendship(npc_id, GameData.REQUEST_POINTS)
	relationship_changed.emit()
	return {"ok": true, "reason": "accept"}


## Fala de coração ainda não vista para os corações de agora (o maior limite alcançado), ou 0.
func pending_heart_event(npc_id: String) -> int:
	var events: Dictionary = GameData.HEART_EVENTS.get(npc_id, {})
	var seen: Array = heart_events.get(npc_id, [])
	var best := 0
	var needs: Dictionary = GameData.HEART_EVENT_NEEDS.get(npc_id, {})
	for threshold: int in events:
		# Cena que espera uma história (a de 6 da Helena, depois da carta que ela não mandou).
		if needs.has(threshold) and not has_flag(String(needs[threshold])):
			continue
		if hearts(npc_id) >= threshold and not seen.has(threshold) and threshold > best:
			best = threshold
	return best


## O que a fala de coração deixa (Pacote História 4): itens, marca. Devolve o aviso ("" sem nada).
func apply_heart_reward(npc_id: String, threshold: int) -> String:
	var reward: Dictionary = GameData.HEART_REWARDS.get(npc_id, {}).get(threshold, {})
	if reward.is_empty():
		return ""
	var items: Dictionary = reward.get("items", {})
	for item_id: String in items:
		if not add_item(item_id, int(items[item_id]), false):
			_chest_add(item_id, int(items[item_id])) # mochila cheia: vai para o baú de casa
	if reward.has("flag"):
		set_flag(String(reward["flag"]))
	return String(reward.get("message", ""))


func mark_heart_event(npc_id: String, threshold: int) -> void:
	var seen: Array = heart_events.get(npc_id, [])
	if not seen.has(threshold):
		seen.append(threshold)
		seen.sort()
	heart_events[npc_id] = seen


## Marmita de manhã (uma por dia, se couber): o prato que quem casou preparou, ou "".
func take_spouse_gift(npc_id: String) -> String:
	if npc_id != spouse or spouse == "" or spouse_gift_day == day or minutes >= GameData.SPOUSE_GIFT_UNTIL:
		return ""
	var dish: String = GameData.SPOUSE_GIFTS[(day + married_day) % GameData.SPOUSE_GIFTS.size()]
	if not add_item(dish, 1):
		return ""
	spouse_gift_day = day
	return dish


# ---------------------------------------------------------------- baú de casa

func chest_count(item_id: String) -> int:
	return int(chest.get(item_id, 0))


## Guarda no baú (sem limite). Retorna false sem mudar nada se não tiver na mochila.
func store_in_chest(item_id: String, quantity: int) -> bool:
	if quantity <= 0 or not remove_item(item_id, quantity):
		return false
	chest[item_id] = chest_count(item_id) + quantity
	chest_changed.emit()
	return true


## Tira do baú para a mochila (precisa caber). Retorna false sem mudar nada se não der.
func take_from_chest(item_id: String, quantity: int) -> bool:
	if quantity <= 0 or chest_count(item_id) < quantity or not add_item(item_id, quantity, false):
		return false
	chest[item_id] = chest_count(item_id) - quantity
	if chest[item_id] == 0:
		chest.erase(item_id)
	chest_changed.emit()
	return true


## Cozinha um prato no fogão: gasta os ingredientes e põe o prato na mochila (e no diário).
## any_stove: fogão fora de casa (o da Debug Room), que não depende da reforma da cozinha.
func cook(dish_id: String, any_stove := false) -> bool:
	if not (has_kitchen() or any_stove) or not can_cook(dish_id):
		return false
	var ingredients: Dictionary = GameData.RECIPES[dish_id]["ingredients"]
	for item_id: String in ingredients:
		remove_any(item_id, int(ingredients[item_id]))
	add_item(dish_id, 1)
	record("cooked", dish_id)
	return true


## Come um prato: devolve energia (não cura a gripe). Retorna a mensagem, ou "" se não puder.
func eat_food(item_id: String) -> String:
	if not GameData.is_food(item_id) or item_count(item_id) <= 0:
		return ""
	# Pacote T: de barriga cheia só se come pelo efeito novo (ou para curar a gripe).
	var fresh: Array[String] = []
	for buff: String in GameData.RECIPES[item_id].get("buffs", []):
		if (buff == "cure" and sick_today) or (buff != "cure" and not buffs.has(buff)):
			fresh.append(buff)
	if energy >= max_energy and fresh.is_empty():
		return "Você está sem fome agora. Guarde para depois."
	remove_item(item_id, 1)
	var parts := PackedStringArray()
	for buff in fresh:
		_apply_buff(buff)
		parts.append(GameData.BUFFS[buff]["name"])
	var gain := mini(int(GameData.RECIPES[item_id]["energy"]), max_energy - energy)
	energy += gain
	energy_changed.emit(energy, max_energy)
	var text := "%s: +%d de energia" % [GameData.item_name(item_id), gain]
	if not parts.is_empty():
		text += ". " + ", ".join(parts) + ("" if fresh.size() == 1 and fresh[0] == "cure" else " até dormir")
	return text + "."


## Chá de ervas (Pacote K): cura a gripe e dá energia. "" se não puder (sem chá, ou já está bem).
func drink_medicine(item_id: String) -> String:
	if not GameData.is_medicine(item_id) or item_count(item_id) <= 0:
		return ""
	if not sick_today and energy >= max_energy:
		return "Você está bem. Guarde o chá para quando precisar."
	remove_item(item_id, 1)
	var cured := sick_today
	sick_today = false
	energy = mini(max_energy, energy + GameData.MEDICINE_ENERGY)
	energy_changed.emit(energy, max_energy) # o HUD também tira o "gripado"
	return "%s: %s+%d de energia." % [GameData.item_name(item_id), "gripe curada, " if cured else "", GameData.MEDICINE_ENERGY]


func talk_count(npc_id: String) -> int:
	return int(npc_talks.get(npc_id, 0))


func has_flag(flag: String) -> bool:
	return flags.get(flag, false)


func set_flag(flag: String) -> void:
	flags[flag] = true


# ---------------------------------------------------------------- receitas (Pacote T)

func knows_recipe(recipe_id: String) -> bool:
	return known_recipes.has(recipe_id) or String(GameData.RECIPE_SOURCES.get(recipe_id, {}).get("type", "")) == "start"


## Aprende a receita (fogão ou bancada). Retorna false se já sabia ou se não existe.
func learn_recipe(recipe_id: String) -> bool:
	if GameData.recipe_kind(recipe_id) == "" or knows_recipe(recipe_id):
		return false
	known_recipes[recipe_id] = day
	recipe_learned.emit(recipe_id)
	return true


## Marcas do diário cumpridas: aprende as receitas delas. Retorna as novas.
func check_recipe_milestones() -> Array[String]:
	var learned: Array[String] = []
	for recipe_id: String in GameData.RECIPE_SOURCES:
		var source: Dictionary = GameData.RECIPE_SOURCES[recipe_id]
		if String(source["type"]) != "milestone" or knows_recipe(recipe_id):
			continue
		var progress := mine_deepest() if source["category"] == "mine_floor" else journal_count(source["category"], String(source.get("item", "")))
		if progress >= int(source["target"]):
			learn_recipe(recipe_id)
			learned.append(recipe_id)
	return learned


## Receita que o morador ensina agora (corações alcançados e ainda não sabe), ou "".
func pending_friend_recipe(npc_id: String) -> String:
	var best := ""
	var best_hearts := 99
	for recipe_id: String in GameData.RECIPE_SOURCES:
		var source: Dictionary = GameData.RECIPE_SOURCES[recipe_id]
		if String(source["type"]) != "friend" or source["npc"] != npc_id or knows_recipe(recipe_id):
			continue
		if hearts(npc_id) >= int(source["hearts"]) and int(source["hearts"]) < best_hearts:
			best = recipe_id
			best_hearts = int(source["hearts"])
	return best


## Programa de culinária de hoje (domingo): a receita da TV aprendida hoje (reprise) ou a próxima
## que ainda não sabe. "" se hoje não tem programa ou se já aprendeu todas.
func tv_recipe_today() -> String:
	if not GameData.is_tv_cooking_day(day):
		return ""
	for recipe_id: String in GameData.TV_RECIPES:
		if int(known_recipes.get(recipe_id, 0)) == day and day > START_DAY:
			return recipe_id
	for recipe_id: String in GameData.TV_RECIPES:
		if not knows_recipe(recipe_id):
			return recipe_id
	return ""


## Programa do canal da TV (0 = Vale Vivo, 1 = Cozinha do Vale, 2 = Dicas da Roça): as falas, já com o
## que o canal dá (receita aprendida no domingo, preço revelado na cotação do dia).
func tv_program(channel: int) -> Array[String]:
	match channel:
		0:
			var tomorrow := weather_tomorrow if climate_enabled else "sol"
			var lines := GameData.tv_lines(tomorrow, day)
			lines[0] = "Boa noite, Vale Verde! Aqui é o Vale Vivo. Primeiro, a previsão do tempo."
			lines.append_array(_tv_happenings(tomorrow))
			lines.append(GameData.tv_nature_tip(day))
			return lines
		1:
			return _tv_cooking_lines()
		_:
			var lines: Array[String] = ["Olá, gente da roça! Começa o Dicas da Roça.",
				"Dica do dia: " + GameData.TV_TIPS[day % GameData.TV_TIPS.size()]]
			lines.append(_tv_price_line())
			return lines


func _tv_cooking_lines() -> Array[String]:
	var show := GameData.TV_COOKING_SHOW
	var recipe := tv_recipe_today()
	if recipe != "":
		var title := GameData.item_name(recipe)
		var lines: Array[String] = ["Bom dia! Começa agora o programa %s!" % show,
			"Hoje vamos fazer %s: %s. Anote aí!" % [title.to_lower(), GameData.ingredients_text(recipe)]]
		if not learn_recipe(recipe):
			lines[1] = "Reprise de hoje: %s (%s). Você já anotou essa." % [title.to_lower(), GameData.ingredients_text(recipe)]
		return lines
	var lines: Array[String] = ["Bem-vindos à %s! Hoje, um segredo de cozinha." % show]
	if GameData.is_tv_cooking_day(day):
		lines[0] = "O programa %s de hoje é reprise: você já sabe todas as receitas dele!" % show
	# Uma receita que ainda falta (de outro jeito que não a TV): o que leva e como aprender.
	var missing: Array[String] = []
	for recipe_id: String in GameData.RECIPE_SOURCES:
		var kind := String(GameData.RECIPE_SOURCES[recipe_id]["type"])
		if kind != "tv" and kind != "start" and not knows_recipe(recipe_id) and GameData.RECIPES.has(recipe_id):
			missing.append(recipe_id)
	if not missing.is_empty():
		var recipe_id := missing[day % missing.size()]
		lines.append("Sabia que dá para fazer %s? Leva %s. Para aprender: %s." % [GameData.item_name(recipe_id).to_lower(),
			GameData.ingredients_text(recipe_id), GameData.recipe_hint(recipe_id)])
	else:
		lines.append("Você já sabe todas as receitas do vale! Que tal cozinhar algo especial hoje?")
	for tv_recipe: String in GameData.TV_RECIPES:
		if not knows_recipe(tv_recipe):
			lines.append("E domingo tem receita nova aqui na %s. Não perca!" % show)
			break
	return lines


## Cotação do dia (canal 3): revela o preço de um item da mochila que ainda não foi vendido (um por dia;
## assistir de novo repete o mesmo).
func _tv_price_line() -> String:
	if tv_price_day != day:
		var candidates: Array[String] = []
		for item_id: String in inventory:
			var item := GameData.get_item(item_id)
			if item != null and item.sell_price > 0 and not price_known(item_id) and not candidates.has(GameData.base_of(item_id)):
				candidates.append(GameData.base_of(item_id))
		if candidates.is_empty():
			return "Cotação do dia: hoje não tenho nada novo para você. Traga na mochila algo que nunca vendeu!"
		candidates.sort()
		tv_price_day = day
		tv_price_item = candidates[day % candidates.size()]
		known_prices[GameData.base_of(tv_price_item)] = true
	if tv_price_item == "":
		return "Cotação do dia: hoje não tenho nada novo para você. Traga na mochila algo que nunca vendeu!"
	return "Cotação do dia: %s está valendo %d moedas na caixa de envio! Anotado na sua mochila." % [
		GameData.item_name(tv_price_item).to_lower(), GameData.get_item(tv_price_item).sell_price]


## Livro de receita do Empório: paga e aprende. false sem mudar nada se já sabe ou falta dinheiro.
func buy_recipe_book(recipe_id: String) -> bool:
	var source: Dictionary = GameData.RECIPE_SOURCES.get(recipe_id, {})
	if String(source.get("type", "")) != "book" or knows_recipe(recipe_id):
		return false
	if not spend_money(price(int(source["price"]))):
		return false
	learn_recipe(recipe_id)
	return true


# ---------------------------------------------------------------- bancada (Pacote T)

## Tem os materiais (na mochila) da receita da bancada.
func has_craft_materials(item_id: String) -> bool:
	var materials: Dictionary = GameData.CRAFT_RECIPES.get(item_id, {}).get("materials", {})
	for material: String in materials:
		if item_count(material) < int(materials[material]):
			return false
	return not materials.is_empty()


## Sabe a receita, tem os materiais e o resultado cabe na mochila.
func can_craft(item_id: String) -> bool:
	if not GameData.CRAFT_RECIPES.has(item_id) or not knows_recipe(item_id):
		return false
	return _fits_after(GameData.CRAFT_RECIPES[item_id]["materials"], item_id)


## Fabrica na bancada: gasta os materiais e põe o resultado ("amount") na mochila.
func craft(item_id: String) -> bool:
	if not can_craft(item_id):
		return false
	var recipe: Dictionary = GameData.CRAFT_RECIPES[item_id]
	for material: String in recipe["materials"]:
		remove_any(material, int(recipe["materials"][material]))
	add_item(item_id, int(recipe["amount"]))
	return true


# ---------------------------------------------------------------- efeitos das comidas (Pacote T)

func has_buff(buff: String) -> bool:
	return buffs.has(buff)


func _apply_buff(buff: String) -> void:
	if buff == "cure":
		sick_today = false
		energy_changed.emit(energy, max_energy) # o HUD tira o "gripado"
		return
	if buffs.has(buff):
		return
	buffs[buff] = true
	if buff == "max_energy":
		max_energy += GameData.BUFF_MAX_ENERGY
		energy += GameData.BUFF_MAX_ENERGY
		energy_changed.emit(energy, max_energy)
	buffs_changed.emit()


## Andar: 1.25 com o Pé ligeiro.
func speed_multiplier() -> float:
	return GameData.BUFF_SPEED if has_buff("speed") else 1.0


## Preço no Empório (Lábia: 10% de desconto, arredondado).
func price(base: int) -> int:
	if base <= 0:
		return base
	var value := float(base)
	if has_buff("charisma"):
		value *= GameData.BUFF_DISCOUNT
	# O livro-caixa (História 2): a Cida espalhou que você é freguesia de confiança.
	if has_flag("freguesia"):
		value *= GameData.FREGUESIA_DISCOUNT
	return roundi(value)


## Sortudo (comida) ou amuleto de quartzo na mochila.
func has_luck() -> bool:
	return has_buff("luck") or item_count(GameData.AMULET) > 0


## Sorteio da sorte: com sorte, LUCK_EXTRA_CHANCE de vir um a mais. Fixo pelo dia e pela ordem.
func luck_roll() -> bool:
	if not has_luck():
		return false
	_luck_count += 1
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([weather_seed, day, "sorte", _luck_count])
	return rng.randf() < GameData.LUCK_EXTRA_CHANCE


# ---------------------------------------------------------------- objetos no chão (Pacote T)

func placed_at(map_id: String, cell: Vector2i) -> String:
	return String(placed.get(map_id, {}).get(cell_to_key(cell), ""))


## Põe o objeto na célula (a célula livre quem confere é o mapa). false sem mudar nada se o item
## não vai nesse mapa, não está na mochila, a célula já tem objeto ou está arada.
func place_item(map_id: String, cell: Vector2i, item_id: String) -> bool:
	if not GameData.PLACEABLES.get(item_id, []).has(GameData.base_map(map_id)) or item_count(item_id) <= 0:
		return false
	if placed_at(map_id, cell) != "" or is_tilled(map_id, cell) or debris_at(map_id, cell) != "":
		return false
	remove_item(item_id, 1)
	if not placed.has(map_id):
		placed[map_id] = {}
	placed[map_id][cell_to_key(cell)] = item_id
	placed_changed.emit(map_id)
	if GameData.ARTISAN.get(item_id, {}).get("auto", false):
		_start_auto(map_id, cell)
	return true


## Recolhe o objeto para a mochila (precisa caber). Retorna o item, ou "".
func pick_up(map_id: String, cell: Vector2i) -> String:
	var item_id := placed_at(map_id, cell)
	if item_id == "" or not add_item(item_id, 1, false):
		return ""
	# Máquina de produtos recolhida: o produto pronto (ou o insumo, se não ficou pronto) vai para o baú.
	var work := artisan_at(map_id, cell)
	if not work.is_empty():
		if artisan_ready(map_id, cell):
			_chest_add(work["output"], 1)
		elif String(work["input"]) != "":
			_chest_add(work["input"], int(work["amount"]))
		artisan[map_id].erase(cell_to_key(cell))
		artisan_changed.emit(map_id)
	placed[map_id].erase(cell_to_key(cell))
	placed_changed.emit(map_id)
	return item_id


# ---------------------------------------------------------------- máquinas de produtos

## Minuto absoluto de agora (o relógio das máquinas de produtos).
func absolute_minutes() -> int:
	return day * 1440 + minutes


func artisan_at(map_id: String, cell: Vector2i) -> Dictionary:
	return artisan.get(map_id, {}).get(cell_to_key(cell), {})


func artisan_ready(map_id: String, cell: Vector2i) -> bool:
	var work := artisan_at(map_id, cell)
	return not work.is_empty() and absolute_minutes() >= int(work["ready_at"])


## Minutos que faltam (0 = pronto ou parada).
func artisan_minutes_left(map_id: String, cell: Vector2i) -> int:
	var work := artisan_at(map_id, cell)
	return 0 if work.is_empty() else maxi(0, int(work["ready_at"]) - absolute_minutes())


## Põe o insumo (a variante exata da mochila) na máquina parada. false sem mudar nada se a máquina não
## aceita, está ocupada ou falta quantidade.
func artisan_load(map_id: String, cell: Vector2i, item_id: String) -> bool:
	var machine := placed_at(map_id, cell)
	var amount := GameData.artisan_amount(machine, item_id)
	if not GameData.is_artisan(machine) or amount <= 0 or not artisan_at(map_id, cell).is_empty() or not remove_item(item_id, amount):
		return false
	var spec: Dictionary = GameData.ARTISAN[machine]
	if not artisan.has(map_id):
		artisan[map_id] = {}
	artisan[map_id][cell_to_key(cell)] = {"input": item_id, "amount": amount,
		"output": GameData.with_quality(GameData.artisan_output(machine, item_id), GameData.artisan_quality(machine, item_id)),
		"ready_at": absolute_minutes() + int(spec["minutes"])}
	artisan_changed.emit(map_id)
	return true


## Pega o produto pronto. Retorna o item, ou "" (não está pronto, ou a mochila está cheia).
func artisan_collect(map_id: String, cell: Vector2i) -> String:
	if not artisan_ready(map_id, cell):
		return ""
	var output := String(artisan_at(map_id, cell)["output"])
	if not add_item(output, 1):
		return ""
	artisan[map_id].erase(cell_to_key(cell))
	record("crafted", output)
	if GameData.ARTISAN.get(placed_at(map_id, cell), {}).get("auto", false):
		_start_auto(map_id, cell) # C1: a colmeia recomeça sozinha
	artisan_changed.emit(map_id)
	return output


# ---------------------------------------------------------------- colmeia (C1)

## Máquina sem insumo (colmeia) começa um ciclo agora.
func _start_auto(map_id: String, cell: Vector2i) -> void:
	var machine := placed_at(map_id, cell)
	if not artisan.has(map_id):
		artisan[map_id] = {}
	artisan[map_id][cell_to_key(cell)] = {"input": "", "amount": 0, "output": honey_at(map_id, cell),
		"ready_at": absolute_minutes() + int(GameData.ARTISAN[machine]["minutes"])}
	artisan_changed.emit(map_id)


## Mel que a colmeia faz aqui: o da flor madura mais próxima (até HIVE_RADIUS células; empate: a
## primeira na ordem do catálogo). Sem flor: mel silvestre.
func honey_at(map_id: String, cell: Vector2i) -> String:
	var best := ""
	var best_distance := INF
	var tiles: Dictionary = farms.get(map_id, {})
	for spot: Vector2i in tiles:
		var tile: Dictionary = tiles[spot]
		var crop_id := String(tile.get("crop_id", ""))
		if not GameData.HONEY_FLOWERS.has(crop_id) or not GameData.get_crop(crop_id).is_mature(int(tile.get("growth_days", 0))):
			continue
		var distance := Vector2(spot - cell).length()
		if distance > GameData.HIVE_RADIUS + 0.01:
			continue
		var order := GameData.HONEY_FLOWERS.keys().find(crop_id)
		if distance < best_distance - 0.01 or (absf(distance - best_distance) <= 0.01 and order < GameData.HONEY_FLOWERS.keys().find(best)):
			best = crop_id
			best_distance = distance
	return GameData.HONEY_FLOWERS[best] if best != "" else String(GameData.ARTISAN["beehive"]["output"])


## Manhã: as colmeias que ainda não têm mel pronto conferem a flor; no inverno não andam (o
## relógio delas fica um dia para trás). Retorna quantas colmeias têm mel pronto.
func _hives_new_day() -> int:
	var ready := 0
	for map_id: String in artisan:
		for key: String in artisan[map_id]:
			var cell := key_to_cell(key)
			var machine := placed_at(map_id, cell)
			if not GameData.ARTISAN.get(machine, {}).get("auto", false):
				continue
			var work: Dictionary = artisan[map_id][key]
			if artisan_ready(map_id, cell):
				ready += 1
				continue
			if season() == GameData.HIVE_OFF_SEASON:
				work["ready_at"] = int(work["ready_at"]) + GameData.MIDNIGHT_MINUTES
			work["output"] = honey_at(map_id, cell)
			if artisan_ready(map_id, cell):
				ready += 1
		artisan_changed.emit(map_id)
	return ready


func placed_count(map_id: String, item_id: String) -> int:
	var count := 0
	for key: String in placed.get(map_id, {}):
		if placed[map_id][key] == item_id:
			count += 1
	return count


## Palha na terra arada (lavoura nova): protege da geada até a colheita. false se não der.
func mulch(map_id: String, cell: Vector2i) -> bool:
	if GameData.INDOOR_FIELDS.has(map_id) or not is_tilled(map_id, cell) or get_tile(map_id, cell).get("mulched", false):
		return false
	if not remove_item(GameData.MULCH, 1):
		return false
	farms[map_id][cell]["mulched"] = true
	farm_tile_changed.emit(map_id, cell)
	return true


## Geada (lavoura nova): de manhã, num dia de geada, as plantas ao ar livre que não aguentam frio e
## estão sem palha ficam marcadas (colheita sem qualidade). Retorna {"hit", "safe"} ou {} sem geada.
func _frost_night() -> Dictionary:
	if not climate_enabled or weather_today != GameData.FROST_WEATHER:
		return {}
	var hit := 0
	var safe := 0
	for map_id: String in farms:
		if GameData.INDOOR_FIELDS.has(map_id):
			continue
		var tiles: Dictionary = farms[map_id]
		for cell: Vector2i in tiles:
			var tile: Dictionary = tiles[cell]
			if not tile.has("crop_id") or GameData.get_crop(tile["crop_id"]).frost_hardy:
				continue
			if tile.get("mulched", false):
				safe += 1
			elif not tile.get("frosted", false):
				tile["frosted"] = true
				hit += 1
				farm_tile_changed.emit(map_id, cell)
	return {"hit": hit, "safe": safe}


## Adubo na terra arada (uma vez até a colheita). false sem mudar nada se não der.
func fertilize(map_id: String, cell: Vector2i) -> bool:
	if not is_tilled(map_id, cell) or get_tile(map_id, cell).get("fertilized", false):
		return false
	if not remove_item(GameData.FERTILIZER, 1):
		return false
	farms[map_id][cell]["fertilized"] = true
	farms[map_id][cell]["fert_nights"] = 0
	farm_tile_changed.emit(map_id, cell)
	return true


## Irrigadores de manhã: regam a terra arada nas 8 células em volta. Retorna quantas regaram.
func _run_sprinklers() -> int:
	var count := 0
	for map_id: String in placed:
		if not farms.has(map_id):
			continue
		for key: String in placed[map_id]:
			if placed[map_id][key] != GameData.SPRINKLER:
				continue
			var center := key_to_cell(key)
			for dx in [-1, 0, 1]:
				for dy in [-1, 0, 1]:
					var cell: Vector2i = center + Vector2i(dx, dy)
					var tile: Dictionary = farms[map_id].get(cell, {})
					if tile.get("tilled", false) and not tile["watered_today"]:
						tile["watered_today"] = true
						count += 1
						farm_tile_changed.emit(map_id, cell)
	return count


## A planta está a SCARECROW_RADIUS células (em qualquer direção) de um espantalho do mapa.
func is_protected(map_id: String, cell: Vector2i) -> bool:
	for key: String in placed.get(map_id, {}):
		if GameData.SCARECROWS.has(String(placed[map_id][key])):
			var at := key_to_cell(key)
			if absi(at.x - cell.x) <= GameData.SCARECROW_RADIUS and absi(at.y - cell.y) <= GameData.SCARECROW_RADIUS:
				return true
	return false


## Corvos da noite: com muitas plantas desprotegidas na fazenda, um pode comer uma. Retorna o
## nome do que comeu ("" se nada).
func _crows_at_night() -> String:
	if not crows_enabled or not farms.has("farm"):
		return ""
	var exposed: Array[Vector2i] = []
	for cell: Vector2i in farms["farm"]:
		if farms["farm"][cell].has("crop_id") and not is_protected("farm", cell):
			exposed.append(cell)
	if exposed.size() < GameData.CROW_MIN_CROPS:
		return ""
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([weather_seed, day, "corvo"])
	if rng.randf() >= GameData.CROW_CHANCE:
		return ""
	exposed.sort()
	var cell: Vector2i = exposed[rng.randi_range(0, exposed.size() - 1)]
	var crop_id: String = farms["farm"][cell]["crop_id"]
	clear_crop("farm", cell)
	return GameData.get_crop(crop_id).display_name


# ---------------------------------------------------------------- lenha e mato (Pacote T)

## Faz nascer a lenha/mato do dia (uma vez por dia; o mapa chama ao abrir) nas células livres que
## ele informa. O que sobrou de ontem fica; nascem novos até DEBRIS_MAX. Sorteio fixo pelo dia.
func refresh_debris(map_id: String, free_cells: Array[Vector2i]) -> void:
	var entry: Dictionary = debris.get(map_id, {})
	if not entry.is_empty() and int(entry["day"]) == day:
		return
	var cells: Dictionary = entry.get("cells", {})
	var spawn := GameData.DEBRIS_FIRST_DAY if entry.is_empty() else GameData.DEBRIS_PER_DAY
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([weather_seed, day, map_id, "lenha"])
	var options := free_cells.duplicate()
	for i in range(options.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp: Vector2i = options[i]
		options[i] = options[j]
		options[j] = tmp
	var total := 0
	for kind: String in GameData.DEBRIS:
		total += int(GameData.DEBRIS[kind]["weight"])
	for cell: Vector2i in options:
		if spawn <= 0 or cells.size() >= GameData.DEBRIS_MAX:
			break
		var key := cell_to_key(cell)
		if cells.has(key) or placed_at(map_id, cell) != "" or forage_at(map_id, cell) != "" or has_tree(map_id, cell):
			continue
		var pick := rng.randi_range(1, total)
		for kind: String in GameData.DEBRIS:
			pick -= int(GameData.DEBRIS[kind]["weight"])
			if pick <= 0:
				cells[key] = kind
				break
		spawn -= 1
	debris[map_id] = {"day": day, "cells": cells}
	debris_changed.emit(map_id)


func debris_at(map_id: String, cell: Vector2i) -> String:
	return String(debris.get(map_id, {}).get("cells", {}).get(cell_to_key(cell), ""))


## Tira a lenha/mato da célula e põe o que ela dá na mochila (com sorte, um a mais). Retorna
## {"item_id", "amount"} ou {} se não havia nada ou não cabe.
func clear_debris(map_id: String, cell: Vector2i, tool_id := "") -> Dictionary:
	var kind := debris_at(map_id, cell)
	if kind == "":
		return {}
	var drop := debris_drop(kind, tool_id)
	# Silo (20/12): o feno vai direto para o silo do curral, enquanto couber.
	if drop[0] == GameData.HAY and has_silo() and silo_hay < silo_capacity():
		var stored := mini(int(drop[1]) + (1 if luck_roll() else 0), silo_capacity() - silo_hay)
		silo_hay += stored
		debris[map_id]["cells"].erase(cell_to_key(cell))
		debris_changed.emit(map_id)
		silo_changed.emit()
		return {"item_id": drop[0], "amount": stored, "silo": true}
	if not has_room_for(drop[0]):
		return {}
	var amount := int(drop[1]) + (1 if luck_roll() else 0)
	debris[map_id]["cells"].erase(cell_to_key(cell))
	add_item(drop[0], amount)
	debris_changed.emit(map_id)
	return {"item_id": drop[0], "amount": amount}


## [item, quantidade] que a lenha/mato dá com a ferramenta: a foice corta o capim (mato) em feno.
static func debris_drop(kind: String, tool_id := "") -> Array:
	var d: Dictionary = GameData.DEBRIS[kind]
	if kind == "weeds" and tool_id == GameData.SICKLE:
		return [GameData.HAY, GameData.SICKLE_HAY]
	return [d["drop"], int(d["amount"])]


# ---------------------------------------------------------------- árvores

func has_tree(map_id: String, cell: Vector2i) -> bool:
	return trees.get(map_id, {}).get("cells", {}).has(cell_to_key(cell))


func tree_at(map_id: String, cell: Vector2i) -> Dictionary:
	return trees.get(map_id, {}).get("cells", {}).get(cell_to_key(cell), {})


## "bolota", "broto", "media", "grande" ou "" (sem árvore).
func tree_stage(map_id: String, cell: Vector2i) -> String:
	var rec := tree_at(map_id, cell)
	return "" if rec.is_empty() else stage_of(rec)


static func stage_of(rec: Dictionary) -> String:
	match String(rec.get("scene", "")):
		"g1", "g2":
			return "grande"
		"m", "p":
			return "media"
	return GameData.tree_stage_for_age(int(rec.get("age", 0)))


## Primeira vez que o mapa abre: as árvores do desenho entram no estado (key -> "g1"/"g2"/"m"/"p").
## Depois disso o estado manda (as cortadas não voltam ao abrir o mapa).
func register_scene_trees(map_id: String, scene: Dictionary) -> void:
	if trees.has(map_id):
		return
	var cells := {}
	for key: String in scene:
		cells[key] = {"age": 0, "look": 0, "scene": String(scene[key]), "wild": false}
	trees[map_id] = {"cells": cells, "spots": []}
	trees_changed.emit(map_id)


## Onde a bolota pode cair sozinha (o mapa calcula ao abrir: gramado livre, longe de passagens).
func set_tree_spots(map_id: String, cells: Array[Vector2i]) -> void:
	if not trees.has(map_id):
		trees[map_id] = {"cells": {}, "spots": []}
	var keys: Array = []
	for cell in cells:
		keys.append(cell_to_key(cell))
	trees[map_id]["spots"] = keys


## Bolota no chão (plantada pelo jogador ou caída sozinha): vira broto, média e grande com os dias.
func plant_tree(map_id: String, cell: Vector2i, wild: bool = false) -> bool:
	if has_tree(map_id, cell) or debris_at(map_id, cell) != "" or placed_at(map_id, cell) != "" or forage_at(map_id, cell) != "":
		return false
	if not trees.has(map_id):
		trees[map_id] = {"cells": {}, "spots": []}
	trees[map_id]["cells"][cell_to_key(cell)] = {"age": 0, "look": absi(cell.x * 7 + cell.y * 13) % 2, "scene": "", "wild": wild}
	trees_changed.emit(map_id)
	return true


## Pega a bolota do chão (estágio "bolota"). false se não há bolota ou não cabe.
func pick_acorn(map_id: String, cell: Vector2i) -> bool:
	if tree_stage(map_id, cell) != "bolota" or not has_room_for(GameData.ACORN):
		return false
	trees[map_id]["cells"].erase(cell_to_key(cell))
	add_item(GameData.ACORN, 1)
	trees_changed.emit(map_id)
	return true


## Último golpe: a árvore sai e dá madeira e bolotas. Na fazenda a grande deixa um toco; num mapa
## onde não se planta (vila), a árvore do cenário volta como bolota no mesmo lugar.
## Retorna {"stage", "wood", "acorns", "stump", "replanted"} ou {} (sem árvore ou mochila cheia).
func cut_tree(map_id: String, cell: Vector2i) -> Dictionary:
	var rec := tree_at(map_id, cell)
	if rec.is_empty():
		return {}
	var stage := stage_of(rec)
	if not GameData.TREE_CUT.has(stage):
		return {}
	var d: Dictionary = GameData.TREE_CUT[stage]
	var rng := RandomNumberGenerator.new()
	rng.seed = hash([weather_seed, day, map_id, cell_to_key(cell), "corte"])
	var wood := int(d["wood"]) + (1 if int(d["wood"]) > 0 and luck_roll() else 0)
	var acorns := rng.randi_range(int(d["acorns"][0]), int(d["acorns"][1]))
	if (wood > 0 and not has_room_for("wood")) or (acorns > 0 and not has_room_for(GameData.ACORN)):
		return {}
	var key := cell_to_key(cell)
	trees[map_id]["cells"].erase(key)
	# "A viga mestra" (Dita): a madeira de lei sai de uma árvore grande.
	if stage == "grande":
		quest_event("viga_mestra", "arvore_grande")
	if wood > 0:
		add_item("wood", wood)
	if acorns > 0:
		add_item(GameData.ACORN, acorns)
	var stump := false
	var replanted := false
	if String(rec["scene"]) != "" and not GameData.TREE_PLANT_MAPS.has(map_id):
		trees[map_id]["cells"][key] = {"age": 0, "look": int(rec["look"]), "scene": "", "wild": true}
		replanted = true
	# A árvore sai antes do toco entrar (o toco é que passa a bloquear a célula).
	trees_changed.emit(map_id)
	if stage == "grande" and GameData.DEBRIS_MAPS.has(map_id) and not debris.has(map_id):
		debris[map_id] = {"day": day, "cells": {}}
	if stage == "grande" and GameData.DEBRIS_MAPS.has(map_id) and (debris[map_id]["cells"] as Dictionary).size() < GameData.DEBRIS_MAX:
		debris[map_id]["cells"][key] = "stump"
		stump = true
		debris_changed.emit(map_id)
	return {"stage": stage, "wood": wood, "acorns": acorns, "stump": stump, "replanted": replanted}


## Noite: as plantadas crescem (idade +1) e cada árvore grande pode soltar uma bolota por perto, que
## se planta sozinha. Retorna quantas bolotas caíram.
func _trees_new_day() -> int:
	var fallen := 0
	for map_id: String in trees:
		var entry: Dictionary = trees[map_id]
		var cells: Dictionary = entry["cells"]
		var wild := 0
		var grown: Array[String] = []
		for key: String in cells:
			var rec: Dictionary = cells[key]
			if String(rec["scene"]) == "":
				rec["age"] = int(rec["age"]) + 1
			if bool(rec["wild"]):
				wild += 1
			if stage_of(rec) == "grande":
				grown.append(key)
		if not GameData.TREE_PLANT_MAPS.has(map_id) or (entry["spots"] as Array).is_empty():
			trees_changed.emit(map_id)
			continue
		var rng := RandomNumberGenerator.new()
		rng.seed = hash([weather_seed, day, map_id, "bolota"])
		grown.sort()
		for key in grown:
			if wild >= GameData.TREE_WILD_MAX or rng.randf() >= GameData.TREE_SEED_CHANCE:
				continue
			var from := key_to_cell(key)
			var options: Array[Vector2i] = []
			for spot_key: String in entry["spots"]:
				var spot := key_to_cell(spot_key)
				var dist := maxi(absi(spot.x - from.x), absi(spot.y - from.y))
				if dist < 1 or dist > GameData.TREE_SEED_RADIUS or not _tree_room(map_id, spot):
					continue
				options.append(spot)
			if options.is_empty():
				continue
			if plant_tree(map_id, options[rng.randi_range(0, options.size() - 1)], true):
				wild += 1
				fallen += 1
		trees_changed.emit(map_id)
	return fallen


## Célula livre para uma bolota cair: sem nada nela e sem árvore encostada (não fecha passagens).
func _tree_room(map_id: String, cell: Vector2i) -> bool:
	if debris_at(map_id, cell) != "" or placed_at(map_id, cell) != "" or forage_at(map_id, cell) != "":
		return false
	for dx in [-1, 0, 1]:
		for dy in [-1, 0, 1]:
			if has_tree(map_id, cell + Vector2i(dx, dy)):
				return false
	return true


# ---------------------------------------------------------------- mina (Pacote U)

func mine_deepest() -> int:
	return int(mine.get("deepest", 0))


## Desce (ou vai pelo elevador) até o andar; o mais fundo alcançado sobe junto e libera receitas.
func enter_mine_floor(floor_number: int) -> void:
	mine_floor = maxi(1, floor_number)
	if mine_floor > mine_deepest():
		mine["deepest"] = mine_floor
		check_recipe_milestones()
	mine_changed.emit(mine_floor)


func is_dug(floor_number: int, cell: Vector2i) -> bool:
	return mine.get("floors", {}).get(str(floor_number), {}).has(cell_to_key(cell))


## Marca a rocha como cavada (a célula vira chão para sempre).
func mark_dug(floor_number: int, cell: Vector2i) -> void:
	var key := str(floor_number)
	if not mine["floors"].has(key):
		mine["floors"][key] = {}
	mine["floors"][key][cell_to_key(cell)] = true
	mine_changed.emit(floor_number)


# ---------------------------------------------------------------- máquinas (Pacote U)

func machine_at(floor_number: int, cell: Vector2i) -> Dictionary:
	return factory.get(str(floor_number), {}).get(cell_to_key(cell), {})


## Máquina nova com todos os campos (o save guarda e devolve igual).
static func new_machine(kind: String, dir: int, ore: String = "") -> Dictionary:
	match kind:
		"conveyor":
			return {"type": kind, "dir": dir, "item": ""}
		"generator":
			return {"type": kind, "dir": dir, "fuel": 0, "charge": 0}
		"drill":
			return {"type": kind, "dir": dir, "ore": ore, "out": {}, "progress": 0, "state": "idle"}
	return {"type": kind, "dir": dir, "in": {}, "out": {}, "job": "", "progress": 0, "state": "idle"}


func _machine_from(data: Dictionary) -> Dictionary:
	var m := new_machine(String(data["type"]), int(data["dir"]), String(data.get("ore", "")))
	for field in ["item", "job", "state"]:
		if m.has(field):
			m[field] = String(data[field])
	for field in ["fuel", "charge", "progress"]:
		if m.has(field):
			m[field] = int(data[field])
	for field in ["in", "out"]:
		if m.has(field):
			for item_id: String in data[field]:
				m[field][item_id] = int(data[field][item_id])
	return m


## Põe a máquina da mochila na célula (o mapa confere se o chão está livre; a broca vai na jazida
## e leva o minério dela em "ore"). false sem mudar nada se não der.
func place_machine(floor_number: int, cell: Vector2i, kind: String, dir: int, ore: String = "") -> bool:
	if not GameData.is_machine(kind) or item_count(kind) <= 0 or not machine_at(floor_number, cell).is_empty():
		return false
	if (kind == "drill") != (ore != ""):
		return false
	remove_item(kind, 1)
	var key := str(floor_number)
	if not factory.has(key):
		factory[key] = {}
	factory[key][cell_to_key(cell)] = new_machine(kind, dir, ore)
	factory_changed.emit(floor_number)
	return true


## Recolhe a máquina para a mochila; o que ela tinha dentro vai para o baú de casa. "" se não cabe.
func pick_up_machine(floor_number: int, cell: Vector2i) -> String:
	var m := machine_at(floor_number, cell)
	if m.is_empty() or not add_item(m["type"], 1, false):
		return ""
	for item_id: String in machine_contents(m):
		_chest_add(item_id, machine_contents(m)[item_id])
	factory[str(floor_number)].erase(cell_to_key(cell))
	factory_changed.emit(floor_number)
	return m["type"]


## Tudo o que está dentro (entrada, saída, combustível, item na esteira).
static func machine_contents(m: Dictionary) -> Dictionary:
	var out := {}
	for field in ["in", "out"]:
		for item_id: String in m.get(field, {}):
			out[item_id] = int(out.get(item_id, 0)) + int(m[field][item_id])
	if int(m.get("fuel", 0)) > 0:
		out["glow_stone"] = int(out.get("glow_stone", 0)) + int(m["fuel"])
	if String(m.get("item", "")) != "":
		out[m["item"]] = int(out.get(m["item"], 0)) + 1
	return out


func rotate_machine(floor_number: int, cell: Vector2i) -> bool:
	var m := machine_at(floor_number, cell)
	if m.is_empty():
		return false
	m["dir"] = (int(m["dir"]) + 1) % GameData.DIRS.size()
	factory_changed.emit(floor_number)
	return true


func _buffer_total(buffer: Dictionary) -> int:
	var total := 0
	for item_id: String in buffer:
		total += int(buffer[item_id])
	return total


## Quanto cabe ainda de item_id na máquina (0 se ela não aceita).
func machine_room(m: Dictionary, item_id: String) -> int:
	if m.is_empty() or not GameData.machine_accepts(m["type"], item_id):
		return 0
	if m["type"] == "generator":
		return GameData.GENERATOR_FUEL_CAP - int(m["fuel"])
	return int(GameData.MACHINES[m["type"]]["cap"]) - _buffer_total(m["in"])


## Põe da mochila na máquina (até caber). Retorna quantos entraram.
func machine_insert(floor_number: int, cell: Vector2i, item_id: String, quantity: int) -> int:
	var m := machine_at(floor_number, cell)
	var count := mini(mini(quantity, item_count(item_id)), machine_room(m, item_id))
	if count <= 0:
		return 0
	remove_item(item_id, count)
	if m["type"] == "generator":
		m["fuel"] = int(m["fuel"]) + count
	else:
		m["in"][item_id] = int(m["in"].get(item_id, 0)) + count
	factory_changed.emit(floor_number)
	return count


## Pega a saída da máquina para a mochila (o que couber). Retorna quantos itens vieram.
func machine_take(floor_number: int, cell: Vector2i) -> int:
	var m := machine_at(floor_number, cell)
	var taken := 0
	for item_id: String in m.get("out", {}).keys():
		var count := int(m["out"][item_id])
		if count <= 0 or not add_item(item_id, count):
			continue
		m["out"].erase(item_id)
		taken += count
	if taken > 0:
		factory_changed.emit(floor_number)
	return taken


## Gerador a até GENERATOR_RADIUS que ainda tem carga ou pedra ({} se nenhum).
func _power_source(machines: Dictionary, cell: Vector2i) -> Dictionary:
	var keys := machines.keys()
	keys.sort()
	for key: String in keys:
		var g: Dictionary = machines[key]
		if g["type"] != "generator" or (int(g["charge"]) <= 0 and int(g["fuel"]) <= 0):
			continue
		var at := key_to_cell(key)
		if absi(at.x - cell.x) <= GameData.GENERATOR_RADIUS and absi(at.y - cell.y) <= GameData.GENERATOR_RADIUS:
			return g
	return {}


## Tem um gerador com energia por perto (para a tela e para o desenho).
func is_powered(floor_number: int, cell: Vector2i) -> bool:
	return not _power_source(factory.get(str(floor_number), {}), cell).is_empty()


## Faz as máquinas andarem: um passo a cada FACTORY_STEP minutos de jogo (em todos os andares,
## mesmo com o jogador longe). Chamado pelo relógio e pela noite (end_day).
func factory_tick(minutes_passed: int) -> void:
	if factory.is_empty() or minutes_passed <= 0:
		return
	_factory_accum += minutes_passed
	var changed := {}
	while _factory_accum >= GameData.FACTORY_STEP:
		_factory_accum -= GameData.FACTORY_STEP
		for floor_key: String in factory:
			if _factory_step(floor_key):
				changed[floor_key] = true
	for floor_key: String in changed:
		factory_changed.emit(int(floor_key))


## Um passo de 10 minutos num andar: máquinas trabalham, soltam a saída para a frente e as
## esteiras andam uma célula. Retorna true se algo mudou.
func _factory_step(floor_key: String) -> bool:
	var machines: Dictionary = factory[floor_key]
	var changed := false
	var keys := machines.keys()
	keys.sort()
	for key: String in keys:
		var m: Dictionary = machines[key]
		if not GameData.MACHINES[m["type"]]["power"]:
			continue
		var before := String(m["state"])
		_machine_work(machines, key, m)
		changed = changed or before != String(m["state"]) or m["state"] == "working"
	for key: String in keys:
		var m: Dictionary = machines[key]
		if m.has("out") and not m["out"].is_empty():
			var out_keys: Array = m["out"].keys()
			out_keys.sort()
			var item_id: String = out_keys[0]
			if _push(floor_key, machines, key_to_cell(key), int(m["dir"]), item_id, {}):
				m["out"][item_id] = int(m["out"][item_id]) - 1
				if int(m["out"][item_id]) <= 0:
					m["out"].erase(item_id)
				changed = true
	# Esteiras: cada uma anda uma vez por passo; a fila inteira avança junto.
	var moved := {}
	var again := true
	while again:
		again = false
		for key: String in keys:
			var c: Dictionary = machines[key]
			if c["type"] != "conveyor" or String(c["item"]) == "" or moved.has(key):
				continue
			if _push(floor_key, machines, key_to_cell(key), int(c["dir"]), c["item"], moved):
				c["item"] = ""
				moved[key] = true
				again = true
				changed = true
	return changed


func _machine_work(machines: Dictionary, key: String, m: Dictionary) -> void:
	var cap := int(GameData.MACHINES[m["type"]]["cap"])
	if _buffer_total(m["out"]) >= cap:
		m["state"] = "full"
		return
	if m["type"] != "drill" and String(m["job"]) == "":
		var inputs: Array = m["in"].keys()
		inputs.sort()
		for item_id: String in inputs:
			if int(m["in"][item_id]) > 0:
				m["job"] = item_id
				break
		if String(m["job"]) == "":
			m["state"] = "idle"
			m["progress"] = 0
			return
	var source := _power_source(machines, key_to_cell(key))
	if source.is_empty():
		m["state"] = "no_power"
		return
	if int(source["charge"]) <= 0:
		source["fuel"] = int(source["fuel"]) - 1
		source["charge"] = GameData.GENERATOR_CHARGE
	source["charge"] = int(source["charge"]) - 1
	m["state"] = "working"
	m["progress"] = int(m["progress"]) + GameData.FACTORY_STEP
	if m["type"] == "drill":
		if int(m["progress"]) >= int(GameData.MACHINES["drill"]["minutes"]):
			m["progress"] = 0
			_machine_output(m, m["ore"])
		return
	var recipe: Array = GameData.MACHINE_RECIPES[m["type"]][m["job"]]
	if int(m["progress"]) < int(recipe[1]):
		return
	m["in"][m["job"]] = int(m["in"][m["job"]]) - 1
	if int(m["in"][m["job"]]) <= 0:
		m["in"].erase(m["job"])
	_machine_output(m, _roll_geode() if recipe[0] == "?" else String(recipe[0]))
	m["job"] = ""
	m["progress"] = 0


func _machine_output(m: Dictionary, item_id: String) -> void:
	m["out"][item_id] = int(m["out"].get(item_id, 0)) + 1
	factory_made[item_id] = int(factory_made.get(item_id, 0)) + 1


func _roll_geode() -> String:
	var rng := RandomNumberGenerator.new()
	_luck_count += 1
	rng.seed = hash([weather_seed, day, minutes, "geodo", _luck_count])
	var total := 0
	for item_id: String in GameData.GEODE_LOOT:
		total += int(GameData.GEODE_LOOT[item_id])
	var pick := rng.randi_range(1, total)
	for item_id: String in GameData.GEODE_LOOT:
		pick -= int(GameData.GEODE_LOOT[item_id])
		if pick <= 0:
			return item_id
	return "quartz"


## Entrega o item na célula à frente: esteira vazia, máquina que aceita ou baú de madeira (vai para
## o baú de casa). moved: esteiras que já andaram neste passo (a que recebe também conta).
func _push(floor_key: String, machines: Dictionary, from: Vector2i, dir: int, item_id: String, moved: Dictionary) -> bool:
	var target := from + GameData.DIRS[dir]
	var key := cell_to_key(target)
	var t: Dictionary = machines.get(key, {})
	if not t.is_empty():
		if t["type"] == "conveyor":
			if String(t["item"]) != "":
				return false
			t["item"] = item_id
			moved[key] = true
			return true
		if machine_room(t, item_id) <= 0:
			return false
		if t["type"] == "generator":
			t["fuel"] = int(t["fuel"]) + 1
		else:
			t["in"][item_id] = int(t["in"].get(item_id, 0)) + 1
		return true
	if placed_at("mine_" + floor_key, target) == "wooden_chest":
		_chest_add(item_id, 1)
		return true
	return false


func _chest_add(item_id: String, quantity: int) -> void:
	if quantity <= 0:
		return
	chest[item_id] = chest_count(item_id) + quantity
	chest_changed.emit()


# ---------------------------------------------------------------- golens (Pacote V)

## Segundos reais de um tick de golem (meio minuto de jogo).
static func golem_tick_seconds() -> float:
	return GameData.CLOCK_SECONDS_PER_STEP / GameData.CLOCK_STEP_MINUTES / GameData.GOLEM_TICKS_PER_MINUTE


## Quantos golens os andares da mina já liberam.
func golem_limit() -> int:
	return GameData.golem_limit(mine_deepest())


func get_golem(golem_id: int) -> Dictionary:
	for g: Dictionary in golems:
		if int(g["id"]) == golem_id:
			return g
	return {}


## Golem que está nesta célula da fazenda agora (andando ou no posto), ou {}.
func golem_at(cell: Vector2i) -> Dictionary:
	for g: Dictionary in golems:
		if GolemBrain.v(g["cell"]) == cell:
			return g
	return {}


## Põe o Golem da mochila na fazenda: o posto é a célula. Quem valida a célula é a cena.
func place_golem(cell: Vector2i) -> bool:
	if item_count(GameData.GOLEM) < 1 or golems.size() >= golem_limit() or not golem_at(cell).is_empty():
		return false
	remove_item(GameData.GOLEM, 1)
	golems.append({"id": next_golem_id, "name": "Golem %d" % next_golem_id, "home": [cell.x, cell.y], "cell": [cell.x, cell.y],
		"facing": 1, "program": [], "start": GameData.GOLEM_START_TIMES[0], "charge": 0, "spent": 0, "bag": {},
		"run": {}, "ran_day": 0, "status": "empty", "today": {}})
	next_golem_id += 1
	golems_changed.emit()
	return true


## Recolhe o golem para a mochila (o bolso dele vai para o baú de casa). false se a mochila não tem espaço.
func pick_up_golem(golem_id: int) -> bool:
	var g := get_golem(golem_id)
	if g.is_empty() or not has_room_for(GameData.GOLEM):
		return false
	for item_id: String in g["bag"]:
		_chest_add(item_id, int(g["bag"][item_id]))
	golems.erase(g)
	add_item(GameData.GOLEM, 1)
	golems_changed.emit()
	return true


## Grava o programa (o editor manda uma cópia). Se estava trabalhando, para e volta para o posto.
func set_golem_program(golem_id: int, program: Array) -> bool:
	var g := get_golem(golem_id)
	if g.is_empty() or not GolemProgram.is_valid(program):
		return false
	g["program"] = program.duplicate(true)
	if GolemBrain.is_working(g):
		GolemBrain.finish(g, "idle")
	if not GolemBrain.is_running(g):
		g["status"] = "empty" if program.is_empty() else ("waiting" if int(g["ran_day"]) != day else "done")
	golems_changed.emit()
	return true


func set_golem_start(golem_id: int, start_minutes: int) -> void:
	var g := get_golem(golem_id)
	if not g.is_empty():
		g["start"] = start_minutes
		golems_changed.emit()


## Põe Pedras Luminosas da mochila na carga do golem (até encher). Retorna quantas pedras usou.
func charge_golem(golem_id: int, stones: int = 1) -> int:
	var g := get_golem(golem_id)
	if g.is_empty():
		return 0
	var room := (GameData.GOLEM_CHARGE_MAX - int(g["charge"])) / golem_stone_charge()
	var used := mini(mini(stones, room), item_count("glow_stone"))
	if used <= 0:
		return 0
	remove_item("glow_stone", used)
	g["charge"] = mini(int(g["charge"]) + used * golem_stone_charge(), GameData.GOLEM_CHARGE_MAX)
	if String(g["status"]) == "no_charge":
		g["status"] = "idle"
	golems_changed.emit()
	return used


## "Rodar agora": começa o programa já (conta como o trabalho de hoje).
func run_golem_now(golem_id: int) -> bool:
	var g := get_golem(golem_id)
	if g.is_empty() or (g["program"] as Array).is_empty() or GolemBrain.is_working(g):
		return false
	g["ran_day"] = day
	GolemBrain.start(g)
	golems_changed.emit()
	return true


func stop_golem(golem_id: int) -> void:
	var g := get_golem(golem_id)
	if not g.is_empty() and GolemBrain.is_working(g):
		GolemBrain.finish(g, "idle")
		golems_changed.emit()


## ticks passos de todos os golens, com o relógio em at_minutes (começa quem chegou a hora).
func golems_tick(ticks: int, at_minutes: int) -> void:
	for _t in ticks:
		for g: Dictionary in golems:
			if not GolemBrain.is_running(g) and int(g["ran_day"]) != day and not (g["program"] as Array).is_empty() \
					and at_minutes >= int(g["start"]):
				g["ran_day"] = day
				GolemBrain.start(g)
				golems_changed.emit()
			var was := String(g["status"])
			var event := GolemBrain.tick(g)
			if not event.is_empty():
				golem_acted.emit(int(g["id"]), event)
			if String(g["status"]) != was or String(event.get("kind", "")) in ["stop", "home"]:
				golems_changed.emit()


## Do agora até as 2h, de uma vez (dormir): quem não terminou volta para o posto. Zera o dia
## dos golens e retorna o que fizeram hoje somado ({op: vezes}).
func _golems_end_day() -> Dictionary:
	var work := {}
	if golems.is_empty():
		return work
	var ticks := (GameData.DAY_END_MINUTES - minutes) * GameData.GOLEM_TICKS_PER_MINUTE
	for t in ticks:
		var pending := golems.any(func(g: Dictionary) -> bool:
			return GolemBrain.is_running(g) or (int(g["ran_day"]) != day and not (g["program"] as Array).is_empty() \
				and int(g["start"]) <= GameData.DAY_END_MINUTES))
		if not pending:
			break
		golems_tick(1, minutes + t / GameData.GOLEM_TICKS_PER_MINUTE)
	for g: Dictionary in golems:
		if GolemBrain.is_running(g):
			g["run"] = {}
		g["cell"] = (g["home"] as Array).duplicate()
		for op: String in g["today"]:
			work[op] = int(work.get(op, 0)) + int(g["today"][op])
		g["today"] = {}
		g["spent"] = 0
		if String(g["status"]) != "no_charge":
			g["status"] = "empty" if (g["program"] as Array).is_empty() else "waiting"
	_golem_accum = 0.0
	golems_changed.emit()
	return work


## Golem lido do save (já validado): números do JSON viram int.
func _golem_from(data: Dictionary) -> Dictionary:
	var g: Dictionary = GolemProgram.normalized(data)
	var bag := {}
	for item_id: String in g["bag"]:
		bag[item_id] = int(g["bag"][item_id])
	g["bag"] = bag
	if not g.has("today"):
		g["today"] = {}
	return g


## Põe na caixa de envio sem tirar da mochila (o golem vende o que está no bolso dele).
func add_to_shipping(item_id: String, quantity: int) -> void:
	if quantity <= 0:
		return
	for entry: Dictionary in shipping_bin:
		if entry["item_id"] == item_id:
			entry["quantity"] += quantity
			shipping_changed.emit()
			return
	shipping_bin.append({"item_id": item_id, "quantity": quantity})
	shipping_changed.emit()


# ---------------------------------------------------------------- jogador

func set_player_location(map_id: String, cell: Vector2i, facing: Vector2i) -> void:
	player_map_id = map_id
	player_cell = cell
	player_facing = facing
	has_player_cell = true


# ---------------------------------------------------------------- serialização

## Snapshot só com primitivos JSON. Vector2i vira {"x","y"} ou chave "x,y".
func to_dict() -> Dictionary:
	var farms_out := {}
	for map_id: String in farms:
		var tiles_out := {}
		var tiles: Dictionary = farms[map_id]
		for cell: Vector2i in tiles:
			tiles_out[cell_to_key(cell)] = (tiles[cell] as Dictionary).duplicate()
		farms_out[map_id] = tiles_out
	var player := {
		"map_id": player_map_id,
		"facing": facing_to_name(player_facing),
		"energy": energy,
		"max_energy": max_energy,
	}
	if has_player_cell:
		player["cell"] = {"x": player_cell.x, "y": player_cell.y}
	return {
		"profile": {"farm_name": farm_name, "player_name": player_name, "play_seconds": play_seconds},
		"forge": forge.duplicate(),
		"works": works.duplicate(),
		"photos": photos.duplicate(),
		"silo_hay": silo_hay,
		"fish_seen": fish_seen.duplicate(),
		"chapters_seen": chapters_seen.duplicate(),
		"scenes_seen": scenes_seen.duplicate(),
		"happenings": happenings.duplicate(),
		"butterflies_seen": butterflies_seen.duplicate(),
		"mail": mail.duplicate(true),
		"pet": pet.duplicate(),
		"festival_games": festival_games.duplicate(),
		# D2: montado, o cavalo fica salvo onde o jogador está (e o jogo volta a pé).
		"horse": {"owned": horse["owned"], "name": horse["name"], "mounted": false,
			"map": player_map_id if is_mounted() else String(horse["map"]),
			"cell": cell_to_key(player_cell if is_mounted() and has_player_cell else horse_cell()), "coat": String(horse.get("coat", ""))},
		"golems": golems.duplicate(true),
		"diary": diary.duplicate(true),
		"quests": quests.duplicate(true),
		"falas": falas.duplicate(true),
		"crops_shipped": crops_shipped,
		"animal_orders": animal_orders.duplicate(true),
		"next_golem_id": next_golem_id,
		"fish_records": fish_records.duplicate(),
		"day": day,
		"player": player,
		"wallet": wallet,
		"inventory": inventory.duplicate(),
		"equipped": equipped,
		"npc_talks": npc_talks.duplicate(),
		"flags": flags.duplicate(),
		"farms": farms_out,
		"shipping_bin": shipping_bin.duplicate(true),
		"animals": animals.duplicate(true),
		"next_animal_id": next_animal_id,
		"upgrades": upgrades.duplicate(),
		"weather": {"today": weather_today, "tomorrow": weather_tomorrow, "seed": weather_seed},
		"sick_today": sick_today,
		"minutes": minutes,
		"friendship": friendship.duplicate(true),
		"requests": requests.duplicate(true),
		"forage": forage.duplicate(true),
		"rocks": rocks.duplicate(true),
		"festivals": festivals.duplicate(true),
		"journal": journal.duplicate(true),
		"chest": chest.duplicate(),
		"known_prices": known_prices.keys(),
		"tv": {"price_day": tv_price_day, "price_item": tv_price_item},
		"board": board.duplicate(true),
		"restore": restore.duplicate(true),
		"relationship": {"spouse": spouse, "engaged": engaged, "married_day": married_day,
			"heart_events": heart_events.duplicate(true), "spouse_gift_day": spouse_gift_day},
		"achievements": achievements.duplicate(),
		"recipes": known_recipes.duplicate(),
		"buffs": buffs.keys(),
		"placed": placed.duplicate(true),
		"artisan": artisan.duplicate(true),
		"debris": debris.duplicate(true),
		"trees": trees.duplicate(true),
		"mine": mine.duplicate(true),
		"mine_floor": mine_floor,
		"factory": factory.duplicate(true),
	}


## Substitui (não mescla) o estado. Espera dados já validados pelo SaveManager.
func apply_dict(data: Dictionary) -> void:
	_reset()
	day = int(data["day"])
	farm_name = String(data["profile"]["farm_name"])
	player_name = String(data["profile"]["player_name"])
	play_seconds = float(data["profile"]["play_seconds"])
	forge = {"upgrade": String(data["forge"]["upgrade"]), "ready_day": int(data["forge"]["ready_day"])}
	works = {"upgrade": String(data["works"]["upgrade"]), "ready_day": int(data["works"]["ready_day"])}
	silo_hay = int(data.get("silo_hay", 0))
	chapters_seen.assign(data.get("chapters_seen", []))
	happenings = {}
	for key: String in data.get("happenings", {}):
		happenings[key] = int(data["happenings"][key])
	scenes_seen = {}
	for key: String in data.get("scenes_seen", {}):
		scenes_seen[key] = int(data["scenes_seen"][key])
	fish_seen = {}
	for key: String in data.get("fish_seen", {}):
		fish_seen[key] = int(data["fish_seen"][key])
	butterflies_seen = {}
	for key: String in data.get("butterflies_seen", {}):
		butterflies_seen[key] = int(data["butterflies_seen"][key])
	photos = {}
	for photo_id: String in data.get("photos", {}):
		photos[photo_id] = int(data["photos"][photo_id])
	diary = {"tastes": {}, "ecos": {}}
	for npc_id: String in data["diary"]["tastes"]:
		var tastes := {}
		for item_id: String in data["diary"]["tastes"][npc_id]:
			tastes[item_id] = String(data["diary"]["tastes"][npc_id][item_id])
		diary["tastes"][npc_id] = tastes
	for eco_id: String in data["diary"]["ecos"]:
		diary["ecos"][eco_id] = int(data["diary"]["ecos"][eco_id])
	quests = {}
	for quest_id: String in data["quests"]:
		var q: Dictionary = data["quests"][quest_id]
		quests[quest_id] = {"step": int(q["step"]), "started": int(q["started"]), "done": int(q["done"]), "base": int(q["base"]),
			"events": Array(q["events"]).map(func(e) -> String: return String(e))}
	crops_shipped = int(data["crops_shipped"])
	animal_orders = Array(data["animal_orders"]).map(func(o) -> Dictionary: return {"kind": String(o["kind"])})
	falas = {"heard": {}, "day": {}}
	for npc_id: String in data["falas"]["heard"]:
		falas["heard"][npc_id] = Array(data["falas"]["heard"][npc_id]).map(func(h) -> int: return int(h))
	for npc_id: String in data["falas"]["day"]:
		falas["day"][npc_id] = int(data["falas"]["day"][npc_id])
	horse = {"owned": bool(data["horse"]["owned"]), "name": String(data["horse"]["name"]), "mounted": false,
		"map": String(data["horse"]["map"]), "cell": key_to_cell(String(data["horse"]["cell"])), "coat": String(data["horse"].get("coat", ""))}
	festival_games = {}
	for key: String in data["festival_games"]:
		festival_games[key] = int(data["festival_games"][key])
	pet = empty_pet()
	for key: String in pet:
		pet[key] = String(data["pet"].get(key, "")) if key in ["kind", "name", "coat"] else int(data["pet"][key])
	mail = {"inbox": [], "seen": {}}
	for entry: Dictionary in data["mail"]["inbox"]:
		mail["inbox"].append({"key": String(entry["key"]), "letter": String(entry["letter"]), "day": int(entry["day"]),
			"arg": String(entry["arg"]), "read": bool(entry["read"]), "taken": bool(entry["taken"])})
	for key: String in data["mail"]["seen"]:
		mail["seen"][key] = int(data["mail"]["seen"][key])
	var player: Dictionary = data["player"]
	max_energy = int(player["max_energy"])
	energy = int(player["energy"])
	player_map_id = String(player["map_id"])
	player_facing = name_to_facing(String(player["facing"]))
	if player.has("cell"):
		player_cell = Vector2i(int(player["cell"]["x"]), int(player["cell"]["y"]))
		has_player_cell = true
	wallet = int(data["wallet"])
	inventory = {}
	for item_id: String in data["inventory"]:
		if int(data["inventory"][item_id]) > 0:
			inventory[item_id] = int(data["inventory"][item_id])
	equipped = String(data["equipped"])
	for npc_id: String in data["npc_talks"]:
		npc_talks[npc_id] = int(data["npc_talks"][npc_id])
	for flag: String in data["flags"]:
		flags[flag] = bool(data["flags"][flag])
	shipping_bin = []
	for entry: Dictionary in data["shipping_bin"]:
		shipping_bin.append({"item_id": String(entry["item_id"]), "quantity": int(entry["quantity"])})
	for animal_in: Dictionary in data["animals"]:
		animals.append({"id": int(animal_in["id"]), "kind": String(animal_in["kind"]), "name": String(animal_in["name"]),
			"affection": int(animal_in["affection"]), "fed_today": bool(animal_in["fed_today"]),
			"petted_today": bool(animal_in["petted_today"]), "product": String(animal_in["product"]), "days": int(animal_in.get("days", 0)),
			"coat": String(animal_in.get("coat", "")), "sex": String(animal_in.get("sex", "f")),
			"young": bool(animal_in.get("young", false)), "care": int(animal_in.get("care", 0)),
			"due": int(animal_in.get("due", 0)), "born": int(animal_in.get("born", 0)), "grew": int(animal_in.get("grew", 0))})
		if animal_in.has("father"):
			animals.back()["father"] = int(animal_in["father"])
	next_animal_id = int(data["next_animal_id"])
	for target: String in data["upgrades"]:
		upgrades[target] = int(data["upgrades"][target])
	weather_today = String(data["weather"]["today"])
	weather_tomorrow = String(data["weather"]["tomorrow"])
	weather_seed = int(data["weather"]["seed"])
	sick_today = bool(data["sick_today"])
	minutes = int(data["minutes"])
	for npc_id: String in data["friendship"]:
		var f: Dictionary = data["friendship"][npc_id]
		friendship[npc_id] = {"points": int(f["points"]), "talk_day": int(f["talk_day"]),
			"gift_day": int(f["gift_day"]), "met_day": int(f["met_day"])}
	for request_id: String in data["requests"]:
		var r: Dictionary = data["requests"][request_id]
		requests[request_id] = {"done": bool(r["done"]), "asked_day": int(r["asked_day"])}
	for map_id: String in data["rocks"]:
		var entry: Dictionary = data["rocks"][map_id]
		var cells := {}
		for key: String in entry["cells"]:
			cells[key] = String(entry["cells"][key])
		rocks[map_id] = {"day": int(entry["day"]), "cells": cells}
	for category: String in GameData.JOURNAL_CATEGORIES:
		for item_id: String in data["journal"][category]:
			journal[category][item_id] = int(data["journal"][category][item_id])
	journal["earned"] = int(data["journal"]["earned"])
	var rel: Dictionary = data["relationship"]
	spouse = String(rel["spouse"])
	engaged = String(rel["engaged"])
	married_day = int(rel["married_day"])
	spouse_gift_day = int(rel["spouse_gift_day"])
	for npc_id: String in rel["heart_events"]:
		var seen: Array = []
		for threshold in rel["heart_events"][npc_id]:
			seen.append(int(threshold))
		heart_events[npc_id] = seen
	for item_id: String in data["chest"]:
		chest[item_id] = int(data["chest"][item_id])
	known_prices = {}
	for item_id in data["known_prices"]:
		known_prices[String(item_id)] = true
	tv_price_day = int(data["tv"]["price_day"])
	tv_price_item = String(data["tv"]["price_item"])
	var saved_board: Dictionary = data["board"]
	board = {"week": int(saved_board["week"]), "requests": [], "done_total": int(saved_board["done_total"])}
	for r: Dictionary in saved_board["requests"]:
		board["requests"].append({"id": String(r["id"]), "npc": String(r["npc"]), "item": String(r["item"]),
			"quantity": int(r["quantity"]), "reward": int(r["reward"]), "note": String(r["note"]), "done": bool(r["done"])})
	refresh_board()
	var saved_restore: Dictionary = data["restore"]
	restore = _empty_restore()
	for collection_id: String in saved_restore["donated"]:
		var given := {}
		for key: String in saved_restore["donated"][collection_id]:
			given[key] = int(saved_restore["donated"][collection_id][key])
		restore["donated"][collection_id] = given
	for collection_id: String in saved_restore["done"]:
		restore["done"][collection_id] = int(saved_restore["done"][collection_id])
	for project_id: String in saved_restore["restored"]:
		restore["restored"][project_id] = int(saved_restore["restored"][project_id])
	for project_id in saved_restore["pending"]:
		restore["pending"].append(String(project_id))
	restore["fair_week"] = int(saved_restore["fair_week"])
	for item_id: String in saved_restore["fair_bought"]:
		restore["fair_bought"][item_id] = int(saved_restore["fair_bought"][item_id])
	for achievement_id: String in data["achievements"]:
		achievements[achievement_id] = int(data["achievements"][achievement_id])
	known_recipes = {}
	for recipe_id: String in data["recipes"]:
		known_recipes[recipe_id] = int(data["recipes"][recipe_id])
	for buff: String in data["buffs"]:
		buffs[buff] = true
	for map_id: String in data["placed"]:
		var cells := {}
		for key: String in data["placed"][map_id]:
			cells[key] = String(data["placed"][map_id][key])
		placed[map_id] = cells
	for map_id: String in data["artisan"]:
		var works := {}
		for key: String in data["artisan"][map_id]:
			var w: Dictionary = data["artisan"][map_id][key]
			works[key] = {"input": String(w["input"]), "amount": int(w["amount"]), "output": String(w["output"]), "ready_at": int(w["ready_at"])}
		artisan[map_id] = works
	for map_id: String in data["debris"]:
		var entry: Dictionary = data["debris"][map_id]
		var cells := {}
		for key: String in entry["cells"]:
			cells[key] = String(entry["cells"][key])
		debris[map_id] = {"day": int(entry["day"]), "cells": cells}
	trees = {}
	for map_id: String in data["trees"]:
		var entry: Dictionary = data["trees"][map_id]
		var cells := {}
		for key: String in entry["cells"]:
			var rec: Dictionary = entry["cells"][key]
			cells[key] = {"age": int(rec["age"]), "look": int(rec["look"]), "scene": String(rec["scene"]), "wild": bool(rec["wild"])}
		var spots: Array = []
		for key in entry["spots"]:
			spots.append(String(key))
		trees[map_id] = {"cells": cells, "spots": spots}
	mine = {"deepest": int(data["mine"]["deepest"]), "floors": {}}
	for floor_key: String in data["mine"]["floors"]:
		var dug := {}
		for key: String in data["mine"]["floors"][floor_key]:
			dug[key] = true
		mine["floors"][floor_key] = dug
	mine_floor = int(data["mine_floor"])
	factory = {}
	for floor_key: String in data["factory"]:
		var machines := {}
		for key: String in data["factory"][floor_key]:
			machines[key] = _machine_from(data["factory"][floor_key][key])
		factory[floor_key] = machines
	golems = []
	for golem_in: Dictionary in data["golems"]:
		golems.append(_golem_from(golem_in))
	next_golem_id = int(data["next_golem_id"])
	fish_records = {}
	for fish_id: String in data["fish_records"]:
		fish_records[fish_id] = int(data["fish_records"][fish_id])
	for key: String in data["festivals"]:
		var entry: Dictionary = data["festivals"][key]
		festivals[key] = {"item": String(entry["item"]), "place": int(entry["place"])}
	for map_id: String in data["forage"]:
		var entry: Dictionary = data["forage"][map_id]
		var items := {}
		for key: String in entry["items"]:
			items[key] = String(entry["items"][key])
		forage[map_id] = {"day": int(entry["day"]), "items": items}
	for map_id: String in data["farms"]:
		var tiles := {}
		var tiles_in: Dictionary = data["farms"][map_id]
		for key: String in tiles_in:
			var tile_in: Dictionary = tiles_in[key]
			var tile := {"tilled": bool(tile_in["tilled"]), "watered_today": bool(tile_in["watered_today"])}
			if tile_in.has("crop_id"):
				tile["crop_id"] = String(tile_in["crop_id"])
				tile["growth_days"] = int(tile_in["growth_days"])
				tile["planted_on_day"] = int(tile_in["planted_on_day"])
			if tile_in.get("fertilized", false):
				tile["fertilized"] = true
				tile["fert_nights"] = int(tile_in.get("fert_nights", 0))
			for flag: String in ["mulched", "frosted"]:
				if tile_in.get(flag, false):
					tile[flag] = true
			tiles[key_to_cell(key)] = tile
		farms[map_id] = tiles
	_emit_all()


static func cell_to_key(cell: Vector2i) -> String:
	return "%d,%d" % [cell.x, cell.y]


static func key_to_cell(key: String) -> Vector2i:
	var parts := key.split(",")
	return Vector2i(int(parts[0]), int(parts[1]))


static func is_valid_cell_key(key: String) -> bool:
	var parts := key.split(",")
	return parts.size() == 2 and parts[0].is_valid_int() and parts[1].is_valid_int()


const FACING_NAMES := {
	"up": Vector2i.UP,
	"down": Vector2i.DOWN,
	"left": Vector2i.LEFT,
	"right": Vector2i.RIGHT,
}


static func facing_to_name(facing: Vector2i) -> String:
	for facing_name: String in FACING_NAMES:
		if FACING_NAMES[facing_name] == facing:
			return facing_name
	return "down"


static func name_to_facing(facing_name: String) -> Vector2i:
	return FACING_NAMES.get(facing_name, Vector2i.DOWN)
