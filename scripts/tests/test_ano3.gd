# Ano 3 (21/12): Pousada da Praça (Dona Nena), Cooperativa do Vale (Seu Elias), hóspedes de fim de
# semana, padaria, produto da semana e o epílogo (capítulo 6).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_ano3
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/ano3/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	_test_fairs()
	_test_unlocks()
	_test_late_unlocks()
	await _test_village()
	await _test_interiors()
	_test_schedules()
	await _test_visitors()
	_test_coop_and_bakery()
	await _test_epilogue()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _fresh(day: int, minutes: int = 600) -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = day
	GameState.weather_today = "sol"
	GameState.set_minutes(minutes)


func _ano3(day: int, minutes: int = 600) -> void:
	_fresh(day, minutes)
	for project: String in ["chafariz", "feira", "luz", "coreto"]:
		GameState.restore["restored"][project] = 1
	GameState.set_flag("pousada")
	GameState.set_flag("cooperativa")


func _close_dialogue() -> void:
	var guard := 0
	while _main.dialogue.is_open() and guard < 40:
		_main.dialogue.advance()
		guard += 1
		await get_tree().process_frame


func _place(id: String) -> Interactable:
	return _main.current_map.get_node_or_null("Interactables/" + id) as Interactable


## Existe caminho a pé (4 direções, sem obstáculo nem objeto) entre duas células do mapa atual?
func _reachable(from: Vector2i, to: Vector2i) -> bool:
	var map: GameMap = _main.current_map
	var used := map.ground.get_used_rect()
	var seen := {from: true}
	var queue: Array[Vector2i] = [from]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		if cell == to:
			return true
		for step: Vector2i in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next := cell + step
			if seen.has(next) or not used.has_point(next) or map.is_blocked(next) or map.get_interactable(next) != null:
				continue
			seen[next] = true
			queue.append(next)
	return false


func _test_fairs() -> void:
	# Domingo fecha a semana do sábado de feira: rendeu 1.000 moedas, conta; menos, zera a sequência.
	_fresh(231)
	GameState.restore["restored"]["feira"] = 1
	GameState.happenings["semana_vendas"] = 1500
	GameState._year3_new_day()
	_check(GameState.good_fairs() == 1 and int(GameState.happenings["semana_vendas"]) == 0, "Semana de 1.500 moedas: uma feira boa")
	_check(GameState.happenings_text().contains("rendeu bem"), "O aviso da manhã conta a sequência")
	GameState.day = 238
	GameState.happenings["semana_vendas"] = 900
	GameState._year3_new_day()
	_check(GameState.good_fairs() == 0 and GameState.happenings_text().contains("fraca"), "Semana fraca: a sequência zera")
	# A caixa de envio soma a semana e o total de itens.
	_fresh(150)
	GameState.shipping_bin = [{"item_id": "egg", "quantity": 4}]
	var before := GameState.items_sold()
	GameState.end_day()
	_check(GameState.items_sold() == before + 4 and int(GameState.happenings["semana_vendas"]) == 120, "A caixa conta os itens e o que a semana rendeu")


func _test_unlocks() -> void:
	_fresh(GameData.YEAR3_FIRST_DAY - 7)
	GameState.happenings["feiras_boas"] = GameData.POUSADA_FAIRS
	GameState._year3_new_day()
	_check(not GameState.has_flag("pousada"), "Ano 2: nada abre, mesmo com as feiras")
	_fresh(GameData.YEAR3_FIRST_DAY)
	GameState.happenings["feiras_boas"] = GameData.POUSADA_FAIRS
	GameState.happenings["itens_vendidos"] = GameData.COOP_ITEMS
	GameState._year3_new_day()
	_check(GameState.has_flag("pousada") and GameData.npc_present("nena"), "Ano 3 com 8 feiras boas: a Dona Nena chega")
	_check(not GameState.has_flag("cooperativa"), "Uma novidade por semana: a Cooperativa espera")
	_check(GameState.happenings_text().contains("Pousada da Praça abriu"), "Aviso da manhã da pousada")
	GameState.mail_new_day("sol")
	_check(not GameState.mail_entry("chegou_nena").is_empty(), "A carta da Nena vem na mesma manhã")
	GameState.day = GameData.YEAR3_FIRST_DAY + GameData.YEAR3_UNLOCK_GAP - 1
	GameState._year3_new_day()
	_check(not GameState.has_flag("cooperativa"), "Seis dias depois, ainda não")
	GameState.day = GameData.YEAR3_FIRST_DAY + GameData.YEAR3_UNLOCK_GAP
	GameState._year3_new_day()
	_check(GameState.has_flag("cooperativa") and GameState.happenings_text().contains("Cooperativa do Vale abriu"), "Uma semana depois, com 2.000 itens: a Cooperativa")
	var epilogue := int(GameState.happenings.get("epilogo_dia", 0))
	_check(epilogue == GameState.day + GameData.EPILOGUE_GAP, "O epílogo fica marcado para a semana seguinte")
	GameState.day = epilogue
	GameState._year3_new_day()
	_check(GameState.has_flag("epilogo_marcado") and GameState.epilogue_due() and GameState.gathering_today().get("kind", "") == "epilogo",
		"No dia: a vila se reúne na praça às 17h")
	_check(GameState.happenings_text().contains("17h"), "Aviso da manhã do convite")


