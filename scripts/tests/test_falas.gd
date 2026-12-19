# Falas por contexto (Pacote Falas, 14/12): 60 falas por morador do Ano 1 (40 para Rosa e Tonho), com
# condições de estação, clima, hora, lugar, corações e o que o jogador fez; sem repetir até esgotar; a 2ª
# conversa do dia é despedida; falas que revelam gosto alimentam o Diário; save v37.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_falas
extends Node

const TEST_DIR := "user://test_saves/falas/"
const YEAR1 := ["tiao", "lina", "cida", "helena", "zeca", "joana", "juca"]
const YEAR2 := ["rosa", "tonho"]
const KEYS := ["s", "w", "t", "m", "h", "hx", "wd", "vespera", "need", "taste"]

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
	GameState.clock_enabled = false

	_test_data()
	_test_coverage()
	_test_conditions()
	_test_no_repeat()
	_test_tastes()
	await _test_talk()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _fresh(day: int) -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.day = day
	GameState.weather_today = "sol"
	GameState.minutes = 10 * 60


func _test_data() -> void:
	for npc_id: String in YEAR1 + YEAR2:
		var lines := Falas.lines_of(npc_id)
		var goal := 60 if YEAR1.has(npc_id) else 40
		_check(lines.size() >= goal, "%s: %d falas (meta %d)" % [npc_id, lines.size(), goal])
		_check(Falas.farewells_of(npc_id).size() >= 4, "%s: despedidas para a 2ª conversa" % npc_id)
		var problems: Array = []
		var seen := {}
		for entry: Array in lines:
			var text := String(entry[0])
			var cond: Dictionary = entry[1]
			if seen.has(text):
				problems.append("repetida: " + text.left(30))
			seen[text] = true
			# 2 a 4 frases: nada de fala de uma linha só.
			var sentences := 0
			for i in text.length():
				if ".!?".contains(text[i]) and (i == text.length() - 1 or text[i + 1] in [" ", "\""]):
					sentences += 1
			if sentences < 2 or text.length() < 70:
				problems.append("curta: " + text.left(30))
			for key: String in cond:
				if not KEYS.has(key):
					problems.append("condição %s" % key)
			if cond.has("s") and not GameData.SEASONS.has(cond["s"]):
				problems.append("estação %s" % cond["s"])
			if cond.has("w") and not ["sol", "chuva", "neve"].has(cond["w"]):
				problems.append("clima %s" % cond["w"])
			if cond.has("t") and not ["manha", "tarde", "noite"].has(cond["t"]):
				problems.append("hora %s" % cond["t"])
			if cond.has("m") and not GameData.MAPS.has(cond["m"]):
				problems.append("mapa %s" % cond["m"])
			for need: String in cond.get("need", []):
				if not _need_valid(need):
					problems.append("need %s" % need)
			if cond.has("taste") and not _taste_valid(npc_id, cond["taste"]):
				problems.append("gosto %s" % [cond["taste"]])
		_check(problems.is_empty(), "%s: falas e condições válidas %s" % [npc_id, problems])


func _need_valid(need: String) -> bool:
	var parts := need.split(":")
	match parts[0]:
		"married", "single", "animais", "golem":
			return parts.size() == 1
		"year", "mina":
			return parts.size() == 2 and parts[1].is_valid_int()
		"restored":
			return GameData.RESTORE_PROJECTS.has(parts[1]) or parts[1] == GameData.RESTORE_FINAL
		"quest":
			return QuestBook.QUESTS.has(parts[1])
		"eco":
			return GameData.ECOS.has(parts[1])
		"present":
			return GameData.get_npc(parts[1]) != null
		"flag":
			return parts.size() == 2
	return false


## O gosto revelado na fala tem de bater com a ficha do morador.
func _taste_valid(npc_id: String, taste: Array) -> bool:
	var npc := GameData.get_npc(npc_id)
	var item := String(taste[0])
	match String(taste[1]):
		"love":
			return npc.loves.has(item)
		"like":
			return npc.likes.has(item)
		"dislike":
			return npc.dislikes.has(item)
		"allergy":
			return npc.allergies.has(item)
	return false


