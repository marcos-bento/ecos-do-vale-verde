# Pacote Abrigos (19/12): galinheiro e curral, de ruína a reformados, com interior.
# - Galinheiro abre com a Pipoca; curral com a reforma (melhoria "barn" nível 2) — antes, ruína.
# - Rotina: de dia (6h às 18h) os bichos ficam no pasto; de noite, na chuva e no inverno, dentro.
# - Feno: a foice (Joana) corta o capim e dá 2 feno; o cocho usa feno antes da ração.
# - Bicho grande é encomenda paga na hora e chega no sábado; pintinho a Cida vende na hora.
# - Lugar: 4 por abrigo, 8 e 12 com as melhorias do pasto. Save v39.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_abrigos
extends Node

const TEST_DIR := "user://test_saves/abrigos/"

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
	_test_open()
	_test_routine()
	_test_hay()
	_test_orders()
	_test_capacity()
	await _test_maps()
	_test_save()

	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _fresh() -> void:
	GameState.new_game()
	GameState.clock_enabled = false
	GameState.climate_enabled = true
	GameState.day = 5
	GameState.weather_today = "sol"
	GameState.minutes = 10 * 60
	GameState.wallet = 50000


func _test_data() -> void:
	_check(GameData.SHELTERS.has("galinheiro") and GameData.SHELTERS.has("curral"), "Dois abrigos no GameData")
	_check(GameState.shelter_of("chicken") == "galinheiro" and GameState.shelter_of("cow") == "curral"
		and GameState.shelter_of("sheep") == "curral" and GameState.shelter_of("pig") == "curral",
		"Galinha no galinheiro; vaca, ovelha e porco no curral")
	_check(GameData.MAPS.has("galinheiro") and GameData.MAPS.has("curral"), "Interiores registrados")
	_check(GameData.get_item("hay") != null and GameData.get_item("sickle") != null, "Itens Feno e Foice")
	var forge := load("res://data/shops/ferraria.tres") as Resource
	_check(Array(forge.get("tools")).has("sickle"), "A Joana vende a foice")
	_check(GameData.UPGRADES.has("barn_2") and GameData.UPGRADES.has("pasture_3"), "Melhorias: reforma do curral e abrigos grandes")


func _test_open() -> void:
	_fresh()
	_check(not GameState.shelter_open("galinheiro") and not GameState.shelter_open("curral"), "Começo: os dois abrigos em ruína")
	var coop := load("res://data/places/galinheiro.tres") as PlaceDefinition
	var barn := load("res://data/places/curral.tres") as PlaceDefinition
	_check(MapPlaces.is_ruin(coop) and MapPlaces.is_ruin(barn), "Desenho de ruína no começo")
	GameState.give_animal("chicken", "Pipoca")
	_check(GameState.shelter_open("galinheiro") and not MapPlaces.is_ruin(coop), "Com galinha: galinheiro reformado")
	_check(not GameState.order_animal("cow"), "Curral em ruína: não aceita encomenda de vaca")
	GameState.upgrades["barn"] = 2
	_check(GameState.shelter_open("curral") and not MapPlaces.is_ruin(barn), "Reforma do curral: curral aberto")


func _test_routine() -> void:
	_fresh()
	GameState.give_animal("chicken", "Pipoca")
	var hen: Dictionary = GameState.animals[0]
	_check(GameState.animal_outside(hen), "10h com sol: galinha no pasto")
	GameState.minutes = 20 * 60
	_check(not GameState.animal_outside(hen), "20h: galinha no galinheiro")
	GameState.minutes = 5 * 60
	_check(not GameState.animal_outside(hen), "5h: ainda dentro")
	GameState.minutes = 10 * 60
	GameState.weather_today = "chuva"
	_check(not GameState.animal_outside(hen), "Chuva: dentro")
	GameState.weather_today = "sol"
	GameState.day = 3 * GameData.DAYS_PER_SEASON + 5
	_check(GameState.season() == "winter" and not GameState.animal_outside(hen), "Inverno: dentro")


