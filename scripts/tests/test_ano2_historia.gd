# Pacote Ano 2 (20/12): Enfermeira Bia e o Posto de Saúde, Coração de pescador, Dr. Valter e a votação
# da mineradora, Dia da Aurora com o Eco final, A Moda do Vale, Mascate fora de época e o Tonho no apagão.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_ano2_historia
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/ano2_historia/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	await _test_bia()
	_test_faint()
	_test_valter()
	await _test_vote()
	_test_vote_auto()
	await _test_aurora()
	_test_zeca()
	_test_moda()
	_test_mascate()
	_test_blackout()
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


func _close_dialogue() -> void:
	var guard := 0
	while _main.dialogue.is_open() and guard < 40:
		_main.dialogue.advance()
		await get_tree().process_frame
		guard += 1
	_main._close_modal()


func _letters() -> Array:
	return GameState.mail["inbox"].map(func(e: Dictionary) -> String: return e["letter"])


func _test_bia() -> void:
	_fresh(GameData.POSTO_ARRIVAL_DAY - 1)
	_check(not GameData.npc_present("bia"), "Antes do verão do Ano 2: sem Bia")
	GameState.day = GameData.POSTO_ARRIVAL_DAY
	_check(GameState.population(["bia"]) >= GameData.POSTO_POPULATION and GameData.npc_present("bia"), "Verão do Ano 2, vila com mais de 10: a Bia chega")
	_check(GameData.get_npc("bia").sheet != null and GameData.get_npc("bia").portrait != null, "Bia: folha e retrato do Codex")
	_check((GameData.HEART_EVENTS["bia"] as Dictionary).keys() == [2, 5, 8], "Bia: cenas de 2, 5 e 8 corações")
	_check(GameData.npc_slot("bia", 600, false)["map"] == "posto_saude" and GameData.npc_slot("bia", 600, true)["map"] == "posto_saude", "De dia, a Bia está no posto (sol ou chuva)")
	GameState.clock_enabled = true
	GameState.set_minutes(600)
	_check(GameState.shop_is_open("posto"), "Às 10h o posto atende")
	GameState.set_minutes(1100)
	_check(not GameState.shop_is_open("posto"), "Às 18h20 o posto está fechado")
	GameState.clock_enabled = false
	_check(int(GameState._letter_matches(GameData.letter("posto_aberto")).size()) == 1, "Carta da Bia quando o posto abre")
	await _main.change_map("village", "", false, true)
	await _wait()
	var door: Interactable = _main.current_map.get_interactable(Vector2i(24, 20))
	_check(door != null and door.target_map == "posto_saude", "Posto de Saúde ao norte da praça, com porta")
	await _main.change_map("posto_saude", "porta", false, true)
	await _wait()
	var counter: Interactable = _main.current_map.get_interactable(Vector2i(12, 6))
	_check(_main.current_map.display_name == "Posto de Saúde" and counter != null and counter.shop_id == "posto", "Dentro do posto: a mesa de ervas é o balcão dos remédios")
	_check(GameData.SHOPS["posto"].prices["herbal_tea"] < GameData.get_item("herbal_tea").buy_price, "Chá de ervas mais barato que no Empório")
	_fresh(GameData.POSTO_ARRIVAL_DAY - 30)
	await _main.change_map("village", "", false, true)
	await _wait()
	var none: Interactable = _main.current_map.get_interactable(Vector2i(24, 20))
	_check(none == null or none.target_map != "posto_saude", "Antes da Bia, o posto não aparece")


func _test_faint() -> void:
	_fresh(GameData.POSTO_ARRIVAL_DAY + 2)
	GameState.end_day(true, "energy")
	_check(GameState.energy == roundi(GameState.max_energy * GameData.FAINT_ENERGY_BIA), "Com a Bia, desmaiar custa menos (3/4 da energia)")
	_fresh(20)
	GameState.end_day(true, "energy")
	_check(GameState.energy == GameState.max_energy / 2, "Sem a Bia: metade da energia")


