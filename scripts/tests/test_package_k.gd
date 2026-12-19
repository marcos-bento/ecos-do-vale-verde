# Testes headless do Pacote K (Fase 6, moradores vivos): relógio do dia estilo Harvest Moon
# (6h–2h, aviso à meia-noite, desmaio às 2h), agenda dos moradores (andam, chegam e saem pelas
# portas, esperam o jogador, chuva muda a agenda), horário do Empório, amizade (conversa e
# presente 1×/dia), pedidos, chá de ervas e save v8.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_package_k
extends Node

const TEST_DIR := "user://test_saves/package_k/"

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.clock_enabled = true
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.day_end.fade_time = 0.0
	_main.screen_fade.fade_time = 0.0
	_main.dialogue.chars_per_second = 0.0

	_test_clock_math()
	_test_clock_in_game()
	await _test_faint()
	_test_schedule_data()
	await _test_village_by_hour()
	await _test_walk_and_leave()
	await _test_waits_for_player()
	await _test_rain_schedule()
	await _test_lina_visits_farm()
	await _test_shop_hours()
	_test_friendship_rules()
	await _test_gift_screen()
	_test_requests()
	await _test_request_delivery_screen()
	_test_medicine()
	_test_save_v8()
	_test_migration_v7()

	GameState.clock_enabled = false
	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


# ---------------------------------------------------------------- relógio

func _test_clock_math() -> void:
	GameState.new_game()
	_check(GameState.minutes == 360 and GameState.clock_text() == "6:00", "Dia começa às 6:00")
	_check(not GameState.advance_clock(6.9) and GameState.minutes == 360, "Antes de 7 s, a hora não anda")
	GameState.advance_clock(0.2)
	_check(GameState.clock_text() == "6:10", "A cada 7 s de jogo, 10 minutos")
	GameState.advance_clock(70.0)
	_check(GameState.clock_text() == "7:50", "70 s depois: 7:50")
	_check(GameData.clock_text(1450) == "0:10" and GameData.clock_text(780) == "13:00", "Depois da meia-noite volta a 0:10")
	GameState.set_minutes(1430)
	_check(not GameState.is_late(), "23:50 ainda não é tarde")
	GameState.set_minutes(1440)
	_check(GameState.is_late(), "Meia-noite: tarde")
	GameState.set_minutes(1550)
	_check(GameState.advance_clock(7.0) and GameState.minutes == GameData.DAY_END_MINUTES, "Às 2h o relógio avisa que é hora de desmaiar")
	_check(GameState.advance_clock(100.0) and GameState.minutes == GameData.DAY_END_MINUTES, "Não passa das 2h")
	GameState.set_minutes(9999)
	_check(GameState.minutes == GameData.DAY_END_MINUTES, "set_minutes fica entre 6h e 2h")
	GameState.clock_enabled = false
	GameState.set_minutes(600)
	_check(not GameState.advance_clock(100.0) and GameState.minutes == 600, "Relógio desligado não anda")
	GameState.clock_enabled = true
	var report := GameState.end_day()
	_check(GameState.minutes == 360 and not report["fainted"], "Dormir volta o relógio para 6h")


func _test_clock_in_game() -> void:
	GameState.new_game()
	_at(360)
	_main._process(7.1)
	_check(GameState.minutes == 370, "Jogando, a hora anda")
	_check(_main.hud.clock_panel.visible and _main.hud.clock_text() in ["06:10", "06 10"] and _main.hud.day_label.text == "1", "HUD: relógio digital 06:10 (%s)" % _main.hud.clock_text())
	_main.pause_menu.open()
	var before := GameState.minutes
	for i in 5:
		_main._process(7.1)
	_check(GameState.minutes == before, "Menu de pausa para o relógio")
	_main.pause_menu.close()
	_main.show_dialogue("Teste", ["Oi"] as Array[String])
	_main._process(7.1)
	_check(GameState.minutes == before, "Conversa para o relógio")
	_main.dialogue.advance()
	_at(1430)
	_main._process(7.1)
	_check(_main.hud.message_label.text == "Meia-noite! Vá dormir antes das 2h.", "Aviso da meia-noite")
	_at(1490)
	_main._process(7.1)
	_check(_main.hud.message_label.text.begins_with("1h da manhã"), "Aviso da 1h")