func _test_hay() -> void:
	_fresh()
	_check(GameState.debris_drop("weeds", "sickle") == ["hay", 2], "Capim com a foice: 2 feno")
	_check(GameState.debris_drop("weeds", "") != ["hay", 2], "Capim sem foice: não dá feno")
	GameState.upgrades["barn"] = 2
	GameState.give_animal("chicken", "Pipoca")
	GameState.give_animal("cow", "Mimosa")
	GameState.add_item("hay", 5)
	GameState.add_item("feed", 5)
	var result := GameState.feed_animals(["cow", "sheep", "pig"])
	_check(int(result["fed"]) == 1 and GameState.hungry_count(["chicken"]) == 1, "Cocho do curral só alimenta os bichos do curral")
	_check(GameState.item_count("hay") < 5 and GameState.item_count("feed") == 5, "O cocho usa feno antes da ração")


func _test_orders() -> void:
	_fresh()
	GameState.upgrades["barn"] = 2
	while GameData.weekday(GameState.day) != 2:
		GameState.day += 1
	var before := GameState.wallet
	_check(GameState.order_animal("cow"), "Encomenda de vaca aceita")
	_check(GameState.wallet < before and GameState.animals.is_empty(), "Paga na hora; a vaca ainda não chegou")
	_check(GameData.weekday(GameState.animal_order_day()) == GameData.ANIMAL_ORDER_WEEKDAY, "Chega no sábado")
	var guard := 0
	var report := {}
	while GameState.animals.is_empty() and guard < 8:
		report = GameState.end_day()
		guard += 1
	_check(GameState.animals.size() == 1 and GameData.weekday(GameState.day) == GameData.ANIMAL_ORDER_WEEKDAY,
		"A vaca chega na manhã de sábado")
	_check(GameState.animal_orders.is_empty() and not (report.get("animal_orders", []) as Array).is_empty(), "Relatório do dia avisa a chegada")


func _test_capacity() -> void:
	_fresh()
	GameState.upgrades["barn"] = 2
	for i in 4:
		GameState.give_animal("chicken", "G%d" % i)
	_check(not GameState.has_room_for_animal("chicken") and GameState.has_room_for_animal("cow"),
		"4 galinhas lotam o galinheiro; o curral tem lugar")
	for i in 3:
		GameState.give_animal("cow", "V%d" % i)
	_check(GameState.order_animal("pig") and not GameState.order_animal("sheep"), "Encomenda conta no lugar do curral")
	GameState.upgrades["pasture"] = 2
	_check(GameState.has_room_for_animal("chicken"), "Abrigos maiores: 8 por abrigo")
	GameState.upgrades["pasture"] = 3
	_check(GameState.pasture_capacity() == 12, "Abrigos grandes: 12 por abrigo")


func _test_maps() -> void:
	_fresh()
	GameState.upgrades["barn"] = 2
	GameState.give_animal("chicken", "Pipoca")
	GameState.give_animal("cow", "Mimosa")
	GameState.minutes = 20 * 60
	await _main.change_map("galinheiro", "porta", false, true)
	var coop := _main.current_map as ShelterMap
	_check(coop != null and coop.get_animals().get_child_count() > 0, "Noite: a galinha está no galinheiro")
	await _main.change_map("curral", "porta", false, true)
	var barn := _main.current_map as ShelterMap
	_check(barn != null and barn.get_animals().get_child_count() > 0, "Noite: a vaca está no curral")
	await _main.change_map("farm", "porta_casa", false, true)
	var farm_animals: AnimalController = _main.current_map.get("animals")
	_check(farm_animals != null and farm_animals.get_child_count() == 0, "Noite: pasto vazio")
	GameState.minutes = 10 * 60
	await _main.change_map("farm", "porta_casa", false, true)
	farm_animals = _main.current_map.get("animals")
	_check(farm_animals.get_child_count() == 2, "Dia: os dois no pasto")


func _test_save() -> void:
	_fresh()
	GameState.upgrades["barn"] = 2
	GameState.order_animal("sheep")
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com a encomenda")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.animal_orders.size() == 1
		and GameState.upgrade_level("barn") == 2, "Encomenda e reforma voltam do save")
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.READ)
	var data: Dictionary = JSON.parse_string(file.get_as_text())
	file.close()
	_check(int(data["schema_version"]) >= 39, "Save na versão 39 ou mais nova")
	data["schema_version"] = 38
	data["upgrades"].erase("barn")
	data.erase("animal_orders")
	file = FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.upgrade_level("barn") == 1
		and GameState.animal_orders.is_empty(), "Save v38: curral em ruína e sem encomendas")


func _check(ok: bool, label: String) -> void:
	if ok:
		print("  ok   " + label)
	else:
		_failures += 1
		print("  FALHA " + label)
