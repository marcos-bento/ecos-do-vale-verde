# Pacote História 4: cenas de coração dos outros moradores, cenas de passagem, acontecimentos do dia
# e marcos da vila.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_historia4
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/historia4/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	_test_heart_data()
	await _test_heart_talk()
	await _test_passing()
	await _test_happenings()
	_test_milestones()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _wait(n: int = 3) -> void:
	for i in n:
		await get_tree().process_frame


func _test_heart_data() -> void:
	for npc_id: String in ["tiao", "lina", "cida", "zeca", "juca", "rosa", "tonho", "dita"]:
		var events: Dictionary = GameData.HEART_EVENTS.get(npc_id, {})
		_check(events.keys() == [2, 5, 8], "%s: cenas de 2, 5 e 8 corações" % npc_id)
	for npc_id: String in GameData.MARRIAGE_CANDIDATES:
		_check((GameData.HEART_EVENTS[npc_id] as Dictionary).keys() == [2, 4, 6, 8], "%s (candidato): segue com 2, 4, 6 e 8" % npc_id)
	for npc_id: String in GameData.HEART_REWARDS:
		for threshold: int in GameData.HEART_REWARDS[npc_id]:
			var reward: Dictionary = GameData.HEART_REWARDS[npc_id][threshold]
			for item_id: String in reward.get("items", {}):
				_check(GameData.get_item(item_id) != null, "Recompensa existe: " + item_id)


func _test_heart_talk() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.day = 3
	GameState.set_minutes(600)
	await _main.change_map("village", "", false, true)
	await _wait()
	GameState.clock_enabled = false
	var tiao: Npc = _main.current_map.find_npc("tiao")
	_check(tiao != null, "Seu Tião na vila")
	if tiao == null:
		return
	GameState.add_friendship("tiao", 8 * GameData.POINTS_PER_HEART)
	_main.talk_to(tiao)
	_check(GameState.pending_heart_event("tiao") == 8 and not GameState.has_flag("galpao_tiao"), "Com receita ou história do roteiro, a cena de coração espera a vez")
	while _main.dialogue.is_open():
		_main.dialogue.advance()
		await get_tree().process_frame
	_main._close_modal()
	for quest_id: String in QuestBook.ORDER:
		if QuestBook.QUESTS[quest_id]["npc"] == "tiao":
			GameState.quests[quest_id] = {"step": 0, "started": 1, "done": 1, "base": 0, "events": []}
	GameState.npc_talks.clear()
	while GameState.pending_friend_recipe("tiao") != "":
		GameState.learn_recipe(GameState.pending_friend_recipe("tiao"))
	var wood := GameState.count_any("wood")
	_main.talk_to(tiao)
	_check(_main.dialogue._lines[0].begins_with("Toma. É a chave do galpão"), "8 corações: a chave do galpão")
	_check(GameState.has_flag("galpao_tiao") and GameState.count_any("wood") + GameState.chest_count("wood") >= wood + 30, "Galpão: madeira, pedra e espantalho")
	_check(tiao.get_node_or_null("Reacao") != null, "Balão de reação na cena de coração")
	while _main.dialogue.is_open():
		_main.dialogue.advance()
		await get_tree().process_frame
	_main._close_modal()
	_check(GameState.pending_heart_event("tiao") == 5, "Depois vem a de 5 (que ficou para trás)")
	GameState.add_friendship("zeca", 8 * GameData.POINTS_PER_HEART)
	GameState.mark_heart_event("zeca", 8)
	GameState.apply_heart_reward("zeca", 8)
	_check(GameState.has_flag("vara_dito"), "Vara do Dito: marca de sorte na pesca")
	GameState.day = GameData.DAYS_PER_SEASON + 5
	GameState.weather_today = "chuva"
	GameState.set_minutes(1110)
	var rng := RandomNumberGenerator.new()
	var rare_with := 0
	var rare_without := 0
	for i in 400:
		rng.seed = i
		if GameData.FISH.get(GameState.roll_fish(rng, "", "road"), {"weight": 99})["weight"] <= GameData.RARE_FISH_WEIGHT:
			rare_with += 1
	GameState.flags.erase("vara_dito")
	for i in 400:
		rng.seed = i
		if GameData.FISH.get(GameState.roll_fish(rng, "", "road"), {"weight": 99})["weight"] <= GameData.RARE_FISH_WEIGHT:
			rare_without += 1
	_check(rare_with > rare_without, "Com a vara do Dito sai mais peixe raro (%d x %d)" % [rare_with, rare_without])
	GameState.day = 3
	GameState.apply_heart_reward("cida", 8)
	await _main.change_map("shop", "", false, true)
	_check(_main.current_map.display_name.contains("Fazenda do Alto"), "Placa nova do Empório")


