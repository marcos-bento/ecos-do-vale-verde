# Quests do roteiro (Pacote História 1, 14/12): QuestBook com 5 histórias do Ano 1 (Lina, Joana, Juca,
# Seu Tião, Seu Zeca); início numa janela de hora/estação/lugar, lembrete, relato, recompensa e o Eco
# que toca depois da fala; o chafariz à noite; o Tucunaré Velho na lagoa; a carta da Vó Aurora; o
# Jornal; save v36.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_quests
extends Node

const TEST_DIR := "user://test_saves/quests/"
const SUMMER_1 := 29

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0

	_test_data()
	_test_borboletas()
	_test_mapa_do_pai()
	await _test_moedinha()
	await _test_semente()
	_test_tucunare()
	await _test_journal()
	_test_save()

	GameState.clock_enabled = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _fresh(day: int = 2) -> void:
	GameState.new_game()
	if not GameState.farms.has("farm"):
		GameState.farms["farm"] = {}
	GameState.clock_enabled = false
	GameState.climate_enabled = true
	GameState.day = day
	GameState.weather_today = "sol"


func _meet(npc_id: String, hearts: int) -> void:
	var today := GameState.day
	GameState.day = maxi(1, today - 1)
	GameState.register_talk(npc_id)
	GameState.day = today
	GameState.add_friendship(npc_id, hearts * GameData.POINTS_PER_HEART)


func _test_data() -> void:
	var bad: Array = []
	for quest_id: String in QuestBook.ORDER:
		var q: Dictionary = QuestBook.QUESTS[quest_id]
		if GameData.get_npc(q["npc"]) == null or (q["start_lines"] as Array).size() < 3 or (q["steps"] as Array).is_empty():
			bad.append(quest_id)
		for step: Dictionary in q["steps"]:
			if String(step.get("text", "")) == "" or (step.has("eco") and not GameData.ECOS.has(step["eco"])):
				bad.append(quest_id)
			if step.has("talk") and (GameData.get_npc(step["talk"]["npc"]) == null or (step.get("lines", []) as Array).is_empty()):
				bad.append(quest_id)
			for item_id: String in step.get("goal", {}).get("items", {}):
				if GameData.get_item(item_id) == null:
					bad.append(quest_id)
		for item_id: String in q.get("reward", {}).get("items", {}):
			if GameData.get_item(item_id) == null:
				bad.append(quest_id)
	_check(QuestBook.ORDER.size() == QuestBook.QUESTS.size() and QuestBook.ORDER.size() >= 8 and bad.is_empty(), "%d histórias com dados válidos %s" % [QuestBook.ORDER.size(), bad])
	var aurora: Array = (load("res://data/letters/cartas.tres") as LetterBook).letters.filter(func(l: Dictionary) -> bool: return l["id"] == "carta_aurora")
	_check(aurora.size() == 1 and int(aurora[0]["trigger"]["day"]) == 2 and String(aurora[0]["body"]).contains("orelha no chão"),
		"Carta da Vó Aurora chega no dia 2")
	_check(GameData.get_item("tucunare_velho") != null and int(GameData.FISH["tucunare_velho"]["weight"]) == 0, "Tucunaré Velho existe e não sai no sorteio comum")