func _test_faint() -> void:
	GameState.new_game()
	await _go("farm", "inicio")
	var day := GameState.day
	GameState.add_item("turnip", 1)
	GameState.ship_item("turnip", 1)
	_at(1550)
	_main._process(7.1)
	await get_tree().process_frame
	_check(_main.day_end.summary_panel.visible, "Às 2h: desmaia e mostra o resumo da noite")
	_check(GameState.day == day + 1 and GameState.minutes == 360, "Desmaiar também passa o dia (6h)")
	_check(GameState.energy == GameState.max_energy / 2, "Acorda com metade da energia")
	_check(_main.day_end.sales_label.text.begins_with("Você desmaiou de cansaço"), "Resumo diz que desmaiou")
	_check(GameState.wallet == GameState.START_WALLET + GameData.get_item("turnip").sell_price, "A caixa de envio paga mesmo desmaiando")
	_check(String(_main.current_map.map_id) == "house" and int(SaveManager.peek_save()["day"]) == day + 1, "Acorda em casa e o jogo salva")
	_main.day_end.continue_button.pressed.emit()
	await get_tree().process_frame
	_check(not get_tree().paused, "Depois do resumo o jogo segue")


# ---------------------------------------------------------------- agenda

func _test_schedule_data() -> void:
	var slot := GameData.npc_slot("tiao", 600, false)
	_check(slot["map"] == "village" and slot["cell"] == Vector2i(18, 14), "Tião às 10h: banco da praça")
	_check(GameData.npc_slot("tiao", 420, false)["map"] == "", "Tião às 7h: em casa")
	_check(GameData.npc_slot("tiao", 650, true)["map"] == "shop", "Com chuva, Tião vai ao Empório às 10h50")
	_check(GameData.npc_slot("cida", 539, false)["map"] == "" and GameData.npc_slot("cida", 540, false)["map"] == "shop", "Cida abre o Empório às 9h")
	_check(GameData.npc_slot("lina", 900, false)["map"] == "farm" and GameData.npc_slot("lina", 900, true)["map"] == "casa_tiao", "Lina visita a fazenda às 15h (com chuva fica em casa, E1: dentro da casa do Tião)")
	_check(GameData.npc_previous_slot("tiao", 480, false)["map"] == "", "Antes da praça, Tião estava em casa")
	_check(GameData.npc_door("lina", "village", "farm") == Vector2i(20, 1) and GameData.npc_door("lina", "village", "") == Vector2i(26, 13), "Lina: porta de casa e estrada da fazenda")
	_check(GameData.npc_door("cida", "farm", "") == Vector2i(-1, -1), "Cida não tem porta na fazenda")
	for npc_id: String in GameData.NPC_SCHEDULES:
		for wet in [false, true]:
			var rows: Array = GameData.NPC_SCHEDULES[npc_id]["wet" if wet else "dry"]
			_check(int(rows[0][0]) == GameData.DAY_START_MINUTES and rows[-1][1] == "", "%s (%s): agenda começa às 6h e termina em casa" % [npc_id, "chuva" if wet else "seco"])


func _test_village_by_hour() -> void:
	GameState.new_game()
	_at(420)
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	_check(village.find_npc("tiao") == null and village.find_npc("lina") == null, "7h: vila vazia (todos em casa)")
	await _go("farm", "saida_estrada")
	_at(600)
	await _go("village", "saida_estrada")
	village = _main.current_map
	var tiao := village.find_npc("tiao")
	var lina := village.find_npc("lina")
	_check(tiao != null and village.world_to_cell(tiao.global_position) == Vector2i(18, 14), "10h: Tião já está no banco ao abrir o mapa")
	_check(lina != null and village.world_to_cell(lina.global_position) == Vector2i(16, 17) and lina.facing == Vector2i.RIGHT, "10h: Lina nas flores")
	_check(village.find_npc("cida") == null, "10h: Dona Cida está no Empório, não na praça")