func _test_passing() -> void:
	for id: String in GameData.PASSING_SCENES:
		var scene: Dictionary = GameData.PASSING_SCENES[id]
		_check(not (scene["lines"] as Array).is_empty(), "Cena %s tem falas" % id)
	# Seu Tião e Seu Zeca na praça, às 19h.
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.day = 5
	GameState.weather_today = "sol"
	GameState.set_minutes(1140)
	await _main.change_map("village", "", false, true)
	await _wait(4)
	GameState.clock_enabled = false
	var map: GameMap = _main.current_map
	_check(map.find_npc("tiao") != null and map.find_npc("zeca") != null, "Tião e Zeca na praça às 19h")
	_check(_main.passing.ready_scene() == "peixe_1980" or _main.passing.playing == "peixe_1980", "Cena do peixe de 1980 na hora")
	if _main.passing.playing == "":
		_main.passing.check()
	await _wait()
	_check(_main.passing.playing == "peixe_1980" and _main.hud.message_label.text.begins_with("Seu Zeca:"), "Toca: fala no canto")
	_check(map.find_npc("zeca").get_node_or_null("Reacao") != null, "Balão sobre quem fala")
	_check(not get_tree().paused, "Não pausa o jogo")
	_check(_main.passing.ready_scene() == "", "Não repete")
	_main.passing.stop()
	GameState.day += GameData.PASSING_REPEAT_DAYS
	_check(_main.passing.scene_ok("peixe_1980", map), "Uma estação depois, pode de novo")
	# A Dita vai à forja nas quintas: a cena do prego.
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.day = 26 # quinta (verão 1 em diante a Dita já chegou)
	while GameData.weekday(GameState.day) != 4 or not GameData.npc_present("dita"):
		GameState.day += 1
	GameState.weather_today = "sol"
	GameState.set_minutes(620)
	GameState.restore["restored"]["chafariz"] = 1
	await _main.change_map("village", "", false, true)
	await _wait(4)
	GameState.clock_enabled = false
	map = _main.current_map
	_check(map.find_npc("dita") != null and map.find_npc("joana") != null, "Quinta: Dita perto da forja da Joana")
	_check(_main.passing.scene_ok("prego", map), "Cena do prego na hora")
	_main.passing.stop()