func _test_borboletas() -> void:
	_fresh(5)
	_meet("lina", 2)
	GameState.minutes = 14 * 60
	_check(GameState.quest_talk("lina", "farm").is_empty(), "Lina: às 14h ainda não")
	GameState.minutes = 15 * 60 + 30
	_check(GameState.quest_talk("lina", "village").is_empty(), "Lina: só na fazenda")
	GameState.weather_today = "chuva"
	_check(GameState.quest_talk("lina", "farm").is_empty(), "Lina: só em dia de sol")
	GameState.weather_today = "sol"
	var talk := GameState.quest_talk("lina", "farm")
	_check(talk.get("kind") == "start" and talk["quest"] == "borboletas", "Lina dá a quest numa tarde de sol na fazenda")
	GameState.start_quest("borboletas")
	_check(GameState.quest_status("borboletas") == "active" and GameState.quest_hint_visible("borboletas") == false, "Em andamento")
	talk = GameState.quest_talk("lina", "farm")
	_check(talk.get("kind") == "remind" and String(talk["lines"][0]).contains("Faltam 5 margarida"), "Lembrete: %s" % [talk.get("lines")])
	for i in 5:
		GameState.farms["farm"][Vector2i(40 + i, 40)] = {"crop_id": "daisy", "growth_days": 99}
	GameState.farms["farm"][Vector2i(45, 40)] = {"crop_id": "daisy", "growth_days": 0}
	_check(GameState.quest_goal_progress("borboletas")["done"], "5 margaridas floridas")
	GameState.minutes = 18 * 60
	_check(GameState.quest_talk("lina", "farm").is_empty(), "Às 18h a Lina não conta borboletas")
	GameState.minutes = 16 * 60
	talk = GameState.quest_talk("lina", "farm")
	_check(talk.get("kind") == "report" and String(talk["lines"][0]).contains("SETE"), "Relato: sete borboletas")
	var seeds := GameState.item_count("daisy_seed")
	var points := GameState.friendship_points("lina")
	var eco := GameState.advance_quest("borboletas")
	_check(eco == "" and GameState.quest_status("borboletas") == "done" and GameState.item_count("daisy_seed") == seeds + 10
		and GameState.friendship_points("lina") == points + 150, "Concluída: 10 sementes de margarida e amizade")
	_check(GameState.quest_talk("lina", "farm").is_empty(), "Depois de concluída, não volta")


func _first_day_with_weekday(weekday: int) -> int:
	var d := 2
	while GameData.weekday(d) != weekday:
		d += 1
	return d


func _test_mapa_do_pai() -> void:
	_fresh(_first_day_with_weekday(1))
	_meet("joana", 2)
	GameState.minutes = 11 * 60
	_check(GameState.quest_talk("joana", "village").is_empty(), "Joana: segunda não")
	GameState.day += 1
	_check(GameState.quest_talk("joana", "village").is_empty() and not GameState.quest_hint_visible("mapa_do_pai"), "Joana: sem picareta, nem pista")
	GameState.set_flag("pickaxe")
	_check(GameState.quest_hint_visible("mapa_do_pai") and GameState.quest_talk("joana", "village").get("kind") == "start", "Com picareta, na terça: dá a quest")
	GameState.start_quest("mapa_do_pai")
	var talk := GameState.quest_talk("joana", "village")
	_check(talk.get("kind") == "remind" and String(talk["lines"][0]).contains("50 pedra e 10 minério de cobre"), "Lembrete: %s" % [talk.get("lines")])
	GameState.add_item("stone", 60, false)
	GameState.add_item("copper_ore", 10, false)
	GameState.day += 1
	_check(GameState.quest_talk("joana", "village").get("kind") == "remind" or GameState.quest_talk("joana", "village").is_empty(),
		"Na quarta não relata (só terça ou quinta)")
	GameState.day += 1
	var money := GameState.wallet
	_check(GameState.quest_talk("joana", "village").get("kind") == "report", "Na quinta relata")
	var eco := GameState.advance_quest("mapa_do_pai")
	_check(eco == "mapa" and GameState.item_count("stone") == 10 and GameState.item_count("copper_ore") == 0
		and GameState.wallet == money + 400 and GameState.quest_status("mapa_do_pai") == "done", "Entrega as pedras e o cobre, ganha 400 e o Eco 6")