func _test_late_unlocks() -> void:
	_fresh(GameData.POUSADA_LATE_DAY - 1)
	GameState._year3_new_day()
	_check(not GameState.has_flag("pousada"), "Sem feiras boas: a pousada espera o dia 15")
	GameState.day = GameData.POUSADA_LATE_DAY
	GameState._year3_new_day()
	_check(GameState.has_flag("pousada"), "Dia 15 da primavera: a pousada abre pelo tempo")
	GameState.day = GameData.COOP_LATE_DAY - 1
	GameState._year3_new_day()
	_check(not GameState.has_flag("cooperativa"), "Poucos itens vendidos: a Cooperativa espera o verão")
	GameState.day = GameData.COOP_LATE_DAY
	GameState._year3_new_day()
	_check(GameState.has_flag("cooperativa"), "Dia 1 do verão: a Cooperativa abre pelo tempo")


func _test_village() -> void:
	_ano3(240)
	await _main.change_map("village", "", false, true)
	await _wait()
	var pousada := _place("Pousada")
	_check(pousada != null and pousada.kind == Interactable.Kind.DOOR and pousada.target_map == "pousada", "A pousada a oeste da praça, com porta")
	var coop := _place("Cooperativa")
	_check(coop != null and coop.target_map == "cooperativa", "A Cooperativa no alto da vila, com porta")
	for id: String in ["MesaPousadaCafe", "MesaPousadaFlores", "CaixotesCooperativa", "LaranjasCooperativa"]:
		_check(_place(id) != null and _place(id).kind == Interactable.Kind.NOTICE, "Peça da fachada: %s" % id)
	var map: GameMap = _main.current_map
	for cell: Vector2i in [Vector2i(7, 27), Vector2i(27, 6), Vector2i(5, 21), Vector2i(24, 21), Vector2i(32, 21)]:
		_check(not map.is_blocked(cell) and map.get_interactable(cell) == null, "Frente da porta livre: %s" % cell)
	_check(_reachable(Vector2i(15, 26), Vector2i(7, 27)), "Da praça até a porta da pousada, entre as mesas")
	_check(_reachable(Vector2i(21, 8), Vector2i(27, 6)), "Da rua até o portão da Cooperativa")
	_check(_reachable(Vector2i(21, 8), Vector2i(5, 21)), "A casa da Rosa continua com caminho")
	for spot: Vector2i in [Vector2i(10, 28), Vector2i(29, 7)]:
		_check(not map.is_blocked(spot) and _reachable(Vector2i(15, 26), spot), "Lugar da agenda livre: %s" % spot)
	for visitor_id: String in GameData.VISITOR_SPOTS:
		for i in 2:
			var cell: Vector2i = GameData.VISITOR_SPOTS[visitor_id][i][0]
			_check(not map.is_blocked(cell) and map.get_interactable(cell) == null and _reachable(Vector2i(7, 27), cell),
				"%s: lugar %d livre e com caminho da pousada" % [visitor_id, i])
	# Antes do Ano 3: nem pousada nem Cooperativa.
	_fresh(150)
	await _main.change_map("village", "", false, true)
	await _wait()
	_check(_place("Pousada") == null and _place("Cooperativa") == null and _place("MesaPousadaCafe") == null, "Ano 2: o terreno ainda vazio")


