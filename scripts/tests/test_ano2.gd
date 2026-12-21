# D1: virada para o ano 2 (calendário, aniversários, feira, quadro e cartas continuam), festas com
# variação no ano 2 e brincadeira na barraca, e os moradores que chegam no ano 2 (Rosa e Tonho).
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_ano2
extends Node

const TEST_DIR := "user://test_saves/ano2/"
const YEAR := GameData.DAYS_PER_SEASON * 4

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = TEST_DIR
	_clear_saves()
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0

	_test_rollover()
	_test_year_two_content()
	_test_festivals()
	_test_save()
	await _test_in_game()

	GameState.clock_enabled = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_rollover() -> void:
	GameState.new_game()
	GameState.day = YEAR # inverno, dia 28 do ano 1
	_check(GameState.year() == 1 and GameState.season() == "winter" and not GameData.npc_present("rosa"), "Fim do ano 1: Rosa ainda não mora no vale")
	var report := GameState.end_day()
	_check(GameState.day == YEAR + 1 and GameState.year() == 2 and GameState.season() == "spring" and GameState.day_of_season() == 1, "Virada: primavera, dia 1, ano 2")
	_check(GameState.calendar_text() == "Primavera, dia 1 · ano 2" and String(report.get("season", {}).get("name", "")) == "Primavera", "Calendário e resumo mostram o ano 2")
	_check(GameData.npc_present("rosa") and GameData.npc_present("tonho"), "Rosa e Tonho chegaram")
	_check(not GameState.mail_entry("ano_novo_2").is_empty() and not GameState.mail_entry("chegou_rosa").is_empty() and not GameState.mail_entry("chegou_tonho").is_empty(),
		"Cartas de ano novo e de chegada dos moradores novos")
	_check(GameData.npc_slot("rosa", 600, false)["map"] == "escola" and GameData.npc_slot("rosa", 900, false)["map"] == "village",
		"Rosa já tem rotina: escola de manhã, praça à tarde")
	# Aniversários de todos no ano 2, sem cair em festa.
	var seen := {}
	for d in range(YEAR + 1, YEAR * 2 + 1):
		var npc := GameData.birthday_on(d)
		if npc != "":
			seen[npc] = true
			_check(GameData.festival_on(d) == "", "Ano 2: aniversário de %s não cai em festa" % npc)
	var residents := GameData.present_npcs().filter(func(n: String) -> bool: return not GameData.VISITORS.has(n))
	_check(seen.size() == residents.size(), "No ano 2 os moradores que já chegaram fazem aniversário (%d)" % residents.size())
	_check(GameData.fair_stock(YEAR + 6) != GameData.fair_stock(6) and GameState.board["week"] == GameData.board_week(GameState.day), "Feira e quadro seguem pela semana absoluta")


func _test_year_two_content() -> void:
	GameState.new_game()
	GameState.wallet = 2000
	GameState.buy_animal("cow")
	var pool_year1: Array = GameState._board_pool().map(func(p: Array) -> String: return p[0])
	GameState.day = YEAR + 3
	var pool_year2: Array = GameState._board_pool().map(func(p: Array) -> String: return p[0])
	_check(not pool_year1.has("queijo") and pool_year2.has("queijo") and not pool_year2.has("trufa"), "Quadro do ano 2: pede queijo (tem vaca), mas não trufa (sem porco)")
	var year2_fair := false
	var year1_fair := false
	for week in 12:
		for entry: Array in GameData.fair_stock(6 + week * 7):
			year1_fair = year1_fair or ["diamond", "loom"].has(entry[0])
		for entry: Array in GameData.fair_stock(YEAR + 6 + week * 7):
			year2_fair = year2_fair or ["diamond", "loom", "trufa_negra", "la_fina", "beehive"].has(entry[0])
	_check(year2_fair and not year1_fair, "Raridades exclusivas do ano 2 na feira")


func _festival_day(festival_id: String, year: int) -> int:
	var f: Dictionary = GameData.FESTIVALS[festival_id]
	return (year - 1) * YEAR + GameData.SEASONS.find(String(f["season"])) * GameData.DAYS_PER_SEASON + int(f["day"])