func _test_walk_and_leave() -> void:
	GameState.new_game()
	_at(470)
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	_main.player.global_position = village.cell_to_world(Vector2i(5, 18))
	_at(480)
	var tiao := village.find_npc("tiao")
	_check(tiao != null and village.world_to_cell(tiao.global_position) == Vector2i(26, 13), "8h: Tião sai pela porta de casa")
	_check(tiao != null and tiao.is_walking(), "e vai andando para a praça")
	_run_npc(tiao, 20.0)
	_check(village.world_to_cell(tiao.global_position) == Vector2i(18, 14) and not tiao.is_walking() and tiao.facing == Vector2i.DOWN, "Chega ao banco e vira para a frente")
	_check(village.get_npc(Vector2i(18, 14)) == tiao, "Dá para conversar com ele no banco")
	_at(720)
	_check(tiao.is_walking(), "12h: volta para casa andando")
	_run_npc(tiao, 20.0)
	await get_tree().process_frame
	_check(not is_instance_valid(tiao) or tiao.is_queued_for_deletion(), "Some ao chegar na porta")
	var path: Array[Vector2i] = _main.npc_director.find_path(Vector2i(26, 13), Vector2i(18, 14))
	var clear := true
	for cell in path:
		if village.is_blocked(cell):
			clear = false
	_check(path.size() >= 9 and clear, "Caminho em 4 direções, sem passar por obstáculos (%d células)" % path.size())


func _test_waits_for_player() -> void:
	GameState.new_game()
	_at(470)
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	_main.player.global_position = village.cell_to_world(Vector2i(18, 14))
	_at(480)
	var tiao := village.find_npc("tiao")
	_run_npc(tiao, 20.0)
	_check(tiao.is_walking() and village.world_to_cell(tiao.global_position) != Vector2i(18, 14), "Jogador no banco: Tião espera do lado")
	_main.player.global_position = village.cell_to_world(Vector2i(5, 18))
	_run_npc(tiao, 5.0)
	_check(village.world_to_cell(tiao.global_position) == Vector2i(18, 14), "Jogador saiu: Tião senta")


func _test_rain_schedule() -> void:
	GameState.new_game()
	GameState.climate_enabled = true
	GameState.weather_today = "chuva"
	_at(660)
	await _go("shop", "porta")
	var shop: GameMap = _main.current_map
	var tiao := shop.find_npc("tiao")
	_check(tiao != null and shop.world_to_cell(tiao.global_position) == Vector2i(7, 5), "Chuva às 11h: Tião está no Empório")
	_check(shop.find_npc("cida") != null, "Dona Cida no balcão")
	await _go("village", "porta_loja")
	_check(_main.current_map.find_npc("lina") == null, "Chuva: Lina fica em casa")
	GameState.weather_today = "sol"
	GameState.climate_enabled = false


func _test_lina_visits_farm() -> void:
	GameState.new_game()
	_at(890)
	await _go("farm", "inicio")
	var farm: GameMap = _main.current_map
	_check(farm.find_npc("lina") == null, "14h50: Lina ainda não chegou")
	_at(900)
	var lina := farm.find_npc("lina")
	_check(lina != null and farm.world_to_cell(lina.global_position) == Vector2i(15, 18), "15h: Lina entra pela estrada da vila")
	_run_npc(lina, 20.0)
	_check(farm.world_to_cell(lina.global_position) == Vector2i(14, 12) and lina.facing == Vector2i.UP, "Para ao lado da lavoura, olhando as plantas")
	_at(1020)
	_run_npc(lina, 20.0)
	await get_tree().process_frame
	_check(not is_instance_valid(lina) or lina.is_queued_for_deletion(), "17h: vai embora pela estrada")


func _test_shop_hours() -> void:
	GameState.new_game()
	_at(500)
	_check(not GameState.shop_open(), "8h20: Empório fechado")
	await _go("village", "saida_estrada")
	var door: Interactable = null
	for it: Interactable in _main.current_map._interactables.values():
		if it.target_map == "shop":
			door = it
	_main._use_interactable(door)
	await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "village" and _main.hud.message_label.text == "Fechado. " + _main.SHOP_CLOSED, "Porta do Empório trancada fora do horário")
	_at(540)
	_check(GameState.shop_open(), "9h: abre")
	_main._use_interactable(door)
	await get_tree().process_frame
	await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "shop", "Dentro do horário, entra")
	var shop: GameMap = _main.current_map
	var cida := shop.find_npc("cida")
	_check(cida != null, "Dona Cida atende")
	_run_npc(cida, 20.0)
	_check(shop.world_to_cell(cida.global_position) == Vector2i(4, 2), "Dona Cida no balcão")
	_at(1080)
	_check(not GameState.shop_open() and cida.is_walking(), "18h: fecha e a Dona Cida vai saindo")
	var counter := shop.get_interactable_of_kind(Interactable.Kind.SHOP)
	_main._use_interactable(counter)
	_check(not _main.trade.is_open() and _main.hud.message_label.text.begins_with("Não tem ninguém no balcão"), "Balcão sem ninguém não vende")
	GameState.clock_enabled = false
	_check(GameState.shop_open(), "Sem relógio (suítes antigas): sempre aberto")
	GameState.clock_enabled = true


