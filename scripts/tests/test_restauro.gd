# Testes headless de "Restaurar o vale": livro de coleções do coreto, lugares restaurados (chafariz,
# feira, postes, coreto), feira de sábado e save v26.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_restauro
extends Node

const TEST_DIR := "user://test_saves/restauro/"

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

	_test_data()
	_test_donate()
	_test_projects()
	_test_fair()
	await _test_village()
	_test_save()

	GameState.new_game()
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_data() -> void:
	var keys := {}
	var ok := true
	for collection_id: String in GameData.restore_collections():
		var spec := GameData.restore_collection(collection_id)
		for key: String in spec["items"]:
			ok = ok and not keys.has(key) and (key == GameData.RESTORE_ANY_GOLD or GameData.get_item(key) != null)
			keys[key] = true
		ok = ok and (String(spec["reward"][0]) == "coins" or GameData.get_item(spec["reward"][0]) != null)
	_check(ok and GameData.restore_collections().size() == 9, "9 coleções, itens que existem, sem repetir e com presente válido")
	_check(GameData.restore_project_of("rio") == "chafariz" and GameData.restore_project_of("ouro") == "feira" and GameData.restore_project_of("nada") == "",
		"Cada coleção sabe o seu lugar")
	_check(GameData.restore_accepts("@ouro", "pumpkin@ouro") and not GameData.restore_accepts("@ouro", "pumpkin@prata")
		and not GameData.restore_accepts("@ouro", "queijo@ouro") and GameData.restore_accepts("turnip", "turnip@prata"), "Chave de ouro: só colheita de ouro")
	var stock := GameData.fair_stock(8)
	_check(stock.size() == GameData.FAIR_PER_WEEK and stock == GameData.fair_stock(10) and GameData.fair_stock(15) != stock,
		"Feira: %d raridades fixas na semana, outras na seguinte" % GameData.FAIR_PER_WEEK)


func _test_donate() -> void:
	GameState.new_game()
	_check(GameState.restore_donate("coleta_quente", "blackberry")["given"] == 0, "Sem o item, não doa nada")
	GameState.add_item("blackberry", 2)
	var r := GameState.restore_donate("coleta_quente", "blackberry")
	_check(r["given"] == 1 and GameState.item_count("blackberry") == 1 and GameState.restore_given("coleta_quente", "blackberry") == 1,
		"Doa só o que falta (1 de 2 amoras)")
	_check(GameState.restore_donate("coleta_quente", "blackberry")["given"] == 0 and GameState.restore_donate("coleta_quente", "turnip")["given"] == 0,
		"Chave já doada ou de outra coleção: nada")
	for item_id in ["dandelion", "pitanga", "guava"]:
		GameState.add_item(item_id, 1)
	var fert := GameState.item_count("fertilizer")
	GameState.restore_donate("coleta_quente", "dandelion")
	GameState.restore_donate("coleta_quente", "pitanga")
	r = GameState.restore_donate("coleta_quente", "guava")
	_check(r["collection_done"] and not r["project_done"] and GameState.restore_collection_done("coleta_quente")
		and GameState.item_count("fertilizer") == fert + 10, "Coleção completa dá o presente (10 adubos)")
	# Colheitas de ouro de qualquer tipo; a normal não serve.
	GameState.add_item("turnip", 3)
	GameState.add_item("pumpkin@ouro", 3)
	GameState.add_item("turnip@ouro", 4)
	r = GameState.restore_donate("ouro", "@ouro")
	_check(r["given"] == 5 and GameState.item_count("turnip") == 3 and GameState.count_any("pumpkin") + GameState.item_count("turnip@ouro") == 2,
		"Cesta de ouro: 5 colheitas de ouro, sem tocar no nabo normal")
	_check(GameState.restore_collection_done("ouro") and GameState.item_count("sprinkler") >= 2, "Cesta de ouro dá 2 irrigadores")


func _complete(project_id: String) -> void:
	for collection_id: String in GameData.RESTORE_PROJECTS[project_id]["collections"]:
		var spec: Dictionary = GameData.RESTORE_PROJECTS[project_id]["collections"][collection_id]
		for key: String in spec["items"]:
			GameState.add_item("pumpkin@ouro" if key == GameData.RESTORE_ANY_GOLD else key, int(spec["items"][key]))
			GameState.restore_donate(collection_id, key)