func _test_interiors() -> void:
	_ano3(240)
	await _main.change_map("pousada", "porta", false, true)
	await _wait()
	var map: GameMap = _main.current_map
	var door := map.get_interactable(Vector2i(7, 10))
	_check(map.map_id == &"pousada" and door != null and door.target_entry == "porta_pousada", "Pousada: porta de volta para a praça")
	_check(map.world_to_cell(_main.player.global_position) == Vector2i(7, 9), "Pousada: entra pela porta")
	var stairs := map.get_interactable(Vector2i(14, 4))
	_check(stairs != null and stairs.target_map == "pousada_quartos", "A escada sobe para os quartos")
	var counter := map.get_interactable(Vector2i(7, 4))
	_check(counter != null and counter.kind == Interactable.Kind.NPC_SHOP and counter.shop_id == "padaria", "O balcão é a padaria")
	_check(_reachable(Vector2i(7, 9), Vector2i(8, 3)), "A Nena chega atrás do balcão")
	_check(_reachable(Vector2i(7, 9), Vector2i(14, 5)), "Dá para chegar na escada")
	for visitor_id: String in GameData.VISITOR_SPOTS:
		var cell: Vector2i = GameData.VISITOR_SPOTS[visitor_id][2][0]
		_check(not map.is_blocked(cell) and _reachable(Vector2i(7, 9), cell), "%s: lugar de chuva no café" % visitor_id)
	_check(_reachable(Vector2i(7, 9), Vector2i(4, 8)), "A Nena chega no café à noite")
	await _main.change_map("pousada_quartos", "porta", false, true)
	await _wait()
	map = _main.current_map
	var down := map.get_interactable(Vector2i(14, 9))
	_check(map.map_id == &"pousada_quartos" and down != null and down.target_map == "pousada" and down.target_entry == "escada", "Quartos: a escada desce")
	_check(map.world_to_cell(_main.player.global_position) == Vector2i(13, 9), "Quartos: chega no corredor")
	for room: Vector2i in [Vector2i(2, 5), Vector2i(7, 5), Vector2i(12, 5)]:
		_check(_reachable(Vector2i(13, 9), room), "Quartos: dá para entrar no quarto %s" % room)
	_check(map.is_blocked(Vector2i(5, 4)) and map.is_blocked(Vector2i(10, 4)), "As divisórias dos quartos")
	await _main.change_map("pousada", "escada", false, true)
	await _wait()
	_check(_main.current_map.world_to_cell(_main.player.global_position) == Vector2i(14, 5), "Desce e chega ao pé da escada")
	await _main.change_map("cooperativa", "porta", false, true)
	await _wait()
	map = _main.current_map
	var board := map.get_interactable(Vector2i(7, 2))
	_check(board != null and String(board.name) == "QuadroCooperativa", "Cooperativa: o quadro de pedidos na parede")
	_check(map.get_node("Props").get_child_count() >= 10, "Cooperativa: balança, caixotes, sacos e a mesa")
	_check(_reachable(Vector2i(7, 9), Vector2i(11, 4)), "O Elias chega na mesa de registro")
	_check(GameState.coop_board_text().contains("Produto da semana"), "O quadro mostra o produto da semana")


func _test_schedules() -> void:
	_ano3(240) # quinta
	var elias := GameData.npc_slot("elias", 600, false)
	_check(elias["map"] == "cooperativa" and elias["cell"] == Vector2i(11, 4), "Com a Cooperativa, o Elias fica na mesa de registro")
	GameState.day = 241 + (3 - GameData.weekday(241) + 7) % 7
	_check(GameData.npc_slot("elias", 600, false)["map"] != "cooperativa", "Quarta ele desce para a cidade")
	GameState.day = 240
	var nena := GameData.npc_slot("nena", 480, false)
	_check(nena["map"] == "pousada" and nena["cell"] == Vector2i(8, 3), "A Nena atende no balcão de manhã")
	GameState.clock_enabled = true
	GameState.set_minutes(480)
	_check(GameState.shop_is_open("padaria"), "Padaria aberta às 8h")
	GameState.set_minutes(900)
	_check(not GameState.shop_is_open("padaria"), "Fechada à tarde (a Nena vai à praça)")
	GameState.clock_enabled = false
	_check(GameState.population() == GameState.population(["nena"]) + 1, "A Nena conta na população")
	_check(GameData.get_npc("visitante_mochileiro") != null and not GameData.NPCS.has("visitante_mochileiro"), "Hóspede não é morador")
	_check(GameData.festival_spot("nena").size() == 2, "A Nena tem lugar na festa")