func _test_valter() -> void:
	_fresh(GameData.VALTER_VISIT_DAY - 1)
	_check(not GameData.npc_present("valter"), "Dr. Valter não mora no vale")
	_check(GameState._letter_matches(GameData.letter("visita_valter")).size() == 1, "Véspera: carta do Tião sobre a visita")
	GameState.day = GameData.VALTER_VISIT_DAY
	var population := GameState.population()
	_check(GameData.npc_present("valter") and GameState.population() == population, "Na visita ele aparece, sem contar como morador")
	_check(GameData.npc_slot("valter", 700, false)["map"] == "village", "Dr. Valter na praça")
	var lines := GameState.valter_lines()
	_check(lines.size() >= 3 and GameState.chapter_reached("03_fartura_e_ameaca"), "A proposta da mineradora: capítulo 3")
	GameState.day += 1
	_check(not GameData.npc_present("valter"), "No dia seguinte ele foi embora")
	GameState.day = GameData.VALTER_VISIT_DAY + 1
	while not (GameState.season() == "autumn" and GameState.day_of_season() == 16):
		GameState.day += 1
	_check(GameState._letter_matches(GameData.letter("votacao_marcada")).size() == 1, "A Associação marca a votação (carta)")


func _test_vote() -> void:
	_fresh(GameData.VOTE_DAY, 700)
	for project: String in ["chafariz", "feira", "luz", "coreto"]:
		GameState.restore["restored"][project] = 1
	_check(GameState.gathering_today().get("kind", "") == "votacao" and GameState.gathering_now() == "votacao", "Dia da votação: assembleia na praça")
	var spot := GameData.festival_spot("cida")
	_check(GameData.npc_slot("cida", 700, false)["cell"] == spot[0] and GameData.npc_slot("cida", 900, false)["cell"] != spot[0], "Os moradores se juntam na praça e depois voltam à rotina")
	_check(GameData.npc_present("valter") and GameData.npc_slot("valter", 700, false)["map"] == "village", "O Dr. Valter volta para a votação")
	GameState.clock_enabled = true
	GameState.set_minutes(700)
	await _main.change_map("village", "", false, true)
	await _wait(6)
	GameState.clock_enabled = false
	var tiao: Npc = _main.current_map.find_npc("tiao")
	_check(tiao != null, "Seu Tião na assembleia")
	if tiao == null:
		return
	_main.talk_to(tiao)
	await _wait()
	var text := "\n".join(_main.dialogue._lines)
	_check(text.contains("Contei os votos") and GameState.has_flag("votacao_feita") and GameState.has_flag("riacho_salvo"), "Vale vivo: o vale escolhe o riacho")
	await _close_dialogue()
	await _wait(4)
	if _main.picture.is_showing():
		_main.picture.close_now()
		await _wait()
	_check(GameState.chapter_reached("05_a_vila_cresce"), "Capítulo 5 depois da votação")
	GameState.mail_new_day()
	_check(_letters().has("votacao_riacho"), "Carta da Associação com o resultado")
	_check(GameState.gathering_today().is_empty(), "Depois de votar, a reunião acaba")


func _test_vote_auto() -> void:
	_fresh(GameData.VOTE_DAY, 1300)
	GameState.end_day()
	_check(GameState.has_flag("votacao_feita") and GameState.has_flag("licenca_mineradora") and not GameState.has_flag("riacho_salvo"),
		"Sem ir à praça e sem vale vivo: a votação acontece e a mineradora leva só uma licença")
	GameState.mail_new_day()
	_check(_letters().has("votacao_licenca"), "Carta com o resultado apertado")