func _test_projects() -> void:
	GameState.new_game()
	GameState.upgrades["backpack"] = 4
	_complete("chafariz")
	_check(GameState.restore_pending("chafariz") and not GameState.is_restored("chafariz") and GameState.restore_project_progress("chafariz") == 3,
		"Chafariz completo: fica pronto amanhã")
	var report := GameState.end_day()
	_check(GameState.is_restored("chafariz") and (report.get("restored", []) as Array) == ["chafariz"] and not GameState.restore_pending("chafariz"),
		"Na manhã seguinte o chafariz está restaurado (e o resumo avisa)")
	# Mais coleta: +1 por dia em cada mapa.
	var cells: Array[Vector2i] = []
	for x in 30:
		cells.append(Vector2i(x, 40))
	GameState.forage["road"] = {"day": GameState.day - 1, "items": {}}
	GameState.refresh_forage("road", cells)
	_check(GameState.forage["road"]["items"].size() == GameData.FORAGE_PER_DAY + 1, "Chafariz restaurado: nasce %d de coleta por dia" % (GameData.FORAGE_PER_DAY + 1))
	_complete("feira")
	_complete("luz")
	var wallet := GameState.wallet
	report = GameState.end_day()
	_check(GameState.is_restored("feira") and GameState.is_restored("luz") and GameState.is_restored("coreto")
		and (report["restored"] as Array) == ["feira", "luz", "coreto"], "Os três prontos: o coreto é reformado na mesma manhã")
	_check(GameState.wallet >= wallet + GameData.RESTORE_FINAL_REWARD and GameState.has_achievement("vale_restaurado"),
		"Coreto: %d moedas e a conquista Vale restaurado" % GameData.RESTORE_FINAL_REWARD)
	var next := GameState.end_day()
	_check(not next.has("restored"), "Nada mais a restaurar nas manhãs seguintes")


func _saturday() -> int:
	var d := GameState.day
	while GameData.weekday(d) != GameData.FAIR_WEEKDAY or GameData.festival_on(d) != "":
		d += 1
	return d


func _test_fair() -> void:
	GameState.new_game()
	GameState.day = _saturday()
	GameState.minutes = 600
	_check(not GameState.fair_open(), "Sem a feira restaurada, não abre")
	GameState.restore["restored"]["feira"] = GameState.day
	_check(GameState.fair_open(), "Feira restaurada abre no sábado de manhã")
	GameState.minutes = 1100
	GameState.clock_enabled = true
	_check(not GameState.fair_open(), "Depois das 18h fecha")
	GameState.clock_enabled = false
	GameState.minutes = 600
	GameState.day += 1
	_check(not GameState.fair_open(), "Domingo não tem feira")
	GameState.day -= 1
	var entry: Array = GameData.fair_stock(GameState.day)[0]
	var item_id: String = entry[0]
	GameState.wallet = int(entry[1]) * (GameData.FAIR_LIMIT + 2)
	var before := GameState.item_count(item_id)
	_check(GameState.fair_buy(item_id) and GameState.item_count(item_id) == before + 1 and GameState.wallet == int(entry[1]) * (GameData.FAIR_LIMIT + 1),
		"Compra %s por %d" % [item_id, entry[1]])
	for i in GameData.FAIR_LIMIT:
		GameState.fair_buy(item_id)
	_check(GameState.fair_left(item_id) == 0 and GameState.item_count(item_id) == before + GameData.FAIR_LIMIT, "Até %d por feira" % GameData.FAIR_LIMIT)
	_check(not GameState.fair_buy("hoe"), "Item fora da feira não se compra")
	GameState.day += 7
	_check(GameState.fair_left(GameData.fair_stock(GameState.day)[0][0]) == GameData.FAIR_LIMIT, "Semana nova: estoque cheio de novo")


