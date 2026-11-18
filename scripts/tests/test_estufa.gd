# C2: estufa. Melhoria do Empório que ergue o prédio na fazenda; dentro, canteiros onde qualquer
# semente cresce em qualquer estação, nada morre na virada e a chuva de fora não rega.
# Rodar: godot --headless --path . res://scripts/tests/test_runner.tscn -- test_estufa
extends Node

const TEST_DIR := "user://test_saves/estufa/"
const BED := Vector2i(4, 3)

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

	await _test_build()
	await _test_inside()
	_test_seasons_and_rain()
	_test_save()

	GameState.climate_enabled = false
	GameState.new_game()
	_main.queue_free()
	await get_tree().process_frame
	_clear_saves()
	print("\n%s — %d falha(s)" % ["OK" if _failures == 0 else "FALHOU", _failures])
	return _failures


func _test_build() -> void:
	GameState.new_game()
	await _go("farm", "porta_casa")
	_check(_main.current_map.get_interactable(Vector2i(27, 15)) == null, "Sem a melhoria: nada no canto da fazenda")
	GameState.wallet = 10000
	for item_id: String in GameData.upgrade_materials("greenhouse_2"):
		GameState.add_item(item_id, int(GameData.upgrade_materials("greenhouse_2")[item_id]))
	_main.open_trade(TradeScreen.Mode.SHOP)
	await get_tree().process_frame
	var row: Dictionary = _main.trade.get_row_buttons("upgrade:greenhouse_2")
	_check(row.has("Comprar") and not (row["Comprar"] as Button).disabled, "Empório oferece a estufa")
	(row["Comprar"] as Button).pressed.emit()
	await get_tree().process_frame
	_main.trade.close()
	_main._close_modal()
	_check(GameState.upgrade_level("greenhouse") == 2, "Comprou a estufa")
	await get_tree().process_frame
	var door: Interactable = _main.current_map.get_interactable(Vector2i(27, 15))
	_check(door != null and door.kind == Interactable.Kind.DOOR and door.target_map == "greenhouse", "A estufa aparece na fazenda, com porta")
	_main._use_interactable(door)
	await get_tree().create_timer(0.2).timeout
	await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "greenhouse" and _main.current_map is GreenhouseMap, "Entra na estufa pela porta (transição igual às outras)")


func _test_inside() -> void:
	var gh: GameMap = _main.current_map
	_check(gh.get_farming() != null and gh.is_plantable(BED) and not gh.is_plantable(Vector2i(1, 1)), "Canteiros cultiváveis lá dentro")
	GameState.day = GameData.DAYS_PER_SEASON * 3 + 2 # inverno
	GameState.add_item("tomato_seed", 1)
	var farming := gh.get_farming()
	GameState.equip("hoe")
	_check(farming.try_use(BED) == FarmingController.Outcome.TILLED, "Ara o canteiro")
	_check(farming.try_use(BED, "tomato_seed") == FarmingController.Outcome.PLANTED, "Planta tomate (verão) em pleno inverno")
	_check(not GameState.crop_in_season("tomato", "farm") and GameState.crop_in_season("tomato", "greenhouse"), "Lá fora não daria; na estufa dá")
	var door: Interactable = gh.get_interactable(GreenhouseMap.DOOR_CELL)
	_main._use_interactable(door)
	await get_tree().create_timer(0.2).timeout
	await get_tree().process_frame
	_check(String(_main.current_map.map_id) == "farm" and _main.current_map.world_to_cell(_main.player.global_position) == Vector2i(27, 16), "Sai pela porta e aparece na frente da estufa")


func _test_seasons_and_rain() -> void:
	GameState.new_game()
	GameState.upgrades["greenhouse"] = 2
	GameState.day = GameData.DAYS_PER_SEASON * 3 - 3 # fim do outono
	GameState.set_tilled("greenhouse", BED)
	GameState.plant_crop("greenhouse", BED, "tomato")
	GameState.set_tilled("farm", Vector2i(5, 5))
	GameState.plant_crop("farm", Vector2i(5, 5), "pumpkin")
	var days := 0
	while GameState.season() != "winter" or days < 1:
		GameState.set_watered("greenhouse", BED)
		GameState.end_day()
		days += 1
	_check(GameState.get_tile("greenhouse", BED).has("crop_id") and not GameState.get_tile("farm", Vector2i(5, 5)).has("crop_id"),
		"Virada para o inverno: a abóbora de fora morre, o tomate da estufa fica")
	var tomato := GameData.get_crop("tomato")
	while not tomato.is_mature(int(GameState.get_tile("greenhouse", BED)["growth_days"])):
		GameState.set_watered("greenhouse", BED)
		GameState.end_day()
	_check(GameState.season() == "winter", "O tomate amadurece no inverno")
	GameState.climate_enabled = true
	GameState.weather_tomorrow = "chuva"
	GameState.set_tilled("farm", Vector2i(6, 5))
	GameState.end_day()
	_check(GameState.is_wet_today() and GameState.get_tile("farm", Vector2i(6, 5))["watered_today"] and not GameState.get_tile("greenhouse", BED)["watered_today"],
		"Chuva lá fora rega a fazenda, não a estufa")
	GameState.set_tilled("greenhouse", BED + Vector2i.RIGHT)
	_check(not GameState.get_tile("greenhouse", BED + Vector2i.RIGHT)["watered_today"], "Canteiro arado na chuva não nasce molhado lá dentro")
	GameState.climate_enabled = false
	_check(GameState.get_tile("greenhouse", BED).has("crop_id"), "Tomate maduro esperando colheita")


func _test_save() -> void:
	SaveManager.slot = 1
	_check(SaveManager.save_game() == SaveManager.Result.OK, "Salva com a estufa plantada")
	GameState.new_game()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.upgrade_level("greenhouse") == 2 and GameState.get_tile("greenhouse", BED).get("crop_id") == "tomato",
		"Estufa e canteiros voltam do save")
	var old := GameState.to_dict()
	(old["upgrades"] as Dictionary).erase("greenhouse")
	old["schema_version"] = 29
	var file := FileAccess.open(SaveManager.get_save_path(), FileAccess.WRITE)
	file.store_string(JSON.stringify(old))
	file.close()
	_check(SaveManager.load_game() == SaveManager.Result.OK and GameState.upgrade_level("greenhouse") == 1, "Save v29 abre sem estufa")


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