func _test_festivals() -> void:
	_check(GameData.festival("primavera", 1)["name"] == "Festa da Primavera" and GameData.festival("primavera", 2)["name"] == "Quermesse da Primavera", "Primavera: festa no ano 1, quermesse no ano 2")
	_check(GameData.festival("pinhao", 2)["name"] == "Arraiá do Pinhão" and GameData.festival("colheita", 2)["kinds"] == ["DISH"], "Arraiá no inverno; Festa do Milho com concurso de pratos")
	_check(GameData.festival("pinhao", 2)["lines"].has("tiao") and GameData.festival("pinhao", 2)["lines"].has("cida"), "Falas do ano 2 somam com as de sempre")
	var all_games := true
	for festival_id: String in GameData.FESTIVALS:
		for year in [1, 2]:
			all_games = all_games and GameData.FESTIVAL_BOOK.activities.has(GameData.festival(festival_id, year)["activity"])
	_check(all_games, "Toda festa tem brincadeira, nos dois anos")
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.day = _festival_day("primavera", 2)
	GameState.set_minutes(660)
	_check(GameState.festival_now() == "primavera" and not GameState.festival_game_played(), "Quermesse da primavera do ano 2, às 11h")
	var before := GameState.item_count("sprinkler")
	_check(GameState.play_festival_game(3) == "1× Irrigador" and GameState.item_count("sprinkler") == before + 1, "3 acertos na pescaria de prendas: um irrigador")
	_check(GameState.festival_game_played() and GameState.play_festival_game(3) == "", "Uma vez por festa")
	GameState.day = _festival_day("primavera", 3)
	_check(not GameState.festival_game_played(), "No ano seguinte joga de novo")
	GameState.clock_enabled = false


func _test_save() -> void:
	GameState.new_game()
	GameState.festival_games = {"lagoa:2": 1}
	SaveManager.slot = 1
	SaveManager.save_game()
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.festival_games.get("lagoa:2") == 1, "Brincadeiras jogadas voltam do save")
	var old := GameState.to_dict()
	old.erase("festival_games")
	old["schema_version"] = 32
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.festival_games.is_empty(), "Save v32 abre sem brincadeiras")
	var bad := GameState.to_dict()
	bad["schema_version"] = SaveManager.SCHEMA_VERSION
	bad["festival_games"]["carnaval:1"] = 2
	_check(not SaveManager.validate_data(bad), "Festa desconhecida: save inválido")


func _test_in_game() -> void:
	GameState.new_game()
	GameState.clock_enabled = true
	GameState.day = YEAR + 3
	GameState.set_minutes(600)
	await _go("road", "saida_vila")
	await _go("village", "saida_estrada")
	_check(_main.current_map.get_node_or_null("Interactables/Escola") != null and GameData.npc_slot("rosa", 600, false)["map"] == "escola",
		"Ano 2, 10h: a escola está na vila e a professora Rosa dá aula")
	_check(_main.current_map.get_interactable(Vector2i(29, 17)) == null, "Sem festa: sem barraca de brincadeira")
	GameState.day = _festival_day("pinhao", 2)
	GameState.set_minutes(660)
	await _go("road", "saida_vila")
	await _go("village", "saida_estrada")
	var stall: Interactable = _main.current_map.get_interactable(Vector2i(29, 17))
	_check(stall != null and stall.kind == Interactable.Kind.FESTIVAL_GAME, "Dia do arraiá: a barraca da festa está montada")
	_check(_main.current_map.find_npc("tonho") != null, "Tonho na festa")
	_main._use_interactable(stall)
	await get_tree().process_frame
	var screen: FestivalGameScreen = _main.festival_game
	_check(screen.is_open() and screen.title_label.text == "Jogo de argolas", "Usar abre o jogo de argolas")
	for i in 3:
		screen.marker = 0.5 if i < 2 else 0.0
		screen.throw_button.pressed.emit()
	_check(screen.finished and screen.hits == 2 and screen.status_label.text.contains("3× Muda de morango-de-inverno") and GameState.item_count("winter_strawberry_seed") == 3, "2 acertos: 3 mudas de morango-de-inverno (semente rara)")
	screen.close()
	_check(not get_tree().paused, "Fechar volta à festa")
	_main._use_interactable(stall)
	_check(not screen.is_open() and _main.hud.message_label.text.contains("já jogou"), "Não joga duas vezes na mesma festa")
	GameState.clock_enabled = false


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