func _test_village() -> void:
	GameState.new_game()
	GameState.day = _saturday()
	GameState.minutes = 600
	await _go("village", "saida_estrada")
	var village: GameMap = _main.current_map
	var node := village.get_node_or_null("ValleyRestoration") as ValleyRestoration
	_check(node != null, "A vila tem a restauração")
	var fountain := _sprite(village, "Chafariz")
	var coreto := _sprite(village, "Coreto")
	_check(fountain.texture == ValleyRestoration.CHAFARIZ_OLD and coreto.texture == ValleyRestoration.CORETO_OLD
		and _sprite(village, "BarracaFrutas").texture == ValleyRestoration.BARRACA_OLD, "Começa gasta: chafariz seco, coreto velho, barracas rasgadas")
	_check(node.postes().size() >= 8 and node.postes().all(func(p: Sprite2D) -> bool: return p.texture == ValleyRestoration.POSTE_OLD) and node.lamp_lights.is_empty(),
		"Postes apagados (%d)" % node.postes().size())
	var fountain_i := village.get_node("Interactables/Chafariz") as Interactable
	_check(ValleyRestoration.notice_text(fountain_i).contains("seco"), "Usar no chafariz: está seco")
	# Livro do coreto.
	_main._use_interactable(village.get_node("Interactables/Coreto"))
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.RESTORE, "Coreto abre o livro do vale")
	GameState.add_item("lambari", 1)
	await get_tree().process_frame
	await get_tree().process_frame
	var buttons: Dictionary = _main.trade.get_row_buttons("doar:lambari")
	_check(buttons.has("Doar") and not (buttons["Doar"] as Button).disabled, "Com lambari, o botão Doar aparece")
	if buttons.has("Doar"):
		(buttons["Doar"] as Button).pressed.emit()
	await get_tree().process_frame
	_check(GameState.restore_given("rio", "lambari") == 1 and GameState.item_count("lambari") == 0, "Doar pelo livro")
	_check(_main.trade.get_row_buttons("doar:tilapia").has("Doar") and (_main.trade.get_row_buttons("doar:tilapia")["Doar"] as Button).disabled, "Sem tilápia: Doar apagado")
	_main.trade.close()
	get_tree().paused = false
	_main._close_modal()
	# Barraca fechada e feira aberta.
	var stall := village.get_node("Interactables/BarracaFrutas") as Interactable
	_main._use_interactable(stall)
	_check(not _main.trade.is_open() and ValleyRestoration.notice_text(stall).contains("abandonada"), "Barraca sem restaurar: só o recado")
	GameState.restore["restored"] = {"chafariz": GameState.day, "feira": GameState.day, "luz": GameState.day, "coreto": GameState.day}
	GameState.restore_changed.emit()
	await get_tree().process_frame
	_check(fountain.texture == ValleyRestoration.CHAFARIZ_NEW and coreto.texture == ValleyRestoration.CORETO_NEW
		and node.postes().all(func(p: Sprite2D) -> bool: return p.texture == ValleyRestoration.POSTE_NEW), "Restaurado: chafariz, coreto e postes novos")
	_check(node.lamp_lights.size() == node.postes().size() + ValleyRestoration.CORETO_LIGHTS.size(), "Luzes nos postes e no coreto")
	_check(node.is_fair_showing(), "Sábado de feira: raridades no balcão")
	_main._use_interactable(stall)
	_check(_main.trade.is_open() and _main.trade.mode == TradeScreen.Mode.FAIR and not _main.trade.get_row_buttons("feira:" + String(GameData.fair_stock(GameState.day)[0][0])).is_empty(),
		"Barraca abre a feira")
	_main.trade.close()
	get_tree().paused = false
	_main._close_modal()
	# A Estrada também tem postes.
	await _go("road", "saida_vila")
	var road_node := _main.current_map.get_node_or_null("ValleyRestoration") as ValleyRestoration
	_check(road_node != null and road_node.postes().size() >= 4 and road_node.lamp_lights.size() == road_node.postes().size(), "Estrada: postes acesos à noite")


func _test_save() -> void:
	GameState.new_game()
	GameState.add_item("lambari", 1)
	GameState.restore_donate("rio", "lambari")
	_complete("luz")
	GameState.end_day()
	var saved := GameState.restore.duplicate(true)
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com doações e lugar restaurado")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.restore == saved and GameState.is_restored("luz"), "A restauração volta do save")
	var data: Dictionary = GameState.to_dict()
	data["restore"]["donated"]["rio"]["lambari"] = 5
	_check(not SaveManager.validate_data(data), "Doação acima do pedido: save inválido")
	data = GameState.to_dict()
	data["restore"]["restored"]["castelo"] = 3
	_check(not SaveManager.validate_data(data), "Lugar desconhecido: save inválido")
	data = GameState.to_dict()
	data["restore"]["pending"] = ["luz"]
	_check(not SaveManager.validate_data(data), "Pendente que já está restaurado: save inválido")
	data = GameState.to_dict()
	data.erase("restore")
	data.erase("artisan")
	data["schema_version"] = 24
	_write(SaveManager.get_save_path(), JSON.stringify(data))
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.restore["restored"].is_empty() and GameState.restore["fair_week"] == -1,
		"Save v24 abre com o vale por restaurar")


func _sprite(map: GameMap, node_name: String) -> Sprite2D:
	for child in map.get_node("Interactables/" + node_name).get_children():
		if child is Sprite2D and child.name != "Sombra":
			return child
	return null


func _go(map_id: String, entry: String) -> void:
	get_tree().paused = false
	_main._close_modal()
	await _main.change_map(map_id, entry)
	await get_tree().process_frame


func _write(path: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _clear_saves() -> void:
	for suffix in ["", ".bak", ".tmp", ".corrupt"]:
		DirAccess.remove_absolute(TEST_DIR.path_join(SaveManager.SLOT_FILE + suffix))


func _check(cond: bool, label: String) -> void:
	if cond:
		print("  ok    ", label)
	else:
		_failures += 1
		print("  FALHA ", label)
