# Pendências menores (21/12): os lendários Dourado-Rei (Marina) e Carpa de Pedra (Joana), o sino da
# escola, a fumaça das chaminés pela estação, o Juca na fazenda (casamento com a Joana) e a alergia do
# Rafa a gato.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_pendencias
extends Node

var _failures := 0
var _main: Node


func run() -> int:
	SaveManager.save_dir = "user://test_saves/pendencias/"
	GameState.boot_request = "new"
	_main = (load("res://scenes/main.tscn") as PackedScene).instantiate()
	_main.show_intro = false
	add_child(_main)
	await get_tree().process_frame
	_main.screen_fade.fade_time = 0.0
	GameState.clock_enabled = false

	_test_legends()
	await _test_bell()
	await _test_smoke()
	await _test_juca()
	await _test_rafa()
	await _test_codex_guests()
	await _test_rosa_bikini()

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


func _rolls(map_id: String, fish_id: String, n: int = 60) -> int:
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var count := 0
	for i in n:
		if GameState.roll_fish(rng, "", map_id) == fish_id:
			count += 1
	return count


func _activate(quest_id: String) -> void:
	GameState.quests[quest_id] = {"step": 0, "started": GameState.day, "done": 0, "base": 0, "events": []}


func _test_legends() -> void:
	for fish_id: String in ["dourado_rei", "carpa_de_pedra"]:
		_check(GameData.FISH.has(fish_id) and int(GameData.FISH[fish_id]["weight"]) == 0 and GameData.get_item(fish_id) != null
			and GameData.get_item(fish_id).icon != null, "%s: lendário com ícone, fora do sorteio comum" % fish_id)
		_check(QuestBook.QUESTS.has(fish_id) and QuestBook.ORDER.has(fish_id), "%s: história no Jornal" % fish_id)
	# Dourado-Rei: verão, riacho, manhã cedo (ou na cheia).
	_fresh(GameData.DAYS_PER_SEASON + 10, 420)
	_check(_rolls("road", "dourado_rei") == 0, "Sem a história da Marina, o Dourado-Rei não morde")
	_activate("dourado_rei")
	_check(_rolls("road", "dourado_rei") > 10, "Com a história, de manhã cedo no riacho: ele morde")
	_check(_rolls("farm", "dourado_rei") == 0, "Na lagoa da fazenda, não")
	GameState.set_minutes(720)
	_check(_rolls("road", "dourado_rei") == 0, "Ao meio-dia, sem cheia, não")
	GameState.set_flag("cheia_riacho")
	_check(_rolls("road", "dourado_rei") > 10, "Na cheia, a qualquer hora")
	GameState.record("caught", "dourado_rei")
	_check(QuestBook.goal_progress("dourado_rei", QuestBook.QUESTS["dourado_rei"]["steps"][0]["goal"])["done"], "Pescado: falta mostrar à Marina")
	_check(_rolls("road", "dourado_rei") == 0, "Depois de pescado, não morde mais")
	# Carpa de Pedra: inverno, Poço da Pedreira, 12h às 14h.
	_fresh(GameData.DAYS_PER_SEASON * 3 + 5, 750)
	_activate("carpa_de_pedra")
	_check(_rolls("quarry", "carpa_de_pedra") > 10, "Inverno, meio-dia, no poço: a Carpa de Pedra morde")
	GameState.set_minutes(900)
	_check(_rolls("quarry", "carpa_de_pedra") == 0, "Fora da hora do almoço, não")
	_fresh(GameData.DAYS_PER_SEASON * 2 + 5, 750)
	_activate("carpa_de_pedra")
	_check(_rolls("quarry", "carpa_de_pedra") == 0, "Fora do inverno, não")
	_check(not GameData.fish_weights("winter", 750, false, "poco", false).has("carpa_de_pedra"), "Nunca no sorteio comum")


func _test_bell() -> void:
	_fresh(150, 470)
	_check(BuildingFx.bell_due(480) == 480 and BuildingFx.bell_due(600) == 600 and BuildingFx.bell_due(845) == 840, "O sino toca na entrada, no recreio e na saída")
	_check(BuildingFx.bell_due(700) == -1, "Fora desses horários, parado")
	_fresh(20, 480)
	_check(BuildingFx.bell_due(480) == -1, "Sem a Rosa no vale, não toca")
	_fresh(150, 470)
	await _main.change_map("village", "", false, true)
	await _wait(4)
	var fx := _main.current_map.get_node_or_null("BuildingFx") as BuildingFx
	_check(fx != null and not fx.bell_ringing(), "7h50: o sino parado")
	GameState.set_minutes(480)
	await _wait(4)
	_check(fx != null and fx.bell_ringing(), "8h: o sino toca")
	await get_tree().create_timer(3.0).timeout
	_check(fx != null and not fx.bell_ringing(), "Um ciclo e para")