# ---------------------------------------------------------------- amizade e pedidos

func _test_friendship_rules() -> void:
	GameState.new_game()
	_check(GameState.hearts("tiao") == 0 and GameState.friendship_points("tiao") == 0, "Começa sem amizade")
	GameState.register_talk("tiao")
	GameState.register_talk("tiao")
	_check(GameState.friendship_points("tiao") == GameData.TALK_POINTS, "Conversa conta pontos uma vez por dia")
	GameState.day += 1
	GameState.register_talk("tiao")
	_check(GameState.friendship_points("tiao") == 2 * GameData.TALK_POINTS, "No dia seguinte conta de novo")
	GameState.add_item("pumpkin", 2)
	GameState.add_item("turnip_seed", 1)
	var seed := GameState.give_gift("tiao", "turnip_seed")
	_check(not seed["ok"] and seed["reason"] == "not_giftable" and GameState.item_count("turnip_seed") == 6, "Semente não é presente")
	var points := GameState.friendship_points("tiao")
	var loved := GameState.give_gift("tiao", "pumpkin")
	_check(loved["ok"] and loved["reaction"] == "love" and GameState.friendship_points("tiao") == points + 80, "Abóbora: Tião adora (+80)")
	_check(GameState.item_count("pumpkin") == 1, "Presente sai da mochila")
	var again := GameState.give_gift("tiao", "pumpkin")
	_check(not again["ok"] and again["reason"] == "already" and GameState.item_count("pumpkin") == 1, "Um presente por dia")
	_check(not GameState.give_gift("lina", "corn")["ok"] and GameState.give_gift("lina", "corn")["reason"] == "missing", "Sem o item: recusa")
	GameState.add_item("kale", 1)
	_check(GameState.give_gift("lina", "kale")["reaction"] == "dislike" and GameState.friendship_points("lina") == 0, "Lina detesta couve (não fica negativo)")
	GameState.add_item("turnip", 1)
	_check(GameState.give_gift("cida", "turnip")["reaction"] == "like" and GameState.friendship_points("cida") == 45, "Cida gosta de nabo (+45)")
	GameState.add_friendship("cida", 5000)
	_check(GameState.friendship_points("cida") == GameData.FRIENDSHIP_MAX and GameState.hearts("cida") == 10, "Máximo: 10 corações")
	var tiao := GameData.get_npc("tiao")
	_check(tiao.gift_line("dislike", "Morango").begins_with("Morango?"), "Fala do presente começa com maiúscula")


func _test_gift_screen() -> void:
	GameState.new_game()
	GameState.board["requests"] = [] # sem pedido do quadro (ele também põe o botão)
	_at(600)
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	var tiao := village.find_npc("tiao")
	_face(village, tiao)
	_main._on_player_interact_requested()
	var box: DialogueBox = _main.dialogue
	_check(box.is_open() and not box.choice_button.visible, "Sem nada para dar: conversa sem botão")
	box.advance()
	GameState.add_item("corn", 2)
	_main._on_player_interact_requested()
	# Falas por contexto (14/12): fala de 2 páginas mostra o botão na última.
	while box.is_open() and box._index < box._lines.size() - 1:
		box.advance()
	_check(box.is_open() and box.choice_button.visible and box.choice_button.text.begins_with("Presentear"), "Com colheita na mochila: botão Presentear")
	box.choose()
	var trade: TradeScreen = _main.trade
	_check(trade.is_open() and trade.mode == TradeScreen.Mode.GIFT and get_tree().paused, "Presentear abre a tela de presente (ainda pausado)")
	_check(trade.title_label.text == "Seu Tião  ·  ♥ 0/10", "Título com a amizade (%s)" % trade.title_label.text)
	var buttons := trade.get_row_buttons("corn")
	_check(buttons.has("Dar") and not buttons["Dar"].disabled, "Milho na lista para dar")
	buttons["Dar"].pressed.emit()
	_check(trade.status_label.text.begins_with("Seu Tião: Milho!") and GameState.item_count("corn") == 1, "Dá o milho e ouve a reação")
	await get_tree().process_frame
	_check(trade.get_row_buttons("corn")["Dar"].disabled, "Depois do presente, botão desabilitado hoje")
	trade.close()
	_check(not get_tree().paused, "Fechar a tela despausa")
	GameState.add_friendship("tiao", 200)
	_main._on_player_interact_requested()
	_check(box.name_label.text == "Seu Tião  ♥ 2/10", "Com amizade, a conversa mostra os corações")
	box.advance()