func _test_moedinha() -> void:
	_fresh(10)
	_meet("juca", 1)
	_check(GameState.quest_talk("juca", "village").is_empty() and not GameState.quest_hint_visible("moedinha"), "Sem chafariz restaurado, nada")
	GameState.restore["restored"]["chafariz"] = 9
	_check(GameState.quest_hint_visible("moedinha") and GameState.quest_talk("juca", "village").get("kind") == "start", "Com o chafariz jorrando, o Juca conta")
	GameState.start_quest("moedinha")
	_check(not GameState.quest_event("moedinha", "outra_coisa"), "Evento errado não conta")
	await _main.change_map("village", "saida_estrada", false, true)
	var fountain: Interactable = _main.current_map.get_node("Interactables/Chafariz")
	GameState.minutes = 15 * 60
	_main._use_interactable(fountain)
	_check(int(GameState.quests["moedinha"]["step"]) == 0, "De dia o chafariz não mostra a moeda")
	GameState.minutes = 20 * 60 + 30
	_main._use_interactable(fountain)
	_check(int(GameState.quests["moedinha"]["step"]) == 1 and GameState.quest_step("moedinha")["talk"]["npc"] == "tiao",
		"À noite acha a moeda; o passo seguinte é falar com o Seu Tião")
	_check(GameState.quest_talk("juca", "village").is_empty(), "O Juca não é mais quem recebe")
	_meet("tiao", 0)
	var talk := GameState.quest_talk("tiao", "village")
	_check(talk.get("kind") == "report" and talk["quest"] == "moedinha", "Seu Tião recebe a moeda")
	_check(GameState.advance_quest("moedinha") == "chafariz" and GameState.quest_status("moedinha") == "done", "Concluída com o Eco 1")


## Ponta a ponta: o relato pela conversa de verdade e o Eco tocando depois da fala.
func _test_semente() -> void:
	_fresh(SUMMER_1 + 1)
	_meet("tiao", 3)
	GameState.clock_enabled = true
	GameState.set_minutes(9 * 60)
	await _main.change_map("village", "saida_estrada", false, true)
	await get_tree().create_timer(0.3).timeout
	var tiao: Npc = _main.current_map.find_npc("tiao")
	_check(tiao != null, "Seu Tião na praça às 9h")
	if tiao == null:
		return
	var seeds := GameState.item_count("corn_seed")
	# Receita de amizade pendente vem antes da quest na conversa (aprende antes, para o teste).
	var recipe := GameState.pending_friend_recipe("tiao")
	if recipe != "":
		GameState.learn_recipe(recipe)
	_main.talk_to(tiao)
	await get_tree().process_frame
	_check(_main.dialogue.is_open() and GameState.quest_status("semente_aurora") == "active" and GameState.item_count("corn_seed") == seeds + 5,
		"Na conversa o Seu Tião dá a quest e 5 sementes de milho")
	await _finish_dialogue()
	_check(not get_tree().paused, "Depois da fala volta ao jogo")
	GameState.record("harvested", "corn", 3)
	_check(GameState.quest_goal_progress("semente_aurora")["have"] == 3, "Conta só as colhidas depois de começar (3/5)")
	GameState.record("harvested", "corn", 2)
	_main.talk_to(tiao)
	await get_tree().process_frame
	_check(_main.dialogue.is_open() and GameState.quest_status("semente_aurora") == "done", "Relata na conversa e conclui")
	await _finish_dialogue()
	_check(_main.eco_scene.is_playing() and get_tree().paused and _main.eco_scene.title_label.text == "Eco 2 · A semente da Aurora",
		"Depois da fala, toca o Eco 2")
	for i in 5:
		_main.eco_scene.advance()
	await get_tree().process_frame
	_check(not _main.eco_scene.is_playing() and not get_tree().paused and GameState.eco_seen("semente"), "O Eco fica no Diário e o jogo volta")
	GameState.clock_enabled = false


func _finish_dialogue() -> void:
	var guard := 0
	while _main.dialogue.is_open() and guard < 20:
		_main.dialogue.advance()
		await get_tree().process_frame
		guard += 1