func _test_smoke() -> void:
	_check(BuildingFx.chimney_active("winter", 780, false), "Inverno: fumaça o dia todo")
	_check(not BuildingFx.chimney_active("summer", 780, false) and BuildingFx.chimney_active("summer", 1140, false), "Verão: só na janta")
	_check(BuildingFx.chimney_active("summer", 420, true), "Verão com chuva: também no café da manhã")
	_check(BuildingFx.chimney_active("spring", 420, false) and not BuildingFx.chimney_active("spring", 780, false), "Primavera: café e janta")
	for spec: Array in [[GameData.DAYS_PER_SEASON + 10, 780, false], [GameData.DAYS_PER_SEASON * 3 + 10, 780, true]]:
		_fresh(int(spec[0]), int(spec[1]))
		await _main.change_map("village", "", false, true)
		await _wait(4)
		var visible := 0
		var total := 0
		for node in _main.current_map.find_children("fumaca_chamine_anim_2x", "Sprite2D", true, false):
			total += 1
			if (node as Sprite2D).visible:
				visible += 1
		_check(total > 0 and (visible == total) == bool(spec[2]) and (visible == 0) == not bool(spec[2]),
			"%s, 13h: chaminés %s (%d de %d)" % [GameState.season(), "acesas" if spec[2] else "apagadas", visible, total])
	# A forja da Joana não para.
	var forge: Array = _main.current_map.find_children("fumaca_ferraria_anim_2x", "Sprite2D", true, false)
	_check(not forge.is_empty() and (forge[0] as Sprite2D).visible, "A fumaça da forja continua")


func _test_juca() -> void:
	_fresh(150, 400)
	GameState.spouse = "joana"
	var slot := GameData.npc_slot("juca", 400, false)
	_check(slot["map"] == "house" and slot["cell"] == Vector2i(5, 4), "Casou com a Joana: o Juca dorme na casa da fazenda")
	_check(GameData.npc_slot("juca", 600, false)["map"] == "farm", "De manhã, com os bichos")
	_check(GameData.npc_slot("juca", 780, false)["map"] == "village", "Depois do almoço, na praça como sempre")
	GameState._stories_new_day()
	_check(GameState.has_flag("juca_na_fazenda") and GameState.happenings_text().contains("quarto das crianças"), "Aviso da mudança, uma vez")
	_check(Falas.lines_of("juca").any(func(e: Array) -> bool: return (e[1].get("need", []) as Array).has("flag:juca_na_fazenda")), "Falas novas do Juca na fazenda")
	await _main.change_map("house", "", false, true)
	await _wait()
	var house: GameMap = _main.current_map
	for cell: Vector2i in [Vector2i(5, 4), Vector2i(3, 4), Vector2i(6, 4)]:
		_check(not house.is_blocked(cell), "Casa: lugar livre %s" % cell)
	await _main.change_map("farm", "", false, true)
	await _wait()
	_check(not _main.current_map.is_blocked(Vector2i(16, 10)) and not _main.current_map.is_blocked(Vector2i(17, 10)), "Fazenda: lugares do Juca e do Rafa livres")
	GameState.spouse = ""
	_check(GameData.npc_slot("juca", 400, false)["map"] == "", "Sem casamento, nada muda")


func _test_rafa() -> void:
	var sunday := 150 + (7 - GameData.weekday(150)) % 7
	_fresh(sunday, 650)
	GameState.adopt_pet("cat", "Mingau")
	var slot := GameData.npc_slot("rafa", 650, false)
	_check(slot["map"] == "farm", "Domingo de manhã: o Rafa fotografa a fazenda")
	GameState.clock_enabled = true
	await _main.change_map("farm", "", false, true)
	await _wait(6)
	GameState.clock_enabled = false
	var map: GameMap = _main.current_map
	var pet := map.get_node_or_null("Pet") as PetLayer
	_check(map.find_npc("rafa") != null and pet != null and pet.cell != Vector2i(-1, -1), "O Rafa e o gato na fazenda")
	_main.passing.stop()
	GameState.scenes_seen.erase("rafa_gato") # (pode já ter tocado sozinha ao abrir o mapa)
	if pet != null:
		pet.cell = Vector2i(17, 7) # (o gato anda pelo quintal; aqui, bem perto)
	_check(_main.passing.scene_ok("rafa_gato", map), "Gato perto: o Rafa espirra")
	_main.passing.play("rafa_gato")
	await _wait()
	_check(_main.hud.message_label.text.contains("Atchim") if "message_label" in _main.hud else true, "A fala do espirro aparece")
	_main.passing.stop()
	_check(not _main.passing.scene_ok("rafa_gato", map), "Uma vez por estação")
	GameState.scenes_seen.erase("rafa_gato")
	GameState.pet["kind"] = "dog"
	_check(not _main.passing.scene_ok("rafa_gato", map), "Com cachorro, nada de espirro")


func _close_dialogue() -> void:
	var guard := 0
	while _main.dialogue.is_open() and guard < 40:
		_main.dialogue.advance()
		guard += 1
		await get_tree().process_frame