func _test_requests() -> void:
	GameState.new_game()
	GameState.register_talk("tiao")
	_check(GameState.open_request("tiao") == "", "No dia em que se conhecem, nada de pedido")
	GameState.day += 1
	_check(GameState.open_request("tiao") == "tiao_sopa", "No dia seguinte, Tião pede a sopa")
	_check(GameState.should_ask_request("tiao_sopa"), "Pede na primeira conversa do dia")
	GameState.mark_request_asked("tiao_sopa")
	_check(not GameState.should_ask_request("tiao_sopa"), "Não repete o pedido no mesmo dia")
	GameState.add_item("turnip", 3)
	_check(not GameState.deliver_request("tiao_sopa") and GameState.item_count("turnip") == 3, "Com 3 nabos não entrega (pede 5)")
	GameState.add_item("turnip", 2)
	var wallet := GameState.wallet
	var points := GameState.friendship_points("tiao")
	_check(GameState.deliver_request("tiao_sopa"), "Com 5 nabos entrega")
	_check(GameState.item_count("turnip") == 0 and GameState.wallet == wallet + 250, "Leva os nabos e paga 250")
	_check(GameState.friendship_points("tiao") == points + GameData.REQUEST_POINTS and GameState.is_request_done("tiao_sopa"), "Pedido feito: +1 coração")
	_check(GameState.open_request("tiao") == "" and not GameState.deliver_request("tiao_sopa"), "Pedido não volta")
	GameState.register_talk("lina")
	GameState.day += 1
	_check(GameState.open_request("lina") == "", "Lina só pede com 2 corações")
	GameState.add_friendship("lina", 200)
	_check(GameState.open_request("lina") == "lina_ovos", "Com 2 corações, Lina pede ovos")


func _test_request_delivery_screen() -> void:
	GameState.new_game()
	GameState.register_talk("tiao")
	GameState.day += 1
	_at(600)
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	var tiao := village.find_npc("tiao")
	_face(village, tiao)
	_main._on_player_interact_requested()
	var box: DialogueBox = _main.dialogue
	_check(box.text_label.text == GameData.REQUESTS["tiao_sopa"]["ask"], "Na conversa, Tião faz o pedido")
	_check(box.choice_button.visible, "Pedido aberto: botão aparece mesmo sem colheita")
	box.choose()
	var buttons: Dictionary = _main.trade.get_row_buttons("turnip")
	_check(buttons.has("Entregar") and buttons["Entregar"].disabled, "Sem os 5 nabos, Entregar desabilitado")
	GameState.add_item("turnip", 5)
	await get_tree().process_frame
	_main.trade.get_row_buttons("turnip")["Entregar"].pressed.emit()
	_check(GameState.is_request_done("tiao_sopa") and _main.trade.status_label.text.contains("+250 moedas"), "Entregar pela tela paga e agradece")
	_main.trade.close()
	_main._on_player_interact_requested()
	_check(box.text_label.text != GameData.REQUESTS["tiao_sopa"]["ask"], "Depois de entregue, conversa normal")
	box.advance()