func _test_aurora() -> void:
	var aurora_day := GameData.DAYS_PER_SEASON * 4 + GameData.DAYS_PER_SEASON * 2 + GameData.AURORA_DAY
	_fresh(aurora_day - GameData.DAYS_PER_SEASON * 4, 1100)
	_check(not GameState.aurora_day_today(), "No Ano 1 ainda não tem Dia da Aurora")
	_fresh(aurora_day, 1100)
	_check(GameState.aurora_day_today() and GameState.gathering_now() == "aurora", "Ano 2, 28 de outono: Dia da Aurora na praça")
	for eco_id: String in GameData.ECO_ORDER:
		GameState.see_eco(eco_id)
	_check(GameState.ecos_seen_count() == 8, "8 Ecos vistos")
	GameState.clock_enabled = true
	GameState.set_minutes(1100)
	await _main.change_map("village", "", false, true)
	await _wait(6)
	GameState.clock_enabled = false
	var tiao: Npc = _main.current_map.find_npc("tiao")
	_check(tiao != null, "Seu Tião na praça no Dia da Aurora")
	if tiao == null:
		return
	_main.talk_to(tiao)
	await _wait()
	_check("\n".join(_main.dialogue._lines).contains("Dia da Aurora"), "Homenagem do Seu Tião")
	await _close_dialogue()
	await _wait(4)
	_check(_main.eco_scene.is_playing(), "Com os 8 Ecos: o Eco final toca")
	_check(_main.eco_scene.title_label.text.begins_with("Eco final"), "Título: Eco final")
	var guard := 0
	while _main.eco_scene.is_playing() and guard < 40:
		_main.eco_scene.advance()
		await get_tree().process_frame
		guard += 1
	_main._close_modal()
	_check(GameState.eco_seen(GameData.ECO_FINAL) and GameState.has_flag("dia_aurora_final") and GameState.ecos_seen_count() == 8,
		"Eco final visto (fora da contagem dos 8)")
	GameState.mail_new_day()
	_check(_letters().has("o_que_aurora_queria"), "Carta do Tião: O que a Aurora queria")


func _test_zeca() -> void:
	var winter_y2 := GameData.DAYS_PER_SEASON * 4 + GameData.DAYS_PER_SEASON * 3
	_fresh(winter_y2 + GameData.ZECA_SICK_FROM_DAY - 1, 1300)
	GameState.end_day()
	_check(GameState.has_flag("zeca_doente") and GameData.npc_slot("zeca", 700, false)["map"] == "road" and GameData.npc_slot("zeca", 700, false)["cell"] == Vector2i(28, 15),
		"Inverno do Ano 2: o Zeca adoece e fica na porta do rancho")
	GameState._friend("bia")["met_day"] = 1
	GameState._friend("zeca")["met_day"] = 1
	_check(GameState.quest_talk("bia", "posto_saude").is_empty(), "No primeiro dia a Bia ainda não percebeu")
	GameState.day += 1
	var talk := GameState.quest_talk("bia", "posto_saude")
	_check(talk.get("quest", "") == "coracao_pescador" and talk.get("kind", "") == "start", "Dois dias sumido: a Bia pede ajuda")
	GameState.start_quest("coracao_pescador")
	_check(GameState.quest_talk("zeca", "road").get("kind", "") == "remind", "Sem chá e peixe: o Zeca disfarça")
	GameState.add_item("herbal_tea", 1)
	GameState.add_item("lambari", 1)
	_check(GameState.quest_talk("zeca", "road").get("kind", "") == "report", "Com chá e lambari: ele aceita")
	GameState.advance_quest("coracao_pescador")
	_check(GameState.quest_talk("bia", "posto_saude").get("kind", "") == "report", "Chamar a Bia")
	GameState.advance_quest("coracao_pescador")
	_check(GameState.quest_status("coracao_pescador") == "done" and GameState.has_flag("pesca_inverno") and not GameState.has_flag("zeca_doente"),
		"A Bia cuida: o Zeca volta e ensina a pesca de inverno")
	GameState.set_minutes(700)
	_check(GameData.npc_slot("zeca", 700, false)["cell"] != Vector2i(28, 15), "O Zeca volta à rotina")
	GameState.end_day()
	_check(not GameState.has_flag("zeca_doente"), "E não adoece de novo")