func _test_happenings() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.climate_enabled = true
	# Nevasca: 1 ou 2 dias por inverno, sempre neve, conversa vale o dobro.
	var blizzards := 0
	for d in range(GameData.DAYS_PER_SEASON * 3 + 1, GameData.DAYS_PER_SEASON * 4 + 1):
		if GameState.is_blizzard_day(d):
			blizzards += 1
			_check(GameState.roll_weather(d) == "neve", "Dia de nevasca é de neve")
	_check(blizzards >= 1 and blizzards <= 2, "1 ou 2 nevascas no inverno (%d)" % blizzards)
	for d in range(2, GameData.DAYS_PER_SEASON * 3):
		if GameState.is_blizzard_day(d):
			_check(false, "Nevasca fora do inverno")
	# Cheia: dois dias de tempestade no verão fecham a ponte.
	GameState.day = GameData.DAYS_PER_SEASON + 5
	GameState.weather_today = "tempestade"
	GameState._happenings_new_day("")
	_check(not GameState.flood_active(), "Um dia de tempestade: ainda não")
	GameState._happenings_new_day("")
	_check(GameState.flood_active() and GameState.happenings_text().contains("ponte"), "Dois dias: cheia, com aviso")
	await _main.change_map("road", "", false, true)
	await _wait()
	_check(not _main._flood_cells.is_empty() and _main._flood_cells.all(func(c: Vector2i) -> bool: return _main.current_map.is_blocked(c)), "Ponte fechada na Estrada (%d células)" % _main._flood_cells.size())
	_check(_main._happening_line("dita").contains("madeira"), "A Dita pede a madeira")
	GameState.add_item("wood", GameData.FLOOD_WOOD)
	_check(_main._happening_line("dita").begins_with("Madeira boa") and not GameState.flood_active(), "Com a madeira, ela conserta")
	_check(_main._flood_cells.is_empty(), "Ponte aberta de novo")
	# Apagão.
	GameState.day = GameData.DAYS_PER_SEASON * 3 + 3
	GameState.weather_today = "tempestade"
	GameState.restore["restored"]["luz"] = 1
	_check(GameState.blackout_today(), "Apagão: inverno, tempestade, luz feita")
	await _main.change_map("village", "", false, true)
	await _wait()
	var lamps := -1
	for node in _main.current_map.get_children():
		if node is ValleyRestoration:
			lamps = (node as ValleyRestoration).lamp_lights.size()
	_check(lamps == 0, "Sem luz nos postes na noite do apagão (%d)" % lamps)
	GameState.weather_today = "sol"
	_check(not GameState.blackout_today(), "Sem tempestade, sem apagão")
	# Correio atrasado: tempestade numa quarta.
	GameState.day = 10
	while GameData.weekday(GameState.day) != 3:
		GameState.day += 1
	var before: int = GameState.mail["inbox"].size()
	_check(GameState.mail_new_day("tempestade") == 0 and GameState.happenings_text().contains("Correio atrasado"), "Quarta de tempestade: nada chega")
	GameState.day += 1
	var arrived := GameState.mail_new_day("sol")
	var keys: Array = GameState.mail["inbox"].map(func(e: Dictionary) -> String: return e["letter"])
	_check(arrived > 0 and keys.has("correio_atrasado"), "Quinta: chegam as de ontem e o pedido de desculpas do Elias")
	# Corvos: o Seu Tião ensina o espantalho.
	GameState.happenings["corvos_dia"] = GameState.day
	_check(_main._happening_line("tiao").contains("espantalho") and GameState.has_flag("espantalho_tiao"), "Depois dos corvos, o Tião dá o espantalho")
	_check(_main._happening_line("tiao") == "", "Uma vez só")
	# TV avisa amanhã.
	GameState.day = GameData.DAYS_PER_SEASON * 3 + 1
	while not GameState.is_blizzard_day(GameState.day + 1):
		GameState.day += 1
	GameState.weather_tomorrow = "neve"
	_check(GameState.tv_program(0).any(func(l: String) -> bool: return l.contains("nevasca")), "TV avisa a nevasca")
	# Nevasca: conversa vale o dobro.
	GameState.day += 1
	var f0 := int(GameState._friend("lina")["points"])
	GameState.register_talk("lina")
	var f1 := int(GameState._friend("lina")["points"])
	_check(f1 - f0 == GameData.TALK_POINTS * 2, "Nevasca: conversa vale o dobro")


func _test_milestones() -> void:
	GameState.new_game()
	GameState.day = 80 # Marina, Elias, Rafa e Dita já chegaram
	GameState.restore["restored"]["chafariz"] = 1
	_check(GameState.population() >= 10, "Ano 1, outono: 10 moradores ou mais (%d)" % GameState.population())
	GameState.mail_new_day("sol")
	var keys: Array = GameState.mail["inbox"].map(func(e: Dictionary) -> String: return e["letter"])
	_check(keys.has("dez_moradores"), "Carta: 10 moradores e contando")
	_check(not keys.has("quadro_campeoes") and not keys.has("tradicao_arroz"), "Sem campeão e sem casamento, sem essas cartas")
	GameState.festivals["teste:1"] = {"item": "turnip", "place": 1}
	GameState.spouse = "helena"
	GameState.day += 1
	GameState.mail_new_day("sol")
	keys = GameState.mail["inbox"].map(func(e: Dictionary) -> String: return e["letter"])
	_check(keys.has("quadro_campeoes") and keys.has("tradicao_arroz"), "Campeão da festa e primeiro casamento: cartas")


func _test_save() -> void:
	GameState.new_game()
	GameState.scenes_seen["sapo"] = 4
	GameState.happenings["corvos_dia"] = 7
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva")
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.get_save_path()))
	_check(int(data["schema_version"]) >= 47, "Save v47")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.scenes_seen.get("sapo") == 4 and GameState.happenings.get("corvos_dia") == 7, "Cenas e acontecimentos voltam do save")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
