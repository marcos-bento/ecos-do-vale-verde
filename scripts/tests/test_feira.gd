# B2: feira de sábado com tabela de raridades em dados, barraca do mascate e estoque fixo na semana.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_feira
extends Node

const TEST_DIR := "user://test_saves/feira/"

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

	_test_table()
	_test_buy()
	_test_save()
	await _test_stall()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _fair_day(from: int) -> int:
	var d := from
	while GameData.weekday(d) != GameData.FAIR_WEEKDAY or GameData.festival_on(d) != "":
		d += 1
	return d


func _test_table() -> void:
	var day := _fair_day(1)
	var feira := GameData.fair_stock(day, "feira")
	var mascate := GameData.fair_stock(day, "mascate")
	_check(feira.size() == 4 and mascate.size() == 3 and GameData.fair_stock(day).size() == GameData.FAIR_PER_WEEK, "4 raridades nas barracas da feira e 3 no mascate")
	_check(GameData.fair_stock(day - 3) == GameData.fair_stock(day), "Mesma semana: mesmo estoque (sorteio com semente da semana)")
	var differs := false
	for week in range(1, 6):
		differs = differs or GameData.fair_stock(day + 7 * week) != GameData.fair_stock(day)
	_check(differs, "Muda de uma semana para outra")
	var seeds_ok := true
	var seen_seed := false
	for week in 16:
		var d := _fair_day(1 + 7 * week)
		for entry: Array in GameData.fair_stock(d, "mascate"):
			var crop := GameData.get_crop(GameData.crop_for_seed(entry[0]))
			if crop != null:
				seen_seed = true
				seeds_ok = seeds_ok and not crop.grows_in(GameData.season_of(d))
	_check(seen_seed and seeds_ok, "O mascate traz sementes só de fora da estação")
	var above := true
	for entry: Dictionary in GameData.FAIR_TABLE.entries:
		var item := GameData.get_item(String(entry["id"]))
		if item != null and item.buy_price > 0:
			above = above and int(entry["price"]) > item.buy_price
		_check(GameData.fair_key_valid(String(entry["id"])), "Raridade válida: %s" % entry["id"])
	_check(above, "Preço da feira acima do preço normal")
	var kinds := {}
	for entry: Dictionary in GameData.FAIR_TABLE.entries:
		var id := String(entry["id"])
		if id.begins_with(GameData.FAIR_RECIPE):
			kinds["receita"] = true
		elif entry.get("offseason", false):
			kinds["semente"] = true
		elif GameData.is_placeable(id):
			kinds["decoração"] = true
		elif GameData.restore_collections().any(func(c: String) -> bool: return GameData.restore_collection(c)["items"].has(id)):
			kinds["coleção"] = true
	_check(kinds.size() == 4, "Tabela tem sementes fora da estação, decoração, peças de coleção e receitas (%s)" % str(kinds.keys()))


func _test_buy() -> void:
	GameState.new_game()
	GameState.restore["restored"]["feira"] = 1
	GameState.day = _find_day_with_recipe()
	GameState.minutes = 600
	GameState.clock_enabled = true
	var key := ""
	var price := 0
	for entry: Array in GameData.fair_stock(GameState.day, "mascate"):
		if String(entry[0]).begins_with(GameData.FAIR_RECIPE):
			key = entry[0]
			price = int(entry[1])
	var recipe := key.trim_prefix(GameData.FAIR_RECIPE)
	GameState.known_recipes.erase(recipe)
	GameState.wallet = price * 3
	_check(GameState.fair_left(key) == 1 and GameState.fair_buy(key) and GameState.knows_recipe(recipe) and GameState.wallet == price * 2, "Comprar receita na feira ensina na hora")
	_check(GameState.fair_left(key) == 0 and not GameState.fair_buy(key), "Receita: uma só")
	GameState.clock_enabled = false


func _find_day_with_recipe() -> int:
	var d := _fair_day(1)
	for i in 200:
		for entry: Array in GameData.fair_stock(d, "mascate"):
			if String(entry[0]).begins_with(GameData.FAIR_RECIPE):
				return d
		d = _fair_day(d + 1)
	return d


func _test_save() -> void:
	var stock := GameData.fair_stock(GameState.day)
	SaveManager.slot = 1
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com receita comprada na feira")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameData.fair_stock(GameState.day) == stock, "Sair e voltar: o estoque é o mesmo")
	var bad := GameState.to_dict()
	bad["schema_version"] = SaveManager.SCHEMA_VERSION
	bad["restore"]["fair_bought"]["recipe:receita_que_nao_existe"] = 1
	_check(not SaveManager.validate_data(bad), "Receita desconhecida comprada: save inválido")


func _test_stall() -> void:
	GameState.new_game()
	GameState.restore["restored"]["feira"] = 1
	GameState.day = _fair_day(1) + 1 # domingo: sem feira
	await _go("village", "saida_estrada")
	_check(_main.current_map.get_interactable(Vector2i(27, 17)) == null, "Fora do sábado: sem barraca do mascate")
	GameState.day = _fair_day(1)
	GameState.clock_enabled = true
	GameState.set_minutes(600)
	await _go("road", "saida_vila")
	await _go("village", "saida_estrada")
	var stall: Interactable = _main.current_map.get_interactable(Vector2i(27, 17))
	_check(stall != null and stall.kind == Interactable.Kind.FAIR and stall.shop_id == "mascate", "Sábado de feira: a barraca do mascate aparece")
	_main._use_interactable(stall)
	await get_tree().process_frame
	_check(_main.trade.is_open() and _main.trade.title_label.text == "Barraca do Mascate" and _main.trade.rows.get_child_count() >= 3, "Usar abre as raridades do mascate")
	_main.trade.close()
	_main._close_modal()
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