func _test_visitors() -> void:
	var saturday := 240 + (GameData.FAIR_WEEKDAY - GameData.weekday(240) + 7) % 7
	_ano3(saturday)
	var today := GameData.visitors_on(saturday)
	_check(today.size() >= 3 and today.size() <= 5, "Sábado: dois grupos de hóspedes (%d)" % today.size())
	_check(GameData.visitors_on(saturday - 2).is_empty(), "Quinta: ninguém")
	var visitor: String = today[0]
	var slot := GameData.npc_slot(visitor, 600, false)
	_check(slot["map"] == "village" and slot["cell"] == GameData.VISITOR_SPOTS[visitor][0][0], "Sábado: na feira")
	_check(GameData.npc_slot(visitor, 600, true)["map"] == "pousada", "Com chuva: no café da pousada")
	_check(GameData.npc_slot(visitor, 1080, false)["map"] == "", "Às 18h já voltou para a pousada")
	_check(not GameData.present_npcs().has(visitor) and GameState.population() == GameState.population([visitor]), "Hóspede não conta na população")
	# Festa num fim de semana: sem hóspedes.
	for d in range(GameData.YEAR3_FIRST_DAY, GameData.YEAR3_FIRST_DAY + 112):
		if GameData.festival_on(d) != "" and (GameData.weekday(d) == 0 or GameData.weekday(d) == GameData.FAIR_WEEKDAY):
			_check(GameData.visitors_on(d).is_empty(), "Festa no fim de semana: sem hóspedes")
			break
	# Na vila, conversa sem amizade e compra a lembrança.
	GameState.clock_enabled = true
	GameState.set_minutes(600)
	await _main.change_map("village", "", false, true)
	await _wait(5)
	var npc: Npc = _main.current_map.find_npc(visitor)
	GameState.clock_enabled = false
	_check(npc != null, "O hóspede anda pela vila")
	var wish := GameData.visitor_wish(visitor, saturday)
	_check(wish != "" and GameData.get_item(wish) != null, "Ele quer levar %s" % wish)
	GameState.add_item(wish, 1)
	var money := GameState.wallet
	if npc != null:
		_main.talk_to(npc)
		await _wait()
		_check(_main.dialogue.is_open() and _main._dialogue_choice == _main.VISITOR_CHOICE, "Com a lembrança na mochila: o botão Vender")
		_check(not GameState.npc_talks.has(visitor), "Hóspede não entra na amizade")
		await _close_dialogue()
	_check(GameState.sell_to_visitor(visitor) and GameState.wallet == money + GameData.visitor_price(wish), "Vende com 50% a mais")
	_check(GameState.count_any(wish) == 0 and not GameState.sell_to_visitor(visitor), "Uma lembrança por dia")
	_check(SaveManager.save_game() == SaveManager.Result.OK and SaveManager.load_game() == SaveManager.Result.OK, "O save aceita o dia de visita")
	_check(GameState.visitor_bought(visitor), "E lembra que ele já comprou")