func _test_medicine() -> void:
	GameState.new_game()
	_check(GameData.get_item("herbal_tea").buy_price == 60 and GameData.is_medicine("herbal_tea"), "Chá de ervas no Empório (60)")
	_check(not GameData.is_giftable("herbal_tea"), "Chá não é presente")
	_check(GameState.drink_medicine("herbal_tea") == "", "Sem chá não bebe")
	GameState.add_item("herbal_tea", 2)
	_check(GameState.hotbar_items().has("herbal_tea") and GameState.equip("herbal_tea"), "Chá aparece na hotbar")
	_check(GameState.drink_medicine("herbal_tea").begins_with("Você está bem") and GameState.item_count("herbal_tea") == 2, "Bem e com energia cheia: não gasta o chá")
	GameState.sick_today = true
	GameState.energy = 50
	var msg := GameState.drink_medicine("herbal_tea")
	_check(not GameState.sick_today and GameState.energy == 80 and GameState.item_count("herbal_tea") == 1, "Cura a gripe e dá +30 (%s)" % msg)
	GameState.energy = 95
	GameState.drink_medicine("herbal_tea")
	_check(GameState.energy == 100 and GameState.item_count("herbal_tea") == 0, "Energia não passa do máximo")
	GameState.add_item("herbal_tea", 1)
	GameState.equip("herbal_tea")
	GameState.energy = 40
	_main._on_player_interact_requested()
	_check(GameState.energy == 70 and _main.hud.message_label.text.begins_with("Chá de ervas"), "Usar com o chá na mão: bebe")
	GameState.equip("hoe")


# ---------------------------------------------------------------- save

func _test_save_v8() -> void:
	GameState.new_game()
	GameState.set_minutes(1000)
	GameState.register_talk("lina")
	GameState.add_item("strawberry", 1)
	GameState.give_gift("lina", "strawberry")
	GameState.requests["tiao_sopa"] = {"done": true, "asked_day": 1}
	GameState.add_item("herbal_tea", 1)
	GameState.equip("herbal_tea")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com relógio, amizade e pedidos")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Carrega")
	_check(GameState.minutes == 1000 and GameState.friendship_points("lina") == 90 and GameState.gifted_today("lina"), "Volta a hora, a amizade e o presente do dia")
	_check(GameState.is_request_done("tiao_sopa") and GameState.equipped == "herbal_tea", "Volta o pedido feito e o chá na mão")
	var good := GameState.to_dict()
	good["schema_version"] = SaveManager.SCHEMA_VERSION
	_check(SaveManager.SCHEMA_VERSION >= 8 and SaveManager.validate_data(good.duplicate(true)), "Save v8+ válido")
	var bad_cases := {
		"hora antes das 6h": func(d: Dictionary) -> void: d["minutes"] = 100,
		"hora depois das 2h": func(d: Dictionary) -> void: d["minutes"] = 2000,
		"morador desconhecido": func(d: Dictionary) -> void: d["friendship"]["fulano"] = {"points": 0, "talk_day": 0, "gift_day": 0, "met_day": 0},
		"pontos demais": func(d: Dictionary) -> void: d["friendship"]["lina"]["points"] = 5000,
		"amizade sem met_day": func(d: Dictionary) -> void: d["friendship"]["lina"].erase("met_day"),
		"pedido desconhecido": func(d: Dictionary) -> void: d["requests"]["bolo"] = {"done": false, "asked_day": 0},
		"pedido sem done": func(d: Dictionary) -> void: d["requests"]["tiao_sopa"].erase("done"),
	}
	for label: String in bad_cases:
		var data: Dictionary = good.duplicate(true)
		bad_cases[label].call(data)
		_check(not SaveManager.validate_data(data), "Recusa save com %s" % label)


func _test_migration_v7() -> void:
	GameState.new_game()
	var data := GameState.to_dict()
	data.erase("minutes")
	data.erase("friendship")
	data.erase("requests")
	data["schema_version"] = 7
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	GameState.set_minutes(900)
	_check(SaveManager.load_game() == SaveManager.Result.OK, "Save v7 carrega")
	_check(GameState.minutes == 360 and GameState.friendship.is_empty() and GameState.requests.is_empty(), "Migra: 6h, sem amizade nem pedidos")


# ---------------------------------------------------------------- apoio

## Põe o relógio na hora dada, sem sobra acumulada (para o teste não andar sozinho).
func _at(minutes: int) -> void:
	GameState._clock_accum = 0.0
	GameState.set_minutes(minutes)


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


## Simula o morador andando por `seconds` (passos de 1/20 s).
func _run_npc(npc: Npc, seconds: float) -> void:
	for i in int(seconds * 20):
		if not is_instance_valid(npc) or npc.is_queued_for_deletion():
			return
		npc._process(0.05)


## Põe o jogador à esquerda do morador, olhando para ele.
func _face(map: GameMap, npc: Npc) -> void:
	var cell := map.world_to_cell(npc.global_position)
	_main.player.global_position = map.cell_to_world(cell + Vector2i.LEFT)
	_main.player.facing = Vector2i.RIGHT


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		printerr("  FALHA ", label)