func _test_moda() -> void:
	var winter_y2 := GameData.DAYS_PER_SEASON * 4 + GameData.DAYS_PER_SEASON * 3
	_fresh(winter_y2 + 18, 1100)
	while GameData.weekday(GameState.day) != 5:
		GameState.day += 1
	for npc_id: String in ["tonho", "tiao", "zeca", "cida", "joana", "helena"]:
		GameState._friend(npc_id)["met_day"] = 1
	var talk := GameState.quest_talk("tonho", "village")
	_check(talk.get("quest", "") == "moda_do_vale" and talk.get("kind", "") == "start", "Sexta de inverno, 18h, coreto: o Tonho pede os causos")
	GameState.start_quest("moda_do_vale")
	var order := ["tiao", "zeca", "cida", "joana", "helena"]
	var ok := true
	for npc_id: String in order:
		var t := GameState.quest_talk(npc_id, "village")
		ok = ok and t.get("kind", "") == "report"
		GameState.advance_quest("moda_do_vale")
	_check(ok, "Cinco causos: Tião, Zeca, Cida, Joana e Helena")
	GameState.day += 1
	_check(GameState.quest_talk("tonho", "village").is_empty() or GameState.quest_talk("tonho", "village").get("kind", "") != "report", "A estreia é na sexta")
	GameState.day += 6
	_check(GameState.quest_talk("tonho", "village").get("kind", "") == "report", "Na sexta seguinte, no coreto: a estreia")
	GameState.advance_quest("moda_do_vale")
	_check(GameState.has_flag("moda_do_vale") and GameState.vote_signs().has("moda_do_vale"), "A Moda do Vale pesa na votação")


func _test_mascate() -> void:
	var y2 := GameData.DAYS_PER_SEASON * 4
	_fresh(y2 + 1)
	GameState.restore["restored"]["feira"] = 1
	var found := -1
	for d in range(y2 + 1, y2 + GameData.DAYS_PER_SEASON + 1):
		GameState.day = d
		if GameState.mascate_extra_today():
			found = d
			break
	_check(found > 0 and GameData.weekday(found) != GameData.FAIR_WEEKDAY, "Ano 2: um dia extra do Mascate na estação (não é sábado)")
	GameState.day = found
	GameState.clock_enabled = true
	GameState.set_minutes(600)
	_check(GameState.mascate_open() and not GameState.fair_open() and GameState.stall_stock("mascate").size() == GameData.MASCATE_EXTRA_ITEMS, "Barraca aberta, com 1 raridade")
	var entry: Array = GameState.stall_stock("mascate")[0]
	GameState.wallet = 10000
	_check(GameState.fair_buy(String(entry[0])), "Dá para comprar a raridade do dia extra")
	GameState.clock_enabled = false
	_check(MapPlaces._condition_ok("mascate_day"), "A barraca aparece na praça")
	_fresh(found - GameData.DAYS_PER_SEASON * 4)
	_check(not GameState.mascate_extra_today(), "No Ano 1, nada de Mascate fora de época")


func _test_blackout() -> void:
	var winter_y2 := GameData.DAYS_PER_SEASON * 4 + GameData.DAYS_PER_SEASON * 3
	_fresh(winter_y2 + 5, 1100)
	GameState.restore["restored"]["luz"] = 1
	GameState.weather_today = "tempestade"
	GameState.climate_enabled = true
	_check(GameState.blackout_today(), "Apagão")
	var slot := GameData.npc_slot("tonho", 1100, true)
	_check(slot["map"] == "village" and slot["cell"] == Vector2i(22, 26), "No apagão, o Tonho toca no coreto")
	_check(GameData.PASSING_SCENES.has("viola_escuro") and bool(GameData.PASSING_SCENES["viola_escuro"]["blackout"]), "Cena: a viola no escuro")


func _test_save() -> void:
	GameState.new_game()
	GameState.set_flag("votacao_feita")
	GameState.happenings["votacao_vila"] = 9
	GameState.see_eco(GameData.ECO_FINAL)
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.has_flag("votacao_feita") and int(GameState.happenings["votacao_vila"]) == 9
		and GameState.eco_seen(GameData.ECO_FINAL), "Votação e Eco final voltam do save")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