func _test_tucunare() -> void:
	_fresh(SUMMER_1 + 21)
	_meet("zeca", 2)
	GameState.minutes = 10 * 60
	_check(GameState.quest_talk("zeca", "road").is_empty(), "Sem vara de pesca, nada")
	GameState.set_flag("fishing_rod")
	GameState.day -= 1
	_check(GameState.quest_talk("zeca", "road").is_empty(), "Antes da Festa da Lagoa, nada")
	GameState.day += 1
	_check(GameState.quest_talk("zeca", "road").get("kind") == "start", "Depois da festa, o Zeca conta do Tucunaré Velho")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	GameState.weather_today = "chuva"
	GameState.minutes = 18 * 60 + 30
	var before := 0
	for i in 40:
		if GameState.roll_fish(rng, "", "farm") == "tucunare_velho":
			before += 1
	_check(before == 0, "Sem a quest, ele não morde")
	GameState.start_quest("tucunare_velho")
	var at_farm := 0
	var at_road := 0
	for i in 40:
		if GameState.roll_fish(rng, "", "farm") == "tucunare_velho":
			at_farm += 1
		if GameState.roll_fish(rng, "", "road") == "tucunare_velho":
			at_road += 1
	_check(at_farm > 5 and at_road == 0, "Com a quest: morde na lagoa da fazenda (%d/40), nunca no riacho" % at_farm)
	GameState.weather_today = "sol"
	var dry := 0
	for i in 40:
		if GameState.roll_fish(rng, "", "farm") == "tucunare_velho":
			dry += 1
	_check(dry == 0, "Sem chuva, não aparece")
	GameState.record("caught", "tucunare_velho")
	var money := GameState.wallet
	_check(GameState.quest_talk("zeca", "road").get("kind") == "report", "Mostra ao Zeca")
	GameState.advance_quest("tucunare_velho")
	_check(GameState.quest_status("tucunare_velho") == "done" and GameState.wallet == money + 600, "Concluída: 600 moedas")
	var later := 0
	GameState.weather_today = "chuva"
	for i in 40:
		if GameState.roll_fish(rng, "", "farm") == "tucunare_velho":
			later += 1
	_check(later == 0, "Depois de pescado, não volta")


func _test_journal() -> void:
	_fresh(5)
	_meet("lina", 1)
	_meet("joana", 1)
	var journal: JournalScreen = _main.pause_menu.journal_screen
	journal.open()
	await get_tree().process_frame
	var texts: Array = Array(journal.row_texts())
	_check(texts.has("Pistas") and texts.any(func(t: String) -> bool: return t.begins_with("? A Lina vive falando das borboletas"))
		and not texts.any(func(t: String) -> bool: return t.contains("papel velho")), "Pistas: a da Lina sim; a da Joana só com picareta %s" % [texts])
	journal.close()
	_meet("lina", 1)
	GameState.start_quest("borboletas")
	journal.open()
	await get_tree().process_frame
	texts = Array(journal.row_texts())
	_check(texts.has("Histórias") and texts.any(func(t: String) -> bool: return t.begins_with("• Sete borboletas · com Lina") and t.contains("(0/5)")),
		"Histórias: Sete borboletas com o progresso %s" % [texts])
	journal.close()
	for i in 5:
		GameState.farms["farm"][Vector2i(40 + i, 40)] = {"crop_id": "daisy", "growth_days": 99}
	GameState.advance_quest("borboletas")
	journal.open()
	await get_tree().process_frame
	texts = Array(journal.row_texts())
	_check(texts.any(func(t: String) -> bool: return t.begins_with("✓ História: Sete borboletas")), "Concluída aparece no Jornal")
	journal.close()


func _test_save() -> void:
	_fresh(5)
	_meet("lina", 2)
	GameState.start_quest("borboletas")
	GameState.restore["restored"]["chafariz"] = 3
	_meet("juca", 1)
	GameState.start_quest("moedinha")
	GameState.quest_event("moedinha", "moeda")
	var saved: Dictionary = GameState.quests.duplicate(true)
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com as histórias")
	GameState.new_game()
	_check(GameState.quests.is_empty(), "Jogo novo sem histórias")
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.quests == saved and int(GameState.quests["moedinha"]["step"]) == 1,
		"Carrega as histórias no passo certo")
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	_check(int(data["schema_version"]) == SaveManager.SCHEMA_VERSION, "Save na versão atual")
	data["schema_version"] = 35
	data.erase("quests")
	file = FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.quests.is_empty(), "Save v35 abre sem histórias")
	var bad := data.duplicate(true)
	bad["schema_version"] = 36
	bad["quests"] = {"nao_existe": {"step": 0, "started": 1, "done": 0, "base": 0, "events": []}}
	_check(not SaveManager.validate_data(bad), "História inexistente é recusada")
	bad["quests"] = {"borboletas": {"step": 5, "started": 1, "done": 0, "base": 0, "events": []}}
	_check(not SaveManager.validate_data(bad), "Passo fora da história é recusado")


func _check(ok: bool, what: String) -> void:
	if ok:
		print("  ok  ", what)
	else:
		_failures += 1
		print("  FALHA  ", what)