func _test_coverage() -> void:
	for npc_id: String in YEAR1:
		var lines := Falas.lines_of(npc_id)
		var per_season := {}
		var bands := [0, 0, 0, 0]
		var deeds := 0
		for entry: Array in lines:
			var cond: Dictionary = entry[1]
			if cond.has("s"):
				per_season[cond["s"]] = int(per_season.get(cond["s"], 0)) + 1
			if cond.has("need") and not cond.has("s"):
				deeds += 1
			if cond.has("hx") and int(cond["hx"]) <= 2:
				bands[0] += 1
			elif cond.has("h") and cond.has("hx") and int(cond["h"]) >= 3 and int(cond["hx"]) <= 5:
				bands[1] += 1
			elif cond.has("h") and cond.has("hx") and int(cond["h"]) >= 6 and int(cond["hx"]) <= 8:
				bands[2] += 1
			elif cond.has("h") and int(cond["h"]) >= 9 and not cond.has("hx"):
				bands[3] += 1
		_check(GameData.SEASONS.all(func(s: String) -> bool: return int(per_season.get(s, 0)) >= 4),
			"%s: 4 falas ou mais por estação %s" % [npc_id, per_season])
		_check(bands.all(func(n: int) -> bool: return n >= 3), "%s: 3 falas em cada faixa de coração %s" % [npc_id, bands])
		_check(deeds >= 8, "%s: %d falas sobre o que o jogador fez" % [npc_id, deeds])
	# Em qualquer estação, clima, hora e lugar, o morador do Ano 1 sempre tem o que dizer.
	var empty: Array = []
	_fresh(5)
	for npc_id: String in YEAR1:
		for season_index in 4:
			for weather: String in ["sol", "chuva"]:
				for minutes: int in [8 * 60, 14 * 60, 20 * 60]:
					for map_id: String in ["village", "farm", "road", "shop"]:
						GameState.day = 1 + season_index * 28 + 5
						GameState.weather_today = "neve" if weather == "chuva" and season_index == 3 else weather
						GameState.minutes = minutes
						var valid := Falas.lines_of(npc_id).filter(func(e: Array) -> bool: return Falas.matches(npc_id, e[1], map_id))
						if valid.size() < 5:
							empty.append("%s %d %s %d %s" % [npc_id, season_index, weather, minutes, map_id])
	_check(empty.is_empty(), "Sempre 5 falas ou mais valendo, em qualquer hora e lugar %s" % [empty.slice(0, 4)])


func _test_conditions() -> void:
	_fresh(5)
	_check(Falas.matches("tiao", {"s": "spring"}, "village") and not Falas.matches("tiao", {"s": "winter"}, "village"), "Estação")
	_check(Falas.matches("tiao", {"w": "sol"}, "village") and not Falas.matches("tiao", {"w": "chuva"}, "village"), "Sol")
	GameState.climate_enabled = true
	GameState.weather_today = "chuva"
	_check(Falas.matches("tiao", {"w": "chuva"}, "village") and not Falas.matches("tiao", {"w": "sol"}, "village"), "Chuva")
	GameState.minutes = 19 * 60
	_check(Falas.matches("tiao", {"t": "noite"}, "village") and not Falas.matches("tiao", {"t": "manha"}, "village"), "Hora")
	_check(Falas.matches("tiao", {"m": "farm"}, "farm") and not Falas.matches("tiao", {"m": "farm"}, "village"), "Lugar")
	_check(Falas.matches("tiao", {"hx": 2}, "village") and not Falas.matches("tiao", {"h": 3}, "village"), "Corações: começo")
	GameState.add_friendship("tiao", 6 * GameData.POINTS_PER_HEART)
	_check(Falas.matches("tiao", {"h": 6, "hx": 8}, "village") and not Falas.matches("tiao", {"hx": 2}, "village"), "Corações: 6")
	_check(not Falas.matches("tiao", {"need": ["restored:chafariz"]}, "village"), "Projeto não restaurado")
	_check(not Falas.matches("tiao", {"need": ["quest:borboletas"]}, "village"), "História não concluída")
	_check(not Falas.matches("tiao", {"need": ["married"]}, "village") and Falas.matches("tiao", {"need": ["single"]}, "village"), "Casamento")
	_check(not Falas.matches("tiao", {"need": ["present:rosa"]}, "village"), "A Rosa só chega no Ano 2")
	GameState.day = 11
	_check(Falas.matches("tiao", {"vespera": true}, "village"), "Véspera da Festa da Primavera (dia 11)")
	GameState.day = 13
	_check(not Falas.matches("tiao", {"vespera": true}, "village"), "Dia 13 não é véspera")
	GameState.player_name = "Bia"
	var expected: Array[String] = ["Oi, Bia.", "Tudo bem na %s?" % GameState.farm_name]
	_check(Falas.pages("Oi, {player}. | Tudo bem na {farm}?") == expected, "Nome do jogador e páginas")
	_check(Falas.weight({"s": "spring", "w": "sol"}) > Falas.weight({}) and Falas.weight({"need": ["married"]}) > Falas.weight({"s": "spring"}),
		"Fala específica pesa mais no sorteio")


func _test_no_repeat() -> void:
	_fresh(5)
	var said := {}
	var repeated := false
	var valid := Falas.lines_of("cida").filter(func(e: Array) -> bool: return Falas.matches("cida", e[1], "shop")).size()
	for i in valid:
		GameState.falas["day"].erase("cida")
		var fala := GameState.fala_for("cida", "shop")
		var text := " | ".join(PackedStringArray(fala["pages"]))
		if said.has(text):
			repeated = true
		said[text] = true
	_check(not repeated and said.size() == valid, "Não repete até esgotar as %d falas que valem" % valid)
	GameState.falas["day"].erase("cida")
	var again := GameState.fala_for("cida", "shop")
	_check(again.get("kind") == "fala", "Esgotou: o grupo volta a valer")
	var bye := GameState.fala_for("cida", "shop")
	var filled := Falas.farewells_of("cida").map(func(t: String) -> String: return Falas.fill(t))
	_check(bye.get("kind") == "despedida" and filled.has(" | ".join(PackedStringArray(bye["pages"]))),
		"2ª conversa do dia é despedida")
	GameState.day += 1
	_check(GameState.fala_for("cida", "shop").get("kind") == "fala", "No dia seguinte volta a fala")