func _test_codex_guests() -> void:
	_check(GameData.get_item("cha_do_luar").icon.resource_path == "res://assets/items/cha_do_luar.png", "Chá do Luar com o ícone próprio")
	# Os pais da Lina na Festa da Colheita, depois da carta.
	var harvest := -1
	for d in range(1, 113):
		if GameData.festival_on(d) == "colheita":
			harvest = d
			break
	_fresh(harvest, 660)
	_check(GameData.npc_slot("pai_lina", 660, false)["map"] == "", "Sem a carta, os pais não vêm")
	GameState.set_flag("lina_carta")
	var slot := GameData.npc_slot("mae_lina", 660, false)
	_check(slot["map"] == "village" and slot["cell"] == GameData.LINA_PARENTS_SPOTS["mae_lina"], "Com a carta: a mãe ao lado do Tião")
	_check(not GameData.present_npcs().has("pai_lina") and GameState.population() == GameState.population(["pai_lina", "mae_lina"]), "Visita não conta como moradora")
	GameState.clock_enabled = true
	await _main.change_map("village", "", false, true)
	await _wait(6)
	var map: GameMap = _main.current_map
	var lina: Npc = map.find_npc("lina")
	var dad: Npc = map.find_npc("pai_lina")
	GameState.clock_enabled = false
	_check(dad != null and map.find_npc("mae_lina") != null, "Os dois na praça da festa")
	for id: String in GameData.LINA_PARENTS_SPOTS:
		_check(not map.is_blocked(GameData.LINA_PARENTS_SPOTS[id]), "Lugar livre: %s" % id)
	if lina != null and dad != null:
		_main.talk_to(lina)
		await _wait()
		_check(_main.dialogue.is_open() and dad.get_node_or_null("Aceno") == null, "Primeira fala: ainda parados")
		_main.dialogue.advance()
		_main.dialogue.advance()
		await _wait()
		_check(dad.get_node_or_null("Aceno") != null and not dad.sprite.visible, "Segunda fala: os dois acenam")
		await _close_dialogue()
		await _wait(4)
		_check(dad.sprite.visible and (dad.get_node_or_null("Aceno") == null or dad.get_node("Aceno").is_queued_for_deletion()), "No fim, voltam ao normal")
		_check(GameState.has_flag("lina_pais") and not _main.dialogue.line_shown.is_connected(_main._lina_parents_line), "Cena feita, sem sobra")
	# A turma da Rosa na aula de campo.
	var wednesday := 150 + (3 - GameData.weekday(150) + 7) % 7
	_fresh(wednesday, 600)
	GameState.quests["aula_campo"] = {"step": 0, "started": wednesday, "done": 0, "base": 0, "events": []}
	_check(GameData.rosa_class_on_farm(600) and not GameData.rosa_class_on_farm(700), "A aula na fazenda: quarta, das 9h às 11h")
	await _main.change_map("farm", "", false, true)
	await _wait(3)
	var class_node: Node = _main.current_map.get_node_or_null("TurmaRosa")
	_check(class_node != null and class_node.get_child_count() == 4, "As quatro crianças em volta da Rosa")
	var cells: Array = _main.rosa_class_cells()
	var free := cells.size() == 4
	for cell: Vector2i in cells:
		free = free and not _main.current_map.is_blocked(cell) and not GameState.is_tilled("farm", cell) and (cell - Vector2i(13, 14)).length() <= 4.0
	_check(free, "Em células livres, perto dela, sem cultivo")
	GameState.set_minutes(700)
	_main._on_time_changed(700)
	await _wait(3)
	_check(_main.current_map.get_node_or_null("TurmaRosa") == null or _main.current_map.get_node("TurmaRosa").is_queued_for_deletion(), "Às 11h a turma vai embora")


func _test_rosa_bikini() -> void:
	_fresh(150, 1140) # (o sorteio usa a semente do jogo: procura o sábado dentro deste mesmo jogo)
	var saturday := -1
	for d in range(146, 400):
		GameState.day = d
		if GameData.weekday(d) == GameData.ROSA_BIKINI_WEEKDAY and GameData.festival_on(d) == "" and GameData.rosa_bikini(1140):
			saturday = d
			break
	_check(saturday > 0, "Há sábados com a Rosa provando o biquíni")
	GameState.day = saturday
	_check(not GameData.rosa_bikini(900) and not GameData.rosa_bikini(1300), "Só das 18h às 21h")
	GameState.day = saturday + 1
	_check(not GameData.rosa_bikini(1140), "No domingo, não")
	GameState.day = saturday
	await _main.change_map("village", "", false, true)
	await _wait()
	await _main.change_map("casa_rosa", "porta", true, true)
	await _wait(3)
	_check(_main.dialogue.is_open(), "Entrou: a Rosa grita")
	await _close_dialogue()
	await _wait(10)
	for i in 30:
		if String(_main.current_map.map_id) == "village":
			break
		await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "village" and GameState.has_flag("rosa_biquini"), "E põe o jogador para fora")
	# Fora do sábado à noite, a casa normal.
	GameState.set_minutes(900)
	await _main.change_map("casa_rosa", "porta", true, true)
	await _wait(3)
	_check(not _main.dialogue.is_open() and _main.current_map.get_node_or_null("RosaBiquini") == null, "À tarde, casa vazia como sempre")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok  ", label)
	else:
		_failures += 1
		print("  FALHA  ", label)