func _test_coop_and_bakery() -> void:
	_ano3(240)
	GameState.shipping_bin = [{"item_id": "egg", "quantity": 10}]
	var report := GameState.end_day()
	_check(int(report["coop_bonus"]) == 30 and int(report["earned"]) == 330, "Cooperativa: a caixa rende 10% a mais")
	var item := GameData.coop_week_item(GameState.day)
	var in_season := false
	for crop_id: String in GameData.CROPS:
		var crop := GameData.get_crop(crop_id)
		if crop.harvest_item_id == item and crop.grows_in(GameState.season()):
			in_season = true
	_check(in_season, "Produto da semana: uma colheita da estação (%s)" % item)
	GameState.shipping_bin = [{"item_id": item, "quantity": 5}]
	var value := GameData.get_item(item).sell_price * 5
	report = GameState.end_day()
	_check(int(report["coop_bonus"]) == roundi(value * (GameData.COOP_BONUS + GameData.COOP_WEEK_BONUS)), "O produto da semana paga 60% a mais")
	# Padaria: sexta de manhã leva do baú.
	var friday := 240 + (GameData.BAKERY_WEEKDAY - GameData.weekday(240) + 7) % 7
	_ano3(friday)
	GameState.chest = {"egg_large": 4, "egg": 5, "milk": 2, "turnip": 3}
	var money := GameState.wallet
	GameState._year3_new_day()
	_check(GameState.chest_count("egg_large") == 0 and GameState.chest_count("egg") == 3 and GameState.chest_count("milk") == 0
		and GameState.chest_count("turnip") == 3, "A padaria leva 6 ovos (os grandes primeiro) e o leite")
	_check(GameState.wallet == money + roundi((4 * 50 + 2 * 30 + 2 * 70) * GameData.BAKERY_PAY), "E paga 25% a mais")
	_check(GameState.happenings_text().contains("padaria da Dona Nena levou 8 itens"), "Aviso da manhã da padaria")
	GameState.day += 7
	GameState.chest = {"turnip": 3}
	GameState._year3_new_day()
	_check(GameState.happenings_text().contains("não achou"), "Baú sem ovo nem leite: avisa e não leva nada")


func _test_epilogue() -> void:
	_ano3(260, 1050)
	GameState.set_flag("epilogo_marcado")
	GameState.set_flag("riacho_salvo")
	GameState.chapters_seen.assign(["01_chegada", "02_o_vale_acorda", "03_fartura_e_ameaca", "04_as_luzes", "05_a_vila_cresce"])
	_check(GameState.gathering_now() == "epilogo", "17h30: a vila reunida")
	var lines: Array[String] = _main._epilogue_lines()
	_check(lines.any(func(l: String) -> bool: return l.contains("%d moradores" % GameState.population())), "O Seu Tião conta os moradores")
	_check(lines.any(func(l: String) -> bool: return l.contains("riacho continua")), "Riacho salvo: o tom de quem ganhou")
	GameState.set_flag("licenca_mineradora")
	GameState.flags.erase("riacho_salvo")
	lines = _main._epilogue_lines()
	_check(lines.any(func(l: String) -> bool: return l.contains("Pedreira de cima")), "Licença pequena: o tom muda, sem derrota")
	GameState.clock_enabled = true
	await _main.change_map("village", "", false, true)
	await _wait(5)
	var tiao: Npc = _main.current_map.find_npc("tiao")
	GameState.clock_enabled = false
	_check(tiao != null, "O Seu Tião está na praça")
	var animate := BedRoutine.animate
	BedRoutine.animate = true # (o capítulo só aparece com o jogo "de verdade")
	if tiao != null:
		_main.talk_to(tiao)
		await _wait()
		await _close_dialogue()
		await _wait(5)
	_check(GameState.has_flag("epilogo") and not GameState.epilogue_due(), "Ouviu o Seu Tião: epílogo feito")
	_check(GameState.chapter_reached("06_o_vale_que_fica") and GameState.chapters_seen.has("06_o_vale_que_fica")
		and _main.picture.is_showing(), "Capítulo 6: O vale que fica, com a placa")
	BedRoutine.animate = animate
	_main.picture.close_now()
	await _wait()


func _test_save() -> void:
	_ano3(260)
	GameState.set_flag("epilogo")
	GameState.happenings["feiras_boas"] = 5
	GameState.happenings["itens_vendidos"] = 2345
	GameState.happenings["juca_ovos_dia"] = 260
	GameState.happenings["juca_ovos"] = 4
	GameState.happenings["escola_flores_dia"] = 260
	GameState.happenings["escola_flores"] = 300
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.has_flag("cooperativa") and GameState.has_flag("epilogo")
		and GameState.items_sold() == 2345 and GameState.good_fairs() == 5, "Ano 3 volta do save")
	_check(GameState.happenings_text().contains("4 ovos") and GameState.happenings_text().contains("300 moedas"), "Os avisos do Juca e da escola voltam do save")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok  ", label)
	else:
		_failures += 1
		print("  FALHA  ", label)