func _test_tastes() -> void:
	# Uma fala que revela o gosto ensina o Diário (a sopa de nabo do Tião, no inverno).
	_fresh(3 * 28 + 5)
	var taste_lines := Falas.lines_of("tiao").filter(func(e: Array) -> bool: return e[1].has("taste"))
	_check(taste_lines.size() >= 3, "O Tião revela %d gostos nas falas" % taste_lines.size())
	var learned := false
	for i in 40:
		GameState.falas["day"].erase("tiao")
		GameState.fala_for("tiao", "village")
		if GameState.known_tastes("tiao").get("sopa_de_nabo", "") == "love":
			learned = true
			break
	_check(learned, "Ouvir a fala da sopa de nabo põe \"Ama\" na ficha do Tião")
	var total := 0
	for npc_id: String in YEAR1 + YEAR2:
		total += Falas.lines_of(npc_id).filter(func(e: Array) -> bool: return e[1].has("taste")).size()
	_check(total >= 25, "%d falas revelam gostos" % total)


func _test_talk() -> void:
	_fresh(5)
	GameState.clock_enabled = true
	GameState.set_minutes(9 * 60)
	await _main.change_map("village", "saida_estrada", false, true)
	await get_tree().create_timer(0.3).timeout
	var cida: Npc = _main.current_map.find_npc("cida")
	if cida == null:
		cida = _main.current_map.find_npc("tiao")
	_check(cida != null, "Morador na vila para conversar")
	if cida == null:
		return
	var npc_id := cida.npc_id
	var recipe := GameState.pending_friend_recipe(npc_id)
	if recipe != "":
		GameState.learn_recipe(recipe)
	_main.talk_to(cida)
	await get_tree().process_frame
	_check(_text() == cida.definition.greeting, "1ª conversa: a saudação")
	await _finish_dialogue()
	GameState.day += 1
	GameState.weather_today = "sol"
	# Pedido do morador vem antes da fala do dia; o teste já considera pedido feito.
	var request_id := GameState.open_request(npc_id)
	if request_id != "":
		GameState.mark_request_asked(request_id)
	_main.talk_to(cida)
	await get_tree().process_frame
	var text := _text()
	var known := Falas.lines_of(npc_id).any(func(e: Array) -> bool: return Falas.fill(String(e[0])).replace(" | ", " ") == text)
	_check(known and GameState.falas_heard_count(npc_id) == 1, "Dia seguinte: fala de contexto (%s...)" % text.left(40))
	_check(_main.dialogue._lines.size() >= 1, "Páginas no balão: %d" % _main.dialogue._lines.size())
	await _finish_dialogue()
	_main.talk_to(cida)
	await get_tree().process_frame
	var byes := Falas.farewells_of(npc_id).map(func(t: String) -> String: return Falas.fill(t))
	_check(byes.has(_text()), "Mesma visita, de novo: despedida curta")
	await _finish_dialogue()
	GameState.clock_enabled = false


func _text() -> String:
	return " ".join(PackedStringArray(_main.dialogue._lines))


func _finish_dialogue() -> void:
	var guard := 0
	while _main.dialogue.is_open() and guard < 20:
		_main.dialogue.advance()
		await get_tree().process_frame
		guard += 1


func _test_save() -> void:
	_fresh(5)
	GameState.fala_for("tiao", "village")
	var heard: Array = GameState.falas["heard"]["tiao"].duplicate()
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com as falas ouvidas")
	GameState.new_game()
	_check(GameState.falas_heard_count("tiao") == 0, "Jogo novo limpa as falas ouvidas")
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.falas["heard"]["tiao"] == heard
		and int(GameState.falas["day"]["tiao"]) == 5, "Carrega falas ouvidas e o dia")
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	_check(int(data["schema_version"]) == SaveManager.SCHEMA_VERSION, "Save na versão atual")
	data["schema_version"] = 36
	data.erase("falas")
	file = FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.falas_heard_count("tiao") == 0, "Save v36 abre sem falas ouvidas")
	var bad := data.duplicate(true)
	bad["schema_version"] = 37
	bad["falas"] = {"heard": {"ninguem": [1]}, "day": {}}
	_check(not SaveManager.validate_data(bad), "Morador inexistente é recusado")
	bad["falas"] = {"heard": {"tiao": ["texto"]}, "day": {}}
	_check(not SaveManager.validate_data(bad), "Fala ouvida que não é número é recusada")


func _check(ok: bool, what: String) -> void:
	if ok:
		print("  ok  ", what)
	else:
		_failures += 1
		print("  FALHA  ", what)
